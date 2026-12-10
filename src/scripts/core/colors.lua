-- core/colors: the "night sky" colour scheme. Every message reads its colours from here, so the scheme
-- changes in one place. Values are Mudlet colour names (color_table), made for a black background.
rmqol = rmqol or {}
rmqol.colors = {
    tag = "dodger_blue",         -- [walk], [wt], [prot]
    heading = "gold",            -- list titles, people
    name = "light_steel_blue",   -- place names, protection labels
    reversed = "plum",           -- places reached by a reversed walk
    dim = "slate_gray",          -- other names, hints, (no timer)
    highlight = "aquamarine",    -- what the player typed
    ok = "spring_green",         -- a walk starting, a protection on
    warn = "orange",             -- a protection falling, a start-check warning
    err = "tomato",              -- refusals
    debuff = "hot_pink",         -- debuffs
}

-- `text` in the colour of `role`.
function rmqol.c(role, text)
    return ("<%s>%s<reset>"):format(rmqol.colors[role] or "white", tostring(text))
end

-- One message: "[tag] text". Level "ok", "warn" or "err" colours the text; anything else leaves it as it is.
function rmqol.say(tag, text, level)
    local body = rmqol.colors[level] and level ~= "tag" and rmqol.c(level, text) or text
    _G.cecho(rmqol.c("tag", "[" .. tag .. "]") .. " " .. body .. "\n")
end
