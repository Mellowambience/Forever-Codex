local _, F = ...
local window
local project = "https://www.curseforge.com/wow/addons/forever-codex"
local media = "Interface\\AddOns\\ForeverBestiary\\Media\\"

function F.IllustrateTale(parent)
    local ornaments = {}
    for i=1,2 do
        local art=parent:CreateTexture(nil,"ARTWORK")
        art:SetSize(73,73)
        F.ApplyThemeSeal(art,F.GetCodexTheme())
        if i==1 then art:SetPoint("TOPLEFT",7,-26)
        else art:SetPoint("TOPRIGHT",-7,-26); art:SetTexCoord(1,0,0,1) end
        ornaments[i]=art
    end
    return ornaments
end

local function plain(value)
    return F.IsText(value) and value:gsub("[%c|]"," ") or ""
end

local function caption(tale, hashtags)
    local title=plain(tale.title)
    local limit=math.min(140,#title)
    while limit<#title and title:byte(limit+1)>=128 and title:byte(limit+1)<192 do limit=limit-1 end
    return "From my Campfire Tales: "..title:sub(1,limit).." "..project
        ..(hashtags and " #ForeverCodex #WoWForever" or "")
end

local function render(w)
    local theme=F.GetCodexTheme()
    w.cover:SetColorTexture(theme.cover[1],theme.cover[2],theme.cover[3],1)
    w.paper:SetColorTexture(theme.paper[1],theme.paper[2],theme.paper[3],1)
    for _,edge in ipairs(w.edges) do edge:SetColorTexture(theme.trim[1],theme.trim[2],theme.trim[3],1) end
    for _, art in ipairs(w.ornaments) do F.ApplyThemeSeal(art,theme,theme.secondaryInk,.64) end
    w.vignette:SetColorTexture(theme.model[1],theme.model[2],theme.model[3],1)
    local title=tostring(w.tale.title or "Campfire Tale"):gsub("|","||")
    w.title:SetText(title)
    F.Safe(w.title.SetMaxLines,w.title,2)
    local player=plain(F.Safe(UnitName,"player"))
    local race=plain(F.Safe(UnitRace,"player"))
    local class=plain(F.Safe(UnitClass,"player"))
    local stamp=F.IsNumber(w.tale.savedAt) and w.tale.savedAt>0 and w.tale.savedAt
    local dateLabel=stamp and F.Safe(date,"%b %d, %Y",stamp) or "Draft"
    w.identity=player.."  "..race.." "..class.."  |  "..dateLabel
    w.byline:SetText(w.identity)
    if type(SetPortraitTexture)=="function" then
        local ok,result=pcall(SetPortraitTexture,w.portrait,"player")
        w.portrait:SetShown(ok and result~=false)
    else
        w.portrait:Hide()
    end
    F.StyleCodexHeading(w.title,theme,theme.ink)
    for _,font in ipairs({w.byline,w.story,w.brand}) do F.Safe(font.SetTextColor,font,unpack(theme.ink)) end
    w.story:SetText(w.storyText:gsub("|","||"))
    local file,size,flags
    if type(w.story.GetFont)=="function" then file,size,flags=w.story:GetFont() end
    if F.IsText(file) and F.IsNumber(size) and type(w.story.SetFont)=="function" then
        w.storyFontSize=w.storyFontSize or size
        for attempt=w.storyFontSize,3,-1 do
            local ok,result=pcall(w.story.SetFont,w.story,file,attempt,flags)
            if not ok or result==false then break end
            if w.story:GetStringHeight()<=220 then break end
        end
    end
    w.brand:SetText("Forever Codex  |  Campfire Tales")
end

local function create()
    local w=CreateFrame("Frame","ForeverCodexIllustratedTale",UIParent,"BasicFrameTemplateWithInset")
    w:SetSize(720,550)
    w.TitleText:SetText("Campfire Tales - Illustrated card")
    F.HideNativeCodexInset(w)
    F.RegisterWindow("illustratedTale",w,720,550)
    tinsert(UISpecialFrames,"ForeverCodexIllustratedTale")
    local function texture(layer,x,y,width,height,sub)
        local t=w:CreateTexture(nil,layer,nil,sub)
        t:SetPoint("TOPLEFT",x,y); t:SetSize(width,height)
        return t
    end
    w.cover=texture("BACKGROUND",6,-26,708,518,1)
    w.paper=texture("ARTWORK",18,-42,684,380,-3)
    w.edges={}
    for _,edge in ipairs({{21,-45,678,2},{21,-417,678,2},{21,-45,2,374},{697,-45,2,374}}) do
        local border=texture("ARTWORK",edge[1],edge[2],edge[3],edge[4],-1)
        w.edges[#w.edges+1]=border
    end
    local grain=texture("ARTWORK",18,-42,684,380,-2)
    grain:SetTexture(media.."TaleGrain"); grain:SetTexCoord(0,1,0,1)
    w.ornaments=F.IllustrateTale(w)
    local function label(value,font,width,x,y)
        local t=w:CreateFontString(nil,"OVERLAY",font)
        t:SetPoint("TOPLEFT",x,y); t:SetWidth(width); t:SetJustifyH("LEFT"); t:SetText(value)
        return t
    end
    w.title=label("","GameFontNormalLarge",500,106,-68)
    w.byline=label("","GameFontHighlightSmall",500,106,-122)
    w.story=label("","GameFontHighlight",500,106,-159)
    w.brand=label("","GameFontHighlightSmall",515,106,-393)
    w.vignette=texture("ARTWORK",29,-99,70,86,-1)
    w.portrait=texture("ARTWORK",34,-111,60,60)
    local controls=CreateFrame("Frame",nil,w)
    controls:SetAllPoints(w)
    w.controls=controls
    local function button(value,x,width,action)
        local b=F.CreateTextButton(controls)
        b:SetSize(width,F.UI.buttonHeight); b:SetPoint("TOPLEFT",x,-433)
        b:SetText(value); b:SetScript("OnClick",action)
        return b
    end
    button("Select caption",20,145,function() w.caption:SetText(caption(w.tale,w.hashtags)); w.caption:SetFocus(); w.caption:HighlightText() end)
    button("Toggle hashtags",180,145,function()
        w.hashtags=not w.hashtags; w.caption:SetText(caption(w.tale,w.hashtags))
    end)
    button("Take WoW screenshot",340,145,function()
        if type(Screenshot)~="function" or not C_Timer or type(C_Timer.After)~="function" then
            F.Message("Use your WoW screenshot key to capture this page.")
            return
        end
        if not w:IsShown() or F.Safe(InCombatLockdown) then return end
        w.caption:ClearFocus(); controls:Hide()
        C_Timer.After(.2,function()
            if w:IsShown() and not F.Safe(InCombatLockdown) then F.Safe(Screenshot) end
            C_Timer.After(.5,function() controls:Show() end)
        end)
    end)
    button("Back to story",552,137,function() F.OpenTales(w.tale.id) end)
    w.caption=CreateFrame("EditBox",nil,controls,"InputBoxTemplate")
    w.caption:SetSize(663,24); w.caption:SetPoint("TOPLEFT",24,-468); w.caption:SetAutoFocus(false)
    w.caption:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    local export=button("Prepare PNG export",22,140,function()
        local function quote(value)
            return '"'..value:gsub('[%z\1-\31\\"]',function(char)
                return string.format("\\u%04x",char:byte())
            end)..'"'
        end
        local data='{"title":'..quote(w.tale.title or "Campfire Tale")..',"identity":'..quote(w.identity)
            ..',"story":'..quote(w.storyText)..',"theme":'..quote(F.GetCodexTheme().name)
            ..',"caption":'..quote(caption(w.tale,w.hashtags))..'}'
        w.caption:SetText(data); w.caption:SetFocus(); w.caption:HighlightText()
    end)
    export:ClearAllPoints(); export:SetPoint("TOPLEFT",22,-505)
    local hint=controls:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT",173,-501); hint:SetWidth(510); hint:SetJustifyH("LEFT")
    hint:SetText("Card-only PNG: press Ctrl+C after selecting the data, then paste it into CampfireCardExporter.html. No posting required.")
    w:SetScript("OnHide",function() w.caption:ClearFocus(); F.ManagedHidden("illustratedTale") end)
    w:Hide()
    return w
end

function F.RefreshIllustratedTaleTheme()
    if window and window:IsShown() and window.tale then render(window) end
end

function F.OpenIllustratedTale(tale)
    if F.Safe(InCombatLockdown) or type(tale)~="table" then return end
    if not F.IsText(tale.text) or not tale.text:find("%S") then return end
    if not window then window=create() end
    local w=window
    w.tale,w.storyText,w.hashtags=tale,tale.text,true
    w.caption:SetText(caption(tale,w.hashtags))
    w.controls:Show()
    render(w)
    F.ShowManaged("illustratedTale")
end
