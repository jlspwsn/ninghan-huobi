local addonName, addon = ...
local config = addon.Config
local UI = addon.UI

addon.CurrencyRows = {}

function addon:UpdateCurrencyList()
    for _, row in ipairs(self.CurrencyRows) do row:Hide() end
    local count = #config.TargetCurrencyIDs

    for i, data in ipairs(config.TargetCurrencyIDs) do
        local id = data.id
        local last = data.lastValue
        if not self.CurrencyRows[i] then
            self.CurrencyRows[i] = self:CreateCurrencyRow(UI.MainFrame, i)
        end
        local row = self.CurrencyRows[i]
        local _, cur, icon = GetCurrencyInfo(id)
        cur = cur or 0
        icon = icon or "Interface\\Icons\\INV_Misc_Coin_01"

        row.text:SetText(data.name .. ": |cffFFFF00" .. cur .. "|r")
        row.icon:SetTexture(icon)
        row:Show()

        if last ~= 0 and cur ~= last then
            self:PlayValueAnim(row.animText, cur - last)
        end
        config.TargetCurrencyIDs[i].lastValue = cur
    end

    local height = config.TITLE_HEIGHT + (count * config.ROW_HEIGHT) + config.PADDING*2
    UI.MainFrame:SetHeight(height)
end

function addon:Init()
    self:CreateMainFrame()
    self:CreateTitleFrame(UI.MainFrame)
    self:CreateCloseButton(UI.MainFrame)

    local e = CreateFrame("Frame")
    e:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
    e:SetScript("OnEvent", function()
        C_Timer.After(0.1, function() self:UpdateCurrencyList() end)
    end)

    C_Timer.After(1, function()
        self:UpdateCurrencyList()
        DEFAULT_CHAT_FRAME:AddMessage("|cffFFFF00货币监控助手:|r 已加载成功", 1,1,0)
    end)
end

-- 安全启动
local e = CreateFrame("Frame")
e:RegisterEvent("ADDON_LOADED")
e:SetScript("OnEvent", function(_,_,name)
    if name == addonName then
        e:UnregisterEvent("ADDON_LOADED")
        addon:Init()
    end
end)