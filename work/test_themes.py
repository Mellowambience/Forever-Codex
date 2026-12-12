from runpy import run_path

lua = run_path('work/test_release.py')['lua']
lua.execute('''
local function choose(button, name)
    button.scripts.OnClick(button)
    assert(button.popup:IsShown() and #button.popup.options == 5)
    for _, row in ipairs(button.popup.rows) do
        if row.option == name then row.scripts.OnClick(row); return end
    end
    error("Theme missing from picker: " .. name)
end

assert(F.GetCodexTheme().name == "Gothic Aether")
local bestiary = F.window
assert(bestiary and bestiary.themeButton.value == "Gothic Aether")
assert(F.AddTaleNote("The road back was quiet."))
F.OpenTales()
local tales = ForeverCodexTalesWindow
tales.tell.scripts.OnClick(tales.tell)
local draft = F.GetTaleDraft()
local editor = tales.editor:GetText()
local picked = F.selected
choose(tales.themePicker, "Moonlit Silver")
assert(tales.theme.name == "Moonlit Silver" and bestiary.themeButton.value == "Moonlit Silver")
assert(tales.page == "tale" and tales.editor:GetText() == editor)
assert(F.GetTaleDraft().text == draft.text and F.GetTaleDraft().record == draft.record)
assert(F.selected == picked)
assert(ForeverBestiaryDB.settings.theme == "Moonlit Silver")
F.LoadStorage()
assert(F.GetCodexTheme().name == "Moonlit Silver")
assert(not F.SetCodexTheme("unknown") and F.GetCodexTheme().name == "Moonlit Silver")
assert(F.NormalizeCodexTheme("unknown") == "Gothic Aether")

F.Toggle()
choose(bestiary.themeButton, "Ember and Brass")
assert(tales.themePicker.value == "Ember and Brass")
assert(tales.theme.name == "Ember and Brass" and F.selected == picked)

local locale = "enUS"
function GetLocale() return locale end
local font = {file="Native",size=20,flags="OUTLINE"}
function font:GetFont() return self.file, self.size, self.flags end
function font:SetFont(file, size, flags) self.file, self.size, self.flags = file, size, flags end
F.SetCodexTheme("Gothic Aether")
F.StyleCodexHeading(font, F.GetCodexTheme())
assert(font.file:find("MORPHEUS", 1, true) and font.size == 20 and font.flags == "OUTLINE")
F.SetCodexTheme("Aged Parchment")
F.StyleCodexHeading(font, F.GetCodexTheme())
assert(font.file == "Native")
locale = "koKR"
F.SetCodexTheme("Gothic Aether")
F.StyleCodexHeading(font, F.GetCodexTheme())
assert(font.file == "Native", "Localized fonts should remain available")
''')


def luminance(rgb):
    values = [rgb[i] for i in range(1, 4)]
    linear = [value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4 for value in values]
    return sum(value * weight for value, weight in zip(linear, (0.2126, 0.7152, 0.0722)))


f = lua.globals().F
for name in ('Gothic Aether', 'Aged Parchment', 'Moonlit Silver', 'Ember and Brass', 'Dark Jester Fae'):
    assert f.SetCodexTheme(name)
    theme = f.GetCodexTheme()
    for foreground, background in (('ink', 'paper'), ('secondaryInk', 'paper'), ('text', 'panel'),
                                   ('muted', 'panel'), ('accent', 'selection')):
        dark, light = sorted((luminance(theme[foreground]), luminance(theme[background])))
        assert (light + 0.05) / (dark + 0.05) >= 4.5, (name, foreground, background)

print('PASS: theme pickers, cross-chapter updates, saved preference, unchanged draft, localized fonts, and text contrast')

lua.execute("""
local notes = {}
local previous = F.Message
function F.Message(s) notes[#notes+1] = s end
function GetLocale() return "enUS" end

F.SetCodexTheme("Ember and Brass")
F.GetCodexTheme().headingFallbackNoted, F.GetCodexTheme().sealFallbackNoted = nil, nil

local heading = {file="Native", size=20, flags="OUTLINE", text="Today's Page"}
function heading:GetFont() return self.file, self.size, self.flags end
function heading:SetFont(file, size, flags) self.file, self.size, self.flags = file, size, flags end
function heading:GetText() return self.text end
function heading:GetStringHeight()
    if self.file and self.file:find("SKURRI", 1, true) then return 0 end
    return 20
end
F.StyleCodexHeading(heading, F.GetCodexTheme())
assert(heading.file:find("MORPHEUS", 1, true), "Ember must fall back from a missing SKURRI face, got "..tostring(heading.file))
assert(heading.size == 20 and heading.flags == "OUTLINE")
assert(notes[1] and notes[1]:find("heading font is unavailable", 1, true), "expected one fallback message")

F.GetCodexTheme().headingFallbackNoted = nil
function heading:GetStringHeight()
    if self.file and (self.file:find("SKURRI", 1, true) or self.file:find("MORPHEUS", 1, true)) then return 0 end
    return 20
end
F.StyleCodexHeading(heading, F.GetCodexTheme())
assert(heading.file == "Native", "both display fonts missing must restore the original face")

F.GetCodexTheme().sealFallbackNoted = nil
local tex = {}
function tex:SetTexture(path)
    if path:find("ThemeEmber", 1, true) then return false end
    self.texture = path
end
function tex:GetTexture() return self.texture end
function tex:GetTextureFileID() return self.texture and 1 or 0 end
function tex:SetVertexColor() end
F.ApplyThemeSeal(tex, F.GetCodexTheme())
assert(tex.texture and tex.texture:find("ThemeAether", 1, true), "missing Ember seal must use Gothic Aether art")
assert(notes[#notes]:find("Theme art", 1, true))
F.Message = previous
""")
print("PASS: Ember and Brass falls back to a readable font and default seal instead of bare text")

from pathlib import Path
import re
root = Path('outputs/ForeverBestiary')
source = "\n".join(path.read_text(encoding='utf-8') for path in root.rglob('*.lua'))
seals = re.findall(r'\bseal\s*=\s*"([^"]+)"', (root / 'Themes.lua').read_text(encoding='utf-8'))
assert seals, 'no theme seals declared'
required = {f'Media/Theme{seal}.tga' for seal in seals}
for name in re.findall(r'Interface\\\\AddOns\\\\ForeverBestiary\\\\Media\\\\([^"\\]+)', source):
    if not Path(name).suffix:
        name = name + '.tga'
    required.add('Media/' + name)
for name in re.findall(r'media\s*\.\.\s*"([^"]+)"', source):
    if name == 'Theme':
        continue
    if not Path(name).suffix:
        name = name + '.tga'
    required.add('Media/' + name)
missing = [rel for rel in sorted(required) if not (root / rel).is_file()]
assert not missing, f'theme texture missing from addon source: {missing}'
print('PASS: theme media present for', ', '.join(sorted(required)))
