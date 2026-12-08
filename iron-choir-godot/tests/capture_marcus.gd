extends SceneTree
## Renders Marcus in a set of held poses from two angles into a contact
## sheet, for checking the model and the sword path by eye.
##   godot --path . -s tests/capture_marcus.gd -- out.png

const POSES := [
	["idle", "", 0.0],
	["light1 wind", "light1", 9.0],
	["light1 hit", "light1", 15.0],
	["light3 slam", "light3", 22.0],
	["heavy wind", "heavy_charge", 22.0],
	["roll", "roll", 9.0],
	["guard", "guard", 0.0],
	["run", "run", 0.0],
]

var marcus: Marcus
var rig: MarcusRig
var cam: Camera3D
var frames := 0
var shots: Array[Image] = []
var index := 0
var view := 0


func _initialize() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.09, 0.08, 0.12)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.45, 0.42, 0.55)
	env.environment.ambient_light_energy = 0.6
	env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 140, 0)
	sun.light_energy = 1.6
	sun.light_color = Color(1.0, 0.86, 0.7)
	sun.shadow_enabled = true
	world.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-15, -30, 0)
	rim.light_energy = 0.8
	rim.light_color = Color(0.6, 0.7, 1.0)
	world.add_child(rim)
	var floor_body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	(col.shape as BoxShape3D).size = Vector3(20, 1, 20)
	col.position.y = -0.5
	floor_body.add_child(col)
	Kit.instance(floor_body, Kit.box(Vector3(20, 1, 20)), Kit.stone(), Transform3D(Basis(), Vector3(0, -0.5, 0)))
	world.add_child(floor_body)
	marcus = Marcus.new()
	world.add_child(marcus)
	marcus.input_enabled = false
	marcus.set_physics_process(false)
	rig = MarcusRig.new(marcus)
	marcus.add_child(rig)
	cam = Camera3D.new()
	cam.fov = 40.0
	world.add_child(cam)


func _set_pose() -> void:
	var p: Array = POSES[index]
	marcus.set_physics_process(false)
	marcus.position = Vector3.ZERO
	marcus.velocity = Vector3.ZERO
	marcus.state = Marcus.State.GROUND
	marcus.guarding = false
	marcus.guard_t = 0.0
	marcus.speed = 0.0
	marcus.sprinting = false
	match p[1]:
		"":
			pass
		"guard":
			marcus.guarding = true
			marcus.guard_t = 10.0
		"run":
			marcus.speed = 6.0
		_:
			marcus.start(p[1])
			marcus.act_f = p[2]
	var angle := deg_to_rad(35.0 if view == 0 else 160.0)
	cam.position = Vector3(sin(angle) * 4.2, 1.35, cos(angle) * 4.2)
	cam.look_at(Vector3(0, 1.0, 0))


func _process(_delta: float) -> bool:
	if frames == 0:
		_set_pose()
	frames += 1
	if POSES[index][1] == "run":
		# Move the body so the rig sees speed and advances its gait; the
		# camera follows.
		marcus.position.z += 6.0 / 60.0
		cam.position.z += 6.0 / 60.0
	if frames == 40:
		var img := root.get_viewport().get_texture().get_image()
		img.resize(480, 360)
		shots.append(img)
		frames = 0
		view += 1
		if view > 1:
			view = 0
			index += 1
		if index >= POSES.size():
			_save()
			return true
	return false


func _save() -> void:
	var cols := 4
	var rows := int(ceil(shots.size() / float(cols)))
	var sheet := Image.create(480 * cols, 360 * rows, false, Image.FORMAT_RGBA8)
	for i in shots.size():
		sheet.blit_rect(shots[i].convert_to(Image.FORMAT_RGBA8) if false else shots[i], Rect2i(0, 0, 480, 360), Vector2i((i % cols) * 480, (i / cols) * 360))
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://marcus.png"
	sheet.save_png(out)
	print("saved ", out)
