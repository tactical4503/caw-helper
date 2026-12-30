// The same picture as cine_screen, but it has been through a 1978 camera, a transmitter and somebody's set.
shader_type canvas_item;
uniform float seed = 0.0; uniform float gain = 1.0; uniform float black = 0.0; uniform float snow = 0.0; uniform float tear = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + seed) * 43758.5453); }
void fragment() {
	vec2 sz = 1.0 / TEXTURE_PIXEL_SIZE; vec2 p = floor(UV * sz); vec2 uv = UV; uv.x += (h(vec2(3.0, floor(p.y / 3.0))) - 0.5) * tear * 0.09 + sin(UV.y * 3.0 + seed) * tear * 0.02;
	vec3 c = texture(TEXTURE, uv).rgb; vec3 a = texture(TEXTURE, uv + vec2(TEXTURE_PIXEL_SIZE.x * 2.0, 0.0)).rgb; vec3 b = texture(TEXTURE, uv - vec2(TEXTURE_PIXEL_SIZE.x * 2.0, 0.0)).rgb;
	float y = dot(c, vec3(0.3, 0.59, 0.11)); vec3 m3 = (a + b + c) / 3.0; c = y + (m3 - dot(m3, vec3(0.3, 0.59, 0.11))) * 0.92; c += (c - m3) * 0.35; // colour smears sideways, brightness does not
	c = pow(max(c * gain, 0.0), vec3(0.94)); c *= 0.93 + 0.07 * step(1.0, mod(p.y, 2.0)); c += (h(p) - 0.5) * 0.045; c = mix(c, vec3(h(p + 9.0)), snow);
	float m = mod(p.x, 2.0) * 2.0 + mod(p.y, 2.0) * 3.0; m = (mod(m, 4.0) + 0.5) / 4.0 - 0.5; c = floor(c * 40.0 + 0.5 + m) / 40.0; vec2 q = UV - 0.5; c *= 1.0 - 0.45 * smoothstep(0.3, 0.78, length(q)); COLOR = vec4(c * (1.0 - black), 1.0);
}
