local _, F = ...
local windows={}
local createMinimizeButton, applyMinimized, hideForMinimize, placeMinimizeButton
local createTitleNav, applyBackgroundOpacity
-- Player display settings: bounds, step and default. Values outside are clamped on load.
local settingRules={
    uiScale={min=.8,max=1.3,step=.05,default=1},
    bgOpacity={min=.4,max=1,step=.05,default=1},
}
F.SettingRules=settingRules
function F.NormalizeSetting(key,value)
    local rule=settingRules[key]
    if not rule then return end
    if not F.IsNumber(value) then return rule.default end
    value=math.max(rule.min,math.min(rule.max,value))
    return tonumber(string.format("%.2f",math.floor(value/rule.step+.5)*rule.step))
end
function F.GetSetting(key)
    local settings=F.db and F.db.settings
    return F.NormalizeSetting(key,settings and settings[key])
end
local function userScale() return F.GetSetting("uiScale") or 1 end
local nativeNames={"AuctionHouseFrame","AuctionFrame","TradeSkillFrame","CraftFrame","ProfessionsFrame","MerchantFrame","CharacterFrame","SpellBookFrame","PlayerSpellsFrame","QuestLogFrame","QuestMapFrame","WorldMapFrame","BankFrame","BankPanel","MailFrame","FriendsFrame","GossipFrame","QuestFrame","DressUpFrame","ItemRefTooltip","ContainerFrameCombinedBags"}
local function shown(frame) return frame and F.Safe(frame.IsShown,frame)==true end
local function overlaps(a,b) return a.x<b.x+b.w and b.x<a.x+a.w and a.y<b.y+b.h and b.y<a.y+a.h end
F.RectsOverlap=overlaps
-- Find a readable placement in the remaining screen area. Native frames are never moved.
function F.PlanWindow(width,height,frameWidth,frameHeight,obstacles,preferred)
    local margin,gap=16,12
    local free={{x=margin,y=margin,w=width-2*margin,h=height-2*margin}}
    for _,o in ipairs(obstacles or {}) do
        local block={x=o.x-gap,y=o.y-gap,w=o.w+2*gap,h=o.h+2*gap}; local nextFree={}
        for _,r in ipairs(free) do
            if not overlaps(r,block) then nextFree[#nextFree+1]=r else
                local left,right=math.max(r.x,block.x),math.min(r.x+r.w,block.x+block.w)
                local bottom,top=math.max(r.y,block.y),math.min(r.y+r.h,block.y+block.h)
                local pieces={{x=r.x,y=r.y,w=left-r.x,h=r.h},{x=right,y=r.y,w=r.x+r.w-right,h=r.h},{x=r.x,y=r.y,w=r.w,h=bottom-r.y},{x=r.x,y=top,w=r.w,h=r.y+r.h-top}}
                for _,p in ipairs(pieces) do if p.w>1 and p.h>1 then nextFree[#nextFree+1]=p end end
            end
        end
        -- Remove contained rectangles to keep crowded inventories bounded.
        free={}
        for i,r in ipairs(nextFree) do
            local contained=false
            for j,p in ipairs(nextFree) do if i~=j and r.x>=p.x and r.y>=p.y and r.x+r.w<=p.x+p.w and r.y+r.h<=p.y+p.h and (r.w*r.h<p.w*p.h or i>j) then contained=true; break end end
            if not contained then free[#free+1]=r end
        end
    end
    local best,score
    for _,r in ipairs(free) do
        local scale=math.min(1,r.w/frameWidth,r.h/frameHeight)
        -- A smaller screen may need scaling, but occupied screens should not force tiny text.
        local minimum=math.min(.82,(width-32)/frameWidth,(height-32)/frameHeight)
        if scale>=minimum and scale>0 then
            local w,h=frameWidth*scale,frameHeight*scale
            local cx=preferred and preferred.x or width/2; local cy=preferred and preferred.y or height/2
            local x=math.max(r.x,math.min(r.x+r.w-w,cx-w/2)); local y=math.max(r.y,math.min(r.y+r.h-h,cy-h/2))
            local value=scale*100000-((x+w/2-cx)^2+(y+h/2-cy)^2)/math.max(1,width*height)*100
            if not score or value>score then best={x=x,y=y,w=w,h=h,scale=scale}; score=value end
        end
    end
    return best
end
function F.FrameRect(frame)
    if not shown(frame) then return end
    local left=F.Safe(frame.GetLeft,frame); local right=F.Safe(frame.GetRight,frame)
    local top=F.Safe(frame.GetTop,frame); local bottom=F.Safe(frame.GetBottom,frame)
    local scale=F.Safe(frame.GetEffectiveScale,frame); local root=F.Safe(UIParent.GetEffectiveScale,UIParent)
    if not F.IsNumber(left) or not F.IsNumber(right) or not F.IsNumber(top) or not F.IsNumber(bottom) or not F.IsNumber(scale) or not F.IsNumber(root) or scale<=0 or root<=0 then return end
    local ratio=scale/root
    if right>left and top>bottom then return {x=left*ratio,y=bottom*ratio,w=(right-left)*ratio,h=(top-bottom)*ratio} end
end
local function obstacles()
    local rects,seen={},{}
    local function add(frame)
        if not frame or seen[frame] then return end; seen[frame]=true
        local r=F.FrameRect(frame); if r then rects[#rects+1]=r end
    end
    for _,name in ipairs(nativeNames) do add(_G[name]) end
    for i=1,13 do add(_G["ContainerFrame"..i]) end
    return rects
end
function F.RegisterWindow(name,frame,width,height)
    local entry={frame=frame,width=width,height=height}
    windows[name]=entry
    frame:SetFrameStrata("MEDIUM"); frame:SetClampedToScreen(true)
    createMinimizeButton(frame)
    createTitleNav(name,frame)
    applyMinimized(entry,F.CodexMinimized())
end
local function screenSize()
    local width,height=F.Safe(UIParent.GetWidth,UIParent),F.Safe(UIParent.GetHeight,UIParent)
    if F.IsNumber(width) and F.IsNumber(height) and width>32 and height>32 then return width,height end
end
local function manualSignature(name,width,height)
    return name..":"..width..":"..height..":manual"
end
function F.SaveWindowPosition(name)
    local entry=windows[name]
    local rect=entry and F.FrameRect(entry.frame)
    local width,height=screenSize()
    if not rect or not width then return end
    -- Measure from the top edge with the full registered height, so a drag while
    -- the window is collapsed to its title bar restores the same expanded spot.
    -- The collapsed bar is narrower than the window, so use the frame's own scale.
    local frameScale=F.Safe(entry.frame.GetScale,entry.frame)
    if not F.IsNumber(frameScale) or frameScale<=0 then frameScale=rect.w/entry.width end
    -- Store the fit scale without the player's window-scale setting, which is applied on top.
    local scale=frameScale/userScale()
    local centerY=rect.y+rect.h-entry.height*frameScale/2
    local fullWidth=entry.width*frameScale
    local position={x=rect.x+fullWidth/2-width/2,y=centerY-height/2,scale=scale}
    if name=="journal" and not F.readOnly then
        F.db.settings.position=position
    else
        entry.manualPosition=position
    end
    -- Keep the native drag result and skip docking at the next layout tick.
    if F.activeWindow==name then F.layoutSignature=manualSignature(name,width,height)..":"..userScale() end
end
function F.ResetWindowPosition(name)
    local entry=windows[name]
    if entry then entry.manualPosition=nil end
    if name=="journal" then F.db.settings.position=nil end
    if F.activeWindow==name then F.LayoutWindows(true) end
end
local function planManualWindow(width,height,entry,position)
    local scale=math.min(position.scale or 1,width/entry.width,height/entry.height)
    local w,h=entry.width*scale,entry.height*scale
    local x=math.max(0,math.min(width-w,(width-w)/2+position.x))
    local y=math.max(0,math.min(height-h,(height-h)/2+position.y))
    return {x=x,y=y,scale=scale}
end
function F.ManagedHidden(name)
    if F.switchingWindows or F.activeWindow~=name then return end
    F.activeWindow=nil; F.layoutSignature=nil
    if name=="viewer" and F.window and not F.Safe(InCombatLockdown) then
        if F.ShowManaged("journal") then F.Render() end
    end
end
function F.LayoutWindows(force)
    local entry=windows[F.activeWindow]; if not entry then return end
    if F.Safe(InCombatLockdown) then F.CloseForCombat(); return end
    if entry.frame.codexDragging then return end
    local width,height=screenSize()
    if not width then return end
    local position=entry.manualPosition
    if F.activeWindow=="journal" then
        position=(F.readOnly and position) or F.db.settings.position
    end
    local occupied,signature
    if position then
        signature=manualSignature(F.activeWindow,width,height)..":"..userScale()
    else
        occupied=obstacles()
        signature=F.activeWindow..":"..width..":"..height..":"..userScale()
        for _,r in ipairs(occupied) do signature=signature..string.format(":%.1f,%.1f,%.1f,%.1f",r.x,r.y,r.w,r.h) end
    end
    if not force and F.layoutSignature==signature then return end
    F.layoutSignature=signature; F.HideDropdowns()
    local preferred
    if not position and F.activeWindow=="seller" and F.auctionOpen then
        local ah=F.FrameRect(AuctionHouseFrame) or F.FrameRect(AuctionFrame)
        if ah then preferred={x=ah.x+ah.w+12+entry.width/2,y=ah.y+ah.h-entry.height/2} end
    end
    -- Plan with the player's window scale applied, then fold it into the frame scale.
    local us=userScale()
    local sized={width=entry.width*us,height=entry.height*us}
    local plan=position and planManualWindow(width,height,sized,position)
        or F.PlanWindow(width,height,sized.width,sized.height,occupied,preferred)
    F.switchingWindows=true
    if plan then
        local frameScale=plan.scale*us
        entry.frame:SetScale(frameScale); entry.frame:ClearAllPoints()
        entry.frame:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",plan.x/frameScale,plan.y/frameScale+entry.height)
        entry.frame:Show(); entry.suspended=nil
    else
        F.layoutSuspending=true; entry.frame:Hide(); F.layoutSuspending=nil
        if not entry.suspended then F.Message("Bestiary tucked away while other windows fill the screen. It returns when there is room.") end
        entry.suspended=true
    end
    F.switchingWindows=nil
end
function F.ShowManaged(name)
    if not windows[name] then return false end
    if F.Safe(InCombatLockdown) then
        F.Message("Open this Codex window after combat.")
        return false
    end
    F.switchingWindows=true; F.HideDropdowns()
    if name~="viewer" and F.RestoreJournalModel then F.RestoreJournalModel() end
    for other,entry in pairs(windows) do if other~=name then entry.frame:Hide() end end
    F.switchingWindows=nil; F.activeWindow=name; F.LayoutWindows(true)
    applyMinimized(windows[name],F.CodexMinimized())
    applyBackgroundOpacity(windows[name])
    return true
end
function F.CloseManaged(name)
    local entry=windows[name]; if not entry then return end
    if F.activeWindow==name then F.activeWindow=nil end
    F.switchingWindows=true; entry.frame:Hide(); F.switchingWindows=nil; F.HideDropdowns(); F.layoutSignature=nil
end
function F.CloseForCombat()
    -- Clear the requested window first so hide callbacks cannot reopen the journal
    -- and the layout watcher cannot restore a suspended panel.
    F.activeWindow=nil
    F.layoutSignature=nil
    F.switchingWindows=true
    F.HideDropdowns()
    for _,entry in pairs(windows) do
        entry.suspended=nil
        if shown(entry.frame) then F.Safe(entry.frame.Hide,entry.frame) end
    end
    F.switchingWindows=nil
end
function F.StartWindowLayout()
    if F.layoutWatcher then return end
    local watcher=CreateFrame("Frame"); F.layoutWatcher=watcher; local elapsed=0
    watcher:SetScript("OnUpdate",function(_,dt)
        if not F.activeWindow then return end
        elapsed=elapsed+dt; if elapsed<.25 then return end; elapsed=0
        -- Do not interrupt title-bar dragging with automatic placement.
        if F.Safe(IsMouseButtonDown,"LeftButton") then return end
        F.LayoutWindows()
    end)
end

-- Minimize: collapse a managed Codex window to its native title bar and back.
-- Uses only long-standing frame calls (SetHeight, GetChildren, GetRegions, Show/Hide)
-- and a drawn minus/plus glyph, so no Forever-only template or atlas is required.
local TITLE_BAR_HEIGHT=26
local GLYPH_STROKE=2
-- The native close button is 28 px on Forever and overhangs the top-right corner.
local CLOSE_RESERVE=30
local MINIMIZE_SIZE=20
local function listOf(object,method)
    if type(object[method])~="function" then return {} end
    local ok,items=pcall(function() return {object[method](object)} end)
    return ok and items or {}
end
local function isShown(object) return F.Safe(object.IsShown,object)~=false end
function F.CodexMinimized()
    local settings=F.db and F.db.settings
    return settings~=nil and settings.minimized==true
end
local function windowFor(frame)
    for _,entry in pairs(windows) do if entry.frame==frame then return entry end end
end
-- GetLeft/GetTop and SetPoint offsets share the moving frame's own coordinate space,
-- so the raw values pin the top-left corner without any scale conversion.
local function screenTopLeft(frame)
    local left,top=F.Safe(frame.GetLeft,frame),F.Safe(frame.GetTop,frame)
    if not (F.IsNumber(left) and F.IsNumber(top)) then return end
    return left,top
end
local function pinTopLeft(frame,x,y)
    if not x then return end
    frame:ClearAllPoints(); frame:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x,y)
end
local function keepChild(frame,child)
    return child==frame.codexMinimizeButton or child==frame.CloseButton or child.codexTitleControl==true
end
-- Only the flat title-bar strip stays. The corner pieces of BasicFrameTemplate
-- (TopLeftCorner/TopRightCorner, 33 px tall) reach about 6-7 px below a 26 px bar and
-- look like dangling brackets, so they are hidden while collapsed too.
local titleArt={"TitleBg","TopBorder"}
local function keepRegion(frame,region)
    if region==frame.TitleText then return true end
    for _,key in ipairs(titleArt) do if region==frame[key] then return true end end
    return false
end
local function watchOnShow(object,owner)
    -- HookScript keeps any existing OnShow handler (some chapters refresh themselves there).
    if type(object)~="table" or object.codexMinimizeOnShowHook or type(object.HookScript)~="function" then return end
    object.codexMinimizeOnShowHook=true
    object:HookScript("OnShow",function()
        local entry=windowFor(owner)
        if entry and owner.codexMinimized then hideForMinimize(entry) end
    end)
end
-- Restore re-shows only the body objects that were visible when the window was first
-- collapsed, so panels the addon itself keeps hidden (collapsed rules, empty states) stay hidden.
hideForMinimize = function(entry)
    if not entry then return end
    local frame=entry.frame
    local hidden=entry.minimizeHidden
    if not hidden then
        hidden={children={},regions={},known={},wasVisible={}}
        entry.minimizeHidden=hidden
    end
    watchOnShow(frame,frame)
    local function take(object,kind)
        if not hidden.known[object] then
            hidden.known[object]=true
            hidden[kind][#hidden[kind]+1]=object
            hidden.wasVisible[object]=isShown(object)
        end
        if isShown(object) then F.Safe(object.Hide,object) end
        watchOnShow(object,frame)
    end
    for _,child in ipairs(listOf(frame,"GetChildren")) do
        if not keepChild(frame,child) and (hidden.known[child] or isShown(child)) then take(child,"children") end
    end
    for _,region in ipairs(listOf(frame,"GetRegions")) do
        if not keepRegion(frame,region) and (hidden.known[region] or isShown(region)) then take(region,"regions") end
    end
end
local function restoreFromMinimize(entry)
    local hidden=entry.minimizeHidden
    entry.minimizeHidden=nil
    if not hidden then return end
    for _,kind in ipairs({"children","regions"}) do
        for _,object in ipairs(hidden[kind]) do
            if hidden.wasVisible[object] then F.Safe(object.Show,object) end
        end
    end
end
local function styleMinimizeButton(frame)
    local button=frame.codexMinimizeButton
    if not button then return end
    local theme=F.GetCodexTheme and F.GetCodexTheme()
    local accent=theme and theme.accent or {1,.82,.4}
    for _,part in ipairs(button.glyphParts) do F.Safe(part.SetColorTexture,part,accent[1],accent[2],accent[3],1) end
    if frame.codexMinimized then button.glyphVertical:Show() else button.glyphVertical:Hide() end
    button.tooltip=frame.codexMinimized and "Restore the Codex window" or "Minimize to the title bar"
end
local COLLAPSED_MIN_WIDTH=260
local COLLAPSED_MAX_WIDTH=420
local function collapsedWidth(frame,entry)
    local title=frame.TitleText
    local textWidth=title and F.Safe(title.GetStringWidth,title)
    if not F.IsNumber(textWidth) or textWidth<=0 then textWidth=140 end
    -- Left padding, title, gap, minimize button, close button and right padding.
    local wanted=18+textWidth+24+MINIMIZE_SIZE+CLOSE_RESERVE+8
    wanted=math.max(COLLAPSED_MIN_WIDTH,math.min(COLLAPSED_MAX_WIDTH,wanted))
    return math.min(entry.width,wanted)
end
local function rememberPoints(region)
    if type(region)~="table" or type(region.GetNumPoints)~="function" or type(region.GetPoint)~="function" then return end
    if region.codexSavedPoints then return end
    local count=F.Safe(region.GetNumPoints,region)
    if not F.IsNumber(count) or count<1 then return end
    local points={}
    for i=1,count do
        local ok,point,relativeTo,relativePoint,x,y=pcall(region.GetPoint,region,i)
        if ok and point then points[#points+1]={point,relativeTo,relativePoint,x,y} end
    end
    if #points>0 then region.codexSavedPoints=points end
end
local function restorePoints(region)
    local points=type(region)=="table" and region.codexSavedPoints
    if not points then return end
    region.codexSavedPoints=nil
    region:ClearAllPoints()
    for _,p in ipairs(points) do region:SetPoint(p[1],p[2],p[3],p[4],p[5]) end
end
-- The title strip background stops 25 px short of the right edge to leave room for the
-- close-button corner art. With the corner hidden, stretch the strip across the whole bar.
local function stretchTitleArt(frame,collapsed)
    for _,key in ipairs({"TitleBg"}) do
        local region=frame[key]
        if type(region)=="table" then
            if collapsed then
                rememberPoints(region)
                if region.codexSavedPoints then
                    region:ClearAllPoints()
                    region:SetPoint("TOPLEFT",frame,"TOPLEFT",2,-1)
                    region:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",-2,2)
                end
            else
                restorePoints(region)
            end
        end
    end
end
local function placeTitle(frame,collapsed)
    local title=frame.TitleText
    if type(title)~="table" then return end
    if collapsed then
        rememberPoints(title)
        if title.codexSavedPoints then
            title:ClearAllPoints()
            title:SetPoint("LEFT",frame,"TOPLEFT",16,-(TITLE_BAR_HEIGHT/2))
            title:SetPoint("RIGHT",frame,"TOPRIGHT",-(CLOSE_RESERVE+MINIMIZE_SIZE+10),-(TITLE_BAR_HEIGHT/2))
            F.Safe(title.SetJustifyH,title,"LEFT")
        end
    elseif title.codexSavedPoints then
        restorePoints(title)
        F.Safe(title.SetJustifyH,title,"CENTER")
    end
end
function applyMinimized(entry,minimized)
    local frame=entry.frame
    if (frame.codexMinimized==true)==minimized then
        -- Already collapsed: catch body content created or shown since the last pass.
        if minimized then
            hideForMinimize(entry)
            -- Titles are often set after RegisterWindow, so size the bar again.
            frame:SetWidth(collapsedWidth(frame,entry))
        end
        styleMinimizeButton(frame); return
    end
    local x,y=screenTopLeft(frame)
    if minimized then
        F.HideDropdowns()
        watchOnShow(frame,frame)
        hideForMinimize(entry)
        frame.codexMinimized=true
        frame:SetHeight(TITLE_BAR_HEIGHT)
        frame:SetWidth(collapsedWidth(frame,entry))
        stretchTitleArt(frame,true)
        placeTitle(frame,true)
    else
        frame.codexMinimized=nil
        frame:SetHeight(entry.height)
        frame:SetWidth(entry.width)
        stretchTitleArt(frame,false)
        placeTitle(frame,false)
        restoreFromMinimize(entry)
    end
    placeMinimizeButton(frame)
    pinTopLeft(frame,x,y)
    styleMinimizeButton(frame)
end
function F.ApplyCodexMinimized(name)
    if name then
        local entry=windows[name]; if entry then applyMinimized(entry,F.CodexMinimized()) end
        return
    end
    for _,entry in pairs(windows) do applyMinimized(entry,F.CodexMinimized()) end
    if F.RefreshTitleNav then F.RefreshTitleNav() end
end
function F.SetCodexMinimized(value)
    value=value==true
    local settings=F.db and F.db.settings
    if settings and not F.readOnly then settings.minimized=value end
    for _,entry in pairs(windows) do applyMinimized(entry,value) end
    return value
end
function F.ToggleCodexMinimized() return F.SetCodexMinimized(not F.CodexMinimized()) end
local function glyphPart(button,width,height)
    local part=button:CreateTexture(nil,"OVERLAY")
    part:SetSize(width,height); part:SetPoint("CENTER")
    return part
end
-- The native close button (28 px on Forever) overhangs the top-right corner at (0, 3).
-- The minimize button sits just left of it, vertically centred on the 26 px title strip.
function placeMinimizeButton(frame)
    local button=frame.codexMinimizeButton
    if not button then return end
    button:ClearAllPoints()
    -- RIGHT-to-LEFT lines up the centres; the close button sits 3 px above the frame top.
    button:SetPoint("RIGHT",frame,"TOPRIGHT",-(CLOSE_RESERVE+2),-(TITLE_BAR_HEIGHT/2))
end
function createMinimizeButton(frame)
    if frame.codexMinimizeButton then return end
    local button=CreateFrame("Button",nil,frame)
    frame.codexMinimizeButton=button
    button:SetSize(20,20)
    local level=F.Safe(frame.GetFrameLevel,frame)
    if F.IsNumber(level) then button:SetFrameLevel(level+6) end
    button.codexTitleControl=true
    placeMinimizeButton(frame)
    button.background=button:CreateTexture(nil,"BACKGROUND")
    button.background:SetAllPoints(); button.background:SetColorTexture(.04,.03,.03,.55)
    button.highlight=button:CreateTexture(nil,"HIGHLIGHT")
    button.highlight:SetAllPoints(); button.highlight:SetColorTexture(1,1,1,.18)
    -- Minus sign when expanded, plus sign when collapsed; drawn, not a font, so every theme renders it.
    button.glyphHorizontal=glyphPart(button,12,GLYPH_STROKE)
    button.glyphVertical=glyphPart(button,GLYPH_STROKE,12)
    button.glyphParts={button.glyphHorizontal,button.glyphVertical}
    button:SetScript("OnClick",function() F.ToggleCodexMinimized() end)
    button:SetScript("OnEnter",function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self,"ANCHOR_BOTTOM")
        GameTooltip:SetText(self.tooltip or "Minimize to the title bar")
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    styleMinimizeButton(frame)
end

-- Background opacity: scale the alpha of page art (BACKGROUND-layer textures) on the
-- window and its content frames. Text, buttons and the title strip keep full alpha.
local function fadeBackgrounds(object,opacity,depth)
    for _,region in ipairs(listOf(object,"GetRegions")) do
        local layer=F.Safe(region.GetDrawLayer,region)
        -- The native title strip stays solid so the collapsed bar and window title read clearly.
        if layer=="BACKGROUND" and region~=object.TitleBg and type(region.SetAlpha)=="function" then
            if region.codexBaseAlpha==nil then
                local alpha=F.Safe(region.GetAlpha,region)
                region.codexBaseAlpha=F.IsNumber(alpha) and alpha or 1
            end
            F.Safe(region.SetAlpha,region,region.codexBaseAlpha*opacity)
        end
    end
    if depth>=3 then return end
    for _,child in ipairs(listOf(object,"GetChildren")) do
        if not child.codexTitleControl then fadeBackgrounds(child,opacity,depth+1) end
    end
end
function applyBackgroundOpacity(entry)
    if not entry then return end
    fadeBackgrounds(entry.frame,F.GetSetting("bgOpacity") or 1,0)
end
function F.ApplyDisplaySettings()
    for _,entry in pairs(windows) do applyBackgroundOpacity(entry) end
    if F.activeWindow then F.LayoutWindows(true) end
end

-- Consistent chapter navigation: the same small button at the left of every title strip.
-- Chapters get "Today" (back to the hub); Today's Page gets "Settings".
local NAV_WIDTH,NAV_HEIGHT=64,18
local function styleNav(button)
    local theme=F.GetCodexTheme and F.GetCodexTheme()
    local accent=theme and theme.accent or {1,.82,.4}
    F.Safe(button.label.SetTextColor,button.label,accent[1],accent[2],accent[3])
end
function createTitleNav(name,frame)
    if frame.codexNavButton or name=="viewer" then return end
    local home=name~="today"
    local button=CreateFrame("Button",nil,frame)
    frame.codexNavButton=button
    button:SetSize(NAV_WIDTH,NAV_HEIGHT)
    button:SetPoint("LEFT",frame,"TOPLEFT",8,-(TITLE_BAR_HEIGHT/2))
    local level=F.Safe(frame.GetFrameLevel,frame)
    if F.IsNumber(level) then button:SetFrameLevel(level+6) end
    button.background=button:CreateTexture(nil,"ARTWORK")
    button.background:SetAllPoints(); button.background:SetColorTexture(.04,.03,.03,.55)
    F.AddRowFeedback(button)
    button.label=button:CreateFontString(nil,"OVERLAY",F.UI.font.label)
    button.label:SetPoint("CENTER")
    button.label:SetText(home and "< Today" or "Settings")
    button.codexTarget=home and "today" or "settings"
    button.tooltip=home and "Back to Today's Page" or "Window scale and background opacity"
    button:SetScript("OnClick",function()
        if home then F.OpenToday() elseif F.OpenSettings then F.OpenSettings() end
    end)
    button:SetScript("OnEnter",function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self,"ANCHOR_BOTTOM"); GameTooltip:SetText(self.tooltip); GameTooltip:Show()
    end)
    button:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    styleNav(button)
end
function F.RefreshTitleNav()
    for _,entry in pairs(windows) do
        if entry.frame.codexNavButton then styleNav(entry.frame.codexNavButton) end
    end
end
