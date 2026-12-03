extends SceneTree
# headless: godot --headless --path . -s res://tools/test_reader.gd
func _init() -> void:
	var fails := 0
	var fa := AnimReader.load_fighter("_test")
	if fa == null or not fa.has_anim("idle"): print("FAIL: _test fixture did not load"); quit(1); return
	var idle: AnimReader.AnimClip = fa.anims["idle"]
	if idle.frame_at(0.0) != 0 or idle.frame_at(8.0 / 12.0) != 0: print("FAIL: idle loop"); fails += 1
	if idle.frame_by_progress(0.5) != 4 or idle.frame_by_progress(0.9999) != 7: print("FAIL: linear fallback"); fails += 1
	# synthetic attack clip: 10 art frames, phases 2/3/5, timing 0.07/0.07/0.12 (game seconds)
	var c := AnimReader.AnimClip.new()
	c.frames = 10; c.phases = {"startup": 2, "active": 3, "recovery": 5}
	var tm := {"startup": 0.07, "active": 0.07, "recovery": 0.12}
	var tot := 0.26
	var cases := [[0.0, 0], [0.03 / tot, 0], [0.04 / tot, 1], [0.069 / tot, 1], [0.07 / tot, 2], [0.13 / tot, 4], [0.14 / tot, 5], [0.9999, 9]]
	for cs in cases:
		var got := c.frame_by_progress(cs[0], tm)
		if got != cs[1]: print("FAIL: p=%.3f expected %d got %d" % [cs[0], cs[1], got]); fails += 1
	# same game timing, different art count (6 frames, 1/2/3): phase boundaries must not move
	var c2 := AnimReader.AnimClip.new()
	c2.frames = 6; c2.phases = {"startup": 1, "active": 2, "recovery": 3}
	if c2.frame_by_progress(0.069 / tot, tm) != 0 or c2.frame_by_progress(0.07 / tot, tm) != 1 or c2.frame_by_progress(0.14 / tot, tm) != 3: print("FAIL: art count changed phase boundaries"); fails += 1
	# staging idle: 14 frames at 12 FPS, loop closes
	var sf := AnimReader.load_fighter("yassin_staging")
	if sf != null and sf.has_anim("idle"):
		var sc: AnimReader.AnimClip = sf.anims["idle"]
		if sc.frames != 14 or sc.fps != 12.0 or not sc.loop: print("FAIL: staging idle params"); fails += 1
		for k in 30:
			if sc.frame_at(k / 12.0 + 0.001) != k % 14: print("FAIL: staging frame_at tick %d" % k); fails += 1
		if sc.frame_at(14.0 / 12.0 + 0.001) != 0 or sc.frame_at(13.0 / 12.0 + 0.001) != 13: print("FAIL: staging loop closure"); fails += 1
		if sf.game_scale != 0.405 or sf.pivot != Vector2(512, 704): print("FAIL: staging scale/pivot"); fails += 1
	print("test_reader: %s (%d failures)" % ["PASS" if fails == 0 else "FAILED", fails])
	quit(fails)
