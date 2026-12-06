class_name SandboxMind
extends CanvasLayer





















































static var enabled: = not UserArgs.args.has("--nosandboxmind")

const KEY_PANEL: = KEY_K
const PANEL_W: = 344.0
const PAD: = 16.0
const ROW_H: = 27.0

const TABS_Y: = 70.0
const SCOPE_Y: = 102.0
const DIALS_Y: = 130.0

const VIEW_H: = 30.0
const LIVE_H: = 168.0
const TOP_DEPLOY: = 84.0
const TOP_FIGHT: = 292.0

const RING: = 900

const LIVE_EVERY: = 0.25
const ENDLESS_EVERY: = 1.0

enum Scope{HELD, BLUE, RED, ALL}
const SCOPE_WORD: = ["HELD", "BLUE", "RED", "ALL"]
enum Tab{MINDS, CHEATS, VIEW, SQUADS}
const TAB_WORD: = ["MINDS", "CHEATS", "VIEW", "SQUADS"]

const TESTS: = [
	["ai", "AI", "OFF: they stand still and never fire back -- a target"], 
	["guard", "INVINCIBLE", "nothing takes anything off them"], 
	["heal", "HEAL FULLY", "health, the limp and the wounds; a man down brought round"], 
	["repair", "REPAIR FULLY", "health, tracks, tyres, every crew seat, the fire out"], 
	["full", "FULL AMMO", "everything his class carries"], 
	["endless", "ENDLESS AMMO", "topped up every second"], 
]

const VIEWS: = [
	["sight", "SIGHT AND RANGE", ["OFF", "HELD", "ALL"], "the arc a man sees along and how far, and what his weapons reach"], 
	["paths", "PATHS", ["OFF", "HELD", "ALL"], "the route each is walking or driving, and where it was sent"], 
	["aims", "TARGETS", ["OFF", "HELD", "ALL"], "a line from each to whoever he is shooting at"], 
	["plans", "AI PLANS", ["OFF", "ON"], "each squad to the point its job sends it, in its job's colour"], 
	["fog", "FOG OF WAR", ["OFF", "BLUE", "RED", "BLUE BLACK", "RED BLACK"], 
		"the enemy drawn only while that side has eyes on him; BLACK: the map black until that side has looked"], 
	["tape", "MEASURE", [], "press on the ground and drag; ESC or a right-click puts it away"], 
]


const DIALS: = [
	{"id": "think", "label": "THINKING SPEED", "lo": 0.25, "hi": 4.0, "log": true}, 
	{"id": "reaction", "label": "REACTION", "lo": 0.05, "hi": 1.5}, 
	{"id": "aggression", "label": "AGGRESSION", "lo": 0.0, "hi": 1.5}, 
	{"id": "discipline", "label": "FIRE DISCIPLINE", "lo": 0.0, "hi": 1.5}, 
	{"id": "patience", "label": "PATIENCE", "lo": 0.3, "hi": 2.5}, 
	{"id": "sight", "label": "SIGHT", "lo": 15.0, "hi": 220.0}, 
	{"id": "accuracy", "label": "ACCURACY", "lo": 0.0, "hi": 1.0}, 
	{"id": "rof", "label": "FIRE RATE", "lo": 0.4, "hi": 2.5, "log": true}, 
	{"id": "speed", "label": "MOVE SPEED", "lo": 0.5, "hi": 1.6}, 
]

const SPREAD_WORST: = 2.2
const SPREAD_BEST: = 0.15

var sb: Sandbox = null
var game: Game = null
var scope: = Scope.HELD
var tab: = Tab.MINDS

var squads_side: = -1
var open: = false
var _panel: _Panel = null
var _card: _Card = null


var _tuck: SandboxCardTuck = null
var _chip_ai: _Chip = null
var _chip_units: _Chip = null

var _chip_build: _Chip = null
var _chip_side: _Chip = null
var _frames: = PackedFloat32Array()
var _fi: = 0
var _live_t: = 0.0
var _endless_t: = 0.0

var live: = {}

static var _base: = {}

var standing: Array = [{}, {}]


func setup(s: Sandbox) -> void :
	sb = s
	game = s.game
	name = "SandboxMind"
	layer = 21
	_frames.resize(RING)
	_frames.fill(0.0)
	var root: = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chip_ai = _Chip.new()
	_chip_ai.word = "AI PANEL"
	_chip_ai.key = "K"
	_chip_ai.pressed.connect(toggle)
	root.add_child(_chip_ai)
	_chip_units = _Chip.new()
	_chip_units.word = "UNITS"
	_chip_units.key = "U"
	_chip_units.pressed.connect( func() -> void : sb.show_tray( not sb.tray_shown()))
	root.add_child(_chip_units)
	_chip_build = _Chip.new()
	_chip_build.word = "BUILD"
	_chip_build.key = "B"
	_chip_build.pressed.connect( func() -> void :
		if sb.build != null:
			sb.build.show_panel( not sb.build.panel_shown()))
	root.add_child(_chip_build)

	_chip_side = _Chip.new()
	_chip_side.word = "COMMAND BLUE"
	_chip_side.pressed.connect( func() -> void :
		if sb.orders != null:
			sb.orders.switch()
		_place())
	root.add_child(_chip_side)
	_panel = _Panel.new()
	_panel.mind = self
	_panel.visible = false
	root.add_child(_panel)
	_card = _Card.new()
	_card.mind = self
	_card.visible = false
	root.add_child(_card)
	if SandboxCardTuck.enabled:
		_tuck = SandboxCardTuck.new()
		_tuck.visible = false
		_tuck.flipped.connect(_card.refresh)
		root.add_child(_tuck)
	_place()




func used_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for p: Control in [_card, _panel]:
		if p != null and is_instance_valid(p) and p.is_visible_in_tree() and p.size.x > 2.0 and p.size.y > 2.0:
			out.append(p.get_global_rect())
	return out




func row_end() -> float:
	var x: = PauseMenu.ICON_INSET + PauseMenu.ICON_W + Tutorial.ICON_GAP
	for c: _Chip in [_chip_ai, _chip_units, _chip_build, _chip_side]:
		if c != null and is_instance_valid(c) and c.visible:
			x = maxf(x, c.position.x + c.size.x + Tutorial.ICON_GAP)
	return x


func toggle() -> void :
	open = not open
	_panel.visible = open
	if open:
		var vp: = get_viewport()
		if vp != null:
			RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
		_read_live()
	_place()
	_panel.queue_redraw()


func _place() -> void :





	var x: = PauseMenu.ICON_INSET + PauseMenu.ICON_W + Tutorial.ICON_GAP
	var cl = game.command if game != null else null
	if cl != null and is_instance_valid(cl):
		var row: Array = []
		var gd = cl.get("_guide")
		if gd != null and is_instance_valid(gd):
			row.append(gd.get("chip"))
			row.append(gd.get("keys_chip"))
		var tut = cl.get("_tutorial")
		if tut != null and is_instance_valid(tut):
			row.append(tut.get("_button"))
		for b in row:
			if b is Control and is_instance_valid(b) and (b as Control).is_visible_in_tree():
				x = maxf(x, (b as Control).global_position.x + (b as Control).size.x + Tutorial.ICON_GAP)



	var own_place: = not TopRow.on
	if own_place:
		_chip_ai.position = Vector2(x, PauseMenu.ICON_INSET)
	_chip_ai.size = _chip_ai.measure()
	if own_place:
		_chip_units.position = Vector2(_chip_ai.position.x + _chip_ai.size.x + Tutorial.ICON_GAP, PauseMenu.ICON_INSET)
	_chip_units.size = _chip_units.measure()
	_chip_units.visible = sb != null and sb.fighting() and ( not Net.puppet() or sb.joiner_hands())

	if own_place:
		_chip_build.position = Vector2(_chip_units.position.x + (_chip_units.size.x + Tutorial.ICON_GAP
			if _chip_units.visible else 0.0), PauseMenu.ICON_INSET)
	_chip_build.size = _chip_build.measure()
	_chip_build.visible = sb != null and sb.build != null and sb.build.can_build()
	var last: _Chip = _chip_build if _chip_build.visible else _chip_units


	_chip_ai.visible = not Net.puppet()

	var can_cmd: bool = sb != null and sb.orders != null and sb.orders.can_switch()
	_chip_side.visible = can_cmd
	if can_cmd:
		var t: int = sb.orders.side()
		_chip_side.word = "COMMAND " + String(Game.TEAM_NAME[t % Game.TEAM_NAME.size()])
		_chip_side.tint = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]
		if own_place:
			_chip_side.position = Vector2(last.position.x + (last.size.x + Tutorial.ICON_GAP
				if last.visible else 0.0), PauseMenu.ICON_INSET)
		_chip_side.size = _chip_side.measure()
		_chip_side.queue_redraw()
	if not own_place:
		TopRow.join(_chip_ai, TopRow.SANDBOX)
		TopRow.join(_chip_units, TopRow.SANDBOX + 1)
		TopRow.join(_chip_build, TopRow.SANDBOX + 2)
		TopRow.join(_chip_side, TopRow.SANDBOX + 3)

	if sb != null and sb._tray != null and is_instance_valid(sb._tray):
		sb._tray.position.y = sb._tray._top()
	_chip_ai.lit = open
	_chip_units.lit = sb != null and sb.tray_shown()
	_chip_build.lit = sb != null and sb.build != null and sb.build.panel_shown()
	var w: = 1600.0
	var h: = 900.0
	var vp: = get_viewport()
	if vp != null:
		w = vp.get_visible_rect().size.x
		h = vp.get_visible_rect().size.y
	_panel.size = Vector2(PANEL_W, _panel.height())

	var top: float = TOP_FIGHT if sb != null and sb.fighting() else TOP_DEPLOY
	top = maxf(minf(top, h - 12.0 - _panel.size.y), 12.0)
	_panel.position = Vector2(w - 24.0 - PANEL_W, top)


