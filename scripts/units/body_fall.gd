class_name BodyFall
extends RefCounted



























































const BODY_RIG: = preload("res://scripts/units/body_rig.gd")

enum Phase{NONE, CAPTURE, FALL, LIE}

enum Act{KNEES, COLLAPSE, THROW}

enum Zone{NONE, HEAD, NECK, CHEST, BELLY, PELVIS, ARM_L, ARM_R, LEG_L, LEG_R, FRAG}
const ZONE_NAMES: Array[String] = ["none", "head", "neck", "chest", "belly", "pelvis", 
	"arm_l", "arm_r", "leg_l", "leg_r", "frag"]








static var frag_fall_on: = not UserArgs.args.has("--oldfragfall")
const FRAG_LIE_IN: = 6.0
const FRAG_PUSH: = 1.4

enum Wall{NONE, SLUMP, OVER, TRENCH, BRACE}
const WALL_NAMES: Array[String] = ["none", "slump", "over", "trench", "brace"]

static var enabled: = not UserArgs.args.has("--nobodyrig")
static var log_on: = UserArgs.args.has("--bodyriglog")
static var no_reach: = UserArgs.args.has("--noreachwound")

static var diag_limp: = UserArgs.args.has("--bodyriglimp")

static var cap: = _arg_int("--bodyrigs=", BodyRig.MAX_RIGS)

static var bring_on: = not UserArgs.args.has("--nobringcapsule")
static var stats: = {"claims": 0, "refused": 0, "offscreen": 0, "no_rig": 0, 
	"settled": 0, "timeouts": 0, "aborted": 0, "lies": 0, "released": 0, "brought": 0, 
	"throws": 0, "rethrows": 0, "throw_lies": 0, "throw_rises": 0, "handed_back": 0, 
	"unsunk": 0, "gave_way": 0}


static var _active: Array = []





const GRAVITY_SCALE: = 0.62
const MAX_FALL: = 4.0


const UP_CHEST: = 0.55
const UP_MORE: = 2.0
const MIN_FALL: = 0.6
const SETTLE_V: = 0.12
const SETTLE_W: = 0.7
const SETTLE_HOLD: = 0.3



const LEASH_SOFT: = 1.0
const LEASH: = 1.6
const LEASH_PULL: = 6.0




const LEASH_DOWN: = 0.25

const DAMP_AFTER: = 0.3
const DAMP_DOWN: = Vector2(6.0, 2.5)

const CAPTURE_WAIT: = 8











const CLAIM_V: = 9.0
static var claim_pop_on: = not UserArgs.args.has("--oldclaimpop")






const WORLD_G: = 18.0
const THROW_MAX: = 7.5


const EDGE_HIPS: = 2.4

const EDGE_LEAD: = 2.5
var _edge: = false


const THROW_RIFLE_K: = 0.4
var _rifle_held: = false



var scoot_hold: = false
const ROLL_FRICTION: = 0.4
const BODY_FRICTION: = 0.85
const FLAIL_FOR: = 0.55
const FLAIL_K: = Vector4(0.42, 0.22, 0.3, 0.2)

const FLAIL_SWING: = deg_to_rad(55.0)
const FLAIL_HZ: = 2.6


const CALM_V: = 0.35
const CALM_W: = 1.6





const THROW_PULL: = 8.0
const THROW_LEASH: = 1.3

const CASUALTY_LEAD: = 1.0



const UNSINK: Array[int] = [BodyRig.HEAD, BodyRig.CHEST, BodyRig.PELVIS]



const UNSINK_ENDS: Array[int] = [BodyRig.FARM_L, BodyRig.FOOT_R, BodyRig.FARM_R, BodyRig.FOOT_L]
const UNSINK_EVERY: = 1





















static var sink_fix_on: = not UserArgs.args.has("--oldrigsink")
const UNSINK_OUT: = 0.25

var man: Soldier = null
var phase: = Phase.NONE



var awake: = true
var rig: BodyRig = null


var full: = false
var act: = Act.KNEES
var zone: = Zone.NONE
var wall: = Wall.NONE

var hit_body: = -1
var wound: = Vector3.ZERO
var round_at: = Vector3.INF
var round_dir: = Vector3.ZERO
var seed: = 0
var rng: = RandomNumberGenerator.new()

var t: = 0.0
var _wait: = 0
var _caps: = 0
var _cap_a: Array[Transform3D] = []
var _cap_ta: = 0.0
var _cap_dt: = 0.033


var _hand_bone: = -1
var _rifle_rel: = Transform3D.IDENTITY
var _has_rifle: = false
var _rifle_world_b: = Transform3D.IDENTITY


var _locals: Array[Transform3D] = []
var _parent: = PackedInt32Array()
var _body_of: = PackedInt32Array()
var _glob: Array[Transform3D] = []


var _rel0: Array[Quaternion] = []
var _want: Array[Quaternion] = []
var _k: = PackedFloat32Array()
var _pin_k: = PackedFloat32Array()
var _pin_to: Array[Transform3D] = []
var _still: = 0.0
var _ev_due: = false
var _puppet_due: = false
var _puppet_t: = 0.0

var _legs_t: = 0.8
var _buckle_t: = 0.15


enum Way{KNEEL, BUCKLE, SIT}
var _way: = Way.KNEEL
var _collapse_knee: = 140.0
var _collapse_hip: = 70.0

var _topple: = Vector3.FORWARD

var _runner: = false
var _over_dir: = Vector3.FORWARD
var _push_t: = 0.5
var _pushed: = false
var _reach_arm: = -1
var _reach_at: = 0.25
var _reach_len: = 2.0
var _catch: = 0.0
var _catch_t: = 0.0
var _back: = Vector3.BACK
var _face_dir: = Vector3.FORWARD
var _ground: = 0.0
var _flex0: = PackedFloat32Array()

var _down_t: = 0.0
var _damped: = false

var lie: Lie = null


var _lie_at_y: = 0.0
var _lie_held: = 0.0

const LIE_HOLD_MAX: = 1.6
var lie_w: = 0.0
var _lie_fade: = 0.0
var _lie_fade_t: = 0.0

var lie_in: = 0.0



var thrown: = false
var _thr_vel: = Vector3.ZERO
var _thr_spin: = Vector3.ZERO
var _thr_flail: = 0.0
var _thr_g: = 26.0
var _thr_phase: = 0.0
var _thr_hz: = FLAIL_HZ

var _slick: = false

var _since_flight: = 0.0


var _cap_last: = Vector3.INF






class Lie extends RefCounted:
	var rel: Array[Transform3D] = []
	var parent: = PackedInt32Array()
	var _glob: Array[Transform3D] = []





	var _local: Array[Transform3D] = []
	var _for: = Transform3D()
	var _worked: = false


	var rifle: = Transform3D.IDENTITY
	var has_rifle: = false


	func place_rifle(node: Node3D, man_g: Transform3D, w: float) -> void :
		if not has_rifle or node == null or w <= 0.002:
			return
		var at: = man_g * rifle
		node.global_transform = at if w >= 0.999\
		else node.global_transform.interpolate_with(at, w)

	func apply(skel: Skeleton3D, man_g: Transform3D, w: float) -> void :
		var n: = rel.size()
		if n == 0 or n != skel.get_bone_count() or w <= 0.002:
			return
		var inv: = skel.global_transform.affine_inverse() * man_g
		if not _worked or not _near(inv, _for):
			_work(inv, n)
		if w >= 0.999:
			for b in n:
				skel.set_bone_pose(b, _local[b])
		else:
			for b in n:
				skel.set_bone_pose(b, skel.get_bone_pose(b).interpolate_with(_local[b], w))

	func _work(inv: Transform3D, n: int) -> void :
		_glob.resize(n)
		_local.resize(n)
		for b in n:
			var g: Transform3D = inv * rel[b]
			g.basis = g.basis.orthonormalized()
			_glob[b] = g
			var p: = parent[b]
			_local[b] = g if p < 0 else _glob[p].affine_inverse() * g
		_for = inv
		_worked = true



	func forget() -> void :
		_worked = false



	static func _near(a: Transform3D, b: Transform3D) -> bool:
		return a.origin.distance_squared_to(b.origin) < 1e-06\
		and a.basis.x.distance_squared_to(b.basis.x) < 1e-08\
		and a.basis.y.distance_squared_to(b.basis.y) < 1e-08\
		and a.basis.z.distance_squared_to(b.basis.z) < 1e-08


static func _arg_int(prefix: String, fallback: int) -> int:
	for a in UserArgs.args:
		if String(a).begins_with(prefix):
			return maxi(0, int(String(a).substr(prefix.length())))
	return fallback


static func _say(s: Soldier, msg: String) -> void :
	if log_on:
		print("[bodyrig] %s %s" % [s.name if s != null else "?", msg])







