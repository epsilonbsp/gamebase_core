package temp

layout: struct {
    root_block: Block,
    block_stack: [dynamic]Block,
    block_states: map[string]Block_State,
    last_cell_size: [2]f32,
    is_next_stride: bool,
    is_same_stride: bool,
    is_next_item_position: bool,
    next_item_position: [2]f32,
    is_next_item_size: bool,
    next_item_size: [2]Unit,
    next_item_margin: Inset,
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

destroy_layout :: proc() {
    delete(layout.block_stack)
    delete(layout.block_states)
}

clear_layout :: proc() {
    clear_blocks()
    layout.last_cell_size = {}
    layout.is_next_stride = false
    layout.is_same_stride = false
    layout.is_next_item_position = false
    layout.next_item_position = {}
    layout.is_next_item_size = false
    layout.next_item_size = {}
    layout.next_item_margin = {}
}

wrap_layout :: proc() {
    block := get_block_pointer()

    switch block.type {
    case .Flow, .Grid:
        wrap_block_cursor(block)
    case .Flex:
        stride_size := wrap_block_cursor(block)

        if (
            (block.cursor.direction == .Horizontal && stride_size.y == 0) ||
            (block.cursor.direction == .Vertical && stride_size.x == 0)
        ) {
            return
        }

        if block_state, block_state_ok := get_block_state_pointer(block.identifier); block_state_ok {
            update_block_stride_size(block_state, block.stride_length + block.grid.y, stride_size)
        }
    }

    block.grid.x = 0
    block.grid.y += 1
}

advance_layout :: proc() {
    if layout.last_cell_size == {} {
        return
    }

    block := get_block_pointer()

    switch block.direction {
    case .Horizontal:
        advance_block_cursor(block, layout.last_cell_size)

        if layout.is_next_stride {
            layout.is_next_stride = false

            wrap_layout()
        }
    case .Vertical:
        advance_block_cursor(block, layout.last_cell_size)

        if !layout.is_same_stride {
            wrap_layout()
        } else {
            layout.is_same_stride = false
        }
    }

    layout.last_cell_size = {}
}

size_layout :: proc(size: [2]f32) -> [2]f32 {
    if layout.is_next_item_size {
        layout.is_next_item_size = false

        return {layout.next_item_size.x.value, layout.next_item_size.y.value}
    }

    return size
}

position_layout :: proc(item_size: [2]f32) -> [2]f32 {
    if layout.is_next_item_position {
        layout.is_next_item_position = false

        return layout.next_item_position
    }

    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    inner_size := get_block_inner_size(block)

    switch block.type {
    case .Flow, .Flex:
        if block.is_auto_wrap {
            switch block.cursor.direction {
            case .Horizontal:
                if block.cursor.position.x + item_size.x > inner_size.x {
                    wrap_layout()
                }
            case .Vertical:
                if -block.cursor.position.y + item_size.y > inner_size.y {
                    wrap_layout()
                }
            }
        }
    case .Grid:
        if block.grid.x >= block.stride_length {
            wrap_layout()
        }
    }

    position := block.position + {block.inset.left, -block.inset.top} + block.cursor.position + {layout.next_item_margin.left, -layout.next_item_margin.top}
    item_size := item_size + get_inset_size(layout.next_item_margin)
    cell_size := item_size

    content_size: [2]f32
    content_grid: [2]i32
    row_size: [2]f32
    row_item_count: i32

    if block_state_ok {
        if block.type == .Grid {
            switch block.cursor.direction {
            case .Horizontal:
                cell_size.x = max(cell_size.x, get_block_stride_size(block_state, block.grid.x).x)
                cell_size.y = max(cell_size.y, get_block_stride_size(block_state, block.stride_length + block.grid.y).y)

                update_block_stride_size(block_state, block.grid.x, {item_size.x, 0})
                update_block_stride_size(block_state, block.stride_length + block.grid.y, {0, item_size.y})
            case .Vertical:
                cell_size.x = max(cell_size.x, get_block_stride_size(block_state, block.stride_length + block.grid.y).x)
                cell_size.y = max(cell_size.y, get_block_stride_size(block_state, block.grid.x).x)

                update_block_stride_size(block_state, block.grid.x, {item_size.y, 0})
                update_block_stride_size(block_state, block.stride_length + block.grid.y, {item_size.x, 0})
            }
        }

        update_block_item_count(block_state)

        if block.type != .Flow {
            update_block_stride_item_count(block_state, block.stride_length + block.grid.y)
        }

        content_size = block_state.content_size
        content_grid = block_state.content_grid
        row_size = get_block_stride_size(block_state, block.stride_length + block.grid.y)
        row_item_count = get_block_stride_item_count(block_state, block.stride_length + block.grid.y)
    }

    align_x(&position, block.align_content_x, inner_size.x, content_size.x)
    align_y(&position, block.align_content_y, inner_size.y, content_size.y)

    #partial switch block.type {
    case .Flex:
        switch block.cursor.direction {
        case .Horizontal:
            justify_x(&position, block.align_content_x, inner_size.x, row_size.x, row_item_count, block.grid.x)
            justify_y(&position, block.align_content_y, inner_size.y, content_size.y, content_grid.y, block.grid.y)
            align_y(&position, block.align_items_y, row_size.y, item_size.y)
        case .Vertical:
            justify_x(&position, block.align_content_x, inner_size.x, content_size.x, content_grid.y, block.grid.y)
            justify_y(&position, block.align_content_y, inner_size.y, row_size.y, row_item_count, block.grid.x)
            align_x(&position, block.align_items_x, row_size.x, item_size.x)
        }
    case .Grid:
        align_x(&position, block.align_items_x, cell_size.x, item_size.x)
        align_y(&position, block.align_items_y, cell_size.y, item_size.y)
    }

    block.grid.x += 1

    layout.last_cell_size = cell_size
    layout.is_next_item_size = false
    layout.next_item_margin = {}

    return position
}

begin_block :: proc(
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
) {
    block := make_block(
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
    )
    block_state := get_or_add_block_state(block.identifier)

    resize_block(&block, block_state.content_size)

    advance_layout()
    block.position = position_layout(block.size)

    layout.last_cell_size = {}

    push_block(block)
}

end_block :: proc() {
    advance_layout()
    wrap_layout()

    block := get_block_pointer()

    if block_state, block_state_ok := get_block_state_pointer(block.identifier); block_state_ok {
        commit_block(block_state, block.cursor.total_size, block.grid)
    }

    layout.last_cell_size = pop_block().size
    advance_layout()
}

next_stride :: proc() {
    layout.is_next_stride = true
}

same_stride :: proc() {
    layout.is_same_stride = true
}

item_position :: proc(position: [2]f32) {
    layout.is_next_item_position = true
    layout.next_item_position = position
}

item_size :: proc(size: [2]Unit) {
    layout.is_next_item_size = true
    layout.next_item_size = size
}

item_margin :: proc(margin: Inset) {
    layout.next_item_margin = margin
}
