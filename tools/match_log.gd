extends SceneTree
# Test harness (read-only): runs the demo CPU match and logs every state change.
# godot --headless --path . --fixed-fps 60 -s res://tools/match_log.gd -- demo pid=yassin foe=edgar diff=normal
var g: Node = null
var t := 0.0
var frames := 0
var prev := {}

func _initialize() -> void:
	var scn: PackedScene = load("res://main.tscn")
	g = scn.instantiate()
	root.add_child(g)
	print("LOG start")

func _process(dt: float) -> bool:
	t += dt
	frames += 1
	if g == null:
		return false
	var p = g.get("p")
	var e = g.get("e")
	if p == null or e == null:
		return false
	var scene := str(g.get("scene"))
	var state := str(g.get("state"))
	var cur := {
		"scene": scene,
		"state": state,
		"pst": str(p.get("st")),
		"est": str(e.get("st")),
		"pmv": str(p.get("mv")),
		"emv": str(e.get("mv")),
		"php": int(p.get("hp")),
		"ehp": int(e.get("hp")),
		"pw": int(p.get("wins")),
		"ew": int(e.get("wins")),
		"mo": bool(g.get("match_over")),
	}
	if scene != prev.get("scene", ""):
		print("T %6.2f SCENE %s" % [t, scene])
	if state != prev.get("state", ""):
		print("T %6.2f STATE %s" % [t, state])
	if cur.pst != prev.get("pst", ""):
		print("T %6.2f P1 stance %s -> %s  mv=%s hp=%d" % [t, prev.get("pst", "-"), cur.pst, cur.pmv, cur.php])
	if cur.est != prev.get("est", ""):
		print("T %6.2f P2 stance %s -> %s  mv=%s hp=%d" % [t, prev.get("est", "-"), cur.est, cur.emv, cur.ehp])
	if cur.pmv != prev.get("pmv", "") and cur.pmv != "{}":
		print("T %6.2f P1 move %s" % [t, cur.pmv])
	if cur.emv != prev.get("emv", "") and cur.emv != "{}":
		print("T %6.2f P2 move %s" % [t, cur.emv])
	if cur.php != prev.get("php", -1) or cur.ehp != prev.get("ehp", -1):
		print("T %6.2f HP p1=%d p2=%d" % [t, cur.php, cur.ehp])
	if cur.mo and not prev.get("mo", false):
		print("T %6.2f MATCH OVER wins p1=%d p2=%d" % [t, cur.pw, cur.ew])
		print("LOG end frames=%d t=%.2f" % [frames, t])
		return true
	prev = cur
	if frames > 20000:
		print("LOG timeout frames=%d t=%.2f" % [frames, t])
		return true
	return false
