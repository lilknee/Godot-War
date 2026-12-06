class_name Outpost
extends RefCounted











































static var on: bool = not UserArgs.args.has("--nooutpost")

static var live: Array = []

const MAX_CRATES: = 10
const START_CRATES: = 2

const WORK_K: = 0.8

const CUT_AT: = 0.35

const ANTENNA_K: = 0.5
const DIR: = "res://Assets/Buildings/ObservationPost/"
const PARTS: = DIR + "observation_post_parts.glb"
const WOOD_SHADER: = preload("res://shaders/post_wood.gdshader")
const DOUSED: = preload("res://scripts/fx/doused_light.gd")
const FLOOR_Y: = - TrenchRuns.DEPTH
const PANEL_L: = 1.25
const DUCK_L: = 1.2

const CRATE: = Vector3(0.8, 0.2, 0.215)

const ISSUE_OUT: = 1.05

const BAULK_H: = 0.094

const LAYER: Array[int] = [1, 2, 0, 3]

const BAG_COURSES: = 3
const BAG_SIDE_COURSES: = 2


const BAG_OUT: = 0.66
const SLOT_GAP: = 0.46
const GUN_GAP: = 1.4

const BAG_LEG: = 0.92


const SPAN_SMALL: = 46.0
const SPAN_TIMBER: = 86.0

var fob: Fob = null
var game: Node = null
var team: = 0
var centre: = Vector3.ZERO
var plan: OutpostPlan = null
var built: = false
var ruin: = false

var destroyed: = false
var antenna_down: = false

var stroke_id: = 0

var link: OutpostLink = null
var runners: OutpostRunners = null

var block: OutpostBlock = null
var block_tried: = false

var guns: Array = []

var _root: Node3D = null
var _wall_root: Node3D = null
var _style: = "desert"
var _laid: = false
var _frac: = 0.0

var _stages: Array = []
var _small: Array[GeometryInstance3D] = []
var _timber: Array[GeometryInstance3D] = []
var _crates: MultiMeshInstance3D = null
var _crates_shown: = -1


var landed: = 0
var _antenna: Node3D = null
var _boxes: Array[int] = []
var _rects: Array[Rect2] = []
var _bodies: Array[StaticBody3D] = []
var _wire: Array = []
var _relay_owed: = false
var _mouths: Array = []
var _span_small: = true
var _span_timber: = true
var _site_root: Node3D = null


func _init(f: Fob, facing: Vector2) -> void :
	fob = f
	game = f.get("game")
	team = int(f.get("team"))
	centre = f.global_position if f.is_inside_tree() else f.position
	plan = OutpostPlan.make(centre, facing)
	_style = HescoFob.style_of(f)
	live = live.filter( func(o): return o != null and o.game != null and is_instance_valid(o.game))
	live.append(self)
	for o in live.duplicate():
		if o != self and o.game == game and o.ruin and o.centre.distance_to(centre) < RUIN_SNAP:
			_take_over(o)
	if not Net.puppet():
		runners = OutpostRunners.new(self)

		if link != null and runners.has_method("staked"):
			runners.call("staked", link)





func _take_over(o: Outpost) -> void :
	plan = o.plan
	_old_sites = o._gun_sites.duplicate()
	guns = o.guns.filter( func(n) -> bool: return is_instance_valid(n))
	o.guns.clear()
	var l: OutpostLink = o.link
	if l != null and l.kept != 0 and l.to != null and is_instance_valid(l.to) and l.to.hp > 0.0 and l.to.team == team:
		link = l
		link.post = self
		link.sid = link.kept
		link.through = false
	o.link = null
	o.dispose()

	for p2 in live:
		if p2 != null and p2 != self and p2.game == game and p2.link != null and not p2.ruin\
		and Vector2(p2.link.to_at.x - centre.x, p2.link.to_at.z - centre.z).length() < 1.0:
			p2.link.to = fob


var _old_sites: Array = []

const RUIN_SNAP: = 0.6



static func ruin_at(g: Node, p: Vector3, team_v: int) -> Outpost:
	for o in live:
		if o != null and o.game == g and o.ruin and o.team == team_v and o.plan.covers(p, 0.0):
			return o
	return null




static var _parts: = {}
static var _surf: = {}
static var _tried: = false
static var _dressed: = ""
static var _mats: = {}



static func part(name: String, style: = "") -> Mesh:
	if not _tried:
		_tried = true
		var ps: = load(PARTS) as PackedScene if ResourceLoader.exists(PARTS) else null
		if ps == null:
			push_warning("Outpost: %s did not load" % PARTS)
		else:
			var root: = ps.instantiate()
			for mi in root.find_children("*", "MeshInstance3D", true, false):
				var m: = mi as MeshInstance3D
				if m.mesh == null:
					continue
				_parts[String(m.name)] = m.mesh
				var names: Array = []
				for s in m.mesh.get_surface_count():
					var sm: = m.mesh.surface_get_material(s)
					names.append(sm.resource_name if sm != null else "")
				_surf[String(m.name)] = names
			root.free()
	if style != "" and style != _dressed:
		_dressed = style
		for key: String in _parts:
			var mesh: Mesh = _parts[key]
			var nm: Array = _surf[key]
			for s in nm.size():
				mesh.surface_set_material(s, surface_mat(String(nm[s]), style))
	return _parts.get(name)


const BARN: = "res://Assets/Village/Barn/"



static func surface_mat(kind: String, style: String) -> Material:
	var key: = "%s:%s" % [kind, style]
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match kind:
		"wood":
			m = wood_mat("barn_boards_brown", style, Color(1.14, 1.07, 0.99) if style != "desert" else Color(1.24, 1.15, 1.0))
		"timber":
			m = wood_mat("barn_timber", style, Color(0.98, 0.9, 0.81) if style != "desert" else Color(1.12, 1.02, 0.88))
		"iron":

			var sm: = wood_mat("barn_iron", style, Color(0.86, 0.97, 0.97)) as ShaderMaterial
			sm = sm.duplicate() as ShaderMaterial
			sm.set_shader_parameter("silver", 1.0)
			sm.set_shader_parameter("vary", 0.2)
			sm.set_shader_parameter("metal_k", 0.25)
			sm.set_shader_parameter("crease", 0.25)
			m = sm
		"crate":
			m = crate_mat(style)
		"steel":
			m = HescoFob.plain_mat(Color(0.13, 0.135, 0.14), 0.55, 0.45, style)
		"paint":
			m = HescoFob.plain_mat(Color(0.2, 0.225, 0.15), 0.62, 0.15, style)
		"glass":
			m = HescoFob.plain_mat(Color(0.62, 0.56, 0.4), 0.12, 0.0, style)
		"brass":
			m = HescoFob.plain_mat(Color(0.56, 0.41, 0.15), 0.34, 0.75, style)
		"paper":
			var pm: = StandardMaterial3D.new()
			pm.roughness = 0.92
			pm.metallic_specular = 0.2
			if ResourceLoader.exists(DIR + "post_map.png"):
				pm.albedo_texture = load(DIR + "post_map.png")
			else:
				pm.albedo_color = Color(0.6, 0.57, 0.46)
			m = pm
		"cloth":
			m = HescoFob.plain_mat(Color(0.23, 0.245, 0.17), 0.95, 0.0, style)
		"rust":
			m = HescoFob.plain_mat(Color(0.2, 0.125, 0.085), 0.85, 0.2, style)
		_:
			m = HescoFob.plain_mat(Color(0.3, 0.3, 0.3), 0.8, 0.0, style)
	_mats[key] = m
	return m



static func wood_mat(pic: String, style: String, tint: Color) -> ShaderMaterial:
	var key: = "w:%s:%s" % [pic, style]
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = WOOD_SHADER
	m.set_shader_parameter("wood_albedo", load(BARN + pic + "_albedo.png"))
	m.set_shader_parameter("wood_nrm", load(BARN + pic + "_nrm.png"))
	var info: Dictionary = Barn.SETS.get(pic, {"m": 2.0, "joints": [0.0, 1.0]})
	m.set_shader_parameter("tile_m", float(info.m))
	var j: = PackedFloat32Array()
	for f in info.joints:
		j.append(float(f))
	var n: = j.size() - 1
	while j.size() < 16:
		j.append(1.0)
	m.set_shader_parameter("joints", j)
	m.set_shader_parameter("joint_n", n)
	m.set_shader_parameter("tint", tint)
	match style:
		"snow":
			m.set_shader_parameter("mud_colour", Color(0.205, 0.175, 0.145))
			m.set_shader_parameter("catch_amount", 0.9)
			m.set_shader_parameter("catch_colour", Color(0.9, 0.92, 0.96))
			m.set_shader_parameter("snow_amount", 1.0)
		"desert":
			m.set_shader_parameter("mud_colour", Color(0.5, 0.4, 0.28))
			m.set_shader_parameter("mud", 0.55)
			m.set_shader_parameter("catch_amount", 0.34)
			m.set_shader_parameter("catch_colour", Color(0.8, 0.68, 0.5))
		_:
			m.set_shader_parameter("mud_colour", Color(0.19, 0.15, 0.105))
			m.set_shader_parameter("catch_amount", 0.0)
	_mats[key] = m
	return m



