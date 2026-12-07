extends SceneTree
# Knockdown log (test only): prints the downed fighter's render state every frame while a KO is
# playing, so the frame choice and the facing can be checked without guessing.
#   ~/Godot_v4.3-stable_linux.x86_64 --headless --path ~/dwc --fixed-fps 60 \
#     -s res://tools/knocklog.gd -- demo pid=yassin foe=edgar diff=easy

var g: Node = null
var t := 0.0
var prev := ""

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func _process(dt: float) -> bool:
	t += dt
	var p = g.get("p")
	var e = g.get("e")
	for f in [p, e]:
		if str(f.get("st")) == "ko":
			var air: bool = float(f.get("y")) < 430.0 - 4.0
			var ki := -1
			if air: ki = clampi(int(float(f.get("anim_t")) * 24.0), 0, 4)
			elif float(f.get("kd_t")) >= 0.0 and float(f.get("kd_t")) < 0.083: ki = 5 + clampi(int(float(f.get("kd_t")) * 24.0), 0, 1)
			print("T %6.2f %s ko face=%d y=%6.1f vy=%7.1f anim_t=%.3f kd_t=%.3f posk=%s frame=%d" % [t, str(f.get("cid")), int(f.get("face")), float(f.get("y")), float(f.get("vy")), float(f.get("anim_t")), float(f.get("kd_t")), str(f.get("posk")), ki])
	if t > 120.0:
		return true
	return false
