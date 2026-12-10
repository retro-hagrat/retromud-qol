-- protections/view: the text for state changes, `prot`, `prot unknown` and `prot help` (spec 4.9).
-- Returns strings with colour tags from core/colors.lua; the adapter prints them.
rmqol = rmqol or {}
rmqol.protlib = rmqol.protlib or {}
local V = {}
rmqol.protlib.view = V

local c = function(role, text) return rmqol.c(role, text) end
local ROLE = { on = "ok", falling = "warn", overdue = "dim", off = "err" }
local CAUSE = { message = "fell", timer = "expired", reset = "reset" }

function V.clock(seconds)
    seconds = math.max(0, math.floor(seconds + 0.5))
    return ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

local function person(who) return who == "self" and "You" or who end

local function pad(text, width) return text .. string.rep(" ", math.max(1, width - #text)) end

-- One line for a change of state (spec requirement 41). d is the definition, or nil if it is gone.
function V.change(ch, d, now)
    local label = d and d.label or ch.id
    local debuff = d and d.kind == "debuff"
    local what
    if ch.state == "off" then
        what = CAUSE[ch.cause] or "off"
    else
        what = ch.state
        local r = ch.record
        if r and r.endsAt and ch.state ~= "overdue" then what = what .. " " .. c("dim", "(" .. V.clock(r.endsAt - now) .. ")") end
    end
    return ("%s: %s %s"):format(person(ch.who), c(debuff and "debuff" or "name", label),
        c(debuff and "debuff" or ROLE[ch.state] or "dim", what))
end

local function timeText(r, now)
    if r.state == "overdue" and r.endsAt then return V.clock(now - r.endsAt) .. " over" end
    if r.endsAt then return V.clock(r.endsAt - now) .. " left" end
    return "(no timer)"
end

-- records: { [who] = { [id] = record } }. only: one person to show, or nil for everyone.
-- hints: list of extra lines. Returns the lines of the summary (spec requirement 42).
function V.summary(records, defs, now, only, hints)
    local people = {}
    for who, recs in pairs(records) do
        if next(recs) and (only == nil or who:lower() == only:lower()) then people[#people + 1] = who end
    end
    table.sort(people, function(a, b)
        if a == "self" or b == "self" then return a == "self" end
        return a:lower() < b:lower()
    end)
    local lines = { c("heading", ("Protections (%d %s)"):format(#people, #people == 1 and "person" or "people")) }
    if #people == 0 then
        lines[#lines + 1] = "  " .. c("dim", only and ("nothing tracked for " .. person(only)) or "no protections tracked")
    end
    for _, who in ipairs(people) do
        lines[#lines + 1] = ""
        lines[#lines + 1] = "  " .. c("heading", person(who))
        local rows = {}
        for id, r in pairs(records[who]) do
            rows[#rows + 1] = { r = r, d = defs.byId[id] or { label = id, kind = "buff" } }
        end
        table.sort(rows, function(a, b)
            if a.d.kind ~= b.d.kind then return a.d.kind == "buff" end
            local ea, eb = a.r.endsAt or math.huge, b.r.endsAt or math.huge
            if ea ~= eb then return ea < eb end
            return a.d.label < b.d.label
        end)
        for _, row in ipairs(rows) do
            local debuff = row.d.kind == "debuff"
            local role = debuff and "debuff" or ROLE[row.r.state] or "dim"
            lines[#lines + 1] = "    " .. c(debuff and "debuff" or "name", pad(row.d.label, 17))
                .. c(role, pad(row.r.state, 10)) .. c(row.r.endsAt and role or "dim", timeText(row.r, now))
        end
    end
    for _, h in ipairs(hints or {}) do lines[#lines + 1] = c("dim", h) end
    return lines
end

-- The unresolved lines, newest last (spec requirement 43).
function V.unknown(list, defs, now)
    if #list == 0 then return { c("dim", "no unresolved lines") } end
    local lines = { c("heading", ("Unresolved lines (%d)"):format(#list)) }
    for _, u in ipairs(list) do
        local labels = {}
        for i, id in ipairs(u.cands) do
            if i > 4 then labels[#labels + 1] = ("%d more"):format(#u.cands - 4) break end
            labels[#labels + 1] = defs.byId[id] and defs.byId[id].label or id
        end
        lines[#lines + 1] = ("  %s ago  %s"):format(V.clock(now - u.t), u.line or "?")
        lines[#lines + 1] = "      " .. c("dim", ("%s: %s%s"):format(person(u.who), table.concat(labels, ", "),
            u.pending and "  (still pending)" or ""))
    end
    return lines
end

V.HELP = {
    "prot                       every protection tracked",
    "prot self | prot <name>    one person",
    "prot time <name> <seconds>|default|off   duration of a protection",
    "prot warn <name> <seconds>|default|off   warning time before the end",
    "prot reset [self|<name>]   forget protections",
    "prot name <name>           your character's name",
    "prot pssa                  read the party list from the game",
    "prot unknown               lines that could not be resolved",
    "prot highlight on|off      colour matched lines",
    "prot watch [<name> [<n>]]  list, add, or move to number n, the protections the GUI shows",
    "prot unwatch <name>        stop showing a protection in the GUI",
}

function V.help()
    local lines = { c("heading", "Protections commands") }
    for _, h in ipairs(V.HELP) do lines[#lines + 1] = "  " .. h end
    return lines
end
