-- Greeter isolation: root-owned /etc/fita/greeter.lua and /usr/share/fita-greeter; never user home or normal-session config.

-- Empty output matches all monitors (preferred mode).
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "0x0",
    scale    = 1,
})

-- Keyboard layout must match the session; wrong layout makes a valid password fail.
hl.config({
    input = {
        kb_layout  = "br",
        kb_variant = "thinkpad",
        kb_model   = "thinkpad60",
    },
    misc = {
        disable_hyprland_logo = true,
        -- Greeter runs directly from greetd without a watchdog; silence only here.
        disable_watchdog_warning = true,
    },
})

hl.env("PATH", "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin")

hl.on("hyprland.start", function()
    hl.exec_cmd("env FITA_GREETER_WALLPAPER=/usr/share/fita-greeter/wallpaper.png qs -p /usr/share/fita-greeter/greeter.qml")
end)
