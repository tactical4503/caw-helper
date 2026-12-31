// Static world. Light is baked per vertex into CUSTOM0, surfaces live in one texture array -> one draw call per room.
// UV2.x = texture layer, UV2.y = 0 lit / 1 emissive / 2 wet floor
shader_type spatial;
render_mode unshaded, cull_back;
uniform sampler2DArray tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec3 wl_pos[8];
uniform vec3 wl_col[8];
uniform int wl_n = 0;
uniform float wet = 1.0;
uniform float vanish = 0.0; // metres at which small things have thinned out to nothing
global uniform float sp_jitter;
global uniform vec4 sp_fog;
global uniform float sp_glow;
varying float fogk;
varying float gone;
varying flat float layer;
varying flat float flag;
varying vec3 wpos;
varying vec3 light;
void vertex() {
	layer = UV2.x; flag = UV2.y; light = CUSTOM0.rgb;
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); fogk = smoothstep(sp_fog.w * 0.28, sp_fog.w, -v.z);
	if (sp_jitter > 0.0) { float g = 0.0022 * sp_jitter * max(-v.z, 0.6); v.xy = floor(v.xy / g + 0.5) * g; }
	gone = vanish > 0.0 ? smoothstep(vanish * 0.82, vanish, -v.z) : 0.0;
	POSITION = PROJECTION_MATRIX * v;
}
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 9573.13); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	if (gone > 0.0) { vec2 p = floor(FRAGCOORD.xy); if (fract(dot(p, vec2(0.5, 0.25)) + fract(p.y * 0.5) * 0.25) + 0.125 < gone) discard; }
	vec4 t = texture(tex, vec3(UV, layer));
	if (t.a < 0.5) discard;
	vec3 base = t.rgb * COLOR.rgb;
	vec3 c = base * (flag == 1.0 ? vec3(1.18 * (0.35 + 0.65 * sp_glow)) : light);
	if (flag == 2.0) {
		float pud = smoothstep(0.42, 0.62, vn(wpos.xz * 0.55) * 0.7 + vn(wpos.xz * 2.3) * 0.3) * wet;
		c *= mix(1.0, 0.5, pud);
		vec2 q = floor(wpos.xz * 14.0) / 14.0; float rip = vn(q * 5.0) * 0.6 + vn(q * 13.0) * 0.4;
		vec3 cam = CAMERA_POSITION_WORLD; vec3 d = normalize(wpos - cam);
		float az = atan(d.x, d.z), el = d.y; vec3 r = vec3(0.0);
		for (int i = 0; i < wl_n; i++) {
			vec3 m = vec3(wl_pos[i].x, 2.0 * wpos.y - wl_pos[i].y, wl_pos[i].z) - cam; float dist = length(m); m /= dist;
			float da = abs(mod(az - atan(m.x, m.z) + 9.42478, 6.28318) - 3.14159); da *= length(d.xz);
			float w = 0.035 + 0.10 * rip * (0.4 + pud); float de = el - m.y; float hh = de < 0.0 ? 0.42 : 0.13;
			r += wl_col[i] * exp(-(da * da) / (w * w)) * exp(-(de * de) / (hh * hh)) * smoothstep(34.0, 8.0, dist);
		}
		float fres = 0.25 + 0.75 * pow(1.0 - clamp(-d.y, 0.0, 1.0), 2.0);
		c += r * fres * (0.22 + 0.95 * pud) * (0.45 + 0.75 * rip);
	}
	if (flag != 1.0) c = mix(c, sp_fog.rgb, fogk * 0.92);
	ALBEDO = c;
}
