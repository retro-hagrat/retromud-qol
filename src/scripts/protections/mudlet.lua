-- protections/mudlet: the adapter, the only module that touches Mudlet (spec 5.1). The catch-all trigger
-- calls rmqol.prots.line, the `prot` alias calls rmqol.prots.cmd. It keeps one timer for the nearest
-- deadline, saves state to the package folder and raises the events of the contract (spec 4.10).
rmqol = rmqol or {}
rmqol.protlib = rmqol.protlib or {}
rmqol.timers = rmqol.timers or {} -- temp timer IDs, kept across reruns so the old ones can be killed
local L = rmqol.protlib
local P = {}
rmqol.prots = P
P.contract = 1
rmqol.addHelp("prot [self|<name>]", "protections and debuffs of you and your party; prot help for more")

local SAVE_DELAY = 5
local A = {} -- the running engine: defs, state, resolve, settings, party
P.engine = A -- for tests and debugging; not part of the contract

local function now() return getEpoch and getEpoch() or os.time() end
-- Mudlet deletes the package folder on uninstall, and an update is an uninstall, so settings live in a
-- folder of their own that survives it (AGENTS.md), and so does the party list. Records are short-lived and
-- stay in the package folder.
local KEEP = { ["prots_settings.lua"] = true, ["prots_party.lua"] = true }
local function dir(name)
    return getMudletHomeDir() .. (KEEP[name] and "/retromud-qol-settings" or "/retromud-qol")
end
local function file(name) return dir(name) .. "/" .. name end

-- Inside the trigger the game's line is not finished, so text printed then would join its end. Lines are
-- queued while the trigger runs and printed just after it.
local function flush()
    rmqol.timers.protsFlush = nil
    local q = A.queue or {}
    A.queue = nil
    for _, m in ipairs(q) do rmqol.say("prot", m[1], m[2]) end
end

local function say(text, level)
    if A.inLine then
        A.queue = A.queue or {}
        table.insert(A.queue, { text, level })
        if not rmqol.timers.protsFlush then rmqol.timers.protsFlush = tempTimer(0, flush) end
    else
        if A.queue then -- keep the order lines happened in
            if rmqol.timers.protsFlush then killTimer(rmqol.timers.protsFlush) end
            flush()
        end
        rmqol.say("prot", text, level)
    end
end

local function lines(list)
    say(list[1])
    for i = 2, #list do cecho(list[i] .. "\n") end
end

local function killTimer_(name)
    if rmqol.timers[name] then pcall(killTimer, rmqol.timers[name]) end
    rmqol.timers[name] = nil
end

local function readFile(name)
    local f = io.open(file(name), "r")
        or (KEEP[name] and io.open(getMudletHomeDir() .. "/retromud-qol/" .. name, "r")) -- before 0.0.2
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

local function writeFile(name, text)
    if lfs and not lfs.attributes(dir(name)) then lfs.mkdir(dir(name)) end
    local f, err = io.open(file(name), "w")
    if not f then say("could not save " .. name .. ": " .. tostring(err), "err") return end
    f:write(text)
    f:close()
end

local function saveSettings()
    writeFile("prots_settings.lua", L.store.dump(A.settings))
end

local function saveNow()
    killTimer_("protsSave")
    if not A.state then return end
    writeFile("prots_state.lua", L.store.dump({ records = A.state.records }))
    writeFile("prots_party.lua", L.store.dump(A.partyNames))
end

local function dirty()
    if not rmqol.timers.protsSave then
        rmqol.timers.protsSave = tempTimer(SAVE_DELAY, saveNow)
    end
end

local function emit(changes)
    for _, ch in ipairs(changes) do
        say(L.view.change(ch, A.defs.byId[ch.id], now()))
        raiseEvent("rmqol.onProt", ch.who, ch.id, ch.state, ch.cause)
    end
    if changes.error then say(changes.error, "err") end
    if #changes > 0 then dirty() end
end

local schedule

local function onTimer()
    rmqol.timers.protsTick = nil
    local t = now()
    L.resolve.tick(A.resolve, t)
    emit(L.state.tick(A.state, t))
    schedule()
end

-- One timer, set to the nearest deadline of every record and every held or pending hit (requirement 24).
function schedule()
    killTimer_("protsTick")
    local a, b = L.state.nextDeadline(A.state), L.resolve.nextDeadline(A.resolve)
    local t = a and b and math.min(a, b) or a or b
    if t then rmqol.timers.protsTick = tempTimer(math.max(0.05, t - now()), onTimer) end
end

local function query()
    return { me = A.me, party = A.party, prev = A.prevLine, active = function(who, id) return L.state.isActive(A.state, who, id) end }
end

local function applyAll(hits, t)
    for _, h in ipairs(hits) do emit(L.state.apply(A.state, h)) end
    if #hits > 0 then emit(L.state.tick(A.state, t)) end -- hits settled late may be past a deadline
end

