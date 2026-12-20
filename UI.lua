local addonName, FP = ...

local activeTab = "slots"
local tabButtons, compButtons, panelMap = {}, {}, {}
local summaryMissingText, summaryStockText, hudToggleBtn, testHudBtn, lockHudBtn
local profileDropBtn, saveProfBtn, saveAsProfBtn, delProfBtn
local classDropBtn, specDropBtn, tierStdBtn, tierSwtBtn, loadPresetBtn, resetStockBtn
local pendingClass, pendingSpec, pendingTier
local dropdownFrame, profilePopup

local T = FP.THEME or {
    bgDark       = { 0.067, 0.075, 0.094, 0.97 },
    bgCard       = { 0.098, 0.114, 0.149, 0.96 },
    bgRow        = { 0.090, 0.106, 0.141, 0.95 },
    bgRowAlt     = { 0.075, 0.088, 0.118, 0.95 },
    bgRowHover   = { 0.129, 0.157, 0.208, 0.98 },
    bgBtn        = { 0.125, 0.149, 0.196, 1.00 },
    bgBtnHover   = { 0.169, 0.204, 0.267, 1.00 },
    bgInput      = { 0.047, 0.055, 0.075, 1.00 },
    bgEmerald    = { 0.078, 0.184, 0.141, 1.00 },
    bgAmber      = { 0.188, 0.133, 0.055, 0.96 },
    bdSlate      = { 0.220, 0.259, 0.329, 1.00 },
    bdSubtle     = { 0.165, 0.196, 0.255, 0.95 },
    bdGold       = { 0.710, 0.537, 0.220, 0.95 },
    bdGoldBright = { 0.886, 0.718, 0.357, 1.00 },
    bdEmerald    = { 0.243, 0.878, 0.510, 0.95 },
    bdAmber      = { 0.961, 0.651, 0.137, 0.95 },
    bdCrimson    = { 0.910, 0.329, 0.329, 0.95 },
}

local function StyleFrame(f, bg, bd)
    bg = bg or T.bgDark
    bd = bd or T.bdSlate
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    f:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
    f:SetBackdropBorderColor(bd[1], bd[2], bd[3], bd[4] or 1)
end

local function CreateBtn(parent, w, h, text, onClick, style)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    b._style = style or "default"
    if style == "emerald" then
        StyleFrame(b, T.bgEmerald, T.bdEmerald)
    elseif style == "gold" then
        StyleFrame(b, { 0.16, 0.13, 0.07, 1 }, T.bdGold)
    elseif style == "danger" then
        StyleFrame(b, { 0.18, 0.09, 0.10, 1 }, { 0.48, 0.22, 0.24, 1 })
    else
        StyleFrame(b, T.bgBtn, T.bdSlate)
    end
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER"); fs:SetText(text)
    b.label = fs

    b:SetScript("OnEnter", function(self)
        if self._style == "emerald" then
            self:SetBackdropColor(0.11, 0.26, 0.19, 1)
            self:SetBackdropBorderColor(0.32, 0.95, 0.58, 1)
        elseif self._style == "gold" then
            self:SetBackdropColor(0.24, 0.19, 0.10, 1)
            self:SetBackdropBorderColor(T.bdGoldBright[1], T.bdGoldBright[2], T.bdGoldBright[3], 1)
        elseif self._style == "danger" then
            self:SetBackdropColor(0.28, 0.12, 0.13, 1)
            self:SetBackdropBorderColor(T.bdCrimson[1], T.bdCrimson[2], T.bdCrimson[3], 1)
        else
            self:SetBackdropColor(T.bgBtnHover[1], T.bgBtnHover[2], T.bgBtnHover[3], 1)
            self:SetBackdropBorderColor(T.bdGoldBright[1], T.bdGoldBright[2], T.bdGoldBright[3], 0.95)
        end
    end)
    b:SetScript("OnLeave", function(self)
        if self._active then return end
        if self._style == "emerald" then
            self:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
            self:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 0.95)
        elseif self._style == "gold" then
            self:SetBackdropColor(0.16, 0.13, 0.07, 1)
            self:SetBackdropBorderColor(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.95)
        elseif self._style == "danger" then
            self:SetBackdropColor(0.18, 0.09, 0.10, 1)
            self:SetBackdropBorderColor(0.48, 0.22, 0.24, 1)
        else
            self:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
            self:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
        end
    end)
    b:SetScript("OnClick", onClick)
    return b
end

local function CreateFramedIcon(parent, size)
    local holder = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    holder:SetSize(size, size)
    StyleFrame(holder, { 0.04, 0.05, 0.07, 1 }, T.bdGold)
    local tex = holder:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 1, -1)
    tex:SetPoint("BOTTOMRIGHT", -1, 1)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    holder.tex = tex
    return holder
end

local function CreateStockBar(parent, width, height)
    local bar = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    bar:SetSize(width, height)
    StyleFrame(bar, { 0.04, 0.05, 0.07, 0.95 }, { 0.18, 0.21, 0.27, 0.95 })
    local fill = bar:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", 1, -1)
    fill:SetPoint("BOTTOMLEFT", 1, 1)
    fill:SetWidth(1)
    fill:SetColorTexture(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 0.85)
    bar.fill = fill
    bar._maxW = width - 2
    bar.SetProgress = function(self, have, target)
        if not target or target <= 0 then
            self:Hide()
            return
        end
        self:Show()
        local pct = math.max(0, math.min(1, (have or 0) / target))
        if pct <= 0 then
            self.fill:SetWidth(2)
            self.fill:SetColorTexture(T.bdCrimson[1], T.bdCrimson[2], T.bdCrimson[3], 0.85)
        elseif pct < 1 then
            self.fill:SetWidth(math.max(2, math.floor(self._maxW * pct + 0.5)))
            self.fill:SetColorTexture(T.bdAmber[1], T.bdAmber[2], T.bdAmber[3], 0.88)
        else
            self.fill:SetWidth(self._maxW)
            self.fill:SetColorTexture(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 0.88)
        end
    end
    return bar
end

local function ApplyZebraHover(row, idx)
    local base = (idx % 2 == 0) and T.bgRowAlt or T.bgRow
    row._baseBg = base
    row:SetBackdropColor(base[1], base[2], base[3], base[4])
    if not row._hoverWired then
        row._hoverWired = true
        row:EnableMouse(true)
        row:SetScript("OnEnter", function(self)
            self:SetBackdropColor(T.bgRowHover[1], T.bgRowHover[2], T.bgRowHover[3], T.bgRowHover[4])
            self:SetBackdropBorderColor(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.72)
        end)
        row:SetScript("OnLeave", function(self)
            local b = self._baseBg or T.bgRow
            self:SetBackdropColor(b[1], b[2], b[3], b[4])
            self:SetBackdropBorderColor(T.bdSubtle[1], T.bdSubtle[2], T.bdSubtle[3], T.bdSubtle[4])
        end)
    end
end

