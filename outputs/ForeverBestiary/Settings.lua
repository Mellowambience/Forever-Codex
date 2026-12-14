local _, F = ...
local window

-- Display settings for every Codex window. Values live in ForeverBestiaryDB.settings
-- (uiScale, bgOpacity, theme, hideMinimap, notify) and are clamped by F.NormalizeSetting.
function F.SetSetting(key,value)
    if not F.db or not F.db.settings then return end
    local normalized=F.NormalizeSetting(key,value)
    if normalized==nil then return end
    if F.readOnly then
        F.Message("Settings are read-only until you update the addon.")
        return F.GetSetting(key)
    end
    F.db.settings[key]=normalized
    F.ApplyDisplaySettings()
    if window and window.refresh then window.refresh() end
    return normalized
end

local function percent(value) return string.format("%d%%",math.floor(value*100+.5)) end

local function stepper(w,key,title,hint,y)
    local rule=F.SettingRules[key]
    F.Label(w,"label",title,F.UI.pad,y,150)
    local value=F.Label(w,"body","",F.UI.pad+190,y-2,60)
    F.Safe(value.SetJustifyH,value,"CENTER")
    local minus=F.Button(w,"-",F.UI.pad+156,y+5,30,function() F.SetSetting(key,F.GetSetting(key)-rule.step) end)
    local plus=F.Button(w,"+",F.UI.pad+254,y+5,30,function() F.SetSetting(key,F.GetSetting(key)+rule.step) end)
    F.Button(w,"Reset",F.UI.pad+292,y+5,68,function() F.SetSetting(key,rule.default) end)
    F.Label(w,"hint",hint,F.UI.pad,y-20,360)
    return function()
        local current=F.GetSetting(key)
        value:SetText(percent(current))
        if current<=rule.min+1e-6 then minus:Disable() else minus:Enable() end
        if current>=rule.max-1e-6 then plus:Disable() else plus:Enable() end
    end
end

function F.OpenSettings()
    if not F.db or F.Safe(InCombatLockdown) then return end
    if not window then
        local w=F.CreateProfessionPanel("settings","ForeverCodexSettings","Forever Codex - Settings",420,392,true)
        window=w
        w.heading=F.Label(w,"heading","Display",F.UI.pad,-38,380)
        local refreshers={
            stepper(w,"uiScale","Window scale","Size of every Codex window (80% to 130%).",-72),
            stepper(w,"bgOpacity","Background opacity","Page art behind the text (40% to 100%). Text stays solid.",-122),
        }
        F.Label(w,"label","Theme",F.UI.pad,-176,150)
        w.themeButton=F.CodexThemeButton(w,F.UI.pad+156,-170,204)
        F.Label(w,"label","Minimap button",F.UI.pad,-208,150)
        w.minimap=F.Button(w,"",F.UI.pad+156,-202,204,function()
            if F.readOnly then F.Message("Settings are read-only until you update the addon."); return end
            F.db.settings.hideMinimap=not F.db.settings.hideMinimap; F.UpdateMinimap(); w.refresh()
        end)
        F.Label(w,"label","Discovery messages",F.UI.pad,-240,150)
        w.notify=F.Button(w,"",F.UI.pad+156,-234,204,function()
            if F.readOnly then F.Message("Settings are read-only until you update the addon."); return end
            F.db.settings.notify=not F.db.settings.notify; w.refresh()
        end)
        F.Label(w,"label","What's New popup",F.UI.pad,-272,150)
        w.news=F.Button(w,"",F.UI.pad+156,-266,204,function()
            if F.readOnly then F.Message("Settings are read-only until you update the addon."); return end
            F.SetNewsAutoPopup(not F.NewsAutoPopupEnabled()); w.refresh()
        end)
        F.SetTooltip(w.news,"Open the What's New panel by itself once after an update. /codex news opens it any time.")
        F.Label(w,"hint","Toggle the Codex with a key: Options > Keybindings > AddOns > 'Open or close Forever Codex'. Or type /fbc toggle. Esc closes any Codex window.",F.UI.pad,-308,380)
        function w.refresh()
            for _,refresh in ipairs(refreshers) do refresh() end
            w.minimap:SetText(F.db.settings.hideMinimap and "Hidden (click to show)" or "Shown (click to hide)")
            w.notify:SetText(F.db.settings.notify and "On (click to turn off)" or "Off (click to turn on)")
            w.news:SetText(F.NewsAutoPopupEnabled() and "On (click to turn off)" or "Off (click to turn on)")
            w.themeButton:SetChoice(F.GetCodexTheme().name)
        end
        w:SetScript("OnHide",function() w.stopCodexDrag(); F.ManagedHidden("settings") end)
    end
    window.refresh()
    F.ShowManaged("settings")
end
