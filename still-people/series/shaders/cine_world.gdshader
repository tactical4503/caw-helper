// The game's static world with real lights and real shadows. Same texture array, tint, vertex snap and emissive flag as shaders/world.gdshader.
shader_type spatial;
render_mode cull_back, ambient_light_disabled, specular_schlick_ggx;
uniform sampler2DArray tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 amb = vec3(0.1);
uniform vec3 amb_up = vec3(0.0);      // extra from the ceiling side
uniform float emit = 1.6;
uniform float sheen = 0.0;            // stepped highlight for lino, enamel, varnish
uniform float jitter = 1.0;
varying flat float layer; varying flat float flag; varying vec3 wn;
void vertex() {
	layer = UV2.x; flag = UV2.y; wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (jitter > 0.0) { float g = 0.0012 * jitter * max(-v.z, 0.6); v.xy = floor(v.xy / g + 0.5) * g; }
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec4 t = texture(tex, vec3(UV, layer)); if (t.a < 0.5) discard;
	ALBEDO = t.rgb * COLOR.rgb; ROUGHNESS = 1.0;
	EMISSION = flag == 1.0 ? ALBEDO * emit : ALBEDO * (amb + amb_up * (0.5 + 0.5 * wn.y));
	if (flag == 1.0) ALBEDO = vec3(0.0);
}
void light() {
	float n = clamp(dot(NORMAL, LIGHT) * 0.86 + 0.14, 0.0, 1.0);
	DIFFUSE_LIGHT += n * ATTENUATION * LIGHT_COLOR / PI;
	if (sheen > 0.0) { float s = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 26.0); SPECULAR_LIGHT += floor(s * 4.0 + 0.5) / 4.0 * sheen * ATTENUATION * LIGHT_COLOR / PI; }
}
