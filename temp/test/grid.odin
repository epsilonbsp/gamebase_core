package temp_test

import imd "../../imd"
import temp "../"

test_grid0 :: proc() {
    temp.begin_block(
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Grid,
        direction = .Horizontal,
        column_count = 3,
        align_items_x = .Center,
        align_items_y= .Center,
        identifier = "Grid",
        cell_gap = 4,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.rect(100, 0xcc0000ff)
    temp.rect(100, 0x00cc00ff)
    temp.rect(100, 0x0000ccff)

    temp.item_width(temp.unit_pc(100))
    temp.item_height(temp.unit_pc(100))
    temp.item_margin(temp.make_inset(all = 4))
    temp.rect(50, 0xcccc00ff)

    temp.rect(100, 0xccccccff)

    temp.end_block()
}
