#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 tint;
    float strength;
    vec2 texel;
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 px = texel;
    vec3 color = texture(source, uv).rgb * 0.4;
    color += texture(source, uv + vec2(px.x, 0.0)).rgb * 0.15;
    color += texture(source, uv - vec2(px.x, 0.0)).rgb * 0.15;
    color += texture(source, uv + vec2(0.0, px.y)).rgb * 0.15;
    color += texture(source, uv - vec2(0.0, px.y)).rgb * 0.15;
    vec2 d = uv - 0.5;
    float vignette = 1.0 - dot(d, d) * 1.1;
    color = mix(color, tint.rgb, strength) * vignette;
    fragColor = vec4(color, 1.0) * qt_Opacity;
}
