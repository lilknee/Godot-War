class_name UiGuide
extends CanvasLayer














































static var HUD_LOOK_ON: bool = not UserArgs.args.has("--oldhud")
const SPOTS: = preload("res://scripts/ui/ui_guide_spots.gd")
const WORDS: = preload("res://scripts/ui/ui_guide_words.gd")
const GLOW_SHADER: = "res://shaders/ui_guide_glow.gdshader"


static var enabled: = not UserArgs.args.has("--notutorial")\
and not UserArgs.args.has("--oldtutorial")




const LAYER: = 43

const CHIP_W: = 84.0
const KEYS_W: = 84.0
const CHIP_GAP: = 6.0

const HALO: = 16.0

const SCAN: = 0.12
const SWEEP_SCAN: = 0.5

const FADE_IN: = 0.32
const FADE_OUT: = 0.16
const BORN: = 0.28

const REVEAL: = 0.85
const REVEAL_R: = 2600.0

const SWEEP_EVERY: = 7.5
const SWEEP_TIME: = 1.7
const SWEEP_FROM: = -320.0
const SWEEP_TO: = 2500.0

const CARD_W: = 292.0
const PAD: = 16.0
const TITLE_PX: = 12
const SAY_PX: = 12
const ROW_PX: = 12
const VERB_PX: = 9
const NOTE_PX: = 11
const SAY_H: = 17.0
const ROW_H: = 17.0
const NOTE_H: = 15.0
const CARD_GAP: = 14.0
const MARGIN: = 12.0

const COL_W: = 318.0
const COL_GAP: = 26.0

const TEST_AFTER: = 2.5







const HOVER_DWELL: = 0.5

const HOVER_NEXT: = 0.12
const HOVER_WARM: = 0.6

const HOVER_STILL: = 4.0
static var hover_on: = not UserArgs.args.has("--nohoverhelp")

const CHIP_OFF: = ["TUTORIAL", "Lights up every part of the screen. Point at anything lit to see what it is and what it does, while the game carries on.", 
	[["CLICK", "turns it on, again turns it off"], ["ESC", "turns it off"]], ""]

var game: Node = null
var command: Node = null

var chip: Button
var keys_chip: Button


var tips_chip: Button
const TIPS_W: = 52.0
var on: = false

var _root: Control
var _glow: Control
var _card: Control
var _mat: ShaderMaterial
var _white: Texture2D
var _t: = 0.0
var _fade: = 0.0
var _on_t: = 0.0
var _scan_t: = 0.0
var _unknown_t: = 0.0


var _layers: Array = []
var _layers_t: = 0.0
var _pause_beside: = false

var _spots: Array = []
var _unknown: Array = []

var _live: Array = []

var _lit: = {}
var _dim: = {}
var _born: = {}
var _hot: = -1
var _hot_id: = ""
var _card_a: = 0.0
var _card_key: = ""
var _layout: = {}


var _card_rect: = Rect2()
var _pinned: = false

var _keys_size: = {}

var _report: ReportGuide = null
var _force_key: = ""
var _sig: Array = []
var _trace_was: = false
var _test_t: = -1.0



var _q_at: = Vector2(-1000000.0, -1000000.0)
var _q_still: = 0.0
var _q_up: = false
var _q_part: = Rect2()
var _q_scan: = 0.0
var _q_none: = Vector2(-1000000.0, -1000000.0)
var _q_warm: = 0.0


func _ready() -> void :
	layer = LAYER

	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.name = "GuideRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var img: = Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_white = ImageTexture.create_from_image(img)
	_glow = Control.new()
	_glow.name = "Light"
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load(GLOW_SHADER)
	_mat.set_shader_parameter("halo", HALO)
	_glow.material = _mat
	_glow.draw.connect(_draw_glow)
	_glow.visible = false

	ScreenFit.allow_over(_glow, "the tutorial's light on the very parts it explains")
	_root.add_child(_glow)

	chip = Button.new()
	chip.name = "TutorialChip"


	MenuStyle.chip(chip, "TUTORIAL")
	chip.pressed.connect(toggle)
	_root.add_child(chip)


	chip.size = Vector2(CHIP_W, PauseMenu.ICON_SIZE)

	keys_chip = Button.new()
	keys_chip.name = "ControlsChip"
	MenuStyle.chip(keys_chip, "CONTROLS")
	keys_chip.pressed.connect( func() -> void : _pinned = not _pinned)
	keys_chip.visible = false
	_root.add_child(keys_chip)
	keys_chip.size = Vector2(KEYS_W, PauseMenu.ICON_SIZE)

	tips_chip = Button.new()
	tips_chip.name = "TipsChip"
	MenuStyle.chip(tips_chip, "TIPS")
	tips_chip.pressed.connect(_toggle_tips)
	tips_chip.visible = KeyTips.enabled
	_root.add_child(tips_chip)
	tips_chip.size = Vector2(TIPS_W, PauseMenu.ICON_SIZE)
	_dress_tips()

	_card = Control.new()
	_card.name = "Card"
	_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.draw.connect(_draw_card)
	_card.visible = false

	ScreenFit.allow_over(_card, "the tutorial's card beside the part under the pointer")
	_root.add_child(_card)

	_place_chips()
	_warm()
	_test_t = TEST_AFTER if UserArgs.args.has("--guidetest") else -1.0


