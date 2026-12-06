class_name PanelBlock
extends Node3D
































const LAYER: = 1



const HALL_JAMB: = preload("res://scripts/world/hall_jamb.gd")
const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")

var layout: PanelLayout = null
var arena: Node = null

var building = null
var style: = 0
var storeys: = 5
var pieces: Array[PanelPiece] = []


var cell: = PackedByteArray()

var slots: Array = []

var focus: = -1

var graph = null

var wreck: = 0.0

var damage: PanelDamage = null

var rubbles: Array = []




var roof_holes: Array = []



var _balc_dead: = PackedByteArray()
var _balc_hp: = PackedFloat32Array()
var _balc_shapes: = {}

var _chunk_pieces: Array = []

var _runs: = {}

var _keyed: = {}
var _mesh: Array = []
var _body: Array = []
var _burnt: = PackedByteArray()
var _dirty: = {}


var fit_ids: Array = []

static var _mats: = {}
static var _cut_mats: = {}



const CUT_H: = 1.45


static var old_stair_slots: = UserArgs.args.has("--oldstairs")

static var old_jambs: = UserArgs.args.has("--oldjambs")



static var old_facade_aa: = UserArgs.args.has("--oldfacadeaa")
static var drawn_meshes: = 0
static var drawn_verts: = 0



static func material(style_v: int) -> ShaderMaterial:

	var key: = style_v + (16 if Autumn.on else 0)
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = load("res://shaders/panel_block.gdshader")
	var st: = 2
	match style_v:
		MatchConfig.Style.DESERT:
			st = 1
		MatchConfig.Style.GRASS:
			st = 0
		MatchConfig.Style.SNOW:
			st = 2
		_:
			st = 0
	m.set_shader_parameter("style", st)
	m.set_shader_parameter("burnt_lo", PanelLayout.BURNT_LO)
	m.set_shader_parameter("burnt_hi", PanelLayout.BURNT_HI)
	m.set_shader_parameter("war_burnt", PanelLayout.WAR_BURNT)
	m.set_shader_parameter("facade_aa", not old_facade_aa)
	m.set_shader_parameter("overgrowth", 1.0 if Autumn.on and not Autumn.no_overgrowth else 0.0)


	if style_v == MatchConfig.Style.DESERT and not old_city_roof:
		m.set_shader_parameter("desert_roof", 1.0)
		var dir: String = GroundStyle.PALETTE[style_v]["dir"]
		var tex: = load(dir + "ground_albedo.png") as Texture2D
		if tex != null:
			m.set_shader_parameter("roof_plate", tex)
		m.set_shader_parameter("roof_plate_mean", Color(0.661, 0.55, 0.439))


	if style_v == MatchConfig.Style.DESERT and not old_city_walls:
		var got: = 0
		for pair: Array in CITY_WALL_MAPS:
			if ResourceLoader.exists(CITY_WALL_DIR + pair[1]):
				m.set_shader_parameter(pair[0], load(CITY_WALL_DIR + pair[1]))
				got += 1
		if got == CITY_WALL_MAPS.size():
			m.set_shader_parameter("city_walls", 1.0)

	PanelSkin.dress(m, style_v)


	BLOCK_TOPS.dress(m, style_v)



	if not ROOM_REAL.on():
		ROOM_LOOKS.preload_now()



	RUBBLE_SCANS.dress(m, 3.0, 0.1 if style_v == MatchConfig.Style.DESERT else 0.4)



	if style_v == MatchConfig.Style.DESERT:
		m.set_shader_parameter("heap_tone", Color(0.68, 0.61, 0.51))
	_mats[key] = m
	return m



const RUBBLE_SCANS: = preload("res://scripts/world/rubble_scans.gd")

const BLOCK_TOPS: = preload("res://scripts/world/block_tops.gd")



const ROOM_LOOKS: = preload("res://scripts/world/room_looks.gd")


const ROOM_REAL: = preload("res://scripts/world/room_real.gd")






static var old_city_walls: = UserArgs.args.has("--oldcitywalls")
const CITY_WALL_DIR: = "res://Assets/Buildings/City/"
const CITY_WALL_MAPS: = [["wall_render", "city_render_albedo.png"], ["wall_render_n", "city_render_normal.png"], 
	["wall_stain", "city_stain.png"], ["wall_concrete", "city_concrete_albedo.png"], 
	["wall_concrete_n", "city_concrete_normal.png"]]



static var old_city_roof: = UserArgs.args.has("--oldcityroof")




static func cut_material(style_v: int, k: int) -> ShaderMaterial:
	var key: = (style_v + (16 if Autumn.on else 0)) * 64 + k
	if _cut_mats.has(key):
		return _cut_mats[key]
	var base: = material(style_v)
	var m: = ShaderMaterial.new()
	m.shader = load("res://shaders/panel_block_cut.gdshader")
	for prop in ["style", "burnt_lo", "burnt_hi", "war_burnt", "facade_aa", "overgrowth", "desert_roof", "roof_plate", 
			"roof_plate_mean", "city_walls", "wall_render", "wall_render_n", "wall_stain", "wall_concrete", 
			"wall_concrete_n", "heap_tone"] + PanelSkin.PARAMS + RUBBLE_SCANS.PARAMS + BLOCK_TOPS.PARAMS:
		m.set_shader_parameter(prop, base.get_shader_parameter(prop))
	m.set_shader_parameter("cut_y", float(k) * PanelLayout.STOREY_H + CUT_H)


	if ROOM_REAL.on():
		ROOM_REAL.register(m)
	else:
		ROOM_LOOKS.dress(m)



	if cut_sun:
		m.set_shader_parameter("cut_low_shadow", 1.0)
		m.set_shader_parameter("indoors", CUT_INDOORS)
	_cut_mats[key] = m
	return m


func chunk_index(s: int, k: int) -> int:
	return s * (storeys + 1) + k








func raise(arena_v: Node, L: PanelLayout, style_v: int, wreck_level: = 0.0) -> void :
	arena = arena_v
	layout = L
	style = style_v
	storeys = L.storeys
	name = "PanelBlock"
	var n_cells: = L.sections.size() * (storeys + 1)
	cell.resize(n_cells)
	cell.fill(1)
	_chunk_pieces.clear()
	_chunk_pieces.resize(n_cells)
	for i in n_cells:
		_chunk_pieces[i] = []
	_mesh.resize(n_cells)
	_body.resize(n_cells)
	L.war = clampi(int(wreck_level * 3.0 + 0.4), 0, 3)

	PanelDesert.dress_layout(L, style_v)
	wreck = wreck_level
	_deal_burnt()


	var cut: = BuildingGen.slice_ok and LoadSlices.active
	_cut_pieces()
	if cut:
		await CampaignBuild.point(&"block_pieces")
	var down: Array = _wreck(wreck_level) if wreck_level > 0.0 else []
	_deal_balconies()
	if cut:
		await CampaignBuild.point(&"block_wreck")
	_register_ground()
	_make_building()
	if cut:
		await CampaignBuild.point(&"block_shell")
	for s in L.sections.size():
		for k in storeys + 1:
			_build_body(s, k)
			_draw(s, k)
			if BuildingGen.slice_ok:
				await CampaignBuild.point(&"block_storey")
	_hang_slots()

	PanelDesert.roof_things(self)
	graph = StoreyGraph.new()
	graph.build(self)
	damage = PanelDamage.new()
	damage.setup(self)

	for sk: Array in down:

		rubbles.append(PanelRubble.make(self, int(sk[0]), int(sk[1]), GenRuins.active()))
	set_process(false)









