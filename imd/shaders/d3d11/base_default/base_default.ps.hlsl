struct PS_Input {
    float4 position : SV_Position;
    nointerpolation uint mode : TEXCOORD0;
    float2 tex_coord : TEXCOORD1;
    nointerpolation int tex_index : TEXCOORD2;
    float4 color : TEXCOORD3;
    float4 params0 : TEXCOORD4;
    float4 params1 : TEXCOORD5;
};

#define ALPHA_DISCARD 0.02

Texture2D u_texture0 : register(t0);
Texture2D u_texture1 : register(t1);
Texture2D u_texture2 : register(t2);
Texture2D u_texture3 : register(t3);

SamplerState u_sampler0 : register(s0);
SamplerState u_sampler1 : register(s1);
SamplerState u_sampler2 : register(s2);
SamplerState u_sampler3 : register(s3);

float4 sample_tex(int index, float2 tex_coord) {
    switch (index) {
    case 0:
        return u_texture0.Sample(u_sampler0, tex_coord);
    case 1:
        return u_texture1.Sample(u_sampler1, tex_coord);
    case 2:
        return u_texture2.Sample(u_sampler2, tex_coord);
    default:
        return u_texture3.Sample(u_sampler3, tex_coord);
    }
}

float glsl_mod(float x, float y) {
    return x - y * floor(x / y);
}

float get_median(float3 rgb) {
    return max(min(rgb.r, rgb.g), min(max(rgb.r, rgb.g), rgb.b));
}

float get_screen_px_range(PS_Input input) {
    float2 unit_range = input.params0.xy;
    float2 screen_tex_size = 1.0 / fwidth(input.tex_coord);

    return max(0.5 * dot(unit_range, screen_tex_size), 1.0);
}

float4 ps_main(PS_Input input) : SV_Target {
    float4 tex_color = input.tex_index > -1 ? sample_tex(input.tex_index, input.tex_coord) : float4(1.0, 1.0, 1.0, 1.0);
    float opacity = 1.0;

    if (input.mode == 1u) {
        float px_range = get_screen_px_range(input);

        float sd = lerp(get_median(tex_color.rgb), tex_color.a, clamp(px_range - 1.0, 0.0, 1.0));
        float screen_px_dist = px_range * (sd - 0.5);

        tex_color = float4(1.0, 1.0, 1.0, 1.0);
        opacity = clamp(screen_px_dist + 0.5, 0.0, 1.0);
    } else if (input.mode == 2u) {
        float2 tex_coord = input.params0.xy;
        float2 extent = input.params0.zw;
        float radius = input.params1.x;

        float2 q = abs(tex_coord * extent) - extent + radius;
        float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
        float aa = fwidth(d) * 0.5;

        opacity = smoothstep(aa, -aa, d);
    } else if (input.mode == 3u) {
        float dist = input.params0.x;
        float dash_length = input.params0.y;

        opacity = dash_length > 0.0 ? step(glsl_mod(dist, dash_length * 2.0), dash_length) : 1.0;
    }

    if (opacity < ALPHA_DISCARD) {
        discard;
    }

    return tex_color * float4(input.color.rgb, input.color.a * opacity);
}
