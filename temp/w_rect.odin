package temp

import imd "../imd"

rect :: proc(size: [2]f32, color: u32) {
    advance_layout()

    imd.draw_2d_rect_tl(position_layout(size), size, color)
}
