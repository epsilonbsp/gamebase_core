#version 460

#define LINE_WIDTH 2.0

layout(lines) in;
layout(triangle_strip, max_vertices = 4) out;

in Geometry_Data {
    vec4 color;
} v_gd[];

out vec4 v_color;
out float v_width;
out float v_dist;

uniform mat4 u_projection;
uniform mat4 u_view;
uniform ivec2 u_viewport;

void main() {
    vec4 p0_world = gl_in[0].gl_Position;
    vec4 p1_world = gl_in[1].gl_Position;

    vec4 p0_clip = u_projection * u_view * p0_world;
    vec4 p1_clip = u_projection * u_view * p1_world;

    if (p0_clip.w == 0.0 || p1_clip.w == 0.0) {
        return;
    }

    vec2 p0_ndc = p0_clip.xy / p0_clip.w;
    vec2 p1_ndc = p1_clip.xy / p1_clip.w;

    vec2 p0_screen = p0_ndc * u_viewport * 0.5;
    vec2 p1_screen = p1_ndc * u_viewport * 0.5;

    vec2 dir = normalize(p1_screen - p0_screen);
    vec2 normal = vec2(-dir.y, dir.x);
    vec2 offset = normal * (LINE_WIDTH * 0.5);

    vec2 p0a_ndc = (p0_screen + offset) / (u_viewport * 0.5);
    vec2 p0b_ndc = (p0_screen - offset) / (u_viewport * 0.5);
    vec2 p1a_ndc = (p1_screen + offset) / (u_viewport * 0.5);
    vec2 p1b_ndc = (p1_screen - offset) / (u_viewport * 0.5);

    v_color = v_gd[0].color;
    v_width = LINE_WIDTH;

    v_dist = 0.5;
    gl_Position = vec4(p0a_ndc * p0_clip.w, p0_clip.z, p0_clip.w);
    EmitVertex();

    v_dist = -0.5;
    gl_Position = vec4(p0b_ndc * p0_clip.w, p0_clip.z, p0_clip.w);
    EmitVertex();

    v_dist = 0.5;
    gl_Position = vec4(p1a_ndc * p1_clip.w, p1_clip.z, p1_clip.w);
    EmitVertex();

    v_dist = -0.5;
    gl_Position = vec4(p1b_ndc * p1_clip.w, p1_clip.z, p1_clip.w);
    EmitVertex();
}
