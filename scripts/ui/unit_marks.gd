class_name UnitMarks
extends CanvasLayer



























































const FIGURES: = preload("res://scripts/ui/unit_figures.gd")
const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")

const CONTROL_GROUPS: = preload("res://scripts/core/control_groups.gd")
const HULL_GROUPS: = preload("res://scripts/core/hull_groups.gd")



static var on: = not UserArgs.args.has("--oldunitmarks")

static var follow_drawn: = not UserArgs.args.has("--oldmarkfollow")





static var clear_of_panels: = not UserArgs.args.has("--oldmarksunder")

static var held_rim_on: = not UserArgs.args.has("--oldheldmark")




static var unit_ui_all: = not UserArgs.args.has("--oldunitui")

static var under_panels: = 0


static var interp_off: = not UserArgs.args.has("--oldmarkinterp")


static var old_order: = UserArgs.args.has("--oldmarkorder")


const PLATE: = Vector2(44.0, 30.0)
const CUT: = 8.0
const PAD: = 8.0

const FIG_BOX: = Vector2(36.0, 17.0)
const FIG_MID: = Vector2(22.0, 11.5)

const FOOT_BASE: = 27.5
const FOOT_LINE: = 24.5
const FOOT_IN: = 5.0
const DIGIT_PX: = 9

const CAP: = Vector2(12.0, 12.0)
const CAP_OUT: = 5.0


const LIFT_MEN: = 2.6
const LIFT_HULL: = 3.6
const RISE: = 6.0

const FAR_FROM: = 96.0
const FAR_AT: = 150.0
const FAR_SCALE: = 0.82

const OPACITY_FLOOR: = 0.15

const REFRESH: = 0.2
const PLACE_EVERY: = 0.1

const FOLLOW: = 10.0
const STACK_SPEED: = 90.0

const SLIP_MOST: = 30.0


const JUMP_SPEED: = 16.0


const STACK_NEAR: = Vector2(46.0, 31.0)
const STACK_KEEP: = 7.0
const STACK_STEP: = 33.0
const STACK_MOST: = 4

const EDGE: = 60.0

enum Tone{CALM, WARN, BAD}

var command: Node = null

var ours: Array = []
var theirs: Array = []

var shown: = 0

var list_up: = false

var _root: Node2D = null
var _nodes: = {}
var _t: = 0.0
var _place_t: = 0.0
var _look_scale: = 1.0
var _look_alpha: = 1.0
var _look_fade: = 1.0

var _tick_seen: = -1


var _rank: = {}
var _next_rank: = 0

static var sheet: Texture2D = null
static var sheet_px: = 1.0
static var cells: = {}
static var _mat: CanvasItemMaterial = null
var _vp: SubViewport = null
var _bake_frames: = 0
var _baked_for: = 0.0

var _full: = {}





static var follow_full: = not UserArgs.args.has("--oldmarkfull")
static var full_followed: = 0
var _in: = {}



class Mark:
	extends Node2D
	var e: = {}
	var sig: = []
	var world: = Vector3.ZERO
	var want: = Vector3.ZERO
	var fresh: = true


	var prev: = Vector3.ZERO
	var cur: = Vector3.ZERO
	var slip: = Vector3.ZERO
	var have: = false
	var set_sig: = 0
	var at: = Vector2.ZERO
	var stack: = 0.0
	var stack_to: = 0.0
	var on_screen: = false
	var host = null

	func _draw() -> void :
		if host != null:
			host.paint_on(self, e, false)


func _ready() -> void :




	layer = 5










	if interp_off:
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_root = Node2D.new()
	_root.name = "Marks"
	if interp_off:
		_root.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_root.material = blend()
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_root)
	FIGURES.forget()
	get_viewport().size_changed.connect(_on_resized)



static func blend() -> CanvasItemMaterial:
	if _mat == null:
		_mat = CanvasItemMaterial.new()
		_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	return _mat



static func _ink(c: Color, a: = 1.0) -> Color:
	var k: = c.a * a
	return Color(c.r * k, c.g * k, c.b * k, k)



func mode() -> int:
	if command == null or command.game == null:
		return UnitBadge.Markers.OFF
	var mk = command.game.get("unit_markers")
	return int(mk) if mk is int else UnitBadge.Markers.OFF





func live() -> bool:
	if not on or command == null or not is_instance_valid(command) or mode() == UnitBadge.Markers.OFF:
		return false
	var g = command.game
	if g == null or g.hud == null or not g.hud.ui_on:
		return false
	var unit_ui = g.get("soldier_ui")
	if unit_ui_all and unit_ui is bool and not unit_ui:
		return false
	if bool(g.get("match_over")) or SpeechBubbles.menu_up(g):
		return false
	return true


