local addonName, addon = ...
local config = addon.Config
addon.UI = {}

function addon:CreateMainFrame()
    local f = CreateFrame("Frame", "CurrencyMonitorPanel", UIParent)
    f:SetWidth(config.WINDOW_WIDTH)
    f:SetHeight(100)
    f:SetPoint("CENTER", UIParent, "CENTER", -200, 0)
    f:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        tile = true, tileSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    })
    f:SetBackdropColor(0, 0, 0, config.FIXED_OPACITY)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:Show()
    addon.UI.MainFrame = f
    return f
end

function addon:CreateTitleFrame(parent)
    local title = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -10)
    title:SetText("货币监控面板")
    title:SetTextColor(1,1,0)
    addon.UI.TitleFrame = title
    return title
end

function addon:CreateCloseButton(parent)
    local closeBtn = CreateFrame("Frame", nil, parent)
    closeBtn:SetSize(20, 20)
    closeBtn:SetPoint("TOPRIGHT", -4, -4)
    closeBtn:EnableMouse(true)

    local closeIcon = closeBtn:CreateTexture(nil, "ARTWORK")
    closeIcon:SetAllPoints(closeBtn)
    closeIcon:SetTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    closeIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    local closeHighlight = closeBtn:CreateTexture(nil, "HIGHLIGHT")
    closeHighlight:SetAllPoints(closeBtn)
    closeHighlight:SetTexture("Interface\\Buttons\\UI-Button-Highlight")
    closeHighlight:SetBlendMode("ADD")
    closeHighlight:SetAlpha(0.5)

    closeBtn:SetScript("OnMouseUp", function(_, button)
        if button == "LeftButton" then parent:Hide() end
    end)
    closeBtn:SetScript("OnEnter", function()
        GameTooltip:SetOwner(closeBtn, "ANCHOR_BOTTOM")
        GameTooltip:SetText("关闭货币监控面板", 1,1,1)
        GameTooltip:Show()
    end)
    closeBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    addon.UI.CloseButton = closeBtn
    return closeBtn
end

function addon:CreateCurrencyRow(parent, index)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(config.WINDOW_WIDTH - 20, config.ROW_HEIGHT)
    row:SetPoint("TOPLEFT", config.PADDING, -config.TITLE_HEIGHT - (index-1)*config.ROW_HEIGHT)

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18,18)
    icon:SetPoint("LEFT")
    icon:SetTexCoord(0.08,0.92,0.08,0.92)

    local text = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    text:SetTextColor(1,1,1)

    row.animText = self:CreateAnimText(row)
    row.icon = icon
    row.text = text
    return row
end