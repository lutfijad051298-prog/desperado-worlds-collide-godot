extends Node2D
# Prototype: 1v1 fighter with punch, kick, block, jump, grab+throw. Placeholder art drawn in code.
const W := 960.0
const FLOOR := 430.0
const GRAV := 2640.0
var MV := {}
var GD := {}
const S := 1.2
const WALL := 96.0
const ST_OF := {"light": "punch", "clight": "low", "heavy": "kick", "spec": "spec", "sup": "sup", "throw": "grab"}
var pt_name := ""
var pt_n := 6
var pt_t := 0.0
var yassin_bg: Texture2D = null
var shot := ""
var shot_n := 0
var arena_force := ""
var AFX := {}
var avt := {}
var bg: Node2D
var addl: Node2D
var cam_off := Vector2.ZERO
var newanim: AnimReader.FighterAnims = null   # new pipeline idle, Yassin only (old system stays the fallback)
var walkanim := false   # feature flag (default OFF): new Yassin walk_forward, run with walkanim=on
const NEW_YASSIN_WALK := true   # Yassin-only default for the approved walk_forward; set false (or run with newwalk=off) for the old walk drawing
var yassin_walk := NEW_YASSIN_WALK
const NEW_YASSIN_BACK := false   # Yassin backward walk art: OFF until approved; run with newback=on to try it (staging)
var yassin_back := NEW_YASSIN_BACK
const NEW_YASSIN_PUNCH := false   # Yassin light punch art: OFF until approved; run with newpunch=on to try it (staging)
var yassin_punch := NEW_YASSIN_PUNCH
const NEW_YASSIN_CLOW := true   # Yassin crouch light art: approved (Ahmad, Dec 5); set false (or run with newclow=off) for the old drawing
var yassin_clow := NEW_YASSIN_CLOW
const NEW_YASSIN_HEAVY := true   # Yassin heavy kick art: corrected frames (R27) approved; set false (or run with newheavy=off) for the old drawing
var yassin_heavy := NEW_YASSIN_HEAVY
const NEW_YASSIN_JUMP := true   # Yassin jump v2 art: approved (Ahmad, Dec 5); set false (or run with newjump=off) for the old drawing
var yassin_jump := NEW_YASSIN_JUMP
const NEW_YASSIN_CROUCH := true   # Yassin crouch enter/hold/exit art: approved (Ahmad, Dec 5); set false (or run with newcrouch=off) for the old drawing
var yassin_crouch := NEW_YASSIN_CROUCH
var walktest := OS.get_cmdline_user_args().has("walktest")   # test only: scripted walk + ground ticks, use with demo (walkback = backward)
var probe_pose := OS.get_cmdline_user_args().has("probe")
var nohitfit := OS.get_cmdline_user_args().has("nohitfit")   # test only: draw the hit sprites the old way, for before/after measurement
const NEW_YASSIN_ANIM := true   # emergency switch: set false (or run with newanim=off) to go back to the old Yassin idle drawing
var afxf: Array = []
var afx_nx := 0
var FIN := {}
var props: Array = []
var debris: Array = []
var ptex := {}
var hitstop := 0.0
var koslow := 0.0
var texts: Array = []
class GT extends Node2D:
	var items: Array = []
	func _draw() -> void:
		for it in items:
			draw_set_transform_matrix(it.xf)
			draw_string(it.font, it.pos, it.text, it.align, it.width, it.size, it.col)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	func set_grad(y0: float, y1: float, cols: Array, stops: Vector4) -> void:
		var m := material as ShaderMaterial
		m.set_shader_parameter("y0", y0); m.set_shader_parameter("y1", y1)
		for i in 4: m.set_shader_parameter("c%d" % i, cols[i])
		m.set_shader_parameter("stops", stops)

class F:
	var x := 0.0
	var y := FLOOR
	var vx := 0.0
	var vy := 0.0
	var face := 1
	var hp := 100.0
	var st := "idle"
	var t := 0.0
	var atk := ""
	var hit_done := false
	var color := Color.WHITE
	var wins := 0
	var anim_t := 0.0
	var walk_t := 0.0   # time since the walk state began (render only)
	var wfwd := false   # walking toward the opponent (render only)
	var victim: F = null
	var cid := "yassin"
	var cs := 0.0
	var cxt := 99.0   # visual only: seconds since the crouch state ended
	var jprev := ""   # visual only: previous state, to spot a landing
	var jlnd := 99.0  # visual only: seconds since a jump landing
	var lowt := 99.0  # visual only: seconds since a low move (crouch light) ended
	var gu := 0.0
	var dash_t := 0.0
	var spd := 230.0
	var jmp := 820.0
	var dm := 1.0
	var inp := {"l": false, "r": false, "jump": false, "punch": false, "kick": false, "block": false, "grab": false, "crouch": false, "spec": false, "sup": false, "dash": false}
	var c: Dictionary = {}
	var maxhp := 1000.0
	var trail := 1000.0
	var meter := 0.0
	var combo := 0
	var combo_t := 0.0
	var chain := 0
	var can_cancel := false
	var stun := 0.0
	var knock := 0.0
	var mv: Dictionary = {}
	var hit := false
	var pHit := false
	var chain_fx := false
	var guard := 0.0
	var wim := ""
	var wdw := 86.0
	var posk := ""
	var gy := 0.0
	var grot := 0.0
	var kd_t := -1.0   # render only: seconds since a knockdown body hit the floor (-1 = not down)
	var ai := {}
	var human := false
	var thr_ok := false
	var flash := 0.0
	var weapon := 0
	var dash_d := 1
	var dl := 0
	var dp := 0
	var dtm := 0
	var dcd := 0
	var crouch := false
	var prev := {"l": false, "r": false, "jump": false, "punch": false, "kick": false, "block": false, "grab": false, "crouch": false, "spec": false, "sup": false, "dash": false}
	func air() -> bool: return y < FLOOR - 0.5
var p: F
var e: F
var round_t := 60.0
var rb_t := 0.0
var rb_loser: F = null
var state := "fight"
var msg := ""
var msg_t := 0.0
var touches := {}
var pressed_prev := {}
var ai_t := 0.0
var shake := 0.0
var endtest := ""
var foe_force := ""
var shot_frame := 12
var vsloop := false
var demo := OS.get_cmdline_user_args().has("demo")
var ai2_t := 0.0
var sup_t := 2.5
var demo_sel_pending := -1
var sprites := {}  # optional strip textures: name -> [Texture2D, frames, fps]
var btns := {}
var scene := "intro"
var scene_t := 0.0
var busts := {}
var set_icons := {}
var arenas := {}
var logo: Texture2D
var wc_logo: Texture2D
var music := {}
var mplayer: AudioStreamPlayer
var cur_music := ""
var sfx_pool: Array = []
var sfx_snd := {}
var sel := 0
var stage_sel := 0
var p_id := ""
var e_id := ""
var arena_id := "pyramids"
var stage_ids := ["cage", "ring", "street", "metro", "pyramids", "karnak", "philae", "luxor", "arena", "arena1", "arena2", "boss"]
var stage_opts := ["random", "cage", "ring", "street", "metro", "pyramids", "karnak", "philae", "luxor", "arena", "arena1", "arena2", "boss"]
const ARNAME := {"random": "Random", "cage": "MMA Cage", "ring": "Boxing Ring", "street": "Cairo Street", "metro": "Cairo Metro", "pyramids": "Pyramids", "karnak": "Karnak Temple", "philae": "Philae Temple", "luxor": "Luxor Corniche", "arena": "Ember Pit", "arena1": "Glacier Temple", "arena2": "Neon Rooftop", "boss": "Final Boss Arena"}
var roster_old := [
	["yassin", "YASSIN"], ["ahmed", "AHMED SAMI LEE"], ["tarek", "TAREK MANSOUR"], ["khabib", "KHABIB"], ["conor", "CONOR MCGREGOR"],
	["topuria", "ILIA TOPURIA"], ["jones", "JON JONES"], ["gsp", "GEORGES ST-PIERRE"], ["austin", "STONE COLD"], ["lesnar", "BROCK LESNAR"],
	["reigns", "ROMAN REIGNS"], ["cena", "JOHN CENA"], ["ronaldo", "CRISTIANO RONALDO"], ["omega", "KENNY OMEGA"], ["matt", "MATT JACKSON"],
	["nick", "NICK JACKSON"], ["dune", "DUNE"], ["dusk", "DUSK"], ["ember", "EMBER"], ["frost", "FROST"], ["gale", "GALE"], ["volt", "VOLT"]]
var roster := [["yassin", "YASSIN"], ["ember", "KARIM EL-MASRY"], ["gale", "OMAR FAHMY"], ["frost", "MOSTAFA ABU ZEID"], ["volt", "NOUR ABDEL-AZIZ"], ["dusk", "YOUSSEF NAGUIB"], ["dune", "SALMA EL-SHAZLY"], ["tarek", "TAREK MANSOUR"], ["ahmed", "AHMED SAMI LEE"], ["khabib", "KHABIB"], ["conor", "CONOR MCGREGOR"], ["topuria", "ILIA TOPURIA"], ["jones", "JON JONES"], ["gsp", "GEORGES ST-PIERRE"], ["austin", "STONE COLD"], ["lesnar", "BROCK LESNAR"], ["reigns", "ROMAN REIGNS"], ["cena", "JOHN CENA"], ["ronaldo", "CRISTIANO RONALDO"], ["omega", "KENNY OMEGA"], ["matt", "MATT JACKSON"], ["nick", "NICK JACKSON"], ["edgar", "EDGAR"]]
var match_over := false
var tapq: Array = []
var CH := {}
var chtex := {}
var intro_t := 0.0
var fxs: Array = []
var projs: Array = []
var fxtex := {}
var titles := {}
var ann_player: AudioStreamPlayer
var ko_t := 0.0
var rnd := 1
const ANN := {"ember": "karim", "gale": "omar", "frost": "mostafa", "volt": "nour", "dusk": "youssef", "dune": "salma", "ahmed": "sami", "reigns": "roman", "lesnar": "brock"}
const K := 1.1
const STAND := ["idle1", "idle2", "walk1", "walk2", "block", "jab", "kick", "atk", "win"]
const EDG_MV := {"hv": [0, 1, 2, 3, 3, 4], "spec": [0, 0, 1, 2, 2, 2, 3, 3], "sup": [0, 0, 1, 2, 3, 3, 4, 4]}
const CLAMPP := {"hit": [0.92, 1.0], "grab": [0.92, 1.0], "throw": [0.94, 1.02], "jump": [0.84, 0.96], "tumble": [0.62, 0.95]}
# Yassin's hit sprites were drawn larger inside the same 600x672 canvas as his standing art, so the
# fixed 340-unit box drew him about 15% taller for the whole hit reaction (Ahmad, Dec 7). These keys
# are refitted to the standing calibration: same content height, same ground row, same box top.
const HIT_FIT := ["hit_0", "hit_1", "hit_2", "hit_3", "hit_4", "hit_5"]
var _fit_cache := {}
var menu_bg: Texture2D = load("res://arenas/menu_philae.jpg")   # approved menu background (Master review 38)
var _knock_tex := {}

var gt_num: GT
var gt_combo: GT
var gt_cut: GT
var gt_name: GT
var gt_menu: GT
func _mk_gt() -> GT:
	var g := GT.new(); var m := ShaderMaterial.new(); m.shader = load("res://ui/grad.gdshader"); g.material = m; g.z_index = 50
	add_child(g); return g

func _gadd(g: GT, font: Font, text: String, pos: Vector2, align: int, width: float, size: int, col: Color, xf: Transform2D = Transform2D.IDENTITY) -> void:
	g.items.append({"font": font, "text": text, "pos": pos, "align": align, "width": width, "size": size, "col": col, "xf": xf})

func _ready() -> void:
	gt_num = _mk_gt(); gt_combo = _mk_gt(); gt_cut = _mk_gt(); gt_name = _mk_gt(); gt_menu = _mk_gt()
	celdim = CelL.new(); celdim.host = self; celdim.z_index = 10; add_child(celdim)
	celspr = CelL.new(); celspr.host = self; celspr.mode = 1; celspr.z_index = 11; add_child(celspr)
	win_l = WinL.new(); win_l.host = self; win_l.z_index = 12; add_child(win_l)
	flash_l = FlashL.new(); flash_l.host = self; flash_l.z_index = 1; var fm := CanvasItemMaterial.new(); fm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; flash_l.material = fm; add_child(flash_l)
	tint_l = TintL.new(); tint_l.host = self; tint_l.z_index = 1
	var tsh := Shader.new()
	tsh.code = "shader_type canvas_item;\nvarying vec4 tint;\nvoid vertex(){ tint = COLOR; }\nvoid fragment(){ vec4 t = texture(TEXTURE, UV); COLOR = vec4(mix(t.rgb, tint.rgb, 0.6), t.a); }"
	var tmat := ShaderMaterial.new(); tmat.shader = tsh; tint_l.material = tmat; add_child(tint_l)
	add_l = AddL.new(); add_l.host = self; var am := CanvasItemMaterial.new(); am.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; add_l.material = am; add_l.z_index = 40; add_child(add_l)
	p = F.new(); e = F.new()
	p.color = Color("e0a030"); e.color = Color("4aa0e0")
	_load_sprites()
	_btn_layout()
	for r in roster:
		var path := "res://ui/busts/%s.png" % r[0]
		if ResourceLoader.exists(path): busts[r[0]] = load(path)
	for bn in ["arcade", "versus", "training", "settings", "back", "resume", "restart", "sound_on", "sound_off", "quit"]:
		for sf in ["", "_selected"]:
			var bp := "res://ui/btn/btn_%s%s.png" % [bn, sf]
			if ResourceLoader.exists(bp): set_icons["btn_%s%s" % [bn, sf]] = load(bp)
	for ic in ["icon_gear", "icon_music_note", "icon_speaker", "icon_microphone"]:
		var ip := "res://ui/settings/%s.png" % ic
		if ResourceLoader.exists(ip): set_icons[ic] = load(ip)
	for a in stage_ids:
		arenas[a] = load("res://arenas/%s.jpg" % a)
	logo = load("res://ui/logo.png"); wc_logo = load("res://ui/worlds_collide.png")
	var jf := FileAccess.open("res://chars.json", FileAccess.READ)
	CH = JSON.parse_string(jf.get_as_text())
	var gf := FileAccess.open("res://gdata.json", FileAccess.READ)
	var gj: Dictionary = JSON.parse_string(gf.get_as_text())
	GD = gj.CH; MV = gj.MOVES
	for m in ["menu", "fight", "boss", "lacrimosa", "final", "challenge", "triumph", "victory", "defeat"]:
		var st: AudioStream = load("res://audio/%s.mp3" % m)
		if m in ["menu", "fight", "boss", "lacrimosa", "final", "challenge", "triumph"]: st.loop = true
		music[m] = st
	for bn in ["Music", "SFX", "Voice"]:
		if AudioServer.get_bus_index(bn) < 0:
			AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, bn)
	mplayer = AudioStreamPlayer.new(); mplayer.bus = "Music"; add_child(mplayer)
	for k in ["whoosh", "punch", "kick", "block", "slam", "grab"]:
		sfx_snd[k] = load("res://audio/%s.wav" % k)
	ann_player = AudioStreamPlayer.new(); ann_player.bus = "Voice"; add_child(ann_player)
	for k in ["aura", "blockspark", "burst", "dust", "fireburst", "ko", "shock", "spark", "slash", "smoke", "trail", "thunder", "lightning", "ice", "gustout", "gustin", "fireloop"]:
		fxtex[k] = load("res://fx/fx_%s.webp" % k)
	for k in ["fight", "final", "ko", "lose", "round1", "round2", "round3", "win", "vs"]:
		titles[k] = load("res://ti/ti_%s.webp" % k)
	titles["fight"] = load("res://ti/ti_fight_logo.png"); titles["draw"] = load("res://ti/ti_draw.png"); titles["perfect"] = load("res://ti/ti_perfect.png")
	for nk in ["winner", "n1", "n2", "n3"]:
		var np := "res://ti/ti_%s.png" % nk
		if ResourceLoader.exists(np): titles[nk] = load(np)
	for i in range(6):
		var pl := AudioStreamPlayer.new(); pl.bus = "SFX"; add_child(pl); sfx_pool.append(pl)
	_load_vols()
	_apply_vols()
	for pn in ["prop_barrel", "prop_barrel_br", "prop_crate", "prop_crate_br", "prop_pipe", "mp_bench", "mp_bottles", "mp_crates", "mp_kiosk", "mp_sign", "mp_trash"]:
		ptex[pn] = load("res://ui/props/%s.webp" % pn)
	AFX = JSON.parse_string(FileAccess.open("res://arenafx.json", FileAccess.READ).get_as_text())
	bg = Node2D.new(); bg.z_index = -2; add_child(bg); bg.draw.connect(_draw_bg)
	addl = Node2D.new(); addl.z_index = -1; add_child(addl)
	var cm := CanvasItemMaterial.new(); cm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	addl.material = cm; addl.draw.connect(_draw_add)
	if NEW_YASSIN_ANIM: newanim = AnimReader.load_fighter("yassin")   # null on any problem -> old drawing
	for ua in OS.get_cmdline_user_args():
		if ua.begins_with("diff="): ai_diff = ua.substr(5)
		if ua.begins_with("arena="): arena_force = ua.substr(6)
		if ua.begins_with("pt="): pt_name = ua.substr(3).split(",")[0]; pt_n = int(ua.substr(3).split(",")[1])
		if ua.begins_with("endtest="): endtest = ua.substr(8)
		if ua.begins_with("foe="): foe_force = ua.substr(4)
		if ua.begins_with("pid="): p_id = ua.substr(4)
		if ua == "walkanim=on": walkanim = true
		if ua == "newwalk=off": yassin_walk = false
		if ua == "newback=on": yassin_back = true
		if ua == "newpunch=on": yassin_punch = true
		if ua == "newclow=on": yassin_clow = true
		if ua == "newclow=off": yassin_clow = false
		if ua == "newheavy=on": yassin_heavy = true
		if ua == "newheavy=off": yassin_heavy = false
		if ua == "newjump=on": yassin_jump = true
		if ua == "newjump=off": yassin_jump = false
		if ua == "newcrouch=on": yassin_crouch = true
		if ua == "newcrouch=off": yassin_crouch = false
		if ua.begins_with("newanim="): newanim = null if ua.substr(8) == "off" else AnimReader.load_fighter(ua.substr(8))
		if ua.begins_with("eid="): e_id = ua.substr(4)
		if ua.begins_with("shotn="): shot_frame = int(ua.substr(6))
		if ua.begins_with("shot="): shot = ua.substr(5); scene = shot; scene_t = 0.0
		if ua == "vsloop": vsloop = true
		if ua == "training": training = true
		if ua == "pause": auto_pause = true
	if demo: _demo_start()

func _demo_start() -> void:
	scene = "intro"; scene_t = 0.0

func play_music(name: String) -> void:
	if cur_music == name: return
	cur_music = name
	mplayer.stream = music[name]; mplayer.volume_db = -6; mplayer.play()

func ann(name: String) -> void:
	var path := "res://audio/an/an_%s.mp3" % name
	if ResourceLoader.exists(path):
		ann_player.stream = load(path); ann_player.volume_db = 2; ann_player.play()

func fx(k: String, pos: Vector2, sc: float = 1.0, dur: float = 0.4, col: String = "", flip: int = 1, delay: float = 0.0) -> void:
	fxs.append({"k": k, "pos": pos, "t": 0.0, "dur": dur, "sc": sc, "col": _fx_col(col), "flip": flip, "delay": delay})

# big hit ground impact (HTML5 spark() n>=18): shock + dust + smoke at the victim's feet
func _big_hit_fx(d: F) -> void:
	fx("shock", Vector2(d.x, FLOOR - 6 * S), 1.6 * S, 0.5)
	fx("dust", Vector2(d.x, FLOOR - 40 * S), 1.2 * S, 0.5)
	print("BIGHIT f=", Engine.get_frames_drawn(), " x=", int(d.x))
	fx("smoke", Vector2(d.x, FLOOR - 26.0), 1.5, 0.9, "", 1, 0.55)   # starts after the victim has landed, so the cloud gathers at the landing point   # starts after the flash peak so the dark mass reads apart from dust and shock ring

# identity colour -> readable effect tint (adaptive contrast): dark colours lift toward white, near-white ones darken a touch
func _fx_col(hex: String) -> Color:
	if hex == "" or not hex.begins_with("#"): return Color(0, 0, 0, 0)
	var c := Color(hex)
	var lum := 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
	var mx := maxf(c.r, maxf(c.g, c.b)); var mn := minf(c.r, minf(c.g, c.b))
	var neutral := (mx - mn) < 0.12
	if neutral and lum < 0.45: c = Color("8a98ad")   # near-black identity: steel tone so the burst stays visible
	elif neutral and lum > 0.8: c = Color("aab4c4")  # near-white identity: cool grey so it does not vanish on bright arenas
	elif lum < 0.35: c = c.lerp(Color.WHITE, (0.35 - lum) * 1.6)
	return Color(c.r, c.g, c.b, 1.0)

