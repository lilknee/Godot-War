class_name BloodSplat
extends Node3D



































static var on: = not UserArgs.args.has("--nobloodsplat")

static var asked: = 0
static var inside: = 0
static var laid: = PackedInt32Array([0, 0, 0])
static var log_on: = UserArgs.args.has("--bloodsplatlog")

const SHADER: = "res://shaders/blood_splat.gdshader"
const SHADER_LIT: = "res://shaders/blood_splat_lit.gdshader"
const BAKE: = "res://Assets/Blood/splat/blood_splats.png"
const LAYOUT: = "res://Assets/Blood/splat/blood_splats.json"
const SELF_PATH: = "res://scripts/fx/blood_splat.gd"


const TILE: = 32.0
const SLOTS: = 160
const TILES: = 64

const ROW: = 17
const WHEN: = 9

const FADE_AHEAD: = 8

const WALL_M: = 1.6
const WALL_AT: = Vector2(0.5, 0.34)
const FLOOR_M: = Vector2(2.4, 1.4)
const FLOOR_AT: = Vector2(0.5 / 2.4, 0.5)
const NEAR: = [0, 1, 2, 3, 4]
const MID: = [5, 6, 7, 8]
const FAR: = [9, 10, 11]
const FLOORS: = [12, 13, 14, 15]

const REACH: = 2.6
const NEAR_D: = 0.8
const MID_D: = 1.5

const HALF_DEPTH: = 0.17

const AGAIN_S: = 0.35

const SIDE_REACH: = 1.0
const SIDE_ANGLE: = 0.72

const STRETCH_MAX: = 1.9

const UPRIGHT: = 0.45


const CROWD: = 6
const CROWD_R: = 0.45

const LIT_OFF: = 1

const WALL_SCALE: = 1.18


const LET_DOWN_FROM: = 1.02
const LET_DOWN: = 0.8


const UNDER_TOP: = 0.2

var _game: Node = null
var _mat: ShaderMaterial = null

var _tiles: = {}
var _order: Array[int] = []
var _half: = 21.0
var _grid: = 1
var _rng: = RandomNumberGenerator.new()
var _last_layer: = -1
var _ray: = PhysicsRayQueryParameters3D.new()


class T:
	var id: = 0
	var mi: MultiMeshInstance3D = null
	var mm: MultiMesh = null
	var rows: = PackedFloat32Array()

	var used: = PackedByteArray()
	var next: = 0
	var box: = AABB()
	var has: = false



static func of(g: Node) -> Node3D:
	if not on or g == null or not is_instance_valid(g) or not (g is Game) or (g as Game).arena == null:
		return null
	var ar: Node = (g as Game).arena
	var n: = ar.get_node_or_null(^"BloodSplat") as Node3D
	if n == null:
		n = (load(SELF_PATH) as Script).new() as Node3D
		n.name = "BloodSplat"
		n.call(&"setup", g, float((g as Game).arena.half))
		ar.add_child(n)
	return n



static func have(g: Node) -> Node3D:
	if g == null or not is_instance_valid(g) or not (g is Game) or (g as Game).arena == null:
		return null
	return (g as Game).arena.get_node_or_null(^"BloodSplat") as Node3D


func _init() -> void :

	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rng.randomize()


func setup(g: Node, half_extent: float) -> void :
	_game = g
	_half = maxf(half_extent, 1.0)
	_grid = maxi(int(ceil(_half * 2.0 / TILE)), 1)
	_ray.collide_with_areas = false
	visible = Blood.enabled


func _ready() -> void :
	top_level = true
	global_transform = Transform3D.IDENTITY



func set_shown(v: bool) -> void :
	visible = v


func _material() -> ShaderMaterial:
	if _mat == null and ResourceLoader.exists(SHADER) and ResourceLoader.exists(BAKE):
		_mat = _pass(SHADER)


		_mat.render_priority = -109

		var q = _game.get("quality") if _game != null and is_instance_valid(_game) else null
		var low: bool = q != null and int(q.get("preset")) <= LIT_OFF
		if ResourceLoader.exists(SHADER_LIT) and not low:
			var lit: = _pass(SHADER_LIT)
			lit.render_priority = -108
			_mat.next_pass = lit
	return _mat


func _pass(path: String) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = load(path)
	m.set_shader_parameter(&"splats", load(BAKE))
	m.set_shader_parameter(&"wall_layers", FLOORS[0])
	m.set_shader_parameter(&"bounds", _bounds())
	return m