func _process(delta: float) -> void :
	_bake_step()
	var world: = live()
	if not world and not (on and list_up):
		if _root.visible:
			_root.visible = false
			shown = 0
		_t = 0.0
		return
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH
		_refresh(world)
	if world and not _root.visible:

		for id in _nodes:
			(_nodes[id] as Mark).have = false
	_root.visible = world
	if not world:
		shown = 0
		return
	_place_t -= delta
	var place: = _place_t <= 0.0
	if place:
		_place_t = PLACE_EVERY
	var cam: Camera3D = command.game.view_camera()
	if cam == null:
		return
	_look_for(cam.size)
	var size: Vector2 = _root.get_viewport_rect().size
	var k: = 1.0 - exp( - FOLLOW * delta)
	var px: = sheet_px
	var n: = 0

	var panels: Array[Rect2] = []
	if clear_of_panels and command.has_method("panel_rects"):
		for r: Rect2 in command.panel_rects():
			panels.append(r.grow(4.0))


	var ticks: = 0
	var frac: = 1.0
	if follow_drawn:
		var pf: = Engine.get_physics_frames()
		ticks = clampi(pf - _tick_seen, 0, 8) if _tick_seen >= 0 else 1
		_tick_seen = pf
		if get_tree().physics_interpolation:
			frac = clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0)
	for id in _nodes:
		var m: Mark = _nodes[id]
		var e: Dictionary = m.e
		var hull = e.get("hull")
		if follow_drawn:
			if hull != null and not is_instance_valid(hull):
				m.visible = false
				m.on_screen = false
				continue
			if ticks > 0 or not m.have:
				_take(m, maxi(ticks, 1))
			var w: = m.prev.lerp(m.cur, frac)
			if m.slip != Vector3.ZERO:
				m.slip *= 1.0 - k
				if m.slip.length_squared() < 0.0001:
					m.slip = Vector3.ZERO
				w += m.slip
			m.world = w
		elif hull != null:
			if not is_instance_valid(hull):
				m.visible = false
				m.on_screen = false
				continue
			m.world = (hull as Node3D).global_position + Vector3(0.0, LIFT_HULL, 0.0)
		else:
			if place:
				m.want = _middle(e)
			if m.fresh:
				m.world = m.want
				m.fresh = false
			else:
				m.world = m.world.lerp(m.want, k)
		if cam.is_position_behind(m.world):
			m.visible = false
			m.on_screen = false
			continue
		var p: = cam.unproject_position(m.world)
		if p.x < - EDGE or p.y < - EDGE or p.x > size.x + EDGE or p.y > size.y + EDGE:
			m.visible = false
			m.on_screen = false
			continue
		m.at = p
		m.on_screen = true
		if m.stack != m.stack_to:
			m.stack = move_toward(m.stack, m.stack_to, STACK_SPEED * delta)
		var q: = Vector2(p.x, p.y - RISE - m.stack * _look_scale)
		if not panels.is_empty() and _under_panel(q, panels):
			if m.visible:
				under_panels += 1
			m.visible = false
			m.on_screen = false
			continue

		m.position = Vector2(roundf(q.x * px) / px, roundf(q.y * px) / px)
		m.visible = sheet != null
		n += 1
	shown = n
	if place:
		_stack()



func _under_panel(q: Vector2, panels: Array[Rect2]) -> bool:
	var r: = Rect2(q - Vector2(PLATE.x * 0.5, PLATE.y) * _look_scale, PLATE * _look_scale)
	for pr in panels:
		if pr.intersects(r):
			return true
	return false


















static var men_held_lit: bool = not UserArgs.args.has("--oldheldmen")


static func _any_held(men: Array, held: Dictionary) -> bool:
	if held.is_empty():
		return false
	for b in men:
		if held.has(b):
			return true
	return false


const STRAY_R: = 22.0
static var mark_with_men: bool = not UserArgs.args.has("--oldmarkmean")



static func _men_middle(pts: Array[Vector3]) -> Vector3:
	if pts.is_empty():
		return Vector3.ZERO
	if pts.size() <= 2:
		var s2: = Vector3.ZERO
		for q in pts:
			s2 += q
		return s2 / float(pts.size())
	var xs: Array[float] = []
	var zs: Array[float] = []
	for q in pts:
		xs.append(q.x)
		zs.append(q.z)
	xs.sort()
	zs.sort()
	var med: = Vector2(xs[xs.size() / 2], zs[zs.size() / 2])
	var sum: = Vector3.ZERO
	var k: = 0
	for q in pts:
		if Vector2(q.x, q.z).distance_to(med) <= STRAY_R:
			sum += q
			k += 1
	if k == 0:
		var y: = 0.0
		for q in pts:
			y += q.y
		return Vector3(med.x, y / float(pts.size()), med.y)
	return sum / float(k)