func setup(g: Node, cmd: Node) -> void :
	game = g
	command = cmd
	_place_chips()


	if cmd == null:
		chip.visible = false
		keys_chip.visible = false


func _exit_tree() -> void :
	if on:
		set_on(false)



func toggle() -> void :
	set_on( not on)


func set_on(want: bool) -> void :
	if want == on:
		return
	on = want
	_q_up = false
	if on:
		_on_t = 0.0
		_unknown_t = 0.0
		_layers_t = 0.0
		_scan_t = 0.0
		_pinned = false
		_lit.clear()
		_dim.clear()
		_born.clear()
		_hot = -1
		_hot_id = ""
		_card_a = 0.0
		_glow.visible = true
		_card.visible = true

		_trace_was = CampaignArrivals.trace
		CampaignArrivals.trace = true
	else:
		_pinned = false
		CampaignArrivals.trace = _trace_was


	_report = ReportGuide.of(game) if on else null
	ReportGuide.tutorial(game, on)
	chip.add_theme_color_override("font_color", MenuStyle.ACCENT if on else MenuStyle.DIM)
	chip.add_theme_color_override("font_hover_color", MenuStyle.ACCENT if on else MenuStyle.INK)
	keys_chip.visible = on
	if _log():
		print("[guide] %s" % ("on" if on else "off"))


func is_on() -> bool:
	return on




func force_hot(key: String) -> void :
	_force_key = key



func card_rect() -> Rect2:
	return _card_rect



func live_spots() -> Array:
	var out: Array = []
	for l: Dictionary in _live:
		out.append({"key": l.key, "g": l.g, "depth": l.depth, 
			"title": String((l.spot as Dictionary).get("title", ""))})
	return out



func unknown_spots() -> Array:
	return _unknown.duplicate()



func card_entry() -> Dictionary:
	if _hot < 0 or _hot >= _live.size():
		return {}
	return WORDS.entry((_live[_hot] as Dictionary).spot, _fills())


func _log() -> bool:
	return UserArgs.args.has("--log")


func _game_ok() -> bool:
	return game != null and is_instance_valid(game)






func campaign_map_up() -> bool:
	if not _game_ok():
		return false
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c):
		return false
	var m = c.get("map")
	if m == null or not is_instance_valid(m) or not m.has_method("shown") or not m.shown():
		return false
	var hud = game.get("hud")
	return hud == null or not is_instance_valid(hud) or not bool(hud.get("ui_on"))





func _can_show() -> bool:
	if not _game_ok() or command == null or not is_instance_valid(command):
		return false
	if bool(command.get("spectating")) or bool(game.get("match_over")):
		return false
	if SpeechBubbles.menu_up(game):
		return false
	var pm = game.get("pause_menu")
	if pm != null and is_instance_valid(pm) and bool(pm.get("is_open")):
		return false
	var hud = game.get("hud")
	if hud != null and is_instance_valid(hud) and bool(hud.get("ui_on")):
		return true
	return campaign_map_up()



