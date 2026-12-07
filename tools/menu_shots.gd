extends SceneTree
# Menu capture (test only): renders the title screen through the real draw path with each menu
# item selected, so the approved background can be checked at 960x540 in the actual game.
#   xvfb-run -a -s "-screen 0 1280x720x24" ~/Godot_v4.3-stable_linux.x86_64 --path ~/dwc \
#     -s res://tools/menu_shots.gd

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

func _run() -> void:
	await process_frame
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.set("scene", "title")
	g.set("state", "menu")
	for pair in [[0, "arcade"], [1, "versus"], [3, "settings"]]:
		g.set("menu_idx", pair[0])
		g.queue_redraw()
		await RenderingServer.frame_post_draw
		vp.get_texture().get_image().save_png("/tmp/menu_%s.png" % pair[1])
	quit()
