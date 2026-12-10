-- protections/defs_overrides: hand-written fixes on top of defs_generated.lua, keyed by protection id
-- (spec doc/prd/protections.md, requirement 7). Every entry that uses add, move, clears or handle needs a
-- transcript test in test/prots_overrides_test.lua.
--
-- Fields, all optional: skip = true; label, kind, duration, warn; add = { self = {...}, party = {...} };
-- drop = { "<pattern>" }; move = { ["<pattern>"] = "<phase>" }; refresh = false;
-- clears = "all" | "buff" | "debuff" | { "<id>" }; maxAge = <seconds> | false; handle = function(hit, ctx).
-- An entry for an id the generator does not produce defines a new protection, with every required field.
rmqol = rmqol or {}
rmqol.protDefs = rmqol.protDefs or {}
rmqol.protDefs.overrides = {
}
