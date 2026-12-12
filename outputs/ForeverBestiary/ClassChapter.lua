local _, F = ...
local window
local seen = {}
local limit = 200

local chapters = {
    WARRIOR={"Arms Ledger","Record your openers and the abilities you reach for when a fight turns. What makes you switch from offense to defense?"},
    PALADIN={"Book of Vows","Record the spells you use to protect, heal, and strike. Which oath did you play by in your last fight?"},
    HUNTER={"Tracker's Manual","Follow your shots, traps, and calls. Watch which tools you use to control distance before a fight gets close."},
    ROGUE={"Shadow Ledger","Trace your openers and finishers. Look for the spells you use to get out when your plan goes wrong."},
    PRIEST={"Book of Light and Shadow","Look back at the spells you use to spare allies and pressure enemies. Which side of the page did you write on today?"},
    SHAMAN={"Elemental Chronicle","Track the spells and totems you call on. Compare what you cast while traveling with what you use in a group."},
    MAGE={"Arcane Notebook","Record how you set up a fight and how you get away. Which spells buy you the most room to think?"},
    WARLOCK={"Grimoire of Pacts","Record your curses, drains, and summons. Keep a note of the spell that saved you when the bargain turned sour."},
    DRUID={"Book of Many Forms","Record your shifts and the spells you use in each kind of encounter. Look for the moments you change roles."},
    DEATHKNIGHT={"Runebound Ledger","Record the strikes, diseases, and defenses you rely on when a fight wears on."},
    MONK={"Wayfarer's Manual","Follow your movement, strikes, and aid. Look for the spells that let you shift from one role to another."},
    DEMONHUNTER={"Fel Hunter's Journal","Record the spells you use to close gaps, survive pressure, and escape."},
    EVOKER={"Draconic Chronicle","Record your empowered spells and the abilities you use to help allies or change position."},
}

local function journal(create)
    local data = ForeverCodexClass
    if data == nil and create then
        data = {version=1, spells={}}
        ForeverCodexClass = data
    end
    if type(data) == "table" and data.version == 1 and type(data.spells) == "table" then return data.spells end
end

function F.RecordClassCast(castGUID, id)
    if F.safeMode or F.readOnly then return end
    id = F.ValidID(id)
    if not id then return end
    local spells = journal(true)
    if not spells then return end
    if F.IsText(castGUID) and castGUID ~= "" then
        if seen[castGUID] then return end
        F.Remember(seen,castGUID,true)
    end
    local entry = spells[id]
    if type(entry) ~= "table" then
        local count, oldest, oldestID = 0
        for otherID, other in pairs(spells) do
            count = count + 1
            local stamp = type(other) == "table" and other.last
            stamp = F.IsNumber(stamp) and stamp or 0
            if not oldest or stamp < oldest then oldest, oldestID = stamp, otherID end
        end
        if count >= limit then spells[oldestID] = nil end
        entry = {}
        spells[id] = entry
    end
    local casts = F.IsNumber(entry.count) and math.max(0, entry.count) or 0
    entry.count = math.min(1000000000, casts + 1)
    entry.last = time()
end

local function render()
    local w = window
    local ok, className, token
    if type(UnitClass) == "function" then ok, className, token = pcall(UnitClass,"player") end
    local chapter = ok and F.IsText(token) and chapters[token] or {"Adventurer's Spellbook","Look back at the abilities you used on the road."}
    w.heading:SetText(chapter[1] .. (ok and F.IsText(className) and ("  |  " .. className) or ""))
    F.StyleCodexHeading(w.heading,F.GetCodexTheme())
    w.prompt:SetText(chapter[2])
    local rows = {}
    local spells = journal(false)
    for id, entry in pairs(spells or {}) do
        if F.ValidID(id) and type(entry) == "table" and F.IsNumber(entry.count) and F.IsNumber(entry.last) then
            rows[#rows+1] = {id=id,count=entry.count,last=entry.last}
        end
    end
    table.sort(rows,function(a,b)
        if w.frequent and a.count ~= b.count then return a.count > b.count end
        if a.last ~= b.last then return a.last > b.last end
        return a.id < b.id
    end)
    local lines = {}
    for _, row in ipairs(rows) do
        local name = F.Safe(C_Spell and C_Spell.GetSpellName,row.id) or F.Safe(GetSpellInfo,row.id) or ("Spell " .. row.id)
        local last = F.Safe(date,"%b %d %H:%M",row.last) or "Unknown time"
        lines[#lines+1] = name .. "  |  " .. row.count .. " casts  |  " .. last
    end
    if #lines == 0 then
        lines[1] = ForeverCodexClass and not spells and "This spell journal needs a newer Codex."
            or "Cast an ability, then reopen or refresh this chapter to see it here."
    end
    w.detail:SetText(table.concat(lines,"\n"))
    w.body:SetHeight(math.max(234,w.detail:GetStringHeight()+12))
    w.scroll:SetVerticalScroll(0)
end

function F.OpenClassChapter()
    if not F.db or F.Safe(InCombatLockdown) then return end
    if not window then
        local w = F.CreateProfessionPanel("classChapter","ForeverCodexClassChapter","Forever Codex - Class Chapter",590,418,true)
        window = w
        local U,P=F.UI,F.UI.pad
        local function label(parent,font,width,x,y,value,role)
            local text=parent:CreateFontString(nil,"OVERLAY",font)
            text:SetPoint("TOPLEFT",x,y); text:SetWidth(width); text:SetJustifyH("LEFT"); text:SetText(value)
            return w.TintText(text,role)
        end
        local function button(text,x,action)
            local b=F.CreateTextButton(w)
            b:SetPoint("TOPLEFT",x,-(418-U.bottom)); b:SetSize(126,F.UI.buttonHeight); b:SetText(text); b:SetScript("OnClick",action)
        end
        w.heading=label(w,F.UI.font.heading,590-2*P-2,P,-(U.top+1),"","heading")
        w.prompt=label(w,F.UI.font.body,590-2*P-2,P,-(U.top+28),"","body")
        label(w,F.UI.font.small,590-2*P-2,P,-(U.top+64),"Game-reported player casts, including utility spells. Spell ranks may appear separately.","muted")
        w.scroll=CreateFrame("ScrollFrame",nil,w,"UIPanelScrollFrameTemplate")
        w.scroll:SetPoint("TOPLEFT",P,-(U.top+89)); w.scroll:SetSize(528,234)
        F.AddScrollCue(w.scroll)
        w.body=CreateFrame("Frame",nil,w.scroll)
        w.body:SetSize(518,234); w.scroll:SetScrollChild(w.body)
        w.detail=label(w.body,F.UI.font.body,505,0,0,"","body")
        button("Recent casts",P,function() w.frequent=false; render() end)
        button("Most cast",P+134,function() w.frequent=true; render() end)
        button("Campfire Tales",P+268,function() F.OpenTales() end)
        w:SetScript("OnHide",function() w.stopCodexDrag(); F.ManagedHidden("classChapter") end)
    end
    render()
    F.ShowManaged("classChapter")
end
