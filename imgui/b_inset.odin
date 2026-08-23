package imgui

Inset :: struct {
    left: f32,
    right: f32,
    bottom: f32,
    top: f32,
}

make_inset :: proc(
    left: f32 = 0, right: f32 = 0, bottom: f32 = 0, top: f32 = 0,
    x: f32 = 0, y: f32 = 0,
    all: f32 = 0,
) -> Inset {
    return {
        left = left + x + all,
        right = right + x + all,
        bottom = bottom + y + all,
        top = top + y + all,
    }
}

get_inset_size :: proc(inset: Inset) -> [2]f32 {
    return {inset.left + inset.right, inset.bottom + inset.top}
}
