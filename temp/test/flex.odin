package temp_test

import imd "../../imd"
import temp "../"

test_flex0 :: proc() {
    temp.begin_block(
        inset = temp.make_inset(all = 8),
        sizing = .Inner,
        type = .Flex,
        direction = .Horizontal,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, temp.get_block_outer_size(block), 0xaaaaaaff)

    temp.rect(100, 0xcc0000ff)
    temp.rect(100, 0x00cc00ff)

    temp.end_block()
}