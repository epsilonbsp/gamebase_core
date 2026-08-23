#version 300 es

precision highp float;

flat in uint v_mode;
in vec2 v_tex_coord;
flat in int v_tex_index;
in vec4 v_color;
in vec4 v_params0;
in vec4 v_params1;

out vec4 o_frag_color;

uniform sampler2D u_texture[4];

#define ALPHA_DISCARD 0.02

vec4 sample_tex(int index, vec2 tex_coord) {
    switch (index) {
    case 0:
        return texture(u_texture[0], tex_coord);
    case 1:
        return texture(u_texture[1], tex_coord);
    case 2:
        return texture(u_texture[2], tex_coord);
    default:
        return texture(u_texture[3], tex_coord);
    }
}

float get_median(vec3 rgb) {
    return max(min(rgb.r, rgb.g), min(max(rgb.r, rgb.g), rgb.b));
}

float get_screen_px_range() {
    vec2 unit_range = v_params0.xy;
    vec2 screen_tex_size = vec2(1.0) / fwidth(v_tex_coord);

    return max(0.5 * dot(unit_range, screen_tex_size), 1.0);
}

void main() {
    vec4 tex_color = v_tex_index > -1 ? sample_tex(v_tex_index, v_tex_coord) : vec4(1.0);
    float opacity = 1.0;

    if (v_mode == 1u) {
        float px_range = get_screen_px_range();

        float sd = mix(get_median(tex_color.rgb), tex_color.a, clamp(px_range - 1.0, 0.0, 1.0));
        float screen_px_dist = px_range * (sd - 0.5);

        tex_color = vec4(1.0);
        opacity = clamp(screen_px_dist + 0.5, 0.0, 1.0);
    } else if (v_mode == 2u) {
        vec2 tex_coord = v_params0.xy;
        vec2 extent = v_params0.zw;
        float radius = v_params1.x;

        vec2 q = abs(tex_coord * extent) - extent + radius;
        float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
        float aa = fwidth(d) * 0.5;

        opacity = smoothstep(aa, -aa, d);
    } else if (v_mode == 3u) {
        float dist = v_params0.x;
        float dash_length = v_params0.y;

        opacity = dash_length > 0.0 ? step(mod(dist, dash_length * 2.0), dash_length) : 1.0;
    }

    if (opacity < ALPHA_DISCARD) {
        discard;
    }

    o_frag_color = tex_color * vec4(v_color.rgb, v_color.a * opacity);
}