static func trodden(mat: ShaderMaterial, how: = 0.88) -> ShaderMaterial:
	var key: = "t:%d:%.2f" % [mat.get_instance_id(), how]
	if _mats.has(key):
		return _mats[key]
	var m: = mat.duplicate() as ShaderMaterial
	m.set_shader_parameter("trod", how)
	_mats[key] = m
	return m


static func crate_mat(style: String) -> ShaderMaterial:
	var key: = "crate:" + style
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = HescoFob.PROP_SHADER
	m.set_shader_parameter("albedo_tex", load(DIR + "crate_albedo.png"))
	m.set_shader_parameter("normal_tex", load(DIR + "crate_normal.png"))
	m.set_shader_parameter("mr_tex", load(DIR + "crate_orm.png"))
	m.set_shader_parameter("orm", true)
	m.set_shader_parameter("metal_k", 0.6)

	HescoFob._catch(m, style, 0.16, 0.1)
	_mats[key] = m
	return m






static func warm_into(holder: Node3D, style: String) -> int:
	var n: = 0
	for name: String in _warm_names(style):
		var mesh: = part(name, style)
		if mesh == null:
			continue
		var over: Material = null
		if name.begins_with("duck"):
			var dm: = mesh.surface_get_material(0) as ShaderMaterial
			over = trodden(dm) if dm != null else null
		_warm_one(holder, mesh, over)
		n += 1

		if name.begins_with("plank") or name.begins_with("bearer") or name.begins_with("shore"):
			var rm: Material = preload("res://scripts/world/road_planks.gd").mat_for("wood" if name.begins_with("plank") else "timber", style)
			if rm != null:
				_warm_one(holder, mesh, rm)
	for k in 4:
		var w: = HescoFob.part("wire_ground_%d" % k)
		if w != null:
			_warm_one(holder, w, HescoFob.wire_mat())
	for m in TrenchBags.meshes_wall():
		_warm_one(holder, m, TrenchBags.material_own())
	var mats: = HescoFob.antenna_mats(style)
	for am: Mesh in [HescoFob.part("antenna"), part("antenna_far", style)]:
		if am == null:
			continue
		var mi: = MeshInstance3D.new()
		mi.mesh = am
		for s in mini(am.get_surface_count(), mats.size()):
			mi.set_surface_override_material(s, mats[s])
		holder.add_child(mi)
	for col: Array in [[Color(0.1, 0.1, 0.1), 0.6, 0.3, style], [Color(0.05, 0.05, 0.05), 0.7, 0.0, ""]]:
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_stay(st, Vector3.ZERO, Vector3(1.0, 0.0, 0.2), 0.02)
		var wi: = MeshInstance3D.new()
		wi.mesh = st.commit()
		wi.material_override = HescoFob.plain_mat(col[0], col[1], col[2], col[3])
		holder.add_child(wi)
	return n



static func _warm_names(style: String) -> Array:
	part("crate", style)
	return _parts.keys()


static func _warm_one(holder: Node3D, mesh: Mesh, over: Material) -> void :
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_custom_data(0, Color(0.3, 0.0, 0.1, 0.0))
	var g: = MultiMeshInstance3D.new()
	g.multimesh = mm
	g.material_override = over
	g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	holder.add_child(g)





func layout(_faction: = 0) -> Dictionary:
	return {"pad": OutpostPlan.PIT_MAX * 2.0, "bunker_rect": [-4.0, -4.0, 8.0, 8.0], "wings": [], "centre": [0.0, 0.0, 0.0], 
		"wall_h": 0.4, "dropoff": [0.0, 0.0, 0.0], "readout": [0.0, 3.2, 0.0], "canvas": "", "roof_box": {}, 
		"west_fill": false, "flag": {}, "stoves": [], "shed": [], "dress": {}, "boxes": [], "openings": [], 
		"earth_tints": {"desert": [0.78, 0.64, 0.47], "grass": [0.47, 0.39, 0.29], "snow": [0.38, 0.35, 0.31], 
			"proto": [0.62, 0.57, 0.5]}}


func rect() -> Rect2:
	return plan.rect()



func pad() -> float:
	return 7.6



func crew_points() -> Array:
	var out: Array = []
	var map = game.get("map") if game != null else null
	var n: = 18
	for i in n:

		var deg: = 360.0 * float((i * 7) % n) / float(n)
		var l: = OutpostPlan.dir_at(deg) * (plan.radius(deg) + 1.55)
		var q: = plan.w3(l)
		if map != null and ( not map.covers(q) or map.is_solid_world(q)):
			continue
		out.append(q)
	return out



func issue_point(from: Vector3) -> Vector3:
	var l: = plan.local_of(from) - plan.stack
	if l.length_squared() < 0.04:
		l = Vector2(0.0, -1.0)
	l = l.normalized()
	var q: = plan.w2(plan.stack + l * ISSUE_OUT)
	return Vector3(q.x, FLOOR_Y if built else 0.0, q.y)


func issue_gap(p: Vector3) -> float:
	return maxf(plan.local_of(p).distance_to(plan.stack) - ISSUE_OUT, 0.0)



func contains(p: Vector3, grow: = 0.0) -> bool:
	return plan.covers(p, grow)



func rects() -> Array[Rect2]:
	return _rects





func build_site(site: Node3D) -> void :
	_site_root = site
	var tape: Material = fob._mat(Color(0.85, 0.72, 0.2), 1.0)
	var peg: Material = fob._mat(Color(0.541, 0.451, 0.29), 1.0)
	var pts: = plan.outline(18, 0.25)
	for i in pts.size():
		var a: = _offset(pts[i])
		var b: = _offset(pts[(i + 1) % pts.size()])
		fob._box(site, a + Vector3(0.0, 0.32, 0.0), Vector3(0.06, 0.64, 0.06), peg)
		var d: = b - a
		if d.length() > 0.1:
			fob._box(site, (a + b) * 0.5 + Vector3(0.0, 0.52, 0.0), Vector3(0.02, 0.04, d.length()), tape, 
				Basis.looking_at(d.normalized(), Vector3.UP))
	fob._flush(site)

	var plank: = part("plank_0", _style)
	if plank != null:
		var rows: Array = []
		var rng: = RandomNumberGenerator.new()
		rng.seed = plan.seed ^ 17
		var at: = Vector2(2.6 if plan.mirror else -2.6, - plan.radius(180.0) - 2.2)
		for k in 18:
			var l: = at + Vector2(float(k % 6) * 0.25 - 0.6, 0.0)
			var q: = _offset(l) + Vector3(0.0, 0.07 + 0.066 * float(k / 6), 0.0)
			var bz: = plan.basis() * Basis(Vector3.UP, rng.randf_range(-0.03, 0.03))
			rows.append([Transform3D(bz, q), Color(rng.randf(), 0.0, 0.0, 0.0)])
		_mm(site, "SitePlanks", plank, rows, true)



func _offset(l: Vector2) -> Vector3:
	var q: = plan.right * l.x + plan.front * l.y
	return Vector3(q.x, 0.0, q.y)




func _trench() -> TrenchNet:
	return game.get("trench") as TrenchNet if game != null else null




func step(frac: float) -> void :
	if Net.puppet() or built:
		return
	_frac = frac
	if frac >= CUT_AT * 0.5 and stroke_id == 0:
		_clear_ground()
	if frac >= CUT_AT and stroke_id == 0:
		if _men_on() and frac < 0.9:
			return
		_cut()



func _men_on() -> bool:
	if game == null or not game.has_method("near"):
		return false
	for s in game.near(centre, OutpostPlan.PIT_MAX + 1.0):
		if FobBunker._counts(s) and plan.covers(s.global_position, 0.3) and s.global_position.y > -0.5:
			return true
	return false


var _clear_next: = 0


func _clear_ground() -> void :
	var now: = SimClock.ms()
	if now < _clear_next or game == null or not game.has_method("near"):
		return
	_clear_next = now + 600
	for s in game.near(centre, OutpostPlan.PIT_MAX + 1.0):
		if not FobBunker._counts(s) or s.downed or s.get("surrendered") or int(s.team) != team:
			continue
		if not plan.covers(s.global_position, 0.5):
			continue
		var br = s.get("brain")
		if br == null or not is_instance_valid(br) or br.build_ordered or br.get("direct_on"):
			continue
		if s.is_moving() and s.path.size() > 0 and not plan.covers(s.path[s.path.size() - 1], 0.5):
			continue
		var l: = plan.local_of(s.global_position)
		if l.length() < 0.1:
			l = Vector2(0.0, -0.1)
		var deg: = OutpostPlan.angle_of(l)
		br.take_order(plan.w3(OutpostPlan.dir_at(deg) * (plan.radius(deg) + 2.0)), null, 1.5, false)



func _find_stroke() -> int:
	var tr: = _trench()
	if tr == null:
		return 0
	var want: = plan.line()
	for id: int in tr.strokes:
		var s: TrenchNet.Stroke = tr.strokes[id]
		if s.kind != FrontWorks.Kind.POST or s.line.size() != want.size():
			continue
		if s.line[0].distance_squared_to(want[0]) < 0.001 and s.line[3].distance_squared_to(want[3]) < 0.001:
			return id
	return 0


func _plan_stroke() -> int:
	var tr: = _trench()
	if tr == null or tr.runs == null:
		return 0
	if stroke_id == 0:
		stroke_id = _find_stroke()
	if stroke_id == 0:
		stroke_id = int(tr.plan_stroke(plan.line(), FrontWorks.Kind.POST, plan.front, team, {"fob_trench": true}))
	return stroke_id




