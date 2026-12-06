class_name TunnelNet
extends Node3D










































































const FLOOR: = -3.6
const WALL_H: = 2.2


const CUT_H: = 0.85
const CELL: = TrenchNet.CELL
const CHANNEL: = TrenchNet.CHANNEL
const WALL: = TrenchNet.WALL


const BELOW_Y: = -1.7


const LAYER: = 1 << 18

const KEY_X: = 2000000




const FIX_X: = 3000000

const LAMP_EVERY: = 2


















const DIG_SLOWER: = 0.02
const DIG_SLOWER_1112: = 0.45
const DIG_SLOWER_OLD: = 1.3
static var dig_fast: = not UserArgs.args.has("--oldtunneldig")
static var dig_pace_new: = not UserArgs.args.has("--olddigpace")

const DIG_CREW: = 3
const DIG_CALL: = 26.0


const COL_EARTH: = Color(0.31, 0.25, 0.18)
const COL_FLOOR: = Color(0.27, 0.22, 0.16)
const COL_TIMBER: = Color(0.44, 0.34, 0.21)


const KIND_EARTH_CUT: = 0.04

const LAMP_COL: = Color(1.0, 0.8, 0.55)

const DOUSED: = preload("res://scripts/fx/doused_light.gd")
const LAMP_ENERGY: = 3.2
const LAMP_RANGE: = 7.2


const TICK: = 0.25

static var enabled: = not UserArgs.args.has("--notunnels")



static var wall: = not UserArgs.args.has("--nostoreywall")
static var _hole_mat: StandardMaterial3D = null



var game: Node = null
var trench: TrenchNet = null

var cells: = {}
var entrances: Array[TunnelEntrance] = []


var fixtures: = {}

var tmap: TunnelMap = null
var cover: CoverSystem = null

var view_below: = false


var fog: TunnelFog = null

var dig: DigParty = null

var _mat: ShaderMaterial = null
var _mat_above: ShaderMaterial = null
var _cells_node: Node3D = null
var _lamps: Node3D = null
var _body: StaticBody3D = null
var _plate: MeshInstance3D = null
var _foot: MeshInstance3D = null


var _dust: GPUParticles3D = null
var _plan: MeshInstance3D = null
var _plan_hash: = 0
var _tick_t: = 0.0
var _lamp_lights: Array[OmniLight3D] = []
var _lamp_seed: PackedFloat32Array = PackedFloat32Array()

var _cell_mesh: = {}
var _cell_shapes: = {}
var _lamp_at: = {}



var _rubble: = {}

var collapsed: = 0
var blown: = 0



var _lamp_pool: Array[Node3D] = []


func setup(g: Node, tr: TrenchNet) -> void :
	game = g
	trench = tr
	tmap = TunnelMap.new()
	tmap.name = "TunnelMap"
	add_child(tmap)
	tmap.setup(self, g.map if g != null else null)
	cover = CoverSystem.new()
	cover.name = "TunnelCover"
	add_child(cover)
	fog = TunnelFog.new()
	fog.setup(g, self)
	dig = DigParty.new()
	dig.setup(g, self, tr)
	_cells_node = Node3D.new()
	_cells_node.name = "Cells"
	add_child(_cells_node)
	_lamps = Node3D.new()
	_lamps.name = "Lamps"
	add_child(_lamps)
	_body = StaticBody3D.new()
	_body.name = "TunnelBody"
	_body.collision_layer = Soldier.LAYER_WORLD
	_body.collision_mask = 0
	add_child(_body)
	if trench != null and not trench.work_finished.is_connected(_on_work_finished):
		trench.work_finished.connect(_on_work_finished)
	_make_plate()
	_make_dust()
	set_process(true)




static func key_of(c: Vector2i) -> Vector2i:
	return Vector2i(KEY_X + c.x, c.y)


static func is_key(k: Vector2i) -> bool:
	return k.x >= KEY_X


static func cell_of_key(k: Vector2i) -> Vector2i:
	if k.x >= FIX_X:
		return Vector2i(k.x - FIX_X, k.y)
	return Vector2i(k.x - KEY_X, k.y)


static func fixture_key(c: Vector2i) -> Vector2i:
	return Vector2i(FIX_X + c.x, c.y)


static func is_fixture(k: Vector2i) -> bool:
	return k.x >= FIX_X



func centre_of(c: Vector2i) -> Vector3:
	var o: float = trench.origin if trench != null else -21.0
	return Vector3(o + (float(c.x) + 0.5) * CELL, FLOOR, o + (float(c.y) + 0.5) * CELL)


func centre_of_key(k: Vector2i) -> Vector3:
	return centre_of(cell_of_key(k))


func cell_of(p: Vector3) -> Vector2i:
	return trench.cell_of(p) if trench != null else TrenchNet.NONE


func has(c: Vector2i) -> bool:
	return cells.has(c)


func staked(c: Vector2i) -> bool:
	return trench != null and trench.works.has(key_of(c))




func below(p: Vector3) -> bool:
	return p.y < BELOW_Y and ( not river_cut_on or cells.has(cell_of(p)) or not in_cut(p))



static func under_deck(p: Vector3) -> bool:
	return p.y < BELOW_Y and not in_cut(p)

















static var river_cut_on: bool = not UserArgs.args.has("--oldriverbelow")
const CUT_RUN: = WaterNet.BANK_RUN
static var _river: WaterNet = null




static func set_river(w: WaterNet) -> void :
	_river = w
	in_cut(Vector3(0.0, BELOW_Y - 1.0, 0.0))
	under_deck(Vector3(0.0, BELOW_Y - 1.0, 0.0))
	same_storey(Vector3(0.0, BELOW_Y - 1.0, 0.0), Vector3.ZERO)





const CUT_FLOOR: = WaterNet.WATER_Y - WaterNet.WADE_DEPTH - 0.3


static func in_cut(p: Vector3) -> bool:
	if not river_cut_on or p.y < CUT_FLOOR or _river == null or not is_instance_valid(_river):
		return false
	var e: float = _river.edge_at(Vector2(p.x, p.z))
	return e < CUT_RUN
















static func same_storey(a: Vector3, b: Vector3) -> bool:

	return not wall or (a.y < BELOW_Y and not in_cut(a)) == (b.y < BELOW_Y and not in_cut(b))





static func reaches(at: Vector3, s: Soldier) -> bool:
	return not wall or s.below == (at.y < BELOW_Y and not in_cut(at))









static func storey_below(from: Soldier, at: Vector3) -> bool:
	if from != null and is_instance_valid(from):
		return from.below
	return at.y < BELOW_Y and not in_cut(at)



static func apart(a_below: bool, b_below: bool) -> bool:
	return wall and a_below != b_below





















static var fx_layer_pin: = -1


static func fx_layer(at: Vector3) -> int:
	if fx_layer_pin >= 0:
		return fx_layer_pin
	if enabled and at.y < BELOW_Y and not in_cut(at):
		return LAYER




	if BlackFog.on and BlackFog.black_at(at):
		return BlackFog.LAYER
	return 1


static func relayer(n: Node, layer: int) -> void :
	Soldier._apply_layer(n, layer)






static func relight(l: Light3D, layer: int) -> void :
	var mask: int = LAYER if layer == LAYER else (1048575 & ~ LAYER)
	if l.light_cull_mask == mask and l.layers == layer:
		return
	var shown: = l.visible
	l.visible = false
	l.layers = layer
	l.light_cull_mask = mask
	l.visible = shown



func team_of(c: Vector2i) -> int:
	var e = cells.get(c)
	return int(e.team) if e != null else -1









