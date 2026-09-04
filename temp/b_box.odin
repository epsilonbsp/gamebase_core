package temp

Box :: struct {
    position: [2]f32,
    size: [2]f32,
}

make_box :: proc(position: [2]f32, size: [2]f32) -> Box {
    return {
        position = position,
        size = size,
    }
}

resize_box :: proc(box: ^Box, content_size: [2]f32) {
    box.size.x = box.size.x != 0 || content_size.x == 0 ? box.size.x : content_size.x
    box.size.y = box.size.y != 0 || content_size.y == 0 ? box.size.y : content_size.y
}