local function setParty(names)
    A.partyNames, A.party = names, {}
    for _, n in ipairs(names) do A.party[n:lower()] = n end
    raiseEvent("rmqol.onParty", names)
    if A.waitingPssa then
        A.waitingPssa = false
        say(#names > 0 and ("party: " .. table.concat(names, ", ")) or "party: nobody")
    end
    dirty()
end

-- Colour the current line by its hits (requirement 45): only when they agree on phase and kind.
local PHASE_ROLE = { on = "ok", active = "ok", warn = "warn", off = "err" }
local function highlight(hits)
    if not A.settings.highlight then return end
    local role
    for _, h in ipairs(hits) do
        local d = A.defs.byId[h.id]
        local r = d.kind == "debuff" and "debuff" or PHASE_ROLE[h.phase]
        if role and r ~= role then return end
        role = r
    end
    if role and selectCurrentLine then
        selectCurrentLine()
        fg(rmqol.colors[role])
        resetFormat()
        deselect()
    end
end

local function onLine(text)
    A.prevLine, A.lastLine = A.lastLine, text
    local names = L.match.pssa(A.pssaState, text)
    if names then setParty(names) end
    local chant, whole = L.match.chant(text)
    if chant then L.resolve.chanted(A.resolve, chant, whole, now()) return end
    local hits = L.match.match(A.defs, text, query())
    if #hits == 0 then return end
    highlight(hits)
    local t = now()
    applyAll(L.resolve.feed(A.resolve, hits, t, query(), text), t)
    schedule()
end

-- Every game line, from the catch-all trigger. An error is reported, never raised into the trigger.
function P.line(text)
    if not A.started then return end
    A.inLine = true
    local ok, err = pcall(onLine, text)
    A.inLine = false
    if not ok then say("error: " .. tostring(err), "err") end
end

local function hints()
    local out = {}
    if not A.settings.name then out[#out + 1] = "set your character's name with: prot name <name>" end
    if #A.partyNames == 0 then out[#out + 1] = "the party list is empty: run prot pssa" end
    local pending = 0
    for _, u in ipairs(A.resolve.unknown) do if u.pending then pending = pending + 1 end end
    if pending > 0 then out[#out + 1] = ("%d unresolved, see prot unknown"):format(pending) end
    return out
end

-- A definition by id or by label, ignoring case ("body_armor" or "Body Armor").
local function lookup(name)
    if A.defs.byId[name] then return A.defs.byId[name] end
    local low = name:lower():gsub("_", " ")
    for _, d in ipairs(A.defs.list) do
        if d.label:lower() == low or d.id == name:lower() then return d end
    end
end

local function setTime(kind, name, value)
    local d = lookup(name)
    if not d then say(("no protection called %s"):format(name), "err") return end
    local id = d.id
    local v
    if value == "default" then v = nil
    elseif value == "off" then v = false
    else
        v = tonumber(value)
        if not v or v <= 0 then
            say(("prot %s %s <seconds>|default|off"):format(kind == "duration" and "time" or "warn", id), "err")
            return
        end
    end
    A.settings[kind][id] = v
    saveSettings()
    local shown = kind == "duration" and L.state.duration(A.state, id) or L.state.warnTime(A.state, id)
    say(("%s %s: %s%s"):format(d.label, kind == "duration" and "duration" or "warning",
        shown and (shown .. " s") or "off", v == nil and " (default)" or ""), "ok")
end

-- The watch list (requirement 55): ids in the player's order, for the GUI.
function P.watch()
    local out = {}
    for _, id in ipairs(A.settings and A.settings.watch or {}) do
        if A.defs.byId[id] then out[#out + 1] = id end
    end
    return out
end

-- `prot watch <name> [<position>]` adds or moves a protection; `prot unwatch <name>` removes it.
local function setWatch(on, name)
    if name == "" then say(on and "prot watch [<name> [<position>]]" or "prot unwatch <name>", "err") return end
    local d, pos = lookup(name), nil
    if not d and on then -- a trailing number is the position, unless it is part of the name
        local n, p = name:match("^(.-)%s+(%d+)$")
        if n then d, pos = lookup(n), tonumber(p) end
    end
    if not d then say(("no protection called %s"):format(name), "err") return end
    local list, at = A.settings.watch, nil
    for i, id in ipairs(list) do if id == d.id then at = i end end
    if not (on and at and not pos) then -- watching again without a position keeps its place
        if at then table.remove(list, at) end
        if on then table.insert(list, math.max(1, math.min(pos or #list + 1, #list + 1)), d.id) end
    end
    saveSettings()
    raiseEvent("rmqol.onProtWatch", P.watch())
    at = nil
    for i, id in ipairs(P.watch()) do if id == d.id then at = i end end
    say(on and ("%s watched, number %d"):format(d.label, at or 0) or (d.label .. " not watched"), "ok")
end

local function isPerson(word)
    local low = word:lower()
    if A.party[low] then return true end
    for who in pairs(A.state.records) do if who:lower() == low then return true end end
    return false
end

-- The `prot` alias (spec requirement 42-46).
function P.cmd(args)
    if not A.started then say("not started yet", "warn") return end
    args = (args or ""):match("^%s*(.-)%s*$")
    local word, rest = args:match("^(%S+)%s*(.*)$")
    word = word and word:lower()
    local t = now()
    if not word then
        lines(L.view.summary(A.state.records, A.defs, t, nil, hints()))
    elseif word == "help" then
        lines(L.view.help())
    elseif word == "unknown" then
        lines(L.view.unknown(A.resolve.unknown, A.defs, t))
    elseif word == "time" or word == "warn" then
        local name, value = rest:match("^(.-)%s+(%S+)$") -- the name may have spaces: "Body Armor 600"
        if not name or name == "" then say(("prot %s <id or name> <seconds>|default|off"):format(word), "err") return end
        setTime(word == "time" and "duration" or "warn", name, value:lower())
    elseif word == "watch" and rest == "" then
        local labels = {}
        for i, id in ipairs(P.watch()) do labels[#labels + 1] = i .. " " .. A.defs.byId[id].label end
        say(#labels > 0 and ("watching: " .. table.concat(labels, ", ")) or "watching nothing: prot watch <name>")
    elseif word == "watch" or word == "unwatch" then
        setWatch(word == "watch", rest)
    elseif word == "reset" then
        local who = rest ~= "" and rest or nil
        local changes = L.state.reset(A.state, who)
        L.resolve.reset(A.resolve, who)
        if #changes == 0 then say("nothing to reset") end
        emit(changes)
        schedule()
    elseif word == "name" then
        if rest == "" then say("your name: " .. (A.settings.name or "not set")) return end
        A.settings.name, A.me = rest, rest:lower()
        saveSettings()
        raiseEvent("rmqol.onProtWatch", P.watch()) -- a display redraws the player's row now (gui PROT-017)
        say("your name is " .. rest, "ok")
    elseif word == "pssa" then
        A.waitingPssa = true
        send("pssa")
    elseif word == "highlight" then
        if rest ~= "on" and rest ~= "off" then say("prot highlight on|off", "err") return end
        A.settings.highlight = rest == "on"
        saveSettings()
        say("highlighting " .. rest, "ok")
    elseif word == "self" or isPerson(word) then
        lines(L.view.summary(A.state.records, A.defs, t, word == "self" and "self" or args, {}))
    else
        say("unknown command: see prot help", "err")
    end
end

-- Copies only (requirement 54).
function P.get(who)
    if not A.started then return {} end
    return L.state.get(A.state, who)
end

function P.defs()
    local out = {}
    for id, d in pairs(A.defs and A.defs.byId or {}) do
        if d.hidden ~= "all" then out[id] = { id = d.id, label = d.label, kind = d.kind, duration = d.duration } end
    end
    return out
end

-- The name set with `prot name` (requirement 56), or nil.
function P.me()
    return A.started and A.settings.name or nil
end

local function loadSaved(name)
    local s = readFile(name)
    if not s then return nil end
    local v, err = L.store.load(s)
    if not v then say(("could not read %s, starting without it: %s"):format(name, tostring(err)), "warn") end
    return v
end

local function compile(p)
    local ok, r = pcall(rex.new, p)
    if not ok or not r then return nil, r end
    return function(line)
        local s, _, caps = r:tfind(line)
        return s and caps or nil
    end
end

local function halt()
    killTimer_("protsTick")
    killTimer_("protsSave")
    killTimer_("protsFlush")
    A.queue = nil
    A.started = false
end

function P.stop()
    if A.started then saveNow() end
    halt()
end

function P.start()
    halt() -- not stop(): saving here would overwrite the file about to be read
    local data = rmqol.protDefs or {}
    A.defs = L.defs.build(data.generated, data.overrides, compile)
    for _, e in ipairs(A.defs.errors) do say("definition rejected: " .. e, "err") end
    A.settings = L.store.settings(loadSaved("prots_settings.lua"))
    A.me = A.settings.name and A.settings.name:lower()
    local saved = loadSaved("prots_state.lua") or {}
    A.state = L.state.new(A.defs, A.settings, L.store.records(saved.records))
    A.resolve = L.resolve.new(A.defs)
    A.pssaState = {}
    A.partyNames, A.party = L.store.names(loadSaved("prots_party.lua") or saved.party), {} -- state: before 0.0.3
    for _, n in ipairs(A.partyNames) do A.party[n:lower()] = n end
    A.started = true
    for _, id in ipairs(A.handlers or {}) do killAnonymousEventHandler(id) end
    A.handlers = {
        rmqol.on("sysDisconnectionEvent", saveNow),
        rmqol.on("sysExitEvent", saveNow),
    }
    emit(L.state.tick(A.state, now())) -- records whose deadlines passed while Mudlet was closed
    schedule()
    raiseEvent("rmqol.onProtsReady")
end

rmqol.atStop("prots", function()
    raiseEvent("rmqol.onProtsGone")
    P.stop()
end)
rmqol.on("sysLoadEvent", function() P.start() end)
rmqol.on("sysInstallPackage", function(_, pkg) if pkg == rmqol.name then P.start() end end)
