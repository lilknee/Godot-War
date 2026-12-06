class_name DoorKick
extends RefCounted
































const FILE: = "res://Assets/door_kick/Kicking.fbx"








const FROM: = 0.45
const TO: = 1.85
const CONTACT: = 0.75
const KICK_DIST: = 0.78



const KICK_MAX: = 0.92
const KICK_FROM: = 0.38
const LAT_MAX: = 0.55
const LAT_KEEP: = 0.2

const ON_LEAF: = 0.5
const CROSS_W: = 0.62

const LOOK_RUN: = 3.5
const LOOK_POINTS: = 4

const FADE_IN: = 0.25
const FADE_OUT: = 0.25
const SQUARE: = 0.2



const BONES: = ["Hips", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToes", "RightUpperLeg", "RightLowerLeg", 
	"RightFoot", "RightToes", "Spine", "Chest", "UpperChest"]
const SHARE: = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 0.5, 0.4, 0.3]


static var live: = false

static var begun: = 0
static var landed: = 0
static var _anim: Animation = null
static var _rot: = PackedInt32Array()
static var _hips_pos: = -1
static var _yaw0: = 0.0
static var _rest_yaw: = 0.0

static var _hips0: = Vector3.ZERO
static var _hips_from: = Vector3.ZERO
static var _ready: = false


const KEEP_TURN: = true




class Act extends RefCounted:
	var door = null
	var t: = 0.0
	var hit: = false
	var from: = Vector3.ZERO
	var spot: = Vector3.ZERO
	var face: = Vector3.FORWARD



static func warm() -> bool:
	if _ready:
		return _anim != null
	_ready = true
	var lib: = load(FILE) as AnimationLibrary
	if lib == null or lib.get_animation_list().is_empty():
		push_error("door kick: cannot load " + FILE)
		return false
	_anim = lib.get_animation(lib.get_animation_list()[0])
	_rot.resize(BONES.size())
	_rot.fill(-1)
	for tr in _anim.get_track_count():
		var bone: = str(_anim.track_get_path(tr)).get_slice(":", 1)
		var k: = BONES.find(bone)
		var ty: = _anim.track_get_type(tr)
		if ty == Animation.TYPE_ROTATION_3D and k >= 0:
			_rot[k] = tr
		elif ty == Animation.TYPE_POSITION_3D and bone == "Hips":
			_hips_pos = tr
	if _rot[0] >= 0:
		_yaw0 = Basis(_anim.rotation_track_interpolate(_rot[0], FROM)).get_euler().y
	var rig: Skeleton3D = MeleeAnim._rig()
	if rig != null and rig.find_bone("Hips") >= 0:
		_rest_yaw = Basis(rig.get_bone_rest(rig.find_bone("Hips")).basis).get_euler().y
		_hips0 = rig.get_bone_rest(rig.find_bone("Hips")).origin
		if _hips_pos >= 0:
			_hips_from = _anim.position_track_interpolate(_hips_pos, FROM) * rig.motion_scale
	return true






static func advance(s: Soldier, delta: float) -> bool:
	var v: VillageDoors = VillageDoors.current
	if v == null or Net.puppet():
		return false
	if s.dk_gen != v.gen:
		s.dk_gen = v.gen
		_later(_except.bind(s, v))
	var a: Act = s.dk_act as Act
	if a != null:
		return _act(s, v, a, delta)
	var p: = s.global_position
	var list: Array = v.near(p)
	if list.is_empty():
		return false
	var walking: bool = s.path_index < s.path.size() and not s.dead and not s.downed
	for d: VillageDoors.Door in list:
		if not d.shut or not d.shown:
			continue
		if absf(p.y - d.centre.y) > 1.2:
			continue
		var rel: = p - d.centre
		var sd: = rel.dot(d.normal)
		var lat: = rel.dot(d.along)
		if absf(sd) < KICK_FROM and absf(lat) < ON_LEAF:

			_later(_open.bind(v, d, p, null))
			continue
		if not walking or absf(lat) > LAT_MAX or absf(sd) > KICK_MAX:
			continue
		if not _crosses(s, d, sd, lat):
			continue


		var k = d.kicker
		if k != null and k != s and is_instance_valid(k):
			s._planar_velocity = Vector3.ZERO
			s.velocity = Vector3.ZERO
			return true
		_begin(s, v, d, p, sd)
		return true
	return false




static func _crosses(s: Soldier, d: VillageDoors.Door, sd0: float, lat0: float) -> bool:
	var a: = s.global_position
	var sa: = sd0
	var la: = lat0
	var run: = 0.0
	var i: = s.path_index
	var last: = mini(s.path.size(), s.path_index + LOOK_POINTS)
	while i < last and run < LOOK_RUN:
		var b: Vector3 = s.path[i]
		var rel: = b - d.centre
		var sb: = rel.dot(d.normal)
		var lb: = rel.dot(d.along)
		if (sa > 0.0) != (sb > 0.0) and absf(sa - sb) > 0.0001:
			var u: = sa / (sa - sb)
			return absf(la + (lb - la) * u) < CROSS_W
		run += Vector2(b.x - a.x, b.z - a.z).length()
		a = b
		sa = sb
		la = lb
		i += 1
	return false


