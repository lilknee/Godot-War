class_name BloodWarm
extends RefCounted




























const FRAMES: = 4
const BEHIND_M: = 40.0

const RIGS_MAX: = 16

static var enabled: = not UserArgs.args.has("--nobloodwarm")









static var old_twin: bool = UserArgs.args.has("--oldbloodtwin")

static var made: = 0
static var mist_warmed: = false

static var splat_warmed: = false
static var _splat_game: Node = null
static var _keys: = {}
static var _holder: Node3D = null
static var _mist: Node = null
static var _log: = false



static func reset() -> void :
	_keys.clear()
	made = 0
	mist_warmed = false
	splat_warmed = false
	_rush = false




static func seen(g: Node, s: Node) -> void :
	if not enabled or not (g is Game) or not g.is_inside_tree() or s == null:
		return
	if not Blood.showing():
		return
	_log = bool(g.get("_log"))
	if not mist_warmed and Blood.BLOOD_MIST.enabled:
		mist_warmed = true
		var m = Blood.BLOOD_MIST.of(g)
		if m != null:
			var h: = _holder_for(g)
			_mist = m
			m.warm_speck(h.global_position)
	if not splat_warmed and Blood.BLOOD_SPLAT.on:
		splat_warmed = true
		_splat_game = g
		Blood.BLOOD_SPLAT.warm(g, _holder_for(g).global_position)
		Blood.BLOOD_FLOORS.warm(g, _holder_for(g).global_position)
	if not Blood.bodies():
		return
	if copies_at_setup:
		_copies_for(g, s)
	if made >= RIGS_MAX:
		return
	var key: = _key(s)
	if key == "" or _keys.has(key):
		return
	_keys[key] = true
	var skel: Skeleton3D = s.skeleton()
	if skel == null:
		return
	var t0: = Time.get_ticks_usec()
	var built0: int = BloodBody.built_us


	var twin: Skeleton3D = (skel.duplicate(0) as Skeleton3D) if old_twin else _plain_twin(skel)
	if twin == null:
		return
	twin.name = "WarmWound%d" % made
	var swapped: = 0
	for n in twin.find_children("*", "MeshInstance3D", true, false):
		var mi: = n as MeshInstance3D
		if mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var vm: = BloodBody.variant_mesh(mi.mesh)
		if vm == null:
			continue
		var mats: Array = []
		for i in mi.mesh.get_surface_count():
			mats.append(mi.get_surface_override_material(i))
		mi.mesh = vm
		for i in vm.get_surface_count():
			var m: Material = mats[i] if i < mats.size() and mats[i] != null\
			else vm.surface_get_material(i)
			var bm: = BloodBody.variant_material(m)
			mi.set_surface_override_material(i, bm if bm != null else m)
		swapped += 1
	if swapped == 0:
		twin.free()
		return
	var h: = _holder_for(g)
	h.add_child(twin)
	twin.transform = Transform3D(skel.transform.basis, Vector3.ZERO)
	made += 1
	if _log:
		print("[bloodwarm] rig %d warmed (%d meshes) in %.1f ms, %.1f of it building its copies (%s)" % [
			made, swapped, float(Time.get_ticks_usec() - t0) * 0.001, 
			float(BloodBody.built_us - built0) * 0.001, 
			"under the loading card" if BuildWarm.covered else "under the ground"])






static func _plain_twin(skel: Skeleton3D) -> Skeleton3D:
	var twin: = Skeleton3D.new()
	var n: = skel.get_bone_count()
	for b in n:
		twin.add_bone(skel.get_bone_name(b))
	for b in n:
		twin.set_bone_parent(b, skel.get_bone_parent(b))
		twin.set_bone_rest(b, skel.get_bone_rest(b))
		twin.set_bone_pose_position(b, skel.get_bone_pose_position(b))
		twin.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b))
		twin.set_bone_pose_scale(b, skel.get_bone_pose_scale(b))
	twin.motion_scale = skel.motion_scale
	var to_skel: = skel.global_transform.affine_inverse() if skel.is_inside_tree() else Transform3D.IDENTITY
	for c in skel.find_children("*", "MeshInstance3D", true, false):
		var src: = c as MeshInstance3D
		if src.skin == null or src.mesh == null:
			continue
		var mi: = MeshInstance3D.new()
		mi.name = src.name
		mi.mesh = src.mesh
		mi.skin = src.skin
		mi.material_override = src.material_override
		mi.material_overlay = src.material_overlay
		for i in src.get_surface_override_material_count():
			mi.set_surface_override_material(i, src.get_surface_override_material(i))
		mi.cast_shadow = src.cast_shadow
		mi.layers = src.layers
		mi.custom_aabb = src.custom_aabb
		mi.transform = to_skel * src.global_transform if src.is_inside_tree() else src.transform
		mi.skeleton = NodePath("..")
		twin.add_child(mi)
	return twin






















static var copies_at_setup: = not UserArgs.args.has("--oldbloodcopies") and OS.get_environment("DEFILADE_PLAIN").strip_edges() != "1"

static var copies_made: = 0

static var _ahead: Array = []
static var _ahead_later: Array = []
static var _ahead_ids: = {}

static var _rush: = false

const RUSH_MS: = 5000
const RUSH_SLICE_MS: = 40

static var rush_ms: = 0
static var rush_made: = 0



