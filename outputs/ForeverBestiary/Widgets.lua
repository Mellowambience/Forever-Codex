local _, F = ...
local serial=0

-- One spacing and type scale for every Codex window. Windows read these instead of
-- hard-coding their own numbers, so padding, button height and text roles stay in step.
F.UI={
    pad=20,          -- window edge to content (left and right)
    top=36,          -- y of the first control row, just under the title strip
    step=29,         -- pitch of stacked buttons (button height + 5)
    bottom=44,       -- window bottom edge to the top of the bottom button row
    space={xs=4,sm=8,md=12,lg=16,xl=20,xxl=24}, -- the only gaps windows should use
    gap=8,           -- between related controls
    section=16,      -- between groups
    titleBar=26,     -- native title strip height
    buttonHeight=24, -- every text button
    rowHeight=32,    -- list rows
    font={
        title="GameFontNormalHuge",       -- page heading (Today's Page)
        heading="GameFontNormalLarge",    -- chapter heading
        body="GameFontHighlight",         -- reading text
        label="GameFontNormalSmall",      -- control labels, row titles
        small="GameFontHighlightSmall",   -- secondary text
        hint="GameFontDisableSmall",      -- hints and empty-state help
    },
}
-- One wording for every button that returns to a hub: the Bestiary or Today's Page.
F.BACK_TO_BESTIARY="Back to Bestiary"
F.BACK_TO_TODAY="Back to Today"
function F.Label(parent,role,value,x,y,width)
    local text=parent:CreateFontString(nil,"OVERLAY",F.UI.font[role] or role or F.UI.font.small)
    if x then text:SetPoint("TOPLEFT",x,y) end
    if width then text:SetWidth(width) end
    F.Safe(text.SetJustifyH,text,"LEFT")
    text:SetText(value or "")
    -- Skinned panels recolour their text for the active theme.
    if parent.TintText then
        local tint={heading="heading",title="heading",label="accent",hint="muted"}
        parent.TintText(text,tint[role] or "body")
    end
    return text
end
function F.Button(parent,value,x,y,width,action)
    local control=F.CreateTextButton(parent)
    control:SetSize(width,F.UI.buttonHeight)
    if x then control:SetPoint("TOPLEFT",x,y) end
    control:SetText(value)
    if action then control:SetScript("OnClick",action) end
    return control
end
-- Range cue for any paged list: "21–40 of 312  |  Scroll to browse", or "14 matches" when it all fits.
function F.RangeText(offset,visible,total,noun,singular)
    noun=noun or "matches"
    if not F.IsNumber(total) or total<=0 then return "0 "..noun end
    if not F.IsNumber(visible) or visible<=0 or total<=visible then return total.." "..((total==1 and singular) or noun) end
    offset=math.max(0,math.min(offset or 0,total-visible))
    return string.format("%d–%d of %d  |  Scroll to browse",offset+1,math.min(offset+visible,total),total)
end

-- Tooltips. One hook per frame; the text may be a string or a function returning a string.
-- A disabled control can carry a reason, so players learn why it does nothing.
local function showTip(self)
    if not GameTooltip then return end
    local tip=self.codexTip
    if type(tip)=="function" then tip=F.Safe(tip,self) end
    local reason=self.codexDisabledReason
    local disabled=reason and self.IsEnabled and F.Safe(self.IsEnabled,self)==false
    local title,detail
    if F.IsText(tip) then
        -- A clipped label gets its full text first; a multi-line tip already carries its own title.
        if self.codexClipped and self.codexLabel and not tip:find("\n",1,true) then title,detail=self.codexLabel,tip else title=tip end
    elseif self.codexClipped then title=self.codexLabel end
    if disabled then
        title=title or self.codexLabel
        if not title then GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText(reason,1,.82,.3,1,true); GameTooltip:Show(); self.codexTipShown=true; return end
    end
    if not title then return end
    -- A multi-line tip: the first line is the title, the rest is detail.
    local head,rest=title:match("^(.-)\n(.*)$")
    if head then title=head; detail=detail and (rest.."\n"..detail) or rest end
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    GameTooltip:SetText(title,1,1,1,1,true)
    if detail then GameTooltip:AddLine(detail,.8,.8,.8,true) end
    if disabled then GameTooltip:AddLine("Unavailable: "..reason,1,.82,.3,true) end
    GameTooltip:Show(); self.codexTipShown=true
end
local function hideTip(self)
    if self.codexTipShown and GameTooltip then
        self.codexTipShown=nil
        if not GameTooltip.IsOwned or GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end
end
local function installTip(frame)
    if frame.codexTipHooked then return end
    frame.codexTipHooked=true
    if type(frame.HookScript)=="function" then
        frame:HookScript("OnEnter",showTip); frame:HookScript("OnLeave",hideTip)
    else
        frame:SetScript("OnEnter",showTip); frame:SetScript("OnLeave",hideTip)
    end
end
function F.SetTooltip(frame,tip)
    if not frame then return end
    frame.codexTip=tip; installTip(frame)
    return frame
end
-- Enable or disable a control and say why in its tooltip. The native template greys the label;
-- the reason replaces guesswork about what to do next.
function F.SetEnabled(control,enabled,reason)
    if not control then return end
    if enabled then control:Enable() else control:Disable() end
    control.codexDisabledReason=(not enabled) and reason or nil
    F.Safe(control.SetAlpha,control,enabled and 1 or .7)
    installTip(control)
end

-- Hover and pressed feedback for plain Button frames (list rows, title-bar controls).
-- Text buttons use UIPanelButtonTemplate, which already has both states.
function F.AddRowFeedback(row)
    if row.codexFeedback then return row end
    local hover=row:CreateTexture(nil,"HIGHLIGHT")
    hover:SetAllPoints(); hover:SetColorTexture(1,1,1,.10)
    row.codexFeedback=hover
    if type(row.HookScript)=="function" then
        row:HookScript("OnMouseDown",function(self) F.Safe(self.SetAlpha,self,.82) end)
        row:HookScript("OnMouseUp",function(self) F.Safe(self.SetAlpha,self,1) end)
        row:HookScript("OnHide",function(self) F.Safe(self.SetAlpha,self,1) end)
    end
    return row
end
local function prefixBytes(value)
    local ends={}
    for i=1,#value do
        local nextByte=value:byte(i+1)
        if not nextByte or nextByte<128 or nextByte>=192 then ends[#ends+1]=i end
    end
    return ends
end

-- Own the label on addon buttons only; native controls are not modified.
local function fitLabel(control, nativeSetText, value)
    nativeSetText(control,value)
    control.codexClipped=nil
    local font=F.Safe(control.GetFontString,control)
    local width=F.Safe(control.GetWidth,control)
    if not font or not F.IsNumber(width) or width<=14 or type(font.GetFont)~="function" then return end
    local ok,file,size,flags=pcall(font.GetFont,font)
    if not ok or not F.IsText(file) or not F.IsNumber(size) then return end
    if control.codexFitFont~=font then
        control.codexFitFont,control.codexFontFile,control.codexFontSize,control.codexFontFlags=font,file,size,flags
    end
    local original=control.codexFontSize
    local function setFont(nextSize)
        return F.Safe(font.SetFont,font,control.codexFontFile,nextSize,control.codexFontFlags)
    end
    setFont(original)
    local function measure()
        local measured=F.Safe(font.GetUnboundedStringWidth,font)
        if not F.IsNumber(measured) then measured=F.Safe(font.GetStringWidth,font) end
        return measured
    end
    local available=width-14
    local measured=measure()
    if not F.IsNumber(measured) or measured<=available then return end
    local minimum=math.min(original,math.max(11,original-2))
    for nextSize=original-1,minimum,-1 do
        local accepted=setFont(nextSize)
        if accepted==false then break end
        measured=measure()
        if not F.IsNumber(measured) then return end
        if measured<=available then return end
    end
    local ends=prefixBytes(value)
    local low,high=0,#ends
    while low<high do
        local middle=math.ceil((low+high)/2)
        nativeSetText(control,value:sub(1,ends[middle]).."…")
        measured=measure()
        if not F.IsNumber(measured) then nativeSetText(control,value);return end
        if measured<=available then low=middle else high=middle-1 end
    end
    nativeSetText(control,value:sub(1,ends[low] or 0).."…")
    control.codexClipped=true
end

function F.SingleLineText(region)
    F.Safe(region.SetMaxLines,region,1)
    F.Safe(region.SetWordWrap,region,false)
    return region
end

function F.CreateTextButton(parent)
    local control=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    local nativeSetText=control.SetText
    function control:SetText(value)
        if not F.IsText(value) then return nativeSetText(self,value) end
        value=value:gsub("[\r\n]+"," ")
        local width=F.Safe(self.GetWidth,self)
        if self.codexLabel==value and self.codexLabelWidth==width then return end
        self.codexLabel,self.codexLabelWidth=value,width
        fitLabel(self,nativeSetText,value)
    end
    if type(control.HookScript)=="function" then
        control:HookScript("OnSizeChanged",function(self)
            if self.codexLabel then self:SetText(self.codexLabel) end
        end)
        control:HookScript("OnEnter",function(self)
            if not self.codexClipped or not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(self.codexLabel,1,1,1,1,true)
            GameTooltip:Show()
            self.codexLabelTooltip=true
        end)
        control:HookScript("OnLeave",function(self)
            if self.codexLabelTooltip and GameTooltip then
                self.codexLabelTooltip=nil
                if not GameTooltip.IsOwned or GameTooltip:IsOwned(self) then GameTooltip:Hide() end
            end
        end)
    end
    return control
end

function F.AddScrollCue(scroll, above)
    local cue=scroll:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    if above then cue:SetPoint("BOTTOMRIGHT",scroll,"TOPRIGHT",0,1)
    else cue:SetPoint("BOTTOMRIGHT",scroll,"BOTTOMRIGHT",0,-13) end
    cue:SetText("Scroll for more")
    cue:Hide()
    local function update(self)
        local range=F.Safe(self.GetVerticalScrollRange,self)
        local offset=F.Safe(self.GetVerticalScroll,self) or 0
        cue:SetShown(F.IsNumber(range) and range>1)
        cue:SetText(F.IsNumber(offset) and offset>1 and "Scroll to browse" or "Scroll for more")
    end
    if scroll.HookScript then
        scroll:HookScript("OnScrollRangeChanged",update)
        scroll:HookScript("OnVerticalScroll",update)
        scroll:HookScript("OnShow",update)
    end
    update(scroll)
end
function F.Dropdown(parent,initial,x,y,width,provider,onChange)
    local b=F.CreateTextButton(parent); b:SetSize(width,F.UI.buttonHeight); b:SetPoint("TOPLEFT",x,y); b:SetText(initial.."  v"); b.value=initial
    b.SetChoice=function(self,v) self.value=v; self:SetText(v.."  v") end
    b:SetScript("OnClick",function(self)
        if self.popup and self.popup:IsShown() then self.popup:Hide(); return end
        if F.activeDropdown then F.activeDropdown:Hide() end
        if not self.popup then
            serial=serial+1; local p=CreateFrame("Frame","ForeverBestiaryDropdown"..serial,UIParent)
            p:SetFrameStrata("DIALOG"); p:SetSize(width+20,280); p:SetClampedToScreen(true); p:EnableMouse(true)
            local bg=p:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(.05,.075,.06,.99)
            p.cue=p:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
            p.cue:SetPoint("BOTTOM",0,7)
            p.rows={}; p.offset=0; p:EnableMouseWheel(true); tinsert(UISpecialFrames,"ForeverBestiaryDropdown"..serial)
            p:SetScript("OnHide",function(self)
                if F.activeDropdown==self then F.activeDropdown=nil end
            end)
            if type(parent.HookScript)=="function" then
                parent:HookScript("OnHide", function()
                    if p:IsShown() then p:Hide() end
                end)
            end
            p:SetScript("OnUpdate",function(self)
                local owner=self.owner
                -- The popup is parented to UIParent so it can float over the book.
                -- It must not outlive the book if WoW or the layout manager hides it.
                if not owner or not F.Safe(owner.IsVisible or owner.IsShown,owner)
                   or not F.Safe(parent.IsVisible or parent.IsShown,parent) then
                    self:Hide()
                    if F.activeDropdown==self then F.activeDropdown=nil end
                    return
                end
                if type(MouseIsOver)=="function" and (F.Safe(IsMouseButtonDown,"LeftButton") or F.Safe(IsMouseButtonDown,"RightButton")) and not F.Safe(MouseIsOver,self) and not F.Safe(MouseIsOver,self.owner) then self:Hide() end
            end)
            p:SetScript("OnMouseWheel",function(_,delta) p.offset=math.max(0,math.min(math.max(0,#p.options-10),p.offset-delta)); p:Draw() end)
            function p:Draw()
                -- Fresh characters have nothing to choose yet; say so instead of an empty box.
                self.cue:SetShown(#self.options>10 or #self.options==0)
                if #self.options==0 then self.cue:SetText("Nothing recorded yet") end
                if #self.options>10 then
                    self.cue:SetText(("%d–%d of %d · Scroll to browse"):format(self.offset+1,self.offset+10,#self.options))
                end
                for i=1,10 do
                    local row=self.rows[i]
                    if not row then row=F.CreateTextButton(p); row:SetSize(width+12,24); row:SetPoint("TOPLEFT",4,-4-(i-1)*26); self.rows[i]=row end
                    local option=self.options[self.offset+i]; row:SetShown(option~=nil)
                    if option then
                        row.option=option
                        local title=self.owner.FormatOption and self.owner:FormatOption(option) or option
                        row:SetText(title)
                        row:SetScript("OnClick",function(item) self.owner:SetChoice(item.option); self:Hide(); onChange(item.option) end)
                        if self.owner.value==option then row:SetText("> "..title) end
                    end
                end
            end
            self.popup=p
        end
        local p=self.popup; p.owner=self; p.options=provider(); p.offset=0; p:ClearAllPoints(); p:SetPoint("TOPLEFT",self,"BOTTOMLEFT",0,-2); p:SetHeight(#p.options==0 and 30 or math.min(10,#p.options)*26+(#p.options>10 and 25 or 8)); p:Draw(); p:Show(); F.activeDropdown=p
    end)
    return b
end
function F.HideDropdowns()
    local popup=F.activeDropdown
    F.activeDropdown=nil
    if popup then F.Safe(popup.Hide,popup) end
end
