class_name VillageGlass
extends IndGlass







































static var vg_on: bool = IndGlass.on and not UserArgs.args.has("--novillageglass")






static var old_teeth: bool = UserArgs.args.has("--oldglassteeth")

const KEY: = &"village_glass"




const PANES: = {
	"vh_window": [Rect2(-0.405, 1.145, 0.345, 0.658), Rect2(0.06, 1.145, 0.345, 0.658), 
		Rect2(-0.405, 1.923, 0.345, 0.282), Rect2(0.06, 1.923, 0.345, 0.282)], 
	"vh_panel": [Rect2(-0.67, 1.105, 0.4467, 0.4788), Rect2(-0.2233, 1.105, 0.4466, 0.4788), Rect2(0.2233, 1.105, 0.4467, 0.4788), 
		Rect2(-0.67, 1.5838, 0.4467, 0.4332), Rect2(-0.2233, 1.5838, 0.4466, 0.4332), Rect2(0.2233, 1.5838, 0.4467, 0.4332), 
		Rect2(-0.67, 2.017, 0.4467, 0.228), Rect2(-0.2233, 2.017, 0.4466, 0.228), Rect2(0.2233, 2.017, 0.4467, 0.228)], 
	"vh_panel_s": [Rect2(-0.47, 1.105, 0.3133, 0.4788), Rect2(-0.1567, 1.105, 0.3134, 0.4788), Rect2(0.1567, 1.105, 0.3133, 0.4788), 
		Rect2(-0.47, 1.5838, 0.3133, 0.4332), Rect2(-0.1567, 1.5838, 0.3134, 0.4332), Rect2(0.1567, 1.5838, 0.3133, 0.4332), 
		Rect2(-0.47, 2.017, 0.3133, 0.228), Rect2(-0.1567, 2.017, 0.3134, 0.228), Rect2(0.1567, 2.017, 0.3133, 0.228)], 
	"vh_door_tall": [Rect2(-0.47, 2.11, 0.94, 0.61)], 
}

const PANE_Z: = {"vh_window": 0.111, "vh_panel": 0.1575, "vh_panel_s": 0.1575, "vh_door_tall": 0.1575}

const PANE_T: = 0.006

const SHARDS_M2: = 42.0
const SHARDS_MIN: = 5
const BLAST_SHARDS: = 4

const BLAST_LOUD: = 10


static var panes_broken: = 0
static var panes_by_rounds: = 0
static var shards_thrown: = 0
static var sent: = 0
static var _pane_mesh: ArrayMesh = null
static var _teeth_mesh: ArrayMesh = null
static var _teeth_mat: StandardMaterial3D = null



class Pane extends RefCounted:
	var id: = 0
	var o: BuildingGen.Opening = null
	var module: = ""

	var key: = Vector2i.ZERO
	var row: = -1
	var tooth: = -1

	var xf: = Transform3D()
	var size: = Vector2.ZERO
	var whole: = true
	var shown: = true


	var pane_drawn: = false
	var teeth_drawn: = false


	var cut: = false



class GlassState extends RefCounted:
	var root: Node3D = null

	var pane_mmi: = {}
	var teeth_mmi: = {}

	var rows: = {}
	var bent: = {}

	var houses: Array = []
	var by_bid: = {}



var house = null
var index: = -1
var arena: Node = null

var list: Array = []


static func state(ar: Node) -> GlassState:
	if ar.has_meta(KEY):
		var st: GlassState = ar.get_meta(KEY)
		if st != null and st.root != null and is_instance_valid(st.root):
			return st
	var st2: = GlassState.new()
	st2.root = Node3D.new()
	st2.root.name = "VillageGlass"
	ar.add_child(st2.root)
	ar.set_meta(KEY, st2)
	return st2



static func of(ar: Node, b) -> VillageGlass:
	if ar == null or b == null or not ar.has_meta(KEY):
		return null
	var st: GlassState = ar.get_meta(KEY)
	if st == null:
		return null
	var g = st.by_bid.get(b.get_instance_id())
	return g if g != null and is_instance_valid(g) else null




