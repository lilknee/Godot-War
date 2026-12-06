class_name ZuMount
extends RefCounted





































static var enabled: bool = not UserArgs.args.has("--oldtechnical")

const SCENE: = "res://Assets/Vehicles/lowpoly/technical.scn"

const FIRE: = preload("res://scripts/fx/zu_fire.gd")






const RIDE: = {
	&"axles": [-2.011, 1.54], &"half": 1.031, &"pivot": Vector3(0.0, 1.05, 0.3), 
	&"roll_y": 0.62, &"hz": Vector3(1.7, 1.35, 1.2), &"zeta": Vector3(0.22, 0.24, 0.21), 
	&"full": 3.2, &"road": 1.35, &"squat": 0.0105, &"dive": 0.013, &"lean": 0.0125, 
	&"max": Vector3(0.12, 0.09, 0.11)}



const CHAIR: = Vector4(0.3, 0.58, 0.03, deg_to_rad(13.0))

const GUNNER_AT: = Vector3(-0.04, -0.21, 0.07)


const GRIP_L: = Vector3(-0.07, 0.46, -0.44)





const TRAVERSE_ACC: = deg_to_rad(520.0)


const BRAKE: = 0.82


const ELEVATE_MAX: = deg_to_rad(80.0)
const ELEVATE_ACC: = deg_to_rad(380.0)
const ELEV_MIN: = deg_to_rad(-9.0)
const ELEV_MAX: = deg_to_rad(83.0)

const ELEV_REST: = deg_to_rad(5.0)




const CAB_ARC: = deg_to_rad(37.0)
const CAB_FADE: = deg_to_rad(9.0)
const CAB_ELEV: = deg_to_rad(13.5)


const CAB_LOOK: = deg_to_rad(22.0)






const PAINTS: = ["desert", "rust", "green", "nato"]
const PAINT_DIR: = "res://Assets/Vehicles/TechnicalZU/"
const PAINT_ODDS_DESERT: = [0.45, 0.35, 0.1, 0.1]
const PAINT_ODDS: = [0.3, 0.15, 0.3, 0.25]
static var _paint_mats: = {}








const MARK_ROOF: = Vector3(0.0, 2.113, -0.3)
const MARK_DOOR: = Vector3(1.1335, 1.1, -0.5)
const MARK_DOOR_LEAN: = deg_to_rad(6.8)



const RPM: = 940.0
const RPM_SPREAD: = 0.035

const RECOIL_M: = 0.085
const RECOIL_HOLD: = 0.006
const RECOIL_T: = 0.052


const BUCK: = deg_to_rad(0.55)
const SHIVER: = deg_to_rad(0.3)
const YAW_SHIVER: = deg_to_rad(0.2)
const SHIVER_DIE: = 5.0


const KICK: = Vector2(0.0042, 0.003)


const FIRE_HOLD: = 0.15

const HEAT_PER: = 0.018
const HEAT_COOL: = 0.09
const HEAT_SMOKE: = 0.6

const WHEEL_TRAVERSE: = 9.0
const WHEEL_ELEVATE: = 12.0


static var _live: Array[WeakRef] = []

static var shots_drawn: = 0
static var wheel_turned: = 0.0

static var claimed: = 0

var v: Vehicle = null
var turret: Node3D = null
var gun: Node3D = null
var barrels: Array[Node3D] = []
var muzzles: Array[Node3D] = []
var ejects: Array[Node3D] = []
var seat: Node3D = null
var eye: Node3D = null
var grip: Node3D = null
var gunner: Soldier = null
var fire: FIRE = null

var mid: Marker3D = null

var paint_i: = 0

var _barrel_rest: Array[Vector3] = []
var _wheel_near: Node3D = null
var _wheel_far: Node3D = null
var _near_rest: = Transform3D.IDENTITY
var _far_rest: = Transform3D.IDENTITY
var _near_turn: = 0.0
var _far_turn: = 0.0
var _last_yaw: = INF
var _last_pitch: = INF


var yaw_v: = 0.0
var pitch_v: = 0.0



var firing: = false
var _hold: = 0.0
var _cd: = PackedFloat32Array([0.0, 0.0])
var _rpm: = PackedFloat32Array([RPM, RPM])
var _since: = PackedFloat32Array([9.0, 9.0])
var _heat: = PackedFloat32Array([0.0, 0.0])
var _shiver: = 0.0
var _clock: = 0.0
var _rng: = RandomNumberGenerator.new()





