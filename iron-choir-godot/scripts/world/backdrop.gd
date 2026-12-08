class_name Backdrop
extends Node3D
## The city beyond the court: rings of towers stepping back into the fog,
## gothic crowns and spires, elevated roads curving through the haze, and
## vertical signs. Nothing here is reachable; it is merged into a handful of
## meshes and never casts shadows.

var batch := Batcher.new()


func build(quality: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2002
	var facade := Kit.facade("facade_far")
	# Dimmer windows than the court's own facades so distance fog can swallow them.
	facade.emission_energy_multiplier = 0.8
	var dark := Kit.mat("backdrop_dark", Color(0.05, 0.045, 0.06), 0.9)
	var crown := Kit.dark_concrete()
	var red := Kit.emissive("red", Color(1.0, 0.12, 0.08), 4.0)
	var amber := Kit.emissive("amber", Color(1.0, 0.62, 0.28), 3.2)
	var rings := [[62.0, 95.0, 26], [100.0, 150.0, 30], [160.0, 240.0, 28]]
	if quality == 0:
		rings = [[62.0, 95.0, 18], [100.0, 150.0, 20], [160.0, 240.0, 16]]
	for ring in rings:
		var r0: float = ring[0]
		var r1: float = ring[1]
		var count: int = ring[2]
		for i in count:
			var a := TAU * (i + rng.randf_range(-0.3, 0.3)) / count
			var r := rng.randf_range(r0, r1)
			var p := Vector3(sin(a) * r, 0.0, cos(a) * r - 10.0)
			# The city falls away to the south: towers there start far below.
			var base_y := -60.0 if p.z > 20.0 else -10.0
			var h := rng.randf_range(40.0, 120.0) * (1.0 + (r - 60.0) / 200.0)
			if p.z > 20.0:
				h += 30.0
			var w := rng.randf_range(10.0, 22.0)
			var d := rng.randf_range(10.0, 22.0)
			var yaw := a + rng.randf_range(-0.2, 0.2)
			_tower(p, base_y, h, w, d, yaw, rng, facade, crown, dark, red, amber)
	# Elevated roads: long arcs of deck on tall legs, ringing the district.
	_highway(110.0, 28.0, deg_to_rad(-70.0), deg_to_rad(80.0), dark, amber)
	_highway(70.0, 34.0, deg_to_rad(150.0), deg_to_rad(250.0), dark, amber)
	_highway(150.0, 20.0, deg_to_rad(100.0), deg_to_rad(200.0), dark, amber)
	for mi in batch.commit(self, "city"):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A few signs hung on the nearest towers.
	_sign("下層送信広場", Vector3(-48.0, 30.0, -60.0), 0.6, 3.0)
	_sign("夜間監視中", Vector3(52.0, 26.0, -40.0), -0.9, 2.6)
	_sign("無線塔", Vector3(58.0, 34.0, 20.0), -1.6, 3.0)


func _tower(p: Vector3, base_y: float, h: float, w: float, d: float, yaw: float, rng: RandomNumberGenerator, facade: Material, crown: Material, dark: Material, red: Material, amber: Material) -> void:
	var b := Basis(Vector3.UP, yaw)
	var y := base_y
	var tiers := rng.randi_range(1, 3)
	var tw := w
	var td := d
	for t in tiers:
		var th := h / tiers * (1.0 if t < tiers - 1 else 1.15)
		batch.add(Kit.box(Vector3(tw, th, td)), Transform3D(b, p + Vector3.UP * (y + th * 0.5)), facade)
		y += th
		# A cornice at each setback.
		batch.add(Kit.box(Vector3(tw + 1.2, 1.2, td + 1.2)), Transform3D(b, p + Vector3.UP * (y + 0.6)), crown)
		y += 1.2
		tw *= rng.randf_range(0.62, 0.82)
		td *= rng.randf_range(0.62, 0.82)
	var style := rng.randi_range(0, 3)
	match style:
		0:
			# Gothic spire.
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = minf(tw, td) * 0.7
			cone.height = h * 0.35
			cone.radial_segments = 4
			batch.add(cone, Transform3D(b * Basis(Vector3.UP, PI / 4.0), p + Vector3.UP * (y + cone.height * 0.5)), dark)
			batch.add(Kit.box(Vector3(0.6, 0.6, 0.6)), Transform3D(b, p + Vector3.UP * (y + cone.height + 0.3)), red)
		1:
			# Pinnacles at the corners.
			for sx in [-0.5, 0.5]:
				for sz in [-0.5, 0.5]:
					var c := CylinderMesh.new()
					c.top_radius = 0.0
					c.bottom_radius = 1.0
					c.height = 9.0
					c.radial_segments = 4
					batch.add(c, Transform3D(b, p + b * Vector3(sx * tw, y + 4.5, sz * td)), dark)
		2:
			# Antenna and a lamp crown.
			batch.add(Kit.box(Vector3(0.5, 18.0, 0.5)), Transform3D(b, p + Vector3.UP * (y + 9.0)), dark)
			batch.add(Kit.box(Vector3(0.5, 0.5, 0.5)), Transform3D(b, p + Vector3.UP * (y + 18.2)), red)
			batch.add(Kit.box(Vector3(tw * 0.9, 0.4, 0.4)), Transform3D(b, p + b * Vector3(0, y + 0.5, td * 0.5)), amber)
		_:
			batch.add(Kit.box(Vector3(tw * 0.5, 5.0, td * 0.5)), Transform3D(b, p + Vector3.UP * (y + 2.5)), crown)


func _highway(radius: float, height: float, a0: float, a1: float, dark: Material, amber: Material) -> void:
	var segs := int((a1 - a0) * radius / 12.0)
	for i in segs:
		var a := lerpf(a0, a1, (i + 0.5) / segs)
		var len := (a1 - a0) * radius / segs + 0.4
		var p := Vector3(sin(a) * radius, height, cos(a) * radius)
		var b := Basis(Vector3.UP, a + PI / 2.0)
		batch.add(Kit.box(Vector3(len, 1.6, 12.0)), Transform3D(b, p), dark)
		batch.add(Kit.box(Vector3(len, 1.2, 0.4)), Transform3D(b, p + b * Vector3(0, 1.2, 5.9)), dark)
		batch.add(Kit.box(Vector3(len, 1.2, 0.4)), Transform3D(b, p + b * Vector3(0, 1.2, -5.9)), dark)
		batch.add(Kit.box(Vector3(0.5, 0.25, 0.25)), Transform3D(b, p + b * Vector3(0, -0.9, 5.0)), amber)
		if i % 3 == 0:
			batch.add(Kit.box(Vector3(2.6, height + 70.0, 2.6)), Transform3D(b, p - Vector3.UP * ((height + 70.0) * 0.5 + 0.8)), dark)


func _sign(text: String, at: Vector3, yaw: float, size: float) -> void:
	var l := Label3D.new()
	l.text = "\n".join(text.split(""))
	l.font = load("res://assets/fonts/NotoSerifJP-Bold-subset.otf")
	l.font_size = 128
	l.pixel_size = size / 128.0
	l.modulate = Color(2.6, 0.45, 0.35)
	l.shaded = false
	l.line_spacing = -16.0
	l.transform = Transform3D(Basis(Vector3.UP, yaw), at)
	add_child(l)
