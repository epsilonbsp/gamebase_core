package temp

Position_Type :: enum {
    Layout,
    Absolute,
    Relative,
}

layout: struct {
    root_block: Block,
    block_stack: [dynamic]Block,
    block_states: map[string]Block_State,
    last_item_size: [2]f32,
    last_cell_size: [2]f32,
    is_next_stride: bool,
    is_same_stride: bool,

    next_item_position_type: Position_Type,
    next_item_position: [2]f32,
    next_item_size: [2]f32,
}

get_block :: proc() -> Block {
    if len(layout.block_stack) == 0 {
        return layout.root_block
    }

    return layout.block_stack[len(layout.block_stack) - 1]
}

get_block_pointer :: proc() -> ^Block {
    if len(layout.block_stack) == 0 {
        return &layout.root_block
    }

    return &layout.block_stack[len(layout.block_stack) - 1]
}

push_block :: proc(block: Block) {
    append(&layout.block_stack, block)
}

pop_block :: proc() -> Block {
    if len(layout.block_stack) == 0 {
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

set_last_item_size :: proc(item_size: [2]f32) {
    layout.last_item_size = item_size
    layout.last_cell_size = item_size
}

set_last_cell_size :: proc(item_size: [2]f32, cell_size: [2]f32) {
    layout.last_item_size = item_size
    layout.last_cell_size = cell_size
}

set_last_item :: proc {
    set_last_item_size,
    set_last_cell_size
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
        is_skip := block.cursor.direction == .Horizontal && stride_size.y == 0
        is_skip ||= block.cursor.direction == .Vertical && stride_size.x == 0

        if is_skip {
            return
        }

        block_state, ok := get_block_state_pointer(block.identifier)

        if ok {
            set_block_stride_size(block_state, block.stride_length + block.grid.y, block.cursor.direction == .Horizontal ? stride_size.y : stride_size.x)
        }

        block.grid.x = 0
        block.grid.y += 1
    }
}

advance_layout :: proc() {
    if layout.last_item_size == {} || layout.last_cell_size == {} {
        return
    }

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

    set_last_item({})
}

position_layout :: proc(item_size: [2]f32) -> [2]f32 {
    align_content_x :: proc(position: ^[2]f32, content_width: f32, width: f32, align: Block_Align) {
        if content_width == 0 {
            return
        }

        #partial switch align {
        case .Center:
            position.x += (width - content_width) / 2
        case .End:
            position.x += width - content_width
        }
    }

    align_content_y :: proc(position: ^[2]f32, content_height, height: f32, align: Block_Align, item_count: i32 = 0, item_index: i32 = 0) {
        if content_height == 0 {
            return
        }

        #partial switch align {
        case .Center:
            position.y -= (height - content_height) / 2
        case .End:
            position.y -= height - content_height
        }
    }

    justify_content_x :: proc(position: ^[2]f32, content_width: f32, width: f32, align: Block_Align, item_count: i32 = 0, item_index: i32 = 0) {
        if content_width == 0 {
            return
        }

        #partial switch align {
        case .Space_Between:
            if item_count > 1 {
                position.x += (width - content_width) / (f32(item_count) - 1) * f32(item_index)
            }
        case .Space_Around:
            if item_count > 0 {
                position.x += (width - content_width) / f32(item_count) * (f32(item_index) + 0.5)
            }
        case .Space_Evenly:
            position.x += (width - content_width) / (f32(item_count) + 1) * (f32(item_index) + 1)
        }
    }

    justify_content_y :: proc(position: ^[2]f32, content_height: f32, height: f32, align: Block_Align, item_count: i32 = 0, item_index: i32 = 0) {
        if content_height == 0 {
            return
        }

        #partial switch align {
        case .Space_Between:
            if item_count > 1 {
                position.y -= (height - content_height) / (f32(item_count) - 1) * f32(item_index)
            }
        case .Space_Around:
            if item_count > 0 {
                position.y -= (height - content_height) / f32(item_count) * (f32(item_index) + 0.5)
            }
        case .Space_Evenly:
            position.y -= (height - content_height) / (f32(item_count) + 1) * (f32(item_index) + 1)
        }
    }

    align_items_x :: proc(position: ^[2]f32, item_width: f32, width: f32, align: Block_Align) {
        if item_width == 0 {
            return
        }

        #partial switch align {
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

        #partial switch align {
        case .Center:
            position.y -= height / 2 - item_height / 2
        case .End:
            position.y -= height - item_height
        }
    }

    block := get_block_pointer()

    block_state, block_state_ok := get_block_state_pointer(block.identifier)
    cell_size := item_size

    if block_state_ok {
        increase_block_item_count(block_state)

        if block.type != .Flow {
            increase_block_stride_item_count(block_state, block.stride_length + block.grid.y)
        }
    }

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

        block.grid.x += 1
    case .Grid:
        if block.grid.x >= block.stride_length {
            wrap_layout()
        }

        if block_state_ok {
            switch block.cursor.direction {
            case .Horizontal:
                cell_size.x = max(item_size.x, get_block_stride_size(block_state, block.grid.x))
                cell_size.y = max(item_size.y, get_block_stride_size(block_state, block.stride_length + block.grid.y))

                set_block_stride_size(block_state, block.grid.x, item_size.x)
            case .Vertical:
                cell_size.x = max(item_size.x, get_block_stride_size(block_state, block.stride_length + block.grid.y))
                cell_size.y = max(item_size.y, get_block_stride_size(block_state, block.grid.x))

                set_block_stride_size(block_state, block.grid.x, item_size.y)
            }
        }

        block.grid.x += 1
    }

    position := block.box.position + block.cursor.position
    content_size := block_state_ok ? block_state.content_size : {}
    item_count := block_state_ok ? get_block_stride_item_count(block_state, block.stride_length + block.grid.y) : 0

    align_content_x(&position, content_size.x, block.box.size.x, block.align_content_x)
    align_content_y(&position, content_size.y, block.box.size.y, block.align_content_y)

    #partial switch block.type {
    case .Flex:
        stride_size := block_state_ok ? get_block_stride_size(block_state, block.stride_length + block.grid.y) : 0

        switch block.cursor.direction {
        case .Horizontal:
            justify_content_x(&position, content_size.x, block.box.size.x, block.align_content_x, item_count, block.grid.x - 1)
            align_items_y(&position, item_size.y, stride_size, block.align_items_y)
        case .Vertical:
            justify_content_y(&position, content_size.y, block.box.size.y, block.align_content_y, item_count, block.grid.x - 1)
            align_items_x(&position, item_size.x, stride_size, block.align_items_x)
        }
    case .Grid:
        align_items_x(&position, item_size.x, cell_size.x, block.align_items_x)
        align_items_y(&position, item_size.y, cell_size.y, block.align_items_y)
    }

    set_last_item(item_size, cell_size)

    return position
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

    advance_layout()
    box.position = position_layout(box.size)

    set_last_item({})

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
    advance_layout()
    wrap_layout()

    block := get_block_pointer()

    if block_state, block_state_ok := get_block_state_pointer(block.identifier); block_state_ok {
        commit_block(block_state, block.cursor.total_size)
    }

    set_last_item(pop_block().box.size)
    advance_layout()
}

next_stride :: proc() {
    layout.is_next_stride = true
}

same_stride :: proc() {
    layout.is_same_stride = true
}
