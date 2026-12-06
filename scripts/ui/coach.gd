class_name Coach
extends CanvasLayer


























signal skip_pressed
signal look_pressed
signal end_chosen(choice: String)

const STEPS: = preload("res://scripts/modes/first_battle_steps.gd")
const SPOTS: = preload("res://scripts/ui/ui_guide_spots.gd")
const LOOK: = preload("res://scripts/ui/hud_look.gd")


const DEMO_FRONT: = preload("res://scripts/core/demo_front.gd")

const ARROW: = preload("res://scripts/ui/coach_arrow.gd")

const SCREEN: = preload("res://scripts/ui/coach_screen.gd")



const LAYER: = 40
const GROUND_LAYER: = 9
static var GOLD: = Color(0.933, 0.808, 0.557)
static var RED: = Color(0.93, 0.36, 0.3)
static var INK: = Color(0.955, 0.958, 0.955)
static var MUTE: = Color(1.0, 1.0, 1.0, 0.52)


const DRAW_ON: = 0.45
const FRAME_PAD: = 5.0
const BREATH: = 1.7

const FADE: = 0.22

const FLASH: = 0.42

const GHOST_LOOP: = 2.6

const CARD_W: = 400.0
const CARD_PAD: = 12.0
const CARD_UNDER: = 8.0
const HOME_TOP: = 44.0








static var old_card: = UserArgs.args.has("--oldcoachcard")

static var keep_parts: = false
const CARD_PX: = 14
const CARD_LINE: = 18.0
const CARD_W_MAX: = 560.0
const CARD_EDGE: = 24.0

const CAP_PX: = 21
const CAP_LINE: = 29.0
const CAP_W_MAX: = 720.0
const CAP_PAD: = Vector2(20.0, 12.0)
const CAP_GAP: = 14.0
const CAP_FLOOR: = 92.0
const POP: = 0.26
const POP_T: = 0.16

var mission: Node = null
var game: Node = null
var command: Node = null

var chip: Control = null
var keys_chip: Control = null
var tips_chip: Control = null


var items: Array = []
var card: = {}
var end_up: = false

var cap_words: Array = []
var cap_chunks: Array = []
var cap_t: = -1.0

var _t: = 0.0
var _seen: = {}
var _flashes: Array = []
var _spots: Array = []
var _spots_t: = 0.0
var _ground: CanvasLayer
var _world: Control
var _front: Control
var _card: Control
var _cap: Control
var _end: Control
var _cap_layout: = {}
var _card_hover: = ""
var _end_hover: = ""
var _end_t: = 0.0
var _card_rects: = {}
var _end_rects: = {}
var _pen: Control = null

var _card_lay: = {}
var _end_lay: = {}
var _card_drawn: Array = []
var _end_drawn: Array = []


func campaign_map_up() -> bool:
	return false


func _ready() -> void :
	layer = LAYER
	_ground = CanvasLayer.new()
	_ground.name = "CoachGround"
	_ground.layer = GROUND_LAYER
	add_child(_ground)
	_world = _canvas("Marks", _ground)
	_world.draw.connect(_draw_world)

	ScreenFit.allow_off(_world)
	_front = _canvas("Pointers", self)
	_front.draw.connect(_draw_front)
	ScreenFit.allow_over(_front, "the tutorial's pointers, drawn round the very parts they point at")

	if ARROW.on:
		var arrow: = ARROW.new()
		arrow.name = "Arrow"
		arrow.coach = self
		add_child(arrow)
		ScreenFit.allow_over(arrow, "the tutorial's arrow, drawn from the caption to the part it names")
		_pen = arrow
	_cap = _canvas("Captions", self)
	_cap.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_cap.draw.connect(_draw_caption)
	_cap.visible = false

	if SCREEN.on:
		var scr: = SCREEN.new()
		scr.name = "InstructorScreen"
		scr.coach = self
		add_child(scr)
	_card = _canvas("StepCard", self)
	_card.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.draw.connect(_draw_card)
	_card.gui_input.connect(_card_input)
	_card.mouse_exited.connect( func() -> void :
		_card_hover = ""
		_card.queue_redraw())
	_card.visible = false
	_end = _canvas("EndCard", self)
	_end.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_end.mouse_filter = Control.MOUSE_FILTER_STOP
	_end.draw.connect(_draw_end)
	_end.gui_input.connect(_end_input)
	_end.mouse_exited.connect( func() -> void :
		_end_hover = ""
		_end.queue_redraw())
	_end.visible = false


func _canvas(n: String, into: Node) -> Control:
	var c: = Control.new()
	c.name = n
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	into.add_child(c)
	return c


func setup(m: Node) -> void :
	mission = m
	game = m.get("game")
	command = m.get("command")




func set_items(list: Array) -> void :
	items = list


func set_card(d: Dictionary) -> void :
	if d.hash() != card.hash():
		card = d
		_card_lay = {}
		_card.queue_redraw()


func set_caption(words: Array, chunks: Array, t: float) -> void :
	cap_words = words
	cap_chunks = chunks
	cap_t = t if not words.is_empty() else -1.0



func flash(r: Rect2) -> void :
	if r.size.x > 1.0:
		_flashes.append({"r": r, "born": _t})


func show_end(on: bool) -> void :
	end_up = on
	_end_t = 0.0
	_end.visible = on
	_end_hover = ""
	_end.queue_redraw()



func takes_point(p: Vector2) -> bool:
	return (_card.visible and _card.get_global_rect().has_point(p)) or (_end.visible and _end.get_global_rect().has_point(p))






func ui_rect(key: String, pick: = {}) -> Rect2:
	if _t - _spots_t > 0.1 or _spots.is_empty():
		_spots_t = _t
		_spots = SPOTS.gather(self)
	var want_tool: = -1
	if pick.has("tool"):
		want_tool = CommandLayer.Tool.keys().find(String(pick.tool))
	var out: = Rect2()
	for s: Dictionary in _spots:
		if String(s.get("key", "")) != key:
			continue
		if want_tool >= 0 and int(s.get("tool", -2)) != want_tool:
			continue
		var n = s.get("node")
		if not SPOTS._up(n):
			continue
		var local: Rect2 = s.get("rect", Rect2(Vector2.ZERO, (n as Control).size))
		var g: Rect2 = (n as CanvasItem).get_global_transform() * local
		var clip = s.get("clip")
		if clip != null and is_instance_valid(clip) and clip is Control:
			g = g.intersection((clip as Control).get_global_rect())
		if g.size.x < 2.0 or g.size.y < 2.0:
			continue
		if not bool(pick.get("all", false)):
			return g
		out = g if out.size == Vector2.ZERO else out.merge(g)
	return out





func skip_rect() -> Rect2:
	if _card == null or not _card.visible or not _card_rects.has("skip"):
		return Rect2()
	return _card.get_global_transform() * (_card_rects.skip as Rect2)



func play_tile(i: int) -> Rect2:
	var d = command.get("_dossier") if command != null and is_instance_valid(command) else null
	var foot = d.get("_foot") if d != null and is_instance_valid(d) else null
	if foot == null or not is_instance_valid(foot) or not SPOTS._up(foot):
		return Rect2()
	var plays = foot.get("_plays")
	if not (plays is Array) or i < 0 or i >= (plays as Array).size():
		return Rect2()
	return (foot as CanvasItem).get_global_transform() * (plays[i] as Rect2)



