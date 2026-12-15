local _, F = ...

-- Wishlist: items a player pins to watch for, either for the gear itself or for its look.
-- Stored in F.db.wishlist[itemID] = {kind="gear"|"look", added, seen, seenFrom, looted}.
-- There is no best-in-slot list: the player decides what to pin.
F.WISH_KINDS = {gear = "Gear", look = "Look"}

function F.WishEntry(itemID)
    itemID = F.ValidID(itemID)
    return itemID and F.db and F.db.wishlist and F.db.wishlist[itemID] or nil
end

function F.WishCount()
    local n = 0
    for _ in pairs(F.db and F.db.wishlist or {}) do n = n + 1 end
    return n
end

-- kind is "gear", "look" or nil to unpin. Returns true when the wishlist changed.
function F.SetWish(itemID, kind)
    itemID = F.ValidID(itemID)
    if not itemID or F.readOnly or not F.db then return false end
    local list = F.db.wishlist
    if not list then list = {}; F.db.wishlist = list end
    if kind == nil then
        if list[itemID] == nil then return false end
        list[itemID] = nil; return true
    end
    if kind ~= "gear" and kind ~= "look" then return false end
    local entry = list[itemID]
    if entry then entry.kind = kind; return true end
    if F.WishCount() >= F.WISHLIST_LIMIT then
        F.Message("Your wishlist is full (" .. F.WISHLIST_LIMIT .. " items). Unpin one first.")
        return false
    end
    list[itemID] = {kind = kind, added = time()}
    return true
end

-- Pin cycle used by every Wish button: not pinned -> gear -> look -> not pinned.
function F.CycleWish(itemID)
    local entry = F.WishEntry(itemID)
    local nextKind
    if not entry then nextKind = "gear" elseif entry.kind == "gear" then nextKind = "look" end
    local changed = F.SetWish(itemID, nextKind)
    if changed and F.Refresh then F.Refresh() end
    if changed and F.RefreshLootdex then F.RefreshLootdex() end
    return nextKind
end

function F.WishButtonText(itemID)
    local entry = F.WishEntry(itemID)
    if not entry then return "Wish" end
    return "Wish: " .. (entry.kind == "look" and "Look" or "Gear")
end

local function itemLabel(itemID, link)
    if F.IsText(link) and link:find("|H", 1, true) then return link end
    return F.ItemInfo(itemID).name
end

-- Called when an item appears in a creature's loot window.
function F.WishlistSeen(itemID, link, creatureName)
    local entry = F.WishEntry(itemID)
    if not entry or F.readOnly then return false end
    entry.seen = time()
    entry.seenFrom = F.IsText(creatureName) and string.sub(creatureName, 1, 80) or entry.seenFrom
    F.Message("Wishlist: " .. itemLabel(itemID, link) .. " is in the loot" .. (entry.seenFrom and (" from " .. entry.seenFrom) or "") .. ".")
    return true
end

-- Called when the player personally loots an item.
function F.WishlistLooted(itemID, link)
    local entry = F.WishEntry(itemID)
    if not entry or F.readOnly then return false end
    entry.looted = time()
    F.Message("Wishlist: you looted " .. itemLabel(itemID, link) .. "! It stays pinned until you unpin it.")
    return true
end

-- Pinned items with their drop sources (observed and reference), most recently pinned last.
function F.WishlistItems()
    local list = {}
    for itemID, entry in pairs(F.db and F.db.wishlist or {}) do
        list[#list + 1] = {itemID = itemID, wish = entry, info = F.ItemInfo(itemID), sources = F.ItemSources(itemID)}
    end
    table.sort(list, function(a, b)
        if a.info.name ~= b.info.name then return a.info.name < b.info.name end
        return a.itemID < b.itemID
    end)
    return list
end