static func _begin(s: Soldier, v: VillageDoors, d: VillageDoors.Door, p: Vector3, sd: float) -> void :
	var a: = Act.new()
	a.door = d
	a.from = p
	var side: = 1.0 if sd >= 0.0 else -1.0
	var lat: = clampf((p - d.centre).dot(d.along), - LAT_KEEP, LAT_KEEP)
	a.spot = d.centre + d.normal * side * KICK_DIST + d.along * lat
	a.spot.y = p.y
	a.face = - d.normal * side
	s.dk_act = a
	begun += 1
	_later(_claim.bind(d, s))
	_later(v.tell_kick.bind(s, d))




static func _act(s: Soldier, v: VillageDoors, a: Act, delta: float) -> bool:
	a.t += delta
	var d: VillageDoors.Door = a.door
	if s.dead or s.downed or d == null or not d.shown or not d.shut and not a.hit:
		_end(s, d)
		return false


	if not a.hit:
		var rel: = s.global_position - d.centre
		if s.path_index >= s.path.size() or not _crosses(s, d, rel.dot(d.normal), rel.dot(d.along)):
			_end(s, d)
			return false
	if a.t < CONTACT:
		var p: = s.global_position
		var to: = Vector3(a.spot.x - p.x, 0.0, a.spot.z - p.z)
		var k: = clampf(delta / SQUARE, 0.0, 1.0)
		s.global_position = Vector3(p.x + to.x * k, p.y, p.z + to.z * k)
	s._planar_velocity = Vector3.ZERO
	s.velocity = Vector3.ZERO
	s.face(a.face)
	if not a.hit and a.t >= CONTACT:
		a.hit = true
		landed += 1
		_later(_open.bind(v, d, a.from, s))



	if a.hit and a.t >= TO - FROM:
		_later(preload("res://scripts/ai/cqb_kick.gd").kick_done.bind(s, d, a.face))
	if a.t >= TO - FROM:
		_end(s, d)
		return false
	return true



static func _end(s: Soldier, d: VillageDoors.Door) -> void :
	s.dk_act = null
	if d != null:
		_later(_release.bind(d, s))



static func _claim(d: VillageDoors.Door, s: Soldier) -> void :
	d.kicker = s


static func _release(d: VillageDoors.Door, s: Soldier) -> void :
	if d.kicker == s:
		d.kicker = null



static func _open(v: VillageDoors, d: VillageDoors.Door, from: Vector3, by: Soldier) -> void :
	if v == null or not is_instance_valid(v):
		return
	if v.open(d, from):
		if by != null:
			VillageDoors.kicked += 1
		else:
			VillageDoors.pushed += 1
		v.tell_open(d)
		v.bang(d, by != null)



static func _except(s: Soldier, v: VillageDoors) -> void :
	if is_instance_valid(s) and v != null and is_instance_valid(v) and v.body != null:
		s.add_collision_exception_with(v.body)



static func _later(c: Callable) -> void :
	if TickCrew.phase:
		TickCrew.note(c)
	else:
		c.call()





static func weight(t: float) -> float:
	var length: = TO - FROM
	if t <= 0.0 or t >= length:
		return 0.0
	var wi: = smoothstep(0.0, FADE_IN, t)
	var wo: = 1.0 - smoothstep(length - FADE_OUT, length, t)
	return minf(wi, wo)



static func push(s: Soldier, pose) -> void :
	if pose == null:
		return
	var a: Act = s.dk_act as Act
	if a == null:
		if pose.door_kick != 0.0:
			pose.door_kick = 0.0
		return
	pose.door_kick = weight(a.t)
	pose.door_kick_t = a.t




static func apply(skel: Skeleton3D, t: float, w: float) -> void :
	if _anim == null or w <= 0.002:
		return
	var tt: = clampf(FROM + t, FROM, TO)
	var yaw_fix: = Quaternion.IDENTITY
	if _rot[0] >= 0 and not KEEP_TURN:
		var yaw: = Basis(_anim.rotation_track_interpolate(_rot[0], tt)).get_euler().y
		yaw_fix = Quaternion(Vector3.UP, - wrapf(yaw - _rest_yaw, - PI, PI))
	for k in BONES.size():
		var tr: = _rot[k]
		if tr < 0:
			continue
		var bi: = skel.find_bone(BONES[k])
		if bi < 0:
			continue
		var q: Quaternion = _anim.rotation_track_interpolate(tr, tt)
		if k == 0:
			q = yaw_fix * q
		var bw: float = w * float(SHARE[k])
		skel.set_bone_pose_rotation(bi, skel.get_bone_pose_rotation(bi).slerp(q.normalized(), bw))


	if KEEP_TURN:
		var hb: = skel.find_bone("Hips")
		var sb: = skel.find_bone("Spine")
		if hb >= 0 and sb >= 0:
			var hq: = skel.get_bone_pose_rotation(hb)
			var turn: = Quaternion(Vector3.UP, wrapf(_rest_yaw - Basis(hq).get_euler().y, - PI, PI))
			var sq: = skel.get_bone_pose_rotation(sb)
			var want: = (hq.inverse() * turn * hq * sq).normalized()
			skel.set_bone_pose_rotation(sb, sq.slerp(want, w))


	if _hips_pos >= 0:
		var hi: = skel.find_bone("Hips")
		if hi >= 0:
			var cur: = skel.get_bone_pose_position(hi)
			var v: Vector3 = _anim.position_track_interpolate(_hips_pos, tt) * skel.motion_scale
			skel.set_bone_pose_position(hi, cur.lerp(Vector3(_hips0.x + v.x - _hips_from.x, v.y, _hips0.z + v.z - _hips_from.z), w))
