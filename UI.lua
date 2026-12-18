local addonName, FP = ...

local activeTab = "slots"
local tabButtons, compButtons, panelMap = {}, {}, {}
local summaryText, testHudBtn, lockHudBtn
local profileDropBtn, saveProfBtn, saveAsProfBtn, delProfBtn
local classDropBtn, specDropBtn, tierStdBtn, tierSwtBtn, loadPresetBtn, resetStockBtn
local pendingClass, pendingSpec, pendingTier
local dropdownFrame, profilePopup

local function StyleFrame(f, bgR, bgG, bgB, bgA, bdR, bdG, bdB)
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    f:SetBackdropColor(bgR or 0.08, bgG or 0.09, bgB or 0.12, bgA or 0.96)
    f:SetBackdropBorderColor(bdR or 0.24, bdG or 0.29, bdB or 0.37, 1)
end

local function CreateBtn(parent, w, h, text, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    StyleFrame(b, 0.13, 0.16, 0.22, 1, 0.28, 0.35, 0.45)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER"); fs:SetText(text)
    b.label = fs
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(0.19, 0.25, 0.34, 1); self:SetBackdropBorderColor(0.43, 0.91, 0.72, 0.9) end)
    b:SetScript("OnLeave", function(self) if not self._active then self:SetBackdropColor(0.13, 0.16, 0.22, 1); self:SetBackdropBorderColor(0.28, 0.35, 0.45, 1) end end)
    b:SetScript("OnClick", onClick)
    return b
end

