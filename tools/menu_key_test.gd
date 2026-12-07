extends SceneTree
# Menu keyboard test (test only): sends a real DOWN key event into the game's input handler and
# captures the title screen before and after, so the selection change is proven by the game's own
# navigation path rather than by setting the index.
#   xvfb-run -a -s "-screen 0 1280x720x24" ~/Godot_v4.3-stable_linux.x86_64 --path ~/dwc \
#     -s res://tools/menu_key_test.gd

var g: Node = null
var vp: SubViewport = null

func _initialize() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(960, 540)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	g = load("res://main.tscn").instantiate()
	vp.add_child(g)
	_run.call_deferred()

func _key(code: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	g._input(ev)
	var up := InputEventKey.new()
	up.keycode = code
	up.physical_keycode = code
	up.pressed = false
	g._input(up)

func _shot(name: String) -> void:
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("/tmp/menukey_%s.png" % name)

func _run() -> void:
	await process_frame
	await process_frame
	g.set_process(false)
	g.set_physics_process(false)
	g.set("scene", "title")
	g.set("state", "menu")
	g.set("menu_idx", 0)
	await _shot("0_start")
	print("KEYLOG start menu_idx=", g.get("menu_idx"))
	_key(KEY_DOWN)
	await _shot("1_after_down")
	print("KEYLOG after DOWN menu_idx=", g.get("menu_idx"))
	_key(KEY_DOWN)
	await _shot("2_after_down2")
	print("KEYLOG after DOWN x2 menu_idx=", g.get("menu_idx"))
	_key(KEY_UP)
	await _shot("3_after_up")
	print("KEYLOG after UP menu_idx=", g.get("menu_idx"))
	quit()
