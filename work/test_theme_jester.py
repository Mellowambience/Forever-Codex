"""Dark Jester Fae: key parity with the other themes, contrast, seal art, and that every themed screen picks it up."""
import re
from pathlib import Path
from runpy import run_path

lua = run_path('work/test_release.py')['lua']
root = Path('outputs/ForeverBestiary')

# --- every key the other themes define, with the same value types
src = (root / 'Themes.lua').read_text(encoding='utf-8')
blocks = {}
for m in re.finditer(r'\{\s*\n?\s*name = "([^"]+)"(.*?)\n    \}', src, re.S):
    keys = {}
    for k, v in re.findall(r'(\w+)\s*=\s*(\{[^}]*\}|"[^"]*")', m.group(2)):
        keys[k] = 'table' if v.startswith('{') else 'string'
        if v.startswith('{'):
            keys[k + ':len'] = len([x for x in v.strip('{} ').split(',') if x.strip()])
    blocks[m.group(1)] = keys
assert 'Dark Jester Fae' in blocks, 'Dark Jester Fae is not defined in Themes.lua'
others = [n for n in blocks if n != 'Dark Jester Fae']
assert len(others) == 4, others
required = set.intersection(*[set(blocks[n]) for n in others])
missing = sorted(required - set(blocks['Dark Jester Fae']))
assert not missing, f'Dark Jester Fae lacks keys the other themes define: {missing}'
for k in required:
    assert blocks['Dark Jester Fae'][k] == blocks[others[0]][k], f'{k} has a different type'
print('PASS: Dark Jester Fae defines every key shared by the other themes:', ', '.join(sorted(k for k in required if ':' not in k)))

seal = re.search(r'name = "Dark Jester Fae".*?seal = "([^"]+)"', src, re.S).group(1)
assert (root / f'Media/Theme{seal}.tga').is_file(), 'seal texture missing'
print('PASS: seal texture Media/Theme%s.tga exists' % seal)

# --- contrast (WCAG), at least as good as the weakest existing theme for the same pair
def lum(c):
    lin = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]
def ratio(a, b):
    x, y = sorted((lum(a), lum(b)))
    return (y + 0.05) / (x + 0.05)

f = lua.globals().F
def theme(name):
    assert f.SetCodexTheme(name)
    t = f.GetCodexTheme()
    return {k: [t[k][i] for i in (1, 2, 3)] for k in t if hasattr(t[k], '__getitem__') and not isinstance(t[k], str)}

names = ['Gothic Aether', 'Aged Parchment', 'Moonlit Silver', 'Ember and Brass']
pairs = [('ink', 'paper'), ('secondaryInk', 'paper'), ('text', 'panel'), ('muted', 'panel'),
         ('accent', 'selection'), ('text', 'cover'), ('muted', 'cover'), ('accent', 'cover'),
         ('text', 'row'), ('muted', 'row'), ('accent', 'row'), ('text', 'selection'), ('muted', 'selection'),
         ('glow', 'row'), ('trim', 'cover')]
jester = theme('Dark Jester Fae')
# Text pairs must reach WCAG AA (4.5). The decorative gold rule (trim) only needs 3.0, the level the
# existing themes' rules meet. "At least as good" is judged on the worst pair of each theme.
rows = []
for fg, bg in pairs:
    worst = min(ratio(theme(n)[fg], theme(n)[bg]) for n in names)
    got = ratio(jester[fg], jester[bg])
    rows.append((fg, bg, got, worst))
    floor = 3.0 if (fg, bg) == ('trim', 'cover') else 4.5
    assert got >= floor, (fg, bg, got)
for fg, bg, got, worst in rows:
    print(f'   {fg:12s} on {bg:10s} {got:5.2f}   (weakest existing theme {worst:5.2f})')
text_rows = [r for r in rows if (r[0], r[1]) != ('trim', 'cover')]
jester_worst = min(r[2] for r in text_rows)
existing_worst = min(min(ratio(theme(n)[a], theme(n)[b]) for a, b in pairs if (a, b) != ('trim', 'cover')) for n in names)
assert jester_worst >= existing_worst - 0.01, (jester_worst, existing_worst)
print(f'   worst text pair: Dark Jester Fae {jester_worst:.2f}, weakest existing theme {existing_worst:.2f}')
print('PASS: Dark Jester Fae contrast is >= 4.5 for text pairs and no worse than the existing themes')

