class_name AnimReader
extends RefCounted
# Reads fighter.json + per-animation metadata.json + sprite_sheet.png (see Fighter-Pipeline-Plan.md).
# Never throws: load_fighter() returns null on a fatal problem, and bad clips are skipped with a clear
# error so the old animation system keeps drawing.

const ROOT := "res://fighters/"
const CANVAS := Vector2i(1024, 768)

static var errors: Array[String] = []

static func _err(fid: String, anim: String, msg: String) -> void:
	var s := "[AnimReader] %s%s: %s" % [fid, ("/" + anim) if anim != "" else "", msg]
	errors.append(s)
	push_warning(s)
	print(s)

static func _read_json(path: String, fid: String, anim: String) -> Variant:
	if not FileAccess.file_exists(path):
		_err(fid, anim, "missing file %s" % path); return null
	var txt := FileAccess.get_file_as_string(path)
	var j := JSON.new()
	if j.parse(txt) != OK:
		_err(fid, anim, "invalid JSON in %s (line %d: %s)" % [path, j.get_error_line(), j.get_error_message()]); return null
	if typeof(j.data) != TYPE_DICTIONARY:
		_err(fid, anim, "%s must contain a JSON object" % path); return null
	return j.data

static func _vec2(v: Variant) -> Variant:
	if typeof(v) == TYPE_ARRAY and v.size() == 2 and (typeof(v[0]) in [TYPE_INT, TYPE_FLOAT]) and (typeof(v[1]) in [TYPE_INT, TYPE_FLOAT]):
		return Vector2(float(v[0]), float(v[1]))
	return null

# Returns a FighterAnims or null (fatal). Individual bad clips are skipped (see errors).
static func load_fighter(fid: String) -> FighterAnims:
	var base := ROOT + fid + "/"
	var fj: Variant = _read_json(base + "fighter.json", fid, "")
	if fj == null: return null
	var fa := FighterAnims.new()
	fa.id = fid
	var cv: Variant = _vec2(fj.get("canvas", [1024, 768]))
	if cv == null or Vector2i(cv) != CANVAS:
		_err(fid, "", "canvas must be [1024, 768]"); return null
	var pv: Variant = _vec2(fj.get("pivot", [512, 704]))
	if pv == null or pv.x < 0 or pv.y < 0 or pv.x > CANVAS.x or pv.y > CANVAS.y:
		_err(fid, "", "pivot must be [x, y] inside the canvas"); return null
	fa.pivot = pv
	fa.game_scale = float(fj.get("game_scale", 0.405))
	if fa.game_scale <= 0.0:
		_err(fid, "", "game_scale must be > 0"); return null
	var dfps := float(fj.get("default_fps", 12))
	var an: Variant = fj.get("anims", null)
	if typeof(an) != TYPE_DICTIONARY or an.is_empty():
		_err(fid, "", "fighter.json needs a non-empty \"anims\" object"); return null
	for aname in an.keys():
		var ent: Variant = an[aname]
		if typeof(ent) != TYPE_DICTIONARY or not ent.has("dir"):
			_err(fid, aname, "anims entry needs a \"dir\""); continue
		var clip := _load_clip(fid, String(aname), base + String(ent.dir) + "/", dfps, fa.pivot, bool(ent.get("loop", true)))
		if clip != null: fa.anims[String(aname)] = clip
	return fa