func _wreck(level: float) -> Array:
	var L: = layout
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed ^ 16071
	var w0: = PackedFloat32Array()
	var wl: = PackedFloat32Array()
	w0.resize(cell.size())
	w0.fill(0.0)
	for p: PanelPiece in pieces:
		if p.bearing:
			w0[chunk_index(p.section, p.k)] += p.weight
	wl = w0.duplicate()
	var facade: Array = []
	for p: PanelPiece in pieces:
		if L.walls[p.wall].exterior:
			facade.append(p)
	var hits: = int(round(level * float(L.sections.size() * storeys) * 0.6))
	for _h in hits:
		var at: PanelPiece = facade[rng.randi() % facade.size()]
		var c: = at.aabb.get_center()
		var r: = rng.randf_range(0.5, 1.7)
		for p: PanelPiece in chunk_pieces(at.section, at.k):
			if not p.alive or not L.walls[p.wall].exterior:
				continue
			if (c.clamp(p.aabb.position, p.aabb.end) - c).length() > r:
				continue
			var ci: = chunk_index(p.section, p.k)
			if p.bearing and (wl[ci] - p.weight) / maxf(w0[ci], 0.001) < 0.64:
				continue
			p.alive = false
			p.hp = 0.0
			if p.bearing:
				wl[ci] -= p.weight
	for s in L.sections.size():
		if rng.randf() < level * 0.3:
			cell[chunk_index(s, storeys)] = 0
		elif PanelTear.on:

			for _r in int(round(level * rng.randf_range(0.5, 3.0))):
				var sec: = L.sections[s]
				roof_holes.append([s, Vector2(rng.randf_range(sec.u0 + 1.0, sec.u1 - 1.0), 
					rng.randf_range(1.0, PanelLayout.DEPTH - 1.0)), rng.randf_range(0.7, 1.6)])
	var down: Array = []
	if level > 0.55 and L.sections.size() >= 3 and rng.randf() < (level - 0.45) * 0.9:
		var s: = 1 + rng.randi() % (L.sections.size() - 2)
		var k0: = 0 if rng.randf() < 0.6 else rng.randi_range(1, maxi(storeys - 2, 1))
		for kk in range(k0, storeys + 1):
			cell[chunk_index(s, kk)] = 0
			for p: PanelPiece in chunk_pieces(s, kk):
				p.alive = false
				p.hp = 0.0
		down.append([s, k0])
	if GenRuins.active():
		_wreck_gen(level, down)
	return down











func _wreck_gen(level: float, down: Array) -> void :
	var L: = layout
	var n: = L.sections.size()
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed ^ 28237
	var gone: = {}
	for d: Array in down:
		gone[int(d[0])] = true

	if rng.randf() > 0.08 + level * 0.46:
		return
	var s: = 0 if rng.randf() < 0.5 else n - 1
	if gone.has(s):
		return
	var k0: = 0
	if n == 1:
		if level < 0.62:
			return
		k0 = 1
	elif rng.randf() >= 0.66:
		k0 = rng.randi_range(1, maxi(1, storeys - 1))
	_fell(s, k0)
	down.append([s, k0])
	gone[s] = true
	var both: = false
	if n == 2 and level > 0.7 and rng.randf() < (level - 0.6) * 1.6:
		var o: = n - 1 - s
		if not gone.has(o):

			var ko: = 1 if k0 == 0 else 0
			_fell(o, ko)
			down.append([o, ko])
			both = true
	if GenRuins.tell:
		print("[genruins] block at (%.0f, %.0f), %d sections x %d storeys, war %.2f: end %d down from storey %d%s" % [
			L.rect.get_center().x, L.rect.get_center().y, n, storeys, level, s, k0, ", the other down too" if both else ""])



func _fell(s: int, k0: int) -> void :
	for kk in range(k0, storeys + 1):
		cell[chunk_index(s, kk)] = 0
		for p: PanelPiece in chunk_pieces(s, kk):
			p.alive = false
			p.hp = 0.0



func _deal_burnt() -> void :
	var L: = layout
	_burnt.resize(L.sections.size() * storeys * PanelLayout.ROOMS)
	_burnt.fill(0)
	for w in L.walls:
		if not w.exterior:
			continue
		for k in storeys:
			for o: Dictionary in L.openings(w, k):
				if L.is_burnt(w, int(o.i), k) and int(o.room) >= 0:
					_burnt[(w.section * storeys + k) * PanelLayout.ROOMS + int(o.room)] = 1


func room_burnt(s: int, k: int, room: int) -> bool:
	if s < 0 or k < 0 or k >= storeys or room < 0:
		return false
	return _burnt[(s * storeys + k) * PanelLayout.ROOMS + room] == 1




func _cut_pieces() -> void :
	var L: = layout
	pieces.clear()
	_runs.clear()
	_keyed.clear()
	for wi in L.walls.size():
		var w: PanelLayout.Wall = L.walls[wi]
		for k in storeys:
			_cut_wall(wi, w, k)


func _cut_wall(wi: int, w: PanelLayout.Wall, k: int) -> void :
	var L: = layout
	var y0: = L.floor_y(k)
	var y1: = y0 + PanelLayout.STOREY_H
	if not w.exterior:
		y1 -= PanelLayout.SLAB_T
	var run_len: = w.length()
	var full: Array = []
	var is_facade: = w.exterior
	if is_facade:
		var ops: Array = L.openings(w, k)
		ops.sort_custom( func(a, b): return float(a.at) < float(b.at))
		var cursor: = 0.0
		for o: Dictionary in ops:
			var lo_t: float = float(o.at) - float(o.w) * 0.5
			var hi_t: float = float(o.at) + float(o.w) * 0.5
			if lo_t > cursor + 0.02:
				_piers(full, wi, w, k, cursor, lo_t, y0, y1)
			if float(o.lo) > 0.02:
				_piece(wi, w, k, PanelPiece.Role.SILL, int(o.i), lo_t, hi_t, y0, y0 + float(o.lo))
			if y0 + float(o.hi) < y1 - 0.02:
				_piece(wi, w, k, PanelPiece.Role.HEAD, int(o.i), lo_t, hi_t, y0 + float(o.hi), y1)
			cursor = hi_t
		if cursor < run_len - 0.02:
			_piers(full, wi, w, k, cursor, run_len, y0, y1)
	elif w.exterior:
		var n: = maxi(1, int(round(run_len / 3.0)))
		for i in n:
			full.append(_piece(wi, w, k, PanelPiece.Role.GABLE, -1, 
				run_len * float(i) / float(n), run_len * float(i + 1) / float(n), y0, y1))
	elif w.t < PanelLayout.CROSS_T * 0.75:

		full.append(_piece(wi, w, k, PanelPiece.Role.HALF, -1, 0.0, run_len, y0, y1))
	else:
		var doors: Array = L.doorways(w, k)
		doors.sort_custom( func(a, b): return float(a.at) < float(b.at))
		var cursor: = 0.0
		var di: = 0
		for d: Dictionary in doors:
			var lo_t: float = float(d.at) - float(d.w) * 0.5
			var hi_t: float = float(d.at) + float(d.w) * 0.5
			if lo_t > cursor + 0.02:
				full.append(_piece(wi, w, k, PanelPiece.Role.CROSS, -1, cursor, lo_t, y0, y1))
			if y0 + PanelLayout.DOOR_HEAD < y1 - 0.02:
				_piece(wi, w, k, PanelPiece.Role.LINTEL, di, lo_t, hi_t, y0 + PanelLayout.DOOR_HEAD, y1)
			cursor = hi_t
			di += 1
		if cursor < run_len - 0.02:
			full.append(_piece(wi, w, k, PanelPiece.Role.CROSS, -1, cursor, run_len, y0, y1))
	_runs[Vector2i(wi, k)] = full




func _piers(full: Array, wi: int, w: PanelLayout.Wall, k: int, t0: float, t1: float, 
		y0: float, y1: float) -> void :
	var n: = maxi(1, int(ceil((t1 - t0) / 3.1)))
	for i in n:
		full.append(_piece(wi, w, k, PanelPiece.Role.PIER, -1, 
			lerpf(t0, t1, float(i) / float(n)), lerpf(t0, t1, float(i + 1) / float(n)), y0, y1))


func _piece(wi: int, w: PanelLayout.Wall, k: int, role: int, hole: int, 
		t0: float, t1: float, y0: float, y1: float) -> PanelPiece:
	var p: = PanelPiece.new()
	p.id = pieces.size()
	p.wall = wi
	p.section = w.section
	p.k = k
	p.role = role
	p.hole = hole
	p.t0 = t0
	p.t1 = t1
	p.y0 = y0
	p.y1 = y1
	p.aabb = _piece_box(w, t0, t1, y0, y1)
	var area: = (t1 - t0) * (y1 - y0)
	match role:
		PanelPiece.Role.PIER:
			p.weight = area * 0.55
		PanelPiece.Role.GABLE:
			p.weight = area * 0.8
		PanelPiece.Role.CROSS:
			p.weight = area * (1.0 if w.bearing else 0.0)
		PanelPiece.Role.HALF:
			p.weight = area * 0.75
		_:
			p.weight = 0.0
	p.bearing = p.weight > 0.0
	pieces.append(p)
	(_chunk_pieces[chunk_index(w.section, k)] as Array).append(p)
	if role == PanelPiece.Role.SILL or role == PanelPiece.Role.HEAD or role == PanelPiece.Role.LINTEL:
		_keyed[Vector4i(wi, k, role, hole)] = p
	return p


