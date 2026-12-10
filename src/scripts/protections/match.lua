-- protections/match: game line -> raw hits (spec requirements 14-16). No time, no state: only the patterns,
-- the party list and the player's name. Also reads the `pssa` party block (requirement 32).
rmqol = rmqol or {}
rmqol.protlib = rmqol.protlib or {}
local M = {}
rmqol.protlib.match = M

local YOU = { you = true, yourself = true, your = true }

-- The captured name as a record key: "self", the name as the game wrote it, or nil (not tracked).
-- party: { [lowercase name] = name as the party list spells it, or true }; me: the player's name in lowercase,
-- or nil. Some spells print a name in lower case: the party list's spelling keeps one record per person.
function M.who(name, party, me)
    if type(name) ~= "string" or name == "" then return nil end
    name = name:gsub("'s$", ""):gsub("'$", "")
    local low = name:lower()
    if YOU[low] or (me and low == me) then return "self" end
    if party[low] then return type(party[low]) == "string" and party[low] or name end
    return nil
end

-- The names in a list such as "Ann, Bob and Cy", or "(*Ann*)" as protect party marks someone already protected.
function M.names(s)
    local out = {}
    s = s:gsub("[%(%)%*]", ""):gsub(" and ", ", ")
    for part in s:gmatch("[^,]+") do
        local n = part:match("^%s*(.-)%s*$")
        if n:match("^%a[%a']*$") then out[#out + 1] = n end
    end
    return out
end

-- Whether a line is the first half of a wrapped name list: only names, commas and "and", ending with a comma
-- or "and" ("Ann, Bob, Cy and").
function M.listStart(line)
    return line ~= nil and line:match("^%a[%a', ]*$") ~= nil and (line:match(",%s*$") or line:match(" and%s*$")) ~= nil
end

-- defs: the result of defs.build. ctx: { party = {[lower] = name|true}, me = lower|nil, prev = the line before }.
-- Returns the hits in pattern order: { id, phase, who, side }, one per (id, phase, who). A pattern that names
-- a list in (?<whos>...) gives one hit per person in it; a wrapped list's first half comes from ctx.prev.
function M.match(defs, line, ctx)
    local tried, cands = {}, {}
    for i = 1, #line - 2 do
        local bucket = defs.index[line:sub(i, i + 2)]
        if bucket then
            for _, e in ipairs(bucket) do
                if not tried[e] then
                    tried[e] = true
                    if line:find(e.key, 1, true) then cands[#cands + 1] = e end
                end
            end
        end
    end
    for _, e in ipairs(defs.always) do cands[#cands + 1] = e end
    table.sort(cands, function(a, b) return a.order < b.order end)
    local hits, seen = {}, {}
    for _, e in ipairs(cands) do
        local caps = e.fn(line)
        if caps then
            local names = { caps.who or "" } -- "" still counts for a self pattern
            if type(caps.whos) == "string" then
                names = M.names((M.listStart(ctx.prev) and (ctx.prev .. " ") or "") .. caps.whos)
            end
            for _, name in ipairs(names) do
                local who = e.side == "self" and "self" or M.who(name, ctx.party, ctx.me)
                local key = who and (e.id .. "\0" .. e.phase .. "\0" .. who)
                if key and not seen[key] then
                    seen[key] = true
                    hits[#hits + 1] = { id = e.id, phase = e.phase, who = who, side = e.side }
                end
            end
        end
    end
    return hits
end

-- A chant line, "You chant '<chant>.'" or "<caster> chants '<chant>.'": the text after the opening quote,
-- and whether the line holds all of it (a long chant wraps onto the next line). Or nil.
function M.chant(line)
    local text = line:match("^You chant '(.*)$") or line:match("^%a[%a%-' ]* chants '(.*)$")
    if not text then return nil end
    local whole = text:sub(-1) == "'"
    if whole then text = text:sub(1, -2) end
    return text, whole
end

function M.isRule(line)
    return line:match("^=====+%s*$") ~= nil
end

-- One `pssa` row, "|Name | ...": the trimmed text before the second |, or nil.
function M.pssaName(line)
    local name = line:match("^|([^|]*)|")
    name = name and name:match("^%s*(.-)%s*$")
    return name ~= "" and name or nil
end

-- Fed every line: a rule line opens a block, rows fill it, the next rule line closes it and the names are
-- returned. Any other line drops a half-read block. state is a table the caller keeps.
function M.pssa(state, line)
    if line:match("^You are not in a party%.") then -- the game's answer to pssa without a party
        state.rows = nil
        return {}
    end
    if M.isRule(line) then
        local done = state.rows
        state.rows = state.rows == nil and {} or nil
        return done
    end
    if not state.rows then return nil end
    local name = M.pssaName(line)
    if not name then state.rows = nil return nil end
    state.rows[#state.rows + 1] = name
end
