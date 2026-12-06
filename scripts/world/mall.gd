class_name Mall
extends Node3D










































const STOREYS: = 3

const GALLERIA_W: = 18.0

const PLAZA: = 12.0

const WING_WRECK: = 0.32

const RIB_PITCH: = 6.0
const ARCH_RISE: = 3.4

const RIB: = Vector2(0.28, 0.42)
const PURLIN: = 0.16

const GLASS_SHARE: = 0.62

const SHARD_SHARE: = 0.75
const HEAP_SHARE: = 0.35

const PANE_BREAK_R: = 7.0

const FRONT_WALK: = 3.4

const LOW_CUT: = 2.3

const IN_PAD: = 0.4
const OUT_PAD: = 2.5
const HOLD_S: = 1.5

static var off: bool = UserArgs.args.has("--nomalls")

static var roof_always: bool = UserArgs.args.has("--mallroof")

static var live: Array = []



class Plan:

	var rect: = Rect2()

	var long_x: = true
	var galleria: = Rect2()
	var wings: Array[Rect2] = []
	var storeys: = STOREYS
	var seed: = 0

	var mouths: Array[Vector2] = []
	var plazas: Array[Rect2] = []
	var name: = ""





static func layout_for(q: Rect2, toward: Vector2, fore: = PLAZA, storeys: = STOREYS) -> Plan:
	if off:
		return null
	var depth: = PanelLayout.DEPTH + PanelLayout.FACADE_T
	var short_need: = depth * 2.0 + GALLERIA_W

	var long_x: = q.size.x >= q.size.y
	for _turn in 2:
		var long_len: = q.size.x if long_x else q.size.y
		var short_len: = q.size.y if long_x else q.size.x
		var secs: = clampi(int(floor((long_len - fore - PLAZA - 2.0) / PanelLayout.SECTION_L)), 0, 5)
		if short_len >= short_need + 2.0 and secs >= 3:
			break
		long_x = not long_x
	var long_len: = q.size.x if long_x else q.size.y
	var short_len: = q.size.y if long_x else q.size.x
	var secs: = clampi(int(floor((long_len - fore - PLAZA - 2.0) / PanelLayout.SECTION_L)), 0, 5)
	if short_len < short_need + 2.0 or secs < 3:
		return null
	var L: = PanelLayout.length_of(secs)
	var c: = q.get_center()
	var to_u: = (toward.x - c.x) if long_x else (toward.y - c.y)
	var a_lo: = q.position.x if long_x else q.position.y
	var a_hi: = q.end.x if long_x else q.end.y

	var a0: = (a_hi - fore - L) if to_u > 0.0 else (a_lo + fore)
	a0 = clampf(a0, a_lo + 1.0, a_hi - L - 1.0)
	var b_c: = c.y if long_x else c.x
	var b0: = b_c - short_need * 0.5
	var m: = Plan.new()
	m.long_x = long_x
	m.storeys = storeys
	if long_x:
		m.wings.append(Rect2(a0, b0, L, PanelLayout.DEPTH))
		m.wings.append(Rect2(a0, b0 + PanelLayout.DEPTH + PanelLayout.FACADE_T * 2.0 + GALLERIA_W, L, PanelLayout.DEPTH))
		m.galleria = Rect2(a0, b0 + PanelLayout.DEPTH + PanelLayout.FACADE_T, L, GALLERIA_W)
	else:
		m.wings.append(Rect2(b0, a0, PanelLayout.DEPTH, L))
		m.wings.append(Rect2(b0 + PanelLayout.DEPTH + PanelLayout.FACADE_T * 2.0 + GALLERIA_W, a0, PanelLayout.DEPTH, L))
		m.galleria = Rect2(b0 + PanelLayout.DEPTH + PanelLayout.FACADE_T, a0, GALLERIA_W, L)
	m.rect = m.wings[0].merge(m.wings[1])
	var gal: = m.galleria
	for end in 2:
		var at: = (gal.position.x if end == 0 else gal.end.x) if long_x else (gal.position.y if end == 0 else gal.end.y)
		var mouth: = Vector2(at, gal.get_center().y) if long_x else Vector2(gal.get_center().x, at)
		m.mouths.append(mouth)

		var near: = (end == 1) == (to_u > 0.0)
		var deep: = fore if near else PLAZA
		var pz: = Rect2()
		if long_x:
			pz = Rect2(at - deep if end == 0 else at, gal.position.y - 4.0, deep, GALLERIA_W + 8.0)
		else:
			pz = Rect2(gal.position.x - 4.0, at - deep if end == 0 else at, GALLERIA_W + 8.0, deep)
		m.plazas.append(pz)
	return m



