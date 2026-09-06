package temp

align_content_x :: proc(position: ^[2]f32, align: Block_Align, inner_width: f32, content_width: f32) {
    if inner_width <= 0 || content_width <= 0 {
        return
    }

    #partial switch align {
    case .Center:
        position.x += (inner_width - content_width) / 2
    case .End:
        position.x += inner_width - content_width
    }
}

align_content_y :: proc(position: ^[2]f32, align: Block_Align, inner_height: f32, content_height: f32) {
    if inner_height <= 0 || content_height <= 0 {
        return
    }

    #partial switch align {
    case .Center:
        position.y -= (inner_height - content_height) / 2
    case .End:
        position.y -= inner_height - content_height
    }
}

justify_content_x :: proc(position: ^[2]f32, align: Block_Align, inner_width: f32, content_width: f32, item_count: i32, item_index: i32, item_gap: f32) {
    if inner_width <= 0 || content_width <= 0 || item_count == 0 {
        return
    }

    inner_width := inner_width - item_gap * (f32(item_count) - 1)

    #partial switch align {
    case .Space_Between:
        if item_count > 1 {
            position.x += (inner_width - content_width) / (f32(item_count) - 1) * f32(item_index)
        }
    case .Space_Around:
        if item_count > 0 {
            position.x += (inner_width - content_width) / f32(item_count) * (f32(item_index) + 0.5)
        }
    case .Space_Evenly:
        position.x += (inner_width - content_width) / (f32(item_count) + 1) * (f32(item_index) + 1)
    }
}

justify_content_y :: proc(position: ^[2]f32, align: Block_Align, inner_height: f32, content_height: f32, item_count: i32, item_index: i32, item_gap: f32) {
    if inner_height <= 0 || content_height <= 0 || item_count == 0 {
        return
    }

    inner_height := inner_height - item_gap * (f32(item_count) - 1)

    #partial switch align {
    case .Space_Between:
        if item_count > 1 {
            position.y -= (inner_height - content_height) / (f32(item_count) - 1) * f32(item_index)
        }
    case .Space_Around:
        if item_count > 0 {
            position.y -= (inner_height - content_height) / f32(item_count) * (f32(item_index) + 0.5)
        }
    case .Space_Evenly:
        position.y -= (inner_height - content_height) / (f32(item_count) + 1) * (f32(item_index) + 1)
    }
}

align_items_x :: proc(position: ^[2]f32, align: Block_Align, inner_width: f32, item_width: f32) {
    if inner_width <= 0 || item_width <= 0 {
        return
    }

    #partial switch align {
    case .Center:
        position.x += inner_width / 2 - item_width / 2
    case .End:
        position.x += inner_width - item_width
    }
}

align_items_y :: proc(position: ^[2]f32, align: Block_Align, inner_height: f32, item_height: f32) {
    if inner_height <= 0 || item_height <= 0 {
        return
    }

    #partial switch align {
    case .Center:
        position.y -= inner_height / 2 - item_height / 2
    case .End:
        position.y -= inner_height - item_height
    }
}
