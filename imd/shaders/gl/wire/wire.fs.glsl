#version 460

#define AA_WIDTH 1.0

in vec4 v_color;
in float v_width;
in float v_dist;

out vec4 o_frag_color;

void main() {
    float dist = abs(v_dist) * v_width;
    float alpha = 1.0 - smoothstep(v_width * 0.5 - AA_WIDTH, v_width * 0.5, dist);

    if (alpha <= 0.0) {
        discard;
    }

    o_frag_color = vec4(v_color.rgb, v_color.a * alpha);
}
