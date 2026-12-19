local colors = require("colors")

hl.config({
    general = {
        gaps_in  = 8,
        gaps_out = 8,

        border_size = 1,

        -- Border colors come from colors.lua.
        col = {
            active_border   = { colors = { "rgba(" .. colors.accent .. "ff)", "rgba(" .. colors.accentDim .. "ff)" }, angle = 45 },
            inactive_border = "rgba(" .. colors.lineStrong .. "ff)",
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 6,
        rounding_power = 4,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = false,
            range        = 4,
            render_power = 3,
        },

        blur = {
            enabled  = false,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Disable Hyprland background image while awww starts; solid color hides transition.
hl.config({
    misc = {
        force_default_wallpaper = 0,
        -- Solid color from colors.lua; hides the gap before awww starts.
        background_color = "rgba(" .. colors.background .. "ff)",
        -- No logo/splash so nothing flashes before wallpaper appears.
        disable_hyprland_logo     = true,
        disable_splash_rendering  = true,
    },
})

-- Shared with shell curve (cubic-bezier(.2, .8, .2, 1)).
hl.curve("fita", { type = "bezier", points = { {0.2, 0.8}, {0.2, 1} } })

-- speed is in tenths of a second (2.2 = 220 ms).

hl.animation({ leaf = "global",        enabled = true, speed = 2.2, bezier = "fita" })
hl.animation({ leaf = "border",        enabled = true, speed = 2,   bezier = "fita" })
hl.animation({ leaf = "windows",       enabled = true, speed = 2.2, bezier = "fita" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 2.2, bezier = "fita", style = "popin 96%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.2, bezier = "fita", style = "popin 96%" })
hl.animation({ leaf = "fade",          enabled = true, speed = 2.2, bezier = "fita" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2.2, bezier = "fita" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.2, bezier = "fita" })

hl.animation({ leaf = "workspaces",    enabled = true, speed = 2.2, bezier = "fita", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 2.2, bezier = "fita", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2.2, bezier = "fita", style = "slide" })

-- Shell animates layers itself; disable layer animations to avoid double fades.
hl.animation({ leaf = "layers",        enabled = false })
hl.animation({ leaf = "layersIn",      enabled = false })
hl.animation({ leaf = "layersOut",     enabled = false })
hl.animation({ leaf = "fadeLayers",    enabled = false })
hl.animation({ leaf = "fadeLayersIn",  enabled = false })
hl.animation({ leaf = "fadeLayersOut", enabled = false })

-- dwindle: preserve split direction when opening/closing windows.
hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

-- Allow new top layers (bar, notifications) above existing fullscreen windows.
hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})