func setup(hull: Vehicle, model: Node3D) -> bool:
	var t: = model.get_node_or_null("Sprung/Turret") as Node3D
	if t == null:
		t = model.get_node_or_null("Turret") as Node3D
	if t == null or t.get_node_or_null("Gun") == null:
		push_warning("%s has no Turret/Gun -- run tools/blender/bake_technical_zu.py, then bake_armour.gd -- --only=technical"
			%SCENE)
		return false
	v = hull
	turret = t
	gun = t.get_node("Gun") as Node3D
	for side in ["L", "R"]:
		var b: = gun.get_node_or_null("Barrel" + side) as Node3D
		if b == null:
			continue
		barrels.append(b)
		_barrel_rest.append(b.position)
		var mz: = b.get_node_or_null("Muzzle") as Node3D
		muzzles.append(mz if mz != null else b)
		var ej: = gun.get_node_or_null("Eject" + side) as Node3D
		ejects.append(ej if ej != null else b)
	seat = t.get_node_or_null("Seat") as Node3D
	eye = t.get_node_or_null("Eye") as Node3D
	_wheel_near = t.get_node_or_null("WheelNear") as Node3D
	_wheel_far = t.get_node_or_null("WheelFar") as Node3D
	if _wheel_near != null:
		_near_rest = _wheel_near.transform
		grip = _wheel_near.get_node_or_null("Grip") as Node3D
	if _wheel_far != null:
		_far_rest = _wheel_far.transform

	mid = Marker3D.new()
	mid.name = "MuzzleMid"
	var c: = Vector3.ZERO
	for g in muzzles.size():
		var mz: = muzzles[g]
		c += (mz.get_parent() as Node3D).transform * mz.position if mz.get_parent() != gun else mz.position
	if not muzzles.is_empty():
		c /= float(muzzles.size())
	mid.position = c
	gun.add_child(mid)
	_rng.seed = hash(String(hull.name)) ^ 10772
	_rpm[0] = RPM * (1.0 + RPM_SPREAD * 0.5)
	_rpm[1] = RPM * (1.0 - RPM_SPREAD * 0.5)
	_live.append(weakref(self))
	fire = FIRE.new()
	fire.name = "ZuFire"
	hull.add_child(fire)
	fire.setup(self)
	_build_gunner()
	return true



func muzzle_mid() -> Vector3:
	if muzzles.size() < 2:
		return gun.global_position
	return (muzzles[0].global_position + muzzles[1].global_position) * 0.5





func paint(model: Node3D) -> void :
	var forced: = -1
	for a: String in UserArgs.args:
		if a.begins_with("--technicalpaint="):
			forced = PAINTS.find(a.substr(17))
	if forced >= 0:
		paint_i = forced
	else:
		var odds: Array = PAINT_ODDS_DESERT if VehicleSkin._style == MatchConfig.Style.DESERT else PAINT_ODDS
		var u: = float(VehicleSkin.seed_of(v) % 1000) / 1000.0
		paint_i = odds.size() - 1
		var acc: = 0.0
		for i in odds.size():
			acc += float(odds[i])
			if u < acc:
				paint_i = i
				break
	if paint_i == 0:
		return
	for mi in Vehicle._all_meshes(model):
		for sfc in mi.mesh.get_surface_count():
			var src: = mi.mesh.surface_get_material(sfc) as StandardMaterial3D
			if src == null:
				continue
			var part: = ""
			if src.resource_name.begins_with("Toyota_Frame"):
				part = "body"
			elif src.resource_name.begins_with("ZSU23AAGun"):
				part = "gun"
			if part == "":
				continue
			var key: = "%s_%d_%d" % [part, paint_i, src.get_instance_id()]
			if not _paint_mats.has(key):
				var path: = PAINT_DIR + "technical_%s_%s.png" % [part, PAINTS[paint_i]]
				var d: = src.duplicate() as StandardMaterial3D
				if ResourceLoader.exists(path):
					d.albedo_texture = load(path)
				_paint_mats[key] = d
			mi.set_surface_override_material(sfc, _paint_mats[key])





static func mark(hull: Vehicle, mat: Material, painted: Node3D) -> void :
	var deck: Vector2 = Vehicle.MARK_DECK_SIZE
	hull._mark_plate(painted, hull._shared_mark_mesh(Vector3(deck.x, 0.03, deck.y)), mat, MARK_ROOF)
	var cab: Vector2 = Vehicle.MARK_CAB_SIZE
	var mesh: = hull._shared_mark_mesh(Vector3(0.025, cab.y, cab.x))
	for side in [-1.0, 1.0]:
		var s: float = side
		hull._mark_plate(painted, mesh, mat, Vector3(MARK_DOOR.x * s, MARK_DOOR.y, MARK_DOOR.z), MARK_DOOR_LEAN * s)