func sfx(name: String) -> void:
	if not sound_on: return
	for pl in sfx_pool:
		if not pl.playing:
			pl.stream = sfx_snd[name]; pl.volume_db = -4; pl.play(); return

func _tint(id: String) -> Color:
	if id == "yassin" or id == "": return Color(1, 1, 1)
	var h := float(hash(id) % 360) / 360.0
	return Color.from_hsv(h, 0.45, 1.0)

func _name_of(id: String) -> String:
	if CH.has(id): return str(CH[id].name).to_upper()
	for r in roster:
		if r[0] == id: return r[1]
	return id.to_upper()

func _disp(id: String) -> String:
	if id == "khabib": return "KHABIB"
	return _name_of(id)

func _start_fight() -> void:
	if arena_force != "": arena_id = arena_force
	if OS.get_cmdline_user_args().has("austin"): p_id = "austin"
	for fa in OS.get_cmdline_user_args():
		if fa.begins_with("forcep="): p_id = fa.substr(7)
	if e_id == "" or e_id == p_id:
		var opts: Array = []
		for r in roster: if r[0] != p_id: opts.append(r[0])
		e_id = opts[randi() % opts.size()]
	if OS.get_cmdline_user_args().has("aisim"): _begin_fight(); return
	scene = "vs"; scene_t = 0.0; sfx("whoosh")

func _begin_fight() -> void:
	p.cid = p_id; e.cid = e_id
	for f in [p, e]:
		f.c = GD[f.cid]; f.maxhp = float(f.c.hp); f.meter = 0.0
	p.human = not OS.get_cmdline_user_args().has("aisim"); e.human = false
	p.wins = 0; e.wins = 0; match_over = false
	scene = "fight"; scene_t = 0.0
	play_music("lacrimosa" if arena_id == "boss" else "fight")
	_reset_round()

# ---- menu geometry
func tile_rect(i: int) -> Rect2:
	var c := i % 5; var r := i / 5
	return Rect2(364 + c * 118, 8 + r * 104, 112, 98)
func stage_rect(i: int) -> Rect2:
	var c := i % 3; var r := i / 3
	return Rect2(304 + c * 217, 14 + r * 102, 209, 94)
const SEL_BTN := Rect2(10, 430, 310, 84)
const SEL_DIFF := Rect2(10, 388, 310, 30)
const FIGHT_BTN := Rect2(10, 430, 280, 84)
const MENU_ITEMS := ["ARCADE", "VERSUS CPU", "TRAINING", "SETTINGS"]
const SET_ROWS := [["MUSIC", "music", "icon_music_note"], ["SOUND FX", "sfx", "icon_speaker"], ["VOICE", "voice", "icon_microphone"]]
var menu_idx := 0
var set_idx := 0
var vs_mode := false
var training := false
var paused := false
var pause_idx := 0
var sound_on := true
var auto_pause := false
var vols := {"music": 1.0, "sfx": 1.0, "voice": 1.0}
func menu_rect(i: int) -> Rect2: return Rect2(160 + (i % 2) * 330, 200 + (i / 2) * 104, 300, 82)

func _menu_pick(i: int) -> void:
	menu_idx = i; sfx("grab")
	match i:
		0: vs_mode = false; training = false; scene = "select"; scene_t = 0.0
		1: vs_mode = true; training = false; scene = "select"; scene_t = 0.0
		2: training = true; vs_mode = false; scene = "select"; scene_t = 0.0
		3: set_idx = 0; scene = "settings"; scene_t = 0.0

func _mbtn(r: Rect2, label: String, selb: bool, hot: bool) -> void:
	var bk: String = {"ARCADE": "arcade", "VERSUS CPU": "versus", "TRAINING": "training", "SETTINGS": "settings", "BACK": "back"}.get(label, "")
	var key: String = "btn_%s%s" % [bk, "_selected" if selb else ""]
	if bk != "" and set_icons.has(key):
		draw_texture_rect(set_icons[key], r, false)
		return
	var s := 12.0
	var poly := PackedVector2Array([r.position + Vector2(s, 0), Vector2(r.end.x + s, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	draw_polygon(poly, PackedColorArray([Color("8a1a0c"), Color("8a1a0c"), Color("3d0502"), Color("3d0502")]))
	draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), Color("ffffff") if selb else Color("f0c040"), 3.0)
	var tk: Font = _teko()
	var by := r.position.y + r.size.y * 0.72
	var itx := Transform2D(Vector2(1, 0), Vector2(-0.13, 1), Vector2(0.13 * by, 0))
	draw_set_transform_matrix(itx)
	draw_string_outline(tk, Vector2(r.position.x, by), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 26, 5, Color(0, 0, 0, 0.85))
	draw_string(tk, Vector2(r.position.x, by), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 26, Color("ffedc8"))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _pause_btn_rect(i: int) -> Rect2: return Rect2(370, 186 + i * 59, 220, 60)

func _pause_pick(i: int) -> void:
	match i:
		0: paused = false; sfx("grab")
		1: paused = false; _reset_round(); sfx("grab")
		2: sound_on = not sound_on; sfx("block")
		3: paused = false; match_over = false; scene = "title"; scene_t = 0.0; e_id = ""; training = false; play_music("menu"); sfx("grab")

func _pause_tap(pos: Vector2) -> void:
	for i in 4:
		if _pause_btn_rect(i).has_point(pos): pause_idx = i; _pause_pick(i); return

func _pbtn(r: Rect2, label: String, selb: bool, hot: bool) -> void:
	var s := 13.0
	var poly := PackedVector2Array([r.position + Vector2(s, 0), Vector2(r.end.x, r.position.y), r.end - Vector2(s, 0), Vector2(r.position.x, r.end.y)])
	var ctop := Color("f0b020") if hot else Color("2c45d0")
	var cbot := Color("a8621a") if hot else Color("14217a")
	draw_polygon(poly, PackedColorArray([ctop, ctop, cbot, cbot]))
	draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), Color("ffffff") if selb else Color("f0c040"), 2.0)
	var tk3: Font = _teko()
	var tc := Color("2a0d00") if hot else Color.WHITE
	draw_string_outline(tk3, r.position + Vector2(0, r.size.y * 0.70), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 24, 4, Color(0, 0, 0, 0.6))
	draw_string(tk3, r.position + Vector2(0, r.size.y * 0.70), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 24, tc)

func _draw_pause() -> void:
	draw_rect(Rect2(0, 0, W, 540), Color(0, 0, 0, 0.55))
	var card := Rect2(290, 122, 380, 302)
	var cp := PackedVector2Array([card.position, Vector2(card.end.x, card.position.y), card.end, Vector2(card.position.x, card.end.y)])
	draw_polygon(cp, PackedColorArray([Color("16163e"), Color("1a1436"), Color("241026"), Color("2a0f1c")]))
	draw_polyline(PackedVector2Array([cp[0], cp[1], cp[2], cp[3], cp[0]]), Color("f0c040"), 3.0)
	var tb := Rect2(card.position.x + 3, card.position.y + 3, card.size.x - 6, 54)
	var stops := [Color("0b1a8a"), Color("2a4bff"), Color("e0303a"), Color("8a0b14")]
	var pos := [0.0, 0.35, 0.65, 1.0]
	var nb := 24
	for bi in range(nb):
		var u := float(bi) / (nb - 1)
		var col: Color
		if u <= pos[1]: col = stops[0].lerp(stops[1], u / pos[1])
		elif u <= pos[2]: col = stops[1].lerp(stops[2], (u - pos[1]) / (pos[2] - pos[1]))
		else: col = stops[2].lerp(stops[3], (u - pos[2]) / (pos[3] - pos[2]))
		draw_rect(Rect2(tb.position.x + tb.size.x * bi / nb, tb.position.y, tb.size.x / nb + 1.0, tb.size.y), col)
	draw_rect(Rect2(tb.position.x, tb.end.y - 3, tb.size.x, 3), Color("f0c040"))
	var tk2: Font = _teko()
	draw_string_outline(tk2, Vector2(tb.position.x, tb.position.y + 42), "PAUSED", HORIZONTAL_ALIGNMENT_CENTER, tb.size.x, 40, 6, Color(0, 0, 0, 0.8))
	draw_string(tk2, Vector2(tb.position.x, tb.position.y + 42), "PAUSED", HORIZONTAL_ALIGNMENT_CENTER, tb.size.x, 40, Color.WHITE)
	var labels := ["RESUME", "RESTART ROUND", "SOUND: " + ("ON" if sound_on else "OFF"), "QUIT TO MENU"]
	var pkeys := ["resume", "restart", "sound_on" if sound_on else "sound_off", "quit"]
	for i in 4:
		var pk: String = "btn_%s%s" % [pkeys[i], "_selected" if i == pause_idx else ""]
		if set_icons.has(pk): draw_texture_rect(set_icons[pk], _pause_btn_rect(i), false)
		else: _pbtn(_pause_btn_rect(i), labels[i], i == pause_idx, i == 0)

func _apply_vols() -> void:
	for b in [["Music", "music"], ["SFX", "sfx"], ["Voice", "voice"]]:
		var bi := AudioServer.get_bus_index(b[0])
		if bi >= 0: AudioServer.set_bus_volume_db(bi, linear_to_db(maxf(0.001, vols[b[1]])))

func _save_vols() -> void:
	var cf := ConfigFile.new()
	for k in vols: cf.set_value("audio", k, vols[k])
	cf.save("user://settings.cfg")

func _load_vols() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://settings.cfg") == OK:
		for k in vols: vols[k] = clampf(float(cf.get_value("audio", k, vols[k])), 0.0, 1.0)

func _vol_nudge(i: int, d: float) -> void:
	vols[SET_ROWS[i][1]] = clampf(vols[SET_ROWS[i][1]] + d, 0.0, 1.0)
	_apply_vols(); sfx("block")

func _tap(pos: Vector2) -> void:
	match scene:
		"vs": _begin_fight()
		"intro": scene = "title"; scene_t = 0.0
		"title":
			for i in range(MENU_ITEMS.size()):
				if menu_rect(i).has_point(pos): _menu_pick(i); return
		"settings":
			for i in range(SET_ROWS.size()):
				if Rect2(250, 112 + i * 70, 500, 56).has_point(pos):
					set_idx = i
					if pos.x > 460.0:
						vols[SET_ROWS[i][1]] = clampf((pos.x - 460.0) / 260.0, 0.0, 1.0); _apply_vols(); sfx("block")
					return
			if Rect2(330, 345, 300, 82).has_point(pos): _save_vols(); scene = "title"; scene_t = 0.0; sfx("grab")
		"select":
			for i in range(roster.size()):
				if tile_rect(i).has_point(pos): sel = i; sfx("block"); return
			if SEL_DIFF.has_point(pos):
				ai_diff = {"easy": "normal", "normal": "hard", "hard": "easy"}[ai_diff]; sfx("block"); return
			if SEL_BTN.has_point(pos):
				p_id = roster[sel][0]; ann(ANN.get(p_id, p_id)); scene = "stage"; sfx("grab")
		"stage":
			for i in range(stage_opts.size()):
				if stage_rect(i).has_point(pos): stage_sel = i; sfx("block"); return
			if FIGHT_BTN.has_point(pos):
				arena_id = stage_ids[randi() % stage_ids.size()] if stage_sel == 0 else stage_opts[stage_sel]; _start_fight()
		"fight":
			if state == "over":
				if match_over: scene = "title"; scene_t = 0.0; e_id = ""; training = false; play_music("menu")
				else: _reset_round(); play_music("lacrimosa" if arena_id == "boss" else "fight")

func _keys_menu() -> void:
	pass

func _load_sprites() -> void:
	if ResourceLoader.exists("res://ui/yassin_cardbg.png"): yassin_bg = load("res://ui/yassin_cardbg.png")
	_cel_load()
	for k in ["block", "hit", "ko", "win", "jump", "kick", "yassin_crouch", "yassin_lowkick", "yassin_upper", "yassin_grab", "yassin_throw", "yassin_sphinx", "yassin_escape"]:
		for i in range(8):
			var path := "res://sprites/%s_%d.png" % [k, i]
			if ResourceLoader.exists(path):
				sprites["%s_%d" % [k, i]] = load(path)

func _btn_layout() -> void:
	btns = {
		"l": Rect2(20, 400, 110, 110), "r": Rect2(140, 400, 110, 110),
		"jump": Rect2(780, 280, 110, 100) if false else Rect2(270, 400, 110, 110),
		"punch": Rect2(640, 400, 100, 100), "kick": Rect2(750, 400, 100, 100),
		"grab": Rect2(860, 400, 90, 100), "block": Rect2(760, 290, 120, 90),
		"crouch": Rect2(20, 290, 110, 90), "dash": Rect2(270, 290, 110, 90), "spec": Rect2(530, 400, 100, 100), "sup": Rect2(640, 290, 110, 90),
	}

func _reset_round() -> void:
	p.x = 240 * S; e.x = 560 * S
	projs.clear(); texts.clear(); _spawn_props(); FIN = {}; p.posk = ""; e.posk = ""; p.gy = 0.0; e.gy = 0.0; p.grot = 0.0; e.grot = 0.0; hitstop = 0.0; koslow = 0.0
	for f in [p, e]:
		f.y = FLOOR; f.vx = 0; f.vy = 0; f.hp = f.maxhp; f.trail = f.maxhp; f.st = "idle"; f.t = 0; f.atk = ""; f.victim = null; f.mv = {}; f.stun = 0.0; f.knock = 0.0; f.combo = 0; f.combo_t = 0.0; f.chain = 0; f.can_cancel = false; f.guard = 0.0; f.meter = 0.0; f.crouch = false; f.weapon = 0; f.ai = {}
	p.face = 1; e.face = -1
	round_t = 60.0
	rnd = p.wins + e.wins + 1
	state = "intro"; intro_t = 3.2; cel_on = false; celdim.queue_redraw(); celspr.queue_redraw()
	ann("round%d" % clampi(rnd, 1, 3))
	msg = "ROUND"; msg_t = 1.4
	p.anim_t = 0; e.anim_t = 0

# Between rounds: the downed fighter gets up, then both reset to corners and the next
# round starts. No result card and no win pose until the match itself is over.
func _round_break_step(dt: float) -> void:
	rb_t += dt
	if rb_loser == null: return
	if rb_t > 1.10:
		if rb_loser.st == "ko":
			rb_loser.st = "getup"; rb_loser.gu = 2.0; rb_loser.stun = 0.0
			rb_loser.y = FLOOR; rb_loser.vy = 0.0; rb_loser.knock = 0.0; rb_loser.anim_t = 0.0
			rb_loser.x = clampf(rb_loser.x, _ko_half(rb_loser), W - _ko_half(rb_loser))
		# 0.95 s rise in four beats: flat on the floor, torso lifting off it, up onto a knee,
		# hunched over the knee, then standing. The ko pose is rotated up around the feet so the
		# body leaves the floor continuously instead of snapping to a standing frame.
		var k: float = rb_t - 1.10
		if k < 0.30:
			rb_loser.posk = "ko"
			rb_loser.grot = -0.62 * (k / 0.30)
		elif k < 0.55:
			if rb_loser.posk != "crouch":
				fx("dust", Vector2(rb_loser.x, FLOOR - 18), 1.0, 0.5); sfx("grab")
			rb_loser.posk = "crouch"; rb_loser.grot = 0.0
		elif k < 0.80:
			rb_loser.posk = "hit"; rb_loser.grot = 0.0
		else:
			rb_loser.posk = ""; rb_loser.grot = 0.0
		if k > 0.95:
			rb_loser.posk = ""; rb_loser.grot = 0.0; rb_loser.st = "idle"; rb_loser.mv = {}; rb_loser = null
			_reset_round()
			play_music("lacrimosa" if arena_id == "boss" else "fight")

func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			touches[ev.index] = ev.position
			if paused: _pause_tap(ev.position)
			elif scene == "fight" and state != "over" and Rect2(920, 78, 38, 30).has_point(ev.position): paused = true; pause_idx = 0; sfx("block"); touches.erase(ev.index)
			elif scene != "fight" or state == "over": _tap(ev.position)
		else: touches.erase(ev.index)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.keycode
		if scene == "fight" and state != "over":
			if k == KEY_ESCAPE or k == KEY_P:
				paused = not paused; pause_idx = 0; sfx("block"); return
			if paused:
				if k == KEY_DOWN: pause_idx = (pause_idx + 1) % 4; sfx("block")
				elif k == KEY_UP: pause_idx = (pause_idx + 3) % 4; sfx("block")
				elif k == KEY_ENTER: _pause_pick(pause_idx)
				return
		if scene == "select":
			if k == KEY_RIGHT: sel = min(sel + 1, roster.size() - 1)
			elif k == KEY_LEFT: sel = max(sel - 1, 0)
			elif k == KEY_DOWN: sel = min(sel + 5, roster.size() - 1)
			elif k == KEY_UP: sel = max(sel - 5, 0)
			elif k == KEY_ENTER: _tap(SEL_BTN.get_center())
			elif k == KEY_1: ai_diff = "easy"
			elif k == KEY_2: ai_diff = "normal"
			elif k == KEY_3: ai_diff = "hard"
		elif scene == "stage":
			if k == KEY_RIGHT: stage_sel = min(stage_sel + 1, 12)
			elif k == KEY_LEFT: stage_sel = max(stage_sel - 1, 0)
			elif k == KEY_DOWN: stage_sel = min(stage_sel + 3, 12)
			elif k == KEY_UP: stage_sel = max(stage_sel - 3, 0)
			elif k == KEY_ENTER: _tap(FIGHT_BTN.get_center())
		elif scene == "title":
			if k == KEY_DOWN: menu_idx = (menu_idx + 1) % MENU_ITEMS.size(); sfx("block")
			elif k == KEY_UP: menu_idx = (menu_idx + MENU_ITEMS.size() - 1) % MENU_ITEMS.size(); sfx("block")
			elif k == KEY_ENTER: _menu_pick(menu_idx)
		elif scene == "settings":
			if k == KEY_DOWN: set_idx = min(set_idx + 1, 3); sfx("block")
			elif k == KEY_UP: set_idx = max(set_idx - 1, 0); sfx("block")
			elif k == KEY_LEFT and set_idx < 3: _vol_nudge(set_idx, -0.05)
			elif k == KEY_RIGHT and set_idx < 3: _vol_nudge(set_idx, 0.05)
			elif k == KEY_ENTER or k == KEY_ESCAPE: _save_vols(); scene = "title"; scene_t = 0.0; sfx("grab")
		elif k == KEY_ENTER or k == KEY_SPACE:
			if scene != "fight" or state == "over": _tap(Vector2(-1, -1))
	elif ev is InputEventScreenDrag:
		touches[ev.index] = ev.position

# ---- input abstraction: every fighter reads its actions from a source ("kb1", "kb2", "pad0", "pad1", "ai")
const KB := {
	"kb1": {"l": [KEY_A], "r": [KEY_D], "jump": [KEY_W, KEY_SPACE], "crouch": [KEY_S], "punch": [KEY_J], "kick": [KEY_K], "block": [KEY_L], "grab": [KEY_U], "spec": [KEY_I], "sup": [KEY_O], "dash": [KEY_Q]},
	"kb2": {"l": [KEY_LEFT], "r": [KEY_RIGHT], "jump": [KEY_UP], "crouch": [KEY_DOWN], "punch": [KEY_KP_1, KEY_COMMA], "kick": [KEY_KP_2, KEY_PERIOD], "block": [KEY_KP_3, KEY_SLASH], "grab": [KEY_KP_4, KEY_SEMICOLON], "spec": [KEY_KP_5, KEY_APOSTROPHE], "sup": [KEY_KP_6, KEY_BRACKETRIGHT], "dash": [KEY_KP_0, KEY_BACKSLASH]},
}
const PAD := {"punch": [JOY_BUTTON_X], "kick": [JOY_BUTTON_Y], "jump": [JOY_BUTTON_A, JOY_BUTTON_DPAD_UP], "block": [JOY_BUTTON_B], "grab": [JOY_BUTTON_RIGHT_SHOULDER], "dash": [JOY_BUTTON_LEFT_SHOULDER], "l": [JOY_BUTTON_DPAD_LEFT], "r": [JOY_BUTTON_DPAD_RIGHT], "crouch": [JOY_BUTTON_DPAD_DOWN]}
var p_src := "kb1"
var e_src := "ai"

func _read_src(f: F, src: String) -> void:
	var i := f.inp
	for k in i: i[k] = false
	if KB.has(src):
		var m: Dictionary = KB[src]
		for k in m:
			for kc in m[k]:
				if Input.is_key_pressed(kc): i[k] = true
		if src == "kb1":
			i.l = i.l or Input.is_key_pressed(KEY_LEFT); i.r = i.r or Input.is_key_pressed(KEY_RIGHT)
			i.jump = i.jump or Input.is_key_pressed(KEY_UP); i.crouch = i.crouch or Input.is_key_pressed(KEY_DOWN)
	elif src.begins_with("pad"):
		var dev := int(src.substr(3))
		for k in PAD:
			for b in PAD[k]:
				if Input.is_joy_button_pressed(dev, b): i[k] = true
		var ax := Input.get_joy_axis(dev, JOY_AXIS_LEFT_X); var ay := Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y)
		if ax < -0.5: i.l = true
		if ax > 0.5: i.r = true
		if ay > 0.6: i.crouch = true
		if ay < -0.6: i.jump = true
		if Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_RIGHT) > 0.5: i.spec = true
		if Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_LEFT) > 0.5: i.sup = true

