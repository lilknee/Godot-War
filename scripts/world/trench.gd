class_name TrenchNet
extends Node3D























































signal work_finished(cell: Vector2i, meta: Dictionary)



const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")

const CREW_CALL_BACK: = preload("res://scripts/ai/crew_call_back.gd")
const WIRE_LINE_SCRIPT: = "res://scripts/world/wire_line.gd"
const TRAP_LINE_SCRIPT: = "res://scripts/world/trap_line.gd"


const NET_LINE_SCRIPT: = "res://scripts/world/net_line.gd"

const CELL: = 3.6
const CHANNEL: = 2.6
const WALL: = (CELL - CHANNEL) * 0.5



















const DEPTH: = 1.2
const SLAB: = 0.3







const BAG_LEN: = 0.44
const BAG_H: = 0.13
const BAG_COURSES: = 3









































const BANK_SEGS: = 6
const BANK_STATION: = CELL / float(BANK_SEGS)



const FACE_WANDER: = 0.075































const STEP_H: = 0.35
const STEP_RUN: = 0.58
const STEP_TREAD: = 0.4









const STEP_SPAN: = 0.56
const STEP_GAP: = 0.03

const PARAPET_H: = 0.6
const PARAPET_VARY: = 0.3

const BANK_REACH: = 1.95
const BANK_VARY: = 0.34




const BANK_SINK: = 0.22



const CLODS_FLOOR: = 3









const SMEARS_FLOOR: = 3













const BAGGED_CHANCE: = 0.15












const DIG_TIME: = 22.0



const DIG_CALL: = 26.0

const DIG_CREW: = 3




const DIG_CURVE: = 0.62






















const CUT_LIFT: = 0.014
const CUT_LIP: = 0.042





const WORK_BURY: = 0.035












const WORK_REDRAW: = 1.0 / 12.0








































const WIRE_SLOW: = 0.34
const WIRE_H: = 0.62









const TRAP_PER_CELL: = 3
const TRAP_SPAN: = 1.32






const TRAP_H: = 1.42







const TRAP_MODEL: = "res://Assets/defences/lowpoly/tank_trap.scn"






const TRAP_BURY: = 0.09



const HEDGEHOG_LEN: = 1.72
const HEDGEHOG_T: = 0.19








const TOOTH_BASE: = 1.04
const TOOTH_TOP: = 0.64
const TOOTH_H: = 1.16

const MINE_TRIGGER: = 1.15
const MINE_SPOT_RANGE: = 15.0
const MINE_SPOT_CHANCE: = 0.55


static var old_mine_stamp: = UserArgs.args.has("--oldminestamp")








const MINE_HULL_MARGIN: = 0.45





const MINE_HULL_NEAR: = 13.0











const MINE_LETHAL: = 3.6
const MINE_BLAST: = 8.0
const MINE_DAMAGE: = 195.0


















const KIND_EARTH: = 0.15
const KIND_TIMBER: = 0.45
const KIND_BAG: = 0.8
const KIND_BARE: = 1.0

const COL_EARTH: = Color(0.243, 0.196, 0.141)





























const COL_CUT: = Color(0.172, 0.132, 0.088)







const COL_MUD: = Color(0.104, 0.088, 0.07)
const COL_SPOIL: = Color(0.404, 0.343, 0.243)










const COL_SANDBAG: = Color(0.252, 0.198, 0.126)












const COL_PLANK: = Color(0.116, 0.066, 0.034)

const COL_BEAM: = Color(0.171, 0.104, 0.055)













const WOOD_VARY: = 0.62





const WOOD_GREY: = 0.34


const COL_WIRE: = Color(0.286, 0.271, 0.243)



const COL_MINE: = Color(0.088, 0.1, 0.058)
















const COL_TRAP_STEEL: = Color(0.268, 0.272, 0.282)
const COL_TRAP_CONCRETE: = Color(0.255, 0.262, 0.27)

const COL_STAKE: = Color(0.541, 0.451, 0.29)
const COL_TAPE: = Color(0.85, 0.72, 0.2)

var game: Node = null
var half: = 21.0
var origin: = -21.0
var gn: = 18


var cells: = {}


var cells_erased: = 0












var works: = {}



var net_cells = null


var ramps: = {}



var netting: = {}




var net_torn: = {}

var net_team: = {}


var net_hit_point: = Vector3.ZERO




static var old_net_shelter: = UserArgs.args.has("--oldnetshelter")





static var old_net_hide: = UserArgs.args.has("--oldnethide")


const NET_SHELTER: = 0.85
const NET_SHELTER_DECK: = 0.4


const NET_SPOT: = 8.0
const RUN_NETS: = preload("res://scripts/world/run_nets.gd")
const CAMO_NET: = preload("res://scripts/world/camo_net.gd")
var _nets: Node3D = null






var traps: = {}






var nests: = {}

var wire: = {}
var mines: = {}



















var carves: Array[Rect2] = []










var holes: Array[Rect2] = []






var _work_mesh: MeshInstance3D

var _footprint: WorkFootprint = null



var _work_dirty: = true
var _assign_t: = 0.0

var _work_t: = 0.0


var slots: Array[CoverPoint] = []
var blockers: Array[Dictionary] = []



var field: TrenchField = null

var _mesh: MeshInstance3D
var _body: StaticBody3D
















var _trap_mm: MultiMeshInstance3D = null

var _trap_sig: = -1

var _solid_boxes: Array = []
var _solid_cells: = {}
const SOLID_CELL: = 8.0
var _mat: ShaderMaterial

const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), 
	Vector2i(0, 1), Vector2i(0, -1)]




const NONE: = Vector2i(-9999, -9999)







static func deck_reach(bounds: float) -> float:
	return minf(bounds, roundf(bounds * 2.0 / CELL) * CELL * 0.5)


func setup(g: Node, bounds: float) -> void :
	game = g
	half = bounds
	gn = int(round(bounds * 2.0 / CELL))
	origin = - float(gn) * CELL * 0.5









	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/trench_surface.gdshader")
	TrenchRuns.skip_to(_mat)



	var ar = g.get("arena") if g != null else null
	if ar != null:
		TrenchRuns.winterise(_mat, int(ar.get("style")))
		runs = ar.get("runs") as TrenchRuns
		if runs != null:
			runs.use_material(_mat)
			runs.cuts = carves


			for cp: CoverPoint in runs.make_slots():
				_run_slots[cp] = true
				slots.append(cp)

	_mesh = MeshInstance3D.new()
	_mesh.name = "TrenchMesh"
	_mesh.material_override = _mat
	add_child(_mesh)

	_work_mesh = MeshInstance3D.new()
	_work_mesh.name = "TrenchWorks"
	_work_mesh.material_override = _mat
	add_child(_work_mesh)



	_footprint = WorkFootprint.new()
	_footprint.setup(g)
	add_child(_footprint)


	for i in 2:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _mine_shape(i == 1)
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "TrenchMines" if i == 0 else "TrenchMinesFound"
		mmi.multimesh = mm
		mmi.material_override = _mat


		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mmi.visible = false
		add_child(mmi)
		_mine_mm.append(mmi)

	_setup_traps()

	_body = StaticBody3D.new()
	_body.name = "TrenchBody"
	_body.collision_layer = Soldier.LAYER_WORLD
	_body.collision_mask = 0
	add_child(_body)



	register_line_job(JOB_WIRE, load(WIRE_LINE_SCRIPT).new(self))
	register_line_job(JOB_TRAPS, load(TRAP_LINE_SCRIPT).new(self))

	register_line_job(DitchLine.JOB, load("res://scripts/world/ditch_line.gd").new(self))





	_net_lines = load(NET_LINE_SCRIPT).new(self)
	if _net_lines.lines_on:
		register_line_job(JOB_NET, _net_lines)
	if runs != null:
		runs.bar = _net_lines








func _physics_process(delta: float) -> void :
	if game == null:
		return


	if Net.puppet():
		_work_t -= delta
		if (_work_dirty or _work_redraw) and _work_t <= 0.0:
			_work_t = WORK_REDRAW
			_rebuild_works()
		return
	if game.soldiers.is_empty():
		return
	if not works.is_empty():
		var tw: = _pb()
		_tick_works(delta)
		_pe(&"trench_works", tw)
	elif _dig != null and not _dig.seats.is_empty():

		_dig.muster(0.0)
	_work_t -= delta
	if (_work_dirty or _work_redraw) and _work_t <= 0.0:
		_work_t = WORK_REDRAW
		var td: = _pb()
		_rebuild_works()
		_pe(&"trench_draw", td)
	if not mines.is_empty():
		var tm: = _pb()
		_tick_mines(delta)
		_pe(&"trench_mines", tm)



	var line_wire: bool = _wire_lines != null and bool(_wire_lines.any())
	if not wire.is_empty() or line_wire:
		var twr: = _pb()
		for s: Soldier in game.soldiers:
			if not s.dead:
				s.terrain_scale = speed_scale_at(s.global_position)
		_wire_taxed = true
		_pe(&"trench_wire", twr)
	elif _wire_taxed:
		_wire_taxed = false
		for s: Soldier in game.soldiers:
			if is_instance_valid(s):
				s.terrain_scale = 1.0





var _prof_ok: = -1


func _pb() -> int:
	if _prof_ok < 0:
		_prof_ok = 1 if game != null and game.has_method("_prof_begin") else 0
	return game._prof_begin() if _prof_ok == 1 else 0


func _pe(key: StringName, t0: int) -> void :
	if _prof_ok == 1:
		game._prof_end(key, t0)


func _tick_mines(delta: float) -> void :
	var blown: Array = []
	var found: = false
	var spotted_now: Array[Vector2i] = []
	for c: Vector2i in mines:
		var at: = centre_of(c)
		var owner: int = mines[c].get("team", 0)
		for s: Soldier in game.near(at, MINE_SPOT_RANGE):
			if s.team == owner or s.dead or s.downed:
				continue
			var d: = s.global_position.distance_to(at)
			if d < MINE_TRIGGER:
				blown.append(c)
				break




			if mines[c].get("spotted", false) or d > MINE_SPOT_RANGE:
				continue
			var space: = s.get_world_3d().direct_space_state
			var q: = PhysicsRayQueryParameters3D.create(
				s.eye_position(), at + Vector3.UP * 0.1, Soldier.LAYER_WORLD)
			q.collide_with_areas = false
			if not space.intersect_ray(q).is_empty():
				continue
			var chance: = MINE_SPOT_CHANCE * delta * (1.0 - clampf(d / MINE_SPOT_RANGE, 0.0, 0.9))
			if randf() < chance:
				mines[c]["spotted"] = true
				found = true
				spotted_now.append(c)

	_tick_vehicle_mines(blown)

	var found_blown: = false
	for c: Vector2i in blown:
		var at: = centre_of(c)
		if mines.has(c) and bool(mines[c].get("spotted", false)):
			found_blown = true
		mines.erase(c)




		game.on_explosion(at + Vector3.UP * 0.12, 0, Vector3.UP, 1.0, 
			ExplosionFX.Kind.ROCKET)





















		game.apply_blast(at + Vector3.UP * 0.12, 0, null, 
			MINE_LETHAL, MINE_BLAST, MINE_DAMAGE, 0.0)












	if not blown.is_empty() and (found_blown or old_mine_stamp):
		_flush_mines()
		stamp_fields()
	elif not blown.is_empty() or found:
		_flush_mines()

		if found and game != null and game.map != null:
			for c in spotted_now:
				if mines.has(c):
					game.map.stamp_hazard(centre_of(c), 1.6, CELL * 0.7)

























func _tick_vehicle_mines(blown: Array) -> void :
	if game == null or game.vehicles.is_empty() or mines.is_empty():
		return
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.heli != null:
			continue
		var at: Vector3 = v.global_position
		var hull: Vector3 = Vehicle.HULL[v.kind]
		var half_x: float = hull.x * 0.5 + MINE_HULL_MARGIN
		var half_z: float = hull.z * 0.5 + MINE_HULL_MARGIN
		var inv: Basis = v.global_transform.basis.inverse()
		for c: Vector2i in mines:
			if int(mines[c].get("team", 0)) == v.team:
				continue
			var w: = centre_of(c)
			w.y = at.y
			if at.distance_squared_to(w) > MINE_HULL_NEAR * MINE_HULL_NEAR:
				continue
			var local: Vector3 = inv * (w - at)
			if absf(local.x) > half_x or absf(local.z) > half_z:
				continue
			if not blown.has(c):
				blown.append(c)
			v.mine_strike()





			break
























func plan(c: Vector2i, team: = 0, meta: = {}) -> bool:
	if net_cells != null:


		if not (net_cells as Array).has(c):
			return false
		(net_cells as Array).erase(c)
	elif not can_place(c) or works.has(c):
		return false
	works[c] = {"done": 0.0, "crew": [], "team": team, "meta": meta, 
		"speed": float(meta.get("speed", 1.0))}
	_mark_staked(c, true)
	if Net.tells():
		NetWorks.planned(game, c)
	return true






func plan_keyed(key: Vector2i, team: int, meta: Dictionary) -> bool:
	if works.has(key) or Net.puppet():
		return false
	works[key] = {"done": 0.0, "crew": [], "team": team, "meta": meta, 
		"speed": float(meta.get("speed", 1.0))}
	_mark_staked(key, true)
	if Net.tells():
		NetWorks.planned(game, key)
	return true















class Stroke extends RefCounted:
	var id: = 0
	var ri: = -1
	var kind: = 0
	var team: = 0
	var front: = Vector2.ZERO
	var line: = PackedVector2Array()
	var arc: = PackedFloat32Array()

	var spans: = PackedVector2Array()

	var dug: = PackedByteArray()

	func dug_count() -> int:
		var n: = 0
		for d in dug:
			n += d
		return n


	func mid(k: int) -> Vector2:
		if not TrenchBrush.is_line(kind):
			return TrenchRuns._centroid(line)
		var s: = spans[k]
		return TrenchBrush.point_at(line, arc, (s.x + s.y) * 0.5, 0.0)



var strokes: = {}
var _stroke_next: = 1





const SECTION_X: = 1000000


var last_cut_ms: = 0.0
var last_cut_total_ms: = 0.0


static func section_key(id: int, k: int) -> Vector2i:
	return Vector2i(SECTION_X + id, k)




static func is_section(c: Vector2i) -> bool:
	return c.x >= SECTION_X and c.x < LINE_X





static func is_tunnel(c: Vector2i) -> bool:
	return c.x >= TunnelNet.KEY_X





func is_dug_key(c: Vector2i) -> bool:
	if is_section(c):
		var s: = stroke_of(c)
		return s != null and c.y >= 0 and c.y < s.dug.size() and s.dug[c.y] == 1
	return cells.has(c)



func stroke_of(c: Vector2i) -> Stroke:
	return strokes.get(c.x - SECTION_X) if is_section(c) else null







func plan_stroke(line: PackedVector2Array, kind: int, front: Vector2, team: = 0, 
		meta: = {}) -> int:
	if runs == null or line.is_empty():
		return 0
	var r: = FrontWorks.Run.new()
	r.kind = kind
	r.width = TrenchBrush.width_of(kind)
	r.team = team
	r.front = front.normalized() if front.length_squared() > 1e-06 else Vector2(0.0, 1.0)
	r.closed = not TrenchBrush.is_line(kind)
	r.pts = line
	var s: = Stroke.new()
	s.id = _stroke_next
	_stroke_next += 1
	s.ri = runs.add_run(r)
	s.kind = kind
	s.team = team
	s.front = r.front
	s.line = line
	s.arc = TrenchBrush.arc_of(line)
	s.spans = TrenchBrush.sections(line) if TrenchBrush.is_line(kind)\
	else PackedVector2Array([Vector2.ZERO])
	s.dug.resize(s.spans.size())
	strokes[s.id] = s
	for k in s.spans.size():
		var m: Dictionary = meta.duplicate()
		m["stroke"] = s.id
		m["section"] = k
		works[section_key(s.id, k)] = {"done": 0.0, "crew": [], "team": team, 
			"meta": m, "speed": float(meta.get("speed", 1.0))}
	for k in s.spans.size():
		_mark_staked(section_key(s.id, k), true)
	_work_redraw = true

	if meta.has("op_at"):
		OutpostLink.attach(game, s, meta)
	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.STROKE, line, kind, front, team, 
			meta.duplicate(true), s.id])
	return s.id






func dig_stroke_now(id: int, terrain: = true) -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, dig_stroke_now.bind(id, terrain), 
			[NetWorks.Ev.DIGSTROKE, id, terrain])
		return
	var s: Stroke = strokes.get(id)
	if s == null:
		return
	var rect: = Rect2()
	var any: = false
	for k in s.spans.size():
		var key: = section_key(id, k)
		if works.has(key):
			_release_crew(key)
			works.erase(key)
			_mark_staked(key, false)
		if s.dug[k] == 1:
			continue
		var r: = _dig_section(s, k)
		rect = rect.merge(r) if any else r
		any = true
	_work_redraw = true
	if any:
		_cut_stroke_ground(rect, terrain)






func dig_strokes_now(ids: Array, terrain: = true) -> bool:
	var rect: = Rect2()
	var any: = false
	for id: int in ids:
		var s: Stroke = strokes.get(id)
		if s == null:
			continue
		for k in s.spans.size():
			var key: = section_key(id, k)
			if works.has(key):
				_release_crew(key)
				works.erase(key)
				_mark_staked(key, false)
			if s.dug[k] == 1:
				continue
			var r: = _dig_section(s, k)
			rect = rect.merge(r) if any else r
			any = true
	_work_redraw = true
	if not any:
		return false
	return _cut_stroke_ground(rect, terrain)




func _dig_section(s: Stroke, k: int) -> Rect2:
	s.dug[k] = 1
	if not TrenchBrush.is_line(s.kind):
		return runs.add_pieces(s.ri, s.line)
	var span: = s.spans[k]
	return runs.add_pieces(s.ri, TrenchBrush.piece(s.line, s.arc, span.x, span.y))







func _cut_stroke_ground(rect: Rect2, terrain: = true) -> bool:
	var t0: = Time.get_ticks_usec()
	var res: Array = runs.cut(rect)
	last_cut_ms = float(res[0])


	preload("res://scripts/world/heap_trench_cut.gd").on_cut(game, rect)








	var cut_was: = {}
	for id: int in lines:
		cut_was[id] = ((lines[id] as Line).data.get("cut", {}) as Dictionary).size()
	for job in _line_jobs:
		var lh = _line_jobs[job]
		if lh.has_method("on_cut"):
			lh.on_cut(rect)
	for id: int in lines:
		var L: Line = lines[id]
		if (L.data.get("cut", {}) as Dictionary).size() != int(cut_was.get(id, 0)):
			_mark_line(L)


	if not Outpost.live.is_empty():
		Outpost.on_cut(game, rect)
		OutpostLink.on_cut(game, rect)
	rebuild()
	if terrain and game != null and game.get("map") != null\
	and game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(rect.grow(2.0), int(res[1]) > 0)
	last_cut_total_ms = (Time.get_ticks_usec() - t0) / 1000.0
	if game != null and game.get("_log"):
		print("[paint] cut %.0f x %.0f m: runs %.1f ms, all %.1f ms%s"
			%[rect.size.x, rect.size.y, last_cut_ms, last_cut_total_ms, 
				", new ground" if int(res[1]) > 0 else ""])
	return int(res[1]) > 0





func unplan_stroke(id: int) -> int:
	var s: Stroke = strokes.get(id)
	if s == null:
		return 0
	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.UNSTROKE, id])
	var n: = 0
	for k in s.spans.size():
		var key: = section_key(id, k)
		if works.has(key):
			_release_crew(key)
			works.erase(key)
			_mark_staked(key, false)
			n += 1
	if s.dug_count() == 0:
		strokes.erase(id)
		runs.remove_run(s.ri)
	_work_redraw = true
	return n





func last_hand_strokes(team: int) -> Array[int]:
	var out: Array[int] = []
	var hand: = -1
	var ids: Array = strokes.keys()
	ids.sort()
	for i in range(ids.size() - 1, -1, -1):
		var id: int = ids[i]
		var s: Stroke = strokes[id]
		if s.team != team:
			continue
		var w = works.get(section_key(id, 0))
		var h: = -1
		for k in s.spans.size():
			w = works.get(section_key(id, k))
			if w != null:
				h = int((w.meta as Dictionary).get("hand", -1))
				break
		if h < 0:
			if hand >= 0:
				break
			continue
		if hand >= 0 and h != hand:
			break
		hand = h
		if s.dug_count() > 0:
			return [] as Array[int]
		out.append(id)
	return out





func section_near(p: Vector3, reach: float) -> Vector2i:
	var q: = Vector2(p.x, p.z)
	var best: = NONE
	var best_d: = reach
	for id: int in strokes:
		var s: Stroke = strokes[id]
		for k in s.spans.size():
			if not works.has(section_key(id, k)):
				continue
			var pts: PackedVector2Array
			if TrenchBrush.is_line(s.kind):
				pts = TrenchBrush.piece(s.line, s.arc, s.spans[k].x, s.spans[k].y)
			else:
				pts = PackedVector2Array([s.mid(0), s.mid(0)])
			for i in pts.size() - 1:
				var d: = FrontWorks._seg_dist(q, pts[i], pts[i + 1])
				if d < best_d:
					best_d = d
					best = section_key(id, k)
	return best






static var old_order_middle: bool = UserArgs.args.has("--oldstrokeorder")


func stroke_order(id: int, near: = Vector3.INF) -> Array:
	var s: Stroke = strokes.get(id)
	if s == null:
		return [Vector3.INF, 0.0]
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for k in s.spans.size():
		if s.dug[k] == 1:
			continue
		var m: = s.mid(k)
		lo = Vector2(minf(lo.x, m.x), minf(lo.y, m.y))
		hi = Vector2(maxf(hi.x, m.x), maxf(hi.y, m.y))
	if lo.x == INF:
		return [Vector3.INF, 0.0]
	var c: = (lo + hi) * 0.5






	if not old_order_middle:
		var best: = c
		var best_d: = INF
		var reach: = 0.0
		var to: = Vector2(near.x, near.z) if near != Vector3.INF else c
		for k in s.spans.size():
			if s.dug[k] != 1:
				var d: = s.mid(k).distance_squared_to(to)
				if d < best_d:
					best_d = d
					best = s.mid(k)
		for k in s.spans.size():
			if s.dug[k] != 1:
				reach = maxf(reach, s.mid(k).distance_to(best))
		return [Vector3(best.x, 0.0, best.y), maxf(reach + 2.0, 6.0)]
	return [Vector3(c.x, 0.0, c.y), maxf((hi - lo).length() * 0.5 + 2.0, 6.0)]








func _section_point(c: Vector2i, i: int, focus: bool, from: Vector3) -> Vector3:
	var s: = stroke_of(c)
	if s == null or c.y >= s.spans.size():
		return Vector3(1000000.0, 0.0, 1000000.0)
	var end: = _section_inside_end(s, c.y, from)
	if end >= 0.0:
		var span: = s.spans[c.y]
		var inward: = 1.0 if absf(end - span.x) < absf(end - span.y) else -1.0
		var e: = TrenchBrush.point_at(s.line, s.arc, end, 0.0)
		var e2: = TrenchBrush.point_at(s.line, s.arc, end + inward * 0.5, 0.0)
		var into: = e2 - e
		into = into.normalized() if into.length_squared() > 1e-08 else Vector2.RIGHT
		var lat: = Vector2( - into.y, into.x)
		var lane: float = DIG_LANES[i % DIG_LANES.size()] * 0.42
		if focus:


			var f: = e + into * 0.12 + lat * lane
			return Vector3(f.x, -0.28, f.y)
		var st: = e - into * 0.6 + lat * lane
		return Vector3(st.x, - DEPTH, st.y)
	return _section_dig_point(s, c.y, i, focus)








func _section_dig_point(s: Stroke, k: int, i: int, focus: bool) -> Vector3:
	if not TrenchBrush.is_line(s.kind):
		var m: = s.mid(0)
		var ang: = TAU * float(i) / 6.0 + 0.4
		var r: = FrontWorks.PIT_R + (0.45 if not focus else -0.55)
		var p: = m + Vector2(cos(ang), sin(ang)) * r
		return Vector3(p.x, 0.0, p.y)
	var hw: = TrenchBrush.width_of(s.kind) * 0.5
	var span: = s.spans[k]
	var lane: float = DIG_LANES[i % DIG_LANES.size()]
	var d: = clampf((span.x + span.y) * 0.5 + lane, span.x + 0.2, span.y - 0.2)
	var side: = 1.0 if i % 2 == 0 else -1.0
	var row: = 1.0 + float(i / (DIG_LANES.size() * 2))
	var stand: = (hw + DIG_STAND - CHANNEL * 0.5 + 0.3) * row
	if focus:
		var f: = TrenchBrush.point_at(s.line, s.arc, d, maxf(stand - 1.0, 0.12) * side)
		return Vector3(f.x, 0.0, f.y)







	var need: = hw + FACE_WANDER + TrenchRuns.WOBBLE + 0.3
	for tryo: float in [side, - side, side * 1.4, - side * 1.4]:
		var p: = TrenchBrush.point_at(s.line, s.arc, d, stand * tryo)
		if _clear_of_stroke(s, p, need) and (runs == null or runs.sdf(p.x, p.y) >= 0.35)\
		and not _stand_shut(p):
			return Vector3(p.x, 0.0, p.y)







	var best: = Vector2.INF
	var best_key: = Vector2( - INF, - INF)
	for dd: float in [d, (span.x + span.y) * 0.5]:
		for tryo: float in [side * 1.9, - side * 1.9, side * 2.5, - side * 2.5, side, - side]:
			var p: = TrenchBrush.point_at(s.line, s.arc, dd, stand * tryo)
			var ground: = runs.sdf(p.x, p.y) - 0.35 if runs != null else 1.0
			var clear: = _stroke_clearance(s, p) - need

			if _stand_shut(p):
				ground = minf(ground, -5.0)
			if clear >= 0.0 and ground >= 0.0:
				return Vector3(p.x, 0.0, p.y)
			var key: = Vector2(minf(ground, 0.0), clear)
			if key.x > best_key.x or (key.x == best_key.x and key.y > best_key.y):
				best_key = key
				best = p
	return Vector3(best.x, 0.0, best.y)





