-- Tests for src/scripts/protections/mudlet.lua, the adapter, with a fake Mudlet: the trigger and alias entry
-- points, the one timer, saving and loading, events, highlighting, and the uninstall cycle (AGENTS.md).
-- Run: sh test/run.sh
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local H = dofile(root .. "/test/prots_lib.lua")(root)
local eq = H.eq
local dir = root .. "/src/scripts/"

---------------------------------------------------------------- fake Mudlet
local clock, home = 1000, os.tmpname()
os.remove(home)
os.execute("mkdir -p '" .. home .. "/retromud-qol' '" .. home .. "/retromud-qol-settings'")
local handlers, nextId, timers, nextTimer = {}, 0, {}, 0
local printed, events, sent, colours = {}, {}, {}, {}
function getEpoch() return clock end
function getMudletHomeDir() return home end
function registerAnonymousEventHandler(event, fn)
    nextId = nextId + 1
    handlers[nextId] = { event = event, fn = fn }
    return nextId
end
function killAnonymousEventHandler(id) handlers[id] = nil end
function raiseEvent(event, ...)
    events[#events + 1] = { event, ... }
    local ids = {}
    for id, h in pairs(handlers) do if h.event == event then ids[#ids + 1] = id end end
    table.sort(ids)
    for _, id in ipairs(ids) do if handlers[id] then handlers[id].fn(event, ...) end end
end
function tempTimer(seconds, fn)
    nextTimer = nextTimer + 1
    timers[nextTimer] = { at = clock + seconds, fn = fn }
    return nextTimer
end
function killTimer(id) timers[id] = nil end
function cecho(text) -- drops colour tags only, as Mudlet does; other <text> prints as it is
    printed[#printed + 1] = (text:gsub("<([%w_]+)>", function(n)
        if n == "reset" then return "" end
        for _, v in pairs(rmqol.colors) do if v == n then return "" end end
    end):gsub("\n$", ""))
end
function send(cmd) sent[#sent + 1] = cmd end
function selectCurrentLine() end
function fg(c) colours[#colours + 1] = c end
function resetFormat() end
function deselect() end

local function count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end
-- Moves the clock, firing timers that fall due in order, as Mudlet would.
local function advance(to)
    while true do
        local best
        for id, t in pairs(timers) do
            if t.at <= to and (not best or t.at < timers[best].at) then best = id end
        end
        if not best then break end
        local t = timers[best]
        timers[best] = nil
        clock = math.max(clock, t.at)
        t.fn()
    end
    clock = to
end
local function last(n) return printed[#printed - (n or 0)] end
-- A game line through the trigger; then the zero-delay timer prints what the line queued.
local function feed(text)
    rmqol.prots.line(text)
    advance(clock)
end
local function eventsNamed(name)
    local out = {}
    for _, e in ipairs(events) do if e[1] == name then out[#out + 1] = e end end
    return out
end

local function install()
    dofile(dir .. "core/colors.lua")
    dofile(dir .. "core/lifecycle.lua")
    for _, m in ipairs({ "defs_generated", "defs_overrides", "defs", "match", "resolve", "state", "view",
                         "store", "mudlet" }) do
        dofile(dir .. "protections/" .. m .. ".lua")
    end
    rmqol.protDefs.generated = H.DEFS -- made-up definitions; the real ones are in prots_data_test.lua
end

---------------------------------------------------------------- start
install()
raiseEvent("sysLoadEvent")
local P = rmqol.prots
eq(P.contract, 1, "contract 1")
eq(#eventsNamed("rmqol.onProtsReady"), 1, "ready event")
eq(count(handlers), 5, "lifecycle uninstall + load + install + disconnect + exit handlers; nothing reads typed commands")
for _, h in pairs(handlers) do eq(h.event ~= "sysDataSendRequest", true, "no handler sees what the player types") end
eq(P.get(), {}, "nothing tracked yet")
eq(P.me(), nil, "me() is nil before prot name")
eq(P.defs().stone_skin, { id = "stone_skin", label = "Stone Skin", kind = "buff", duration = 300 }, "defs()")
P.engine.defs.byId.stone_skin.hidden = "all"
eq(P.defs().stone_skin, nil, "defs() leaves out a protection hidden everywhere")
P.engine.defs.byId.stone_skin.hidden = nil

---------------------------------------------------------------- lines, events, highlighting
P.cmd("name Andy")
eq(P.me(), "Andy", "me() returns the name as typed")
eq(#eventsNamed("rmqol.onProtWatch"), 1, "prot name raises onProtWatch so a display redraws")
local n0 = #printed
rmqol.prots.line("Your skin turns to stone.")
eq(#printed, n0, "nothing is printed while the trigger runs (it would join the game's line)")
advance(clock)
eq(last(), "[prot] You: Stone Skin on (5:00)", "a change prints one line, just after")
eq(eventsNamed("rmqol.onProt")[1], { "rmqol.onProt", "self", "stone_skin", "on", "message" }, "onProt event")
eq(colours[#colours], "spring_green", "matched line highlighted green")
eq(P.get("self").stone_skin.endsAt, 1300, "get: endsAt")

feed("You chant 'Iron in the blood and iron in the bone, I stand.'")
clock = 1000.5
feed("You protect yourself.")
eq(last(), "[prot] You: Iron Will on (10:00)", "the chant resolves a shared line")
feed("Nothing happens.")
eq(last(), "[prot] You: Iron Will on (10:00)", "other lines print nothing")

local before = #colours
feed("Stone Skin on Zed is near failing.")
eq(#colours, before, "a line about someone outside the party is not highlighted")

-- the party list from pssa (requirements 32-34)
P.cmd("pssa")
eq(sent[#sent], "pssa", "prot pssa sends pssa")
feed("=========================")
feed("|Bob      | HP: 1/1 | SP: 1/1 | EP: 1/1 |")
feed("=========================")
eq(last(), "[prot] party: Bob", "the names are listed once")
eq(eventsNamed("rmqol.onParty")[1][2], { "Bob" }, "onParty event")
feed("Bob's flesh begins to rot.")
eq(colours[#colours], "hot_pink", "debuff lines are pink")
eq(P.get("Bob").rot.state, "on", "party member tracked")

---------------------------------------------------------------- the one timer
local function timerCount() return count(timers) end
advance(1280)
eq(P.get("self").stone_skin.state, "falling", "the timer moves records on")
eq(last(), "[prot] You: Stone Skin falling (0:20)", "and prints the change")
eq(timerCount() <= 2, true, "one tick timer (plus at most the save timer)")
advance(1304)
eq(P.get("self").stone_skin.state, "overdue", "overdue")
feed("The protection of Stone Skin wears off.")
eq(last(), "[prot] You: Stone Skin fell", "off line")
eq(P.get("self").stone_skin, nil, "off records are left out of get")

---------------------------------------------------------------- commands
printed = {}
P.cmd("")
eq(printed[1], "[prot] Protections (2 people)", "prot")
eq(printed[3], "  You", "You first")
P.cmd("bob")
eq(printed[#printed], "    Rot              on        (no timer)", "prot <name>")
P.cmd("time stone skin 60")
eq(last(), "[prot] Stone Skin duration: 60 s", "prot time by label")
P.cmd("time stone_skin default")
eq(last(), "[prot] Stone Skin duration: 300 s (default)", "prot time default")
P.cmd("warn iron_will off")
eq(last(), "[prot] Iron Will warning: off", "prot warn off")
P.cmd("time nothing 5")
eq(last(), "[prot] no protection called nothing", "unknown protection")
P.cmd("time stone skin soon")
eq(last(), "[prot] prot time stone_skin <seconds>|default|off", "bad value")
P.cmd("highlight off")
before = #colours
feed("Your skin turns to stone.")
eq(#colours, before, "highlighting off")
P.cmd("highlight on")
P.cmd("unknown")
eq(last(), "[prot] no unresolved lines", "prot unknown")
P.cmd("help")
eq(printed[#printed - #rmqol.protlib.view.HELP], "[prot] Protections commands", "prot help")
P.cmd("watch")
eq(last(), "[prot] watching nothing: prot watch <name>", "no watch list by default")
P.cmd("watch iron will")
P.cmd("watch stone_skin")
P.cmd("watch iron will")
eq(P.watch(), { "iron_will", "stone_skin" }, "watch keeps the player's order, once each")
eq(eventsNamed("rmqol.onProtWatch")[3][2], { "iron_will", "stone_skin" }, "onProtWatch event")
P.cmd("watch rot 1")
eq(P.watch(), { "rot", "iron_will", "stone_skin" }, "a position puts it there")
eq(last(), "[prot] Rot watched, number 1", "and says where")
P.cmd("watch rot 9")
eq(P.watch(), { "iron_will", "stone_skin", "rot" }, "moving past the end puts it last")
P.cmd("unwatch rot")
P.cmd("unwatch iron_will")
eq(last(), "[prot] Iron Will not watched", "unwatch")
P.cmd("watch")
eq(last(), "[prot] watching: 1 Stone Skin", "watch lists numbers and labels")
P.cmd("unwatch")
eq(last(), "[prot] prot unwatch <name>", "unwatch needs a name")
P.cmd("frobnicate")
eq(last(), "[prot] unknown command: see prot help", "unknown subcommand")
P.cmd("reset bob")
eq(last(), "[prot] Bob: Rot reset", "prot reset <name>")
eq(P.get("Bob"), {}, "reset")
rmqol.prots.line("Your flesh begins to rot.")
P.cmd("name Andy")
eq(printed[#printed - 1], "[prot] You: Rot on", "a queued line prints before a later direct one")

---------------------------------------------------------------- saving and loading (requirements 38-40)
advance(clock + 6)
local f = io.open(home .. "/retromud-qol/prots_state.lua")
eq(f ~= nil, true, "state saved after 5 s")
if f then f:close() end
local s = io.open(home .. "/retromud-qol-settings/prots_settings.lua"):read("*a")
eq(s:find('"Andy"', 1, true) ~= nil, true, "settings saved")
P.start()
eq(P.get("self").stone_skin ~= nil and P.get("self").iron_will ~= nil, true, "records survive a restart")
eq(P.engine.partyNames, { "Bob" }, "party list survives a restart")
eq(P.engine.settings.warn.iron_will, false, "settings survive a restart")
eq(P.watch(), { "stone_skin" }, "the watch list survives a restart")
P.stop()
eq(P.me(), nil, "me() is nil when not started")
P.start()
f = io.open(home .. "/retromud-qol/prots_state.lua", "w")
f:write("return { this is not lua")
f:close()
printed = {}
P.start()
eq(printed[1] and printed[1]:find("could not read prots_state.lua", 1, true) ~= nil, true, "a damaged file is reported")
eq(P.get(), {}, "and the engine starts empty")

---------------------------------------------------------------- uninstall and reinstall (AGENTS.md)
raiseEvent("sysUninstallPackage", "retromud-mapper")
eq(rmqol ~= nil, true, "another package's uninstall is ignored")
raiseEvent("sysUninstallPackage", "retromud-qol")
eq(#eventsNamed("rmqol.onProtsGone"), 1, "onProtsGone before the global goes")
eq(rmqol, nil, "rmqol is gone")
eq(count(handlers), 0, "no handler left")
eq(timerCount(), 0, "no timer left")
eq(io.open(home .. "/retromud-qol-settings/prots_settings.lua") ~= nil, true, "settings are kept for the next install")
eq(io.open(home .. "/retromud-qol-settings/prots_party.lua") ~= nil, true, "and so is the party list")

-- an install before 0.0.2 kept settings in the package folder: they are still read
os.rename(home .. "/retromud-qol-settings/prots_settings.lua", home .. "/retromud-qol/prots_settings.lua")
install()
raiseEvent("sysInstallPackage", "retromud-qol")
eq(rmqol.prots.engine.settings.name, "Andy", "settings from the old folder are read")
eq(rmqol.prots.engine.partyNames, { "Bob" }, "the party list is read from the settings folder")
raiseEvent("sysUninstallPackage", "retromud-qol")
os.remove(home .. "/retromud-qol/prots_settings.lua")

install()
raiseEvent("sysInstallPackage", "retromud-qol")
install()
raiseEvent("sysInstallPackage", "retromud-qol")
eq(count(handlers), 5, "installing twice does not stack handlers")
local n = #eventsNamed("rmqol.onProt")
feed("Your flesh begins to rot.")
eq(#eventsNamed("rmqol.onProt") - n, 1, "a line raises one event after two installs")
raiseEvent("sysUninstallPackage", "retromud-qol")
eq(count(handlers) + timerCount(), 0, "clean after the second uninstall")
os.execute("rm -rf '" .. home .. "'")
H.done()
