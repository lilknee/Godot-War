class_name DirectStance
extends RefCounted





















enum Posture{AUTO, STAND, CROUCH, PRONE}
enum Rule{FREE, RETURN, HOLD}

const POSTURE_WORD: = ["AUTO", "STAND", "CROUCH", "PRONE"]
const RULE_WORD: = ["FIRE FREE", "RETURN FIRE", "HOLD FIRE"]


const CROUCH_AT: = 0.94


const CROUCH_PACE: = GaitAnim.CROUCH_WALK_SPEED / (1.0 - CROUCH_AT * 0.55)

const RETURN_S: = 7.0


const FIELD_WEIGHT: = 3.2

const FAN_MIN: = 12.0
const FAN_MAX: = 62.0

const FAN_PAST: = 6.0

const FIELD_MIN_R: = 3.0
const FIELD_MAX_R: = 30.0
const FIELD_R: = 8.0


static var held_rounds: = 0





static func set_posture(m, p: int) -> void :
	if m == null or not is_instance_valid(m) or m.net_stub or m.body == null:
		return
	p = clampi(p, Posture.AUTO, Posture.PRONE)
	if m.body.posture == p:
		return
	m.body.posture = p
	if p == Posture.AUTO:
		return
	_hold_body(m, m.body)

	if m._obeying():
		m._force_repath = true
		m._path_to(m.order_at, Soldier.RUN_SPEED)



static func set_rule(m, r: int) -> void :
	if m == null or not is_instance_valid(m) or m.net_stub or m.body == null:
		return
	m.body.fire_rule = clampi(r, Rule.FREE, Rule.HOLD)
	if r == Rule.HOLD and m.direct_job != null and m.direct_job.kind == SoldierBrain.DIRECT.Kind.SUPPRESS:
		SoldierBrain.DIRECT.end_job(m)


static func set_field(m, at: Vector3, r: float) -> void :
	if m == null or not is_instance_valid(m) or m.net_stub:
		return
	m.fof_at = at
	m.fof_r = clampf(r, FIELD_MIN_R, FIELD_MAX_R) if at != Vector3.INF else 0.0



static func reset(m) -> void :
	if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
		return
	m.body.posture = Posture.AUTO
	m.body.fire_rule = Rule.FREE
	m.fof_at = Vector3.INF
	m.fof_r = 0.0





static func crouch_of(s) -> float:
	return 0.0 if s.posture == Posture.STAND else CROUCH_AT




static func pace(s, speed: float) -> float:
	match s.posture:
		Posture.CROUCH:
			return minf(speed, CROUCH_PACE)
		Posture.PRONE:
			if s.prone != null and (s.prone.active() or s.may_go_prone()):
				if not s.prone.active():
					_down(s.brain, s)
				return minf(speed, Soldier.CRAWL_ORDER)
			return minf(speed, CROUCH_PACE)
	return speed



static func may_drop(s) -> bool:
	return s.posture == Posture.AUTO or s.posture == Posture.PRONE



static func may_rise(s) -> bool:
	return s.posture != Posture.PRONE or not s.may_go_prone()


static func _down(b, s) -> void :
	if b == null or b.prone_ai == null or not s.may_go_prone() or s.is_prone():
		return
	s.prone.panic = 0.0
	var face: = Vector3.ZERO
	if b.fof_at != Vector3.INF:
		face = Vector3(b.fof_at.x - s.global_position.x, 0.0, b.fof_at.z - s.global_position.z)
	if s.go_prone(0.6, face):
		b.prone_ai._went_down(ProneTactics.Why.FIRE_POSITION)
		b._goto(SoldierBrain.State.PRONE)




static func _hold_body(b, s) -> void :
	match s.posture:
		Posture.PRONE:
			if s.throwing:
				return
			if not s.is_prone():
				_down(b, s)
			elif b._obeying() and s.prone.lying() and not s.prone.on_route() and b._path_pending_dest == Vector3.INF:
				b._force_repath = true
				b._path_to(b.order_at, Soldier.RUN_SPEED)
		Posture.STAND, Posture.CROUCH:
			if s.is_prone() and s.prone.lying():
				s.prone.panic = 0.0
				s.get_up_from_prone(0.6, false)
	if not s.is_prone():
		s.set_stance(s.crouch_target)



static func tick(b) -> void :
	var s = b.body
	if s.posture != Posture.AUTO:
		_hold_body(b, s)

	if s.fire_rule == Rule.RETURN and _shot_at(b, s) and b.squad != null and is_instance_valid(b.squad):
		b.squad.return_fire_t = b._now()
	if b.fof_at != Vector3.INF and not s.is_moving() and not s.is_prone() and not s.throwing\
	and not (b.has_target() and b.target_visible()):
		var d: = Vector3(b.fof_at.x - s.global_position.x, 0.0, b.fof_at.z - s.global_position.z)
		if d.length_squared() > 0.25:
			s.face(d.normalized())




static func _shot_at(b, s) -> bool:
	var now: float = b._now()
	if now - b._last_hurt_at < RETURN_S or s.suppression > 0.04:
		return true
	return b.prone_ai != null and now - b.prone_ai._near_t < RETURN_S



static func may_fire(s) -> bool:
	var b = s.brain
	if b == null or not (b is SoldierBrain):
		return true

	if b.attacking() or (b.direct_job != null and b.direct_job.kind == SoldierBrain.DIRECT.Kind.SUPPRESS):
		return true
	var ok: = false
	if s.fire_rule == Rule.RETURN:
		ok = _shot_at(b, s)
		if not ok and b.squad != null and is_instance_valid(b.squad):
			ok = b._now() - b.squad.return_fire_t < RETURN_S
	if not ok:
		if not TickCrew.phase or TickCrew.tally(&"DirectStance.held_rounds"):
			held_rounds += 1
	return ok





static func fan_half(from: Vector3, at: Vector3, r: float) -> float:
	var d: = Vector2(at.x - from.x, at.z - from.z).length()
	if d <= r:
		return deg_to_rad(FAN_MAX)
	return clampf(asin(clampf(r / d, 0.0, 1.0)), deg_to_rad(FAN_MIN), deg_to_rad(FAN_MAX))



static func in_field(b, p: Vector3) -> bool:
	if b.fof_at == Vector3.INF:
		return false
	var from: Vector3 = b.body.global_position
	var to: = Vector2(b.fof_at.x - from.x, b.fof_at.z - from.z)
	var it: = Vector2(p.x - from.x, p.z - from.z)
	var d: = to.length()
	if it.length() > d + b.fof_r + FAN_PAST:
		return false
	if d < 0.5 or it.length_squared() < 0.25:
		return true
	return absf(to.angle_to(it)) <= fan_half(from, b.fof_at, b.fof_r)



static func ghost_pose(m) -> int:
	if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
		return 0
	match m.body.posture:
		Posture.CROUCH:
			return 1
		Posture.PRONE:
			return 2
	return 0



static func rule_word(s) -> String:
	return RULE_WORD[s.fire_rule] if s.fire_rule != Rule.FREE else ""
