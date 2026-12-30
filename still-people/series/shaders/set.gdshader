// A television in the next room: whatever it is showing, or nothing.
shader_type spatial;
render_mode unshaded;
uniform sampler2D view : source_color, filter_nearest; uniform float snow = 0.0; uniform float tear = 0.0; uniform float seed = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + seed) * 43758.5453); }
void fragment() {
	vec2 uv = UV; uv.x += (h(vec2(1.0, floor(uv.y * 40.0))) - 0.5) * tear * 0.4; uv.y = fract(uv.y + tear * 0.3); vec3 c = texture(view, uv).rgb * 1.3; float n = h(floor(UV * vec2(72.0, 54.0)));
	c = mix(c, vec3(0.10, 0.20, 0.52) + n * vec3(0.32, 0.42, 0.62), snow); vec2 q = UV - 0.5; ALBEDO = c * (1.0 - 1.1 * dot(q, q)) * smoothstep(0.5, 0.47, max(abs(q.x), abs(q.y)));
}
