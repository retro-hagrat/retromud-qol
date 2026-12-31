-- feast/feast: counts down the rounds to a feast. The race power says "<name>'s jaws widen..." when the feast
-- starts, and it lands 3 combat rounds later (set_time(3) in /cmds/race/_feast.c; one round is one
-- "*** NEW ROUND ***" line). The line names who feasts, not who is the target.
-- shortcut: the round the feast lands is not confirmed in a log, only that it takes 3 rounds; a feast that was
-- interrupted (death, stun) shows no line, so only the feaster's death is noticed. Upgrade when a log shows both.
rmqol = rmqol or {}
rmqol.feast = rmqol.feast or {}
local F = rmqol.feast

F.ROUNDS = 3
F.enabled = true
F.active = {} -- [feaster name] = rounds left
F.send = F.send or function(cmd) send(cmd, false) end

local function think(name, left)
    local what = left == 1 and "1 round" or (left .. " rounds")
    F.send("think Feast incoming (" .. what .. "): " .. name)
end

-- Feed every line of output in. Returns true when the line was one the countdown reacted to.
function F.line(line)
    if not F.enabled then return false end
    local name = line:match("^(.-)'s jaws widen and a bit of drool slobbers from them%.$")
    if name and name ~= "" then
        F.active[name] = F.ROUNDS
        think(name, F.ROUNDS)
        return true
    end
    if line:match("^%s*%*%*%* NEW ROUND %*%*%*%s*$") then
        local any = false
        for who, left in pairs(F.active) do
            any = true
            left = left - 1
            if left <= 0 then
                F.active[who] = nil
                F.send("think Feast lands now: " .. who)
            else
                F.active[who] = left
                think(who, left)
            end
        end
        return any
    end
    local dead = line:match("^(.-) is DEAD, R%.I%.P%.$")
    if dead and F.active[dead] then
        F.active[dead] = nil
        return true
    end
    return false
end

rmqol.atStop("feast", function() F.active = {} end)
