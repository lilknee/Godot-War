class_name SquadPips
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

signal given(id: int, right: bool)

signal play(id: int)
const ASSAULT_ROW: = preload("res://scripts/ui/assault_row.gd")

const W: = 300.0
const X: = 15.0
const TOP: = 31.0
const LINE_H: = 24.0
const TEAM_W: = 60.0
const PER_ROW: = 4
const PIP_H: = 25.0
const PIP_GAP: = 7.0
const SHAPES_H: = 28.0
const ICON_W: = 34.0
const HULL_H: = 22.0
const FOOT: = 36.0
const RIDE_H: = 26.0
const DISBAND_W: = 88.0
const DISBAND_H: = 22.0







static var old_pip_words: bool = UserArgs.args.has("--oldpipwords")
const RANK_CUT: = {"RECRUIT": "RCT", "FIGHTER": "FTR", "HARDENED": "HRD", "VETERAN": "VET", "CHIEF": "CHF", 
	"JR SGT": "JSGT", "SR SGT": "SSGT"}



static func fit_rank(rank: String, tag: String, w: float) -> Array:
	if old_pip_words or rank == "":
		return [rank, 8, true]
	var room: = w - (Dossier.width(Dossier.caps_font, tag, 8) + 3.0 if tag != "" else 0.0)
	if Dossier.width(Dossier.caps_font, rank, 8) <= room:
		return [rank, 8, true]
	var cut: = String(RANK_CUT.get(rank, ""))
	if cut != "" and Dossier.width(Dossier.caps_font, cut, 8) <= room:
		return [cut, 8, true]
	if Dossier.width(Dossier.caps_font, rank, 7) <= room:
		return [rank, 7, true]
	return [cut if cut != "" else rank, 8, false]



static func fit_team(word: String, w: float) -> String:
	if old_pip_words or Dossier.width(Dossier.caps_font, word, 9) <= w or not word.contains(" "):
		return word
	return word.substr(0, word.rfind(" "))



const WEAPON: = {SoldierClass.Kind.RIFLEMAN: "AR", SoldierClass.Kind.LMG: "LMG", SoldierClass.Kind.ROCKET: "RPG"}

var vm: = {}

var rows_st: = {}
var _rparts: Array = []
var hover: = -1

var age: = 99.0

var _pips: Array[Rect2] = []
var _teams: Array = []
var _ctl_y: = 0.0


var _ride_y: = -1.0

var _play_y: = -1.0
var _hulls_y: = 0.0
var _foot_y: = 0.0

var _flash: = 0.0

var _glow: = 0.0
var _auto_shown: = -1
const FLASH_S: = 1.1


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	visible = false


func arrive() -> void :
	if not visible:
		visible = true
		age = 0.0
		modulate.a = 0.0


func step(delta: float) -> void :
	if not visible:
		return
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		queue_redraw()

	if _glow > 0.0:
		_glow = maxf(_glow - delta, 0.0)
		queue_redraw()
	if age >= Dossier.ARRIVE:
		return
	age += delta
	modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	queue_redraw()



func flash() -> void :
	_flash = FLASH_S
	queue_redraw()


func show_squad(v: Dictionary) -> void :
	if v == vm:
		return

	var pl: Dictionary = v.get("play", {})
	var chose: = int(pl.get("shown", -1)) if int(pl.get("pick", 0)) == ASSAULT_ROW.PLAY.Play.AUTO else -1
	if chose != _auto_shown:
		_auto_shown = chose
		_glow = ASSAULT_ROW.GLOW_S if chose >= 0 else 0.0
	vm = v
	_lay_out()
	queue_redraw()


func show_rows(s: Dictionary) -> void :
	if s == rows_st:
		return
	var was: = CommandRows.height(rows_st) if _has_rows() else -1.0
	rows_st = s

	if was != (CommandRows.height(rows_st) if _has_rows() else -1.0):
		_lay_out()
	else:
		_rparts = CommandRows.parts(_ctl_y, W, rows_st) if _has_rows() else []
	queue_redraw()


func _has_rows() -> bool:
	return not rows_st.is_empty()



