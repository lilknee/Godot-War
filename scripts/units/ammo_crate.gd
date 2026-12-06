class_name AmmoCrate
extends Node3D














const CHARGES: = 6




static func full_charges() -> int:
	return RtsSettings.i().crate_charges

const REACH: = 1.6

const MAGS_EACH: = 3
const NADES_EACH: = 1


const DRAW_TIME: = 1.9




const HANG: = 0.39




const LID_BASE: = Color(0.15, 0.24, 0.14)


const LID_TINT: = 0.22










var carried_by: Node3D = null

var team: = 0
var charges: = full_charges()



var depot: Node = null

var cosmetic: = false



const SLOTS: = 3
var slots: Array = [null, null, null]
var _mat: StandardMaterial3D
var _lid: MeshInstance3D


var _hinge: Node3D
var _lid_open: = 0.0
var _lid_hold_t: = 0.0

const LID_OPEN: = deg_to_rad(118.0)
const LID_RATE: = 4.2

const LID_LINGER: = 0.6
















const MODEL: = "res://Assets/AmmoCrate/ammo_crate.glb"
const MODEL_LONG: = "res://Assets/AmmoCrate/ammo_crate_long.glb"
const TEX: = "res://Assets/AmmoCrate/%s_%s.png"

const SIZE: = Vector3(0.42, 0.24, 0.28)
const SIZE_LONG: = Vector3(0.92, 0.452, 0.5)
const BELTS_SHARE: = 0.4


const INSIDE_DROP: = 0.085
const EMPTY_SHADE: = 0.72

const LID_TEAM_TINT: = 0.16
static var old_look: = UserArgs.args.has("--oldcrates")

static var _parts: = {}
static var _parts_long: = {}
static var _mats: = {}
static var _tried: = false
var belts: = false
var _model: = false
var _inside: MeshInstance3D = null
var _belts: MeshInstance3D = null
var _inside_y: = 0.0
var _body_mat: StandardMaterial3D = null
var _lid_mat: StandardMaterial3D = null



static func model_on() -> bool:
	if old_look:
		return false
	if not _tried:
		_tried = true
		_parts = _read(MODEL)
		_parts_long = _read(MODEL_LONG)
	return _parts.has("Body") and _parts.has("Lid")


static func _read(path: String) -> Dictionary:
	var out: = {}
	if not ResourceLoader.exists(path):
		return out
	var ps: = load(path) as PackedScene
	if ps == null:
		return out
	var root: = ps.instantiate()
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: = n as MeshInstance3D
		var xf: = Transform3D.IDENTITY
		var at: Node = mi
		while at != root and at != null:
			xf = (at as Node3D).transform * xf
			at = at.get_parent()
		out[String(mi.name)] = [mi.mesh, xf]
	root.free()
	return out



static func side(for_team: int) -> String:
	return "nato" if Game.faction_of(for_team) == Faction.Kind.BLUE else "ru"






static func prewarm_resources() -> void :
	if not model_on():
		return
	for s: String in ["nato", "ru"]:
		_side_material(s, false)
		_side_material(s, true)
	if _parts.has("Belts"):
		_belt_mesh_side("ru")



static func material(for_team: int, long: = false) -> StandardMaterial3D:
	return _side_material(side(for_team), long)


static func _side_material(side_name: String, long: bool) -> StandardMaterial3D:
	var set_name: = "ammo_crate_long" if long else "ammo_crate"
	var key: = "%s/%s" % [set_name, side_name]
	if _mats.has(key):
		return _mats[key]
	var m: = StandardMaterial3D.new()
	m.albedo_texture = load(TEX % [set_name, "albedo_" + side_name])
	m.normal_enabled = true
	m.normal_texture = load(TEX % [set_name, "normal"])
	var orm: Texture2D = load(TEX % [set_name, "orm"])
	m.roughness_texture = orm
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.roughness = 1.0
	m.metallic_texture = orm
	m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.metallic = 1.0
	m.metallic_specular = 0.35


	m.ao_enabled = true
	m.ao_texture = orm
	m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	_mats[key] = m
	return m




static func belt_material() -> StandardMaterial3D:
	if _mats.has("belts"):
		return _mats["belts"]
	var m: = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true


	m.metallic = 0.6
	m.roughness = 0.44
	_mats["belts"] = m
	return m




static func _belt_mesh(for_team: int) -> Mesh:
	return _belt_mesh_side(side(for_team))


