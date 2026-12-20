local addonName, FP = ...

local pickerFrame
local allSpellIcons = nil
local allItemIcons = nil
local currentFilter = "all"   -- "all" | "items" | "spells"
local currentList = {}
local currentPage = 1
local currentCallback = nil

local COLS = 10
local ROWS = 6
local PER_PAGE = COLS * ROWS

-- Curated fallback list in case macro icon APIs are restricted or empty
local FALLBACK_MACRO_ICONS = {
    "Interface\\Icons\\INV_Potion_97", "Interface\\Icons\\INV_Potion_41", "Interface\\Icons\\INV_Potion_62",
    "Interface\\Icons\\INV_Potion_48", "Interface\\Icons\\INV_Potion_32", "Interface\\Icons\\INV_Potion_45",
    "Interface\\Icons\\INV_Potion_23", "Interface\\Icons\\INV_Potion_25", "Interface\\Icons\\INV_Potion_46",
    "Interface\\Icons\\INV_Potion_60", "Interface\\Icons\\INV_Potion_61", "Interface\\Icons\\INV_Potion_66",
    "Interface\\Icons\\INV_Potion_76", "Interface\\Icons\\INV_Potion_54", "Interface\\Icons\\INV_Potion_100",
    "Interface\\Icons\\INV_Potion_105", "Interface\\Icons\\INV_Potion_92", "Interface\\Icons\\INV_Potion_24",
    "Interface\\Icons\\INV_Potion_22", "Interface\\Icons\\INV_Potion_20", "Interface\\Icons\\INV_Potion_83",
    "Interface\\Icons\\INV_Misc_Food_15", "Interface\\Icons\\INV_Misc_Food_14", "Interface\\Icons\\INV_Misc_Food_17",
    "Interface\\Icons\\INV_Misc_Food_64", "Interface\\Icons\\INV_Misc_Food_70", "Interface\\Icons\\INV_Misc_Fish_13",
    "Interface\\Icons\\INV_Drink_15", "Interface\\Icons\\INV_Drink_04", "Interface\\Icons\\INV_Drink_05",
    "Interface\\Icons\\INV_Stone_02", "Interface\\Icons\\INV_Stone_SharpeningStone_05", "Interface\\Icons\\INV_Stone_WeightStone_05",
    "Interface\\Icons\\INV_Misc_MonsterScales_11", "Interface\\Icons\\INV_Misc_MonsterScales_07", "Interface\\Icons\\INV_Misc_MonsterScales_17",
    "Interface\\Icons\\INV_Scroll_01", "Interface\\Icons\\INV_Scroll_07", "Interface\\Icons\\INV_Misc_Candle_02",
    "Interface\\Icons\\INV_Ammo_Arrow_02", "Interface\\Icons\\INV_Ammo_Bullet_03", "Interface\\Icons\\INV_Misc_Rune_04",
    "Interface\\Icons\\Spell_Holy_WordFortitude", "Interface\\Icons\\Spell_Holy_DivineSpirit", "Interface\\Icons\\Spell_Holy_MagicalSentry",
    "Interface\\Icons\\Spell_Nature_Regeneration", "Interface\\Icons\\Spell_Magic_MageArmor", "Interface\\Icons\\Spell_Holy_FistOfJustice",
    "Interface\\Icons\\Spell_Holy_SealOfWisdom", "Interface\\Icons\\Ability_Warrior_BattleShout", "Interface\\Icons\\Ability_TrueShot",
    "Interface\\Icons\\Spell_Shadow_AntiShadow", "Interface\\Icons\\Spell_Fire_SelfDestruct", "Interface\\Icons\\Ability_Poisons",
    "Interface\\Icons\\Ability_Hunter_BeastCall", "Interface\\Icons\\INV_Misc_Bag_08",
}

local function LoadIconPools()
    if allSpellIcons and allItemIcons then return end
    allSpellIcons = {}
    allItemIcons = {}

    if GetMacroIcons then
        local ok, res = pcall(GetMacroIcons, allSpellIcons)
        if ok and type(res) == "table" and #allSpellIcons == 0 then
            allSpellIcons = res
        end
    end
    if GetMacroItemIcons then
        local ok, res = pcall(GetMacroItemIcons, allItemIcons)
        if ok and type(res) == "table" and #allItemIcons == 0 then
            allItemIcons = res
        end
    end

    if #allSpellIcons == 0 and #allItemIcons == 0 then
        for _, tex in ipairs(FALLBACK_MACRO_ICONS) do
            table.insert(allItemIcons, tex)
        end
    end
end

