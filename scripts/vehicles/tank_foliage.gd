class_name TankFoliage
extends RefCounted
































const STEMS: = {Vehicle.Kind.LEOPARD: "leopard", Vehicle.Kind.T90: "t90", Vehicle.Kind.T72: "t72"}
const VARIANTS: = 2
const DIR: = "res://Assets/Vehicles/Foliage/"

const STYLE_ON: = [false, false, true, false]


const TEAR_R: = 1.15

const SHED_FIRE: = 26
const SHED_HIT: = 90

static var enabled: = not UserArgs.args.has("--novehfoliage")
static var _style: = -1
static var _detail: = 1.0
static var _shadow: = true
static var _mat: ShaderMaterial = null

static var _cache: = {}

static var _live: Array[WeakRef] = []

var veh: Vehicle = null
var pieces: Array[MeshInstance3D] = []

var _pivots: Array[PackedVector3Array] = []
var _gone: Array[PackedInt32Array] = []
var burnt: = false



var _torn_last: = 0
var variant: = 0
var mirrored: = false

var branches: = PackedInt32Array()



static func set_style(style: int) -> void :
	_style = style




static func set_quality(detail: float, shadow: bool) -> void :
	_detail = clampf(detail, 0.0, 1.0)
	_shadow = shadow
	if _mat != null:
		_mat.set_shader_parameter(&"density", _detail)
	var keep: Array[WeakRef] = []
	for w in _live:
		var f = w.get_ref()
		if f == null:
			continue
		keep.append(w)
		for mi in (f as TankFoliage).pieces:
			if is_instance_valid(mi):
				mi.cast_shadow = _cast()
				if Quality.is_compat():
					(mi.material_override as ShaderMaterial).set_shader_parameter(&"density", _detail)
	_live = keep


static func _cast() -> GeometryInstance3D.ShadowCastingSetting:
	return GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _shadow\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF




static func wants(kind: int) -> bool:
	return enabled and STEMS.has(kind) and _dressed()


static func _dressed() -> bool:
	return _style >= 0 and _style < STYLE_ON.size() and bool(STYLE_ON[_style]) and not Autumn.plain_kit()



static func dress(v: Vehicle, model: Node3D) -> TankFoliage:
	if not wants(v.kind) or model == null:
		return null
	var body: Node3D = v._ride_body if v._ride_body != null else model
	var hull: = body.get_node_or_null("Hull") as MeshInstance3D
	var turret: Node3D = v._turret
	var tmesh: = turret.get_node_or_null("Mesh") as MeshInstance3D if turret != null else null
	if hull == null:
		return null
	var stem: String = STEMS[v.kind]
	var seed: = VehicleSkin.seed_of(v)
	var f: = TankFoliage.new()
	f.veh = v
	f.variant = seed % VARIANTS
	f.mirrored = (seed / VARIANTS) % 2 == 1
	var now: = TreeBlast.now()
	for pair in [[hull, "hull"], [tmesh, "turret"]]:
		var host: = pair[0] as MeshInstance3D
		if host == null:
			continue
		var entry: = _load("%s%s_%d_%s.res" % [DIR, stem, f.variant, pair[1]])
		if entry.is_empty():
			continue
		var mi: = MeshInstance3D.new()
		mi.name = "Foliage"
		mi.mesh = entry[0]
		mi.set_meta(&"foliage", true)
		mi.material_override = _material() if not Quality.is_compat()\
		else _material().duplicate() as ShaderMaterial
		mi.cast_shadow = _cast()
		if f.mirrored:
			mi.scale = Vector3(-1.0, 1.0, 1.0)
		host.add_child(mi)
		f.pieces.append(mi)
		f._pivots.append(entry[1])
		var bits: = PackedInt32Array()
		bits.resize(4)
		f._gone.append(bits)
		f.branches.append((entry[1] as PackedVector3Array).size())
		f._param(mi, &"fol_state", Vector4(1000000000.0, now, float(seed % 101) / 100.0, 0.0))
	if f.pieces.is_empty():
		return null
	_live.append(weakref(f))
	return f





static func warm() -> void :
	if not enabled or not _dressed():
		return
	_material()
	for kind in STEMS:
		for v in VARIANTS:
			for piece in ["hull", "turret"]:
				_load("%s%s_%d_%s.res" % [DIR, STEMS[kind], v, piece])


static func _material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/vehicle_foliage.gdshader")
		_mat.set_shader_parameter(&"leaf_tex", load(DIR + "foliage_leaves.png"))
		_mat.set_shader_parameter(&"bark_tex", load(DIR + "foliage_bark.png"))
		_mat.set_shader_parameter(&"density", _detail)
		Weather.bind(_mat)
	return _mat




