class_name RoomHouse
extends RefCounted

















static var off: bool = UserArgs.args.has("--oldhouseroom")

const REAL: = preload("res://scripts/world/room_real.gd")
const HKIT: = preload("res://scripts/world/house_kit.gd")
const HOUSE_DEAL: = preload("res://scripts/world/house_deal.gd")
const CUT_CLEAN: = preload("res://scripts/world/cut_clean.gd")
const SHADER: = "res://shaders/room_house.gdshader"

const WORN: = 0.72



class Look:
	var b = null
	var kit = null
	var dressed: = false

	var mats: = {}
	var src: = {}

	var own: Array = []
	var own_ids: = {}
	var shapes: = -1
	var parts_n: = -1
	var recs_n: = -1


static var _looks: = {}

static var opened: = 0
static var faces_worn: = 0



static func can() -> bool:
	return not off and REAL.on()


static func wanted(b) -> bool:
	return not off and REAL.on() and b != null and not b.fallen and bool(b.get("is_vhouse"))



static func down(c, arena) -> void :
	if c == null or arena == null or not wanted(c.b):
		return
	var lk: = Look.new()
	lk.b = c.b
	_looks[c.b.get_instance_id()] = lk
	var k = HKIT.new()
	k.name = "HouseKit"
	arena.add_child(k)
	lk.kit = k
	k.start(c.b, arena)
	REAL.house(c.b.get_instance_id(), k)
	opened += 1
	keep(c, arena)



static func keep(c, arena) -> void :
	if c == null or arena == null:
		return
	var lk: Look = _looks.get(c.b.get_instance_id())
	if lk == null or REAL.state != REAL.Load.READY:
		return
	if lk.dressed and lk.shapes == int(arena.shape_changes) and lk.parts_n == (c.b.inside_parts as Array).size()\
	and lk.recs_n == (c.recs as Array).size():
		return
	_dress(c, lk)
	lk.dressed = true
	lk.shapes = int(arena.shape_changes)
	lk.parts_n = (c.b.inside_parts as Array).size()
	lk.recs_n = (c.recs as Array).size()



static func up(c) -> void :
	if c == null or c.b == null:
		return
	var id: int = c.b.get_instance_id()
	var lk: Look = _looks.get(id)
	if lk == null:
		return
	_looks.erase(id)
	REAL.house_closed(id)
	for e: Array in lk.own:
		if is_instance_valid(e[0]):
			(e[0] as GeometryInstance3D).material_override = e[1]

	for n in c.b.inside_parts:
		if is_instance_valid(n) and n is GeometryInstance3D and lk.src.has((n as GeometryInstance3D).material_override):
			(n as GeometryInstance3D).material_override = lk.src[(n as GeometryInstance3D).material_override]
	if lk.kit != null and is_instance_valid(lk.kit):
		lk.kit.finish()
		lk.kit.queue_free()



static func any(arena) -> bool:
	if arena == null or not can():
		return false
	for b in arena.buildings:
		if b != null and not b.fallen and bool(b.get("is_vhouse")):
			return true
	return false






static func warm(holder: Node3D, arena) -> void :
	var m: = ShaderMaterial.new()
	m.shader = load(SHADER)
	for k in 2:
		var mi: MeshInstance3D = Arena.box_mesh_instance(Vector3(0.02, 0.02, 0.02), Vector3(0.1 * float(k), 0.0, 0.0))
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if k == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		holder.add_child(mi)
	_warm_cut(holder, arena)



static var cuts_warmed: = 0
const HOUSES_WARMED: = 24