static func _bounds() -> PackedVector4Array:
	var out: = PackedVector4Array()
	out.resize(16)
	out.fill(Vector4(0.0, 0.0, 1.0, 1.0))
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT)) if FileAccess.file_exists(LAYOUT) else null
	if d is Dictionary:
		var b: Array = (d as Dictionary).get("bounds", [])
		for i in mini(b.size(), 16):
			out[i] = Vector4(float(b[i][0]), float(b[i][1]), float(b[i][2]), float(b[i][3]))
	return out







static func hit(g: Node, s: Soldier, b: BloodBody, at: Vector3, dir: Vector3, dmg: float, now: float) -> bool:
	asked += 1
	if not on or g == null or not (g is Game) or s == null or s.below or s.on_hull or at.y < -0.6:
		return false
	var bld = CqbHome.building_of(g, s.global_position, 0.0)
	if bld == null or not in_it(g, bld, s.global_position):
		return false
	inside += 1

	if now - b.splat_t < AGAIN_S:
		return true
	b.splat_t = now
	var n: = of(g)
	if n == null:
		return false
	return n._throw(g, s, bld, at, dir, dmg, now)



static func in_it(g: Node, bld, p: Vector3) -> bool:
	if bld == null or bld.fallen:
		return false
	if bld.block != null:
		if not is_instance_valid(bld.block):
			return false
		var L = bld.block.layout
		return L == null or p.y < L.roof_y() - 0.6
	var top: float = bld.centre.y + BuildingGen.WALL_H
	for h: float in bld.wing_h:
		top = maxf(top, bld.centre.y + h)
	if bld.has_upper:
		top = maxf(top, float(bld.upper_y) + BuildingGen.UPPER_H)
	if p.y < top - 0.6:
		return true


	if not (g is Node3D) or not (g as Node3D).is_inside_tree():
		return false
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.9, p + Vector3.UP * 9.0, Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
	q.collide_with_areas = false
	q.hit_back_faces = true
	return not (g as Node3D).get_world_3d().direct_space_state.intersect_ray(q).is_empty()





static func floor_of(bld, y: float) -> Array:
	if bld.block != null:
		return [y, 0]

	if bld.has_meta("parliament"):
		return [y + 0.01, 1]

	if bld.hall != null:
		return [y + 0.045, 0]

	var own_kind: bool = bld.fob_owner != null and ( not is_instance_valid(bld.fob_owner) or bld.fob_owner.get("house") == null)
	if own_kind:
		return [y + 0.02, 1]
	if not (bld.wings as Array).is_empty():
		if y - float(bld.centre.y) < 0.4:
			return [float(bld.centre.y) + HouseInside.FLOOR_TOP + 0.018, 0]
		return [y + 0.01, 1]
	return [y + 0.045, 2]


