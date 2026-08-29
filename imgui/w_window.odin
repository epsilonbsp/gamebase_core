package imgui

import imd "../imd"

begin_window :: proc(position: [2]f32, size: [2]f32) {
    push_box(make_box(
        origin = position,
        size = size,
        border = style.window_box.border,
        padding = style.window_box.padding,
        gap = style.window_box.gap,
    ))

    box := get_box()

    imd.draw_2d_rect_tl(position, size, style.window_border_color)
    imd.draw_2d_rect_tl(get_box_padding_origin(box^), get_box_padding_space(box^), style.window_box_color)
}

end_window :: proc() {
    pop_box()
}
