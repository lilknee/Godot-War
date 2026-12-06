class_name Tower
extends Node3D
















































const MODEL: = "res://Assets/defences/lowpoly/tower.glb"



const BODY: = 4.3



const SHAFT: = BODY + 2.0 * 0.16


const TOP: = 5.5
const STUB_LEN: = 2.3
const STUB_T: = 0.56
const STUB_H: = 1.55

const LADDER_STAND: = 0.4



const LADDER_REACH: = 1.4



const BAG_D: = 0.42
const BAG_H: = 0.22
const BAG_COURSES: = 4

const GAP_W: = 1.05


const GROUND_RING: = 1.2









const BUILD_WORK: = 300.0
const BUILD_CREW: = 4
const BUILD_CALL: = 30.0








const HP: = 14.0
const DAMAGE_MIN: = 1.2


const HIT_GAP: = 0.35

const STAGE_AT: = [0.66, 0.33]

const COLLAPSE_RADIUS: = 7.5
const COLLAPSE_DAMAGE: = 42.0






const RISE: = 0.9
const OVERSHOOT: = 1.35

const SHOW_HZ: = 12.0

const DEBRIS_LIE: = 5.5
const DEBRIS_SINK: = 2.2
const GRAVITY: = 16.0

const RUBBLE_PER_SIDE: = 4



var game: Node = null
var team: = 0
var built: = false



var fallen: = false
var has_upper: = false
var upper_y: = 0.0
var stair_foot: = Vector3.ZERO
var stair_head: = Vector3.ZERO
var centre: = Vector3.ZERO
var rect: = Rect2()
var focus_floor: = 1
var windows: Array = []
var doors: Array = []

var hp: = HP
var stage: = 0
var hit_at: = -999.0
var site_cell: = Vector2i(-9999, -9999)
var _preview: = false

var _model: Node3D = null

var _parts: Array = []
var _markers: = {}
var _slots: Array[CoverPoint] = []
var _boxes: Array[int] = []
var _phys: StaticBody3D = null
var _scaffold: Node3D = null
var _scaffold_lifts: = -1
var _shown: = -1.0
var _show_t: = 0.0

var _debris: Array = []
var _rubble: Node3D = null
var _rng: = RandomNumberGenerator.new()
var _ladder_top: = Vector3.ZERO
var _lip_y: = 0.0


var _on_ladder: Node = null







static func placement_error(g: Node, at: Vector3, in_team: int) -> String:
	if g == null or g.arena == null or g.trench == null:
		return "NO GROUND"
	var trench: TrenchNet = g.trench
	var half: float = g.arena.half - 6.0
	if absf(at.x) > half or absf(at.z) > half:
		return "OFF MAP"
	var r: = footprint(at, 0.0).grow(1.0)
	if not g.arena.ground_free(r, 0.0):
		return "NO ROOM"
	var point_why: = CapturePoints.ground_error(g, at, maxf(r.size.x, r.size.y) * 0.5)
	if point_why != "":
		return point_why
	var graded = g.arena.get("way")
	if graded != null and graded.live()\
	and graded.covers(Vector2(at.x, at.z), maxf(r.size.x, r.size.y) * 0.5):
		return "ON THE ROAD"
	if trench.on_carve(at):
		return "TOO NEAR A PIT"
	for p in g.pits:
		if is_instance_valid(p) and (p as TankPit).carve.grow(2.0).intersects(r):
			return "TOO NEAR A PIT"
	for t in g.get("towers"):
		if is_instance_valid(t) and (t as Tower).rect.grow(3.0).intersects(r):
			return "TOO NEAR ANOTHER TOWER"
	var live: = r.grow(-0.5)
	for b in g.arena.boxes:
		if b.dead:
			continue
		var bc: Vector3 = b.center
		var bs: Vector3 = b.size
		if live.intersects(Rect2(bc.x - bs.x * 0.5, bc.z - bs.z * 0.5, bs.x, bs.z)):
			return "SOMETHING IN THE WAY"
	if not trench.can_place(trench.cell_of(at)):
		return "CANNOT BE BUILT HERE"
	return ""










static func footprint(at: Vector3, _yaw: float) -> Rect2:
	var along: = BODY - 0.1 + 2.0 * STUB_LEN
	var across: = TOP + 0.2
	along = maxf(along, TOP + 0.2)
	return Rect2(at.x - along * 0.5, at.z - across * 0.5, along, across)






