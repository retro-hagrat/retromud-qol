-- transport/walk: named walks, "walk <origin> <dest>", built from rmqol.walks (walks.lua).
-- Route data, nicknames and chains come from Froggy's movement scripts (see README).
rmqol = rmqol or {}
rmqol.walks = rmqol.walks or {}
local W = rmqol.walks
rmqol.addHelp("walk [<from> [<to>]]", "walk a named route, or list the places and walks")
rmqol.addHelp("wt [<exit> <name>]", "walk to a world exit; wt alone lists them")

local function copy(t)
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end

local function steps(route)
    local s = rmqol.transport.expand(route)
    return s and #s or math.huge
end

-- <city>sell: from the Adventurer's Guild, "sell carried" at the armor, weapon and general shops, "deposit all" at
-- the bank, and back to the guild. Each shop is walked to and back along its own walk and its reverse, so a city
-- needs only the four walks. A walk that is already written by hand (edonsell) is kept. A shop whose walk cannot
-- be reversed leaves the city without a run.
W.sellCities = { "edon", "ign", "keystone", "saur", "scar", "suthnas" }
local COMPASS = { n = "s", s = "n", e = "w", w = "e", ne = "sw", sw = "ne", nw = "se", se = "nw", u = "d", d = "u" }
function W.addSellRuns(t)
    for _, city in ipairs(W.sellCities) do
        local o = city .. "adv"
        local dests = t[o]
        if dests and not dests[city .. "sell"] then
            local run = {}
            -- a compass step straight after its opposite is dropped with it, e.g. the way back from one shop
            -- followed by the way out to the next
            local function add(step)
                if run[#run] and COMPASS[step] == run[#run] then run[#run] = nil else run[#run + 1] = step end
            end
            for _, shop in ipairs({ { "armor", "sell carried" }, { "weapon", "sell carried" },
                { "general", "sell carried" }, { "bank", "deposit all" } }) do
                local there = dests[city .. shop[1]]
                local out = there and rmqol.transport.expand(there)
                local back = there and W.reverse(there, o)
                if not (out and back) then run = nil break end
                for _, st in ipairs(out) do add(st) end
                run[#run + 1] = shop[2]
                for _, st in ipairs(back) do add(st) end
            end
            if run then dests[city .. "sell"] = table.concat(run, ";") end
        end
    end
end

-- Applies W.nicknames, W.originAliases and W.chains to W.routes. Returns { [origin] = { [dest] = route } }.
-- An origin alias shares its origin's table. Every origin and alias can reach itself with "".
function W.build()
    local t = {}
    for o, dests in pairs(W.routes) do t[o] = copy(dests) end
    W.addSellRuns(t)
    for o, nicks in pairs(W.nicknames) do
        for nick, dest in pairs(nicks) do
            if t[o] and t[o][dest] then t[o][nick] = t[o][dest] end
        end
    end
    for alias, o in pairs(W.originAliases) do t[alias] = t[o] end
    for name, dests in pairs(t) do dests[name] = "" end
    -- chain {to, from}: every walk from `from` also starts at `to`, by first walking to `from`.
    -- An existing walk is replaced only by one with fewer steps. The chains are applied again until nothing
    -- changes, so a chain gets the walks that a later chain adds to its `from`, whatever the order. This ends:
    -- each change adds a destination or makes a walk shorter.
    local changed = true
    while changed do
        changed = false
        for _, c in ipairs(W.chains) do
            local to, from = t[c[1]], t[c[2]]
            local base = to and to[c[2]]
            if base and from then
                for dest, route in pairs(from) do
                    local new = route == "" and base or (base == "" and route or base .. ";" .. route)
                    if not to[dest] or steps(new) < steps(to[dest]) then to[dest] = new; changed = true end
                end
            end
        end
    end
    W.table = t
    return t
end

local WIDTH = 80 -- longest output line

-- Names in columns, read downwards, as many columns as fit in WIDTH with a 2-space indent and 2-space gaps.
function W.columns(names)
    local w = 1
    for _, n in ipairs(names) do if #n > w then w = #n end end
    local cols = math.max(1, math.floor(WIDTH / (w + 2)))
    local rows = math.ceil(#names / cols)
    local lines = {}
    for r = 1, rows do
        local cells = {}
        for c = 0, cols - 1 do
            local n = names[c * rows + r]
            if n then cells[#cells + 1] = n .. string.rep(" ", w - #n) end
        end
        lines[#lines + 1] = ("  " .. table.concat(cells, "  ")):gsub("%s+$", "")
    end
    return lines
end

-- "prefix a, b, c" wrapped at WIDTH; continuation lines are indented by 4.
function W.wrap(prefix, items)
    local lines, line = {}, prefix
    for i, it in ipairs(items) do
        local piece = it .. (i < #items and "," or "")
        if #line + 1 + #piece > WIDTH and line ~= prefix and line ~= "    " then
            lines[#lines + 1] = line
            line = "    " .. piece
        else
            line = line .. (line == prefix and prefix ~= "" and " " or (line == "    " and "" or " ")) .. piece
        end
    end
    lines[#lines + 1] = line
    return lines
end

-- Other names (destination nicknames and origin aliases): name -> list of the names they stand for.
local function otherNames()
    local m = {}
    local function add(nick, main)
        m[nick] = m[nick] or {}
        m[nick][#m[nick] + 1] = main
    end
    for _, nicks in pairs(W.nicknames) do for nick, main in pairs(nicks) do add(nick, main) end end
    for alias, o in pairs(W.originAliases) do add(alias, o) end
    return m
end

-- Splits { name = route } into sorted main names and sorted "other = main" lines. A name is folded into
-- another only when both lead to the same walk. Empty walks ("already there") are left out.
function W.fold(map)
    local other, main, folded = otherNames(), {}, {}
    for n, r in pairs(map) do
        if r ~= "" then
            local into
            for _, m in ipairs(other[n] or {}) do
                if m ~= n and map[m] == r then into = m end
            end
            if into then folded[#folded + 1] = n .. " = " .. into else main[#main + 1] = n end
        end
    end
    table.sort(main)
    table.sort(folded)
    return main, folded
end

-- Lines listing `map` under `title`, keeping only names that contain `filter` (plain text) when given.
local function listing(title, map, filter, role)
    if filter then
        local kept = {}
        for n, r in pairs(map) do
            if n:find(filter, 1, true) then kept[n] = r end
        end
        map = kept
    end
    local main, folded = W.fold(map)
    if #main == 0 then return {} end
    local lines = {}
    if title then lines[1] = rmqol.c("heading", title) end
    for _, l in ipairs(W.columns(main)) do lines[#lines + 1] = rmqol.c(role or "name", l) end
    if #folded > 0 then
        for _, l in ipairs(W.wrap("  other names:", folded)) do lines[#lines + 1] = rmqol.c("dim", l) end
    end
    return lines
end

-- { origin = route } for every origin whose walk to `place` can be walked backwards from `place`,
-- leaving out those `place` has a direct walk to.
local function backTo(t, place)
    local m = {}
    for o, ds in pairs(t) do
        if o ~= place and ds[place] and ds[place] ~= "" and not (t[place] and t[place][o])
            and W.reverse(ds[place], o) then
            m[o] = ds[place]
        end
    end
    return m
end

-- Lines describing where `place` leads: direct walks and reversed walks, filtered by `filter`.
function W.describe(place, filter)
    local t = W.table or W.build()
    local lines = listing(("from %s:"):format(place), t[place] or {}, filter)
    for _, l in ipairs(listing(("back from %s (reversed walks):"):format(place), backTo(t, place), filter, "reversed")) do
        lines[#lines + 1] = l
    end
    return lines
end

-- shortcut: cecho has no escape for "<", so typed text that names a colour (<red>) is drawn in it; harmless.
local function esc(s) return tostring(s) end

-- Opposite of each step, for reversing a walk. From Froggy's movement scripts. Some named exits are only right
-- where Froggy used them: "leave" -> "tower", "deeper" -> "w", "alcove" -> "out", "bridge" -> "off".
W.opposite = {
    n = "s", s = "n", e = "w", w = "e", ne = "sw", sw = "ne", nw = "se", se = "nw", u = "d", d = "u",
    north = "s", south = "n", east = "w", west = "e", northeast = "sw", southwest = "ne", northwest = "se",
    southeast = "nw", up = "d", down = "u",
    ["in"] = "out", out = "in", enter = "out", valley = "leave", tower = "leave", path = "leave", leave = "tower",
    downstairs = "upstairs", upstairs = "downstairs", cave = "away", away = "cave", fore = "aft", aft = "fore",
    starboard = "port", port = "starboard", sanctum = "antechamber", antechamber = "sanctum", deeper = "w",
    alcove = "out", bridge = "off", invis = "invis", gate = "gate", ferry = "ferry",
}

-- Where the way back differs from W.opposite, per origin: { prefix, { [step number] = way back } }. A rule applies
-- to the routes that start with its prefix. From sauradv: the first `out` leaves the foyer for the street, and the
-- street's way back in is `adv`, not `in` (truthswb.c). The seventh `s` of "n;out;2 e;7 s" walks from sun1 onto the
-- gate tile outside the south gate, and the way back in from that tile is `gate`, not `n` (virtual/server.c). The
-- Edon and Keystone gate tiles are the same: their walks into the city start with `gate` (walked 2026-12-23).
W.reverseAs = {
    sauradv = {
        { "n;out", { [2] = "adv" } },
        { "n;out;2 e;7 s", { [2] = "adv", [11] = "gate" } },
    },
    -- the gate tile outside the city is left by its own exit `gate`, also the way in from the last step to it
    edonadv = { { "2 s;7 w", { [9] = "gate" } } },
    keystoneadv = { { "n;e;3 n", { [5] = "gate" } } },
}

-- The steps of `route` walked backwards. Returns nil, why if a step has no known opposite.
-- `origin` is where the route starts, for W.reverseAs.
function W.reverse(route, origin)
    local s, why = rmqol.transport.expand(route)
    if not s then return nil, why end
    local over = {}
    for _, rule in ipairs(W.reverseAs[W.originAliases[origin or ""] or origin or ""] or {}) do
        local pre = rmqol.transport.expand(rule[1])
        local same = #pre <= #s
        for i = 1, #pre do same = same and pre[i]:lower() == s[i]:lower() end
        if same then for i, way in pairs(rule[2]) do over[i] = way end end
    end
    local back = {}
    for i = #s, 1, -1 do
        local o = over[i] or W.opposite[s[i]:lower()]
        if not o then return nil, ("cannot reverse step '%s'"):format(s[i]) end
        back[#back + 1] = o
    end
    return back
end

-- Output is cecho markup in the colours of rmqol.colors, tagged [walk]. Only the first line carries the tag.
function W.say(text, level)
    rmqol.say("walk", text, level)
end

local function walkSteps(s, label, send, out)
    out(("%s: %d steps"):format(label, #s), "ok")
    for _, c in ipairs(s) do send(c, false) end
    return true
end

-- The `walk` alias. `out` prints and `send` sends a command; both default to Mudlet's.
--   walk                      usage and the list of origins
--   walk <origin>             the destinations from an origin
--   walk <origin> <dest>      a named walk (dest may contain spaces)
--   walk <dest> <origin>      the walk from origin to dest, reversed, when there is no direct walk
--   walk <route>              a route typed directly; it must contain ";" or ","
function W.run(text, send, out)
    send, out = send or _G.send, out or W.say
    local t = W.table or W.build()
    text = (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    if text == "" then
        local lines = { rmqol.c("heading", "places to walk from") .. rmqol.c("dim", " (walk <place> shows where it leads)") }
        for _, l in ipairs(listing(nil, t)) do lines[#lines + 1] = l end
        out(table.concat(lines, "\n"), "info")
        return false
    end
    if text:find("[;,]") then
        local s, why = rmqol.transport.expand(text)
        if not s then out(why, "err") return false end
        return walkSteps(s, "route", send, out)
    end
    local from, to = text:match("^(%S+)%s*(.*)$")
    from, to = from:lower(), to:lower()
    local label = esc(from .. " " .. to)
    local all = {}
    for o, ds in pairs(t) do
        all[o] = true
        for d in pairs(ds) do all[d] = true end
    end
    if not all[from] then
        local near = {}
        for n in pairs(all) do if n:find(from, 1, true) then near[#near + 1] = n end end
        table.sort(near)
        local lines = { ("no walks from or to %s."):format(rmqol.c("highlight", esc(from))) }
        if #near > 0 then
            lines[1] = lines[1] .. " Places containing it:"
            for _, l in ipairs(W.columns(near)) do lines[#lines + 1] = rmqol.c("name", l) end
        else
            lines[1] = lines[1] .. " Type walk to list places."
        end
        out(table.concat(lines, "\n"), "err")
        return false
    end
    if to == "" then
        local known = W.describe(from)
        if #known == 0 then known = { ("no walks from %s, and none back from it can be reversed."):format(esc(from)) } end
        out(table.concat(known, "\n"), "info")
        return false
    end
    local route = t[from] and t[from][to]
    local back = not route and t[to] and t[to][from]
    if route == "" or back == "" then
        out(label .. ": you are already there", "info")
        return false
    end
    if route then
        local s, why = rmqol.transport.expand(route)
        if not s then out(why, "err") return false end
        return walkSteps(s, label, send, out)
    end
    if back then
        local s, why = W.reverse(back, to)
        if not s then
            out(("%s: no direct walk, and the walk %s %s %s"):format(label, esc(to), esc(from), why), "err")
            return false
        end
        return walkSteps(s, label .. " (reversed)", send, out)
    end
    -- not a destination: treat it as a filter
    local matches = W.describe(from, to)
    if #matches == 0 then
        out(("no walk %s, and nothing from %s contains %s"):format(label, esc(from), rmqol.c("highlight", esc(to))), "err")
        return false
    end
    table.insert(matches, 1, ("no walk %s. Places containing %s:"):format(label, rmqol.c("highlight", esc(to))))
    out(table.concat(matches, "\n"), "info")
    return false
end
