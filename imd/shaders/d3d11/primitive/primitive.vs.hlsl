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
    uint wire_color : TEXCOORD5;
    uint2 range : TEXCOORD6;
    uint shading : TEXCOORD7;
    uint vertex_id : SV_VertexID;
};

struct VS_Output {
    float4 position : SV_Position;
    float4 color : TEXCOORD0;
    float4 wire_color : TEXCOORD1;
    float3 barycentric : TEXCOORD2;
    float3 normal : TEXCOORD3;
    float3 world_position : TEXCOORD4;
    nointerpolation uint shading : TEXCOORD5;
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

    uint index = texel_index;
    int2 texel_coord = int2(int(index % width), int(index / width));

    return u_texture.Load(int3(texel_coord, 0));
}

VS_Output vs_main(VS_Input input) {
    VS_Output output;

    if (input.vertex_id >= input.range.y) {
        output.position = float4(0.0, 0.0, 0.0, 0.0);
        output.color = float4(0.0, 0.0, 0.0, 0.0);
        output.wire_color = float4(0.0, 0.0, 0.0, 0.0);
        output.barycentric = float3(0.0, 0.0, 0.0);
        output.normal = float3(0.0, 0.0, 0.0);
        output.world_position = float3(0.0, 0.0, 0.0);
        output.shading = 0u;

        return output;
    }

    uint vertex_index = input.range.x + input.vertex_id;
    uint texel_index = vertex_index * 4u;

    float3 anchor = fetch_texel(texel_index + 0u).xyz;
    float3 direction = fetch_texel(texel_index + 1u).xyz;
    float3 normal = fetch_texel(texel_index + 2u).xyz;
    float3 barycentric = fetch_texel(texel_index + 3u).xyz;

    float3 local_position = anchor * input.scale + direction * input.radius;
    float3 world_position = rotate(local_position, input.rotation) + input.translation;

    output.position = mul(u_projection, mul(u_view, float4(world_position, 1.0)));
    output.color = unpack_color(input.color);
    output.wire_color = unpack_color(input.wire_color);
    output.barycentric = barycentric;
    output.normal = rotate(normal, input.rotation);
    output.world_position = world_position;
    output.shading = input.shading;

    return output;
}
