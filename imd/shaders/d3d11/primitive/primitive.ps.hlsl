#define EDGE_WIDTH 1.0

struct PS_Input {
    float4 position : SV_Position;
    float4 color : TEXCOORD0;
    float4 wire_color : TEXCOORD1;
    float3 barycentric : TEXCOORD2;
    float3 normal : TEXCOORD3;
    float3 world_position : TEXCOORD4;
    nointerpolation uint shading : TEXCOORD5;
};

cbuffer Constants {
    column_major float4x4 u_view;
    float3 u_light_dir;
    float3 u_light_color;
    float u_ambient_strength;
    float u_diffuse_strength;
    float u_specular_strength;
    float u_specular_shine;
};

float3 get_camera_position(float4x4 view) {
    float3x3 rotation = (float3x3)view;
    float3 translation = float3(view._m03, view._m13, view._m23);

    return -mul(translation, rotation);
}

float4 ps_main(PS_Input input) : SV_Target {
    float4 fill_color;

    if (input.shading != 0u) {
        float3 camera_position = get_camera_position(u_view);

        float3 normal = normalize(input.normal);
        float3 view_dir = normalize(camera_position - input.world_position);
        float3 half_dir = normalize(u_light_dir + view_dir);

        float3 ambient = input.color.rgb * u_light_color * u_ambient_strength;
        float3 diffuse = input.color.rgb * u_light_color * max(dot(normal, u_light_dir), 0.0) * u_diffuse_strength;
        float3 specular = u_light_color * pow(max(dot(normal, half_dir), 0.0), u_specular_shine) * u_specular_strength;

        float3 shaded = pow(ambient + diffuse + specular, float3(1.0 / 2.2, 1.0 / 2.2, 1.0 / 2.2));
        fill_color = float4(shaded, input.color.a);
    } else {
        fill_color = input.color;
    }

    if (input.wire_color.a > 0.0) {
        float3 d = fwidth(input.barycentric) * EDGE_WIDTH;
        float3 f = smoothstep(float3(0.0, 0.0, 0.0), d, input.barycentric);
        float edge = min(min(f.x, f.y), f.z);

        return lerp(float4(input.wire_color.rgb, input.color.a), fill_color, edge);
    }

    return fill_color;
}
