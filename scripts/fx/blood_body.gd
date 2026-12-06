class_name BloodBody
extends RefCounted




































const SLOTS: = 5
const WA_PARAMS: Array[StringName] = [&"blood_w0a", &"blood_w1a", &"blood_w2a", 
	&"blood_w3a", &"blood_w4a"]
const WB_PARAMS: Array[StringName] = [&"blood_w0b", &"blood_w1b", &"blood_w2b", 
	&"blood_w3b", &"blood_w4b"]
const P_POOL: = &"blood_pool"
const P_LIE: = &"blood_lie"



const LIMBS: = [
	["Hips", "Spine", 0.15], ["Spine", "Chest", 0.15], ["Chest", "UpperChest", 0.155], 
	["UpperChest", "Neck", 0.15], ["Neck", "Head", 0.06], ["Head", "", 0.105], 
	["LeftUpperArm", "LeftLowerArm", 0.058], ["LeftLowerArm", "LeftHand", 0.046], 
	["RightUpperArm", "RightLowerArm", 0.058], ["RightLowerArm", "RightHand", 0.046], 
	["LeftUpperLeg", "LeftLowerLeg", 0.085], ["LeftLowerLeg", "LeftFoot", 0.062], 
	["RightUpperLeg", "RightLowerLeg", 0.085], ["RightLowerLeg", "RightFoot", 0.062], 
]

const CH: = Mesh.ARRAY_CUSTOM1
const CH_BIT: = Mesh.ARRAY_FORMAT_CUSTOM1
const CH_SHIFT: = Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
const SOLDIER_BLOOD: = preload("res://shaders/soldier_blood.gdshader")
const CAMO: = preload("res://shaders/soldier_camo.gdshader")
const CAMO_BLOOD: = preload("res://shaders/soldier_camo_blood.gdshader")

const CAMO_SHARED: = preload("res://shaders/soldier_camo_shared.gdshader")
const CAMO_BLOOD_SHARED: = preload("res://shaders/soldier_camo_blood_shared.gdshader")

static var _variant_meshes: = {}
static var _variant_mats: = {}

static var built_us: = 0
static var built: = 0

static var log_built: bool = UserArgs.args.has("--bloodcopylog")

var man: Soldier
var drawn: = false
var _skel: Skeleton3D = null
var _mis: Array[MeshInstance3D] = []
var _orig_mesh: Array[Mesh] = []
var _orig_mats: Array[Array] = []
var _bind_of: Array[Dictionary] = []
var _upm: = PackedFloat32Array()
var _limbs: Array = []
var _collected: = false
var _slots: Array = []
var _slot_next: = 0
var _pending: Array = []
var _waiting: = false
var _pool4: = Vector4.ZERO
var _lie: = Vector4.ZERO

var wounds: = 0


var pool: = -1
var pool_at: = Vector3.INF
var pool_open: = false
var still_ms: = -1
var next_ms: = 0
var trail: = -1
var trail_kind: = -1
var trail_a: = Vector3.INF
var trail_b: = Vector3.INF
var trail_dir: = Vector2.ZERO
var moved_acc: = 0.0
var moved_from: = Vector3.INF

var smeared_m: = 0.0



var smear_s: = 0.0
var trail_amt: = 1.0
var moved_tick: = -1
var smear_seed: = -1.0



var bleed: = -1.0
var hits: = 0
var parts: = 0
var pool_off: = 0.0
var drip_until: = 0.0
var drip_from: = 0.0
var spat_t: = -100.0
var spat_at: = Vector3.INF

var splat_t: = -100.0


func _init(s: Soldier) -> void :
	man = s
	_slots.resize(SLOTS)
	for i in SLOTS:
		_slots[i] = []






func wound(at: Vector3, dir: Vector3, dmg: float, t0: float) -> void :
	if not _collect():
		return
	if _pending.size() >= 4:
		_pending.pop_front()
	_pending.append([at, dir.normalized() if dir.length_squared() > 1e-08 else Vector3.FORWARD, 
		dmg, t0])
	if not _waiting and is_instance_valid(_skel):
		_waiting = true

		if is_instance_valid(man):
			man.pose_watchers += 1
		_skel.skeleton_updated.connect(_on_skeleton_updated, CONNECT_ONE_SHOT)


func _on_skeleton_updated() -> void :
	_waiting = false
	if is_instance_valid(man):
		man.pose_watchers = maxi(0, man.pose_watchers - 1)
	if not is_instance_valid(man) or not is_instance_valid(_skel) or _mis.is_empty():
		return
	if not Blood.showing():
		_pending.clear()
		return
	for h: Array in _pending:
		_resolve(h)
	_pending.clear()
	if draw_on():
		push()




