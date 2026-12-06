class_name SquadBar
extends CanvasLayer






























const SQUAD_BOOK: = preload("res://scripts/core/squad_book.gd")
const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")

enum Layout{LEFT, FOOT}
static var layout: int = Layout.FOOT if UserArgs.args.has("--squadbar=foot")\
else Layout.LEFT

const REFRESH: = 0.25
const TILE: = Vector2(142.0, 40.0)
const TILE_FOOT: = Vector2(118.0, 44.0)
const GAP: = 6.0

const LEFT_TOP: = 64.0
const MARGIN: = 16.0
const DOUBLE_MS: = 380

var command: Node = null

var _root: Control
var _tiles: Array = []
var _t: = 0.0

var _more_i: = 0


class _Tile:
	extends Control
	var bar = null
	var sq: Squad = null

	var more: Array = []
	var vm: = {}
	var hot: = false
	var _last_click: = -100000

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE

	func show_vm(d: Dictionary) -> void :
		if d == vm:
			return
		vm = d
		queue_redraw()

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var now: = Time.get_ticks_msec()
			var again: = now - _last_click < DOUBLE_MS
			_last_click = now
			bar.picked(self, (e as InputEventMouseButton).shift_pressed, again)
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
		if vm.is_empty():
			return
		Dossier.type()
		var r: = Rect2(Vector2.ZERO, size)
		var held: = bool(vm.get("held", false))
		if held:
			Dossier.glass(self, r)
		else:
			Dossier.tab_glass(self, r, hot)
		var lit: = held or hot
		var mid: = size.y * 0.5

		if vm.has("more"):
			var mx: = 11.0
			mx += Dossier.words(self, Dossier.num_font, Vector2(mx, mid + 7.0), "+%d" % int(vm.get("more", 0)), 20, 
				Dossier.INK if lit else Dossier.DIM)
			var qx: = maxf(mx + 10.0, 36.0)
			for q in vm.get("marks", []):
				if qx > size.x - 22.0:
					break
				draw_rect(Rect2(qx, mid - 3.0, 5.0, 5.0), Color(Dossier.WARN if int(q) == 1 else Dossier.INK, 
					0.95 if lit else 0.78))
				qx += 8.0
			var mt: = int(vm.get("tone", Dossier.Tone.CALM))
			if mt >= Dossier.Tone.WARN:
				Dossier.dot(self, Vector2(size.x - 9.0, 9.0), mt)
			return

		var num: = str(int(vm.get("num", 0)) % 10) if int(vm.get("num", 0)) > 0 else ""
		var nx: = 11.0
		nx += Dossier.words(self, Dossier.num_font, Vector2(nx, mid + 7.0), num, 20, 
			Dossier.INK if lit else Dossier.DIM)
		var x0: = maxf(nx + 10.0, 36.0)

		var grade: = int(vm.get("grade", 0))


		var men: Array = vm.get("men", [])
		var sx: = x0
		var room: = size.x - 30.0
		for t in men:
			var col: Color = Dossier.INK
			match int(t):
				1:
					col = Dossier.WARN
				2:
					col = Dossier.BAD
			var rr: = Rect2(sx, mid - 9.0, 3.0, 9.0)
			if int(t) == 2:
				draw_rect(rr, Color(col, 0.85), false, 1.0)
			else:
				draw_rect(rr, Color(col, 0.95 if lit else 0.78))
			sx += 6.0
			if sx > room:
				break
		if grade > 0:
			RankInsignia.draw(self, Vector2(sx + 7.0, mid - 4.5), grade, int(vm.get("faction", 0)), 
				7.0, 0.95 if lit else 0.75)

		var lvl: = int(vm.get("cohesion", 0))
		for i in Squad.COHESION_NAME.size():
			var cr: = Rect2(x0 + float(i) * 8.0, mid + 6.0, 6.0, 1.5)
			draw_rect(cr, Color(Dossier.GOLD, 0.9) if i <= lvl and lvl > 0\
			else Color(1.0, 1.0, 1.0, 0.13))

		var hk: = int(vm.get("hull", -1))
		if hk >= 0:
			UnitBadge._glyph(self, Vector2(size.x - 18.0, mid + 1.0), 4.4, hk, true, 
				Color(Dossier.DIM if lit else Dossier.MUTE, 0.9))

		var tone: = int(vm.get("tone", Dossier.Tone.CALM))
		if tone >= Dossier.Tone.WARN:
			Dossier.dot(self, Vector2(size.x - 9.0, 9.0), tone)


func _ready() -> void :
	layer = 10
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)


func _process(delta: float) -> void :
	_t -= delta
	if _t > 0.0:
		return
	_t = REFRESH
	if not _allowed():
		_root.visible = false
		return
	_root.visible = true
	_rebuild()



