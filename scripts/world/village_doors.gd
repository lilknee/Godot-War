class_name VillageDoors
extends Node3D




































static var on: bool = not UserArgs.args.has("--novillagedoors")

const KEY: = &"village_doors"

const SHUT_SHARE: = 0.8

const DOOR_MODULES: = ["vh_door_tall", "vh_door_low"]



const SHUT_MOVE: = Vector3(-1.08, 0.0, -0.166)
const HINGE: = Vector3(0.47, 0.0, 0.148)

const LEAF_BOX: = Vector3(0.96, 2.03, 0.06)
const LEAF_MID: = Vector3(0.0, 1.035, 0.148)


const OPEN_ANGLE: = deg_to_rad(96.0)
const SWING_S: = 0.55

const CELL: = 2.0
const FILE_R: = 1.6

const BLAST_K: = 1.6
const BLAST_PAST: = 1.5









static var knock_flat: bool = not UserArgs.args.has("--oldkickswing")

const FALL_S: = 0.42
const BOUNCE_S: = 0.26
const BOUNCE_DEG: = 5.0

const LEAF_FOOT: = 0.02
const LEAF_LEN: = 2.03
const LEAF_HALF_T: = 0.0285

const FALL_SLIDE: = 0.22
const FLOOR_GAP: = 0.008



const STEP_H: = {"vh_door_tall": 0.48, "vh_door_low": 0.32}
const STEP_FOOT_Z: = 0.3
const STEP_CLEAR: = 0.06

const FALL_YAW: = 6.0

static var knocked_flat: = 0
static var leaning: = 0


static var dealt_shut: = 0
static var kicked: = 0
static var pushed: = 0
static var blown: = 0
static var _leaf: ArrayMesh = null
static var _built_from: = ""



class Door extends RefCounted:
	var id: = 0
	var house = null
	var o: BuildingGen.Opening = null
	var module: = ""

	var mx: = Transform3D()
	var centre: = Vector3.ZERO
	var normal: = Vector3.ZERO
	var along: = Vector3.ZERO
	var key: = Vector2i.ZERO
	var row: = -1
	var shut: = true
	var shown: = true

	var angle: = 0.0
	var target: = 0.0
	var swing_t: = -1.0
	var shape: CollisionShape3D = null

	var kicker = null


	var flat: = 0
	var flat_rest: = 0.0
	var flat_to: = Vector3.ZERO
	var flat_yaw: = 0.0
	var landed: = false



var arena: Node = null
var doors: Array = []
var body: StaticBody3D = null
var by_cell: = {}
var leaf_mmi: = {}
var rows: = {}
var _swinging: Array = []


var cut: = {}

var gen: = 0
static var _gen_n: = 0

static var current: VillageDoors = null


static func of(ar: Node) -> VillageDoors:
	if ar == null or not ar.has_meta(KEY):
		return null
	var v = ar.get_meta(KEY)
	return v if v != null and is_instance_valid(v) else null


static func _make(ar: Node) -> VillageDoors:
	var v: = of(ar)
	if v != null:
		return v
	v = VillageDoors.new()
	v.name = "VillageDoors"
	v.arena = ar
	_gen_n += 1
	v.gen = _gen_n
	v.body = StaticBody3D.new()
	v.body.name = "ShutLeaves"
	v.body.collision_layer = Soldier.LAYER_WORLD
	v.body.collision_mask = 0
	v.add_child(v.body)
	v.set_process(false)
	ar.add_child(v)
	ar.set_meta(KEY, v)
	current = v
	DoorKick.live = true

	DoorKick.warm()
	return v


func _exit_tree() -> void :
	if current == self:
		current = null
		DoorKick.live = false