func can_plan(c: Vector2i, team: int, pending: Dictionary = {}) -> bool:
	if not can_hold(c):
		return false
	return _joins(c, team, pending)




func can_hold(c: Vector2i) -> bool:
	if trench == null or not trench.in_bounds(c) or cells.has(c) or staked(c):
		return false
	var w: = centre_of(c)
	if absf(w.x) > trench.half - CELL or absf(w.z) > trench.half - CELL:
		return false
	var q: = Vector2(w.x, w.z)
	for h: Rect2 in trench.holes:
		if h.grow(CELL * 0.5).has_point(q):
			return false
	return true


func _joins(c: Vector2i, team: int, pending: Dictionary = {}) -> bool:
	for d: Vector2i in TrenchNet.DIRS:
		var n: = c + d
		if pending.has(n):
			return true
		if cells.has(n) and int(cells[n].team) == team:
			return true
		if trench.works.has(key_of(n)) and int(trench.works[key_of(n)].team) == team:
			return true
		for e: TunnelEntrance in entrances:
			if is_instance_valid(e) and e.team == team and e.cell == n:
				return true
	return false



func plan_cell(c: Vector2i, team: int) -> bool:
	if not enabled or not can_plan(c, team):
		return false
	return trench.plan_keyed(key_of(c), team, {"tunnel": true, "team": team, 
		"crew": dig_crew(), "call": DIG_CALL, "speed": dig_speed()})



static func dig_crew() -> int:
	return DigParty.SIZE if DigParty.on else DIG_CREW




static func dig_speed() -> float:
	if not dig_fast:
		return 1.0 / DIG_SLOWER_OLD
	return 1.0 / (DIG_SLOWER if dig_pace_new else DIG_SLOWER_1112)


static func shaft_speed() -> float:
	if not dig_fast:
		return TrenchNet.DIG_TIME / TunnelEntrance.BUILD_WORK_OLD
	return TrenchNet.DIG_TIME / (TunnelEntrance.BUILD_WORK if dig_pace_new else TunnelEntrance.BUILD_WORK_1112)




func erase_at(c: Vector2i) -> bool:
	if not staked(c):
		return false
	trench.unplan(key_of(c))
	return true




func diggable(k: Vector2i) -> bool:
	var c: = cell_of_key(k)

	if is_fixture(k):
		return cells.has(c)
	for d: Vector2i in TrenchNet.DIRS:
		if cells.has(c + d):
			return true
	return false





func fixture_anchor(c: Vector2i) -> Dictionary:
	var w: = centre_of(c)
	var dir: = Vector3(1.0, 0.0, 0.0)
	for d: Vector2i in TrenchNet.DIRS:
		if not cells.has(c + d):
			dir = Vector3(float(d.x), 0.0, float(d.y))
			break
	return {"at": w + dir * (CHANNEL * 0.5 - 0.42), "dir": dir}



func _face_from(c: Vector2i, from: Vector3) -> Vector2i:
	var best: = TrenchNet.NONE
	var best_d: = INF
	for d: Vector2i in TrenchNet.DIRS:
		var n: = c + d
		if not cells.has(n):
			continue
		var dd: = centre_of(n).distance_squared_to(from) if from != Vector3.INF else 0.0
		if dd < best_d:
			best_d = dd
			best = n
	return best




func dig_stand(k: Vector2i, i: int, from: = Vector3.INF) -> Vector3:
	var c: = cell_of_key(k)
	if is_fixture(k):


		var an: = fixture_anchor(c)
		var dir: Vector3 = an.dir
		var across: = Vector3( - dir.z, 0.0, dir.x)
		var lanes: = [0.0, 0.75, -0.75]
		return an.at - dir * 0.95 + across * float(lanes[i % lanes.size()])
	var n: = _face_from(c, from)
	if n == TrenchNet.NONE:
		return centre_of(c)
	var nc: = centre_of(n)
	var dir: = (centre_of(c) - nc).normalized()
	var across: = Vector3( - dir.z, 0.0, dir.x)

	if i % 4 == 3:
		return nc + dir * (CELL * 0.5 - FOURTH_BACK) + across * (_fourth_side(c, n) * FOURTH_OUT)
	var lanes: = [0.0, 0.8, -0.8]
	return nc + dir * (CELL * 0.5 - 0.95) + across * float(lanes[i % lanes.size()])



func dig_focus(k: Vector2i, i: int, from: = Vector3.INF) -> Vector3:
	var c: = cell_of_key(k)
	if is_fixture(k):
		var an: = fixture_anchor(c)
		var dir: Vector3 = an.dir
		var across: = Vector3( - dir.z, 0.0, dir.x)
		var lanes: = [0.0, 0.5, -0.5]
		return an.at + across * float(lanes[i % lanes.size()])
	var n: = _face_from(c, from)
	if n == TrenchNet.NONE:
		return centre_of(c)
	var nc: = centre_of(n)
	var dir: = (centre_of(c) - nc).normalized()
	var across: = Vector3( - dir.z, 0.0, dir.x)

	if i % 4 == 3:
		return nc + dir * (CELL * 0.5 - FOURTH_BACK) + across * (_fourth_side(c, n) * (CHANNEL * 0.5 + 0.12))
	var lanes: = [0.0, 0.8, -0.8]
	return nc + dir * (CELL * 0.5 + 0.2) + across * float(lanes[i % lanes.size()])





const FOURTH_BACK: = 2.05
const FOURTH_OUT: = 0.62
func _fourth_side(c: Vector2i, n: Vector2i) -> float:
	var d: = c - n
	var ac: = Vector2i( - d.y, d.x)
	var side: = 1.0 if (c.x + c.y) % 2 == 0 else -1.0
	var open_pos: bool = cells.has(n + ac)
	var open_neg: bool = cells.has(n - ac)
	if open_pos != open_neg:
		return -1.0 if open_pos else 1.0
	return side





func _on_work_finished(k: Vector2i, meta: Dictionary) -> void :
	if is_fixture(k):


		var c: = cell_of_key(k)
		var f = fixtures.get(c)
		if f == null or not is_instance_valid(f):
			f = _make_fixture(c, int(meta.get("team", 0)), meta)
		if f != null:
			f.raise()
	elif meta.has("tunnel"):
		open(cell_of_key(k), int(meta.get("team", 0)))
	elif meta.has("shaft"):




		var team: = int(meta.get("team", 0))
		var found: TunnelEntrance = null
		for e: TunnelEntrance in entrances:
			if is_instance_valid(e) and e.cell == k:
				found = e
				break
		if found == null:
			found = _make_entrance(team, k, bool(meta.get("cellar", false)), meta.get("off", Vector3.ZERO), 
				meta.get("trench", false) == true, meta.get("toward", Vector3.FORWARD), 
				meta.get("landing", []))
		found.raise()
		open(k, found.team)


		for lc in found.landing:
			if lc is Vector2i and trench.in_bounds(lc):
				open(lc, found.team)
















func open(c: Vector2i, team: int) -> void :
	if cells.has(c):
		return
	cells[c] = {"team": team}
	if fog != null:
		fog.opened(c, team)
	_drop_rubble(c)
	var touched: Array[Vector2i] = [c]
	for d: Vector2i in TrenchNet.DIRS:
		if cells.has(c + d):
			touched.append(c + d)
	for t in touched:
		_refresh_cell(t)
	if (c.x + c.y) % LAMP_EVERY == 0 and not _lamp_at.has(c):
		_lamp(c)
	_make_cover_all()
	if _foot == null:
		_make_footprints()
	_plan_hash = -1




