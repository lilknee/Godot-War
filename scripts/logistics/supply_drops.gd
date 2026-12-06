class_name SupplyDrops
extends Node
































static var on: bool = not UserArgs.args.has("--nosupplydrops")
static var test_fast: bool = UserArgs.args.has("--sdtest")

static var i: SupplyDrops = null

const FIRST_MIN: = 240.0
const FIRST_MAX: = 360.0
const EVERY_MIN: = 240.0
const EVERY_MAX: = 420.0
const VALUE_MIN: = 300.0
const VALUE_SPAN: = 300.0
const HOLD_MIN: = 30.0
const HOLD_MAX: = 60.0
const HOLD_R: = 20.0
const LAST_S: = 420.0
const LEAN: = 0.3
const NO_LEAN_ONE_IN: = 4







const LEAN_MIN: = 0.15
const LEAN_MAX: = 0.35
static var old_lean: = UserArgs.args.has("--olddroplean")




static var old_chute: = UserArgs.args.has("--oldchute")

const WIND_CALM: = 0.6
const WIND_HARD: = 2.4

const EARN_EVERY: = 30.0
const EARN_KEEP: = 7
const CLEAR_OF_BASE: = 70.0
const CLEAR_R: = 9.0

const CRATE_SCALE: = 1.5
const SMOKE_GREEN: = Color(0.15, 0.27, 0.11)
const TICK: = 0.25

const WORTH_HULL: = 5.0
const WORTH_BASE: = 12.0
const WORTH_SHED: = 6.0

const SMOKE_EVERY: = 28.0
const SMOKE_FOR: = 300.0

const FALL_MAX: = 150.0

const LEAD_MAX: = 30.0

const LOAD_BASE: = 700000


class Drop:
	extends RefCounted
	var id: = 0
	var at: = Vector3.ZERO
	var value: = 0
	var hold_s: = 45.0
	var bearing: = 0.0
	var born: = 0.0
	var down: = false
	var down_t: = 0.0
	var smoke_t: = 0.0
	var smoke_n: = 0

	var p: = 0.0
	var side: = -1
	var contested: = false
	var node: Node3D = null


var game = null

var clock: = 0.0
var shop = self
var drop: RoyaleDrop = null
var drops: Array[Drop] = []
var rng: = RandomNumberGenerator.new()
var _next_t: = 0.0
var _t: = 0.0
var _serial: = 0

var _plane: Resource = null
var _plane_asked: = false

var dealt: = 0
var taken: = 0
var last_taken: = [0, -1, 0]

var seen_n: = 0
var down_n: = 0
var told_n: = 0

var last_lean: = {}

var _earned: Array = []
var _earn_t: = 0.0



static func wanted(g) -> bool:
	if not on or g == null or g.get("cfg") == null or bool(g.get("_menu_backdrop")):
		return false
	if Hunt.on or Royale.on:
		return false
	return g.cfg.mode == MatchConfig.Mode.RTS or g.cfg.mode == MatchConfig.Mode.CAMPAIGN



static func round_start(g) -> void :
	if i != null and is_instance_valid(i):
		i.queue_free()
		i = null
	if not wanted(g):
		return
	var sd: = SupplyDrops.new()
	sd.game = g
	sd.name = "SupplyDrops"
	i = sd
	g.add_child(sd)


func _ready() -> void :
	rng.randomize()
	_next_t = rng.randf_range(FIRST_MIN, FIRST_MAX)
	if test_fast:
		_next_t = 5.0
	drop = RoyaleDrop.new()
	drop.setup(self)
	add_child(drop)

	var span: float = float(game.arena.half) + 300.0 if game.arena != null else 2400.0
	for mi: MultiMeshInstance3D in [drop._mm, drop._mm_low]:
		mi.custom_aabb = AABB(Vector3( - span, -30.0, - span), Vector3(span * 2.0, 500.0, span * 2.0))

	if ResourceLoader.exists(Bomber.SCENE):
		ResourceLoader.load_threaded_request(Bomber.SCENE)
		_plane_asked = true


func _exit_tree() -> void :
	if i == self:
		i = null
	for d in drops:
		_gone(d)




