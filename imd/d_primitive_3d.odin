package imd

import glm "core:math/linalg/glsl"

draw_3d_aabb :: proc(min: [3]f32, max: [3]f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Box)
    instance.translation = (min + max) / 2
    instance.rotation = {}
    instance.scale = glm.abs(max - min) / 2
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_box_aa :: proc(position: [3]f32, size: [3]f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Box)
    instance.translation = position
    instance.rotation = {}
    instance.scale = size / 2
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_box_o :: proc(position: [3]f32, size: [3]f32, rotation: quaternion128, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Box)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = size / 2
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_box_ab :: proc(start: [3]f32, end: [3]f32, size: [2]f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Box)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {size[0] / 2, glm.distance(start, end) / 2, size[1] / 2}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_sphere :: proc(position: [3]f32, radius: f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Sphere)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {radius, radius, radius}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_capsule_aa :: proc(position: [3]f32, size: [2]f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Capsule)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {0, size.y / 2, 0}
    instance.radius = size.x
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_capsule_o :: proc(position: [3]f32, size: [2]f32, rotation: quaternion128, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Capsule)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {0, size.y / 2, 0}
    instance.radius = size.x
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_capsule_ab :: proc(start: [3]f32, end: [3]f32, radius: f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Capsule)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {0, glm.distance(start, end) / 2, 0}
    instance.radius = radius
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cylinder_aa :: proc(position: [3]f32, size: [2]f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cylinder)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cylinder_o :: proc(position: [3]f32, size: [2]f32, rotation: quaternion128, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cylinder)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cylinder_ab :: proc(start: [3]f32, end: [3]f32, radius: f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cylinder)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {radius, glm.distance(start, end) / 2, radius}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cone_aa :: proc(position: [3]f32, size: [2]f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cone)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cone_o :: proc(position: [3]f32, size: [2]f32, rotation: quaternion128, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cone)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cone_ab :: proc(start: [3]f32, end: [3]f32, radius: f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cone)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {radius, glm.distance(start, end) / 2, radius}
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cone_frustum_aa :: proc(position: [3]f32, size: [2]f32, top_radius: f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cone_Frustum)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {size.x, size.y / 2, size.x}
    instance.radius = top_radius
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cone_frustum_o :: proc(position: [3]f32, size: [2]f32, top_radius: f32, rotation: quaternion128, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cone_Frustum)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {size.x, size.y / 2, size.x}
    instance.radius = top_radius
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_cone_frustum_ab :: proc(start: [3]f32, end: [3]f32, bottom_radius: f32, top_radius: f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    instance := push_primitive_instance(.Cone_Frustum)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {bottom_radius, glm.distance(start, end) / 2, bottom_radius}
    instance.radius = top_radius
    instance.color = color
    instance.wire_color = wire_color
    instance.shading = b32(shading)
}

draw_3d_arrow :: proc(point0: [3]f32, point1: [3]f32, width: f32, head_size: [2]f32, color: u32, wire_color: u32 = 0, shading: bool = true) {
    diff := point1 - point0
    length := glm.length(diff)

    if length == 0 {
        return
    }

    dir := diff / length
    body_end := point1 - dir * head_size.y

    #force_inline draw_3d_cylinder_ab(point0, body_end, width * 0.5, color, wire_color, shading)
    #force_inline draw_3d_cone_ab(point1, body_end, head_size.x * 0.5, color, wire_color, shading)
}
