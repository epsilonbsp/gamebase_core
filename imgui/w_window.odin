package temp

import imd "../imd"

begin_window :: proc(title: string) {
    begin_block(
        padding = style.window_padding,
        border = style.window_border,
        cell_gap = 2,
        overflow_x = .Scroll,
        overflow_y = .Scroll,
        identifier = title,
        is_auto_wrap = true
    )

    block := get_block_pointer()

    begin_layer(make_layer(.Window, get_window_order(block.id)), block.id)

    // Body takes hover so items of windows behind it do not react
    interact(block.id, block.position, block.size)

    draw_border_box(block.position, block.size, style.window_body_color, style.window_border, style.window_border_color.base)

    text_info := get_text_info(get_label_text(title), style.window_title_text)

    block.border.top += text_info.size.y

    imd.draw_2d_rect_tl(block.position + get_inset_offset(style.window_border), {block.size.x - style.window_border.left - style.window_border.right, text_info.size.y}, style.window_head_color.base)

    draw_text(block.position + get_inset_offset(style.window_border) + {4, 0}, get_label_text(title), style.window_title_text, style.window_title_color, text_info)

    scrollbar()

    begin_block_content()
}

end_window :: proc() {
    end_block()
    end_layer()
}
