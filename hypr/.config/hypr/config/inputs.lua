-- Input configuration

hl.config({
    input = {
        kb_layout     = "us,ru",
        kb_options    = "ctrl:nocaps",
        accel_profile = "adaptive",
        -- sensitivity = -0.1,
        touchpad      = {
            natural_scroll = true,
            scroll_factor = 0.4,
        },
    },
    -- Uncomment the section below to enable software cursors; this can help with cursor display or behavior issues
    -- cursor = {
    --     no_hardware_cursors = 1,
    -- },
})
hl.window_rule({
    match = { class = "^helium$" },
    scroll_touchpad = 0.08,
})

hl.gesture({ fingers = 4, mods = '', direction = "horizontal", action = "workspace" })

hl.gesture({ fingers = 3, mods = '', direction = "horizontal", action = "move" })
hl.gesture({ fingers = 3, mods = '', direction = "vertical", action = "move" })

hl.gesture({ fingers = 3, mods = 'SUPER', direction = "down", action = "close" })
hl.gesture({ fingers = 3, mods = 'SUPER', direction = "up", action = "fullscreen" })
-- hl.gesture({ fingers = 3, direction = "down",       action = "float" })
