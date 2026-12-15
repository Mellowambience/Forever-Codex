"""Lootdex, Wishlist, transmog guard, fight notes, What's New fold and back-button wording."""
import re
from pathlib import Path
from runpy import run_path

lua = run_path('work/test_release.py')['lua']
root = Path('outputs/ForeverBestiary')

lua.execute('''
local printed = {}
F.Message = function(m) printed[#printed+1] = m end
local function reset(data) ForeverBestiaryDB = data; F.LoadStorage(); F.readOnly = nil end

-- ---------------------------------------------------------------- storage: defaults and migration
reset({version = 3, creatures = {[7] = {name = "Old Boar", kills = 2}}})
assert(type(F.db.wishlist) == "table" and next(F.db.wishlist) == nil, "an older save starts with an empty wishlist")
assert(F.db.creatures[7].fightNotes == "", "an older creature record starts with empty fight notes")
assert(F.db.creatures[7].name == "Old Boar" and F.db.creatures[7].kills == 2, "existing data untouched")
reset({version = 3, creatures = {}, wishlist = {
    ["1001"] = {kind = "look", added = 50, seen = 60, seenFrom = "Wolf", looted = 70},
    [1002] = {kind = "weird"}, ["bad"] = {kind = "gear"}, [1003] = "nope", [0] = {kind = "gear"}}})
local wl = F.db.wishlist
assert(wl[1001].kind == "look" and wl[1001].added == 50 and wl[1001].seen == 60 and wl[1001].seenFrom == "Wolf" and wl[1001].looted == 70)
assert(wl[1002].kind == "gear", "an unknown kind falls back to gear")
assert(wl[1003] == nil and wl[0] == nil and wl.bad == nil, "malformed entries are dropped")
local many = {}
for i = 1, F.WISHLIST_LIMIT + 50 do many[i] = {kind = "gear"} end
reset({version = 3, creatures = {}, wishlist = many})
assert(F.WishCount() == F.WISHLIST_LIMIT, "a loaded wishlist is capped")
reset({version = 3, creatures = {[9] = {name = "Noted", fightNotes = string.rep("x", 900)}}})
assert(#F.db.creatures[9].fightNotes == 300, "fight notes are capped at 300 characters")

-- ---------------------------------------------------------------- wishlist logic
reset({version = 3, creatures = {}})
assert(F.WishButtonText(500) == "Wish")
assert(F.CycleWish(500) == "gear" and F.WishButtonText(500) == "Wish: Gear")
assert(F.CycleWish(500) == "look" and F.WishButtonText(500) == "Wish: Look")
assert(F.CycleWish(500) == nil and F.WishEntry(500) == nil and F.WishButtonText(500) == "Wish")
assert(F.SetWish("junk", "gear") == false and F.SetWish(500, "bogus") == false)
F.readOnly = true; assert(F.SetWish(500, "gear") == false and F.WishEntry(500) == nil, "read-only saves nothing"); F.readOnly = nil
for i = 1, F.WISHLIST_LIMIT do F.SetWish(10000 + i, "gear") end
assert(F.SetWish(99999, "gear") == false and F.WishCount() == F.WISHLIST_LIMIT, "the wishlist stops at its limit")
assert(F.SetWish(10001, "look") == true, "an existing pin can still change")
reset({version = 3, creatures = {}})

-- ---------------------------------------------------------------- items, owned and look stubs
local items = {
    [1001] = {"Helm of Test", "|Hitem:1001:0|h[Helm of Test]|h", 4, 20, 10, "Armor", "Plate", 1, "INVTYPE_HEAD", "icon1", 100, 4, 4, 1},
    [1002] = {"Plain Cloak", "|Hitem:1002:0|h[Plain Cloak]|h", 2, 5, 1, "Armor", "Cloth", 1, "INVTYPE_CLOAK", "icon2", 10, 4, 1, 1},
    [1003] = {"Iron Sword", "|Hitem:1003:0|h[Iron Sword]|h", 3, 12, 8, "Weapon", "Sword", 1, "INVTYPE_WEAPON", "icon3", 30, 2, 7, 1},
    [1004] = {"Ring of Meh", "|Hitem:1004:0|h[Ring of Meh]|h", 1, 3, 1, "Armor", "Misc", 1, "INVTYPE_FINGER", "icon4", 5, 4, 0, 1},
    [1005] = {"Wolf Pelt", "|Hitem:1005:0|h[Wolf Pelt]|h", 1, 1, 1, "Trade Goods", "Leather", 20, "", "icon5", 2, 7, 6, 0},
    [1006] = {"Odd Thing", "|Hitem:1006:0|h[Odd Thing]|h", 1, 1, 1, "Armor", "Misc", 1, "INVTYPE_ODD", "icon6", 1, 4, 0, 1},
}
C_Item = {
    GetItemInfo = function(id) local d = items[id]; if d then return unpack(d) end end,
    GetItemCount = function(id, includeBank) if id == 1002 then return 2 end; if id == 1003 and includeBank then return 1 end; return 0 end,
}
local equippedID = 1001
function GetInventoryItemID(unit, slot) if slot == 1 then return equippedID end end
transmog = {[1001] = true, [1002] = false, [1006] = "yes"}
C_TransmogCollection = {PlayerHasTransmog = function(id) if id == 1003 then error("no data") end; return transmog[id] end}

-- creatures with loot
local function creature(id, name, zone, drops)
    local r = F.NormalizeRecord(id, {name = name, kills = 3, zone = zone})
    for itemID, count in pairs(drops) do r.loot[tostring(itemID)] = {itemID = itemID, link = "item:" .. itemID, count = count, acquired = 0} end
    F.db.creatures[id] = r; return r
end
creature(201, "Wolf", "Elwynn", {[1001] = 3, [1005] = 5, [1002] = 1})
creature(202, "Boar", "Westfall", {[1001] = 1, [1003] = 2})
creature(203, "Bandit", "Westfall", {[1001] = 1, [1004] = 1, [1006] = 1})
creature(204, "Kobold", "Elwynn", {[1001] = 1, [1007] = 4})
F.db.acquired[1005] = 3

-- ---------------------------------------------------------------- owned detection
local state = F.OwnedState(1001); assert(state == "equipped", "equipped: " .. tostring(state))
assert(F.OwnedState(1002) == "bags")
assert(F.OwnedState(1003) == "bank", "bank counted when the game reports it")
assert(F.OwnedState(1004) == "missing")
equippedID = nil; assert(F.OwnedState(1001) == "missing" and F.IsEquipped(1001) == false); equippedID = 1001
local oldCount = C_Item.GetItemCount; C_Item.GetItemCount = nil
local oldGlobalCount = GetItemCount; GetItemCount = nil
assert(F.OwnedState(1004) == nil, "no count API: unknown, never a guess")
assert(F.OwnedText(nil, 1004):find("unknown", 1, true))
C_Item.GetItemCount = oldCount; GetItemCount = oldGlobalCount
assert(F.OwnedText("missing", 1005):find("looted", 1, true), "missing but looted before")
assert(not F.OwnedText("missing", 1004):find("looted", 1, true))
assert(F.OWNED_SCOPE:find("other characters", 1, true) and F.OWNED_SCOPE:find("bank", 1, true), "the limits are written down")

-- ---------------------------------------------------------------- transmog guard
assert(F.TransmogAvailable() == true)
assert(F.LookCollected(1001) == true and F.LookCollected(1002) == false)
assert(F.LookCollected(1003) == nil, "an erroring call gives no mark")
assert(F.LookCollected(1006) == nil, "a non-boolean answer gives no mark")
assert(F.LookCollected("junk") == nil)
local savedTransmog = C_TransmogCollection
C_TransmogCollection = nil
assert(F.TransmogAvailable() == false and F.LookCollected(1001) == nil, "no API: no look marks, no error")
C_TransmogCollection = {}
assert(F.TransmogAvailable() == false and F.LookCollected(1001) == nil, "an empty table is not an API")
C_TransmogCollection = {PlayerHasTransmogByItemInfo = function() return true end}
assert(F.TransmogAvailable() == true and F.LookCollected(1004) == true, "the by-item-info call is used when present")
C_TransmogCollection = savedTransmog

-- ---------------------------------------------------------------- lootdex data
local dex = F.LootdexBuild()
assert(#dex == 7, "one entry per seen item: " .. #dex)
local byID = {}; for _, e in ipairs(dex) do byID[e.itemID] = e end
assert(#byID[1001].sources == 4 and byID[1001].sources[1].record.name == "Wolf", "sources sorted by times seen")
assert(byID[1001].seen == 6)
assert(F.LOOTDEX_SLOTS[byID[1001].slot].name == "Head" and F.LOOTDEX_SLOTS[byID[1002].slot].name == "Back")
assert(F.LOOTDEX_SLOTS[byID[1003].slot].name == "Weapons" and F.LOOTDEX_SLOTS[byID[1004].slot].name == "Rings")
assert(F.LOOTDEX_SLOTS[byID[1005].slot].name == "Other items" and F.LOOTDEX_SLOTS[byID[1006].slot].name == "Other gear")
assert(F.LOOTDEX_SLOTS[byID[1007].slot].name == "Other items" and byID[1007].info.name == "Item 1007", "an uncached item still lists")
local function ids(list) local out = {}; for _, e in ipairs(list) do out[#out+1] = e.itemID end; return table.concat(out, ",") end
local all = F.LootdexFilter(dex, {rarity = "All rarities", slot = "All slots", owned = "All items"})
assert(ids(all) == "1001,1002,1004,1003,1006,1005,1007", "slot order, then rarity, then name: " .. ids(all))
local lastSlot = 0; for _, e in ipairs(all) do assert(e.slot >= lastSlot, "grouped by slot order"); lastSlot = e.slot end
assert(all[1].itemID == 1001, "head comes first")
assert(ids(F.LootdexFilter(dex, {rarity = "Uncommon+"})) == "1001,1002,1003", "uncommon filter: " .. ids(F.LootdexFilter(dex, {rarity = "Uncommon+"})))
for _, e in ipairs(F.LootdexFilter(dex, {rarity = "Uncommon+"})) do assert(e.info.quality and e.info.quality >= 2) end
local rare = F.LootdexFilter(dex, {rarity = "Rare+"}); assert(#rare == 2 and rare[1].itemID == 1001 and rare[2].itemID == 1003)
local epic = F.LootdexFilter(dex, {rarity = "Epic+"}); assert(#epic == 1 and epic[1].itemID == 1001)
local slotOnly = F.LootdexFilter(dex, {slot = "Back"}); assert(#slotOnly == 1 and slotOnly[1].itemID == 1002)
assert(#F.LootdexFilter(dex, {query = "kobold"}) == 2, "search matches creature names")
assert(#F.LootdexFilter(dex, {query = "iron"}) == 1 and #F.LootdexFilter(dex, {query = "1004"}) == 1, "search matches item name and id")
local missing = F.LootdexFilter(dex, {owned = "Missing only"})
for _, e in ipairs(missing) do assert(F.OwnedState(e.itemID) == "missing") end
assert(#missing == 4, "missing only: " .. #missing)
local owned = F.LootdexFilter(dex, {owned = "Owned only"}); assert(#owned == 3, "owned only: " .. #owned)
assert(F.LootdexWhere(byID[1001]) == "Elwynn, Westfall", F.LootdexWhere(byID[1001]))

-- ---------------------------------------------------------------- lootdex window
F.OpenLootdex()
local w = ForeverCodexLootdex
assert(w and w:IsShown() and F.activeWindow == "lootdex", "Lootdex opens")
assert(w.codexNavButton, "the shared title-bar Today button is present")
assert(w.range.text:find("of 7", 1, true), w.range.text)
local row1, row2 = w.rows[1], w.rows[2]
assert(row1:IsShown() and row1.header.text:find("Head", 1, true), "first row starts the Head group: " .. tostring(row1.header.text))
assert(row1.title.text:find("Helm of Test", 1, true) and row1.title.text:find("a335ee", 1, true), "epic colour")
assert(row1.owned.text:find("equipped", 1, true), row1.owned.text)
assert(row1.look.text:find("Look collected", 1, true), "look mark on a collected look: " .. tostring(row1.look.text))
assert(row1.more.text == "+1 more", row1.more.text)
assert(row1.sourceButtons[1].text.text == "Wolf" and row1.sourceButtons[1]:IsShown())
assert(row2.header.text:find("Back", 1, true) and row2.look.text:find("not collected", 1, true))
assert(row2.owned.text:find("bags", 1, true))
-- a ring has no appearance, so no look mark even when the API answers
local ringRow; for _, r in ipairs(w.rows) do if r.entry and r.entry.itemID == 1004 then ringRow = r end end
assert(ringRow == nil or ringRow.look.text == "", "no look mark on rings")
-- no appearance API in the client: the Lootdex still works and shows no look marks
C_TransmogCollection = nil
F.OpenLootdex()
for _, r in ipairs(w.rows) do assert(r.look.text == "", "no look marks without the API") end
assert(w.rows[1].owned.text:find("equipped", 1, true), "owned marks do not depend on the appearance API")
C_TransmogCollection = savedTransmog
F.OpenLootdex()
-- click a source: opens that creature on its Loot tab
row1.sourceButtons[1].scripts.OnClick(row1.sourceButtons[1])
assert(F.selected == 201 and F.window:IsShown() and F.db.settings.selected == 201, "source click opens the creature")
F.OpenLootdex()

-- pin from a Lootdex row
row1.wish.scripts.OnClick(row1.wish)
assert(F.WishEntry(1001).kind == "gear" and row1.wish.text == "Wish: Gear", "row Wish pins as gear: " .. tostring(row1.wish.text))
row1.wish.scripts.OnClick(row1.wish)
assert(F.WishEntry(1001).kind == "look")
-- filters through the real controls
w.search:SetText("kobold"); assert(#w.display == 2, "search box filters the list")
w.search:SetText("")
assert(#w.display == 7)

-- ---------------------------------------------------------------- wishlist view
F.SetWish(1003, "gear"); F.SetWish(1004, "look"); F.SetWish(777, "gear")
SlashCmdList.FOREVERBESTIARY("wishlist")
assert(w.mode == "wish" and w:IsShown(), "/fbc wishlist opens the wishlist view")
assert(w.heading.text:find("4 pinned", 1, true), w.heading.text)
local wishIDs = {}; for _, e in ipairs(w.display) do wishIDs[e.itemID] = e end
assert(wishIDs[1001] and wishIDs[1003] and wishIDs[1004] and wishIDs[777], "every pinned item is listed, even one never seen")
assert(#wishIDs[1003].sources == 1 and wishIDs[1003].sources[1].record.name == "Boar", "the wishlist lists the creatures that drop it")
local wishRow; for _, r in ipairs(w.rows) do if r:IsShown() and r.entry and r.entry.itemID == 1003 then wishRow = r end end
assert(wishRow and wishRow.where.text == "Where: Westfall", wishRow.where.text)
assert(wishRow.wishStatus.text:find("Not seen yet", 1, true))
assert(wishRow.sourceButtons[1].text.text == "Boar")
-- reference-only sources count too
local realReference = F.Reference
F.Reference = function(id) if id == 201 then return {source = "t", checked = "x", loot = {{itemID = 777, name = "Mystery"}}} end end
local refEntries = F.LootdexWishEntries(); local mystery
for _, e in ipairs(refEntries) do if e.itemID == 777 then mystery = e end end
assert(mystery and #mystery.sources == 1 and mystery.sources[1].record.name == "Wolf" and mystery.sources[1].reference, "reference reports feed the wishlist")
F.Reference = realReference
-- unpin from the wishlist view removes the row
local before = #w.display
local r1; for _, r in ipairs(w.rows) do if r:IsShown() and r.entry and r.entry.itemID == 1004 then r1 = r end end
r1.wish.scripts.OnClick(r1.wish)   -- look -> unpinned
assert(F.WishEntry(1004) == nil and #w.display == before - 1, "unpinning drops the row")
w.tabDex.scripts.OnClick(w.tabDex); assert(w.mode == "dex")
SlashCmdList.FOREVERBESTIARY("lootdex"); assert(w.mode == "dex" and w:IsShown(), "/fbc lootdex opens the Lootdex")

-- ---------------------------------------------------------------- pinned item drops and loot
F.db.wishlist = {}; F.SetWish(2318, "gear"); F.SetWish(1111, "look")
printed = {}
creature(123, "Test Wolf", "Elwynn", {})
F.seenLoot = {}; F.db.sourceLedger = {}; F.ledgerSize = 0
lootSlots = 1; F.Loot()
local e = F.WishEntry(2318)
assert(e.seen == 12345 and e.seenFrom == "Test Wolf", "a pinned item in the loot window is marked")
local line = printed[#printed]
assert(line and line:find("Wishlist", 1, true) and line:find("Light Leather", 1, true) and line:find("Test Wolf", 1, true), "chat line: " .. tostring(line))
local count = #printed
F.Loot(); assert(#printed == count, "the same loot window does not announce twice")
assert(F.WishEntry(1111).seen == nil, "other pins are untouched")
LOOT_ITEM_SELF = "You receive loot: %s."
F.PersonalLoot("You receive loot: |Hitem:2318:0|h[Light Leather]|h.", 9001)
assert(e.looted == 12345, "looting a pinned item marks it")
assert(printed[#printed]:find("you looted", 1, true) and F.WishEntry(2318) ~= nil, "it stays pinned")
assert(F.WishStatusText(e):find("Looted", 1, true) and F.WishStatusText(F.WishEntry(1111)):find("Not seen yet", 1, true))
F.PersonalLoot("You receive loot: |Hitem:5555:0|h[Other]|h.", 9002)
assert(F.WishEntry(5555) == nil and printed[#printed]:find("you looted", 1, true), "an unpinned item is ignored")
printed = {}; F.PersonalLoot("You receive loot: |Hitem:5555:0|h[Other]|h.", 9003); assert(#printed == 0, "unpinned loot prints nothing")

-- ---------------------------------------------------------------- Loot tab: Wish button
F.db.wishlist = {}
F.selected = 201; F.CreateUI()
for _, name in ipairs({"Loot"}) do for _, b in ipairs(frames) do if b.text == name and b.scripts.OnClick then b.scripts.OnClick(b); break end end end
local wishButtons = {}
for _, f in ipairs(frames) do if f.scripts.OnClick and (f.text == "Wish" or (type(f.text) == "string" and f.text:find("^Wish: "))) then wishButtons[#wishButtons+1] = f end end
assert(#wishButtons >= 1, "the creature Loot tab has Wish buttons")
local lootdexButton; for _, f in ipairs(frames) do if f.text == "Lootdex" and f.scripts.OnClick and f.kind == "Button" and f.height == 24 and f.shown ~= nil and f ~= w.tabDex then lootdexButton = f end end
assert(lootdexButton, "the Loot tab links to the Lootdex")

-- ---------------------------------------------------------------- fight notes
F.db.creatures[201].fightNotes = "Kite it"; F.db.creatures[202].fightNotes = ""
F.selected = 201; F.Render()
for _, b in ipairs(frames) do if b.text == "Notes" and b.scripts.OnClick then b.scripts.OnClick(b); break end end
local fight; for _, f in ipairs(frames) do if f.kind == "EditBox" and f.text == "Kite it" then fight = f end end
assert(fight, "the Notes tab shows the saved fight note")
fight:SetText("Interrupt the howl")
assert(F.db.creatures[201].fightNotes == "Interrupt the howl", "fight notes save as you type")
assert(F.db.creatures[201].notes ~= "Interrupt the howl", "field notes are separate")
F.selected = 202; F.Render()
assert(fight.text == "" and F.db.creatures[202].fightNotes == "", "switching creature loads that creature's note")
assert(F.db.creatures[201].fightNotes == "Interrupt the howl", "the first creature's note is kept")
fight:SetText("Bring a cure"); assert(F.db.creatures[202].fightNotes == "Bring a cure")
F.readOnly = true; fight:SetText("Should not save"); assert(F.db.creatures[202].fightNotes == "Bring a cure", "read-only saves nothing"); F.readOnly = nil
ForeverBestiaryDB = F.db; F.LoadStorage()
assert(F.db.creatures[201].fightNotes == "Interrupt the howl" and F.db.creatures[202].fightNotes == "Bring a cure", "fight notes survive a reload")
''')
print('PASS: wishlist storage and migration, owned detection, transmog guard, Lootdex grouping and filters, window, wishlist view, pinned drops, fight notes')