function FP.ShowDropdownMenu(anchorBtn, options, onPick, width)
    if not dropdownFrame then
        dropdownFrame = CreateFrame("Frame", "ForeverPrepDropdownMenu", UIParent, "BackdropTemplate")
        dropdownFrame:SetFrameStrata("FULLSCREEN_DIALOG"); dropdownFrame:EnableMouse(true)
        StyleFrame(dropdownFrame, { 0.055, 0.063, 0.082, 0.99 }, T.bdGold)
        dropdownFrame.rows = {}; dropdownFrame:Hide()
    end
    if dropdownFrame:IsShown() and dropdownFrame._anchor == anchorBtn then dropdownFrame:Hide(); return end
    dropdownFrame._anchor = anchorBtn
    local menuW, rowH = width or math.max(196, anchorBtn:GetWidth()), 24
    for _, r in ipairs(dropdownFrame.rows) do r:Hide() end

    for i, opt in ipairs(options) do
        local r = dropdownFrame.rows[i]
        if not r then
            r = CreateFrame("Button", nil, dropdownFrame, "BackdropTemplate")
            r:SetHeight(rowH)
            local tex = r:CreateTexture(nil, "ARTWORK"); tex:SetSize(16, 16); tex:SetPoint("LEFT", 6, 0); tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            r.icon = tex
            local lbl = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); lbl:SetJustifyH("LEFT")
            r.label = lbl
            r:SetScript("OnEnter", function(self)
                self:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" })
                self:SetBackdropColor(0.11, 0.22, 0.18, 0.95)
            end)
            r:SetScript("OnLeave", function(self) self:SetBackdrop(nil) end)
            dropdownFrame.rows[i] = r
        end
        r:SetWidth(menuW - 8); r:ClearAllPoints(); r:SetPoint("TOPLEFT", 4, -4 - (i - 1) * rowH)
        if opt.icon then
            r.icon:SetTexture(opt.icon); r.icon:Show()
            r.label:ClearAllPoints(); r.label:SetPoint("LEFT", 26, 0); r.label:SetWidth(menuW - 34)
        else
            r.icon:Hide()
            r.label:ClearAllPoints(); r.label:SetPoint("LEFT", 8, 0); r.label:SetWidth(menuW - 16)
        end
        r.label:SetText(opt.label .. (opt.sub and ("  |cff8d98ab" .. opt.sub .. "|r") or ""))
        r:SetScript("OnClick", function() dropdownFrame:Hide(); if onPick then onPick(opt.value, opt) end end)
        r:Show()
    end
    dropdownFrame:SetSize(menuW, #options * rowH + 8)
    dropdownFrame:ClearAllPoints(); dropdownFrame:SetPoint("TOPLEFT", anchorBtn, "BOTTOMLEFT", 0, -2)
    dropdownFrame:Show()
end

local function HideDropdown() if dropdownFrame then dropdownFrame:Hide() end end
local function GetClassObj(classId) for _, c in ipairs(FP.CLASSES) do if c.id == classId then return c end end return FP.CLASSES[1] end
local function GetSpecObj(classObj, specId) for _, s in ipairs(classObj.specs) do if s.id == specId then return s end end return classObj.specs[1] end

local function ShowSaveProfilePopup()
    if not profilePopup then
        profilePopup = CreateFrame("Frame", "ForeverPrepProfilePopup", UIParent, "BackdropTemplate")
        profilePopup:SetSize(372, 142)
        profilePopup:SetPoint("CENTER")
        profilePopup:SetFrameStrata("DIALOG")
        profilePopup:SetMovable(true); profilePopup:EnableMouse(true); profilePopup:RegisterForDrag("LeftButton")
        profilePopup:SetScript("OnDragStart", profilePopup.StartMoving)
        profilePopup:SetScript("OnDragStop", profilePopup.StopMovingOrSizing)
        StyleFrame(profilePopup, T.bgDark, T.bdGold)

        local title = profilePopup:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOPLEFT", 14, -12)
        title:SetText("|cff3ee082Save Current Setup as Profile|r")

        local sub = profilePopup:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        sub:SetPoint("TOPLEFT", 14, -30)
        sub:SetText("Example: Barrow 10m (1 Pally), Hyjal Sweaty, Onyxia Farm")

        local bg = CreateFrame("Frame", nil, profilePopup, "BackdropTemplate")
        bg:SetSize(344, 26); bg:SetPoint("TOPLEFT", 14, -54)
        StyleFrame(bg, T.bgInput, T.bdSlate)

        local eb = CreateFrame("EditBox", nil, bg)
        eb:SetFontObject(ChatFontNormal)
        eb:SetPoint("TOPLEFT", 6, -4); eb:SetPoint("BOTTOMRIGHT", -6, 4)
        eb:SetAutoFocus(true)
        eb:SetScript("OnEscapePressed", function() profilePopup:Hide() end)
        eb:SetScript("OnEnterPressed", function(self)
            if FP.SaveProfile(self:GetText()) then profilePopup:Hide() end
        end)
        profilePopup.editBox = eb

        local saveBtn = CreateBtn(profilePopup, 114, 24, "|cff3ee082Save Profile|r", function()
            if FP.SaveProfile(profilePopup.editBox:GetText()) then profilePopup:Hide() end
        end, "emerald")
        saveBtn:SetPoint("BOTTOMRIGHT", -104, 12)

        local cancelBtn = CreateBtn(profilePopup, 84, 24, "Cancel", function() profilePopup:Hide() end)
        cancelBtn:SetPoint("BOTTOMRIGHT", -14, 12)
    end
    profilePopup:Show()
    profilePopup.editBox:SetText(ForeverPrepCharDB.activeProfile or "")
    profilePopup.editBox:HighlightText()
    profilePopup.editBox:SetFocus()
end

-- Shared Missing Raid Buff Replacements Panel
local function BuildMissingCoverBox(parent)
    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    box:SetPoint("TOPLEFT", 0, 0); box:SetPoint("TOPRIGHT", 0, 0)
    StyleFrame(box, T.bgAmber, T.bdGold)

    local hdr = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    hdr:SetPoint("TOPLEFT", 8, -5)
    hdr:SetText("|cffe2b75bMissing Raid Buff Replacements|r  |cff9aa6b8(1-click to slot raid-usable consumable covers)|r")
    box.hdr = hdr

    box.recRows = {}
    for i = 1, 3 do
        local r = CreateFrame("Frame", nil, box)
        r:SetHeight(24)
        r:SetPoint("TOPLEFT", 6, -20 - (i - 1) * 25)
        r:SetPoint("TOPRIGHT", -6, -20 - (i - 1) * 25)

        local txt = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("LEFT", 2, 0); txt:SetWidth(308); txt:SetJustifyH("LEFT")
        r.txt = txt

        r.covBtns = {}
        for j = 1, 3 do
            local cb = CreateBtn(r, 128, 20, "", function(self)
                if self._slot and self._key then
                    FP.SetSlotChoice(self._slot, self._key)
                    local e = FP.CATALOG_BY_KEY[self._key]
                    if e and ForeverPrepCharDB.targets[self._key] == nil then
                        ForeverPrepCharDB.targets[self._key] = e.defaultTarget or 5
                    end
                    FP.Print("Slotted cover consumable: |cff3ee082" .. (e and e.name or self._key) .. "|r")
                    FP.RefreshAll()
                end
            end, "emerald")
            cb:SetPoint("LEFT", (j == 1) and txt or r.covBtns[j - 1], "RIGHT", 6, 0)
            r.covBtns[j] = cb
        end

        local okLbl = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        okLbl:SetPoint("LEFT", txt, "RIGHT", 6, 0)
        okLbl:SetWidth(390); okLbl:SetJustifyH("LEFT")
        r.okLbl = okLbl

        r:Hide()
        box.recRows[i] = r
    end

    box.Update = function()
        local recs = FP.GetMissingBuffRecommendations()
        if #recs == 0 then
            box:Hide()
            return 0
        end

        local shown = math.min(#recs, 3)
        local extra = #recs - shown
        if extra > 0 then
            box.hdr:SetText(string.format("|cffe2b75bMissing Raid Buff Replacements|r  |cff9aa6b8(+%d more off in Raid Comp)|r", extra))
        else
            box.hdr:SetText("|cffe2b75bNon-Stacking Raid Buff Replacements|r  |cff9aa6b8(only shows unlocked covers you aren't already using)|r")
        end

        for i = 1, 3 do
            local r = box.recRows[i]
            local rec = recs[i]
            if rec then
                r.txt:SetText("|cffe85454No " .. rec.label .. ":|r |cffe8dec4" .. (rec.note or "") .. "|r")

                if #rec.unequipped > 0 then
                    r.okLbl:Hide()
                    for j = 1, 3 do
                        local opt = rec.unequipped[j]
                        local cb = r.covBtns[j]
                        if opt then
                            cb._slot, cb._key = opt.slot, opt.key
                            cb.label:SetText("+ " .. opt.btn)
                            cb:Show()
                        else
                            cb:Hide()
                        end
                    end
                else
                    for j = 1, 3 do r.covBtns[j]:Hide() end
                    r.okLbl:SetText("|cff3ee082All suggested cover consumables already slotted!|r")
                    r.okLbl:Show()
                end
                r:Show()
            else
                r:Hide()
            end
        end

        local h = 24 + shown * 25
        box:SetHeight(h)
        box:Show()
        return h + 5
    end

    box:Hide()
    return box
end

-- TAB 1: EXCLUSIVE CONSUMABLE SLOTS
local function BuildSlotsTab(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetPoint("TOPLEFT", 14, -186); p:SetPoint("BOTTOMRIGHT", -14, 52)

    local coverBox = BuildMissingCoverBox(p)
    p.coverBox = coverBox

    local warnBox = CreateFrame("Frame", nil, p, "BackdropTemplate")
    warnBox:SetPoint("TOPLEFT", 0, 0); warnBox:SetPoint("TOPRIGHT", 0, 0); warnBox:SetHeight(24)
    StyleFrame(warnBox, T.bgAmber, T.bdGold)
    local warnText = warnBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    warnText:SetPoint("LEFT", 8, 0); warnText:SetPoint("RIGHT", -8, 0); warnText:SetJustifyH("LEFT")
    p.warnBox, p.warnText = warnBox, warnText

    local sf = CreateFrame("ScrollFrame", "ForeverPrepSlotsScroll", p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, -28); sf:SetPoint("BOTTOMRIGHT", -24, 0)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(714, 10); sf:SetScrollChild(child)
    p.scrollFrame, p.rows = sf, {}

    for i, slot in ipairs(FP.SLOTS) do
        local row = CreateFrame("Frame", nil, child, "BackdropTemplate")
        row:SetSize(714, 34); row:SetPoint("TOPLEFT", 0, -(i - 1) * 36)
        StyleFrame(row, T.bgRow, T.bdSubtle)
        row._slot = slot

        local sLbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        sLbl:SetPoint("LEFT", 10, 0); sLbl:SetWidth(208); sLbl:SetJustifyH("LEFT"); sLbl:SetText("|cffe8dec4" .. slot.label .. "|r")

        local pickBtn = CreateBtn(row, 236, 24, "-- None --", function(self)
            local locked, lockReason = FP.IsSlotLocked(slot.id)
            if locked then FP.Print("|cfff5a623" .. lockReason .. "|r"); return end
            local opts = { { value = "none", label = "|cff8d98ab-- None (Off) --|r" } }
            for _, item in ipairs(FP.GetSlotOptions(slot.id)) do
                table.insert(opts, { value = item.key, label = item.label or item.name, sub = item.coverFor and "|cff3ee082[Cover]|r" or (item.note or ""), icon = FP.GetEntryIcon(item) })
            end
            FP.ShowDropdownMenu(self, opts, function(val) FP.SetSlotChoice(slot.id, val); FP.RefreshAll() end, 350)
        end)
        pickBtn:SetPoint("LEFT", sLbl, "RIGHT", 6, 0)
        pickBtn.label:ClearAllPoints(); pickBtn.label:SetPoint("LEFT", 28, 0); pickBtn.label:SetWidth(198); pickBtn.label:SetJustifyH("LEFT")
        local pIcon = CreateFramedIcon(pickBtn, 19); pIcon:SetPoint("LEFT", 4, 0)
        pickBtn.iconHolder = pIcon; pickBtn.icon = pIcon.tex; row.pickBtn = pickBtn

        local st = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        st:SetPoint("LEFT", pickBtn, "RIGHT", 6, 0); st:SetWidth(82); st:SetJustifyH("CENTER"); row.statusText = st

        local bag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        bag:SetPoint("LEFT", st, "RIGHT", 4, 5); bag:SetWidth(68); bag:SetJustifyH("RIGHT"); row.bagText = bag

        local bar = CreateStockBar(row, 62, 5)
        bar:SetPoint("TOPRIGHT", bag, "BOTTOMRIGHT", 0, -2)
        row.stockBar = bar

        local mBtn = CreateBtn(row, 20, 20, "-", function()
            local e = FP.CATALOG_BY_KEY[FP.GetSlotChoice(slot.id) or ""]
            if not e then return end
            FP.SetTarget(e.key, FP.GetTarget(e) - (IsControlKeyDown() and 100 or (IsShiftKeyDown() and 5 or 1))); FP.RefreshAll()
        end)
        mBtn:SetPoint("LEFT", bag, "RIGHT", 10, -5); row.minusBtn = mBtn

        local tLbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        tLbl:SetPoint("LEFT", mBtn, "RIGHT", 2, 0); tLbl:SetWidth(34); tLbl:SetJustifyH("CENTER"); row.targetText = tLbl

        local pBtn = CreateBtn(row, 20, 20, "+", function()
            local e = FP.CATALOG_BY_KEY[FP.GetSlotChoice(slot.id) or ""]
            if not e then return end
            FP.SetTarget(e.key, FP.GetTarget(e) + (IsControlKeyDown() and 100 or (IsShiftKeyDown() and 5 or 1))); FP.RefreshAll()
        end)
        pBtn:SetPoint("LEFT", tLbl, "RIGHT", 2, 0); row.plusBtn = pBtn
        p.rows[i] = row
    end
    child:SetHeight(#FP.SLOTS * 36 + 10)

    p.Refresh = function()
        local yOff = p.coverBox.Update()
        local warnings = FP.GetSlotWarnings()
        if #warnings > 0 then
            p.warnBox:ClearAllPoints()
            p.warnBox:SetPoint("TOPLEFT", 0, -yOff); p.warnBox:SetPoint("TOPRIGHT", 0, -yOff)
            p.warnBox:Show(); p.warnText:SetText(warnings[1])
            yOff = yOff + 28
        else
            p.warnBox:Hide()
        end
        p.scrollFrame:ClearAllPoints()
        p.scrollFrame:SetPoint("TOPLEFT", 0, -yOff)
        p.scrollFrame:SetPoint("BOTTOMRIGHT", -24, 0)

        local visibleIdx = 0
        for _, row in ipairs(p.rows) do
            local slot = row._slot
            local hideSlot = slot.onlyWhenCompOff and FP.IsCompAvailable(slot.onlyWhenCompOff)
            if hideSlot then
                row:Hide()
            else
                visibleIdx = visibleIdx + 1
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", 0, -(visibleIdx - 1) * 36)
                ApplyZebraHover(row, visibleIdx)
                row:Show()
                local locked, lockMsg = FP.IsSlotLocked(slot.id)
                local entry = (not locked) and FP.CATALOG_BY_KEY[FP.GetSlotChoice(slot.id) or ""] or nil
                if locked then
                    row.pickBtn.iconHolder:Hide(); row.pickBtn.label:SetText("|cff8d98ab" .. lockMsg .. "|r")
                    row.statusText:SetText("|cff64748bLocked|r"); row.bagText:SetText(""); row.stockBar:Hide()
                    row.minusBtn:Hide(); row.targetText:Hide(); row.plusBtn:Hide()
                elseif not entry then
                    row.pickBtn.iconHolder:Hide(); row.pickBtn.label:SetText("|cff6b778c-- None --|r")
                    row.statusText:SetText("|cff64748bOff|r"); row.bagText:SetText(""); row.stockBar:Hide()
                    row.minusBtn:Hide(); row.targetText:Hide(); row.plusBtn:Hide()
                else
                    row.pickBtn.icon:SetTexture(FP.GetEntryIcon(entry)); row.pickBtn.iconHolder:Show()
                    row.pickBtn.label:SetText("|cffe8dec4" .. (entry.label or entry.name) .. "|r")
                    local state, remSec, bagCount, target = FP.EvaluateEntry(entry)
                    if state == "ACTIVE" then row.statusText:SetText("|cff3ee082ACTIVE" .. ((remSec and remSec > 0) and (" " .. FP.FormatTimeShort(remSec)) or "") .. "|r")
                    elseif state == "LOW_TIME" then row.statusText:SetText("|cfff5a623LOW " .. FP.FormatTimeShort(remSec) .. "|r")
                    else row.statusText:SetText("|cffe85454MISSING|r") end
                    if entry.isBuffOnly then
                        row.bagText:SetText(""); row.stockBar:Hide(); row.minusBtn:Hide(); row.targetText:Hide(); row.plusBtn:Hide()
                    else
                        row.bagText:SetText(string.format("%s%d|r |cff8d98ab/ %d|r", (target > 0 and bagCount < target) and "|cffe85454" or "|cff3ee082", bagCount, target))
                        row.stockBar:SetProgress(bagCount, target)
                        row.minusBtn:Show(); row.targetText:Show(); row.plusBtn:Show(); row.targetText:SetText("|cffe8dec4" .. tostring(target) .. "|r")
                    end
                end
            end
        end
        child:SetHeight(math.max(10, visibleIdx * 36 + 10))
    end
    p:Hide(); return p
end

-- TAB 2 & 3: RAID BUFFS / COMBAT & PET
local function BuildChecklistTab(parent, kindFilter, scrollName)
    local p = CreateFrame("Frame", nil, parent)
    p:SetPoint("TOPLEFT", 14, -186); p:SetPoint("BOTTOMRIGHT", -14, 52)
    local coverBox = (kindFilter == "buff") and BuildMissingCoverBox(p) or nil
    p.coverBox = coverBox
    local sf = CreateFrame("ScrollFrame", scrollName, p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, 0); sf:SetPoint("BOTTOMRIGHT", -24, 0)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(714, 10); sf:SetScrollChild(child)
    p.scrollFrame, p.rows = sf, {}

    local entries = {}
    for _, e in ipairs(FP.CATALOG) do if e.kind == kindFilter then table.insert(entries, e) end end

    for i, entry in ipairs(entries) do
        local row = CreateFrame("Frame", nil, child, "BackdropTemplate")
        row:SetSize(714, 34); row:SetPoint("TOPLEFT", 0, -(i - 1) * 36)
        StyleFrame(row, T.bgRow, T.bdSubtle)
        row._entry = entry

        local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
        cb:SetSize(24, 24); cb:SetPoint("LEFT", 6, 0)
        cb:SetScript("OnClick", function(self)
            if kindFilter == "buff" then FP.SetBuffEnabled(entry.key, self:GetChecked()) else FP.SetCombatEnabled(entry.key, self:GetChecked()) end
            FP.RefreshAll()
        end)
        row.check = cb

        local iconHolder = CreateFramedIcon(row, 24); iconHolder:SetPoint("LEFT", cb, "RIGHT", 4, 0)
        row.iconHolder = iconHolder; row.icon = iconHolder.tex

        local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal"); nameText:SetPoint("LEFT", iconHolder, "RIGHT", 8, 6); nameText:SetWidth(276); nameText:SetJustifyH("LEFT"); row.nameText = nameText
        local noteText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); noteText:SetPoint("LEFT", iconHolder, "RIGHT", 8, -7); noteText:SetWidth(276); noteText:SetJustifyH("LEFT"); row.noteText = noteText
        local statusText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); statusText:SetPoint("LEFT", nameText, "RIGHT", 6, -6); statusText:SetWidth(112); statusText:SetJustifyH("CENTER"); row.statusText = statusText
        local bagText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); bagText:SetPoint("LEFT", statusText, "RIGHT", 6, (kindFilter ~= "buff") and 5 or 0); bagText:SetWidth(86); bagText:SetJustifyH("RIGHT"); row.bagText = bagText

        if kindFilter == "buff" and entry.compReq then
            local compPill = CreateBtn(row, 84, 20, "In Comp", function()
                FP.SetCompAvailable(entry.compReq, not FP.IsCompAvailable(entry.compReq))
                FP.RefreshAll()
            end)
            compPill:SetPoint("RIGHT", -10, 0)
            row.compPill = compPill
        end
        if kindFilter ~= "buff" then
            local bar = CreateStockBar(row, 70, 5)
            bar:SetPoint("TOPRIGHT", bagText, "BOTTOMRIGHT", 0, -2)
            row.stockBar = bar

            local mBtn = CreateBtn(row, 20, 20, "-", function()
                FP.SetTarget(entry.key, FP.GetTarget(entry) - (IsControlKeyDown() and 100 or (IsShiftKeyDown() and 5 or 1))); FP.RefreshAll()
            end)
            mBtn:SetPoint("LEFT", bagText, "RIGHT", 10, -5)
            local tLbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); tLbl:SetPoint("LEFT", mBtn, "RIGHT", 2, 0); tLbl:SetWidth(38); tLbl:SetJustifyH("CENTER"); row.targetText = tLbl
            local pBtn = CreateBtn(row, 20, 20, "+", function()
                FP.SetTarget(entry.key, FP.GetTarget(entry) + (IsControlKeyDown() and 100 or (IsShiftKeyDown() and 5 or 1))); FP.RefreshAll()
            end)
            pBtn:SetPoint("LEFT", tLbl, "RIGHT", 2, 0)
        end
        p.rows[i] = row
    end
    child:SetHeight(#entries * 36 + 10)

    p.Refresh = function()
        if p.coverBox then
            local yOff = p.coverBox.Update()
            p.scrollFrame:ClearAllPoints()
            p.scrollFrame:SetPoint("TOPLEFT", 0, -yOff)
            p.scrollFrame:SetPoint("BOTTOMRIGHT", -24, 0)
        end
        local activeClass = pendingClass or (ForeverPrepCharDB and ForeverPrepCharDB.selectedClass) or FP.GetPlayerClass()
        local visibleIdx = 0
        for _, row in ipairs(p.rows) do
            local e = row._entry
            local showRow = true
            if kindFilter == "buff" and e.classReq and e.classReq ~= activeClass then
                showRow = false
            end

            if not showRow then
                row:Hide()
            else
                visibleIdx = visibleIdx + 1
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", 0, -(visibleIdx - 1) * 36)
                ApplyZebraHover(row, visibleIdx)
                row:Show()

                local enabled = (kindFilter == "buff") and FP.IsBuffEnabled(e.key) or FP.IsCombatEnabled(e.key)
                local compOk = (not e.compReq) or FP.IsCompAvailable(e.compReq)
                row.check:SetChecked(enabled); row.icon:SetTexture(FP.GetEntryIcon(e))
                row.icon:SetDesaturated(not enabled or not compOk)
                row.nameText:SetText(((enabled and compOk) and "|cffe8dec4" or "|cff7c8799") .. (e.label or e.name) .. "|r")
                row.noteText:SetText(e.note or "")
                if not enabled then row.statusText:SetText("|cff64748bOff|r")
                elseif not compOk then row.statusText:SetText("|cff8d98abNo Comp|r")
                else
                    local state, remSec = FP.EvaluateEntry(e)
                    if state == "ACTIVE" then row.statusText:SetText("|cff3ee082ACTIVE" .. ((remSec and remSec > 0) and (" " .. FP.FormatTimeShort(remSec)) or "") .. "|r")
                    elseif state == "LOW_TIME" then row.statusText:SetText("|cfff5a623LOW " .. FP.FormatTimeShort(remSec) .. "|r")
                    elseif state == "NO_PET" then row.statusText:SetText("|cff8d98abNo Pet|r")
                    elseif state == "STOCK_LOW" then row.statusText:SetText("|cfffb923cLOW STOCK|r")
                    elseif state == "STOCK_OK" then row.statusText:SetText("|cff3ee082STOCK OK|r")
                    else row.statusText:SetText("|cffe85454MISSING|r") end
                end
                if kindFilter ~= "buff" then
                    local bag, tgt = FP.GetBagCount(e), FP.GetTarget(e)
                    row.bagText:SetText(string.format("%s%d|r |cff8d98ab/ %d|r", (tgt > 0 and bag < tgt) and "|cffe85454" or "|cff3ee082", bag, tgt))
                    row.targetText:SetText("|cffe8dec4" .. tostring(tgt) .. "|r")
                    if row.stockBar then
                        if enabled then row.stockBar:SetProgress(bag, tgt) else row.stockBar:Hide() end
                    end
                else
                    if row.compPill then
                        row.bagText:SetText("")
                        row.compPill._active = compOk
                        if compOk then
                            row.compPill:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
                            row.compPill:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 0.9)
                            row.compPill.label:SetText("|cff3ee082In Comp|r")
                        else
                            row.compPill:SetBackdropColor(T.bgAmber[1], T.bgAmber[2], T.bgAmber[3], 1)
                            row.compPill:SetBackdropBorderColor(T.bdAmber[1], T.bdAmber[2], T.bdAmber[3], 0.95)
                            row.compPill.label:SetText("|cfff5a623Missing!|r")
                        end
                    else
                        local tag = e.selfGroup and "|cffe2b75bImbue|r" or (e.isSelf and "|cff93c5fdSelf|r" or "|cff64748bRaid|r")
                        row.bagText:SetText(tag)
                    end
                end
            end
        end
        child:SetHeight(math.max(10, visibleIdx * 36 + 10))
    end
    p:Hide(); return p
