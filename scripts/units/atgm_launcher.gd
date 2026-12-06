class_name AtgmLauncher
extends Node3D





















const MODEL: = "res://Assets/models/spike_lr.glb"


const TRAVERSE_ARC: = deg_to_rad(32.0)

const TRAVERSE_RATE: = deg_to_rad(40.0)
const ELEVATE_RATE: = deg_to_rad(18.0)
const PITCH_MIN: = deg_to_rad(-6.0)
const PITCH_MAX: = deg_to_rad(22.0)

const LAY_TOLERANCE: = deg_to_rad(1.5)

const SPENT_LIFE: = 90.0



const FOLD_SLACK: = deg_to_rad(2.5)


const MUZZLE_H: = 0.841
const TUBE_R: = 0.153


const RISE_FOOT_R: = 0.4
const RISE_FULL: = 0.65



static var _meshes: = {}
static var _marks: = {}
static var _legs_rest: Array[Transform3D] = []
static var _loaded: = false
static var _ok: = false



var tripod: Node3D = null
var head_mesh: MeshInstance3D = null
var legs: Array[MeshInstance3D] = []
var clu: MeshInstance3D = null



var can_loaded: MeshInstance3D = null
var can_spare: MeshInstance3D = null

var spent: Array = []



var base: = Transform3D.IDENTITY


var yaw: = 0.0
var pitch: = 0.0
var want_yaw: = 0.0
var want_pitch: = 0.0

var fold: Array[float] = [1.0, 1.0, 1.0]




var rise: = 0.0
var _rise_for: = -1.0
var _rise_rest: Array[Transform3D] = []
var _rise_len: Array[float] = [1.0, 1.0, 1.0]


static func load_model() -> bool:
	if _loaded:
		return _ok
	_loaded = true
	if not ResourceLoader.exists(MODEL):
		push_warning("[atgm] no model at %s" % MODEL)
		return false
	var packed: = load(MODEL) as PackedScene
	if packed == null:
		return false
	var root: = packed.instantiate() as Node3D
	var legs_found: Array[Transform3D] = [Transform3D.IDENTITY, Transform3D.IDENTITY, 
		Transform3D.IDENTITY]
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if not (n is Node3D) or n == root:
			continue
		var xf: = _xf_in(root, n as Node3D)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			_meshes[String(n.name)] = (n as MeshInstance3D).mesh
			var nm: = String(n.name)
			if nm.begins_with("Leg") and nm.length() == 4:
				legs_found[clampi(int(nm.substr(3)), 0, 2)] = xf
			_marks[nm] = xf
		else:
			_marks[String(n.name)] = xf
	root.free()
	_legs_rest = legs_found
	_ok = _meshes.has("CLU") and _meshes.has("Canister") and _meshes.has("TripodHead")\
	and _meshes.has("Missile") and _marks.has("Trunnion") and _marks.has("Eyepiece")
	if not _ok:
		push_warning("[atgm] %s lacks a part: %s" % [MODEL, _meshes.keys()])
	return _ok




static func _xf_in(root: Node3D, n: Node3D) -> Transform3D:
	var x: = n.transform
	var p: = n.get_parent()
	while p != null and p != root and p is Node3D:
		x = (p as Node3D).transform * x
		p = p.get_parent()
	return x


static func mesh(name_: String) -> Mesh:
	load_model()
	return _meshes.get(name_) as Mesh




static func mark(name_: String) -> Vector3:
	load_model()
	var x = _marks.get(name_)
	return (x as Transform3D).origin if x is Transform3D else Vector3.ZERO



static func trunnion() -> Vector3:
	return mark("Trunnion")




static func mount_mark(name_: String) -> Vector3:
	return mark(name_) - trunnion()


func _init() -> void :
	name = "Atgm"




func build() -> bool:
	if not load_model():
		return false
	tripod = Node3D.new()
	tripod.name = "Tripod"
	tripod.top_level = true
	add_child(tripod)
	head_mesh = _piece("TripodHead", tripod)
	head_mesh.top_level = false
	for i in 3:
		var leg: = _piece("Leg%d" % i, tripod)
		leg.top_level = false
		leg.transform = _legs_rest[i]
		legs.append(leg)
	clu = _piece("CLU", self)
	can_loaded = _piece("Canister", self)
	can_spare = _piece("Canister", self)
	set_fold(1.0)
	return true


func _piece(mesh_name: String, parent: Node) -> MeshInstance3D:
	var m: = MeshInstance3D.new()
	m.name = mesh_name
	m.mesh = _meshes.get(mesh_name) as Mesh
	m.top_level = true
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m




func set_fold(k: float) -> void :
	for i in 3:
		set_leg(i, k)






func set_leg(i: int, k: float) -> void :
	if i < 0 or i >= legs.size():
		return
	fold[i] = clampf(k, 0.0, 1.0)
	var rest: = _leg_rest(i)


	var down: = rest.basis.z.normalized()
	var off: = acos(clampf(down.dot(Vector3.DOWN), -1.0, 1.0))
	var turn: = (off - FOLD_SLACK) * fold[i]

	var test: = (rest.basis * Basis(Vector3.RIGHT, turn)).z
	var other: = (rest.basis * Basis(Vector3.RIGHT, - turn)).z
	if other.normalized().dot(Vector3.DOWN) > test.normalized().dot(Vector3.DOWN):
		turn = - turn
	var b: = rest.basis * Basis(Vector3.RIGHT, turn)
	if _rise_len[i] != 1.0:

		b = b * Basis.from_scale(Vector3(1.0, 1.0, _rise_len[i]))
	legs[i].transform = Transform3D(b, rest.origin)





