extends SceneTree
# Handover check (test only): plays a real match, forces Edgar to lose a round, and captures the
# knockdown -> floor -> round-break get-up -> next-round sequence at a fixed 60 Hz step, saving
# every second frame (30 fps) plus a per-frame state log.
#   xvfb-run -a -s "-screen 0 1280x720x24" ~/Godot_v4.3-stable_linux.x86_64 --path ~/dwc \
#     -s res://tools/getup_seam.gd

var g: Node = null
var vp: SubViewport = null

func _initialize() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(960, 540)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	g = load("res://main.tscn").instantiate()
	vp.add_child(g)
	_run.call_deferred()

func _step(n: int) -> void:
	for i in n:
		g._process(1.0 / 60.0)

func _run() -> void:
	await process_frame
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.p_id = "edgar"
	g.e_id = "yassin"
	g._begin_fight()
	# intro (3.2 s) plus a little fight time so the round is genuinely running
	var guard := 0
	while g.state != "fight" and guard < 600:
		g._process(1.0 / 60.0)
		guard += 1
	_step(90)
	var p = g.get("p")
	var e = g.get("e")
	print("SEAM pre: state=", g.state, " p=", p.cid, " e=", e.cid, " p.st=", p.st, " p.hp=", p.hp)
	# Edgar (player slot) loses the round through the real knockout path
	p.hp = 0.0
	g._knockout(p, -1)
	var log := PackedStringArray()
	log.append("# t, state, p.st, p.posk, p.gu, p.grot, p.y, p.kd_t, p.anim_t, rb_t, over_t, ko_t")
	var t := 0.0
	var total := 60 * 8
	for i in total:
		g._process(1.0 / 60.0)
		t += 1.0 / 60.0
		log.append("%.3f,%s,%s,%s,%.3f,%.3f,%.1f,%.3f,%.3f,%.3f,%.3f,%.3f" % [t, g.state, p.st, p.posk, p.gu, p.grot, p.y, p.kd_t, p.anim_t, g.rb_t, g.over_t, g.ko_t])
		if i % 2 == 0:
			g.queue_redraw()
			await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png("/tmp/seam_%03d.png" % i)
	var f := FileAccess.open("/tmp/seam_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(log))
	f.close()
	print("SEAM end: frames=", total, " t=", t)
	quit()
