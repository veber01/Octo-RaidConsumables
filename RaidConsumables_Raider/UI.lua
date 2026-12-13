local ICON = 34
local PITCH = 40            -- icon spacing
local GAP = PITCH - ICON
local PAD = 10              -- inner padding of a section
local HDR = 28              -- section title height
local SECTION_GAP = 8
local MARGIN = 20           -- window edge -> sections
local TOP_AREA = 48         -- window top -> sections
local BOTTOM_BAR = 44       -- room for the role dropdown
local TAB_W, TAB_H = 104, 24
local ACTIVE_W, ACTIVE_H = 128, 34

local TABS = {
    { key = "CONSUMABLES", label = "Consumables" },
    { key = "PLACEHOLDER1", label = "Placeholder" },
    { key = "PLACEHOLDER2", label = "Placeholder" },
}

local PANEL_BACKDROP = { bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 14, insets = { left = 4, right = 4, top = 4, bottom = 4 } }

---------------------------------------------------------------------------
-- Layout helpers
---------------------------------------------------------------------------

-- Section boxes: grid sections side by side, the spanning section underneath.
function RCRaider:ComputeLayout()
    local layout = { sections = {}, gridHeight = 0, width = 0 }
    local x = 0
    local i, def
    for i, def in ipairs(self.Config.SECTIONS) do
        if not def.span then
            local w = def.cols * PITCH - GAP + 2 * PAD
            local h = HDR + def.rows * PITCH - GAP + PAD
            layout.sections[def.key] = { x = x, y = 0, w = w, h = h }
            x = x + w + SECTION_GAP
            if h > layout.gridHeight then layout.gridHeight = h end
        end
    end
    layout.width = x - SECTION_GAP
    -- full-width sections are stacked one under the other, below the grid
    local y = layout.gridHeight + SECTION_GAP
    for i, def in ipairs(self.Config.SECTIONS) do
        if def.span then
            local h = HDR + ICON + PAD
            layout.sections[def.key] = { x = 0, y = y, w = layout.width, h = h, span = true }
            y = y + h + SECTION_GAP
        elseif layout.sections[def.key] then
            layout.sections[def.key].h = layout.gridHeight
        end
    end
    layout.totalHeight = y
    return layout
end

-- X offset (inside the section) of column #column of `count` columns.
--   centered = true : the single row of columns is centered in the section
--   centered = false: filled from the left
function RCRaider:GetColumnX(column, count, sectionWidth, centered)
    if centered then
        return math.floor((sectionWidth - (count * PITCH - GAP)) / 2) + (column - 1) * PITCH
    end
    return PAD + (column - 1) * PITCH
end

-- Y offset (inside the section) of the alternative in row #row (1 = the main item).
function RCRaider:GetRowY(row)
    return -(HDR + (row - 1) * PITCH)
end

function RCRaider:GetItemSection(itemID)
    if not self.ItemSections then
        local map = {}
        local key, list, i, id
        for key, list in pairs(self.Config.SECTION_ITEMS or {}) do
            for i, id in ipairs(list) do map[id] = key end
        end
        self.ItemSections = map
    end
    return self.ItemSections[itemID] or self.Config.DEFAULT_SECTION or "EXTRAS"
end

-- section key -> list of cells; a cell is the list of OR alternatives of one requirement.
function RCRaider:BuildSectionCells()
    local cells = {}
    local c, alts, key
    for c, alts in ipairs(self:GetRoleSlots()) do
        key = self:GetItemSection(alts[1].id)
        if not cells[key] then cells[key] = {} end
        table.insert(cells[key], alts)
    end
    return cells
end

---------------------------------------------------------------------------
-- Creation
---------------------------------------------------------------------------

function RCRaider:CreateUI()
    if self.MainFrame then return end
    local layout = self:ComputeLayout()
    self.Layout = layout

    local frame = CreateFrame("Frame", "RCRaiderMainFrame", UIParent)
    frame:SetWidth(layout.width + 2 * MARGIN)
    frame:SetHeight(TOP_AREA + layout.totalHeight + BOTTOM_BAR)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:SetBackdrop(PANEL_BACKDROP)
    frame:SetBackdropColor(0.13, 0.13, 0.13, 0.97)
    frame:SetBackdropBorderColor(0.55, 0.55, 0.55, 1)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function() this:StartMoving() end)
    frame:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
    self.MainFrame = frame

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -16)
    title:SetText("Raid Consumables")

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)

    -- one panel per tab
    self.Tabs = {}
    self.Panels = {}
    local i, def
    for i, def in ipairs(TABS) do
        local panel = CreateFrame("Frame", nil, frame)
        panel:SetAllPoints(frame)
        self.Panels[def.key] = panel
        self.Tabs[i] = { key = def.key, label = def.label, panel = panel }
        if def.key ~= "CONSUMABLES" then
            local text = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            text:SetPoint("CENTER", panel, "CENTER", 0, 0)
            text:SetTextColor(0.5, 0.5, 0.5)
            text:SetText("Placeholder")
        end
    end

    self:CreateConsumablesPanel(self.Panels.CONSUMABLES)
    self:CreateTabButtons()
    frame:Hide()
    self:SelectTab("CONSUMABLES")
