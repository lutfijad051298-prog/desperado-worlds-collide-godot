extends SceneTree
# Keyboard path test (read-only): drives P1 through the real input layer.
# Every key is sent as an InputEventKey through Input.parse_input_event, and the
# game reads it with Input.is_key_pressed exactly as a real keyboard would.
# godot --headless --path . --fixed-fps 60 -s res://tools/keyboard_test.gd -- pid=yassin foe=edgar diff=easy
var g: Node = null
var t := 0.0
var phase := "boot"
var step_i := -1
var step_t := 0.0
var gap := 0.0
var held: Array = []
var seen_st := {}
var seen_mv := {}
var hp0 := 0
var results: Array = []
var done := false
var menu_stage := 0
var x0 := 0.0

const STEPS := [
	{"label": "walk_forward", "keys": [KEY_D], "dur": 0.6, "expect_st": "walk"},
	{"label": "walk_backward", "keys": [KEY_A], "dur": 0.6, "expect_st": "walk"},
	{"label": "guard", "keys": [KEY_L], "dur": 0.6, "expect_st": "block"},
	{"label": "light_punch", "keys": [KEY_J], "dur": 0.15, "expect_mv": "light"},
	{"label": "crouch_hold", "keys": [KEY_S], "dur": 0.5, "expect_st": "crouch"},
	{"label": "crouch_light", "keys": [KEY_S, KEY_J], "dur": 0.15, "expect_mv": "clight"},
	{"label": "heavy_kick", "keys": [KEY_K], "dur": 0.15, "expect_mv": "heavy"},
	{"label": "jump", "keys": [KEY_W], "dur": 0.12, "expect_st": "jump"},
]

func _initialize() -> void:
	var scn: PackedScene = load("res://main.tscn")
	g = scn.instantiate()
	root.add_child(g)
	print("KBTEST start")

func key(kc: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = kc
	ev.physical_keycode = kc
	ev.pressed = pressed
	Input.parse_input_event(ev)

func press(kc: int) -> void:
	if not held.has(kc):
		held.append(kc)
		key(kc, true)

func release_all() -> void:
	for kc in held:
		key(kc, false)
	held.clear()

func _process(dt: float) -> bool:
	t += dt
	if g == null:
		return false
	var scene := str(g.get("scene"))
	var state := str(g.get("state"))
	var p = g.get("p")
	if p == null:
		return false
	if phase == "boot":
		if scene == "title":
			phase = "menu"
		elif t > 6.0:
			print("KBTEST FAIL no title")
			return true
		return false
	if phase == "menu":
		if menu_stage == 0:
			gap += dt
			if gap > 0.4:
				press(KEY_DOWN); gap = 0.0; menu_stage = 1
		elif menu_stage == 1:
			gap += dt
			if gap > 0.15:
				release_all(); press(KEY_ENTER); gap = 0.0; menu_stage = 2
		elif menu_stage == 2:
			gap += dt
			if gap > 0.2:
				release_all()
				if scene == "select":
					phase = "select"
				else:
					menu_stage = 0
		return false
	if phase == "select":
		gap += dt
		if gap > 0.5:
			release_all(); press(KEY_ENTER); gap = 0.0; phase = "stage"
		return false
	if phase == "stage":
		gap += dt
		if gap > 0.6:
			release_all(); press(KEY_ENTER); gap = 0.0; phase = "wait_fight"
		return false
	if phase == "wait_fight":
		if scene == "fight" and state == "fight":
			phase = "run"; step_i = 0; step_t = 0.0; gap = 0.0
			hp0 = int(p.get("hp"))
			g.set("e_src", "kb2")
			print("KBTEST fight reached at t=%.2f, opponent set to passive kb2" % t)
		elif t > 60.0:
			print("KBTEST FAIL never reached fight (scene=%s state=%s)" % [scene, state])
			return true
		return false
	if phase == "run":
		if step_i >= STEPS.size():
			finish()
			return true
		var s: Dictionary = STEPS[step_i]
		if step_t == 0.0 and gap == 0.0:
			x0 = float(p.get("x"))
			if s.label == "walk_backward":
				var pp = g.get("p")
				g.get("e").set("x", float(pp.get("x")) + 150.0)   # test only: opponent close (inside guard range), so retreat is measured at close range
			for kc in s.keys: press(kc)
			seen_st.clear(); seen_mv.clear()
			print("KBTEST input %s keys=%s" % [s.label, str(s.keys)])
		step_t += dt
		var st := str(p.get("st"))
		var mv := str(p.get("mv"))
		var mvname := ""
		if mv.find("\"name\": \"") >= 0:
			var a := mv.find("\"name\": \"") + 9
			var b := mv.find("\"", a)
			mvname = mv.substr(a, b - a)
		seen_st[st] = true
		if mvname != "": seen_mv[mvname] = true
		if step_t >= float(s.dur):
			release_all()
			gap += dt
			if gap > 0.9:
				var ok := false
				var got := ""
				if s.has("expect_st"):
					ok = seen_st.has(s.expect_st); got = "st=" + str(seen_st.keys())
				else:
					ok = seen_mv.has(s.expect_mv); got = "mv=" + str(seen_mv.keys())
				results.append("%s %s (%s)" % ["PASS" if ok else "FAIL", s.label, got])
				print("KBTEST result %s %s  %s  dx=%.1f" % ["PASS" if ok else "FAIL", s.label, got, float(p.get("x")) - x0])
				step_i += 1; step_t = 0.0; gap = 0.0
		return false
	return false

func finish() -> void:
	var pass_n := 0
	for r in results:
		if r.begins_with("PASS"): pass_n += 1
	print("KBTEST summary %d/%d passed" % [pass_n, results.size()])
	for r in results: print("KBTEST line ", r)
	print("KBTEST end")
