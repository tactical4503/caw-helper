// Moving props and doors: same art as the world, one light sample per object.
shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2DArray tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 dl = vec3(0.4);
uniform float glow = 0.0;
global uniform float sp_jitter;
global uniform vec4 sp_fog;
varying flat float layer; varying flat float flag; varying float sh; varying float fogk;
void vertex() {
	layer = UV2.x; flag = UV2.y; vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL); sh = 0.72 + 0.2 * n.y + 0.14 * n.x + 0.08 * n.z;
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); fogk = smoothstep(sp_fog.w * 0.28, sp_fog.w, -v.z);
	if (sp_jitter > 0.0) { float g = 0.0022 * sp_jitter * max(-v.z, 0.6); v.xy = floor(v.xy / g + 0.5) * g; }
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec4 t = texture(tex, vec3(UV, layer)); if (t.a < 0.5) discard;
	vec3 c = t.rgb * COLOR.rgb * (flag == 1.0 ? vec3(1.6) : dl * sh);
	c = mix(c, sp_fog.rgb, fogk * 0.92); c += glow * vec3(0.25, 0.12, 0.03) * (0.6 + 0.4 * sin(TIME * 5.0));
	ALBEDO = c;
}
