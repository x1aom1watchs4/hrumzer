-- TERMINAL WATCH OS — O63 read-only export inventory.
-- Requires modules and enumerates table keys only. No exported function is called.
-- No shell commands, file writes, app registration, settings changes, or reboot.

local lvgl = require("lvgl")
local W, H = lvgl.HOR_RES(), lvgl.VER_RES()

local root = lvgl.Object(nil, {
    w = W, h = H, bg_color = 0x050505, bg_opa = lvgl.OPA(100),
    border_width = 0, pad_all = 0
})
root:clear_flag(lvgl.FLAG.SCROLLABLE)

local modules = {
    "activity", "dataman", "topic", "animengine",
    "navigator", "vibrator", "screen"
}

local function inspect_module(name)
    local ok, value = pcall(require, name)
    if not ok then
        return name .. " [ERROR]"
    end

    local kind = type(value)
    if kind ~= "table" then
        return name .. " [" .. kind .. "]"
    end

    local names = {}
    local total = 0
    local key = nil
    while true do
        key = next(value, key)
        if key == nil then break end
        total = total + 1
        if type(key) == "string" then
            names[#names + 1] = key
        end
    end
    table.sort(names)

    local shown = {}
    for i = 1, math.min(2, #names) do
        shown[#shown + 1] = names[i]
    end
    local suffix = #names > 2 and ", …" or ""
    local exports = #names > 0 and table.concat(shown, ", ") .. suffix or "no string keys"
    return name .. " [" .. tostring(total) .. "] " .. exports
end

local lines = {}
for i, name in ipairs(modules) do
    lines[i] = inspect_module(name)
end

local title_font = lvgl.Font("MiSans-Demibold", 18)
local body_font = lvgl.Font("MiSans-Regular", 13)
local note_font = lvgl.Font("MiSans-Regular", 11)

lvgl.Label(root, {
    x = 0, y = 42, width = W, text = "O63 EXPORT INVENTORY",
    text_color = 0xFFFFFF, text_font = title_font,
    text_align = lvgl.ALIGN.TOP_MID
})

lvgl.Label(root, {
    x = 22, y = 100, width = W - 44,
    text = table.concat(lines, "\n"),
    text_color = 0xD8E6DD, text_font = body_font,
    text_align = lvgl.ALIGN.TOP_LEFT
})

lvgl.Label(root, {
    x = 20, y = 365, width = W - 40,
    text = "Names only · functions NOT called",
    text_color = 0x63D98B, text_font = note_font,
    text_align = lvgl.ALIGN.TOP_MID
})

lvgl.Label(root, {
    x = 20, y = 390, width = W - 40,
    text = "Read-only · no system changes",
    text_color = 0xAAAAAA, text_font = note_font,
    text_align = lvgl.ALIGN.TOP_MID
})

return root
