// Characters and hand-held gear. Texture array layers are data: R shade, G second dye, B wear (or sclera), A cutout.
// COLOR = dye 1, CUSTOM0 = dye 2 + wear, UV2.x = layer, UV2.y = gloss (2.0 marks an eye)
shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2DArray tex : filter_nearest_mipmap, repeat_enable;
uniform vec3 l_pos[4];
uniform vec3 l_col[4];
uniform vec3 amb = vec3(0.35);
uniform float fade = 0.0;
uniform vec4 flash : source_color = vec4(0.0);
uniform float blink = 0.0;
uniform vec4 ghost = vec4(0.0);
global uniform float sp_jitter;
global uniform vec4 sp_fog;
varying float fogk;
varying flat float layer; varying flat float gloss; varying vec4 c2; varying vec3 lit; varying vec3 wn; varying vec3 wp;
vec3 lin(vec3 c) { return c * c * (c * 0.305306 + 0.682171) + c * 0.0125229; }
void vertex() {
	layer = UV2.x; gloss = UV2.y; c2 = CUSTOM0; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	lit = amb * (1.3 + 0.4 * wn.y) + vec3(0.02);
	for (int i = 0; i < 4; i++) { vec3 d = l_pos[i] - wp; float n = max(dot(wn, normalize(d)) * 0.72 + 0.28, 0.0); lit += l_col[i] * n; }
	vec4 v = VIEW_MATRIX * vec4(wp, 1.0); fogk = smoothstep(sp_fog.w * 0.28, sp_fog.w, -v.z);
	if (sp_jitter > 0.0) { float g = 0.0018 * sp_jitter * max(-v.z, 0.6); v.xy = floor(v.xy / g + 0.5) * g; }
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	vec4 t = texture(tex, vec3(UV, layer)); if (t.a < 0.5) discard;
	vec2 px = mod(floor(FRAGCOORD.xy), 4.0); float bayer = fract((px.x * 2.0 + px.y * 3.0 + mod(px.x * px.y, 2.0) * 5.0) / 8.0) + 0.06;
	if (fade > 0.0 && bayer < fade) discard;
	if (ghost.a > 0.0 && bayer < 0.45) discard;
	vec3 a = mix(lin(COLOR.rgb), lin(c2.rgb), t.g) * t.r * (0.35 + 0.65 * t.r) * 1.3 + vec3(0.006) * t.r;
	if (gloss > 1.5 && blink > 0.5 && (t.b > 0.4 || t.g > 0.6)) { a = lin(COLOR.rgb) * 0.62; t.b = 0.0; }
	else if (gloss > 1.5) a = mix(a, vec3(0.72, 0.66, 0.56) * t.r, t.b); else a = mix(a, vec3(0.045, 0.03, 0.02), t.b * c2.a);
	vec3 c = a * lit;
	if (gloss > 0.01) {
		vec3 n = normalize(wn), e = normalize(CAMERA_POSITION_WORLD - wp); float g = gloss > 1.5 ? t.b * 0.6 : gloss;
		for (int i = 0; i < 4; i++) { vec3 h = normalize(normalize(l_pos[i] - wp) + e); float s = pow(max(dot(n, h), 0.0), 10.0 + 40.0 * g); c += l_col[i] * floor(s * 3.0 + 0.5) / 3.0 * g * (0.12 + 0.42 * t.r); }
		c += amb * g * 0.35 * pow(1.0 - max(dot(n, e), 0.0), 3.0);
	}
	c = mix(c, sp_fog.rgb, fogk * 0.92);
	c = mix(c, flash.rgb, flash.a);
	if (ghost.a > 0.0) c = ghost.rgb * (0.35 + c * 1.4 + 0.3 * sin(wp.y * 60.0));
	ALBEDO = c;
}
