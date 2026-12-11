-- Tests for src/scripts/protections/defs.lua (spec 4.1, requirement 14). Run: sh test/run.sh
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local H = dofile(root .. "/test/prots_lib.lua")(root)
local D, eq = H.L.defs, H.eq

local d = H.build()
eq(#d.list, 3, "all made-up definitions load")
eq(#d.errors, 0, "no errors")
eq(d.byId.stone_skin.label, "Stone Skin", "indexed by id")

-- rejected definitions: one message each, the others still load (requirement 5)
local bad = {
    { id = "Bad Id", label = "x", kind = "buff", self = { on = { "^x" } } },
    { id = "no_kind", label = "x", self = { on = { "^x" } } },
    { id = "no_who", label = "x", kind = "buff", party = { on = { "^\\w+ glows\\." } } },
    { id = "no_sides", label = "x", kind = "buff" },
    { id = "bad_regex", label = "x", kind = "buff", self = { on = { "^(unclosed" } } },
    { id = "bad_phase", label = "x", kind = "buff", self = { start = { "^x" } } },
    { id = "neg_time", label = "x", kind = "buff", duration = -5, self = { on = { "^x" } } },
    { id = "bad_hidden", label = "x", kind = "buff", hidden = "yes", self = { on = { "^x" } } },
    { id = "good", label = "Good", kind = "buff", self = { on = { "^Good things\\." } } },
    { id = "good", label = "Again", kind = "buff", self = { on = { "^Again\\." } } },
}
local r = H.build(bad)
eq(#r.list, 1, "only the good definition loads")
eq(#r.errors, 9, "one error per bad definition")
eq(r.errors[1], "good: id used twice", "a reused id is named")
local text = table.concat(r.errors, "\n")
for _, want in ipairs({ "Bad Id: id must be", "no_kind: kind", "no_who: party pattern without",
                        "no_sides: needs self or party", "bad_regex: pattern does not compile",
                        "bad_phase: self.start is not a phase", "neg_time: duration must be",
                        "bad_hidden: hidden must be all, self or party" }) do
    eq(text:find(want, 1, true) ~= nil, true, "error: " .. want)
end

-- hidden (requirement 2): which records are kept
local D = H.L.defs
eq({ D.shown({}, "self"), D.shown({ hidden = "all" }, "self"), D.shown({ hidden = "self" }, "self"),
     D.shown({ hidden = "self" }, "Bob"), D.shown({ hidden = "party" }, "Bob") }, { true, false, false, true, false },
   "shown: none, all, self, self for others, party")

-- overrides (requirement 7)
local o = H.build(nil, {
    rot = { skip = true },
    stone_skin = { label = "Stoneskin", duration = 120, drop = { "^You protect yourself\\." },
                   add = { self = { warn = { "^Your stone skin cracks\\." } } },
                   move = { ["^Stone Skin on (?<who>\\w+) is near failing\\."] = "active" } },
    shield = { label = "Shield", kind = "buff", self = { on = { "^A shield forms around you\\." } } },
    iron_will = { kind = "nonsense" },
})
eq(o.byId.rot, nil, "skip")
eq(o.byId.stone_skin.label, "Stoneskin", "label replaced")
eq(o.byId.stone_skin.duration, 120, "duration replaced")
eq(o.byId.stone_skin.self.on, { "^Your skin turns to stone\\." }, "drop")
eq(o.byId.stone_skin.self.warn, { "^Your stone skin cracks\\." }, "add")
eq(o.byId.stone_skin.party.warn, {}, "move takes the pattern out of its phase")
eq(o.byId.stone_skin.party.active[2], "^Stone Skin on (?<who>\\w+) is near failing\\.", "move puts it in the new one")
eq(o.byId.shield and o.byId.shield.label, "Shield", "an override can define a new protection")
eq(o.byId.iron_will, nil, "a bad override is rejected like a bad definition")
eq(H.DEFS[1].label, "Stone Skin", "the generated data is not changed")

-- fixed text for the index (requirement 14)
eq(D.fixedText("^You protect yourself\\."), "You protect yourself.", "plain text")
eq(D.fixedText("^(?<who>\\w+) is already protected by Stone Skin"), " is already protected by Stone Skin", "after a capture")
eq(D.fixedText("^You do not understand (?:his|her|its) senses\\."), "You do not understand ", "alternation is not required")
eq(D.fixedText("^Colou?r of (.+?) fades"), " fades", "an optional letter ends the run")
eq(D.fixedText("^a|b"), nil, "top-level alternation: nothing is required")
eq(D.fixedText("^[A-Z]\\w+"), nil, "no fixed text")

local e = d.entries
eq(#d.always, 0, "every made-up pattern has an index key")
eq(e[1].order < e[2].order, true, "entries keep pattern order")
eq(D.offVisible(d.byId.stone_skin, "self"), true, "off visible for self")
eq(D.offVisible(d.byId.stone_skin, "Bob"), false, "off not visible for a party member")

H.done()
