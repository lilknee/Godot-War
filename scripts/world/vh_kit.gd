class_name VillageHouseKit
extends RefCounted































static var on: bool = not UserArgs.args.has("--oldvillagekit")








static var far_on: bool = not SpeedSwitch.old("kitfar")
const FAR_ON: = 110.0
const FAR_OFF: = 96.0

const DIR: = "res://Assets/Village/House/kit/"
const TEX: = "res://Assets/Village/House/"
const MODULES: = ["vh_window", "vh_shutters", "vh_panel", "vh_panel_s", "vh_door_tall", "vh_door_low"]
const CHUNK: = 64.0
const KEY: = &"village_house_kit"
const VGLASS: = preload("res://scripts/world/village_glass.gd")
const VDOORS: = preload("res://scripts/world/village_doors.gd")

const PANEL_MIN: = 1.38
const SHORT_PANEL: = 1.05

const SKIN_OUT: = 0.048


static var _mesh: = {}
static var _ok: = -1

static var _mats: = {}


class KitState extends RefCounted:
	var root: Node3D = null

	var nodes: = {}

	var entries: = {}

	var owned: = {}


	var cut: = {}


	var far_band: = false
	var far: = false
	var cast_was: = {}


static func ready() -> bool:
	if not on:
		return false
	if _ok < 0:
		_ok = 1
		for m in MODULES:
			if not ResourceLoader.exists(DIR + m + ".glb"):
				_ok = 0
				break
	return _ok == 1



static func _module(name: String) -> Mesh:
	if _mesh.has(name):
		return _mesh[name]
	var scene: PackedScene = load(DIR + name + ".glb")
	var mesh: ArrayMesh = null
	if scene != null:
		var root: = scene.instantiate()
		for n in root.find_children("*", "MeshInstance3D", true, false):
			var src: Mesh = (n as MeshInstance3D).mesh
			if src != null:
				mesh = src.duplicate() as ArrayMesh
				break
		root.free()
	if mesh != null:
		_scene_surfaces[name] = mesh.get_surface_count()
		for i in mesh.get_surface_count():
			var sm: Material = mesh.surface_get_material(i)
			var nm: String = sm.resource_name if sm != null else ""
			mesh.surface_set_material(i, _material(name, nm))

		if VGLASS.vg_on and VGLASS.PANES.has(name):
			for i in range(mesh.get_surface_count() - 1, -1, -1):
				var gm: Material = mesh.surface_get_material(i)
				if gm == _material(name, "glass"):
					mesh.surface_remove(i)


		if VDOORS.on and VDOORS.DOOR_MODULES.has(name):
			var dm: = _material(name, "door")
			var tm: = _material(name, "tin")
			VDOORS.take_leaf(mesh, dm, tm)
			for i in range(mesh.get_surface_count() - 1, -1, -1):
				var lm: Material = mesh.surface_get_material(i)
				if lm == dm or lm == tm:
					mesh.surface_remove(i)




		if mesh.get_surface_count() != (scene_surfaces(name)):
			mesh.shadow_mesh = null
	_mesh[name] = mesh
	return mesh



static var _scene_surfaces: = {}
static func scene_surfaces(name: String) -> int:
	return int(_scene_surfaces.get(name, -1))



