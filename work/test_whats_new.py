"""What's New: version comparison, first-show logic, saved keys, slash command, contact address, changelog data."""
import re
from pathlib import Path
from runpy import run_path

lua = run_path('work/test_release.py')['lua']
root = Path('outputs/ForeverBestiary')

lua.execute('''
local C = F.CompareVersions
assert(C("1.0.0","0.3.44") == 1)
assert(C("0.3.44","1.0.0") == -1)
assert(C("1.0.0","1.0.0") == 0)
assert(C("0.3.9","0.3.10") == -1, "numeric, not text, comparison")
assert(C("0.10.0","0.9.9") == 1)
assert(C("1.0.0","1.0.0-rc.2") == 1, "a release is newer than its release candidates")
assert(C("1.0.0-rc.2","1.0.0-rc.1") == 1)
assert(C("1.0.0-rc.1","1.0.0") == -1)
assert(C("v1.0.1","1.0.0") == 1)
assert(C("garbage","1.0.0") == nil and C(nil,"1.0.0") == nil and C("1.0","1.0.0") == nil)
assert(F.version == "1.1.0")

-- Changelog data: newest first, valid kinds, first entry is the installed version
assert(type(F.Changelog) == "table" and #F.Changelog > 10)
assert(F.Changelog[1].version == F.version, "newest entry matches the installed version")
for i, e in ipairs(F.Changelog) do
    assert(type(e.version) == "string" and #e.items > 0, "entry " .. i)
    if i > 1 then assert(C(F.Changelog[i-1].version, e.version) == 1, "not newest first at " .. e.version) end
    for _, it in ipairs(e.items) do
        assert(it.kind == "New" or it.kind == "Fixed" or it.kind == "Changed", "bad kind")
        assert(type(it.text) == "string" and #it.text > 0)
    end
end
local first = ""
for _, it in ipairs(F.Changelog[1].items) do first = first .. " " .. it.text end
for _, needle in ipairs({"Lootdex", "Wishlist", "Fight notes", "Look collected", "Show older", "Back to Bestiary"}) do
    assert(first:find(needle, 1, true), "upcoming entry covers: " .. needle)
end

-- First-show logic
F.readOnly = nil
local s = F.db.settings
assert(s.newsAutoPopup == true, "auto-popup defaults on")
s.newsSeenVersion = nil
assert(F.NewsLoginAction() == "show", "never seen: show once")
s.newsSeenVersion = "0.3.44"
assert(F.NewsLoginAction() == "show", "older seen version: show")
s.newsSeenVersion = "1.1.0"
assert(F.NewsLoginAction() == "none", "same version: no repeat")
s.newsSeenVersion = "1.0.0"
assert(F.NewsLoginAction() == "show", "the previous release sees the new 1.1.0 entry")
s.newsSeenVersion = "1.2.0"
assert(F.NewsLoginAction() == "silent", "downgrade: record quietly")
s.newsSeenVersion = "0.3.44"; s.newsAutoPopup = false
assert(F.NewsLoginAction() == "silent", "auto-popup off: no panel")
s.newsAutoPopup = true

-- Login check shows once, prints one line, and records the version
local printed = {}
local oldMessage = F.Message
F.Message = function(m) printed[#printed+1] = m end
s.newsSeenVersion = "0.3.44"
assert(F.CheckWhatsNew() == "show")
local wn=ForeverCodexWhatsNew
assert(wn and wn:IsShown(), "panel opened")
assert(s.newsSeenVersion == "1.1.0", "seen version recorded")
assert(#printed == 1 and printed[1] == "Forever Codex updated to 1.1.0 - /codex news", "one chat notice: " .. tostring(printed[1]))
F.CloseManaged("whatsNew")
assert(F.CheckWhatsNew() == "none" and not wn:IsShown(), "not shown again")
assert(#printed == 1)

-- Auto-popup off: notice only, no panel, still recorded
s.newsSeenVersion = "0.3.44"; s.newsAutoPopup = false
assert(F.CheckWhatsNew() == "silent" and not wn:IsShown())
assert(s.newsSeenVersion == "1.1.0" and #printed == 1, "notice is printed once per session")
s.newsAutoPopup = true

-- Saved keys survive a reload; existing keys are untouched
s.newsAutoPopup = false; s.newsSeenVersion = "1.1.0"; s.theme = "Moonlit Silver"; s.uiScale = 1.1
F.LoadStorage()
assert(F.db.settings.newsAutoPopup == false and F.db.settings.newsSeenVersion == "1.1.0", "news keys persist")
assert(F.db.settings.theme == "Moonlit Silver" and math.abs(F.db.settings.uiScale - 1.1) < 1e-9, "existing settings kept")
F.db.settings.newsAutoPopup = true
ForeverBestiaryDB.settings.newsSeenVersion = "not a version!!"
F.LoadStorage(); assert(F.db.settings.newsSeenVersion == nil, "malformed saved version is ignored")
ForeverBestiaryDB.settings.newsSeenVersion = nil; F.LoadStorage()

-- Slash commands and manual open
SlashCmdList.FOREVERBESTIARY("news")
assert(wn:IsShown(), "/codex news opens the panel")
assert(wn.email:GetText() == F.CONTACT_EMAIL, "email box shows the contact address")
F.CloseManaged("whatsNew")
SlashCmdList.FOREVERBESTIARY("news auto"); assert(F.db.settings.newsAutoPopup == false)
SlashCmdList.FOREVERBESTIARY("news auto"); assert(F.db.settings.newsAutoPopup == true)

-- Buttons: What's New on Today's Page, toggle in Settings
F.OpenToday()
local found
for _, c in ipairs(F.todayWindow.children) do if c.text == "What's New" then found = c end end
assert(found, "Today's Page has a What's New button")
found.scripts.OnClick(found); assert(wn:IsShown())
F.OpenSettings(); assert(ForeverCodexSettings.news, "Settings has the auto-popup toggle")
ForeverCodexSettings.news.scripts.OnClick(ForeverCodexSettings.news)
assert(F.db.settings.newsAutoPopup == false and ForeverCodexSettings.news.text:find("Off", 1, true))
ForeverCodexSettings.news.scripts.OnClick(ForeverCodexSettings.news)
assert(F.db.settings.newsAutoPopup == true)

-- Read-only saved data: the panel still opens but nothing is written
F.readOnly = true; F.db.settings.newsSeenVersion = "0.3.44"
F.OpenWhatsNew(); assert(F.db.settings.newsSeenVersion == "0.3.44", "read-only does not write")
assert(F.SetNewsAutoPopup(false) == false)
F.readOnly = nil
F.Message = oldMessage
''')
print("PASS: version comparison, changelog data, first-show logic, saved keys, slash commands, buttons and read-only guard")