static func place(ar: Node, b, owned: Array) -> void :
	if not vg_on or ar == null:
		return
	var st: = state(ar)
	var bid: int = b.get_instance_id()
	if st.by_bid.has(bid):
		return
	var body: VillageGlass = null
	var dirty: = {}
	for e: Array in owned:
		var m: String = e[1]
		if not PANES.has(m):
			continue
		var o: BuildingGen.Opening = e[3]
		if body == null:
			body = VillageGlass.new()
			body.name = "Glass%d" % st.houses.size()
			body.collision_layer = LAYER
			body.collision_mask = 0
			body._m = null
			body.house = b
			body.arena = ar
			st.root.add_child(body)
		var mx: = VillageHouseKit.xform(o)
		var z: float = PANE_Z[m]
		for r: Rect2 in PANES[m]:
			var p: = Pane.new()
			p.id = body.list.size()
			p.o = o
			p.module = m
			p.size = r.size
			var mid: = Vector3(r.get_center().x, r.get_center().y, z)
			p.xf = mx * Transform3D(Basis.from_scale(Vector3(r.size.x, r.size.y, PANE_T)), mid)
			p.key = e[0]
			if not st.rows.has(p.key):
				st.rows[p.key] = []
				st.bent[p.key] = []
			p.row = (st.rows[p.key] as Array).size()
			(st.rows[p.key] as Array).append(p)
			dirty[p.key] = true
			body.list.append(p)
			var cs: = CollisionShape3D.new()
			var bs: = BoxShape3D.new()
			bs.size = Vector3(r.size.x, r.size.y, THICK)
			cs.shape = bs
			cs.transform = mx * Transform3D(Basis(), mid)
			body.add_child(cs)
			body._piece_of.append(p.id)
			body._shapes[p.id] = cs
			body.panes += 1
	if body == null:
		return
	st.houses.append(body)
	st.by_bid[bid] = body
	for key in dirty:
		_write_chunk(st, key)




static func sync(ar: Node, b) -> void :
	var g: = of(ar, b)
	if g == null:
		return
	var st: = state(ar)
	for p: Pane in g.list:
		var shown: bool = not b.fallen and not BuildingGen.blown(ar, p.o)
		if shown == p.shown:
			continue
		p.shown = shown
		_put(st, p)
		if not shown:
			g.drop(p.id)



static func _write_chunk(st: GlassState, key: Vector2i) -> void :
	var rows: Array = st.rows[key]
	var mmi: MultiMeshInstance3D = st.pane_mmi.get(key)
	if mmi == null:
		mmi = _mmi(pane_mesh(), "Panes_%d_%d" % [key.x, key.y])
		st.root.add_child(mmi)
		st.pane_mmi[key] = mmi
	var mm: = mmi.multimesh
	mm.instance_count = rows.size()
	for p: Pane in rows:
		p.pane_drawn = p.shown and p.whole
		mm.set_instance_transform(p.row, _shown_xf(p.xf, p.pane_drawn and not p.cut))
	var tm: MultiMeshInstance3D = st.teeth_mmi.get(key)
	if tm == null:
		tm = _mmi(teeth_mesh(), "Teeth_%d_%d" % [key.x, key.y])
		tm.visible = false
		st.root.add_child(tm)
		st.teeth_mmi[key] = tm


	_write_teeth(st, key)


static func _mmi(mesh: Mesh, nm: String) -> MultiMeshInstance3D:
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	var mmi: = MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm


	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return mmi



static func _write_teeth(st: GlassState, key: Vector2i) -> void :
	var tm: MultiMeshInstance3D = st.teeth_mmi.get(key)
	if tm == null:
		return
	var bent: Array = st.bent[key]
	if old_teeth:
		tm.multimesh.instance_count = bent.size()
	else:

		var rows: Array = st.rows.get(key, [])
		var room: = maxi(rows.size(), bent.size())
		if tm.multimesh.instance_count != room:
			tm.multimesh.instance_count = room
		tm.multimesh.visible_instance_count = bent.size()
	for p: Pane in bent:
		p.teeth_drawn = p.shown
		tm.multimesh.set_instance_transform(p.tooth, _shown_xf(_teeth_xf(p), p.teeth_drawn and not p.cut))
	tm.visible = not bent.is_empty()





static func _add_tooth(st: GlassState, p: Pane) -> void :
	var tm: MultiMeshInstance3D = st.teeth_mmi.get(p.key)
	if tm == null:
		return
	var bent: Array = st.bent[p.key]
	var mm: = tm.multimesh
	if old_teeth or mm.instance_count < bent.size() or p.tooth != bent.size() - 1:
		_write_teeth(st, p.key)
		return
	p.teeth_drawn = p.shown
	mm.set_instance_transform(p.tooth, _shown_xf(_teeth_xf(p), p.teeth_drawn and not p.cut))
	mm.visible_instance_count = bent.size()
	tm.visible = true



static func _put(st: GlassState, p: Pane) -> void :
	var mmi: MultiMeshInstance3D = st.pane_mmi.get(p.key)
	if mmi != null and p.row >= 0 and p.row < mmi.multimesh.instance_count:
		p.pane_drawn = p.shown and p.whole
		mmi.multimesh.set_instance_transform(p.row, _shown_xf(p.xf, p.pane_drawn and not p.cut))
	var tm: MultiMeshInstance3D = st.teeth_mmi.get(p.key)
	if tm != null and p.tooth >= 0 and p.tooth < tm.multimesh.instance_count:
		p.teeth_drawn = p.shown
		tm.multimesh.set_instance_transform(p.tooth, _shown_xf(_teeth_xf(p), p.teeth_drawn and not p.cut))




