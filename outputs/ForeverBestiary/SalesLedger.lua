local _, F = ...
local window, mailboxOpen

local function returnKind(subject, name)
    if not F.IsText(subject) or not F.IsText(name) then return end
    local templates = {
        {AUCTION_EXPIRED_MAIL_SUBJECT, "Expired"},
        {AUCTION_REMOVED_MAIL_SUBJECT, "Cancelled"},
    }
    for _, entry in ipairs(templates) do
        if F.IsText(entry[1]) and F.Safe(string.format, entry[1], name) == subject then return entry[2] end
    end
end

function F.ReadAuctionInbox()
    local count, total
    if type(GetInboxNumItems) == "function" then
        local ok
        ok, count, total = pcall(GetInboxNumItems)
        if not ok then return end
    end
    if not F.IsNumber(count) or type(GetInboxHeaderInfo) ~= "function"
        or type(GetInboxInvoiceInfo) ~= "function" then return end

    local ledger = {rows={}, proceeds=0, sales=0, returns=0, pending=0}
    local limit = math.min(500, count)
    ledger.partial = count > limit or (F.IsNumber(total) and total > count)
    for index=1,limit do
        local ok, _, _, _, subject, money, cod, _, attachments, _, returned, _, canReply = pcall(GetInboxHeaderInfo,index)
        local invoiceOK, kind, name = pcall(GetInboxInvoiceInfo,index)
        local row
        if ok and invoiceOK and F.IsText(kind) and F.IsText(name) and F.IsNumber(money) then
            if kind == "seller" and money > 0 then
                row = {kind="Sold", name=name, money=money}
                ledger.sales = ledger.sales + 1
                ledger.proceeds = ledger.proceeds + money
            elseif kind == "seller_temp_invoice" then
                row = {kind="Payment pending", name=name}
                ledger.pending = ledger.pending + 1
            end
        end
        if not row and ok and invoiceOK and F.Public(kind) and kind == nil
            and F.Public(returned) and not returned and F.Public(canReply) and not canReply
            and F.IsNumber(money) and money == 0 and F.IsNumber(cod) and cod == 0
            and F.IsNumber(attachments) and attachments == 1 and type(GetInboxItem) == "function" then
            local itemOK, item, _, _, quantity = pcall(GetInboxItem,index,1)
            local status = itemOK and returnKind(subject,item)
            if status then
                row = {kind=status, name=item, quantity=F.ValidID(quantity)}
                ledger.returns = ledger.returns + 1
            end
        end
        if row then ledger.rows[#ledger.rows+1] = row end
    end
    return ledger
end

local function refresh()
    if not window or not window:IsShown() then return end
    local lines = {}
    local ledger = mailboxOpen and not F.safeMode and F.ReadAuctionInbox()
    if ledger then
        window.summary:SetText(F.Money(ledger.proceeds) .. " awaiting collection")
        lines[1] = string.format("%d sale payments   |   %d pending   |   %d item returns",
            ledger.sales,ledger.pending,ledger.returns)
        if ledger.partial then lines[#lines+1] = "Showing the currently loaded mailbox messages." end
        if #ledger.rows == 0 then lines[#lines+1] = "No recognized auction mail in the loaded inbox." end
        for _, row in ipairs(ledger.rows) do
            local name = row.name:gsub("[%c|]", "")
            local detail = row.money and ("   |   " .. F.Money(row.money)) or ""
            if row.quantity then name = row.quantity .. " x " .. name end
            lines[#lines+1] = row.kind .. "   |   " .. name .. detail
        end
    else
        window.summary:SetText("Auction inbox")
        lines[1] = F.safeMode and "Auction mail is unavailable in safe mode."
            or (mailboxOpen and "Auction mail is unavailable on this client right now."
            or "Open your mailbox to see auction payments and returned items.")
    end
    window.detail:SetText(table.concat(lines,"\n\n"))
    window.body:SetHeight(math.max(220, window.detail:GetStringHeight()+10))
end

function F.AuctionMailEvent(event)
    if event == "MAIL_SHOW" then mailboxOpen = true end
    if event == "MAIL_CLOSED" then mailboxOpen = nil end
    refresh()
end

function F.OpenSalesLedger()
    if not F.db or F.Safe(InCombatLockdown) then return end
    if not window then
        local w = F.CreateProfessionPanel("salesLedger","ForeverCodexSalesLedger","Forever Codex - Sales Ledger",510,354,true)
        window = w
        local U,P=F.UI,F.UI.pad
        w.summary = w:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        w.summary:SetPoint("TOPLEFT",P,-(U.top+2))
        w.TintText(w.summary,"heading")
        local note = w:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        note:SetPoint("TOPLEFT",P,-(U.top+30))
        w.TintText(note,"muted")
        note:SetWidth(510-2*P-5)
        note:SetJustifyH("LEFT")
        note:SetText("Current mailbox only. Payments may include returned deposits. Collect gold and items in the mailbox.")
        local scroll = CreateFrame("ScrollFrame",nil,w,"UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT",P,-(U.top+68))
        scroll:SetSize(453,220)
        F.AddScrollCue(scroll)
        w.body = CreateFrame("Frame",nil,scroll)
        w.body:SetSize(440,220)
        scroll:SetScrollChild(w.body)
        w.detail = w.body:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        w.detail:SetPoint("TOPLEFT",0,0)
        w.TintText(w.detail,"body")
        w.detail:SetWidth(435)
        w.detail:SetJustifyH("LEFT")
        w:SetScript("OnShow",refresh)
        w:SetScript("OnHide",function()
            w.stopCodexDrag()
            F.ManagedHidden("salesLedger")
        end)
    end
    if F.ShowManaged("salesLedger") then refresh() end
end