func setup(g: Node, in_team: int, at: Vector3, preview: = false) -> void :
	game = g
	team = in_team
	_preview = preview
	global_position = Vector3(at.x, 0.0, at.z)
	rotation.y = 0.0
	_rng.seed = hash(Vector2(at.x, at.z))
	centre = global_position
	rect = footprint(global_position, 0.0)
	_load_model()
	if preview:
		_show(0.0)
		return
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.born(g, self)
	_stake()


func _stake() -> void :
	var trench: TrenchNet = game.trench if game != null else null
	if trench == null:
		_raise()
		return
	var here: Vector2i = trench.cell_of(global_position)



	here = trench.plan_site(here, team, {"tower": get_instance_id(), 
		"speed": TrenchNet.DIG_TIME / BUILD_WORK, 
		"crew": BUILD_CREW, "call": BUILD_CALL, "quiet": true}, TOP * 0.5)
	if here == TrenchNet.NONE:
		push_warning("[tower] site off the grid at %v -- raising immediately"
			%global_position)
		_raise()
		return
	site_cell = here
	_show(0.0)
	set_process(true)



func finish_now() -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, finish_now, [NetWorks.Ev.TOWER_OP, self, NetWorks.Op.FINISH])
		return
	var trench: TrenchNet = game.trench if game != null else null
	if trench != null and site_cell.x > -9000:
		trench.unplan(site_cell)
	site_cell = Vector2i(-9999, -9999)
	_raise()


func on_cell_built(_cell: Vector2i) -> void :
	site_cell = Vector2i(-9999, -9999)
	_raise()




func _raise() -> void :
	if built:
		return
	built = true
	_show(1.0)
	_drop_scaffold()
	has_upper = true
	upper_y = _marker("M_deck").y
	stair_foot = _marker("M_ladder_foot")
	stair_head = _marker("M_ladder_head")
	_ladder_top = _marker("M_ladder_top")
	_lip_y = _marker("M_lip").y
	_build_physics()
	_register()
	_make_slots()
	if game == null or _preview:
		return
	if game.arena != null and game.has_method("_after_geometry_change"):
		game.arena.settle_ground(_registered(), 0.8)
		game._after_geometry_change(PackedInt32Array(_boxes), [])
	if game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(rect.grow(TrenchNet.CELL), false)
	if game.has_method("on_sound"):
		game.on_sound(null, global_position, Game.Sfx.RESUPPLY, false)



func release() -> void :
	set_process(false)
	var trench: TrenchNet = game.trench if game != null else null
	if trench != null and site_cell.x > -9000:
		trench.unplan(site_cell)
	site_cell = Vector2i(-9999, -9999)
	_drop_slots()
	if game != null and game.arena != null:
		for id: int in _boxes:
			game.arena.remove_box(id)
	_boxes.clear()
	if _phys != null and is_instance_valid(_phys):
		_phys.queue_free()
	_phys = null


func _exit_tree() -> void :
	if game != null and is_instance_valid(game):
		var list = game.get("towers")
		if list != null:
			list.erase(self)




func _load_model() -> void :
	_model = Node3D.new()
	_model.name = "Model"
	add_child(_model)
	var ps: PackedScene = load(MODEL) if ResourceLoader.exists(MODEL) else null
	if ps == null:
		push_warning("[tower] %s is not on disk -- run tools/bake_tower.py" % MODEL)
		_fallback_model()
		return
	var root: = ps.instantiate()
	var kids: Array = root.get_children()
	for c in kids:
		c.owner = null
		root.remove_child(c)
		if c is MeshInstance3D:
			_model.add_child(c)
			_adopt_part(c)
		elif c is Node3D and String(c.name).begins_with("M_"):
			var m: Dictionary = {"pos": (c as Node3D).position}
			if c.has_meta("extras"):
				m["extras"] = c.get_meta("extras")
			_markers[String(c.name)] = m
			c.free()
		else:
			c.free()
	root.free()
	_parts.sort_custom( func(a, b): return a.order < b.order)










	var recipe: = {
		"base": "field_concrete", "stone": "tower", "stub": "tower", 
		"deck": "concrete", "cap": "concrete", "bag": "sandbag", 
		"ladder": "steel", "box": "olive", "mast": "steel", "crate": "crate", 
	}


	var plain: Array[MeshInstance3D] = []
	for p in _parts:
		var mi: MeshInstance3D = p.node
		var m: Mesh = mi.mesh
		var n: = String(mi.name)
		var key: String = recipe.get(p.group, "")
		if p.group == "light":
			key = "" if n.ends_with("glass") else "steel"
		elif p.group == "mast" and n.ends_with("dish"):
			key = "dish"
		elif p.group == "bag" and n.ends_with("_b"):


			key = "sandbag_2"
		if key == "":
			plain.append(mi)
		for s in m.get_surface_count():
			if key != "":
				mi.set_surface_override_material(s, StructureMat.mat(key))
				continue
			var mat: = m.surface_get_material(s)
			if mat is StandardMaterial3D and p.group == "banner" and n.ends_with("cloth"):
				var own: = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				own.albedo_color = Color(0.12, 0.24, 0.8) if team == 0\
				else Color(0.76, 0.15, 0.12)
				mi.set_surface_override_material(s, own)
	for mi in plain:
		SnowCap.apply(mi, StructureMat.winter)


