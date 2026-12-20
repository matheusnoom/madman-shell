-- Generic fallback: applies to any output Hyprland enumerates. This keeps a
-- fresh clone working on desktops, VMs, and other laptops.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- Optional fixed internal-panel override. Uncomment and adjust (output name
-- from `hyprctl monitors`) when one panel needs an explicit mode/position:
--
-- hl.monitor({
--     output   = "eDP-1",
--     mode     = "preferred",
--     position = "0x0",
--     scale    = 1,
-- })
