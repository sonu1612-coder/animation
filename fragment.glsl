#version 300 es
precision highp float;

out vec4 outColor;

uniform vec2 u_resolution;
uniform float u_time;

// Hash and noise helpers
float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

// Rotates a 2D vector
mat2 rot(float a) {
    float s = sin(a), c = cos(a);
    return mat2(c, -s, s, c);
}

// Palette helper
vec3 palette(float t) {
    vec3 a = vec3(0.6, 0.5, 0.4);
    vec3 b = vec3(0.4, 0.3, 0.2);
    vec3 c = vec3(1.0, 1.7, 2.0);
    vec3 d = vec3(0.2, 0.45, 0.6);
    return a + b * cos(6.28318 * (c * t + d));
}

void main() {
    vec2 uv = (gl_FragCoord.xy / u_resolution) * 2.0 - 1.0;
    uv.x *= u_resolution.x / u_resolution.y;

    // Flow field
    float t = u_time * 0.25;
    vec2 p = uv;
    p *= rot(t * 0.8);
    float n = 0.0;
    float scale = 1.0;

    // Layered FBM
    for (int i = 0; i < 6; i++) {
        n += noise(p * scale + t * 2.0) / scale;
        scale *= 2.0;
        p *= rot(0.5 + 0.3 * float(i));
    }

    // Blob distance field
    float r = length(uv * rot(sin(t) * 0.7 + 0.3)) + 0.15 * sin(3.0 * uv.x + t) + 0.15 * cos(3.0 * uv.y - t);
    float mask = smoothstep(0.9, 0.3, r + 0.25 * n);

    // Glow
    float glow = 0.025 / (r * r + 0.06);
    glow += 0.6 * smoothstep(0.8, 0.2, r);

    // Color play
    vec3 base = palette(n * 0.7 + t * 0.15);
    vec3 col = base * (0.6 + 0.4 * sin(5.0 * n + t)) + glow * vec3(1.2, 0.7, 0.3);

    // Vignette for punch
    float vig = smoothstep(1.4, 0.4, length(uv));
    col *= mix(0.85, 1.2, vig) * mask;

    outColor = vec4(col, 1.0);
}