func _read_input() -> void:
	_read_src(p, p_src)
	if e_src != "ai": _read_src(e, e_src)
	var i := p.inp
	for idx in touches:
		var pos: Vector2 = touches[idx]
		for k in btns:
			if (btns[k] as Rect2).has_point(pos): i[k] = true

var ai_diff := "normal"
var mv_seq := 0
const AIDIFFS := {
	"easy": {"react": 0.5, "block": 0.3, "combo": 1, "mix": 0.2, "aggr": 0.35, "meter": 0.5},
	"normal": {"react": 0.28, "block": 0.6, "combo": 2, "mix": 0.45, "aggr": 0.55, "meter": 0.8},
	"hard": {"react": 0.14, "block": 0.88, "combo": 4, "mix": 0.7, "aggr": 0.8, "meter": 1.0},
}

# Port of aiThink/aiSee/aiNeutral (04-combat-ai.js)
func _ai(dt: float, ef: F = null, pf: F = null) -> void:
	if ef == null: ef = self.e; pf = self.p
	var i := ef.inp
	for k in i: i[k] = false
	if ef.st == "ko" or pf.st == "ko": return
	var a: Dictionary = ef.ai
	var C: Dictionary = AIDIFFS[ai_diff]
	if not a.has("st"):
		a.st = "approach"; a.chain = 0; a.rt = 0.0; a.omid = -1; a.blk = false; a.t = 0.0; a.act = ""
	a.t -= dt
	var om: Dictionary = pf.mv
	var omid: int = int(om.id) if not om.is_empty() else -1
	if omid != a.omid:
		a.omid = omid
		if omid >= 0:
			a.rt = C.react * (0.7 + randf() * 0.6)
			a.blk = randf() < C.block
	if a.rt > 0: a.rt -= dt
	var dist: float = absf(pf.x - ef.x) / S
	var toward := "r" if ef.face > 0 else "l"
	var away := "l" if ef.face > 0 else "r"
	var reach := 85.0
	var startup := 0.0
	var ready: bool = a.rt <= 0.0
	if not om.is_empty():
		if float(om.m.get("reach", 0)) > 0: reach = float(om.m.reach)
		startup = float(om.m.su)
	var control := _can(ef)
	# reactive
	if not om.is_empty() and dist < reach + 70 and om.t < startup + om.m.ac + 0.05 and a.blk and ready and ef.mv.is_empty():
		a.st = "defend"; i.block = true
		if om.m.get("low", false): i.crouch = true
		return
	if control:
		if not om.is_empty() and om.t > startup + om.m.ac and not pf.hit and dist < reach + 90 and ready and randf() < C.aggr:
			a.st = "punish"
			if dist > 95: i[toward] = true
			else: i.kick = true
			return
		if pf.air() and dist < 160 and dist > 40 and ready and randf() < 0.5:
			a.st = "antiair"; i.kick = true
			return
	if not control: return
	if a.t > 0:
		if a.act == "fwd": i[toward] = true
		if a.act == "back": i[away] = true
		return
	# neutral
	a.t = (0.1 + randf() * 0.28) * (1.25 - C.aggr * 0.5)
	var r := randf()
	if dist > 190:
		a.st = "approach"; a.act = "fwd"
		if randf() < 0.1 and not ef.air(): i.jump = true
		if ef.meter >= 50 and dist > 200 and randf() < 0.18 * C.meter: i.spec = true
	elif dist > 125:
		a.st = "approach"; a.act = "fwd" if r < 0.35 + C.aggr * 0.4 else ""
		if r > 0.9: i.kick = true
		if r > 0.8 and r < 0.88 and not ef.air(): i.jump = true
	elif dist < 55 and r < 0.18 * (1.0 - C.aggr) + 0.06:
		a.st = "retreat"; a.act = "back"
	else:
		a.st = "pressure"; a.act = ""
		if a.chain >= C.combo:
			a.chain = 0
			a.t += 0.25 + (1.0 - C.aggr) * 0.4
			if r < 0.5: a.act = "back"
			return
		a.chain += 1
		if ef.meter >= 100 and randf() < 0.5 * C.meter: i.sup = true
		elif ef.meter >= 50 and r > 0.85 and randf() < C.meter: i.spec = true
		elif r < 0.16 * C.mix + 0.04: i.grab = true
		elif randf() < C.mix * 0.6:
			if randf() < 0.5:
				i.crouch = true; i.punch = true
			else: i.kick = true
		else: i.punch = true

func _ai2(dt: float) -> void:
	if OS.get_cmdline_user_args().has("aisim"):
		_ai(dt, p, e); return
	# demo driver for the player side
	var i := p.inp
	for k in i: i[k] = false
	if walktest:
		var wb: bool = OS.get_cmdline_user_args().has("walkback")
		for k in e.inp: e.inp[k] = false
		e.x = 950.0; e.hp = e.maxhp; p.hp = p.maxhp
		if (not wb and p.x > 760.0) or (wb and p.x < 160.0): p.x = 150.0 if not wb else 620.0; ai2_t = 0.6
		ai2_t -= dt
		if ai2_t <= 0.0:
			if wb: i.l = true
			else: i.r = true
		print("WT %.3f %s %d %.4f" % [p.x, p.st, int(p.wfwd), p.walk_t])
		return
	var punchtest := OS.get_cmdline_user_args().has("punchtest")   # test only: scripted light punch vs a pinned foe, use with demo
	if punchtest:
		for k in e.inp: e.inp[k] = false
		e.x = p.x + 75.0; e.hp = e.maxhp; p.hp = p.maxhp
		ai2_t -= dt
		if ai2_t <= 0.0:
			ai2_t = 0.6
			i.punch = true
		print("PT %.3f %s %s %.4f" % [p.x, p.st, String(p.mv.get("name", "")), p.mv.get("t", 0.0)])
		return
	if p.st == "ko" or e.st == "ko": return
	ai2_t -= dt
	if OS.get_cmdline_user_args().has("stundemo"):
		sup_t += dt
		if sup_t > 3.0 and p.st == "idle" and FIN.is_empty():
			sup_t = 0.0; p.x = 400; e.x = 700; p.meter = 100.0; i.sup = true
		return
	if OS.get_cmdline_user_args().has("supdemo"):
		sup_t += dt
		if sup_t > 3.0 and p.st == "idle":
			print("SUP fire st=",p.st)
			sup_t = 0.0; p.x = 150; e.x = 800; p.meter = 100.0; i.sup = true
		return
	var d := e.x - p.x
	var ad: float = abs(d)
	if ad > 110: i.r = d > 0; i.l = d < 0
	if ad > 170 and p.meter >= 100.0 and randf() < 0.04: i.sup = true
	if ai2_t <= 0.0:
		ai2_t = randf_range(0.2, 0.5)
		var r := randf()
		if ad < 70 and r < 0.3: i.grab = true
		elif ad < 100 and r < 0.6: i.punch = true
		elif ad < 125 and r < 0.9: i.kick = true
		elif r > 0.93: i.jump = true

func _menu_process(dt: float) -> void:
	scene_t += dt
	if scene == "vs" and scene_t > 2.6:
		if vsloop: scene_t = 0.0
		else: _begin_fight()
		return
	if demo:
		# scripted tour: intro -> title -> select -> stage -> fight
		if scene == "intro" and scene_t > 2.2: scene = "title"; scene_t = 0
		elif scene == "title" and scene_t > 1.8: vs_mode = false; scene = "select"; scene_t = 0; play_music("menu")
		elif scene == "select":
			if scene_t > 0.4 and sel == demo_sel_pending: sel = (sel + 5 + randi() % 11) % roster.size()
			if scene_t > 1.6:
				e_id = roster[(sel + 3 + randi() % 17) % roster.size()][0]
				if foe_force != "": e_id = foe_force
				_tap(SEL_BTN.get_center()); demo_sel_pending = sel
		elif scene == "stage":
			stage_sel = (stage_sel + 1) % 13 if int(scene_t * 6) != int((scene_t - 0.034) * 6) else stage_sel
			if scene_t > 1.0: _tap(FIGHT_BTN.get_center())
	else:
		if scene == "intro" and scene_t > 3.0: scene = "title"; scene_t = 0
	if scene == "title" or scene == "select" or scene == "stage" or scene == "settings": play_music("menu")

func _process(dt: float) -> void:
	dt = min(dt, 0.033)
	if shot != "":
		shot_n += 1
		if OS.get_cmdline_user_args().has("fxshow") and shot_n == shot_frame - 6 and scene == "fight":
			var ids := ["khabib", "jones", "lesnar", "omega", "ronaldo", "nick", "frost", "ember"]
			for i in ids.size():
				var cc := String(GD[ids[i]].get("color", ""))
				fx("burst", Vector2(70 + i * 115, 330), 1.3, 0.4, cc)
				fx("shock", Vector2(70 + i * 115, 440), 1.2, 0.5, cc)
		if shot_n == shot_frame:
			get_viewport().get_texture().get_image().save_png("/tmp/shot_%s.png" % shot); get_tree().quit()
	if scene != "fight":
		# The win card is its own canvas item. Without a redraw here it keeps its last drawing
		# on screen after the match and sits over the title and the character select.
		if win_l != null: win_l.queue_redraw()
		_menu_process(dt); queue_redraw(); return
	if paused: queue_redraw(); return
	if auto_pause and state == "fight": paused = true; auto_pause = false
	if not demo: _read_input()
	if state == "intro":
		intro_t -= dt
		for f in [p, e]: f.anim_t += dt
		if intro_t <= 1.8 and intro_t > 0:
			var cn := str(int(ceil(intro_t / 0.6)))
			if msg != cn: msg = cn; msg_t = 0.6; sfx("block")
		if intro_t <= 0: state = "fight"; msg = "FIGHT"; msg_t = 0.7; ann("fight")
	elif state == "fight":
		if endtest == "perfect" and round_t < 55: e.hp = 0.0; p.hp = p.maxhp; p.trail = p.maxhp
		elif endtest == "eloss" and round_t < 55: p.hp = 0.0
		elif endtest == "draw" and round_t < 55:
			if round_t > 0.3: round_t = 0.2
			e.hp = e.maxhp; p.hp = p.maxhp
		if hitstop > 0.0:
			hitstop -= dt
		else:
			var skip := false
			if not FIN.is_empty():
				_fin_step(dt)
				skip = FIN.is_empty() or FIN.ph < 4
			if skip: queue_redraw(); return
			if koslow > 0.0: koslow -= dt; dt *= 0.35
			if e_src == "ai" and not training: _ai(dt)
			if demo: _ai2(dt)
			_step(p, e, dt); _step(e, p, dt)
			_push_apart()
			_update_projs(dt)
			_update_props(dt)
			if training:
				for tf in [p, e]:
					tf.hp = minf(tf.maxhp, tf.hp + 40.0 * dt); tf.trail = tf.hp; tf.meter = 100.0
			if not training: round_t -= dt
		if endtest == "draw" and round_t <= 0: e.hp = 500.0; p.hp = 500.0
		if p.hp <= 0 or e.hp <= 0 or round_t <= 0:
			state = "over"
			over_t = 0.0; win_cheered = false
			var w: F = null
			if p.hp <= 0: w = e
			elif e.hp <= 0: w = p
			elif p.hp > e.hp: w = p
			elif e.hp > p.hp: w = e
			if w == p: p.wins += 1
			elif w == e: e.wins += 1
			if p.wins >= 2 or e.wins >= 2: match_over = true
			# The result card belongs to the end of the match only. A round that is not the
			# last one plays out as knockdown, get-up, corner reset, next round.
			if match_over:
				if w == p: msg = "YOU WIN"
				elif w == e: msg = "YOU LOSE"
				else: msg = "DRAW"
				msg_t = 99.0
			else:
				msg = ""; msg_t = 0.0
				rb_t = 0.0; rb_loser = e if w == p else p
			perfect_flag = w != null and w.hp >= w.maxhp
			print("ROUND ", p.cid, " vs ", e.cid, " ", msg, " hp ", int(p.hp), " ", int(e.hp), " t=", int(round_t), " diff=", ai_diff)
			if p.hp <= 0 or e.hp <= 0: ko_t = 1.1; ann("ko"); fx("ko", Vector2((p.x + e.x) / 2, FLOOR - 120), 1.6, 0.6)
			if match_over and w != null:
				ann("p1win" if w == p else "p2win")
				if w.st != "ko": w.st = "win"; w.mv = {}
				cel_on = w.cid == "ronaldo" and w.st == "win"; cel_t = 0.0; cel_sfx = false
			for f in [p, e]:
				if f.st not in ["ko", "win"] and f != w: f.st = "idle"; f.mv = {}; f.stun = 0.0
			if match_over:
				cur_music = ""; mplayer.stream = music["victory" if w == p else "defeat"]; mplayer.play()
				if demo: get_tree().create_timer(2.5).timeout.connect(func(): _tap(Vector2(-1,-1)))
	else:
		_step(p, e, dt); _step(e, p, dt)
	ko_t -= dt
	if state == "over":
		over_t += dt
		if not match_over: _round_break_step(dt)
	if win_l != null: win_l.queue_redraw()   # redrawn every frame so the card clears the frame the state leaves "over"
	if hitstop <= 0.0:
		for q in texts: q.y -= 50 * dt; q.l -= dt
		texts = texts.filter(func(q): return q.l > 0)
	projs = projs.filter(func(q): return q.life > 0 and q.x > -50 and q.x < W + 50)
	for q in fxs: q.t += dt
	fxs = fxs.filter(func(q): return q.t < q.dur + float(q.get("delay", 0.0)))
	for tf in [p, e]:
		tf.trail = tf.hp if tf.trail <= tf.hp else max(tf.hp, tf.trail - tf.maxhp * 0.25 * dt)
	cut_t = max(0.0, cut_t - dt)
	msg_t -= dt; shake = max(0.0, shake - dt * 8)
	p.anim_t += dt; e.anim_t += dt
	queue_redraw(); bg.queue_redraw(); addl.queue_redraw()

func _can(f: F) -> bool:
	return f.stun <= 0.0 and f.mv.is_empty() and f.st not in ["ko", "win", "thrown", "getup"]

func _atk(f: F) -> Dictionary:
	var m: Dictionary = f.mv.m
	return {"start": m.su, "active": m.ac, "rec": m.re}

func _hurtbox(f: F) -> Rect2:
	var h := (110.0 if f.crouch else 215.0) * S
	return Rect2(f.x - 32 * S, f.y - h, 64 * S, h)

func _hitbox(f: F) -> Rect2:
	var m: Dictionary = f.mv.m
	var reach: float = m.reach * S
	var low: bool = m.get("low", false)
	var top: float = f.y - (40.0 if low else (120.0 if f.mv.name == "heavy" else 150.0)) * S
	var hh: float = (36.0 if low else 60.0) * S
	return Rect2(f.x + 20 * S if f.face > 0 else f.x - 20 * S - reach, top, reach, hh)

func _guarding(d: F, low: bool) -> bool:
	var back := false
	var dx := 1 if d.face > 0 else -1
	if d.human: back = d.inp.block or (d.face > 0 and d.inp.l) or (d.face < 0 and d.inp.r)
	else: back = d.inp.block or d.guard > 0.0
	if not back or d.air() or (d.stun > 0.0 and d.st != "block") or not d.mv.is_empty(): return false
	if low and not d.crouch: return false
	return true

func _text(f: F, s: String, col: Color, sz: int) -> void:
	texts.append({"x": f.x, "y": f.y - 200 * S, "s": s, "c": col, "sz": sz, "l": 0.7})

func _start_move(f: F, name: String) -> void:
	var o: F = e if f == p else p
	var m: Dictionary = MV[name].duplicate()
	if name == "spec":
		var q: Dictionary = f.c.sp2
		m.dmg = q.dmg; m.reach = q.reach; m.push = q.push
		f.meter -= 50.0
		sfx("kick")
		if q.type == "rise":
			f.vy = -float(q.vy) * S; f.knock = 0.0
			f.y = min(f.y, FLOOR - 2.0)
	if name == "spec" and f.cid == "frost":
		fx("ice", Vector2(f.x + f.face * 80 * S, f.y - 90 * S), 1.5 * S, 0.4, "", f.face)
	mv_seq += 1
	f.mv = {"name": name, "m": m, "t": 0.0, "id": mv_seq}
	f.st = ST_OF[name]; f.t = 0.0; f.hit = false; f.pHit = false; f.chain_fx = false
	sfx("whoosh")
	if name == "spec" or name == "sup": _cut_start(f, name)
	var fy := f.y
	if name == "kick" or name == "heavy": fx("slash", Vector2(f.x + f.face * 55 * S, fy - 80 * S), 1.1, 0.3)
	if name == "spec": fx("trail", Vector2(f.x + f.face * 60 * S, fy - 100 * S), 1.5, 0.4)
	if name == "sup":
		f.meter = 0.0
		sfx("slam")
		for dl in [0.0, 0.3, 0.6, 0.9]:
			if dl == 0.0: fx("aura", Vector2(f.x, fy - 100), 1.4, 0.7)
			else: get_tree().create_timer(dl).timeout.connect(func(): fx("aura", Vector2(f.x, f.y - 100), 1.4, 0.7))
		fx("shock", Vector2(f.x, fy - 6), 2.0, 0.5, String(f.c.get("color", "")))
		fx("thunder", Vector2(o.x, FLOOR - 115 * S), 2.0, 0.5)
	if name == "spec" and String(f.c.color) == "#ff9a3c": fx("fireburst", Vector2(f.x + f.face * 70 * S, fy - 20 * S), 1.8, 0.5)
	if name == "spec" and String(f.c.color) == "#ffe347": fx("lightning", Vector2(f.x + f.face * 70 * S, fy - 110 * S), 1.8, 0.5)
	if name == "sup" or name == "spec": fx("burst", Vector2(f.x + f.face * 20 * S, fy - 110 * S), 2.0 if name == "sup" else 1.3, 0.4, String(f.c.get("color", "")))

func _do_throw(f: F) -> void:
	var d: F = e if f == p else p
	mv_seq += 1
	f.mv = {"name": "throw", "m": {"su": 0.05, "ac": 0.05, "re": 0.4}, "t": 0.0, "id": mv_seq}
	f.hit = true; f.st = "grab"; f.thr_ok = false; f.t = 0.0
	sfx("whoosh")
	if absf(d.x - f.x) < float(f.c.thr.r) * S and not d.air() and d.st != "ko" and d.mv.is_empty():
		var dr := f.face
		var dmg := roundi(float(f.c.thr.d) * float(f.c.dmg))
		d.hp = max(0.0, d.hp - dmg)
		d.st = "thrown"; d.stun = 0.8; d.mv = {}; d.flash = 0.2
		d.vy = -620.0 * S; d.knock = dr * 380.0 * S; d.x = f.x + dr * 40 * S; d.y = FLOOR - 4.0
		f.thr_ok = true
		f.meter = min(100.0, f.meter + 10.0); d.meter = min(100.0, d.meter + 6.0)
		hitstop = 0.12; shake = 1.0
		sfx("grab"); fx("spark", Vector2(d.x, d.y - 120), 1.4, 0.3); _big_hit_fx(d)
		_text(d, "-%d" % dmg, Color("ffd54a"), 28)
		if d.hp <= 0: _knockout(d, dr)
	else:
		f.mv.m.re = 0.55

func _knockout(d: F, dr: int) -> void:
	# Fall away from the strike: take the direction from where the two fighters actually
	# are, so the body never travels back through the punch.
	var atk: F = e if d == p else p
	var away: int = 1 if d.x >= atk.x else -1
	d.face = -away
	d.hp = 0.0; d.st = "ko"; d.stun = 9.0; d.knock = away * 260.0 * S; d.vy = -480.0 * S
	d.y = min(d.y, FLOOR - 2.0); d.anim_t = 0.0; d.mv = {}; d.kd_t = -1.0
	shake = 1.4; hitstop = 0.35; koslow = 1.2