end

-- TAB 4: AH & CRAFT-VS-BUY SCANNER
local function BuildAHTab(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetPoint("TOPLEFT", 14, -186); p:SetPoint("BOTTOMRIGHT", -14, 52)

    local scanBtn = CreateBtn(p, 174, 24, "|cffe2b75bPrice Check AH (All+Mats)|r", function() FP.RunPriceCheckScan() end, "gold")
    scanBtn:SetPoint("TOPLEFT", 0, 0)
    local modeLbl = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); modeLbl:SetPoint("LEFT", scanBtn, "RIGHT", 14, 0); modeLbl:SetText("|cff9aa6b8List Mode:|r")

    p.modeBtns = {}
    local mx = 256
    for _, m in ipairs({ { id = "smart", label = "Smart (Cheapest)" }, { id = "outright", label = "Outright" }, { id = "mats", label = "Raw Mats" } }) do
        local w = (m.id == "smart") and 116 or 76
        local b = CreateBtn(p, w, 24, m.label, function() ForeverPrepCharDB.ahMode = m.id; FP.RefreshUI() end)
        b._id, b._label = m.id, m.label; b:SetPoint("TOPLEFT", mx, 0)
        table.insert(p.modeBtns, b); mx = mx + w + 5
    end
    p.estText = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); p.estText:SetPoint("TOPRIGHT", -2, -6)

    local hdr = CreateFrame("Frame", nil, p, "BackdropTemplate")
    hdr:SetPoint("TOPLEFT", 0, -30); hdr:SetPoint("TOPRIGHT", -24, -30); hdr:SetHeight(22)
    StyleFrame(hdr, T.bgCard, T.bdGold)
    local function HdrCol(txt, x, w, align)
        local fs = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        fs:SetPoint("LEFT", x, 0); fs:SetWidth(w); fs:SetJustifyH(align or "LEFT"); fs:SetText("|cffe2b75b" .. txt .. "|r")
    end
    HdrCol("Item", 10, 214, "LEFT"); HdrCol("Need", 228, 48, "CENTER"); HdrCol("Buy / ea", 282, 86, "RIGHT")
    HdrCol("Craft / ea", 374, 86, "RIGHT"); HdrCol("Verdict", 470, 140, "CENTER"); HdrCol("Override", 618, 78, "CENTER")

    local sf = CreateFrame("ScrollFrame", "ForeverPrepAHScroll", p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, -56); sf:SetPoint("BOTTOMRIGHT", -24, 30)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(714, 10); sf:SetScrollChild(child)
    p.scrollChild, p.rowPool = child, {}
    p.footer = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    p.footer:SetPoint("BOTTOMLEFT", 2, 5); p.footer:SetPoint("BOTTOMRIGHT", -2, 5); p.footer:SetJustifyH("LEFT")

    p.Refresh = function()
        local curMode = ForeverPrepCharDB.ahMode or "smart"
        for _, b in ipairs(p.modeBtns) do
            b._active = (b._id == curMode)
            if b._active then
                b:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
                b:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 1)
                b.label:SetText("|cff3ee082" .. b._label .. "|r")
            else
                b:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
                b:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
                b.label:SetText("|cffe8dec4" .. b._label .. "|r")
            end
        end
        local plan = FP.BuildShoppingPlan(curMode)
        p.estText:SetText("|cff9aa6b8Est. Restock:|r " .. FP.FormatCopper(plan.estTotalCopper))
        local rows = FP.GetActiveConsumablesDeduplicated()
        for _, r in ipairs(p.rowPool) do r:Hide() end

        for i, rowData in ipairs(rows) do
            local r = p.rowPool[i]
            if not r then
                r = CreateFrame("Frame", nil, p.scrollChild, "BackdropTemplate")
                r:SetSize(714, 29); StyleFrame(r, T.bgRow, T.bdSubtle)
                local ico = CreateFramedIcon(r, 20); ico:SetPoint("LEFT", 8, 0)
                r.icon = ico.tex
                local function Col(x, w, align)
                    local fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    fs:SetPoint("LEFT", x, 0); fs:SetWidth(w); fs:SetJustifyH(align or "LEFT"); return fs
                end
                r.nameText, r.needText, r.buyText, r.craftText, r.verdText = Col(34, 190, "LEFT"), Col(228, 48, "CENTER"), Col(282, 86, "RIGHT"), Col(374, 86, "RIGHT"), Col(470, 140, "CENTER")
                r.overBtn = CreateBtn(r, 72, 20, "Auto", function(self) if self._key then FP.CycleItemOverride(self._key) end end)
                r.overBtn:SetPoint("LEFT", 622, 0)
                p.rowPool[i] = r
            end
            local eco = FP.ComputeRowEconomics(rowData)
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -(i - 1) * 31)
            ApplyZebraHover(r, i)
            r.icon:SetTexture(FP.GetEntryIcon(rowData.entry))
            r.nameText:SetText("|cffe8dec4" .. eco.name .. "|r")
            r.needText:SetText((eco.missing > 0 and "|cfff5a623-" or "|cff3ee082") .. tostring(eco.missing) .. "|r")
            r.buyText:SetText(FP.FormatCopper(eco.buyUnit)); r.craftText:SetText(FP.FormatCopper(eco.craftUnit))

            if eco.verdict == "CRAFT" then r.verdText:SetText("|cff3ee082CRAFT|r" .. (eco.savingsUnit > 0 and (" (" .. FP.FormatCopper(eco.savingsUnit) .. ")") or ""))
            elseif eco.verdict == "BUY" then r.verdText:SetText("|cff93c5fdBUY|r" .. (eco.savingsUnit > 0 and (" (" .. FP.FormatCopper(eco.savingsUnit) .. ")") or ""))
            elseif eco.verdict == "TURNIN" then r.verdText:SetText("|cffe2b75bTURN-IN (E'ko/Parts)|r")
            elseif eco.verdict == "VENDOR" then r.verdText:SetText("|cffc084fcVENDOR STOP|r")
            elseif eco.verdict == "FARM" then r.verdText:SetText("|cff8d98abBoP FARM|r")
            else r.verdText:SetText("|cff64748bRun Price Check|r") end

            r.overBtn._key = eco.key
            if eco.acquisition == "ah" and eco.recipe then
                r.overBtn:Show()
                local o = eco.override
                r.overBtn.label:SetText((o == "craft" and "|cff3ee082Craft|r") or (o == "buy" and "|cff93c5fdBuy|r") or "Auto")
            else r.overBtn:Hide() end
            r:Show()
        end
        p.scrollChild:SetHeight(math.max(10, #rows * 31 + 6))

        if #plan.vendorStops > 0 then
            local parts = {}
            for _, v in ipairs(plan.vendorStops) do table.insert(parts, v.qty .. "x " .. v.name) end
            p.footer:SetText("|cffc084fcVendor Stops:|r " .. table.concat(parts, ", ") .. "   |   |cff8d98abOpen Alchemy/Cooking to auto-update live recipes.|r")
        else
            p.footer:SetText("|cff8d98abTip: Stand at AH -> click Price Check AH -> run list in Auctionator -> return here for Craft-vs-Buy savings.|r")
        end
    end
    p:Hide(); return p
end

-- TAB 5: CUSTOM ITEMS + MACRO ICON PICKER
local function BuildCustomTab(parent)
    local p = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    p:SetPoint("TOPLEFT", 14, -186); p:SetPoint("BOTTOMRIGHT", -14, 52)
    StyleFrame(p, T.bgCard, T.bdSubtle)
    local selectedIcon, selectedMode = nil, "consumable"

    local iconBtn = CreateFrame("Button", nil, p, "BackdropTemplate")
    iconBtn:SetSize(46, 46); iconBtn:SetPoint("TOPLEFT", 14, -14)
    StyleFrame(iconBtn, T.bgInput, T.bdGold)
    local iconTex = iconBtn:CreateTexture(nil, "ARTWORK")
    iconTex:SetPoint("TOPLEFT", 3, -3); iconTex:SetPoint("BOTTOMRIGHT", -3, 3)
    iconTex:SetTexture(FP.FALLBACK_ICONS.custom); iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    iconBtn:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(T.bdGoldBright[1], T.bdGoldBright[2], T.bdGoldBright[3], 1) end)
    iconBtn:SetScript("OnLeave", function(self) self:SetBackdropBorderColor(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.95) end)
    iconBtn:SetScript("OnClick", function()
        FP.OpenIconPicker(function(tex) selectedIcon = tex; iconTex:SetTexture(tex or FP.FALLBACK_ICONS.custom) end)
    end)
    local iconHint = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); iconHint:SetPoint("TOP", iconBtn, "BOTTOM", 0, -3); iconHint:SetText("|cffe2b75bPick Icon|r")

    local function MakeInput(lblTxt, x, y, w, def)
        local l = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); l:SetPoint("TOPLEFT", x, y); l:SetText("|cffe8dec4" .. lblTxt .. "|r")
        local bg = CreateFrame("Frame", nil, p, "BackdropTemplate"); bg:SetSize(w, 22); bg:SetPoint("TOPLEFT", x + 135, y + 4)
        StyleFrame(bg, T.bgInput, T.bdSlate)
        local eb = CreateFrame("EditBox", nil, bg); eb:SetFontObject(ChatFontNormal)
        eb:SetPoint("TOPLEFT", 5, -3); eb:SetPoint("BOTTOMRIGHT", -5, 3); eb:SetAutoFocus(false); eb:SetText(def or "")
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        return eb
    end
    local nameEB = MakeInput("Exact Item / Buff:", 78, -16, 260, "")
    local buffEB = MakeInput("Aura Name (opt):", 78, -44, 260, "")
    local tgtEB  = MakeInput("Target Bag Count:", 78, -72, 72, "10")

    local modeBtns = {}
    local function UpdateModes()
        for _, b in ipairs(modeBtns) do
            b._active = (b._id == selectedMode)
            if b._active then
                b:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
                b:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 1)
                b.label:SetText("|cff3ee082" .. b._text .. "|r")
            else
                b:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
                b:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
                b.label:SetText("|cffe8dec4" .. b._text .. "|r")
            end
        end
    end
    for i, m in ipairs({ { id = "consumable", label = "Buff + Bag" }, { id = "bagOnly", label = "Stock Only" }, { id = "mh", label = "MH Oil/Stone" }, { id = "oh", label = "OH Oil/Stone" }, { id = "pet", label = "Pet Buff" }, { id = "buffOnly", label = "Raid Buff" } }) do
        local b = CreateBtn(p, 86, 22, m.label, function() selectedMode = m.id; UpdateModes() end)
        b._id, b._text = m.id, m.label; b:SetPoint("TOPLEFT", 14 + (i - 1) * 91, -104); table.insert(modeBtns, b)
    end
    UpdateModes()

    local addBtn = CreateBtn(p, 154, 24, "|cff3ee082+ Add Custom Entry|r", function()
        if FP.AddCustomItem(nameEB:GetText(), buffEB:GetText(), tgtEB:GetText(), selectedMode, selectedIcon) then
            nameEB:SetText(""); buffEB:SetText(""); selectedIcon = nil; iconTex:SetTexture(FP.FALLBACK_ICONS.custom)
        end
    end, "emerald")
    addBtn:SetPoint("TOPRIGHT", -14, -103)

    local sf = CreateFrame("ScrollFrame", "ForeverPrepCustomScroll", p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 10, -138); sf:SetPoint("BOTTOMRIGHT", -28, 10)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(690, 10); sf:SetScrollChild(child)
    p.scrollChild, p.rowPool = child, {}

    p.Refresh = function()
        local list = ForeverPrepCharDB.customItems or {}
        for _, r in ipairs(p.rowPool) do r:Hide() end
        for i, entry in ipairs(list) do
            local r = p.rowPool[i]
            if not r then
                r = CreateFrame("Frame", nil, p.scrollChild, "BackdropTemplate")
                r:SetSize(690, 34); StyleFrame(r, T.bgRow, T.bdSubtle)
                r.check = CreateFrame("CheckButton", nil, r, "UICheckButtonTemplate"); r.check:SetSize(22, 22); r.check:SetPoint("LEFT", 6, 0)
                r.iconBtn = CreateFrame("Button", nil, r, "BackdropTemplate"); r.iconBtn:SetSize(24, 24); r.iconBtn:SetPoint("LEFT", r.check, "RIGHT", 4, 0)
                StyleFrame(r.iconBtn, T.bgInput, T.bdGold)
                r.iconBtn.tex = r.iconBtn:CreateTexture(nil, "ARTWORK"); r.iconBtn.tex:SetPoint("TOPLEFT", 1, -1); r.iconBtn.tex:SetPoint("BOTTOMRIGHT", -1, 1); r.iconBtn.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                r.nameText = r:CreateFontString(nil, "OVERLAY", "GameFontNormal"); r.nameText:SetPoint("LEFT", r.iconBtn, "RIGHT", 8, 0); r.nameText:SetWidth(278); r.nameText:SetJustifyH("LEFT")
                r.noteText = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); r.noteText:SetPoint("LEFT", r.nameText, "RIGHT", 8, 0); r.noteText:SetWidth(156); r.noteText:SetJustifyH("LEFT")
                r.bagText = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.bagText:SetPoint("LEFT", r.noteText, "RIGHT", 8, 0); r.bagText:SetWidth(94); r.bagText:SetJustifyH("RIGHT")
                local delBtn = CreateBtn(r, 22, 20, "X", function() if r._entry then FP.DeleteCustomItem(r._entry.key) end end, "danger"); delBtn:SetPoint("RIGHT", -6, 0)
                p.rowPool[i] = r
            end
            r._entry = entry; r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -(i - 1) * 36)
            ApplyZebraHover(r, i)
            r.check:SetChecked(entry.enabled ~= false)
            r.check:SetScript("OnClick", function(self) entry.enabled = self:GetChecked() and true or false; FP.RefreshAll() end)
            r.iconBtn.tex:SetTexture(FP.GetEntryIcon(entry))
            r.iconBtn:SetScript("OnClick", function() FP.OpenIconPicker(function(tex) entry.customIcon = tex; FP.RefreshAll() end) end)
            r.nameText:SetText("|cffe8dec4" .. entry.name .. "|r"); r.noteText:SetText(entry.note or "")
            r.bagText:SetText(entry.isBuffOnly and "Buff Only" or string.format("%d / %d", FP.GetBagCount(entry), FP.GetTarget(entry)))
            r:Show()
        end
        p.scrollChild:SetHeight(math.max(10, #list * 36 + 8))
    end
    p:Hide(); return p
end

-- TAB 6: BARTENDER-STYLE HUD LAYOUT + MINIMAP / FLOATING BUTTON CONTROLS
local function BuildLayoutTab(parent)
    local p = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    p:SetPoint("TOPLEFT", 14, -186); p:SetPoint("BOTTOMRIGHT", -14, 52)
    StyleFrame(p, T.bgCard, T.bdSubtle)
    p.refreshers = {}

    local editingBar = "main" -- "main" | "stock"
    local function ActiveBar() return FP.GetBarLayout(editingBar) end

    local function AddCheck(label, x, y, getter, setter)
        local cb = CreateFrame("CheckButton", nil, p, "UICheckButtonTemplate"); cb:SetSize(22, 22); cb:SetPoint("TOPLEFT", x, y)
        local fs = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); fs:SetPoint("LEFT", cb, "RIGHT", 4, 0); fs:SetText("|cffe8dec4" .. label .. "|r")
        cb:SetScript("OnClick", function(self) setter(self:GetChecked() and true or false); FP.RefreshAll() end)
        table.insert(p.refreshers, function() cb:SetChecked(getter() == true) end)
        return cb, fs
    end
    local function AddOptionGroup(label, x, y, opts, getter, setter, btnW)
        local l = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); l:SetPoint("TOPLEFT", x, y); l:SetText("|cff9aa6b8" .. label .. "|r")
        local btns = {}
        for i, o in ipairs(opts) do
            local w = btnW or 92
            local b = CreateBtn(p, w, 22, o.label, function() setter(o.id); FP.RefreshAll() end)
            b._id, b._label = o.id, o.label; b:SetPoint("TOPLEFT", x + (i - 1) * (w + 5), y - 17); table.insert(btns, b)
        end
        table.insert(p.refreshers, function()
            local cur = getter()
            for _, b in ipairs(btns) do
                b._active = (b._id == cur)
                if b._active then
                    b:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
                    b:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 1)
                    b.label:SetText("|cff3ee082" .. b._label .. "|r")
                else
                    b:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
                    b:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
                    b.label:SetText("|cffe8dec4" .. b._label .. "|r")
                end
            end
        end)
        return btns
    end
    local function AddStepper(label, x, y, getter, setter, fmtFn, stepVal, minV, maxV, labelW)
        local l = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); l:SetPoint("TOPLEFT", x, y); l:SetText("|cffe8dec4" .. label .. "|r")
        local mBtn = CreateBtn(p, 22, 20, "-", function() setter(math.max(minV, getter() - stepVal)); FP.RefreshAll() end); mBtn:SetPoint("TOPLEFT", x + (labelW or 178), y + 4)
        local valTxt = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); valTxt:SetPoint("LEFT", mBtn, "RIGHT", 4, 0); valTxt:SetWidth(48); valTxt:SetJustifyH("CENTER")
        local pBtn = CreateBtn(p, 22, 20, "+", function() setter(math.min(maxV, getter() + stepVal)); FP.RefreshAll() end); pBtn:SetPoint("LEFT", valTxt, "RIGHT", 4, 0)
        table.insert(p.refreshers, function() valTxt:SetText("|cffe2b75b" .. fmtFn(getter()) .. "|r") end)
        return l, mBtn, valTxt, pBtn
    end

    -- Left Column: Global HUD Behavior
    local globHdr = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    globHdr:SetPoint("TOPLEFT", 16, -12); globHdr:SetText("|cffe2b75bGlobal HUD Behavior|r")

    AddCheck("Enable Out-of-Combat HUD (/prep show | hide)", 14, -34,
        function() return ForeverPrepCharDB.hudEnabled end,
        function(v) FP.SetHUDShown(v, true) end)
    AddCheck("Lock HUD Bars (hide drag handles)", 14, -58, function() return ForeverPrepCharDB.hudLocked end, function(v) ForeverPrepCharDB.hudLocked = v end)
    AddCheck("Show Low-Stock Combat Pots on HUD", 14, -82, function() return ForeverPrepCharDB.showLowStockHUD end, function(v) ForeverPrepCharDB.showLowStockHUD = v end)
    AddCheck("Split Low-Stock into Separate Bar", 14, -106,
        function() return ForeverPrepCharDB.layout.splitLowStock end,
        function(v)
            ForeverPrepCharDB.layout.splitLowStock = v
            if not v then editingBar = "main" end
        end)

    AddOptionGroup("Show HUD When:", 18, -138, { { id = "always", label = "Always OOC" }, { id = "group", label = "Party / Raid" }, { id = "raid", label = "Raid Only" } },
        function() return ForeverPrepCharDB.hudMode end, function(v) ForeverPrepCharDB.hudMode = v end, 98)

    AddStepper("Expiring Warning (min):", 18, -190, function() return ForeverPrepCharDB.lowTimerMinutes or 5 end, function(v) ForeverPrepCharDB.lowTimerMinutes = v end, function(v) return v .. "m" end, 1, 1, 30, 176)

    -- Left Column Divider + Addon Icon Button Section
    local hDiv = p:CreateTexture(nil, "ARTWORK")
    hDiv:SetColorTexture(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.45)
    hDiv:SetSize(316, 1); hDiv:SetPoint("TOPLEFT", 16, -218)

    local btnHdr = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    btnHdr:SetPoint("TOPLEFT", 16, -228); btnHdr:SetText("|cffe2b75bAddon Icon Button|r  |cff8d98ab(Right-Click = HUD)|r")

    AddOptionGroup("Placement Mode:", 18, -250, {
        { id = "minimap",  label = "Minimap" },
        { id = "floating", label = "Free-Floating" },
        { id = "hidden",   label = "Hidden" },
    }, function() return ForeverPrepCharDB.buttonMode or "minimap" end, function(v)
        ForeverPrepCharDB.buttonMode = v
        FP.UpdateLauncherVisibility()
    end, 98)

    local lockFloatCB, lockFloatFS = AddCheck("Lock Free-Floating Button Position", 14, -296,
        function() return ForeverPrepCharDB.floatingButtonLocked end,
        function(v) ForeverPrepCharDB.floatingButtonLocked = v end)

    local szLbl, szMinus, szVal, szPlus = AddStepper("Floating Icon Size:", 18, -324,
        function() return ForeverPrepCharDB.floatingButtonSize or 38 end,
        function(v) ForeverPrepCharDB.floatingButtonSize = v; FP.UpdateLauncherVisibility() end,
        function(v) return v .. "px" end, 2, 28, 56, 176)

    local btnModeNote = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    btnModeNote:SetPoint("TOPLEFT", 18, -346); btnModeNote:SetWidth(318); btnModeNote:SetJustifyH("LEFT")

    table.insert(p.refreshers, function()
        local mode = (ForeverPrepCharDB and ForeverPrepCharDB.buttonMode) or "minimap"
        local isFloat = (mode == "floating")
        local alpha = isFloat and 1.0 or 0.42
        lockFloatCB:SetAlpha(alpha); lockFloatFS:SetAlpha(alpha)
        szLbl:SetAlpha(alpha); szMinus:SetAlpha(alpha); szVal:SetAlpha(alpha); szPlus:SetAlpha(alpha)
        if mode == "minimap" then
            btnModeNote:SetText("|cff8d98abCollectable via LibDBIcon (OneForAll, HidingBar, etc.). Switch to Free-Floating to drag anywhere on screen.|r")
        elseif mode == "floating" then
            btnModeNote:SetText("|cff3ee082Free-Floating active:|r |cff8d98abDrag the ForeverPrep crest anywhere on screen. Left-Click = /prep, Right-Click = Show/Hide HUD.|r")
        else
            btnModeNote:SetText("|cff8d98abButton hidden. Open anytime with /prep or Blizzard's Addon Compartment menu.|r")
        end
    end)

    local resetBtn = CreateBtn(p, 210, 24, "Reset HUD & Button Positions", function()
        ForeverPrepCharDB.hudPos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -170 }
        ForeverPrepCharDB.stockPos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -230 }
        ForeverPrepCharDB.launcherPos = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -220, y = -160 }
        if not InCombatLockdown() then
            if ForeverPrepHUDAnchor then ForeverPrepHUDAnchor:ClearAllPoints(); ForeverPrepHUDAnchor:SetPoint("CENTER", 0, -170) end
            if ForeverPrepStockAnchor then ForeverPrepStockAnchor:ClearAllPoints(); ForeverPrepStockAnchor:SetPoint("CENTER", 0, -230) end
            if ForeverPrepLauncher then ForeverPrepLauncher:ClearAllPoints(); ForeverPrepLauncher:SetPoint("TOPRIGHT", -220, -160) end
        end
        FP.Print("HUD bar & floating button positions reset.")
    end)
    resetBtn:SetPoint("BOTTOMLEFT", 18, 12)

    -- Vertical gold/slate divider
    local div = p:CreateTexture(nil, "ARTWORK")
    div:SetColorTexture(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.45)
    div:SetSize(1, 392); div:SetPoint("TOPLEFT", 350, -10)

    -- Right Column: Per-Bar Selector + Bartender Controls
    local barMainBtn = CreateBtn(p, 118, 24, "Main Buffs Bar", function() editingBar = "main"; FP.RefreshUI() end)
    barMainBtn:SetPoint("TOPLEFT", 366, -12)

    local barStockBtn = CreateBtn(p, 112, 24, "Low-Stock Bar", function()
        if ForeverPrepCharDB.layout.splitLowStock then
            editingBar = "stock"; FP.RefreshUI()
        else
            FP.Print("|cfff5a623Enable 'Split Low-Stock into Separate Bar' on the left first.|r")
        end
    end)
    barStockBtn:SetPoint("LEFT", barMainBtn, "RIGHT", 6, 0)
    barStockBtn:SetScript("OnEnter", function(self)
        if not ForeverPrepCharDB.layout.splitLowStock then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine("Enable 'Split Low-Stock into Separate Bar' on the left to customize this bar independently.", 1, 0.82, 0.25, true)
            GameTooltip:Show()
        end
    end)
    barStockBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    local copyBarBtn = CreateBtn(p, 112, 24, "Copy Main->Stock", function() FP.CopyMainLayoutToStock() end)
    copyBarBtn:SetPoint("LEFT", barStockBtn, "RIGHT", 8, 0)

    table.insert(p.refreshers, function()
        local split = ForeverPrepCharDB.layout.splitLowStock == true
        if not split then editingBar = "main" end
        barMainBtn._active = (editingBar == "main")
        if barMainBtn._active then
            barMainBtn:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
            barMainBtn:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 1)
            barMainBtn.label:SetText("|cff3ee082Main Buffs Bar|r")
        else
            barMainBtn:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
            barMainBtn:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
            barMainBtn.label:SetText("|cffe8dec4Main Buffs Bar|r")
        end

        barStockBtn._active = (editingBar == "stock")
        if not split then
            barStockBtn:SetBackdropColor(0.09, 0.10, 0.13, 1)
            barStockBtn:SetBackdropBorderColor(0.20, 0.22, 0.27, 1)
            barStockBtn.label:SetText("|cff64748bLow-Stock Bar|r")
        elseif barStockBtn._active then
            barStockBtn:SetBackdropColor(T.bgAmber[1], T.bgAmber[2], T.bgAmber[3], 1)
            barStockBtn:SetBackdropBorderColor(T.bdAmber[1], T.bdAmber[2], T.bdAmber[3], 1)
            barStockBtn.label:SetText("|cfff5a623Low-Stock Bar|r")
        else
            barStockBtn:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
            barStockBtn:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
            barStockBtn.label:SetText("|cffe8dec4Low-Stock Bar|r")
        end
        copyBarBtn:SetShown(split)
    end)

    AddOptionGroup("Bar Orientation (Flow):", 366, -44, { { id = "horizontal", label = "Rows (Horizontal)" }, { id = "vertical", label = "Columns (Vertical)" } },
        function() return ActiveBar().flow end, function(v) ActiveBar().flow = v end, 152)
    AddOptionGroup("Horizontal Growth:", 366, -88, { { id = "right", label = "Left -> Right" }, { id = "left", label = "Right -> Left" }, { id = "center", label = "Center Out" } },
        function() return ActiveBar().growX end, function(v) ActiveBar().growX = v end, 99)
    AddOptionGroup("Vertical Growth:", 366, -132, { { id = "down", label = "Grow Down" }, { id = "up", label = "Grow Up" } },
        function() return ActiveBar().growY end, function(v) ActiveBar().growY = v end, 152)
    AddOptionGroup("Sort Icons By:", 366, -176, { { id = "category", label = "Category" }, { id = "actionable", label = "Click-First" }, { id = "urgency", label = "Urgency" } },
        function() return ActiveBar().sortMode end, function(v) ActiveBar().sortMode = v end, 99)
    AddOptionGroup("HUD Icon Frame Style:", 366, -220, {
        { id = "crest",   label = "Gold Crest" },
        { id = "clean",   label = "Clean 1px" },
        { id = "bold",    label = "Bold 2px" },
        { id = "minimal", label = "Minimal" },
    }, function() return ActiveBar().borderStyle or "crest" end, function(v) ActiveBar().borderStyle = v end, 73)

    AddStepper("Icons Per Row / Col:", 366, -268, function() return ActiveBar().iconsPerLine or 10 end, function(v) ActiveBar().iconsPerLine = v end, tostring, 1, 1, 20)
    AddStepper("Icon Size (px):", 366, -292, function() return ActiveBar().iconSize or 40 end, function(v) ActiveBar().iconSize = v end, function(v) return v .. "px" end, 2, 24, 64)
    AddStepper("Icon Padding (px):", 366, -316, function() return ActiveBar().padding or 6 end, function(v) ActiveBar().padding = v end, function(v) return v .. "px" end, 1, -2, 16)
    AddStepper("Bar Scale:", 366, -340, function() return math.floor((ActiveBar().hudScale or 1.0) * 100 + 0.5) end, function(v) ActiveBar().hudScale = v / 100 end, function(v) return v .. "%" end, 10, 60, 160)
    AddStepper("Bar Opacity (Alpha):", 366, -364, function() return math.floor((ActiveBar().alpha or 1.0) * 100 + 0.5) end, function(v) ActiveBar().alpha = v / 100 end, function(v) return v .. "%" end, 10, 20, 100)

    AddCheck("Clean Icon Zoom (crop default borders)", 364, -386, function() return ActiveBar().zoomIcons ~= false end, function(v) ActiveBar().zoomIcons = v end)

    p.Refresh = function() for _, fn in ipairs(p.refreshers) do fn() end end
    p:Hide(); return p