static func place(ar: Node, b, owned: Array) -> void :
	if not on or ar == null:
		return
	var v: VillageDoors = null
	var dirty: = {}
	for e: Array in owned:
		var m: String = e[1]
		if not DOOR_MODULES.has(m):
			continue
		if v == null:
			v = _make(ar)
		var o: BuildingGen.Opening = e[3]
		var d: = Door.new()
		d.id = v.doors.size()
		d.house = b
		d.o = o
		d.module = m
		d.mx = VillageHouseKit.xform(o)
		d.centre = d.mx * Vector3(0.0, 0.0, HINGE.z)
		d.normal = d.mx.basis.z.normalized()
		d.along = d.mx.basis.x.normalized()

		var roll: = absi(hash(Vector3i(roundi(o.pos.x * 20.0), roundi(o.pos.z * 20.0), 53261))) % 1000
		d.shut = float(roll) < SHUT_SHARE * 1000.0
		d.key = e[0]
		if not v.rows.has(d.key):
			v.rows[d.key] = []
		d.row = (v.rows[d.key] as Array).size()
		(v.rows[d.key] as Array).append(d)
		dirty[d.key] = true
		v.doors.append(d)
		if d.shut:
			dealt_shut += 1
			var cs: = CollisionShape3D.new()
			var bs: = BoxShape3D.new()
			bs.size = LEAF_BOX
			cs.shape = bs
			cs.transform = d.mx * Transform3D(Basis(), LEAF_MID)
			v.body.add_child(cs)
			d.shape = cs
			v._file(d)
		else:

			d.angle = PI
			d.target = PI
	for key in dirty:
		v._write_chunk(key)



func _file(d: Door) -> void :
	var c: = Vector2(d.centre.x, d.centre.z)
	var lo: = Vector2i(floori((c.x - FILE_R) / CELL), floori((c.y - FILE_R) / CELL))
	var hi: = Vector2i(floori((c.x + FILE_R) / CELL), floori((c.y + FILE_R) / CELL))
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			var k: = Vector2i(x, y)
			if not by_cell.has(k):
				by_cell[k] = []
			(by_cell[k] as Array).append(d)



func near(p: Vector3) -> Array:
	var got = by_cell.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)))
	return got if got != null else []




static func sync(ar: Node, b) -> void :
	var v: = of(ar)
	if v == null:
		return
	for d: Door in v.doors:
		if d.house != b:
			continue
		var shown: bool = not b.fallen and not BuildingGen.blown(ar, d.o)
		if shown == d.shown:
			continue
		d.shown = shown
		if not shown:
			d.shut = false
			v._box_off(d)
		v._put(d)


func _box_off(d: Door) -> void :
	if d.shape != null and is_instance_valid(d.shape) and not d.shape.disabled:
		d.shape.disabled = true




func leaf_xf(d: Door) -> Transform3D:
	if d.flat != 0:
		return _flat_xf(d, d.swing_t)
	if absf(d.angle - PI) < 0.0001:
		return d.mx * Transform3D(Basis(), - SHUT_MOVE)
	var turn: = Transform3D(Basis(Vector3.UP, d.angle), Vector3.ZERO)
	return d.mx * Transform3D(Basis(), HINGE) * turn * Transform3D(Basis(), - HINGE)


func _write_chunk(key: Vector2i) -> void :
	var list: Array = rows[key]
	var mmi: MultiMeshInstance3D = leaf_mmi.get(key)
	if mmi == null:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = leaf_mesh()
		mmi = MultiMeshInstance3D.new()
		mmi.name = "Leaves_%d_%d" % [key.x, key.y]
		mmi.multimesh = mm

		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(mmi)
		leaf_mmi[key] = mmi
	mmi.multimesh.instance_count = list.size()
	for d: Door in list:
		mmi.multimesh.set_instance_transform(d.row, _drawn(d))


func _put(d: Door) -> void :
	var mmi: MultiMeshInstance3D = leaf_mmi.get(d.key)
	if mmi != null and d.row >= 0 and d.row < mmi.multimesh.instance_count:
		mmi.multimesh.set_instance_transform(d.row, _drawn(d))

	var c = _cut_of(d)
	if c != null:
		var cm = c[0]
		var r: int = int((c[1] as Dictionary).get(d, -1))
		if cm != null and is_instance_valid(cm) and r >= 0 and r < (cm as MultiMeshInstance3D).multimesh.instance_count:
			(cm as MultiMeshInstance3D).multimesh.set_instance_transform(r, leaf_xf(d) if d.shown else _hidden(d))


func _drawn(d: Door) -> Transform3D:
	if d.shown and _cut_of(d) == null:
		return leaf_xf(d)
	return _hidden(d)


