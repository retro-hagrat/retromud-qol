-- protections/state: records and their deadlines (spec 4.4). Works only from resolved hits and the time it is
-- given. Every function returns the changes it made: { who, id, state, cause, record }.
rmqol = rmqol or {}
rmqol.protlib = rmqol.protlib or {}
local S = {}
rmqol.protlib.state = S

S.OVERDUE = 60     -- seconds an overdue record waits for its `off` line
S.GRACE = 3        -- seconds after endsAt before a record is overdue: the `off` line comes a moment late
S.MAX_AGE = 3600   -- seconds a record without endsAt lasts after its last hit (requirement 22)

-- defs: the result of defs.build. settings: { duration = {[id] = n|false}, warn = {[id] = n|false} }.
-- records: { [who] = { [id] = record } }, for example from store.lua.
function S.new(defs, settings, records)
    return { defs = defs, settings = settings or {}, records = records or {} }
end

-- The duration and warning time in use: a player setting (false = off) or the definition's value.
function S.duration(s, id)
    local v = (s.settings.duration or {})[id]
    if v == nil then return s.defs.byId[id].duration end
    return v or nil
end

function S.warnTime(s, id)
    local v = (s.settings.warn or {})[id]
    if v == nil then return s.defs.byId[id].warn end
    return v or nil
end

-- The record for (who, id), ignoring the case of the name, and the key it is stored under.
local function find(s, who, id)
    local low = who:lower()
    for key, recs in pairs(s.records) do
        if key:lower() == low then return recs[id], key end
    end
    return nil, who
end

local function put(s, key, rec)
    s.records[key] = s.records[key] or {}
    s.records[key][rec.id] = rec
end

local function remove(s, key, id)
    local recs = s.records[key]
    if recs then
        recs[id] = nil
        if next(recs) == nil then s.records[key] = nil end
    end
end

local function change(rec, cause)
    return { who = rec.who, id = rec.id, state = rec.state, cause = cause, record = rec }
end

-- A refresh is a change only when the state changes or the end time moves by more than 2 s (the neighbour
-- window), so the two `on` lines of one cast print one line and raise one event.
local function changed(oldState, oldEnds, rec)
    if oldState ~= rec.state then return true end
    if (oldEnds == nil) ~= (rec.endsAt == nil) then return true end
    return oldEnds ~= nil and math.abs(oldEnds - rec.endsAt) > 2
end

