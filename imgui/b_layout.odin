package imgui

layout: struct {
    boxes: [dynamic]Box,
    is_same_row: bool,
}

get_box :: proc() -> ^Box {
    return &layout.boxes[len(layout.boxes) - 1]
}

push_box :: proc(box: Box) -> ^Box {
    append(&layout.boxes, box)

    return get_box()
}

pop_box :: proc() -> Box {
    if len(layout.boxes) <= 1 {
        return {}
    }

    advance_cursor()

    box := pop(&layout.boxes)

    size := get_box_size_from_content(&box)
    box.size.x = box.size.x >= 0 ? box.size.x : size.x
    box.size.y = box.size.y >= 0 ? box.size.y : size.y

    set_prev_size(box.size)

    return box
}

clear_boxes :: proc() {
    clear(&layout.boxes)
}

set_layout :: proc(layout: Box_Layout) {
    box := get_box()

    box.layout = layout
}

get_cursor :: proc() -> [2]f32 {
    return get_box_cursor(get_box())
}

advance_cursor :: proc() {
    box := get_box()

    if layout.is_same_row {
        box.layout = .Horizontal
    }

    advance_box_cursor(box)

    if layout.is_same_row {
        box.layout = .Vertical
        layout.is_same_row = false
    }
}

set_prev_size :: proc(prev_size: [2]f32) {
    box := get_box()

    box.prev_size = prev_size
}

same_row :: proc() {
    layout.is_same_row = true
}

wrap_row :: proc() {
    box := get_box()
    layout := box.layout

    box.layout = .Vertical

    advance_cursor()

    box.layout = layout
}