func muzzle_of(i: int) -> Vector3:
	return muzzles[posmod(i, muzzles.size())].global_position



func bore() -> Vector3:
	return - gun.global_basis.z.normalized()








static func slew(err: float, vel: float, vmax: float, acc: float, delta: float) -> Vector2:
	if delta <= 0.0:
		return Vector2(0.0, vel)
	var reach: = sqrt(2.0 * acc * BRAKE * absf(err))
	var want: = signf(err) * minf(minf(vmax, reach), absf(err) / delta)
	var nv: = vel + clampf(want - vel, - acc * delta, acc * delta)
	var step: = nv * delta

	if absf(step) > absf(err) and signf(step) == signf(err):
		step = err
		nv = err / delta
	return Vector2(step, nv)



func slew_yaw(err: float, vmax: float, delta: float) -> float:
	var r: = slew(err, yaw_v, vmax, TRAVERSE_ACC, delta)
	yaw_v = r.y
	return r.x



func slew_pitch(err: float, delta: float) -> float:
	var r: = slew(err, pitch_v, ELEVATE_MAX, ELEVATE_ACC, delta)
	pitch_v = r.y
	return r.x




static func floor_at(yaw: float) -> float:
	var off: = absf(wrapf(yaw, - PI, PI))
	if off >= CAB_ARC:
		return ELEV_MIN
	var k: = 1.0 - smoothstep(CAB_ARC - CAB_FADE, CAB_ARC, off)
	return lerpf(ELEV_MIN, CAB_ELEV, k)




func want_pitch(aim: Vector3) -> float:
	if aim == Vector3.INF or not aim.is_finite():
		return ELEV_REST
	var local: Vector3 = v.global_transform.basis.inverse() * (aim - gun.global_position)
	return clampf(atan2(local.y, Vector2(local.x, local.z).length()), ELEV_MIN, ELEV_MAX)




func hold_at_cab(yaw: float, step: float, pitch: float) -> float:
	var to: = wrapf(yaw + step, - PI, PI)
	var need: = floor_at(to)
	if pitch >= need - deg_to_rad(1.0):
		return step

	if absf(to) < absf(wrapf(yaw, - PI, PI)) or absf(to) < CAB_ARC:
		yaw_v = 0.0
		return 0.0
	return step







func tick(delta: float) -> void :
	if v == null or gun == null:
		return
	_clock += delta
	var was: = firing
	if v._mg_flash > 0.1 and not v.dead:
		_hold = FIRE_HOLD
	else:
		_hold -= delta
	firing = _hold > 0.0 and not v.dead
	if firing and not was:

		_cd[0] = _rng.randf_range(0.0, 0.012)
		_cd[1] = _rng.randf_range(0.018, 0.04)
		if fire != null:
			fire.burst_start()

		v.shake_coat(VehicleSkin.SHAKE_FIRE * 0.6, muzzle_mid(), true)
	elif was and not firing and fire != null:
		fire.burst_end()
	for g in barrels.size():
		_since[g] += delta
		_heat[g] = maxf(0.0, _heat[g] - HEAT_COOL * delta)
		if not firing:
			continue
		_cd[g] -= delta
		while _cd[g] <= 0.0:
			_round(g, - _cd[g])
			_cd[g] += 60.0 / _rpm[g] * _rng.randf_range(0.97, 1.03)
	_shiver = maxf(0.0, _shiver - delta * SHIVER_DIE) if not firing else 1.0
	_pose(delta)
	_turn_wheels()
	_push_gunner()
	if fire != null:
		fire.tick(delta)




func _round(g: int, late: float) -> void :
	_since[g] = late
	_heat[g] = minf(1.0, _heat[g] + HEAT_PER)
	shots_drawn += 1

	var along: = v.global_transform.basis.inverse() * bore()
	v.ride_kick(KICK.x * (0.4 + 0.6 * absf(along.z)) * signf( - along.z + 0.001), 
		KICK.y * along.x * (1.0 if g == 0 else 0.8))
	if fire != null:
		fire.round(g, late, _heat[g])





