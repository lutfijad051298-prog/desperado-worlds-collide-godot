extends SceneTree
# Pose montage (test only): renders single fighter poses on an empty frame through the real draw
# path and saves one PNG per pose, so facing and orientation can be checked directly.
#   xvfb-run -a -s "-screen 0 1280x720x24" ~/Godot_v4.3-stable_linux.x86_64 --path ~/dwc \
#     -s res://tools/pose_montage.gd -- probe pid=edgar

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
	vp.get_texture().get_image().save_png("/tmp/pose_%s.png" % name)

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
	e.x = 480.0; e.y = 430.0
	for fc in [1, -1]:
		e.face = fc
		await _shot("idle_f%s" % str(fc).replace("-", "m"), e, "idle", {"anim_t": 0.0})
		await _shot("hit_f%s" % str(fc).replace("-", "m"), e, "hit", {"t": 0.05})
		await _shot("tumble_f%s" % str(fc).replace("-", "m"), e, "thrown", {"y": 380.0, "vy": -100.0})
		await _shot("ko_f%s" % str(fc).replace("-", "m"), e, "ko", {"y": 430.0, "vy": 0.0, "anim_t": 0.0})
	quit()
