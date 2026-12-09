-- TERMINAL WATCH OS — minimalist S4 41 mm Lua prototype
-- 466x466 circular layout. START is currently a touch-test only.
-- It does not reboot the watch or launch an app.

local lvgl = require("lvgl")
local width = lvgl.HOR_RES()
local height = lvgl.VER_RES()
local active_subscriptions = {}

local C = {
    bg = 0x000000,
    green = 0x65FF9A,
    white = 0xF2FFF6,
    muted = 0x779182,
    track = 0x183323
}

local function make_screen()
    local screen = lvgl.Object(nil, {
        w = width, h = height,
        bg_color = C.bg, bg_opa = lvgl.OPA(100),
        border_width = 0, pad_all = 0
    })
    screen:clear_flag(lvgl.FLAG.SCROLLABLE)
    return screen
end

local function entry()
    local screen = make_screen()

    local function label(y, value, font_size, color, h)
        return screen:Label {
            x = 18, y = y, w = width - 36, h = h or (font_size + 12),
            align = lvgl.ALIGN.CENTER, text = value,
            text_color = color,
            text_font = lvgl.Font("misansw regular", font_size)
        }
    end

    -- Quiet title; the clock is the visual focus.
    label(64, "TERMINAL", 14, C.green, 22)

    local time_label = label(133, "--:--", 76, C.white, 88)
    local date_label = label(224, "-- / --", 15, C.muted, 24)

    local battery_label = label(263, "BATTERY  --%", 12, C.muted, 19)
    local bar_x = 163
    local bar_y = 289
    local bar_w = width - 326
    lvgl.Object(screen, {
        x = bar_x, y = bar_y, w = bar_w, h = 3,
        bg_color = C.track, bg_opa = lvgl.OPA(100),
        border_width = 0, radius = 2
    })
    local bar_fill = lvgl.Object(screen, {
        x = bar_x, y = bar_y, w = 1, h = 3,
        bg_color = C.green, bg_opa = lvgl.OPA(100),
        border_width = 0, radius = 2
    })

    -- Large, obvious primary action.
    local button = screen:Label {
        x = math.floor((width - 250) / 2),
        y = 321, w = 250, h = 72,
        align = lvgl.ALIGN.CENTER,
        text = "START",
        text_color = 0x000000,
        text_font = lvgl.Font("misansw regular", 27),
        bg_color = C.green,
        bg_opa = lvgl.OPA(100),
        border_width = 0,
        radius = 36,
        pad_all = 8
    }
    button:add_flag(lvgl.FLAG.CLICKABLE)

    local status = label(411, "READY", 10, C.muted, 16)
    local values = { hour = nil, minute = nil, day = nil, month = nil }
    local received = {}
    local received_count = 0
    local expected_count = 5
    local api_errors = 0

    local function update_status()
        local suffix = api_errors > 0 and string.format("  /  ERR %d", api_errors) or ""
        status:set { text = string.format("DATA %d/%d%s", received_count, expected_count, suffix) }
    end

    button:onevent(lvgl.EVENT.CLICKED, function()
        button:set { text = "STARTED" }
        status:set { text = "TOUCH RECEIVED" }
    end)

    local ok_module, dataman = pcall(require, "dataman")
    if not ok_module or type(dataman) ~= "table" or type(dataman.subscribe) ~= "function" then
        status:set { text = "DATA UNAVAILABLE" }
        return screen
    end

    local function decode(raw)
        if type(raw) ~= "number" or raw == 2147483647 then return nil end
        return raw // 256
    end

    local function mark_received(key)
        if not received[key] then
            received[key] = true
            received_count = received_count + 1
        end
        update_status()
    end

    local function render_time()
        if values.hour ~= nil and values.minute ~= nil then
            time_label:set { text = string.format("%02d:%02d", values.hour, values.minute) }
        end
    end

    local function render_date()
        if values.day ~= nil and values.month ~= nil then
            date_label:set { text = string.format("%02d.%02d", values.day, values.month) }
        end
    end

    local function subscribe(key, target, on_value)
        local ok, token = pcall(dataman.subscribe, key, target, function(obj, raw)
            local value = decode(raw)
            if value ~= nil then
                on_value(value)
                mark_received(key)
            end
        end)
        if ok and token ~= nil then
            active_subscriptions[#active_subscriptions + 1] = token
            return true
        end
        api_errors = api_errors + 1
        return false
    end

    subscribe("timeHour", time_label, function(value)
        values.hour = value
        render_time()
    end)
    subscribe("timeMinute", time_label, function(value)
        values.minute = value
        render_time()
    end)
    subscribe("dateDay", date_label, function(value)
        values.day = value
        render_date()
    end)
    subscribe("dateMonth", date_label, function(value)
        values.month = value
        render_date()
    end)
    subscribe("systemStatusBattery", battery_label, function(value)
        if value < 0 then value = 0 end
        if value > 100 then value = 100 end
        battery_label:set { text = string.format("BATTERY  %d%%", value) }
        bar_fill:set { w = math.max(1, math.floor(bar_w * value / 100)) }
    end)

    update_status()
    return screen
end

entry()