local function RebuildFilteredList(searchQuery)
    LoadIconPools()
    wipe(currentList)
    local q = strtrim(searchQuery or "")

    -- Direct lookup: numeric fileID, item name, or spell name jumps straight to that icon first
    if q ~= "" then
        local num = tonumber(q)
        if num and num > 0 then
            table.insert(currentList, num)
        else
            local getItemInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
            if getItemInstant then
                local ok, _, _, _, _, icon = pcall(getItemInstant, q)
                if ok and icon then table.insert(currentList, icon) end
            end
            local getItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
            if getItemInfo then
                local ok, _, _, _, _, _, _, _, _, _, tex = pcall(getItemInfo, q)
                if ok and tex and currentList[1] ~= tex then table.insert(currentList, tex) end
            end
            if C_Spell and C_Spell.GetSpellTexture then
                local ok, tex = pcall(C_Spell.GetSpellTexture, q)
                if ok and tex then table.insert(currentList, tex) end
            elseif GetSpellTexture then
                local ok, tex = pcall(GetSpellTexture, q)
                if ok and tex then table.insert(currentList, tex) end
            end
        end
    end

    local lowerQ = string.lower(q)
    local function AppendPool(pool)
        for _, icon in ipairs(pool) do
            if lowerQ == "" then
                table.insert(currentList, icon)
            elseif type(icon) == "string" and string.find(string.lower(icon), lowerQ, 1, true) then
                table.insert(currentList, icon)
            elseif type(icon) == "number" and tostring(icon) == lowerQ then
                table.insert(currentList, icon)
            end
        end
    end

    if currentFilter == "items" then
        AppendPool(allItemIcons)
    elseif currentFilter == "spells" then
        AppendPool(allSpellIcons)
    else
        AppendPool(allItemIcons)
        AppendPool(allSpellIcons)
    end

    currentPage = 1
end

