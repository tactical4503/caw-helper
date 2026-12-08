class_name Atmosphere
extends Node3D
## Night, fog and light for the court.
##
## Fog is layered so the city feels enormous while the fight stays readable:
##   foreground  clear: depth fog starts thin near the camera
##   midground   soft haze: exponential fog plus drifting cards around the court
##   background  heavy indigo-violet: denser cards against the distant towers
##   far         silhouettes dissolve into the sky's haze band
## The Compatibility renderer has no volumetric fog, so the depth is built
## from distance fog, height fog, layered cards and the sky gradient.
##
## Palette: deep indigo, charcoal, muted violet, dark burgundy, warm sodium
## amber, pale industrial cyan, and small red warning lights.

enum Quality { LOW, MEDIUM, HIGH }

var env: Environment
var sun: DirectionalLight3D
var lights: Array[Light3D] = []
var fog_cards: Array[MeshInstance3D] = []
var quality: Quality = Quality.MEDIUM

static var _banner_mat: ShaderMaterial
static var _fog_mat_cache: Dictionary = {}

const SKY_SHADER := """
shader_type sky;
uniform vec3 zenith : source_color = vec3(0.025, 0.022, 0.06);
uniform vec3 upper : source_color = vec3(0.07, 0.055, 0.14);
uniform vec3 horizon : source_color = vec3(0.26, 0.17, 0.33);
uniform vec3 city_glow : source_color = vec3(0.5, 0.2, 0.22);
uniform vec3 below : source_color = vec3(0.12, 0.08, 0.17);

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; }
	return v;
}
void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	vec3 c = mix(horizon, upper, smoothstep(0.0, 0.25, h));
	c = mix(c, zenith, smoothstep(0.25, 0.8, h));
	// Warm light pollution from the city below the horizon line.
	float glow = exp(-abs(h - 0.02) * 14.0);
	c += city_glow * glow * 0.55;
	// Slow, heavy cloud deck lit from beneath.
	if (h > 0.0) {
		vec2 uv = d.xz / (h + 0.12) * 1.6 + vec2(TIME * 0.004, TIME * 0.002);
		float n = fbm(uv);
		float cloud = smoothstep(0.45, 0.85, n) * smoothstep(0.0, 0.18, h) * (1.0 - smoothstep(0.55, 0.95, h));
		vec3 lit = mix(horizon * 0.9, city_glow * 0.6 + upper, 0.5);
		c = mix(c, lit, cloud * 0.55);
	} else {
		c = mix(c, below, smoothstep(0.0, -0.2, h));
	}
	COLOR = c;
}
"""

const FOG_CARD_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(0.32, 0.24, 0.46, 1.0);
uniform float alpha = 0.35;
uniform float speed = 0.006;
uniform float near_fade = 18.0;
varying float view_dist;
void vertex() {
	view_dist = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}
void fragment() {
	vec2 uv = UV;
	float a = texture(tex, uv + vec2(TIME * speed, 0.0)).a * 0.6 + texture(tex, uv * 0.7 + vec2(-TIME * speed * 0.6, 0.13)).a * 0.6;
	// Fade out the whole edge so the card never shows its rectangle.
	float edge = smoothstep(0.0, 0.2, uv.x) * smoothstep(1.0, 0.8, uv.x) * smoothstep(0.0, 0.3, uv.y) * smoothstep(1.0, 0.7, uv.y);
	float near = smoothstep(near_fade * 0.4, near_fade, view_dist);
	ALBEDO = tint.rgb;
	ALPHA = clamp(a * edge, 0.0, 1.0) * alpha * near;
}
"""

const BANNER_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform float sway = 0.18;
void vertex() {
	float hang = 1.0 - UV.y;
	hang = 1.0 - hang;
	float w = UV.y * UV.y;
	float phase = (MODEL_MATRIX[3].x + MODEL_MATRIX[3].z) * 0.37;
	VERTEX.z += sin(TIME * 1.3 + phase + UV.y * 3.0) * sway * w + sin(TIME * 2.9 + phase * 2.0 + UV.x * 4.0) * 0.03 * w;
	VERTEX.x += sin(TIME * 0.9 + phase) * 0.05 * w;
}
void fragment() {
	vec4 c = texture(albedo_tex, UV);
	if (c.a < 0.5) { discard; }
	ALBEDO = c.rgb;
	NORMAL_MAP = texture(normal_tex, UV * vec2(1.0, 2.0)).rgb;
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
}
"""


