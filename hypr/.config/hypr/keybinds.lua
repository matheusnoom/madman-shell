local programs = require("programs")

local mainMod = "SUPER" -- Windows key

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(programs.terminal))

hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(programs.filemanager))

hl.bind(mainMod .. " + C", hl.dsp.window.close())

hl.bind(mainMod .. " + K", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Pseudo-tiling: force window to fixed size within the split.
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

hl.bind(mainMod .. " + N", hl.dsp.layout("togglesplit"))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.swap({ direction = "down" }))

-- Workspace 10 maps to key 0.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,          hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key,  hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad: hidden special workspace for quick show/hide.
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- mouse:272 = left button; mouse:273 = right button.
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(mainMod .. " + SPACE",         hl.dsp.exec_cmd("qs ipc -c fita call fita toggleLauncher"))
hl.bind(mainMod .. " + SHIFT + R",     hl.dsp.exec_cmd("qs ipc -c fita call fita togglePanel net"))
hl.bind(mainMod .. " + SHIFT + V",     hl.dsp.exec_cmd("qs ipc -c fita call fita togglePanel vol"))
hl.bind(mainMod .. " + SHIFT + B",     hl.dsp.exec_cmd("qs ipc -c fita call fita togglePanel batt"))
hl.bind(mainMod .. " + SHIFT + N",     hl.dsp.exec_cmd("qs ipc -c fita call fita togglePanel notif"))
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.exec_cmd("qs ipc -c fita call fita togglePanel kbd"))
hl.bind(mainMod .. " + SHIFT + W",     hl.dsp.exec_cmd("qs ipc -c fita call fita togglePanel wall"))

-- Print: slurp region, grim saves to ~/Pictures/Screenshots, wl-copy to clipboard (needs grim, slurp, wl-clipboard).
hl.bind("Print", hl.dsp.exec_cmd("sh -c 'g=$(slurp); [ -n \"$g\" ] || exit 0; mkdir -p \"$HOME/Pictures/Screenshots\"; f=\"$HOME/Pictures/Screenshots/$(date +%Y%m%d-%H%M%S).png\"; grim -g \"$g\" \"$f\" && wl-copy < \"$f\"'"))

hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("qs ipc -c fita call fita lock"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })

-- Brightness keys require brightnessctl.
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Media keys control the Fita shell player via IPC (MPRIS).
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("qs ipc -c fita call fita playerNext"),     { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("qs ipc -c fita call fita playerToggle"),   { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("qs ipc -c fita call fita playerToggle"),   { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("qs ipc -c fita call fita playerPrevious"), { locked = true })