func _hidden(d: Door) -> Transform3D:
	return Transform3D(Basis().scaled(Vector3(0.0001, 0.0001, 0.0001)), d.mx.origin - Vector3(0.0, 50.0, 0.0))



func _cut_of(d: Door):
	if cut.is_empty() or d.house == null:
		return null
	return cut.get(d.house.get_instance_id())




static func set_cut(ar: Node, b, leaf: Mesh) -> void :
	var v: = of(ar)
	if v == null or b == null:
		return
	var bid: int = b.get_instance_id()
	var old = v.cut.get(bid)
	if old != null:
		var om = old[0]
		if om != null and is_instance_valid(om):
			(om as Node).queue_free()
		v.cut.erase(bid)
	var mine: Array = []
	for d: Door in v.doors:
		if d.house == b:
			mine.append(d)
	if mine.is_empty():
		return
	if leaf != null:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = leaf
		mm.instance_count = mine.size()
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "CutLeaves"
		mmi.multimesh = mm

		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		v.add_child(mmi)
		var rows: = {}
		for i in mine.size():
			rows[mine[i]] = i
		v.cut[bid] = [mmi, rows]
	for d: Door in mine:
		v._put(d)







func open(d: Door, from: Vector3, at_once: = false) -> bool:
	if not d.shut or not d.shown:
		return false
	d.shut = false
	_box_off(d)

	var side: = (from - d.centre).dot(d.normal)
	d.target = - OPEN_ANGLE if side >= 0.0 else OPEN_ANGLE

	if knock_flat:
		_knock(d)
	if at_once:
		d.angle = d.target
		d.swing_t = -1.0
		_put(d)
		return true
	d.swing_t = 0.0
	if not _swinging.has(d):
		_swinging.append(d)
	set_process(true)
	return true



static func _swing(target: float, t: float) -> float:
	var k: = t / SWING_S
	if k >= 1.0:
		return target

	var e: = 1.0 - exp( - k * 9.0) * cos(k * 11.0)
	return target * e


func _process(delta: float) -> void :
	var i: = _swinging.size() - 1
	while i >= 0:
		var d: Door = _swinging[i]
		d.swing_t += delta
		d.angle = _swing(d.target, d.swing_t)

		if d.flat != 0 and not d.landed and d.swing_t >= FALL_S:
			d.landed = true
			_landed(d)
		if d.swing_t >= ((FALL_S + BOUNCE_S) if d.flat != 0 else SWING_S):
			d.angle = d.target
			d.swing_t = -1.0
			_swinging.remove_at(i)
		_put(d)
		i -= 1
	if _swinging.is_empty():
		set_process(false)




func _knock(d: Door) -> void :
	d.flat = -1 if d.target < 0.0 else 1
	d.landed = false
	var roll: = absi(hash(Vector3i(roundi(d.centre.x * 20.0), roundi(d.centre.z * 20.0), 61863))) % 1000
	d.flat_yaw = deg_to_rad((float(roll) / 999.0 * 2.0 - 1.0) * FALL_YAW)
	if d.flat < 0:
		d.flat_to = Vector3(0.0, LEAF_HALF_T + FLOOR_GAP, HINGE.z - FALL_SLIDE)

		d.flat_to.y = _floor_top(d) + FLOOR_GAP + LEAF_HALF_T
		d.flat_rest = PI * 0.5


		var stop: = _first_blocked(d)
		if stop < d.flat_rest:
			d.flat_rest = maxf(stop - deg_to_rad(2.0), deg_to_rad(20.0))
			leaning += 1
	else:
		var top: float = float(STEP_H.get(d.module, 0.0))
		var foot_y: = top + STEP_CLEAR if top > 0.0 else LEAF_HALF_T + FLOOR_GAP
		d.flat_to = Vector3(0.0, foot_y, STEP_FOOT_Z if top > 0.0 else HINGE.z + FALL_SLIDE)

		d.flat_rest = acos(clampf((LEAF_HALF_T + FLOOR_GAP - foot_y) / LEAF_LEN, -1.0, 1.0))
	knocked_flat += 1