func _cut() -> void :
	var t: = _pb()
	var id: = _plan_stroke()
	_pe(&"op_plan", t)
	if id != 0:
		t = _pb()
		_trench().dig_stroke_now(id, false)
		_pe(&"op_cut", t)
		_owe_ground()



func _pb() -> int:
	return game.call(&"_prof_begin") if game != null and game.has_method(&"_prof_begin") else 0


func _pe(key: StringName, t0: int) -> void :
	if game != null and game.has_method(&"_prof_end"):
		game.call(&"_prof_end", key, t0)


func _owe_ground() -> void :
	var r: = OutpostPlan.PIT_MAX + 1.5
	_owed = Rect2(centre.x - r, centre.z - r, r * 2.0, r * 2.0).grow(2.0)
	_owed_n = 2


var _owed: = Rect2()
var _owed_n: = 0



func dug() -> bool:
	var tr: = _trench()
	if tr == null or tr.runs == null:
		return false
	var q: = plan.w2(Vector2(0.0, 0.0))
	return tr.runs.sdf(q.x, q.y) < -1.0




func finish_trench() -> bool:
	if dug():
		if stroke_id == 0:
			stroke_id = _find_stroke()
		return false
	var id: = _plan_stroke()
	if id == 0:
		return false
	var tr: = _trench()

	if NetWorks.outer(game) and Net.role == Net.Role.HOST:
		tr.dig_stroke_now(id)
		return false
	if ReplayRec.solo and NetWorks.outer(game):
		NetWorks.note(game, [NetWorks.Ev.DIGSTROKE, id, true, PackedInt32Array()])
	return bool(tr.dig_strokes_now([id], false))





func _build_root() -> void :
	if _root != null and is_instance_valid(_root):
		return
	var arena: Node = game.get("arena") if game != null else null
	_root = Node3D.new()
	_root.name = "Outpost"
	if arena != null:
		arena.add_child(_root)
	elif fob != null:
		fob.add_child(_root)
	_root.global_position = Vector3(centre.x, 0.0, centre.z)
	if arena != null and arena.get("growth") != null and arena.growth.has_method("_flatten_scrub"):

		arena.growth._flatten_scrub(centre, OutpostPlan.REACH + 2.4)

	if arena != null and arena.get("skin") != null and arena.skin.has_method("stones_off"):
		var box: = Rect2(Vector2(centre.x, centre.z), Vector2.ZERO)
		for l in plan.outline(24, 0.5):
			box = box.expand(plan.w2(l))
		arena.skin.stones_off(box)



func _mm(parent: Node3D, name: String, mesh: Mesh, rows: Array, shadows: bool) -> MultiMeshInstance3D:
	if mesh == null or rows.is_empty():
		return null
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = rows.size()
	var box: = AABB()
	for k in rows.size():
		var xf: Transform3D = rows[k][0]
		mm.set_instance_transform(k, xf)
		mm.set_instance_custom_data(k, rows[k][1])
		box = xf * mesh.get_aabb() if k == 0 else box.merge(xf * mesh.get_aabb())
	var mmi: = MultiMeshInstance3D.new()
	mmi.name = name
	mmi.multimesh = mm
	mmi.custom_aabb = box.grow(0.1)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(mmi)
	return mmi




func _lay(all: = false) -> void :
	if not _laid:
		if not dug():
			return
		_laid = true
		part("crate", _style)

		_steps = [_build_root, _find_guns, _lay_walls, _lay_floor, _lay_stack, _lay_antenna, _lay_bags, _lay_wire, _lay_small]
	if all:
		while not _steps.is_empty():
			(_steps.pop_front() as Callable).call()
		_apply_span()


var _steps: Array[Callable] = []

var _ring: Array = []



func _walls_now() -> Array:
	if _ring.is_empty():
		_ring = _trace()
	return _ring




func _trace(n: = 120) -> Array:
	var out: Array = []
	var runs: = _trench().runs
	for i in n:
		var deg: = 360.0 * float(i) / float(n)
		var d: = OutpostPlan.dir_at(deg)
		var r0: = plan.radius(deg)
		var t: = r0 - 0.42
		var hit: = -1.0
		while t < r0 + 1.15:
			var q: = plan.w2(d * t)
			if runs.sdf(q.x, q.y) >= 0.0:
				hit = t
				break
			t += 0.13
		if hit < 0.0:
			out.append({"deg": deg, "p": plan.w2(d * r0), "open": true, "r": r0})
			continue
		var lo: = hit - 0.13
		var hi: = hit
		for _k in 5:
			var mid: = (lo + hi) * 0.5
			var q2: = plan.w2(d * mid)
			if runs.sdf(q2.x, q2.y) >= 0.0:
				hi = mid
			else:
				lo = mid
		out.append({"deg": deg, "p": plan.w2(d * hi), "open": false, "r": hi})
	return out



func _slots() -> Array:
	var out: Array = []
	var tr: = _trench()
	if tr == null:
		return out
	for cp in tr.slots:
		if cp == null or cp.kind != CoverPoint.Kind.TRENCH:
			continue
		var p: Vector3 = cp.position
		if absf(p.x - centre.x) > 7.0 or absf(p.z - centre.z) > 7.0 or not plan.covers(p, 0.1):
			continue
		var b: Vector3 = cp.brace_at
		out.append([OutpostPlan.angle_of(plan.local_of(b)), Vector2(b.x, b.z)])
	return out


static func _wrap(d: float) -> float:
	return wrapf(d, -180.0, 180.0)




func _lay_walls() -> void :
	if _wall_root != null and is_instance_valid(_wall_root):
		_wall_root.queue_free()
		for g in _wall_root.get_children():
			_timber.erase(g)
	_wall_root = Node3D.new()
	_wall_root.name = "Walls"
	_root.add_child(_wall_root)
	_mouths.clear()

	_ring = _trace()
	var ring: = _ring
	var n: = ring.size()
	var slots: = _slots()
	var rng: = RandomNumberGenerator.new()

	var start: = -1
	for i in n:
		if bool(ring[i].open) and not bool(ring[(i + 1) % n].open):
			start = (i + 1) % n
			break
	var stretches: Array = []
	if start < 0:
		if bool(ring[0].open):
			return
		var whole: Array = []

		for i in n + 1:
			whole.append(ring[(n / 2 + i) % n])
		stretches.append(whole)
	else:
		var cur: Array = []
		for k in n + 1:
			var e: Dictionary = ring[(start + k) % n]
			if bool(e.open) or k == n:
				if cur.size() > 1:
					stretches.append(cur)
				cur = []
			else:
				cur.append(e)
	var panels: = {}
	var posts: = {}
	var caps: = {}
	for st: Array in stretches:
		var pts: = PackedVector2Array()
		for e: Dictionary in st:
			pts.append(e.p)
		var arc: = TrenchBrush.arc_of(pts)
		var total: = arc[arc.size() - 1]
		if total < 0.5:
			continue
		var bays: = maxi(1, roundi(total / (PANEL_L * 0.94)))
		var bay: = total / float(bays)
		for b in bays + 1:
			var at: = TrenchBrush.point_at(pts, arc, minf(bay * float(b), total - 0.001), 0.0)
			var l: = plan.local_of(Vector3(at.x, 0.0, at.y))
			var deg: = OutpostPlan.angle_of(l)
			rng.seed = hash(Vector2i(roundi(at.x * 8.0), roundi(at.y * 8.0))) ^ plan.seed

			var into: = _into(at)
			var low: = _near_gun(deg, 1.2) or _near_slot(at, slots, 0.55)
			var ends: = (b == 0 or b == bays) and start >= 0
			var k: = 0.8 if low else (1.0 + (0.34 if ends else 0.0)) * rng.randf_range(0.86, 1.0)
			var foot: = at + into * 0.135
			var yaw: = rng.randf() * TAU
			var xf: = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(1.0, k, 1.0)), 
				Vector3(foot.x - centre.x, FLOOR_Y, foot.y - centre.z))
			var pk: = "post_%d" % (rng.randi() % 3)
			if not posts.has(pk):
				posts[pk] = []
			if b < bays or start >= 0:
				(posts[pk] as Array).append([xf, Color(rng.randf(), 0.0, 0.0, 0.0)])
			if ends:

				var xf2: = xf
				var along: = (pts[1] - pts[0]).normalized() if b == 0 else (pts[pts.size() - 2] - pts[pts.size() - 1]).normalized()
				xf2.origin += Vector3(along.x, 0.0, along.y) * 0.17
				(posts[pk] as Array).append([xf2, Color(rng.randf(), 0.0, 0.0, 0.0)])
				_mouths.append([at, into])
			if b == bays:
				continue

			var at2: = TrenchBrush.point_at(pts, arc, bay * float(b + 1), 0.0)
			var mid: = (at + at2) * 0.5
			var d: = at2 - at
			var length: = d.length()
			if length < 0.3:
				continue
			d /= length
			var inn: = Vector2( - d.y, d.x)
			if inn.dot(Vector2(centre.x, centre.z) - mid) < 0.0:
				inn = - inn
			var proud: = 0.0
			var runs: = _trench().runs
			for t in [0.15, 0.35, 0.5, 0.65, 0.85]:
				var q: = at.lerp(at2, float(t))
				proud = maxf(proud, runs.sdf(q.x, q.y))
			proud = minf(proud, 0.16) + 0.012
			var kind: = _bay_kind(deg, rng)
			var z: = Vector3(inn.x, 0.0, inn.y)
			var x: = Vector3.UP.cross(z)
			var basis: = Basis(x * (length / PANEL_L), Vector3.UP, z)
			var org: = Vector3(mid.x - centre.x, FLOOR_Y, mid.y - centre.z) + z * proud
			if not panels.has(kind):
				panels[kind] = []
			(panels[kind] as Array).append([Transform3D(basis, org), Color(rng.randf(), 0.0, rng.randf() * 0.25, 0.0)])
			var mdeg: = OutpostPlan.angle_of(plan.local_of(Vector3(mid.x, 0.0, mid.y)))
			if not (_near_gun(mdeg, 1.0) or _near_slot(mid, slots, 0.75)):
				var ck: = "cap_%d" % (rng.randi() % 2)
				if not caps.has(ck):
					caps[ck] = []
				(caps[ck] as Array).append([Transform3D(basis, org + z * 0.04 + Vector3(0.0, TrenchRuns.DEPTH + 0.085, 0.0)), 
					Color(rng.randf(), 0.0, 0.0, 0.0)])
	for key: String in panels:
		_timber_add(_mm(_wall_root, key, part(key, _style), panels[key], false))
	for key: String in posts:
		_timber_add(_mm(_wall_root, key, part(key, _style), posts[key], true))
	for key: String in caps:
		_timber_add(_mm(_wall_root, key, part(key, _style), caps[key], true))


