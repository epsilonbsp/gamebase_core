cbuffer Constants {
    column_major float4x4 u_projection;
    column_major float4x4 u_view;
};

struct VS_Input {
    uint mode : TEXCOORD0;
    float3 position : TEXCOORD1;
    float2 tex_coord : TEXCOORD2;
    int tex_index : TEXCOORD3;
    uint color : TEXCOORD4;
    float4 params0 : TEXCOORD5;
    float4 params1 : TEXCOORD6;
};

struct VS_Output {
    float4 position : SV_Position;
    nointerpolation uint mode : TEXCOORD0;
    float2 tex_coord : TEXCOORD1;
    nointerpolation int tex_index : TEXCOORD2;
    float4 color : TEXCOORD3;
    float4 params0 : TEXCOORD4;
    float4 params1 : TEXCOORD5;
};

float4 unpack_color(uint color) {
    return float4(
        (color >> 24) & 0xFFu,
        (color >> 16) & 0xFFu,
        (color >> 8) & 0xFFu,
        color & 0xFFu
    ) / 255.0;
}

VS_Output vs_main(VS_Input input) {
    VS_Output output;

    output.position = mul(u_projection, mul(u_view, float4(input.position, 1.0)));
    output.mode = input.mode;
    output.tex_coord = input.tex_coord;
    output.tex_index = input.tex_index;
    output.color = unpack_color(input.color);
    output.params0 = input.params0;
    output.params1 = input.params1;

    return output;
}
