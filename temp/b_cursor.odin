package temp

Cursor_Direction :: enum u8 {
    Horizontal,
    Vertical,
}

Cursor :: struct {
    direction: Cursor_Direction,
    position: [2]f32,
    stride_size: [2]f32,
    total_size: [2]f32,
}

make_cursor :: proc(direction: Cursor_Direction) -> Cursor {
    return {
        direction = direction,
    }
}

reset_cursor :: proc(cursor: ^Cursor) {
    cursor^ = {}
}

advance_cursor :: proc(cursor: ^Cursor, item_size: [2]f32, cell_size: [2]f32, cell_gap: f32) {
    switch cursor.direction {
    case .Horizontal:
        if cell_size.x == 0 {
            return
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + cell_size.x)
        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + cell_size.y)

        cursor.stride_size.x = max(cursor.stride_size.x, cursor.position.x + item_size.x)
        cursor.stride_size.y = max(cursor.stride_size.y, item_size.y)

        cursor.position.x += cell_size.x + cell_gap
    case .Vertical:
        if cell_size.y == 0 {
            return
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + cell_size.x)
        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + cell_size.y)

        cursor.stride_size.x = max(cursor.stride_size.x, item_size.x)
        cursor.stride_size.y = max(cursor.stride_size.y, -cursor.position.y + item_size.y)

        cursor.position.y -= cell_size.y + cell_gap
    }
}

wrap_cursor :: proc(cursor: ^Cursor, cell_gap: f32) -> [2]f32 {
    switch cursor.direction {
    case .Horizontal:
        if cursor.stride_size.y == 0 {
            return {}
        }

        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + cursor.stride_size.y)

        cursor.position.x = 0
        cursor.position.y -= cursor.stride_size.y + cell_gap
    case .Vertical:
        if cursor.stride_size.x == 0 {
            return {}
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + cursor.stride_size.x)

        cursor.position.x += cursor.stride_size.x + cell_gap
        cursor.position.y = 0
    }

    defer cursor.stride_size = {}

    return cursor.stride_size
}
