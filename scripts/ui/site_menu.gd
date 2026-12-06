class_name SiteMenu
extends Control























signal cancel_requested(site: Node)
signal dismissed


signal stake_cancel_requested(key: Vector2i)

const W: = 212.0
const PAD: = 14.0

const ROW_Y: = 42.0
const ROW_H: = 28.0
const H: = ROW_Y + ROW_H + 6.0
const EDGE_KEEP: = 8.0



const LIFT: = 11.5

const REFRESH: = 0.2

const ARRIVE: = 0.18
const RISE: = 5.0

var game: Node = null

var refund_of: Callable = func(_o) -> int: return 0
var site: Node = null

var stake: = Vector2i(-9999, -9999)
var _stake_at: = Vector3.INF
var stake_refund_of: Callable = func(_k) -> int: return 0

var _plate: Plate = null
var _name: = ""
var _done: = 0.0
var _back: = 0
var _t: = 0.0
var _age: = 0.0





class Plate extends Control:
	var menu: SiteMenu = null
	var hover: = false

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			_set_hover(menu.row_rect().has_point((e as InputEventMouseMotion).position))
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			var b: = e as InputEventMouseButton
			if b.button_index == MOUSE_BUTTON_LEFT and menu.row_rect().has_point(b.position):
				menu.request_cancel()
			elif b.button_index == MOUSE_BUTTON_RIGHT:
				menu.close()
				menu.dismissed.emit()
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT:
			_set_hover(false)

	func _set_hover(on: bool) -> void :
		if on != hover:
			hover = on
			queue_redraw()

	func _draw() -> void :
		menu.draw_plate(self, hover)


func _init() -> void :
	name = "SiteMenu"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_plate = Plate.new()
	_plate.name = "Site"
	_plate.menu = self
	_plate.mouse_filter = Control.MOUSE_FILTER_STOP
	_plate.size = Vector2(W, H)

	ScreenFit.allow_over(_plate, "a menu at the site the player clicked, wherever that is on the screen")
	add_child(_plate)


func open_stake(g: Node, key: Vector2i, at: Vector3) -> void :
	game = g
	site = null
	stake = key
	_stake_at = at
	Dossier.warm()
	visible = true
	_age = 0.0
	_plate.hover = false
	refresh()


func _stake_on() -> bool:
	return stake.x > -9000




func _stake_live() -> bool:
	var t = game.get("trench") if game != null and is_instance_valid(game) else null
	if t == null:
		return false
	if TrenchNet.is_section(stake):
		var s: TrenchNet.Stroke = t.stroke_of(stake)
		if s == null:
			return false
		for k in s.spans.size():
			if t.works.has(TrenchNet.section_key(s.id, k)):
				return true
		return false
	if TrenchNet.is_line_key(stake):
		return t.staked(stake)
	return false


func open_on(g: Node, o: Node) -> void :
	game = g
	site = o
	stake = Vector2i(-9999, -9999)
	Dossier.warm()
	visible = true
	_age = 0.0
	_plate.hover = false
	refresh()


func close() -> void :
	visible = false
	site = null
	stake = Vector2i(-9999, -9999)


func is_open() -> bool:
	return visible



const BUNKER_SCRIPT: = preload("res://scripts/world/bunker.gd")


static func is_site(o) -> bool:


	return o is Fob or o is Facility or o is Tower or o is TankPit or o is BUNKER_SCRIPT\
	or (o is TunnelEntrance and CommandLayer.hatch_cancel_on)





static func site_done(g, o) -> float:
	if o == null or not is_instance_valid(o):
		return 0.0
	if bool(o.get("built")):
		return 1.0
	if o is Facility:
		return (o as Facility).site_done()
	var t = g.get("trench") if g != null and is_instance_valid(g) else null
	if t == null:
		return 0.0
	if o is TankPit:
		var cells: Array[Vector2i] = (o as TankPit).site_cells
		if cells.is_empty():
			return 0.0
		var sum: = 0.0
		for c in cells:
			sum += 1.0 if not t.staked(c) else clampf(float(t.work_progress(c)), 0.0, 1.0)
		return sum / float(cells.size())
	if o is TunnelEntrance:
		return clampf(float(t.work_progress((o as TunnelEntrance).cell)), 0.0, 1.0)
	var sc = o.get("site_cell")
	if sc is Vector2i and (sc as Vector2i).x > -9000:
		return clampf(float(t.work_progress(sc)), 0.0, 1.0)
	return 0.0



static func site_name(o) -> String:
	if o is Fob:
		return "FORWARD BASE"
	if o is Facility:
		return Facility.KIND_NAME[(o as Facility).kind]
	if o is Tower:
		return "TOWER"
	if o is TankPit:
		return "TANK TRENCH"
	if o is BUNKER_SCRIPT:
		return "BUNKER"
	if o is TunnelEntrance:
		return "HATCH"
	return "BUILDING"


func row_rect() -> Rect2:
	return Rect2(0.0, ROW_Y, W, ROW_H)


func request_cancel() -> void :
	if _stake_on():
		stake_cancel_requested.emit(stake)
	elif site != null and is_instance_valid(site):
		cancel_requested.emit(site)


