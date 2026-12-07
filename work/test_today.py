import runpy
lua=runpy.run_path('work/test_release.py')['lua']
lua.execute('''
F.safeMode=nil; F.readOnly=nil
F.db.recipes={}; F.db.trackedRecipes={}; F.db.creatures={}
assert(F.BuildToday().known==0 and not F.BuildToday().pinned)
function UnitFactionGroup() return "Horde" end
GetRealZoneText=function() return "Desolace" end
GetItemInfo=function(id) return "Item "..id,"item:"..id,1,1,1,"Trade Goods","Cloth",20,"",1,15,7,5,0 end
F.InventoryCount=function() return 1 end
F.LoadPrices(); F.db.settings.ahCut=5
F.db.recipes={
 [1]={id=1,name="Dinner",profession="Cooking",output=100,minimumYield=2,reagents={[200]=3},learnedBy={[F.character]=true}},
 [2]={id=2,name="Alt only",output=101,minimumYield=1,reagents={[200]=1},learnedBy={other=true}},
 [3]={id=3,name="Unknown prices",output=102,minimumYield=1,reagents={[201]=1},learnedBy={[F.character]=true}},
}
F.RememberPrice(100,1000); F.RememberPrice(200,100); F.RememberPrice(101,100000)
local p=F.BuildToday()
assert(p.known==2 and p.best.id==1 and p.best.plan.margin==1600 and p.unpriced==1)
F.prices.items[100].time=time()-3*86400
assert(not F.BuildToday().best,"Stale quote cannot be a recommendation")
F.RememberPrice(100,1000)
F.TrackRecipe(1,2)
F.db.creatures[10]=F.NormalizeRecord(10,{name="Local beast",zones={Desolace=true},loot={a={itemID=200,count=1},b={itemID=200,count=1}}})
F.db.creatures[11]=F.NormalizeRecord(11,{name="Distant beast",zones={Durotar=true},loot={a={itemID=200,count=1}}})
p=F.BuildToday(); assert(#p.leads==1 and #p.leads[1].items==1)
F.InventoryCount=function() return 6 end
assert(#F.BuildToday().leads==0 and not F.BuildToday().needsMaterials)
F.InventoryCount=function() return nil end
assert(#F.BuildToday().leads==0 and F.BuildToday().inventoryUnknown)
F.InventoryCount=function() return 1 end
F.db.recipes[1].partial=true
assert(not F.BuildToday().best,"Partial recipes cannot be recommended")
F.db.recipes[1].partial=nil
ForeverCodexTales=nil; F.LoadTales()
local before=F.TodaySession()
F.RecordTaleEncounter({id=10,name="Local beast",last=time()},"Player-1",true)
F.RecordTaleEncounter({id=10,name="Local beast",last=time()},"Player-1",false)
F.RecordTaleEncounter({id=10,name="Local beast",last=time()},"Player-1",false)
local after=F.TodaySession()
assert(after.discover-before.discover==1 and after.encounter-before.encounter==2,"Coalescing must preserve session counts")
F.OpenToday(); assert(F.activeWindow=="today")
F.todayWindow.cards[1].action.scripts.OnClick()
assert(F.activeWindow=="goldPlanner" and ForeverCodexGoldPlanner.selected==1)
F.OpenToday(); F.todayWindow.cards[2].action.scripts.OnClick()
local planner = ForeverCodexGoldPlanner
assert(F.activeWindow=="goldPlanner" and planner.pinned and #planner.order==1)
assert(planner.detail.text:find("1/6 in bags, need 5",1,true))
planner.source.scripts.OnClick()
assert(F.activeWindow=="journal" and F.selected==10)
F.OpenGoldPlanner(nil,nil,true)
F.InventoryCount=function() return 6 end
F.RefreshGoldMaterials()
assert(planner.detail.text:find("1/1 ingredient types covered",1,true) and not planner.source:IsShown())
F.SetTaleDraft({title="My words",text="Keep my story",record="",zones={}})
F.TodayTale(); assert(F.GetTaleDraft().text=="Keep my story")
F.OpenToday(); F.SetCodexTheme("Aged Parchment")
assert(F.todayWindow.heading.text=="Today's Page")
InCombatLockdown=function() return true end
F.Toggle(); assert(not F.activeWindow and not F.todayWindow:IsShown())
InCombatLockdown=function() return false end
F.Toggle(); assert(F.activeWindow=="today")
F.Toggle(); assert(not F.activeWindow)
''')
print('PASS: Today empty states, character filtering, margins, stale/partial guards, zone and material matching, deduplication, session counts, chapter navigation, draft preservation, themes and combat close')
lua.execute("""
AUCTION_EXPIRED_MAIL_SUBJECT = "Expired: %s"
GetInboxNumItems=function() return 6, 7 end
GetInboxHeaderInfo=function(i)
    return nil,nil,nil,"Expired: Cloth",i<=2 and 100 or 0,0,30,i==4 and 1 or 0,false,false,false,i==5
end
GetInboxInvoiceInfo=function(i)
    if i<=2 then return "seller","Cloth" end
    if i==3 then return "seller_temp_invoice","Cloth" end
    if i==6 then return "buyer","Cloth" end
end
GetInboxItem=function() return "Cloth",123,456,3 end
local snapshot=F.ReadAuctionInbox()
assert(snapshot.partial and snapshot.sales==2 and snapshot.proceeds==200)
assert(snapshot.pending==1 and snapshot.returns==1 and snapshot.rows[4].quantity==3)
assert(F.ReadAuctionInbox().proceeds==200)
F.OpenSalesLedger()
assert(F.activeWindow=="salesLedger")
F.AuctionMailEvent("MAIL_SHOW")
F.AuctionMailEvent("MAIL_CLOSED")
""")
print("PASS: auction inbox payments, duplicate-looking mails, pending invoices, returned items and mailbox navigation")
lua.execute("""
ForeverCodexClass=nil
UnitClass=function() return "Warlock","WARLOCK" end
F.safeMode=nil
F.readOnly=nil
F.Spell("player","Cast-1",172)
F.Spell("player","Cast-1",172)
F.Spell("player","Cast-2",172)
assert(ForeverCodexClass.spells[172].count==2)
F.safeMode=true
F.Spell("player","Cast-3",172)
assert(ForeverCodexClass.spells[172].count==2)
F.safeMode=nil
F.OpenClassChapter()
assert(F.activeWindow=="classChapter")
assert(ForeverCodexClassChapter.heading.text:find("Grimoire of Pacts",1,true))
UnitClass=function() return "Druid","DRUID" end
F.OpenClassChapter()
assert(ForeverCodexClassChapter.heading.text:find("Book of Many Forms",1,true))
for id=1000,1250 do F.RecordClassCast(nil,id) end
local count=0
for _ in pairs(ForeverCodexClass.spells) do count=count+1 end
assert(count==200)
""")
print("PASS: class chapter themes, cast deduplication, safe mode and bounded history")
lua.execute("""
local opened
SlashCmdList.FOREVERFISHING=function(arg)
    assert(arg=="" and F.activeWindow==nil)
    opened="fishing"
end
F.OpenCompanions()
local companions=ForeverCodexCompanions
assert(F.activeWindow=="companions" and companions.rows[1].control.enabled)
assert(companions.rows[3].control.enabled==false and #companions.rows==3)
F.OpenCompanion("spoken")
assert(F.activeWindow=="companions")
companions.rows[1].control.scripts.OnClick()
assert(opened=="fishing")
F.OpenClassChapter()
F.OpenCompanion("trials")
assert(opened=="fishing")
""")
print("PASS: companion availability and handoff to fishing; removed companions are inert")
lua.execute("""
SpokenPlayers={
    db={shaping=true},
    IsMe=function(speaker) return speaker.mine end,
    Voices={
        ForSpeaker=function(speaker) return speaker.model and 2 or 1, 0, 0 end,
        ByID=function(id) return id==2 and {model=55} or {} end,
    },
}
F.db.settings.ownVoiceProfile=3
F.db.settings.otherVoiceProfile=4
F.InstallPlayerVoiceProfiles()
F.InstallPlayerVoiceProfiles()
local _,pitch,pace=SpokenPlayers.Voices.ForSpeaker({mine=true},"say")
assert(pitch==-3 and pace==-2)
_,pitch,pace=SpokenPlayers.Voices.ForSpeaker({},"say")
assert(pitch==2 and pace==1)
_,pitch,pace=SpokenPlayers.Voices.ForSpeaker({model=true},"say")
assert(pitch==0 and pace==0)
F.OpenPlayerVoices()
assert(F.activeWindow=="playerVoices")
""")
print("PASS: independent player voice profiles and native voice model protection")
