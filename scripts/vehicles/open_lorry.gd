class_name OpenLorry
extends RefCounted











































const SCENE: = "res://Assets/Vehicles/M35/m35_open.scn"





const META: = &"reserve_hull"

const BED: = &"open_bed"

static var on: bool = not UserArgs.args.has("--oldlorryback")
static var down_on: bool = not UserArgs.args.has("--oldlorrydown")
static var dust_off: bool = not UserArgs.args.has("--oldlorrydust")



const PER_SIDE: = 6
const PITCH: = 0.53
const FIRST: = 0.28



const HIP_OUT: = 0.0


const HIP_OVER: = 0.1
const FOOT_OUT: = 0.4
const FOOT_Y: = 0.03
const LEAN: = 0.07

const LANE: = 0.24

const STAND_AFT: = 1.15

const LIP_IN: = 0.14

const CORNER_OUT: = 1.9
const CORNER_AFT: = 1.5

const JOG: = 3.4
const BED_WALK: = 1.45

const LIP_GAP: = 1.05


const STOOP: = 0.0

const SIT_T: = 0.42
const RISE_T: = 0.4

const LAND: = 1.55
const LAND_RANK: = 0.9
const LAND_ACROSS: = 0.78

const FALL_RISE: = 0.95


const GROUND_RISE: = 0.08
const GROUND_UNDER: = 0.6


static var _beds: = {}

static var sat: = 0
static var downs: = 0



static func mark(v: Vehicle, bits: = -1) -> void :
	if v != null:
		v.set_meta(META, bits if bits >= 0 else ((1 if on else 0) | (2 if dust_off else 0)))



static func reserve(v) -> bool:
	return v != null and v.has_meta(META)



static func scene_for(v: Vehicle) -> String:
	if not M35Truck.on or v == null or v.kind != Vehicle.Kind.TRUCK or not v.has_meta(META)\
	or (int(v.get_meta(META)) & 1) == 0:
		return ""

	if RebelLorry.scene_path(Game.faction_of(v.team), v.variant) != "":
		return ""
	return SCENE if ResourceLoader.exists(SCENE) else ""



static func fit(v: Vehicle, model: Node3D) -> void :
	if v == null or model == null or not model.has_meta(&"bed"):
		return
	var key: = model.scene_file_path
	if not _beds.has(key):
		_beds[key] = _build(model.get_meta(&"bed"))

	var b: Dictionary = (_beds[key] as Dictionary).duplicate()
	b["lip_t"] = [0.0, 0.0]
	v.set_meta(BED, b)



static func is_open(v) -> bool:
	return v != null and v.has_meta(BED)


static func seats(v) -> Array:
	return (v.get_meta(BED) as Dictionary).rows



static func chair_of(v) -> Vector4:
	return (v.get_meta(BED) as Dictionary).chair if v != null and v.has_meta(BED) else Vector4.ZERO






static func fall(v: Vehicle, s: Soldier, out: Vector3) -> Array:
	var b: Dictionary = v.get_meta(BED)
	var up: Vector3 = v.ride_xf().affine_inverse() * s.global_position
	if up.y < float(b.floor) - GROUND_UNDER:
		return [s.global_position, GROUND_RISE]
	var at: Vector3 = v.global_transform.affine_inverse() * s.global_position
	var reach: float = Vehicle.HULL[v.kind].x * 0.5 + TroopBay.DEATH_CLEAR - absf(at.x)
	return [s.global_position + _flat(out) * maxf(reach, 1.0), FALL_RISE]



static func quiet(v) -> bool:
	return v != null and v.has_meta(META) and (int(v.get_meta(META)) & 2) != 0


static func _build(d: Dictionary) -> Dictionary:
	var box: Vector3 = Vehicle.HULL[Vehicle.Kind.TRUCK]
	var floor_y: = float(d.floor)
	var x: = float(d.seat_in) + HIP_OUT
	var rows: Array = []
	for i in PER_SIDE:
		var z: = float(d.z0) + FIRST + float(i) * PITCH
		for side: float in [-1.0, 1.0]:

			rows.append({"at": Vector3(side * x / box.x, floor_y / box.y, z / box.z), "kneel": false, 
				"face": Vector3( - side, 0.0, 0.0), "x": side * x, "z": z})
	return {"rows": rows, "floor": floor_y, "gate_z": float(d.gate_z), 
		"chair": Vector4(float(d.seat) - floor_y + HIP_OVER, FOOT_OUT, FOOT_Y, LEAN)}


