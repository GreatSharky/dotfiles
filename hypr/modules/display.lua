-- Monitor setup, scaling and cursor size.

-- Built-in laptop panel (2880x1800)
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = 1.5,
})

-- Any other monitor: let Hyprland pick a scale that fits its resolution and size
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

hl.config({
    xwayland = {
        -- Render XWayland apps at native resolution instead of upscaling them, which looks blurry
        -- at fractional scales. Toolkits that read GDK_SCALE / QT_SCALE_FACTOR size themselves.
        force_zero_scaling = true,
    },
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