func screen_of(p: Vector3) -> Vector2:
	var cam: Camera3D = game.view_camera() if game != null and game.has_method("view_camera") else null
	if cam == null or cam.is_position_behind(p):
		return Vector2.INF
	return cam.unproject_position(p)


func view_size() -> Vector2:
	return _front.get_viewport_rect().size




func _process(delta: float) -> void :
	_t += delta
	if end_up:
		_end_t += delta
		_end.modulate.a = _ease(clampf(_end_t / 0.4, 0.0, 1.0))
	var now: = {}
	for it: Dictionary in items:
		var id: = String(it.get("id", ""))
		now[id] = true
		if not _seen.has(id):
			_seen[id] = {"born": _t, "gone": -1.0, "d": it}
		else:
			_seen[id].d = it
			_seen[id].gone = -1.0
	for id in _seen.keys():
		if not now.has(id):
			if float(_seen[id].gone) < 0.0:
				_seen[id].gone = _t
			elif _t - float(_seen[id].gone) > FADE:
				_seen.erase(id)
	while not _flashes.is_empty() and _t - float(_flashes[0].born) > FLASH:
		_flashes.pop_front()
	_place_card()
	_place_caption()
	_place_end()
	_world.queue_redraw()
	_front.queue_redraw()
	if _cap.visible:
		_cap.queue_redraw()
	if _card.visible:
		_card.queue_redraw()
	if _end.visible:
		_end.queue_redraw()



func _alpha(e: Dictionary) -> float:
	var a: = clampf((_t - float(e.born)) / 0.18, 0.0, 1.0)
	if float(e.gone) >= 0.0:
		a *= 1.0 - clampf((_t - float(e.gone)) / FADE, 0.0, 1.0)
	return a


func _breath(born: float) -> float:
	return 0.78 + 0.22 * sin((_t - born) * TAU / BREATH)


func _draw_front() -> void :
	_keys_at = Rect2()
	for id in _seen:
		var e: Dictionary = _seen[id]
		var d: Dictionary = e.d
		var a: = _alpha(e)
		if a <= 0.0:
			continue
		match String(d.get("t", "")):
			"frame":
				_frame(d.r, float(e.born), a, String(d.get("click", "")))
			"keys":
				_keys(d, float(e.born), a)
			"ghost":
				_ghost(d, float(e.born), a)
	for f: Dictionary in _flashes:
		var k: = clampf((_t - float(f.born)) / FLASH, 0.0, 1.0)
		var r: Rect2 = (f.r as Rect2).grow(FRAME_PAD + 14.0 * k)
		_rect_line(_front, r, Color(GOLD, 0.9 * (1.0 - k) * (1.0 - k)), 2.5 - 1.5 * k)



func _frame(r: Rect2, born: float, a: float, click: String) -> void :
	var g: = r.grow(FRAME_PAD)
	var k: = clampf((_t - born) / DRAW_ON, 0.0, 1.0)
	k = 1.0 - pow(1.0 - k, 3.0)
	var br: = _breath(born) if k >= 1.0 else 1.0

	for i in 3:
		var grow: = 2.0 + 2.5 * float(i)
		_rect_line(_front, g.grow(grow), Color(GOLD, a * k * br * (0.16 - 0.045 * float(i))), 3.0)

	_partial_rect(_front, g, k, Color(GOLD, a * (0.55 + 0.4 * br)), 1.6)

	if k >= 1.0:
		var c: = minf(12.0, minf(g.size.x, g.size.y) * 0.3)
		var col: = Color(GOLD, a * (0.75 + 0.25 * br))
		for p: Array in [[g.position, Vector2(1, 0), Vector2(0, 1)], [Vector2(g.end.x, g.position.y), Vector2(-1, 0), Vector2(0, 1)], 
				[g.end, Vector2(-1, 0), Vector2(0, -1)], [Vector2(g.position.x, g.end.y), Vector2(1, 0), Vector2(0, -1)]]:
			_front.draw_line(p[0], p[0] + p[1] * c, col, 2.6, true)
			_front.draw_line(p[0], p[0] + p[2] * c, col, 2.6, true)
	if click != "" and k >= 1.0:
		_click_cue(g, born, a, click)


func _rect_line(c: CanvasItem, r: Rect2, col: Color, w: float) -> void :
	c.draw_polyline(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), 
		r.position]), col, w, true)



func _partial_rect(c: CanvasItem, r: Rect2, k: float, col: Color, w: float) -> void :
	var pts: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	var per: = 2.0 * (r.size.x + r.size.y)
	var left: = per * k
	var line: = PackedVector2Array([pts[0]])
	for i in 4:
		var seg: float = (pts[i] as Vector2).distance_to(pts[i + 1])
		if left >= seg:
			line.append(pts[i + 1])
			left -= seg
		else:
			line.append((pts[i] as Vector2).lerp(pts[i + 1], left / maxf(seg, 0.001)))
			break
	if line.size() >= 2:
		c.draw_polyline(line, col, w, true)



func _click_cue(g: Rect2, born: float, a: float, click: String) -> void :
	var cyc: = fmod(_t - born, 1.5) / 1.5
	var c: = g.get_center()
	if cyc < 0.6:
		var k: = cyc / 0.6
		var rad: = lerpf(34.0, 10.0, 1.0 - pow(1.0 - k, 2.0))
		_front.draw_arc(c, rad, 0.0, TAU, 40, Color(GOLD, a * 0.85 * sin(k * PI)), 2.0, true)
	var vs: = view_size()
	var side: = Vector2(g.end.x + 16.0, c.y - 15.0)
	if side.x + 26.0 > vs.x - 8.0:
		side = Vector2(g.position.x - 16.0 - 22.0, c.y - 15.0)
	_mouse(_front, side, click, a, cyc)



var _sb_body: StyleBoxFlat = null
var _sb_left: StyleBoxFlat = null
var _sb_right: StyleBoxFlat = null
var _sb_key: StyleBoxFlat = null

var _keys_at: = Rect2()


func _boxes() -> void :
	if _sb_body != null:
		return
	_sb_body = StyleBoxFlat.new()
	_sb_body.set_corner_radius_all(11)
	_sb_body.corner_detail = 8
	_sb_body.set_border_width_all(1)
	_sb_left = StyleBoxFlat.new()
	_sb_left.corner_radius_top_left = 9
	_sb_left.corner_detail = 6
	_sb_right = StyleBoxFlat.new()
	_sb_right.corner_radius_top_right = 9
	_sb_right.corner_detail = 6
	_sb_key = StyleBoxFlat.new()
	_sb_key.set_corner_radius_all(5)
	_sb_key.corner_detail = 4
	_sb_key.set_border_width_all(1)
	_sb_key.shadow_offset = Vector2(0.0, 2.0)