func _adopt_part(mi: MeshInstance3D) -> void :
	var n: = String(mi.name)
	var bits: = n.split("_")
	if bits.size() < 2 or not bits[0].is_valid_int():
		return
	var ab: AABB = mi.mesh.get_aabb()
	_parts.append({
		"node": mi, "order": int(bits[0]), "group": bits[1], 
		"rest": mi.transform, "base_y": ab.position.y, "top_y": ab.end.y, 
		"seated": false, "size": ab.size, "mid": ab.get_center(), 
	})





func _fallback_model() -> void :
	var mat: = StructureMat.mat("masonry")
	var batch: = BoxBatch.new()
	batch.add(Vector3(0.0, 2.9, 0.0), Vector3(BODY, 5.8, BODY), mat)
	batch.add(Vector3(0.0, 5.3, 0.0), Vector3(TOP, 1.0, TOP), mat)
	batch.add(Vector3(0.0, 6.2, 0.0), Vector3(TOP, 0.7, TOP), StructureMat.mat("sandbag"))
	batch.add(Vector3(0.0, 3.5, TOP * 0.5 + 0.3), Vector3(0.5, 7.0, 0.1), StructureMat.mat("steel"))
	batch.flush(_model)
	_markers = {
		"M_deck": {"pos": Vector3(0.0, 5.8, 0.0)}, 
		"M_ladder_foot": {"pos": Vector3(0.0, 0.0, 3.5)}, 
		"M_ladder_top": {"pos": Vector3(0.0, 5.8, 3.5)}, 
		"M_ladder_head": {"pos": Vector3(0.0, 5.8, 1.4)}, 
		"M_lip": {"pos": Vector3(0.0, 6.68, 0.0)}, 
	}
	for i in 6:
		var a: = TAU * float(i) / 6.0
		_markers["M_slot_%02d" % i] = {"pos": Vector3(cos(a) * 1.2, 5.8, sin(a) * 1.2), 
			"extras": {"normal_x": - cos(a), "normal_y": - sin(a)}}



func _marker(name: String) -> Vector3:
	if not _markers.has(name):
		return global_position
	return to_global((_markers[name] as Dictionary).pos)




func ladder_foot() -> Vector3:
	return stair_foot if built else _marker("M_ladder_foot")


func ladder_top() -> Vector3:
	return _ladder_top if built else _marker("M_ladder_top")


func ladder_head() -> Vector3:
	return stair_head if built else _marker("M_ladder_head")




func ladder_line() -> Dictionary:
	var foot: = ladder_foot()
	var head: = ladder_head()
	var toward: = head - foot
	toward.y = 0.0
	toward = toward.normalized() if toward.length_squared() > 0.001 else Vector3.FORWARD
	return {"at": foot + toward * LADDER_STAND, "toward": toward, 
		"across": toward.cross(Vector3.UP)}








func claim_ladder(who: Node) -> bool:
	if _on_ladder == who:
		return true


	if _on_ladder == null or not is_instance_valid(_on_ladder)\
	or not _on_ladder.traversing_ladder()\
	or _on_ladder.get("dead") == true or _on_ladder.get("downed") == true\
	or _on_ladder.ladder_progress() > 0.66:
		_on_ladder = who
		return true
	return false


func release_ladder(who: Node) -> void :
	if _on_ladder == who:
		_on_ladder = null





func ladder_leg(a: Vector3, b: Vector3) -> Dictionary:
	if not built or fallen:
		return {}
	var foot: = ladder_foot()
	var head: = ladder_head()
	var fa: = Vector2(a.x - foot.x, a.z - foot.z).length()
	var hb: = Vector2(b.x - head.x, b.z - head.z).length()
	if fa < 1.3 and hb < 1.3 and b.y > upper_y - 1.0 and a.y < 1.0:
		return {"up": true, "tower": self}
	var ha: = Vector2(a.x - head.x, a.z - head.z).length()
	var fb: = Vector2(b.x - foot.x, b.z - foot.z).length()
	if ha < 1.6 and fb < 1.3 and a.y > upper_y - 1.0 and b.y < 1.0:
		return {"up": false, "tower": self}
	return {}


