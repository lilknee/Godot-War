class_name RoomKit
extends Node3D























const DEAL: = preload("res://scripts/world/room_deal.gd")


const NEAR: = 18.0
const NEAR_OUT: = 21.0
const WIDE: = 27.0
const WIDE_IN: = 24.0
const FAR: = 66.0
const FAR_IN: = 60.0
const LOOK_EVERY: = 12
const CAST_LAYER: = 1 << 16

const TINT: = 1.25


const SURFACE: = 12000

const FLAT_FACED: = ["radiator", "doorframe", "sill", "frame_", "mirror", "meterbox", "wallrug", "rug_", "bookcase", "cab_low", "tvstand", "commode_b", 
	"drawers_tall", "lockers", "shelving", "racking", "gondola", "box_a", "crate", "pallet", "postboxes", "closet", "wardrobe", "fridge", "unit_", 
	"counter", "cabinet_steel", "papers", "glass", "books_floor"]

const THROWS: = 0.35
const HUNG: = ["frame", "mirror", "wallrug", "meterbox", "doorframe", "curtain", "sill", "radiator", "debris", "papers", "glass", "books_floor"]

const CELL: = 5.0

var blk = null

var house: = false

var _want: = {}

var _up: = {}
var _near: = false
var _wide: = false
var _looked: = 0



static var as_nodes: bool = UserArgs.args.has("--roomkitnodes")
static var _mat: ShaderMaterial = null
static var _cut: ShaderMaterial = null
static var _items: = {}

static var _flat: = {}
static var _height: = {}

static var welded: = 0
static var weld_us: = 0
static var weld_max_us: = 0
static var tris_up: = [0, 0, 0, 0]



class Up:
	var k: = 0
	var items: Array = []

	var drawn: = {}
	var job: Weld = null



class Weld:
	var lod: = 1
	var i: = 0

	var parts: Array = []
	var P: = PackedVector3Array()
	var N: = PackedVector3Array()
	var U: = PackedVector2Array()
	var V: = PackedVector2Array()
	var C: = PackedColorArray()
	var I: = PackedInt32Array()

	var lP: = PackedVector3Array()
	var lN: = PackedVector3Array()
	var lU: = PackedVector2Array()
	var lV: = PackedVector2Array()
	var lC: = PackedColorArray()
	var lI: = PackedInt32Array()



static func materials() -> Array:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/room_kit.gdshader")
		_cut = ShaderMaterial.new()
		_cut.shader = load("res://shaders/room_kit_cut.gdshader")
	return [_mat, _cut]



static func ready_kit(res: Dictionary) -> bool:
	materials()
	if _items.is_empty():
		var kit: Resource = res.get("shapes")
		if kit == null or not kit.has_meta(&"items"):
			return false
		_items = kit.get_meta(&"items")
		for m: ShaderMaterial in [_mat, _cut]:
			m.set_shader_parameter("kit_albedo", res["kit_albedo"])
			m.set_shader_parameter("kit_normal", res["kit_normal"])
	return true



static func forget() -> void :
	_items = {}
	for m: ShaderMaterial in [_mat, _cut]:
		if m != null:
			m.set_shader_parameter("kit_albedo", null)
			m.set_shader_parameter("kit_normal", null)


static func items() -> Dictionary:
	return _items



func open(s: int, k: int) -> void :
	_want[s] = k
	if _up.has(s):
		_drop(s)


func close(s: int, k: int) -> void :
	if int(_want.get(s, -1)) == k:
		_want.erase(s)
		_drop(s)


func empty() -> bool:
	return _want.is_empty()


func clear() -> void :
	for s in _up.keys():
		_drop(s)


func _drop(s: int) -> void :
	if not _up.has(s):
		return
	var u: Up = _up[s]
	for lod in u.drawn:
		_free(u.drawn[lod])
	u.drawn.clear()
	_cancel(u)
	_up.erase(s)



func _cancel(u: Up) -> void :
	if u.job != null:
		_free(u.job.parts)
		u.job = null


func _free(meshes: Array) -> void :
	for d: Array in meshes:
		if d[2] != null:
			if is_instance_valid(d[2]):
				(d[2] as Node).queue_free()
		else:
			RenderingServer.free_rid(d[1])


func _seen(meshes: Array, on: bool) -> void :
	for d: Array in meshes:
		if d[2] != null:
			(d[2] as Node3D).visible = on
		else:
			RenderingServer.instance_set_visible(d[1], on)


func _notification(what: int) -> void :
	if what == NOTIFICATION_PREDELETE or what == NOTIFICATION_EXIT_WORLD:
		clear()
	elif what == NOTIFICATION_VISIBILITY_CHANGED:
		_show()