func _mouse(c: CanvasItem, at: Vector2, btn: String, a: float, cyc: float) -> void :
	_boxes()
	var r: = Rect2(at, Vector2(22.0, 31.0))
	_sb_body.bg_color = Color(0.03, 0.035, 0.04, 0.62 * a)
	_sb_body.border_color = Color(1.0, 1.0, 1.0, 0.42 * a)
	c.draw_style_box(_sb_body, r)
	var press: = 1.0 if (cyc > 0.45 and cyc < 0.7) else 0.55
	var half: = Rect2(r.position + Vector2(2.0, 2.0), Vector2(r.size.x * 0.5 - 2.5, 11.0))
	if btn == "right":
		half.position.x = r.position.x + r.size.x * 0.5 + 0.5
	if btn == "left" or btn == "right" or btn == "drag":
		var hb: = _sb_right if btn == "right" else _sb_left
		hb.bg_color = Color(GOLD, a * press)
		c.draw_style_box(hb, half)
	c.draw_line(Vector2(r.get_center().x, r.position.y + 2.0), Vector2(r.get_center().x, r.position.y + 13.0), 
		Color(1.0, 1.0, 1.0, 0.35 * a), 1.0)
	if btn == "middle":

		c.draw_rect(Rect2(Vector2(r.get_center().x - 2.5, r.position.y + 4.0), Vector2(5.0, 9.0)), Color(GOLD, a))
	if btn == "wheel":
		var w: = Rect2(Vector2(r.get_center().x - 1.5, r.position.y + 5.0), Vector2(3.0, 7.0))
		c.draw_rect(w, Color(GOLD, a * press))
		var y: = r.position.y - 6.0
		c.draw_polyline(PackedVector2Array([Vector2(r.get_center().x - 4.0, y + 3.0), Vector2(r.get_center().x, y - 1.0), 
			Vector2(r.get_center().x + 4.0, y + 3.0)]), Color(GOLD, a * 0.8), 1.4, true)
		y = r.end.y + 6.0
		c.draw_polyline(PackedVector2Array([Vector2(r.get_center().x - 4.0, y - 3.0), Vector2(r.get_center().x, y + 1.0), 
			Vector2(r.get_center().x + 4.0, y - 3.0)]), Color(GOLD, a * 0.8), 1.4, true)





func _key(c: CanvasItem, r: Rect2, k: String, a: float, down: bool, done: bool) -> void :
	_boxes()
	var rr: = r
	if down:
		rr.position.y += 1.5
	var sb: = _sb_key
	sb.bg_color = Color(0.03, 0.035, 0.04, (0.78 if down else 0.6) * a)
	sb.border_color = Color(GOLD, (0.95 if down else (0.7 if done else 0.4)) * a)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.3 * a)
	sb.shadow_size = 0 if down else 3
	c.draw_style_box(sb, rr)
	var px: = 13 if k.length() <= 2 else 9
	var tw: = Dossier.width(Dossier.caps_font, k, px)
	Dossier.words(c, Dossier.caps_font, Vector2(rr.get_center().x - tw * 0.5, rr.get_center().y + px * 0.38), k, px, 
		Color(GOLD if down else INK, a))



func _keys(d: Dictionary, born: float, a: float) -> void :
	Dossier.type()
	var vs: = view_size()
	var cy: = cap_top() - 92.0
	var kset: = String(d.get("set", ""))
	var done: Dictionary = d.get("done", {})
	var beat: = fmod(_t - born, 0.36 * 4.0) / 0.36
	var s: = 30.0
	var g: = 5.0
	if kset == "camera":
		var groups: = [["MOVE", s * 3.0 + g * 2.0], ["ZOOM", 30.0], ["TURN", s * 2.0 + g]]
		var total: = 0.0
		for gr: Array in groups:
			total += float(gr[1])
		total += 2.0 * 44.0


		var row_w: = _drag_row_w() if drag_row else 0.0
		if drag_row:
			cy -= DRAG_ROW_H
		var x: = roundf(vs.x * 0.5 - total * 0.5)

		var wide: = maxf(total, row_w)
		var plate: = Rect2(roundf(vs.x * 0.5 - wide * 0.5) - 18.0, cy - s - g - 14.0, wide + 36.0, 
			s * 2.0 + g + 48.0 + (DRAG_ROW_H if drag_row else 0.0))
		_keys_at = plate
		LOOK.pane(_front, plate, 1.2 * a)
		if drag_row:
			_drag_row(Vector2(roundf(vs.x * 0.5 - row_w * 0.5), cy + s + 38.0), plate, born, a)
		var y0: = cy - s - g
		var y1: = cy

		var wasd: = [["W", Vector2(x + s + g, y0)], ["A", Vector2(x, y1)], ["S", Vector2(x + s + g, y1)], ["D", Vector2(x + 2.0 * (s + g), y1)]]
		for i in wasd.size():
			_key(_front, Rect2(wasd[i][1], Vector2(s, s)), String(wasd[i][0]), a, int(beat) % 4 == i and not done.get("move", false), bool(done.get("move", false)))
		_label(Vector2(x + (s * 3.0 + g * 2.0) * 0.5, y1 + s + 18.0), "MOVE", a, bool(done.get("move", false)))
		x += s * 3.0 + g * 2.0 + 44.0
		_mouse(_front, Vector2(x + 4.0, y1 - 14.0), "wheel", a, fmod(_t - born, 0.9) / 0.9)
		_label(Vector2(x + 15.0, y1 + s + 18.0), "ZOOM", a, bool(done.get("zoom", false)))
		x += 30.0 + 44.0
		_key(_front, Rect2(Vector2(x, y1), Vector2(s, s)), "Q", a, int(beat) % 2 == 0 and not done.get("turn", false), bool(done.get("turn", false)))
		_key(_front, Rect2(Vector2(x + s + g, y1), Vector2(s, s)), "E", a, int(beat) % 2 == 1 and not done.get("turn", false), bool(done.get("turn", false)))

		var mid: = Vector2(x + s + g * 0.5, y1 - 10.0)
		_front.draw_arc(mid, s * 0.8, PI * 1.15, PI * 1.85, 16, Color(GOLD, a * 0.7), 1.5, true)
		_label(Vector2(x + s + g * 0.5, y1 + s + 18.0), "TURN", a, bool(done.get("turn", false)))
	else:
		var keys: Array = d.get("keys", [])
		var w: = float(keys.size()) * (s + g) - g
		var x: = roundf(vs.x * 0.5 - w * 0.5)
		var plate: = Rect2(x - 14.0, cy - 12.0, w + 28.0, s + 24.0)
		_keys_at = plate
		LOOK.pane(_front, plate, 1.2 * a)
		for i in keys.size():
			_key(_front, Rect2(Vector2(x + float(i) * (s + g), cy), Vector2(s, s)), String(keys[i]), a, 
				int(beat) % maxi(keys.size(), 1) == i, false)



static var drag_row: = not UserArgs.args.has("--nodragtip")
const DRAG_ROW_H: = 50.0
const DRAG_HEAD: = "HOLD DOWN THE MIDDLE MOUSE BUTTON AND DRAG"
const DRAG_SUB: = "MOVES THE CAMERA A LOT FASTER"
const DRAG_HEAD_PX: = 11
const DRAG_SUB_PX: = 9

const DRAG_ICON_W: = 58.0


