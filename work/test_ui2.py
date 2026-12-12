import runpy
ctx=runpy.run_path('work/test_release.py'); lua=ctx['lua']
lua.execute('''
-- Range cue shared by Bestiary and Atlas
assert(F.RangeText(20,20,312,"matches","match")=="21–40 of 312  |  Scroll to browse")
assert(F.RangeText(0,14,312,"matches","match")=="1–14 of 312  |  Scroll to browse")
assert(F.RangeText(298,14,312,"matches","match")=="299–312 of 312  |  Scroll to browse")
assert(F.RangeText(999,14,312,"matches","match")=="299–312 of 312  |  Scroll to browse","offset is clamped to the last page")
assert(F.RangeText(0,14,14,"matches","match")=="14 matches")
assert(F.RangeText(0,14,1,"matches","match")=="1 match")
assert(F.RangeText(0,7,3,"entries","entry")=="3 entries")
assert(F.RangeText(0,7,0,"entries","entry")=="0 entries")
''')
lua.execute('''
F.readOnly=nil
for i=1,40 do F.db.creatures[1000+i]=F.NormalizeRecord(1000+i,{name="Beast "..i,kills=i}) end
F.CreateUI(); F.Render()
local w=ForeverBestiaryWindow
local text=w.count:GetText(); local n=0; for _ in pairs(F.db.creatures) do n=n+1 end
assert(n>=40 and string.find(text,"of "..n.."  |",1,true) and string.find(text,"Scroll to browse",1,true),"Bestiary shows its range: "..tostring(text))
F.db.creatures={}; F.Render()
assert(w.count:GetText()=="0 matches","empty journal says 0 matches: "..tostring(w.count:GetText()))
''')
lua.execute('''
local function byText(parent,text) for _,c in ipairs(parent.children) do if c.text==text then return c end end end
F.OpenToday(); local t=F.todayWindow
local P=F.UI.pad
-- Header hierarchy: title and theme chooser share a line; the three actions follow in one row.
local bestiary,tales,write=byText(t,"Open Bestiary"),byText(t,"Campfire Tales"),byText(t,"Write my tale")
assert(bestiary and tales and write,"three primary actions exist")
assert(bestiary.point[2]==P and bestiary.point[3]==tales.point[3] and tales.point[3]==write.point[3],"primary actions sit on the pad and share one row")
assert(tales.point[2]>bestiary.point[2] and write.point[2]>tales.point[2],"primary actions run left to right")
assert(not byText(t,"Player Voices") or byText(t,"Player Voices").point[3]<-300,"Player Voices left the header")
-- Every chapter button lives on the bottom row, with a tooltip.
local names={"Professions","Gold Planner","Atlas","Class Chapter","Companions","Player Voices"}
local rowY
for i,n in ipairs(names) do
  local b=byText(t,n); assert(b,n.." is on Today's Page")
  rowY=rowY or b.point[3]; assert(b.point[3]==rowY,"chapter buttons share one row")
  assert(b.codexTip and #b.codexTip>10,n.." has a tooltip")
end
local last=byText(t,"Player Voices"); assert(last.point[2]+last.width<=660-P+1,"chapter row fits inside the window padding")
''')
lua.execute('''
local function byText(parent,text) for _,c in ipairs(parent.children) do if c.text==text then return c end end end
local t=F.todayWindow
local shown
GameTooltip={SetOwner=function() shown={lines={}} end,
  SetText=function(_,t) shown=shown or {lines={}}; shown.title=t end,
  AddLine=function(_,t) shown.lines[#shown.lines+1]=t end,
  Show=function() shown.visible=true end,Hide=function() shown=nil end}
local function hover(frame) shown=nil; assert(frame.scripts.OnEnter,"frame has a tooltip"); frame.scripts.OnEnter(frame); return shown end
-- Chapter buttons on Today's Page
for _,n in ipairs({"Professions","Gold Planner","Atlas","Class Chapter","Companions","Player Voices"}) do
  local tip=hover(byText(t,n)); assert(tip and tip.visible and #tip.title>10,n.." chapter button explains itself")
end
-- Atlas rows
F.db.creatures={[2001]=F.NormalizeRecord(2001,{name="Atlas Wolf",kills=7,kind="Beast",zones={["Elwynn"]=1}})}
F.OpenAtlas(); local atlas=ForeverCodexAtlas
atlas.zone=atlas.names[1]; atlas.scripts.OnShow=nil
local row=atlas.rows[1]
row.item,row.mode={record=F.db.creatures[2001]},"creatures"
local tip=hover(row); assert(tip.title=="Atlas Wolf" and string.find(table.concat(tip.lines," "),"7 kills",1,true),"creature row shows kills")
assert(string.find(table.concat(tip.lines," "),"Bestiary",1,true),"creature row says what a click does")
row.item,row.mode={title="The Road"},"stories"; tip=hover(row)
assert(tip.title=="The Road" and string.find(tip.lines[1],"Campfire Tales",1,true),"story row")
row.item,row.mode={name="Old Inn"},"spots"; tip=hover(row)
assert(string.find(tip.lines[1],"not an NPC",1,true),"spot row is honest that it is a recorded position")
row.item=nil; shown=nil; row.scripts.OnEnter(row); assert(shown==nil,"empty row shows nothing")
assert(hover(atlas.here).title=="Jump to the zone you are standing in.")
-- Seller: disabled Post shows the reason
F.auctionOpen=nil; F.OpenSeller(); local post=F.sellWindow.post
function post:IsEnabled() return self.enabled~=false end
tip=hover(post); assert(tip.title=="Post next","title is the button label: "..tostring(tip.title))
assert(string.find(tip.lines[#tip.lines],"Unavailable: Open the Auction House",1,true),"reason is shown")
F.auctionOpen=true; F.RefreshSeller(); tip=hover(post)
assert(tip==nil or not string.find(table.concat(tip.lines," "),"Unavailable",1,true),"enabled button shows no reason")
-- Tales archive row and controls
function time() return 100000 end
F.LoadTales()
local id=assert(F.SaveTale({title="The Long Road to Westfall and Back Again",text="A tale.",record="Entered Westfall",zones={"Westfall","Elwynn Forest"}}))
F.OpenTales(); local tales=ForeverCodexTales and F.ListTales() or {}
local tw
for _,fr in ipairs(frames) do if fr.name=="ForeverCodexTales" or fr.rows and fr.archive then tw=fr end end
assert(tw,"tales window exists"); assert(tw.rows[1],"archive row exists")
tip=hover(tw.rows[1])
assert(tip.title=="The Long Road to Westfall and Back Again","archive row shows the full title: "..tostring(tip.title))
local detail=table.concat(tip.lines," "); assert(string.find(detail,"Westfall, Elwynn Forest",1,true) and string.find(detail,"Click to read it",1,true))
for _,k in ipairs({"draftButton","remove","tell","save","share","select","previous","next","recentTab","taleTab","recordTab","activityRecent","shareX","addNote","back"}) do
  assert(tw[k] and tw[k].scripts.OnEnter,k.." has a tooltip")
end
''')
lua.execute('''
-- Shared theming: the four panels follow every theme. Colours are recorded as the client would receive them.
local base=CreateFrame
function CreateFrame(kind,name,parent,template)
  local f=base(kind,name,parent,template)
  function f:SetColorTexture(r,g,b,a) self.color={r,g,b,a} end
  function f:SetTextColor(r,g,b) self.textColor={r,g,b} end
  return f
end
local panels={
  {open=function() F.OpenSalesLedger() end,name="ForeverCodexSalesLedger"},
  {open=function() F.OpenClassChapter() end,name="ForeverCodexClassChapter"},
  {open=function() F.OpenCompanions() end,name="ForeverCodexCompanions"},
  {open=function() F.OpenPlayerVoices() end,name="ForeverCodexPlayerVoices"},
  {open=function() F.OpenSettings() end,name="ForeverCodexSettings"},
}
for _,panel in ipairs(panels) do panel.open() end
local themeNames={"Gothic Aether","Aged Parchment","Moonlit Silver","Ember and Brass"}
local seen={}
for _,themeName in ipairs(themeNames) do
  assert(F.SetCodexTheme(themeName),themeName)
  local theme=F.GetCodexTheme()
  for _,panel in ipairs(panels) do
    local w=_G[panel.name]; assert(w and w.themeCover and w.themeText and #w.themeText>0,panel.name.." is skinned")
    local c=w.themeCover.color
    assert(c and c[1]==theme.cover[1] and c[2]==theme.cover[2] and c[3]==theme.cover[3],panel.name.." cover follows "..themeName)
    seen[panel.name..themeName]=c[1]
    for _,entry in ipairs(w.themeText) do
      if entry.role~="heading" then
        local want=theme[entry.role=="muted" and "muted" or entry.role=="accent" and "accent" or "text"]
        local got=entry.text.textColor
        assert(got and got[1]==want[1] and got[2]==want[2] and got[3]==want[3],panel.name.." "..entry.role.." text follows "..themeName)
      end
    end
  end
end
-- Different themes really do give different covers
for _,panel in ipairs(panels) do assert(seen[panel.name.."Gothic Aether"]~=seen[panel.name.."Aged Parchment"],panel.name.." changes with the theme") end
-- Panels that are not skinned keep the native look
F.OpenProfessions(); assert(not ForeverCodexProfessions.themeCover,"Professions stays native")
''')
lua.execute('''
-- Layout scale: left edges sit on the shared pad, stacked rows on the shared step.
local P=F.UI.pad
F.OpenAtlas(); local atlas=ForeverCodexAtlas
assert(atlas.creatures.point[2]==P and atlas.back.point[2]==P and atlas.heading.point[2]==P,"Atlas left edge is the pad")
assert(atlas.rows[2].point[3]==-F.UI.step,"Atlas rows use the shared step")
assert(atlas.picker and atlas.here.point[3]==-F.UI.top,"Atlas first control row sits at the shared top")
F.OpenClassChapter(); local cc=ForeverCodexClassChapter
assert(cc.heading.point[2]==P and cc.heading.point[3]==-(F.UI.top+1),"Class Chapter heading uses the scale")
F.OpenSettings(); local st=ForeverCodexSettings
assert(st.heading.point[2]==P)
assert(F.UI.space.xs==4 and F.UI.space.sm==8 and F.UI.space.md==12 and F.UI.space.lg==16 and F.UI.space.xl==20,"space scale is fixed")
''')
print('PASS: ui2 range cue, Today header, tooltips, themed panels and layout scale')
