package temp

Cursor_Direction :: enum {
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

advance_cursor :: proc(cursor: ^Cursor, item_size: [2]f32, item_gap: f32) {
    switch cursor.direction {
    case .Horizontal:
        if item_size.x == 0 {
            return
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + item_size.x)
        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + item_size.y)

        cursor.position.x += item_size.x + item_gap

        cursor.stride_size.x += item_size.x
        cursor.stride_size.y = max(cursor.stride_size.y, item_size.y)
    case .Vertical:
        if item_size.y == 0 {
            return
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + item_size.x)
        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + item_size.y)

        cursor.position.y -= item_size.y + item_gap

        cursor.stride_size.x = max(cursor.stride_size.x, item_size.x)
        cursor.stride_size.y += item_size.y
    }
}

wrap_cursor :: proc(cursor: ^Cursor, item_gap: f32) -> [2]f32 {
    switch cursor.direction {
    case .Horizontal:
        if cursor.stride_size.y == 0 {
            return {}
        }

        cursor.total_size.y = max(cursor.total_size.y, -cursor.position.y + cursor.stride_size.y)

        cursor.position.x = 0
        cursor.position.y -= cursor.stride_size.y + item_gap
    case .Vertical:
        if cursor.stride_size.x == 0 {
            return {}
        }

        cursor.total_size.x = max(cursor.total_size.x, cursor.position.x + cursor.stride_size.x)

        cursor.position.x += cursor.stride_size.x + item_gap
        cursor.position.y = 0
    }

    defer cursor.stride_size = {}

    return cursor.stride_size
}
