package imd

Camera :: struct {
    position: [3]f32,
}

camera: Camera

get_camera :: proc() -> Camera {
    return camera
}

set_camera :: proc(position: [3]f32) {
    camera.position = position
}

get_camera_position :: proc() -> [3]f32 {
    return camera.position
}

set_camera_position :: proc(position: [3]f32) {
    camera.position = position
}
