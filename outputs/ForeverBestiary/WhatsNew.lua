local _, F = ...

-- What's New: a themed panel listing each version's changes, opened once after login when the
-- installed version is newer than the last version this player saw.
local window
local WIDTH, HEIGHT = 600, 520

-- Compare two addon versions such as "0.3.44", "1.0.0-rc.2" and "1.0.0".
-- Returns 1 if a is newer, -1 if older, 0 if equal, nil if either is not a version.
function F.CompareVersions(a, b)
    local function parse(v)
        if not F.IsText(v) then return nil end
        local major, minor, patch, rc = v:match("^%s*v?(%d+)%.(%d+)%.(%d+)%-rc%.(%d+)%s*$")
        if not major then
            major, minor, patch = v:match("^%s*v?(%d+)%.(%d+)%.(%d+)%s*$")
        end
        if not major then return nil end
        -- A release comes after its own release candidates.
        return {tonumber(major), tonumber(minor), tonumber(patch), rc and tonumber(rc) or math.huge}
    end
    local pa, pb = parse(a), parse(b)
    if not pa or not pb then return nil end
    for i = 1, 4 do
        if pa[i] ~= pb[i] then return pa[i] > pb[i] and 1 or -1 end
    end
    return 0
end

function F.NewsAutoPopupEnabled()
    return not (F.db and F.db.settings and F.db.settings.newsAutoPopup == false)
end

function F.SetNewsAutoPopup(enabled)
    if not F.db or F.readOnly then return false end
    F.db.settings.newsAutoPopup = enabled and true or false
    return true
end

local function markSeen()
    if F.db and not F.readOnly and F.IsText(F.version) then
        F.db.settings.newsSeenVersion = F.version
    end
end

-- Decide what to do after login. Returns "show", "silent" (record without showing) or "none".
function F.NewsLoginAction()
    if not F.db then return "none" end
    local seen = F.db.settings.newsSeenVersion
    if seen == F.version then return "none" end
    if seen ~= nil then
        local newer = F.CompareVersions(F.version, seen)
        -- A downgrade, or a saved value that is not a version, is recorded without a popup.
        if newer ~= 1 then return "silent" end
    end
    if not F.NewsAutoPopupEnabled() then return "silent" end
    return "show"
end

local announced = false
function F.CheckWhatsNew()
    local action = F.NewsLoginAction()
    if action == "none" then return action end
    -- Do not open windows during combat; try again when combat ends.
    if F.Safe(InCombatLockdown) then F.newsPending = true; return "later" end
    if not announced then
        announced = true
        F.Message("Forever Codex updated to " .. tostring(F.version) .. " - /codex news")
    end
    if action == "show" then F.OpenWhatsNew() end
    markSeen()
    return action
end

local KIND_COLOR = {New = "6fdc8c", Fixed = "f0c060", Changed = "8fc8f0"}

