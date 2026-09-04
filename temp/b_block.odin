package temp

Block_Type :: enum {
    Flow,
    Flex,
    Grid,
}

Block_Direction :: enum {
    Horizontal,
    Vertical,
}

Block_Align :: enum {
    Start,
    Center,
    End,
}

Block :: struct {
    box: Box,
    cursor: Cursor,
    type: Block_Type,
    direction: Block_Direction,
    align_content_x: Block_Align,
    align_content_y: Block_Align,
    align_items_x: Block_Align,
    align_items_y: Block_Align,
    item_gap: [2]f32,
    is_wrap: bool,
    identifier: string,
    grid: [2]i32,
}

Block_State :: struct {
    item_count: i32,
    content_size: [2]f32,
    row_sizes: [dynamic]f32,
    column_sizes: [dynamic]f32,
}

make_block :: proc(
    box: Box,
    cursor: Cursor = {},
    type: Block_Type = .Flow,
    direction: Block_Direction = .Horizontal,
    align_content_x: Block_Align = .Start,
    align_content_y: Block_Align = .Start,
    align_items_x: Block_Align = .Start,
    align_items_y: Block_Align = .Start,
    item_gap: [2]f32 = {},
    is_wrap: bool = false,
    identifier: string = "",
) -> Block {
    return {
        box = box,
        cursor = cursor,
        type = type,
        direction = direction,
        align_content_x = align_content_x,
        align_content_y = align_content_y,
        align_items_x = align_items_x,
        align_items_y = align_items_y,
        item_gap = item_gap,
        is_wrap = is_wrap,
        identifier = identifier,
    }
}

advance_block_cursor :: proc(block: ^Block, item_size: [2]f32) {
    advance_cursor(&block.cursor, item_size, block.cursor.direction == .Horizontal ? block.item_gap.x : block.item_gap.y)
}

wrap_block_cursor :: proc(block: ^Block) -> [2]f32 {
    return wrap_cursor(&block.cursor, block.cursor.direction == .Horizontal ? block.item_gap.y : block.item_gap.x)
}
