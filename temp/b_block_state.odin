package temp

Block_Stride :: struct {
    size: [2]f32,
    next_size: [2]f32,
    item_count: i32,
    next_item_count: i32,
    space: [2]f32,
    next_space: [2]f32,
    space_count: i32,
    next_space_count: i32,
}

Block_State :: struct {
    content_size: [2]f32,
    content_grid: [2]i32,
    item_count: i32,
    strides: [dynamic]Block_Stride,
}

get_block_stride :: proc(block_state: ^Block_State, index: i32) -> Block_Stride {
    if index < 0 || int(index) >= len(block_state.strides) {
        resize(&block_state.strides, index + 1)
    }

    return block_state.strides[index]
}

get_block_stride_pointer :: proc(block_state: ^Block_State, index: i32) -> ^Block_Stride {
    if index < 0 || int(index) >= len(block_state.strides) {
        resize(&block_state.strides, index + 1)
    }

    return &block_state.strides[index]
}

get_block_flow_available_size :: proc(block: ^Block) -> [2]f32 {
    return block.size
}

get_block_flex_available_size :: proc(block: ^Block, block_state: ^Block_State, block_state_ok: bool) -> (size: [2]f32) {
    size = block.size

    if block_state_ok {
        row := get_block_stride(block_state, block.grid_index.y + block.column_count)

        switch block.cursor.direction {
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

        switch block.cursor.direction {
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

update_block_state :: proc(block_state: ^Block_State, content_size: [2]f32, content_grid: [2]i32, item_count: i32) {
    block_state.content_size = content_size
    block_state.content_grid = content_grid
    block_state.item_count = item_count

    for &stride in block_state.strides {
        stride.size = stride.next_size
        stride.next_size = {}

        stride.item_count = stride.next_item_count
        stride.next_item_count = 0

        stride.space = stride.next_space
        stride.next_space = {}

        stride.space_count = stride.next_space_count
        stride.next_space_count = 0
    }
}
