#version 300 es

precision highp float;

in vec2 v_tex_coord;
flat in int v_tex_index;
in vec4 v_color;
in vec4 v_params0;

out vec4 o_frag_color;

#define ALPHA_DISCARD 0.02

float grid(vec2 uv, vec2 line_width) {
    vec2 ddx = dFdx(uv), ddy = dFdy(uv);
    vec2 uv_deriv = vec2(length(vec2(ddx.x, ddy.x)), length(vec2(ddx.y, ddy.y)));
    vec2 line_aa = uv_deriv * 1.5;

    bvec2 invert_line = bvec2(line_width.x > 0.5, line_width.y > 0.5);
    vec2 target_width = vec2(
        invert_line.x ? 1.0 - line_width.x : line_width.x,
        invert_line.y ? 1.0 - line_width.y : line_width.y
    );
    vec2 draw_width = clamp(target_width, uv_deriv, vec2(0.5));

    vec2 grid_uv = abs(fract(uv) * 2.0 - 1.0);
    grid_uv.x = invert_line.x ? grid_uv.x : 1.0 - grid_uv.x;
    grid_uv.y = invert_line.y ? grid_uv.y : 1.0 - grid_uv.y;

    vec2 alpha = smoothstep(draw_width + line_aa, draw_width - line_aa, grid_uv);
    alpha *= clamp(target_width / draw_width, 0.0, 1.0);
    alpha = mix(alpha, target_width, clamp(uv_deriv * 2.0 - 1.0, 0.0, 1.0));
    alpha.x = invert_line.x ? 1.0 - alpha.x : alpha.x;
    alpha.y = invert_line.y ? 1.0 - alpha.y : alpha.y;

    return mix(alpha.x, 1.0, alpha.y);
}

void main() {
    vec2 cell_size = v_params0.xy;
    float line_width = v_params0.z;

    vec2 uv = v_tex_coord / cell_size;
    float alpha = grid(uv, vec2(line_width / cell_size.x, line_width / cell_size.y));

    if (alpha < ALPHA_DISCARD) {
        discard;
    }

    o_frag_color = vec4(v_color.rgb, v_color.a * alpha);
}