lua.execute('''
-- ---------------------------------------------------------------- What's New fold
local total = #F.Changelog
local shown, hidden = F.NewsEntries(false)
assert(#shown == F.NEWS_EXPANDED and hidden == total - F.NEWS_EXPANDED and F.NEWS_EXPANDED >= 3 and F.NEWS_EXPANDED <= 5)
assert(shown[1] == F.Changelog[1] and shown[#shown] == F.Changelog[F.NEWS_EXPANDED], "newest versions first")
local everything, none = F.NewsEntries(true); assert(#everything == total and none == 0)
local savedLog = F.Changelog
F.Changelog = {savedLog[1], savedLog[2]}
local fewShown, fewHidden = F.NewsEntries(false); assert(#fewShown == 2 and fewHidden == 0, "a short history has nothing to fold")
F.Changelog = savedLog
F.OpenWhatsNew()
local wn = ForeverCodexWhatsNew
local oldest = savedLog[total].version
assert(wn.text.text:find(savedLog[1].version, 1, true) and wn.text.text:find("older versions hidden", 1, true), "folded by default")
assert(not wn.text.text:find("|cffffd27a" .. oldest .. "|r", 1, true), "the oldest version is folded away")
assert(wn.older.text:find("Show older (" .. (total - F.NEWS_EXPANDED) .. ")", 1, true), wn.older.text)
wn.older.scripts.OnClick(wn.older)
assert(wn.text.text:find("|cffffd27a" .. oldest .. "|r", 1, true) and not wn.text.text:find("older versions hidden", 1, true), "Show older reveals the history")
assert(wn.older.text:find("Hide older", 1, true))
wn.older.scripts.OnClick(wn.older); assert(not wn.text.text:find("|cffffd27a" .. oldest .. "|r", 1, true), "Hide older folds it again")
wn.older.scripts.OnClick(wn.older); F.CloseManaged("whatsNew"); F.OpenWhatsNew()
assert(not wn.text.text:find("|cffffd27a" .. oldest .. "|r", 1, true), "reopening starts folded")
F.CloseManaged("whatsNew")

-- ---------------------------------------------------------------- back-button wording
assert(F.BACK_TO_BESTIARY == "Back to Bestiary" and F.BACK_TO_TODAY == "Back to Today")
local function findText(text) for _, f in ipairs(frames) do if f.text == text and f.scripts.OnClick then return f end end end
F.OpenAtlas(); assert(findText("Back to Bestiary"), "Atlas back button")
F.OpenCompanions(); assert(findText("Back to Today"), "Companions returns to Today with the shared wording")
F.OpenSeller(); assert(findText("Back to Bestiary"), "Auction seller back button")
''')
print("PASS: What's New folds older versions behind Show older; back buttons share one wording")

