extends SceneTree
var g: Node = null
var t := 0.0
var n := 0
var prev_state := ""
var prev_msg := ""
func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
func _process(dt: float) -> bool:
	t += dt; n += 1
	var scene := str(g.get("scene"))
	var state := str(g.get("state"))
	var msg := str(g.get("msg"))
	var p = g.get("p")
	var e = g.get("e")
	if scene == "fight" and (state != prev_state or msg != prev_msg):
		print("T %6.2f state=%s msg=%s over_t=%.2f round_t=%.1f php=%d ehp=%d pst=%s est=%s mo=%s" % [t, state, msg, float(g.get("over_t")), float(g.get("round_t")), int(p.get("hp")), int(e.get("hp")), str(p.get("st")), str(e.get("st")), str(g.get("match_over"))])
		prev_state = state; prev_msg = msg
	# every 6th frame during over/intro around transitions
	if scene == "fight" and (state == "over" or state == "intro") and n % 6 == 0:
		print("F %6.2f state=%s round_t=%.1f php=%d ehp=%d ptrail=%d etrail=%d pst=%s est=%s over_t=%.2f" % [t, state, float(g.get("round_t")), int(p.get("hp")), int(e.get("hp")), int(p.get("trail")), int(e.get("trail")), str(p.get("st")), str(e.get("st")), float(g.get("over_t"))])
	if bool(g.get("match_over")) and state == "over" and float(g.get("over_t")) > 3.0:
		print("END at t=%.2f" % t)
		return true
	if t > 240.0:
		print("TIMEOUT")
		return true
	return false
