package temp

import imd "../imd"
import platform "../platform"
import renderer "../renderer"

init :: proc() {

}

destroy :: proc() {

}

begin :: proc() {
    window_size := platform.get_window_size_f32()

    imd.set_proj_view(imd.get_screen_projection(window_size), imd.get_identity_view())

    clear_layout()

    begin_block(
        box = make_box(
            position = {},
            size = window_size,
        ),
        type = .Flow,
        cell_gap = 4,
    )
}

end :: proc() {
    window_size := platform.get_window_size()

    renderer.set_viewport(0, 0, window_size.x, window_size.y)
    renderer.clear(depth = 1)
    imd.draw_buffers()
}
