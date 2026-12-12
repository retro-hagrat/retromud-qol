-- eq/eq: `req` and `rmob`, equipment lookups on retroeq.com. The idea and the query come from Froggy's
-- "EQ lookup commands for Mudlet". Each result row has a [ menu ]: copy, say to the party, open in the browser.
rmqol = rmqol or {}
local E = {}
rmqol.eq = E

E.host = "https://retroeq.com/"
rmqol.addHelp("req <item>[,<item>...]", "look up items on retroeq.com")
rmqol.addHelp("rmob <mob>[,<mob>...]", "look up the items of mobs on retroeq.com")
rmqol.addHelp("reqset [<setting> <value>]", "show or change the req and rmob settings")
E.page = "query_eq_simple"
E.say = "party say" -- what the menu sends to the game
E.max = 50 -- rows shown; a short search term can match thousands
local PARSE_MAX, LINE_MAX = 1000, 300 -- the site is not trusted: bound what one answer can cost
local ROLES = { "name", "highlight" } -- row colours, in turn, until the player sets their own
local WINDOW = "rmqol-eq"
local CLICKS = { copy = true, say = true, item = true, mob = true }

-- Settings: { player = string|nil, unavailable = bool, window = bool, click = "copy"|"say"|"item"|"mob",
-- colors = { colour name, ... } }. They live in the settings folder, which survives an update (AGENTS.md).
local FILE = "eq_settings.lua"
E.cfg = { unavailable = false, window = false, click = "copy", colors = {} }

local function known(name) -- a Mudlet colour name, safe to put in a cecho tag
    return type(name) == "string" and name:match("^[%w_]+$") ~= nil and (not color_table or color_table[name] ~= nil)
end