static func eligible(s: Soldier) -> bool:
	if not enabled or s == null or s.dead or s.downed:
		return false
	if s.on_hull or s.ladder != Soldier.Ladder.NONE or s.drown_t >= 0.0:
		return false
	if s.blast_state != Soldier.Blast.NONE:
		return false
	if s.below:
		return false
	if s.skeleton() == null or s._pose == null:
		return false
	return true




static func start(s: Soldier, ok: bool) -> void :


	if s != null:
		_for(s).zone = Zone.FRAG if s.frag_down and frag_fall_on else Zone.NONE
	if not ok or s == null:
		return

	if s.shot_fall == Soldier.ShotFall.NONE or s.blast_state != Soldier.Blast.NONE:
		return
	var f: = _for(s)
	f._begin()

	if not s.net_puppet:
		f._ev_due = true







static func start_puppet(s: Soldier, zone_i: int, body_i: int, at_local: Vector3, 
		dir: Vector3, seed_i: int) -> void :
	if not enabled or s == null:
		return
	if s.on_hull or s.below or s.drown_t >= 0.0 or s.blast_state != Soldier.Blast.NONE:
		return
	var f: = _for(s)
	f.zone = zone_i as Zone
	f.hit_body = body_i
	f.wound = at_local
	f.round_dir = dir
	f.seed = seed_i
	f.rng.seed = seed_i


	f._puppet_due = true
	f._puppet_t = 0.0
	f.awake = true
	if f.phase != Phase.CAPTURE and f.phase != Phase.FALL\
	and s.shot_fall != Soldier.ShotFall.NONE:
		f._begin()








static func throw_ok(s: Soldier, off_hull: = false) -> bool:
	if not enabled or s == null or s.below:
		return false
	if (s.on_hull and not off_hull) or s.ladder != Soldier.Ladder.NONE or s.drown_t >= 0.0:
		return false
	if s.rag_hold != Soldier.RagHold.NONE or s.being_dragged or s.on_stretcher != null:
		return false
	if not s._anim_on or s.skeleton() == null or s._pose == null:
		return false
	return true








static func throw(s: Soldier, vel: Vector3, spin: Vector3, flail: float, g: float, 
		off_hull: = false) -> bool:
	if not throw_ok(s, off_hull):
		return false
	var f: = _for(s)
	f._thr_vel = vel
	f._thr_spin = spin
	f._thr_flail = clampf(flail, 0.0, 1.0)
	f._thr_g = g


	if f.phase == Phase.FALL and f.rig != null:
		f._rethrow()
		return true
	var was: = f.phase
	f.thrown = true
	f.act = Act.THROW
	if was != Phase.CAPTURE:
		f._begin()
	if f.phase != Phase.CAPTURE:
		f.thrown = false
		f.act = Act.KNEES



		if f.lie != null and Soldier.rig_limp_on:
			f._drop_lie()
		return false
	TickCrew.stat(stats, "throws")
	return true





static func throw_puppet(s: Soldier, vel: Vector3, spin: Vector3, flail: float, 
		g: float) -> void :
	if s == null or not is_instance_valid(s):
		return



	throw(s, vel, spin, flail, g, true)


static func _for(s: Soldier) -> BodyFall:
	if s.body_fall == null:
		var f: = BodyFall.new()
		f.man = s
		s.body_fall = f
	return s.body_fall









static func adopt_lie(s: Soldier, made: Lie) -> bool:
	if s == null or not is_instance_valid(s) or s._pose == null or made == null or made.rel.is_empty():
		return false
	var f: = _for(s)
	if f.phase != Phase.NONE or f.lie != null:
		return false
	f.rig = null
	f.lie = made
	f.phase = Phase.LIE
	f.thrown = false
	f._lie_at_y = s.global_position.y
	f._lie_held = 0.0
	f.lie_w = 1.0
	f.lie_in = 1.0
	f._lie_fade = 0.0
	s._pose.body = f
	s._pose.lie_clip = made
	s._pose.lie_man = s
	s._pose.lie_w = 1.0
	s._pose.lie_in = 1.0
	TickCrew.stat(stats, "adopted")
	return true


func _begin() -> void :
	if phase == Phase.CAPTURE or phase == Phase.FALL:
		return
	awake = true



	if not thrown:
		_drop_lie()
	_puppet_due = false
	if not man._anim_on or man._pose == null:
		TickCrew.stat(stats, "offscreen")
		TickCrew.stat(stats, "no_rig")
		_say(man, "off screen: the drop")
		return
	var lim: = cap
	var g = man.game
	var q = g.get("quality") if g != null else null
	if q != null and q.has_method("body_rigs"):
		lim = mini(lim, int(q.body_rigs()))
	while _active.size() >= lim:
		if not _give_way(man):
			TickCrew.stat(stats, "refused")
			TickCrew.stat(stats, "no_rig")
			_say(man, "past the cap (%d): the drop" % lim)
			return
	if seed == 0:
		seed = (hash(String(man.name)) ^ (man.down_count * 7919) ^ 24301) & 2147483647
		rng.seed = seed
	phase = Phase.CAPTURE
	_caps = 0
	_wait = 0
	_active.append(self)
	man._pose.body = self
	_say(man, "capture")











static func _give_way(to: Soldier) -> bool:
	var best: BodyFall = null
	var best_m: = INF
	var best_v: = Vector2.ZERO
	for o in _active:
		var f: = o as BodyFall
		if f == null or not f._can_give():
			continue
		var mv: = f.rig.motion()
		var m: = mv.x / SETTLE_V + mv.y / SETTLE_W
		if m < best_m:
			best_m = m
			best = f
			best_v = mv
	if best == null:



		if TumbleLand.enabled:
			for o in _active:
				var f: = o as BodyFall
				if f != null and f._can_give_unseen():
					TickCrew.stat(stats, "gave_way")
					TickCrew.stat(stats, "gave_unseen")
					f._settle("gave its rig to %s, off the screen" % [to.name if to != null else "?"])
					return true
		return false
	TickCrew.stat(stats, "gave_way")
	best._settle("gave its rig to %s, moving %.2f m/s %.1f rad/s" % [
		to.name if to != null else "?", best_v.x, best_v.y])
	return true




func _can_give_unseen() -> bool:
	if phase != Phase.FALL or rig == null or rig.freed or not is_instance_valid(man):
		return false
	if man._anim_on or not (man.downed or man.dead):
		return false
	if man.shot_fall != Soldier.ShotFall.NONE or man.on_hull or _led() or _taken():
		return false
	return man.blast_state != Soldier.Blast.FLIGHT and man.blast_state != Soldier.Blast.ROLL









func _can_give() -> bool:
	if phase != Phase.FALL or rig == null or rig.freed or not is_instance_valid(man):
		return false
	if not (man.downed or man.dead):
		return false
	if t < MIN_FALL or _down_t <= DAMP_AFTER:
		return false
	if man.shot_fall != Soldier.ShotFall.NONE or man.on_hull or _led() or _taken():
		return false
	if _edge and not thrown and t < EDGE_LEAD:
		return false
	if man.blast_state == Soldier.Blast.FLIGHT or man.blast_state == Soldier.Blast.ROLL:
		return false
	var mv: = rig.motion()
	return mv.x < CALM_V and mv.y < CALM_W





static func round_into(s: Soldier, at: Vector3, dir: Vector3) -> void :
	if not enabled or s == null or s.body_fall == null:
		return
	var f: BodyFall = s.body_fall


	if f.phase != Phase.CAPTURE and not f._ev_due:
		return
	f.round_at = at
	f.round_dir = dir.normalized() if dir.length_squared() > 1e-08 else Vector3.ZERO
	f._find_zone()




func _find_zone() -> void :
	var skel: = man.skeleton()
	if skel == null or round_at == Vector3.INF:
		return
	var d: = BodyRig.def_for(skel, skel.global_transform.basis.get_scale().x)
	if d == null or not d.ok:
		return
	var fr: Array[Transform3D] = []
	BodyRig.frames_of(skel, d, fr)
	var best: = -1
	var best_d: = INF
	for i in BodyRig.N:
		var sx: Transform3D = fr[i] * d.shape_xf[i]
		var half: = maxf(0.0, _half_len(d, i))
		var a: Vector3 = sx.origin - sx.basis.y.normalized() * half
		var b: Vector3 = sx.origin + sx.basis.y.normalized() * half
		var cp: = Geometry3D.get_closest_point_to_segment(round_at, a, b)
		var dd: = round_at.distance_to(cp) - d.radius[i]
		if dd < best_d:
			best_d = dd
			best = i
	if best < 0:
		return
	hit_body = best
	wound = fr[best].affine_inverse() * round_at
	match best:
		BodyRig.HEAD:


			var up: = (d.rest[BodyRig.HEAD].basis.inverse() * Vector3.UP).normalized()
			zone = Zone.NECK if wound.dot(up) < 0.07 else Zone.HEAD
		BodyRig.CHEST:
			zone = Zone.CHEST
		BodyRig.BELLY:
			zone = Zone.BELLY
		BodyRig.PELVIS:
			zone = Zone.PELVIS
		BodyRig.UARM_L, BodyRig.FARM_L:
			zone = Zone.ARM_L
		BodyRig.UARM_R, BodyRig.FARM_R:
			zone = Zone.ARM_R
		BodyRig.THIGH_L, BodyRig.SHIN_L, BodyRig.FOOT_L:
			zone = Zone.LEG_L
		_:
			zone = Zone.LEG_R
	_say(man, "round into the %s (body %d)" % [ZONE_NAMES[zone], best])


