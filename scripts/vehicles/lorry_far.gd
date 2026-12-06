class_name LorryFar
extends RefCounted































static var on: bool = not UserArgs.args.has("--nolorryfar")
const STEPS: = 3
const SUFFIX: = "_far.res"

const SUM_STRIDE: = 61


static var _books: = {}


static var _made: = {}

static var built: = 0

static var _warmed: = {}



static func sum_of(index_data: PackedByteArray) -> int:
	var s: = index_data.size()
	var n: = index_data.size()
	var i: = 0
	while i < n:
		s = (s * 31 + index_data[i]) & 1073741823
		i += SUM_STRIDE
	return s


static func key_of(index_data: PackedByteArray, index_count: int) -> String:
	return "%d:%d" % [index_count / 3, sum_of(index_data)]



static func book(scene: String) -> Dictionary:
	var got = _books.get(scene)
	if got != null:
		return got
	var out: = {}
	var p: = scene.get_basename() + SUFFIX
	if ResourceLoader.exists(p):
		var r: = load(p) as Resource
		if r != null and r.has_meta(&"far"):
			var d = r.get_meta(&"far")
			if d is Dictionary and (d as Dictionary).get("surfaces") is Dictionary:
				out = (d as Dictionary)["surfaces"]
	_books[scene] = out
	return out



static func thin(index_data: PackedByteArray, index_count: int, drop: PackedByteArray) -> PackedByteArray:
	var out: = PackedByteArray()
	if index_count <= 0 or index_data.size() % index_count != 0:
		return out
	var tb: = (index_data.size() / index_count) * 3
	var nt: = index_count / 3
	if drop.size() * 8 < nt:
		return out
	var run: = -1
	for t in nt:
		if (drop[t >> 3] >> (t & 7)) & 1 == 0:
			if run < 0:
				run = t
		elif run >= 0:
			out.append_array(index_data.slice(run * tb, t * tb))
			run = -1
	if run >= 0:
		out.append_array(index_data.slice(run * tb, nt * tb))
	return out




static func steps_for(mesh: Mesh) -> Array:
	if mesh == null:
		return []

	var path: = mesh.resource_path
	if path == "":
		return []
	var e = _made.get(path)
	if e != null:
		return (e as Dictionary)["far"]
	var far: Array = []
	var tris: Array = [0, 0, 0, 0]
	_made[path] = {"src": mesh, "far": far, "tris": tris}
	var cut: = path.find("::")
	if cut <= 0 or not (mesh is ArrayMesh):
		return far
	var bk: = book(path.substr(0, cut))
	if bk.is_empty():
		return far
	var surfs = mesh.get("_surfaces")
	if not (surfs is Array) or (surfs as Array).is_empty():
		return far
	var masks: Array = []
	var any: = false
	for d: Dictionary in surfs:
		var m = null
		var ic: = int(d.get("index_count", 0))
		if ic >= 3 and int(d.get("primitive", -1)) == Mesh.PRIMITIVE_TRIANGLES and d.get("index_data") is PackedByteArray:
			m = bk.get(key_of(d["index_data"], ic))
			if m is Array and (m as Array).size() == STEPS:
				any = true
			else:
				m = null
		masks.append(m)
		tris[0] += ic / 3
	if not any:
		return far
	for st in STEPS:
		var arr: Array = []
		var n: = 0
		for s in (surfs as Array).size():
			var one: Dictionary = (surfs[s] as Dictionary).duplicate()
			one.erase("lods")
			var ic: = int(one.get("index_count", 0))
			if masks[s] != null:
				var bpi: int = (one["index_data"] as PackedByteArray).size() / ic
				var kept: = thin(one["index_data"], ic, (masks[s] as Array)[st])

				if kept.size() >= 3 * bpi:
					one["index_count"] = kept.size() / bpi
					one["index_data"] = kept
			n += int(one.get("index_count", 0)) / 3
			arr.append(one)
		var fm: = ArrayMesh.new()
		fm.set("_surfaces", arr)
		if fm.get_surface_count() != (surfs as Array).size():
			far.clear()
			return far
		fm.resource_name = "%s far %d" % [path.get_file(), st + 1]
		far.append(fm)
		tris[st + 1] = n
	built += 1
	return far






static func prewarm() -> void :
	if not on or not LorryBudget.on:
		return
	var scenes: = {}
	for t in maxi(Game.factions.size(), 2):
		var f: = Game.faction_of(t)
		var list: Array = Faction.lorries(f)
		if list.is_empty():
			if M35Truck.on:
				scenes[M35Truck.SCENE] = true
			continue
		for i in list.size():
			var rp: = RebelLorry.scene_path(f, i)
			if rp != "":
				scenes[rp] = true
	for p: String in scenes:
		if _warmed.has(p):
			continue
		_warmed[p] = true
		if book(p).is_empty() or not ResourceLoader.exists(p):
			continue
		var ps: = load(p) as PackedScene
		if ps == null:
			continue
		var model: = ps.instantiate()
		var body: = model.get_node_or_null(^"Body") as MeshInstance3D
		if body != null:
			steps_for(body.mesh)
		model.free()



static func tris_of(mesh: Mesh) -> Array:
	if mesh == null or mesh.resource_path == "":
		return [0, 0, 0, 0]
	steps_for(mesh)
	return (_made[mesh.resource_path] as Dictionary)["tris"]




static func apply(mi: MeshInstance3D, step: int) -> int:
	var mesh: = mi.mesh
	if mesh == null:
		return 0
	var base: RID = mesh.get_rid()
	var got: = 0
	if on and step > 0:
		var far: Array = steps_for(mesh)
		if not far.is_empty():
			got = mini(step, far.size())
			base = (far[got - 1] as ArrayMesh).get_rid()
	var inst: = mi.get_instance()
	RenderingServer.instance_set_base(inst, base)
	for s in mi.get_surface_override_material_count():
		var m: = mi.get_surface_override_material(s)
		if m != null:
			RenderingServer.instance_set_surface_override_material(inst, s, m.get_rid())
	return got



static func refresh() -> void :
	for e: Dictionary in _made.values():
		var far: Array = e["far"]
		if far.is_empty():
			continue
		var src: Mesh = e["src"]
		for s in src.get_surface_count():
			var m: = src.surface_get_material(s)
			for fm: ArrayMesh in far:
				if fm.surface_get_material(s) != m:
					fm.surface_set_material(s, m)
