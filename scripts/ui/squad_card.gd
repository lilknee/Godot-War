class_name SquadCard
extends Control









































const SQUAD_FORMATION: = preload("res://scripts/ai/squad_formation.gd")
const STANDING: = preload("res://scripts/ai/standing_order.gd")

const CHIPS: = preload("res://scripts/ui/ammo_chips.gd")
const AMMO: = preload("res://scripts/ui/ammo_readout.gd")

signal picked(body)
signal lead(brain)
signal shape(id)
signal disband
signal team_picked(brains)
signal standing
signal orders(which: int)
signal ride


signal detach(body)
var _det_hot: = false
const DETACH_W: = 124.0

const W: = 300.0
const TOP: = 31.0
const COH_H: = 22.0
const AMMO_H: = 22.0
const SHAPES_H: = 30.0
const ROW_H: = 20.0
const HULL_H: = 22.0
const FOOT: = 36.0
const PAPER_FOOT: = 10.0
const DISBAND_W: = 88.0
const DISBAND_H: = 22.0

const RIDE_ROW: = 30.0
const ICON_W: = 34.0



const HEAD_H: = 17.0

var vm: = {}
var hover: = -1
var age: = 99.0
var _lead_hot: = false
var _rows_y: = 0.0
var _hulls_y: = 0.0
var _foot_y: = 0.0

var _heads: Array[int] = []


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


func arrive() -> void :
	if not visible:
		visible = true
		age = 0.0
		modulate.a = 0.0


func step(delta: float) -> void :
	if age >= Dossier.ARRIVE or not visible:
		return
	age += delta
	modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	queue_redraw()


func _lift() -> float:
	var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	return roundf((1.0 - e) * Dossier.RISE)




func show_squad(d: Dictionary) -> void :
	if d == vm:
		return
	vm = d
	var rows: Array = vm.get("rows", [])
	var hulls: Array = vm.get("hulls", [])
	_heads.clear()
	for tv in vm.get("teams", []):
		_heads.append(int((tv as Dictionary).get("first", 0)))
	_rows_y = TOP + _coh_h() + _ammo_h() + _shapes_h() + 6.0
	_hulls_y = _row_y(rows.size()) + (8.0 if not hulls.is_empty() else 0.0)
	_foot_y = _hulls_y + HULL_H * hulls.size()
	custom_minimum_size = Vector2(W, _foot_y + (PAPER_FOOT if _paper() else FOOT)
		+ (CHIPS.ROW if not (vm.get("orders", {}) as Dictionary).is_empty() else 0.0)
		+ (RIDE_ROW if String(vm.get("ride", "")) != "" else 0.0))
	queue_redraw()



func _ammo_h() -> float:
	return AMMO_H if not (vm.get("ammo", {}) as Dictionary).is_empty() else 0.0






func _paper() -> bool:
	return bool(vm.get("paper", false))


func _coh_h() -> float:
	return 0.0 if _paper() else COH_H


func _shapes_h() -> float:
	return 0.0 if _paper() else SHAPES_H


func _part_at(p: Vector2) -> int:
	var rows: Array = vm.get("rows", [])
	var hulls: Array = vm.get("hulls", [])
	var sy: = TOP + _coh_h() + _ammo_h()
	if not _paper() and p.y >= sy and p.y < sy + SHAPES_H:
		var i: = int(floor((p.x - 15.0) / ICON_W))
		if i >= 0 and i < SQUAD_FORMATION.picks().size():
			return 200 + i
		return -1
	for k in _heads.size():
		var hy: = _row_y(_heads[k]) - HEAD_H
		if p.y >= hy and p.y < hy + HEAD_H:
			return 400 + k
	for i in rows.size():
		var ry: = _row_y(i)
		if p.y >= ry and p.y < ry + ROW_H:
			return i
	if p.y >= _hulls_y and p.y < _hulls_y + HULL_H * hulls.size():
		return 100 + int(floor((p.y - _hulls_y) / HULL_H))
	if ride_rect().size.x > 0.0 and ride_rect().grow(2.0).has_point(p):
		return 700
	var ci: int = CHIPS.at(orders_rects(), p)
	if ci >= 0:
		return 600 + ci
	var sr: = standing_rect()
	if sr.size.x > 0.0 and sr.grow(3.0).has_point(p):
		return 500
	if not _paper() and disband_rect().grow(3.0).has_point(p):
		return 300
	return -1




func _row_y(i: int) -> float:
	var heads: = 0
	for h in _heads:
		if h <= i:
			heads += 1
	return _rows_y + ROW_H * float(i) + HEAD_H * float(heads)