func _take(m: Mark, ticks: int) -> void :
	var e: Dictionary = m.e
	var hull = e.get("hull")
	var c: Vector3
	var sg: = 0
	if hull != null:
		c = (hull as Node3D).global_position + Vector3(0.0, LIFT_HULL, 0.0)
	else:
		var sum: = Vector3.ZERO
		var n: = 0
		var up_pts: Array[Vector3] = []
		var down_pts: Array[Vector3] = []
		for b in e.get("men", []):
			if b != null and is_instance_valid(b) and not b.dead:
				var bp: Vector3 = (b as Node3D).global_position
				sum += bp
				n += 1
				if mark_with_men:
					if b.downed:
						down_pts.append(bp)
					else:
						up_pts.append(bp)
		if n > 0 and mark_with_men:
			sum = _men_middle(up_pts if not up_pts.is_empty() else down_pts) * float(n)
		if n == 0:

			if not m.have:
				m.have = true
				m.cur = e.get("last", Vector3.ZERO)
				m.slip = Vector3.ZERO
			m.prev = m.cur
			return
		c = sum / float(n) + Vector3(0.0, LIFT_MEN, 0.0)
		e["last"] = c
		sg = int(e.get("set", 0)) * 31 + n
	if not m.have:
		m.have = true
		m.prev = c
		m.cur = c
		m.slip = Vector3.ZERO
		m.set_sig = sg
		return
	var jumped: = false
	if hull == null:
		var far: = JUMP_SPEED * float(ticks) / float(maxi(Engine.physics_ticks_per_second, 1))
		jumped = (c - m.cur).length_squared() > far * far
	if sg != m.set_sig or jumped:



		m.set_sig = sg
		var step: = m.cur - m.prev
		m.slip += m.cur + step * float(ticks) - c
		if m.slip.length_squared() > SLIP_MOST * SLIP_MOST:
			m.slip = Vector3.ZERO
		m.prev = c - step
		m.cur = c
		return


	m.prev = c - (c - m.cur) / float(ticks)
	m.cur = c



func opacity() -> float:
	var g = command.game if command != null else null
	if g == null or not g.has_method("marks_opacity"):
		return 0.8
	return clampf(float(g.call("marks_opacity")), OPACITY_FLOOR, 1.0)



func _look_for(zoom: float) -> void :
	var far: = clampf(inverse_lerp(FAR_FROM, FAR_AT, zoom), 0.0, 1.0)
	var s: = lerpf(1.0, FAR_SCALE, far)

	var fade: = map_fade(zoom)
	var a: = opacity() * fade
	if absf(s - _look_scale) > 0.002 or absf(a - _look_alpha) > 0.004 or absf(fade - _look_fade) > 0.004:
		_look_scale = s
		_look_alpha = a
		_look_fade = fade
		for id in _nodes:
			_dress(_nodes[id])



func _dress(m: Mark) -> void :
	m.scale = Vector2(_look_scale, _look_scale)
	var k: = _look_fade if bool(m.e.get("held", false)) else _look_alpha
	m.modulate = Color(k, k, k, k)





func map_fade(zoom: float) -> float:
	if command == null or command.game == null:
		return 1.0
	var c = command.game.get("campaign")
	if c == null:
		return 1.0
	var mp = c.get("map")
	if mp == null or not is_instance_valid(mp):
		return 1.0
	var up: = clampf(float(mp.get("_alpha")), 0.0, 1.0)
	if up >= 1.0:
		return 0.0
	if not CampaignSquadIcons.enabled:
		return 1.0 - up
	return minf(1.0 - smoothstep(CampaignSquadIcons.FROM, CampaignSquadIcons.WHOLE, zoom), 1.0 - up)



func _middle(e: Dictionary) -> Vector3:
	var sum: = Vector3.ZERO
	var n: = 0
	var up_pts: Array[Vector3] = []
	var down_pts: Array[Vector3] = []
	for b in e.get("men", []):
		if b != null and is_instance_valid(b) and not b.dead:
			var bp: Vector3 = (b as Node3D).global_position
			sum += bp
			n += 1
			if mark_with_men:
				if b.downed:
					down_pts.append(bp)
				else:
					up_pts.append(bp)
	if n == 0:
		return e.get("last", Vector3.ZERO)

	if mark_with_men:
		sum = _men_middle(up_pts if not up_pts.is_empty() else down_pts) * float(n)
	var c: = sum / float(n) + Vector3(0.0, LIFT_MEN, 0.0)
	e["last"] = c
	return c







