-- Tests for src/scripts/eq/eq.lua. Run from the repo root: lua test/eq_test.lua
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local fails, count = 0, 0
local function eq(got, want, label)
    count = count + 1
    if got ~= want then
        fails = fails + 1
        print(("FAIL %s\n   got:  %s\n   want: %s"):format(label, tostring(got), tostring(want)))
    end
end

local home = os.tmpname()
os.remove(home)
os.execute("mkdir -p " .. home .. "/retromud-qol-settings")
function getMudletHomeDir() return home end
color_table = { red = {}, gold = {}, plum = {} }
local out, popups, requests, opened, sent, links, wins = {}, {}, {}, {}, {}, {}, {}
function cecho(w, s) if s == nil then s = w end out[#out + 1] = s; if s ~= w then out.win = w end end
function cechoPopup(w, t, acts, hints) popups[#popups + 1] = { acts = acts, hints = hints } end
function cechoLink(w, t, act, hint) links[#links + 1] = { w = w, t = t, act = act, hint = hint } end
function openUserWindow(w) wins[#wins + 1] = "open " .. w end
function closeUserWindow(w) wins[#wins + 1] = "close " .. w end
function getHTTP(u) requests[#requests + 1] = u end
function openWebPage(u) opened[#opened + 1] = u end
function setClipboardText(t) opened.clip = t end
function send(c) sent[#sent + 1] = c end
dofile(root .. "/src/scripts/core/colors.lua")
function rmqol.addHelp() end -- lifecycle.lua is not loaded here
dofile(root .. "/src/scripts/protections/store.lua")
dofile(root .. "/src/scripts/eq/eq.lua")
local E = rmqol.eq
local function text() return (table.concat(out):gsub("<[%a_]+>", "")) end

eq(E.encode("a b&c,d\"'"), "a%20b%26c,d%22%27", "encode keeps commas, escapes the rest")
eq(E.url("item", "venom,mal ice"), "https://retroeq.com/query_eq_simple?fmt=txt&unavailable=false&item_name=venom,mal%20ice", "item url")
eq(E.url("mob", "x", true), "https://retroeq.com/query_eq_simple?unavailable=false&mob=x", "mob url for the browser")
E.cfg = E.clean({ player = "Ann", unavailable = true })
eq(E.url("item", "x"), "https://retroeq.com/query_eq_simple?fmt=txt&unavailable=true&player=Ann&item_name=x", "player and unavailable in the url")
rmqol.prots = { me = function() return "bob" end }
E.cfg = E.clean({})
eq(E.url("item", "x"):find("player=bob&", 1, true) ~= nil, true, "player falls back to prot name")
rmqol.prots = nil

local rows = E.parse("modus operandi (Cepheus) - dagger WC(80)\r\n\r\nodd line\n Storm Shield (Lord Baraticus) - shield Con(9) \n")
eq(#rows, 3, "blank lines skipped")
eq(rows[1].item .. "|" .. rows[1].mob, "modus operandi|Cepheus", "item and mob")
eq(rows[3].mob, "Lord Baraticus", "multi-word mob, line trimmed")
eq(rows[2].item, nil, "odd row has no item")
eq(#E.parse(nil), 0, "nil body")
eq(E.parse("a\27[31m (m) - x\7")[1].text, "a [31m (m) - x", "control characters become spaces")
eq(#E.parse(("x\n"):rep(1500)), 1000, "rows bounded")
eq(#E.parse(("y"):rep(5000))[1].text, 300, "line length bounded")

-- lookup: refuses empty terms, sends one request, answers only its own url
E.lookup("item", "   ")
eq(#requests, 0, "empty terms send nothing")
eq(table.concat(out):find("req <item>", 1, true) ~= nil, true, "usage shown")
out = {}
E.lookup("item", " modus ")
eq(#requests, 1, "one request")
E.done(nil, "https://other.example/", "x (y) - z")
eq(#out, 0, "another package's answer ignored")
E.done(nil, requests[1], "modus operandi (Cepheus) - dagger <b>bold</b>")
eq(text():find("<b>", 1, true), nil, "no style tags reach cecho")
eq(out.win, "main", "printed to the main window")
eq(text():find("modus operandi (Cepheus)", 1, true) ~= nil, true, "row printed")
-- menu: copy, say, item, mob
local m = popups[1]
eq(#m.acts, 4, "four menu entries")
m.acts[1](); eq(opened.clip, "modus operandi (Cepheus) - dagger <b>bold</b>", "copy")
m.acts[2](); eq(sent[1], "party say modus operandi (Cepheus) - dagger <b>bold</b>", "say")
m.acts[3](); eq(opened[1], "https://retroeq.com/query_eq_simple?unavailable=false&item_name=modus%20operandi", "item page")
m.acts[4](); eq(opened[2], "https://retroeq.com/query_eq_simple?unavailable=false&mob=Cepheus", "mob page")
E.done(nil, requests[1], "again")
eq(#popups, 1, "a finished request is forgotten")

-- no results, error, cap
out = {}
E.lookup("mob", "nobody")
E.done(nil, requests[2], "")
eq(text():find("nothing found for nobody", 1, true) ~= nil, true, "no results")
out = {}
E.lookup("mob", "bad")
E.failed(nil, "timeout", requests[3])
eq(text():find("could not get the results: timeout", 1, true) ~= nil, true, "error shown")
out, popups = {}, {}
local big = {}
for i = 1, E.max + 5 do big[i] = "i" .. i .. " (m) - x" end
E.lookup("item", "i")
E.done(nil, requests[4], table.concat(big, "\n"))
eq(#popups, E.max, "rows capped")
eq(text():find("5 more not shown", 1, true) ~= nil, true, "cap noted")

-- settings: clean, command, save and load
local c = E.clean({ player = "a b", click = "bogus", colors = { "red", "nope", "<b>" }, window = 1 })
eq(c.player, nil, "bad player dropped")
eq(c.click, "copy", "bad click falls back")
eq(table.concat(c.colors, ","), "red", "only known colours kept")
eq(c.window, false, "window must be true")
out = {}
E.cmd("player Ann"); E.cmd("unavailable on"); E.cmd("click say"); E.cmd("colors red plum"); E.cmd("window on")
eq(E.cfg.player .. tostring(E.cfg.unavailable) .. E.cfg.click .. #E.cfg.colors .. tostring(E.cfg.window), "Anntruesay2true", "commands set")
E.cmd("colors nonsense"); eq(#E.cfg.colors, 2, "bad colour refused, old kept")
E.cmd("click lick"); eq(E.cfg.click, "say", "bad click refused")
E.cmd("player a;b"); eq(E.cfg.player, "Ann", "bad player refused")
E.cfg = E.clean({}); E.load()
eq(E.cfg.player, "Ann", "settings saved and loaded")
eq(E.cfg.click, "say", "click loaded")

-- window mode: one link with the default action, no popup menu; default click comes first
out, popups, links, wins = {}, {}, {}, {}
E.lookup("item", "m"); getHTTP = function(u) requests[#requests + 1] = u end
E.lookup("item", "m")
E.done(nil, requests[#requests], "modus (Cepheus) - dagger")
eq(wins[1], "open rmqol-eq", "window opened")
eq(#popups, 0, "no popup in the window")
eq(links[1].w .. "|" .. links[1].t:gsub("<[%a_]+>", ""), "rmqol-eq|[ say ] ", "default action link")
eq(out.win, "rmqol-eq", "rows go to the window")
links[1].act(); eq(sent[#sent], "party say modus (Cepheus) - dagger", "default action runs")
E.cmd("window off"); eq(wins[2], "close rmqol-eq", "window closed when switched off")
E.cfg.colors = { "gold" }
out = {}
E.done(nil, requests[#requests], "x")
E.lookup("item", "z"); E.done(nil, requests[#requests], "modus (Cepheus) - dagger")
eq(table.concat(out):find("<gold>modus", 1, true) ~= nil, true, "own row colour")

-- old Mudlet
getHTTP = nil
out = {}
E.lookup("item", "x")
eq(text():find("4.10", 1, true) ~= nil, true, "old Mudlet refused")

os.execute("rm -rf " .. home)
print(fails == 0 and ("ok (%d checks)"):format(count) or ("%d of %d checks FAILED"):format(fails, count))
os.exit(fails == 0 and 0 or 1)