static func _half_len(d: BodyRig.Def, i: int) -> float:

	var data = PhysicsServer3D.shape_get_data(d.shape[i])
	if typeof(data) != TYPE_DICTIONARY:
		return 0.0
	return float(data.get("height", 0.0)) * 0.5 - float(data.get("radius", 0.0))




func capturing() -> bool:
	return phase == Phase.CAPTURE


func posing() -> bool:
	return phase == Phase.FALL and rig != null



func capture(pose: SoldierPose, skel: Skeleton3D) -> void :
	if phase != Phase.CAPTURE:
		return
	var d: = BodyRig.def_for(skel, skel.global_transform.basis.get_scale().x)
	if d == null or not d.ok:
		_abort("no table for his skeleton")
		return
	var fr: Array[Transform3D] = []
	BodyRig.frames_of(skel, d, fr)


	if _caps == 0 and act != Act.THROW:
		_cap_a = fr
		_cap_ta = pose._t
		_caps = 1
		return
	var dt: = pose._t - _cap_ta
	if act == Act.THROW:
		_cap_a = fr
		dt = 1.0 / 60.0
	elif dt < 0.004:
		return


	elif claim_pop_on and _caps == 1 and (fr[BodyRig.PELVIS].origin\
	- _cap_a[BodyRig.PELVIS].origin).length() > CLAIM_V * dt:
		_say(man, "the copies %.2f m apart in %.0f ms: a pop in the drawing, taken again" % [
			(fr[BodyRig.PELVIS].origin - _cap_a[BodyRig.PELVIS].origin).length(), dt * 1000.0])
		_cap_a = fr
		_cap_ta = pose._t
		_caps = 2
		return

	var n: = skel.get_bone_count()
	_locals.resize(n)
	_parent.resize(n)
	_body_of.resize(n)
	_body_of.fill(-1)
	_glob.resize(n)
	for b in n:
		_locals[b] = skel.get_bone_pose(b)
		_parent[b] = skel.get_bone_parent(b)
	for i in BodyRig.N:
		_body_of[d.bone[i]] = i

	_hand_bone = pose._hand[SoldierPose.RIGHT] if pose._hand.size() > 1 else -1
	_rifle_rel = Transform3D.IDENTITY
	_has_rifle = pose.rifle_node != null and _hand_bone >= 0 and pose.rifle_node.visible
	if _has_rifle:
		var hand_w: = skel.global_transform * skel.get_bone_global_pose(_hand_bone)
		_rifle_rel = hand_w.affine_inverse() * pose.rifle_node.global_transform
		_rifle_world_b = pose.rifle_node.global_transform
	_cap_dt = dt
	_claim(d, _cap_a, fr, dt)




func _capture_tick() -> void :
	_wait += 1
	if _taken():
		_abort("taken before the claim")
		return
	if _wait > CAPTURE_WAIT or not man._anim_on:
		TickCrew.stat(stats, "offscreen")
		TickCrew.stat(stats, "no_rig")
		_abort("no drawn frames: the drop")


func _claim(d: BodyRig.Def, a: Array[Transform3D], b: Array[Transform3D], dt: float) -> void :
	var r: = BodyRig.take(d, BodyRig.MAX_RIGS + 4)
	if r == null and _give_way(man):
		r = BodyRig.take(d, BodyRig.MAX_RIGS + 4)
	if r == null:
		TickCrew.stat(stats, "refused")
		TickCrew.stat(stats, "no_rig")
		_abort("the pool is out: the drop")
		return
	var lin: = PackedVector3Array()
	var ang: = PackedVector3Array()
	lin.resize(BodyRig.N)
	ang.resize(BodyRig.N)
	for i in BodyRig.N:
		if act == Act.THROW:


			lin[i] = _thr_vel + _thr_spin.cross(b[i].origin - b[BodyRig.PELVIS].origin)
			ang[i] = _thr_spin
			continue
		var v: Vector3 = (b[i].origin - a[i].origin) / dt
		lin[i] = v.limit_length(CLAIM_V)
		var q: Quaternion = (b[i].basis * a[i].basis.inverse()).orthonormalized()\
		.get_rotation_quaternion()
		if q.w < 0.0:
			q = - q
		ang[i] = (q.get_axis() * q.get_angle() / dt).limit_length(12.0)\
		if q.w < 0.99999 else Vector3.ZERO
	r.claim(man.get_world_3d().space, b, lin, ang)

	var gs: = _thr_g / WORLD_G if act == Act.THROW else GRAVITY_SCALE
	for i in BodyRig.N:
		PhysicsServer3D.body_set_param(r.body[i], PhysicsServer3D.BODY_PARAM_GRAVITY_SCALE, gs)
		PhysicsServer3D.body_set_param(r.body[i], PhysicsServer3D.BODY_PARAM_FRICTION, 
			BODY_FRICTION)
	_slick = false
	rig = r
	if act == Act.THROW:

		if lie != null:
			_forget_lie()

		man._hold_pivot_for_rig()
	_rifle_held = false
	scoot_hold = false
	if _has_rifle and act == Act.THROW and Soldier.rifle_fetch_on:



		_rifle_held = true
	elif _has_rifle:
		var hand_b: = BodyRig.FARM_R
		var rifle_w: = _rifle_world_b
		r.drop_prop(man.get_world_3d().space, rifle_w, lin[hand_b] * 0.9 + Vector3.UP * 0.4, 
			ang[hand_b] * 0.5 + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.5, 0.5), 
				rng.randf_range(-1, 1)) * 1.5)



		if Soldier.SCOOT_BODY.holds(man):
			r.pin_prop(rifle_w * man._pose.grip_r)
			scoot_hold = true
	phase = Phase.FALL
	t = 0.0
	_still = 0.0
	TickCrew.stat(stats, "claims")
	var musc: = 0
	for f in _active:
		if f != self and (f as BodyFall).full:
			musc += 1
	full = musc < BodyRig.MAX_MUSCLED
	man.rig_posed = true
	_ground = man.global_position.y

	_rel0.resize(BodyRig.N)
	_want.resize(BodyRig.N)
	_k.resize(BodyRig.N)
	_k.fill(0.0)
	_pin_k.resize(BodyRig.N)
	_pin_k.fill(0.0)
	_pin_to.resize(BodyRig.N)
	_flex0.resize(BodyRig.N)
	for c in BodyRig.N:
		var p: = BodyRig.PARENT[c]
		var qc: = b[c].basis.get_rotation_quaternion()
		if p < 0:
			_rel0[c] = qc
		else:
			_rel0[c] = (b[p].basis.get_rotation_quaternion().inverse() * qc).normalized()
		_want[c] = _rel0[c]
		_pin_to[c] = b[c]
		_flex0[c] = _hinge_angle(c, b)
	if act == Act.KNEES and (zone == Zone.HEAD or zone == Zone.NECK\
	or (zone == Zone.FRAG and frag_fall_on)):
		act = Act.COLLAPSE



	if act == Act.KNEES and man._edge_fall:
		act = Act.COLLAPSE
	if act == Act.THROW:
		_deal_throw()
		_say(man, "thrown (%s, %.1f m/s, spin %.1f rad/s, g %.0f, fights %.1f)" % [
			"full" if full else "fall", _thr_vel.length(), _thr_spin.length(), _thr_g, 
			_thr_flail])
		return
	_deal(b)
	_say(man, "claimed (%s, %s, wall %s, %s tier, %.0f ms between the copies, %.1f m/s)" % [
		"collapse" if act == Act.COLLAPSE else "knees", ZONE_NAMES[zone], 
		WALL_NAMES[wall], "full" if full else "fall", dt * 1000.0, 
		lin[BodyRig.PELVIS].length()])




func _hinge_angle(c: int, fr: Array[Transform3D]) -> float:
	if BodyRig.PARENT[c] < 0 or rig.def.kind[c] != BodyRig.HINGE:
		return 0.0
	var p: = BodyRig.PARENT[c]
	var wa: Basis = fr[p].basis * rig.ja[c].basis
	var wb: Basis = fr[c].basis * rig.jb[c].basis
	var q: = (wa.inverse() * wb).orthonormalized().get_rotation_quaternion()
	var tw: = Quaternion(0.0, 0.0, q.z, q.w).normalized()
	return - wrapf(2.0 * atan2(tw.z, tw.w), - PI, PI)




func _flex_axis(c: int) -> Vector3:
	return - (rig.ja[c].basis.z).normalized()







