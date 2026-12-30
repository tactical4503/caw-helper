class_name Street78
extends Node3D
## Linden Court from the step of number nine, late afternoon. Looking out is +z.
var man: Actor3; var hose := Wires.new(); var water := Wires.new()
func _init() -> void:
	House9.piece(self, func(k: Kit) -> void:
		k.grid(Vector3(-40, -.45, 0), Vector3(80, 0, 0), Vector3(0, 0, 9), Vector3.UP, "lawn", Color("#c8c890"), .35, 3); k.grid(Vector3(-.7, -.44, 1.2), Vector3(1.4, 0, 0), Vector3(0, 0, 8), Vector3.UP, "sidewalk", Color("#d0c0a8"), .7, 1); k.block(Vector3(0, -.2, .75), Vector3(1.7, .4, 1.3), "concrete", Color("#c8b8a0"), .6, false)
		k.grid(Vector3(-40, -.44, 9), Vector3(80, 0, 0), Vector3(0, 0, 1.6), Vector3.UP, "sidewalk", Color("#d8c8b0"), .5, 3); k.grid(Vector3(-40, -.5, 10.6), Vector3(80, 0, 0), Vector3(0, 0, 7), Vector3.UP, "asphalt", Color("#b8a8a0"), .3, 3); k.grid(Vector3(-40, -.44, 17.6), Vector3(80, 0, 0), Vector3(0, 0, 1.6), Vector3.UP, "sidewalk", Color("#d8c8b0"), .5, 3); k.grid(Vector3(-40, -.45, 19.2), Vector3(80, 0, 0), Vector3(0, 0, 30), Vector3.UP, "lawn", Color("#c8c890"), .35, 4)
		for h: Array in [[-14.5, "siding_ochre", "#e8d0a0"], [0.5, "siding_cream", "#e8dcc0"], [15.5, "siding_blue", "#c8d0d0"]]:
			var x: float = h[0]; k.shell(x - 5, x + 5, 25, 32, -.45, 2.6, h[1], Color(h[2]), .5, []); k.gable(x - 5, x + 5, 25, 32, 2.6, 2.2, "shingle", Color("#a08878"), h[1], Color(h[2]), .6)
			for w: float in [-3.2, 2.6]: k.panel(Vector3(x + w, .6, 24.86), 1.7, 1.25, 0, "win_lit" if w > 0 else "win_dark", Color("#f0d8b0")); 
			k.panel(Vector3(x - .4, -.4, 24.86), .95, 2.1, 0, "door_green", Color("#e0c8b0")); k.block(Vector3(x - .4, -.38, 24.3), Vector3(1.8, .16, 1.1), "concrete", Color("#c8b8a0"), .5, false)
		k.prop("car", Vector3(5.6, -.5, 12.3), 90, {col = false}); k.prop("tree", Vector3(-6.4, -.45, 21.5), 0, {col = false}); k.prop("tree", Vector3(9, -.45, 22.5), 70, {col = false}); k.prop("mailbox", Vector3(-1.3, -.45, 18.8), 0, {col = false}); k.prop("power_pole", Vector3(-9.5, -.45, 18.6), 0, {col = false}); k.prop("hedge", Vector3(4.8, -.45, 24.0), 0, {col = false}))
	man = Actor3.new(Person.new("dale")); man.position = Vector3(1.5, -.45, 17.9); add_child(man); add_child(hose); add_child(water); for w: Wires in [hose, water]: var q := Wires.Rope.new(); q.fray = false; q.rad = .016 if w == hose else .022; w.R.append(q)
	water.mat.set_shader_parameter("col", Color("#d8e4e8")); water.mat.set_shader_parameter("amb", Vector3(.7, .7, .75)); hose.mat.set_shader_parameter("col", Color("#2a7a38"))
func act(t: float) -> void: # he waters one patch and does not look away
	var s := .03 * sin(t * 2.1); var g := man.position; var n := Vector3(-.10 + s, .95, -.40)
	man.pose({hips = man.J[0] + Vector3(0, -.01, 0), chest = Vector3(3, 0, 0), head = Vector3(2, 6, 0), hand_r = {p = Vector3(.10 + s, .98, -.24), f = Vector3(-.2, -.1, -1), n = Vector3(-1, 0, 0), fist = "grip"}, hand_l = {p = Vector3(-.28, .84, -.05), f = Vector3(0, -.8, -1), n = Vector3(1, 0, 0), fist = "grip"}})
	var P := PackedVector3Array(); var Q := PackedVector3Array(); for i in 14: var u := i / 13.0; P.append(g + n + Vector3(-.2 * u + .02 * sin(t * 9 + i), .55 * u - 1.5 * u * u, -1.5 * u))
	for i in 18: var u := i / 17.0; Q.append(g + n.lerp(Vector3(1.9, .03, 1.6), u) + Vector3(.25 * sin(u * 7), -sin(u * PI) * .42, 0))
	water.R[0].p = P; hose.R[0].p = Q; water.draw(); hose.draw()
