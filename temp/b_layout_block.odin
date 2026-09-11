package temp

import imd "../imd"
import platform "../platform"

get_root_block :: proc() -> Block {
    return layout.root_block
}

get_root_block_pointer :: proc() -> ^Block {
    return &layout.root_block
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

set_block_state :: proc(identifier: string, block_state: Block_State) {
    layout.block_states[identifier] = block_state
}

get_or_set_block_state :: proc(identifier: string, block_state: Block_State = {}) -> Block_State {
    _, ok := get_block_state(identifier)

    if !ok {
        set_block_state(identifier, block_state)
    }

    block_state, _ := get_block_state(identifier)

    return block_state
}

get_or_set_block_state_pointer :: proc(identifier: string, block_state: Block_State = {}) -> ^Block_State {
    _, ok := get_block_state_pointer(identifier)

    if !ok {
        set_block_state(identifier, block_state)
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

begin_root_block :: proc(size: [2]f32) {
    layout.root_block = make_block(
        position = {},
        size = size,
        type = .Flow,
        mode = .Next_Stride,
        identifier = "Root",
    )

    get_or_set_block_state(layout.root_block.identifier)
}

end_root_block :: proc() {
    advance_layout(true)

    block := get_block_pointer()
    block_state, _ := get_block_state_pointer(block.identifier)

    update_block_state(block_state, block.cursor.total_size, block.grid_index, block.item_count)
}

begin_block :: proc(
    padding: Inset = {},
    border: Inset = {},
    cell_gap: [2]f32 = {},
    type: Block_Type = .Flow,
    mode: Block_Mode = .Same_Stride,
    direction: Block_Direction = .Horizontal,
    align_content_x: Block_Align = .Start,
    align_content_y: Block_Align = .Start,
    align_items_x: Block_Align = .Start,
    align_items_y: Block_Align = .Start,
    overflow_x: Block_Overflow = .Visible,
    overflow_y: Block_Overflow = .Visible,
    is_auto_wrap: bool = false,
    column_count: i32 = 1,
    identifier: string = "",
) {
    block := make_block(
        padding = padding,
        border = border,
        cell_gap = cell_gap,
        type = type,
        mode = mode,
        direction = direction,
        align_content_x = align_content_x,
        align_content_y = align_content_y,
        align_items_x = align_items_x,
        align_items_y = align_items_y,
        overflow_x = overflow_x,
        overflow_y = overflow_y,
        is_auto_wrap = is_auto_wrap,
        column_count = column_count,
        identifier = identifier,
    )
    block_state := get_or_set_block_state(block.identifier)

    advance_layout()
    block.position, block.size = position_layout({})

    outer_size := get_box_outer_size(block_state.content_size, get_block_inset(&block))

    block.size.x = block.size.x != 0 ? block.size.x : outer_size.x
    block.size.y = block.size.y != 0 ? block.size.y : outer_size.y

    layout.last_cell_size = {}

    push_block(block)
}

begin_block_content :: proc() {
    scrollbar(6)

    block := get_block_pointer()

    overflow_x := block.overflow_x == .Hidden || block.overflow_x == .Scroll
    overflow_y := block.overflow_y == .Hidden || block.overflow_y == .Scroll

    if overflow_x || overflow_y {
        size := get_block_inner_size(block)
        window_size := platform.get_window_size_f32()

        if !overflow_x {
            size.x += window_size.x - size.x
        }

        if !overflow_y {
            size.y += window_size.y - size.y
        }

        imd.set_clip_rect(get_block_inner_position(block), size)
    }
}

end_block :: proc() {
    advance_layout(true)

    block := get_block_pointer()

    if block_state, block_state_ok := get_block_state_pointer(block.identifier); block_state_ok {
        update_block_state(block_state, block.cursor.total_size, block.grid_index, block.item_count)
    }

    layout.last_cell_size = block.size

    imd.set_clip_rect({})

    pop_block()
}