func _apply_hit(a: F, d: F, m0: Dictionary, name: String) -> void:
	var m: Dictionary = m0
	var dr := a.face
	if a.weapon > 0 and name in ["light", "clight", "heavy"]:
		m = m.duplicate(); m.dmg = float(m.dmg) * 1.5; a.weapon -= 1
	var g1 := _guarding(d, m.get("low", false))
	a.hit = true
	hitstop = m.stop
	if g1:
		d.st = "block"; d.stun = m.bs
		d.x += dr * m.push * 0.25 * S; a.x -= dr * 18 * S
		d.hp -= roundi(float(m.dmg) * 0.1)
		d.meter = min(100.0, d.meter + 4.0)
		sfx("block"); fx("blockspark", Vector2(d.x - d.face * 20, d.y - 120), 0.7, 0.3)
		_text(d, "BLOCK", Color("7fc4ff"), 22)
		shake = max(shake, 0.3)
		if d.hp <= 0: _knockout(d, dr)
	else:
		var scale: float = max(0.45, 1.0 - a.combo * 0.12)
		var dmg := roundi(float(m.dmg) * float(a.c.dmg) * scale * (1.1 if d.air() else 1.0))
		d.hp = max(0.0, d.hp - dmg)
		d.stun = m.hs; d.st = "hit"; d.mv = {}; d.flash = 0.15
		d.x += dr * m.push * 0.4 * S; a.x -= dr * 10 * S
		if name == "heavy" or name == "sup" or name == "spec":
			d.knock = dr * m.push * 2.2 * S
			var vy := 380.0
			if name == "sup": vy = 520.0
			elif name == "spec": vy = 560.0 if a.c.sp2.type == "rise" else 400.0
			d.vy = -vy * S; d.y = min(d.y, FLOOR - 2.0); d.st = "thrown"
		a.combo += 1; a.combo_t = 1.1
		a.meter = min(100.0, a.meter + float(m.gain)); d.meter = min(100.0, d.meter + 6.0)
		sfx("punch" if name in ["light", "clight"] else "kick")
		fx("spark", Vector2(d.x - d.face * 20, d.y - 120), 0.8 if name in ["light", "clight"] else 1.3, 0.3)
		if name == "heavy" or name == "sup": _big_hit_fx(d)
		_text(d, "-%d" % dmg, Color.WHITE, 30 if name == "heavy" else 22)
		shake = max(shake, 0.9 if name in ["heavy", "sup"] else 0.35)
		a.chain += 1; a.can_cancel = true
		if a.combo >= 2 or name in ["sup","spec"]: print("HIT ", name, " combo=", a.combo, " dmg=", dmg, " hp=", d.hp, "/", d.maxhp, " meter=", a.meter)
		if d.hp <= 0: _knockout(d, dr)
	d.x = clampf(d.x, WALL, W - WALL)

func _start_stunner(a: F, d: F) -> void:
	FIN = {"a": a, "d": d, "t": 0.0, "ph": 0}
	a.meter = 0.0; a.mv = {}; d.mv = {}; a.st = "idle"; d.st = "idle"
	sfx("slam")
	fx("aura", Vector2(a.x, a.y - 100), 1.4, 0.7)

# Port of finStep (Stone Cold Stunner, 03-round-audio-input.js)
func _fin_step(dt: float) -> void:
	var a: F = FIN.a; var d: F = FIN.d
	FIN.t += dt
	a.face = 1 if d.x >= a.x else -1; d.face = -a.face
	var gap := absf(d.x - a.x)
	var ph: int = FIN.ph
	if ph == 0:
		a.posk = "walk2" if int(FIN.t * 14) % 2 == 1 else "walk1"; d.posk = ""
		if gap > 85 * S and FIN.t < 0.7: a.x += a.face * 900 * S * dt
		else: FIN.ph = 1; FIN.t = 0.0; sfx("kick")
	elif ph == 1:
		a.posk = "kick"; d.posk = "crouch"
		d.x += (a.x + a.face * 78 * S - d.x) * minf(1.0, dt * 22)
		d.grot = minf(1.0, FIN.t / 0.3) * 0.3
		if FIN.t > 0.4: FIN.ph = 2; FIN.t = 0.0; sfx("block"); shake = 0.8
	elif ph == 2:
		a.posk = "grab"; d.posk = "crouch"
		d.x += (a.x + a.face * 62 * S - d.x) * minf(1.0, dt * 30)
		var k := minf(1.0, FIN.t / 0.5)
		d.gy = 26 * k; d.grot = 0.3 + 0.25 * k
		if FIN.t > 0.55: FIN.ph = 3; FIN.t = 0.0
	elif ph == 3:
		a.posk = "stun1" if _has(a.cid, a.cid + "_stun1") else "throw"; d.posk = "hit"
		d.x = a.x + a.face * 56 * S
		var k2 := minf(1.0, FIN.t / 0.3)
		a.gy = sin(k2 * PI) * 38; d.gy = 26 * (1 - k2) + sin(k2 * PI) * 38
		d.grot = 0.55 + k2 * 0.95
		if FIN.t > 0.3:
			a.gy = 0.0; d.gy = 0.0; d.grot = 0.0; a.posk = ""; d.posk = ""
			var mvs: Dictionary = MV.sup.duplicate(); mvs.dmg = 260
			var dr := a.face
			_apply_hit(a, d, mvs, "sup")
			d.knock = dr * 40.0 * S; d.vy = -160.0 * S
			shake = 1.8; hitstop = 0.45
			fx("spark", Vector2(d.x, d.y - 110), 2.0, 0.4)
			FIN.ph = 4; FIN.t = 0.0
	else:
		a.posk = "stun2" if _has(a.cid, a.cid + "_stun2") else ""
		if FIN.t > 0.8:
			a.posk = ""; d.posk = ""; FIN = {}

func _step(f: F, o: F, dt: float) -> void:
	var c: Dictionary = f.c
	var live := state == "fight"
	if f.st != "ko": f.face = 1 if o.x >= f.x else -1
	if f.flash > 0: f.flash -= dt
	if f.kd_t >= 0.0: f.kd_t += dt
	if f.combo_t > 0:
		f.combo_t -= dt
		if f.combo_t <= 0: f.combo = 0
	if f.guard > 0: f.guard -= dt
	# edge-triggered presses
	var pr := {}
	for k in f.inp: pr[k] = live and f.inp[k] and not f.prev[k]
	for k in f.inp: f.prev[k] = f.inp[k]
	# gravity / air
	if f.air():
		f.vy += GRAV * dt
		f.y += f.vy * dt
		f.x += f.knock * dt
		f.knock *= pow(0.97, dt * 60.0)
		if f.st == "ko":
			var hw := _ko_half(f)
			f.x = clampf(f.x, hw, W - hw)
		if f.y >= FLOOR:
			f.y = FLOOR
			var was := f.st
			if f.vy > 250.0 * S and was != "ko": fx("gustout", Vector2(f.x, FLOOR - 34 * S), 1.1 * S, 0.4)
			f.vy = 0.0; f.knock = 0.0
			if was == "ko":
				f.stun = 9.0
				f.kd_t = 0.0
				var hw2 := _ko_half(f)
				f.x = clampf(f.x, hw2, W - hw2)
			elif was == "jump": f.st = "idle"
			elif was == "thrown":
				f.st = "getup"; f.gu = 0.46; f.stun = 0.0
				shake = max(shake, 0.8); sfx("slam"); fx("shock", Vector2(f.x, FLOOR - 20), 1.2, 0.5); fx("dust", Vector2(f.x, FLOOR - 40), 1.0, 0.5)
	if f.stun > 0.0:
		f.stun -= dt
		if f.st == "hit": f.t = f.stun
		if f.stun <= 0.0 and f.st != "ko" and f.st != "thrown": f.st = "idle"
	if f.st == "getup":
		f.gu -= dt
		if f.gu <= 0: f.st = "idle"
		f.x = clampf(f.x, WALL, W - WALL)
		return
	# current move
	if not f.mv.is_empty():
		f.mv.t += dt
		f.t = -f.mv.t
		var m: Dictionary = f.mv.m
		var t: float = f.mv.t
		var nm: String = f.mv.name
		if nm == "spec" and c.sp2.type == "dash" and not f.hit and t >= m.su and t < m.su + m.ac + 0.1:
			if not f.mv.has("gd"):
				f.mv.gd = 1; fx("dust", Vector2(f.x - f.face * 30 * S, f.y - 40), 1.0, 0.4); fx("gustout", Vector2(f.x - f.face * 30 * S, f.y - 70 * S), 1.2 * S, 0.4, "", -f.face)
			f.x = clampf(f.x + f.face * float(c.sp2.vx) * S * dt, WALL, W - WALL)
		if not f.hit and t >= m.su and t < m.su + m.ac:
			if m.get("proj", false):
				f.hit = true
				var sp: Dictionary = c.get("sp", {"vx": 520, "sz": 1, "dm": 1, "hs": 0, "n": 1, "l": 1.4})
				for i in range(int(sp.n)):
					projs.append({"x": f.x + f.face * (50 - i * 70) * S, "y": f.y - 130 * S + (-14 if i % 2 == 1 else 10) * S, "vx": f.face * float(sp.vx) * S, "own": f, "life": float(sp.l), "t": 0.0, "sz": float(sp.sz), "dm": float(sp.dm), "hs": float(sp.hs)})
				shake = 0.6
			elif nm != "throw":
				var hb := _hitbox(f)
				if hb.intersects(_hurtbox(o)) and o.st != "ko" and not (o.st == "thrown" and o.stun > 0.1 and f.combo >= 4):
					_apply_hit(f, o, m, nm)
		if f.hit and f.can_cancel and t > m.su + m.ac and (((pr.punch or pr.kick) and nm == "light") or (pr.kick and nm == "clight")):
			var nx := "heavy" if pr.kick else ("light" if f.chain < 3 else "")
			if nx != "":
				f.can_cancel = false
				_start_move(f, nx)
				pr.punch = false; pr.kick = false
		if not f.mv.is_empty() and f.mv.t >= m.su + m.ac + m.re:
			f.mv = {}; f.st = "idle"; f.chain = 0; f.can_cancel = false
	if f.st == "ko" or f.st == "win":
		return
	f.crouch = false
	# dash (double tap for the keyboard, DASH button / Q)
	var dirn := int(f.inp.r) - int(f.inp.l)
	var now := Time.get_ticks_msec()
	if live and f.human and dirn != 0 and f.dp == 0:
		if f.dl == dirn and now - f.dtm < 260 and _can(f) and not f.air() and not f.inp.crouch and f.st != "dash" and now > f.dcd:
			f.dash_d = dirn; f.st = "dash"; f.dash_t = 0.26; f.dcd = now + 420; sfx("whoosh")
		f.dl = dirn; f.dtm = now
	f.dp = dirn
	if live and pr.dash and _can(f) and not f.air() and f.st != "dash" and now > f.dcd:
		f.dash_d = f.face; f.st = "dash"; f.dash_t = 0.26; f.dcd = now + 420; sfx("whoosh")
	if f.st == "dash":
		if not _can(f) or f.air() or f.dash_t <= 0.0:
			f.st = "idle"
		else:
			var el := 0.26 - f.dash_t
			f.dash_t -= dt
			f.x = clampf(f.x + f.dash_d * float(c.speed) * 3.1 * S * dt * (1.0 if el < 0.2 else 0.4), WALL, W - WALL)
			return
	if live and _can(f):
		if not f.air():
			f.crouch = f.inp.crouch
			var fwd: bool = (f.face > 0 and f.inp.r) or (f.face < 0 and f.inp.l)
			var back: bool = (f.face > 0 and f.inp.l) or (f.face < 0 and f.inp.r)
			var blk: bool = f.inp.block
			if f.human and back and absf(o.x - f.x) < 260 * S: blk = true
			var throw_in: bool = pr.grab
			if f.human and pr.kick and fwd and not o.air() and absf(o.x - f.x) < float(c.thr.r) * S:
				pr.kick = false; throw_in = true
			if pr.punch and pr.kick:
				pr.punch = false; pr.kick = false; throw_in = true
			if blk:
				f.st = "block"
			elif pr.sup and f.meter >= 100.0:
				if f.cid == "austin" and not o.air() and o.st != "ko": _start_stunner(f, o)
				else: _start_move(f, "sup")
			elif throw_in:
				if f.weapon > 0 and absf(o.x - f.x) >= float(c.thr.r) * S: _throw_pipe(f)
				else: _do_throw(f)
			elif pr.spec and f.meter >= 50.0:
				_start_move(f, "spec")
			elif pr.kick:
				_start_move(f, "heavy")
			elif pr.punch:
				_start_move(f, "clight" if f.crouch else "light")
			elif pr.jump and not f.crouch:
				f.vy = -float(c.jump) * S; f.y = FLOOR - 2.0; f.st = "jump"; f.vx = dirn
			elif dirn != 0:
				if not f.crouch:
					f.x += dirn * float(c.speed) * S * dt * (1.0 if dirn == f.face else 0.8)
					f.st = "walk"; f.wfwd = dirn == f.face; f.walk_t += dt
				else: f.st = "crouch"
			else: f.st = "crouch" if f.crouch else "idle"
		else:
			f.st = "jump"
			if f.vx != 0.0: f.x += f.vx * float(c.speed) * S * dt
			if pr.punch and f.mv.is_empty(): _start_move(f, "light")
	f.x = clampf(f.x, WALL, W - WALL)
	if f.st != "walk": f.walk_t = 0.0

func _push_apart() -> void:
	if absf(p.x - e.x) < 56 * S and not p.air() and not e.air():
		var d := (56 * S - absf(p.x - e.x)) / 2.0
		if p.x < e.x: p.x -= d; e.x += d
		else: p.x += d; e.x -= d
	p.x = clampf(p.x, WALL, W - WALL); e.x = clampf(e.x, WALL, W - WALL)

func _spawn_props() -> void:
	props.clear(); debris.clear()
	if arena_id == "street":
		var L := [{"k": "pipe", "x": 400.0, "w": 80.0, "h": 20.0, "hp": 99, "vx": 0.0}, {"k": "crate", "x": 330.0, "w": 56.0, "h": 56.0, "hp": 2, "vx": 0.0}, {"k": "barrel", "x": 470.0, "w": 50.0, "h": 68.0, "hp": 3, "vx": 0.0}, {"k": "crate", "x": 640.0, "w": 56.0, "h": 56.0, "hp": 2, "vx": 0.0}]
		L.shuffle()
		for q in L:
			q.x = (q.x + randf_range(-20, 20)) * S; q.w *= S; q.h *= S; q.dead = false; q.t = 0.0; q.im = ""; q.dw = 0.0
			props.append(q)
	elif arena_id == "metro":
		var M := [["mp_trash", 64], ["mp_bottles", 84], ["mp_crates", 92], ["mp_bench", 110], ["mp_kiosk", 100], ["mp_sign", 70]]
		M.shuffle()
		var X := [250.0, 400.0, 550.0]
		X.shuffle()
		for i in range(3):
			props.append({"k": "pipe", "im": M[i][0], "dw": float(M[i][1]), "x": (X[i] + randf_range(-20, 20)) * S, "w": 80.0 * S, "h": 20.0 * S, "hp": 99, "vx": 0.0, "dead": false, "t": 0.0})

func _break_prop(q: Dictionary, f: F) -> void:
	q.dead = true
	var isc: bool = q.k == "crate"
	debris.append({"im": "prop_crate_br" if isc else "prop_barrel_br", "x": q.x, "w": (90.0 if isc else 100.0) * S, "l": 1.6})
	fx("dust", Vector2(q.x, FLOOR - 40), 1.2, 0.4)
	shake = max(shake, 0.5); sfx("kick")
	if isc:
		f.hp = min(f.maxhp, f.hp + 70.0); _text(f, "+70 HP", Color("6fe07a"), 24)
	else:
		f.meter = min(100.0, f.meter + 30.0); _text(f, "+30 METER", Color("b58bff"), 22)

func _throw_pipe(f: F) -> void:
	var im: String = f.wim
	var dw: float = f.wdw
	f.weapon = 0
	mv_seq += 1
	f.mv = {"name": "throw", "m": {"su": 0.05, "ac": 0.05, "re": 0.3}, "t": 0.0, "id": mv_seq}
	f.hit = true; f.st = "grab"; f.thr_ok = false; f.t = 0.0
	sfx("whoosh")
	props.append({"k": "pipeT", "x": f.x + f.face * 50 * S, "w": 80.0 * S, "h": 20.0 * S, "hp": 9, "vx": f.face * 820.0 * S, "own": f, "t": 0.0, "im": im, "dw": dw, "dead": false})

func _update_props(dt: float) -> void:
	for f in [p, e]:
		var o: F = e if f == p else p
		if f.mv.is_empty() or f.mv.name in ["throw", "sup"] or f.mv.m.get("proj", false) or f.pHit: continue
		var m: Dictionary = f.mv.m
		var t: float = f.mv.t
		if t >= m.su and t < m.su + m.ac:
			var hb0 := _hitbox(f)
			var hb := Rect2(hb0.position.x, hb0.position.y, hb0.size.x, maxf(hb0.size.y, FLOOR - hb0.position.y))
			for q in props:
				if q.dead or q.k == "pipe" or q.k == "pipeT": continue
				if hb.intersects(Rect2(q.x - q.w / 2, FLOOR - q.h, q.w, q.h)):
					f.pHit = true
					var strong: bool = f.mv.name == "heavy" or f.mv.name == "spec"
					q.hp -= 2 if strong else 1
					sfx("block"); fx("dust", Vector2(q.x, FLOOR - 40), 0.6, 0.3)
					if q.k == "barrel" and strong and q.hp > 0:
						q.vx = f.face * 560.0 * S; q.own = f; q.t = 0.0
					if q.hp <= 0: _break_prop(q, f)
					break
	for q in props:
		if q.dead or q.k != "pipeT": continue
		q.x += q.vx * dt; q.t += dt
		var d: F = e if q.own == p else p
		if d.st != "ko" and Rect2(q.x - 40 * S, FLOOR - 140 * S, 80 * S, 40 * S).intersects(_hurtbox(d)):
			q.dead = true
			var mvp: Dictionary = MV.sup.duplicate(); mvp.dmg = 105; mvp.hs = 0.5; mvp.push = 200; mvp.stop = 0.1
			_apply_hit(q.own, d, mvp, "heavy")
		elif q.x < 20 or q.x > W - 20 or q.t > 1.2: q.dead = true
	for q in props:
		if q.dead or q.vx == 0.0 or q.k == "pipeT": continue
		q.x += q.vx * dt; q.vx *= pow(0.992, dt * 60.0); q.t += dt
		var d2: F = e if q.own == p else p
		if not d2.air() and Rect2(q.x - q.w / 2, FLOOR - q.h, q.w, q.h).intersects(_hurtbox(d2)) and d2.st != "ko":
			var mvb: Dictionary = MV.sup.duplicate(); mvb.dmg = 90; mvb.hs = 0.5; mvb.push = 160; mvb.stop = 0.1
			_apply_hit(q.own, d2, mvb, "heavy")
			q.dead = true
			fx("dust", Vector2(q.x, FLOOR - 40), 1.0, 0.4)
		elif q.x < 40 * S or q.x > W - 40 * S or q.t > 1.8 or absf(q.vx) < 40.0:
			q.dead = true
			fx("dust", Vector2(q.x, FLOOR - 40), 1.0, 0.4)
	for q in debris: q.l -= dt
	debris = debris.filter(func(q): return q.l > 0)
	for f in [p, e]:
		if f.weapon > 0 or not f.mv.is_empty() or f.air() or f.stun > 0 or f.st == "ko": continue
		for q in props:
			if q.k == "pipe" and not q.dead and absf(q.x - f.x) < 45 * S:
				q.dead = true; f.weapon = 4; f.wim = q.im; f.wdw = q.dw if q.dw > 0 else 86.0
				sfx("block")
	props = props.filter(func(q): return not q.dead)

func _draw_props() -> void:
	for q in debris:
		var tx: Texture2D = ptex[q.im]
		var w: float = q.w; var h: float = w * tx.get_height() / tx.get_width()
		draw_texture_rect(tx, Rect2(q.x - w / 2, FLOOR + 4 - h, w, h), false, Color(1, 1, 1, minf(1.0, q.l * 2)))
	for q in props:
		var key: String = q.im if q.im != "" else "prop_" + ("pipe" if q.k == "pipeT" else q.k)
		var tx: Texture2D = ptex[key]
		var dw: float
		if q.k == "pipe" or q.k == "pipeT": dw = (q.dw if q.dw > 0 else 86.0) * S
		elif q.k == "barrel": dw = q.w * 1.05
		else: dw = q.w * 1.15
		var dh: float = dw * tx.get_height() / tx.get_width()
		if q.k != "pipeT": draw_circle(Vector2(q.x, FLOOR + 2), q.w * 0.5, Color(0, 0, 0, 0.3))
		if q.k == "pipe":
			var gl := 0.25 + 0.15 * sin(Time.get_ticks_msec() / 150.0)
			draw_circle(Vector2(q.x, FLOOR - dh / 2), dw * 0.45, Color(1, 0.84, 0.3, gl))
			draw_texture_rect(tx, Rect2(q.x - dw / 2, FLOOR - 6 - dh, dw, dh), false)
		elif q.k == "pipeT":
			draw_set_transform(Vector2(q.x, FLOOR - 120 * S), q.t * signf(q.vx) * 20.0, Vector2.ONE)
			draw_texture_rect(tx, Rect2(-dw / 2, -dh / 2, dw, dh), false)
			draw_set_transform(Vector2.ZERO)
		elif q.k == "barrel" and q.vx != 0.0:
			draw_set_transform(Vector2(q.x, FLOOR - q.h / 2), q.t * signf(q.vx) * 14.0, Vector2.ONE)
			draw_texture_rect(tx, Rect2(-dw / 2, -dh / 2, dw, dh), false)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect(tx, Rect2(q.x - dw / 2, FLOOR + 3 - dh, dw, dh), false)

