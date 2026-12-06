class_name HighCommandAlerts
extends CanvasLayer








































const HIGH_COMMAND: = preload("res://scripts/logistics/high_command.gd")
const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")

const TOP_BAR: = preload("res://scripts/ui/campaign_top_bar.gd")
const PING: = "res://Assets/Audio/alert_ping.wav"

const HQ_VOICE: = preload("res://scripts/fx/hq_voice.gd")

const HQ_CAPTION: = preload("res://scripts/ui/hq_caption.gd")

static var enabled: bool = not UserArgs.args.has("--noalerts")
static var ping_on: bool = not UserArgs.args.has("--noalertping")


const W_MIN: = 268.0
const W_MAX: = 430.0
const H: = 44.0
const GAP: = 6.0

const HOME_TOP: = 44.0

const UNDER: = 8.0

const MOST: = 3


const ARRIVE: = 0.16
const ARRIVE_FROM: = 0.55
const RISE: = 5.0
const LEAVE: = 0.9

const LIFE: = 7.0
const LIFE_MOST: = 45.0


static var MARK_RED: = Color(0.94, 0.33, 0.29)
const MARK_S: = 0.9
const BEATS: = [0.0, 0.21, 0.42]
const PULSE: = 0.17

const PING_DB: = -15.0
const PING_GAP_MS: = 1200






const LESSON: = -2
static var MARK_YELLOW: = Color(0.97, 0.78, 0.3)

var command: Node = null
var game: Node = null


var _plates: = {}
var _order: Array = []
var _last_seq: = 0
var _ping: AudioStreamPlayer = null
var _last_ping: = -100000

var voice = null

var caption = null
var _width: = W_MIN
var _floor_y: = HOME_TOP
var _floor_t: = 0.0
var _hidden: = false
var _warm: = false


var _t: = 0.0

var shown: Array = []





func lesson_plate(key: String, title: String, sub: String, life: float, col: Color, ping: bool, at: = Vector3.INF) -> void :
	if not enabled or game == null or not is_instance_valid(game):
		return
	_note({"kind": LESSON, "seq": 0, "team": _my_side(), "lesson": true, "key": key, "title": title, "sub": sub, 
		"mark": col, "secs": life, "ping": ping, "at": at, "born": Time.get_ticks_msec()}, _t)



class Plate:
	extends Control

	var host: Node = null
	var key: = ""
	var e: Dictionary = {}
	var born: = 0.0
	var until: = 0.0
	var gone: = -1.0
	var y: = -1.0
	var title: = ""
	var sub: = ""
	var fig: = ""
	var fig_col: = Color.WHITE
	var frac: = 1.0


	var t0: = 0.0
	var noted: = 0.0


	var near: = ""
	var need: = 0.0
	var need_key: = ""

	var mark_t: = 0.0
	var beeped: = false
	var _shown: = ""

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE


	func refresh(now: float) -> void :
		var a: = clampf((now - born) / ARRIVE, 0.0, 1.0)
		a = lerpf(ARRIVE_FROM, 1.0, a * a * (3.0 - 2.0 * a))
		if gone >= 0.0:
			a *= 1.0 - clampf((now - gone) / LEAVE, 0.0, 1.0)
		modulate = Color(1, 1, 1, a)
		var s: = "%s|%s|%s|%d" % [title, sub, fig, int(frac * 120.0)]
		if s != _shown or now - mark_t < MARK_S + 0.05:
			_shown = s
			queue_redraw()

	func _draw() -> void :
		if host != null:
			host._draw_plate(self)

	func _gui_input(ev: InputEvent) -> void :
		if ev is InputEventMouseButton and ev.pressed:
			if host != null and ev.button_index == MOUSE_BUTTON_LEFT:
				host._look(self)
				accept_event()
			elif host != null and ev.button_index == MOUSE_BUTTON_RIGHT:
				host._put_away(self)
				accept_event()


