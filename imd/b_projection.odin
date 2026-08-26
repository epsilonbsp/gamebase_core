package imd

import glm "core:math/linalg/glsl"

get_screen_projection_f32 :: proc(viewport: [2]f32, near: f32 = -1, far: f32 = 1) -> matrix[4, 4]f32 {
    return glm.mat4Ortho3d(0, viewport.x, -viewport.y, 0, near, far)
}

get_screen_projection_i32 :: proc(viewport: [2]i32, near: f32 = -1, far: f32 = 1) -> matrix[4, 4]f32 {
    return get_screen_projection_f32({f32(viewport.x), f32(viewport.y)}, near, far)
}

get_screen_projection :: proc {
    get_screen_projection_f32,
    get_screen_projection_i32,
}

get_orthographic_projection_f32 :: proc(viewport: [2]f32, near: f32 = -1, far: f32 = 1) -> matrix[4, 4]f32 {
    return glm.mat4Ortho3d(-viewport.x / 2, viewport.x / 2, -viewport.y / 2, viewport.y / 2, near, far)
}

get_orthographic_projection_i32 :: proc(viewport: [2]i32, near: f32 = -1, far: f32 = 1) -> matrix[4, 4]f32 {
    return get_orthographic_projection_f32({f32(viewport.x), f32(viewport.y)}, near, far)
}

get_orthographic_projection :: proc {
    get_orthographic_projection_f32,
    get_orthographic_projection_i32,
}

get_perspective_projection_f32 :: proc(viewport: [2]f32, near: f32 = 1, far: f32 = 8192, fov: f32 = 90) -> matrix[4, 4]f32 {
    return glm.mat4Perspective(glm.radians(fov), viewport.x / viewport.y, near, far)
}

get_perspective_projection_i32 :: proc(viewport: [2]i32, near: f32 = 1, far: f32 = 8192, fov: f32 = 90) -> matrix[4, 4]f32 {
    return get_perspective_projection_f32({f32(viewport.x), f32(viewport.y)}, near, far, fov)
}

get_perspective_projection :: proc {
    get_perspective_projection_f32,
    get_perspective_projection_i32,
}

get_identity_view :: proc() ->matrix[4, 4]f32 {
    return glm.identity(matrix[4, 4]f32)
}
