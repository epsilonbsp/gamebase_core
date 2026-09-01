package imgui

import imd "../imd"

Text_Style :: struct {
    font_size: f32,
    line_height: f32,
    font_weight: imd.Font_Weight,
}

Action_Color :: struct {
    none: u32,
    hover: u32,
    active: u32,
}

Style :: struct {
    window_border: Inset,
    window_padding: Inset,
    window_gap: [2]f32,
    window_box_color: u32,
    window_border_color: u32,

    text: Text_Style,
    text_color: u32,

    button_padding: Inset,
    button_text: Text_Style,
    button_box_color: Action_Color,
    button_text_color: Action_Color,

    label_gap: f32,
    label_text: Text_Style,
    label_color: u32,

    field_border: Inset,
    field_padding: Inset,
    field_gap: [2]f32,
    field_text: Text_Style,
    field_box_color: Action_Color,
    field_border_color: Action_Color,
    field_text_color: Action_Color,

    slider_color: Action_Color,

    checkbox_size: f32,
    checkbox_border: f32,
    checkbox_check_size: f32,
    checkbox_box_color: Action_Color,
    checkbox_border_color: Action_Color,
    checkbox_check_color: Action_Color,

    accordion_padding: Inset,
    accordion_text: Text_Style,
    accordion_box_color: Action_Color,
    accordion_text_color: Action_Color,

    tree_head_padding: Inset,
    tree_head_text: Text_Style,
    tree_body_padding: Inset,
    tree_body_gap: [2]f32,
    tree_head_color: Action_Color,
    tree_head_text_color: Action_Color
}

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

style: Style
style_vars: [dynamic]Style_Var

init_style :: proc() {
    style = get_default_style()
}

destroy_style :: proc() {
    delete(style_vars)
}

make_action_color :: proc(default: u32) -> Action_Color {
    return {
        none = default,
        hover = default,
        active = default,
    }
}

get_action_color :: proc(action_state: Action_State, action_color: Action_Color) -> u32 {
    switch action_state {
    case .None:
        return action_color.none
    case .Hover:
        return action_color.hover
    case .Active:
        return action_color.active
    }

    return action_color.none
}

get_default_style :: proc() -> Style {
    return {
        window_border = make_inset(all = 2),
        window_padding = make_inset(all = 4),
        window_gap = {2, 2},
        window_box_color = 0x1e1e1eff,
        window_border_color = 0x111111ff,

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
        button_box_color = {
            none = 0x6f3a3aff,
            hover = 0xa85050ff,
            active = 0xd07070ff,
        },
        button_text_color = {
            none = 0xffffffff,
            hover = 0xffffffff,
            active = 0xffffffff
        },

        label_gap = 4,
        label_text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        label_color = 0xddccccff,

        field_border = make_inset(all = 1),
        field_padding = make_inset(all = 4),
        field_gap = {2, 2},
        field_text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        field_box_color = {
            none = 0x221111ff,
            hover = 0x4a2222ff,
            active = 0x783333ff,
        },
        field_border_color = {
            none = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },
        field_text_color = {
            none = 0xffffffff,
            hover = 0xffffffff,
            active = 0xffffffff,
        },

        slider_color = {
            none = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },

        checkbox_size = 18,
        checkbox_border = 1,
        checkbox_check_size = 10,
        checkbox_box_color = {
            none = 0x221111ff,
            hover = 0x4a2222ff,
            active = 0x783333ff,
        },
        checkbox_border_color = {
            none = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },
        checkbox_check_color = {
            none = 0x442222ff,
            hover = 0x803838ff,
            active = 0xaa5050ff,
        },

        accordion_padding = make_inset(all = 4),
        accordion_text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        accordion_box_color = {
            none = 0x402525ff,
            hover = 0x783c3cff,
            active = 0xa85555ff,
        },
        accordion_text_color = {
            none = 0xffffffff,
            hover = 0xffffffff,
            active = 0xffffffff,
        },

        tree_head_padding = make_inset(x = 4, y = 1),
        tree_head_text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        tree_body_padding = make_inset(8, 0, 0, 4),
        tree_body_gap = {2, 2},
        tree_head_color = {
            none = 0x1e1e1eff,
            hover = 0x783c3cff,
            active = 0xa85555ff,
        },
        tree_head_text_color = {
            none = 0xffffffff,
            hover = 0xffffffff,
            active = 0xffffffff,
        },
    }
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
    case Text_Style:
        (^Text_Style)(var.pointer)^ = v
    }
}
