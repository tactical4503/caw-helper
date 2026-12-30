// A door viewer. The street behind it is a real place, bent the way a cheap lens bends it.
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D view : source_color, filter_nearest;
varying vec3 lp; varying vec3 ld;
void vertex() { lp = VERTEX; ld = VERTEX - (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; }
void fragment() {
	vec2 d = ld.xy / max(abs(ld.z), 0.0005); float r = length(d); vec2 n = d / max(r, 0.0001); float e = length(lp.xy) / 0.0145;
	float q = 0.62 * r + 1.15 * r * r * r; vec2 uv = 0.5 + vec2(-n.x, -n.y) * min(q, 1.4) * 0.29; uv.x = 1.0 - uv.x;
	vec3 c = texture(view, uv).rgb; c.r = texture(view, 0.5 + (uv - 0.5) * 1.012).r; ALBEDO = c * smoothstep(1.0, 0.72, e);
}
