-- TERMINAL WATCH OS — S4 41 mm Lua data-binding prototype
-- Uses only documented LVGL + dataman watchface APIs.
-- No reboot, shell, privileged API, or firmware modification.

local lvgl = require("lvgl")
local width = lvgl.HOR_RES()
local height = lvgl.VER_RES()

-- Keep subscription tokens/callback targets alive for the face lifetime.
local active_subscriptions = {}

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
    label(88, "WATCH OS / S4 41", 14, "#70a982")

    local time_label = label(157, "--:--", 48, "#e8fff0")
    local date_label = label(211, "DATE: -- / --", 14, "#70a982")
    local battery_label = label(245, "BATTERY: --", 13, "#70a982")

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

    status = label(390, "DATAMAN: CHECKING", 13, "#20ff70")

    button:onevent(lvgl.EVENT.CLICKED, function()
        status:set { text = "TOUCH OK / NO SYSTEM ACTION" }
    end)

    local ok_module, dataman = pcall(require, "dataman")
    if not ok_module or type(dataman) ~= "table" or type(dataman.subscribe) ~= "function" then
        status:set { text = "DATAMAN: UNAVAILABLE" }
        return screen
    end

    local values = {
        hour = nil,
        minute = nil,
        day = nil,
        month = nil
    }

    local function decode(raw)
        if type(raw) ~= "number" or raw == 2147483647 then
            return nil
        end
        return raw // 256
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
                text = string.format("DATE: %02d / %02d", values.day, values.month)
            }
        end
    end

    local function subscribe(key, on_value)
        local ok, token = pcall(dataman.subscribe, key, time_label, function(_, raw)
            local value = decode(raw)
            if value ~= nil then
                on_value(value)
            end
        end)

        if ok and token ~= nil then
            active_subscriptions[#active_subscriptions + 1] = token
            return true
        end
        return false
    end

    local count = 0
    if subscribe("timeHour", function(v)
        values.hour = v
        render_time()
    end) then count = count + 1 end

    if subscribe("timeMinute", function(v)
        values.minute = v
        render_time()
    end) then count = count + 1 end

    if subscribe("dateDay", function(v)
        values.day = v
        render_date()
    end) then count = count + 1 end

    if subscribe("dateMonth", function(v)
        values.month = v
        render_date()
    end) then count = count + 1 end

    if subscribe("systemStatusBattery", function(v)
        battery_label:set { text = string.format("BATTERY: %d%%", v) }
    end) then count = count + 1 end

    if count > 0 then
        status:set { text = "DATAMAN: SUBSCRIBED" }
    else
        status:set { text = "DATAMAN: NO KEYS" }
    end

    return screen
end

entry()
