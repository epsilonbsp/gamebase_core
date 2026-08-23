#version 300 es

precision highp float;

in vec4 v_color;

out vec4 o_frag_color;

void main() {
    if (v_color.a <= 0.0) {
        discard;
    }

    o_frag_color = v_color;
}