static func forecourt(m: Plan) -> Rect2:
	if m.plazas.size() < 2:
		return Rect2()
	return m.plazas[0] if m.plazas[0].get_area() >= m.plazas[1].get_area() else m.plazas[1]





static func plan_on(P: CityPlan, q: Rect2, rng: RandomNumberGenerator, toward: Vector2, storeys: = STOREYS, 
		fore: = PLAZA) -> Plan:
	var m: = layout_for(q, toward, fore, storeys)
	if m == null:
		return null
	var have: = P.sites.size()

	var ok: = P._add_site(m.wings[0], storeys, false) and P._add_site(m.wings[1], storeys, true)
	if not ok:
		while P.sites.size() > have:
			P.sites.pop_back()
		return null
	for k in range(have, P.sites.size()):
		P.sites[k].mall = true
	m.seed = rng.randi() & 2147483647
	SovietCity._occupy(P, m.rect.grow(2.0))
	for pz in m.plazas:
		SovietCity._occupy(P, pz)
	var all: Array = plans_of(P)
	all.append(m)
	P.set_meta(&"malls", all)
	return m



static func plans_of(P) -> Array:
	if P == null or not P.has_meta(&"malls"):
		return []
	return P.get_meta(&"malls")



static func dress_all(arena: Arena, P: CityPlan) -> void :
	live = live.filter( func(g) -> bool: return is_instance_valid(g))
	if off or P == null:
		return
	var t0: = Time.get_ticks_usec()
	var n: = 0
	for pl: Plan in plans_of(P):
		var g: = Mall.new()
		g.name = "Mall%d" % n
		arena.add_child(g)
		g.raise(arena, pl)
		live.append(g)
		n += 1
	if n > 0:
		print("[mall] %d galleria raised: %d boxes, in %.0f ms" % [n, _boxes_total(), (Time.get_ticks_usec() - t0) / 1000.0])


static func _boxes_total() -> int:
	var t: = 0
	for g in live:
		if is_instance_valid(g):
			t += (g as Mall).box_ids.size()
	return t




var plan: Plan = null
var arena: Arena = null

var roof: Node3D = null

var low: Node3D = null
var box_ids: = PackedInt32Array()


var panes: Array = []
var open: = false
var _left_t: = - INF
var _rng: = RandomNumberGenerator.new()

var _drawn: = {}

var _open_bays: Array[Rect2] = []



var _floor_kept: Array[Rect2] = []
var _panes_node: Node3D = null

var panes_drawn: = 0


static var _mats: = {}


