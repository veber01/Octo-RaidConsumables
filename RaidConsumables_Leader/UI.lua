local ICON_SIZE = 32
local PITCH = 36          -- icon spacing, horizontal and vertical
local HEADER = 20         -- height of the name line above the icons
local BLOCK_WIDTH = 570

local function GetItemTexture(itemID)
    if GetItemIcon then
        local icon = GetItemIcon(itemID)
        if icon then return icon end
    end
    local name, link, quality, itemLevel, minLevel, itemType, subType, stackCount, equipLoc, texture = GetItemInfo(itemID)
    return texture or "Interface\\Icons\\INV_Misc_QuestionMark"
end

function RCLeader:CreateUI()
    if self.MainFrame then return end
    local frame = CreateFrame("Frame", "RCLeaderMainFrame", UIParent)
    frame:SetWidth(640)
    frame:SetHeight(430)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 } })
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function() this:StartMoving() end)
    frame:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -18)
    title:SetText("Guild Consumables")

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -5, -5)

    -- Tabs (the active one is greyed out)
    local tabOverview = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    tabOverview:SetWidth(90)
    tabOverview:SetHeight(24)
    tabOverview:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -43)
    tabOverview:SetText("Overview")
    tabOverview:SetScript("OnClick", function() RCLeader:SelectTab("OVERVIEW") end)
    self.TabOverview = tabOverview

    local tabHistory = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    tabHistory:SetWidth(90)
    tabHistory:SetHeight(24)
    tabHistory:SetPoint("LEFT", tabOverview, "RIGHT", 4, 0)
    tabHistory:SetText("History")
    tabHistory:SetScript("OnClick", function() RCLeader:SelectTab("HISTORY") end)
    self.TabHistory = tabHistory

    -- Overview action
    local sync = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    sync:SetWidth(80)
    sync:SetHeight(24)
    sync:SetPoint("LEFT", tabHistory, "RIGHT", 16, 0)
    sync:SetText("Sync")
    sync:SetScript("OnClick", function() RCLeader:StartSync() end)
    self.SyncButton = sync

    -- History action (same spot as Sync)
    local clear = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    clear:SetWidth(80)
    clear:SetHeight(24)
    clear:SetPoint("LEFT", tabHistory, "RIGHT", 16, 0)
    clear:SetText("Clear all")
    clear:SetScript("OnClick", function() StaticPopup_Show("RCLEADER_CLEAR_HISTORY") end)
    self.ClearButton = clear

    StaticPopupDialogs["RCLEADER_CLEAR_HISTORY"] = {
        text = "Delete ALL saved raider scan data?",
        button1 = "Yes",
        button2 = "No",
        OnAccept = function()
            RCLeader.DB.history = {}
            RCLeader:UpdateUI()
        end,
        timeout = 0,
        whileDead = 1,
        hideOnEscape = 1,
    }

    local status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("LEFT", sync, "RIGHT", 12, 0)
    status:SetText("Press Sync to request guild data")
    self.StatusText = status

    local scroll = CreateFrame("ScrollFrame", "RCLeaderScrollFrame", frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -78)
    scroll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -34, 18)

    -- one scroll child per tab
    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(580)
    content:SetHeight(1)
    local historyContent = CreateFrame("Frame", nil, scroll)
    historyContent:SetWidth(580)
    historyContent:SetHeight(1)
    historyContent:Hide()
    scroll:SetScrollChild(content)

    self.Scroll = scroll
    self.Content = content
    self.HistoryContent = historyContent
    self.PlayerBlocks = {}
    self.HistoryBlocks = {}
    frame:Hide()
    self.MainFrame = frame
    self:SelectTab("OVERVIEW")
end

function RCLeader:SelectTab(tab)
    if not self.MainFrame then return end
    self.ActiveTab = tab
    if tab == "HISTORY" then
        self.TabOverview:Enable()
        self.TabHistory:Disable()
        self.SyncButton:Hide()
        self.ClearButton:Show()
        self.Content:Hide()
        self.HistoryContent:Show()
        self.Scroll:SetScrollChild(self.HistoryContent)
    else
        self.TabOverview:Disable()
        self.TabHistory:Enable()
        self.SyncButton:Show()
        self.ClearButton:Hide()
        self.HistoryContent:Hide()
        self.Content:Show()
        self.Scroll:SetScrollChild(self.Content)
    end
    self.Scroll:SetVerticalScroll(0)
    self:UpdateUI()
