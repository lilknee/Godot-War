class_name DeliveryTally
extends CanvasLayer


















































const LIFE: = 2.65
const FADE_IN: = 0.12
const FADE_OUT: = 0.55


const RISE: = 30.0



const LIFT: = 6.4



const TYPE_STEP: = 0.075

const LABEL_FADE: = 0.22


const ROW_STAGGER: = 0.3
const ROW_H: = 21.0



const RULE_OPEN: = 0.3



const FONT_VALUE: = 17
const FONT_LABEL: = 9

static var COL_SUPPLY: = Color(0.96, 0.83, 0.42)



static var COL_TOWN: = Color(1.0, 0.64, 0.3)
static var COL_AMMO: = Color(0.58, 0.86, 0.98)
static var COL_RULE: = Color(0.92, 0.94, 0.97)










static var COL_SHADE: = Color(0.02, 0.03, 0.04, 0.8)
const HALO: = 1.2
const HALO_DIRS: = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), 
	Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0.7, -0.7), Vector2(-0.7, -0.7)]

var game: Node = null


var _live: Array = []
var _surface: Control = null


func _ready() -> void :
	name = "DeliveryTally"
	BaseWorth.warm()



	layer = 6
	_surface = Control.new()




	_surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(_surface)
	_surface.draw.connect(_draw_all)
	add_child(_surface)
	set_process(false)









func add(at: Vector3, rows: Array, k: = -1.0) -> void :
	if rows.is_empty():
		return
	if BaseWorth.on:

		var load: = String(rows[0][1]) == "SUPPLY"
		var b: Fob = _base_at(at)
		if k < 0.0:
			k = float(game.supply.haul_k(b)) if load and b != null else 1.0
		if load:
			BaseWorth.deliveries += 1
		_live.append({"at": at, "rows": rows, "t": 0.0, "ticked": 0, "k": maxf(k, 1.0), "base": b})
		set_process(true)
		_surface.queue_redraw()
		return
	_live.append({"at": at, "rows": rows, "t": 0.0, "ticked": 0, "k": maxf(k, 1.0)})
	set_process(true)
	_surface.queue_redraw()


func clear() -> void :
	_live.clear()
	set_process(false)
	if _surface != null:
		_surface.queue_redraw()


func _process(delta: float) -> void :
	for i in range(_live.size() - 1, -1, -1):
		var e: Dictionary = _live[i]
		e.t += delta
		if e.t > LIFE + ROW_STAGGER * float((e.rows as Array).size()):
			_live.remove_at(i)
			continue
		_tick_sound(e)
	if _live.is_empty():
		set_process(false)
	_surface.queue_redraw()









func _tick_sound(e: Dictionary) -> void :
	var want: = 0
	for r in e.rows.size():
		want += _shown(e, r)
	if want <= int(e.ticked):
		return
	e.ticked = want
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, e.at, Game.Sfx.TALLY, false)



func _shown(e: Dictionary, r: int) -> int:
	var s: = String(e.rows[r][0])
	var t: float = float(e.t) - ROW_STAGGER * float(r)
	if t <= 0.0:
		return 0
	return clampi(int(t / TYPE_STEP), 0, s.length())


func _draw_all() -> void :
	if game == null or game.view_camera() == null:
		return
	var cam: Camera3D = game.view_camera()
	Dossier.type()
	var font: Font = Dossier.num_font
	for e: Dictionary in _live:
		var at: Vector3 = e.at + Vector3.UP * LIFT
		if cam.is_position_behind(at):
			continue
		_draw_one(font, cam.unproject_position(at), e)


func _draw_one(font: Font, origin: Vector2, e: Dictionary) -> void :
	if BaseWorth.on:
		_draw_pane(origin, e)
		return
	var rows: Array = e.rows
	var top: = origin - Vector2(0.0, ROW_H * float(rows.size()) * 0.5)












	var vw: = 0.0
	var lw: = 0.0
	for row: Array in rows:
		vw = maxf(vw, font.get_string_size(String(row[0]), 
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_VALUE).x)
		lw = maxf(lw, Dossier.width(Dossier.caps_font, String(row[1]), FONT_LABEL))
	var total: = vw + GAP + lw
	var left: = origin.x - total * 0.5

	for r in rows.size():
		var t: float = float(e.t) - ROW_STAGGER * float(r)
		if t <= 0.0:
			continue
		var a: = _alpha(t)
		if a <= 0.003:
			continue



		var lift: = RISE * _ease(clampf(float(e.t) / LIFE, 0.0, 1.0))
		_draw_row(font, Vector2(left, top.y + ROW_H * float(r) - lift), vw, 
			rows[r], _shown(e, r), t, a)

	var t0: float = float(e.t)
	var a0: = _alpha(t0)
	if a0 > 0.003:
		var lift: = RISE * _ease(clampf(t0 / LIFE, 0.0, 1.0))
		var y: = top.y + ROW_H * float(rows.size()) - lift + 1.0


		var w: = total * 0.5 * clampf(t0 / RULE_OPEN, 0.0, 1.0)


		_surface.draw_line(Vector2(origin.x - w, y + 1.0), 
			Vector2(origin.x + w, y + 1.0), Color(COL_SHADE, 0.55 * a0), 2.0, true)
		_surface.draw_line(Vector2(origin.x - w, y), Vector2(origin.x + w, y), 
			Color(COL_RULE, 0.55 * a0), 1.0, true)



const GAP: = 7.0




