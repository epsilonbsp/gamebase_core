struct PS_Input {
    float4 position : SV_Position;
    float2 tex_coord : TEXCOORD0;
    nointerpolation int tex_index : TEXCOORD1;
    float4 color : TEXCOORD2;
    float4 params0 : TEXCOORD3;
};

#define ALPHA_DISCARD 0.02

float grid(float2 uv, float2 line_width) {
    float2 ddx_uv = ddx(uv), ddy_uv = ddy(uv);
    float2 uv_deriv = float2(length(float2(ddx_uv.x, ddy_uv.x)), length(float2(ddx_uv.y, ddy_uv.y)));
    float2 line_aa = uv_deriv * 1.5;

    bool2 invert_line = bool2(line_width.x > 0.5, line_width.y > 0.5);
    float2 target_width = float2(
        invert_line.x ? 1.0 - line_width.x : line_width.x,
        invert_line.y ? 1.0 - line_width.y : line_width.y
    );
    float2 draw_width = clamp(target_width, uv_deriv, float2(0.5, 0.5));

    float2 grid_uv = abs(frac(uv) * 2.0 - 1.0);
    grid_uv.x = invert_line.x ? grid_uv.x : 1.0 - grid_uv.x;
    grid_uv.y = invert_line.y ? grid_uv.y : 1.0 - grid_uv.y;

    float2 alpha = smoothstep(draw_width + line_aa, draw_width - line_aa, grid_uv);
    alpha *= clamp(target_width / draw_width, 0.0, 1.0);
    alpha = lerp(alpha, target_width, clamp(uv_deriv * 2.0 - 1.0, 0.0, 1.0));
    alpha.x = invert_line.x ? 1.0 - alpha.x : alpha.x;
    alpha.y = invert_line.y ? 1.0 - alpha.y : alpha.y;

    return lerp(alpha.x, 1.0, alpha.y);
}

float4 ps_main(PS_Input input) : SV_Target {
    float2 cell_size = input.params0.xy;
    float line_width = input.params0.z;

    float2 uv = input.tex_coord / cell_size;
    float alpha = grid(uv, float2(line_width / cell_size.x, line_width / cell_size.y));

    if (alpha < ALPHA_DISCARD) {
        discard;
    }

    return float4(input.color.rgb, input.color.a * alpha);
}
