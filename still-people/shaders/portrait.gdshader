// Photocopied record photograph: a tint, a dot screen and toner dropouts. Used only on portraits, never on faces in the world.
shader_type canvas_item;
uniform vec4 plate : source_color = vec4(0.15, 0.12, 0.2, 1.0); uniform vec4 light : source_color = vec4(0.92, 0.89, 0.8, 1.0); uniform float tone = 0.55; uniform float dots = 1.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec4 c = texture(TEXTURE, UV); vec2 px = UV / TEXTURE_PIXEL_SIZE; vec3 bg = mix(plate.rgb * 0.55, plate.rgb * 1.25, 1.0 - UV.y);
	vec3 k = mix(bg, c.rgb, c.a); float g = dot(k, vec3(0.3, 0.55, 0.15)); vec3 duo = mix(vec3(0.05, 0.04, 0.07), light.rgb, clamp(g * 1.25, 0.0, 1.0)); k = mix(k, duo, tone * c.a);
	vec2 r = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707)) * px / 3.2; float d = length(fract(r) - 0.5); k *= mix(1.0, smoothstep(0.62, 0.3, d * (1.4 - g)) * 0.35 + 0.72, dots);
	k += (h(floor(px)) - 0.5) * 0.05; float line = step(0.985, h(vec2(floor(px.y / 2.0), 3.0))); k = mix(k, light.rgb, line * 0.18); COLOR = vec4(k, 1.0);
}