func _floor_top(d: Door) -> float:
	var base: float = d.mx.origin.y
	var top: float = base + HouseInside.FLOOR_TOP + 0.012
	var xf: = _flat_pose(d, PI * 0.5, 1.0)
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for c: Vector3 in [Vector3(-0.48, LEAF_FOOT, HINGE.z), Vector3(0.48, LEAF_FOOT, HINGE.z), 
			Vector3(-0.48, LEAF_FOOT + LEAF_LEN, HINGE.z), Vector3(0.48, LEAF_FOOT + LEAF_LEN, HINGE.z)]:
		var w: = xf * c
		lo = lo.min(Vector2(w.x, w.z))
		hi = hi.max(Vector2(w.x, w.z))
	var parts = d.house.get("inside_parts") if d.house != null else null
	if parts is Array:
		for n in parts:
			if not is_instance_valid(n) or not (n is MeshInstance3D) or not (n as Node).is_inside_tree():
				continue
			var mi: = n as MeshInstance3D
			var ab: AABB = mi.global_transform * mi.get_aabb()
			if ab.size.y > 0.05 or ab.end.y > base + 0.3:
				continue
			if ab.position.x < hi.x and ab.end.x > lo.x and ab.position.z < hi.y and ab.end.z > lo.y:
				top = maxf(top, ab.end.y)
	return top - base




func _first_blocked(d: Door) -> float:
	var boxes: Array = []
	var fr = null

	var ar = arena
	if ar != null and is_instance_valid(ar) and d.house != null:
		var bi: int = ar.buildings.find(d.house)
		if bi >= 0 and bi < ar.frames.size():
			fr = ar.frames[bi]
	if fr == null:
		return PI
	var reach: float = LEAF_LEN + 1.0
	for id in fr.owned:
		if id < 0 or id >= ar.boxes.size():
			continue
		var e: Dictionary = ar.boxes[id]
		if bool(e.get("dead", false)):
			continue
		var c: Vector3 = e.get("center", Vector3.ZERO)
		var sz: Vector3 = e.get("size", Vector3.ZERO)
		if Vector2(c.x - d.centre.x, c.z - d.centre.z).length() > reach + maxf(sz.x, sz.z):
			continue
		boxes.append(AABB(c - Vector3(sz.x * 0.5, 0.0, sz.z * 0.5), sz).grow(0.02))

	var stove = d.house.get("stove")
	if stove is AABB and (stove as AABB).has_volume():
		boxes.append((stove as AABB).grow(0.02))
	if boxes.is_empty():
		return PI
	var deg: = 20.0
	while deg <= 90.0:
		var xf: = _flat_pose(d, deg_to_rad(deg), 1.0)
		for u: float in [-0.38, 0.0, 0.38]:
			for v: float in [0.9, 1.45, 1.95]:
				var p: = xf * Vector3(u, LEAF_FOOT + v, HINGE.z)
				for ab: AABB in boxes:
					if ab.has_point(p):
						return deg_to_rad(deg)
		deg += 5.0
	return PI




func _flat_xf(d: Door, t: float) -> Transform3D:
	if t < 0.0:
		return _flat_pose(d, d.flat_rest, 1.0)
	if t < FALL_S:
		var k: = t / FALL_S

		return _flat_pose(d, d.flat_rest * (0.3 * k + 0.7 * k * k), k)
	var u: = clampf((t - FALL_S) / BOUNCE_S, 0.0, 1.0)
	return _flat_pose(d, d.flat_rest - deg_to_rad(BOUNCE_DEG) * sin(PI * u) * (1.0 - u), 1.0)




func _flat_pose(d: Door, phi: float, k: float) -> Transform3D:
	var foot: = Vector3(0.0, LEAF_FOOT, HINGE.z)
	var at: = foot.lerp(d.flat_to, k)
	var turn: = Basis(Vector3.UP, d.flat_yaw * k) * Basis(Vector3.RIGHT, float(d.flat) * phi)
	return d.mx * Transform3D(Basis(), at) * Transform3D(turn, Vector3.ZERO) * Transform3D(Basis(), - foot)