func _pose(delta: float) -> void :
	var buck: = 0.0
	for g in barrels.size():
		var s: = _since[g]
		var r: = 0.0
		if s < RECOIL_HOLD:
			r = 1.0
		elif s < RECOIL_HOLD + RECOIL_T:
			r = 1.0 - smoothstep(0.0, RECOIL_T, s - RECOIL_HOLD)
		barrels[g].position = _barrel_rest[g] + Vector3(0.0, 0.0, RECOIL_M * r)
		buck = maxf(buck, r * r)
	if _shiver > 0.0 or buck > 0.0:
		var jit: = sin(_clock * 91.0) * 0.6 + sin(_clock * 57.0 + 1.3) * 0.4
		gun.rotation.x += BUCK * buck + SHIVER * _shiver * jit
		turret.rotation.y += YAW_SHIVER * _shiver * (sin(_clock * 73.0 + 0.7) * 0.7 + sin(_clock * 39.0) * 0.3)




func _turn_wheels() -> void :
	var yaw: = v._mg_yaw
	var pitch: = v._mg_pitch
	if is_inf(_last_yaw):
		_last_yaw = yaw
		_last_pitch = pitch
	var dy: = wrapf(yaw - _last_yaw, - PI, PI)
	var dp: = pitch - _last_pitch
	_last_yaw = yaw
	_last_pitch = pitch

	if absf(dy) < 1e-06 and absf(dp) < 1e-06:
		return
	_near_turn = wrapf(_near_turn + dy * WHEEL_TRAVERSE, - TAU * 4.0, TAU * 4.0)
	_far_turn = wrapf(_far_turn + dp * WHEEL_ELEVATE, - TAU * 4.0, TAU * 4.0)
	wheel_turned = maxf(wheel_turned, absf(dy * WHEEL_TRAVERSE) + absf(dp * WHEEL_ELEVATE))
	if _wheel_near != null:
		_wheel_near.transform = _near_rest * Transform3D(Basis(Vector3.RIGHT, _near_turn), Vector3.ZERO)
	if _wheel_far != null:
		_wheel_far.transform = _far_rest * Transform3D(Basis(Vector3.RIGHT, _far_turn), Vector3.ZERO)




func _build_gunner() -> void :
	var g = v.game
	if seat == null or not (g is Game) or g._model == null or g._anims == null:
		return
	var man: = Soldier.new()
	man.name = "MountedGunner"
	seat.add_child(man)


	var f: = Game.faction_of(v.team)
	man.look = Faction.look_for_name(f, String(v.name))
	man.setup(g.model_for(v.team, man.look), g.anims_for(v.team, man.look), v.team, g, 
		SoldierClass.make(SoldierClass.Kind.LMG))
	man.position = GUNNER_AT
	man.carrier = v
	man.on_hull = true
	man.collision_layer = 0
	man.collision_mask = 0
	for shape in man.find_children("*", "CollisionShape3D", true, false):
		(shape as CollisionShape3D).disabled = true
	man.set_weapon_hidden(true)
	man.stop_aiming()
	gunner = man


	_push_gunner.call_deferred()




func _push_gunner() -> void :
	if gunner == null or not is_instance_valid(gunner) or gunner._pose == null:
		return
	if gunner.visible == v.dead:
		gunner.visible = not v.dead
	if v.dead:
		return
	var pose: = gunner._pose
	var skel: = pose.get_skeleton()
	if skel == null:
		return
	gunner.desired_facing = - turret.global_basis.z
	var inv: = skel.global_transform.affine_inverse()
	var hl: = seat.global_transform * GRIP_L
	var hr: = grip.global_position if grip != null else seat.global_transform * Vector3(0.1, 0.1, -0.4)
	pose.gun_w = 1.0
	pose.gun_stand = false
	pose.gun_grips = [inv * hl, inv * hr]
	pose.gun_mid = inv * gun.global_position
	var look_from: = eye.global_position if eye != null else gun.global_position
	pose.gun_look = inv * (look_from + bore() * 14.0)
	pose.gun_shake = clampf(_shiver * 0.8, 0.0, 1.0)



func hull_dead() -> void :
	firing = false
	_hold = 0.0
	if gunner != null and is_instance_valid(gunner):
		gunner.visible = false
	if fire != null and is_instance_valid(fire):
		fire.burst_end()






func owns(from: Vector3) -> bool:
	var r: = 1.0 + absf(v._speed) * 0.15
	return muzzle_mid().distance_squared_to(from) < r * r




static func fires_at(from: Vector3) -> bool:
	if _live.is_empty():
		return false
	var hit: = false
	var i: = _live.size() - 1
	while i >= 0:
		var m = _live[i].get_ref()
		if m == null or not is_instance_valid(m.v) or not is_instance_valid(m.gun):
			_live.remove_at(i)
		elif not hit and m.gun.is_inside_tree() and m.owns(from):
			hit = true


			m.v._mg_flash = maxf(m.v._mg_flash, 1.0)
		i -= 1
	if hit:
		claimed += 1
	return hit