static func set_cut(ar: Node, b, on_: bool) -> void :
	var g: = of(ar, b)
	if g == null:
		return
	var st: = state(ar)
	for p: Pane in g.list:
		if p.cut == on_:
			continue
		p.cut = on_
		_put(st, p)



static func _shown_xf(xf: Transform3D, shown: bool) -> Transform3D:
	if shown:
		return xf
	return Transform3D(Basis().scaled(Vector3(0.0001, 0.0001, 0.0001)), xf.origin - Vector3(0.0, 50.0, 0.0))





const TURNS: Array[Basis] = [Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)), 
	Basis(Vector3(-1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, 1)), 
	Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)), 
	Basis(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, -1))]
static func _teeth_xf(p: Pane) -> Transform3D:
	return p.xf * Transform3D(TURNS[hash([p.key, p.row]) & 3], Vector3.ZERO)







func shatter(idx: int, at: Vector3, dir: Vector3) -> void :
	if idx < 0 or idx >= _piece_of.size() or house == null or not is_instance_valid(house):
		return
	var pid: = _piece_of[idx]
	if not break_pane(pid, at, dir, false, false):
		return
	panes_by_rounds += 1
	tell(PackedInt32Array([pid]))





func break_pane(pid: int, at: Vector3, dir: Vector3, blast: bool, quiet: bool) -> bool:
	if pid < 0 or pid >= list.size() or arena == null or not is_instance_valid(arena):
		return false
	var p: Pane = list[pid]
	if not p.whole or not p.shown:
		return false
	p.whole = false
	panes_broken += 1
	drop(pid)
	var st: = state(arena)
	var bent: Array = st.bent[p.key]
	p.tooth = bent.size()
	bent.append(p)


	_add_tooth(st, p)
	_put(st, p)
	if quiet:
		return true
	var g = game()
	if g == null or not is_instance_valid(g):
		return true
	if not blast:
		if Net.puppet():

			g.spawn_dust(at, dir, 3, 0.5, 0.55, Color(0.8, 0.84, 0.86, 0.0))
		else:
			burst(g, at, dir)
	_shards(g, p, at, dir, blast)
	return true





func _shards(g: Node, p: Pane, at: Vector3, dir: Vector3, blast: bool) -> void :
	var fx: = BlockHitFX.of(g)
	if fx == null or fx.debris == null:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash([house_index(), p.id, 399957])
	var b: = p.xf.basis
	var along: = b.x.normalized()
	var up: = b.y.normalized()
	var mid: = p.xf.origin
	var d: = dir.normalized() if dir.length_squared() > 0.0001 else b.z.normalized()
	var n: = SHARDS_M2 * p.size.x * p.size.y
	var count: = BLAST_SHARDS if blast else maxi(SHARDS_MIN, int(n))
	for k in count:
		var from: = mid + along * rng.randf_range(-0.45, 0.45) * p.size.x + up * rng.randf_range(-0.45, 0.45) * p.size.y
		var way: = d
		var speed: = rng.randf_range(4.0, 9.0) if blast else rng.randf_range(0.6, 2.6)
		if not blast and rng.randf() < 0.3:

			way = - d
			speed *= 0.45
		var vel: = way * speed + along * rng.randf_range(-0.7, 0.7) + up * rng.randf_range(-0.2, 0.9)
		if fx.debris.throw(BlockDebris.Shape.GLASS, from, vel, BlockDebris._size_of(BlockDebris.Shape.GLASS, rng), 
				0, rng.randi() % 32, rng, 1.2):
			shards_thrown += 1



func tell(ids: PackedInt32Array) -> void :
	if not Net.tells() or ids.is_empty() or house_index() < 0:
		return
	var g = game()
	if g == null:
		return
	var n = g.get("net_game")
	if n == null:
		return
	n.rec([121, index, ids])
	sent += 1




func house_index() -> int:
	if index < 0 and arena != null and is_instance_valid(arena) and house != null:
		var bl = arena.get("buildings")
		if bl != null:
			index = (bl as Array).find(house)
	return index




func game():
	if arena == null or not is_instance_valid(arena):
		return null
	var g = arena.get_parent()
	return g if g != null and g.has_method("rebuild_terrain_near") else null



func down_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for p: Pane in list:
		if not p.whole and p.shown:
			out.append(p.id)
	return out



func whole_count() -> int:
	var c: = 0
	for p: Pane in list:
		if p.whole and p.shown:
			c += 1
	return c