func _leg_rest(i: int) -> Transform3D:
	if rise <= 0.0005:
		if _rise_for != 0.0:
			_rise_for = 0.0
			_rise_len = [1.0, 1.0, 1.0]
		return _legs_rest[i]
	if absf(rise - _rise_for) > 0.0005 or _rise_rest.size() != 3:
		_rise_for = rise
		_rise_rest = [Transform3D.IDENTITY, Transform3D.IDENTITY, Transform3D.IDENTITY]
		for j in 3:
			var r0: = _legs_rest[j]
			var foot0: = mark("Foot%d" % j)
			var d0: = foot0 - r0.origin
			var flat: = Vector3(foot0.x, 0.0, foot0.z)
			var out: = flat.length()
			var want_r: = lerpf(out, RISE_FOOT_R, clampf(rise / RISE_FULL, 0.0, 1.0))
			var foot1: = (flat / maxf(out, 0.001)) * want_r + Vector3.UP * (foot0.y - rise)
			var d1: = foot1 - r0.origin
			var q: = Quaternion(d0.normalized(), d1.normalized())
			_rise_rest[j] = Transform3D(Basis(q) * r0.basis, r0.origin)
			_rise_len[j] = d1.length() / maxf(d0.length(), 0.001)
	return _rise_rest[i]




func foot_local(i: int) -> Vector3:
	if i < 0 or i >= legs.size():
		return Vector3.ZERO
	var len: = mark("Foot%d" % i).distance_to(_legs_rest[i].origin) * _rise_len[i]
	return legs[i].transform.origin + legs[i].transform.basis.z.normalized() * len



func leg_mid_local(i: int) -> Vector3:
	if i < 0 or i >= legs.size():
		return Vector3.ZERO
	return legs[i].transform.origin.lerp(foot_local(i), 0.55)






func mount_xf() -> Transform3D:
	return base * Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch), 
		trunnion() + Vector3.UP * rise)



func world(local: Vector3) -> Vector3:
	return base * local




func up(local: Vector3) -> Vector3:
	return base * (local + Vector3.UP * rise)



func stood() -> Transform3D:
	return base * Transform3D(Basis.IDENTITY, Vector3.UP * rise)



func mount_point(name_: String) -> Vector3:
	return mount_xf() * mount_mark(name_)




func clu_mounted() -> Transform3D:
	return mount_xf()


func can_mounted() -> Transform3D:
	return mount_xf() * Transform3D(Basis.IDENTITY, mount_mark("CanisterSeat"))



func bore() -> Vector3:
	return - (mount_xf().basis.z).normalized()


func muzzle_point() -> Vector3:
	return mount_point("Muzzle")


func venturi_point() -> Vector3:
	return mount_point("Venturi")


func eye_point() -> Vector3:
	return mount_point("Eyepiece")



func facing() -> Vector3:
	var f: = - base.basis.z
	f.y = 0.0
	return f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD






func lay_to(at: Vector3) -> void :
	var from: = mount_xf().origin
	var d: = at - from
	var flat: = Vector2(d.x, d.z)
	if flat.length_squared() < 0.01:
		return
	var inv: = base.basis.inverse()
	var dl: = inv * d
	want_yaw = clampf(atan2( - dl.x, - dl.z), - TRAVERSE_ARC, TRAVERSE_ARC)


	want_pitch = clampf(atan2(d.y, flat.length()) + deg_to_rad(2.0), PITCH_MIN, PITCH_MAX)



func needs_relay(at: Vector3) -> bool:
	var d: = base.basis.inverse() * (at - base.origin)
	return absf(atan2( - d.x, - d.z)) > TRAVERSE_ARC * 0.92



func bearing_to(at: Vector3) -> float:
	var d: = at - base.origin
	return atan2( - d.x, - d.z)


func advance(delta: float) -> void :
	yaw = move_toward(yaw, want_yaw, TRAVERSE_RATE * delta)
	pitch = move_toward(pitch, want_pitch, ELEVATE_RATE * delta)


func laid() -> bool:
	return absf(yaw - want_yaw) < LAY_TOLERANCE and absf(pitch - want_pitch) < LAY_TOLERANCE




func place_assembled(with_loaded: bool) -> void :
	tripod.global_transform = stood()
	set_fold(0.0)
	clu.global_transform = clu_mounted()
	clu.visible = true
	can_loaded.visible = with_loaded
	if with_loaded:
		can_loaded.global_transform = can_mounted()




func drop_spent(xf: Transform3D) -> void :
	var m: = MeshInstance3D.new()
	m.name = "SpentCanister"
	m.mesh = _meshes.get("Canister") as Mesh
	m.top_level = true
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.global_transform = xf
	spent.append([m, 0.0])


func age_spent(delta: float) -> void :
	for i in range(spent.size() - 1, -1, -1):
		var e: Array = spent[i]
		var m = e[0]
		if not is_instance_valid(m):
			spent.remove_at(i)
			continue
		e[1] = float(e[1]) + delta
		if float(e[1]) > SPENT_LIFE:
			(m as Node3D).global_position += Vector3.DOWN * delta * 0.05
			if float(e[1]) > SPENT_LIFE + 6.0:
				(m as Node).queue_free()
				spent.remove_at(i)
