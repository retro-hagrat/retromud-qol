-- Data tests on the real definitions (spec 5.2.3, 5.2.4): they load, the matcher is fast enough
-- (requirement 14), and, when RMQOL_SAMPLES names tools/spells/out/samples.lua, every sample line from the
-- spell source gives its hit. Run: sh test/run.sh
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local H = dofile(root .. "/test/prots_lib.lua")(root)
local eq, M = H.eq, H.L.match
dofile(root .. "/src/scripts/protections/defs_generated.lua")
dofile(root .. "/src/scripts/protections/defs_overrides.lua")
local d = H.build(rmqol.protDefs.generated, rmqol.protDefs.overrides)
eq(d.errors, {}, "every definition loads")
eq(#d.list, #rmqol.protDefs.generated, "none rejected")
eq(#d.always, 0, "every pattern has an index key")
-- two protections with the same name can never be told apart by the cast command (spec 17.3)
local byLabel, same = {}, {}
for _, def in ipairs(d.list) do
    local k = def.label:lower()
    if byLabel[k] then same[#same + 1] = byLabel[k] .. " = " .. def.id end
    byLabel[k] = def.id
end
eq(same, {}, "no two protections share a name")

-- Performance: average time per line, with every definition loaded. RMQOL_LINES can name a log of real play;
-- shortcut: without one the lines are made up, in the rough shape of game output.
local lines = {}
local path = os.getenv("RMQOL_LINES")
if path then
    for l in io.lines(path) do lines[#lines + 1] = l end
else
    local who = { "Bob", "Alice", "The orc", "A small rat", "You" }
    local verbs = { "says: hello there, how are you doing today?", "hits the orc very hard.",
                    "arrives from the north.", "protects yourself from nothing at all.",
                    "is already in the room.", "tells you: protection wears off soon" }
    for i = 1, 4000 do
        lines[#lines + 1] = who[i % #who + 1] .. " " .. verbs[i % #verbs + 1] .. " (" .. i .. ")"
    end
end
local ctx = { party = { bob = true, alice = true }, me = "andy" }
local start = os.clock()
for _, l in ipairs(lines) do M.match(d, l, ctx) end
local perLine = (os.clock() - start) / #lines * 1000
eq(perLine < 1, true, ("matching takes under 1 ms a line (%.3f ms over %d lines)"):format(perLine, #lines))

local samples = os.getenv("RMQOL_SAMPLES")
if samples then
    local list = dofile(samples)
    local missed = 0
    for _, s in ipairs(list) do
        local found = false
        for _, h in ipairs(M.match(d, s.line, { party = { bob = "Bob" }, me = nil })) do
            if h.id == s.id and h.phase == s.phase and h.who == s.who then found = true end
        end
        if not found then
            missed = missed + 1
            if missed <= 10 then print(("  MISS %s %s %s: %s"):format(s.id, s.phase, s.who, s.line)) end
        end
    end
    eq(missed, 0, ("every sample gives its hit (%d samples)"):format(#list))
else
    io.write("(samples skipped: set RMQOL_SAMPLES to tools/spells/out/samples.lua) ")
end
H.done()