func part_count() -> int:
	return _parts.size()









func contains(p: Vector3, pad: = 0.0) -> bool:
	var q: = Vector2(p.x, p.z)


	if rect.grow(pad + GROUND_RING).has_point(q):
		return true
	var foot: = ladder_foot()
	return Vector2(foot.x, foot.z).distance_to(q) < LADDER_REACH + pad











func same_storey(at: Vector3, p: Vector3, pad: = 0.0) -> bool:
	if not contains(p, pad):
		return false
	var top: = upper_y - 0.9
	return (at.y > top) == (p.y > top)




func covers(p: Vector3) -> bool:
	return contains(p, 1.0)






func roof_slots(keep: Array = []) -> Array:
	var out: Array = []
	for cp: CoverPoint in _slots:
		var by: Node = cp.reserved_by
		if by != null and is_instance_valid(by):

			var his: bool = (by in keep) or (by.get("brain") != null and by.get("brain") in keep)
			if not his:
				continue
		out.append(cp)
	return out




func ground_spot(i: int) -> Vector3:
	var k: = (float(i / 2) + 1.0) * (1.0 if i % 2 == 0 else -1.0)
	return global_position + Vector3(k * 1.5, 0.0, TOP * 0.5 + 1.7)



func cue_height() -> float:
	return upper_y + 4.6


func _make_slots() -> void :
	_slots.clear()
	var into_scale: = 1.0
	for i in 6:
		var key: = "M_slot_%02d" % i
		if not _markers.has(key):
			continue
		var m: Dictionary = _markers[key]
		var ex: Dictionary = m.get("extras", {})
		var nl: = Vector3(float(ex.get("normal_x", 0.0)), 0.0, 


			- float(ex.get("normal_y", 1.0)))
		if nl.length_squared() < 0.01:
			nl = - Vector3(m.pos.x, 0.0, m.pos.z).normalized()
		var normal: = (global_transform.basis * nl).normalized() * into_scale
		var cp: = CoverPoint.new()
		cp.position = to_global(m.pos)
		cp.normal = normal
		cp.kind = CoverPoint.Kind.LOW
		cp.half_width = 0.6
		cp.upper = true
		cp.access = stair_foot
		cp.owner_team = -1

		var lip: = Vector3(cp.position.x, _lip_y, cp.position.z)\
		- normal * CoverSystem.STANDOFF
		cp.brace_at = lip
		cp.mount_at = lip
		cp.set_mass_slab(lip, BAG_D * 2.0)
		_slots.append(cp)
	if game == null or _preview:
		return
	if game.arena != null:
		game.arena.upper_slots.append_array(_slots)
	if game.cover != null:



		for cp in _slots:
			game.cover.points.append(cp)
			game.cover._bin(cp)


func _drop_slots() -> void :
	if game != null and not _preview:
		for cp: CoverPoint in _slots:
			cp.reserved_by = null
			if game.arena != null:
				game.arena.upper_slots.erase(cp)
			if game.cover != null:


				if cp in game.cover.points:
					game.cover.points.erase(cp)
					game.cover._unbin(cp)
		for s in game.get("soldiers"):
			if s.brain != null and is_instance_valid(s.brain) and s.brain.cp in _slots:
				s.brain.cp = null
	_slots.clear()






func _register() -> void :
	if game == null or game.arena == null or _preview:
		return
	var mat: = StructureMat.mat("masonry")







	var body_size: = Vector3(SHAFT, upper_y, SHAFT)
	var id: int = game.arena.add_box(global_position, body_size, mat, {
		"dress": false, "walk": true, "slots": true, "sight": true, 
		"fixed": true, "frail": false, "rammable": false, "hp": 1.0, 
		"tower": true, 
	})
	if id >= 0:
		_boxes.append(id)
	for e: float in [-1.0, 1.0]:
		var at: Vector3 = global_position + Vector3(e * (BODY * 0.5 - 0.05 + STUB_LEN * 0.5), 0.0, 0.0)
		var sid: int = game.arena.add_box(at, Vector3(STUB_LEN, STUB_H, STUB_T), mat, {
			"dress": false, "walk": true, "slots": true, "sight": false, 
			"fixed": true, "frail": false, "rammable": false, "hp": 1.0, 
			"tower": true, 
		})
		if sid >= 0:
			_boxes.append(sid)


