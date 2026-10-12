package imgui_test

import imd "../../imd"
import imgui "../"
import platform "../../platform"
import renderer "../../renderer"

init :: proc() {
    imd.init()
    imgui.init()
}

destroy :: proc() {
    imd.destroy()
    imgui.destroy()
}

step :: proc() {
    for event in platform.get_events() {
        #partial switch event.type {
        case .Window_Quit:
            platform.set_window_is_quit(true)
        }

        imgui.process_event(event)
    }

    viewport := platform.get_window_size()

    renderer.set_viewport(0, 0, viewport.x, viewport.y)
    renderer.clear(color = [4]f32{0.5, 0.5, 0.5, 1}, depth = 1)

    imgui.begin_frame()
    imgui.text("Hello, World!")
    imgui.end_frame()
}
