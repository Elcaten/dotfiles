-- Look and feel configuration
-- Refer to https://wiki.hypr.land/configuring/core/config-options/
local colors = require("config.colors")

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 1,
        border_size = 1,
        extend_border_grab_area = 10,
        resize_on_border = true,
        col = {
            active_border = {
                colors = { colors.accent, colors.accent_secondary },
                angle = 45,
            },
            inactive_border = colors.outline,
        },
        layout = "dwindle",
    },
    -- group = {
    --     col = {
    --         border_active = colors.link,
    --         border_inactive = colors.outline,
    --         border_locked_active = colors.accent_secondary,
    --         border_locked_inactive = colors.outline,
    --     },
    --     groupbar = {
    --         col = {
    --             active = colors.accent,
    --             inactive = colors.outline,
    --             locked_active = colors.accent_secondary,
    --             locked_inactive = colors.outline,
    --         },
    --     },
    -- },
    decoration = {
        dim_special = 0.5,
        rounding = 7,
        rounding_power = 3,
        active_opacity = 0.95,
        inactive_opacity = 0.85,
        fullscreen_opacity = 1,
        blur = {
            size = 2,
            passes = 1,
            special = true,
        },
        -- shadow = {
        --     enabled      = true,
        --     range        = 4,
        --     render_power = 3,
        --     color        = 0xee1a1a1a,
        -- },
    },
})

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})
