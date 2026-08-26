package imd

import glm "core:math/linalg/glsl"

get_screen_projection :: proc(viewport: [2]i32, near: f32 = -1, far: f32 = 1) -> matrix[4, 4]f32 {
    return glm.mat4Ortho3d(0, f32(viewport.x), f32(-viewport.y), 0, near, far)
}

get_orthographic_projection :: proc(viewport: [2]i32, near: f32 = -1, far: f32 = 1) -> matrix[4, 4]f32 {
    return glm.mat4Ortho3d(f32(-viewport.x) / 2, f32(viewport.x) / 2, f32(-viewport.y) / 2, f32(viewport.y) / 2, near, far)
}

get_perspective_projection :: proc(viewport: [2]i32, near: f32 = 1, far: f32 = 8192, fov: f32 = 90) -> matrix[4, 4]f32 {
    return glm.mat4Perspective(glm.radians(fov), f32(viewport.x) / f32(viewport.y), near, far)
}

get_identity_view :: proc() ->matrix[4, 4]f32 {
    return glm.identity(matrix[4, 4]f32)
}