func _piece_box(w: PanelLayout.Wall, t0: float, t1: float, y0: float, y1: float) -> AABB:
	var L: = layout
	var ht: = w.t * 0.5
	var a: Vector3
	var b: Vector3
	if w.along_u():
		a = L.to_world(w.a.x + t0, w.a.y - ht, y0)
		b = L.to_world(w.a.x + t1, w.a.y + ht, y1)
	else:
		a = L.to_world(w.a.x - ht, w.a.y + t0, y0)
		b = L.to_world(w.a.x + ht, w.a.y + t1, y1)
	var lo: = Vector3(minf(a.x, b.x), y0, minf(a.z, b.z))
	var hi: = Vector3(maxf(a.x, b.x), y1, maxf(a.z, b.z))
	return AABB(lo, hi - lo)


func chunk_pieces(s: int, k: int) -> Array:
	if k >= storeys:
		return []
	return _chunk_pieces[chunk_index(s, k)]





func neighbour_along(p: PanelPiece, d: Vector3):
	var w: PanelLayout.Wall = layout.walls[p.wall]
	var run_dir: = layout.to_world(w.b.x, w.b.y) - layout.to_world(w.a.x, w.a.y)
	var fwd: = run_dir.dot(d) > 0.0
	var edge: = p.t1 if fwd else p.t0
	var full: Array = _runs.get(Vector2i(p.wall, p.k), [])
	for q: PanelPiece in full:
		if q == p:
			continue
		if fwd and absf(q.t0 - edge) < 0.03:
			return q
		if not fwd and absf(q.t1 - edge) < 0.03:
			return q
	return null




func end_open(p: PanelPiece, d: Vector3) -> bool:
	var w: PanelLayout.Wall = layout.walls[p.wall]
	if not w.exterior:
		return false
	if not w.along_u():


		return not FaceFix.old and _corner_facade_gone(p, d)
	return _facade_end_open(p, d)



func _corner_facade_gone(p: PanelPiece, d: Vector3) -> bool:
	var g: PanelLayout.Wall = layout.walls[p.wall]
	var street: = d.dot(layout.v_dir()) > 0.0
	var lo_end: = g.side == PanelLayout.Side.GABLE_LO
	for wi in layout.walls.size():
		var w: PanelLayout.Wall = layout.walls[wi]
		if w.section != p.section or not w.exterior or not w.along_u():
			continue
		if (w.side == PanelLayout.Side.STREET) != street:
			continue
		for q: PanelPiece in _runs.get(Vector2i(wi, p.k), []):
			if (lo_end and q.t0 <= 0.01) or ( not lo_end and q.t1 >= w.length() - 0.01):
				return not q.alive
	return false


func _facade_end_open(p: PanelPiece, d: Vector3) -> bool:
	var sgn: = 1.0 if d.dot(layout.u_dir()) > 0.0 else -1.0
	return section_open(p.section, sgn, p.k) or _gable_gone(p.section, p.k, sgn)


func _gable_gone(s: int, k: int, sgn: float) -> bool:
	var n: = layout.sections.size()
	if (sgn < 0.0 and s != 0) or (sgn > 0.0 and s != n - 1):
		return false
	for wi in layout.walls.size():
		var w: PanelLayout.Wall = layout.walls[wi]
		if w.section != s or not w.exterior:
			continue
		if (sgn < 0.0 and w.side == PanelLayout.Side.GABLE_LO) or (sgn > 0.0 and w.side == PanelLayout.Side.GABLE_HI):
			for q: PanelPiece in _runs.get(Vector2i(wi, k), []):
				if not q.alive:
					return true
	return false




func section_open(s: int, sgn: float, k: = 0) -> bool:
	var t: = s + (1 if sgn > 0.0 else -1)
	if t < 0 or t >= layout.sections.size():
		return false
	return cell[chunk_index(t, clampi(k, 0, storeys))] == 0


func top_open(p: PanelPiece) -> bool:
	if p.k >= storeys - 1:
		return not roof_alive(p.section)
	if cell[chunk_index(p.section, p.k + 1)] == 0:
		return true
	var above: = _same_place(p, p.k + 1)
	return above != null and not above.alive


func bottom_open(p: PanelPiece) -> bool:
	if p.k == 0:
		return false
	var below: = _same_place(p, p.k - 1)
	return below != null and not below.alive



func _same_place(p: PanelPiece, k: int) -> PanelPiece:
	if k < 0 or k >= storeys:
		return null
	if p.role == PanelPiece.Role.SILL or p.role == PanelPiece.Role.HEAD or p.role == PanelPiece.Role.LINTEL:
		return _keyed.get(Vector4i(p.wall, k, p.role, p.hole))
	for q: PanelPiece in _runs.get(Vector2i(p.wall, k), []):
		if absf(q.t0 - p.t0) < 0.05 and absf(q.t1 - p.t1) < 0.05:
			return q
	return null




func opening_framed(wi: int, k: int, i: int) -> bool:
	var sill = _keyed.get(Vector4i(wi, k, PanelPiece.Role.SILL, i))
	var head = _keyed.get(Vector4i(wi, k, PanelPiece.Role.HEAD, i))
	if sill != null and not (sill as PanelPiece).alive:
		return false
	if head != null and not (head as PanelPiece).alive:
		return false
	var ref: PanelPiece = head if head != null else sill
	if ref == null:
		return true
	for d in [layout.u_dir(), - layout.u_dir()]:
		var flank = _pier_beside(ref, d)
		if flank != null and not (flank as PanelPiece).alive:
			return false
	return true


func _pier_beside(p: PanelPiece, d: Vector3):
	var w: PanelLayout.Wall = layout.walls[p.wall]
	var run_dir: = layout.to_world(w.b.x, w.b.y) - layout.to_world(w.a.x, w.a.y)
	var fwd: = run_dir.dot(d) > 0.0
	var edge: = p.t1 if fwd else p.t0
	for q: PanelPiece in _runs.get(Vector2i(p.wall, p.k), []):
		if fwd and absf(q.t0 - edge) < 0.03:
			return q
		if not fwd and absf(q.t1 - edge) < 0.03:
			return q
	return null


func slab_alive(s: int, k: int) -> bool:
	return k < storeys and cell[chunk_index(s, k)] == 1


func stair_alive(s: int, k: int) -> bool:
	return slab_alive(s, k)


func balcony_alive(s: int, k: int, side: int) -> bool:
	if not slab_alive(s, k):
		return false
	var i: = balcony_index(s, k, side)
	return i >= _balc_dead.size() or _balc_dead[i] == 0





func balcony_index(s: int, k: int, side: int) -> int:
	return (s * storeys + k) * 2 + side




func balcony_id(s: int, k: int, side: int) -> int:
	return pieces.size() + balcony_index(s, k, side)


func balcony_dealt(s: int, k: int, side: int) -> bool:
	var sec: = layout.sections[s]
	return k > 0 and k < sec.balcony.size() and bool(sec.balcony[k][side])



func balconies_standing() -> Array:
	var out: Array = []
	for s in layout.sections.size():
		for k in range(1, storeys):
			for side in 2:
				if balcony_dealt(s, k, side) and balcony_alive(s, k, side):
					out.append([s, k, side])
	return out



func _street_wall(s: int) -> int:
	for wi in layout.walls.size():
		var w: PanelLayout.Wall = layout.walls[wi]
		if w.section == s and w.exterior and w.side == PanelLayout.Side.STREET:
			return wi
	return -1



func balcony_held(s: int, k: int, side: int) -> bool:
	var wi: = _street_wall(s)
	if wi < 0:
		return true
	var head = _keyed.get(Vector4i(wi, k, PanelPiece.Role.HEAD, 1 if side == 0 else 3))
	if head == null:
		return true
	var flanks: = 0
	var standing: = 0
	for d in [layout.u_dir(), - layout.u_dir()]:
		var f = _pier_beside(head, d)
		if f != null:
			flanks += 1
			if (f as PanelPiece).alive:
				standing += 1
	return flanks == 0 or standing > 0




