local addonName, FP = ...

local DEFAULT_BAR_LAYOUT = {
    flow         = "horizontal",
    iconsPerLine = 10,
    growX        = "right",
    growY        = "down",
    iconSize     = 40,
    hudScale     = 1.0,
    padding      = 6,
    alpha        = 1.0,
    zoomIcons    = true,
    sortMode     = "category",
    borderStyle  = "crest",
}

local DEFAULT_STOCK_LAYOUT = {
    flow         = "horizontal",
    iconsPerLine = 8,
    growX        = "right",
    growY        = "down",
    iconSize     = 34,
    hudScale     = 1.0,
    padding      = 4,
    alpha        = 1.0,
    zoomIcons    = true,
    sortMode     = "urgency",
    borderStyle  = "crest",
}

local DEFAULT_CHAR_SETTINGS = {
    dbVersion        = 25,
    selectedClass    = nil,
    selectedSpec     = nil,
    presetTier       = "standard",
    activeProfile    = nil,
    activePresetKey  = nil,
    lastPresetWasSolo = false,
    profileDirty     = false,
    savedProfiles    = {},
    presetOverrides  = {},
    hudEnabled       = true,
    hudLocked        = false,
    hudMode          = "always",
    hudPos           = { point = "CENTER", relPoint = "CENTER", x = 0, y = -170 },
    stockPos         = { point = "CENTER", relPoint = "CENTER", x = 0, y = -230 },
    lowTimerMinutes  = 5,
    showLowStockHUD  = true,
    showLauncher         = true,
    buttonMode           = "minimap", -- "minimap" | "floating" | "hidden"
    floatingButtonLocked = false,
    floatingButtonSize   = 38,
    minimap              = { hide = false, minimapPos = 220, lock = false },
    launcherPos          = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -220, y = -160 },
    listPrefix       = "ForeverPrep",
    ahMode           = "smart",
    ahOverrides      = {},
    raidComp         = {
        fort = true, spirit = true, ai = true, motw = true,
        kings = true, might = true, wisdom = true,
        trueshot = true, shaman = false, imp = false,
    },
    buffEnabled      = {},
    slotChoices      = {},
    combatEnabled    = {},
    targets          = {},
    customItems      = {},
    layout           = {
        splitLowStock = false,
        main          = DEFAULT_BAR_LAYOUT,
        stock         = DEFAULT_STOCK_LAYOUT,
    },
    initialized      = false,
}

FP.bagCounts    = {}
FP.bagIcons     = {}
FP.bagItemIDs   = {}
FP.playerAuras  = {}
FP.petAuras     = {}
FP.weaponEnch   = { mh = false, mhSec = 0, oh = false, ohSec = 0 }
FP.testMode     = false
FP.pendingHUDRefresh = false

local function DeepCopy(src)
    if type(src) ~= "table" then return src end
    local out = {}
    for k, v in pairs(src) do
        out[k] = DeepCopy(v)
    end
    return out
end

local function CopyDefaults(src, dst)
    if type(dst) ~= "table" then dst = {} end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

local function MigrateDB(db)
    if not db then return end
    if db.layout and db.layout.main == nil then
        local legacyKeys = { "flow", "iconsPerLine", "growX", "growY", "iconSize", "hudScale", "padding", "alpha", "zoomIcons", "sortMode" }
        db.layout.main = {}
        for _, k in ipairs(legacyKeys) do
            if db.layout[k] ~= nil then
                db.layout.main[k] = db.layout[k]
                db.layout[k] = nil
            end
        end
    end
    if db.slotChoices then
        if db.slotChoices.mh_temp == "mh_bmana" then db.slotChoices.mh_temp = "mh_lmana" end
        if db.slotChoices.mh_temp == "mh_bwiz" then db.slotChoices.mh_temp = "mh_wiz" end
        if db.slotChoices.hp_max == "scroll_sta" then db.slotChoices.sta_cover = "scroll_sta"; db.slotChoices.hp_max = nil end
        if db.slotChoices.sham_imbue then
            db.buffEnabled = db.buffEnabled or {}
            db.buffEnabled[db.slotChoices.sham_imbue] = true
            db.slotChoices.sham_imbue = nil
        end
    end
    if db.buffEnabled then db.buffEnabled.buff_bshout = nil end
    if db.raidComp then db.raidComp.bshout = nil end
    db.campEnabled = nil
    -- v2.4.0 migration: upgrade legacy floating launcher flag into 3-mode collectable minimap / floating / hidden button
    if (db.dbVersion or 0) < 25 then
        if db.buttonMode == nil then
            if db.showLauncher == false then
                db.buttonMode = "hidden"
            else
                db.buttonMode = "minimap"
            end
        end
        db.minimap = db.minimap or { hide = false, minimapPos = 220, lock = false }
        db.minimap.hide = (db.buttonMode ~= "minimap")
    end
end

function FP.MarkProfileDirty()
    if ForeverPrepCharDB and (ForeverPrepCharDB.activeProfile or ForeverPrepCharDB.activePresetKey) then
        ForeverPrepCharDB.profileDirty = true
    end
end

-- ==================== SAVED SITUATION PROFILES ====================
function FP.GetSortedProfileNames()
    local names = {}
    if ForeverPrepCharDB and ForeverPrepCharDB.savedProfiles then
        for name in pairs(ForeverPrepCharDB.savedProfiles) do
            table.insert(names, name)
        end
        table.sort(names)
    end
    return names
end

function FP.GetPresetOverrideKey(classId, specId, tier)
    local baseKey = tostring(classId) .. "_" .. tostring(specId)
    local stock = FP.SPEC_PRESETS and FP.SPEC_PRESETS[baseKey]
    if stock and stock.noTier then
        return baseKey
    end
    tier = (tier == "sweaty") and "sweaty" or "standard"
    return baseKey .. "_" .. tier
end

function FP.GetPresetDisplayLabel(classId, specId, tier)
    local cLabel, sLabel, noTier = tostring(classId), tostring(specId), false
    for _, c in ipairs(FP.CLASSES or {}) do
        if c.id == classId then
            cLabel = c.label
            for _, s in ipairs(c.specs) do
                if s.id == specId then sLabel = s.label; noTier = s.noTier == true; break end
            end
            break
        end
    end
    if noTier then
        return cLabel .. ": " .. sLabel
    end
    local tLabel = (tier == "sweaty") and "Sweaty" or "Standard"
    return cLabel .. ": " .. sLabel .. " (" .. tLabel .. ")"
end

function FP.HasPresetOverride(classId, specId, tier)
    if not ForeverPrepCharDB or not ForeverPrepCharDB.presetOverrides then return false end
    local k = FP.GetPresetOverrideKey(classId, specId, tier)
    return ForeverPrepCharDB.presetOverrides[k] ~= nil