# The changelog data must match CHANGELOG.md, so nothing is invented.
md = (root / 'CHANGELOG.md').read_text(encoding='utf-8')
md_items, order = [], []
for line in md.splitlines():
    if line.startswith('# '):
        order.append(re.match(r'(\d+\.\d+\.\d+(?:-rc\.\d+)?)', line[2:].strip()).group(1))
    elif line.startswith('- '):
        md_items.append(line[2:].strip().replace('`', ''))
lua_src = (root / 'Changelog.lua').read_text(encoding='utf-8')
lua_versions = re.findall(r'\{ version = "([^"]+)"', lua_src)
lua_items = [t.replace('\\"', '"').replace('\\\\', '\\') for t in re.findall(r'text = "((?:[^"\\]|\\.)*)"', lua_src)]
assert lua_versions == order, (lua_versions[:3], order[:3])
extra = [t for t in lua_items if t not in md_items]
missing = [t for t in md_items if t not in lua_items]
assert not missing, f'changelog lines missing from Changelog.lua: {missing[:3]}'
assert all(t.startswith("What's New panel") for t in extra), f'unexpected invented entries: {extra}'
print(f'PASS: Changelog.lua lists the same {len(order)} versions and lines as CHANGELOG.md, plus the What\'s New entry')

for toc in ('ForeverBestiary.toc', 'ForeverBestiary_Camelot.toc'):
    text = (root / toc).read_text(encoding='utf-8')
    assert text.index('Changelog.lua') < text.index('WhatsNew.lua') < text.index('Events.lua'), toc
print('PASS: both TOC files load Changelog.lua and WhatsNew.lua before Events.lua')

# The release check confirms the contact address is set and rejects the placeholder.
pkg = run_path('work/package_release.py')
check = pkg['contact_email_problems']
source = (root / 'Changelog.lua').read_text(encoding='utf-8')
assert check(source) == [], check(source)
assert 'F.CONTACT_EMAIL = "mint96+codex@mail.grokbot.com"' in source
assert check('F.CONTACT_EMAIL = "CONTACT_EMAIL_PENDING"'), 'placeholder must be flagged'
assert check('F.CONTACT_EMAIL = ""'), 'empty address must be flagged'
assert check('F.CONTACT_EMAIL = "not an email"'), 'invalid address must be flagged'
assert check('-- none'), 'missing address must be flagged'
print('PASS: contact email is set to mint96+codex@mail.grokbot.com and the release check flags a placeholder, empty, invalid or missing address')
