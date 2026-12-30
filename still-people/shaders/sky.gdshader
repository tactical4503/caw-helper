shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, depth_draw_never;
uniform sampler2D a : source_color, filter_nearest, repeat_enable; uniform sampler2D b : source_color, filter_nearest, repeat_enable; uniform float k = 0.0;
global uniform vec4 sp_fog;
// below the horizon it is the colour of ground in haze, so a hairline between two floors never shines
varying float h; void vertex() { h = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y - CAMERA_POSITION_WORLD.y; }
void fragment() { vec2 u = vec2(UV.x * 2.0, UV.y); ALBEDO = mix(texture(a, u).rgb, texture(b, u).rgb, k); if (h < -3.0) ALBEDO = mix(ALBEDO, sp_fog.rgb * 0.45, clamp((-h - 3.0) / 14.0, 0.0, 1.0)); }
