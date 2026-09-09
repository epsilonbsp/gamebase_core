package temp

import imd "../imd"

draw_border_box :: proc(position: [2]f32, size: [2]f32, color: u32, border: Inset, border_color: u32) {
    if border != {} {
        imd.draw_2d_rect_tl(position, size, border_color)
    }

    imd.draw_2d_rect_tl(get_box_inner_position(position, border), get_box_inner_size(size, border), color)
}
