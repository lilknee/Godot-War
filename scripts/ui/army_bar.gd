class_name ArmyBar
extends CanvasLayer






















const REFRESH: = 0.25
const CARD_W: = 92.0
const CARD_MIN_W: = 54.0
const CARD_H: = 46.0
const GAP: = 4.0
const BOTTOM: = 6.0
const LEFT: = 8.0

static var BG: = Color(0.045, 0.052, 0.058, 0.86)
static var RIM: = Color(0.34, 0.36, 0.38, 0.95)
static var HELD: = Color(0.95, 0.86, 0.55, 1.0)
static var FIRE: = Color(0.95, 0.36, 0.3, 1.0)


static var HURT: Color:
	get: return CommandLayer.MEDIC_COL
static var TEXT: = Color(0.88, 0.9, 0.92)
static var MUTE: = Color(0.58, 0.62, 0.66)

static var enabled: = UserArgs.args.has("--armybar")

var command: Node = null

var _root: Control
var _cards: Array = []
var _t: = 0.0




class _Card:
	extends Control
	var bar: ArmyBar
	var men: Array = []
	var hull: Vehicle = null
	var title: = ""
	var line: = ""
	var frac: = -1.0
	var held: = false
	var under_fire: = false
	var hurt: = false

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseButton and e.pressed\
		and e.button_index == MOUSE_BUTTON_LEFT:
			bar.picked(self, e.shift_pressed or e.meta_pressed or e.ctrl_pressed)
			accept_event()

	func _draw() -> void :


		var r: = Rect2(Vector2.ZERO, size)
		Dossier.tab_glass(self, r, held)
		if held or under_fire:
			draw_rect(Rect2(6.0, size.y - 2.0, size.x - 12.0, 2.0), ArmyBar.HELD if held else ArmyBar.FIRE)
		Dossier.type()
		var font: = Dossier.caps_font
		var small: = Dossier.body_font
		var w: = size.x - 10.0
		draw_string(font, Vector2(5, 16), title, HORIZONTAL_ALIGNMENT_LEFT, w, 13, 
			ArmyBar.TEXT)
		if frac >= 0.0:
			var br: = Rect2(5, 25, w, 5)
			draw_rect(br, Color(0, 0, 0, 0.6))
			var f: = clampf(frac, 0.0, 1.0)
			var c: = Color(0.55, 0.86, 0.55) if f > 0.6\
			else (Color(0.95, 0.74, 0.34) if f > 0.3 else Color(0.95, 0.4, 0.34))
			draw_rect(Rect2(br.position, Vector2(br.size.x * f, br.size.y)), c)
			draw_string(small, Vector2(5, 42), line, HORIZONTAL_ALIGNMENT_LEFT, w, 11, 
				ArmyBar.MUTE)
		else:
			draw_string(small, Vector2(5, 33), line, HORIZONTAL_ALIGNMENT_LEFT, w, 12, 
				ArmyBar.MUTE)
		if hurt:


			var c: = Vector2(size.x - 10.0, 10.0)
			draw_rect(Rect2(c - Vector2(5, 2.5), Vector2(10, 5)), CommandLayer.MEDIC_RIM)
			draw_rect(Rect2(c - Vector2(2.5, 5), Vector2(5, 10)), CommandLayer.MEDIC_RIM)
			draw_rect(Rect2(c - Vector2(4, 1.5), Vector2(8, 3)), ArmyBar.HURT)
			draw_rect(Rect2(c - Vector2(1.5, 4), Vector2(3, 8)), ArmyBar.HURT)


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


func _allowed() -> bool:
	if not enabled or command == null or not is_instance_valid(command):
		return false
	var g = command.game
	return g != null and g.hud != null and g.hud.ui_on and not command.spectating



func _rebuild() -> void :
	var want: Array = []
	var squads: Array = command.my_squads()
	for i in squads.size():
		var sq = squads[i]
		if sq == null or not is_instance_valid(sq):
			continue
		var men: Array = []
		var down: = 0
		var fire: = false
		for m in sq.members:
			if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body)\
			or m.body.dead:
				continue
			if m.body.downed:
				down += 1
				continue
			men.append(m)
			if m.body.suppression > 0.3 or m.has_target():
				fire = true
		if men.is_empty():
			continue
		want.append({"men": men, "hull": null, "title": "SECTION %d" % (i + 1), 
			"line": ("%d MEN" % men.size()) + ("  +%d DOWN" % down if down > 0 else ""), 
			"frac": -1.0, "fire": fire, "hurt": down > 0})
	for v in command.my_vehicles():
		if not is_instance_valid(v) or v.dead:
			continue
		var name: String = Vehicle.KIND_NAME[v.kind]
		want.append({"men": [], "hull": v, "title": name, 
			"line": "MOVING" if v.has_orders() else "HOLDING", 
			"frac": v.hp / maxf(v.max_hp(), 1.0), "fire": false, "hurt": false})

	while _cards.size() < want.size():
		var c: = _Card.new()
		c.bar = self
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		_root.add_child(c)
		_cards.append(c)
	while _cards.size() > want.size():
		(_cards.pop_back() as Control).queue_free()

	var screen: Vector2 = _root.get_viewport_rect().size
	var room: float = screen.x - LEFT - float(command.console_width()) - 12.0
	var n: = want.size()
	var w: float = CARD_W if n == 0 else clampf((room - GAP * float(n - 1)) / float(n), 
		CARD_MIN_W, CARD_W)
	var held_men: Array = command.selected_men
	var held_hulls: Array = command.selected_vehicles
	for i in n:
		var d: Dictionary = want[i]
		var c: _Card = _cards[i]
		c.men = d.men
		c.hull = d.hull
		c.title = d.title
		c.line = d.line
		c.frac = d.frac
		c.under_fire = d.fire
		c.hurt = d.hurt
		c.held = (c.hull != null and held_hulls.has(c.hull))\
		or ( not c.men.is_empty() and held_men.has(c.men[0]))
		c.position = Vector2(LEFT + float(i) * (w + GAP), screen.y - BOTTOM - CARD_H)
		c.size = Vector2(w, CARD_H)


		c.visible = c.position.x + w <= LEFT + room + 0.5
		c.queue_redraw()



func picked(c: _Card, additive: bool) -> void :
	if command == null or not is_instance_valid(command):
		return
	var men: Array = []
	for m in c.men:
		if is_instance_valid(m) and m.body != null and not m.body.dead:
			men.append(m)
	var hulls: Array = [c.hull] if c.hull != null and is_instance_valid(c.hull) else []
	if men.is_empty() and hulls.is_empty():
		return
	command.select_units(men, hulls, additive)
	if not additive:
		var at: = Vector3.ZERO
		if not hulls.is_empty():
			at = (hulls[0] as Vehicle).global_position
		else:
			for m in men:
				at += m.body.global_position
			at /= float(men.size())
		command.game.look_at_ground(at)
	_t = 0.0
