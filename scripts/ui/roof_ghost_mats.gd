class_name RoofGhostMats
extends RefCounted




































static var on: bool = not UserArgs.args.has("--oldhousemats")




const OPAQUE: = 0.999


var _copies: = {}


var _back: = {}

var made: = 0



func clear() -> void :
	_copies.clear()
	_back.clear()



func is_copy(m: Material) -> bool:
	return m != null and _back.has(m)









func wear(b, gi: GeometryInstance3D, alpha: float) -> BaseMaterial3D:
	var cur: = gi.material_override as BaseMaterial3D
	if cur == null:
		return null
	var is_own: bool = _back.has(cur)
	if alpha < OPAQUE:
		if is_own:
			return cur
		var copy: = _copy_of(b, cur)
		gi.material_override = copy


		if gi.sorting_offset != 0.0:
			gi.set_meta(&"roof_ghost_offset", gi.sorting_offset)
			gi.sorting_offset = 0.0
		return copy
	if is_own:
		RoofView.set_alpha(cur, 1.0)
		gi.material_override = _back[cur]
		if gi.has_meta(&"roof_ghost_offset"):
			gi.sorting_offset = float(gi.get_meta(&"roof_ghost_offset"))
	return null










func wear_surfaces(mi: MeshInstance3D, alpha: float) -> void :
	var n: = mi.get_surface_override_material_count()
	if n == 0:
		return
	var ghost: bool = alpha < OPAQUE
	var on_now: bool = bool(mi.get_meta(&"roof_ghost_on", false))
	if ghost and not on_now:
		var copies: Array = mi.get_meta(&"roof_ghost_copies", [])
		if copies.size() != n:
			copies = []
			var back: Array = []
			copies.resize(n)
			back.resize(n)
			for k in n:
				var over: Material = mi.get_surface_override_material(k)
				back[k] = over
				var active: Material = over
				if active == null and mi.mesh != null:
					active = mi.mesh.surface_get_material(k)
				if active is BaseMaterial3D:
					copies[k] = active.duplicate()
					made += 1
			mi.set_meta(&"roof_ghost_copies", copies)
			mi.set_meta(&"roof_ghost_back", back)
		for k in n:
			if copies[k] != null:
				mi.set_surface_override_material(k, copies[k])
		mi.set_meta(&"roof_ghost_on", true)
		on_now = true
	for k in n:
		var over: Material = mi.get_surface_override_material(k)


		if over == null and mi.mesh != null and mi.mesh.surface_get_material(k) is ShaderMaterial:
			over = mi.mesh.surface_get_material(k)
		if over is ShaderMaterial:
			if over.has_meta(&"ghost_shaders"):
				RoofView.set_ghost(over as ShaderMaterial, 
					over.get_meta(&"ghost_shaders") as Array, alpha)
			continue

		if on_now and over is BaseMaterial3D:
			RoofView.set_alpha(over as BaseMaterial3D, alpha)
	if not ghost and on_now:
		var back: Array = mi.get_meta(&"roof_ghost_back", [])
		var copies: Array = mi.get_meta(&"roof_ghost_copies", [])
		for k in mini(n, mini(back.size(), copies.size())):
			if copies[k] != null:
				mi.set_surface_override_material(k, back[k])
		mi.set_meta(&"roof_ghost_on", false)



func _copy_of(b, shared: BaseMaterial3D) -> BaseMaterial3D:
	if not _copies.has(b):
		_copies[b] = {}
	var copies: Dictionary = _copies[b]
	var copy: BaseMaterial3D = copies.get(shared)
	if copy == null:
		copy = shared.duplicate() as BaseMaterial3D
		copies[shared] = copy
		_back[copy] = shared
		made += 1
	return copy