func _physics_process(delta: float) -> void :
	clock += delta
	if _plane_asked and ResourceLoader.load_threaded_get_status(Bomber.SCENE) == ResourceLoader.THREAD_LOAD_LOADED:
		_plane_asked = false
		_plane = ResourceLoader.load_threaded_get(Bomber.SCENE)
	if not _battle_up():
		return
	if not Net.puppet():
		_sample_income(delta)


		if preload("res://scripts/modes/first_battle_gate.gd").holds(game):
			_next_t = maxf(_next_t, clock + FIRST_MIN)
		if drops.is_empty() and clock >= _next_t:
			_next_t = clock + rng.randf_range(EVERY_MIN, EVERY_MAX)
			_deal()
		_t -= delta
		if _t <= 0.0:
			_t = TICK
			_judge(TICK)
	_tick_smoke()



func _battle_up() -> bool:
	if game.arena == null or game.map == null:
		return false
	var c = game.get("campaign")
	return c == null or int(c.live) >= 0


func _tick_smoke() -> void :
	for d in drops:
		if d.down and clock >= d.smoke_t and clock - d.down_t < SMOKE_FOR:
			d.smoke_t = clock + SMOKE_EVERY

			d.smoke_n += 1
			_smoke(d.at + (Vector3(-6.0, 0.0, 4.0) if d.smoke_n % 2 == 0 else Vector3(6.5, 0.0, -3.5)))





func _sample_income(delta: float) -> void :
	_earn_t -= delta
	if _earn_t > 0.0:
		return
	_earn_t = EARN_EVERY
	var sn = game.get("supply")
	if sn == null or not sn.has_method(&"earned_total"):
		return
	_earned.append([float(sn.earned_total(0)), float(sn.earned_total(1))])
	while _earned.size() > EARN_KEEP:
		_earned.remove_at(0)





func _behind() -> Array:
	if old_lean:
		return _behind_old()
	var terms: = {}
	terms["worth"] = [_worth_lead(), 0.2]
	var cq: = RtsConquest.of(game)
	if cq != null and float(cq.start) > 0.0:
		terms["tickets"] = [clampf((float(cq.tickets[0]) - float(cq.tickets[1])) / float(cq.start), -1.0, 1.0), 0.35]
		var n: int = cq._flags().size()
		if n > 0:
			terms["flags"] = [float(cq.held(0) - cq.held(1)) / float(n), 0.15]
	else:
		terms["worth"] = [_worth_lead(), 0.4]
	if _earned.size() >= 2:
		var a: Array = _earned[0]
		var b: Array = _earned[_earned.size() - 1]
		var i0: = float(b[0]) - float(a[0])
		var i1: = float(b[1]) - float(a[1])
		if i0 + i1 > 1.0:
			terms["income"] = [(i0 - i1) / (i0 + i1), 0.2 if cq != null else 0.35]
	var sn = game.get("supply")
	if sn != null and (sn.supply as Array).size() >= 2:
		var s0: = float(sn.supply[0])
		var s1: = float(sn.supply[1])
		terms["bank"] = [(s0 - s1) / (s0 + s1 + 300.0), 0.1 if cq != null else 0.25]
	var sum: = 0.0
	var w: = 0.0
	for k in terms:
		sum += float(terms[k][0]) * float(terms[k][1])
		w += float(terms[k][1])
	var score: = sum / maxf(w, 0.001)
	_lead_terms = terms
	if absf(score) < 0.03:
		return [-1, 0.0]
	return [0 if score < 0.0 else 1, clampf(absf(score) * 2.0, 0.0, 1.0)]



var _lead_terms: = {}



func _worth_lead() -> float:
	var b: = _behind_old()
	if int(b[0]) < 0:
		return 0.0
	return - float(b[1]) * 0.5 if int(b[0]) == 0 else float(b[1]) * 0.5



func _behind_old() -> Array:
	var worth: = [0.0, 0.0]
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.team >= 0 and s.team < 2:
			worth[s.team] += 1.0
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team >= 0 and v.team < 2:
			worth[v.team] += WORTH_HULL
	var sn = game.get("supply")
	if sn != null:
		for f in sn.fobs:
			if is_instance_valid(f) and f.team >= 0 and f.team < 2:
				worth[f.team] += WORTH_BASE
		for f in sn.facilities:
			if is_instance_valid(f) and f.team >= 0 and f.team < 2:
				worth[f.team] += WORTH_SHED
	var a: float = worth[0]
	var b: float = worth[1]
	if absf(a - b) < 1.0:
		return [-1, 0.0]
	return [0 if a < b else 1, clampf(absf(a - b) / maxf(a + b, 1.0) * 2.0, 0.0, 1.0)]