func _stand_shut(p: Vector2) -> bool:
	if game == null or game.get("arena") == null:
		return false
	var w: = Vector3(p.x, 0.0, p.y)
	if _box_near(w, 0.42):
		return true
	var arena = game.arena
	return arena.has_method("building_at") and arena.building_at(w) != null




func _clear_of_stroke(s: Stroke, p: Vector2, need: float) -> bool:
	for i in s.line.size() - 1:
		if FrontWorks._seg_dist(p, s.line[i], s.line[i + 1]) < need:
			return false
	return true



func _stroke_clearance(s: Stroke, p: Vector2) -> float:
	var best: = INF
	for i in s.line.size() - 1:
		best = minf(best, FrontWorks._seg_dist(p, s.line[i], s.line[i + 1]))
	return best




const FOOTING: = 0.3











func section_footing(c: Vector2i, here: Vector3, stand: = Vector3.INF) -> bool:
	if here.y < -0.5:
		return true
	if runs != null and runs.sdf(here.x, here.z) < FOOTING:
		return false
	var s: = stroke_of(c)
	if s == null or not TrenchBrush.is_line(s.kind) or s.line.size() < 2:
		return true
	var need: = TrenchBrush.width_of(s.kind) * 0.5 + FACE_WANDER + TrenchRuns.WOBBLE + 0.3
	if stand != Vector3.INF:
		need = minf(need, _stroke_clearance(s, Vector2(stand.x, stand.z)) - 0.05)
	return _stroke_clearance(s, Vector2(here.x, here.z)) >= need






func _section_inside_end(s: Stroke, k: int, from: Vector3) -> float:
	if runs == null or from == Vector3.INF or from.y > - DEPTH * 0.45\
	or not TrenchBrush.is_line(s.kind) or k >= s.spans.size()\
	or not runs.contains(from):
		return -1.0
	var span: = s.spans[k]
	var best: = -1.0
	var best_d: = 4.5
	for e: float in [span.x, span.y]:
		var p: = TrenchBrush.point_at(s.line, s.arc, e, 0.0)
		if runs.sdf(p.x, p.y) > -0.3:
			continue
		var d: = Vector2(from.x, from.z).distance_to(p)
		if d < best_d:
			best_d = d
			best = e
	return best


























class Line extends RefCounted:
	var id: = 0
	var job: = ""
	var team: = 0
	var front: = Vector2(0.0, 1.0)

	var line: = PackedVector2Array()
	var arc: = PackedFloat32Array()
	var spans: = PackedVector2Array()

	var laid: = PackedByteArray()


	var meta: = {}

	var data: = {}

	func laid_count() -> int:
		var n: = 0
		for d in laid:
			n += d
		return n


	func mid(k: int) -> Vector2:
		var s: = spans[k]
		return TrenchBrush.point_at(line, arc, (s.x + s.y) * 0.5, 0.0)


	func piece(k: int) -> PackedVector2Array:
		return TrenchBrush.piece(line, arc, spans[k].x, spans[k].y)


	func tangent(k: int) -> Vector2:
		var s: = spans[k]
		var d: = TrenchBrush.point_at(line, arc, s.y, 0.0) - TrenchBrush.point_at(line, arc, s.x, 0.0)
		return d.normalized() if d.length_squared() > 1e-08 else Vector2(1.0, 0.0)



var lines: = {}
var _line_next: = 1


const LINE_X: = 1500000

var _line_jobs: = {}

var _line_grid: = {}
const LINE_GRID: = 4.0

var _line_argc: = {}

var _wire_lines = null

var _wire_taxed: = false


static func line_key(id: int, k: int) -> Vector2i:
	return Vector2i(LINE_X + id, k)


static func is_line_key(c: Vector2i) -> bool:
	return c.x >= LINE_X and c.x < TunnelNet.KEY_X



func line_of(c: Vector2i) -> Line:
	return lines.get(c.x - LINE_X) if is_line_key(c) else null





func register_line_job(job: String, handler: Object) -> void :
	_line_jobs[job] = handler
	_line_argc.erase(handler)
	if job == JOB_WIRE:
		_wire_lines = handler


func line_handler(job: String) -> Object:
	return _line_jobs.get(job)




func _argc(handler: Object, method: StringName) -> int:
	var m: Dictionary = _line_argc.get(handler, {})
	if not m.has(method):
		m[method] = handler.get_method_argument_count(method)\
		if handler.has_method(method) else -1
		_line_argc[handler] = m
	return int(m[method])







func plan_line(line: PackedVector2Array, job: String, team: int, meta: = {}) -> int:
	return _plan_line(line, job, team, meta, true)





func lay_line_now(line: PackedVector2Array, job: String, team: int, meta: = {}) -> int:
	var id: = _plan_line(line, job, team, meta, false)
	var L: Line = lines.get(id)
	if L == null:
		return 0
	var h = _line_jobs.get(job)
	var rect: = Rect2()
	var ids: Array = []
	var solid: = false
	for k in L.spans.size():
		if h.has_method("stakes") and not h.stakes(L, k):
			continue
		var res: Dictionary = h.lay(L, k)
		L.laid[k] = 1
		if bool(res.get("solid", false)):
			var r: Rect2 = res.get("rect", Rect2())
			rect = r if not solid else rect.merge(r)
			solid = true
			ids.append_array(res.get("ids", []))
	h.flush()
	_work_dirty = true


	if solid and game != null and game.get("map") != null and game.map.solid.size() > 0:
		_announce_lines(rect, ids)
	return id






func lay_line_checked(pts: PackedVector2Array, job: String, team: int, meta: = {}) -> int:
	var h = _line_jobs.get(job)
	if h == null or pts.size() < 2:
		return 0
	var dense: = TrenchBrush.dense(TrenchBrush.resample(pts, TrenchBrush.STEP))
	if dense.size() < 2:
		return 0
	var flags: PackedByteArray = h.check(dense, team, {}) if _argc(h, &"check") >= 3\
	else h.check(dense, team)
	var n: = 0
	for r: Vector2i in TrenchBrush.ok_runs(flags, dense, FIELD_LINES.RUN_MIN):
		var piece: = TrenchBrush.resample(dense.slice(r.x, r.y + 1), TrenchBrush.STEP)
		var id: = lay_line_now(piece, job, team, meta)
		if id != 0:
			n += (lines[id] as Line).laid_count()
	return n


func _plan_line(line: PackedVector2Array, job: String, team: int, meta: Dictionary, 
		stake: bool) -> int:
	var h = _line_jobs.get(job)
	if h == null or line.size() < 2:
		return 0
	if not stake:
		NetWorks.unsent_line(game, job)
	var m: Dictionary = meta.duplicate(true)
	if not m.has("front"):
		m["front"] = TrenchBrush.enemy_front(game.arena if game != null else null, team)



	if h.has_method("prepare") and not m.has("prepared"):
		m = h.prepare(line, team, m)
		m["prepared"] = true
	var L: = Line.new()
	L.id = _line_next
	_line_next += 1
	L.job = job
	L.team = team
	var f: Vector2 = m.get("front", Vector2(0.0, 1.0))
	L.front = f.normalized() if f.length_squared() > 1e-06 else Vector2(0.0, 1.0)
	L.line = line
	L.arc = TrenchBrush.arc_of(line)
	L.meta = m
	L.spans = h.spans(L) if h.has_method("spans") else TrenchBrush.sections(line)
	L.laid.resize(L.spans.size())
	if h.has_method("on_plan"):
		h.on_plan(L)
	lines[L.id] = L
	_index_line(L)
	if not stake:
		return L.id
	for k in L.spans.size():
		if h.has_method("stakes") and not h.stakes(L, k):
			continue
		works[line_key(L.id, k)] = {"done": 0.0, "crew": [], "team": team, 
			"meta": {"line": L.id, "section": k, "job": job}, 
			"speed": float(m.get("speed", JOB_SPEED.get(job, 1.0)))}
		_mark_staked(line_key(L.id, k), true)
	_work_redraw = true
	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.LINE, line, job, team, m.duplicate(true), L.id])
	return L.id




func unplan_line(id: int) -> int:
	var L: Line = lines.get(id)
	if L == null:
		return 0
	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.UNLINE, id])
	var n: = 0
	for k in L.spans.size():
		var key: = line_key(id, k)
		if works.has(key):
			_release_crew(key)
			works.erase(key)
			_mark_staked(key, false)
			n += 1
	_work_redraw = true
	_drop_line_if_empty(L)
	return n





func remove_line_section(id: int, k: int) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, remove_line_section.bind(id, k), 
			[NetWorks.Ev.LINE_OFF, id, k]))
	var L: Line = lines.get(id)
	if L == null or k < 0 or k >= L.laid.size() or L.laid[k] == 0:
		return false
	var h = _line_jobs.get(L.job)
	var res: Dictionary = h.remove(L, k) if h != null else {}
	L.laid[k] = 0
	if h != null:
		h.flush()
	if bool(res.get("solid", false)):
		_announce_lines(res.get("rect", Rect2()), res.get("ids", []))
	_mark_line(L)
	_drop_line_if_empty(L)
	return true











func remove_line_sections(list: Array, restamp: = false) -> int:
	var n: = 0

	if NetWorks.outer(game) and Net.role == Net.Role.HOST:
		for e in list:
			n += int(remove_line_section(int(e[0]), int(e[1])))
		if restamp:
			stamp_fields()
		return n
	var tell: = ReplayRec.solo and NetWorks.outer(game)
	var flush: = {}
	var patches: Array = []
	var touched: = {}
	var wired: = false
	var batch: bool = game != null and game.has_method("rebuild_terrain_owed") and not bool(game.terrain_batch)
	if batch:
		game.terrain_batch = true
	for e in list:
		var L: Line = lines.get(int(e[0]))
		var k: = int(e[1])
		if L == null or k < 0 or k >= L.laid.size() or L.laid[k] == 0:
			continue
		var h = _line_jobs.get(L.job)
		var res: Dictionary = h.remove(L, k) if h != null else {}
		L.laid[k] = 0
		if h != null:
			flush[h] = true
		wired = wired or L.job == JOB_WIRE
		if bool(res.get("solid", false)):
			_line_patch(patches, res.get("rect", Rect2()), res.get("ids", []))
		touched[L.id] = L
		n += 1
		if tell:
			NetWorks.note(game, [NetWorks.Ev.LINE_OFF, int(e[0]), k, PackedInt32Array()])
	for h in flush:
		h.flush()
	for lp: Array in patches:
		_announce_lines(lp[0], lp[1])
	if batch:
		game.rebuild_terrain_owed()
	for id in touched:
		_mark_line(touched[id])
		_drop_line_if_empty(touched[id])
	if restamp and not wired:
		stamp_fields()
	return n



func _drop_line_if_empty(L: Line) -> void :
	if L.laid_count() > 0:
		return
	for k in L.spans.size():
		if works.has(line_key(L.id, k)):
			return
	lines.erase(L.id)
	_unindex_line(L)
	var h = _line_jobs.get(L.job)
	if h != null and h.has_method("forget"):
		h.forget(L)





func line_near(p: Vector2, reach: float, laid: = false) -> Vector2i:
	var best: = NONE
	var best_d: = reach
	var seen: = {}
	for ck in _grid_keys(p, reach):
		for e: Array in _line_grid.get(ck, []):
			var id: int = e[0]
			var i: int = e[1]
			var tag: = id * 100003 + i
			if seen.has(tag):
				continue
			seen[tag] = true
			var L: Line = lines.get(id)
			if L == null or i + 1 >= L.line.size():
				continue
			var q: = Geometry2D.get_closest_point_to_segment(p, L.line[i], L.line[i + 1])
			var d: = q.distance_to(p)
			if d >= best_d:
				continue
			var k: = _line_section_at(L, L.arc[i] + q.distance_to(L.line[i]))
			if k < 0:
				continue
			var key: = line_key(id, k)
			if (laid and L.laid[k] == 1) or ( not laid and works.has(key)):
				best_d = d
				best = key
	return best




func line_crowds(p: Vector2, reach: float, job: = "") -> bool:
	for ck in _grid_keys(p, reach):
		for e: Array in _line_grid.get(ck, []):
			var L: Line = lines.get(int(e[0]))
			var i: int = e[1]
			if L == null or i + 1 >= L.line.size() or (job != "" and L.job != job):
				continue
			var q: = Geometry2D.get_closest_point_to_segment(p, L.line[i], L.line[i + 1])
			if q.distance_to(p) >= reach:
				continue
			var k: = _line_section_at(L, L.arc[i] + q.distance_to(L.line[i]))
			if k >= 0 and (L.laid[k] == 1 or works.has(line_key(L.id, k))):
				return true
	return false



func _line_section_at(L: Line, a: float) -> int:
	for k in L.spans.size():
		if a <= L.spans[k].y + 0.01:
			return k
	return L.spans.size() - 1


func _grid_keys(p: Vector2, reach: float) -> Array:
	var out: Array = []
	for gz in range(floori((p.y - reach) / LINE_GRID), floori((p.y + reach) / LINE_GRID) + 1):
		for gx in range(floori((p.x - reach) / LINE_GRID), floori((p.x + reach) / LINE_GRID) + 1):
			out.append(Vector2i(gx, gz))
	return out


func _index_line(L: Line) -> void :
	for i in L.line.size() - 1:
		var a: = L.line[i]
		var b: = L.line[i + 1]
		for gz in range(floori(minf(a.y, b.y) / LINE_GRID), floori(maxf(a.y, b.y) / LINE_GRID) + 1):
			for gx in range(floori(minf(a.x, b.x) / LINE_GRID), floori(maxf(a.x, b.x) / LINE_GRID) + 1):
				var ck: = Vector2i(gx, gz)
				if not _line_grid.has(ck):
					_line_grid[ck] = []
				(_line_grid[ck] as Array).append([L.id, i])


func _unindex_line(L: Line) -> void :
	for i in L.line.size() - 1:
		var a: = L.line[i]
		var b: = L.line[i + 1]
		for gz in range(floori(minf(a.y, b.y) / LINE_GRID), floori(maxf(a.y, b.y) / LINE_GRID) + 1):
			for gx in range(floori(minf(a.x, b.x) / LINE_GRID), floori(maxf(a.x, b.x) / LINE_GRID) + 1):
				var ck: = Vector2i(gx, gz)
				var arr: Array = _line_grid.get(ck, [])
				for j in range(arr.size() - 1, -1, -1):
					if int(arr[j][0]) == L.id:
						arr.remove_at(j)
				if arr.is_empty():
					_line_grid.erase(ck)




func line_order(id: int, near: = Vector3.INF) -> Array:
	var L: Line = lines.get(id)
	if L == null:
		return [Vector3.INF, 0.0]
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for k in L.spans.size():
		if L.laid[k] == 1 or not works.has(line_key(id, k)):
			continue
		var m: = L.mid(k)
		lo = Vector2(minf(lo.x, m.x), minf(lo.y, m.y))
		hi = Vector2(maxf(hi.x, m.x), maxf(hi.y, m.y))
	if lo.x == INF:
		return [Vector3.INF, 0.0]
	var c: = (lo + hi) * 0.5

	if not old_order_middle:
		var best: = c
		var best_d: = INF
		var reach: = 0.0
		var to: = Vector2(near.x, near.z) if near != Vector3.INF else c
		for k in L.spans.size():
			if L.laid[k] != 1 and works.has(line_key(id, k)):
				var d: = L.mid(k).distance_squared_to(to)
				if d < best_d:
					best_d = d
					best = L.mid(k)
		for k in L.spans.size():
			if L.laid[k] != 1 and works.has(line_key(id, k)):
				reach = maxf(reach, L.mid(k).distance_to(best))
		return [Vector3(best.x, 0.0, best.y), maxf(reach + 3.0, 6.0)]
	return [Vector3(c.x, 0.0, c.y), maxf((hi - lo).length() * 0.5 + 3.0, 6.0)]



func _line_mid(c: Vector2i) -> Vector3:
	var L: = line_of(c)
	if L == null or c.y < 0 or c.y >= L.spans.size():
		return Vector3(1000000.0, 0.0, 1000000.0)
	var m: = L.mid(c.y)
	return Vector3(m.x, 0.0, m.y)


func _line_axis(c: Vector2i) -> Vector3:
	var L: = line_of(c)
	if L == null or c.y < 0 or c.y >= L.spans.size():
		return Vector3.RIGHT
	var t: = L.tangent(c.y)
	return Vector3(t.x, 0.0, t.y)




func _line_point(c: Vector2i, i: int, focus: bool, _from: Vector3) -> Vector3:
	var L: = line_of(c)
	if L == null or c.y < 0 or c.y >= L.spans.size():
		return Vector3(1000000.0, 0.0, 1000000.0)
	var h = _line_jobs.get(L.job)
	if h == null:
		return _line_mid(c)
	if focus:
		return h.focus(L, c.y, i) if _argc(h, &"focus") >= 3 else h.focus(L, c.y)
	return h.stand(L, c.y, i)




func nav_blocks() -> Array:
	var out: Array = []
	for job in _line_jobs:
		var h = _line_jobs[job]
		if h.has_method("nav_blocks"):
			out.append_array(h.nav_blocks())


	if _net_lines != null and _line_jobs.get(JOB_NET) != _net_lines:
		out.append_array(_net_lines.nav_blocks())
	return out







func _announce_lines(rect: Rect2, ids: Array) -> void :
	if game == null or rect.size.x <= 0.0 or game.get("map") == null:
		return





	if game.has_method("_renav_near") and game.has_method("_reroute_through")\
	and not old_trap_bugs():
		game._renav_near(rect)
		game._reroute_through(rect)
	elif game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(rect, false)
	var dirty: = PackedInt32Array()
	for id in ids:
		dirty.append(int(id))
	if not dirty.is_empty() and game.has_method("_after_geometry_change"):
		game._after_geometry_change(dirty, [])





static func _line_patch(patches: Array, r: Rect2, ids: Array) -> void :
	if r.size.x <= 0.0:
		return
	for lp: Array in patches:
		if (lp[0] as Rect2).grow(4.0).intersects(r):
			lp[0] = (lp[0] as Rect2).merge(r)
			(lp[1] as Array).append_array(ids)
			return
	patches.append([r, ids.duplicate()])




func _draw_line_section(c: Vector2i, done: float, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray) -> void :
	var L: = line_of(c)
	if L == null or c.y < 0 or c.y >= L.spans.size():
		return
	var k: = c.y
	var h = _line_jobs.get(L.job)
	var w: float = 1.2
	if h != null:
		w = float(h.width_of(L)) if h.has_method("width_of") else float(h.width())
	var tape: = w * 0.5 + 0.15
	var pts: = L.piece(k)
	for i in pts.size() - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		var seg: = b - a
		var len: = seg.length()
		if len < 0.05:
			continue
		var al: = seg / len
		var ac: = Vector2( - al.y, al.x)
		var mid: = (a + b) * 0.5
		var basis: = Basis(Vector3(al.x, 0.0, al.y), Vector3.UP, Vector3(ac.x, 0.0, ac.y))
		for side: float in [1.0, -1.0]:
			var o: = ac * (tape * side)
			if i == 0 or i == pts.size() - 2:
				var q: = a if i == 0 else b
				var ph: = 0.34 + _hash01(L.id * 41 + k, i * 97 + int(side), 3) * 0.1
				_push_box(v, n, cl, Vector3(q.x + o.x, ph * 0.5 - WORK_BURY * 0.5, q.y + o.y), 
					Vector3(0.055, ph + WORK_BURY, 0.055), COL_STAKE, Basis.IDENTITY, KIND_TIMBER)
			_push_box(v, n, cl, Vector3(mid.x + o.x, 0.3, mid.y + o.y), 
				Vector3(len, 0.018, 0.02), COL_TAPE, basis)
	var span: = L.spans[k]
	var bm: = TrenchBrush.point_at(L.line, L.arc, (span.x + span.y) * 0.5, - tape)
	var ax: = _line_axis(c)
	var bl: = (span.y - span.x - 0.3) * clampf(done, 0.0, 1.0)
	if bl > 0.02:
		_push_box(v, n, cl, Vector3(bm.x, 0.4, bm.y) - ax * ((span.y - span.x - 0.3 - bl) * 0.5), 
			Vector3(bl, 0.045, 0.045), COL_TAPE.lightened(0.25), 
			Basis(ax, Vector3.UP, ax.cross(Vector3.UP)))
	if h != null and h.has_method("draw_progress"):
		if _argc(h, &"draw_progress") >= 6:
			h.draw_progress(L, k, clampf(done, 0.0, 1.0), v, n, cl)
		else:
			h.draw_progress(L, k, clampf(done, 0.0, 1.0))






















const JOB_WIRE: = "wire"
const JOB_MINE: = "mine"
const JOB_NET: = "net"




const JOB_WALL: = "wall"
















const JOB_TRAPS: = "traps"










const JOB_HMG: = "hmg"




const JOB_SANDBAG: = "sandbag"
const PARAPET_SCRIPT: = preload("res://scripts/world/sandbag_parapet.gd")
const IED_FIELD: = preload("res://scripts/weapons/ied_field.gd")

const ENGINEER_SQUAD: = preload("res://scripts/units/engineer_squad.gd")









const JOB_DUMP: = "dump"


const JOB_IED: = "ied"




















const JOB_SPEED: = {JOB_WIRE: 3.4, JOB_MINE: 4.2, JOB_NET: 2.6, JOB_WALL: 2.4, 
	JOB_TRAPS: 1.4, 




	JOB_HMG: 0.92, 

	JOB_SANDBAG: 1.0, 


	JOB_IED: 2.0}


















func plan_site(c: Vector2i, team: int, meta: Dictionary, within: = CELL) -> Vector2i:
	if net_cells != null:

		if (net_cells as Array).is_empty():
			return NONE
		var f: Vector2i = (net_cells as Array).pop_front()
		works[f] = {"done": 0.0, "crew": [], "team": team, "meta": meta, 
			"speed": float(meta.get("speed", 1.0))}
		_mark_staked(f, true)
		return f
	if plan(c, team, meta):
		return c
	var reach: = maxi(int(floor(within / CELL)), 0)
	var best: = NONE
	var best_d: = 1 << 30
	for dx in range( - reach, reach + 1):
		for dz in range( - reach, reach + 1):
			var n: = Vector2i(c.x + dx, c.y + dz)
			var d: = dx * dx + dz * dz
			if d < best_d and can_place(n):
				best_d = d
				best = n
	if best == NONE and in_bounds(c) and not works.has(c):
		best = c
	if best == NONE:
		return NONE
	works[best] = {"done": 0.0, "crew": [], "team": team, "meta": meta, 
		"speed": float(meta.get("speed", 1.0))}
	_mark_staked(best, true)
	if Net.tells():
		NetWorks.planned(game, best)
	return best







func plan_job(c: Vector2i, kind: String, team: = 0, extra: = {}, judged: = false) -> bool:
	if works.has(c) or ( not judged and not can_place_job(c, kind)):
		return false
	var meta: = {"job": kind}
	meta.merge(extra)
	works[c] = {"done": 0.0, "crew": [], "team": team, 
		"meta": meta, "speed": float(JOB_SPEED.get(kind, 1.0))}
	_mark_staked(c, true)
	if Net.tells():
		NetWorks.planned(game, c)
	return true


















func _crew_cap(c: Vector2i) -> int:
	if not works.has(c):
		return DIG_CREW
	return int((works[c].meta as Dictionary).get("crew", DIG_CREW))


func _call_range(c: Vector2i) -> float:
	if not works.has(c):
		return DIG_CALL
	return float((works[c].meta as Dictionary).get("call", DIG_CALL))






func _work_rate() -> float:
	if game == null or game.get("supply") == null:
		return 1.0
	return maxf(RtsSettings.i().build_rate, 0.05)










const SITE_HANDS_EXP: = 0.6





static func site_hands(n: int, meta: Dictionary = {}) -> float:
	if n <= 1:
		return float(maxi(n, 0))
	var most: = int(meta.get("hands_max", 0))
	if most > 0:
		n = mini(n, most)
	return pow(float(n), float(meta.get("hands_exp", SITE_HANDS_EXP)))




static var _bfl: = -1
static func build_follow() -> bool:
	if _bfl < 0:
		_bfl = 0 if UserArgs.args.has("--nobuildfollow") else 1
	return _bfl == 1










func _chosen(c: Vector2i) -> bool:
	return bool((works[c].get("meta", {}) as Dictionary).get("chosen", false))





func _crowds(c: Vector2i) -> bool:
	var meta: Dictionary = works[c].get("meta", {})
	return meta.has("fob") or meta.has("facility") or meta.has("tower")








func can_place_job(c: Vector2i, kind: String) -> bool:
	match kind:
		JOB_NET: return can_place_netting(c)
		JOB_WIRE: return can_place_surface(c)
		JOB_MINE: return can_place_surface(c, false, false, mines_on_road)

		JOB_TRAPS: return can_place_surface(c, false, not old_trap_bugs())
		JOB_HMG: return can_place_nest(c)

		JOB_SANDBAG: return false

		JOB_IED: return false
		JOB_DUMP: return dump_error(centre_of(c), -1) == ""
		JOB_WALL:
			return game != null and game.walls != null\
			and game.walls.can_place(c)
	return false



func _staked_job(c: Vector2i, kind: String) -> bool:
	return works.has(c) and String((works[c].meta as Dictionary).get("job", "")) == kind










func staked_wall(c: Vector2i) -> bool:
	return _staked_job(c, JOB_WALL)






func job_at(c: Vector2i) -> String:
	if not works.has(c):
		return ""
	return String((works[c].meta as Dictionary).get("job", ""))





