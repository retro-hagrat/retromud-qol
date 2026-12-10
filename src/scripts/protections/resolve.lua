-- protections/resolve: raw hits -> resolved hits (spec requirement 17). Holds the last cast command, the 2 s
-- neighbour window, the pending `on` hits and the list of unresolved lines. Plain Lua: time and state are
-- arguments.
rmqol = rmqol or {}
rmqol.protlib = rmqol.protlib or {}
local R = {}
rmqol.protlib.resolve = R

R.COMMAND = 30     -- seconds a cast command stays relevant: casting takes a few rounds of concentration
R.NEIGHBOUR = 2    -- seconds before or after for a unique line
R.CHANT = 5        -- seconds a chant line stays relevant: the result follows it at once
R.CHANT_MIN = 10   -- characters a wrapped chant line must show to match the start of a chant
R.PENDING = 900    -- seconds an `on` hit waits for later evidence when no candidate has a duration
R.UNKNOWN = 50     -- unresolved lines kept

local function norm(s) return (s:lower():gsub("%s+", " "):match("^%s*(.-)%s*$")) end

-- defs: the result of defs.build.
function R.new(defs)
    local labels = {}
    for _, d in ipairs(defs.list) do
        local l = norm(d.label)
        labels[l] = labels[l] or {}
        table.insert(labels[l], d.id)
    end
    return { defs = defs, labels = labels, cmd = nil, chants = {}, recent = {}, held = {}, pending = {}, unknown = {} }
end

