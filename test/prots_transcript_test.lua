-- Transcript tests (spec 5.2.2): lines and commands at given times, replayed through match, resolve and
-- state, with the clock ticking before each step as the adapter's timer would. The lines are made up, in the
-- shape of the game's. Run: sh test/run.sh
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local H = dofile(root .. "/test/prots_lib.lua")(root)
local L, eq = H.L, H.eq
local M, R, S, T = L.match, L.resolve, L.state, L.store

-- steps: { t, line = "..." } | { t, reset = "self"|name|"all" } |
--        { t, party = { names } } | { t } (only the clock). Returns the changes as "t who id state cause".
local function run(steps, o)
    o = o or {}
    local d = H.build(o.defs, o.overrides)
    local s = S.new(d, o.settings, o.records)
    local r = R.new(d)
    local ctx = { party = {}, me = o.me == nil and "andy" or o.me or nil }
    for _, n in ipairs(o.party or { "Bob", "Alice" }) do ctx.party[n:lower()] = true end
    local q = { me = ctx.me, party = ctx.party, active = function(w, i) return S.isActive(s, w, i) end }
    local out = {}
    local function log(changes, t)
        for _, c in ipairs(changes) do
            out[#out + 1] = ("%g %s %s %s %s"):format(c.record and t or t, c.who, c.id, c.state, c.cause)
        end
    end
    for _, st in ipairs(steps) do
        local t = st[1]
        R.tick(r, t)
        log(S.tick(s, t), t)
        if st.reset then
            log(S.reset(s, st.reset ~= "all" and st.reset or nil), t)
            R.reset(r, st.reset ~= "all" and st.reset or nil)
        elseif st.party then
            ctx.party = {}
            for _, n in ipairs(st.party) do ctx.party[n:lower()] = true end
            q.party = ctx.party
        elseif st.line and M.chant(st.line) then -- as the adapter does
            local text, whole = M.chant(st.line)
            R.chanted(r, text, whole, t)
        elseif st.line then
            for _, h in ipairs(R.feed(r, M.match(d, st.line, ctx), t, q, st.line)) do log(S.apply(s, h), h.t) end
            log(S.tick(s, t), t)
        end
    end
    return out, s, r
end

local SHARED_OFF = {
    { id = "sword", label = "Sword", kind = "buff", duration = 100,
      self = { on = { "^Your sword glows\\." }, off = { "^Your equipment is no longer protected\\." } } },
    { id = "armor", label = "Armor", kind = "buff", duration = 100,
      self = { on = { "^Your armor glows\\." }, off = { "^Your equipment is no longer protected\\." } } },
}

---------------------------------------------------------------- the four ambiguity rules (requirement 17)
eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 0.5, line = "Your skin turns to stone." },
         { 0.6, line = "You protect yourself." } }),
   { "0.5 self stone_skin on message" }, "one cast prints one change")
eq(run({ { 0, line = "You protect yourself." }, { 3 }, { 50, line = "The protection of Stone Skin wears off." } }),
   { "0 self stone_skin on message", "50 self stone_skin off message" },
   "no chant and no line of its own: the shared line waits for the spell's own end line (17.5; typed commands are not read, 17.3)")

eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 0.1, line = "You protect yourself." } }),
   { "0.1 self stone_skin on message" }, "chant: your own")
eq(run({ { 0, line = "Alice chants 'Iron in the blood and iron in the bone, I stand.'" },
         { 0.1, line = "Alice protects Bob." }, { 0.2, line = "Alice protects you." } }),
   { "0.1 Bob iron_will on message", "0.2 self iron_will on message" }, "chant: someone else's cast, for every target")
eq(run({ { 0, line = "Alice chants 'Iron in the blood and iron" }, { 0.1, line = "in the bone, I stand.'" },
         { 0.2, line = "Alice protects Bob." } }),
   { "0.2 Bob iron_will on message" }, "chant: a wrapped chant matches by its start")
eq(run({ { 0, line = "Alice chants 'Iron'" }, { 0.1, line = "Alice protects Bob." }, { 3 } }),
   {}, "chant: too short a start does not count")
