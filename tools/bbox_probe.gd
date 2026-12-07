extends SceneTree
# Art measurement probe (test only): draws one fighter on an empty frame through the real draw
# path and prints the solid-pixel bounding box of each pose, so a size change is checked by
# number instead of by eye. The fighter's shadow (alpha 0.35) is ignored by the 0.9 threshold.
#   xvfb-run -a -s "-screen 0 1280x720x24" ~/Godot_v4.3-stable_linux.x86_64 --path ~/dwc \
#     -s res://tools/bbox_probe.gd -- probe pid=yassin

var g: Node = null
var vp: SubViewport = null

func _initialize() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(960, 540)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	g = load("res://main.tscn").instantiate()
	vp.add_child(g)
	_run.call_deferred()

func _bbox() -> Array:
	var img := vp.get_texture().get_image()
	if img.is_compressed(): img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width(); var h := img.get_height()
	var d := img.get_data()
	var top := -1; var bot := -1
	for y in h:
		var row := y * w * 4
		var hit := false
		for x in w:
			if d[row + x * 4 + 3] >= 230:
				hit = true; break
		if hit:
			if top < 0: top = y
			bot = y
	return [top, bot]

func _shot(label: String, f, st: String, extra := {}) -> void:
	f.st = st
	f.mv = {}
	f.flash = 0.0
	for k in extra.keys(): f.set(k, extra[k])
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	var b := _bbox()
	print("%-12s st=%-8s t=%.2f top=%3d bottom=%3d height=%3d" % [label, st, f.t, b[0], b[1], b[1] - b[0] + 1])

func _run() -> void:
	await process_frame
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.set("scene", "fight")
	g.set("state", "fight")
	var p = g.get("p")
	var e = g.get("e")
	e.x = 9000.0
	p.cid = "yassin"
	p.x = 480.0; p.y = 430.0; p.face = 1
	print("--- yassin at 960x540, FLOOR=430, x=480 ---")
	for i in 14:
		await _shot("idle f%d" % i, p, "idle", {"anim_t": i * 0.0834, "t": 0.0})
	for i in 6:
		await _shot("kick f%d" % i, p, "kick", {"anim_t": 0.0, "t": -0.1})
	await _shot("hit late", p, "hit", {"t": 0.20})
	await _shot("hit early", p, "hit", {"t": 0.05})
	await _shot("grabbed", p, "grabbed", {"t": 0.05})
	await _shot("block", p, "block", {"t": 0.0})
	quit()
