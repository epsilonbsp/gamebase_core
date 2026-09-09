package temp

import imd "../imd"

rect :: proc(size: [2]f32, color: u32) {
    advance_layout()

    position, size := position_layout(size)

    imd.draw_2d_rect_tl(position, size, color)
}
