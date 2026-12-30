// The end of a clear day in September, in bands, because the set at home would show it in bands.
shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float h = clamp((w.y + 2.0) / 60.0, 0.0, 1.0); h = floor(h * 26.0) / 26.0; vec3 a = vec3(1.0, 0.66, 0.30); vec3 b = vec3(0.98, 0.78, 0.52); vec3 c = vec3(0.50, 0.62, 0.66);
	ALBEDO = mix(mix(a, b, smoothstep(0.0, 0.28, h)), c, smoothstep(0.25, 0.9, h)) * 0.95;
}
