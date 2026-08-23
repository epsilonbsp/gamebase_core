package imd

import glm "core:math/linalg/glsl"

draw_3d_wire_aabb :: proc(bounds_min: [3]f32, bounds_max: [3]f32, color: u32) {
    instance := push_wire_instance(.Box)
    instance.translation = (bounds_min + bounds_max) / 2
    instance.rotation = {}
    instance.scale = glm.abs(bounds_max - bounds_min) / 2
    instance.color = color
}

draw_3d_wire_box_aa :: proc(position: [3]f32, size: [3]f32, color: u32) {
    instance := push_wire_instance(.Box)
    instance.translation = position
    instance.rotation = {}
    instance.scale = size / 2
    instance.color = color
}

draw_3d_wire_box_o :: proc(position: [3]f32, size: [3]f32, rotation: quaternion128, color: u32) {
    instance := push_wire_instance(.Box)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = size / 2
    instance.color = color
}

draw_3d_wire_box_ab :: proc(start: [3]f32, end: [3]f32, size: [2]f32, color: u32) {
    instance := push_wire_instance(.Box)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {size[0] / 2, glm.distance(start, end) / 2, size[1] / 2}
    instance.color = color
}

draw_3d_wire_sphere :: proc(position: [3]f32, radius: f32, color: u32) {
    instance := push_wire_instance(.Sphere)
    instance.translation = position
    instance.rotation = {}
    instance.radius = radius
    instance.color = color
}

draw_3d_wire_capsule_aa :: proc(position: [3]f32, size: [2]f32, color: u32) {
    instance := push_wire_instance(.Capsule)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {0, size.y / 2, 0}
    instance.radius = size.x
    instance.color = color
}

draw_3d_wire_capsule_o :: proc(position: [3]f32, size: [2]f32, rotation: quaternion128, color: u32) {
    instance := push_wire_instance(.Capsule)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {0, size.y / 2, 0}
    instance.radius = size.x
    instance.color = color
}

draw_3d_wire_capsule_ab :: proc(start: [3]f32, end: [3]f32, radius: f32, color: u32) {
    instance := push_wire_instance(.Capsule)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {0, glm.distance(start, end) / 2, 0}
    instance.radius = radius
    instance.color = color
}

draw_3d_wire_cylinder_aa :: proc(position: [3]f32, size: [2]f32, color: u32) {
    instance := push_wire_instance(.Cylinder)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
}

draw_3d_wire_cylinder_o :: proc(position: [3]f32, size: [2]f32, rotation: quaternion128, color: u32) {
    instance := push_wire_instance(.Cylinder)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
}

draw_3d_wire_cylinder_ab :: proc(start: [3]f32, end: [3]f32, radius: f32, color: u32) {
    instance := push_wire_instance(.Cylinder)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {radius, glm.distance(start, end) / 2, radius}
    instance.color = color
}

draw_3d_wire_cone_aa :: proc(position: [3]f32, size: [2]f32, color: u32) {
    instance := push_wire_instance(.Cone)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
}

draw_3d_wire_cone_o :: proc(position: [3]f32, size: [2]f32, rotation: quaternion128, color: u32) {
    instance := push_wire_instance(.Cone)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {size.x, size.y / 2, size.x}
    instance.color = color
}

draw_3d_wire_cone_ab :: proc(start: [3]f32, end: [3]f32, radius: f32, color: u32) {
    instance := push_wire_instance(.Cone)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir2(start, end)
    instance.scale = {radius, glm.distance(start, end) / 2, radius}
    instance.color = color
}

draw_3d_wire_cone_frustum_aa :: proc(position: [3]f32, size: [2]f32, top_radius: f32, color: u32) {
    instance := push_wire_instance(.Cone_Frustum)
    instance.translation = position
    instance.rotation = {}
    instance.scale = {size.x, size.y / 2, size.x}
    instance.radius = top_radius
    instance.color = color
}

draw_3d_wire_cone_frustum_o :: proc(position: [3]f32, size: [2]f32, top_radius: f32, rotation: quaternion128, color: u32) {
    instance := push_wire_instance(.Cone_Frustum)
    instance.translation = position
    instance.rotation = rotation
    instance.scale = {size.x, size.y / 2, size.x}
    instance.radius = top_radius
    instance.color = color
}

draw_3d_wire_cone_frustum_ab :: proc(start: [3]f32, end: [3]f32, bottom_radius: f32, top_radius: f32, color: u32) {
    instance := push_wire_instance(.Cone_Frustum)
    instance.translation = (start + end) / 2
    instance.rotation = quat_rotation_dir(glm.normalize(end - start))
    instance.scale = {bottom_radius, glm.distance(start, end) / 2, bottom_radius}
    instance.radius = top_radius
    instance.color = color
}

draw_3d_wire_arrow :: proc(point0: [3]f32, point1: [3]f32, width: f32, head_size: [2]f32, color: u32) {
    diff := point1 - point0
    length := glm.length(diff)

    if length == 0 {
        return
    }

    dir := diff / length
    body_end := point1 - dir * head_size.y

    #force_inline draw_3d_wire_cylinder_ab(point0, body_end, width * 0.5, color)
    #force_inline draw_3d_wire_cone_ab(point1, body_end, head_size.x * 0.5, color)
}
