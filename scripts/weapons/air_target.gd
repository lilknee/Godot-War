class_name AirTarget
extends RefCounted


















static var bombers_on: = not UserArgs.args.has("--nobombershoot")



static func hostile(t: Variant, team: int) -> bool:
	if not alive(t):
		return false
	return team < 0 or int(t.get("team")) != team




static func alive(t: Variant) -> bool:
	if t == null or not is_instance_valid(t):
		return false
	if t is Vehicle:
		var v: = t as Vehicle
		return not v.dead and v.heli != null and v.heli.airborne()\
		and v.heli.state != Helicopter.State.CRASHING
	if t is Bomber:
		return bombers_on and (t as Bomber).air_alive()
	return false



static func velocity(t: Variant) -> Vector3:
	if t is Vehicle and is_instance_valid(t) and (t as Vehicle).heli != null:
		return (t as Vehicle).heli.velocity()
	if t is Bomber and is_instance_valid(t):
		return (t as Bomber).air_velocity()
	return Vector3.ZERO



static func evading(t: Variant) -> float:
	if t is Vehicle and is_instance_valid(t) and (t as Vehicle).heli != null:
		return (t as Vehicle).heli.evading()
	return 0.0




static func warn(t: Variant, m: SamMissile) -> void :
	if t is Vehicle and is_instance_valid(t) and (t as Vehicle).heli != null:
		(t as Vehicle).heli.missile_warning(m)




static func warn_guns(t: Variant, by: Vehicle) -> void :
	if t is Vehicle and is_instance_valid(t) and (t as Vehicle).heli != null:
		(t as Vehicle).heli.gun_warning(by)




static func against(t: Variant) -> float:
	if t is Vehicle and is_instance_valid(t) and (t as Vehicle).heli != null:
		return (t as Vehicle).heli.against()
	return 0.0





static func all(game: Node, team: int) -> Array:
	var f: = Engine.get_physics_frames()
	if f != _cache_frame:
		_cache_frame = f
		_cache.clear()
	if _cache.has(team):
		return _cache[team]
	var out: Array = _all(game, team)
	_cache[team] = out
	return out


static var _cache_frame: = -1
static var _cache: = {}


static func _all(game: Node, team: int) -> Array:
	var out: Array = []
	if game == null:
		return out
	if "vehicles" in game:
		for v: Vehicle in game.vehicles:
			if is_instance_valid(v) and v.heli != null and hostile(v, team):
				out.append(v)
	if bombers_on and "bombers" in game:
		for b in game.bombers:
			if hostile(b, team):
				out.append(b)
	return out






static func harm_bombers(game: Node, at: Vector3, team: int, spec: Dictionary, 
		by: Node, rng: RandomNumberGenerator) -> int:
	if not bombers_on or game == null or not ("bombers" in game):
		return 0
	var kills: = 0
	for b in game.bombers:
		if not hostile(b, team):
			continue
		var bm: = b as Bomber
		var d: = bm.airframe_distance(at)
		var frag: float = spec["frag"]
		if d >= frag:
			continue
		var lethal: float = spec["lethal"]
		var k: = 1.0 if d <= lethal else 1.0 - (d - lethal) / (frag - lethal)
		var through: = float(spec["damage"]) * bm.max_hp() * k * k
		if d <= lethal and rng.randf() < float(spec["crit"]):
			through *= SamMissile.CRIT_K
		var was: = bm.dead
		bm.take_warhead(through, at, by)
		if bm.dead and not was:
			kills += 1
	return kills








static func bomber_on_round(game: Node, from: Vector3, to: Vector3, team: int) -> Array:
	if not bombers_on or game == null or not ("bombers" in game):
		return []
	var bs: Array = game.bombers
	if bs.is_empty():
		return []
	var best: Array = []
	var best_d: = INF
	for b in bs:
		if not hostile(b, team):
			continue
		var bm: = b as Bomber
		var on: = bm.airframe_strike(from, to)
		if on == Vector3.INF:
			continue
		var d: = from.distance_squared_to(on)
		if d < best_d:
			best_d = d
			best = [bm, on]
	return best
