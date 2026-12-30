// The side of a toaster. It shows the room it is standing in, bent, the wrong way round.
shader_type spatial;
render_mode unshaded;
uniform sampler2D view : source_color, filter_nearest;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; vec2 q = p; q.x = p.x * (0.62 + 0.42 * p.x * p.x); q.y = p.y * (0.80 + 0.22 * p.y * p.y);
	vec2 uv = q * 0.5 + 0.5; uv.x = 1.0 - uv.x; vec3 c = texture(view, uv).rgb; float g = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(vec3(g), c, 0.72) * vec3(0.95, 0.96, 0.92) + 0.018; c *= 1.0 - 0.55 * smoothstep(0.72, 1.0, abs(p.x)); c += 0.10 * smoothstep(0.80, 0.86, p.y * -1.0) * smoothstep(1.0, 0.9, -p.y); ALBEDO = c;
}
