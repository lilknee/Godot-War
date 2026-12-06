class_name HuntDrops
extends RefCounted






















enum Kind{SUPPLY, AMMO}
const FIRST_S: = 75.0
const EVERY_MIN: = 80.0
const EVERY_MAX: = 130.0

const AMMO_ONE_IN: = 3
const SUPPLY_VALUE: = 800.0
const TAKE_R: = 8.0

const IN_MARGIN: = 60.0
const SMOKE_EVERY: = 26.0
const SMOKE_FOR: = 240.0

const LAST_S: = 420.0
const TICK: = 0.5

const GREEN: = Color(0.3, 0.5, 0.24)
const RED: = Color(0.6, 0.07, 0.065)

const AI_REACH: = 650.0

class Drop:
	extends RefCounted
	var id: = 0
	var kind: = 0
	var at: = Vector3.ZERO
	var down: = false
	var down_t: = 0.0
	var smoke_t: = 0.0
	var taken: = false
	var by: = -1
	var node: Node3D = null
	var crate = null

var hunt = null
var game: Node = null
var drops: Array[Drop] = []
var rng: = RandomNumberGenerator.new()
var _next_t: = FIRST_S
var _t: = 0.0
var _serial: = 0
var dealt: = 0
var taken: = 0


func _init(h) -> void :
	hunt = h
	game = h.game
	rng.seed = int(game.cfg.hunt_dice) * 13 + 5



func tick(delta: float, clock: float) -> void :
	if clock >= _next_t:
		_next_t = clock + rng.randf_range(EVERY_MIN, EVERY_MAX)
		_deal(clock)
	_t -= delta
	if _t > 0.0:
		return
	_t = TICK
	for i in range(drops.size() - 1, -1, -1):
		var d: = drops[i]
		if not d.down or d.taken:
			continue
		if clock - d.down_t > LAST_S and d.kind == Kind.SUPPLY:
			_gone(d)
			drops.remove_at(i)
			continue
		if d.kind == Kind.AMMO:
			if d.crate == null or not is_instance_valid(d.crate) or d.crate.spent():
				drops.remove_at(i)
			continue
		var who = _first_to(d.at)
		if who != null:
			_take(d, int(who.team))
			drops.remove_at(i)



func tick_smoke(_delta: float, clock: float) -> void :
	for d in drops:
		if not d.down or d.taken or clock - d.down_t > SMOKE_FOR:
			continue
		if clock >= d.smoke_t:
			d.smoke_t = clock + SMOKE_EVERY
			_smoke(d)



func _deal(clock: float) -> void :
	var ring: HuntRing = hunt.ring
	var at: = Vector3.INF
	for _try in 40:
		var n: Array = ring.next(clock) if ring != null else [Vector2.ZERO, float(game.arena.half) * 0.6]
		var r: float = maxf(float(n[1]) - IN_MARGIN, 20.0)
		var a: = rng.randf() * TAU
		var p: Vector2 = (n[0] as Vector2) + Vector2(cos(a), sin(a)) * sqrt(rng.randf()) * r
		var q: = HuntSpawns.open_ground(game, Vector3(p.x, 0.0, p.y))
		if q != Vector3.INF:
			at = q
			break
	if at == Vector3.INF:
		return
	_serial += 1
	var kind: = Kind.AMMO if rng.randi() % AMMO_ONE_IN == 0 else Kind.SUPPLY
	var bearing: = rng.randf() * TAU
	dealt += 1
	start(_serial, kind, at, bearing)
	if hunt.net != null:
		hunt.net.send_drop(_serial, kind, at, bearing)
	print("[hunt] %s drop %d coming down at (%.0f, %.0f), %.0f s" % ["AMMO" if kind == Kind.AMMO else "SUPPLY", 
		_serial, at.x, at.z, clock])




func start(id: int, kind: int, at: Vector3, bearing: float, down: = false) -> void :
	var d: = Drop.new()
	d.id = id
	d.kind = kind
	d.at = at
	drops.append(d)
	if down:
		landed(id)
		return
	if hunt.drop != null:
		var l: RoyaleDrop.Load = hunt.drop.send_load(RoyaleDrop.Item.CRATE, -1, at, HuntShop.DROP_ID + id, -1, bearing)
		l.set_meta(&"hunt_drop", id)
	hunt.hud.feed_line("%s DROP COMING DOWN" % ("AMMO" if kind == Kind.AMMO else "SUPPLY"))