func _draw_weapon(f: F) -> void:
	if f.weapon <= 0: return
	var key: String = f.wim if f.wim != "" else "prop_pipe"
	var tx: Texture2D = ptex[key]
	var hw: float = (f.wdw * 0.8 if f.wim != "" else 86.0) * S
	var hh: float = hw * tx.get_height() / tx.get_width()
	var rot: float = -0.6
	if not f.mv.is_empty(): rot = -0.9 + minf(1.0, f.mv.t * 6.0) * 1.6
	draw_set_transform(Vector2(f.x + f.face * 52 * S, f.y - 125 * S), rot * f.face, Vector2(f.face, 1))
	if f.wim != "": draw_texture_rect(tx, Rect2(-hw / 2 + 8, -hh / 2, hw, hh), false)
	else: draw_texture_rect(tx, Rect2(-hw / 2 - 8, -12, hw, hh), false)
	draw_set_transform(Vector2.ZERO)

func _update_projs(dt: float) -> void:
	for pr in projs:
		pr.x += pr.vx * dt; pr.life -= dt; pr.t += dt
		var d: F = e if pr.own == p else p
		var half: float = 25.0 * pr.sz * S
		var hb := Rect2(pr.x - half, pr.y - half, half * 2, half * 2)
		if hb.intersects(_hurtbox(d)) and d.st != "ko":
			pr.life = 0.0
			var mv: Dictionary = MV.sup.duplicate()
			mv.dmg = float(mv.dmg) * pr.dm; mv.hs = float(mv.hs) + pr.hs
			_apply_hit(pr.own, d, mv, "sup")

func _av(k: String) -> Texture2D:
	if not avt.has(k):
		var path := "res://arenas/av/%s.webp" % k
		avt[k] = load(path) if ResourceLoader.exists(path) else null
	return avt[k]

func _draw_bg() -> void:
	if scene != "fight": return
	bg.draw_set_transform(cam_off)
	bg.draw_texture_rect(arenas[arena_id], Rect2(0, 0, W, 540), false)
	var A: Dictionary = AFX.get(arena_id, {})
	if A.is_empty(): return
	var now := Time.get_ticks_msec()
	var fr := int(now / 125.0) % 8
	for L in A.layers:
		var tx := _av(L.k)
		if tx == null: continue
		bg.draw_texture_rect_region(tx, Rect2(L.x * S, L.y * S, L.w * S, L.h * S), Rect2(0, fr * L.h, L.w, L.h))
	if A.has("statics"):
		for L in A.statics:
			var tx2 := _av(L.k)
			if tx2 != null: bg.draw_texture_rect(tx2, Rect2(L.x * S, L.y * S, L.w * S, L.h * S), false)
	for k in A.dust:
		var tx3 := _av(k)
		if tx3 == null: continue
		var sp: float = (4.0 if k.contains("far") else 9.0) * 10.0 / 1000.0 * now
		var o: float = fmod(sp, 800.0)
		bg.draw_texture_rect(tx3, Rect2(o * S, 0, 800 * S, 450 * S), false, Color(1, 1, 1, 0.8))
		bg.draw_texture_rect(tx3, Rect2((o - 800) * S, 0, 800 * S, 450 * S), false, Color(1, 1, 1, 0.8))

func _draw_add() -> void:
	if scene != "fight": return
	addl.draw_set_transform(cam_off)
	var A: Dictionary = AFX.get(arena_id, {})
	var now := Time.get_ticks_msec()
	if arena_id == "boss" or arena_id == "arena":
		var ftx: Texture2D = fxtex["fireloop"]
		var ffr := int(now / 83.0) % 8
		var by := (240.0 if arena_id == "boss" else 216.0) * S
		for bx in [58.0, 742.0]:
			addl.draw_texture_rect_region(ftx, Rect2(bx * S - 70 * S, by - 140 * S, 140 * S, 140 * S), Rect2(ffr * 192, 0, 192, 192), Color(1, 1, 1, 0.6))
	if A.is_empty(): return
	if A.has("torch"):
		var tt := _av(A.torch.k)
		if tt != null:
			var tf := int(now / 83.0) % 8
			for pp in A.torch.p:
				addl.draw_texture_rect_region(tt, Rect2((pp[0] - 13) * S, (pp[1] - 40) * S, 26 * S, 40 * S), Rect2(tf * 26, 0, 26, 40))
	if A.has("lights"):
		var lt := _av(A.lights)
		if lt != null:
			var k := int(now / 100.0) % 32
			addl.draw_texture_rect_region(lt, Rect2(0, 0, 800 * S, 450 * S), Rect2((k % 8) * 400, (k / 8) * 225, 400, 225), Color(1, 1, 1, 0.8))
	if A.has("glow"):
		var gt := _av(A.glow)
		if gt != null:
			var ga := 0.6 + 0.4 * (sin(now / 80.0) * 0.5 + 0.5) * (0.7 + 0.3 * sin(now / 37.0))
			addl.draw_texture_rect(gt, Rect2(0, 0, 800 * S, 450 * S), false, Color(1, 1, 1, ga))
	if A.has("flash"):
		var ft := _av(A.flash)
		if ft != null:
			if now > afx_nx:
				afxf.append({"x": 60 + randf() * 680, "y": 130 + randf() * 180, "t": now})
				afx_nx = now + 200 + int(randf() * 400)
			for i in range(afxf.size() - 1, -1, -1):
				var fe: Dictionary = afxf[i]
				var ff := int((now - fe.t) / 80.0)
				if ff >= 6: afxf.remove_at(i); continue
				addl.draw_texture_rect_region(ft, Rect2((fe.x - 24) * S, (fe.y - 24) * S, 48 * S, 48 * S), Rect2(ff * 48, 0, 48, 48))

func _draw() -> void:
	for g in [gt_num, gt_combo, gt_cut, gt_name, gt_menu]: g.items.clear(); g.queue_redraw()
	add_l.queue_redraw(); flash_l.queue_redraw(); tint_l.queue_redraw()
	flash_draws.clear(); tint_draws.clear()
	if scene != "fight": _draw_menu(); return
	if probe_pose:
		_draw_fighter(p); _draw_fighter(e)
		return
	var off := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 8
	cam_off = off
	draw_set_transform(off)
	draw_rect(Rect2(0, 0, W, 90), Color(0, 0, 0, 0.35))
	_draw_props()
	if walktest:
		for tx in range(0, int(W), 60):
			draw_line(Vector2(tx, FLOOR), Vector2(tx, FLOOR + 22), Color(1, 1, 0), 2); draw_string(ThemeDB.fallback_font, Vector2(tx + 3, FLOOR + 40), str(tx), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 0))
	_draw_fighter(p); _draw_fighter(e)
	_draw_weapon(p); _draw_weapon(e)
	for pr in projs:
		var pt: Texture2D = fxtex["fireburst"]
		var pf: int = int(pr.t * 20) % 10
		draw_set_transform(Vector2(pr.x, pr.y), 0, Vector2(1 if pr.vx > 0 else -1, 1))
		draw_texture_rect_region(pt, Rect2(-100 * pr.sz, -100 * pr.sz, 200 * pr.sz, 200 * pr.sz), Rect2(pf * 192, 0, 192, 192))
		draw_set_transform(Vector2.ZERO)
	for q in fxs:
		if q.k == "ice": continue  # drawn above the cut-in banner, see _draw_ice_top
		var dly: float = float(q.get("delay", 0.0))
		if q.t < dly: continue
		var tt: float = q.t - dly
		var u: float = clampf(tt / q.dur, 0.0, 1.0)
		var ft: Texture2D = fxtex[q.k]
		var nfr: int = int(ft.get_width() / 192)
		var fi: int = mini(nfr - 1, int(u * nfr))
		var sz: float = 192.0 * q.sc
		if q.k == "smoke":
			# ground impact smoke: three single-lobe puffs of the sheet gathered into one soft mass sitting on the floor at the impact point
			var s_in: float = clampf(tt / 0.12, 0.0, 1.0)
			var sa: float = s_in * pow(1.0 - u, 0.75) * 0.95
			var fs: int = clampi(2 + int(u * 4.0), 0, nfr - 1)
			var sy: float = q.pos.y - sz * 0.03 * u
			var puffs := [[Vector2(0.0, 0.0), 190.0, 112.0, 0.07, 0.85], [Vector2(-104.0, 6.0), 132.0, 82.0, 0.08, 0.70], [Vector2(100.0, 4.0), 126.0, 78.0, 0.065, 0.70]]
			for pf2 in puffs:
				var po: Vector2 = pf2[0]
				var pw: float = float(pf2[1])
				var ph2: float = float(pf2[2])
				var pc: float = float(pf2[3])
				var pa: float = sa * float(pf2[4])
				draw_texture_rect_region(ft, Rect2(q.pos.x + po.x - pw / 2, sy + po.y - ph2 / 2, pw, ph2), Rect2(fs * 192 + 45, 76, 68, 82), Color(pc, pc * 0.97, pc * 0.95, pa))
			continue
		if q.k == "gustout":
			# landing gust: brighter core, one fast fade and a slight upward drift so it reads as air
			var ga: float = pow(1.0 - u, 1.6)
			var gy: float = q.pos.y - 16.0 * u
			draw_texture_rect_region(ft, Rect2(q.pos.x - sz / 2, gy - sz / 2, sz, sz), Rect2(fi * 192, 0, 192, 192), Color(1, 1, 1, ga))
			var cs: float = sz * 0.55
			draw_texture_rect_region(ft, Rect2(q.pos.x - cs / 2, gy - cs / 2, cs, cs), Rect2(fi * 192, 0, 192, 192), Color(1, 1, 1, ga * 0.75))
			continue
		if q.get("flip", 1) < 0:
			draw_set_transform(Vector2(q.pos.x * 2, 0), 0, Vector2(-1, 1))
			draw_texture_rect_region(ft, Rect2(q.pos.x - sz / 2, q.pos.y - sz / 2, sz, sz), Rect2(fi * 192, 0, 192, 192))
			draw_set_transform(Vector2.ZERO)
			continue
		if q.col.a > 0.0:
			tint_draws.append({"tex": ft, "rect": Rect2(q.pos.x - sz / 2, q.pos.y - sz / 2, sz, sz), "src": Rect2(fi * 192, 0, 192, 192), "col": q.col})
			continue
		draw_texture_rect_region(ft, Rect2(q.pos.x - sz / 2, q.pos.y - sz / 2, sz, sz), Rect2(fi * 192, 0, 192, 192))
	for q in texts:
		draw_string(ThemeDB.fallback_font, Vector2(q.x - 40, q.y), q.s, HORIZONTAL_ALIGNMENT_CENTER, 80, q.sz, q.c)
	draw_set_transform(Vector2.ZERO)
	if not cel_on: _hud()
	if paused: _draw_pause()

func _pick(f: F) -> Array:
	# returns [texture name, x lunge, y offset]
	var el := -f.t
	match f.st:
		"idle": return ["kick_0" if int(f.anim_t * 3) % 2 == 0 else "kick_5", 0, 0]
		"walk": return ["kick_0" if int(f.anim_t * 8) % 2 == 0 else "kick_5", 0, -abs(sin(f.anim_t * 10)) * 6]
		"jump":
			if f.vy < -300: return ["jump_2", 0, 0]
			if f.vy < 0: return ["jump_3", 0, 0]
			return ["jump_4", 0, 0]
		"punch":
			var lunge := 30.0 if el > 0.05 and el < 0.16 else 8.0
			return ["jump_4" if false else "kick_5", lunge, 0]
		"kick":
			var tot: float = f.mv.m.su + f.mv.m.ac + f.mv.m.re if not f.mv.is_empty() else 0.44
			var fr := clampi(int(el / tot * 6.0), 0, 5)
			return ["kick_%d" % fr, 0, 0]
		"grab":
			if f.thr_ok: return ["yassin_throw_%d" % clampi(int(el / 0.5 * 6.0), 0, 5), 0, 0]
			return ["yassin_grab_%d" % clampi(int(el / 0.25 * 4.0), 0, 3), 0, 0]
		"grabbing": return ["yassin_throw_%d" % clampi(2 + int(el / 0.4 * 4.0), 2, 5), 0, 0]
		"crouch": return ["yassin_crouch_%d" % (clampi(int(f.cs / 0.07), 0, 3) if f.cs < 0.3 else 4), 0, 0]
		"low":
			var tl: float = f.mv.m.su + f.mv.m.ac + f.mv.m.re if not f.mv.is_empty() else 0.4
			return ["yassin_lowkick_%d" % clampi(int(el / tl * 6.0), 0, 5), 0, 0]
		"spec":
			var tu: float = f.mv.m.su + f.mv.m.ac + f.mv.m.re if not f.mv.is_empty() else 0.5
			return ["yassin_upper_%d" % clampi(int(el / tu * 6.0), 0, 5), 0, 0]
		"sup":
			var tsu: float = f.mv.m.su + f.mv.m.ac + f.mv.m.re if not f.mv.is_empty() else 1.0
			return ["yassin_sphinx_%d" % clampi(int(el / tsu * 8.0), 0, 7), 0, 0]
		"dash": return ["kick_0", 0, 0]
		"getup": return ["ko_4", 0, 0]
		"block": return ["block_3", 0, 0]
		"hit": return ["hit_1" if f.t > 0.12 else "hit_2", 0, 0]
		"grabbed": return ["hit_2", 0, 0]
		"thrown": return ["ko_2" if f.vy < 0 else "ko_3", 0, 0]
		"ko":
			var fr2 := clampi(int(f.anim_t * 7), 1, 4)
			return ["ko_%d" % fr2, 0, 0]
		"win": return ["win_%d" % clampi(2 + int(f.anim_t * 4), 2, 5), 0, 0]
	return ["kick_0", 0, 0]

func _draw_fighter(f: F) -> void:
	if win_ov() and f.st == "win": return
	if f.cid != "yassin" and CH.has(f.cid):
		_draw_char(f); return
	draw_circle(Vector2(f.x, FLOOR + 8), 34, Color(0, 0, 0, 0.35))
	if yassin_jump and newanim != null and f.cid == "yassin" and newanim.has_anim("jump") and not (pt_name != "" and f == p):
		# visual only: the engine owns the jump physics and the landing; frames follow the existing vy and a landing timer
		if f.jprev == "jump" and f.st != "jump": f.jlnd = 0.0
		else: f.jlnd += get_process_delta_time()
		f.jprev = f.st
		var jfr := -1
		if f.st == "jump" and f.mv.is_empty():
			var vj: float = float(f.c.jump) * S
			var jp: float = clampf((f.vy + vj) / (2.0 * vj), 0.0, 1.0)   # 0 at takeoff, 0.5 at apex, 1 at touchdown
			if jp < 0.05: jfr = 0
			elif jp < 0.2: jfr = 1
			elif jp < 0.38: jfr = 2
			elif jp < 0.47: jfr = 3
			elif jp < 0.58: jfr = 4
			elif jp < 0.8: jfr = 5
			else: jfr = 6
		elif f.st == "idle" and f.mv.is_empty() and f.jlnd < 0.2:
			jfr = 7 if f.jlnd < 0.05 else (8 if f.jlnd < 0.12 else 9)
		if jfr >= 0:
			var jc: AnimReader.AnimClip = newanim.anims["jump"]
			var jns: float = newanim.game_scale
			draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * jns, jns))
			draw_texture_rect_region(jc.texture, Rect2(-jc.pivot.x, -jc.pivot.y, 1024, 768), jc.src_rect(jfr))
			draw_set_transform(Vector2.ZERO)
			return
	if newanim != null and f.cid == "yassin" and f.st == "idle" and newanim.has_anim("idle") and not (pt_name != "" and f == p):
		var ac: AnimReader.AnimClip = newanim.anims["idle"]
		var ns: float = newanim.game_scale
		draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * ns, ns))
		draw_texture_rect_region(ac.texture, Rect2(-ac.pivot.x, -ac.pivot.y, 1024, 768), ac.src_rect(ac.frame_at(f.anim_t)))
		draw_set_transform(Vector2.ZERO)
		return
	if yassin_back and newanim != null and f.cid == "yassin" and f.st == "walk" and not f.wfwd and newanim.has_anim("walk_backward") and not (pt_name != "" and f == p):
		var bc: AnimReader.AnimClip = newanim.anims["walk_backward"]
		var bns: float = newanim.game_scale
		draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * bns, bns))
		draw_texture_rect_region(bc.texture, Rect2(-bc.pivot.x, -bc.pivot.y, 1024, 768), bc.src_rect(bc.frame_at(f.walk_t)))
		draw_set_transform(Vector2.ZERO)
		return
	if (walkanim or yassin_walk) and newanim != null and f.cid == "yassin" and f.st == "walk" and f.wfwd and newanim.has_anim("walk_forward") and not (pt_name != "" and f == p):
		var wc: AnimReader.AnimClip = newanim.anims["walk_forward"]
		var wns: float = newanim.game_scale
		draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * wns, wns))
		draw_texture_rect_region(wc.texture, Rect2(-wc.pivot.x, -wc.pivot.y, 1024, 768), wc.src_rect(wc.frame_at(f.walk_t)))
		draw_set_transform(Vector2.ZERO)
		return
	if yassin_punch and newanim != null and f.cid == "yassin" and f.st == "punch" and String(f.mv.get("name", "")) == "light" and newanim.has_anim("light_punch") and not (pt_name != "" and f == p):
		var pc: AnimReader.AnimClip = newanim.anims["light_punch"]
		var pns: float = newanim.game_scale
		var pm: Dictionary = f.mv.m
		var ptm: float = f.mv.t
		var pfr: int   # impact pose (f5, index 4) covers the live-hit window exactly; engine owns timing
		if ptm < pm.su: pfr = clampi(int(ptm / pm.su * 4.0), 0, 3)
		elif ptm < pm.su + pm.ac: pfr = 4
		else: pfr = clampi(5 + int((ptm - pm.su - pm.ac) / pm.re * 2.0), 5, 6)
		draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * pns, pns))
		draw_texture_rect_region(pc.texture, Rect2(-pc.pivot.x, -pc.pivot.y, 1024, 768), pc.src_rect(pfr))
		draw_set_transform(Vector2.ZERO)
		return
	if yassin_heavy and newanim != null and f.cid == "yassin" and f.st == "kick" and String(f.mv.get("name", "")) == "heavy" and newanim.has_anim("heavy_kick") and not (pt_name != "" and f == p):
		var hc: AnimReader.AnimClip = newanim.anims["heavy_kick"]
		var hns: float = newanim.game_scale
		var hm: Dictionary = f.mv.m
		var htm: float = f.mv.t
		var hfr: int   # startup f1-4, full-extension f5 covers the live-hit window, recovery f6-10; engine owns timing
		if htm < hm.su: hfr = clampi(int(htm / hm.su * 4.0), 0, 3)
		elif htm < hm.su + hm.ac: hfr = 4
		else: hfr = clampi(5 + int((htm - hm.su - hm.ac) / hm.re * 5.0), 5, 9)
		draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * hns, hns))
		draw_texture_rect_region(hc.texture, Rect2(-hc.pivot.x, -hc.pivot.y, 1024, 768), hc.src_rect(hfr))
		draw_set_transform(Vector2.ZERO)
		return
	if yassin_clow and newanim != null and f.cid == "yassin" and f.st == "low" and String(f.mv.get("name", "")) == "clight" and newanim.has_anim("crouch_light") and not (pt_name != "" and f == p):
		var cc: AnimReader.AnimClip = newanim.anims["crouch_light"]
		var cns: float = newanim.game_scale
		var cm: Dictionary = f.mv.m
		var ctm: float = f.mv.t
		var cfr: int   # impact pose (f4, index 3) covers the live-hit window exactly; engine owns timing
		if ctm < cm.su: cfr = clampi(int(ctm / cm.su * 3.0), 0, 2)
		elif ctm < cm.su + cm.ac: cfr = 3
		else: cfr = clampi(4 + int((ctm - cm.su - cm.ac) / cm.re * 3.0), 4, 6)
		draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * cns, cns))
		draw_texture_rect_region(cc.texture, Rect2(-cc.pivot.x, -cc.pivot.y, 1024, 768), cc.src_rect(cfr))
		draw_set_transform(Vector2.ZERO)
		return
	if yassin_crouch and newanim != null and f.cid == "yassin" and newanim.has_anim("crouch") and not (pt_name != "" and f == p):
		var kfr := -1   # cells 1-3 enter, 4-5 hold pair, 6-7 exit; visual only, engine timing untouched
		if f.st == "crouch":
			if f.lowt < 0.45 or f.cs >= 0.3: kfr = 3 + (int(f.anim_t * 2.5) % 2)
			else: kfr = clampi(int(f.cs / 0.1), 0, 2)
		elif f.st == "idle" and f.cxt < 0.14: kfr = clampi(5 + int(f.cxt / 0.07), 5, 6)
		if kfr >= 0:
			var kc: AnimReader.AnimClip = newanim.anims["crouch"]
			var kns: float = newanim.game_scale
			draw_set_transform(Vector2(f.x, f.y), 0, Vector2(f.face * kns, kns))
			draw_texture_rect_region(kc.texture, Rect2(-kc.pivot.x, -kc.pivot.y, 1024, 768), kc.src_rect(kfr))
			draw_set_transform(Vector2.ZERO)
			return
	var pk := _pick(f)
	if pt_name != "" and f == p:
		pt_t += get_process_delta_time(); pk = ["%s_%d" % [pt_name, int(pt_t * 2.5) % pt_n], 0, 0]
	var key: String = pk[0]
	if sprites.has(key):
		var tex: Texture2D = sprites[key]
		var H := 340.0
		var w := tex.get_width() * H / tex.get_height()
		var ground := 620.0 / 672.0 * H
		var xs := f.x + Vector2.ZERO.x
		var tint := _tint(p_id) if f == p else _tint(e_id)
		var top := f.y - ground + float(pk[2])
		if key in HIT_FIT and not nohitfit:
			var fit := _hit_fit(key)
			if not fit.is_empty():
				w = float(fit.w); H = float(fit.h)
				top = f.y - ground - float(fit.rise) + float(pk[2])
		draw_set_transform(Vector2(f.x + float(f.face) * float(pk[1]), 0), 0, Vector2(f.face, 1))
		draw_texture_rect(tex, Rect2(-w / 2, top, w, H), false, tint)
		if f.flash > 0.0: flash_draws.append({"tex": tex, "rect": Rect2(-w / 2, top, w, H), "xf": Transform2D(0.0, Vector2(f.face, 1), 0.0, Vector2(f.x + float(f.face) * float(pk[1]), 0))})
		draw_set_transform(Vector2.ZERO)
		return
	draw_rect(Rect2(f.x - 18, f.y - 110, 36, 110), f.color)

