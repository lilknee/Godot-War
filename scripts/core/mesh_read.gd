class_name MeshRead
extends RefCounted



















static var refused: = false
static var _attached: = false
static var _logger: Logger = null

static var skipped: = 0












static var held_on: = not UserArgs.args.has("--oldmeshread")

static var read_backs: = 0
static var held_hits: = 0
static var held_arrays: = 0

static var read_us: = 0
static var merge_us: = 0
static var _held: Dictionary = {}
static var _held_verts: = 0
static var _held_lock: = Mutex.new()

const HELD_MAX_VERTS: = 300000


static var who_on: = UserArgs.args.has("--meshwho")
static var _who: Dictionary = {}


static func old() -> bool:
	return UserArgs.args.has("--oldreadback")



static func attach() -> void :
	if _attached or old():
		return
	_attached = true
	if UserArgs.args.has("--refusedstage"):
		refused = true
	_logger = Watch.new()
	OS.add_logger(_logger)



static func can(mesh: Mesh, s: int) -> bool:
	if mesh == null or s < 0 or s >= mesh.get_surface_count():
		return false
	if not refused or old():
		return true
	var d: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), s)
	if whole(d):
		return true
	skipped += 1
	if skipped == 1 or skipped % 100 == 0:
		print("[readback] %d surface(s) left out of a merge: the card refused their buffers" % skipped)
	return false



static func whole(d: Dictionary) -> bool:
	if d.is_empty():
		return false
	var fmt: = int(d.get("format", 0))
	if int(d.get("vertex_count", 0)) > 0 and (d.get("vertex_data", PackedByteArray()) as PackedByteArray).is_empty():
		return false
	if int(d.get("index_count", 0)) > 0 and (d.get("index_data", PackedByteArray()) as PackedByteArray).is_empty():
		return false
	var attr: = Mesh.ARRAY_FORMAT_COLOR | Mesh.ARRAY_FORMAT_TEX_UV | Mesh.ARRAY_FORMAT_TEX_UV2\
	| Mesh.ARRAY_FORMAT_CUSTOM0 | Mesh.ARRAY_FORMAT_CUSTOM1 | Mesh.ARRAY_FORMAT_CUSTOM2 | Mesh.ARRAY_FORMAT_CUSTOM3
	if fmt & attr and (d.get("attribute_data", PackedByteArray()) as PackedByteArray).is_empty():
		return false
	if fmt & (Mesh.ARRAY_FORMAT_BONES | Mesh.ARRAY_FORMAT_WEIGHTS)\
	and (d.get("skin_data", PackedByteArray()) as PackedByteArray).is_empty():
		return false
	return true



static func arrays(mesh: Mesh, s: int) -> Array:
	if can(mesh, s):
		if held_on and mesh is ArrayMesh:
			var arr: = _held_of(mesh as ArrayMesh, s)
			if not arr.is_empty():
				return arr.duplicate()
		read_backs += 1
		var t0: = Time.get_ticks_usec()
		var got: = mesh.surface_get_arrays(s)
		var dt: = Time.get_ticks_usec() - t0
		read_us += dt
		if who_on:
			_note(dt)
		return got
	return empty()



static func empty() -> Array:
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	a[Mesh.ARRAY_NORMAL] = PackedVector3Array()
	a[Mesh.ARRAY_TANGENT] = PackedFloat32Array()
	a[Mesh.ARRAY_COLOR] = PackedColorArray()
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	a[Mesh.ARRAY_TEX_UV2] = PackedVector2Array()
	a[Mesh.ARRAY_BONES] = PackedInt32Array()
	a[Mesh.ARRAY_WEIGHTS] = PackedFloat32Array()
	a[Mesh.ARRAY_INDEX] = PackedInt32Array()
	return a



static func append(st: SurfaceTool, mesh: Mesh, s: int, xf: Transform3D) -> bool:
	if not can(mesh, s):
		return false
	var t0: = Time.get_ticks_usec()
	if held_on and mesh is ArrayMesh:
		var am: = mesh as ArrayMesh
		var arr: = _held_of(am, s)
		if not arr.is_empty():
			_append_held(st, arr, am.surface_get_primitive_type(s), xf)
			merge_us += Time.get_ticks_usec() - t0
			return true
	read_backs += 1
	st.append_from(mesh, s, xf)
	var dt: = Time.get_ticks_usec() - t0
	read_us += dt
	merge_us += dt
	if who_on:
		_note(dt)
	return true




static func append_arrays(st: SurfaceTool, arrs: Array, xf: Transform3D, 
		prim: int = Mesh.PRIMITIVE_TRIANGLES) -> bool:
	if arrs.size() != Mesh.ARRAY_MAX or arrs[Mesh.ARRAY_VERTEX] == null:
		return false
	held_arrays += 1
	var t0: = Time.get_ticks_usec()
	_append_held(st, arrs, prim, xf)
	merge_us += Time.get_ticks_usec() - t0
	return true


static func _append_held(st: SurfaceTool, arrs: Array, prim: int, xf: Transform3D) -> bool:
	var h: = Held.new()
	h.arrs = arrs
	h.prim = prim
	st.append_from(h, 0, xf)
	return true




