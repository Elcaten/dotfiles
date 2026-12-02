-- Workspace rules wiki https://wiki.hypr.land/configuring/core/rules/workspace-rules/

hl.workspace_rule({ workspace = "1", persistent = true })
hl.workspace_rule({ workspace = "2", persistent = true })
hl.workspace_rule({ workspace = "3", persistent = true })
hl.workspace_rule({ workspace = "4", persistent = true })
hl.workspace_rule({ workspace = "5", persistent = true })
hl.workspace_rule({ workspace = "6", persistent = true })

-- The scratch workspace slides vertically using Hyprland's default direction.
hl.workspace_rule({ workspace = "special:scratch", animation = "slidevert",  gaps_out = 24, })
