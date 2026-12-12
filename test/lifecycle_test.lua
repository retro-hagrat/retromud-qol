-- Tests for src/scripts/core/lifecycle.lua. Run from the repo root: lua test/lifecycle_test.lua
local root = (arg[0]:match("^(.*)/test/[^/]*$")) or "."
local path = root .. "/src/scripts/core/lifecycle.lua"

local fails, count = 0, 0
local function eq(got, want, label)
    count = count + 1
    if got ~= want then
        fails = fails + 1
        print(("FAIL %s\n   got:  %s\n   want: %s"):format(label, tostring(got), tostring(want)))
    end
end

-- fake Mudlet event registry
local handlers, nextId = {}, 0
function registerAnonymousEventHandler(event, fn)
    nextId = nextId + 1
    handlers[nextId] = { event = event, fn = fn }
    return nextId
end
function killAnonymousEventHandler(id) handlers[id] = nil end
local function live()
    local n = 0
    for _ in pairs(handlers) do n = n + 1 end
    return n
end
local function fire(event, ...)
    local ids = {}
    for id, h in pairs(handlers) do if h.event == event then ids[#ids + 1] = id end end
    for _, id in ipairs(ids) do if handlers[id] then handlers[id].fn(event, ...) end end
end

local before = {}
for k in pairs(_G) do before[k] = true end

dofile(path)
eq(type(rmqol), "table", "install creates rmqol")
eq(live(), 1, "install registers one handler")

rmqol.on("sysLoadEvent", function() end)
dofile(path)
eq(live(), 1, "rerun kills old handlers instead of stacking them")

-- qol / qol help
local printed = {}
function cecho(t) printed[#printed + 1] = t end
dofile(root .. "/src/scripts/core/colors.lua")
rmqol.addHelp("zed <x>", "last")
rmqol.addHelp("abc", "first")
rmqol.addHelp("abc", "first, replaced")
rmqol.help()
local all = table.concat(printed)
eq(all:find("qol help", 1, true) ~= nil, true, "qol points to qol help")
eq(all:find("zed", 1, true), nil, "qol alone lists no commands")
printed = {}
rmqol.help(" help ")
all = table.concat(printed):gsub("<[%a_]+>", "")
eq(all:find("abc +first, replaced") ~= nil, true, "help lists a command, a rerun replaces its line")
eq(all:find("abc", 1, true) < all:find("zed", 1, true), true, "help is sorted")
eq(select(2, all:gsub("abc", "")), 1, "a command is listed once")
cecho = nil -- the fake is ours, not a leak of the package

fire("sysUninstallPackage", "retromud-mapper")
eq(type(rmqol), "table", "another package's uninstall is ignored")

fire("sysUninstallPackage", "retromud-qol")
eq(rmqol, nil, "uninstall clears rmqol")
eq(live(), 0, "uninstall kills every handler")

local leaked = {}
for k in pairs(_G) do if not before[k] then leaked[#leaked + 1] = k end end
eq(table.concat(leaked, ","), "", "no new globals left after uninstall")

dofile(path)
eq(live(), 1, "reinstall after uninstall works")

print(fails == 0 and ("ok (%d checks)"):format(count) or ("%d of %d checks FAILED"):format(fails, count))
os.exit(fails == 0 and 0 or 1)