func _drag_row_w() -> float:
	return DRAG_ICON_W + 14.0 + maxf(Dossier.width(Dossier.caps_font, DRAG_HEAD, DRAG_HEAD_PX), 
		Dossier.width(Dossier.caps_font, DRAG_SUB, DRAG_SUB_PX))




func _drag_row(at: Vector2, plate: Rect2, born: float, a: float) -> void :
	_front.draw_line(Vector2(plate.position.x + 14.0, at.y - 9.0), Vector2(plate.end.x - 14.0, at.y - 9.0), 
		Color(1.0, 1.0, 1.0, 0.12 * a), 1.0)
	var cyc: = fmod(_t - born, 1.6) / 1.6
	var sway: = sin(cyc * TAU) * 7.0
	var mid: = Vector2(at.x + DRAG_ICON_W * 0.5, at.y + 15.5)

	for side in [-1.0, 1.0]:
		var tip: = mid + Vector2(side * 27.0, 0.0)
		var lit: = 0.45 + 0.45 * clampf(side * cos(cyc * TAU), 0.0, 1.0)
		_front.draw_polyline(PackedVector2Array([tip + Vector2( - side * 5.0, -5.0), tip, tip + Vector2( - side * 5.0, 5.0)]), 
			Color(GOLD, a * lit), 1.6, true)
	_mouse(_front, mid + Vector2(sway - 11.0, -15.5), "middle", a, 0.55)
	var tx: = at.x + DRAG_ICON_W + 14.0
	Dossier.words(_front, Dossier.caps_font, Vector2(tx, at.y + 13.0), DRAG_HEAD, DRAG_HEAD_PX, Color(INK, a))
	Dossier.words(_front, Dossier.caps_font, Vector2(tx, at.y + 27.0), DRAG_SUB, DRAG_SUB_PX, Color(GOLD, a))


func _label(mid: Vector2, s: String, a: float, done: bool) -> void :
	var w: = Dossier.width(Dossier.caps_font, s, 9)
	var x: = mid.x - w * 0.5
	if done:

		x += 7.0
		var o: = Vector2(x - 13.0, mid.y - 4.0)
		_front.draw_polyline(PackedVector2Array([o, o + Vector2(3.0, 3.0), o + Vector2(8.5, -3.5)]), Color(GOLD, a), 1.6, true)
	Dossier.words(_front, Dossier.caps_font, Vector2(x, mid.y), s, 9, Color(GOLD, a) if done else Color(MUTE, a))








func _ghost(d: Dictionary, born: float, a: float) -> void :
	var p0: Vector2 = d.get("a", Vector2.INF)
	var p1: Vector2 = d.get("b", Vector2.INF)
	if p1 == Vector2.INF:
		return
	var g: = String(d.get("g", "click"))
	var btn: = String(d.get("btn", "left"))
	var cyc: = fmod(_t - born, GHOST_LOOP) / GHOST_LOOP
	var at: = p1
	var down: = false
	var fade: = 1.0
	var rest: = p1 + Vector2(120.0, 90.0)
	match g:
		"click", "rclick":
			if cyc < 0.38:
				at = rest.lerp(p1, _ease(cyc / 0.38))
			elif cyc < 0.5:
				down = true
			if cyc > 0.82:
				fade = 1.0 - (cyc - 0.82) / 0.18
			if cyc >= 0.38 and cyc < 0.66:
				var k: = (cyc - 0.38) / 0.28
				_front.draw_arc(p1, 6.0 + 22.0 * k, 0.0, TAU, 32, Color(GOLD, a * (1.0 - k) * 0.9), 2.0, true)
		"box", "line", "hold":
			var hold: = 0.18 if g == "hold" else 0.0
			if cyc < 0.25:
				at = (p0 + Vector2(90.0, 70.0)).lerp(p0, _ease(cyc / 0.25))
			elif cyc < 0.25 + hold:
				at = p0
				down = true
				var k: = (cyc - 0.25) / maxf(hold, 0.001)
				_front.draw_arc(p0, 12.0, - PI * 0.5, - PI * 0.5 + TAU * k, 28, Color(GOLD, a * 0.9), 2.2, true)
			elif cyc < 0.7:
				var k: = (cyc - 0.25 - hold) / (0.45 - hold)
				at = p0.lerp(p1, _ease(k))
				down = true
				_drag_mark(g, p0, at, a)
			else:
				at = p1
				_drag_mark(g, p0, p1, a * (1.0 - clampf((cyc - 0.7) / 0.3, 0.0, 1.0)))
			if cyc > 0.86:
				fade = 1.0 - (cyc - 0.86) / 0.14
		"two":

			if cyc < 0.22:
				at = (p0 + Vector2(110.0, 80.0)).lerp(p0, _ease(cyc / 0.22))
			elif cyc < 0.3:
				at = p0
				down = true
				btn = "left"
			elif cyc < 0.6:
				at = p0.lerp(p1, _ease((cyc - 0.3) / 0.3))
				btn = "left"
			elif cyc < 0.7:
				at = p1
				down = true
				btn = "right"
			else:
				at = p1
				btn = "right"
			if cyc > 0.86:
				fade = 1.0 - (cyc - 0.86) / 0.14
	_arrow(at, a * fade * 0.86, down, btn if (down or g in ["rclick", "two"]) else "")


