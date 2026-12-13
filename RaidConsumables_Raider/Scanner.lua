local function GetItemIDFromLink(link)
    if not link then return nil end
    local id = string.match(link, "item:(%d+)")
    if id then return tonumber(id) end
    return nil
end

function RCRaider:ScanBagSet(bagIDs)
    local counts, icons = {}, {}
    local configured = self:GetTrackedIDs()

    local bagIndex, bagID, slot
    for bagIndex, bagID in ipairs(bagIDs) do
        local slots = GetContainerNumSlots(bagID) or 0
        for slot = 1, slots do
            local texture, stackCount = GetContainerItemInfo(bagID, slot)
            if texture then
                local itemID = GetItemIDFromLink(GetContainerItemLink(bagID, slot))
                if itemID and configured[itemID] then
                    counts[itemID] = (counts[itemID] or 0) + (stackCount or 1)
                    icons[itemID] = texture
                end
            end
        end
    end
    return counts, icons
end

function RCRaider:ScanInventory()
    local bags = { 0, 1, 2, 3, 4 }
    self.InventoryCounts, self.InventoryIcons = self:ScanBagSet(bags)
end

function RCRaider:GetCombinedCounts()
    local combined = {}
    local key, value
    for key, value in pairs(self.InventoryCounts or {}) do combined[key] = value end
    local bankItems = self.DB and self.DB.bank and self.DB.bank.items or {}
    for key, value in pairs(bankItems) do
        combined[tonumber(key) or key] = (combined[tonumber(key) or key] or 0) + value
    end
    return combined
end

function RCRaider:GetItemIcon(itemID)
    if self.InventoryIcons and self.InventoryIcons[itemID] then
        return self.InventoryIcons[itemID]
    end
    if GetItemIcon then
        local icon = GetItemIcon(itemID)
        if icon then return icon end
    end
    local name, link, quality, itemLevel, minLevel, itemType, subType, stackCount, equipLoc, texture = GetItemInfo(itemID)
    return texture or "Interface\\Icons\\INV_Misc_QuestionMark"
end