func finish_now(c: Vector2i, team: int) -> void :
	if trench != null and trench.works.has(key_of(c)):
		trench.unplan(key_of(c))
	open(c, team)



func finish_entrance_now(e: TunnelEntrance) -> void :
	if e == null or not is_instance_valid(e):
		return
	if trench != null and trench.works.has(e.cell):
		trench.unplan(e.cell)
	e.raise()
	open(e.cell, e.team)
	for lc in e.landing:
		if lc is Vector2i and trench != null and trench.in_bounds(lc):
			open(lc, e.team)




func clear() -> void :
	for c: Vector2i in cells.keys():
		_drop_cell_nodes(c)
	cells.clear()
	for c: Vector2i in _lamp_at.keys():
		_pool_lamp(c)
	_lamp_at.clear()
	_lamp_lights.clear()
	_lamp_seed = PackedFloat32Array()
	for e: TunnelEntrance in entrances:
		if is_instance_valid(e):
			e.queue_free()
	entrances.clear()
	HatchHole.reset()
	for c: Vector2i in fixtures.keys():
		var f = fixtures[c]
		if f != null and is_instance_valid(f):
			if f.has_method("shutdown"):
				f.shutdown()
			f.queue_free()
	fixtures.clear()
	for c: Vector2i in _rubble.keys():
		_drop_rubble(c)
	_make_cover_all()
	if _foot != null:
		_foot.queue_free()
		_foot = null
	_plan_hash = -1
	if fog != null:
		fog.reset()
	if dig != null:
		dig.reset()







func sync_entrances() -> void :
	if trench == null:
		return
	var have: = {}
	for e: TunnelEntrance in entrances:
		if is_instance_valid(e):
			have[e.cell] = e
	for k: Vector2i in trench.works:
		var w: Dictionary = trench.works[k]
		var meta: Dictionary = w.get("meta", {})
		if not meta.has("shaft") or have.has(k):
			continue
		_make_entrance(int(w.get("team", 0)), k, bool(meta.get("cellar", false)), 
			meta.get("off", Vector3.ZERO), meta.get("trench", false) == true, 
			meta.get("toward", Vector3.FORWARD), meta.get("landing", []))
	for i in range(entrances.size() - 1, -1, -1):
		var e: TunnelEntrance = entrances[i]
		if not is_instance_valid(e):
			entrances.remove_at(i)
			continue
		if not e.built and not trench.works.has(e.cell):
			e.queue_free()
			entrances.remove_at(i)
			HatchHole.changed()







func sync_fixtures() -> void :
	if trench == null:
		return
	for k: Vector2i in trench.works:
		if not is_fixture(k):
			continue
		var c: = cell_of_key(k)
		var have = fixtures.get(c)
		if have != null and is_instance_valid(have):
			continue
		var w: Dictionary = trench.works[k]
		_make_fixture(c, int(w.get("team", 0)), w.get("meta", {}))
	for c: Vector2i in fixtures.keys():
		var f = fixtures[c]
		if f == null or not is_instance_valid(f):
			fixtures.erase(c)
			continue
		if not f.built and not trench.works.has(fixture_key(c)):
			if f.has_method("shutdown"):
				f.shutdown()
			f.queue_free()
			fixtures.erase(c)



func _make_fixture(c: Vector2i, team: int, meta: Dictionary) -> Node3D:
	var f: Node3D = null
	if meta.has("dump"):
		f = TunnelDump.new()
	elif meta.has("charge"):
		f = TunnelCharge.new()
	elif meta.has("trap"):
		f = TunnelTrap.new()
		f.kind = int(meta.get("trap", 0))
	elif meta.has("aid"):
		f = TunnelAidPost.new()
	elif meta.has("quarters"):
		f = TunnelQuarters.new()
	if f == null:
		return null
	add_child(f)
	f.setup(game, self, team, c)
	fixtures[c] = f


	if f is TunnelQuarters and game != null and game.get("supply") != null\
	and game.supply.has_method("adopt_quarters"):
		game.supply.adopt_quarters(f)
	if fog != null:
		fog.touch()
	return f




func fixture_error(at: Vector3, team: int) -> String:
	if trench == null:
		return "NO GROUND"
	var c: = cell_of(at)
	if not cells.has(c):
		return "NOT IN A TUNNEL"
	if int(cells[c].team) != team:
		return "NOT YOUR TUNNEL"
	var f = fixtures.get(c)
	if f != null and is_instance_valid(f):
		return "SOMETHING HERE ALREADY"
	if trench.works.has(fixture_key(c)):
		return "SOMETHING HERE ALREADY"
	for e: TunnelEntrance in entrances:
		if is_instance_valid(e) and e.cell == c:
			return "THE HATCH IS HERE"
	return ""





func plan_fixture(at: Vector3, team: int, meta: Dictionary, work: float, crew: int) -> Node3D:
	if not enabled or fixture_error(at, team) != "":
		return null
	var c: = cell_of(at)
	var m: = meta.duplicate()
	m["tunnel"] = true
	m["team"] = team
	m["crew"] = crew
	m["call"] = DIG_CALL
	m["speed"] = TrenchNet.DIG_TIME / maxf(work, 0.1)
	if not trench.plan_keyed(fixture_key(c), team, m):
		return null
	return _make_fixture(c, team, m)




func finish_fixture_now(f: Node3D) -> void :
	if f == null or not is_instance_valid(f):
		return
	if trench != null and trench.works.has(fixture_key(f.cell)):
		trench.unplan(fixture_key(f.cell))
	f.raise()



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



func quarters_of(team: = -1) -> Array:
	var out: Array = []
	for c: Vector2i in fixtures:
		var f = fixtures[c]
		if f is TunnelQuarters and is_instance_valid(f) and f.built and (team < 0 or f.team == team):
			out.append(f)
	return out


func aid_posts_of(team: = -1) -> Array:
	var out: Array = []
	for c: Vector2i in fixtures:
		var f = fixtures[c]
		if f is TunnelAidPost and is_instance_valid(f) and f.built and (team < 0 or f.team == team):
			out.append(f)
	return out


func _make_entrance(team: int, c: Vector2i, cellar: bool, off: = Vector3.ZERO, 
		on_trench: = false, toward: = Vector3.FORWARD, landing: Array = []) -> TunnelEntrance:
	var e: = TunnelEntrance.new()
	e.name = "Hatch"
	add_child(e)
	e.setup(game, self, team, c, cellar, off if off is Vector3 else Vector3.ZERO, 
		on_trench, toward if toward is Vector3 else Vector3.FORWARD, 
		landing if landing is Array else [])
	entrances.append(e)
	return e





func build_entrance(at: Vector3, team: int) -> TunnelEntrance:
	if not enabled or trench == null:
		return null
	if TunnelEntrance.placement_error(game, at, team) != "":
		return null




	var ts: = TunnelEntrance.trench_site(game, at, team)
	if not ts.is_empty():
		if ts.has("why"):
			return null
		var tc: Vector2i = ts.cell
		var tmeta: = {"shaft": true, "team": team, "cellar": false, "off": ts.off, 
			"trench": true, "toward": ts.toward, "landing": ts.landing, 
			"stand": ts.stand, "stand_at": ts.at, 
			"crew": TunnelEntrance.BUILD_CREW, "call": TunnelEntrance.BUILD_CALL, 
			"speed": shaft_speed(), "quiet": true}
		if not trench.plan_keyed(tc, team, tmeta):
			return null
		return _make_entrance(team, tc, false, ts.off, true, ts.toward, ts.landing)


	var c: = TunnelEntrance.site_cell(game, at, team)
	if c == TrenchNet.NONE:
		return null
	var cw: = centre_of(c)


	var cellar: bool = game != null and game.arena != null\
	and game.arena.building_at(Vector3(cw.x, 0.0, cw.z)) != null
	var off: = Vector3.ZERO
	if cellar and not trench.can_place(c):
		off = TunnelEntrance.cellar_offset(game, c)
		if off == Vector3.INF:
			return null
	var meta: = {"shaft": true, "team": team, "cellar": cellar, "off": off, 
		"crew": TunnelEntrance.BUILD_CREW, "call": TunnelEntrance.BUILD_CALL, 
		"speed": shaft_speed(), "quiet": true}
	var ok: bool = trench.plan(c, team, meta) if trench.can_place(c)\
	else trench.plan_keyed(c, team, meta)
	if not ok:
		return null
	return _make_entrance(team, c, cellar, off)