static func _ease(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


func _drag_mark(g: String, p0: Vector2, p1: Vector2, a: float) -> void :
	if g == "box":
		var r: = Rect2(p0, Vector2.ZERO).expand(p1)
		_front.draw_rect(r, Color(GOLD, 0.06 * a))
		_dashed_rect(r, Color(GOLD, 0.85 * a))
	elif g == "line":
		_front.draw_line(p0, p1, Color(GOLD, 0.85 * a), 3.0, true)
		_front.draw_circle(p0, 3.5, Color(GOLD, a))
	elif g == "hold":
		_front.draw_line(p0, p1, Color(GOLD, 0.85 * a), 2.0, true)
		var dir: = (p1 - p0).normalized() if p1.distance_to(p0) > 1.0 else Vector2.RIGHT
		var n: = Vector2( - dir.y, dir.x)
		_front.draw_colored_polygon(PackedVector2Array([p1 + dir * 9.0, p1 - dir * 4.0 + n * 6.0, p1 - dir * 4.0 - n * 6.0]), 
			Color(GOLD, 0.9 * a))


func _dashed_rect(r: Rect2, col: Color) -> void :
	var pts: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for i in 4:
		_front.draw_dashed_line(pts[i], pts[i + 1], col, 1.5, 6.0)



func _arrow(tip: Vector2, a: float, down: bool, btn: String) -> void :
	if a <= 0.01:
		return
	var s: = 0.92 if down else 1.0
	var pts: = PackedVector2Array([Vector2(0, 0), Vector2(0, 17), Vector2(4.2, 13.2), Vector2(7.2, 19.6), Vector2(9.8, 18.4), 
		Vector2(6.9, 12.2), Vector2(12.2, 12.2), Vector2(0, 0)])
	var out: = PackedVector2Array()
	for p in pts:
		out.append(tip + p * s * 1.25)
	_front.draw_colored_polygon(out, Color(1.0, 1.0, 1.0, a))
	_front.draw_polyline(out, Color(0.0, 0.0, 0.0, a * 0.85), 1.2, true)
	if btn != "":
		_mouse(_front, tip + Vector2(18.0, 16.0), btn, a, 0.55 if down else 0.0)




func _draw_world() -> void :
	var cam: Camera3D = game.view_camera() if game != null and game.has_method("view_camera") else null
	if cam == null:
		return
	for id in _seen:
		var e: Dictionary = _seen[id]
		var d: Dictionary = e.d
		var a: = _alpha(e)
		if a <= 0.0:
			continue
		var col: Color = RED if bool(d.get("red", false)) else GOLD
		match String(d.get("t", "")):
			"ring":
				_ring(cam, d.at, float(d.get("r", 2.0)), Color(col, a * 0.95), 2.4, false)
				var k: = fmod((_t - float(e.born)) * 0.75, 1.0)
				_ring(cam, d.at, float(d.get("r", 2.0)) * (1.0 + 0.5 * k), Color(col, a * (1.0 - k) * 0.55), 1.6, false)
			"dot":
				_ring(cam, d.at, float(d.get("r", 1.0)), Color(col, a * 0.9), 2.0, false)
			"pin":
				_pin(cam, d.at, String(d.get("word", "")), a, float(e.born), col)
			"road":
				_road(cam, d.path, a)
			"line3":
				_line3(cam, d.a, d.b, a, float(e.born), col)
			"chain":
				_chain(cam, d.pts, d.get("words", []), a, float(e.born))
			"ghostring":
				_ring(cam, d.at, float(d.get("r", 6.0)), Color(col, a * 0.7), 2.0, true)



func _ring(cam: Camera3D, c: Vector3, r: float, col: Color, w: float, dashed: bool) -> void :
	var n: = 56 if r > 18.0 else 36
	var pts: = PackedVector2Array()
	for i in n + 1:
		var ang: = TAU * float(i) / float(n)
		var p: = Vector3(c.x + cos(ang) * r, c.y + 0.12, c.z + sin(ang) * r)
		if cam.is_position_behind(p):
			return
		pts.append(cam.unproject_position(p))
	if dashed:
		var phase: = int(_t * 6.0)
		for i in n:
			if (i + phase) % 4 < 2:
				_world.draw_line(pts[i], pts[i + 1], col, w, true)
	else:
		_world.draw_polyline(pts, col, w, true)



func _pin(cam: Camera3D, at: Vector3, word: String, a: float, born: float, col: Color) -> void :
	if cam.is_position_behind(at):
		return
	var s: = cam.unproject_position(at + Vector3.UP * 0.1)
	var bob: = 3.0 * sin((_t - born) * 2.2)
	var rise: = 48.0 * _ease(clampf((_t - born) / 0.35, 0.0, 1.0))
	var top: = s - Vector2(0.0, rise + bob)
	_world.draw_line(s, top, Color(col, a * 0.9), 2.0, true)
	_world.draw_circle(s, 3.5, Color(col, a))
	_world.draw_circle(top, 4.5, Color(col, a))
	if word != "":
		Dossier.type()
		var w: = Dossier.width(Dossier.caps_font, word, 9) + 18.0
		var r: = Rect2(top + Vector2( - w * 0.5, -30.0), Vector2(w, 20.0))
		LOOK.pane(_world, r, 1.3 * a)
		Dossier.words(_world, Dossier.caps_font, r.position + Vector2(9.0, 13.5), word, 9, Color(col, a))



func _road(cam: Camera3D, path: PackedVector3Array, a: float) -> void :
	var pts: = PackedVector2Array()
	for p in path:
		if cam.is_position_behind(p):
			continue
		pts.append(cam.unproject_position(p + Vector3.UP * 0.15))
	if pts.size() < 2:
		return
	_world.draw_polyline(pts, Color(GOLD, 0.22 * a), 9.0, true)
	var dash: = 16.0
	var period: = dash * 2.0
	var carried: = - fmod(_t * 55.0, period)
	for i in pts.size() - 1:
		var p0: = pts[i]
		var p1: = pts[i + 1]
		var seg: = p0.distance_to(p1)
		if seg <= 0.001:
			continue
		var dir: = (p1 - p0) / seg
		var s: = carried
		while s < seg:
			var d0: = maxf(s, 0.0)
			var d1: = minf(s + dash, seg)
			if d1 > d0:
				_world.draw_line(p0 + dir * d0, p0 + dir * d1, Color(GOLD, 0.9 * a), 3.0, true)
			s += period
		carried = s - seg



func _line3(cam: Camera3D, p0: Vector3, p1: Vector3, a: float, born: float, col: = GOLD) -> void :
	if cam.is_position_behind(p0) or cam.is_position_behind(p1):
		return
	var s0: = cam.unproject_position(p0 + Vector3.UP * 0.12)
	var s1: = cam.unproject_position(p1 + Vector3.UP * 0.12)
	var k: = fmod((_t - born) / 2.2, 1.0)
	var e: = s0.lerp(s1, _ease(clampf(k / 0.6, 0.0, 1.0)))
	_world.draw_dashed_line(s0, s1, Color(col, 0.35 * a), 2.0, 8.0)
	_world.draw_line(s0, e, Color(col, 0.9 * a), 3.0, true)
	_world.draw_circle(s0, 4.0, Color(col, a))
	_world.draw_circle(s1, 4.0, Color(col, 0.6 * a))



func _chain(cam: Camera3D, pts: Array, words: Array, a: float, born: float) -> void :
	var sp: Array = []
	for p in pts:
		if cam.is_position_behind(p):
			return
		sp.append(cam.unproject_position((p as Vector3) + Vector3.UP * 0.2))
	var grow: = clampf((_t - born) / 1.6, 0.0, 1.0) * float(maxi(sp.size() - 1, 1))
	for i in sp.size() - 1:
		var k: = clampf(grow - float(i), 0.0, 1.0)
		if k <= 0.0:
			break
		var p0: Vector2 = sp[i]
		var p1: Vector2 = p0.lerp(sp[i + 1], _ease(k))
		_world.draw_line(p0, p1, Color(GOLD, 0.3 * a), 8.0, true)
		_world.draw_dashed_line(p0, p1, Color(GOLD, 0.9 * a), 3.0, 12.0)
	for i in sp.size():
		if grow < float(i) - 0.02:
			break
		_world.draw_circle(sp[i], 7.0, Color(0.03, 0.035, 0.04, 0.7 * a))
		_world.draw_arc(sp[i], 7.0, 0.0, TAU, 24, Color(GOLD, a), 2.0, true)
		if i < words.size():
			Dossier.type()
			var w: = Dossier.width(Dossier.caps_font, String(words[i]), 9) + 16.0
			var r: = Rect2(sp[i] + Vector2( - w * 0.5, 12.0), Vector2(w, 19.0))
			LOOK.pane(_world, r, 1.3 * a)
			Dossier.words(_world, Dossier.caps_font, r.position + Vector2(8.0, 13.0), String(words[i]), 9, Color(GOLD, a))






func card_top() -> float:
	var y: = HOME_TOP
	if game == null or not is_instance_valid(game):
		return y
	var intel = game.get_node_or_null("PrisonerIntel")
	if intel != null and intel.get("_banner") is Dictionary and not (intel.get("_banner") as Dictionary).is_empty():
		y = maxf(y, PrisonerIntel.TOP + PrisonerIntel.BANNER_H + CARD_UNDER)
	var nc = command.get("_nuke_clock") if command != null and is_instance_valid(command) else null
	if nc != null and is_instance_valid(nc) and nc.has_method(&"plates") and not (nc.plates() as Array).is_empty():
		y = maxf(y, NukeCountdown.TOP + NukeCountdown.PLATE.y + CARD_UNDER)
	return y


func _card_size() -> Vector2:
	return _lay_card(view_size().x).size




func _lay_card(vs_x: float) -> Dictionary:
	if not _card_lay.is_empty() and is_equal_approx(float(_card_lay.vs_x), vs_x):
		return _card_lay
	Dossier.type()
	var lead: = 30.0 if String(card.get("mouse", "")) != "" else 0.0
	var keys: Array = card.get("keys", [])
	for k in keys:
		lead += LOOK.cap_w(String(k)) + 5.0
	if not keys.is_empty():
		lead += 4.0
	var line: = String(card.get("line", ""))
	var lines: = PackedStringArray([line])
	var w: = CARD_W
	if not old_card:


		var head: = Dossier.width(Dossier.caps_font, _card_head(), 9) + 16.0
		if bool(card.get("skip", true)):
			head += Dossier.width(Dossier.caps_font, "SKIP", 9) + 24.0
		if bool(card.get("look", false)):
			head += Dossier.width(Dossier.caps_font, "LOOK", 9) + 24.0
		if int(card.get("of", 0)) > 0:
			head += Dossier.width(Dossier.caps_font, _card_count(), 9)
		var ticks: = 0.0
		for tk: Array in card.get("ticks", []):
			ticks += Dossier.width(Dossier.caps_font, String(tk[0]), 9) + 26.0 + (6.0 if ticks > 0.0 else 0.0)
		var need: = maxf(lead + Dossier.width(Dossier.body_font, line, CARD_PX), maxf(head, ticks))
		var most: = maxf(CARD_W, minf(CARD_W_MAX, vs_x - 2.0 * CARD_EDGE))
		w = clampf(ceilf(need + 2.0 * CARD_PAD), CARD_W, most)
		lines = lines_of(Dossier.body_font, line, CARD_PX, w - 2.0 * CARD_PAD - lead)
	var h: = 62.0 + CARD_LINE * float(maxi(lines.size() - 1, 0))
	if not (card.get("ticks", []) as Array).is_empty():
		h += 22.0
	_card_lay = {"vs_x": vs_x, "size": Vector2(w, h), "lines": lines, "lead": lead}
	return _card_lay



func _card_head() -> String:
	var ch: = int(card.get("chapter", 0))
	return "%d  ·  %s" % [ch, String(STEPS.CHAPTER[clampi(ch, 0, STEPS.CHAPTER.size() - 1)])]



func _card_count() -> String:
	return "%d / %d" % [int(card.get("at", 0)) + 1, int(card.get("of", 0))]




static func lines_of(f: Font, s: String, px: int, w: float) -> PackedStringArray:
	var words: = s.split(" ", false)
	if words.size() < 2 or Dossier.width(f, s, px) <= w:
		return PackedStringArray([s])
	var sentences: = PackedStringArray()
	var cur: = ""
	for word: String in words:
		cur = word if cur == "" else cur + " " + word
		if word.ends_with(".") or word.ends_with("?") or word.ends_with("!"):
			sentences.append(cur)
			cur = ""
	if cur != "":
		sentences.append(cur)
	if sentences.size() > 1:
		var each_fits: = true
		for t: String in sentences:
			if Dossier.width(f, t, px) > w:
				each_fits = false
				break
		if each_fits:
			return sentences
	var out: = PackedStringArray()
	cur = ""
	for word: String in words:
		var t: String = word if cur == "" else cur + " " + word
		if cur != "" and Dossier.width(f, t, px) > w:
			out.append(cur)
			cur = word
		else:
			cur = t
	if cur != "":
		out.append(cur)
	return out




func _say(c: CanvasItem, into: Array, part: String, f: Font, at: Vector2, s: String, px: int, col: Color, 
		right: = false, box: = Rect2()) -> float:
	var w: = Dossier.words(c, f, at, s, px, col, right)
	if keep_parts and s != "":
		into.append({"part": part, "text": s, "rect": _text_rect(f, Vector2(at.x - w if right else at.x, at.y), s, px), 
			"box": box})
	return w



func _kept(into: Array, part: String, s: String, r: Rect2, box: = Rect2()) -> void :
	if keep_parts:
		into.append({"part": part, "text": s, "rect": r, "box": box})



static func _text_rect(f: Font, at: Vector2, s: String, px: int) -> Rect2:
	return Rect2(at.x, at.y - f.get_ascent(px), Dossier.width(f, s, px), f.get_ascent(px) + f.get_descent(px))





func drawn(which: String) -> Dictionary:
	var c: = _card if which == "card" else _end
	return {"up": c.visible, "size": c.size, "parts": (_card_drawn if which == "card" else _end_drawn).duplicate()}


func _place_card() -> void :
	var on: = not card.is_empty() and not end_up and String(card.get("line", "")) != ""
	if _card.visible != on:
		_card.visible = on
	if not on:
		return
	var vs: = view_size()
	var s: = _card_size()
	var at: = Vector2(roundf((vs.x - s.x) * 0.5), roundf(card_top()))
	if _card.position != at:
		_card.position = at
	if _card.size != s:
		ScreenFit.resize(_card, s)


func _draw_card() -> void :
	if card.is_empty():
		return
	Dossier.type()
	_card_drawn.clear()
	var lay: = _lay_card(view_size().x)
	var r: = Rect2(Vector2.ZERO, _card.size)
	LOOK.pane(_card, r, 1.15)
	var x: = CARD_PAD

	_say(_card, _card_drawn, "head", Dossier.caps_font, Vector2(x, 17.0), _card_head(), 9, Color(GOLD, 0.88))
	_card_rects.clear()
	var rx: = r.end.x - CARD_PAD
	if bool(card.get("skip", true)):
		var sw: = Dossier.width(Dossier.caps_font, "SKIP", 9) + 16.0
		var sr: = Rect2(rx - sw, 6.0, sw, 17.0)
		LOOK.tile(_card, sr, LOOK.HOT if _card_hover == "skip" else LOOK.QUIET)
		_say(_card, _card_drawn, "skip", Dossier.caps_font, sr.position + Vector2(8.0, 12.0), "SKIP", 9, 
			INK if _card_hover == "skip" else Color(INK, 0.7), false, sr)
		_card_rects["skip"] = sr
		rx = sr.position.x - 8.0
	if bool(card.get("look", false)):
		var lw: = Dossier.width(Dossier.caps_font, "LOOK", 9) + 16.0
		var lr: = Rect2(rx - lw, 6.0, lw, 17.0)
		LOOK.tile(_card, lr, LOOK.ON)
		_say(_card, _card_drawn, "look", Dossier.caps_font, lr.position + Vector2(8.0, 12.0), "LOOK", 9, GOLD, false, lr)
		_card_rects["look"] = lr
		rx = lr.position.x - 8.0
	if int(card.get("of", 0)) > 0:
		_say(_card, _card_drawn, "count", Dossier.caps_font, Vector2(rx, 17.0), _card_count(), 9, Color(INK, 0.42), true)

	var lines: PackedStringArray = lay.lines
	var y: = 44.0
	var mid: = CARD_LINE * float(lines.size() - 1) * 0.5
	var lx: = x
	var mouse: = String(card.get("mouse", ""))
	if mouse != "":
		_mouse(_card, Vector2(lx, y - 20.0 + mid), mouse, 1.0, fmod(_t, 1.5) / 1.5)
		_kept(_card_drawn, "mouse", "", Rect2(lx, y - 20.0 + mid, 22.0, 31.0))
		lx += 30.0
	for k in card.get("keys", []):
		var cw: = LOOK.cap_w(String(k))
		LOOK.cap(_card, lx + cw, y - 5.0 + mid, String(k))
		_kept(_card_drawn, "key", String(k), Rect2(roundf(lx), roundf(y - 12.0 + mid), cw, 14.0))
		lx += cw + 5.0
	if not (card.get("keys", []) as Array).is_empty():
		lx += 4.0
	if old_card:
		var line: = String(card.get("line", ""))
		var lw2: = r.size.x - (lx - r.position.x) - CARD_PAD
		_card.draw_string(Dossier.body_font, Vector2(lx, y), line, HORIZONTAL_ALIGNMENT_LEFT, lw2, CARD_PX, INK)

		_kept(_card_drawn, "line", line, _text_rect(Dossier.body_font, Vector2(lx, y), line, CARD_PX))
	else:
		for i in lines.size():
			_say(_card, _card_drawn, "line", Dossier.body_font, Vector2(lx, y + CARD_LINE * float(i)), lines[i], CARD_PX, INK)
	y += CARD_LINE * float(lines.size() - 1)

	var ticks: Array = card.get("ticks", [])
	if not ticks.is_empty():
		var tx: = x
		for tk: Array in ticks:
			var on: = bool(tk[1])
			var label: = String(tk[0])
			var bw: = Dossier.width(Dossier.caps_font, label, 9) + 26.0
			var br: = Rect2(tx, y + 10.0, bw, 18.0)
			LOOK.tile(_card, br, LOOK.ON if on else LOOK.QUIET)
			var box: = Rect2(br.position + Vector2(6.0, 5.0), Vector2(8.0, 8.0))
			_card.draw_rect(box, Color(GOLD, 0.9) if on else Color(1.0, 1.0, 1.0, 0.25), on)
			_kept(_card_drawn, "tick", "", br)
			_say(_card, _card_drawn, "tick", Dossier.caps_font, br.position + Vector2(19.0, 12.5), label, 9, 
				GOLD if on else Color(INK, 0.7), false, br)
			tx += bw + 6.0

	var done: = clampf(float(card.get("done", 0.0)), 0.0, 1.0)
	var foot: = Rect2(r.position.x + 8.0, r.end.y - 3.0, r.size.x - 16.0, 1.0)
	_card.draw_rect(foot, Color(1.0, 1.0, 1.0, 0.08))
	_card.draw_rect(Rect2(foot.position, Vector2(foot.size.x * done, 1.0)), Color(GOLD, 0.85))


func _card_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var h: = ""
		for k in _card_rects:
			if (_card_rects[k] as Rect2).grow(3.0).has_point((e as InputEventMouseMotion).position):
				h = String(k)
		if h != _card_hover:
			_card_hover = h
			_card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" else Control.CURSOR_ARROW
			_card.queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
	and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var p: = (e as InputEventMouseButton).position
		if _card_rects.has("skip") and (_card_rects.skip as Rect2).grow(3.0).has_point(p):
			skip_pressed.emit()
		elif _card_rects.has("look") and (_card_rects.look as Rect2).grow(3.0).has_point(p):
			look_pressed.emit()
		_card.accept_event()





func cap_top() -> float:
	if _cap.visible:
		return _cap.position.y
	return view_size().y - CAP_FLOOR - 70.0



func _chunk_now() -> int:
	var out: = -1
	for k in cap_chunks.size():
		var idx: Array = cap_chunks[k]
		if idx.is_empty():
			continue
		if float((cap_words[int(idx[0])] as Dictionary).get("t", 0.0)) <= cap_t:
			out = k
	return out


func _cap_font() -> Font:
	return MenuStyle.font(560, 22)




func _cap_floor(vs: Vector2, w: float) -> float:
	var y: = vs.y - CAP_FLOOR
	var band: = Rect2((vs.x - w) * 0.5, vs.y * 0.55, w, vs.y * 0.45)
	if command != null and is_instance_valid(command) and command.has_method("panel_rects"):
		for r: Rect2 in command.panel_rects():
			if r.intersects(band):
				y = minf(y, r.position.y - CAP_GAP)
	return y


func _place_caption() -> void :
	var k: = _chunk_now() if cap_t >= 0.0 else -1
	var on: = k >= 0 and not end_up
	if _cap.visible != on:
		_cap.visible = on
	if not on:
		_cap_layout = {}
		return
	var vs: = view_size()
	if int(_cap_layout.get("chunk", -1)) != k or _cap_layout.get("vs") != vs or _cap_layout.get("words") != cap_words:
		_cap_layout = _lay_chunk(k, vs)
	var s: Vector2 = _cap_layout.size
	var at: = Vector2(roundf((vs.x - s.x) * 0.5), roundf(_cap_floor(vs, s.x) - s.y))
	if _cap.position != at:
		_cap.position = at
	if _cap.size != s:
		ScreenFit.resize(_cap, s)


func _lay_chunk(k: int, vs: Vector2) -> Dictionary:
	var font: = _cap_font()
	var idx: Array = cap_chunks[k]
	var max_w: = minf(CAP_W_MAX, vs.x - 120.0)
	var space: = font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, CAP_PX).x
	var lines: Array = []
	var line: Array = []
	var lw: = 0.0
	for i in idx:
		var text: = String((cap_words[int(i)] as Dictionary).get("w", ""))
		var ww: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, CAP_PX).x
		var add: = ww if line.is_empty() else space + ww
		if not line.is_empty() and lw + add > max_w:
			lines.append({"words": line, "w": lw})
			line = []
			lw = 0.0
			add = ww
		line.append({"i": int(i), "text": text, "w": ww, "x": lw + add - ww})
		lw += add
	if not line.is_empty():
		lines.append({"words": line, "w": lw})
	var widest: = 0.0
	for l: Dictionary in lines:
		widest = maxf(widest, float(l.w))
	var size: = Vector2(maxf(widest, 160.0) + CAP_PAD.x * 2.0, float(lines.size()) * CAP_LINE + CAP_PAD.y * 2.0)
	return {"chunk": k, "lines": lines, "size": size, "vs": vs, "words": cap_words}


