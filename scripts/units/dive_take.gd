class_name DiveTake
extends RefCounted

























const LIB: = "res://Assets/dive/balance_dives.res"

const PREFIX: = "dir_"


const CARRY: = 0.6


const MOVE_FROM: = 0.04
const LEAD: = 0.12
const STILL_SPEED: = 0.15
const TAIL: = 0.2


const LAND_FADE: = 0.4


static var on: = not UserArgs.args.has("--olddivetakes")


static var landings: = 0
static var landings_refused: = 0



static var _meta: = {}
static var _summary: = "no eight-way dives"


static func is_dir(key: String) -> bool:
	return key.begins_with(PREFIX)


static func has_takes() -> bool:
	return on and not _meta.is_empty()


static func summary() -> String:
	return _summary



static func travel_yaw(key: String) -> float:
	return float((_meta.get(key, {}) as Dictionary).get("travel_yaw", 0.0))



static func head_yaw(key: String) -> float:
	return float((_meta.get(key, {}) as Dictionary).get("head_yaw", 0.0))



static func face_up(key: String) -> bool:
	return bool((_meta.get(key, {}) as Dictionary).get("face_up", false))



static func pick(rel: float) -> String:
	var best: = ""
	var err: = INF
	for key: String in _meta:
		var e: = absf(wrapf(rel - travel_yaw(key), - PI, PI))
		if e < err:
			err = e
			best = key
	return best







static func land(s: Soldier) -> void :
	var key: String = s.dive_clip.key
	var fwd: = - s.global_transform.basis.z
	fwd.y = 0.0
	var head: = fwd.normalized().rotated(Vector3.UP, head_yaw(key)) if fwd.length_squared() > 0.0001 else Vector3.ZERO
	var up: = face_up(key)
	var faded: bool = s._anim_on and s._pose != null and s._pose.snap_fresh()
	s._end_dive()
	if s.prone == null or head == Vector3.ZERO or not s.may_go_prone() or not s.prone_ground_ok(head):
		if not TickCrew.phase or TickCrew.tally(&"DiveTake.landings_refused"):
			landings_refused += 1
		if faded and Soldier.dive_fade_on:
			s._pose.start_snapshot_fade(Soldier.DIVE_CUT_FADE, false, true, false)
		return


	s.rotation.y = atan2( - head.x, - head.z)
	s.desired_facing = head
	s._yaw_snap = (s._yaw_snap + 1) % 256
	s._snap_turn()
	s.prone.enter_lying(1.0)
	if up:
		var side: = 1 if s._dive_dir.dot(s.global_transform.basis.x) >= 0.0 else -1
		s.prone.roll_from_back(side)



	s._prone_wire_out(0.0)
	s.on_prone_change(true)
	if faded:
		s._pose.start_snapshot_fade(LAND_FADE, false, true, true, SoldierPose.SNAP_SMOOTH)
	if not TickCrew.phase or TickCrew.tally(&"DiveTake.landings"):
		landings += 1
	var b: = s.brain as SoldierBrain
	if b != null and b.prone_ai != null:
		b.prone_ai.on_dive_landed()




static func puppet_tick(s: Soldier) -> void :
	if not on or s._pose == null:
		return
	var dv: bool = s.dive_clip != null and is_dir(s.dive_clip.key)
	if dv:
		if s._anim_on:
			s._pose.keep_snapshot_fresh()
	elif s._dive_dir_seen and s.prone != null and s.prone.lying() and s._pose.snap_fresh():
		s._pose.start_snapshot_fade(LAND_FADE, false, true, true, SoldierPose.SNAP_SMOOTH)
	s._dive_dir_seen = dv



static func add_clips(out: Dictionary) -> void :
	_meta.clear()
	if not on:
		return
	if not ResourceLoader.exists(LIB):
		push_error("dive take: no %s (tools/bake_dive_takes.gd)" % LIB)
		return
	var lib: = load(LIB) as AnimationLibrary
	var skel: = VaultAnim._rig()
	if lib == null or skel == null:
		return
	var names: = PackedStringArray()
	for anim_name in lib.get_animation_list():
		var c: = _prepare(String(anim_name), lib.get_animation(anim_name), skel)
		if c != null:
			out[c.key] = c
			names.append("%s %.1fm %+.0f" % [String(anim_name), c.carry_m, rad_to_deg(travel_yaw(c.key))])
	_summary = "%d eight-way dives (%s)" % [names.size(), ", ".join(names)]