static func blast(ar: Node, at: Vector3, radius: float) -> void :
	if not vg_on or ar == null or not ar.has_meta(KEY) or radius <= 0.0:
		return
	var st: GlassState = ar.get_meta(KEY)
	var reach: = radius * BLAST_K + BLAST_PAST
	var loud: = 0
	for g: VillageGlass in st.houses:
		if not is_instance_valid(g) or g.house == null or not is_instance_valid(g.house):
			continue
		var rect: Rect2 = g.house.rect
		if not rect.grow(reach).has_point(Vector2(at.x, at.z)):
			continue
		var ids: = PackedInt32Array()
		for p: Pane in g.list:
			if not p.whole or not p.shown:
				continue
			var c: = p.xf.origin
			if c.distance_to(at) > reach:
				continue
			var away: = c - at
			var dir: = away.normalized() if away.length_squared() > 0.0001 else p.xf.basis.z.normalized()

			if g.break_pane(p.id, c, dir, true, loud >= BLAST_LOUD):
				ids.append(p.id)
				loud += 1
		g.tell(ids)





static func pane_mesh() -> ArrayMesh:
	if _pane_mesh != null:
		return _pane_mesh
	var bm: = BoxMesh.new()
	bm.size = Vector3.ONE
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bm.get_mesh_arrays())
	am.surface_set_material(0, VillageHouseKit._material("vh_window", "glass"))
	_pane_mesh = am
	return am





static func teeth_mesh() -> ArrayMesh:
	if _teeth_mesh != null:
		return _teeth_mesh
	var rng: = RandomNumberGenerator.new()
	rng.seed = 32487
	var v: = PackedVector3Array()
	var nrm: = PackedVector3Array()
	var corners: = [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]
	for e in 4:
		var a: Vector2 = corners[e]
		var b: Vector2 = corners[(e + 1) % 4]
		var inward: = (Vector2(0.0, 0.0) - (a + b) * 0.5).normalized()
		var t: = 0.0
		while t < 0.999:
			var t1: = minf(t + rng.randf_range(0.1, 0.3), 1.0)
			if rng.randf() < 0.8:
				var depth: = rng.randf_range(0.05, 0.2)
				if rng.randf() < 0.18:
					depth = rng.randf_range(0.26, 0.42)
				var apex: = a.lerp(b, lerpf(t, t1, rng.randf_range(0.25, 0.75))) + inward * depth\
				+ (b - a).normalized() * rng.randf_range(-0.04, 0.04)
				_tooth(v, nrm, a.lerp(b, t), a.lerp(b, t1), apex)
			t = t1

	for c in [0, 2]:
		var k: Vector2 = corners[c]
		var to_mid: = - k.normalized()
		var p1: Vector2 = k + Vector2( - signf(k.x), 0.0) * rng.randf_range(0.22, 0.36)
		var p2: Vector2 = k + Vector2(0.0, - signf(k.y)) * rng.randf_range(0.2, 0.34)
		_tooth(v, nrm, p1, p2, k + to_mid * 0.04)
		_tooth(v, nrm, p1, p2, (p1 + p2) * 0.5 + to_mid * rng.randf_range(0.06, 0.14))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nrm
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, teeth_material())
	_teeth_mesh = am
	return am



static func _tooth(v: PackedVector3Array, nrm: PackedVector3Array, a: Vector2, b: Vector2, c: Vector2) -> void :
	for side: float in [1.0, -1.0]:
		var pa: = Vector3(a.x, a.y, 0.5 * side)
		var pb: = Vector3(b.x, b.y, 0.5 * side)
		var pc: = Vector3(c.x, c.y, 0.5 * side)
		var nn: = Vector3(0.0, 0.0, side)
		if (pb - pa).cross(pc - pa).dot(nn) > 0.0:
			v.append_array([pa, pc, pb])
		else:
			v.append_array([pa, pb, pc])
		nrm.append_array([nn, nn, nn])



static func teeth_material() -> StandardMaterial3D:
	if _teeth_mat != null:
		return _teeth_mat
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.46, 0.52, 0.57, 0.62)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.06
	m.metallic_specular = 1.0
	_teeth_mat = m
	return m



static func count(ar: Node) -> Vector3i:
	if ar == null or not ar.has_meta(KEY):
		return Vector3i.ZERO
	var st: GlassState = ar.get_meta(KEY)
	var whole: = 0
	var broken_n: = 0
	var all: = 0
	for g: VillageGlass in st.houses:
		if not is_instance_valid(g):
			continue
		for p: Pane in g.list:
			all += 1
			if p.shown:
				if p.whole:
					whole += 1
				else:
					broken_n += 1
	return Vector3i(whole, broken_n, all)
