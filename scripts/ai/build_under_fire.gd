class_name BuildUnderFire
extends RefCounted















static var on: bool = not UserArgs.args.has("--oldbuildunderfire")
const HURT_S: = 5.0












static var far_on: bool = not UserArgs.args.has("--oldbuildfar")
const CLOSE_R: = 40.0

static var pinned_on: bool = not UserArgs.args.has("--oldbuildstoop")




static func gives_way(b, under_fire: bool) -> bool:
	if not on or b == null or b.body == null:
		return false
	var g = b.game
	if g != null and g.has_method("human_team") and bool(g.human_team(int(b.body.team))):
		return false

	if far_on and pinned_on:




		var now_s: float = b._now()
		var hurt_at: float = b._last_hurt_at
		var disc: float = b.discipline
		var supp: float = b.body.suppression
		if now_s - hurt_at < HURT_S or supp > SoldierBrain.PIN_AT.x + disc * SoldierBrain.PIN_AT.y:
			return true
	elif under_fire:
		return true
	var has: bool = b.has_target()
	if not has:
		return false
	if not far_on:
		return true

	var tp: Vector3 = b.target_point()
	var me: Vector3 = b.body.global_position
	var d: float = Vector2(tp.x - me.x, tp.z - me.z).length()
	return d <= CLOSE_R
