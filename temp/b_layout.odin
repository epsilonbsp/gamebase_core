package temp

import "core:fmt"
layout: struct {
    root_block: Block,
    block_stack: [dynamic]Block,
    block_states: map[string]Block_State,
    last_cell_size: [2]f32,
    is_next_stride: bool,
    is_same_stride: bool,
    is_next_item_position: bool,
    next_item_position: [2]f32,
    is_next_item_width: bool,
    next_item_width: Unit,
    is_next_item_height: bool,
    next_item_height: Unit,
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
    layout.is_next_item_width = false
    layout.next_item_width = {}
    layout.is_next_item_height = false
    layout.next_item_height = {}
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
            row := get_block_stride_pointer(block_state, block.grid_index.y + block.column_count)

            row.next_size.x = max(row.next_size.x, stride_size.x)
            row.next_size.y = max(row.next_size.y, stride_size.y)
        }
    }

    block.grid_index.x = 0
    block.grid_index.y += 1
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

position_layout :: proc(item_size: [2]f32) -> (position: [2]f32, size: [2]f32) {
    handle_flow :: proc(item_size: [2]f32) -> ([2]f32, [2]f32) {
        block := get_block_pointer()
        block_state, block_state_ok := get_block_state_pointer(block.identifier)

        inner_size := block.size
        item_size := item_size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)

        // Size
        if layout.is_next_item_width {
            layout.is_next_item_width = false

            switch layout.next_item_width.type {
            case .Px:
                item_size.x = layout.next_item_width.value
            case .Pc:
                item_size.x = inner_size.x * layout.next_item_width.value / 100 - item_margin_size.x
            }
        }

        if layout.is_next_item_height {
            layout.is_next_item_height = false

            switch layout.next_item_height.type {
            case .Px:
                item_size.y = layout.next_item_height.value
            case .Pc:
                item_size.y = inner_size.y * layout.next_item_height.value / 100 - item_margin_size.y
            }
        }

        item_size += item_margin_size

        // Position
        item_position := block.cursor.position

        if block.is_auto_wrap {
            switch block.cursor.direction {
            case .Horizontal:
                if item_position.x + item_size.x > inner_size.x {
                    wrap_layout()
                }
            case .Vertical:
                if -item_position.y + item_size.y > inner_size.y {
                    wrap_layout()
                }
            }

            item_position = block.cursor.position
        }

        if block_state_ok {
            align_x(&item_position, block.align_content_x, inner_size.x, block_state.content_size.x)
            align_y(&item_position, block.align_content_y, inner_size.y, block_state.content_size.y)
        }

        layout.last_cell_size = item_size

        return item_position + item_margin_offset, item_size - item_margin_size
    }

    handle_flex :: proc(item_size: [2]f32) -> ([2]f32, [2]f32) {
        block := get_block_pointer()
        block_state, block_state_ok := get_block_state_pointer(block.identifier)

        inner_size := block.size
        item_size := item_size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)

        // Size
        if layout.is_next_item_width {
            layout.is_next_item_width = false

            switch layout.next_item_width.type {
            case .Px:
                item_size.x = layout.next_item_width.value
            case .Pc:
                row := get_block_stride(block_state, block.grid_index.y + block.column_count)
                parent_width := inner_size.x

                #partial switch block.cursor.direction {
                case .Horizontal:
                    if !block.is_auto_wrap {
                        parent_width -= row.space.x + block.cell_gap.x * (f32(row.item_count) - 1)
                        parent_width /= max(1, f32(row.space_count))
                    }
                case .Vertical:
                    parent_width = row.size.x
                }

                item_size.x = parent_width * layout.next_item_width.value / 100 - item_margin_size.x
            }
        }

        if layout.is_next_item_height {
            layout.is_next_item_height = false

            switch layout.next_item_height.type {
            case .Px:
                item_size.y = layout.next_item_height.value
            case .Pc:
                row := get_block_stride(block_state, block.grid_index.y + block.column_count)
                parent_height := inner_size.y

                #partial switch block.cursor.direction {
                case .Horizontal:
                    parent_height = row.size.y
                case .Vertical:
                    if !block.is_auto_wrap {
                        parent_height -= row.space.y + block.cell_gap.x * (f32(row.item_count) - 1)
                        parent_height /= max(1, f32(row.space_count))
                    }
                }

                item_size.y = parent_height * layout.next_item_height.value / 100 - item_margin_size.y
            }
        }

        item_size += item_margin_size

        // Position
        item_position := block.cursor.position

        if block.is_auto_wrap {
            switch block.cursor.direction {
            case .Horizontal:
                if item_position.x + item_size.x > inner_size.x {
                    wrap_layout()
                }
            case .Vertical:
                if -item_position.y + item_size.y > inner_size.y {
                    wrap_layout()
                }
            }

            item_position = block.cursor.position
        }

        if block_state_ok {
            row := get_block_stride_pointer(block_state, block.grid_index.y + block.column_count)

            content_size := block_state.content_size
            content_grid := block_state.content_grid
            row_size := row.size
            row_item_count := row.item_count

            row.next_item_count += 1

            switch layout.next_item_width.type {
            case .Px:
                switch block.cursor.direction {
                case .Horizontal:
                    row.next_space.x += item_size.x
                case .Vertical:
                    row.next_space.x = max(row.next_space.x, item_size.x)
                }
            case .Pc:
                if block.cursor.direction == .Horizontal {
                    row.next_space_count += 1
                }
            }

            switch layout.next_item_height.type {
            case .Px:
                switch block.cursor.direction {
                case .Horizontal:
                    row.next_space.y = max(row.next_space.y, item_size.y)
                case .Vertical:
                    row.next_space.y += item_size.y
                }
            case .Pc:
                if block.cursor.direction == .Vertical {
                    row.next_space_count += 1
                }
            }

            align_x(&item_position, block.align_content_x, inner_size.x, content_size.x)
            align_y(&item_position, block.align_content_y, inner_size.y, content_size.y)

            switch block.cursor.direction {
            case .Horizontal:
                justify_x(&item_position, block.align_content_x, inner_size.x, row_size.x, row_item_count, block.grid_index.x)
                justify_y(&item_position, block.align_content_y, inner_size.y, content_size.y, content_grid.y, block.grid_index.y)
                align_y(&item_position, block.align_items_y, row_size.y, item_size.y)
            case .Vertical:
                justify_x(&item_position, block.align_content_x, inner_size.x, content_size.x, content_grid.y, block.grid_index.y)
                justify_y(&item_position, block.align_content_y, inner_size.y, row_size.y, row_item_count, block.grid_index.x)
                align_x(&item_position, block.align_items_x, row_size.x, item_size.x)
            }
        }

        layout.last_cell_size = item_size

        return item_position + item_margin_offset, item_size - item_margin_size
    }

    handle_grid :: proc(item_size: [2]f32) -> ([2]f32, [2]f32) {
        block := get_block_pointer()
        block_state, block_state_ok := get_block_state_pointer(block.identifier)

        inner_size := block.size
        item_size := item_size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)

        if block.grid_index.x >= block.column_count {
            wrap_layout()
        }

        // Size
        if layout.is_next_item_width {
            layout.is_next_item_width = false

            switch layout.next_item_width.type {
            case .Px:
                item_size.x = layout.next_item_width.value
            case .Pc:
                column := get_block_stride(block_state, block.grid_index.x)
                row := get_block_stride(block_state, block.grid_index.y + block.column_count)

                switch block.cursor.direction {
                case .Horizontal:
                    item_size.x = column.size.x * layout.next_item_width.value / 100
                case .Vertical:
                    item_size.x = row.size.x * layout.next_item_width.value / 100
                }
            }
        }

        if layout.is_next_item_height {
            layout.is_next_item_height = false

            switch layout.next_item_height.type {
            case .Px:
                item_size.y = layout.next_item_height.value
            case .Pc:
                column := get_block_stride(block_state, block.grid_index.x)
                row := get_block_stride(block_state, block.grid_index.y + block.column_count)

                switch block.cursor.direction {
                case .Horizontal:
                    item_size.y = row.size.y * layout.next_item_height.value / 100
                case .Vertical:
                    item_size.y = column.size.y * layout.next_item_height.value / 100
                }
            }
        }

        // Position
        item_position := block.cursor.position
        cell_size: [2]f32

        if block_state_ok {
            column := get_block_stride_pointer(block_state, block.grid_index.x)
            row := get_block_stride_pointer(block_state, block.grid_index.y + block.column_count)

            content_size := block_state.content_size

            switch block.cursor.direction {
            case .Horizontal:
                cell_size.x = max(column.size.x, item_size.x)
                cell_size.y = max(row.size.y, item_size.y)

                column.next_size.x = max(column.next_size.x, item_size.x)
                row.next_size.y = max(row.next_size.y, item_size.y)
            case .Vertical:
                cell_size.x = max(row.size.x, item_size.x)
                cell_size.y = max(column.size.y, item_size.y)

                column.next_size.y = max(column.next_size.y, item_size.y)
                row.next_size.x = max(row.next_size.x, item_size.x)
            }

            align_x(&item_position, block.align_content_x, inner_size.x, content_size.x)
            align_y(&item_position, block.align_content_y, inner_size.y, content_size.y)
            align_x(&item_position, block.align_items_x, cell_size.x, item_size.x)
            align_y(&item_position, block.align_items_y, cell_size.y, item_size.y)
        }

        layout.last_cell_size = cell_size

        return item_position + item_margin_offset, item_size - item_margin_size
    }

    if layout.is_next_item_position {
        layout.is_next_item_position = false

        return layout.next_item_position, item_size
    }

    block := get_block_pointer()

    switch block.type {
    case .Flow:
        position, size = handle_flow(item_size)
    case .Flex:
        position, size = handle_flex(item_size)
    case .Grid:
        position, size = handle_grid(item_size)
    }

    position += block.position + {block.inset.left, -block.inset.top}

    block.grid_index.x += 1
    block.item_count += 1

    layout.is_next_item_width = false
    layout.next_item_width = {}
    layout.is_next_item_height = false
    layout.next_item_height = {}
    layout.next_item_margin = {}

    return
}

