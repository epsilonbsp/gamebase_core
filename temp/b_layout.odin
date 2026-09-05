package temp

Position_Type :: enum {
    Layout,
    Absolute,
    Relative,
}

layout: struct {
    block_stack: [dynamic]Block,
    block_states: map[string]Block_State,
    last_item_size: [2]f32,
    last_cell_size: [2]f32,
    is_next_stride: bool,
    is_same_stride: bool,
}

get_block :: proc() -> Block {
    return layout.block_stack[len(layout.block_stack) - 1]
}

get_block_pointer :: proc() -> ^Block {
    return &layout.block_stack[len(layout.block_stack) - 1]
}

push_block :: proc(block: Block) {
    append(&layout.block_stack, block)
}

pop_block :: proc() -> Block {
    if len(layout.block_stack) <= 1 {
        return {}
    }

    return pop(&layout.block_stack)
}

clear_blocks :: proc() {
    clear(&layout.block_stack)
}

get_block_state :: proc(identifier: string) -> (Block_State, bool) {
    return layout.block_states[identifier]
}

get_block_state_pointer :: proc(identifier: string) -> (^Block_State, bool) {
    return &layout.block_states[identifier]
}

add_block_state :: proc(identifier: string, block_state: Block_State) {
    layout.block_states[identifier] = block_state
}

get_or_add_block_state :: proc(identifier: string, block_state: Block_State = {}) -> Block_State {
    _, ok := get_block_state(identifier)

    if !ok {
        add_block_state(identifier, block_state)
    }

    block_state, _ := get_block_state(identifier)

    return block_state
}

get_or_add_block_state_pointer :: proc(identifier: string, block_state: Block_State = {}) -> ^Block_State {
    _, ok := get_block_state_pointer(identifier)

    if !ok {
        add_block_state(identifier, block_state)
    }

    block_state, _ := get_block_state_pointer(identifier)

    return block_state
}

remove_block_state :: proc(identifier: string) {
    delete_key(&layout.block_states, identifier)
}

clear_block_states :: proc() {
    clear(&layout.block_states)
}

clear_layout :: proc() {
    clear_blocks()
    layout.last_item_size = {}
    layout.last_cell_size = {}
    layout.is_next_stride = false
    layout.is_same_stride = false
}

wrap_layout :: proc() {
    block := get_block_pointer()

    switch block.type {
    case .Flow:
        wrap_block_cursor(block)
    case .Flex, .Grid:
        stride_size := wrap_block_cursor(block)

        if stride_size != {} {
            block_state, ok := get_block_state_pointer(block.identifier)

            if ok {
                set_block_state_stride_size(block_state, block.stride_length + block.grid.y, block.cursor.direction == .Horizontal ? stride_size.y : stride_size.x)
            }

            block.grid.x = 0
            block.grid.y += 1
        }
    }
}

advance_layout :: proc() {
    block := get_block_pointer()

    switch block.direction {
    case .Horizontal:
        advance_block_cursor(block, layout.last_item_size, layout.last_cell_size)

        if layout.is_next_stride {
            layout.is_next_stride = false

            wrap_layout()
        }
    case .Vertical:
        advance_block_cursor(block, layout.last_item_size, layout.last_cell_size)

        if !layout.is_same_stride {
            wrap_layout()
        } else {
            layout.is_same_stride = false
        }
    }

    layout.last_item_size = {}
    layout.last_cell_size = {}
}

position_layout :: proc(item_size: [2]f32) -> [2]f32 {
    align_content_x :: proc(position: ^[2]f32, content_width: f32, width: f32, align: Block_Align) {
        if content_width == 0 {
            return
        }

        switch align {
        case .Start:
        case .Center:
            position.x += (width - content_width) / 2
        case .End:
            position.x += width - content_width
        }
    }

    align_content_y :: proc(position: ^[2]f32, content_height, height: f32, align: Block_Align) {
        if content_height == 0 {
            return
        }

        switch align {
        case .Start:
        case .Center:
            position.y -= (height - content_height) / 2
        case .End:
            position.y -= height - content_height
        }
    }

    align_items_x :: proc(position: ^[2]f32, item_width: f32, width: f32, align: Block_Align) {
        if item_width == 0 {
            return
        }

        switch align{
        case .Start:
        case .Center:
            position.x += width / 2 - item_width / 2
        case .End:
            position.x += width - item_width
        }
    }

    align_items_y :: proc(position: ^[2]f32, item_height: f32, height: f32, align: Block_Align) {
        if item_height == 0 {
            return
        }

        switch align {
        case .Start:
        case .Center:
            position.y -= height / 2 - item_height / 2
        case .End:
            position.y -= height - item_height
        }
    }

    block := get_block_pointer()
    block_state, ok := get_block_state_pointer(block.identifier)
    cell_size := item_size

    switch block.type {
    case .Flow, .Flex:
        if block.is_auto_wrap {
            switch block.cursor.direction {
            case .Horizontal:
                if block.cursor.position.x + item_size.x > block.box.size.x {
                    wrap_layout()
                }
            case .Vertical:
                if -block.cursor.position.y + item_size.y > block.box.size.y {
                    wrap_layout()
                }
            }
        }
    case .Grid:
        if block.grid.x >= block.stride_length {
            wrap_layout()
        }

        if ok {
            switch block.cursor.direction {
            case .Horizontal:
                cell_size.x = max(item_size.x, get_block_state_stride_size(block_state, block.grid.x))
                cell_size.y = max(item_size.y, get_block_state_stride_size(block_state, block.stride_length + block.grid.y))

                set_block_state_stride_size(block_state, block.grid.x, item_size.x)
            case .Vertical:
                cell_size.x = max(item_size.x, get_block_state_stride_size(block_state, block.stride_length + block.grid.y))
                cell_size.y = max(item_size.y, get_block_state_stride_size(block_state, block.grid.x))

                set_block_state_stride_size(block_state, block.grid.x, item_size.y)
            }
        }

        block.grid.x += 1
    }

    position := block.box.position + block.cursor.position

    align_content_x(&position, block_state.content_size.x, block.box.size.x, block.align_content_x)
    align_content_y(&position, block_state.content_size.y, block.box.size.y, block.align_content_y)

    switch block.type {
    case .Flow:
    case .Flex:
        stride_size := ok ? get_block_state_stride_size(block_state, block.stride_length + block.grid.y) : 0

        switch block.cursor.direction {
        case .Horizontal:
            align_items_y(&position, item_size.y, stride_size, block.align_items_y)
        case .Vertical:
            align_items_x(&position, item_size.x, stride_size, block.align_items_x)
        }
    case .Grid:
        align_items_x(&position, item_size.x, cell_size.x, block.align_items_x)
        align_items_y(&position, item_size.y, cell_size.y, block.align_items_y)
    }

    layout.last_item_size = item_size
    layout.last_cell_size = cell_size

    return position
}

next_stride :: proc() {
    layout.is_next_stride = true
}

same_stride :: proc() {
    layout.is_same_stride = true
}

begin_block :: proc(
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
) {
    box := box

    block_state := get_or_add_block_state(identifier)

    resize_box(&box, block_state.content_size)

    push_block(make_block(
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
    ))
}

end_block :: proc() {
    block := get_block_pointer()

    advance_layout()
    wrap_layout()

    block_state, ok := get_block_state_pointer(block.identifier)

    if ok {
        block_state.content_size = block.cursor.total_size
        commit_block_state_stride_sizes(block_state)
    }

    pop_block()
}