end

function FP.GetSortedPresetOverrideKeys()
    local out = {}
    if ForeverPrepCharDB and ForeverPrepCharDB.presetOverrides then
        for k in pairs(ForeverPrepCharDB.presetOverrides) do
            table.insert(out, k)
        end
        table.sort(out)
    end
    return out
end

local function CaptureCurrentSnapshot()
    return {
        selectedClass = ForeverPrepCharDB.selectedClass,
        selectedSpec  = ForeverPrepCharDB.selectedSpec,
        presetTier    = ForeverPrepCharDB.presetTier,
        raidComp      = DeepCopy(ForeverPrepCharDB.raidComp),
        buffEnabled   = DeepCopy(ForeverPrepCharDB.buffEnabled),
        slotChoices   = DeepCopy(ForeverPrepCharDB.slotChoices),
        combatEnabled = DeepCopy(ForeverPrepCharDB.combatEnabled),
        targets       = DeepCopy(ForeverPrepCharDB.targets),
        ahMode        = ForeverPrepCharDB.ahMode,
        ahOverrides   = DeepCopy(ForeverPrepCharDB.ahOverrides),
        savedAt       = time(),
    }
end

local function RestoreSnapshot(snap)
    ForeverPrepCharDB.selectedClass = snap.selectedClass or ForeverPrepCharDB.selectedClass
    ForeverPrepCharDB.selectedSpec  = snap.selectedSpec or ForeverPrepCharDB.selectedSpec
    ForeverPrepCharDB.presetTier    = snap.presetTier or "standard"
    ForeverPrepCharDB.raidComp      = CopyDefaults(DEFAULT_CHAR_SETTINGS.raidComp, DeepCopy(snap.raidComp or {}))
    ForeverPrepCharDB.buffEnabled   = DeepCopy(snap.buffEnabled or {})
    ForeverPrepCharDB.slotChoices   = DeepCopy(snap.slotChoices or {})
    ForeverPrepCharDB.combatEnabled = DeepCopy(snap.combatEnabled or {})
    ForeverPrepCharDB.targets       = DeepCopy(snap.targets or {})
    ForeverPrepCharDB.ahMode        = snap.ahMode or "smart"
    ForeverPrepCharDB.ahOverrides   = DeepCopy(snap.ahOverrides or {})
    local stock = FP.SPEC_PRESETS and FP.SPEC_PRESETS[tostring(ForeverPrepCharDB.selectedClass) .. "_" .. tostring(ForeverPrepCharDB.selectedSpec)]
    ForeverPrepCharDB.lastPresetWasSolo = (stock and stock.isSolo == true) or false
end

function FP.SaveProfile(name)
    if not ForeverPrepCharDB then return false end
    name = strtrim(name or "")
    if name == "" then
        FP.Print("|cffff6b6bEnter a profile name first.|r")
        return false
    end
    ForeverPrepCharDB.savedProfiles = ForeverPrepCharDB.savedProfiles or {}
    ForeverPrepCharDB.savedProfiles[name] = CaptureCurrentSnapshot()
    ForeverPrepCharDB.activeProfile = name
    ForeverPrepCharDB.activePresetKey = nil
    ForeverPrepCharDB.profileDirty = false
    FP.Print("Saved custom profile: |cff6ee7b7" .. name .. "|r (stored in SavedVariables, safe across addon updates).")
    if FP.RefreshUI then FP.RefreshUI() end
    return true
end

-- Save/update current amounts, slots, buffs & raid comp directly to a stock preset's character-local override
function FP.SaveCurrentToPreset(classId, specId, tier)
    if not ForeverPrepCharDB then return false end
    classId = classId or ForeverPrepCharDB.selectedClass
    specId  = specId  or ForeverPrepCharDB.selectedSpec
    tier    = tier    or ForeverPrepCharDB.presetTier or "standard"
    if not classId or not specId then
        FP.Print("|cffff6b6bSelect or load a preset first.|r")
        return false
    end

    local overrideKey = FP.GetPresetOverrideKey(classId, specId, tier)
    local snap = CaptureCurrentSnapshot()
    snap.selectedClass = classId
    snap.selectedSpec  = specId
    snap.presetTier    = tier
    snap.label         = FP.GetPresetDisplayLabel(classId, specId, tier)

    ForeverPrepCharDB.presetOverrides = ForeverPrepCharDB.presetOverrides or {}
    ForeverPrepCharDB.presetOverrides[overrideKey] = snap
    ForeverPrepCharDB.activePresetKey = overrideKey
    ForeverPrepCharDB.activeProfile = nil
    ForeverPrepCharDB.profileDirty = false

    FP.Print("Saved your custom updates to preset |cff6ee7b7" .. snap.label .. "|r (preserved across future addon updates).")
    if FP.RefreshUI then FP.RefreshUI() end
    return true
end

function FP.ResetPresetToStock(classId, specId, tier)
    if not ForeverPrepCharDB then return false end
    classId = classId or ForeverPrepCharDB.selectedClass
    specId  = specId  or ForeverPrepCharDB.selectedSpec
    tier    = tier    or ForeverPrepCharDB.presetTier or "standard"
    local overrideKey = FP.GetPresetOverrideKey(classId, specId, tier)
    if ForeverPrepCharDB.presetOverrides then
        ForeverPrepCharDB.presetOverrides[overrideKey] = nil
    end
    FP.Print("Reset |cfffbbf24" .. FP.GetPresetDisplayLabel(classId, specId, tier) .. "|r back to stock defaults.")
    FP.ApplySpecPreset(classId, specId, tier, true)
    return true
end

function FP.LoadPresetOverrideByKey(overrideKey)
    if not ForeverPrepCharDB or not ForeverPrepCharDB.presetOverrides then return false end
    local snap = ForeverPrepCharDB.presetOverrides[overrideKey]
    if not snap then return false end
    RestoreSnapshot(snap)
    ForeverPrepCharDB.activePresetKey = overrideKey
    ForeverPrepCharDB.activeProfile = nil
    ForeverPrepCharDB.profileDirty = false
    FP.Print("Loaded saved preset: |cff6ee7b7" .. (snap.label or overrideKey) .. "|r")
    FP.RefreshAll()
    return true
end

function FP.LoadProfile(name)
    if not ForeverPrepCharDB or not ForeverPrepCharDB.savedProfiles then return false end
    local exactName = name
    if not ForeverPrepCharDB.savedProfiles[exactName] then
        local lowerTarget = string.lower(strtrim(name or ""))
        for k in pairs(ForeverPrepCharDB.savedProfiles) do
            if string.lower(k) == lowerTarget then exactName = k; break end
        end
    end
    local snap = ForeverPrepCharDB.savedProfiles[exactName]
    if not snap then
        FP.Print("|cffff6b6bSaved profile not found:|r " .. tostring(name))
        return false
    end

    RestoreSnapshot(snap)
    ForeverPrepCharDB.activeProfile = exactName
    ForeverPrepCharDB.activePresetKey = nil
    ForeverPrepCharDB.profileDirty  = false

    FP.Print("Loaded saved profile: |cff6ee7b7" .. exactName .. "|r")
    FP.RefreshAll()
    return true
