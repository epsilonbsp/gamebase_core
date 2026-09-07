package temp

import imd "../imd"

Style :: struct {
    text: Typography,
    text_color: u32,

    button_padding: Inset,
    button_text: Typography,
    button_color: Action_Color,
    button_text_color: Action_Color,
}

Style_Var :: struct {
    pointer: rawptr,
    value: union {
        i32,
        u32,
        f32,
        Inset,
        Action_Color,
        Typography,
    },
}

style: Style
style_vars: [dynamic]Style_Var

get_default_style :: proc() -> Style {
    return {
        text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        text_color = 0xffffffff,

        button_padding = make_inset(x = 6, y = 3),
        button_text = {
            font_size = 12,
            line_height = 18,
        },
        button_color = {
            base = 0x6f3a3aff,
            hover = 0xa85050ff,
            active = 0xd07070ff,
        },
        button_text_color = {
            base = 0xffffffff,
            hover = 0xffffffff,
            active = 0xffffffff
        },
    }
}

init_style :: proc() {
    style = get_default_style()
}

destroy_style :: proc() {
    delete(style_vars)
}

push_style_var :: proc(pointer: ^$T, value: T) where T == i32 || T == u32 || T == f32 || T == Inset || T == Action_Color || T == Text_Style {
    append(&style_vars, Style_Var{
        pointer = pointer,
        value = pointer^,
    })

    pointer^ = value
}

pop_style_var :: proc() {
    if len(style_vars) == 0 {
        return
    }

    var := pop(&style_vars)

    switch v in var.value {
    case i32:
        (^i32)(var.pointer)^ = v
    case u32:
        (^u32)(var.pointer)^ = v
    case f32:
        (^f32)(var.pointer)^ = v
    case Inset:
        (^Inset)(var.pointer)^ = v
    case Action_Color:
        (^Action_Color)(var.pointer)^ = v
    case Typography:
        (^Typography)(var.pointer)^ = v
    }
}
