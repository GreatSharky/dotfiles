-- Tiling layout.
hl.config({
    general = {
        layout = "scrolling",
    },

    scrolling = {
        fullscreen_on_one_column = true,
        explicit_column_widths = "0.5,1.0",
        wrap_focus = false,
        wrap_swapcol = false,
    },
})

hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})
