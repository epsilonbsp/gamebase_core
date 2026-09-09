package temp

import glm "core:math/linalg/glsl"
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
    if layout.last_cell_size == {} {
        return
    }

    block := get_block_pointer()

    switch block.direction {
    case .Horizontal:
        advance_block_cursor(block, layout.last_cell_size)

        if is_force_wrap || layout.is_next_stride {
            layout.is_next_stride = false

            wrap_layout()
        }
    case .Vertical:
        advance_block_cursor(block, layout.last_cell_size)

        if is_force_wrap || !layout.is_same_stride {
            wrap_layout()
        } else {
            layout.is_same_stride = false
        }
    }

    layout.last_cell_size = {}
}

get_layout_flow_available_size :: proc() -> ([2]f32) {
    block := get_block_pointer()

    return block.size
}

get_layout_flex_available_size :: proc() -> (size: [2]f32) {
    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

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

get_layout_grid_available_size :: proc() -> (size: [2]f32) {
    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    size = block.size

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

    return
}

get_layout_block_available_size :: proc() -> (size: [2]f32) {
    block := get_block_pointer()

    switch block.type {
    case .Flow:
        size = #force_inline get_layout_flow_available_size()
    case .Flex:
        size = #force_inline get_layout_flex_available_size()
    case .Grid:
        size = #force_inline get_layout_grid_available_size()
    }

    return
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

        inner_size := block.size

        // Size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)
        item_size := handle_size(item_size, item_margin_size, get_layout_flow_available_size())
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

        // Size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)
        item_size := handle_size(item_size, item_margin_size, get_layout_flex_available_size())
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

        if block.grid_index.x >= block.column_count {
            wrap_layout()
        }

        // Size
        item_margin_offset := get_inset_offset(layout.next_item_margin)
        item_margin_size := get_inset_size(layout.next_item_margin)
        item_size := handle_size(item_size, item_margin_size, get_layout_grid_available_size())
        item_size += item_margin_size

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

        position = layout.next_item_position + get_inset_offset(layout.next_item_margin)
        size = handle_size(item_size, get_inset_size(layout.next_item_margin), get_layout_grid_available_size())

        return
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

    position += block.position + get_inset_offset(block.inset)

    block.grid_index.x += 1
    block.item_count += 1

    layout.is_next_item_width = false
    layout.next_item_width = {}

    layout.is_next_item_height = false
    layout.next_item_height = {}

    layout.next_item_margin = {}

    return
}

begin_root_block :: proc(size: [2]f32) {
    layout.root_block = make_block(
        position = {},
        size = size,
        type = .Flow,
        direction = .Vertical,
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
    block_state := get_or_set_block_state(block.identifier)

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
    advance_layout(true)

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
    item_width(size.y, type)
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
