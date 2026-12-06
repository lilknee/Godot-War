class_name RoofBridge
extends Node3D















const DECK_T: = 0.28
const SIDE_H: = 0.85
const SIDE_T: = 0.22
const SPRING: = 1.25
const CROWN: = 0.5

const LAND: = 1.1
const STEPS: = 10

const BLAST_K: = 0.8



static var links: Array = []
static var on: = false
static var built: = 0
static var refused: = 0



static func clear() -> void :
	links.clear()
	built = 0
	refused = 0
	on = false



static func build(arena, plan: DesertHamlets) -> void :
	clear()
	if plan == null or plan.bridges.is_empty():
		return
	var root: = RoofBridge.new()
	root.name = "RoofBridges"
	arena.add_child(root)
	for d: Dictionary in plan.bridges:
		var ca: VillagesPlan.Compound = plan.vp.compounds[int(d.a)]
		var cb: VillagesPlan.Compound = plan.vp.compounds[int(d.b)]
		var ba = _building_on(arena, ca.house)
		var bb = _building_on(arena, cb.house)
		if not _lands(ba, d, true) or not _lands(bb, d, false):
			refused += 1
			continue
		root._raise(arena, d, ba, bb)
		built += 1
	on = built > 0



static func _building_on(arena, r: Rect2):
	for b in arena.buildings:
		if b != null and not bool(b.fallen) and (b.rect as Rect2).get_center().distance_to(r.get_center()) < 0.6:
			return b
	return null



static func _lands(b, d: Dictionary, first: bool) -> bool:
	if b == null or not bool(b.has_upper):
		return false
	var ur: Rect2 = b.upper_rect
	if ur.size.x <= 0.0:
		return false
	var p: = _end(d, first, LAND)
	if not ur.grow(-0.2).has_point(p):
		return false

	var sf: Vector3 = b.stair_foot
	var sh: Vector3 = b.stair_head
	return sf == sh or not (b.rect as Rect2).has_point(Vector2(sf.x, sf.z)) or not BuildingGen.well_rect(sf, sh).intersects(
		BuildingGen.landing_rect(DesertHamlets.gap_rect(d, first), ur.get_center()))



static func _end(d: Dictionary, first: bool, inward: float) -> Vector2:
	var t: float = (float(d.lo) - inward) if first else (float(d.hi) + inward)
	return Vector2(t, float(d.at)) if bool(d.along_x) else Vector2(float(d.at), t)


func _raise(arena, d: Dictionary, ba, bb) -> void :
	var y: = BuildingGen.FLOOR2
	var along_x: bool = d.along_x
	var lo: float = d.lo
	var hi: float = d.hi
	var at: float = d.at
	var span: = hi - lo
	var w: = DesertHamlets.BRIDGE_W
	var arch: bool = d.arch
	var node: = Node3D.new()
	node.name = "Bridge%d" % links.size()
	add_child(node)


	var mi: = MeshInstance3D.new()
	mi.mesh = _mesh(span, w, arch)
	var mat: Material = null
	var style: = int(arena.get("style"))
	if arch:
		var walls: Array = BuildingGen.VILLAGES_WALL_FINISHES
		mat = BuildingGen.village_plaster_material(walls[int(d.seed) % walls.size()], style)
	else:
		var m: = StandardMaterial3D.new()
		m.albedo_color = BuildingGen.COUNTRY_TIMBER_LIGHT.lightened(0.18)
		m.roughness = 0.9
		mat = m
	mi.material_override = mat
	var origin: = Vector3(lo, 0.0, at) if along_x else Vector3(at, 0.0, lo)


	var basis: = Basis.IDENTITY if along_x else Basis(Vector3.UP, - PI * 0.5)
	node.transform = Transform3D(basis, origin)
	node.add_child(mi)

	var body: = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	node.add_child(body)
	for part: Array in [[Vector3(span * 0.5, y - DECK_T * 0.5, 0.0), Vector3(span, DECK_T, w)], 
			[Vector3(span * 0.5, y + SIDE_H * 0.5, - (w * 0.5 - SIDE_T * 0.5)), Vector3(span, SIDE_H, SIDE_T)], 
			[Vector3(span * 0.5, y + SIDE_H * 0.5, w * 0.5 - SIDE_T * 0.5), Vector3(span, SIDE_H, SIDE_T)]]:
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = part[1]
		cs.shape = bs
		cs.position = part[0]
		body.add_child(cs)
	var ea: = _end(d, true, LAND)
	var eb: = _end(d, false, LAND)
	var r: = Rect2(Vector2(lo, at - w * 0.5), Vector2(span, w)) if along_x\
	else Rect2(Vector2(at - w * 0.5, lo), Vector2(w, span))
	links.append({"a": ba, "b": bb, "end_a": Vector3(ea.x, y, ea.y), "end_b": Vector3(eb.x, y, eb.y), 
		"rect": r.grow(0.3), "node": node, "mid": Vector3(r.get_center().x, y, r.get_center().y)})