func _refresh(world: = true) -> void :
	var g = command.game
	var team: int = command.team
	var all: = world and mode() == UnitBadge.Markers.ALL
	var held_sq: Array = command.held_squads()

	var held_men: = {}
	if men_held_lit:
		for hm in command.selected_men:
			if hm != null and is_instance_valid(hm) and hm.get("body") != null and is_instance_valid(hm.body):
				held_men[hm.body] = true
	var below: bool = g.get("view_below") == true
	var puppet: bool = Net.puppet()
	var list_force: int = SQUAD_NUMBERS.list_force(team, int(command.force)) if SQUAD_NUMBERS.on else -1
	ours.clear()
	theirs.clear()

	var carried: = {}
	for sq in g.squads:
		if not is_instance_valid(sq):
			continue
		var mine_side: bool = sq.team == team
		if not mine_side and not all:
			continue
		var men: Array = []
		var down: = false
		var force: = 0
		var set_of: = 0
		var now_in: = {}
		for m in sq.members:
			if not is_instance_valid(m):
				continue
			var b = m.body
			if b == null or not is_instance_valid(b) or b.dead or b.surrendered:
				continue
			if mine_side:
				now_in[b.get_instance_id()] = true

			if b.carrier != null:
				if mine_side and is_instance_valid(b.carrier):
					carried[b.carrier.get_instance_id()] = true
				continue
			if (b.get("below") == true) != below:
				continue
			if not mine_side and not b.visible:
				continue
			if b.downed:
				down = true
				if not mine_side:
					continue
			men.append(b)
			set_of ^= b.get_instance_id()
			force = int(b.force)
		var id: int = sq.get_instance_id()

		if mine_side:
			if follow_full and _in.has(id) and _full.has(id):
				var left: = 0
				for pid in _in[id]:
					if now_in.has(pid):
						continue
					var o = instance_from_id(int(pid))
					if o != null and is_instance_valid(o) and not o.dead and not o.surrendered\
					and o.get("brain") != null and o.brain != null and o.brain.squad != sq:
						left += 1
				if left > 0:
					_full[id] = maxi(int(_full[id]) - left, 0)
					full_followed += left
			_in[id] = now_in
		if men.is_empty():
			continue
		var full: = maxi(int(_full.get(id, 0)), men.size())
		_full[id] = full
		var tone: = Tone.CALM
		if mine_side:
			if sq.in_contact() or (puppet and sq.plan != Squad.Plan.ADVANCE):
				tone = Tone.WARN
			if down:
				tone = Tone.BAD
		var is_mine: bool = mine_side and (list_force < 0 or force == list_force)
		var e: = {"id": id, "sq": sq, "hull": null, "men": men, "fig": FIGURES.of_squad(sq, men), 
			"faction": Game.faction_of(sq.team), "kind": -1, "count": men.size(), 
			"key": _squad_key(sq) if is_mine else 0, 
			"str": float(men.size()) / float(full) if mine_side else 1.0, "tone": tone, 
			"held": mine_side and (held_sq.has(sq) or _any_held(men, held_men)), "theirs": not mine_side, "mine": is_mine, 
			"col": Game.force_accent(sq.team, force), "set": set_of}
		e["order"] = FIGURES.order(e.fig)
		if mine_side:
			ours.append(e)
		else:
			theirs.append(e)

	if _in.size() > g.squads.size():
		var standing: = {}
		for sq in g.squads:
			if is_instance_valid(sq):
				standing[sq.get_instance_id()] = true
		for k in _in.keys():
			if not standing.has(k):
				_in.erase(k)
	for v in g.vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		var mine_side: bool = v.team == team
		if not mine_side and ( not all or not v.visible):
			continue
		var is_mine: bool = mine_side and (list_force < 0 or int(v.force) == list_force)
		var e: = {"id": v.get_instance_id(), "sq": null, "hull": v, "men": [], "fig": FIGURES.of_hull(v), 
			"faction": Game.faction_of(v.team), "kind": int(v.kind), "count": 1, "key": 0, 
			"str": clampf(float(v.hp) / maxf(float(v.max_hp()), 1.0), 0.0, 1.0) if mine_side else 1.0, 
			"tone": Tone.CALM, "held": mine_side and command.selected_vehicles.has(v), "theirs": not mine_side, 
			"mine": is_mine, "col": Game.force_accent(v.team, int(v.force)), 
			"load": carried.has(v.get_instance_id())}
		e["order"] = FIGURES.order(e.fig, int(v.kind))

		var gid: int = HULL_GROUPS.number_of(v) if is_mine else 0
		e["group"] = gid
		e["key"] = HULL_GROUPS.key_of(gid)
		if mine_side:
			ours.append(e)
		else:
			theirs.append(e)
	if world:
		_sync()
	elif not _nodes.is_empty():
		for id in _nodes.keys():
			(_nodes[id] as Node).queue_free()
		_nodes.clear()




