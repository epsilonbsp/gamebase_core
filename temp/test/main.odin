package temp_test

import "vendor:directx/d3d11"
import "core:fmt"
import imd "../../imd"
import platform "../../platform"
import renderer "../../renderer"
import temp "../"

init :: proc() {
    imd.init()
    temp.init()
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

    temp.begin_flow(
        box = temp.make_box(
            position = {},
            size = {200, 200}
        ),
        cursor = temp.make_cursor(.Horizontal),
        direction = .Horizontal,
        align_content_x = .Center,
        align_content_y = .Center,
        item_gap = 4,
        is_wrap = true,
        identifier = "Flow"
    )

    temp.rect({80, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({40, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)
    temp.rect({60, 20}, 0xff0000ff)

    block := temp.get_block()
    imd.draw_2d_rect_tl(block.box.position, block.box.size, 0xffffff44)

    temp.end_block()

    temp.end()
}
