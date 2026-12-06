class_name CutClean
extends RefCounted





































static var on: bool = not UserArgs.args.has("--oldhousecut")


const CAP_COL: = Color(0.115, 0.11, 0.105)




static var LIFT: = 0.008
const STEP: = 0.0015


const REACH: = 0.06

const MEET: = 0.03


const SILL_CUT: = {"vh_window": 1.1, "vh_panel": 1.07, "vh_panel_s": 1.07}

const CUT_OFF: = ["vh_shutters"]


const DOOR_SURROUND: = Vector3(0.6, 0.15, 0.295)

const DOOR_TOP: = 2.87

static var _mat: StandardMaterial3D = null


static var caps_made: = 0
static var cap_pieces: = 0
static var frames_taken: = 0
static var kit_cuts: = 0



static func material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.albedo_color = CAP_COL
		_mat.roughness = 1.0
		_mat.metallic_specular = 0.2
	return _mat







static func down(c, arena) -> void :
	if not on or c == null or arena == null:
		return
	c.frame_node_id = _frame_id(c.b)
	_kit(c, arena, true)
	cap(c, arena)




static func keep(c, arena) -> void :
	if not on or c == null or arena == null:
		return
	var again: = false
	var fid: = _frame_id(c.b)
	if fid != c.frame_node_id:
		c.frame_node_id = fid
		var fn = c.b.frame_node
		if fn != null and is_instance_valid(fn):
			var nodes: Array = []
			WallCut._collect(fn, nodes, {})
			for n in nodes:
				WallCut._wear(c, n)
			frames_taken += 1
		again = true
	if int(arena.shape_changes) != c.shapes_seen or arena.boxes.size() != c.cap_boxes_n:
		again = true
	if again:
		cap(c, arena)



static func up(c) -> void :
	if c == null:
		return
	if c.caps != null and is_instance_valid(c.caps):
		c.caps.queue_free()
	c.caps = null
	var arena = WallCut._arena
	if arena != null and is_instance_valid(arena):
		_kit(c, arena, false)
	c.clean_twins.clear()


static func _frame_id(b) -> int:
	var fn = b.get("frame_node") if b != null else null
	return fn.get_instance_id() if fn != null and is_instance_valid(fn) else 0







static func cap(c, arena) -> void :
	if c.caps != null and is_instance_valid(c.caps):
		c.caps.queue_free()
	c.caps = null
	c.shapes_seen = int(arena.shape_changes)
	c.cap_boxes_n = arena.boxes.size()

	if WallCut.high_on:
		return
	var quads: Array = []
	_walls(c, arena, quads)
	_jambs(c, arena, quads)
	if quads.is_empty():
		return
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q: Array in quads:
		_quad(st, q)
	var mi: = MeshInstance3D.new()
	mi.name = "CutCaps"
	mi.mesh = st.commit()
	mi.material_override = material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	arena.add_child(mi)
	c.caps = mi
	caps_made += 1
	cap_pieces += quads.size()