static func _ease(u: float) -> float:
	var k: = clampf(u, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


static func _flat(d: Vector3) -> Vector3:
	var f: = Vector3(d.x, 0.0, d.z)
	return f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD



static func _along(path: Array, d: float) -> Vector3:
	var left: = maxf(d, 0.0)
	for i in range(1, path.size()):
		var a: Vector3 = path[i - 1]
		var b: Vector3 = path[i]
		var seg: = a.distance_to(b)
		if left <= seg or i == path.size() - 1:
			return a.lerp(b, clampf(left / maxf(seg, 0.001), 0.0, 1.0))
		left -= seg
	return path[path.size() - 1]





static func begin_in(bay, s: Soldier) -> void :
	var v: Vehicle = bay.vehicle
	var b: Dictionary = v.get_meta(BED)
	var rows: Array = b.rows
	var row: Dictionary = rows[maxi(bay.on_top.find(s), 0) % rows.size()]
	var side: = signf(float(row.x))
	var lane: = side * LANE
	var gz: = float(b.gate_z)
	var from: Vector3 = v.global_transform.affine_inverse() * s.global_position
	from.y = 0.0
	var stand: = Vector3(lane, 0.0, gz + STAND_AFT)
	var path: Array = [from]

	if from.z < gz + 0.9:
		var out: = signf(from.x) if absf(from.x) > 0.05 else side
		path.append(Vector3(out * maxf(CORNER_OUT, absf(from.x)), 0.0, maxf(from.z, gz - 4.0)))
		path.append(Vector3(out * CORNER_OUT, 0.0, gz + CORNER_AFT))
	path.append(stand)
	var length: = 0.0
	for i in range(1, path.size()):
		length += (path[i - 1] as Vector3).distance_to(path[i])
	var jog: = length / JOG
	var clip: RideAnim.Clip = bay._climb_clip()
	var climb: float = TroopBay._ride_time(clip, TroopBay.CLIMB_TIME) * 1.15
	var walk: = absf(gz - LIP_IN - float(row.z)) / BED_WALK


	var now: = float(Engine.get_physics_frames()) / float(maxi(Engine.physics_ticks_per_second, 1))
	var lip_t: Array = b.lip_t
	var k: = 0 if side < 0.0 else 1
	var start: = maxf(now + jog, float(lip_t[k]))
	lip_t[k] = start + LIP_GAP
	var wait: = start - now - jog
	var st: = {"wait": wait, "jog": jog, "climb": climb, "walk": walk, "path": path, "len": length, 
		"lane": lane, "x": float(row.x), "z": float(row.z), "stand": stand}
	bay._moving[s] = [TroopBay.Move.BED_IN, 0.0, wait + jog + climb + walk + SIT_T, s.global_position, 
		Vector3.ZERO, null, st]
	s.ride_pose = Soldier.Ride.NONE
	sat += 1



static func tick_in(bay, s: Soldier, m: Array) -> void :
	var st: Dictionary = m[6]
	var v: Vehicle = bay.vehicle
	var b: Dictionary = v.get_meta(BED)
	var t: = float(m[1])
	var gx: = v.global_transform
	if t < float(st.wait):
		s.drive_carried(Vector3.ZERO)
		return
	t -= float(st.wait)
	if t < float(st.jog):
		var d: = t / maxf(float(st.jog), 0.001) * float(st.len)
		bay._step_to(s, bay._on_ground(gx * _along(st.path, d)), bay._on_ground(gx * _along(st.path, d + 0.5)), JOG)
		return
	t -= float(st.jog)
	var rx: = v.ride_xf()
	var floor_y: = float(b.floor)
	var lip_z: = float(b.gate_z) - LIP_IN
	if t < float(st.climb):

		var cu: = t / float(st.climb)
		var clip: RideAnim.Clip = bay._climb_clip()
		bay._ride_state(s, clip, cu)
		var a: Vector3 = bay._on_ground(gx * (st.stand as Vector3))
		var lip: Vector3 = rx * Vector3(float(st.lane), floor_y, lip_z)
		var p: = a.lerp(lip, cu if clip == null else clip.travel_at(cu))
		p.y = lerpf(a.y, lip.y, _ease(cu)) + sin(cu * PI) * 0.18
		s.global_position = p
		s.face(_flat( - gx.basis.z), true)
		s.drive_carried(Vector3.ZERO)
		return
	t -= float(st.climb)
	if t < float(st.walk):

		var z: = lerpf(lip_z, float(st.z), t / maxf(float(st.walk), 0.001))
		var p2: = Vector3(float(st.lane), floor_y, z)
		bay._step_to(s, rx * p2, rx * (p2 + Vector3(0.0, 0.0, -0.3)), BED_WALK)
		s.carried_crouch = STOOP * _ease(t / 0.3)
		return
	t -= float(st.walk)

	var k: = _ease(t / SIT_T)
	var side: = signf(float(st.x))
	s.global_position = rx * Vector3(lerpf(float(st.lane), float(st.x), k), floor_y, float(st.z))
	s.drive_carried(Vector3.ZERO)
	s.face(_flat(rx.basis * Vector3(0.0, 0.0, -1.0).slerp(Vector3( - side, 0.0, 0.0), k)), true)
	s.carried_crouch = STOOP * (1.0 - k)
	s.ride_pose = Soldier.Ride.SEAT



static func end_in(s: Soldier) -> void :
	s.carried_crouch = -1.0
	s.crouch_target = 0.0
	s.drive_carried(Vector3.ZERO)
	s.ride_pose = Soldier.Ride.SEAT






static func queue_out(bay, some: bool, only: Array) -> void :
	var queued: = {}
	for e in bay._exit_queue:
		queued[e[0]] = true
	for i in range(bay.on_top.size() - 1, -1, -1):
		var s = bay.on_top[i]
		if not is_instance_valid(s) or queued.has(s) or (some and not only.has(s)):
			continue

		if bay._moving.has(s) and int(bay._moving[s][0]) == TroopBay.Move.BED_OUT:
			continue
		bay._exit_queue.append([s, Vector3.INF])



static func begin_out(bay, s: Soldier) -> void :
	var v: Vehicle = bay.vehicle
	var b: Dictionary = v.get_meta(BED)

	if bay._moving.has(s) and int(bay._moving[s][0]) == TroopBay.Move.BED_IN:
		var m: Array = bay._moving[s]
		var st0: Dictionary = m[6]
		if float(m[1]) < float(st0.wait) + float(st0.jog) + float(st0.climb) * 0.5:
			bay.on_top.erase(s)
			bay._moving.erase(s)
			bay._ride_state(s, null, 1.0)
			bay._land(s, false)
			return

	var at: Vector3 = v.ride_xf().affine_inverse() * s.global_position
	var side: = signf(at.x) if absf(at.x) > 0.02 else 1.0
	var lip_z: = float(b.gate_z) - LIP_IN


	bay._aim_t.erase(s)
	s.stop_aiming()
	var st: = {"x": at.x, "z": minf(at.z, lip_z), "lane": side * LANE, 
		"rise": RISE_T if down_on else 0.0, 
		"walk": maxf(lip_z - at.z, 0.0) / BED_WALK if down_on else 0.0}
	bay._moving[s] = [TroopBay.Move.BED_OUT, 0.0, maxf(float(st.rise) + float(st.walk), 0.02), s.global_position, 
		Vector3.ZERO, null, st]
	s.ride_pose = Soldier.Ride.NONE


static func tick_out(bay, s: Soldier, m: Array) -> void :
	var st: Dictionary = m[6]
	if float(st.rise) + float(st.walk) <= 0.0:
		return
	var v: Vehicle = bay.vehicle
	var b: Dictionary = v.get_meta(BED)
	var rx: = v.ride_xf()
	var floor_y: = float(b.floor)
	var t: = float(m[1])
	if t < float(st.rise):

		var k: = _ease(t / float(st.rise))
		var side: = signf(float(st.x)) if absf(float(st.x)) > 0.02 else 1.0
		s.global_position = rx * Vector3(lerpf(float(st.x), float(st.lane), k), floor_y, float(st.z))
		s.drive_carried(Vector3.ZERO)
		s.face(_flat(rx.basis * Vector3( - side, 0.0, 0.0).slerp(Vector3(0.0, 0.0, 1.0), k)), true)
		s.carried_crouch = STOOP * k
		return
	t -= float(st.rise)
	var z: = lerpf(float(st.z), float(b.gate_z) - LIP_IN, clampf(t / maxf(float(st.walk), 0.001), 0.0, 1.0))
	var p: = Vector3(float(st.lane), floor_y, z)
	bay._step_to(s, rx * p, rx * (p + Vector3(0.0, 0.0, 0.3)), BED_WALK)

	s.carried_crouch = STOOP * clampf((float(b.gate_z) - LIP_IN - z) / 0.35, 0.0, 1.0)



static func off_lip(bay, s: Soldier, m: Array) -> void :
	bay.on_top.erase(s)
	var st: Dictionary = m[6]
	var v: Vehicle = bay.vehicle
	var b: Dictionary = v.get_meta(BED)
	var gx: = v.global_transform
	var lip: Vector3 = v.ride_xf() * Vector3(float(st.lane), float(b.floor), float(b.gate_z) - LIP_IN)
	var aft: = _flat(gx.basis.z)
	var n: int = bay._tail_outs
	bay._tail_outs += 1
	var land: Vector3 = bay._on_ground(lip + aft * (LAND + float((n / 3) % 2) * LAND_RANK)
		+ _flat(gx.basis.x) * ((float(n % 3) - 1.0) * LAND_ACROSS - float(st.lane)))
	s.carried_crouch = -1.0
	s.crouch_target = 0.0
	s.drive_carried(Vector3.ZERO)
	s.global_position = lip
	s.face(aft, true)
	var drop: RideAnim.Clip = null
	if TroopBay.take_enabled:
		drop = (Soldier.ride_clips().get(TroopBay.DOOR_STEPS[n % TroopBay.DOOR_STEPS.size()], null) as RideAnim.Clip)\
		if down_on else bay._deal_drop()
	bay._moving[s] = [TroopBay.Move.JUMP, 0.0, TroopBay._ride_time(drop, TroopBay.JUMP_TIME), lip, land, drop]
	s.ride_pose = Soldier.Ride.NONE
	downs += 1
