package temp

import glm "core:math/linalg/glsl"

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

destroy_layout :: proc() {
    delete(layout.block_stack)

    for _, block_state in layout.block_states {
        delete(block_state.strides)
    }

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
    is_next_stride: bool

    switch block.type {
    case .Flow, .Grid:
        stride_size := wrap_block_cursor(block)
        is_next_stride = glm.dot(stride_size, stride_size) > 0
    case .Flex:
        stride_size := wrap_block_cursor(block)
        is_next_stride = glm.dot(stride_size, stride_size) > 0

        if is_next_stride {
            if block_state, block_state_ok := get_block_state_pointer(block.identifier); block_state_ok {
                row := get_block_stride_pointer(block_state, block.grid_index.y + block.column_count)

                row.next_size.x = max(row.next_size.x, stride_size.x)
                row.next_size.y = max(row.next_size.y, stride_size.y)
            }
        }
    }

    if is_next_stride {
        block.grid_index.x = 0
        block.grid_index.y += 1
    }
}

advance_layout :: proc(is_force_wrap: bool = false) {
    if glm.dot(layout.last_cell_size, layout.last_cell_size) == 0 {
        return
    }

    block := get_block_pointer()

    switch block.mode {
    case .Same_Stride:
        advance_block_cursor(block, layout.last_cell_size)

        if is_force_wrap || layout.is_next_stride {
            layout.is_next_stride = false

            wrap_layout()
        }
    case .Next_Stride:
        advance_block_cursor(block, layout.last_cell_size)

        if is_force_wrap || !layout.is_same_stride {
            wrap_layout()
        } else {
            layout.is_same_stride = false
        }
    }

    layout.last_cell_size = {}
}

available_layout_size :: proc() -> [2]f32 {
    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    return get_block_available_size(block, block_state, block_state_ok)
}

position_layout :: proc(item_size: [2]f32) -> (position: [2]f32, size: [2]f32) {
    handle_size :: proc(item_size: [2]f32, item_margin_size: [2]f32, available_size: [2]f32) -> [2]f32 {
        item_size := item_size

        if layout.is_next_item_width {
            layout.is_next_item_width = false

            switch layout.next_item_width.type {
            case .Px:
                item_size.x = layout.next_item_width.value
            case .Pc:
                item_size.x = available_size.x * get_unit_factor(layout.next_item_width) - item_margin_size.x
            }
        }

        if layout.is_next_item_height {
            layout.is_next_item_height = false

            switch layout.next_item_height.type {
            case .Px:
                item_size.y = layout.next_item_height.value
            case .Pc:
                item_size.y = available_size.y * get_unit_factor(layout.next_item_height) - item_margin_size.y
            }
        }

        return item_size
    }

    handle_flow :: proc(item_size: [2]f32) -> ([2]f32, [2]f32) {
        block := get_block_pointer()
        block_state, block_state_ok := get_block_state_pointer(block.identifier)

        inner_size := get_block_inner_size(block)

        // Size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)
        item_size := handle_size(item_size, item_margin_size, get_block_flow_available_size(block))
        item_size += item_margin_size

        // Position
        item_position := block.cursor.position

        if block.is_auto_wrap {
            switch block.direction {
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

        inner_size := get_block_inner_size(block)

        // Size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)
        item_size := handle_size(item_size, item_margin_size, get_block_flex_available_size(block, block_state, block_state_ok))
        item_size += item_margin_size

        // Position
        item_position := block.cursor.position

        if block.is_auto_wrap {
            switch block.direction {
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

            switch block.direction {
            case .Horizontal:
                if layout.next_item_width.type == .Px {
                    row.next_space.x += item_size.x
                } else {
                    row.next_space_count += 1
                }

                if layout.next_item_height.type == .Px {
                    row.next_space.y = max(row.next_space.y, item_size.y)
                }
            case .Vertical:
                if layout.next_item_width.type == .Px {
                    row.next_space.x = max(row.next_space.x, item_size.x)
                }

                if layout.next_item_height.type == .Px {
                    row.next_space.y += item_size.y
                } else {
                    row.next_space_count += 1
                }
            }

            align_x(&item_position, block.align_content_x, inner_size.x, content_size.x)
            align_y(&item_position, block.align_content_y, inner_size.y, content_size.y)

            switch block.direction {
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

        inner_size := get_block_inner_size(block)

        if block.grid_index.x >= block.column_count {
            wrap_layout()
        }

        // Size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)
        item_size := handle_size(item_size, item_margin_size, get_block_grid_available_size(block, block_state, block_state_ok))
        item_size += item_margin_size

        // Position
        item_position := block.cursor.position
        cell_size: [2]f32

        if block_state_ok {
            column := get_block_stride_pointer(block_state, block.grid_index.x)
            row := get_block_stride_pointer(block_state, block.grid_index.y + block.column_count)

            content_size := block_state.content_size

            switch block.direction {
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

        position = layout.next_item_position + get_inset_offset(layout.next_item_margin)
        size = handle_size(item_size, get_inset_size(layout.next_item_margin), available_layout_size())

        return
    }

    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    switch block.type {
    case .Flow:
        position, size = handle_flow(item_size)
    case .Flex:
        position, size = handle_flex(item_size)
    case .Grid:
        position, size = handle_grid(item_size)
    }

    position += get_block_inner_position(block)

    if block_state_ok {
        position -= block_state.scroll_offset
    }

    block.grid_index.x += 1
    block.item_count += 1

    layout.is_next_item_width = false
    layout.next_item_width = {}

    layout.is_next_item_height = false
    layout.next_item_height = {}

    layout.next_item_margin = {}

    return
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

item_width0 :: proc(width: Unit) {
    layout.is_next_item_width = true
    layout.next_item_width = width
}

item_width1 :: proc(width: f32, type: Unit_Type = .Px) {
    layout.is_next_item_width = true
    layout.next_item_width = make_unit(width, type)
}

item_width :: proc {
    item_width0,
    item_width1,
}

item_height0 :: proc(height: Unit) {
    layout.is_next_item_height = true
    layout.next_item_height = height
}

item_height1 :: proc(height: f32, type: Unit_Type = .Px) {
    layout.is_next_item_height = true
    layout.next_item_height = make_unit(height, type)
}

item_height :: proc {
    item_height0,
    item_height1,
}

item_size0 :: proc(width: Unit, height: Unit) {
    item_width(width)
    item_height(height)
}

item_size1 :: proc(size: [2]Unit) {
    item_width(size.x)
    item_height(size.y)
}

item_size2 :: proc(size: [2]f32, type: Unit_Type = .Px) {
    item_width(size.x, type)
    item_height(size.y, type)
}

item_size :: proc {
    item_size0,
    item_size1,
    item_size2,
}

item_margin0 :: proc(margin: Inset) {
    layout.next_item_margin = margin
}

item_margin1 :: proc(
    left: f32 = 0, right: f32 = 0, bottom: f32 = 0, top: f32 = 0,
    x: f32 = 0, y: f32 = 0,
    all: f32 = 0,
) {
    layout.next_item_margin = make_inset(left, right, bottom, top, x, y, all)
}

item_margin :: proc {
    item_margin0,
    item_margin1,
}