func _squad_key(sq: Squad) -> int:


	var gk: int = CONTROL_GROUPS.key_of_squad(sq)
	if gk >= 0:
		return gk
	if not sq.formed or int(sq.callsign) <= 0:
		return 0
	if HULL_GROUPS.on and not HULL_GROUPS.of_number(int(sq.callsign)).is_empty():
		return 0
	return int(sq.callsign)



static func signature(e: Dictionary) -> Array:
	return [e.fig, e.faction, e.kind, e.count, e.key, roundi(float(e.str) * 34.0), e.tone, e.held, e.theirs, 
		e.col, e.get("more", 0)]



func _sync() -> void :
	var live_ids: = {}
	for list in [theirs, ours]:
		for e in list:
			var id: int = e.id
			live_ids[id] = true
			var m: Mark = _nodes.get(id)
			if m == null:
				m = Mark.new()
				m.host = self
				m.use_parent_material = true
				m.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE
				m.visible = false
				_root.add_child(m)
				_nodes[id] = m
			if e.has("men") and m.e.has("last"):
				e["last"] = m.e.last
			m.e = e
			var sg: = signature(e)
			if sg != m.sig:
				m.sig = sg
				m.z_index = 0 if bool(e.theirs) else (2 if bool(e.held) else 1)
				_dress(m)
				m.queue_redraw()
	for id in _nodes.keys():
		if not live_ids.has(id):
			(_nodes[id] as Node).queue_free()
			_nodes.erase(id)
			_full.erase(id)
			_in.erase(id)
			_rank.erase(id)













func _stack() -> void :
	var list: Array = []
	for id in _nodes:
		var m: Mark = _nodes[id]
		if m.on_screen:
			list.append(m)
		else:
			m.stack_to = 0.0

			_rank.erase(id)
	if list.size() < 2:
		for m in list:
			(m as Mark).stack_to = 0.0
		return
	if old_order:
		list.sort_custom( func(a: Mark, b: Mark) -> bool:
			var ha: = bool(a.e.held)
			var hb: = bool(b.e.held)
			if ha != hb:
				return ha
			return int(a.e.id) < int(b.e.id))
	else:
		_order(list)
	var s: = _look_scale
	var placed: Array = []

	var placed_held: = PackedByteArray()
	for m in list:
		var mk: Mark = m
		var step: = 0
		var was: = mk.stack_to > 0.0
		var mine_held: = bool(mk.e.held)
		while step < STACK_MOST:
			var y: = mk.at.y - float(step) * STACK_STEP * s
			var hit: = false
			for k in placed.size():
				var q: Vector2 = placed[k]
				var keep: = STACK_KEEP if (was and step == 0) else 0.0
				if absf(mk.at.x - q.x) < (STACK_NEAR.x + keep) * s\
				and absf(y - q.y) < (STACK_NEAR.y + keep) * s:
					hit = true
					break



				if not old_order and not mine_held and placed_held[k] == 0 and q.y < y\
				and absf(mk.at.x - q.x) < STACK_NEAR.x * s:
					hit = true
					break
			if not hit:
				break
			step += 1
		mk.stack_to = float(step) * STACK_STEP
		placed.append(Vector2(mk.at.x, mk.at.y - float(step) * STACK_STEP * s))
		placed_held.append(1 if mine_held else 0)






func _order(list: Array) -> void :
	var n: = list.size()
	var keys: = PackedInt64Array()
	keys.resize(n)
	var fresh: = {}
	for i in n:
		var mk: Mark = list[i]
		var id: = int(mk.e.id)
		var r: int = _rank.get(id, -1)
		if r < 0:
			r = _next_rank
			_next_rank += 1
			_rank[id] = r
			fresh[id] = true

		keys[i] = ((0 if bool(mk.e.held) else 1) << 48) | (r << 16) | i
	keys.sort()
	var by: Array = []
	by.resize(n)
	for k in n:
		by[k] = list[keys[k] & 65535]
	var band: = (STACK_NEAR.y + STACK_KEEP) * _look_scale
	var moved: = false
	for i in range(1, n):
		var mk: Mark = by[i]
		var held: = bool(mk.e.held)
		var y: = mk.at.y
		var b: = 0.0 if fresh.has(int(mk.e.id)) else band
		var j: = i - 1
		while j >= 0 and bool((by[j] as Mark).e.held) == held and (by[j] as Mark).at.y < y - b:
			by[j + 1] = by[j]
			j -= 1
		if j + 1 != i:
			by[j + 1] = mk
			moved = true
	var ranks: = PackedInt64Array()
	if moved:

		for want in [true, false]:
			ranks.clear()
			for k in n:
				if bool((by[k] as Mark).e.held) == want:
					ranks.append(int(_rank[int((by[k] as Mark).e.id)]))
			ranks.sort()
			var at_k: = 0
			for k in n:
				if bool((by[k] as Mark).e.held) == want:
					_rank[int((by[k] as Mark).e.id)] = ranks[at_k]
					at_k += 1
	for k in n:
		list[k] = by[k]