static func _walls(c, arena, quads: Array) -> void :
	if c.frame == null:
		return
	var y: float = c.y
	var walls: Array = []
	for id in c.frame.owned:
		if id < 0 or id >= arena.boxes.size():
			continue
		var e: Dictionary = arena.boxes[id]
		if bool(e.get("dead", false)):
			continue
		var m = e.get("mesh")
		if m == null or not is_instance_valid(m) or not c.worn.has(m.get_instance_id()):
			continue
		var size: Vector3 = e.get("size", Vector3.ZERO)
		var base: Vector3 = e.get("center", Vector3.ZERO)
		if size.x <= 0.01 or size.z <= 0.01 or base.y >= y - 0.01 or base.y + size.y <= y + 0.01:
			continue
		var lo: = Vector2(base.x - size.x * 0.5, base.z - size.z * 0.5)
		var hi: = Vector2(base.x + size.x * 0.5, base.z + size.z * 0.5)
		var raw_lo: = lo
		var raw_hi: = hi


		var along_x: bool = size.x >= size.z
		var faced: = false
		for sk in e.get("skins", []):
			var sm = sk.get("mesh") if sk is Dictionary else null
			if sm == null or not is_instance_valid(sm) or not (sm is MeshInstance3D):
				continue
			var ab: AABB = (sm as MeshInstance3D).global_transform * (sm as MeshInstance3D).get_aabb()
			if ab.position.y >= y or ab.end.y <= y:
				continue
			lo = lo.min(Vector2(ab.position.x, ab.position.z))
			hi = hi.max(Vector2(ab.end.x, ab.end.z))
			if not faced and absf(ab.size.x - ab.size.z) > 0.02:
				along_x = ab.size.z < ab.size.x
				faced = true
		walls.append([lo, hi, raw_lo, raw_hi, along_x])


	for i in walls.size():
		var w: Array = walls[i]
		var lo: Vector2 = w[0]
		var hi: Vector2 = w[1]
		var ax: = 0 if bool(w[4]) else 1
		for end in [-1, 1]:
			var s_lo: = lo
			var s_hi: = hi
			if end < 0:
				s_hi[ax] = lo[ax]
				s_lo[ax] = lo[ax] - REACH
			else:
				s_lo[ax] = hi[ax]
				s_hi[ax] = hi[ax] + REACH
			for k in walls.size():


				if k == i or bool(walls[k][4]) == bool(w[4]):
					continue
				var o: Array = walls[k]
				if _overlap(s_lo, s_hi, (o[2] as Vector2) - Vector2(MEET, MEET), (o[3] as Vector2) + Vector2(MEET, MEET)):
					if end < 0:
						lo[ax] -= REACH
					else:
						hi[ax] += REACH
					break
		w[0] = lo
		w[1] = hi
	for w: Array in walls:
		var a: Vector2 = w[0]
		var b: Vector2 = w[1]

		if VillageHouse.thin_on and bool(c.b.get("is_vhouse")):
			var over: = Vector2(0.0, 0.006) if bool(w[4]) else Vector2(0.006, 0.0)
			a -= over
			b += over
		quads.append([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y), y + LIFT + (STEP if bool(w[4]) else 0.0)])


static func _overlap(a_lo: Vector2, a_hi: Vector2, b_lo: Vector2, b_hi: Vector2) -> bool:
	return a_lo.x < b_hi.x and a_hi.x > b_lo.x and a_lo.y < b_hi.y and a_hi.y > b_lo.y




static func _jambs(c, arena, quads: Array) -> void :
	var b = c.b

	var fm = b.get("frame_mats")
	if bool(b.get("is_barn")) or fm == null or (fm as Array).size() < 3:
		return
	var y: float = c.y
	var top: = y + LIFT + STEP * 2.0
	var vkit: bool = bool(b.get("is_vhouse")) and VillageHouseKit.ready()
	var jw: float = BuildingGen.FRAME_W + BuildingGen.frame_inset
	for o: BuildingGen.Opening in b.openings:
		if BuildingGen.blown(arena, o):
			continue
		var n: Vector3 = o.normal
		if n.length_squared() < 0.5:
			continue
		n = n.normalized()
		var t: = Vector3( - n.z, 0.0, n.x)
		var uh: = o.width() * 0.5
		var lo_y: float = o.pos.y
		var hi_y: float = o.pos.y
		if vkit and not VillageHouseKit.modules_for(b, o).is_empty():

			if not o.is_door or o.pos.y >= y or o.pos.y + DOOR_TOP <= y:
				continue
			var xf: = VillageHouseKit.xform(o)
			var s: = DOOR_SURROUND
			quads.append([_v2(xf * Vector3( - s.x, 0.0, s.y)), _v2(xf * Vector3(s.x, 0.0, s.y)), 
				_v2(xf * Vector3(s.x, 0.0, s.z)), _v2(xf * Vector3( - s.x, 0.0, s.z)), top])
			continue
		if o.is_door:


			if not o.exterior and ( not bool(b.get("is_vhouse")) or not VillageHouse.inner_framed()):
				continue
			hi_y = o.pos.y + maxf(o.wall_h - BuildingGen.LINTEL, 1.9)
		else:
			if vkit or not o.exterior:
				continue
			lo_y = o.pos.y + BuildingGen.SILL_H + BuildingGen.frame_inset
			hi_y = o.pos.y + BuildingGen.SILL_H + BuildingGen.WINDOW_H
		if lo_y >= y or hi_y <= y:
			continue
		var thru: float = o.wall_t() + BuildingGen.FRAME_PROUD * 2.0
		for side in [-1.0, 1.0]:
			var u: float = side * (uh + (BuildingGen.FRAME_W - BuildingGen.frame_inset) * 0.5)
			var p: Vector3 = o.mid()
			quads.append([_v2(p + t * (u - jw * 0.5) - n * thru * 0.5), _v2(p + t * (u + jw * 0.5) - n * thru * 0.5), 
				_v2(p + t * (u + jw * 0.5) + n * thru * 0.5), _v2(p + t * (u - jw * 0.5) + n * thru * 0.5), top])