func _registered() -> Array:
	var out: Array = []
	if game == null or game.arena == null:
		return out
	for id: int in _boxes:
		if id >= 0 and id < game.arena.boxes.size():
			out.append(game.arena.boxes[id])
	return out






func _build_physics() -> void :
	_phys = StaticBody3D.new()
	_phys.name = "Body"
	_phys.collision_layer = 1
	_phys.collision_mask = 0
	add_child(_phys)
	var deck: float = _marker_local("M_deck").y

	_shape(Vector3(0.0, deck * 0.5, 0.0), Vector3(SHAFT, deck, SHAFT))
	_shape(Vector3(0.0, deck - 0.5, 0.0), Vector3(TOP, 1.0, TOP))
	var inner: = TOP * 0.5 - BAG_D
	var ph: = BAG_H * BAG_COURSES
	var py: = deck + ph * 0.5


	_shape(Vector3(0.0, py, - inner - BAG_D * 0.5), Vector3(TOP, ph, BAG_D))
	_shape(Vector3( - inner - BAG_D * 0.5, py, 0.0), Vector3(BAG_D, ph, TOP))
	_shape(Vector3(inner + BAG_D * 0.5, py, 0.0), Vector3(BAG_D, ph, TOP))
	var run: = (TOP - GAP_W) * 0.5
	_shape(Vector3( - (GAP_W * 0.5 + run * 0.5), py, inner + BAG_D * 0.5), Vector3(run, ph, BAG_D))
	_shape(Vector3(GAP_W * 0.5 + run * 0.5, py, inner + BAG_D * 0.5), Vector3(run, ph, BAG_D))
	for e: float in [-1.0, 1.0]:
		_shape(Vector3(e * (BODY * 0.5 - 0.05 + STUB_LEN * 0.5), STUB_H * 0.5, 0.0), 
			Vector3(STUB_LEN, STUB_H, STUB_T))


func _shape(at: Vector3, size: Vector3) -> void :
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = at
	_phys.add_child(cs)


func _marker_local(name: String) -> Vector3:
	return (_markers[name] as Dictionary).pos if _markers.has(name) else Vector3.ZERO




func _process(delta: float) -> void :
	if not _debris.is_empty():
		_tick_debris(delta)
	if built:
		if _debris.is_empty():
			set_process(false)
		return
	if _preview or game == null or game.trench == null:
		return
	_show_t -= delta
	if _show_t > 0.0:
		return
	_show_t = 1.0 / SHOW_HZ
	var f: float = game.trench.work_progress(site_cell) if site_cell.x > -9000 else 1.0
	_show(f)






func _show(f: float) -> void :
	if absf(f - _shown) < 0.0005 and f < 1.0:
		return
	_shown = f
	var n: = _parts.size()
	if n == 0:
		return
	var span: = 1.0 / float(n)
	for i in n:
		var p: Dictionary = _parts[i]
		var mi: MeshInstance3D = p.node
		var a: = float(i) * span - span * 0.35
		var b: = float(i + 1) * span + span * 0.15
		if f >= 1.0 or f >= b:
			mi.visible = true
			mi.transform = p.rest
			if not p.seated:
				p.seated = true
				_seat_puff(p)
			continue
		if f <= a or f <= 0.0:
			mi.visible = false
			continue
		var u: = clampf((f - a) / (b - a), 0.0, 1.0)
		var k: = u - 1.0
		var ease: = 1.0 + (OVERSHOOT + 1.0) * k * k * k + OVERSHOOT * k * k
		mi.visible = true
		var xf: Transform3D = p.rest
		xf.origin.y -= RISE * (1.0 - ease)
		mi.transform = xf
	_show_scaffold(f)


func _seat_puff(p: Dictionary) -> void :
	if game == null or _preview or not game.has_method("spawn_dust") or _shown >= 1.0:
		return
	var mid: Vector3 = p.mid
	var at: = _model.to_global(Vector3(mid.x, p.base_y, mid.z))
	game.spawn_dust(at, Vector3.ZERO, 3, 0.9, 0.8)