func at(p: Vector2) -> Dictionary:
	if not live() or sheet == null:
		return {}
	var best: = {}
	var best_z: = -1
	var s: = _look_scale
	for id in _nodes:
		var m: Mark = _nodes[id]
		if not m.visible or bool(m.e.theirs):
			continue
		var r: = Rect2(m.position + Vector2( - PLATE.x * 0.5, - PLATE.y) * s, PLATE * s).grow(2.0)
		if r.has_point(p) and m.z_index >= best_z:
			best = m.e
			best_z = m.z_index
	return best




func rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if _root == null or not _root.visible or sheet == null:
		return out
	var s: = _look_scale
	for id in _nodes:
		var m: Mark = _nodes[id]
		if m.visible:
			out.append(Rect2(m.position + Vector2( - PLATE.x * 0.5, - PLATE.y) * s, PLATE * s))
	return out



func entry_of(o) -> Dictionary:
	if o == null or not is_instance_valid(o):
		return {}
	var m = _nodes.get(o.get_instance_id())
	if m != null:
		return (m as Mark).e

	for e in ours:
		if e.get("sq") == o or e.get("hull") == o:
			return e
	return {}



func same_kind(e: Dictionary) -> Array:
	var out: Array = []
	if e.is_empty():
		return out
	for id in _nodes:
		var m: Mark = _nodes[id]
		if m.on_screen and not bool(m.e.theirs) and bool(m.e.mine) and m.e.fig == e.fig\
		and int(m.e.faction) == int(e.faction):
			out.append(m.e)
	return out





func paint_on(ci: CanvasItem, e: Dictionary, hot: bool) -> void :
	paint(ci, e, hot)




static func paint(ci: CanvasItem, e: Dictionary, hot: bool) -> void :
	if sheet == null or e.is_empty():
		return
	var px: = sheet_px
	var o: = Vector2( - PLATE.x * 0.5, - PLATE.y)
	var held: = bool(e.get("held", false))
	var foe: = bool(e.get("theirs", false))
	var plate: Rect2 = cells.get(&"plate_held" if held else (&"plate_hot" if hot else &"plate"), Rect2())
	ci.draw_texture_rect_region(sheet, Rect2(o - Vector2(PAD, PAD), plate.size / px), plate)
	var col: Color = e.get("col", Color.WHITE)

	var fr: Rect2 = cells.get(fig_key(int(e.faction), e.fig, int(e.kind)), Rect2())
	if fr.has_area():
		var fs: = fr.size / px
		var fp: = o + FIG_MID - fs * 0.5
		fp = Vector2(roundf(fp.x * px) / px, roundf(fp.y * px) / px)
		var ink: Color = col.lerp(Color.WHITE, 0.72) if foe else Dossier.INK
		ci.draw_texture_rect_region(sheet, Rect2(fp, fs), fr, _ink(ink, 1.0 if held else 0.93))

	var x0: = o.x + FOOT_IN
	var x1: = o.x + PLATE.x - FOOT_IN
	var n: = int(e.get("count", 0))
	var more: = int(e.get("more", 0))
	var figure: = ""
	if more > 1:

		figure = "x" + str(more)
	elif n > 1 or (n == 1 and int(e.get("kind", -1)) < 0):
		figure = str(n)
	if figure != "":
		for ch in figure:
			var dr: Rect2 = cells.get(StringName("d" + ch), Rect2())
			if not dr.has_area():
				continue
			var ds: = dr.size / px
			ci.draw_texture_rect_region(sheet, Rect2(Vector2(x0, o.y + FOOT_BASE - ds.y), ds), dr, 
				_ink(Dossier.INK))
			x0 += ds.x - 1.0
		x0 += 4.0
	var white: Rect2 = cells.get(&"white", Rect2())
	var y: = o.y + FOOT_LINE - 1.0
	ci.draw_texture_rect_region(sheet, Rect2(x0, y, x1 - x0, 2.0), white, _ink(Color.WHITE, 0.16))
	var w: = (x1 - x0) * clampf(float(e.get("str", 1.0)), 0.0, 1.0)
	if w > 0.5:
		ci.draw_texture_rect_region(sheet, Rect2(x0, y, w, 2.0), white, _ink(col.lerp(Color.WHITE, 0.16)))

	var tone: = int(e.get("tone", 0))
	if tone > 0 and not foe:
		var lr: Rect2 = cells.get(&"light1" if tone == 1 else &"light2", Rect2())
		var ls: = lr.size / px
		ci.draw_texture_rect_region(sheet, Rect2(o + Vector2(PLATE.x - 2.0, 2.0) - ls * 0.5, ls), lr)

	var key: = int(e.get("key", 0))
	if key > 0 and key <= SquadBook.NUMBERS and not foe:
		var kr: Rect2 = cells.get(StringName("k%d" % key), Rect2())
		ci.draw_texture_rect_region(sheet, Rect2(o - Vector2(CAP_OUT, CAP_OUT), kr.size / px), kr)


