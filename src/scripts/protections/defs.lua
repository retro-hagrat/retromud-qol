-- protections/defs: merge the generated definitions with the overrides, check them, and index their patterns
-- (spec doc/prd/protections.md, 4.1 and requirement 14). Plain Lua: the regex compiler is an argument.
rmqol = rmqol or {}
rmqol.protlib = rmqol.protlib or {}
local D = {}
rmqol.protlib.defs = D

D.SIDES = { "self", "party" }
D.PHASES = { "on", "warn", "off", "active" }
local PHASE = { on = true, warn = true, off = true, active = true }
local COPIED = { "label", "kind", "duration", "warn", "chant", "refresh", "clears", "maxAge", "handle", "hidden" }
local HIDDEN = { all = true, self = true, party = true }

local function copyPatterns(sides)
    local out = {}
    for _, side in ipairs(D.SIDES) do
        if type(sides[side]) == "table" then
            out[side] = {}
            for ph, list in pairs(sides[side]) do
                if type(list) == "table" then
                    out[side][ph] = {}
                    for i, p in ipairs(list) do out[side][ph][i] = p end
                else
                    out[side][ph] = list -- left for check() to reject
                end
            end
        end
    end
    return out
end

local function copyDef(g)
    local d = copyPatterns(g)
    d.id = g.id
    for _, k in ipairs(COPIED) do d[k] = g[k] end
    return d
end

