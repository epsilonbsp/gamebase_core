package imgui

import imd "../imd"

rect :: proc(size: [2]f32, color: u32) {
    box := get_box()

    imd.draw_2d_rect_tl(box.cursor, size, color)

    advance_cursor(size)
}