func _deal(b: Array[Transform3D]) -> void :
	var run_v: = (b[BodyRig.PELVIS].origin - _cap_a[BodyRig.PELVIS].origin)
	run_v.y = 0.0
	_runner = run_v.length() / maxf(_cap_dt, 0.004) >= 2.0
	_buckle_t = rng.randf_range(0.08, 0.2) if not _runner else 0.0
	_legs_t = rng.randf_range(0.35, 0.75) if not _runner else rng.randf_range(0.12, 0.25)
	_collapse_knee = rng.randf_range(125.0, 150.0)
	_collapse_hip = rng.randf_range(20.0, 45.0)
	var way_roll: = rng.randf()
	_way = Way.KNEEL if way_roll < 0.45 else (Way.BUCKLE if way_roll < 0.8 else Way.SIT)
	if _way == Way.BUCKLE:
		_legs_t = rng.randf_range(0.12, 0.3)
	_push_t = rng.randf_range(0.25, 0.55)
	_reach_at = rng.randf_range(0.1, 0.4)
	_reach_len = rng.randf_range(1.0, 3.0)
	_pushed = false
	_catch = 0.0
	_catch_t = 0.0
	_down_t = 0.0
	_damped = false


	var back: = Vector3(round_dir.x, 0.0, round_dir.z)
	if back.length_squared() < 0.01 and man.hit_from != Vector3.INF:
		back = man.global_position - man.hit_from
		back.y = 0.0
	if back.length_squared() < 0.01:
		back = man.global_transform.basis.z
		back.y = 0.0
	_back = back.normalized() if back.length_squared() > 0.0001 else Vector3.BACK
	var face: = - man.global_transform.basis.z
	face.y = 0.0
	face = face.normalized() if face.length_squared() > 0.0001 else Vector3.FORWARD
	_face_dir = face


	var run: = Vector3(b[BodyRig.PELVIS].origin.x, 0.0, b[BodyRig.PELVIS].origin.z)\
	- Vector3(_cap_a[BodyRig.PELVIS].origin.x, 0.0, _cap_a[BodyRig.PELVIS].origin.z)
	var roll: = rng.randf()
	var side: = face.cross(Vector3.UP).normalized()
	if zone == Zone.ARM_R or zone == Zone.LEG_R:
		side = - side
	if roll < 0.62:
		_over_dir = face
	elif roll < 0.88:
		_over_dir = (face * 0.4 + side).normalized()
	else:
		_over_dir = - face
	if run.length() > 0.02:
		_over_dir = (run.normalized() * 2.0 + _over_dir).normalized()



	var carry: Vector3 = man._shot_fall_dir
	carry.y = 0.0
	if carry.length_squared() > 0.01 and man.shot_fall != Soldier.ShotFall.NONE:
		_over_dir = carry.normalized()



	var turn: = rng.randf_range(-0.9, 0.9)
	if man._edge_fall:
		turn *= 0.3
	_topple = _over_dir.rotated(Vector3.UP, turn)
	wall = _look_behind(b, face)




	if man._edge_fall and wall == Wall.TRENCH:
		wall = Wall.NONE

	_edge = man._edge_fall


	_reach_arm = -1
	if full and act == Act.KNEES and not no_reach and wall != Wall.OVER\
	and wall != Wall.TRENCH:
		match zone:
			Zone.ARM_L:
				_reach_arm = BodyRig.UARM_R
			Zone.ARM_R:
				_reach_arm = BodyRig.UARM_L
			Zone.LEG_L:
				_reach_arm = BodyRig.UARM_L
			Zone.LEG_R:
				_reach_arm = BodyRig.UARM_R
			Zone.CHEST, Zone.BELLY, Zone.PELVIS:
				var l_d: = b[BodyRig.UARM_L].origin.distance_to(b[hit_body] * wound)
				var r_d: = b[BodyRig.UARM_R].origin.distance_to(b[hit_body] * wound)
				_reach_arm = BodyRig.UARM_L if l_d < r_d else BodyRig.UARM_R





func _deal_throw() -> void :
	_runner = false
	_pushed = true
	_reach_arm = -1
	_catch = 0.0
	_catch_t = 0.0
	_down_t = 0.0
	_damped = false
	wall = Wall.NONE
	var flat: = Vector3(_thr_vel.x, 0.0, _thr_vel.z)
	_over_dir = flat.normalized() if flat.length_squared() > 0.01 else Vector3.FORWARD
	_back = - _over_dir
	_thr_phase = rng.randf() * TAU
	_thr_hz = FLAIL_HZ * rng.randf_range(0.8, 1.25)
	_since_flight = 0.0
	_cap_last = Vector3.INF





func _rethrow() -> void :
	var was_throw: = act == Act.THROW
	thrown = true
	act = Act.THROW
	TickCrew.stat(stats, "rethrows")
	if not was_throw:
		_deal_throw()
	t = 0.0
	_still = 0.0
	_down_t = 0.0
	var c: Vector3 = rig.xf[BodyRig.PELVIS].origin
	for i in BodyRig.N:
		PhysicsServer3D.body_set_param(rig.body[i], PhysicsServer3D.BODY_PARAM_GRAVITY_SCALE, 
			_thr_g / WORLD_G)
		if _damped:
			PhysicsServer3D.body_set_param(rig.body[i], 
				PhysicsServer3D.BODY_PARAM_ANGULAR_DAMP, 1.2)
			PhysicsServer3D.body_set_param(rig.body[i], 
				PhysicsServer3D.BODY_PARAM_LINEAR_DAMP, 0.05)
		var st: PhysicsDirectBodyState3D = rig._state[i]
		if st != null:
			st.linear_velocity += _thr_vel + _thr_spin.cross(rig.xf[i].origin - c)
			st.angular_velocity += _thr_spin
	_damped = false
	_say(man, "thrown again (%.1f m/s)" % _thr_vel.length())




func _look_behind(b: Array[Transform3D], face: Vector3) -> Wall:
	var w3: = man.get_world_3d()
	if w3 == null:
		return Wall.NONE
	var dss: = w3.direct_space_state
	var chest: Vector3 = b[BodyRig.CHEST].origin
	var hips: Vector3 = b[BodyRig.PELVIS].origin
	var q: = PhysicsRayQueryParameters3D.create(chest, chest + _back * 0.85, 
		Soldier.LAYER_WORLD)
	var hit: = dss.intersect_ray(q)
	if not hit.is_empty() and absf((hit.normal as Vector3).y) < 0.5:
		return Wall.SLUMP



	var low: = Vector3(hips.x, man.global_position.y + 0.55, hips.z)
	q = PhysicsRayQueryParameters3D.create(low, low + _back * 0.8, Soldier.LAYER_WORLD)
	hit = dss.intersect_ray(q)
	if not hit.is_empty() and absf((hit.normal as Vector3).y) < 0.5:
		return Wall.OVER

	var behind: = man.global_position + _back * 0.65 + Vector3.UP * 0.4
	q = PhysicsRayQueryParameters3D.create(behind, behind + Vector3.DOWN * 1.0, 
		Soldier.LAYER_WORLD)
	hit = dss.intersect_ray(q)
	if hit.is_empty() or (hit.position as Vector3).y < man.global_position.y - 0.5:
		return Wall.TRENCH
	q = PhysicsRayQueryParameters3D.create(chest, chest + _over_dir * 0.8, Soldier.LAYER_WORLD)
	hit = dss.intersect_ray(q)
	if not hit.is_empty() and absf((hit.normal as Vector3).y) < 0.5:
		return Wall.BRACE
	return Wall.NONE