func _anim_key(f: F) -> String:
	match f.st:
		"idle": return "idle"
		"walk": return "walk"
		"jump", "thrown": return "jump" if f.st == "jump" else "hit"
		"punch": return "punch"
		"kick": return "kick"
		"grab", "grabbing": return "grab"
		"block": return "block"
		"hit", "grabbed": return "hit"
		"ko": return "ko"
		"win": return "win"
	return "idle"

var _hudc := {}
func _hudi(n: String) -> Texture2D:
	if not _hudc.has(n): _hudc[n] = load("res://ui/hud/%s.png" % n)
	return _hudc[n]

var _bebas_f: Font = null
func _bebas() -> Font:
	if _bebas_f == null: _bebas_f = load("res://ui/bebas.ttf")
	return _bebas_f

var _teko_f: Font = null
func _teko() -> Font:
	if _teko_f == null:
		var fv := FontVariation.new(); fv.base_font = load("res://ui/teko.woff2"); fv.variation_opentype = {2003265652: 700}
		_teko_f = fv
	return _teko_f

var perfect_flag := false
var cut_t := 0.0
var cut_d := 0.55
var cut_f: F = null
var cut_sup := false
var cut_tex: Texture2D = null
var cut_name := ""
var _cutyas: Texture2D = null

func _cut_start(f: F, name: String) -> void:
	cut_sup = name == "sup"; cut_f = f; cut_d = 0.95 if cut_sup else 0.55; cut_t = cut_d
	cut_name = (str(f.c.get("sup", "")) if cut_sup else str(f.c.get("sp2", {}).get("n", ""))).to_upper()
	cut_tex = busts.get(f.cid, null)
	if f.cid == "yassin" and cut_sup:
		if _cutyas == null: _cutyas = load("res://ui/yassin_cutin_sphinx.png")
		cut_tex = _cutyas

func _draw_ice_top() -> void:
	for q in fxs:
		if q.k != "ice": continue
		var ft: Texture2D = fxtex["ice"]
		var fi: int = mini(7, int(q.t / q.dur * 8))
		var sz: float = 192.0 * q.sc
		draw_set_transform(Vector2(q.pos.x * 2, 0) if q.flip < 0 else Vector2.ZERO, 0, Vector2(-1 if q.flip < 0 else 1, 1))
		draw_texture_rect_region(ft, Rect2(q.pos.x - sz / 2, q.pos.y - sz / 2, sz, sz), Rect2(fi * 192, 0, 192, 192))
		draw_set_transform(Vector2.ZERO)

func _draw_cut() -> void:
	if cut_t <= 0.0 or cut_f == null: return
	var u := 1.0 - cut_t / cut_d
	var left := cut_f == p
	var c1 := Color("ffd54a") if cut_sup else Color("7fe4ff")
	var c2 := Color("ff3b2a") if cut_sup else Color("2a6bff")
	var vig := clampf(u / 0.15, 0, 1) if u < 0.8 else clampf((1.0 - u) / 0.2, 0, 1)
	draw_rect(Rect2(0, 0, W, 540), Color(0, 0, 0, 0.45 * vig))
	var bsx := clampf(u / 0.18, 0, 1); bsx = 1.0 - pow(1.0 - bsx, 3)
	var bal := 1.0 if u < 0.8 else clampf((1.0 - u) / 0.2, 0, 1)
	var cy := 540 * 0.5
	var bh := 540 * 0.32
	# skewed band (skewY -4deg around left edge, origin at x=-10%)
	var x0 := -W * 0.1; var x1 := W * 1.1
	var xe := x0 + (x1 - x0) * bsx
	var sk := -tan(deg_to_rad(4.0))
	var pts := PackedVector2Array([Vector2(x0, cy - bh / 2), Vector2(xe, cy - bh / 2 + (xe - x0) * sk), Vector2(xe, cy + bh / 2 + (xe - x0) * sk), Vector2(x0, cy + bh / 2)])
	var cl := PackedColorArray([Color(c2, 0.8 * bal), Color(c2, 0.8 * bal), Color(c2, 0.8 * bal), Color(c2, 0.8 * bal)])
	var cm := Color(c1, 0.67 * bal)
	cl[1] = cm; cl[2] = cm
	draw_polygon(pts, cl)
	draw_line(pts[0], pts[1], Color(c1, bal), 4); draw_line(pts[3], pts[2], Color(c1, bal), 4)
	# speed lines
	if u > 0.1 and u < 0.85:
		var off := fmod(Time.get_ticks_msec() * 0.4, 80.0)
		var xx := x0 - off
		while xx < xe:
			var ya := cy - bh / 2 + (xx - x0) * sk; draw_line(Vector2(xx, ya), Vector2(xx, ya + bh), Color(1, 1, 1, 0.3 * bal), 1.5)
			xx += 40.0
	# face
	var fu := clampf(u / 0.2, 0, 1); var fe := 1.0 - pow(1.0 - fu, 3)
	var fa := 1.0 if u < 0.82 else clampf((1.0 - u) / 0.18, 0, 1)
	if cut_tex != null:
		var fh := minf(540 * (0.62 if cut_sup else 0.5), 400.0 * 1.2 / 1.2)
		var asp := float(cut_tex.get_width()) / float(cut_tex.get_height())
		var fw := fh * (asp if (cut_f.cid == "yassin" and cut_sup) else 0.82)
		var tx := 0.06 * W if left else W - 0.06 * W - fw
		var from := (-0.8 if left else 0.8) * W
		tx += from * (1.0 - fe)
		var src := Rect2(0, 0, cut_tex.get_width(), cut_tex.get_height())
		if not (cut_f.cid == "yassin" and cut_sup): src = Rect2(0, cut_tex.get_height() * 0.0, cut_tex.get_width(), cut_tex.get_height())
		draw_texture_rect_region(cut_tex, Rect2(tx, 540 * 0.70 - fh, fw, fh), src, Color(1, 1, 1, fa))
	# name
	var nu := clampf((u - 0.12) / 0.16, 0, 1); var na := (1.0 if u < 0.82 else clampf((1.0 - u) / 0.18, 0, 1)) * nu
	var nsz := 92
	var tf := _teko()
	var nw := W * 0.55
	var nxx := (W - nw - 0.06 * W) if left else 0.06 * W
	var slide := (1.0 - nu) * (0.4 * W) * (1.0 if left else -1.0)
	var al2 := HORIZONTAL_ALIGNMENT_RIGHT if left else HORIZONTAL_ALIGNMENT_LEFT
	var kx := -tan(deg_to_rad(8.0))
	var xf := Transform2D(Vector2(1, sk), Vector2(kx, 1), Vector2(0, cy - sk * x0))
	draw_set_transform_matrix(xf)
	draw_string_outline(tf, Vector2(nxx + slide, 26), cut_name, al2, nw, nsz, 8, Color(0.1, 0.05, 0.02, na))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_gadd(gt_cut, tf, cut_name, Vector2(nxx + slide, 26), al2, nw, nsz, Color(1, 1, 1, na), xf)
	gt_cut.set_grad(26 - 0.72 * nsz, 26 + 4, [Color.WHITE, c1, c2, c2], Vector4(0.0, 0.55, 1.0, 1.0))
	# flash
	if u < 0.25: draw_rect(Rect2(0, 0, W, 540), Color(1, 1, 1, 0.8 * (1.0 - u / 0.25)))

var _vsbc := {}
func _vsb(id: String) -> Texture2D:
	if not _vsbc.has(id):
		var pth := "res://ui/vsbust/%s.png" % id
		_vsbc[id] = load(pth) if ResourceLoader.exists(pth) else busts.get(id, null)
	return _vsbc[id]

func win_ov() -> bool:
	return state == "over" and not cel_on and over_t > 1.6 and (p.st == "win" or e.st == "win")

func _win_overlay(c: CanvasItem) -> void:
	if state != "over" or scene != "fight" or cel_on or over_t < 1.6: return
	var w: F = p if p.st == "win" else (e if e.st == "win" else null)
	if w == null: return
	var a := clampf((over_t - 1.6) / 0.3, 0, 1)
	c.draw_rect(Rect2(0, 0, W, 540), Color(0, 0, 0, 0.68 * a))
	var cen := Vector2(480, 300)
	for i in 12:
		var ang: float = i * PI / 6.0 + over_t * 0.35
		var p1 := cen + Vector2(cos(ang - 0.09), sin(ang - 0.09)) * 900
		var p2 := cen + Vector2(cos(ang + 0.09), sin(ang + 0.09)) * 900
		c.draw_colored_polygon(PackedVector2Array([cen, p1, p2]), Color(1.0, 0.85, 0.35, 0.06 * a))
	var cols := [Color("ffd54a"), Color("ff3b2a"), Color("7fe4ff"), Color("ff6bd6"), Color("fff6c8"), Color("6fe07a")]
	for i in 44:
		var near: bool = i % 3 == 0
		var spd := (150.0 if near else 90.0) + float((i * 37) % 60)
		var cx2 := fmod(float(i * 67), 960.0) + sin(over_t * 2.0 + i) * (26.0 if near else 14.0)
		var cy2 := fmod(over_t * spd + float(i * 53), 620.0) - 40.0
		var sz := 7.0 if near else 4.0
		var rot := over_t * (3.0 + float(i % 5)) + i
		var col: Color = cols[i % 6]; col.a *= a
		var d1 := Vector2(cos(rot), sin(rot)) * sz
		var d2 := Vector2(-d1.y, d1.x) * sz * 0.55
		var ctr := Vector2(cx2, cy2)
		c.draw_colored_polygon(PackedVector2Array([ctr - d1 - d2, ctr + d1 - d2, ctr + d1 + d2, ctr - d1 + d2]), col)
	if w.cid == "yassin":
		if sprites.has("win_3"):
			var tex: Texture2D = sprites["win_3"]
			var H3 := 340.0 * 1.18
			var w3 := tex.get_width() * H3 / tex.get_height()
			var ground := 620.0 / 672.0 * H3
			c.draw_texture_rect(tex, Rect2(480 - w3 / 2, FLOOR + 26 - ground, w3, H3), false, Color(1, 1, 1, a))
	elif _has(w.cid, w.cid + "_win"):
		var tex := _ctex(w.cid, w.cid + "_win")
		var s3 := _art_scale(w.cid, w.cid + "_win") * 1.18
		var w3 := tex.get_width() * s3; var h3 := tex.get_height() * s3
		c.draw_texture_rect(tex, Rect2(480 - w3 / 2, FLOOR + 26 - h3, w3, h3), false, Color(1, 1, 1, a))
	var bk := "win" if w == p else "lose"
	if titles.has(bk):
		var tx: Texture2D = titles[bk]
		var th := 150.0; var tw: float = tx.get_width() * th / tx.get_height()
		c.draw_texture_rect(tx, Rect2((W - tw) / 2, 70, tw, th), false, Color(1, 1, 1, a))
	if perfect_flag and titles.has("perfect"):
		var pt: Texture2D = titles["perfect"]
		var ph := 96.0; var pw: float = pt.get_width() * ph / pt.get_height()
		c.draw_texture_rect(pt, Rect2((W - pw) / 2, 224, pw, ph), false, Color(1, 1, 1, a))
	var nm := _name_of(w.cid).to_upper()
	var tk2: Font = _teko()
	var nfs := 34
	while nfs > 18 and tk2.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x > 430: nfs -= 2
	var pr := Rect2(480 - (nfs * 0.62 * nm.length() / 2 + 26), 448, nfs * 0.62 * nm.length() + 52, 48)
	pr.size.x = maxf(pr.size.x, 300); pr.position.x = 480 - pr.size.x / 2
	c.draw_rect(pr, Color(0.12, 0.07, 0.03, 0.92 * a))
	c.draw_rect(pr, Color(1.0, 0.82, 0.29, a), false, 3)
	c.draw_string_outline(tk2, Vector2(pr.position.x, pr.position.y + 38), nm, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, nfs, 6, Color(0.08, 0.03, 0.0, a))
	c.draw_string(tk2, Vector2(pr.position.x, pr.position.y + 38), nm, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x, nfs, Color(1.0, 0.76, 0.18, a))
	c.draw_string(ThemeDB.fallback_font, Vector2(0, 526), "tap or Enter to continue", HORIZONTAL_ALIGNMENT_CENTER, W, 20, Color(1, 1, 1, 0.8 * a))

class WinL extends Node2D:
	var host: Node = null
	func _draw() -> void:
		if host != null: host._win_overlay(self)

class FlashL extends Node2D:
	var host: Node = null
	func _draw() -> void:
		if host == null: return
		for it in host.flash_draws:
			draw_set_transform_matrix(it.xf)
			draw_texture_rect(it.tex, it.rect, false, Color(0.38, 0.38, 0.38, 1.0))
		draw_set_transform_matrix(Transform2D.IDENTITY)

class TintL extends Node2D:
	var host: Node = null
	func _draw() -> void:
		if host == null: return
		for it in host.tint_draws:
			draw_texture_rect_region(it.tex, it.rect, it.src, it.col)

class AddL extends Node2D:
	var host: Node = null
	func _draw() -> void:
		if host != null and host.scene == "vs": host._vs_add(self)
		elif host != null and host.cel_on and host.state == "over": host._cel_add(self)

var win_l: WinL
var flash_l: FlashL
var flash_draws: Array = []
var tint_draws: Array = []
var tint_l: TintL
var add_l: AddL
var cel_t := 0.0
var cel_on := false
var over_t := 0.0
var win_cheered := false
var cel_sfx := false
var cel_tex: Array = []
var cel_man: Array = []
var cel_f: F = null
const CEL_LIFT := [-0.5, 21.0, 62.5, 68.5, 82.5, 42.5, 0.0]

func _cel_load() -> void:
	var jf := FileAccess.open("res://sprites/cel/man.json", FileAccess.READ)
	if jf == null: return
	cel_man = JSON.parse_string(jf.get_as_text()).frames
	for i in 12: cel_tex.append(load("res://sprites/cel/cel_%d.png" % i))

func _cel_frame() -> int:
	if cel_t < 0.84: return int(cel_t / 0.14)
	return 6 + mini(5, int((cel_t - 0.84) / 0.22))

func _draw_cel(f: F) -> void:
	cel_f = f
	cel_t += get_process_delta_time()
	f.x = lerpf(f.x, 480.0, minf(1.0, get_process_delta_time() * 5.0))
	draw_circle(Vector2(f.x, FLOOR + 8), 34, Color(0, 0, 0, 0.35))
	var i := _cel_frame()
	var lift := 0.0
	if cel_t < 0.84:
		var u := cel_t / 0.14; var k := int(u)
		lift = lerpf(CEL_LIFT[k], CEL_LIFT[k + 1], u - k)
	cel_lift = lift
	celdim.queue_redraw(); celspr.queue_redraw()
	if cel_t >= 0.84 and not cel_sfx:
		cel_sfx = true
		for pl in sfx_pool:
			if not pl.playing:
				pl.stream = load("res://audio/sfx/suii_crowd.ogg"); pl.volume_db = -2; pl.play(); break
		sfx("slam")
		fx("shock", Vector2(f.x, FLOOR - 20), 2.2, 0.6)
	if cel_t > 0.5 and not titles.has("winner"):
		var tt := cel_t - 0.5
		var pop := 1.0 + maxf(0.0, 0.35 - tt * 1.4) * 2.0
		var fs := int(230 * pop)
		var bf: Font = _bebas()
		var yy := 280.0
		var nxf := Transform2D(Vector2(1, 0), Vector2(-0.22, 1), Vector2(0.22 * yy, 0))
		draw_set_transform_matrix(nxf)
		draw_string_outline(bf, Vector2(0, yy), "WINNER", HORIZONTAL_ALIGNMENT_CENTER, W, fs, 22, Color("140400"))
		draw_string_outline(bf, Vector2(0, yy), "WINNER", HORIZONTAL_ALIGNMENT_CENTER, W, fs, 8, Color("5a1200"))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		_gadd(gt_num, bf, "WINNER", Vector2(0, yy), HORIZONTAL_ALIGNMENT_CENTER, W, fs, Color.WHITE, nxf)
		gt_num.set_grad(yy - 0.63 * fs, yy + 0.03 * fs, [Color("fff3a8"), Color("ffc21f"), Color("f2551a"), Color("b3150c")], Vector4(0, 0.35, 0.65, 1))

class CelL extends Node2D:
	var host: Node = null
	var mode := 0
	func _draw() -> void:
		if host != null and host.cel_on and host.state == "over": host._cel_layer(self, mode)

var celdim: CelL
var celspr: CelL
var cel_lift := 0.0

func _cel_layer(c: CanvasItem, mode: int) -> void:
	var f := cel_f
	if f == null: return
	if mode == 0:
		c.draw_rect(Rect2(0, 0, W, 540), Color(0, 0, 0, 0.84 * clampf(cel_t / 0.4, 0, 1)))
		return
	c.draw_circle(Vector2(f.x, FLOOR + 8), 34, Color(0, 0, 0, 0.35))
	var tex: Texture2D = cel_tex[_cel_frame()]
	var sc := 245.0 * K / 256.0
	var w: float = tex.get_width() * sc; var h: float = tex.get_height() * sc
	c.draw_set_transform(Vector2(f.x, f.y + 4 - cel_lift * sc), 0, Vector2(f.face, 1))
	c.draw_texture_rect(tex, Rect2(-w / 2, -h, w, h), false)
	c.draw_set_transform(Vector2.ZERO)
	if cel_t > 0.5 and titles.has("winner"):
		var wtx: Texture2D = titles["winner"]
		var wpop := 1.0 + maxf(0.0, 0.35 - (cel_t - 0.5) * 1.4) * 2.0
		var wth := 150.0 * wpop
		var wtw: float = wtx.get_width() * wth / wtx.get_height()
		c.draw_texture_rect(wtx, Rect2((W - wtw) / 2, 138 - wth / 2, wtw, wth), false)

func _cel_add(c: CanvasItem) -> void:
	var f := cel_f
	if f == null: return
	var t := cel_t
	var cx := f.x; var cy := f.y - 120.0
	if t > 0.25:
		var a := clampf((t - 0.25) / 0.3, 0, 1)
		var pulse := 0.75 + 0.25 * sin(t * 14.0)
		var at: Texture2D = fxtex["aura"]
		var sz := 560.0 * (1.0 + 0.06 * sin(t * 9.0))
		var fr := int(t * 16.0) % 8
		var fr2 := (fr + 4) % 8
		c.draw_texture_rect_region(at, Rect2(cx - sz / 2, cy - sz / 2 - 30, sz, sz), Rect2(fr * 192, 0, 192, 192), Color(1.0, 0.82, 0.25, 0.4 * a * pulse))
		c.draw_texture_rect_region(at, Rect2(cx - sz * 0.35, cy - sz * 0.35 - 20, sz * 0.7, sz * 0.7), Rect2(fr2 * 192, 0, 192, 192), Color(1.0, 0.95, 0.6, 0.2 * a))
		# flame spikes rising from the body (Super-Saiyan style flare, original code)
		for k in 11:
			var rs2 := RandomNumberGenerator.new(); rs2.seed = int(t * 14.0) * 13 + k * 101
			var bx2 := cx + (float(k) - 5.0) * 17.0
			var hh := rs2.randf_range(150.0, 280.0) * (1.0 - absf(float(k) - 5.0) / 8.0)
			var ww := rs2.randf_range(16.0, 28.0)
			var base := f.y - 10.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(bx2 - ww, base), Vector2(bx2 + rs2.randf_range(-14, 14), base - hh), Vector2(bx2 + ww, base)]), Color(1.0, 0.7, 0.15, 0.3 * a))
			c.draw_colored_polygon(PackedVector2Array([Vector2(bx2 - ww * 0.45, base), Vector2(bx2, base - hh * 0.62), Vector2(bx2 + ww * 0.45, base)]), Color(1.0, 0.9, 0.45, 0.28 * a))
	if t > 0.3 and t < 1.6:
		var fl := int(t * 18.0)
		for b in 3:
			var rs := RandomNumberGenerator.new(); rs.seed = fl * 31 + b * 977
			var x0 := cx + rs.randf_range(-180, 180); var pts := PackedVector2Array([Vector2(x0, -10)])
			var yy := -10.0
			while yy < f.y - 10.0:
				yy += rs.randf_range(30, 60); x0 += rs.randf_range(-36, 36)
				pts.append(Vector2(x0, yy))
			if rs.randf() > 0.35:
				c.draw_polyline(pts, Color(1.0, 0.85, 0.35, 0.35), 12.0)
				c.draw_polyline(pts, Color(1, 0.97, 0.8, 0.95), 3.0)
	if t > 0.84 and t < 1.14:
		c.draw_rect(Rect2(0, 0, W, 540), Color(1, 0.95, 0.75, 0.7 * (1.0 - (t - 0.84) / 0.3)))
