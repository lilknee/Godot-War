class_name HatchHole
extends RefCounted

































static var on: = not UserArgs.args.has("--oldhatchhole")

const MAX: = 8

const RECHOOSE_M: = 12.0



const HALF: = TunnelEntrance.HATCH * 0.5 + 0.015

static var _dirty: = true
static var _at: = Vector3.INF
static var _hash: = 0
static var _hash_trench: = 0
static var _liner_mat: StandardMaterial3D = null
static var _day_mat: StandardMaterial3D = null
static var _can: = {}



static func changed() -> void :
	_dirty = true








static func cuts(e: TunnelEntrance) -> bool:
	if not on or e == null or e.cellar or e.game == null or e.game.get("arena") == null:
		return false
	if e.trench:
		return not _trench_materials(e.game).is_empty()
	return not _cutting_materials(e.game).is_empty()




static func _trench_materials(game: Node) -> Array:
	var out: Array = []
	if game == null or game.get("trench") == null or game.trench == null:
		return out
	var tr = game.trench
	for m in [tr.get("_mat"), tr.runs.get("_mat") if tr.get("runs") != null and tr.runs != null else null]:
		if not (m is ShaderMaterial) or (m as ShaderMaterial).shader == null:
			continue
		var id: int = (m as ShaderMaterial).shader.get_instance_id()
		if not _can.has(id):
			var has: = false
			for u: Dictionary in (m as ShaderMaterial).shader.get_shader_uniform_list():
				if String(u.get("name", "")) == "hatch_n":
					has = true
					break
			_can[id] = has
		if _can[id]:
			out.append(m)
	return out


static func _cutting_materials(game: Node) -> Array:
	var out: Array = []
	if game == null or game.get("arena") == null or game.arena == null\
	or not game.arena.has_method("deck_materials"):
		return out
	for m: ShaderMaterial in game.arena.deck_materials():
		if m == null or m.shader == null:
			continue
		var id: = m.shader.get_instance_id()
		if not _can.has(id):
			var has: = false
			for u: Dictionary in m.shader.get_shader_uniform_list():
				if String(u.get("name", "")) == "hatch_n":
					has = true
					break
			_can[id] = has
		if _can[id]:
			out.append(m)
	return out





static func tick(game: Node, tn: TunnelNet) -> void :
	if game == null or tn == null:
		return
	var focus: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
	if not _dirty and _at != Vector3.INF and focus.distance_squared_to(_at) < RECHOOSE_M * RECHOOSE_M:
		return
	_dirty = false
	_at = focus


	_hash = _hand(_cutting_materials(game), tn, focus, false, _hash)
	_hash_trench = _hand(_trench_materials(game), tn, focus, true, _hash_trench)


static func _hand(mats: Array, tn: TunnelNet, focus: Vector3, in_trench: bool, was: int) -> int:
	if mats.is_empty():
		return was
	var near: Array = []
	if on:
		for e: TunnelEntrance in tn.entrances:
			if is_instance_valid(e) and e.built and e.holed and e.trench == in_trench:
				near.append(e)
		near.sort_custom( func(a: TunnelEntrance, b: TunnelEntrance) -> bool:
			return a.global_position.distance_squared_to(focus) < b.global_position.distance_squared_to(focus))
	var list: = PackedVector4Array()



	var h: = 17
	for m: ShaderMaterial in mats:
		h = hash([h, m.get_instance_id()])
	for i in MAX:
		if i < near.size():
			var e2: TunnelEntrance = near[i]
			var p: Vector3 = e2.global_position
			var t: Vector3 = e2.toward()
			list.append(Vector4(p.x, p.z, p.y, atan2(t.z, t.x)))
			h = hash([h, p, t])
		else:
			list.append(Vector4(1000000000.0, 1000000000.0, 0.0, 0.0))
	if h == was:
		return was
	for m: ShaderMaterial in mats:
		m.set_shader_parameter(&"hatch_n", mini(near.size(), MAX))
		m.set_shader_parameter(&"hatch_at", list)
		m.set_shader_parameter(&"hatch_half", HALF)
	return h



static func reset() -> void :
	_dirty = true
	_at = Vector3.INF
	_hash = 0
	_hash_trench = 0





static func liner_material() -> StandardMaterial3D:
	if _liner_mat == null:
		_liner_mat = StandardMaterial3D.new()
		_liner_mat.vertex_color_use_as_albedo = true
		_liner_mat.roughness = 1.0
		_liner_mat.metallic_specular = 0.0
	return _liner_mat




static func day_material() -> StandardMaterial3D:
	if _day_mat == null:
		_day_mat = StandardMaterial3D.new()
		_day_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_day_mat.albedo_color = Color(0.62, 0.71, 0.84)
	return _day_mat
