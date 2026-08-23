#version 300 es

precision highp float;

#define EDGE_WIDTH 1.0

in vec4 v_color;
in vec4 v_wire_color;
in vec3 v_barycentric;
in vec3 v_normal;
in vec3 v_world_position;
flat in uint v_shading;

out vec4 o_frag_color;

uniform mat4 u_view;
uniform vec3 u_light_dir;
uniform vec3 u_light_color;
uniform float u_ambient_strength;
uniform float u_diffuse_strength;
uniform float u_specular_strength;
uniform float u_specular_shine;

void main() {
    vec4 fill_color;

    if (v_shading != 0u) {
        vec3 camera_position = inverse(u_view)[3].xyz;

        vec3 normal = normalize(v_normal);
        vec3 view_dir = normalize(camera_position - v_world_position);
        vec3 half_dir = normalize(u_light_dir + view_dir);

        vec3 ambient = v_color.rgb * u_light_color * u_ambient_strength;
        vec3 diffuse = v_color.rgb * u_light_color * max(dot(normal, u_light_dir), 0.0) * u_diffuse_strength;
        vec3 specular = u_light_color * pow(max(dot(normal, half_dir), 0.0), u_specular_shine) * u_specular_strength;

        vec3 shaded = pow(ambient + diffuse + specular, vec3(1.0 / 2.2));
        fill_color = vec4(shaded, v_color.a);
    } else {
        fill_color = v_color;
    }

    if (v_wire_color.a > 0.0) {
        vec3 d = fwidth(v_barycentric) * EDGE_WIDTH;
        vec3 f = smoothstep(vec3(0.0), d, v_barycentric);
        float edge = min(min(f.x, f.y), f.z);

        o_frag_color = mix(vec4(v_wire_color.rgb, v_color.a), fill_color, edge);
    } else {
        o_frag_color = fill_color;
    }
}