func _input(e: InputEvent) -> void :
	if not (e is InputEventKey) or not e.pressed or e.echo or game == null or bool(game.get("_noinput")):
		return
	var k: = e as InputEventKey
	if k.shift_pressed or k.ctrl_pressed or k.alt_pressed or k.meta_pressed:
		return
	var focus: = get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit or ChatBox.typing or PlayLog.typing:
		return
	if sb.note != null and sb.note.is_open():
		return
	if k.keycode == KEY_PANEL and not Net.puppet():
		toggle()
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_U and sb.fighting():
		sb.show_tray( not sb.tray_shown())
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void :
	if game == null or sb == null:
		return
	var ui = game.hud.get("ui_on") if game.hud != null else true
	visible = ui != false
	_frames[_fi] = delta * 1000.0
	_fi = (_fi + 1) % RING
	_live_t -= delta
	if _live_t <= 0.0:
		_live_t = LIVE_EVERY
		_place()
		if open:
			_read_live()
			_panel.queue_redraw()
		_card.refresh()
	_endless_t -= delta
	if _endless_t <= 0.0:
		_endless_t = ENDLESS_EVERY
		_top_up_endless()

		SandboxTest.reassert(game)

		_keep_dials()





func scope_men() -> Array:
	var out: Array = []
	if scope == Scope.HELD:
		for u in held():
			if u is Soldier:
				out.append(u)
		return out
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.brain == null or not is_instance_valid(s.brain):
			continue
		if scope == Scope.ALL or (scope == Scope.BLUE and s.team == 0) or (scope == Scope.RED and s.team == 1):
			out.append(s)
	return out



func held() -> Array:
	var out: Array = []
	if sb.fighting():
		var cl = game.command
		if cl != null and is_instance_valid(cl):
			for b in cl.selected_men:
				if b != null and is_instance_valid(b) and b.body != null and is_instance_valid(b.body)\
				and not b.body.dead:
					out.append(b.body)
			for v in cl.selected_vehicles:
				if is_instance_valid(v) and not v.dead:
					out.append(v)
	else:
		for u in sb.selected:
			if is_instance_valid(u) and not bool(u.get("dead")):
				out.append(u)
	return out




static func base_of(kind: int) -> SoldierClass:
	if not _base.has(kind):
		_base[kind] = SoldierClass.make(kind)
	return _base[kind]



static func value_of(s: Soldier, id: String) -> float:
	var b = s.brain
	match id:
		"think":
			return float(b.mind_rate)
		"reaction":
			return float(b.reaction)
		"aggression":
			return float(b.aggression)
		"discipline":
			return float(b.discipline)
		"patience":
			return float(b.patience)
		"sight":
			return s.cls.sight_range
		"accuracy":
			return clampf(inverse_lerp(SPREAD_WORST, SPREAD_BEST, s.aim_spread), 0.0, 1.0)
		"rof":
			return base_of(s.cls.kind).fire_interval / maxf(s.cls.fire_interval, 0.005)
		"speed":
			return s.cls.move_scale / maxf(base_of(s.cls.kind).move_scale, 0.05)
	return 0.0



static func set_on(s: Soldier, id: String, v: float) -> void :
	var b = s.brain
	if not s.has_meta(&"sandbox_was"):
		s.set_meta(&"sandbox_was", {"think": b.mind_rate, "reaction": b.reaction, 
			"aggression": b.aggression, "discipline": b.discipline, "patience": b.patience, 
			"sight": s.cls.sight_range, "spread": s.aim_spread, "interval": s.cls.fire_interval, 
			"move": s.cls.move_scale})
	match id:
		"think":
			b.mind_rate = v
		"reaction":
			b.reaction = v
		"aggression":
			b.aggression = v
		"discipline":
			b.discipline = v
		"patience":
			b.patience = v
		"sight":
			s.cls.sight_range = v
		"accuracy":
			s.aim_spread = lerpf(SPREAD_WORST, SPREAD_BEST, clampf(v, 0.0, 1.0))
		"rof":
			s.cls.fire_interval = base_of(s.cls.kind).fire_interval / maxf(v, 0.05)
		"speed":
			s.cls.move_scale = base_of(s.cls.kind).move_scale * v

	var kept: Dictionary = s.get_meta(&"sandbox_set") if s.has_meta(&"sandbox_set") else {}
	kept[id] = v
	s.set_meta(&"sandbox_set", kept)




func _keep_dials() -> void :
	if game == null:
		return
	var sides: bool = not (standing[0] as Dictionary).is_empty() or not (standing[1] as Dictionary).is_empty()
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.brain == null or not is_instance_valid(s.brain):
			continue
		var kept: Dictionary = s.get_meta(&"sandbox_set") if s.has_meta(&"sandbox_set") else {}
		if sides and s.team >= 0 and s.team < 2:
			var side: Dictionary = standing[s.team]
			for id in side:
				if not kept.has(id):
					set_on(s, String(id), float(side[id]))
					kept = s.get_meta(&"sandbox_set")
		for id in kept:
			var want: = float(kept[id])
			if absf(value_of(s, String(id)) - want) > 0.0005 * maxf(absf(want), 1.0):
				set_on(s, String(id), want)


static func reset_one(s: Soldier) -> void :
	if not s.has_meta(&"sandbox_was"):
		return
	var w: Dictionary = s.get_meta(&"sandbox_was")
	var b = s.brain
	b.mind_rate = float(w.think)
	b.reaction = float(w.reaction)
	b.aggression = float(w.aggression)
	b.discipline = float(w.discipline)
	b.patience = float(w.patience)
	s.cls.sight_range = float(w.sight)
	s.aim_spread = float(w.spread)
	s.cls.fire_interval = float(w.interval)
	s.cls.move_scale = float(w.move)
	s.remove_meta(&"sandbox_was")
	s.remove_meta(&"sandbox_set")



func mean(d: Dictionary) -> float:
	var men: = scope_men()
	if men.is_empty():
		return -1.0
	var sum: = 0.0
	for s in men:
		sum += value_of(s, String(d.id))
	return sum / float(men.size())


func set_dial(d: Dictionary, v: float) -> void :
	for s in scope_men():
		set_on(s, String(d.id), v)

	for t in _scope_teams():
		(standing[t] as Dictionary)[String(d.id)] = v
	_panel.queue_redraw()


func reset_scope() -> void :
	for s in scope_men():
		reset_one(s)
	for t in _scope_teams():
		(standing[t] as Dictionary).clear()
	_panel.queue_redraw()



