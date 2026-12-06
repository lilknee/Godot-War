class_name AidBody
extends RefCounted

































const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")
const AID_TAKE: = preload("res://scripts/units/aid_take.gd")


const HAND_IN: = 0.5
const HAND_OUT: = 0.55



const LAP_ALONG: = 0.48
const LAP_LIFT: = 0.15
const LAP_OUT: = 0.36
const LAP_PITCH: = 0.42
const LAP_ROLL: = 1.35

const GROUND_OUT: = 0.3
const GROUND_AHEAD: = 0.1
const GROUND_LIFT: = 0.035










const OUT_WAIT_MS: = 250

static var out_wait_on: = not UserArgs.args.has("--oldhandout")
var _out_msec: = 0



const OUT_QUICK: = 0.15
const TRAVEL_SPEED: = 0.6
var travel: = 0.0
var _last_at: = Vector3.INF
var _last_usec: = 0

static var stats: = {"acts": 0, "parts": 0, "cut": 0, "no_copy": 0, "resumed": 0}


static var plays: = {}

var man: Soldier = null
var plan: AID_TAKE.Plan = null
var row: AID_TAKE.Row = null
var t: = 0.0

var w: = 0.0
var _spliced: = false
var _node: AnimationNodeAnimation = null
var _clip: = &""
var _w_set: = -1.0
var _hand_in_due: = false
var _hand_out_due: = false
var _tree_due: = false




var owns: = false
var released: = false

var _ground_at: = Transform3D()
var _ground_set: = false


func setup(s: Soldier) -> AidBody:
	man = s
	return self


func active() -> bool:
	return w > 0.0 or _hand_in_due



func begin(p: AID_TAKE.Plan) -> bool:
	if p == null or man == null or man._pose == null or man._tree == null:
		return false
	plan = p
	row = null
	t = 0.0
	owns = true
	released = false
	_ground_set = false
	_hand_out_due = false
	_tree_due = true
	man._pose.request_snapshot()
	_hand_in_due = true
	w = 0.0
	TickCrew.stat(stats, "acts")
	var sig: = "%s %s %s x%d" % [p.kind, "l" if p.side < 0.0 else "r", p.start.key.get_slice("_", 0), p.loops]
	plays[sig] = int(plays.get(sig, 0)) + 1
	return true






func push(aiding: bool, aid_t: float, taken: = false) -> void :
	if man == null or man._pose == null:
		return
	var p: SoldierPose = man._pose
	released = false
	var now: = Time.get_ticks_usec()
	var here: = man.global_position
	if _last_at != Vector3.INF and now > _last_usec:
		var v: = Vector2(here.x - _last_at.x, here.z - _last_at.z).length() / (float(now - _last_usec) / 1000000.0)
		travel = lerpf(travel, v, 0.5)
	_last_at = here
	_last_usec = now
	var going: = out_wait_on and travel > TRAVEL_SPEED
	if not _spliced and Thread.is_main_thread():
		_splice()
	if not _spliced:
		return
	if taken and (plan != null or w > 0.0):
		w = 0.0
		plan = null
		row = null
		_hand_in_due = false
		_hand_out_due = false
		_tree_due = false
		owns = false
		released = true
		TickCrew.stat(stats, "cut")
		_write()
		return
	if plan == null:
		_write()
		return
	if not aiding:

		if w > 0.0 and not _hand_out_due:
			p.request_snapshot()
			_hand_out_due = true
			_out_msec = SimClock.ms()
		elif _hand_in_due:
			_hand_in_due = false
			plan = null
			owns = false
			released = true
		elif w <= 0.0 and owns and not _hand_out_due:
			plan = null
			owns = false
			released = true
		if _hand_out_due:
			if p.snap_fresh():
				p.start_snapshot_fade(OUT_QUICK if going else HAND_OUT, true, true, true)
				_let_go()
			elif going or (out_wait_on and SimClock.ms() - _out_msec > OUT_WAIT_MS):

				_let_go()
				TickCrew.stat(stats, "no_copy")
			elif out_wait_on:
				p.keep_snapshot_fresh()
		_write()
		return
	if _hand_out_due and out_wait_on:


		_hand_out_due = false
		TickCrew.stat(stats, "resumed")
	var m: = plan.at(aid_t)
	var r: AID_TAKE.Row = m[0]
	if r == null:
		return
	t = float(m[1])
	if _tree_due and ( not _hand_in_due or p.snap_fresh()):
		_tree_due = false
	if not _tree_due:
		if r != row:
			row = r
			_set_clip(r.clip)
			TickCrew.stat(stats, "parts")
	if _hand_in_due and p.snap_fresh():
		p.start_snapshot_fade(HAND_IN, true, true, true)
		_hand_in_due = false
		w = 1.0
	_write()



func _let_go() -> void :
	_hand_out_due = false
	w = 0.0
	plan = null
	row = null
	owns = false
	released = true


