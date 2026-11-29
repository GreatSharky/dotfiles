-- Keyboard, mouse, touchpad and gestures.
hl.config({
    input = {
        kb_layout  = "fi",
        kb_variant = "nodeadkeys",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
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

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})