static func _warm_cut(holder: Node3D, arena) -> void :
	if arena == null or not WallCut.on:
		return
	var seen: = {}
	var houses: = 0
	var last: WallCut.Cut = null
	for b in arena.buildings:
		if b == null or b.fallen or not bool(b.get("is_vhouse")):
			continue
		houses += 1
		if houses > HOUSES_WARMED:
			break
		var c: = WallCut.Cut.new()
		c.b = b
		c.y = 100000.0
		c.frame = WallCut._frame_of(b, arena)
		last = c
		for n in WallCut._house_nodes(c, arena):
			var mi: = n as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var closed: = Arena.is_box_mesh(mi)
			for i in mi.mesh.get_surface_count():
				var src: Material = mi.material_override
				if src == null:
					src = mi.get_surface_override_material(i)
				if src == null:
					src = mi.mesh.surface_get_material(i)
				var sm: = src as ShaderMaterial
				var what = sm.shader.get_instance_id() if sm != null and sm.shader != null else (1 if closed else 0)
				var fmt: int = (mi.mesh as ArrayMesh).surface_get_format(i) if mi.mesh is ArrayMesh else -1
				var key: = [what, closed, fmt, mi.cast_shadow]
				if src == null or seen.has(key):
					continue
				seen[key] = true
				var t: = WallCut._twin(c, src, closed)
				if t == null:
					continue
				var q: = MeshInstance3D.new()
				q.mesh = mi.mesh
				q.material_override = t
				q.cast_shadow = mi.cast_shadow
				q.scale = Vector3(0.002, 0.002, 0.002)
				holder.add_child(q)
				cuts_warmed += 1
	if last == null or not VillageHouseKit.ready():
		return

	var mods: Array = ["vh_window", "vh_panel", "vh_panel_s", "vh_door_low", "vh_door_tall"]
	for k in mods.size() + 1:
		var leaf: bool = k == mods.size()
		var mesh: Mesh = CUT_CLEAN.cut_mesh(last, VillageDoors.leaf_mesh() if leaf else VillageHouseKit._module(mods[k]), 100000.0)
		if mesh == null:
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = not leaf
		mm.mesh = mesh
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D(Basis.IDENTITY.scaled(Vector3(0.002, 0.002, 0.002)), Vector3.ZERO))
		if not leaf:
			mm.set_instance_color(0, Color.WHITE)
		var mmi: = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		holder.add_child(mmi)
		cuts_warmed += 1
	var cap: = MeshInstance3D.new()
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [Vector3.ZERO, Vector3(0.002, 0.0, 0.0), Vector3(0.0, 0.0, 0.002)]:
		st.set_normal(Vector3.UP)
		st.add_vertex(v)
	cap.mesh = st.commit()
	cap.material_override = CUT_CLEAN.material()
	cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(cap)





static func _dress(c, lk: Look) -> void :
	var b = c.b
	for n in b.inside_parts:
		if not is_instance_valid(n) or not (n is GeometryInstance3D):
			continue
		var gi: = n as GeometryInstance3D
		if gi.has_meta(&"room_face"):
			var m: Array = gi.get_meta(&"room_face")
			if lk.src.has(gi.material_override):
				_remember(c, lk, gi, lk.src[gi.material_override])
				continue

			var ab: AABB = gi.global_transform * gi.get_aabb()
			var run: = Vector3(1, 0, 0) if absf((m[0] as Vector3).z) > 0.5 else Vector3(0, 0, 1)
			var mid: = ab.get_center() + (m[0] as Vector3) * 0.34
			var half: = ab.size.dot(run) * 0.5
			var ra: = -1
			var rz: = -1

			for q in 9:
				var at: = _room_of(b, mid + run * (half * (float(q) - 4.0) / 4.0))
				if at >= 0:
					if ra < 0:
						ra = at
					rz = at
			if ra < 0:
				continue
			var src: Material = _own_of(c, gi)
			var mat: = _wall_mat(c, lk, ra, rz, int(m[1]), src, run)
			if mat == null:
				continue
			_remember(c, lk, gi, src)
			gi.material_override = mat
			faces_worn += 1
		elif gi.has_meta(&"room_floor"):
			if lk.src.has(gi.material_override):
				continue
			var fm: = _floor_mat(c, lk, int(gi.get_meta(&"room_floor")), gi.material_override)
			if fm == null:
				continue
			_remember(c, lk, gi, gi.material_override)
			gi.material_override = fm



static func _own_of(c, gi: GeometryInstance3D) -> Material:
	if c.worn.has(gi.get_instance_id()):
		return c.src_of.get(gi.material_override, gi.material_override)
	return gi.material_override



static func _remember(c, lk: Look, gi: GeometryInstance3D, src: Material) -> void :
	var id: = gi.get_instance_id()
	if c.worn.has(id) or lk.own_ids.has(id):
		return
	lk.own_ids[id] = true
	lk.own.append([gi, src])