static func _mat(kind: String) -> Material:
	if _mats.has(kind):
		return _mats[kind]
	var m: = StandardMaterial3D.new()
	match kind:
		"floor":

			m.albedo_texture = load("res://Assets/Buildings/City/city_concrete_albedo.png")
			m.normal_enabled = true
			m.normal_texture = load("res://Assets/Buildings/City/city_concrete_normal.png")
			m.albedo_color = Color(0.96, 1.0, 1.24)
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(0.22, 0.22, 0.22)
			m.roughness = 0.7
		"floor_desert":

			m.albedo_texture = load("res://Assets/Buildings/City/city_concrete_albedo.png")
			m.normal_enabled = true
			m.normal_texture = load("res://Assets/Buildings/City/city_concrete_normal.png")
			m.albedo_color = Color(1.0, 0.95, 0.88)
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(0.22, 0.22, 0.22)
			m.roughness = 0.75
		"render":
			m.albedo_texture = load("res://Assets/Buildings/City/city_render_albedo.png")
			m.normal_enabled = true
			m.normal_texture = load("res://Assets/Buildings/City/city_render_normal.png")
			m.albedo_color = Color(0.92, 0.9, 0.86)
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(0.3, 0.3, 0.3)
			m.roughness = 0.85
		"steel":
			m.albedo_color = Color(0.3, 0.32, 0.33)
			m.metallic = 0.55
			m.roughness = 0.5
		"glass":


			m.albedo_color = Color(0.46, 0.53, 0.57)
			m.metallic = 0.55
			m.roughness = 0.12
		"glass_dirty":
			m.albedo_color = Color(0.34, 0.34, 0.32)
			m.metallic = 0.2
			m.roughness = 0.6
		"glass_snow":
			m.albedo_color = Color(0.86, 0.88, 0.91)
			m.roughness = 0.85
		"glass_dust":
			m.albedo_color = Color(0.66, 0.58, 0.47)
			m.roughness = 0.85
		"kiosk":
			m.albedo_color = Color(0.55, 0.2, 0.16)
			m.roughness = 0.7
		"kiosk_b":
			m.albedo_color = Color(0.2, 0.33, 0.42)
			m.roughness = 0.7
		"soil":
			m.albedo_color = Color(0.2, 0.16, 0.12)
			m.roughness = 1.0
		"wood":
			m.albedo_color = Color(0.36, 0.26, 0.17)
			m.roughness = 0.9
		"crate":
			m.albedo_color = Color(0.48, 0.39, 0.27)
			m.roughness = 0.95
		"water":
			m.albedo_color = Color(0.1, 0.13, 0.13)
			m.metallic = 0.3
			m.roughness = 0.15
		"dark":
			m.albedo_color = Color(0.17, 0.21, 0.18)
			m.roughness = 0.85
		"cloth_0":
			m.albedo_color = Color(0.58, 0.27, 0.22)
			m.roughness = 1.0
		"cloth_1":
			m.albedo_color = Color(0.28, 0.38, 0.47)
			m.roughness = 1.0
		"cloth_2":
			m.albedo_color = Color(0.55, 0.51, 0.3)
			m.roughness = 1.0
		"rubble":
			m.albedo_texture = load("res://Assets/Buildings/City/city_render_albedo.png")
			m.albedo_color = Color(0.62, 0.6, 0.58)
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(0.6, 0.6, 0.6)
			m.roughness = 1.0
		"shard":
			m.albedo_color = Color(0.7, 0.76, 0.78)
			m.metallic = 0.3
			m.roughness = 0.2
	_mats[kind] = m
	return m


func raise(arena_v: Arena, pl: Plan) -> void :
	arena = arena_v
	plan = pl
	_rng.seed = pl.seed
	low = Node3D.new()
	low.name = "Low"
	add_child(low)
	roof = Node3D.new()
	roof.name = "Roof"
	add_child(roof)
	_floor()
	_columns()
	_islands()
	_fronts()
	_roof()
	_mouths()
	_market()
	_merge()
	_build_panes()



func _u() -> Vector3:
	return Vector3(1, 0, 0) if plan.long_x else Vector3(0, 0, 1)


func _v() -> Vector3:
	return Vector3(0, 0, 1) if plan.long_x else Vector3(1, 0, 0)


func _len() -> float:
	return plan.galleria.size.x if plan.long_x else plan.galleria.size.y


func _wid() -> float:
	return plan.galleria.size.y if plan.long_x else plan.galleria.size.x


func _p(u: float, v: float, y: = 0.0) -> Vector3:
	var o: = Vector3(plan.galleria.position.x, y, plan.galleria.position.y)
	return o + _u() * u + _v() * v




func _box(centre_u: float, centre_v: float, su: float, sv: float, y0: float, h: float, mat: String, solid: = true, 
		parent: Node3D = null) -> void :
	var c: = _p(centre_u, centre_v, y0 + h * 0.5)
	var size: = Vector3(su, h, sv) if plan.long_x else Vector3(sv, h, su)
	_draw(parent == roof and roof != null, mat, Transform3D(Basis.IDENTITY.scaled_local(size.max(Vector3(0.001, 0.001, 0.001))), c))
	if solid:
		var id: = arena.add_box(Vector3(c.x, y0, c.z), size, null, {"dress": false, "fixed": true})
		if id >= 0:
			box_ids.append(id)



func _draw(on_roof: bool, mat: String, xf: Transform3D) -> void :
	var k: = ("roof|" if on_roof else "low|") + mat
	if not _drawn.has(k):
		_drawn[k] = []
	(_drawn[k] as Array).append(xf)





func _merge() -> void :
	var box: = Arena.unit_box()
	for k: String in _drawn:
		var sep: = k.find("|")
		var mi: = _mesh_of(_drawn[k], box)
		mi.name = k.replace("|", "_")
		mi.material_override = _mat(k.substr(sep + 1))
		(roof if k.begins_with("roof|") else low).add_child(mi)
	_drawn.clear()



static var _cube: Array = []





