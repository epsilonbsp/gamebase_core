package temp

import "core:fmt"

import imd "../imd"

// Row of one or more equally sized elements followed by a label
Field :: struct {
    position: [2]f32,
    size: [2]f32,
    element_size: [2]f32,
    label: string,
    label_position: [2]f32,
    label_info: imd.Text_Info,
}

get_field_inset :: proc() -> Inset {
    return sum_insets(make_inset(all = style.field_border), style.field_padding)
}

get_field_height :: proc() -> f32 {
    return style.field_text.line_height + get_inset_size(get_field_inset()).y
}

// Reserved width is kept free after the elements, for content that is not an element
begin_field :: proc(label: string, element_count: int, reserved_width: f32 = 0) -> (field: Field) {
    advance_layout()

    push_id(label)

    field.label = get_label_text(label)
    field.label_info = get_text_info(field.label, style.label_text)

    label_width := len(field.label) > 0 ? field.label_info.size.x + style.label_gap : 0
    label_width += reserved_width > 0 ? reserved_width + style.field_gap : 0
    element_height := get_field_height()

    // Layout
    content_size := [2]f32{style.field_width, max(element_height, field.label_info.size.y)}
    field.position, field.size = position_layout(content_size)

    field.element_size.x = (field.size.x - label_width - style.field_gap * f32(element_count - 1)) / f32(element_count)
    field.element_size.y = element_height

    field.label_position.x = field.size.x - field.label_info.size.x

    align_y(&field.label_position, .Center, field.size.y, field.label_info.size.y)

    return
}

end_field :: proc(field: Field) {
    // Draw
    if len(field.label) > 0 {
        draw_text(field.position + field.label_position, field.label, style.label_text, style.label_text_color, field.label_info)
    }

    pop_id()
}

get_field_element_position :: proc(field: Field, index: int) -> (position: [2]f32) {
    position.x = (field.element_size.x + style.field_gap) * f32(index)

    align_y(&position, .Center, field.size.y, field.element_size.y)

    return field.position + position
}

draw_field_box :: proc(position: [2]f32, size: [2]f32, action: Action) {
    draw_border_box(
        position,
        size,
        get_action_color(action, style.field_color),
        make_inset(all = style.field_border),
        get_action_color(action, style.field_border_color),
    )
}

draw_field_value :: proc(position: [2]f32, size: [2]f32, value: $T, format: string) {
    text_buffer: [64]byte
    text := fmt.bprintf(text_buffer[:], format, value)

    // Text
    text_info := get_text_info(text, style.field_text)
    text_position: [2]f32

    align_x(&text_position, .Center, size.x, text_info.size.x)
    align_y(&text_position, .Center, size.y, text_info.size.y)

    // Draw
    draw_text(position + text_position, text, style.field_text, style.field_text_color, text_info)
}

draw_field_text :: proc(position: [2]f32, size: [2]f32, text: string, max_x: f32 = 1e30) {
    // Text
    text_info := get_text_info(text, style.field_text)
    text_position: [2]f32

    align_y(&text_position, .Center, size.y, text_info.size.y)

    // Draw
    draw_text(position + text_position, text, style.field_text, style.field_text_color, text_info, max_x)
}
