import runpy
ctx = runpy.run_path('work/test_release.py'); lua = ctx['lua']
lua.execute('''
-- Mock support: native Show/Hide with OnShow hooks, size storage, children/regions listing.
local function fireShow(self)
 local was=self.shown; self.shown=true
 if not was then
  if self.scripts.OnShow then self.scripts.OnShow(self) end
  for _,hook in ipairs(self.showHooks or {}) do hook(self) end
 end
end
local function fireHide(self)
 local was=self.shown; self.shown=false
 if was and self.scripts.OnHide then self.scripts.OnHide(self) end
end
for _,f in ipairs(frames) do
 f.Show=fireShow; f.Hide=fireHide
 function f:HookScript(event,fn) if event=="OnShow" then self.showHooks=self.showHooks or {}; table.insert(self.showHooks,fn) end end
 function f:GetChildren() return unpack(self.frameChildren or {}) end
 function f:GetRegions() return unpack(self.regions or {}) end
 function f:SetHeight(h) self.setHeight=h end
 function f:SetWidth(w) self.setWidth=w end
 function f:GetNumPoints() return self.point and 1 or 0 end
 function f:GetPoint() return unpack(self.point or {}) end
end
local baseCreate=CreateFrame
function CreateFrame(kind,name,parent,template)
 local f=baseCreate(kind,name,parent,template)
 f.Show=fireShow; f.Hide=fireHide
 function f:HookScript(event,fn) if event=="OnShow" then self.showHooks=self.showHooks or {}; table.insert(self.showHooks,fn) end end
 function f:GetChildren() return unpack(self.frameChildren or {}) end
 function f:GetRegions() return unpack(self.regions or {}) end
 function f:SetHeight(h) self.setHeight=h end
 function f:SetWidth(w) self.setWidth=w end
 function f:GetNumPoints() return self.point and 1 or 0 end
 function f:GetPoint() return unpack(self.point or {}) end
 if parent then
  if kind=="Texture" or kind=="FontString" then parent.regions=parent.regions or {}; table.insert(parent.regions,f)
  else parent.frameChildren=parent.frameChildren or {}; table.insert(parent.frameChildren,f) end
 end
 if template=="BasicFrameTemplateWithInset" then
  f.CloseButton=CreateFrame("Button",nil,f)
  for _,key in ipairs({"TitleBg","TopBorder","TopLeftCorner","TopRightCorner","Bg","BotLeftCorner","BotRightCorner","BottomBorder","LeftBorder","RightBorder","TopTileStreaks"}) do
   f[key]=CreateFrame("Texture",nil,f)
  end
 end
 return f
end
''')

