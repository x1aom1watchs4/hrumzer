-- TERMINAL WATCH OS / CONSOLE HUD
-- Experimental Vela Lua face for S4 41 mm. START is touch-test only.

local lvgl = require("lvgl")
local W, H = lvgl.HOR_RES(), lvgl.VER_RES()
local BLACK, WHITE = 0x020805, 0xE8FFF0
local GREEN, MUTED, DIM = 0x65FF9A, 0x71927D, 0x24523A

local screen = lvgl.Object(nil, {
    w = W, h = H, bg_color = BLACK, bg_opa = lvgl.OPA(100),
    border_width = 0, pad_all = 0
})
screen:clear_flag(lvgl.FLAG.SCROLLABLE)

local function text(x, y, w, h, value, size, color, align)
    return screen:Label {
        x = x, y = y, w = w, h = h,
        align = align or lvgl.ALIGN.CENTER,
        text = value, text_color = color,
        text_font = lvgl.Font("misansw regular", size),
        bg_opa = lvgl.OPA(0), border_width = 0, pad_all = 0
    }
end

-- Compact header and system identity
local clock = text(44, 132, 260, 82, "--:--", 66, WHITE)
local date = text(58, 211, 210, 22, "--/--", 16, GREEN)
local battery = text(310, 153, 100, 34, "--%", 25, GREEN)
local status = text(48, 390, 370, 18, "CORE READY  /  IDLE", 11, MUTED)

-- Command button is deliberately a small console control, not the old giant pill.
local command = screen:Label {
    x = 68, y = 302, w = 330, h = 58,
    align = lvgl.ALIGN.CENTER, text = "> START",
    text_color = GREEN,
    text_font = lvgl.Font("misansw regular", 24),
    bg_color = BLACK, bg_opa = lvgl.OPA(100),
    border_color = GREEN, border_width = 2,
    radius = 8, pad_all = 6
}
command:add_flag(lvgl.FLAG.CLICKABLE)
command:onevent(lvgl.EVENT.CLICKED, function()
    command:set { text = "> RECEIVED" }
    status:set { text = "INPUT RECEIVED  /  NO SYSTEM ACTION" }
end)

local values = { hour = nil, minute = nil, day = nil, month = nil }
local function decode(raw)
    if type(raw) ~= "number" or raw == 2147483647 then return nil end
    return raw // 256
end

local function subscribe(key, target, callback)
    pcall(dataman.subscribe, key, target, function(_, raw)
        local value = decode(raw)
        if value ~= nil then callback(value) end
    end)
end

local ok, dm = pcall(require, "dataman")
if ok and type(dm) == "table" and type(dm.subscribe) == "function" then
    dataman = dm
    subscribe("timeHour", clock, function(v)
        values.hour = v
        if values.minute ~= nil then clock:set { text = string.format("%02d:%02d", values.hour, values.minute) } end
    end)
    subscribe("timeMinute", clock, function(v)
        values.minute = v
        if values.hour ~= nil then clock:set { text = string.format("%02d:%02d", values.hour, values.minute) } end
    end)
    subscribe("dateDay", date, function(v)
        values.day = v
        if values.month ~= nil then date:set { text = string.format("%02d / %02d", values.day, values.month) } end
    end)
    subscribe("dateMonth", date, function(v)
        values.month = v
        if values.day ~= nil then date:set { text = string.format("%02d / %02d", values.day, values.month) } end
    end)
    subscribe("systemStatusBattery", battery, function(v)
        if v < 0 then v = 0 end
        if v > 100 then v = 100 end
        battery:set { text = string.format("%02d%%", v) }
    end)
end

return screen
