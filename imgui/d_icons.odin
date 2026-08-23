package imgui

import imd "../imd"

Chevron_Direction :: enum {
    Left,
    Right,
    Down,
    Up,
}

draw_chevron :: proc(center: [2]f32, size: f32, direction: Chevron_Direction, color: u32) {
    half := size / 2

    switch direction {
    case .Left:
        imd.draw_2d_triangle(
            center + {half, -half},
            center + {half, half},
            center + {-half, 0},
            color,
        )
    case .Right:
        imd.draw_2d_triangle(
            center + {-half, -half},
            center + {half, 0},
            center + {-half, half},
            color,
        )
    case .Down:
        imd.draw_2d_triangle(
            center + {-half, half},
            center + {0, -half},
            center + {half, half},
            color,
        )
    case .Up:
        imd.draw_2d_triangle(
            center + {-half, -half},
            center + {half, -half},
            center + {0, half},
            color,
        )
    }
}
