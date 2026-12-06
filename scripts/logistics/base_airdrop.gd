class_name BaseAirdrop
extends Node





























static var on: bool = not UserArgs.args.has("--nobaseairdrop")

static var plane: bool = UserArgs.args.has("--baseairdropplane")
static var test_fast: bool = UserArgs.args.has("--batest")

static var i: BaseAirdrop = null

const FIRST_MIN: = 100.0
const FIRST_MAX: = 130.0
const EVERY_MIN: = 105.0
const EVERY_MAX: = 135.0
const VALUE_MIN: = 60
const VALUE_MAX: = 120

const ALT: = 100.0
const LEAD: = 13.0

const SPOT_IN: = 9.0
const SPOT_OUT: = 15.0
const CLEAR_R: = 2.6

const WIND_CALM: = 0.6
const WIND_HARD: = 2.4

const KEEP_S: = 6.0

const LIFE_S: = 60.0



const AI_SUPPLY: = preload("res://scripts/logistics/ai_supply.gd")

class Drop:
	extends RefCounted
	var id: = 0
	var team: = 0
	var force: = -1
	var at: = Vector3.ZERO
	var release: = Vector3.ZERO
	var bearing: = 0.0
	var value: = 0
	var t0: = 0.0
	var paid: = false
	var down: = false
	var down_t: = 0.0
	var chute: CargoChute = null
	var flying: = false


var game = null

var clock: = 0.0
var shop = self
var drop: RoyaleDrop = null
var drops: Array[Drop] = []
var rng: = RandomNumberGenerator.new()
var _next: = {}
var _serial: = 0

var dealt: = 0
var paid_n: = 0
var paid_supply: = 0
var seen_n: = 0
var down_n: = 0


static func wanted(g) -> bool:
	if not on or g == null or g.get("cfg") == null or bool(g.get("_menu_backdrop")):
		return false
	if Hunt.on or Royale.on:
		return false
	return g.cfg.mode == MatchConfig.Mode.RTS and not bool(g.cfg.backdrop)



static func round_start(g) -> void :
	if i != null and is_instance_valid(i):
		i.queue_free()
		i = null
	if not wanted(g):
		return
	var b: = BaseAirdrop.new()
	b.game = g
	b.name = "BaseAirdrop"
	i = b
	g.add_child(b)


func _ready() -> void :
	rng.randomize()

	if not plane:
		return
	drop = RoyaleDrop.new()
	drop.setup(self)
	add_child(drop)
	var span: float = float(game.arena.half) + 300.0 if game.arena != null else 2400.0
	for mi: MultiMeshInstance3D in [drop._mm, drop._mm_low]:
		mi.custom_aabb = AABB(Vector3( - span, -30.0, - span), Vector3(span * 2.0, 500.0, span * 2.0))


func _exit_tree() -> void :
	if i == self:
		i = null



func sky_top() -> float:
	var top: = drop.sky_top() if drop != null else 0.0
	for c in get_children():
		if c is CargoChute and (c as CargoChute).stage <= CargoChute.Stage.DOWN:
			top = maxf(top, (c as CargoChute).global_position.y + CargoChute.H + CargoChute.LINES_L + 2.0)
	return top


func _physics_process(delta: float) -> void :
	clock += delta
	if game == null or game.arena == null or game.get("match_over") == true:
		return
	var tp: int = game._prof_begin()
	_tick()
	game._prof_end(&"base_airdrop", tp)



func _tick() -> void :
	if not Net.puppet():
		_schedule()
	for k in range(drops.size() - 1, -1, -1):
		var d: = drops[k]

		if d.flying and not plane and clock - d.t0 >= LEAD:
			_release(d, d.release + Vector3.UP * ALT, Vector3(cos(d.bearing), 0.0, sin(d.bearing)), clock - d.t0 - LEAD)
		if d.down and not d.paid and not Net.puppet():
			_pay(d)
		if d.down and clock - d.down_t >= KEEP_S and d.chute != null and is_instance_valid(d.chute):
			d.chute.let_go()
		if clock - d.t0 > LIFE_S and (d.chute == null or not is_instance_valid(d.chute)):
			drops.remove_at(k)