static func _mesh_of(xfs: Array, box: PrimitiveMesh) -> MeshInstance3D:
	if _cube.is_empty():
		_cube = box.get_mesh_arrays()
	var cv: PackedVector3Array = _cube[Mesh.ARRAY_VERTEX]
	var cn: PackedVector3Array = _cube[Mesh.ARRAY_NORMAL]
	var ct: PackedFloat32Array = _cube[Mesh.ARRAY_TANGENT] if _cube[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
	var cuv: PackedVector2Array = _cube[Mesh.ARRAY_TEX_UV] if _cube[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var ci: PackedInt32Array = _cube[Mesh.ARRAY_INDEX]
	var with_t: = ct.size() == cv.size() * 4
	var with_uv: = cuv.size() == cv.size()
	var nv: = cv.size()
	var vs: = PackedVector3Array()
	var ns: = PackedVector3Array()
	var ts: = PackedFloat32Array()
	var uvs: = PackedVector2Array()
	var ids: = PackedInt32Array()
	vs.resize(nv * xfs.size())
	ns.resize(nv * xfs.size())
	ts.resize(nv * 4 * xfs.size())
	uvs.resize(nv * xfs.size())
	ids.resize(ci.size() * xfs.size())
	var k: = 0
	for xf: Transform3D in xfs:
		var base: = k * nv
		for i in nv:
			vs[base + i] = xf * cv[i]
			ns[base + i] = (xf.basis * cn[i]).normalized()
			if with_t:
				var t: = (xf.basis * Vector3(ct[i * 4], ct[i * 4 + 1], ct[i * 4 + 2])).normalized()
				ts[(base + i) * 4] = t.x
				ts[(base + i) * 4 + 1] = t.y
				ts[(base + i) * 4 + 2] = t.z
				ts[(base + i) * 4 + 3] = ct[i * 4 + 3]
			if with_uv:
				uvs[base + i] = cuv[i]
		var ib: = k * ci.size()
		for j in ci.size():
			ids[ib + j] = ci[j] + base
		k += 1
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_TANGENT] = ts if with_t else null
	arr[Mesh.ARRAY_TEX_UV] = uvs if with_uv else null
	arr[Mesh.ARRAY_INDEX] = ids
	var m: = ArrayMesh.new()
	if not xfs.is_empty():
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.mesh = m
	return mi



func _build_panes() -> void :
	if _panes_node != null and is_instance_valid(_panes_node):
		_panes_node.queue_free()
	_panes_node = Node3D.new()
	_panes_node.name = "Panes"
	roof.add_child(_panes_node)
	var by_kind: = {}
	for pn: Array in panes:
		if not bool(pn[2]):
			continue
		var kind: String = pn[3]
		if not by_kind.has(kind):
			by_kind[kind] = []
		(by_kind[kind] as Array).append(pn[0])
	var box: = Arena.unit_box()
	panes_drawn = 0
	for kind: String in by_kind:
		panes_drawn += (by_kind[kind] as Array).size()
		var mi: = _mesh_of(by_kind[kind], box)
		mi.name = kind
		mi.material_override = _mat(kind)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_panes_node.add_child(mi)



func panes_standing() -> int:
	var n: = 0
	for pn: Array in panes:
		if bool(pn[2]):
			n += 1
	return n



func _floor() -> void :
	var pm: = PlaneMesh.new()
	pm.size = Vector2(plan.galleria.size.x, plan.galleria.size.y)
	var mi: = MeshInstance3D.new()
	mi.mesh = pm
	var desert: bool = MapGen.active != null and MapGen.active.biome == MapGen.Biome.DESERT
	mi.material_override = _mat("floor_desert" if desert else "floor")
	mi.position = Vector3(plan.galleria.get_center().x, 0.035, plan.galleria.get_center().y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	low.add_child(mi)



func _columns() -> void :
	var ribs: = _rib_u()
	var w: = _wid()
	for k in range(1, ribs.size() - 1):
		var u: float = ribs[k]
		for v: float in [1.1, w - 1.1]:

			var top: = _wall_top() + ARCH_RISE * sin(PI * v / w) - RIB.y * 0.5
			_box(u, v, 0.55, 0.55, 0.0, LOW_CUT, "steel")
			_box(u, v, 0.55, 0.55, LOW_CUT, top - LOW_CUT, "steel", false, roof)




func _islands() -> void :
	var L: = _len()
	var vm: = _wid() * 0.5
	var n: = maxi(2, int(floor((L - 10.0) / 13.0)))
	var pitch: = (L - 10.0) / float(n)
	var mid: = n / 2
	_floor_kept.clear()
	for k in n:
		var u: = 5.0 + pitch * (float(k) + 0.5)
		var kind: String = "fountain" if k == mid else String(["kiosk", "planter", "escalator", "kiosk", "planter"][(k + plan.seed) % 5])
		match kind:
			"fountain":
				_floor_kept.append(Rect2(u - 2.6, vm - 2.6, 5.2, 5.2))
				_box(u, vm, 5.2, 5.2, 0.0, 0.62, "render")
				_box(u, vm, 4.6, 4.6, 0.62, 0.04, "water", false)
				_box(u, vm, 0.6, 0.6, 0.66, 1.6, "render", false)
			"kiosk":
				var w: = _rng.randf_range(2.4, 3.2)
				_floor_kept.append(Rect2(u - (w + 0.5) * 0.5, vm - 1.55, w + 0.5, 3.1))
				_box(u, vm, w, 2.6, 0.0, 2.55, "kiosk" if _rng.randf() < 0.5 else "kiosk_b")
				_box(u, vm, w + 0.5, 3.1, 2.55, 0.12, "steel", false)
			"planter":
				_floor_kept.append(Rect2(u - 1.7, vm - 3.25, 3.4, 1.3))
				_floor_kept.append(Rect2(u - 1.7, vm + 1.95, 3.4, 1.3))
				_box(u, vm - 2.6, 3.4, 1.3, 0.0, 0.88, "render")
				_box(u, vm - 2.6, 3.1, 1.0, 0.88, 0.06, "soil", false)
				_box(u, vm + 2.6, 3.4, 1.3, 0.0, 0.88, "render")
				_box(u, vm + 2.6, 3.1, 1.0, 0.88, 0.06, "soil", false)
			"escalator":




				_floor_kept.append(Rect2(u - 3.0, vm - 1.45, 6.2, 2.9))
				_box(u, vm - 0.9, 6.0, 1.1, 0.0, 1.05, "steel")
				_box(u, vm + 0.9, 6.0, 1.1, 0.0, 1.05, "steel")
				_beam(_p(u - 3.0, vm, 0.12), _p(u + 2.9, vm, 2.6), 0.6, 0.35, "steel", low)
				_box(u + 2.75, vm, 0.4, 0.5, 0.0, 2.45, "steel", false)




func _fronts() -> void :
	var L: = _len()
	for side in 2:
		var v: = FRONT_WALK + 0.6 if side == 0 else _wid() - FRONT_WALK - 0.6
		var u: = 4.0 + _rng.randf_range(0.0, 3.0)
		while u < L - 4.0:
			var pick: = _rng.randf()
			if pick < 0.35:
				_box(u, v, 1.8, 0.55, 0.0, 0.46, "wood")
			elif pick < 0.55:
				_box(u, v, 0.6, 0.6, 0.0, 0.95, "dark")
			elif pick < 0.72:

				_box(u, v, 0.9, 0.7, 0.0, 0.62, "crate")
				_box(u + 0.08, v - 0.05, 0.62, 0.5, 0.62, 0.48, "crate", false)
			u += _rng.randf_range(5.0, 9.0)



func _wall_top() -> float:
	return float(plan.storeys) * PanelLayout.STOREY_H + PanelLayout.PARAPET_H





func _roof() -> void :
	var y0: = _wall_top()
	var w: = _wid()
	var segs: = 6
	var ribs: = _rib_u()
	var arch: = func(t: float) -> float: return y0 + ARCH_RISE * sin(PI * t)
	var biome: int = MapGen.active.biome if MapGen.active != null else MapGen.Biome.WINTER
	for u: float in ribs:
		for sg in segs:
			var t0: = float(sg) / float(segs)
			var t1: = float(sg + 1) / float(segs)
			_beam(_p(u, t0 * w, arch.call(t0)), _p(u, t1 * w, arch.call(t1)), RIB.x, RIB.y, "steel")

	for sg in range(1, segs):
		var t: = float(sg) / float(segs)
		var y: float = arch.call(t)
		_beam(_p(ribs[0], t * w, y), _p(ribs[ribs.size() - 1], t * w, y), PURLIN, PURLIN, "steel")


	for k in ribs.size() - 1:
		for sg in segs:
			var t0: = float(sg) / float(segs)
			var t1: = float(sg + 1) / float(segs)
			var u0: float = ribs[k] + RIB.x * 0.5 + 0.02
			var u1: float = ribs[k + 1] - RIB.x * 0.5 - 0.02
			if _rng.randf() > GLASS_SHARE:
				_open_bays.append(Rect2(u0, t0 * w, u1 - u0, (t1 - t0) * w))
				continue
			var kind: = "glass"
			var r: = _rng.randf()
			if r < 0.22:
				kind = "glass_dirty"
			elif r < 0.52 and biome == MapGen.Biome.WINTER:
				kind = "glass_snow"
			elif r < 0.42 and biome == MapGen.Biome.DESERT:
				kind = "glass_dust"
			var pa: = _p((u0 + u1) * 0.5, t0 * w, arch.call(t0) + 0.06)
			var pb: = _p((u0 + u1) * 0.5, t1 * w, arch.call(t1) + 0.06)
			_slab(pa, pb, u1 - u0, 0.03, kind)




func _rib_u() -> Array:
	var L: = _len()
	var n: = maxi(1, int(ceil((L - 0.3) / RIB_PITCH)))
	var out: Array = []
	for k in n + 1:
		out.append(lerpf(0.15, L - 0.15, float(k) / float(n)))
	return out




func _beam(a: Vector3, b: Vector3, w: float, h: float, mat: String, parent: Node3D = null) -> void :
	var d: = b - a
	var len: = d.length()
	if len < 0.01:
		return
	var fwd: = d / len
	var side: = fwd.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var up: = side.cross(fwd).normalized()

	_draw(parent == null or parent == roof, mat, Transform3D(Basis(fwd, up, fwd.cross(up)).scaled_local(Vector3(len, h, w)), 
		(a + b) * 0.5))




func _slab(a: Vector3, b: Vector3, span: float, t: float, mat: String) -> void :
	var d: = b - a
	var len: = d.length()
	var across: = d / maxf(len, 0.001)
	var along: = _u()
	var n: = along.cross(across).normalized()
	if n.y < 0.0:
		n = - n
	var xf: = Transform3D(Basis(along, n, along.cross(n)).scaled_local(Vector3(span, t, len)), (a + b) * 0.5)
	panes.append([xf, (a + b) * 0.5, true, mat])




func _mouths() -> void :
	var w: = _wid()
	var y_lint: = PanelLayout.STOREY_H * 1.55
	for end in 2:
		var u: = 0.35 if end == 0 else _len() - 0.35
		_box(u, 0.7, 0.7, 1.4, 0.0, _wall_top(), "render")
		_box(u, w - 0.7, 0.7, 1.4, 0.0, _wall_top(), "render")
		_box(u, w * 0.5, 0.6, w - 2.8, y_lint, 0.7, "render", false, roof)








func _market() -> void :
	var L: = _len()
	var w: = _wid()
	var vm: = w * 0.5
	var n: = maxi(2, int(floor((L - 10.0) / 13.0)))
	var pitch: = (L - 10.0) / float(n)
	for k in n - 1:
		var u: = 5.0 + pitch * float(k + 1)

		_floor_kept.append(Rect2(u - 1.4, vm - 4.6, 2.8, 9.2))
		var pick: = _rng.randf()
		if pick < 0.5:
			for side: float in [-1.0, 1.0]:
				if _rng.randf() < 0.2:
					continue
				var v: = vm + side * 3.3
				_box(u, v, 1.9, 0.8, 0.0, 0.86, "wood")
				for cu: float in [-0.88, 0.88]:
					for cv: float in [-0.34, 0.34]:
						_box(u + cu, v + cv, 0.06, 0.06, 0.86, 1.19, "steel", false)
				_box(u, v, 2.3, 1.4, 2.05, 0.05, "cloth_%d" % (_rng.randi() % 3), false)
		elif pick < 0.75:

			var up_side: = _rng.randf() < 0.5
			var v2: = vm + (3.3 if up_side else -3.3)
			_box(u, v2, 1.9, 0.86, 0.0, 0.8, "wood")
			_box(u + 0.3, v2 + (1.1 if up_side else -1.1), 2.1, 1.2, 0.0, 0.05, "cloth_%d" % (_rng.randi() % 3), false)
		else:

			for j in 4:
				var vj: = vm - 3.6 + float(j) * 2.4
				if j % 2 == 0:
					_box(u + 0.45, vj, 1.0, 1.5, 0.0, 1.0, "crate")
				else:
					_box(u - 0.45, vj, 1.6, 1.5, 0.0, 0.86, "wood")
	var fell: = false
	for bay: Rect2 in _open_bays:
		if bay.position.x < 3.0 or bay.end.x > L - 3.0:
			continue

		if _rng.randf() < SHARD_SHARE:
			for cu in 3:
				for cv in 2:
					if _rng.randf() < 0.45:
						continue
					var cw: = bay.size.x / 3.0
					var ch: = bay.size.y / 2.0
					var sx: = _rng.randf_range(0.25, minf(0.7, cw - 0.2))
					var sz: = _rng.randf_range(0.2, minf(0.5, ch - 0.2))
					var su: = bay.position.x + cw * (float(cu) + 0.5) + _rng.randf_range(-0.5, 0.5) * (cw - sx - 0.1)
					var sv: = bay.position.y + ch * (float(cv) + 0.5) + _rng.randf_range(-0.5, 0.5) * (ch - sz - 0.1)
					_box(su, sv, sx, sz, 0.045, 0.015, "shard", false)

		var bc: = bay.get_center()
		if bc.y < FRONT_WALK + 1.4 or bc.y > w - FRONT_WALK - 1.4 or _rng.randf() > HEAP_SHARE:
			continue
		var hx: = _rng.randf_range(1.4, 2.4)
		var hz: = _rng.randf_range(1.0, 1.6)
		var h: = _rng.randf_range(0.35, 0.65)


		var ju: = _rng.randf_range(-0.5, 0.5)
		var jv: = _rng.randf_range(-0.3, 0.3)
		var jh: = _rng.randf_range(0.3, 0.5)
		var heap: = Rect2(bc.x - hx * 0.5 - 0.6, bc.y - hz * 0.5 - 0.4, hx + 1.2, hz + 0.8)
		var on_kept: = false
		for r: Rect2 in _floor_kept:
			if r.intersects(heap):
				on_kept = true
				break
		if on_kept:
			continue
		_box(bc.x, bc.y, hx, hz, 0.0, h, "rubble")
		_box(bc.x + ju, bc.y + jv, hx * 0.55, hz * 0.6, h * 0.6, jh, "rubble", false)
		if not fell:
			fell = true

			_beam(_p(bc.x - 2.8, bc.y - 1.3, 0.2), _p(bc.x + 0.9, bc.y + 0.5, h + 0.2), RIB.x, RIB.y, "steel", low)







const EVERY: = 12
static var _frame: = 0

static func pump(game) -> bool:
	if live.is_empty() or roof_always or game == null:
		return false

	if not is_instance_valid(live[0]):
		live = live.filter( func(g) -> bool: return is_instance_valid(g))
		if live.is_empty():
			return false
	_frame += 1
	if _frame % EVERY != 0:
		return false
	if game.get("roof_view") == null:
		return false
	var watcher: int = game.roof_view.watcher
	var now: = SimClock.ms() * 0.001
	for g in live:
		if not is_instance_valid(g):
			continue
		var m: Mall = g
		var inside: = false
		var r: = m.plan.galleria.grow(OUT_PAD if m.open else - IN_PAD)
		for s in game.soldiers:
			if s.dead or (watcher >= 0 and s.team != watcher):
				continue
			var p: Vector3 = s.global_position
			if p.y < 2.5 and r.has_point(Vector2(p.x, p.z)):
				inside = true
				break
		if inside:
			m._left_t = now
			m.set_open(true)
		elif m.open and now - m._left_t > HOLD_S:
			m.set_open(false)
	return true


func set_open(on: bool) -> void :
	if on == open:
		return
	open = on
	if roof != null and is_instance_valid(roof):
		roof.visible = not on




static func on_blast(at: Vector3, radius: float) -> void :
	if live.is_empty():
		return
	var reach: = maxf(PANE_BREAK_R, radius * 1.4)
	for g in live:
		if not is_instance_valid(g):
			continue
		var m: Mall = g
		if not m.plan.galleria.grow(reach).has_point(Vector2(at.x, at.z)):
			continue
		var broke: = false
		for pn: Array in m.panes:
			if bool(pn[2]) and (pn[1] as Vector3).distance_to(at) < reach:
				pn[2] = false
				broke = true
		if broke:
			m._build_panes()
