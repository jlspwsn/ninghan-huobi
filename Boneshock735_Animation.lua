local addonName, addon = ...
local config = addon.Config

-- 全局默认配置（兜底用，防止Config缺失关键参数）
local DEFAULT_CONFIG = {
    ANIM_DURATION = 2.5,   -- 动画总时长默认值
    ANIM_OFFSET_Y = 15,    -- Y轴偏移默认值
    Font = {
        Path = "Fonts\\ARIALN.TTF",  -- WoW内置默认字体
        Size = 14                   -- 默认字体大小
    }
}

-- 安全获取配置值（优先用自定义配置，缺失则用默认值）
local function getConfigValue(key, subKey)
    if subKey then
        return config[key] and config[key][subKey] or DEFAULT_CONFIG[key][subKey]
    end
    return config[key] or DEFAULT_CONFIG[key]
end

--- 创建动画文本控件
---@param parentFrame table 父容器控件
---@return table|nil 动画文本控件
function addon:CreateAnimText(parentFrame)
    -- 校验父控件有效性
    if not parentFrame or not parentFrame.CreateFontString then
        print(format("[%s] 错误：创建动画文本失败，父控件无效", addonName))
        return nil
    end

    local animText = parentFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormalHuge")
    -- 字体配置（兜底处理）
    local fontPath = getConfigValue("Font", "Path")
    local fontSize = getConfigValue("Font", "Size")
    animText:SetFont(fontPath, fontSize, "OUTLINE")
    animText:SetShadowOffset(1, -1)
    animText:SetShadowColor(0, 0, 0, 0.8)
    
    -- 文本定位（兼容父控件无text子控件的情况）
    local anchorFrame = parentFrame.text or parentFrame
    animText:SetPoint("LEFT", anchorFrame, "RIGHT", 5, 0)
    animText:SetAlpha(0)

    return animText
end

--- 播放数值变化动画
---@param animText table 动画文本控件
---@param changeValue number 数值变化量（正数=增益，负数=消耗）
function addon:PlayValueAnim(animText, changeValue)
    -- 核心参数校验
    if not animText or not animText.SetText then
        print(format("[%s] 错误：播放动画失败，动画文本控件无效", addonName))
        return
    end
    if changeValue == nil or changeValue == 0 then
        return -- 无数值变化时直接跳过
    end

    -- 停止已有动画（避免动画叠加）
    if animText.animGroup then
        animText.animGroup:Stop()
    end

    -- 设置文本内容和颜色
    if changeValue > 0 then
        animText:SetText("+" .. changeValue)
        animText:SetTextColor(0, 1, 0) -- 绿色：增益
    else
        animText:SetText(tostring(changeValue))
        animText:SetTextColor(1, 0.4, 0.4) -- 浅红：消耗
    end

    -- 动画参数计算（强制保证时长为正）
    local animDuration = getConfigValue("ANIM_DURATION")
    animDuration = math.max(animDuration, 1.3) -- 最小时长（保证a2有有效时长）
    local animOffsetY = getConfigValue("ANIM_OFFSET_Y")
    local a2Duration = math.max(animDuration - 1.2, 0.1) -- 中间保持阶段时长（最小0.1秒）

    -- 创建动画组
    local animGroup = animText:CreateAnimationGroup()
    animGroup:SetLooping("NONE")
    -- 动画结束后重置状态
    animGroup:SetScript("OnFinished", function()
        animText:SetAlpha(0)
        -- 重置位置（兼容父控件无text子控件）
        local anchorFrame = animText:GetParent().text or animText:GetParent()
        animText:SetPoint("LEFT", anchorFrame, "RIGHT", 5, 0)
    end)

    -- 透明度动画1：淡入（0→1，0.3秒）
    local alphaIn = animGroup:CreateAnimation("Alpha")
    alphaIn:SetFromAlpha(0)
    alphaIn:SetToAlpha(1)
    alphaIn:SetDuration(0.3)
    alphaIn:SetOrder(1)
    alphaIn:SetSmoothing("IN")

    -- 透明度动画2：保持（1→1，中间阶段）
    local alphaHold = animGroup:CreateAnimation("Alpha")
    alphaHold:SetFromAlpha(1)
    alphaHold:SetToAlpha(1)
    alphaHold:SetDuration(a2Duration)
    alphaHold:SetOrder(2)

    -- 透明度动画3：淡出（1→0，0.9秒）
    local alphaOut = animGroup:CreateAnimation("Alpha")
    alphaOut:SetFromAlpha(1)
    alphaOut:SetToAlpha(0)
    alphaOut:SetDuration(0.9)
    alphaOut:SetOrder(3)
    alphaOut:SetSmoothing("OUT")

    -- 位移动画：向上飘移（全程）
    local translation = animGroup:CreateAnimation("Translation")
    translation:SetOffset(0, animOffsetY)
    translation:SetDuration(animDuration)
    translation:SetOrder(1)
    translation:SetSmoothing("IN_OUT")

    -- 绑定动画组并播放（强制初始化Alpha避免起点异常）
    animText.animGroup = animGroup
    animText:SetAlpha(1)
    animGroup:Play()
end
