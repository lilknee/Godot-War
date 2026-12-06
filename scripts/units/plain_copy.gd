class_name PlainCopy
extends RefCounted

































static var old_copy: bool = UserArgs.args.has("--olddropcopy")

const FLOOR_OUTLINE: = preload("res://scripts/ui/floor_outline.gd")


static var made: = 0
static var left_out: = 0



static func of(src: Node3D) -> Node3D:
	if src == null or not is_instance_valid(src):
		return null
	if old_copy:
		return src.duplicate() as Node3D
	made += 1
	return _node(src)


static func _node(src: Node3D) -> Node3D:
	var out: Node3D = null
	if src is MeshInstance3D:
		out = _mesh(src as MeshInstance3D)
	elif src is VisualInstance3D:
		left_out += 1
		return null
	else:
		out = Node3D.new()
	out.name = src.name
	out.transform = src.transform
	out.visible = src.visible
	for key in src.get_meta_list():
		out.set_meta(key, src.get_meta(key))
	for c in src.get_children():
		if not (c is Node3D):
			left_out += 1
			continue
		var cc: = _node(c as Node3D)
		if cc != null:
			out.add_child(cc)
	return out




static func _mesh(src: MeshInstance3D) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = src.mesh
	mi.skin = src.skin
	mi.skeleton = src.skeleton


	mi.material_override = FLOOR_OUTLINE.own_of(src)
	for i in src.get_surface_override_material_count():
		mi.set_surface_override_material(i, src.get_surface_override_material(i))
	mi.cast_shadow = src.cast_shadow
	mi.layers = src.layers
	mi.custom_aabb = src.custom_aabb
	mi.extra_cull_margin = src.extra_cull_margin
	mi.lod_bias = src.lod_bias
	mi.gi_mode = src.gi_mode
	mi.transparency = src.transparency
	mi.ignore_occlusion_culling = src.ignore_occlusion_culling
	mi.sorting_offset = src.sorting_offset
	mi.sorting_use_aabb_center = src.sorting_use_aabb_center
	mi.visibility_range_begin = src.visibility_range_begin
	mi.visibility_range_begin_margin = src.visibility_range_begin_margin
	mi.visibility_range_end = src.visibility_range_end
	mi.visibility_range_end_margin = src.visibility_range_end_margin
	mi.visibility_range_fade_mode = src.visibility_range_fade_mode
	return mi