func _deal_balconies() -> void :
	var n: = layout.sections.size() * storeys * 2
	_balc_dead.resize(n)
	_balc_dead.fill(0)
	_balc_hp.resize(n)
	_balc_hp.fill(1.0)
	_balc_shapes.clear()
	if PanelBalcony.old:
		return
	for s in layout.sections.size():
		for k in range(1, storeys):
			for side in 2:
				if balcony_dealt(s, k, side) and (PanelBalcony.gone_before(layout, s, k, side)
						or not balcony_held(s, k, side)):
					_balc_dead[balcony_index(s, k, side)] = 1



func hurt_balcony(idx: int, dmg: float) -> bool:
	if idx < 0 or idx >= _balc_hp.size() or _balc_dead[idx] == 1:
		return false
	_balc_hp[idx] -= dmg / PanelBalcony.TOUGH
	return _balc_hp[idx] <= 0.0




func kill_balcony(idx: int, share: = 1.0) -> void :
	if PanelBalcony.old or idx < 0 or idx >= _balc_dead.size() or _balc_dead[idx] == 1:
		return
	var side: = idx % 2
	var s: = (idx / 2) / storeys
	var k: = (idx / 2) % storeys
	if not balcony_dealt(s, k, side):
		return
	_balc_dead[idx] = 1
	_balc_hp[idx] = 0.0
	for sh in _balc_shapes.get(idx, []):
		if sh != null and is_instance_valid(sh):
			(sh as Node).queue_free()
	_balc_shapes.erase(idx)
	if not slab_alive(s, k):
		return
	redraw_later(s, k)

	if k > 1:
		redraw_later(s, k - 1)
	var tmp: = PanelPiece.new()
	tmp.id = pieces.size() + idx
	tmp.wall = _street_wall(s)
	tmp.section = s
	tmp.k = k
	tmp.role = PanelPiece.Role.SILL
	tmp.t1 = PanelLayout.BALCONY_W
	tmp.y0 = layout.floor_y(k) - 0.15
	tmp.y1 = layout.floor_y(k) + PanelBalcony.APRON_H
	tmp.aabb = PanelBalcony.box(layout, s, k, side)
	if tmp.wall >= 0:
		debris(tmp, share)




func drop_unheld_balconies(s: int, k: int, share: = 1.0) -> void :
	if PanelBalcony.old or k <= 0 or k >= storeys:
		return
	for side in 2:
		if balcony_dealt(s, k, side) and balcony_alive(s, k, side) and not balcony_held(s, k, side):
			kill_balcony(balcony_index(s, k, side), share)


func roof_alive(s: int) -> bool:
	return cell[chunk_index(s, storeys)] == 1








func _register_ground() -> void :
	var L: = layout
	for p: PanelPiece in pieces:
		if p.k != 0 or not p.alive:
			continue
		var w: PanelLayout.Wall = L.walls[p.wall]
		var c: = p.aabb.get_center()
		var base: = Vector3(c.x, p.y0, c.z)
		var opts: = {"dress": false, "fixed": true}
		var inward: = - _outward_of(w)
		if w.exterior and inward.length_squared() > 0.5:
			opts["dry"] = inward
		else:
			opts["dry"] = Vector3.UP
		match p.role:
			PanelPiece.Role.SILL:
				if w.exterior:
					opts["window"] = inward
			PanelPiece.Role.HEAD, PanelPiece.Role.LINTEL:
				opts["walk"] = false
				opts["slots"] = false
				opts["sight"] = false
		p.box_id = arena.add_box(base, p.aabb.size, null, opts)



	for s in L.sections.size():
		var g: = L.stair_geometry(s)
		var shaft: = L.world_rect(Rect2(g.inner.x, PanelLayout.FACADE_T * 0.5, 
			g.inner.y - g.inner.x, PanelLayout.LANDING_V - PanelLayout.FACADE_T * 0.5))
		arena.add_box(Vector3(shaft.get_center().x, 0.0, shaft.get_center().y), 
			Vector3(shaft.size.x, 1.0, shaft.size.y), null, {"phantom": true})


	fit_ids.clear()
	for s in L.sections.size():
		var ids: = PackedInt32Array()

		if cell[chunk_index(s, 0)] == 0:
			fit_ids.append(ids)
			continue

		for f: Array in L.mall_fittings(s) + L.ground_fittings(s):
			var r: Rect2 = L.world_rect(f[0])
			var id: int = arena.add_box(Vector3(r.get_center().x, 0.0, r.get_center().y), 
				Vector3(r.size.x, float(f[1]), r.size.y), null, {"dress": false, "fixed": true})
			if id >= 0:
				ids.append(id)
		fit_ids.append(ids)



func outward(w: PanelLayout.Wall) -> Vector3:
	return _outward_of(w)


func _outward_of(w: PanelLayout.Wall) -> Vector3:
	match w.side:
		PanelLayout.Side.YARD:
			return - layout.v_dir()
		PanelLayout.Side.STREET:
			return layout.v_dir()
		PanelLayout.Side.GABLE_LO:
			return - layout.u_dir()
		PanelLayout.Side.GABLE_HI:
			return layout.u_dir()
	return Vector3.ZERO




func _make_building() -> void :
	var L: = layout
	var b: = BuildingGen.Building.new()
	b.rect = L.rect
	b.centre = Vector3(L.rect.get_center().x, 0.0, L.rect.get_center().y)
	b.wings.append(L.rect)
	b.wing_h = PackedFloat32Array([L.roof_y()])
	b.has_upper = true
	b.upper_y = PanelLayout.STOREY_H
	b.stair_foot = L.landing_point(0, 0)
	b.stair_head = L.landing_point(0, 1)
	b.block = self
	b.focus_floor = 1

	for s in L.sections.size():
		for room in PanelLayout.ROOMS:
			var r: = BuildingGen.Room.new()
			r.rect = L.world_rect(L.room_rect(s, room))
			r.centre = Vector3(r.rect.get_center().x, 0.0, r.rect.get_center().y)
			b.rooms.append(r)
	for wi in L.walls.size():
		var w: PanelLayout.Wall = L.walls[wi]
		var run0: = L.to_world(w.a.x, w.a.y)
		var run1: = L.to_world(w.b.x, w.b.y)
		var dir: = (run1 - run0).normalized()
		if w.exterior:
			for o: Dictionary in L.openings(w, 0):
				var op: = BuildingGen.Opening.new()
				op.pos = run0 + dir * float(o.at)
				op.normal = _outward_of(w)
				op.exterior = true
				op.is_door = int(o.hole) == PanelLayout.Hole.ENTRANCE
				op.wall_h = PanelLayout.STOREY_H
				var sill = _keyed.get(Vector4i(wi, 0, PanelPiece.Role.SILL, int(o.i)))
				var head = _keyed.get(Vector4i(wi, 0, PanelPiece.Role.HEAD, int(o.i)))
				op.sill_id = (sill as PanelPiece).box_id if sill != null else -1
				op.head_id = (head as PanelPiece).box_id if head != null else -1
				b.openings.append(op)
				if op.is_door:
					b.doors.append(op)
				else:
					b.windows.append(op)
		else:
			var di: = 0
			for d: Dictionary in L.doorways(w, 0):
				var op: = BuildingGen.Opening.new()
				op.pos = run0 + dir * float(d.at)
				op.normal = Vector3( - dir.z, 0.0, dir.x)
				op.is_door = true
				op.wall_h = PanelLayout.STOREY_H
				var lint = _keyed.get(Vector4i(wi, 0, PanelPiece.Role.LINTEL, di))
				op.head_id = (lint as PanelPiece).box_id if lint != null else -1
				b.openings.append(op)
				di += 1
	for r: BuildingGen.Room in b.rooms:
		for op: BuildingGen.Opening in b.openings:
			if r.rect.grow(0.4).has_point(Vector2(op.pos.x, op.pos.z)):
				r.doors.append(op)
	building = b