static func _material(module: String, surface: String) -> Material:

	var tinted: bool = surface in ["surround", "shutter", "veranda"] or (surface == "joinery" and not module.begins_with("vh_panel"))
	var mkey: = surface + ("/t" if tinted else "")
	if _mats.has(mkey):
		return _mats[mkey]
	var m: = StandardMaterial3D.new()

	m.vertex_color_use_as_albedo = tinted
	m.vertex_color_is_srgb = tinted
	match surface:
		"joinery", "surround":
			_tex(m, "vh_boards", 0.9, 0.5)
			m.albedo_color = Color(1, 1, 1) if tinted else Color(0.92, 0.92, 0.89)
		"shutter", "veranda", "door":
			_tex(m, "vh_flaky", 1.0 if surface != "veranda" else 1.4, 0.8)
			if surface == "door":
				m.albedo_color = Color(0.55, 0.36, 0.24)
		"glass":


			m.albedo_color = Color(0.3, 0.36, 0.42, 0.5)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.roughness = 0.12
			m.metallic_specular = 0.95
		"lace":
			var lace: Texture2D = load(TEX + "vh_lace.png") if ResourceLoader.exists(TEX + "vh_lace.png") else null
			m.albedo_texture = lace
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.35
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.roughness = 0.9
		"tin":
			m.albedo_color = Color(0.56, 0.58, 0.59)
			m.metallic = 0.8
			m.roughness = 0.38
		"snow":
			m.albedo_color = BuildingGen.SNOW_ROOF
			m.roughness = BuildingGen.SNOW_ROOF_ROUGH
		"concrete":
			_tex(m, "vh_plaster", 1.5, 1.4)
			m.albedo_color = Color(0.56, 0.56, 0.55)
		"roof":
			m.albedo_color = Color(0.4, 0.21, 0.16)
			m.metallic = 0.3
			m.roughness = 0.62
		_:
			m.albedo_color = Color(0.5, 0.5, 0.5)
	_mats[mkey] = m
	return m


static func _tex(m: StandardMaterial3D, set_name: String, tile: float, bump: float) -> void :
	var a: = TEX + set_name + "_albedo.png"
	if not ResourceLoader.exists(a):
		return
	m.albedo_texture = load(a)
	m.normal_enabled = true
	m.normal_texture = load(TEX + set_name + "_nrm.png")
	m.normal_scale = bump
	m.roughness_texture = load(TEX + set_name + "_rough.png")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = 1.0
	var s: = 1.0 / tile
	m.uv1_scale = Vector3(s, s, 1.0)


static func _state(arena: Node) -> KitState:
	if arena.has_meta(KEY):
		var st: KitState = arena.get_meta(KEY)
		if st != null and st.root != null and is_instance_valid(st.root):
			return st
	var st2: = KitState.new()
	st2.root = Node3D.new()
	st2.root.name = "VillageHouseKit"
	arena.add_child(st2.root)
	arena.set_meta(KEY, st2)
	return st2



static func modules_for(b, o: BuildingGen.Opening) -> Array:
	var out: Array = []
	var w: = o.width()
	if not o.is_door:
		if w >= PANEL_MIN:
			out.append("vh_panel")
		elif absf(w - SHORT_PANEL) < 0.06 and _veranda_of(b, o):
			out.append("vh_panel_s")
		else:
			out.append("vh_window")
			if bool(b.get_meta(&"vh_shutters", false)) and _street_side(b, o):
				out.append("vh_shutters")
	elif o.exterior and w < 1.2:
		out.append("vh_door_low" if o.wall_h < BuildingGen.WALL_H - 0.3 else "vh_door_tall")
	return out


static func _veranda_of(b, o: BuildingGen.Opening) -> bool:
	if b.wings.size() < 2:
		return false
	return (b.wings[1] as Rect2).grow(0.3).has_point(Vector2(o.pos.x, o.pos.z))



static func _street_side(b, o: BuildingGen.Opening) -> bool:
	var back: Vector2 = b.get_meta(&"vh_back", Vector2.ZERO)
	return Vector2(o.normal.x, o.normal.z).dot(back) < 0.5




static func xform(o: BuildingGen.Opening) -> Transform3D:
	var n: = o.normal.normalized()
	var t: = Vector3(n.z, 0.0, - n.x)



	return Transform3D(Basis(t, Vector3.UP, n), o.pos + n * SKIN_OUT)








static func steps(b) -> Array:
	var out: Array = []
	if b == null or bool(b.get("fallen")):
		return out
	for o: BuildingGen.Opening in b.openings:
		var mods: = modules_for(b, o)
		var treads: = 3 if mods.has("vh_door_tall") else (2 if mods.has("vh_door_low") else 0)
		if treads == 0:
			continue
		var n: = o.normal.normalized()
		var t: = Vector3(n.z, 0.0, - n.x)
		var face: = o.pos + n * (BuildingGen.WALL_T * 0.5 + SKIN_OUT)
		var hw: = o.width() * 0.5 + 0.25
		var c0: = face - t * hw
		var c1: = face + t * hw + n * (0.32 * float(treads))
		var lo: = Vector2(minf(c0.x, c1.x), minf(c0.z, c1.z))
		var hi: = Vector2(maxf(c0.x, c1.x), maxf(c0.z, c1.z))
		out.append({"rect": Rect2(lo, hi - lo), "h": 0.16 * float(treads)})
	return out




