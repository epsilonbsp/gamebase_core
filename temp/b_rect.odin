package temp

get_rect_center :: proc(position: [2]f32, size: [2]f32) -> [2]f32 {
    return position + {size.x / 2, -size.y / 2}
}

get_rect_border_position :: proc(position: [2]f32, margin: Inset = {}) -> [2]f32 {
    return position + {margin.left, -margin.top}
}

get_rect_padding_position :: proc(position: [2]f32, margin: Inset = {}, border: Inset = {}) -> [2]f32 {
    return position + {margin.left, -margin.top} + {border.left, -border.top}
}

get_rect_content_position :: proc(position: [2]f32, margin: Inset = {}, border: Inset = {}, padding: Inset = {}) -> [2]f32 {
    return position + {margin.left, -margin.top} + {border.left, -border.top} + {padding.left, -padding.top}
}

get_rect_border_size :: proc(size: [2]f32, margin: Inset = {}) -> [2]f32 {
    return size - get_inset_size(margin)
}

get_rect_padding_size :: proc(size: [2]f32, margin: Inset = {}, border: Inset = {}) -> [2]f32 {
    return size - get_inset_size(margin) - get_inset_size(border)
}

get_rect_content_size :: proc(size: [2]f32, margin: Inset = {}, border: Inset = {}, padding: Inset = {}) -> [2]f32 {
    return size - get_inset_size(margin) - get_inset_size(border) - get_inset_size(padding)
}