end

function FP.DeleteProfile(name)
    if not ForeverPrepCharDB or not ForeverPrepCharDB.savedProfiles or not name then return false end
    if not ForeverPrepCharDB.savedProfiles[name] then return false end
    ForeverPrepCharDB.savedProfiles[name] = nil
    if ForeverPrepCharDB.activeProfile == name then
        ForeverPrepCharDB.activeProfile = nil
        ForeverPrepCharDB.profileDirty = false
    end
    FP.Print("Deleted profile: |cfffbbf24" .. name .. "|r")
    if FP.RefreshUI then FP.RefreshUI() end
    return true
end

-- ==================== LAYOUT HELPERS ====================
function FP.GetBarLayout(barId)
    if not ForeverPrepCharDB then return DEFAULT_BAR_LAYOUT end
    ForeverPrepCharDB.layout = ForeverPrepCharDB.layout or {}
    if barId == "stock" then
        ForeverPrepCharDB.layout.stock = CopyDefaults(DEFAULT_STOCK_LAYOUT, ForeverPrepCharDB.layout.stock)
        return ForeverPrepCharDB.layout.stock
    end
    ForeverPrepCharDB.layout.main = CopyDefaults(DEFAULT_BAR_LAYOUT, ForeverPrepCharDB.layout.main)
    return ForeverPrepCharDB.layout.main
end

function FP.CopyMainLayoutToStock()
    local main = FP.GetBarLayout("main")
    local stock = FP.GetBarLayout("stock")
    for k, v in pairs(main) do stock[k] = v end
    FP.Print("Copied Main HUD layout settings to Low-Stock Bar.")
    FP.RefreshAll()
end

function FP.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff3ee082[ForeverPrep]|r " .. tostring(msg))
end

function FP.GetSummaryCounts()
    local missingBuffs, shortStock = 0, 0
    if not ForeverPrepCharDB then return 0, 0 end
    for _, e in ipairs(FP.GetActiveTrackedEntries()) do
        local state, _, bag, tgt = FP.EvaluateEntry(e)
        if state == "MISSING" or state == "LOW_TIME" then missingBuffs = missingBuffs + 1 end
        if e.kind ~= "buff" and not e.isBuffOnly and tgt > 0 and bag < tgt then shortStock = shortStock + 1 end
    end
    return missingBuffs, shortStock
end

function FP.SetHUDShown(shown, silent)
    if not ForeverPrepCharDB then return end
    local want = shown and true or false
    ForeverPrepCharDB.hudEnabled = want
    if InCombatLockdown() then
        FP.pendingHUDRefresh = true
        if not silent then
            FP.Print("HUD set to " .. (want and "|cff3ee082SHOWN|r" or "|cfff5a623HIDDEN|r") .. " (will apply as soon as combat ends).")
        end
    else
        if FP.ApplyHUDStateDriver then FP.ApplyHUDStateDriver() end
        if FP.UpdateHUD then FP.UpdateHUD() end
        if not silent then
            if want then
                FP.Print("HUD |cff3ee082SHOWN|r.")
            else
                FP.Print("HUD |cfff5a623HIDDEN|r (type |cffffffff/prep show|r or Right-Click the ForeverPrep icon to restore).")
            end
        end
    end
    if FP.RefreshUI then FP.RefreshUI() end
end

function FP.ToggleHUD()
    if not ForeverPrepCharDB then return end
    FP.SetHUDShown(not ForeverPrepCharDB.hudEnabled)
end

-- Blizzard Addon Compartment callbacks (declared in ForeverPrep.toc)
function ForeverPrep_OnAddonCompartmentClick(_, buttonName)
    if buttonName == "RightButton" then
        FP.ToggleHUD()
    elseif IsShiftKeyDown() and FP.SyncToAuctionator then
        FP.SyncToAuctionator((ForeverPrepCharDB and ForeverPrepCharDB.ahMode) or "smart")
    elseif FP.ToggleUI then
        FP.ToggleUI()
    end
end

function ForeverPrep_OnAddonCompartmentEnter(_, menuButtonFrame)
    if not GameTooltip then return end
    GameTooltip:SetOwner(menuButtonFrame or UIParent, "ANCHOR_LEFT")
    if FP.PopulateLauncherTooltip then
        FP.PopulateLauncherTooltip(GameTooltip)
    else
        GameTooltip:AddLine("|cff3ee082Forever|r|cffe8dec4Prep|r v" .. tostring(FP.VERSION), 1, 1, 1)
        GameTooltip:AddLine("Left-Click: Open Prep & Checklist", 0.91, 0.87, 0.77)
        GameTooltip:AddLine("Right-Click: Show / Hide HUD", 0.89, 0.72, 0.36)
    end
    GameTooltip:Show()
end

function ForeverPrep_OnAddonCompartmentLeave()
    if GameTooltip then GameTooltip:Hide() end
end

function FP.FormatCopper(copper)
    if not copper or type(copper) ~= "number" then return "|cff64748b--|r" end
    copper = math.floor(copper + 0.5)
    local sign = ""
    if copper < 0 then sign = "-"; copper = -copper end
    local g = math.floor(copper / 10000)
    local s = math.floor((copper % 10000) / 100)
    local c = copper % 100
    if g > 0 then return string.format("%s|cffffd700%dg|r |cffc7c7cf%ds|r", sign, g, s)
    elseif s > 0 then return string.format("%s|cffc7c7cf%ds|r |cffeda55f%dc|r", sign, s, c)
    else return string.format("%s|cffeda55f%dc|r", sign, c) end
end

function FP.GetCharKey() return (UnitName("player") or "Unknown") .. "-" .. (GetRealmName() or "Forever") end
function FP.GetPlayerClass() local _, classFile = UnitClass("player"); return classFile or "PRIEST" end

-- ==================== RAID COMP & MISSING BUFF RECOMMENDER ====================
function FP.IsCompAvailable(compId)
    if not compId then return true end
    if not ForeverPrepCharDB or not ForeverPrepCharDB.raidComp then return true end
    return ForeverPrepCharDB.raidComp[compId] ~= false
end

function FP.DoesBuildWantComp(compId)
    if not ForeverPrepCharDB then return false end
    for _, entry in ipairs(FP.CATALOG) do
        if entry.kind == "buff" and entry.compReq == compId and FP.IsBuffEnabled(entry.key) then
            return true
        end
    end
    return false