end

-- MAIN WINDOW
function FP.RefreshUI()
    if not FP.mainFrame or not FP.mainFrame:IsShown() then return end

    local cls = GetClassObj(pendingClass or ForeverPrepCharDB.selectedClass or "PRIEST")
    local spc = GetSpecObj(cls, pendingSpec or ForeverPrepCharDB.selectedSpec)
    pendingClass, pendingSpec, pendingTier = cls.id, spc.id, pendingTier or ForeverPrepCharDB.presetTier or "standard"

    -- Update Saved Profiles & Active Preset indicator bar
    local ap = ForeverPrepCharDB.activeProfile
    local dirty = ForeverPrepCharDB.profileDirty and " |cfff5a623*|r" or ""
    if ap then
        profileDropBtn.label:SetText("|cff3ee082" .. ap .. "|r" .. dirty .. "  |cffe2b75bv|r")
        saveProfBtn.label:SetText(ForeverPrepCharDB.profileDirty and "|cfff5a623Save|r" or "Save")
        delProfBtn:SetAlpha(1.0)
    elseif ForeverPrepCharDB.activePresetKey then
        local curCls = ForeverPrepCharDB.selectedClass or cls.id
        local curSpc = ForeverPrepCharDB.selectedSpec or spc.id
        local curTier = ForeverPrepCharDB.presetTier or "standard"
        local hasOv = FP.HasPresetOverride(curCls, curSpc, curTier)
        local badge = hasOv and " |cff3ee082(Saved)|r" or " |cff8d98ab(Stock)|r"
        local lbl = FP.GetPresetDisplayLabel(curCls, curSpc, curTier)
        profileDropBtn.label:SetText("|cffe8dec4" .. lbl .. "|r" .. badge .. dirty .. "  |cffe2b75bv|r")
        saveProfBtn.label:SetText(ForeverPrepCharDB.profileDirty and "|cfff5a623Save Preset|r" or "Save Preset")
        delProfBtn:SetAlpha(0.40)
    else
        profileDropBtn.label:SetText("|cff8d98ab-- Saved Profiles & Presets --|r  |cffe2b75bv|r")
        saveProfBtn.label:SetText("Save")
        delProfBtn:SetAlpha(0.40)
    end

    classDropBtn.label:SetText("|cffe8dec4" .. cls.label .. "|r  |cffe2b75bv|r")
    local hasPendingOverride = FP.HasPresetOverride(cls.id, spc.id, pendingTier)
    specDropBtn.label:SetText("|cffe8dec4" .. spc.label .. "|r" .. (hasPendingOverride and " |cff3ee082*|r" or "") .. "  |cffe2b75bv|r")

    if spc.noTier then
        tierStdBtn:Hide(); tierSwtBtn:Hide()
    else
        tierStdBtn:Show(); tierSwtBtn:Show()
        tierStdBtn._active, tierSwtBtn._active = (pendingTier == "standard"), (pendingTier == "sweaty")
        if tierStdBtn._active then
            tierStdBtn:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
            tierStdBtn:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 1)
            tierStdBtn.label:SetText("|cff3ee082Standard|r")
        else
            tierStdBtn:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
            tierStdBtn:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
            tierStdBtn.label:SetText("|cffe8dec4Standard|r")
        end
        if tierSwtBtn._active then
            tierSwtBtn:SetBackdropColor(T.bgAmber[1], T.bgAmber[2], T.bgAmber[3], 1)
            tierSwtBtn:SetBackdropBorderColor(T.bdGoldBright[1], T.bdGoldBright[2], T.bdGoldBright[3], 1)
            tierSwtBtn.label:SetText("|cffe2b75bSweaty|r")
        else
            tierSwtBtn:SetBackdropColor(T.bgBtn[1], T.bgBtn[2], T.bgBtn[3], 1)
            tierSwtBtn:SetBackdropBorderColor(T.bdSlate[1], T.bdSlate[2], T.bdSlate[3], 1)
            tierSwtBtn.label:SetText("|cffe8dec4Sweaty|r")
        end
    end

    loadPresetBtn.label:SetText(hasPendingOverride and "|cff3ee082Load Saved|r" or "|cffe8dec4Load Stock|r")
    resetStockBtn:SetShown(hasPendingOverride)

    for _, cb in ipairs(compButtons) do
        local on = FP.IsCompAvailable(cb._id); cb._active = on
        if on then
            cb:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
            cb:SetBackdropBorderColor(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 0.92)
            cb.label:SetText("|cff3ee082" .. cb._label .. "|r")
        else
            cb:SetBackdropColor(0.08, 0.09, 0.12, 1)
            cb:SetBackdropBorderColor(0.20, 0.23, 0.29, 1)
            cb.label:SetText("|cff64748b" .. cb._label .. "|r")
        end
    end

    for _, tb in ipairs(tabButtons) do
        tb._active = (tb._id == activeTab)
        if tb._active then
            tb:SetBackdropColor(T.bgEmerald[1], T.bgEmerald[2], T.bgEmerald[3], 1)
            tb:SetBackdropBorderColor(T.bdGoldBright[1], T.bdGoldBright[2], T.bdGoldBright[3], 1)
            tb.label:SetText("|cff3ee082" .. tb._label .. "|r")
            if tb.accent then tb.accent:Show() end
        else
            tb:SetBackdropColor(0.095, 0.110, 0.145, 1)
            tb:SetBackdropBorderColor(T.bdSubtle[1], T.bdSubtle[2], T.bdSubtle[3], 1)
            tb.label:SetText("|cffe8dec4" .. tb._label .. "|r")
            if tb.accent then tb.accent:Hide() end
        end
    end

    local missingBuffs, shortStock = FP.GetSummaryCounts()
    summaryMissingText:SetText("Buffs: " .. (missingBuffs > 0 and ("|cffe85454" .. missingBuffs .. " Missing|r") or "|cff3ee082Ready|r"))
    summaryStockText:SetText("Stock: " .. (shortStock > 0 and ("|cfff5a623" .. shortStock .. " Short|r") or "|cff3ee082Full|r"))

    local hudOn = ForeverPrepCharDB.hudEnabled == true
    hudToggleBtn.label:SetText(hudOn and "|cff3ee082HUD: On|r" or "|cfff5a623HUD: Off|r")
    testHudBtn.label:SetText(FP.testMode and "|cff3ee082Testing|r" or "Test HUD")
    lockHudBtn.label:SetText(ForeverPrepCharDB.hudLocked and "|cffe2b75bUnlock|r" or "Lock HUD")

    for id, panel in pairs(panelMap) do
        if id == activeTab then panel:Show(); if panel.Refresh then panel.Refresh() end else panel:Hide() end
    end