func _place_chips() -> void :
	var pm = game.get("pause_menu") if _game_ok() else null
	_pause_beside = pm != null and is_instance_valid(pm)


	if TopRow.on:
		TopRow.join(chip, TopRow.TUTORIAL)
		if tips_chip != null:
			TopRow.join(tips_chip, TopRow.TIPS)
		TopRow.join(keys_chip, TopRow.CONTROLS)
		return
	var x: = PauseMenu.ICON_INSET + (PauseMenu.ICON_W + CHIP_GAP if _pause_beside else 0.0)
	chip.position = Vector2(x, PauseMenu.ICON_INSET)

	var tx: = x + CHIP_W + CHIP_GAP
	if tips_chip != null:
		tips_chip.position = Vector2(tx, PauseMenu.ICON_INSET)
		if KeyTips.enabled:
			tx += TIPS_W + CHIP_GAP
	keys_chip.position = Vector2(tx, PauseMenu.ICON_INSET)



func _toggle_tips() -> void :
	KeyTips.set_on( not KeyTips.on())
	_dress_tips()



func _dress_tips() -> void :
	if tips_chip == null:
		return
	var lit: = KeyTips.on()
	tips_chip.add_theme_color_override("font_color", MenuStyle.ACCENT if lit else MenuStyle.DIM)
	tips_chip.add_theme_color_override("font_hover_color", MenuStyle.ACCENT if lit else MenuStyle.INK)




func _process(delta: float) -> void :
	var beside: = _game_ok() and game.get("pause_menu") != null\
	and is_instance_valid(game.get("pause_menu"))
	if beside != _pause_beside:
		_place_chips()
	var can: = _can_show()



	var tut: = can and ( not HUD_LOOK_ON or on or not beside)
	if chip.visible != tut:
		chip.visible = tut
	if tips_chip != null and tips_chip.visible != (can and KeyTips.enabled):
		tips_chip.visible = can and KeyTips.enabled
	if not can and on:
		set_on(false)
	if _test_t >= 0.0:
		_test_t -= delta
		if _test_t < 0.0 and can and not on:
			set_on(true)
	if not on and _fade <= 0.0:

		if _can_hover():
			_quiet(delta)
		elif _q_up or _card_a > 0.0:
			_q_up = false
			_card_a = 0.0
			_card.visible = false
		return
	tick(delta)




func _can_hover() -> bool:

	if not hover_on or not _game_ok() or (game.get("sandbox") == null
			and not preload("res://scripts/modes/first_battle_gate.gd").hover_in(game)):
		return false
	if bool(game.get("match_over")) or SpeechBubbles.menu_up(game):
		return false
	var pm = game.get("pause_menu")
	if pm != null and is_instance_valid(pm) and bool(pm.get("is_open")):
		return false
	var hud = game.get("hud")
	return hud == null or not is_instance_valid(hud) or bool(hud.get("ui_on"))



func hover_card_up() -> bool:
	return _q_up





func _quiet(delta: float) -> void :
	var mp: = _glow.get_local_mouse_position()
	var pressed: = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)\
	or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if mp.distance_to(_q_at) > HOVER_STILL:
		_q_at = mp
		_q_still = 0.0
	else:
		_q_still += delta
	_q_warm = maxf(_q_warm - delta, 0.0)
	var over: = get_viewport().gui_get_hovered_control() != null or _force_key != ""


	if not over:
		_q_still = 0.0
	if _q_up:
		_q_scan -= delta
		if pressed:

			_q_up = false
			_q_none = mp
		elif not over or (_force_key == "" and not _q_part.grow(2.0).has_point(mp)):
			_q_up = false
			_q_warm = HOVER_WARM
		elif _q_scan <= 0.0:
			_q_pick(mp)
	elif over and not pressed and mp.distance_to(_q_none) > HOVER_STILL\
	and _q_still >= (HOVER_NEXT if _q_warm > 0.0 else HOVER_DWELL):
		_q_pick(mp)
	_card_a = move_toward(_card_a, 1.0 if _q_up else 0.0, delta * (7.0 if _q_up else 12.0))
	var show: = _card_a > 0.0
	if _card.visible != show:
		_card.visible = show
	_card.modulate.a = _card_a
	if show:
		_card.queue_redraw()




func _q_pick(mp: Vector2) -> void :
	_q_scan = SCAN
	_spots = SPOTS.gather(self)
	_build_live()
	var hot: = _hot_at(mp)
	if hot < 0:
		_q_up = false
		_q_none = mp
		_hot = -1
		return
	var l: Dictionary = _live[hot]
	if String(l.key) == "tutorial":
		(l.spot as Dictionary)["entry"] = CHIP_OFF
	_hot = hot
	if String(l.id) != _card_key:
		_card_key = String(l.id)
		_layout = {}
		_card_a = minf(_card_a, 0.35)
	_q_part = l.g
	_q_up = true
	_lay_now(hot, String(l.id))



