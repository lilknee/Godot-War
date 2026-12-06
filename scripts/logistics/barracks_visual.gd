extends RefCounted

const MODEL = preload("res://Assets/Buildings/Barracks/barracks.glb")
const STAGES: = {
	"Footings": [0.0, 0.12, "low"], "Mats": [0.07, 0.2, "low"], 
	"Rib0": [0.12, 0.3, "upper"], "Rib1": [0.16, 0.34, "upper"], 
	"Rib2": [0.2, 0.38, "upper"], "Rib3": [0.24, 0.42, "upper"], 
	"Rib4": [0.28, 0.46, "upper"], "Portals": [0.27, 0.46, "mid"], 
	"CanopyFrame": [0.32, 0.5, "mid"], "Tent0": [0.43, 0.71, "roof"], 
	"Tent1": [0.49, 0.77, "roof"], "Rigging": [0.62, 0.8, "upper"], 
	"Canopy": [0.72, 0.88, "roof"], "Stores": [0.8, 0.92, "low"], 
	"Mast": [0.86, 0.97, "roof"], "Lights": [0.95, 1.0, "roof"], 
	"Finishing": [0.96, 1.0, "roof"]
}
var parts: Array[Dictionary] = []
var material: ShaderMaterial
var _last_progress: = -1.0

func _init(f: Node3D) -> void :
	material = ShaderMaterial.new()
	material.shader = preload("res://shaders/factory_finish.gdshader")
	material.set_shader_parameter("team_color", Color(0.045, 0.19, 0.58) if f.team == 0 else Color(0.52, 0.055, 0.025))
	var imported: = MODEL.instantiate() as Node3D
	for child in imported.get_children():
		var mesh: = child as MeshInstance3D
		if mesh == null:
			continue
		var key: = String(mesh.name)
		if not STAGES.has(key):
			push_error("Unmapped barracks module: " + key)
			continue
		mesh.owner = null
		imported.remove_child(mesh)
		f._band_node(STAGES[key][2]).add_child(mesh)
		mesh.material_override = material
		if key.begins_with("Tent") or key == "Canopy":
			var canvas: = StructureMat.tent_canvas("olive")
			canvas.set_shader_parameter("pin_door", key.begins_with("Tent"))
			canvas.set_shader_parameter("doorway_center_x", -3.2 if key == "Tent0" else 3.2)
			canvas.set_shader_parameter("panel_metres", 2.35 if key != "Canopy" else 2.175)
			canvas.set_shader_parameter("wind_amp", 0.12 if key != "Canopy" else 0.16)
			if key == "Canopy":
				canvas.set_shader_parameter("albedo", Color(0.57, 0.46, 0.29))
				canvas.set_shader_parameter("albedo_2", Color(0.48, 0.38, 0.23))
			mesh.material_override = canvas
			mesh.custom_aabb = mesh.get_aabb().grow(0.3)
		parts.append({"node": mesh, "rest": mesh.transform, "key": key})
	imported.free()
	f._flag_at(Vector3(5.73, 5.53, 2.1), - PI * 0.5, 1.35, 0.86)
	var flag: = f._structure.find_child("Flag", true, false) as MeshInstance3D
	var flag_mat: = flag.material_override.duplicate() as ShaderMaterial
	flag_mat.set_shader_parameter("star_insignia", true)
	flag_mat.set_shader_parameter("team_col", material.get_shader_parameter("team_color"))
	flag.material_override = flag_mat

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
