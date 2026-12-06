class_name MedicTentVisual
extends RefCounted
















const MODEL = preload("res://Assets/Buildings/MedicTent/medic_tent.glb")




const TENT_R: = 2.05
const TENT_HALF: = 3.55
const AWN_W: = 3.1
const AWN_D: = 2.3
const MAST: = Vector2(2.75, 1.3)



const STAGES: = {
	"Footings": [0.0, 0.12, "low"], "Mats": [0.07, 0.2, "low"], 
	"Rib0": [0.12, 0.32, "upper"], "Rib1": [0.17, 0.37, "upper"], 
	"Rib2": [0.22, 0.42, "upper"], "Rib3": [0.27, 0.47, "upper"], 
	"Portals": [0.3, 0.48, "mid"], "Tent0": [0.42, 0.74, "roof"], 
	"AwningFrame": [0.5, 0.66, "mid"], "Rigging": [0.62, 0.8, "upper"], 
	"Awning": [0.7, 0.88, "roof"], "Stores": [0.8, 0.92, "low"], 
	"Mast": [0.86, 0.97, "roof"], "Lights": [0.95, 1.0, "roof"], 
	"Finishing": [0.96, 1.0, "roof"], 
}

var parts: Array[Dictionary] = []
var material: ShaderMaterial
var _last_progress: = -1.0


func _init(f: Node3D) -> void :
	material = ShaderMaterial.new()
	material.shader = preload("res://shaders/factory_finish.gdshader")
	material.set_shader_parameter("team_color", 
		Color(0.045, 0.19, 0.58) if f.team == 0 else Color(0.52, 0.055, 0.025))
	var imported: = MODEL.instantiate() as Node3D
	for child in imported.get_children():
		var mesh: = child as MeshInstance3D
		if mesh == null:
			continue
		var key: = String(mesh.name)
		if not STAGES.has(key):
			push_error("Unmapped medic tent module: " + key)
			continue
		mesh.owner = null
		imported.remove_child(mesh)
		f._band_node(STAGES[key][2]).add_child(mesh)
		mesh.material_override = material
		if key == "Tent0" or key == "Awning":
			mesh.material_override = _canvas(key)
			mesh.custom_aabb = mesh.get_aabb().grow(0.3)
		parts.append({"node": mesh, "rest": mesh.transform, "key": key})
	imported.free()
	f._flag_at(Vector3(MAST.x, 4.63, MAST.y), - PI * 0.5, 1.2, 0.76)
	var flag: = f._structure.find_child("Flag", true, false) as MeshInstance3D
	if flag != null:
		var flag_mat: = flag.material_override.duplicate() as ShaderMaterial
		flag_mat.set_shader_parameter("star_insignia", true)
		flag_mat.set_shader_parameter("team_col", material.get_shader_parameter("team_color"))
		flag.material_override = flag_mat



func _canvas(key: String) -> ShaderMaterial:
	var canvas: = StructureMat.tent_canvas("olive")
	canvas.set_shader_parameter("medic_cross", true)
	if key == "Tent0":
		canvas.set_shader_parameter("pin_door", true)
		canvas.set_shader_parameter("doorway_center_x", 0.0)
		canvas.set_shader_parameter("door_z", TENT_HALF - 0.05)

		canvas.set_shader_parameter("panel_metres", TENT_HALF * 2.0 / 3.0)
		canvas.set_shader_parameter("wind_amp", 0.11)





		canvas.set_shader_parameter("cross_uv", Vector2(PI * 0.5 * TENT_R, 1.0 - TENT_HALF))
		canvas.set_shader_parameter("cross_end_z", - TENT_HALF)
		canvas.set_shader_parameter("cross_end_at", Vector2(0.0, 1.55))
		canvas.set_shader_parameter("cross_field", 1.0)
		canvas.set_shader_parameter("cross_arm", 0.21)
		canvas.set_shader_parameter("cross_len", 0.78)
	else:
		canvas.set_shader_parameter("panel_metres", 1.12)
		canvas.set_shader_parameter("wind_amp", 0.15)
		canvas.set_shader_parameter("albedo", Color(0.57, 0.46, 0.29))
		canvas.set_shader_parameter("albedo_2", Color(0.48, 0.38, 0.23))

		canvas.set_shader_parameter("cross_uv", Vector2(AWN_W * 0.5, 
			1.0 - (TENT_HALF + 0.05 + (AWN_D - 0.05) * 0.5)))
		canvas.set_shader_parameter("cross_field", 0.78)
		canvas.set_shader_parameter("cross_arm", 0.16)
		canvas.set_shader_parameter("cross_len", 0.6)
	return canvas


func finish_setup(f: Node3D) -> void :
	for band: Node3D in f._bands.values():
		for child in band.get_children():
			if child is not MeshInstance3D:
				continue
			var tracked: = false
			for part in parts:
				if part.node == child:
					tracked = true
			if not tracked:
				parts.append({"node": child, "rest": child.transform, "key": "Finishing"})
	set_build_progress(1.0)


func set_build_progress(progress: float) -> void :
	var p: = clampf(progress, 0, 1)
	if is_equal_approx(p, _last_progress):
		return
	_last_progress = p
	for part in parts:
		if not is_instance_valid(part.node):
			continue
		var node: Node3D = part.node
		var stage: Array = STAGES[part.key]
		var t: = clampf((p - float(stage[0])) / (float(stage[1]) - float(stage[0])), 0, 1)
		var ease: = t * t * (3.0 - 2.0 * t)
		node.transform = part.rest
		node.visible = t > 0
		if t >= 1:
			continue
		if part.key == "Finishing":
			node.position.y -= (1.0 - ease) * 1.4
		else:
			node.scale.y = maxf(0.001, ease)
	material.set_shader_parameter("commissioning", smoothstep(0.95, 1.0, p))
