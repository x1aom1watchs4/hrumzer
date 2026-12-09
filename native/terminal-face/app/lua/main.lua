-- TERMINAL WATCH OS — fixed bitmap UI with a transparent touch target.
-- TERMINAL S4 41 mm face build candidate. START remains a visual touch-confirmation only;
-- no verified O63 installer/reboot bridge is available, so do not claim installation.
-- Text is rendered into PNG assets so the watch's missing Cyrillic font
-- cannot produce tofu squares or alter layout.
local lvgl = require("lvgl")
local W, H = lvgl.HOR_RES(), lvgl.VER_RES()
local DIR = SCRIPT_PATH or "/"

local root = lvgl.Object(nil, {
    w = W, h = H,
    bg_opa = lvgl.OPA(0),
    border_width = 0,
    pad_all = 0
})
root:clear_flag(lvgl.FLAG.SCROLLABLE)
root:clear_flag(lvgl.FLAG.CLICKABLE)

-- Match the 466x466 static face: the button is fixed at (155,155), 156x156.
local touch = root:Object {
    x = 155, y = 155, w = 156, h = 156,
    bg_opa = lvgl.OPA(0),
    border_width = 0,
    pad_all = 0
}
touch:add_flag(lvgl.FLAG.CLICKABLE)

local shown = false
touch:onevent(lvgl.EVENT.CLICKED, function()
    if shown then return end
    shown = true
    local ok = root:Image { src = DIR .. "ok.png" }
    ok:set { x = 155, y = 155 }
end)

return root
