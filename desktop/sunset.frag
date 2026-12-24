#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D source;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 accent;
};

void main() {
    vec4 pixel = texture(source, qt_TexCoord0);
    // The landscape is neutral. Only the golden light has excess red and green.
    float light = max(0.0, min(pixel.r - pixel.b, (pixel.g - pixel.b) * 1.65));
    vec3 tint = accent.rgb / max(max(accent.r, accent.g), max(0.1, accent.b));
    vec3 sunset = vec3(pixel.r - light) + light * tint;
    float amount = smoothstep(0.003, 0.035, light);
    fragColor = vec4(mix(pixel.rgb, sunset, amount), pixel.a) * qt_Opacity;
}
