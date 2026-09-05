package temp

import imd "../imd"

rect :: proc(size: [2]f32, color: u32, text: string = "") {
    advance_layout()

    position := position_layout(size)

    imd.draw_2d_rect_tl(position, size, color)
    imd.draw_2d_text(position + {size.x / 2, -size.y / 2}, text, imd.get_default_font(.Regular), 16, 16, 0x000000ff)
}