function FP.ShowDropdownMenu(anchorBtn, options, onPick, width)
    if not dropdownFrame then
        dropdownFrame = CreateFrame("Frame", "ForeverPrepDropdownMenu", UIParent, "BackdropTemplate")
        dropdownFrame:SetFrameStrata("FULLSCREEN_DIALOG"); dropdownFrame:EnableMouse(true)
        StyleFrame(dropdownFrame, 0.06, 0.07, 0.10, 0.99, 0.43, 0.91, 0.72)
        dropdownFrame.rows = {}; dropdownFrame:Hide()
    end
    if dropdownFrame:IsShown() and dropdownFrame._anchor == anchorBtn then dropdownFrame:Hide(); return end
    dropdownFrame._anchor = anchorBtn
    local menuW, rowH = width or math.max(190, anchorBtn:GetWidth()), 24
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
            r:SetScript("OnEnter", function(self) self:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8" }); self:SetBackdropColor(0.18, 0.28, 0.34, 1) end)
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
        r.label:SetText(opt.label .. (opt.sub and ("  |cff94a3b8" .. opt.sub .. "|r") or ""))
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
        profilePopup:SetSize(360, 138)
        profilePopup:SetPoint("CENTER")
        profilePopup:SetFrameStrata("DIALOG")
        profilePopup:SetMovable(true); profilePopup:EnableMouse(true); profilePopup:RegisterForDrag("LeftButton")
        profilePopup:SetScript("OnDragStart", profilePopup.StartMoving)
        profilePopup:SetScript("OnDragStop", profilePopup.StopMovingOrSizing)
        StyleFrame(profilePopup, 0.07, 0.08, 0.11, 0.98, 0.43, 0.91, 0.72)

        local title = profilePopup:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("TOPLEFT", 14, -12)
        title:SetText("|cff6ee7b7Save Current Setup as Profile|r")

        local sub = profilePopup:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        sub:SetPoint("TOPLEFT", 14, -30)
        sub:SetText("Example: Barrow 10m (1 Pally), Hyjal Sweaty, Onyxia Farm")

        local bg = CreateFrame("Frame", nil, profilePopup, "BackdropTemplate")
        bg:SetSize(332, 26); bg:SetPoint("TOPLEFT", 14, -52)
        StyleFrame(bg, 0.04, 0.05, 0.08, 1, 0.28, 0.35, 0.45)

        local eb = CreateFrame("EditBox", nil, bg)
        eb:SetFontObject(ChatFontNormal)
        eb:SetPoint("TOPLEFT", 6, -4); eb:SetPoint("BOTTOMRIGHT", -6, 4)
        eb:SetAutoFocus(true)
        eb:SetScript("OnEscapePressed", function() profilePopup:Hide() end)
        eb:SetScript("OnEnterPressed", function(self)
            if FP.SaveProfile(self:GetText()) then profilePopup:Hide() end
        end)
        profilePopup.editBox = eb

        local saveBtn = CreateBtn(profilePopup, 110, 24, "|cff6ee7b7Save Profile|r", function()
            if FP.SaveProfile(profilePopup.editBox:GetText()) then profilePopup:Hide() end
        end)
        saveBtn:SetPoint("BOTTOMRIGHT", -104, 12)

        local cancelBtn = CreateBtn(profilePopup, 84, 24, "Cancel", function() profilePopup:Hide() end)
        cancelBtn:SetPoint("BOTTOMRIGHT", -14, 12)
    end
    profilePopup:Show()
    profilePopup.editBox:SetText(ForeverPrepCharDB.activeProfile or "")
    profilePopup.editBox:HighlightText()
    profilePopup.editBox:SetFocus()
end

-- Shared Missing Raid Buff Replacements Panel (Raid-usable consumables only; no campfire buffs)
local function BuildMissingCoverBox(parent)
    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    box:SetPoint("TOPLEFT", 0, 0); box:SetPoint("TOPRIGHT", 0, 0)
    StyleFrame(box, 0.14, 0.11, 0.05, 0.96, 0.78, 0.56, 0.16)

    local hdr = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    hdr:SetPoint("TOPLEFT", 8, -5)
    hdr:SetText("|cfffbbf24Missing Raid Buff Replacements|r  |cff94a3b8(1-click to slot raid-usable consumable covers)|r")
    box.hdr = hdr

    box.recRows = {}
    for i = 1, 3 do
        local r = CreateFrame("Frame", nil, box)
        r:SetHeight(24)
        r:SetPoint("TOPLEFT", 6, -20 - (i - 1) * 25)
        r:SetPoint("TOPRIGHT", -6, -20 - (i - 1) * 25)

        local txt = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("LEFT", 2, 0); txt:SetWidth(300); txt:SetJustifyH("LEFT")
        r.txt = txt

        r.covBtns = {}
        for j = 1, 3 do
            local cb = CreateBtn(r, 126, 20, "", function(self)
                if self._slot and self._key then
                    FP.SetSlotChoice(self._slot, self._key)
                    local e = FP.CATALOG_BY_KEY[self._key]
                    if e and ForeverPrepCharDB.targets[self._key] == nil then
                        ForeverPrepCharDB.targets[self._key] = e.defaultTarget or 5
                    end
                    FP.Print("Slotted cover consumable: |cff6ee7b7" .. (e and e.name or self._key) .. "|r")
                    FP.RefreshAll()
                end
            end)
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
            box.hdr:SetText(string.format("|cfffbbf24Missing Raid Buff Replacements|r  |cff94a3b8(+%d more off in Raid Comp)|r", extra))
        else
            box.hdr:SetText("|cfffbbf24Non-Stacking Raid Buff Replacements|r  |cff94a3b8(only shows unlocked covers you aren't already using)|r")
        end

        for i = 1, 3 do
            local r = box.recRows[i]
            local rec = recs[i]
            if rec then
                r.txt:SetText("|cffff6b6bNo " .. rec.label .. ":|r |cffcbd5e1" .. (rec.note or "") .. "|r")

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
                    if rec.totalCovers > 0 then
                        r.okLbl:SetText("|cff6ee7b7All suggested cover consumables already slotted!|r")
                    else
                        r.okLbl:SetText("|cff94a3b8" .. (rec.note or "No direct raid consumable substitute.") .. "|r")
                    end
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
        return h + 4
    end

    box:Hide()
    return box
end

-- TAB 1: EXCLUSIVE CONSUMABLE SLOTS
local function BuildSlotsTab(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetPoint("TOPLEFT", 14, -156); p:SetPoint("BOTTOMRIGHT", -14, 50)

    local coverBox = BuildMissingCoverBox(p)
    p.coverBox = coverBox

    local warnBox = CreateFrame("Frame", nil, p, "BackdropTemplate")
    warnBox:SetPoint("TOPLEFT", 0, 0); warnBox:SetPoint("TOPRIGHT", 0, 0); warnBox:SetHeight(24)
    StyleFrame(warnBox, 0.16, 0.12, 0.05, 0.92, 0.65, 0.45, 0.12)
    local warnText = warnBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    warnText:SetPoint("LEFT", 8, 0); warnText:SetPoint("RIGHT", -8, 0); warnText:SetJustifyH("LEFT")
    p.warnBox, p.warnText = warnBox, warnText

    local sf = CreateFrame("ScrollFrame", "ForeverPrepSlotsScroll", p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, -28); sf:SetPoint("BOTTOMRIGHT", -24, 0)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(690, 10); sf:SetScrollChild(child)
    p.scrollFrame, p.rows = sf, {}

    for i, slot in ipairs(FP.SLOTS) do
        local row = CreateFrame("Frame", nil, child, "BackdropTemplate")
        row:SetSize(690, 32); row:SetPoint("TOPLEFT", 0, -(i - 1) * 35)
        StyleFrame(row, 0.10, 0.12, 0.16, 0.94, 0.18, 0.22, 0.29)
        row._slot = slot

        local sLbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        sLbl:SetPoint("LEFT", 8, 0); sLbl:SetWidth(205); sLbl:SetJustifyH("LEFT"); sLbl:SetText("|cffcbd5e1" .. slot.label .. "|r")

        local pickBtn = CreateBtn(row, 232, 24, "-- None --", function(self)
            local locked, lockReason = FP.IsSlotLocked(slot.id)
            if locked then FP.Print("|cfffbbf24" .. lockReason .. "|r"); return end
            local opts = { { value = "none", label = "|cff94a3b8-- None (Off) --|r" } }
            for _, item in ipairs(FP.GetSlotOptions(slot.id)) do
                table.insert(opts, { value = item.key, label = item.label or item.name, sub = item.coverFor and "|cff6ee7b7[Cover]|r" or (item.note or ""), icon = FP.GetEntryIcon(item) })
            end
            FP.ShowDropdownMenu(self, opts, function(val) FP.SetSlotChoice(slot.id, val); FP.RefreshAll() end, 340)
        end)
        pickBtn:SetPoint("LEFT", sLbl, "RIGHT", 6, 0)
        pickBtn.label:ClearAllPoints(); pickBtn.label:SetPoint("LEFT", 26, 0); pickBtn.label:SetWidth(196); pickBtn.label:SetJustifyH("LEFT")
        local pIcon = pickBtn:CreateTexture(nil, "ARTWORK"); pIcon:SetSize(18, 18); pIcon:SetPoint("LEFT", 4, 0); pIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        pickBtn.icon = pIcon; row.pickBtn = pickBtn

        local st = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        st:SetPoint("LEFT", pickBtn, "RIGHT", 6, 0); st:SetWidth(78); st:SetJustifyH("CENTER"); row.statusText = st

        local bag = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        bag:SetPoint("LEFT", st, "RIGHT", 4, 0); bag:SetWidth(66); bag:SetJustifyH("RIGHT"); row.bagText = bag

        local mBtn = CreateBtn(row, 20, 20, "-", function()
            local e = FP.CATALOG_BY_KEY[FP.GetSlotChoice(slot.id) or ""]
            if not e then return end
            FP.SetTarget(e.key, FP.GetTarget(e) - (IsControlKeyDown() and 100 or (IsShiftKeyDown() and 5 or 1))); FP.RefreshAll()
        end)
        mBtn:SetPoint("LEFT", bag, "RIGHT", 8, 0); row.minusBtn = mBtn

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
    child:SetHeight(#FP.SLOTS * 35 + 10)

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
                row:SetPoint("TOPLEFT", 0, -(visibleIdx - 1) * 35)
                row:Show()
                local locked, lockMsg = FP.IsSlotLocked(slot.id)
                local entry = (not locked) and FP.CATALOG_BY_KEY[FP.GetSlotChoice(slot.id) or ""] or nil
                if locked then
                row.pickBtn.icon:Hide(); row.pickBtn.label:SetText("|cff94a3b8" .. lockMsg .. "|r")
                row.statusText:SetText("|cff64748bLocked|r"); row.bagText:SetText("")
                row.minusBtn:Hide(); row.targetText:Hide(); row.plusBtn:Hide()
            elseif not entry then
                row.pickBtn.icon:Hide(); row.pickBtn.label:SetText("|cff64748b-- None --|r")
                row.statusText:SetText("|cff64748bOff|r"); row.bagText:SetText("")
                row.minusBtn:Hide(); row.targetText:Hide(); row.plusBtn:Hide()
            else
                row.pickBtn.icon:SetTexture(FP.GetEntryIcon(entry)); row.pickBtn.icon:Show()
                row.pickBtn.label:SetText("|cffffffff" .. (entry.label or entry.name) .. "|r")
                local state, remSec, bagCount, target = FP.EvaluateEntry(entry)
                if state == "ACTIVE" then row.statusText:SetText("|cff6ee7b7ACTIVE" .. ((remSec and remSec > 0) and (" " .. FP.FormatTimeShort(remSec)) or "") .. "|r")
                elseif state == "LOW_TIME" then row.statusText:SetText("|cfffbbf24LOW " .. FP.FormatTimeShort(remSec) .. "|r")
                else row.statusText:SetText("|cffff6b6bMISSING|r") end
                if entry.isBuffOnly then
                    row.bagText:SetText(""); row.minusBtn:Hide(); row.targetText:Hide(); row.plusBtn:Hide()
                else
                    row.bagText:SetText(string.format("%s%d|r / %d", (target > 0 and bagCount < target) and "|cffff6b6b" or "|cff6ee7b7", bagCount, target))
                    row.minusBtn:Show(); row.targetText:Show(); row.plusBtn:Show(); row.targetText:SetText(tostring(target))
                end
            end
            end
        end
        child:SetHeight(math.max(10, visibleIdx * 35 + 10))
    end
    p:Hide(); return p
end

-- TAB 2 & 3: RAID BUFFS / COMBAT & PET
local function BuildChecklistTab(parent, kindFilter, scrollName)
    local p = CreateFrame("Frame", nil, parent)
    p:SetPoint("TOPLEFT", 14, -156); p:SetPoint("BOTTOMRIGHT", -14, 50)
    local coverBox = (kindFilter == "buff") and BuildMissingCoverBox(p) or nil
    p.coverBox = coverBox
    local sf = CreateFrame("ScrollFrame", scrollName, p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, 0); sf:SetPoint("BOTTOMRIGHT", -24, 0)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(690, 10); sf:SetScrollChild(child)
    p.scrollFrame, p.rows = sf, {}

    local entries = {}
    for _, e in ipairs(FP.CATALOG) do if e.kind == kindFilter then table.insert(entries, e) end end

    for i, entry in ipairs(entries) do
        local row = CreateFrame("Frame", nil, child, "BackdropTemplate")
        row:SetSize(690, 32); row:SetPoint("TOPLEFT", 0, -(i - 1) * 35)
        StyleFrame(row, 0.10, 0.12, 0.16, 0.94, 0.18, 0.22, 0.29)
        row._entry = entry

        local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
        cb:SetSize(24, 24); cb:SetPoint("LEFT", 6, 0)
        cb:SetScript("OnClick", function(self)
            if kindFilter == "buff" then FP.SetBuffEnabled(entry.key, self:GetChecked()) else FP.SetCombatEnabled(entry.key, self:GetChecked()) end
            FP.RefreshAll()
        end)
        row.check = cb

        local icon = row:CreateTexture(nil, "ARTWORK"); icon:SetSize(22, 22); icon:SetPoint("LEFT", cb, "RIGHT", 4, 0); icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        row.icon = icon

        local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal"); nameText:SetPoint("LEFT", icon, "RIGHT", 8, 5); nameText:SetWidth(270); nameText:SetJustifyH("LEFT"); row.nameText = nameText
        local noteText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); noteText:SetPoint("LEFT", icon, "RIGHT", 8, -7); noteText:SetWidth(270); noteText:SetJustifyH("LEFT"); row.noteText = noteText
        local statusText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); statusText:SetPoint("LEFT", nameText, "RIGHT", 6, 0); statusText:SetWidth(110); statusText:SetJustifyH("CENTER"); row.statusText = statusText
        local bagText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); bagText:SetPoint("LEFT", statusText, "RIGHT", 6, 0); bagText:SetWidth(86); bagText:SetJustifyH("RIGHT"); row.bagText = bagText

        if kindFilter == "buff" and entry.compReq then
            local compPill = CreateBtn(row, 84, 20, "In Comp", function()
                FP.SetCompAvailable(entry.compReq, not FP.IsCompAvailable(entry.compReq))
                FP.RefreshAll()
            end)
            compPill:SetPoint("RIGHT", -10, 0)
            row.compPill = compPill
        end
        if kindFilter ~= "buff" then
            local mBtn = CreateBtn(row, 20, 20, "-", function()
                FP.SetTarget(entry.key, FP.GetTarget(entry) - (IsControlKeyDown() and 100 or (IsShiftKeyDown() and 5 or 1))); FP.RefreshAll()
            end)
            mBtn:SetPoint("LEFT", bagText, "RIGHT", 10, 0)
            local tLbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); tLbl:SetPoint("LEFT", mBtn, "RIGHT", 2, 0); tLbl:SetWidth(38); tLbl:SetJustifyH("CENTER"); row.targetText = tLbl
            local pBtn = CreateBtn(row, 20, 20, "+", function()
                FP.SetTarget(entry.key, FP.GetTarget(entry) + (IsControlKeyDown() and 100 or (IsShiftKeyDown() and 5 or 1))); FP.RefreshAll()
            end)
            pBtn:SetPoint("LEFT", tLbl, "RIGHT", 2, 0)
        end
        p.rows[i] = row
    end
    child:SetHeight(#entries * 35 + 10)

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
                row:SetPoint("TOPLEFT", 0, -(visibleIdx - 1) * 35)
                row:Show()

                local enabled = (kindFilter == "buff") and FP.IsBuffEnabled(e.key) or FP.IsCombatEnabled(e.key)
                local compOk = (not e.compReq) or FP.IsCompAvailable(e.compReq)
                row.check:SetChecked(enabled); row.icon:SetTexture(FP.GetEntryIcon(e))
                row.nameText:SetText(((enabled and compOk) and "|cffffffff" or "|cff8b95a5") .. (e.label or e.name) .. "|r")
                row.noteText:SetText(e.note or "")
                if not enabled then row.statusText:SetText("|cff64748bOff|r")
                elseif not compOk then row.statusText:SetText("|cff94a3b8No Comp|r")
                else
                    local state, remSec = FP.EvaluateEntry(e)
                    if state == "ACTIVE" then row.statusText:SetText("|cff6ee7b7ACTIVE" .. ((remSec and remSec > 0) and (" " .. FP.FormatTimeShort(remSec)) or "") .. "|r")
                    elseif state == "LOW_TIME" then row.statusText:SetText("|cfffbbf24LOW " .. FP.FormatTimeShort(remSec) .. "|r")
                    elseif state == "NO_PET" then row.statusText:SetText("|cff94a3b8No Pet|r")
                    elseif state == "STOCK_LOW" then row.statusText:SetText("|cfffb923cLOW STOCK|r")
                    elseif state == "STOCK_OK" then row.statusText:SetText("|cff6ee7b7STOCK OK|r")
                    else row.statusText:SetText("|cffff6b6bMISSING|r") end
                end
                if kindFilter ~= "buff" then
                    local bag, tgt = FP.GetBagCount(e), FP.GetTarget(e)
                    row.bagText:SetText(string.format("%s%d|r / %d", (tgt > 0 and bag < tgt) and "|cffff6b6b" or "|cff6ee7b7", bag, tgt))
                    row.targetText:SetText(tostring(tgt))
                else
                    if row.compPill then
                        row.bagText:SetText("")
                        row.compPill._active = compOk
                        if compOk then
                            row.compPill:SetBackdropColor(0.11, 0.21, 0.19, 1)
                            row.compPill:SetBackdropBorderColor(0.43, 0.91, 0.72, 0.85)
                            row.compPill.label:SetText("|cff6ee7b7In Comp|r")
                        else
                            row.compPill:SetBackdropColor(0.20, 0.14, 0.06, 1)
                            row.compPill:SetBackdropBorderColor(0.85, 0.58, 0.16, 0.95)
                            row.compPill.label:SetText("|cfffbbf24Missing!|r")
                        end
                    else
                        local tag = e.selfGroup and "|cfffbbf24Imbue|r" or (e.isSelf and "|cff93c5fdSelf|r" or "|cff64748bRaid|r")
                        row.bagText:SetText(tag)
                    end
                end
            end
        end
        child:SetHeight(math.max(10, visibleIdx * 35 + 10))
    end
    p:Hide(); return p
end

-- TAB 4: AH & CRAFT-VS-BUY SCANNER
local function BuildAHTab(parent)
    local p = CreateFrame("Frame", nil, parent)
    p:SetPoint("TOPLEFT", 14, -156); p:SetPoint("BOTTOMRIGHT", -14, 50)

    local scanBtn = CreateBtn(p, 168, 24, "|cfffde047Price Check AH (All+Mats)|r", function() FP.RunPriceCheckScan() end)
    scanBtn:SetPoint("TOPLEFT", 0, 0)
    local modeLbl = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); modeLbl:SetPoint("LEFT", scanBtn, "RIGHT", 14, 0); modeLbl:SetText("List Mode:")

    p.modeBtns = {}
    local mx = 248
    for _, m in ipairs({ { id = "smart", label = "Smart (Cheapest)" }, { id = "outright", label = "Outright" }, { id = "mats", label = "Raw Mats" } }) do
        local w = (m.id == "smart") and 112 or 74
        local b = CreateBtn(p, w, 24, m.label, function() ForeverPrepCharDB.ahMode = m.id; FP.RefreshUI() end)
        b._id, b._label = m.id, m.label; b:SetPoint("TOPLEFT", mx, 0)
        table.insert(p.modeBtns, b); mx = mx + w + 5
    end
    p.estText = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); p.estText:SetPoint("TOPRIGHT", -2, -6)

    local hdr = CreateFrame("Frame", nil, p, "BackdropTemplate")
    hdr:SetPoint("TOPLEFT", 0, -30); hdr:SetPoint("TOPRIGHT", -24, -30); hdr:SetHeight(20)
    StyleFrame(hdr, 0.08, 0.10, 0.14, 1, 0.22, 0.27, 0.35)
    local function HdrCol(txt, x, w, align)
        local fs = hdr:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        fs:SetPoint("LEFT", x, 0); fs:SetWidth(w); fs:SetJustifyH(align or "LEFT"); fs:SetText(txt)
    end
    HdrCol("Item", 8, 200, "LEFT"); HdrCol("Need", 214, 48, "CENTER"); HdrCol("Buy / ea", 268, 86, "RIGHT")
    HdrCol("Craft / ea", 360, 86, "RIGHT"); HdrCol("Verdict", 456, 134, "CENTER"); HdrCol("Override", 598, 76, "CENTER")

    local sf = CreateFrame("ScrollFrame", "ForeverPrepAHScroll", p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 0, -54); sf:SetPoint("BOTTOMRIGHT", -24, 34)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(690, 10); sf:SetScrollChild(child)
    p.scrollChild, p.rowPool = child, {}
    p.footer = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    p.footer:SetPoint("BOTTOMLEFT", 2, 6); p.footer:SetPoint("BOTTOMRIGHT", -2, 6); p.footer:SetJustifyH("LEFT")

    p.Refresh = function()
        local curMode = ForeverPrepCharDB.ahMode or "smart"
        for _, b in ipairs(p.modeBtns) do
            b._active = (b._id == curMode)
            b:SetBackdropBorderColor(b._active and 0.43 or 0.28, b._active and 0.91 or 0.35, b._active and 0.72 or 0.45, 1)
            b.label:SetText((b._active and "|cff6ee7b7" or "") .. b._label .. (b._active and "|r" or ""))
        end
        local plan = FP.BuildShoppingPlan(curMode)
        p.estText:SetText("Est. Restock: " .. FP.FormatCopper(plan.estTotalCopper))
        local rows = FP.GetActiveConsumablesDeduplicated()
        for _, r in ipairs(p.rowPool) do r:Hide() end

        for i, rowData in ipairs(rows) do
            local r = p.rowPool[i]
            if not r then
                r = CreateFrame("Frame", nil, p.scrollChild, "BackdropTemplate")
                r:SetSize(690, 28); StyleFrame(r, 0.10, 0.12, 0.16, 0.92, 0.18, 0.22, 0.28)
                local function Col(x, w, align)
                    local fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    fs:SetPoint("LEFT", x, 0); fs:SetWidth(w); fs:SetJustifyH(align or "LEFT"); return fs
                end
                r.nameText, r.needText, r.buyText, r.craftText, r.verdText = Col(8, 200, "LEFT"), Col(214, 48, "CENTER"), Col(268, 86, "RIGHT"), Col(360, 86, "RIGHT"), Col(456, 134, "CENTER")
                r.overBtn = CreateBtn(r, 70, 20, "Auto", function(self) if self._key then FP.CycleItemOverride(self._key) end end)
                r.overBtn:SetPoint("LEFT", 602, 0)
                p.rowPool[i] = r
            end
            local eco = FP.ComputeRowEconomics(rowData)
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -(i - 1) * 30)
            r.nameText:SetText("|cffffffff" .. eco.name .. "|r")
            r.needText:SetText((eco.missing > 0 and "|cfffbbf24-" or "|cff6ee7b7") .. tostring(eco.missing) .. "|r")
            r.buyText:SetText(FP.FormatCopper(eco.buyUnit)); r.craftText:SetText(FP.FormatCopper(eco.craftUnit))

            if eco.verdict == "CRAFT" then r.verdText:SetText("|cff6ee7b7CRAFT|r" .. (eco.savingsUnit > 0 and (" (" .. FP.FormatCopper(eco.savingsUnit) .. ")") or ""))
            elseif eco.verdict == "BUY" then r.verdText:SetText("|cff93c5fdBUY|r" .. (eco.savingsUnit > 0 and (" (" .. FP.FormatCopper(eco.savingsUnit) .. ")") or ""))
            elseif eco.verdict == "TURNIN" then r.verdText:SetText("|cfffde047TURN-IN (E'ko/Parts)|r")
            elseif eco.verdict == "VENDOR" then r.verdText:SetText("|cffc084fcVENDOR STOP|r")
            elseif eco.verdict == "FARM" then r.verdText:SetText("|cff94a3b8BoP FARM|r")
            else r.verdText:SetText("|cff64748bRun Price Check|r") end

            r.overBtn._key = eco.key
            if eco.acquisition == "ah" and eco.recipe then
                r.overBtn:Show()
                local o = eco.override
                r.overBtn.label:SetText((o == "craft" and "|cff6ee7b7Craft|r") or (o == "buy" and "|cff93c5fdBuy|r") or "Auto")
            else r.overBtn:Hide() end
            r:Show()
        end
        p.scrollChild:SetHeight(math.max(10, #rows * 30 + 6))

        if #plan.vendorStops > 0 then
            local parts = {}
            for _, v in ipairs(plan.vendorStops) do table.insert(parts, v.qty .. "x " .. v.name) end
            p.footer:SetText("|cffc084fcVendor Stops:|r " .. table.concat(parts, ", ") .. "   |   |cff64748bOpen Alchemy/Cooking to auto-update live recipes.|r")
        else
            p.footer:SetText("|cff64748bTip: Stand at AH -> click Price Check AH -> run list in Auctionator -> return here for Craft-vs-Buy savings.|r")
        end
    end
    p:Hide(); return p
end

-- TAB 5: CUSTOM ITEMS + MACRO ICON PICKER
local function BuildCustomTab(parent)
    local p = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    p:SetPoint("TOPLEFT", 14, -156); p:SetPoint("BOTTOMRIGHT", -14, 50)
    StyleFrame(p, 0.09, 0.11, 0.15, 0.94, 0.20, 0.25, 0.33)
    local selectedIcon, selectedMode = nil, "consumable"

    local iconBtn = CreateFrame("Button", nil, p, "BackdropTemplate")
    iconBtn:SetSize(44, 44); iconBtn:SetPoint("TOPLEFT", 14, -14)
    StyleFrame(iconBtn, 0.04, 0.05, 0.08, 1, 0.43, 0.91, 0.72)
    local iconTex = iconBtn:CreateTexture(nil, "ARTWORK")
    iconTex:SetPoint("TOPLEFT", 3, -3); iconTex:SetPoint("BOTTOMRIGHT", -3, 3)
    iconTex:SetTexture(FP.FALLBACK_ICONS.custom); iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    iconBtn:SetScript("OnClick", function()
        FP.OpenIconPicker(function(tex) selectedIcon = tex; iconTex:SetTexture(tex or FP.FALLBACK_ICONS.custom) end)
    end)
    local iconHint = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); iconHint:SetPoint("TOP", iconBtn, "BOTTOM", 0, -3); iconHint:SetText("Pick Icon")

    local function MakeInput(lblTxt, x, y, w, def)
        local l = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); l:SetPoint("TOPLEFT", x, y); l:SetText(lblTxt)
        local bg = CreateFrame("Frame", nil, p, "BackdropTemplate"); bg:SetSize(w, 22); bg:SetPoint("TOPLEFT", x + 135, y + 4)
        StyleFrame(bg, 0.04, 0.05, 0.08, 1, 0.25, 0.31, 0.41)
        local eb = CreateFrame("EditBox", nil, bg); eb:SetFontObject(ChatFontNormal)
        eb:SetPoint("TOPLEFT", 5, -3); eb:SetPoint("BOTTOMRIGHT", -5, 3); eb:SetAutoFocus(false); eb:SetText(def or "")
        eb:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        return eb
    end
    local nameEB = MakeInput("Exact Item / Buff:", 76, -16, 250, "")
    local buffEB = MakeInput("Aura Name (opt):", 76, -44, 250, "")
    local tgtEB  = MakeInput("Target Bag Count:", 76, -72, 70, "10")

    local modeBtns = {}
    local function UpdateModes()
        for _, b in ipairs(modeBtns) do
            b._active = (b._id == selectedMode)
            b:SetBackdropBorderColor(b._active and 0.43 or 0.28, b._active and 0.91 or 0.35, b._active and 0.72 or 0.45, 1)
            b.label:SetText((b._active and "|cff6ee7b7" or "") .. b._text .. (b._active and "|r" or ""))
        end
    end
    for i, m in ipairs({ { id = "consumable", label = "Buff + Bag" }, { id = "bagOnly", label = "Stock Only" }, { id = "mh", label = "MH Oil/Stone" }, { id = "oh", label = "OH Oil/Stone" }, { id = "pet", label = "Pet Buff" }, { id = "buffOnly", label = "Raid Buff" } }) do
        local b = CreateBtn(p, 84, 22, m.label, function() selectedMode = m.id; UpdateModes() end)
        b._id, b._text = m.id, m.label; b:SetPoint("TOPLEFT", 14 + (i - 1) * 89, -104); table.insert(modeBtns, b)
    end
    UpdateModes()

    local addBtn = CreateBtn(p, 150, 24, "|cff6ee7b7+ Add Custom Entry|r", function()
        if FP.AddCustomItem(nameEB:GetText(), buffEB:GetText(), tgtEB:GetText(), selectedMode, selectedIcon) then
            nameEB:SetText(""); buffEB:SetText(""); selectedIcon = nil; iconTex:SetTexture(FP.FALLBACK_ICONS.custom)
        end
    end)
    addBtn:SetPoint("TOPLEFT", 554, -103)

    local sf = CreateFrame("ScrollFrame", "ForeverPrepCustomScroll", p, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 10, -138); sf:SetPoint("BOTTOMRIGHT", -28, 10)
    local child = CreateFrame("Frame", nil, sf); child:SetSize(670, 10); sf:SetScrollChild(child)
    p.scrollChild, p.rowPool = child, {}

    p.Refresh = function()
        local list = ForeverPrepCharDB.customItems or {}
        for _, r in ipairs(p.rowPool) do r:Hide() end
        for i, entry in ipairs(list) do
            local r = p.rowPool[i]
            if not r then
                r = CreateFrame("Frame", nil, p.scrollChild, "BackdropTemplate")
                r:SetSize(670, 32); StyleFrame(r, 0.10, 0.12, 0.16, 0.94, 0.18, 0.22, 0.29)
                r.check = CreateFrame("CheckButton", nil, r, "UICheckButtonTemplate"); r.check:SetSize(22, 22); r.check:SetPoint("LEFT", 6, 0)
                r.iconBtn = CreateFrame("Button", nil, r); r.iconBtn:SetSize(24, 24); r.iconBtn:SetPoint("LEFT", r.check, "RIGHT", 4, 0)
                r.iconBtn.tex = r.iconBtn:CreateTexture(nil, "ARTWORK"); r.iconBtn.tex:SetAllPoints(); r.iconBtn.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                r.nameText = r:CreateFontString(nil, "OVERLAY", "GameFontNormal"); r.nameText:SetPoint("LEFT", r.iconBtn, "RIGHT", 8, 0); r.nameText:SetWidth(270); r.nameText:SetJustifyH("LEFT")
                r.noteText = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); r.noteText:SetPoint("LEFT", r.nameText, "RIGHT", 8, 0); r.noteText:SetWidth(150); r.noteText:SetJustifyH("LEFT")
                r.bagText = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); r.bagText:SetPoint("LEFT", r.noteText, "RIGHT", 8, 0); r.bagText:SetWidth(90); r.bagText:SetJustifyH("RIGHT")
                local delBtn = CreateBtn(r, 22, 20, "X", function() if r._entry then FP.DeleteCustomItem(r._entry.key) end end); delBtn:SetPoint("RIGHT", -6, 0)
                p.rowPool[i] = r
            end
            r._entry = entry; r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -(i - 1) * 35)
            r.check:SetChecked(entry.enabled ~= false)
            r.check:SetScript("OnClick", function(self) entry.enabled = self:GetChecked() and true or false; FP.RefreshAll() end)
            r.iconBtn.tex:SetTexture(FP.GetEntryIcon(entry))
            r.iconBtn:SetScript("OnClick", function() FP.OpenIconPicker(function(tex) entry.customIcon = tex; FP.RefreshAll() end) end)
            r.nameText:SetText("|cffffffff" .. entry.name .. "|r"); r.noteText:SetText(entry.note or "")
            r.bagText:SetText(entry.isBuffOnly and "Buff Only" or string.format("%d / %d", FP.GetBagCount(entry), FP.GetTarget(entry)))
            r:Show()
        end
        p.scrollChild:SetHeight(math.max(10, #list * 35 + 8))
    end
    p:Hide(); return p
end

-- TAB 6: BARTENDER-STYLE HUD LAYOUT (Independent Main & Low-Stock Bar Customization)
local function BuildLayoutTab(parent)
    local p = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    p:SetPoint("TOPLEFT", 14, -156); p:SetPoint("BOTTOMRIGHT", -14, 50)
    StyleFrame(p, 0.09, 0.11, 0.15, 0.94, 0.20, 0.25, 0.33)
    p.refreshers = {}

    local editingBar = "main" -- "main" | "stock"
    local function ActiveBar() return FP.GetBarLayout(editingBar) end

    local function AddCheck(label, x, y, getter, setter)
        local cb = CreateFrame("CheckButton", nil, p, "UICheckButtonTemplate"); cb:SetSize(22, 22); cb:SetPoint("TOPLEFT", x, y)
        local fs = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); fs:SetPoint("LEFT", cb, "RIGHT", 4, 0); fs:SetText(label)
        cb:SetScript("OnClick", function(self) setter(self:GetChecked() and true or false); FP.RefreshAll() end)
        table.insert(p.refreshers, function() cb:SetChecked(getter() == true) end)
    end
    local function AddOptionGroup(label, x, y, opts, getter, setter, btnW)
        local l = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); l:SetPoint("TOPLEFT", x, y); l:SetText("|cffcbd5e1" .. label .. "|r")
        local btns = {}
        for i, o in ipairs(opts) do
            local w = btnW or 92
            local b = CreateBtn(p, w, 22, o.label, function() setter(o.id); FP.RefreshAll() end)
            b._id, b._label = o.id, o.label; b:SetPoint("TOPLEFT", x + (i - 1) * (w + 5), y - 18); table.insert(btns, b)
        end
        table.insert(p.refreshers, function()
            local cur = getter()
            for _, b in ipairs(btns) do
                b._active = (b._id == cur)
                b:SetBackdropBorderColor(b._active and 0.43 or 0.28, b._active and 0.91 or 0.35, b._active and 0.72 or 0.45, 1)
                b.label:SetText((b._active and "|cff6ee7b7" or "") .. b._label .. (b._active and "|r" or ""))
            end
        end)
    end
    local function AddStepper(label, x, y, getter, setter, fmtFn, stepVal, minV, maxV)
        local l = p:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); l:SetPoint("TOPLEFT", x, y); l:SetText(label)
        local mBtn = CreateBtn(p, 22, 20, "-", function() setter(math.max(minV, getter() - stepVal)); FP.RefreshAll() end); mBtn:SetPoint("TOPLEFT", x + 178, y + 4)
        local valTxt = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); valTxt:SetPoint("LEFT", mBtn, "RIGHT", 4, 0); valTxt:SetWidth(48); valTxt:SetJustifyH("CENTER")
        local pBtn = CreateBtn(p, 22, 20, "+", function() setter(math.min(maxV, getter() + stepVal)); FP.RefreshAll() end); pBtn:SetPoint("LEFT", valTxt, "RIGHT", 4, 0)
        table.insert(p.refreshers, function() valTxt:SetText(fmtFn(getter())) end)
    end

    -- Left Column: Global HUD Settings
    local globHdr = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    globHdr:SetPoint("TOPLEFT", 16, -12); globHdr:SetText("|cff6ee7b7Global HUD Behavior|r")

    AddCheck("Enable Out-of-Combat HUD", 14, -36, function() return ForeverPrepCharDB.hudEnabled end, function(v) ForeverPrepCharDB.hudEnabled = v end)
    AddCheck("Lock HUD Bars (hide drag handles)", 14, -62, function() return ForeverPrepCharDB.hudLocked end, function(v) ForeverPrepCharDB.hudLocked = v end)
    AddCheck("Show Low-Stock Combat Pots on HUD", 14, -88, function() return ForeverPrepCharDB.showLowStockHUD end, function(v) ForeverPrepCharDB.showLowStockHUD = v end)
    AddCheck("Split Low-Stock into Separate Bar", 14, -114,
        function() return ForeverPrepCharDB.layout.splitLowStock end,
        function(v)
            ForeverPrepCharDB.layout.splitLowStock = v
            if not v then editingBar = "main" end
        end)
    AddCheck("Show Floating 'FP' Quick-Launcher", 14, -140, function() return ForeverPrepCharDB.showLauncher end, function(v) ForeverPrepCharDB.showLauncher = v; FP.UpdateLauncherVisibility() end)

    AddOptionGroup("Show HUD When:", 18, -176, { { id = "always", label = "Always OOC" }, { id = "group", label = "Party / Raid" }, { id = "raid", label = "Raid Only" } },
        function() return ForeverPrepCharDB.hudMode end, function(v) ForeverPrepCharDB.hudMode = v end, 94)

    AddStepper("Expiring Warning (min):", 18, -236, function() return ForeverPrepCharDB.lowTimerMinutes or 5 end, function(v) ForeverPrepCharDB.lowTimerMinutes = v end, function(v) return v .. "m" end, 1, 1, 30)

    local resetBtn = CreateBtn(p, 190, 24, "Reset HUD & Stock Positions", function()
        ForeverPrepCharDB.hudPos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -170 }
        ForeverPrepCharDB.stockPos = { point = "CENTER", relPoint = "CENTER", x = 0, y = -230 }
        if not InCombatLockdown() then
            if ForeverPrepHUDAnchor then ForeverPrepHUDAnchor:ClearAllPoints(); ForeverPrepHUDAnchor:SetPoint("CENTER", 0, -170) end
            if ForeverPrepStockAnchor then ForeverPrepStockAnchor:ClearAllPoints(); ForeverPrepStockAnchor:SetPoint("CENTER", 0, -230) end
        end
        FP.Print("HUD bar positions reset.")
    end)
    resetBtn:SetPoint("TOPLEFT", 18, -278)

    local tipTxt = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    tipTxt:SetPoint("TOPLEFT", 18, -314); tipTxt:SetWidth(315); tipTxt:SetJustifyH("LEFT")
    tipTxt:SetText("Tip: Click 'Test HUD' below while tweaking to preview both bars live. Check 'Split Low-Stock' to customize the Low-Stock bar's own orientation, size, and sort order.")

    -- Vertical divider
    local div = p:CreateTexture(nil, "ARTWORK")
    div:SetColorTexture(0.22, 0.27, 0.35, 0.8)
    div:SetSize(1, 360); div:SetPoint("TOPLEFT", 346, -10)

    -- Right Column: Per-Bar Selector + Bartender Controls
    local barMainBtn = CreateBtn(p, 114, 24, "Main Buffs Bar", function() editingBar = "main"; FP.RefreshUI() end)
    barMainBtn:SetPoint("TOPLEFT", 362, -12)

    local barStockBtn = CreateBtn(p, 110, 24, "Low-Stock Bar", function()
        if ForeverPrepCharDB.layout.splitLowStock then
            editingBar = "stock"; FP.RefreshUI()
        else
            FP.Print("|cfffbbf24Enable 'Split Low-Stock into Separate Bar' on the left first.|r")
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

    local copyBarBtn = CreateBtn(p, 108, 24, "Copy Main->Stock", function() FP.CopyMainLayoutToStock() end)
    copyBarBtn:SetPoint("LEFT", barStockBtn, "RIGHT", 8, 0)

    table.insert(p.refreshers, function()
        local split = ForeverPrepCharDB.layout.splitLowStock == true
        if not split then editingBar = "main" end
        barMainBtn._active = (editingBar == "main")
        barMainBtn:SetBackdropBorderColor(barMainBtn._active and 0.43 or 0.28, barMainBtn._active and 0.91 or 0.35, barMainBtn._active and 0.72 or 0.45, 1)
        barMainBtn.label:SetText(barMainBtn._active and "|cff6ee7b7Main Buffs Bar|r" or "Main Buffs Bar")

        barStockBtn._active = (editingBar == "stock")
        if not split then
            barStockBtn:SetBackdropBorderColor(0.20, 0.22, 0.27, 1)
            barStockBtn.label:SetText("|cff64748bLow-Stock Bar|r")
        elseif barStockBtn._active then
            barStockBtn:SetBackdropBorderColor(0.98, 0.55, 0.16, 1)
            barStockBtn.label:SetText("|cfffb923cLow-Stock Bar|r")
        else
            barStockBtn:SetBackdropBorderColor(0.28, 0.35, 0.45, 1)
            barStockBtn.label:SetText("Low-Stock Bar")
        end
        copyBarBtn:SetShown(split)
    end)

    AddOptionGroup("Bar Orientation (Flow):", 362, -46, { { id = "horizontal", label = "Rows (Horizontal)" }, { id = "vertical", label = "Columns (Vertical)" } },
        function() return ActiveBar().flow end, function(v) ActiveBar().flow = v end, 145)
    AddOptionGroup("Horizontal Growth:", 362, -94, { { id = "right", label = "Left -> Right" }, { id = "left", label = "Right -> Left" }, { id = "center", label = "Center Out" } },
        function() return ActiveBar().growX end, function(v) ActiveBar().growX = v end, 95)
    AddOptionGroup("Vertical Growth:", 362, -142, { { id = "down", label = "Grow Down" }, { id = "up", label = "Grow Up" } },
        function() return ActiveBar().growY end, function(v) ActiveBar().growY = v end, 145)
    AddOptionGroup("Sort Icons By:", 362, -190, { { id = "category", label = "Category" }, { id = "actionable", label = "Click-First" }, { id = "urgency", label = "Urgency" } },
        function() return ActiveBar().sortMode end, function(v) ActiveBar().sortMode = v end, 95)

    AddStepper("Icons Per Row / Col:", 362, -242, function() return ActiveBar().iconsPerLine or 10 end, function(v) ActiveBar().iconsPerLine = v end, tostring, 1, 1, 20)
    AddStepper("Icon Size (px):", 362, -268, function() return ActiveBar().iconSize or 40 end, function(v) ActiveBar().iconSize = v end, function(v) return v .. "px" end, 2, 24, 64)
    AddStepper("Icon Padding (px):", 362, -294, function() return ActiveBar().padding or 6 end, function(v) ActiveBar().padding = v end, function(v) return v .. "px" end, 1, -2, 16)
    AddStepper("Bar Scale:", 362, -320, function() return math.floor((ActiveBar().hudScale or 1.0) * 100 + 0.5) end, function(v) ActiveBar().hudScale = v / 100 end, function(v) return v .. "%" end, 10, 60, 160)
    AddStepper("Bar Opacity (Alpha):", 362, -346, function() return math.floor((ActiveBar().alpha or 1.0) * 100 + 0.5) end, function(v) ActiveBar().alpha = v / 100 end, function(v) return v .. "%" end, 10, 20, 100)

    AddCheck("Clean Icon Zoom (crop default borders)", 360, -366, function() return ActiveBar().zoomIcons ~= false end, function(v) ActiveBar().zoomIcons = v end)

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
    local dirty = ForeverPrepCharDB.profileDirty and " |cfffbbf24*|r" or ""
    if ap then
        profileDropBtn.label:SetText("|cff6ee7b7" .. ap .. "|r" .. dirty .. "  v")
        saveProfBtn.label:SetText(ForeverPrepCharDB.profileDirty and "|cfffbbf24Save|r" or "Save")
        delProfBtn:SetAlpha(1.0)
    elseif ForeverPrepCharDB.activePresetKey then
        local curCls = ForeverPrepCharDB.selectedClass or cls.id
        local curSpc = ForeverPrepCharDB.selectedSpec or spc.id
        local curTier = ForeverPrepCharDB.presetTier or "standard"
        local hasOv = FP.HasPresetOverride(curCls, curSpc, curTier)
        local badge = hasOv and " |cff6ee7b7(Saved)|r" or " |cff94a3b8(Stock)|r"
        local lbl = FP.GetPresetDisplayLabel(curCls, curSpc, curTier)
        profileDropBtn.label:SetText("|cffffffff" .. lbl .. "|r" .. badge .. dirty .. "  v")
        saveProfBtn.label:SetText(ForeverPrepCharDB.profileDirty and "|cfffbbf24Save Preset|r" or "Save Preset")
        delProfBtn:SetAlpha(0.40)
    else
        profileDropBtn.label:SetText("|cff94a3b8-- Saved Profiles & Presets --|r  v")
        saveProfBtn.label:SetText("Save")
        delProfBtn:SetAlpha(0.40)
    end

    classDropBtn.label:SetText(cls.label .. "  v")
    local hasPendingOverride = FP.HasPresetOverride(cls.id, spc.id, pendingTier)
    specDropBtn.label:SetText(spc.label .. (hasPendingOverride and " |cff6ee7b7*|r" or "") .. "  v")

    -- Hide Standard/Sweaty buttons for farm/specialty presets (like DM Tribute Run)
    if spc.noTier then
        tierStdBtn:Hide(); tierSwtBtn:Hide()
    else
        tierStdBtn:Show(); tierSwtBtn:Show()
        tierStdBtn._active, tierSwtBtn._active = (pendingTier == "standard"), (pendingTier == "sweaty")
        tierStdBtn:SetBackdropBorderColor(tierStdBtn._active and 0.43 or 0.28, tierStdBtn._active and 0.91 or 0.35, tierStdBtn._active and 0.72 or 0.45, 1)
        tierStdBtn.label:SetText(tierStdBtn._active and "|cff6ee7b7Standard|r" or "Standard")
        tierSwtBtn:SetBackdropBorderColor(tierSwtBtn._active and 0.98 or 0.28, tierSwtBtn._active and 0.75 or 0.35, tierSwtBtn._active and 0.14 or 0.45, 1)
        tierSwtBtn.label:SetText(tierSwtBtn._active and "|cfffbbf24Sweaty|r" or "Sweaty")
    end

    loadPresetBtn.label:SetText(hasPendingOverride and "|cff6ee7b7Load Saved|r" or "Load Stock")
    resetStockBtn:SetShown(hasPendingOverride)

    for _, cb in ipairs(compButtons) do
        local on = FP.IsCompAvailable(cb._id); cb._active = on
        if on then cb:SetBackdropColor(0.11, 0.21, 0.19, 1); cb:SetBackdropBorderColor(0.43, 0.91, 0.72, 0.9); cb.label:SetText("|cff6ee7b7" .. cb._label .. "|r")
        else cb:SetBackdropColor(0.10, 0.11, 0.14, 1); cb:SetBackdropBorderColor(0.24, 0.26, 0.32, 1); cb.label:SetText("|cff64748b" .. cb._label .. "|r") end
    end

    for _, tb in ipairs(tabButtons) do
        tb._active = (tb._id == activeTab)
        if tb._active then tb:SetBackdropColor(0.16, 0.24, 0.30, 1); tb:SetBackdropBorderColor(0.43, 0.91, 0.72, 1); tb.label:SetText("|cff6ee7b7" .. tb._label .. "|r")
        else tb:SetBackdropColor(0.11, 0.13, 0.18, 1); tb:SetBackdropBorderColor(0.24, 0.29, 0.37, 1); tb.label:SetText(tb._label) end
    end

    local missingBuffs, shortStock = 0, 0
    for _, e in ipairs(FP.GetActiveTrackedEntries()) do
        local state, _, bag, tgt = FP.EvaluateEntry(e)
        if state == "MISSING" or state == "LOW_TIME" then missingBuffs = missingBuffs + 1 end
        if e.kind ~= "buff" and not e.isBuffOnly and tgt > 0 and bag < tgt then shortStock = shortStock + 1 end
    end
    summaryText:SetText(string.format("Missing Buffs: %s%d|r   |   Short Stock: %s%d|r", missingBuffs > 0 and "|cffff6b6b" or "|cff6ee7b7", missingBuffs, shortStock > 0 and "|cfffbbf24" or "|cff6ee7b7", shortStock))
    testHudBtn.label:SetText(FP.testMode and "|cff6ee7b7Testing HUD|r" or "Test HUD")
    lockHudBtn.label:SetText(ForeverPrepCharDB.hudLocked and "|cfffbbf24Unlock HUD|r" or "Lock HUD")

    for id, panel in pairs(panelMap) do
        if id == activeTab then panel:Show(); if panel.Refresh then panel.Refresh() end else panel:Hide() end
    end
end

function FP.InitUI()
    if FP.mainFrame then return end
    local f = CreateFrame("Frame", "ForeverPrepMainFrame", UIParent, "BackdropTemplate")
    f:SetSize(752, 624); f:SetPoint("CENTER"); f:SetFrameStrata("HIGH")
    f:SetMovable(true); f:EnableMouse(true); f:SetClampedToScreen(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) HideDropdown(); self:StartMoving() end)
    f:SetScript("OnDragStop", f.StopMovingOrSizing); f:SetScript("OnHide", HideDropdown)
    StyleFrame(f, 0.07, 0.08, 0.11, 0.97, 0.28, 0.34, 0.44)
    table.insert(UISpecialFrames, "ForeverPrepMainFrame")

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); title:SetPoint("TOPLEFT", 16, -12)
    title:SetText("|cff6ee7b7Forever|rPrep  |cff94a3b8v" .. FP.VERSION .. "|r")
    summaryText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); summaryText:SetPoint("TOPRIGHT", -44, -16)
    CreateBtn(f, 24, 22, "X", function() f:Hide() end):SetPoint("TOPRIGHT", -12, -11)

    -- Row 2: Custom Saved Profiles & Active Preset Save Bar (100% separate from Stock Presets)
    local profLbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); profLbl:SetPoint("TOPLEFT", 16, -42); profLbl:SetText("|cff6ee7b7My Saved:|r")
    profileDropBtn = CreateBtn(f, 306, 22, "-- Saved Profiles & Presets --  v", function(self)
        local opts = {}
        for _, n in ipairs(FP.GetSortedProfileNames()) do
            local snap = ForeverPrepCharDB.savedProfiles[n]
            local sub = "[Custom]" .. (snap and snap.selectedSpec and (" " .. snap.selectedSpec:gsub("^%l", string.upper)) or "")
            table.insert(opts, { value = "profile:" .. n, label = n, sub = sub })
        end
        for _, k in ipairs(FP.GetSortedPresetOverrideKeys()) do
            local snap = ForeverPrepCharDB.presetOverrides[k]
            table.insert(opts, { value = "override:" .. k, label = (snap and snap.label) or k, sub = "|cff6ee7b7[Saved Preset]|r" })
        end
        if #opts == 0 then
            FP.Print("No saved profiles or preset overrides yet — dial in your amounts and click |cff6ee7b7Save Preset|r or |cff6ee7b7Save As...|r")
            return
        end
        FP.ShowDropdownMenu(self, opts, function(val)
            if val:sub(1, 8) == "profile:" then
                FP.LoadProfile(val:sub(9))
            elseif val:sub(1, 9) == "override:" then
                FP.LoadPresetOverrideByKey(val:sub(10))
            end
        end, 330)
    end)
    profileDropBtn:SetPoint("TOPLEFT", 92, -37)

    saveProfBtn = CreateBtn(f, 88, 22, "Save Preset", function()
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
            GameTooltip:AddLine("Updates custom profile: " .. ForeverPrepCharDB.activeProfile, 0.43, 0.91, 0.72)
        else
            GameTooltip:AddLine("Saves your customized amounts & tweaks to this character's override for the active preset.", 0.43, 0.91, 0.72, true)
            GameTooltip:AddLine("Stored separately in SavedVariables so future addon updates never overwrite it.", 0.75, 0.85, 0.95, true)
        end
        GameTooltip:Show()
    end)
    saveProfBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    saveAsProfBtn = CreateBtn(f, 82, 22, "|cff6ee7b7Save As...|r", function() ShowSaveProfilePopup() end)
    saveAsProfBtn:SetPoint("LEFT", saveProfBtn, "RIGHT", 5, 0)

    delProfBtn = CreateBtn(f, 58, 22, "|cffff6b6bDelete|r", function()
        if ForeverPrepCharDB.activeProfile then
            FP.DeleteProfile(ForeverPrepCharDB.activeProfile)
        else
            FP.Print("To revert a customized stock preset, click |cfffbbf24Reset Stock|r on the Stock Preset row below.")
        end
    end)
    delProfBtn:SetPoint("LEFT", saveAsProfBtn, "RIGHT", 5, 0)

    -- Row 3: Stock Class/Spec/Farm Presets (read-only blueprints + user override support)
    local pLbl = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); pLbl:SetPoint("TOPLEFT", 16, -70); pLbl:SetText("Stock Preset:")
    classDropBtn = CreateBtn(f, 96, 22, "Priest  v", function(self)
        local opts = {}
        for _, c in ipairs(FP.CLASSES) do table.insert(opts, { value = c.id, label = c.label }) end
        FP.ShowDropdownMenu(self, opts, function(val) pendingClass = val; pendingSpec = GetClassObj(val).specs[1].id; FP.RefreshUI() end, 140)
    end)
    classDropBtn:SetPoint("TOPLEFT", 92, -65)

    specDropBtn = CreateBtn(f, 178, 22, "Holy  v", function(self)
        local cls = GetClassObj(pendingClass or ForeverPrepCharDB.selectedClass or "PRIEST")
        local opts = {}
        for _, s in ipairs(cls.specs) do
            local ov = FP.HasPresetOverride(cls.id, s.id, pendingTier)
            table.insert(opts, { value = s.id, label = s.label, sub = ov and "|cff6ee7b7[Saved]|r" or nil })
        end
        FP.ShowDropdownMenu(self, opts, function(val) pendingSpec = val; FP.RefreshUI() end, 220)
    end)
    specDropBtn:SetPoint("LEFT", classDropBtn, "RIGHT", 6, 0)

    tierStdBtn = CreateBtn(f, 68, 22, "Standard", function() pendingTier = "standard"; FP.RefreshUI() end); tierStdBtn:SetPoint("LEFT", specDropBtn, "RIGHT", 6, 0)
    tierSwtBtn = CreateBtn(f, 62, 22, "Sweaty", function() pendingTier = "sweaty"; FP.RefreshUI() end); tierSwtBtn:SetPoint("LEFT", tierStdBtn, "RIGHT", 4, 0)

    loadPresetBtn = CreateBtn(f, 90, 22, "Load Stock", function() FP.ApplySpecPreset(pendingClass, pendingSpec, pendingTier, false) end)
    loadPresetBtn:SetPoint("TOPLEFT", 518, -65)

    resetStockBtn = CreateBtn(f, 88, 22, "|cfffbbf24Reset Stock|r", function() FP.ResetPresetToStock(pendingClass, pendingSpec, pendingTier) end)
    resetStockBtn:SetPoint("LEFT", loadPresetBtn, "RIGHT", 5, 0)
    resetStockBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Reset Preset to Stock Defaults", 1, 0.85, 0.35)
        GameTooltip:AddLine("Clears your saved override for this preset and reloads the fresh stock blueprint.", 0.85, 0.90, 0.95, true)
        GameTooltip:Show()
    end)
    resetStockBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    -- Row 4: Raid Comp Availability Bar
    local compLbl = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); compLbl:SetPoint("TOPLEFT", 16, -98); compLbl:SetText("Raid Comp:")
    local cx = 92
    for _, comp in ipairs(FP.RAID_COMP) do
        local w = math.max(46, #comp.label * 6 + 14)
        local cb = CreateBtn(f, w, 20, comp.label, function() FP.SetCompAvailable(comp.id, not FP.IsCompAvailable(comp.id)); FP.RefreshAll() end)
        cb._id, cb._label = comp.id, comp.label; cb:SetPoint("TOPLEFT", cx, -94)
        cb:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(comp.tip, 1, 1, 1)
            GameTooltip:AddLine("Click to toggle ON/OFF for this raid comp.", 0.72, 0.85, 0.95)
            GameTooltip:AddLine("Turning OFF silences alerts & unlocks non-stacking covers if any exist.", 0.43, 0.91, 0.72)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        table.insert(compButtons, cb); cx = cx + w + 4
    end

    -- Row 5: Navigation Tabs
    local tx = 14
    for _, tab in ipairs(FP.TABS) do
        local w = math.max(92, #tab.label * 7 + 22)
        local tb = CreateBtn(f, w, 24, tab.label, function() HideDropdown(); activeTab = tab.id; FP.RefreshUI() end)
        tb._id, tb._label = tab.id, tab.label; tb:SetPoint("TOPLEFT", tx, -124)
        table.insert(tabButtons, tb); tx = tx + w + 6
    end

    panelMap.slots  = BuildSlotsTab(f)
    panelMap.buffs  = BuildChecklistTab(f, "buff", "ForeverPrepBuffsScroll")
    panelMap.combat = BuildChecklistTab(f, "combat", "ForeverPrepCombatScroll")
    panelMap.ah     = BuildAHTab(f)
    panelMap.custom = BuildCustomTab(f)
    panelMap.layout = BuildLayoutTab(f)

    local syncBtn = CreateBtn(f, 152, 28, "|cff6ee7b7Sync Restock to AH|r", function() FP.SyncToAuctionator(ForeverPrepCharDB.ahMode or "smart") end); syncBtn:SetPoint("BOTTOMLEFT", 14, 12)
    local scanBtn = CreateBtn(f, 120, 28, "Price Check AH", function() FP.RunPriceCheckScan() end); scanBtn:SetPoint("LEFT", syncBtn, "RIGHT", 6, 0)
    local fullBtn = CreateBtn(f, 100, 28, "Sync Full List", function() FP.SyncToAuctionator("full") end); fullBtn:SetPoint("LEFT", scanBtn, "RIGHT", 6, 0)
    local copyBtn = CreateBtn(f, 108, 28, "Copy AH String", function() FP.ShowImportStringPopup(ForeverPrepCharDB.ahMode or "smart") end); copyBtn:SetPoint("LEFT", fullBtn, "RIGHT", 6, 0)
    testHudBtn = CreateBtn(f, 92, 28, "Test HUD", function() FP.testMode = not FP.testMode; FP.RefreshAll() end); testHudBtn:SetPoint("BOTTOMRIGHT", -112, 12)
    lockHudBtn = CreateBtn(f, 92, 28, "Lock HUD", function() ForeverPrepCharDB.hudLocked = not ForeverPrepCharDB.hudLocked; FP.RefreshAll() end); lockHudBtn:SetPoint("BOTTOMRIGHT", -14, 12)

    f:Hide(); FP.mainFrame = f
end

function FP.ToggleUI()
    if not FP.mainFrame then FP.InitUI() end
    if FP.mainFrame:IsShown() then FP.mainFrame:Hide()
    else pendingClass, pendingSpec, pendingTier = ForeverPrepCharDB.selectedClass, ForeverPrepCharDB.selectedSpec, ForeverPrepCharDB.presetTier; FP.RefreshAll(); FP.mainFrame:Show(); FP.RefreshUI() end
end