func _landed(d: Door) -> void :
	if arena == null or not is_instance_valid(arena):
		return
	var g = arena.get_parent()
	if g == null:
		return
	var mid: = _flat_pose(d, d.flat_rest, 1.0) * Vector3(0.0, LEAF_FOOT + LEAF_LEN * 0.5, HINGE.z)
	if g.has_method("spawn_dust"):
		g.spawn_dust(mid, Vector3.UP, 2, 0.55, 0.7, Color(0.62, 0.58, 0.52, 0.0))
	if g.has_method("on_sound"):
		g.on_sound(null, mid, Game.Sfx.IMPACT, false, -9.0)




func blast(at: Vector3, radius: float) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var reach: = radius * BLAST_K + BLAST_PAST
	for d: Door in doors:
		if not d.shut or not d.shown:
			continue
		if d.centre.distance_to(at) > reach:
			continue
		if open(d, at):
			blown += 1
			out.append(d.id)
	return out




func tell_kick(s: Soldier, d: Door) -> void :
	var n = _net()
	if n == null or not is_instance_valid(s):
		return
	var sid: int = n.id_of(s)
	if sid > 0:
		n.rec([122, d.id, sid])



func tell_open(d: Door) -> void :
	var n = _net()
	if n != null:
		n.rec([123, d.id, 1 if d.target > 0.0 else -1])



func _net():
	if not Net.tells() or arena == null or not is_instance_valid(arena):
		return null
	var g = arena.get_parent()
	return g.get("net_game") if g != null else null




func bang(d: Door, kicked: bool, sound: = true) -> void :
	if arena == null or not is_instance_valid(arena):
		return
	var g = arena.get_parent()
	if g == null or not g.has_method("spawn_dust"):
		return
	var at: = d.centre + Vector3.UP * (0.55 if kicked else 1.0)
	var away: = - d.normal if d.target < 0.0 else d.normal
	g.spawn_dust(at, away, 2 if kicked else 1, 0.45, 0.6, Color(0.62, 0.58, 0.52, 0.0))
	if sound:

		if kicked:
			g.on_sound(null, at, Game.Sfx.KICK, false, 0.0)
		else:
			g.on_sound(null, at, Game.Sfx.IMPACT, false, -7.0)



static func blast_at(ar: Node, at: Vector3, radius: float) -> void :
	var v: = of(ar)
	if v == null or radius <= 0.0:
		return
	for id: int in v.blast(at, radius):
		v.tell_open(v.doors[id])



func opened() -> Array:
	var out: Array = []
	for d: Door in doors:
		if d.shown and not d.shut and absf(d.target - PI) > 0.001:
			out.append([d.id, 1 if d.target > 0.0 else -1])
	return out



func count() -> Vector2i:
	var s: = 0
	for d: Door in doors:
		if d.shut and d.shown:
			s += 1
	return Vector2i(s, doors.size())







static func take_leaf(module_mesh: ArrayMesh, door_mat: Material, tin_mat: Material) -> void :
	if _leaf != null or module_mesh == null:
		return
	var leaf: = ArrayMesh.new()
	for i in module_mesh.get_surface_count():
		var mat: = module_mesh.surface_get_material(i)
		if mat != door_mat and mat != tin_mat:
			continue
		var arr: = module_mesh.surface_get_arrays(i)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for k in v.size():
			v[k] = v[k] + SHUT_MOVE
		arr[Mesh.ARRAY_VERTEX] = v

		var keep: = []
		keep.resize(Mesh.ARRAY_MAX)
		keep[Mesh.ARRAY_VERTEX] = v
		keep[Mesh.ARRAY_NORMAL] = arr[Mesh.ARRAY_NORMAL]
		keep[Mesh.ARRAY_TANGENT] = arr[Mesh.ARRAY_TANGENT]
		keep[Mesh.ARRAY_TEX_UV] = arr[Mesh.ARRAY_TEX_UV]
		keep[Mesh.ARRAY_INDEX] = arr[Mesh.ARRAY_INDEX]
		leaf.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, keep)
		leaf.surface_set_material(leaf.get_surface_count() - 1, mat)
	_leaf = leaf



static func leaf_mesh() -> ArrayMesh:
	if _leaf == null:
		VillageHouseKit._module("vh_door_tall")
	return _leaf if _leaf != null else ArrayMesh.new()
