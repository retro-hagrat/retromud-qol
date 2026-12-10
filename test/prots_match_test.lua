-- Tests for src/scripts/protections/match.lua (spec requirements 15, 16, 32). Run: sh test/run.sh
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local H = dofile(root .. "/test/prots_lib.lua")(root)
local M, eq = H.L.match, H.eq
local d = H.build()
local ctx = { party = { bob = true, alice = true }, me = "andy" }

local function hits(line, c)
    local out = {}
    for _, h in ipairs(M.match(d, line, c or ctx)) do out[#out + 1] = h.id .. " " .. h.phase .. " " .. h.who end
    return table.concat(out, ", ")
end

eq(hits("Your skin turns to stone."), "stone_skin on self", "self pattern")
eq(hits("You protect yourself."), "stone_skin on self, iron_will on self", "shared line: every candidate, in order")
eq(hits("You protect Bob."), "stone_skin on Bob, iron_will on Bob", "party pattern names who")
eq(hits("Stone Skin on Andy is near failing."), "stone_skin warn self", "the player's own name becomes self")
eq(hits("Stone Skin on andy is near failing."), "stone_skin warn self", "own name in any case")
eq(hits("Stone Skin on Carol is near failing."), "", "not in the party: dropped")
eq(hits("Bob's flesh begins to rot."), "rot on Bob", "possessive")
eq(hits("Alice protects you."), "stone_skin on self, iron_will on self", "a captured 'you' becomes self")
eq(hits("Nothing to see here."), "", "no match")
eq(hits("Stone Skin on Andy is near failing.", { party = {} }), "", "without the player's name, it is a stranger")

eq(M.who("You", {}, nil), "self", "you")
eq(M.who("yourself", {}, nil), "self", "yourself")
eq(M.who("Bob's", { bob = true }, nil), "Bob", "trailing 's")
eq(M.who("Bob", {}, nil), nil, "not in party")
eq(M.who("bob's", { bob = "Bob" }, nil), "Bob", "the party list spells the name")

-- chant lines
eq({ M.chant("You chant 'Rock and stone!.'") }, { "Rock and stone!.", true }, "own chant")
eq({ M.chant("Bob chants 'Rock and stone!.'") }, { "Rock and stone!.", true }, "someone else's chant")
eq({ M.chant("Bob chants 'Iron in the blood and iron") }, { "Iron in the blood and iron", false }, "wrapped chant")
eq(M.chant("Bob says: chants 'x'"), nil, "not a chant")
eq({ M.chant("The orc chants 'Rock and stone!.'") }, { "Rock and stone!.", true }, "a monster's chant")

-- pssa block (requirement 32)
local st = {}
eq(M.pssa(st, "pssa"), nil, "command echo ignored")
eq(M.pssa(st, "=========================="), nil, "rule opens")
eq(M.pssa(st, "|Bob    | HP: 10/10 | SP: 5/5 | EP: 1/1 |"), nil, "row")
eq(M.pssa(st, "|Alice the Bold | HP: 10/10 |"), nil, "row with spaces")
eq(M.pssa(st, "=========================="), { "Bob", "Alice the Bold" }, "rule closes and returns names")
eq(M.pssa(st, "|Carol | x |"), nil, "rows outside a block are ignored")
eq(M.pssa(st, "====="), nil, "opens again")
eq(M.pssa(st, "Something else"), nil, "other line drops the block")
eq(M.pssa(st, "====="), nil, "so this rule opens a new block")
eq(M.pssa(st, "You are not in a party."), {}, "no party: an empty list")

-- name lists (protect party): (?<whos>...)
eq(M.names("Ann, Bob and Cy"), { "Ann", "Bob", "Cy" }, "a list is split on commas and and")
eq(M.names("(*Ann*) and Bob"), { "Ann", "Bob" }, "(*name*) marks are dropped")
eq(M.listStart("Andy, Ann, Bob and"), true, "the first half of a wrapped list")
eq(M.listStart("Bob is here."), false, "an ordinary line is not")
local dl = H.build({ { id = "pp", label = "Protect party", kind = "buff",
    party = { on = { "^(?<whos>[A-Z][\\w, ]*?) glows? purple for a moment\\." } } } })
local function lhits(line, prev)
    local out = {}
    for _, h in ipairs(M.match(dl, line, { party = { bob = "Bob", alice = "Alice" }, me = "andy", prev = prev })) do
        out[#out + 1] = h.who
    end
    return table.concat(out, ",")
end
eq(lhits("Andy, Carol and Bob glow purple for a moment.  Alice seems to be unaffected."), "self,Bob",
   "one hit per party member in the list; the player is self; strangers are dropped")
eq(lhits("Bob glow purple for a moment.", "Andy, Carol and"), "self,Bob", "a wrapped list joins the line before")
eq(lhits("Bob glows purple for a moment.", "You say: hi."), "Bob", "a line before that is not a list is ignored")
H.done()
