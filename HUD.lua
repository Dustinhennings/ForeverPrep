local addonName, FP = ...

local MAX_HUD_BUTTONS = 30
local MAX_STOCK_BUTTONS = 16

local hudAnchor, hudHeader
local stockAnchor, stockHeader
local hudButtons = {}
local stockButtons = {}
local launcherBtn

local function CreateBorder(frame, r, g, b, a)
    local border = {}
    local edges = {
        { "TOPLEFT", "TOPRIGHT", 0, 0, nil, 2 },
        { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 0, nil, 2 },
        { "TOPLEFT", "BOTTOMLEFT", 0, 0, 2, nil },
        { "TOPRIGHT", "BOTTOMRIGHT", 0, 0, 2, nil },
    }
    for i, e in ipairs(edges) do
        local tex = frame:CreateTexture(nil, "OVERLAY")
        tex:SetColorTexture(r, g, b, a)
        tex:SetPoint(e[1], frame, e[1], 0, 0)
        tex:SetPoint(e[2], frame, e[2], 0, 0)
        if e[5] then tex:SetWidth(e[5]) end
        if e[6] then tex:SetHeight(e[6]) end
        border[i] = tex
    end
    frame._fpBorder = border
end

local function SetBorderColor(frame, r, g, b, a)
    if not frame._fpBorder then return end
    for _, tex in ipairs(frame._fpBorder) do
        tex:SetColorTexture(r, g, b, a or 1)
    end
end

local function ApplyDriverToFrame(frame, enabled)
    if not frame or InCombatLockdown() then return end
    if not enabled or not ForeverPrepCharDB or not ForeverPrepCharDB.hudEnabled then
        RegisterStateDriver(frame, "visibility", "hide")
        return
    end
    local mode = ForeverPrepCharDB.hudMode or "always"
    if FP.testMode or not ForeverPrepCharDB.hudLocked then
        RegisterStateDriver(frame, "visibility", "[combat] hide; show")
    elseif mode == "raid" then
        RegisterStateDriver(frame, "visibility", "[combat] hide; [group:raid] show; hide")
    elseif mode == "group" then
        RegisterStateDriver(frame, "visibility", "[combat] hide; [group] show; hide")
    else
        RegisterStateDriver(frame, "visibility", "[combat] hide; show")
    end
end

function FP.ApplyHUDStateDriver()
    ApplyDriverToFrame(hudAnchor, true)
    local split = ForeverPrepCharDB and ForeverPrepCharDB.layout and ForeverPrepCharDB.layout.splitLowStock
    ApplyDriverToFrame(stockAnchor, split and ForeverPrepCharDB.showLowStockHUD)
end

