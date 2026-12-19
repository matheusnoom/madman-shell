-- hide_on_key_press hides cursor on any key until real mouse movement.
-- Software cursor avoids hardware cursor flicker when hiding/showing.
-- Disable warps: cursor jumps counted as mouse movement and revealed it during keyboard navigation.

hl.config({
    cursor = {
        hide_on_key_press          = true,
        no_hardware_cursors        = true,

        no_warps                   = true,
        warp_on_change_workspace   = false,
        warp_on_monitor_change     = false,
        warp_on_toggle_special     = false,
    },
})