static func _belt_mesh_side(side_name: String) -> Mesh:
	var src: Mesh = _parts["Belts"][0]
	if side_name == "nato" or not (src is ArrayMesh):
		return src
	if _mats.has("belts_ru_mesh"):
		return _mats["belts_ru_mesh"]
	var out: = ArrayMesh.new()
	for i in (src as ArrayMesh).get_surface_count():
		var arr: = MeshRead.arrays((src as ArrayMesh), i)
		var col = arr[Mesh.ARRAY_COLOR]
		if col is PackedColorArray:
			var c: PackedColorArray = col
			for k in c.size():

				if c[k].r > c[k].g * 6.0 and c[k].r > c[k].b * 6.0:
					c[k] = Color(c[k].g * 0.6, c[k].r * 0.75, c[k].b * 0.7, c[k].a)
			arr[Mesh.ARRAY_COLOR] = c
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mats["belts_ru_mesh"] = out
	return out





static func dress(for_team: int, size: = Vector3.ZERO, long: = false) -> Node3D:
	if not model_on():
		return null
	var parts: Dictionary = _parts_long if long else _parts
	if parts.is_empty():
		return null
	var base: Vector3 = SIZE_LONG if long else SIZE
	var want: Vector3 = base if size == Vector3.ZERO else size
	var root: = Node3D.new()
	root.name = "AmmoCrate"
	var holder: = Node3D.new()
	holder.scale = Vector3(want.x / base.x, want.y / base.y, want.z / base.z)
	root.add_child(holder)

	for n: String in (["Crate"] if long else ["Body", "Lid"]):
		if not parts.has(n):
			continue
		var mi: = MeshInstance3D.new()
		mi.mesh = parts[n][0]
		mi.transform = parts[n][1]
		mi.material_override = material(for_team, long)
		holder.add_child(mi)
	return root




static func _belts_at(at: Vector3) -> bool:
	var h: = hash(Vector2i(roundi(at.x * 8.0), roundi(at.z * 8.0)))
	return float(posmod(h, 1000)) < BELTS_SHARE * 1000.0


func _build_model() -> void :
	_model = true
	_body_mat = material(team).duplicate() as StandardMaterial3D
	_lid_mat = _body_mat.duplicate() as StandardMaterial3D
	_lid_mat.albedo_color = Color.WHITE.lerp(
		Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()], LID_TEAM_TINT)
	var body: = MeshInstance3D.new()
	body.mesh = _parts["Body"][0]
	body.transform = _parts["Body"][1]
	body.material_override = _body_mat
	add_child(body)
	_hinge = Node3D.new()
	_hinge.transform = _parts["Lid"][1]
	add_child(_hinge)
	_lid = MeshInstance3D.new()
	_lid.mesh = _parts["Lid"][0]
	_lid.material_override = _lid_mat
	_hinge.add_child(_lid)
	if _parts.has("Inside"):
		_inside = MeshInstance3D.new()
		_inside.mesh = _parts["Inside"][0]
		_inside.transform = _parts["Inside"][1]
		_inside.material_override = _body_mat
		_inside_y = _inside.position.y
		add_child(_inside)
	if _parts.has("Belts"):
		_belts = MeshInstance3D.new()
		_belts.mesh = _belt_mesh(team)
		_belts.transform = _parts["Belts"][1]
		_belts.material_override = belt_material()
		_belts.visible = false
		add_child(_belts)
	set_process(false)



func _set_belts(on: bool) -> void :
	belts = on
	if _belts != null:
		_belts.visible = on
	_lid_open = 1.0 if on else 0.0
	_lid_hold_t = 0.0
	if _hinge != null:
		var e: = _lid_open * _lid_open * (3.0 - 2.0 * _lid_open)
		_hinge.rotation.x = - LID_OPEN * e


func setup(in_team: int, at: Vector3) -> void :
	team = in_team
	global_position = at
	if model_on():
		_build_model()
		return

	var body: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(0.42, 0.22, 0.28)
	body.mesh = bm
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(0.28, 0.3, 0.22)
	_mat.roughness = 0.92
	body.material_override = _mat
	body.position = Vector3(0, 0.11, 0)
	add_child(body)
















	_hinge = Node3D.new()
	_hinge.position = Vector3(0, 0.215, -0.15)
	add_child(_hinge)
	_lid = MeshInstance3D.new()
	var lm: = BoxMesh.new()
	lm.size = Vector3(0.44, 0.05, 0.3)
	_lid.mesh = lm
	var lmat: = StandardMaterial3D.new()
	lmat.albedo_color = LID_BASE.lerp(Game.TEAM_ACCENT[team], LID_TINT)
	lmat.roughness = 0.85
	_lid.material_override = lmat
	_lid.position = Vector3(0, 0.025, 0.15)
	_hinge.add_child(_lid)



	var handle: = MeshInstance3D.new()
	var hm: = TorusMesh.new()
	hm.inner_radius = 0.034
	hm.outer_radius = 0.047
	hm.rings = 10
	handle.mesh = hm
	handle.rotation_degrees = Vector3(0, 90, 0)
	handle.position = Vector3(0, 0.085, 0.15)
	var hmat: = StandardMaterial3D.new()
	hmat.albedo_color = Color(0.2, 0.18, 0.14)
	hmat.roughness = 1.0
	handle.material_override = hmat
	_hinge.add_child(handle)
	set_process(false)



