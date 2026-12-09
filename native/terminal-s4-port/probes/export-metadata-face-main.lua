-- TERMINAL WATCH OS — O63 read-only export metadata inventory.
-- Enumerates exports and inspects function metadata only.
-- No exported function is called. No shell, file writes, app registration,
-- settings changes, boot changes, or reboot.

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

local function short(value, limit)
    local s = tostring(value)
    if #s > limit then return string.sub(s, 1, limit - 1) .. "…" end
    return s
end

local function describe_export(module_name, key, value)
    local kind = type(value)
    if kind == "function" then
        local dbg = debug
        if dbg and type(dbg.getinfo) == "function" then
            local ok, info = pcall(dbg.getinfo, value, "Snu")
            if ok and type(info) == "table" then
                local what = info.what or "?"
                local args = info.nparams
                local vararg = info.isvararg and "+" or ""
                if args ~= nil then
                    return "  " .. key .. ": fn/" .. what .. " args=" .. tostring(args) .. vararg
                end
                return "  " .. key .. ": fn/" .. what
            end
        end
        return "  " .. key .. ": function"
    elseif kind == "string" or kind == "number" or kind == "boolean" then
        return "  " .. key .. ": " .. kind .. "=" .. short(value, 22)
    elseif kind == "table" then
        local nested = {}
        local nested_key = nil
        while true do
            nested_key = next(value, nested_key)
            if nested_key == nil then break end
            if type(nested_key) == "string" then
                nested[#nested + 1] = nested_key .. ":" .. type(value[nested_key])
            end
        end
        table.sort(nested)
        local shown = {}
        for i = 1, math.min(#nested, 7) do shown[#shown + 1] = nested[i] end
        local suffix = #nested > 7 and ", …" or ""
        return "  " .. key .. ": table {" .. table.concat(shown, ", ") .. suffix .. "}"
    end
    return "  " .. key .. ": " .. kind
end

local lines = {}
for _, name in ipairs(modules) do
    local ok, value = pcall(require, name)
    if not ok then
        lines[#lines + 1] = name .. ": REQUIRE ERROR"
    elseif type(value) ~= "table" then
        lines[#lines + 1] = name .. ": module type=" .. type(value)
    else
        local keys = {}
        local key = nil
        while true do
            key = next(value, key)
            if key == nil then break end
            if type(key) == "string" then keys[#keys + 1] = key end
        end
        table.sort(keys)
        lines[#lines + 1] = name .. " [" .. tostring(#keys) .. "]"
        if #keys == 0 then
            lines[#lines + 1] = "  no string exports"
        else
            for _, export_name in ipairs(keys) do
                lines[#lines + 1] = describe_export(name, export_name, value[export_name])
            end
        end
    end
end

local title_font = lvgl.Font("MiSans-Demibold", 17)
local body_font = lvgl.Font("MiSans-Regular", 10)
local note_font = lvgl.Font("MiSans-Regular", 10)

lvgl.Label(root, {
    x = 0, y = 28, width = W, text = "O63 API METADATA",
    text_color = 0xFFFFFF, text_font = title_font,
    text_align = lvgl.ALIGN.TOP_MID
})

lvgl.Label(root, {
    x = 20, y = 65, width = W - 40,
    text = table.concat(lines, "\n"),
    text_color = 0xD8E6DD, text_font = body_font,
    text_align = lvgl.ALIGN.TOP_LEFT
})

lvgl.Label(root, {
    x = 12, y = 420, width = W - 24,
    text = "Metadata only · exported functions NOT called",
    text_color = 0x63D98B, text_font = note_font,
    text_align = lvgl.ALIGN.TOP_MID
})

return root