static func refresh(arena: Node, b, paints: Dictionary) -> void :
	if not ready() or arena == null:
		return
	var st: = _state(arena)
	var bid: int = b.get_instance_id()
	var dirty: = {}
	if not st.owned.has(bid):
		var list: Array = []
		for o: BuildingGen.Opening in b.openings:
			for m: String in modules_for(b, o):
				var key: = Vector2i(int(floor(o.pos.x / CHUNK)), int(floor(o.pos.z / CHUNK)))
				if not st.entries.has(key):
					st.entries[key] = {}
				var per: Dictionary = st.entries[key]
				if not per.has(m):
					per[m] = []
				var col: Color = paints.get("shutter" if m == "vh_shutters" else ("veranda" if m.begins_with("vh_panel") else "joinery"), 
					Color.WHITE)
				(per[m] as Array).append([xform(o), col, true, false])
				list.append([key, m, (per[m] as Array).size() - 1, o])
				dirty[key] = true
		st.owned[bid] = list

		VGLASS.place(arena, b, list)

		VDOORS.place(arena, b, list)
	for e: Array in st.owned[bid]:
		var o: BuildingGen.Opening = e[3]
		var shown: bool = not b.fallen and not BuildingGen.blown(arena, o)
		var row: Array = st.entries[e[0]][e[1]][e[2]]
		if bool(row[2]) != shown:
			row[2] = shown
			dirty[e[0]] = true
	for key in dirty:
		_write(st, key)

	if st.cut.has(bid):
		_cut_write(st, bid)

	VGLASS.sync(arena, b)
	VDOORS.sync(arena, b)



static func _write(st: KitState, key: Vector2i) -> void :
	if not st.nodes.has(key):
		st.nodes[key] = {}
	var per_node: Dictionary = st.nodes[key]
	var per: Dictionary = st.entries[key]
	for m: String in per:
		var rows: Array = per[m]
		var mmi: MultiMeshInstance3D = per_node.get(m, null)
		if mmi == null:
			var mesh: = _module(m)
			if mesh == null:
				continue
			var mm: = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = mesh
			mmi = MultiMeshInstance3D.new()
			mmi.name = "%s_%d_%d" % [m, key.x, key.y]
			mmi.multimesh = mm
			st.root.add_child(mmi)
			per_node[m] = mmi
		var mm2: MultiMesh = mmi.multimesh
		mm2.instance_count = rows.size()
		for i in rows.size():
			var r: Array = rows[i]
			var xf: Transform3D = r[0]

			if not bool(r[2]) or (r.size() > 3 and bool(r[3])):
				xf = Transform3D(Basis().scaled(Vector3(0.0001, 0.0001, 0.0001)), xf.origin - Vector3(0.0, 50.0, 0.0))
			mm2.set_instance_transform(i, xf)
			mm2.set_instance_color(i, r[1])




static func view(arena: Node, zoom: float) -> void :
	if arena == null or not arena.has_meta(KEY):
		return
	var st: KitState = arena.get_meta(KEY)
	if st == null:
		return
	if zoom > FAR_ON:
		st.far_band = true
	elif zoom < FAR_OFF:
		st.far_band = false
	var want: = st.far_band and far_on
	if want != st.far:
		set_far(arena, want)



