-- Tests for src/scripts/feast/feast.lua. Run from the repo root: lua test/feast_test.lua
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
rmqol = { atStop = function() end }
dofile(root .. "/src/scripts/feast/feast.lua")
local F = rmqol.feast
local fails, count = 0, 0
local function eq(got, want, label)
    count = count + 1
    if got ~= want then
        fails = fails + 1
        print(("FAIL %s\n   got:  %s\n   want: %s"):format(label, tostring(got), tostring(want)))
    end
end
local sent
F.send = function(c) sent[#sent + 1] = c end
local function run(lines) sent = {}; for _, l in ipairs(lines) do F.line(l) end; return table.concat(sent, "|") end

local W = "Spectator's jaws widen and a bit of drool slobbers from them."
local R = " *** NEW ROUND *** "
eq(run({ W }), "think Feast incoming (3 rounds): Spectator", "the warning starts the countdown")
eq(run({ R }), "think Feast incoming (2 rounds): Spectator", "first round")
eq(run({ R }), "think Feast incoming (1 round): Spectator", "second round")
eq(run({ R }), "think Feast lands now: Spectator", "third round")
eq(run({ R }), "", "nothing left to count")

-- the log from 2026-12-31: Spectator dies two rounds after the warning, so the countdown stops
F.active = {}
eq(run({ "Spectator hits you once.", W, R, "Spectator hits you 2 times.", R, "Spectator is DEAD, R.I.P.", R }),
    "think Feast incoming (3 rounds): Spectator|think Feast incoming (2 rounds): Spectator|"
    .. "think Feast incoming (1 round): Spectator", "death of the feaster ends the countdown")
eq(next(F.active), nil, "no feast is still counted")

F.active = {}
eq(run({ W, "Artist is DEAD, R.I.P.", R }), "think Feast incoming (3 rounds): Spectator|think Feast incoming (2 rounds): Spectator",
    "another one's death does not end it")
F.active = {}
run({ W, "Ogre's jaws widen and a bit of drool slobbers from them.", R })
eq(#sent, 4, "two feasters each get a warning and a round line") -- pairs() order varies
local c2 = 0 for _ in pairs(F.active) do c2 = c2 + 1 end
eq(c2, 2, "two feasters are counted apart")

F.active = {}; F.enabled = false
eq(run({ W, R }), "", "disabled does nothing")
print(("feast: %d checks, %d failed"):format(count, fails))
os.exit(fails == 0 and 0 or 1)
