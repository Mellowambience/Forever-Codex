"""First launch with completely empty SavedVariables (a clean install): boot, play a little, reload, open every chapter."""
from pathlib import Path
src = Path('work/test_release.py').read_text()
head = src[:src.index("lua.execute('''\nlocal e=frames[#frames]")]
head = head.replace('ForeverBestiaryDB={version=1,creatures={[123]={name="Old Wolf",kills=2,notes="Old note",health=100,loot={old={link="|Hitem:2318:0|h[Light Leather]|h",count=1}},profession="Skinning (manually confirmed)"}}}', '-- every SavedVariable is nil: a brand-new install')
assert 'brand-new install' in head
ns = {}
exec(compile(head, 'test_release.py(setup)', 'exec'), ns)
lua = ns['lua']
lua.execute('''
errors, chat = {}, {}
function geterrorhandler() return function(err) errors[#errors+1]=tostring(err) end end
DEFAULT_CHAT_FRAME={AddMessage=function(_,m) chat[#chat+1]=m end}
for _,name in ipairs({"ForeverBestiaryDB","ForeverBestiaryBackup","ForeverBestiaryPrices","ForeverBestiarySupport","ForeverCodexTales","ForeverCodexClass"}) do assert(_G[name]==nil,name) end
local e=frames[#frames]
e.scripts.OnEvent(e,"ADDON_LOADED","ForeverBestiary")
e.scripts.OnEvent(e,"PLAYER_LOGIN")
e.scripts.OnEvent(e,"PLAYER_ENTERING_WORLD")
assert(F.db and F.db.version==3 and next(F.db.creatures)==nil and not F.readOnly, "empty journal created")
assert(ForeverBestiaryBackup==nil, "no migration backup for a fresh install")
assert(type(ForeverBestiaryDB)=="table" and ForeverBestiaryDB==F.db, "journal is the saved variable")
-- first kill and first loot
F.Snapshot("target"); F.Kill("Player-1",unitGUID); assert(F.db.creatures[123].kills==1)
F.Loot()
F.Spell("player","Cast-1",172); F.Spell("target","Cast-2",999)
-- every chapter opens on an empty journal
opened={}
for _,open in ipairs({"OpenToday","OpenBestiary","OpenTales","OpenAtlas","OpenProfessions","OpenGoldPlanner","OpenClassChapter","OpenCompanions","OpenPlayerVoices","OpenSalesLedger","OpenFeedback","OpenSupportReport","OpenSeller"}) do
    assert(F[open], open); F[open](); opened[#opened+1]=tostring(F.activeWindow)
end
local distinct={}; for _,w in ipairs(opened) do distinct[w]=true end
local n=0; for _ in pairs(distinct) do n=n+1 end
assert(n>=9, "chapters actually opened: "..table.concat(opened,","))
F.Toggle(); F.Toggle()
assert(F.SetTaleDraft({title="First tale",text="I started at the beginning.",record="",zones={"Elwynn"}}))
-- logout / reload: the saved variables are written back and a second boot reads them
e.scripts.OnEvent(e,"PLAYER_LOGOUT")
local saved = {db=ForeverBestiaryDB, tales=ForeverCodexTales, class=ForeverCodexClass}
assert(saved.db.creatures[123].kills==1 and saved.tales and saved.class and saved.class.spells[172].count==1)
F.db=nil; F.Init(); F.LoadTales()
assert(F.db.creatures[123].kills==1 and F.GetTaleDraft().text=="I started at the beginning.", "first discovery and tale survive reload")
assert(ForeverBestiaryBackup==nil, "same-schema reload makes no backup")
assert(#errors==0, "Lua errors: "..table.concat(errors," | "))
for _,m in ipairs(chat) do assert(not m:find("action failed",1,true), m) end
''')
print('PASS: clean-install first launch with nil SavedVariables, first kill/loot/cast/tale, every chapter opens, logout/reload keeps them, no errors')
