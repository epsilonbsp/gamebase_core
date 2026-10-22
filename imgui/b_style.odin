package temp

import imd "../imd"

Style :: struct {
    scrollbar_size: f32,
    scrollbar_padding: f32,
    scrollbar_color: u32,
    track_color: u32,
    thumb_color: Action_Color,

    window_padding: Inset,
    window_border: Inset,
    window_border_color: Action_Color,
    window_head_color: Action_Color,
    window_body_color: u32,
    window_title_text: Typography,
    window_title_color: u32,
    window_title_padding: f32,
    window_collapse_icon_scale: f32,
    window_resize_size: f32,
    window_min_size: [2]f32,

    text: Typography,
    text_color: u32,

    button_padding: Inset,
    button_color: Action_Color,
    button_text: Typography,
    button_text_color: u32,

    checkbox_size: f32,
    checkbox_color: Action_Color,
    checkbox_border: f32,
    checkbox_border_color: Action_Color,
    checkbox_check_size: f32,
    checkbox_check_color: Action_Color,
    checkbox_gap: f32,
    checkbox_text: Typography,
    checkbox_text_color: u32,

    label_gap: f32,
    label_text: Typography,
    label_text_color: u32,

    field_width: f32,
    field_gap: f32,
    field_padding: Inset,
    field_border: f32,
    field_color: Action_Color,
    field_border_color: Action_Color,
    field_text: Typography,
    field_text_color: u32,
    field_selection_color: u32,
    field_caret_color: u32,

    slider_fill_color: Action_Color,

    dropdown_icon_scale: f32,

    separator_size: f32,
    separator_margin: f32,
    separator_color: u32,

    accordion_padding: Inset,
    accordion_color: Action_Color,
    accordion_icon_scale: f32,
    accordion_text: Typography,
    accordion_text_color: u32,

    tree_head_padding: Inset,
    tree_head_color: Action_Color,
    tree_head_icon_scale: f32,
    tree_head_text: Typography,
    tree_head_text_color: u32,
    tree_body_padding: Inset,
    tree_body_gap: [2]f32,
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
        scrollbar_size = 10,
        scrollbar_padding = 1,
        scrollbar_color = 0x1e1e1eff,
        track_color = 0x1e1e1eff,
        thumb_color = {
            base = 0x6f3a3aff,
            hover = 0xa85050ff,
            active = 0xd07070ff,
        },

        window_padding = make_inset(all = 4),
        window_border = make_inset(all = 1),
        window_border_color = {
            base = 0xffffffff,
            hover = 0x111111ff,
            active = 0x661111ff,
        },
        window_head_color = {
            base = 0x6e2d2dff,
            hover = 0x6e2d2dff,
            active = 0xa03535ff,
        },
        window_body_color = 0x1e1e1eff,
        window_title_text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        window_title_color = 0xffffffff,
        window_title_padding = 4,
        window_collapse_icon_scale = 0.4,
        window_resize_size = 4,
        window_min_size = {80, 40},

        text = {
            font_size = 12,
            line_height = 18,
            font_weight = .Regular,
        },
        text_color = 0xffffffff,

        button_padding = make_inset(x = 6, y = 3),
            button_color = {
            base = 0x6f3a3aff,
            hover = 0xa85050ff,
            active = 0xd07070ff,
        },
        button_text = {
            font_size = 12,
            line_height = 18,
        },
        button_text_color = 0xffffffff,

        checkbox_size = 18,
        checkbox_color = {
            base = 0x221111ff,
            hover = 0x4a2222ff,
            active = 0x783333ff,
        },
        checkbox_border = 1,
        checkbox_border_color = {
            base = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },
        checkbox_check_size = 10,
        checkbox_check_color = {
            base = 0x442222ff,
            hover = 0x803838ff,
            active = 0xaa5050ff,
        },
        checkbox_gap = 2,
        checkbox_text = {
            font_size = 12,
            line_height = 18,
        },
        checkbox_text_color = 0xffffffff,

        label_gap = 4,
        label_text = {
            font_size = 12,
            line_height = 18,
        },
        label_text_color = 0xddccccff,

        field_width = 200,
        field_gap = 2,
        field_padding = make_inset(x = 4, y = 2),
        field_border = 1,
        field_color = {
            base = 0x221111ff,
            hover = 0x4a2222ff,
            active = 0x783333ff,
        },
        field_border_color = {
            base = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },
        field_text = {
            font_size = 12,
            line_height = 18,
        },
        field_text_color = 0xffffffff,
        field_selection_color = 0xae6666ff,
        field_caret_color = 0xffffffff,

        slider_fill_color = {
            base = 0x553333ff,
            hover = 0x884c4cff,
            active = 0xae6666ff,
        },

        dropdown_icon_scale = 0.4,

        separator_size = 1,
        separator_margin = 4,
        separator_color = 0x553333ff,

        accordion_padding = make_inset(all = 4),
        accordion_color = {
            base = 0x402525ff,
            hover = 0x783c3cff,
            active = 0xa85555ff,
        },
        accordion_icon_scale = 0.5,
        accordion_text = {
            font_size = 12,
            line_height = 18,
        },
        accordion_text_color = 0xffffffff,

        tree_head_padding = make_inset(x = 4, y = 1),
        tree_head_color = {
            base = 0x1e1e1eff,
            hover = 0x783c3cff,
            active = 0xa85555ff,
        },
        tree_head_icon_scale = 0.4,
        tree_head_text = {
            font_size = 12,
            line_height = 18,
        },
        tree_head_text_color = 0xffffffff,
        tree_body_padding = make_inset(left = 8, top = 2),
        tree_body_gap = {2, 2},
    }
}

init_style :: proc() {
    style = get_default_style()
}

destroy_style :: proc() {
    delete(style_vars)
}

push_style_var :: proc(pointer: ^$T, value: T) where T == i32 || T == u32 || T == f32 || T == Inset || T == Action_Color || T == Typography {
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
