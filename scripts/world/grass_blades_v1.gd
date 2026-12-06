class_name GrassBladesV1
extends Node3D































const FIELDS: = [


	{"name": "Near", "spacing": 0.22, "grid": 280, "zoom": Vector4(0.0, 0.0, 40.0, 58.0), 
		"height": Vector2(0.32, 0.85), "width": 0.1, "gaps": 0.2}, 
	{"name": "Far", "spacing": 0.55, "grid": 280, "zoom": Vector4(36.0, 50.0, 100.0, 138.0), 
		"height": Vector2(0.45, 1.05), "width": 0.16, "gaps": 0.28}, 
]

const KEEP_M: = 1.0

const REAL_AUTUMN: = preload("res://scripts/world/real_autumn.gd")


static var off: bool = UserArgs.args.has("--nograssblades")

static var _debug: bool = UserArgs.args.has("--grassbladesdebug") or UserArgs.args.has("--grassbladesdebug=2")

static var _ribbon: ArrayMesh = null

var _fields: Array[MultiMeshInstance3D] = []
var _mats: Array[ShaderMaterial] = []

const COPY: = ["canopy_albedo", "canopy_metres", "canopy_lush_tint", "canopy_dry_tint", "canopy_dry", "canopy_dry_scale", 
	"canopy_dry_soft", "canopy_short", "canopy_short_scale", "canopy_short_soft", "canopy_shock", "canopy_rank", 
	"canopy_rank_half", "canopy_rank_band", "deck_tint", "deck_brightness", "deck_warmth", "deck_saturation", 
	"deck_contrast", "deck_pivot", "deck_gamma", "map_half", "road_range", "road_half_w", "trench_range", 
	"farm_fallow_cover", "farm_headland", "farm_plough_cover", "farm_stubble_cover", "farm_shoots_cover", 
	"farm_sunflower_cover", "farm_scorch_cover", "canopy_aerial_on", "canopy_aerial", "canopy_aerial_metres", 
	"canopy_aerial_offset", "canopy_aerial_dry", "canopy_aerial_near"]



static func wanted(skin: GroundStyle) -> bool:
	return not off and skin != null and REAL_AUTUMN.ground_on(skin.style)



func setup(arena: Arena, skin: GroundStyle) -> void :
	var half: float = maxf(float(skin.mat_ground.get_shader_parameter("map_half")), 100.0) + 60.0
	var keep: = _build_keep(arena, half)
	var shader: Shader = load("res://shaders/grass_blades_v1.gdshader")
	for f: Dictionary in FIELDS:
		var grid: int = f["grid"]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ribbon_mesh()
		mm.instance_count = grid * grid

		var buf: = PackedFloat32Array()
		buf.resize(grid * grid * 12)
		for i in grid * grid:
			var o: = i * 12
			buf[o] = 1.0
			buf[o + 5] = 1.0
			buf[o + 10] = 1.0
		mm.buffer = buf
		var node: = MultiMeshInstance3D.new()
		node.name = String(f["name"])
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

		node.custom_aabb = AABB(Vector3( - half, -2.0, - half), Vector3(half * 2.0, 6.0, half * 2.0))
		var mat: = ShaderMaterial.new()
		mat.shader = shader
		for k: String in COPY:
			var v: Variant = skin.mat_ground.get_shader_parameter(k)
			if v != null:
				mat.set_shader_parameter(k, v)
		mat.set_shader_parameter("blade_spacing", float(f["spacing"]))
		mat.set_shader_parameter("blade_grid", grid)
		mat.set_shader_parameter("blade_zoom", f["zoom"])
		mat.set_shader_parameter("blade_height", f["height"])
		mat.set_shader_parameter("blade_width", float(f["width"]))
		mat.set_shader_parameter("blade_gaps", float(f["gaps"]))
		if f.has("root_dark"):
			mat.set_shader_parameter("blade_root_dark", float(f["root_dark"]))
			mat.set_shader_parameter("blade_tip_light", float(f["tip_light"]))
		mat.set_shader_parameter("blade_keep", keep)
		mat.set_shader_parameter("blade_keep_half", half)
		if _debug:
			mat.set_shader_parameter("blade_debug", 2.0 if UserArgs.args.has("--grassbladesdebug=2") else 1.0)
		node.material_override = mat
		node.visible = false
		Weather.bind(mat)
		arena.bind_deck_fields(mat)
		add_child(node)
		_fields.append(node)
		_mats.append(mat)



