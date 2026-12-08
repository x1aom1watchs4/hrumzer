-- TERMINAL WATCH OS — visual/touch prototype
-- Target: Xiaomi Watch S4 41 mm.
-- This source is intentionally not wired to reboot, shell, or privileged APIs.

local lvgl = require("lvgl")

local width = lvgl.HOR_RES()
local height = lvgl.VER_RES()

local function make_screen()
    local screen = lvgl.Object(nil, {
        w = width,
        h = height,
        bg_color = 0x000000,
        bg_opa = lvgl.OPA(100),
        border_width = 0,
        pad_all = 0
    })
    screen:clear_flag(lvgl.FLAG.SCROLLABLE)
    return screen
end

local function safe_time()
    if os and os.date then
        local ok, value = pcall(os.date, "%H:%M")
        if ok and value then return value end
    end
    return "--:--"
end

local function entry()
    local screen = make_screen()
    local status

    local function label(y, value, font_size, color)
        return screen:Label {
            x = 0,
            y = y,
            w = width,
            h = font_size + 12,
            align = lvgl.ALIGN.CENTER,
            text = value,
            text_color = color,
            text_font = lvgl.Font("misansw regular", font_size)
        }
    end

    label(52, "TERMINAL", 25, "#20ff70")
    label(88, "WATCH OS / S4", 14, "#70a982")
    label(157, safe_time(), 48, "#e8fff0")
    label(211, "DATE: -- / -- / ----", 14, "#70a982")
    label(245, "BATTERY: UNAVAILABLE", 13, "#70a982")

    local button = screen:Label {
        x = math.floor((width - 210) / 2),
        y = 310,
        w = 210,
        h = 58,
        align = lvgl.ALIGN.CENTER,
        text = "[ START ]",
        text_color = "#20ff70",
        text_font = lvgl.Font("misansw regular", 25),
        bg_color = 0x07190d,
        bg_opa = lvgl.OPA(100),
        border_width = 2,
        border_color = 0x20ff70,
        radius = 12,
        pad_all = 8
    }

    button:add_flag(lvgl.FLAG.CLICKABLE)

    status = label(390, "READY / TOUCH START", 13, "#20ff70")

    button:onevent(lvgl.EVENT.CLICKED, function()
        status:set { text = "TOUCH OK / ACTION NOT ENABLED" }
    end)

    -- Keep the screen object alive for the lifetime of the face.
    return screen
end

entry()