static func banner_material() -> ShaderMaterial:
	if _banner_mat == null:
		var sh := Shader.new()
		sh.code = BANNER_SHADER
		_banner_mat = ShaderMaterial.new()
		_banner_mat.shader = sh
		_banner_mat.set_shader_parameter("albedo_tex", Kit.tex("banner.png"))
		_banner_mat.set_shader_parameter("normal_tex", Kit.tex("banner_normal.png"))
	return _banner_mat


static func fog_material(tint: Color, alpha: float, near_fade: float) -> ShaderMaterial:
	var key := "%s_%s_%s" % [tint.to_html(), alpha, near_fade]
	if _fog_mat_cache.has(key):
		return _fog_mat_cache[key]
	var sh := Shader.new()
	sh.code = FOG_CARD_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tex", Kit.tex("fog_card.png"))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("alpha", alpha)
	m.set_shader_parameter("near_fade", near_fade)
	m.render_priority = -1
	_fog_mat_cache[key] = m
	return m


func setup(court: Court, q: Quality) -> void:
	quality = q
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky_sh := Shader.new()
	sky_sh.code = SKY_SHADER
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = sky_sh
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34, 0.31, 0.44)
	env.ambient_light_energy = 0.5
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.15
	env.tonemap_white = 6.0
	env.glow_enabled = q != Quality.LOW
	env.glow_intensity = 0.55
	env.glow_strength = 0.9
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.17, 0.13, 0.25)
	env.fog_light_energy = 1.0
	env.fog_density = 0.019
	env.fog_sky_affect = 0.35
	env.fog_height = -4.0
	env.fog_height_density = 0.06
	env.fog_aerial_perspective = 0.25
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.94
	we.environment = env
	add_child(we)

	# Moonlight from the north: rims the characters seen from the usual
	# camera position and throws long shadows toward the player.
	sun = DirectionalLight3D.new()
	sun.light_color = Color(0.6, 0.67, 0.95)
	sun.light_energy = 0.5
	sun.light_specular = 0.45
	sun.shadow_enabled = q != Quality.LOW
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.2
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 45.0 if q == Quality.HIGH else 32.0
	sun.light_angular_distance = 0.5
	add_child(sun)
	sun.look_at_from_position(Vector3.ZERO, Vector3(-0.35, -0.62, 0.7), Vector3.UP)

	# Warm city bounce from the south, behind the usual camera: no shadows,
	# just enough that faces and coats read against the dark when seen from
	# behind the shoulder or in the HUD portrait.
	var bounce := DirectionalLight3D.new()
	bounce.light_color = Color(1.0, 0.62, 0.48)
	bounce.light_energy = 0.32
	bounce.light_specular = 0.2
	bounce.shadow_enabled = false
	add_child(bounce)
	bounce.look_at_from_position(Vector3.ZERO, Vector3(0.25, -0.25, -1.0), Vector3.UP)

	# Sodium lamps. The two last ones are the Face's uplights.
	var n := court.lamps.size()
	for i in n:
		var p: Vector3 = court.lamps[i]
		if i >= n - 2:
			var spot := SpotLight3D.new()
			spot.light_color = Color(1.0, 0.64, 0.32)
			spot.light_energy = 9.0
			spot.spot_range = 30.0
			spot.spot_angle = 26.0
			spot.spot_attenuation = 0.6
			add_child(spot)
			spot.look_at_from_position(p, p + Vector3(0, 12.0, -2.5), Vector3.FORWARD)
			lights.append(spot)
			continue
		var omni := OmniLight3D.new()
		omni.position = p
		omni.light_color = Color(1.0, 0.6, 0.29)
		omni.light_energy = 2.8
		omni.omni_range = 12.0
		omni.omni_attenuation = 1.3
		omni.light_specular = 0.8
		omni.distance_fade_enabled = true
		omni.distance_fade_begin = 50.0
		omni.distance_fade_length = 15.0
		add_child(omni)
		lights.append(omni)
	# Pale industrial cyan over the east gantry and the terrace service doors.
	for p in [Vector3(22.0, 7.5, -6.0), Vector3(0.0, 9.0, -30.0)]:
		var c := OmniLight3D.new()
		c.position = p
		c.light_color = Color(0.55, 0.8, 1.0)
		c.light_energy = 1.2
		c.omni_range = 11.0
		add_child(c)
		lights.append(c)
	# A low burgundy wash on the plaza from the south (city glow bouncing up).
	var wash := SpotLight3D.new()
	wash.light_color = Color(0.75, 0.25, 0.3)
	wash.light_energy = 2.2
	wash.spot_range = 45.0
	wash.spot_angle = 50.0
	add_child(wash)
	wash.look_at_from_position(Vector3(0, -6, 36), Vector3(0, 4, -10), Vector3.UP)
	lights.append(wash)

	_fog_layers()