func _behave(h: float) -> void :
	if act == Act.THROW:
		_behave_throw(h)
		return
	var fr: = rig.xf
	for c in BodyRig.N:
		_want[c] = _rel0[c]
		_pin_k[c] = 0.0
	if act == Act.COLLAPSE:



		var k: = 0.02 if t > 2.5 * h else 0.3
		_k.fill(k)




		if t < 0.2:
			for c in [BodyRig.SHIN_L, BodyRig.SHIN_R]:
				_k[c] = 1.0
				_want[c] = _flexed(c, deg_to_rad(_collapse_knee))
			for c in [BodyRig.THIGH_L, BodyRig.THIGH_R]:
				_k[c] = 0.7
				_want[c] = _bent(c, - _across(BodyRig.PELVIS), deg_to_rad(_collapse_hip))
			for c in [BodyRig.FOOT_L, BodyRig.FOOT_R]:
				_k[c] = 0.5
				_want[c] = _flexed(c, deg_to_rad(-15.0))
		if not _pushed:
			_pushed = true
			_shove(BodyRig.HEAD, round_dir * 0.35)

			if zone == Zone.FRAG:
				_shove(BodyRig.CHEST, _back * FRAG_PUSH)
				_shove(BodyRig.BELLY, _back * FRAG_PUSH * 0.6)
			_shove(BodyRig.PELVIS, Vector3.DOWN * 1.2)
			_shove(BodyRig.BELLY, Vector3.DOWN * 0.8)

			if man._edge_fall:
				_shove(BodyRig.PELVIS, man._shot_fall_dir * EDGE_HIPS)
				_shove(BodyRig.CHEST, man._shot_fall_dir * EDGE_HIPS * 0.6)



		var chest_up: float = rig.xf[BodyRig.CHEST].origin.y - _ground
		if t > 0.12 and t < 0.6 and chest_up > 0.45:
			_shove(BodyRig.CHEST, _topple * 7.0 * h)
			_shove(BodyRig.HEAD, _topple * 3.0 * h)
		elif t >= 0.6 and chest_up > 0.45:

			_shove(BodyRig.CHEST, _topple * 12.0 * h)
		return






	var t_b: = _buckle_t
	var t_k: = _buckle_t + _legs_t
	var lg: = smoothstep(t_b, t_k, t)
	var legs: = lerpf(0.8, 0.07, lg)
	var spine: = 0.12 if t < 0.1 else lerpf(0.45, 0.08, smoothstep(t_k - 0.1, t_k + 0.6, t))
	var neck: = 0.08 if t < 0.12 else lerpf(0.3, 0.05, smoothstep(t_k, t_k + 0.8, t))
	var arms: = lerpf(0.25, 0.05, smoothstep(0.0, t_k + 0.4, t))
	match wall:
		Wall.SLUMP:

			legs = lerpf(0.6, 0.05, smoothstep(0.0, 0.35, t))
			spine = lerpf(0.4, 0.12, smoothstep(0.0, 1.5, t))
			arms = 0.06
		Wall.OVER, Wall.TRENCH:

			legs = lerpf(0.35, 0.03, smoothstep(0.0, 0.5, t))
			spine = 0.04
			neck = 0.03
			arms = 0.04
	for c in [BodyRig.THIGH_L, BodyRig.SHIN_L, BodyRig.FOOT_L, 
			BodyRig.THIGH_R, BodyRig.SHIN_R, BodyRig.FOOT_R]:
		_k[c] = legs
	_k[BodyRig.BELLY] = spine
	_k[BodyRig.CHEST] = spine
	_k[BodyRig.HEAD] = neck
	for c in [BodyRig.UARM_L, BodyRig.FARM_L, BodyRig.UARM_R, BodyRig.FARM_R]:
		_k[c] = arms



	var sit: = wall == Wall.SLUMP or _way == Way.SIT
	if not _runner and _way != Way.BUCKLE:
		var knee_to: = deg_to_rad(95.0 if sit else 92.0)
		var hip_to: = deg_to_rad(75.0 if sit else 18.0)
		var ankle_to: = deg_to_rad(10.0 if sit else 42.0)
		for side in 2:
			var sh: = BodyRig.SHIN_L if side == 0 else BodyRig.SHIN_R
			var th: = BodyRig.THIGH_L if side == 0 else BodyRig.THIGH_R
			var ft: = BodyRig.FOOT_L if side == 0 else BodyRig.FOOT_R
			_want[sh] = _flexed(sh, lerpf(_flex0[sh], maxf(_flex0[sh], knee_to), lg))
			_want[th] = _bent(th, - _across(BodyRig.PELVIS), hip_to * lg)
			_want[ft] = _flexed(ft, lerpf(_flex0[ft], ankle_to, lg))
	if (wall == Wall.NONE or wall == Wall.BRACE) and not _runner and _way != Way.BUCKLE:

		var pin: = 0.5 * (1.0 - smoothstep(t_k - 0.15, t_k + 0.1, t))
		if pin > 0.01:
			var to: Transform3D = _pin_to[BodyRig.PELVIS]
			var feet: Vector3 = (fr[BodyRig.FOOT_L].origin + fr[BodyRig.FOOT_R].origin) * 0.5
			to.origin = Vector3(feet.x, to.origin.y, feet.z)
			_pin_k[BodyRig.PELVIS] = pin
			_pin_to[BodyRig.PELVIS] = to

		_want[BodyRig.BELLY] = _bent(BodyRig.BELLY, _across(BodyRig.PELVIS), 
			deg_to_rad(14.0) * smoothstep(0.0, 0.5, t))



	var push_at: = t_k if wall == Wall.NONE or wall == Wall.BRACE else 0.05
	if _runner:
		push_at = 1000000000.0
	if t >= push_at:
		var over: = _over_dir
		match wall:
			Wall.SLUMP:
				over = _back
			Wall.OVER, Wall.TRENCH:
				over = _back
		if _way == Way.SIT and wall == Wall.NONE:
			over = - _face_dir
		if not _pushed:
			_pushed = true
			var kick: = 0.6
			if wall == Wall.OVER or wall == Wall.TRENCH:
				kick = 1.2
			elif wall == Wall.SLUMP:
				kick = 0.45
			_shove(BodyRig.CHEST, over * kick)

			if man._edge_fall:
				_shove(BodyRig.PELVIS, man._shot_fall_dir * EDGE_HIPS)
				_shove(BodyRig.CHEST, man._shot_fall_dir * EDGE_HIPS * 0.6)




		var chest_up: float = fr[BodyRig.CHEST].origin.y - _ground
		if chest_up > 0.35 and wall != Wall.SLUMP:
			var stuck: = t > push_at + 1.0
			_shove(BodyRig.CHEST, over * (14.0 if stuck else 8.0) * h)
			_shove(BodyRig.BELLY, over * 3.0 * h)
			if stuck:
				for c in BodyRig.N:
					_k[c] = minf(_k[c], 0.02)
					_pin_k[c] = 0.0

		for c in [BodyRig.THIGH_L, BodyRig.THIGH_R]:
			_k[c] = minf(_k[c], 0.04)
	_catch_tick(h)
	_reach_tick()



	var limp: = smoothstep(0.0, 0.45, _down_t)
	if limp > 0.0:
		for c in BodyRig.N:
			_k[c] *= 1.0 - limp
			_pin_k[c] *= 1.0 - limp







func _behave_throw(h: float) -> void :
	for c in BodyRig.N:
		_want[c] = _rel0[c]
		_pin_k[c] = 0.0
	_k.fill(0.02)
	var conscious: = not man.dead and _thr_flail > 0.0
	var env: = _thr_flail * (1.0 - smoothstep(FLAIL_FOR * 0.5, FLAIL_FOR, t))\
	if conscious else 0.0
	if env > 0.002:
		var cb: = rig.xf[BodyRig.CHEST].basis
		var left: = (cb * _across(BodyRig.CHEST)).normalized()
		var up: = (cb * rig.def.axis[BodyRig.CHEST]).normalized()
		var fwd: = (cb * rig.def.fwd[BodyRig.CHEST]).normalized()
		var s: = sin(TAU * _thr_hz * t + _thr_phase)
		for side in 2:
			var sgn: = 1.0 if side == 0 else -1.0
			var u: = BodyRig.UARM_L if side == 0 else BodyRig.UARM_R
			var f: = BodyRig.FARM_L if side == 0 else BodyRig.FARM_R

			var dir: = (left * sgn * 0.85 + up * 0.45\
			+ fwd * (s * sgn * sin(FLAIL_SWING))).normalized()
			_aim_limb(u, dir, FLAIL_K.x * env)
			_want[f] = _flexed(f, deg_to_rad(30.0 + 25.0 * (0.5 + 0.5 * s * sgn)))
			_k[f] = maxf(_k[f], FLAIL_K.x * env)

		for side in 2:
			var sgn: = 1.0 if side == 0 else -1.0
			var th: = BodyRig.THIGH_L if side == 0 else BodyRig.THIGH_R
			var sh: = BodyRig.SHIN_L if side == 0 else BodyRig.SHIN_R
			_want[th] = _bent(th, - _across(BodyRig.PELVIS), deg_to_rad(28.0 + 14.0 * s * sgn))
			_want[sh] = _flexed(sh, deg_to_rad(55.0 - 20.0 * s * sgn))
			_k[th] = maxf(_k[th], FLAIL_K.y * env)
			_k[sh] = maxf(_k[sh], FLAIL_K.y * env)
		_k[BodyRig.BELLY] = maxf(_k[BodyRig.BELLY], FLAIL_K.z * env)
		_k[BodyRig.CHEST] = maxf(_k[BodyRig.CHEST], FLAIL_K.z * env)
		_k[BodyRig.HEAD] = maxf(_k[BodyRig.HEAD], FLAIL_K.w * env)

	if conscious and not man.downed:
		_catch_tick(h)
	var limp: = smoothstep(0.0, 0.45, _down_t)
	if limp > 0.0:
		for c in BodyRig.N:
			_k[c] *= 1.0 - limp
			_pin_k[c] *= 1.0 - limp





