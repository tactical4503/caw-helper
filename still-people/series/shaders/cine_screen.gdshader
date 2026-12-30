// The game's own screen pass (shaders/screen.gdshader), with the clock handed in so every render of a frame is identical.
shader_type canvas_item;
uniform float seed = 0.0; uniform float vignette = 0.62; uniform float gain = 1.0; uniform float black = 0.0; uniform float grain = 0.018;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + seed) * 43758.5453); }
void fragment() {
	vec2 sz = 1.0 / TEXTURE_PIXEL_SIZE; vec2 p = floor(UV * sz); vec3 c = texture(TEXTURE, UV).rgb; vec3 top = vec3(0.0); vec3 mid = vec3(0.0);
	// one lone bright pixel is a crack between two walls, not a thing in the room
	for (int i = 0; i < 9; i++) { if (i == 4) continue; vec3 n = texture(TEXTURE, UV + vec2(float(i % 3 - 1), float(i / 3 - 1)) * TEXTURE_PIXEL_SIZE).rgb; top = max(top, n); mid += n / 8.0; }
	if (dot(c - top, vec3(0.34)) > 0.05) c = mid; c *= gain; c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.90); c = pow(c, vec3(0.92)) * 1.04; c += (h(p) - 0.5) * grain;
	float m = mod(p.x, 2.0) * 2.0 + mod(p.y, 2.0) * 3.0; m = (mod(m, 4.0) + 0.5) / 4.0 - 0.5; c = floor(c * 40.0 + 0.5 + m) / 40.0;
	vec2 q = UV - 0.5; c *= 1.0 - vignette * smoothstep(0.25, 0.75, length(q * vec2(1.1, 1.0))); COLOR = vec4(c * (1.0 - black), 1.0);
}