static func _mesh(span: float, w: float, arch: bool) -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y: = BuildingGen.FLOOR2
	var top: = y + SIDE_H
	var hv: = w * 0.5
	var iv: = hv - SIDE_T


	var soff: = func(u: float) -> float:
		if not arch:
			return y - DECK_T - 0.12
		return y - SPRING + (SPRING - CROWN) * sin(PI * clampf(u / span, 0.0, 1.0))
	var n: = STEPS if arch else 1
	for k in n:
		var u0: = span * float(k) / float(n)
		var u1: = span * float(k + 1) / float(n)
		var s0: float = soff.call(u0)
		var s1: float = soff.call(u1)

		_quad(st, Vector3(u0, s0, - hv), Vector3(u1, s1, - hv), Vector3(u1, top, - hv), Vector3(u0, top, - hv), Vector3(0, 0, -1))
		_quad(st, Vector3(u1, s1, hv), Vector3(u0, s0, hv), Vector3(u0, top, hv), Vector3(u1, top, hv), Vector3(0, 0, 1))

		_quad(st, Vector3(u0, s0, hv), Vector3(u1, s1, hv), Vector3(u1, s1, - hv), Vector3(u0, s0, - hv), Vector3(0, -1, 0))


	_quad(st, Vector3(0, y, - iv), Vector3(span, y, - iv), Vector3(span, y, iv), Vector3(0, y, iv), Vector3.UP)
	for sv: float in [-1.0, 1.0]:
		var v0: = iv * sv
		var v1: = hv * sv
		_quad(st, Vector3(0, y, v0), Vector3(0, y, v1), Vector3(0, top, v1), Vector3(0, top, v0), Vector3(-1, 0, 0))
		_quad(st, Vector3(span, y, v0), Vector3(span, y, v1), Vector3(span, top, v1), Vector3(span, top, v0), Vector3(1, 0, 0))
	for sg: float in [-1.0, 1.0]:
		var o: = hv * sg
		var i: = iv * sg
		if sg < 0.0:
			_quad(st, Vector3(0, top, o), Vector3(span, top, o), Vector3(span, top, i), Vector3(0, top, i), Vector3.UP)
			_quad(st, Vector3(0, y, i), Vector3(span, y, i), Vector3(span, top, i), Vector3(0, top, i), Vector3(0, 0, 1))
		else:
			_quad(st, Vector3(0, top, i), Vector3(span, top, i), Vector3(span, top, o), Vector3(0, top, o), Vector3.UP)
			_quad(st, Vector3(span, y, i), Vector3(0, y, i), Vector3(0, top, i), Vector3(span, top, i), Vector3(0, 0, -1))
	st.generate_tangents()
	return st.commit()




static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, nrm: Vector3) -> void :
	for tri: Array in [[a, b, c], [a, c, d]]:
		var p0: Vector3 = tri[0]
		var p1: Vector3 = tri[1]
		var p2: Vector3 = tri[2]

		if (p2 - p0).cross(p1 - p0).dot(nrm) < 0.0:
			var t: = p1
			p1 = p2
			p2 = t
		for p: Vector3 in [p0, p1, p2]:
			st.set_normal(nrm)
			st.set_uv(Vector2(p.x + p.z, p.y) * 0.5)
			st.add_vertex(p)






static func hop(from_b, to_b, p: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if not on:
		return out
	for l: Dictionary in links:
		var near: Vector3
		var far: Vector3
		if l.a == from_b and l.b == to_b:
			near = l.end_a
			far = l.end_b
		elif l.b == from_b and l.a == to_b:
			near = l.end_b
			far = l.end_a
		else:
			continue
		if not (l.rect as Rect2).has_point(Vector2(p.x, p.z)):
			out.append(near)
		out.append(far)
		return out
	return out



static func building_at(p: Vector3):
	if not on or p.y < BuildingGen.FLOOR2 - 0.9:
		return null
	var q: = Vector2(p.x, p.z)
	for l: Dictionary in links:
		if (l.rect as Rect2).has_point(q):
			var ea: Vector3 = l.end_a
			var eb: Vector3 = l.end_b
			return l.a if q.distance_to(Vector2(ea.x, ea.z)) <= q.distance_to(Vector2(eb.x, eb.z)) else l.b
	return null





static func fallen(b) -> void :
	if not on:
		return
	for i in range(links.size() - 1, -1, -1):
		var l: Dictionary = links[i]
		if l.a == b or l.b == b:
			_drop(i)



static func blast(at: Vector3, radius: float) -> void :
	if not on:
		return
	for i in range(links.size() - 1, -1, -1):
		var l: Dictionary = links[i]
		if (l.mid as Vector3).distance_to(at) <= radius * BLAST_K + 1.0:
			_drop(i)


static func _drop(i: int) -> void :
	var l: Dictionary = links[i]
	var nd = l.get("node")
	if nd != null and is_instance_valid(nd):

		var g: Node = (nd as Node).get_parent()
		while g != null and not g.has_method(&"spawn_dust"):
			g = g.get_parent()
		if g != null:
			g.call(&"spawn_dust", l.mid, Vector3.UP, 8, 1.4)
		(nd as Node).queue_free()
	links.remove_at(i)
	on = not links.is_empty()


func summary() -> String:
	return "%d bridges (%d refused)" % [built, refused]
