local addonName, FP = ...

local CALLER_ID = "ForeverPrep"

function FP.HasAuctionator()
    return Auctionator ~= nil and Auctionator.API ~= nil and Auctionator.API.v1 ~= nil and type(Auctionator.API.v1.CreateShoppingList) == "function"
end

function FP.GetUnitMarketPrice(itemName, entryOrID)
    if not itemName then return nil, "none" end
    local lower = string.lower(itemName)
    if FP.VENDOR_MATS and FP.VENDOR_MATS[lower] then return FP.VENDOR_MATS[lower], "vendor" end

    local itemID = (type(entryOrID) == "number") and entryOrID or FP.ResolveItemID(itemName, type(entryOrID) == "table" and entryOrID or nil)

    if itemID and Auctionator and Auctionator.API and Auctionator.API.v1 and type(Auctionator.API.v1.GetAuctionPriceByItemID) == "function" then
        local ok, p = pcall(Auctionator.API.v1.GetAuctionPriceByItemID, CALLER_ID, itemID)
        if ok and type(p) == "number" and p > 0 then return p, "auctionator" end
    end
    if Auctionator and Auctionator.API and Auctionator.API.v1 and type(Auctionator.API.v1.GetAuctionPriceByItemLink) == "function" then
        local getItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
        if getItemInfo then
            local okI, _, link = pcall(getItemInfo, itemID or itemName)
            if okI and link then
                local okP, p = pcall(Auctionator.API.v1.GetAuctionPriceByItemLink, CALLER_ID, link)
                if okP and type(p) == "number" and p > 0 then return p, "auctionator" end
            end
        end
    end
    if itemID and AucAdvanced and AucAdvanced.API and type(AucAdvanced.API.GetMarketValue) == "function" then
        local ok, p = pcall(AucAdvanced.API.GetMarketValue, "item:" .. tostring(itemID))
        if ok and type(p) == "number" and p > 0 then return p, "auctioneer" end
    end
    if itemID and TSM_API and type(TSM_API.GetCustomPriceValue) == "function" then
        local ok, p = pcall(TSM_API.GetCustomPriceValue, "DBMinBuyout", "i:" .. tostring(itemID))
        if ok and type(p) == "number" and p > 0 then return p, "tsm" end
    end
    return nil, "none"
end

function FP.GetActiveConsumablesDeduplicated()
    FP.ScanBags()
    local byName, ordered = {}, {}
    for _, entry in ipairs(FP.GetActiveTrackedEntries()) do
        if entry.kind ~= "buff" and not entry.isBuffOnly then
            local lower = string.lower(entry.name)
            local have, target = FP.GetBagCount(entry), FP.GetTarget(entry)
            if not byName[lower] then
                byName[lower] = { key = entry.key, name = entry.name, entry = entry, have = have, target = target }
                table.insert(ordered, byName[lower])
            else
                byName[lower].target = byName[lower].target + target
            end
        end
    end
    for _, row in ipairs(ordered) do
        local e = row.entry
        if e.uniqueOne and e.turnin then
            row.readySets = FP.GetTurninReadyCount(e)
            row.missing = math.max(0, row.target - (row.have + row.readySets))
        else
            row.missing = math.max(0, row.target - row.have)
        end
    end
    return ordered
end

function FP.ComputeRowEconomics(row)
    local e = row.entry
    local acq = e.acquisition or "ah"
    local res = {
        key = row.key, name = row.name, entry = e, have = row.have, target = row.target, missing = row.missing,
        acquisition = acq, buyUnit = nil, craftUnit = nil, savingsUnit = 0, verdict = "NO_PRICE",
        recipe = nil, liveRecipe = false, override = (ForeverPrepCharDB and ForeverPrepCharDB.ahOverrides[row.key]) or "auto",
    }

    if acq == "vendor" then
        res.verdict = "VENDOR"; res.buyUnit = FP.GetUnitMarketPrice(row.name, e); return res
    elseif acq == "farm" then
        res.verdict = "FARM"; return res
    elseif acq == "turnin" and e.turnin then
        res.verdict = "TURNIN"
        local totalMat, allPriced = 0, true
        for _, m in ipairs(e.turnin.mats or {}) do
            local p = FP.GetUnitMarketPrice(m.name, m.itemID)
            if p then totalMat = totalMat + p * (m.qty or 1) else allPriced = false end
        end
        if allPriced and totalMat > 0 then res.craftUnit = totalMat / math.max(1, e.turnin.yield or 1) end
        return res
    end

    res.buyUnit = FP.GetUnitMarketPrice(row.name, e)
    local recipe, isLive = FP.GetRecipe(row.name)
    res.recipe = recipe; res.liveRecipe = isLive == true
    if recipe and recipe.mats and #recipe.mats > 0 then
        local totalMats, allPriced = 0, true
        for _, m in ipairs(recipe.mats) do
            local mp = FP.GetUnitMarketPrice(m.name, m.itemID)
            if mp then totalMats = totalMats + mp * (m.qty or 1) else allPriced = false end
        end
        if allPriced and totalMats > 0 then res.craftUnit = totalMats / math.max(1, recipe.yield or 1) end
    end

    if res.buyUnit and res.craftUnit then
        if res.craftUnit < res.buyUnit then res.verdict = "CRAFT"; res.savingsUnit = res.buyUnit - res.craftUnit
        else res.verdict = "BUY"; res.savingsUnit = res.craftUnit - res.buyUnit end
    elseif res.buyUnit then res.verdict = "BUY"
    elseif res.craftUnit then res.verdict = "CRAFT" end
    return res
