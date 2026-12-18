local addonName, FP = ...

-- Fixed vendor material prices (in copper) so overpriced AH vials never skew Craft vs Buy math
FP.VENDOR_MATS = {
    ["empty vial"]   = 4,
    ["leaded vial"]  = 40,
    ["crystal vial"] = 500,
    ["imbued vial"]  = 1500,
    ["soothing spices"] = 160,
    ["hot spices"]   = 40,
    ["mild spices"]  = 10,
    ["refreshing spring water"] = 5,
    ["coal"]         = 500,
}

-- Known WoW Classic / Forever itemIDs for fast Auctionator.API.v1.GetAuctionPriceByItemID lookups
FP.KNOWN_ITEM_IDS = {
    ["black lotus"] = 13468, ["dreamfoil"] = 13463, ["mountain silversage"] = 13465,
    ["plaguebloom"] = 13466, ["icecap"] = 13467, ["gromsblood"] = 8846,
    ["golden sansam"] = 13464, ["sungrass"] = 8838, ["blindweed"] = 8839,
    ["ghost mushroom"] = 8845, ["arthas' tears"] = 8836, ["purple lotus"] = 8831,
    ["firebloom"] = 4625, ["khadgar's whisker"] = 3358, ["fadeleaf"] = 3818,
    ["goldthorn"] = 3821, ["wintersbite"] = 3819, ["wildvine"] = 8153,
    ["elemental fire"] = 7068, ["elemental earth"] = 7067, ["elemental water"] = 7070,
    ["elemental air"] = 7069, ["dream dust"] = 11176, ["illusion dust"] = 16204,
    ["large brilliant shard"] = 14344, ["lesser eternal essence"] = 16202,
    ["greater eternal essence"] = 16203, ["dense stone"] = 12365, ["thorium bar"] = 12359,
    ["mithril bar"] = 3860, ["mageweave cloth"] = 4338, ["runecloth"] = 14047,
    ["solid blasting powder"] = 10505, ["unstable trigger"] = 10560,
    ["winter squid"] = 13755, ["raw nightfin snapper"] = 13759, ["raw sunscale salmon"] = 13760,
    ["raw whitescale salmon"] = 13889, ["darkclaw lobster"] = 13888, ["sandworm meat"] = 20424,
    ["mystery meat"] = 12037, ["small flame sac"] = 4402, ["swiftthistle"] = 2452,
    ["winterfall e'ko"] = 12431, ["frostmaul e'ko"] = 12436, ["frostsaber e'ko"] = 12430, ["wildkin e'ko"] = 12432,
    ["snickerfang jowl"] = 8391, ["blasted boar lung"] = 8392, ["scorpok pincer"] = 8393,
    ["basilisk brain"] = 8394, ["vulture gizzard"] = 8396,
    ["crystal vial"] = 8925, ["imbued vial"] = 18256, ["leaded vial"] = 3372,
}