func _centre(t: int) -> Vector3:
	var sum: = Vector3.ZERO
	var n: = 0
	var sn = game.get("supply")
	if sn != null:
		for f in sn.fobs:
			if is_instance_valid(f) and f.team == t:
				sum += f.global_position
				n += 1
	if n == 0:
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and s.team == t:
				sum += s.global_position
				n += 1
	if n == 0:
		return Vector3.INF
	return sum / float(n)


func _deal() -> void :
	var at: = _point()
	if at == Vector3.INF:

		_next_t = clock + 20.0
		return
	_serial += 1

	var value: = int(snappedf(rng.randf_range(VALUE_MIN, VALUE_MIN + VALUE_SPAN) * SkirmishBalance.supply_k(), 50.0))
	var hold: = roundf(rng.randf_range(HOLD_MIN, HOLD_MAX))
	var bearing: = rng.randf() * TAU
	dealt += 1
	start(_serial, at, value, hold, bearing)
	print("[supplydrop] %d coming down at (%.0f, %.0f): %d supply, %.0f s to hold; %s" % [_serial, at.x, at.z, value, hold, str(last_lean)])
	PlayLog.note("DROP", "a supply drop coming down at %.0f,%.0f: %d supply, %.0f s to hold" % [at.x, at.z, value, hold])







func deal_near(near: Vector3, r_min: float, r_max: float, hold: float) -> Drop:
	if game == null or game.arena == null:
		return null
	var half: float = float(game.arena.half)
	var sn = game.get("supply")
	for try_i in 48:
		var ang: = rng.randf() * TAU
		var r: = rng.randf_range(r_min, r_max) * (1.0 + float(try_i) * 0.02)
		var q: = Vector3(near.x + cos(ang) * r, 0.0, near.z + sin(ang) * r)
		if absf(q.x) > half - 30.0 or absf(q.z) > half - 30.0:
			continue
		var p: Vector3 = HuntSpawns.open_ground(game, q)
		if p == Vector3.INF or not _clear_of_bases(sn, p) or not _clear_of_things(p):
			continue
		_serial += 1
		var value: = int(snappedf(rng.randf_range(VALUE_MIN, VALUE_MIN + VALUE_SPAN) * SkirmishBalance.supply_k(), 50.0))
		dealt += 1
		var d: = start(_serial, p, value, hold, rng.randf() * TAU)
		print("[supplydrop] %d coming down at (%.0f, %.0f) for the lesson: %d supply, %.0f s to hold" % [_serial, p.x, p.z, value, hold])
		PlayLog.note("DROP", "a supply drop coming down at %.0f,%.0f for the lesson: %d supply, %.0f s to hold" % [p.x, p.z, value, hold])
		return d
	return null



