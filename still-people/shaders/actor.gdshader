// Characters and hand-held gear. Texture array layers are data: R shade, G second dye, B wear (or sclera), A cutout.
// COLOR = dye 1 + opacity, CUSTOM0 = dye 2 + wear, CUSTOM1 = highlight + effect, CUSTOM2 = pattern layer, power, drift, dirt
// UV2.x = layer, UV2.y = gloss (2.0 marks an eye: CUSTOM1.a is its pupil and surface, CUSTOM2 where the painted iris sits)
// Effects are listed in scripts/character/stuff.gd. All of them are arithmetic: no extra lights, no bloom, no blending.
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
uniform float black = 0.0;
global uniform float sp_jitter;
global uniform vec4 sp_fog;
global uniform float sp_fx;
global uniform float sp_glow;
varying float fogk;
varying flat float layer; varying flat float gloss; varying vec4 c2; varying vec3 lit; varying vec3 wn; varying vec3 wp; varying flat vec4 c3; varying flat vec4 px4; varying flat float op;
vec3 lin(vec3 c) { return c * c * (c * 0.305306 + 0.682171) + c * 0.0125229; }
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	layer = UV2.x; gloss = UV2.y; c2 = CUSTOM0; c3 = CUSTOM1; px4 = CUSTOM2; op = COLOR.a; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
	lit = amb * (1.3 + 0.4 * wn.y) + vec3(0.02);
	for (int i = 0; i < 4; i++) { vec3 d = l_pos[i] - wp; float n = max(dot(wn, normalize(d)) * 0.72 + 0.28, 0.0); lit += l_col[i] * n; }
	// strong colour from one lamp is eased toward white, and nothing is lit past what the picture can hold
	float lm = dot(lit, vec3(0.30, 0.55, 0.15)); lit = mix(lit, vec3(lm), 0.42); float top = max(lit.r, max(lit.g, lit.b)); if (top > 0.85) lit *= (0.85 + (top - 0.85) / (1.0 + (top - 0.85) * 1.6)) / top;
	vec4 v = VIEW_MATRIX * vec4(wp, 1.0); fogk = smoothstep(sp_fog.w * 0.28, sp_fog.w, -v.z);
	if (sp_jitter > 0.0) { float g = 0.0018 * sp_jitter * max(-v.z, 0.6); v.xy = floor(v.xy / g + 0.5) * g; }
	POSITION = PROJECTION_MATRIX * v;
}
bool pupil(int k, vec2 q) { // q: from the middle of the eye, 1.0 = edge of a normal pupil
	float r = length(q), a = atan(q.y, q.x);
	if (k == 1) return r < 1.0;                                             // round
	if (k == 2) return abs(q.x) < 0.42 * (1.0 - q.y * q.y / 4.4) && abs(q.y) < 2.1; // slit
	if (k == 3) return abs(q.y) < 0.5 && abs(q.x) < 1.5;                    // goat
	if (k == 4) return r < 0.75 + 0.75 * cos(a * 4.0);                      // four points
	if (k == 5) return r < 0.95 + 0.5 * cos(a * 5.0 + 1.57);                // star
	if (k == 6) return min(abs(q.x), abs(q.y)) < 0.32 && max(abs(q.x), abs(q.y)) < 1.6; // cross
	if (k == 7) return fract(r * 0.7 - a / 6.2832 ) < 0.42 && r < 2.2;      // spiral
	if (k == 8) { vec2 p = vec2(abs(q.x), -q.y + 0.25); return p.y < sqrt(max(1.0 - (p.x - 0.55) * (p.x - 0.55) * 2.6, 0.0)) * 0.9 + 0.1 && p.y > p.x * 1.15 - 1.5; } // heart
	if (k == 9) return r < 1.7 && r > 0.95;                                 // ring
	if (k == 10) return length(vec2(abs(q.x) - 0.85, q.y)) < 0.62;          // two
	if (k == 11) return r < 0.62 || (q.y > 0.0 && q.y < 1.6 && abs(q.x) < 0.2 + q.y * 0.3); // keyhole
	if (k == 12) return max(abs(q.x), abs(q.y)) < 0.85;                     // square
	if (k == 13) return r < 0.34;                                           // pin
	if (k == 14) return r < 1.95;                                           // blown
	if (k == 15) { float t = floor(a / 2.0944 + 0.5) * 2.0944; return length(q - vec2(cos(t), sin(t)) * 0.9) < 0.5; } // three
	if (k == 16) return abs(q.x) + abs(q.y) < 1.4;                          // diamond
	if (k == 17) return r < 1.2 && length(q - vec2(0.55, -0.2)) > 0.95;     // crescent
	if (k == 18) return fract(q.y * 1.1 + 0.25) < 0.45 && r < 1.8;          // shutters
	if (k == 19) return r < 1.5 && fract(a / 6.2832 * 6.0) < 0.5 && r > 0.3; // aperture
	return false;
}
void fragment() {
	int fx = int(c3.a * 255.0 + 0.5); bool eye = gloss > 1.5; float T = TIME * sp_fx; vec2 uv = UV; float pw = px4.y;
	vec2 px = mod(floor(FRAGCOORD.xy), 4.0); float bayer = fract((px.x * 2.0 + px.y * 3.0 + mod(px.x * px.y, 2.0) * 5.0) / 8.0) + 0.06;
	vec3 e = normalize(CAMERA_POSITION_WORLD - wp), n = normalize(wn); float ne = max(dot(n, e), 0.0);
	if (fx == 7 && !eye) { float b = floor(uv.y * 24.0), t = floor(T * 7.0); uv.x += step(0.72, h1(vec2(b, t))) * (h1(vec2(t, b)) - 0.5) * (0.3 + pw); }
	vec4 t = texture(tex, vec3(uv, layer)); if (t.a < 0.5) discard;
	if (!eye && px4.x > 0.0) t.g = texture(tex, vec3(uv + vec2(0.31, 1.0) * T * px4.z, floor(px4.x * 255.0 + 0.5))).g;
	if (fade > 0.0 && bayer < fade) discard;
	if (ghost.a > 0.0 && bayer < 0.45) discard;
	if (op < 0.99 && !eye && bayer > op + 0.03) discard;
	vec3 d1 = max(lin(COLOR.rgb), vec3(0.016, 0.015, 0.018)), d2 = lin(c2.rgb), hi = lin(c3.rgb);
	vec3 a = mix(d1, d2, t.g) * t.r * (0.35 + 0.65 * t.r) * 1.3 + vec3(0.006) * t.r;
	bool open = eye && (t.b > 0.4 || t.g > 0.6); float self = 0.0;
	if (eye && blink > 0.5 && open) { a = d1 * 0.62; t.b = 0.0; }
	else if (eye && fx > 0) {
		vec2 q = (UV - px4.xy) / max(px4.z, 0.02); if (t.r < 0.25 && length(q) < 0.62) open = true;
		if (open) {
			int k = fx % 32, s = fx / 32; float r = length(q) / (px4.w * 2.5); vec3 w = vec3(0.72, 0.66, 0.56), ir = d2 * (0.75 + 0.35 * step(0.5, fract(atan(q.y, q.x) * 3.2))) * (r > 0.86 ? 0.45 : 1.0);
			if (s == 1) { w = d2; ir = d2; }
			if (s == 2) { ir = mix(d2, vec3(0.6, 0.62, 0.6), 0.72); w *= 0.86; }
			if (s == 5) { float g = h1(floor(UV * 40.0) + floor(T * 11.0)); w = vec3(g * 0.8); ir = mix(d2, vec3(g), 0.5); }
			if (s == 6) { float g = fract(length(q) * 2.6 - 0.1); w = vec3(0.07) + 0.12 * step(0.6, g); ir = d2 * (0.5 + step(0.5, g)); }
			a = r < 1.0 ? ir : w; if (s == 4) a = mix(vec3(0.03), vec3(0.75, 0.8, 0.85), step(0.55, fract(n.y * 1.5 + ne * 1.3 + UV.y))) * mix(vec3(1.0), d2, 0.6);
			if (pupil(k, q / 0.42 / max(op * 2.5, 0.1)) ) { a = hi; if (s == 3) self = 0.0; } else if (s == 3 && r < 1.0) { self = 1.0; a = d2 * 1.5; }
			t.b = s == 4 ? 1.0 : 0.7;
		}
	}
	else if (eye) a = mix(a, vec3(0.72, 0.66, 0.56) * t.r, t.b); else a = mix(a, vec3(0.045, 0.03, 0.02), t.b * c2.a);
	if (!eye && px4.w > 0.0) a = mix(a, vec3(0.06, 0.042, 0.026) * (0.6 + 0.7 * t.r), clamp((vn(uv * 9.0) * 0.6 + vn(uv * 27.0) * 0.4 + px4.w - 0.85) * 5.0, 0.0, 0.92));
	vec3 c = a * lit; float unfog = 0.92; if (!eye) c += (a * 0.7 + vec3(0.012)) * dot(lit, vec3(0.333)) * smoothstep(0.62, 1.0, 1.0 - ne) * (0.35 + 0.45 * max(n.y, 0.0)); // an edge to tell them from the wall
	if (gloss > 0.01) {
		float g = eye ? t.b * 0.6 : gloss;
		for (int i = 0; i < 4; i++) { vec3 h = normalize(normalize(l_pos[i] - wp) + e); float s = pow(max(dot(n, h), 0.0), 10.0 + 40.0 * g); c += l_col[i] * floor(s * 3.0 + 0.5) / 3.0 * g * (0.12 + 0.42 * t.r); }
		c += amb * g * 0.35 * pow(1.0 - ne, 3.0);
	}
	if (self > 0.0) { c = a * (1.0 + 0.2 * sin(T * 3.0)); unfog = 0.5; }
	if (!eye && fx > 0) {
		float L = dot(lit, vec3(0.333)), rim = pow(1.0 - ne, 2.2); vec3 base = mix(d1, d2, t.g); vec3 rf = reflect(-e, n);
		if (fx == 1) { float b = rf.y * 0.5 + 0.5 + 0.05 * sin(rf.x * 8.0) + (t.r - 0.7) * 0.25; vec3 m = b > 0.62 ? mix(base, hi, 0.4) * 1.05 : b > 0.5 ? base * 0.7 : b > 0.44 ? base * 0.05 : base * (0.2 + 0.5 * b); c = m * (0.35 + 0.75 * L) * (0.6 + 0.4 * t.r); }          // polished metal
		else if (fx == 3) { float p = ne * (1.6 + 2.4 * pw) + t.r * 0.5 + uv.y * 0.4; vec3 m = mix(mix(base, hi, 0.5 + 0.5 * cos(p * 6.2832)), d2, 0.5 + 0.5 * sin(p * 6.2832)); c = m * (0.3 + L) * (0.55 + 0.6 * t.r) + hi * rim * 0.3 * L; }                       // oil on water
		else if (fx == 4) { if (bayer > 0.24 + 0.6 * rim + 0.4 * t.g) discard; c = base * lit * 0.6 + hi * (rim * 0.9 + step(0.93, dot(n, normalize(vec3(0.3, 0.8, 0.5) + e))) * 1.4) * (0.3 + L); }                                                              // glass
		else if (fx == 5) { // pure light: a lamp with cloth over it. Bright where it faces you, dim in the folds, a clean line at the edge
			float fold = 0.38 + 0.62 * smoothstep(0.35, 0.95, t.r), face = smoothstep(0.05, 0.85, ne), side = 0.72 + 0.28 * n.y; vec3 deep = base * 0.34, core = mix(base, hi, 0.30 + 0.35 * t.g);
			c = mix(deep, core, face * fold) * side * (0.62 + 0.75 * pw) * (1.0 + 0.04 * sin(T * 5.0 + wp.y * 3.0)); c += hi * step(0.74, 1.0 - ne) * 0.28; c = min(c * sp_glow, vec3(1.05)); unfog = 0.35; }
		else if (fx == 6) { float g = h1(floor(uv * 42.0) + floor(T * 14.0) * 1.7), bar = smoothstep(0.0, 0.12, abs(fract(uv.y * 0.5 - T * 0.23) - 0.5) ); c = mix(d1, d2, step(0.5, g)) * (0.35 + 0.7 * g) * (0.55 + 0.45 * bar) * (0.5 + pw); unfog = 0.6; } // static
		else if (fx == 7) { float b = floor(uv.y * 24.0), q = h1(vec2(b, floor(T * 7.0))); c = q > 0.8 ? hi * (0.4 + pw) : q > 0.68 ? d2 * (0.4 + pw) : c; }                                                                                                      // interference
		else if (fx == 8) { float w = vn(wp.xy * 9.0 + vec2(0.0, -T * 0.7)); if (bayer + w * 0.7 < rim * 1.25) discard; c = d1 * 0.03 + hi * rim * 0.10; }                                                                                                       // shadow
		else if (fx == 9) { float w = vn(vec2(wp.x + wp.z, wp.y) * 7.0 - vec2(0.0, T * 0.9)) * 0.6 + vn(vec2(wp.x - wp.z, wp.y) * 17.0 - vec2(0.0, T * 1.6)) * 0.4; if (w < 0.30 + 0.28 * rim + (bayer - 0.5) * 0.22) discard; c = mix(d1, hi, w * w) * (0.25 + L); } // smoke
		else if (fx == 11) { float p = 0.5 + 0.5 * sin(T * 4.4 - wp.y * 5.0); c = mix(c, hi * (0.35 + L * 0.8) * (0.45 + 0.75 * p * (0.5 + pw)), smoothstep(0.62, 0.86, t.r)); c += d2 * rim * 0.25 * L; }                                                            // something alive
		else if (fx == 12) { vec2 q = floor(uv * 22.0); float s = fract(h1(q) + dot(e, vec3(3.1, 5.3, 2.7)) * 1.4 + rf.x * 0.7); c = base * lit * (0.35 + 0.5 * t.r) + mix(base, hi, 0.6) * step(0.86, s) * (0.6 + 1.2 * L) * (0.6 + pw); }                     // sequins
		else if (fx == 13) { float g = px4.x > 0.0 ? t.g : 1.0 - smoothstep(0.35, 0.6, t.r); c += mix(vec3(0.0), hi, g) * (0.4 + 0.95 * pw) * (0.85 + 0.15 * sin(T * 2.3)) * sp_glow; unfog = mix(0.92, 0.5, g); }                                                             // glowing pattern
		else if (fx == 14) { if (bayer > 0.78 + rim) discard; c = base * (lit * 0.55 + vec3(0.25 * L)) + hi * (rim * 0.7 + step(0.9, dot(n, normalize(vec3(0.2, 0.9, 0.3) + e))) * 0.7) * (0.3 + L); }                                                            // jelly
		else if (fx == 15) { vec2 q = floor(FRAGCOORD.xy + vec2(0.5)) + floor(e.xz * 30.0) * 7.0; float s = h1(floor(q / 6.0)); vec2 f = fract(q / 6.0); c = mix(d1, d2, vn(q * 0.04 + 3.0)) * 0.16 + hi * step(0.8, s) * step(length(f - 0.5), 0.3) * (0.6 + 0.6 * sin(T * 2.0 + s * 90.0)) * (0.6 + pw) + d2 * rim * 0.35; unfog = 0.6; } // a sky inside
		else if (fx == 16) { float g = 1.0 - smoothstep(0.28, 0.62, t.r); c = c * 0.55 + hi * g * sp_glow * (0.6 + 1.1 * pw) * (0.65 + 0.35 * vn(vec2(T * 1.7, wp.y * 6.0))); unfog = 0.7; }                                                                                // embers
		else if (fx == 17) { float w = sin(uv.x * 25.0 + sin(uv.y * 19.0 + T * 1.7) * 2.0 + T) + sin(uv.y * 23.0 + sin(uv.x * 17.0 - T * 1.3) * 2.0); c = mix(base, d2, 0.5 + 0.25 * w) * lit + hi * step(1.35, w) * (0.25 + L * 0.8); }                            // liquid
		else if (fx == 18) { if (bayer > 0.12 + rim * 1.5) discard; c = d1 * (0.25 + rim * (1.0 + pw)) + hi * pow(rim, 3.0); unfog = 0.4; }                                                                                                                      // spectre
		else if (fx == 19) { float l = fract(wp.y * 55.0 - T * 0.8); if (l < 0.35 || bayer > 0.85) discard; c = mix(d1, hi, rim) * (0.45 + 0.9 * pw) * (0.8 + 0.5 * t.r) * (0.9 + 0.1 * step(0.5, h1(vec2(floor(T * 9.0), 3.0)))); unfog = 0.4; }                    // projection
		else if (fx == 20) { float s = L * (0.7 + 0.6 * t.r), h = fract((FRAGCOORD.x + FRAGCOORD.y) / 5.0); c = s > 0.62 ? base : s > 0.3 ? (h < 0.4 ? d2 * 0.4 : base) : (h < 0.72 ? d2 * 0.3 : base * 0.7); c *= 0.75 + 0.2 * L; }                                 // ink drawing
		else if (fx == 21) { c = base * lit * (0.6 + 0.5 * t.r) + hi * (rim * 0.8 + step(0.8, vn(uv * 26.0)) * 0.35) * (0.25 + L); }                                                                                                                                 // frost
		else if (fx == 22) { c = d1 * 0.02 + hi * step(0.72, rim) * (0.35 + pw); }                                                                                                                                                                                   // the cut-out
		else if (fx == 23) { c = base * (0.25 + 0.75 * t.r) * (0.35 + 0.9 * pw) * (0.45 + 0.75 * ne) + c * 0.35; unfog = 0.55; }                                                                                                                                       // paper lantern
		else if (fx == 24) { float b = fract(uv.x * 0.5 + 0.02 * step(0.5, h1(vec2(floor(uv.y * 30.0), floor(T * 5.0))))) * 7.0; vec3 m = b < 1.0 ? vec3(0.7) : b < 2.0 ? vec3(0.7, 0.65, 0.05) : b < 3.0 ? vec3(0.05, 0.6, 0.65) : b < 4.0 ? vec3(0.05, 0.6, 0.08) : b < 5.0 ? vec3(0.65, 0.05, 0.6) : b < 6.0 ? vec3(0.6, 0.04, 0.05) : vec3(0.05, 0.06, 0.65); c = m * (0.35 + 0.7 * pw) * (0.8 + 0.2 * step(0.4, fract(FRAGCOORD.y / 3.0))); unfog = 0.6; } // test card
	}
	c = mix(c, sp_fog.rgb, fogk * unfog);
	c = mix(c, flash.rgb, flash.a);
	if (ghost.a > 0.0) c = ghost.rgb * (0.35 + c * 1.4 + 0.3 * sin(wp.y * 60.0));
	ALBEDO = black > 0.5 ? vec3(0.0) : c;
}
