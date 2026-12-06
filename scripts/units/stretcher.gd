class_name Stretcher
extends Node3D





























enum Mode{GROUND, SIDE, PAIR, BACK, HIDDEN}

const MODEL: = "res://Assets/Medic/stretcher.glb"


const LENGTH: = 2.19
const WIDTH: = 0.563

const HINGE_Y: = 0.112

const GRIP_X: = 0.235
const GRIP_Y: = 0.045
const GRIP_Z: = 1.03

const BED_Y: = 0.09








const CARRY_GRIP_H: = 0.86



const FRONT_GRIP_BACK: = 0.1
const REAR_GRIP_FWD: = 0.28

const WRIST_ABOVE: = 0.07

const PAIR_GAP: = GRIP_Z * 2.0 + FRONT_GRIP_BACK + REAR_GRIP_FWD







const SIDE_OUT: = 0.31
const SIDE_LOW: = 0.44
const SIDE_BACK: = 0.3

const SIDE_GRIP: = SIDE_BACK + 0.2

const SIDE_PITCH: = deg_to_rad(9.0)

var team: = 0
var mode: int = Mode.GROUND

var holder_a: Soldier = null

var holder_b: Soldier = null

var lift: = 0.0

var fold: = 0.0: set = set_fold


var casualty: Soldier = null

var rest: = Transform3D.IDENTITY


var back_mix: = 1.0
var sling_from: = Transform3D.IDENTITY

var _b: Node3D = null
var _b_rest: = Transform3D.IDENTITY

















const BOB_UP: = 0.045
const BOB_SWAY: = 0.022


const BOB_FULL_SPEED: = 2.4
const BOB_SMOOTH: = 0.12
static var bob_on: = not UserArgs.args.has("--nostretcherbob")


var _od: = [0.0, 0.0]
var _od_pos: = [Vector3.INF, Vector3.INF]
var _od_v: = [0.0, 0.0]
var bob: = [Vector2.ZERO, Vector2.ZERO]

static var _packed: PackedScene = null


func _init() -> void :
	name = "Stretcher"