end

function RCRaider:CreateConsumablesPanel(panel)
    local layout = self.Layout
    self.SectionFrames = {}
    self.SectionButtons = {}
    local i, def
    for i, def in ipairs(self.Config.SECTIONS) do
        local box = layout.sections[def.key]
        local sf = CreateFrame("Frame", nil, panel)
        sf:SetWidth(box.w)
        sf:SetHeight(box.h)
        sf:SetPoint("TOPLEFT", panel, "TOPLEFT", MARGIN + box.x, -(TOP_AREA + box.y))
        sf:SetBackdrop(PANEL_BACKDROP)
        sf:SetBackdropColor(0.07, 0.07, 0.07, 0.9)
        sf:SetBackdropBorderColor(0.35, 0.35, 0.35, 1)
        local label = sf:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetPoint("TOP", sf, "TOP", 0, -8)
        label:SetText(def.label)
        self.SectionFrames[def.key] = sf
        self.SectionButtons[def.key] = {}
    end

    -- Role selector: bottom right
    local dropdown = CreateFrame("Frame", "RCRaiderRoleDropDown", panel, "UIDropDownMenuTemplate")
    dropdown:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 8)
    UIDropDownMenu_Initialize(dropdown, function() RCRaider:InitRoleDropDown() end)
    UIDropDownMenu_SetWidth(190, dropdown)
    self.RoleDropDown = dropdown

    local roleLabel = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    roleLabel:SetPoint("RIGHT", dropdown, "LEFT", 16, 2)
    roleLabel:SetText("Role:")

    local status = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", MARGIN, 18)
    status:SetText("")
    self.StatusText = status
end

---------------------------------------------------------------------------
-- Tabs (below the window; the active one is larger and highlighted)
---------------------------------------------------------------------------

function RCRaider:CreateTabButtons()
    local i, tab
    for i, tab in ipairs(self.Tabs) do
        local button = CreateFrame("Button", nil, self.MainFrame)
        button:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        button.text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        button.text:SetPoint("CENTER", button, "CENTER", 0, -1)
        button.text:SetText(tab.label)
        button.tabKey = tab.key
        button:SetScript("OnClick", function() RCRaider:SelectTab(this.tabKey) end)
        tab.button = button
    end
end

function RCRaider:SelectTab(key)
    if not self.MainFrame or not self.Tabs then return end
    self.ActiveTab = key
    local x = 14
    local i, tab
    for i, tab in ipairs(self.Tabs) do
        local active = (tab.key == key)
        local button = tab.button
        if active then
            tab.panel:Show()
            button:SetWidth(ACTIVE_W)
            button:SetHeight(ACTIVE_H)
            button:SetBackdropColor(0.30, 0.25, 0.05, 1)
            button:SetBackdropBorderColor(1, 0.82, 0, 1)
            button.text:SetTextColor(1, 0.82, 0)
        else
            tab.panel:Hide()
            button:SetWidth(TAB_W)
            button:SetHeight(TAB_H)
            button:SetBackdropColor(0.08, 0.08, 0.08, 1)
            button:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
            button.text:SetTextColor(0.7, 0.7, 0.7)
        end
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", self.MainFrame, "BOTTOMLEFT", x, 4)
        x = x + (active and ACTIVE_W or TAB_W) + 3
    end
    self:UpdateUI()
end

---------------------------------------------------------------------------
-- Role dropdown
---------------------------------------------------------------------------

function RCRaider:GetAutoText()
    local auto = self:GetAutoRole()
    if auto then
        return "Auto (" .. self:GetRoleLabel(auto) .. ")"
    end
    return "Auto (no role for class)"
end

function RCRaider:InitRoleDropDown()
    local current = self:GetRoleSetting()
    local info = {}
    info.text = self:GetAutoText()
    info.value = "AUTO"
    info.checked = (current == "AUTO")
    info.func = function() RCRaider:SetRole("AUTO") end
    UIDropDownMenu_AddButton(info)

    local i, role
    for i, role in ipairs(self.Config.ROLES) do
        local key = role.key
        info = {}
        info.text = role.label
        info.value = key
        info.checked = (current == key)
        info.func = function() RCRaider:SetRole(key) end
        UIDropDownMenu_AddButton(info)
    end
