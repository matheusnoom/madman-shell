-- Session env applies only on Hyprland start; re-login is required (hyprctl reload is not enough).
-- Greetd session does not inherit profile PATH; without it Hyprland misses hyprland-dialog.
hl.env("PATH", "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Without EDITOR, Yazi falls back to "vi", which a minimal Arch install does not provide. Install vim (see README).
hl.env("EDITOR", "vim")
hl.env("VISUAL", "vim")