func _finish_job(c: Vector2i, meta: Dictionary) -> bool:
	match String(meta.get("job", "")):
		JOB_WIRE:
			place_wire(c)
		JOB_MINE:
			place_mine(c, int(meta.get("team", 0)))
		JOB_NET:
			place_netting(c, int(meta.get("team", 0)))
		JOB_TRAPS:
			place_traps(c)
		JOB_SANDBAG:
			_raise_parapet(c, meta)


		JOB_IED:
			IED_FIELD.planted_job(game, meta)
		JOB_HMG:
			if game == null or not game.has_method("build_mg_nest"):
				return false










			var face: = Vector3.INF
			if meta.has("yaw"):
				var yaw: = float(meta.get("yaw", 0.0))
				face = Vector3(sin(yaw), 0.0, cos(yaw))




			if bool(meta.get("lip", false)):
				var side: = int(meta.get("team", 0))
				var at0: Vector3 = meta.get("at", centre_of(c))
				var out0: Vector3 = meta.get("out", Vector3.ZERO)
				var re: = nest_lip(at0, side, out0, c)
				if not re.is_empty() and bool(re.ok):
					game.build_mg_nest(re.at, side, face, re.out)
				elif not re.is_empty():
					game.build_mg_nest(at0, side, face, out0)
				else:
					game.build_mg_nest(at0, side, face)
				return true




			if nest_over_channel(c):
				var side2: = int(meta.get("team", 0))
				var re2: = nest_lip(centre_of(c), side2, 
					face if face != Vector3.INF else Vector3.ZERO, c)
				if not re2.is_empty() and bool(re2.ok):
					game.build_mg_nest(re2.at, side2, face, re2.out)
					return true
			game.build_mg_nest(centre_of(c), int(meta.get("team", 0)), face)
		JOB_WALL:
			if game == null or game.walls == null:
				return false
			game.walls.raise_wall(c, int(meta.get("team", 0)))
		JOB_DUMP:



			var d = fixtures.get(c)
			if d == null or not is_instance_valid(d):
				d = _make_dump(c, int(meta.get("team", 0)), meta)
			if d == null:
				return false
			d.raise()
		_:
			return false
	return true


func unplan(c: Vector2i) -> bool:
	if not works.has(c):
		return false
	_release_crew(c)
	_drop_parapet_work(c)
	works.erase(c)
	_mark_staked(c, false)
	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.UNPLAN, c])
	return true


func staked(c: Vector2i) -> bool:
	return works.has(c)




func work_progress(c: Vector2i) -> float:
	return works[c].get("done", 0.0) if works.has(c) else 0.0




















const DIG_STAND: = 1.52
const DIG_REACH: = 0.52
const DIG_LANES: = [0.0, 1.05, -1.05]


func dig_stand(c: Vector2i, i: int, from: = Vector3.INF) -> Vector3:
	if c.x >= TunnelNet.KEY_X:

		return game.tunnels.dig_stand(c, i, from) if game != null\
		and game.get("tunnels") != null else centre_of(c)

	if c.x >= LINE_X:
		return _line_point(c, i, false, from)
	if c.x >= SECTION_X:
		return _section_point(c, i, false, from)


	if game != null and game.get("tunnels") != null and game.tunnels.dig_from_below(c):
		return game.tunnels.exit_dig_stand(c, i)
	var ring: = _site_stand(c)
	if not ring.is_empty():
		return ring[i % ring.size()]
	var n: = _inside_work_neighbor(c, from)
	if n != NONE:
		return _inside_dig_point(c, n, i, false)
	return _dig_point(c, i, DIG_STAND)


func dig_focus(c: Vector2i, i: int, from: = Vector3.INF) -> Vector3:
	if c.x >= TunnelNet.KEY_X:
		return game.tunnels.dig_focus(c, i, from) if game != null\
		and game.get("tunnels") != null else centre_of(c)
	if c.x >= LINE_X:
		return _line_point(c, i, true, from)
	if c.x >= SECTION_X:
		return _section_point(c, i, true, from)
	if game != null and game.get("tunnels") != null and game.tunnels.dig_from_below(c):
		return game.tunnels.exit_dig_focus(c, i)
	var ring: = _site_stand(c)
	if not ring.is_empty():


		var p: Vector3 = ring[i % ring.size()]
		var at: Vector3 = (works[c].meta as Dictionary).get("stand_at", p)
		return p + Vector3(at.x - p.x, 0.0, at.z - p.z).limit_length(1.0)
	var n: = _inside_work_neighbor(c, from)
	if n != NONE:
		return _inside_dig_point(c, n, i, true)
	return _dig_point(c, i, DIG_REACH)





func _site_stand(c: Vector2i) -> Array:
	if not works.has(c):
		return []
	var pts = (works[c].get("meta", {}) as Dictionary).get("stand", null)
	return pts if pts is Array else []






func can_dig_from_inside(c: Vector2i, from: Vector3) -> bool:
	if c.x >= TunnelNet.KEY_X:
		return true
	if game != null and game.get("tunnels") != null and game.tunnels.dig_from_below(c):
		return true
	if c.x >= LINE_X:


		var L: = line_of(c)
		var h = _line_jobs.get(L.job) if L != null else null
		return h != null and h.has_method("from_inside") and bool(h.from_inside(L, c.y, from))
	if c.x >= SECTION_X:
		var s: = stroke_of(c)
		return s != null and _section_inside_end(s, c.y, from) >= 0.0
	return _inside_work_neighbor(c, from) != NONE







func _inside_work_neighbor(c: Vector2i, from: Vector3) -> Vector2i:
	if not works.has(c) or not (works[c].get("meta", {}) as Dictionary).is_empty()\
	or from == Vector3.INF or from.y > - DEPTH * 0.45\
	or not contains_point(from):
		return NONE
	var best: = NONE
	var best_d: = INF
	for d: Vector2i in DIRS:
		var n: = c + d
		if not cells.has(n):
			continue
		var gap: = centre_of(n).distance_squared_to(from)
		if gap < best_d:
			best_d = gap
			best = n
	return best


func _inside_dig_point(c: Vector2i, n: Vector2i, i: int, focus: bool) -> Vector3:
	var dc: = n - c
	var into: = Vector3(float(dc.x), 0.0, float(dc.y))
	var along: = Vector3( - into.z, 0.0, into.x)
	var boundary: = centre_of(c) + into * (CELL * 0.5)
	var lane: float = DIG_LANES[i % DIG_LANES.size()]
	if focus:


		return boundary - into * 0.1 + along * lane + Vector3.UP * -0.28

	return boundary + into * (WALL + 0.5) + along * lane + Vector3.UP * - DEPTH


func _dig_point(c: Vector2i, i: int, offset: float) -> Vector3:
	var w: = centre_of(c)
	var ax: = _work_axis(c)
	var perp: = Vector3( - ax.z, 0.0, ax.x)
	var lane: float = DIG_LANES[i % DIG_LANES.size()]
	var side: = 1.0 if i % 2 == 0 else -1.0



	var row: = 1.0 + float(i / (DIG_LANES.size() * 2))
	return w + ax * lane + perp * (offset * side * row)





func _work_axis(c: Vector2i) -> Vector3:
	if c.x >= TunnelNet.KEY_X:
		return Vector3.RIGHT
	if c.x >= LINE_X:
		return _line_axis(c)
	if c.x >= SECTION_X:
		return _section_axis(c)
	for di in [0, 2]:
		var d: = DIRS[di]
		if cells.has(c + d) or cells.has(c - d)\
		or works.has(c + d) or works.has(c - d):
			return Vector3(float(d.x), 0.0, float(d.y))
	return Vector3.RIGHT


func crew_index(c: Vector2i, s: Soldier) -> int:
	if not works.has(c):
		return -1
	return (works[c].crew as Array).find(s)


func _release_crew(c: Vector2i) -> void :
	if not works.has(c):
		return
	for s in works[c].crew:
		if is_instance_valid(s) and s.brain != null and is_instance_valid(s.brain):
			if s.brain.dig_cell == c:
				s.brain.stop_digging()
	(works[c].crew as Array).clear()




















































func _assign_crews() -> void :


	_dig = game.tunnels.dig if DigParty.on and game != null and game.get("tunnels") != null\
	and game.tunnels != null else null
	if _dig != null:
		_dig.muster(_assign_since)
	_assign_since = 0.0
	var live: = {}
	var hiring: = {}
	var open: = _crew_open(live, hiring)
	if open.is_empty():
		return
	if not old_assign or assign_ab:
		_crew_near(open)
	for s: Soldier in game.soldiers:
		if not _crew_free(s, live, hiring):
			continue
		var br = s.brain
		var pick: Array = _crew_pick_old(s, br, open) if old_assign\
		else _crew_pick(s, br, open)
		if assign_ab:
			var other: Array = _crew_pick(s, br, open) if old_assign\
			else _crew_pick_old(s, br, open)
			assign_ab_men += 1
			if other[0] != pick[0] or other[1] != pick[1]:
				assign_mismatch += 1
				if assign_mismatch <= 8:
					print("[assign] %s at %v: %s pass %s, %s pass %s" % [s.name, 
						s.global_position, "old" if old_assign else "near", str(pick), 
						"near" if old_assign else "old", str(other)])
		_crew_take(s, br, pick[0], pick[1])




var _dig: DigParty = null
var _assign_since: = 0.0


static var old_assign: = UserArgs.args.has("--oldassign")


static var assign_ab: = false
static var assign_ab_men: = 0
static var assign_mismatch: = 0


const ASSIGN_CELL: = DIG_CALL


const ASSIGN_SLACK: = 1.0




var _near_at: = PackedVector3Array()
var _near_reach2: = PackedFloat64Array()
var _near_flags: = PackedByteArray()
var _near_cap: = PackedInt32Array()
var _near_grid: = {}
var _near_far: = {}

var _near_seen: = PackedInt32Array()
var _near_mark: = 0







func _crew_open(live: Dictionary, hiring: Dictionary) -> Array[Vector2i]:
	var open: Array[Vector2i] = []
	for c: Vector2i in works:
		var crew: Array = works[c].crew

		var seated: bool = _dig != null and not crew.is_empty() and DigParty.is_job(self, c)
		for i in range(crew.size() - 1, -1, -1):
			var s = crew[i]


			if not is_instance_valid(s) or s.dead or s.downed\
			or s.brain == null or not is_instance_valid(s.brain)\
			or s.brain.dig_cell != c or not s.brain.can_dig()\
			or not s.brain.dig_in_range(centre_of(c))\
			or (_chosen(c) and not _ordered_to(s.brain, c))\
			or (seated and not _dig.holds(s)):
				if is_instance_valid(s) and s.brain != null\
				and is_instance_valid(s.brain) and s.brain.dig_cell == c:
					s.brain.stop_digging()
				crew.remove_at(i)
			else:
				live[s] = true


				if s.brain.state != SoldierBrain.State.DIG and CREW_CALL_BACK.call_back(s.brain):
					s.brain.start_digging(c)


		if c.x >= TunnelNet.KEY_X and (game == null or game.get("tunnels") == null
				or not game.tunnels.diggable(c)):
			continue

		if c.x < TunnelNet.KEY_X and TunnelExit.waits(game, c):
			continue


		if crew.size() < _crew_cap(c) or _is_site(c):
			open.append(c)
			hiring[works[c].team] = true
	return open





func _crew_free(s: Soldier, live: Dictionary, hiring: Dictionary) -> bool:
	if live.has(s) or s.dead or s.downed or not hiring.has(s.team):
		return false
	var br = s.brain



	if br == null or not is_instance_valid(br) or not br.can_dig():
		return false



	if TroopBay.boarding(s):
		return false
	return true






func _crew_pick_old(s: Soldier, br, open: Array[Vector2i]) -> Array:
	var best: = Vector2i(-9999, -9999)





	var best_d: = INF




	var follow: = Vector2i(-9999, -9999)
	var follow_d: = INF
	var following: bool = build_follow() and br.build_ordered and br.has_order()
	for c: Vector2i in open:
		if works[c].team != s.team:
			continue

		if _dig != null and DigParty.is_job(self, c) and not _dig.may(s, c):
			continue



		if _ordered_to(br, c):
			best = c
			break


		if _chosen(c):
			continue
		if (works[c].crew as Array).size() >= _crew_cap(c):
			continue




		if br.refuses_dig(c):
			continue
		var at: = centre_of(c)
		var d: = s.global_position.distance_squared_to(at)




		if not br.dig_in_range(at):







			if following and d < follow_d\
			and at.distance_to(br.order_at) < SoldierBrain.BUILD_FOLLOW\
			and _same_storey_work(c, at, br.order_at):
				follow_d = d
				follow = c
			continue
		var reach: = _call_range(c)
		if d >= minf(best_d, reach * reach):
			continue
		best_d = d
		best = c
	if best.x < -9000 and follow.x > -9000:
		return [follow, true]
	return [best, false]



func _crew_near(open: Array[Vector2i]) -> void :
	var n: = open.size()
	_near_at.resize(n)
	_near_reach2.resize(n)
	_near_flags.resize(n)
	_near_cap.resize(n)
	if _near_seen.size() < n:
		_near_seen.resize(n)
	_near_grid = {}
	_near_far = {}
	for i in n:
		var c: Vector2i = open[i]
		var w: = centre_of(c)
		_near_at[i] = w
		var reach: = _call_range(c)
		_near_reach2[i] = reach * reach
		_near_flags[i] = (1 if _is_site(c) else 0) | (2 if _chosen(c) else 0)\
		| (4 if _dig != null and DigParty.is_job(self, c) else 0)
		_near_cap[i] = _crew_cap(c)
		var team: = int(works[c].team)
		var g = _near_grid.get(team)
		if g == null:
			g = {}
			_near_grid[team] = g
		var k: = Vector2i(floori(w.x / ASSIGN_CELL), floori(w.z / ASSIGN_CELL))
		var b = g.get(k)
		if b == null:
			b = []
			g[k] = b
		b.append(i)
		if reach > float(_near_far.get(team, 0.0)):
			_near_far[team] = reach
	_near_mark = 0
	_near_seen.fill(0)





func _crew_pick(s: Soldier, br, open: Array[Vector2i]) -> Array:
	var grid = _near_grid.get(int(s.team))
	if grid == null:
		return [NONE, false]
	var at: = _near_at
	var reach2: = _near_reach2
	var o: Vector3 = br.order_at


	if br.build_ordered and o.is_finite():
		var first: = -1
		for gz in range(floori((o.z - ASSIGN_SLACK) / ASSIGN_CELL), 
				floori((o.z + ASSIGN_SLACK) / ASSIGN_CELL) + 1):
			for gx in range(floori((o.x - ASSIGN_SLACK) / ASSIGN_CELL), 
					floori((o.x + ASSIGN_SLACK) / ASSIGN_CELL) + 1):
				var b = grid.get(Vector2i(gx, gz))
				if b == null:
					continue
				for i: int in b:
					if (first < 0 or i < first) and (_near_flags[i] & 1) != 0\
					and ((_near_flags[i] & 4) == 0 or _dig.may(s, open[i])):
						var w: = at[i]
						if Vector2(o.x - w.x, o.z - w.z).length_squared() < 0.25:
							first = i
		if first >= 0:
			return [open[first], false]
	var pos: = s.global_position
	var following: bool = build_follow() and br.build_ordered and br.has_order()
	var far: = float(_near_far.get(int(s.team), 0.0)) + ASSIGN_SLACK
	_near_mark += 1
	var mark: = _near_mark

	var cand: = PackedVector2Array()
	for gz in range(floori((pos.z - far) / ASSIGN_CELL), floori((pos.z + far) / ASSIGN_CELL) + 1):
		for gx in range(floori((pos.x - far) / ASSIGN_CELL), floori((pos.x + far) / ASSIGN_CELL) + 1):
			var b = grid.get(Vector2i(gx, gz))
			if b == null:
				continue
			for i: int in b:
				var d: = pos.distance_squared_to(at[i])
				if d < reach2[i] or (following\
				and at[i].distance_to(o) < SoldierBrain.BUILD_FOLLOW):
					_near_seen[i] = mark
					cand.append(Vector2(d, float(i)))
	if following:
		var fr: = SoldierBrain.BUILD_FOLLOW + ASSIGN_SLACK
		for gz in range(floori((o.z - fr) / ASSIGN_CELL), floori((o.z + fr) / ASSIGN_CELL) + 1):
			for gx in range(floori((o.x - fr) / ASSIGN_CELL), floori((o.x + fr) / ASSIGN_CELL) + 1):
				var b = grid.get(Vector2i(gx, gz))
				if b == null:
					continue
				for i: int in b:
					if _near_seen[i] != mark\
					and at[i].distance_to(o) < SoldierBrain.BUILD_FOLLOW:
						_near_seen[i] = mark
						cand.append(Vector2(pos.distance_squared_to(at[i]), float(i)))
	if cand.is_empty():
		return [NONE, false]
	cand.sort()
	var follow: = NONE
	for e: Vector2 in cand:
		var i: = int(e.y)
		var c: Vector2i = open[i]
		if (_near_flags[i] & 4) != 0 and not _dig.may(s, c):
			continue
		if (_near_flags[i] & 2) != 0:
			continue
		if (works[c].crew as Array).size() >= _near_cap[i]:
			continue
		if br.refuses_dig(c):
			continue
		var w: = at[i]
		if not br.dig_in_range(w):


			if following and follow.x < -9000\
			and w.distance_to(o) < SoldierBrain.BUILD_FOLLOW\
			and _same_storey_work(c, w, o):
				follow = c
			continue
		if e.x >= reach2[i]:
			continue
		return [c, false]
	if follow.x > -9000:
		return [follow, true]
	return [NONE, false]




func _crew_take(s: Soldier, br, c: Vector2i, follows: bool) -> void :
	if c.x < -9000:
		return
	if follows:



		var ord: Array = [centre_of(c), SoldierBrain.BUILD_ORDER_RADIUS]
		if is_section(c):
			var st: = stroke_of(c)
			if st != null:
				var so: Array = stroke_order(st.id)
				if so[0] != Vector3.INF:
					ord = so
		elif is_line_key(c):
			var lo: Array = line_order(c.x - LINE_X)
			if lo[0] != Vector3.INF:
				ord = lo
		br.follow_build(ord[0], float(ord[1]))
	if _dig != null and DigParty.is_job(self, c):
		_dig.take(s, c)
	(works[c].crew as Array).append(s)
	br.start_digging(c)











func next_work(team: int, at: Vector3, r: float) -> Vector3:
	var best: = Vector3.INF
	var bd: = r * r
	for c: Vector2i in works:
		var wk: Dictionary = works[c]
		if int(wk.get("team", -1)) != team or _chosen(c):
			continue
		var meta: Dictionary = wk.get("meta", {})
		if meta.has("repair") or meta.has("salvage"):
			continue
		var p: = centre_of(c)
		var d: = Vector2(p.x - at.x, p.z - at.z).length_squared()
		if d >= bd or not _same_storey_work(c, p, at):
			continue
		bd = d
		best = p
	return best


func _same_storey_work(c: Vector2i, at: Vector3, order_at: Vector3) -> bool:
	var work_below: bool = TunnelNet.under_deck(at)
	if not work_below and game != null and game.get("tunnels") != null\
	and game.tunnels.dig_from_below(c):
		work_below = true
	if work_below == TunnelNet.under_deck(order_at):
		return true






	if work_below and not TunnelNet.under_deck(order_at) and game != null\
	and game.get("tunnels") != null:
		for e in game.tunnels.entrances:
			if is_instance_valid(e) and e.surface_point().distance_to(order_at) < 2.5:
				return true
	return false




func _is_site(c: Vector2i) -> bool:
	var meta: Dictionary = works[c].get("meta", {})



	return not meta.is_empty() and not meta.has("job") and not meta.has("stroke")\
	and not meta.has("tunnel")





func _ordered_to(br, c: Vector2i) -> bool:
	if not br.build_ordered or not _is_site(c):
		return false
	var w: = centre_of(c)
	var o: Vector3 = br.order_at
	return Vector2(o.x - w.x, o.z - w.z).length_squared() < 0.25









func _tick_works(delta: float) -> void :
	_assign_t -= delta
	_assign_since += delta
	if _assign_t <= 0.0:
		_assign_t = 0.5
		_assign_crews()

	var rate: = _work_rate()
	var done: Array = []
	for c: Vector2i in works:
		var hands: = 0
		var quick: = 0.0
		var mend: = -1
		for s in works[c].crew:
			if is_instance_valid(s) and s.digging:
				hands += 1

				if mend < 0:
					mend = 1 if ENGINEER_SQUAD.mend_work(works[c].get("meta", {})) else 0
				if mend == 1:
					quick += ENGINEER_SQUAD.hands_k(s) - 1.0

				quick += SupportSquad.build_k(s) - 1.0


		if hands <= 0 or works[c].has("halt") or works[c].has("owed"):
			continue
		var before: float = works[c].done




		var pace: float = works[c].get("speed", 1.0)


		var eff: = float(hands)
		if hands > 1 and _crowds(c):
			eff = site_hands(hands, works[c].get("meta", {}))
		if quick > 0.0:
			eff *= 1.0 + quick / float(hands)
		works[c].done = before + delta * eff * pace * rate / DIG_TIME





		if int(works[c].done * 40.0) != int(before * 40.0):
			_mark_work(c)
		if works[c].done >= 1.0:
			done.append(c)

	if done.is_empty():
		return








	for c: Vector2i in done:
		works[c]["owed"] = true
	_dig_owed.append(done)
	if game == null or not game.has_method("_idle_work"):
		finish_owed()



var _dig_owed: Array = []




func machine_work(c: Vector2i, amount: float) -> bool:
	if not works.has(c) or works[c].has("halt") or works[c].has("owed"):
		return false
	var before: float = works[c].done
	works[c].done = before + amount
	if int(works[c].done * 40.0) != int(before * 40.0):
		_mark_work(c)
	if works[c].done >= 1.0:
		works[c]["owed"] = true
		_dig_owed.append([c])
		if game == null or not game.has_method("_idle_work"):
			finish_owed()
	return true



func machine_site(c: Vector2i, hands: float, delta: float) -> bool:
	if not works.has(c):
		return false
	works[c]["machine_at"] = SimClock.ms()
	return machine_work(c, delta * hands * float(works[c].get("speed", 1.0)) * _work_rate() / DIG_TIME)



func machine_on(c: Vector2i) -> bool:
	return works.has(c) and SimClock.ms() - int(works[c].get("machine_at", -100000)) < 1500






func build_now(keys: Array) -> int:
	var batch: Array = []
	for c in keys:
		if not (c is Vector2i) or not works.has(c) or works[c].has("owed") or works[c].has("halt"):
			continue
		works[c].done = 1.0
		works[c]["owed"] = true
		_mark_work(c)
		batch.append(c)
	if batch.is_empty():
		return 0
	_dig_owed.append(batch)
	if game == null or not game.has_method("_idle_work"):
		finish_owed()
	return batch.size()








func finish_owed(one: = false) -> bool:
	if _dig_owed.is_empty():
		return false
	var batches: Array
	if one:
		batches = [_dig_owed.pop_front()]
	else:
		batches = _dig_owed
		_dig_owed = []
	for done: Array in batches:
		if NetWorks.outer(game):
			NetWorks.root(game, finish_works.bind(done), [NetWorks.Ev.DONE, done])
		else:
			finish_works(done)
	return true






func finish_works(done: Array) -> void :


	var lo: = Vector2(1000000000.0, 1000000000.0)
	var hi: = Vector2(-1000000000.0, -1000000000.0)
	var dug: = 0
	var new_cells: Array = []
	var laid: = 0
	var built: Array = []


	var solid: = 0

	var sdug: = 0
	var srect: = Rect2()


	var lflush: = {}


	var lpatches: Array = []


	var trap_ids: Array = []
	for c: Vector2i in done:
		if not works.has(c):
			continue
		_release_crew(c)
		var meta: Dictionary = works[c].get("meta", {})



		var team_of: int = works[c].get("team", 0)
		works.erase(c)
		_mark_staked(c, false)
		if meta.has("stroke"):


			var st: Stroke = strokes.get(int(meta.get("stroke", 0)))
			var sk: = int(meta.get("section", 0))
			if st != null and runs != null and sk < st.dug.size() and st.dug[sk] == 0:
				var sr: = _dig_section(st, sk)
				srect = srect.merge(sr) if sdug > 0 else sr
				sdug += 1
			continue
		if meta.has("line"):




			var L: Line = lines.get(int(meta.get("line", 0)))
			var lk: = int(meta.get("section", 0))
			var lh = _line_jobs.get(L.job) if L != null else null
			if lh != null and lk >= 0 and lk < L.laid.size() and L.laid[lk] == 0:
				var res: Dictionary = lh.lay(L, lk)
				L.laid[lk] = 1
				_mark_line(L)
				lflush[lh] = true
				if bool(res.get("solid", false)):
					_line_patch(lpatches, res.get("rect", Rect2()), res.get("ids", []))
			continue
		if meta.is_empty():
			cells[c] = true
			dug += 1
			new_cells.append(c)
			var w: = centre_of(c)
			lo = Vector2(minf(lo.x, w.x - CELL), minf(lo.y, w.z - CELL))
			hi = Vector2(maxf(hi.x, w.x + CELL), maxf(hi.y, w.z + CELL))
		elif meta.has("job"):










			meta = meta.duplicate()
			meta["team"] = team_of


			if Net.puppet() and String(meta.get("job", "")) in [JOB_WIRE, JOB_MINE, JOB_NET]:
				continue
			if _finish_job(c, meta):
				laid += 1










				var jb: = String(meta.get("job", ""))
				if jb == JOB_WALL or (jb == JOB_TRAPS and not old_trap_bugs()):
					var ww: = centre_of(c)
					lo = Vector2(minf(lo.x, ww.x - CELL), 
						minf(lo.y, ww.z - CELL))
					hi = Vector2(maxf(hi.x, ww.x + CELL), 
						maxf(hi.y, ww.z + CELL))
					solid += 1
					if jb == JOB_TRAPS and traps.has(c):
						trap_ids.append_array(traps[c].get("boxes", []))
		else:






			built.append([c, meta])
	_work_redraw = true
	if not lflush.is_empty():
		var tln: = _pb()
		for lh in lflush:
			lh.flush()
		for lp: Array in lpatches:
			_announce_lines(lp[0], lp[1])
		_pe(&"trench_lines", tln)
		if game != null and game.has_method("on_sound") and sdug == 0 and dug == 0\
		and solid == 0:
			game.on_sound(null, centre_of(done[0]), Game.Sfx.RESUPPLY, false)
	for b in built:
		work_finished.emit(b[0], b[1])


		if DigParty.on and ((b[0] as Vector2i).x >= TunnelNet.KEY_X or bool((b[1] as Dictionary).get("from_below", false))):
			_assign_t = 0.0
	if sdug > 0:



		var tcut: = _pb()
		_cut_stroke_ground(srect)
		_pe(&"trench_cut", tcut)
		if game != null:
			var sc: = srect.get_center()
			game.on_sound(null, Vector3(sc.x, 0.0, sc.y), Game.Sfx.RESUPPLY, false)
		if dug <= 0 and solid <= 0 and laid <= 0:
			return
	if dug <= 0 and solid <= 0 and laid > 0:



		var only_nets: = true
		for k: Vector2i in done:
			if k.x < SECTION_X and not netting.has(k):
				only_nets = false
				break
		if only_nets:
			return


		var tmj: = _pb()

		_absorb_hint = []
		_absorb_partial = true
		rebuild()
		_pe(&"trench_mesh", tmj)
		return
	if dug <= 0 and solid <= 0:




		return
	var tmesh: = _pb()


	_absorb_hint = new_cells
	_absorb_partial = true
	rebuild()
	_pe(&"trench_mesh", tmesh)






	if game != null and game.has_method("rebuild_terrain_near"):




		var tloc: = _pb()
		game.rebuild_terrain_near(Rect2(lo, hi - lo), dug > 0)
		_pe(&"trench_local", tloc)

		if not trap_ids.is_empty() and game.has_method("_after_geometry_change"):
			var tids: = PackedInt32Array()
			for id in trap_ids:
				tids.append(int(id))
			game._after_geometry_change(tids, [])
	if game != null:


		game.on_sound(null, centre_of(done[0]), Game.Sfx.RESUPPLY, false)




