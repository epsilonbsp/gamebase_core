package temp

import imd "../imd"

separator :: proc() {
    advance_layout()

    // Layout
    content_size := [2]f32{get_block_inner_size(get_block_pointer()).x, style.separator_size + style.separator_margin * 2}
    position, size := position_layout(content_size)

    line_position := [2]f32{0, -style.separator_margin}

    // Draw
    imd.draw_2d_rect_tl(position + line_position, {size.x, style.separator_size}, style.separator_color)
}