func _scope_teams() -> Array:
	match scope:
		Scope.BLUE:
			return [0]
		Scope.RED:
			return [1]
		Scope.ALL:
			return [0, 1]
	return []



func rank() -> Array:
	var counts: = {}
	var named: = ""
	for s in scope_men():
		if s.record == null:
			continue
		counts[s.record.grade] = int(counts.get(s.record.grade, 0)) + 1
		if named == "":
			named = s.record.title(false)
	var best: = -1
	var n: = 0
	for g in counts:
		if int(counts[g]) > n:
			n = int(counts[g])
			best = int(g)
	return [best, named]




func step_rank(by: int) -> void :
	var book = Veterancy.book(game)
	for s in scope_men():
		if s.record == null:
			continue
		var g: = clampi(s.record.grade + by, 0, Veterancy.GRADES - 1)
		if g == s.record.grade:
			continue
		s.record.grade = g
		Veterancy.apply(s, s.brain)
		if book != null:
			book.dirty[s.record.id] = s


		if s.has_meta(&"sandbox_was"):
			var w: Dictionary = s.get_meta(&"sandbox_was")
			var b = s.brain
			w.reaction = b.reaction
			w.aggression = b.aggression
			w.discipline = b.discipline
			w.patience = b.patience
			w.sight = s.cls.sight_range
			w.spread = s.aim_spread
	_panel.queue_redraw()





func card_step(what: String, by: int) -> void :
	for u in held():
		if u is Soldier:
			var s: = u as Soldier
			match what:
				"mags":
					s.spare_mags = maxi(s.spare_mags + by, 0)
				"nades":
					s.grenades = maxi(s.grenades + by, 0)
				"rockets":
					s.rockets = maxi(s.rockets + by, 0)
				"hp":
					if not s.downed:
						s.hp = clampf(s.hp + 25.0 * by, 1.0, Soldier.MAX_HP)


						if by > 0 and s.hp >= Soldier.MAX_HP - 0.01:
							SandboxTest.heal(s)
		elif u is Vehicle and what == "hp":
			var v: = u as Vehicle
			v.hp = clampf(v.hp + v.max_hp() * 0.25 * by, 1.0, v.max_hp())

			if by > 0 and v.hp >= v.max_hp() - 0.01:
				SandboxTest.repair(game, v)
	_card.refresh()




func card_full() -> void :
	for u in held():
		if u is Soldier:
			_fill(u as Soldier)
		elif u is Vehicle:
			SandboxTest.repair(game, u as Vehicle)
	_card.refresh()



func card_test(id: String) -> void :
	test_do(id, held())



func card_give_back() -> void :
	if sb.orders == null:
		return
	var squads: Array = []
	var hulls: Array = []
	for u in held():
		if u is Soldier and (u as Soldier).brain != null and (u as Soldier).brain.squad != null:
			if not squads.has((u as Soldier).brain.squad):
				squads.append((u as Soldier).brain.squad)
		elif u is Vehicle:
			hulls.append(u)
	sb.orders.give_back([squads, hulls])
	_card.refresh()



func held_in_hand() -> bool:
	if sb.orders == null:
		return false
	for u in held():
		if u is Vehicle and sb.orders.in_hand(u):
			return true
		if u is Soldier and (u as Soldier).brain != null and sb.orders.in_hand((u as Soldier).brain.squad):
			return true
	return false


static func _fill(s: Soldier) -> void :
	s.spare_mags = maxi(s.spare_mags, s.cls.mags)
	s.ammo = maxi(s.ammo, s.cls.mag_size)
	s.grenades = maxi(s.grenades, s.cls.grenades)
	s.kit_nades = maxi(s.kit_nades, s.cls.kit_extra())
	s.rockets = maxi(s.rockets, s.cls.rockets)

	if endless_guns_on and s.mortar_team != null and is_instance_valid(s.mortar_team)\
	and s.mortar_team.has_method("sandbox_fill"):
		s.mortar_team.sandbox_fill()





func card_endless() -> void :
	var units: = held().filter( func(u): return u is Soldier or (u is Vehicle and endless_hulls_on))
	var all_on: = not units.is_empty()
	for u in units:
		all_on = all_on and u.has_meta(&"sandbox_endless")
	for u in units:
		if all_on:
			u.remove_meta(&"sandbox_endless")
		else:
			u.set_meta(&"sandbox_endless", true)
			if u is Soldier:
				_fill(u)
			else:
				_fill_hull(u)
	_card.refresh()



static var endless_hulls_on: = not UserArgs.args.has("--oldendlessmen")






static var endless_guns_on: = not UserArgs.args.has("--oldendlessguns")


func _top_up_endless() -> void :
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.has_meta(&"sandbox_endless"):
			_fill(s)
	if endless_hulls_on:
		for v in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.has_meta(&"sandbox_endless"):
				_fill_hull(v)




static func _fill_hull(v) -> void :
	var ha = v.get("hull_ammo")
	if ha != null:
		ha.shells = ha.shells_max
		ha.stow = ha.stow_max
		ha.tows = ha.tows_max
	if v.get("_mg_cap") != null:
		v._mg_belt = int(v._mg_cap)

	if endless_guns_on:
		for part in [v.get("launcher"), v.get("aad")]:
			if part != null and is_instance_valid(part) and part.has_method("sandbox_fill"):
				part.sandbox_fill()





func scope_hulls() -> Array:
	if scope == Scope.HELD:
		return held().filter( func(u): return u is Vehicle)
	var out: Array = []
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and (scope == Scope.ALL or v.team == int(scope) - 1):
			out.append(v)
	return out



static func test_word(id: String, units: Array) -> String:
	var men: Array = units.filter( func(u): return u is Soldier)
	var hulls: Array = units.filter( func(u): return u is Vehicle)
	match id:
		"ai", "guard":
			if units.is_empty():
				return "-"
			var n: = 0
			for u in units:
				if (id == "ai" and not SandboxTest.ai_off(u)) or (id == "guard" and SandboxTest.on and SandboxTest.guarded(u)):
					n += 1
			return "ON" if n == units.size() else ("OFF" if n == 0 else "SOME")
		"endless":
			var both: Array = men + (hulls if endless_hulls_on else [])
			if both.is_empty():
				return "-"
			var n: = 0
			for u in both:
				if u.has_meta(&"sandbox_endless"):
					n += 1
			return "ON" if n == both.size() else ("OFF" if n == 0 else "SOME")
		"heal":
			var n: = 0
			for s in men:
				if s.downed or s.hp < Soldier.MAX_HP - 0.5 or s.hit_limp > 0.0 or s.limp_w > 0.01:
					n += 1
			return ("%d HURT" % n) if n > 0 else ("NONE HURT" if not men.is_empty() else "-")
		"repair":
			var n: = 0
			for v in hulls:
				if v.hp < v.max_hp() - 0.5 or v.gear_damaged() or (v.crew != null and v.crew.status() != ""):
					n += 1
			return ("%d DAMAGED" % n) if n > 0 else ("NONE DAMAGED" if not hulls.is_empty() else "-")
	return ""




func test_do(id: String, units: Array) -> void :
	var men: Array = units.filter( func(u): return u is Soldier)
	var hulls: Array = units.filter( func(u): return u is Vehicle)
	match id:
		"ai":
			var turn_on: = test_word("ai", units) == "OFF"
			for u in units:
				SandboxTest.set_ai(game, u, turn_on)
		"guard":
			var turn_on: = test_word("guard", units) != "ON"
			for u in units:
				SandboxTest.set_guard(u, turn_on)
		"heal":
			for s in men:
				SandboxTest.heal(s)
		"repair":
			for v in hulls:
				SandboxTest.repair(game, v)
		"full":
			for s in men:
				_fill(s)
		"endless":
			var turn_on: = test_word("endless", units) != "ON"
			for s in men:
				if turn_on:
					s.set_meta(&"sandbox_endless", true)
					_fill(s)
				elif s.has_meta(&"sandbox_endless"):
					s.remove_meta(&"sandbox_endless")
			if endless_hulls_on:
				for v in hulls:
					if turn_on:
						v.set_meta(&"sandbox_endless", true)
						_fill_hull(v)
					elif v.has_meta(&"sandbox_endless"):
						v.remove_meta(&"sandbox_endless")
	_card.refresh()
	_panel.queue_redraw()



