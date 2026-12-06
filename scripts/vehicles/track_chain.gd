class_name TrackChain
extends MultiMeshInstance3D






















const PITCH: = 0.145
const THICK: = 0.06


const HORN_EVERY: = 3
const HORN: = Vector3(0.1, 0.09, 0.05)
const SINK: = 0.015

var links: = 0
var capacity: = 0


var head: = Vector3.INF
var tail: = Vector3.INF

var _hmmi: MultiMeshInstance3D = null
var _hmm: MultiMesh = null
var _horns: = 0
var _last: = Vector3.INF
var _rng: = RandomNumberGenerator.new()



static func _material() -> Material:
	return VehicleSkin.plain_material(Color(0.16, 0.15, 0.135), 0.82, 0.18)




func begin(start: Vector3, width: float, length: float) -> void :
	capacity = maxi(int(length / PITCH), 1)
	var mesh: = BoxMesh.new()
	mesh.size = Vector3(width, THICK, PITCH * 0.86)
	mesh.material = _material()
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = capacity
	mm.visible_instance_count = 0
	multimesh = mm
	var horn: = BoxMesh.new()
	horn.size = HORN
	horn.material = _material()
	_hmmi = MultiMeshInstance3D.new()
	_hmm = MultiMesh.new()
	_hmm.transform_format = MultiMesh.TRANSFORM_3D
	_hmm.mesh = horn
	_hmm.instance_count = maxi(capacity / HORN_EVERY + 1, 1)
	_hmm.visible_instance_count = 0
	_hmmi.multimesh = _hmm
	_hmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_hmmi)
	_rng.seed = hash(Vector2i(roundi(start.x * 4.0), roundi(start.z * 4.0)))
	_last = start
	head = start
	tail = start
	links = 0
	_horns = 0


	var pad: = Vector3(length + width, 1.0, length + width)
	custom_aabb = AABB(start - pad, pad * 2.0)
	_hmmi.custom_aabb = custom_aabb




func extend(to: Vector3) -> bool:
	if multimesh == null or links >= capacity:
		return true
	var mm: = multimesh
	while links < capacity:
		var d: = to - _last
		d.y = 0.0
		if d.length() < PITCH:
			break
		var dir: = d.normalized()
		var p: = _last + dir * PITCH

		var roll: = _rng.randf_range(-0.08, 0.08)
		var yaw: = atan2(dir.x, dir.z) + _rng.randf_range(-0.03, 0.03)
		var basis: = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll)
		var at: = Vector3(p.x, to.y + THICK * 0.5 - SINK + _rng.randf_range(0.0, 0.012), p.z)
		mm.set_instance_transform(links, Transform3D(basis, at))
		if links == 0:
			head = at
		tail = at
		if links % HORN_EVERY == 0 and _horns < _hmm.instance_count:
			_hmm.set_instance_transform(_horns, Transform3D(basis, 
				at + Vector3(0.0, THICK * 0.5 + HORN.y * 0.5 - 0.01, 0.0)))
			_horns += 1
			_hmm.visible_instance_count = _horns
		links += 1
		mm.visible_instance_count = links
		_last = p
	return links >= capacity




func lay_all(dir: Vector3) -> void :
	var d: = Vector3(dir.x, 0.0, dir.z)
	d = d.normalized() if d.length_squared() > 0.001 else Vector3.BACK
	extend(_last + d * (float(capacity - links) * PITCH + 1.0))


func complete() -> bool:
	return links >= capacity



func take_up() -> void :
	queue_free()
