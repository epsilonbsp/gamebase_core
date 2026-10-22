package temp

import imd "../imd"
import platform "../platform"
import renderer "../renderer"

init :: proc() {
    init_io()
    init_style()
    init_font_family()
}

destroy :: proc() {
    destroy_layout()
    destroy_state()
    destroy_text_edit()
}

begin :: proc() {
    window_size := platform.get_window_size_f32()

    process_inputs()

    begin_root_block(window_size)

    imd.set_proj_view(imd.get_screen_projection(window_size), imd.get_identity_view())
}

end :: proc() {
    end_root_block()

    clear_layout()
    update_state()
    update_text_edit()
    clear_inputs()

    window_size := platform.get_window_size()

    renderer.set_viewport(0, 0, window_size.x, window_size.y)
    renderer.clear(depth = 1)
    imd.draw_buffers()
}