func _schedule() -> void :
	var sn = game.get("supply")
	if sn == null or not sn.has_method(&"main_bases"):
		return
	var mains: Dictionary = sn.main_bases()
	for key in mains:
		if not _next.has(key):
			_next[key] = clock + (5.0 if test_fast else rng.randf_range(FIRST_MIN, FIRST_MAX))
	for key in _next.keys():
		if clock < float(_next[key]):
			continue
		_next[key] = clock + rng.randf_range(EVERY_MIN, EVERY_MAX)
		var f: Fob = _base_of(sn, key, mains)
		if f != null:
			_deal(key, f)



func _base_of(sn, key, mains: Dictionary) -> Fob:
	var m = mains.get(key)
	if m != null and is_instance_valid(m) and bool(m.built) and float(m.hp) > 0.0:
		return m
	var team: int = key if key is int else (key as Vector2i).x
	var force: int = -1 if key is int else (key as Vector2i).y
	var gate: Vector3 = sn.gates[team] if team >= 0 and team < sn.gates.size() else Vector3.ZERO
	var best: Fob = null
	var best_d: = INF
	for f in sn.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if force >= 0 and f.force >= 0 and f.force != force:
			continue
		var dd: float = f.global_position.distance_to(gate) if gate != Vector3.INF else 0.0
		if dd < best_d:
			best_d = dd
			best = f
	return best


func _deal(key, f: Fob) -> void :
	var at: = _spot(f)
	if at == Vector3.INF:
		return
	_serial += 1
	var value: = VALUE_MIN + 10 * rng.randi_range(0, (VALUE_MAX - VALUE_MIN) / 10)

	value = AI_SUPPLY.crate(game, f.team, value)

	var sn = game.supply
	var gate: Vector3 = sn.gates[f.team] if f.team >= 0 and f.team < sn.gates.size() else Vector3.INF
	var dir: = (f.global_position - gate) if gate != Vector3.INF else Vector3(1.0, 0.0, 0.0)
	dir.y = 0.0
	if dir.length() < 1.0:
		dir = Vector3(1.0, 0.0, 0.0)
	var bearing: = atan2(dir.z, dir.x) + rng.randf_range(-0.35, 0.35)
	var force: = -1 if key is int else (key as Vector2i).y
	dealt += 1
	start(_serial, f.team, force, at, bearing, value, 0.0)
	if PlayLog.on:
		PlayLog.note("AIRDROP", "%s's base at %s: %d supply on its way" % [PlayLog.side(f.team), PlayLog.at(f), value])




func _spot(f: Fob) -> Vector3:
	var half: float = float(game.arena.half)
	var base: = f.global_position
	var a0: = rng.randf() * TAU
	for k in 24:
		var r: = lerpf(SPOT_IN, SPOT_OUT, float(k % 4) / 3.0)
		var a: = a0 + TAU * float(k) / 24.0 * 5.0
		var q: = base + Vector3(cos(a) * r, 0.0, sin(a) * r)
		if absf(q.x) > half - 20.0 or absf(q.z) > half - 20.0:
			continue
		var p: Vector3 = HuntSpawns.open_ground(game, q)
		if p == Vector3.INF or p.distance_to(base) > SPOT_OUT + 4.0:
			continue
		if _clear(p):
			return p
	return Vector3.INF


func _clear(p: Vector3) -> bool:
	var q: = PhysicsShapeQueryParameters3D.new()
	var b: = BoxShape3D.new()
	b.size = Vector3(CLEAR_R * 2.0, 5.0, CLEAR_R * 2.0)
	q.shape = b
	q.transform = Transform3D(Basis.IDENTITY, Vector3(p.x, 2.8, p.z))
	q.collision_mask = Soldier.LAYER_WORLD
	return game.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


