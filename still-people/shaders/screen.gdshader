// Upscales the low-resolution world. Interface is drawn separately at full resolution.
shader_type canvas_item;
uniform float dither = 1.0; uniform float vignette = 0.5; uniform vec4 tint = vec4(0.0); uniform float static_amt = 0.0; uniform float gain = 1.0; uniform float channel = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + floor(TIME * 18.0)) * 43758.5453); }
void fragment() {
	vec2 sz = 1.0 / TEXTURE_PIXEL_SIZE; vec2 p = floor(UV * sz); vec3 c = texture(TEXTURE, UV).rgb * gain; c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.86); c = pow(c, vec3(0.9)) * 1.04;
	float m = mod(p.x, 2.0) * 2.0 + mod(p.y, 2.0) * 3.0; m = (mod(m, 4.0) + 0.5) / 4.0 - 0.5;
	if (dither > 0.0) c = floor(c * 40.0 + 0.5 + m * dither) / 40.0;
	vec2 q = UV - 0.5; c *= 1.0 - vignette * smoothstep(0.25, 0.75, length(q * vec2(1.1, 1.0)));
	c = mix(c, vec3(h(p)) * vec3(0.7, 0.8, 0.9), static_amt); c = mix(c, tint.rgb, tint.a); COLOR = vec4(c, 1.0);
}