func build_exit(c: Vector2i, team: int) -> TunnelEntrance:
	if not enabled or trench == null:
		return null

	if not (cells.has(c) and int(cells[c].team) == team) and not TunnelExit.staked_ours(game, c, team):
		return null
	if TunnelEntrance.exit_error(game, c, team) != "":
		return null
	var cw: = centre_of(c)


	var ts: = TunnelEntrance.trench_site(game, Vector3(cw.x, 0.0, cw.z), team, c)
	if not ts.is_empty():
		if ts.has("why"):
			return null
		var tmeta: = {"shaft": true, "team": team, "cellar": false, "off": ts.off, 
			"trench": true, "toward": ts.toward, "landing": ts.landing, 
			"crew": TunnelEntrance.BUILD_CREW, "call": TunnelEntrance.BUILD_CALL, 
			"speed": shaft_speed(), "quiet": true, 
			"from_below": true}
		if not trench.plan_keyed(c, team, tmeta):
			return null
		return _make_entrance(team, c, false, ts.off, true, ts.toward, ts.landing)
	var cellar: bool = game != null and game.arena != null\
	and game.arena.building_at(Vector3(cw.x, 0.0, cw.z)) != null
	var off: = Vector3.ZERO
	if cellar and not trench.can_place(c):
		off = TunnelEntrance.cellar_offset(game, c)
		if off == Vector3.INF:
			return null
	var meta: = {"shaft": true, "team": team, "cellar": cellar, "off": off, 
		"crew": TunnelEntrance.BUILD_CREW, "call": TunnelEntrance.BUILD_CALL, 
		"speed": shaft_speed(), "quiet": true, 
		"from_below": true}
	var ok: bool = trench.plan(c, team, meta) if trench.can_place(c)\
	else trench.plan_keyed(c, team, meta)
	if not ok:
		return null
	return _make_entrance(team, c, cellar, off)





func exit_dig_stand(c: Vector2i, i: int) -> Vector3:
	var w: = centre_of(c)
	var lanes: = [Vector3(0.0, 0.0, 0.85), Vector3(0.8, 0.0, -0.5), Vector3(-0.8, 0.0, -0.5)]
	return w + lanes[i % lanes.size()]


func exit_dig_focus(c: Vector2i, _i: int) -> Vector3:
	return centre_of(c) + Vector3(0.0, 1.6, 0.0)



func dig_from_below(k: Vector2i) -> bool:
	if trench == null or not trench.works.has(k):
		return false
	return bool((trench.works[k].get("meta", {}) as Dictionary).get("from_below", false))



func entrance_at(p: Vector3, team: = -1) -> TunnelEntrance:
	for e: TunnelEntrance in entrances:
		if not is_instance_valid(e) or (team >= 0 and e.team != team):
			continue
		if e.covers(p):
			return e
	return null










const TUNNEL_METRE: = 0.5


func entrance_for(c: Vector2i, near: = Vector3.INF) -> TunnelEntrance:
	var best: TunnelEntrance = null
	var best_cost: = INF
	var dist: Dictionary = _distances_from(c)
	for e: TunnelEntrance in entrances:
		if not is_instance_valid(e) or not e.built or not dist.has(e.cell):
			continue
		var cost: float = float(dist[e.cell]) * CELL * TUNNEL_METRE
		if near != Vector3.INF:
			cost += Vector2(e.global_position.x - near.x, e.global_position.z - near.z).length()
		if cost < best_cost:
			best_cost = cost
			best = e
	return best




func ladder_for(a: Vector3, b: Vector3) -> Dictionary:
	for e: TunnelEntrance in entrances:
		if not is_instance_valid(e):
			continue
		var leg: = e.ladder_leg(a, b)
		if not leg.is_empty():
			return leg
	return {}








func blow_charge(c: Vector2i) -> bool:
	var ch = fixtures.get(c)
	if not (ch is TunnelCharge) or not is_instance_valid(ch) or not ch.built or ch.blown:
		return false
	if Net.puppet():
		return false
	ch.blown = true
	blown += 1
	var at: = centre_of(c) + Vector3.UP * 1.0
	var team: int = ch.team


	var stretch: Array[Vector2i] = [c]
	var frontier: Array[Vector2i] = [c]
	for step in TunnelCharge.REACH:
		var next: Array[Vector2i] = []
		for f in frontier:
			for d: Vector2i in TrenchNet.DIRS:
				var n: = f + d
				if cells.has(n) and not stretch.has(n) and not _is_hatch_cell(n):
					stretch.append(n)
					next.append(n)
		frontier = next
	if game != null:
		game.on_explosion(at, team, Vector3.UP, 1.5, ExplosionFX.Kind.ROCKET, 1.0)
		game.apply_blast(at, team, null, TunnelCharge.LETHAL, TunnelCharge.BLAST, TunnelCharge.DAMAGE)
	collapse(stretch, team, true)
	return true


func _is_hatch_cell(c: Vector2i) -> bool:
	for e: TunnelEntrance in entrances:
		if is_instance_valid(e) and e.cell == c:
			return true
	return false









func collapse(list: Array, team: int, notify: = false) -> void :
	var fell: Array[Vector2i] = []
	for c0 in list:
		var c: Vector2i = c0
		if not cells.has(c) or _is_hatch_cell(c):
			continue
		fell.append(c)
	if fell.is_empty():
		return

	if notify and game != null and game.get("net_game") != null and Net.tells()\
	and game.net_game.has_method("ev_tunnel_collapse"):
		game.net_game.ev_tunnel_collapse(fell, team)
	var touched: = {}
	for c in fell:
		var f = fixtures.get(c)
		if f != null and is_instance_valid(f):
			if f.has_method("shutdown"):
				f.shutdown()
			f.queue_free()
		fixtures.erase(c)
		if trench != null and trench.works.has(fixture_key(c)):
			trench.unplan(fixture_key(c))
		cells.erase(c)
		_drop_cell_nodes(c)

		_make_rubble(c)
		collapsed += 1
		for d: Vector2i in TrenchNet.DIRS:
			if cells.has(c + d):
				touched[c + d] = true

		var w: = centre_of(c)
		if game != null and game.arena != null and game.arena.get("craters") != null\
		and game.arena.craters != null:
			game.arena.craters.stamp(Vector3(w.x, 0.0, w.z), TunnelCharge.TROUGH_R, 0.55)
		if game != null and game.has_method("spawn_engine_smoke"):
			for i in 4:
				game.spawn_engine_smoke(Vector3(w.x + randf_range(-1.2, 1.2), 0.1, w.z + randf_range(-1.2, 1.2)))
	for c in touched:
		_refresh_cell(c)
	_make_cover_all()
	_plan_hash = -1


	if game != null:
		for s in game.soldiers:
			if not is_instance_valid(s) or s.dead or not s.below:
				continue
			var sc: = cell_of(s.global_position)
			if not fell.has(sc):
				continue
			var near_c: = cell_near(s.global_position)
			if near_c != TrenchNet.NONE:
				var p: = nearest_channel_point(s.global_position, 0.4)
				var w2: = centre_of(near_c)
				if not in_channel(p, 0.3):
					p = w2
				s.global_position = Vector3(p.x, FLOOR + 0.05, p.z)
			else:
				s.global_position = Vector3(s.global_position.x, 0.05, s.global_position.z)
			s.reset_physics_interpolation()