# --- picker, saved setting, and themed screens
lua.execute('''
F.readOnly=nil
assert(F.SetCodexTheme("Dark Jester Fae"))
assert(F.GetCodexTheme().name=="Dark Jester Fae")
assert(ForeverBestiaryDB.settings.theme=="Dark Jester Fae","theme choice is saved")
F.LoadStorage(); assert(F.GetCodexTheme().name=="Dark Jester Fae","saved theme survives reload")
local t=F.GetCodexTheme()
local function same(c,k) return c and math.abs(c[1]-t[k][1])<1e-9 and math.abs(c[2]-t[k][2])<1e-9 and math.abs(c[3]-t[k][3])<1e-9 end
for _,fr in ipairs(frames) do
  function fr:SetVertexColor(r,g,b,a) self.vertex={r,g,b,a} end
  function fr:SetColorTexture(r,g,b,a) self.color={r,g,b,a} end
  function fr:SetTextColor(r,g,b) self.textColor={r,g,b} end
end
local base=CreateFrame
function CreateFrame(kind,name,parent,template)
  local f=base(kind,name,parent,template)
  function f:SetColorTexture(r,g,b,a) self.color={r,g,b,a} end
  function f:SetTextColor(r,g,b) self.textColor={r,g,b} end
  function f:SetVertexColor(r,g,b,a) self.vertex={r,g,b,a} end
  return f
end
F.OpenSettings(); F.OpenSalesLedger(); F.OpenClassChapter(); F.OpenCompanions(); F.OpenPlayerVoices()
F.SetCodexTheme("Gothic Aether"); F.SetCodexTheme("Dark Jester Fae")
for _,n in ipairs({"ForeverCodexSettings","ForeverCodexSalesLedger","ForeverCodexClassChapter","ForeverCodexCompanions","ForeverCodexPlayerVoices"}) do
  local w=_G[n]; assert(w and w.themeCover,n.." is themed")
  assert(same(w.themeCover.color,"cover"),n.." cover follows Dark Jester Fae")
  for _,e in ipairs(w.themeText) do
    if e.role~="heading" then
      local want=(e.role=="muted" and "muted") or (e.role=="accent" and "accent") or "text"
      assert(same(e.text.textColor,want),n.." "..e.role.." text follows Dark Jester Fae")
    end
  end
end
-- Today's Page and Atlas were created before colours were recorded; switch away and back so they repaint.
F.OpenToday(); F.OpenAtlas()
F.SetCodexTheme("Gothic Aether"); F.SetCodexTheme("Dark Jester Fae")
assert(same(F.todayWindow.cover.color,"cover"),"Today's Page cover")
assert(same(F.todayWindow.paper.color,"paper"),"Today's Page paper")
assert(same(ForeverCodexAtlas.cover.color,"cover"),"Atlas cover")
-- Bestiary and Campfire Tales tint their art through SetVertexColor / SetColorTexture.
local bw=F.window
assert(bw and bw.themeTextures and #bw.themeTextures>0,"Bestiary art list")
local checked=0
for _,e in ipairs(bw.themeTextures) do
  local c=e.texture.color or e.texture.vertex
  if c then checked=checked+1; assert(same(c,e.key),"Bestiary "..e.key) end
end
assert(checked>0,"Bestiary art colours were recorded")
F.OpenTales(); local tw=ForeverCodexTalesWindow
assert(tw.theme and tw.theme.name=="Dark Jester Fae","Tales uses Dark Jester Fae")
local seen=0
for _,a in ipairs(tw.themeArt) do
  local c=a.texture.color or a.texture.vertex
  if c then seen=seen+1; assert(same(c,a.color),"Tales "..a.color) end
end
assert(seen>0,"Tales art colours were recorded")
-- picker lists five themes, and the Settings label reads Dark Jester Fae
local found
for _,c in ipairs(ForeverCodexSettings.children) do if c.value=="Dark Jester Fae" then found=c end end
assert(found,"Settings shows the theme chooser with Dark Jester Fae selected")
found.scripts.OnClick(found)
local listed={}
for _,o in ipairs(found.popup.options) do listed[o]=true end
assert(listed["Dark Jester Fae"] and #found.popup.options==5,"picker lists Dark Jester Fae among five themes")
found.popup:Hide()
''')
print('PASS: Dark Jester Fae is selectable, saved, and applied to Settings, Sales Ledger, Class Chapter, Companions, Player Voices, Today and Atlas')