func resolve_now() -> void :
	if _pending.is_empty() or not is_instance_valid(_skel):
		return
	for h: Array in _pending:
		_resolve(h)
	_pending.clear()
	if draw_on():
		push()


func _resolve(h: Array) -> void :
	var at: Vector3 = h[0]
	var dir: Vector3 = h[1]
	var t0: float = h[3]
	if not is_instance_valid(_mis[0]):
		return
	var frame: Transform3D = _mis[0].global_transform
	var inv: = frame.affine_inverse()
	var sw: = frame.basis.get_scale().x
	if sw <= 1e-06:
		return
	var p: = inv * at
	var d: = (inv.basis * dir).normalized()
	var best: = -1
	var best_s: = INF
	var ba: = Vector3.ZERO
	var bb: = Vector3.ZERO
	for li in _limbs.size():
		var limb: Array = _limbs[li]
		var ab: = _limb_ends(limb, sw)
		var cp: = Geometry3D.get_closest_point_to_segment(p, ab[0], ab[1])
		var sc: = p.distance_to(cp) - float(limb[2]) / sw
		if sc < best_s:
			best_s = sc
			best = li
			ba = ab[0]
			bb = ab[1]
	if best < 0:
		return
	var bone: int = _limbs[best][0]
	var r: float = float(_limbs[best][2]) / sw



	var n: = 40
	var span: = 1.4 / sw
	var o: = p - d * (span * 0.5)
	var step: = span / float(n)
	var tin: = -1
	var tout: = -1
	for i in n + 1:
		var q: = o + d * (step * float(i))
		if q.distance_to(Geometry3D.get_closest_point_to_segment(q, ba, bb)) <= r:
			if tin < 0:
				tin = i
			tout = i
	var entry: Vector3
	var exit: = Vector3.INF
	if tin >= 0:
		entry = o + d * (step * float(tin))
		if tout > tin + 1:
			exit = o + d * (step * float(tout))
	else:

		var cp: = Geometry3D.get_closest_point_to_segment(p, ba, bb)
		var off: = p - cp
		entry = cp + (off.normalized() if off.length_squared() > 1e-10 else Vector3.UP) * r


	var through: = exit != Vector3.INF
	var out: = exit if through else entry + d * (0.07 / sw)
	_add(bone, entry, out, through, t0)
	wounds += 1


func _limb_ends(limb: Array, sw: float) -> Array:
	var a: = _skel.get_bone_global_pose(limb[0])
	var b: Vector3
	if int(limb[1]) >= 0:
		b = _skel.get_bone_global_pose(limb[1]).origin
	else:
		b = a.origin + a.basis.y.normalized() * (0.2 / sw)
	return [a.origin, b]




func _add(bone: int, p: Vector3, q: Vector3, through: bool, t: float) -> void :
	var pa: = PackedVector3Array()
	var pb: = PackedVector3Array()
	var frame0: Transform3D = _mis[0].global_transform
	for i in _mis.size():
		var mi: = _mis[i]
		if not is_instance_valid(mi):
			pa.append(Vector3(1000000.0, 1000000.0, 1000000.0))
			pb.append(Vector3(0.0, 0.0, 0.001))
			continue
		var b: = bone
		var bind: int = int(_bind_of[i].get(b, -1))
		if bind < 0:



			var near: = INF
			for kb: int in _bind_of[i]:
				var dd: = _skel.get_bone_global_pose(kb).origin.distance_to(p)
				if dd < near:
					near = dd
					b = kb
					bind = int(_bind_of[i][kb])
			if near * frame0.basis.get_scale().x > 0.4:
				bind = -1
		if bind < 0:
			pa.append(Vector3(1000000.0, 1000000.0, 1000000.0))
			pb.append(Vector3(0.0, 0.0, 0.001))
			continue
		var to_mi: = mi.global_transform.affine_inverse() * frame0
		var inv: = (_skel.get_bone_global_pose(b) * mi.skin.get_bind_pose(bind)).affine_inverse()
		var a: = inv * (to_mi * p)
		pa.append(a)
		pb.append(inv * (to_mi * q) - a)


	for k in SLOTS:
		var sl: Array = _slots[k]
		if sl.is_empty():
			continue
		var old: PackedVector3Array = sl[1]
		if old.size() > 0 and pa.size() > 0 and old[0].distance_to(pa[0]) * _metres(0) < 0.03:
			return
	_slots[_slot_next] = [t, pa, pb, 1.0 if through else 0.0]
	_slot_next = (_slot_next + 1) % SLOTS


func _metres(i: int) -> float:
	return 1.0 / maxf(_upm[i], 1e-09) if i < _upm.size() else 1.0