end

---------------------------------------------------------------------------
-- Item icons / tooltip
---------------------------------------------------------------------------

-- Real item tooltip when the client knows the item, then our own extra lines.
function RCLeader:ShowItemTooltip(button)
    local id = button.itemID
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    if id and (GetItemInfo(id) or self.Config.QUERY_UNCACHED_ITEMS) then
        GameTooltip:SetHyperlink("item:" .. id .. ":0:0:0")
    else
        GameTooltip:SetText(button.itemName or tostring(id))
        GameTooltip:AddLine("Item not in the local cache yet", 0.6, 0.6, 0.6)
    end
    if button.isAlternative then
        GameTooltip:AddLine("OR - alternative to the item above", 0.7, 0.7, 0.7)
    end
    GameTooltip:AddLine("Owned: " .. tostring(button.owned or 0), 1, 1, 1)
    GameTooltip:Show()
end

function RCLeader:CreateIcon(block)
    local iconButton = CreateFrame("Button", nil, block)
    iconButton:SetWidth(ICON_SIZE)
    iconButton:SetHeight(ICON_SIZE)
    iconButton.texture = iconButton:CreateTexture(nil, "ARTWORK")
    iconButton.texture:SetAllPoints(iconButton)
    iconButton.count = iconButton:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    iconButton.count:SetPoint("BOTTOMRIGHT", iconButton, "BOTTOMRIGHT", -2, 2)
    iconButton:SetScript("OnEnter", function() RCLeader:ShowItemTooltip(this) end)
    iconButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return iconButton
end

---------------------------------------------------------------------------
-- Player blocks (shared by both tabs)
---------------------------------------------------------------------------

function RCLeader:GetBlock(pool, content, index, withRemoveButton)
    local block = pool[index]
    if block then return block end
    block = CreateFrame("Frame", nil, content)
    block:SetWidth(BLOCK_WIDTH)
    block:SetHeight(HEADER)
    block.nameText = block:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    block.nameText:SetPoint("TOPLEFT", block, "TOPLEFT", 2, 0)
    block.nameText:SetWidth(withRemoveButton and 525 or 560)
    block.nameText:SetJustifyH("LEFT")
    block.icons = {}
    if withRemoveButton then
        local remove = CreateFrame("Button", nil, block, "UIPanelButtonTemplate")
        remove:SetWidth(22)
        remove:SetHeight(18)
        remove:SetPoint("TOPRIGHT", block, "TOPRIGHT", -2, 2)
        remove:SetText("X")
        remove:SetScript("OnClick", function() RCLeader:RemoveHistory(this.playerName) end)
        block.removeButton = remove
    end
    pool[index] = block
    return block
end

-- Draws the icon grid of one player and returns the block's height.
function RCLeader:FillBlock(block, roleKey, items)
    local slots = roleKey and self.Config.ROLE_ITEMS[roleKey] or {}
    local used = 0
    local maxDepth = 0
    local c, r, alts, item, iconButton, owned
    for c, alts in ipairs(slots) do
        if table.getn(alts) > maxDepth then maxDepth = table.getn(alts) end
        for r, item in ipairs(alts) do
            used = used + 1
            iconButton = block.icons[used]
            if not iconButton then
                iconButton = self:CreateIcon(block)
                block.icons[used] = iconButton
            end
            iconButton:ClearAllPoints()
            iconButton:SetPoint("TOPLEFT", block, "TOPLEFT", 4 + (c - 1) * PITCH, -HEADER - (r - 1) * PITCH)
            owned = items[item.id] or 0
            iconButton.texture:SetTexture(GetItemTexture(item.id))
            iconButton.count:SetText(tostring(owned))
            if owned > 0 then
                iconButton.texture:SetVertexColor(1, 1, 1)
                iconButton.count:SetTextColor(1, 1, 1)
            else
                iconButton.texture:SetVertexColor(0.4, 0.4, 0.4)
                iconButton.count:SetTextColor(1, 0.2, 0.2)
            end
            iconButton.itemID = item.id
            iconButton.owned = owned
            iconButton.isAlternative = (r > 1)
            iconButton.itemName = item.name or tostring(item.id)
            iconButton:Show()
        end
    end
    local j
    for j = used + 1, table.getn(block.icons) do block.icons[j]:Hide() end
    return HEADER + maxDepth * PITCH + 4
