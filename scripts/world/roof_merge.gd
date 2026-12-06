class_name RoofMerge
extends RefCounted
















































const LAYER_DRAWN: = 1





var _building: WeakRef = null
var arena: Node = null

var at: = Vector3.ZERO


var pieces: Array = []
var twins: Array = []

var node: MeshInstance3D = null
var shade: MeshInstance3D = null

var order: Array = []
var _shadow_mat: Material = null



var _cache: = {}
var _dirty: = false
var _done: = false

var _ghost: = false

var _shade_off: = false


static var built: = 0
static var build_usec: = 0
static var rebuilt: = 0
static var rebuild_usec: = 0


func setup(arena_: Node, b, at_: Vector3, shadow_mat: Material) -> void :
	arena = arena_
	_building = weakref(b)
	at = at_
	_shadow_mat = shadow_mat



func add(piece: MeshInstance3D, twin: MeshInstance3D = null) -> void :
	pieces.append(piece)
	twins.append(twin)
	piece.set_meta(&"roof_merge", self)
	piece.tree_exiting.connect(_on_exit.bind(piece))




func lift_by(dy: float) -> void :
	var up: = Vector3(0.0, dy, 0.0)
	at += up
	if node != null and is_instance_valid(node):
		node.position += up
	if shade != null and is_instance_valid(shade):
		shade.position += up



func build() -> void :
	var t0: = Time.get_ticks_usec()
	for i in pieces.size():
		_remember(pieces[i], twins[i])
	var xform: = Transform3D(Basis.IDENTITY, at)
	node = arena.add_mesh(_colour_mesh(), xform)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.set_meta(&"roof_merge", self)
	var shadow: = _shadow_mesh()
	if shadow.get_surface_count() > 0:
		shade = arena.add_mesh(shadow, xform)
		shade.material_override = _shadow_mat
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		shade.set_meta(&"roof_merge", self)
	for i in pieces.size():
		_hide(pieces[i], twins[i])
	var b = _building.get_ref()
	if b != null:
		b.roof_merges.append(self)
	built += 1
	build_usec += Time.get_ticks_usec() - t0





func release_piece(piece: MeshInstance3D) -> void :
	var i: = pieces.find(piece)
	if i < 0:
		return
	_show(piece, twins[i])
	pieces.remove_at(i)
	twins.remove_at(i)
	_cache.erase(piece)
	_mark()




func release_all() -> void :
	for i in pieces.size():
		if is_instance_valid(pieces[i]):
			_show(pieces[i], twins[i])
	pieces.clear()
	twins.clear()
	_cache.clear()
	_free_drawing()




func set_ghost(ghost: bool) -> void :
	if ghost == _ghost or _done:
		return
	_ghost = ghost
	for p in pieces:
		if is_instance_valid(p):
			p.layers = LAYER_DRAWN if ghost else 0
	if node != null and is_instance_valid(node):
		node.visible = not ghost




func set_shade(on: bool) -> void :
	_shade_off = not on
	if shade != null and is_instance_valid(shade) and shade.visible != on:
		shade.visible = on



func _hide(piece, twin) -> void :
	if is_instance_valid(piece) and not _ghost:
		piece.layers = 0
	if twin != null and is_instance_valid(twin):
		twin.visible = false


func _show(piece, twin) -> void :
	if is_instance_valid(piece):
		piece.layers = LAYER_DRAWN
		if piece.has_meta(&"roof_merge"):
			piece.remove_meta(&"roof_merge")
	if twin != null and is_instance_valid(twin):
		twin.visible = true



func _on_exit(_piece: MeshInstance3D) -> void :
	_mark()


func _mark() -> void :
	if _dirty or _done:
		return
	_dirty = true
	_rebuild.call_deferred()


func _rebuild() -> void :
	_dirty = false
	if _done or node == null or not is_instance_valid(node) or not node.is_inside_tree():
		return
	var t0: = Time.get_ticks_usec()
	var keep: Array = []
	var keep_t: Array = []
	for i in pieces.size():





		var p = pieces[i]
		if is_instance_valid(p) and p.is_inside_tree() and p.has_meta(&"roof_merge"):
			keep.append(p)
			keep_t.append(twins[i])
		else:
			_cache.erase(p)
	pieces = keep
	twins = keep_t
	if pieces.is_empty():
		_free_drawing()
		return
	node.mesh = _colour_mesh()
	if shade != null and is_instance_valid(shade):
		var shadow: = _shadow_mesh()
		if shadow.get_surface_count() > 0:
			shade.mesh = shadow
		else:
			shade.queue_free()
			shade = null
	rebuilt += 1
	rebuild_usec += Time.get_ticks_usec() - t0


func _free_drawing() -> void :
	_done = true
	var b = _building.get_ref() if _building != null else null
	if b != null and b.roof_merges.has(self):
		b.roof_merges.erase(self)
	if node != null and is_instance_valid(node):
		node.queue_free()
	node = null
	if shade != null and is_instance_valid(shade):
		shade.queue_free()
	shade = null



func _remember(piece: MeshInstance3D, twin: MeshInstance3D) -> void :
	var out: Array = []
	var mesh: Mesh = piece.mesh
	if mesh != null:
		for s in mesh.get_surface_count():
			var mat: Material = piece.material_override
			if mat == null:
				mat = mesh.surface_get_material(s)
			if not order.has(mat):
				order.append(mat)
			out.append([mat, mesh, s, (mesh.surface_get_format(s) & Mesh.ARRAY_FORMAT_COLOR) != 0])
	var entry: = {"colour": out, "shadow": []}
	if twin != null and is_instance_valid(twin) and twin.mesh != null:
		for s in twin.mesh.get_surface_count():
			entry.shadow.append([twin.mesh, s])
	_cache[piece] = entry