static func _prepare(anim_name: String, a: Animation, skel: Skeleton3D) -> DiveAnim.Clip:
	if a == null:
		return null
	var c: = DiveAnim.Clip.new()
	c.key = PREFIX + anim_name
	c.anim = a
	c.motion_scale = skel.motion_scale
	var hip_pos: = -1
	for tr in a.get_track_count():
		var bone_name: = str(a.track_get_path(tr)).get_slice(":", 1)
		if not c.tracks.has(bone_name):
			c.tracks[bone_name] = [-1, -1]
		match a.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				c.tracks[bone_name][0] = tr
				if bone_name == "Hips":
					c._hips_track_rot = tr
			Animation.TYPE_POSITION_3D:
				c.tracks[bone_name][1] = tr
				if bone_name == "Hips":
					c._hips_track_pos = tr
					hip_pos = tr
	if c._hips_track_rot < 0 or hip_pos < 0:
		push_error("dive take: '%s' has no pelvis" % anim_name)
		return null
	var w: = _window(a, hip_pos)
	c.from = w.x
	c.length = maxf(w.y - w.x, 0.05)
	c.play_time = c.length
	c._hips_rest = skel.get_bone_rest(skel.find_bone("Hips")).origin
	c._yaw0 = DiveAnim.Clip._yaw_of(a.rotation_track_interpolate(c._hips_track_rot, c.from))
	DiveAnim._measure(c, skel)
	c.carry_m = c.travel_m * CARRY
	_meta[c.key] = _direction(c, skel, hip_pos)
	return c



static func _window(a: Animation, hip_pos: int) -> Vector2:
	var step: = 1.0 / 30.0
	var p0: = a.position_track_interpolate(hip_pos, 0.0)
	var start: = 0.0
	var t: = 0.0
	while t <= a.length:
		if a.position_track_interpolate(hip_pos, t).distance_to(p0) > MOVE_FROM:
			start = maxf(t - LEAD, 0.0)
			break
		t += step
	var last: = a.length
	t = a.length - step
	while t > start:
		var v: = (a.position_track_interpolate(hip_pos, t + step) - a.position_track_interpolate(hip_pos, t)) / step
		if v.length() > STILL_SPEED:
			last = t + step
			break
		t -= step
	return Vector2(start, minf(last + TAIL, a.length))




static func _direction(c: DiveAnim.Clip, skel: Skeleton3D, hip_pos: int) -> Dictionary:
	var align: = Quaternion(Vector3.UP, - c._yaw0)
	var fwd: = Vector3(0.0, 0.0, 1.0)
	var p0: = c.anim.position_track_interpolate(hip_pos, c.from)
	var far: = Vector3.ZERO
	var t: = c.from
	while t <= c.from + c.length:
		var d: = c.anim.position_track_interpolate(hip_pos, t) - p0
		d.y = 0.0
		if d.length() > far.length():
			far = d
		t += 1.0 / 30.0
	far = align * far
	var travel: = fwd.signed_angle_to(Vector3(far.x, 0.0, far.z), Vector3.UP) if far.length() > 0.05 else 0.0

	var n: = skel.get_bone_count()
	var names: = PackedStringArray()
	var parent: = PackedInt32Array()
	var rest: Array[Transform3D] = []
	names.resize(n)
	parent.resize(n)
	rest.resize(n)
	for i in n:
		names[i] = skel.get_bone_name(i)
		parent[i] = skel.get_bone_parent(i)
		rest[i] = skel.get_bone_rest(i)
	var g: Array = DiveAnim._pose(c, names, parent, rest, n, c.from + c.length)
	var hips: Vector3 = (g[skel.find_bone("Hips")] as Transform3D).origin
	var head: Vector3 = (g[skel.find_bone("Head")] as Transform3D).origin
	var sl: Vector3 = (g[skel.find_bone("LeftUpperArm")] as Transform3D).origin
	var sr: Vector3 = (g[skel.find_bone("RightUpperArm")] as Transform3D).origin
	var axis: = align * (head - hips)
	axis.y = 0.0
	var head_yaw: = fwd.signed_angle_to(axis.normalized(), Vector3.UP) if axis.length() > 0.05 else travel

	var up_body: = (sl + sr) * 0.5 - hips
	var face_up: = false
	if up_body.length_squared() > 1e-06 and (sl - sr).length_squared() > 1e-06:
		face_up = (sl - sr).normalized().cross(up_body.normalized()).y > 0.2
	return {"travel_yaw": travel, "head_yaw": head_yaw, "face_up": face_up}




















