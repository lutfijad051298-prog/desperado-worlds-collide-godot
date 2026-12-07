extends SceneTree
# Keyboard-played match (read-only): P1 is driven by real key events through the input layer,
# the opponent is the game AI. Plays until the match is over, logging inputs and state changes.
# godot --path . --write-movie out.avi --fixed-fps 24 -s res://tools/keyboard_play.gd -- pid=yassin foe=edgar diff=easy
var g: Node = null
var t := 0.0
var phase := "boot"
var menu_stage := 0
var gap := 0.0
var held: Array = []
var step_t := 0.0
var ci := 0
var seen := {}
var last := ""

const CYCLE := [
	{"label": "walk_forward", "keys": [KEY_D], "dur": 0.45},
	{"label": "light_punch", "keys": [KEY_J], "dur": 0.12},
	{"label": "heavy_kick", "keys": [KEY_K], "dur": 0.12},
	{"label": "guard", "keys": [KEY_L], "dur": 0.35},
	{"label": "crouch_light", "keys": [KEY_S, KEY_J], "dur": 0.12},
	{"label": "jump", "keys": [KEY_W], "dur": 0.12},
	{"label": "walk_backward", "keys": [KEY_A], "dur": 0.35},
]

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)
	print("PLAY start")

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
	if bool(g.get("match_over")):
		release_all()
		print("PLAY match over t=%.2f wins p1=%d p2=%d" % [t, int(p.get("wins")), int(g.get("e").get("wins"))])
		return true
	if phase == "boot":
		if scene == "title": phase = "menu"
		elif t > 8.0:
			print("PLAY FAIL no title"); return true
		return false
	if phase == "menu":
		gap += dt
		if menu_stage == 0 and gap > 0.4:
			press(KEY_DOWN); gap = 0.0; menu_stage = 1
		elif menu_stage == 1 and gap > 0.15:
			release_all(); press(KEY_ENTER); gap = 0.0; menu_stage = 2
		elif menu_stage == 2 and gap > 0.2:
			release_all(); gap = 0.0
			if scene == "select": phase = "select"
			else: menu_stage = 0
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
			phase = "play"; gap = 0.0; step_t = 0.0
			print("PLAY fight reached t=%.2f" % t)
		elif t > 60.0:
			print("PLAY FAIL never reached fight"); return true
		return false
	if phase == "play":
		if state != "fight":
			release_all()
			gap += dt
			return false
		var s: Dictionary = CYCLE[ci]
		if step_t == 0.0 and gap == 0.0:
			for kc in s.keys: press(kc)
			seen.clear()
			print("PLAY input %s t=%.2f" % [s.label, t])
		step_t += dt
		var st := str(p.get("st"))
		var mv := str(p.get("mv"))
		var mvname := ""
		var a := mv.find("\"name\": \"")
		if a >= 0:
			a += 9
			mvname = mv.substr(a, mv.find("\"", a) - a)
		var sig := st + "|" + mvname
		if sig != last:
			last = sig
			print("PLAY state st=%s mv=%s t=%.2f hp=%d/%d" % [st, mvname, t, int(p.get("hp")), int(g.get("e").get("hp"))])
		if step_t >= float(s.dur):
			release_all()
			gap += dt
			if gap > 0.22:
				step_t = 0.0; gap = 0.0
				ci = (ci + 1) % CYCLE.size()
		return false
	return false