func _draw_caption() -> void :
	var k: = _chunk_now()
	if k < 0 or _cap_layout.is_empty():
		return
	var plate: = Rect2(Vector2.ZERO, _cap.size)
	LOOK.pane(_cap, plate, 1.25, true)
	var font: = _cap_font()
	var ascent: = font.get_ascent(CAP_PX)
	var lines: Array = _cap_layout.lines
	for li in lines.size():
		var l: Dictionary = lines[li]
		var x0: = (plate.size.x - float(l.w)) * 0.5
		var y: = CAP_PAD.y + CAP_LINE * float(li) + ascent
		for e: Dictionary in l.words:
			var w: Dictionary = cap_words[int(e.i)]
			var t0: = float(w.get("t", 0.0))
			if cap_t < t0:
				continue
			var age: = cap_t - t0
			var k2: = clampf(age / POP_T, 0.0, 1.0)
			var pop: = 1.0 + POP * (1.0 - k2) * (1.0 - k2)
			var said: = cap_t >= t0 + float(w.get("d", 0.2)) + 0.04
			var col: = INK if said else GOLD
			col.a = clampf(age / 0.06, 0.0, 1.0)
			var centre: = Vector2(x0 + float(e.x) + float(e.w) * 0.5, y - ascent * 0.36 - 4.0 * (1.0 - k2))
			_cap.draw_set_transform(centre, 0.0, Vector2(pop, pop))
			_cap.draw_string(font, Vector2( - float(e.w) * 0.5 + 1.0, ascent * 0.36 + 1.0), String(e.text), 
				HORIZONTAL_ALIGNMENT_LEFT, -1, CAP_PX, Color(0.0, 0.0, 0.0, col.a * 0.6))
			_cap.draw_string(font, Vector2( - float(e.w) * 0.5, ascent * 0.36), String(e.text), HORIZONTAL_ALIGNMENT_LEFT, 
				-1, CAP_PX, col)
			_cap.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)