func _make_rubble(c: Vector2i) -> void :
	_drop_rubble(c)
	var w: = centre_of(c)
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(c)
	var col: = COL_EARTH * 0.9
	var steps: = [[CELL, 0.55, CELL, 0.0], [CELL * 0.82, 0.45, CELL * 0.82, 0.55], 
		[CELL * 0.55, 0.4, CELL * 0.6, 1.0]]
	for st in steps:
		var yaw: = Basis(Vector3.UP, rng.randf_range(-0.2, 0.2))
		push_box(v, n, cl, Vector3(w.x + rng.randf_range(-0.15, 0.15), FLOOR + float(st[3]) + float(st[1]) * 0.5, 
			w.z + rng.randf_range(-0.15, 0.15)), Vector3(float(st[0]), float(st[1]), float(st[2])), 
			col * rng.randf_range(0.92, 1.05), TrenchNet.KIND_EARTH, yaw)

	for i in 3:
		var a: = rng.randf_range(0.0, TAU)
		var tilt: = Basis(Vector3(cos(a), 0.0, sin(a)), rng.randf_range(0.5, 1.1))
		push_box(v, n, cl, Vector3(w.x + rng.randf_range(-0.8, 0.8), FLOOR + 1.0, w.z + rng.randf_range(-0.8, 0.8)), 
			Vector3(0.15, rng.randf_range(0.9, 1.5), 0.15), COL_TIMBER * 0.75, TrenchNet.KIND_TIMBER, tilt)

	for d: Vector2i in TrenchNet.DIRS:
		if not cells.has(c + d):
			continue
		var dir: = Vector3(float(d.x), 0.0, float(d.y))
		push_box(v, n, cl, w + dir * (CELL * 0.5 + 0.3) + Vector3.UP * (FLOOR + 0.22 - w.y), 
			Vector3(1.0, 0.44, CHANNEL - 0.4) if d.x != 0 else Vector3(CHANNEL - 0.4, 0.44, 1.0), 
			col * 0.95, TrenchNet.KIND_EARTH)
	var mi: = _mesh_of(v, n, cl, material())
	mi.name = "Rubble_%d_%d" % [c.x, c.y]
	mi.visible = fog == null or fog.knows(c)
	_cells_node.add_child(mi)

	var cs: = _shape(Vector3(w.x, FLOOR + WALL_H * 0.5, w.z), Vector3(CELL, WALL_H, CELL))
	_rubble[c] = [mi, cs]


func _drop_rubble(c: Vector2i) -> void :
	if not _rubble.has(c):
		return
	for node in _rubble[c]:
		if is_instance_valid(node):
			if node is CollisionShape3D:
				node.disabled = true
			else:
				node.visible = false
			node.queue_free()
	_rubble.erase(c)


func rubble_count() -> int:
	return _rubble.size()







func in_channel(p: Vector3, inset: float) -> bool:
	var c: = cell_of(p)
	if not cells.has(c):
		return false
	var w: = centre_of(c)
	var dx: = p.x - w.x
	var dz: = p.z - w.z
	var hw: = CHANNEL * 0.5 - inset
	if absf(dx) <= hw and absf(dz) <= hw:
		return true
	if absf(dz) <= hw and ((dx > hw and cells.has(c + Vector2i(1, 0)))
			or (dx < - hw and cells.has(c + Vector2i(-1, 0)))):
		return true
	if absf(dx) <= hw and ((dz > hw and cells.has(c + Vector2i(0, 1)))
			or (dz < - hw and cells.has(c + Vector2i(0, -1)))):
		return true
	return false



func line_in_channel(a: Vector3, b: Vector3, inset: float) -> bool:
	var d: = Vector2(b.x - a.x, b.z - a.z)
	var len: = d.length()
	var steps: = maxi(int(ceil(len / 0.3)), 1)
	for s in range(0, steps + 1):
		var t: = float(s) / float(steps)
		if not in_channel(a.lerp(b, t), inset):
			return false
	return true




func cell_near(p: Vector3) -> Vector2i:
	var c: = cell_of(p)
	if cells.has(c):
		return c
	var best: = TrenchNet.NONE
	var best_d: = INF
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var n: = c + Vector2i(dx, dz)
			if not cells.has(n):
				continue
			var d: = centre_of(n).distance_squared_to(Vector3(p.x, FLOOR, p.z))
			if d < best_d:
				best_d = d
				best = n
	return best




func nearest_channel_point(p: Vector3, inset: float) -> Vector3:
	if in_channel(p, inset):
		return Vector3(p.x, FLOOR, p.z)
	var c: = cell_near(p)
	if c == TrenchNet.NONE:
		return Vector3(p.x, FLOOR, p.z)
	var w: = centre_of(c)
	var hw: = CHANNEL * 0.5 - inset
	return Vector3(clampf(p.x, w.x - hw, w.x + hw), FLOOR, clampf(p.z, w.z - hw, w.z + hw))




func cell_route(a: Vector2i, b: Vector2i) -> Array:
	if not cells.has(a) or not cells.has(b):
		return []
	if a == b:
		return [a]
	var prev: = {a: a}
	var queue: Array[Vector2i] = [a]
	var head: = 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		if c == b:
			break
		for d: Vector2i in TrenchNet.DIRS:
			var n: = c + d
			if cells.has(n) and not prev.has(n):
				prev[n] = c
				queue.append(n)
	if not prev.has(b):
		return []
	var out: Array = [b]
	var cur: = b
	while cur != a:
		cur = prev[cur] as Vector2i
		out.append(cur)
	out.reverse()
	return out







const MEN_PER_CELL: = 2


func capacity_for(e: TunnelEntrance) -> int:
	if e == null or not is_instance_valid(e) or not cells.has(e.cell):
		return 0
	return maxi(_distances_from(e.cell).size() - 1, 0) * MEN_PER_CELL



func _distances_from(a: Vector2i) -> Dictionary:
	var dist: = {}
	if not cells.has(a):
		return dist
	dist[a] = 0
	var queue: Array[Vector2i] = [a]
	var head: = 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for d: Vector2i in TrenchNet.DIRS:
			var n: = c + d
			if cells.has(n) and not dist.has(n):
				dist[n] = int(dist[c]) + 1
				queue.append(n)
	return dist



func bounds() -> Rect2:
	var r: = Rect2()
	var first: = true
	for c: Vector2i in cells:
		var w: = centre_of(c)
		var cr: = Rect2(w.x - CELL * 0.5, w.z - CELL * 0.5, CELL, CELL)
		r = cr if first else r.merge(cr)
		first = false
	return r







func material() -> Material:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/trench_surface.gdshader")
		TrenchRuns.skip_to(_mat)
		_mat.set_shader_parameter("cut_y", FLOOR + CUT_H)
		_mat.set_shader_parameter("wood_grime_floor", FLOOR)
		_mat.set_shader_parameter("wood_grime_h", 0.9)


		_mat.set_shader_parameter("face_on", 0.0)
		_mat.set_shader_parameter("pit_ao", 0.0)
	return _mat