static func fig_key(faction: int, fig: StringName, kind: int) -> StringName:
	return StringName("f%d|%s|%d" % [faction, fig, kind])





func _device_px() -> float:
	var s: float = get_viewport().get_final_transform().get_scale().x
	return clampf(s, 1.0, 3.0)


func _on_resized() -> void :



	pass



func _bake_step() -> void :
	if DisplayServer.get_name() == "headless":
		return
	if _vp != null:
		_bake_frames += 1
		if _bake_frames < 3:
			return
		var img: = _vp.get_texture().get_image()
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			sheet = ImageTexture.create_from_image(img)
			sheet_px = float(_vp.get_meta(&"px"))
			cells = _vp.get_meta(&"cells")
			for id in _nodes:
				(_nodes[id] as Mark).queue_redraw()
		_vp.queue_free()
		_vp = null
		return
	var px: = _device_px()
	if sheet != null and is_equal_approx(px, _baked_for):
		return
	_baked_for = px
	_bake(px)





func _bake(px: float) -> void :
	Dossier.type()
	var painter: = _Painter.new()
	painter.px = px
	painter.plate = PLATE
	painter.cut = CUT
	painter.pad = PAD
	painter.cap = CAP
	painter.digit_px = DIGIT_PX
	var plate_px: = Vector2i(ceili((PLATE.x + PAD * 2.0) * px), ceili((PLATE.y + PAD * 2.0) * px))
	for name in [&"plate", &"plate_held", &"plate_hot"]:
		painter.lay(name, plate_px)
	painter.lay(&"white", Vector2i(4, 4))
	var light_px: = Vector2i(ceili(12.0 * px), ceili(12.0 * px))
	painter.lay(&"light1", light_px)
	painter.lay(&"light2", light_px)
	var font: Font = Dossier.num_font
	for d in 10:
		var w: = font.get_string_size(str(d), HORIZONTAL_ALIGNMENT_LEFT, -1, DIGIT_PX).x
		painter.lay(StringName("d%d" % d), Vector2i(ceili((w + 1.0) * px), ceili(8.0 * px)))
	painter.lay(&"dx", Vector2i(ceili((font.get_string_size("×", HORIZONTAL_ALIGNMENT_LEFT, -1, DIGIT_PX).x + 1.0) * px), 
		ceili(8.0 * px)))
	var cap_px: = Vector2i(ceili(CAP.x * px), ceili((CAP.y + 1.0) * px))
	for k in range(1, SquadBook.NUMBERS + 1):
		painter.lay(StringName("k%d" % k), cap_px)

	var box: = Vector2(FIG_BOX.x * px, FIG_BOX.y * px)
	for f in Faction.NAME.size():
		var names: Array = []
		for fig in FIGURES.ORDER:
			names.append([fig, -1])
		for kind in Vehicle.Kind.size():
			names.append([FIGURES.hull_name(kind), kind])
		for nk in names:
			var tex: Texture2D = FIGURES.texture(f, nk[0], int(nk[1]))
			if tex == null:
				continue
			var img: Image = tex.get_image()
			if img == null or img.is_empty():
				continue
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			var used: = img.get_used_rect()
			if used.size.x < 2 or used.size.y < 2:
				continue
			var cut: = img.get_region(used)
			var k: = minf(box.x / float(cut.get_width()), box.y / float(cut.get_height()))
			var sz: = Vector2i(maxi(1, roundi(cut.get_width() * k)), maxi(1, roundi(cut.get_height() * k)))
			cut.resize(sz.x, sz.y, Image.INTERPOLATE_LANCZOS)
			var key: = fig_key(f, nk[0], int(nk[1]))
			painter.lay(key, sz)
			painter.figs[key] = ImageTexture.create_from_image(cut)
	var height: = painter.cur.y + painter.row_h + 2
	_vp = SubViewport.new()
	_vp.disable_3d = true
	_vp.transparent_bg = true
	_vp.size = Vector2i(painter.width, height)
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	_vp.oversampling_override = px
	_vp.set_meta(&"px", px)
	_vp.set_meta(&"cells", painter.cells)
	add_child(_vp)
	_vp.add_child(painter)
	_bake_frames = 0