local function CreateHUDButton(parent, namePrefix, index)
    local btn = CreateFrame("Button", namePrefix .. index, parent, "SecureActionButtonTemplate")
    btn:SetSize(40, 40)
    btn:RegisterForClicks("AnyUp", "AnyDown")

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.06, 0.08, 0.9)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", -2, 2)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    btn.icon = icon

    local topText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    topText:SetPoint("TOP", btn, "TOP", 0, -2)
    topText:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    btn.topText = topText

    local countText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    countText:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 2)
    countText:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
    btn.countText = countText

    local tagText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    tagText:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 2, 2)
    tagText:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    btn.tagText = tagText

    CreateBorder(btn, 0.95, 0.35, 0.35, 0.95)

    btn:SetScript("OnEnter", function(self)
        if not self._entry then return end
        local e = self._entry
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(e.label or e.name, 1, 1, 1)
        if e.note then GameTooltip:AddLine(e.note, 0.72, 0.80, 0.90) end
        if self._state == "MISSING" then
            GameTooltip:AddLine("Status: MISSING", 1, 0.35, 0.35)
        elseif self._state == "LOW_TIME" then
            GameTooltip:AddLine("Status: Expiring (" .. FP.FormatTimeShort(self._remSec) .. ")", 1, 0.78, 0.25)
        elseif self._state == "STOCK_LOW" then
            GameTooltip:AddLine("Status: Low Bag Stock!", 1, 0.60, 0.20)
        end
        if e.kind ~= "buff" and not e.isBuffOnly then
            local bag, tgt = self._bagCount or 0, self._target or 0
            local bankExtra = math.max(0, FP.GetTotalWithBankCount(e) - bag)
            local stockLine = string.format("Bags: %d / %d", bag, tgt)
            if bankExtra > 0 then stockLine = stockLine .. string.format("  (Bank: +%d)", bankExtra) end
            if e.turnin then
                local ready = FP.GetTurninReadyCount(e)
                if ready > 0 then stockLine = stockLine .. string.format("  (Turn-in mats: +%d)", ready) end
            end
            GameTooltip:AddLine(stockLine, bag < tgt and 1 or 0.43, bag < tgt and 0.75 or 0.91, bag < tgt and 0.25 or 0.72)
            if not e.bagOnly and bag > 0 then
                if e.targetUnit == "pet" then GameTooltip:AddLine("Left-Click: Cast on Pet", 0.43, 0.91, 0.72)
                elseif e.weaponSlot then GameTooltip:AddLine("Left-Click: Apply to " .. e.weaponSlot, 0.43, 0.91, 0.72)
                else GameTooltip:AddLine("Left-Click: Use from bags", 0.43, 0.91, 0.72) end
            elseif not e.bagOnly and bag == 0 then
                GameTooltip:AddLine("Out of stock — restock via /prep ah", 1, 0.4, 0.4)
            end
        else
            GameTooltip:AddLine("Ask raid / self-cast to rebuff", 0.65, 0.78, 0.95)
        end
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    btn:Hide()
    return btn
end

local function CreateAnchorBar(frameName, headerTitle, posKey)
    local anchor = CreateFrame("Frame", frameName, UIParent)
    anchor:SetSize(220, 62)
    anchor:SetFrameStrata("MEDIUM")
    anchor:SetMovable(true)
    anchor:SetClampedToScreen(true)
    local pos = ForeverPrepCharDB[posKey]
    anchor:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)

    local header = CreateFrame("Frame", nil, anchor, "BackdropTemplate")
    header:SetHeight(18)
    header:SetPoint("TOPLEFT", anchor, "TOPLEFT", 0, 0)
    header:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", 0, 0)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    header:SetBackdropColor(0.08, 0.11, 0.15, 0.92)
    header:SetBackdropBorderColor(0.43, 0.91, 0.72, 0.85)
    local ht = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ht:SetPoint("CENTER"); ht:SetText(headerTitle)

    header:SetScript("OnDragStart", function()
        if not ForeverPrepCharDB.hudLocked and not InCombatLockdown() then anchor:StartMoving() end
    end)
    header:SetScript("OnDragStop", function()
        anchor:StopMovingOrSizing()
        local p, _, rp, x, y = anchor:GetPoint()
        ForeverPrepCharDB[posKey] = { point = p, relPoint = rp, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
    end)
    return anchor, header
end

local function CreateLauncher()
    launcherBtn = CreateFrame("Button", "ForeverPrepLauncher", UIParent, "BackdropTemplate")
    launcherBtn:SetSize(46, 24); launcherBtn:SetFrameStrata("MEDIUM")
    launcherBtn:SetMovable(true); launcherBtn:EnableMouse(true); launcherBtn:RegisterForDrag("LeftButton"); launcherBtn:SetClampedToScreen(true)
    local pos = ForeverPrepCharDB.launcherPos
    launcherBtn:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
    launcherBtn:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    launcherBtn:SetBackdropColor(0.08, 0.10, 0.14, 0.92); launcherBtn:SetBackdropBorderColor(0.43, 0.91, 0.72, 0.85)
    local lbl = launcherBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lbl:SetPoint("CENTER"); lbl:SetText("|cff6ee7b7FP|r")
    launcherBtn.label = lbl

    launcherBtn:SetScript("OnDragStart", function(self) self:StartMoving() end)
    launcherBtn:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        ForeverPrepCharDB.launcherPos = { point = p, relPoint = rp, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
    end)
    launcherBtn:SetScript("OnClick", function()
        if IsShiftKeyDown() then FP.SyncToAuctionator(ForeverPrepCharDB.ahMode or "smart")
        elseif FP.ToggleUI then FP.ToggleUI() end
    end)
    launcherBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cff6ee7b7ForeverPrep|r v" .. FP.VERSION, 1, 1, 1)
        GameTooltip:AddLine("Left-Click: Open Prep & Checklist", 0.85, 0.9, 0.95)
        GameTooltip:AddLine("Shift-Click: Sync AH Shopping List", 0.43, 0.91, 0.72)
        GameTooltip:AddLine("Drag: Move button", 0.6, 0.65, 0.72)
        GameTooltip:Show()
    end)
    launcherBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    launcherBtn:SetShown(ForeverPrepCharDB.showLauncher == true)