func _colour_mesh() -> ArrayMesh:
	var by_mat: = {}
	for p in pieces:
		var entry: Dictionary = _cache.get(p, {})
		for row in entry.get("colour", []):
			var mat: Material = row[0]
			if not by_mat.has(mat):
				by_mat[mat] = []
			(by_mat[mat] as Array).append(row.slice(1))
	var mesh: = ArrayMesh.new()
	for mat in order:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, merged(by_mat.get(mat, [])))
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
	return mesh



func _shadow_mesh() -> ArrayMesh:
	var parts: Array = []
	for p in pieces:
		var entry: Dictionary = _cache.get(p, {})
		for row in entry.get("shadow", []):
			parts.append([row[0], row[1], false])
	var mesh: = ArrayMesh.new()
	if parts.is_empty():
		return mesh
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, merged(parts))
	return mesh







static func merged(rows: Array) -> Array:
	if rows.is_empty():
		return concat([])
	var tinted: bool = rows[0][2]
	var same: = true
	for row in rows:
		if bool(row[2]) != tinted:
			same = false
			break
	if not same:
		var parts: Array = []
		for row in rows:
			parts.append(MeshRead.arrays((row[0] as Mesh), row[1]))
		return concat(parts)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in rows:
		MeshRead.append(st, row[0] as Mesh, row[1], Transform3D.IDENTITY)
	return st.commit_to_arrays()







static func concat(parts: Array) -> Array:
	var out: = []
	out.resize(Mesh.ARRAY_MAX)
	if parts.is_empty():
		out[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])
		out[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP])
		out[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
		return out
	var has_normal: = false
	var has_tangent: = false
	var has_color: = false
	var has_uv: = false
	var has_uv2: = false
	for arr in parts:
		has_normal = has_normal or arr[Mesh.ARRAY_NORMAL] != null
		has_tangent = has_tangent or arr[Mesh.ARRAY_TANGENT] != null
		has_color = has_color or arr[Mesh.ARRAY_COLOR] != null
		has_uv = has_uv or arr[Mesh.ARRAY_TEX_UV] != null
		has_uv2 = has_uv2 or arr[Mesh.ARRAY_TEX_UV2] != null
	var vs: = PackedVector3Array()
	var ns: = PackedVector3Array()
	var ts: = PackedFloat32Array()
	var cs: = PackedColorArray()
	var uvs: = PackedVector2Array()
	var uv2s: = PackedVector2Array()
	var ids: = PackedInt32Array()
	for arr in parts:
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var n: = v.size()
		var base: = vs.size()
		vs.append_array(v)
		if has_normal:
			if arr[Mesh.ARRAY_NORMAL] != null:
				ns.append_array(arr[Mesh.ARRAY_NORMAL])
			else:
				var fill: = PackedVector3Array()
				fill.resize(n)
				fill.fill(Vector3.UP)
				ns.append_array(fill)
		if has_tangent:
			if arr[Mesh.ARRAY_TANGENT] != null:
				ts.append_array(arr[Mesh.ARRAY_TANGENT])
			else:
				var fill: = PackedFloat32Array()
				fill.resize(n * 4)
				for k in n:
					fill[k * 4] = 1.0
					fill[k * 4 + 3] = 1.0
				ts.append_array(fill)
		if has_color:
			if arr[Mesh.ARRAY_COLOR] != null:
				cs.append_array(arr[Mesh.ARRAY_COLOR])
			else:
				var fill: = PackedColorArray()
				fill.resize(n)
				fill.fill(Color.WHITE)
				cs.append_array(fill)
		if has_uv:
			if arr[Mesh.ARRAY_TEX_UV] != null:
				uvs.append_array(arr[Mesh.ARRAY_TEX_UV])
			else:
				var fill: = PackedVector2Array()
				fill.resize(n)
				uvs.append_array(fill)
		if has_uv2:
			if arr[Mesh.ARRAY_TEX_UV2] != null:
				uv2s.append_array(arr[Mesh.ARRAY_TEX_UV2])
			else:
				var fill: = PackedVector2Array()
				fill.resize(n)
				uv2s.append_array(fill)
		var idx: Variant = arr[Mesh.ARRAY_INDEX]
		if idx != null:
			var src: PackedInt32Array = idx
			if base == 0:
				ids.append_array(src)
			else:
				var off: = PackedInt32Array()
				off.resize(src.size())
				for k in src.size():
					off[k] = src[k] + base
				ids.append_array(off)
		else:
			for k in n:
				ids.append(base + k)
	out[Mesh.ARRAY_VERTEX] = vs
	if has_normal:
		out[Mesh.ARRAY_NORMAL] = ns
	if has_tangent:
		out[Mesh.ARRAY_TANGENT] = ts
	if has_color:
		out[Mesh.ARRAY_COLOR] = cs
	if has_uv:
		out[Mesh.ARRAY_TEX_UV] = uvs
	if has_uv2:
		out[Mesh.ARRAY_TEX_UV2] = uv2s
	out[Mesh.ARRAY_INDEX] = ids
	return out
