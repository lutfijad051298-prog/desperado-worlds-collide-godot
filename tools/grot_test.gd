extends SceneTree
# Renders edgar_ko at a few rotations so the get-up rise can pick the right direction.
class V extends Node2D:
	var tex: Texture2D
	var s := 1.0
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540), Color(0.15,0.16,0.2))
		var i := 0
		for g in [0.0, -0.6, -1.25, 0.6, 1.25]:
			var x := 120.0 + i * 180.0
			var y := 300.0
			draw_line(Vector2(x-90, y), Vector2(x+90, y), Color(1,1,0), 1)
			var w := tex.get_width() * s
			var h := tex.get_height() * s
			draw_set_transform(Vector2(x, y), g * -1.0, Vector2(-1, 1))
			draw_texture_rect(tex, Rect2(-w/2, -h, w, h), false)
			draw_set_transform(Vector2.ZERO)
			draw_string(ThemeDB.fallback_font, Vector2(x-30, y+40), "g=%.2f" % g, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
			i += 1
func _init() -> void:
	var v := V.new()
	v.tex = load("res://chars/edgar/edgar_ko.webp")
	v.s = 1.0
	root.add_child(v)
	await process_frame
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png("/tmp/grot.png")
	quit()
