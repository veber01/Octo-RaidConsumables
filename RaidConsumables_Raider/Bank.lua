function RCRaider:ScanBank()
    if not self.DB then return end
    local bankBags = { -1 }
    local purchased = GetNumBankSlots and GetNumBankSlots() or 0
    local bagID
    for bagID = 5, 4 + purchased do
        table.insert(bankBags, bagID)
    end
    local counts = self:ScanBagSet(bankBags)
    self.DB.bank.items = counts
    self.DB.bank.lastScan = time()
    self.BankOpen = true
end

function RCRaider:GetBankAgeText()
    local stamp = self.DB and self.DB.bank and self.DB.bank.lastScan or 0
    if not stamp or stamp == 0 then return "Never scanned" end
    return date("%Y-%m-%d %H:%M", stamp)
end