func _show() -> void :
	var v: = is_visible_in_tree() and not RoomKit_far()
	var order: Array = [0, 1, 3] if _near else ([3, 1, 0] if _wide else [1, 3, 0])
	for s in _up:
		var u: Up = _up[s]
		var now: = -1
		for lod: int in order:
			if u.drawn.has(lod):
				now = lod
				break
		for lod in u.drawn:
			_seen(u.drawn[lod], v and (lod == 2 or lod == now))



func RoomKit_far() -> bool:
	return bool(_real().far)


func _real():
	return load("res://scripts/world/room_real.gd")



func whole() -> bool:
	for s in _want:
		if not _stands(s, int(_want[s])):
			continue
		if not _up.has(s):
			return false
		var u: Up = _up[s]
		if not u.drawn.has(1) and not u.drawn.has(3) and not u.items.is_empty():
			return false
	return true



func step(budget_us: int, zoom: float, cam: Camera3D = null) -> bool:
	if not _host_ok() or not is_inside_tree() or not ready_kit(_real().res):
		return false
	var t0: = Time.get_ticks_usec()
	if ( not _near and zoom < NEAR) or (_near and zoom > NEAR_OUT):
		_near = not _near
		if not _near:

			for s in _up:
				var u: Up = _up[s]
				if u.drawn.has(0):
					_free(u.drawn[0])
					u.drawn.erase(0)
				if u.job != null and u.job.lod == 0:
					_cancel(u)
		_show()
	if ( not _wide and zoom > WIDE) or (_wide and zoom < WIDE_IN):
		_wide = not _wide
		_show()
	_looked += 1
	if _looked >= LOOK_EVERY:
		_looked = 0
		for s in _up.keys():
			if not _stands(s, (_up[s] as Up).k):
				_drop(s)
	for s in _want:
		if _up.has(s) or not _stands(s, int(_want[s])):
			continue
		var u: = Up.new()
		u.k = int(_want[s])
		u.items = _by_place(_deal(s, u.k))
		_up[s] = u
		return true

	for lod in ([1, 2, 0] if _near else ([3, 2] if _wide else [1, 2])):
		for s in _up:
			var u: Up = _up[s]
			if u.drawn.has(lod) or u.items.is_empty():
				continue
			if lod == 0 and cam != null and not _on_screen(s, u.k, cam):
				continue
			if u.job == null or u.job.lod != lod:
				_cancel(u)
				u.job = Weld.new()
				u.job.lod = lod
			if u.job.i < u.items.size():
				_weld(u.job, u.items, t0, budget_us)
			else:
				_stand(u)
			var us: = Time.get_ticks_usec() - t0
			weld_us += us
			weld_max_us = maxi(weld_max_us, us)
			return true
	return false



func _host_ok() -> bool:
	return blk != null



func _deal(s: int, k: int) -> Array:
	return DEAL.deal(blk, s, k, _items)



static func _by_place(list: Array) -> Array:
	var cells: = {}
	for it: Array in list:
		var o: Vector3 = (it[1] as Transform3D).origin
		var key: = Vector2i(floori(o.x / CELL), floori(o.z / CELL))
		if not cells.has(key):
			cells[key] = []
		(cells[key] as Array).append(it)
	var keys: Array = cells.keys()
	keys.sort()
	var out: Array = []
	for key in keys:
		out.append_array(cells[key])
	return out



func fold(_on: bool) -> void :
	pass


func _stands(s: int, k: int) -> bool:
	if not is_instance_valid(blk) or blk.layout == null or k < 0 or k >= blk.storeys:
		return false
	return blk.cell[blk.chunk_index(s, k)] == 1 and blk.slab_alive(s, k)



func _on_screen(s: int, k: int, cam: Camera3D) -> bool:
	var L: PanelLayout = blk.layout
	var size: = cam.get_viewport().get_visible_rect().size
	var box: = Rect2(Vector2.ZERO, size).grow(size.y * 0.15)
	var y: = L.floor_y(k) + 0.7
	var lo: = Vector2(INF, INF)
	var hi: = - lo
	for u: float in [L.sections[s].u0, L.sections[s].u1]:
		for v: float in [0.0, PanelLayout.DEPTH]:
			var p: = cam.unproject_position(L.to_world(u, v, y))
			lo = lo.min(p)
			hi = hi.max(p)
	return box.intersects(Rect2(lo, hi - lo))