end

function FP.HasCrit2Slotted()
    if not ForeverPrepCharDB or not ForeverPrepCharDB.slotChoices then return false end
    for _, key in pairs(ForeverPrepCharDB.slotChoices) do
        local entry = FP.CATALOG_BY_KEY[key]
        if entry and entry.tags then
            for _, t in ipairs(entry.tags) do
                if t == "crit2" then return true end
            end
        end
    end
    return false
end

function FP.IsCoverSatisfied(cov)
    if not cov or not cov.satisfiedBy or not ForeverPrepCharDB or not ForeverPrepCharDB.slotChoices then
        return false, nil
    end
    for _, satKey in ipairs(cov.satisfiedBy) do
        for _, chosenKey in pairs(ForeverPrepCharDB.slotChoices) do
            if chosenKey == satKey then
                local e = FP.CATALOG_BY_KEY[satKey]
                return true, e and e.name or satKey
            end
        end
    end
    return false, nil
end

function FP.GetEligibleCoversForComp(cov)
    local out = {}
    local hasCrit2 = FP.HasCrit2Slotted()
    for _, opt in ipairs(cov.covers or {}) do
        if not (opt.skipIfHasCrit2 and hasCrit2) then
            table.insert(out, opt)
        end
    end
    return out
end

function FP.SetCompAvailable(compId, val)
    if not ForeverPrepCharDB then return end
    local on = val and true or false
    ForeverPrepCharDB.raidComp[compId] = on
    FP.MarkProfileDirty()

    if on then
        -- Clear cover-only consumables once the real raid buff is back
        for slotId, key in pairs(ForeverPrepCharDB.slotChoices) do
            local entry = FP.CATALOG_BY_KEY[key]
            if entry and entry.coverFor == compId then
                ForeverPrepCharDB.slotChoices[slotId] = nil
            end
        end
    else
        -- Only alert when a strictly non-stacking replacement exists AND isn't already satisfied
        local cov = FP.COMP_COVERS and FP.COMP_COVERS[compId]
        if cov and FP.DoesBuildWantComp(compId) then
            local covered, byName = FP.IsCoverSatisfied(cov)
            if covered then
                FP.Print("|cff6ee7b7No " .. cov.label .. ":|r Already covered by your slotted |cffffffff" .. tostring(byName) .. "|r.")
            else
                local opts = FP.GetEligibleCoversForComp(cov)
                local parts = {}
                for _, c in ipairs(opts) do
                    table.insert(parts, c.btn)
                    if #parts >= 3 then break end
                end
                if #parts > 0 then
                    FP.Print("|cfffbbf24No " .. cov.label .. ":|r Non-stacking cover unlocked -> " .. table.concat(parts, " | "))
                end
            end
        end
    end
end

-- Returns list of UNSATISFIED missing-raid-buff recommendations (only strict non-stacking covers)
function FP.GetMissingBuffRecommendations()
    local recs = {}
    if not ForeverPrepCharDB or not FP.COMP_COVERS then return recs end

    for _, comp in ipairs(FP.RAID_COMP) do
        if not FP.IsCompAvailable(comp.id) and FP.DoesBuildWantComp(comp.id) then
            local cov = FP.COMP_COVERS[comp.id]
            if cov then
                local covered = FP.IsCoverSatisfied(cov)
                if not covered then
                    local opts = FP.GetEligibleCoversForComp(cov)
                    if #opts > 0 then
                        table.insert(recs, {
                            compId     = comp.id,
                            label      = cov.label,
                            note       = cov.note or "",
                            unequipped = opts,
                        })
                    end
                end
            end
        end
    end
    return recs
end

function FP.GetSlotChoice(slotId)
    if not ForeverPrepCharDB or not ForeverPrepCharDB.slotChoices then return nil end
    return ForeverPrepCharDB.slotChoices[slotId]
end

function FP.IsSlotLocked(slotId)
    if slotId == "armor" and FP.GetSlotChoice("hp_max") == "elix_phalanx" then
        return true, "Covered by Elixir of the Phalanx"
    end
    local s = FP.SLOTS_BY_ID and FP.SLOTS_BY_ID[slotId]
    if s and s.onlyWhenCompOff and FP.IsCompAvailable(s.onlyWhenCompOff) then
        return true, "Covered by Raid Buff"
    end
    return false, nil
end

function FP.SetSlotChoice(slotId, itemKey)
    if not ForeverPrepCharDB then return end
    if itemKey == "" or itemKey == "none" then itemKey = nil end
    ForeverPrepCharDB.slotChoices[slotId] = itemKey
    if slotId == "hp_max" and itemKey == "elix_phalanx" then
        ForeverPrepCharDB.slotChoices["armor"] = nil
    end
    FP.MarkProfileDirty()
end

function FP.GetSlotWarnings()
    local warnings, critSources, hp5Sources, agiSources = {}, {}, {}, {}
    if not ForeverPrepCharDB then return warnings end
    for _, slot in ipairs(FP.SLOTS) do
        local key = FP.GetSlotChoice(slot.id)
        local entry = key and FP.CATALOG_BY_KEY[key]
        if entry and entry.tags then
            for _, t in ipairs(entry.tags) do
                if t == "crit2" then table.insert(critSources, entry.name) end
                if t == "hp5" then table.insert(hp5Sources, entry.name) end
                if t == "agi" then table.insert(agiSources, entry.name) end
            end
        end
    end
    if #critSources > 1 then
        table.insert(warnings, "|cfffbbf24+2% Crit Overlap:|r " .. table.concat(critSources, " + ") .. " share the +2% Crit bucket (only 1 crit bonus applies).")
    end
    if #hp5Sources > 1 then
        table.insert(warnings, "|cfffbbf24HP5 Overlap:|r " .. table.concat(hp5Sources, " + ") .. " share HP5 regen.")
    end
    if #agiSources > 1 then
        table.insert(warnings, "|cfffbbf24Agility Overlap:|r " .. table.concat(agiSources, " + ") .. " share Agility.")
    end
    if FP.GetSlotChoice("agi") == "elix_cunning" and FP.IsCompAvailable("ai") then
        table.insert(warnings, "|cff93c5fdNote:|r Arcane Intellect overrides Elixir of Cunning's +25 Int (only Agi applies while Mage AI is up).")
    end
    if FP.GetSlotChoice("int_crit") == "elix_owl" and FP.IsCompAvailable("ai") then
        table.insert(warnings, "|cff93c5fdNote:|r Arcane Intellect overrides Elixir of the Owl's +25 Int (still grants +2% Crit).")
    end
    local spiC = FP.GetSlotChoice("spi_crit")
    if (spiC == "elix_sages" or spiC == "elix_whale") and FP.IsCompAvailable("spirit") then
        table.insert(warnings, "|cff93c5fdNote:|r Divine Spirit overrides " .. (spiC == "elix_whale" and "Elixir of the Whale's" or "Elixir of Sages'") .. " +25 Spirit (still grants +2% Crit).")
    end
    return warnings