func caption_rect() -> Rect2:
	return Rect2(_cap.position, _cap.size) if _cap.visible and not _cap_layout.is_empty() else Rect2()




func keys_rect() -> Rect2:
	return _keys_at




func said_x() -> float:
	if not _cap.visible or _cap_layout.is_empty():
		return -1.0
	var out: = -1.0
	for l: Dictionary in _cap_layout.lines:
		var x0: = (_cap.size.x - float(l.w)) * 0.5
		for e: Dictionary in l.words:
			if float((cap_words[int(e.i)] as Dictionary).get("t", 0.0)) <= cap_t:
				out = x0 + float(e.x) + float(e.w) * 0.5
	return out



func frame_of(r: Rect2) -> Rect2:
	return r.grow(FRAME_PAD)



func arrows_up() -> Array:
	return _pen.call("up") if _pen != null and is_instance_valid(_pen) else []



func screen_parts() -> Array:
	var out: Array = []
	for c: Control in [_card, _cap, _end]:
		if c.visible:
			out.append(Rect2(c.position, c.size))
	return out




const END_W: = 470.0


const END_PX: = 13
const END_LINE: = 19.0
const END_SAY_Y: = 62.0
const END_HAIR: = 112.0
const END_SAY: = "The enemy general has been holding back. Keep playing and he wakes up, or start a skirmish of your own."
const END_CHOICES: = [["keep", "KEEP PLAYING"], ["skirmish", "DEMO SKIRMISH"], ["menu", "MAIN MENU"]]