func cell_of(p: Vector3) -> Vector2i:
	return Vector2i(int(floor((p.x - origin) / CELL)), int(floor((p.z - origin) / CELL)))


func centre_of(c: Vector2i) -> Vector3:
	if c.x >= TunnelNet.KEY_X:

		if game != null and game.get("tunnels") != null:
			return game.tunnels.centre_of_key(c)
		return Vector3(1000000.0, 0.0, 1000000.0)
	if c.x >= LINE_X:
		return _line_mid(c)
	if c.x >= SECTION_X:
		return _section_mid(c)
	return Vector3(origin + (float(c.x) + 0.5) * CELL, 0.0, 
		origin + (float(c.y) + 0.5) * CELL)






func _section_mid(c: Vector2i) -> Vector3:
	var s: = stroke_of(c)
	if s == null or c.y < 0 or c.y >= s.spans.size():
		return Vector3(1000000.0, 0.0, 1000000.0)
	var m: = s.mid(c.y)
	return Vector3(m.x, 0.0, m.y)



func _section_axis(c: Vector2i) -> Vector3:
	var s: = stroke_of(c)
	if s == null or not TrenchBrush.is_line(s.kind) or c.y >= s.spans.size():
		return Vector3.RIGHT
	var span: = s.spans[c.y]
	var d: = TrenchBrush.point_at(s.line, s.arc, span.y, 0.0)\
	- TrenchBrush.point_at(s.line, s.arc, span.x, 0.0)
	if d.length_squared() < 1e-06:
		return Vector3.RIGHT
	d = d.normalized()
	return Vector3(d.x, 0.0, d.y)


func has(c: Vector2i) -> bool:
	return cells.has(c)


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < gn and c.y < gn





func contains_point(p: Vector3) -> bool:
	return cells.has(cell_of(p)) or (runs != null and runs.contains(p))


func floor_y(p: Vector3) -> float:
	return - DEPTH if contains_point(p) else 0.0





var runs: TrenchRuns = null




func has_channels() -> bool:
	return not cells.is_empty() or runs != null











func traversal_between(from: Vector3, to: Vector3, inside_now: bool, 
		probe: = 1.35) -> Dictionary:





	if runs != null:


		return runs.crossing(from, to, inside_now and runs.contains(from), probe)
	var got: = {}
	if not cells.is_empty():
		got = _lattice_traversal(from, to, 
			inside_now and cells.has(cell_of(from)), probe)
	if got.is_empty() and runs != null:
		got = runs.crossing(from, to, inside_now and runs.contains(from), probe)
	return got


func _lattice_traversal(from: Vector3, to: Vector3, inside_now: bool, 
		probe: = 1.35) -> Dictionary:
	var flat: = to - from
	flat.y = 0.0
	var total: = minf(flat.length(), probe)
	if total < 0.05:
		return {}
	var dir: = flat.normalized()
	var steps: = maxi(2, int(ceil(total / 0.12)))
	var prev: = Vector3(from.x, 0.0, from.z)
	var prev_inside: = inside_now
	for i in range(1, steps + 1):
		var p: = Vector3(from.x, 0.0, from.z) + dir * (total * float(i) / float(steps))
		var now_inside: = cells.has(cell_of(p))
		if now_inside == prev_inside:
			prev = p
			continue



		var a: = prev
		var b: = p
		for _k in 7:
			var m: = a.lerp(b, 0.5)
			if cells.has(cell_of(m)) == prev_inside:
				a = m
			else:
				b = m
		var entering: = now_inside
		var sample_inside: = b if entering else a
		var c: = cell_of(sample_inside)
		if not cells.has(c):
			return {}
		var centre: = centre_of(c)
		var raw: = a.lerp(b, 0.5)
		var rel: = raw - centre
		var out: = Vector3.ZERO
		var boundary: = raw
		var along_limit: = CELL * 0.5 - 0.62
		if absf(rel.x) >= absf(rel.z):
			out = Vector3(signf(rel.x), 0.0, 0.0)
			boundary.x = centre.x + out.x * CELL * 0.5
			boundary.z = clampf(raw.z, centre.z - along_limit, centre.z + along_limit)
		else:
			out = Vector3(0.0, 0.0, signf(rel.z))
			boundary.z = centre.z + out.z * CELL * 0.5
			boundary.x = clampf(raw.x, centre.x - along_limit, centre.x + along_limit)
		var inside: = boundary - out * (WALL + 0.5)
		inside.y = - DEPTH
		var outside: = boundary + out * 0.62
		outside.y = 0.0
		return {
			"entering": entering, 
			"inside": inside, 
			"outside": outside, 
			"direction": - out if entering else out, 



			"crest": boundary - out * WALL\
			+ Vector3.UP * lip_grip_height(boundary, out), 
		}
	return {}








const RUNS_SURFACE_CLEAR: = 0.9







func _runs_clear(c: Vector2i, clear: float) -> bool:
	if runs == null:
		return true
	var w: = centre_of(c)
	var h: = CELL * 0.5
	if not (runs.owns(w.x - h, w.z - h) or runs.owns(w.x + h, w.z - h)
			or runs.owns(w.x - h, w.z + h) or runs.owns(w.x + h, w.z + h)):
		return true
	for j in 9:
		for i in 9:
			if runs.sdf(w.x - h + CELL * float(i) / 8.0, 
					w.z - h + CELL * float(j) / 8.0) < clear:
				return false
	return true


func can_place(c: Vector2i) -> bool:
	if not in_bounds(c) or cells.has(c) or works.has(c):
		return false
	var w: = centre_of(c)
	if absf(w.x) > half - CELL or absf(w.z) > half - CELL:
		return false

	if Terraces.on and Terraces.rock_near(w, CELL * 0.75):
		return false




	if _carve_near(w, CELL * 0.5):
		return false
	if game == null or game.arena == null:
		return true
	if _on_way(w) or _on_point(w, CELL * 0.5):
		return false
	return not _box_near(w, CELL * 0.5 + 0.15)



















func _box_near(w: Vector3, r: float) -> bool:
	var arena = game.arena
	var list: Array = arena.boxes
	var skip_dead: = dead_box_fix()
	if arena.has_method("_near_boxes"):
		for i in arena._near_boxes(w, r, list.size()):
			var nb: Dictionary = list[i]
			if skip_dead and nb.get("dead", false):
				continue
			var nc: Vector3 = nb.center
			var ns: Vector3 = nb.size
			if absf(w.x - nc.x) < ns.x * 0.5 + r and absf(w.z - nc.z) < ns.z * 0.5 + r:
				return true
		return false
	for b in list:
		if skip_dead and b.get("dead", false):
			continue
		var bc: Vector3 = b.center
		var bs: Vector3 = b.size
		if absf(w.x - bc.x) < bs.x * 0.5 + r and absf(w.z - bc.z) < bs.z * 0.5 + r:
			return true
	return false




static var _dbf: = -1
static func dead_box_fix() -> bool:
	if _dbf < 0:
		_dbf = 0 if UserArgs.args.has("--nodeadboxfix") else 1
	return _dbf == 1













func blocked_at(w: Vector3, r: float) -> bool:
	if _carve_near(w, r):
		return true


	if Terraces.on and Terraces.rock_near(w, r):
		return true
	var q: = Vector2(w.x, w.z)
	for h: Rect2 in holes:
		if h.grow(r).has_point(q):
			return true
	if game == null or game.arena == null:
		return false
	if _on_way(w, r - WAY_SHOULDER) or _box_near(w, r) or _on_point(w, r):
		return true
	var arena = game.arena
	return arena.has_method("building_at") and arena.building_at(w) != null







const WAY_SHOULDER: = 1.8





















func _on_point(w: Vector3, r: float) -> bool:
	return CapturePoints.ground_error(game, w, r) != ""


func _on_way(w: Vector3, r: = CELL * 0.5) -> bool:
	var graded: = game.arena.get("way") as WayField
	return graded != null and graded.live()\
	and graded.covers(Vector2(w.x, w.z), r)


func place(c: Vector2i) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, place.bind(c), [NetWorks.Ev.CELL, c, true]))
	if not can_place(c):
		return false
	cells[c] = true
	return true


func erase_cell(c: Vector2i) -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, erase_cell.bind(c), [NetWorks.Ev.CELL, c, false])
		return
	cells.erase(c)
	cells_erased += 1
	unplan(c)
	ramps.erase(c)
	netting.erase(c)
	net_torn.erase(c)
	net_team.erase(c)
	wire.erase(c)
	mines.erase(c)
	remove_traps(c)
	remove_nest(c)










func remove_traps(c: Vector2i) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, remove_traps.bind(c), [NetWorks.Ev.TRAPS, c, false]))
	if not traps.has(c):
		return false
	var ids: Array = traps[c].get("boxes", [])
	if game != null and game.arena != null:
		for id in ids:
			game.arena.remove_box(int(id))
	traps.erase(c)



	if not old_trap_bugs():
		_trap_sig = -1
		_flush_traps()
		var w: = centre_of(c)
		_announce_lines(Rect2(w.x - CELL, w.z - CELL, CELL * 2.0, CELL * 2.0), ids)
	return true






static var _otb: = -1
static func old_trap_bugs() -> bool:
	if _otb < 0:
		_otb = 1 if UserArgs.args.has("--oldtrapbugs") else 0
	return _otb == 1




















func can_place_surface(c: Vector2i, ignore_walls: = false, ignore_traps: = false, way_ok: = false) -> bool:
	if not in_bounds(c) or cells.has(c) or works.has(c)\
	or wire.has(c) or mines.has(c) or traps.has(c):
		return false
	var w: = centre_of(c)
	if absf(w.x) > half - CELL or absf(w.z) > half - CELL:
		return false
	if Terraces.on and Terraces.rock_near(w, CELL * 0.75):
		return false
	if _carve_near(w, CELL * 0.5):
		return false
	if not _runs_clear(c, RUNS_SURFACE_CLEAR):
		return false
	if game == null or game.arena == null:
		return true
	if ( not way_ok and _on_way(w)) or _on_point(w, CELL * 0.5):
		return false
	var r: = CELL * 0.5
	var skip_dead: = dead_box_fix()
	for b in game.arena.boxes:
		if ignore_walls and b.get("wall", false):
			continue
		if ignore_traps and b.get("trap", false):
			continue

		if skip_dead and b.get("dead", false):
			continue
		var bc: Vector3 = b.center
		var bs: Vector3 = b.size
		if absf(w.x - bc.x) < bs.x * 0.5 + r and absf(w.z - bc.z) < bs.z * 0.5 + r:
			return false
	return true



















func can_place_nest(c: Vector2i, over_ok: = false) -> bool:
	if not in_bounds(c) or works.has(c) or wire.has(c) or mines.has(c)\
	or traps.has(c) or nests.has(c):
		return false
	var w: = centre_of(c)
	if absf(w.x) > half - CELL or absf(w.z) > half - CELL:
		return false
	if _on_way(w) or _on_point(w, CELL * 0.5):
		return false
	if not over_ok and nest_over_channel(c):
		return false

	if parapet_near(w, 1.4) != null:
		return false
	return true





func nest_over_channel(c: Vector2i) -> bool:
	if not MgNest.lip_on:
		return false
	var w: = centre_of(c)
	for o: Vector3 in [Vector3.ZERO, Vector3(1.2, 0.0, 0.0), Vector3(-1.2, 0.0, 0.0), 
			Vector3(0.0, 0.0, 1.2), Vector3(0.0, 0.0, -1.2)]:
		if contains_point(w + o):
			return true
	return false















const NEST_LIP_APART: = 3.0


func nest_lip(at: Vector3, team: int, prefer: = Vector3.ZERO, ignore: = NONE) -> Dictionary:
	if runs == null or not MgNest.lip_on or game == null:
		return {}
	var pf: = Vector2(prefer.x, prefer.z)
	if pf.length_squared() < 0.0001:
		pf = TrenchBrush.enemy_front(game.arena, maxi(team, 0))\
		if game.get("arena") != null else Vector2(0.0, 1.0)
	var site: = runs.lip_site(Vector2(at.x, at.z), pf.normalized())
	if site.is_empty():
		return {}
	var out: Vector3 = site.out
	var lip: Vector3 = site.lip
	var d: = MgNest.lip_pivot_d()
	var pivot: = Vector3(lip.x, 0.0, lip.z) + out * d
	var c: = cell_of(pivot)
	var res: = {"ok": false, "why": String(site.why), "at": pivot, "out": out, 
		"floor": site.floor, "lip": lip, "cell": c}
	if String(res.why) != "":
		return res
	if not in_bounds(c) or absf(pivot.x) > half - CELL or absf(pivot.z) > half - CELL:
		res.why = "OFF THE MAP"
		return res
	if _on_way(pivot, 1.0) or _on_point(pivot, 1.2):
		res.why = "ON A ROAD OR A POINT"
		return res
	for n in game.get("nests"):
		if is_instance_valid(n) and Vector2(n.global_position.x - pivot.x, 
				n.global_position.z - pivot.z).length() < NEST_LIP_APART:
			res.why = "TOO NEAR ANOTHER GUN"
			return res

	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var k: = c + Vector2i(dx, dz)
			if k == ignore or not works.has(k):
				continue
			var meta: Dictionary = works[k].get("meta", {})
			if String(meta.get("job", "")) != JOB_HMG:
				continue
			var wp: Vector3 = meta.get("at", centre_of(k))
			if Vector2(wp.x - pivot.x, wp.z - pivot.z).length() < NEST_LIP_APART:
				res.why = "TOO NEAR ANOTHER GUN"
				return res
	if c != ignore and (works.has(c) or nests.has(c) or wire.has(c) or mines.has(c)\
	or traps.has(c)):
		res.why = "SOMETHING IS BUILT HERE"
		return res
	for q: Vector3 in MgNest.lip_footprint(pivot, out, d):
		if contains_point(q) or _box_near(q, 0.05) or _carve_near(q, 0.05):
			if UserArgs.args.has("--nestlipdebug"):
				print("[nest-lip] %s: dug %s box %s carve %s sdf %.2f" % [q, contains_point(q), 
					_box_near(q, 0.05), _carve_near(q, 0.05), runs.sdf(q.x, q.z)])
			res.why = "NO ROOM ON THE EDGE"
			return res

	for q2: Vector3 in MgNest.lip_footprint(pivot, out, d):
		if parapet_near(q2, 0.1) != null:
			res.why = "SANDBAGS ARE HERE"
			return res
	if line_near(Vector2(pivot.x, pivot.z), 1.4) != NONE:
		res.why = "WIRE OR TRAPS IN THE WAY"
		return res
	res.ok = true
	return res












func plan_lip_nest(site: Dictionary, team: int, yaw: float) -> bool:
	if not bool(site.get("ok", false)):
		return false
	var c: Vector2i = site.cell
	if not in_bounds(c) or works.has(c) or wire.has(c) or mines.has(c)\
	or traps.has(c) or nests.has(c):
		return false
	var fl: Vector3 = site.floor
	var out: Vector3 = site.out
	var along: = Vector3(out.z, 0.0, - out.x)
	var back: = fl - out * 0.22
	var lip: Vector3 = site.lip
	return plan_job(c, JOB_HMG, team, {"yaw": yaw, "lip": true, 
		"at": site.at, "out": out, 
		"stand": [back, back + along * 0.8, back - along * 0.8], 
		"stand_at": Vector3(lip.x, - DEPTH, lip.z)}, true)








func can_place_netting(c: Vector2i) -> bool:
	return cells.has(c) and not netting.has(c)


func place_wire(c: Vector2i) -> bool:
	if not can_place_surface(c):
		return false
	wire[c] = true
	return true


















static var mines_on_road: = not UserArgs.args.has("--oldminesoffroad")


func place_mine(c: Vector2i, team: = 0) -> bool:
	if not can_place_surface(c, false, false, mines_on_road):
		return false
	mines[c] = {"spotted": false, "team": team}
	return true


func place_netting(c: Vector2i, team: = -1) -> bool:
	if not can_place_netting(c):
		return false
	netting[c] = true


	net_torn.erase(c)
	if team >= 0:
		net_team[c] = team
	nets_changed(c)
	return true
















func place_traps(c: Vector2i) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, place_traps.bind(c), [NetWorks.Ev.TRAPS, c, true]))
	if not can_place_surface(c, false, not old_trap_bugs()):
		return false
	traps[c] = {"boxes": []}
	_register_traps(c)
	_trap_sig = -1
	return true


func _register_traps(c: Vector2i) -> void :
	if game == null or game.arena == null or not traps.has(c):
		return
	var ids: Array = []
	var mat: = StructureMat.mat("field_concrete")
	var w: = centre_of(c)
	var ax: = _traps_axis(c)


	var spots: = _trap_spots(c, w) if not old_trap_bugs() else []
	for i in TRAP_PER_CELL:
		var f: = (float(i) + 0.5) / float(TRAP_PER_CELL) - 0.5
		var at: = w + ax * (CELL * f)
		if i < spots.size():
			at = spots[i]["at"]




		var id: int = game.arena.add_box(Vector3(at.x, 0.0, at.z), 
			Vector3(TRAP_SPAN, TRAP_H, TRAP_SPAN), mat, {
				"dress": false, 
				"walk": true, 
				"slots": true, 
				"sight": false, 
				"fixed": true, 
				"dry": Vector3.UP, 
			})
		if id >= 0:
			ids.append(id)

			game.arena.boxes[id]["trap"] = true
	traps[c]["boxes"] = ids





















var fixtures: = {}

const DUMP_ENEMY_R: = 12.0


const DUMP_IN: = 0.42
const DUMP_STAND: = 0.95
const DUMP_LANES: = [0.0, 0.75, -0.75]




func material() -> Material:
	return _mat







func dump_error(at: Vector3, team: int) -> String:
	if not contains_point(at):
		return "NOT IN A TRENCH"
	var c: = cell_of(at)
	if not in_bounds(c):
		return "OFF THE MAP"
	var f = fixtures.get(c)
	if f != null and is_instance_valid(f):
		return "SOMETHING HERE ALREADY"
	if works.has(c):
		return "SOMETHING HERE ALREADY"
	if nests.has(c):
		return "THE GUN IS HERE"
	if game != null and game.get("tunnels") != null and game.tunnels != null:
		var e = game.tunnels.entrance_at(at)
		if e != null and e.cell == c:
			return "THE HATCH IS HERE"
	if team >= 0 and game != null and game.get("soldiers") != null:
		for s in game.soldiers:
			if not is_instance_valid(s) or s.dead or s.team == team or s.get("below") == true:
				continue
			if Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length() < DUMP_ENEMY_R:
				return "THE ENEMY IS HERE"
	return ""









func dump_anchor(at: Vector3, team: int) -> Dictionary:
	var c: = cell_of(at)
	var front2: = TrenchBrush.enemy_front(game.arena, maxi(team, 0))\
	if game != null and game.get("arena") != null else Vector2(0.0, 1.0)
	var front: = Vector3(front2.x, 0.0, front2.y)
	if cells.has(c):


		var w: = centre_of(c)
		var best_di: = -1
		var best_dot: = INF
		for di in 4:
			if not _has_wall(c, di) or di == step_side(c):
				continue
			var dv: = Vector3(float(DIRS[di].x), 0.0, float(DIRS[di].y))
			var dot: = dv.dot(front)
			if dot < best_dot:
				best_dot = dot
				best_di = di
		if best_di < 0:
			for di in 4:
				var dv2: = Vector3(float(DIRS[di].x), 0.0, float(DIRS[di].y))
				if dv2.dot(front) < best_dot:
					best_dot = dv2.dot(front)
					best_di = di
		var dir: = Vector3(float(DIRS[best_di].x), 0.0, float(DIRS[best_di].y))
		return {"at": Vector3(w.x, - DEPTH, w.z) + dir * (CHANNEL * 0.5 - DUMP_IN), "dir": dir}



	var p: = Vector2(at.x, at.z)
	if runs == null:
		return {"at": Vector3(at.x, - DEPTH, at.z) - front * (CHANNEL * 0.5 - DUMP_IN), "dir": - front}
	var n: = runs.normal_at(p.x - front2.x * 0.15, p.y - front2.y * 0.15)
	if n.length_squared() < 0.5:
		n = - front2
	if n.dot(front2) > 0.0:
		n = - n
	var dist: = 0.0
	while dist < CHANNEL + 1.0 and runs.sdf(p.x + n.x * dist, p.y + n.y * dist) < 0.0:
		dist += 0.1
	var dir3: = Vector3(n.x, 0.0, n.y)
	var back: = maxf(dist - DUMP_IN, 0.2)
	return {"at": Vector3(at.x, - DEPTH, at.z) + dir3 * back, "dir": dir3}










func plan_dump(at: Vector3, team: int, work: float, crew: int) -> TunnelDump:
	if Net.puppet() or dump_error(at, team) != "":
		return null
	var c: = cell_of(at)
	var an: = dump_anchor(at, team)
	var dir: Vector3 = an.dir
	var across: = Vector3( - dir.z, 0.0, dir.x)
	var stands: Array = []
	for lane in DUMP_LANES:
		stands.append(an.at - dir * DUMP_STAND + across * float(lane))
	var meta: = {"job": JOB_DUMP, "team": team, "crew": crew, "call": DIG_CALL, 
		"speed": DIG_TIME / maxf(work, 0.1), "stand": stands, "stand_at": an.at, 
		"at": an.at, "dir": dir}
	works[c] = {"done": 0.0, "crew": [], "team": team, "meta": meta, 
		"speed": float(meta.speed)}
	_mark_staked(c, true)
	if Net.tells():
		NetWorks.planned(game, c)
	return _make_dump(c, team, meta)



func _make_dump(c: Vector2i, team: int, meta: Dictionary) -> TunnelDump:
	var an: = {"at": meta.get("at", Vector3(centre_of(c).x, - DEPTH, centre_of(c).z)), 
		"dir": meta.get("dir", Vector3.RIGHT)}
	var d: = TunnelDump.new()
	add_child(d)
	d.setup_trench(game, self, team, c, an)
	fixtures[c] = d
	return d





func sync_fixtures() -> void :
	for c: Vector2i in works:
		var meta: Dictionary = works[c].get("meta", {})
		if String(meta.get("job", "")) != JOB_DUMP:
			continue
		var have = fixtures.get(c)
		if have != null and is_instance_valid(have):
			continue
		_make_dump(c, int(works[c].get("team", 0)), meta)
	for c: Vector2i in fixtures.keys():
		var f = fixtures[c]
		if f == null or not is_instance_valid(f):
			fixtures.erase(c)
			continue
		if not f.built and not works.has(c):
			f.shutdown()
			f.queue_free()
			fixtures.erase(c)




func finish_dump_now(d: TunnelDump) -> void :
	if d == null or not is_instance_valid(d):
		return
	if works.has(d.cell):
		unplan(d.cell)
	d.raise()



func fixture_at(c: Vector2i) -> Node3D:
	var f = fixtures.get(c)
	return f if f != null and is_instance_valid(f) else null



func dumps_of(team: = -1) -> Array:
	var out: Array = []
	for c: Vector2i in fixtures:
		var f = fixtures[c]
		if f is TunnelDump and is_instance_valid(f) and f.built and (team < 0 or f.team == team):
			out.append(f)
	return out





func clear_fixtures() -> void :
	for c: Vector2i in fixtures.keys():
		var f = fixtures[c]
		if f != null and is_instance_valid(f):
			f.shutdown()
			f.queue_free()
	fixtures.clear()
	for c: Vector2i in works.keys():
		if String((works[c].get("meta", {}) as Dictionary).get("job", "")) == JOB_DUMP:
			_release_crew(c)
			works.erase(c)
			_mark_staked(c, false)


func note_nest(c: Vector2i, nest: Node) -> void :
	nests[c] = nest



func remove_nest(c: Vector2i) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, remove_nest.bind(c), [NetWorks.Ev.NEST_OFF, c]))
	if not nests.has(c):
		return false
	var n = nests[c]
	nests.erase(c)
	if n != null and is_instance_valid(n):
		if n.has_method("dismount"):
			n.dismount()
		n.queue_free()
	return true


func _traps_axis(c: Vector2i) -> Vector3:
	for d in [Vector2i(1, 0), Vector2i(0, 1)]:
		if traps.has(c + d) or traps.has(c - d) or _staked_job(c + d, JOB_TRAPS) or _staked_job(c - d, JOB_TRAPS):
			return Vector3(float(d.x), 0.0, float(d.y))
	return Vector3.RIGHT










func net_hit(a: Vector3, b: Vector3) -> Vector2i:
	if netting.is_empty():
		return NONE


	var at: Array = []
	var k: Vector2i = nets().hit(a, b, at)
	if k != NONE:
		net_hit_point = at[0]
	return k











func strip_net(c: Vector2i) -> bool:
	if not netting.has(c):
		return false
	netting.erase(c)
	net_torn[c] = true
	nets().changed(c)
	return true





func take_net(c: Vector2i) -> int:
	var was: = 2 if netting.has(c) else (1 if net_torn.has(c) else 0)
	if was == 0:
		return 0
	netting.erase(c)
	net_torn.erase(c)
	net_team.erase(c)
	nets_changed(c)
	return was











