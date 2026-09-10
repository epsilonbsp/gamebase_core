package temp

import imd "../imd"

rect :: proc(size: [2]f32, color: u32) {
    advance_layout()

    // Layout
    position, size := position_layout(size)

    // Draw
    imd.draw_2d_rect_tl(position, size, color)
}
