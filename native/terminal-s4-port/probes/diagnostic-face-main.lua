-- TERMINAL WATCH OS — O63 read-only module probe face.
-- Only pcall(require, module_name) is used. No module functions are called.
-- No shell commands, file writes, app registration, settings changes, or reboot.

local lvgl = require("lvgl")
local W, H = lvgl.HOR_RES(), lvgl.VER_RES()

local root = lvgl.Object(nil, {
    w = W,
    h = H,
    bg_color = 0x050505,
    bg_opa = lvgl.OPA(100),
    border_width = 0,
    pad_all = 0
})
root:clear_flag(lvgl.FLAG.SCROLLABLE)

local modules = {
    "activity",
    "dataman",
    "topic",
    "animengine",
    "navigator",
    "vibrator",
    "screen"
}

local results = {}
for i, name in ipairs(modules) do
    local ok, value = pcall(require, name)
    results[i] = {
        name = name,
        available = ok,
        value_type = ok and type(value) or "error"
    }
end

local font = lvgl.Font("MiSans-Regular", 17)
local bold = lvgl.Font("MiSans-Demibold", 20)

lvgl.Label(root, {
    x = 0, y = 44, width = W,
    text = "O63 MODULE CHECK",
    text_color = 0xFFFFFF,
    text_font = bold,
    text_align = lvgl.ALIGN.TOP_MID
})

lvgl.Label(root, {
    x = 0, y = 76, width = W,
    text = "READ-ONLY · REQUIRE ONLY",
    text_color = 0x63D98B,
    text_font = font,
    text_align = lvgl.ALIGN.TOP_MID
})

for i, result in ipairs(results) do
    local y = 120 + (i - 1) * 35
    local status = result.available and "AVAILABLE" or "NOT FOUND"
    local color = result.available and 0x63D98B or 0xFF7777
    lvgl.Label(root, {
        x = 70, y = y, width = 190,
        text = result.name,
        text_color = 0xEEEEEE,
        text_font = font,
        text_align = lvgl.ALIGN.TOP_LEFT
    })
    lvgl.Label(root, {
        x = 250, y = y, width = 150,
        text = status,
        text_color = color,
        text_font = font,
        text_align = lvgl.ALIGN.TOP_LEFT
    })
end

lvgl.Label(root, {
    x = 20, y = 390, width = W - 40,
    text = "No system changes were made.",
    text_color = 0xAAAAAA,
    text_font = font,
    text_align = lvgl.ALIGN.TOP_MID
})

return root