static func _v2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)




static func _quad(st: SurfaceTool, q: Array) -> void :
	var h: float = q[4]
	var a: = Vector3(q[0].x, h, q[0].y)
	var b: = Vector3(q[1].x, h, q[1].y)
	var cc: = Vector3(q[2].x, h, q[2].y)
	var d: = Vector3(q[3].x, h, q[3].y)
	if (b - a).cross(cc - a).y > 0.0:
		var sw: = b
		b = d
		d = sw
	for v: Vector3 in [a, b, cc, a, cc, d]:
		st.set_normal(Vector3.UP)
		st.add_vertex(v)







static func _kit(c, arena, cut_now: bool) -> void :
	var b = c.b
	if b == null or not bool(b.get("is_vhouse")) or not VillageHouseKit.ready():
		return
	if cut_now:
		VillageHouseKit.set_cut(arena, b, func(m: Mesh, module: String, o) -> Mesh: return _module_cut(c, m, module, o))
		var leaf: = cut_mesh(c, VillageDoors.leaf_mesh(), c.y)
		VillageDoors.set_cut(arena, b, leaf)

		VillageGlass.set_cut(arena, b, not WallCut.high_on)
		kit_cuts += 1
	else:
		VillageHouseKit.clear_cut(arena, b)
		VillageDoors.set_cut(arena, b, null)
		VillageGlass.set_cut(arena, b, false)




static func _module_cut(c, mesh: Mesh, module: String, o) -> Mesh:
	if CUT_OFF.has(module) and not WallCut.high_on:
		return null
	var y: float = c.y
	if SILL_CUT.has(module) and o != null and not WallCut.high_on:
		y = minf(y, float(o.pos.y) + float(SILL_CUT[module]))
	return cut_mesh(c, mesh, y)




static func cut_mesh(c, src: Mesh, y: float) -> ArrayMesh:
	if src == null:
		return null
	var out: = ArrayMesh.new()
	for i in src.get_surface_count():
		var t: = _twin(c, src.surface_get_material(i), y)
		if t == null:
			continue
		var prim: Mesh.PrimitiveType = (src as ArrayMesh).surface_get_primitive_type(i) if src is ArrayMesh\
		else Mesh.PRIMITIVE_TRIANGLES
		out.add_surface_from_arrays(prim, src.surface_get_arrays(i))
		out.surface_set_material(out.get_surface_count() - 1, t)
	return out if out.get_surface_count() > 0 else null




static func _twin(c, src: Material, y: float) -> Material:
	if src == null:
		return null
	var key: = [src, snappedf(y, 0.001)]
	if c.clean_twins.has(key):
		return c.clean_twins[key]
	var t: Material = null
	if src is BaseMaterial3D:
		t = WallCut._replica(src as BaseMaterial3D, false, y)
		if t != null:
			c.take(t as ShaderMaterial, &"cut_y", &"cut_soft", y)
	elif src is ShaderMaterial:
		t = WallCut._cut_copy(src as ShaderMaterial, y)
		if t != null:
			c.take(t as ShaderMaterial, &"wallcut_y", &"wallcut_soft", y)
	c.clean_twins[key] = t
	return t
