class_name BuildWarm
extends RefCounted

































const FRAMES: = 4
const BEHIND_M: = 40.0

static var enabled: = not UserArgs.args.has("--nobuildwarm")


static var sliced_on: = not UserArgs.args.has("--oldwarmframe")

static var covered: = false
static var _holder: Node3D = null

static var last_count: = 0



static func warm(g: Node) -> void :
	var holder: = _begin(g)
	if holder == null:
		return
	var t0: = Time.get_ticks_usec()
	var made: = 0
	for step: Callable in _steps(g, holder):
		made += int(step.call())
	_finish(g, holder, made, t0)








static func warm_sliced(g: Node) -> void :
	var holder: = _begin(g)
	if holder == null:
		return
	var t0: = Time.get_ticks_usec()
	var made: = 0
	for step: Callable in _steps(g, holder):
		made += int(step.call())
		await CampaignBuild.point(&"buildwarm_item")
		if not is_instance_valid(holder):
			return
	_finish(g, holder, made, t0)



static func _begin(g: Node) -> Node3D:
	last_count = 0
	if not enabled or g == null or not g.is_inside_tree():
		return null
	var net = g.get("supply")
	if net == null:
		return null
	var pivot: Node3D = g.get("_cam_pivot")
	var cam: Camera3D = g.get_viewport().get_camera_3d()
	var holder: = Node3D.new()
	holder.name = "BuildWarm"
	holder.process_mode = Node.PROCESS_MODE_DISABLED


	var parent: Node = pivot if pivot != null else g
	parent.add_child(holder)
	if covered and pivot != null:
		holder.global_position = pivot.global_position
	elif pivot != null and cam != null:
		holder.global_position = pivot.global_position - cam.global_transform.basis.z * BEHIND_M
	else:
		holder.global_position = Vector3(0.0, - BEHIND_M, 0.0)
	_holder = holder
	return holder



static func _steps(g: Node, holder: Node3D) -> Array[Callable]:
	var net = g.get("supply")
	var cfg = g.get("cfg")
	var teams: int = int(cfg.teams) if cfg != null else 2
	var out: Array[Callable] = []
	for t in teams:
		out.append( func() -> int:
			var fob: = Fob.new()
			fob.name = "WarmBase%d" % t
			fob.game = g
			fob.net = net
			fob.team = t
			holder.add_child(fob)
			fob._build_site()
			fob._build_structure()
			return 1)
		for kind: int in [Facility.Kind.BARRACKS, Facility.Kind.FACTORY, 
				Facility.Kind.RESEARCH, Facility.Kind.MEDIC_TENT]:
			out.append( func() -> int:
				var f: = Facility.new()
				f.name = "Warm%s%d" % [String(Facility.KIND_NAME[kind]).replace(" ", ""), t]
				f.game = g
				f.net = net
				f.team = t
				f.kind = kind
				holder.add_child(f)
				f._build_site()
				f._build_structure()
				f._begin_growth()
				return 1)
	out.append( func() -> int:
		var made: = 0




		var st: = Stretcher.new()
		st.name = "WarmStretcher"
		holder.add_child(st)
		made += 1







		var trench = g.get("trench")
		if trench != null:
			var mat = trench.get("_mat")
			if mat is Material:
				holder.add_child(_twin(mat, true, (trench.get("_work_mesh") as GeometryInstance3D)))
				made += 1
			var fp = trench.get("_footprint")
			if fp is GeometryInstance3D and (fp as GeometryInstance3D).material_override != null:
				holder.add_child(_twin((fp as GeometryInstance3D).material_override, false, fp))
				made += 1

		if Outpost.on:
			var wf: Fob = null
			for c in holder.get_children():
				if c is Fob:
					wf = c
			if wf != null:

				if OutpostRunners.on:
					CarryTake.ready()
				made += Outpost.warm_into(holder, HescoFob.style_of(wf))
		return made)
	return out



static func _finish(g: Node, holder: Node3D, made: int, t0: int) -> void :
	last_count = made
	if bool(g.get("_log")):
		print("[buildwarm] %d buildings warmed in %.1f ms (%s, freed after %d frames)" % [
			made, float(Time.get_ticks_usec() - t0) * 0.001, 
			"under the loading card" if covered else "under the ground", FRAMES])
	g.get_tree().process_frame.connect(
		Callable(BuildWarm, "_count_down").bind(holder, FRAMES), CONNECT_ONE_SHOT)




static func _twin(mat: Material, normals: bool, like: GeometryInstance3D) -> MeshInstance3D:
	var v: = PackedVector3Array([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), 
		Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1)])
	var cl: = PackedColorArray()
	cl.resize(v.size())
	cl.fill(Color(0.8, 0.7, 0.3))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	if normals:
		var n: = PackedVector3Array()
		n.resize(v.size())
		n.fill(Vector3.UP)
		arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.name = "WarmTrenchWorks" if normals else "WarmFootprint"
	mi.mesh = am
	mi.material_override = mat
	if like != null:
		mi.cast_shadow = like.cast_shadow
	return mi




static func settle(g: Node) -> void :
	for i in FRAMES + 2:
		if _holder == null or not is_instance_valid(_holder) or _holder.is_queued_for_deletion():
			return
		await g.get_tree().process_frame



static func _count_down(holder: Node3D, left: int) -> void :
	if not is_instance_valid(holder):
		return
	if left <= 1 or not holder.is_inside_tree():
		holder.queue_free()
		return
	holder.get_tree().process_frame.connect(
		Callable(BuildWarm, "_count_down").bind(holder, left - 1), CONNECT_ONE_SHOT)
