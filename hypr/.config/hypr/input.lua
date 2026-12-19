
hl.config({
    input = {
        kb_layout  = "br",                       -- ABNT2
        kb_variant = "thinkpad",
        kb_model   = "thinkpad60",
        kb_options = "terminate:ctrl_alt_bksp",  -- Ctrl+Alt+Backspace ends the session
        kb_rules   = "",

        -- 1 = focus follows mouse; 0 = focus changes only on click.
        follow_mouse = 1,

        -- Mouse sensitivity: -1.0 to 1.0 (0 = unchanged).
        sensitivity = 0,

        touchpad = {
            -- true reverses scroll direction (natural).
            natural_scroll = false,
        },
    },
})

-- Three-finger horizontal swipe switches workspace.
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})