func _show_scaffold(f: float) -> void :

	var lifts: = clampi(int(ceil(f * 5.0 + 0.6)), 1, 5)
	if f >= 1.0:
		lifts = 0
	if lifts == _scaffold_lifts:
		return
	_scaffold_lifts = lifts
	_drop_scaffold()
	if lifts <= 0:
		return
	_scaffold = Node3D.new()
	_scaffold.name = "Scaffold"
	_model.add_child(_scaffold)
	var batch: = BoxBatch.new()
	var steel: = StructureMat.mat("steel")
	var plank: = StructureMat.mat("crate")
	var out: = TOP * 0.5 + 0.55
	var lift_h: = 1.5
	var top: = lift_h * float(lifts) + 0.4
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			batch.add(Vector3(sx * out, top * 0.5, sz * out), Vector3(0.07, top, 0.07), steel)

			batch.add(Vector3(sx * out, top * 0.5, 0.0), Vector3(0.07, top, 0.07), steel)
			batch.add(Vector3(0.0, top * 0.5, sz * out), Vector3(0.07, top, 0.07), steel)
	for L in lifts:
		var y: = lift_h * float(L + 1)
		batch.add(Vector3(0.0, y, out), Vector3(out * 2.0 + 0.1, 0.06, 0.06), steel)
		batch.add(Vector3(0.0, y, - out), Vector3(out * 2.0 + 0.1, 0.06, 0.06), steel)
		batch.add(Vector3(out, y, 0.0), Vector3(0.06, 0.06, out * 2.0 + 0.1), steel)
		batch.add(Vector3( - out, y, 0.0), Vector3(0.06, 0.06, out * 2.0 + 0.1), steel)

		var brace: = sqrt(4.0 * out * out + lift_h * lift_h)
		batch.add(Vector3(0.0, y - lift_h * 0.5, out + 0.06), 
			Vector3(brace, 0.045, 0.045), steel, 
			Basis(Vector3.BACK, atan2(lift_h, 2.0 * out) * (1.0 if L % 2 == 0 else -1.0)))

	var py: = lift_h * float(lifts) + 0.03
	for k in 5:
		batch.add(Vector3(-1.2 + 0.6 * float(k), py, - out + 0.02), Vector3(0.56, 0.05, 0.9), plank)
	batch.flush(_scaffold)


func _drop_scaffold() -> void :
	if _scaffold != null and is_instance_valid(_scaffold):
		_scaffold.queue_free()
	_scaffold = null



func preview_progress(f: float) -> void :
	_shown = -1.0
	_show(f)



func preview_stage() -> void :
	hp -= HP * 0.34
	_advance_stage()


	for _k in 90:
		_tick_debris(1.0 / 30.0)







func take_blast(at: Vector3, radius: float, power: float) -> Rect2:
	if not built or fallen or radius <= 0.0 or power <= 0.0:
		return Rect2()
	var now: float = float(SimClock.ms()) * 0.001
	if now - hit_at < HIT_GAP:
		return Rect2()
	var gap: = _flat_gap(at)
	if gap > radius:
		return Rect2()
	var got: float = power * (1.0 - clampf(gap, 0.0, radius) / radius)
	if got < DAMAGE_MIN:
		return Rect2()
	hit_at = now
	hp -= got

	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.TOWER_HIT, self, hp])
	var before: = stage
	_advance_stage()
	if fallen:
		return rect.grow(TrenchNet.CELL)
	if stage != before and game != null and game.has_method("spawn_dust"):
		game.spawn_dust(global_position + Vector3.UP * (upper_y * 0.5), 
			Vector3.ZERO, 6, 1.4, 1.2)
	return Rect2()



func _flat_gap(at: Vector3) -> float:
	var half: = TOP * 0.5
	var l: = to_local(Vector3(at.x, 0.0, at.z))
	var dx: = absf(l.x) - half
	var dz: = absf(l.z) - half
	return Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length()


func _advance_stage() -> void :
	var want: = 0
	for k in STAGE_AT.size():
		if hp <= HP * float(STAGE_AT[k]):
			want = k + 1
	if hp <= 0.0:
		_collapse()
		return
	while stage < want:
		stage += 1
		_shed(stage)






func _shed(s: int) -> void :
	var drop: Array = []
	match s:
		1:
			drop = ["081_mast_dish", "071_light_b", "071_light_b_glass", 
				"095_crate_stack", "091_banner_emblem", "090_banner_cloth"]
		2:
			drop = ["080_mast_radio", "070_light_a", "070_light_a_glass", 
				"041_bag_back", "060_box_frontA", "031_cap_corners"]
	for p in _parts:
		if String(p.node.name) in drop and p.node.visible and not p.get("loose", false):
			_loose(p, 0.0, 1.0)
	if s == 2:

		var top_course: Dictionary = {}
		for p in _parts:
			if p.group == "stone" and int(p.order) < 22\
			and (top_course.is_empty() or int(p.order) > int(top_course.order)):
				top_course = p
		for p in _parts:
			if not top_course.is_empty() and p == top_course:
				var xf: Transform3D = p.rest
				xf.origin.y -= 0.12
				xf.basis = Basis(Vector3(1, 0, 0.3).normalized(), deg_to_rad(3.5))
				p.node.transform = xf

		_loose_blocks(4, 0.0)





