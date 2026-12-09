-- TERMINAL WATCH OS — minimal S4 41 mm Lua face
-- START is a touch-test only. It does not reboot the watch or launch an app.

local lvgl = require("lvgl")
local width = lvgl.HOR_RES()
local height = lvgl.VER_RES()
local active_subscriptions = {}

local BLACK = 0x000000
local WHITE = 0xF4FFF7
local GREEN = 0x65FF9A
local MUTED = 0x789184

local screen = lvgl.Object(nil, {
    w = width, h = height,
    bg_color = BLACK, bg_opa = lvgl.OPA(100),
    border_width = 0, pad_all = 0
})
screen:clear_flag(lvgl.FLAG.SCROLLABLE)

local function make_label(y, value, size, color, label_height)
    return screen:Label {
        x = 12, y = y, w = width - 24, h = label_height,
        align = lvgl.ALIGN.CENTER,
        text = value,
        text_color = color,
        text_font = lvgl.Font("misansw regular", size),
        bg_opa = lvgl.OPA(0),
        border_width = 0,
        pad_all = 0
    }
end

-- No header, no frames, no decorative status panel.
local time_label = make_label(91, "--:--", 82, WHITE, 100)
local date_label = make_label(190, "-- / --", 15, MUTED, 24)

-- Primary action: deliberately dominant and centered.
local button = screen:Label {
    x = math.floor((width - 300) / 2),
    y = 247, w = 300, h = 104,
    align = lvgl.ALIGN.CENTER,
    text = "START",
    text_color = BLACK,
    text_font = lvgl.Font("misansw regular", 34),
    bg_color = GREEN,
    bg_opa = lvgl.OPA(100),
    border_width = 0,
    radius = 52,
    pad_all = 8
}
button:add_flag(lvgl.FLAG.CLICKABLE)

local battery_label = make_label(378, "--%", 13, MUTED, 22)
button:onevent(lvgl.EVENT.CLICKED, function()
    -- Honest feedback only: this face has no documented reboot/app-launch API.
    button:set { text = "PRESSED" }
end)

local values = { hour = nil, minute = nil, day = nil, month = nil }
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
    subscribe("timeHour", time_label, function(value)
        values.hour = value
        if values.minute ~= nil then
            time_label:set { text = string.format("%02d:%02d", values.hour, values.minute) }
        end
    end)
    subscribe("timeMinute", time_label, function(value)
        values.minute = value
        if values.hour ~= nil then
            time_label:set { text = string.format("%02d:%02d", values.hour, values.minute) }
        end
    end)
    subscribe("dateDay", date_label, function(value)
        values.day = value
        if values.month ~= nil then
            date_label:set { text = string.format("%02d.%02d", values.day, values.month) }
        end
    end)
    subscribe("dateMonth", date_label, function(value)
        values.month = value
        if values.day ~= nil then
            date_label:set { text = string.format("%02d.%02d", values.day, values.month) }
        end
    end)
    subscribe("systemStatusBattery", battery_label, function(value)
        if value < 0 then value = 0 end
        if value > 100 then value = 100 end
        battery_label:set { text = string.format("%d%%", value) }
    end)
end

return screen
