RCLeader = RCLeader or {}

function RCLeader:Print(message)
    if DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffRaidConsumables Leader:|r " .. tostring(message))
    end
end

function RCLeader:Initialize()
    self.Config = RCLeaderConfig
    if not RCLeaderDB then RCLeaderDB = {} end
    if not RCLeaderDB.history then RCLeaderDB.history = {} end
    self.DB = RCLeaderDB
    self:CreateUI()
    if GuildRoster then GuildRoster() end
    self:RefreshGuildRoster()
    self:UpdateUI()
    self:Print("Loaded. Use /rcl to open the guild overview.")
end

function RCLeader:RefreshGuildRoster()
    self.GuildMembers = {}
    if not GetNumGuildMembers then return end
    local count = GetNumGuildMembers() or 0
    local i
    for i = 1, count do
        local name, rank, rankIndex, level, class, zone, note, officerNote, online = GetGuildRosterInfo(i)
        if name then
            name = string.gsub(name, "%-.*$", "")
            self.GuildMembers[name] = { online = online, class = class, level = level }
        end
    end
end

function RCLeader:OnLoadEvent(event)
    if event == "ADDON_LOADED" and arg1 == "RaidConsumables_Leader" then
        self:Initialize()
    elseif event == "CHAT_MSG_ADDON" then
        self:OnAddonMessage(arg1, arg2, arg3, arg4)
    elseif event == "GUILD_ROSTER_UPDATE" then
        self:RefreshGuildRoster()
        self:UpdateUI()
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:RegisterEvent("GUILD_ROSTER_UPDATE")
frame:SetScript("OnEvent", function() RCLeader:OnLoadEvent(event) end)
frame:SetScript("OnUpdate", function()
    if RCLeader.SessionID and not RCLeader.SessionTimedOut and RCLeader.SessionStarted then
        if GetTime() - RCLeader.SessionStarted >= (RCLeader.Config.REQUEST_TIMEOUT or 15) then
            RCLeader.SessionTimedOut = true
            RCLeader:UpdateUI()
        end
    end
end)

SLASH_RAIDCONSUMABLESLEADER1 = "/rcl"
SlashCmdList["RAIDCONSUMABLESLEADER"] = function()
    if RCLeader.MainFrame then
        if RCLeader.MainFrame:IsShown() then RCLeader.MainFrame:Hide() else RCLeader.MainFrame:Show() end
    end
end