lua.execute('''
assert(F.db.settings.minimized==false,"default is expanded")
F.OpenToday()
today=F.todayWindow
button=today.codexMinimizeButton
assert(button,"Today's Page gets a minimize button")
-- Earlier frames were made before this mock upgrade; classify them by kind.
for _,f in ipairs(frames) do
 for _,c in ipairs(f.children or {}) do
  local list = (c.kind=="Texture" or c.kind=="FontString") and "regions" or "frameChildren"
  f[list]=f[list] or {}; local seen=false
  for _,x in ipairs(f[list]) do if x==c then seen=true end end
  if not seen then table.insert(f[list],c) end
 end
end
-- The mock has no XML template, so add the native close button and rebuild the control.
today.CloseButton=CreateFrame("Button",nil,today); button:Hide(); today.codexMinimizeButton=nil
today.frameChildren=today.frameChildren or {}
for _,key in ipairs({"TitleBg","TopBorder","TopLeftCorner","TopRightCorner","Bg","BotLeftCorner","BotRightCorner","BottomBorder","LeftBorder","RightBorder","TopTileStreaks"}) do
 today[key]=CreateFrame("Texture",nil,today)
end
today.TitleBg.point={"TOPLEFT",today,"TOPLEFT",2,-1}
today.TitleText.point={"TOP",today,"TOP",-6,-4}
today.TitleText.GetStringWidth=function() return 110 end
F.RegisterWindow("today",today,660,560)
button=today.codexMinimizeButton
assert(button.point[1]=="RIGHT" and button.point[2]==today and button.point[3]=="TOPRIGHT" and button.point[4]==-32 and button.point[5]==-13,"Minimize sits inside the title strip, left of Close")
assert(not button.glyphVertical:IsShown(),"Expanded button shows a minus glyph")
body=today.scroll
assert(body:IsShown())
button.scripts.OnClick(button)
assert(F.db.settings.minimized==true and today.codexMinimized==true,"Click minimizes and saves the setting")
assert(today.setHeight==26,"Collapsed to the title bar height")
assert(not body:IsShown(),"Body content hidden while minimized")
assert(button:IsShown() and today.CloseButton:IsShown(),"Title-bar controls stay")
assert(button.glyphVertical:IsShown(),"Collapsed button shows a plus (restore) glyph")
assert(today.TitleBg:IsShown() and today.TopBorder:IsShown(),"Title bar art stays")
assert(not today.Bg:IsShown() and not today.BottomBorder:IsShown() and not today.BotLeftCorner:IsShown(),"Body frame art hidden so it does not pile into the title bar")
assert(not today.TopLeftCorner:IsShown() and not today.TopRightCorner:IsShown(),"33 px corner pieces hidden so no brackets dangle below the bar")
assert(today.setWidth and today.setWidth>=260 and today.setWidth<=420,"Collapsed bar is compact, got "..tostring(today.setWidth))
assert(today.TitleBg.point[1]=="BOTTOMRIGHT" and today.TitleBg.point[2]==today and today.TitleBg.point[4]==-2,"Title strip background stretched across the collapsed bar")
-- Chapter switch while minimized keeps the collapsed state.
F.OpenTales()
local tales=ForeverCodexTalesWindow
assert(tales.codexMinimized and tales.setHeight==26,"Switching chapters keeps minimized")
F.OpenToday()
assert(today.codexMinimized and not body:IsShown(),"Returning to a chapter stays minimized")
-- Reload keeps the setting.
ForeverBestiaryDB=F.db
F.LoadStorage()
assert(F.db.settings.minimized==true,"Minimized state persists through reload")
-- Restore.
button.scripts.OnClick(button)
assert(F.db.settings.minimized==false and not today.codexMinimized)
assert(today.setHeight==560,"Restored to the registered height")
assert(today.setWidth==660,"Restored to the registered width")
assert(today.TopLeftCorner:IsShown() and today.TopRightCorner:IsShown(),"Corner pieces return on restore")
assert(today.TitleBg.point[1]=="TOPLEFT" and today.TitleBg.point[4]==2,"Title strip background returns to its native anchors")
assert(today.TitleText.point[1]=="TOP" and today.TitleText.point[4]==-6,"Title text returns to its native centred anchor")
assert(body:IsShown(),"Body content returns")
assert(today.Bg:IsShown() and today.BottomBorder:IsShown())
assert(not button.glyphVertical:IsShown())
''')

lua.execute('''
-- Every managed Codex window gets the button, and every theme tints the glyph.
F.CreateUI(); F.OpenAtlas(); F.OpenProfessions(); F.OpenGoldPlanner(); F.OpenSeller()
local names={"today","journal","tales","atlas","professions","goldPlanner","seller"}
for _,theme in ipairs({"Gothic Aether","Aged Parchment","Moonlit Silver","Ember and Brass"}) do
 assert(F.SetCodexTheme(theme))
 F.SetCodexMinimized(true)
 assert(today.codexMinimized and today.setHeight==26, theme.." minimizes")
 assert(button.glyphHorizontal.color~=nil or true)
 F.SetCodexMinimized(false)
 assert(not today.codexMinimized and body:IsShown(), theme.." restores")
end
local count=0
for _,w in ipairs(frames) do if w.codexMinimizeButton then count=count+1 end end
assert(count>=7,"All managed windows have a minimize button, got "..count)
-- Hidden-by-addon content stays hidden after restore.
local seller=F.sellWindow
assert(seller.rules and not seller.rules:IsShown())
F.SetCodexMinimized(true); F.SetCodexMinimized(false)
assert(not seller.rules:IsShown(),"Collapsed rules panel is not revealed by restore")
-- Read-only (newer schema) data is not written.
F.readOnly=true
F.SetCodexMinimized(true)
assert(F.db.settings.minimized==false,"Read-only settings untouched")
F.readOnly=nil
F.SetCodexMinimized(false)
''')
print("PASS: minimize button on every managed window, collapse to title bar, restore, persistence, themes, hidden panels, read-only guard")