end

function FP.CycleItemOverride(key)
    if not ForeverPrepCharDB then return end
    local cur = ForeverPrepCharDB.ahOverrides[key] or "auto"
    ForeverPrepCharDB.ahOverrides[key] = (cur == "auto" and "buy") or (cur == "buy" and "craft") or "auto"
    if FP.MarkProfileDirty then FP.MarkProfileDirty() end; if FP.RefreshUI then FP.RefreshUI() end
end

local function BuildAuctionatorSearchString(itemName, qty)
    if Auctionator and Auctionator.API and Auctionator.API.v1 and type(Auctionator.API.v1.ConvertToSearchString) == "function" then
        if qty and qty > 0 then
            local okQ, strQ = pcall(Auctionator.API.v1.ConvertToSearchString, CALLER_ID, { searchString = itemName, isExact = true, quantity = qty })
            if okQ and type(strQ) == "string" and strQ ~= "" then return strQ end
        end
        local okB, strB = pcall(Auctionator.API.v1.ConvertToSearchString, CALLER_ID, { searchString = itemName, isExact = true })
        if okB and type(strB) == "string" and strB ~= "" then return strB end
    end
    return '"' .. itemName .. '"'
end

function FP.BuildShoppingPlan(mode)
    mode = mode or (ForeverPrepCharDB and ForeverPrepCharDB.ahMode) or "smart"
    local rows = FP.GetActiveConsumablesDeduplicated()
    local ahMap, ahOrder, vendorStops, farmNotes, estTotalCopper = {}, {}, {}, {}, 0

    local function AddAH(itemName, qty, reason, itemID)
        if not itemName or qty <= 0 then return end
        local lower = string.lower(itemName)
        if FP.VENDOR_MATS and FP.VENDOR_MATS[lower] then
            vendorStops[lower] = vendorStops[lower] or { name = itemName, qty = 0, note = "Crafting Vendor Mat" }
            vendorStops[lower].qty = vendorStops[lower].qty + qty
            return
        end
        if not ahMap[lower] then
            ahMap[lower] = { name = itemName, qty = 0, reasons = {}, itemID = itemID }
            table.insert(ahOrder, ahMap[lower])
        end
        ahMap[lower].qty = ahMap[lower].qty + qty
        if reason then ahMap[lower].reasons[reason] = true end
    end

    for _, row in ipairs(rows) do
        local qtyNeeded = (mode == "full") and math.max(1, row.target) or row.missing
        if qtyNeeded > 0 then
            local eco, e = FP.ComputeRowEconomics(row), row.entry
            if eco.acquisition == "vendor" then
                vendorStops[string.lower(row.name)] = { name = row.name, qty = qtyNeeded, note = e.vendorInfo or "NPC Vendor" }
            elseif eco.acquisition == "farm" then
                table.insert(farmNotes, { name = row.name, qty = qtyNeeded, note = e.note or "BoP Farm" })
            elseif eco.acquisition == "turnin" and e.turnin then
                local batches = math.ceil(qtyNeeded / math.max(1, e.turnin.yield or 1))
                for _, mat in ipairs(e.turnin.mats or {}) do
                    local inBags = (mode == "full") and 0 or FP.GetItemBagCountByName(mat.name)
                    local buyQty = math.max(0, batches * (mat.qty or 1) - inBags)
                    if buyQty > 0 then
                        AddAH(mat.name, buyQty, "Turn-in -> " .. row.name, mat.itemID)
                        local mp = FP.GetUnitMarketPrice(mat.name, mat.itemID)
                        if mp then estTotalCopper = estTotalCopper + mp * buyQty end
                    end
                end
            else
                local useCraft = false
                if eco.recipe and eco.recipe.mats then
                    if mode == "mats" then useCraft = (eco.override ~= "buy")
                    elseif mode == "outright" or mode == "full" then useCraft = (eco.override == "craft")
                    else useCraft = (eco.override == "craft") or (eco.override ~= "buy" and eco.verdict == "CRAFT") end
                end
                if useCraft and eco.recipe then
                    local crafts = math.ceil(qtyNeeded / math.max(1, eco.recipe.yield or 1))
                    for _, mat in ipairs(eco.recipe.mats) do
                        local rawNeed = crafts * (mat.qty or 1)
                        local lowerMat = string.lower(mat.name)
                        AddAH(mat.name, rawNeed, "Craft " .. row.name, mat.itemID)
                        if FP.VENDOR_MATS and FP.VENDOR_MATS[lowerMat] then
                            estTotalCopper = estTotalCopper + FP.VENDOR_MATS[lowerMat] * rawNeed
                        end
                    end
                else
                    AddAH(row.name, qtyNeeded, "Outright", e.itemID)
                    if eco.buyUnit then estTotalCopper = estTotalCopper + eco.buyUnit * qtyNeeded end
                end
            end
        end
    end

    local finalAH = {}
    for _, item in ipairs(ahOrder) do
        local finalQty = item.qty
        if mode ~= "full" and not item.reasons["Outright"] then
            local isCraftMat = false
            for r in pairs(item.reasons) do if r:sub(1, 5) == "Craft" then isCraftMat = true; break end end
            if isCraftMat then
                finalQty = math.max(0, finalQty - FP.GetItemBagCountByName(item.name))
                local mp = FP.GetUnitMarketPrice(item.name, item.itemID)
                if mp then estTotalCopper = estTotalCopper + mp * finalQty end
            end
        end
        if finalQty > 0 then item.qty = finalQty; table.insert(finalAH, item) end
    end

    local vendorList = {}
    for _, v in pairs(vendorStops) do table.insert(vendorList, v) end
    return { mode = mode, ahItems = finalAH, vendorStops = vendorList, farmNotes = farmNotes, estTotalCopper = estTotalCopper }