func material_above() -> Material:
	if _mat_above == null:
		_mat_above = ShaderMaterial.new()
		_mat_above.shader = load("res://shaders/trench_surface.gdshader")
		TrenchRuns.skip_to(_mat_above)
		if game != null and game.get("cfg") != null:
			TrenchRuns.winterise(_mat_above, int(game.cfg.style))
	return _mat_above


static func hole_material() -> StandardMaterial3D:
	if _hole_mat == null:
		_hole_mat = StandardMaterial3D.new()
		_hole_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_hole_mat.vertex_color_use_as_albedo = true
	return _hole_mat







static func push_box(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		centre: Vector3, size: Vector3, col: Color, kind: = TrenchNet.KIND_EARTH, 
		basis: = Basis.IDENTITY, kind_cut: = -1.0, inner: = Vector3.ZERO) -> void :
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
		var k: = kind


		if kind_cut >= 0.0 and not (fn.dot(inner) > 0.5):
			k = kind_cut
		var fc: = Color(col.r * shade, col.g * shade, col.b * shade, k)
		for p: Vector3 in [a, b, d, a, d, e]:
			v.append(centre + basis * p)
			n.append(wn)
			cl.append(fc)


static func _mesh_of(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		mat: Material) -> MeshInstance3D:
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = mat
	mi.layers = LAYER
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi






func _refresh_cell(c: Vector2i) -> void :
	_drop_cell_nodes(c)
	if not cells.has(c):
		return
	var mat: = material()
	var hh: = WALL_H * 0.5
	var w: = centre_of(c)
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var shapes: Array = []

	push_box(v, n, cl, Vector3(w.x, FLOOR - 0.15, w.z), Vector3(CELL, 0.3, CELL), 
		COL_FLOOR, TrenchNet.KIND_EARTH)
	shapes.append(_shape(Vector3(w.x, FLOOR - 0.15, w.z), Vector3(CELL, 0.3, CELL)))
	for d: Vector2i in TrenchNet.DIRS:
		var nb: = c + d
		var dir: = Vector3(float(d.x), 0.0, float(d.y))
		if cells.has(nb):




			if (d.x > 0 or d.y > 0) and _framed_join(c, d):
				var lc: = w + dir * (CELL * 0.5) + Vector3.UP * (WALL_H - 0.08)
				var ls: = Vector3(0.16, 0.16, CHANNEL + WALL * 2.0) if d.x != 0\
				else Vector3(CHANNEL + WALL * 2.0, 0.16, 0.16)
				push_box(v, n, cl, lc, ls, COL_TIMBER, TrenchNet.KIND_TIMBER)
			continue
		var wc: = w + dir * (CELL * 0.5 - WALL * 0.5) + Vector3.UP * hh
		var ws: = Vector3(WALL, WALL_H, CELL) if d.x != 0 else Vector3(CELL, WALL_H, WALL)
		push_box(v, n, cl, wc, ws, COL_EARTH, TrenchNet.KIND_EARTH, Basis.IDENTITY, 
			KIND_EARTH_CUT, - dir)
		shapes.append(_shape(wc, ws))



		var pc: = w + dir * (CELL * 0.5 - WALL - 0.07) + Vector3.UP * (WALL_H - 0.08)
		var ps: = Vector3(0.14, 0.14, CELL) if d.x != 0 else Vector3(CELL, 0.14, 0.14)
		push_box(v, n, cl, pc, ps, COL_TIMBER * 0.96, TrenchNet.KIND_TIMBER)




	for dx in [-1, 1]:
		for dz in [-1, 1]:
			if cells.has(c + Vector2i(dx, 0)) and cells.has(c + Vector2i(0, dz)):
				continue
			var pc: = w + Vector3(float(dx) * (CELL * 0.5 - WALL - 0.08), hh, 
				float(dz) * (CELL * 0.5 - WALL - 0.08))
			push_box(v, n, cl, pc, Vector3(0.16, WALL_H, 0.16), COL_TIMBER, 
				TrenchNet.KIND_TIMBER)
	var mi: = _mesh_of(v, n, cl, mat)
	mi.name = "Cell_%d_%d" % [c.x, c.y]

	mi.visible = fog == null or fog.knows(c)
	_cells_node.add_child(mi)
	_cell_mesh[c] = mi
	_cell_shapes[c] = shapes






func _framed_join(c: Vector2i, d: Vector2i) -> bool:
	var nb: = c + d
	var p: = Vector2i(d.y, d.x)
	for side in [p, - p]:
		if cells.has(c + side) and cells.has(nb + side):
			return false
	return true




func _drop_cell_nodes(c: Vector2i) -> void :
	if _cell_mesh.has(c):
		var mi = _cell_mesh[c]
		if is_instance_valid(mi):
			mi.visible = false
			mi.queue_free()
		_cell_mesh.erase(c)
	if _cell_shapes.has(c):
		for cs in _cell_shapes[c]:
			if is_instance_valid(cs):
				cs.disabled = true
				cs.queue_free()
		_cell_shapes.erase(c)




func _make_cover_all() -> void :
	var wall_boxes: Array[Dictionary] = []
	var earth: Array[Dictionary] = []
	for c: Vector2i in cells:
		var w: = centre_of(c)
		for d: Vector2i in TrenchNet.DIRS:
			if cells.has(c + d):
				continue
			var dir: = Vector3(float(d.x), 0.0, float(d.y))
			var wc: = w + dir * (CELL * 0.5 - WALL * 0.5)
			var ws: = Vector3(WALL, WALL_H, CELL) if d.x != 0 else Vector3(CELL, WALL_H, WALL)
			wall_boxes.append({"center": Vector3(wc.x, FLOOR, wc.z), "size": ws, 
				"high": true, "id": -1})
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var nb2: = c + Vector2i(dx, dz)
				if (dx != 0 or dz != 0) and not cells.has(nb2):
					var ec: = centre_of(nb2)
					earth.append({"center": Vector3(ec.x, FLOOR, ec.z), 
						"size": Vector3(CELL, WALL_H, CELL), "high": true, "slots": false})
	_make_cover(wall_boxes, earth)


func _shape(centre: Vector3, size: Vector3) -> CollisionShape3D:
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = centre
	_body.add_child(cs)
	return cs





func _lamp(c: Vector2i) -> void :
	var w: = centre_of(c)
	var at: = Vector3(w.x, FLOOR + WALL_H - 0.32, w.z)
	var holder: Node3D = null
	var light: OmniLight3D = null
	if not _lamp_pool.is_empty():
		holder = _lamp_pool.pop_back()
		light = holder.get_node("Light") as OmniLight3D
		holder.position = at
		holder.visible = true
	else:
		holder = Node3D.new()
		holder.name = "Lamp"
		holder.position = at
		light = OmniLight3D.new()
		light.name = "Light"

		light.set_script(DOUSED)
		light.light_color = LAMP_COL
		light.light_energy = LAMP_ENERGY
		light.omni_range = LAMP_RANGE
		light.omni_attenuation = 1.35
		light.shadow_enabled = false
		light.light_cull_mask = LAYER
		light.layers = LAYER
		holder.add_child(light)
		var bulb: = MeshInstance3D.new()
		var sm: = SphereMesh.new()
		sm.radius = 0.075
		sm.height = 0.15
		sm.radial_segments = 8
		sm.rings = 4
		bulb.mesh = sm
		var bm: = StandardMaterial3D.new()
		bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bm.albedo_color = Color(1.0, 0.92, 0.72)
		bm.emission_enabled = true
		bm.emission = Color(1.0, 0.78, 0.45)
		bm.emission_energy_multiplier = 3.0
		bulb.material_override = bm
		bulb.layers = LAYER
		bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(bulb)
		var wire: = MeshInstance3D.new()
		var wm: = BoxMesh.new()
		wm.size = Vector3(0.02, 0.3, 0.02)
		wire.mesh = wm
		var wmat: = StandardMaterial3D.new()
		wmat.albedo_color = Color(0.08, 0.07, 0.06)
		wire.material_override = wmat
		wire.position = Vector3.UP * 0.2
		wire.layers = LAYER
		wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(wire)
		_lamps.add_child(holder)



	light.visible = view_below


	holder.visible = fog == null or fog.knows(c)
	_lamp_at[c] = holder
	_lamp_lights.append(light)
	_lamp_seed.append(randf() * TAU)




