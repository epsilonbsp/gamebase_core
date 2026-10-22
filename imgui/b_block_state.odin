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
    scroll_offset: [2]f32,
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