func _card(center: Vector3, size: Vector2, yaw: float, tint: Color, alpha: float, near_fade: float, flat := false) -> void:
	var q := QuadMesh.new()
	q.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = fog_material(tint, alpha, near_fade)
	var b := Basis(Vector3.UP, yaw)
	if flat:
		b = b * Basis(Vector3.RIGHT, -PI / 2.0)
	mi.transform = Transform3D(b, center)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	fog_cards.append(mi)


func _fog_layers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var violet := Color(0.3, 0.22, 0.44)
	var deep := Color(0.2, 0.15, 0.33)
	var warm := Color(0.42, 0.24, 0.3)
	# Midground haze around the court.
	var count := 10 if quality != Quality.LOW else 6
	for i in count:
		var a := TAU * i / count + rng.randf_range(-0.2, 0.2)
		var r := rng.randf_range(38.0, 50.0)
		var c := Vector3(sin(a) * r, rng.randf_range(4.0, 12.0), cos(a) * r - 6.0)
		_card(c, Vector2(rng.randf_range(34.0, 50.0), rng.randf_range(10.0, 16.0)), a + PI, violet, 0.28, 22.0)
	# Background: heavy banks between the court and the far towers.
	for i in count + 4:
		var a := TAU * i / (count + 4) + rng.randf_range(-0.15, 0.15)
		var r := rng.randf_range(54.0, 60.0)  # just inside the first ring of towers
		var c := Vector3(sin(a) * r, rng.randf_range(8.0, 30.0), cos(a) * r)
		_card(c, Vector2(rng.randf_range(70.0, 100.0), rng.randf_range(24.0, 40.0)), a + PI, deep, 0.45, 40.0)
	for i in 8:
		var a := TAU * i / 8.0 + 0.3
		var r := rng.randf_range(140.0, 170.0)
		var c := Vector3(sin(a) * r, rng.randf_range(20.0, 60.0), cos(a) * r)
		_card(c, Vector2(160.0, 60.0), a + PI, deep, 0.55, 60.0)
	# The sea of mist the city stands in, below the plaza's edge.
	_card(Vector3(0, -14.0, 70.0), Vector2(260.0, 120.0), 0.0, warm, 0.5, 30.0, true)
	_card(Vector3(0, -24.0, 40.0), Vector2(260.0, 160.0), 0.0, deep, 0.6, 30.0, true)
	# A thin ground mist drifting through the plaza edges (never at the centre).
	for p in [Vector3(-21, 1.2, 12), Vector3(21, 1.2, 8), Vector3(0, 1.5, 27)]:
		_card(p, Vector2(14.0, 3.0), 0.0 if absf(p.x) < 1.0 else PI / 2.0, violet, 0.18, 10.0)
