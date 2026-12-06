class_name NukeCountdown
extends CanvasLayer







































const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")

const PLATE: = Vector2(244.0, 64.0)

const TOP: = 42.0
const GAP: = 18.0
const ARRIVE: = 0.28
const RISE: = 7.0
const LEAVE: = 1.2

const LOST_FOR: = 4.5


const AMBER_AT: = 30.0
const RED_AT: = 10.0

static var enabled: = not UserArgs.args.has("--nonukeclock")
static var alarm_on: = not UserArgs.args.has("--nonukealarm")

const ALARM_S: = 3.0
const ALARM_PULSES: = 3.0
const ALARM_EDGE: = 0.5
const ALARM_SOUND: = "res://Assets/Audio/silo_alarm_0.wav"

var command: Node = null
var game: Node = null

var _plates: = {}
var _order: Array = []
var _warm: = false



class Plate:
	extends Control


	var host: Node = null
	var key: = ""
	var kind: = "launch"
	var team: = 0
	var left: = 0.0
	var total: = 180.0
	var at: = Vector3.INF
	var held: = false

	var aim: = false
	var born: = 0.0
	var gone: = -1.0
	var _shown: = ""

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE



	func refresh(now: float, arrive: float, leave: float) -> void :
		var a: = clampf((now - born) / arrive, 0.0, 1.0)
		a = a * a * (3.0 - 2.0 * a)
		if gone >= 0.0:
			a *= 1.0 - clampf((now - gone) / leave, 0.0, 1.0)
		modulate = Color(1, 1, 1, a)
		var s: = "%s|%d|%d|%d|%s" % [kind, int(ceil(left)), int(held), int(aim), str(a)]
		if s != _shown:
			_shown = s
			queue_redraw()

	func _draw() -> void :
		if host != null:
			host._draw_plate(self)

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			if host != null and kind == "launch" and host._yours(team)\
			and host.command != null and host.command.has_method("toggle_nuke"):
				host.command.toggle_nuke()
			elif host != null and host.game != null and at != Vector3.INF\
			and host.game.has_method("look_at_ground"):
				host.game.look_at_ground(at)
			accept_event()


func _ready() -> void :
	layer = 11
	name = "NukeCountdown"