func _timber_add(g: GeometryInstance3D) -> void :
	if g != null:
		g.visible = _span_timber and (built or _frac > CUT_AT)
		_held(g as MultiMeshInstance3D)
		_timber.append(g)



func _held(g: MultiMeshInstance3D) -> void :
	if g != null and not built:
		g.multimesh.visible_instance_count = 0



func _into(p: Vector2) -> Vector2:
	var g: = _trench().runs.normal_at(p.x, p.y)
	if g == Vector2.ZERO:
		g = (p - Vector2(centre.x, centre.z)).normalized()
	return - g


func _near_gun(deg: float, metres: float) -> bool:
	for s: Dictionary in _gun_sites:
		if absf(_wrap(deg - float(s.deg))) * PI / 180.0 * float(s.r) < metres:
			return true
	return false




var _gun_sites: Array = []


func _find_guns() -> void :
	_gun_sites.clear()
	if not _old_sites.is_empty():
		_gun_sites = _old_sites
		return
	var tr: = _trench()
	if tr == null or tr.runs == null:
		return
	for s in [-1.0, 1.0]:
		for off in [0.0, 5.0, -5.0, 10.0, -10.0, 15.0, -15.0]:
			var deg: float = (OutpostPlan.GUN_AT + float(off)) * float(s)
			var d: = OutpostPlan.dir_at(deg)
			var inside: = plan.w2(d * (plan.radius(deg) - 0.7))
			var dw: = (plan.right * d.x + plan.front * d.y).normalized()
			var site: = tr.runs.lip_site(inside, dw)
			if site.is_empty() or String(site.why) != "":
				continue
			var out: Vector3 = site.out
			var lip: Vector3 = site.lip
			var pivot: = Vector3(lip.x, 0.0, lip.z) + out * MgNest.lip_pivot_d()
			var at_deg: = OutpostPlan.angle_of(plan.local_of(pivot))
			_gun_sites.append({"deg": at_deg, "r": plan.radius(at_deg), "pivot": pivot, "out": out})
			break


func _near_slot(p: Vector2, slots: Array, metres: float) -> bool:
	for s: Array in slots:
		if (s[1] as Vector2).distance_to(p) < metres:
			return true
	return false



func _bay_kind(deg: float, rng: RandomNumberGenerator) -> String:
	var v: = 0.5 + 0.5 * sin(deg_to_rad(deg) * 2.0 + float(plan.seed % 628) * 0.01)
	var w: = 0.5 + 0.5 * sin(deg_to_rad(deg) * 5.0 + float(plan.seed % 314) * 0.02)
	if v > 0.9:
		return "iron_%d" % (rng.randi() % 2)
	if v < 0.13 or w > 0.975:
		return "logs_%d" % (rng.randi() % 2)
	return "panel_4" if rng.randf() < 0.07 else "panel_%d" % (rng.randi() % 4)



func _lay_floor() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = plan.seed ^ 119
	var rows: = {"duck_0": [], "duck_1": []}
	var path: = PackedVector2Array()
	for i in 33:
		var deg: = 360.0 * float(i) / 32.0
		path.append(OutpostPlan.dir_at(deg) * maxf(plan.radius(deg) - 1.15, 1.6))
	_boards_along(path, rows, rng, 0.0)
	for key: String in rows:
		var g: = _mm(_root, key, part(key, _style), rows[key], false)
		if g != null:
			var m: = part(key, _style).surface_get_material(0) as ShaderMaterial
			if m != null:
				g.material_override = trodden(m)
			_timber_add(g)


func _boards_along(path: PackedVector2Array, rows: Dictionary, rng: RandomNumberGenerator, from: float) -> void :
	var arc: = TrenchBrush.arc_of(path)
	var total: = arc[arc.size() - 1]
	var d: = from + DUCK_L * 0.5
	var n: = 0
	while d < total - DUCK_L * 0.4:
		n += 1
		if rng.randf() > 0.12:
			var l: = TrenchBrush.point_at(path, arc, d, rng.randf_range(-0.07, 0.07))
			var l2: = TrenchBrush.point_at(path, arc, minf(d + 0.3, total), 0.0)
			var l1: = TrenchBrush.point_at(path, arc, maxf(d - 0.3, 0.0), 0.0)
			var t: = plan.w2(l2) - plan.w2(l1)
			if t.length() > 0.05:
				t = t.normalized()
				var b: = Basis(Vector3.UP, atan2(t.x, t.y) + rng.randf_range(-0.06, 0.06))
				var key: = "duck_1" if rng.randf() < 0.16 else "duck_0"
				(rows[key] as Array).append([Transform3D(b, _offset(l) + Vector3(0.0, FLOOR_Y + 0.011 * float(n % 3) + rng.randf_range(0.0, 0.005), 0.0)), 
					Color(rng.randf(), 0.0, rng.randf_range(0.1, 0.5), 0.0)])
		d += DUCK_L + rng.randf_range(0.02, 0.1)




func crate_rows() -> Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = plan.seed ^ 15420
	var out: Array = []
	var base: = plan.basis() * Basis(Vector3.UP, plan.stack_yaw)
	for layer in 3:
		var n: = 4 if layer < 2 else 2
		for k in n:
			var x: = (float(LAYER[k]) - 1.5) * (CRATE.z + 0.016)
			if layer == 2:
				x = (float(k) - 0.5) * (CRATE.z + 0.018)

			var at: = _offset(plan.stack) + base * Vector3(x + rng.randf_range(-0.005, 0.005), 0.0, rng.randf_range(-0.018, 0.018))
			at.y = FLOOR_Y + BAULK_H + float(layer) * (CRATE.y + 0.003)
			var b: = base * Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.018, 0.018))
			out.append([Transform3D(b, at), Color(rng.randf(), 0.0, 0.0, 0.0)])
	return out



func slot_xf(n: int) -> Transform3D:
	if _slot_xf.is_empty():
		for row: Array in crate_rows():
			var xf: Transform3D = row[0]
			xf.origin += Vector3(centre.x, 0.0, centre.z)
			_slot_xf.append(xf)
	return _slot_xf[clampi(n, 0, _slot_xf.size() - 1)]


var _slot_xf: Array[Transform3D] = []


func _lay_stack() -> void :
	var rows: = crate_rows()
	_crates = _mm(_root, "Crates", part("crate", _style), rows, true)
	if _crates != null:
		_crates.multimesh.visible_instance_count = 0

	var base: = plan.basis() * Basis(Vector3.UP, plan.stack_yaw + 0.05)
	var at: = _offset(plan.stack)
	at.y = FLOOR_Y
	var bay: = _mm(_root, "Bay", part("bay_0", _style), [[Transform3D(base, at), Color(0.3, 0.0, 0.2, 0.0)]], false)
	_timber_add(bay)


var _ant_mi: MeshInstance3D = null


