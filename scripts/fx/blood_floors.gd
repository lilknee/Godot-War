class_name BloodFloors
extends Node3D




























static var on: = not UserArgs.args.has("--nobloodfloors")

static var asked: = 0
static var indoors: = 0
static var log_on: = UserArgs.args.has("--bloodsplatlog")

const SHADER: = "res://shaders/blood_floor.gdshader"
const SHADER_LIT: = "res://shaders/blood_floor_lit.gdshader"
const SELF_PATH: = "res://scripts/fx/blood_floors.gd"
const SPLAT: = preload("res://scripts/fx/blood_splat.gd")

const TILE: = 32.0
const CELL: = BloodField.CELL

const SLOTS: = 128

const HALF_DEEP: Array[float] = [0.05, 0.075, 0.12]

const SAME_FLOOR: = 0.25

const KNEE: = 0.28
const HANDS: Array[float] = [0.0, -0.25, 0.25, -0.5, 0.5]

const INTO: = 0.03

const STEP: = 0.6

const LEAST: = 0.06

const NONE: = Color(1.0, 1.0, -1.0, -1.0)

const LIT_OFF: = 1

var _game: Node = null
var _mat: ShaderMaterial = null
var _half: = 21.0
var _grid: = 1
var _tiles: = {}

var _cells: = {}

var _at: = {}
var _cuts: = {}
var _room: = {}
var _cut_img: Image = null
var _cut_tex: ImageTexture = null
var _cut_dirty: = false
var _ray: = PhysicsRayQueryParameters3D.new()



class T:
	var id: = 0
	var mi: MultiMeshInstance3D = null
	var mm: MultiMesh = null
	var boxes: Array = []
	var free: PackedInt32Array = PackedInt32Array()
	var box: = AABB()
	var has: = false



class Box:
	var cell: = Vector2i.ZERO

	var tile: = 0
	var slot: = 0
	var y: = 0.0
	var hd: = 0.05

	var rect: = Rect2()

	var users: = {}


static func of(g: Node) -> Node3D:
	if not on or g == null or not is_instance_valid(g) or not (g is Game) or (g as Game).arena == null:
		return null
	var ar: Node = (g as Game).arena
	var n: = ar.get_node_or_null(^"BloodFloors") as Node3D
	if n == null:
		n = (load(SELF_PATH) as Script).new() as Node3D
		n.name = "BloodFloors"
		n.call(&"setup", g, float((g as Game).arena.half))
		ar.add_child(n)
	return n


static func have(g: Node) -> Node3D:
	if g == null or not is_instance_valid(g) or not (g is Game) or (g as Game).arena == null:
		return null
	return (g as Game).arena.get_node_or_null(^"BloodFloors") as Node3D


func _init() -> void :
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func setup(g: Node, half_extent: float) -> void :
	_game = g
	_half = maxf(half_extent, 1.0)
	var f: = Blood.field(g)
	if f != null:
		_half = f.half
	_grid = maxi(int(ceil(_half * 2.0 / TILE)), 1)
	_ray.collide_with_areas = false
	_cut_img = Image.create(BloodField.ROWS, BloodField.PRIM_LAYERS, false, Image.FORMAT_RGBAF)
	_cut_img.fill(NONE)
	_cut_tex = ImageTexture.create_from_image(_cut_img)
	visible = Blood.enabled


func _ready() -> void :
	top_level = true
	global_transform = Transform3D.IDENTITY


func set_shown(v: bool) -> void :
	visible = v






static func sync(g: Node, idx: int) -> void :
	if not on or idx < 0:
		return
	var f: = Blood.field(g)
	if f == null:
		return
	asked += 1
	var d: = f.data(idx)
	var n = have(g)
	if d.is_empty():
		if n != null:
			n._drop(idx)
		return
	var a: Vector4 = d[1]
	var b: Vector4 = d[2]
	var kind: = int(d[0])

	var p: = Vector3(a.x, b.w, a.y)
	var bld = CqbHome.building_of(g, p, 0.0)
	if bld == null and kind >= BloodField.Kind.DRIPS:
		p = Vector3(a.z, b.w, a.w)
		bld = CqbHome.building_of(g, p, 0.0)
	elif bld == null:

		bld = CqbHome.building_of(g, p, STEP)
	if bld == null or not SPLAT.in_it(g, bld, p):
		if n != null:
			n._drop(idx)
		return
	indoors += 1
	n = of(g)
	if n != null:
		n._put(f, idx, kind, a, b, d[3], bld, p)