func _lay_end() -> Dictionary:
	if not _end_lay.is_empty():
		return _end_lay
	Dossier.type()
	var lines: PackedStringArray = PackedStringArray([END_SAY]) if old_card else lines_of(Dossier.body_font, END_SAY, END_PX, 
		END_W - 48.0)
	var hair: = maxf(END_HAIR, END_SAY_Y + END_LINE * float(lines.size() - 1) + 31.0)
	_end_lay = {"lines": lines, "hair": hair, "choices": hair + 16.0, "size": Vector2(END_W, hair + 84.0)}
	return _end_lay


func _place_end() -> void :
	if not end_up:
		return
	var vs: = view_size()
	var s: Vector2 = _lay_end().size
	var at: = Vector2(roundf((vs.x - s.x) * 0.5), roundf(vs.y * 0.36 - s.y * 0.5))
	var rise: = 10.0 * (1.0 - _ease(clampf(_end_t / 0.4, 0.0, 1.0)))
	at.y += roundf(rise)
	if _end.position != at:
		_end.position = at
	if _end.size != s:
		ScreenFit.resize(_end, s)


func _draw_end() -> void :
	Dossier.type()
	_end_drawn.clear()
	var lay: = _lay_end()
	var r: = Rect2(Vector2.ZERO, _end.size)
	LOOK.pane(_end, r, 1.5, true)
	_say(_end, _end_drawn, "title", Dossier.caps_font, Vector2(24.0, 34.0), "THAT IS THE BASICS", 12, GOLD)
	var lines: PackedStringArray = lay.lines
	if old_card:
		_end.draw_string(Dossier.body_font, Vector2(24.0, END_SAY_Y), END_SAY, HORIZONTAL_ALIGNMENT_LEFT, END_W - 48.0, 
			END_PX, Color(INK, 0.82))

		_kept(_end_drawn, "say", END_SAY, _text_rect(Dossier.body_font, Vector2(24.0, END_SAY_Y), END_SAY, END_PX))
	else:
		for i in lines.size():
			_say(_end, _end_drawn, "say", Dossier.body_font, Vector2(24.0, END_SAY_Y + END_LINE * float(i)), lines[i], 
				END_PX, Color(INK, 0.82))
	LOOK.hair(_end, 20.0, END_W - 20.0, float(lay.hair), 0.14)
	_end_rects.clear()
	var bw: = (END_W - 48.0 - 16.0) / 3.0
	for i in END_CHOICES.size():
		var key: = String(END_CHOICES[i][0])
		var br: = Rect2(24.0 + float(i) * (bw + 8.0), float(lay.choices), bw, 40.0)
		var hot: = _end_hover == key
		LOOK.tile(_end, br, LOOK.ON if (i == 0 or hot) else LOOK.QUIET)
		var word: = String(END_CHOICES[i][1])
		if key == "skirmish" and not DEMO_FRONT.on:
			word = "SKIRMISH RTS"
		var tw: = Dossier.width(Dossier.caps_font, word, 10)
		_kept(_end_drawn, "choice", "", br)
		_say(_end, _end_drawn, "choice", Dossier.caps_font, br.position + Vector2((bw - tw) * 0.5, 24.5), word, 10, 
			GOLD if (i == 0 or hot) else INK, false, br)
		_end_rects[key] = br


func _end_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var h: = ""
		for k in _end_rects:
			if (_end_rects[k] as Rect2).has_point((e as InputEventMouseMotion).position):
				h = String(k)
		if h != _end_hover:
			_end_hover = h
			_end.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" else Control.CURSOR_ARROW
			_end.queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
	and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		for k in _end_rects:
			if (_end_rects[k] as Rect2).has_point((e as InputEventMouseButton).position):
				end_chosen.emit(String(k))
		_end.accept_event()



func choose(key: String) -> void :
	end_chosen.emit(key)