static var rifle_on: = not UserArgs.args.has("--olddiverifle")


const FRONT_FROM: = 0.5
const FRONT_TO: = 0.94


const HOLD_AHEAD: = 0.2
const HOLD_UNDER: = 0.04
const HOLD_RIGHT: = 0.05

const RIFLE_CLEAR: = 0.04

const MAG_FOOT: = Vector3(0.0, -0.21, 0.07)




static func hold_w(p: SoldierPose) -> float:
	if not rifle_on or p.dive_clip == null or p.downed > 0.002 or not is_dir(p.dive_clip.key):
		return 0.0
	return clampf(p.dive, 0.0, 1.0)




static func rifle(p: SoldierPose, skel: Skeleton3D, chest_bone: int, chest_pose: Transform3D, seat: Vector3, 
		seat_basis: Basis, was: Transform3D, w: float) -> Transform3D:
	var g: Transform3D = skel.global_transform
	var to_skel: Basis = g.basis.inverse()
	var up: Vector3 = (to_skel * Vector3.UP).normalized()
	var dev: Basis = (chest_pose.basis * skel.get_bone_global_rest(chest_bone).basis.inverse()).orthonormalized()
	var o: Vector3 = chest_pose.origin + dev * seat
	var b: Basis = (dev * seat_basis).orthonormalized()
	var front: Vector3 = dev * Vector3(0.0, 0.0, 1.0)
	var fd: float = smoothstep(FRONT_FROM, FRONT_TO, - front.dot(up))
	if fd > 0.002 and p._arm_up.size() > 1 and p._arm_up[0] >= 0 and p._arm_up[1] >= 0:
		var along: Vector3 = dev * Vector3.UP
		along -= up * along.dot(up)
		if along.length_squared() > 0.0004:
			along = along.normalized()
			var right: Vector3 = along.cross(up).normalized()
			var sh: Vector3 = (skel.get_bone_global_pose(p._arm_up[0]).origin
				+ skel.get_bone_global_pose(p._arm_up[1]).origin) * 0.5
			var lb: Basis = Basis.looking_at( - along, up)
			var grip: Vector3 = sh + along * HOLD_AHEAD - up * HOLD_UNDER + right * HOLD_RIGHT
			o = o.lerp(grip - lb * p.grip_r, fd)
			b = b.slerp(lb, fd).orthonormalized()
	var x: = Transform3D(b, o)
	var low: = INF
	var pts: = PackedVector3Array([p.muzzle_local, p.butt_local, p.grip_r, p.grip_l, MAG_FOOT])
	for q: Vector3 in pts:
		low = minf(low, (g * (x * q)).y)
	var need: float = p.ground_y + RIFLE_CLEAR - low
	if need > 0.0:
		x.origin += to_skel * Vector3(0.0, need, 0.0)
	return was.interpolate_with(x, w)







const ELBOW_CLEAR: = 0.05
const ELBOW_EASE: = 0.06




static func elbow(p: SoldierPose, skel: Skeleton3D, arm: int, target: Vector3, pole: Vector3, el: Vector3, 
		w: float) -> Vector3:
	var g: Transform3D = skel.global_transform
	var under: float = p.ground_y + ELBOW_CLEAR - (g * el).y
	if under <= 0.0 or pole.length_squared() < 1e-08:
		return el
	var up: Vector3 = (g.basis.inverse() * Vector3.UP).normalized()
	var k: float = clampf(under / ELBOW_EASE, 0.0, 1.0) * w
	return p._bent_elbow(skel, arm, target, pole.normalized().lerp(up, k))