const NET_TEAR: = 0.3
static var net_tear_on: = not UserArgs.args.has("--nonettear")

var blast_tears: = 0









func net_blast(at: Vector3, breach_r: float) -> void :
	if netting.is_empty() or not net_tear_on or _nets == null:
		return
	if not TunnelNet.same_storey(at, Vector3(at.x, 0.0, at.z)):
		return
	var reach: = maxf(breach_r, 0.0) * NET_TEAR
	if at.y > CAMO_NET.RIDGE_TOP + 0.5 + reach:
		return
	var b: Rect2 = _nets._bounds()
	if b.size.x <= 0.0 or not b.grow(reach).has_point(Vector2(at.x, at.z)):
		return
	if _nets.over(at) != NONE:
		reach = 0.0
	call_deferred(&"blast_nets", at, reach)




func blast_nets(at: Vector3, reach: float) -> int:
	if netting.is_empty() or _nets == null:
		return 0
	var n: = 0
	for c: Vector2i in _nets.torn_by(at, reach):
		if strip_net(c):
			n += 1
	blast_tears += n
	return n



func nets() -> Node3D:
	if _nets == null:
		_nets = RUN_NETS.new()
		_nets.setup(self)
		add_child(_nets)
	return _nets




var _net_lines = null


func net_lines():
	return _net_lines



func net_barred(p: Vector3, slack: = 0.0) -> bool:
	return _net_lines != null and _net_lines.barred(Vector2(p.x, p.z), slack)




func net_leg_barred(a: Vector3, b: Vector3) -> bool:
	return _net_lines != null and _net_lines.leg_barred(a, b)




func net_off_band(p: Vector3) -> Vector3:
	return _net_lines.off_band(p) if _net_lines != null else p




func net_band_opened(rects: Array) -> void :
	if _net_lines != null:
		_net_lines.note_opened(rects)




func nets_changed(c: Vector2i = NONE) -> void :
	if c == NONE:
		nets().changed_all()
	else:
		nets().changed(c)



func nets_owed() -> bool:
	return _nets != null and _nets.owed()


func pay_nets() -> bool:
	return _nets != null and _nets.pay()




func nets_near(at: Vector3, reach: float) -> bool:
	return _nets != null and _nets.near(at, reach)




func under_net(feet: Vector3) -> Vector2i:
	if netting.is_empty():
		return NONE
	return nets().under(feet)







func net_between(feet: Vector3, at: Vector3) -> bool:
	if netting.is_empty() or old_net_hide:
		return false
	return nets().under(feet) != NONE and nets().under(at) == NONE





func hides_from_above(feet: Vector3, at: Vector3) -> bool:
	if netting.is_empty() or old_net_hide:
		return false
	if at.distance_squared_to(feet) <= NET_SPOT * NET_SPOT:
		return false


	return nets().hides(feet, at)



func speed_scale_at(p: Vector3) -> float:
	if wire.has(cell_of(p)):
		return WIRE_SLOW
	if _wire_lines != null and _wire_lines.slow_at(p):
		return WIRE_SLOW
	return 1.0






const SHELTER_LIP: = 2.0
const SHELTER_MAX: = 0.9


const SHELTER_FLOOR: = -0.55





























func blast_shelter(burst: Vector3, feet: Vector3) -> float:








	var net_cut: = 0.0
	if not old_net_shelter and not netting.is_empty()\
	and nets().shelters(burst, feet):
		net_cut = NET_SHELTER if feet.y <= SHELTER_FLOOR and contains_point(feet)\
		else NET_SHELTER_DECK
	if net_cut > 0.0:
		return maxf(net_cut, _earth_shelter(burst, feet))
	return _earth_shelter(burst, feet)



func _earth_shelter(burst: Vector3, feet: Vector3) -> float:
	if not has_channels() or feet.y > SHELTER_FLOOR:
		return 0.0
	if not contains_point(feet):
		return 0.0



	if burst.y < 0.2 and contains_point(burst):
		return 0.0
	var d: = Vector2(burst.x - feet.x, burst.z - feet.z).length()
	if d < SHELTER_LIP:
		return SHELTER_MAX * (d / SHELTER_LIP)
	return SHELTER_MAX





func sheltered(feet: Vector3) -> bool:
	return has_channels() and feet.y <= SHELTER_FLOOR and contains_point(feet)




func under_roof(feet: Vector3, burst: Vector3) -> bool:
	if runs != null and runs.under_roof(feet, burst):
		return true

	if runs != null and runs.planks != null and is_instance_valid(runs.planks) and runs.planks.shelters(feet, burst):
		return true



	for b in bunkers:
		if is_instance_valid(b) and b.shields(feet, burst):
			return true
	return false













func near_dug(p: Vector3, r: float) -> bool:
	if runs != null and runs.near_dug(p, r):
		return true
	if cells.is_empty():
		return false
	var half: = CELL * 0.5
	var r2: = r * r
	var lo: = cell_of(Vector3(p.x - r - CELL, 0.0, p.z - r - CELL))
	var hi: = cell_of(Vector3(p.x + r + CELL, 0.0, p.z + r + CELL))
	var box: = (hi.x - lo.x + 1) * (hi.y - lo.y + 1)
	if box < cells.size():
		for cx in range(lo.x, hi.x + 1):
			for cy in range(lo.y, hi.y + 1):
				var c: = Vector2i(cx, cy)
				if not cells.has(c):
					continue
				var at: = centre_of(c)
				var dx: = maxf(absf(p.x - at.x) - half, 0.0)
				var dz: = maxf(absf(p.z - at.z) - half, 0.0)
				if dx * dx + dz * dz <= r2:
					return true
		return false
	for c: Vector2i in cells:
		var at: = centre_of(c)
		var dx: = maxf(absf(p.x - at.x) - half, 0.0)
		var dz: = maxf(absf(p.z - at.z) - half, 0.0)
		if dx * dx + dz * dz <= r2:
			return true
	return false















func cells_near(p: Vector3, r: float) -> Array:
	var out: Array = []
	var r2: = r * r
	var lo: = cell_of(Vector3(p.x - r - CELL, 0.0, p.z - r - CELL))
	var hi: = cell_of(Vector3(p.x + r + CELL, 0.0, p.z + r + CELL))
	for cx in range(lo.x, hi.x + 1):
		for cy in range(lo.y, hi.y + 1):
			var c: = Vector2i(cx, cy)
			if not cells.has(c):
				continue
			var at: = centre_of(c)
			if Vector2(p.x - at.x, p.z - at.z).length_squared() <= r2:
				out.append(c)
	return out


func nearest_cell(p: Vector3, r: float) -> Vector2i:
	var best: = NONE
	var best_d: = r * r
	var lo: = cell_of(Vector3(p.x - r - CELL, 0.0, p.z - r - CELL))
	var hi: = cell_of(Vector3(p.x + r + CELL, 0.0, p.z + r + CELL))
	for cx in range(lo.x, hi.x + 1):
		for cy in range(lo.y, hi.y + 1):
			var c: = Vector2i(cx, cy)
			if not cells.has(c):
				continue
			var at: = centre_of(c)
			var d: = Vector2(p.x - at.x, p.z - at.z).length_squared()
			if d < best_d:
				best_d = d
				best = c
	return best








func passable(c: Vector2i) -> bool:
	return cells.has(c) or works.has(c) or can_place(c)




































func route(from: Vector2i, to: Vector2i, budget: = 220) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if from == to:
		if passable(from):
			out.append(from)
		return out
	if not passable(from) or not passable(to):
		return out
	var came: = {from: from}



	var found_at: Array[Vector2i] = [from]
	var cost: = PackedInt32Array([0])
	var heap: Array[int] = [(absi(to.x - from.x) + absi(to.y - from.y)) << 32]
	var spent: = 0
	var found: = false
	while not heap.is_empty() and spent < budget:
		spent += 1
		var top: int = heap[0]
		var last: int = heap.pop_back()
		var n: = heap.size()
		if n > 0:
			var i: = 0
			while true:
				var l: = i * 2 + 1
				if l >= n:
					break
				var m: = l if l + 1 >= n or heap[l] < heap[l + 1] else l + 1
				if heap[m] >= last:
					break
				heap[i] = heap[m]
				i = m
			heap[i] = last
		var k: = top & 4294967295
		var c: Vector2i = found_at[k]
		if c == to:
			found = true
			break
		var g: int = cost[k] + 1
		for step in DIRS:
			var nb: Vector2i = c + step
			if came.has(nb) or not passable(nb):
				continue
			came[nb] = c
			var key: = ((g + absi(to.x - nb.x) + absi(to.y - nb.y)) << 32)\
			| found_at.size()
			found_at.append(nb)
			cost.append(g)
			var j: = heap.size()
			heap.append(key)
			while j > 0:
				var p: = (j - 1) >> 1
				if heap[p] <= key:
					break
				heap[j] = heap[p]
				j = p
			heap[j] = key
	if not found:
		return out

	var walk: = to
	while walk != from:
		out.append(walk)
		walk = came[walk]
	out.append(from)
	out.reverse()
	return out





func _route_scan(from: Vector2i, to: Vector2i, budget: = 220) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if from == to:
		if passable(from):
			out.append(from)
		return out
	if not passable(from) or not passable(to):
		return out













	var came: = {from: from}
	var cost: = {from: 0}
	var open: Array[Vector2i] = [from]
	var spent: = 0
	var found: = false
	while not open.is_empty() and spent < budget:
		spent += 1
		var pick: = 0
		var best: = 1 << 30
		for i in open.size():
			var q: Vector2i = open[i]
			var f: int = int(cost[q]) + absi(to.x - q.x) + absi(to.y - q.y)
			if f < best:
				best = f
				pick = i
		var c: Vector2i = open[pick]
		open.remove_at(pick)
		if c == to:
			found = true
			break
		var g: int = int(cost[c]) + 1
		for step in DIRS:
			var n: Vector2i = c + step
			if came.has(n) or not passable(n):
				continue
			came[n] = c
			cost[n] = g
			open.append(n)
	if not found:
		return out

	var walk: = to
	while walk != from:
		out.append(walk)
		walk = came[walk]
	out.append(from)
	out.reverse()
	return out









func pieces(of: Array) -> int:
	var left: = {}
	for c: Vector2i in of:
		left[c] = true
	var n: = 0
	while not left.is_empty():
		n += 1
		var stack: Array[Vector2i] = [left.keys()[0]]
		left.erase(stack[0])
		while not stack.is_empty():
			var c: Vector2i = stack.pop_back()
			for d in DIRS:
				if left.has(c + d):
					left.erase(c + d)
					stack.append(c + d)
	return n





func line(a: Vector2i, b: Vector2i) -> Array:
	var out: Array = []
	var d: = b - a
	if absi(d.x) >= absi(d.y):
		var step: = signi(d.x)
		for i in range(absi(d.x) + 1):
			out.append(Vector2i(a.x + step * i, a.y))
	else:
		var step: = signi(d.y)
		for i in range(absi(d.y) + 1):
			out.append(Vector2i(a.x, a.y + step * i))
	return out
















var rebuild_count: = 0


func rebuild() -> void :
	rebuild_count += 1


	ramps.clear()

	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var cols: = PackedColorArray()
	var shapes: Array = []
	blockers.clear()
	slots.clear()




	_centre_cache_for = -1




	var absorb: = runs != null


	var hint: Array = _absorb_hint
	var partial: = _absorb_partial
	_absorb_hint = []
	_absorb_partial = false
	if absorb:
		var tab: = _pb()
		_absorb(hint, partial)
		_pe(&"trench_absorb", tab)
	var tgeo: = _pb()
	for c: Vector2i in cells:
		var w: = centre_of(c)
		if not absorb:
			_build_floor(c, w, verts, norms, cols, shapes)
			for di in 4:
				if cells.has(c + DIRS[di]):
					continue
				_build_wall(c, w, di, verts, norms, cols, shapes)

		if not absorb:
			_build_slots(c, w)


	if not netting.is_empty() or not net_torn.is_empty() or _nets != null:
		nets_changed()

	for c: Vector2i in traps:
		_build_traps(c, centre_of(c), verts, norms, cols)




	for c: Vector2i in cells:
		wire.erase(c)
	_pe(&"trench_geom", tgeo)

	var tfl: = _pb()
	_flush_wire()
	_flush_mines()
	_pe(&"trench_flush", tfl)



	var tsl: = _pb()
	if runs != null:


		var rs: = runs.make_slots()
		_run_slots.clear()
		for cp: CoverPoint in rs:
			_run_slots[cp] = true


			if not _under_bunker(cp.position) and parapet_at(cp.position) == null:
				slots.append(cp)
	slots.append_array(bunker_slots)
	_pe(&"trench_slots", tsl)
	var tcm: = _pb()
	_commit(verts, norms, cols, shapes)
	_pe(&"trench_commit", tcm)
	var tfb: = _pb()
	if field == null:
		field = TrenchField.new()
	field.bake(cells, origin, CELL, half)
	_pe(&"trench_field", tfb)
	var tst: = _pb()
	stamp_fields()
	_pe(&"trench_stamp", tst)






















var _absorb_boxes: = {}
var _absorb_hint: Array = []
var _absorb_partial: = false


func _absorb(hint: Array, partial: bool) -> void :
	var hw: = CHANNEL * 0.5
	var todo: = {}
	if partial:
		for c in hint:
			todo[c] = true
			for d: Vector2i in DIRS:
				if cells.has(c + d):
					todo[c + d] = true
	else:
		_absorb_boxes.clear()
		for c in cells:
			todo[c] = true
	for c: Vector2i in todo:
		if not cells.has(c):

			_absorb_boxes.erase(c)
			_absorb_boxes.erase(Vector3i(c.x, c.y, 1))
			_absorb_boxes.erase(Vector3i(c.x, c.y, 0))
			continue
		var w: = centre_of(c)
		var ri: int = runs.facing_run(Vector2(w.x, w.z))

		var along: = Vector2(0.0, 1.0)\
		if not (cells.has(c + Vector2i(1, 0)) or cells.has(c - Vector2i(1, 0)))\
		and (cells.has(c + Vector2i(0, 1)) or cells.has(c - Vector2i(0, 1)))\
		else Vector2(1.0, 0.0)
		_absorb_boxes[c] = [_rect_pts(w.x, w.z, hw, hw), ri, along]
		for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			var key: = Vector3i(c.x, c.y, d.x)
			if not cells.has(c + d):
				_absorb_boxes.erase(key)
				continue
			var w2: = centre_of(c + d)
			var ex: = CELL * 0.5 if d.x != 0 else hw
			var ez: = CELL * 0.5 if d.y != 0 else hw
			_absorb_boxes[key] = [_rect_pts((w.x + w2.x) * 0.5, 
				(w.z + w2.z) * 0.5, ex, ez), ri]
	var tex: = _pb()
	runs.set_extra(_absorb_boxes)
	_pe(&"trench_absorb_runs", tex)




static func _rect_pts(x: float, z: float, ex: float, ez: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x - ex, z - ez), Vector2(x + ex, z - ez), 
		Vector2(x + ex, z + ez), Vector2(x - ex, z + ez)])














func stamp_fields() -> void :
	if game == null or game.map == null:
		return


	game.map.clear_hazard(FIELD_LINES.wire_hazard_owner())
	for c: Vector2i in wire:
		game.map.stamp_hazard(centre_of(c), 1.0, CELL * 0.5)

	for job in _line_jobs:
		var h = _line_jobs[job]
		if h.has_method("stamp"):
			h.stamp(game.map)
	for c: Vector2i in mines:
		if mines[c].get("spotted", false):
			game.map.stamp_hazard(centre_of(c), 1.6, CELL * 0.7)

	IED_FIELD.stamp_found(game)








	game.map.clear_defilade()
	for c: Vector2i in cells:
		game.map.stamp_defilade(centre_of(c))






	for r: Rect2 in carves:
		var step: float = maxf(TacticalMap.CCELL * 0.5, 0.5)
		var z: = r.position.y
		while z <= r.end.y:
			var x: = r.position.x
			while x <= r.end.x:
				game.map.stamp_defilade(Vector3(x, 0.0, z))
				x += step
			z += step




	if runs != null:
		runs.stamp_defilade(game.map)




func _degree(c: Vector2i) -> int:
	var n: = 0
	for di in 4:
		if cells.has(c + DIRS[di]):
			n += 1
	return n



func _components() -> Array:
	var seen: = {}
	var out: Array = []
	for c0: Vector2i in cells:
		if seen.has(c0):
			continue
		var comp: Array[Vector2i] = []
		var stack: Array[Vector2i] = [c0]
		seen[c0] = true
		while not stack.is_empty():
			var c: Vector2i = stack.pop_back()
			comp.append(c)
			for di in 4:
				var n: Vector2i = c + DIRS[di]
				if cells.has(n) and not seen.has(n):
					seen[n] = true
					stack.append(n)
		out.append(comp)
	return out


func _build_floor(c: Vector2i, w: Vector3, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray, shapes: Array) -> void :
	var centre: = Vector3(w.x, - DEPTH - SLAB * 0.5, w.z)
	var size: = Vector3(CELL, SLAB, CELL)




	_push_box(v, n, cl, centre, size, COL_CUT.lerp(COL_MUD, 0.55), Basis.IDENTITY, KIND_EARTH)
	shapes.append({"c": centre, "s": size})













	for k in 3:
		var hp: = _hash01(c.x * 1013 + k, c.y * 379, 9)
		var hq: = _hash01(c.x * 271, c.y * 1103 + k, 11)



		var top: = - DEPTH + 0.01 + float(k) * 0.024 + hq * 0.012
		var base: = - DEPTH - 0.05 - float(k) * 0.03






		var spin: = Basis(Vector3.UP, 0.18 + hp * 0.9 + float(k) * 0.4)
		_push_box(v, n, cl, 
			Vector3(w.x + (hp - 0.5) * CELL * 0.55, (top + base) * 0.5, 
				w.z + (hq - 0.5) * CELL * 0.55), 
			Vector3(0.5 + hp * 0.7, top - base, 0.5 + hq * 0.7), 






			COL_CUT.lerp(COL_MUD, 0.2 + hp * 0.8).lightened(hq * 0.1), spin, KIND_EARTH)









	for k in SMEARS_FLOOR:
		var hs: = _hash01(c.x * 1699 + k, c.y * 1187, 23)
		var ht: = _hash01(c.x * 349, c.y * 1493 + k, 29)
		var lid: = - DEPTH + 0.004 + float(k) * 0.007 + ht * 0.003








		var tilt: = Basis(Vector3.UP, 0.11 + hs * 1.2 + float(k) * 0.75)\
		* Basis(Vector3(1, 0, 0), 0.075 + ht * 0.05 + float(k) * 0.035)
		_push_box(v, n, cl, 
			Vector3(w.x + (hs - 0.5) * CELL * 0.62, lid - 0.03, 
				w.z + (ht - 0.5) * CHANNEL * 0.62), 
			Vector3(0.55 + hs * 0.85, 0.055, 0.45 + ht * 0.7), 



			COL_MUD.darkened(0.3 + hs * 0.22).lerp(Color(0.06, 0.07, 0.09), 
				0.18 + ht * 0.22), tilt, KIND_EARTH)









	var planks: = 5
	for i in planks:
		var h: = _hash01(c.x * 557 + i, c.y * 863, 7)
		if h < 0.12:
			continue
		var u: = lerpf( - CELL * 0.5 + 0.24, CELL * 0.5 - 0.24, 
			float(i) / float(planks - 1)) + (h - 0.5) * 0.13
		var skew: = Basis(Vector3.UP, (h - 0.5) * 0.16)



		_push_box(v, n, cl, Vector3(w.x + u, - DEPTH + 0.045, w.z), 
			Vector3(0.24 + h * 0.1, 0.075 + h * 0.03, CHANNEL * (0.84 + h * 0.12)), 




			_wood(COL_PLANK, h * 0.55).lerp(COL_MUD, 0.16 + h * 0.22), skew, KIND_TIMBER)







	for k in CLODS_FLOOR:
		var h1: = _hash01(c.x * 1291 + k, c.y * 457, 13)
		var h2: = _hash01(c.x * 613, c.y * 977 + k, 17)
		var hgt: = 0.07 + h2 * 0.06 + float(k) * 0.02












		var spin: = Basis(Vector3.UP, 0.25 + h1 * 1.05 + float(k) * 0.83)\
		* Basis(Vector3(1, 0, 0), 0.14 + h2 * 0.22 + float(k) * 0.11)
		_push_box(v, n, cl, 
			Vector3(w.x + (h1 - 0.5) * CHANNEL * 0.8, 
				- DEPTH + hgt * 0.5 - 0.035 - float(k) * 0.012, 
				w.z + (h2 - 0.5) * CHANNEL * 0.8), 
			Vector3(0.1 + h1 * 0.13, hgt, 0.1 + h2 * 0.13), 




			COL_CUT.lerp(COL_MUD, 0.25 + h1 * 0.55), spin, KIND_EARTH)





func _build_wall(c: Vector2i, w: Vector3, di: int, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray, shapes: Array) -> void :
	var d: = DIRS[di]
	var out: = Vector3(float(d.x), 0.0, float(d.y))
	var along: = Vector3(float( - d.y), 0.0, float(d.x))
	var off: = (CELL - WALL) * 0.5
	var foot: = Vector3(w.x, 0.0, w.z) + out * off









	_build_parapet(c, di, w, out, along, v, n, cl)




	_build_revetment(c, di, w, out, along, v, n, cl)


	if di == step_side(c):
		_build_fire_step(c, di, w, out, along, v, n, cl, shapes)


	var choice: = _hash01(c.x * 149, c.y * 271, di + 12)
	if choice < BAGGED_CHANCE:
		_build_sandbags(c, di, foot, out, along, v, n, cl)
















	var full_c: = foot + Vector3.UP * ( - DEPTH * 0.5)
	var full_s: = _axis_size(out, along, WALL, DEPTH, CELL)
	shapes.append({"c": full_c, "s": full_s})




	blockers.append({
		"center": full_c - Vector3(0.0, full_s.y * 0.5, 0.0), 
		"size": full_s, "high": false, "slots": false, "trench": true, 



		"walk": false, 
	})








var front: = Vector3.ZERO






















func step_side(c: Vector2i) -> int:







	if _degree(c) < 2:
		return -1
	var aim: = front
	if aim.length_squared() < 0.0004:
		if _centre_cache_for != cells.size():
			_centre_cache = Vector2.ZERO
			for k: Vector2i in cells:
				_centre_cache += Vector2(k.x, k.y)
			if not cells.is_empty():
				_centre_cache /= float(cells.size())
			_centre_cache_for = cells.size()
		aim = Vector3(float(c.x) - _centre_cache.x, 0.0, 
			float(c.y) - _centre_cache.y)
	var best: = -1
	var best_dot: = -9.0
	for di in 4:
		if cells.has(c + DIRS[di]):
			continue
		var d: = DIRS[di]
		var dot: = Vector3(float(d.x), 0.0, float(d.y)).dot(aim)
		if dot > best_dot + 0.001:
			best_dot = dot
			best = di
	return best

var _centre_cache: = Vector2.ZERO
var _centre_cache_for: = -1




















func _build_fire_step(c: Vector2i, di: int, w: Vector3, out: Vector3, 
		along: Vector3, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, shapes: Array) -> void :
	var flat: = Vector3(w.x, 0.0, w.z)
	var face: = CHANNEL * 0.5






	var top: = - DEPTH + STEP_H + float(di) * 0.007



















	var bury: = 0.22
	var into: = 0.14
	var t_depth: = STEP_TREAD + into
	var t_h: = STEP_H + bury
	var tread_c: = flat + out * (face + into - t_depth * 0.5)\
	+ Vector3.UP * (top - t_h * 0.5)
	var t_size: = _axis_size(out, along, t_depth, t_h, CELL * STEP_SPAN - STEP_GAP)
	shapes.append({"c": tread_c, "s": t_size})
	_push_box(v, n, cl, tread_c, t_size, COL_CUT.lerp(COL_EARTH, 0.3), 
		Basis.IDENTITY, KIND_EARTH)






	var pitch: = atan2(STEP_H, STEP_RUN)
	var slope: = sqrt(STEP_H * STEP_H + STEP_RUN * STEP_RUN)

	var basis: = Basis(along, Vector3.UP, out).rotated(along, - pitch)
	var ramp_c: = flat + out * (face - STEP_TREAD - STEP_RUN * 0.5)\
	+ Vector3.UP * (top - STEP_H * 0.5 - 0.03)
	var r_size: = Vector3(CELL * STEP_SPAN - STEP_GAP, 0.34, slope + 0.1)
	shapes.append({"c": ramp_c, "s": r_size, "b": basis})
	_push_box(v, n, cl, ramp_c, r_size, COL_CUT.lerp(COL_EARTH, 0.16), basis, 
		KIND_EARTH)







	var seed_i: = c.x * 613 + c.y * 197 + di




	_push_box(v, n, cl, 
		flat + out * (face - STEP_TREAD - 0.055) + Vector3.UP * (top - 0.115), 




		_axis_size(out, along, 0.09, 0.17, CELL * STEP_SPAN - 0.38), 
		_wood(COL_PLANK, _hash01(seed_i, di * 71, 3)), Basis.IDENTITY, 
		KIND_TIMBER)





	for k in 2:
		var u: = CELL * STEP_SPAN * (-0.24 + 0.48 * float(k))
		_push_box(v, n, cl, 
			flat + along * u + out * (face - STEP_TREAD * 0.5 - 0.01)
				+ Vector3.UP * (top + 0.022), 
			_axis_size(out, along, STEP_TREAD - 0.14, 0.028, CELL * STEP_SPAN * 0.38), 
			_wood(COL_PLANK, _hash01(seed_i + k * 37, di * 13, 5)), 
			Basis.IDENTITY, KIND_TIMBER)





















