-- A settings table that is safe to use, from whatever was in the file.
function E.clean(v)
    v = type(v) == "table" and v or {}
    local out = { unavailable = v.unavailable == true, window = v.window == true,
                  click = CLICKS[v.click] and v.click or "copy", colors = {} }
    if type(v.player) == "string" and v.player:match("^[%w_%-]+$") then out.player = v.player end
    for _, c in ipairs(type(v.colors) == "table" and v.colors or {}) do
        if known(c) then out.colors[#out.colors + 1] = c end
    end
    return out
end

local function path()
    return getMudletHomeDir() .. "/retromud-qol-settings/" .. FILE
end

function E.load()
    local f = io.open(path(), "r")
    if not f then return end
    local s = f:read("*a")
    f:close()
    E.cfg = E.clean(rmqol.protlib.store.load(s))
end

function E.save()
    local dir = getMudletHomeDir() .. "/retromud-qol-settings"
    if lfs and not lfs.attributes(dir) then lfs.mkdir(dir) end
    local f, err = io.open(path(), "w")
    if not f then return rmqol.say("eq", "could not save the settings: " .. tostring(err), "err") end
    f:write(rmqol.protlib.store.dump(E.cfg))
    f:close()
end

-- Whose own equipment to include: the setting, or the name given to `prot name`.
local function player()
    if E.cfg.player then return E.cfg.player end
    local me = rmqol.prots and rmqol.prots.me and rmqol.prots.me()
    return me and me:match("^[%w_%-]+$") and me or nil
end

-- Percent-encode `s` for a query value. Commas stay: the site reads "a,b" as two terms.
function E.encode(s)
    return (s:gsub("[^%w%-%._~,]", function(c) return ("%%%02X"):format(c:byte()) end))
end

-- kind is "item" or "mob". `html` leaves out fmt=txt, for the browser.
function E.url(kind, terms, html)
    local key = kind == "mob" and "mob" or "item_name"
    local who = player()
    return ("%s%s?%sunavailable=%s&%s%s=%s"):format(E.host, E.page, html and "" or "fmt=txt&", tostring(E.cfg.unavailable),
        who and ("player=" .. E.encode(who) .. "&") or "", key, E.encode(terms))
end

-- "modus operandi (Cepheus) - dagger ..." -> { text=, item="modus operandi", mob="Cepheus" }. A row in some
-- other shape keeps its text and has no item or mob.
function E.parse(body)
    local rows = {}
    for line in (body or ""):gmatch("[^\r\n]+") do
        if #rows >= PARSE_MAX then break end
        -- control characters (ESC, bell, ...) would reach the terminal, and `send` with them the game
        local text = line:gsub("%c", " "):sub(1, LINE_MAX):match("^%s*(.-)%s*$")
        if text ~= "" then
            local item, mob = text:match("^(.-) %(([^()]*)%) %- ")
            rows[#rows + 1] = { text = text, item = item, mob = mob }
        end
    end
    return rows
end

-- The game's text must not be read as colour or style tags by cecho (AGENTS.md: `<b>` and friends).
local function plain(s) return (s:gsub("<", "< ")) end

-- The menu entries of a row, the player's default click first (a left click runs the first).
local function menu(row)
    local all = {
        { "copy", "copy", function() setClipboardText(row.text) end, "copy to the clipboard" },
        { "say", "say", function() send(E.say .. " " .. row.text, false) end, "send to the game: " .. E.say },
    }
    if row.item then
        all[#all + 1] = { "item", "item", function() openWebPage(E.url("item", row.item, true)) end,
                          "open " .. plain(row.item) .. " in the browser" }
    end
    if row.mob then
        all[#all + 1] = { "mob", "mob", function() openWebPage(E.url("mob", row.mob, true)) end,
                          "open the items of " .. plain(row.mob) .. " in the browser" }
    end
    for i, e in ipairs(all) do -- table.sort is not stable; move the default to the front by hand
        if e[1] == E.cfg.click then table.insert(all, 1, table.remove(all, i)) break end
    end
    local acts, hints = {}, {}
    for _, e in ipairs(all) do acts[#acts + 1], hints[#hints + 1] = e[3], e[4] end
    return acts, hints, all[1][2]
end

local function rowColor(i)
    local c = E.cfg.colors
    if #c > 0 then return ("<%s>"):format(c[(i - 1) % #c + 1]) end
    return ("<%s>"):format(rmqol.colors[ROLES[i % #ROLES + 1]])
end

function E.show(rows, terms)
    local win = "main"
    if E.cfg.window then
        win = WINDOW
        openUserWindow(win)
    end
    local function say(text, level) -- rmqol.say prints to the main window only
        if win == "main" then return rmqol.say("eq", text, level) end
        cecho(win, rmqol.c("tag", "[eq]") .. " " .. (level and rmqol.c(level, text) or text) .. "\n")
    end
    if #rows == 0 then return say("nothing found for " .. plain(terms), "warn") end
    say(("%d found for %s"):format(#rows, rmqol.c("highlight", plain(terms))))
    for i = 1, math.min(#rows, E.max) do
        local acts, hints, label = menu(rows[i])
        local tag = rmqol.c("dim", "[ " .. (win == "main" and "menu" or label) .. " ] ")
        -- a user window has no right-click menu, so it gets one link: the default action
        if win == "main" then cechoPopup(win, tag, acts, hints, true)
        else cechoLink(win, tag, acts[1], hints[1], true) end
        cecho(win, rowColor(i) .. plain(rows[i].text) .. "<reset>\n")
    end
    if #rows > E.max then
        say(("%d more not shown: search for more words"):format(#rows - E.max), "warn")
    end
end

-- Terms of the requests in flight, by url: sysGetHttpDone fires for every package, so we only answer ours.
local pending = {}

function E.lookup(kind, terms)
    terms = (terms or ""):match("^%s*(.-)%s*$")
    if terms == "" then
        return rmqol.say("eq", kind == "mob" and "rmob <mob>[,<mob>...]" or "req <item>[,<item>...]", "warn")
    end
    if not getHTTP then return rmqol.say("eq", "this needs Mudlet 4.10 or newer", "err") end
    local url = E.url(kind, terms)
    pending[url] = { terms = terms, kind = kind }
    getHTTP(url)
end

function E.done(_, url, body)
    local p = pending[url]
    if not p then return end
    pending[url] = nil
    E.show(E.parse(body), p.terms)
end

function E.failed(_, err, url)
    local p = pending[url]
    if not p then return end
    pending[url] = nil
    rmqol.say("eq", "could not get the results: " .. plain(tostring(err)), "err")
end

local function describe()
    local c = E.cfg
    local lines = {
        "player: " .. (c.player or (player() and player() .. " (from prot name)") or "not set"),
        "unavailable items: " .. (c.unavailable and "shown" or "hidden"),
        "results window: " .. (c.window and "separate" or "main"),
        "left click: " .. c.click,
        "colours: " .. (#c.colors > 0 and table.concat(c.colors, " ") or "default"),
    }
    for _, l in ipairs(lines) do rmqol.say("eq", l) end
end

local function onoff(v) if v == "on" then return true elseif v == "off" then return false end end

-- reqset <setting> <value>: see README.md.
function E.cmd(arg)
    local key, val = (arg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    local c = E.cfg
    if key == "" then return describe() end
    if key == "player" then
        if val == "off" then c.player = nil
        elseif val:match("^[%w_%-]+$") then c.player = val
        else return rmqol.say("eq", "reqset player <name>|off", "warn") end
    elseif key == "unavailable" or key == "window" then
        local b = onoff(val)
        if b == nil then return rmqol.say("eq", "reqset " .. key .. " on|off", "warn") end
        c[key] = b
        if key == "window" and not b and closeUserWindow then pcall(closeUserWindow, WINDOW) end
    elseif key == "click" then
        if not CLICKS[val] then return rmqol.say("eq", "reqset click copy|say|item|mob", "warn") end
        c.click = val
    elseif key == "colors" then
        local list = {}
        if val ~= "default" then
            for name in val:gmatch("%S+") do
                if not known(name) then return rmqol.say("eq", "not a colour name: " .. plain(name) .. " (see: lua showColors())", "err") end
                list[#list + 1] = name
            end
            if #list == 0 then return rmqol.say("eq", "reqset colors <name> [<name>...]|default", "warn") end
        end
        c.colors = list
    else
        return rmqol.say("eq", "reqset player|unavailable|window|click|colors", "warn")
    end
    E.save()
    describe()
end

-- Handlers go in once; a rerun of this script has already had its old ones killed by lifecycle.lua.
if rmqol.on then
    rmqol.on("sysGetHttpDone", E.done)
    rmqol.on("sysGetHttpError", E.failed)
    rmqol.atStop("eq", function() if closeUserWindow then pcall(closeUserWindow, WINDOW) end end)
    E.load()
end
