class_name HeliLand
extends RefCounted











static var on: bool = not UserArgs.args.has("--oldheliland")


const CLICK_GROW: = 3.0



static func _pads(game, team: int) -> Array:
	var out: Array = []
	var sn = game.get("supply") if game != null else null
	if sn == null:
		return out
	for f in sn.facilities:
		if is_instance_valid(f) and f.team == team and int(f.kind) == Facility.Kind.HELIPAD\
		and f.built and f.hp > 0.0:
			out.append(f)
	return out



static func pad_at(game, team: int, at: Vector3):
	for f in _pads(game, team):
		if (f.footprint_rect() as Rect2).grow(CLICK_GROW).has_point(Vector2(at.x, at.z)):
			return f
	return null



static func take(h, at: Vector3) -> bool:
	if not on or h == null or h.veh == null or h.veh.dead:
		return false
	var f = pad_at(h.veh.game, int(h.veh.team), at)
	if f == null:
		return false
	var p: Vector3 = f.global_position
	h.pad = Vector3(p.x, 0.0, p.z)
	h.land(h.pad)
	return true



static func nearest_pad(v, game) -> Vector3:
	var best: = Vector3.INF
	var best_d: = INF
	for f in _pads(game, int(v.team)):
		var p: Vector3 = f.global_position
		var d: = Vector2(p.x - v.global_position.x, p.z - v.global_position.z).length_squared()
		if d < best_d:
			best_d = d
			best = Vector3(p.x, 0.0, p.z)
	return best




static func word(v, game) -> String:
	if not on or v == null or v.heli == null or v.dead or not v.heli.airborne():
		return ""
	return "LAND AT THE PAD" if nearest_pad(v, game) != Vector3.INF or v.heli.pad != Vector3.INF else "LAND HERE"







static var pad_each_on: bool = not UserArgs.args.has("--oldpadeach")

const HOLD_R: = 9.0




static func held_by_other(v, game, p: Vector3) -> bool:
	var vs = game.get("vehicles") if game != null else null
	if vs == null:
		return false
	for o in vs:
		if o == v or not is_instance_valid(o) or o.dead or o.heli == null or int(o.team) != int(v.team):
			continue
		var la: Vector3 = o.heli._land_at
		if la != Vector3.INF and Vector2(la.x - p.x, la.z - p.z).length() < HOLD_R:
			return true
		if not o.heli.airborne() and Vector2(o.global_position.x - p.x, o.global_position.z - p.z).length() < HOLD_R:
			return true
	return false



static func pad_for(v, game) -> Vector3:
	if not pad_each_on:
		return nearest_pad(v, game)
	var home: Vector3 = v.heli.pad
	if home != Vector3.INF and pad_at(game, int(v.team), home) != null and not held_by_other(v, game, home):
		return home
	var best: = Vector3.INF
	var best_d: = INF
	for f in _pads(game, int(v.team)):
		var p: = Vector3(f.global_position.x, 0.0, f.global_position.z)
		if held_by_other(v, game, p):
			continue
		var d: = Vector2(p.x - v.global_position.x, p.z - v.global_position.z).length_squared()
		if d < best_d:
			best_d = d
			best = p
	return best if best != Vector3.INF else nearest_pad(v, game)



static func send(v, game) -> void :
	if not on or v == null or v.heli == null or v.dead:
		return
	var at: = pad_for(v, game)
	if at != Vector3.INF:
		v.heli.pad = at
	elif v.heli.pad != Vector3.INF:
		at = v.heli.pad
	else:
		at = Vector3(v.global_position.x, 0.0, v.global_position.z)
	v.heli.land(at)