eq(run({ { 4, line = "Alice chants 'Rock and stone!.'" }, { 4.1, line = "Alice protects you." } }),
   { "4.1 self stone_skin on message" }, "someone else's chant resolves their spell landing on you")
eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 6, line = "You protect yourself." }, { 9 } }),
   {}, "a chant older than 5 s does not count")
eq(run({ { 0, line = "Alice chants 'Rock and stone!.'" }, { 0.1, line = "Bob chants 'Iron in the blood and iron in the bone, I stand.'" },
         { 0.2, line = "Alice protects you." }, { 3 } }),
   {}, "two chants at once: not resolved by chant")
eq(run({ { 0, line = "Your skin turns to stone." }, { 1.5, line = "You protect yourself." } }),
   { "0 self stone_skin on message" }, "neighbour line before")
eq(run({ { 0, line = "You protect yourself." }, { 1.5, line = "Your skin turns to stone." } }),
   { "0 self stone_skin on message" }, "neighbour line after: the held hit is applied at its own time")
local _, _, r = run({ { 0, line = "You protect yourself." }, { 2.5, line = "Your skin turns to stone." } })
eq(#r.pending, 1, "a neighbour after 2 s is too late: the hit is pending")

eq(run({ { 0, line = "Your sword glows." }, { 50, line = "Your equipment is no longer protected." } },
       { defs = SHARED_OFF }),
   { "0 self sword on message", "50 self sword off message" }, "state: only one candidate is on")
local out
out, _, r = run({ { 0, line = "Your sword glows." }, { 1, line = "Your armor glows." },
                  { 50, line = "Your equipment is no longer protected." }, { 53 } }, { defs = SHARED_OFF })
eq(out, { "0 self sword on message", "1 self armor on message" }, "state: two candidates on, not resolved")
eq(#r.unknown == 1 and not r.unknown[1].pending, true, "an unresolved off line is unknown, not pending")

out, _, r = run({ { 0, line = "You protect yourself." }, { 3 }, { 280, line = "Stone Skin on Andy is near failing." } })
eq(out, { "0 self stone_skin on message", "280 self stone_skin falling message" },
   "later evidence: the warning settles the pending on line")
eq(#r.pending + #r.unknown, 0, "settled hits leave the pending and unknown lists")
eq(run({ { 0, line = "You protect yourself." }, { 3 }, { 50, line = "Andy is already protected by Iron Will" } }),
   { "0 self iron_will on message" }, "later evidence from an active line")
_, _, r = run({ { 0, line = "You protect yourself." }, { 3 }, { 10, line = "You protect yourself." }, { 13 } })
eq(#r.pending, 1, "a newer pending on line replaces the older one")
eq(#r.unknown, 1, "and its unknown entry")
_, _, r = run({ { 0, line = "You protect yourself." }, { 3 }, { 601 } })
eq(#r.pending == 0 and r.unknown[1] and r.unknown[1].pending, false, "pending runs out after the longest duration")

---------------------------------------------------------------- states (requirement 20)
eq(run({ { 0, line = "Your skin turns to stone." }, { 280 }, { 302 }, { 303 }, { 330, line = "The protection of Stone Skin wears off." } }),
   { "0 self stone_skin on message", "280 self stone_skin falling timer", "303 self stone_skin overdue timer",
     "330 self stone_skin off message" }, "self: on, falling, overdue 3 s after the end, fell")
eq(run({ { 0, line = "Your skin turns to stone." }, { 280 }, { 300.2, line = "The protection of Stone Skin wears off." } }),
   { "0 self stone_skin on message", "280 self stone_skin falling timer", "300.2 self stone_skin off message" },
   "an off line just after the end is on time: no overdue in between")
eq(run({ { 0, line = "Your skin turns to stone." }, { 400 } }),
   { "0 self stone_skin on message", "400 self stone_skin falling timer", "400 self stone_skin overdue timer",
     "400 self stone_skin off timer" }, "overdue ends 60 s after endsAt, several steps in one tick")
eq(run({ { 0, line = "Alice protects Bob." }, { 0.1, line = "Your skin turns to stone." }, { 304 } }),
   { "0.1 self stone_skin on message", "304 self stone_skin falling timer", "304 self stone_skin overdue timer" },
   "the shared party line is held, then pending")
eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 0.5, line = "You protect Bob." }, { 301 } }),
   { "0.5 Bob stone_skin on message", "301 Bob stone_skin falling timer", "301 Bob stone_skin off timer" },
   "party: no off line can be seen, so the timer ends it")
eq(run({ { 10, line = "Iron Will on Bob is near failing." }, { 30 } }),
   { "10 Bob iron_will falling message", "30 Bob iron_will off timer" }, "a warning creates a missing record")
eq(run({ { 0, line = "You chant 'Iron in the blood and iron in the bone, I stand.'" }, { 0.5, line = "You protect Bob." },
         { 100, line = "Iron Will on Bob is near failing." }, { 120 } }),
   { "0.5 Bob iron_will on message", "100 Bob iron_will falling message", "120 Bob iron_will off timer" },
   "a warning corrects the end time (protwish, lag)")
eq(run({ { 5, line = "Bob is already protected by Iron Will" }, { 6, line = "Bob is already protected by Iron Will" },
         { 3605 }, { 3606 } }),
   { "5 Bob iron_will on message", "3606 Bob iron_will off timer" }, "active starts a record without deadlines; maxAge ends it")
eq(run({ { 0, line = "Your flesh begins to rot." }, { 3599 }, { 3600 } }),
   { "0 self rot on message", "3600 self rot off timer" }, "a debuff without duration ends after maxAge")
eq(run({ { 0, line = "Your flesh begins to rot." }, { 10, line = "Your flesh stops rotting." } }),
   { "0 self rot on message", "10 self rot off message" }, "debuff off line")
eq(run({ { 0, line = "Your skin turns to stone." }, { 5, line = "Bob's flesh begins to rot." }, { 6, reset = "self" } }),
   { "0 self stone_skin on message", "5 Bob rot on message", "6 self stone_skin off reset" }, "reset one person")
eq(run({ { 0, line = "Your skin turns to stone." }, { 5, line = "Bob's flesh begins to rot." }, { 6, reset = "all" } }),
   { "0 self stone_skin on message", "5 Bob rot on message", "6 Bob rot off reset", "6 self stone_skin off reset" },
   "reset everyone")
eq(run({ { 0, line = "Your skin turns to stone." }, { 10, line = "Your skin turns to stone." } }),
   { "0 self stone_skin on message", "10 self stone_skin on message" }, "a recast sets the deadlines again")
eq(run({ { 0, line = "Your skin turns to stone." }, { 10, line = "Your skin turns to stone." }, { 290 } },
       { overrides = { stone_skin = { refresh = false } } }),
   { "0 self stone_skin on message", "290 self stone_skin falling timer" }, "refresh = false keeps the deadlines")
eq(run({ { 0, line = "Your skin turns to stone." }, { 5, line = "Your flesh begins to rot." } },
       { overrides = { rot = { clears = "buff" } } }),
   { "0 self stone_skin on message", "5 self stone_skin off message", "5 self rot on message" }, "clears")
eq(run({ { 0, line = "Your skin turns to stone." }, { 100 } }, { settings = { duration = { stone_skin = 50 } } }),
   { "0 self stone_skin on message", "100 self stone_skin falling timer", "100 self stone_skin overdue timer" },
   "the player's duration setting")
eq(run({ { 0, line = "Your skin turns to stone." }, { 3599 } }, { settings = { duration = { stone_skin = false } } }),
   { "0 self stone_skin on message" }, "timer off: no deadlines until maxAge")

---------------------------------------------------------------- hidden protections (requirement 2, `hidden`)
-- Phantom has no chant and shares Stone Skin's start line, like phantom wings and eagle wings. It is hidden, so it
-- never gets a record, but its casts must not be credited to Stone Skin.
local PHANTOM = { overrides = { phantom = { label = "Phantom", kind = "buff", hidden = "all",
    self = { on = { "^Your skin turns to stone\\." }, off = { "^Phantom fades\\." } } } } }
eq(run({ { 0, line = "Your skin turns to stone." }, { 3 } }, PHANTOM), {},
   "a line shared with a hidden spell is not credited to the visible one")
eq(run({ { 0, line = "Your skin turns to stone." }, { 3 }, { 60, line = "Phantom fades." } }, PHANTOM), {},
   "the hidden spell's own line settles it, with no record")
eq(run({ { 0, line = "Your skin turns to stone." }, { 3 }, { 60, line = "The protection of Stone Skin wears off." } }, PHANTOM),
   { "0 self stone_skin on message", "60 self stone_skin off message" }, "the visible spell's own line settles it as before")
eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 0.5, line = "Your skin turns to stone." } }, PHANTOM),
   { "0.5 self stone_skin on message" }, "the chant still names the visible spell")
