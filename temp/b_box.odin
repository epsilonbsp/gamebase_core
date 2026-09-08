package temp

Sizing :: enum u8 {
    Inner,
    Outer,
}

get_box_center :: proc(position: [2]f32, size: [2]f32) -> [2]f32 {
    return position + {size.x / 2, -size.y / 2}
}

get_box_inner_position :: proc(position: [2]f32, inset: Inset) -> [2]f32 {
    return position + {inset.left, -inset.top}
}

get_box_outer_position :: proc(position: [2]f32, inset: Inset) -> [2]f32 {
    return position - {inset.left, -inset.top}
}

get_box_inner_size :: proc(size: [2]f32, inset: Inset) -> [2]f32 {
    return size - get_inset_size(inset)
}

get_box_outer_size :: proc(size: [2]f32, inset: Inset) -> [2]f32 {
    return size + get_inset_size(inset)
}

is_box_mouse_over :: proc(position: [2]f32, size: [2]f32) -> bool {
    mouse_position := get_mouse_position()

    return mouse_position.x >= position.x && mouse_position.x <= position.x + size.x &&
           mouse_position.y <= position.y && mouse_position.y >= position.y - size.y
}

get_box_action :: proc(position: [2]f32, size: [2]f32) -> Action {
    return get_action(is_box_mouse_over(position, size))
}