end

function FP.InitUI()
    if FP.mainFrame then return end
    local f = CreateFrame("Frame", "ForeverPrepMainFrame", UIParent, "BackdropTemplate")
    f:SetSize(772, 656); f:SetPoint("CENTER"); f:SetFrameStrata("HIGH")
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) HideDropdown(); self:StartMoving() end)
    f:SetScript("OnDragStop", f.StopMovingOrSizing); f:SetScript("OnHide", HideDropdown)
    StyleFrame(f, T.bgDark, T.bdGold)
    table.insert(UISpecialFrames, "ForeverPrepMainFrame")

    -- Branded Alchemist's Crest Header Bar
    local hdrBar = CreateFrame("Frame", nil, f, "BackdropTemplate")
    hdrBar:SetPoint("TOPLEFT", 1, -1); hdrBar:SetPoint("TOPRIGHT", -1, -1); hdrBar:SetHeight(46)
    StyleFrame(hdrBar, { 0.088, 0.102, 0.132, 1 }, { 0.14, 0.17, 0.22, 0.5 })

    local hdrAccent = hdrBar:CreateTexture(nil, "OVERLAY")
    hdrAccent:SetPoint("BOTTOMLEFT", 0, 0); hdrAccent:SetPoint("BOTTOMRIGHT", 0, 0); hdrAccent:SetHeight(1)
    hdrAccent:SetColorTexture(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.9)

    local logoTex = hdrBar:CreateTexture(nil, "ARTWORK")
    logoTex:SetSize(36, 36); logoTex:SetPoint("LEFT", 12, 0)
    logoTex:SetTexture(FP.ICON_128)

    local title = hdrBar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", logoTex, "RIGHT", 9, 5)
    title:SetText("|cff3ee082Forever|r|cffe8dec4Prep|r")

    local subtitle = hdrBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -1)
    subtitle:SetText("|cff8d98abWoW: Forever Raid & Farm Prep|r")

    local verPill = CreateFrame("Frame", nil, hdrBar, "BackdropTemplate")
    verPill:SetSize(48, 17); verPill:SetPoint("LEFT", title, "RIGHT", 8, 0)
    StyleFrame(verPill, T.bgEmerald, T.bdEmerald)
    local verTxt = verPill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    verTxt:SetPoint("CENTER"); verTxt:SetText("|cff3ee082v" .. FP.VERSION .. "|r")

    local closeBtn = CreateBtn(hdrBar, 24, 24, "|cffe2b75bX|r", function() f:Hide() end, "gold")
    closeBtn:SetPoint("RIGHT", -10, 0)

    local stockPill = CreateFrame("Frame", nil, hdrBar, "BackdropTemplate")
    stockPill:SetSize(112, 22); stockPill:SetPoint("RIGHT", closeBtn, "LEFT", -10, 0)
    StyleFrame(stockPill, T.bgInput, T.bdSubtle)
    summaryStockText = stockPill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    summaryStockText:SetPoint("CENTER")

    local buffPill = CreateFrame("Frame", nil, hdrBar, "BackdropTemplate")
    buffPill:SetSize(124, 22); buffPill:SetPoint("RIGHT", stockPill, "LEFT", -6, 0)
    StyleFrame(buffPill, T.bgInput, T.bdSubtle)
    summaryMissingText = buffPill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    summaryMissingText:SetPoint("CENTER")

    -- Control Deck Card (Profiles, Stock Presets, Raid Comp)
    local deck = CreateFrame("Frame", nil, f, "BackdropTemplate")
    deck:SetPoint("TOPLEFT", 14, -54); deck:SetPoint("TOPRIGHT", -14, -54); deck:SetHeight(92)
    StyleFrame(deck, T.bgCard, T.bdSubtle)

    -- Row 1 inside deck: Custom Saved Profiles & Active Preset Save Bar
    local profLbl = deck:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); profLbl:SetPoint("TOPLEFT", 10, -11); profLbl:SetText("|cff3ee082My Saved:|r")
    profileDropBtn = CreateBtn(deck, 316, 22, "-- Saved Profiles & Presets --  v", function(self)
        local opts = {}
        for _, n in ipairs(FP.GetSortedProfileNames()) do
            local snap = ForeverPrepCharDB.savedProfiles[n]
            local sub = "[Custom]" .. (snap and snap.selectedSpec and (" " .. snap.selectedSpec:gsub("^%l", string.upper)) or "")
            table.insert(opts, { value = "profile:" .. n, label = n, sub = sub })
        end
        for _, k in ipairs(FP.GetSortedPresetOverrideKeys()) do
            local snap = ForeverPrepCharDB.presetOverrides[k]
            table.insert(opts, { value = "override:" .. k, label = (snap and snap.label) or k, sub = "|cff3ee082[Saved Preset]|r" })
        end
        if #opts == 0 then
            FP.Print("No saved profiles or preset overrides yet — dial in your amounts and click |cff3ee082Save Preset|r or |cff3ee082Save As...|r")
            return
        end
        FP.ShowDropdownMenu(self, opts, function(val)
            if val:sub(1, 8) == "profile:" then
                FP.LoadProfile(val:sub(9))
            elseif val:sub(1, 9) == "override:" then
                FP.LoadPresetOverrideByKey(val:sub(10))
            end
        end, 340)
    end)
    profileDropBtn:SetPoint("TOPLEFT", 86, -6)

    saveProfBtn = CreateBtn(deck, 92, 22, "Save Preset", function()
        if ForeverPrepCharDB.activeProfile then
            FP.SaveProfile(ForeverPrepCharDB.activeProfile)
        elseif ForeverPrepCharDB.activePresetKey then
            FP.SaveCurrentToPreset()
        else
            ShowSaveProfilePopup()
        end
    end)
    saveProfBtn:SetPoint("LEFT", profileDropBtn, "RIGHT", 6, 0)
    saveProfBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Save Current Setup & Bag Amounts", 1, 1, 1)
        if ForeverPrepCharDB.activeProfile then
            GameTooltip:AddLine("Updates custom profile: " .. ForeverPrepCharDB.activeProfile, 0.24, 0.88, 0.51)
        else
            GameTooltip:AddLine("Saves your customized amounts & tweaks to this character's override for the active preset.", 0.24, 0.88, 0.51, true)
            GameTooltip:AddLine("Stored separately in SavedVariables so future addon updates never overwrite it.", 0.75, 0.85, 0.95, true)
        end
        GameTooltip:Show()
    end)
    saveProfBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    saveAsProfBtn = CreateBtn(deck, 84, 22, "|cff3ee082Save As...|r", function() ShowSaveProfilePopup() end, "emerald")
    saveAsProfBtn:SetPoint("LEFT", saveProfBtn, "RIGHT", 5, 0)

    delProfBtn = CreateBtn(deck, 60, 22, "|cffe85454Delete|r", function()
        if ForeverPrepCharDB.activeProfile then
            FP.DeleteProfile(ForeverPrepCharDB.activeProfile)
        else
            FP.Print("To revert a customized stock preset, click |cfff5a623Reset Stock|r on the Stock Preset row below.")
        end
    end, "danger")
    delProfBtn:SetPoint("LEFT", saveAsProfBtn, "RIGHT", 5, 0)

    -- Row 2 inside deck: Stock Class/Spec/Farm Presets
    local pLbl = deck:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); pLbl:SetPoint("TOPLEFT", 10, -39); pLbl:SetText("|cffe2b75bStock Preset:|r")
    classDropBtn = CreateBtn(deck, 96, 22, "Priest  v", function(self)
        local opts = {}
        for _, c in ipairs(FP.CLASSES) do table.insert(opts, { value = c.id, label = c.label }) end
        FP.ShowDropdownMenu(self, opts, function(val) pendingClass = val; pendingSpec = GetClassObj(val).specs[1].id; FP.RefreshUI() end, 145)
    end)
    classDropBtn:SetPoint("TOPLEFT", 86, -34)

    specDropBtn = CreateBtn(deck, 184, 22, "Holy  v", function(self)
        local cls = GetClassObj(pendingClass or ForeverPrepCharDB.selectedClass or "PRIEST")
        local opts = {}
        for _, s in ipairs(cls.specs) do
            local ov = FP.HasPresetOverride(cls.id, s.id, pendingTier)
            table.insert(opts, { value = s.id, label = s.label, sub = ov and "|cff3ee082[Saved]|r" or nil })
        end
        FP.ShowDropdownMenu(self, opts, function(val) pendingSpec = val; FP.RefreshUI() end, 226)
    end)
    specDropBtn:SetPoint("LEFT", classDropBtn, "RIGHT", 6, 0)

    tierStdBtn = CreateBtn(deck, 68, 22, "Standard", function() pendingTier = "standard"; FP.RefreshUI() end); tierStdBtn:SetPoint("LEFT", specDropBtn, "RIGHT", 6, 0)
    tierSwtBtn = CreateBtn(deck, 62, 22, "Sweaty", function() pendingTier = "sweaty"; FP.RefreshUI() end); tierSwtBtn:SetPoint("LEFT", tierStdBtn, "RIGHT", 4, 0)

    loadPresetBtn = CreateBtn(deck, 92, 22, "Load Stock", function() FP.ApplySpecPreset(pendingClass, pendingSpec, pendingTier, false) end)
    loadPresetBtn:SetPoint("TOPLEFT", 522, -34)

    resetStockBtn = CreateBtn(deck, 92, 22, "|cfff5a623Reset Stock|r", function() FP.ResetPresetToStock(pendingClass, pendingSpec, pendingTier) end, "gold")
    resetStockBtn:SetPoint("LEFT", loadPresetBtn, "RIGHT", 5, 0)
    resetStockBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Reset Preset to Stock Defaults", 1, 0.85, 0.35)
        GameTooltip:AddLine("Clears your saved override for this preset and reloads the fresh stock blueprint.", 0.85, 0.90, 0.95, true)
        GameTooltip:Show()
    end)
    resetStockBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Row 3 inside deck: Raid Comp Availability Bar
    local compLbl = deck:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); compLbl:SetPoint("TOPLEFT", 10, -67); compLbl:SetText("|cffe2b75bRaid Comp:|r")
    local cx = 86
    for _, comp in ipairs(FP.RAID_COMP) do
        local w = math.max(48, #comp.label * 6 + 15)
        local cb = CreateBtn(deck, w, 20, comp.label, function() FP.SetCompAvailable(comp.id, not FP.IsCompAvailable(comp.id)); FP.RefreshAll() end)
        cb._id, cb._label = comp.id, comp.label; cb:SetPoint("TOPLEFT", cx, -63)
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(comp.tip, 1, 1, 1)
            GameTooltip:AddLine("Click to toggle ON/OFF for this raid comp.", 0.72, 0.85, 0.95)
            GameTooltip:AddLine("Turning OFF silences alerts & unlocks non-stacking covers if any exist.", 0.24, 0.88, 0.51)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        table.insert(compButtons, cb); cx = cx + w + 4
    end

    -- Navigation Tabs Strip
    local tx = 14
    for _, tab in ipairs(FP.TABS) do
        local w = math.max(96, #tab.label * 7 + 26)
        local tb = CreateBtn(f, w, 25, tab.label, function() HideDropdown(); activeTab = tab.id; FP.RefreshUI() end)
        tb._id, tb._label = tab.id, tab.label; tb:SetPoint("TOPLEFT", tx, -154)
        local acc = tb:CreateTexture(nil, "OVERLAY")
        acc:SetPoint("BOTTOMLEFT", 1, 1); acc:SetPoint("BOTTOMRIGHT", -1, 1); acc:SetHeight(2)
        acc:SetColorTexture(T.bdEmerald[1], T.bdEmerald[2], T.bdEmerald[3], 1)
        acc:Hide()
        tb.accent = acc
        table.insert(tabButtons, tb); tx = tx + w + 6
    end

    local tabLine = f:CreateTexture(nil, "ARTWORK")
    tabLine:SetPoint("TOPLEFT", 14, -181); tabLine:SetPoint("TOPRIGHT", -14, -181); tabLine:SetHeight(1)
    tabLine:SetColorTexture(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.55)

    panelMap.slots  = BuildSlotsTab(f)
    panelMap.buffs  = BuildChecklistTab(f, "buff", "ForeverPrepBuffsScroll")
    panelMap.combat = BuildChecklistTab(f, "combat", "ForeverPrepCombatScroll")
    panelMap.ah     = BuildAHTab(f)
    panelMap.custom = BuildCustomTab(f)
    panelMap.layout = BuildLayoutTab(f)

    -- Footer Action Bar
    local ftrBar = CreateFrame("Frame", nil, f, "BackdropTemplate")
    ftrBar:SetPoint("BOTTOMLEFT", 1, 1); ftrBar:SetPoint("BOTTOMRIGHT", -1, 1); ftrBar:SetHeight(46)
    StyleFrame(ftrBar, { 0.082, 0.094, 0.122, 1 }, { 0.14, 0.17, 0.22, 0.5 })

    local ftrLine = ftrBar:CreateTexture(nil, "OVERLAY")
    ftrLine:SetPoint("TOPLEFT", 0, 0); ftrLine:SetPoint("TOPRIGHT", 0, 0); ftrLine:SetHeight(1)
    ftrLine:SetColorTexture(T.bdGold[1], T.bdGold[2], T.bdGold[3], 0.55)

    local syncBtn = CreateBtn(ftrBar, 146, 28, "|cff3ee082Sync Restock to AH|r", function() FP.SyncToAuctionator(ForeverPrepCharDB.ahMode or "smart") end, "emerald"); syncBtn:SetPoint("LEFT", 12, 0)
    local scanBtn = CreateBtn(ftrBar, 110, 28, "|cffe2b75bPrice Check AH|r", function() FP.RunPriceCheckScan() end, "gold"); scanBtn:SetPoint("LEFT", syncBtn, "RIGHT", 6, 0)
    local fullBtn = CreateBtn(ftrBar, 96, 28, "Sync Full List", function() FP.SyncToAuctionator("full") end); fullBtn:SetPoint("LEFT", scanBtn, "RIGHT", 6, 0)
    local copyBtn = CreateBtn(ftrBar, 102, 28, "Copy AH String", function() FP.ShowImportStringPopup(ForeverPrepCharDB.ahMode or "smart") end); copyBtn:SetPoint("LEFT", fullBtn, "RIGHT", 6, 0)

    lockHudBtn = CreateBtn(ftrBar, 82, 28, "Lock HUD", function() ForeverPrepCharDB.hudLocked = not ForeverPrepCharDB.hudLocked; FP.RefreshAll() end); lockHudBtn:SetPoint("RIGHT", -12, 0)
    testHudBtn = CreateBtn(ftrBar, 78, 28, "Test HUD", function() FP.testMode = not FP.testMode; FP.RefreshAll() end); testHudBtn:SetPoint("RIGHT", lockHudBtn, "LEFT", -6, 0)
    hudToggleBtn = CreateBtn(ftrBar, 78, 28, "HUD: On", function() FP.ToggleHUD() end); hudToggleBtn:SetPoint("RIGHT", testHudBtn, "LEFT", -6, 0)

    f:Hide(); FP.mainFrame = f
end

function FP.ToggleUI()
    if not FP.mainFrame then FP.InitUI() end
    if FP.mainFrame:IsShown() then FP.mainFrame:Hide()
    else pendingClass, pendingSpec, pendingTier = ForeverPrepCharDB.selectedClass, ForeverPrepCharDB.selectedSpec, ForeverPrepCharDB.presetTier; FP.RefreshAll(); FP.mainFrame:Show(); FP.RefreshUI() end
end
