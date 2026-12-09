-- TERMINAL WATCH OS — S4 41 mm experimental Lua face
-- START is a touch-test only. It does not reboot the watch or launch an app.

local lvgl = require("lvgl")
local width = lvgl.HOR_RES()
local height = lvgl.VER_RES()
local active_subscriptions = {}

local BLACK = 0x000000
local WHITE = 0xE8FFF0
local GREEN = 0x65FF9A
local MUTED = 0x71927D
local DIM = 0x183A28

local screen = lvgl.Object(nil, {
    w = width, h = height,
    bg_color = BLACK, bg_opa = lvgl.OPA(100),
    border_width = 0, pad_all = 0
})
screen:clear_flag(lvgl.FLAG.SCROLLABLE)

local function label(x, y, w, h, value, size, color, align)
    return screen:Label {
        x = x, y = y, w = w, h = h,
        align = align or lvgl.ALIGN.CENTER,
        text = value,
        text_color = color,
        text_font = lvgl.Font("misansw regular", size),
        bg_color = BLACK,\n        bg_opa = lvgl.OPA(100),
        border_width = 0,
        pad_all = 0
    }
end

-- Dynamic text is rendered by Lua over a matching static terminal skin.
label(32, 54, width - 64, 24, "TERMINAL WATCH OS", 15, GREEN)
local time_label = label(26, 132, width - 52, 94, "--:--", 76, WHITE)
local date_label = label(46, 218, width - 92, 24, "--.--.----", 15, MUTED)

local button = screen:Label {
    x = math.floor((width - 292) / 2),
    y = 273, w = 292, h = 82,
    align = lvgl.ALIGN.CENTER,
    text = "START",
    text_color = BLACK,
    text_font = lvgl.Font("misansw regular", 31),
    bg_color = GREEN,
    bg_opa = lvgl.OPA(100),
    border_width = 0,
    radius = 41,
    pad_all = 8
}
button:add_flag(lvgl.FLAG.CLICKABLE)

local battery_label = label(44, 377, width - 88, 20, "BAT --%", 13, GREEN)
local status_label = label(44, 401, width - 88, 18, "SYSTEM READY", 11, MUTED)

button:onevent(lvgl.EVENT.CLICKED, function()
    -- Honest feedback only: no documented third-party reboot/launch API here.
    button:set { text = "PRESSED" }
    status_label:set { text = "TOUCH RECEIVED" }
end)

local values = { hour = nil, minute = nil, day = nil, month = nil, year = nil }
local function decode(raw)
    if type(raw) ~= "number" or raw == 2147483647 then return nil end
    return raw // 256
end

local function subscribe(key, target, callback)
    local ok, token = pcall(dataman.subscribe, key, target, function(obj, raw)
        local value = decode(raw)
        if value ~= nil then callback(value) end
    end)
    if ok and token ~= nil then
        active_subscriptions[#active_subscriptions + 1] = token
    end
end

local ok_module, dataman = pcall(require, "dataman")
if ok_module and type(dataman) == "table" and type(dataman.subscribe) == "function" then
    local function update_time()
        if values.hour ~= nil and values.minute ~= nil then
            time_label:set { text = string.format("%02d:%02d", values.hour, values.minute) }
        end
    end
    local function update_date()
        if values.day ~= nil and values.month ~= nil then
            date_label:set { text = string.format("%02d.%02d", values.day, values.month) }
        end
    end
    subscribe("timeHour", time_label, function(v) values.hour = v; update_time() end)
    subscribe("timeMinute", time_label, function(v) values.minute = v; update_time() end)
    subscribe("dateDay", date_label, function(v) values.day = v; update_date() end)
    subscribe("dateMonth", date_label, function(v) values.month = v; update_date() end)
    subscribe("systemStatusBattery", battery_label, function(v)
        if v < 0 then v = 0 end
        if v > 100 then v = 100 end
        battery_label:set { text = string.format("BAT %02d%%", v) }
    end)
end

return screen
