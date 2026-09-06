package temp

Block_Stride :: struct {
    size: [2]f32,
    next_size: [2]f32,
    item_count: i32,
    next_item_count: i32,
}

Block_State :: struct {
    content_size: [2]f32,
    content_grid: [2]i32,
    item_count: i32,
    next_item_count: i32,
    strides: [dynamic]Block_Stride,
}

get_block_item_count :: proc(block_state: ^Block_State) -> i32 {
    return block_state.item_count
}

update_block_item_count :: proc(block_state: ^Block_State) {
    block_state.next_item_count += 1
}

get_block_stride_size :: proc(block_state: ^Block_State, index: i32) -> [2]f32 {
    if index < 0 || int(index) >= len(block_state.strides) {
        return {}
    }

    return block_state.strides[index].size
}

update_block_stride_size :: proc(block_state: ^Block_State, index: i32, stride_size: [2]f32) {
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

update_block_stride_item_count :: proc(block_state: ^Block_State, index: i32) {
    if int(index) >= len(block_state.strides) {
        resize(&block_state.strides, index + 1)
    }

    block_state.strides[index].next_item_count += 1
}

commit_block :: proc(block_state: ^Block_State, content_size: [2]f32, content_grid: [2]i32) {
    block_state.content_size = content_size
    block_state.content_grid = content_grid

    block_state.item_count = block_state.next_item_count
    block_state.next_item_count = 0

    for &stride in block_state.strides {
        stride.size = stride.next_size
        stride.next_size = {}

        stride.item_count = stride.next_item_count
        stride.next_item_count = 0
    }
}
