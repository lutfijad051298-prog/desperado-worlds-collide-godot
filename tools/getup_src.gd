extends SceneTree
# Get-up source capture (test only): renders Edgar's existing poses through the real draw
# path at game scale on a transparent 960x540 frame, so a composed get-up set can be built
# from poses that share one scale instead of guessed sprite sizes.
#   xvfb-run -a -s "-screen 0 1280x720x24" ~/Godot_v4.3-stable_linux.x86_64 --path ~/dwc \
#     -s res://tools/getup_src.gd -- probe pid=edgar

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
	vp.get_texture().get_image().save_png("/tmp/gs_%s.png" % name)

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
	e.y = 430.0
	await _shot("idle", e, "idle", {"anim_t": 0.0, "posk": ""})
	await _shot("hit", e, "hit", {"stun": 0.2, "t": -0.05, "posk": ""})
	await _shot("crouch", e, "crouch", {"cs": 0.0, "posk": ""})
	await _shot("block", e, "block", {"posk": ""})
	await _shot("ko", e, "ko", {"anim_t": 9.0, "kd_t": -1.0, "posk": "ko"})
	quit()