func _led() -> bool:
	if not thrown or man == null:
		return false
	if man.blast_state == Soldier.Blast.FLIGHT:
		return true



	if man.blast_state == Soldier.Blast.NONE and (man.dead or man.downed):
		return _since_flight < CASUALTY_LEAD
	if man.blast_state != Soldier.Blast.ROLL:
		return false


	if man.net_puppet:
		return _since_flight < Soldier.ROLL_TIME.y + 0.3
	return not man._lie_on




func throw_calm() -> bool:
	if not thrown:
		return false
	if phase == Phase.LIE:
		return true
	if phase != Phase.FALL or rig == null or t < MIN_FALL:
		return false
	var mv: = rig.motion()
	return mv.x < CALM_V and mv.y < CALM_W



func lying() -> bool:
	return phase == Phase.LIE and lie != null





func lie_points() -> PackedVector3Array:
	var out: = PackedVector3Array()
	var skel: = man.skeleton() if man != null else null
	if skel == null:
		return out
	var n: = skel.get_bone_count()
	var bones: = PackedInt32Array()
	for p in Ragdoll.N:
		var b: = skel.find_bone(Ragdoll.AT_BONE[p])
		if b < 0:
			return out
		bones.append(b)
	if phase == Phase.LIE and lie != null and lie.rel.size() == n:
		var g: = man.global_transform
		for b in bones:
			out.append(g * lie.rel[b].origin)
	elif phase == Phase.FALL and rig != null and _locals.size() == n:
		_fk(skel.global_transform.affine_inverse(), 1.0, false)
		var sg: = skel.global_transform
		for b in bones:
			out.append(sg * _glob[b].origin)
	return out




func rifle_on_ground() -> Variant:
	if rig != null and _has_rifle and rig.prop_in:
		return rig.prop_rifle(1.0)
	if lie != null and lie.has_rifle and man != null:
		return man.global_transform * lie.rifle
	return null



func has_throw() -> bool:
	return thrown and (phase == Phase.CAPTURE or phase == Phase.FALL\
	or (phase == Phase.LIE and lie != null))




func release_for_rise() -> void :
	if phase == Phase.CAPTURE or phase == Phase.FALL:
		if rig != null:
			rig.release()
			rig = null
		_active.erase(self)
		phase = Phase.NONE
		if man != null and man.rig_posed:
			man.rig_done()
	_forget_lie()
	if phase == Phase.LIE:
		phase = Phase.NONE
	if man != null and man._pose != null and man._pose.body == self:
		man._pose.body = null
	thrown = false
	act = Act.KNEES
	TickCrew.stat(stats, "throw_rises")
	_say(man, "up off the throw")



func _shove(i: int, dv: Vector3) -> void :
	var st: PhysicsDirectBodyState3D = rig._state[i]
	if st == null or dv.length_squared() < 1e-06:
		return
	st.apply_central_impulse(dv / maxf(st.inverse_mass, 1e-06))



func _across(i: int) -> Vector3:
	return rig.def.across[i]




func _flexed(c: int, ang: float) -> Quaternion:
	var now: = _hinge_angle(c, rig.xf)
	var rel: = (rig.xf[BodyRig.PARENT[c]].basis.get_rotation_quaternion().inverse()
		* rig.xf[c].basis.get_rotation_quaternion()).normalized()
	return (Quaternion(_flex_axis(c), ang - now) * rel).normalized()




func _bent(c: int, axis: Vector3, ang: float) -> Quaternion:
	if absf(ang) < 0.0001:
		return _rel0[c]
	return (Quaternion(axis.normalized(), ang) * _rel0[c]).normalized()





func _catch_tick(h: float) -> void :
	if wall == Wall.OVER or wall == Wall.TRENCH or wall == Wall.SLUMP:
		return
	var st: PhysicsDirectBodyState3D = rig._state[BodyRig.CHEST]
	if st == null:
		return
	var chest: Vector3 = rig.xf[BodyRig.CHEST].origin
	var v: = st.linear_velocity
	var fall: = Vector3(v.x, 0.0, v.z)
	var fwd: = rig.xf[BodyRig.CHEST].basis * rig.def.fwd[BodyRig.CHEST]
	if fall.length() < 0.3:
		fall = Vector3(fwd.x, 0.0, fwd.z)
	if fall.length_squared() < 0.0001:
		return
	fall = fall.normalized()
	var backward: = fall.dot(Vector3(fwd.x, 0.0, fwd.z).normalized()) < -0.3
	if _catch <= 0.0:
		var low: = chest.y - _ground < 0.95 and v.y < -0.4
		if low and not backward and t > 0.15:
			_catch = 1.0
			_catch_t = 0.0
		return
	_catch_t += h
	var down_hand: = false
	for c in [BodyRig.FARM_L, BodyRig.FARM_R]:
		if rig.xf[c].origin.y - _ground < 0.2:
			down_hand = true
	if down_hand or _catch_t > 0.7:
		_catch = maxf(0.0, _catch - h / 0.3)
	var aim: = (fall * 0.75 + Vector3.DOWN * 0.66).normalized()
	for side in 2:
		var u: = BodyRig.UARM_L if side == 0 else BodyRig.UARM_R
		var f: = BodyRig.FARM_L if side == 0 else BodyRig.FARM_R
		if u == _reach_arm and t < _reach_at + _reach_len:
			continue
		var out: = rig.xf[BodyRig.CHEST].basis * (_across(BodyRig.CHEST) * (1.0 if side == 0 else -1.0))
		var dir: = (aim + out * 0.25).normalized()
		_aim_limb(u, dir, 0.85 * _catch)
		_want[f] = _flexed(f, deg_to_rad(15.0))
		_k[f] = maxf(_k[f], 0.7 * _catch)



func _reach_tick() -> void :
	if _reach_arm < 0 or hit_body < 0 or t < _reach_at or t > _reach_at + _reach_len:
		return
	var u: = _reach_arm
	var f: = u + 1
	var sh: Vector3 = rig.xf[u].origin
	var at: Vector3 = rig.xf[hit_body] * wound
	var l1: float = rig.def.seg[u]
	var l2: float = rig.def.seg[f] + 0.06
	var d: = at - sh
	var dist: = clampf(d.length(), 0.08, l1 + l2 - 0.01)
	var dn: = d.normalized() if d.length_squared() > 1e-06 else Vector3.DOWN

	var pole: = Vector3.DOWN - dn * dn.dot(Vector3.DOWN)
	var out: = rig.xf[BodyRig.CHEST].basis * (_across(BodyRig.CHEST) * (1.0 if u == BodyRig.UARM_L else -1.0))
	pole = (pole + out * 0.6 - dn * dn.dot(out) * 0.6).normalized()
	var a: = (l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist)
	var elbow: = sh + dn * (l1 * clampf(a, -1.0, 1.0)) + pole * l1 * sqrt(maxf(0.0, 1.0 - a * a))
	var w: = smoothstep(0.0, 0.25, t - _reach_at) * (1.0 - smoothstep(-0.3, 0.0, t - _reach_at - _reach_len))
	_aim_limb(u, (elbow - sh).normalized(), 0.75 * w)



	var c_e: = clampf((l1 * l1 + l2 * l2 - dist * dist) / (2.0 * l1 * l2), -1.0, 1.0)
	_want[f] = _flexed(f, PI - acos(c_e))
	_k[f] = maxf(_k[f], 0.65 * w)






func _aim_limb(i: int, dir: Vector3, k: float) -> void :
	if k <= 0.001:
		return
	var p: = BodyRig.PARENT[i]
	if rig.def.kind[i] == BodyRig.CONE:
		var centre: Vector3 = (rig.xf[p].basis * rig.ja[i].basis.x).normalized()
		var span: float = rig.def.lim[i].x - deg_to_rad(6.0)
		var off: = acos(clampf(centre.dot(dir.normalized()), -1.0, 1.0))
		if off > span and off > 0.0001:
			dir = centre.slerp(dir.normalized(), span / off)
	var qi: = rig.xf[i].basis.get_rotation_quaternion()
	var along: = (qi * rig.def.axis[i]).normalized()
	var turn: = BodyRig._arc(along, dir)
	var want_w: = (turn * qi).normalized()
	_want[i] = (rig.xf[p].basis.get_rotation_quaternion().inverse() * want_w).normalized()
	_k[i] = maxf(_k[i], k)





func tick(h: float) -> void :
	if _ev_due and not man.net_puppet:

		_ev_due = false
		var g = man.game
		var ng = g.get("net_game") if g != null else null
		if ng != null and ng.get("body") != null:
			ng.body.ev_fall(man, self)
	if _puppet_due:
		_puppet_t += h
		if man.shot_fall != Soldier.ShotFall.NONE and phase != Phase.CAPTURE\
		and phase != Phase.FALL:
			_begin()
		elif _puppet_t > 1.0:
			_puppet_due = false
	match phase:
		Phase.CAPTURE:
			_capture_tick()
		Phase.FALL:
			_fall_tick(h)
		Phase.LIE:
			_lie_tick(h)
	if not _ev_due and not _puppet_due and (phase == Phase.NONE\
	or (phase == Phase.LIE and lie_in >= 1.0 and _lie_fade <= 0.0)):
		awake = false


