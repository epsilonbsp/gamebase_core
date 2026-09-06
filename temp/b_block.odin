package temp

Block_Type :: enum u8 {
    Flow,
    Flex,
    Grid,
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

Block :: struct {
    position: [2]f32,
    size: [2]f32,
    inset: Inset,
    cursor: Cursor,
    type: Block_Type,
    direction: Block_Direction,
    cell_gap: [2]f32,
    align_content_x: Block_Align,
    align_content_y: Block_Align,
    align_items_x: Block_Align,
    align_items_y: Block_Align,
    is_auto_wrap: bool,
    stride_length: i32,
    identifier: string,
    grid: [2]i32,
}

make_block :: proc(
    position: [2]f32 = {},
    size: [2]f32 = {},
    inset: Inset = {},
    cursor: Cursor = {},
    type: Block_Type = .Flow,
    direction: Block_Direction = .Horizontal,
    cell_gap: [2]f32 = {},
    align_content_x: Block_Align = .Start,
    align_content_y: Block_Align = .Start,
    align_items_x: Block_Align = .Start,
    align_items_y: Block_Align = .Start,
    is_auto_wrap: bool = false,
    stride_length: i32 = 1,
    identifier: string = "",
) -> Block {
    return {
        position = position,
        size = size,
        inset = inset,
        cursor = cursor,
        type = type,
        direction = direction,
        cell_gap = cell_gap,
        align_content_x = align_content_x,
        align_content_y = align_content_y,
        align_items_x = align_items_x,
        align_items_y = align_items_y,
        is_auto_wrap = is_auto_wrap,
        stride_length = stride_length,
        identifier = identifier,
    }
}

get_block_inner_size :: proc(block: ^Block) -> [2]f32 {
    return block.size - get_inset_size(block.inset)
}

resize_block :: proc(block: ^Block, inner_size: [2]f32) {
    inset_size := get_inset_size(block.inset)

    if block.size.x == 0 && inner_size.x != 0 {
        block.size.x = inner_size.x + inset_size.x
    }

    if block.size.y == 0 && inner_size.y != 0 {
        block.size.y = inner_size.y + inset_size.y
    }
}

advance_block_cursor :: proc(block: ^Block, item_size: [2]f32, cell_size: [2]f32) {
    advance_cursor(&block.cursor, item_size, cell_size, block.cursor.direction == .Horizontal ? block.cell_gap.x : block.cell_gap.y)
}

wrap_block_cursor :: proc(block: ^Block) -> [2]f32 {
    return wrap_cursor(&block.cursor, block.cursor.direction == .Horizontal ? block.cell_gap.y : block.cell_gap.x)
}