func _lay_antenna() -> void :
	var mesh: = HescoFob.part("antenna")
	if mesh == null:
		return
	_antenna = Node3D.new()
	_antenna.name = "Antenna"
	_root.add_child(_antenna)
	_antenna.position = _offset(plan.antenna) + Vector3(0.0, FLOOR_Y, 0.0)
	_antenna.scale = Vector3.ONE * ANTENNA_K
	_antenna.rotation.y = fposmod(centre.x * 0.37 + centre.z * 0.71, TAU)
	_antenna.visible = built
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	var mats: = HescoFob.antenna_mats(_style)
	for s in mini(mesh.get_surface_count(), mats.size()):
		mi.set_surface_override_material(s, mats[s])
	_antenna.add_child(mi)
	_ant_mi = mi

	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top: = Vector3(0.0, 13.0 * ANTENNA_K * 0.62, 0.0)
	for k in 3:
		var deg: = 60.0 + 120.0 * float(k)
		var l: = OutpostPlan.dir_at(deg)
		var r: = plan.radius(deg) + 0.9
		var peg: = _offset(l * r) - _offset(plan.antenna) + Vector3(0.0, - FLOOR_Y + 0.02, 0.0)
		_stay(st, top, peg, 0.011)
	var stays: = MeshInstance3D.new()
	stays.name = "Stays"
	stays.mesh = st.commit()
	stays.material_override = HescoFob.plain_mat(Color(0.1, 0.1, 0.1), 0.6, 0.3, _style)
	stays.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stays.top_level = false
	_root.add_child(stays)
	stays.position = _offset(plan.antenna) + Vector3(0.0, FLOOR_Y, 0.0)
	stays.visible = false
	_small.append(stays)
	_antenna.set_meta(&"stays", stays)

	var st2: = SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mx: = -1.0 if plan.mirror else 1.0
	var rd: = 118.0 * mx
	var from: = _offset(OutpostPlan.dir_at(rd) * (plan.radius(rd) - 0.75)) - _offset(plan.antenna)
	var prev: = Vector3(from.x, 0.46, from.z)
	var along: = - from
	along.y = 0.0
	var side: = along.cross(Vector3.UP).normalized()
	for k in 9:
		var t: = float(k + 1) / 9.0
		var q: = Vector3(from.x, 0.0, from.z).lerp(Vector3.ZERO, t) + side * sin(t * 9.0 + float(plan.seed % 7)) * 0.1 * (1.0 - t)
		q.y = 0.016 if k < 8 else 0.3
		_stay(st2, prev, q, 0.01)
		prev = q
	var feed: = MeshInstance3D.new()
	feed.name = "Feed"
	feed.mesh = st2.commit()
	feed.material_override = HescoFob.plain_mat(Color(0.05, 0.05, 0.05), 0.7, 0.0, "")
	feed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(feed)
	feed.position = _offset(plan.antenna) + Vector3(0.0, FLOOR_Y, 0.0)
	feed.visible = false
	_small.append(feed)



static func _stay(st: SurfaceTool, a: Vector3, b: Vector3, r: float) -> void :
	var d: = (b - a).normalized()
	var u: = d.cross(Vector3.UP)
	if u.length_squared() < 0.0001:
		u = Vector3.RIGHT
	u = u.normalized()
	var w: = d.cross(u)
	var ring: Array[Vector3] = []
	for k in 3:
		var an: = TAU * float(k) / 3.0
		ring.append(u * cos(an) * r + w * sin(an) * r)
	for k in 3:
		var p: = ring[k]
		var q: = ring[(k + 1) % 3]
		var n: = (p + q).normalized()
		for v: Array in [[a + p, n], [b + p, n], [a + q, n], [a + q, n], [b + p, n], [b + q, n]]:
			st.set_normal(v[1])
			st.set_uv(Vector2.ZERO)
			st.add_vertex(v[0])





func _lay_bags() -> void :
	var ms: = TrenchBags.meshes_wall()
	if ms.is_empty():
		return
	var ring: = _walls_now()
	var slots: = _slots()
	_scope_deg = _scope_at(slots)
	var scope_r: = plan.radius(_scope_deg)

	var per_deg: = float(ring.size()) / 360.0
	var runs: Array = []
	var cur: Array = []
	var cur_kind: = 0
	var d: = - OutpostPlan.BAG_ARC
	while d <= OutpostPlan.BAG_ARC:
		var f: = fposmod(d, 360.0) * per_deg
		var i: = int(floor(f)) % ring.size()
		var a: Dictionary = ring[i]
		var b: Dictionary = ring[(i + 1) % ring.size()]
		var p: Vector2 = (a.p as Vector2).lerp(b.p, f - floor(f))
		var kind: = 0
		if not bool(a.open) and not bool(b.open) and not _near_gun(d, GUN_GAP):
			kind = 1 if _near_slot(p, slots, SLOT_GAP)\
			or absf(_wrap(d - _scope_deg)) * PI / 180.0 * scope_r < SLOT_GAP else 2
		if kind != cur_kind:
			if cur_kind > 0 and cur.size() > 1:
				runs.append([cur_kind, cur])

			cur = [cur[cur.size() - 1]] if cur_kind > 0 and kind > 0 and not cur.is_empty() else []
			cur_kind = kind
		if kind > 0:
			cur.append([d, p])
		d += 1.0
	if cur_kind > 0 and cur.size() > 1:
		runs.append([cur_kind, cur])
	var per: Array = []
	per.resize(ms.size())
	for i in ms.size():
		per[i] = []


	var todo: Array[Callable] = []
	for k in runs.size():
		todo.append(_lay_bag_run.bind(runs[k], per, k + 1))
	for k in _gun_sites.size():
		todo.append(_gun_bags.bind(_gun_sites[k], per, k))
	todo.append(_lay_bags_end.bind(per))
	todo.append_array(_steps)
	_steps = todo


func _lay_bag_run(w: Array, per: Array, wi: int) -> void :
	var pts: = PackedVector2Array()
	for e: Array in w[1]:
		pts.append(e[1])
	var mid: float = (float(w[1][0][0]) + float(w[1][w[1].size() - 1][0])) * 0.5
	var front: = absf(mid) < 78.0
	var courses: = 1 if int(w[0]) == 1 else (BAG_COURSES if front else BAG_SIDE_COURSES)
	var rows: = 2 if front else 1
	var arc: = TrenchBrush.arc_of(pts)
	var total: = arc[arc.size() - 1]
	if total < 0.35:
		return
	var legs: = maxi(1, ceili(total / BAG_LEG))
	var line: = PackedVector3Array()
	for k in legs + 1:
		var q: = TrenchBrush.point_at(pts, arc, minf(total * float(k) / float(legs), total - 0.001), 0.0)
		var o: = q - _into(q) * BAG_OUT
		line.append(Vector3(o.x - centre.x, 0.0, o.y - centre.z))
	for e: Array in BagWall.lay(line, courses, rows, plan.seed ^ (wi * 7919), false, _style):
		(per[int(e[0]) % per.size()] as Array).append([e[1], e[2]])
	_bag_lines.append([line, courses, rows])


func _lay_bags_end(per: Array) -> void :
	var ms: = TrenchBags.meshes_wall()

	var foot: = PackedVector3Array()
	var c: = _offset(plan.antenna) + Vector3(0.0, FLOOR_Y, 0.0)
	for q: Vector3 in [Vector3(-0.42, 0, -0.42), Vector3(0.42, 0, -0.42), Vector3(0.42, 0, 0.42), Vector3(-0.42, 0, 0.42)]:
		foot.append(c + plan.basis() * q)
	for e: Array in BagWall.lay(foot, 2, 1, plan.seed ^ 1914, true, _style):
		(per[int(e[0]) % ms.size()] as Array).append([e[1], e[2]])
	var mat: = TrenchBags.material_own()
	for i in ms.size():
		var xs: Array = per[i]
		if xs.is_empty():
			continue
		var g: = _mm(_root, "Bags%d" % i, ms[i], xs, true)
		g.material_override = mat
		_held(g)
		_bags.append(g)


var _bag_lines: Array = []
var _bags: Array[MultiMeshInstance3D] = []

var _scope_deg: = 0.0



func _scope_at(slots: Array) -> float:
	var best: = 0.0
	var best_s: = - INF
	var deg: = -24.0
	while deg <= 24.0:
		var q: = plan.w2(OutpostPlan.dir_at(deg) * plan.radius(deg))
		var near: = 9.0
		for s: Array in slots:
			near = minf(near, (s[1] as Vector2).distance_to(q))
		var score: = minf(near, 1.15) - absf(deg) * 0.012
		if score > best_s:
			best_s = score
			best = deg
		deg += 4.0
	return best




func _gun_bags(site: Dictionary, per: Array, k: int) -> void :
	var pv: Vector3 = site.pivot
	var out: Vector3 = site.out
	var along: = out.cross(Vector3.UP).normalized()
	var at: = Vector3(pv.x - centre.x, 0.0, pv.z - centre.z)
	var d: = MgNest.lip_pivot_d()
	var z0: = - d + MgNest.CHEEK_Z0
	var x: = (MgNest.CHEEK_IN + MgNest.CHEEK_OUT) * 0.5
	var lines: Array = []
	for s: float in [-1.0, 1.0]:
		var a: = at + along * (x * s) + out * z0
		var b: = at + along * (x * s) + out * MgNest.CHEEK_Z1
		lines.append([PackedVector3Array([a, b]), 0.0])
		var hi: = at + along * (x * s) + out * (MgNest.cheek_high_z(d) + 0.12)
		lines.append([PackedVector3Array([a, hi]), BagWall.RISE])
	var fz: = (MgNest.FRONT_Z.x + MgNest.FRONT_Z.y) * 0.5
	lines.append([PackedVector3Array([at - along * (MgNest.FRONT_HALF + 0.06) + out * fz, 
		at + along * (MgNest.FRONT_HALF + 0.06) + out * fz]), 0.0])

	var fl: = at - out * (d + TrenchRuns.FLOOR_POST)
	lines.append([PackedVector3Array([fl - along * 0.55, fl + along * 0.55]), FLOOR_Y - 0.015])
	for i in lines.size():
		var ln: PackedVector3Array = lines[i][0]
		for j in ln.size():
			ln[j].y = float(lines[i][1])
		for e: Array in BagWall.lay(ln, 1, 1, plan.seed ^ (11008 + k * 16 + i), false, _style):
			(per[int(e[0]) % per.size()] as Array).append([e[1], e[2]])




