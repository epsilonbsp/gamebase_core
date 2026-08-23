package imgui

get_rect_box_center :: proc(position: [2]f32, size: [2]f32) -> [2]f32 {
    return position + {size.x / 2, -size.y / 2}
}

get_rect_box_size :: proc(content: [2]f32, padding: Inset = {}, border: Inset = {}) -> [2]f32 {
    return content + get_inset_size(padding) + get_inset_size(border)
}

get_rect_padding_position :: proc(position: [2]f32, border: Inset = {}) -> [2]f32 {
    return position + {border.left, -border.top}
}

get_rect_padding_space :: proc(size: [2]f32, border: Inset = {}) -> [2]f32 {
    return size - get_inset_size(border)
}

get_rect_content_position :: proc(position: [2]f32, padding: Inset = {}, border: Inset = {}) -> [2]f32 {
    return position + {padding.left, -padding.top} + {border.left, -border.top}
}

get_rect_content_space :: proc(size: [2]f32, padding: Inset = {}, border: Inset = {}) -> [2]f32 {
    return size - get_inset_size(padding) - get_inset_size(border)
}

is_rect_mouse_over :: proc(position: [2]f32, size: [2]f32) -> bool {
    mouse_position := get_mouse_position()

    return mouse_position.x >= position.x && mouse_position.x <= position.x + size.x &&
           mouse_position.y <= position.y && mouse_position.y >= position.y - size.y
}
