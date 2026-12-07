extends SceneTree
# Knockdown montage (test only): renders Edgar's knockdown frames through the real draw path,
# plus the plain ko pose for the handover check.
#   xvfb-run -a -s "-screen 0 1280x720x24" ~/Godot_v4.3-stable_linux.x86_64 --path ~/dwc \
#     -s res://tools/knock_montage.gd -- probe pid=edgar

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

func _shot(name: String, f, st: String, extra := {}) -> void:
	f.st = st
	f.mv = {}
	f.flash = 0.0
	for k in extra.keys(): f.set(k, extra[k])
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("/tmp/knock_%s.png" % name)

func _run() -> void:
	await process_frame
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.set("scene", "fight")
	g.set("state", "fight")
	var p = g.get("p")
	var e = g.get("e")
	p.x = 9000.0
	e.cid = "edgar"
	e.x = 480.0
	e.face = 1
	# airborne: frames 0-4 are picked from anim_t while the body is off the floor
	for i in 5:
		await _shot("air%d" % i, e, "ko", {"y": 400.0, "anim_t": i / 24.0 + 0.001, "kd_t": -1.0, "posk": ""})
	# on the floor: frames 5-7 come from the landing timer
	await _shot("land5", e, "ko", {"y": 430.0, "anim_t": 9.0, "kd_t": 0.001, "posk": ""})
	await _shot("land6", e, "ko", {"y": 430.0, "anim_t": 9.0, "kd_t": 0.045, "posk": ""})
	await _shot("handover", e, "ko", {"y": 430.0, "anim_t": 9.0, "kd_t": 0.200, "posk": ""})
	# the plain ko pose the engine drew before, and what the get-up starts from
	await _shot("koref", e, "ko", {"y": 430.0, "anim_t": 9.0, "kd_t": -1.0, "posk": "ko"})
	quit()