func _ready() -> void :

	layer = 11
	name = "HighCommandAlerts"

	process_mode = Node.PROCESS_MODE_ALWAYS

	_last_seq = HIGH_COMMAND.seq
	if DisplayServer.get_name() != "headless":
		_warm_type()
	if ping_on and ResourceLoader.exists(PING):
		var w = load(PING)
		if w is AudioStream:
			_ping = AudioStreamPlayer.new()
			_ping.stream = w
			_ping.bus = MenuMusic.sfx_bus()
			_ping.volume_db = PING_DB
			add_child(_ping)
	if HQ_VOICE.enabled:
		voice = HQ_VOICE.new()
		voice.game = game
		voice.command = command

		voice.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(voice)
		if HQ_CAPTION.enabled:
			caption = HQ_CAPTION.new()
			caption.host = self
			add_child(caption)
			voice.caption = caption



func _warm_type() -> void :
	if _warm:
		return
	_warm = true
	Dossier.type()
	var caps: = "ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789·%:-"
	for px in [9, 11]:
		Dossier.caps_font.get_string_size(caps, HORIZONTAL_ALIGNMENT_LEFT, -1, px)
	Dossier.num_font.get_string_size("0123456789:%", HORIZONTAL_ALIGNMENT_LEFT, -1, 15)



static func shows(kind: int, frontlines: bool) -> bool:
	if kind == HIGH_COMMAND.Kind.SITE_HIT:
		return not frontlines
	if kind == HIGH_COMMAND.Kind.LORRY_HIT:
		return frontlines
	return kind >= 0 and kind <= HIGH_COMMAND.Kind.SCUD



func tick(delta: float) -> void :
	if not enabled:
		return
	HIGH_COMMAND.watch(game, delta)
	_t += delta
	var now: = _t
	_take_news(now)
	if voice != null:
		voice.tick(delta)
	if caption != null:
		caption.tick(delta)

	if _plates.is_empty():
		return
	var hide: = _should_hide()
	if hide != _hidden:
		_hidden = hide
		for k in _plates:
			(_plates[k] as Plate).visible = not hide
	_refresh(now)
	_lay_out(now, delta)


func _should_hide() -> bool:
	if game == null or not is_instance_valid(game):
		return true
	if bool(game.get("match_over")) or SpeechBubbles.menu_up(game):
		return true


	if is_inside_tree() and get_tree().paused:
		return true
	var hud = game.get("hud")
	return hud != null and is_instance_valid(hud) and not bool(hud.get("ui_on"))





func _process(_delta: float) -> void :

	if caption != null and caption.call("up"):
		caption.visible = not _should_hide()
	if _plates.is_empty():
		return
	var hide: = _should_hide()
	if hide != _hidden:
		_hidden = hide
		for k in _plates:
			(_plates[k] as Plate).visible = not hide



func clear_now() -> void :
	if caption != null:
		caption.call("clear_now")
	for k in _plates.keys():
		(_plates[k] as Plate).queue_free()
	_plates.clear()
	_order.clear()


func _my_side() -> int:
	if command != null and is_instance_valid(command) and bool(command.get("spectating")):
		return -1
	if game != null and game.get("player_team") != null:
		return int(game.player_team)
	return 0


func _frontlines() -> bool:
	return game != null and is_instance_valid(game) and game.get("campaign") != null\
	and is_instance_valid(game.campaign)


func _take_news(now: float) -> void :

	if HIGH_COMMAND.seq < _last_seq:
		_last_seq = 0
	if HIGH_COMMAND.seq == _last_seq:
		return
	var mine: = _my_side()
	var front: = _frontlines()
	for e: Dictionary in HIGH_COMMAND.board:
		var n: = int(e.seq)
		if n <= _last_seq:
			continue
		if mine < 0 or int(e.team) != mine or not shows(int(e.kind), front):
			continue
		_note(e, now)
	_last_seq = HIGH_COMMAND.seq



static func _weight(kind: int) -> int:
	if kind == HIGH_COMMAND.Kind.BASE_TAKEN or kind == HIGH_COMMAND.Kind.LORRY_LOST:
		return 2
	return 0 if kind == HIGH_COMMAND.Kind.LORRY_HIT else 1


