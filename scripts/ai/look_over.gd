class_name LookOver
extends RefCounted
























static var on: = not UserArgs.args.has("--nolookover")


const AT_SLOT: = 0.9

const LYING: = 0.5








static func engages(b) -> bool:
	return on and b.state == SoldierBrain.State.IN_COVER and b.target_visible()



static func eye(b) -> Vector3:
	var s: Soldier = b.body
	var own: = s.eye_position()
	if not on or s.dead or s.downed or s.carrier != null:
		return own
	if s.prone != null and s.prone.low > LYING:
		return own
	if b.state == SoldierBrain.State.PEEK:
		return own
	var p: CoverPoint = b.cp
	if p != null and b.state == SoldierBrain.State.IN_COVER:
		var dx: = s.global_position.x - p.position.x
		var dz: = s.global_position.z - p.position.z
		if dx * dx + dz * dz < AT_SLOT * AT_SLOT:
			return p.exposed_eye()
	var stand: = s.global_position + Vector3.UP * CoverPoint.STAND_EYE
	return stand if stand.y > own.y else own
