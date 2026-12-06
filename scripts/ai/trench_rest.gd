extends RefCounted






































const AIM_CONE: = preload("res://scripts/units/aim_cone.gd")

static var rest_on: = not UserArgs.args.has("--notrenchrest")
static var reach_on: = not UserArgs.args.has("--notrenchreach")
static var damage_on: = not UserArgs.args.has("--notrenchdamage")
static var round_reach_on: = not UserArgs.args.has("--oldroundreach")


const RESTED: = 0.6


const RESTED_BAGS: = 0.5

const SETTLE: = 0.7



static var REACH: = _arg_f("--trenchreach", 1.15)


const DAMAGE: = 1.34

const STILL: = 0.22

const ROUND_PAST: = 8.0


static func _arg_f(name: String, plain: float) -> float:
	for a in UserArgs.args:
		if String(a).begins_with(name + "="):
			return float(String(a).get_slice("=", 1))
	return plain



static func at_post(s: Soldier) -> bool:
	if s == null or s.dead or s.downed or not s.bracing or s.brace_at.x == INF:
		return false
	if s.blind_fire or s.cover_entry_active() or s.carrier != null or s.on_hull:
		return false
	if (s.cls.has_bipod and s.mounting_weapon) or s._gun_fires():
		return false
	if Vector2(s._planar_velocity.x, s._planar_velocity.z).length() > STILL:
		return false
	var b = s.brain
	if b == null or b.cp == null or b.cp.kind != CoverPoint.Kind.TRENCH:
		return false
	return b.in_trench()




static func cone_k(s: Soldier, posted: bool) -> float:
	if not rest_on or not posted:
		return 1.0
	var r: = RESTED_BAGS if s.brain != null and s.brain.cp != null and s.brain.cp.window\
	else RESTED
	return minf(r / lerpf(1.0, AIM_CONE.CROUCHED, clampf(s.crouch_amount, 0.0, 1.0)), 1.0)



static func settle_k(posted: bool) -> float:
	return 1.0 / SETTLE if rest_on and posted else 1.0



static func reach_k(s: Soldier) -> float:
	return REACH if reach_on and at_post(s) else 1.0



static func damage_k(s: Soldier, posted: bool, wildness: float) -> float:
	if not damage_on or not posted or wildness > 1.0:
		return 1.0
	if s.brain == null or not s.brain.target_visible():
		return 1.0
	return DAMAGE
