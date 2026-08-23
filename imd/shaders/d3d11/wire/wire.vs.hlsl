cbuffer Constants {
    column_major float4x4 u_projection;
    column_major float4x4 u_view;
};

Texture2D u_texture : register(t0);

struct VS_Input {
    float3 translation : TEXCOORD0;
    float4 rotation : TEXCOORD1;
    float3 scale : TEXCOORD2;
    float radius : TEXCOORD3;
    uint color : TEXCOORD4;
    uint2 range : TEXCOORD5;
    uint vertex_id : SV_VertexID;
};

struct VS_Output {
    float4 position : SV_Position;
    float4 color : TEXCOORD0;
};

float3 rotate(float3 v, float4 q) {
    return 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v) + v;
}

float4 unpack_color(uint color) {
    return float4(
        (color >> 24) & 0xFFu,
        (color >> 16) & 0xFFu,
        (color >> 8) & 0xFFu,
        color & 0xFFu
    ) / 255.0;
}

float4 fetch_texel(uint texel_index) {
    uint width, height;
    u_texture.GetDimensions(width, height);

    int2 texel_coord = int2(int(texel_index % width), int(texel_index / width));

    return u_texture.Load(int3(texel_coord, 0));
}

VS_Output vs_main(VS_Input input) {
    VS_Output output;

    if (input.vertex_id >= input.range.y) {
        output.position = float4(0.0, 0.0, 0.0, 0.0);
        output.color = float4(0.0, 0.0, 0.0, 0.0);

        return output;
    }

    uint vertex_index = input.range.x + input.vertex_id;
    uint texel_index = vertex_index * 2u;

    float3 anchor = fetch_texel(texel_index + 0u).xyz;
    float3 direction = fetch_texel(texel_index + 1u).xyz;

    float3 local_position = anchor * input.scale + direction * input.radius;
    float3 world_position = rotate(local_position, input.rotation) + input.translation;

    output.position = mul(u_projection, mul(u_view, float4(world_position, 1.0)));
    output.color = unpack_color(input.color);

    return output;
}
