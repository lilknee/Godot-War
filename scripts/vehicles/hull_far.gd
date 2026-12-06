class_name HullFar
extends RefCounted




































static var on: bool = not SpeedSwitch.old("hullfar")

const FAR_ON: = 110.0
const FAR_OFF: = 96.0

const KEY: = 5.0
const META: = &"hull_far"

const SUN_ONLY: = 1e-06


const EPS: = 1e-06

const EVERY_MS: = 1000

static var _band: = false
static var _far: = false
static var _sun_too: = true
static var _next_ms: = 0
static var _arena_id: = 0

static var _books: = {}

static var hulls_far: = 0
static var meshes_far: = 0



static func view(g: Node, zoom: float) -> void :
	if zoom > FAR_ON:
		_band = true
	elif zoom < FAR_OFF:
		_band = false
	var want: = _band and on
	var now: = SimClock.ms()
	if want == _far and ( not want or now < _next_ms):
		return
	_next_ms = now + EVERY_MS
	apply(g, want)



static func apply(g: Node, far: bool) -> void :
	if g == null:
		return
	var arena = g.get("arena")
	var aid: int = arena.get_instance_id() if arena != null and is_instance_valid(arena) else 0
	if aid != _arena_id:

		_arena_id = aid
		_books.clear()
	var sun_too: bool = true
	var q = g.get("quality")
	if q != null:
		sun_too = float(q.mesh_lod_threshold()) <= EPS * 2.0



	var all: = far != _far or sun_too != _sun_too
	_far = far
	_sun_too = sun_too
	var n_h: = 0
	var n_m: = 0
	for v in g.get("vehicles"):
		if not is_instance_valid(v):
			continue
		var id: int = v.get_instance_id()
		var book = _books.get(id)
		var fresh: = book == null
		if fresh:
			book = _find(v)
			_books[id] = book
		var gear: Array = book[0]
		var rest: Array = book[1]
		if gear.is_empty() and rest.is_empty():
			continue
		if far:
			n_h += 1
			n_m += gear.size() + (rest.size() if sun_too else 0)
		if not (all or (fresh and far)):
			continue
		for mi in gear:
			if is_instance_valid(mi):
				(mi as MeshInstance3D).lod_bias = 0.0 if far else 1.0
		for mi in rest:
			if is_instance_valid(mi):
				var m: = mi as MeshInstance3D
				m.lod_bias = _sun_bias(m) if far and sun_too else 1.0
	hulls_far = n_h
	meshes_far = n_m
	if _books.size() > n_h + 96 and _books.size() > (g.get("vehicles") as Array).size() * 2:
		_purge()



static func _sun_bias(mi: MeshInstance3D) -> float:
	var sc: Vector3 = mi.global_transform.basis.get_scale().abs() if mi.is_inside_tree() else Vector3.ONE
	return SUN_ONLY / (KEY * maxf(maxf(sc.x, maxf(sc.y, sc.z)), 0.001))



static func _find(v: Node) -> Array:
	var gear: Array = []
	var rest: Array = []
	var model: = v.get_node_or_null(^"Model")
	if model != null:
		for n in model.find_children("*", "MeshInstance3D", true, false):
			var mi: = n as MeshInstance3D
			if mi.mesh == null or not mi.mesh.has_meta(META):
				continue
			if String(mi.name) == "Gear":
				gear.append(mi)
			else:
				rest.append(mi)
	return [gear, rest]


static func _purge() -> void :
	for id in _books.keys():
		if not is_instance_id_valid(int(id)):
			_books.erase(id)
