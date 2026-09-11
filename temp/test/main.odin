package temp_test

import "core:fmt"
import imd "../../imd"
import platform "../../platform"
import renderer "../../renderer"
import temp "../"

init :: proc() {
    imd.init()
    temp.init()

    fmt.println(size_of(temp.Block))
}

destroy :: proc() {
    imd.destroy()
    temp.destroy()
}

is_draggin_scroll: bool
scroll_offset: f32

step :: proc() {
    for event in platform.get_events() {
        #partial switch event.type {
        case .Window_Quit:
            platform.set_window_is_quit(true)
        }

        temp.process_event(event)
    }

    viewport := platform.get_window_size()

    renderer.set_viewport(0, 0, viewport.x, viewport.y)
    renderer.clear(color = [4]f32{0.5, 0.5, 0.5, 1}, depth = 1)

    temp.begin()

    temp.item_position({100, -100})
    temp.item_size([2]f32{200, 200})
    temp.begin_block(
        padding = temp.make_inset(all = 4),
        border = temp.make_inset(all = 2),
        cell_gap = 4,
        direction = .Horizontal,
        identifier = "Test",
        overflow_x = .Scroll,
        overflow_y = .Scroll,
    )

    block := temp.get_block_pointer()
    imd.draw_2d_rect_tl(block.position, block.size, 0xccccccff)

    temp.begin_block_content()

    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)

    temp.end_block()

    temp.end()
}
