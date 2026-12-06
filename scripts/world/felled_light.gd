class_name FelledLight
extends RefCounted















static var on: bool = not UserArgs.args.has("--oldfelledlight")



var rows: Array = []
var near_now: = false
var far_now: = false

var swaps: = 0



func add(tree: MeshInstance3D, near: Dictionary, light: Dictionary) -> void :
	if not on or tree == null or not is_instance_valid(tree):
		return
	var r: = {"tree": tree, "near": near, "light": light}
	rows.append(r)
	if not near_now and not light.is_empty():
		_wear(tree, light)
	if far_now:
		tree.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



func set_near(now: bool) -> void :
	if now == near_now:
		return
	near_now = now
	for i in range(rows.size() - 1, -1, -1):
		var r: Dictionary = rows[i]
		if not is_instance_valid(r.tree):
			rows.remove_at(i)
			continue
		var copy: Dictionary = r.near if now else r.light
		if not copy.is_empty():
			_wear(r.tree, copy)




func set_far(now: bool) -> void :
	if not on or now == far_now:
		return
	far_now = now
	var mode: = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if now else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for r: Dictionary in rows:
		if is_instance_valid(r.tree):
			r.tree.cast_shadow = mode


func _wear(tree: MeshInstance3D, copy: Dictionary) -> void :
	swaps += 1
	tree.mesh = copy.mesh
	var mats: Array = copy.mats
	for si in mats.size():
		tree.set_surface_override_material(si, mats[si])
