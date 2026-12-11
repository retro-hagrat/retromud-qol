-- protections/defs_generated: written by tools/spells/export_defs.py. Do not edit by hand;
-- fix a protection in defs_overrides.lua instead (protections spec, requirement 6).
rmqol = rmqol or {}
rmqol.protDefs = rmqol.protDefs or {}
rmqol.protDefs.generated = {
    {
        id = "acid_walk",
        label = "Acid walk",
        kind = "buff",
        self = {
            off = { "^Your ability to walk on water fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s feet are covered in acid!" },
        },
    },
    {
        id = "activate_body_armor",
        label = "Body Armor",
        kind = "buff",
        duration = 900,
        warn = 20,
        self = {
            on = { "^You activate a body armor tattoo by touching it\\.", "^You protect yourself\\." },
            off = { "^The protection of Body Armor wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) touches a body armor tattoo\\." },
            warn = { "^Body Armor on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Body Armor" },
        },
    },
    {
        id = "activate_brain_chain",
        label = "Brain Chain",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^You activate a chain encircling a brain tattoo by touching it\\.", "^You protect yourself\\." },
            off = { "^The protection of Brain Chain wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) touches a chain encircling a brain tattoo\\." },
            warn = { "^Brain Chain on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Brain Chain" },
        },
    },
    {
        id = "activate_cloud_chain",
        label = "Activate cloud chain",
        kind = "buff",
        hidden = "all",
        self = {
            off = { "^Your ability to see invisible objects fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes flash red\\." },
            active = { "^(?<who>\\w+) can already see invisible\\." },
        },
    },
    {
        id = "activate_flaming_skull",
        label = "Flaming Skull",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^You activate a skull engulfed in flames tattoo by touching it\\.", "^You protect yourself\\." },
            off = { "^The protection of Flaming Skull wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) touches a skull engulfed in flames tattoo\\." },
            warn = { "^Flaming Skull on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Flaming Skull" },
        },
    },
    {
        id = "activate_flying_heart",
        label = "Activate flying heart",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^Large wings sprout from your back\\." },
            warn = { "^Your wings begin to weaken\\." },
            off = { "^Your wings fade away\\." },
        },
        party = {
            on = { "^Large wings sprout from (?<who>\\w+)'s back\\." },
        },
    },
    {
        id = "activate_heart_chain",
        label = "Heart Chain",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^You activate a heart encircled by chains tattoo by touching", "^You protect yourself\\." },
            off = { "^The protection of Heart Chain wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) touches a heart encircled by chains tattoo\\." },
            warn = { "^Heart Chain on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Heart Chain" },
        },
    },
    {
        id = "activate_mystic_eye",
        label = "Activate mystic eye",
        kind = "buff",
        hidden = "all",
        self = {
            off = { "^The auras surrounding items fade from view\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes glow green\\." },
            active = { "^(?<who>\\w+) can already see magic\\." },
        },
    },
    {
        id = "activate_thorns",
        label = "Ball of Thorns",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^You activate a ball of thorns tattoo by touching it\\.", "^You protect yourself\\." },
            off = { "^The protection of Ball of Thorns wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) touches a ball of thorns tattoo\\." },
            warn = { "^Ball of Thorns on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Ball of Thorns" },
        },
    },
    {
        id = "airsteel",
        label = "Airsteel",
        kind = "buff",
        duration = 300,
        warn = 20,
        chant = "Bai Lian Cheng Gang",
        self = {
            on = { "^The air around you shimmers and solidifies", "^You protect yourself\\." },
            off = { "^The protection of Airsteel wears off\\." },
        },
        party = {
            on = { "^You turn the air around (?<who>\\w+) into the consistency of steel", "^\\w+ turns the air around (?<who>\\w+) into the consistency of steel" },
            warn = { "^Airsteel on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Airsteel" },
        },
    },
    {
        id = "angel_wings",
        label = "Angel wings",
        kind = "buff",
        warn = 100,
        chant = "O Sikkar, donne a ton serviteur la capacite de voler!",
        self = {
            on = { "^Large angelic wings sprout from your back!" },
            warn = { "^Your wings begin to weaken\\." },
            off = { "^Your angel wings fade, then disappear\\." },
        },
        party = {
            on = { "^Angel wings grow on (?<who>\\w+)'s back\\." },
        },
    },
    {
        id = "antidrain",
        label = "Antidrain",
        kind = "buff",
        chant = "Ba Qi Bu Keyi Na Zou",
        self = {
            on = { "^A ghostly aura surrounds you, strengthening your life force!" },
            off = { "^The aura strengthening your life force fades away\\." },
        },
        party = {
            on = { "^A ghostly aura surrounds (?<who>\\w+), strengthening (?:his|her|its|their) life force\\." },
            active = { "^(?<who>\\w+) is already protected by this spell\\." },
        },
    },
    {
        id = "antifreeze",
        label = "Antifreeze",
        kind = "buff",
        duration = 180,
        warn = 20,
        chant = "Antifreeze!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of antifreeze wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Antifreeze on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by antifreeze" },
        },
    },
    {
        id = "armor_of_light",
        label = "Armor of light",
        kind = "buff",
        chant = "Protegez votre bande, Sikkar!",
        self = {
            on = { "^A shining golden nimbus descends upon your party\\." },
            off = { "^Your Armor of Light dissipates\\." },
        },
        party = {
            on = { "^The Armor of Light protects (?<who>\\w+)\\.", "^The Armor of Light protects (?<who>\\w+) and ", "^The Armor of Light protects (?<who>\\w+), ", "^The Armor of Light protects (.+?) and (?<who>\\w+)\\." },
        },
    },
    {
        id = "asbestos",
        label = "Asbestos",
        kind = "buff",
        duration = 180,
        warn = 20,
        chant = "Asbestos!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of asbestos wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Asbestos on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by asbestos" },
        },
    },
    {
        id = "astral_body",
        label = "Astral body",
        kind = "buff",
        duration = 800,
        warn = 20,
        self = {
            on = { "^Your skin transforms into an astral body of light!", "^You protect yourself\\." },
            off = { "^The protection of astral body wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into an astral body of light!", "^\\w+ turns (?<who>\\w+)'s skin into an astral body of light!" },
            warn = { "^Astral body on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by astral body" },
        },
    },
    {
        id = "battle-rage",
        label = "Battle-rage",
        kind = "buff",
        chant = "Vakna ekki til vin ne spjallath vith konur ythar, en fremur ath leik Goendul er strith!",
        self = {
            on = { "^ ?You feel Armagg\\-Odhin's strength burn in your veins!" },
            off = { "^You feel your strength of will fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) seems to surge with power!" },
        },
    },
    {
        id = "bearskin",
        label = "Bear Skin",
        kind = "buff",
        duration = 850,
        warn = 20,
        chant = "Scaramordun Dralis",
        self = {
            on = { "^Your skin hardens and becomes bristly", "^You protect yourself\\." },
            off = { "^The protection of Bear Skin wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into that of a bear", "^\\w+ turns (?<who>\\w+)'s skin into that of a bear" },
            warn = { "^Bear Skin on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Bear Skin" },
        },
    },
    {
        id = "black_mamba_lf",
        label = "Black mamba",
        kind = "buff",
        chant = "Spirits! I would become the black lightning!",
        self = {
            on = { "^You feel a surge of energy coursing through your body as the spirit" },
            off = { "^You feel the spirit of the black mamba fade away\\." },
        },
    },
    {
        id = "blurred_image",
        label = "Blurred Image",
        kind = "buff",
        duration = 600,
        warn = 20,
        chant = "Mo Mo Hu Hu",
        self = {
            on = { "^The air around you shimmers into wavy patterns\\.", "^You protect yourself\\." },
            off = { "^The protection of Blurred Image wears off\\." },
        },
        party = {
            on = { "^You start up air currents that blur (?<who>\\w+)'s image\\.", "^\\w+ waves in the air, and (?<who>\\w+)'s image becomes blurred\\." },
            warn = { "^Blurred Image on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Blurred Image" },
        },
    },
    {
        id = "body_aura",
        label = "Body aura",
        kind = "buff",
        duration = 900,
        warn = 20,
        self = {
            on = { "^Your aura becomes hardened!", "^You protect yourself\\." },
            off = { "^The protection of body aura wears off\\." },
        },
        party = {
            on = { "^You strengthen (?<who>\\w+)'s aura!", "^\\w+ hardens (?<who>\\w+)'s aura!" },
            warn = { "^Body aura on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by body aura" },
        },
    },
    {
        id = "body_hardening",
        label = "Body hardening",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of body hardening wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Body hardening on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by body hardening" },
        },
    },
    {
        id = "bone_armor",
        label = "Bone armor",
        kind = "buff",
        chant = "pridrzavati se za moj volja",
        self = {
            on = { "^You command the bones to rise from (.+?) and wrap themselves around you as protection\\.", "^\\w+ commands the bones to rise from (.+?) and wrap themselves around you as protection\\." },
            off = { "^Your bone armor falls off\\." },
        },
        party = {
            on = { "^You command the bones to rise from (.+?) and wrap themselves around (?<who>[A-Z]\\w+) as protection\\.", "^\\w+ commands the bones to rise from (.+?) and wrap themselves around (?<who>[A-Z]\\w+) as protection\\.", "^(?<who>\\w+) commands the bones to rise from (.+?) and wrap themselves around (?:him|her|it)self as protection\\." },
            active = { "^(?<who>\\w+) is already encased in bone armor\\." },
        },
    },
    {
        id = "brew_milk_drink",
        label = "Brew milk drink",
        kind = "buff",
        chant = "Begone foul spirits, unbidden here.\nI send you back. I do not fear,\nfor I have won. I am set free.\nYou have no further power o'er me!",
        self = {
            on = { "^You feel hardy\\." },
            off = { "^You feel the effects of the milk drink fade!" },
        },
        party = {
            on = { "^(?<who>\\w+) is now immune to poison\\." },
        },
    },
    {
        id = "buckle_of_isis",
        label = "Buckle of isis",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of buckle of isis wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Buckle of isis on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by buckle of isis" },
        },
    },
    {
        id = "burning_heart",
        label = "Burning heart",
        kind = "buff",
        warn = 58,
        chant = "Es werde Licht!",
        self = {
            on = { "^A burning heart bursts into existence and begins following you\\." },
            warn = { "^Your heart flashes dangerously\\." },
            off = { "^Your heart fades away with a slight pop\\.", "^You dissipate your heart\\." },
        },
        party = {
            on = { "^A burning heart bursts into existence and begins following (?<who>\\w+)\\." },
            off = { "^(?<who>\\w+)'s heart fades away with a slight pop\\.", "^(?<who>\\w+)'s heart dissipates\\." },
        },
    },
    {
        id = "cardinal_virtues",
        label = "Cardinal virtues",
        kind = "buff",
        chant = "Rappelez-vous: la prudence, la justice, la temperance et le courage!",
        self = {
            on = { "^Focusing your mind on your ideals, you feel your spirit being elevated to higher things!" },
            off = { "^You feel your mind return to worldly matters\\." },
        },
        party = {
            on = { "^(?<who>\\w+) begins to act more virtuous!" },
        },
    },
    {
        id = "carnal_consecration",
        label = "Carnal consecration",
        kind = "buff",
        chant = "Gib mir Kraft, schwarzes Herz!",
        self = {
            on = { "^You are blessed with the infernal magic of (.+?)!" },
            off = { "^Your demonic blessing fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is blessed by (.+?)!" },
        },
    },
    {
        id = "causal_body",
        label = "Causal body",
        kind = "buff",
        duration = 600,
        warn = 20,
        self = {
            on = { "^Your skin transforms into a causal body of light!", "^You protect yourself\\." },
            off = { "^The protection of causal body wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into a causal body of light!", "^\\w+ turns (?<who>\\w+)'s skin into a causal body of light!" },
            warn = { "^Causal body on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by causal body" },
        },
    },
    {
        id = "chaos_shield",
        label = "Chaos Shield",
        kind = "buff",
        duration = 400,
        warn = 20,
        chant = "Behold the Twelfth Tower, screaming in the west",
        self = {
            on = { "^You are surrounded by a chaotic shield", "^You protect yourself\\." },
            off = { "^The protection of Chaos Shield wears off\\." },
        },
        party = {
            on = { "^You form a chaotic shield around (?<who>\\w+)", "^\\w+ forms a chaotic shield around (?<who>\\w+)" },
            warn = { "^Chaos Shield on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Chaos Shield" },
        },
    },
    {
        id = "chaos_veil",
        label = "Chaos Veil",
        kind = "buff",
        duration = 700,
        warn = 20,
        chant = "Enter the Sixth Tower, behind the endless stair",
        self = {
            on = { "^You waver behind a chaotic veil", "^You protect yourself\\." },
            off = { "^The protection of Chaos Veil wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) wavers behind a chaotic veil" },
            warn = { "^Chaos Veil on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Chaos Veil" },
        },
    },
    {
        id = "chi_barrier",
        label = "Chi barrier",
        kind = "buff",
        duration = 400,
        warn = 20,
        chant = "Rewaath Schwaaz",
        self = {
            on = { "^You are surrounded by protective chi!", "^You protect yourself\\." },
            off = { "^The protection of chi barrier wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) glows with the strength of protective chi!" },
            warn = { "^Chi barrier on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by chi barrier" },
        },
    },
    {
        id = "chi_flight",
        label = "Chi flight",
        kind = "buff",
        chant = "Bukujutsu!",
        self = {
            on = { "^You start floating slightly above the ground\\." },
            warn = { "^You feel less certain in your ability to fly\\." },
            off = { "^You lose some ability to fly\\.", "^You lose your ability to fly\\." },
        },
        party = {
            on = { "^(?<who>\\w+) start floating slightly above the ground\\." },
        },
    },
    {
        id = "cloud_walking",
        label = "Cloud walking",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^You start floating slightly above the ground\\." },
            warn = { "^You feel less certain in your ability to fly\\." },
            off = { "^You lose some ability to fly\\.", "^You lose your ability to fly\\." },
        },
        party = {
            on = { "^(?<who>\\w+) start floating slightly above the ground\\." },
        },
    },
    {
        id = "corral",
        label = "Corral",
        kind = "buff",
        chant = "Gather the wagons together, we stand here or we die here!",
        self = {
            on = { "^You gather your party into a defensive position\\." },
            off = { "^The corral is no longer effective against attackers\\." },
            active = { "^You are already in the corral!" },
        },
    },
    {
        id = "crystal_armor",
        label = "Crystal armor",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Hard as rock, strong as the storm, I encase your being in crystal form!\n",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of crystal armor wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Crystal armor on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by crystal armor" },
        },
    },
    {
        id = "cyllyls_embrace",
        label = "Cyllyls embrace",
        kind = "buff",
        self = {
            on = { "^Focusing your inner energies, you reach your spirit out into the void\\." },
            off = { "^Your body detaches from the shadows\\." },
        },
        party = {
            on = { "^(?<who>\\w+)seems to concentrate for a moment, and (?:his|her|its|their) eyes glow!" },
        },
    },
    {
        id = "cyllyls_freedom",
        label = "Cyllyls freedom",
        kind = "buff",
        warn = 20,
        chant = "Hurriya!",
        self = {
            on = { "^You feel your spirit being elevated to a higher plane\\." },
            warn = { "^Cyllyls freedom is near failing\\." },
            off = { "^Your sense of freedom diminishes\\." },
        },
        party = {
            on = { "^(?<who>\\w+) seems to exist on a plane apart\\." },
            active = { "^(?<who>\\w+) already has the benefits of cyllyls freedom\\." },
        },
    },
    {
        id = "cyllyls_gaze",
        label = "Cyllyls gaze",
        kind = "buff",
        chant = "Kasf!",
        self = {
            on = { "^You feel as though you are looking through another's eyes\\." },
            off = { "^You feel your gaze return to normal\\." },
            active = { "^You are already seeing through the eyes of Cyllyl\\." },
        },
        party = {
            on = { "^A strange, transparent darkness forms like scales over the eyes of (?<who>\\w+)\\." },
        },
    },
    {
        id = "dark_vision",
        label = "Dark vision",
        kind = "buff",
        self = {
            off = { "^The dark vision leaves you\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is infused with dark vision!" },
        },
    },
    {
        id = "death_armor",
        label = "Death armor",
        kind = "buff",
        chant = "Armatus mors!",
        self = {
            on = { "^You are surrounded by a field of negative energy\\." },
            off = { "^Death armor no longer protects you\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is surrounded by a field of negative energy\\." },
        },
    },
    {
        id = "deliverance",
        label = "Deliverance",
        kind = "buff",
        duration = 360,
        chant = "O Sikkar, delivre moi de mes chaines!",
        self = {
            on = { "^You are briefly surrounded with a flickering pink glow\\." },
            off = { "^The pink glow surrounding you fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is briefly surrounded with a flickering pink glow\\." },
        },
    },
    {
        id = "disintegration_resistance",
        label = "Disintegration resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Mahjik neiyad koocheekme",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of disintegration resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Disintegration resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by disintegration resistance" },
        },
    },
    {
        id = "displacement",
        label = "Displacement",
        kind = "buff",
        duration = 500,
        warn = 20,
        chant = "Chaumas nex Ghoran",
        self = {
            on = { "^You see yourself 2 metres to the left\\.", "^You protect yourself\\." },
            off = { "^The protection of Displacement wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shifts 2 metres to the left\\." },
            warn = { "^Displacement on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Displacement" },
        },
    },
    {
        id = "divine_body",
        label = "Divine body",
        kind = "buff",
        duration = 400,
        warn = 20,
        self = {
            on = { "^You transform into a divine body of light!", "^You protect yourself\\." },
            off = { "^The protection of divine body wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s into a divine body of light!", "^\\w+ turns (?<who>\\w+)'s into a divine body of light!" },
            warn = { "^Divine body on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by divine body" },
        },
    },
    {
        id = "drain_resistance",
        label = "Drain resistance",
        kind = "buff",
        chant = "Drainus resistus!",
        self = {
            on = { "^You are sheathed in a shroud of negative energy!" },
            off = { "^The negative energy protecting you fades away\\." },
        },
        party = {
            on = { "^A black cloak of energy surrounds (?<who>\\w+)!" },
            active = { "^(?<who>\\w+) is already protected from being drained!" },
        },
    },
    {
        id = "eagle_wings",
        label = "Eagle wings",
        kind = "buff",
        chant = "Fly... on your way... like an eagle! Fly as high... touch the sun!",
        self = {
            on = { "^Large wings sprout from your back\\." },
            warn = { "^Your wings begin to weaken\\." },
            off = { "^Your wings fade away\\." },
        },
        party = {
            on = { "^Large wings sprout from (?<who>\\w+)'s back\\." },
        },
    },
    {
        id = "earplugs",
        label = "Earplugs",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "What? What? What?!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of earplugs wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Earplugs on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by earplugs" },
        },
    },
    {
        id = "emotion_song",
        label = "Emotion song",
        kind = "buff",
        self = {
            on = { "^You feel like nothing can stop you from your Destiny!" },
            off = { "^The song's emotion ebbs out of your mind\\." },
        },
        party = {
            on = { "^You rouse (?<who>\\w+)'s fervor!" },
            active = { "^(?<who>\\w+) is already protected by an emotion song\\." },
        },
    },
    {
        id = "enter_phylactery",
        label = "Enter phylactery",
        kind = "buff",
        chant = "gospodar nad umiranje",
        self = {
            on = { "^You send your life force into (.+?) and protect yourself from death\\." },
            off = { "^Your life force returns from your phylactery leaving you more vulnerable\\." },
            active = { "^You are already protected from death\\." },
        },
        party = {
            on = { "^(?<who>\\w+) sends (?:his|her|its) life force into " },
            off = { "^(?<who>\\w+)'s? life force returns from (?:his|her|its) phylactery\\." },
        },
    },
    {
        id = "etheric_body",
        label = "Etheric body",
        kind = "buff",
        duration = 900,
        warn = 20,
        self = {
            on = { "^Your skin transforms into an etheric body of light!", "^You protect yourself\\." },
            off = { "^The protection of etheric body wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into an etheric body of light!", "^\\w+ turns (?<who>\\w+)'s skin into an etheric body of light!" },
            warn = { "^Etheric body on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by etheric body" },
        },
    },
    {
        id = "exaggerated_movement",
        label = "Exaggerated movement",
        kind = "buff",
        warn = 20,
        self = {
            on = { "^You feel like your movements can't be stopped\\." },
            off = { "^Your movements return to normal\\." },
        },
        party = {
            on = { "^(?<who>\\w+) starts moving in an exaggerated fashion\\." },
            warn = { "^Exaggerated movement on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) already has the benefits of exaggerated movement\\." },
        },
    },
    {
        id = "faerie_fire",
        label = "Faerie fire",
        kind = "buff",
        warn = 58,
        self = {
            on = { "^A faerie fire bursts into existence and begins following you\\." },
            warn = { "^Your faerie fire flashes dangerously\\." },
            off = { "^Your faerie fire fades away with a slight pop\\.", "^You dissipate your faerie fire\\." },
        },
        party = {
            on = { "^A faerie fire bursts into existence and begins following (?<who>\\w+)\\." },
            off = { "^(?<who>\\w+)'s faerie fire fades away with a slight pop\\.", "^(?<who>\\w+)'s faerie fire dissipates\\." },
        },
    },
    {
        id = "feast_of_souls",
        label = "Feast of souls",
        kind = "buff",
        chant = "Moegen die Geister sich are Schmerz des Fleisches laben!",
        self = {
            on = { "^Your willpower is strengthed by captive souls\\." },
            off = { "^Your soul feels its burden lifted as the captive souls leave your body\\." },
        },
        party = {
            active = { "^(?<who>\\w+) is already under the effects of this spell\\." },
        },
    },
    {
        id = "featherwalk",
        label = "Featherwalk",
        kind = "buff",
        chant = "Be one with the birds.",
        self = {
            off = { "^Your ability to walk on water fades away\\." },
            active = { "^You already enjoy the effects of this spell\\." },
        },
        party = {
            on = { "^(?<who>\\w+) bounces slightly\\." },
        },
    },
    {
        id = "fever",
        label = "Fever",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Burning up from the inside",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of fever wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Fever on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by fever" },
        },
    },
    {
        id = "fey_shield",
        label = "Fey shield",
        kind = "buff",
        duration = 300,
        warn = 20,
        chant = "Faeries bright and far afield, bless this one with faerie shields!",
        self = {
            on = { "^The air around you sparkles and shimmers", "^You protect yourself\\." },
            off = { "^The protection of fey shield wears off\\." },
        },
        party = {
            on = { "^The air around (?<who>\\w+) shimmers with faerie dust", "^\\w+ tosses faerie dust on (?<who>\\w+)" },
            warn = { "^Fey shield on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by fey shield" },
        },
    },
    {
        id = "fire_earth",
        label = "Fire earth",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of fire earth wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Fire earth on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by fire earth" },
        },
    },
    {
        id = "fire_resistance",
        label = "Fire resistance",
        kind = "buff",
        duration = 180,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of fire resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Fire resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by fire resistance" },
        },
    },
    {
        id = "fish_gills",
        label = "Fish gills",
        kind = "buff",
        chant = "Glub glub",
        self = {
            on = { "^Some gills grow from your skin\\." },
            warn = { "^The fish gills appear to start trembling slightly\\." },
            off = { "^Your gills fade into your skin\\." },
        },
        party = {
            on = { "^Some gills grow from (?<who>\\w+)'s skin\\." },
        },
    },
    {
        id = "flame_shroud",
        label = "Flame shroud",
        kind = "buff",
        self = {
            on = { "^You burst into flame!" },
            off = { "^Your Flame Shroud goes out\\." },
        },
        party = {
            on = { "^(?<who>\\w+) bursts into flame!" },
        },
    },
    {
        id = "flight",
        label = "Flight",
        kind = "buff",
        chant = "I feel so light on my feet, I keep a happy beat, walking on air ain't hard, when you live your life as a Bard!",
        self = {
            on = { "^You start floating slightly above the ground\\." },
            warn = { "^You feel less certain in your ability to fly\\." },
            off = { "^You lose your ability to fly\\.", "^You lose some flight ability\\." },
        },
        party = {
            on = { "^(?<who>\\w+) starts floating slightly above the ground\\." },
        },
    },
    {
        id = "focus_crown_chakra",
        label = "Focus crown chakra",
        kind = "buff",
        self = {
            on = { "^You expand your mind\\." },
            off = { "^Your mind returns to its usual state\\." },
            active = { "^A pressure in your head dissuades you from trying that\\." },
        },
        party = {
            on = { "^(?<who>\\w+) looks off into infinity for a second\\." },
        },
    },
    {
        id = "focus_root_chakra",
        label = "Focus root chakra",
        kind = "buff",
        chant = "Lummm...lummm...lummmm",
        self = {
            on = { "^\\w+ reinforces your mind\\." },
            off = { "^You feel your strength of will fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) takes a deep breath and seems more powerful somehow\\." },
            active = { "^(?<who>\\w+) is already under the effects of this spell\\." },
        },
    },
    {
        id = "force_shield",
        label = "Force Shield",
        kind = "buff",
        duration = 300,
        warn = 20,
        self = {
            on = { "^You shimmer with a luminous pink halo\\.", "^You protect yourself\\." },
            off = { "^The protection of Force Shield wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shimmers with a luminous pink halo\\." },
            warn = { "^Force Shield on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Force Shield" },
        },
    },
    {
        id = "foreshadow",
        label = "Foreshadow",
        kind = "buff",
        self = {
            on = { "^You become attuned to Fate's interweaving strands, searching for when danger approaches\\." },
            off = { "^Your attunement to Fate's interweaving strands fades\\." },
        },
        party = {
            active = { "^(?<who>\\w+) already has a foreshadow\\." },
        },
    },
    {
        id = "free_action",
        label = "Free action",
        kind = "buff",
        warn = 20,
        chant = "Mahn meetoonam hameh cheez bokonahm",
        self = {
            on = { "^You are briefly surrounded with a flickering pink glow\\." },
            off = { "^The pink glow surrounding you fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is briefly surrounded with a flickering pink glow\\." },
            warn = { "^Free action on (?<who>\\w+) is near failing\\." },
        },
    },
    {
        id = "frozen_river",
        label = "Frozen river",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^A ghostly aura surrounds you, strengthening your life force!" },
            off = { "^The aura strengthening your life force fades away\\." },
        },
        party = {
            on = { "^A ghostly aura surrounds (?<who>\\w+), strengthening (?:his|her|its) life force\\." },
            active = { "^(?<who>\\w+) is already protected by this spell\\." },
        },
    },
    {
        id = "gaias_blessing",
        label = "Gaias blessing",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Gaia kisses you",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of gaias blessing wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Gaias blessing on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by gaias blessing" },
        },
    },
    {
        id = "gilding",
        label = "Gilding",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Gild your loins",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of gilding wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Gilding on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by gilding" },
        },
    },
    {
        id = "greater_protect_undead",
        label = "Greater protect undead",
        kind = "buff",
        duration = 400,
        warn = 20,
        chant = "Armatus magnus noctis\n",
        self = {
            on = { "^You transform into an ebony void of darkness!", "^You protect yourself\\." },
            off = { "^The protection of greater protect undead wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+) into an ebony void of darkness!", "^\\w+ turns (?<who>\\w+) into an ebony void of darkness!" },
            warn = { "^Greater protect undead on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by greater protect undead" },
        },
    },
    {
        id = "guardian_demon",
        label = "Guardian demon",
        kind = "buff",
        chant = "Einen Diener zum Schutz!",
        self = {
            on = { "^You feel the protective presence of a demon guarding you!" },
            off = { "^You no longer feel the presence of the guardian demon protecting you\\." },
        },
    },
    {
        id = "halo",
        label = "Halo",
        kind = "buff",
        warn = 58,
        chant = "O Sikkar, eclaire mon chemin de ta lumiere divine!",
        self = {
            on = { "^A halo bursts into existence and begins hovering over you\\." },
            warn = { "^Your halo flashes dangerously\\." },
            off = { "^Your halo fades away to a chorus of heavenly voices\\.", "^You dissipate your halo\\." },
        },
        party = {
            on = { "^A halo bursts into existence and begins hovering over (?<who>\\w+)\\." },
            off = { "^(?<who>\\w+)'s halo fades away to a chorus of heavenly voices\\." },
        },
    },
    {
        id = "harm_resistance",
        label = "Harm resistance",
        kind = "buff",
        duration = 180,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of harm resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Harm resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by harm resistance" },
        },
    },
    {
        id = "heavy_weight",
        label = "Heavy weight",
        kind = "buff",
        warn = 20,
        chant = "Houesa bout you staaaaay... heeer!",
        self = {
            on = { "^You become covered in lead\\." },
            off = { "^The lead coating falls off of you\\." },
        },
        party = {
            on = { "^(?<who>\\w+) appears to become covered in lead\\." },
            warn = { "^Heavy weight on (?<who>\\w+) is near failing\\." },
        },
    },
    {
        id = "heraldic_aura",
        label = "Heraldic aura",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Sikkar protect me!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of heraldic aura wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Heraldic aura on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by heraldic aura" },
        },
    },
    {
        id = "heroism",
        label = "Heroism",
        kind = "buff",
        self = {
            on = { "^You shudder as a feeling of heroism sweeps through you\\." },
            off = { "^Your feeling of heroism fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shudders and solidifies\\." },
            active = { "^(?<who>\\w+) is already a Hero\\." },
        },
    },
    {
        id = "hojoe",
        label = "Hojoe",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^You are briefly surrounded with a flickering pink glow\\." },
            off = { "^The pink glow surrounding you fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is briefly surrounded with a flickering pink glow\\." },
            active = { "^(?<who>\\w+) already has the benefits of hojoe\\." },
        },
    },
    {
        id = "horae_canonicae_lf",
        label = "Horae canonicae",
        kind = "buff",
        chant = "Sikkar, gardien des heures saintes,\nDont les sabliers mesurent toute oeuvre pieuse,\nInscris dans ton registre ces ames fideles,\nQue nulle ombre ne retarde leurs devoirs sacres!",
        self = {
            on = { "^Your name is inscribed in Sikkar's sacred ledger\\." },
            off = { "^Your entry in Sikkar's ledger fades\\." },
        },
    },
    {
        id = "iceblood",
        label = "Iceblood",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Chilled to the bone",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of iceblood wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Iceblood on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by iceblood" },
        },
    },
    {
        id = "impassibility",
        label = "Impassibility",
        kind = "buff",
        chant = "O Sikkar, prete moi ta force!",
        self = {
            on = { "^A holy aura surrounds you, sealing your physical form against change\\." },
            off = { "^Your physical being is now vulnerable once again\\." },
        },
        party = {
            on = { "^A holy aura surrounds (?<who>\\w+), sealing (?:his|her|its|their) physical form against change\\." },
        },
    },
    {
        id = "infravision",
        label = "Infravision",
        kind = "buff",
        chant = "Calor vide!",
        self = {
            on = { "^Everything suddenly takes on a deep green hue\\." },
            off = { "^Your eyesight dims causing the shadows around you to lengthen\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes flash green\\." },
            active = { "^(?<who>\\w+) can already see in the dark\\." },
        },
    },
    {
        id = "inspire",
        label = "Inspire",
        kind = "buff",
        chant = "Et Sikkar a indiqu�, ' laissez l� soit lumi�re! ' Et il y avait...",
        self = {
            on = { "^You feel inspired!" },
            off = { "^You feel less motivated\\." },
            active = { "^You are already bolstered\\." },
        },
        party = {
            on = { "^(?<who>\\w+) feels inspired!" },
        },
    },
    {
        id = "intellect_fortress",
        label = "Intellect fortress",
        kind = "buff",
        self = {
            on = { "^\\w+ places a shield upon your mind\\." },
            off = { "^You feel your strength of mind fade away\\." },
        },
        party = {
            on = { "^You rally your mental forces in an imaginary shield around (?<who>\\w+)'s mind\\." },
        },
    },
    {
        id = "invoke_patron_saint",
        label = "Invoke Patron Saint",
        kind = "buff",
        duration = 300,
        warn = 20,
        chant = "Protect me from harm, Saint Goldshield!",
        self = {
            on = { "^You feel a holy tingling surround you\\.", "^You protect yourself\\." },
            off = { "^The protection of Invoke Patron Saint wears off\\." },
        },
        party = {
            on = { "^You call the blessings of your patron saint upon (?<who>\\w+)!", "^\\w+ calls up the blessings of the patron saint of merchants upon (?<who>\\w+)!" },
            warn = { "^Invoke Patron Saint on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Invoke Patron Saint" },
        },
    },
    {
        id = "iron_will",
        label = "Iron will",
        kind = "buff",
        warn = 20,
        chant = "Voluntas ferrum!",
        self = {
            on = { "^\\w+ chants\\.  You feel like you can withstand anything!" },
            off = { "^You feel your strength of will fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shimmers brightly for a moment\\." },
            warn = { "^Iron will on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already under the effects of this spell\\." },
        },
    },
    {
        id = "ironskin",
        label = "Ironskin",
        kind = "buff",
        duration = 900,
        warn = 20,
        chant = "Bi Tie Geng Qiang",
        self = {
            on = { "^Your skin hardens like iron!", "^You protect yourself\\." },
            off = { "^The protection of Ironskin wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into iron!", "^\\w+ turns (?<who>\\w+)'s skin into iron!" },
            warn = { "^Ironskin on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Ironskin" },
        },
    },
    {
        id = "kalis_fangs",
        label = "Kalis fangs",
        kind = "buff",
        chant = "Kali, give me the blessing of your fangs!",
        self = {
            on = { "^Your canines lengthen!" },
            off = { "^Your fangs retract\\." },
            active = { "^You already have a pair of Kali's fangs\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s canines lengthen!" },
        },
    },
    {
        id = "kujikiri_kai",
        label = "Kujikiri kai",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^You suddenly feel very paranoid\\." },
            off = { "^Your sixth sense fades and dulls\\." },
        },
    },
    {
        id = "kujikiri_kyo",
        label = "Kujikiri kyo",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of kujikiri kyo wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Kujikiri kyo on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by kujikiri kyo" },
        },
    },
    {
        id = "lesser_protect_undead",
        label = "Lesser protect undead",
        kind = "buff",
        duration = 800,
        warn = 20,
        chant = "armatus minor noctis",
        self = {
            on = { "^Your skin transforms into a gray body of shadow!", "^You protect yourself\\." },
            off = { "^The protection of lesser protect undead wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into a gray body of shadow!", "^\\w+ turns (?<who>\\w+)'s skin into a gray body of shadow!" },
            warn = { "^Lesser protect undead on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by lesser protect undead" },
        },
    },
    {
        id = "levitation",
        label = "Levitation",
        kind = "buff",
        self = {
            on = { "^You focus your will upon the ground!" },
            off = { "^Your ability to walk on water fades away\\." },
            active = { "^You can already walk on water\\." },
        },
        party = {
            on = { "^(?<who>\\w+) begins to float above the ground!", "^(?<who>\\w+) bounces slightly\\." },
        },
    },
    {
        id = "leysigaldr",
        label = "Leysigaldr",
        kind = "buff",
        warn = 20,
        chant = "Borinn at boglimum, leysigaldr laet ek,\nTher fyr legg of kvethinn, ok stoekkr tha lass af limum,\nen af fotum fjoeturr",
        self = {
            on = { "^\\w+ conjures you, granting you power over all", "^You conjure yourself, claiming power over all" },
            off = { "^The leysigaldr loses its power\\." },
        },
        party = {
            on = { "^You conjure (?<who>\\w+), granting (?:him|her|it|them) power over all", "^\\w+ conjures (?<who>\\w+), granting (?:him|her|it|them) power over all", "^(?<who>\\w+) conjures (?:him|her|it|them)self, claiming power over all" },
            warn = { "^Leysigaldr on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) has already been freed from bonds!" },
        },
    },
    {
        id = "liege_of_gaia",
        label = "Liege of gaia",
        kind = "buff",
        chant = "Come to me, friendly trees.",
        self = {
            on = { "^\\w+ puts a protective spell on you\\." },
            off = { "^You feel your protection from holds fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shimmers slightly for a moment\\." },
        },
    },
    {
        id = "light",
        label = "Light",
        kind = "buff",
        warn = 58,
        chant = "Lumen!",
        self = {
            on = { "^An orb of light bursts into existence and begins following you\\." },
            warn = { "^Your orb flashes dangerously\\." },
            off = { "^Your orb fades away with a slight pop\\.", "^You dissipate your orb\\." },
        },
        party = {
            on = { "^An orb of light bursts into existence and begins following (?<who>\\w+)\\." },
            off = { "^(?<who>\\w+)'s orb fades away with a slight pop\\.", "^(?<who>\\w+)'s orb dissipates\\.", "^(?<who>\\w+) dissipates an orb\\." },
        },
    },
    {
        id = "liturgy",
        label = "Liturgy",
        kind = "buff",
        chant = "Il ne faut pas prendre les enfants du bon Sikkar pour des canards sauvages!",
        self = {
            on = { "^A holy aura surrounds you, strengthening your life force!" },
            off = { "^The aura strengthening your life force fades away\\." },
        },
        party = {
            on = { "^A holy aura surrounds (?<who>\\w+), strengthening (?:his|her|its|their) life force\\." },
            active = { "^(?<who>\\w+) is already protected by this spell\\." },
        },
    },
    {
        id = "major_acid_resistance",
        label = "Major acid resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Suanxuede!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major acid resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major acid resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major acid resistance" },
        },
    },
    {
        id = "major_asphyxiation_resistance",
        label = "Major asphyxiation resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Bu Xuyao Huxi",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major asphyxiation resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major asphyxiation resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major asphyxiation resistance" },
        },
    },
    {
        id = "major_cold_resistance",
        label = "Major cold resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Lengxuede",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major cold resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major cold resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major cold resistance" },
        },
    },
    {
        id = "major_disintegration_resistance",
        label = "Major disintegration resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Bu Neng Wajie",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major disintegration resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major disintegration resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major disintegration resistance" },
        },
    },
    {
        id = "major_electrical_resistance",
        label = "Major electrical resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Hen Weixiande, Hui Fadian!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major electrical resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major electrical resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major electrical resistance" },
        },
    },
    {
        id = "major_fire_resistance",
        label = "Major fire resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Huomiao",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major fire resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major fire resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major fire resistance" },
        },
    },
    {
        id = "major_harm_resistance",
        label = "Major harm resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Bao Zhege Linghun",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major harm resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major harm resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major harm resistance" },
        },
    },
    {
        id = "major_illusion_resistance",
        label = "Major illusion resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Bu Hui You Huanjue",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major illusion resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major illusion resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major illusion resistance" },
        },
    },
    {
        id = "major_physical_resistance",
        label = "Major physical resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Tian Xia Wu Di",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major physical resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major physical resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major physical resistance" },
        },
    },
    {
        id = "major_poison_resistance",
        label = "Major poison resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Bu Hui Zhongdu",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major poison resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major poison resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major poison resistance" },
        },
    },
    {
        id = "major_psionic_resistance",
        label = "Major psionic resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^Your mind twitches under an external force\\.", "^You protect yourself\\." },
            off = { "^The protection of major psionic resistance wears off\\." },
        },
        party = {
            on = { "^You surround (?<who>\\w+)'s mind with a mental shield\\.", "^\\w+ surrounds (?<who>\\w+)'s mind with a mental shield\\." },
            warn = { "^Major psionic resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major psionic resistance" },
        },
    },
    {
        id = "major_sanguine",
        label = "Major sanguine",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Sanguis majoris!",
        self = {
            on = { "^Your blood flows thick and hot through your veins\\.", "^You protect yourself\\." },
            off = { "^The protection of major sanguine wears off\\." },
        },
        party = {
            on = { "^You unbalance (?<who>\\w+)'s sanguine\\.", "^(?<who>\\w+) takes on the appearance of a hot flush\\." },
            warn = { "^Major sanguine on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major sanguine" },
        },
    },
    {
        id = "major_sonic_resistance",
        label = "Major sonic resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "sonicus resistus!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of major sonic resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Major sonic resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by major sonic resistance" },
        },
    },
    {
        id = "mask_of_air",
        label = "Mask of Air",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of Mask of Air wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Mask of Air on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Mask of Air" },
        },
    },
    {
        id = "mask_of_deafness",
        label = "Mask of Deafness",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of Mask of Deafness wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Mask of Deafness on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Mask of Deafness" },
        },
    },
    {
        id = "mask_of_emptiness",
        label = "Mask of Emptiness",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of Mask of Emptiness wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Mask of Emptiness on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Mask of Emptiness" },
        },
    },
    {
        id = "mask_of_light",
        label = "Mask of light",
        kind = "buff",
        self = {
            on = { "^Your Demon Mask's eyes close, and when they open, you can see in bright light\\." },
            off = { "^Your Demon Mask's eyes close, and when they reopen you can no longer see in the light\\." },
        },
        party = {
            on = { "^The eyes of (?<who>\\w+)'s Demon Mask close, and when they open, the eyes seem darker\\." },
        },
    },
    {
        id = "mask_of_night",
        label = "Mask of night",
        kind = "buff",
        self = {
            on = { "^Your Demon Mask's eyes close, and when they open, you can see in darkness\\." },
            off = { "^Your Demon Mask's eyes close, and when they reopen you can no longer see in the dark\\." },
        },
    },
    {
        id = "mask_of_regeneration",
        label = "Mask of regeneration",
        kind = "buff",
        self = {
            on = { "^You crackle with black energy as your Demon Mask begins to regenerate" },
            off = { "^Your Demon Mask shimmers as it stops regenerating your wounds\\." },
            active = { "^Your Demon Mask is already augmenting your regeneration\\." },
        },
        party = {
            on = { "^(?<who>\\w+) crackles with black energy as \\w+ Demon Mask begins" },
        },
    },
    {
        id = "mask_of_truth",
        label = "Mask of Truth",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of Mask of Truth wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Mask of Truth on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Mask of Truth" },
        },
    },
    {
        id = "mask_of_vision",
        label = "Mask of vision",
        kind = "buff",
        self = {
            on = { "^Your vision becomes tinted with blue!" },
            off = { "^Your ability to see invisible objects fades away\\." },
        },
        party = {
            on = { "^The eyes of (?<who>\\w+)'s Demon Mask glow blue!" },
        },
    },
    {
        id = "mass_shield",
        label = "Mass shield",
        kind = "buff",
        chant = "Spirits protect us all!",
        self = {
            on = { "^You protect your party\\.", "^\\w+ puts a mass shield up over the party\\." },
            off = { "^Your mass shield is destructed\\." },
        },
    },
    {
        id = "mental_body",
        label = "Mental body",
        kind = "buff",
        duration = 700,
        warn = 20,
        self = {
            on = { "^Your skin transforms into a mental body of light!", "^You protect yourself\\." },
            off = { "^The protection of mental body wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into a mental body of light!", "^\\w+ turns (?<who>\\w+)'s skin into a mental body of light!" },
            warn = { "^Mental body on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by mental body" },
        },
    },
    {
        id = "mental_wall",
        label = "Mental wall",
        kind = "buff",
        self = {
            on = { "^You rally your mental abilities in a fortress around your party\\.", "^\\w+ begins to glow and you feel your mind grow stronger\\." },
            off = { "^You feel your strength of mind fade away\\." },
        },
    },
    {
        id = "mind_guard",
        label = "Mind guard",
        kind = "buff",
        chant = "Spirits of the mind, protect!",
        self = {
            on = { "^\\w+ chants\\.  You feel like you can withstand anything!" },
            off = { "^You feel your strength of will fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shimmers brightly for a moment\\." },
            active = { "^(?<who>\\w+) is already under the effects of this spell\\." },
        },
    },
    {
        id = "mind_over_matter",
        label = "Mind over matter",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^You feel your senses dull\\.", "^You protect yourself\\." },
            off = { "^The protection of mind over matter wears off\\." },
        },
        party = {
            on = { "^You focus your mental energies towards (?<who>\\w+)'s nerve centers and dull them\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Mind over matter on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by mind over matter" },
        },
    },
    {
        id = "mind_strength",
        label = "Mind strength",
        kind = "buff",
        chant = "Ohhhoooommmm",
        self = {
            on = { "^You shut down parts of your mind\\." },
            off = { "^You feel your strength of will fade away\\." },
        },
    },
    {
        id = "minor_acid_resistance",
        label = "Minor acid resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Cu Bushi Name Suande",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor acid resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor acid resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor acid resistance" },
        },
    },
    {
        id = "minor_asphyxiation_resistance",
        label = "Minor asphyxiation resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Zanshi Tingzhi Huxi",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor asphyxiation resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor asphyxiation resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor asphyxiation resistance" },
        },
    },
    {
        id = "minor_chaotic_resistance",
        label = "Minor chaotic resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Iksith Mal Aether",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor chaotic resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor chaotic resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor chaotic resistance" },
        },
    },
    {
        id = "minor_choler",
        label = "Minor choler",
        kind = "buff",
        chant = "Choleria minoris!",
        self = {
            on = { "^Your heart rate and body temperature rise as your adrenaline shoots up!" },
            off = { "^You feel your adrenaline flow decreasing\\." },
        },
        party = {
            on = { "^(?<who>\\w+) begins to tremble with anger!" },
        },
    },
    {
        id = "minor_cold_resistance",
        label = "Minor cold resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Bingbang!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor cold resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor cold resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor cold resistance" },
        },
    },
    {
        id = "minor_disintegration_resistance",
        label = "Minor disintegration resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Wu Xie Ke Ji",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor disintegration resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor disintegration resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor disintegration resistance" },
        },
    },
    {
        id = "minor_electrical_resistance",
        label = "Minor electrical resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Jingdian",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor electrical resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor electrical resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor electrical resistance" },
        },
    },
    {
        id = "minor_fire_resistance",
        label = "Minor fire resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Huoqi!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor fire resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor fire resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor fire resistance" },
        },
    },
    {
        id = "minor_harm_resistance",
        label = "Minor harm resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Bu Hai Zhe Ren",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor harm resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor harm resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor harm resistance" },
        },
    },
    {
        id = "minor_illusion_resistance",
        label = "Minor illusion resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Yong Xiangxiang!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor illusion resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor illusion resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor illusion resistance" },
        },
    },
    {
        id = "minor_physical_resistance",
        label = "Minor physical resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "An Ran Wu Yang",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor physical resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor physical resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor physical resistance" },
        },
    },
    {
        id = "minor_poison_resistance",
        label = "Minor poison resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Meiyou Du De",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor poison resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor poison resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor poison resistance" },
        },
    },
    {
        id = "minor_protection_from_evil",
        label = "Minor protection from evil",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Ne crains pas les tenebres, je suis a tes cotes!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor protection from evil wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor protection from evil on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor protection from evil" },
        },
    },
    {
        id = "minor_protection_from_good",
        label = "Minor protection from good",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Heiliger Schaden schmerzt dich weniger!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor protection from good wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor protection from good on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor protection from good" },
        },
    },
    {
        id = "minor_psionic_resistance",
        label = "Minor psionic resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^Your mind feels stronger!", "^You protect yourself\\." },
            off = { "^The protection of minor psionic resistance wears off\\." },
        },
        party = {
            on = { "^You strengthen (?<who>\\w+)'s mind with a mental shield\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor psionic resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor psionic resistance" },
        },
    },
    {
        id = "minor_sonic_resistance",
        label = "Minor sonic resistance",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Foam",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of minor sonic resistance wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Minor sonic resistance on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by minor sonic resistance" },
        },
    },
    {
        id = "morale",
        label = "Morale",
        kind = "buff",
        chant = "Those who oppose me and my friends will die ignominiously!",
        self = {
            on = { "^You feel heartened!" },
            off = { "^You feel less motivated\\." },
            active = { "^You are already bolstered\\." },
        },
        party = {
            on = { "^(?<who>\\w+) feels heartened!" },
        },
    },
    {
        id = "moxibustion",
        label = "Moxibustion",
        kind = "buff",
        self = {
            on = { "^You breathe deeply and slam your fists together with a thunderous sound!" },
            off = { "^You feel the chi leave your veins!" },
        },
    },
    {
        id = "mystic_shield",
        label = "Mystic shield",
        kind = "buff",
        chant = "Mystic Shield, please appear!",
        self = {
            on = { "^You create a mystic shield\\." },
            off = { "^Your mystic shield vanishes\\." },
            active = { "^You already have a mystic shield\\." },
        },
        party = {
            on = { "^A glowing green shield appears before (?<who>\\w+)\\." },
        },
    },
    {
        id = "mystic_warrior",
        label = "Mystic warrior",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "May the spirits of your warrior ancestors protect you!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of mystic warrior wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Mystic warrior on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by mystic warrior" },
        },
    },
    {
        id = "necro-armor",
        label = "Necro-armor",
        kind = "buff",
        duration = 570,
        warn = 20,
        chant = "Loricatus neco!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of necro\\-armor wears off\\." },
        },
        party = {
            on = { "^\\w+ covers (?<who>\\w+) with a mass of bones, skeletal fragments and putrid remains\\." },
            warn = { "^Necro\\-armor on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by necro\\-armor" },
        },
    },
    {
        id = "oak_heart",
        label = "Oak heart",
        kind = "buff",
        chant = "I bestow upon you the heart of the oak!",
        self = {
            on = { "^You feel confident in nature's embrace\\." },
            off = { "^You feel less confident as oak heart fades\\." },
        },
        party = {
            on = { "^(?<who>\\w+) appears confident\\." },
        },
    },
    {
        id = "opened_eyes",
        label = "Opened eyes",
        kind = "buff",
        hidden = "all",
        self = {
            off = { "^Your ability to see invisible objects fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes flash red\\." },
        },
    },
    {
        id = "owl_sight",
        label = "Owl sight",
        kind = "buff",
        self = {
            off = { "^The owl's spirit leaves you\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is infused with an owl's spirit!" },
        },
    },
    {
        id = "pain_barrier",
        label = "Pain barrier",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^You feel full of determination!" },
            off = { "^You feel your determination ebb away\\." },
            active = { "^You are already unpained\\." },
        },
        party = {
            on = { "^(?<who>\\w+) seems filled with determination!" },
        },
    },
    {
        id = "phantom_wings",
        label = "Phantom wings",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^Large wings sprout from your back\\." },
            warn = { "^Your wings begin to weaken\\." },
            off = { "^Your wings fade away\\." },
        },
        party = {
            on = { "^Large wings sprout from (?<who>\\w+)'s back\\." },
        },
    },
    {
        id = "poison_immunity",
        label = "Poison immunity",
        kind = "buff",
        chant = "Venenom immunitas!",
        self = {
            on = { "^You feel hardy\\." },
            off = { "^You feel less resistant to poison\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is now immune to poison\\." },
        },
    },
    {
        id = "power_of_stone",
        label = "Power of stone",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of power of stone wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Power of stone on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by power of stone" },
        },
    },
    {
        id = "protect",
        label = "Protect",
        kind = "buff",
        warn = 60,
        chant = "To keep from harm\nI hereby place\nA sphere of protection\nupon this person!",
        self = {
            warn = { "^Your armor and weapon protection will end in about a minute\\." },
            off = { "^Your equipment is no longer protected from damage\\." },
        },
        party = {
            on = { "^(?<who>\\w+) glows purple for a moment\\." },
            active = { "^(?<who>\\w+) is already protected from damage\\." },
        },
    },
    {
        id = "protect_construct",
        label = "Protect construct",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "May the strength of the stones infuse you!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of protect construct wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Protect construct on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by protect construct" },
        },
    },
    {
        id = "protect_party",
        label = "Protect party",
        kind = "buff",
        warn = 60,
        chant = "Prevention is better than repair, Saint Goldshield be with us!",
        self = {
            warn = { "^Your armor and weapon protection will end in about a minute\\." },
            off = { "^Your equipment is no longer protected from damage\\." },
        },
        party = {
            on = { "^(?<whos>[A-Z][\\w, ]*?) glows? purple for a moment\\." },
        },
    },
    {
        id = "protect_undead",
        label = "Protect undead",
        kind = "buff",
        duration = 600,
        warn = 20,
        chant = "armatus noctis",
        self = {
            on = { "^Your skin transforms into a pulsing body of darkness!", "^You protect yourself\\." },
            off = { "^The protection of protect undead wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into a pulsing body of darkness!", "^\\w+ turns (?<who>\\w+)'s skin into a pulsing body of darkness!" },
            warn = { "^Protect undead on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by protect undead" },
        },
    },
    {
        id = "protection_from_evil",
        label = "Protection from evil",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "O Sikkar, protege moi du mal!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of protection from evil wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Protection from evil on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by protection from evil" },
        },
    },
    {
        id = "protection_from_good",
        label = "Protection from good",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Der Griff des Lichtes schadet dir nicht!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of protection from good wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Protection from good on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by protection from good" },
        },
    },
    {
        id = "protection_from_holds",
        label = "Protection from holds",
        kind = "buff",
        chant = "Spirits of earth and the mind heed my call!",
        self = {
            on = { "^\\w+ puts a protective spell on you\\." },
            off = { "^You feel your protection from holds fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shimmers slightly for a moment\\." },
        },
    },
    {
        id = "psychic_barrier",
        label = "Psychic barrier",
        kind = "buff",
        self = {
            on = { "^You place a psychic barrier over your party\\." },
            off = { "^Your psychic barrier is destructed\\." },
            active = { "^You are already protected by a psychic barrier!" },
        },
    },
    {
        id = "psychic_feedback",
        label = "Psychic feedback",
        kind = "buff",
        self = {
            on = { "^You feel a tingling in your brain\\." },
            off = { "^Psychic feedback no longer protects you\\." },
        },
        party = {
            on = { "^You set up a feedback field inside (?<who>\\w+)'s mind against psychic attacks\\." },
        },
    },
    {
        id = "psychic_momentum_lf",
        label = "Psychic momentum lf",
        kind = "buff",
        hidden = "self",
        self = {
            on = { "^Your very being vibrates with energy, protecting you from slowing\\." },
            off = { "^You feel the quickening vibrations fade\\." },
        },
        party = {
            on = { "^A humming vibration emanates from \\w+ and fills the air, bestowing energy and vibrance on (?<who>\\w+)\\.", "^A humming vibration emanates from \\w+ and fills the air, bestowing energy and vibrance on (?<who>\\w+) and ", "^A humming vibration emanates from \\w+ and fills the air, bestowing energy and vibrance on (?<who>\\w+), ", "^A humming vibration emanates from \\w+ and fills the air, bestowing energy and vibrance on (.+?) and (?<who>\\w+)\\." },
        },
    },
    {
        id = "quote_religious_doctrine",
        label = "Quote religious doctrine",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Et Sikkar a indiqué...",
        self = {
            on = { "^You feel more clear\\-minded as a result of the inspirational words\\.", "^You protect yourself\\." },
            off = { "^The protection of quote religious doctrine wears off\\." },
        },
        party = {
            on = { "^You quote religious doctrine to (?<who>\\w+)\\.", "^(?<who>\\w+) looks enlightened\\." },
            warn = { "^Quote religious doctrine on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by quote religious doctrine" },
        },
    },
    {
        id = "rampant_vigor",
        label = "Rampant vigor",
        kind = "buff",
        chant = "May the vitality of nature infuse your soul!",
        self = {
            on = { "^The vitality of the wilds SURGES through you!" },
            off = { "^You let loose a mighty roar as the last of the power RIPS through you!" },
            active = { "^You cannot muster any more of the raw power of nature, as you are still saturated with it!", "^Your body cannot absorb any more power from nature!" },
        },
        party = {
            on = { "^(?<who>\\w+) seems to swell with power!" },
        },
    },
    {
        id = "reality_check",
        label = "Reality check",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "Oon chiszy neest",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of reality check wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Reality check on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by reality check" },
        },
    },
    {
        id = "reduce_gravity",
        label = "Reduce gravity",
        kind = "buff",
        warn = 60,
        chant = "May your burden be light.",
        self = {
            on = { "^You feel as if you are carrying less weight\\.", "^The lessened weight of your gear continues unabated\\." },
            warn = { "^Your backpack is starting to feel heavier\\." },
            off = { "^Your load feels heavier\\." },
        },
    },
    {
        id = "remove_fear",
        label = "Remove fear",
        kind = "buff",
        self = {
            off = { "^The world seems more fearful again\\." },
        },
        party = {
            on = { "^A booming voice echoes 'Be not afraid, (?<who>\\w+)\\.  You have nothing to fear now\\." },
        },
    },
    {
        id = "repel",
        label = "Repel",
        kind = "buff",
        duration = 400,
        warn = 20,
        chant = "Repulsion field, keep away my enemies, be my shield!",
        self = {
            on = { "^You are surrounded by a repel field", "^You protect yourself\\." },
            off = { "^The protection of Repel wears off\\." },
        },
        party = {
            on = { "^You surround (?<who>\\w+) with a repel field", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Repel on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Repel" },
        },
    },
    {
        id = "resist_cold",
        label = "Resist cold",
        kind = "buff",
        duration = 180,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of resist cold wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Resist cold on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by resist cold" },
        },
    },
    {
        id = "resist_heat",
        label = "Resist heat",
        kind = "buff",
        duration = 180,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of resist heat wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Resist heat on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by resist heat" },
        },
    },
    {
        id = "resist_pain",
        label = "Resist pain",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^You feel full of determination!" },
            off = { "^You feel your determination ebb away\\." },
            active = { "^You are already unpained\\." },
        },
        party = {
            on = { "^(?<who>\\w+) seems filled with determination!" },
        },
    },
    {
        id = "riastarthae",
        label = "Riastarthae",
        kind = "buff",
        chant = "I call upon the Riastarthae, the warp-frenzy that drove Cu Chulainn!",
        self = {
            on = { "^\\w+ puts a protective spell on you\\." },
            off = { "^You don't feel unstoppable any more\\." },
        },
        party = {
            on = { "^(?<who>\\w+) transforms into a hideous and shapeless monster, like" },
        },
    },
    {
        id = "ritual_chanting_lf",
        label = "Ritual chanting lf",
        kind = "buff",
        hidden = "self",
        self = {
            on = { "^Your very being vibrates with energy, protecting you from slowing\\." },
            off = { "^You feel the quickening vibrations fade\\." },
        },
        party = {
            on = { "^The faint sound of ritual chanting fills the air, growing in volume and speed as it builds to a crescendo\\. Waves of energy wash over (?<who>\\w+)\\.", "^The faint sound of ritual chanting fills the air, growing in volume and speed as it builds to a crescendo\\. Waves of energy wash over (?<who>\\w+) and ", "^The faint sound of ritual chanting fills the air, growing in volume and speed as it builds to a crescendo\\. Waves of energy wash over (?<who>\\w+), ", "^The faint sound of ritual chanting fills the air, growing in volume and speed as it builds to a crescendo\\. Waves of energy wash over (.+?) and (?<who>\\w+)\\." },
        },
    },
    {
        id = "scarab",
        label = "Scarab",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^A ghostly aura surrounds you, strengthening your life force!" },
            off = { "^The aura strengthening your life force fades away\\." },
        },
        party = {
            on = { "^A ghostly aura surrounds (?<who>\\w+), strengthening (?:his|her|its|their) life force\\." },
            active = { "^(?<who>\\w+) is already protected by this spell\\." },
        },
    },
    {
        id = "sear_skin",
        label = "Sear skin",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of sear skin wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Sear skin on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by sear skin" },
        },
    },
    {
        id = "second_sight",
        label = "Second sight",
        kind = "buff",
        chant = "Sowilo es beygja barna;\nBerkano es beygja barna;\nbol gorir mann folvan.",
        self = {
            on = { "^Your eyes glow brightly\\." },
            off = { "^Your second sight slowly fades\\." },
            active = { "^You already have the Second Sight\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes glow brightly\\." },
        },
    },
    {
        id = "see_invisible",
        label = "See invisible",
        kind = "buff",
        chant = "Invisibilitas comperi!",
        self = {
            off = { "^Your ability to see invisible objects fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes flash red\\." },
        },
    },
    {
        id = "see_magic",
        label = "See magic",
        kind = "buff",
        chant = "Magical sight",
        self = {
            off = { "^The auras surrounding items fade from view\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes glow green\\." },
            active = { "^(?<who>\\w+) can already see magic\\." },
        },
    },
    {
        id = "sensitivity",
        label = "Sensitivity",
        kind = "buff",
        hidden = "all",
        self = {
            off = { "^The auras surrounding items fade from view\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes glow green\\." },
        },
    },
    {
        id = "shadow_armor",
        label = "Shadow Armor",
        kind = "buff",
        duration = 400,
        warn = 20,
        chant = "Yinbi Zai Yingzi Limian",
        self = {
            on = { "^You are surrounded by shadoxen essence", "^You protect yourself\\." },
            off = { "^The protection of Shadow Armor wears off\\." },
        },
        party = {
            on = { "^You surround (?<who>\\w+) with shadoxen essence", "^Tendrils of shadoxen essence leave \\w+'s fingers, and envelop (?<who>\\w+)" },
            warn = { "^Shadow Armor on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Shadow Armor" },
        },
    },
    {
        id = "shamanic_consciousness",
        label = "Shamanic consciousness",
        kind = "buff",
        self = {
            on = { "^Your eyes are dazzled by dancing spirits!" },
            off = { "^The visions before your eyes fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes are dazzled by dancing spirits!" },
        },
    },
    {
        id = "shield_of_protection",
        label = "Shield of Protection",
        kind = "buff",
        duration = 700,
        warn = 20,
        chant = "Baohude Dunpai",
        self = {
            on = { "^You shimmer with an orange halo", "^You protect yourself\\." },
            off = { "^The protection of Shield of Protection wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) shimmers with an orange halo" },
            warn = { "^Shield of Protection on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Shield of Protection" },
        },
    },
    {
        id = "sikkars_gaze",
        label = "Sikkars gaze",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "O Sikkar, montre moi la verite!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of sikkars gaze wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Sikkars gaze on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by sikkars gaze" },
        },
    },
    {
        id = "sikkars_will",
        label = "Sikkars will",
        kind = "buff",
        duration = 240,
        warn = 20,
        chant = "O Sikkar, donne moi la volonte!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of sikkars will wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Sikkars will on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by sikkars will" },
        },
    },
    {
        id = "sixth_sense",
        label = "Sixth sense",
        kind = "buff",
        hidden = "all",
        self = {
            on = { "^You suddenly feel very paranoid\\." },
            off = { "^Your sixth sense fades and dulls\\." },
        },
        party = {
            active = { "^(?<who>\\w+) already has a sixth sense\\." },
        },
    },
    {
        id = "skeletal_form",
        label = "Skeletal Form",
        kind = "buff",
        duration = 450,
        warn = 20,
        chant = "Formae skele!",
        self = {
            on = { "^\\w+ transforms you into a hideous skeleton\\.", "^You protect yourself\\." },
            off = { "^The protection of Skeletal Form wears off\\." },
        },
        party = {
            on = { "^You transform (?<who>\\w+) into a hideous skeleton\\.", "^\\w+ transforms (?<who>\\w+) into a hideous skeleton\\." },
            warn = { "^Skeletal Form on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Skeletal Form" },
        },
    },
    {
        id = "solidity",
        label = "Solidity",
        kind = "buff",
        chant = "Solidus!",
        self = {
            off = { "^Your physical being is now vulnerable once again\\." },
        },
        party = {
            on = { "^You seal (?<who>\\w+)'s physical form against change\\.", "^\\w+ seals (?<who>\\w+)'s physical form against change\\." },
        },
    },
    {
        id = "spell_parry",
        label = "Spell parry",
        kind = "buff",
        chant = "Ni Shishi Shanghai Wo, Zhi Hui Shanghai Ziji!",
        self = {
            on = { "^You surround youself in a swirling magical energy field!" },
            off = { "^The energy field disappears\\." },
            active = { "^You are already protected by spell parry!", "^You already have an active spell parry on you!" },
        },
        party = {
            on = { "^(?<who>\\w+) is surrounded by a swirling magical energy field!" },
        },
    },
    {
        id = "spirit_flight",
        label = "Spirit flight",
        kind = "buff",
        self = {
            on = { "^You step into the air upon spiritual energy that appears" },
            warn = { "^You feel less certain in your ability to fly\\." },
            off = { "^You lose your ability to fly\\.", "^You lose some flight ability\\." },
        },
        party = {
            on = { "^(?<who>\\w+) steps up into the air is if it were solid\\." },
        },
    },
    {
        id = "spirit_link",
        label = "Spirit link",
        kind = "buff",
        duration = 3600,
        chant = "p'tak",
        self = {
            off = { "^Your spirit is no longer linked" },
        },
        party = {
            on = { "^(?<who>\\w+) and \\w+ glow dimly!" },
        },
    },
    {
        id = "spirit_strength",
        label = "Spirit strength",
        kind = "buff",
        hidden = "party",
        self = {
            on = { "^A feeling of strength enters your body\\." },
            off = { "^You feel your extra power fade away\\." },
            active = { "^You are already physically enhanced\\." },
        },
        party = {
            on = { "^(?<who>\\w+) glows brightly for a moment\\." },
        },
    },
    {
        id = "spiritual_body",
        label = "Spiritual body",
        kind = "buff",
        duration = 500,
        warn = 20,
        self = {
            on = { "^Your skin transforms into a spiritual body of light!", "^You protect yourself\\." },
            off = { "^The protection of spiritual body wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into a spiritual body of light!", "^\\w+ turns (?<who>\\w+)'s skin into a spiritual body of light!" },
            warn = { "^Spiritual body on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by spiritual body" },
        },
    },
    {
        id = "spiritual_light",
        label = "Spiritual light",
        kind = "buff",
        warn = 58,
        chant = "Lumen!",
        self = {
            on = { "^An orb of light bursts into existence and begins following you\\." },
            warn = { "^Your orb flashes dangerously\\." },
            off = { "^Your orb fades away with a slight pop\\.", "^You dissipate your orb\\." },
        },
        party = {
            on = { "^An orb of light bursts into existence and begins following (?!you\\.)(?<who>\\w+)\\." },
            off = { "^(?<who>\\w+)'s orb fades away with a slight pop\\.", "^(?<who>\\w+)'s orb dissipates\\.", "^(?<who>\\w+) dissipates an orb\\." },
        },
    },
    {
        id = "stage_experience",
        label = "Stage experience",
        kind = "buff",
        chant = "If I wanted their opinion, I'd have asked them to fill out the necessary forms",
        self = {
            on = { "^You are no longer afraid of the crowd!" },
            off = { "^You feel your strength of mind fade away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) puffs out \\w+ chest in an amazing display of confidence\\." },
        },
    },
    {
        id = "stalwart_mind",
        label = "Stalwart mind",
        kind = "buff",
        duration = 240,
        warn = 20,
        hidden = "all",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of stalwart mind wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Stalwart mind on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by stalwart mind" },
        },
    },
    {
        id = "stoneskin",
        label = "Stone Skin",
        kind = "buff",
        duration = 800,
        warn = 20,
        chant = "An Ru Pan Shi!",
        self = {
            on = { "^\\w+ turns your skin into hard stone", "^You protect yourself\\." },
            off = { "^The protection of Stone Skin wears off\\." },
        },
        party = {
            on = { "^You turn (?<who>\\w+)'s skin into hard stone", "^\\w+ turns (?<who>\\w+)'s skin into hard stone" },
            warn = { "^Stone Skin on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Stone Skin" },
        },
    },
    {
        id = "summon_inner_strength",
        label = "Summon Inner Strength",
        kind = "buff",
        duration = 400,
        warn = 20,
        hidden = "self",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of Summon Inner Strength wears off\\." },
        },
        party = {
            on = { "^(?<who>\\w+) glows with the strength of protective chi\\." },
            warn = { "^Summon Inner Strength on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by Summon Inner Strength" },
        },
    },
    {
        id = "telekinetic_barrier",
        label = "Telekinetic barrier",
        kind = "buff",
        duration = 240,
        warn = 20,
        self = {
            on = { "^You are surrounded by a globe of telekinetic energy\\.", "^You protect yourself\\." },
            off = { "^The protection of telekinetic barrier wears off\\." },
        },
        party = {
            on = { "^You focus your mental energies and encase (?<who>\\w+) in a telekinetic barrier\\.", "^(?<who>\\w+) becomes surrounded by a globe of telekinetic energy\\." },
            warn = { "^Telekinetic barrier on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by telekinetic barrier" },
        },
    },
    {
        id = "thin_blood",
        label = "Thin blood",
        kind = "buff",
        chant = "Oh divine Kali, thin the blood, quicken the heart, let it flow freely!",
        self = {
            on = { "^Your pulse quickens, your blood thins, Kali's blessing is upon you!" },
            off = { "^Your pulse slows, your blood thickens, Kali's blessing fades\\." },
        },
        party = {
            on = { "^A deep red haze of tiny droplets envelopes (?<who>\\w+) before falling to the ground" },
        },
    },
    {
        id = "thumb_of_knowledge",
        label = "Thumb of knowledge",
        kind = "buff",
        self = {
            on = { "^Your ability to see things around you improves greatly\\." },
            off = { "^Your ability to see things around you lessens\\." },
        },
        party = {
            on = { "^(?<who>\\w+)'s eyes flash red as (?:his|her|its|their) sight improves\\." },
            active = { "^(?<who>\\w+) has already received the Sight\\." },
        },
    },
    {
        id = "transvection",
        label = "Transvection",
        kind = "buff",
        chant = "Erhebe mich in die Luft!",
        self = {
            on = { "^Invisible demons lift you up into the air!" },
            warn = { "^A demon whispers into your ear, 'We will leave you soon\\.'" },
            off = { "^Your demons leave you\\." },
        },
        party = {
            on = { "^Invisible demons lift (?<who>\\w+) into the air!" },
        },
    },
    {
        id = "true_sight",
        label = "True sight",
        kind = "buff",
        chant = "O Sikkar, montre nous le droit chemin!",
        self = {
            on = { "^Sikkar touches your eyes and suddenly the world is much clearer\\." },
            off = { "^Your vision noticeably weakens\\." },
        },
        party = {
            active = { "^(?<who>\\w+) already has the sight\\." },
        },
    },
    {
        id = "viaticum",
        label = "Viaticum",
        kind = "buff",
        chant = "O Sikkar, donne-moi la force de resister a la douleur!",
        self = {
            on = { "^You glow brightly for a moment\\." },
            off = { "^The power of Sikkar's blessing has diminished\\." },
        },
        party = {
            on = { "^(?<who>\\w+) glows brightly for a moment\\." },
        },
    },
    {
        id = "walk_on_water",
        label = "Walk on water",
        kind = "buff",
        chant = "Aidez-moi, Seigneur, je noie!",
        self = {
            off = { "^Your ability to walk on water fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) bounces slightly\\.$" },
            active = { "^(?<who>\\w+) already can walk on water\\." },
        },
    },
    {
        id = "water_action",
        label = "Water action",
        kind = "buff",
        duration = 360,
        chant = "Mahn tooyeh ob khoshall hastam",
        self = {
            on = { "^You are briefly surrounded with a flickering blue glow\\." },
            off = { "^The blue glow surrounding you fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) is briefly surrounded with a flickering blue glow\\." },
            active = { "^(?<who>\\w+) already has the benefits of water casting\\." },
        },
    },
    {
        id = "water_affinity",
        label = "Water affinity",
        kind = "buff",
        duration = 180,
        warn = 20,
        chant = "70% water? Bah! I'm 85% water! Muah!!",
        self = {
            on = { "^\\w+ protects you\\.", "^You protect yourself\\." },
            off = { "^The protection of water affinity wears off\\." },
        },
        party = {
            on = { "^You protect (?<who>\\w+)\\.", "^\\w+ protects (?<who>\\w+)\\." },
            warn = { "^Water affinity on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by water affinity" },
        },
    },
    {
        id = "water_treading",
        label = "Water treading",
        kind = "buff",
        hidden = "all",
        self = {
            off = { "^Your ability to walk on water fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) bounces slightly\\." },
        },
    },
    {
        id = "water_walking",
        label = "Water walking",
        kind = "buff",
        chant = "If I could walk on water with you, believe in me...",
        self = {
            off = { "^Your ability to walk on water fades away\\." },
        },
        party = {
            on = { "^(?<who>\\w+) bounces slightly\\." },
            active = { "^(?<who>\\w+) can already walk on water\\." },
        },
    },
    {
        id = "will_shroud",
        label = "Will shroud",
        kind = "buff",
        duration = 750,
        warn = 20,
        self = {
            on = { "^Your will becomes enshrouded with mental force!", "^You protect yourself\\." },
            off = { "^The protection of will shroud wears off\\." },
        },
        party = {
            on = { "^You enshroud (?<who>\\w+)'s will with mental force!", "^\\w+ enshrouds (?<who>\\w+)'s will with mental force!" },
            warn = { "^Will shroud on (?<who>\\w+) is near failing\\." },
            active = { "^(?<who>\\w+) is already protected by will shroud" },
        },
    },
    {
        id = "witch_fire",
        label = "Witch fire",
        kind = "buff",
        warn = 58,
        self = {
            on = { "^A witch fire bursts into existence and begins following you\\." },
            warn = { "^Your witch fire flashes dangerously\\." },
            off = { "^Your witch fire fades away with a slight pop\\.", "^You dissipate your witch fire\\." },
        },
        party = {
            on = { "^A witch fire bursts into existence and begins following (?!you\\.)(?<who>\\w+)\\." },
            off = { "^(?<who>\\w+)'s witch fire fades away with a slight pop\\.", "^(?<who>\\w+)'s witch fire dissipates\\." },
        },
    },
    {
        id = "zanshin_circle",
        label = "Zanshin circle",
        kind = "buff",
        self = {
            on = { "^You initiate your Zanshin Circle\\." },
            off = { "^Your second sight slowly fades\\." },
        },
        party = {
            on = { "^(?<who>\\w+) closes \\w+ eyes and breathes in deeply\\." },
        },
    },
    {
        id = "zeal",
        label = "Zeal",
        kind = "buff",
        self = {
            off = { "^Your intense concentration wanes\\." },
        },
        party = {
            on = { "^You concentrate on increasing (?<who>\\w+)'s Root Chakra\\." },
        },
    },
}