func used_rect() -> Rect2:
	var r: = Rect2()
	if _root == null or not _root.visible:
		return r
	for t in _tiles:
		var k: = t as Control
		if k == null or not is_instance_valid(k) or not k.visible:
			continue
		var tr: = Rect2(k.position, k.size)
		r = r.merge(tr) if r.has_area() else tr
	return r


func _allowed() -> bool:
	if not CommandLayer.squads_on or command == null or not is_instance_valid(command):
		return false
	var g = command.game
	if g == null or g.hud == null or not g.hud.ui_on or command.spectating:
		return false
	if bool(g.get("match_over")) or SpeechBubbles.menu_up(g):
		return false
	return true


func _rebuild() -> void :
	var g = command.game

	var all: Array = SQUAD_NUMBERS.squads_of(g, command.team, 
		SQUAD_NUMBERS.list_force(command.team, int(command.force))) if SQUAD_NUMBERS.on\
		else SQUAD_BOOK.squads_of(g, command.team)
	var squads: Array = []
	var more: Array = []
	for sq in all:
		if SQUAD_NUMBERS.on and (sq.callsign <= 0 or squads.size() >= SQUAD_BOOK.NUMBERS):
			more.append(sq)
		else:
			squads.append(sq)
	var n: = squads.size() + (0 if more.is_empty() else 1)
	while _tiles.size() < n:
		var t: = _Tile.new()
		t.bar = self
		_root.add_child(t)
		_tiles.append(t)
	while _tiles.size() > n:
		(_tiles.pop_back() as Control).queue_free()
	var held: Array = command.held_squads()
	var screen: Vector2 = _root.get_viewport_rect().size
	var size: = TILE if layout == Layout.LEFT else TILE_FOOT
	var room: float = screen.x - float(command.console_width()) - MARGIN * 2.0
	var row_w: = float(n) * size.x + float(maxi(n - 1, 0)) * GAP
	for i in n:
		var t: _Tile = _tiles[i]
		t.size = size
		if layout == Layout.LEFT:
			t.position = Vector2(MARGIN, LEFT_TOP + float(i) * (size.y + GAP))
		else:
			var x0: = MARGIN + maxf((room - row_w) * 0.5, 0.0)
			t.position = Vector2(x0 + float(i) * (size.x + GAP), screen.y - MARGIN - size.y)
		if i < squads.size():
			var sq: Squad = squads[i]
			t.sq = sq
			t.more = []
			t.show_vm(_vm(sq, held.has(sq)))
		else:
			t.sq = null
			t.more = more
			t.show_vm(_more_vm(more, held))



func _vm(sq: Squad, held: bool) -> Dictionary:
	var men: Array = []
	var tone: = Dossier.Tone.CALM
	for m in sq.members:
		if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body)\
		or m.body.dead or m.body.surrendered:
			continue
		if m.body.downed:
			men.append(2)
			tone = Dossier.Tone.BAD
		elif m.body.suppression > 0.3 or m.get("_pinned") == true:
			men.append(1)
			tone = maxi(tone, Dossier.Tone.WARN)
		else:
			men.append(0)
	if sq.in_contact() or (Net.puppet() and sq.plan != Squad.Plan.ADVANCE):
		tone = maxi(tone, Dossier.Tone.WARN)
	var hull: = -1
	for v in sq.hulls:
		if is_instance_valid(v) and not v.dead:
			hull = int(v.kind)
			break
	var grade: = 0
	var faction: = 0
	var L = sq.leader
	if L != null and is_instance_valid(L) and L.body != null and is_instance_valid(L.body)\
	and L.body.record != null:
		grade = int(L.body.record.grade)
		faction = int(L.body.record.faction)
	return {"num": sq.callsign, "men": men, "cohesion": sq.cohesion_level(), 
		"hull": hull, "tone": tone, "held": held, "grade": grade, "faction": faction}



func _more_vm(more: Array, held: Array) -> Dictionary:
	var marks: Array = []
	var tone: = Dossier.Tone.CALM
	var all_held: = not more.is_empty()
	for sq in more:
		var fight: bool = sq.in_contact() or (Net.puppet() and sq.plan != Squad.Plan.ADVANCE)
		marks.append(1 if fight else 0)
		if fight:
			tone = maxi(tone, Dossier.Tone.WARN)
		if not held.has(sq):
			all_held = false
	return {"more": more.size(), "marks": marks, "tone": tone, "held": all_held}




func picked(t: _Tile, additive: bool, again: bool) -> void :
	if command == null or not is_instance_valid(command):
		return
	if not t.more.is_empty():
		var live: Array = []
		for s in t.more:
			if is_instance_valid(s) and not s.alive().is_empty():
				live.append(s)
		if live.is_empty():
			return
		var look: Squad = null
		if again:
			look = live[_more_i % live.size()]
			_more_i = (_more_i + 1) % live.size()
		else:
			_more_i = 0
		command.select_squads(live, look, additive)
		_t = 0.0
		return
	if t.sq == null or not is_instance_valid(t.sq):
		return
	command.select_squad(t.sq, again, additive)
	_t = 0.0