func _collapse() -> void :
	if fallen:
		return
	fallen = true
	has_upper = false
	_drop_scaffold()


	if game != null and not _preview and not Net.puppet()\
	and game.has_method("apply_blast"):

		game.apply_blast(global_position + Vector3.UP * (upper_y + 0.6), -1, self, 
			0.0, COLLAPSE_RADIUS, COLLAPSE_DAMAGE, 0.0, null, Soldier.FLING_SHELL, false)
	_drop_slots()
	if _phys != null and is_instance_valid(_phys):
		_phys.queue_free()
		_phys = null
	var ids: = PackedInt32Array()
	if game != null and game.arena != null and not _preview:
		for id: int in _boxes:
			game.arena.remove_box(id)
			ids.append(id)
	_boxes.clear()

	var maxy: = 0.1
	for p in _parts:
		maxy = maxf(maxy, float(p.top_y))
	for p in _parts:


		if not p.node.visible or p.get("loose", false):
			continue
		var h: float = float(p.top_y) / maxy
		var delay: = (1.0 - h) * 0.9 + _rng.randf_range(0.0, 0.18)
		if p.group == "base":
			continue
		_loose(p, delay, 1.0 if p.group != "stone" else 0.55)
	_loose_blocks(10, 0.3)
	_lay_rubble(ids)
	if game != null and not _preview and game.has_method("on_sound"):
		game.on_sound(null, global_position + Vector3.UP, Game.Sfx.BLAST, true, 4.0)
	set_process(true)




func _loose(p: Dictionary, delay: float, kick: float) -> void :
	var mi: MeshInstance3D = p.node
	p.loose = true
	var mid: Vector3 = p.mid
	var away: = Vector3(mid.x, 0.0, mid.z)
	away = away.normalized() if away.length_squared() > 0.05 else\
	Vector3(_rng.randf_range(-1.0, 1.0), 0.0, _rng.randf_range(-1.0, 1.0)).normalized()
	var vel: = away * _rng.randf_range(0.6, 1.9) * kick\
	+ Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf_range(0.2, 1.4) * kick, 
		_rng.randf_range(-0.4, 0.4))
	var spin: = Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.6, 0.6), 
		_rng.randf_range(-1.0, 1.0)).normalized() * _rng.randf_range(0.8, 2.6) * kick


	var land: float = _rng.randf_range(0.0, 0.55) * clampf(float(p.top_y) / 6.0, 0.2, 1.0)
	_debris.append({"node": mi, "part": p, "vel": vel, "spin": spin, "t": - delay, 
		"land_y": land - float(p.base_y), "lie": 0.0, "done": false})
	set_process(true)



func _loose_blocks(n: int, delay: float) -> void :
	var mat: = StructureMat.mat("masonry")
	var top: float = _marker_local("M_deck").y
	for k in n:
		var holder: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(_rng.randf_range(0.5, 0.95), 0.42, _rng.randf_range(0.36, 0.46))
		holder.mesh = bm
		holder.material_override = mat
		var sx: = 1.0 if k % 2 == 0 else -1.0
		holder.position = Vector3(sx * (TOP * 0.5 - 0.5 - _rng.randf_range(0.0, 1.2)), 
			top - 0.25 - float(k / 2) * 0.1, TOP * 0.5 - 0.4 - _rng.randf_range(0.0, 1.5))
		_model.add_child(holder)
		var p: = {"node": holder, "order": 999, "group": "stone", "rest": holder.transform, 
			"base_y": -0.21, "top_y": top, "seated": true, "size": bm.size, "mid": Vector3.ZERO}
		_parts.append(p)
		_loose(p, delay + float(k) * 0.05, 1.4)


