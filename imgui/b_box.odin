package imgui

Box_Layout :: enum {
    Vertical,
    Horizontal,
}

Box_Row :: struct {
    origin: [2]f32,
    size: [2]f32,
}

Box :: struct {
    origin: [2]f32,
    size: [2]f32,
    padding: Inset,
    border: Inset,
    indent: f32,
    gap: [2]f32,
    layout: Box_Layout,
    cursor: [2]f32,
    row: Box_Row,
    row_prev: Box_Row,
    is_restore_row: bool,
    content: [2]f32,
}

make_box :: proc(
    origin: [2]f32, size: [2]f32,
    padding: Inset = {}, border: Inset = {},
    indent: f32 = 0, gap: [2]f32 = {},
    layout: Box_Layout = {},
) -> (box: Box) {
    box.origin = origin
    box.size = size
    box.padding = padding
    box.border = border
    box.indent = indent
    box.gap = gap
    box.layout = layout
    box.cursor = get_box_content_origin(box)
    box.row.origin = box.cursor

    return
}

get_box_content_origin :: proc(box: Box) -> [2]f32 {
    return box.origin + {box.padding.left, -box.padding.top} + {box.border.left, -box.border.top}
}

get_box_padding_origin :: proc(box: Box) -> [2]f32 {
    return box.origin + {box.border.left, -box.border.top}
}

get_box_padding_space :: proc(box: Box) -> [2]f32 {
    return box.size - get_inset_size(box.border)
}

get_box_size_from_content :: proc(box: Box) -> [2]f32 {
    return box.content + get_inset_size(box.padding) + get_inset_size(box.border)
}

get_box_remaining_width :: proc(box: Box) -> f32 {
    return box.size.x - get_inset_size(box.padding).x - get_inset_size(box.border).x - box.row.size.x
}

advance_box_cursor :: proc(box: ^Box, size: [2]f32) {
    if box.layout == .Horizontal || box.is_restore_row == true {
        gap_x := box.row.size.x > 0 ? box.gap.x : 0

        box.cursor.x += size.x + box.gap.x
        box.row.size = {box.row.size.x + gap_x + size.x, max(box.row.size.y, size.y)}

        if box.is_restore_row {
            box.is_restore_row = false

            wrap_box_row(box)
        }
    } else if box.layout == .Vertical {
        if box.row.size == {} {
            box.row.size = size
        }

        wrap_box_row(box)
    }
}

restore_box_row :: proc(box: ^Box) {
    box.row = box.row_prev
    box.row_prev = {}
    box.is_restore_row = true
    box.cursor = box.row.origin + {box.row.size.x, 0} + {box.gap.x, 0}
}

wrap_box_row :: proc(box: ^Box) {
    content_origin := get_box_content_origin(box^)

    box.content = {
        max(box.content.x, box.row.size.x),
        content_origin.y - box.row.origin.y + box.row.size.y,
    }

    box.cursor = {content_origin.x, box.row.origin.y - box.row.size.y - box.gap.y}
    box.row_prev = box.row
    box.row = {origin = box.cursor}
}