func disband_rect() -> Rect2:
	return Rect2(size.x - 15.0 - DISBAND_W, _foot_y + 7.0, DISBAND_W, DISBAND_H)




func orders_rects() -> Array:
	if (vm.get("orders", {}) as Dictionary).is_empty():
		return []
	return CHIPS.rects(15.0, size.x - 15.0, _foot_y + FOOT - 1.0)




func ride_rect() -> Rect2:
	if String(vm.get("ride", "")) == "":
		return Rect2()
	var y: = _foot_y + (PAPER_FOOT if _paper() else FOOT)\
	+ (CHIPS.ROW if not (vm.get("orders", {}) as Dictionary).is_empty() else 0.0) + 2.0
	return Rect2(15.0, y, size.x - 30.0, DISBAND_H)






func standing_rect() -> Rect2:
	if int(vm.get("standing", -1)) < 0:
		return Rect2()
	return Rect2(15.0, _foot_y + 7.0, _standing_w(), DISBAND_H)


static var _stand_w: = 0.0


static func _standing_w() -> float:
	if _stand_w <= 0.0:
		Dossier.type()
		var w: = 0.0
		for s in STANDING.WORD:
			w = maxf(w, Dossier.width(Dossier.caps_font, String(s), 9))
		_stand_w = ceilf(w) + 42.0
	return _stand_w


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var p: = (e as InputEventMouseMotion).position
		var i: = _part_at(p)
		var hot: = i >= 0 and i < 100 and p.x > size.x - 64.0 and not _paper()\
		and not bool((vm.get("rows", [])[i] as Dictionary).get("leads", false))
		var det: = i >= 100 and i < 200 and bool(vm.get("detach", false)) and p.x > size.x - DETACH_W
		if i != hover or hot != _lead_hot or det != _det_hot:
			hover = i
			_lead_hot = hot
			_det_hot = det
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i >= 0\
			else Control.CURSOR_ARROW
			queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
	and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var p: = (e as InputEventMouseButton).position
		var i: = _part_at(p)
		if i >= 700:
			ride.emit()
		elif i >= 600:
			orders.emit(i - 600)
		elif i >= 500:
			standing.emit()
		elif i >= 400:
			var tv: Dictionary = vm.get("teams", [])[i - 400]
			team_picked.emit(tv.get("brains", []))
		elif i >= 300:
			disband.emit()
		elif i >= 200:
			shape.emit(SQUAD_FORMATION.picks()[i - 200])
		elif i >= 100:
			var hv: Dictionary = vm.get("hulls", [])[i - 100]

			if bool(vm.get("detach", false)) and p.x > size.x - DETACH_W:
				detach.emit(hv.get("body"))
			else:
				picked.emit(hv.get("body"))
		elif i >= 0:
			var row: Dictionary = vm.get("rows", [])[i]
			if p.x > size.x - 64.0 and not _paper() and not bool(row.get("leads", false)):
				lead.emit(row.get("brain"))
			else:
				picked.emit(row.get("body"))
		accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
		hover = -1
		_lead_hot = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()


