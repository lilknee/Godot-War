class_name PostKeep
extends RefCounted




















static var on: bool = not UserArgs.args.has("--oldpostkeep")

const KEEP_R: = 1.6

const FIRE_R: = 34.0


static func _drill_on(b: SoldierBrain) -> bool:
	var sq: Squad = b.squad
	if sq == null or not is_instance_valid(sq) or sq.block_clear != null or sq.breach_at == Vector3.INF:
		return false
	var st: int = int(sq.breach)
	return st == Squad.Breach.STACK or st == Squad.Breach.PEEK or st == Squad.Breach.FRAG



static func frame(b: SoldierBrain) -> bool:
	if not on or b == null or b.body == null or b.peek_post == Vector3.INF or b.direct_on or not _drill_on(b):
		return false
	var p: Vector3 = b.body.global_position
	return Vector2(b.peek_post.x - p.x, b.peek_post.z - p.z).length() <= KEEP_R



static func file(b: SoldierBrain) -> bool:
	if not on or b == null or b.body == null or b.stack_at == Vector3.INF or b.direct_on or not _drill_on(b):
		return false
	var p: Vector3 = b.body.global_position
	return Vector2(b.stack_at.x - p.x, b.stack_at.z - p.z).length() <= KEEP_R




static func file_fire(b: SoldierBrain, delta: float) -> bool:
	if not on or b == null or b.body == null or not b.has_target() or not b.target_visible():
		return false
	if b._target == null or not is_instance_valid(b._target) or b._target.dead:
		return false
	var s: Soldier = b.body
	var chest: Vector3 = b._target.chest_position()
	if s.global_position.distance_to(chest) > FIRE_R:
		return false
	var f: = Vector3(chest.x - s.global_position.x, 0.0, chest.z - s.global_position.z)
	if f.length() > 0.2 and not s.is_moving():
		s.face(f.normalized())
	s.aim(chest, delta)
	SoldierBrain.DIRECT.hold_burst(b, chest)
	return true
