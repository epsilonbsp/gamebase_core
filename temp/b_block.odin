package temp

Block_Type :: enum u8 {
    Flow,
    Flex,
    Grid,
}

Block_Mode :: enum u8 {
    Same_Stride,
    Next_Stride,
}

Block_Direction :: enum u8 {
    Horizontal,
    Vertical,
}

Block_Align :: enum u8 {
    Start,
    Center,
    End,
    Space_Between,
    Space_Around,
    Space_Evenly,
}

Block_Overflow :: enum u8 {
    Visible,
    Hidden,
    Scroll,
}

Block :: struct {
    position: [2]f32,
    size: [2]f32,
    padding: Inset,
    border: Inset,
    cell_gap: [2]f32,
    type: Block_Type,
    mode: Block_Mode,
    direction: Block_Direction,
    align_content_x: Block_Align,
    align_content_y: Block_Align,
    align_items_x: Block_Align,
    align_items_y: Block_Align,
    overflow_x: Block_Overflow,
    overflow_y: Block_Overflow,
    is_auto_wrap: bool,
    column_count: i32,
    identifier: string,
    cursor: Cursor,
    grid_index: [2]i32,
    item_count: i32,
}

make_block :: proc(
    position: [2]f32 = {},
    size: [2]f32 = {},
    padding: Inset = {},
    border: Inset = {},
    cell_gap: [2]f32 = {},
    type: Block_Type = .Flow,
    mode: Block_Mode = .Same_Stride,
    direction: Block_Direction = .Horizontal,
    align_content_x: Block_Align = .Start,
    align_content_y: Block_Align = .Start,
    align_items_x: Block_Align = .Start,
    align_items_y: Block_Align = .Start,
    overflow_x: Block_Overflow = .Visible,
    overflow_y: Block_Overflow = .Visible,
    is_auto_wrap: bool = false,
    column_count: i32 = 1,
    identifier: string = "",
    is_clip: bool = false,
) -> Block {
    return {
        position = position,
        size = size,
        padding = padding,
        border = border,
        cell_gap = cell_gap,
        type = type,
        mode = mode,
        direction = direction,
        align_content_x = align_content_x,
        align_content_y = align_content_y,
        align_items_x = align_items_x,
        align_items_y = align_items_y,
        overflow_x = overflow_x,
        overflow_y = overflow_y,
        is_auto_wrap = is_auto_wrap,
        column_count = column_count,
        identifier = identifier,
    }
}

get_block_inset :: proc(block: ^Block) -> Inset {
    return sum_insets(block.padding, block.border)
}

get_block_padding_position :: proc(block: ^Block) -> [2]f32 {
    return block.position + get_inset_offset(block.border)
}

get_block_padding_size :: proc(block: ^Block) -> [2]f32 {
    return block.size - get_inset_size(block.border)
}

get_block_inner_position :: proc(block: ^Block) -> [2]f32 {
    return block.position + get_inset_offset(get_block_inset(block))
}

get_block_inner_size :: proc(block: ^Block) -> [2]f32 {
    return block.size - get_inset_size(get_block_inset(block))
}

advance_block_cursor :: proc(block: ^Block, cell_size: [2]f32) {
    advance_cursor(&block.cursor, Cursor_Direction(block.direction), cell_size, block.direction == .Horizontal ? block.cell_gap.x : block.cell_gap.y)
}

wrap_block_cursor :: proc(block: ^Block) -> [2]f32 {
    return wrap_cursor(&block.cursor, Cursor_Direction(block.direction), block.direction == .Horizontal ? block.cell_gap.y : block.cell_gap.x)
}

get_block_flow_available_size :: proc(block: ^Block) -> [2]f32 {
    return block.size
}

get_block_flex_available_size :: proc(block: ^Block, block_state: ^Block_State, block_state_ok: bool) -> (size: [2]f32) {
    size = block.size

    if block_state_ok {
        row := get_block_stride(block_state, block.grid_index.y + block.column_count)

        switch block.direction {
        case .Horizontal:
            if !block.is_auto_wrap {
                size.x -= row.space.x + block.cell_gap.x * (f32(row.item_count) - 1)
                size.x /= max(1, f32(row.space_count))
            }

            size.y = row.size.y
        case .Vertical:
            size.x = row.size.x

            if !block.is_auto_wrap {
                size.y -= row.space.y + block.cell_gap.x * (f32(row.item_count) - 1)
                size.y /= max(1, f32(row.space_count))
            }
        }
    }

    return
}

get_block_grid_available_size :: proc(block: ^Block, block_state: ^Block_State, block_state_ok: bool) -> [2]f32 {
    if block_state_ok {
        column := get_block_stride(block_state, block.grid_index.x)
        row := get_block_stride(block_state, block.grid_index.y + block.column_count)

        switch block.direction {
        case .Horizontal:
            return {column.size.x, row.size.y}
        case .Vertical:
            return {row.size.x, column.size.y}
        }
    }

    return block.size
}

get_block_available_size :: proc(block: ^Block, block_state: ^Block_State, block_state_ok: bool) -> [2]f32 {
    switch block.type {
    case .Flow:
        return get_block_flow_available_size(block)
    case .Flex:
        return get_block_flex_available_size(block, block_state, block_state_ok)
    case .Grid:
        return get_block_grid_available_size(block, block_state, block_state_ok)
    case:
        return {}
    }
}