func _lay_out() -> void :
	_pips.clear()
	_teams.clear()
	var pips: Array = vm.get("pips", [])
	var y: = TOP + LINE_H + 4.0
	var pw: = (W - X * 2.0 - TEAM_W - PIP_GAP * float(PER_ROW - 1)) / float(PER_ROW)
	var i: = 0
	while i < pips.size():
		var t: = int((pips[i] as Dictionary).get("team", 0))
		var first: = i
		var col: = 0
		while i < pips.size() and int((pips[i] as Dictionary).get("team", 0)) == t:
			if col == PER_ROW:
				col = 0
				y += PIP_H
			_pips.append(Rect2(X + TEAM_W + float(col) * (pw + PIP_GAP), y, pw, PIP_H - 3.0))
			col += 1
			i += 1
		_teams.append([t, Rect2(X - 4.0, _pips[first].position.y, TEAM_W - 4.0, PIP_H - 3.0), first, i - first])
		y += PIP_H
	_ride_y = -1.0
	if String(vm.get("ride", "")) != "":
		_ride_y = y + 3.0
		y = _ride_y + RIDE_H + 1.0
	_ctl_y = y + 5.0
	if _has_rows():
		y = _ctl_y + CommandRows.height(rows_st) + 5.0
	else:
		y += 2.0
	_rparts = CommandRows.parts(_ctl_y, W, rows_st) if _has_rows() else []

	_play_y = -1.0
	if not (vm.get("play", {}) as Dictionary).is_empty():
		_play_y = y + 1.0
		y = _play_y + ASSAULT_ROW.H
	var hulls: Array = vm.get("hulls", [])
	_hulls_y = y + (6.0 if not hulls.is_empty() else 0.0)
	_foot_y = _hulls_y + HULL_H * float(hulls.size())
	var h: = _foot_y + FOOT
	if not (vm.get("orders", {}) as Dictionary).is_empty():
		h += CHIPS.ROW
	custom_minimum_size = Vector2(W, h)
	update_minimum_size()


func disband_rect() -> Rect2:
	return Rect2(W - X - DISBAND_W, _foot_y + 7.0, DISBAND_W, DISBAND_H)


func standing_rect() -> Rect2:
	if int(vm.get("standing", -1)) < 0:
		return Rect2()
	return Rect2(X, _foot_y + 7.0, SquadCard._standing_w(), DISBAND_H)


func orders_rects() -> Array:
	if (vm.get("orders", {}) as Dictionary).is_empty():
		return []
	return CHIPS.rects(X, W - X, _foot_y + FOOT - 1.0)


func ride_rect() -> Rect2:
	if _ride_y < 0.0:
		return Rect2()
	return Rect2(10.0, _ride_y, W - 20.0, RIDE_H)


func _part_at(p: Vector2) -> int:
	for i in _pips.size():
		if _pips[i].grow(2.0).has_point(p):
			return i
	for k in _teams.size():
		if (_teams[k][1] as Rect2).has_point(p) and _teams.size() > 1:
			return 400 + k
	if _play_y >= 0.0:
		var pi: int = ASSAULT_ROW.at(ASSAULT_ROW.rects(_play_y, W), p)
		if pi >= 0:
			return 2000 + pi
	var rid: = CommandRows.at(_rparts, p)
	if rid >= 0:
		return 800 + rid
	var hulls: Array = vm.get("hulls", [])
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
	if disband_rect().grow(3.0).has_point(p):
		return 300
	return -1


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var i: = _part_at((e as InputEventMouseMotion).position)
		var det: = _detach_at(i, (e as InputEventMouseMotion).position)
		if i != hover or det != _det_hot:
			hover = i
			_det_hot = det
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i >= 0 else Control.CURSOR_ARROW
			queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var b: = e as InputEventMouseButton
		var i: = _part_at(b.position)
		var pips: Array = vm.get("pips", [])
		if b.button_index == MOUSE_BUTTON_RIGHT:

			if i >= 0 and i < pips.size() and not bool((pips[i] as Dictionary).get("leads", false)):
				lead.emit((pips[i] as Dictionary).get("brain"))
			elif i >= 800 and i < 2000 and CommandRows.can(i - 800, rows_st):
				given.emit(i - 800, true)
			accept_event()
			return
		if b.button_index != MOUSE_BUTTON_LEFT:
			return
		if i >= 2000:
			play.emit(i - 2000)
		elif i >= 800:
			if CommandRows.can(i - 800, rows_st):
				given.emit(i - 800, false)
		elif i >= 700:
			ride.emit()
		elif i >= 600:
			orders.emit(i - 600)
		elif i >= 500:
			standing.emit()
		elif i >= 400:
			team_picked.emit(_team_brains(i - 400))
		elif i >= 300:
			disband.emit()
		elif i >= 100:

			if _detach_at(i, b.position):
				detach.emit((vm.get("hulls", [])[i - 100] as Dictionary).get("body"))
			else:
				picked.emit((vm.get("hulls", [])[i - 100] as Dictionary).get("body"))
		elif i >= 0 and i < pips.size():
			picked.emit((pips[i] as Dictionary).get("body"))
		accept_event()