func push() -> void :
	if not drawn:
		return
	for i in _mis.size():
		var mi: = _mis[i]
		if not is_instance_valid(mi):
			continue
		for k in SLOTS:
			var sl: Array = _slots[k]
			var va: = Vector4.ZERO
			var vb: = Vector4.ZERO
			if not sl.is_empty():
				var a: Vector3 = (sl[1] as PackedVector3Array)[i]
				var b: Vector3 = (sl[2] as PackedVector3Array)[i]
				va = Vector4(a.x, a.y, a.z, float(sl[0]))
				vb = Vector4(b.x, b.y, b.z, float(sl[3]))
			mi.set_instance_shader_parameter(WA_PARAMS[k], va)
			mi.set_instance_shader_parameter(WB_PARAMS[k], vb)
		mi.set_instance_shader_parameter(P_POOL, _pool4)
		mi.set_instance_shader_parameter(P_LIE, Vector4(_lie.x, _lie.y, _upm[i], _lie.w))



func lie_in(center: Vector3, rmax: float, t0: float, soak: float) -> void :
	_pool4 = Vector4(center.x, center.z, rmax, t0)
	_lie = Vector4(center.y, soak, 0.0, 0.0)
	if draw_on():
		push()




func lie_follow(p: Vector3) -> void :
	if _pool4.w <= 0.0:
		return
	_pool4.x = p.x
	_pool4.y = p.z
	_lie.x = p.y
	push()


func lie_stop(t: float) -> void :
	if _pool4.w <= 0.0 or _lie.w > 0.0:
		return
	_lie.w = t
	push()






func draw_on() -> bool:
	if drawn:
		return true
	if not Blood.showing() or not Blood.bodies() or not _collect():
		return false
	for i in _mis.size():
		var mi: = _mis[i]
		if not is_instance_valid(mi):
			continue
		var vm: = variant_mesh(mi.mesh)
		if vm == null:
			continue
		var mats: Array = []
		for s in mi.mesh.get_surface_count():
			mats.append(mi.get_surface_override_material(s))
		_orig_mesh[i] = mi.mesh
		_orig_mats[i] = mats
		mi.mesh = vm
		for s in vm.get_surface_count():
			var m: Material = mats[s] if s < mats.size() and mats[s] != null\
			else vm.surface_get_material(s)
			var bm: = variant_material(m)
			mi.set_surface_override_material(s, bm if bm != null else m)
	drawn = true
	return true



func draw_off() -> void :
	if not drawn:
		return
	drawn = false
	for i in _mis.size():
		var mi: = _mis[i]
		if not is_instance_valid(mi) or _orig_mesh[i] == null:
			continue
		mi.mesh = _orig_mesh[i]
		var mats: Array = _orig_mats[i]
		for s in mats.size():
			mi.set_surface_override_material(s, mats[s])


func _collect() -> bool:
	if _collected:
		return not _mis.is_empty()
	_collected = true
	if not is_instance_valid(man):
		return false
	_skel = man.skeleton()
	if _skel == null:
		return false
	for g in man._skin:



		if not is_instance_valid(g):
			continue
		var mi: = g as MeshInstance3D
		if mi == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue



		if mi.get_node_or_null(mi.skeleton) != _skel:
			continue
		_mis.append(mi)
		_orig_mesh.append(null)
		_orig_mats.append([])
		var sk: = mi.skin
		var map: = {}
		for i in sk.get_bind_count():
			var nm: = sk.get_bind_name(i)
			var bone: = _skel.find_bone(nm) if nm != "" else sk.get_bind_bone(i)
			if bone >= 0:
				map[bone] = i
		_bind_of.append(map)


		var hips: = _skel.find_bone("Hips")
		var k: = 1.0
		if map.has(hips):
			k = sk.get_bind_pose(int(map[hips])).basis.get_scale().x
		var sw: = mi.global_transform.basis.get_scale().x if mi.is_inside_tree() else 1.0
		_upm.append(1.0 / maxf(k * sw, 1e-09))
	if _mis.is_empty():
		return false
	for limb: Array in LIMBS:
		var a: = _skel.find_bone(limb[0])
		var b: = _skel.find_bone(limb[1]) if String(limb[1]) != "" else -1
		if a >= 0 and (b >= 0 or String(limb[1]) == ""):
			_limbs.append([a, b, float(limb[2])])
	return not _limbs.is_empty()







static func variant_mesh(src: Mesh) -> ArrayMesh:
	if src == null or not (src is ArrayMesh):
		return null
	var key: = src.get_instance_id()
	if _variant_meshes.has(key):
		return _variant_meshes[key]
	var t0: = Time.get_ticks_usec()
	var out: = _build_variant(src as ArrayMesh)
	_variant_meshes[key] = out
	built_us += Time.get_ticks_usec() - t0
	built += 1
	if log_built:
		print("[bloodcopy] %d: %s | %s | %d surfaces | %.1f ms | frame %d" % [built, src.resource_name, src.resource_path, src.get_surface_count(), 
			float(Time.get_ticks_usec() - t0) * 0.001, Engine.get_process_frames()])
	return out



