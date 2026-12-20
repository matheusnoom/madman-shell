hl.on("hyprland.start", function()
    -- Polkit agent for pkexec prompts (e.g. battery charge limit in Battery.qml).
    hl.exec_cmd("systemctl --user start hyprpolkitagent")

    hl.exec_cmd("qs -c fita")

    -- awww-daemon restores the cached wallpaper. The file below is only a
    -- first-login fallback, and only when it exists (see README).
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sh -c 'until awww query >/dev/null 2>&1; do sleep 0.05; done; awww query | grep -q \"image:\" || { [ -f \"$HOME/Pictures/wallpapers/wallpaper.png\" ] && awww img \"$HOME/Pictures/wallpapers/wallpaper.png\"; }'")
end)