end

function FP.UpdateLauncherVisibility()
    if launcherBtn and ForeverPrepCharDB then launcherBtn:SetShown(ForeverPrepCharDB.showLauncher == true) end
end

function FP.InitHUD()
    if hudAnchor then return end
    hudAnchor, hudHeader = CreateAnchorBar("ForeverPrepHUDAnchor", "|cff6ee7b7ForeverPrep HUD|r (Drag)", "hudPos")
    stockAnchor, stockHeader = CreateAnchorBar("ForeverPrepStockAnchor", "|cfffb923cLow Stock Bar|r (Drag)", "stockPos")
    for i = 1, MAX_HUD_BUTTONS do hudButtons[i] = CreateHUDButton(hudAnchor, "ForeverPrepHUDButton", i) end
    for i = 1, MAX_STOCK_BUTTONS do stockButtons[i] = CreateHUDButton(stockAnchor, "ForeverPrepStockButton", i) end
    CreateLauncher()
    FP.ApplyHUDStateDriver()
end

function FP.FlashHUD()
    if not hudAnchor or InCombatLockdown() then return end
    if UIFrameFlash then pcall(UIFrameFlash, hudAnchor, 0.25, 0.25, 1.5, true, 0, 0) end
end

local function CategoryPriority(entry, state)
    if state == "STOCK_LOW" then return 60 end
    if entry.kind == "buff" then return 10 end
    if entry.slot == "flask" then return 20 end
    if entry.targetUnit == "pet" then return 50 end
    if entry.slot == "food" or entry.slot == "alcohol" or entry.slot == "blasted" or entry.weaponSlot then return 40 end
    return 30
end

local function SortQueue(queue, sortMode)
    if sortMode == "actionable" then
        table.sort(queue, function(a, b)
            local aAct = (a.entry.kind ~= "buff" and not a.entry.isBuffOnly and not a.entry.bagOnly and a.bagCount > 0) and 1 or (a.entry.kind == "buff" and 2 or 3)
            local bAct = (b.entry.kind ~= "buff" and not b.entry.isBuffOnly and not b.entry.bagOnly and b.bagCount > 0) and 1 or (b.entry.kind == "buff" and 2 or 3)
            if aAct ~= bAct then return aAct < bAct end
            return a.origIdx < b.origIdx
        end)
    elseif sortMode == "urgency" then
        local rank = { LOW_TIME = 1, MISSING = 2, STOCK_LOW = 3, ACTIVE = 4, STOCK_OK = 5 }
        table.sort(queue, function(a, b)
            local ra, rb = rank[a.state] or 9, rank[b.state] or 9
            if ra ~= rb then return ra < rb end
            if a.state == "LOW_TIME" and b.state == "LOW_TIME" then return (a.remSec or 0) < (b.remSec or 0) end
            return a.origIdx < b.origIdx
        end)
    else
        table.sort(queue, function(a, b)
            local pa, pb = CategoryPriority(a.entry, a.state), CategoryPriority(b.entry, b.state)
            if pa ~= pb then return pa < pb end
            return a.origIdx < b.origIdx
        end)
    end