func _lay_wire() -> void :
	var mat: = HescoFob.wire_mat()
	var rows: = [[], [], [], []]
	var seg: = 3.0
	_find_wire_roads()
	for pass_i in 2:
		var arc_deg: = OutpostPlan.WIRE_ARC if pass_i == 0 else 56.0
		var out: = OutpostPlan.WIRE_OUT if pass_i == 0 else OutpostPlan.WIRE_OUT_2
		var pts: = PackedVector2Array()
		var n: = 64
		for i in n + 1:
			var deg: = lerpf( - arc_deg, arc_deg, float(i) / float(n))
			pts.append(OutpostPlan.dir_at(deg) * (plan.radius(deg) + out))
		var arc: = TrenchBrush.arc_of(pts)
		var total: = arc[arc.size() - 1]
		var count: = maxi(1, roundi(total / seg))
		var each: = total / float(count)
		for i in count:
			var a: = TrenchBrush.point_at(pts, arc, each * float(i), 0.0)
			var b: = TrenchBrush.point_at(pts, arc, minf(each * float(i + 1), total - 0.001), 0.0)
			var wa: = plan.w2(a)
			var wb: = plan.w2(b)
			var d: = wb - wa
			var length: = d.length()
			if length < 0.4:
				continue
			d /= length
			var mid: = (wa + wb) * 0.5
			if not _wire_fits(mid):
				continue
			var h: = hash(Vector2i(roundi(mid.x * 4.0), roundi(mid.y * 4.0)))
			var yaw: = atan2( - d.y, d.x) + float((h >> 4) % 100 - 50) * 0.0012
			var basis: = Basis(Vector3.UP, yaw + (PI if (h >> 9) % 2 == 1 else 0.0))\
			* Basis.from_scale(Vector3(length / 3.2 + 0.03, 1.0, 1.0))
			var v: = absi(h) % 4
			var xf: = Transform3D(basis, Vector3(mid.x - centre.x, 0.0, mid.y - centre.z))
			(rows[v] as Array).append([xf, Color(0, 0, 0, 0)])
			_wire.append({"v": v, "i": (rows[v] as Array).size() - 1, "at": mid, "dir": d, "len": length, "cut": false, "box": -1})
	for v in 4:
		var m: = HescoFob.part("wire_ground_%d" % v)
		var g: = _mm(_root, "Wire%d" % v, m, rows[v], false)
		if g != null:
			g.material_override = mat
			_held(g)
		_wire_mms.append(g)


var _wire_mms: Array = []




func _wire_fits(p: Vector2) -> bool:
	var tr: = _trench()
	if tr == null:
		return true
	for e: Array in _wire_roads:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, e[0], e[1])) < float(e[2]):
			return false
	if tr.runs != null and tr.runs.sdf(p.x, p.y) < WIRE_OFF:
		return false
	if link != null and link.off_line(p) < WIRE_OFF + 0.9:
		return false
	return not tr.blocked_at(Vector3(p.x, 0.0, p.y), 0.5)




var _wire_roads: Array = []

const FOOT_W: = 2.6


func _find_wire_roads() -> void :
	_wire_roads.clear()
	var arena = game.get("arena")
	var tp = arena.get("plan") if arena != null else null
	if tp == null:
		return
	var box: = Rect2(centre.x, centre.z, 0.0, 0.0).grow(OutpostPlan.REACH + 2.0)
	for r: TownPlan.Road in tp.roads:
		var far: = r.width * 0.5 + 0.7
		if not box.intersects(Rect2(r.a, Vector2.ZERO).expand(r.b).grow(far)):
			continue
		if r.kind == TownPlan.Road.Kind.PATH and ( not r.drawn or r.width <= FOOT_W):
			continue
		_wire_roads.append([r.a, r.b, far])



const WIRE_OFF: = 1.5



func _clear_wire() -> void :
	var tr: = _trench()
	if tr == null or tr.runs == null:
		return
	var dirty: = PackedInt32Array()
	var opened: Array = []
	var arena = game.get("arena")
	for w: Dictionary in _wire:
		if bool(w.cut):
			continue
		var p: Vector2 = w.at
		var d: Vector2 = w.dir
		var half: = float(w.len) * 0.5
		var near: = INF
		for t in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			var q: = p + d * half * float(t)
			near = minf(near, tr.runs.sdf(q.x, q.y))
		if near > 0.35:
			continue
		_cut_coil(w)
		if int(w.box) >= 0 and arena != null:
			dirty.append(int(w.box))
			opened.append(arena.remove_box(int(w.box)))
			_boxes.erase(int(w.box))
			w.box = -1
	if not dirty.is_empty() and game.has_method("_after_geometry_change"):
		game._after_geometry_change(dirty, opened)


func _cut_coil(w: Dictionary) -> void :
	w.cut = true
	var g = _wire_mms[int(w.v)] if int(w.v) < _wire_mms.size() else null
	if g != null and is_instance_valid(g):
		(g as MultiMeshInstance3D).multimesh.set_instance_transform(int(w.i), Transform3D(Basis().scaled(Vector3.ONE * 0.0001), 
			Vector3(0.0, -5.0, 0.0)))




func _lay_small() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = plan.seed ^ 23130
	var mx: = -1.0 if plan.mirror else 1.0

	var rows: = {}
	var put: = func(name: String, deg: float, inset: float, yaw: = 0.0, y: = 0.0, tilt: = 0.0, k: = 1.0) -> void :
		if _open_at(deg, 0.75):
			return
		var r: float = plan.radius(deg) - inset
		var l: = OutpostPlan.dir_at(deg) * r
		var q: = plan.w2(l)
		var into: = _into(plan.w2(OutpostPlan.dir_at(deg) * plan.radius(deg)))
		var b: = Basis(Vector3.UP, atan2(into.x, into.y) + yaw) * Basis(Vector3.RIGHT, tilt)
		if not rows.has(name):
			rows[name] = []
		(rows[name] as Array).append([Transform3D(b.scaled(Vector3.ONE * k), Vector3(q.x - centre.x, FLOOR_Y + y, q.y - centre.z)), 
			Color(rng.randf(), 0.0, 0.1, 0.0)])
	var radio: = 118.0 * mx
	var tools: = -126.0 * mx
	put.call("bench_0", radio, 0.46)
	put.call("radio_0", radio, 0.44, rng.randf_range(-0.12, 0.12), 0.462)
	put.call("lantern_0", radio + 8.5 * mx, 0.44, 0.0, 0.462)
	put.call("board_0", radio + 19.0 * mx, 0.3, 0.0, 0.0)
	put.call("roll_0", radio - 22.0 * mx, 0.42, rng.randf_range(-0.2, 0.2))
	put.call("shovel_0", tools, 0.22, rng.randf_range(-0.2, 0.2), 0.0, -0.16)
	put.call("shovel_0", tools + 5.0 * mx, 0.21, rng.randf_range(-0.4, 0.2), 0.0, -0.14)
	put.call("pick_0", tools - 5.5 * mx, 0.22, rng.randf_range(-0.3, 0.3), 0.0, -0.15)
	put.call("bucket_0", tools - 11.0 * mx, 0.42, rng.randf() * TAU)
	put.call("stove_0", tools + 15.0 * mx, 0.95, rng.randf() * TAU)
	put.call("roll_0", tools + 24.0 * mx, 0.4, rng.randf_range(-0.2, 0.2), 0.0)
	put.call("ladder_0", 96.0 * mx, 0.33, 0.0, 0.0, -0.2)
	put.call("ladder_0", -93.0 * mx, 0.33, 0.0, 0.0, -0.2)
	put.call("jerry_0", tools + 33.0 * mx, 0.36, rng.randf_range(-0.3, 0.3))
	put.call("jerry_0", tools + 39.0 * mx, 0.4, rng.randf_range(-0.3, 0.5))
	put.call("reel_0", radio - 11.0 * mx, 0.95, rng.randf_range(-0.5, 0.5))

	put.call("scope_0", _scope_deg, 0.78, rng.randf_range(-0.2, 0.2))
	put.call("can_0", _scope_deg + 13.0, 0.3, rng.randf_range(-0.2, 0.2))
	for s: Dictionary in _gun_sites:
		var gd: float = s.deg
		var side: = signf(gd) if gd != 0.0 else 1.0
		put.call("can_0", gd + 13.0 * side, 0.32, rng.randf_range(-0.12, 0.12))
		put.call("can_1", gd + 17.5 * side, 0.33, rng.randf_range(-0.15, 0.15))
		put.call("can_1", gd + 15.0 * side, 0.33, rng.randf_range(-0.3, 0.3), 0.212)
		var pv: Vector3 = s.pivot
		var ov: Vector3 = s.out
		var al: = ov.cross(Vector3.UP).normalized()
		if not rows.has("brass_0"):
			rows["brass_0"] = []
		(rows["brass_0"] as Array).append([Transform3D(Basis(Vector3.UP, atan2(ov.x, ov.z) + rng.randf_range(-0.4, 0.4)), 
			Vector3(pv.x - centre.x, 0.015, pv.z - centre.z) + al * 0.62 - ov * 0.25), Color(rng.randf(), 0.0, 0.0, 0.0)])
	for name: String in rows:
		var g: = _mm(_root, name, part(name, _style), rows[name], true)
		if g != null:
			g.visible = false
			_small.append(g)
	for e: Array in rows.get("lantern_0", []):
		_lamp((e[0] as Transform3D).origin + Vector3(0.0, 0.145, 0.0), 0.75, 3.4)
	for e: Array in rows.get("stove_0", []):
		_lamp((e[0] as Transform3D).origin + Vector3(0.0, 0.56, 0.0), 1.0, 3.8)