func _build_parapet(c: Vector2i, di: int, w: Vector3, out: Vector3, 
		along: Vector3, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var flat: = Vector3(w.x, 0.0, w.z)
	var rows: Array = []
	for k in BANK_SEGS + 1:
		rows.append(_profile_at(flat, out, along, 
			- CELL * 0.5 + BANK_STATION * float(k), di))

































	var side: = Vector2i( - DIRS[di].y, DIRS[di].x)
	var capped: = [ not _has_wall(c + side * -1, di), not _has_wall(c + side, di)]
	for e in 2:
		if not capped[e]:
			continue
		var last: int = 0 if e == 0 else BANK_SEGS
		var prev: int = 1 if e == 0 else BANK_SEGS - 1
		for pair in [[last, 1.0], [prev, 0.5]]:
			var row: Array = rows[pair[0]]
			var f: float = pair[1]
			var base: Vector3 = row[2]
			row[3] = (base + out * 0.16 + Vector3.UP * 0.1).lerp(row[3], 1.0 - f)
			row[4] = (base + out * 0.34 + Vector3.UP * 0.03).lerp(row[4], 1.0 - f)
			row[5] = (base + out * 0.52 + Vector3.UP * ( - BANK_SINK)).lerp(row[5], 1.0 - f)


	var bands: = [
		[0, 1, COL_CUT, COL_CUT.lerp(COL_EARTH, 0.55), - out], 
		[1, 2, COL_EARTH.lerp(COL_SPOIL, 0.3), COL_EARTH.lerp(COL_SPOIL, 0.55), Vector3.UP], 
		[2, 3, COL_SPOIL.lerp(COL_EARTH, 0.42), COL_SPOIL.lerp(COL_EARTH, 0.2), (Vector3.UP * 1.6 - out).normalized()], 
		[3, 4, COL_SPOIL, COL_SPOIL.lerp(COL_EARTH, 0.16), (out + Vector3.UP * 1.4).normalized()], 
		[4, 5, COL_SPOIL.lerp(COL_EARTH, 0.16), COL_SPOIL.lightened(0.05), (out + Vector3.UP * 2.2).normalized()], 
	]
	for band in bands:
		var lo: int = band[0]
		var hi: int = band[1]
		var col: Color = (band[2] as Color).lerp(band[3] as Color, 0.5)
		var want: Vector3 = band[4]
		for k in BANK_SEGS:
			var a: Array = rows[k]
			var b: Array = rows[k + 1]



			var h: = _hash01(c.x * 97 + k, c.y * 613 + lo, di + 3)
			var t: = 0.88 + h * 0.24
			_push_quad(v, n, cl, a[lo], b[lo], b[hi], a[hi], 
				Color(col.r * t, col.g * t, col.b * t), want, KIND_EARTH)





	for s2 in [-1, 1]:
		if not capped[0 if s2 < 0 else 1]:
			continue
		var idx: int = 0 if s2 < 0 else BANK_SEGS






		var cap: Array = (rows[idx] as Array).duplicate()
		cap[0] = Vector3(cap[0].x, - DEPTH + 0.012, cap[0].z)
		_push_cap(v, n, cl, cap, COL_CUT.lerp(COL_SPOIL, 0.4), 
			along * float(s2), KIND_EARTH)







func _profile_at(flat: Vector3, out: Vector3, along: Vector3, u: float, 
		di: int) -> Array:
	var p: = flat + along * u


	var run: float = p.z if absf(out.x) > 0.5 else p.x
	var r: = _ridge(run, di)
	var inner: float = CHANNEL * 0.5 + r.wander
	var lip: float = CELL * 0.5
	return [
		p + out * inner + Vector3.UP * ( - DEPTH - 0.06), 
		p + out * inner + Vector3.UP * r.berm, 
		p + out * (lip + 0.05) + Vector3.UP * (r.berm + 0.02), 







		p + out * (lip + 0.18 + r.reach * 0.1) + Vector3.UP * r.crest, 
		p + out * (lip + r.reach * 0.62) + Vector3.UP * (r.crest * 0.42), 
		p + out * (lip + r.reach) + Vector3.UP * ( - BANK_SINK), 
	]












func _ridge(run: float, di: int) -> Dictionary:
	var idx: = int(round(run / BANK_STATION))
	var slow: = _hash01(int(floor(float(idx) / 3.0)), di * 7717, 31)
	var fast: = _hash01(idx, di * 131, 37)
	var mix: = slow * 0.65 + fast * 0.35
	return {
		"crest": PARAPET_H * (1.0 - PARAPET_VARY * 0.5 + PARAPET_VARY * mix), 
		"reach": BANK_REACH * (1.0 - BANK_VARY * 0.5 + BANK_VARY * fast), 
		"wander": _hash01(idx * 31, di * 977, 41) * FACE_WANDER, 




		"berm": 0.035 + slow * 0.045, 
	}




func _has_wall(c: Vector2i, di: int) -> bool:
	return cells.has(c) and not cells.has(c + DIRS[di])
































const REVET_TOP: = 0.34
const REVET_CAP_INSET: = 0.06
const REVET_CAP_H: = 0.19
const REVET_CAP_T: = 0.42
const REVET_CAP_SIDE_STEP: = 0.011
const REVET_BOARDS: = 6


static func mount_cap_top(di: int) -> float:
	return REVET_TOP - 0.02 + float(di) * REVET_CAP_SIDE_STEP\
	+ REVET_CAP_H * 0.5

func _build_revetment(c: Vector2i, di: int, w: Vector3, out: Vector3, 
		along: Vector3, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var flat: = Vector3(w.x, 0.0, w.z)
	var face: = CHANNEL * 0.5
	var span: = DEPTH + REVET_TOP
	var step: = span / float(REVET_BOARDS)

	for k in REVET_BOARDS:





		var y: = - DEPTH + step * (float(k) + 0.5) + float(di) * 0.006
		var h: = _hash01(c.x * 421, c.y * 673 + k, di)
		if h < 0.1:
			continue








		var h2: = _hash01(c.x * 1583, c.y * 947 + k, di + 3)
		var lean: = h2 * 0.03





















		_push_box(v, n, cl, 
			flat + out * (face - 0.09 + lean) + Vector3.UP * y, 
			_axis_size(out, along, 0.1, step * 0.86, 
				CELL * (0.9 + h * 0.08)), 
			_wood(COL_PLANK, h), Basis.IDENTITY, KIND_TIMBER)




	for i in 3:
		var h: = _hash01(c.x * 907 + i, c.y * 233, di + 2)
		var u: = lerpf( - CELL * 0.34, CELL * 0.34, float(i) * 0.5) + (h - 0.5) * 0.18
		var top: = REVET_TOP + 0.14 + h * 0.1




		var foot: = - DEPTH - 0.145 - h * 0.05









		var skew: = Basis(Vector3.UP, 0.05 + h * 0.13)
		_push_box(v, n, cl, 
			flat + out * (face - 0.26) + along * u
				+ Vector3.UP * ((top + foot) * 0.5), 
			_axis_size(out, along, 0.15, top - foot, 0.16), 



			_wood(COL_PLANK, h * 0.45), skew, KIND_TIMBER)











	var hb: = _hash01(c.x * 1471, c.y * 331, di + 6)
	_push_box(v, n, cl, 
		flat + out * (face - REVET_CAP_INSET)
			+ Vector3.UP * (mount_cap_top(di) - REVET_CAP_H * 0.5), 
		_axis_size(out, along, REVET_CAP_T, REVET_CAP_H, CELL * 0.99), 


		_wood(COL_BEAM, 0.5 + hb * 0.5), Basis.IDENTITY, KIND_TIMBER)









	if hb > 0.48:
		var hy: = _hash01(c.x * 613, c.y * 887, di + 9)
		var lay: = Basis(Vector3.UP, (hy - 0.5) * 0.3)\
		* Basis(Vector3(1, 0, 0), 0.06 + hy * 0.1)
		_push_box(v, n, cl, 
			flat + out * (CELL * 0.5 - 0.26) + along * ((hy - 0.5) * CELL * 0.3)
				+ Vector3.UP * (0.075 + hy * 0.02), 
			_axis_size(out, along, 0.17 + hy * 0.05, 0.14, 
				CELL * (0.42 + hy * 0.26)), 
			_wood(COL_BEAM, hy), lay, KIND_TIMBER)













func _build_sandbags(c: Vector2i, di: int, foot: Vector3, out: Vector3, 
		along: Vector3, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var per: = int(floor(CELL / BAG_LEN))














	var seat: = -0.03 + float(di) * 0.005
	for k in BAG_COURSES:
		var y0: = seat + BAG_H * (float(k) + 0.5)
		var stagger: = (BAG_LEN * 0.5) if k % 2 == 1 else 0.0
		for i in range(per + 1):
			var u: = - CELL * 0.5 + BAG_LEN * (float(i) + 0.5) + stagger
			if absf(u) > CELL * 0.5 - BAG_LEN * 0.35:
				continue
			var h: = _hash01(c.x * 977 + i, c.y * 613 + k, di)

			if k == BAG_COURSES - 1 and h < 0.16:
				continue
			var len_s: = BAG_LEN * (0.86 + h * 0.2)











			var high_s: = BAG_H * (0.82 + h * 0.3) + float(i % 3) * 0.007











			var y: = y0 + float(i % 4) * 0.011
			var lean: = (h - 0.5) * 0.07 + float(i) * 0.005 - float(k) * 0.004
			var tone: = 0.88 + h * 0.24






















			var cell_tip: = float(absi(c.x * 7 + c.y * 13) % 4) * 0.05
			var lay: = Basis(Vector3.UP, (h - 0.5) * 0.22 + float(i % 3) * 0.05)\
			* Basis(Vector3(1, 0, 0), 
				(h - 0.5) * 0.13 + float(k) * 0.04 + cell_tip)
			_push_box(v, n, cl, 
				foot + along * u + Vector3.UP * y + out * lean, 
				_axis_size(out, along, WALL * 0.96, high_s, len_s), 
				Color(COL_SANDBAG.r * tone, COL_SANDBAG.g * tone, 
					COL_SANDBAG.b * tone), lay, KIND_BAG)







































func _build_traps(c: Vector2i, w: Vector3, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray, frac: = 1.0) -> void :





	if _trap_mm != null:
		return
	for t in _trap_spots(c, w, frac):
		var at: Vector3 = t["at"]
		var yaw: float = t["yaw"]
		var h: float = t["h"]
		if bool(t["hedgehog"]):
			_build_hedgehog(at, yaw, h, v, n, cl)
		else:
			_build_tooth(at, yaw, h, v, n, cl)














func _trap_spots(c: Vector2i, w: Vector3, frac: = 1.0) -> Array:
	var out: Array = []
	var ax: = _traps_axis(c)
	var perp: = Vector3( - ax.z, 0.0, ax.x)
	for i in TRAP_PER_CELL:
		if float(i) + 1.0 > float(TRAP_PER_CELL) * frac:
			break
		var f: = (float(i) + 0.5) / float(TRAP_PER_CELL) - 0.5
		var h0: = _hash01(c.x * 419 + i * 37, c.y * 733, 6)
		var h1: = _hash01(c.x * 227, c.y * 941 + i * 53, 6)




		var at: = w + ax * (CELL * f)\
		+ perp * ((h0 - 0.5) * (TRAP_SPAN * 0.62))
		out.append({"at": at, "yaw": (h1 - 0.5) * 1.4, "h": h1, 
			"hedgehog": h0 < 0.55})
	return out







func _setup_traps() -> void :
	if not ResourceLoader.exists(TRAP_MODEL):
		return
	var packed: PackedScene = load(TRAP_MODEL)
	if packed == null:
		return
	var inst: = packed.instantiate()
	var src_mesh: Mesh = null
	for ch in inst.get_children():
		if ch is MeshInstance3D and (ch as MeshInstance3D).mesh != null:
			src_mesh = (ch as MeshInstance3D).mesh
			break
	inst.queue_free()
	if src_mesh == null:
		return
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = src_mesh
	_trap_mm = MultiMeshInstance3D.new()
	_trap_mm.name = "TankTraps"
	_trap_mm.multimesh = mm




	_trap_mm.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_trap_mm)














func _flush_traps() -> void :
	if _trap_mm == null:
		return





	var th = _line_jobs.get(JOB_TRAPS)
	var sig: = traps.size() * 7919 + 1
	for c: Vector2i in traps:
		sig = (sig * 31 + c.x * 73856093 + c.y * 19349663) & 2147483647
	for c: Vector2i in works:
		if c.x < LINE_X and job_at(c) == JOB_TRAPS:
			sig = (sig * 31 + c.x * 83492791 + c.y * 2654435
				+ int(float(works[c].done) * float(TRAP_PER_CELL))) & 2147483647
	if th != null and th.has_method("draw_sig"):
		sig = (sig * 31 + int(th.draw_sig())) & 2147483647
	if sig == _trap_sig:
		return
	_trap_sig = sig
	var xf: Array[Transform3D] = []
	for c: Vector2i in traps:
		for t in _trap_spots(c, centre_of(c)):
			xf.append(_trap_xf(t))
	for c: Vector2i in works:

		if c.x >= LINE_X or job_at(c) != JOB_TRAPS:
			continue
		for t in _trap_spots(c, centre_of(c), float(works[c].done)):
			xf.append(_trap_xf(t))
	if th != null and th.has_method("append_xforms"):
		th.append_xforms(xf)

	var mm: = _trap_mm.multimesh
	if xf.is_empty():
		mm.visible_instance_count = 0
		_trap_mm.visible = false
		return
	_trap_mm.visible = true
	if mm.instance_count < xf.size():
		mm.instance_count = xf.size() + 32
	mm.visible_instance_count = xf.size()
	var box: = AABB(xf[0].origin, Vector3.ZERO)
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])



		box = box.merge(xf[i] * mm.mesh.get_aabb())
	mm.custom_aabb = box
	_trap_mm.custom_aabb = box


func _trap_xf(t: Dictionary) -> Transform3D:
	var at: Vector3 = t["at"]
	var h: float = t["h"]




	return Transform3D(Basis(Vector3.UP, t["yaw"]).scaled(
		Vector3.ONE * (0.92 + h * 0.17)), 
		at - Vector3.UP * TRAP_BURY)





func _build_hedgehog(at: Vector3, yaw: float, h: float, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray) -> void :
	var col: = COL_TRAP_STEEL



	var mid: = at + Vector3.UP * (HEDGEHOG_LEN * 0.34)
	var tilt: = [Vector3(0.62, 0.72, 0.3), Vector3(-0.55, 0.7, 0.45), 
		Vector3(0.02, 0.74, -0.67)]
	for k in 3:
		var axis: Vector3 = tilt[k].normalized().rotated(Vector3.UP, yaw)
		var up: = Vector3.UP if absf(axis.y) < 0.95 else Vector3.FORWARD
		var right: = up.cross(axis).normalized()
		var b: = Basis(right, right.cross(axis).normalized(), axis)
		_push_box(v, n, cl, mid, Vector3(HEDGEHOG_T, HEDGEHOG_T, 
			HEDGEHOG_LEN * (0.9 + h * 0.2)), col, b, KIND_BARE)



	_push_box(v, n, cl, mid, Vector3(HEDGEHOG_T * 2.4, HEDGEHOG_T * 2.4, 
		HEDGEHOG_T * 2.4), COL_TRAP_STEEL.darkened(0.18), 
		Basis(Vector3.UP, yaw + 0.5), KIND_BARE)

















func _build_tooth(at: Vector3, yaw: float, h: float, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray) -> void :
	var height: float = TOOTH_H * (0.92 + h * 0.16)
	var hb: float = TOOTH_BASE * 0.5
	var ht: float = TOOTH_TOP * 0.5
	var b: = Basis(Vector3.UP, yaw)



	var y0: = -0.06
	var corners: = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	var low: Array[Vector3] = []
	var high: Array[Vector3] = []
	for k in 4:
		var q: Vector2 = corners[k]
		low.append(at + b * Vector3(q.x * hb, y0, q.y * hb))
		high.append(at + b * Vector3(q.x * ht, height, q.y * ht))
	for k in 4:
		var k2: = (k + 1) % 4




		var mid: Vector3 = (low[k] + low[k2]) * 0.5 - at
		mid.y = 0.0
		_push_quad(v, n, cl, low[k], low[k2], high[k2], high[k], 
			COL_TRAP_CONCRETE, mid.normalized(), KIND_BARE)
	_push_cap(v, n, cl, high, COL_TRAP_CONCRETE.lightened(0.04), Vector3.UP, 
		KIND_BARE)


func _build_coil(c: Vector2i, w: Vector3, ax: Vector3, phase01: float, 
		v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray) -> void :
	var perp: = Vector3( - ax.z, 0.0, ax.x)
	var rad: = WIRE_H * 0.46











	const COIL_TURNS: = 6.2
	const COIL_SEGS: = 7
	var steps: = int(COIL_TURNS * float(COIL_SEGS))
	var span: = CELL * 1.04



	var phase: = phase01 * TAU
	var prev: = Vector3.ZERO
	for i in range(steps + 1):
		var f: = float(i) / float(steps)
		var a: = phase + f * COIL_TURNS * TAU



		var here: = w + ax * ( - span * 0.5 + span * f)\
		+ perp * (cos(a) * rad * 1.25)\
		+ Vector3.UP * (rad + sin(a) * rad * 0.86)
		if i == 0:
			prev = here
			continue
		var mid: = (prev + here) * 0.5
		var seg: = here - prev
		var length: = seg.length()
		prev = here
		if length > 0.001:
			var h: = _hash01(c.x * 977 + i, c.y * 613, 5)



			var b: = Basis()
			var fwd: = seg / length
			var up: = Vector3.UP if absf(fwd.y) < 0.95 else Vector3.FORWARD
			var right: = up.cross(fwd).normalized()
			b = FaceFix.aimed(right, fwd)







			var g: = 0.03 + h * 0.012
			b = b * Basis(Vector3(0, 0, 1), h * 0.9 + float(i) * 0.31)
			_push_box(v, n, cl, mid, Vector3(g, g, length * 1.02), 
				COL_WIRE.lightened(h * 0.22), b)



	for e: float in [-1.0, 1.0]:
		var hp: = _hash01(c.x * 1291 + int(e), c.y * 457, 5)
		var top: = WIRE_H * (0.9 + hp * 0.26)



		var lay: = Basis(Vector3.UP, 0.06 + hp * 0.5)\
		* Basis(perp, e * (0.1 + hp * 0.07))
		_push_box(v, n, cl, 
			w + ax * (e * (CELL * 0.5 - 0.12)) + Vector3.UP * (top * 0.5 - 0.06), 
			Vector3(0.06, top + 0.12, 0.06), COL_WIRE.darkened(0.18), lay)













const WIRE_VARIANTS: = 4
const WIRE_CHUNK: = 96.0
var _wire_rolls: Array[ArrayMesh] = []
var _wire_mm: = {}
var _wire_sig: = -1





var _mine_mm: Array[MultiMeshInstance3D] = []
var _mine_sig: = -1


func _wire_roll(variant: int) -> ArrayMesh:
	while _wire_rolls.size() <= variant:
		var k: = _wire_rolls.size()
		var v: = PackedVector3Array()
		var n: = PackedVector3Array()
		var cl: = PackedColorArray()



		_build_coil(Vector2i(17 + k * 131, 29 + k * 257), Vector3.ZERO, 
			Vector3.RIGHT, float(k) / float(WIRE_VARIANTS), v, n, cl)
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_COLOR] = cl
		var am: = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		_wire_rolls.append(am)
	return _wire_rolls[variant]






func _flush_wire() -> void :
	var sig: = wire.size()
	for c: Vector2i in wire:
		sig = (sig * 31 + c.x * 73856093 + c.y * 19349663) & 2147483647
	if sig == _wire_sig:
		return
	_wire_sig = sig
	var groups: = {}
	for c: Vector2i in wire:
		var w: = centre_of(c)
		var ax: = _wire_axis(c)
		var variant: = mini(int(_hash01(c.x * 331, c.y * 719, 5) * WIRE_VARIANTS), 
			WIRE_VARIANTS - 1)


		var yaw: = atan2( - ax.z, ax.x)
		if _hash01(c.x * 613, c.y * 227, 5) < 0.5:
			yaw += PI
		var key: = Vector3i(int(floor((w.x + half) / WIRE_CHUNK)), 
			int(floor((w.z + half) / WIRE_CHUNK)), variant)
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(Transform3D(Basis(Vector3.UP, yaw), w))
	for key: Vector3i in _wire_mm:
		if not groups.has(key):
			var old: MultiMeshInstance3D = _wire_mm[key]
			old.multimesh.visible_instance_count = 0
			old.visible = false
	for key: Vector3i in groups:
		var xf: Array = groups[key]
		var mmi: MultiMeshInstance3D = _wire_mm.get(key)
		if mmi == null:
			var mm: = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = _wire_roll(key.z)
			mmi = MultiMeshInstance3D.new()
			mmi.name = "Wire_%d_%d_%d" % [key.x, key.y, key.z]
			mmi.multimesh = mm
			mmi.material_override = _mat

			mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			add_child(mmi)
			_wire_mm[key] = mmi
		var mmr: = mmi.multimesh
		if mmr.instance_count < xf.size():
			mmr.instance_count = xf.size() + 8
		mmr.visible_instance_count = xf.size()
		var roll_box: = mmr.mesh.get_aabb()
		var box: = (xf[0] as Transform3D) * roll_box
		for i in xf.size():
			mmr.set_instance_transform(i, xf[i])
			box = box.merge((xf[i] as Transform3D) * roll_box)
		mmr.custom_aabb = box
		mmi.custom_aabb = box
		mmi.visible = true



func _flush_mines() -> void :
	if _mine_mm.size() < 2:
		return
	var sig: = mines.size()
	for c: Vector2i in mines:
		sig = (sig * 31 + c.x * 73856093 + c.y * 19349663
			+ (7 if mines[c].get("spotted", false) else 0)) & 2147483647
	if sig == _mine_sig:
		return
	_mine_sig = sig
	var groups: Array = [[], []]
	for c: Vector2i in mines:
		(groups[1 if mines[c].get("spotted", false) else 0] as Array).append(
			Transform3D(_mine_lie(c), centre_of(c)))


	for i in 2:
		var xf: Array = groups[i]
		var mmi: = _mine_mm[i]
		var mm: = mmi.multimesh
		if xf.is_empty():
			mm.visible_instance_count = 0
			mmi.visible = false
			continue
		if mm.instance_count < xf.size():
			mm.instance_count = xf.size() + 16
		mm.visible_instance_count = xf.size()
		var one: = mm.mesh.get_aabb()
		var box: = (xf[0] as Transform3D) * one
		for k in xf.size():
			mm.set_instance_transform(k, xf[k])
			box = box.merge((xf[k] as Transform3D) * one)
		mm.custom_aabb = box
		mmi.custom_aabb = box
		mmi.visible = true











func _wire_axis(c: Vector2i) -> Vector3:
	for di in [0, 2]:
		var d: = DIRS[di]
		if wire.has(c + d) or wire.has(c - d)\
		or _staked_job(c + d, JOB_WIRE) or _staked_job(c - d, JOB_WIRE):
			return Vector3(float(d.x), 0.0, float(d.y))
	return Vector3.RIGHT





func _mine_shape(spotted: bool) -> ArrayMesh:
	var col: = COL_MINE if not spotted else COL_MINE.lerp(Color(0.85, 0.35, 0.2), 0.55)
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	_push_mine(v, n, cl, Vector3.ZERO, Basis.IDENTITY, col)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am





func _mine_lie(c: Vector2i) -> Basis:
	var h: = _hash01(c.x * 733, c.y * 251, 47)
	var tilt: = deg_to_rad(1.0 + 2.5 * _hash01(c.x * 97, c.y * 389, 53))
	return Basis(Vector3.UP, h * TAU) * Basis(Vector3.RIGHT, tilt)











func _push_mine(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		w: Vector3, lie: Basis, col: Color) -> void :
	var rim: = col.lightened(0.1)
	var fuze: = Color(0.07, 0.07, 0.066)



	var drum: = [Vector2(0.15, -0.03), Vector2(0.155, 0.07)]
	var lip: = [Vector2(0.155, 0.07), Vector2(0.161, 0.08), Vector2(0.157, 0.09), 
		Vector2(0.146, 0.093)]
	var lid: = [Vector2(0.146, 0.093), Vector2(0.138, 0.089), Vector2(0.11, 0.095), 
		Vector2(0.072, 0.101), Vector2(0.06, 0.101)]
	var well: = [Vector2(0.06, 0.101), Vector2(0.06, 0.108), Vector2(0.046, 0.108)]
	var cap: = [Vector2(0.041, 0.104), Vector2(0.041, 0.127), Vector2(0.036, 0.133), 
		Vector2(0.0, 0.135)]
	for part: Array in [[drum, col], [lip, rim], [lid, col], [well, col.darkened(0.15)], 
			[cap, fuze]]:
		var prof: Array = part[0]
		for i in prof.size() - 1:
			_push_band(v, n, cl, w, lie, prof[i], prof[i + 1], part[1], MINE_SEGS)


const MINE_SEGS: = 20






func _push_band(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		w: Vector3, lie: Basis, a: Vector2, b: Vector2, col: Color, segs: int, 
		kind: = KIND_BARE) -> void :
	var t: = b - a
	if t.length_squared() < 1e-10:
		return

	var pn: = Vector2(t.y, - t.x).normalized()
	for i in segs:
		var a0: = TAU * float(i) / float(segs)
		var a1: = TAU * float(i + 1) / float(segs)
		var e0: = Vector3(cos(a0), 0.0, sin(a0))
		var e1: = Vector3(cos(a1), 0.0, sin(a1))
		var pa: = lie * (e0 * a.x + Vector3.UP * a.y)
		var pb: = lie * (e1 * a.x + Vector3.UP * a.y)
		var pc: = lie * (e1 * b.x + Vector3.UP * b.y)
		var pd: = lie * (e0 * b.x + Vector3.UP * b.y)
		var na: = (lie * (e0 * pn.x + Vector3.UP * pn.y)).normalized()
		var nb: = (lie * (e1 * pn.x + Vector3.UP * pn.y)).normalized()
		var want: = (na + nb) * 0.5


		var ph: = 0.8
		var g0: = 1.0 + 0.07 * sin(a0 * 3.0 + ph) + 0.04 * sin(a0 * 7.0 + ph * 2.3)
		var g1: = 1.0 + 0.07 * sin(a1 * 3.0 + ph) + 0.04 * sin(a1 * 7.0 + ph * 2.3)
		var gs: = [g0, g1, g1, g0]
		var fn: = (pb - pa).cross(pd - pa)
		if fn.length_squared() < 1e-14:
			fn = (pc - pb).cross(pa - pb)
		var flip: = fn.dot(want) < 0.0
		var order: Array = [3, 1, 2, 3, 0, 1] if flip else [0, 2, 1, 0, 3, 2]
		var ps: = [pa, pb, pc, pd]
		var ns: = [na, nb, nb, na]
		for k: int in order:
			var nk: Vector3 = ns[k]
			var shade: = (0.78 + 0.22 * clampf(nk.dot(Vector3(0.35, 0.86, 0.36)), 0.0, 1.0))\
			* float(gs[k])
			v.append(w + (ps[k] as Vector3))
			n.append(nk)
			cl.append(Color(col.r * shade, col.g * shade, col.b * shade, kind))




















































