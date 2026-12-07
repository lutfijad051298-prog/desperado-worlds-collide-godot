extends SceneTree
var g: Node = null
var t := 0.0
var phase := "boot"
var ms := 0
var gap := 0.0
var held: Array = []
var blocks := 0
var hits := 0
var attacks := 0
var was := false
var hp0 := 0.0

func _initialize() -> void:
	g = load("res://main.tscn").instantiate()
	root.add_child(g)

func key(kc: int, p: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = kc
	ev.physical_keycode = kc
	ev.pressed = p
	Input.parse_input_event(ev)

func press(kc: int) -> void:
	if not held.has(kc):
		held.append(kc)
		key(kc, true)

func _process(dt: float) -> bool:
	t += dt
	var scene := str(g.get("scene"))
	var state := str(g.get("state"))
	var p = g.get("p")
	var e = g.get("e")
	if phase == "boot":
		if scene == "title": phase = "menu"
		elif t > 8.0: print("GUARD FAIL no title"); return true
		return false
	if phase == "menu":
		gap += dt
		if ms == 0 and gap > 0.4:
			press(KEY_DOWN); gap = 0.0; ms = 1
		elif ms == 1 and gap > 0.15:
			held.clear(); press(KEY_ENTER); gap = 0.0; ms = 2
		elif ms == 2 and gap > 0.2:
			held.clear(); gap = 0.0
			if scene == "select": phase = "sel"
			else: ms = 0
		return false
	if phase == "sel":
		gap += dt
		if gap > 0.5:
			held.clear(); press(KEY_ENTER); gap = 0.0; phase = "stg"
		return false
	if phase == "stg":
		gap += dt
		if gap > 0.6:
			held.clear(); press(KEY_ENTER); gap = 0.0; phase = "wait"
		return false
	if phase == "wait":
		if scene == "fight" and state == "fight":
			phase = "hold"; hp0 = float(p.get("hp"))
		elif t > 60.0: print("GUARD FAIL no fight"); return true
		return false
	if phase == "hold":
		press(KEY_A)
		press(KEY_LEFT)
		var st := str(p.get("st"))
		if st == "block": blocks += 1
		if st == "hit": hits += 1
		var emv := str(e.get("mv"))
		var atk := emv != "{}" and emv != ""
		if atk and not was: attacks += 1
		was = atk
		if t > 22.0:
			print("GUARD blocks=%d hitframes=%d attacks=%d hp %.0f -> %.0f" % [blocks, hits, attacks, hp0, float(p.get("hp"))])
			return true
		return false
	return false