func _build_body(s: int, k: int) -> void :
	var ci: = chunk_index(s, k)
	var old: StaticBody3D = _body[ci]
	if old != null and is_instance_valid(old):
		old.queue_free()
	_body[ci] = null
	if cell[ci] == 0:
		return
	var body: = StaticBody3D.new()
	body.collision_layer = LAYER
	body.collision_mask = 0
	body.name = "Body_%d_%d" % [s, k]
	add_child(body)
	_body[ci] = body
	var L: = layout
	if k == storeys:
		_roof_body(body, s)
		return
	if k > 0:
		for p: PanelPiece in chunk_pieces(s, k):
			if p.alive:
				p.shape = _shape(body, p.aabb)
		_slab_body(body, s, k, L.floor_y(k))
		var sec: = L.sections[s]
		for side in 2:

			if k < sec.balcony.size() and sec.balcony[k][side] and balcony_alive(s, k, side):
				var uc: = sec.u0 + (PanelLayout.WINDOW_PITCH * 1.5 if side == 0 else PanelLayout.WINDOW_PITCH * 3.5)
				var v0: = PanelLayout.DEPTH + PanelLayout.FACADE_T * 0.5
				var v1: = v0 + PanelLayout.BALCONY_D
				var hw: = PanelLayout.BALCONY_W * 0.5
				var y: = L.floor_y(k)
				_balc_shapes[balcony_index(s, k, side)] = [
					_shape(body, _lbox(uc - hw, v0, uc + hw, v1, y - 0.15, y)), 
					_shape(body, _lbox(uc - hw, v1 - 0.06, uc + hw, v1, y, y + 1.0))]
	_stair_body(body, s, k)


func _slab_body(body: StaticBody3D, s: int, k: int, y: float) -> void :
	var L: = layout
	var sec: = L.sections[s]
	var uw: = sec.u0 + PanelLayout.FLAT_W
	var ue: = uw + PanelLayout.STAIR_W
	var y0: = y - PanelLayout.SLAB_T
	_shape(body, _lbox(sec.u0, 0.0, uw, PanelLayout.DEPTH, y0, y))
	_shape(body, _lbox(ue, 0.0, sec.u1, PanelLayout.DEPTH, y0, y))


	_shape(body, _lbox(uw, PanelLayout.LANDING_V, ue, PanelLayout.DEPTH, y0, y))


func _stair_body(body: StaticBody3D, s: int, k: int) -> void :
	var L: = layout
	var g: = L.stair_geometry(s)
	var y0: = L.floor_y(k)
	var yh: = y0 + PanelLayout.STOREY_H * 0.5
	var y1: = L.floor_y(k + 1)
	_ramp(body, (g.a.x + g.a.y) * 0.5, PanelLayout.LANDING_V, y0, PanelLayout.HALF_V, yh)
	_ramp(body, (g.b.x + g.b.y) * 0.5, PanelLayout.HALF_V, yh, PanelLayout.LANDING_V, y1)
	var hl: Rect2 = g.half
	_shape(body, _lbox(hl.position.x, hl.position.y, hl.end.x, hl.end.y, yh - 0.18, yh))





func _ramp(body: StaticBody3D, u: float, va: float, ya: float, vb: float, yb: float) -> void :
	var L: = layout
	var a: = L.to_world(u, va, ya)
	var b: = L.to_world(u, vb, yb)
	var along: = b - a
	var length: = along.length() + 0.4
	var fwd: = along.normalized()
	var across: = L.u_dir()
	var up: = fwd.cross(across).normalized()
	if up.y < 0.0:
		up = - up
	across = up.cross(fwd).normalized()
	var basis: = Basis(across, up, fwd)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(PanelLayout.FLIGHT_W, 0.2, length)
	cs.shape = bs
	cs.transform = Transform3D(basis, (a + b) * 0.5 - up * 0.1)
	body.add_child(cs)


func _roof_body(body: StaticBody3D, s: int) -> void :
	var L: = layout
	var sec: = L.sections[s]
	var top: = L.roof_y()
	_slab_body(body, s, storeys, top)
	var pt: = PanelLayout.FACADE_T
	var ph: = PanelLayout.PARAPET_H
	var uw: = sec.u0 + PanelLayout.FLAT_W
	var ue: = uw + PanelLayout.STAIR_W
	_shape(body, _lbox(sec.u0, - pt * 0.5, uw, pt * 0.5, top, top + ph))
	_shape(body, _lbox(ue, - pt * 0.5, sec.u1, pt * 0.5, top, top + ph))
	_shape(body, _lbox(sec.u0, PanelLayout.DEPTH - pt * 0.5, sec.u1, PanelLayout.DEPTH + pt * 0.5, top, top + ph))
	if s == 0:
		_shape(body, _lbox( - pt * 0.5, 0.0, pt * 0.5, PanelLayout.DEPTH, top, top + ph))
	if s == L.sections.size() - 1:
		_shape(body, _lbox(L.length - pt * 0.5, 0.0, L.length + pt * 0.5, PanelLayout.DEPTH, top, top + ph))
	for hp: Array in L.hut_parts(s):
		_shape(body, _lbox(hp[0], hp[1], hp[2], hp[3], hp[4], hp[5]))


func _lbox(u0: float, v0: float, u1: float, v1: float, y0: float, y1: float) -> AABB:
	var a: = layout.to_world(u0, v0, y0)
	var b: = layout.to_world(u1, v1, y1)
	var lo: = Vector3(minf(a.x, b.x), minf(y0, y1), minf(a.z, b.z))
	var hi: = Vector3(maxf(a.x, b.x), maxf(y0, y1), maxf(a.z, b.z))
	return AABB(lo, hi - lo)


func _shape(body: StaticBody3D, bx: AABB) -> CollisionShape3D:
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = bx.size
	cs.shape = bs
	cs.position = bx.get_center()
	body.add_child(cs)
	return cs




func _draw(s: int, k: int) -> void :
	var ci: = chunk_index(s, k)

	if _job_pm != null and _job_sk == Vector2i(s, k):
		_job_pm = null
	var old: MeshInstance3D = _mesh[ci]
	if old != null and is_instance_valid(old):
		old.queue_free()
	_mesh[ci] = null
	if cell[ci] == 0:

		if k == storeys:
			RoofTerrace.section_down(self, s)
		return
	var pm: = PanelMesh.new(layout)
	if k == storeys:
		pm.draw_roof(self, s)
	else:
		pm.draw_storey(self, s, k)
	var m: = pm.commit(material(style))
	if m == null:
		return
	var mi: = MeshInstance3D.new()
	mi.mesh = m
	mi.name = "Storey_%d_%d" % [s, k]
	add_child(mi)
	_mesh[ci] = mi

	if k == storeys:
		CommTower.attach(self, s, mi)
	drawn_meshes += 1
	drawn_verts += pm.vertex_count()
	_apply_focus_to(s, k)






func redraw_later(s: int, k: int) -> void :
	if s < 0 or s >= layout.sections.size() or k < 0 or k > storeys:
		return
	if BlockHitFX.on and game() != null:
		if not _queued:
			_queued = true
			_waiting.append(self)
	elif _dirty.is_empty():
		call_deferred(&"_flush_redraw")
	_dirty[Vector2i(s, k)] = true



static var _waiting: Array = []


const REDRAW_US: = 2500







static var old_storey_redraw: = UserArgs.args.has("--oldstoreyredraw")

var _queued: = false

var _job_sk: = Vector2i(-1, -1)
var _job_pm: PanelMesh = null




static func pump_redraws(budget_us: int) -> bool:
	if _waiting.is_empty():
		return false
	var t0: = Time.get_ticks_usec()
	var drew: = false
	while not _waiting.is_empty():
		var b = _waiting[0]
		if not is_instance_valid(b):
			_waiting.pop_front()
			continue
		var blk: = b as PanelBlock

		if blk._job_pm != null and blk.cell[blk.chunk_index(blk._job_sk.x, blk._job_sk.y)] == 0:
			blk._job_pm = null
		if blk._job_pm == null:

			if not blk._stale_heaps.is_empty():
				blk._remake_stale()
				drew = true
				if Time.get_ticks_usec() - t0 > budget_us:
					break
				continue
			if blk._dirty.is_empty():
				_waiting.pop_front()
				blk._queued = false
				continue
			var sk: Vector2i = blk._dirty.keys()[0]
			blk._dirty.erase(sk)
			drew = true
			if old_storey_redraw or sk.y >= blk.storeys or blk.cell[blk.chunk_index(sk.x, sk.y)] == 0:
				blk._draw(sk.x, sk.y)
				if Time.get_ticks_usec() - t0 > budget_us:
					break
				continue
			blk._job_sk = sk
			blk._job_pm = PanelMesh.new(blk.layout)
			blk._job_pm.begin_storey(blk, sk.x, sk.y)
		drew = true
		while not blk._job_pm.step_storey():
			if Time.get_ticks_usec() - t0 > budget_us:
				return drew
		blk._commit_job()
		if Time.get_ticks_usec() - t0 > budget_us:
			break
	return drew