-- Bundled Phase 1 WoW: Forever recipes (updated for Dec 11 herb reductions)
-- Opening your Alchemy/Cooking/Engineering window live-updates ForeverPrepDB.learnedRecipes automatically!
FP.BUNDLED_RECIPES = {
    ["flask of distilled wisdom"] = { yield = 1, mats = {
        { name = "Dreamfoil", qty = 20 }, { name = "Icecap", qty = 6 }, { name = "Black Lotus", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["flask of supreme power"] = { yield = 1, mats = {
        { name = "Dreamfoil", qty = 20 }, { name = "Mountain Silversage", qty = 6 }, { name = "Black Lotus", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["flask of the titans"] = { yield = 1, mats = {
        { name = "Gromsblood", qty = 20 }, { name = "Stonescale Oil", qty = 6 }, { name = "Black Lotus", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["flask of chromatic resistance"] = { yield = 1, mats = {
        { name = "Icecap", qty = 20 }, { name = "Mountain Silversage", qty = 6 }, { name = "Black Lotus", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater cleric's elixir"] = { yield = 1, mats = {
        { name = "Arthas' Tears", qty = 2 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater mageblood elixir"] = { yield = 1, mats = {
        { name = "Blindweed", qty = 2 }, { name = "Arthas' Tears", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["mageblood elixir"] = { yield = 1, mats = {
        { name = "Dreamfoil", qty = 1 }, { name = "Plaguebloom", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater arcane elixir"] = { yield = 1, mats = {
        { name = "Dreamfoil", qty = 2 }, { name = "Mountain Silversage", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of shadow power"] = { yield = 1, mats = {
        { name = "Ghost Mushroom", qty = 2 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of greater firepower"] = { yield = 1, mats = {
        { name = "Fire Oil", qty = 2 }, { name = "Firebloom", qty = 2 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of frost power"] = { yield = 1, mats = {
        { name = "Wintersbite", qty = 2 }, { name = "Khadgar's Whisker", qty = 1 }, { name = "Leaded Vial", qty = 1 },
    }},
    ["elixir of the mongoose"] = { yield = 1, mats = {
        { name = "Mountain Silversage", qty = 1 }, { name = "Plaguebloom", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of the grizzly"] = { yield = 1, mats = {
        { name = "Mountain Silversage", qty = 1 }, { name = "Gromsblood", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of the owl"] = { yield = 1, mats = {
        { name = "Dreamfoil", qty = 1 }, { name = "Icecap", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of sages"] = { yield = 1, mats = {
        { name = "Dreamfoil", qty = 1 }, { name = "Plaguebloom", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of greater agility"] = { yield = 1, mats = {
        { name = "Sungrass", qty = 1 }, { name = "Goldthorn", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of greater strength"] = { yield = 1, mats = {
        { name = "Sungrass", qty = 1 }, { name = "Gromsblood", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elixir of greater fortitude"] = { yield = 1, mats = {
        { name = "Wild Steelbloom", qty = 1 }, { name = "Goldthorn", qty = 1 }, { name = "Leaded Vial", qty = 1 },
    }},
    ["elixir of greater defense"] = { yield = 1, mats = {
        { name = "Wild Steelbloom", qty = 1 }, { name = "Goldthorn", qty = 1 }, { name = "Leaded Vial", qty = 1 },
    }},
    ["major mana potion"] = { yield = 1, mats = {
        { name = "Dreamfoil", qty = 2 }, { name = "Icecap", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater mana potion"] = { yield = 1, mats = {
        { name = "Khadgar's Whisker", qty = 1 }, { name = "Goldthorn", qty = 1 }, { name = "Leaded Vial", qty = 1 },
    }},
    ["major healing potion"] = { yield = 1, mats = {
        { name = "Golden Sansam", qty = 2 }, { name = "Mountain Silversage", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["mighty rage potion"] = { yield = 1, mats = {
        { name = "Gromsblood", qty = 2 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater stoneshield potion"] = { yield = 1, mats = {
        { name = "Stonescale Oil", qty = 2 }, { name = "Thorium Ore", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["limited invulnerability potion"] = { yield = 1, mats = {
        { name = "Blindweed", qty = 2 }, { name = "Ghost Mushroom", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["free action potion"] = { yield = 1, mats = {
        { name = "Blackmouth Oil", qty = 2 }, { name = "Stranglekelp", qty = 1 }, { name = "Leaded Vial", qty = 1 },
    }},
    ["restorative potion"] = { yield = 1, mats = {
        { name = "Elemental Earth", qty = 1 }, { name = "Goldthorn", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater fire protection potion"] = { yield = 1, mats = {
        { name = "Elemental Fire", qty = 1 }, { name = "Dreamfoil", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater nature protection potion"] = { yield = 1, mats = {
        { name = "Elemental Earth", qty = 1 }, { name = "Dreamfoil", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater shadow protection potion"] = { yield = 1, mats = {
        { name = "Shadow Oil", qty = 1 }, { name = "Dreamfoil", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater arcane protection potion"] = { yield = 1, mats = {
        { name = "Dream Dust", qty = 1 }, { name = "Dreamfoil", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["greater frost protection potion"] = { yield = 1, mats = {
        { name = "Elemental Water", qty = 1 }, { name = "Dreamfoil", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["gift of arthas"] = { yield = 1, mats = {
        { name = "Arthas' Tears", qty = 1 }, { name = "Blindweed", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["brilliant mana oil"] = { yield = 1, mats = {
        { name = "Large Brilliant Shard", qty = 2 }, { name = "Purple Lotus", qty = 3 }, { name = "Imbued Vial", qty = 1 },
    }},
    ["lesser mana oil"] = { yield = 1, mats = {
        { name = "Dream Dust", qty = 1 }, { name = "Purple Lotus", qty = 1 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["brilliant wizard oil"] = { yield = 1, mats = {
        { name = "Large Brilliant Shard", qty = 2 }, { name = "Firebloom", qty = 3 }, { name = "Imbued Vial", qty = 1 },
    }},
    ["wizard oil"] = { yield = 1, mats = {
        { name = "Illusion Dust", qty = 3 }, { name = "Firebloom", qty = 2 }, { name = "Crystal Vial", qty = 1 },
    }},
    ["elemental sharpening stone"] = { yield = 1, mats = {
        { name = "Elemental Earth", qty = 2 }, { name = "Dense Stone", qty = 3 },
    }},
    ["dense sharpening stone"] = { yield = 1, mats = {
        { name = "Dense Stone", qty = 1 },
    }},
    ["dense weightstone"] = { yield = 1, mats = {
        { name = "Dense Stone", qty = 1 }, { name = "Runecloth", qty = 1 },
    }},
    ["grilled squid"] = { yield = 1, mats = {
        { name = "Winter Squid", qty = 1 }, { name = "Soothing Spices", qty = 1 },
    }},
    ["nightfin soup"] = { yield = 1, mats = {
        { name = "Raw Nightfin Snapper", qty = 1 }, { name = "Refreshing Spring Water", qty = 1 },
    }},
    ["poached sunscale salmon"] = { yield = 1, mats = {
        { name = "Raw Sunscale Salmon", qty = 1 },
    }},
    ["baked salmon"] = { yield = 1, mats = {
        { name = "Raw Whitescale Salmon", qty = 1 }, { name = "Soothing Spices", qty = 1 },
    }},
    ["lobster stew"] = { yield = 1, mats = {
        { name = "Darkclaw Lobster", qty = 1 }, { name = "Refreshing Spring Water", qty = 1 },
    }},
    ["smoked desert dumplings"] = { yield = 1, mats = {
        { name = "Sandworm Meat", qty = 1 }, { name = "Soothing Spices", qty = 1 },
    }},
    ["dragonbreath chili"] = { yield = 1, mats = {
        { name = "Mystery Meat", qty = 1 }, { name = "Small Flame Sac", qty = 1 }, { name = "Hot Spices", qty = 1 },
    }},
    ["goblin sapper charge"] = { yield = 1, mats = {
        { name = "Mageweave Cloth", qty = 1 }, { name = "Solid Blasting Powder", qty = 3 }, { name = "Unstable Trigger", qty = 1 },
    }},
    ["thistle tea"] = { yield = 1, mats = {
        { name = "Swiftthistle", qty = 1 }, { name = "Refreshing Spring Water", qty = 1 },
    }},
}

function FP.GetRecipe(itemName)
    if not itemName then return nil end
    local lower = string.lower(itemName)
    if ForeverPrepDB and ForeverPrepDB.learnedRecipes and ForeverPrepDB.learnedRecipes[lower] then
        return ForeverPrepDB.learnedRecipes[lower], true
    end
    return FP.BUNDLED_RECIPES[lower], false
end

function FP.RegisterItemID(itemName, itemID)
    if not itemName or not itemID or type(itemID) ~= "number" or itemID <= 0 then return end
    local lower = string.lower(itemName)
    if ForeverPrepDB then
        ForeverPrepDB.itemIDCache = ForeverPrepDB.itemIDCache or {}
        ForeverPrepDB.itemIDCache[lower] = itemID
    end
end

function FP.ResolveItemID(itemName, entry)
    if entry and entry.itemID then return entry.itemID end
    if not itemName then return nil end
    local lower = string.lower(itemName)
    if FP.bagItemIDs and FP.bagItemIDs[lower] then return FP.bagItemIDs[lower] end
    if ForeverPrepDB and ForeverPrepDB.itemIDCache and ForeverPrepDB.itemIDCache[lower] then
        return ForeverPrepDB.itemIDCache[lower]
    end
    if FP.KNOWN_ITEM_IDS[lower] then return FP.KNOWN_ITEM_IDS[lower] end
    local getInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if getInstant then
        local ok, id = pcall(getInstant, itemName)
        if ok and type(id) == "number" and id > 0 then
            FP.RegisterItemID(itemName, id)
            return id
        end
    end
    return nil
end

-- Live-capture recipes & itemIDs whenever a player opens Alchemy, Cooking, Enchanting, or Engineering
function FP.ScanOpenProfession()
    if not ForeverPrepDB then return end
    ForeverPrepDB.learnedRecipes = ForeverPrepDB.learnedRecipes or {}
    local captured = 0

    -- Modern C_TradeSkillUI path (12.x / 16001)
    if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeSchematic then
        local okIds, recipeIDs = pcall(C_TradeSkillUI.GetAllRecipeIDs)
        if okIds and type(recipeIDs) == "table" then
            for _, recipeID in ipairs(recipeIDs) do
                local okSch, sch = pcall(C_TradeSkillUI.GetRecipeSchematic, recipeID, false)
                if okSch and sch and sch.name and sch.reagentSlotSchematics then
                    local lower = string.lower(sch.name)
                    if sch.outputItemID then FP.RegisterItemID(sch.name, sch.outputItemID) end
                    local mats = {}
                    for _, slot in ipairs(sch.reagentSlotSchematics) do
                        if slot.required ~= false and slot.reagents and slot.reagents[1] then
                            local rItemID = slot.reagents[1].itemID
                            local rQty = tonumber(slot.quantityRequired) or 1
                            local rName
                            if rItemID then
                                local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
                                if getInfo then
                                    local okN, n = pcall(getInfo, rItemID)
                                    if okN and n then rName = n end
                                end
                            end
                            if rName then
                                FP.RegisterItemID(rName, rItemID)
                                table.insert(mats, { name = rName, qty = rQty, itemID = rItemID })
                            end
                        end
                    end
                    if #mats > 0 then
                        ForeverPrepDB.learnedRecipes[lower] = {
                            yield = math.max(1, tonumber(sch.quantityMin) or 1),
                            mats = mats,
                            live = true,
                        }
                        captured = captured + 1
                    end
                end
            end
        end
    elseif GetNumTradeSkills and GetTradeSkillInfo and GetTradeSkillNumReagents then
        local okNum, numSkills = pcall(GetNumTradeSkills)
        if okNum and numSkills and numSkills > 0 then
            for i = 1, numSkills do
                local okInfo, skillName, skillType = pcall(GetTradeSkillInfo, i)
                if okInfo and skillName and skillType ~= "header" then
                    local okNumR, numR = pcall(GetTradeSkillNumReagents, i)
                    if okNumR and numR and numR > 0 then
                        local mats = {}
                        for r = 1, numR do
                            local okR, rName, _, rQty = pcall(GetTradeSkillReagentInfo, i, r)
                            if okR and rName then
                                local okL, rLink = pcall(GetTradeSkillReagentItemLink, i, r)
                                local rID = okL and rLink and tonumber(rLink:match("item:(%d+)")) or nil
                                if rID then FP.RegisterItemID(rName, rID) end
                                table.insert(mats, { name = rName, qty = tonumber(rQty) or 1, itemID = rID })
                            end
                        end
                        if #mats > 0 then
                            local okItemL, outLink = pcall(GetTradeSkillItemLink, i)
                            local outID = okItemL and outLink and tonumber(outLink:match("item:(%d+)")) or nil
                            if outID then FP.RegisterItemID(skillName, outID) end
                            local okMin, minMade = pcall(GetTradeSkillNumMade, i)
                            ForeverPrepDB.learnedRecipes[string.lower(skillName)] = {
                                yield = (okMin and tonumber(minMade) and minMade > 0) and minMade or 1,
                                mats = mats,
                                live = true,
                            }
                            captured = captured + 1
                        end
                    end
                end
            end
        end
    end

    if captured > 0 then
        FP.Print("Captured |cff6ee7b7" .. captured .. "|r live profession recipes for Craft-vs-Buy math.")
        if FP.RefreshUI then FP.RefreshUI() end
    end
end