func _detach_at(i: int, p: Vector2) -> bool:
	return i >= 100 and i < 200 and bool(vm.get("detach", false)) and p.x > size.x - DETACH_W


func _team_brains(k: int) -> Array:
	var t: = int(_teams[k][0])
	for tv in vm.get("pip_teams", []):
		if int((tv as Dictionary).get("t", -1)) == t:
			return (tv as Dictionary).get("brains", [])
	return []


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
		hover = -1
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()


func _draw() -> void :
	if vm.is_empty():
		return
	Dossier.type()
	var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	draw_set_transform(Vector2(0.0, roundf((1.0 - e) * Dossier.RISE)))
	var w: = size.x
	Dossier.glass(self, Rect2(Vector2.ZERO, size))
	var pips: Array = vm.get("pips", [])
	_draw_head(w, pips)
	_draw_line(w)
	_draw_pips(pips)
	_draw_ride()
	_draw_rows()
	if _play_y >= 0.0:
		ASSAULT_ROW.draw(self, _play_y, w, vm.get("play", {}), hover - 2000 if hover >= 2000 else -1, 
			_glow / ASSAULT_ROW.GLOW_S)
	_draw_hulls(w)
	_draw_foot()


func _draw_head(w: float, pips: Array) -> void :
	var base: = 20.0
	var x: = X
	var one: Dictionary = pips[hover] if hover >= 0 and hover < pips.size() else {}
	if not one.is_empty():

		x += Dossier.words(self, Dossier.caps_font, Vector2(x, base), String(one.get("rank", "")), 10, Dossier.MUTE)
		x += 6.0
		Dossier.words(self, Dossier.caps_font, Vector2(x, base), String(one.get("name", "")).to_upper(), 11, Dossier.INK)
		var said: = String(one.get("cls", ""))
		var doing: = String(one.get("word", ""))
		if doing != "":
			said = doing
		Dossier.words(self, Dossier.caps_font, Vector2(w - X, base), said, 9, 
			Dossier.tone_ink(int(one.get("tone", Dossier.Tone.QUIET))) if doing != "" else Dossier.MUTE, true)
	else:
		var title: = "SQUAD %d" % int(vm.get("num", 0)) if int(vm.get("num", 0)) > 0 else "SQUAD"
		x += Dossier.words(self, Dossier.caps_font, Vector2(x, base), title, 11, Dossier.INK)
		var word: = String(vm.get("word", ""))


		var holding: = int(rows_st.get("rule", 0)) == 2
		if holding:
			word = "HOLD FIRE"
		if word != "":
			x += 8.0
			draw_line(Vector2(x + 0.5, base - 8.0), Vector2(x + 0.5, base + 1.0), Color(1.0, 1.0, 1.0, 0.18), 1.0)
			x += 8.0
			Dossier.words(self, Dossier.caps_font, Vector2(x, base), word, 9, Dossier.WARN if holding else Dossier.MUTE)
		var men: = int(vm.get("men", 0))
		var cap: = int(vm.get("cap", 0))
		var count: = "%d MEN" % men if men != 1 else "1 MAN"
		if cap > 0 and men >= cap:
			count = "FULL  ·  " + count
		var mw: = Dossier.words(self, Dossier.caps_font, Vector2(w - X, base), count, 9, Dossier.MUTE, true)
		var tone: = int(vm.get("tone", Dossier.Tone.CALM))
		if tone >= Dossier.Tone.WARN:
			Dossier.dot(self, Vector2(w - X - mw - 8.0, base - 3.5), tone)
	draw_line(Vector2(X, TOP - 4.5), Vector2(w - X, TOP - 4.5), Dossier.HAIR, 1.0)



