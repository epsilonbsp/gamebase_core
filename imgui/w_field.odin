package imgui

field_setup :: proc(position: [2]f32, row_width: f32, label_size: [2]f32, input_count: int) -> (
    row_size: [2]f32,
    input_position: [2]f32,
    input_size: [2]f32,
    label_position: [2]f32
) {
    label_width := label_size.x > 0 ? label_size.x + style.label_gap : 0

    input_size = {
        (row_width - f32(input_count - 1) * style.field_box.gap.x - label_width) / f32(input_count),
        style.field_text.line_height + style.field_box.padding.top + style.field_box.padding.bottom,
    }

    row_size = {row_width, max(label_size.y, input_size.y)}

    input_position = position + {0, -row_size.y / 2 + input_size.y / 2}
    label_position = position + {row_width - label_size.x, -row_size.y / 2 + label_size.y / 2}

    return
}
