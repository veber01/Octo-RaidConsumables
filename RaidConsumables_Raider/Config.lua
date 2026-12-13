RCRaiderConfig = {
    VERSION = 2,
    PREFIX = "RCNS",
    REQUEST_TIMEOUT = 15,
    MIN_LEVEL = 60,
    QUERY_UNCACHED_ITEMS = false,
    RESPONSE_DELAY_MIN = 1,
    RESPONSE_DELAY_MAX = 4,

    ROLES = {
        { key = "TANK", label = "Tank" },
        { key = "MELEE_PHYS", label = "Melee Phys DPS" },
        { key = "MELEE_SPELL", label = "Melee Spell DPS" },
        { key = "RANGED_PHYS", label = "Ranged Phys DPS" },
        { key = "RANGED_SPELL", label = "Ranged Spell DPS" },
        { key = "HEAL", label = "Heal" },
    },

    CLASS_ROLES = {
        WARRIOR = "TANK",
        PALADIN = "HEAL",
        HUNTER = "RANGED_PHYS",
        ROGUE = "MELEE_PHYS",
        PRIEST = "HEAL",
        SHAMAN = "HEAL",
        MAGE = "RANGED_SPELL",
        WARLOCK = "RANGED_SPELL",
        DRUID = "HEAL",
    },

    DEFAULT_SECTION = "EXTRAS",

    -- UI sections, left to right. cols x rows is the capacity of a grid section.
    -- span = true: full-width section below the grid, filled from the left.
    SECTIONS = {
        { key = "STATS", label = "Stats", cols = 5, rows = 5 },
        { key = "FOOD", label = "Food & Drink", cols = 3, rows = 5 },
        { key = "EXTRAS", label = "Extras", cols = 5, rows = 5 },
        { key = "SURVIVABILITY", label = "Survivability", span = true },
        { key = "WEAPON_BUFFS", label = "Weapon buffs", span = true },
    },

    -- Which section an item is shown in (an OR group uses its first item).
    SECTION_ITEMS = {
        STATS = {
            13445, -- Elixir of Superior Defense
            13452, -- Elixir of the Mongoose
            47410, -- Concoction of the Emerald Mongoose
            47414, -- Concoction of the Dreamwater
            13454, -- Greater Arcane Elixir
            61423, -- Dreamtonic
            61224, -- Dreamshard Elixir
            9264, -- Elixir of Shadow Power
            55048, -- Elixir of Greater Arcane Power
            21546, -- Elixir of Greater Firepower
            55046, -- Elixir of Greater Frost Power
            50237, -- Elixir of Greater Nature Power
            8412, -- Ground Scorpok Assay
            8410, -- R.O.I.D.S.
            8423, -- Cerebral Cortex Compound
            12451, -- Juju Power
            12460, -- Juju Might
            12820, -- Firewater
        },
        FOOD = {
            21023, -- Dirge's Kickin' Chimaerok Chops
            51717, -- Hardened Mushroom
            84040, -- Le Fishe Au Chocolat
            42163, -- Squid Eel Skewer
            60978, -- Danonzo's Tel'Abim Medley
            20452, -- Smoked Desert Dumplings
            13934, -- Mightfish Steak
            51720, -- Power Mushroom
            60976, -- Danonzo's Tel'Abim Surprise
            60977, -- Danonzo's Tel'Abim Delight
            13931, -- Nightfin Soup
            42157, -- Sour Northwind Grapes
            13927, -- Cooked Glossy Mightfish
            83309, -- Empowering Herbal Salad
            13929, -- Hot Smoked Bass
            61174, -- Medivh's Merlot
            61175, -- Medivh's Merlot Blue
            17048, -- Rumsey Rum
            18284, -- Kreeg's Stout Beatdown
        },
        EXTRAS = {
            13510, -- Flask of Titan
            13512, -- Flask of Supreme Power
            13511, -- Flask of Distilled Wisdom
            20007, -- Mageblood Potion
            20079, -- Spirit of Zanza
            3825, -- Elixir of Fortitude
            9088, -- Gift of Arthas
            12450, -- Juju Flurry
        },
        SURVIVABILITY = {
            20004, -- Major Troll's Blood Potion
            12455, -- Juju Ember
            12457, -- Juju Chill
            13457, -- Greater Fire Protection Potion
            13461, -- Arcne prot
            13456, -- frost prot
            13458, -- nature prot
            13459, -- shadow prot
            13460, -- holy prot
        },
        WEAPON_BUFFS = {
            18262, -- elemental sharp stone
            12404, --dense sharp stone
            12643, -- dense weight stone
            20748, -- brill mana oil
            20749, -- brill wiz oil
        },
    },

    ROLE_ITEMS = {
        TANK = {
            { { id = 13510, name = "Flask of Titan" } },
            { { id = 20079, name = "Spirit of Zanza" } },
            { { id = 8412, name = "Ground Scorpok Assay" } },
            { { id = 13452, name = "Elixir of the Mongoose" } },
            { { id = 13445, name = "Elixir of Superior Defense" } },
            { { id = 12460, name = "Juju Might" } , { id = 12820, name = "Winterfall Firewater" } }, 
            { { id = 12451, name = "Juju Power" } },
            { { id = 21023, name = "Dirge's Kickin' Chimaerok Chops" }, { id = 51717, name = "Hardened Mushroom" }, { id = 84040, name = "Le Fishe Au Chocolat" } },
            { { id = 61174, name = "Medivh's Merlot" } },
            { { id = 17048, name = "Rumsey Rum" } },
            { { id = 3825, name = "Elixir of Fortitude" } },
            { { id = 20004, name = "Major Troll's Blood Potion" } },
            { { id = 9088, name = "Gift of Arthas" } },
            { { id = 12455, name = "Juju Ember" }, { id = 12457, name = "Juju Chill" } },
            { { id = 13457, name = "Greater Fire Protection Potion" } },
                        { { id = 13461, name = "Greater Arcane Protection Potion" } },
            { { id = 13456, name = "Greater Frost Protection Potion" } },
            { { id = 13458, name = "Greater Nature Protection Potion" } },
            { { id = 13459, name = "Greater Shadow Protection Potion" } },
            { { id = 13460, name = "Greater Holy Protection Potion" } },
            { { id = 18262, name = "Elemental Sharpening Stone" } },
            { { id = 12404, name = "Dense Sharpening Stone" } },
            { { id = 12643, name = "Dense Weightstone" } },
            { { id = 20748, name = "Brilliant Mana Oil" } },
            { { id = 20749, name = "Brilliant Wizard Oil" } },
        },
        MELEE_PHYS = {
            { { id = 13510, name = "Flask of Titan" } },
            { { id = 20079, name = "Spirit of Zanza" } },
            { { id = 8412, name = "Ground Scorpok Assay" }, { id = 8410, name = "R.O.I.D.S." } },
            { { id = 13452, name = "Elixir of the Mongoose" } },
            { { id = 12451, name = "Juju Power" } },
            { { id = 12460, name = "Juju Might" } , { id = 12820, name = "Winterfall Firewater" } }, 
            { { id = 60978, name = "Danonzo's Tel'Abim Medley" }, { id = 42163, name = "Squid Eel Skewer" }, { id = 20452, name = "Smoked Desert Dumplings" }, { id = 13934, name = "Mightfish Steak" } },
            { { id = 61174, name = "Medivh's Merlot" } },
            { { id = 17048, name = "Rumsey Rum" } },
            { { id = 3825, name = "Elixir of Fortitude" } },
            { { id = 20004, name = "Major Troll's Blood Potion" } },
            { { id = 12455, name = "Juju Ember" }, { id = 12457, name = "Juju Chill" } },
            { { id = 13457, name = "Greater Fire Protection Potion" } },
            { { id = 12450, name = "Juju Flurry" } },
                        { { id = 13461, name = "Greater Arcane Protection Potion" } },
            { { id = 13456, name = "Greater Frost Protection Potion" } },
            { { id = 13458, name = "Greater Nature Protection Potion" } },
            { { id = 13459, name = "Greater Shadow Protection Potion" } },
            { { id = 13460, name = "Greater Holy Protection Potion" } },
            { { id = 18262, name = "Elemental Sharpening Stone" } },
            { { id = 12404, name = "Dense Sharpening Stone" } },
            { { id = 12643, name = "Dense Weightstone" } },
            { { id = 20748, name = "Brilliant Mana Oil" } },
            { { id = 20749, name = "Brilliant Wizard Oil" } },
        },
        MELEE_SPELL = {
            { { id = 13512, name = "Flask of Supreme Power" } },
            { { id = 20079, name = "Spirit of Zanza" } },
            { { id = 8412, name = "Ground Scorpok Assay" }, { id = 8410, name = "R.O.I.D.S." }, { id = 8423, name = "Cerebral Cortex Compound" } },
            { { id = 47410, name = "Concoction of the Emerald Mongoose" }, { id = 55046, name = "Elixir of Greater Frost Power" }, { id = 21546, name = "Elixir of Greater Firepower" }, { id = 50237, name = "Elixir of Greater Nature Power" } },
            { { id = 47414, name = "Concoction of the Dreamwater" } },
            { { id = 12451, name = "Juju Power" } },
            { { id = 12460, name = "Juju Might" } , { id = 12820, name = "Winterfall Firewater" } }, 
            { { id = 60978, name = "Danonzo's Tel'Abim Medley" }, { id = 42163, name = "Squid Eel Skewer" }, { id = 20452, name = "Smoked Desert Dumplings" }, { id = 13934, name = "Mightfish Steak" }, { id = 51720, name = "Power Mushroom" } },
            { { id = 61174, name = "Medivh's Merlot" } },
            { { id = 61175, name = "Medivh's Merlot Blue" } },
            { { id = 3825, name = "Elixir of Fortitude" } },
            { { id = 20007, name = "Mageblood Potion" } },
            { { id = 12455, name = "Juju Ember" }, { id = 12457, name = "Juju Chill" } },
            { { id = 13457, name = "Greater Fire Protection Potion" } },
            { { id = 12450, name = "Juju Flurry" } },
                        { { id = 13461, name = "Greater Arcane Protection Potion" } },
            { { id = 13456, name = "Greater Frost Protection Potion" } },
            { { id = 13458, name = "Greater Nature Protection Potion" } },
            { { id = 13459, name = "Greater Shadow Protection Potion" } },
            { { id = 13460, name = "Greater Holy Protection Potion" } },
            { { id = 18262, name = "Elemental Sharpening Stone" } },
            { { id = 12404, name = "Dense Sharpening Stone" } },
            { { id = 12643, name = "Dense Weightstone" } },
            { { id = 20748, name = "Brilliant Mana Oil" } },
            { { id = 20749, name = "Brilliant Wizard Oil" } },
        },
        RANGED_PHYS = {
            { { id = 13511, name = "Flask of Distilled Wisdom" } },
            { { id = 20079, name = "Spirit of Zanza" } },
            { { id = 8412, name = "Ground Scorpok Assay" } },
            { { id = 13452, name = "Elixir of the Mongoose" } },
            { { id = 12460, name = "Juju Might" } },
            { { id = 60976, name = "Danonzo's Tel'Abim Surprise" }, { id = 42163, name = "Squid Eel Skewer" } },
            { { id = 61174, name = "Medivh's Merlot" } },
            { { id = 61175, name = "Medivh's Merlot Blue" } },
            { { id = 3825, name = "Elixir of Fortitude" } },
            { { id = 20007, name = "Mageblood Potion" } },
            { { id = 12455, name = "Juju Ember" }, { id = 12457, name = "Juju Chill" } },
            { { id = 13457, name = "Greater Fire Protection Potion" } },
            { { id = 12450, name = "Juju Flurry" } },
                        { { id = 13461, name = "Greater Arcane Protection Potion" } },
            { { id = 13456, name = "Greater Frost Protection Potion" } },
            { { id = 13458, name = "Greater Nature Protection Potion" } },
            { { id = 13459, name = "Greater Shadow Protection Potion" } },
            { { id = 13460, name = "Greater Holy Protection Potion" } },
            { { id = 18262, name = "Elemental Sharpening Stone" } },
            { { id = 12404, name = "Dense Sharpening Stone" } },
            { { id = 12643, name = "Dense Weightstone" } },
            { { id = 20748, name = "Brilliant Mana Oil" } },
            { { id = 20749, name = "Brilliant Wizard Oil" } },
        },
        RANGED_SPELL = {
            { { id = 13512, name = "Flask of Supreme Power" } },
            { { id = 20079, name = "Spirit of Zanza" } },
            { { id = 8423, name = "Cerebral Cortex Compound" } },
            { { id = 13454, name = "Greater Arcane Elixir" } },
            { { id = 61423, name = "Dreamtonic" } },
            { { id = 61224, name = "Dreamshard Elixir" } },
            { { id = 60977, name = "Danonzo's Tel'Abim Delight" }, { id = 13931, name = "Nightfin Soup" }, { id = 42157, name = "Sour Northwind Grapes" }, { id = 13927, name = "Cooked Glossy Mightfish" } },
            { { id = 18284, name = "Kreeg's Stout Beatdown" } },
            { { id = 61175, name = "Medivh's Merlot Blue" } },
            { { id = 3825, name = "Elixir of Fortitude" } },
            { { id = 20007, name = "Mageblood Potion" } },
            { { id = 9264, name = "Elixir of Shadow Power" }, { id = 55048, name = "Elixir of Greater Arcane Power" }, { id = 21546, name = "Elixir of Greater Firepower" }, { id = 55046, name = "Elixir of Greater Frost Power" } },
            { { id = 12455, name = "Juju Ember" }, { id = 12457, name = "Juju Chill" } },
            { { id = 13457, name = "Greater Fire Protection Potion" } },
            { { id = 12450, name = "Juju Flurry" } },
                        { { id = 13461, name = "Greater Arcane Protection Potion" } },
            { { id = 13456, name = "Greater Frost Protection Potion" } },
            { { id = 13458, name = "Greater Nature Protection Potion" } },
            { { id = 13459, name = "Greater Shadow Protection Potion" } },
            { { id = 13460, name = "Greater Holy Protection Potion" } },
            { { id = 18262, name = "Elemental Sharpening Stone" } },
            { { id = 12404, name = "Dense Sharpening Stone" } },
            { { id = 12643, name = "Dense Weightstone" } },
            { { id = 20748, name = "Brilliant Mana Oil" } },
            { { id = 20749, name = "Brilliant Wizard Oil" } },
        },
        HEAL = {
            { { id = 13511, name = "Flask of Distilled Wisdom" } },
            { { id = 20079, name = "Spirit of Zanza" } },
            { { id = 8423, name = "Cerebral Cortex Compound" } },
            { { id = 61224, name = "Dreamshard Elixir" } },
            { { id = 83309, name = "Empowering Herbal Salad" }, { id = 13929, name = "Hot Smoked Bass" }, { id = 13931, name = "Nightfin Soup" }, { id = 42157, name = "Sour Northwind Grapes" } },
            { { id = 18284, name = "Kreeg's Stout Beatdown" } },
            { { id = 61175, name = "Medivh's Merlot Blue" } },
            { { id = 3825, name = "Elixir of Fortitude" } },
            { { id = 20007, name = "Mageblood Potion" } },
            { { id = 12455, name = "Juju Ember" }, { id = 12457, name = "Juju Chill" } },
            { { id = 13457, name = "Greater Fire Protection Potion" } },
            { { id = 12450, name = "Juju Flurry" } },
            { { id = 13461, name = "Greater Arcane Protection Potion" } },
            { { id = 13456, name = "Greater Frost Protection Potion" } },
            { { id = 13458, name = "Greater Nature Protection Potion" } },
            { { id = 13459, name = "Greater Shadow Protection Potion" } },
            { { id = 13460, name = "Greater Holy Protection Potion" } },
            { { id = 18262, name = "Elemental Sharpening Stone" } },
            { { id = 12404, name = "Dense Sharpening Stone" } },
            { { id = 12643, name = "Dense Weightstone" } },
            { { id = 20748, name = "Brilliant Mana Oil" } },
            { { id = 20749, name = "Brilliant Wizard Oil" } },
        },
    },
}