func test_units() -> Array:
	return scope_men() + scope_hulls()



func squads_team() -> int:
	if squads_side >= 0:
		return squads_side
	for u in held():
		return int(u.team)
	return 1 if game.player_team == 0 else 0




func _read_live() -> void :
	var sorted: = _frames.duplicate()
	sorted.sort()
	var n: = sorted.size()
	var p50: float = sorted[n / 2]
	var p99: float = sorted[mini(n - 1, int(n * 0.99))]
	var vp: = get_viewport()
	var rid: = vp.get_viewport_rid()
	var men: = 0
	var thinking: = 0
	var quiet: = 0
	var held_n: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		men += 1
		if s.brain == null or not is_instance_valid(s.brain):
			continue
		if s.brain.suspended:
			held_n += 1
		elif s.lod_stride > 1:
			quiet += 1
		else:
			thinking += 1
	var hulls: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead:
			hulls += 1
	live = {"fps": Engine.get_frames_per_second(), "p50": p50, "p99": p99, 
		"cpu": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 
		"phys": FramePacer.physics_ms(), 
		"gpu": RenderThread.render_time_gpu(rid), 
		"draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), 
		"men": men, "thinking": thinking, "quiet": quiet, "held": held_n, "hulls": hulls}



func frames_in_order() -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(RING)
	for i in RING:
		out[i] = _frames[(_fi + i) % RING]
	return out



static func summary(g: Node) -> Dictionary:
	var changed: = 0
	var endless: = 0
	for s in g.soldiers:
		if is_instance_valid(s) and not s.dead:
			if s.has_meta(&"sandbox_was"):
				changed += 1
			if s.has_meta(&"sandbox_endless"):
				endless += 1
	return {"men_changed": changed, "endless_ammo": endless}





class _Chip:
	extends Button

	var word: = ""
	var key: = ""
	var lit: = false

	var tint: = Color(0.0, 0.0, 0.0, 0.0)

	func _init() -> void :
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func measure() -> Vector2:
		Dossier.type()
		return Vector2(roundf(Dossier.width(Dossier.caps_font, word, 9) + Dossier.width(Dossier.caps_font, key, 9)
			+ (34.0 if key != "" else 22.0)), 24.0)

	func _draw() -> void :
		var hot: = is_hovered()
		Dossier.tab_glass(self, Rect2(Vector2.ZERO, size), lit or hot)
		if lit:
			draw_rect(Rect2(0.0, 0.0, size.x - 7.0, 1.0), Color(MenuStyle.ACCENT, 0.9))
		elif tint.a > 0.0:
			draw_rect(Rect2(0.0, 0.0, size.x - 7.0, 1.0), Color(tint, 0.9))
		var ink: Color = Dossier.INK if lit or hot else Dossier.DIM
		var w: = Dossier.words(self, Dossier.caps_font, Vector2(10.0, 16.0), word, 9, ink)
		if key != "":
			Dossier.words(self, Dossier.caps_font, Vector2(10.0 + w + 10.0, 16.0), key, 9, Dossier.MUTE)