func _rebuild_works() -> void :
	var all: = _work_dirty or not _work_redraw or old_works_draw
	var dirty: = _tile_dirty
	_work_dirty = false
	_work_redraw = false
	_tile_dirty = {}


	sync_fixtures()
	if _footprint != null:
		var tf: = _pb()
		_footprint.rebuild(self)
		_pe(&"works_footprint", tf)
	if old_works_draw:
		var a: = works_arrays(works.keys())
		_work_mesh.mesh = _works_mesh(a[0], a[1], a[2])
		_flush_traps()
		return
	if all:
		_tile_of.clear()
		_work_nbr.clear()


	var tg: = _pb()
	var groups: = {}
	for c: Vector2i in works:
		if c.x >= TunnelNet.KEY_X:
			continue
		var t: = _work_tile(c)
		var g = groups.get(t)
		if g == null:
			g = []
			groups[t] = g
		g.append(c)
		if c.x < SECTION_X:
			var sig: = _nbr_sig(c)
			if sig >= 0 and int(_work_nbr.get(c, -1)) != sig:
				_work_nbr[c] = sig
				dirty[t] = true
	if all:
		for t in _work_tiles:
			dirty[t] = true
		for t in groups:
			dirty[t] = true
	_pe(&"works_group", tg)
	var tt: = _pb()
	for t: Vector2i in dirty:
		var v: = PackedVector3Array()
		var n: = PackedVector3Array()
		var cl: = PackedColorArray()
		for c: Vector2i in groups.get(t, []):
			_draw_work(c, v, n, cl)
		_commit_tile(t, v, n, cl)
	_pe(&"works_tiles", tt)
	_flush_traps()




static var old_works_draw: = UserArgs.args.has("--oldworksdraw")


const WORK_TILE: = 24.0

var _work_tiles: = {}



var _tile_dirty: = {}
var _work_redraw: = false


var _tile_of: = {}

var _work_nbr: = {}



func _work_tile(c: Vector2i) -> Vector2i:
	var t = _tile_of.get(c)
	if t == null:
		var w: = centre_of(c)
		t = Vector2i(floori(w.x / WORK_TILE), floori(w.z / WORK_TILE))
		_tile_of[c] = t
	return t



func _mark_work(c: Vector2i) -> void :
	_work_redraw = true
	if c.x < TunnelNet.KEY_X:
		_tile_dirty[_work_tile(c)] = true





func _mark_staked(c: Vector2i, staked: bool) -> void :
	_work_redraw = true
	if c.x >= TunnelNet.KEY_X:
		return
	if staked:
		_tile_of.erase(c)
	_tile_dirty[_work_tile(c)] = true
	if not staked:
		_tile_of.erase(c)
		_work_nbr.erase(c)
	if c.x < SECTION_X:
		for d: Vector2i in DIRS:
			if works.has(c + d):
				_tile_dirty[_work_tile(c + d)] = true
	elif c.x < LINE_X:
		for k: int in [c.y - 1, c.y + 1]:
			var nk: = Vector2i(c.x, k)
			if works.has(nk):
				_tile_dirty[_work_tile(nk)] = true



func _mark_line(L: Line) -> void :
	_work_redraw = true
	if L == null:
		return
	for k in L.spans.size():
		var key: = line_key(L.id, k)
		if works.has(key):
			_tile_dirty[_work_tile(key)] = true






func _nbr_sig(c: Vector2i) -> int:
	var meta: Dictionary = works[c].get("meta", {})
	if meta.has("repair") or meta.has("bare"):
		return -1
	var job: = String(meta.get("job", ""))
	var sig: = 0
	var bit: = 1
	if job == "":
		if meta.get("quiet", false):
			return -1
		for d: Vector2i in DIRS:
			if works.has(c + d):
				sig |= bit
			if cells.has(c + d):
				sig |= bit << 1
			bit <<= 2
		return sig
	if job == JOB_WIRE:
		for d: Vector2i in DIRS:
			if wire.has(c + d):
				sig |= bit
			if _staked_job(c + d, JOB_WIRE):
				sig |= bit << 1
			bit <<= 2
		return sig
	if job == JOB_TRAPS:
		for d: Vector2i in DIRS:
			if traps.has(c + d):
				sig |= bit
			if _staked_job(c + d, JOB_TRAPS):
				sig |= bit << 1
			bit <<= 2
		return sig
	return -1