local HALF = { overrides = { stone_skin = { hidden = "party" } } }
eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 0.2, line = "You protect Bob." },
         { 0.3, line = "You protect yourself." } }, HALF),
   { "0.3 self stone_skin on message" }, "hidden = party: kept on the player, not on others")
eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 0.2, line = "You protect Bob." } }),
   { "0.2 Bob stone_skin on message" }, "(without hidden, the same cast is kept on Bob)")

---------------------------------------------------------------- who and the party list (15, 31, 36)
eq(run({ { 0, line = "Stone Skin on Carol is near failing." } }), {}, "not in the party: nothing")
eq(run({ { 0, party = { "Bob", "Alice", "Carol" } }, { 1, line = "Stone Skin on Carol is near failing." } }),
   { "1 Carol stone_skin falling message" }, "a new party member is tracked")
eq(run({ { 0, line = "You chant 'Rock and stone!.'" }, { 0.5, line = "You protect Bob." }, { 1, party = { "Alice" } },
         { 2, line = "Stone Skin on Bob is near failing." }, { 281 }, { 301 } }),
   { "0.5 Bob stone_skin on message", "281 Bob stone_skin falling timer", "301 Bob stone_skin off timer" },
   "someone who left keeps the record, but new lines about them are dropped")
eq(run({ { 0, line = "Stone Skin on Andy is near failing." } }, { me = false }), {}, "without the player's name")
eq(run({ { 0, line = "Bob is already protected by Stone Skin and has been for a while" } }),
   { "0 Bob stone_skin on message" }, "a line wrapped after the pattern's text still matches (requirement 19)")

