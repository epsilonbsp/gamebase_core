package imgui

import imd "../imd"

Window :: struct {
    origin: [2]f32,
    size: [2]f32,
}

windows: map[string]Window

get_window :: proc(title: string, is_create_empty: bool = false) -> (window: ^Window, ok: bool) {
    window, ok = &windows[title]

    if !ok && is_create_empty {
        windows[title] = {}
    }

    window, _ = &windows[title]

    return
}

begin_window :: proc(title: string, size: [2]f32) {
    advance_cursor()

    window, ok := get_window(title, true)

    if !ok {
        window.origin = get_cursor()
        window.size = size
    }

    box := push_box(make_box(
        id = title,
        origin = window.origin,
        size = window.size,
        padding = style.window_padding,
        border = style.window_border,
        item_gap = style.window_gap,
    ))

    imd.draw_2d_rect_tl(window.origin, window.size, style.window_border_color)
    imd.draw_2d_rect_tl(get_box_padding_origin(box), get_box_padding_space(box), style.window_box_color)

    imd.set_clip_rect(get_box_content_origin(box), get_box_content_space(box))
}

end_window :: proc() {
    box := pop_box()
    window, ok := get_window(box.id)

    if ok {
        window.size = box.size
    }

    imd.set_clip_rect({})
}
