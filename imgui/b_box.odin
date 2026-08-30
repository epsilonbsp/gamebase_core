package imgui

Box_Layout :: enum {
    Vertical,
    Horizontal,
}

Box :: struct {
    id: string,
    origin: [2]f32,
    size: [2]f32,
    padding: Inset,
    border: Inset,
    item_gap: [2]f32,
    layout: Box_Layout,
    cursor: [2]f32,
    content_size: [2]f32,
    row_size: [2]f32,
    prev_size: [2]f32,
}

make_box :: proc(
    id: string = "",
    origin: [2]f32 = {}, size: [2]f32 = {},
    padding: Inset = {}, border: Inset = {},
    item_gap: [2]f32 = {},
    layout: Box_Layout = .Vertical,
) -> Box {
    return {
        id = id,
        origin = origin,
        size = size,
        padding = padding,
        border = border,
        item_gap = item_gap,
        layout = layout,
    }
}

get_box_content_origin :: proc(box: ^Box) -> [2]f32 {
    return box.origin + {box.padding.left, -box.padding.top} + {box.border.left, -box.border.top}
}

get_box_content_space :: proc(box: ^Box) -> [2]f32 {
    return box.size - get_inset_size(box.padding) - get_inset_size(box.border)
}

get_box_padding_origin :: proc(box: ^Box) -> [2]f32 {
    return box.origin + {box.border.left, -box.border.top}
}

get_box_padding_space :: proc(box: ^Box) -> [2]f32 {
    return box.size - get_inset_size(box.border)
}

get_box_size_from_content :: proc(box: ^Box) -> [2]f32 {
    return box.content_size + get_inset_size(box.padding) + get_inset_size(box.border)
}

get_box_remaining_width :: proc(box: Box) -> f32 {
    return box.size.x - get_inset_size(box.padding).x - get_inset_size(box.border).x
}

get_box_cursor :: proc(box: ^Box) -> [2]f32 {
    return get_box_content_origin(box) + box.cursor
}

advance_box_cursor :: proc(box: ^Box) {
    if box.prev_size == {} {
        return
    }

    box.content_size.x = max(box.content_size.x, box.cursor.x + box.prev_size.x)
    box.content_size.y = max(box.content_size.y, -box.cursor.y + box.prev_size.y)

    switch box.layout {
    case .Vertical:
        box.cursor.x = 0
        box.cursor.y -= max(box.row_size.y, box.prev_size.y) + box.item_gap.y

        box.row_size = {}
    case .Horizontal:
        box.cursor.x += box.prev_size.x + box.item_gap.x

        box.row_size.x += box.prev_size.x + box.item_gap.x
        box.row_size.y = max(box.row_size.y, box.prev_size.y)
    }

    box.prev_size = {}
}
