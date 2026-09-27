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

    mouse := platform.get_mouse_position()

    temp.item_position({100, -100})
    temp.item_size([2]f32{200, 200})
    temp.begin_window("Window")
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({mouse.x, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.next_stride()
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.end_window()

    temp.end()
}