func _eob(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	var c1 := 1.70158
	return 1.0 + (c1 + 1.0) * pow(x - 1.0, 3) + c1 * pow(x - 1.0, 2)

var _vstex := {}
func _vst(n: String) -> Texture2D:
	if not _vstex.has(n): _vstex[n] = load("res://ui/vs/%s.png" % n)
	return _vstex[n]

func _vs_add(c: CanvasItem) -> void:
	var t := scene_t
	var a_in := clampf(t / 0.4, 0, 1)
	var off := fmod(t * 140.0, 390.0)
	c.draw_texture_rect(_vst("ui_sparks_blue_tile_422x390"), Rect2(0, -390 + off, 480, 540 + 390), true, Color(1, 1, 1, 0.3 * a_in))
	c.draw_texture_rect(_vst("ui_embers_red_tile_422x390"), Rect2(480, -390 + off * 1.3, 480, 540 + 390), true, Color(1, 1, 1, 0.3 * a_in))
	var gl := 0.25 + 0.15 * sin(t * 5.0)
	c.draw_texture_rect(_vst("ui_vs_glow_844x390"), Rect2(0, 0, W, 540), false, Color(1, 1, 1, gl * a_in))
	# burst art on the emblem slam (t=0.68), 8 frames over 0.5s
	var ti := t - 0.68
	if ti > 0.0 and ti < 0.5:
		var fr := clampi(int(ti / 0.5 * 8.0), 0, 7)
		var bs := 620.0
		c.draw_texture_rect_region(_vst("vs_burst"), Rect2(480 - bs / 2, 252 - bs / 2, bs, bs), Rect2(fr * 256, 0, 256, 256), Color(1, 1, 1, 1.0))
	# ambient sparks drifting near the seam
	for i in 3:
		var srs := RandomNumberGenerator.new(); srs.seed = 700 + i * 131
		var sx := 250.0 + srs.randf() * 460.0
		var sy := 120.0 + srs.randf() * 300.0 + sin(t * (1.5 + i * 0.4) + i) * 18.0
		var sfr := int(t * 10.0 + float(i) * 2.7) % 8
		var ss := 110.0 + srs.randf() * 60.0
		c.draw_texture_rect_region(_vst("vs_sparks"), Rect2(sx - ss / 2, sy - ss / 2, ss, ss), Rect2(sfr * 128, 0, 128, 128), Color(1, 1, 1, 0.55 * a_in))

func _draw_vs() -> void:
	var tk_f: Font = _teko()
	var t := scene_t
	var punch := 0.0
	if t > 0.68 and t < 1.2: punch = (1.0 - (t - 0.68) / 0.52) * 12.0
	var po := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * punch
	var zoom := 1.04 + t * 0.03
	draw_set_transform(po + Vector2(480, 270) * (1.0 - zoom), 0, Vector2(zoom, zoom))
	if arenas.has(arena_id): draw_texture_rect(arenas[arena_id], Rect2(-20, -20, W + 40, 580), false, Color(0.85, 0.85, 0.85, 1))
	draw_rect(Rect2(-20, -20, W + 40, 580), Color(0.04, 0.02, 0.0, 0.25))
	var sl := _eob(t / 0.45)
	var ox := (1.0 - sl) * 560.0
	var fl := 0.5 + 0.5 * sin(t * 6.0)
	draw_polygon(PackedVector2Array([Vector2(-60 - ox, -20), Vector2(590 - ox, -20), Vector2(452 - ox, 560), Vector2(-60 - ox, 560)]), PackedColorArray([Color(0.25, 0.3, 0.6, 0.38), Color(0.12, 0.16, 0.4, 0.38), Color(0.05, 0.06, 0.2, 0.5), Color(0.05, 0.06, 0.2, 0.5)]))
	draw_polygon(PackedVector2Array([Vector2(520 + ox, -20), Vector2(W + 60 + ox, -20), Vector2(W + 60 + ox, 560), Vector2(382 + ox, 560)]), PackedColorArray([Color(0.9, 0.3, 0.15, 0.38), Color(0.6, 0.1, 0.08, 0.38), Color(0.6, 0.1, 0.08, 0.38), Color(0.25, 0.03, 0.04, 0.5)]))
	# light streaks (moving diagonals)
	for i in 18:
		var sx := fmod(i * 77.0 + t * (90.0 + (i % 4) * 40.0), 1300.0) - 150.0
		var wd := 4.0 + (i % 5) * 5.0
		draw_line(Vector2(sx, -10), Vector2(sx - 240, 550), Color(1, 1, 1, 0.05 + 0.05 * float(i % 3)), wd)
	# center seam energy (lightning art with code flicker)
	var sa := clampf(0.72 + 0.2 * sin(t * 23.0) + 0.08 * sin(t * 61.0), 0.0, 1.0) * clampf(t / 0.3, 0, 1)
	draw_texture_rect(_vst("vs_seam"), Rect2(0, 0, W, 540), false, Color(1, 1, 1, sa))
	# fighters: staggered slide-in with overshoot, then idle drift
	var bw := 372.0
	for side in 2:
		var id: String = p_id if side == 0 else e_id
		var st := 0.12 if side == 0 else 0.22
		var ez := _eob((t - st) / 0.55)
		var vb: Texture2D = _vsb(id)
		if vb == null: continue
		var drift := Vector2(sin(t * 1.6 + side) * 6.0, sin(t * 2.2 + side) * 3.0)
		var bx := (40.0 - (1.0 - ez) * 620.0) if side == 0 else (W - 40.0 - bw + (1.0 - ez) * 620.0)
		var scl := 1.0 + 0.014 * sin(t * 2.0 + side)
		var by := 72.0
		for pass2 in 2:
			var col := Color(0, 0, 0, 0.5) if pass2 == 0 else Color(1, 1, 1, clampf((t - st) / 0.1, 0, 1))
			var o := Vector2(14, 12) if pass2 == 0 else Vector2.ZERO
			if side == 0:
				draw_set_transform(po + Vector2(480, 270) * (1.0 - zoom) + (Vector2(bx, by) + drift + o) * zoom, 0, Vector2(zoom * scl, zoom * scl))
				draw_texture_rect(vb, Rect2(0, 0, bw, bw), false, col)
			else:
				draw_set_transform(po + Vector2(480, 270) * (1.0 - zoom) + (Vector2(bx + bw, by) + drift + o) * zoom, 0, Vector2(-zoom * scl, zoom * scl))
				draw_texture_rect(vb, Rect2(0, 0, bw, bw), false, col)
	draw_set_transform(po, 0, Vector2.ONE)
	# name plates (skewed, logo-style gradient names)
	for side in 2:
		var id2: String = p_id if side == 0 else e_id
		var st2 := 0.2 if side == 0 else 0.3
		var ez2 := _eob((t - st2) / 0.4)
		var pw := 360.0
		var py := 424.0; var ph := 72.0
		var px0 := (-12.0 - (1.0 - ez2) * 520.0) if side == 0 else (W - pw + 12.0 + (1.0 - ez2) * 520.0)
		draw_texture_rect(_vst("plate_p1" if side == 0 else "plate_cpu"), Rect2(px0, py, pw, ph), false)
		var nm := _disp(id2)
		var ntx := px0 + 80.0
		var nw := pw - 94.0
		var nfs := 38
		while nfs > 18 and tk_f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x > nw - 14: nfs -= 2
		var nxf := Transform2D(Vector2(1, 0), Vector2(-0.18, 1), Vector2(0.18 * (py + 48), 0))
		draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(0, 1), po) * nxf)
		draw_string_outline(tk_f, Vector2(ntx, py + 48), nm, HORIZONTAL_ALIGNMENT_CENTER, nw, nfs, 8, Color("140400"))
		draw_set_transform(po, 0, Vector2.ONE)
		_gadd(gt_num, tk_f, nm, Vector2(ntx, py + 48), HORIZONTAL_ALIGNMENT_CENTER, nw, nfs, Color.WHITE, Transform2D(Vector2(1, 0), Vector2(0, 1), po) * nxf)
	gt_num.set_grad(424 + 48 - 34, 424 + 52, [Color("fff3a8"), Color("ffc21f"), Color("f2551a"), Color("b3150c")], Vector4(0, 0.35, 0.65, 1))
	# logo and stage
	var lg: Texture2D = load("res://ui/logo.png")
	draw_texture_rect(lg, Rect2(480 - 165, 6, 330, 103), false, Color(1, 1, 1, clampf(t / 0.3, 0, 1)))
	if arenas.has(arena_id):
		var tr := Rect2(360, 428, 240, 64)
		draw_texture_rect_region(arenas[arena_id], tr, Rect2(0, 80, 800, 222))
		draw_rect(tr, Color("f0c040"), false, 3)
		draw_rect(Rect2(360, 472, 240, 20), Color(0, 0, 0, 0.6))
		draw_string(tk_f, Vector2(360, 488), arena_id.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 240, 20, Color("ffd54a"))
	# VS emblem art: slam in from 3.6x at t=0.5, overshoot, then pulse
	var vsx: Texture2D = _vst("vs_emblem")
	if t > 0.5:
		var ve := clampf((t - 0.5) / 0.18, 0, 1)
		var sc := lerpf(3.6, 1.0, ve * ve)
		if t > 0.68: sc = 1.0 + 0.04 * sin((t - 0.68) * 9.0) * exp(-(t - 0.68) * 1.2) + 0.015 * sin(t * 5.0)
		var vh := 200.0 * sc; var vw := vh * vsx.get_width() / vsx.get_height()
		draw_texture_rect(vsx, Rect2(480 - vw / 2 + 6, 258 - vh / 2 + 6, vw, vh), false, Color(0, 0, 0, 0.5 * ve))
		draw_texture_rect(vsx, Rect2(480 - vw / 2, 252 - vh / 2, vw, vh), false, Color(1, 1, 1, clampf(ve * 2.0, 0, 1)))
	# hit flash at impact and intro flash
	var fa := 0.0
	if t < 0.2: fa = 0.7 * (1.0 - t / 0.2)
	if t > 0.66 and t < 0.9: fa = 0.9 * (1.0 - (t - 0.66) / 0.24)
	if fa > 0: draw_rect(Rect2(0, 0, W, 540), Color(1, 1, 1, fa))

func _hud() -> void:
	var font := ThemeDB.fallback_font
	var tk_f: Font = _teko()
	# HTML5 HUD layout (800x450 units) drawn at 1.2 scale; left half shifted in for the portrait, right half too
	for side: int in [0, 1]:
		var f: F = p if side == 0 else e
		var fl: bool = side == 1
		draw_set_transform(Vector2(28 if side == 0 else -28, 0), 0, Vector2(1.2, 1.2))
		var bx := 30.0 if side == 0 else 470.0
		var bw := 300.0
		draw_rect(Rect2(bx - 3, 21, bw + 6, 28), Color(0, 0, 0, 0.67))
		draw_rect(Rect2(bx, 24, bw, 22), Color("3a1a1a"))
		var tw := bw * clampf(f.trail / f.maxhp, 0, 1); var vw := bw * clampf(f.hp / f.maxhp, 0, 1)
		draw_rect(Rect2(bx + bw - tw if fl else bx, 24, tw, 22), Color.WHITE)
		draw_rect(Rect2(bx + bw - vw if fl else bx, 24, vw, 22), Color("f2c230"))
		var nm := _disp(f.cid)
		var nx := bx + bw if fl else bx
		var al := HORIZONTAL_ALIGNMENT_RIGHT if fl else HORIZONTAL_ALIGNMENT_LEFT
		var hxf := Transform2D(Vector2(1.2, 0), Vector2(0, 1.2), Vector2(28 if side == 0 else -28, 0))
		draw_string_outline(tk_f, Vector2(nx - (bw if fl else 0), 76), nm, al, bw, 25, 5, Color("1b0d04"))
		_gadd(gt_name, tk_f, nm, Vector2(nx - (bw if fl else 0), 76), al, bw, 25, Color.WHITE, hxf)
		gt_name.set_grad(67.0, 93.0, [Color("ffe27a"), Color("f2b230"), Color("c8341f"), Color("c8341f")], Vector4(0, 0.55, 1, 1))
		var mx := 30.0 if side == 0 else 570.0
		draw_rect(Rect2(mx - 3, 86, 206, 14), Color(0, 0, 0, 0.67))
		draw_rect(Rect2(mx, 89, 200, 8), Color("2a1a4a"))
		var mw := 2.0 * clampf(f.meter, 0, 100)
		draw_rect(Rect2(mx + 200 - mw if fl else mx, 89, mw, 8), Color("ff5cf0") if f.meter >= 100 else Color("b05cff"))
		var lbl := ""; var lc := Color.WHITE
		if f.meter >= 100: lbl = "SUPER READY"; lc = Color("ff9cf6")
		elif f.meter >= 50: lbl = "SPECIAL READY"; lc = Color("9cf6ff")
		if lbl != "":
			var ic: Texture2D = _hudi("super_ready" if f.meter >= 100 else "special_ready")
			draw_texture_rect(ic, Rect2(bx + bw - 22 if fl else bx, 99, 20, 20), false)
			var lx := (nx - bw - 24) if fl else (nx + 24)
			draw_string_outline(tk_f, Vector2(lx, 116), lbl, al, bw, 21, 4, Color("1b0d04"))
			draw_string(tk_f, Vector2(lx, 116), lbl, al, bw, 21, lc)
		for i in 2:
			var dx := bx + i * 18 if not fl else bx + bw - i * 18
			var stx: Texture2D = _hudi("star_full" if i < f.wins else "star_empty")
			draw_texture_rect(stx, Rect2(dx - 8, 120, 16, 15), false)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for side2: int in [0, 1]:
		var cf: F = p if side2 == 0 else e
		if cf.combo >= 2:
			var ct := "%d HIT COMBO" % cf.combo
			var cx := 64.0 if side2 == 0 else 536.0
			var cal := HORIZONTAL_ALIGNMENT_LEFT if side2 == 0 else HORIZONTAL_ALIGNMENT_RIGHT
			draw_string_outline(tk_f, Vector2(cx, 204), ct, cal, 360, 50, 7, Color("3a1500"))
			_gadd(gt_combo, tk_f, ct, Vector2(cx, 204), cal, 360, 50, Color.WHITE)
	gt_combo.set_grad(204 - 40, 204 + 6, [Color("ffe27a"), Color("ffb81f"), Color("c8341f"), Color("c8341f")], Vector4(0, 0.6, 1, 1))
	draw_rect(Rect2(2, 14, 58, 58), Color("241813"))
	draw_rect(Rect2(900, 14, 58, 58), Color("241813"))
	if busts.has(p_id):
		if p_id == "yassin": draw_texture_rect_region(busts[p_id], Rect2(2, 14, 58, 58), Rect2(60, 10, 180, 180))
		else: draw_texture_rect(busts[p_id], Rect2(2, 14, 58, 58), false)
	if busts.has(e_id):
		draw_set_transform(Vector2(958, 14), 0, Vector2(-1, 1))
		if e_id == "yassin": draw_texture_rect_region(busts[e_id], Rect2(0, 0, 58, 58), Rect2(60, 10, 180, 180))
		else: draw_texture_rect(busts[e_id], Rect2(0, 0, 58, 58), false)
		draw_set_transform(Vector2.ZERO)
	draw_texture_rect(_hudi("timer_frame"), Rect2(438, 16, 84, 52), false)
	draw_string(tk_f, Vector2(0, 57), "∞" if training else str(int(ceil(max(0, round_t)))), HORIZONTAL_ALIGNMENT_CENTER, W, 38, Color("f5b02a"))
	if training: draw_string(ThemeDB.fallback_font, Vector2(0, 534), "TRAINING: PASSIVE DUMMY / AUTO HEAL / FULL METER", HORIZONTAL_ALIGNMENT_CENTER, W, 16, Color(1, 0.84, 0.29, 0.8))
	if not paused and state != "over":
		draw_rect(Rect2(920, 78, 38, 30), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(920, 78, 38, 30), Color("ffd54a"), false, 2)
		draw_string(tk_f, Vector2(920, 99), "II", HORIZONTAL_ALIGNMENT_CENTER, 38, 20, Color("ffd54a"))
	_draw_cut()
	_draw_ice_top()
	if msg_t > 0:
		var tk := ""
		if ko_t > 0: tk = "ko"
		elif msg == "ROUND": tk = "round%d" % clampi(rnd, 1, 3)
		elif msg == "FIGHT": tk = "fight"
		elif msg in ["1", "2", "3"]:
			var bf: Font = _bebas()
			var cu := 1.0 - msg_t / 0.6
			var sc := 1.0 + (1.0 - clampf(cu / 0.25, 0, 1)) * 0.8
			var nk := "n" + msg
			if titles.has(nk):
				var ntx2: Texture2D = titles[nk]
				var nth := 235.0 * sc
				var ntw: float = ntx2.get_width() * nth / ntx2.get_height()
				draw_texture_rect(ntx2, Rect2((W - ntw) / 2, 300 - nth, ntw, nth), false)
			else:
				var fs := int(240 * sc)
				var yy := 300.0 + (1.0 - sc) * 20
				var nxf := Transform2D(Vector2(1, 0), Vector2(-0.22, 1), Vector2(0.22 * yy, 0))
				draw_set_transform_matrix(nxf)
				draw_string_outline(bf, Vector2(0, yy), msg, HORIZONTAL_ALIGNMENT_CENTER, W, fs, 26, Color("140400"))
				draw_string_outline(bf, Vector2(0, yy), msg, HORIZONTAL_ALIGNMENT_CENTER, W, fs, 10, Color("5a1200"))
				draw_set_transform_matrix(Transform2D.IDENTITY)
				_gadd(gt_num, bf, msg, Vector2(0, yy), HORIZONTAL_ALIGNMENT_CENTER, W, fs, Color.WHITE, nxf)
				gt_num.set_grad(yy - 0.63 * fs, yy + 0.03 * fs, [Color("fff3a8"), Color("ffc21f"), Color("f2551a"), Color("b3150c")], Vector4(0, 0.35, 0.65, 1))
		elif msg == "YOU WIN": tk = "win"
		elif msg == "YOU LOSE": tk = "lose"
		elif msg == "DRAW": tk = "draw"
		var cel_hide := cel_on
		if state == "over" and perfect_flag and msg_t > 0 and ko_t <= 0 and not cel_hide and not win_ov():
			var pt: Texture2D = titles["perfect"]
			draw_texture_rect(pt, Rect2((W - 380) / 2, 300, 380, 380.0 * pt.get_height() / pt.get_width()), false)
		if tk != "" and titles.has(tk) and not cel_hide and not win_ov():
			if tk == "win" or tk == "lose": pass
			var tx: Texture2D = titles[tk]
			var th := 170.0
			var tw: float = tx.get_width() * th / tx.get_height()
			draw_texture_rect(tx, Rect2((W - tw) / 2, 120, tw, th), false)
		elif not (msg in ["1", "2", "3"]) and not cel_hide and not win_ov():
			draw_string(font, Vector2(0, 230), msg, HORIZONTAL_ALIGNMENT_CENTER, W, 64)
		if state == "over" and not win_ov(): draw_string(font, Vector2(0, 505), "tap or Enter to continue", HORIZONTAL_ALIGNMENT_CENTER, W, 22)
	var labels := {"l": "<", "r": ">", "jump": "UP", "punch": "P", "kick": "K", "grab": "GRAB", "block": "BLK", "crouch": "DN", "dash": "DASH", "spec": "SP", "sup": "SUP"}
	for k in (btns if (DisplayServer.is_touchscreen_available() and not demo) else {}):
		var down: bool = p.inp[k]
		draw_rect(btns[k], Color(1, 1, 1, 0.35 if down else 0.15), true)
		draw_rect(btns[k], Color(1, 1, 1, 0.5), false, 2)
		draw_string(font, (btns[k] as Rect2).position + Vector2(0, 62), labels[k], HORIZONTAL_ALIGNMENT_CENTER, (btns[k] as Rect2).size.x, 24)

# ---------------- menus
func _btn(r: Rect2, text: String, col: Color) -> void:
	draw_rect(r, col); draw_rect(r, Color("f0c040"), false, 3)
	draw_string(ThemeDB.fallback_font, Vector2(r.position.x, r.position.y + r.size.y * 0.62), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 28)