end

function FP.GetSlotOptions(slotId)
    local out = {}
    for _, entry in ipairs(FP.ITEMS_BY_SLOT[slotId] or {}) do
        if not entry.coverFor or not FP.IsCompAvailable(entry.coverFor) then
            table.insert(out, entry)
        end
    end
    return out
end

function FP.IsBuffEnabled(key) return ForeverPrepCharDB and ForeverPrepCharDB.buffEnabled[key] == true end

function FP.SetBuffEnabled(key, val)
    if not ForeverPrepCharDB then return end
    local enabled = val and true or false
    if enabled then
        local targetEntry = FP.CATALOG_BY_KEY[key]
        if targetEntry and targetEntry.selfGroup then
            for _, other in ipairs(FP.CATALOG) do
                if other.kind == "buff" and other.selfGroup == targetEntry.selfGroup and other.key ~= key then
                    ForeverPrepCharDB.buffEnabled[other.key] = false
                end
            end
        end
    end
    ForeverPrepCharDB.buffEnabled[key] = enabled
    FP.MarkProfileDirty()
end

function FP.IsCombatEnabled(key) return ForeverPrepCharDB and ForeverPrepCharDB.combatEnabled[key] == true end
function FP.SetCombatEnabled(key, val)
    if ForeverPrepCharDB then
        ForeverPrepCharDB.combatEnabled[key] = val and true or false
        FP.MarkProfileDirty()
    end
end

function FP.GetTarget(entry)
    if not entry or entry.kind == "buff" or entry.isBuffOnly then return 0 end
    local saved = ForeverPrepCharDB and ForeverPrepCharDB.targets[entry.key]
    if saved ~= nil then return saved end
    return entry.defaultTarget or 5
end

function FP.SetTarget(key, count)
    if not ForeverPrepCharDB then return end
    local n = math.floor(tonumber(count) or 0)
    if n < 0 then n = 0 end
    if n > 4000 then n = 4000 end
    ForeverPrepCharDB.targets[key] = n
    FP.MarkProfileDirty()
end

function FP.GetActiveTrackedEntries()
    local out = {}
    if not ForeverPrepCharDB then return out end
    local playerClass = FP.GetPlayerClass()

    -- 1. Raid & Class Self Buffs
    for _, entry in ipairs(FP.CATALOG) do
        if entry.kind == "buff" and FP.IsBuffEnabled(entry.key) then
            local compOk = (not entry.compReq) or FP.IsCompAvailable(entry.compReq)
            local classOk = FP.testMode or (not entry.classReq) or (entry.classReq == playerClass)
            if compOk and classOk then table.insert(out, entry) end
        end
    end

    -- 3. Exclusive Consumable Slots
    for _, slot in ipairs(FP.SLOTS) do
        if not FP.IsSlotLocked(slot.id) then
            local key = FP.GetSlotChoice(slot.id)
            local entry = key and FP.CATALOG_BY_KEY[key]
            if entry then table.insert(out, entry) end
        end
    end

    -- 4. Multi-select Combat, Extras & Pet Buffs
    for _, entry in ipairs(FP.CATALOG) do
        if entry.kind == "combat" and FP.IsCombatEnabled(entry.key) then
            table.insert(out, entry)
        end
    end

    -- 5. Custom Items
    for _, entry in ipairs(ForeverPrepCharDB.customItems or {}) do
        if entry.enabled ~= false then table.insert(out, entry) end
    end
    return out
end

