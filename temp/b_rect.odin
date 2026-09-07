package temp

get_rect_center :: proc(position: [2]f32, size: [2]f32) -> [2]f32 {
    return position + {size.x / 2, -size.y / 2}
}

get_rect_inner_position :: proc(position: [2]f32, inset: Inset) -> [2]f32 {
    return position + {inset.left, -inset.top}
}

get_rect_outer_position :: proc(position: [2]f32, inset: Inset) -> [2]f32 {
    return position - {inset.left, -inset.top}
}

get_rect_inner_size :: proc(size: [2]f32, inset: Inset) -> [2]f32 {
    return size - get_inset_size(inset)
}

get_rect_outer_size :: proc(size: [2]f32, inset: Inset) -> [2]f32 {
    return size + get_inset_size(inset)
}
