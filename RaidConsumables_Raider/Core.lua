RCRaider = RCRaider or {}

function RCRaider:Print(message)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffRaidConsumables:|r " .. tostring(message))
    end
end

function RCRaider:GetClassToken()
    local localized, token = UnitClass("player")
    if token and self.Config.CLASS_ROLES[token] then
        return token
    end
    if localized then
        local map = {
            ["Warrior"] = "WARRIOR", ["Paladin"] = "PALADIN",
            ["Hunter"] = "HUNTER", ["Rogue"] = "ROGUE",
            ["Priest"] = "PRIEST", ["Shaman"] = "SHAMAN",
            ["Mage"] = "MAGE", ["Warlock"] = "WARLOCK",
            ["Druid"] = "DRUID",
        }
        return map[localized] or string.upper(localized)
    end
    return "UNKNOWN"
end


function RCRaider:GetRoleLabel(roleKey)
    local i, role
    for i, role in ipairs(self.Config.ROLES) do
        if role.key == roleKey then return role.label end
    end
    return tostring(roleKey)
end

function RCRaider:IsValidRole(roleKey)
    return roleKey ~= nil and self.Config.ROLE_ITEMS[roleKey] ~= nil
end

function RCRaider:GetAutoRole()
    local role = self.Config.CLASS_ROLES[self:GetClassToken()]
    if self:IsValidRole(role) then return role end
    return nil
end

function RCRaider:GetRoleSetting()
    local setting = self.DB and self.DB.role
    if setting and setting ~= "AUTO" and self:IsValidRole(setting) then
        return setting
    end
    return "AUTO"
end

function RCRaider:GetRole()
    local setting = self:GetRoleSetting()
    if setting ~= "AUTO" then return setting end
    return self:GetAutoRole()
end

function RCRaider:SetRole(setting)
    if setting ~= "AUTO" and not self:IsValidRole(setting) then return end
    self.DB.role = setting
    self:UpdateRoleDropDown()
    self:UpdateUI()
end

function RCRaider:GetRoleSlots()
    local role = self:GetRole()
    if role then return self.Config.ROLE_ITEMS[role] or {} end
    return {}
end

function RCRaider:GetConfiguredItems()
    local role = self:GetRole()
    local list, seen = {}, {}
    local slots = self:GetRoleSlots()
    local c, r, alts, item
    for c, alts in ipairs(slots) do
        for r, item in ipairs(alts) do
            if not seen[item.id] then
                seen[item.id] = true
                table.insert(list, item)
            end
        end
    end
    return list, role
end

function RCRaider:GetTrackedIDs()
    if not self.TrackedIDs then
        local ids = {}
        local roleKey, slots, c, r, alts, item
        for roleKey, slots in pairs(self.Config.ROLE_ITEMS) do
            for c, alts in ipairs(slots) do
                for r, item in ipairs(alts) do ids[item.id] = true end
            end
        end
        self.TrackedIDs = ids
    end
    return self.TrackedIDs
end


function RCRaider:InitializeDatabase()
    if not RCRaiderDB then RCRaiderDB = {} end
    if not RCRaiderDB.bank then
        RCRaiderDB.bank = { lastScan = 0, items = {} }
    end
    if not RCRaiderDB.bank.items then RCRaiderDB.bank.items = {} end
    if not RCRaiderDB.role then RCRaiderDB.role = "AUTO" end
    self.DB = RCRaiderDB
end

function RCRaider:OnLoad()
    self.Config = RCRaiderConfig
    self:InitializeDatabase()
    self:ScanInventory()
    self:CreateUI()
    self:UpdateUI()
    self:Print("Loaded. Use /rc to open consumable tracking.")
end

function RCRaider:OnEvent(event)
    if event == "ADDON_LOADED" then
        if arg1 == "RaidConsumables_Raider" then
            self:OnLoad()
        end
    elseif event == "BAG_UPDATE" or event == "PLAYER_INVENTORY_CHANGED" then
        self:ScanInventory()
        if self.BankOpen then self:ScanBank() end
        self:UpdateUI()
    elseif event == "BANKFRAME_OPENED" then
        self:ScanInventory()
        self:ScanBank()
        self:UpdateUI()
    elseif event == "PLAYERBANKSLOTS_CHANGED" then
        if self.BankOpen then
            self:ScanBank()
            self:UpdateUI()
        end
    elseif event == "BANKFRAME_CLOSED" then
        self.BankOpen = false
        self:UpdateUI()
    elseif event == "CHAT_MSG_ADDON" then
        self:OnAddonMessage(arg1, arg2, arg3, arg4)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("BAG_UPDATE")
eventFrame:RegisterEvent("PLAYER_INVENTORY_CHANGED")
eventFrame:RegisterEvent("BANKFRAME_OPENED")
eventFrame:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
eventFrame:RegisterEvent("BANKFRAME_CLOSED")
eventFrame:RegisterEvent("CHAT_MSG_ADDON")
eventFrame:SetScript("OnEvent", function() RCRaider:OnEvent(event) end)
eventFrame:SetScript("OnUpdate", function() RCRaider:UpdateCommunication() end)

SLASH_RAIDCONSUMABLES1 = "/rc"
SlashCmdList["RAIDCONSUMABLES"] = function()
    if RCRaider.MainFrame then
        if RCRaider.MainFrame:IsShown() then RCRaider.MainFrame:Hide() else RCRaider.MainFrame:Show() end
    end
end
