package temp

import glm "core:math/linalg/glsl"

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
    type: Block_Type,
    direction: Block_Direction,
    align_content_x: Block_Align,
    align_content_y: Block_Align,
    align_items_x: Block_Align,
    align_items_y: Block_Align,
    cell_gap: [2]f32,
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
    inset: Inset = {},
    type: Block_Type = .Flow,
    direction: Block_Direction = .Horizontal,
    align_content_x: Block_Align = .Start,
    align_content_y: Block_Align = .Start,
    align_items_x: Block_Align = .Start,
    align_items_y: Block_Align = .Start,
    cell_gap: [2]f32 = {},
    is_auto_wrap: bool = false,
    column_count: i32 = 1,
    identifier: string = "",
    cursor_direction: Cursor_Direction = .Horizontal,
) -> Block {
    return {
        position = position,
        size = size,
        inset = inset,
        type = type,
        direction = direction,
        align_content_x = align_content_x,
        align_content_y = align_content_y,
        align_items_x = align_items_x,
        align_items_y = align_items_y,
        cell_gap = cell_gap,
        is_auto_wrap = is_auto_wrap,
        column_count = column_count,
        identifier = identifier,
        cursor = make_cursor(cursor_direction)
    }
}

get_block_outer_size :: proc(block: ^Block) -> [2]f32 {
    return block.size + get_inset_size(block.inset)
}

set_block_outer_size :: proc(block: ^Block, outer_size: [2]f32) {
    block.size = glm.max(0, outer_size - get_inset_size(block.inset))
}

advance_block_cursor :: proc(block: ^Block, cell_size: [2]f32) {
    advance_cursor(&block.cursor, cell_size, block.cursor.direction == .Horizontal ? block.cell_gap.x : block.cell_gap.y)
}

wrap_block_cursor :: proc(block: ^Block) -> [2]f32 {
    return wrap_cursor(&block.cursor, block.cursor.direction == .Horizontal ? block.cell_gap.y : block.cell_gap.x)
}
