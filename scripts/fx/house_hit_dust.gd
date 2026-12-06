class_name HouseHitDust
extends RefCounted







































static var on: = not UserArgs.args.has("--nohousehit")
static var rockets_on: = not UserArgs.args.has("--nohouserockets")

const ROCKET_K: = 0.5


const RPG_K: = 0.35

const MISSILE_SIZE: = 1.2
static var rocket_k: float = _arg_k("--houserocketk=", ROCKET_K)
static var rpg_k: float = _arg_k("--houserpgk=", RPG_K)

static var k: = 1.0


static var _recent: Array[Vector4] = []

static var log_on: = UserArgs.args.has("--log")

const HOLE_Y: = 1.6

const MAX_DEPTH: = 16.0




const WALL_PAD: = 1.5

const FACE_OUT: = 0.25

static var played: = 0



static var keep: = false
static var kept: Array = []
static var last_entry: = Vector3.INF
static var last_exit: = Vector3.INF
static var last_depth: = 0.0

static var last_shadow: = 0






static func play(game: Game, hole: Vector3, face: Vector3, burst_y: float, size_k: = -1.0) -> bool:
	var cd: CollapseDustFX = game._collapse_dust_fx
	if not on or cd == null or not cd.ready_for(&"hit_in"):
		return false
	var s: = size_k if size_k > 0.0 else k
	if s < 1.0 and _again(hole):
		return true
	var travel: = - face

	var p_in: = hole + face * FACE_OUT
	var g_in: float = game._deck_under(Vector3(p_in.x, burst_y, p_in.z) + face * 0.6)
	var entry: = Vector3(p_in.x, g_in + _lift(burst_y, g_in), p_in.z)
	if not cd.play(&"hit_in", entry, s, travel):
		return false
	if s < 1.0:
		_recent.append(Vector4(hole.x, hole.y, hole.z, Time.get_ticks_msec() * 0.001))
		if _recent.size() > 16:
			_recent.pop_front()
	played += 1
	last_entry = entry
	last_exit = Vector3.INF
	last_depth = 0.0
	if not cd.ready_for(&"hit_out") or game.arena == null:
		_shadow(game, cd, travel, entry, g_in, false, 0.0)
		_keep(s, int(cd.last.get(&"hit_in", 0)))
		return true

	var inside: = hole + travel * 0.8
	var b = game.arena.building_at(Vector3(inside.x, burst_y, inside.z), 0.3)
	if b == null:
		_shadow(game, cd, travel, entry, g_in, false, 0.0)
		_keep(s, int(cd.last.get(&"hit_in", 0)))
		return true
	var wing: Rect2 = b.rect
	for w: Rect2 in b.wings:
		if w.grow(0.3).has_point(Vector2(inside.x, inside.z)):
			wing = w
			break
	var far: = Vector3.INF
	if absf(travel.x) > absf(travel.z):
		var fx: = wing.end.x if travel.x > 0.0 else wing.position.x
		last_depth = absf(fx - hole.x)
		far = Vector3(fx, burst_y, hole.z)
	else:
		var fz: = wing.end.y if travel.z > 0.0 else wing.position.y
		last_depth = absf(fz - hole.z)
		far = Vector3(hole.x, burst_y, fz)
	if last_depth < 2.0 or last_depth > MAX_DEPTH:
		_shadow(game, cd, travel, entry, g_in, false, 0.0)
		_keep(s, int(cd.last.get(&"hit_in", 0)))
		return true
	far += travel * FACE_OUT
	var g_out: float = game._deck_under(Vector3(far.x, burst_y, far.z) + travel * 0.6)
	last_exit = Vector3(far.x, g_out + _lift(burst_y, g_out), far.z)
	var out_ok: = cd.play(&"hit_out", last_exit, s, travel, int(cd.last.get(&"hit_in", 0)))
	_shadow(game, cd, travel, entry, g_in, out_ok, g_out)
	_keep(s, int(cd.last.get(&"hit_in", 0)))
	return true





