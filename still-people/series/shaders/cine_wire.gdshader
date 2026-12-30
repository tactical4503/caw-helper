// Green insulation: cloth-wrapped rubber, dirty, with a slow current you can only just see.
shader_type spatial;
render_mode cull_back, ambient_light_disabled;
uniform vec3 col : source_color = vec3(0.12, 0.42, 0.17);
uniform vec3 amb = vec3(0.1);
uniform float live = 0.0;
uniform float t = 0.0;
varying float len;
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { len = UV.y; vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); POSITION = PROJECTION_MATRIX * v; }
void fragment() {
	float weave = step(0.5, fract(UV.x * 3.0 + UV.y * 34.0)) * 0.22 + 0.78; float grime = 0.62 + 0.38 * h1(floor(vec2(UV.x * 4.0, UV.y * 18.0)));
	vec3 c = col * weave * grime; float bare = step(0.965, h1(vec2(floor(UV.y * 7.0), COLOR.r * 91.0)));
	c = mix(c, vec3(0.42, 0.19, 0.07), bare); if (COLOR.g > 0.5) c = vec3(0.52, 0.40, 0.25) * (0.7 + 0.3 * weave); if (COLOR.b > 0.5) c = vec3(0.62, 0.27, 0.10); c *= COLOR.g > 0.5 ? 1.0 : 0.8 + 0.4 * COLOR.r; ALBEDO = c;
	float p = smoothstep(0.80, 1.0, sin(UV.y * 5.0 - t * 5.5 + COLOR.r * 40.0) * 0.5 + 0.5);
	EMISSION = c * amb + vec3(0.10, 0.75, 0.22) * live * (p * 0.22 + bare * (0.35 + 0.65 * p));
}
void light() {
	float n = clamp(dot(NORMAL, LIGHT) * 0.8 + 0.2, 0.0, 1.0); DIFFUSE_LIGHT += n * ATTENUATION * LIGHT_COLOR / PI;
	float s = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 30.0); SPECULAR_LIGHT += floor(s * 3.0 + 0.5) / 3.0 * 0.28 * ATTENUATION * LIGHT_COLOR / PI;
}