func _throw(g: Node, s: Soldier, bld, at: Vector3, dir: Vector3, dmg: float, now: float) -> bool:
	if _material() == null:
		return false
	var space: = (g as Node3D).get_world_3d().direct_space_state
	if space == null:
		return false
	var d: = dir.normalized() if dir.length_squared() > 1e-08 else Vector3.FORWARD
	var flat: = Vector3(d.x, 0.0, d.z)
	flat = flat.normalized() if flat.length_squared() > 1e-06 else Vector3.FORWARD

	var mid: = at
	if Vector2(at.x - s.global_position.x, at.z - s.global_position.z).length() < 0.7:
		mid = Vector3(s.global_position.x, at.y, s.global_position.z)
	var k: = _rng.randf_range(0.88, 1.16) * clampf(0.82 + dmg * 0.006, 0.82, 1.28)

	var fh: = _cast(space, mid + Vector3.UP * 0.05, mid + Vector3.DOWN * 2.6)
	var floor_y: = NAN
	if not fh.is_empty() and (fh.normal as Vector3).y > 0.6:
		floor_y = (fh.position as Vector3).y
	var low: = not is_nan(floor_y) and mid.y - floor_y < 0.55

	var wh: = _cast(space, mid, mid + d * REACH)
	var wall_d: = INF
	var wall_n: = Vector3.ZERO
	if not wh.is_empty():
		var n: Vector3 = wh.normal
		if absf(n.y) < UPRIGHT and n.dot(d) < -0.05:
			wall_d = mid.distance_to(wh.position)
			wall_n = n
			_wall(_let_down(wh.position, floor_y, bld), n, d, maxf(wall_d - HALF_DEPTH, 0.05), k * (0.62 if low else 1.0), 1.0, now, 0)

	var best: = {}
	var best_d: = INF
	for sg: float in [-1.0, 1.0]:
		var sd: = flat.rotated(Vector3.UP, SIDE_ANGLE * sg)
		var sh: = _cast(space, mid, mid + sd * SIDE_REACH)
		if sh.is_empty():
			continue
		var n2: Vector3 = sh.normal
		if absf(n2.y) > UPRIGHT or n2.dot(sd) > -0.05 or (wall_n != Vector3.ZERO and n2.dot(wall_n) > 0.6):
			continue
		var dd: = mid.distance_to(sh.position)
		if dd < best_d:
			best_d = dd
			best = {"at": sh.position, "n": n2, "d": sd}
	if not best.is_empty():
		_wall(_let_down(best.at, floor_y, bld), best.n, best.d, maxf(best_d, 0.9), k * 0.72, 0.8, now, 1)

	if is_nan(floor_y):
		return false
	var fl: = floor_of(bld, floor_y)
	var feet: = Vector3(mid.x, float(fl[0]), mid.z)
	var kf: = k * (0.55 if low else _rng.randf_range(0.88, 1.08))
	var across: = Vector3.UP.cross(flat)


	var knee: = Vector3(mid.x, floor_y + 0.3, mid.z)
	var clip: = Vector4(0.0, -100.0, -10.0, 10.0)
	var ahead: = FLOOR_M.x * (1.0 - FLOOR_AT.x) * kf
	var fw: = _cast(space, knee, knee + flat * ahead)
	var stop: = ahead
	var centre: = feet + flat * (FLOOR_M.x * (0.5 - FLOOR_AT.x) * kf)
	if not fw.is_empty() and absf((fw.normal as Vector3).y) < UPRIGHT:
		var fn: Vector3 = fw.normal
		var f2: = Vector2(fn.x, fn.z).normalized()
		stop = knee.distance_to(fw.position)
		var p: Vector3 = fw.position
		clip.x = atan2(f2.y, f2.x)
		clip.y = Vector2(p.x - centre.x, p.z - centre.z).dot(f2)
	var from: = knee + flat * clampf(stop * 0.45, 0.05, 0.6)
	var half_w: = FLOOR_M.y * 0.5 * kf
	for sg2: float in [-1.0, 1.0]:
		var lh: = _cast(space, from, from + across * (half_w * sg2))
		if not lh.is_empty() and absf((lh.normal as Vector3).y) < UPRIGHT:
			var r: = from.distance_to(lh.position)
			if sg2 < 0.0:
				clip.z = - r
			else:
				clip.w = r
	_lay(_row(centre, flat * (FLOOR_M.x * kf), across * (FLOOR_M.y * kf), now + 0.2, _layer(FLOORS), int(fl[1]), 
		_rng.randf_range(0.85, 1.0), _rng.randf(), clip), 2)
	return true


func _let_down(p: Vector3, floor_y: float, bld = null) -> Vector3:
	if is_nan(floor_y):
		return p
	var top: = LET_DOWN_FROM
	if WallCut.high_on and bld != null and bld.block == null and bld.hall == null and not bld.has_meta("parliament"):
		top = maxf(top, WallCut.house_h() - WallCut.rest_soft() - UNDER_TOP)
	var over: = p.y - floor_y - top
	return p if over <= 0.0 else p - Vector3(0.0, over * LET_DOWN, 0.0)



func _wall(p: Vector3, n: Vector3, d: Vector3, dist: float, k: float, strength: float, now: float, kind: int) -> Array:
	var fam: Array = NEAR if dist < NEAR_D else (MID if dist < MID_D else FAR)
	var made_at: float = 0.45 if dist < NEAR_D else (1.0 if dist < MID_D else 1.9)

	var size: = WALL_M * WALL_SCALE * k * clampf(lerpf(1.0, dist / made_at, 0.55), 0.78, 1.22)
	var down: = (Vector3.DOWN - n * Vector3.DOWN.dot(n)).normalized()
	var along: = down.cross(n)

	var dn: = maxf( - d.dot(n), 0.12)
	var st: = d.dot(along)
	var stretch: = clampf(sqrt(dn * dn + st * st) / dn, 1.0, STRETCH_MAX)
	var mid: = p + along * (signf(st) * (stretch - 1.0) * 0.16 * k) + down * (size * (0.5 - WALL_AT.y))
	return _lay(_row(mid + n * 0.02, along * (size * stretch), down * size, now + dist / 11.0, _layer(fam), 1, 
		strength * _rng.randf_range(0.82, 1.0), _rng.randf(), Vector4(-100.0, 100.0, 0.0, 0.0)), kind)