static func _load_clip(fid: String, aname: String, dir: String, dfps: float, fpivot: Vector2, loop_default: bool) -> AnimClip:
	var md: Variant = _read_json(dir + "metadata.json", fid, aname)
	if md == null: return null
	var c := AnimClip.new()
	c.name = aname
	var sheet := String(md.get("sheet", "sprite_sheet.png"))
	var frames := int(md.get("frames", 0))
	var cols := int(md.get("cols", 4))
	if frames <= 0: _err(fid, aname, "\"frames\" must be > 0"); return null
	if cols <= 0: _err(fid, aname, "\"cols\" must be > 0"); return null
	var fs: Variant = _vec2(md.get("frame_size", [1024, 768]))
	if fs == null or Vector2i(fs) != CANVAS: _err(fid, aname, "frame_size must be [1024, 768]"); return null
	var fps := float(md.get("fps", dfps))
	if fps <= 0.0: _err(fid, aname, "fps must be > 0"); return null
	if String(md.get("order", "row-major")) != "row-major": _err(fid, aname, "only order \"row-major\" is supported"); return null
	var path := dir + sheet
	if not FileAccess.file_exists(path) and not ResourceLoader.exists(path):
		_err(fid, aname, "missing sprite sheet %s" % path); return null
	var tex: Texture2D = load(path)
	if tex == null: _err(fid, aname, "could not load %s as an image" % path); return null
	var rows := int(ceil(float(frames) / float(cols)))
	if tex.get_width() != cols * CANVAS.x or tex.get_height() != rows * CANVAS.y:
		_err(fid, aname, "sheet is %dx%d but %d frames in %d cols needs %dx%d" % [tex.get_width(), tex.get_height(), frames, cols, cols * CANVAS.x, rows * CANVAS.y]); return null
	var img := tex.get_image()
	if img != null and img.detect_alpha() == Image.ALPHA_NONE:
		_err(fid, aname, "sheet has no alpha channel (transparent background required)"); return null
	var ph: Variant = md.get("phases", null)
	if ph != null:
		if typeof(ph) != TYPE_DICTIONARY or int(ph.get("startup", 0)) + int(ph.get("active", 0)) + int(ph.get("recovery", 0)) != frames:
			_err(fid, aname, "phases startup+active+recovery must equal frames (%d)" % frames); return null
		c.phases = ph
	var pv: Variant = md.get("pivot", null)
	if pv != null:
		var p2: Variant = _vec2(pv)
		if p2 == null or p2.x < 0 or p2.y < 0 or p2.x > CANVAS.x or p2.y > CANVAS.y: _err(fid, aname, "clip pivot must be inside the canvas"); return null
		c.pivot = p2
	else:
		c.pivot = fpivot
	c.texture = tex; c.frames = frames; c.cols = cols; c.fps = fps
	c.loop = bool(md.get("loop", loop_default))
	return c

class AnimClip extends RefCounted:
	var name := ""
	var texture: Texture2D
	var frames := 0
	var cols := 4
	var fps := 12.0
	var loop := true
	var pivot := Vector2(512, 704)
	var phases: Dictionary = {}
	func frame_at(t: float) -> int:
		var i := int(floor(maxf(t, 0.0) * fps))
		return posmod(i, frames) if loop else mini(i, frames - 1)
	# Attack clips: p = progress in [0,1) of the whole move. The game timing split (startup/active/recovery,
	# in seconds, e.g. {"startup":0.07,"active":0.07,"recovery":0.12}) decides WHICH phase p is in; the clip's
	# "phases" metadata says how many ART frames each phase has. So art frame count never changes gameplay timing.
	# Without phases or timing it falls back to a linear spread over all frames.
	func frame_by_progress(p: float, timing: Dictionary = {}) -> int:
		p = clampf(p, 0.0, 0.9999)
		if phases.is_empty() or timing.is_empty():
			return clampi(int(floor(p * frames)), 0, frames - 1)
		var ts := maxf(float(timing.get("startup", 0.0)), 0.0)
		var ta := maxf(float(timing.get("active", 0.0)), 0.0)
		var tr := maxf(float(timing.get("recovery", 0.0)), 0.0)
		var total := ts + ta + tr
		if total <= 0.0:
			return clampi(int(floor(p * frames)), 0, frames - 1)
		var t := p * total
		var names := ["startup", "active", "recovery"]
		var durs := [ts, ta, tr]
		var first := 0
		var acc := 0.0
		for k in 3:
			var n := int(phases.get(names[k], 0))
			if t < acc + durs[k] or k == 2:
				if n <= 0: return clampi(first, 0, frames - 1)
				var local := 0.0 if durs[k] <= 0.0 else clampf((t - acc) / durs[k], 0.0, 0.9999)
				return clampi(first + int(floor(local * n)), 0, frames - 1)
			acc += durs[k]
			first += n
		return frames - 1
	func src_rect(i: int) -> Rect2:
		return Rect2((i % cols) * 1024, (i / cols) * 768, 1024, 768)
	# destination rect so that the pivot lands on (x, y) at the given scale; face -1 mirrors around x (use with draw_set_transform)
	func dst_rect(scale: float) -> Rect2:
		return Rect2(-pivot.x * scale, -pivot.y * scale, 1024.0 * scale, 768.0 * scale)

class FighterAnims extends RefCounted:
	var id := ""
	var pivot := Vector2(512, 704)
	var game_scale := 0.405
	var anims: Dictionary = {}
	func has_anim(n: String) -> bool: return anims.has(n)
