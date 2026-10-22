package temp

Cursor_Direction :: enum u8 {
    Horizontal,
    Vertical,
}

Cursor :: struct {
    position: [2]f32,
    stride_size: [2]f32,
    total_size: [2]f32,
}

advance_cursor :: proc(cursor: ^Cursor, direction: Cursor_Direction, cell_size: [2]f32, cell_gap: f32 = 0) {
    switch direction {
    case .Horizontal:
        if cell_size.x == 0 {
            return
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + cell_size.x)
        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + cell_size.y)

        cursor.stride_size.x = max(cursor.stride_size.x, cursor.position.x + cell_size.x)
        cursor.stride_size.y = max(cursor.stride_size.y, cell_size.y)

        cursor.position.x += cell_size.x + cell_gap
    case .Vertical:
        if cell_size.y == 0 {
            return
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + cell_size.x)
        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + cell_size.y)

        cursor.stride_size.x = max(cursor.stride_size.x, cell_size.x)
        cursor.stride_size.y = max(cursor.stride_size.y, -cursor.position.y + cell_size.y)

        cursor.position.y -= cell_size.y + cell_gap
    }
}

wrap_cursor :: proc(cursor: ^Cursor, direction: Cursor_Direction, cell_gap: f32 = 0) -> [2]f32 {
    switch direction {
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
