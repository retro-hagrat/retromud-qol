-- core/lifecycle: the rmqol global, handler bookkeeping and uninstall cleanup.
-- Mudlet runs this script on install and on every profile load, so running it again must not stack handlers.
rmqol = rmqol or {}
rmqol.name = "retromud-qol"
rmqol.version = "@VERSION@"
rmqol.ids = rmqol.ids or {} -- kept across reruns so the old handlers can be killed
rmqol.stops = rmqol.stops or {} -- [name] = fn, run on uninstall before the global goes

-- Register a module's clean-up (timers, events to raise). Keyed by name, so a rerun replaces it.
function rmqol.atStop(name, fn)
    rmqol.stops[name] = fn
end

-- Register an event handler that uninstall will kill.
function rmqol.on(event, fn)
    local id = registerAnonymousEventHandler(event, fn)
    rmqol.ids[#rmqol.ids + 1] = id
    return id
end

function rmqol.stop()
    for _, id in ipairs(rmqol.ids) do killAnonymousEventHandler(id) end
    rmqol.ids = {}
end

-- Each module lists its commands here, so `qol help` cannot drift from what is installed. Keyed by command,
-- so a rerun of a module's script replaces its line.
rmqol.helps = rmqol.helps or {}
function rmqol.addHelp(cmd, text)
    rmqol.helps[cmd] = text
end

-- `qol` prints the version, `qol help` lists the commands.
function rmqol.help(arg)
    rmqol.say("qol", rmqol.name .. " " .. rmqol.c("dim", rmqol.version))
    if (arg or ""):match("^%s*help%s*$") then
        local cmds = {}
        for cmd in pairs(rmqol.helps) do cmds[#cmds + 1] = cmd end
        table.sort(cmds)
        for _, cmd in ipairs(cmds) do
            _G.cecho(("  %s %s\n"):format(rmqol.c("name", ("%-26s"):format(cmd)), rmqol.helps[cmd]))
        end
    else
        rmqol.say("qol", "type " .. rmqol.c("highlight", "qol help") .. " for the commands", "dim")
    end
end

rmqol.stop()
-- Mudlet removes the package's editor items itself; handlers and the global are ours to remove.
rmqol.on("sysUninstallPackage", function(_, pkg)
    if pkg ~= rmqol.name then return end
    for _, fn in pairs(rmqol.stops) do pcall(fn) end
    rmqol.stop()
    rmqol = nil
end)