func tick(delta: float) -> void :
	_t += delta
	_fade = move_toward(_fade, 1.0 if on else 0.0, delta / (FADE_IN if on else FADE_OUT))
	if not on and _fade <= 0.0:
		_glow.visible = false
		_card.visible = false
		keys_chip.visible = false
		_live.clear()
		_spots.clear()
		_unknown.clear()
		_sig = []
		return
	_on_t += delta
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan()
	_frame(delta)


func _scan() -> void :
	_scan_t = SCAN
	_spots = SPOTS.gather(self)
	_unknown_t -= SCAN
	if _unknown_t <= 0.0:
		_unknown_t = SWEEP_SCAN
		_layers_t -= SWEEP_SCAN
		if _layers_t <= 0.0:
			_layers_t = 3.0
			_layers = _hud_layers()
		_unknown = SPOTS.sweep(_layers, _spots, _glow.get_rect(), [self])
		if _log() and not _unknown.is_empty():
			var names: Array = []
			for u: Dictionary in _unknown:
				names.append(String(u.title))
			print("[guide] parts with no words: %s" % ", ".join(names))
	if not campaign_map_up():
		_spots.append_array(_unknown)

	var keep: = {}
	for l: Dictionary in _live:
		keep[l.id] = true
	for d: Dictionary in [_lit, _dim, _born]:
		for id in d.keys():
			if not keep.has(id):
				d.erase(id)





func _hud_layers() -> Array:
	var out: Array = []
	if _game_ok():
		_collect_layers(game, out)
	return out


const SKIP_LAYERS: = ["Menu", "TesterMenu", "ArmyMenu", "ForceMenu", "LoadoutMenu", "CampaignPage", 
	"SurvivalPage", "DevPanel", "ExplosionPanel", "RtsPanel", "PerfOverlay", "MenuPicture", 
	"BackdropFade", "PauseMenu", "UiGuide", "MatchEndScreen", "CampaignMap", "Tutorial"]


func _collect_layers(n: Node, out: Array) -> void :
	for c in n.get_children():
		if c is Node3D or c is Control:
			continue
		if c is CanvasLayer:
			var sc = c.get_script()
			if sc != null and String((sc as Script).get_global_name()) in SKIP_LAYERS:
				continue
			out.append(c)
		_collect_layers(c, out)





func _id_of(s: Dictionary, seen: Dictionary) -> String:
	var n = s.get("node")
	var base: = "%d|%s" % [n.get_instance_id() if n != null and is_instance_valid(n) else 0, 
		String(s.get("key", ""))]
	var k: = int(seen.get(base, 0))
	seen[base] = k + 1
	return "%s#%d" % [base, k]


func _frame(delta: float) -> void :
	var now: = _t
	_build_live()

	var hot: = _hot_at(_glow.get_local_mouse_position())
	_hot = hot
	var hot_id: String = (_live[hot] as Dictionary).id if hot >= 0 else ""
	var showing: = hot_id != "" or _pinned
	for l: Dictionary in _live:
		var target_lit: = 1.0 if l.id == hot_id else 0.0
		var target_dim: = 1.0 if showing and l.id != hot_id else 0.0
		_lit[l.id] = move_toward(float(_lit.get(l.id, 0.0)), target_lit, delta * 9.0)
		_dim[l.id] = move_toward(float(_dim.get(l.id, 0.0)), target_dim, delta * 6.0)

	var key: = ""
	if hot >= 0:
		key = hot_id
	elif _pinned:
		key = "controls"
	if key != _card_key:
		_card_key = key
		_layout = {}
		_card_a = minf(_card_a, 0.35)
	_card_a = move_toward(_card_a, 1.0 if key != "" else 0.0, delta * 7.0)
	_hot_id = hot_id
	_lay_now(hot, key)
	_card.modulate.a = _card_a * _fade
	_feed(delta)
	var sig: Array = [snappedf(_fade, 0.02)]
	for l: Dictionary in _live:
		var g: Rect2 = l.g
		sig.append([roundi(g.position.x), roundi(g.position.y), roundi(g.size.x), roundi(g.size.y), 
			snappedf(float(_lit[l.id]), 0.04), snappedf(float(_dim[l.id]), 0.04), 
			snappedf(clampf((now - float(_born[l.id])) / BORN, 0.0, 1.0), 0.05)])
	if sig != _sig:
		_sig = sig
		_glow.queue_redraw()
	_card.queue_redraw()



