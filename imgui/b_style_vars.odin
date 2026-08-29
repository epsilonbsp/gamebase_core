package imgui

Style_Var :: struct {
    pointer: rawptr,
    value: union {
        i32,
        u32,
        f32,
        Inset,
        Action_Color,
        Text_Style,
    },
}

style_vars: [dynamic]Style_Var

push_style_var :: proc(pointer: ^$T, value: T) where T == i32 || T == u32 || T == f32 || T == Inset || T == Action_Color || T == Text_Style {
    append(&style_stack, Style_Var{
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
    case Text_Style:
        (^Text_Style)(var.pointer)^ = v
    }
}
