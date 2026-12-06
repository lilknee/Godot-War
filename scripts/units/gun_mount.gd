class_name GunMount
extends RefCounted














































enum Act{NONE = 0, MOUNT = 1, ON = 2, OFF = 3}

const MOUNT_S: = 1.4
const OFF_S: = 0.7


const SLING: = Vector2(0.22, 0.72)
const HANDS: = Vector2(0.36, 0.9)
const RACK_GO: = 0.92
const RACK_GRAB: = 1.02
const RACK_BACK: = 1.12
const RACK_RUN: = 1.2
const RACK_HOME: = 1.32

const RACK_PULL: = 0.13



const STEP_UP: = Vector2(0.04, 0.3)


const OFF_HANDS: = Vector2(0.0, 0.28)
const OFF_SLING: = Vector2(0.1, 0.58)
const OFF_STEP: = Vector2(0.12, 0.62)
const STEP_BACK: = 0.22



const ARRIVE_SLACK: = 0.22
const ARRIVE_WAIT: = 1.0


static var mount_on: = not UserArgs.args.has("--nonestmount")


static var mounts: = 0
static var racks: = 0
static var dismounts: = 0




static func holds(s: Soldier) -> bool:
	return s.gun_act != Act.NONE



static func hands_free(s: Soldier) -> bool:
	return s.gun_act == Act.NONE or s.gun_act == Act.ON



static func begin(s: Soldier, nest: Node) -> void :
	s.on_gun = nest
	s.gun_t = 0.0
	s._gun_wait = 0.0

	s.sign_kind = SoldierPose.Sign.NONE
	if not mount_on:
		s.gun_act = Act.ON
		return
	s.gun_act = Act.MOUNT
	if not TickCrew.phase or TickCrew.tally(&"GunMount.mounts"):
		mounts += 1



static func leave(s: Soldier) -> void :
	if s.gun_act == Act.NONE or not mount_on:
		clear(s)
		return
	s.gun_act = Act.OFF
	s.gun_t = 0.0



static func tick(s: Soldier, delta: float) -> void :
	if s.gun_act == Act.NONE:
		return
	var n = s.on_gun
	if n == null or not is_instance_valid(n) or s.dead or s.downed or s.blast_helpless()\
	or s.carrier != null:
		clear(s)
		return
	match s.gun_act:
		Act.MOUNT:
			if s.gun_t <= 0.0 and s._gun_wait < ARRIVE_WAIT:
				var st: Vector3 = n.station()
				if Vector2(st.x - s.global_position.x, st.z - s.global_position.z).length()\
				> ARRIVE_SLACK:
					s._gun_wait += delta
					return
			var t0: = s.gun_t
			s.gun_t += delta
			_lift(s, n, _ease(STEP_UP, s.gun_t))
			if t0 < RACK_BACK and s.gun_t >= RACK_BACK:
				if not TickCrew.phase or TickCrew.tally(&"GunMount.racks"):
					racks += 1
				if n.has_method("racked"):
					n.racked(s)
			if s.gun_t >= MOUNT_S:
				s.gun_act = Act.ON
				s.gun_t = MOUNT_S
		Act.ON:
			_lift(s, n, 1.0)
		Act.OFF:
			var t0: = s.gun_t
			s.gun_t += delta
			var k: = _ease(OFF_STEP, s.gun_t) - _ease(OFF_STEP, t0)
			if k > 0.0 and n.has_method("step_back"):
				var to: Vector3 = n.step_back(s, STEP_BACK * k)
				if to != Vector3.INF:
					s.global_position = to
			_lift(s, n, 1.0 - _ease(OFF_STEP, s.gun_t))
			if s.gun_t >= OFF_S:
				if not TickCrew.phase or TickCrew.tally(&"GunMount.dismounts"):
					dismounts += 1
				clear(s)





static func _lift(s: Soldier, n: Node, k: float) -> void :
	if not n.has_method("step_h"):
		return
	var h: float = n.step_h()
	if h <= 0.0:
		return
	var fy: float = (n.station() as Vector3).y
	s.global_position.y = fy + h * clampf(k, 0.0, 1.0)




static func push(s: Soldier) -> void :
	var pose = s._pose
	if pose == null:
		return
	var n = s.on_gun
	if n == null or not is_instance_valid(n) or s.gun_act == Act.NONE\
	or not mount_on or s.dead or s.downed or not n.has_method("grip_point"):
		if s._gun_posed:
			_zero(s)
		return
	var skel: Skeleton3D = pose.get_skeleton()
	if skel == null:
		return
	var hands: = hands_w(s.gun_act, s.gun_t)
	var sling: = sling_w(s.gun_act, s.gun_t)
	var inv: = skel.global_transform.affine_inverse()
	var gl: Vector3 = n.grip_point(0)
	var gr: Vector3 = n.grip_point(1)
	var rk: = rack(s.gun_act, s.gun_t)
	if rk.x > 0.0:
		gr = gr.lerp(n.charge_point(rk.y), rk.x)
	pose.gun_w = hands
	pose.gun_stand = true
	pose.gun_sling = sling
	pose.gun_grips = [inv * gl, inv * gr]
	pose.gun_mid = inv * (n.pintle_point() as Vector3)
	pose.gun_look = inv * (n.look_point() as Vector3)
	pose.gun_shake = clampf(float(n._recoil), 0.0, 1.0) if s.gun_act == Act.ON else 0.0
	s._gun_posed = true



static func clear(s: Soldier) -> void :
	s.on_gun = null
	s.gun_act = Act.NONE
	s.gun_t = 0.0
	s._gun_wait = 0.0
	_zero(s)


static func _zero(s: Soldier) -> void :
	s._gun_posed = false
	var pose = s._pose
	if pose == null:
		return
	pose.gun_w = 0.0
	pose.gun_stand = false
	pose.gun_sling = 0.0
	pose.gun_grips = [Vector3.INF, Vector3.INF]
	pose.gun_mid = Vector3.INF
	pose.gun_look = Vector3.INF
	pose.gun_shake = 0.0



static func hands_w(act: int, t: float) -> float:
	match act:
		Act.MOUNT:
			return _ease(HANDS, t)
		Act.ON:
			return 1.0
		Act.OFF:
			return 1.0 - _ease(OFF_HANDS, t)
	return 0.0



static func sling_w(act: int, t: float) -> float:
	match act:
		Act.MOUNT:
			return _ease(SLING, t)
		Act.ON:
			return 1.0
		Act.OFF:
			return 1.0 - _ease(OFF_SLING, t)
	return 0.0




static func rack(act: int, t: float) -> Vector2:
	if act != Act.MOUNT or t < RACK_GO or t > RACK_HOME:
		return Vector2.ZERO
	var grab: = _ease(Vector2(RACK_GO, RACK_GRAB), t) * (1.0 - _ease(Vector2(RACK_RUN, RACK_HOME), t))

	var pull: = _ease(Vector2(RACK_GRAB, RACK_BACK), t) * (1.0 - _ease(Vector2(RACK_BACK, RACK_RUN), t))
	return Vector2(grab, pull)


static func _ease(win: Vector2, t: float) -> float:
	var k: = clampf((t - win.x) / maxf(win.y - win.x, 0.001), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)