func _title(t: String) -> void:
	draw_rect(Rect2(30, 22, 340, 44), Color("1a2a7a")); draw_rect(Rect2(30, 22, 340, 44), Color("f0c040"), false, 2)
	draw_string(ThemeDB.fallback_font, Vector2(30, 54), t, HORIZONTAL_ALIGNMENT_CENTER, 340, 26)

func _draw_menu() -> void:
	var font := ThemeDB.fallback_font
	if scene == "intro":
		draw_rect(Rect2(0, 0, W, 540), Color("0b0620"))
		for k in range(14):
			draw_rect(Rect2(0, 270 + k * 19, W, 8), Color(1.0, 0.2 + k * 0.04, 0.6, 0.35))
		var a: float = clampf(sin(scene_t / 3.0 * PI) * 2.0, 0.0, 1.0)
		draw_rect(Rect2(0, 250, W * a, 3), Color(1, 0.85, 0.4, a))
	elif scene == "title":
		draw_texture_rect(menu_bg, Rect2(0, 0, W, 540), false)
		draw_rect(Rect2(0, 0, W, 540), Color(0, 0, 0, 0.12))
		draw_texture_rect(logo, Rect2(285, 18, 390, 100), false)
		draw_texture_rect(wc_logo, Rect2(330, 108, 300, 55), false)
		for i in range(MENU_ITEMS.size()):
			_mbtn(menu_rect(i), MENU_ITEMS[i], i == menu_idx, i == 0)
		draw_string(ThemeDB.fallback_font, Vector2(0, 522), "UP/DOWN + ENTER or tap", HORIZONTAL_ALIGNMENT_CENTER, W, 15, Color(1, 1, 1, 0.55))
	elif scene == "settings":
		draw_texture_rect(yassin_bg, Rect2(0, 0, W, 540), false, Color(0.45, 0.45, 0.5))
		draw_rect(Rect2(0, 0, W, 540), Color(0.02, 0.02, 0.08, 0.45))
		var tk_s: Font = _teko()
		draw_texture_rect(set_icons.get("icon_gear"), Rect2(366, 22, 44, 44), false)
		draw_string_outline(tk_s, Vector2(424, 62), "SETTINGS", HORIZONTAL_ALIGNMENT_LEFT, 200, 44, 6, Color("140400"))
		draw_string(tk_s, Vector2(424, 62), "SETTINGS", HORIZONTAL_ALIGNMENT_LEFT, 200, 44, Color("ffd54a"))
		for i in range(SET_ROWS.size()):
			var yy := 120.0 + i * 70
			var key: String = SET_ROWS[i][1]
			draw_texture_rect(set_icons.get(SET_ROWS[i][2]), Rect2(280, yy, 40, 40), false)
			draw_string(tk_s, Vector2(332, yy + 31), SET_ROWS[i][0], HORIZONTAL_ALIGNMENT_LEFT, 130, 28, Color.WHITE)
			draw_rect(Rect2(460, yy + 14, 260, 12), Color(0, 0, 0, 0.6))
			draw_rect(Rect2(460, yy + 14, 260.0 * vols[key], 12), Color("f0c040"))
			draw_rect(Rect2(460, yy + 14, 260, 12), Color("ffd54a"), false, 2)
			draw_string(tk_s, Vector2(734, yy + 31), str(int(round(vols[key] * 100.0))), HORIZONTAL_ALIGNMENT_LEFT, 60, 26, Color("ffd54a"))
			if i == set_idx: draw_string(tk_s, Vector2(246, yy + 32), ">", HORIZONTAL_ALIGNMENT_LEFT, 30, 30, Color("ffd54a"))
		_mbtn(Rect2(330, 345, 300, 82), "BACK", set_idx == 3, false)
		draw_string(ThemeDB.fallback_font, Vector2(0, 520), "LEFT/RIGHT adjust   -   ENTER back", HORIZONTAL_ALIGNMENT_CENTER, W, 16, Color(1, 1, 1, 0.6))
	elif scene == "select":
		draw_rect(Rect2(0, 0, W, 540), Color("0a0a14"))
		_banner(Rect2(8, 8, 340, 34), "SELECT YOUR FIGHTER")
		var id: String = roster[sel][0]
		var nm: String = roster[sel][1]
		var ptx: Texture2D = null
		if id == "yassin": ptx = sprites.get("kick_0")
		elif CH.has(id): ptx = _ctex(id, id + ("_idle1" if int(scene_t * 2.2) % 2 == 0 or not _has(id, id + "_idle2") else "_idle2"))
		if ptx != null:
			var ph := 200.0; var pw := ptx.get_width() * ph / ptx.get_height()
			if id == "yassin":
				if yassin_bg != null: draw_texture_rect_region(yassin_bg, Rect2(14, 100, 130, 220), Rect2(200, 0, 210, 360))
				draw_texture_rect_region(ptx, Rect2(14, 100, 130, 220), Rect2(60, 60, 460, 520))
			else: draw_texture_rect(ptx, Rect2(80 - pw / 2, 120, pw, ph), false)
		draw_string(font, Vector2(150, 170), nm, HORIZONTAL_ALIGNMENT_LEFT, 200, 30)
		var gm: Dictionary = GD.get(id, {})
		if gm.size() > 0:
			var cm: Dictionary = CH.get(id, {})
			draw_string(font, Vector2(150, 196), "%s | SUPER: %s" % [gm.get("style", ""), gm.sup], HORIZONTAL_ALIGNMENT_LEFT, 190, 13, Color("f0c040"))
			var vv := [["POWER", minf(1.0, float(gm.dmg) / 1.3)], ["SPEED", minf(1.0, float(gm.speed) / 290.0)], ["DEFENSE", minf(1.0, float(gm.hp) / 1150.0)]]
			for bi in range(3):
				var yy: float = 214 + bi * 38
				draw_string(font, Vector2(150, yy + 10), vv[bi][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
				draw_rect(Rect2(150, yy + 14, 190, 9), Color(1, 1, 1, 0.12))
				draw_rect(Rect2(150, yy + 14, 190.0 * float(vv[bi][1]), 9), Color("f08020"))
				draw_rect(Rect2(150, yy + 14, 190.0 * float(vv[bi][1]) * 0.5, 9), Color("d83a1a"))
		draw_string(font, SEL_DIFF.position + Vector2(0, 21), "AI DIFFICULTY: %s  (tap or 1/2/3)" % ai_diff.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, SEL_DIFF.size.x, 14, Color("9fd0ff"))
		_slant_btn(SEL_BTN, "SELECT")
		for i in range(roster.size()):
			_card(tile_rect(i), roster[i][0], roster[i][1], i == sel)
	elif scene == "vs":
		_draw_vs()
	elif scene == "stage":
		draw_rect(Rect2(0, 0, W, 540), Color("0a0a14"))
		_banner(Rect2(8, 8, 280, 34), "STAGE SELECT")
		var pk: String = stage_ids[0] if stage_sel == 0 else stage_opts[stage_sel]
		if stage_sel == 0: pk = stage_ids[int(scene_t * 0.8) % stage_ids.size()]
		var pr := Rect2(10, 54, 276, 360)
		draw_texture_rect_region(arenas[pk], pr, Rect2(130, 0, 400, 540))
		draw_rect(pr, Color("ffd24a"), false, 3)
		draw_rect(Rect2(pr.position.x + 8, pr.end.y - 46, 190, 34), Color("c8321a"))
		draw_string(font, Vector2(pr.position.x + 8, pr.end.y - 22), ARNAME[stage_opts[stage_sel]].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 190, 18)
		for i in range(stage_opts.size()):
			var r := stage_rect(i)
			var key: String = stage_opts[i]
			var tk: String = stage_ids[(int(scene_t * 0.8)) % stage_ids.size()] if key == "random" else key
			draw_texture_rect(arenas[tk], r, false)
			draw_rect(Rect2(r.position.x, r.end.y - 22, r.size.x, 22), Color(0, 0, 0, 0.6))
			draw_string(font, Vector2(r.position.x, r.end.y - 6), ARNAME[key].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13)
			draw_rect(r, Color("ffd24a") if i == stage_sel else Color("8a7a40"), false, 4 if i == stage_sel else 2)
		_slant_btn(FIGHT_BTN, "FIGHT")

func _banner(r: Rect2, text: String) -> void:
	draw_rect(r, Color("1b2a7e")); draw_rect(r, Color("f0c040"), false, 2)
	draw_string(ThemeDB.fallback_font, r.position + Vector2(0, 23), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 16, Color("ffe38a"))

func _slant_btn(r: Rect2, text: String) -> void:
	var sk := 14.0
	var pts := PackedVector2Array([r.position + Vector2(sk, 0), Vector2(r.end.x, r.position.y), r.end - Vector2(sk, 0), Vector2(r.position.x, r.end.y)])
	draw_colored_polygon(pts, Color("d03a14"))
	draw_colored_polygon(PackedVector2Array([pts[0], pts[1], pts[1] + Vector2(-4, r.size.y * 0.45), pts[0] + Vector2(-8, r.size.y * 0.45)]), Color(1, 0.6, 0.3, 0.35))
	var pl := PackedVector2Array(pts); pl.append(pts[0])
	draw_polyline(pl, Color("ffd24a"), 3)
	draw_string(ThemeDB.fallback_font, r.position + Vector2(0, r.size.y * 0.62), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 34)

func _card(r: Rect2, id: String, nm: String, selected: bool) -> void:
	var cut := 16.0
	var pts := PackedVector2Array([r.position, Vector2(r.end.x - cut, r.position.y), Vector2(r.end.x, r.position.y + cut), r.end, Vector2(r.position.x, r.end.y)])
	draw_colored_polygon(pts, Color("3a3a42"))
	var tx: Texture2D = busts.get(id)
	if tx != null: draw_texture_rect(tx, Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), false)
	elif sprites.has("kick_0"): draw_texture_rect_region(sprites["kick_0"], Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 4)), Rect2(100, 60, 400, 400))
	# name plate: dark gradient at the bottom
	for gi in range(6):
		draw_rect(Rect2(r.position.x + 1, r.end.y - 40 + gi * 6.6, r.size.x - 2, 6.6), Color(0, 0, 0, 0.12 + gi * 0.13))
	draw_multiline_string(ThemeDB.fallback_font, Vector2(r.position.x, r.end.y - 22), nm, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, 2, Color("ffd24a") if selected else Color.WHITE)
	var pl := PackedVector2Array(pts); pl.append(pts[0])
	draw_polyline(pl, Color("ffd24a") if selected else Color("8a7a40"), 3 if selected else 2)


# ---------------- per-fighter art (ported from the HTML5 pose tables)
func _seg(f: F, nw: int, nh: int, nr: int) -> int:
	var a: Dictionary = _atk(f)
	var t: float = -f.t
	if t < a.start: return mini(nw - 1, int(t / a.start * nw))
	if t < a.start + a.active: return nw + mini(nh - 1, int((t - a.start) / a.active * nh))
	return nw + nh + mini(nr - 1, int((t - a.start - a.active) / maxf(0.01, a.rec) * nr))

func _has(cid: String, key: String) -> bool:
	return CH[cid].frames.has(key)

# Tight non-transparent rect of a sprite, in its own pixels (the art's real extent, not the padded canvas).
func _alpha_box(tex: Texture2D) -> Rect2i:
	var img := tex.get_image()
	if img == null: return Rect2i(0, 0, int(tex.get_width()), int(tex.get_height()))
	return img.get_used_rect()

# Refits a hit frame to the standing calibration taken from the idle sprite (kick_0): the drawn
# content height matches the standing content height and the ground row lands where it does standing.
func _hit_fit(key: String) -> Dictionary:
	if _fit_cache.has(key): return _fit_cache[key]
	var ref_tex: Texture2D = sprites.get("kick_0", null)
	var tex: Texture2D = sprites.get(key, null)
	if ref_tex == null or tex == null: return {}
	var rb := _alpha_box(ref_tex)
	var b := _alpha_box(tex)
	if b.size.y <= 0 or rb.size.y <= 0: return {}
	var s0: float = 340.0 / float(tex.get_height())
	var s: float = float(rb.size.y) / float(b.size.y) * s0
	var out := {
		"w": tex.get_width() * s,
		"h": tex.get_height() * s,
		"rise": float(b.position.y) * s - float(rb.position.y) * s0,
	}
	_fit_cache[key] = out
	return out

func _ko_half(f: F) -> float:
	var kt := _ctex(f.cid, f.cid + "_ko")
	if kt == null: return 70.0
	return kt.get_width() * _art_scale(f.cid, f.cid + "_ko") * 0.5 + 10.0

func _knock_frame(i: int) -> Texture2D:
	if not _knock_tex.has(i):
		var p := "res://chars/edgar/edgar_knock%d.png" % i
		_knock_tex[i] = load(p) if ResourceLoader.exists(p) else null
	return _knock_tex[i]

func _ctex(cid: String, key: String) -> Texture2D:
	var k := cid + "/" + key
	if not chtex.has(k):
		chtex[k] = load("res://chars/%s/%s.webp" % [cid, key])
	return chtex[k]

func _pose_key(f: F) -> String:
	var c := f.cid
	var mv := "mv_" + c + "_"
	var st := f.st
	if (st == "punch" or st == "kick") and f.air() and _has(c, mv + "air0"):
		return mv + "air" + str((4 if st == "kick" else 0) + _seg(f, 1, 1, 2))
	if c == "khabib" and (st == "punch" or st == "kick") and not f.air():
		var kix: int = [0, 2, 3, 4, 5, 5][_seg(f, 2, 1, 3)]
		return mv + ("hv" if st == "kick" else "jab") + str(kix)
	if st == "punch":
		if c == "edgar" and _has(c, mv + "ja0"): return mv + "ja" + str(_seg(f, 2, 1, 1))
		return c + "_jab"
	if st == "low" and _has(c, mv + "low0"): return mv + "low" + str(_seg(f, 1, 1, 2))
	if st == "kick":
		if _has(c, mv + "hv0"):
			var i := _seg(f, 2, 1, 3)
			if c == "edgar": i = EDG_MV.hv[i]
			return mv + "hv" + str(i)
		return c + "_kick"
	if st == "spec" or st == "sup":
		var n := 8
		var i2 := _seg(f, 2, 3, 3) if st == "spec" else _seg(f, 3, 1, 4)
		if c == "edgar": i2 = EDG_MV[st][i2]
		if _has(c, mv + st + str(i2)): return mv + st + str(i2)
		return c + "_" + st
	if st == "grab": return c + ("_throw" if f.thr_ok else "_grab")
	if st == "grabbing": return c + "_throw"
	if st == "block": return c + "_block"
	if st == "hit" or st == "grabbed": return c + "_hit"
	if st == "thrown": return c + "_tumble" if f.y < FLOOR - 4 else c + "_hit"
	if st == "ko": return c + "_ko"
	if st == "win": return c + "_win"
	if st == "jump": return c + "_jump"
	if st == "getup" and _has(c, mv + "gu0"): return mv + "gu" + str(clampi(int((0.46 - f.gu) / 0.115), 0, 3))
	if st == "dash" and _has(c, mv + "dash0"): return mv + "dash" + str(clampi(int((0.26 - f.dash_t) / 0.065), 0, 3))
	if st == "crouch":
		if _has(c, mv + "crj0"): return mv + "crj" + str(clampi(int(f.cs / 0.07), 0, 3))
		return c + "_crouch" if _has(c, c + "_crouch") else c + "_block"
	if state == "intro" and _has(c, mv + "intro0"):
		return mv + "intro" + str(clampi(int((3.2 - intro_t) / 1.4 * 6.0), 0, 5))
	if st == "walk":
		var w := c + ("_walk1" if int(f.anim_t * 8) % 2 == 0 else "_walk2")
		return w if _has(c, w) else (c + "_walk1" if _has(c, c + "_walk1") else c + "_walk2")
	# idle: breathing frames when they exist
	var b := c + "_ba" + str(int(f.anim_t * 8) % 8)
	if _has(c, b): return b
	return c + ("_idle1" if int(f.anim_t * 2) % 2 == 0 else "_idle2")

func _art_scale(c: String, key: String) -> float:
	var m: Dictionary = CH[c]
	var fr: Dictionary = m.frames[key]
	if key.begins_with("mv_"):
		var hr: bool = c == "ahmed" or (c == "edgar" and (key.contains("spec") or key.contains("sup")))
		return K * (0.5 if hr else 1.0)
	var tt: float = m.TT
	var pose := key.substr(c.length() + 1)
	var bh: float = fr.bh
	if pose in STAND or pose.begins_with("ba"): return tt / bh * K
	if pose == "crouch" and c != "lesnar": return tt * 0.62 / bh * K
	var ps: Dictionary = m.pose_s
	var i1: Dictionary = m.frames[c + "_idle1"]
	var s_i: float = ps.get("idle1", m.sc.get(c + "_idle1", 0.5))
	var s_p: float = ps.get(pose, m.sc.get(key, s_i))
	var s: float = s_p * tt / (float(i1.bh) * s_i)
	if CLAMPP.has(pose):
		var hh: float = bh * s
		var lo: float = CLAMPP[pose][0] * tt
		var hi: float = CLAMPP[pose][1] * tt
		if hh > hi: s *= hi / hh
		elif hh < lo: s *= lo / hh
	return s * K

func _draw_char(f: F) -> void:
	if cel_on and f.st == "win" and f.cid == "ronaldo" and not cel_tex.is_empty():
		_draw_cel(f); return
	draw_circle(Vector2(f.x, FLOOR + 8), 34, Color(0, 0, 0, 0.35))
	# Edgar's knockdown is its own 8-frame fall (24 fps, authored facing right with the head going
	# back, the engine mirrors it). Frame 7 is the ko drawing in exactly the spot the ko pose is
	# drawn at, so the handover to the flat pose, and to the get-up that draws that pose, is invisible.
	if f.cid == "edgar" and f.st == "ko" and f.posk == "":
		var ki := -1
		if f.y < FLOOR - 4.0: ki = clampi(int(f.anim_t * 24.0), 0, 4)
		elif f.kd_t >= 0.0 and f.kd_t < 0.083: ki = 5 + clampi(int(f.kd_t * 24.0), 0, 1)
		# frames 0-6 are the new fall; after that the ko pose itself is drawn below, so the
		# handover to the flat pose (and to the get-up, which draws that same pose) is one draw call
		if ki >= 0:
			var ktex := _knock_frame(ki)
			if ktex != null:
				var ks := _art_scale(f.cid, f.cid + "_ko")
				draw_set_transform(Vector2(f.x, f.y + 4 - f.gy * S), 0, Vector2(f.face * ks, ks))
				draw_texture_rect(ktex, Rect2(-300, -360, 600, 400), false)
				draw_set_transform(Vector2.ZERO)
				return
	if f.st == "crouch": f.cs += get_process_delta_time()
	else: f.cs = 0.0
	if f.st == "crouch": f.cxt = 0.0
	else: f.cxt += get_process_delta_time()
	if f.st == "low": f.lowt = 0.0
	else: f.lowt += get_process_delta_time()
	var key := _pose_key(f)
	if f.posk != "" and _has(f.cid, f.cid + "_" + f.posk): key = f.cid + "_" + f.posk
	if not _has(f.cid, key):
		key = f.cid + "_idle1"
	var ca_ax := -1.0
	if f.cid == "conor" and not f.air():
		var cset := ""; var cix := 0
		if f.st == "idle": cset = "i"; cix = int(Time.get_ticks_msec() / 120.0) % 8
		elif f.st == "punch" and key.ends_with("_jab"): cset = "j"; cix = _seg(f, 5, 2, 3)
		elif f.st == "kick" and key.contains("_hv"): cset = "k"; cix = _seg(f, 4, 2, 3)
		var ck := "conor_" + cset + "a" + str(cix)
		if cset != "" and _has("conor", ck):
			key = ck; ca_ax = {"i": 88.5, "j": 85.5, "k": 135.5}[cset]
	var tex := _ctex(f.cid, key)
	var s := _art_scale(f.cid, key)
	if ca_ax >= 0.0: s = (238.0 / 244.0) * K
	var w: float = tex.get_width() * s
	var h: float = tex.get_height() * s
	var dy := 0.0
	var lunge := 0.0
	if f.st == "idle": dy = sin(f.anim_t * 3.0) * 1.5
	if f.st == "walk": dy = -absf(sin(f.anim_t * 10.0)) * 4.0
	if f.st == "punch" and key.ends_with("_jab"): lunge = 18.0
	draw_set_transform(Vector2(f.x + f.face * lunge, f.y + 4 + dy - f.gy * S), f.grot * f.face if f.grot != 0.0 else 0.0, Vector2(f.face, 1))
	var crect := Rect2(-w / 2 if ca_ax < 0.0 else -ca_ax * s, -h, w, h)
	draw_texture_rect(tex, crect, false)
	if f.flash > 0.0: flash_draws.append({"tex": tex, "rect": crect, "xf": Transform2D(f.grot * f.face if f.grot != 0.0 else 0.0, Vector2(f.face, 1), 0.0, Vector2(f.x + f.face * lunge, f.y + 4 + dy - f.gy * S))})
	draw_set_transform(Vector2.ZERO)