end

function RCRaider:UpdateRoleDropDown()
    if not self.RoleDropDown then return end
    local current = self:GetRoleSetting()
    if current == "AUTO" then
        local auto = self:GetAutoRole()
        if auto then
            UIDropDownMenu_SetText(self:GetRoleLabel(auto) .. " (auto selected)", self.RoleDropDown)
        else
            UIDropDownMenu_SetText("No role (pick one)", self.RoleDropDown)
        end
    else
        UIDropDownMenu_SetText(self:GetRoleLabel(current), self.RoleDropDown)
    end
end

---------------------------------------------------------------------------
-- Item buttons
---------------------------------------------------------------------------

-- Real item tooltip when the client knows the item, then our own extra lines.
function RCRaider:ShowItemTooltip(button)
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

function RCRaider:CreateItemButton(parent)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(ICON)
    button:SetHeight(ICON)
    local border = button:CreateTexture(nil, "BACKGROUND")
    border:SetAllPoints(button)
    border:SetTexture(1, 0.82, 0, 1)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
    icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    local count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -3, 3)
    button.border, button.icon, button.count = border, icon, count
    button:SetScript("OnEnter", function() RCRaider:ShowItemTooltip(this) end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return button
end

function RCRaider:UpdateUI()
    if not self.MainFrame or not self.SectionFrames then return end
    self:UpdateRoleDropDown()
    if self.StatusText then
        self.StatusText:SetText("Bank snapshot: " .. self:GetBankAgeText())
    end
    if self.ActiveTab ~= "CONSUMABLES" then return end

    local totals = self:GetCombinedCounts()
    local cells = self:BuildSectionCells()
    local spanY = self.Layout.gridHeight + SECTION_GAP   -- top of the next full-width section
    local s, def
    for s, def in ipairs(self.Config.SECTIONS) do
        local sf = self.SectionFrames[def.key]
        local pool = self.SectionButtons[def.key]
        local columns = cells[def.key] or {}
        local box = self.Layout.sections[def.key]

        local maxColumns, maxRows, centered
        if def.span then
            maxColumns = math.floor((box.w - 2 * PAD + GAP) / PITCH)
            maxRows = 5
            centered = false
        else
            maxColumns = def.cols
            maxRows = def.rows
            centered = true
        end
        local count = table.getn(columns)
        if count > maxColumns then
            self:Print("Section '" .. def.label .. "' has room for " .. maxColumns .. " items in a row; " .. (count - maxColumns) .. " not shown.")
            count = maxColumns
        end

        local used = 0
        local depth = 1
        local c, r, alts, item
        for c = 1, count do
            alts = columns[c]
            local x = self:GetColumnX(c, count, box.w, centered)
            for r, item in ipairs(alts) do
                if r > maxRows then break end
                if r > depth then depth = r end
                used = used + 1
                local button = pool[used]
                if not button then
                    button = self:CreateItemButton(sf)
                    pool[used] = button
                end
                button:ClearAllPoints()
                button:SetPoint("TOPLEFT", sf, "TOPLEFT", x, self:GetRowY(r))
                local owned = totals[item.id] or 0
                button.icon:SetTexture(self:GetItemIcon(item.id))
                button.count:SetText(tostring(owned))
                if owned > 0 then
                    button.border:SetTexture(1, 0.82, 0, 1)
                    button.icon:SetVertexColor(1, 1, 1)
                    button.count:SetTextColor(1, 1, 1)
                else
                    button.border:SetTexture(0.7, 0.12, 0.12, 1)
                    button.icon:SetVertexColor(0.4, 0.4, 0.4)
                    button.count:SetTextColor(1, 0.2, 0.2)
                end
                button.itemID = item.id
                button.itemName = item.name or tostring(item.id)
                button.owned = owned
                button.isAlternative = (r > 1)
                button:Show()
            end
        end
        for c = used + 1, table.getn(pool) do pool[c]:Hide() end

        if def.span then
            -- as tall as its deepest OR stack; placed directly under the previous section
            local height = HDR + depth * PITCH - GAP + PAD
            sf:SetHeight(height)
            sf:ClearAllPoints()
            sf:SetPoint("TOPLEFT", self.Panels.CONSUMABLES, "TOPLEFT", MARGIN, -(TOP_AREA + spanY))
            spanY = spanY + height + SECTION_GAP
        end
    end
    -- grow the window to fit the full-width sections
    self.MainFrame:SetHeight(TOP_AREA + spanY + BOTTOM_BAR)
end
