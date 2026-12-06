class_name NetEngineersTest
extends RefCounted













const ENG: = preload("res://scripts/units/engineer_squad.gd")

static var on: = UserArgs.args.has("--nettest-engineers")
const STAGE: = 22.0


static var _t: = 0.0
static var _staged: = false
static var _sq = null
static var _hull: Vehicle = null
static var _base: Fob = null
static var _base_inv: = false
static var _begun0: = 0
static var _began: = false
static var _hull_whole_t: = -1.0
static var _base_whole_t: = -1.0
static var _said_t: = -100.0

static var _hull_first: = -1.0
static var _hull_last: = -1.0
static var _hull_max: = 0.0
static var _hull_gear_last: = true
static var _base_first: = -1.0
static var _base_last: = -1.0


static func _their_side(game: Node) -> int:
	if game.get("net_game") != null and game.net_game.get("command") != null:
		return int(game.command.team)
	return 0


static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if not _staged and _t >= STAGE:
		_staged = true
		_stage(game)
	if _sq == null:
		return
	if not _began and ENG.begun > _begun0:
		_began = true
		print("[nettest] engineers: %.0f s: the squad began a repair by itself" % _t)
	if _hull != null and is_instance_valid(_hull) and _hull_whole_t < 0.0 and not RepairJobs.needs(_hull):
		_hull_whole_t = _t
		print("[nettest] engineers: %.0f s: the hull whole on the host (hp %.0f of %.0f, tracks %s)" % [_t, float(_hull.hp), 
			_hull.max_hp(), "off" if _hull.gear_damaged() else "on"])
	if _base != null and is_instance_valid(_base) and _base_whole_t < 0.0 and not RepairJobs.needs(_base):
		_base_whole_t = _t
		_base.invulnerable = _base_inv
		print("[nettest] engineers: %.0f s: the base whole on the host" % _t)
	if _t - _said_t >= 6.0 and (_hull_whole_t < 0.0 or _base_whole_t < 0.0):
		_said_t = _t
		var L = _sq.leader if is_instance_valid(_sq) else null
		print("[nettest] engineers: %.0f s: hull %s, base %s, squad job %s, leader %s" % [_t, 
			("%.0f%%" % (100.0 * float(_hull.hp) / _hull.max_hp())) if is_instance_valid(_hull) else "gone", 
			("%.0f%%" % (100.0 * _base.integrity())) if is_instance_valid(_base) else "none", 
			str(is_instance_valid(_sq) and _sq.has_meta(&"eng_job")), 
			L.state_name() if L != null and is_instance_valid(L) else "-"])


static func _stage(game: Node) -> void :
	var team: = _their_side(game)
	var sn = game.get("supply")

	var near: Soldier = null
	for s: Soldier in game.soldiers:
		if s.team == team and not s.dead and s.brain != null and not s.stowed():
			near = s
			break
	if near == null or sn == null:
		print("[nettest] engineers: nothing of side %d to stage beside" % team)
		return
	var best_d: = INF
	for f in sn.fobs:
		if is_instance_valid(f) and int(f.team) == team and f.built and f.hp > 0.0:
			var d: float = f.global_position.distance_to(near.global_position)
			if d < best_d:
				best_d = d
				_base = f
	var home: Vector3 = _base.global_position if _base != null else near.global_position
	var inward: = - Vector3(home.x, 0.0, home.z)
	inward = inward.normalized() if inward.length_squared() > 1.0 else Vector3.FORWARD
	var side: = inward.cross(Vector3.UP).normalized()
	var at: Vector3 = game._free_spot(home + inward * 28.0)
	_sq = game.spawn_squad_card(team, at, CommandLayer.Tool.SQ_SAPPERS)
	if _sq == null:
		print("[nettest] engineers: no squad off the card")
		return
	for m in _sq.alive():
		if m.body != null:
			m.body.force = near.force
	var none: Array[Vector3] = []
	var hat: Vector3 = game._free_vehicle_spot(at + side * 16.0, none)
	_hull = game.spawn_rts_vehicle(team, hat, Vehicle.Kind.LEOPARD)
	if _hull != null:
		_hull.hp = _hull.max_hp() * 0.4
		_hull.stop()
		_hull._blow_tracks()
	if _base != null:
		_base_inv = _base.invulnerable
		_base.invulnerable = false
		_base.hp = Fob.max_hp() * 0.6
	_begun0 = ENG.begun
	print("[nettest] engineers: side %d: an ENGINEERS squad of %d at %s, a Leopard at 40%% with a track off, the base %s" % [team, 
		_sq.alive().size(), str(at.snapped(Vector3.ONE)), "at 60%" if _base != null else "none"])


static func client_tick(game: Node) -> void :
	var cmd = game.command
	if cmd == null:
		return
	for h: Vehicle in game.vehicles:
		if is_instance_valid(h) and not h.dead and h.team == cmd.team and h.kind == Vehicle.Kind.LEOPARD:
			var hp: = float(h.hp)
			if _hull_first < 0.0:
				if hp < h.max_hp() * 0.5:
					_hull_first = hp
				else:
					continue
			_hull_last = hp
			_hull_max = h.max_hp()
			_hull_gear_last = h.gear_damaged()
			break
	var sn = game.get("supply")
	if sn == null:
		return
	for f in sn.fobs:
		if is_instance_valid(f) and int(f.team) == cmd.team and f.built:
			var bhp: = float(f.hp)
			if _base_first < 0.0:
				if bhp < Fob.max_hp() * 0.7:
					_base_first = bhp
				else:
					continue
			_base_last = bhp
			break


static func report(_game: Node, r: Dictionary) -> void :
	if on:
		r["eng"] = [_hull_first, _hull_last, _hull_max, _hull_gear_last, _base_first, _base_last]


static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	if _sq == null:
		print("[nettest] SKIP  engineers: the stage did not run")
		return 0
	var r: Array = last.get("eng", [-1.0, -1.0, 0.0, true, -1.0, -1.0])
	var lines: = [
		[_began, "engineers: the joiner's engineers began a repair by themselves, nobody's order"], 
		[_hull_whole_t > 0.0, "engineers: the Leopard whole and on its tracks on the host (%.0f s)" % _hull_whole_t], 
		[_base == null or _base_whole_t > 0.0, "engineers: the base whole on the host (%.0f s)" % _base_whole_t], 
		[float(r[0]) >= 0.0 and float(r[1]) >= float(r[2]) * 0.99 and not bool(r[3]), 
			"engineers: on the joiner's screen the Leopard went %.0f -> %.0f of %.0f, tracks %s" % [float(r[0]), float(r[1]), 
				float(r[2]), "off" if bool(r[3]) else "on"]], 
		[_base == null or (float(r[4]) >= 0.0 and float(r[5]) >= Fob.max_hp() * 0.99), 
			"engineers: on the joiner's screen the base went %.0f -> %.0f of %.0f" % [float(r[4]), float(r[5]), Fob.max_hp()]], 
	]
	var fails: = 0
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
