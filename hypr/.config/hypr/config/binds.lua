-- Key bindings, see https://wiki.hypr.land/configuring/core/binds/ for more

hl.bind("SUPER + M", hl.dsp.exit())
hl.bind("SUPER + L",     hl.dsp.exec_cmd("hyprlock"))

local noctCall = "noctalia msg "
local launchPrefix = "" -- if you are not using UWSM, make this empty (e.g. "")

---------------------------
---- WINDOW MANAGEMENT ----
---------------------------

-- Window manipulation
-- hl.bind("SUPER + Escape",      hl.dsp.exec_cmd("hyprctl kill"))
hl.bind("SUPER + Q",           hl.dsp.window.close())
-- hl.bind("SUPER + ALT + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + D",           hl.dsp.window.fullscreen({ mode = 1 }))
hl.bind("SUPER + F",           hl.dsp.window.fullscreen())
hl.bind("SUPER + J",           hl.dsp.layout("togglesplit"))

-- Change focus
hl.bind("SUPER + Left",  hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + Right", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + Up",    hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + Down",  hl.dsp.focus({ direction = "down" }))
hl.bind("ALT + TAB", hl.dsp.exec_cmd("$HOME/.local/bin/snappy-switcher next --workspace --mod alt"))
hl.bind("SUPER + Tab", hl.dsp.exec_cmd("$HOME/.local/bin/snappy-switcher next --mod super"))

-- Move active window around workspaces
-- SUPER + SHIFT + arrows to move around current workspace
hl.bind("SUPER + SHIFT + Up",                   hl.dsp.window.move({ direction = "u" }))
hl.bind("SUPER + SHIFT + Right",                hl.dsp.window.move({ direction = "r" }))
hl.bind("SUPER + SHIFT + Left",                 hl.dsp.window.move({ direction = "l" }))
hl.bind("SUPER + SHIFT + Down", hl.dsp.window.move({ direction = "d" }))
-- SUPER + CTRL + SHIFT + left/right to move to prev / next workspace
hl.bind("SUPER + CONTROL + SHIFT + Right",      hl.dsp.window.move({ workspace = "m+1" }))
hl.bind("SUPER + CONTROL + SHIFT + Left", hl.dsp.window.move({ workspace = "m-1" }))
-- SUPER + SHIFT + <NUM> to move to <NUM> workspace (and follow)
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = "m~" .. i }))
end
-- SUPER + CTRL + SHIFT + <NUM> to move to <NUM> workspace (no follow)
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind("SUPER + CTRL + SHIFT + " .. key, hl.dsp.window.move({ workspace = "m~" .. i, follow = false }))
end

-- Move & Resize with mouse
hl.bind("SUPER + mouse:272", hl.dsp.window.drag()) -- SUPER + press & drag the mouse

------------------
---- LAUNCHER ----
------------------

hl.bind("SUPER + Space", hl.dsp.exec_cmd("rofi -show drun"))
hl.bind("SUPER + Return",     hl.dsp.exec_cmd(launchPrefix .. TERMINAL))
hl.bind("SUPER + E",          hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER))
hl.bind("SUPER + T",          hl.dsp.exec_cmd(launchPrefix .. EDITOR))
hl.bind("SUPER + SHIFT + C",  hl.dsp.exec_cmd(launchPrefix .. CALCULATOR))
-- hl.bind("SUPER + W",          hl.dsp.exec_cmd(launchPrefix .. BROWSER))
-- hl.bind("CONTROL + SHIFT + Escape", hl.dsp.exec_cmd(launchPrefix .. TERMINAL .. " -e btop"))
hl.bind("SUPER + Z",          hl.dsp.exec_cmd(noctCall .. "settings-toggle"))
hl.bind("SUPER + X",          hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center"))
hl.bind("SUPER + period",     hl.dsp.exec_cmd(noctCall .. "panel-toggle launcher /emo"))
hl.bind("SUPER + ALT + C", hl.dsp.exec_cmd(noctCall .. "panel-toggle session"))

---------------------------
---- HARDWARE CONTROLS ----
---------------------------

-- Audio
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctCall .. "volume-up"),   { locked = true, repeating = true })
-- hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctCall .. "volume-down"), { locked = true, repeating = true })
-- hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(noctCall .. "volume-mute"), { locked = true })
-- hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(noctCall .. "mic-mute"), { locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })


-- Media
-- hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true })
-- hl.bind("XF86AudioPause", hl.dsp.exec_cmd(noctCall .. "media toggle"),   { locked = true })
-- hl.bind("XF86AudioNext",  hl.dsp.exec_cmd(noctCall .. "media next"),     { locked = true })
-- hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(noctCall .. "media previous"), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Brightness
-- hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(noctCall .. "brightness-up"),   { locked = true, repeating = true })
-- hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctCall .. "brightness-down"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })


-------------------
---- UTILITIES ----
-------------------

-- Select keyboard layouts in the order configured in inputs.lua.
hl.bind("Super_L", hl.dsp.exec_cmd("hyprctl switchxkblayout all 0"), { release = true, non_consuming = true })
hl.bind("Super_R", hl.dsp.exec_cmd("hyprctl switchxkblayout all 1"), { release = true, non_consuming = true })

-- Arrow key shortcuts
hl.bind("SUPER + N", hl.dsp.send_shortcut({ mods = "", key = "Down" }), { repeating = true })
hl.bind("SUPER + P", hl.dsp.send_shortcut({ mods = "", key = "Up" }),   { repeating = true })

-- Screen Capture
hl.bind("Print",               hl.dsp.exec_cmd(noctCall .. "screenshot-region"))
hl.bind("SUPER + Print", hl.dsp.exec_cmd(noctCall .. "screenshot-fullscreen"))

-- Theming and Wallpaper
-- hl.bind("SUPER + SHIFT + W", hl.dsp.exec_cmd(noctCall .. "panel-toggle wallpaper"))

-- Clipboard
hl.bind("SUPER + C", hl.dsp.send_shortcut({ mods = "CTRL", key = "Insert" }))
hl.bind("SUPER + V", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert" }))
hl.bind("SUPER + X", hl.dsp.send_shortcut({ mods = "CTRL", key = "X" }))
-- hl.bind("SUPER + CONTROL + V", hl.dsp.exec_cmd(noctCall .. "panel-toggle clipboard"))

-- MAC keybindings
hl.bind("SUPER + A", hl.dsp.send_shortcut({ mods = "CTRL", key = "A" }))
hl.bind("SUPER + Z", hl.dsp.send_shortcut({ mods = "CTRL", key = "Z" }))
hl.bind("SUPER + SHIFT + Z", hl.dsp.send_shortcut({ mods = "CTRL + SHIFT", key = "Z" }))
hl.bind("SUPER + S", hl.dsp.send_shortcut({ mods = "CTRL", key = "S" }))
hl.bind("SUPER + W", hl.dsp.send_shortcut({ mods = "CTRL", key = "W" }))


-- Notifications
-- hl.bind("SUPER + A", hl.dsp.exec_cmd(noctCall .. "panel-toggle control-center notifications"))

-------------------------------
---------- WORKSPACES ---------
-------------------------------

-- Focus on workspace number SUPER + <NUM>
for i = 1, NUM_WPM do
    local key = i % 10
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
end

hl.bind("SUPER + CONTROL + Right",  hl.dsp.focus({ workspace = "m+1" }))    -- focus prev workspace
hl.bind("SUPER + CONTROL + Left",   hl.dsp.focus({ workspace = "m-1" }))    -- focus next workspace
hl.bind("SUPER + CONTROL + Down",   hl.dsp.focus({ workspace = "emptym" })) -- focus empty workspace

-- Scroll through existing workspaces & monitors
-- hl.bind("SUPER + mouse_down",           hl.dsp.focus({ workspace = "m-1" }))
-- hl.bind("SUPER + mouse_up",             hl.dsp.focus({ workspace = "m+1" }))
-- hl.bind("SUPER + CONTROL + mouse_up",   hl.dsp.focus({ workspace = "m-1" }))
-- hl.bind("SUPER + CONTROL + mouse_down", hl.dsp.focus({ workspace = "m+1" }))

-- Scratch workspace
hl.bind("SUPER + SHIFT + less", hl.dsp.window.move({ workspace = "special:scratch" }))
hl.bind("SUPER + CTRL + SHIFT + less", hl.dsp.window.move({ workspace = "special:scratch", follow = false }))
hl.bind("SUPER + less",         hl.dsp.workspace.toggle_special("scratch"))

-- Agent workspace
hl.bind("SUPER + grave", function()
    for _, window in ipairs(hl.get_windows()) do
        if window.class == "opencode-scratchpad" then
            hl.dispatch(hl.dsp.workspace.toggle_special("agent"))
            return
        end
    end
    hl.exec_cmd(launchPrefix .. TERMINAL .. " --class opencode-scratchpad -e opencode")
end)

-- Dismiss the scratch or agent workspace on the focused monitor.
hl.bind("Escape", function()
    local workspace = hl.get_active_special_workspace()
    local name = workspace and workspace.name
    if name == "special:scratch" then
        hl.dispatch(hl.dsp.workspace.toggle_special("scratch"))
    elseif name == "special:agent" then
        hl.dispatch(hl.dsp.workspace.toggle_special("agent"))
    else
        return { ok = false }
    end
end, { auto_consuming = true })