static func _room_of(b, p: Vector3) -> int:
	var q: = Vector2(p.x, p.z)
	for i in b.rooms.size():
		if (b.rooms[i].rect as Rect2).grow(0.3).has_point(q):
			return i
	return -1


static func _base(c, lk: Look, ri: int) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = load(SHADER)
	m.set_shader_parameter("rooms_albedo", REAL.res["rooms_albedo"])
	m.set_shader_parameter("rooms_normal", REAL.res["rooms_normal"])
	m.set_shader_parameter("rooms_metres", REAL._metres())
	m.set_shader_parameter("h_cut_y", c.y)
	c.take(m, &"h_cut_y", &"h_cut_soft", c.y)
	m.set_shader_parameter("h_base_y", float(c.b.centre.y) + HouseInside.FLOOR_TOP)
	var f: Rect2 = HOUSE_DEAL.faces(c.b.wings, c.b.rooms[ri].rect)
	m.set_shader_parameter("h_room", Vector4(f.position.x, f.position.y, f.end.x, f.end.y))
	var lo: Dictionary = HOUSE_DEAL.look_of(c.b, ri)
	m.set_shader_parameter("h_level", int(lo.level))
	m.set_shader_parameter("h_rid", float(lo.rid))
	m.set_shader_parameter("rooms_worn", WORN)
	return m


static func _v(col: Color) -> Vector3:
	return Vector3(col.r, col.g, col.b)


static func _wall_mat(c, lk: Look, ri: int, rz: int, band: int, src: Material, run: Vector3) -> ShaderMaterial:
	var key: = Vector3i(ri, rz, band + (4 if run.x > 0.5 else 0))
	if lk.mats.has(key):
		return lk.mats[key]
	var m: = _base(c, lk, ri)
	var lo: Dictionary = HOUSE_DEAL.look_of(c.b, ri)
	if rz != ri:
		var hi: Dictionary = HOUSE_DEAL.look_of(c.b, rz)
		var fa: Rect2 = HOUSE_DEAL.faces(c.b.wings, c.b.rooms[ri].rect)
		var fz: Rect2 = HOUSE_DEAL.faces(c.b.wings, c.b.rooms[rz].rect)
		var at: = (fa.end.x + fz.position.x) * 0.5 if run.x > 0.5 else (fa.end.y + fz.position.y) * 0.5
		m.set_shader_parameter("h_split_at", at)
		m.set_shader_parameter("h_look_b", int(hi.wall))
		m.set_shader_parameter("h_look_hi_b", int(hi.wall_hi))
		m.set_shader_parameter("h_paint_b", _v(hi.paint))
		m.set_shader_parameter("h_paint_hi_b", _v(hi.paint_hi))
		m.set_shader_parameter("h_level_b", int(hi.level))
		m.set_shader_parameter("h_rid_b", float(hi.rid))
		m.set_shader_parameter("h_room_b", Vector4(fz.position.x, fz.position.y, fz.end.x, fz.end.y))
	m.set_shader_parameter("h_look", int(lo.wall))
	m.set_shader_parameter("h_look_hi", int(lo.wall_hi))
	m.set_shader_parameter("h_paint", _v(lo.paint))
	m.set_shader_parameter("h_paint_hi", _v(lo.paint_hi))
	m.set_shader_parameter("h_dado", float(lo.dado) - HouseInside.FLOOR_TOP)
	m.set_shader_parameter("rooms_kitchen_h", float(lo.dado) - HouseInside.FLOOR_TOP)
	lk.mats[key] = m
	lk.src[m] = src

	c.src_of[m] = src
	return m


static func _floor_mat(c, lk: Look, ri: int, src: Material) -> ShaderMaterial:
	if ri < 0 or ri >= c.b.rooms.size():
		return null
	var key: = Vector3i(ri, ri, 2)
	if lk.mats.has(key):
		return lk.mats[key]
	var m: = _base(c, lk, ri)
	var lo: Dictionary = HOUSE_DEAL.look_of(c.b, ri)
	m.set_shader_parameter("h_is_floor", true)
	m.set_shader_parameter("h_look", int(lo.floor))
	m.set_shader_parameter("h_paint", _v(lo.floor_paint))
	lk.mats[key] = m
	lk.src[m] = src
	return m