func _put(f: BloodField, idx: int, kind: int, a: Vector4, b: Vector4, c: Vector4, bld, p: Vector3) -> void :
	if _material(f) == null:
		return
	var fl: Array = SPLAT.floor_of(bld, b.w)
	var y: = float(fl[0])
	var hd: float = HALF_DEEP[clampi(int(fl[1]), 0, 2)]
	var box: Rect2 = f._bounds(kind, a, b, c)
	var trail: = kind >= BloodField.Kind.DRIPS

	var inside: = _ground_of(bld, p)
	if not trail:
		var r: = maxf(maxf(box.end.x - p.x, p.x - box.position.x), maxf(box.end.y - p.z, p.z - box.position.y))
		var room: Array = _room.get(idx, [])
		if room.is_empty() or float(room[1]) < r - 0.02 or (room[2] as Vector3).distance_to(p) > 0.05:
			room = [_round_about(p, b.w, r), r, p]
			_room[idx] = room
		inside = inside.intersection(room[0])
	var part: = box.intersection(inside)
	if part.size.x < LEAST or part.size.y < LEAST:
		_drop(idx)
		return
	_cut(idx, inside)

	var side: float = 0.0
	if trail:
		side = (0.65 * b.x + 0.2) if kind == BloodField.Kind.SMEAR else (b.x + 0.08)
	var reach: Array = f._reach(kind, a, b, c)
	var s: = Vector2(a.x, a.y)
	var e: = Vector2(a.z, a.w)
	var had: Array = _at.get(idx, [])
	var now: Array = []
	for gz in range(floori((part.position.y + _half) / CELL), floori((part.end.y + _half - 0.0001) / CELL) + 1):
		for gx in range(floori((part.position.x + _half) / CELL), floori((part.end.x + _half - 0.0001) / CELL) + 1):
			var sq: = Rect2(gx * CELL - _half, gz * CELL - _half, CELL, CELL)
			var piece: = part.intersection(sq)
			if piece.size.x < 0.002 or piece.size.y < 0.002:
				continue
			if trail:
				var mid: = sq.get_center()
				if mid.distance_to(Geometry2D.get_closest_point_to_segment(mid, s, e)) > side + 0.71 * CELL:
					continue
			elif not reach.is_empty() and not f._cell_in(gx, gz, reach):
				continue
			var bx: = _box(Vector2i(gx, gz), y, hd)
			if bx == null:
				continue
			now.append(bx)
			if not bx.users.has(idx) or bx.users[idx] != piece:
				bx.users[idx] = piece
				_write(bx)
	for bx: Box in had:
		if not now.has(bx):
			_leave(bx, idx)
	_at[idx] = now
	if log_on:
		print("[bloodfloors] %s %d at (%.2f, %.2f, %.2f), %d cells, cut to %s" % [["pool", "spatter", "drips", "smear"][clampi(kind, 0, 3)], idx, 
			p.x, y, p.z, now.size(), str(inside)])



func _ground_of(bld, p: Vector3) -> Rect2:
	var q: = Vector2(p.x, p.z)
	var best: = Rect2()
	for w: Rect2 in bld.wings:
		if w.has_point(q):
			best = w
	var r: Rect2 = best if best.has_area() else bld.rect

	for w: Rect2 in bld.wings:
		if w != r and w.grow(0.3).intersects(r):
			r = r.merge(w)
	return r






func _round_about(p: Vector3, floor_y: float, r: float) -> Rect2:
	var lo: = Vector2(p.x - r, p.z - r)
	var hi: = Vector2(p.x + r, p.z + r)
	if _game == null or not is_instance_valid(_game) or not _game.is_inside_tree():
		return Rect2(lo, hi - lo)
	var space: = (_game as Node3D).get_world_3d().direct_space_state
	var from: = Vector3(p.x, floor_y + KNEE, p.z)
	var ways: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]
	var mid: = PackedFloat32Array([INF, INF, INF, INF])
	for k in 4:
		mid[k] = _met(space, from, ways[k], r)
	for k in 4:
		var hand: Vector3 = ways[2] if k < 2 else ways[0]
		var plus: float = mid[2 if k < 2 else 0] - 0.06
		var minus: float = mid[3 if k < 2 else 1] - 0.06
		var got: = PackedFloat32Array()
		var rays: = 0
		for o: float in HANDS:
			if (o > 0.0 and o > plus) or (o < 0.0 and - o > minus):
				continue
			rays += 1
			var d: float = mid[k] if o == 0.0 else _met(space, from + hand * o, ways[k], r)
			if d < INF:
				got.append(d)
		if got.size() < 2:
			continue
		got.sort()
		var m: = got[got.size() / 2]
		var n: = 0
		var far: = 0.0
		for d: float in got:
			if absf(d - m) < 0.14:
				n += 1
				far = maxf(far, d)
		if n < 2 or n * 5 < rays * 3:
			continue
		far += INTO
		match k:
			0: hi.x = minf(hi.x, p.x + far)
			1: lo.x = maxf(lo.x, p.x - far)
			2: hi.y = minf(hi.y, p.z + far)
			3: lo.y = maxf(lo.y, p.z - far)
	return Rect2(lo, hi - lo)





