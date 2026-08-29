package imgui

get_cursor :: proc() -> [2]f32 {
    return get_box().cursor
}

advance_cursor :: proc(size: [2]f32) {
    advance_box_cursor(get_box(), size)
}

same_row :: proc() {
    restore_box_row(get_box())
}

wrap_row :: proc() {
    wrap_box_row(get_box())
}

indent :: proc(amount: f32) {
    box := get_box()

    box.indent += amount
    box.cursor.x += amount
}

unindent :: proc(amount: f32) {
    box := get_box()

    box.indent -= amount
    box.cursor.x -= amount
}
