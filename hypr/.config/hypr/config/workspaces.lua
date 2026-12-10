-- Workspace rules wiki https://wiki.hypr.land/configuring/core/rules/workspace-rules/

hl.workspace_rule({ workspace = "1", persistent = true })
hl.workspace_rule({ workspace = "2", persistent = true })
hl.workspace_rule({ workspace = "3", persistent = true })
hl.workspace_rule({ workspace = "4", persistent = true })
hl.workspace_rule({ workspace = "5", persistent = true })
hl.workspace_rule({ workspace = "6", persistent = true })

-- The scratch workspace slides vertically using Hyprland's default direction.
hl.workspace_rule({ workspace = "special:scratch", animation = "slidevert",  gaps_out = 24, })

hl.layer_rule({
    name = "rofi-dim",
    match = { namespace = "^rofi$" },
    dim_around = true,
})


hl.layer_rule({
    match = { namespace = "snappy-switcher" },
    blur = true,
    ignore_alpha = 0.01,
    dim_around = true,
})

hl.layer_rule({
    name = "swayosd-blur",
    match = { namespace = "^swayosd$" },
    ignore_alpha = 0.01,
})
