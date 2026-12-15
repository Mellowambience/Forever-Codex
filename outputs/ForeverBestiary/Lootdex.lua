local _, F = ...

-- Lootdex: every item you have seen drop, grouped by equip slot, with where it drops, whether you
-- own it, and (when the client has an appearance API) whether its look is collected.
-- The Wishlist view lists the items you pinned, including drops seen only in reference reports.

-- Equip slots in display order. `look` marks slots that have an appearance (rings, trinkets and
-- bags do not). `locs` are the INVTYPE values GetItemInfo reports.
local SLOTS = {
    {name = "Head", look = true, locs = {"INVTYPE_HEAD"}},
    {name = "Neck", locs = {"INVTYPE_NECK"}},
    {name = "Shoulders", look = true, locs = {"INVTYPE_SHOULDER"}},
    {name = "Back", look = true, locs = {"INVTYPE_CLOAK"}},
    {name = "Chest", look = true, locs = {"INVTYPE_CHEST", "INVTYPE_ROBE"}},
    {name = "Shirt and tabard", look = true, locs = {"INVTYPE_BODY", "INVTYPE_TABARD"}},
    {name = "Wrists", look = true, locs = {"INVTYPE_WRIST"}},
    {name = "Hands", look = true, locs = {"INVTYPE_HAND"}},
    {name = "Waist", look = true, locs = {"INVTYPE_WAIST"}},
    {name = "Legs", look = true, locs = {"INVTYPE_LEGS"}},
    {name = "Feet", look = true, locs = {"INVTYPE_FEET"}},
    {name = "Rings", locs = {"INVTYPE_FINGER"}},
    {name = "Trinkets", locs = {"INVTYPE_TRINKET"}},
    {name = "Weapons", look = true, locs = {"INVTYPE_WEAPON", "INVTYPE_2HWEAPON", "INVTYPE_WEAPONMAINHAND", "INVTYPE_WEAPONOFFHAND", "INVTYPE_RANGED", "INVTYPE_RANGEDRIGHT", "INVTYPE_THROWN", "INVTYPE_RELIC"}},
    {name = "Off-hand and shields", look = true, locs = {"INVTYPE_SHIELD", "INVTYPE_HOLDABLE"}},
    {name = "Bags", locs = {"INVTYPE_BAG", "INVTYPE_QUIVER"}},
    {name = "Other gear", locs = {}},
    {name = "Other items", locs = {}},
}
local OTHER_GEAR, OTHER_ITEMS = #SLOTS - 1, #SLOTS
local SLOT_OF = {}
for index, slot in ipairs(SLOTS) do for _, loc in ipairs(slot.locs) do SLOT_OF[loc] = index end end
F.LOOTDEX_SLOTS = SLOTS

local QUALITY_COLOR = {[0] = "9d9d9d", [1] = "ffffff", [2] = "1eff00", [3] = "0070dd", [4] = "a335ee", [5] = "ff8000", [6] = "e6cc80", [7] = "00ccff"}
local RARITIES = {"All rarities", "Uncommon+", "Rare+", "Epic+"}
local RARITY_MIN = {["Uncommon+"] = 2, ["Rare+"] = 3, ["Epic+"] = 4}
local OWNED_FILTERS = {"All items", "Missing only", "Owned only"}

-- The equip slot index (into SLOTS) for an item's info table.
function F.LootdexSlot(info)
    local loc = info and info.equip
    if not F.IsText(loc) or loc == "" then return OTHER_ITEMS end
    return SLOT_OF[loc] or OTHER_GEAR
end

