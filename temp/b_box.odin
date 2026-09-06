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
