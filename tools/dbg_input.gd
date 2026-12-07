extends SceneTree
var g: Node = null
var t := 0.0
var n := 0
func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
func key(kc: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = kc; ev.physical_keycode = kc; ev.pressed = pressed
	Input.parse_input_event(ev)
func _process(dt: float) -> bool:
	t += dt; n += 1
	if g == null: return false
	if n == 30:
		key(KEY_D, true)
	if n == 32:
		var p = g.get("p")
		print("DBG scene=%s state=%s demo=%s paused=%s" % [str(g.get("scene")), str(g.get("state")), str(g.get("demo")), str(g.get("paused"))])
		print("DBG is_key_pressed D=", Input.is_key_pressed(KEY_D), " physical=", Input.is_physical_key_pressed(KEY_D))
		print("DBG p.st=", str(p.get("st")), " p.inp=", str(p.get("inp")))
	if n == 34:
		var p2 = g.get("p")
		print("DBG later p.st=", str(p2.get("st")), " p.inp=", str(p2.get("inp")), " x=", str(p2.get("x")))
		return true
	return false
