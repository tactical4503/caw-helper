shader_type spatial;
render_mode unshaded;
// a small bad picture on a tube: grey-blue, soft at the edges, one slow band rolling down it
uniform sampler2D tex : source_color, filter_nearest; uniform float t = 0.0; global uniform float sp_glow;
void fragment() {
	vec3 c = texture(tex, UV).rgb; float g = dot(c, vec3(.35, .5, .15)); float e = smoothstep(.5, .36, abs(UV.x - .5)) * smoothstep(.5, .36, abs(UV.y - .5));
	float roll = .07 * smoothstep(.12, .0, abs(fract(UV.y + t * .11) - .5)); ALBEDO = (mix(vec3(g), c, .25) * vec3(.86, 1.0, 1.12) * 1.5 + .05 + roll) * mix(.45, 1.0, e) * mix(.7, 1.0, sp_glow);
}
