extends SceneTree
# Plays fighters/<folder> idle exactly as the game does (AnimReader.frame_at, game_scale, pivot) on a grey background.
# godot --path . --write-movie /tmp/pb.avi --fixed-fps 60 --quit-after 420 -s res://tools/playback_test.gd -- yassin [anim_name]
class V extends Node2D:
	var ac: AnimReader.AnimClip
	var sc := 1.0
	var zoom := 2.0
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt; queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.4, 0.4, 0.4))
		draw_line(Vector2(0, 430), Vector2(960, 430), Color(1, 1, 0), 1)
		draw_set_transform(Vector2(480, 430), 0, Vector2(sc * zoom, sc * zoom))
		draw_texture_rect_region(ac.texture, Rect2(-ac.pivot.x, -ac.pivot.y, 1024, 768), ac.src_rect(ac.frame_at(t)))
		draw_set_transform(Vector2.ZERO)
		draw_string(ThemeDB.fallback_font, Vector2(10, 24), "frame %02d/%d  t=%.3f s  fps=%.0f" % [ac.frame_at(t) + 1, ac.frames, t, ac.fps], HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var fa := AnimReader.load_fighter(args[0] if args.size() > 0 else "yassin")
	if fa == null: print("FAIL: load"); quit(1); return
	var an: String = args[1] if args.size() > 1 else "idle"
	if not fa.has_anim(an): print("FAIL: no anim ", an); quit(1); return
	var v := V.new(); v.ac = fa.anims[an]; v.sc = fa.game_scale
	if args.size() > 2: v.zoom = float(args[2])
	root.add_child(v)