func _commit_tile(t: Vector2i, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var mi: MeshInstance3D = _work_tiles.get(t)
	if v.is_empty():
		if mi != null:
			_work_tiles.erase(t)
			_work_mesh.remove_child(mi)
			mi.queue_free()
		return
	if mi == null:
		mi = MeshInstance3D.new()
		mi.name = "Tile_%d_%d" % [t.x, t.y]
		mi.material_override = _mat
		_work_mesh.add_child(mi)
		_work_tiles[t] = mi
	mi.mesh = _works_mesh(v, n, cl)


static func _works_mesh(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> ArrayMesh:
	if v.is_empty():
		return null
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am





func works_arrays(keys: Array) -> Array:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	for c: Vector2i in keys:
		if works.has(c):
			_draw_work(c, v, n, cl)
	return [v, n, cl]



func works_meshes() -> Array[ArrayMesh]:
	var out: Array[ArrayMesh] = []
	if _work_mesh == null:
		return out
	if _work_mesh.mesh is ArrayMesh:
		out.append(_work_mesh.mesh as ArrayMesh)
	for t in _work_tiles:
		var mi: MeshInstance3D = _work_tiles[t]
		if is_instance_valid(mi) and mi.mesh is ArrayMesh:
			out.append(mi.mesh as ArrayMesh)
	return out






func _draw_work(c: Vector2i, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var done: float = works[c].done

	if c.x >= TunnelNet.KEY_X:
		return
	if c.x >= LINE_X:
		_draw_line_section(c, done, v, n, cl)
		return
	if c.x >= SECTION_X:
		_draw_section(c, done, v, n, cl)
		return



	var wm: Dictionary = works[c].get("meta", {})
	if wm.has("repair") or wm.has("bare"):
		return


	if String((works[c].get("meta", {}) as Dictionary).get("job", "")) == JOB_IED:
		return


	if String((works[c].get("meta", {}) as Dictionary).get("job", "")) == JOB_SANDBAG:
		parapet_progress(c, done)
		return
	var w: = centre_of(c)
	var cut: float = pow(clampf(done, 0.0, 1.0), DIG_CURVE)
	var depth: = DEPTH * cut
	var job: = job_at(c)






	var e: = CELL * 0.5 - 0.08
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var h: = 0.34 + _hash01(c.x * 41 + int(sx), c.y * 97 + int(sz), 3) * 0.1



			_push_box(v, n, cl, 
				Vector3(w.x + sx * e, h * 0.5 - WORK_BURY * 0.5, w.z + sz * e), 
				Vector3(0.055, h + WORK_BURY, 0.055), COL_STAKE, 
				Basis.IDENTITY, KIND_TIMBER)
	for k in 4:
		var a: = DIRS[k]
		var mid: = w + Vector3(float(a.x), 0.0, float(a.y)) * e
		var span: = _axis_size(Vector3(float(a.x), 0.0, float(a.y)), 
			Vector3.ZERO, 0.02, 0.018, CELL - 0.16)
		_push_box(v, n, cl, Vector3(mid.x, 0.3, mid.z), span, COL_TAPE)









	if job != "":
		_draw_job(c, w, job, clampf(done, 0.0, 1.0), v, n, cl)
		return










	if works[c].get("meta", {}).get("quiet", false):
		return

	if depth < 0.02:
		return












	var open: = lerpf(0.66, CHANNEL + FACE_WANDER, cut)





	_push_box(v, n, cl, Vector3(w.x, CUT_LIFT - 0.04, w.z), 
		Vector3(open, 0.08, open), COL_CUT.darkened(0.2), Basis.IDENTITY, KIND_EARTH)
	for k in 4:
		var d: = DIRS[k]
		var out: = Vector3(float(d.x), 0.0, float(d.y))
		var along: = Vector3(float( - d.y), 0.0, float(d.x))








		if works.has(c + d):
			continue
		var hb: = _hash01(c.x * 313, c.y * 577, k)
		var off: = open * 0.5 + 0.07










		_push_box(v, n, cl, 
			Vector3(w.x, (CUT_LIP - depth) * 0.5, w.z) + out * off, 
			_axis_size(out, along, 0.16 + hb * 0.06, depth + CUT_LIP, CELL), 
			COL_CUT.lerp(COL_EARTH, 0.2 + hb * 0.4), Basis.IDENTITY, KIND_EARTH)







		if cells.has(c + d):
			continue
		for r in 2:
			var f: = float(r)
			var hgt: = PARAPET_H * (0.7 - f * 0.34) * (0.8 + hb * 0.4) * cut
			_push_box(v, n, cl, 
				Vector3(w.x, 0.0, w.z)
					+ out * (off + 0.22 + f * 0.42 + hb * 0.06)
					+ Vector3.UP * ((hgt - BANK_SINK) * 0.5 - f * 0.02), 
				_axis_size(out, along, 0.42 + f * 0.3, 
					hgt + BANK_SINK + f * 0.04, CELL), 
				COL_SPOIL.lerp(COL_EARTH, 0.26 - f * 0.16), Basis.IDENTITY, KIND_EARTH)



	var bl: = (CELL - 0.16) * clampf(done, 0.0, 1.0)
	_push_box(v, n, cl, 
		Vector3(w.x - (CELL - 0.16 - bl) * 0.5, 0.4, w.z - e), 
		Vector3(bl, 0.045, 0.045), COL_TAPE.lightened(0.25))








func _draw_section(c: Vector2i, done: float, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray) -> void :
	var s: = stroke_of(c)
	if s == null or c.y >= s.spans.size():
		return
	var k: = c.y
	var line: = TrenchBrush.is_line(s.kind)
	var cut: float = pow(clampf(done, 0.0, 1.0), DIG_CURVE)
	var depth: = DEPTH * cut
	var w: = TrenchBrush.width_of(s.kind)
	var pts: PackedVector2Array
	var tape: = w * 0.5 + 0.12
	if line:
		var span: = s.spans[k]
		pts = TrenchBrush.piece(s.line, s.arc, span.x, span.y)
	else:

		var m: = s.mid(0)
		pts = PackedVector2Array()
		for q in s.line:
			pts.append(m + (q - m) * (1.0 + 0.12 / maxf((q - m).length(), 0.5)))
		pts.append(pts[0])
		tape = 0.0
	var open: = lerpf(0.66, w + FACE_WANDER, cut)
	for i in pts.size() - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		var seg: = b - a
		var len: = seg.length()
		if len < 0.05:
			continue
		var al: = seg / len
		var ac: = Vector2( - al.y, al.x)
		var mid: = (a + b) * 0.5
		var al3: = Vector3(al.x, 0.0, al.y)
		var ac3: = Vector3(ac.x, 0.0, ac.y)
		var basis: = Basis(al3, Vector3.UP, ac3)
		var hb: = _hash01(s.id * 313 + k, i * 577, 7)

		for side: float in ([1.0, -1.0] if line else [0.0]):
			var o: = ac * (tape * side)
			var ph: = 0.34 + _hash01(s.id * 41 + k, i * 97 + int(side), 3) * 0.1
			_push_box(v, n, cl, Vector3(a.x + o.x, ph * 0.5 - WORK_BURY * 0.5, a.y + o.y), 
				Vector3(0.055, ph + WORK_BURY, 0.055), COL_STAKE, Basis.IDENTITY, KIND_TIMBER)
			_push_box(v, n, cl, Vector3(mid.x + o.x, 0.3, mid.y + o.y), 
				Vector3(len, 0.018, 0.02), COL_TAPE, basis)
		if depth < 0.02 or not line:
			if depth >= 0.02:
				var m: = s.mid(0)
				var d2: = lerpf(0.6, FrontWorks.PIT_R * 2.0, cut)
				_push_box(v, n, cl, Vector3(m.x, CUT_LIFT - 0.04, m.y), 
					Vector3(d2, 0.08, d2), COL_CUT.darkened(0.2), Basis.IDENTITY, KIND_EARTH)
			continue


		_push_box(v, n, cl, Vector3(mid.x, CUT_LIFT - 0.04, mid.y), 
			Vector3(len + 0.1, 0.08, open), COL_CUT.darkened(0.2), basis, KIND_EARTH)
		for side: float in [1.0, -1.0]:
			var off: = open * 0.5 + 0.07
			_push_box(v, n, cl, 
				Vector3(mid.x, (CUT_LIP - depth) * 0.5, mid.y) + ac3 * (off * side), 
				Vector3(len, depth + CUT_LIP, 0.16 + hb * 0.06), 
				COL_CUT.lerp(COL_EARTH, 0.2 + hb * 0.4), basis, KIND_EARTH)


			var parapet: = ac.dot(s.front) * side > 0.0
			for r in 2:
				var f: = float(r)
				var hgt: = PARAPET_H * (0.7 - f * 0.34) * (0.8 + hb * 0.4) * cut\
				* (1.2 if parapet else 0.7)
				_push_box(v, n, cl, 
					Vector3(mid.x, 0.0, mid.y) + ac3 * ((off + 0.22 + f * 0.42 + hb * 0.06) * side)
						+ Vector3.UP * ((hgt - BANK_SINK) * 0.5 - f * 0.02), 
					Vector3(len, hgt + BANK_SINK + f * 0.04, 0.42 + f * 0.3), 
					COL_SPOIL.lerp(COL_EARTH, 0.26 - f * 0.16), basis, KIND_EARTH)
	if not line:
		return



	if depth >= 0.02:
		for end in 2:
			var nk: = k - 1 if end == 0 else k + 1
			if nk >= 0 and nk < s.spans.size() and works.has(section_key(s.id, nk)):
				continue
			var p: = pts[0] if end == 0 else pts[pts.size() - 1]
			var q: = pts[1] if end == 0 else pts[pts.size() - 2]
			var al: = (q - p).normalized()
			if al.length_squared() < 1e-06:
				continue
			var basis: = Basis(Vector3(al.x, 0.0, al.y), Vector3.UP, Vector3( - al.y, 0.0, al.x))
			_push_box(v, n, cl, Vector3(p.x, (CUT_LIP - depth) * 0.5, p.y), 
				Vector3(0.16, depth + CUT_LIP, open), COL_CUT.lerp(COL_EARTH, 0.3), basis, 
				KIND_EARTH)

	var span: = s.spans[k]
	var bm: = TrenchBrush.point_at(s.line, s.arc, (span.x + span.y) * 0.5, - tape)
	var ax: = _section_axis(c)
	var bl: = (span.y - span.x - 0.3) * clampf(done, 0.0, 1.0)
	if bl > 0.02:
		_push_box(v, n, cl, Vector3(bm.x, 0.4, bm.y) - ax * ((span.y - span.x - 0.3 - bl) * 0.5), 
			Vector3(bl, 0.045, 0.045), COL_TAPE.lightened(0.25), 
			Basis(ax, Vector3.UP, ax.cross(Vector3.UP)))















func _draw_job(c: Vector2i, w: Vector3, job: String, done: float, 
		v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray) -> void :
	match job:
		JOB_DUMP:




			var meta: Dictionary = works[c].get("meta", {})
			var at: Vector3 = meta.get("at", Vector3(w.x, - DEPTH, w.z))
			var dir: Vector3 = meta.get("dir", Vector3.RIGHT)
			var across: = Vector3( - dir.z, 0.0, dir.x)
			var basis: = Basis(across, Vector3.UP, - dir)
			_push_box(v, n, cl, at + Vector3.UP * 0.02, Vector3(1.4, 0.03, 0.8), 
				COL_CUT.darkened(0.25), basis, KIND_EARTH)
			if done > 0.05:
				var h: = TunnelDump.SHELF_H * clampf(done * 1.4, 0.0, 1.0)
				for sx in [ - TunnelDump.SHELF_W * 0.5 + 0.12, TunnelDump.SHELF_W * 0.5 - 0.12]:
					for sz in [ - TunnelDump.SHELF_D * 0.5 + 0.06, TunnelDump.SHELF_D * 0.5 - 0.06]:
						_push_box(v, n, cl, at + basis * Vector3(sx, h * 0.5, sz), 
							Vector3(0.07, h, 0.07), COL_BEAM, basis, KIND_TIMBER)
			if done > 0.7:
				for sz in [ - TunnelDump.SHELF_D * 0.5 + 0.15, TunnelDump.SHELF_D * 0.5 - 0.15]:
					_push_box(v, n, cl, at + basis * Vector3(0.0, TunnelDump.SHELF_H + 0.02, sz), 
						Vector3(TunnelDump.SHELF_W, 0.04, 0.26), COL_PLANK, basis, KIND_TIMBER)
		JOB_WIRE:




			var ax: = _wire_axis(c)
			var perp: = Vector3( - ax.z, 0.0, ax.x)
			var rad: = WIRE_H * 0.46




			var steps: = int(37.0 * done)
			var prev: = Vector3.ZERO
			for i in range(steps + 1):
				var f: = float(i) / 37.0
				var a: = f * 6.2 * TAU
				var here: = w + ax * ( - CELL * 0.5 + CELL * f)\
				+ perp * (cos(a) * rad * 1.25)\
				+ Vector3.UP * (rad + sin(a) * rad * 0.86)
				if i == 0:
					prev = here
					continue
				var seg: = here - prev
				var length: = seg.length()
				prev = here
				if length < 0.001:
					continue
				var fwd: = seg / length
				var up: = Vector3.UP if absf(fwd.y) < 0.95 else Vector3.FORWARD
				var right: = up.cross(fwd).normalized()
				_push_box(v, n, cl, here - seg * 0.5, Vector3(0.03, 0.03, length * 1.1), 
					COL_WIRE, FaceFix.aimed(right, fwd))
		JOB_MINE:



			var hs: = _hash01(c.x * 733, c.y * 251, 47)




			var mh: = 0.06 + done * 0.03
			_push_box(v, n, cl, Vector3(w.x, mh * 0.5 - WORK_BURY, w.z), 
				Vector3(0.34 + done * 0.3, mh + WORK_BURY, 0.34 + done * 0.26), 
				COL_CUT.lerp(COL_MUD, 0.4), Basis(Vector3.UP, 0.2 + hs * 1.1), KIND_EARTH)
			if done > 0.75:



				_push_mine(v, n, cl, Vector3(w.x, mh - WORK_BURY * 0.5 - 0.03, w.z), 
					_mine_lie(c), COL_MINE)
		JOB_TRAPS:







			_build_traps(c, w, v, n, cl, done)
		JOB_HMG:








			var gm: Dictionary = works[c].get("meta", {})
			var gat: Vector3 = gm.get("at", w)
			gat.y = 0.0
			var gyaw: = float(gm.get("yaw", 0.0))
			if bool(gm.get("lip", false)):


				var gout: Vector3 = gm.get("out", Vector3(sin(gyaw), 0.0, cos(gyaw)))
				var galong: = Vector3(gout.z, 0.0, - gout.x)
				var gd: = MgNest.lip_pivot_d()
				var gb: = Basis(galong, Vector3.UP, gout)
				for cs in MgNest.CHEEK_COURSES:
					var have2: float = clampf(done * 1.4 - float(cs) * 0.35, 0.0, 1.0)
					if have2 <= 0.0:
						break
					for side: float in [-1.0, 1.0]:
						for i2 in 2:
							if float(i2) / 2.0 > have2:
								continue
							var z: = - gd + MgNest.CHEEK_Z0 + 0.28 + float(i2) * 0.52
							var hh2: = _hash01(c.x * 251 + i2, c.y * 617 + cs, 13 + int(side))
							_push_box(v, n, cl, gat + galong * ((MgNest.CHEEK_IN + MgNest.CHEEK_OUT)
								* 0.5 * side) + gout * z + Vector3.UP * (0.17 * (float(cs) + 0.5) - WORK_BURY), 
								Vector3(0.34, 0.17 + WORK_BURY, 0.5), 
								COL_SANDBAG.lerp(COL_SPOIL, hh2 * 0.3), gb, KIND_BAG)
				if done > 0.72:
					var head: = gat + Vector3.UP * 0.12
					for foot: Vector3 in [gat + gout * 0.55, gat - gout * (gd - 0.08) + galong * 0.8, 
							gat - gout * (gd - 0.08) - galong * 0.8]:
						var leg2: = head - foot
						var up2: = leg2.normalized()
						var sd2: = (Vector3.RIGHT if absf(up2.y) > 0.95
							else Vector3.UP).cross(up2).normalized()
						_push_box(v, n, cl, (head + foot) * 0.5, 
							Vector3(0.05, leg2.length(), 0.05), COL_TRAP_STEEL, 
							Basis(sd2, up2, sd2.cross(up2)), KIND_BARE)
				return
			var gturn: = Basis(Vector3.UP, gyaw)
			var courses: int = 3
			for cs in courses:
				var have: float = clampf(done * 1.25 - float(cs) * 0.3, 0.0, 1.0)
				if have <= 0.0:
					break
				for i in 7:
					if float(i) / 7.0 > have:
						continue
					var a: = (float(i) / 6.0 - 0.5) * 2.1
					var hh: = _hash01(c.x * 251 + i, c.y * 617 + cs, 11)
					_push_box(v, n, cl, 
						gat + gturn * Vector3(sin(a) * 0.88, 
							0.19 * (float(cs) + 0.5) - WORK_BURY, cos(a) * 0.88), 
						Vector3(0.46, 0.19 + WORK_BURY, 0.3), 
						COL_SANDBAG.lerp(COL_SPOIL, hh * 0.3), 
						Basis(Vector3.UP, gyaw + a + 0.06 * float(cs)), KIND_BAG)
			if done > 0.72:
				for k in 3:
					var la: = float(k) / 3.0 * TAU + 0.5
					var top: = Vector3(0.0, MgNest.BORE_H - 0.16, 0.0)
					var foot: = Vector3(sin(la) * 0.44, 0.0, cos(la) * 0.44)
					var leg: = top - foot
					var up: = leg.normalized()
					var sd: = (Vector3.RIGHT if absf(up.y) > 0.95
						else Vector3.UP).cross(up).normalized()
					_push_box(v, n, cl, gat + (top + foot) * 0.5, 
						Vector3(0.06, leg.length(), 0.06), COL_TRAP_STEEL, 
						Basis(sd, up, sd.cross(up)), KIND_BARE)
		JOB_NET:



			nets()
			return



















func _wood(base: Color, h: float) -> Color:
	var tone: = clampf(1.0 - WOOD_VARY + h * WOOD_VARY * 2.0, 0.18, 1.0 + WOOD_VARY)
	var lum: = base.r * 0.3 + base.g * 0.59 + base.b * 0.11




	var g: = WOOD_GREY * clampf((h - 0.35) * 1.55, 0.0, 1.0)
	var warm: = (h - 0.5) * 0.14
	return Color(
		clampf((base.r * tone) * (1.0 - g) + lum * g * (1.0 + warm), 0.0, 1.0), 
		clampf((base.g * tone) * (1.0 - g) + lum * g, 0.0, 1.0), 
		clampf((base.b * tone) * (1.0 - g) + lum * g * (1.0 - warm), 0.0, 1.0))








func _hash01(a: int, b: int, c: int) -> float:
	var h: int = a * 73856093 ^ b * 19349663 ^ c * 83492791
	h = (h ^ (h >> 13)) * 1274126177
	return float(absi(h) % 65536) / 65536.0




func _axis_size(out: Vector3, _along: Vector3, t: float, h: float, l: float) -> Vector3:
	return Vector3(t, h, l) if absf(out.x) > 0.5 else Vector3(l, h, t)




















func _build_slots(c: Vector2i, w: Vector3) -> void :
	var open: Array = []
	for di in 4:
		if cells.has(c + DIRS[di]):
			open.append(di)

	for di in 4:
		var d: = DIRS[di]
		if cells.has(c + d):
			continue
		var out: = Vector3(float(d.x), 0.0, float(d.y))
		var p: = CoverPoint.new()







		var stepped: bool = di == step_side(c)
		p.position = Vector3(w.x, - DEPTH + (STEP_H if stepped else 0.0), w.z)\
		+ out * ((CHANNEL * 0.5 - STEP_TREAD + 0.09) if stepped
			else (CHANNEL * 0.5 - 0.52))
		p.normal = - out
		p.kind = CoverPoint.Kind.TRENCH
		p.lean_axis = Vector3.ZERO
		p.half_width = CELL * 0.5
		var r: = _ridge(w.z if absf(out.x) > 0.5 else w.x, di)
		var cap: = mount_cap_top(di)













		if stepped:
			p.brace_at = Vector3(w.x, cap, w.z)\
			+ out * (CHANNEL * 0.5 - REVET_CAP_INSET - 0.04)
		else:
			p.brace_at = Vector3(w.x, r.berm, w.z)\
			+ out * (CHANNEL * 0.5 + r.wander)






		p.mount_at = Vector3(w.x, cap, w.z)\
		+ out * (CHANNEL * 0.5 - REVET_CAP_INSET)




		p.mount_height = cap - p.brace_at.y\
		+ CoverPoint.MOUNT_BORE_ABOVE_SUPPORT










		p.mass_lip = Vector3(w.x, maxf(r.berm, cap - REVET_CAP_H), w.z)\
		+ out * (CHANNEL * 0.5 + r.wander)
		p.mass_crown = Vector3(w.x, r.crest, w.z)\
		+ out * (CELL * 0.5 + 0.18 + r.reach * 0.1)



		p.mass_depth = CELL * 0.5 + r.reach - (CHANNEL * 0.5 + r.wander)
		slots.append(p)



	if open.size() >= 2 and not _straight(open):
		for di in open:
			var d: = DIRS[di]
			var out: = Vector3(float(d.x), 0.0, float(d.y))
			var side: = Vector3(float( - d.y), 0.0, float(d.x))
			for s: float in [-1.0, 1.0]:
				var back: = c - d
				if not cells.has(back):
					continue
				var p: = CoverPoint.new()
				p.position = Vector3(w.x, - DEPTH, w.z) - out * (CELL * 0.5)\
				+ side * (s * 0.3)
				p.normal = - out
				p.kind = CoverPoint.Kind.HIGH
				p.lean_axis = side * - s
				p.half_width = CHANNEL * 0.5
				slots.append(p)


func _straight(open: Array) -> bool:
	if open.size() != 2:
		return false
	return DIRS[open[0]] == - DIRS[open[1]]




func _commit(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		shapes: Array) -> void :
	for ch in _body.get_children():
		ch.queue_free()

	if v.is_empty():
		_mesh.mesh = null





		_flush_traps()
		return

	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh.mesh = am

	for s in shapes:
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = s.s
		cs.shape = bs
		cs.position = s.c
		if s.has("b"):
			cs.basis = s.b
		_body.add_child(cs)
	_index_solids(shapes)
	_flush_traps()












func _index_solids(shapes: Array) -> void :
	_solid_boxes.clear()
	_solid_cells.clear()
	var gt: = _body.global_transform if _body.is_inside_tree()\
	else Transform3D.IDENTITY
	for s in shapes:
		var half: Vector3 = s.s * 0.5
		var b: Basis = s.b if s.has("b") else Basis.IDENTITY

		var e: = Vector3(
			absf(b.x.x) * half.x + absf(b.y.x) * half.y + absf(b.z.x) * half.z, 
			absf(b.x.y) * half.x + absf(b.y.y) * half.y + absf(b.z.y) * half.z, 
			absf(b.x.z) * half.x + absf(b.y.z) * half.y + absf(b.z.z) * half.z)
		var c: Vector3 = gt * (s.c as Vector3)
		var a: = AABB(c - e, e * 2.0)
		var i: = _solid_boxes.size()
		_solid_boxes.append(a)
		for cx in range(int(floor((c.x - e.x) / SOLID_CELL)), 
				int(floor((c.x + e.x) / SOLID_CELL)) + 1):
			for cz in range(int(floor((c.z - e.z) / SOLID_CELL)), 
					int(floor((c.z + e.z) / SOLID_CELL)) + 1):
				var k: = Vector2i(cx, cz)
				if not _solid_cells.has(k):
					_solid_cells[k] = PackedInt32Array()
				_solid_cells[k].append(i)










func solids_near(at: Vector3, radius: float) -> Array:
	var out: Array = []
	if _solid_boxes.is_empty():
		return out
	var seen: = {}
	for cx in range(int(floor((at.x - radius) / SOLID_CELL)), 
			int(floor((at.x + radius) / SOLID_CELL)) + 1):
		for cz in range(int(floor((at.z - radius) / SOLID_CELL)), 
				int(floor((at.z + radius) / SOLID_CELL)) + 1):
			for i in _solid_cells.get(Vector2i(cx, cz), 
					PackedInt32Array()) as PackedInt32Array:
				if seen.has(i):
					continue
				seen[i] = true
				var a: AABB = _solid_boxes[i]
				if a.grow(radius).has_point(at):
					out.append(a)
	return out










func walkable_rects() -> Array:
	var out: Array = []
	for c: Vector2i in cells:
		var w: = centre_of(c)
		var lo: = Vector2( - CHANNEL * 0.5, - CHANNEL * 0.5)
		var hi: = Vector2(CHANNEL * 0.5, CHANNEL * 0.5)
		for di in 4:
			if not cells.has(c + DIRS[di]):
				continue
			var d: = DIRS[di]
			if d.x > 0: hi.x = CELL * 0.5
			elif d.x < 0: lo.x = - CELL * 0.5
			elif d.y > 0: hi.y = CELL * 0.5
			else: lo.y = - CELL * 0.5
		out.append(Rect2(w.x + lo.x, w.z + lo.y, hi.x - lo.x, hi.y - lo.y))





	for r: Rect2 in carves:


		if not FobHouse.all.is_empty() and FobHouse.lidded(r):
			continue
		out.append(r)
	return out


















func deck_rects() -> Array:






	var keys: Array = []
	if deck_cache_on:
		keys = cells.keys()
		if _dr_ok and _dr_gn == gn and _dr_origin == origin and _dr_half == half\
		and keys == _dr_keys and carves == _dr_carves and holes == _dr_holes:
			deck_cache_hits += 1
			return _dr_out.duplicate()
	var n: = gn
	var cut: = PackedByteArray()
	cut.resize(n * n)
	cut.fill(0)
	for c: Vector2i in cells:
		if c.x >= 0 and c.x < n and c.y >= 0 and c.y < n:
			cut[c.y * n + c.x] = 1
	var out: Array = []
	for j in n:
		var row: = j * n
		for i in n:
			if cut[row + i] != 0:
				continue

			var w: = 1
			while i + w < n and cut[row + i + w] == 0:
				w += 1

			var h: = 1
			while j + h < n:
				var ok: = true
				var r2: = (j + h) * n + i
				for k in w:
					if cut[r2 + k] != 0:
						ok = false
						break
				if not ok:
					break
				h += 1
			for dj in h:
				var r3: = (j + dj) * n + i
				for di in w:
					cut[r3 + di] = 1
			var x0: = maxf(origin + float(i) * CELL, - half)
			var z0: = maxf(origin + float(j) * CELL, - half)
			var x1: = minf(origin + float(i + w) * CELL, half)
			var z1: = minf(origin + float(j + h) * CELL, half)
			if x1 - x0 > 0.01 and z1 - z0 > 0.01:
				out.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	var made: Array = _minus_carves(out)
	if deck_cache_on:
		_dr_keys = keys
		_dr_carves = carves.duplicate()
		_dr_holes = holes.duplicate()
		_dr_gn = gn
		_dr_origin = origin
		_dr_half = half
		_dr_out = made.duplicate()
		_dr_ok = true
		deck_cache_misses += 1
	return made




static var deck_cache_on: bool = not SpeedSwitch.old("deckrects")

var _dr_ok: = false
var _dr_keys: Array = []
var _dr_carves: Array[Rect2] = []
var _dr_holes: Array[Rect2] = []
var _dr_gn: = 0
var _dr_origin: = 0.0
var _dr_half: = 0.0
var _dr_out: Array = []

static var deck_cache_hits: = 0
static var deck_cache_misses: = 0



func deck_rects_ref() -> Array:
	var cut: = {}
	for c: Vector2i in cells:
		cut[c] = true

	var used: = {}
	var out: Array = []
	for j in gn:
		for i in gn:
			var c: = Vector2i(i, j)
			if cut.has(c) or used.has(c):
				continue

			var w: = 1
			while i + w < gn and not cut.has(Vector2i(i + w, j))\
			and not used.has(Vector2i(i + w, j)):
				w += 1

			var h: = 1
			while j + h < gn:
				var ok: = true
				for k in w:
					var q: = Vector2i(i + k, j + h)
					if cut.has(q) or used.has(q):
						ok = false
						break
				if not ok:
					break
				h += 1
			for dj in h:
				for di in w:
					used[Vector2i(i + di, j + dj)] = true
			var x0: = maxf(origin + float(i) * CELL, - half)
			var z0: = maxf(origin + float(j) * CELL, - half)
			var x1: = minf(origin + float(i + w) * CELL, half)
			var z1: = minf(origin + float(j + h) * CELL, half)
			if x1 - x0 > 0.01 and z1 - z0 > 0.01:
				out.append(Rect2(x0, z0, x1 - x0, z1 - z0))
	return _minus_carves(out)











func _minus_carves(rects: Array) -> Array:
	var cuts: Array[Rect2] = []
	cuts.append_array(carves)
	cuts.append_array(holes)
	if cuts.is_empty():
		return rects
	for cut: Rect2 in cuts:
		var next: Array = []
		for r: Rect2 in rects:
			if not r.intersects(cut):
				next.append(r)
				continue
			var x0: = maxf(r.position.x, cut.position.x)
			var x1: = minf(r.end.x, cut.end.x)
			var z0: = maxf(r.position.y, cut.position.y)
			var z1: = minf(r.end.y, cut.end.y)

			if z0 - r.position.y > 0.01:
				next.append(Rect2(r.position.x, r.position.y, r.size.x, 
					z0 - r.position.y))
			if r.end.y - z1 > 0.01:
				next.append(Rect2(r.position.x, z1, r.size.x, r.end.y - z1))
			if x0 - r.position.x > 0.01:
				next.append(Rect2(r.position.x, z0, x0 - r.position.x, z1 - z0))
			if r.end.x - x1 > 0.01:
				next.append(Rect2(x1, z0, r.end.x - x1, z1 - z0))
		rects = next
	return rects



func on_carve(p: Vector3) -> bool:
	for r: Rect2 in carves:
		if r.has_point(Vector2(p.x, p.z)):
			return true
	return false





func _carve_near(w: Vector3, pad: float) -> bool:
	for r: Rect2 in carves:
		if r.grow(pad).has_point(Vector2(w.x, w.z)):
			return true
	return false





















func _push_quad(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, a: Vector3, b: Vector3, c: Vector3, d: Vector3, 
		col: Color, want: Vector3, kind: = KIND_BARE) -> void :
	var fn: = (b - a).cross(d - a)
	if fn.length_squared() < 1e-12:
		return
	fn = fn.normalized()
	var flip: = fn.dot(want) < 0.0
	if flip:
		fn = - fn


	var shade: = 0.78 + 0.22 * clampf(fn.dot(Vector3(0.35, 0.86, 0.36)), 0.0, 1.0)
	var fc: = Color(col.r * shade, col.g * shade, col.b * shade, kind)
	var order: Array = [d, b, c, d, a, b] if flip else [a, c, b, a, d, c]
	for p: Vector3 in order:
		v.append(p)
		n.append(fn)
		cl.append(fc)




func _push_cap(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, pts: Array, col: Color, want: Vector3, 
		kind: = KIND_BARE) -> void :
	for i in range(1, pts.size() - 1):
		var a: Vector3 = pts[0]
		var b: Vector3 = pts[i]
		var c: Vector3 = pts[i + 1]
		var fn: = (b - a).cross(c - a)
		if fn.length_squared() < 1e-12:
			continue
		fn = fn.normalized()
		var flip: = fn.dot(want) < 0.0
		if flip:
			fn = - fn
		var shade: = 0.78 + 0.22 * clampf(fn.dot(Vector3(0.35, 0.86, 0.36)), 0.0, 1.0)
		var fc: = Color(col.r * shade, col.g * shade, col.b * shade, kind)
		for p: Vector3 in ([c, a, b] if flip else [a, c, b]):
			v.append(p)
			n.append(fn)
			cl.append(fc)


func _push_box(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		centre: Vector3, size: Vector3, col: Color, basis: = Basis.IDENTITY, 
		kind: = KIND_BARE) -> void :
	var h: = size * 0.5
	const FACES: = [
		[Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], 
		[Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], 
		[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], 
		[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)], 
		[Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], 
		[Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0)], 
	]
	for f in FACES:
		var fn: Vector3 = f[0]
		var fu: Vector3 = f[1]
		var fv: Vector3 = f[2]
		var o: = fn * (fn.abs() * h)
		var a: = o - fu * (fu.abs() * h) - fv * (fv.abs() * h)
		var b: = o + fu * (fu.abs() * h) - fv * (fv.abs() * h)
		var d: = o + fu * (fu.abs() * h) + fv * (fv.abs() * h)
		var e: = o - fu * (fu.abs() * h) + fv * (fv.abs() * h)
		var wn: = (basis * fn).normalized()


		var shade: = 0.78 + 0.22 * clampf(wn.dot(Vector3(0.35, 0.86, 0.36)), 0.0, 1.0)
		var fc: = Color(col.r * shade, col.g * shade, col.b * shade, kind)
		for p: Vector3 in [a, b, d, a, d, e]:
			v.append(centre + basis * p)
			n.append(wn)
			cl.append(fc)




















class WallContact extends RefCounted:

	var point: = Vector3.ZERO

	var normal: = Vector3.ZERO

	var along: = Vector3.ZERO

	var gap: = INF


var wall_contact: = WallContact.new()





const WALL_LOOK: = 1.2




const BOARD_FACE: = 0.14 - 0.015



const UPRIGHT_FACE: = 0.26 + 0.075 + 0.014
const UPRIGHT_HALF: = 0.08 + 0.015


const UPRIGHT_EASE: = 0.12


const BANK_FAR: = BANK_REACH * (1.0 + BANK_VARY * 0.5) + 0.9
















func wall_beside(p: Vector3, facing: Vector3, side: int, reach: = WALL_LOOK) -> bool:
	var wc: = wall_contact
	wc.gap = INF
	if runs != null:

		return runs.wall_side(p, facing, side, reach, wc)
	var c: = cell_of(p)
	if not cells.has(c):


		return runs != null and runs.wall_side(p, facing, side, reach, wc)
	var fl: = sqrt(facing.x * facing.x + facing.z * facing.z)
	if fl < 0.001:
		return false

	var sx: = facing.z / fl
	var sz: = - facing.x / fl
	if side != 0:
		sx = - sx
		sz = - sz
	var best: = -1
	var best_dot: = 0.35
	for di in 4:
		var d: Vector2i = DIRS[di]
		if cells.has(c + d):
			continue
		var dot: = float(d.x) * sx + float(d.y) * sz
		if dot > best_dot:
			best_dot = dot
			best = di
	if best < 0:
		return false
	var dd: Vector2i = DIRS[best]
	var ox: = float(dd.x)
	var oz: = float(dd.y)
	var w: = centre_of(c)
	var rx: = p.x - w.x
	var rz: = p.z - w.z





	for dj in 4:
		var e: Vector2i = DIRS[dj]
		if dj != best and not cells.has(c + e)\
		and rx * float(e.x) + rz * float(e.y) > CHANNEL * 0.5 - UPRIGHT_FACE:
			return false

	var across: = rx * ox + rz * oz
	var u: = rz * ox - rx * oz
	var proud: = 0.0
	for i in 3:
		var h: = _hash01(c.x * 907 + i, c.y * 233, best + 2)
		var at: = lerpf( - CELL * 0.34, CELL * 0.34, float(i) * 0.5) + (h - 0.5) * 0.18
		var e: = clampf((absf(u - at) - UPRIGHT_HALF) / UPRIGHT_EASE, 0.0, 1.0)
		proud = maxf(proud, 
			(UPRIGHT_FACE - BOARD_FACE) * (1.0 - e * e * (3.0 - 2.0 * e)))
	var surf: = CHANNEL * 0.5 - BOARD_FACE - proud
	if p.y > mount_cap_top(best) - REVET_CAP_H - 0.02:
		surf = minf(surf, CHANNEL * 0.5 - REVET_CAP_INSET - REVET_CAP_T * 0.5)
	var gap: = surf - across
	if gap > reach:
		return false
	wc.gap = maxf(gap, 0.0)
	wc.normal = Vector3( - ox, 0.0, - oz)
	wc.along = Vector3( - oz, 0.0, ox)
	wc.point = Vector3(p.x + ox * gap, p.y, p.z + oz * gap)
	return true














func lip_grip_height(_at: Vector3, out: Vector3) -> float:
	if absf(out.x) >= absf(out.z):
		return mount_cap_top(0 if out.x > 0.0 else 1)
	return mount_cap_top(2 if out.z > 0.0 else 3)














func drawn_ground_y(p: Vector3) -> float:

	if runs != null and runs.near(p, TrenchRuns.BAND - 0.2):
		return runs.bank_y(p)
	if cells.is_empty():
		return 0.0


	if field != null and field.distance_at(p) > BANK_FAR:
		return 0.0
	var c: = cell_of(p)
	if cells.has(c):
		var w: = centre_of(c)
		var y: = - DEPTH
		for di in 4:
			if not cells.has(c + DIRS[di]):
				y = maxf(y, _bank_y(c, di, p, w))
		return y
	var top: = 0.0
	for di in 4:
		var d: Vector2i = c - DIRS[di]
		if cells.has(d):
			top = maxf(top, _bank_y(d, di, p, centre_of(d)))
	return top





func _bank_y(c: Vector2i, di: int, p: Vector3, w: Vector3) -> float:
	var d: Vector2i = DIRS[di]
	var ox: = float(d.x)
	var oz: = float(d.y)
	var rx: = p.x - w.x
	var rz: = p.z - w.z
	var x: = rx * ox + rz * oz - CELL * 0.5
	var u: = rz * ox - rx * oz
	var s: = clampf((u + CELL * 0.5) / BANK_STATION, 0.0, float(BANK_SEGS))
	var k: = mini(int(floor(s)), BANK_SEGS - 1)
	var side: = Vector2i( - d.y, d.x)
	var lo_cap: = not _has_wall(c - side, di)
	var hi_cap: = not _has_wall(c + side, di)
	var y0: = _profile_y(_ridge4(_station_run(w, ox, oz, k), di), x, 
		_taper(k, lo_cap, hi_cap))
	var y1: = _profile_y(_ridge4(_station_run(w, ox, oz, k + 1), di), x, 
		_taper(k + 1, lo_cap, hi_cap))
	return lerpf(y0, y1, s - float(k))




func _station_run(w: Vector3, ox: float, oz: float, k: int) -> float:
	var q: = Vector3(w.x, 0.0, w.z) + Vector3( - oz, 0.0, ox)\
	* ( - CELL * 0.5 + BANK_STATION * float(k))
	return q.z if absf(ox) > 0.5 else q.x



func _ridge4(run: float, di: int) -> Vector4:
	var idx: = int(round(run / BANK_STATION))
	var slow: = _hash01(int(floor(float(idx) / 3.0)), di * 7717, 31)
	var fast: = _hash01(idx, di * 131, 37)
	var mix: = slow * 0.65 + fast * 0.35
	return Vector4(PARAPET_H * (1.0 - PARAPET_VARY * 0.5 + PARAPET_VARY * mix), 
		BANK_REACH * (1.0 - BANK_VARY * 0.5 + BANK_VARY * fast), 
		_hash01(idx * 31, di * 977, 41) * FACE_WANDER, 
		0.035 + slow * 0.045)



func _taper(k: int, lo_cap: bool, hi_cap: bool) -> float:
	if lo_cap and k <= 1:
		return 1.0 if k == 0 else 0.5
	if hi_cap and k >= BANK_SEGS - 1:
		return 1.0 if k == BANK_SEGS else 0.5
	return 0.0




func _profile_y(r: Vector4, x: float, f: float) -> float:
	var inner: = CHANNEL * 0.5 + r.z - CELL * 0.5
	if x < inner:
		return - DEPTH
	var x2: = 0.05
	var y2: = r.w + 0.02
	var x3: = 0.18 + r.y * 0.1
	var y3: = r.x
	var x4: = r.y * 0.62
	var y4: = r.x * 0.42
	var x5: = r.y
	var y5: = - BANK_SINK
	if f > 0.0:
		x3 = lerpf(x2 + 0.16, x3, 1.0 - f)
		y3 = lerpf(y2 + 0.1, y3, 1.0 - f)
		x4 = lerpf(x2 + 0.34, x4, 1.0 - f)
		y4 = lerpf(y2 + 0.03, y4, 1.0 - f)
		x5 = lerpf(x2 + 0.52, x5, 1.0 - f)
		y5 = lerpf(y2 - BANK_SINK, y5, 1.0 - f)
	if x <= x2:
		return lerpf(r.w, y2, (x - inner) / maxf(x2 - inner, 0.001))
	if x <= x3:
		return lerpf(y2, y3, (x - x2) / maxf(x3 - x2, 0.001))
	if x <= x4:
		return lerpf(y3, y4, (x - x3) / maxf(x4 - x3, 0.001))
	if x <= x5:
		return lerpf(y4, y5, (x - x4) / maxf(x5 - x4, 0.001))
	return - BANK_SINK











var bunkers: Array = []


var bunker_slots: Array[CoverPoint] = []


var _run_slots: = {}




func add_bunker(b: Object) -> void :
	if b == null or bunkers.has(b):
		return
	bunkers.append(b)
	if runs != null:
		runs.mark_roof(b)
	refresh_bunker_slots()



func drop_bunker(b: Object) -> void :
	if not bunkers.has(b):
		return
	bunkers.erase(b)
	if runs != null:
		runs.roof_off(b)
	refresh_bunker_slots()







func refresh_bunker_slots() -> void :
	var keep: Array[CoverPoint] = []
	var was_b: = {}
	for cp: CoverPoint in bunker_slots:
		was_b[cp] = true
	for cp: CoverPoint in slots:
		if _run_slots.has(cp) or was_b.has(cp):
			continue
		keep.append(cp)
	slots = keep
	_run_slots.clear()
	if runs != null:
		for cp: CoverPoint in runs.make_slots():
			_run_slots[cp] = true
			if not _under_bunker(cp.position) and parapet_at(cp.position) == null:
				slots.append(cp)
	bunker_slots.clear()
	for b in bunkers:
		if is_instance_valid(b):
			bunker_slots.append_array(b.embrasures())

	for p in parapets:
		if is_instance_valid(p):
			bunker_slots.append_array(p.loopholes())
	slots.append_array(bunker_slots)



func _under_bunker(p: Vector3) -> bool:
	for b in bunkers:
		if is_instance_valid(b) and b.covers_post(p):
			return true
	return false








var parapets: Array = []

var _parapet_works: = {}





func plan_sandbags(at: Vector3, team: int) -> bool:
	return stake_sandbags(at, team) != NONE




func stake_sandbags(at: Vector3, team: int) -> Vector2i:
	if not PARAPET_SCRIPT.enabled:
		return NONE
	var f: Dictionary = PARAPET_SCRIPT.fit(game, at)
	if not bool(f.ok):
		return NONE
	var posts: Array = f.posts
	var mid: Vector3 = posts[posts.size() / 2][0]
	var c: = cell_of(mid)
	if works.has(c) or _parapet_works.has(c):
		return NONE
	var stand: Array = PARAPET_SCRIPT.stands(f)
	var nn: Vector3 = posts[posts.size() / 2][1]
	var out: = - Vector3(nn.x, 0.0, nn.z).normalized()
	var lip: = Vector3(mid.x, mid.y + DEPTH, mid.z) + out * PARAPET_SCRIPT.POST_OFF
	if not plan_job(c, JOB_SANDBAG, team, {"posts": PARAPET_SCRIPT.pack(f), 
			"stand": stand.slice(0, 3), "stand_at": lip}, true):
		return NONE
	return c




func _parapet_for(c: Vector2i) -> Node:
	var p = _parapet_works.get(c)
	if p != null and is_instance_valid(p):
		return p
	if not works.has(c):
		return null
	p = _make_parapet(c, works[c].get("meta", {}), int(works[c].get("team", 0)))
	if p != null:
		_parapet_works[c] = p
	return p


func _make_parapet(c: Vector2i, meta: Dictionary, team: int) -> Node:
	if game == null:
		return null
	var f: Dictionary = PARAPET_SCRIPT.unpack(meta.get("posts", PackedVector3Array()))
	if not bool(f.ok):
		return null
	var p = PARAPET_SCRIPT.new()
	p.site_cell = c
	game.add_child(p)
	p.setup(game, team, f)
	return p



func parapet_progress(c: Vector2i, f: float) -> void :
	var p: = _parapet_for(c)
	if p != null:
		p.set_progress(f)





func _raise_parapet(c: Vector2i, meta: Dictionary) -> void :
	var p = _parapet_works.get(c)
	_parapet_works.erase(c)
	if p == null or not is_instance_valid(p):
		p = _make_parapet(c, meta, int(meta.get("team", 0)))
	if p != null:
		p.raise()


func _drop_parapet_work(c: Vector2i) -> void :
	var p = _parapet_works.get(c)
	_parapet_works.erase(c)
	if p != null and is_instance_valid(p):
		p.release()
		p.queue_free()



func add_parapet(p: Node) -> void :
	if p == null or parapets.has(p):
		return
	parapets.append(p)
	if runs != null:
		runs.mark_roof(p)
	refresh_bunker_slots()


func drop_parapet(p: Node) -> void :
	if not parapets.has(p):
		return
	parapets.erase(p)
	if runs != null:
		runs.roof_off(p)
	refresh_bunker_slots()



func parapet_at(pos: Vector3) -> Node:
	for p in parapets:
		if is_instance_valid(p) and p.covers_post(pos):
			return p
	for c in _parapet_works:
		var q = _parapet_works[c]
		if is_instance_valid(q) and q.covers_post(pos):
			return q
	return null





static var nest_bags_on: = not UserArgs.args.has("--oldnestbags")


func parapet_near(p: Vector3, r: float) -> Node:
	if not nest_bags_on:
		return null
	for q in parapets:
		if is_instance_valid(q) and q.near_bags(p, r):
			return q
	for c in _parapet_works:
		var q2 = _parapet_works[c]
		if is_instance_valid(q2) and q2.near_bags(p, r):
			return q2
	return null




func gun_near(p: Vector3, r: float) -> bool:
	if not nest_bags_on or game == null:
		return false
	for n in game.get("nests"):
		if is_instance_valid(n) and Vector2(n.global_position.x - p.x, n.global_position.z - p.z).length() < r:
			return true
	for k in works:
		var meta: Dictionary = works[k].get("meta", {})
		if String(meta.get("job", "")) != JOB_HMG:
			continue
		var wp: Vector3 = meta.get("at", centre_of(k))
		if Vector2(wp.x - p.x, wp.z - p.z).length() < r:
			return true
	return false










static var parapets_go: bool = not UserArgs.args.has("--oldparapetkeep")

static var parapets_gone: = 0


func _exit_tree() -> void :
	if not parapets_go:
		return
	var mine: Array = parapets.duplicate()
	mine.append_array(_parapet_works.values())
	parapets.clear()
	_parapet_works.clear()
	for p in mine:
		if p != null and is_instance_valid(p) and not p.is_queued_for_deletion():
			p.queue_free()
			parapets_gone += 1



func clear_parapets() -> void :
	for p in parapets.duplicate():
		if is_instance_valid(p):
			p.release()
			p.queue_free()
	parapets.clear()
	for c in _parapet_works.keys():
		_drop_parapet_work(c)




func bunker_over(feet: Vector3) -> Object:
	for b in bunkers:
		if is_instance_valid(b) and b.roofed(feet):
			return b
	return null
