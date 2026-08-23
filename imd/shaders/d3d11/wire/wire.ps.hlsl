struct PS_Input {
    float4 position : SV_Position;
    float4 color : TEXCOORD0;
};

float4 ps_main(PS_Input input) : SV_Target {
    if (input.color.a <= 0.0) {
        discard;
    }

    return input.color;
}
