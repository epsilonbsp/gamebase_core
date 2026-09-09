package temp_test

import imd "../../imd"
import temp "../"

test_flex0 :: proc() {
    temp.begin_block(
        size = {300, 300},
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flex,
        direction = .Horizontal,
        cell_gap = 4,
        align_items_x = .Center,
        align_items_y = .Center,
        // is_auto_wrap = true,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.rect(100, 0xcc0000ff)
    // temp.item_width(temp.unit_pc(100))
    // temp.item_height(temp.unit_pc(100))
    temp.rect(50, 0x00cc00ff)
    temp.rect(50, 0x00cc00ff)
    temp.rect(50, 0x00cc00ff)
    temp.next_stride()
    temp.item_width(temp.pc_unit(100))
    temp.item_height(temp.pc_unit(100))
    temp.rect(50, 0x00cc00ff)
    temp.rect(100, 0xcc0000ff)

    temp.end_block()
}

test_flex1 :: proc() {
    temp.begin_block(
        size = {300, 300},
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flex,
        direction = .Horizontal,
        cell_gap = 4,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.item_width(temp.pc_unit(100))
    temp.rect(100, 0x0000ccff)

    temp.rect({40, 40}, 0x0000ccff)

    temp.item_width(temp.pc_unit(100))
    temp.rect(100, 0x0000ccff)

    temp.item_width(temp.pc_unit(100))
    temp.rect(100, 0x0000ccff)

    temp.rect({40, 40}, 0x0000ccff)

    temp.item_width(temp.pc_unit(100))
    temp.rect(100, 0x0000ccff)

    temp.end_block()
}

test_flex2 :: proc() {
    temp.begin_block(
        size = {300, 300},
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flex,
        direction = .Horizontal,
        cell_gap = 4,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.item_width(temp.pc_unit(100))
    temp.rect(100, 0x0000ccff)

    temp.item_width(temp.pc_unit(100))
    temp.item_height(temp.pc_unit(100))
    temp.rect({40, 40}, 0x0000ccff)

    temp.item_width(temp.pc_unit(100))
    temp.rect(100, 0x0000ccff)

    temp.end_block()
}

