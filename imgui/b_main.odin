package imgui

import imd "../imd"
import platform "../platform"
import renderer "../renderer"

init :: proc() {
    init_style()
    init_font_family()
}

destroy :: proc() {
    destroy_style()
}

being_frame :: proc() {
    window_size := platform.get_window_size_f32()

    imd.set_proj_view(imd.get_screen_projection(window_size), imd.get_identity_view())

    clear_boxes()

    push_box(make_box(
        origin = {},
        size = window_size,
        item_gap = 2,
    ))
}

end_frame :: proc() {
    window_size := platform.get_window_size()

    renderer.set_viewport(0, 0, window_size.x, window_size.y)
    renderer.clear(depth = 1)
    imd.draw_buffers()

    clear_inputs()
}