end

function RCLeader:HideUnusedBlocks(pool, firstUnused)
    local i
    for i = firstUnused, table.getn(pool) do pool[i]:Hide() end
end

function RCLeader:RemoveHistory(name)
    if name and self.DB and self.DB.history then
        self.DB.history[name] = nil
        self:UpdateUI()
    end
end

---------------------------------------------------------------------------
-- Overview tab
---------------------------------------------------------------------------

function RCLeader:UpdateOverview()
    local names = {}
    local name, member
    for name, member in pairs(self.GuildMembers or {}) do
        -- hide everyone below the minimum level
        if not self:IsBelowMinLevel(name) then table.insert(names, name) end
    end
    table.sort(names)

    local y = -2
    local received = 0
    local i
    for i = 1, table.getn(names) do
        name = names[i]
        local response = self.Responses and self.Responses[name]
        local block = self:GetBlock(self.PlayerBlocks, self.Content, i, false)
        block:ClearAllPoints()
        block:SetPoint("TOPLEFT", self.Content, "TOPLEFT", 4, y)
        block:Show()
        local blockHeight = HEADER
        if response then
            received = received + 1
            block.nameText:SetText("|cff55ff55[Received]|r " .. name .. " (" .. tostring(response.class) .. " - " .. self:GetRoleLabel(response.role) .. ")")
            blockHeight = self:FillBlock(block, response.role, response.items)
        else
            if self.SessionTimedOut then
                block.nameText:SetText("|cffff6666[No response]|r " .. name)
            else
                block.nameText:SetText("|cffaaaaaa[Waiting]|r " .. name)
            end
            self:FillBlock(block, nil, {})
        end
        block:SetHeight(blockHeight)
        y = y - blockHeight - 6
    end
    self:HideUnusedBlocks(self.PlayerBlocks, table.getn(names) + 1)
    self.Content:SetHeight(-y + 10)

    if self.SessionID then
        self.StatusText:SetText(received .. "/" .. table.getn(names) .. " responses (level " .. (self.Config.MIN_LEVEL or 60) .. "+)")
    else
        self.StatusText:SetText("Press Sync to request guild data")
    end
end

---------------------------------------------------------------------------
-- History tab (persistent: RCLeaderDB.history)
---------------------------------------------------------------------------

function RCLeader:UpdateHistory()
    local history = self.DB and self.DB.history or {}
    local names = {}
    local name, entry
    for name, entry in pairs(history) do table.insert(names, name) end
    table.sort(names)

    local y = -2
    local i
    for i = 1, table.getn(names) do
        name = names[i]
        entry = history[name]
        local block = self:GetBlock(self.HistoryBlocks, self.HistoryContent, i, true)
        block:ClearAllPoints()
        block:SetPoint("TOPLEFT", self.HistoryContent, "TOPLEFT", 4, y)
        block:Show()
        block.removeButton.playerName = name
        local when = entry.scannedAt and date("%Y-%m-%d %H:%M", entry.scannedAt) or "?"
        block.nameText:SetText(name .. " (" .. tostring(entry.class) .. " - " .. self:GetRoleLabel(entry.role) .. ")  |cff999999scanned " .. when .. "|r")
        local blockHeight = self:FillBlock(block, entry.role, entry.items or {})
        block:SetHeight(blockHeight)
        y = y - blockHeight - 6
    end
    self:HideUnusedBlocks(self.HistoryBlocks, table.getn(names) + 1)
    self.HistoryContent:SetHeight(-y + 10)
    self.StatusText:SetText(table.getn(names) .. " saved raiders (last scan of each)")
end

function RCLeader:UpdateUI()
    if not self.MainFrame then return end
    if self.ActiveTab == "HISTORY" then
        self:UpdateHistory()
    else
        self:UpdateOverview()
    end
end
