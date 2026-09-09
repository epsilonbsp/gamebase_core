package temp_test

import imd "../../imd"
import temp "../"

test_flow0 :: proc() {
    temp.begin_block(
        size = {200, 200},
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flow,
        direction = .Horizontal,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.item_margin(temp.make_inset(all = 4))
    temp.rect(50, 0xcc0000ff)
    temp.rect(50, 0x00cc00ff)

    temp.next_stride()
    temp.rect(50, 0x0000ccff)
    temp.rect(50, 0xcccc00ff)

    temp.end_block()
}

test_flow1 :: proc() {
    temp.begin_block(
        size = {200, 200},
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flow,
        direction = .Vertical,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.rect(100, 0xcc0000ff)
    temp.same_stride()
    temp.rect(100, 0x00cc00ff)

    temp.rect(100, 0x0000ccff)
    temp.same_stride()
    temp.rect(100, 0xcccc00ff)

    temp.end_block()
}

test_flow2 :: proc() {
    temp.begin_block(
        size = {200, 200},
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flow,
        direction = .Horizontal,
        is_auto_wrap = true,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.rect(100, 0xcc0000ff)
    temp.rect(100, 0x00cc00ff)
    temp.rect(100, 0x0000ccff)
    temp.rect(100, 0xcccc00ff)

    temp.end_block()
}

test_flow3 :: proc() {
    temp.begin_block(
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flow,
        direction = .Horizontal,
        identifier = "Flow",
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.rect(100, 0xcc0000ff)
    temp.rect(100, 0x00cc00ff)
    temp.rect(100, 0x0000ccff)
    temp.rect(100, 0xcccc00ff)

    temp.end_block()
}