local function setOff(s, key, rec, cause, out)
    remove(s, key, rec.id)
    rec.state = "off"
    out[#out + 1] = change(rec, cause)
end

local function start(s, who, id, t)
    local rec = { who = who, id = id, state = "on", since = t, last = t }
    local d = S.duration(s, id)
    if d then
        rec.endsAt = t + d
        local w = S.warnTime(s, id)
        if w and w < d then rec.warnAt = rec.endsAt - w end
    end
    return rec
end

-- Turns `off` the records a `clears` field covers (spec requirement 7).
local function clear(s, d, who, t, out)
    local c = d.clears
    if not c then return end
    local ids = {}
    if type(c) == "table" then for _, id in ipairs(c) do ids[id] = true end end
    local _, key = find(s, who, d.id)
    for id, rec in pairs(s.records[key] or {}) do
        local kind = s.defs.byId[id] and s.defs.byId[id].kind
        if id ~= d.id and (c == "all" or c == kind or ids[id]) then setOff(s, key, rec, "message", out) end
    end
end

local function applyOne(s, h, out)
    local d = s.defs.byId[h.id]
    if not d then return end
    local t = h.t
    local rec, key = find(s, h.who, h.id)
    if h.phase == "on" then
        clear(s, d, h.who, t, out)
        if rec and d.refresh == false and (rec.state == "on" or rec.state == "falling") then
            rec.last = t
            return
        end
        local oldState, oldEnds = rec and rec.state, rec and rec.endsAt
        rec = start(s, rec and rec.who or h.who, h.id, t)
        put(s, key, rec)
        if changed(oldState, oldEnds, rec) then out[#out + 1] = change(rec, "message") end
    elseif h.phase == "active" then
        if rec then
            rec.last = t
        else
            rec = { who = h.who, id = h.id, state = "on", last = t }
            put(s, key, rec)
            out[#out + 1] = change(rec, "message")
        end
    elseif h.phase == "warn" then
        local w = S.warnTime(s, h.id)
        rec = rec or { who = h.who, id = h.id }
        local oldState, oldEnds = rec.state, rec.endsAt
        rec.state, rec.warnAt, rec.endsAt, rec.last = "falling", t, w and t + w or rec.endsAt, t
        put(s, key, rec)
        if changed(oldState, oldEnds, rec) then out[#out + 1] = change(rec, "message") end
    elseif h.phase == "off" then
        if rec then setOff(s, key, rec, "message", out) end
    end
end

-- Applies one resolved hit { id, phase, who, t }. A definition's `handle` sees it first and returns the hits
-- to apply instead (spec requirement 7).
function S.apply(s, h)
    local out = {}
    local d = s.defs.byId[h.id]
    if d and not rmqol.protlib.defs.shown(d, h.who) then return out end -- hidden: resolved, but no record
    if d and d.handle then
        local ok, res = pcall(d.handle, h, { get = function(who, id) return (find(s, who, id)) end })
        if not ok then
            out.error = ("%s: handle failed: %s"):format(h.id, tostring(res))
            res = { h }
        end
        for _, x in ipairs(res or {}) do applyOne(s, x, out) end
    else
        applyOne(s, h, out)
    end
    return out
end

local function maxAge(s, id)
    local m = s.defs.byId[id] and s.defs.byId[id].maxAge
    if m == false then return nil end
    return m or S.MAX_AGE
end

-- The next time this record changes on its own, or nil.
local function due(s, rec)
    if rec.state == "on" and rec.warnAt then return rec.warnAt end
    if rec.state == "overdue" then return rec.endsAt + S.OVERDUE end
    if rec.endsAt then
        local d = s.defs.byId[rec.id]
        return (d and rmqol.protlib.defs.offVisible(d, rec.who)) and rec.endsAt + S.GRACE or rec.endsAt
    end
    local m = maxAge(s, rec.id)
    return m and rec.last + m or nil
end

-- Moves every record on by the clock (spec 4.4). A record can move more than one step, for example after a
-- restart.
function S.tick(s, now)
    local out = {}
    local keys = {}
    for key in pairs(s.records) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local ids = {}
        for id in pairs(s.records[key] or {}) do ids[#ids + 1] = id end
        table.sort(ids)
        for _, id in ipairs(ids) do
            local rec = s.records[key] and s.records[key][id]
            local d = s.defs.byId[id]
            while rec and rec.state ~= "off" do
                local at = due(s, rec)
                if not at or now < at then break end
                if d and rec.state == "on" and at == rec.warnAt then
                    rec.state = "falling"
                    out[#out + 1] = change(rec, "timer")
                elseif d and rec.state ~= "overdue" and rec.endsAt and at == rec.endsAt + S.GRACE then
                    rec.state = "overdue" -- an `off` line can still come (requirement 21)
                    out[#out + 1] = change(rec, "timer")
                else
                    setOff(s, key, rec, "timer", out)
                    rec = nil
                end
            end
        end
    end
    return out
end

-- The nearest time tick() has work, or nil.
function S.nextDeadline(s)
    local t
    for _, recs in pairs(s.records) do
        for _, rec in pairs(recs) do
            local at = due(s, rec)
            if at and (not t or at < t) then t = at end
        end
    end
    return t
end

-- Turns `off` every record, or those of one person (`self` or a name, any case). Cause `reset`.
function S.reset(s, who)
    local out = {}
    local keys = {}
    for key in pairs(s.records) do
        if who == nil or key:lower() == who:lower() then keys[#keys + 1] = key end
    end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local ids = {}
        for id in pairs(s.records[key]) do ids[#ids + 1] = id end
        table.sort(ids)
        for _, id in ipairs(ids) do setOff(s, key, s.records[key][id], "reset", out) end
    end
    return out
end

function S.isActive(s, who, id)
    return find(s, who, id) ~= nil
end

-- Copies of the records in the contract's shape (spec requirements 49, 51, 54).
local FIELDS = { "who", "id", "state", "since", "warnAt", "endsAt" }
function S.copy(rec)
    local c = {}
    for _, k in ipairs(FIELDS) do c[k] = rec[k] end
    return c
end

function S.get(s, who)
    if who then
        local out = {}
        local _, key = find(s, who, "")
        for id, rec in pairs(s.records[key] or {}) do out[id] = S.copy(rec) end
        return out
    end
    local out = {}
    for key, recs in pairs(s.records) do
        out[key] = {}
        for id, rec in pairs(recs) do out[key][id] = S.copy(rec) end
    end
    return out
end
