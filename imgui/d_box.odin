package temp

import imd "../imd"

draw_border_box :: proc(position: [2]f32, size: [2]f32, color: u32, border: Inset, border_color: u32) {
    if border != {} || border_color == 0 {
        imd.draw_2d_rect_tl(position, size, border_color)
    }

    imd.draw_2d_rect_tl(get_box_inner_position(position, border), get_box_inner_size(size, border), color)
}

draw_border_box_round :: proc(position: [2]f32, size: [2]f32, color: u32, border: Inset, border_color: u32, radius: f32) {
    if border != {} || border_color == 0 {
        imd.draw_2d_rrect_tl(position, size, border_color, radius)
    }

    imd.draw_2d_rrect_tl(get_box_inner_position(position, border), get_box_inner_size(size, border), color, radius)
}