func _commit_job() -> void :
	var sk: = _job_sk
	var pm: = _job_pm
	_job_pm = null
	_job_sk = Vector2i(-1, -1)
	var ci: = chunk_index(sk.x, sk.y)
	if cell[ci] == 0:
		return
	var old: MeshInstance3D = _mesh[ci]
	if old != null and is_instance_valid(old):
		old.queue_free()
	_mesh[ci] = null
	var m: = pm.commit(material(style))
	if m == null:
		return
	var mi: = MeshInstance3D.new()
	mi.mesh = m
	mi.name = "Storey_%d_%d" % [sk.x, sk.y]
	add_child(mi)
	_mesh[ci] = mi
	drawn_meshes += 1
	drawn_verts += pm.vertex_count()
	_apply_focus_to(sk.x, sk.y)


func _flush_redraw() -> void :
	var todo: = _dirty.keys()
	_dirty.clear()
	_waiting.erase(self)
	_queued = false
	_job_pm = null
	for sk: Vector2i in todo:
		_draw(sk.x, sk.y)




static var cut_sun: bool = not UserArgs.args.has("--blockshade")

const CUT_INDOORS: = 1.0





var walls_down: = true


var ruin_cut: = false


func set_walls_down(v: bool) -> void :
	if v == walls_down:
		return
	walls_down = v
	if focus >= 0 and focus < storeys:
		for s in layout.sections.size():
			_apply_focus_to(s, focus)


func set_ruin_cut(v: bool) -> void :
	if v == ruin_cut:
		return
	ruin_cut = v
	for s in layout.sections.size():
		_apply_focus_to(s, storeys - 1)



func open_top() -> bool:
	for s in layout.sections.size():
		if not roof_alive(s) and cell[chunk_index(s, storeys - 1)] == 1:
			return true
	return false




func set_focus(k: int) -> void :
	if k == focus:
		return
	focus = k
	for s in layout.sections.size():
		for kk in storeys + 1:
			_apply_focus_to(s, kk)
	for h: PanelRubble in rubbles:
		h.apply_focus(self)


func _apply_focus_to(s: int, k: int) -> void :
	var mi: MeshInstance3D = _mesh[chunk_index(s, k)]
	if mi == null or not is_instance_valid(mi):
		return
	var hidden: = focus >= 0 and k > focus




	if cut_sun:
		mi.visible = not hidden
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	else:
		mi.visible = true
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if hidden\
		else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	var cut: = focus >= 0 and focus < storeys and k == focus and walls_down

	if ruin_cut and focus < 0 and k == storeys - 1 and not roof_alive(s):
		cut = true
	mi.material_override = cut_material(style, k) if cut else null

	if k < storeys:
		ROOM_REAL.touch(self, s, k, cut)







func _hang_slots() -> void :
	var L: = layout
	slots.clear()
	for wi in L.walls.size():
		var w: PanelLayout.Wall = L.walls[wi]
		if not w.exterior:
			continue
		var run0: = L.to_world(w.a.x, w.a.y)
		var run1: = L.to_world(w.b.x, w.b.y)
		var dir: = (run1 - run0).normalized()
		var inward: = - _outward_of(w)
		for k in range(1, storeys):
			for o: Dictionary in L.openings(w, k):
				if int(o.hole) == PanelLayout.Hole.BALCONY:
					continue




				if int(o.hole) == PanelLayout.Hole.STAIR_WINDOW and not old_stair_slots:
					continue
				var at: = run0 + dir * float(o.at)
				var y: = L.floor_y(k)
				var pos: = Vector3(at.x, y, at.z) + inward * (w.t * 0.5 + CoverSystem.STANDOFF)
				var cp: = _slot(pos, inward, CoverPoint.Kind.LOW, w.section, k)
				cp.half_width = float(o.w) * 0.5
				var lip: = Vector3(at.x, y + float(o.lo), at.z) + inward * (w.t * 0.5)
				cp.brace_at = lip
				cp.mount_at = lip
				cp.set_mass_slab(lip)




	for wi in L.walls.size():
		var w: PanelLayout.Wall = L.walls[wi]
		if w.exterior or w.doors.is_empty():
			continue





		if is_equal_approx(w.a.x, w.b.x):
			continue
		var run0: = L.to_world(w.a.x, w.a.y)
		var run1: = L.to_world(w.b.x, w.b.y)
		var dir: = (run1 - run0).normalized()
		for k in range(1, storeys):
			for d: Dictionary in L.doorways(w, k):
				var mouth: bool = int(d.neg) == PanelLayout.Room.STAIR
				var room: int = int(d.neg) if int(d.pos) == PanelLayout.Room.HALL else int(d.pos)

				var into: = L.v_dir() * (-1.0 if int(d.pos) == PanelLayout.Room.HALL else 1.0)
				var mid: = run0 + dir * float(d.at)



				var sides: Array = [-1.0, 1.0] if mouth or not old_jambs else\
				[-1.0 if (L.seed + w.section + k + room) % 2 == 0 else 1.0]
				for sg: float in sides:
					var edge: = mid + dir * sg * (float(d.w) * 0.5 + CoverSystem.END_INSET)




					if mouth and not BuildingGen.old_roof_places:
						var hp0: = Vector3(edge.x, L.floor_y(k), edge.z) - into * (w.t * 0.5 + CoverSystem.STANDOFF)
						var hc0: = _slot(hp0, - into, CoverPoint.Kind.HIGH, w.section, k)
						hc0.lean_axis = - dir * sg
						hc0.half_width = 0.5
						continue
					var pos: = Vector3(edge.x, L.floor_y(k), edge.z) + into * (w.t * 0.5 + CoverSystem.STANDOFF)
					var cp: = _slot(pos, into, CoverPoint.Kind.HIGH, w.section, k)
					cp.lean_axis = - dir * sg
					cp.half_width = 0.5
					if old_jambs:
						continue
					var hp: = Vector3(edge.x, L.floor_y(k), edge.z) - into * (w.t * 0.5 + CoverSystem.STANDOFF)
					var hc: = _slot(hp, - into, CoverPoint.Kind.HIGH, w.section, k)
					hc.lean_axis = - dir * sg
					hc.half_width = 0.5



	HALL_JAMB.hang_all(self)



	var top: = L.roof_y()
	for s in L.sections.size():
		var sec: = L.sections[s]
		var uw: = sec.u0 + PanelLayout.FLAT_W
		var ue: = uw + PanelLayout.STAIR_W
		var edges: = [[sec.u0, sec.u1, PanelLayout.DEPTH, true, 1.0]]
		edges.append([sec.u0, uw, 0.0, true, -1.0])
		edges.append([ue, sec.u1, 0.0, true, -1.0])
		if s == 0:
			edges.append([0.0, PanelLayout.DEPTH, 0.0, false, -1.0])
		if s == L.sections.size() - 1:
			edges.append([0.0, PanelLayout.DEPTH, L.length, false, 1.0])
		for e in edges:
			var a: float = e[0]
			var b: float = e[1]
			var n: = BLOCK_TAKE.parapet_places(b - a)
			for i in n:
				var t: = lerpf(a + 0.6, b - 0.6, (float(i) + 0.5) / float(n))
				var off: float = PanelLayout.FACADE_T * 0.5 + CoverSystem.STANDOFF
				var pos: Vector3
				var outward: Vector3
				var at: float = e[2]
				var sgn: float = e[4]
				if bool(e[3]):
					pos = L.to_world(t, at - sgn * off, top)
					outward = L.v_dir() * sgn
				else:
					pos = L.to_world(at - sgn * off, t, top)
					outward = L.u_dir() * sgn
				var cp: = _slot(pos, - outward, CoverPoint.Kind.LOW, s, storeys)
				cp.half_width = 1.1
				var lip: = pos + outward * CoverSystem.STANDOFF + Vector3(0, PanelLayout.PARAPET_H, 0)
				cp.brace_at = lip
				cp.mount_at = lip
				cp.set_mass_slab(lip)
	building.upper_slots = slots