func _ready() -> void :


	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if _packed == null and ResourceLoader.exists(MODEL):
		_packed = load(MODEL) as PackedScene
	if _packed == null:
		return
	var model: = _packed.instantiate() as Node3D
	add_child(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_b = model.find_child("StretcherB", true, false) as Node3D
	if _b != null:
		_b_rest = _b.transform
	set_fold(fold)


func set_fold(f: float) -> void :
	fold = clampf(f, 0.0, 1.0)
	if _b != null:

		_b.transform = Transform3D(Basis(Vector3.RIGHT, PI * fold), _b_rest.origin)



func lay(at: Transform3D) -> void :
	mode = Mode.GROUND
	holder_a = null
	holder_b = null
	lift = 0.0
	rest = at
	global_transform = at



func world_xf() -> Transform3D:
	match mode:
		Mode.SIDE:
			if _ok(holder_a):
				return side_xf(holder_a.get_global_transform_interpolated(), bob[0].x)
		Mode.PAIR:
			if _ok(holder_a) and _ok(holder_b):
				return pair_xf(holder_a.get_global_transform_interpolated(), 
					holder_b.get_global_transform_interpolated(), lift, bob[0], bob[1])
		Mode.BACK:
			return global_transform
	return rest




func tick_xf() -> Transform3D:
	match mode:
		Mode.SIDE:
			if _ok(holder_a):
				return side_xf(holder_a.global_transform, bob[0].x)
		Mode.PAIR:
			if _ok(holder_a) and _ok(holder_b):
				return pair_xf(holder_a.global_transform, holder_b.global_transform, lift, 
					bob[0], bob[1])
		Mode.BACK:
			return global_transform
	return rest



func _tick_bob(delta: float) -> void :
	for i in 2:
		var h: Soldier = holder_a if i == 0 else holder_b
		var carried: = (mode == Mode.PAIR) or (mode == Mode.SIDE and i == 0)
		if not bob_on or not carried or not _ok(h):
			_od_pos[i] = Vector3.INF
			_od_v[i] = 0.0
			bob[i] = Vector2.ZERO
			continue
		var p: Vector3 = h.get_global_transform_interpolated().origin
		var prev: Vector3 = _od_pos[i]
		_od_pos[i] = p
		if prev == Vector3.INF:
			continue
		var d: = p - prev
		d.y = 0.0
		var dist: = d.length()
		if dist > 3.0:

			dist = 0.0
		_od[i] = float(_od[i]) + dist
		var v: = dist / maxf(delta, 0.0001)
		_od_v[i] = lerpf(float(_od_v[i]), v, minf(1.0, delta / BOB_SMOOTH))
		var w: = clampf(float(_od_v[i]) / BOB_FULL_SPEED, 0.0, 1.0)
		w = w * w * (3.0 - 2.0 * w)
		if mode == Mode.PAIR:
			w *= clampf(lift, 0.0, 1.0)


		var phase: float = float(_od[i]) * h._cadence * h._gait_per_m
		bob[i] = Vector2(BOB_UP * w * (0.5 - 0.5 * cos(2.0 * phase)), 
			BOB_SWAY * w * sin(phase))




static func side_xf(man: Transform3D, up: = 0.0) -> Transform3D:
	var fwd: = - man.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 1e-06 else Vector3.FORWARD
	var right: = Vector3( - fwd.z, 0.0, fwd.x)



	var b: = Basis(Vector3.UP, right, fwd)
	b = Basis(right, SIDE_PITCH) * b
	var at: = man.origin + right * SIDE_OUT - fwd * SIDE_BACK\
	+ Vector3.UP * (SIDE_LOW + WIDTH * 0.5 + up)


	at -= b.y * (HINGE_Y * 0.5)
	return Transform3D(b.orthonormalized(), at)






static func pair_xf(front: Transform3D, back: Transform3D, up: float, 
		bob_f: = Vector2.ZERO, bob_b: = Vector2.ZERO) -> Transform3D:
	var ff: = - front.basis.z
	ff.y = 0.0
	ff = ff.normalized() if ff.length_squared() > 1e-06 else Vector3.FORWARD
	var bf: = - back.basis.z
	bf.y = 0.0
	bf = bf.normalized() if bf.length_squared() > 1e-06 else Vector3.FORWARD
	var h: = lerpf(GRIP_Y, CARRY_GRIP_H, clampf(up, 0.0, 1.0)) - GRIP_Y
	var a: = front.origin - ff * FRONT_GRIP_BACK + Vector3.UP * (h + bob_f.x)\
	+ Vector3( - ff.z, 0.0, ff.x) * bob_f.y
	var b: = back.origin + bf * REAR_GRIP_FWD + Vector3.UP * (h + bob_b.x)\
	+ Vector3( - bf.z, 0.0, bf.x) * bob_b.y
	var along: = a - b
	if along.length_squared() < 0.0001:
		along = ff
	var z: = along.normalized()
	var x: = Vector3.UP.cross(z).normalized()
	var y: = z.cross(x).normalized()
	var mid: = (a + b) * 0.5
	return Transform3D(Basis(x, y, z), mid)



func grip_world(xf: Transform3D, end: int, side: int) -> Vector3:
	return xf * Vector3(GRIP_X * float(side), GRIP_Y, GRIP_Z * float(end))



func side_grip_world(xf: Transform3D) -> Vector3:
	return xf * Vector3(WIDTH * 0.435, HINGE_Y * 0.4, SIDE_GRIP)


func _process(delta: float) -> void :
	_tick_bob(delta)
	if mode == Mode.HIDDEN:
		visible = false
		return
	if mode == Mode.BACK:




		visible = _ok(holder_a) and holder_a.visible
		if _ok(holder_a) and not holder_a._anim_on:
			var man: = holder_a.global_transform
			var stand: = Basis(man.basis.x.normalized(), man.basis.z.normalized(), 
				- man.basis.y.normalized())
			global_transform = Transform3D(stand.orthonormalized(), 
				man.origin + Vector3.UP * 1.62 + man.basis.z.normalized() * 0.38)
		return
	visible = true
	if mode == Mode.GROUND:
		global_transform = rest
		return
	global_transform = world_xf()
	if mode == Mode.SIDE and _ok(holder_a):
		visible = holder_a.visible and not holder_a.stowed()



func bed_height() -> float:
	return (world_xf() * Vector3(0.0, BED_Y, 0.0)).y




func fold_grip_world(side: int) -> Vector3:
	var at: = Vector3(GRIP_X * float(side), GRIP_Y - HINGE_Y, GRIP_Z)
	if _b == null:
		return global_transform * at
	return global_transform * (_b.transform * at)



func back_blend(on_back: Transform3D) -> Transform3D:
	if back_mix >= 1.0:
		return on_back
	var u: = back_mix * back_mix * (3.0 - 2.0 * back_mix)
	return sling_from.interpolate_with(on_back, u)




func any_holder_drawn() -> bool:
	return (_ok(holder_a) and holder_a._anim_on) or (_ok(holder_b) and holder_b._anim_on)



func party_drawn(me: Soldier) -> bool:
	for s in [holder_a, holder_b, casualty]:
		if s != me and _ok(s) and s._anim_on:
			return true
	return false


static func _ok(s: Soldier) -> bool:
	return s != null and is_instance_valid(s) and not s.retired