local function RenderPage()
    if not pickerFrame then return end
    local totalPages = math.max(1, math.ceil(#currentList / PER_PAGE))
    if currentPage > totalPages then currentPage = totalPages end
    if currentPage < 1 then currentPage = 1 end

    local startIdx = (currentPage - 1) * PER_PAGE + 1
    for i = 1, PER_PAGE do
        local btn = pickerFrame.gridBtns[i]
        local tex = currentList[startIdx + i - 1]
        if tex then
            btn._icon = tex
            btn.tex:SetTexture(tex)
            btn:Show()
        else
            btn._icon = nil
            btn:Hide()
        end
    end

    pickerFrame.pageText:SetText(string.format("Page %d / %d  (%d icons)", currentPage, totalPages, #currentList))

    for _, fb in ipairs(pickerFrame.filterBtns) do
        if fb._id == currentFilter then
            fb:SetBackdropBorderColor(0.243, 0.878, 0.510, 1)
            fb.label:SetText("|cff3ee082" .. fb._text .. "|r")
        else
            fb:SetBackdropBorderColor(0.220, 0.259, 0.329, 1)
            fb.label:SetText(fb._text)
        end
    end
end

local function StyleBox(f, bgR, bgG, bgB, bgA, bdR, bdG, bdB)
    f:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    f:SetBackdropColor(bgR or 0.067, bgG or 0.075, bgB or 0.094, bgA or 0.98)
    f:SetBackdropBorderColor(bdR or 0.710, bdG or 0.537, bdB or 0.220, 0.95)
end

local function MakeBtn(parent, w, h, text, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    StyleBox(b, 0.14, 0.17, 0.23, 1, 0.30, 0.37, 0.47)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER")
    fs:SetText(text)
    b.label = fs
    b:SetScript("OnClick", onClick)
    return b
end

function FP.OpenIconPicker(onSelect)
    currentCallback = onSelect

    if not pickerFrame then
        pickerFrame = CreateFrame("Frame", "ForeverPrepIconPicker", UIParent, "BackdropTemplate")
        pickerFrame:SetSize(432, 368)
        pickerFrame:SetPoint("CENTER")
        pickerFrame:SetFrameStrata("DIALOG")
        pickerFrame:SetMovable(true)
        pickerFrame:EnableMouse(true)
        pickerFrame:RegisterForDrag("LeftButton")
        pickerFrame:SetScript("OnDragStart", pickerFrame.StartMoving)
        pickerFrame:SetScript("OnDragStop", pickerFrame.StopMovingOrSizing)
        StyleBox(pickerFrame, 0.07, 0.08, 0.11, 0.98, 0.32, 0.40, 0.50)

        local title = pickerFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOPLEFT", 14, -12)
        title:SetText("|cff3ee082Select Custom Icon|r  |cff8d98ab(Macro Icons)|r")

        local closeBtn = MakeBtn(pickerFrame, 24, 22, "X", function() pickerFrame:Hide() end)
        closeBtn:SetPoint("TOPRIGHT", -10, -10)

        -- Filter tabs
        pickerFrame.filterBtns = {}
        local filters = {
            { id = "all",    text = "All" },
            { id = "items",  text = "Items" },
            { id = "spells", text = "Spells" },
        }
        for i, flt in ipairs(filters) do
            local fb = MakeBtn(pickerFrame, 58, 22, flt.text, function()
                currentFilter = flt.id
                RebuildFilteredList(pickerFrame.searchBox:GetText())
                RenderPage()
            end)
            fb._id = flt.id
            fb._text = flt.text
            fb:SetPoint("TOPLEFT", 14 + (i - 1) * 62, -38)
            table.insert(pickerFrame.filterBtns, fb)
        end

        -- Search input (item name, spell name, or numeric fileID)
        local sbBg = CreateFrame("Frame", nil, pickerFrame, "BackdropTemplate")
        sbBg:SetSize(150, 22)
        sbBg:SetPoint("TOPLEFT", 204, -38)
        StyleBox(sbBg, 0.04, 0.05, 0.08, 1, 0.25, 0.31, 0.40)

        local sb = CreateFrame("EditBox", nil, sbBg)
        sb:SetFontObject(ChatFontNormal)
        sb:SetPoint("TOPLEFT", 5, -3)
        sb:SetPoint("BOTTOMRIGHT", -5, 3)
        sb:SetAutoFocus(false)
        sb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        sb:SetScript("OnEnterPressed", function(self)
            self:ClearFocus()
            RebuildFilteredList(self:GetText())
            RenderPage()
        end)
        pickerFrame.searchBox = sb

        local findBtn = MakeBtn(pickerFrame, 52, 22, "Find", function()
            RebuildFilteredList(pickerFrame.searchBox:GetText())
            RenderPage()
        end)
        findBtn:SetPoint("LEFT", sbBg, "RIGHT", 6, 0)

        -- Icon grid (10 x 6)
        pickerFrame.gridBtns = {}
        local startX, startY = 14, -70
        for i = 1, PER_PAGE do
            local col = (i - 1) % COLS
            local row = math.floor((i - 1) / COLS)
            local btn = CreateFrame("Button", nil, pickerFrame, "BackdropTemplate")
            btn:SetSize(36, 36)
            btn:SetPoint("TOPLEFT", startX + col * 40, startY - row * 40)
            StyleBox(btn, 0.05, 0.06, 0.08, 1, 0.22, 0.27, 0.35)

            local tex = btn:CreateTexture(nil, "ARTWORK")
            tex:SetPoint("TOPLEFT", 2, -2)
            tex:SetPoint("BOTTOMRIGHT", -2, 2)
            tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            btn.tex = tex

            btn:SetScript("OnEnter", function(self)
                self:SetBackdropBorderColor(0.886, 0.718, 0.357, 1)
                if self._icon then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:AddLine("Icon ID / Path", 1, 1, 1)
                    GameTooltip:AddLine(tostring(self._icon), 0.7, 0.85, 0.95)
                    GameTooltip:Show()
                end
            end)
            btn:SetScript("OnLeave", function(self)
                self:SetBackdropBorderColor(0.180, 0.212, 0.275, 1)
                GameTooltip:Hide()
            end)
            btn:SetScript("OnClick", function(self)
                if self._icon and currentCallback then
                    currentCallback(self._icon)
                end
                pickerFrame:Hide()
            end)
            pickerFrame.gridBtns[i] = btn
        end

        -- Mouse wheel paging
        pickerFrame:EnableMouseWheel(true)
        pickerFrame:SetScript("OnMouseWheel", function(_, delta)
            if delta < 0 then
                currentPage = currentPage + 1
            else
                currentPage = currentPage - 1
            end
            RenderPage()
        end)

        -- Footer pager + Reset to Auto
        local prevBtn = MakeBtn(pickerFrame, 60, 24, "< Prev", function()
            currentPage = currentPage - 1
            RenderPage()
        end)
        prevBtn:SetPoint("BOTTOMLEFT", 14, 12)

        local nextBtn = MakeBtn(pickerFrame, 60, 24, "Next >", function()
            currentPage = currentPage + 1
            RenderPage()
        end)
        nextBtn:SetPoint("LEFT", prevBtn, "RIGHT", 6, 0)

        local pageText = pickerFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        pageText:SetPoint("LEFT", nextBtn, "RIGHT", 10, 0)
        pickerFrame.pageText = pageText

        local autoBtn = MakeBtn(pickerFrame, 96, 24, "Reset to Auto", function()
            if currentCallback then currentCallback(nil) end
            pickerFrame:Hide()
        end)
        autoBtn:SetPoint("BOTTOMRIGHT", -14, 12)
    end

    pickerFrame.searchBox:SetText("")
    RebuildFilteredList("")
    RenderPage()
    pickerFrame:Show()
end