static func _load(path: String) -> Array:
	if _cache.has(path):
		return _cache[path]
	if not ResourceLoader.exists(path):
		push_warning("%s missing -- run tools/bake_tank_foliage.gd" % path)
		_cache[path] = []
		return []
	var mesh: = load(path) as ArrayMesh
	var pivots: = PackedVector3Array()
	if mesh != null and mesh.has_meta(&"pivots"):

		pivots = mesh.get_meta(&"pivots")
	elif mesh != null and mesh.get_surface_count() > 0:
		var arr: = MeshRead.arrays(mesh, 0)
		var cus: PackedByteArray = arr[Mesh.ARRAY_CUSTOM0]
		var n: = cus.size() / 8
		var seen: = {}
		for i in n:
			var o: = i * 8
			var b: = int(roundf(cus.decode_half(o + 6)))
			if seen.has(b):
				continue
			seen[b] = true
			if pivots.size() <= b:
				pivots.resize(b + 1)
			pivots[b] = Vector3(cus.decode_half(o), cus.decode_half(o + 2), cus.decode_half(o + 4))
	_cache[path] = [mesh, pivots]
	return _cache[path]




func _param(mi: MeshInstance3D, pname: StringName, value) -> void :
	if not is_instance_valid(mi):
		return
	if Quality.is_compat():
		(mi.material_override as ShaderMaterial).set_shader_parameter(pname, value)
	else:
		mi.set_instance_shader_parameter(pname, value)





func shake(at: Vector3, strength: float, gun: bool) -> void :
	if burnt or at == Vector3.INF:
		return
	var now: = TreeBlast.now()
	var s: = clampf(strength / VehicleSkin.SHAKE_FIRE, 0.25, 1.6)
	for mi in pieces:
		if not is_instance_valid(mi):
			continue
		var lp: Vector3 = mi.global_transform.affine_inverse() * at
		_param(mi, &"fol_shot", Vector4(now, s, lp.x, lp.z))
	_shed(at, s * (0.7 if gun else 1.0), int((SHED_FIRE if gun else SHED_HIT) * s) + _torn_last * 20)
	_torn_last = 0




func hit(at: Vector3, through: float) -> void :
	if burnt:
		return
	var reach: = TEAR_R * clampf(0.7 + through / 160.0, 0.7, 1.6)
	var torn: = 0
	for p in pieces.size():
		var mi: = pieces[p]
		if not is_instance_valid(mi):
			continue
		var lp: Vector3 = mi.global_transform.affine_inverse() * at
		var piv: = _pivots[p]
		var bits: = _gone[p]
		for b in piv.size():
			if piv[b].distance_to(lp) < reach:
				var word: = b / 8
				var bit: = 1 << (b - word * 8)
				if (bits[word] & bit) == 0:
					bits[word] |= bit
					torn += 1
		_gone[p] = bits
		_param(mi, &"fol_gone", Vector4(bits[0], bits[1], bits[2], bits[3]))
	_torn_last += torn



func burn() -> void :
	if burnt:
		return
	burnt = true
	var now: = TreeBlast.now()
	for mi in pieces:
		if not is_instance_valid(mi):
			continue
		_param(mi, &"fol_state", Vector4(now, 0.0, 0.5, 0.0))


		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF




func gone_bits() -> Array:
	var out: = []
	for bits in _gone:
		out.append([int(bits[0]), int(bits[1]), int(bits[2]), int(bits[3])])
	return out



func set_gone(words: Array) -> void :
	for p in mini(words.size(), pieces.size()):
		var w: Array = words[p]
		if w.size() < 4:
			continue
		var bits: = PackedInt32Array([int(w[0]), int(w[1]), int(w[2]), int(w[3])])
		_gone[p] = bits
		_param(pieces[p], &"fol_gone", Vector4(bits[0], bits[1], bits[2], bits[3]))



func torn(piece: int) -> int:
	if piece < 0 or piece >= _gone.size():
		return 0
	var n: = 0
	for w in _gone[piece]:
		var x: = int(w)
		while x != 0:
			n += x & 1
			x >>= 1
	return n



func _shed(at: Vector3, q: float, count: int) -> void :
	if veh == null or not is_instance_valid(veh) or veh.game == null:
		return
	var arena = veh.game.get("arena")
	var props = arena.get("growth") if arena != null else null
	var fx = props.get("blast_fx") if props != null else null
	if fx == null or not is_instance_valid(fx):
		return
	var green: = Color(0.16, 0.2, 0.06)
	var dry: = Color(0.3, 0.22, 0.09)
	(fx as TreeBlast).shed_hull(at, Vector3(veh.global_position.x, veh.global_position.y, 
		veh.global_position.z), 2.4, 1.9, q, count, green, dry)
