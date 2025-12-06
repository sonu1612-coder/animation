#version 300 es
precision highp float;

layout(location = 0) in vec2 a_position;

void main() {
    // Fullscreen quad: map [-1,1] to clip space
    gl_Position = vec4(a_position, 0.0, 1.0);
}