func _key_of(e: Dictionary) -> String:
	if bool(e.get("lesson", false)):
		return "lesson:%s" % String(e.get("key", ""))
	var K: = HIGH_COMMAND.Kind
	var s = e.get("subj")
	var id: int = s.get_instance_id() if s != null and is_instance_valid(s) else - int(e.seq)
	var k: = int(e.kind)
	if k == K.BASE_TAKEN or k == K.BASE_HIT:
		return "base%d" % id
	if k == K.SITE_HIT:
		return "site%d" % id
	if k == K.LORRY_LOST or k == K.LORRY_HIT:
		return "lorry%d" % id
	if k == K.AIR_STRIKE:
		return "air%d" % id
	if k == K.SCUD:
		return "scud%d:%d" % [id, int(e.code)]
	return "seq%d" % int(e.seq)


func _note(e: Dictionary, now: float) -> void :
	var key: = _key_of(e)
	var p: Plate = _plates.get(key)
	var news: = true
	if p != null and p.gone < 0.0:
		if _weight(int(e.kind)) < _weight(int(p.e.kind)):

			p.until = maxf(p.until, now + LIFE)
			return
		news = _weight(int(e.kind)) > _weight(int(p.e.kind))
	elif p != null:

		p.gone = -1.0
		p.born = now
		_order.erase(key)
		_order.push_front(key)
	else:
		while _order.size() >= MOST:
			_retire(_order[_order.size() - 1], now)
		p = Plate.new()
		p.host = self
		p.key = key
		p.born = now
		p.visible = not _hidden
		_plates[key] = p
		_order.push_front(key)
		add_child(p)
	p.e = e
	p.noted = now
	p.near = "" if bool(e.get("lesson", false)) else HIGH_COMMAND.near(game, e.get("at", Vector3.ZERO))
	p.t0 = now - maxf(float(Time.get_ticks_msec() - int(e.get("born", 0))) * 0.001, 0.0)
	p.until = now + _life(e)
	shown.append([int(e.seq), int(e.kind), int(e.team)])
	if news:

		p.beeped = _sound(now) if bool(e.get("ping", true)) else false
		p.mark_t = now



func _life(e: Dictionary) -> float:
	var K: = HIGH_COMMAND.Kind
	var k: = int(e.kind)
	if k == LESSON:
		return clampf(float(e.get("secs", LIFE)), 1.0, LIFE_MOST)
	if k == K.AIR_STRIKE or k == K.SCUD:
		return clampf(float(e.get("secs", 0.0)) + 1.5, LIFE, LIFE_MOST)
	return LIFE



func _retire(key: String, now: float) -> void :
	var p: Plate = _plates.get(key)
	_order.erase(key)
	if p != null and p.gone < 0.0:
		p.gone = now



func _sound(now: float) -> bool:
	var ms: = int(now * 1000.0)
	if _ping == null or _hidden or ms - _last_ping < PING_GAP_MS:
		return false
	_last_ping = ms
	_ping.play()
	return true


func _refresh(now: float) -> void :
	var K: = HIGH_COMMAND.Kind
	for key in _plates.keys():
		var p: Plate = _plates[key]
		if p.gone < 0.0:

			if int(p.e.kind) == K.BASE_TAKEN and _still_taken(p.e):
				p.until = minf(maxf(p.until, now + 1.5), p.noted + LIFE_MOST)
			if now >= p.until:
				_retire(key, now)
		if p.gone >= 0.0 and now - p.gone >= LEAVE:
			_plates.erase(key)
			_order.erase(key)
			p.queue_free()
			continue
		_words(p, now)
		p.refresh(now)


func _still_taken(e: Dictionary) -> bool:
	var f = e.get("subj")
	return f != null and is_instance_valid(f) and f is Fob and f.capture_team >= 0\
	and f.capture_team != int(e.team) and f.team == int(e.team) and f.capture_t > 0.0



