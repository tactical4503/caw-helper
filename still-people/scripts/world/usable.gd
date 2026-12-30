class_name Usable
extends Node3D
## Anything Kit can put hands on. One verb, one honest result.
var text: Variant = "Use"; var act := Callable(); var radius := 1.75; var on := true; var vis: Dyn; var cond := Callable(); var once := false; var minor := false; var major := false; var key := ""
func setup(p: Vector3, label: Variant, fn: Callable, z := "out", mesh := "", o := {}) -> Usable:
	position = p; text = label; act = fn; radius = o.get("r", 1.75); cond = o.get("cond", Callable()); once = o.get("once", false); minor = o.get("minor", false); major = o.get("major", false); key = o.get("key", ""); add_to_group("usable")
	if mesh != "": vis = Dyn.new(mesh, Color(o.get("tint", "#ffffff"))); vis.zone = z; vis.rotation_degrees = Vector3(o.get("pitch", 0.0), o.get("yaw", 0.0), 0); vis.scale = Vector3.ONE * o.get("s", 1.0); vis.position.y = o.get("dy", 0.0); add_child(vis); hides = o.get("hide", false)
	return self
var _h := 0.0; var hides := false
func _ready() -> void: set_process(hides and vis != null)
func _process(d: float) -> void: # only out while there is a reason for it to be
	_h -= d; if _h <= 0: _h = .4; vis.visible = on and cond.call()
func ok() -> bool: return on and is_visible_in_tree() and (not cond.is_valid() or cond.call())
func label() -> String: return text.call() if text is Callable else text
func use() -> void:
	if once: on = false; if vis: vis.visible = false
	act.call()
func focus(x: bool) -> void: if vis: vis.glow(1.0 if x else 0.0)