-- The newest versions are shown in full; older history sits behind a "Show older" toggle.
F.NEWS_EXPANDED = 4
-- Returns the entries to display and how many older ones are folded away.
function F.NewsEntries(showAll)
    local all = F.Changelog or {}
    if showAll then return all, 0 end
    local shown = {}
    for i = 1, math.min(F.NEWS_EXPANDED, #all) do shown[i] = all[i] end
    return shown, #all - #shown
end

local function buildText(showAll)
    local lines = {}
    local entries, hidden = F.NewsEntries(showAll)
    for _, entry in ipairs(entries) do
        local head = "|cffffd27a" .. entry.version .. "|r"
        if entry.label then head = head .. " |cffb0a8a0" .. entry.label .. "|r" end
        if entry.date then head = head .. "  |cffb0a8a0" .. entry.date .. "|r" end
        if entry.version == F.version then head = head .. "  |cff6fdc8c(installed)|r" end
        lines[#lines + 1] = head
        for _, item in ipairs(entry.items or {}) do
            local color = KIND_COLOR[item.kind] or "ffffff"
            lines[#lines + 1] = "  |cff" .. color .. item.kind .. ":|r " .. item.text
        end
        lines[#lines + 1] = " "
    end
    if hidden > 0 then
        lines[#lines + 1] = "|cffb0a8a0" .. hidden .. " older version" .. (hidden == 1 and "" or "s") .. " hidden. Use Show older to read them.|r"
    end
    return table.concat(lines, "\n")
end

local function create()
    local w = F.CreateProfessionPanel("whatsNew", "ForeverCodexWhatsNew", "Forever Codex - What's New", WIDTH, HEIGHT, true)
    window = w
    local P = F.UI.pad
    w.heading = F.Label(w, "heading", "What's New", P, -38, 300)
    w.subtitle = F.Label(w, "small", "", P, -64, WIDTH - 2 * P)
    w.scroll = CreateFrame("ScrollFrame", nil, w, "UIPanelScrollFrameTemplate")
    w.scroll:SetPoint("TOPLEFT", P, -86)
    w.scroll:SetSize(WIDTH - 2 * P - 26, 290)
    F.AddScrollCue(w.scroll)
    w.body = CreateFrame("Frame", nil, w.scroll)
    w.body:SetSize(WIDTH - 2 * P - 26, 290)
    w.scroll:SetScrollChild(w.body)
    w.text = w.body:CreateFontString(nil, "OVERLAY", F.UI.font.small)
    w.text:SetPoint("TOPLEFT", 0, 0)
    w.text:SetWidth(WIDTH - 2 * P - 30)
    w.text:SetJustifyH("LEFT")
    w.TintText(w.text, "body")

    w.older = F.Button(w, "Show older", WIDTH - P - 170, -36, 170, function()
        w.showOlder = not w.showOlder
        w.scroll:SetVerticalScroll(0)
        w.refresh()
    end)
    F.SetTooltip(w.older, "Show or hide the history of earlier versions.")
    w.bugLabel = F.Label(w, "label", "Report a bug: select the address and press Ctrl+C to copy it.", P, -384, WIDTH - 2 * P)
    w.email = CreateFrame("EditBox", nil, w, "InputBoxTemplate")
    w.email:SetPoint("TOPLEFT", P + 6, -404)
    w.email:SetSize(WIDTH - 2 * P - 12, 22)
    w.email:SetAutoFocus(false)
    w.email:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    w.email:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    w.email:SetScript("OnMouseUp", function(self) self:HighlightText() end)
    -- Read-only in effect: any edit is replaced by the address, so it can be selected but not changed.
    w.email:SetScript("OnTextChanged", function(self)
        local want = F.CONTACT_EMAIL or ""
        if self:GetText() ~= want then self:SetText(want) end
    end)
    w.email:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

    w.auto = F.Button(w, "", P, -440, 250, function()
        if not F.SetNewsAutoPopup(not F.NewsAutoPopupEnabled()) then
            F.Message("Settings are read-only until you update the addon."); return
        end
        w.refresh()
    end)
    F.SetTooltip(w.auto, "Choose whether this panel opens by itself after an update. You can always open it with /codex news.")
    F.Button(w, "Close", WIDTH - P - 100, -440, 100, function() F.CloseManaged("whatsNew") end)

    function w.refresh()
        w.subtitle:SetText("Installed version " .. tostring(F.version))
        local _, hidden = F.NewsEntries(false)
        w.text:SetText(buildText(w.showOlder))
        w.older:SetText(w.showOlder and "Hide older" or ("Show older (" .. hidden .. ")"))
        F.SetEnabled(w.older, hidden > 0, "There are no older versions to show.")
        w.body:SetHeight(math.max(290, w.text:GetStringHeight() + 12))
        w.email:SetText(F.CONTACT_EMAIL or "")
        w.auto:SetText(F.NewsAutoPopupEnabled() and "Auto-popup: On (click to turn off)" or "Auto-popup: Off (click to turn on)")
    end
    w:SetScript("OnHide", function()
        w.stopCodexDrag(); w.email:ClearFocus(); F.ManagedHidden("whatsNew")
    end)
end

function F.OpenWhatsNew()
    if not F.db or F.Safe(InCombatLockdown) then return end
    if not window then create() end
    window.showOlder = false
    window.refresh()
    window.scroll:SetVerticalScroll(0)
    F.ShowManaged("whatsNew")
    markSeen()
end
