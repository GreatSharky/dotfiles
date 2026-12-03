-- Keyboard, mouse, touchpad and gestures.
hl.config({
    input = {
        kb_layout  = "fi",
        kb_variant = "nodeadkeys",
        kb_model   = "",
        kb_options = "caps:escape_shifted_capslock", -- Caps Lock is Esc, Shift + Caps Lock is Caps Lock
        kb_rules   = "",

        follow_mouse = 2, -- 2: click to focus, hovering only moves pointer focus (scrolling)

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
    },

    cursor = {
        no_warps = true, -- Keep the pointer where it is when focus changes
    },
})

hl.gesture({
    fingers = 3,
    direction = "vertical",
    action = "workspace",
    scale = 1.5,
})
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "scroll_move",
    scale = 5.0,
})
