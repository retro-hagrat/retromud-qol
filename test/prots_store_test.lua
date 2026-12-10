-- Tests for src/scripts/protections/store.lua (spec 4.8, requirement 40). Run: sh test/run.sh
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local H = dofile(root .. "/test/prots_lib.lua")(root)
local T, eq = H.L.store, H.eq

local records = { self = { stone_skin = { who = "self", id = "stone_skin", state = "on", since = 100.5,
                                          warnAt = 380.5, endsAt = 400.5, last = 100.5 } },
                  Bob = { rot = { who = "Bob", id = "rot", state = "on", last = 7 } } }
local back = T.load(T.dump({ records = records, party = { "Bob", "Alice" } }))
eq(T.records(back.records), records, "records round-trip")
eq(T.names(back.party), { "Bob", "Alice" }, "party round-trip")
eq(T.load("return {"), nil, "a damaged string gives nil")
eq(select(2, T.load("")), "empty", "an empty string gives nil")
eq(T.load("return os.exit()"), nil, "no access to globals")
eq(T.load("return 5"), nil, "not a table")
eq(T.records({ self = { x = { who = "self", id = "x", state = "weird", last = 1 } } }), {}, "bad state dropped")
eq(T.records({ self = { x = { who = "self", id = "y", state = "on", last = 1 } } }), {}, "mismatched id dropped")
eq(T.records({ self = { x = { who = "self", id = "x", state = "on", last = "1" } } }), {}, "bad type dropped")
eq(T.records("nonsense"), {}, "not a table")
eq(T.settings(nil), { highlight = true, duration = {}, warn = {}, watch = {} }, "default settings")
eq(T.settings({ name = "Andy", highlight = false, duration = { a = 60, b = false, c = -1, d = "x" },
                 watch = { "a", 3, "" } }),
   { name = "Andy", highlight = false, duration = { a = 60, b = false }, warn = {}, watch = { "a" } },
   "settings are checked")
H.done()
