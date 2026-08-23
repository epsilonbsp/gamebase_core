package imgui

import imd "../imd"

image :: proc(sprite: imd.Sprite, size: [2]f32, color: u32 = 0xffffffff) {
    box := get_box()

    imd.draw_2d_sprite_tl(box.cursor, size, sprite, color)

    advance_cursor(size)
}

rimage :: proc(sprite: imd.Sprite, size: [2]f32, radius: f32 = 0, color: u32 = 0xffffffff) {
    box := get_box()

    imd.draw_2d_rsprite_tl(box.cursor, size, sprite, radius, color)

    advance_cursor(size)
}
