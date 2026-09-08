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

test_items :: proc() {
    mouse_pos := platform.get_mouse_position()
    temp.rect({20, 30}, 0xff0000ff)
    temp.rect({40, 40}, 0xff0000ff)
    temp.rect({clamp(mouse_pos.x, 10, 1000), clamp(mouse_pos.y, 10, 1000)}, 0xff0000ff)
    // temp.rect({80, 30}, 0xff0000ff)
    // temp.rect({100, 40}, 0xff0000ff)
    // temp.rect({120, 50}, 0xff0000ff)
    // temp.rect({120, 50}, 0xff0000ff)
    // temp.rect({120, 50}, 0xff0000ff)
    // temp.item_margin(temp.make_inset(all = 12))
    temp.button("Test Button 1")
    temp.button("Test Button 2")
    // temp.item_position({20, -20})
    temp.button("Test Button 3")
    temp.button("Test Button 4")
    temp.button("Test Button 5")
    temp.item_size({temp.unit_pc(100), temp.unit_px(100)})
    temp.button("Test Button 6")

    // temp.item_size({temp.unit_pc(100), temp.unit_px(100)})
    // temp.button("Test Button 6")

    // temp.item_size({temp.unit_pc(100), temp.unit_px(100)})
    // temp.button("Test Button 6")
}

test_flow :: proc() {
    temp.begin_block(
        size = {300, 200},
        inset = temp.make_inset(all = 8),
        type = .Flow,
        direction = .Horizontal,
        cell_gap = 4,
        // align_content_x = .Center,
        // align_content_y = .Center,
        is_auto_wrap = true,
        identifier = "Test",
    )
    test_items()

    block := temp.get_block()
    imd.draw_2d_rect_tl(block.position, block.size, 0xffffff55)
    temp.end_block()
}

test_flex :: proc() {
    temp.begin_block(
        size = {400, 300},
        type = .Flex,
        inset = temp.make_inset(all = 8),
        cursor = {direction = .Horizontal},
        direction = .Horizontal,
        cell_gap = 2,
        align_content_x = .Space_Evenly,
        align_content_y = .Space_Evenly,
        // align_items_x = .Center,
        // align_items_y = .Center,
        is_auto_wrap = true,
        identifier = "Test"
    )
    test_items()

    block := temp.get_block()
    imd.draw_2d_rect_tl(block.position, block.size, 0xffffff55)
    temp.end_block()
}

test_grid :: proc() {
    temp.begin_block(
        size = {300, 300},
        cursor = {direction = .Horizontal},
        type = .Grid,
        direction = .Horizontal,
        cell_gap = 4,
        align_content_x = .Center,
        align_content_y = .Center,
        align_items_x = .Center,
        align_items_y = .Center,
        is_auto_wrap = true,
        stride_length = 2,
        identifier = "Test"
    )
    test_items()

    block := temp.get_block()
    imd.draw_2d_rect_tl(block.position, block.size, 0xffffff55)
    temp.end_block()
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
    test_flex()
    temp.end()
}