func _words(p: Plate, now: float) -> void :
	var K: = HIGH_COMMAND.Kind
	var e: = p.e
	var s = e.get("subj")
	var live: bool = s != null and is_instance_valid(s)
	var near: = "NEAR %s" % p.near if p.near != "" else ""
	var age: = now - p.t0
	var life_frac: = clampf((p.until - now) / maxf(p.until - p.born, 0.1), 0.0, 1.0)
	p.fig = ""
	p.fig_col = Dossier.BAD
	p.frac = life_frac
	var k: = int(e.kind)
	if k == LESSON:
		p.title = String(e.get("title", ""))
		p.sub = String(e.get("sub", ""))
		return
	if k == K.BASE_TAKEN:
		p.title = "BASE BEING TAKEN"
		p.sub = _join(_base_word(int(e.code)), near)
		if live and _still_taken(e):
			var left: float = s.capture_left()
			p.fig = _clock(left)
			p.frac = clampf(left / maxf(SupplyNet.base_capture_time(), 1.0), 0.0, 1.0)
	elif k == K.BASE_HIT:
		p.title = "BASE UNDER ATTACK"
		p.sub = _join(_base_word(int(e.code)), near)
		if live and s is Fob and s.house == null:
			p.fig = "%d%%" % roundi(s.integrity() * 100.0)
			p.fig_col = Dossier.DIM
	elif k == K.SITE_HIT:
		p.title = "BASE UNDER ATTACK"
		var nm: String = Facility.KIND_NAME[clampi(int(e.code), 0, Facility.KIND_NAME.size() - 1)]
		p.sub = _join(nm, near)
		if live and s is Facility:
			p.fig = "%d%%" % roundi(s.integrity() * 100.0)
			p.fig_col = Dossier.DIM
	elif k == K.LORRY_LOST:
		p.title = "SUPPLY LORRY DESTROYED"
		p.sub = near if near != "" else "ON THE ROAD"
	elif k == K.LORRY_HIT:
		p.title = "SUPPLY LORRY UNDER FIRE"
		p.sub = near if near != "" else "ON THE ROAD"
		if live and s is Vehicle and not s.dead:
			p.fig = "%d%%" % roundi(clampf(s.hp / maxf(s.max_hp(), 1.0), 0.0, 1.0) * 100.0)
			p.fig_col = Dossier.DIM
	elif k == K.AIR_STRIKE:
		p.title = "AIR STRIKE INBOUND"
		p.sub = "TARGET %s" % near if near != "" else "ENEMY BOMBER"
		var left: = maxf(float(e.get("secs", 0.0)) - age, 0.0)
		if left > 0.0:
			p.fig = _clock(left)
			p.frac = clampf(left / maxf(float(e.get("secs", 1.0)), 1.0), 0.0, 1.0)
	elif k == K.SCUD:
		p.title = "SCUD LAUNCHED"
		p.sub = "IMPACT %s" % near if near != "" else "ENEMY MISSILE"
		var left2: = maxf(float(e.get("secs", 0.0)) - age, 0.0)
		if left2 > 0.0:
			p.fig = _clock(left2)
			p.frac = clampf(left2 / maxf(float(e.get("secs", 1.0)), 1.0), 0.0, 1.0)


static func _base_word(code: int) -> String:
	return "HQ" if code == HIGH_COMMAND.BaseCode.MAIN else "FORWARD BASE"


static func _join(a: String, b: String) -> String:
	if a == "":
		return b
	if b == "":
		return a
	return "%s  ·  %s" % [a, b]


static func _clock(secs: float) -> String:
	var s: = int(ceil(secs))
	return "%d:%02d" % [floori(float(s) / 60.0), s % 60]






func _lay_out(now: float, delta: float) -> void :
	var vs: = get_viewport().get_visible_rect().size if get_viewport() != null else Vector2(1600, 900)
	_floor_t -= delta
	if _floor_t <= 0.0:
		_floor_t = 0.25
		_floor_y = _floor(vs)
	var w: = W_MIN
	for key in _plates:
		var q: Plate = _plates[key]
		var nk: = "%s|%s|%s" % [q.title, q.sub, q.fig]
		if nk != q.need_key:
			q.need_key = nk
			q.need = _need(q)
		w = maxf(w, q.need)
	_width = minf(w, W_MAX)
	var x: = roundf((vs.x - _width) * 0.5)
	var y: = _floor_y
	var ease: = 1.0 - exp( - delta * 14.0)
	for key in _order:
		var p: Plate = _plates[key]
		if p.size.x != _width:
			ScreenFit.resize(p, Vector2(_width, H))
		p.y = y if p.y < 0.0 else lerpf(p.y, y, ease)
		var a: = clampf((now - p.born) / ARRIVE, 0.0, 1.0)
		a = a * a * (3.0 - 2.0 * a)
		p.position = Vector2(x, roundf(p.y - RISE * (1.0 - a)))
		y += H + GAP



