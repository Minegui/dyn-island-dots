
---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "br",
        kb_model   = "abnt2",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})