begin_block :: proc(
    position: [2]f32 = {},
    size: [2]f32 = {},
    inset: Inset = {},
    sizing: Sizing = .Outer,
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
) {
    block := make_block(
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
        cursor_direction = cursor_direction,
    )
    block_state := get_or_add_block_state(block.identifier)

    if sizing == .Inner {
        block.size = size
    } else {
        set_block_outer_size(&block, size)
    }

    block.size.x = block.size.x != 0 ? block.size.x : block_state.content_size.x
    block.size.y = block.size.y != 0 ? block.size.y : block_state.content_size.y

    advance_layout()
    block.position, block.size = position_layout(block.size)

    layout.last_cell_size = {}

    push_block(block)
}

end_block :: proc() {
    advance_layout()
    wrap_layout()

    block := get_block_pointer()

    if block_state, block_state_ok := get_block_state_pointer(block.identifier); block_state_ok {
        update_block_state(block_state, block.cursor.total_size, block.grid_index, block.item_count)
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

item_width :: proc(width: Unit) {
    layout.is_next_item_width = true
    layout.next_item_width = width
}

item_height :: proc(height: Unit) {
    layout.is_next_item_height = true
    layout.next_item_height = height
}

item_size_xy :: proc(width: Unit, height: Unit) {
    item_width(width)
    item_height(height)
}

item_size_vec2 :: proc(size: [2]Unit) {
    item_width(size.x)
    item_height(size.y)
}

item_size :: proc {
    item_size_xy,
    item_size_vec2,
}

item_margin :: proc(margin: Inset) {
    layout.next_item_margin = margin
}
