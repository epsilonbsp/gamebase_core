#version 460

layout(location = 0) in vec3 i_translation;
layout(location = 1) in vec4 i_rotation;
layout(location = 2) in vec3 i_scale;
layout(location = 3) in float i_radius;
layout(location = 4) in uint i_color;
layout(location = 5) in uvec2 i_range;

uniform sampler2D u_texture;

out Geometry_Data {
    vec4 color;
} v_gd;

vec3 rotate(vec3 v, vec4 q) {
    return 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v) + v;
}

vec4 unpack_color(uint color) {
    return vec4(
        (color >> 24) & 0xFF,
        (color >> 16) & 0xFF,
        (color >> 8) & 0xFF,
        color & 0xFF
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
        v_gd.color = vec4(0.0);

        return;
    }

    uint vertex_index = i_range.x + uint(gl_VertexID);
    uint texel_index = vertex_index * 2u;

    vec3 anchor = fetch_texel(texel_index + 0u).xyz;
    vec3 direction = fetch_texel(texel_index + 1u).xyz;

    vec3 local_position = anchor * i_scale + direction * i_radius;

    gl_Position = vec4(rotate(local_position, i_rotation) + i_translation, 1.0);
    v_gd.color = unpack_color(i_color);
}