end

function FP.RunPriceCheckScan()
    local rows = FP.GetActiveConsumablesDeduplicated()
    local seen, scanNames = {}, {}
    local function AddScan(name)
        if not name or name == "" then return end
        local lower = string.lower(name)
        if FP.VENDOR_MATS and FP.VENDOR_MATS[lower] then return end
        if not seen[lower] then seen[lower] = true; table.insert(scanNames, name) end
    end
    for _, row in ipairs(rows) do
        local e, acq = row.entry, row.entry.acquisition or "ah"
        if acq == "ah" then
            AddScan(row.name)
            local recipe = FP.GetRecipe(row.name)
            if recipe and recipe.mats then for _, m in ipairs(recipe.mats) do AddScan(m.name) end end
        elseif acq == "turnin" and e.turnin then
            for _, m in ipairs(e.turnin.mats or {}) do AddScan(m.name) end
        end
    end
    if #scanNames == 0 then FP.Print("|cfffbbf24No AH-eligible consumables enabled to price-check.|r"); return false end
    local listName = ((ForeverPrepCharDB and ForeverPrepCharDB.listPrefix) or "ForeverPrep") .. " - Price Check"
    if not FP.HasAuctionator() then
        local parts = { listName }
        for _, n in ipairs(scanNames) do table.insert(parts, '"' .. n .. '"') end
        FP.ShowRawImportPopup(table.concat(parts, "^"), "Price Check List (Items + Mats)")
        return false
    end
    local searchStrings = {}
    for _, n in ipairs(scanNames) do table.insert(searchStrings, BuildAuctionatorSearchString(n, nil)) end
    local ok, err = pcall(Auctionator.API.v1.CreateShoppingList, CALLER_ID, listName, searchStrings)
    if ok then
        FP.Print(string.format("Created |cffffffff%s|r with |cff6ee7b7%d items + mats|r. Run that list once in Auctionator Shopping, then reopen |cffffffff/prep|r > AH & Craft!", listName, #scanNames))
        return true
    end
    FP.Print("|cffff6b6bAuctionator API error:|r " .. tostring(err))
    return false
end

function FP.GetAuctionatorListName(mode)
    local prefix = (ForeverPrepCharDB and ForeverPrepCharDB.listPrefix) or "ForeverPrep"
    local charName = UnitName("player") or "Char"
    local suffix = (mode == "mats" and "Raw Mats") or (mode == "outright" and "Outright") or (mode == "full" and "Full") or "Smart Restock"
    return prefix .. " - " .. charName .. " (" .. suffix .. ")"
end

function FP.SyncToAuctionator(mode)
    mode = mode or (ForeverPrepCharDB and ForeverPrepCharDB.ahMode) or "smart"
    local plan, listName = FP.BuildShoppingPlan(mode), FP.GetAuctionatorListName(mode)
    if #plan.ahItems == 0 then
        if #plan.vendorStops > 0 then FP.Print("|cff6ee7b7AH stock is full!|r Just grab vendor items: " .. plan.vendorStops[1].name)
        else FP.Print("|cff6ee7b7All stocked up!|r Every tracked consumable is at or above target.") end
        return false
    end
    if not FP.HasAuctionator() then FP.ShowImportStringPopup(mode); return false end
    local searchStrings = {}
    for _, item in ipairs(plan.ahItems) do table.insert(searchStrings, BuildAuctionatorSearchString(item.name, item.qty)) end
    local ok, err = pcall(Auctionator.API.v1.CreateShoppingList, CALLER_ID, listName, searchStrings)
    if ok then
        FP.Print(string.format("Synced |cff6ee7b7%d AH line(s)|r to |cffffffff%s|r (Est: %s).", #plan.ahItems, listName, FP.FormatCopper(plan.estTotalCopper)))
        if #plan.vendorStops > 0 then
            local vNames = {}
            for _, v in ipairs(plan.vendorStops) do table.insert(vNames, v.qty .. "x " .. v.name) end
            FP.Print("|cff93c5fdVendor Stop:|r " .. table.concat(vNames, ", "))
        end
        return true
    end
    FP.Print("|cffff6b6bAuctionator API error:|r " .. tostring(err))
    FP.ShowImportStringPopup(mode)
    return false
end

function FP.BuildAuctionatorImportString(mode)
    local plan = FP.BuildShoppingPlan(mode)
    if #plan.ahItems == 0 then return "" end
    local parts = { FP.GetAuctionatorListName(mode) }
    for _, item in ipairs(plan.ahItems) do table.insert(parts, '"' .. item.name .. '"') end
    return table.concat(parts, "^")
end

local copyFrame
function FP.ShowRawImportPopup(str, subtitle)
    if not str or str == "" then FP.Print("Nothing to export."); return end
    if not copyFrame then
        copyFrame = CreateFrame("Frame", "ForeverPrepCopyFrame", UIParent, "BackdropTemplate")
        copyFrame:SetSize(480, 185); copyFrame:SetPoint("CENTER"); copyFrame:SetFrameStrata("DIALOG")
        copyFrame:SetMovable(true); copyFrame:EnableMouse(true); copyFrame:RegisterForDrag("LeftButton")
        copyFrame:SetScript("OnDragStart", copyFrame.StartMoving); copyFrame:SetScript("OnDragStop", copyFrame.StopMovingOrSizing)
        copyFrame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        copyFrame:SetBackdropColor(0.067, 0.075, 0.094, 0.98); copyFrame:SetBackdropBorderColor(0.710, 0.537, 0.220, 0.95)
        local title = copyFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOPLEFT", 14, -12); title:SetText("|cff3ee082Forever|r|cffe8dec4Prep|r  |cffe2b75b— Auctionator Import String|r")
        local sub = copyFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        sub:SetPoint("TOPLEFT", 14, -30); copyFrame.sub = sub
        local ebBg = CreateFrame("Frame", nil, copyFrame, "BackdropTemplate")
        ebBg:SetPoint("TOPLEFT", 14, -50); ebBg:SetPoint("BOTTOMRIGHT", -14, 42)
        ebBg:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        ebBg:SetBackdropColor(0.047, 0.055, 0.075, 1); ebBg:SetBackdropBorderColor(0.220, 0.259, 0.329, 1)
        local eb = CreateFrame("EditBox", nil, ebBg)
        eb:SetMultiLine(true); eb:SetFontObject(ChatFontNormal)
        eb:SetPoint("TOPLEFT", 6, -6); eb:SetPoint("BOTTOMRIGHT", -6, 6)
        eb:SetAutoFocus(true); eb:SetScript("OnEscapePressed", function() copyFrame:Hide() end)
        copyFrame.editBox = eb
        local closeBtn = CreateFrame("Button", nil, copyFrame, "UIPanelButtonTemplate")
        closeBtn:SetSize(90, 24); closeBtn:SetPoint("BOTTOMRIGHT", -14, 10); closeBtn:SetText("Close")
        closeBtn:SetScript("OnClick", function() copyFrame:Hide() end)
    end
    copyFrame.sub:SetText(subtitle or "Press Ctrl+C, then paste into Auctionator > Shopping > Import")
    copyFrame:Show(); copyFrame.editBox:SetText(str); copyFrame.editBox:HighlightText(); copyFrame.editBox:SetFocus()
end

function FP.ShowImportStringPopup(mode)
    FP.ShowRawImportPopup(FP.BuildAuctionatorImportString(mode), "Press Ctrl+C, then paste into Auctionator > Shopping > Import")
end