func _draw_line(w: float) -> void :
	var cy: = TOP + 10.0
	var lvl: = int(vm.get("cohesion", 0))
	var name_w: = Dossier.words(self, Dossier.caps_font, Vector2(X, cy + 3.5), String(vm.get("coh_name", "")), 9, 
		Dossier.GOLD if lvl > 0 else Dossier.MUTE)
	var sx: = X + maxf(name_w, 40.0) + 8.0
	var seg: = 13.0
	var frac: = float(vm.get("coh_frac", 0.0))
	for i in Squad.COHESION_NAME.size():
		var r: = Rect2(sx + float(i) * (seg + 3.0), cy, seg, 2.0)
		draw_rect(r, Color(1.0, 1.0, 1.0, 0.1))
		var fill: = 1.0 if i <= lvl else (frac if i == lvl + 1 else 0.0)
		if i == 0:
			fill = 1.0
		if fill > 0.0:
			draw_rect(Rect2(r.position, Vector2(r.size.x * fill, r.size.y)), Color(Dossier.GOLD, 0.85 if i <= lvl else 0.45))
	var am: Dictionary = vm.get("ammo", {})
	if am.is_empty():
		return
	var band: = int(am.get("band", 0))

	var word: = "" if int(rows_st.get("rule", 0)) == 2 else String(am.get("word", ""))
	var ww: = Dossier.width(Dossier.caps_font, word, 9)
	Dossier.words(self, Dossier.caps_font, Vector2(w - X - ww, cy + 4.0), word, 9, AMMO.near_ink(am, AMMO.word_ink(band)))

	var n: = mini(int(am.get("n", 5)), AMMO.CELLS_FIT)
	var cw: = float(n) * 6.0 + float(maxi(n - 1, 0)) * 2.5
	AMMO.draw_near(self, am, Vector2(w - X - ww - 8.0 - cw, cy - 3.5), cw, 9.0)
	AMMO.draw_cells(self, Vector2(w - X - ww - 8.0 - cw, cy - 3.5), n, int(am.get("full", 0)), 
		float(am.get("frac", 0.0)), band, 1.0, 6.0, 9.0, 2.5)
	draw_line(Vector2(X, TOP + LINE_H - 0.5), Vector2(w - X, TOP + LINE_H - 0.5), Dossier.HAIR, 1.0)


func _draw_pips(pips: Array) -> void :
	var words: Array = vm.get("pip_teams", [])
	for k in _teams.size():
		var tr: Rect2 = _teams[k][1]
		var t: = int(_teams[k][0])
		var word: = ""
		for tv in words:
			if int((tv as Dictionary).get("t", -1)) == t:
				word = String((tv as Dictionary).get("word", ""))
		var hot: = hover == 400 + k
		if hot:
			draw_rect(tr.grow_individual(0.0, -1.0, 0.0, -1.0), Color(1.0, 1.0, 1.0, 0.06))
		if word != "":
			Dossier.words(self, Dossier.caps_font, Vector2(tr.position.x + 4.0, tr.position.y + 15.0), 
				fit_team(word, tr.size.x - 8.0), 9, Color.WHITE if hot else Dossier.GOLD)
	for i in mini(pips.size(), _pips.size()):
		_draw_pip(_pips[i], pips[i], hover == i)
		if _flash > 0.0:
			var fa: = _flash / FLASH_S
			draw_rect(Rect2(_pips[i].position.x, _pips[i].position.y + 15.0, _pips[i].size.x, 2.0), 
				Color(Dossier.WARN, fa * fa))


