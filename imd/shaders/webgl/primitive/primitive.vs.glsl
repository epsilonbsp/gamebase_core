#version 300 es

layout(location = 0) in vec3 i_translation;
layout(location = 1) in vec4 i_rotation;
layout(location = 2) in vec3 i_scale;
layout(location = 3) in float i_radius;
layout(location = 4) in uint i_color;
layout(location = 5) in uint i_wire_color;
layout(location = 6) in uvec2 i_range;
layout(location = 7) in uint i_shading;

uniform sampler2D u_texture;

out vec4 v_color;
out vec4 v_wire_color;
out vec3 v_barycentric;
out vec3 v_normal;
out vec3 v_world_position;
flat out uint v_shading;

uniform mat4 u_projection;
uniform mat4 u_view;

vec3 rotate(vec3 v, vec4 q) {
    return 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v) + v;
}

vec4 unpack_color(uint color) {
    return vec4(
        (color >> 24) & 0xFFu,
        (color >> 16) & 0xFFu,
        (color >> 8) & 0xFFu,
        color & 0xFFu
    ) / 255.0;
}

vec4 fetch_texel(uint texel_index) {
    int width = textureSize(u_texture, 0).x;
    int index = int(texel_index);
    ivec2 texel_coord = ivec2(index % width, index / width);

    return texelFetch(u_texture, texel_coord, 0);
}

void main() {
    if (uint(gl_VertexID) >= i_range.y) {
        gl_Position = vec4(0.0);

        return;
    }

    uint vertex_index = i_range.x + uint(gl_VertexID);
    uint texel_index = vertex_index * 4u;

    vec3 anchor = fetch_texel(texel_index + 0u).xyz;
    vec3 direction = fetch_texel(texel_index + 1u).xyz;
    vec3 normal = fetch_texel(texel_index + 2u).xyz;
    vec3 barycentric = fetch_texel(texel_index + 3u).xyz;

    vec3 local_position = anchor * i_scale + direction * i_radius;
    vec3 world_position = rotate(local_position, i_rotation) + i_translation;

    gl_Position = u_projection * u_view * vec4(world_position, 1.0);

    v_color = unpack_color(i_color);
    v_wire_color = unpack_color(i_wire_color);
    v_barycentric = barycentric;
    v_normal = rotate(normal, i_rotation);
    v_world_position = world_position;
    v_shading = i_shading;
}