func _weld(w: Weld, list: Array, t0: int, budget_us: int) -> void :
	while w.i < list.size():
		var it: Array = list[w.i]
		w.i += 1
		var name: String = it[0]
		if not _items.has(name):
			continue
		var xf: Transform3D = it[1]
		if w.lod == 2:
			if not bool(it[3]) or _high(name) * xf.basis.y.length() < THROWS:
				continue
			var sh: Array = _items[name]["shadow"]
			var sp: PackedVector3Array = sh[0]
			_index(w.I, sh[1], w.P.size())
			w.P.append_array(xf * sp)
			if Time.get_ticks_usec() - t0 > budget_us:
				return
			continue
		var lods: Array = _items[name]["lods"]
		var a: Array = lods[mini(2 if w.lod == 3 else (1 if w.lod == 0 and _is_flat(name) else w.lod), lods.size() - 1)]
		var p: PackedVector3Array = a[0]
		var n: PackedVector3Array = a[1]
		var tint: Color = it[2]
		var c: = PackedColorArray()
		c.resize(p.size())
		c.fill(Color(clampf(tint.r / TINT, 0.0, 1.0), clampf(tint.g / TINT, 0.0, 1.0), clampf(tint.b / TINT, 0.0, 1.0), tint.a))

		var nb: = Transform3D(xf.basis.inverse().transposed(), Vector3.ZERO)
		if name.begins_with("plant"):
			_index(w.lI, a[4], w.lP.size())
			w.lP.append_array(xf * p)
			w.lN.append_array(nb * n)
			w.lU.append_array(a[2])
			w.lV.append_array(a[3])
			w.lC.append_array(c)
			if w.lP.size() > SURFACE:
				_flush(w, true)
				return
		else:
			_index(w.I, a[4], w.P.size())
			w.P.append_array(xf * p)
			w.N.append_array(nb * n)
			w.U.append_array(a[2])
			w.V.append_array(a[3])
			w.C.append_array(c)
			if w.P.size() > SURFACE:
				_flush(w, false)
				return
		if Time.get_ticks_usec() - t0 > budget_us:
			return


static func _is_flat(name: String) -> bool:
	if not _flat.has(name):
		var on: = false
		for pre: String in FLAT_FACED:
			on = on or name.begins_with(pre)
		_flat[name] = on
	return _flat[name]



static func _high(name: String) -> float:
	if not _height.has(name):
		var h: float = (_items[name]["hi"] as Vector3).y
		for pre: String in HUNG:
			if name.begins_with(pre):
				h = 0.0
		_height[name] = h
	return _height[name]


func _index(out: PackedInt32Array, src: PackedInt32Array, base: int) -> void :
	var at: = out.size()
	out.resize(at + src.size())
	for i: int in src:
		out[at] = i + base
		at += 1




func _flush(w: Weld, leaves: bool) -> void :
	if (w.lP if leaves else w.P).is_empty():
		return
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = w.lP if leaves else w.P
	arr[Mesh.ARRAY_INDEX] = w.lI if leaves else w.I
	if w.lod != 2:
		arr[Mesh.ARRAY_NORMAL] = w.lN if leaves else w.N
		arr[Mesh.ARRAY_TEX_UV] = w.lU if leaves else w.U
		arr[Mesh.ARRAY_TEX_UV2] = w.lV if leaves else w.V
		arr[Mesh.ARRAY_COLOR] = w.lC if leaves else w.C
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, _cut if leaves else _mat)
	w.parts.append(_put(m, w.lod))
	tris_up[w.lod] += (w.lI if leaves else w.I).size() / 3
	if leaves:
		w.lP = PackedVector3Array()
		w.lN = PackedVector3Array()
		w.lU = PackedVector2Array()
		w.lV = PackedVector2Array()
		w.lC = PackedColorArray()
		w.lI = PackedInt32Array()
	else:
		w.P = PackedVector3Array()
		w.N = PackedVector3Array()
		w.U = PackedVector2Array()
		w.V = PackedVector2Array()
		w.C = PackedColorArray()
		w.I = PackedInt32Array()



func _put(m: ArrayMesh, lod: int) -> Array:
	if as_nodes:
		var mi: = MeshInstance3D.new()
		mi.mesh = m
		mi.top_level = true
		mi.visible = false
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if lod == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		return [m, RID(), mi]
	var rid: = RenderingServer.instance_create()
	RenderingServer.instance_set_visible(rid, false)
	RenderingServer.instance_set_base(rid, m.get_rid())
	if lod == 2:
		RenderingServer.instance_set_layer_mask(rid, 1 | CAST_LAYER)
		RenderingServer.instance_geometry_set_cast_shadows_setting(rid, RenderingServer.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
	else:
		RenderingServer.instance_geometry_set_cast_shadows_setting(rid, RenderingServer.SHADOW_CASTING_SETTING_OFF)
	RenderingServer.instance_set_scenario(rid, get_world_3d().scenario)
	return [m, rid, null]



func _stand(u: Up) -> void :
	var w: = u.job
	_flush(w, false)
	_flush(w, true)
	u.job = null
	u.drawn[w.lod] = w.parts
	welded += 1
	_show()



func count() -> int:
	var n: = 0
	for s in _up:
		n += (_up[s] as Up).items.size()
	return n