func blade_materials() -> Array[ShaderMaterial]:
	return _mats



func set_zoom(zoom: float) -> void :
	for i in _fields.size():
		var z: Vector4 = FIELDS[i]["zoom"]
		var want: = zoom > z.x - 0.01 and zoom < z.w
		if want != _fields[i].visible:
			_fields[i].visible = want
			if _debug:
				print("[grassblades] debug: zoom %.0f -> %s %s" % [zoom, _fields[i].name, "on" if want else "off"])




func _build_keep(arena: Arena, half: float) -> ImageTexture:
	var px: = clampi(int(ceil(half * 2.0 / KEEP_M)), 16, 4096)
	var img: = Image.create(px, px, false, Image.FORMAT_L8)
	var to_px: = float(px) / (half * 2.0)
	var n: = 0
	var rects: Array = []
	for b in arena.buildings:
		if typeof(b) == TYPE_DICTIONARY and (b as Dictionary).has("center") and (b as Dictionary).has("size"):
			rects.append([b["center"], b["size"], 0.6])
	for b: Dictionary in arena.boxes:
		var s: Vector3 = b.get("size", Vector3.ZERO)
		var c0: Vector3 = b.get("center", Vector3.ZERO)



		if s.y >= 0.45 and s.x * s.z >= 0.5 and c0.y < 1.5 and c0.y + s.y > 0.3 and maxf(s.x, s.z) < 60.0:
			rects.append([c0, s, 0.25])
	for r: Array in rects:
		var c: Vector3 = r[0]
		var s: Vector3 = r[1]
		var pad: float = r[2]
		var x0: = clampi(int(floor((c.x - s.x * 0.5 - pad + half) * to_px)), 0, px - 1)
		var z0: = clampi(int(floor((c.z - s.z * 0.5 - pad + half) * to_px)), 0, px - 1)
		var x1: = clampi(int(ceil((c.x + s.x * 0.5 + pad + half) * to_px)), 0, px)
		var z1: = clampi(int(ceil((c.z + s.z * 0.5 + pad + half) * to_px)), 0, px)
		if x1 > x0 and z1 > z0:
			img.fill_rect(Rect2i(x0, z0, x1 - x0, z1 - z0), Color(1, 1, 1))
			n += 1

	var lit: = 0
	var data: = img.get_data()
	for i in range(0, data.size(), 61):
		if data[i] > 127:
			lit += 1
	var share: = float(lit) / maxf(float(data.size()) / 61.0, 1.0)
	var count: = 0
	for f: Dictionary in FIELDS:
		count += int(f["grid"]) * int(f["grid"])
	print("[grassblades] %d blades in %d fields; %d footprints kept clear (%d px map, %.1f%% of it)"
		%[count, FIELDS.size(), n, px, share * 100.0])
	if share > 0.2:
		push_warning("GrassBlades: the building map covers %.0f%% of the map" % (share * 100.0))
	return ImageTexture.create_from_image(img)




static func ribbon_mesh() -> ArrayMesh:
	if _ribbon != null:
		return _ribbon
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var uvs: = PackedVector2Array()
	var idx: = PackedInt32Array()
	var rows: = [0.0, 0.25, 0.5, 0.75]
	for t: float in rows:
		for sx: float in [-0.5, 0.5]:
			verts.append(Vector3(sx, t, 0.0))
			norms.append(Vector3(0.0, 0.0, 1.0))
			uvs.append(Vector2(sx + 0.5, t))
	verts.append(Vector3(0.0, 1.0, 0.0))
	norms.append(Vector3(0.0, 0.0, 1.0))
	uvs.append(Vector2(0.5, 1.0))
	for k in rows.size() - 1:
		var i0: = k * 2
		idx.append_array(PackedInt32Array([i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2]))
	var top: = (rows.size() - 1) * 2
	idx.append_array(PackedInt32Array([top, top + 1, verts.size() - 1]))
	var arrays: = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	_ribbon = ArrayMesh.new()
	_ribbon.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	_ribbon.custom_aabb = AABB(Vector3(-1.0, -0.1, -1.0), Vector3(2.0, 1.2, 2.0))
	return _ribbon



func follow(_pivot: Vector3, _zoom: float) -> void :
	pass
