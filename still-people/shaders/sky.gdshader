shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, depth_draw_never;
uniform sampler2D a : source_color, filter_nearest, repeat_enable; uniform sampler2D b : source_color, filter_nearest, repeat_enable; uniform float k = 0.0;
void fragment() { vec2 u = vec2(UV.x * 2.0, UV.y); ALBEDO = mix(texture(a, u).rgb, texture(b, u).rgb, k); }