func _build_live() -> void :
	var view: = _glow.get_rect()
	_live.clear()
	var now: = _t
	var seen: = {}
	for s: Dictionary in _spots:
		var n = s.get("node")
		if not SPOTS._up(n):
			continue
		var local: Rect2 = s.get("rect", Rect2(Vector2.ZERO, (n as Control).size))
		var g: Rect2 = (n as CanvasItem).get_global_transform() * local
		var clip = s.get("clip")
		if clip != null and is_instance_valid(clip) and clip is Control:
			g = g.intersection((clip as Control).get_global_rect())
		g = g.intersection(view)
		if g.size.x < 2.0 or g.size.y < 2.0:
			continue
		var id: = _id_of(s, seen)
		if not _born.has(id):
			_born[id] = now
		_live.append({"id": id, "g": g, "key": String(s.get("key", "")), "depth": int(s.get("depth", 0)), 
			"spot": s})




func _hot_at(mp: Vector2) -> int:
	var hot: = -1
	var best: = INF
	for i in _live.size():
		var l: Dictionary = _live[i]
		if _force_key != "":
			if l.key == _force_key and (hot < 0 or l.depth > int(_live[hot].depth)):
				hot = i
			continue
		var g: Rect2 = l.g
		if not g.grow(1.5).has_point(mp):
			continue
		var area: = g.size.x * g.size.y - float(l.depth) * 10000000.0
		if area < best:
			best = area
			hot = i
	return hot



func _feed(delta: float) -> void :
	_mat.set_shader_parameter("time", _t)
	var k: = clampf(_on_t / REVEAL, 0.0, 1.0)
	k = 1.0 - pow(1.0 - k, 3.0)
	_mat.set_shader_parameter("reveal", REVEAL_R * k if on else REVEAL_R)
	_mat.set_shader_parameter("reveal_from", chip.get_global_rect().get_center())
	var cycle: = fmod(maxf(_on_t - 0.15, 0.0), SWEEP_EVERY)
	var s: = SWEEP_FROM + (SWEEP_TO - SWEEP_FROM) * clampf(cycle / SWEEP_TIME, 0.0, 1.0)
	_mat.set_shader_parameter("sweep", s if cycle < SWEEP_TIME else -10000.0)




func _draw_glow() -> void :
	var now: = _t
	for l: Dictionary in _live:
		var s: Dictionary = l.spot
		if bool(s.get("noglow", false)):
			continue
		var born: = clampf((now - float(_born.get(l.id, now))) / BORN, 0.0, 1.0)

		var kind: = 0.0 if int(l.depth) > 0 else (0.5 if (l.g as Rect2).size.y < 30.0 else 1.0)
		var c: = Color(float(_lit.get(l.id, 0.0)), float(_dim.get(l.id, 0.0)), kind, 
			_fade * born)
		_glow.draw_texture_rect(_white, (l.g as Rect2).grow(HALO), false, c)





func _fills() -> Dictionary:
	var f: = {"town": "30", "pts": "3", "panel": "the radar", "research": "", "ambush": "", 
		"n": "1-9"}
	if not _game_ok():
		return f
	var s: = RtsSettings.i()
	if s != null:
		f["town"] = str(int(round(s.town_bonus * 100.0)))
		f["pts"] = str(int(round(s.mp_point_bonus)))
	if command != null and is_instance_valid(command) and command.get("_rts_sidebar") != null:
		f["panel"] = "the console"
		var side = command.get("_rts_sidebar")
		var radar = side.get("_compact_radar")
		if radar != null and is_instance_valid(radar) and radar.has_method("feed_live")\
		and not radar.feed_live():
			f["research"] = "NEEDS RESEARCH on it: it goes live once a research block of yours stands."
	if _hot >= 0 and _hot < _live.size():
		var sp: Dictionary = (_live[_hot] as Dictionary).spot
		if sp.has("n"):
			f["n"] = String(sp["n"])
		if String(sp.get("key", "")) == "standing":
			f["ambush"] = " AMBUSH has them lie in wait." if _side_ambushes() else ""
	return f


func _side_ambushes() -> bool:
	var t: = int(game.get("player_team")) if _game_ok() else 0
	return SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, t)