func _warm_type() -> void :
	if _warm:
		return
	_warm = true
	Dossier.type()
	Dossier.caps_font.get_string_size("NUCLEAR LAUNCH IMPACT DESTROYED ENEMY YOURS BLUE RED REBELS HOLDING", 
		HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
	Dossier.num_font.get_string_size("0123456789:", HORIZONTAL_ALIGNMENT_LEFT, -1, 27)
	Dossier.caps_font.get_string_size("DESTROYED", HORIZONTAL_ALIGNMENT_LEFT, -1, 15)



func tick(_delta: float) -> void :
	if not enabled:
		return
	var now: = Time.get_ticks_msec() * 0.001
	var seen: = {}
	NUKE_SILO.prune()
	for s in NUKE_SILO.live:
		if s == null or not is_instance_valid(s.fac) or not bool(s.counting()):
			continue
		var key: = "silo%d" % s.fac.get_instance_id()
		seen[key] = true
		_note(key, "launch", int(s.fac.team), float(s.left), float(NUKE_SILO.countdown_s), 
			s.launch_point(), now, bool(s.held))
	var n: = NukeStrike.current()
	if n != null and not n.burst and int(n.delivery) == NukeStrike.Delivery.MISSILE:


		var key2: = "strike%d" % n.seed_v
		for s2 in NUKE_SILO.live:
			if s2 != null and is_instance_valid(s2.fac) and n.launch_from != Vector3.INF\
			and (s2.launch_point() as Vector3).distance_to(n.launch_from) < 3.0:
				key2 = "silo%d" % s2.fac.get_instance_id()
				break
		seen[key2] = true
		_note(key2, "impact", n.team, maxf(n.t_burst - n.t, 0.0), 
			maxf(n.t_burst - n.t_release, 1.0), n.gz, now, false)
	for e: Array in NUKE_SILO.lost_board:
		var age: = (Time.get_ticks_msec() - int(e[1])) * 0.001
		if age < LOST_FOR:
			var key3: = "lost%d" % int(e[1])
			seen[key3] = true
			_note(key3, "lost", int(e[0]), 0.0, 1.0, Vector3.INF, now, false)
	for k in _plates.keys():
		var p: Plate = _plates[k]
		if not seen.has(k) and p.gone < 0.0:
			p.gone = now
		if p.gone >= 0.0 and now - p.gone > LEAVE:
			_plates.erase(k)
			_order.erase(k)
			p.queue_free()
	_lay_out(now)
	_tick_alarm(now)


func _note(key: String, kind: String, team: int, left: float, total: float, at: Vector3, 
		now: float, held: bool) -> void :
	var p: Plate = _plates.get(key)
	if p == null:
		if kind == "launch":
			_sound_alarm(now)
		_warm_type()
		p = Plate.new()
		p.host = self
		p.size = PLATE
		p.key = key
		p.born = now
		_plates[key] = p
		_order.append(key)
		add_child(p)
	p.kind = kind
	p.team = team
	p.left = left
	p.total = total
	p.at = at
	p.held = held
	p.aim = kind == "launch" and not held and _yours(team) and command != null\
	and is_instance_valid(command) and command.get("_my_nuke_target") == Vector3.INF
	p.gone = -1.0



func _lay_out(now: float) -> void :
	if _order.is_empty():
		return
	var vs: = get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(1600, 900)
	var n: = _order.size()
	var total_w: = n * PLATE.x + (n - 1) * GAP
	var x: = (vs.x - total_w) * 0.5
	for key in _order:
		var p: Plate = _plates[key]
		var a: = clampf((now - p.born) / ARRIVE, 0.0, 1.0)
		a = a * a * (3.0 - 2.0 * a)
		p.position = Vector2(roundf(x), roundf(TOP + RISE * (1.0 - a)))
		p.refresh(now, ARRIVE, LEAVE)
		x += PLATE.x + GAP



func _yours(team: int) -> bool:
	return String(_whose(team)[0]) == "YOURS"



func _sound_alarm(now: float) -> void :
	if not alarm_on:
		return
	_alarm_t0 = now
	if _edge == null:


		var under: = CanvasLayer.new()
		under.layer = EDGE_LAYER
		add_child(under)
		_edge = _edge_rect()
		under.add_child(_edge)
	if _klaxon == null and ResourceLoader.exists(ALARM_SOUND):
		var w = load(ALARM_SOUND)
		if w is AudioStreamWAV:
			w = (w as AudioStreamWAV).duplicate()
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(w.get_length() * float(w.mix_rate))
		_klaxon = AudioStreamPlayer.new()
		_klaxon.stream = w
		_klaxon.bus = MenuMusic.sfx_bus()
		add_child(_klaxon)
	if _klaxon != null:
		_klaxon.volume_db = KLAXON_DB
		_klaxon.play()


const KLAXON_DB: = -9.0
const EDGE_LAYER: = 5
var _alarm_t0: = -100.0
var _edge: TextureRect = null
var _klaxon: AudioStreamPlayer = null




func _edge_rect() -> TextureRect:
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 0.72, 1.0])
	var red: = Color(0.86, 0.06, 0.04)
	g.colors = PackedColorArray([Color(red, 0.0), Color(red, 0.0), Color(red, 0.7), 
		Color(red, 1.0)])
	var t: = GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 1.0)
	t.width = 128
	t.height = 128
	var r: = TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.modulate = Color(1, 1, 1, 0)
	r.visible = false
	return r



func _tick_alarm(now: float) -> void :
	var t: = now - _alarm_t0
	if _edge != null:
		var on: = t >= 0.0 and t < ALARM_S
		_edge.visible = on
		if on:
			var k: = sin(PI * fmod(t * ALARM_PULSES / ALARM_S, 1.0))
			_edge.modulate = Color(1, 1, 1, ALARM_EDGE * k * k)
	if _klaxon != null and _klaxon.playing:
		if t >= ALARM_S + 0.45:
			_klaxon.stop()
		elif t > ALARM_S:
			_klaxon.volume_db = KLAXON_DB - 40.0 * (t - ALARM_S) / 0.45




