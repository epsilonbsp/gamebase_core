package imgui

import imd "../imd"

rect :: proc(size: [2]f32, color: u32) {
    advance_cursor()

    cursor := get_cursor()

    imd.draw_2d_rect_tl(cursor, size, color)

    set_prev_size(size)
}