# Source scan: one wording across every panel.
back_labels = {}
for path in sorted(root.glob('*.lua')):
    if path.name == 'Changelog.lua': continue
    text = path.read_text(encoding='utf-8')
    assert '"Back to codex"' not in text, f'{path.name} still says "Back to codex"'
    assert "Back to Today's Page" not in text.replace("-- ", ""), f"{path.name}: use F.BACK_TO_TODAY"
    for literal in re.findall(r'"(Back to[^"]*)"', text):
        back_labels.setdefault(path.name, set()).add(literal)
allowed = {'Back to story', 'Back to Bestiary', 'Back to Today'}
for name, labels in back_labels.items():
    for label in labels:
        assert label in allowed or label.startswith('Back to Bestiary '), f'{name}: unexpected back wording {label!r}'
widgets = (root / 'Widgets.lua').read_text(encoding='utf-8')
assert 'F.BACK_TO_BESTIARY="Back to Bestiary"' in widgets and 'F.BACK_TO_TODAY="Back to Today"' in widgets
for name in ('Atlas.lua', 'TalesUI.lua', 'AuctionSell.lua', 'UI.lua', 'Lootdex.lua'):
    assert 'F.BACK_TO_BESTIARY' in (root / name).read_text(encoding='utf-8'), f'{name} should use F.BACK_TO_BESTIARY'
print('PASS: no panel uses an off-pattern back label; Atlas, Tales, Auction seller, Lootdex and the viewer share one constant')

for toc in ('ForeverBestiary.toc', 'ForeverBestiary_Camelot.toc'):
    text = (root / toc).read_text(encoding='utf-8')
    assert text.index('Wishlist.lua') < text.index('Lootdex.lua') < text.index('Changelog.lua') < text.index('Events.lua'), toc
print('PASS: both TOC files load Wishlist.lua and Lootdex.lua')