func _lay_now(hot: int, key: String) -> void :
	_card_rect = Rect2()
	if key == "":
		return
	var vp: = _card.get_rect().size
	var spot: Dictionary = (_live[hot] as Dictionary).spot if hot >= 0 else {}
	if hot < 0 or String(spot.get("key", "")) == "controls":
		if _layout.is_empty():
			_layout = _lay_controls(WORDS.controls(game, command, campaign_map_up()))
			_layout["controls"] = true
			_keys_size[campaign_map_up()] = _layout.size
		var size: Vector2 = _layout.size
		_card_rect = Rect2(_controls_at(size, vp), size)
		return
	if _layout.is_empty():
		_layout = _lay_card(WORDS.entry(spot, _fills()))
	var sz: Vector2 = _layout.size
	_card_rect = Rect2(_place((_live[hot] as Dictionary).g, sz, vp), sz)


func _draw_card() -> void :
	if _card_a <= 0.01 or _card_rect.size.x <= 0.0 or _layout.is_empty():
		return
	var r: = Rect2(_card_rect.position + Vector2(0.0, (1.0 - _card_a) * 4.0), _card_rect.size)
	if _layout.has("controls"):
		_paint_controls(r)
	else:
		_paint_card(r, _layout)



func _controls_at(size: Vector2, vp: Vector2) -> Vector2:
	return Vector2(clampf(keys_chip.position.x, MARGIN, vp.x - MARGIN - size.x), 
		keys_chip.position.y + keys_chip.size.y + 10.0)





func controls_rect() -> Rect2:
	if not on or not keys_chip.visible:
		return Rect2()
	var map: = campaign_map_up()
	if not _keys_size.has(map):
		_keys_size[map] = (_lay_controls(WORDS.controls(game, command, map)) as Dictionary).size
	var size: Vector2 = _keys_size[map]
	return Rect2(_controls_at(size, _card.get_rect().size), size)






func _place(g: Rect2, size: Vector2, vp: Vector2) -> Vector2:
	var tries: Array = [
		Vector2(g.end.x + CARD_GAP, g.position.y), 
		Vector2(g.position.x - CARD_GAP - size.x, g.position.y), 
		Vector2(g.get_center().x - size.x * 0.5, g.end.y + CARD_GAP), 
		Vector2(g.get_center().x - size.x * 0.5, g.position.y - CARD_GAP - size.y), 
	]

	if g.size.x >= vp.x * 0.5:
		tries = [tries[2], tries[3], tries[0], tries[1]]
	elif g.position.x > vp.x - g.end.x:
		tries = [tries[1], tries[0], tries[2], tries[3]]
	var note: Rect2 = _report.side_rect() if _report != null and is_instance_valid(_report) else Rect2()
	if note.size.x > 0.0:
		note = note.grow(ReportGuide.GAP)
	var best: = Vector2.ZERO
	var best_cost: = INF
	for i in tries.size():
		var at: Vector2 = tries[i]
		at.x = clampf(at.x, MARGIN, vp.x - MARGIN - size.x)
		at.y = clampf(at.y, MARGIN, vp.y - MARGIN - size.y)
		var r: = Rect2(at, size)


		var cost_note: = r.intersection(note).get_area() if note.size.x > 0.0 else 0.0




		var hidden: = r.intersection(g).get_area()
		var cost: = hidden * 4.0 + float(i) * 40.0 + cost_note
		if hidden > 0.25 * minf(g.get_area(), r.get_area()):
			cost += 10000000.0
		for l: Dictionary in _live:
			var o: Rect2 = l.g
			if g.encloses(o):
				continue


			cost += r.intersection(o).get_area() * (0.5 if o.encloses(g) else 1.0)
		if cost < best_cost:
			best_cost = cost
			best = at
	return best



func _lay_card(e: Dictionary) -> Dictionary:
	Dossier.type()
	var inner: = CARD_W - PAD * 2.0
	var h: = PAD + 11.0
	var say: = _wrap(Dossier.body_font, String(e.say), SAY_PX, inner)
	if not say.is_empty():
		h += 9.0 + SAY_H * float(say.size())
	var verb_w: = 0.0
	for r: Array in (e.rows as Array):
		verb_w = maxf(verb_w, _verb_width(String(r[0])))
	verb_w = clampf(verb_w, 34.0, 132.0)
	var rows: Array = []
	for r: Array in (e.rows as Array):
		rows.append([String(r[0]), _wrap(Dossier.body_font, String(r[1]), ROW_PX, 
			inner - verb_w - 12.0)])
	if not rows.is_empty():
		h += 12.0
		for r: Array in rows:
			h += ROW_H * float(maxi((r[1] as PackedStringArray).size(), 1)) + 3.0
	var note: = _wrap(Dossier.body_font, String(e.note), NOTE_PX, inner)
	if not note.is_empty():
		h += 8.0 + NOTE_H * float(note.size())
	h += PAD - 3.0
	return {"size": Vector2(CARD_W, roundf(h)), "title": String(e.title), "say": say, "rows": rows, 
		"note": note, "verb_w": verb_w}