class _Painter:
	extends Control
	var px: = 1.0
	var cells: = {}
	var figs: = {}

	var plate: = Vector2(44.0, 30.0)
	var cut: = 8.0
	var pad: = 8.0
	var cap: = Vector2(12.0, 12.0)
	var digit_px: = 9

	var cur: = Vector2i(2, 2)
	var row_h: = 0
	var width: = 1024


	func lay(name: StringName, size: Vector2i) -> void :
		if cur.x + size.x + 2 > width:
			cur = Vector2i(2, cur.y + row_h + 2)
			row_h = 0
		cells[name] = Rect2(Rect2i(cur, size))
		cur.x += size.x + 2
		row_h = maxi(row_h, size.y)

	func _draw() -> void :
		for name in cells:
			var r: Rect2 = cells[name]
			var s: = String(name)
			if figs.has(name):
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				draw_texture_rect(figs[name], r, false)
				continue
			draw_set_transform(r.position, 0.0, Vector2(px, px))
			if s.begins_with("plate"):
				_plate(s)
			elif s == "white":
				draw_rect(Rect2(Vector2.ZERO, r.size / px), Color.WHITE)
			elif s.begins_with("light"):
				var col: Color = Dossier.WARN if s == "light1" else Dossier.BAD
				draw_circle(Vector2(6.0, 6.0), 4.8, Color(col, 0.2), true, -1.0, true)
				draw_circle(Vector2(6.0, 6.0), 2.4, col, true, -1.0, true)
			elif s.begins_with("d"):
				draw_string(Dossier.num_font, Vector2(0.5, 7.0), "×" if s == "dx" else s.substr(1), 
					HORIZONTAL_ALIGNMENT_LEFT, -1, digit_px, Color.WHITE)
			elif s.begins_with("k"):
				_cap(String(s.substr(1)).replace("10", "0"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)



	func _plate(which: String) -> void :
		var r: = Rect2(Vector2(pad, pad), plate)
		var held: = which == "plate_held"
		var box: = StyleBoxFlat.new()
		box.corner_radius_top_right = int(cut)
		box.corner_detail = 1
		box.shadow_size = 5
		box.shadow_offset = Vector2(0.0, 2.0)
		box.shadow_color = Color(0.0, 0.0, 0.0, 0.22)
		box.bg_color = Color(Dossier.GLASS, 0.92 if held else (0.86 if which == "plate_hot" else 0.76))
		draw_style_box(box, r)
		draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x - cut, r.position.y), 
			Vector2(r.end.x, r.position.y + cut), Vector2(r.end.x, r.position.y + 11.0), 
			Vector2(r.position.x, r.position.y + 11.0)]), 
			PackedColorArray([Color(1.0, 1.0, 1.0, 0.075), Color(1.0, 1.0, 1.0, 0.075), 
			Color(1.0, 1.0, 1.0, 0.02), Color(1.0, 1.0, 1.0, 0.0), Color(1.0, 1.0, 1.0, 0.0)]))
		if not held:
			return
		var g: = 3.0
		var arm: = 6.0
		var tl: = r.position - Vector2(g, g)
		var br: = r.end + Vector2(g, g)
		var tick: = Color(1.0, 1.0, 1.0, 0.75)
		draw_line(tl + Vector2(cap.x + 2.0, 0.0), tl + Vector2(cap.x + 2.0 + arm, 0.0), tick, 1.2, true)
		draw_line(br, br - Vector2(arm, 0.0), tick, 1.2, true)
		draw_line(br, br - Vector2(0.0, arm), tick, 1.2, true)
		draw_polyline_colors(PackedVector2Array([Vector2(r.position.x, r.position.y + 0.5), 
			Vector2(r.end.x - cut - 2.0, r.position.y + 0.5)]), 
			PackedColorArray([Color(Dossier.GOLD, 0.9), Color(Dossier.GOLD, 0.25)]), 1.0)



		if UnitMarks.held_rim_on:
			var h: = 0.5
			draw_polyline(PackedVector2Array([Vector2(r.position.x + h, r.position.y + h), 
				Vector2(r.end.x - cut, r.position.y + h), Vector2(r.end.x - h, r.position.y + cut), 
				Vector2(r.end.x - h, r.end.y - h), Vector2(r.position.x + h, r.end.y - h), 
				Vector2(r.position.x + h, r.position.y + h)]), Color(Dossier.GOLD, 0.78), 1.0, true)


	func _cap(k: String) -> void :
		var r: = Rect2(Vector2.ZERO, cap)

		draw_rect(r, Color(0.115, 0.13, 0.15, 0.97))
		draw_rect(r.grow(-0.5), Color(Dossier.INK, 0.46), false, 1.0)
		draw_line(Vector2(0.5, r.end.y + 0.5), Vector2(r.end.x - 0.5, r.end.y + 0.5), Color(0.0, 0.0, 0.0, 0.55), 1.0)
		var f: Font = Dossier.num_font
		var w: = f.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		draw_string(f, Vector2((r.size.x - w) * 0.5, 9.4), k, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Dossier.INK)
