-- Tests for src/scripts/transport/walk.lua and walks.lua. Run from the repo root: lua test/walk_test.lua
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
dofile(root .. "/src/scripts/core/colors.lua")
function rmqol.addHelp() end -- lifecycle.lua is not loaded here
dofile(root .. "/src/scripts/transport/routes.lua")
dofile(root .. "/src/scripts/transport/walks.lua")
dofile(root .. "/src/scripts/transport/walk.lua")
local W = rmqol.walks
local fails, count = 0, 0
local function eq(got, want, label)
    count = count + 1
    if got ~= want then
        fails = fails + 1
        print(("FAIL %s\n   got:  %s\n   want: %s"):format(label, tostring(got), tostring(want)))
    end
end

---------------------------------------------------------------- build, on the real data
local t = W.build()
eq(t.ngate.gydnia, "2 sw;s;charthur;14 s;w", "plain walk")
eq(t.ngate.statue6, t.ngate.gydnia, "destination nickname")
eq(t.wedon.kankutree, "5 nw;5 w;2 d", "wedon to the kanku tree")
eq(t.wedon.kanku, t.wedon.kankutree, "kanku is the kanku tree")
eq(t.edonadv.kankutree, "2 s;7 w;5 nw;5 w;2 d", "edon reaches the kanku tree through wedon")
eq(t.siggy.molds, "nw;13 w;4 sw;w", "siggy to the molds")
eq(t.sungate.ettin, "30 e;u;8 ne", "sungate to the ettin trail")
eq(t.wedon.jungle, "5 ne;12 e;2 d", "wedon to the jungle")
eq(t.scarngate.grove, "se;6 e", "scarngate to the grove")
eq(t.ngate.hvillage, "5 nw;sw", "ngate to the haunted village")
eq(t.sgate, t.sungate, "origin alias shares its table")
for _, c in ipairs({ "edon", "ign", "keystone", "saur", "sauronan", "scar", "suthnas" }) do
    eq(type(t[c]), "table", "the old origin name " .. c .. " still works")
    eq(t[c], t[(c == "sauronan" and "saur" or c) .. "adv"], c .. " is an alias of its adv origin")
end
eq(t.sungate.sandbar, t.sungate.chronos, "sandbar still means chronos next to the artists and cove nicknames")

