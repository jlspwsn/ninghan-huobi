local addonName, addon = ...
BoneshockDB = BoneshockDB or {}

addon.Config = {
    TargetCurrencyIDs = {
        {id = 1273, name = "破碎命运印记", lastValue = 0},
        {id = 1220, name = "职业大厅资源", lastValue = 0},
        {id = 1533, name = "觉醒精华", lastValue = 0},
        {id = 7601, name = "Brozen", lastValue = 0},
    },
    ROW_HEIGHT = 24,
    TITLE_HEIGHT = 40,
    PADDING = 10,
    WINDOW_WIDTH = 240,
    FIXED_OPACITY = 0,
    ANIM_DURATION = 5,
    ANIM_OFFSET_Y = -8,
    Font = {
        Path = "Fonts\\ARKai_T.ttf",
        Size = 12,
    }
}