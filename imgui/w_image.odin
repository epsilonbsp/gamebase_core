package temp

import imd "../imd"

image :: proc(sprite: imd.Sprite, size: [2]f32, color: u32 = 0xffffffff) {
    advance_layout()

    // Layout
    position, size := position_layout(size)

    // Draw
    imd.draw_2d_sprite_tl(position, size, sprite, color)
}

rimage :: proc(sprite: imd.Sprite, size: [2]f32, radius: f32 = 0, color: u32 = 0xffffffff) {
    advance_layout()

    // Layout
    position, size := position_layout(size)

    // Draw
    imd.draw_2d_rsprite_tl(position, size, sprite, radius, color)
}
