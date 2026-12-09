-- TERMINAL WATCH OS — S4 41 mm Lua data-binding prototype
-- Polished circular layout for 466x466; uses documented LVGL + dataman APIs.
-- START is a touch-test control only; it does not reboot or launch an app.
-- CI checks that this remains a harmless touch-only control.

local lvgl = require("lvgl")
local width = lvgl.HOR_RES()
local height = lvgl.VER_RES()

local active_subscriptions = {}

local C = {
    bg = 0x030805,
    panel = 0x07130B,
    green = 0x42FF91,
    soft = 0x9CC9AC,
    white = 0xE9FFF0,
    muted = 0x557A62,
    line = 0x173B25
}

local function make_screen()
    local screen = lvgl.Object(nil, {
        w = width,
        h = height,
        bg_color = C.bg,
        bg_opa = lvgl.OPA(100),
        border_width = 0,
        pad_all = 0
    })
    screen:clear_flag(lvgl.FLAG.SCROLLABLE)
    return screen
end

local function entry()
    local screen = make_screen()

    local function label(y, value, font_size, color, h)
        return screen:Label {
            x = 20,
            y = y,
            w = width - 40,
            h = h or (font_size + 12),
            align = lvgl.ALIGN.CENTER,
            text = value,
            text_color = color,
            text_font = lvgl.Font("misansw regular", font_size)
        }
    end

    local function rule(y, x, w, color, thickness)
        return lvgl.Object(screen, {
            x = x,
            y = y,
            w = w,
            h = thickness or 2,
            bg_color = color,
            bg_opa = lvgl.OPA(100),
            border_width = 0,
            radius = 2
        })
    end

    -- Header
    label(57, "T E R M I N A L", 17, C.green, 26)
    label(83, "WATCH OS  /  S4 41", 11, C.soft, 18)
    rule(111, 104, width - 208, C.line, 2)

    -- Main clock
    local time_label = label(128, "--:--", 58, C.white, 70)
    local date_label = label(197, "DATE  /  -- --", 14, C.soft, 24)

    -- Battery panel
    rule(237, 74, width - 148, C.line, 2)
    local battery_title = label(249, "POWER", 11, C.muted, 18)
    local battery_label = label(266, "BATTERY  --%", 15, C.white, 23)

    local bar_x = 104
    local bar_y = 294
    local bar_w = width - 208
    local bar_bg = lvgl.Object(screen, {
        x = bar_x,
        y = bar_y,
        w = bar_w,
        h = 6,
        bg_color = C.line,
        bg_opa = lvgl.OPA(100),
        border_width = 0,
        radius = 3
    })
    local bar_fill = lvgl.Object(screen, {
        x = bar_x,
        y = bar_y,
        w = 1,
        h = 6,
        bg_color = C.green,
        bg_opa = lvgl.OPA(100),
        border_width = 0,
        radius = 3
    })

    -- Touch target. Action is intentionally limited to reporting a click.
    local button = screen:Label {
        x = math.floor((width - 190) / 2),
        y = 321,
        w = 190,
        h = 54,
        align = lvgl.ALIGN.CENTER,
        text = "START",
        text_color = C.green,
        text_font = lvgl.Font("misansw regular", 23),
        bg_color = C.panel,
        bg_opa = lvgl.OPA(100),
        border_width = 2,
        border_color = C.green,
        radius = 14,
        pad_all = 8
    }
    button:add_flag(lvgl.FLAG.CLICKABLE)

    local status = label(389, "INITIALIZING", 11, C.soft, 18)
    label(408, "LOCAL WATCHFACE  /  V1", 9, C.muted, 16)

    local values = { hour = nil, minute = nil, day = nil, month = nil }
    local received = {}
    local expected_count = 5
    local received_count = 0
    local api_errors = 0
    local touch_seen = false

    local function update_status()
        local prefix = touch_seen and "TOUCH OK  /  " or ""
        local suffix = api_errors > 0 and string.format("  /  ERR %d", api_errors) or ""
        status:set {
            text = string.format("%sDATA %d/%d%s", prefix, received_count, expected_count, suffix)
        }
    end

    button:onevent(lvgl.EVENT.CLICKED, function()
        touch_seen = true
        button:set { text = "STARTED" }
        update_status()
    end)

    local ok_module, dataman = pcall(require, "dataman")
    if not ok_module or type(dataman) ~= "table" or type(dataman.subscribe) ~= "function" then
        status:set { text = "DATAMAN UNAVAILABLE" }
        return screen
    end

    local function decode(raw)
        if type(raw) ~= "number" or raw == 2147483647 then
            return nil
        end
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
            time_label:set {
                text = string.format("%02d:%02d", values.hour, values.minute)
            }
        end
    end

    local function render_date()
        if values.day ~= nil and values.month ~= nil then
            date_label:set {
                text = string.format("DATE  /  %02d.%02d", values.day, values.month)
            }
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