class _Panel:
	extends Control

	var mind: SandboxMind = null
	var _hot: = ""
	var _drag: = -1
	var _rects: = {}



	var _info: = {}
	var _who_word: = ""
	var _phase_word: = ""

	var _squads_h: = 420.0
	var _row_squads: Array = []

	static var _title: Font = null
	static var _tab: Font = null

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void :
		Dossier.type()
		if _title == null:
			_title = MenuStyle.font(680, 14, 2.0)
			_tab = MenuStyle.font(640, 12, 1.6)

	func height() -> float:
		match mind.tab if mind != null else SandboxMind.Tab.MINDS:
			SandboxMind.Tab.MINDS:
				return SandboxMind.DIALS_Y + SandboxMind.DIALS.size() * SandboxMind.ROW_H + 60.0 + SandboxMind.LIVE_H
			SandboxMind.Tab.CHEATS:
				return SandboxMind.DIALS_Y + SandboxMind.TESTS.size() * SandboxMind.ROW_H + 40.0 + SandboxMind.LIVE_H
			SandboxMind.Tab.VIEW:
				return SandboxMind.TABS_Y + 30.0 + SandboxMind.VIEWS.size() * SandboxMind.VIEW_H + 40.0\
				+ SandboxMind.LIVE_H
		return _squads_h

	func _track(i: int) -> Rect2:
		var y: = SandboxMind.DIALS_Y + i * SandboxMind.ROW_H
		return Rect2(SandboxMind.PAD, y + 15.0, size.x - SandboxMind.PAD * 2.0, 10.0)

	static func _t(d: Dictionary, v: float) -> float:
		var lo: = float(d.lo)
		var hi: = float(d.hi)
		if bool(d.get("log", false)):
			return clampf(log(maxf(v, lo) / lo) / log(hi / lo), 0.0, 1.0)
		return clampf(inverse_lerp(lo, hi, v), 0.0, 1.0)

	static func _v(d: Dictionary, t: float) -> float:
		var lo: = float(d.lo)
		var hi: = float(d.hi)
		if bool(d.get("log", false)):
			return lo * pow(hi / lo, clampf(t, 0.0, 1.0))
		return lerpf(lo, hi, clampf(t, 0.0, 1.0))

	static func _say(d: Dictionary, v: float) -> String:
		match String(d.id):
			"think", "rof", "speed":
				return "×%.2f" % v
			"reaction":
				return "%.2f s" % v
			"sight":
				return "%d M" % roundi(v)
			"accuracy":
				return "%d%%" % roundi(v * 100.0)
		return "%.2f" % v

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var p: = (e as InputEventMouseMotion).position
			if _drag >= 0:
				_slide(_drag, p.x)
				return
			var h: = _at(p)
			if h != _hot:
				_hot = h
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" else Control.CURSOR_ARROW
				queue_redraw()
			return
		if not (e is InputEventMouseButton):
			return
		var mb: = e as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			accept_event()
			return
		if not mb.pressed:
			_drag = -1
			accept_event()
			return
		var at: = _at(mb.position)
		if at.begins_with("dial"):
			_drag = int(at.substr(4))
			_slide(_drag, mb.position.x)
		elif at.begins_with("tab"):
			mind.tab = int(at.substr(3))
			mind._place()
		elif at.begins_with("scope"):
			mind.scope = int(at.substr(5))
		elif at == "rank-":
			mind.step_rank(-1)
		elif at == "rank+":
			mind.step_rank(1)
		elif at == "reset":
			mind.reset_scope()
		elif at == "close":
			mind.toggle()
		elif at.begins_with("t_"):
			mind.test_do(at.substr(2), mind.test_units())
		elif at.begins_with("v_"):
			_view_pick(at.substr(2))
		elif at.begins_with("s_side"):
			mind.squads_side = int(at.substr(6))
		elif at.begins_with("s_row"):
			var i: = int(at.substr(5))
			if i >= 0 and i < _row_squads.size() and is_instance_valid(_row_squads[i]):
				mind.game.look_at_ground(_row_squads[i].centre())
		elif at == "s_back":
			if mind.sb.orders != null:
				mind.sb.orders.give_all_back()
		queue_redraw()
		accept_event()


	func _view_pick(what: String) -> void :
		var view: SandboxView = mind.sb.view
		if view == null:
			return
		var parts: = what.split(":")
		var k: = int(parts[1]) if parts.size() > 1 else 0
		match parts[0]:
			"sight":
				view.sight = k
			"paths":
				view.paths = k
			"aims":
				view.aims = k
			"plans":
				view.plans = k == 1
			"fog":
				view.set_fog(k - 1)
			"tape":
				view.arm_tape( not view.measuring)
		view.rebuild()

	func _slide(i: int, x: float) -> void :
		var r: = _track(i)
		var d: Dictionary = SandboxMind.DIALS[i]
		mind.set_dial(d, _v(d, (x - r.position.x) / maxf(r.size.x, 1.0)))

	func _at(p: Vector2) -> String:
		for k in _rects:
			if (_rects[k] as Rect2).has_point(p):
				return String(k)
		if mind != null and mind.tab == SandboxMind.Tab.MINDS:
			for i in SandboxMind.DIALS.size():
				if _track(i).grow_individual(0.0, 12.0, 0.0, 6.0).has_point(p):
					return "dial%d" % i
		return ""

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and _hot != "":
			_hot = ""
			queue_redraw()

	func _draw() -> void :
		if mind == null or mind.game == null:
			return
		_rects.clear()
		_info.clear()
		var pad: = SandboxMind.PAD
		Dossier.glass(self, Rect2(Vector2.ZERO, size))
		Dossier.words(self, Dossier.caps_font, Vector2(pad, 22.0), "SANDBOX", 9, Dossier.MUTE)
		Dossier.words(self, _title, Vector2(pad, 42.0), "AI PANEL", 14, Dossier.INK)
		var cx: = size.x - pad
		Dossier.words(self, Dossier.caps_font, Vector2(cx - 18.0, 40.0), "K", 9, Dossier.FAINT, true)
		var close: = Rect2(cx - 12.0, 28.0, 14.0, 14.0)
		_rects["close"] = close.grow(6.0)
		var ci: Color = Dossier.INK if _hot == "close" else Dossier.MUTE
		draw_line(close.position, close.end, ci, 1.3, true)
		draw_line(Vector2(close.end.x, close.position.y), Vector2(close.position.x, close.end.y), ci, 1.3, true)

		var x: = pad
		var ty: = SandboxMind.TABS_Y
		for k in SandboxMind.TAB_WORD.size():
			var word: = String(SandboxMind.TAB_WORD[k])
			var tw: = Dossier.width(_tab, word, 12)
			var on: bool = mind.tab == k
			var col: Color = Dossier.INK if on else (Dossier.DIM if _hot == "tab%d" % k else Dossier.MUTE)
			Dossier.words(self, _tab, Vector2(x, ty), word, 12, col)
			if on:
				draw_rect(Rect2(x, ty + 6.0, tw, 2.0), MenuStyle.ACCENT)
			_rects["tab%d" % k] = Rect2(x - 6.0, ty - 16.0, tw + 12.0, 28.0)
			x += tw + 20.0
		draw_line(Vector2(pad, ty + 14.5), Vector2(size.x - pad, ty + 14.5), Dossier.HAIR, 1.0)
		match mind.tab:
			SandboxMind.Tab.MINDS:
				_scope_row()
				_draw_live(_draw_minds())
			SandboxMind.Tab.CHEATS:
				_scope_row()
				_draw_live(_draw_test())
			SandboxMind.Tab.VIEW:
				_draw_live(_draw_view())
			_:
				var h: = _draw_squads()
				if absf(h - _squads_h) > 1.0:
					_squads_h = h
					mind._place.call_deferred()


	func _scope_row() -> void :
		var pad: = SandboxMind.PAD
		var y: = SandboxMind.SCOPE_Y
		Dossier.words(self, Dossier.caps_font, Vector2(pad, y), "REACHES", 8, Dossier.FAINT)
		var x: = pad + 62.0
		for k in SandboxMind.SCOPE_WORD.size():
			var word: = String(SandboxMind.SCOPE_WORD[k])
			var tw: = Dossier.width(Dossier.caps_font, word, 10)
			var on: bool = mind.scope == k
			var col: Color = Dossier.INK if on else (Dossier.DIM if _hot == "scope%d" % k else Dossier.MUTE)
			Dossier.words(self, Dossier.caps_font, Vector2(x, y), word, 10, col)
			if on:
				var acc: Color = Game.TEAM_ACCENT[0] if k == SandboxMind.Scope.BLUE\
				else (Game.TEAM_ACCENT[1] if k == SandboxMind.Scope.RED else MenuStyle.ACCENT)
				draw_rect(Rect2(x, y + 5.0, tw, 1.5), acc)
			_rects["scope%d" % k] = Rect2(x - 6.0, y - 14.0, tw + 12.0, 24.0)
			x += tw + 16.0
		var men: = mind.scope_men()
		var hulls: Array = mind.scope_hulls() if mind.tab == SandboxMind.Tab.CHEATS else []
		var who: = ""
		if men.is_empty() and hulls.is_empty():
			who = "HOLD MEN TO REACH THEM" if mind.scope == SandboxMind.Scope.HELD else "NOBODY"
		else:
			who = "%d MEN" % men.size() + ("   %d VEHICLES" % hulls.size() if not hulls.is_empty() else "")
		Dossier.words(self, Dossier.caps_font, Vector2(pad, y + 18.0), who, 9, 
			Dossier.MUTE if not (men.is_empty() and hulls.is_empty()) else Dossier.FAINT)


	func _draw_minds() -> float:
		var pad: = SandboxMind.PAD
		for i in SandboxMind.DIALS.size():
			var d: Dictionary = SandboxMind.DIALS[i]
			var y: = SandboxMind.DIALS_Y + i * SandboxMind.ROW_H
			var v: = mind.mean(d)
			var hot: = _hot == "dial%d" % i or _drag == i
			Dossier.words(self, Dossier.caps_font, Vector2(pad, y + 11.0), String(d.label), 9, 
				Dossier.INK if hot else Dossier.DIM)
			if v >= 0.0:
				Dossier.words(self, Dossier.num_font, Vector2(size.x - pad, y + 12.0), _say(d, v), 12, 
					Dossier.INK, true)
			var r: = _track(i)
			var mid: = r.position.y + r.size.y * 0.5
			draw_rect(Rect2(r.position.x, mid - 1.0, r.size.x, 2.0), Color(1.0, 1.0, 1.0, 0.14))
			if v >= 0.0:
				var t: = _t(d, v)
				draw_rect(Rect2(r.position.x, mid - 1.0, r.size.x * t, 2.0), 
					Color(MenuStyle.ACCENT, 0.9 if hot else 0.6))
				draw_circle(Vector2(r.position.x + r.size.x * t, mid), 5.0 if hot else 4.0, 
					Dossier.INK if hot else Dossier.DIM)

		var ry: = SandboxMind.DIALS_Y + SandboxMind.DIALS.size() * SandboxMind.ROW_H + 6.0
		Dossier.words(self, Dossier.caps_font, Vector2(pad, ry + 14.0), "RANK", 9, Dossier.DIM)
		var rk: Array = mind.rank()
		var rword: = String(rk[1]).to_upper() if int(rk[0]) >= 0 else "-"
		var rx: = size.x - pad
		var plus: = Rect2(rx - 16.0, ry, 16.0, 20.0)
		var minus: = Rect2(rx - 16.0 - 18.0 - Dossier.width(Dossier.caps_font, rword, 10) - 18.0, ry, 16.0, 20.0)
		_rects["rank+"] = plus.grow(4.0)
		_rects["rank-"] = minus.grow(4.0)
		_chev(Vector2(plus.position.x + 6.0, ry + 10.0), 1.0, _hot == "rank+")
		_chev(Vector2(minus.position.x + 10.0, ry + 10.0), -1.0, _hot == "rank-")
		Dossier.words(self, Dossier.caps_font, Vector2(plus.position.x - 12.0, ry + 14.0), rword, 10, 
			Dossier.GOLD if int(rk[0]) > 0 else Dossier.INK, true)
		var rs: = Rect2(pad - 4.0, ry + 26.0, Dossier.width(Dossier.caps_font, "RESET", 9) + 8.0, 22.0)
		_rects["reset"] = rs
		Dossier.words(self, Dossier.caps_font, Vector2(pad, ry + 41.0), "RESET", 9, 
			Dossier.INK if _hot == "reset" else Dossier.MUTE)
		Dossier.words(self, Dossier.body_font, Vector2(pad + 52.0, ry + 41.0), 
			"puts every man reached back as he was dealt", 11, Dossier.FAINT)
		return ry + 56.0


	func _draw_test() -> float:
		var pad: = SandboxMind.PAD
		var units: Array = mind.test_units()
		var note: = ""
		for i in SandboxMind.TESTS.size():
			var row: Array = SandboxMind.TESTS[i]
			var id: = String(row[0])
			var y: = SandboxMind.DIALS_Y + i * SandboxMind.ROW_H
			var r: = Rect2(pad - 6.0, y - 2.0, size.x - pad * 2.0 + 12.0, SandboxMind.ROW_H - 2.0)
			_rects["t_" + id] = r
			var hot: = _hot == "t_" + id
			if hot:
				draw_rect(r, Color(1.0, 1.0, 1.0, 0.05))
				note = String(row[2])
			Dossier.words(self, Dossier.caps_font, Vector2(pad, y + 15.0), String(row[1]), 9, 
				Dossier.INK if hot else Dossier.DIM)
			var word: = SandboxMind.test_word(id, units)
			var col: Color = Dossier.MUTE
			if word == "ON":
				col = Dossier.GOLD
			elif word == "OFF" and id == "ai":
				col = Dossier.WARN
			elif word == "SOME" or word.ends_with("HURT") and not word.begins_with("NONE")\
			or word.ends_with("DAMAGED") and not word.begins_with("NONE"):
				col = Dossier.INK
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - pad, y + 15.0), word, 9, col, true)
		var ny: = SandboxMind.DIALS_Y + SandboxMind.TESTS.size() * SandboxMind.ROW_H + 10.0
		Dossier.words(self, Dossier.body_font, Vector2(pad, ny + 6.0), 
			note if note != "" else "a click turns a switch over every unit reached, or does it", 11, 
			Dossier.FAINT)
		return ny + 22.0


	func _draw_view() -> float:
		var pad: = SandboxMind.PAD
		var view: SandboxView = mind.sb.view
		var note: = ""
		var y0: = SandboxMind.TABS_Y + 30.0
		for i in SandboxMind.VIEWS.size():
			var row: Array = SandboxMind.VIEWS[i]
			var id: = String(row[0])
			var y: = y0 + i * SandboxMind.VIEW_H
			var row_hot: = _hot.begins_with("v_" + id)
			if row_hot:
				note = String(row[3])
			Dossier.words(self, Dossier.caps_font, Vector2(pad, y + 14.0), String(row[1]), 9, 
				Dossier.INK if row_hot else Dossier.DIM)
			if view == null:
				continue
			var choices: Array = row[2]
			if id == "tape":
				var word: = "PUT IT AWAY" if view.measuring else "PICK UP THE TAPE"
				var tw: = Dossier.width(Dossier.caps_font, word, 9)
				var tr: = Rect2(size.x - pad - tw - 8.0, y - 2.0, tw + 16.0, 24.0)
				_rects["v_tape"] = tr
				Dossier.tab_glass(self, Rect2(tr.position.x, tr.position.y + 2.0, tr.size.x, 20.0), 
					view.measuring or _hot == "v_tape")
				Dossier.words(self, Dossier.caps_font, Vector2(size.x - pad - 4.0, y + 14.0), word, 9, 
					Dossier.INK if view.measuring or _hot == "v_tape" else Dossier.DIM, true)
				var tl: = view.tape_length()
				if tl > 0.0:
					Dossier.words(self, Dossier.num_font, Vector2(tr.position.x - 10.0, y + 15.0), 
						"%d M" % roundi(tl) if tl >= 10.0 else "%.1f M" % tl, 12, SandboxView.TAPE_COL, true)
				continue
			var cur: = 0
			match id:
				"sight":
					cur = view.sight
				"paths":
					cur = view.paths
				"aims":
					cur = view.aims
				"plans":
					cur = 1 if view.plans else 0
				"fog":
					cur = view.fog_side + 1
			var xr: = size.x - pad
			for k in range(choices.size() - 1, -1, -1):
				var word: = String(choices[k])
				var tw: = Dossier.width(Dossier.caps_font, word, 9)
				var key: = "v_%s:%d" % [id, k]
				var on: bool = cur == k
				var col: Color = Dossier.INK if on else (Dossier.DIM if _hot == key else Dossier.MUTE)
				Dossier.words(self, Dossier.caps_font, Vector2(xr - tw, y + 14.0), word, 9, col)
				if on and k > 0:
					var acc: Color = MenuStyle.ACCENT
					if id == "fog":
						acc = Game.TEAM_ACCENT[(k - 1) % Game.TEAM_ACCENT.size()]
					draw_rect(Rect2(xr - tw, y + 19.0, tw, 1.5), acc)
				_rects[key] = Rect2(xr - tw - 5.0, y - 2.0, tw + 10.0, 24.0)
				xr -= tw + 14.0
		var ny: = y0 + SandboxMind.VIEWS.size() * SandboxMind.VIEW_H + 4.0
		Dossier.words(self, Dossier.body_font, Vector2(pad, ny + 8.0), 
			note if note != "" else "HELD draws what you hold; ALL every unit on the map", 11, Dossier.FAINT)
		return ny + 22.0


	func _draw_squads() -> float:
		var pad: = SandboxMind.PAD
		var g: Game = mind.game
		var t: = mind.squads_team()
		var y: = SandboxMind.TABS_Y + 34.0

		var x: = pad
		for o in g.cfg.teams:
			var word: = String(Game.TEAM_NAME[o % Game.TEAM_NAME.size()])
			var tw: = Dossier.width(Dossier.caps_font, word, 10)
			var on: = o == t
			var col: Color = Dossier.INK if on else (Dossier.DIM if _hot == "s_side%d" % o else Dossier.MUTE)
			Dossier.words(self, Dossier.caps_font, Vector2(x, y), word, 10, col)
			if on:
				draw_rect(Rect2(x, y + 5.0, tw, 1.5), Game.TEAM_ACCENT[o % Game.TEAM_ACCENT.size()])
			_rects["s_side%d" % o] = Rect2(x - 6.0, y - 14.0, tw + 12.0, 24.0)
			x += tw + 16.0
		var held_n: int = mind.sb.orders.in_hand_count() if mind.sb.orders != null else 0
		if held_n > 0:
			var bw: = "GIVE ALL BACK (%d)" % held_n
			var bwid: = Dossier.width(Dossier.caps_font, bw, 9)
			_rects["s_back"] = Rect2(size.x - pad - bwid - 6.0, y - 14.0, bwid + 12.0, 22.0)
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - pad, y), bw, 9, 
				Dossier.INK if _hot == "s_back" else CommandLayer.MAN_COL, true)

		var cm: Dictionary = SandboxSquads.commander(g, mind.sb, t)
		y += 26.0
		var line_w: = size.x - pad * 2.0 + 8.0
		_info["cm_head"] = Rect2(pad - 4.0, y - 14.0, line_w, 19.0)
		_who_word = String(cm.who)
		_phase_word = String(cm.phase)
		Dossier.words(self, Dossier.caps_font, Vector2(pad, y), String(cm.who), 9, Dossier.MUTE)
		Dossier.words(self, _tab, Vector2(size.x - pad, y + 1.0), String(cm.phase), 12, 
			Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()], true)
		if String(cm.why) != "":
			y += 17.0
			_info["cm_why"] = Rect2(pad - 4.0, y - 12.0, line_w, 16.0)
			Dossier.words(self, Dossier.body_font, Vector2(pad, y), 
				Dossier.fit(Dossier.body_font, String(cm.why), 11, size.x - pad * 2.0), 11, Dossier.DIM)
		for l in cm.lines:
			y += 16.0
			_info["cm_" + String(l[0])] = Rect2(pad - 4.0, y - 11.0, line_w, 15.0)
			Dossier.words(self, Dossier.caps_font, Vector2(pad, y), String(l[0]), 8, Dossier.MUTE)
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - pad, y), String(l[1]), 9, Dossier.INK, true)

		y += 14.0
		draw_line(Vector2(pad, y + 0.5), Vector2(size.x - pad, y + 0.5), Dossier.HAIR, 1.0)
		y += 16.0
		var heads: = ["SQ", "MEN", "JOB", "PLAN", "FIRE", "AMMO", "K / L"]
		for i in heads.size():
			var hx: = pad + float(SandboxSquads.COLS[i])
			var hw: = (pad + float(SandboxSquads.COLS[i + 1]) if i + 1 < heads.size() else size.x - pad) - hx
			_info["sq_" + String(heads[i])] = Rect2(hx - 3.0, y - 11.0, hw, 15.0)
			Dossier.words(self, Dossier.caps_font, Vector2(hx, y), heads[i], 8, 
				Dossier.FAINT)
		var rows: Array = SandboxSquads.rows(g, mind.sb, t)
		_row_squads.clear()
		if rows.is_empty():
			y += SandboxSquads.ROW_H
			Dossier.words(self, Dossier.body_font, Vector2(pad, y), "no squad of this side standing", 11, 
				Dossier.FAINT)
		for i in mini(rows.size(), SandboxSquads.ROWS):
			var r: Dictionary = rows[i]
			y += SandboxSquads.ROW_H
			var key: = "s_row%d" % i
			_row_squads.append(r.sq)
			var rr: = Rect2(pad - 6.0, y - 12.0, size.x - pad * 2.0 + 12.0, SandboxSquads.ROW_H)
			_rects[key] = rr
			if _hot == key:
				draw_rect(rr, Color(1.0, 1.0, 1.0, 0.05))
			var c: Array = SandboxSquads.COLS
			Dossier.words(self, Dossier.num_font, Vector2(pad + float(c[0]), y), str(int(r.no)), 11, Dossier.INK)
			Dossier.words(self, Dossier.num_font, Vector2(pad + float(c[1]), y), "%d/%d" % [int(r.men), int(r.of)], 11, 
				Dossier.INK if int(r.men) == int(r.of) else Dossier.WARN)
			Dossier.words(self, Dossier.caps_font, Vector2(pad + float(c[2]), y), 
				Dossier.fit(Dossier.caps_font, String(r.job), 8, 72.0), 8, r.job_col as Color)
			Dossier.words(self, Dossier.caps_font, Vector2(pad + float(c[3]), y), 
				Dossier.fit(Dossier.caps_font, String(r.plan), 8, 62.0), 8, Dossier.DIM)
			if bool(r.contact):
				draw_circle(Vector2(pad + float(c[4]) + 3.0, y - 3.5), 3.0, SandboxView.FIRE_COL)
			Dossier.words(self, Dossier.caps_font, Vector2(pad + float(c[4]) + 10.0, y), 
				"%d%%" % roundi(float(r.supp) * 100.0), 8, Dossier.DIM)
			Dossier.words(self, Dossier.caps_font, Vector2(pad + float(c[5]), y), 
				"%d%%" % roundi(float(r.ammo) * 100.0), 8, 
				Dossier.WARN if float(r.ammo) < 0.25 else Dossier.DIM)
			Dossier.words(self, Dossier.caps_font, Vector2(pad + float(c[6]), y), "%d / %d" % [int(r.k), int(r.l)], 8, 
				Dossier.DIM)
		if rows.size() > SandboxSquads.ROWS:
			y += SandboxSquads.ROW_H
			Dossier.words(self, Dossier.caps_font, Vector2(pad, y), "%d MORE" % (rows.size() - SandboxSquads.ROWS), 8, 
				Dossier.FAINT)
		y += 12.0
		Dossier.words(self, Dossier.body_font, Vector2(pad, y + 10.0), 
			"job: the general's   plan: the leader's own   a click looks at it", 10, Dossier.FAINT)
		y += 18.0

		var held: Array = mind.held()
		if not held.is_empty():
			var u = held[0]
			var lines: Array = []
			var head: = ""
			if u is Soldier:
				var s: = u as Soldier
				head = (s.record.short_name().to_upper() + "   " if s.record != null else "")\
				+ SandboxSquads.UNIT_STATS.class_word(s.cls.kind)
				lines = SandboxSquads.mind_of(g, s)
			elif u is Vehicle:
				head = (u as Vehicle).label().to_upper()
				lines = SandboxSquads.hull_of(u as Vehicle)
			y += 10.0
			draw_line(Vector2(pad, y + 0.5), Vector2(size.x - pad, y + 0.5), Dossier.HAIR, 1.0)
			y += 18.0
			_info["held_head"] = Rect2(pad - 4.0, y - 11.0, size.x - pad * 2.0 + 8.0, 15.0)
			Dossier.words(self, Dossier.caps_font, Vector2(pad, y), "HELD" + ("" if held.size() == 1\
			else "  (THE FIRST OF %d)" % held.size()), 8, Dossier.FAINT)
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - pad, y), 
				Dossier.fit(Dossier.caps_font, head, 9, size.x - pad * 2.0 - 120.0), 9, Dossier.INK, true)
			var kind_word: = "held_man_" if u is Soldier else "held_hull_"
			for l in lines:
				y += 16.0
				_info[kind_word + String(l[0])] = Rect2(pad - 4.0, y - 11.0, size.x - pad * 2.0 + 8.0, 15.0)
				Dossier.words(self, Dossier.caps_font, Vector2(pad, y), String(l[0]), 8, Dossier.MUTE)
				var lc: Color = l[2] if l.size() > 2 and l[2] is Color else Dossier.INK
				Dossier.words(self, Dossier.caps_font, Vector2(size.x - pad, y), 
					Dossier.fit(Dossier.caps_font, String(l[1]), 9, size.x - pad * 2.0 - 110.0), 9, lc, true)
		else:
			y += 14.0
			Dossier.words(self, Dossier.body_font, Vector2(pad, y), "hold a man or a vehicle to read its mind", 11, 
				Dossier.FAINT)
		return y + 18.0


	func _draw_live(ly: float) -> void :
		var pad: = SandboxMind.PAD
		draw_line(Vector2(pad, ly + 0.5), Vector2(size.x - pad, ly + 0.5), Dossier.HAIR, 1.0)
		_info["live"] = Rect2(pad - 4.0, ly + 6.0, 60.0, 18.0)
		Dossier.words(self, Dossier.caps_font, Vector2(pad, ly + 20.0), "LIVE", 9, Dossier.FAINT)
		var lv: Dictionary = mind.live
		if lv.is_empty():
			return
		var fps: = int(lv.fps)
		var fps_col: Color = Dossier.INK if fps >= 55 else (Dossier.WARN if fps >= 30 else Color(0.86, 0.36, 0.3))
		_info["live_fps"] = Rect2(pad - 4.0, ly + 26.0, 120.0, 26.0)
		var fw: = Dossier.words(self, Dossier.num_font, Vector2(pad, ly + 46.0), str(fps), 24, fps_col)
		Dossier.words(self, Dossier.caps_font, Vector2(pad + fw + 6.0, ly + 46.0), "FPS", 9, Dossier.MUTE)
		var cells: = [
			["FRAME", "%.1f MS" % float(lv.p50), "frame"], ["WORST", "%.1f MS" % float(lv.p99), "worst"], 
			["CPU", "%.1f MS" % float(lv.cpu), "cpu"], ["PHYSICS", "%.1f MS" % float(lv.phys), "phys"], 
			["GPU", ("%.1f MS" % float(lv.gpu)) if float(lv.gpu) > 0.0 else "-", "gpu"], 
			["DRAWS", str(int(lv.draws)), "draws"], 
			["MEN", str(int(lv.men)), "men"], ["THINKING", str(int(lv.thinking)), "thinking"], 
			["ASLEEP", str(int(lv.quiet) + int(lv.held)), "asleep"], ["VEHICLES", str(int(lv.hulls)), "hulls"], 
		]
		var col_w: = (size.x - pad * 2.0) / 2.0
		for i in cells.size():
			var cxp: = pad + (i % 2) * col_w + (0.0 if i % 2 == 0 else 8.0)
			var cy: = ly + 64.0 + (i / 2) * 16.0
			_info["live_" + String(cells[i][2])] = Rect2(cxp - 4.0, cy - 11.0, col_w - 4.0, 15.0)
			Dossier.words(self, Dossier.caps_font, Vector2(cxp, cy), String(cells[i][0]), 8, Dossier.MUTE)
			Dossier.words(self, Dossier.caps_font, Vector2(cxp + col_w - 12.0, cy), String(cells[i][1]), 9, 
				Dossier.INK, true)

		var gy: = ly + 64.0 + 5 * 16.0 - 4.0
		var gr: = Rect2(pad, gy, size.x - pad * 2.0, 24.0)
		_info["live_graph"] = gr
		draw_rect(gr, Color(0.0, 0.0, 0.0, 0.22))
		var ms: = mind.frames_in_order()
		var pts: = PackedVector2Array()
		var step: = maxi(ms.size() / int(gr.size.x), 1)
		var k: = 0
		while k < ms.size():
			var worst: = 0.0
			for j in step:
				if k + j < ms.size():
					worst = maxf(worst, ms[k + j])
			var px: = gr.position.x + gr.size.x * float(k) / float(ms.size())
			pts.append(Vector2(px, gr.end.y - gr.size.y * clampf(worst / 33.3, 0.0, 1.0)))
			k += step
		if pts.size() > 1:
			draw_polyline(pts, Color(MenuStyle.ACCENT, 0.85), 1.0)
		var y60: = gr.end.y - gr.size.y * (16.7 / 33.3)
		draw_line(Vector2(gr.position.x, y60), Vector2(gr.end.x, y60), Color(1.0, 1.0, 1.0, 0.1), 1.0)

	func _chev(at: Vector2, dir: float, hot: bool) -> void :
		var c: Color = Dossier.INK if hot else Dossier.DIM
		draw_polyline(PackedVector2Array([at + Vector2(-3.0 * dir, -4.5), at + Vector2(1.0 * dir, 0.0), 
			at + Vector2(-3.0 * dir, 4.5)]), c, 1.4, true)