func _write() -> void :
	var tree: = man._tree
	if tree == null or not _spliced:
		return
	if row != null and w > 0.0:
		tree.set(&"parameters/aseek/seek_request", t)
	if w != _w_set:
		_w_set = w
		tree.set(&"parameters/amix/blend_amount", w)


func _set_clip(clip: StringName) -> void :
	if _node == null or _clip == clip:
		return
	_node.animation = StringName("robot/" + String(clip))
	_clip = clip



func _splice() -> bool:
	var tree: = man._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"amix"):
		_node = root.get_node(&"aact") as AnimationNodeAnimation
		_clip = &""
		_spliced = _node != null
		return _spliced
	if not root.has_node(&"dmix"):
		return false
	var first: = AID_TAKE.row(AID_TAKE.ORDER[0])
	if first == null:
		return false
	var a: = AnimationNodeAnimation.new()
	a.animation = StringName("robot/" + String(first.clip))
	var hold: = AnimationNodeTimeScale.new()
	var seek: = AnimationNodeTimeSeek.new()
	seek.explicit_elapse = false
	root.add_node(&"aact", a)
	root.add_node(&"ahold", hold)
	root.add_node(&"aseek", seek)
	root.connect_node(&"ahold", 0, &"aact")
	root.connect_node(&"aseek", 0, &"ahold")
	var mix: = AnimationNodeBlend2.new()
	root.add_node(&"amix", mix)
	root.connect_node(&"amix", 1, &"aseek")
	if not ACT_SPLICE.insert(root, &"amix", [&"amix", &"aseek", &"ahold", &"aact"]):
		return false
	tree.set(&"parameters/ahold/scale", 0.0)
	tree.set(&"parameters/amix/blend_amount", 0.0)
	_w_set = 0.0
	_node = a
	_clip = first.clip
	_spliced = true
	return true




func rifle_at(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	if plan == null or p._hips < 0 or p._legs.size() < 2:
		return Transform3D(Basis.IDENTITY, Vector3.ZERO)
	if plan.kind == "arm":
		return lap(p, skel)
	return ground(p, skel)




func lap(p: SoldierPose, skel: Skeleton3D) -> Transform3D:

	var up_leg: = 0 if plan.side < 0.0 else 1
	var g: = skel.global_transform
	var hip: Vector3 = g * skel.get_bone_global_pose(int(p._legs[up_leg]["hip"])).origin
	var knee: Vector3 = g * skel.get_bone_global_pose(int(p._legs[up_leg]["knee"])).origin
	var along: = knee - hip
	if along.length_squared() < 0.0001:
		return Transform3D(Basis.IDENTITY, Vector3.ZERO)
	along = along.normalized()
	var up: = Vector3.UP - along * along.y
	up = up.normalized() if up.length_squared() > 1e-06 else Vector3.UP

	var side_w: = g.basis.x.normalized() * ( - plan.side)
	var out: = side_w - along * side_w.dot(along) - up * side_w.dot(up)
	out = out.normalized() if out.length_squared() > 1e-06 else along.cross(up)
	var z: = (along * cos(LAP_OUT) + out * sin(LAP_OUT)).normalized()
	z = (z * cos(LAP_PITCH) - up * sin(LAP_PITCH)).normalized()
	var at: = hip.lerp(knee, LAP_ALONG) + up * LAP_LIFT
	var u2: = up - z * up.dot(z)
	u2 = u2.normalized() if u2.length_squared() > 1e-06 else Vector3.UP
	var y: = u2.rotated(z, LAP_ROLL * ( - plan.side))
	var x: = y.cross(z)
	var want: = g.affine_inverse() * Transform3D(Basis(x, y, z).orthonormalized(), at)
	return Transform3D(want.basis.orthonormalized(), want.origin)




func ground(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	var g: = skel.global_transform
	if not _ground_set:

		var down_leg: = 1 if plan.side < 0.0 else 0
		var knee: Vector3 = g * skel.get_bone_global_pose(int(p._legs[down_leg]["knee"])).origin
		var fwd: = - g.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length_squared() > 1e-06 else Vector3.FORWARD

		var facing: = g.basis.z
		facing.y = 0.0
		facing = facing.normalized() if facing.length_squared() > 1e-06 else fwd
		var left: = Vector3.UP.cross(facing).normalized()
		var side_w: = left * plan.side
		var at: = Vector3(knee.x, p.ground_y + GROUND_LIFT, knee.z) + side_w * GROUND_OUT + facing * GROUND_AHEAD
		var z: = facing
		var y: = Vector3.UP.rotated(z, PI * 0.5 * plan.side)
		var x: = y.cross(z)
		_ground_at = Transform3D(Basis(x, y, z).orthonormalized(), at)
		_ground_set = true
	var want: = g.affine_inverse() * _ground_at
	return Transform3D(want.basis.orthonormalized(), want.origin)