func _point() -> Vector3:
	var half: float = float(game.arena.half)
	var a: = _centre(0)
	var b: = _centre(1)
	if a == Vector3.INF:
		a = Vector3( - half * 0.5, 0.0, 0.0)
	if b == Vector3.INF:
		b = Vector3(half * 0.5, 0.0, 0.0)
	var beh: = _behind()


	if ThreeSides.active(game):
		var c3: = Vector3.ZERO
		var pts: Array[Vector3] = []
		for t3 in int(game.cfg.teams):
			var ct: = _centre(t3)
			if ct != Vector3.INF and not ThreeSides.is_out(t3):
				c3 += ct
				pts.append(ct)
		if pts.size() >= 2:
			c3 /= float(pts.size())
			if pts.size() == 3:

				var eq: = _equidistant(pts[0], pts[1], pts[2])
				if eq != Vector3.INF and eq.distance_to(c3) < half * 0.5:
					c3 = eq
			a = c3 - Vector3(half * 0.3, 0.0, 0.0)
			b = c3 + Vector3(half * 0.3, 0.0, 0.0)
			beh = [-1, 0.0]
	var lean: = 0.0
	if int(beh[0]) >= 0 and rng.randi() % NO_LEAN_ONE_IN != 0:
		if old_lean:
			lean = float(beh[1]) * rng.randf_range(0.35, 1.0) * LEAN
		else:

			lean = lerpf(LEAN_MIN, LEAN_MAX, float(beh[1])) * rng.randf_range(0.75, 1.0)

	var mid_t: = 0.5 + (lean if int(beh[0]) == 1 else - lean)
	var line: = b - a
	line.y = 0.0
	var dist: float = maxf(line.length(), 40.0)
	var along: = line.normalized() if line.length_squared() > 1.0 else Vector3.RIGHT
	var across: = Vector3( - along.z, 0.0, along.x)
	var sn = game.get("supply")
	for try_i in 40:

		var wide: = 1.0 + float(try_i) * 0.08
		var t: = mid_t + rng.randf_range(-0.08, 0.08) * wide
		var q: Vector3 = a + along * dist * t + across * rng.randf_range(-1.0, 1.0) * maxf(dist * 0.25, 40.0) * wide
		if absf(q.x) > half - 30.0 or absf(q.z) > half - 30.0:
			continue
		var p: Vector3 = HuntSpawns.open_ground(game, q)
		if p == Vector3.INF or not _clear_of_bases(sn, p) or not _clear_of_things(p):
			continue
		last_lean = {"behind": beh[0], "by": snappedf(float(beh[1]), 0.01), "lean": snappedf(lean, 0.01), 
			"t": snappedf(((p - a).dot(along)) / dist, 0.01)}
		for k in _lead_terms:
			last_lean[k] = snappedf(float(_lead_terms[k][0]), 0.01)
		return p
	return Vector3.INF




static func _equidistant(p0: Vector3, p1: Vector3, p2: Vector3) -> Vector3:
	var d: float = 2.0 * (p0.x * (p1.z - p2.z) + p1.x * (p2.z - p0.z) + p2.x * (p0.z - p1.z))
	if absf(d) < 1.0:
		return Vector3.INF
	var s0: float = p0.x * p0.x + p0.z * p0.z
	var s1: float = p1.x * p1.x + p1.z * p1.z
	var s2: float = p2.x * p2.x + p2.z * p2.z
	return Vector3((s0 * (p1.z - p2.z) + s1 * (p2.z - p0.z) + s2 * (p0.z - p1.z)) / d, 0.0, 
		(s0 * (p2.x - p1.x) + s1 * (p0.x - p2.x) + s2 * (p1.x - p0.x)) / d)



func _clear_of_things(p: Vector3) -> bool:
	var q: = PhysicsShapeQueryParameters3D.new()
	var b: = BoxShape3D.new()
	b.size = Vector3(CLEAR_R * 2.0, 6.0, CLEAR_R * 2.0)
	q.shape = b
	q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, 3.6, p.z))
	q.collision_mask = Soldier.LAYER_WORLD
	return game.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _clear_of_bases(sn, p: Vector3) -> bool:
	if sn == null:
		return true
	for f in sn.fobs:
		if is_instance_valid(f) and Vector2(f.global_position.x - p.x, f.global_position.z - p.z).length() < CLEAR_OF_BASE:
			return false
	return true






func start(id: int, at: Vector3, value: int, hold: float, bearing: float, down: = false) -> Drop:
	var d: = Drop.new()
	d.id = id
	d.at = at
	d.value = value
	d.hold_s = hold
	d.bearing = bearing
	d.born = clock
	drops.append(d)
	seen_n += 1
	if down:
		_landed(d)
		return d
	var half: float = float(game.arena.half)
	var lead: float = clampf(half * 1.2 / RoyaleDrop.PLANE_SPEED, RoyaleDrop.LEAD_S, LEAD_MAX)
	if old_chute:
		var l: RoyaleDrop.Load = drop.send_load(RoyaleDrop.Item.CRATE, -1, at, LOAD_BASE + id, -1, bearing, 0, lead)
		l.set_meta(&"supply_drop", id)
	else:

		var dir: = Vector3(cos(bearing), 0.0, sin(bearing))
		var drift: = CargoChute.predict(RoyaleDrop.ALT, dir * RoyaleDrop.PLANE_SPEED * 0.55, _wind())
		drop.send_flight(at - Vector3(drift.x, 0.0, drift.z), bearing, lead, 
			func(p: Vector3, fdir: Vector3) -> void : _release(d, p, fdir))
	SupplyDropMark.say("SUPPLY DROP COMING DOWN", SupplyDropMark.GREEN_INK)
	return d



