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

step :: proc() {
    for event in platform.get_events() {
        #partial switch event.type {
        case .Window_Quit:
            platform.set_window_is_quit(true)
        }
    }

    viewport := platform.get_window_size()

    renderer.set_viewport(0, 0, viewport.x, viewport.y)
    renderer.clear(color = [4]f32{0.5, 0.5, 0.5, 1}, depth = 1)

    temp.begin()

    temp.begin_block(
        box = temp.make_box(
            position = {0, 0},
            size = {}
        ),
        cursor = temp.make_cursor(.Horizontal),
        type = .Flow,
        direction = .Horizontal,
        cell_gap = 4,
        align_content_x = .Center,
        align_content_y = .Center,
        align_items_x = .Center,
        align_items_y = .Center,
        // is_auto_wrap = true,
        // stride_length = 2,
        identifier = "Flow",
    )

    mouse_pos := platform.get_mouse_position()

    temp.rect({clamp(mouse_pos.x, 10, 120), clamp(mouse_pos.y, 10, 120)}, 0xff0000ff, "1")
    temp.rect({80, 20}, 0xff0000ff, "2")
    temp.rect({60, 40}, 0xff0000ff, "3")
    temp.next_stride()
    temp.rect({80, 30}, 0xff0000ff, "4")
    temp.rect({clamp(mouse_pos.x, 10, 120), clamp(mouse_pos.y, 10, 120)}, 0xff0000ff, "5")
    temp.rect({70, 40}, 0xff0000ff, "6")

    block := temp.get_block()
    imd.draw_2d_rect_tl(block.box.position, block.box.size, 0xffffff44)

    temp.end_block()

    temp.rect({70, 40}, 0xff0000ff, "7")

    temp.end()
}