func _tick_debris(delta: float) -> void :
	var live: Array = []
	for d in _debris:
		if not is_instance_valid(d.node):
			continue
		var mi: MeshInstance3D = d.node
		d.t += delta
		if d.t < 0.0:
			live.append(d)
			continue
		if d.lie <= 0.0:
			var v: Vector3 = d.vel
			v.y -= GRAVITY * delta
			var xf: = mi.transform
			xf.origin += v * delta
			var sp: Vector3 = d.spin
			if sp.length_squared() > 0.0001:
				xf.basis = Basis(sp.normalized(), sp.length() * delta) * xf.basis
			if xf.origin.y <= float(d.land_y):
				xf.origin.y = float(d.land_y)

				if v.y < -3.0 and d.get("bounced", false) == false:
					d.bounced = true
					v.y = - v.y * 0.18
					v.x *= 0.5
					v.z *= 0.5
					sp *= 0.35
				else:
					v = Vector3.ZERO
					sp = Vector3.ZERO
					d.lie = 0.001
			d.vel = v
			d.spin = sp
			mi.transform = xf
			live.append(d)
			continue
		d.lie += delta
		if d.lie < DEBRIS_LIE:
			live.append(d)
			continue


		var xf2: = mi.transform
		xf2.origin.y -= delta / DEBRIS_SINK * 1.2
		mi.transform = xf2
		if d.lie < DEBRIS_LIE + DEBRIS_SINK:
			live.append(d)
		else:


			_parts.erase(d.part)
			mi.queue_free()
	_debris = live




func _lay_rubble(gone: PackedInt32Array) -> void :
	_rubble = Node3D.new()
	_rubble.name = "Rubble"
	add_child(_rubble)
	var batch: = BoxBatch.new()
	var mat: = StructureMat.mat("masonry")
	var vols: Array = []
	var half: = TOP * 0.5
	for side in 4:
		for i in RUBBLE_PER_SIDE:
			var t: = (float(i) + 0.5) / float(RUBBLE_PER_SIDE) - 0.5
			var along: = t * (BODY + 1.4)
			var out: = half - 0.2 + _rng.randf_range(-0.5, 0.7)
			var lp: Vector3
			match side:
				0: lp = Vector3(along, 0.0, out)
				1: lp = Vector3(along, 0.0, - out)
				2: lp = Vector3(out, 0.0, along)
				_: lp = Vector3( - out, 0.0, along)
			var hh: = _rng.randf_range(0.55, 1.05)
			var size: = Vector3(_rng.randf_range(0.8, 1.5), hh, _rng.randf_range(0.7, 1.3))






			batch.add(lp + Vector3(0.0, hh * 0.5 - 0.06, 0.0), size, mat, 
				Basis(Vector3.UP, _rng.randf() * TAU))
			vols.append([to_global(lp), size])

	batch.add(Vector3(0.0, 0.5, 0.0), Vector3(BODY * 0.8, 1.1, BODY * 0.8), mat, 
		Basis(Vector3.UP, 0.2))
	vols.append([global_position, Vector3(BODY * 0.8, 1.1, BODY * 0.8)])
	batch.flush(_rubble)
	SnowCap.apply(_rubble, StructureMat.winter)

	var rbody: = StaticBody3D.new()
	rbody.collision_layer = 1
	rbody.collision_mask = 0
	_rubble.add_child(rbody)
	for v in vols:
		var size: Vector3 = v[1]
		var rs: = CollisionShape3D.new()
		var rbs: = BoxShape3D.new()
		rbs.size = size
		rs.shape = rbs
		rbody.add_child(rs)
		rs.global_position = (v[0] as Vector3) + Vector3(0.0, size.y * 0.5, 0.0)
	if game == null or game.arena == null or _preview:
		return
	var ids: = PackedInt32Array(gone)
	for v in vols:
		var size: Vector3 = v[1]
		var id: int = game.arena.add_box(v[0] as Vector3, size, mat, {
			"dress": false, "walk": true, "slots": true, "sight": false, 
			"fixed": true, "frail": false, "rammable": false, "hp": 1.0, 
			"wall_rubble": true, 
		})
		if id >= 0:
			ids.append(id)
	if game.has_method("_after_geometry_change"):
		game._after_geometry_change(ids, [rect])




func demolish() -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, demolish, [NetWorks.Ev.TOWER_OP, self, NetWorks.Op.DEMOLISH])
		return




	var gone: = PackedInt32Array(_boxes)
	release()
	if game != null and not _preview and not gone.is_empty()\
	and game.has_method("_after_geometry_change"):
		game._after_geometry_change(gone, [rect])
	if _model != null and is_instance_valid(_model):
		_model.queue_free()
		_model = null
	fallen = true
	has_upper = false
	if game != null and game.has_method("rebuild_terrain_near") and built:
		game.rebuild_terrain_near(rect.grow(TrenchNet.CELL), false)



func left() -> float:
	return clampf(hp / HP, 0.0, 1.0)
