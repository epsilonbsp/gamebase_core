package imgui

import imd "../imd"

image :: proc(sprite: imd.Sprite, size: [2]f32, color: u32 = 0xffffffff) {
    advance_cursor()

    imd.draw_2d_sprite_tl(get_cursor(), size, sprite, color)

    set_prev_size(size)
}

rimage :: proc(sprite: imd.Sprite, size: [2]f32, radius: f32 = 0, color: u32 = 0xffffffff) {
    advance_cursor()

    imd.draw_2d_rsprite_tl(get_cursor(), size, sprite, radius, color)

    set_prev_size(size)
}