func _release(d: Drop, p: Vector3, fdir: Vector3) -> void :
	if d.down or not drops.has(d):
		return
	var c: = _chute_of(d)
	c.start(p, fdir * RoyaleDrop.PLANE_SPEED * 0.55, d.at.y, _wind(), d.id * 31 + 5)


func _chute_of(d: Drop) -> CargoChute:
	var c: = CargoChute.new()
	c.name = "SupplyDrop%d" % d.id
	c.crate_scale = CRATE_SCALE
	var cfg = game.get("cfg")
	c.ground_col = Color(0.93, 0.94, 0.96, 0.55) if cfg != null and int(cfg.style) == MatchConfig.Style.SNOW\
	else (Color(0.74, 0.64, 0.48, 0.55) if cfg != null and int(cfg.style) == MatchConfig.Style.DESERT
		else Color(0.56, 0.51, 0.42, 0.55))
	add_child(c)
	c.landed.connect( func(_c: CargoChute) -> void :
		if not d.down:
			_landed(d))
	d.node = c
	return c


func _wind() -> Vector3:
	var w: = Weather.dir()
	return Vector3(w.x, 0.0, w.y) * lerpf(WIND_CALM, WIND_HARD, clampf(Weather.strength, 0.0, 1.0))



func sky_top() -> float:
	var top: = drop.sky_top() if drop != null else 0.0
	for c in get_children():
		if c is CargoChute and (c as CargoChute).stage <= CargoChute.Stage.DOWN:
			top = maxf(top, (c as CargoChute).global_position.y + CargoChute.H + CargoChute.LINES_L + 2.0)
	return top



func load_landed(l: RoyaleDrop.Load) -> void :
	var id: = l.id - LOAD_BASE
	var d: = of(id)
	if d != null and not d.down:
		_landed(d)



func load_down(_l) -> void :
	pass


func _landed(d: Drop) -> void :
	d.down = true
	d.down_t = clock
	d.smoke_t = clock + SMOKE_EVERY
	down_n += 1
	_smoke(d.at + Vector3(-6.0, 0.0, 4.0))
	_smoke(d.at + Vector3(6.5, 0.0, -3.5))


	if not old_chute:
		var c: CargoChute = d.node as CargoChute if d.node is CargoChute else null
		if c == null:
			c = _chute_of(d)
		if c.stage <= CargoChute.Stage.DOWN:
			c.place_down(d.at, _wind(), d.id * 31 + 5)
		return
	if d.node == null:
		d.node = HuntDrops.box()
		d.node.name = "SupplyDrop%d" % d.id
		add_child(d.node)
		d.node.global_position = d.at
		d.node.rotation.y = float(d.id) * 1.7
		d.node.scale = Vector3.ONE * CRATE_SCALE


func of(id: int) -> Drop:
	for d in drops:
		if d.id == id:
			return d
	return null


func _gone(d: Drop) -> void :

	if d.node is CargoChute and is_instance_valid(d.node):
		(d.node as CargoChute).let_go()
	elif d.node != null and is_instance_valid(d.node):
		d.node.queue_free()
	d.node = null

	if not Net.puppet() and _next_t < clock + 50000.0:
		_next_t = clock + rng.randf_range(EVERY_MIN, EVERY_MAX)


func _smoke(at: Vector3) -> void :
	if game == null or not game.is_inside_tree():
		return
	var c: = SmokeCloud.new()
	game.add_child(c)
	c.ignite(at, -1, -1, false)
	c.tint(SMOKE_GREEN)
	if game.has_method("register_smoke"):
		game.register_smoke(c)




func _judge(dt: float) -> void :
	for k in range(drops.size() - 1, -1, -1):
		var d: = drops[k]
		if not d.down:

			if clock - d.born > FALL_MAX:
				_landed(d)
			continue
		if d.side < 0 and d.p <= 0.0 and clock - d.down_t > LAST_S:
			_gone(d)
			drops.remove_at(k)
			continue
		_judge_one(d, dt)
		if d.p >= 1.0:
			_take(d)
			drops.remove_at(k)



