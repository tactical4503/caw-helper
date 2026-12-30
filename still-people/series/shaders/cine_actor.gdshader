// The game's people under real lights. Texture layers are data: R shade, G second dye, B wear (or sclera), A cutout. See shaders/actor.gdshader.
shader_type spatial;
render_mode cull_back, ambient_light_disabled;
uniform sampler2DArray tex : filter_nearest_mipmap, repeat_enable;
uniform vec3 amb = vec3(0.1);
uniform vec3 rim_col = vec3(0.0);
uniform float blink = 0.0;
uniform float jitter = 1.0;
varying flat float layer; varying flat float gloss; varying vec4 c2; varying vec3 wn; varying flat vec4 px4;
vec3 lin(vec3 c) { return c * c * (c * 0.305306 + 0.682171) + c * 0.0125229; }
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	layer = UV2.x; gloss = UV2.y; c2 = CUSTOM0; px4 = CUSTOM2; wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (jitter > 0.0) { float g = 0.0010 * jitter * max(-v.z, 0.5); v.xy = floor(v.xy / g + 0.5) * g; }
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	bool eye = gloss > 1.5; vec4 t = texture(tex, vec3(UV, layer)); if (t.a < 0.5) discard;
	if (!eye && px4.x > 0.0) t.g = texture(tex, vec3(UV, floor(px4.x * 255.0 + 0.5))).g;
	vec3 d1 = mix(lin(COLOR.rgb), COLOR.rgb * 0.62, 0.42), d2 = mix(lin(c2.rgb), c2.rgb * 0.62, 0.42); // as the game's own lamps do: keep the hue, never crush a channel
	vec3 a = mix(d1, d2, t.g) * t.r * (0.35 + 0.65 * t.r) * 1.3 + vec3(0.006) * t.r;
	bool open = eye && (t.b > 0.4 || t.g > 0.6);
	if (eye && blink > 0.5 && open) a = d1 * 0.62;
	else if (eye) a = mix(a, vec3(0.72, 0.66, 0.56) * t.r, t.b); else a = mix(a, vec3(0.045, 0.03, 0.02), t.b * c2.a);
	if (!eye && px4.w > 0.0) a = mix(a, vec3(0.06, 0.042, 0.026) * (0.6 + 0.7 * t.r), clamp((vn(UV * 9.0) * 0.6 + vn(UV * 27.0) * 0.4 + px4.w - 0.85) * 5.0, 0.0, 0.92));
	ALBEDO = a; ROUGHNESS = eye ? 0.2 : 1.0 - gloss * 0.8; METALLIC = 0.0;
	float r = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 2.5);
	EMISSION = a * amb * (0.8 + 0.3 * wn.y) + rim_col * r;
}
void light() {
	float n = clamp(dot(NORMAL, LIGHT) * 0.80 + 0.20, 0.0, 1.0); n = n * n * 0.4 + n * 0.6;
	DIFFUSE_LIGHT += n * ATTENUATION * LIGHT_COLOR / PI;
	float g = 1.0 - ROUGHNESS; if (g > 0.05) { float s = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 8.0 + 46.0 * g); SPECULAR_LIGHT += floor(s * 3.0 + 0.5) / 3.0 * g * 0.55 * ATTENUATION * LIGHT_COLOR / PI; }
}