func _need(p: Plate) -> float:
	Dossier.type()
	var tw: = Dossier.width(Dossier.caps_font, p.title, 11)
	var sw: = Dossier.width(Dossier.caps_font, p.sub, 9)
	var fw: = Dossier.width(Dossier.num_font, p.fig, 15) if p.fig != "" else 0.0
	return 40.0 + maxf(tw, sw) + (22.0 + fw if fw > 0.0 else 0.0) + 16.0




func _floor(vs: Vector2) -> float:
	var y: = HOME_TOP
	var band: = Rect2(vs.x * 0.5 - 300.0, 0.0, 600.0, 260.0)
	if _frontlines():
		y = maxf(y, TOP_BAR.TOP + TOP_BAR.H + UNDER)
		var al = game.campaign.get_node_or_null("CampaignArrivalsLayer")
		if al != null:
			for c in al.get_children():
				if c is Control and (c as Control).visible and c.has_method(&"screen_parts"):
					for r: Rect2 in c.screen_parts():
						if r.intersects(band):
							y = maxf(y, r.end.y + UNDER)
	if command != null and is_instance_valid(command):
		var nc = command.get("_nuke_clock")
		if nc != null and is_instance_valid(nc) and nc.has_method(&"plates") and not (nc.plates() as Array).is_empty():
			y = maxf(y, NukeCountdown.TOP + NukeCountdown.PLATE.y + UNDER)
	var intel = game.get_node_or_null("PrisonerIntel") if game != null and is_instance_valid(game) else null
	if intel != null and not (intel.get("_banner") as Dictionary).is_empty():
		var top: float = PrisonerIntel.TOP_CAMPAIGN if _frontlines() else PrisonerIntel.TOP
		y = maxf(y, top + PrisonerIntel.BANNER_H + UNDER)


	for hud: Node in _top_huds():
		for c in hud.find_children("*", "Control", true, false):
			var cc: = c as Control
			if cc == null or not cc.is_visible_in_tree() or cc.size.x < 2.0:
				continue
			var cl: = cc.get_canvas_layer_node()
			if cl != null and not cl.visible:
				continue
			var r: = ScreenFit.screen_rect(cc)


			if r.intersects(band) and r.size.y <= 160.0 and r.size.x < vs.x * 0.9:
				y = maxf(y, r.end.y + UNDER)
	return y




func _top_huds() -> Array:
	var out: Array = []
	if game == null or not is_instance_valid(game):
		return out
	var sv = game.get("survival")
	if sv != null and is_instance_valid(sv) and sv.get("hud") != null and is_instance_valid(sv.get("hud")):
		out.append(sv.get("hud"))
	var hn = game.get("hunt")
	if hn != null and is_instance_valid(hn):
		var df = hn.get("defend")
		if df != null and is_instance_valid(df) and df.get("hud") != null and is_instance_valid(df.get("hud")):
			out.append(df.get("hud"))
	var sb = game.get("sandbox")
	if sb != null and is_instance_valid(sb) and sb.get("pause") != null and is_instance_valid(sb.get("pause")):
		out.append(sb.get("pause"))

	var co = preload("res://scripts/modes/first_battle_gate.gd").coach_of(game)
	if co != null:
		out.append(co)
	return out



func plate_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for key in _order:
		var p: Plate = _plates[key]
		if p.visible:
			out.append(Rect2(p.position, p.size))
	return out



func plates() -> Array:
	var out: Array = []
	for key in _order:
		var p: Plate = _plates[key]
		out.append([int(p.e.kind), p.title, p.sub, p.fig])
	return out