func _whose(team: int) -> Array:
	var mine: = -1


	if command != null and is_instance_valid(command) and not bool(command.get("spectating")):
		mine = int(game.get("player_team")) if game != null and game.get("player_team") != null\
		else int(command.get("team"))
	if mine >= 0:
		return ["YOURS", Dossier.GOLD] if team == mine else ["ENEMY", Dossier.BAD]
	var fac: = Game.faction_of(team)
	var nm: String = Faction.NAME[fac] if fac >= 0 and fac < Faction.NAME.size()\
	else ("BLUE" if team == 0 else "RED")
	var acc: Color = Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]
	return [nm, acc.lightened(0.25)]


func _draw_plate(c: Plate) -> void :
	var r: = Rect2(Vector2.ZERO, PLATE)
	var whose: = _whose(c.team)
	var ink: Color = whose[1]
	Dossier.glass(c, r, ink)
	var lost: = c.kind == "lost"
	_trefoil(c, Vector2(24.0, 32.0), 11.5, Dossier.MUTE if lost else ink)
	var caps: = Dossier.caps_font
	var x0: = 46.0
	var title: = "NUCLEAR IMPACT" if c.kind == "impact" else "NUCLEAR LAUNCH"
	Dossier.words(c, caps, Vector2(x0, 19.0), title, 10, Dossier.MUTE)
	Dossier.words(c, caps, Vector2(PLATE.x - 14.0, 19.0), String(whose[0]), 10, Color(ink, 0.92), true)
	if lost:
		Dossier.words(c, Dossier.caps_font, Vector2(x0, 45.0), "DESTROYED", 15, Dossier.DIM)
		return
	var secs: = int(ceil(c.left))
	var clock: = "%d:%02d" % [floori(float(secs) / 60.0), secs % 60]
	var col: = Dossier.INK
	if c.kind == "impact" or c.left <= RED_AT:
		col = Dossier.BAD
	elif c.left <= AMBER_AT:
		col = Dossier.WARN
	Dossier.words(c, Dossier.num_font, Vector2(x0 - 1.0, 46.0), clock, 27, col)
	if c.held and c.kind == "launch":
		Dossier.words(c, caps, Vector2(PLATE.x - 14.0, 45.0), "HOLDING", 9, Dossier.WARN, true)
	elif c.aim:
		Dossier.words(c, caps, Vector2(PLATE.x - 14.0, 45.0), "CLICK TO AIM", 9, ink, true)

	var frac: = clampf(c.left / maxf(c.total, 1.0), 0.0, 1.0)
	var y: = 54.5
	var lx1: = PLATE.x - 14.0
	c.draw_line(Vector2(x0, y), Vector2(lx1, y), Color(1, 1, 1, 0.08), 1.0)
	if frac > 0.0:
		c.draw_line(Vector2(x0, y), Vector2(lerpf(x0, lx1, frac), y), Color(col, 0.78), 1.5, true)



func _trefoil(c: CanvasItem, at: Vector2, r: float, col: Color) -> void :
	var r0: = r * 0.32
	for k in 3:
		var mid: = - PI * 0.5 + TAU * float(k) / 3.0
		var pts: = PackedVector2Array()
		var n: = 10
		for i in n + 1:
			var ang: = mid - PI / 6.0 + (PI / 3.0) * float(i) / float(n)
			pts.append(at + Vector2(cos(ang), sin(ang)) * r)
		for i in range(n, -1, -1):
			var ang: = mid - PI / 6.0 + (PI / 3.0) * float(i) / float(n)
			pts.append(at + Vector2(cos(ang), sin(ang)) * r0)
		c.draw_colored_polygon(pts, Color(col, 0.92))
	c.draw_circle(at, r * 0.2, Color(col, 0.92), true, -1.0, true)
	c.draw_arc(at, r + 2.6, 0.0, TAU, 40, Color(col, 0.22), 1.0, true)



func plates() -> Array:
	var out: Array = []
	for key in _order:
		var p: Plate = _plates[key]
		if p.gone < 0.0:
			out.append([p.kind, p.team, p.left])
	return out