---------------------------------------------------------------- restart (requirement 39)
local _, s1 = run({ { 0, line = "Your skin turns to stone." }, { 100, line = "Bob's flesh begins to rot." } })
local saved = T.load(T.dump({ records = s1.records }))
local s2 = S.new(H.build(), {}, T.records(saved.records))
local back = {}
for _, c in ipairs(S.tick(s2, 1000)) do back[#back + 1] = c.who .. " " .. c.id .. " " .. c.state end
eq(back, { "self stone_skin falling", "self stone_skin overdue", "self stone_skin off" },
   "after a restart, records move on by the clock; the debuff is still within maxAge")
eq(S.get(s2, "bob").rot.state, "on", "get ignores the case of the name")

---------------------------------------------------------------- handle (requirement 7)
eq(run({ { 0, line = "Your flesh begins to rot." } },
       { overrides = { rot = { handle = function(h) return { { id = h.id, phase = h.phase, who = h.who, t = h.t + 1 } } end } } }),
   { "0 self rot on message" }, "handle can change a hit")
eq(run({ { 0, line = "Your flesh begins to rot." } }, { overrides = { rot = { handle = function() return {} end } } }),
   {}, "handle can drop a hit")
local d = H.build(nil, { rot = { handle = function() error("boom") end } })
local s = S.new(d)
local res = S.apply(s, { id = "rot", phase = "on", who = "self", t = 0 })
eq(#res == 1 and res.error ~= nil, true, "a failing handle is reported and the hit applied as it is")

---------------------------------------------------------------- get returns copies (51, 54)
local cp = S.get(s, "self").rot
cp.state = "changed"
eq(S.get(s, "self").rot.state, "on", "get returns a copy")
eq(cp.last, nil, "copies hold only contract fields")
H.done()
