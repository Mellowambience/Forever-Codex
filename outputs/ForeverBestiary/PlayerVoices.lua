local _, F = ...
local window, wrapped, owner
local profiles = {
    {"Original",0,0},
    {"Storyteller",-1,-2},
    {"Grave",-3,-2},
    {"Bright",2,1},
}

local function service()
    local addon = SpokenPlayers
    if type(addon)=="table" and type(addon.db)=="table" and type(addon.Voices)=="table"
        and type(addon.Voices.ForSpeaker)=="function" and type(addon.Voices.ByID)=="function"
        and type(addon.IsMe)=="function" then return addon end
end

function F.InstallPlayerVoiceProfiles()
    local addon=service()
    if not addon or (owner==addon and addon.Voices.ForSpeaker==wrapped) then return end
    local original=addon.Voices.ForSpeaker
    wrapped=function(speaker,kind,roster,automatic)
        local id,pitch,pace=original(speaker,kind,roster,automatic)
        if not F.db or F.safeMode or not addon.db.shaping or not F.IsNumber(id)
            or kind=="lead" or kind=="warning" or type(speaker)~="table" then
            return id,pitch,pace
        end
        local key=F.Safe(addon.IsMe,speaker)==true and "ownVoiceProfile" or "otherVoiceProfile"
        local profile=profiles[F.db.settings[key] or 1]
        if not profile or profile==profiles[1] then return id,pitch,pace end
        local voice=F.Safe(addon.Voices.ByID,id)
        if type(voice)~="table" or voice.model then return id,pitch,pace end
        pitch=F.IsNumber(pitch) and pitch or 0
        pace=F.IsNumber(pace) and pace or 0
        return id,math.max(-10,math.min(10,pitch+profile[2])),math.max(-10,math.min(10,pace+profile[3]))
    end
    owner=addon
    addon.Voices.ForSpeaker=wrapped
end

function F.OpenPlayerVoices()
    if not F.db or F.Safe(InCombatLockdown) then return end
    F.InstallPlayerVoiceProfiles()
    if not window then
        local w=F.CreateProfessionPanel("playerVoices","ForeverCodexPlayerVoices","Forever Codex - Player Voices",560,338,true)
        window=w
        local U,P=F.UI,F.UI.pad
        local function label(value,y,role)
            local t=w:CreateFontString(nil,"OVERLAY",F.UI.font.body)
            t:SetPoint("TOPLEFT",P,y); t:SetWidth(560-2*P-5); t:SetJustifyH("LEFT"); t:SetText(value)
            return w.TintText(t,role)
        end
        local function button(title,x,y,width,fn)
            local b=F.CreateTextButton(w)
            b:SetPoint("TOPLEFT",x,y); b:SetSize(width,F.UI.buttonHeight); b:SetText(title); b:SetScript("OnClick",fn)
            return b
        end
        local function draw()
            local addon=service()
            for i,key in ipairs({"ownVoiceProfile","otherVoiceProfile"}) do
                local index=F.db.settings[key] or 1
                w[i]:SetText((i==1 and "My character: " or "Other players: ")..profiles[index][1])
                if addon and not F.readOnly and not F.safeMode then w[i]:Enable() else w[i]:Disable() end
            end
            w.self:SetText(addon and addon.db.self and "My lines: On" or "My lines: Off")
            if addon then w.self:Enable(); w.preview:Enable() else w.self:Disable(); w.preview:Disable() end
            local count=addon and F.Safe(addon.Voices.SpokenCount)
            local speaker=addon and F.Safe(addon.Me)
            local voiceID=speaker and F.Safe(addon.Voices.ForSpeaker,speaker,"party")
            local voice=F.IsNumber(voiceID) and F.Safe(addon.Voices.ByID,voiceID)
            local backend=type(voice)=="table" and (voice.model and "Spoken voice model" or "Windows voice") or "unavailable"
            local voiceName=type(voice)=="table" and F.IsText(voice.name) and (" ("..voice.name..")") or ""
            w.narrator:SetText(not addon and "Spoken Players is unavailable."
                or ("My narrator: "..backend..voiceName))
            if addon and F.IsNumber(count) and count==0 then
                w.pack:SetText("No Spoken models detected. Open Voicepack setup to get race voices.")
            elseif addon and F.IsNumber(count) and count>0 and backend=="Windows voice" then
                w.pack:SetText("Spoken models are available. Check your race voice and overrides in Spoken Players settings.")
            else
                w.pack:SetText("")
            end
            w.status:SetText(not addon and "Enable Spoken Players to use these controls."
                or F.safeMode and "Codex voice presets are inactive in safe mode."
                or not addon.db.shaping and "Enable Windows voice shaping in Spoken Players to hear the presets."
                or "Presets shape Windows voices. Spoken voice packs keep their original voice.")
        end
        for i,key in ipairs({"ownVoiceProfile","otherVoiceProfile"}) do
            local setting=key
            w[i]=button("",P+(i-1)*260,-(U.top+6),250,function()
                F.db.settings[setting]=(F.db.settings[setting] or 1)%#profiles+1
                draw()
            end)
        end
        w.self=button("",P,-(U.top+47),160,function()
            local addon=service()
            if addon then addon.db.self=not addon.db.self; draw() end
        end)
        w.preview=button("Preview my voice",P+170,-(U.top+47),160,function()
            local fn=SlashCmdList and SlashCmdList.SPOKENPLAYERS
            if type(fn)=="function" then fn("say Keep your voice low. The road is listening.") end
        end)
        button("Spoken Players settings",P,-(338-U.bottom),200,function()
            local fn=SlashCmdList and SlashCmdList.SPOKENPLAYERS
            if type(fn)=="function" then F.CloseManaged("playerVoices"); fn("settings") end
        end)
        button("Companions",560-P-125,-(338-U.bottom),125,F.OpenCompanions)
        label("Click a preset to cycle through Original, Storyteller, Grave, and Bright.",-(U.top+95),"muted")
        w.status=label("",-(U.top+132),"muted")
        w.narrator=label("",-(U.top+166),"accent")
        w.pack=label("",-(U.top+196),"muted")
        button("Voicepack setup",P+210,-(338-U.bottom),160,function()
            local fn=SlashCmdList and SlashCmdList.SPOKENPLAYERS
            if type(fn)=="function" then fn("voicepack") else F.Message("Enable Spoken Players first.") end
        end)
        w.draw=draw
        w:SetScript("OnHide",function() w.stopCodexDrag(); F.ManagedHidden("playerVoices") end)
    end
    window.draw()
    F.ShowManaged("playerVoices")
end