func _lamp(at: Vector3, energy: float, reach: float) -> void :
	var l: = OmniLight3D.new()

	l.set_script(DOUSED)
	l.light_color = Color(1.0, 0.7, 0.36)
	l.light_energy = energy
	l.omni_range = reach
	l.omni_attenuation = 1.3
	l.shadow_enabled = false
	l.visible = false
	_root.add_child(l)
	l.position = at
	var flame: = MeshInstance3D.new()
	var sm: = SphereMesh.new()
	sm.radius = 0.026
	sm.height = 0.075
	sm.radial_segments = 6
	sm.rings = 3
	flame.mesh = sm
	var m: StandardMaterial3D = _mats.get("flame")
	if m == null:
		m = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.8, 0.46)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.66, 0.3)
		m.emission_energy_multiplier = 2.4
		_mats["flame"] = m
	flame.material_override = m
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flame.visible = false
	_root.add_child(flame)
	flame.position = at
	_lamps.append([l, flame, energy])


var _lamps: Array = []
var _dark: = -1.0


func _lamps_now() -> void :
	var lit: bool = built and not ruin and _span_small and _dark > 0.2
	for e: Array in _lamps:
		if not is_instance_valid(e[0]):
			continue
		(e[0] as OmniLight3D).visible = lit
		(e[0] as OmniLight3D).light_energy = float(e[2]) * clampf(_dark, 0.0, 1.0)
		(e[1] as MeshInstance3D).visible = lit



func _open_at(deg: float, metres: float) -> bool:
	var q: = plan.w2(OutpostPlan.dir_at(deg) * plan.radius(deg))
	for m: Array in _mouths:
		if (m[0] as Vector2).distance_to(q) < metres:
			return true
	var d: = OutpostPlan.dir_at(deg)
	var o: = plan.w2(d * (plan.radius(deg) + 0.9))
	var tr: = _trench()
	return tr != null and tr.runs != null and tr.runs.sdf(o.x, o.y) < -0.1






func show_build(frac: float) -> void :
	_frac = frac
	if built:
		return
	if not _laid:
		if dug():
			_lay()
			if _site_root != null and is_instance_valid(_site_root):
				_site_root.visible = false
		return
	if not _steps.is_empty():
		return
	var t: = clampf((frac - CUT_AT) / (1.0 - CUT_AT), 0.0, 1.0)
	for g in _timber:
		if is_instance_valid(g):
			_share(g as MultiMeshInstance3D, clampf(t / 0.5, 0.0, 1.0))
	for g in _bags:
		_share(g, clampf((t - 0.35) / 0.4, 0.0, 1.0))
	for g in _wire_mms:
		_share(g, clampf((t - 0.6) / 0.3, 0.0, 1.0))
	if _antenna != null:
		_antenna.visible = t > 0.85
	for g in _small:
		g.visible = t > 0.9 and _span_small


static func _share(g: MultiMeshInstance3D, k: float) -> void :
	if g == null or not is_instance_valid(g):
		return
	g.multimesh.visible_instance_count = int(round(k * float(g.multimesh.instance_count)))



func raise() -> void :
	if built:
		return
	built = true
	_lay(true)
	for g in _timber:
		if is_instance_valid(g):
			_share(g as MultiMeshInstance3D, 1.0)
	for g in _bags:
		_share(g, 1.0)
	for g in _wire_mms:
		_share(g, 1.0)
	if _antenna != null:
		_antenna.visible = true
	_apply_span()
	_register()
	_raise_guns()
	if fob != null:
		fob.ammo = float(START_CRATES)
	_crates_shown = -1
	poll_stock(float(START_CRATES))



func _raise_guns() -> void :
	if game == null or not game.has_method("build_mg_nest"):
		return
	for s: Dictionary in _gun_sites:
		var have: = false
		for g in guns:
			if is_instance_valid(g) and (g.global_position as Vector3).distance_to(s.pivot) < 0.8:
				have = true
		if have:
			continue
		var n = game.build_mg_nest(s.pivot, team, s.out, s.out)
		if n != null:
			guns.append(n)
			_dress_gun(n)


func _dress_gun(n: Node) -> void :
	for c in n.get_children():
		if String(c.name).begins_with("LipBags"):
			(c as Node3D).visible = false


func _register() -> void :
	var arena = game.get("arena") if game != null else null
	if arena == null:
		return
	var solid: = {"walk": true, "slots": false, "dress": false, "fixed": true, "sight": false, "body": false}

	for w: Array in _bag_lines:
		var line: PackedVector3Array = w[0]
		var h: = BagWall.height(int(w[1]))
		var t: = BagWall.thick(int(w[2]))
		for i in line.size() - 1:
			var a: = line[i]
			var b: = line[i + 1]
			var d: = b - a
			_add(arena, (a + b) * 0.5, Vector3(absf(d.x) + t * 0.8, h, absf(d.z) + t * 0.8), solid)
	for w: Dictionary in _wire:
		var dir: Vector2 = w.dir
		var ln: = float(w.len)
		w.box = _add(arena, Vector3((w.at as Vector2).x - centre.x, 0.0, (w.at as Vector2).y - centre.z), 
			Vector3(absf(dir.x) * ln + absf(dir.y) * 0.7 + 0.05, 0.55, absf(dir.y) * ln + absf(dir.x) * 0.7 + 0.05), solid)

	_add(arena, _offset(plan.stack), Vector3(1.0, 0.5, 1.0), solid)
	_body(_offset(plan.stack) + Vector3(0.0, FLOOR_Y + 0.4, 0.0), Vector3(0.94, 0.8, 0.84), 
		plan.basis() * Basis(Vector3.UP, plan.stack_yaw))
	_body(_offset(plan.antenna) + Vector3(0.0, FLOOR_Y + 0.35, 0.0), Vector3(0.95, 0.7, 0.95), plan.basis())
	_add(arena, _offset(plan.antenna), Vector3(1.0, 0.5, 1.0), solid)


func _add(arena, local_mid: Vector3, size: Vector3, opts: Dictionary) -> int:
	var at: = Vector3(centre.x + local_mid.x, 0.0, centre.z + local_mid.z)
	var id: int = arena.add_box(at, size, null, opts)
	if id >= 0:
		_boxes.append(id)
		_rects.append(Rect2(at.x - size.x * 0.5, at.z - size.z * 0.5, size.x, size.z))
	return id


func _body(at: Vector3, size: Vector3, basis: Basis) -> void :
	var b: = StaticBody3D.new()
	b.collision_layer = Soldier.LAYER_WORLD
	b.collision_mask = 0
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	_root.add_child(b)
	b.transform = Transform3D(basis, at)
	_bodies.append(b)




func nav_blocks() -> Array:
	if not _laid and not ruin:
		return []
	if _veh_rects.is_empty():
		var z: = - OutpostPlan.PIT_MAX
		while z < OutpostPlan.PIT_MAX:
			var lo: = INF
			var hi: = - INF
			var x: = - OutpostPlan.PIT_MAX
			while x <= OutpostPlan.PIT_MAX:
				if plan.sdf(plan.local_of(Vector3(centre.x + x, 0.0, centre.z + z + SLICE * 0.5))) < HULL_OFF:
					lo = minf(lo, x)
					hi = maxf(hi, x)
				x += 0.4
			if hi > lo:
				_veh_rects.append({"veh_only": Rect2(centre.x + lo, centre.z + z, hi - lo, SLICE)})
			z += SLICE
	return _veh_rects


const SLICE: = 1.2

const HULL_OFF: = 1.4
var _veh_rects: Array = []


static func nav_blocks_all(g: Node) -> Array:
	var out: Array = []
	for o in live:
		if o != null and o.game == g:
			out.append_array(o.nav_blocks())
	return out





func poll_stock(crates: float) -> void :
	if absf(NightLight.dark_now - _dark) > 0.04 and not _lamps.is_empty():
		_dark = NightLight.dark_now
		_lamps_now()
	if not built or ruin or _crates == null:
		return
	var n: = clampi(int(floor(crates + 0.001)) - landed, 0, MAX_CRATES)
	if n == _crates_shown:
		return
	_crates_shown = n
	_crates.multimesh.visible_instance_count = n


func crates_shown() -> int:
	return maxi(_crates_shown, 0)



func wants() -> bool:
	return built and not ruin and fob != null and fob.ammo <= float(MAX_CRATES) - 1.0




func tick(delta: float) -> void :
	if ruin:
		return
	if link != null and not link.through and link.sid != 0:
		_link_t -= delta
		if _link_t <= 0.0:
			_link_t = 0.5
			if link.done():
				link.through = true
				if runners != null and runners.has_method("dug_through"):
					runners.call("dug_through", link)
	if runners != null:
		runners.tick(delta)