end

local function RenderBar(anchor, header, buttons, maxBtns, queue, layout)
    local showHeader = not ForeverPrepCharDB.hudLocked
    header:SetShown(showHeader)

    local iconSize = math.max(24, math.min(64, layout.iconSize or 40))
    local padding  = math.max(-2, math.min(16, layout.padding or 6))
    local perLine  = math.max(1, math.min(20, layout.iconsPerLine or 10))
    local flow, growX, growY = layout.flow or "horizontal", layout.growX or "right", layout.growY or "down"
    local zoom = layout.zoomIcons ~= false

    anchor:SetScale(layout.hudScale or 1.0)
    anchor:SetAlpha(layout.alpha or 1.0)

    local shownCount = math.min(#queue, maxBtns)
    local cols, rows
    if flow == "vertical" then
        rows = math.max(1, math.min(shownCount, perLine))
        cols = math.max(1, math.ceil(shownCount / perLine))
    else
        cols = math.max(1, math.min(shownCount, perLine))
        rows = math.max(1, math.ceil(shownCount / perLine))
    end

    local step = iconSize + padding
    local gridW = math.max(iconSize, cols * step - padding)
    local gridH = math.max(iconSize, rows * step - padding)
    local barW = math.max(showHeader and 200 or iconSize, gridW)
    local headerH = showHeader and 22 or 0
    anchor:SetSize(barW, math.max(24, headerH + gridH))

    for i = 1, maxBtns do
        local btn, item = buttons[i], queue[i]
        if item then
            local e = item.entry
            btn:SetSize(iconSize, iconSize)
            btn._entry, btn._state, btn._remSec, btn._bagCount, btn._target = e, item.state, item.remSec, item.bagCount, item.target
            btn.icon:SetTexture(FP.GetEntryIcon(e))
            if zoom then btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) else btn.icon:SetTexCoord(0, 1, 0, 1) end

            if item.state == "MISSING" then
                if e.kind ~= "buff" and not e.isBuffOnly and item.bagCount == 0 then
                    SetBorderColor(btn, 0.95, 0.22, 0.22, 1); btn.icon:SetDesaturated(true); btn.icon:SetVertexColor(0.7, 0.4, 0.4)
                else
                    SetBorderColor(btn, 0.96, 0.36, 0.36, 1); btn.icon:SetDesaturated(false); btn.icon:SetVertexColor(1, 1, 1)
                end
                btn.topText:SetText("")
            elseif item.state == "LOW_TIME" then
                SetBorderColor(btn, 0.98, 0.75, 0.14, 1); btn.icon:SetDesaturated(false); btn.icon:SetVertexColor(1, 1, 1)
                btn.topText:SetText("|cfffbbf24" .. FP.FormatTimeShort(item.remSec) .. "|r")
            elseif item.state == "STOCK_LOW" then
                SetBorderColor(btn, 0.98, 0.55, 0.16, 1); btn.icon:SetDesaturated(item.bagCount == 0); btn.icon:SetVertexColor(1, 0.9, 0.8)
                btn.topText:SetText("|cfffb923cLOW|r")
            else
                SetBorderColor(btn, 0.43, 0.91, 0.72, 0.95); btn.icon:SetDesaturated(false); btn.icon:SetVertexColor(1, 1, 1)
                btn.topText:SetText("|cff6ee7b7OK|r")
            end

            if e.kind ~= "buff" and not e.isBuffOnly then
                local low = item.target > 0 and item.bagCount < item.target
                btn.countText:SetText((low and "|cffff6b6b" or "|cffffffff") .. tostring(item.bagCount) .. "|r")
            else
                btn.countText:SetText("")
            end

            if e.weaponSlot then btn.tagText:SetText("|cff93c5fd" .. e.weaponSlot .. "|r")
            elseif e.targetUnit == "pet" then btn.tagText:SetText("|cfffde047PET|r")
            else btn.tagText:SetText("") end

            if e.kind ~= "buff" and not e.isBuffOnly and not e.bagOnly then
                if e.weaponSlot == "MH" then
                    btn:SetAttribute("type1", "macro"); btn:SetAttribute("macrotext1", "/use " .. e.name .. "\n/use 16"); btn:SetAttribute("item1", nil)
                elseif e.weaponSlot == "OH" then
                    btn:SetAttribute("type1", "macro"); btn:SetAttribute("macrotext1", "/use " .. e.name .. "\n/use 17"); btn:SetAttribute("item1", nil)
                elseif e.targetUnit == "pet" then
                    btn:SetAttribute("type1", "macro"); btn:SetAttribute("macrotext1", "/use [@pet] " .. e.name); btn:SetAttribute("item1", nil)
                else
                    btn:SetAttribute("type1", "item"); btn:SetAttribute("item1", e.name); btn:SetAttribute("macrotext1", nil)
                end
            else
                btn:SetAttribute("type1", nil); btn:SetAttribute("item1", nil); btn:SetAttribute("macrotext1", nil)
            end

            local col, row
            if flow == "vertical" then
                row = (i - 1) % perLine; col = math.floor((i - 1) / perLine)
            else
                col = (i - 1) % perLine; row = math.floor((i - 1) / perLine)
            end

            local rowItems = (flow == "horizontal") and math.min(perLine, math.max(1, shownCount - row * perLine)) or cols
            local rowWidth = rowItems * step - padding
            local xPos = (growX == "left" and (barW - iconSize - col * step))
                or (growX == "center" and ((barW - rowWidth) / 2 + col * step))
                or (col * step)
            local yPos = (growY == "up") and -(headerH + (rows - 1 - row) * step) or -(headerH + row * step)

            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", anchor, "TOPLEFT", xPos, yPos)
            btn:Show()
        else
            btn:Hide()
        end
    end
    return shownCount