func _slot(pos: Vector3, normal: Vector3, kind: int, s: int, k: int) -> CoverPoint:
	var cp: = CoverPoint.new()

	if cell[chunk_index(s, mini(k, storeys))] == 0:
		return cp
	cp.position = pos
	cp.normal = normal
	cp.kind = kind
	cp.upper = true
	cp.access = layout.landing_point(s, 0)
	cp.climb = float(k) * StoreyGraph.CLIMB_M
	slots.append(cp)
	return cp





func storey_of(p: Vector3) -> int:
	if not layout.rect.grow(0.2).has_point(Vector2(p.x, p.z)):
		return -1
	return layout.storey_of_y(p.y)



func section_of(p: Vector3) -> int:
	var q: = layout.to_local(p)
	return clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, layout.sections.size() - 1)


func summary() -> String:
	return "%s; %d pieces, %d slots" % [layout.summary(), pieces.size(), slots.size()]









func game():
	if arena == null:
		return null
	var g = arena.get_parent()
	return g if g != null and g.has_method("rebuild_terrain_near") else null




func take_blast(at: Vector3, radius: float, power: float) -> Rect2:
	if damage == null:
		return Rect2()
	return damage.take_blast(at, radius, power)


func _process(delta: float) -> void :
	if damage == null or not damage.tick(delta):
		set_process(false)




func debris(p: PanelPiece, share: = 1.0) -> void :
	var g = game()
	if g == null:
		return
	var c: = p.aabb.get_center()
	var w: PanelLayout.Wall = layout.walls[p.wall]
	var out: Vector3 = _outward_of(w) if w.exterior else Vector3.UP * 0.3
	if g.has_method("spawn_dust"):
		g.spawn_dust(c + out * 0.4, out + Vector3(0, 0.35, 0), 5, 1.6, 2.6)


	var hit_fx: = BlockHitFX.of(g)
	if hit_fx != null:
		hit_fx.debris.from_piece(self, p, share)
		return
	var fx = g.get("collapse_fx")
	if fx != null:
		var r: = Rect2(Vector2(p.aabb.position.x, p.aabb.position.z), Vector2(p.aabb.size.x, p.aabb.size.z)).grow(0.2)
		var rng: = RandomNumberGenerator.new()
		rng.seed = p.id * 7919 + layout.seed
		fx.burst(r, c.y, clampi(int(p.aabb.get_volume() * 12.0), 6, 40), 0.22, 
			BuildingGen.rubble_material(style), rng, 2.4, 3.0, 0.0, Vector3.INF, 1.0, 0.0, 
			false, out * 2.0)




func distress(s: int, k: int, amount: float) -> void :
	var g = game()
	if g == null:
		return
	var rng: = RandomNumberGenerator.new()
	rng.randomize()
	for wi in layout.walls.size():
		var w: PanelLayout.Wall = layout.walls[wi]
		if w.section != s or not w.exterior or rng.randf() > 0.35 + amount * 0.5:
			continue
		var ops: Array = layout.openings(w, k)
		if ops.is_empty():
			continue
		var o: Dictionary = ops[rng.randi() % ops.size()]
		var run0: = layout.to_world(w.a.x, w.a.y)
		var run1: = layout.to_world(w.b.x, w.b.y)
		var at: = run0 + (run1 - run0).normalized() * float(o.at)
		var out: = _outward_of(w)
		var p: = Vector3(at.x, layout.floor_y(k) + 1.6, at.z) + out * 0.5
		if g.has_method("spawn_dust"):
			g.spawn_dust(p, out + Vector3(0, 0.25, 0), 3 + int(amount * 5.0), 1.4 + amount * 1.6, 3.0)
	if amount > 0.4 and rng.randf() < 0.3:
		for p2: PanelPiece in chunk_pieces(s, k):
			if p2.alive and p2.role == PanelPiece.Role.SILL and rng.randf() < 0.2:
				damage.kill(PackedInt32Array([p2.id]))
				break












var _stale_heaps: Array = []

static var heaps_joined: = 0


func _heaps_beside(s: int, k0: int, made) -> void :
	if k0 != 0 or not PanelRubble.HEAP_GROUND.slope_on:
		return
	for r in rubbles:
		if r == null or r == made or not r.on_ground or absi(int(r.section()) - s) != 1:
			continue
		if not _stale_heaps.has(r):
			_stale_heaps.append(r)
	if _stale_heaps.is_empty():
		return
	if BlockHitFX.on and game() != null:
		if not _queued:
			_queued = true
			_waiting.append(self)
		return

	while not _stale_heaps.is_empty():
		_remake_stale()


func _remake_stale() -> void :
	var r = _stale_heaps.pop_front()
	if r == null or not rubbles.has(r):
		return
	r.remake(self)
	heaps_joined += 1
	if not Net.puppet():
		PanelRubble.HEAP_GROUND.settle(game(), self, r)






func bring_down(s: int, k0: int) -> void :
	var L: = layout
	var g = game()
	var sec: = L.sections[s]
	var wr: = L.world_rect(Rect2(sec.u0, 0.0, PanelLayout.SECTION_L, PanelLayout.DEPTH))
	var base: = L.floor_y(k0)

	if g != null and not Net.puppet():
		for m in g.soldiers:
			if m.dead or m.stowed():
				continue
			var mp: Vector3 = m.global_position
			var q: = Vector2(mp.x, mp.z)
			if wr.grow(0.3).has_point(q) and mp.y > base - 0.6:
				m.take_damage(Game.COLLAPSE_LETHAL, null)
				m.knock_back(Vector3(wr.get_center().x, mp.y, wr.get_center().y), 6.0)
			elif k0 == 0 and wr.grow(PanelRubble.SPILL_V).has_point(q) and mp.y < 1.0:
				m.take_damage(Game.COLLAPSE_SPLASH_DAMAGE * randf_range(0.5, 1.0), null)
				m.knock_back(Vector3(wr.get_center().x, 0.0, wr.get_center().y), 4.0)
			elif wr.grow(0.3).has_point(q) and mp.y < base - 0.6:
				m.take_damage(randf_range(4.0, 14.0), null)

	var dirty: = PackedInt32Array()
	var opened: Array = []
	var drawings: Array = []


	var riders: Array = _take_riders(s)
	var roof_mi: MeshInstance3D = _mesh[chunk_index(s, storeys)]
	for kk in range(k0, storeys + 1):
		var ci: = chunk_index(s, kk)
		cell[ci] = 0
		for p: PanelPiece in chunk_pieces(s, kk):
			if not p.alive:
				continue
			p.alive = false
			if p.box_id >= 0 and arena != null:
				var r: Rect2 = arena.remove_box(p.box_id)
				if r.size.x > 0.0:
					dirty.append(p.box_id)
					opened.append(r)
			p.shape = null
		var body: StaticBody3D = _body[ci]
		if body != null and is_instance_valid(body):
			body.queue_free()
		_body[ci] = null
		var mi: MeshInstance3D = _mesh[ci]
		_mesh[ci] = null
		if mi != null and is_instance_valid(mi):
			mi.material_override = null
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			drawings.append(mi)

	if k0 == 0 and s < fit_ids.size() and arena != null:
		for fid in (fit_ids[s] as PackedInt32Array):
			var fr: Rect2 = arena.remove_box(fid)
			if fr.size.x > 0.0:
				dirty.append(fid)
				opened.append(fr)
		fit_ids[s] = PackedInt32Array()
	_drop_slots(s, k0)


	if k0 == 0:
		FobHouse.part_fell(building, s)

	var heap: = PanelRubble.make(self, s, k0)
	rubbles.append(heap)
	dirty.append_array(heap.boxes)

	_drop_debris(wr, base)


	PanelRubble.HEAP_GROUND.settle(g, self, heap)
	_heaps_beside(s, k0, heap)

	if g != null and g.has_method("heaps_came_down"):
		g.heaps_came_down(heap.boxes)
	var fall: = PanelFall.new()
	fall.name = "Fall_%d" % s
	add_child(fall)

	fall.block = self
	fall.heap = heap
	var pivot: = L.to_world((sec.u0 + sec.u1) * 0.5, PanelLayout.DEPTH * 0.5, base)
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed * 7 + s * 131 + k0
	var lean: = (L.v_dir() if rng.randf() < 0.5 else - L.v_dir()) + L.u_dir() * rng.randf_range(-0.4, 0.4)

	CommTower.fall(self, s, lean, base + PanelLayout.STOREY_H * PanelFall.CRUSH * float(storeys - k0))
	for mi2 in drawings:
		mi2.reparent(fall, true)
	fall.start(drawings, k0, base, PanelLayout.STOREY_H, pivot, lean, heap.node, 
		_on_storey_landed.bind(s), BuildingGen.rubble_material(style), L.u_dir())
	fall.carry(riders, roof_mi)

	for kk in range(k0 + 1, storeys):
		for side in [-1.0, 1.0]:
			if rng.randf() > 0.55:
				continue
			var u: = rng.randf_range(sec.u0 + 1.5, sec.u1 - 1.5)
			var v: = 0.0 if side < 0.0 else PanelLayout.DEPTH
			var foot: = L.to_world(u, v, L.floor_y(kk))
			var out: Vector3 = L.v_dir() * side
			fall.peel(foot, out, Vector3(PanelLayout.WINDOW_PITCH * rng.randf_range(0.7, 1.0), 
				PanelLayout.STOREY_H * rng.randf_range(0.6, 1.0), 0.28), rng.randf_range(0.2, 1.4), 
				0.0 if k0 == 0 else base)

	for t in [s - 1, s + 1]:
		if t >= 0 and t < L.sections.size():
			for kk in range(0, storeys + 1):
				redraw_later(t, kk)
	if k0 > 0:
		redraw_later(s, k0 - 1)

	if g != null:
		var c3: = Vector3(wr.get_center().x, base + 1.0, wr.get_center().y)
		g.on_sound(null, c3, Game.Sfx.BLAST, true, 6.0)
		if g.has_method("_collapse_dust"):
			g._collapse_dust(wr, pivot, wr.size.length() * 0.5, L.roof_y() - base, base)


		if g.has_method("_after_geometry_change"):
			g._after_geometry_change(dirty, opened)

		if g.has_method("heap_to_hulls"):
			g.heap_to_hulls(heap)
	var standing: = false
	for ss in L.sections.size():
		if cell[chunk_index(ss, 0)] == 1:
			standing = true
	if not standing and building != null:
		building.fallen = true

		var gf = game()
		if gf != null and gf.has_method(&"release_fallen"):
			gf.release_fallen(building)
	print("[block] %s: section %d came down from storey %d" % [L.summary(), s, k0 + 1])


