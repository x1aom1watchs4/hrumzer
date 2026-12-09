-- TERMINAL WATCH OS — minimal launcher-style watchface
-- Experimental for Xiaomi Watch S4 41 mm. START currently tests touch only.

local lvgl = require("lvgl")
local W, H = lvgl.HOR_RES(), lvgl.VER_RES()
local BLACK, WHITE, GREEN, GREY = 0x050505, 0xF2F2F2, 0x48D878, 0xA0A0A0

local screen = lvgl.Object(nil, {
    w = W, h = H,
    bg_color = BLACK, bg_opa = lvgl.OPA(100),
    border_width = 0, pad_all = 0
})
screen:clear_flag(lvgl.FLAG.SCROLLABLE)

local title = screen:Label {
    x = 35, y = 104, w = W - 70, h = 36,
    align = lvgl.ALIGN.CENTER,
    text = "ПРИЛОЖЕНИЕ",
    text_color = WHITE,
    text_font = lvgl.Font("misansw regular", 23),
    bg_opa = lvgl.OPA(0), border_width = 0, pad_all = 0
}

local start = screen:Label {
    x = math.floor((W - 156) / 2),
    y = math.floor((H - 156) / 2) - 2,
    w = 156, h = 156,
    align = lvgl.ALIGN.CENTER,
    text = "START",
    text_color = BLACK,
    text_font = lvgl.Font("misansw regular", 30),
    bg_color = GREEN, bg_opa = lvgl.OPA(100),
    border_width = 0, radius = 78, pad_all = 8
}
start:add_flag(lvgl.FLAG.CLICKABLE)
start:onevent(lvgl.EVENT.CLICKED, function()
    -- No reboot or app launch is claimed until a supported API is verified.
    start:set { text = "OK" }
end)

local version = screen:Label {
    x = 30, y = H - 91, w = W - 60, h = 24,
    align = lvgl.ALIGN.CENTER,
    text = "Поддерживаемая версия",
    text_color = GREY,
    text_font = lvgl.Font("misansw regular", 13),
    bg_opa = lvgl.OPA(0), border_width = 0, pad_all = 0
}
local device = screen:Label {
    x = 24, y = H - 65, w = W - 48, h = 24,
    align = lvgl.ALIGN.CENTER,
    text = "S4 41 мм · HyperOS 3.2.76*",
    text_color = GREY,
    text_font = lvgl.Font("misansw regular", 12),
    bg_opa = lvgl.OPA(0), border_width = 0, pad_all = 0
}

return screen