func _draw() -> void :
	if vm.is_empty():
		return
	Dossier.type()
	draw_set_transform(Vector2(0.0, _lift()))
	var w: = size.x
	Dossier.glass(self, Rect2(Vector2.ZERO, size))

	var base: = 20.0
	var x: = 15.0
	var title: = String(vm.get("title", ""))
	if title == "":
		title = "SQUAD %d" % int(vm.get("num", 0)) if int(vm.get("num", 0)) > 0 else "SQUAD"
	x += Dossier.words(self, Dossier.caps_font, Vector2(x, base), title, 11, Dossier.INK)
	var word: = String(vm.get("word", ""))
	if word != "":
		x += 8.0
		draw_line(Vector2(x + 0.5, base - 8.0), Vector2(x + 0.5, base + 1.0), 
			Color(1.0, 1.0, 1.0, 0.18), 1.0)
		x += 8.0
		Dossier.words(self, Dossier.caps_font, Vector2(x, base), word, 9, Dossier.MUTE)
	var men: = int(vm.get("men", 0))
	var tone: = int(vm.get("tone", Dossier.Tone.CALM))
	var cap: = int(vm.get("cap", 0))
	var count: = "%d MEN" % men if men != 1 else "1 MAN"

	if String(vm.get("count", "")) != "":
		count = String(vm.get("count", ""))
	if cap > 0 and men >= cap:
		count = "FULL  ·  " + count
	var mw: = Dossier.words(self, Dossier.caps_font, Vector2(w - 15.0, base), 
		count, 9, Dossier.MUTE, true)
	if tone >= Dossier.Tone.WARN:
		Dossier.dot(self, Vector2(w - 15.0 - mw - 8.0, base - 3.5), tone)
	draw_line(Vector2(15.0, TOP - 4.5), Vector2(w - 15.0, TOP - 4.5), Dossier.HAIR, 1.0)

	if not _paper():
		var cy: = TOP + 12.0
		var lvl: = int(vm.get("cohesion", 0))
		var name_w: = Dossier.words(self, Dossier.caps_font, Vector2(15.0, cy + 3.5), 
			String(vm.get("coh_name", "")), 10, Dossier.GOLD if lvl > 0 else Dossier.MUTE)
		var sx: = 15.0 + maxf(name_w, 64.0) + 12.0
		var seg: = 22.0
		var frac: = float(vm.get("coh_frac", 0.0))
		for i in Squad.COHESION_NAME.size():
			var r: = Rect2(sx + float(i) * (seg + 4.0), cy, seg, 2.0)
			draw_rect(r, Color(1.0, 1.0, 1.0, 0.1))
			var fill: = 1.0 if i <= lvl else (frac if i == lvl + 1 else 0.0)
			if i == 0:
				fill = 1.0
			if fill > 0.0:
				draw_rect(Rect2(r.position, Vector2(r.size.x * fill, r.size.y)), 
					Color(Dossier.GOLD, 0.85 if i <= lvl else 0.45))


	var am: Dictionary = vm.get("ammo", {})
	if not am.is_empty():
		var ay: = TOP + _coh_h()
		var aband: = int(am.get("band", 0))
		AMMO.draw_near(self, am, Vector2(15.0, ay + 4.0), AMMO.cells_w(int(am.get("n", 5))))
		var acw: = AMMO.draw_cells(self, Vector2(15.0, ay + 4.0), int(am.get("n", 5)), 
			int(am.get("full", 0)), float(am.get("frac", 0.0)), aband)
		Dossier.words(self, Dossier.caps_font, Vector2(15.0 + acw + 10.0, ay + 14.5), 
			String(am.get("word", "")), 10, AMMO.near_ink(am, AMMO.word_ink(aband)))
		var alow: = int(am.get("low", 0))
		if alow > 0:
			Dossier.words(self, Dossier.caps_font, Vector2(w - 15.0, ay + 14.5), 
				("%d MEN LOW" % alow) if alow != 1 else "1 MAN LOW", 9, Dossier.WARN, true)

	var shy: = TOP + COH_H + _ammo_h()
	var picked_shape: = int(vm.get("shape", 0))
	var auto_now: = int(vm.get("auto_now", -1))
	var picks: Array = SQUAD_FORMATION.picks()
	for i in (0 if _paper() else picks.size()):
		var id: int = picks[i]
		var r: = Rect2(15.0 + float(i) * ICON_W, shy + 2.0, ICON_W - 4.0, SHAPES_H - 6.0)
		var on: = id == picked_shape
		var hot: = hover == 200 + i
		if on:
			draw_rect(r, Color(1.0, 1.0, 1.0, 0.07))
			draw_line(Vector2(r.position.x + 3.0, r.end.y - 0.5), 
				Vector2(r.end.x - 3.0, r.end.y - 0.5), Color(Dossier.GOLD, 0.9), 1.0)
		elif hot:
			draw_rect(r, Color(1.0, 1.0, 1.0, 0.045))
		var ink: = Dossier.INK if on or hot else Dossier.MUTE
		if id == SQUAD_FORMATION.Shape.AUTO:
			Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + r.size.x * 0.5
				- Dossier.width(Dossier.caps_font, "AUTO", 8) * 0.5, r.position.y + 15.0), 
				"AUTO", 8, ink)
		else:
			var faint: = picked_shape == SQUAD_FORMATION.Shape.AUTO and id == auto_now
			_shape_icon(r, id, Color(Dossier.GOLD, 0.8) if faint and not hot else ink)

	var rows: Array = vm.get("rows", [])
	var rank_w: = float(vm.get("rank_w", 0.0))

	var bare: = _paper() and rows.is_empty()
	if not bare:
		draw_line(Vector2(15.0, _rows_y - 3.5), Vector2(w - 15.0, _rows_y - 3.5), Dossier.HAIR, 1.0)
	for i in rows.size():
		var row: Dictionary = rows[i]
		var rr: = Rect2(0.0, _row_y(i), w, ROW_H)
		var hot: = i == hover


		var k: = _heads.find(i)
		if k >= 0:
			var tv: Dictionary = vm.get("teams", [])[k]
			var hy: = rr.position.y - HEAD_H
			var team_hot: = hover == 400 + k
			if k > 0:
				draw_line(Vector2(15.0, hy + 0.5), Vector2(w - 15.0, hy + 0.5), Dossier.HAIR, 1.0)
			if team_hot:
				draw_rect(Rect2(5.0, hy + 1.0, w - 10.0, HEAD_H - 1.0), Color(1.0, 1.0, 1.0, 0.06))
			var tx: = 15.0
			tx += Dossier.words(self, Dossier.caps_font, Vector2(tx, hy + 12.5), 
				String(tv.get("word", "")), 9, Color.WHITE if team_hot else Dossier.GOLD)
			Dossier.words(self, Dossier.caps_font, Vector2(tx + 6.0, hy + 12.5), 
				"%d" % int(tv.get("n", 0)), 9, Dossier.MUTE)
			if team_hot:
				Dossier.words(self, Dossier.caps_font, Vector2(w - 15.0, hy + 12.5), 
					"HOLD", 9, Dossier.GOLD_HI, true)
		var shown: = row
		if hot and not _paper() and not bool(row.get("leads", false)):

			shown = row.duplicate()
			shown["glyph"] = -1
			shown["word"] = ""
		Dossier.draw_row(self, rr, shown, hot, rank_w)
		if bool(row.get("leads", false)):

			var my: = rr.position.y + rr.size.y * 0.5
			draw_colored_polygon(PackedVector2Array([Vector2(8.0, my), Vector2(10.5, my - 2.5), 
				Vector2(13.0, my), Vector2(10.5, my + 2.5)]), Dossier.GOLD)
		elif hot and not _paper():
			var lead_ink: = Dossier.GOLD_HI if _lead_hot else Color(Dossier.GOLD, 0.75)
			Dossier.words(self, Dossier.caps_font, Vector2(w - 15.0, rr.position.y + 14.0), 
				"LEAD", 9, lead_ink, true)

	var hulls: Array = vm.get("hulls", [])
	if not hulls.is_empty() and not bare:
		draw_line(Vector2(15.0, _hulls_y - 4.5), Vector2(w - 15.0, _hulls_y - 4.5), 
			Dossier.HAIR, 1.0)
	for i in hulls.size():
		var hv: Dictionary = hulls[i]
		var hy: = _hulls_y + HULL_H * i
		var hot: = hover == 100 + i
		if hot:
			draw_rect(Rect2(5.0, hy + 1.0, w - 10.0, HULL_H - 2.0), Color(1.0, 1.0, 1.0, 0.06))
		var mid: = hy + HULL_H * 0.5
		UnitBadge._glyph(self, Vector2(26.0, mid), 5.0, int(hv.get("kind", 0)), true, 
			Color(Dossier.INK if hot else Dossier.DIM, 0.85))
		Dossier.words(self, Dossier.caps_font, Vector2(48.0, mid + 4.5), 
			String(hv.get("name", "")), 12, Color.WHITE if hot else Dossier.INK)
		var said: = String(hv.get("word", ""))
		var bar_x: = w - 15.0 - 54.0

		if hot and bool(vm.get("detach", false)):
			Dossier.words(self, Dossier.caps_font, Vector2(bar_x - 10.0, mid + 4.0), "DETACH", 9, 
				Dossier.GOLD_HI if _det_hot else Color(Dossier.GOLD, 0.75), true)
		elif said != "":
			Dossier.words(self, Dossier.caps_font, Vector2(bar_x - 10.0, mid + 4.0), said, 9, 
				Dossier.MUTE, true)
		var f: = clampf(float(hv.get("hp", 1.0)), 0.0, 1.0)
		var br: = Rect2(bar_x, mid - 1.0, 54.0, 2.0)
		draw_rect(br, Color(1.0, 1.0, 1.0, 0.12))
		var hc: Color = Dossier.DIM if f > 0.6 else (Dossier.WARN if f > 0.3 else Dossier.BAD)
		draw_rect(Rect2(br.position, Vector2(br.size.x * f, br.size.y)), hc)

	if not _paper():
		var hot_d: = hover == 300
		var dr: = disband_rect()
		Dossier.tab_glass(self, dr, hot_d)
		var dw: = Dossier.width(Dossier.caps_font, "DISBAND", 9)
		Dossier.words(self, Dossier.caps_font, Vector2(dr.position.x + (dr.size.x - dw) * 0.5, 
			dr.position.y + dr.size.y * 0.5 + 3.5), "DISBAND", 9, 
			Dossier.WARN if hot_d else Dossier.DIM)




	var k: = int(vm.get("standing", -1))
	if k >= 0:
		var hot_s: = hover == 500
		var sr: = standing_rect()
		Dossier.tab_glass(self, sr, hot_s)
		var gm: = Vector2(sr.position.x + 15.0, sr.position.y + sr.size.y * 0.5)
		var ink_s: Color = Dossier.INK if hot_s else (Dossier.MUTE if k == STANDING.Kind.MOVE
			else Dossier.DIM)
		var st: = STANDING.stance(k)
		if st < 0:
			draw_line(gm + Vector2(-6.5, 0.0), gm + Vector2(1.5, 0.0), Color(ink_s, 0.8), 1.3, 
				true)
			draw_arc(gm + Vector2(4.5, 0.0), 2.7, 0.0, TAU, 20, Color(ink_s, 0.9), 1.2, true)
		else:
			var gcol: = Color(ink_s, 0.9)
			if k == STANDING.Kind.ATTACK:
				gcol = StanceMenu.ATTACK_INK if hot_s else Color(StanceMenu.ATTACK_INK, 0.78)
			StanceMenu.glyph(self, st, gm, 5.5, gcol, 1.4)
		Dossier.words(self, Dossier.caps_font, Vector2(sr.position.x + 29.0, 
			sr.position.y + sr.size.y * 0.5 + 3.5), String(STANDING.WORD[k]), 9, ink_s)

	var orr: = orders_rects()
	if not orr.is_empty():
		CHIPS.draw(self, orr, vm.get("orders", {}), hover - 600 if hover >= 600 and hover < 700 else -1)

	var rr: = ride_rect()
	if rr.size.x > 0.0:
		var hot_r: = hover == 700
		Dossier.tab_glass(self, rr, hot_r)
		var rw_txt: = String(vm.get("ride", ""))
		var rw: = Dossier.width(Dossier.caps_font, rw_txt, 9)
		Dossier.words(self, Dossier.caps_font, Vector2(rr.position.x + (rr.size.x - rw) * 0.5, 
			rr.position.y + rr.size.y * 0.5 + 3.5), rw_txt, 9, Dossier.INK if hot_r else Dossier.DIM)



