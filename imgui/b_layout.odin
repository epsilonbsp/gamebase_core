package imgui

advance_cursor :: proc(size: [2]f32) {
    if box := get_box_pointer(); box != nil {
        advance_box_cursor(box, size)
    }
}

same_row :: proc() {
    if box := get_box_pointer(); box != nil {
        restore_box_row(box)
    }
}

wrap_row :: proc() {
    if box := get_box_pointer(); box != nil {
        wrap_box_row(box)
    }
}

indent :: proc(amount: f32) {
    if box := get_box_pointer(); box != nil {
        box.indent += amount
        box.cursor.x += amount
    }
}

unindent :: proc(amount: f32) {
    if box := get_box_pointer(); box != nil {
        box.indent -= amount
        box.cursor.x -= amount
    }
}
