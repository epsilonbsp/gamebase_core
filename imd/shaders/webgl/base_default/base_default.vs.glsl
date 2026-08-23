#version 300 es

layout(location = 0) in uint i_mode;
layout(location = 1) in vec3 i_position;
layout(location = 2) in vec2 i_tex_coord;
layout(location = 3) in int i_tex_index;
layout(location = 4) in uint i_color;
layout(location = 5) in vec4 i_params0;
layout(location = 6) in vec4 i_params1;

flat out uint v_mode;
out vec2 v_tex_coord;
flat out int v_tex_index;
out vec4 v_color;
out vec4 v_params0;
out vec4 v_params1;

uniform mat4 u_projection;
uniform mat4 u_view;

vec4 unpack_color(uint color) {
    return vec4(
        (color >> 24) & 0xFFu,
        (color >> 16) & 0xFFu,
        (color >> 8) & 0xFFu,
        color & 0xFFu
    ) / 255.0;
}

void main() {
    gl_Position = u_projection * u_view * vec4(i_position, 1.0);

    v_mode = i_mode;
    v_tex_coord = i_tex_coord;
    v_tex_index = i_tex_index;
    v_color = unpack_color(i_color);
    v_params0 = i_params0;
    v_params1 = i_params1;
}