func _paint_card(r: Rect2, lay: Dictionary) -> void :
	Dossier.glass(_card, r)
	var x: = r.position.x + PAD
	var y: = r.position.y + PAD + 9.0
	Dossier.words(_card, Dossier.title_font, Vector2(x, y), String(lay.title), TITLE_PX, Dossier.INK)
	var say: PackedStringArray = lay.say
	if not say.is_empty():
		y += 9.0
		for ln in say:
			y += SAY_H
			Dossier.words(_card, Dossier.body_font, Vector2(x, y), ln, SAY_PX, Dossier.DIM)
	var rows: Array = lay.rows
	if not rows.is_empty():
		y += 9.0
		_card.draw_line(Vector2(x, y), Vector2(r.end.x - PAD, y), Color(1.0, 1.0, 1.0, 0.08), 1.0)
		y += 3.0
		var vw: float = lay.verb_w
		for row: Array in rows:
			var lines: PackedStringArray = row[1]
			y += ROW_H
			_verb(Vector2(x, y), String(row[0]))
			for i in lines.size():
				Dossier.words(_card, Dossier.body_font, Vector2(x + vw + 12.0, y + ROW_H * float(i)), 
					lines[i], ROW_PX, Dossier.DIM)
			y += ROW_H * float(maxi(lines.size(), 1) - 1) + 3.0
	var note: PackedStringArray = lay.note
	if not note.is_empty():
		y += 8.0
		for ln in note:
			y += NOTE_H
			Dossier.words(_card, Dossier.body_font, Vector2(x, y), ln, NOTE_PX, Dossier.MUTE)




func _paint_controls(r: Rect2) -> void :
	Dossier.glass(_card, r)
	Dossier.words(_card, Dossier.title_font, r.position + Vector2(PAD, PAD + 9.0), "CONTROLS", TITLE_PX, 
		Dossier.INK)
	for col: Dictionary in (_layout.cols as Array):
		var x: float = r.position.x + float(col.x)
		var y: float = r.position.y + PAD + 9.0 + 14.0
		for sec: Dictionary in (col.secs as Array):
			y += 16.0
			Dossier.words(_card, Dossier.caps_font, Vector2(x, y), String(sec.head), VERB_PX, Dossier.MUTE)
			y += 4.0
			for row: Array in (sec.rows as Array):
				var lines: PackedStringArray = row[1]
				y += ROW_H
				_verb(Vector2(x, y), String(row[0]))
				for i in lines.size():
					Dossier.words(_card, Dossier.body_font, Vector2(x + float(sec.verb_w) + 12.0, 
						y + ROW_H * float(i)), lines[i], ROW_PX, Dossier.DIM)
				y += ROW_H * float(maxi(lines.size(), 1) - 1) + 2.0
			y += 6.0


func _lay_controls(sections: Array) -> Dictionary:
	Dossier.type()


	var left: Array = []
	var right: Array = []
	for i in sections.size():
		var sec: Array = sections[i]
		if i == sections.size() - 1 and sections.size() > 1:
			right.append(sec)
		else:
			left.append(sec)
	var cols: Array = []
	var tallest: = 0.0
	var x: = PAD
	for col_secs: Array in [left, right]:
		if col_secs.is_empty():
			continue
		var secs: Array = []
		var h: = 0.0
		for sec: Array in col_secs:
			var vw: = 0.0
			for r: Array in (sec[1] as Array):
				vw = maxf(vw, _verb_width(String(r[0])))
			vw = clampf(vw, 34.0, 150.0)
			var rows: Array = []
			h += 16.0 + 4.0
			for r: Array in (sec[1] as Array):
				var lines: = _wrap(Dossier.body_font, String(r[1]), ROW_PX, COL_W - vw - 12.0)
				rows.append([String(r[0]), lines])
				h += ROW_H * float(maxi(lines.size(), 1)) + 2.0
			h += 6.0
			secs.append({"head": String(sec[0]), "rows": rows, "verb_w": vw})
		cols.append({"x": x, "secs": secs})
		tallest = maxf(tallest, h)
		x += COL_W + COL_GAP
	var w: = x - COL_GAP + PAD
	return {"size": Vector2(roundf(w), roundf(PAD + 9.0 + 14.0 + tallest + PAD - 4.0)), "cols": cols}





