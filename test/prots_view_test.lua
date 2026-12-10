-- Tests for src/scripts/protections/view.lua (spec 4.9). Run: sh test/run.sh
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local H = dofile(root .. "/test/prots_lib.lua")(root)
local V, eq = H.L.view, H.eq
local d = H.build()
local function plain(s) return (s:gsub("<[%w_]+>", "")) end
local function all(lines)
    local out = {}
    for _, l in ipairs(lines) do out[#out + 1] = plain(l) end
    return out
end

eq(V.clock(0), "0:00", "clock zero")
eq(V.clock(252.4), "4:12", "clock")
eq(V.clock(-3), "0:00", "never negative")

eq(plain(V.change({ who = "self", id = "stone_skin", state = "on", cause = "message",
                    record = { endsAt = 400 } }, d.byId.stone_skin, 100)), "You: Stone Skin on (5:00)", "on line")
eq(plain(V.change({ who = "Bob", id = "stone_skin", state = "off", cause = "timer" }, d.byId.stone_skin, 0)),
   "Bob: Stone Skin expired", "expired")
eq(plain(V.change({ who = "Bob", id = "rot", state = "off", cause = "message" }, d.byId.rot, 0)), "Bob: Rot fell", "fell")
eq(plain(V.change({ who = "self", id = "x", state = "off", cause = "reset" }, nil, 0)), "You: x reset", "unknown id")

local recs = {
    self = { stone_skin = { state = "on", endsAt = 352 }, iron_will = { state = "falling", endsAt = 115 },
             rot = { state = "on" } },
    bob = { stone_skin = { state = "overdue", endsAt = 80 } },
    Alice = {},
}
eq(all(V.summary(recs, d, 100, nil, { "a hint" })), {
    "Protections (2 people)",
    "",
    "  You",
    "    Iron Will        falling   0:15 left",
    "    Stone Skin       on        4:12 left",
    "    Rot              on        (no timer)",
    "",
    "  bob",
    "    Stone Skin       overdue   0:20 over",
    "a hint",
}, "summary: You first, buffs before debuffs, soonest first, people A-Z, empty people left out")
eq(all(V.summary({}, d, 0)), { "Protections (0 people)", "  no protections tracked" }, "empty summary")
eq(all(V.summary(recs, d, 100, "BOB")), { "Protections (1 person)", "", "  bob", "    Stone Skin       overdue   0:20 over" },
   "one person, any case")
eq(all(V.unknown({}, d, 0)), { "no unresolved lines" }, "no unknown lines")
eq(all(V.unknown({ { line = "You protect yourself.", who = "self", cands = { "stone_skin", "iron_will" },
                     t = 40, pending = true } }, d, 100)),
   { "Unresolved lines (1)", "  1:00 ago  You protect yourself.", "      You: Stone Skin, Iron Will  (still pending)" },
   "unknown lines")

-- cecho reads <b>, <i>, <u>, <s> and <o> (and their closing forms) as formatting, so help text must not hold them
local tags = {}
for _, h in ipairs(V.HELP) do
    for t in h:gmatch("</?[biuso]>") do tags[#tags + 1] = t .. " in: " .. h end
end
eq(tags, {}, "help text has no cecho formatting tags")
H.done()