static func ahead(m: Mesh, later: = false) -> void :
	if not copies_at_setup or m == null or not (m is ArrayMesh) or not Blood.showing() or not Blood.bodies():
		return
	var id: = m.get_instance_id()
	if BloodBody.copied(m):
		return
	if _ahead_ids.has(id):

		if not later and bool(_ahead_ids[id]):
			_ahead_later.erase(m)
			_ahead.append(m)
			_ahead_ids[id] = false
		return
	_ahead_ids[id] = later
	(_ahead_later if later else _ahead).append(m)



static func owed() -> int:
	return _ahead.size() + _ahead_later.size()




static func pump_ahead(spent: bool, later_ok: = true) -> bool:
	if spent or (_ahead.is_empty() and ( not later_ok or _ahead_later.is_empty())):
		return false
	return _make_next(later_ok)


static func _make_next(later_ok: = true) -> bool:
	while true:
		var from: Array = _ahead
		if from.is_empty():
			if not later_ok or _ahead_later.is_empty():
				return false
			from = _ahead_later
		var m: Mesh = from.pop_front()
		_ahead_ids.erase(m.get_instance_id())
		if BloodBody.copied(m):
			continue
		var had: int = BloodBody.built
		BloodBody.variant_mesh(m)
		copies_made += BloodBody.built - had
		return true
	return false



static func _copies_for(g: Node, s: Node) -> void :
	var skin = s.get("_skin")
	if skin == null:
		return
	var skel: Skeleton3D = s.skeleton()
	for gi in skin:
		if not is_instance_valid(gi):
			continue
		var mi: = gi as MeshInstance3D

		if mi == null or mi.skin == null or not (mi.mesh is ArrayMesh) or mi.get_node_or_null(mi.skeleton) != skel:
			continue
		ahead(mi.mesh)
	if s is Soldier:

		HelmetOff.foresee(s as Soldier)

		var ladder = s.get("_ladder")
		if ladder is Array:
			for grade in ladder:
				if grade is ArrayMesh:
					ahead(grade, true)
					HelmetOff.foresee(s as Soldier, grade)


	if BuildWarm.covered and not bool(g.get("_menu_backdrop")):
		_rush = true





static func finish(g: Node) -> void :
	var t0: = Time.get_ticks_msec()
	var made0: = copies_made
	while g.is_inside_tree() and Time.get_ticks_msec() - t0 < RUSH_MS:
		var ts: = Time.get_ticks_msec()
		var busy: = HelmetOff.rush(RUSH_SLICE_MS)
		while Time.get_ticks_msec() - ts < RUSH_SLICE_MS and _make_next():
			pass
		if not busy and owed() == 0:
			break
		await g.get_tree().process_frame
	rush_ms = Time.get_ticks_msec() - t0
	rush_made = copies_made - made0
	if _log:
		print("[bloodwarm] under the card: %d copies made ahead in %d ms, %d still owed" % [rush_made, rush_ms, owed()])




static func _key(s: Node) -> String:
	var skin = s.get("_skin")
	if skin == null:
		return ""
	var parts: = PackedStringArray()
	for gi in skin:
		if not is_instance_valid(gi):
			continue
		var mi: = gi as MeshInstance3D
		if mi == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var kinds: = ""
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.get_surface_override_material(i)
			if m == null:
				m = mi.mesh.surface_get_material(i)
			var v: = BloodBody.variant_material(m)
			kinds += "-" if v == null else (str((v as ShaderMaterial).shader.get_instance_id())
				if v is ShaderMaterial and (v as ShaderMaterial).shader != null else "?")
			kinds += ","
		parts.append("%d:%s" % [mi.mesh.get_instance_id(), kinds])
	return "|".join(parts)




static func _holder_for(g: Node) -> Node3D:
	if _holder != null and is_instance_valid(_holder) and not _holder.is_queued_for_deletion():
		return _holder
	var pivot: Node3D = g.get("_cam_pivot")
	var cam: Camera3D = g.get_viewport().get_camera_3d()
	var h: = Node3D.new()
	h.name = "BloodWarm"
	h.process_mode = Node.PROCESS_MODE_DISABLED
	var parent: Node = pivot if pivot != null else g
	parent.add_child(h)
	if BuildWarm.covered and pivot != null:
		h.global_position = pivot.global_position
	elif pivot != null and cam != null:
		h.global_position = pivot.global_position - cam.global_transform.basis.z * BEHIND_M
	else:
		h.global_position = Vector3(0.0, - BEHIND_M, 0.0)
	_holder = h
	g.get_tree().process_frame.connect(
		Callable(BloodWarm, "_count_down").bind(h, FRAMES), CONNECT_ONE_SHOT)
	return h




static func _count_down(h: Node3D, left: int) -> void :
	if not is_instance_valid(h):
		return
	var m = _mist
	if left <= 1 or not h.is_inside_tree():
		if m != null and is_instance_valid(m):
			m.warm_end()
		_mist = null
		if _splat_game != null and is_instance_valid(_splat_game):
			Blood.BLOOD_SPLAT.warm_end(_splat_game)
			Blood.BLOOD_FLOORS.warm_end(_splat_game)
		_splat_game = null
		h.queue_free()
		return
	if m != null and is_instance_valid(m):
		m.warm_speck(h.global_position)
	h.get_tree().process_frame.connect(
		Callable(BloodWarm, "_count_down").bind(h, left - 1), CONNECT_ONE_SHOT)




static func settle(g: Node) -> void :
	for i in FRAMES + 2:
		if _holder == null or not is_instance_valid(_holder) or _holder.is_queued_for_deletion():
			break
		await g.get_tree().process_frame

	if _rush:
		_rush = false
		await finish(g)
