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
    cell_count: i32,
    identifier: string,
    grid: [2]i32,
}

Block_State :: struct {
    content_size: [2]f32,
    stride_sizes: [dynamic]f32,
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
    cell_count: i32 = 1,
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
        cell_count = cell_count,
        identifier = identifier,
    }
}

advance_block_cursor :: proc(block: ^Block, item_size: [2]f32) {
    advance_cursor(&block.cursor, item_size, block.cursor.direction == .Horizontal ? block.item_gap.x : block.item_gap.y)
}

wrap_block_cursor :: proc(block: ^Block) -> [2]f32 {
    return wrap_cursor(&block.cursor, block.cursor.direction == .Horizontal ? block.item_gap.y : block.item_gap.x)
}

get_block_state_stride_size :: proc(block_state: ^Block_State, index: i32) -> f32 {
    if index < 0 || int(index) >= len(block_state.stride_sizes) {
        return 0
    }

    return block_state.stride_sizes[index]
}

set_block_state_stride_size :: proc(block_state: ^Block_State, index: i32, stride_size: f32) {
    if int(index) >= len(block_state.stride_sizes) {
        resize(&block_state.stride_sizes, index + 1)
    }

    block_state.stride_sizes[index] = stride_size
}