var _link_t: = 0.0



static func tick_all(g: Node, delta: float) -> void :
	var t: int = g.call(&"_prof_begin") if g.has_method(&"_prof_begin") else 0
	for o in live:
		if o != null and o.game == g:
			o.tick(delta)
	if t != 0:
		g.call(&"_prof_end", &"outposts", t)






static func set_view_span(span: float) -> void :
	for o in live:
		if o == null:
			continue
		var sm: bool = span < SPAN_SMALL
		var tb: bool = span < SPAN_TIMBER
		if sm != o._span_small or tb != o._span_timber:
			o._span_small = sm
			o._span_timber = tb
			o._apply_span()


func _apply_span() -> void :
	if not _laid:
		return
	var up: = built or _frac > CUT_AT
	for g in _timber:
		if is_instance_valid(g):
			g.visible = _span_timber and up
	for g in _small:
		if is_instance_valid(g):
			g.visible = _span_small and (built or _frac > 0.94)
	if block != null and is_instance_valid(block):
		block.visible = _span_timber
	_far_meshes()
	_lamps_now()




func _far_meshes() -> void :
	var c: = part("crate" if _span_small else "crate_far", _style)
	if c != null and _crates != null and is_instance_valid(_crates) and _crates.multimesh.mesh != c:
		_crates.multimesh.mesh = c
	if _ant_mi == null or not is_instance_valid(_ant_mi):
		return
	var a: = HescoFob.part("antenna") if _span_small else part("antenna_far", _style)
	if a == null or _ant_mi.mesh == a:
		return
	_ant_mi.mesh = a
	var mats: = HescoFob.antenna_mats(_style)
	for s in mini(a.get_surface_count(), mats.size()):
		_ant_mi.set_surface_override_material(s, mats[s])





static func on_cut(g: Node, r: Rect2) -> void :
	for o in live:
		if o == null or o.game != g or not o._laid:
			continue
		if o.plan.rect().intersects(r):
			o._relay_owed = true
			o._clear_wire()

	if Net.puppet():
		for o in live:
			if o != null and o.game == g and not o._laid and not o.built and o._owed.size == Vector2.ZERO\
			and o.plan.rect().intersects(r) and o.dug():
				o._owe_ground()



static func pump(g: Node) -> bool:
	for o in live:
		if o == null or o.game != g:
			continue
		if o._owed.size != Vector2.ZERO:
			o._owed_n -= 1
			if o._owed_n <= 0:
				var r: Rect2 = o._owed
				o._owed = Rect2()
				if g.has_method("rebuild_terrain_near"):
					var tg: int = o._pb()
					g.rebuild_terrain_near(r, true)
					o._pe(&"op_ground", tg)
			return true
		if not o._steps.is_empty():
			var t: int = o._pb()
			var st: Callable = o._steps.pop_front()
			st.call()
			o._pe(StringName("op" + String(st.get_method())), t)
			if o._steps.is_empty():
				o._apply_span()
				o.show_build(o._frac)
			return true
		if o._root == null or not is_instance_valid(o._root):
			continue
		if o._relay_owed:
			o._relay_owed = false
			o._lay_walls()
			o._apply_span()
			return true
	return false





static func blast_all(g: Node, at: Vector3, radius: float, power: float, ramming: bool) -> Array:
	var out: Array = []
	if ramming or radius <= 0.0 or power <= 0.0:
		return out
	for o in live:
		if o == null or o.game != g or not o.built:
			continue
		if absf(at.x - o.centre.x) > OutpostPlan.REACH + radius or absf(at.z - o.centre.z) > OutpostPlan.REACH + radius:
			continue
		o._blast(at, radius, out)
	return out


func _blast(at: Vector3, radius: float, out: Array) -> void :
	if at.y > 2.0 or at.y < -2.0:
		return
	var arena = game.get("arena")
	for w: Dictionary in _wire:
		if bool(w.cut):
			continue
		if (w.at as Vector2).distance_to(Vector2(at.x, at.z)) < radius * 0.45 + 0.6:
			_cut_coil(w)
			if int(w.box) >= 0 and arena != null:
				var gone: Rect2 = arena.remove_box(int(w.box))
				_boxes.erase(int(w.box))
				out.append({"box": int(w.box), "rect": gone})
				w.box = -1



func set_integrity(frac: float) -> void :
	if not built:
		return
	if frac <= 0.5 and not antenna_down:
		drop_antenna()
	_scorch(clampf((0.75 - frac) / 0.75, 0.0, 1.0) * 0.6)


func _scorch(k: float) -> void :
	for g in _timber:
		if not is_instance_valid(g) or not (g is MultiMeshInstance3D):
			continue
		var mm: = (g as MultiMeshInstance3D).multimesh
		for i in mm.instance_count:
			var c: = mm.get_instance_custom_data(i)
			c.g = k * (0.5 + 0.5 * fposmod(c.r * 7.7, 1.0))
			mm.set_instance_custom_data(i, c)


func drop_antenna() -> void :
	if antenna_down or _antenna == null:
		return
	antenna_down = true
	var stays = _antenna.get_meta(&"stays", null)
	if stays is Node3D and is_instance_valid(stays):
		(stays as Node3D).visible = false
		_small.erase(stays)
	var away: = _offset(plan.antenna)
	away.y = 0.0
	if away.length() < 0.1:
		away = Vector3.RIGHT
	away = away.normalized()
	var axis: = Vector3.UP.cross(away).normalized()
	var from: = Basis(Vector3.UP, _antenna.rotation.y)
	var to: = Basis(axis, deg_to_rad(79.0)) * from
	var tw: = _antenna.create_tween()
	tw.tween_method(_tilt.bind(from.get_rotation_quaternion(), to.get_rotation_quaternion()), 0.0, 1.0, 1.2)
	tw.tween_callback(_landed.bind(centre + _offset(plan.antenna) + away * HescoFob.ANTENNA_REACH * ANTENNA_K))


func _tilt(t: float, q0: Quaternion, q1: Quaternion) -> void :
	if _antenna != null and is_instance_valid(_antenna):
		_antenna.transform.basis = Basis(q0.slerp(q1, t * t)).scaled(Vector3.ONE * ANTENNA_K)


func _landed(tip: Vector3) -> void :
	if game != null and game.has_method("spawn_dust") and _root != null:
		game.spawn_dust(Vector3(tip.x, 0.2, tip.z), Vector3.UP, 7, 1.4, 2.4)





func release(shelled: bool) -> void :
	if runners != null:
		runners.shutdown()
		runners = null
	if link != null:
		link.post_gone()
	if not shelled or not built:
		dispose()
		return
	ruin = true
	drop_antenna()
	if _crates != null:
		_crates.multimesh.visible_instance_count = 0
	_crates_shown = 0
	_scorch(1.0)
	_lamps_now()
	for b in _bodies:
		if is_instance_valid(b):
			b.queue_free()
	_bodies.clear()
	fob = null


func dispose() -> void :
	if block != null and is_instance_valid(block):
		block.queue_free()
	block = null
	var dirty: = PackedInt32Array()
	var opened: Array = []
	var arena = game.get("arena") if game != null else null
	if arena != null:
		for id in _boxes.duplicate():
			dirty.append(id)
			opened.append(arena.remove_box(id))
	_boxes.clear()
	_rects.clear()

	for n in guns:
		if is_instance_valid(n):
			if n.has_method("dismount"):
				n.dismount()
			n.queue_free()
	guns.clear()
	if game != null and game.has_method("_after_geometry_change") and not dirty.is_empty():
		game._after_geometry_change(dirty, opened)
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	live.erase(self)




func unlink() -> void :
	block = null
	if link != null:
		link.post = null
		link.to = null
		link = null
	runners = null
	guns.clear()
	_steps.clear()
	live.erase(self)



static func clear_in(g: Node, rect: Rect2) -> void :
	for o in live.duplicate():
		if o != null and o.game == g and o.ruin and o.plan.rect().intersects(rect):
			o.dispose()





static func at(g: Node, p: Vector3, grow: = 0.0) -> Outpost:
	for o in live:
		if o != null and o.game == g and not o.ruin and o.plan.covers(p, grow):
			return o
	return null



func words() -> String:
	var out: = "%d/%d CRATES" % [int(floor((fob.ammo if fob != null else 0.0) + 0.001)), MAX_CRATES]
	if link != null:
		out += "  " + link.words()
	if runners != null:
		out += "  " + runners.words()
	if block != null and is_instance_valid(block) and not block.up and block.blown:
		out += "  " + block.words()
	return out


func root() -> Node3D:
	return _root



func counts() -> Dictionary:
	var out: = {"panels": 0, "posts": 0, "bags": 0, "wire": 0, "mouths": _mouths.size() / 2, "guns": guns.size()}
	if _wall_root != null and is_instance_valid(_wall_root):
		for g in _wall_root.get_children():
			var n: int = (g as MultiMeshInstance3D).multimesh.instance_count
			if String(g.name).begins_with("post"):
				out.posts += n
			elif not String(g.name).begins_with("cap"):
				out.panels += n
	for g in _bags:
		out.bags += g.multimesh.instance_count
	for w: Dictionary in _wire:
		if not bool(w.cut):
			out.wire += 1
	return out