func _look(p: Plate) -> void :
	var at: Vector3 = p.e.get("at", Vector3.INF)
	var s = p.e.get("subj")

	if s != null and is_instance_valid(s) and (s is Fob or s is Facility or s is Vehicle)\
	and int(p.e.kind) != HIGH_COMMAND.Kind.SCUD:
		at = (s as Node3D).global_position
	if game != null and at != Vector3.INF and game.has_method(&"look_at_ground"):
		game.look_at_ground(at)


func _put_away(p: Plate) -> void :
	_retire(p.key, _t)




func _draw_plate(c: Plate) -> void :
	var r: = Rect2(Vector2.ZERO, c.size)
	HUD_LOOK.pane(c, r)
	var now: = _t
	var mid: = Vector2(21.0, roundf(r.size.y * 0.5))

	var col: Color = c.e.get("mark", MARK_RED)
	mark(c, mid, now - c.mark_t, c.beeped, col)
	var caps: = Dossier.caps_font
	var x0: = 40.0
	var right: = r.size.x - 15.0
	if c.fig != "":
		Dossier.words(c, Dossier.num_font, Vector2(right, 27.0), c.fig, 15, c.fig_col, true)
		right -= Dossier.width(Dossier.num_font, c.fig, 15) + 14.0
	var room: = right - x0
	if c.sub != "":
		Dossier.words(c, caps, Vector2(x0, 19.5), Dossier.fit(caps, c.title, 11, room), 11, Dossier.INK)
		Dossier.words(c, caps, Vector2(x0, 32.5), Dossier.fit(caps, c.sub, 9, room), 9, Dossier.MUTE)
	else:
		Dossier.words(c, caps, Vector2(x0, 26.0), Dossier.fit(caps, c.title, 11, room), 11, Dossier.INK)

	var y: = r.size.y - 5.5
	var lx1: = r.size.x - 15.0
	c.draw_line(Vector2(x0, y), Vector2(lx1, y), Color(1, 1, 1, 0.07), 1.0)
	if c.frac > 0.0:
		c.draw_line(Vector2(x0, y), Vector2(lerpf(x0, lx1, c.frac), y), Color(col if int(c.e.get("kind", 0)) == LESSON else Dossier.BAD, 0.72), 1.5, true)







static func mark(c: CanvasItem, at: Vector2, t: float, beats: bool, col: = MARK_RED) -> void :
	var glow: = 0.0
	if beats:
		for b in BEATS:
			var u: = (t - float(b)) / PULSE
			if u >= 0.0 and u <= 1.0:
				glow = maxf(glow, sin(PI * u))
	c.draw_circle(at, 9.5 + 2.2 * glow, Color(col, 0.12 + 0.2 * glow), true, -1.0, true)
	if t >= 0.0 and t < 0.6:
		var k: = t / 0.6
		c.draw_arc(at, 9.5 + 9.0 * (1.0 - pow(1.0 - k, 3.0)), 0.0, TAU, 48, Color(col, 0.38 * (1.0 - k) * (1.0 - k)), 
			1.0, true)
	var ink: = col.lerp(Color(1.0, 0.8, 0.76), 0.45 * glow)
	var w: = 2.6
	var top: = at + Vector2(0.0, -6.6)
	var foot: = at + Vector2(0.0, 2.2)
	var d: = clampf(t / 0.12, 0.0, 1.0)
	var end: = top.lerp(foot, 1.0 - (1.0 - d) * (1.0 - d))
	c.draw_line(top, end, ink, w, true)
	c.draw_circle(top, w * 0.5, ink, true, -1.0, true)
	c.draw_circle(end, w * 0.5, ink, true, -1.0, true)
	if t >= 0.1:
		var u2: = clampf((t - 0.1) / 0.16, 0.0, 1.0) - 1.0

		var s: = 1.0 + 2.70158 * u2 * u2 * u2 + 1.70158 * u2 * u2
		c.draw_circle(at + Vector2(0.0, 6.4), 1.75 * maxf(s, 0.0), ink, true, -1.0, true)
