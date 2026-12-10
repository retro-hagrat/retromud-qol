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

function rmqol.help()
    rmqol.say("rmqol", rmqol.name .. " " .. rmqol.c("dim", rmqol.version))
end

rmqol.stop()
-- Mudlet removes the package's editor items itself; handlers and the global are ours to remove.
rmqol.on("sysUninstallPackage", function(_, pkg)
    if pkg ~= rmqol.name then return end
    for _, fn in pairs(rmqol.stops) do pcall(fn) end
    rmqol.stop()
    rmqol = nil
end)