func _layer(fam: Array) -> int:
	var l: int = fam[_rng.randi() % fam.size()]
	if l == _last_layer:
		l = fam[(fam.find(l) + 1 + _rng.randi() % (fam.size() - 1)) % fam.size()]
	_last_layer = l
	return l


func _cast(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> Dictionary:
	_ray.from = from
	_ray.to = to
	_ray.collision_mask = Soldier.LAYER_WORLD
	return space.intersect_ray(_ray)


func _row(c: Vector3, u: Vector3, v: Vector3, t: float, layer: int, deep: int, strength: float, shade: float, clip: Vector4) -> PackedFloat32Array:
	var code: = float(layer) + (32.0 if _rng.randf() < 0.5 else 0.0) + 64.0 * float(deep)
	return PackedFloat32Array([c.x, c.y, c.z, u.x, u.y, u.z, v.x, v.y, v.z, t, code, strength, shade, clip.x, clip.y, clip.z, clip.w])




func _tile_of(x: float, z: float) -> int:
	var tx: = clampi(int(floor((x + _half) / TILE)), 0, _grid - 1)
	var tz: = clampi(int(floor((z + _half) / TILE)), 0, _grid - 1)
	return tz * _grid + tx



func _lay(row: PackedFloat32Array, kind: int) -> Array:
	var id: = _tile_of(row[0], row[2])
	var t: = _tile(id)
	if t == null:
		return []
	var slot: = _crowded(t, row)
	var ring: = slot < 0
	if ring:
		slot = t.next
		t.next = (t.next + 1) % SLOTS
	lay_at(id, slot, row, ring)
	laid[kind] += 1
	var nb: = Blood._net(_game)
	if nb != null:
		nb.ev_splat(id, slot, 1 if ring else 2)
	if log_on:
		print("[bloodsplat] %s layer %d at (%.2f, %.2f, %.2f), tile %d slot %d" % [["wall", "side wall", "floor"][kind], 
			int(row[10]) % 32, row[0], row[1], row[2], id, slot])
	return [id, slot]




func _crowded(t: T, row: PackedFloat32Array) -> int:
	var c: = Vector3(row[0], row[1], row[2])
	var n: = Vector3(row[3], row[4], row[5]).cross(Vector3(row[6], row[7], row[8])).normalized()
	var many: = 0
	var oldest: = -1
	var when : = INF
	for i in SLOTS:
		if t.used[i] == 0:
			continue
		var o: = i * ROW
		if absf(t.rows[o] - c.x) > CROWD_R or absf(t.rows[o + 2] - c.z) > CROWD_R or absf(t.rows[o + 1] - c.y) > CROWD_R:
			continue
		var m: = Vector3(t.rows[o + 3], t.rows[o + 4], t.rows[o + 5]).cross(Vector3(t.rows[o + 6], t.rows[o + 7], t.rows[o + 8])).normalized()
		if m.dot(n) < 0.9:
			continue
		many += 1
		if t.rows[o + WHEN] < when :
			when = t.rows[o + WHEN]
			oldest = i
	return oldest if many >= CROWD else -1


func _tile(id: int) -> T:
	if _tiles.has(id):
		return _tiles[id]
	if _material() == null:
		return null
	if _order.size() >= TILES:
		var old: T = _tiles[_order.pop_front()]
		_tiles.erase(old.id)
		if is_instance_valid(old.mi):
			old.mi.queue_free()
	var t: = T.new()
	t.id = id
	t.rows.resize(SLOTS * ROW)
	t.used.resize(SLOTS)
	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	t.mm = MultiMesh.new()
	t.mm.transform_format = MultiMesh.TRANSFORM_3D
	t.mm.use_colors = true
	t.mm.use_custom_data = true
	t.mm.mesh = box
	t.mm.instance_count = SLOTS
	t.mm.visible_instance_count = 0
	t.mi = MultiMeshInstance3D.new()
	t.mi.name = "Tile%d" % id
	t.mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	t.mi.multimesh = t.mm
	t.mi.material_override = _mat
	t.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(t.mi)
	_tiles[id] = t
	_order.append(id)
	return t




func lay_at(id: int, slot: int, row: PackedFloat32Array, ring: = true) -> void :
	put(id, slot, row)
	if not ring or not _tiles.has(id):
		return
	var t: T = _tiles[id]
	var ahead: = (slot + FADE_AHEAD) % SLOTS
	if t.used[ahead] != 0:
		_fade(t, ahead)



func put(id: int, slot: int, row: PackedFloat32Array) -> void :
	if row.size() != ROW or slot < 0 or slot >= SLOTS or id < 0 or id >= _grid * _grid:
		return
	var t: = _tile(id)
	if t == null:
		return
	var o: = slot * ROW
	for i in ROW:
		t.rows[o + i] = row[i]
	t.used[slot] = 1
	_write(t, slot, 0.0)
	if t.mm.visible_instance_count < slot + 1:
		t.mm.visible_instance_count = slot + 1

	var c: = Vector3(row[0], row[1], row[2])
	var r: = maxf(Vector3(row[3], row[4], row[5]).length(), Vector3(row[6], row[7], row[8]).length()) * 0.75 + 0.2
	var bx: = AABB(c - Vector3.ONE * r, Vector3.ONE * r * 2.0)
	t.box = t.box.merge(bx) if t.has else bx
	t.has = true
	t.mm.custom_aabb = t.box
	t.mi.custom_aabb = t.box


func _write(t: T, slot: int, fade: float) -> void :
	var o: = slot * ROW
	var u: = Vector3(t.rows[o + 3], t.rows[o + 4], t.rows[o + 5])
	var v: = Vector3(t.rows[o + 6], t.rows[o + 7], t.rows[o + 8])
	var n: = u.cross(v).normalized()
	t.mm.set_instance_transform(slot, Transform3D(Basis(u, v, n * (1.0 + t.rows[o + 9])), 
		Vector3(t.rows[o], t.rows[o + 1], t.rows[o + 2])))
	t.mm.set_instance_color(slot, Color(t.rows[o + 10], t.rows[o + 11], t.rows[o + 12], fade))
	t.mm.set_instance_custom_data(slot, Color(t.rows[o + 13], t.rows[o + 14], t.rows[o + 15], t.rows[o + 16]))


func _fade(t: T, slot: int) -> void :
	var o: = slot * ROW
	t.mm.set_instance_color(slot, Color(t.rows[o + 10], t.rows[o + 11], t.rows[o + 12], Blood.clock()))



func row_of(id: int, slot: int) -> PackedFloat32Array:
	if not _tiles.has(id):
		return PackedFloat32Array()
	var t: T = _tiles[id]
	if slot < 0 or slot >= SLOTS or t.used[slot] == 0:
		return PackedFloat32Array()
	return t.rows.slice(slot * ROW, (slot + 1) * ROW)



func live() -> Array:
	var out: Array = []
	for id: int in _order:
		var t: T = _tiles[id]
		for i in SLOTS:
			if t.used[i] != 0:
				out.append([id, i])
	return out



func stage(at: Vector3) -> Array:
	if _material() == null:
		return []
	return [_wall(at + Vector3(0.0, 1.3, 0.0), Vector3.BACK, Vector3(0.3, -0.05, -1.0).normalized(), 0.5, 1.0, 1.0, Blood.clock(), 0), 
		_lay(_row(at, Vector3.RIGHT * FLOOR_M.x, Vector3.FORWARD * FLOOR_M.y, Blood.clock(), _layer(FLOORS), 0, 0.9, 0.4, 
		Vector4(0.5, -1.2, -0.6, 10.0)), 2)]






static func warm(g: Node, p: Vector3) -> void :
	var n = of(g)
	if n != null:
		n._warm(p)


func _warm(p: Vector3) -> void :
	if _material() == null or get_node_or_null(^"Warm") != null:
		return
	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = box
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis(Vector3(0.3, 0.0, 0.0), Vector3(0.0, 0.0, -0.3), Vector3.UP * (1.0 + maxf(Blood.clock() - 1.0, 0.0))), p))
	mm.set_instance_color(0, Color(0.0, 0.004, 0.5, 0.0))
	mm.set_instance_custom_data(0, Color(-100.0, 100.0, 0.0, 0.0))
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