-- Every item seen in creature loot, one entry per item, with the creatures it came from.
function F.LootdexBuild()
    local index, list = {}, {}
    for _, record in pairs(F.db and F.db.creatures or {}) do
        for _, drop in pairs(record.loot or {}) do
            local itemID = F.ValidID(drop.itemID)
            if itemID then
                local entry = index[itemID]
                if not entry then
                    entry = {itemID = itemID, sources = {}, seen = 0}
                    index[itemID] = entry; list[#list + 1] = entry
                end
                local count = F.IsNumber(drop.count) and drop.count or 0
                entry.seen = entry.seen + count
                entry.sources[#entry.sources + 1] = {record = record, seen = count}
            end
        end
    end
    for _, entry in ipairs(list) do
        entry.info = F.ItemInfo(entry.itemID)
        entry.slot = F.LootdexSlot(entry.info)
        table.sort(entry.sources, function(a, b)
            if a.seen ~= b.seen then return a.seen > b.seen end
            return a.record.name < b.record.name
        end)
    end
    return list
end

-- The same entry shape for pinned items; sources include reference reports (F.ItemSources).
function F.LootdexWishEntries()
    local list = {}
    for _, item in ipairs(F.WishlistItems()) do
        item.slot = F.LootdexSlot(item.info)
        local seen = 0
        for _, source in ipairs(item.sources) do seen = seen + source.seen end
        item.seen = seen
        list[#list + 1] = item
    end
    return list
end

-- Where an item is owned. Bags and equipped gear are checked directly; the bank is included only
-- when the game reports it (GetItemCount with includeBank). Other characters and shared banks are
-- not checked. Returns "equipped", "bags", "bank", "missing", or nil when the client gives no answer.
local function itemCount(itemID, includeBank)
    local fn = C_Item and C_Item.GetItemCount or GetItemCount
    if type(fn) ~= "function" then return nil end
    local n = F.Safe(fn, itemID, includeBank, false, false)
    return F.IsNumber(n) and math.max(0, n) or nil
end
function F.IsEquipped(itemID)
    if type(GetInventoryItemID) ~= "function" then return nil end
    local checked = false
    for slot = 1, 19 do
        local ok, equippedID = pcall(GetInventoryItemID, "player", slot)
        if ok and F.Public(equippedID) then
            checked = true
            if equippedID == itemID then return true end
        end
    end
    if checked then return false end
    return nil
end
function F.OwnedState(itemID)
    itemID = F.ValidID(itemID)
    if not itemID then return nil end
    if F.IsEquipped(itemID) then return "equipped", 1 end
    local bags = itemCount(itemID, false)
    if bags == nil then return nil end
    if bags > 0 then return "bags", bags end
    local withBank = itemCount(itemID, true)
    if withBank and withBank > 0 then return "bank", withBank end
    return "missing", 0
end

local OWNED_TEXT = {equipped = "|cff6fdc8cOwned: equipped|r", bags = "|cff6fdc8cOwned: in bags|r", bank = "|cff6fdc8cOwned: in bank|r", missing = "|cffe0a060Missing|r"}
function F.OwnedText(state, itemID)
    if not state then return "|cff9a9a9aOwned: unknown|r" end
    if state == "missing" and (F.db.acquired[itemID] or 0) > 0 then return "|cffe0a060Missing|r |cff9a9a9a(looted)|r" end
    return OWNED_TEXT[state]
end
F.OWNED_SCOPE = "Owned checks your equipped gear and bags, and your bank when the game reports it. "
    .. "Items on other characters or in a shared bank are not checked, so a Missing mark can be wrong."

-- Appearance (transmog) lookup. C_TransmogCollection is documented in Blizzard's Interface 16001
-- sources, but every call here is guarded: no API, or no answer, means no mark.
function F.TransmogAvailable()
    local api = C_TransmogCollection
    return type(api) == "table" and (type(api.PlayerHasTransmogByItemInfo) == "function" or type(api.PlayerHasTransmog) == "function")
end
-- true or false when the game answers, nil when the API is missing or does not answer.
function F.LookCollected(itemID)
    itemID = F.ValidID(itemID)
    if not itemID or not F.TransmogAvailable() then return nil end
    local api = C_TransmogCollection
    local fn = type(api.PlayerHasTransmogByItemInfo) == "function" and api.PlayerHasTransmogByItemInfo or api.PlayerHasTransmog
    local ok, has = pcall(fn, itemID)
    if ok and F.Public(has) and type(has) == "boolean" then return has end
    return nil
end
F.LOOK_SCOPE = "Look marks use the game's appearance collection for this exact item. "
    .. "A different item that looks the same is not counted."

-- Filter and order entries. options: query, rarity, slot (name), owned.
function F.LootdexFilter(entries, options)
    options = options or {}
    local query = string.lower(options.query or "")
    local minimum = RARITY_MIN[options.rarity or ""]
    local wantSlot = options.slot
    if wantSlot == "All slots" then wantSlot = nil end
    local ownedFilter = options.owned
    local out = {}
    for _, entry in ipairs(entries) do
        local info = entry.info
        local ok = true
        if minimum and not (info.quality and info.quality >= minimum) then ok = false end
        if ok and wantSlot and SLOTS[entry.slot].name ~= wantSlot then ok = false end
        if ok and query ~= "" then
            local hay = string.lower(info.name .. " " .. entry.itemID)
            for _, source in ipairs(entry.sources) do hay = hay .. " " .. string.lower(source.record.name) end
            if not string.find(hay, query, 1, true) then ok = false end
        end
        if ok and (ownedFilter == "Missing only" or ownedFilter == "Owned only") then
            local state = F.OwnedState(entry.itemID)
            if ownedFilter == "Missing only" and state ~= "missing" then ok = false end
            if ownedFilter == "Owned only" and (state == nil or state == "missing") then ok = false end
        end
        if ok then out[#out + 1] = entry end
    end
    table.sort(out, function(a, b)
        if a.slot ~= b.slot then return a.slot < b.slot end
        local qa, qb = a.info.quality or -1, b.info.quality or -1
        if qa ~= qb then return qa > qb end
        if a.info.name ~= b.info.name then return a.info.name < b.info.name end
        return a.itemID < b.itemID
    end)
    return out
end

-- Open a creature's Bestiary entry on its Loot tab.
function F.OpenCreatureLoot(creatureID)
    if not F.db or not F.db.creatures[creatureID] then return end
    F.CreateUI()
    F.selected = creatureID
    if not F.readOnly then F.db.settings.selected = creatureID end
    if F.SelectBestiaryTab then F.SelectBestiaryTab("Loot") end
    if F.ShowManaged("journal") then F.Render() end
end

local function zoneOf(record)
    if F.IsText(record.zone) and record.zone ~= "" then return record.zone end
    return F.Keys(record.zones or {})[1]
end
function F.LootdexWhere(entry)
    local zones, seen = {}, {}
    for _, source in ipairs(entry.sources) do
        local zone = zoneOf(source.record)
        if zone and not seen[zone] and #zones < 3 then seen[zone] = true; zones[#zones + 1] = zone end
    end
    return #zones > 0 and table.concat(zones, ", ") or "unknown"
end

local function dateText(stamp)
    if not F.IsNumber(stamp) then return "" end
    local ok, text = pcall(date, "%b %d", stamp)
    return ok and F.IsText(text) and text or ""
end
-- One-line wishlist status for a pinned item.
function F.WishStatusText(wish)
    if not wish then return "" end
    if wish.looted then return "|cff6fdc8cLooted " .. dateText(wish.looted) .. "|r" end
    if wish.seen then return "|cfff0c060Dropped " .. dateText(wish.seen) .. "|r" end
    return "|cff9a9a9aNot seen yet|r"
end

----------------------------------------------------------------------------------------------------
-- Panel
local WIDTH, HEIGHT, ROWS, ROW_PITCH = 640, 545, 6, 61
local SOURCE_SLOTS = 3
local window

local function sourceName(record) return string.sub(record.name, 1, 13) end
-- Keep every status string on one line so rows never grow into each other.
local function oneLine(fontString) F.Safe(fontString.SetWordWrap, fontString, false); return fontString end

local function fillRow(w, row, entry, previous)
    local info = entry.info
    row.entry = entry
    row.icon:SetTexture(info.icon)
    local group = SLOTS[entry.slot].name
    row.header:SetText((not previous or previous.slot ~= entry.slot) and ("|cffffd27a" .. group .. "|r") or "")
    local color = QUALITY_COLOR[info.quality or 1] or "ffffff"
    row.title:SetText("|cff" .. color .. info.name .. "|r" .. (info.level and ("  ilvl " .. info.level) or ""))
    for i = 1, SOURCE_SLOTS do
        local source = entry.sources[i]; local b = row.sourceButtons[i]
        b.source = source
        if source then b.text:SetText(sourceName(source.record)); b:Show() else b:Hide() end
    end
    local extra = #entry.sources - SOURCE_SLOTS
    row.more:SetText(extra > 0 and ("+" .. extra .. " more") or (#entry.sources == 0 and "no known source" or ""))
    row.where:SetText("Where: " .. F.LootdexWhere(entry))
    local state = F.OwnedState(entry.itemID)
    row.owned:SetText(F.OwnedText(state, entry.itemID))
    local look = ""
    if F.TransmogAvailable() and SLOTS[entry.slot].look then
        local has = F.LookCollected(entry.itemID)
        if has == true then look = "|cff6fdc8cLook collected|r" elseif has == false then look = "|cffe0a060Look not collected|r" end
    end
    row.look:SetText(look)
    row.wishStatus:SetText(F.WishStatusText(entry.wish or F.WishEntry(entry.itemID)))
    row.wish:SetText(F.WishButtonText(entry.itemID))
    row:Show()
end

local function render()
    local w = window
    if not w then return end
    local list, total = w.display or {}, #(w.display or {})
    w.offset = math.max(0, math.min(w.offset or 0, math.max(0, total - ROWS)))
    for i = 1, ROWS do
        local entry = list[w.offset + i]
        if entry then fillRow(w, w.rows[i], entry, list[w.offset + i - 1]) else w.rows[i]:Hide() end
    end
    w.range:SetText(F.RangeText(w.offset, ROWS, total, "items", "item"))
    if total == 0 then
        w.empty:SetText(w.mode == "wish"
            and "No pinned items. Use the Wish button on any item here or on a creature's Loot tab."
            or "No items match. Kill creatures and open their loot to fill the Lootdex.")
    else w.empty:SetText("") end
    F.SetEnabled(w.tabDex, w.mode ~= "dex"); F.SetEnabled(w.tabWish, w.mode ~= "wish")
    w.heading:SetText(w.mode == "wish" and ("Wishlist (" .. F.WishCount() .. " pinned)") or "Lootdex")
end

local function rebuild(reload)
    local w = window
    if not w then return end
    if reload or not w.entries then
        w.entries = w.mode == "wish" and F.LootdexWishEntries() or F.LootdexBuild()
    end
    w.display = F.LootdexFilter(w.entries, {query = w.search:GetText(), rarity = w.rarity.value, slot = w.slotFilter.value, owned = w.ownedFilter.value})
    render()
end

local function setMode(mode)
    local w = window
    w.mode = mode; w.offset = 0; w.entries = nil
    rebuild(true)
end

local function createRow(w, index)
    local row = F.AddRowFeedback(CreateFrame("Button", nil, w))
    row:SetSize(WIDTH - 2 * F.UI.pad, ROW_PITCH - 3)
    row:SetPoint("TOPLEFT", F.UI.pad, -(100 + (index - 1) * ROW_PITCH))
    row.header = F.Label(row, "small", "", 0, 0, 560); w.TintText(row.header, "heading")
    row.icon = row:CreateTexture(nil, "ARTWORK"); row.icon:SetSize(32, 32); row.icon:SetPoint("TOPLEFT", 0, -15)
    row.title = oneLine(F.Label(row, "small", "", 40, -15, 330)); w.TintText(row.title, "body")
    local from = F.Label(row, "small", "From:", 40, -31, 32); w.TintText(from, "muted")
    row.sourceButtons = {}
    for i = 1, SOURCE_SLOTS do
        local b = CreateFrame("Button", nil, row)
        b:SetSize(82, 14); b:SetPoint("TOPLEFT", 72 + (i - 1) * 86, -31)
        b.text = b:CreateFontString(nil, "OVERLAY", F.UI.font.small)
        b.text:SetPoint("LEFT", 0, 0); b.text:SetWidth(82); b.text:SetJustifyH("LEFT"); oneLine(b.text); w.TintText(b.text, "accent")
        b:SetScript("OnClick", function(self) if self.source then F.OpenCreatureLoot(self.source.record.id) end end)
        F.SetTooltip(b, function(self)
            local s = self.source
            if not s then return nil end
            local zone = zoneOf(s.record)
            return s.record.name .. "\n" .. (s.seen > 0 and ("Seen " .. s.seen .. " time" .. (s.seen == 1 and "" or "s") .. " here") or "Reported by reference data")
                .. (zone and ("\n" .. zone) or "") .. "\nClick to open its Bestiary entry."
        end)
        row.sourceButtons[i] = b
    end
    row.more = oneLine(F.Label(row, "small", "", 72 + SOURCE_SLOTS * 86, -31, 46)); w.TintText(row.more, "muted")
    row.where = oneLine(F.Label(row, "small", "", 40, -46, 330)); w.TintText(row.where, "muted")
    local status = CreateFrame("Button", nil, row)
    status:SetSize(124, 44); status:SetPoint("TOPLEFT", 380, -15)
    row.owned = oneLine(F.Label(status, "small", "", 0, 0, 124)); w.TintText(row.owned, "body")
    row.look = oneLine(F.Label(status, "small", "", 0, -16, 124)); w.TintText(row.look, "body")
    row.wishStatus = oneLine(F.Label(status, "small", "", 0, -31, 124)); w.TintText(row.wishStatus, "body")
    F.SetTooltip(status, function()
        local wish = row.entry and (row.entry.wish or F.WishEntry(row.entry.itemID))
        local seenFrom = wish and wish.seenFrom and ("Last seen dropping from " .. wish.seenFrom .. ".\n\n") or ""
        return "Owned and look marks\n" .. seenFrom .. F.OWNED_SCOPE .. (F.TransmogAvailable() and ("\n\n" .. F.LOOK_SCOPE) or "\n\nLook marks are off: this client has no appearance API.")
    end)
    row.wish = F.Button(row, "Wish", 510, -17, 90, function(self) F.CycleWish(row.entry.itemID) end)
    F.SetTooltip(row.wish, "Pin this item to your wishlist as gear, then as a look, then unpin. You are told in chat when it drops or when you loot it.")
    row:SetScript("OnEnter", function(self) if self.entry then F.ShowItemTooltip(self, self.entry.itemID, self.entry.info.link) end end)
    row:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    row:SetScript("OnClick", function(self) if SetItemRef and self.entry then SetItemRef("item:" .. self.entry.itemID, self.entry.info.link, "LeftButton") end end)
    row:Hide()
    return row
end

local function create()
    local P = F.UI.pad
    local w = F.CreateProfessionPanel("lootdex", "ForeverCodexLootdex", "Forever Codex - Lootdex", WIDTH, HEIGHT, true)
    window = w
    w.mode, w.offset = "dex", 0
    w.heading = F.Label(w, "heading", "Lootdex", P, -38, 300)
    w.tabDex = F.Button(w, "Lootdex", WIDTH - P - 350, -36, 90, function() setMode("dex") end)
    w.tabWish = F.Button(w, "Wishlist", WIDTH - P - 254, -36, 90, function() setMode("wish") end)
    w.refreshButton = F.Button(w, "Refresh", WIDTH - P - 90, -36, 90, function() rebuild(true) end)
    F.SetTooltip(w.tabDex, "Every item you have seen drop, grouped by equip slot.")
    F.SetTooltip(w.tabWish, "Items you pinned, with the creatures that drop them and where.")
    F.SetTooltip(w.refreshButton, "Reload item names and owned marks.")
    F.Label(w, "label", "Search", P, -73, 50)
    w.search = CreateFrame("EditBox", nil, w, "InputBoxTemplate")
    w.search:SetPoint("TOPLEFT", P + 50, -68); w.search:SetSize(150, 23); w.search:SetAutoFocus(false); w.search:SetMaxLetters(60)
    w.search:SetScript("OnTextChanged", function() if w.entries then w.offset = 0; rebuild(false) end end)
    w.search:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local function changed() w.offset = 0; rebuild(false) end
    w.rarity = F.Dropdown(w, "All rarities", P + 214, -66, 120, function() return RARITIES end, changed)
    local slotNames = {"All slots"}
    for _, slot in ipairs(SLOTS) do slotNames[#slotNames + 1] = slot.name end
    w.slotFilter = F.Dropdown(w, "All slots", P + 340, -66, 140, function() return slotNames end, changed)
    w.ownedFilter = F.Dropdown(w, "All items", P + 486, -66, 94, function() return OWNED_FILTERS end, changed)
    F.SetTooltip(w.ownedFilter, "Filter by owned mark. " .. F.OWNED_SCOPE)
    w.rows = {}
    for i = 1, ROWS do w.rows[i] = createRow(w, i) end
    w.empty = F.Label(w, "hint", "", P, -140, WIDTH - 2 * P); w.TintText(w.empty, "muted")
    local function onWheel(_, delta) w.offset = (w.offset or 0) - delta; render() end
    w:EnableMouseWheel(true); w:SetScript("OnMouseWheel", onWheel)
    for _, row in ipairs(w.rows) do row:EnableMouseWheel(true); row:SetScript("OnMouseWheel", onWheel) end
    w.range = F.Label(w, "small", "", P, -100 - ROWS * ROW_PITCH, 300); w.TintText(w.range, "muted")
    w.hint = F.Label(w, "hint", "Owned marks: equipped gear, bags, and bank when the game reports it. Hover a mark for details.", P, -118 - ROWS * ROW_PITCH, WIDTH - 2 * P)
    w.back = F.Button(w, F.BACK_TO_BESTIARY, P, -HEIGHT + 36, 150, function()
        F.CreateUI()
        if F.ShowManaged("journal") then F.Render() end
    end)
    F.SetTooltip(w.back, "Return to the Bestiary.")
    F.Button(w, "Close", WIDTH - P - 90, -HEIGHT + 36, 90, function() F.CloseManaged("lootdex") end)
    w:SetScript("OnHide", function() w.stopCodexDrag(); w.search:ClearFocus(); F.HideDropdowns(); F.ManagedHidden("lootdex") end)
end

local function open(mode)
    if not F.db or F.Safe(InCombatLockdown) then return end
    if not window then create() end
    window.mode = mode or window.mode or "dex"; window.offset = 0; window.entries = nil
    rebuild(true)
    F.ShowManaged("lootdex")
end
function F.OpenLootdex() open("dex") end
function F.OpenWishlist() open("wish") end

-- Called after the wishlist changes elsewhere (for example the creature Loot tab).
function F.RefreshLootdex()
    if window and window:IsShown() then rebuild(true) end
end

-- Item names arrive a moment after the first request; rebuild once things settle.
local pending
function F.LootdexItemInfo()
    if not window or not window:IsShown() or pending then return end
    if not (C_Timer and C_Timer.After) then return end
    pending = true
    C_Timer.After(.6, function() pending = nil; F.RefreshLootdex() end)
end
