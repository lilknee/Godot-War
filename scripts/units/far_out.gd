class_name FarOut
extends RefCounted





































static var on: bool = not SpeedSwitch.old("farout")


static var held: = false



static var PX: float = _px_arg()

const KEEP_M: = 0.09

const BIAS: = 0.0


static func _px_arg() -> float:
	for a in UserArgs.args:
		if String(a).begins_with("--faroutpx="):
			return maxf(float(String(a).get_slice("=", 1)), 1.0)







	return 15.0 if SpeedSwitch.old("farwide") else 24.0



static var _books: = {}

static var cut_made: = 0
static var as_is: = 0
static var left_whole: = 0

static var made_usec: = 0

static var log_on: bool = UserArgs.args.has("--farlog")







static func dress(mi: MeshInstance3D, far: Array[GeometryInstance3D]) -> void :
	if mi == null or mi.mesh == null or mi.skin == null:
		return
	var m = mesh_for(mi.mesh, drawn_scale(mi))
	if m is Mesh:
		if m != mi.mesh:
			mi.mesh = m
		far.append(mi)





static func warm(g: Node, live: bool, model_scale: float) -> void :
	if not on or not live or g == null:
		return
	var t0: = Time.get_ticks_usec()
	var before: = cut_made + as_is + left_whole
	var sides: int = maxi(int(g.cfg.teams), 2)
	var seen: = {}
	for t in sides:
		var f: int = g.faction_of(t)
		for i in Faction.looks(f):
			if not Faction.shown(f, i):
				continue
			var ps: PackedScene = g.model_for(t, i)
			if ps == null or seen.has(ps):
				continue
			seen[ps] = true
			var model: = ps.instantiate() as Node3D
			if model == null:
				continue
			model.scale = Vector3.ONE * model_scale
			for n in model.find_children("*", "MeshInstance3D", true, false):
				var mi: = n as MeshInstance3D
				if mi.mesh != null and mi.skin != null:
					mesh_for(mi.mesh, drawn_scale(mi))
			model.free()
	var made: = cut_made + as_is + left_whole - before
	if made > 0:
		print("[farout] %d bodies' books made under the loading card in %.1f ms (%d copies cut short so far)" % [made, 
			float(Time.get_ticks_usec() - t0) / 1000.0, cut_made])











static var _rungs: = {}


static func rungs(ladder: Array, scale: float) -> Array:
	if ladder.is_empty() or not (ladder[0] is Mesh):
		return []
	var got = _rungs.get(ladder[0])
	if got != null:
		return got
	var out: Array = []
	for m in ladder:
		var c = mesh_for(m, scale) if m is Mesh else false
		if not (c is Mesh):
			out = []
			break
		out.append(c)
	_rungs[ladder[0]] = out
	return out




static func drawn_scale(n: Node3D) -> float:
	var s: = 1.0
	var p: Node = n
	while p != null:
		if p is Node3D:
			var sc: Vector3 = (p as Node3D).scale
			s *= maxf(absf(sc.x), maxf(absf(sc.y), absf(sc.z)))
		p = p.get_parent()
	return s



static func mesh_for(src: Mesh, scale: float):
	var got = _books.get(src)
	if got != null:
		return got
	var t0: = Time.get_ticks_usec()
	var out = _make(src, scale)
	made_usec += Time.get_ticks_usec() - t0
	_books[src] = out
	if log_on:
		print("[farout] %s (%s) at scale %.4f: %s; %.2f ms" % [src.resource_name, src.resource_path.get_file(), scale, 
			"left whole" if not (out is Mesh) else ("as it is" if out == src else "a copy cut short"), 
			float(Time.get_ticks_usec() - t0) / 1000.0])
	if out is Mesh:
		if out == src:
			as_is += 1
		else:
			cut_made += 1
	else:
		left_whole += 1
	return out


static func _make(src: Mesh, scale: float):
	if not (src is ArrayMesh):
		return false
	var am: = src as ArrayMesh
	for s in am.get_surface_count():
		if not MeshRead.can(am, s):
			return false
	var surfs = am.get("_surfaces")
	if not (surfs is Array) or (surfs as Array).is_empty():
		return false
	var any_level: = false
	var any_cut: = false
	var new_surfs: Array = []
	for d0 in (surfs as Array):
		if not (d0 is Dictionary):
			return false
		var d: Dictionary = d0
		var lods = d.get("lods")

		if lods is Array and (lods as Array).size() >= 2:
			var keep: Array = []
			var l: Array = lods
			var i: = 0
			var said: = ""
			while i + 1 < l.size():
				if float(l[i]) * scale <= KEEP_M:
					keep.append(l[i])
					keep.append(l[i + 1])
				if log_on:
					said += " %.2f cm%s" % [float(l[i]) * scale * 100.0, "" if float(l[i]) * scale <= KEEP_M else "(off)"]
				i += 2
			if log_on:
				print("[farout]    a surface of %d vertices, levels:%s" % [int(d.get("vertex_count", 0)), said])
			if not keep.is_empty():
				any_level = true
			if keep.size() != l.size():
				any_cut = true
				d = d.duplicate()
				if keep.is_empty():
					d.erase("lods")
				else:
					d["lods"] = keep
		new_surfs.append(d)
	if not any_level:

		return false
	if not any_cut and am.shadow_mesh == null:
		return src
	var out: = ArrayMesh.new()
	var names = am.get("_blend_shape_names")
	if names is PackedStringArray and not (names as PackedStringArray).is_empty():
		out.set("_blend_shape_names", names)
		out.blend_shape_mode = am.blend_shape_mode
	out.set("_surfaces", new_surfs)
	if out.get_surface_count() != am.get_surface_count():
		return false
	out.custom_aabb = am.custom_aabb
	out.resource_name = am.resource_name


	return out