function FP.ScanBags()
    wipe(FP.bagCounts)
    local getNumSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    local getItemInfo = (C_Container and C_Container.GetContainerItemInfo) or nil
    local getItemLink = (C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
    if not getNumSlots then return end
    for bag = 0, (NUM_BAG_SLOTS or 4) + 1 do
        local okSlots, numSlots = pcall(getNumSlots, bag)
        if okSlots and numSlots and numSlots > 0 then
            for slot = 1, numSlots do
                local okRead, info = pcall(function() return getItemInfo and getItemInfo(bag, slot) or nil end)
                if okRead and info and info.hyperlink then
                    local itemName = info.itemName or info.hyperlink:match("%[(.-)%]")
                    if itemName then
                        local lower = string.lower(itemName)
                        FP.bagCounts[lower] = (FP.bagCounts[lower] or 0) + (tonumber(info.stackCount) or 1)
                        if info.iconFileID then FP.bagIcons[lower] = info.iconFileID end
                        if info.itemID then
                            FP.bagItemIDs[lower] = info.itemID
                            if FP.RegisterItemID then FP.RegisterItemID(itemName, info.itemID) end
                        end
                    end
                elseif not getItemInfo and getItemLink then
                    local okL, link = pcall(getItemLink, bag, slot)
                    if okL and link then
                        local itemName = link:match("%[(.-)%]")
                        if itemName then
                            local lower = string.lower(itemName)
                            FP.bagCounts[lower] = (FP.bagCounts[lower] or 0) + 1
                        end
                    end
                end
            end
        end
    end
end

function FP.GetItemBagCountByName(itemName)
    if not itemName or itemName == "" then return 0 end
    local lower = string.lower(itemName)
    local count = FP.bagCounts[lower] or 0
    if count == 0 then
        local getItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
        if getItemCount then
            local ok, c = pcall(getItemCount, itemName, false)
            if ok and type(c) == "number" and c > 0 then count = c end
        end
    end
    return count
end

function FP.GetBagCount(entry)
    if not entry or entry.kind == "buff" or entry.isBuffOnly then return 0 end
    return FP.GetItemBagCountByName(entry.name)
end

function FP.GetTurninReadyCount(entry)
    if not entry or not entry.turnin or not entry.turnin.mats then return 0 end
    local minSets = nil
    for _, mat in ipairs(entry.turnin.mats) do
        local sets = math.floor(FP.GetItemBagCountByName(mat.name) / (mat.qty or 1))
        if minSets == nil or sets < minSets then minSets = sets end
    end
    return (minSets or 0) * (entry.turnin.yield or 1)
end

function FP.GetTotalWithBankCount(entry)
    if not entry or entry.kind == "buff" or entry.isBuffOnly then return 0 end
    local getItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
    if getItemCount then
        local ok, c = pcall(getItemCount, entry.name, true)
        if ok and type(c) == "number" then return c end
    end
    return FP.GetBagCount(entry)
end

function FP.GetEntryIcon(entry)
    if not entry then return FP.FALLBACK_ICONS.custom end
    if entry.customIcon then return entry.customIcon end
    if entry.kind ~= "buff" and not entry.isBuffOnly then
        local lower = string.lower(entry.name or "")
        if FP.bagIcons[lower] then return FP.bagIcons[lower] end
        local getItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
        if getItemInfo then
            local ok, _, _, _, _, _, _, _, _, _, tex = pcall(getItemInfo, entry.name)
            if ok and tex then return tex end
        end
    end
    return entry.icon or FP.FALLBACK_ICONS[entry.slot or entry.kind] or FP.FALLBACK_ICONS.custom
end

local function ScanUnitAuras(unit, dest)
    wipe(dest)
    if not UnitExists(unit) then return end
    local now = GetTime()
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        for i = 1, 60 do
            local ok, aura = pcall(C_UnitAuras.GetAuraDataByIndex, unit, i, "HELPFUL")
            if not ok or not aura then break end
            local okName, name = pcall(function() return aura.name end)
            if okName and type(name) == "string" and name ~= "" then
                local lower = string.lower(name)
                local rem = -1
                local okExp, expTime = pcall(function() return aura.expirationTime end)
                local okDur, dur = pcall(function() return aura.duration end)
                if okExp and okDur and type(expTime) == "number" and type(dur) == "number" and dur > 0 and expTime > 0 then
                    rem = math.max(0, expTime - now)
                end
                if dest[lower] == nil or rem == -1 or (dest[lower] ~= -1 and rem > dest[lower]) then
                    dest[lower] = rem
                end
            end
        end
    elseif UnitBuff then
        for i = 1, 60 do
            local ok, name, _, _, _, duration, expirationTime = pcall(UnitBuff, unit, i)
            if not ok or not name then break end
            if type(name) == "string" and name ~= "" then
                local rem = (type(duration) == "number" and type(expirationTime) == "number" and duration > 0 and expirationTime > 0) and math.max(0, expirationTime - now) or -1
                dest[string.lower(name)] = rem
            end
        end
    end
end

function FP.ScanAuras()
    if InCombatLockdown() then return end
    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        local okSec, isSecret = pcall(C_Secrets.ShouldAurasBeSecret)
        if okSec and isSecret then return end
    end
    ScanUnitAuras("player", FP.playerAuras)
    ScanUnitAuras("pet", FP.petAuras)
    local okW, hasMH, mhExp, _, _, hasOH, ohExp = pcall(GetWeaponEnchantInfo)
    if okW then
        FP.weaponEnch.mh = hasMH == true
        FP.weaponEnch.mhSec = hasMH and ((tonumber(mhExp) or 0) / 1000) or 0
        FP.weaponEnch.oh = hasOH == true
        FP.weaponEnch.ohSec = hasOH and ((tonumber(ohExp) or 0) / 1000) or 0
    end
end

function FP.EvaluateEntry(entry)
    local bagCount = FP.GetBagCount(entry)
    local target = FP.GetTarget(entry)
    local lowSec = ((ForeverPrepCharDB and ForeverPrepCharDB.lowTimerMinutes) or 5) * 60
    local effectiveStock = bagCount + ((entry.uniqueOne and entry.turnin) and FP.GetTurninReadyCount(entry) or 0)

    if entry.bagOnly then
        return (target > 0 and effectiveStock < target) and "STOCK_LOW" or "STOCK_OK", nil, bagCount, target
    end
    if entry.weaponSlot == "MH" then
        if FP.weaponEnch.mh then
            return (FP.weaponEnch.mhSec > 0 and FP.weaponEnch.mhSec <= lowSec) and "LOW_TIME" or "ACTIVE", FP.weaponEnch.mhSec, bagCount, target
        end
        return "MISSING", 0, bagCount, target
    elseif entry.weaponSlot == "OH" then
        if FP.weaponEnch.oh then
            return (FP.weaponEnch.ohSec > 0 and FP.weaponEnch.ohSec <= lowSec) and "LOW_TIME" or "ACTIVE", FP.weaponEnch.ohSec, bagCount, target
        end
        return "MISSING", 0, bagCount, target
    end

    local auraTable = FP.playerAuras
    if entry.targetUnit == "pet" then
        if not UnitExists("pet") or UnitIsDead("pet") then return "NO_PET", 0, bagCount, target end
        auraTable = FP.petAuras
    end

    local matchedRem = nil
    for _, bName in ipairs(entry.buffs or { entry.name }) do
        local rem = auraTable[string.lower(bName)]
        if rem ~= nil then matchedRem = rem; break end
    end
    if matchedRem == nil and entry.name then matchedRem = auraTable[string.lower(entry.name)] end
    if matchedRem ~= nil then
        return (matchedRem >= 0 and matchedRem <= lowSec) and "LOW_TIME" or "ACTIVE", matchedRem, bagCount, target
    end
    return "MISSING", 0, bagCount, target
end

function FP.ApplySpecPreset(classId, specId, tier, forceStock)
    if not ForeverPrepCharDB then return end
    tier = (tier == "sweaty") and "sweaty" or "standard"
    local baseKey = tostring(classId) .. "_" .. tostring(specId)
    local preset = FP.SPEC_PRESETS[baseKey]
    if not preset then return end

    local overrideKey = FP.GetPresetOverrideKey(classId, specId, tier)
    if not forceStock and ForeverPrepCharDB.presetOverrides and ForeverPrepCharDB.presetOverrides[overrideKey] then
        FP.LoadPresetOverrideByKey(overrideKey)
        return
    end

    ForeverPrepCharDB.selectedClass = classId
    ForeverPrepCharDB.selectedSpec = specId
    ForeverPrepCharDB.presetTier = tier
    ForeverPrepCharDB.activeProfile = nil
    ForeverPrepCharDB.activePresetKey = overrideKey
    ForeverPrepCharDB.profileDirty = false

    -- Handle solo farm presets vs normal raid comp presets
    if preset.raidComp then
        ForeverPrepCharDB.raidComp = CopyDefaults(DEFAULT_CHAR_SETTINGS.raidComp, DeepCopy(preset.raidComp))
        ForeverPrepCharDB.lastPresetWasSolo = (preset.isSolo == true)
    elseif ForeverPrepCharDB.lastPresetWasSolo then
        ForeverPrepCharDB.raidComp = DeepCopy(DEFAULT_CHAR_SETTINGS.raidComp)
        ForeverPrepCharDB.lastPresetWasSolo = false
    end

    wipe(ForeverPrepCharDB.buffEnabled)
    wipe(ForeverPrepCharDB.slotChoices)
    wipe(ForeverPrepCharDB.combatEnabled)

    for _, bKey in ipairs(preset.buffs or {}) do ForeverPrepCharDB.buffEnabled[bKey] = true end
    for slotId, itemKey in pairs(preset.slots or {}) do
        ForeverPrepCharDB.slotChoices[slotId] = itemKey
        local e = FP.CATALOG_BY_KEY[itemKey]
        local stockTgt = (preset.slotTargets and preset.slotTargets[itemKey]) or (e and e.defaultTarget) or 5
        if forceStock or ForeverPrepCharDB.targets[itemKey] == nil then
            ForeverPrepCharDB.targets[itemKey] = stockTgt
        end
    end
    for cKey, tgt in pairs(preset.combat or {}) do
        ForeverPrepCharDB.combatEnabled[cKey] = true
        if tgt and tgt > 0 and (forceStock or ForeverPrepCharDB.targets[cKey] == nil) then
            ForeverPrepCharDB.targets[cKey] = tgt
        end
    end
    if not preset.noTier and tier == "sweaty" then
        for slotId, itemKey in pairs(preset.sweatySlots or {}) do
            ForeverPrepCharDB.slotChoices[slotId] = itemKey
            local e = FP.CATALOG_BY_KEY[itemKey]
            local stockTgt = (preset.slotTargets and preset.slotTargets[itemKey]) or (e and e.defaultTarget) or 5
            if forceStock or ForeverPrepCharDB.targets[itemKey] == nil then
                ForeverPrepCharDB.targets[itemKey] = stockTgt
            end
        end
        for cKey, tgt in pairs(preset.sweatyCombat or {}) do
            ForeverPrepCharDB.combatEnabled[cKey] = true
            if tgt and tgt > 0 and (forceStock or ForeverPrepCharDB.targets[cKey] == nil) then
                ForeverPrepCharDB.targets[cKey] = tgt
            end
        end
    end

    local label = FP.GetPresetDisplayLabel(classId, specId, tier)
    FP.Print("Loaded stock preset |cff6ee7b7" .. label .. "|r. Dial in your amounts and click |cffffffffSave|r to store your personal version!")
    FP.RefreshAll()
end

function FP.AutoInitForPlayerClass()
    local classFile = FP.GetPlayerClass()
    for _, cls in ipairs(FP.CLASSES) do
        if cls.id == classFile then FP.ApplySpecPreset(cls.id, cls.specs[1].id, "standard"); return end
    end
    FP.ApplySpecPreset("PRIEST", "holy", "standard")
end

function FP.AddCustomItem(itemName, buffName, targetCount, mode, customIcon)
    itemName = strtrim(itemName or "")
    buffName = strtrim(buffName or "")
    if itemName == "" then FP.Print("|cffff6b6bEnter an item or buff name first.|r"); return false end
    local key = "custom_" .. tostring(time()) .. "_" .. tostring(math.random(100, 999))
    local entry = {
        key = key, name = itemName, kind = "custom", enabled = true,
        acquisition = (mode == "buffOnly") and nil or "ah",
        defaultTarget = tonumber(targetCount) or 5, customIcon = customIcon,
        note = (mode == "bagOnly" and "Custom Stockpile") or (mode == "mh" and "Custom MH Oil/Stone")
            or (mode == "oh" and "Custom OH Oil/Stone") or (mode == "pet" and "Custom Pet Buff")
            or (mode == "buffOnly" and "Custom Raid Buff") or "Custom Consumable",
        icon = customIcon or FP.FALLBACK_ICONS.custom,
    }
    if mode == "bagOnly" then entry.bagOnly = true
    elseif mode == "buffOnly" then entry.isBuffOnly = true; entry.buffs = { buffName ~= "" and buffName or itemName }
    elseif mode == "mh" then entry.weaponSlot = "MH"
    elseif mode == "oh" then entry.weaponSlot = "OH"
    elseif mode == "pet" then entry.targetUnit = "pet"; entry.buffs = { buffName ~= "" and buffName or itemName }
    else entry.buffs = { buffName ~= "" and buffName or itemName } end

    table.insert(ForeverPrepCharDB.customItems, entry)
    if not entry.isBuffOnly then ForeverPrepCharDB.targets[key] = tonumber(targetCount) or 5 end
    FP.Print("Added custom entry: |cffffffff" .. itemName .. "|r")
    FP.RefreshAll()
    return true
end

function FP.DeleteCustomItem(key)
    if not ForeverPrepCharDB or not ForeverPrepCharDB.customItems then return end
    for i, item in ipairs(ForeverPrepCharDB.customItems) do
        if item.key == key then
            table.remove(ForeverPrepCharDB.customItems, i)
            ForeverPrepCharDB.targets[key] = nil
            FP.RefreshAll()
            return
        end
    end
end

function FP.WriteHubSnapshot()
    ForeverPrepDB = ForeverPrepDB or {}
    ForeverPrepDB.hubExport = ForeverPrepDB.hubExport or {}
    local items = {}
    for _, entry in ipairs(FP.GetActiveTrackedEntries()) do
        if entry.kind ~= "buff" and not entry.isBuffOnly then
            local bag, tgt = FP.GetBagCount(entry), FP.GetTarget(entry)
            table.insert(items, { key = entry.key, name = entry.name, slot = entry.slot or entry.kind, acquisition = entry.acquisition or "ah", have = bag, target = tgt, missing = math.max(0, tgt - bag) })
        end
    end
    ForeverPrepDB.hubExport[FP.GetCharKey()] = {
        character = UnitName("player") or "Unknown", realm = GetRealmName() or "Forever",
        class = FP.GetPlayerClass(), spec = ForeverPrepCharDB and ForeverPrepCharDB.selectedSpec or "",
        profile = ForeverPrepCharDB and ForeverPrepCharDB.activeProfile or "",
        tier = ForeverPrepCharDB and ForeverPrepCharDB.presetTier or "standard",
        updatedAt = time(), version = FP.VERSION, items = items,
    }
end

function FP.FormatTimeShort(sec)
    if not sec or sec <= 0 then return "" end
    if sec >= 3600 then return string.format("%dh", math.floor(sec / 3600 + 0.5))
    elseif sec >= 60 then return string.format("%dm", math.ceil(sec / 60))
    else return string.format("%ds", math.ceil(sec)) end
end

function FP.RefreshAll()
    FP.ScanBags()
    FP.ScanAuras()
    if FP.UpdateHUD then FP.UpdateHUD() end
    if FP.RefreshUI then FP.RefreshUI() end
end

local eventFrame = CreateFrame("Frame")
for _, ev in ipairs({ "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "UNIT_AURA", "UNIT_PET", "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "READY_CHECK", "GROUP_ROSTER_UPDATE", "TRADE_SKILL_SHOW", "PLAYER_LOGOUT" }) do
    eventFrame:RegisterEvent(ev)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        ForeverPrepDB = ForeverPrepDB or {}
        if ForeverPrepCharDB then MigrateDB(ForeverPrepCharDB) end
        local oldVer = (ForeverPrepCharDB and ForeverPrepCharDB.dbVersion) or 0
        ForeverPrepCharDB = CopyDefaults(DEFAULT_CHAR_SETTINGS, ForeverPrepCharDB)
        if not ForeverPrepCharDB.initialized or oldVer < 2 then
            ForeverPrepCharDB.initialized = true
            FP.AutoInitForPlayerClass()
        end
        ForeverPrepCharDB.dbVersion = 25
        if FP.InitHUD then FP.InitHUD() end
        if FP.InitUI then FP.InitUI() end
        FP.Print("v" .. FP.VERSION .. " loaded. |cffffffff/prep|r UI | |cffffffff/prep show|r / |cffffffff/prep hide|r HUD | |cffffffff/prep ah|r Sync")
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1.0, function() FP.RefreshAll(); FP.WriteHubSnapshot() end)
    elseif (event == "UNIT_AURA" and (arg1 == "player" or arg1 == "pet")) or (event == "UNIT_PET" and arg1 == "player") then
        if not InCombatLockdown() then FP.ScanAuras(); if FP.UpdateHUD then FP.UpdateHUD() end; if FP.RefreshUI then FP.RefreshUI() end
        else FP.pendingHUDRefresh = true end
    elseif event == "BAG_UPDATE_DELAYED" then
        FP.ScanBags()
        if not InCombatLockdown() then if FP.UpdateHUD then FP.UpdateHUD() end else FP.pendingHUDRefresh = true end
        if FP.RefreshUI then FP.RefreshUI() end
    elseif event == "PLAYER_REGEN_ENABLED" then
        FP.pendingHUDRefresh = false; FP.RefreshAll()
    elseif event == "READY_CHECK" then
        FP.RefreshAll(); if FP.FlashHUD then FP.FlashHUD() end
    elseif event == "GROUP_ROSTER_UPDATE" then
        if not InCombatLockdown() and FP.ApplyHUDStateDriver then FP.ApplyHUDStateDriver() end
    elseif event == "TRADE_SKILL_SHOW" then
        C_Timer.After(0.5, function() if FP.ScanOpenProfession then FP.ScanOpenProfession() end end)
    elseif event == "PLAYER_LOGOUT" then
        FP.ScanBags(); FP.WriteHubSnapshot()
    end