end

function FP.UpdateHUD()
    if not hudAnchor or not ForeverPrepCharDB then return end
    if InCombatLockdown() then FP.pendingHUDRefresh = true; return end

    FP.ApplyHUDStateDriver()
    local splitLowStock = ForeverPrepCharDB.layout and ForeverPrepCharDB.layout.splitLowStock == true
    local mainLayout = FP.GetBarLayout("main")
    local stockLayout = FP.GetBarLayout("stock")
    local mainQueue, stockQueue, idx = {}, {}, 0

    for _, entry in ipairs(FP.GetActiveTrackedEntries()) do
        idx = idx + 1
        local state, remSec, bagCount, target = FP.EvaluateEntry(entry)
        if state ~= "NO_PET" then
            local rec = { origIdx = idx, entry = entry, state = state, remSec = remSec, bagCount = bagCount, target = target }
            if entry.bagOnly then
                if FP.testMode or (state == "STOCK_LOW" and ForeverPrepCharDB.showLowStockHUD) then
                    table.insert(splitLowStock and stockQueue or mainQueue, rec)
                end
            elseif FP.testMode or state == "MISSING" or state == "LOW_TIME" then
                table.insert(mainQueue, rec)
            end
        end
    end

    SortQueue(mainQueue, mainLayout.sortMode or "category")
    SortQueue(stockQueue, stockLayout.sortMode or "urgency")

    local mainCount = RenderBar(hudAnchor, hudHeader, hudButtons, MAX_HUD_BUTTONS, mainQueue, mainLayout)
    local stockCount = (splitLowStock and ForeverPrepCharDB.showLowStockHUD) and RenderBar(stockAnchor, stockHeader, stockButtons, MAX_STOCK_BUTTONS, stockQueue, stockLayout) or 0

    if launcherBtn and launcherBtn.label then
        local total = mainCount + stockCount
        launcherBtn.label:SetText((total > 0 and not FP.testMode) and ("|cffff6b6bFP:" .. total .. "|r") or "|cff6ee7b7FP|r")
    end
end