func _verb(at: Vector2, v: String) -> void :
	if not _is_keys(v):
		Dossier.words(_card, Dossier.caps_font, Vector2(at.x, at.y - 1.0), v, VERB_PX, Dossier.MUTE)
		return
	var x: = at.x
	for part in _key_parts(v):
		if part == "+":
			x += Dossier.words(_card, Dossier.caps_font, Vector2(x + 2.0, at.y - 1.0), "+", VERB_PX, 
				Dossier.FAINT) + 4.0
			continue
		var tw: = Dossier.width(Dossier.caps_font, part, VERB_PX)
		var kw: = maxf(tw + 10.0, 16.0)
		var box: = Rect2(x, at.y - 12.0, kw, 16.0)
		_card.draw_rect(box, Color(1.0, 1.0, 1.0, 0.05))
		_card.draw_rect(box.grow(-0.5), Color(1.0, 1.0, 1.0, 0.24), false, 1.0)
		Dossier.words(_card, Dossier.caps_font, Vector2(x + (kw - tw) * 0.5, at.y - 1.0), part, VERB_PX, 
			Dossier.INK)
		x += kw + 3.0


func _verb_width(v: String) -> float:
	if not _is_keys(v):
		return Dossier.width(Dossier.caps_font, v, VERB_PX)
	var w: = 0.0
	for part in _key_parts(v):
		if part == "+":
			w += Dossier.width(Dossier.caps_font, "+", VERB_PX) + 6.0
		else:
			w += maxf(Dossier.width(Dossier.caps_font, part, VERB_PX) + 10.0, 16.0) + 3.0
	return w


const KEY_WORDS: = ["ESC", "TAB", "SPACE", "ENTER", "DELETE", "SHIFT", "CTRL", "ALT", "BACKSPACE"]



static func _is_keys(v: String) -> bool:
	if v.contains("CLICK") or v.contains("DRAG") or v.contains("WHEEL") or v.contains("PAN"):
		return false
	for part in v.replace("+", " ").split(" ", false):
		if part in KEY_WORDS:
			continue
		if part.length() <= 3:
			continue
		return false
	return true



static func _key_parts(v: String) -> PackedStringArray:
	var out: = PackedStringArray()
	for word in v.split(" ", false):
		var bits: = word.split("+", false)
		for i in bits.size():
			if i > 0:
				out.append("+")
			out.append(bits[i])
	return out



static func _wrap(f: Font, s: String, px: int, w: float) -> PackedStringArray:
	var out: = PackedStringArray()
	if s.strip_edges() == "":
		return out
	var line: = ""
	for word in s.split(" ", false):
		var t: = word if line == "" else line + " " + word
		if line != "" and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w:
			out.append(line)
			line = word
		else:
			line = t
	if line != "":
		out.append(line)
	return out





func _warm() -> void :
	Dossier.type()
	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;/-+()'!?%\\"
	for pair in [[Dossier.title_font, [TITLE_PX]], [Dossier.body_font, [SAY_PX, ROW_PX, NOTE_PX]], 
			[Dossier.caps_font, [VERB_PX]]]:
		for px in pair[1]:
			(pair[0] as Font).get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)




func _unhandled_input(e: InputEvent) -> void :
	if not on or not (e is InputEventKey) or not e.pressed or e.echo or e.keycode != KEY_ESCAPE:
		return
	if command != null and is_instance_valid(command):
		if bool(command.get("build_mode")):
			return
		var ring = command.get("_build_ring")
		if ring != null and is_instance_valid(ring) and bool(ring.get("open")):
			return
		for k in ["_stance_menu", "_ride_menu", "_fort_menu", "_help_panel"]:
			var m = command.get(k)
			if m != null and is_instance_valid(m) and m.has_method("is_open") and m.is_open():
				return
	set_on(false)
	get_viewport().set_input_as_handled()
