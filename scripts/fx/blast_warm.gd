class_name BlastWarm
extends RefCounted





































static var debris_on: bool = not SpeedSwitch.old("debriswarm")

static var kept: Array[Material] = []

static var enabled: bool = not SpeedSwitch.old("blastwarm")
const UNDER_M: = 3.0

const FRAMES: = 6



class Count:
	extends RefCounted
	var h: Node3D = null
	var tree: SceneTree = null
	var left: = 0

	var after: Array[Callable] = []

	func tick() -> void :
		left -= 1
		if left > 0 and is_instance_valid(h):
			return
		if tree != null and tree.process_frame.is_connected(tick):
			tree.process_frame.disconnect(tick)
		for c in after:
			if c.is_valid():
				c.call()
		after.clear()
		if is_instance_valid(h):
			h.queue_free()
const RUBBLE_SCANS: = preload("res://scripts/world/rubble_scans.gd")
const VHOUSE: = preload("res://scripts/world/village_house.gd")

static var last_count: = 0


static func warm(g: Node) -> void :
	_warm(g, false)






static func warm_sliced(g: Node) -> void :
	await _warm(g, true)


const DEBRIS_GROUP: = 3


static func _warm(g: Node, sliced: bool) -> void :
	last_count = 0
	if not enabled or g == null or not g.is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var arena = g.get("arena")
	if arena == null:
		return
	var pivot: Node3D = g.get("_cam_pivot")
	var holder: = Node3D.new()
	holder.name = "BlastWarm"
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	var parent: Node = pivot if pivot != null else g
	parent.add_child(holder)
	holder.global_position = (pivot.global_position if pivot != null else Vector3.ZERO) - Vector3(0.0, UNDER_M, 0.0)
	var made: = 0

	var bd: = BlockDebris.new()
	holder.add_child(bd)
	if bd.get_child_count() > 0:
		var page: = bd.get_child(0) as MultiMeshInstance3D
		if page != null and page.multimesh != null and page.multimesh.instance_count > 0:
			page.multimesh.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * 0.2), Vector3.ZERO))
			page.multimesh.visible_instance_count = 1
			page.custom_aabb = AABB(Vector3(-3.0, -3.0, -3.0), Vector3(6.0, 6.0, 6.0))
			page.visible = true
			made += 1
	kept.clear()


	for shards: bool in [false, true]:
		var mat: = StandardMaterial3D.new()
		mat.albedo_color = Color(0.5, 0.48, 0.45)
		mat.roughness = 0.9
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		if shards:
			var sm: ArrayMesh = CollapseFX._fracture_shard_mesh()
			if sm == null or sm.get_surface_count() == 0:
				continue
			sm = sm.duplicate() as ArrayMesh
			sm.surface_set_material(0, mat)
			mm.mesh = sm
		else:
			var box: = BoxMesh.new()
			box.size = Vector3.ONE * 0.2
			box.material = mat
			mm.mesh = box
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * 0.2), Vector3(0.6 if shards else -0.6, 0.0, 0.0)))
		var mmi: = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mmi)
		made += 1

	if HouseRubble.on():
		var e: = HouseRubble.Emit.new()
		e.face(Vector3(-0.2, 0.0, -0.2), Vector3(0.2, 0.0, -0.2), Vector3(0.2, 0.0, 0.2), Vector3(-0.2, 0.0, 0.2), 
			Vector3(0.0, -1.0, 0.0), 0, 1, Color(0.5, 0.5, 0.5))
		var rm: ArrayMesh = e.commit(RUBBLE_SCANS.heap_material(int(arena.get("style"))))
		if rm != null:
			var rmi: = MeshInstance3D.new()
			rmi.mesh = rm
			rmi.position = Vector3(0.0, 0.0, 0.8)
			holder.add_child(rmi)
			made += 1

	var pm: = ShaderMaterial.new()
	pm.shader = VHOUSE.VH_PLASTER_SHADER
	var pb: = BoxMesh.new()
	pb.size = Vector3.ONE * 0.2
	var pmi: = MeshInstance3D.new()
	pmi.mesh = pb
	pmi.material_override = pm
	pmi.position = Vector3(0.0, 0.0, -0.8)
	holder.add_child(pmi)
	made += 1
	var c: = Count.new()
	if debris_on:
		made += await _debris(g, arena, holder, sliced)
		if not is_instance_valid(holder):
			return
		if sliced:
			await FightWarm.drain(g.get_tree())
			if not is_instance_valid(holder):
				return
		var props = arena.get("growth")
		if props != null and is_instance_valid(props) and props.has_method(&"warm_felling"):
			made += int(props.warm_felling(holder))
			c.after.append(Callable(props, &"unwarm_felling"))

		var puff: = VillagePark.puff_node(0.3)
		holder.add_child(puff)
		puff.emitting = true
		made += 1

		if sliced:
			await FightWarm.drain(g.get_tree())
			if not is_instance_valid(holder):
				return
	last_count = made

	c.h = holder
	c.tree = g.get_tree()
	c.left = FRAMES
	holder.set_meta(&"count", c)
	c.tree.process_frame.connect(c.tick)
	if bool(g.get("_log")):
		print("[blastwarm] %d of the first destruction's draws made under the ground at the focus" % made)





static func _debris(g: Node, arena: Node, holder: Node3D, sliced: = false) -> int:
	var cfg = g.get("cfg")
	var style: int = int(cfg.style) if cfg != null else int(arena.get("style"))
	var mats: Array[Material] = []
	var seen: = {}
	var add: = func(m: Material) -> void :
		if m != null and not seen.has(m.get_instance_id()):
			seen[m.get_instance_id()] = true
			mats.append(m)

	add.call(BuildingGen.rubble_material(style))
	for b in arena.get("buildings"):
		if b != null and is_instance_valid(b):
			add.call(BuildingGen.roof_mat_for(style, b))

	add.call(Game._part_steel())
	for team in 2:
		add.call(Game._part_paint(team, false))
		add.call(Game._part_paint(team, true))
	var made: = 0
	var k: = 0
	var done: = 0
	for m: Material in mats:
		if sliced and done > 0 and done % DEBRIS_GROUP == 0:
			await FightWarm.drain(g.get_tree())
			if not is_instance_valid(holder):
				return made
		done += 1
		for faded: bool in [false, true]:
			var mat: Material = m
			if faded:
				if not (m is BaseMaterial3D):
					continue
				mat = m.duplicate() as Material
				(mat as BaseMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				kept.append(mat)
			var units: Array[Mesh] = []
			var box: = BoxMesh.new()
			box.size = Vector3.ONE
			box.material = mat
			units.append(box)
			var sm: ArrayMesh = CollapseFX._fracture_shard_mesh()
			if sm != null and sm.get_surface_count() > 0:
				sm = sm.duplicate() as ArrayMesh
				sm.surface_set_material(0, mat)
				units.append(sm)
			if m == Game._part_steel():
				var wheel: = Game._wheel_mesh().duplicate() as CylinderMesh
				wheel.material = mat
				units.append(wheel)
			for unit: Mesh in units:
				var mm: = MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = unit
				mm.instance_count = 1
				mm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * 0.2), 
					Vector3(float(k % 6) * 0.3 - 0.75, -0.4, float(k / 6) * 0.3 - 1.2)))
				var mmi: = MultiMeshInstance3D.new()
				mmi.multimesh = mm
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
				holder.add_child(mmi)
				made += 1
				k += 1
	return made
