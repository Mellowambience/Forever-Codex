-- Forever Codex luacheck config (Lua 5.1, WoW Forever client globals)
std = "lua51"
max_line_length = false
-- Addon saved variables and slash registration are written by the addon.
globals = {
  "ForeverBestiaryDB", "ForeverBestiaryBackup", "ForeverBestiaryPrices", "ForeverBestiarySupport",
  "ForeverCodexTales", "ForeverCodexClass",
  "SLASH_FOREVERBESTIARY1", "SLASH_FOREVERBESTIARY2", "SLASH_FOREVERBESTIARY3",
  "SlashCmdList", "StaticPopupDialogs", "UISpecialFrames",
  "BINDING_HEADER_FOREVERCODEX", "BINDING_NAME_FOREVERCODEX_TOGGLE", "ForeverCodex_ToggleBinding",
}
-- Client API and optional companion addons (read only).
read_globals = {
  "CreateFrame", "GetInventoryItemID", "C_TransmogCollection", "GameTooltip", "InCombatLockdown", "time", "date", "UIParent", "GetTime", "C_AuctionHouse", "Minimap",
  "tinsert", "C_TradeSkillUI", "C_Timer", "C_Spell", "C_Map", "WorldMapFrame", "IsMouseButtonDown", "Enum", "C_Item",
  "UnitGUID", "GetRealZoneText", "UnitName", "UnitClass", "StaticPopup_Show", "SetItemRef", "ItemLocation", "C_Container",
  "UnitFactionGroup", "TooltipDataProcessor", "MouseIsOver", "GetRealmName", "GetCursorPosition", "DEFAULT_CHAT_FRAME",
  "issecretvalue", "UnitRace", "UnitDamage", "UiMapPoint", "ToggleWorldMap", "StaticPopup_Hide", "SetPortraitTexture",
  "Screenshot", "GetSkillLineInfo", "GetProfessions", "GetProfessionInfo", "GetLootSourceInfo", "GetInboxNumItems",
  "GetInboxItem", "GetInboxInvoiceInfo", "GetInboxHeaderInfo", "GetBuildInfo", "GetAuctionItemInfo", "GameFontHighlight",
  "ChatFontNormal", "C_QuestLog", "Auctionator", "strtrim", "strsplit", "geterrorhandler", "UnitLevel", "UnitHealthMax",
  "UnitCreatureType", "UnitClassification", "UnitAttackSpeed", "UnitArmor", "TRADE_SKILLS", "SpokenPlayers",
  "SECONDARY_SKILLS", "QuestFont", "PROFESSIONS", "NUM_TOTAL_EQUIPPED_BAG_SLOTS", "NUM_BAG_SLOTS", "LOOT_ITEM_SELF_MULTIPLE",
  "LOOT_ITEM_SELF", "ItemRefTooltip", "IsMacClient", "IsInInstance", "GetSpellInfo", "GetNumSkillLines", "GetNumLootItems",
  "GetNumAuctionItems", "GetMoney", "GetLootSlotLink", "GetLocale", "GetItemInfo", "GetItemCount", "GetAuctionItemLink",
  "AuctionHouseFrame", "AuctionFrame", "AUCTION_REMOVED_MAIL_SUBJECT", "AUCTION_EXPIRED_MAIL_SUBJECT",
}
-- Event handlers and OnX callbacks routinely ignore their arguments.
unused_args = false
self = false
