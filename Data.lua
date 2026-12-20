local addonName, FP = ...

FP.VERSION = "2.4.0"
FP.ICON_64  = "Interface\\AddOns\\ForeverPrep\\Media\\ForeverPrep_64"
FP.ICON_128 = "Interface\\AddOns\\ForeverPrep\\Media\\ForeverPrep_128"

-- "Alchemist's Crest" Unified UI Theme (sampled directly from ForeverPrep crest art)
FP.THEME = {
    bgDark       = { 0.067, 0.075, 0.094, 0.97 }, -- Obsidian stone backdrop (#111318)
    bgCard       = { 0.098, 0.114, 0.149, 0.96 }, -- Carved slate card (#191D26)
    bgRow        = { 0.090, 0.106, 0.141, 0.95 }, -- Primary row fill
    bgRowAlt     = { 0.075, 0.088, 0.118, 0.95 }, -- Subtle alternating zebra row
    bgRowHover   = { 0.129, 0.157, 0.208, 0.98 }, -- Soft hover lift
    bgBtn        = { 0.125, 0.149, 0.196, 1.00 }, -- Control fill (#202632)
    bgBtnHover   = { 0.169, 0.204, 0.267, 1.00 }, -- Control hover
    bgInput      = { 0.047, 0.055, 0.075, 1.00 }, -- Deep input well
    bgEmerald    = { 0.078, 0.184, 0.141, 1.00 }, -- Active emerald pill/tab fill
    bgAmber      = { 0.188, 0.133, 0.055, 0.96 }, -- Warning/cover box fill
    bdSlate      = { 0.220, 0.259, 0.329, 1.00 }, -- Hairline slate border
    bdSubtle     = { 0.165, 0.196, 0.255, 0.95 }, -- Row hairline
    bdGold       = { 0.710, 0.537, 0.220, 0.95 }, -- Antique crest gold (#B58938)
    bdGoldBright = { 0.886, 0.718, 0.357, 1.00 }, -- Bright gold trim (#E2B75B)
    bdEmerald    = { 0.243, 0.878, 0.510, 0.95 }, -- Glowing emerald potion (#3EE082)
    bdAmber      = { 0.961, 0.651, 0.137, 0.95 }, -- Amber warning (#F5A623)
    bdCrimson    = { 0.910, 0.329, 0.329, 0.95 }, -- Crimson alert (#E85454)
}

FP.TABS = {
    { id = "slots",  label = "Consumables" },
    { id = "buffs",  label = "Raid Buffs" },
    { id = "combat", label = "Combat & Pet" },
    { id = "ah",     label = "AH & Craft" },
    { id = "custom", label = "Custom" },
    { id = "layout", label = "HUD Layout" },
}

FP.FALLBACK_ICONS = {
    buffs   = "Interface\\Icons\\Spell_Holy_WordFortitude",
    flask   = "Interface\\Icons\\INV_Potion_97",
    elixir  = "Interface\\Icons\\INV_Potion_32",
    food    = "Interface\\Icons\\INV_Misc_Food_15",
    oil     = "Interface\\Icons\\INV_Potion_100",
    stone   = "Interface\\Icons\\INV_Stone_SharpeningStone_05",
    combat  = "Interface\\Icons\\INV_Potion_76",
    pet     = "Interface\\Icons\\Ability_Hunter_BeastCall",
    custom  = "Interface\\Icons\\INV_Misc_Bag_08",
}

-- Verified Live WoW: Forever Raid Comp Toggles (Battle Shout removed: 3m combat shout)
FP.RAID_COMP = {
    { id = "fort",     label = "Fort",     tip = "Priest: Power Word / Prayer of Fortitude" },
    { id = "spirit",   label = "Spirit",   tip = "Priest: Divine / Prayer of Spirit" },
    { id = "ai",       label = "Int (AI)", tip = "Mage: Arcane Intellect / Brilliance" },
    { id = "motw",     label = "MotW",     tip = "Druid: Mark / Gift of the Wild" },
    { id = "kings",    label = "Kings",    tip = "Paladin: Blessing of Kings" },
    { id = "might",    label = "Might",    tip = "Paladin: Blessing of Might" },
    { id = "wisdom",   label = "Wisdom",   tip = "Paladin: Blessing of Wisdom" },
    { id = "trueshot", label = "Trueshot", tip = "Hunter: Trueshot Aura (Ranged AP)" },
    { id = "shaman",   label = "Totems",   tip = "Shaman: Raid-wide Buff Totems" },
    { id = "imp",      label = "Imp",      tip = "Warlock: Blood Pact" },
}

-- Exclusive Consumable Stat-Bucket Slots (Shaman Imbues moved to Shaman-only Self Buffs)
FP.SLOTS = {
    { id = "flask",      label = "Flask (2h, persists through death)",     order = 1 },
    { id = "sp_gen",     label = "General Spell Damage Elixir",            order = 2 },
    { id = "sp_school",  label = "School Spell Damage (stacks w/ Arcane)", order = 3 },
    { id = "healing",    label = "Healing Power Elixir",                   order = 4 },
    { id = "mp5",        label = "MP5 Mana Regen Elixir",                  order = 5 },
    { id = "hp5",        label = "HP5 Health Regen Elixir",                order = 6 },
    { id = "str",        label = "Strength Elixir / Juju",                 order = 7 },
    { id = "agi",        label = "Agility Elixir",                         order = 8 },
    { id = "ap",         label = "Attack Power (stacks w/ Might/Shout)",   order = 9 },
    { id = "int_crit",   label = "Intellect / Spell Crit Elixir",          order = 10 },
    { id = "spi_crit",   label = "Spirit / Spell Crit Elixir",             order = 11 },
    { id = "hp_max",     label = "Max Health / Combined Tank Elixir",      order = 12 },
    { id = "sta_cover",  label = "Stamina Cover (No PW: Fortitude)",       order = 13, onlyWhenCompOff = "fort" },
    { id = "armor",      label = "Armor Elixir (locked if Phalanx)",       order = 13 },
    { id = "food",       label = "Well Fed Food / Tea",                    order = 14 },
    { id = "alcohol",    label = "Alcohol Buff (stacks w/ Food)",          order = 15 },
    { id = "blasted",    label = "Blasted Lands Buff (Unique 1)",          order = 16 },
    { id = "mh_temp",    label = "Main-Hand Oil / Stone / Poison",         order = 17 },
    { id = "oh_temp",    label = "Off-Hand Oil / Stone / Poison",          order = 18 },
}

FP.SLOTS_BY_ID = {}
for _, s in ipairs(FP.SLOTS) do FP.SLOTS_BY_ID[s.id] = s end

-- Audited Live WoW: Forever Phase 1 Catalog
-- Removed: Salvation, Sanctuary, Light, Tranquil Air, Dalaran AI, Battle Shout, Brilliant Mana/Wizard Oils (not in Phase 1).
FP.CATALOG = {
    -- LIVE RAID BUFFS
    { key = "buff_fort", name = "Power Word: Fortitude", kind = "buff", compReq = "fort",
      buffs = { "Power Word: Fortitude", "Prayer of Fortitude" }, note = "Priest Stamina (1h)", icon = "Interface\\Icons\\Spell_Holy_WordFortitude" },
    { key = "buff_spirit", name = "Divine Spirit", kind = "buff", compReq = "spirit",
      buffs = { "Divine Spirit", "Prayer of Spirit" }, note = "Priest Spirit (1h)", icon = "Interface\\Icons\\Spell_Holy_DivineSpirit" },
    { key = "buff_sp", name = "Shadow Protection", kind = "buff", compReq = "fort",
      buffs = { "Shadow Protection", "Prayer of Shadow Protection" }, note = "Priest Shadow Res (10m)", icon = "Interface\\Icons\\Spell_Shadow_AntiShadow" },
    { key = "buff_ai", name = "Arcane Intellect", kind = "buff", compReq = "ai",
      buffs = { "Arcane Intellect", "Arcane Brilliance" }, note = "Mage Intellect (1h)", icon = "Interface\\Icons\\Spell_Holy_MagicalSentry" },
    { key = "buff_motw", name = "Mark of the Wild", kind = "buff", compReq = "motw",
      buffs = { "Mark of the Wild", "Gift of the Wild" }, note = "Druid Stats/Armor/Res (1h)", icon = "Interface\\Icons\\Spell_Nature_Regeneration" },
    { key = "buff_kings", name = "Blessing of Kings", kind = "buff", compReq = "kings",
      buffs = { "Blessing of Kings", "Greater Blessing of Kings" }, note = "Paladin +10% All Stats (1h)", icon = "Interface\\Icons\\Spell_Magic_MageArmor" },
    { key = "buff_might", name = "Blessing of Might", kind = "buff", compReq = "might",
      buffs = { "Blessing of Might", "Greater Blessing of Might" }, note = "Paladin Attack Power (1h)", icon = "Interface\\Icons\\Spell_Holy_FistOfJustice" },
    { key = "buff_wisdom", name = "Blessing of Wisdom", kind = "buff", compReq = "wisdom",
      buffs = { "Blessing of Wisdom", "Greater Blessing of Wisdom" }, note = "Paladin MP5 (1h)", icon = "Interface\\Icons\\Spell_Holy_SealOfWisdom" },
    { key = "buff_trueshot", name = "Trueshot Aura", kind = "buff", compReq = "trueshot",
      buffs = { "Trueshot Aura" }, note = "Hunter Ranged AP Only (+90 RAP)", icon = "Interface\\Icons\\Ability_TrueShot" },
    { key = "buff_lotp", name = "Leader of the Pack", kind = "buff", compReq = "motw",
      buffs = { "Leader of the Pack" }, note = "Feral Druid Raid Crit Aura", icon = "Interface\\Icons\\Spell_Nature_UnyeildingStamina" },
    { key = "buff_moonkin", name = "Moonkin Aura", kind = "buff", compReq = "motw",
      buffs = { "Moonkin Aura" }, note = "Balance Druid Raid Spell Crit", icon = "Interface\\Icons\\Spell_Nature_MoonGlow" },
    { key = "buff_thorns", name = "Thorns", kind = "buff", compReq = "motw",
      buffs = { "Thorns" }, note = "Druid Tank Thorns (10m)", icon = "Interface\\Icons\\Spell_Nature_Thorns" },
    { key = "buff_soe", name = "Strength of Earth", kind = "buff", compReq = "shaman",
      buffs = { "Strength of Earth" }, note = "Shaman Raid-Wide Str Totem", icon = "Interface\\Icons\\Spell_Nature_EarthBindTotem" },
    { key = "buff_goa", name = "Grace of Air", kind = "buff", compReq = "shaman",
      buffs = { "Grace of Air" }, note = "Shaman Raid-Wide Agi Totem", icon = "Interface\\Icons\\Spell_Nature_InvisibilityTotem" },
    { key = "buff_bloodpact", name = "Blood Pact", kind = "buff", compReq = "imp",
      buffs = { "Blood Pact" }, note = "Warlock Imp Stamina Aura", icon = "Interface\\Icons\\Spell_Shadow_BloodBoil" },

    -- CLASS-SPECIFIC SELF BUFFS (only displayed when playing / previewing that class)
    { key = "buff_innerfire", name = "Inner Fire", kind = "buff", isSelf = true, classReq = "PRIEST",
      buffs = { "Inner Fire" }, note = "Priest Self Armor", icon = "Interface\\Icons\\Spell_Holy_InnerFire" },
    { key = "buff_fearward", name = "Fear Ward", kind = "buff", isSelf = true, classReq = "PRIEST",
      buffs = { "Fear Ward" }, note = "Priest Anti-Fear (3m)", icon = "Interface\\Icons\\Spell_Holy_Excorcism" },
    { key = "buff_hawk", name = "Aspect of the Hawk", kind = "buff", isSelf = true, classReq = "HUNTER",
      buffs = { "Aspect of the Hawk" }, note = "Hunter Self Ranged AP", icon = "Interface\\Icons\\Spell_Nature_RavenForm" },
    { key = "buff_magearmor", name = "Mage / Ice Armor", kind = "buff", isSelf = true, classReq = "MAGE",
      buffs = { "Mage Armor", "Ice Armor", "Frost Armor" }, note = "Mage Self Armor", icon = "Interface\\Icons\\Spell_MageArmor" },
    { key = "buff_demonarmor", name = "Demon Armor", kind = "buff", isSelf = true, classReq = "WARLOCK",
      buffs = { "Demon Armor", "Demon Skin" }, note = "Warlock Self Armor", icon = "Interface\\Icons\\Spell_Shadow_RagingScream" },
    { key = "buff_rfury", name = "Righteous Fury", kind = "buff", isSelf = true, classReq = "PALADIN",
      buffs = { "Righteous Fury" }, note = "Paladin Tank Threat", icon = "Interface\\Icons\\Spell_Holy_SealOfFury" },
    -- Shaman-only Weapon Imbues (zero-cost class spells; radio-grouped via selfGroup so only 1 is active)
    { key = "sham_wf", name = "Windfury Weapon", kind = "buff", isSelf = true, classReq = "SHAMAN", selfGroup = "sham_imbue",
      buffs = { "Windfury Weapon" }, note = "Shaman Imbue (stacks w/ Stone)", icon = "Interface\\Icons\\Spell_Nature_Cyclone" },
    { key = "sham_ft", name = "Flametongue Weapon", kind = "buff", isSelf = true, classReq = "SHAMAN", selfGroup = "sham_imbue",
      buffs = { "Flametongue Weapon" }, note = "Shaman Imbue (stacks w/ Oil)", icon = "Interface\\Icons\\Spell_Fire_FlameTounge" },
    { key = "sham_el", name = "Earthliving / Rockbiter Weapon", kind = "buff", isSelf = true, classReq = "SHAMAN", selfGroup = "sham_imbue",
      buffs = { "Earthliving Weapon", "Rockbiter Weapon" }, note = "Shaman Imbue (stacks w/ Oil)", icon = "Interface\\Icons\\Spell_Nature_SkinofEarth" },

    -- FLASKS (Phase 1 Live)
    { key = "flask_wisdom", name = "Flask of Distilled Wisdom", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2, itemID = 13511,
      buffs = { "Flask of Distilled Wisdom", "Distilled Wisdom" }, note = "+2,000 Max Mana (2h)", icon = "Interface\\Icons\\INV_Potion_97" },
    { key = "flask_supreme", name = "Flask of Supreme Power", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2, itemID = 13512,
      buffs = { "Flask of Supreme Power", "Supreme Power" }, note = "+150 Spell Damage (2h)", icon = "Interface\\Icons\\INV_Potion_41" },
    { key = "flask_titans", name = "Flask of the Titans", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2, itemID = 13510,
      buffs = { "Flask of the Titans" }, note = "+1,200 Max Health (2h)", icon = "Interface\\Icons\\INV_Potion_62" },
    { key = "flask_chromatic", name = "Flask of Chromatic Resistance", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2, itemID = 13513,
      buffs = { "Flask of Chromatic Resistance", "Chromatic Resistance" }, note = "+25 All Resistances (2h)", icon = "Interface\\Icons\\INV_Potion_48" },
    { key = "flask_nat_agg", name = "Flask of Natural Aggression", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2,
      buffs = { "Flask of Natural Aggression", "Natural Aggression" }, note = "+30 Sta & +2% Crit (Hyjal/Barrow)", icon = "Interface\\Icons\\INV_Potion_116" },
    { key = "flask_nat_prec", name = "Flask of Natural Precision", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2,
      buffs = { "Flask of Natural Precision", "Natural Precision" }, note = "+30 Sta & -2% Dodge/Parry (Hyjal/Barrow)", icon = "Interface\\Icons\\INV_Potion_115" },
    { key = "flask_nat_acc", name = "Flask of Natural Accuracy", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2,
      buffs = { "Flask of Natural Accuracy", "Natural Accuracy" }, note = "+30 Sta & +2% Hit (Hyjal/Barrow)", icon = "Interface\\Icons\\INV_Potion_117" },
    { key = "flask_nat_swift", name = "Flask of Natural Swiftness", kind = "slot", slot = "flask", acquisition = "ah", defaultTarget = 2, itemID = 274276,
      buffs = { "Flask of Natural Swiftness", "Natural Swiftness" }, note = "+30 Sta & +2% Haste (Hyjal/Barrow)", icon = "Interface\\Icons\\INV_Potion_118" },

    -- GENERAL SPELL DMG
    { key = "elix_garcane", name = "Greater Arcane Elixir", kind = "slot", slot = "sp_gen", acquisition = "ah", defaultTarget = 5, itemID = 13454,
      buffs = { "Greater Arcane Elixir" }, note = "+35 Spell Damage (1h)", icon = "Interface\\Icons\\INV_Potion_25" },
    { key = "elix_arcane", name = "Arcane Elixir", kind = "slot", slot = "sp_gen", acquisition = "ah", defaultTarget = 5, itemID = 9155,
      buffs = { "Arcane Elixir" }, note = "+20 Spell Damage (budget)", icon = "Interface\\Icons\\INV_Potion_30" },

    -- SCHOOL SPELL DMG
    { key = "elix_shadow", name = "Elixir of Shadow Power", kind = "slot", slot = "sp_school", acquisition = "ah", defaultTarget = 5, itemID = 9264,
      buffs = { "Elixir of Shadow Power", "Shadow Power" }, note = "+40 Shadow Damage (1h)", icon = "Interface\\Icons\\INV_Potion_46" },
    { key = "elix_gfire", name = "Elixir of Greater Firepower", kind = "slot", slot = "sp_school", acquisition = "ah", defaultTarget = 5, itemID = 21546,
      buffs = { "Elixir of Greater Firepower", "Greater Firepower", "Fire Power" }, note = "+40 Fire Damage (1h)", icon = "Interface\\Icons\\INV_Potion_60" },
    { key = "elix_nature", name = "Elixir of Nature Power", kind = "slot", slot = "sp_school", acquisition = "ah", defaultTarget = 5,
      buffs = { "Elixir of Nature Power", "Nature Power" }, note = "+40 Nature Damage (1h)", icon = "Interface\\Icons\\INV_Potion_19" },
    { key = "elix_holy", name = "Elixir of Holy Power", kind = "slot", slot = "sp_school", acquisition = "ah", defaultTarget = 5,
      buffs = { "Elixir of Holy Power", "Holy Power" }, note = "+40 Holy Damage (1h)", icon = "Interface\\Icons\\INV_Potion_12" },
    { key = "elix_frost", name = "Elixir of Frost Power", kind = "slot", slot = "sp_school", acquisition = "ah", defaultTarget = 5, itemID = 17708,
      buffs = { "Elixir of Frost Power", "Frost Power" }, note = "+15 Frost Damage (1h)", icon = "Interface\\Icons\\INV_Potion_03" },

    -- HEALING POWER
    { key = "elix_gcleric", name = "Greater Cleric's Elixir", kind = "slot", slot = "healing", acquisition = "ah", defaultTarget = 5,
      buffs = { "Greater Cleric's Elixir", "Cleric's Elixir" }, note = "+40 Healing Power (1h)", icon = "Interface\\Icons\\INV_Potion_23" },
    { key = "elix_cleric", name = "Cleric's Elixir", kind = "slot", slot = "healing", acquisition = "ah", defaultTarget = 5,
      buffs = { "Cleric's Elixir" }, note = "+25 Healing Power (budget)", icon = "Interface\\Icons\\INV_Potion_23" },

    -- MP5 & HP5
    { key = "elix_gmageblood", name = "Greater Mageblood Elixir", kind = "slot", slot = "mp5", acquisition = "ah", defaultTarget = 5,
      buffs = { "Greater Mageblood Elixir", "Mageblood Potion", "Mageblood Elixir", "Mana Regeneration" }, note = "+20 MP5 (1h)", icon = "Interface\\Icons\\INV_Potion_45" },
    { key = "elix_mageblood", name = "Mageblood Elixir", kind = "slot", slot = "mp5", acquisition = "ah", defaultTarget = 5, itemID = 20007,
      buffs = { "Mageblood Elixir", "Mageblood Potion", "Mana Regeneration" }, note = "+12 MP5 (budget)", icon = "Interface\\Icons\\INV_Potion_45" },
    { key = "elix_wicked_regen", name = "Elixir of Wicked Regeneration", kind = "slot", slot = "mp5", acquisition = "ah", defaultTarget = 5, tags = { "hp5" },
      buffs = { "Elixir of Wicked Regeneration", "Wicked Regeneration" }, note = "+9 HP5 & +10 MP5 (overlaps HP5)", icon = "Interface\\Icons\\INV_Potion_28" },
    { key = "elix_troll", name = "Major Troll's Blood Elixir", kind = "slot", slot = "hp5", acquisition = "ah", defaultTarget = 5, itemID = 20004, tags = { "hp5" },
      buffs = { "Major Troll's Blood Elixir", "Regeneration" }, note = "+20 HP5 (1h)", icon = "Interface\\Icons\\INV_Potion_80" },

    -- STRENGTH
    { key = "juju_power", name = "Juju Power", kind = "slot", slot = "str", acquisition = "turnin", defaultTarget = 6, itemID = 12451,
      turnin = { npc = "Witch Doctor Mau'ari (Winterspring)", yield = 3, mats = { { name = "Winterfall E'ko", qty = 3, itemID = 12431 } } },
      buffs = { "Juju Power" }, note = "+30 Str (30m, no crit overlap)", icon = "Interface\\Icons\\INV_Misc_MonsterScales_11" },
    { key = "elix_grizzly", name = "Elixir of the Grizzly", kind = "slot", slot = "str", acquisition = "ah", defaultTarget = 5, tags = { "crit2" },
      buffs = { "Elixir of the Grizzly" }, note = "+25 Str & +2% Crit (1h)", icon = "Interface\\Icons\\INV_Potion_61" },
    { key = "elix_gstr", name = "Elixir of Greater Strength", kind = "slot", slot = "str", acquisition = "ah", defaultTarget = 5, itemID = 9206,
      buffs = { "Elixir of Greater Strength", "Greater Strength", "Elixir of the Giants" }, note = "+25 Strength (no crit overlap)", icon = "Interface\\Icons\\INV_Potion_61" },
    { key = "elix_ferocity", name = "Elixir of Ferocity", kind = "slot", slot = "str", acquisition = "ah", defaultTarget = 5, tags = { "agi" },
      buffs = { "Elixir of Ferocity" }, note = "+18 Str & +18 Agi (overlaps Agi)", icon = "Interface\\Icons\\INV_Potion_33" },
    { key = "elix_brute", name = "Elixir of Brute Force", kind = "slot", slot = "str", acquisition = "ah", defaultTarget = 5, itemID = 13453,
      buffs = { "Elixir of Brute Force", "Brute Force" }, note = "+18 Str & +18 Sta", icon = "Interface\\Icons\\INV_Potion_40" },

    -- AGILITY
    { key = "elix_mongoose", name = "Elixir of the Mongoose", kind = "slot", slot = "agi", acquisition = "ah", defaultTarget = 5, itemID = 13452, tags = { "crit2", "agi" },
      buffs = { "Elixir of the Mongoose" }, note = "+25 Agi & +2% Crit (1h)", icon = "Interface\\Icons\\INV_Potion_32" },
    { key = "elix_cunning", name = "Elixir of Cunning", kind = "slot", slot = "agi", acquisition = "ah", defaultTarget = 5, tags = { "agi", "int" },
      buffs = { "Elixir of Cunning" }, note = "+25 Agi & +25 Int (Int if no Mage)", icon = "Interface\\Icons\\INV_Potion_93" },
    { key = "elix_gagi", name = "Elixir of Greater Agility", kind = "slot", slot = "agi", acquisition = "ah", defaultTarget = 5, itemID = 9187, tags = { "agi" },
      buffs = { "Elixir of Greater Agility", "Greater Agility" }, note = "+25 Agility (no crit overlap)", icon = "Interface\\Icons\\INV_Potion_94" },

    -- ATTACK POWER
    { key = "juju_might", name = "Juju Might", kind = "slot", slot = "ap", acquisition = "turnin", defaultTarget = 12, itemID = 12460,
      turnin = { npc = "Witch Doctor Mau'ari (Winterspring)", yield = 3, mats = { { name = "Frostmaul E'ko", qty = 3, itemID = 12436 } } },
      buffs = { "Juju Might" }, note = "+40 Melee & Ranged AP (10m)", icon = "Interface\\Icons\\INV_Misc_MonsterScales_07" },
    { key = "elix_dfirewater", name = "Distilled Firewater", kind = "slot", slot = "ap", acquisition = "ah", defaultTarget = 6,
      buffs = { "Distilled Firewater", "Winterfall Firewater", "Firewater" }, note = "+35 Melee AP (30m)", icon = "Interface\\Icons\\INV_Potion_92" },
    { key = "elix_wfirewater", name = "Winterfall Firewater", kind = "slot", slot = "ap", acquisition = "ah", defaultTarget = 6, itemID = 12820,
      buffs = { "Winterfall Firewater", "Distilled Firewater" }, note = "+35 Melee AP (30m)", icon = "Interface\\Icons\\INV_Potion_92" },

    -- INT / SPIRIT / CRIT
    { key = "elix_owl", name = "Elixir of the Owl", kind = "slot", slot = "int_crit", acquisition = "ah", defaultTarget = 5, tags = { "crit2", "int" },
      buffs = { "Elixir of the Owl" }, note = "+25 Int (if no AI) & +2% Crit (1h)", icon = "Interface\\Icons\\INV_Potion_10" },
    { key = "juju_guile", name = "Juju Guile", kind = "slot", slot = "int_crit", acquisition = "turnin", defaultTarget = 6, itemID = 12458, coverFor = "ai", tags = { "int" },
      turnin = { npc = "Witch Doctor Mau'ari (Winterspring)", yield = 3, mats = { { name = "Wildkin E'ko", qty = 3, itemID = 12432 } } },
      buffs = { "Juju Guile" }, note = "+30 Int (30m — Cover when NO Mage AI)", icon = "Interface\\Icons\\INV_Misc_MonsterScales_13" },
    { key = "elix_gint", name = "Elixir of Greater Intellect", kind = "slot", slot = "int_crit", acquisition = "ah", defaultTarget = 5, itemID = 9179, coverFor = "ai", tags = { "int" },
      buffs = { "Elixir of Greater Intellect", "Greater Intellect" }, note = "+25 Int (Cover when NO Mage AI)", icon = "Interface\\Icons\\INV_Potion_10" },
    { key = "scroll_int", name = "Scroll of Intellect IV", kind = "slot", slot = "int_crit", acquisition = "ah", defaultTarget = 5, itemID = 10308, coverFor = "ai", tags = { "int" },
      buffs = { "Intellect" }, note = "+16 Int (Cover when NO Mage AI)", icon = "Interface\\Icons\\INV_Scroll_01" },
    { key = "elix_whale", name = "Elixir of the Whale", kind = "slot", slot = "spi_crit", acquisition = "ah", defaultTarget = 5, tags = { "crit2", "spi" },
      buffs = { "Elixir of the Whale" }, note = "+25 Spi (if no Spirit) & +2% Crit (1h)", icon = "Interface\\Icons\\INV_Potion_29" },
    { key = "elix_sages", name = "Elixir of Sages", kind = "slot", slot = "spi_crit", acquisition = "ah", defaultTarget = 5, tags = { "crit2", "spi" },
      buffs = { "Elixir of Sages", "Elixir of the Sages" }, note = "+25 Spi (if no Spirit) & +2% Crit (1h)", icon = "Interface\\Icons\\INV_Potion_29" },
    { key = "elix_gspi", name = "Elixir of Greater Spirit", kind = "slot", slot = "spi_crit", acquisition = "ah", defaultTarget = 5, coverFor = "spirit", tags = { "spi" },
      buffs = { "Elixir of Greater Spirit", "Greater Spirit" }, note = "+18 Spirit (Cover when NO Divine Spirit)", icon = "Interface\\Icons\\INV_Potion_29" },
    { key = "scroll_spi", name = "Scroll of Spirit IV", kind = "slot", slot = "spi_crit", acquisition = "ah", defaultTarget = 5, itemID = 10306, coverFor = "spirit", tags = { "spi" },
      buffs = { "Spirit" }, note = "+16 Spirit (Cover when NO Divine Spirit)", icon = "Interface\\Icons\\INV_Scroll_01" },

    -- MAX HP & ARMOR
    { key = "elix_phalanx", name = "Elixir of the Phalanx", kind = "slot", slot = "hp_max", acquisition = "ah", defaultTarget = 5, locksSlot = "armor",
      buffs = { "Elixir of the Phalanx" }, note = "+400 HP & +500 Armor (covers Armor)", icon = "Interface\\Icons\\INV_Potion_66" },
    { key = "elix_gfort", name = "Elixir of Greater Fortitude", kind = "slot", slot = "hp_max", acquisition = "ah", defaultTarget = 5, itemID = 3825,
      buffs = { "Elixir of Greater Fortitude", "Health II", "Greater Fortitude" }, note = "+400 Max Health (stacks w/ Fort)", icon = "Interface\\Icons\\INV_Potion_43" },
    { key = "scroll_sta", name = "Scroll of Stamina IV", kind = "slot", slot = "sta_cover", acquisition = "ah", defaultTarget = 5, itemID = 10307, coverFor = "fort",
      buffs = { "Stamina" }, note = "+16 Sta (Cover when NO Priest Fort)", icon = "Interface\\Icons\\INV_Scroll_07" },
    { key = "elix_gdef", name = "Elixir of Greater Defense", kind = "slot", slot = "armor", acquisition = "ah", defaultTarget = 5, itemID = 8951,
      buffs = { "Elixir of Greater Defense", "Greater Armor" }, note = "+450 Armor (1h)", icon = "Interface\\Icons\\INV_Potion_65" },

    -- FOOD (Phase 1 Live)
    { key = "food_sagetea", name = "Sage's Tea", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20,
      buffs = { "Well Fed", "Sage's Tea" }, note = "+44 Healing (15m)", icon = "Interface\\Icons\\INV_Drink_15" },
    { key = "food_wickedsmoothie", name = "Wicked Smoothie", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20,
      buffs = { "Well Fed", "Wicked Smoothie" }, note = "+20 Spirit (15m)", icon = "Interface\\Icons\\INV_Drink_05" },
    { key = "food_lobsterstew", name = "Lobster Stew", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20, itemID = 13933,
      buffs = { "Well Fed", "Lobster Stew" }, note = "+28 Spell Damage (15m)", icon = "Interface\\Icons\\INV_Drink_19" },
    { key = "food_bakedsalmon", name = "Baked Salmon", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20, itemID = 13935,
      buffs = { "Well Fed", "Baked Salmon" }, note = "+28 Spell Damage (15m)", icon = "Interface\\Icons\\INV_Misc_Fish_20" },
    { key = "food_nightfin", name = "Nightfin Soup", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20, itemID = 13931,
      buffs = { "Well Fed", "Nightfin Soup", "Mana Regeneration" }, note = "+22 Spell Damage (15m)", icon = "Interface\\Icons\\INV_Drink_17" },
    { key = "food_raptor", name = "Prehistoric Pulled Raptor", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20,
      buffs = { "Well Fed", "Prehistoric Pulled Raptor" }, note = "+20 Intellect (15m)", icon = "Interface\\Icons\\INV_Misc_Food_69" },
    { key = "food_squid", name = "Grilled Squid", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20, itemID = 13928,
      buffs = { "Well Fed", "Grilled Squid", "Increased Agility" }, note = "+1% Crit (15m)", icon = "Interface\\Icons\\INV_Misc_Fish_13" },
    { key = "food_swiftstrike", name = "Swiftstrike Steak", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20,
      buffs = { "Well Fed", "Swiftstrike Steak" }, note = "+20 Agility (15m)", icon = "Interface\\Icons\\INV_Misc_Food_14" },
    { key = "food_stagsteak", name = "Steaming Stag Steak", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20,
      buffs = { "Well Fed", "Steaming Stag Steak" }, note = "+20 Strength (15m)", icon = "Interface\\Icons\\INV_Misc_Food_14" },
    { key = "food_dumplings", name = "Smoked Desert Dumplings", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20, itemID = 20452,
      buffs = { "Well Fed", "Smoked Desert Dumplings" }, note = "+20 Strength (15m)", icon = "Interface\\Icons\\INV_Misc_Food_64" },
    { key = "food_sunscale", name = "Poached Sunscale Salmon", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20, itemID = 13932,
      buffs = { "Well Fed", "Poached Sunscale Salmon" }, note = "+40 Attack Power (15m)", icon = "Interface\\Icons\\INV_Misc_Fish_19" },
    { key = "food_turtlestew", name = "Savory Turtle Stew", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20,
      buffs = { "Well Fed", "Savory Turtle Stew" }, note = "+20 Stamina (15m)", icon = "Interface\\Icons\\INV_Misc_Food_70" },
    { key = "food_clamlinguine", name = "Clam Linguine", kind = "slot", slot = "food", acquisition = "ah", defaultTarget = 20,
      buffs = { "Well Fed", "Clam Linguine" }, note = "+20 Stamina (15m)", icon = "Interface\\Icons\\INV_Misc_Food_51" },

    -- ALCOHOL
    { key = "alc_rumsey", name = "Rumsey Rum Black Label", kind = "slot", slot = "alcohol", acquisition = "ah", defaultTarget = 10, itemID = 21151,
      buffs = { "Rumsey Rum Black Label" }, note = "+15 Stamina (15m)", icon = "Interface\\Icons\\INV_Drink_04" },
    { key = "alc_kreeg", name = "Kreeg's Stout Beatdown", kind = "slot", slot = "alcohol", acquisition = "vendor", vendorInfo = "Stomper Kreeg (DM North Tribute)", defaultTarget = 10, itemID = 18284,
      buffs = { "Kreeg's Stout Beatdown" }, note = "+25 Spirit, -5 Int (15m)", icon = "Interface\\Icons\\INV_Drink_05" },
    { key = "alc_gordok", name = "Gordok Green Grog", kind = "slot", slot = "alcohol", acquisition = "vendor", vendorInfo = "Stomper Kreeg (DM North Tribute)", defaultTarget = 10, itemID = 18269,
      buffs = { "Gordok Green Grog" }, note = "+10 Stamina (15m)", icon = "Interface\\Icons\\INV_Drink_03" },

    -- BLASTED LANDS (UNIQUE 1)
    { key = "bl_roids", name = "R.O.I.D.S.", kind = "slot", slot = "blasted", acquisition = "turnin", uniqueOne = true, defaultTarget = 2, itemID = 8410,
      turnin = { npc = "Bloodmage Drazial (Blasted Lands)", yield = 1, mats = {
          { name = "Snickerfang Jowl", qty = 3, itemID = 8391 }, { name = "Blasted Boar Lung", qty = 2, itemID = 8392 }, { name = "Scorpok Pincer", qty = 1, itemID = 8393 },
      }}, buffs = { "Rage of Ages" }, note = "+25 Strength (1h, Unique 1)", icon = "Interface\\Icons\\INV_Stone_15" },
    { key = "bl_scorpok", name = "Ground Scorpok Assay", kind = "slot", slot = "blasted", acquisition = "turnin", uniqueOne = true, defaultTarget = 2, itemID = 8412,
      turnin = { npc = "Bloodmage Drazial (Blasted Lands)", yield = 1, mats = {
          { name = "Scorpok Pincer", qty = 3, itemID = 8393 }, { name = "Vulture Gizzard", qty = 2, itemID = 8396 }, { name = "Blasted Boar Lung", qty = 1, itemID = 8392 },
      }}, buffs = { "Strike of the Scorpok" }, note = "+25 Agility (1h, Unique 1)", icon = "Interface\\Icons\\INV_Misc_Dust_02" },
    { key = "bl_lung", name = "Lung Juice Cocktail", kind = "slot", slot = "blasted", acquisition = "turnin", uniqueOne = true, defaultTarget = 2, itemID = 8411,
      turnin = { npc = "Bloodmage Drazial (Blasted Lands)", yield = 1, mats = {
          { name = "Blasted Boar Lung", qty = 3, itemID = 8392 }, { name = "Scorpok Pincer", qty = 2, itemID = 8393 }, { name = "Basilisk Brain", qty = 1, itemID = 8394 },
      }}, buffs = { "Spirit of Boar" }, note = "+25 Stamina (1h, Unique 1)", icon = "Interface\\Icons\\INV_Drink_12" },
    { key = "bl_cerebral", name = "Cerebral Cortex Compound", kind = "slot", slot = "blasted", acquisition = "turnin", uniqueOne = true, defaultTarget = 2, itemID = 8423,
      turnin = { npc = "Bloodmage Lynnore (Blasted Lands)", yield = 1, mats = {
          { name = "Basilisk Brain", qty = 10, itemID = 8394 }, { name = "Vulture Gizzard", qty = 2, itemID = 8396 },
      }}, buffs = { "Infallible Mind" }, note = "+25 Intellect (1h, Unique 1)", icon = "Interface\\Icons\\INV_Potion_32" },
    { key = "bl_gizzard", name = "Gizzard Gum", kind = "slot", slot = "blasted", acquisition = "turnin", uniqueOne = true, defaultTarget = 2, itemID = 8424,
      turnin = { npc = "Bloodmage Lynnore (Blasted Lands)", yield = 1, mats = {
          { name = "Vulture Gizzard", qty = 10, itemID = 8396 }, { name = "Snickerfang Jowl", qty = 2, itemID = 8391 },
      }}, buffs = { "Spiritual Domination" }, note = "+25 Spirit (1h, Unique 1)", icon = "Interface\\Icons\\INV_Misc_Food_30" },

    -- MAIN-HAND / OFF-HAND WEAPONS (Phase 1 Live: Lesser Mana Oil & Wizard Oil; Brilliant oils removed until ZG)
    { key = "mh_lmana", name = "Lesser Mana Oil", kind = "slot", slot = "mh_temp", acquisition = "ah", defaultTarget = 4, itemID = 20747, weaponSlot = "MH",
      note = "MH: +10 MP5, +20 Heal (30m)", icon = "Interface\\Icons\\INV_Potion_99" },
    { key = "mh_wiz", name = "Wizard Oil", kind = "slot", slot = "mh_temp", acquisition = "ah", defaultTarget = 4, itemID = 20750, weaponSlot = "MH",
      note = "MH: +24 Spell Dmg & Heal (30m)", icon = "Interface\\Icons\\INV_Potion_104" },
    { key = "mh_elem_stone", name = "Elemental Sharpening Stone", kind = "slot", slot = "mh_temp", acquisition = "ah", defaultTarget = 6, itemID = 18262, weaponSlot = "MH",
      note = "MH: +2% Crit (30m)", icon = "Interface\\Icons\\INV_Stone_02" },
    { key = "mh_dense_stone", name = "Dense Sharpening Stone", kind = "slot", slot = "mh_temp", acquisition = "ah", defaultTarget = 6, itemID = 12404, weaponSlot = "MH",
      note = "MH: +8 Weapon Dmg (30m)", icon = "Interface\\Icons\\INV_Stone_SharpeningStone_05" },
    { key = "mh_dense_weight", name = "Dense Weightstone", kind = "slot", slot = "mh_temp", acquisition = "ah", defaultTarget = 6, itemID = 12643, weaponSlot = "MH",
      note = "MH: +8 Blunt Dmg (30m)", icon = "Interface\\Icons\\INV_Stone_WeightStone_05" },
    { key = "mh_inst_poison", name = "Instant Poison VI", kind = "slot", slot = "mh_temp", acquisition = "vendor", vendorInfo = "Rogue Poison Vendor / Craft", defaultTarget = 10, itemID = 8928, weaponSlot = "MH",
      note = "MH: Rogue Instant Poison", icon = "Interface\\Icons\\Ability_Poisons" },
    { key = "mh_deadly_poison", name = "Deadly Poison V", kind = "slot", slot = "mh_temp", acquisition = "vendor", vendorInfo = "Rogue Poison Vendor / Craft", defaultTarget = 10, itemID = 20844, weaponSlot = "MH",
      note = "MH: Rogue Deadly Poison", icon = "Interface\\Icons\\Ability_Rogue_DualWeild" },

    { key = "oh_elem_stone", name = "Elemental Sharpening Stone", label = "Elemental Sharpening Stone (OH)", kind = "slot", slot = "oh_temp", acquisition = "ah", defaultTarget = 6, itemID = 18262, weaponSlot = "OH",
      note = "OH: +2% Crit (30m)", icon = "Interface\\Icons\\INV_Stone_02" },
    { key = "oh_dense_stone", name = "Dense Sharpening Stone", label = "Dense Sharpening Stone (OH)", kind = "slot", slot = "oh_temp", acquisition = "ah", defaultTarget = 6, itemID = 12404, weaponSlot = "OH",
      note = "OH: +8 Weapon Dmg (30m)", icon = "Interface\\Icons\\INV_Stone_SharpeningStone_05" },
    { key = "oh_dense_weight", name = "Dense Weightstone", label = "Dense Weightstone (OH)", kind = "slot", slot = "oh_temp", acquisition = "ah", defaultTarget = 6, itemID = 12643, weaponSlot = "OH",
      note = "OH: +8 Blunt Dmg (30m)", icon = "Interface\\Icons\\INV_Stone_WeightStone_05" },
    { key = "oh_inst_poison", name = "Instant Poison VI", label = "Instant Poison VI (OH)", kind = "slot", slot = "oh_temp", acquisition = "vendor", vendorInfo = "Rogue Poison Vendor / Craft", defaultTarget = 10, itemID = 8928, weaponSlot = "OH",
      note = "OH: Rogue Instant Poison", icon = "Interface\\Icons\\Ability_Poisons" },
    { key = "oh_deadly_poison", name = "Deadly Poison V", label = "Deadly Poison V (OH)", kind = "slot", slot = "oh_temp", acquisition = "vendor", vendorInfo = "Rogue Poison Vendor / Craft", defaultTarget = 10, itemID = 20844, weaponSlot = "OH",
      note = "OH: Rogue Deadly Poison", icon = "Interface\\Icons\\Ability_Rogue_DualWeild" },

    -- MULTI-SELECT: STACKABLE EXTRAS, PET BUFFS & COMBAT POTS
    { key = "extra_chili", name = "Dragonbreath Chili", kind = "combat", acquisition = "ah", defaultTarget = 10, itemID = 12217,
      buffs = { "Dragonbreath Chili" }, note = "Fire Proc (stacks w/ Well Fed!)", icon = "Interface\\Icons\\INV_Misc_Food_17" },
    { key = "extra_arthas", name = "Gift of Arthas", kind = "combat", acquisition = "ah", defaultTarget = 5, itemID = 9088,
      buffs = { "Gift of Arthas" }, note = "+10 Shadow Res & +8 Phys Dmg Debuff", icon = "Interface\\Icons\\INV_Potion_28" },
    { key = "pet_juju_power", name = "Juju Power", label = "Pet: Juju Power (+30 Str)", kind = "combat", targetUnit = "pet", acquisition = "turnin", defaultTarget = 6, itemID = 12451,
      turnin = { npc = "Witch Doctor Mau'ari (Winterspring)", yield = 3, mats = { { name = "Winterfall E'ko", qty = 3, itemID = 12431 } } },
      buffs = { "Juju Power" }, note = "Cast on Pet (+30 Str, 30m)", icon = "Interface\\Icons\\INV_Misc_MonsterScales_11" },
    { key = "pet_juju_might", name = "Juju Might", label = "Pet: Juju Might (+40 AP)", kind = "combat", targetUnit = "pet", acquisition = "turnin", defaultTarget = 12, itemID = 12460,
      turnin = { npc = "Witch Doctor Mau'ari (Winterspring)", yield = 3, mats = { { name = "Frostmaul E'ko", qty = 3, itemID = 12436 } } },
      buffs = { "Juju Might" }, note = "Cast on Pet (+40 AP, 10m)", icon = "Interface\\Icons\\INV_Misc_MonsterScales_07" },
    { key = "pet_juju_flurry", name = "Juju Flurry", label = "Pet: Juju Flurry (+3% Haste)", kind = "combat", targetUnit = "pet", acquisition = "turnin", defaultTarget = 10, itemID = 12450,
      turnin = { npc = "Witch Doctor Mau'ari (Winterspring)", yield = 3, mats = { { name = "Frostsaber E'ko", qty = 3, itemID = 12430 } } },
      buffs = { "Juju Flurry" }, note = "Cast on Pet (+3% Attack Speed)", icon = "Interface\\Icons\\INV_Misc_MonsterScales_17" },
    { key = "pot_mmana", name = "Major Mana Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 20, itemID = 13444, note = "Combat Mana Restore", icon = "Interface\\Icons\\INV_Potion_76" },
    { key = "pot_gmana", name = "Greater Mana Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 15, itemID = 6149, note = "Budget / Solo Farm Mana Restore", icon = "Interface\\Icons\\INV_Potion_73" },
    { key = "pot_mheal", name = "Major Healing Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, itemID = 13446, note = "Combat Health Restore", icon = "Interface\\Icons\\INV_Potion_54" },
    { key = "pot_mrejuv", name = "Major Rejuvenation Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 18253, note = "Health & Mana Restore", icon = "Interface\\Icons\\INV_Potion_47" },
    { key = "pot_darkrune", name = "Dark Rune", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, itemID = 20520, note = "Mana Restore (Rune CD)", icon = "Interface\\Icons\\Spell_Shadow_SealOfKings" },
    { key = "pot_demrune", name = "Demonic Rune", kind = "combat", bagOnly = true, acquisition = "farm", defaultTarget = 10, itemID = 12662, note = "BoP Mana Rune (Felwood/Azshara)", icon = "Interface\\Icons\\INV_Misc_Rune_04" },
    { key = "pot_frenzy", name = "Major Frenzy Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, note = "+80 AP for 30s", icon = "Interface\\Icons\\INV_Potion_34" },
    { key = "pot_spellblast", name = "Major Spellblasting Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, note = "+47 Spell Dmg for 30s", icon = "Interface\\Icons\\INV_Potion_75" },
    { key = "pot_mender", name = "Major Mender's Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, note = "+88 Healing for 30s", icon = "Interface\\Icons\\INV_Potion_72" },
    { key = "pot_mrage", name = "Mighty Rage Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, itemID = 13442, note = "Rage & +60 Str (20s)", icon = "Interface\\Icons\\INV_Potion_41" },
    { key = "pot_stoneshield", name = "Greater Stoneshield Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, itemID = 13455, note = "+2,000 Armor (2m)", icon = "Interface\\Icons\\INV_Potion_69" },
    { key = "pot_lip", name = "Limited Invulnerability Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 3, itemID = 3387, note = "6s Physical Immunity", icon = "Interface\\Icons\\INV_Potion_62" },
    { key = "pot_fap", name = "Free Action Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 3, itemID = 5634, note = "30s Stun/Snare Immune", icon = "Interface\\Icons\\INV_Potion_04" },
    { key = "pot_restor", name = "Restorative Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 9030, note = "Periodic Self-Dispel", icon = "Interface\\Icons\\INV_Potion_01" },
    { key = "pot_gfpp", name = "Greater Fire Protection Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 13457, note = "Onyxia Fire Absorb", icon = "Interface\\Icons\\INV_Potion_24" },
    { key = "pot_gnpp", name = "Greater Nature Protection Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 13458, note = "Hyjal Nature Absorb", icon = "Interface\\Icons\\INV_Potion_22" },
    { key = "pot_gspp", name = "Greater Shadow Protection Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 13459, note = "Hyjal Shadow Absorb", icon = "Interface\\Icons\\INV_Potion_23" },
    { key = "pot_gapp", name = "Greater Arcane Protection Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 13461, note = "Arcane Absorb", icon = "Interface\\Icons\\INV_Potion_83" },
    { key = "pot_gfrpp", name = "Greater Frost Protection Potion", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 13456, note = "Frost Absorb", icon = "Interface\\Icons\\INV_Potion_20" },
    { key = "pot_elempurge", name = "Potion of Elemental Purging", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, note = "+105 SP vs Elementals (5m)", icon = "Interface\\Icons\\INV_Potion_82" },
    { key = "pot_sapper", name = "Goblin Sapper Charge", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 5, itemID = 10646, note = "Engineering AoE Burst", icon = "Interface\\Icons\\Spell_Fire_SelfDestruct" },
    { key = "pot_thistle", name = "Thistle Tea", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 10, itemID = 7676, note = "Rogue +100 Energy", icon = "Interface\\Icons\\INV_Drink_Milk_05" },
    { key = "reag_candle", name = "Sacred Candle", kind = "combat", bagOnly = true, acquisition = "vendor", vendorInfo = "Reagent Vendor (10s each)", defaultTarget = 40, itemID = 17029, note = "Priest Prayer Reagent", icon = "Interface\\Icons\\INV_Misc_Candle_02" },
    { key = "ammo_thorium_arrow", name = "Thorium Headed Arrow", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 2000, itemID = 18042, note = "Hunter Raid Arrows", icon = "Interface\\Icons\\INV_Ammo_Arrow_02" },
    { key = "ammo_thorium_shell", name = "Thorium Shells", kind = "combat", bagOnly = true, acquisition = "ah", defaultTarget = 2000, itemID = 15997, note = "Hunter Raid Bullets", icon = "Interface\\Icons\\INV_Ammo_Bullet_03" },
}

FP.CATALOG_BY_KEY = {}
FP.ITEMS_BY_SLOT = {}
for _, item in ipairs(FP.CATALOG) do
    FP.CATALOG_BY_KEY[item.key] = item
    if item.kind == "slot" and item.slot then
        FP.ITEMS_BY_SLOT[item.slot] = FP.ITEMS_BY_SLOT[item.slot] or {}
        table.insert(FP.ITEMS_BY_SLOT[item.slot], item)
    end
end

FP.CLASSES = {
    { id = "PRIEST",  label = "Priest",  specs = { { id = "holy", label = "Holy" }, { id = "disc", label = "Discipline" }, { id = "shadow", label = "Shadow" } } },
    { id = "HUNTER",  label = "Hunter",  specs = { { id = "bm", label = "Beast Mastery" }, { id = "mm", label = "Marksmanship" }, { id = "surv", label = "Survival" }, { id = "tribute", label = "DM Tribute Run (Farm)", noTier = true } } },
    { id = "WARRIOR", label = "Warrior", specs = { { id = "fury", label = "Fury" }, { id = "arms", label = "Arms" }, { id = "prot", label = "Protection" } } },
    { id = "ROGUE",   label = "Rogue",   specs = { { id = "combat", label = "Combat" }, { id = "assass", label = "Assassination" }, { id = "sub", label = "Subtlety" } } },
    { id = "MAGE",    label = "Mage",    specs = { { id = "fire", label = "Fire" }, { id = "frost", label = "Frost" }, { id = "arcane", label = "Arcane" } } },
    { id = "WARLOCK", label = "Warlock", specs = { { id = "destro", label = "Destruction" }, { id = "affl", label = "Affliction" }, { id = "demo", label = "Demonology" } } },
    { id = "PALADIN", label = "Paladin", specs = { { id = "holy", label = "Holy" }, { id = "prot", label = "Protection" }, { id = "ret", label = "Retribution" } } },
    { id = "DRUID",   label = "Druid",   specs = { { id = "resto", label = "Restoration" }, { id = "feral", label = "Feral (Cat/Bear)" }, { id = "bal", label = "Balance" } } },
    { id = "SHAMAN",  label = "Shaman",  specs = { { id = "resto", label = "Restoration" }, { id = "enh", label = "Enhancement" }, { id = "ele", label = "Elemental" } } },
}

local function MakePreset(buffs, slots, combat, sweatySlots, sweatyCombat, opts)
    local p = { buffs = buffs, slots = slots, combat = combat, sweatySlots = sweatySlots or {}, sweatyCombat = sweatyCombat or {} }
    if opts then
        for k, v in pairs(opts) do p[k] = v end
    end
    return p
end

local HEAL_BUFFS   = { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom" }
local CASTER_BUFFS = { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin" }
local MELEE_BUFFS  = { "buff_fort", "buff_motw", "buff_kings", "buff_might", "buff_lotp" }
local HUNTER_BUFFS = { "buff_fort", "buff_ai", "buff_motw", "buff_kings", "buff_might", "buff_wisdom", "buff_trueshot", "buff_hawk" }
local TANK_BUFFS   = { "buff_fort", "buff_motw", "buff_kings", "buff_might", "buff_thorns" }

-- Phase 1 Verified Presets (Lesser Mana Oil for healers, Wizard Oil for casters, no Battle Shout, Shaman imbues in buffs)
FP.SPEC_PRESETS = {
    PRIEST_holy = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_innerfire" },
        { flask = "flask_wisdom", healing = "elix_gcleric", mp5 = "elix_gmageblood", hp_max = "elix_gfort", food = "food_sagetea", mh_temp = "mh_lmana" },
        { pot_mmana = 20, pot_darkrune = 10, pot_gfpp = 5, pot_lip = 2, reag_candle = 40 },
        { spi_crit = "elix_sages", alcohol = "alc_kreeg", blasted = "bl_gizzard" },
        { pot_mender = 10, pot_gnpp = 5, pot_gspp = 5 }
    ),
    PRIEST_disc = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_innerfire" },
        { flask = "flask_wisdom", healing = "elix_gcleric", mp5 = "elix_gmageblood", hp_max = "elix_gfort", food = "food_sagetea", mh_temp = "mh_lmana" },
        { pot_mmana = 20, pot_darkrune = 10, pot_gfpp = 5, pot_lip = 2, reag_candle = 40 },
        { int_crit = "elix_owl", alcohol = "alc_kreeg", blasted = "bl_cerebral" },
        { pot_mender = 10, pot_gnpp = 5, pot_gspp = 5 }
    ),
    PRIEST_shadow = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_innerfire", "buff_moonkin" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_shadow", mp5 = "elix_gmageblood", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_mmana = 15, pot_darkrune = 10, pot_spellblast = 10, pot_gfpp = 5, reag_candle = 40 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5, pot_gspp = 5 }
    ),
    HUNTER_bm = MakePreset(
        HUNTER_BUFFS,
        { flask = "flask_nat_agg", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_gfort", food = "food_squid" },
        { pot_mmana = 15, pot_frenzy = 10, pot_darkrune = 5, pot_gfpp = 5, ammo_thorium_arrow = 2000 },
        { alcohol = "alc_rumsey", blasted = "bl_scorpok" },
        { pet_juju_power = 6, pet_juju_might = 12, pet_juju_flurry = 10, pot_sapper = 5, pot_lip = 2 }
    ),
    HUNTER_mm = MakePreset(
        HUNTER_BUFFS,
        { flask = "flask_nat_agg", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_gfort", food = "food_squid" },
        { pot_mmana = 15, pot_frenzy = 10, pot_darkrune = 5, pot_gfpp = 5, ammo_thorium_arrow = 2000 },
        { alcohol = "alc_rumsey", blasted = "bl_scorpok" },
        { pet_juju_power = 6, pet_juju_might = 12, pot_sapper = 5, pot_lip = 2 }
    ),
    HUNTER_surv = MakePreset(
        HUNTER_BUFFS,
        { flask = "flask_nat_agg", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_gfort", food = "food_swiftstrike" },
        { pot_mmana = 15, pot_frenzy = 10, pot_darkrune = 5, pot_gfpp = 5, ammo_thorium_arrow = 2000 },
        { str = "juju_power", alcohol = "alc_rumsey", blasted = "bl_scorpok" },
        { pet_juju_power = 6, pet_juju_might = 12, extra_chili = 10, pot_sapper = 5 }
    ),
    HUNTER_tribute = MakePreset(
        { "buff_hawk" },
        { agi = "elix_mongoose", mp5 = "elix_gmageblood", spi_crit = "elix_sages", mh_temp = "mh_lmana", alcohol = "alc_kreeg" },
        { pot_gmana = 15 },
        {},
        {},
        {
            isSolo = true,
            noTier = true,
            slotTargets = {
                elix_mongoose = 5,
                elix_gmageblood = 5,
                elix_sages = 5,
                mh_lmana = 4,
                alc_kreeg = 10,
            },
            raidComp = {
                fort = false, spirit = false, ai = false, motw = false,
                kings = false, might = false, wisdom = false,
                trueshot = false, shaman = false, imp = false,
            },
        }
    ),
    WARRIOR_fury = MakePreset(
        MELEE_BUFFS,
        { flask = "flask_nat_prec", str = "juju_power", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_gfort", food = "food_stagsteak", mh_temp = "mh_elem_stone", oh_temp = "oh_elem_stone" },
        { pot_mrage = 10, pot_frenzy = 10, pot_mheal = 5, pot_lip = 3, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_roids" },
        { extra_chili = 10, pot_sapper = 5, pot_fap = 3 }
    ),
    WARRIOR_arms = MakePreset(
        MELEE_BUFFS,
        { flask = "flask_nat_agg", str = "elix_grizzly", agi = "elix_gagi", ap = "juju_might", hp_max = "elix_gfort", food = "food_stagsteak", mh_temp = "mh_elem_stone" },
        { pot_mrage = 10, pot_frenzy = 10, pot_mheal = 5, pot_lip = 3, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_roids" },
        { extra_chili = 10, pot_sapper = 5, pot_fap = 3 }
    ),
    WARRIOR_prot = MakePreset(
        TANK_BUFFS,
        { flask = "flask_titans", str = "juju_power", agi = "elix_mongoose", ap = "elix_dfirewater", hp_max = "elix_phalanx", food = "food_turtlestew", mh_temp = "mh_elem_stone" },
        { pot_stoneshield = 10, pot_mheal = 10, pot_mrage = 5, pot_gfpp = 5, pot_fap = 3 },
        { hp5 = "elix_troll", alcohol = "alc_rumsey", blasted = "bl_lung" },
        { extra_arthas = 5, extra_chili = 10, pot_sapper = 5, pot_gnpp = 5, pot_gspp = 5 }
    ),
    ROGUE_combat = MakePreset(
        MELEE_BUFFS,
        { flask = "flask_nat_agg", str = "juju_power", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_gfort", food = "food_squid", mh_temp = "mh_inst_poison", oh_temp = "oh_elem_stone" },
        { pot_frenzy = 10, pot_thistle = 10, pot_mheal = 5, pot_lip = 3, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_scorpok" },
        { extra_chili = 10, pot_sapper = 5, pot_fap = 3 }
    ),
    ROGUE_assass = MakePreset(
        MELEE_BUFFS,
        { flask = "flask_nat_agg", str = "juju_power", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_gfort", food = "food_squid", mh_temp = "mh_deadly_poison", oh_temp = "oh_inst_poison" },
        { pot_frenzy = 10, pot_thistle = 10, pot_mheal = 5, pot_lip = 3, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_scorpok" },
        { extra_chili = 10, pot_sapper = 5 }
    ),
    ROGUE_sub = MakePreset(
        MELEE_BUFFS,
        { flask = "flask_nat_agg", str = "juju_power", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_gfort", food = "food_squid", mh_temp = "mh_inst_poison", oh_temp = "oh_elem_stone" },
        { pot_frenzy = 10, pot_thistle = 10, pot_mheal = 5, pot_lip = 3, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_scorpok" },
        { extra_chili = 10, pot_sapper = 5 }
    ),
    MAGE_fire = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin", "buff_magearmor" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_gfire", mp5 = "elix_gmageblood", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_mmana = 15, pot_spellblast = 10, pot_darkrune = 5, pot_gfpp = 5, pot_lip = 2 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5, pot_elempurge = 5 }
    ),
    MAGE_frost = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin", "buff_magearmor" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_frost", mp5 = "elix_gmageblood", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_mmana = 15, pot_spellblast = 10, pot_darkrune = 5, pot_gfpp = 5, pot_lip = 2 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5, pot_elempurge = 5 }
    ),
    MAGE_arcane = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin", "buff_magearmor" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", mp5 = "elix_gmageblood", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_mmana = 20, pot_spellblast = 10, pot_darkrune = 10, pot_gfpp = 5, pot_lip = 2 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5 }
    ),
    WARLOCK_destro = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin", "buff_demonarmor" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_shadow", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_spellblast = 10, pot_mmana = 10, pot_mheal = 5, pot_gfpp = 5, pot_lip = 2 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5, pot_elempurge = 5 }
    ),
    WARLOCK_affl = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin", "buff_demonarmor" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_shadow", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_spellblast = 10, pot_mmana = 10, pot_mheal = 5, pot_gfpp = 5, pot_lip = 2 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5 }
    ),
    WARLOCK_demo = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin", "buff_demonarmor" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_shadow", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_spellblast = 10, pot_mmana = 10, pot_mheal = 5, pot_gfpp = 5 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pet_juju_power = 6, pet_juju_might = 12, pot_sapper = 5 }
    ),
    PALADIN_holy = MakePreset(
        HEAL_BUFFS,
        { flask = "flask_wisdom", healing = "elix_gcleric", mp5 = "elix_gmageblood", int_crit = "elix_owl", hp_max = "elix_gfort", food = "food_sagetea", mh_temp = "mh_lmana" },
        { pot_mmana = 20, pot_darkrune = 10, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_mender = 10, pot_gnpp = 5, pot_gspp = 5 }
    ),
    PALADIN_prot = MakePreset(
        { "buff_fort", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_thorns", "buff_rfury" },
        { flask = "flask_titans", sp_gen = "elix_garcane", sp_school = "elix_holy", mp5 = "elix_gmageblood", hp_max = "elix_phalanx", food = "food_turtlestew", mh_temp = "mh_wiz" },
        { pot_stoneshield = 10, pot_mmana = 15, pot_darkrune = 5, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_lung" },
        { extra_chili = 10, extra_arthas = 5, pot_sapper = 5 }
    ),
    PALADIN_ret = MakePreset(
        { "buff_fort", "buff_ai", "buff_motw", "buff_kings", "buff_might", "buff_wisdom", "buff_lotp" },
        { flask = "flask_nat_agg", str = "elix_grizzly", sp_gen = "elix_garcane", sp_school = "elix_holy", ap = "juju_might", food = "food_stagsteak", mh_temp = "mh_elem_stone" },
        { pot_frenzy = 10, pot_mmana = 10, pot_darkrune = 5, pot_gfpp = 5 },
        { mp5 = "elix_gmageblood", alcohol = "alc_rumsey", blasted = "bl_roids" },
        { extra_chili = 10, pot_sapper = 5 }
    ),
    DRUID_resto = MakePreset(
        HEAL_BUFFS,
        { flask = "flask_wisdom", healing = "elix_gcleric", mp5 = "elix_gmageblood", hp_max = "elix_gfort", food = "food_sagetea", mh_temp = "mh_lmana" },
        { pot_mmana = 20, pot_darkrune = 10, pot_gfpp = 5 },
        { spi_crit = "elix_sages", alcohol = "alc_kreeg", blasted = "bl_gizzard" },
        { pot_mender = 10, pot_gnpp = 5, pot_gspp = 5 }
    ),
    DRUID_feral = MakePreset(
        { "buff_fort", "buff_motw", "buff_kings", "buff_might", "buff_lotp" },
        { flask = "flask_nat_agg", str = "juju_power", agi = "elix_mongoose", ap = "juju_might", hp_max = "elix_phalanx", food = "food_squid" },
        { pot_frenzy = 10, pot_darkrune = 10, pot_mmana = 10, pot_stoneshield = 5, pot_gfpp = 5 },
        { alcohol = "alc_rumsey", blasted = "bl_roids" },
        { extra_chili = 10, pot_sapper = 5 }
    ),
    DRUID_bal = MakePreset(
        CASTER_BUFFS,
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_nature", mp5 = "elix_gmageblood", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_mmana = 15, pot_spellblast = 10, pot_darkrune = 10, pot_gfpp = 5 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5 }
    ),
    SHAMAN_resto = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "sham_el" },
        { flask = "flask_wisdom", healing = "elix_gcleric", mp5 = "elix_gmageblood", hp_max = "elix_gfort", food = "food_sagetea", mh_temp = "mh_lmana" },
        { pot_mmana = 20, pot_darkrune = 10, pot_gfpp = 5 },
        { int_crit = "elix_owl", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_mender = 10, pot_gnpp = 5, pot_gspp = 5 }
    ),
    SHAMAN_enh = MakePreset(
        { "buff_fort", "buff_ai", "buff_motw", "buff_kings", "buff_might", "buff_wisdom", "buff_lotp", "sham_wf" },
        { flask = "flask_nat_agg", str = "juju_power", agi = "elix_mongoose", ap = "juju_might", food = "food_stagsteak", mh_temp = "mh_elem_stone" },
        { pot_frenzy = 10, pot_mmana = 10, pot_darkrune = 5, pot_gfpp = 5 },
        { sp_gen = "elix_garcane", alcohol = "alc_rumsey", blasted = "bl_roids" },
        { extra_chili = 10, pot_sapper = 5 }
    ),
    SHAMAN_ele = MakePreset(
        { "buff_fort", "buff_spirit", "buff_ai", "buff_motw", "buff_kings", "buff_wisdom", "buff_moonkin", "sham_ft" },
        { flask = "flask_supreme", sp_gen = "elix_garcane", sp_school = "elix_nature", mp5 = "elix_gmageblood", int_crit = "elix_owl", food = "food_lobsterstew", mh_temp = "mh_wiz" },
        { pot_mmana = 15, pot_spellblast = 10, pot_darkrune = 10, pot_gfpp = 5 },
        { hp_max = "elix_gfort", alcohol = "alc_rumsey", blasted = "bl_cerebral" },
        { pot_sapper = 5 }
    ),
}


-- Strict Missing Raid Buff Replacement Recommendations (WoW: Forever Live Rules)
-- RULE: Only list consumables that DO NOT STACK with the missing raid buff (so you would NOT already use them
-- while the raid buff is active) and do NOT force dropping an optimal slot (like Well Fed food or Greater Fortitude).
-- Raid buffs whose related consumables stack regardless (Wisdom, Kings, Might, MotW, Trueshot, Shaman Totems, Imp)
-- intentionally have NO replacement prompts so unchecking them never nags you to buy things you'd use anyway.
FP.COMP_COVERS = {
    ai = {
        label = "Arcane Intellect",
        note = "Non-stacking Int covers unlocked:",
        -- Already satisfied if player has any Int-granting elixir/juju/scroll slotted (Owl, Cunning, Juju Guile, Greater Int, Scroll Int IV)
        satisfiedBy = { "elix_owl", "elix_cunning", "juju_guile", "elix_gint", "scroll_int" },
        covers = {
            { slot = "int_crit", key = "juju_guile", btn = "Juju Guile (+30)" },
            { slot = "int_crit", key = "elix_owl",   btn = "Elixir of Owl",    skipIfHasCrit2 = true },
            { slot = "int_crit", key = "elix_gint",  btn = "Greater Int (+25)" },
            { slot = "int_crit", key = "scroll_int", btn = "Scroll Int IV" },
        },
    },
    spirit = {
        label = "Divine Spirit",
        note = "Non-stacking Spirit covers unlocked:",
        satisfiedBy = { "elix_whale", "elix_sages", "elix_gspi", "scroll_spi" },
        covers = {
            { slot = "spi_crit", key = "elix_whale", btn = "Elixir of Whale",  skipIfHasCrit2 = true },
            { slot = "spi_crit", key = "elix_sages", btn = "Elixir of Sages",  skipIfHasCrit2 = true },
            { slot = "spi_crit", key = "elix_gspi",  btn = "Greater Spi (+18)" },
            { slot = "spi_crit", key = "scroll_spi", btn = "Scroll Spi IV" },
        },
    },
    fort = {
        label = "Power Word: Fortitude",
        note = "Non-stacking Stamina cover (stacks w/ Greater Fort):",
        satisfiedBy = { "scroll_sta" },
        covers = {
            { slot = "sta_cover", key = "scroll_sta", btn = "Scroll Sta IV (+16)" },
        },
    },
}