func _draw_pip(r: Rect2, p: Dictionary, hot: bool) -> void :
	if hot:
		draw_rect(r.grow(2.0), Color(1.0, 1.0, 1.0, 0.06))
	var down: = bool(p.get("down", false))
	var base: = r.position.y + 10.0
	var x: = r.position.x
	if bool(p.get("leads", false)):

		var lx: = r.position.x - 4.5
		var my: = base - 3.5
		draw_colored_polygon(PackedVector2Array([Vector2(lx - 2.5, my), Vector2(lx, my - 2.5), Vector2(lx + 2.5, my), 
			Vector2(lx, my + 2.5)]), Dossier.GOLD)
	var rank_ink: Color = Dossier.BAD if down else (Dossier.INK if hot else Dossier.DIM)
	var tag: = String(p.get("tag", ""))
	var fit: = fit_rank(String(p.get("rank", "")), tag, r.size.x)
	Dossier.words(self, Dossier.caps_font, Vector2(x, base), String(fit[0]), int(fit[1]), rank_ink)
	if bool(fit[2]):
		Dossier.words(self, Dossier.caps_font, Vector2(r.end.x, base), tag, 8, Dossier.INK if hot else Dossier.MUTE, true)

	var hy: = r.position.y + 15.0
	var f: = clampf(float(p.get("hp", 1.0)), 0.0, 1.0)
	draw_rect(Rect2(r.position.x, hy, r.size.x, 2.0), Color(1.0, 1.0, 1.0, 0.12))
	var hc: Color = Dossier.BAD if down or f <= 0.3 else (Dossier.WARN if f <= 0.6 else Color(Dossier.INK, 0.82))
	if not down:
		draw_rect(Rect2(r.position.x, hy, r.size.x * f, 2.0), hc)
	else:
		draw_rect(Rect2(r.position.x, hy, maxf(r.size.x * f, 2.0), 2.0), hc)
	if p.has("load"):
		var lf: = clampf(float(p.get("load", 1.0)), 0.0, 1.0)
		var band: = int(p.get("band", 0))
		draw_rect(Rect2(r.position.x, hy + 4.0, r.size.x, 1.0), Color(1.0, 1.0, 1.0, 0.07))
		draw_rect(Rect2(r.position.x, hy + 4.0, r.size.x * lf, 1.0), Color(AMMO.word_ink(band), 0.55 if band == 0 else 0.9))


func _draw_rows() -> void :
	if not _has_rows():
		return
	draw_line(Vector2(X, _ctl_y - 4.0), Vector2(size.x - X, _ctl_y - 4.0), Dossier.HAIR, 1.0)
	CommandRows.draw(self, _rparts, rows_st, hover - 800 if hover >= 800 and hover < 2000 else -1)



func _draw_ride() -> void :
	var rr: = ride_rect()
	if rr.size.x <= 0.0:
		return
	var hot: = hover == 700
	Dossier.tab_glass(self, rr, true)
	var txt: = String(vm.get("ride", ""))
	var k: Color = Dossier.GOLD_HI if hot else Dossier.GOLD
	var tw: = Dossier.width(Dossier.caps_font, txt, 10)
	var x0: = rr.get_center().x - (tw + 16.0) * 0.5
	var my: = rr.position.y + rr.size.y * 0.5

	var up: = txt != "DISMOUNT"
	var gm: = Vector2(x0 + 5.0, my)
	draw_line(gm + Vector2(0.0, -4.5), gm + Vector2(0.0, 4.5), k, 1.3, true)
	var tip: = gm + Vector2(0.0, -4.5 if up else 4.5)
	var back: = 3.2 if up else -3.2
	draw_line(tip, tip + Vector2(-3.2, back), k, 1.3, true)
	draw_line(tip, tip + Vector2(3.2, back), k, 1.3, true)
	Dossier.words(self, Dossier.caps_font, Vector2(x0 + 16.0, my + 3.5), txt, 10, k)
	draw_line(Vector2(rr.position.x + 4.0, rr.end.y - 0.5), Vector2(rr.end.x - 4.0, rr.end.y - 0.5), 
		Color(Dossier.GOLD, 0.9 if hot else 0.55), 1.0)