func landed(id: int) -> void :
	var d: = of(id)
	if d == null or d.down:
		return
	d.down = true
	d.down_t = float(hunt.clock)
	d.smoke_t = d.down_t + SMOKE_EVERY
	_smoke(d)
	if d.kind == Kind.SUPPLY:
		d.node = _box()
		game.add_child(d.node)
		d.node.global_position = d.at
		d.node.rotation.y = float(id) * 1.7
	elif not Net.puppet():
		var c = game.put_crate(0, d.at, float(id) * 1.7)
		if c != null:
			c.set_meta(&"royale_open", true)
			d.crate = c


func of(id: int) -> Drop:
	for d in drops:
		if d.id == id:
			return d
	return null



func _first_to(at: Vector3):
	for s: Soldier in game.near(at, TAKE_R):
		if s.dead or s.downed or s.surrendered or s.team < 0 or s.carrier != null:
			continue
		if Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length() <= TAKE_R:
			return s
	return null



func _take(d: Drop, team: int) -> void :
	taken += 1
	if game.supply != null:
		game.supply.credit(team, SUPPLY_VALUE)
	took(d.id, team)
	if hunt.net != null:
		hunt.net.send_taken(d.id, team)
	print("[hunt] %s took supply drop %d (+%d)" % [HuntSlots.team_word(team, int(game.cfg.teams)), d.id, int(SUPPLY_VALUE)])



func took(id: int, team: int) -> void :
	var d: = of(id)
	if d != null:
		d.taken = true
		d.by = team
		_gone(d)
		if Net.puppet():
			drops.erase(d)
	var whose: = "YOUR TEAM" if team == game.player_team and not game.cfg.spectator\
	else HuntSlots.team_word(team, int(game.cfg.teams))
	hunt.hud.feed_line("%s TOOK THE SUPPLY DROP" % whose)


func _gone(d: Drop) -> void :
	if d.node != null and is_instance_valid(d.node):
		d.node.queue_free()
	d.node = null



func _smoke(d: Drop) -> void :
	if game == null or not game.is_inside_tree():
		return
	for k in 2:
		var off: = Vector3(3.0, 0.0, -2.0) if k == 1 else Vector3(-1.2, 0.0, 1.4)
		var c: = SmokeCloud.new()
		game.add_child(c)
		c.ignite(d.at + off, -1, -1, false)
		c.tint(GREEN if d.kind == Kind.SUPPLY else RED)
		if game.has_method("register_smoke"):
			game.register_smoke(c)



func _box() -> Node3D:
	return box()


static func box() -> Node3D:
	var n: = Node3D.new()
	n.name = "HuntSupply"
	var olive: = StandardMaterial3D.new()
	olive.albedo_color = Color(0.27, 0.29, 0.21)
	olive.roughness = 0.92
	var wood: = StandardMaterial3D.new()
	wood.albedo_color = Color(0.42, 0.33, 0.22)
	wood.roughness = 0.95
	var pallet: = MeshInstance3D.new()
	var pm: = BoxMesh.new()
	pm.size = Vector3(1.5, 0.14, 1.2)
	pallet.mesh = pm
	pallet.material_override = wood
	pallet.position = Vector3(0.0, 0.07, 0.0)
	n.add_child(pallet)

	var box: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(1.3, 0.85, 1.0)
	box.mesh = bm
	box.material_override = olive
	box.position = Vector3(0.0, 0.14 + 0.425 + 0.004, 0.0)
	n.add_child(box)
	return n




func near_for(_team: int, from: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: = AI_REACH
	for d in drops:
		if not d.down or d.taken:
			continue
		if d.kind == Kind.AMMO and (d.crate == null or not is_instance_valid(d.crate) or d.crate.spent()):
			continue
		var dist: = Vector2(d.at.x - from.x, d.at.z - from.z).length() + (150.0 if d.kind == Kind.AMMO else 0.0)
		if dist < best_d:
			best_d = dist
			best = d.at
	return best




func waiting() -> Array:
	var out: Array = []
	var clock: float = hunt.clock
	for d in drops:
		if not d.down or d.taken:
			continue
		if d.kind == Kind.AMMO and Net.puppet() and clock - d.down_t > SMOKE_FOR:
			continue
		out.append([d.at, d.kind])
	return out
