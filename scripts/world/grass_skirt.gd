class_name GrassSkirt
extends Node3D

































const OFF: = 0.03
const OFF_HOUSE: = 0.14



const TOP: = 0.62

const MIN_TOP: = 0.2


const BASE_MAX: = 0.12
const BASE_MIN: = -0.3


const INDOORS: = 0.3


const CHUNK: = 64.0


const SEG: = 4.0

var quads: = 0


var house_quads: = 0
var mids: = PackedVector3Array()
var build_ms: = 0.0

var _arena: Arena = null
var _mat: ShaderMaterial = null


var _verts: = {}
var _norms: = {}
var _nodes: = {}



var _chunk_boxes: = {}
var _box_chunks: = {}
var _box_faces: = {}




func build(arena: Arena, mat: ShaderMaterial) -> void :
	var t0: = Time.get_ticks_usec()
	_arena = arena
	_mat = mat
	for b in arena.boxes:
		_skirt_box(b)
	for key: Vector2i in _verts:
		_flush(key)
	build_ms = (Time.get_ticks_usec() - t0) / 1000.0




func add_box(b: Variant) -> void :
	if _arena == null:
		return
	var touched: = _skirt_box(b)
	for key: Vector2i in touched:
		_flush(key)




func box_dead(b: Dictionary) -> void :
	var id: = int(b.get("id", -1))
	var keys: Array = _box_chunks.get(id, [])
	if keys.is_empty():
		return
	_box_chunks.erase(id)
	quads -= int(_box_faces.get(id, 0))
	_box_faces.erase(id)
	for key: Vector2i in keys:
		var ids: Array = _chunk_boxes.get(key, [])
		ids.erase(id)
		_verts[key] = PackedVector3Array()
		_norms[key] = PackedVector3Array()
		for other: int in ids:
			if other >= 0 and other < _arena.boxes.size():
				_skirt_box(_arena.boxes[other], key)
		_flush(key)


func summary() -> String:
	return "grass skirts: %d faces in %d meshes, built in %.1f ms" % [quads, _nodes.size(), build_ms]





func _skirt_box(b: Variant, only: = Vector2i(1 << 30, 0)) -> Array[Vector2i]:
	var touched: Array[Vector2i] = []
	var redo: = only.x != (1 << 30)


	if typeof(b) != TYPE_DICTIONARY or bool(b.get("dead", false))\
	or bool(b.get("phantom", false)) or bool(b.get("edge", false)):
		return touched
	var c: Vector3 = b["center"]
	var s: Vector3 = b["size"]
	if c.y > BASE_MAX or c.y < BASE_MIN or c.y + s.y < MIN_TOP:
		return touched
	var dry: Vector3 = b.get("dry", Vector3.ZERO)

	if dry.y > 0.5:
		return touched
	var house: = dry.length_squared() > 0.5
	if not house and _indoors(c):
		return touched
	var off: = OFF_HOUSE if house else OFF
	var hx: = s.x * 0.5
	var hz: = s.z * 0.5
	for side in 4:
		var n: Vector3
		var a: Vector3
		var e: Vector3
		match side:
			0:
				n = Vector3(1, 0, 0)
				a = Vector3(c.x + hx + off, 0.0, c.z - hz - off)
				e = Vector3(c.x + hx + off, 0.0, c.z + hz + off)
			1:
				n = Vector3(-1, 0, 0)
				a = Vector3(c.x - hx - off, 0.0, c.z + hz + off)
				e = Vector3(c.x - hx - off, 0.0, c.z - hz - off)
			2:
				n = Vector3(0, 0, 1)
				a = Vector3(c.x + hx + off, 0.0, c.z + hz + off)
				e = Vector3(c.x - hx - off, 0.0, c.z + hz + off)
			_:
				n = Vector3(0, 0, -1)
				a = Vector3(c.x - hx - off, 0.0, c.z - hz - off)
				e = Vector3(c.x + hx + off, 0.0, c.z - hz - off)


		if house and n.dot( - dry) < 0.7:
			continue
		var mid: = (a + e) * 0.5
		var key: = Vector2i(int(floor(mid.x / CHUNK)), int(floor(mid.z / CHUNK)))
		if redo and key != only:
			continue
		if not _verts.has(key):
			_verts[key] = PackedVector3Array()
			_norms[key] = PackedVector3Array()
		var up: = Vector3(0.0, TOP, 0.0)
		var segs: = maxi(1, ceili(a.distance_to(e) / SEG))
		for k in segs:
			var p0: = a.lerp(e, float(k) / float(segs))
			var p1: = a.lerp(e, float(k + 1) / float(segs))
			_quad(key, p0, p1, p1 + up, p0 + up, n)
		if redo:
			continue
		quads += 1
		mids.append(mid)
		if house:
			house_quads += 1
		var id: = int(b.get("id", -1))
		_box_faces[id] = int(_box_faces.get(id, 0)) + 1
		if not _chunk_boxes.has(key):
			_chunk_boxes[key] = []
		if not (_chunk_boxes[key] as Array).has(id):
			(_chunk_boxes[key] as Array).append(id)
		if not _box_chunks.has(id):
			_box_chunks[id] = []
		if not (_box_chunks[id] as Array).has(key):
			(_box_chunks[id] as Array).append(key)
		if not touched.has(key):
			touched.append(key)
	return touched




func _quad(key: Vector2i, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: Vector3) -> void :
	var v: PackedVector3Array = _verts[key]
	var m: PackedVector3Array = _norms[key]
	for tri in [[p0, p1, p2], [p0, p2, p3]]:
		var q0: Vector3 = tri[0]
		var q1: Vector3 = tri[1]
		var q2: Vector3 = tri[2]
		if (q1 - q0).cross(q2 - q0).dot(n) > 0.0:
			var t: = q1
			q1 = q2
			q2 = t
		v.append_array([q0, q1, q2])
		m.append_array([n, n, n])
	_verts[key] = v
	_norms[key] = m



func _indoors(p: Vector3) -> bool:
	for bd in _arena.buildings:
		if bd == null or bd.fallen:
			continue
		if bd.contains(p, - INDOORS):
			return true
	return false


func _flush(key: Vector2i) -> void :
	var v: PackedVector3Array = _verts.get(key, PackedVector3Array())
	if v.is_empty():

		var gone: MeshInstance3D = _nodes.get(key)
		if gone != null:
			gone.mesh = null
		return
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = _norms[key]
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: MeshInstance3D = _nodes.get(key)
	if mi == null:
		mi = MeshInstance3D.new()
		mi.name = "Skirt_%d_%d" % [key.x, key.y]
		mi.material_override = _mat


		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(mi)
		_nodes[key] = mi
	mi.mesh = am