end)

C_Timer.NewTicker(3.0, function()
    if not InCombatLockdown() and ForeverPrepCharDB then
        FP.ScanAuras()
        if FP.UpdateHUD then FP.UpdateHUD() end
        if FP.mainFrame and FP.mainFrame:IsShown() and FP.RefreshUI then FP.RefreshUI() end
    end
end)

SLASH_FOREVERPREP1 = "/prep"
SLASH_FOREVERPREP2 = "/foreverprep"
SlashCmdList["FOREVERPREP"] = function(msg)
    local raw = strtrim(msg or "")
    local cmd = string.lower(raw)
    if cmd == "" or cmd == "config" or cmd == "ui" then if FP.ToggleUI then FP.ToggleUI() end
    elseif cmd:sub(1, 8) == "profile " then
        FP.LoadProfile(strtrim(raw:sub(9)))
    elseif cmd == "preset save" or cmd == "save" then
        if ForeverPrepCharDB.activeProfile then
            FP.SaveProfile(ForeverPrepCharDB.activeProfile)
        else
            FP.SaveCurrentToPreset()
        end
    elseif cmd == "preset reset" then
        FP.ResetPresetToStock()
    elseif cmd == "profiles" then
        local list = FP.GetSortedProfileNames()
        if #list == 0 then FP.Print("No saved profiles yet. Open |cffffffff/prep|r and click |cff6ee7b7Save As...|r.")
        else FP.Print("Saved profiles: |cffffffff" .. table.concat(list, ", ") .. "|r  (use |cffffffff/prep profile <name>|r)") end
    elseif cmd == "check" or cmd == "scan" or cmd == "prices" then if FP.RunPriceCheckScan then FP.RunPriceCheckScan() end
    elseif cmd == "ah" or cmd == "restock" then if FP.SyncToAuctionator then FP.SyncToAuctionator(ForeverPrepCharDB.ahMode or "smart") end
    elseif cmd == "ah outright" or cmd == "outright" then if FP.SyncToAuctionator then FP.SyncToAuctionator("outright") end
    elseif cmd == "ah mats" or cmd == "mats" then if FP.SyncToAuctionator then FP.SyncToAuctionator("mats") end
    elseif cmd == "ah full" or cmd == "full" then if FP.SyncToAuctionator then FP.SyncToAuctionator("full") end
    elseif cmd == "export" or cmd == "copy" then if FP.ShowImportStringPopup then FP.ShowImportStringPopup(ForeverPrepCharDB.ahMode or "smart") end
    elseif cmd == "show" or cmd == "hud show" then
        FP.SetHUDShown(true)
    elseif cmd == "hide" or cmd == "hud hide" then
        FP.SetHUDShown(false)
    elseif cmd == "lock" then ForeverPrepCharDB.hudLocked = not ForeverPrepCharDB.hudLocked; FP.Print("HUD " .. (ForeverPrepCharDB.hudLocked and "|cff3ee082LOCKED|r" or "|cfff5a623UNLOCKED|r")); FP.RefreshAll()
    elseif cmd == "test" then FP.testMode = not FP.testMode; FP.Print("HUD Test: " .. (FP.testMode and "|cff6ee7b7ON|r" or "|cff9ca3afOFF|r")); FP.RefreshAll()
    elseif cmd == "debug" then
        FP.ScanAuras()
        FP.Print("--- Active Player Auras ---")
        for name, rem in pairs(FP.playerAuras) do FP.Print("  • " .. name .. (rem >= 0 and (" (" .. FP.FormatTimeShort(rem) .. ")") or " (aura)")) end
        if UnitExists("pet") then
            FP.Print("--- Active Pet Auras ---")
            for name, rem in pairs(FP.petAuras) do FP.Print("  • [PET] " .. name .. (rem >= 0 and (" (" .. FP.FormatTimeShort(rem) .. ")") or " (aura)")) end
        end
        FP.Print(string.format("Weapon Enchants -> MH: %s (%s) | OH: %s (%s)", tostring(FP.weaponEnch.mh), FP.FormatTimeShort(FP.weaponEnch.mhSec), tostring(FP.weaponEnch.oh), FP.FormatTimeShort(FP.weaponEnch.ohSec)))
    else
        FP.Print("Commands: |cffffffff/prep|r | |cffffffff/prep show|r | |cffffffff/prep hide|r | |cffffffff/prep profile <name>|r | |cffffffff/prep check|r | |cffffffff/prep ah|r | |cffffffff/prep lock|r | |cffffffff/prep test|r | |cffffffff/prep debug|r")
    end
end