func _shape_icon(r: Rect2, id: int, ink: Color) -> void :
	var c: = r.position + r.size * Vector2(0.5, 0.3)
	var pts: Array = [Vector2.ZERO]
	for i in range(1, 6):
		pts.append(SQUAD_FORMATION.offset(id, i, 1.0))

	var span: = 0.0
	var depth: = 0.0
	for p: Vector2 in pts:
		span = maxf(span, absf(p.x))
		depth = maxf(depth, - p.y)
	var k: = minf((r.size.x * 0.4) / maxf(span, 0.5), (r.size.y * 0.62) / maxf(depth, 0.5))
	k = minf(k, 6.0)
	for i in pts.size():
		var p: Vector2 = pts[i]
		var at: = c + Vector2(p.x * k, - p.y * k)
		if span < 0.01:
			at.x = c.x
		draw_circle(at, 1.9 if i == 0 else 1.5, Color(ink, 1.0 if i == 0 else 0.8), true, -1.0, true)




class CreateChip:
	extends Control
	signal pressed
	var hot: = false
	const H: = 26.0
	const WORD: = "CREATE SQUAD"

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE
		size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

	func measure() -> void :
		Dossier.type()
		custom_minimum_size = Vector2(Dossier.width(Dossier.caps_font, WORD, 10) + 34.0, H)

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			pressed.emit()
			accept_event()
		elif e is InputEventMouseMotion and not hot:
			hot = true
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			queue_redraw()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hot:
			hot = false
			queue_redraw()

	func _draw() -> void :
		Dossier.type()
		Dossier.tab_glass(self, Rect2(Vector2.ZERO, size), hot)

		var m: = Vector2(14.0, size.y * 0.5)
		var ink: = Dossier.GOLD_HI if hot else Dossier.GOLD
		draw_line(m - Vector2(3.5, 0.0), m + Vector2(3.5, 0.0), ink, 1.3, true)
		draw_line(m - Vector2(0.0, 3.5), m + Vector2(0.0, 3.5), ink, 1.3, true)
		Dossier.words(self, Dossier.caps_font, Vector2(24.0, size.y * 0.5 + 3.5), WORD, 10, 
			Dossier.INK if hot else Dossier.DIM)