-- A chant line (match.chant). The game adds a full stop after the chant; a wrapped line shows only its
-- start. Remembers which protections it can be, for byChant.
function R.chanted(r, text, whole, now)
    local ids = {}
    for _, d in ipairs(r.defs.list) do
        local c = d.chant
        if c and ((whole and (text == c or text == c .. "."))
            or (not whole and #text >= R.CHANT_MIN and c:sub(1, #text) == text)) then
            ids[#ids + 1] = d.id
        end
    end
    if #ids > 0 then table.insert(r.chants, { ids = ids, t = now }) end
end

-- A command the player sent (sysDataSendRequest). Only `cast` and `invoke` matter (spec 17.2).
function R.sent(r, command, now)
    local verb, rest = command:match("^%s*(%a+)%s+(.-)%s*$")
    if not verb or (verb:lower() ~= "cast" and verb:lower() ~= "invoke") then return end
    rest = norm(rest)
    if rest == "stop" then return end
    local spell, target = rest, nil
    local s, e = rest:find(".* at ") -- the last " at "
    if s then spell, target = rest:sub(1, e - 4), rest:sub(e + 1) end
    r.cmd = { ids = r.labels[norm(spell)] or {}, target = target, t = now, used = {} }
end

local function set(list)
    local s = {}
    for _, v in ipairs(list) do s[v] = true end
    return s
end

local function only(list)
    return #list == 1 and list[1] or nil
end

-- The candidate the command names, if it was sent within 30 s, its target agrees with who, and it has not
-- yet settled an `on` line for this person (one cast puts one protection on each person).
local function byCommand(r, cands, who, now, q)
    local c = r.cmd
    if not c or now - c.t > R.COMMAND or now < c.t or c.used[who:lower()] then return nil end
    local t = c.target
    local agrees
    if t == nil or t == "me" or t == "self" or (q.me and t == q.me) then
        agrees = who == "self"
    elseif t == "party" then
        agrees = true -- the player or anyone in the party list; others were dropped by match
    else
        agrees = who ~= "self" and t == who:lower()
    end
    if not agrees then return nil end
    local inC = set(cands)
    local hit = {}
    for _, id in ipairs(c.ids) do if inC[id] then hit[#hit + 1] = id end end
    return only(hit)
end

local function byState(cands, who, phases, q)
    for ph in pairs(phases) do
        if ph == "on" then return nil end
    end
    local on = {}
    for _, id in ipairs(cands) do if q.active(who, id) then on[#on + 1] = id end end
    return only(on)
end

-- The one candidate the chants of the last 5 s name. Anyone's chant counts: the result lines do not name
-- the caster, so two casters at once leave it open.
local function byChant(r, cands, now)
    local inC, found = set(cands), {}
    for _, c in ipairs(r.chants) do
        if now - c.t <= R.CHANT and now >= c.t then
            for _, id in ipairs(c.ids) do
                if inC[id] and not found[id] then found[id] = true; found[#found + 1] = id end
            end
        end
    end
    return only(found)
end

local function byNeighbour(r, cands, who, now)
    local inC, found = set(cands), {}
    for _, u in ipairs(r.recent) do
        if u.who == who and inC[u.id] and now - u.t <= R.NEIGHBOUR and not found[u.id] then
            found[u.id] = true
            found[#found + 1] = u.id
        end
    end
    return only(found)
end

local function pick(hits, id, t)
    local out = {}
    for _, h in ipairs(hits) do
        if h.id == id then out[#out + 1] = { id = h.id, phase = h.phase, who = h.who, t = t } end
    end
    return out
end

local function addUnknown(r, entry)
    table.insert(r.unknown, entry)
    while #r.unknown > R.UNKNOWN do table.remove(r.unknown, 1) end
end

local function removeUnknown(r, entry)
    for i, u in ipairs(r.unknown) do
        if u == entry then table.remove(r.unknown, i) return end
    end
end

-- A group the window could not resolve: `on` hits wait for later evidence, the rest are unknown.
local function giveUp(r, g)
    local ons = {}
    for _, h in ipairs(g.hits) do if h.phase == "on" then ons[#ons + 1] = h end end
    local entry = { line = g.line, who = g.who, cands = g.cands, t = g.t, pending = #ons > 0 }
    if #ons > 0 then
        local wait = 0
        for _, id in ipairs(g.cands) do
            local d = r.defs.byId[id]
            if d and d.duration and d.duration > wait then wait = d.duration end
        end
        local key = table.concat(g.cands, ",")
        for i = #r.pending, 1, -1 do -- a newer `on` line for the same person and candidates replaces it
            local p = r.pending[i]
            if p.who == g.who and p.key == key then
                removeUnknown(r, p.entry)
                table.remove(r.pending, i)
            end
        end
        table.insert(r.pending, { who = g.who, cands = g.cands, key = key, hits = ons, t = g.t,
                                  untilT = g.t + (wait > 0 and wait or R.PENDING), entry = entry })
    end
    addUnknown(r, entry)
end

-- A unique warn, off or active hit settles a pending `on` hit for the same person (later evidence).
local function settlePending(r, h, out)
    if h.phase == "on" then return end
    for i = #r.pending, 1, -1 do
        local p = r.pending[i]
        if p.who == h.who and set(p.cands)[h.id] then
            for _, x in ipairs(pick(p.hits, h.id, p.t)) do out[#out + 1] = x end
            removeUnknown(r, p.entry)
            table.remove(r.pending, i)
        end
    end
end

-- A unique hit settles a held group for the same person (neighbour line after).
local function settleHeld(r, h, now, out)
    for i = #r.held, 1, -1 do
        local g = r.held[i]
        if g.who == h.who and now - g.t <= R.NEIGHBOUR and set(g.cands)[h.id] then
            for _, x in ipairs(pick(g.hits, h.id, g.t)) do out[#out + 1] = x end
            table.remove(r.held, i)
        end
    end
end

-- Moves on whatever is due at `now`: held groups past the window, pending hits past their time.
function R.tick(r, now)
    for i = #r.held, 1, -1 do
        local g = r.held[i]
        if now - g.t > R.NEIGHBOUR then
            table.remove(r.held, i)
            giveUp(r, g)
        end
    end
    for i = #r.pending, 1, -1 do
        local p = r.pending[i]
        if now >= p.untilT then
            p.entry.pending = false
            table.remove(r.pending, i)
        end
    end
    for i = #r.recent, 1, -1 do
        if now - r.recent[i].t > R.NEIGHBOUR then table.remove(r.recent, i) end
    end
    for i = #r.chants, 1, -1 do
        if now - r.chants[i].t > R.CHANT then table.remove(r.chants, i) end
    end
end

-- hits: from match.match for one line. q: { active = fn(who, id) -> bool, me = lower|nil }.
-- Returns the hits to apply now, each { id, phase, who, t }, in order. Earlier held or pending hits that this
-- line settles come first, at their own time.
function R.feed(r, hits, now, q, line)
    R.tick(r, now)
    local groups, order = {}, {}
    for _, h in ipairs(hits) do
        local g = groups[h.who]
        if not g then
            g = { who = h.who, hits = {}, cands = {}, phases = {}, seen = {} }
            groups[h.who] = g
            order[#order + 1] = h.who
        end
        g.hits[#g.hits + 1] = h
        g.phases[h.phase] = true
        if not g.seen[h.id] then g.seen[h.id] = true; g.cands[#g.cands + 1] = h.id end
    end
    local out = {}
    for _, who in ipairs(order) do
        local g = groups[who]
        if #g.cands == 1 then
            local id = g.cands[1]
            for _, h in ipairs(g.hits) do
                settleHeld(r, h, now, out)
                settlePending(r, h, out)
            end
            for _, x in ipairs(pick(g.hits, id, now)) do out[#out + 1] = x end
            table.insert(r.recent, { who = who, id = id, t = now })
        else
            local id = byState(g.cands, who, g.phases, q) or byChant(r, g.cands, now)
            if not id then
                id = byCommand(r, g.cands, who, now, q)
                if id and g.phases.on then r.cmd.used[who:lower()] = true end
            end
            id = id or byNeighbour(r, g.cands, who, now)
            if id then
                for _, x in ipairs(pick(g.hits, id, now)) do out[#out + 1] = x end
            else
                table.insert(r.held, { who = who, hits = g.hits, cands = g.cands, t = now, line = line })
            end
        end
    end
    return out
end

-- The next time tick() has something to do, or nil.
function R.nextDeadline(r)
    local t
    local function at(x) if not t or x < t then t = x end end
    for _, g in ipairs(r.held) do at(g.t + R.NEIGHBOUR + 0.001) end
    for _, p in ipairs(r.pending) do at(p.untilT) end
    return t
end

-- Forget held and pending hits for one person (`self` or a name), or for everyone when who is nil.
function R.reset(r, who)
    local function keep(x) return who ~= nil and x.who:lower() ~= who:lower() end
    for _, key in ipairs({ "held", "pending" }) do
        for i = #r[key], 1, -1 do
            local x = r[key][i]
            if not keep(x) then
                if x.entry then x.entry.pending = false end
                table.remove(r[key], i)
            end
        end
    end
end