func _fall_tick(h: float) -> void :
	if not is_instance_valid(man):
		_abort("freed")
		return


	if rig == null or rig.freed:
		_abort("the rig was freed")
		return




	if _taken():
		_abort("taken")
		return
	t += h
	rig.tick(man.get_world_3d().space)
	if thrown:
		_since_flight = 0.0 if man.blast_state == Soldier.Blast.FLIGHT else _since_flight + h
	if _rifle_held and man.blast_state != Soldier.Blast.FLIGHT:
		_let_rifle_go()
	var led: = _led()
	if t > 0.1 and Engine.get_physics_frames() % UNSINK_EVERY == 0:
		_unsink()
	if thrown:


		if man.net_on_floor if man.net_puppet else man.is_on_floor():
			_ground = man.global_position.y


		var slick: = led and man.blast_state == Soldier.Blast.ROLL
		if slick != _slick:
			_slick = slick
			for i in BodyRig.N:
				PhysicsServer3D.body_set_param(rig.body[i], PhysicsServer3D.BODY_PARAM_FRICTION, 
					ROLL_FRICTION if slick else BODY_FRICTION)
	elif _edge:


		var slide: = t < EDGE_LEAD
		if slide != _slick:
			_slick = slide
			for i in BodyRig.N:
				PhysicsServer3D.body_set_param(rig.body[i], PhysicsServer3D.BODY_PARAM_FRICTION, 
					ROLL_FRICTION if slide else BODY_FRICTION)

	if rig.xf[BodyRig.CHEST].origin.y - _ground < 0.45 and t > 0.4:
		_down_t += h





		if not _damped and _down_t > DAMP_AFTER and not led:
			_damped = true
			for i in BodyRig.N:
				PhysicsServer3D.body_set_param(rig.body[i], 
					PhysicsServer3D.BODY_PARAM_ANGULAR_DAMP, DAMP_DOWN.x)
				PhysicsServer3D.body_set_param(rig.body[i], 
					PhysicsServer3D.BODY_PARAM_LINEAR_DAMP, DAMP_DOWN.y)
	_leash(h)
	if log_on and int((t - h) * 2.0) != int(t * 2.0):
		var pel: Vector3 = rig.xf[BodyRig.PELVIS].origin
		var cap: = man.global_position
		var mv0: = rig.motion()
		_say(man, "  t=%.1f pelvis %.2f m off the capsule (h %.2f), chest h %.2f, ghosts %d, moving %.2f m/s %.1f rad/s, carried %s" % [
			t, Vector2(pel.x - cap.x, pel.z - cap.z).length(), pel.y - cap.y, 
			rig.xf[BodyRig.CHEST].origin.y - _ground, rig._ghost_n, mv0.x, mv0.y, 
			str(man.shot_fall != Soldier.ShotFall.NONE)])
	_behave(h)
	if diag_limp:
		_k.fill(0.0)
		_pin_k.fill(0.0)
	rig.muscle = _k
	rig.pin = _pin_k
	rig.drive_rel(h, _want, _pin_to)
	var mv: = rig.motion()
	if mv.x < SETTLE_V and mv.y < SETTLE_W:
		_still += h
	else:
		_still = 0.0


	var carried: = man.shot_fall != Soldier.ShotFall.NONE or man.on_hull


	var up: bool = rig.xf[BodyRig.CHEST].origin.y - _ground > UP_CHEST and wall != Wall.SLUMP


	var limit: = THROW_MAX if thrown else MAX_FALL + (UP_MORE if up else 0.0)
	if thrown and led and t < THROW_MAX:
		return


	if not thrown and not carried and t >= Soldier.SCOOT_BODY.EARLY_T and mv.x < Soldier.SCOOT_BODY.EARLY_V\
	and mv.y < Soldier.SCOOT_BODY.EARLY_W and Soldier.SCOOT_BODY.on():
		Soldier.SCOOT_BODY.early(man)
	if t >= limit:
		TickCrew.stat(stats, "timeouts")
		var spin: = ""
		if log_on:
			for i in BodyRig.N:
				var st: PhysicsDirectBodyState3D = rig._state[i]
				if st != null and st.angular_velocity.length() > 1.0:
					spin += " %d:%.1f(k%.2f)" % [i, st.angular_velocity.length(), _k[i]]
		_settle("timeout (moving %.2f m/s, %.2f rad/s%s;%s)" % [mv.x, mv.y, 
			", still carried" if carried else "", spin])
	elif t >= MIN_FALL and _still >= SETTLE_HOLD and not carried and not up:
		_settle("still")





func _taken() -> bool:
	return (man.blast_state != Soldier.Blast.NONE and not thrown)\
	or man.rag_hold != Soldier.RagHold.NONE\
	or man.being_dragged or man.on_stretcher != null or man.drown_t >= 0.0\
	or man.revive_due



func _leash(h: = 1.0 / 30.0) -> void :
	var st: PhysicsDirectBodyState3D = rig._state[BodyRig.PELVIS]




	if thrown or _edge:
		var cap: = man.global_position
		var cv: = Vector3.ZERO
		if _cap_last != Vector3.INF:
			cv = (cap - _cap_last) / maxf(h, 0.0001)
		_cap_last = cap
		if (thrown and _led()) or (_edge and not thrown and t < EDGE_LEAD):
			_leash_led(cap, cv, h)
			return
	if st == null or _down_t > LEASH_DOWN:
		return
	var p: = st.transform.origin
	var cap: = man.global_position
	var d: = Vector3(p.x - cap.x, 0.0, p.z - cap.z)
	var dist: = d.length()
	if dist <= LEASH_SOFT:
		return
	var n: = d / dist
	var v: = st.linear_velocity
	var out: = v.dot(n)
	var dv: = - n * (dist - LEASH_SOFT) * LEASH_PULL * (1.0 / 30.0)
	if dist > LEASH and out > 0.0:
		dv -= n * out
	st.apply_central_impulse(dv / maxf(st.inverse_mass, 1e-06))







func _unsink() -> void :
	var w3: = man.get_world_3d()
	if w3 == null:
		return
	var dss: = w3.direct_space_state
	var which: Array[int] = UNSINK

	if BodyRig.limb_ccd:
		which = UNSINK.duplicate()
		var half: = (Engine.get_physics_frames() % 2) * 2
		which.append(UNSINK_ENDS[half])
		which.append(UNSINK_ENDS[half + 1])
	for i in which:
		var st: PhysicsDirectBodyState3D = rig._state[i]
		if st == null:
			continue
		var c: Vector3 = st.transform * rig.def.shape_xf[i].origin
		var q: = PhysicsRayQueryParameters3D.create(c + Vector3.UP * 0.3, 
			c + Vector3.DOWN * 0.6, Soldier.LAYER_WORLD)
		var hit: = dss.intersect_ray(q)
		if hit.is_empty() or (hit.normal as Vector3).y < 0.6:
			continue
		var deck: float = (hit.position as Vector3).y
		var r: float = rig.def.radius[i]
		var depth: float = deck + r * 0.5 - c.y
		if depth > 0.02:
			var v: = st.linear_velocity




			if sink_fix_on and c.y < deck + r * UNSINK_OUT and deck - c.y < r:
				var xf: = st.transform
				xf.origin.y += deck + r - c.y
				st.transform = xf

				rig.xf[i] = xf
				v.y = maxf(v.y, 0.0)
				TickCrew.stat(stats, "unsunk")
			else:
				v.y = maxf(v.y, minf(depth * 20.0, 4.0))
			st.linear_velocity = v







func _leash_led(cap: Vector3, cv: Vector3, h: float) -> void :
	cv.y = 0.0
	for i in [BodyRig.PELVIS, BodyRig.CHEST]:
		var st: PhysicsDirectBodyState3D = rig._state[i]
		if st == null:
			continue
		var p: = st.transform.origin
		var d: = Vector3(p.x - cap.x, 0.0, p.z - cap.z)
		var dist: = d.length()
		if dist <= LEASH_SOFT:
			continue
		var n: = d / dist
		var v: = st.linear_velocity
		var out: = Vector3(v.x - cv.x, 0.0, v.z - cv.z).dot(n)
		var dv: = - n * (dist - LEASH_SOFT) * THROW_PULL * h
		if out > 0.0:
			dv -= n * out * (1.0 if dist > THROW_LEASH else 0.5)
		st.apply_central_impulse(dv / maxf(st.inverse_mass, 1e-06))





