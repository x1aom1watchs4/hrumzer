-- O63 read-only Lua module availability probe.
-- This checks whether documented host modules can be required.
-- It deliberately does not call any module functions, execute shell commands,
-- write files, change settings, register apps, or reboot the watch.

local module_names = {
    "activity",
    "dataman",
    "topic",
    "animengine",
    "navigator",
    "vibrator",
    "screen",
}

local results = {}

for _, name in ipairs(module_names) do
    local ok, value = pcall(require, name)
    local error_message = nil

    if not ok then
        error_message = tostring(value)
    end

    results[#results + 1] = {
        name = name,
        available = ok,
        returned_type = ok and type(value) or nil,
        error = error_message,
    }
end

return results