func _draw_hulls(w: float) -> void :
	var hulls: Array = vm.get("hulls", [])
	if hulls.is_empty():
		return
	draw_line(Vector2(X, _hulls_y - 4.5), Vector2(w - X, _hulls_y - 4.5), Dossier.HAIR, 1.0)
	for i in hulls.size():
		var hv: Dictionary = hulls[i]
		var hy: = _hulls_y + HULL_H * i
		var hot: = hover == 100 + i
		if hot:
			draw_rect(Rect2(5.0, hy + 1.0, w - 10.0, HULL_H - 2.0), Color(1.0, 1.0, 1.0, 0.06))
		var mid: = hy + HULL_H * 0.5
		UnitBadge._glyph(self, Vector2(26.0, mid), 5.0, int(hv.get("kind", 0)), true, 
			Color(Dossier.INK if hot else Dossier.DIM, 0.85))
		Dossier.words(self, Dossier.caps_font, Vector2(48.0, mid + 4.5), String(hv.get("name", "")), 12, 
			Color.WHITE if hot else Dossier.INK)
		var said: = String(hv.get("word", ""))
		var bar_x: = w - X - 54.0


		if hot and bool(vm.get("detach", false)):
			Dossier.words(self, Dossier.caps_font, Vector2(bar_x - 10.0, mid + 4.0), "DETACH", 9, 
				Dossier.GOLD_HI if _det_hot else Color(Dossier.GOLD, 0.75), true)
		elif said != "":
			Dossier.words(self, Dossier.caps_font, Vector2(bar_x - 10.0, mid + 4.0), said, 9, Dossier.MUTE, true)
		var f: = clampf(float(hv.get("hp", 1.0)), 0.0, 1.0)
		var br: = Rect2(bar_x, mid - 1.0, 54.0, 2.0)
		draw_rect(br, Color(1.0, 1.0, 1.0, 0.12))
		var hc: Color = Dossier.DIM if f > 0.6 else (Dossier.WARN if f > 0.3 else Dossier.BAD)
		draw_rect(Rect2(br.position, Vector2(br.size.x * f, br.size.y)), hc)


func _draw_foot() -> void :
	var hot_d: = hover == 300
	var dr: = disband_rect()
	Dossier.tab_glass(self, dr, hot_d)
	var dw: = Dossier.width(Dossier.caps_font, "DISBAND", 9)
	Dossier.words(self, Dossier.caps_font, Vector2(dr.position.x + (dr.size.x - dw) * 0.5, dr.position.y + dr.size.y * 0.5 + 3.5), 
		"DISBAND", 9, Dossier.WARN if hot_d else Dossier.DIM)
	var k: = int(vm.get("standing", -1))


	if k == STANDING.Kind.DIRECT:
		k = STANDING.Kind.MOVE
	if k >= 0:
		var hot_s: = hover == 500
		var sr: = standing_rect()
		Dossier.tab_glass(self, sr, hot_s)
		var gm: = Vector2(sr.position.x + 15.0, sr.position.y + sr.size.y * 0.5)
		var ink_s: Color = Dossier.INK if hot_s else (Dossier.MUTE if k == STANDING.Kind.MOVE else Dossier.DIM)
		var st: = STANDING.stance(k)
		if st < 0:
			draw_line(gm + Vector2(-6.5, 0.0), gm + Vector2(1.5, 0.0), Color(ink_s, 0.8), 1.3, true)
			draw_arc(gm + Vector2(4.5, 0.0), 2.7, 0.0, TAU, 20, Color(ink_s, 0.9), 1.2, true)
		else:
			var gcol: = Color(ink_s, 0.9)
			if k == STANDING.Kind.ATTACK:
				gcol = StanceMenu.ATTACK_INK if hot_s else Color(StanceMenu.ATTACK_INK, 0.78)
			StanceMenu.glyph(self, st, gm, 5.5, gcol, 1.4)
		Dossier.words(self, Dossier.caps_font, Vector2(sr.position.x + 29.0, sr.position.y + sr.size.y * 0.5 + 3.5), 
			String(STANDING.WORD[k]), 9, ink_s)
	var orr: = orders_rects()
	if not orr.is_empty():
		CHIPS.draw(self, orr, vm.get("orders", {}), hover - 600 if hover >= 600 and hover < 700 else -1)
