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

    root_block := temp.get_root_block_pointer()
    root_block.type = .Flex
    root_block.mode = .Same_Stride
    root_block.direction = .Vertical
    root_block.align_content_x = .Center
    root_block.align_items_x = .Center
    root_block.align_content_y = .Center

    temp.text("Hello, World!")
    temp.text("Hello, Worl dassad asd !")
    temp.text("Hello, World!")
    temp.text("Hello, Worlasdsad d!")
    temp.text("Hello, World!")

    temp.end()
}