func register_light(l: OmniLight3D) -> void :
	if l == null:
		return
	l.visible = view_below
	_lamp_lights.append(l)
	_lamp_seed.append(randf() * TAU)



func _pool_lamp(c: Vector2i) -> void :
	var holder = _lamp_at.get(c)
	if holder == null or not is_instance_valid(holder):
		return
	holder.visible = false
	var light: = holder.get_node_or_null("Light") as OmniLight3D
	if light != null:
		light.visible = false
	_lamp_pool.append(holder)





func _make_cover(walls: Array[Dictionary], earth: Array[Dictionary]) -> void :
	var half: float = trench.half if trench != null else 40.0
	cover.generate(walls, half, earth)
	var keep: Array[CoverPoint] = []
	for p: CoverPoint in cover.points:
		if not in_channel(Vector3(p.position.x, FLOOR, p.position.z), 0.25):
			continue
		p.position.y = FLOOR
		keep.append(p)
	cover.points = keep
	cover._index()




func _make_plate() -> void :
	if game == null or game.arena == null:
		return
	var half: float = game.arena.half
	_plate = MeshInstance3D.new()
	_plate.name = "Plate"
	var pm: = PlaneMesh.new()
	pm.size = Vector2(half * 2.0 + 40.0, half * 2.0 + 40.0)
	_plate.mesh = pm
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.27, 0.22, 0.165)
	m.roughness = 1.0
	_plate.material_override = m
	_plate.position = Vector3(0.0, FLOOR - 0.04, 0.0)
	_plate.layers = LAYER
	_plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_plate)









const DUST_COUNT: = 220
const DUST_BOX: = Vector3(26.0, 1.4, 26.0)
const DUST_SIZE: = 0.032
const DUST_LIFE: = 9.0


func _make_dust() -> void :
	if DisplayServer.get_name() == "headless":
		return
	_dust = GPUParticles3D.new()
	_dust.name = "Dust"
	_dust.amount = DUST_COUNT
	_dust.lifetime = DUST_LIFE
	_dust.preprocess = DUST_LIFE
	_dust.randomness = 1.0
	_dust.fixed_fps = 20
	_dust.interpolate = true
	_dust.visibility_aabb = AABB( - DUST_BOX * 0.6, DUST_BOX * 1.2)
	_dust.layers = LAYER
	_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = DUST_BOX * 0.5
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.02
	pm.initial_velocity_max = 0.07
	pm.gravity = Vector3(0.0, -0.012, 0.0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.06
	pm.turbulence_noise_scale = 3.0
	pm.turbulence_noise_speed = Vector3(0.05, 0.03, 0.05)
	pm.scale_min = 0.6
	pm.scale_max = 1.4
	_dust.process_material = pm
	var qm: = QuadMesh.new()
	qm.size = Vector2(DUST_SIZE, DUST_SIZE)
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.92, 0.78, 0.38)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = false
	qm.material = m
	_dust.draw_pass_1 = qm
	_dust.position = Vector3(0.0, FLOOR + WALL_H * 0.5, 0.0)
	_dust.emitting = false
	_dust.visible = false
	add_child(_dust)




func _make_footprints() -> void :
	if _foot != null:
		_foot.queue_free()
		_foot = null
	if game == null or game.arena == null or cells.is_empty():
		return
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var col: = Color(0.7, 0.62, 0.48, 0.3)
	var y: = FLOOR + 0.015
	for b in game.arena.buildings:
		var r: Rect2 = b.rect
		if r.size.x <= 0.0:
			continue
		var t: = 0.22
		var cx: = r.position.x + r.size.x * 0.5
		var cz: = r.position.y + r.size.y * 0.5
		for s: Array in [[Vector3(cx, y, r.position.y + t * 0.5), Vector3(r.size.x, 0.01, t)], 
				[Vector3(cx, y, r.end.y - t * 0.5), Vector3(r.size.x, 0.01, t)], 
				[Vector3(r.position.x + t * 0.5, y, cz), Vector3(t, 0.01, r.size.y)], 
				[Vector3(r.end.x - t * 0.5, y, cz), Vector3(t, 0.01, r.size.y)]]:
			push_box(v, n, cl, s[0], s[1], col, col.a)
	if v.is_empty():
		return
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 1.0, 1.0, 0.3)
	_foot = _mesh_of(v, n, cl, m)
	_foot.name = "Footprints"
	add_child(_foot)






func _redraw_plan() -> void :
	if trench == null:
		return
	var h: = 17
	var any: = false


	var fogged: bool = fog != null and fog.on()
	var mine: int = fog.team() if fogged else -1
	for k: Vector2i in trench.works:
		if not is_key(k):
			continue
		var w: Dictionary = trench.works[k]
		if fogged and int(w.get("team", 0)) != mine:
			continue
		any = true
		h = hash([h, k, int(w.get("team", 0)), int(float(w.get("done", 0.0)) * 20.0)])
	if not any:
		h = 0
	if h == _plan_hash:
		return
	_plan_hash = h
	if _plan != null:
		_plan.queue_free()
		_plan = null
	if h == 0:
		return
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var y: = FLOOR + 0.02
	for k: Vector2i in trench.works:
		if not is_key(k):
			continue
		var w: Dictionary = trench.works[k]
		var team: = int(w.get("team", 0))
		if fogged and team != mine:
			continue
		var done: = clampf(float(w.get("done", 0.0)), 0.0, 1.0)
		var acc: Color = Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]
		var c: = centre_of(cell_of_key(k))


		var acd: = acc * 0.55
		var fill: = Color(acd.r, acd.g, acd.b, 0.1)
		if is_fixture(k):


			var an: = fixture_anchor(cell_of_key(k))
			var fa: Vector3 = an.at
			var fw: = 1.1
			push_box(v, n, cl, Vector3(fa.x, y + 0.02, fa.z), Vector3(fw, 0.01, fw), 
				Color(acd.r, acd.g, acd.b, 0.22), 0.22)
			if done > 0.0:
				push_box(v, n, cl, Vector3(fa.x - fw * 0.5 * (1.0 - done), y + 0.025, fa.z), 
					Vector3(fw * done, 0.01, fw), Color(acd.r, acd.g, acd.b, 0.5), 0.5)
			continue


		push_box(v, n, cl, Vector3(c.x, y, c.z), Vector3(CHANNEL, 0.01, CHANNEL), fill, fill.a)
		if done > 0.0:
			var strong: = Color(acd.r, acd.g, acd.b, 0.4)
			push_box(v, n, cl, Vector3(c.x - CHANNEL * 0.5 * (1.0 - done), y + 0.005, c.z), 
				Vector3(CHANNEL * done, 0.01, CHANNEL), strong, strong.a)
		var edge: = Color(acd.r, acd.g, acd.b, 0.55)
		var hw: = CHANNEL * 0.5
		for s: Array in [[Vector3(c.x, y + 0.01, c.z - hw), Vector3(CHANNEL, 0.01, 0.12)], 
				[Vector3(c.x, y + 0.01, c.z + hw), Vector3(CHANNEL, 0.01, 0.12)], 
				[Vector3(c.x - hw, y + 0.01, c.z), Vector3(0.12, 0.01, CHANNEL)], 
				[Vector3(c.x + hw, y + 0.01, c.z), Vector3(0.12, 0.01, CHANNEL)]]:
			push_box(v, n, cl, s[0], s[1], edge, edge.a)
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_plan = _mesh_of(v, n, cl, m)
	_plan.name = "Plan"
	add_child(_plan)







