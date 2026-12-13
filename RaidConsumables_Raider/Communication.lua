local function SplitString(value, separator)
    local result = {}
    local pattern = "([^" .. separator .. "]+)"
    local part
    for part in string.gmatch(value or "", pattern) do table.insert(result, part) end
    return result
end

function RCRaider:SendGuildMessage(payload)
    if SendAddonMessage then
        SendAddonMessage(self.Config.PREFIX, payload, "GUILD")
    end
end

function RCRaider:BuildReportPayload()
    local totals = self:GetCombinedCounts()
    local items = self:GetConfiguredItems()
    local parts = {}
    local i, item
    for i, item in ipairs(items) do
        table.insert(parts, tostring(item.id) .. "=" .. tostring(totals[item.id] or 0))
    end
    return table.concat(parts, ",")
end

function RCRaider:SendReport(sessionID, leaderName)
    local playerName = UnitName("player")
    local classToken = self:GetClassToken()
    local roleKey = self:GetRole() or "NONE"
    local report = self:BuildReportPayload()
    local header = "DATA:" .. sessionID .. ":" .. leaderName .. ":" .. playerName .. ":" .. classToken .. ":" .. roleKey .. ":"
    local maxText = 150
    local chunks = {}
    local pos = 1
    while pos <= string.len(report) do
        table.insert(chunks, string.sub(report, pos, pos + maxText - 1))
        pos = pos + maxText
    end
    if table.getn(chunks) == 0 then table.insert(chunks, "") end
    local i, chunk
    for i, chunk in ipairs(chunks) do
        self:SendGuildMessage(header .. tostring(i) .. ":" .. tostring(table.getn(chunks)) .. ":" .. chunk)
    end
end

function RCRaider:OnAddonMessage(prefix, message, channel, sender)
    if prefix ~= self.Config.PREFIX or channel ~= "GUILD" or not message then return end
    local fields = SplitString(message, ":")
    if fields[1] == "REQ" and fields[2] and fields[3] then
        local sessionID, leaderName = fields[2], fields[3]
        if UnitName("player") == leaderName then return end
        if not self.ReportQueue then self.ReportQueue = {} end
        table.insert(self.ReportQueue, { sessionID = sessionID, leaderName = leaderName })
        if not self.ReportSendAt then
            self.ReportSendAt = GetTime() + math.random(self.Config.RESPONSE_DELAY_MIN, self.Config.RESPONSE_DELAY_MAX)
        end
    end
end

function RCRaider:UpdateCommunication()
    if self.ReportQueue and table.getn(self.ReportQueue) > 0 and self.ReportSendAt and GetTime() >= self.ReportSendAt then
        local queued = table.remove(self.ReportQueue, 1)
        self:SendReport(queued.sessionID, queued.leaderName)
        if table.getn(self.ReportQueue) > 0 then
            self.ReportSendAt = GetTime() + 0.5
        else
            self.ReportSendAt = nil
        end
    end
end