func _settle(why: String, bring: = true) -> void :
	if rig == null:
		_abort(why)
		return
	lie = _make_lie()



	if bring and _bring_capsule() and Soldier.snap_turn_on:
		man.reset_physics_interpolation()
	man.pose_this_frame()
	rig.release()
	rig = null
	_active.erase(self)
	phase = Phase.LIE
	_lie_at_y = man.global_position.y
	_lie_held = 0.0
	lie_w = 1.0
	lie_in = 0.0
	_lie_fade = 0.0
	TickCrew.stat(stats, "settled")
	TickCrew.stat(stats, "lies")
	if thrown:
		TickCrew.stat(stats, "throw_lies")
		if _slick:
			_slick = false
	man.rig_posed = false
	man.rig_done()
	if man._pose != null:
		man._pose.body = self
		man._pose.lie_clip = lie
		man._pose.lie_man = man



		man._pose.lie_w = lie_w
		man._pose.lie_in = lie_in
	_say(man, "settled (%s) after %.2f s" % [why, t])









func _bring_capsule() -> bool:
	if lie == null or rig == null or man.net_puppet or not bring_on:
		return false
	var pel: Vector3 = rig.xf[BodyRig.PELVIS].origin
	var at: = man.global_position
	var off: = Vector3(pel.x - at.x, 0.0, pel.z - at.z)
	if off.length() < 0.12 or off.length() > LEASH + 0.5:
		return false
	var g = man.game
	var map = g.get("map") if g != null else null
	if map != null and ( not map.covers(at + off) or map.is_solid_world(at + off)):
		return false



	if TumbleLand.enabled:
		var q: = PhysicsRayQueryParameters3D.create(at + off + Vector3.UP * 0.8, 
			at + off + Vector3.DOWN * 1.2, Soldier.LAYER_WORLD)
		var hit: = man.get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty() or absf((hit.position as Vector3).y - at.y) > 0.3:
			return false
	man.global_position = at + off
	var back: = Transform3D(Basis.IDENTITY, - (man.global_transform.basis.orthonormalized().inverse() * off))
	for b in lie.rel.size():
		lie.rel[b] = back * lie.rel[b]
	lie.rifle = back * lie.rifle
	lie.forget()
	TickCrew.stat(stats, "brought")
	return true









func hold_in_world() -> void :
	if phase != Phase.LIE or lie == null or _lie_fade > 0.0 or not is_instance_valid(man):
		return
	var dy: = man.global_position.y - _lie_at_y
	if absf(dy) < 0.005:
		return
	_lie_at_y = man.global_position.y
	if _taken() or absf(_lie_held + dy) > LIE_HOLD_MAX:
		return
	_lie_held += dy
	var back: = Transform3D(Basis.IDENTITY, 
		man.global_transform.basis.orthonormalized().inverse() * Vector3(0.0, - dy, 0.0))
	for b in lie.rel.size():
		lie.rel[b] = back * lie.rel[b]
	lie.rifle = back * lie.rifle
	lie.forget()
	TickCrew.stat(stats, "held")




func _make_lie() -> Lie:
	var out: = Lie.new()
	var n: = _locals.size()
	out.rel.resize(n)
	out.parent = _parent
	var skel: = man.skeleton()
	var man_inv: = man.global_transform.affine_inverse()
	var skel_g: = skel.global_transform if skel != null else man.global_transform
	_fk(skel_g.affine_inverse(), 1.0, false)
	for b in n:
		out.rel[b] = man_inv * (skel_g * _glob[b])
	if _has_rifle and rig != null and rig.prop_in:
		out.has_rifle = true
		out.rifle = man_inv * rig.prop_rifle(1.0)
	return out


func _lie_tick(h: float) -> void :
	lie_in = minf(1.0, lie_in + h / (FRAG_LIE_IN if zone == Zone.FRAG and frag_fall_on else 1.2))
	if _lie_fade > 0.0:
		_lie_fade_t += h
		var u: = clampf(_lie_fade_t / _lie_fade, 0.0, 1.0)
		lie_w = 1.0 - u * u * (3.0 - 2.0 * u)
		if u >= 1.0:
			_drop_lie()
	if man._pose != null:
		man._pose.lie_w = lie_w
		man._pose.lie_in = lie_in




func release_lie(secs: float) -> void :
	if phase == Phase.FALL:
		_settle("released")
	if phase != Phase.LIE or lie == null:
		return
	if secs <= 0.051:
		_drop_lie()
		return
	if _lie_fade <= 0.0:
		_lie_fade = secs
		_lie_fade_t = 0.0
	awake = true
	TickCrew.stat(stats, "released")









func hand_back(secs: float, bring: = true) -> void :
	if phase == Phase.CAPTURE:
		_abort("on his feet before the claim")
	elif phase == Phase.FALL:
		_settle("handed back", bring)
	if phase == Phase.LIE and lie != null:
		release_lie(secs)
	TickCrew.stat(stats, "handed_back")
	_say(man, "handed back over %.2f s" % secs)




func holds_standing() -> bool:
	return phase == Phase.CAPTURE or phase == Phase.FALL or (lie != null and _lie_fade <= 0.0)




func idle() -> bool:
	return phase == Phase.NONE and rig == null and lie == null and not awake and not _ev_due and not _puppet_due



func lie_fading() -> bool:
	return phase == Phase.LIE and lie != null and _lie_fade > 0.0



func state_text() -> String:
	return "%s %s%s%s" % [["no fall", "a capture", "a body falling", "a lie"][int(phase)], 
		["knees", "collapse", "throw"][int(act)], " thrown" if thrown else "", 
		" (fading)" if _lie_fade > 0.0 else ""]


func _drop_lie() -> void :
	_forget_lie()
	if phase == Phase.LIE:
		phase = Phase.NONE

		thrown = false
		act = Act.KNEES
	if man != null and man._pose != null:
		if man._pose.body == self and phase == Phase.NONE:
			man._pose.body = null



func _forget_lie() -> void :
	lie = null
	lie_w = 0.0
	_lie_fade = 0.0
	if man != null and man._pose != null:
		man._pose.lie_clip = null
		man._pose.lie_w = 0.0



func _abort(why: String) -> void :
	if rig != null:
		rig.release()
		rig = null
	_active.erase(self)
	if phase == Phase.CAPTURE or phase == Phase.FALL:
		TickCrew.stat(stats, "aborted")




	if lie != null and Soldier.rig_limp_on:
		_forget_lie()
	phase = Phase.NONE
	thrown = false
	act = Act.KNEES
	if man != null:
		if man.rig_posed:
			man.rig_done()
		if man._pose != null and man._pose.body == self:
			man._pose.body = null
	_say(man, "back to the drop: %s" % why)









static func reset() -> void :
	for f in _active.duplicate():
		(f as BodyFall)._abort("the map is going")
	_active.clear()





func left_tree() -> void :
	if phase == Phase.CAPTURE or phase == Phase.FALL:
		_abort("left the tree")







func write(pose: SoldierPose, skel: Skeleton3D) -> void :
	if rig == null or _locals.size() != skel.get_bone_count():
		return
	var frac: = Engine.get_physics_interpolation_fraction()






	var through: = skel.get_global_transform_interpolated() if TumbleLand.enabled\
	else skel.global_transform
	_fk(through.affine_inverse(), frac, true, skel)
	pose._thrown = true
	pose._update_rifle(skel)
	if _has_rifle and pose.rifle_node != null and rig.prop_in:
		pose.rifle_node.global_transform = rig.prop_rifle(frac)
	pose._update_kit(skel)
	pose._update_rpg(skel)
	pose._publish(skel)




func _let_rifle_go() -> void :
	_rifle_held = false
	var pose = man._pose
	if rig == null or pose == null or pose.rifle_node == null or not is_instance_valid(pose.rifle_node):
		return
	var st: PhysicsDirectBodyState3D = rig._state[BodyRig.FARM_R]
	var v: Vector3 = st.linear_velocity if st != null else Vector3.ZERO
	var w: Vector3 = st.angular_velocity if st != null else Vector3.ZERO
	rig.drop_prop(man.get_world_3d().space, pose.rifle_node.global_transform, 
		v * THROW_RIFLE_K + Vector3.UP * 0.6, 
		w * 0.5 + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.5, 0.5), 
			rng.randf_range(-1, 1)) * 1.5)







func _fk(inv: Transform3D, frac: float, set_it: bool, skel: Skeleton3D = null) -> void :
	var n: = _locals.size()
	if _glob.size() != n:
		_glob.resize(n)
	for b in n:
		var p: = _parent[b]
		var bi: = _body_of[b]
		var g: Transform3D
		if bi >= 0:
			var w: Transform3D = rig.xf[bi] if frac >= 0.999\
			else rig.xf_prev[bi].interpolate_with(rig.xf[bi], frac)
			g = inv * w
			g.basis = g.basis.orthonormalized()



			if p >= 0 and bi != BodyRig.PELVIS and not (sink_fix_on and bi <= BodyRig.HEAD):
				g.origin = _glob[p] * _locals[b].origin
		else:
			g = _glob[p] * _locals[b] if p >= 0 else _locals[b]
		_glob[b] = g
		if set_it:
			skel.set_bone_pose(b, g if p < 0 else _glob[p].affine_inverse() * g)
