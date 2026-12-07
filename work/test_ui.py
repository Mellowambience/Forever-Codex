import runpy
from pathlib import Path
ctx = runpy.run_path('work/test_release.py'); lua = ctx['lua']

bindings = Path('outputs/ForeverBestiary/Bindings.xml').read_text(encoding='utf-8')
assert 'name="FOREVERCODEX_TOGGLE"' in bindings and 'ForeverCodex_ToggleBinding()' in bindings, 'Bindings.xml declares the toggle'
for toc in ('ForeverBestiary.toc', 'ForeverBestiary_Camelot.toc'):
    text = Path('outputs/ForeverBestiary', toc).read_text(encoding='utf-8')
    assert 'Settings.lua' in text and 'Bindings.xml' not in text, 'Bindings.xml is auto-loaded, not listed in the TOC'

lua.execute('''
-- Frames made from here on record draw layers, alpha and scale like the client does.
local baseCreate=CreateFrame
function CreateFrame(kind,name,parent,template)
 local f=baseCreate(kind,name,parent,template)
 f.alpha=1; f.scale=1
 function f:SetAlpha(a) self.alpha=a end
 function f:GetAlpha() return self.alpha end
 function f:SetScale(s) self.scale=s end
 function f:GetScale() return self.scale end
 function f:GetDrawLayer() return self.layer end
 function f:CreateTexture(_,layer)
  local t=CreateFrame("Texture",nil,self); t.layer=layer or "ARTWORK"
  self.regions=self.regions or {}; table.insert(self.regions,t); return t
 end
 function f:CreateFontString(_,layer) local t=CreateFrame("FontString",nil,self); t.layer=layer or "OVERLAY"; self.regions=self.regions or {}; table.insert(self.regions,t); return t end
 function f:GetRegions() return unpack(self.regions or {}) end
 function f:GetChildren() return unpack(self.frameChildren or {}) end
 if parent and kind~="Texture" and kind~="FontString" then parent.frameChildren=parent.frameChildren or {}; table.insert(parent.frameChildren,f) end
 return f
end
''')

lua.execute('''
-- Defaults and clamping through the Storage whitelist.
assert(F.db.settings.uiScale==1 and F.db.settings.bgOpacity==1,"display defaults")
assert(F.NormalizeSetting("uiScale",5)==1.3 and F.NormalizeSetting("uiScale",.1)==.8,"scale clamps")
assert(F.NormalizeSetting("uiScale","big")==1 and F.NormalizeSetting("bgOpacity",nil)==1,"bad values use defaults")
assert(math.abs(F.NormalizeSetting("uiScale",1.12)-1.1)<1e-9,"scale snaps to 5% steps")
assert(F.NormalizeSetting("bgOpacity",0)==.4,"opacity floor keeps page art visible")
local notes=F.db.creatures[123].notes
F.db.settings.uiScale=1.2; F.db.settings.bgOpacity=.6
ForeverBestiaryDB=F.db; F.LoadStorage()
assert(math.abs(F.db.settings.uiScale-1.2)<1e-9 and math.abs(F.db.settings.bgOpacity-.6)<1e-9,"settings survive reload")
assert(F.db.creatures[123].notes==notes,"journal data untouched")
ForeverBestiaryDB.settings.uiScale=9; F.LoadStorage(); assert(F.db.settings.uiScale==1.3,"stored junk is clamped on load")
F.db.settings.uiScale=1; F.db.settings.bgOpacity=1
''')

lua.execute('''
-- Settings window, nav buttons and scale/opacity applied to managed windows.
F.OpenSettings()
local settings=ForeverCodexSettings
assert(settings and F.activeWindow=="settings","settings opens as a chapter")
assert(settings.codexNavButton and settings.codexNavButton.codexTarget=="today","settings has a back-to-Today nav")
local found=false; for _,n in ipairs(UISpecialFrames) do if n=="ForeverCodexSettings" then found=true end end
assert(found,"Esc closes settings")
assert(F.SetSetting("uiScale",1.2)==1.2 and math.abs(F.db.settings.uiScale-1.2)<1e-9)
assert(math.abs(settings.scale-1.2)<1e-6,"window scale applied to the open window, got "..tostring(settings.scale))
F.SetSetting("uiScale",1)
assert(math.abs(settings.scale-1)<1e-6)
F.OpenToday()
local today=F.todayWindow
assert(today.codexNavButton.codexTarget=="settings","Today's Page links to settings")
today.codexNavButton.scripts.OnClick(today.codexNavButton)
assert(F.activeWindow=="settings","Settings nav opens settings")
settings.codexNavButton.scripts.OnClick(settings.codexNavButton)
assert(F.activeWindow=="today","< Today returns to Today's Page")
F.OpenAtlas()
local atlas=ForeverCodexAtlas
assert(atlas.codexNavButton.codexTarget=="today","every chapter gets the same Today nav")
local cover=atlas.cover; assert(cover.layer=="BACKGROUND")
F.SetSetting("bgOpacity",.5)
assert(math.abs(cover.alpha-.5)<1e-6,"background opacity fades page art, got "..tostring(cover.alpha))
local text=atlas.summary or atlas.heading
assert(text.alpha==1,"text keeps full alpha")
assert(atlas.codexNavButton.alpha==1 and atlas.codexMinimizeButton.alpha==1,"title-bar controls keep full alpha")
local strip=atlas.CreateTexture(atlas,"BACKGROUND"); atlas.TitleBg=strip; F.SetSetting("bgOpacity",.45)
assert(strip.alpha==1,"title strip stays solid")
F.SetSetting("bgOpacity",1); assert(math.abs(cover.alpha-1)<1e-6,"opacity restores")
-- Nav hides with the body when minimized and returns on restore.
F.SetCodexMinimized(true); assert(not atlas.codexNavButton:IsShown(),"nav hidden in the collapsed bar")
F.SetCodexMinimized(false); assert(atlas.codexNavButton:IsShown(),"nav returns on restore")
-- Read-only data is never written.
F.readOnly=true; F.SetSetting("uiScale",1.3); assert(F.db.settings.uiScale==1,"read-only guard"); F.readOnly=nil
-- Keybinding and slash toggles.
assert(BINDING_HEADER_FOREVERCODEX=="Forever Codex" and BINDING_NAME_FOREVERCODEX_TOGGLE)
assert(F.activeWindow=="atlas")
ForeverCodex_ToggleBinding(); assert(F.activeWindow==nil,"binding closes the open window")
ForeverCodex_ToggleBinding(); assert(F.activeWindow=="today","binding opens Today's Page")
SlashCmdList.FOREVERBESTIARY("toggle"); assert(F.activeWindow==nil,"/fbc toggle closes")
SlashCmdList.FOREVERBESTIARY("settings"); assert(F.activeWindow=="settings","/fbc settings opens settings")
-- Empty dropdowns say so.
local d=F.Dropdown(UIParent,"Pick",0,0,100,function() return {} end,function() end)
d.scripts.OnClick(d); assert(d.popup.cue:IsShown() and d.popup.cue.text=="Nothing recorded yet","empty dropdown explains itself")
d.popup:Hide()
''')
print("PASS: display settings defaults/clamp/persist, settings chapter, consistent Today/Settings nav, window scale, background opacity, minimize with nav, read-only guard, keybinding and /fbc toggle, empty dropdown")
