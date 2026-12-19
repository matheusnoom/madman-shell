-- require() runs each module in its own scope, isolates errors, caches modules, and last applied value wins.

require("programs")    -- shared programs
require("monitors")    -- monitors
require("autostart")   -- startup commands
require("environment") -- session env
require("colors")      -- palette (loaded again by appearance)
require("appearance")  -- appearance, animations, layouts
require("input")       -- keyboard, mouse, touchpad, gestures
require("cursor")      -- cursor visibility
require("keybinds")    -- key and mouse bindings
require("window-rules") -- window rules