func _there(at: Vector3) -> Dictionary:
	var out: = {}
	for s in game.near(at, HOLD_R):
		if not is_instance_valid(s) or s.dead or s.downed or s.surrendered or s.team < 0 or s.below:
			continue
		if Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length() <= HOLD_R:
			out[s.team] = int(out.get(s.team, 0)) + 1
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team < 0 or v.heli != null or v.dressing:
			continue
		if Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length() <= HOLD_R:
			out[v.team] = int(out.get(v.team, 0)) + 1
	return out


func _judge_one(d: Drop, dt: float) -> void :
	var there: = _there(d.at)
	d.contested = there.size() > 1
	if d.contested:
		return
	if there.is_empty():
		d.p = maxf(d.p - dt / (d.hold_s * 4.0), 0.0)
		if d.p <= 0.0:
			d.side = -1
		return
	var s: int = there.keys()[0]
	if d.side < 0 or d.side == s:
		d.side = s
		d.p = minf(d.p + dt / d.hold_s, 1.0)
		return
	d.p -= dt / (d.hold_s * 0.5)
	if d.p <= 0.0:
		d.p = 0.0
		d.side = s



func _force_at(side: int, at: Vector3) -> int:
	var count: = {}
	for s in game.near(at, HOLD_R):
		if not is_instance_valid(s) or s.dead or s.downed or s.surrendered or s.below or s.team != side:
			continue
		if Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length() <= HOLD_R:
			var f: = int(s.force)
			count[f] = int(count.get(f, 0)) + 1

	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != side or v.heli != null or v.dressing:
			continue
		if Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length() <= HOLD_R:
			var fv: = int(v.force)
			count[fv] = int(count.get(fv, 0)) + 1
	var best: = -1
	var best_n: = 0
	for f in count:
		if int(count[f]) > best_n:
			best_n = int(count[f])
			best = int(f)
	return best


func _take(d: Drop) -> void :
	taken += 1
	_pay(d)
	last_taken = [d.id, d.side, d.value]
	_gone(d)
	took_word(d.side, d.value)
	print("[supplydrop] %d taken by side %d: +%d supply" % [d.id, d.side, d.value])
	PlayLog.note("DROP", "a supply drop taken by side %d: +%d supply" % [d.side, d.value])


func _pay(d: Drop) -> void :
	var c = game.get("campaign")
	if c != null and c.get("war") != null:
		var sy = c.war.system("drops")
		if sy != null:
			sy.owed.append([d.side, float(d.value)])
			return
	if game.get("supply") != null:
		game.supply.credit(d.side, float(d.value), _force_at(d.side, d.at))



func took_word(side: int, value: int) -> void :
	var cfg = game.get("cfg")
	if cfg != null and bool(cfg.get("spectator")):
		SupplyDropMark.say("SUPPLY DROP TAKEN  +%s" % ConsoleLook.thousands(value), SupplyDropMark.GREEN_INK)
	elif side == int(game.player_team):
		SupplyDropMark.say("SUPPLY DROP SECURED  +%s SUPPLY" % ConsoleLook.thousands(value), SupplyDropMark.GREEN_INK)
	else:
		SupplyDropMark.say("THE ENEMY TOOK THE SUPPLY DROP", Dossier.WARN)





func net_state(list: Array, taken_now: Array) -> void :
	var keep: = {}
	for e: Dictionary in list:
		keep[int(e.id)] = true
		var d: = of(int(e.id))
		if d == null:
			d = start(int(e.id), e.at, int(e.value), float(e.hold), float(e.bearing), bool(e.down))
		if bool(e.down) and not d.down:
			_landed(d)
		d.p = float(e.p)
		d.side = int(e.side)
		d.contested = bool(e.contested)
	for k in range(drops.size() - 1, -1, -1):
		if not keep.has(drops[k].id):
			_gone(drops[k])
			drops.remove_at(k)
	if int(taken_now[0]) != int(last_taken[0]):
		var first: bool = int(last_taken[0]) == 0 and seen_n == 0
		last_taken = taken_now
		if int(taken_now[0]) != 0 and not first:
			told_n += 1
			took_word(int(taken_now[1]), int(taken_now[2]))






func wanted_by(_team: int) -> Drop:
	for d in drops:
		return d
	return null



func test_take(d: Drop, side: int) -> void :
	d.side = side
	_take(d)
	drops.erase(d)



func test_deal() -> void :
	_next_t = clock + 99999.0
	_deal()