static func keep(mesh: ArrayMesh, s: int, arrs: Array) -> void :
	if not held_on or mesh == null or s < 0 or s >= mesh.get_surface_count() or arrs.size() != Mesh.ARRAY_MAX:
		return
	var n: = mesh.surface_get_array_len(s)
	var ni: = mesh.surface_get_array_index_len(s)
	var key: = "%d:%d" % [mesh.get_instance_id(), s]
	_held_lock.lock()
	if _held_verts + n > HELD_MAX_VERTS:
		_held.clear()
		_held_verts = 0
	_held[key] = [arrs, n, ni]
	_held_verts += n
	_held_lock.unlock()




static func _held_of(mesh: ArrayMesh, s: int) -> Array:
	var n: = mesh.surface_get_array_len(s)
	var ni: = mesh.surface_get_array_index_len(s)
	var key: = "%d:%d" % [mesh.get_instance_id(), s]
	_held_lock.lock()
	var e: Array = _held.get(key, [])
	_held_lock.unlock()
	if e.size() == 3 and int(e[1]) == n and int(e[2]) == ni:
		held_hits += 1
		return e[0]
	read_backs += 1
	var t0: = Time.get_ticks_usec()
	var arr: = mesh.surface_get_arrays(s)
	read_us += Time.get_ticks_usec() - t0
	if arr.size() != Mesh.ARRAY_MAX:
		return []
	_held_lock.lock()
	if _held_verts + n > HELD_MAX_VERTS:
		_held.clear()
		_held_verts = 0
	_held[key] = [arr, n, ni]
	_held_verts += n
	_held_lock.unlock()
	return arr



static func _note(us: int) -> void :
	if OS.get_thread_caller_id() != OS.get_main_thread_id():
		return
	var key: = "?"
	for bt in Engine.capture_script_backtraces():
		for i in bt.get_frame_count():
			var f: = bt.get_frame_file(i)
			if f != "" and not f.ends_with("mesh_read.gd"):
				key = "%s:%d" % [f.get_file(), bt.get_frame_line(i)]
				break
		if key != "?":
			break
	var e: Array = _who.get(key, [0, 0])
	_who[key] = [int(e[0]) + 1, int(e[1]) + us]



static func who_line() -> String:
	var keys: = _who.keys()
	keys.sort_custom( func(a, b) -> bool: return int(_who[a][1]) > int(_who[b][1]))
	var parts: = PackedStringArray()
	for k in keys.slice(0, 12):
		parts.append("%s %d x %.0f ms" % [k, int(_who[k][0]), int(_who[k][1]) / 1000.0])
	_who.clear()
	return ", ".join(parts)




static func held_line() -> String:
	var t: = "%d read back, %d from memory, %d built in memory; the reads %.1f ms, the merges %.1f ms" % [
		read_backs, held_hits, held_arrays, read_us / 1000.0, merge_us / 1000.0]
	read_backs = 0
	held_hits = 0
	held_arrays = 0
	read_us = 0
	merge_us = 0
	return t




class Held extends Mesh:
	var arrs: Array = []
	var prim: int = Mesh.PRIMITIVE_TRIANGLES

	func _get_surface_count() -> int:
		return 1

	func _surface_get_array_len(_index: int) -> int:
		var v: Variant = arrs[Mesh.ARRAY_VERTEX] if arrs.size() == Mesh.ARRAY_MAX else null
		return (v as PackedVector3Array).size() if v != null else 0

	func _surface_get_array_index_len(_index: int) -> int:
		var ix: Variant = arrs[Mesh.ARRAY_INDEX] if arrs.size() == Mesh.ARRAY_MAX else null
		return (ix as PackedInt32Array).size() if ix != null else 0

	func _surface_get_arrays(_index: int) -> Array:
		return arrs

	func _surface_get_blend_shape_arrays(_index: int) -> Array[Array]:
		return []

	func _surface_get_lods(_index: int) -> Dictionary:
		return {}

	func _surface_get_format(_index: int) -> int:
		return 0

	func _surface_get_primitive_type(_index: int) -> int:
		return prim

	func _surface_set_material(_index: int, _material: Material) -> void :
		pass

	func _surface_get_material(_index: int) -> Material:
		return null

	func _get_blend_shape_count() -> int:
		return 0

	func _get_blend_shape_name(_index: int) -> StringName:
		return &""

	func _set_blend_shape_name(_index: int, _name: StringName) -> void :
		pass

	func _get_aabb() -> AABB:
		return AABB()



class Watch extends Logger:
	func _log_message(message: String, error: bool) -> void :
		if error and not MeshRead.refused and _is_refusal(message):
			MeshRead.refused = true

	func _log_error(_function: String, _file: String, _line: int, code: String, 
			rationale: String, _editor_notify: bool, _error_type: int, 
			_script_backtraces: Array[ScriptBacktrace]) -> void :
		if not MeshRead.refused and (_is_refusal(rationale) or _is_refusal(code)):
			MeshRead.refused = true

	static func _is_refusal(m: String) -> bool:
		return m.contains("Can't create buffer") or m.contains("VkResult error -2")\
		or m.contains("ERROR_OUT_OF_DEVICE_MEMORY") or m.contains("out of device memory")