func set_view(below_now: bool) -> void :
	view_below = below_now
	if _dust != null:
		_dust.visible = below_now
		_dust.emitting = below_now
		if below_now and game != null and game.has_method("camera_focus"):
			var f: Vector3 = game.camera_focus()
			_dust.position = Vector3(f.x, FLOOR + WALL_H * 0.5, f.z)
	for l: OmniLight3D in _lamp_lights:
		if is_instance_valid(l):
			l.visible = below_now
	for e: TunnelEntrance in entrances:
		if is_instance_valid(e):
			e.set_view(below_now)
	if game != null:
		for s in game.soldiers:
			if is_instance_valid(s):
				s.set_torch_view(below_now)





func _douse() -> void :
	for l: OmniLight3D in _lamp_lights:
		if is_instance_valid(l):
			l.visible = false
	for h: Node3D in _lamp_pool:
		if is_instance_valid(h):
			h.visible = false
	for e: TunnelEntrance in entrances:
		if is_instance_valid(e):
			e.set_view(false)
	if game != null and is_instance_valid(game):
		for s in game.soldiers:
			if is_instance_valid(s) and s.has_method("set_torch_view"):
				s.set_torch_view(false)


func _notification(what: int) -> void :
	if what == NOTIFICATION_PREDELETE:
		_douse()


func _process(delta: float) -> void :
	if not enabled:
		return

	if view_below and _dust != null and game != null and game.has_method("camera_focus"):
		var f: Vector3 = game.camera_focus()
		var want: = Vector3(f.x, FLOOR + WALL_H * 0.5, f.z)
		if _dust.position.distance_squared_to(want) > 4.0:
			_dust.position = want

	if view_below and not _lamp_lights.is_empty():
		var t: = float(SimClock.ms()) * 0.001
		for i in _lamp_lights.size():
			var l: OmniLight3D = _lamp_lights[i]
			if is_instance_valid(l):
				var s: float = _lamp_seed[i]
				l.light_energy = LAMP_ENERGY * (0.93 + 0.07 * sin(t * 7.3 + s) * sin(t * 2.1 + s * 0.7))\
				* _gutter_k(i, t)
	_tick_t -= delta
	if _tick_t > 0.0:
		return
	_tick_t = TICK
	if trench == null:
		return
	if cells.is_empty() and entrances.is_empty() and not _any_work():
		return
	sync_entrances()
	sync_fixtures()
	_redraw_plan()
	_level_tick()

	HatchHole.tick(game, self)


func _any_work() -> bool:
	for k: Vector2i in trench.works:
		if is_key(k) or (trench.works[k].get("meta", {}) as Dictionary).has("shaft"):
			return true
	return false




func fixture_staked(c: Vector2i) -> bool:
	return trench != null and trench.works.has(fixture_key(c))





func _level_tick() -> void :
	if game == null or cells.is_empty():
		return
	for s in game.soldiers:
		if not is_instance_valid(s):
			continue




		if HatchClimb.on and HatchClimb.is_on(s):
			continue
		s.set_below(below(s.global_position))

	if fog != null:
		fog.tick()



















static var shake_on: = not UserArgs.args.has("--notunnelshake")
const VENT_R: = 11.0
const GUTTER_R: = 13.0
const GUTTER_S: = 1.7

var _gutter: = {}
var vents: = 0


func blast_below(at: Vector3, radius: float) -> void :
	if not shake_on or cells.is_empty() or game == null:
		return
	var now: = float(SimClock.ms()) * 0.001
	var size: = clampf(radius / 6.0, 0.5, 1.6)
	for e: TunnelEntrance in entrances:
		if not is_instance_valid(e) or not e.built:
			continue
		var foot: = e.ladder_foot()
		var d: = Vector2(foot.x - at.x, foot.z - at.z).length()
		if d > VENT_R:
			continue
		var k: = (1.0 - d / VENT_R) * size
		e.blast_kick(k)
		vents += 1
	for i in _lamp_lights.size():
		var l: OmniLight3D = _lamp_lights[i]
		if not is_instance_valid(l):
			continue
		var dl: = l.global_position.distance_to(at)
		if dl < GUTTER_R:
			_gutter[i] = [now, clampf((1.0 - dl / GUTTER_R) * size * 1.3, 0.0, 1.0)]

	if view_below and game.has_method("spawn_dust"):
		var c0: = cell_of(at)
		var shed: = 0
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				var c: = c0 + Vector2i(dx, dz)
				if not cells.has(c) or shed >= 7:
					continue
				var w: = centre_of(c)
				shed += 1
				game.spawn_dust(Vector3(w.x + randf_range(-0.8, 0.8), FLOOR + WALL_H - 0.5, w.z + randf_range(-0.8, 0.8)), 
					Vector3.ZERO, 2, 0.55, 1.6, Color(0.42, 0.36, 0.28, 0.0))




func _gutter_k(i: int, now: float) -> float:
	if _gutter.is_empty() or not _gutter.has(i):
		return 1.0
	var g: Array = _gutter[i]
	var u: = (now - float(g[0])) / GUTTER_S
	if u >= 1.0 or u < 0.0:
		_gutter.erase(i)
		return 1.0
	var hard: = float(g[1])

	var back: = u * u * (3.0 - 2.0 * u)
	var flick: = 0.5 + 0.5 * sin(u * 61.0 + float(i) * 2.3) * sin(u * 23.0 + float(i))
	return clampf(1.0 - hard * (1.0 - back) * (0.55 + 0.45 * flick), 0.04, 1.0)












func spring_traps_near(at: Vector3) -> void :
	if cells.is_empty() or fixtures.is_empty():
		return
	var hit: Array = []
	for c in fixtures:
		var f = fixtures[c]
		if f is TunnelTrap and is_instance_valid(f) and f.built and not f.sprung\
		and f.blast_springs(at):
			hit.append(f)
	for f in hit:
		if is_instance_valid(f) and not f.sprung:
			f.spring(null)






var _spotted_traps: = {}
var _traps_dirty: = true


func traps_changed() -> void :
	_traps_dirty = true


func spotted_traps(team: int) -> Array:
	if _traps_dirty:
		_spotted_traps.clear()
		_traps_dirty = false
		for c in fixtures:
			var f = fixtures[c]
			if not (f is TunnelTrap) or not is_instance_valid(f) or not f.built or f.sprung:
				continue
			for t in f.spotted_by:
				if int(t) == int(f.team):
					continue
				if not _spotted_traps.has(int(t)):
					_spotted_traps[int(t)] = []
				(_spotted_traps[int(t)] as Array).append(f)
	return _spotted_traps.get(team, [])





func first_spotted_trap_on(route: Array, team: int) -> Vector2i:
	var found: Array = spotted_traps(team)
	if found.is_empty():
		return TrenchNet.NONE
	for c in route:
		for f in found:
			if is_instance_valid(f) and f.cell == c and not f.sprung:
				return c
	return TrenchNet.NONE