func _pay(d: Drop) -> void :
	d.paid = true
	var sn = game.get("supply")
	if sn == null:
		return
	sn.credit(d.team, float(d.value), d.force if d.force >= 0 else SupplyNet.SIDE)
	sn.earned[d.team] = float(sn.earned.get(d.team, 0.0)) + float(d.value)
	paid_n += 1
	paid_supply += d.value
	if PlayLog.on:
		PlayLog.note("AIRDROP", "%s +%d supply, landed at %.0f,%.0f" % [PlayLog.side(d.team), d.value, d.at.x, d.at.z])
	_tally(d)


func _tally(d: Drop) -> void :
	var sn = game.get("supply")
	if sn == null or not sn.has_method(&"announce"):
		return
	var me: int = int(game.player_team) if game.get("player_team") is int else 0
	if d.team == me:
		sn.announce(d.at + Vector3(0.0, 2.2, 0.0), [["+%d" % d.value, "AIRDROP", Color(0.62, 0.9, 0.64)]])






func start(id: int, team: int, force: int, at: Vector3, bearing: float, value: int, age: float) -> Drop:
	var d: = Drop.new()
	d.id = id
	d.team = team
	d.force = force
	d.at = at
	d.bearing = bearing
	d.value = value
	d.t0 = clock - age
	drops.append(d)
	seen_n += 1
	var dir: = Vector3(cos(bearing), 0.0, sin(bearing))
	var wind: = _wind()
	var drift: = CargoChute.predict(ALT, dir * RoyaleDrop.PLANE_SPEED * 0.55, wind)
	d.release = at - Vector3(drift.x, 0.0, drift.z)
	if age < LEAD:
		d.flying = true

		if plane:
			drop.send_flight(d.release, bearing, LEAD - age, func(p: Vector3, fdir: Vector3) -> void : _release(d, p, fdir, 0.0), ALT)
	else:
		_release(d, d.release + Vector3.UP * ALT, dir, age - LEAD)
	return d


func _release(d: Drop, p: Vector3, fdir: Vector3, age: float) -> void :
	d.flying = false
	var c: = CargoChute.new()
	c.name = "Airdrop%d" % d.id
	c.ground_col = _ground_col()
	add_child(c)
	c.landed.connect( func(_c: CargoChute) -> void : _landed(d))
	c.start(p, fdir * RoyaleDrop.PLANE_SPEED * 0.55, d.at.y, _wind(), d.id * 7919 + d.team, age)
	d.chute = c


func _landed(d: Drop) -> void :
	if d.down:
		return
	d.down = true
	d.down_t = clock
	down_n += 1



func _wind() -> Vector3:
	var w: = Weather.dir()
	var k: = lerpf(WIND_CALM, WIND_HARD, clampf(Weather.strength, 0.0, 1.0))
	return Vector3(w.x, 0.0, w.y) * k


func _ground_col() -> Color:
	var cfg = game.get("cfg")
	if cfg != null and int(cfg.style) == MatchConfig.Style.SNOW:
		return Color(0.93, 0.94, 0.96, 0.55)
	if cfg != null and int(cfg.style) == MatchConfig.Style.DESERT:
		return Color(0.74, 0.64, 0.48, 0.55)
	return Color(0.56, 0.51, 0.42, 0.55)


func of(id: int) -> Drop:
	for d in drops:
		if d.id == id:
			return d
	return null



func net_state(list: Array) -> void :
	for e: Dictionary in list:
		var d: = of(int(e.id))
		if d == null:
			if float(e.age) < LIFE_S - 5.0:
				d = start(int(e.id), int(e.team), int(e.force), e.at as Vector3, float(e.bearing), int(e.value), float(e.age))
			else:
				continue
		if bool(e.paid) and not d.paid:
			d.paid = true
			paid_n += 1
			_tally(d)



func test_deal(f: Fob) -> void :
	_deal(f.team if f.force < 0 else Vector2i(f.team, f.force), f)
