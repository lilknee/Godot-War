class_name StrikeRunIn
extends RefCounted






























static var on: bool = UserArgs.args.has("--oldstrikeclick") and not UserArgs.args.has("--oldstrikeentry")



static func entry(game, team: int) -> Vector3:
	var half: = 300.0
	if game != null and game.get("arena") != null:
		half = float(game.arena.half)
	var h: = Vector3.ZERO
	if game != null and game.has_method("_home"):
		h = game._home(team)
	var u: = Vector3(h.x, 0.0, h.z)

	if u.length() < half * 0.25 and game != null and game.has_method("enemy_home"):
		var o: Vector3 = game.enemy_home(team)
		u -= Vector3(o.x, 0.0, o.z)
	if u.length_squared() < 0.01:
		u = Vector3.BACK
	u = u.normalized()
	var reach: = half + Bomber.EDGE
	return u * (reach / maxf(maxf(absf(u.x), absf(u.z)), 0.001))



static func heading(game, team: int, at: Vector3) -> Vector3:
	var e: = entry(game, team)
	var d: = Vector3(at.x - e.x, 0.0, at.z - e.z)
	if d.length_squared() > 1.0:
		return d.normalized()
	var back: = Vector3( - e.x, 0.0, - e.z)
	return back.normalized() if back.length_squared() > 0.01 else Vector3.FORWARD





static func relay(game, team: int, from: Vector3, to: Vector3) -> Array:
	var a: = Vector3(from.x, 0.0, from.z)
	var u: = heading(game, team, a)
	var d: = maxf((Vector3(to.x, 0.0, to.z) - a).dot(u), 1.0)
	return [a, a + u * d]




static func seconds_to_bombs(game, team: int, from: Vector3) -> float:
	var e: = entry(game, team)
	var flat: = Vector2(from.x - e.x, from.z - e.z).length()
	return maxf(flat - Bomber.release_lead(), 0.0) / Bomber.SPEED + sqrt(2.0 * Bomber.ALT / AirBomb.GRAVITY)
