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
    Space_Between,
    Space_Around,
    Space_Evenly,
}

Block :: struct {
    box: Box,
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

Block_Stride :: struct {
    size: [2]f32,
    next_size: [2]f32,
    item_count: i32,
    next_item_count: i32,
}

Block_State :: struct {
    content_size: [2]f32,
    item_count: i32,
    next_item_count: i32,
    strides: [dynamic]Block_Stride,
}

make_block :: proc(
    box: Box,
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
        box = box,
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

advance_block_cursor :: proc(block: ^Block, item_size: [2]f32, cell_size: [2]f32) {
    advance_cursor(&block.cursor, item_size, cell_size, block.cursor.direction == .Horizontal ? block.cell_gap.x : block.cell_gap.y)
}

wrap_block_cursor :: proc(block: ^Block) -> [2]f32 {
    return wrap_cursor(&block.cursor, block.cursor.direction == .Horizontal ? block.cell_gap.y : block.cell_gap.x)
}

increase_block_item_count :: proc(block_state: ^Block_State) {
    block_state.next_item_count += 1
}

get_block_stride_size :: proc(block_state: ^Block_State, index: i32) -> [2]f32 {
    if index < 0 || int(index) >= len(block_state.strides) {
        return {}
    }

    return block_state.strides[index].size
}

set_block_stride_size :: proc(block_state: ^Block_State, index: i32, stride_size: [2]f32) {
    if int(index) >= len(block_state.strides) {
        resize(&block_state.strides, index + 1)
    }

    block_state.strides[index].next_size.x = max(block_state.strides[index].next_size.x, stride_size.x)
    block_state.strides[index].next_size.y = max(block_state.strides[index].next_size.y, stride_size.y)
}

get_block_stride_item_count :: proc(block_state: ^Block_State, index: i32) -> i32 {
    if index < 0 || int(index) >= len(block_state.strides) {
        return 0
    }

    return block_state.strides[index].item_count
}

increase_block_stride_item_count :: proc(block_state: ^Block_State, index: i32) {
    if int(index) >= len(block_state.strides) {
        resize(&block_state.strides, index + 1)
    }

    block_state.strides[index].next_item_count += 1
}

commit_block :: proc(block_state: ^Block_State, content_size: [2]f32) {
    block_state.content_size = content_size

    block_state.item_count = block_state.next_item_count
    block_state.next_item_count = 0

    for &stride in block_state.strides {
        stride.size = stride.next_size
        stride.next_size = {}

        stride.item_count = stride.next_item_count
        stride.next_item_count = 0
    }
}
