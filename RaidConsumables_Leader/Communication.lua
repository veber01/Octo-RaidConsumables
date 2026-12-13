function RCLeader:SendGuildMessage(payload)
    SendAddonMessage(self.Config.PREFIX, payload, "GUILD")
end

function RCLeader:StartSync()
    if not IsInGuild or not IsInGuild() then
        self:Print("You must be in a guild to synchronize.")
        return
    end
    local playerName = UnitName("player")
    self.SessionID = tostring(time()) .. tostring(math.random(100, 999))
    self.SessionStarted = GetTime()
    self.SessionTimedOut = false
    self.Responses = {}
    self.Chunks = {}
    self:RefreshGuildRoster()
    self:SendGuildMessage("REQ:" .. self.SessionID .. ":" .. playerName)
    self:UpdateUI()
    self:Print("Guild synchronization request sent.")
end

function RCLeader:ParseReport(report)
    local result = {}
    local pair
    for pair in string.gmatch(report or "", "([^,]+)") do
        local id, count = string.match(pair, "^(%d+)=(%d+)$")
        if id and count then result[tonumber(id)] = tonumber(count) end
    end
    return result
end

function RCLeader:OnAddonMessage(prefix, message, channel, sender)
    if prefix ~= self.Config.PREFIX or channel ~= "GUILD" or not message then return end
    local fields = {}
    local start = 1
    local delimiter
    while true do
        delimiter = string.find(message, ":", start, true)
        if not delimiter then
            table.insert(fields, string.sub(message, start))
            break
        end
        table.insert(fields, string.sub(message, start, delimiter - 1))
        start = delimiter + 1
    end
    if fields[1] ~= "DATA" or not self.SessionID then return end

    -- DATA:session:leader:player:class:role:part:total:payload
    local sessionID, target, playerName, classToken, roleKey = fields[2], fields[3], fields[4], fields[5], fields[6]
    local part, total, payload = tonumber(fields[7]), tonumber(fields[8]), fields[9] or ""
    if sessionID ~= self.SessionID or target ~= UnitName("player") then return end
    if not sender or sender ~= playerName or not part or not total then return end

    self.Chunks[playerName] = self.Chunks[playerName] or { parts = {}, total = total, class = classToken, role = roleKey }
    local entry = self.Chunks[playerName]
    if entry.total ~= total or part < 1 or part > total then return end
    entry.parts[part] = payload

    local received = 0
    local i
    for i = 1, total do if entry.parts[i] then received = received + 1 end end
    if received == total then
        local combined = table.concat(entry.parts, "")
        self.Responses[playerName] = { class = classToken, role = self:ResolveRole(roleKey, classToken), items = self:ParseReport(combined), receivedAt = time() }
        self.Chunks[playerName] = nil
        self:SaveHistory(playerName, self.Responses[playerName])
        self:UpdateUI()
    end
end

-- True if the guild roster says this member is below the minimum level.
function RCLeader:IsBelowMinLevel(name)
    local member = self.GuildMembers and self.GuildMembers[name]
    local level = member and member.level
    return level ~= nil and level > 0 and level < (self.Config.MIN_LEVEL or 60)
end

-- Persist the latest scan of a raider (SavedVariable RCLeaderDB.history).
function RCLeader:SaveHistory(name, response)
    if not response or not self.DB or self:IsBelowMinLevel(name) then return end
    local member = self.GuildMembers and self.GuildMembers[name]
    local items = {}
    local id, count
    for id, count in pairs(response.items) do items[id] = count end
    self.DB.history[name] = {
        class = response.class,
        role = response.role,
        level = member and member.level,
        items = items,
        scannedAt = response.receivedAt or time(),
    }
end

-- Use the role the raider reported; if it is missing/unknown, fall back to the
-- fixed class -> role mapping from Config.CLASS_ROLES.
function RCLeader:ResolveRole(roleKey, classToken)
    if roleKey and self.Config.ROLE_ITEMS[roleKey] then return roleKey end
    local fallback = self.Config.CLASS_ROLES[classToken]
    if fallback and self.Config.ROLE_ITEMS[fallback] then return fallback end
    return nil
end

function RCLeader:GetRoleLabel(roleKey)
    local i, role
    for i, role in ipairs(self.Config.ROLES) do
        if role.key == roleKey then return role.label end
    end
    return "No role"
end
