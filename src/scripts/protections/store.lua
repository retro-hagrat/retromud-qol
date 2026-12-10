-- protections/store: records, party list and settings to and from a string (spec 4.5, 4.8). No file access.
-- The string is a Lua table of strings, numbers and booleans, read back with an empty environment.
rmqol = rmqol or {}
rmqol.protlib = rmqol.protlib or {}
local T = {}
rmqol.protlib.store = T

local function dump(v, indent)
    local t = type(v)
    if t == "string" then return ("%q"):format(v) end
    if t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then return "nil" end
        return v == math.floor(v) and ("%d"):format(v) or ("%.17g"):format(v)
    end
    if t == "boolean" then return tostring(v) end
    if t ~= "table" then return "nil" end
    local keys = {}
    for k in pairs(v) do
        if type(k) == "string" or type(k) == "number" then keys[#keys + 1] = k end
    end
    table.sort(keys, function(a, b)
        if type(a) == type(b) then return a < b end
        return type(a) == "number"
    end)
    local pad = indent .. "  "
    local parts = {}
    for _, k in ipairs(keys) do
        local key = type(k) == "string" and ("[%q]"):format(k) or ("[%d]"):format(k)
        parts[#parts + 1] = pad .. key .. " = " .. dump(v[k], pad)
    end
    if #parts == 0 then return "{}" end
    return "{\n" .. table.concat(parts, ",\n") .. "\n" .. indent .. "}"
end

function T.dump(value)
    return "return " .. dump(value, "") .. "\n"
end

-- The table in s, or nil and why. A bad string never raises an error.
function T.load(s)
    if type(s) ~= "string" or s == "" then return nil, "empty" end
    local fn, err
    if setfenv and loadstring then -- Mudlet's Lua 5.1
        fn, err = loadstring(s, "protections")
        if fn then setfenv(fn, {}) end
    else
        fn, err = load(s, "protections", "t", {})
    end
    if not fn then return nil, err end
    local ok, v = pcall(fn)
    if not ok then return nil, v end
    if type(v) ~= "table" then return nil, "not a table" end
    return v
end

local RECORD = { who = "string", id = "string", state = "string", since = "number", warnAt = "number",
                 endsAt = "number", last = "number" }
local STATES = { on = true, falling = true, overdue = true }

-- Only well-formed records survive a load, so a damaged file cannot break the engine.
function T.records(v)
    local out = {}
    if type(v) ~= "table" then return out end
    for who, recs in pairs(v) do
        if type(who) == "string" and type(recs) == "table" then
            for id, rec in pairs(recs) do
                local good = type(id) == "string" and type(rec) == "table" and STATES[rec.state]
                    and rec.id == id and rec.who == who and type(rec.last) == "number"
                for k, ty in pairs(RECORD) do
                    if good and rec[k] ~= nil and type(rec[k]) ~= ty then good = false end
                end
                if good then
                    out[who] = out[who] or {}
                    local c = {}
                    for k in pairs(RECORD) do c[k] = rec[k] end
                    out[who][id] = c
                end
            end
        end
    end
    return out
end

function T.names(v)
    local out = {}
    for _, n in ipairs(type(v) == "table" and v or {}) do
        if type(n) == "string" and n ~= "" then out[#out + 1] = n end
    end
    return out
end

-- Settings: { name = string|nil, highlight = bool, duration = {[id] = n|false}, warn = {[id] = n|false},
-- watch = { id, ... } in the player's order }.
function T.settings(v)
    v = type(v) == "table" and v or {}
    local out = { highlight = v.highlight ~= false, duration = {}, warn = {}, watch = T.names(v.watch) }
    if type(v.name) == "string" and v.name ~= "" then out.name = v.name end
    for _, k in ipairs({ "duration", "warn" }) do
        for id, n in pairs(type(v[k]) == "table" and v[k] or {}) do
            if type(id) == "string" and (n == false or (type(n) == "number" and n > 0)) then out[k][id] = n end
        end
    end
    return out
end
