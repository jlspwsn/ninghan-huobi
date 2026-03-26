local addonName, addon = ...
local config = addon.Config

function addon:CreateAnimText(parentFrame)
    local animText = parentFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormalHuge")
    animText:SetFont(config.Font.Path, config.Font.Size, "OUTLINE")
    animText:SetShadowOffset(1, -1)
    animText:SetShadowColor(0,0,0,0.8)
    animText:SetPoint("LEFT", parentFrame.text, "RIGHT", 5, 0)
    animText:SetAlpha(0)
    return animText
end

function addon:PlayValueAnim(animText, changeValue)
    if animText.animGroup then animText.animGroup:Stop() end

    if changeValue > 0 then
        animText:SetText("+" .. changeValue)
        animText:SetTextColor(0,1,0)
    else
        animText:SetText(changeValue)
        animText:SetTextColor(1,0.4,0.4)
    end

    local g = animText:CreateAnimationGroup()
    g:SetLooping("NONE")
    g:SetScript("OnFinished", function()
        animText:SetAlpha(0)
        animText:SetPoint("LEFT", animText:GetParent().text, "RIGHT", 5, 0)
    end)

    local a1 = g:CreateAnimation("Alpha")
    a1:SetFromAlpha(0) a1:SetToAlpha(1) a1:SetDuration(0.3) a1:SetOrder(1) a1:SetSmoothing("IN")

    local a2 = g:CreateAnimation("Alpha")
    a2:SetFromAlpha(1) a2:SetToAlpha(1) a2:SetDuration(config.ANIM_DURATION-1.2) a2:SetOrder(2)

    local a3 = g:CreateAnimation("Alpha")
    a3:SetFromAlpha(1) a3:SetToAlpha(0) a3:SetDuration(0.9) a3:SetOrder(3) a3:SetSmoothing("OUT")

    local move = g:CreateAnimation("Translation")
    move:SetOffset(0, config.ANIM_OFFSET_Y)
    move:SetDuration(config.ANIM_DURATION)
    move:SetOrder(1)
    move:SetSmoothing("IN_OUT")

    animText.animGroup = g
    g:Play()
end