static func copied(src: Mesh) -> bool:
	return src != null and _variant_meshes.has(src.get_instance_id())


static func _build_variant(src: ArrayMesh) -> ArrayMesh:
	var surfs: Variant = src.get("_surfaces")
	if not (surfs is Array) or (surfs as Array).size() != src.get_surface_count():
		return null
	var out_s: Array = []
	for s in (surfs as Array).size():
		var d: Dictionary = ((surfs as Array)[s] as Dictionary).duplicate()
		var fmt: int = int(d.get("format", 0))
		var n: int = int(d.get("vertex_count", 0))
		if (fmt & CH_BIT) != 0 or n <= 0:
			return null
		var nf: = fmt | CH_BIT | (Mesh.ARRAY_CUSTOM_RGB_FLOAT << CH_SHIFT)
		var os: = RenderingServer.mesh_surface_get_format_attribute_stride(fmt, n)
		var ns: = RenderingServer.mesh_surface_get_format_attribute_stride(nf, n)
		for a in [Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0]:
			if RenderingServer.mesh_surface_get_format_offset(fmt, n, a)\
			!= RenderingServer.mesh_surface_get_format_offset(nf, n, a):
				return null
		var co: = RenderingServer.mesh_surface_get_format_offset(nf, n, CH)
		if ns - co < 12:
			return null
		var verts: PackedVector3Array = MeshRead.arrays(src, s)[Mesh.ARRAY_VERTEX]
		if verts.size() != n:
			return null
		var dst: = Image.create_empty(ns, n, false, Image.FORMAT_R8)
		var old: PackedByteArray = d.get("attribute_data", PackedByteArray())
		if os > 0 and old.size() == os * n:
			dst.blit_rect(Image.create_from_data(os, n, false, Image.FORMAT_R8, old), 
				Rect2i(0, 0, os, n), Vector2i.ZERO)
		dst.blit_rect(Image.create_from_data(12, n, false, Image.FORMAT_R8, verts.to_byte_array()), 
			Rect2i(0, 0, 12, n), Vector2i(co, 0))
		d["format"] = nf
		d["attribute_data"] = dst.get_data()
		out_s.append(d)
	var v: = ArrayMesh.new()
	v.set("_surfaces", out_s)
	if v.get_surface_count() != src.get_surface_count():
		return null
	v.shadow_mesh = src.shadow_mesh
	v.custom_aabb = src.custom_aabb
	v.resource_name = src.resource_name + " (blood)"
	return v





static func variant_material(m: Material) -> Material:
	if m == null:
		return null
	var key: = m.get_instance_id()
	if _variant_mats.has(key):
		return _variant_mats[key]
	var out: Material = null
	if m is StandardMaterial3D:
		var s: = m as StandardMaterial3D
		if not s.emission_enabled and s.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED\
		and s.cull_mode == BaseMaterial3D.CULL_BACK and not s.vertex_color_use_as_albedo:
			var sm: = ShaderMaterial.new()
			sm.shader = SOLDIER_BLOOD
			sm.set_shader_parameter("albedo_col", s.albedo_color)
			if s.albedo_texture != null:
				sm.set_shader_parameter("albedo_tex", s.albedo_texture)
			sm.set_shader_parameter("roughness_val", s.roughness)
			sm.set_shader_parameter("metallic_val", s.metallic)
			sm.set_shader_parameter("specular_val", s.metallic_specular)
			if s.detail_enabled and s.detail_mask != null and s.detail_albedo != null:
				sm.set_shader_parameter("use_detail", true)
				sm.set_shader_parameter("detail_mask_tex", s.detail_mask)
				sm.set_shader_parameter("detail_albedo_tex", s.detail_albedo)
			if s.normal_enabled and s.normal_texture != null:
				sm.set_shader_parameter("use_normal", true)
				sm.set_shader_parameter("normal_tex", s.normal_texture)
				sm.set_shader_parameter("normal_depth", s.normal_scale)


			var skin: = s.albedo_texture == null\
			or s.albedo_color.is_equal_approx(Soldier.SKIN_CAST)
			sm.set_shader_parameter("blood_skin", 1.0 if skin else 0.0)
			out = sm
	elif m is ShaderMaterial and (m as ShaderMaterial).shader == CAMO:
		var cm: = (m as ShaderMaterial).duplicate() as ShaderMaterial
		cm.shader = CAMO_BLOOD
		out = cm
	elif m is ShaderMaterial and (m as ShaderMaterial).shader == CAMO_SHARED:
		var cs: = (m as ShaderMaterial).duplicate() as ShaderMaterial
		cs.shader = CAMO_BLOOD_SHARED
		out = cs
	_variant_mats[key] = out
	return out