static func this_side(g: Node, c: Vector3, way: Vector3, other: Vector3) -> Vector3:
	if not on or not (g is Node3D) or not (g as Node3D).is_inside_tree():
		return way
	var a: = _open(g, c, way)
	if a >= 1.0:
		return way
	var b: = _open(g, c, other)
	if b >= 1.0:
		return other
	return way * a if a * way.length() >= b * other.length() else other * b



static func _open(g: Node, c: Vector3, way: Vector3) -> float:
	var l: = way.length()
	if l < 0.02:
		return 1.0
	var from: = c + Vector3.UP * KNEE
	var q: = PhysicsRayQueryParameters3D.create(from, from + way * ((l + 0.1) / l), Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var h: = (g as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty() or absf((h.normal as Vector3).y) > 0.45:
		return 1.0
	return clampf((from.distance_to(h.position) - 0.1) / l, 0.0, 0.999)



func _met(space: PhysicsDirectSpaceState3D, from: Vector3, way: Vector3, r: float) -> float:
	_ray.from = from
	_ray.to = from + way * r
	_ray.collision_mask = Soldier.LAYER_WORLD
	var h: = space.intersect_ray(_ray)
	if h.is_empty() or absf((h.normal as Vector3).dot(way)) < 0.6:
		return INF
	return from.distance_to(h.position)



func _cut(idx: int, r: Rect2) -> void :
	if _cuts.get(idx, Rect2()) == r and _cuts.has(idx):
		return
	_cuts[idx] = r
	_cut_img.set_pixel(idx % BloodField.ROWS, idx / BloodField.ROWS, Color(r.position.x, r.position.y, r.end.x, r.end.y))
	_cuts_soon()


func _cuts_soon() -> void :
	if not _cut_dirty:
		_cut_dirty = true
		_send_cuts.call_deferred()


func _send_cuts() -> void :
	_cut_dirty = false
	_cut_tex.update(_cut_img)



func _drop(idx: int) -> void :
	_room.erase(idx)
	if _cuts.has(idx):
		_cuts.erase(idx)
		_cut_img.set_pixel(idx % BloodField.ROWS, idx / BloodField.ROWS, NONE)
		_cuts_soon()
	var had: Array = _at.get(idx, [])
	_at.erase(idx)
	for bx: Box in had:
		_leave(bx, idx)





func _box(cell: Vector2i, y: float, hd: float) -> Box:
	var l: Array = _cells.get(cell, [])
	for bx: Box in l:
		if absf(bx.y - y) < SAME_FLOOR:

			if y - hd < bx.y - bx.hd - 0.002 or y + hd > bx.y + bx.hd + 0.002:
				var lo: = minf(y - hd, bx.y - bx.hd)
				var hi: = maxf(y + hd, bx.y + bx.hd)
				bx.y = (lo + hi) * 0.5
				bx.hd = (hi - lo) * 0.5
				if bx.rect.has_area():
					_row(bx)
			return bx
	var t: = _tile(_tile_of(cell))
	if t.free.is_empty() and not _more(t):
		return null
	var b: = Box.new()
	b.cell = cell
	b.y = y
	b.hd = hd
	b.tile = t.id
	b.slot = t.free[t.free.size() - 1]
	t.free.resize(t.free.size() - 1)
	t.boxes[b.slot] = b
	l.append(b)
	_cells[cell] = l
	return b



func _write(bx: Box) -> void :
	var r: = Rect2()
	for k in bx.users:
		var u: Rect2 = bx.users[k]
		r = u if not r.has_area() else r.merge(u)
	if r == bx.rect:
		return
	bx.rect = r
	_row(bx)


func _row(bx: Box) -> void :
	var t: T = _tiles[bx.tile]
	var r: = bx.rect
	var c: = r.get_center()
	var mid: = Vector3(c.x, bx.y, c.y)
	t.mm.set_instance_transform(bx.slot, Transform3D(Basis(Vector3.RIGHT * r.size.x, Vector3.FORWARD * r.size.y, Vector3.UP), mid))
	t.mm.set_instance_color(bx.slot, Color(1.0, bx.hd, 0.0, 0.0))
	if t.mm.visible_instance_count < bx.slot + 1:
		t.mm.visible_instance_count = bx.slot + 1
	var at: = AABB(mid - Vector3(r.size.x * 0.5, bx.hd, r.size.y * 0.5), Vector3(r.size.x, bx.hd * 2.0, r.size.y)).grow(0.05)
	if t.has and t.box.encloses(at):
		return
	t.box = t.box.merge(at) if t.has else at
	t.has = true
	t.mm.custom_aabb = t.box
	t.mi.custom_aabb = t.box



func _leave(bx: Box, idx: int) -> void :
	bx.users.erase(idx)
	if not bx.users.is_empty():
		_write(bx)
		return
	var t: T = _tiles[bx.tile]
	t.mm.set_instance_color(bx.slot, Color(-1.0, 0.0, 0.0, 0.0))
	t.boxes[bx.slot] = null
	t.free.append(bx.slot)
	var l: Array = _cells.get(bx.cell, [])
	l.erase(bx)
	if l.is_empty():
		_cells.erase(bx.cell)


func _tile_of(cell: Vector2i) -> int:
	var n: = int(TILE / CELL)
	return clampi(cell.y / n, 0, _grid - 1) * _grid + clampi(cell.x / n, 0, _grid - 1)


func _tile(id: int) -> T:
	if _tiles.has(id):
		return _tiles[id]
	var t: = T.new()
	t.id = id
	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	t.mm = MultiMesh.new()
	t.mm.transform_format = MultiMesh.TRANSFORM_3D
	t.mm.use_colors = true
	t.mm.mesh = box
	t.mm.visible_instance_count = 0
	t.mi = MultiMeshInstance3D.new()
	t.mi.name = "Tile%d" % id
	t.mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	t.mi.multimesh = t.mm
	t.mi.material_override = _mat
	t.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(t.mi)
	_tiles[id] = t
	_more(t)
	return t



func _more(t: T) -> bool:
	var was: = t.boxes.size()
	var n: = maxi(was * 2, SLOTS)
	if n > 4096:
		return false
	var shown: = t.mm.visible_instance_count
	t.mm.visible_instance_count = 0
	t.mm.instance_count = n
	t.boxes.resize(n)
	for i in range(n - 1, was - 1, -1):
		t.free.append(i)
	for i in n:
		t.mm.set_instance_color(i, Color(-1.0, 0.0, 0.0, 0.0))
	t.mm.visible_instance_count = shown
	for i in was:
		var bx: Box = t.boxes[i]
		if bx != null and bx.rect.has_area():
			_row(bx)
	return true


func _material(f: BloodField) -> ShaderMaterial:
	if _mat == null and f != null and ResourceLoader.exists(SHADER):
		_mat = _pass(SHADER, f)

		_mat.render_priority = -112
		var q = _game.get("quality") if _game != null and is_instance_valid(_game) else null
		var low: bool = q != null and int(q.get("preset")) <= LIT_OFF
		if ResourceLoader.exists(SHADER_LIT) and not low:
			var lit: = _pass(SHADER_LIT, f)
			lit.render_priority = -111
			_mat.next_pass = lit
		_mat.set_shader_parameter(&"alone", 0.0 if _mat.next_pass != null else 1.0)
	return _mat


func _pass(path: String, f: BloodField) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = load(path)
	f.apply_to(m, 0.0)
	m.set_shader_parameter(&"floor_cuts", _cut_tex)
	return m





func count() -> int:
	return _at.size()



func place(idx: int) -> Array:
	var out: Array = []
	for bx: Box in _at.get(idx, []):
		var c: = bx.rect.get_center()
		out.append([Vector3(c.x, bx.y, c.y), bx.rect.size, bx.hd])
	return out



func cut_of(idx: int) -> Rect2:
	return _cuts.get(idx, Rect2())



func boxes() -> int:
	var n: = 0
	for k in _cells:
		n += (_cells[k] as Array).size()
	return n





static func warm(g: Node, p: Vector3) -> void :
	var n = of(g)
	if n != null:
		n._warm(p)


func _warm(p: Vector3) -> void :
	var f: = Blood.field(_game)
	if _material(f) == null or get_node_or_null(^"Warm") != null:
		return
	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = box
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis(Vector3.RIGHT * 0.2, Vector3.FORWARD * 0.2, Vector3.UP), p))
	mm.set_instance_color(0, Color(1.0, 0.05, 0.0, 0.0))
	var mi: = MultiMeshInstance3D.new()
	mi.name = "Warm"
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mi.multimesh = mm
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


static func warm_end(g: Node) -> void :
	var n = have(g)
	if n == null:
		return
	var mi = n.get_node_or_null(^"Warm")
	if mi != null:
		mi.queue_free()
