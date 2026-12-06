class_name GhillieSuit
extends RefCounted




















const DIR: = "res://Assets/Recon/"

const FAMILY_OF: = {
	"res://Assets/West/mc_1.gltf": "west", 
	"res://Assets/East/ru_1.gltf": "east", 
	"res://Assets/Rebels/reb_1.gltf": "rebels", 

	"res://Assets/East/ru_naval.gltf": "naval", 
}

static var _scenes: = {}
static var _mats: = {}
static var _sheets: = {}




static func fits(model_path: String) -> bool:
	return FAMILY_OF.has(Faction.FAMILY.get(model_path, model_path))



static func season() -> String:
	if Game.winter:
		return "winter"
	if Game.grass:
		return "grass"
	return "desert"





static func dress(s: Soldier, model_path: String) -> void :
	if s == null or s.cls == null or not SoldierClass.is_recon(s.cls.kind):
		return
	var skel: = s.skeleton()
	if skel == null:
		return
	var fam_root: String = Faction.FAMILY.get(model_path, model_path)
	var fam: String = FAMILY_OF.get(fam_root, "")
	if fam == "":
		return
	var weight: = "heavy" if s.cls.kind == SoldierClass.Kind.SNIPER else "light"
	var path: = DIR + "ghillie_%s_%s.gltf" % [fam, weight]
	var packed: PackedScene = _scenes.get(path)
	if packed == null:
		if not ResourceLoader.exists(path):
			return
		packed = load(path) as PackedScene
		if packed == null:
			return
		_scenes[path] = packed
	var body: = _body_skin(skel)
	if body == null:
		return
	var mat: = material()
	var inst: = packed.instantiate()
	for mi in _meshes(inst):
		var m: = mi as MeshInstance3D
		if m.skin == null:
			continue



		var sk: = _rebind(m.skin, body)
		if sk == null:
			continue

		var xf: = m.transform
		m.get_parent().remove_child(m)
		m.owner = null
		skel.add_child(m)
		m.transform = xf
		m.skin = sk
		m.skeleton = m.get_path_to(skel)
		m.material_override = mat
		m.set_meta(&"ghillie", true)
	inst.free()




const BONE_MAP: = preload("res://Assets/models/mixamo_bonemap.tres")



static func _body_skin(skel: Skeleton3D) -> Skin:
	var best: Skin = null
	for c in _meshes(skel):
		var m: = c as MeshInstance3D
		if m.skin == null or m.has_meta(&"ghillie"):
			continue
		if best == null or m.skin.get_bind_count() > best.get_bind_count():
			best = m.skin
	return best






static func _rebind(suit: Skin, body: Skin) -> Skin:
	var at: = {}
	for i in body.get_bind_count():
		at[body.get_bind_name(i)] = i
	var idx: = PackedInt32Array()
	for i in suit.get_bind_count():
		var n: = suit.get_bind_name(i)
		if not at.has(n):
			n = BONE_MAP.find_profile_bone_name(n)
		if not at.has(n):
			return null
		idx.append(int(at[n]))
	var same: = suit.get_bind_count() == body.get_bind_count()
	for i in idx.size():
		same = same and idx[i] == i
	if same:
		return body
	var sk: = Skin.new()
	for i in idx.size():
		sk.add_named_bind(body.get_bind_name(idx[i]), body.get_bind_pose(idx[i]))
	return sk






const RIFLE: = "res://Assets/Rifles/sniper.glb"
static var _rifle_scene: PackedScene = null
static var _rifle_mats: = {}


static func sniper_rifle(model_scale: float) -> Node3D:
	if _rifle_scene == null:
		if not ResourceLoader.exists(RIFLE):
			return null
		_rifle_scene = load(RIFLE) as PackedScene
		if _rifle_scene == null:
			return null
	var gun: = _rifle_scene.instantiate() as Node3D
	if gun == null:
		return null
	gun.name = "SNIPER"
	gun.scale = Vector3.ONE / model_scale
	var k: = season()
	var m: StandardMaterial3D = _rifle_mats.get(k)
	if m == null:
		m = StandardMaterial3D.new()
		var path: = "res://Assets/Rifles/sniper_%s.png" % k
		if ResourceLoader.exists(path):
			m.albedo_texture = load(path)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.metallic = 0.2
		m.roughness = 0.6
		_rifle_mats[k] = m
	for mi in _meshes(gun):
		(mi as MeshInstance3D).material_override = m
	return gun



static func material() -> StandardMaterial3D:
	var k: = season()
	var m: StandardMaterial3D = _mats.get(k)
	if m != null:
		return m
	m = StandardMaterial3D.new()
	var tex: = _sheet(k)
	if tex != null:
		m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	m.metallic = 0.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mats[k] = m
	return m




static func alpha_texture(_game = null) -> Texture2D:
	return _sheet(season())


static func _sheet(k: String) -> Texture2D:
	if _sheets.has(k):
		return _sheets[k]
	var path: = DIR + "ghillie_%s.png" % k
	var t: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
	_sheets[k] = t
	return t


static func _meshes(n: Node) -> Array:
	var out: = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out