func _process(delta: float) -> void :
	if not visible:
		return

	if _stake_on():
		if not _stake_live():
			close()
			dismissed.emit()
			return
	elif site == null or not is_instance_valid(site) or bool(site.get("built"))\
	or float(site.get("hp") if site.get("hp") != null else 1.0) <= 0.0:
		close()
		dismissed.emit()
		return
	if _age < ARRIVE:
		_age = minf(_age + delta, ARRIVE)
		_plate.modulate.a = _age / ARRIVE
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH
		refresh()
	_place()



func refresh() -> void :
	if _stake_on():
		_refresh_stake()
		return
	if site == null or not is_instance_valid(site):
		return
	_name = site_name(site)
	_done = site_done(game, site)
	_back = int(refund_of.call(site))
	_plate.queue_redraw()
	_place()


func _refresh_stake() -> void :
	var t = game.get("trench") if game != null and is_instance_valid(game) else null
	if t == null:
		return
	_name = "LINE"
	_done = 0.0
	if TrenchNet.is_section(stake):
		var s: TrenchNet.Stroke = t.stroke_of(stake)
		if s != null:
			_name = CommandLayer.BRUSH_KIND_NAME[s.kind]
			_done = float(s.dug_count()) / float(maxi(s.spans.size(), 1))
	elif TrenchNet.is_line_key(stake):
		var L = t.lines.get(stake.x - TrenchNet.LINE_X)
		if L != null:
			_name = String(L.job).to_upper()
			for tl: int in CommandLayer.TOOL_JOB:
				if CommandLayer.TOOL_JOB[tl] == L.job:
					_name = CommandLayer.TOOL_NAME[tl]
	_back = int(stake_refund_of.call(stake))
	_plate.queue_redraw()
	_place()



func _place() -> void :
	if ( not _stake_on() and (site == null or not is_instance_valid(site))) or game == null\
	or not game.has_method("view_camera"):
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return

	var at: Vector3 = _stake_at + Vector3.UP * 2.0 if _stake_on()\
	else (site as Node3D).global_position + Vector3.UP * LIFT
	if cam.is_position_behind(at):
		return
	var screen: = get_viewport_rect().size
	var p: = cam.unproject_position(at) - Vector2(W * 0.5, H)
	p.x = clampf(p.x, EDGE_KEEP, maxf(screen.x - W - EDGE_KEEP, EDGE_KEEP))
	p.y = clampf(p.y, EDGE_KEEP, maxf(screen.y - H - EDGE_KEEP, EDGE_KEEP))



	if ScreenFit.menus_clear and is_inside_tree():
		var view: = Rect2(Vector2.ZERO, screen)
		p = ScreenFit.clear_of(Rect2(p, Vector2(W, H)), ScreenFit.standing(get_tree().root, view, self), view, 8.0, 
			EDGE_KEEP)
	p.y += RISE * (1.0 - _age / ARRIVE)
	_plate.position = p.round()


func draw_plate(c: Control, hover: bool) -> void :
	Dossier.type()
	Dossier.glass(c, Rect2(Vector2.ZERO, c.size))
	var right: = W - PAD
	Dossier.words(c, Dossier.caps_font, Vector2(PAD, 24.0), 
		Dossier.fit(Dossier.caps_font, _name, 13, W - PAD * 2.0 - 44.0), 13, Dossier.INK)
	Dossier.words(c, Dossier.num_font, Vector2(right, 24.5), 
		"%d%%" % int(floor(_done * 100.0)), 12, Dossier.DIM, true)

	var y: = 32.5
	c.draw_line(Vector2(PAD, y), Vector2(right, y), Dossier.HAIR, 1.0)
	if _done > 0.0:
		c.draw_line(Vector2(PAD, y), Vector2(lerpf(PAD, right, _done), y), 
			Color(Dossier.INK, 0.55), 1.0)


	var r: = row_rect()
	var base: = roundf(r.position.y + r.size.y * 0.5 + 4.0)
	if hover:
		c.draw_rect(Rect2(r.position.x + 5.0, r.position.y + 1.0, r.size.x - 10.0, 
			r.size.y - 2.0), Color(1.0, 1.0, 1.0, 0.06))
		c.draw_rect(Rect2(r.position.x + 5.0, r.position.y + 5.0, 2.0, r.size.y - 10.0), 
			Color(Dossier.INK, 0.9))
	var ink: Color = Dossier.INK if hover else Dossier.DIM
	Dossier.words(c, Dossier.caps_font, Vector2(PAD, base - 0.5), "CANCEL", 10, ink)

	if _back > 0 or not _stake_on():
		var x: = right - Dossier.words(c, Dossier.caps_font, Vector2(right, base - 0.5), 
			"SUPPLY", 9, Dossier.MUTE, true) - 5.0
		Dossier.words(c, Dossier.num_font, Vector2(x, base + 0.5), "+%d" % _back, 12, ink, true)



func _unhandled_input(e: InputEvent) -> void :
	if visible and e is InputEventKey and e.pressed and not e.echo\
	and e.keycode == KEY_ESCAPE:
		close()
		dismissed.emit()
		get_viewport().set_input_as_handled()