func _on_storey_landed(y: float, n: int, s: int) -> void :
	var g = game()
	if g == null:
		return
	var sec: = layout.sections[s]
	var wr: = layout.world_rect(Rect2(sec.u0, 0.0, PanelLayout.SECTION_L, PanelLayout.DEPTH))



	var hit_fx: = BlockHitFX.of(g)
	var fx = g.get("collapse_fx")
	if hit_fx != null:
		hit_fx.debris.crush(self, s, y, n)
	elif fx != null:
		var rng: = RandomNumberGenerator.new()
		rng.seed = layout.seed + s * 97 + n
		fx.burst(wr.grow(-0.5), y + 0.6, 60, 0.36, BuildingGen.rubble_material(style), rng, 
			2.0, 3.4, 0.0)
	if g.has_method("spawn_dust"):
		for side in [-1.0, 1.0]:
			var p: = layout.to_world((sec.u0 + sec.u1) * 0.5, PanelLayout.DEPTH * 0.5 + side * 6.4, y + 0.5)
			g.spawn_dust(p, layout.v_dir() * side + Vector3(0, 0.3, 0), 6, 3.0, 3.6)
	if n % 2 == 1:
		g.on_sound(null, layout.to_world((sec.u0 + sec.u1) * 0.5, PanelLayout.DEPTH * 0.5, y), 
			Game.Sfx.IMPACT, true, 5.0)



func fall_roof(s: int) -> void :
	var ci: = chunk_index(s, storeys)
	if cell[ci] == 0:
		return
	var g = game()
	var L: = layout
	var sec: = L.sections[s]
	var wr: = L.world_rect(Rect2(sec.u0, 0.0, PanelLayout.SECTION_L, PanelLayout.DEPTH))
	if g != null and not Net.puppet():
		for m in g.soldiers:
			if m.dead or m.stowed():
				continue
			var mp: Vector3 = m.global_position
			if wr.grow(0.3).has_point(Vector2(mp.x, mp.z)) and mp.y > L.floor_y(storeys - 1) - 0.4:
				m.take_damage(Game.COLLAPSE_LETHAL * (1.0 if mp.y > L.roof_y() - 0.5 else 0.55), null)
	cell[ci] = 0
	var body: StaticBody3D = _body[ci]
	if body != null and is_instance_valid(body):
		body.queue_free()
	_body[ci] = null
	var mi: MeshInstance3D = _mesh[ci]
	_mesh[ci] = null

	var riders: Array = _take_riders(s)
	_drop_debris(wr, L.roof_y())
	_drop_slots(s, storeys)

	CommTower.fall(self, s, L.u_dir() if (L.seed & 1) == 0 else - L.u_dir(), L.floor_y(storeys - 1) + 0.3)
	var fall: = PanelFall.new()
	add_child(fall)
	var drawings: Array = []
	if mi != null and is_instance_valid(mi):
		mi.material_override = null
		mi.reparent(fall, true)
		drawings.append(mi)
	var top: = L.floor_y(storeys - 1)
	fall.start(drawings, storeys, top + 0.3, PanelLayout.STOREY_H, 
		L.to_world((sec.u0 + sec.u1) * 0.5, PanelLayout.DEPTH * 0.5, top), L.u_dir(), null, 
		Callable(), BuildingGen.rubble_material(style), L.u_dir())
	fall.carry(riders, mi)
	for kk in range(storeys - 1, storeys + 1):
		redraw_later(s, kk)
	if g != null:
		g.on_sound(null, wr.get_center().x * Vector3(1, 0, 0) + Vector3(0, L.roof_y(), wr.get_center().y), 
			Game.Sfx.IMPACT, true, 6.0)





func _drop_debris(wr: Rect2, from_y: float) -> void :
	if PanelFall.old_fall:
		return
	var g = game()
	var fx: = BlockHitFX.of(g) if g != null else null
	if fx != null and fx.debris != null:
		fx.debris.fall_over(wr.grow(0.3), from_y)




func _take_riders(s: int) -> Array:
	var meta: = "roof_things_%d" % s
	if PanelFall.old_fall or not has_meta(meta):
		return []
	var got: Array = get_meta(meta)
	remove_meta(meta)
	return got





func hole_roof(at: Vector3, radius: float) -> void :
	var s: = section_of(at)
	if not roof_alive(s):
		return
	var q: = layout.to_local(at)
	var sec: = layout.sections[s]
	q.x = clampf(q.x, sec.u0 + 0.3, sec.u1 - 0.3)
	q.y = clampf(q.y, 0.3, PanelLayout.DEPTH - 0.3)
	roof_holes.append([s, q, radius])
	redraw_later(s, storeys)
	redraw_later(s, storeys - 1)




func _drop_slots(s: int, k0: int) -> void :
	var keep: Array = []
	var gone: = {}
	for cp: CoverPoint in slots:
		if section_of(cp.position) == s and layout.storey_of_y(cp.position.y) >= k0:
			gone[cp] = true
			var by: Node = cp.reserved_by
			if by != null and is_instance_valid(by) and by.get("brain") != null:
				var br = by.brain
				if br.get("cp") == cp:
					br.cp = null
			cp.reserved_by = null
		else:
			keep.append(cp)
	if gone.is_empty():
		return
	slots = keep
	if building != null:
		building.upper_slots = slots
	if arena != null:
		var pool: Array = []
		for cp in arena.upper_slots:
			if not gone.has(cp):
				pool.append(cp)
		arena.upper_slots = pool