static func _shadow(game: Game, cd: CollapseDustFX, travel: Vector3, entry: Vector3, g_in: float, exit_ok: bool, 
		g_out: float) -> void :
	last_shadow = 0
	if cd.pair_shadow == null:
		return
	var n: = int(cd.last.get(&"hit_in", 0))
	var fin = cd._players.get("%s_%d" % [CollapseDustFX.PREFIX[&"hit_in"], n])
	var fout = null
	if exit_ok and int(cd.last.get(&"hit_out", 0)) == n:
		fout = cd._players.get("%s_%d" % [CollapseDustFX.PREFIX[&"hit_out"], n])
	if fin != null and cd.pair_shadow.cast(game, n, travel, fin, entry, g_in, fout, last_exit if fout != null
			else Vector3.INF, g_out):
		last_shadow = 2 if fout != null else 1


static func _keep(s: float, take: int) -> void :
	if keep and kept.size() < 32:
		kept.append([last_entry, last_exit, take, s, last_depth, last_shadow])





static func size_for(kind: int, size: = 1.0, ground_shock: = false, air: = false) -> float:
	if kind == ExplosionFX.Kind.SHELL:
		return 1.0
	if kind != ExplosionFX.Kind.ROCKET or not rockets_on:
		return 0.0
	if ground_shock or air or size >= MISSILE_SIZE:
		return rocket_k
	return rpg_k



static func _again(at: Vector3) -> bool:
	var now: = Time.get_ticks_msec() * 0.001
	for r: Vector4 in _recent:
		if now - r.w < CollapseDustFX.BREACH_GAP and Vector3(r.x, r.y, r.z).distance_to(at) < CollapseDustFX.BREACH_NEAR:
			return true
	return false


static func _arg_k(prefix: String, fallback: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return clampf(float(a.substr(prefix.length())), 0.1, 1.5)
	return fallback










static func wall_hit(game: Game, at: Vector3, normal: Vector3, kind: int, size: = 1.0, ground_shock: = false, 
		air: = false, in_room: = false) -> bool:
	var s: = size_for(kind, size, ground_shock, air)
	if not on or s <= 0.0 or in_room:
		return false
	k = s
	var cd: CollapseDustFX = game._collapse_dust_fx
	if cd == null or not cd.ready_for(&"hit_in") or game.arena == null:
		return false
	var wall: = absf(normal.y) <= 0.6 and normal.length_squared() >= 0.25
	if wall:
		var n: = Vector3(normal.x, 0.0, normal.z).normalized()
		wall = game.arena.building_at(at - n * 0.6, WALL_PAD) != null
	if log_on:
		print("[househit] %s at (%.1f, %.1f, %.1f), its surface facing (%.2f, %.2f, %.2f): %s" % [_what(s), at.x, at.y, 
			at.z, normal.x, normal.y, normal.z, ("on a wall, the pair x%.2f" % s) if wall else "not on a wall, the open field's burst"])
	return wall


static func _what(s: float) -> String:
	return "tank round" if s >= 1.0 else ("rocket" if s >= rpg_k + 0.01 else "RPG")







static func play_unbreached(game: Game, at: Vector3, normal: Vector3) -> bool:
	var face: = Vector3(signf(normal.x), 0.0, 0.0) if absf(normal.x) >= absf(normal.z) else Vector3(0.0, 0.0, signf(normal.z))
	var hole: = at - face * 0.15
	var b = game.arena.building_at(at - face * 0.6, WALL_PAD) if game.arena != null else null
	if b != null:
		var probe: = Vector2(at.x, at.z) - Vector2(face.x, face.z) * 0.6
		var wing: Rect2 = b.rect
		for w: Rect2 in b.wings:
			if w.grow(WALL_PAD).has_point(probe):
				wing = w
				break
		var on: = INF
		if face.x > 0.0:
			on = wing.end.x
		elif face.x < 0.0:
			on = wing.position.x
		elif face.z > 0.0:
			on = wing.end.y
		elif face.z < 0.0:
			on = wing.position.y
		var off: = (at.x - on) * face.x if absf(face.x) > 0.0 else (at.z - on) * face.z
		if on != INF and off >= -0.3 and off <= WALL_PAD + 0.6:
			if absf(face.x) > 0.0:
				hole.x = on
			else:
				hole.z = on
	if log_on:
		print("[househit] the pair from the burst (no hole opened), on the wall at (%.1f, %.1f, %.1f)" % [hole.x, hole.y, 
			hole.z])
	return play(game, hole, face, at.y)



static func _lift(burst_y: float, ground: float) -> float:
	return maxf(0.0, burst_y - ground - HOLE_Y) if burst_y - ground > 2.8 else 0.0