-- Applies one override entry (spec requirement 7) to a copy of a definition, or builds a new one.
local function applyOverride(d, o, id)
    d = d or { id = id }
    for _, k in ipairs(COPIED) do
        if o[k] ~= nil then d[k] = o[k] end
    end
    if type(o.add) == "table" then
        for side, phases in pairs(copyPatterns(o.add)) do
            d[side] = d[side] or {}
            for ph, list in pairs(phases) do
                d[side][ph] = d[side][ph] or {}
                for _, p in ipairs(list) do table.insert(d[side][ph], p) end
            end
        end
    end
    for _, side in ipairs(D.SIDES) do
        if o[side] and not o.add then d[side] = copyPatterns(o)[side] end -- a whole new definition
    end
    local drop = {}
    for _, p in ipairs(o.drop or {}) do drop[p] = true end
    local move = o.move or {}
    for _, side in ipairs(D.SIDES) do
        local phases = d[side]
        if phases then
            local moved = {}
            for ph, list in pairs(phases) do
                local keep = {}
                for _, p in ipairs(list) do
                    if move[p] then
                        moved[#moved + 1] = { move[p], p }
                    elseif not drop[p] then
                        keep[#keep + 1] = p
                    end
                end
                phases[ph] = keep
            end
            for _, m in ipairs(moved) do
                phases[m[1]] = phases[m[1]] or {}
                table.insert(phases[m[1]], m[2])
            end
        end
    end
    return d
end

-- The problem with a definition (spec requirements 2-4), or nil. Compiles every pattern with `compile`.
local function check(d, compile, compiled)
    if type(d.id) ~= "string" or not d.id:match("^[a-z0-9_%-]+$") then return "id must be lowercase, no spaces" end
    if type(d.label) ~= "string" or d.label == "" then return "no label" end
    if d.kind ~= "buff" and d.kind ~= "debuff" then return "kind must be buff or debuff" end
    for _, k in ipairs({ "duration", "warn", "maxAge" }) do
        local v = d[k]
        if v ~= nil and not (k == "maxAge" and v == false) and (type(v) ~= "number" or v <= 0) then
            return k .. " must be a positive number"
        end
    end
    if d.handle ~= nil and type(d.handle) ~= "function" then return "handle must be a function" end
    if d.chant ~= nil and (type(d.chant) ~= "string" or d.chant == "") then return "chant must be text" end
    if d.hidden ~= nil and not HIDDEN[d.hidden] then return "hidden must be all, self or party" end
    if not d.self and not d.party then return "needs self or party patterns" end
    for _, side in ipairs(D.SIDES) do
        for ph, list in pairs(d[side] or {}) do
            if not PHASE[ph] then return ("%s.%s is not a phase"):format(side, tostring(ph)) end
            if type(list) ~= "table" then return ("%s.%s must be a list"):format(side, ph) end
            for _, p in ipairs(list) do
                if type(p) ~= "string" then return ("%s.%s holds a non-string"):format(side, ph) end
                if side == "party" and not (p:find("(?<who>", 1, true) or p:find("(?<whos>", 1, true)) then
                    return "party pattern without (?<who>...) or (?<whos>...): " .. p
                end
                local fn, err = compile(p)
                if not fn then return ("pattern does not compile: %s (%s)"):format(p, tostring(err)) end
                compiled[p] = fn
            end
        end
    end
    return nil
end

-- The longest run of text every line the pattern matches must contain, or nil.
-- Groups, classes and escapes like \w end a run; a literal made optional by ?, * or {0 is dropped.
function D.fixedText(p)
    if p:find("(?i)", 1, true) then return nil end
    local best, run, i, n = "", "", 1, #p
    if p:sub(1, 1) == "^" then i = 2 end
    local depth, k = 0, i
    while k <= n do -- a top-level | means no text is required
        local c = p:sub(k, k)
        if c == "\\" then k = k + 1
        elseif c == "(" then depth = depth + 1
        elseif c == ")" then depth = depth - 1
        elseif c == "|" and depth == 0 then return nil end
        k = k + 1
    end
    local function stop()
        if #run > #best then best = run end
        run = ""
    end
    while i <= n do
        local c = p:sub(i, i)
        if c == "\\" then
            local e = p:sub(i + 1, i + 1)
            if e:match("%w") then stop() else run = run .. e end
            i = i + 2
        elseif c == "(" or c == "[" then
            stop()
            local close, depth2, j = c == "(" and ")" or "]", 1, i + 1
            while j <= n and depth2 > 0 do
                local cj = p:sub(j, j)
                if cj == "\\" then j = j + 1
                elseif c == "(" and cj == "(" then depth2 = depth2 + 1
                elseif cj == close then depth2 = depth2 - 1 end
                j = j + 1
            end
            i = j
        elseif c:match("[%.%$%^|]") then
            stop()
            i = i + 1
        elseif c == "?" or c == "*" or c == "{" then
            run = run:sub(1, -2) -- the char before is optional
            stop()
            if c == "{" then i = (p:find("}", i, true) or n) + 1 else i = i + 1 end
        elseif c == "+" then
            stop()
            i = i + 1
        else
            run = run .. c
            i = i + 1
        end
    end
    stop()
    return best ~= "" and best or nil
end

-- generated: list of definitions; overrides: { [id] = entry }; compile(pattern) -> fn(line) -> captures|nil.
-- Returns { list, byId, errors, entries, index, always }. entries are { fn, pattern, id, side, phase, order }.
function D.build(generated, overrides, compile)
    local byId, list, errors = {}, {}, {}
    local seen = {}
    for _, g in ipairs(generated or {}) do
        local id = g.id
        if seen[id] then
            errors[#errors + 1] = ("%s: id used twice"):format(tostring(id))
        else
            seen[id] = true
            list[#list + 1] = copyDef(g)
        end
    end
    local pos = {}
    for i, d in ipairs(list) do pos[d.id] = i end
    local newIds = {}
    for id in pairs(overrides or {}) do
        if not pos[id] then newIds[#newIds + 1] = id end
    end
    table.sort(newIds)
    for _, id in ipairs(newIds) do list[#list + 1] = false; pos[id] = #list end
    for id, o in pairs(overrides or {}) do
        local i = pos[id]
        if type(o) ~= "table" then
            errors[#errors + 1] = ("%s: override must be a table"):format(id)
            list[i] = list[i] or false
        elseif o.skip then
            list[i] = false
        else
            list[i] = applyOverride(list[i] or nil, o, id)
        end
    end
    local out, compiled = {}, {}
    for _, d in ipairs(list) do
        if d then
            local err = check(d, compile, compiled)
            if err then
                errors[#errors + 1] = ("%s: %s"):format(tostring(d.id), err)
            else
                out[#out + 1] = d
                byId[d.id] = d
            end
        end
    end
    local entries, index, always = {}, {}, {}
    for _, d in ipairs(out) do
        for _, side in ipairs(D.SIDES) do
            for _, ph in ipairs(D.PHASES) do
                for _, p in ipairs((d[side] or {})[ph] or {}) do
                    local e = { fn = compiled[p], pattern = p, id = d.id, side = side, phase = ph,
                                order = #entries + 1, key = D.fixedText(p) }
                    entries[#entries + 1] = e
                    if e.key and #e.key >= 3 then
                        local tri = e.key:sub(1, 3)
                        index[tri] = index[tri] or {}
                        table.insert(index[tri], e)
                    else
                        always[#always + 1] = e
                    end
                end
            end
        end
    end
    return { list = out, byId = byId, errors = errors, entries = entries, index = index, always = always }
end

-- Whether records of this protection on `who` are kept (spec requirement 2, `hidden`). A hidden protection still
-- takes part in matching and resolving, so that its casts are not taken for another protection's.
function D.shown(d, who)
    local h = d and d.hidden
    return not (h == "all" or (h == "self" and who == "self") or (h == "party" and who ~= "self"))
end

-- Whether the player can see an `off` line for this protection on `who` (spec requirement 21).
function D.offVisible(d, who)
    local side = who == "self" and d.self or d.party
    return side ~= nil and side.off ~= nil and #side.off > 0
end