func _draw_row(font: Font, left: Vector2, vw: float, row: Array, shown: int, 
		t: float, a: float) -> void :
	var value: = String(row[0])
	var label: = String(row[1])
	var col: Color = row[2]

	var typed: = value.substr(0, shown)
	if typed != "":




		var full: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 
			FONT_VALUE).x
		_haloed(font, Vector2(left.x + vw - full, left.y + FONT_VALUE * 0.5), 
			typed, FONT_VALUE, Color(Dossier.INK, a))


	var done: = float(value.length()) * TYPE_STEP
	var la: = clampf((t - done) / LABEL_FADE, 0.0, 1.0) * a
	if la <= 0.003:
		return
	_haloed(Dossier.caps_font, Vector2(left.x + vw + GAP, 
		left.y + FONT_LABEL * 0.5 + 2.0), label, FONT_LABEL, 
		Color(col.lerp(Dossier.DIM, 0.6), 0.9 * la))



func _haloed(font: Font, at: Vector2, s: String, size: int, col: Color) -> void :
	var shade: = Color(COL_SHADE, COL_SHADE.a * col.a)
	for d: Vector2 in HALO_DIRS:
		_surface.draw_string(font, at + d * HALO, s, HORIZONTAL_ALIGNMENT_LEFT, 
			-1.0, size, shade)
	_surface.draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, col)


func _alpha(t: float) -> float:
	if t <= 0.0:
		return 0.0
	if t < FADE_IN:
		return t / FADE_IN
	var left: = LIFE - t
	if left < FADE_OUT:
		return clampf(left / FADE_OUT, 0.0, 1.0)
	return 1.0




static func _ease(u: float) -> float:
	var v: = 1.0 - u
	return 1.0 - v * v * v










const SIZES: = [17, 21, 26]



func _base_at(at: Vector3) -> Fob:
	var net = game.get("supply") if game != null else null
	if net == null:
		return null
	for o in net.fobs:
		if is_instance_valid(o) and (o as Fob).global_position.distance_to(at) < 2.0:
			return o as Fob
	return null


func _draw_pane(origin: Vector2, e: Dictionary) -> void :
	var rows: Array = e.rows
	var k: float = float(e.get("k", 1.0))
	var big: int = SIZES[2] if k >= 2.95 else (SIZES[1] if k >= 1.95 else SIZES[0])
	var font: Font = Dossier.num_font
	var mult: = BaseWorth.mult_words(k) if k > 1.04 else ""
	var mpx: = 10
	var mw: = Dossier.width(font, mult, mpx) + 6.0 if mult != "" else 0.0
	var vw: = 0.0
	var lw: = 0.0
	var heights: Array = []
	for r in rows.size():
		var px: = big if r == 0 else FONT_VALUE
		vw = maxf(vw, font.get_string_size(String(rows[r][0]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x)
		lw = maxf(lw, Dossier.width(Dossier.caps_font, String(rows[r][1]), FONT_LABEL))
		heights.append(float(px) + 6.0)
	var block_h: = 0.0
	for hh in heights:
		block_h += float(hh)
	var total: = vw + GAP + mw + lw
	var pad: = HudLook.PAD + 2.0
	var t0: float = float(e.t)
	var a0: = _alpha(t0)
	if a0 <= 0.003:
		return
	var lift: = RISE * _ease(clampf(t0 / LIFE, 0.0, 1.0))
	var left: = roundf(origin.x - total * 0.5)
	var top: = roundf(origin.y - block_h * 0.5 - lift)

	var b = e.get("base")
	if BaseComing.on and b != null and is_instance_valid(b) and game.supply != null:
		var keep: = BaseComing.dial_top(game.view_camera(), game.supply, b) - 6.0
		var foot: = top + block_h + pad - 1.0
		if foot > keep:
			top -= foot - keep
	HudLook.pane(_surface, Rect2(left - pad, top - pad + 1.0, total + pad * 2.0, block_h + pad * 2.0 - 2.0), a0)
	var y: = top
	for r in rows.size():
		var row: Array = rows[r]
		var px: = big if r == 0 else FONT_VALUE
		var hh: float = heights[r]
		var base: = roundf(y + hh * 0.5 + float(px) * 0.36)
		var t: float = t0 - ROW_STAGGER * float(r)
		y += hh
		if t <= 0.0:
			continue
		var a: = _alpha(t)
		var value: = String(row[0])
		var typed: = value.substr(0, _shown(e, r))
		var full: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px).x
		if typed != "":
			_surface.draw_string(font, Vector2(left + vw - full, base), typed, HORIZONTAL_ALIGNMENT_LEFT, -1.0, px, 
				Color(Dossier.INK, a))
		var done: = float(value.length()) * TYPE_STEP
		var la: = clampf((t - done) / LABEL_FADE, 0.0, 1.0) * a
		if la <= 0.003:
			continue
		var x: = left + vw + GAP
		if r == 0 and mult != "":
			_surface.draw_string(font, Vector2(x, base - float(px) * 0.36 + 3.0), mult, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 
				mpx, Color(Dossier.GOLD_HI, 0.95 * la))
		x += mw
		_surface.draw_string(Dossier.caps_font, Vector2(x, base - 1.0), String(row[1]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 
			FONT_LABEL, Color(_look_ink(row[2]), 0.95 * la))




static func _look_ink(col: Color) -> Color:
	if col.g > 0.8 and col.r < 0.5 and col.b < 0.6:
		return Dossier.GOLD
	if col.r > 0.9 and col.g < 0.5:
		return Dossier.BAD
	return col.lerp(Dossier.DIM, 0.55)
