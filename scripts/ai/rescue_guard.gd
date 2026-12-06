class_name RescueGuard
extends RefCounted






















static var on: = not UserArgs.args.has("--norescueguard")


const SPARED: = 0.5










static var rope_on: = not UserArgs.args.has("--oldropeluck")
const SPARED_ROPE: = 0.75


static var spared_n: = 0
static var spared_rope_n: = 0



static func guarded(s: Soldier) -> bool:
	return share(s) > 0.0




static func share(s: Soldier) -> float:
	if not on or s == null or s.dead or s.downed:
		return 0.0
	var b: = s.brain as SoldierBrain
	if b == null:
		return 0.0
	var st: int = b.state
	if st == SoldierBrain.State.RESCUE_GO or st == SoldierBrain.State.RESCUE_DRAG\
	or st == SoldierBrain.State.RESCUE_HEAL:
		return SPARED
	if rope_on and st == SoldierBrain.State.ROPE:
		return SPARED_ROPE
	return 0.0



static func spared(s: Soldier, from: Vector3, dir: Vector3) -> bool:
	var k: = share(s)
	if k <= 0.0:
		return false
	var h: int = hash(Vector4(from.x + dir.z * 13.37, from.y + dir.x * 7.31, from.z + dir.y * 3.17, 
		dir.x + dir.y * 0.577 + dir.z * 0.211))
	var pass_by: bool = (h & 1023) < int(k * 1024.0)
	if pass_by and ( not TickCrew.phase or TickCrew.tally(&"res://scripts/ai/rescue_guard.gd:spared_n")):
		spared_n += 1
	if pass_by and k == SPARED_ROPE and rope_on\
	and ( not TickCrew.phase or TickCrew.tally(&"res://scripts/ai/rescue_guard.gd:spared_rope_n")):
		spared_rope_n += 1
	return pass_by


static func line() -> String:
	return "[rescue] spared %d rounds that met a man on a rescue (%d%% of those that met one fly on), %d of them a rope's man's (%d%%%s)" % [
		spared_n, int(SPARED * 100.0), spared_rope_n, int(SPARED_ROPE * 100.0), "" if rope_on else ", off: --oldropeluck"]