class _Card:
	extends Control

	var mind: SandboxMind = null
	var _rows: Array = []
	var _rects: = {}
	var _hot: = ""

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE


	func refresh() -> void :
		var held: Array = mind.held()
		var men: Array = held.filter( func(u): return u is Soldier)
		var hulls: Array = held.filter( func(u): return u is Vehicle)
		_rows.clear()
		if not men.is_empty():
			var mags: = 0
			var nades: = 0
			var rockets: = 0
			var hp: = 0.0
			var endless: = 0
			var rocket_men: = 0
			for s in men:
				mags += s.spare_mags
				nades += s.grenades
				rockets += s.rockets
				hp += s.hp
				if s.has_meta(&"sandbox_endless"):
					endless += 1
				if s.cls.rockets > 0:
					rocket_men += 1
			var n: = float(men.size())
			_rows.append(["mags", "SPARE MAGAZINES", "%.0f" % (mags / n) if men.size() > 1 else str(mags)])
			_rows.append(["nades", "GRENADES", "%.0f" % (nades / n) if men.size() > 1 else str(nades)])
			if rocket_men > 0:
				_rows.append(["rockets", "ROCKETS", "%.0f" % (rockets / n) if men.size() > 1 else str(rockets)])
			_rows.append(["hp", "HEALTH", "%d%%" % roundi(hp / n / Soldier.MAX_HP * 100.0)])
			_rows.append(["heal", "HEAL FULLY", ""])
			_rows.append(["full", "FULL AMMO", ""])
			_rows.append(["endless", "ENDLESS AMMO", "ON" if endless == men.size() else ("SOME" if endless > 0 else "OFF")])
			_rows.append(["ai", "AI", SandboxMind.test_word("ai", men)])
			_rows.append(["guard", "INVINCIBLE", SandboxMind.test_word("guard", men)])
		elif not hulls.is_empty():
			var hp: = 0.0
			for v in hulls:
				hp += v.hp / maxf(v.max_hp(), 1.0)
			_rows.append(["hp", "HEALTH", "%d%%" % roundi(hp / float(hulls.size()) * 100.0)])
			_rows.append(["full", "REPAIR FULLY", ""])
			if SandboxMind.endless_hulls_on:
				_rows.append(["endless", "ENDLESS AMMO", SandboxMind.test_word("endless", hulls)])
			_rows.append(["ai", "AI", SandboxMind.test_word("ai", hulls)])
			_rows.append(["guard", "INVINCIBLE", SandboxMind.test_word("guard", hulls)])

		if not _rows.is_empty() and mind.held_in_hand():
			_rows.append(["hand", "GIVE BACK TO THE AI", "⌫"])


		var want: bool = not _rows.is_empty() and mind.visible and not Net.puppet()
		var tuck: SandboxCardTuck = mind._tuck
		if tuck != null and tuck.visible != want:
			tuck.visible = want
		visible = want and not (tuck != null and SandboxCardTuck.away)
		if not want:
			return
		size = Vector2(212.0, 34.0 + _rows.size() * 24.0)
		var anchor: = Rect2()
		var cl = mind.game.command
		if mind.sb.fighting() and cl != null and is_instance_valid(cl):
			var dz = cl.get("_dossier")
			if dz != null and is_instance_valid(dz):
				anchor = dz.used_rect()
		var vp: = get_viewport().get_visible_rect().size
		if anchor.size.x > 0.0:
			position = Vector2(anchor.end.x + 10.0, anchor.end.y - size.y)
		elif mind.sb.fighting():
			position = Vector2(24.0, vp.y - 24.0 - size.y)
		else:
			position = Vector2(304.0, vp.y - 140.0 - size.y)


		if mind.sb.fighting():
			position.y = minf(position.y, vp.y - Dossier.MARGIN - Dossier.TAB_H - Dossier.SEP - size.y)


		if tuck != null:
			tuck.dress()
			tuck.position = Vector2(position.x, position.y + size.y - SandboxCardTuck.TAB_H)
			position.x += SandboxCardTuck.TAB_W + SandboxCardTuck.GAP
		queue_redraw()

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var h: = ""
			for k in _rects:
				if (_rects[k] as Rect2).has_point((e as InputEventMouseMotion).position):
					h = String(k)
			if h != _hot:
				_hot = h
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" else Control.CURSOR_ARROW
				queue_redraw()
			return
		if not (e is InputEventMouseButton) or not e.pressed:
			return
		accept_event()
		if (e as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
		var at: = ""
		for k in _rects:
			if (_rects[k] as Rect2).has_point((e as InputEventMouseButton).position):
				at = String(k)
		if at == "":
			return
		var parts: = at.split(":")
		if parts[0] == "full":
			mind.card_full()
		elif parts[0] == "endless":
			mind.card_endless()
		elif parts[0] in ["heal", "ai", "guard"]:
			mind.card_test(parts[0])
		elif parts[0] == "hand":
			mind.card_give_back()
		elif parts.size() == 2:
			mind.card_step(parts[0], int(parts[1]))
		refresh()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and _hot != "":
			_hot = ""
			queue_redraw()

	func _draw() -> void :
		_rects.clear()
		Dossier.glass(self, Rect2(Vector2.ZERO, size))
		Dossier.words(self, Dossier.caps_font, Vector2(12.0, 20.0), "UNIT CARD", 9, Dossier.MUTE)
		for i in _rows.size():
			var row: Array = _rows[i]
			var y: = 34.0 + i * 24.0
			var id: = String(row[0])
			var word: = String(row[1])
			if id in ["full", "endless", "heal", "ai", "guard", "hand"]:
				var r: = Rect2(8.0, y, size.x - 16.0, 22.0)
				_rects[id] = r
				var hot: = _hot == id
				Dossier.words(self, Dossier.caps_font, Vector2(12.0, y + 15.0), word, 9, 
					Dossier.INK if hot else (CommandLayer.MAN_COL if id == "hand" else Dossier.DIM))
				if String(row[2]) != "":
					var vc: Color = Dossier.MUTE
					if String(row[2]) == "ON":
						vc = Dossier.GOLD
					elif String(row[2]) == "OFF" and id == "ai":
						vc = Dossier.WARN
					Dossier.words(self, Dossier.caps_font, Vector2(size.x - 12.0, y + 15.0), String(row[2]), 9, 
						vc, true)
				continue
			Dossier.words(self, Dossier.caps_font, Vector2(12.0, y + 15.0), word, 9, Dossier.DIM)
			var vx: = size.x - 46.0
			Dossier.words(self, Dossier.num_font, Vector2(vx, y + 16.0), String(row[2]), 12, Dossier.INK, true)
			var minus: = Rect2(size.x - 40.0, y + 2.0, 16.0, 18.0)
			var plus: = Rect2(size.x - 22.0, y + 2.0, 16.0, 18.0)
			_rects[id + ":-1"] = minus
			_rects[id + ":1"] = plus
			for pair in [[minus, "-1"], [plus, "1"]]:
				var r: Rect2 = pair[0]
				var hot: = _hot == id + ":" + String(pair[1])
				var c: Color = Dossier.INK if hot else Dossier.MUTE
				var m: = r.get_center()
				draw_line(m - Vector2(4.0, 0.0), m + Vector2(4.0, 0.0), c, 1.3)
				if String(pair[1]) == "1":
					draw_line(m - Vector2(0.0, 4.0), m + Vector2(0.0, 4.0), c, 1.3)
