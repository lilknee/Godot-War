class_name ParlGlass
extends IndGlass



























static var parl_on: bool = IndGlass.on and not UserArgs.args.has("--noparlglass")
static var _parl_mat: ShaderMaterial = null

var parl = null
var _verts: = PackedVector3Array()
var _norms: = PackedVector3Array()
var _uvs: = PackedVector2Array()
var _uv2s: = PackedVector2Array()
var _cols: = PackedColorArray()


func setup_parl(p) -> void :
	parl = p
	name = "ParlGlass"
	collision_layer = LAYER
	collision_mask = 0

	_m = null




func add_window(pid: int, ring: Array, fn: Vector3, d: Vector2) -> void :
	if ring.size() < 3:
		return
	var c: = Vector3.ZERO
	for p3: Vector3 in ring:
		c += p3
	c /= float(ring.size())
	var seed_f: = float(pid % 997)
	for i in ring.size():
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % ring.size()]
		_vert(c, fn, d, pid, 0.0, seed_f)
		_vert(a, fn, d, pid, 1.0, seed_f)
		_vert(b, fn, d, pid, 1.0, seed_f)

	var lo: = INF
	var hi: = - INF
	var ylo: = INF
	var yhi: = - INF
	for p3: Vector3 in ring:
		var t: = Vector2(p3.x, p3.z).dot(d)
		lo = minf(lo, t)
		hi = maxf(hi, t)
		ylo = minf(ylo, p3.y)
		yhi = maxf(yhi, p3.y)
	var dd: = Vector3(d.x, 0.0, d.y).normalized()
	var mid: = c - dd * (Vector2(c.x, c.z).dot(d) - (lo + hi) * 0.5)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(maxf(hi - lo, 0.1), maxf(yhi - ylo, 0.1), THICK)
	cs.shape = bs
	cs.transform = Transform3D(Basis(dd, Vector3.UP, dd.cross(Vector3.UP)), Vector3(mid.x, (ylo + yhi) * 0.5, mid.z))
	add_child(cs)
	_piece_of.append(pid)
	_shapes[pid] = cs
	panes += 1



func _vert(p: Vector3, n: Vector3, d: Vector2, pid: int, edge: float, seed_f: float) -> void :
	_verts.append(p)
	_norms.append(n)
	_uvs.append(Vector2(Vector2(p.x, p.z).dot(d), p.y))
	_uv2s.append(Vector2(seed_f, 0.0))
	_cols.append(Color(float(pid & 255) / 255.0, float((pid >> 8) & 255) / 255.0, edge, 1.0))



func finish_parl(row: int) -> bool:
	if _verts.is_empty() or panes == 0:
		return false
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _verts
	arr[Mesh.ARRAY_NORMAL] = _norms
	arr[Mesh.ARRAY_TEX_UV] = _uvs
	arr[Mesh.ARRAY_TEX_UV2] = _uv2s
	arr[Mesh.ARRAY_COLOR] = _cols
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_verts = PackedVector3Array()
	_norms = PackedVector3Array()
	_uvs = PackedVector2Array()
	_uv2s = PackedVector2Array()
	_cols = PackedColorArray()
	_mi = MeshInstance3D.new()
	_mi.name = "Panes"
	_mi.mesh = mesh
	_mi.material_override = parl_material()
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.set_instance_shader_parameter(&"parl_row", float(row))
	_mi.set_instance_shader_parameter(&"cut_y", 100000.0)
	add_child(_mi)
	return true



func set_cut(y: float) -> void :
	if _mi != null and is_instance_valid(_mi):
		_mi.set_instance_shader_parameter(&"cut_y", y)




func shatter(idx: int, at: Vector3, dir: Vector3) -> void :
	if idx < 0 or idx >= _piece_of.size() or parl == null or not is_instance_valid(parl):
		return
	var pid: = _piece_of[idx]
	if not parl.break_glass(pid):
		return
	by_rounds += 1

	if Net.tells():
		load(parl.NET_PARL).tell_glass(parl, PackedInt32Array([pid]))
	var g = parl.game()
	if g == null or not is_instance_valid(g):
		return
	burst(g, at, dir)



static func parl_material() -> ShaderMaterial:
	if _parl_mat != null:
		return _parl_mat
	var m: = ShaderMaterial.new()
	m.shader = load("res://shaders/parl_glass.gdshader")
	m.set_shader_parameter("piece_state", ParlTiles.state())


	m.render_priority = -105
	_parl_mat = m
	return m