func pick_up(by: Node3D) -> void :
	carried_by = by
	scale = Vector3.ONE

	if _model:
		_set_belts(false)




func place(at: Vector3) -> void :
	carried_by = null




	visible = true
	global_position = at
	rotation = Vector3.ZERO
	if _model:
		_set_belts(_belts_at(at))
	scale = Vector3(1.0, 0.25, 1.0)
	var tw: = create_tween()
	tw.tween_property(self, "scale", Vector3.ONE, 0.28)\
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)





func on_ground() -> bool:
	return carried_by == null and charges > 0


func spent() -> bool:
	return charges <= 0




func draw_from(s: Soldier) -> bool:
	if charges <= 0 or (s.team != team and not has_meta(&"royale_open")) or carried_by != null:
		return false
	if not s.resupply(MAGS_EACH, NADES_EACH):
		return false
	_spend()
	return true






func draw_for_gun() -> int:
	if charges <= 0 or carried_by != null:
		return 0
	_spend()
	return MAGS_EACH



func _spend() -> void :
	charges -= 1
	show_charges(charges)






func show_charges(n: int) -> void :
	charges = n
	var f: = clampf(float(n) / float(maxi(RtsSettings.i().crate_charges, 1)), 0.0, 1.0)
	if _model:

		var shade: = lerpf(EMPTY_SHADE, 1.0, f)
		if _inside != null:
			_inside.position.y = _inside_y - INSIDE_DROP * (1.0 - f)
		if _body_mat != null:
			_body_mat.albedo_color = Color(shade, shade, shade)
		if _lid_mat != null:
			_lid_mat.albedo_color = Color.WHITE.lerp(Game.TEAM_ACCENT[team
				%Game.TEAM_ACCENT.size()], LID_TEAM_TINT) * Color(shade, shade, shade)
	elif _hinge != null:
		_hinge.position.y = lerpf(0.06, 0.24, f) - 0.025
	if _mat != null:
		_mat.albedo_color = Color(0.28, 0.3, 0.22).lerp(Color(0.18, 0.18, 0.16), 1.0 - f)
	if n <= 0:
		vanish()




func vanish() -> void :
	var tw: = create_tween()
	tw.tween_property(self, "scale", Vector3(1.0, 0.12, 1.0), 0.4)
	tw.tween_callback(queue_free)





func lid_hold() -> void :
	_lid_hold_t = LID_LINGER
	if not is_processing():
		set_process(true)


func _process(delta: float) -> void :
	_lid_hold_t -= delta

	var want: = 1.0 if _lid_hold_t > 0.0 or belts else 0.0
	_lid_open = move_toward(_lid_open, want, LID_RATE * delta)
	if _hinge != null:

		var e: = _lid_open * _lid_open * (3.0 - 2.0 * _lid_open)
		_hinge.rotation.x = - LID_OPEN * e
	if _lid_open == want and _lid_hold_t <= 0.0:
		set_process(false)




func slot_point(i: int) -> Vector3:
	var a: = rotation.y + TAU * float(i) / float(SLOTS)
	return global_position + Vector3(sin(a), 0.0, cos(a)) * CrateDrill.BOX_OUT






func claim_slot(s: Node3D, from: Vector3, clear: = Callable()) -> int:
	var best: = -1
	var best_d: = INF
	for i in SLOTS:
		var h = slots[i]
		if h == s:
			return i
		if h != null and is_instance_valid(h) and not h.dead and not h.downed:
			continue
		if clear.is_valid() and not clear.call(slot_point(i)):
			continue
		var d: = from.distance_to(slot_point(i))
		if d < best_d:
			best_d = d
			best = i
	if best >= 0:
		slots[best] = s
	return best


func release(s: Node3D) -> void :
	for i in SLOTS:
		if slots[i] == s:
			slots[i] = null