static func set_far(arena: Node, on_: bool) -> void :
	if arena == null or not arena.has_meta(KEY):
		return
	var st: KitState = arena.get_meta(KEY)
	if st == null or st.far == on_:
		return
	st.far = on_
	if on_:
		for holder: Node in [st.root, arena.get_node_or_null("VillageGlass"), arena.get_node_or_null("VillageDoors")]:
			if holder == null or not is_instance_valid(holder):
				continue
			for n in holder.find_children("*", "GeometryInstance3D", true, false):
				var gi: = n as GeometryInstance3D
				if gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					continue
				st.cast_was[gi.get_instance_id()] = [gi, gi.cast_shadow]
				gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		for id in st.cast_was:
			var e: Array = st.cast_was[id]
			if is_instance_valid(e[0]):
				(e[0] as GeometryInstance3D).cast_shadow = e[1]
		st.cast_was.clear()




static func paints_of(b) -> Dictionary:
	return b.get_meta(&"vh_paints", {"joinery": Color.WHITE, "shutter": Color(0.12, 0.24, 0.52), "veranda": Color(0.9, 0.9, 0.88)})



static func count(arena: Node) -> Vector2i:
	if arena == null or not arena.has_meta(KEY):
		return Vector2i.ZERO
	var st: KitState = arena.get_meta(KEY)
	var shown: = 0
	var all: = 0
	for key in st.entries:
		for m in st.entries[key]:
			for r: Array in st.entries[key][m]:
				all += 1
				if bool(r[2]):
					shown += 1
	return Vector2i(shown, all)









static func set_cut(arena: Node, b, make: Callable) -> void :
	if not ready() or arena == null or b == null:
		return
	var st: = _state(arena)
	var bid: int = b.get_instance_id()
	if not st.owned.has(bid):
		return
	if st.cut.has(bid):
		_cut_free(st, bid)
	st.cut[bid] = {"make": make, "nodes": []}
	_cut_rows(st, bid, true)
	_cut_write(st, bid)



static func clear_cut(arena: Node, b) -> void :
	if arena == null or b == null or not arena.has_meta(KEY):
		return
	var st: = _state(arena)
	var bid: int = b.get_instance_id()
	if not st.cut.has(bid):
		return
	_cut_free(st, bid)
	st.cut.erase(bid)
	_cut_rows(st, bid, false)



static func is_cut(arena: Node, b) -> bool:
	if arena == null or b == null or not arena.has_meta(KEY):
		return false
	return _state(arena).cut.has(b.get_instance_id())


static func _cut_rows(st: KitState, bid: int, on_: bool) -> void :
	var dirty: = {}
	for e: Array in st.owned[bid]:
		var row: Array = st.entries[e[0]][e[1]][e[2]]
		while row.size() < 4:
			row.append(false)
		if bool(row[3]) != on_:
			row[3] = on_
			dirty[e[0]] = true
	for key in dirty:
		_write(st, key)


static func _cut_free(st: KitState, bid: int) -> void :
	var cs: Dictionary = st.cut.get(bid, {})
	for n in cs.get("nodes", []):
		if n != null and is_instance_valid(n):
			(n as Node).queue_free()
	cs["nodes"] = []



static func _cut_write(st: KitState, bid: int) -> void :
	var cs: Dictionary = st.cut.get(bid, {})
	if cs.is_empty() or not st.owned.has(bid):
		return
	_cut_free(st, bid)
	var make: Callable = cs["make"]
	var groups: = {}
	for e: Array in st.owned[bid]:
		var m: String = e[1]
		var row: Array = st.entries[e[0]][e[1]][e[2]]
		if not bool(row[2]):
			continue
		var o = e[3]
		var gk: = "%s@%d" % [m, roundi(float(o.pos.y) * 100.0)]
		if not groups.has(gk):
			groups[gk] = {"mesh": make.call(_module(m), m, o), "rows": []}
		(groups[gk]["rows"] as Array).append(row)
	var nodes: Array = []
	for gk in groups:
		var gr: Dictionary = groups[gk]
		var mesh: Mesh = gr["mesh"]
		if mesh == null:
			continue
		var rows: Array = gr["rows"]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = rows.size()
		for i in rows.size():
			mm.set_instance_transform(i, rows[i][0])
			mm.set_instance_color(i, rows[i][1])
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "Cut_" + String(gk).replace("@", "_")
		mmi.multimesh = mm
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		st.root.add_child(mmi)
		nodes.append(mmi)
	cs["nodes"] = nodes