-- Every major city has the same five service walks, named <city><kind>, from its gate tile and from its guild.
for _, c in ipairs({ { "scar", "scarngate", "scaradv" }, { "saur", "sungate", "sauradv" }, { "edon", "wedon", "edonadv" },
    { "ign", "siggy", "ignadv" }, { "keystone", "ngate", "keystoneadv" }, { "suthnas", "suthnassgate", "suthnasadv" } }) do
    for _, kind in ipairs({ "bank", "inn", "weapon", "general", "armor" }) do
        local name = c[1] .. kind
        eq(type(t[c[2]][name]), "string", c[2] .. " has " .. name)
        eq(type(t[c[3]][name]), "string", c[3] .. " has " .. name)
        eq(#t[c[3]][name] <= #t[c[2]][name] + 12, true, c[3] .. " " .. name .. " is not a detour through the gate")
    end
end
eq(t.scarngate.scarbank, "4 s;e", "scarngate to the bank")
eq(t.scaradv.scarbank, "e;2 s;e", "the guild walk to the bank is the one that was already known")
eq(t.sungate.sandybeach, "6 nw;n;2 d", "sungate to the sandy beach")
eq(t.sungate.artists, t.sungate.retreat, "artists is the retreat")
eq(t.sauradv.cove, "n;out;2 e;7 s;6 nw;n;2 d", "sauronan reaches the beach through sungate")
eq(t.ngate.ngate, "", "an origin reaches itself")
eq(t.keystoneadv.gydnia, "n;e;3 n;2 sw;s;charthur;14 s;w", "chain: keystone walks through ngate")
eq(t.keystoneadv.statue6, t.keystoneadv.gydnia, "chains carry nicknames")
for nick, gate in pairs({ saursgate = "sgate", edonwgate = "wedon", ignsgate = "siggy", keystonengate = "ngate" }) do
    local city = nick:match("^(%a-)[nsew]gate$")
    city = (city == "saur" and "sauradv" or city .. "adv")
    eq(t[city][nick] ~= nil and t[city][nick] == t[city][gate], true, nick .. " is the walk to the city gate")
end
eq(t.sauradv.lag, "n;out;2 e;7 s;38 e", "chain through an origin alias")
eq(t.grove.welstar, "2 u;24 nw;2 d", "restored grove walk")
eq(t.grove.wedon, "2 u;15 w;4 nw", "grove to wedon is the corrected walk")
eq(t.siggy.utopia, "2 ne;n;nw;2 ne", "siggy to utopia")
eq(t.ignadv.utopia, "e;3 s;4 w;2 s;2 ne;n;nw;2 ne", "ign reaches utopia through siggy")
eq(t.keystoneadv.joinwish, "n;3 e;3 s;2 e;n", "placeholder step removed")

local bad, n = {}, 0
for o, ds in pairs(t) do
    for d, r in pairs(ds) do
        n = n + 1
        if not rmqol.transport.expand(r) then bad[#bad + 1] = o .. " " .. d end
    end
end
eq(#bad, 0, "every walk parses: " .. table.concat(bad, ", "))
eq(n > 1000, true, "the full table is built")

---------------------------------------------------------------- build rules, on small data
local saved = { W.routes, W.nicknames, W.originAliases, W.chains }
W.routes = { a = { b = "n", c = "n;e;e;e;e" }, b = { c = "e", d = "s" } }
W.nicknames = { a = { bee = "b", ghost = "zz" } }
W.originAliases = { aa = "a", ghost = "nowhere" }
W.chains = { { "a", "b" }, { "x", "b" }, { "b", "x" } }
t = W.build()
eq(t.a.bee, "n", "nickname copies the walk")
eq(t.a.ghost, nil, "nickname of an unknown destination is skipped")
eq(t.a.c, "n;e", "chain replaces a longer walk")
eq(t.a.d, "n;s", "chain adds a new walk")
eq(t.a.a, "", "chain keeps the empty self walk")
eq(t.ghost, nil, "alias of an unknown origin is skipped")
eq(t.x, nil, "chain with an unknown origin is skipped")
-- a chain listed before the chain that gives its `from` new walks still gets them
W.routes = { p = { q = "n" }, q = { r = "e" }, r = { s = "s" } }
W.nicknames, W.originAliases = {}, {}
W.chains = { { "p", "q" }, { "q", "r" } }
t = W.build()
eq(t.q.s, "e;s", "the later chain adds q to s")
eq(t.p.s, "n;e;s", "and the earlier chain still passes it on")
W.routes, W.nicknames, W.originAliases, W.chains = saved[1], saved[2], saved[3], saved[4]
t = W.build()
eq(t.scaradv and t.scaradv.wysoom ~= nil, true, "walk scar wysoom works (through scarngate and questor)")

---------------------------------------------------------------- run
local sent, said, levels
local function reset() sent, said, levels = {}, {}, {} end
local function send(c, echo) sent[#sent + 1] = c; eq(echo, false, "steps are sent without echo") end
local function out(m, l) said[#said + 1] = m; levels[#levels + 1] = l end

reset(); eq(W.run("ngate gydnia", send, out), true, "named walk")
eq(table.concat(sent, " "), "sw sw s charthur s s s s s s s s s s s s s s w", "named walk steps")
eq(levels[1], "ok", "named walk is reported green")
reset(); eq(W.run("  NGATE  Gydnia ", send, out), true, "case and spaces are ignored")
reset(); eq(W.run("sgate wsh", send, out), true, "origin alias")
eq(table.concat(sent, " "), "nw w w w w w w w w", "origin alias steps")
reset(); eq(W.run("retreat sauradv", send, out), true, "walk back to the Saur guild from the retreat")
eq(table.concat(sent, " "), "s se se se se se se gate n n n n n n w w adv s", "the way back into the guild is adv, not in")
reset(); eq(W.run("suthnassgate air tower", send, out), true, "destination with a space")
reset(); eq(W.run("n;2 e", send, out), true, "typed route")
eq(table.concat(sent, " "), "n e e", "typed route steps")
reset(); eq(W.run("9ne, d", send, out), true, "typed comma route")

reset(); eq(W.run("", send, out), false, "no text prints usage")
eq(said[1]:find("ngate", 1, true) ~= nil, true, "usage lists origins")
reset(); eq(W.run("ngate", send, out), false, "origin alone lists destinations")
eq(said[1]:find("gydnia", 1, true) ~= nil, true, "destinations are listed")
reset(); eq(W.run("nowhere x", send, out), false, "unknown origin")
eq(levels[1], "err", "unknown origin is an error")
reset(); eq(W.run("ngate <nowhere>", send, out), false, "unknown destination")
eq(said[1]:find("<nowhere>", 1, true) ~= nil, true, "the typed name is shown as typed")
reset(); eq(W.run("ngate ngate", send, out), false, "already there")
reset(); eq(W.run("n;??", send, out), false, "unreadable typed route")
eq(#sent, 0, "nothing sent on a bad request")

---------------------------------------------------------------- reverse
eq(table.concat(W.reverse("2 n;ne;path"), " "), "leave sw s s", "reverse flips order and steps")
eq(W.reverse("n;charthur"), nil, "a step with no opposite cannot be reversed")
eq(select(2, W.reverse("n;charthur")):find("charthur", 1, true) ~= nil, true, "the reason names the step")
eq(table.concat(W.reverse("u;2 se;2 s;7 sw;s;d;ferry", "scaradv"), " "), "ferry u n ne ne ne ne ne ne ne n n nw nw d", "scar to eldoria reverses through the ferry")
-- the Saur guild: out leads to the street, and the way back in from the street is `adv`; the gate tile is entered by `gate`
eq(table.concat(W.reverse("n;out;2 e", "sauradv"), " "), "w w adv s", "back to the Saur guild goes in by adv")
eq(table.concat(W.reverse("n;out;2 e", "saur"), " "), "w w adv s", "the old origin name gets the same fix")
eq(table.concat(W.reverse("n;out;2 e", "ignadv"), " "), "w w in s", "other origins still reverse out to in")
eq(table.concat(W.reverse("n;out;2 e;7 s;3 e", "sauradv"), " "), "w w w gate n n n n n n w w adv s", "the gate tile is entered by gate")
eq(table.concat(W.reverse("n;out;2 e;6 s", "sauradv"), " "), "n n n n n n w w adv s", "no gate tile, no gate step")
eq(table.concat(W.reverse("2 s;7 w;3 n", "edonadv"), " "), "s s s gate e e e e e e n n", "Edon: the gate tile is entered by gate")
eq(table.concat(W.reverse("n;e;3 n;2 e", "keystoneadv"), " "), "w w gate s s w s", "Keystone: the gate tile is entered by gate")
eq(table.concat(W.reverse("e;13 s;gate", "suthnasadv"), " "), "gate " .. ("n "):rep(12) .. "n w", "Suthnas: gate is its own way back")
reset(); eq(W.run("wsh sgate", send, out), true, "reversed walk")
eq(table.concat(sent, " "), "e e e e e e e e se", "reversed walk steps")
eq(said[1]:find("(reversed)", 1, true) ~= nil, true, "reversed walk is labelled")
reset(); eq(W.run("taryody ngate", send, out), true, "named exits reverse")
eq(sent[1] .. " " .. sent[#sent], "leave ne", "path reverses to leave")
reset(); eq(W.run("grove wedon", send, out), true, "direct walk")
eq(said[1]:find("(reversed)", 1, true), nil, "a direct walk wins over a reversed one")
reset(); eq(W.run("gydnia ngate", send, out), false, "unreversible walk is refused")
eq(said[1]:find("charthur", 1, true) ~= nil, true, "refusal names the step")
eq(#sent, 0, "nothing sent when a walk cannot be reversed")
reset(); eq(W.run("statue1 keystone", send, out), false, "reversed empty walk")
eq(said[1]:find("already there", 1, true) ~= nil, true, "reversed empty walk is already there")

---------------------------------------------------------------- listings
local function plain(m) return (m:gsub("<[%w_]+>", "")) end -- strips colour tags
local function lines(m) local l = {} for x in (m .. "\n"):gmatch("(.-)\n") do l[#l + 1] = plain(x) end return l end
local ten = {}
for i = 1, 10 do ten[i] = string.rep(string.char(96 + i), 13) end
eq(#W.columns(ten), 2, "ten 13-letter names fit in 5 columns, 2 rows")
eq(#W.columns(ten)[1], 2 + 5 * 13 + 4 * 2, "a full row is 75 characters")
eq(#W.columns({ "a", "b", "c" }), 1, "short lists use one row")
eq(table.concat(W.columns({ "a", "b", "c", "d" }), "|"), "  a  b  c  d", "names read in order")
local main, folded = W.fold({ gydnia = "x", statue6 = "x", ctc = "y" })
eq(table.concat(main, ","), "ctc,gydnia", "a nickname is folded only when its main name is listed")
eq(table.concat(folded, ","), "statue6 = gydnia", "folded names are listed as other names")
main = W.fold({ ababank = "x", aba = "z" })
eq(#main, 2, "a nickname with a different walk is not folded")

reset(); W.run("", send, out)
eq(lines(said[1])[2]:find("abarack", 1, true) ~= nil, true, "places are listed in columns")
eq(said[1]:find("sgate = sungate", 1, true) ~= nil, true, "origin aliases are folded")
reset(); W.run("ngate", send, out)
eq(said[1]:find("statue6 = gydnia", 1, true) ~= nil, true, "nicknames are folded")
eq(said[1]:find("back from ngate", 1, true) ~= nil, true, "reversed walks are listed")
reset(); W.run("wsh", send, out)
eq(said[1]:find("sungate", 1, true) ~= nil, true, "a destination lists where it can walk back to")
eq(said[1]:find("from wsh:", 1, true), nil, "a destination has no direct walks")
reset(); eq(W.run("ngate stat", send, out), false, "a filter lists and does not walk")
eq(said[1]:find("statue5", 1, true) ~= nil and said[1]:find("hydra", 1, true) == nil, true, "filter keeps matches only")
eq(#sent, 0, "a filter sends nothing")
reset(); W.run("nin", send, out)
eq(said[1]:find("nineveh", 1, true) ~= nil, true, "an unknown place lists places containing it")
eq(levels[1], "err", "an unknown place is an error")

reset(); W.run("edon edonsell", send, out)
eq(sent[1] == "s" and sent[#sent] == "n" and #sent == 32, true, "edonsell sends 32 commands from guild to guild")
local sells = 0
for _, c in ipairs(sent) do if c == "sell carried" then sells = sells + 1 end end
eq(sells == 3 and sent[#sent - 5] == "deposit all", true, "edonsell sells three times and deposits at the bank")

for _, city in ipairs(W.sellCities) do
    reset(); W.run(city .. " " .. city .. "sell", send, out)
    local n, dep = 0, 0
    for _, c in ipairs(sent) do
        if c == "sell carried" then n = n + 1 elseif c == "deposit all" then dep = dep + 1 end
    end
    eq(n == 3 and dep == 1 and #sent > 10, true, city .. "sell sells three times and deposits once")
end

reset(); W.run("abarack abasell", send, out)
eq(sent[1] == "gate" and sent[#sent] == "s" and #sent == 39, true, "abasell goes in at the South Gate and back out")
reset(); W.run("abarack abaluxweapon", send, out)
eq(sent[1] == "gate" and sent[#sent] == "sw" and #sent == 7, true, "abaluxweapon is a short walk from the gate tile")

eq(W.build().eldoria.serit, "nw;8 ne;2 nw;ne", "eldoria reaches the shrine of Serit")

local wide = {}
local function measure(m)
    for i, l in ipairs(lines(m)) do
        if #l + (i == 1 and #"[walk] " or 0) > 80 then wide[#wide + 1] = l end
    end
end
local tt = W.build()
local places = { "" }
for o, ds in pairs(tt) do places[#places + 1] = o; for d in pairs(ds) do places[#places + 1] = d end end
for _, p in ipairs(places) do W.run(p, function() end, measure) end
eq(#wide, 0, "no listing line is over 80 characters: " .. tostring(wide[1]))

print(("walk: %d checks, %d failed"):format(count, fails))
os.exit(fails == 0 and 0 or 1)
