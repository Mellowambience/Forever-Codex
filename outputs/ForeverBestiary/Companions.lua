local _, F = ...
local window

local actions = {
    fishing={"FOREVERFISHING",""},
    spoken={"SPOKEN","settings"},
}

local function handler(key)
    local action=actions[key]
    return action and SlashCmdList and SlashCmdList[action[1]]
end

function F.OpenCompanion(key)
    if F.Safe(InCombatLockdown) then return end
    local launch=handler(key)
    if type(launch)~="function" then
        F.Message("This companion is unavailable. Check your WoW AddOns list.")
        return
    end
    if F.activeWindow then F.CloseManaged(F.activeWindow) end
    local ok,err=pcall(launch,actions[key][2])
    if not ok then
        F.Message("The companion could not open.")
        F.SupportCall("Companion: "..key,function() error(err) end)
        F.OpenCompanions()
    end
end

local entries={
    {"Forever Fishing","Fishing sessions, catch journal and gear.", "Fishing", "fishing"},
    {"Auctionator","Dated quotes feed Codex pricing when available. Compare them in Gold Planner.", "Gold Planner"},
    {"Spoken","Voice narration for quests and lore, with controls in Spoken.", "Audio settings", "spoken"},
}

function F.OpenCompanions()
    if not F.db or F.Safe(InCombatLockdown) then return end
    if not window then
        local w=F.CreateProfessionPanel("companions","ForeverCodexCompanions","Forever Codex - Companions",610,435,true)
        window=w
        local U,P=F.UI,F.UI.pad
        local function label(value,x,y,width,font,role)
            local obj=w:CreateFontString(nil,"OVERLAY",font)
            w.TintText(obj,role)
            obj:SetPoint("TOPLEFT",x,y)
            obj:SetWidth(width)
            obj:SetJustifyH("LEFT")
            obj:SetText(value)
            return obj
        end
        local function button(title,x,y,action)
            local b=F.CreateTextButton(w)
            b:SetPoint("TOPLEFT",x,y)
            b:SetSize(132,F.UI.buttonHeight)
            b:SetText(title)
            b:SetScript("OnClick",action)
            return b
        end
        label("These addons are optional. Forever Codex works on its own.",P,-(U.top+4),610-2*P-5,F.UI.font.body,"body")
        w.rows={}
        for index,entry in ipairs(entries) do
            local y=-(U.top+43)-(index-1)*61
            local key=entry[4]
            local row={}
            row.heading=label(entry[1],P,y,420,"GameFontNormal","heading")
            label(entry[2],P,y-18,420,F.UI.font.small,"muted")
            row.control=button(entry[3],610-P-132,y-2,function()
                if key then F.OpenCompanion(key) else F.OpenGoldPlanner() end
            end)
            w.rows[index]=row
        end
        button(F.BACK_TO_TODAY,P,-(435-U.bottom),F.OpenToday)
        button("Player Voices",P+142,-(435-U.bottom),function() F.OpenPlayerVoices() end)
        w:SetScript("OnHide",function() w.stopCodexDrag(); F.ManagedHidden("companions") end)
    end
    for index,entry in ipairs(entries) do
        local row=window.rows[index]
        local key=entry[4]
        if key and type(handler(key))~="function" then
            row.heading:SetText(entry[1].." (unavailable)")
            row.control:Disable()
        else
            row.heading:SetText(entry[1])
            row.control:Enable()
        end
        F.StyleCodexHeading(row.heading,F.GetCodexTheme())
    end
    F.ShowManaged("companions")
end
