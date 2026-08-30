package imgui

import imd "../imd"

trees: map[string]bool

begin_tree :: proc(title: string) -> bool {
    advance_cursor()

    box := get_box()
    cursor := get_cursor()

    font := get_font(style.tree_head_text.font_weight)
    text_info := imd.get_text_info(title, font, style.tree_head_text.font_size, style.tree_head_text.line_height)

    box_size := [2]f32{get_box_remaining_width(box^), text_info.size.y + style.tree_head_padding.bottom + style.tree_head_padding.top}
    icon_size := text_info.size.y * 0.4
    icon_center := cursor + {style.tree_head_padding.left + icon_size / 2, -box_size.y / 2}
    text_position := icon_center + {icon_size, 0}

    action_state := get_rect_action_state(cursor, box_size)

    if title not_in trees {
        trees[title] = true
    }

    open := trees[title]

    if action_state != .None && was_button_released(._1) {
        open = !open
        trees[title] = open
    }

    box_color := get_action_color(action_state, style.tree_head_color)
    text_color := get_action_color(action_state, style.tree_head_text_color)

    imd.draw_2d_rect_tl(cursor, box_size, box_color)
    draw_chevron(icon_center, icon_size, open ? .Down : .Right, text_color)
    imd.draw_2d_text_ml(text_position, title, font, style.tree_head_text.font_size, style.tree_head_text.line_height, text_color, text_info)

    set_prev_size(box_size)
    advance_cursor()

    if open {
        box := get_box()

        push_box(make_box(
            origin = get_box_cursor(box),
            size = {box_size.x, 0},
            padding = style.tree_body_padding,
            item_gap = style.tree_body_gap,
        ))
    }

    return open
}

end_tree :: proc() {
    pop_box()
}
