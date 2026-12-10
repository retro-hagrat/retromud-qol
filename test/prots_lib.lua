-- Shared set-up for the protections tests: loads the plain-Lua modules (not the adapter), Mudlet's regex
-- library and a small assertion kit. Usage: local H = dofile(root .. "/test/prots_lib.lua")(root)
return function(root)
    rex = require "rex_pcre2"
    local dir = root .. "/src/scripts/"
    dofile(dir .. "core/colors.lua")
    for _, m in ipairs({ "defs", "match", "resolve", "state", "view", "store" }) do
        dofile(dir .. "protections/" .. m .. ".lua")
    end
    local L = rmqol.protlib
    local H = { L = L, fails = 0, count = 0 }

    -- The adapter's compile, with lrexlib-pcre2 as in Mudlet.
    function H.compile(p)
        local ok, r = pcall(rex.new, p)
        if not ok or not r then return nil, r end
        return function(line)
            local s, _, caps = r:tfind(line)
            return s and caps or nil
        end
    end

    local function show(v)
        if type(v) == "table" then return (L.store.dump(v):gsub("^return ", ""):gsub("\n$", "")) end
        return tostring(v)
    end

    function H.eq(got, want, label)
        H.count = H.count + 1
        if show(got) ~= show(want) then
            H.fails = H.fails + 1
            print(("FAIL %s\n   got:  %s\n   want: %s"):format(label, show(got), show(want)))
        end
    end

    function H.done()
        print(H.fails == 0 and ("ok (%d checks)"):format(H.count)
            or ("%d of %d checks FAILED"):format(H.fails, H.count))
        os.exit(H.fails == 0 and 0 or 1)
    end

    -- Made-up definitions in the shape of the generated ones. The lines are invented, not the game's.
    H.DEFS = {
        { id = "stone_skin", label = "Stone Skin", kind = "buff", duration = 300, warn = 20, chant = "Rock and stone!",
          self = { on = { "^Your skin turns to stone\\.", "^You protect yourself\\." },
                   off = { "^The protection of Stone Skin wears off\\." } },
          party = { on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
                    warn = { "^Stone Skin on (?<who>\\w+) is near failing\\." },
                    active = { "^(?<who>\\w+) is already protected by Stone Skin" } } },
        { id = "iron_will", label = "Iron Will", kind = "buff", duration = 600, warn = 20,
          chant = "Iron in the blood and iron in the bone, I stand",
          self = { on = { "^You protect yourself\\." }, off = { "^The protection of Iron Will wears off\\." } },
          party = { on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
                    warn = { "^Iron Will on (?<who>\\w+) is near failing\\." },
                    active = { "^(?<who>\\w+) is already protected by Iron Will" } } },
        { id = "rot", label = "Rot", kind = "debuff",
          self = { on = { "^Your flesh begins to rot\\." }, off = { "^Your flesh stops rotting\\." } },
          party = { on = { "^(?<who>\\w+)'s flesh begins to rot\\." } } },
    }

    function H.build(generated, overrides)
        return L.defs.build(generated or H.DEFS, overrides or {}, H.compile)
    end

    return H
end
