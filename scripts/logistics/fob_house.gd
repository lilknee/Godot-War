class_name FobHouse
extends RefCounted


















































static var enabled: bool = not UserArgs.args.has("--nohousefob")


static var stand_fix: bool = not UserArgs.args.has("--oldhousestand")




static var big_on: bool = not UserArgs.args.has("--nobigbase")

const PART_LEN: = 14.0

static var all: Array = []

const DEPTH: = 1.2
const EXIT_W: = 1.35
const EXIT_OUT: = 3.6
const EXIT_MIN: = 1.8
const WALL_T: = 0.5
const INSET: = 0.12
const MOUTH_OUT: = 0.9









static var mouths_fix: bool = not UserArgs.args.has("--oldmouths")
static var lost_on_joiner: bool = not UserArgs.args.has("--oldhousefell")










static var vault_stop_on: bool = not UserArgs.args.has("--oldbasementvault")

static var vault_stops: = 0
const MOUTH_OUT_NEW: = 1.5
const NOTCH_CLEAR: = 1.15
static func mouth_out() -> float:
	return MOUTH_OUT_NEW if mouths_fix else MOUTH_OUT
const MOUTH_IN: = 0.55
const CORNER_KEEP: = 1.25
const DOOR_KEEP: = 2.1

const HATCH_W: = 1.15
const HATCH_L: = 1.75

const HATCH_CLEAR: = 0.55
const HATCH_DOOR: = 1.45

const HATCH_TOP_OUT: = 1.0

const HATCH_STEP: = 0.4
const PLANK_T: = 0.12


const FLOOR_IN: = 0.048
const BAG_COURSES: = 4
const BAG_OUT: = 0.02
const BAG_DOOR: = 0.3
const BAG_MOUTH: = 0.45

const FAIL_AT: = 0.42

const BERTH_IN: = 0.5
const BERTH_STEP: = 0.9

var fob: Node3D = null
var b = null
var game: Node = null
var team: = 0

var wing: = Rect2()

var cellar: = Rect2()


var mouths: Array = []

var hatch: = Vector3.INF
var hatch_rect: = Rect2()
var hatch_dir: = Vector2.ZERO
var hatch_open: = true
var berths: = PackedVector3Array()

var stand: = Vector3.INF
var stand_side: = -1

var why: = ""
var _dug: = PackedByteArray([0, 0])
var raised: = false
var fallen: = false

var _body: StaticBody3D = null
var _cellar_node: Node3D = null
var _floor: Array = []
var _floor_hidden: Array = []
var _bags: Array = []
var _bag_count: = 0

var _bag_top: = 0.0
var _bag_boxes: Array = []
var _armoured: Array = []
var _frame = null
var _carves: Array[Rect2] = []


var _dress_node: Node3D = null

var _store_boxes: Array = []

var _banks_cleared: Array = []

var _roof_net: MeshInstance3D = null
var _roof_sections0: = 0
var _all_hidden: = false
var _wall_boxes: Array = []

var _lantern: OmniLight3D = null

var _banks_off: Array = []
var _banks_done: = false




func _init(f: Node3D, building, g: Node = null, t: = 0) -> void :
	fob = f
	b = building
	game = f.game if f != null else g
	team = int(f.team) if f != null else t
	plan()




static var _plans: = {}
const PLAN_KEEP_MS: = 1000
const SELF_PATH: = "res://scripts/logistics/fob_house.gd"




static func forget_at(g: Node, at: Vector3) -> void :
	var building = site_of(g, at)
	if building == null:
		return
	for side in 4:
		_plans.erase("%d:%d" % [building.get_instance_id(), side])


static func plan_for(g: Node, building, side: int):
	var key: = "%d:%d" % [building.get_instance_id() if building is Object else hash(building.rect), side]
	var now: = SimClock.ms()
	var e: Array = _plans.get(key, [])
	if not e.is_empty() and now - int(e[0]) < PLAN_KEEP_MS:
		return e[1]
	var p = (load(SELF_PATH) as GDScript).new(null, building, g, side)
	_plans[key] = [now, p]
	if _plans.size() > 64:
		_plans.clear()
		_plans[key] = [now, p]
	return p





static func placement_error(net, building, side: int, own_rule: = false, ignore_cap: = false) -> String:
	var g: Node = net.game
	var c2: Vector2 = (building.rect as Rect2).get_center()
	var at: = Vector3(c2.x, 0.0, c2.y)
	if not ignore_cap and net.at_base_cap(side):
		return net.cap_words(side)
	if SupplyNet.zone_check.is_valid() and net.campaign_rules():
		var zone_why: String = SupplyNet.zone_check.call(side, at)
		if zone_why != "":
			return zone_why
	var p = plan_for(g, building, side)
	if p.why != "":
		return p.why
	for s in g.soldiers:
		if s.team != side and not s.dead and (building.rect as Rect2).has_point(Vector2(s.global_position.x, s.global_position.z)):
			return "ENEMY IN IT"
	var spaced: bool = own_rule and net.rule_on("--nofobspacing")
	var own: float = net.own_spacing() if spaced else 0.0
	var spacing: float = net.min_spacing()
	for f in net.fobs:
		if not is_instance_valid(f) or f.hp <= 0.0:
			continue
		var d: = at.distance_to(f.global_position)
		if f.team == side:
			if spaced and d < own:
				return "TOO NEAR OUR BASE" if f.built else "TOO NEAR OUR BASE SITE"
			if (f.traffic_rect() as Rect2).grow(SupplyNet.OWN_BASE_GAP).intersects(p.traffic_rect()):
				return "TOO NEAR OUR BASE"
		elif f.built and d < spacing:
			return "TOO NEAR AN ENEMY BASE"
		elif (f.traffic_rect() as Rect2).grow(SupplyNet.OWN_BASE_GAP).intersects(p.traffic_rect()):
			return "ON AN ENEMY BASE SITE"

	if net._has_base(side) and side < net.gates.size() and net.gates[side] != Vector3.INF:
		var depot: float = spacing
		if own_rule:
			depot = net.own_spacing() if spaced else net.own_depot_clear()
		if at.distance_to(net.gates[side]) < depot:
			return "TOO NEAR THE DEPOT"
	return ""




static func ghost(g: Node, building, side: int, tr, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, col: Color) -> void :
	var p = plan_for(g, building, side)
	var r: Rect2 = building.rect
	var band: = 0.45
	var y: = 0.12
	for e: Array in [[Vector2(r.get_center().x, r.position.y - band * 0.5), Vector2(r.size.x + band * 2.0, band)], 
			[Vector2(r.get_center().x, r.end.y + band * 0.5), Vector2(r.size.x + band * 2.0, band)], 
			[Vector2(r.position.x - band * 0.5, r.get_center().y), Vector2(band, r.size.y)], 
			[Vector2(r.end.x + band * 0.5, r.get_center().y), Vector2(band, r.size.y)]]:
		var c: Vector2 = e[0]
		var s: Vector2 = e[1]
		tr._push_box(v, n, cl, Vector3(c.x, y, c.y), Vector3(s.x, 0.1, s.y), col)
	for m: Dictionary in p.mouths:
		var line: PackedVector2Array = m.line
		var a: Vector2 = line[0]
		var z: Vector2 = line[line.size() - 1]
		var mid: = (a + z) * 0.5
		var mn: Vector2 = m.n
		var len: = a.distance_to(z)
		var s2: = Vector3(absf(mn.x) * len + absf(mn.y) * EXIT_W, 0.1, absf(mn.y) * len + absf(mn.x) * EXIT_W)
		tr._push_box(v, n, cl, Vector3(mid.x, y + 0.02, mid.y), s2, Color(col.r, col.g, col.b, col.a * 0.7))
	if p.hatch != Vector3.INF:
		tr._push_box(v, n, cl, Vector3(p.hatch.x, 0.16, p.hatch.z), 
			Vector3(p.hatch_rect.size.x, 0.06, p.hatch_rect.size.y), Color(0.05, 0.05, 0.06, 0.7))




static func has_b(building) -> bool:
	if building == null or not (building is Object) or building.get("fob_owner") == null:
		return false
	var f = building.fob_owner
	if not is_instance_valid(f):
		return false
	var h = f.get("house")
	return h != null and h.raised and not h.fallen



static func tabs_width(building, w: float, gap: float) -> float:
	var k: = (2 if building.has_upper else 1) + (1 if has_b(building) else 0)
	return float(k) * w + float(k - 1) * gap




static func show_basement(building, on: bool) -> void :
	if building == null or building.get("fob_owner") == null or not is_instance_valid(building.fob_owner):
		return
	var h = building.fob_owner.get("house")
	if h == null or not h.raised or h.fallen or ( not on and not h._b_shown):
		return
	h._b_shown = on
	for nd in h._floor:
		if is_instance_valid(nd):
			nd.visible = not on
	for part in building.inside_parts:
		if is_instance_valid(part) and part is Node3D and (part as Node3D).global_position.y < 1.6:
			(part as Node3D).visible = not on and bool(building.get("inside_shown"))
	FobCellarDress.light(h, on)


	FobHouseDress.set_hidden(h, on)
var _b_shown: = false




static func house_fell(f) -> void :
	if f == null or not is_instance_valid(f) or f.get("house") == null:
		return
	f.house.on_fallen()
	if Net.puppet():





		if lost_on_joiner:
			f.hp = 0.0
			var w = NetWorks.of(f.game)
			var wid: int = w.ng.id_of(f) if w != null and w.get("ng") != null else -1
			if f.net != null and f.net.has_method("on_fob_lost"):
				f.net.on_fob_lost(f)
			if wid >= 0:
				w.ng.unbind(wid)
		return
	f.hp = 0.0
	if Net.tells():
		NetWorks.note(f.game, [NetWorks.Ev.HP, f, 0.0])
	if f.net != null and f.net.has_method("on_fob_lost"):
		f.net.on_fob_lost(f)







static func eligible(building) -> bool:
	if building == null or building.fallen or building.is_barn:
		return false
	if building.get("fob_owner") != null:
		return false
	if not big_on and (building.get("block") != null or building.get("hall") != null):
		return false
	if building.rooms.is_empty() or building.wings.is_empty():
		return false
	var w: = main_wing(building)
	return w.size.x >= 4.6 and w.size.y >= 4.6



static func site_of(g: Node, at: Vector3):
	if not enabled or g == null or g.get("arena") == null or at == Vector3.INF:
		return null
	var building = g.arena.building_at(Vector3(at.x, 0.0, at.z))
	return building if eligible(building) else null



static func main_wing(building) -> Rect2:
	var best: = Rect2()
	for w: Rect2 in building.wings:
		if w.get_area() > best.get_area() + 0.0001:
			best = w
	return best




static func price_for(building, base_price: float) -> float:
	var area: float = building.rect.get_area() if building != null else 207.0
	return roundf(base_price * clampf(area / 207.0, 0.75, 2.0))






func plan() -> void :
	why = ""
	if b == null:
		why = "NO BUILDING"
		return
	wing = main_wing(b)
	if big_on:
		wing = _base_part(wing)
	var e: = WALL_T + INSET
	cellar = Rect2(wing.position + Vector2(e, e), wing.size - Vector2(e, e) * 2.0)
	_plan_mouths()
	if mouths.is_empty():
		why = "NO GROUND FOR ITS TRENCHES"
		return
	_place_hatch()
	if hatch == Vector3.INF:
		why = "NO ROOM FOR A HATCH"
		return
	_lay_berths()
	_pick_stand()



var part: = 0





func _base_part(w: Rect2) -> Rect2:
	var long_x: = w.size.x >= w.size.y
	var length: = w.size.x if long_x else w.size.y
	var n: = 1
	if b.get("block") != null and b.block != null and b.block.get("layout") != null:
		n = maxi((b.block.layout.sections as Array).size(), 1)
	elif length > PART_LEN + 2.0:
		n = maxi(int(round(length / PART_LEN)), 1)
	if n <= 1:
		part = 0
		return w
	var each: = length / float(n)
	part = (n - 1) / 2
	if long_x:
		return Rect2(w.position.x + each * float(part), w.position.y, each, w.size.y)
	return Rect2(w.position.x, w.position.y + each * float(part), w.size.x, each)




static func part_fell(building, s: int) -> void :
	if building == null or building.get("fob_owner") == null or not is_instance_valid(building.fob_owner):
		return
	var h = building.fob_owner.get("house")
	if h != null and h.raised and not h.fallen and int(h.part) == s:
		house_fell(building.fob_owner)





const VIEW_EVERY: = 6
static var _view_frame: = 0
static func pump_views(g: Node) -> void :
	if all.is_empty() or g == null:
		return
	_view_frame += 1
	if _view_frame % VIEW_EVERY != 0:
		return
	for h in all:

		if h._roof_net != null:
			FobHouseDress.watch(h)
		if not h.raised or h.fallen or h.b == null or (h.b.get("block") == null and h.b.get("hall") == null):
			continue
		var on_b: bool = int(h.b.focus_floor) == 0
		if on_b:
			var watcher: int = g.roof_view.watcher if g.get("roof_view") != null and g.roof_view != null else -1
			var held: = false
			for sld in g.soldiers:
				if not sld.dead and (watcher < 0 or sld.team == watcher) and h.b.contains(sld.global_position, 0.3):
					held = true
					break
			on_b = held
		show_basement(h.b, on_b)




func _plan_mouths() -> void :
	mouths.clear()
	var tr = game.get("trench") if game != null else null
	var sides: Array = []
	for k in 4:
		sides.append(_side_mouth(k, tr))
	var best_pair: = -1
	var best_score: = -1.0
	for axis in 2:
		var a: Dictionary = sides[axis * 2]
		var c: Dictionary = sides[axis * 2 + 1]
		if a.is_empty() or c.is_empty():
			continue
		var score: = minf(float(a.reach), float(c.reach))
		if score > best_score + 0.01:
			best_score = score
			best_pair = axis
	if best_pair >= 0:
		mouths.append(sides[best_pair * 2])
		mouths.append(sides[best_pair * 2 + 1])
		return
	var single: = {}
	for s: Dictionary in sides:
		if not s.is_empty() and (single.is_empty() or float(s.reach) > float(single.reach) + 0.01):
			single = s
	if not single.is_empty():
		mouths.append(single)


static func _side_n(k: int) -> Vector2:
	return [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)][k]




func _side_mouth(k: int, tr) -> Dictionary:
	var n: = _side_n(k)
	var t: = Vector2( - n.y, n.x)
	var mid: = wing.get_center() + Vector2(n.x * wing.size.x * 0.5, n.y * wing.size.y * 0.5)
	var half_len: float = (wing.size.y if k < 2 else wing.size.x) * 0.5
	var lim: = half_len - CORNER_KEEP
	if lim < 0.0:
		return {}

	var steps: = int(floor(lim / 0.25))
	for i in range(0, steps * 2 + 1):
		var off: = float((i + 1) / 2) * 0.25 * (1.0 if i % 2 == 1 else -1.0)
		var at: = mid + t * off
		if not _mouth_ok(at, n):
			continue
		var line: = _exit_line(at, n, tr)
		if line.is_empty():
			continue
		var reach: = (line[line.size() - 1] - at).length()

		if mouths_fix and not _line_clear(at, n, t, reach):
			continue


		var strip: = _rect_around(at - n * ((WALL_T + INSET) * 0.5), t, EXIT_W, n, WALL_T + INSET)
		var cut: = _rect_around(at - n * ((WALL_T + INSET) * 0.5 - 0.15), t, EXIT_W, n, WALL_T + INSET + 0.3)
		return {"k": k, "n": n, "t": t, "at": at, "line": line, "reach": reach, "strip": strip, "cut": cut, 
			"out": Vector3(at.x + n.x * mouth_out(), - DEPTH, at.y + n.y * mouth_out()), 
			"in": Vector3(at.x - n.x * (WALL_T + INSET + MOUTH_IN), - DEPTH, at.y - n.y * (WALL_T + INSET + MOUTH_IN)), 
			"stroke": 0}
	return {}




func _line_clear(at: Vector2, n: Vector2, t: Vector2, reach: float) -> bool:
	var d: = 0.5
	while d <= reach + 0.01:
		for sg: float in [-1.0, 1.0]:
			var q: = at + n * d + t * (sg * (EXIT_W * 0.5 + NOTCH_CLEAR))
			for w: Rect2 in b.wings:
				if w.has_point(q):
					return false
		d += 0.5
	return true




func _mouth_ok(at: Vector2, n: Vector2) -> bool:
	var out: = at + n * 0.4
	for w: Rect2 in b.wings:
		if w.has_point(out):
			return false

	var door_keep: = DOOR_KEEP if b.get("hall") == null else DOOR_KEEP * 2.0
	for d in b.doors:
		var dp: = Vector2(d.pos.x, d.pos.z)
		if dp.distance_to(at) < door_keep:
			return false
	if game != null and game.get("arena") != null:
		for other in game.arena.buildings:
			if other == b or other.fallen:
				continue
			if (other.rect as Rect2).grow(EXIT_W * 0.5 + 0.3).has_point(out + n * 0.6):
				return false
	return true




func _exit_line(at: Vector2, n: Vector2, tr) -> PackedVector2Array:
	var last: = 0.0
	var d: = 1.2
	while d <= EXIT_OUT + 0.001:
		var q: = at + n * d
		if tr != null and tr.blocked_at(Vector3(q.x, 0.0, q.y), EXIT_W * 0.5 + 0.1):
			break
		last = d
		d += 0.3
	if last < EXIT_MIN:
		return PackedVector2Array()
	return PackedVector2Array([at + n * 0.1, at + n * minf(1.2, last), at + n * last])



static func _rect_around(c: Vector2, t: Vector2, across: float, n: Vector2, deep: float) -> Rect2:
	var hx: = absf(t.x) * across * 0.5 + absf(n.x) * deep * 0.5
	var hz: = absf(t.y) * across * 0.5 + absf(n.y) * deep * 0.5
	return Rect2(c - Vector2(hx, hz), Vector2(hx, hz) * 2.0)












static var hatch_keep_on: bool = not SpeedSwitch.old("hatchkeep")








static var ask_near_on: bool = not SpeedSwitch.old("houseask")

static var near_runs: = 0
static var near_armours: = 0
static var near_roads: = 0

static var _hatch_kept: = {}
static var _hatch_arena: = 0

static var hatch_searches: = 0
static var hatch_kept_hits: = 0







func _inside_solids(indexed: bool) -> Array[Rect2]:
	var solids: Array[Rect2] = []
	if game == null or game.get("arena") == null:
		return solids
	if indexed and game.arena.has_method("box_indices_in"):
		var near: Rect2 = (b.rect as Rect2).grow(0.3)
		var reach: Rect2 = cellar.grow(3.0)
		var all_boxes: Array = game.arena.boxes
		var ids: PackedInt32Array = game.arena.box_indices_in(near)
		ids.sort()
		var last: = -1
		for i in ids:

			if i == last:
				continue
			last = i
			var box: Dictionary = all_boxes[i]
			if box.get("dead", false):
				continue
			var c: Vector3 = box.center
			var s: Vector3 = box.size
			if not near.has_point(Vector2(c.x, c.z)) or s.x < 0.01 or s.z < 0.01:
				continue
			var sr: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)
			if big_on and not sr.intersects(reach):
				continue
			solids.append(sr)
		return solids
	for box in game.arena.boxes:
		if box.get("dead", false):
			continue
		var c: Vector3 = box.center
		var s: Vector3 = box.size
		if not b.rect.grow(0.3).has_point(Vector2(c.x, c.z)) or s.x < 0.01 or s.z < 0.01:
			continue
		var sr: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)

		if big_on and not sr.intersects(cellar.grow(3.0)):
			continue
		solids.append(sr)
	return solids






func _place_hatch() -> void :
	hatch = Vector3.INF
	var solids: Array[Rect2] = _inside_solids(hatch_keep_on)
	var doors: Array = []
	for d in b.doors:
		doors.append(Vector2(d.pos.x, d.pos.z))
	for r in b.rooms:
		for d in r.doors:
			doors.append(Vector2(d.pos.x, d.pos.z))
	var stairs: = Rect2()
	if b.has_upper:
		stairs = RoofWalk.well_of(b).grow(0.6)
		if stairs.size.x <= 0.0:
			stairs = Rect2(Vector2(b.stair_foot.x, b.stair_foot.z) - Vector2.ONE * 1.2, Vector2.ONE * 2.4)


	var hk = 0
	if hatch_keep_on:
		var arena_id: int = game.arena.get_instance_id() if game != null and game.get("arena") != null else 0
		if arena_id != _hatch_arena:
			_hatch_arena = arena_id
			_hatch_kept.clear()
		hk = b.get_instance_id() if b is Object else hash(b.rect)
		var kept: Array = _hatch_kept.get(hk, [])
		if kept.size() == 9 and kept[0] == solids and kept[1] == doors and kept[2] == stairs and kept[3] == cellar and kept[4] == wing:
			hatch_kept_hits += 1
			if kept[5]:
				hatch = kept[6]
				hatch_rect = kept[7]
				hatch_dir = kept[8]
			return
	hatch_searches += 1
	var best: = -1.0
	var inner: = cellar.grow(-0.15)
	for along_x: bool in [true, false]:
		var hx: float = (HATCH_L if along_x else HATCH_W) * 0.5
		var hz: float = (HATCH_W if along_x else HATCH_L) * 0.5
		var x: = inner.position.x + hx
		while x <= inner.end.x - hx + 0.001:
			var z: = inner.position.y + hz
			while z <= inner.end.y - hz + 0.001:
				var hr: = Rect2(x - hx, z - hz, hx * 2.0, hz * 2.0)

				var ok: = true
				for dp: Vector2 in doors:
					if _rect_gap(hr, dp) < HATCH_DOOR:
						ok = false
						break
				if ok and stairs.size.x > 0.0 and stairs.intersects(hr):
					ok = false
				var clear: = _clearance(hr, solids) if ok else 0.0
				if ok and clear < HATCH_CLEAR:
					ok = false

				var dir: = Vector2(1, 0) if along_x else Vector2(0, 1)
				var foot: = Vector2(x, z) - dir * (hx if along_x else hz) - dir * 0.6
				if ok and _clearance(Rect2(foot - Vector2.ONE * 0.35, Vector2.ONE * 0.7), solids) < 0.15:
					ok = false
				if ok and not cellar.has_point(foot):
					ok = false
				if ok:

					var score: = minf(clear, 2.5) - Vector2(x, z).distance_to(cellar.get_center()) * 0.002
					if score > best:
						best = score
						hatch = Vector3(x, 0.0, z)
						hatch_rect = hr
						hatch_dir = dir
				z += HATCH_STEP
			x += HATCH_STEP
	if hatch_keep_on:
		_hatch_kept[hk] = [solids, doors, stairs, cellar, wing, hatch != Vector3.INF, hatch, hatch_rect, hatch_dir]



func _clearance(r: Rect2, solids: Array[Rect2]) -> float:
	var g: = minf(minf(r.position.x - wing.position.x - WALL_T, wing.end.x - WALL_T - r.end.x), 
		minf(r.position.y - wing.position.y - WALL_T, wing.end.y - WALL_T - r.end.y))
	for s: Rect2 in solids:
		var dx: = maxf(maxf(s.position.x - r.end.x, r.position.x - s.end.x), 0.0)
		var dz: = maxf(maxf(s.position.y - r.end.y, r.position.y - s.end.y), 0.0)
		g = minf(g, sqrt(dx * dx + dz * dz))
		if g <= 0.0:
			return 0.0
	return g


static func _rect_gap(r: Rect2, p: Vector2) -> float:
	var dx: = maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0)
	var dz: = maxf(maxf(r.position.y - p.y, p.y - r.end.y), 0.0)
	return sqrt(dx * dx + dz * dz)



func _lay_berths() -> void :
	berths.clear()
	var long_x: = cellar.size.x >= cellar.size.y
	var lanes: Array[Rect2] = []
	for m: Dictionary in mouths:
		var inn: Vector3 = m. in 
		lanes.append(Rect2(Vector2(inn.x, inn.z) - Vector2.ONE * 1.0, Vector2.ONE * 2.0))
	lanes.append(hatch_rect.grow(0.7))
	for side: float in [-1.0, 1.0]:
		var s: = cellar.position.x + BERTH_IN
		var e: = cellar.end.x - BERTH_IN
		if not long_x:
			s = cellar.position.y + BERTH_IN
			e = cellar.end.y - BERTH_IN
		var u: = s
		while u <= e + 0.001:
			var p: = Vector2.ZERO
			if long_x:
				p = Vector2(u, cellar.get_center().y + side * (cellar.size.y * 0.5 - BERTH_IN))
			else:
				p = Vector2(cellar.get_center().x + side * (cellar.size.x * 0.5 - BERTH_IN), u)
			var free: = true
			for l: Rect2 in lanes:
				if l.has_point(p):
					free = false
					break
			if free:
				berths.append(Vector3(p.x, - DEPTH, p.y))
			u += BERTH_STEP














func _pick_stand() -> void :
	stand = Vector3.INF
	stand_side = -1
	var list: = stands()
	if not list.is_empty():
		var p: Vector2 = list[0][0]
		stand = Vector3(p.x, 0.0, p.y)
		stand_side = int(list[0][1])
		return
	var c: Vector2 = (b.rect as Rect2).get_center()
	stand = Vector3(c.x, 0.0, (b.rect as Rect2).end.y + 0.6 + SupplyNet.GRADE_W * 0.5 + 1.0)
	stand_side = 3





func stands() -> Array:
	var toward: = _source_dir()
	var used: = {}
	for m: Dictionary in mouths:
		used[int(m.k)] = true
	var order: Array = []
	for k in 4:
		var n: = _side_n(k)
		var score: = n.dot(toward) + (0.0 if used.has(k) else 4.0)
		order.append([score, k])
	order.sort_custom( func(a, c): return a[0] > c[0] or (a[0] == c[0] and a[1] < c[1]))
	var out: Array = []
	var taken: = {}
	for strict: bool in ([true, false] if stand_fix else [false]):
		for e: Array in order:
			var k: int = e[1]
			if taken.has(k):
				continue
			var p: = _stand_at(k, used.has(k))
			if _stand_ok(p, strict):
				taken[k] = true
				out.append([p, k])
	return out




func _stand_at(k: int, with_mouth: bool) -> Vector2:
	var n: = _side_n(k)
	var out: = 0.6 + SupplyNet.GRADE_W * 0.5 + 1.0
	if with_mouth:
		out += EXIT_OUT + 1.0
	var br: Rect2 = b.rect
	var face: Vector2 = br.get_center() + Vector2(n.x * br.size.x * 0.5, n.y * br.size.y * 0.5)
	return face + n * out




func set_stand(p: Vector2, k: int) -> void :
	stand = Vector3(p.x, 0.0, p.y)
	stand_side = k
	if fob != null and is_instance_valid(fob):
		var lay = fob.get("_lay")
		if lay is Dictionary and (lay as Dictionary).has("dropoff"):
			var c: Vector3 = fob.global_position
			(lay as Dictionary)["dropoff"] = [stand.x - c.x, 0.0, stand.z - c.z]



func _source_dir() -> Vector2:
	var net = fob.get("net") if fob != null else null
	var c: Vector2 = (b.rect as Rect2).get_center()
	var from: = Vector3.INF
	if net != null:
		var link = net.links.get(fob.get_instance_id()) if net.get("links") != null else null
		if link != null and link.get("to") != null and is_instance_valid(link.to):
			from = (link.to as Node3D).global_position
		elif net.get("gates") != null and team < net.gates.size():
			from = net.gates[team]
	if from == Vector3.INF:
		return Vector2(0, 1)
	var d: = Vector2(from.x, from.z) - c
	return d.normalized() if d.length() > 0.5 else Vector2(0, 1)






func _stand_ok(p: Vector2, strict: = false) -> bool:
	if game == null or game.get("arena") == null:
		return true
	var keep: = SupplyNet.HOUSE_CLEAR if strict else 2.2
	for other in game.arena.buildings:
		if other.fallen:
			continue
		if strict and other == b:
			continue
		if (other.rect as Rect2).grow(keep).has_point(p):
			return false
	if stand_fix:
		var net = game.get("supply")
		if net != null:
			for f in net.fobs:
				if not is_instance_valid(f) or f == fob or (f.get("house_b") != null and f.house_b == b):
					continue
				if (f.road_rect() as Rect2).grow(SupplyNet.GRADE_W * 0.5).has_point(p):
					return false
			for fac in net.facilities:
				if is_instance_valid(fac) and (fac.footprint_rect() as Rect2).grow(SupplyNet.BASE_CLEAR).has_point(p):
					return false

	var tr = game.get("trench")
	if tr != null and (tr.contains_point(Vector3(p.x, 0.0, p.y)) or tr._carve_near(Vector3(p.x, 0.0, p.y), 1.6)):
		return false
	return true





func layout() -> Dictionary:
	var c: = fob.global_position if fob != null else Vector3.ZERO
	var r: Rect2 = b.rect
	var h: = maxf(r.size.x, r.size.y) * 0.5
	return {
		"pad": 2.0 * h, 
		"dropoff": [stand.x - c.x, 0.0, stand.z - c.z], 


		"readout": [_feet()[0].x, _feet()[0].y + READOUT_UP, _feet()[0].z], 
		"canvas": "", 
		"roof_box": {}, 
		"west_fill": false, 
		"flag": {"x0": FobBunker.MAST_X + 0.06, "w": 1.55, "star": Game.faction_of(team) == Faction.Kind.RED, 
			"rifle": Game.faction_of(team) == Faction.Kind.REBELS}, 
		"stoves": [], 
		"shed": ["antenna"], 
		"dress": {}, 
		"boxes": [], 
		"openings": [], 
	}




func traffic_rect() -> Rect2:
	var r: Rect2 = b.rect
	var h: = maxf(r.size.x, r.size.y) * 0.5 + 1.0
	var c: = r.get_center()
	return Rect2(c - Vector2.ONE * h, Vector2.ONE * h * 2.0)




func road_rect() -> Rect2:
	return (b.rect as Rect2).grow(1.0)



func crew_points() -> Array:
	var out: Array = []
	var map = game.get("map") if game != null else null
	var tr = game.get("trench") if game != null else null
	var r: Rect2 = b.rect.grow(1.5)
	for k in 4:
		var a: = Vector2.ZERO
		var c: = Vector2.ZERO
		match k:
			0: a = r.position;c = Vector2(r.position.x, r.end.y)
			1: a = Vector2(r.end.x, r.position.y);c = r.end
			2: a = r.position;c = Vector2(r.end.x, r.position.y)
			_: a = Vector2(r.position.x, r.end.y);c = r.end
		var n: = int(floor(a.distance_to(c) / 1.6))
		for i in n + 1:
			var p: = a.lerp(c, (float(i) + 0.5) / float(n + 1))
			var q: = Vector3(p.x, 0.0, p.y)
			if map != null and ( not map.covers(q) or map.is_solid_world(q)):
				continue
			if tr != null and tr.contains_point(q):
				continue
			out.append(q)
	return out



func contains(p: Vector3, pad: = 0.0) -> bool:
	if b.rect.grow(pad).has_point(Vector2(p.x, p.z)):
		return true
	return below(p)



func below(p: Vector3) -> bool:
	if not raised or p.y > -0.55:
		return false
	var q: = Vector2(p.x, p.z)
	if cellar.grow(0.05).has_point(q):
		return true
	for m: Dictionary in mouths:
		if (m.strip as Rect2).has_point(q):
			return true
	return false



func nav_blocks() -> Array:
	if not raised or hatch == Vector3.INF or not hatch_open:
		return []
	return [{"at": Vector3(hatch.x, 0.0, hatch.z), "basis": Basis.IDENTITY, 
		"size": Vector3(hatch_rect.size.x + 0.3, 1.0, hatch_rect.size.y + 0.3)}]



func hatch_top() -> Vector3:
	var h: = (hatch_rect.size.x if absf(hatch_dir.x) > 0.5 else hatch_rect.size.y) * 0.5
	var p: = Vector2(hatch.x, hatch.z) - hatch_dir * (h + HATCH_TOP_OUT)
	return Vector3(p.x, 0.0, p.y)



func jump_from() -> Vector3:
	var h: = (hatch_rect.size.x if absf(hatch_dir.x) > 0.5 else hatch_rect.size.y) * 0.5
	var p: = Vector2(hatch.x, hatch.z) - hatch_dir * (h + 0.5)
	return Vector3(p.x, 0.0, p.y)



func hatch_foot() -> Vector3:
	var h: = (hatch_rect.size.x if absf(hatch_dir.x) > 0.5 else hatch_rect.size.y) * 0.5
	var p: = Vector2(hatch.x, hatch.z) - hatch_dir * (h - 0.45)
	return Vector3(p.x, - DEPTH, p.y)



func hatch_crest() -> Vector3:
	var h: = (hatch_rect.size.x if absf(hatch_dir.x) > 0.5 else hatch_rect.size.y) * 0.5
	var p: = Vector2(hatch.x, hatch.z) - hatch_dir * h
	return Vector3(p.x, 0.0, p.y)



func mouth_near(p: Vector3) -> Dictionary:
	var best: = {}
	var bd: = INF
	for m: Dictionary in mouths:
		var o: Vector3 = m.out
		var d: = Vector2(o.x - p.x, o.z - p.z).length()
		if d < bd:
			bd = d
			best = m
	return best








func dress(f: Node3D, structure: Node3D, sections: Dictionary) -> void :
	for name: String in sections.keys():
		if name == "mast" or name == "antenna":
			continue
		var node = sections[name]
		if node != null and is_instance_valid(node):
			node.queue_free()
		sections.erase(name)
	for child in structure.get_children():
		if child is MeshInstance3D and String(child.name).ends_with(Fob.SNOW_SUFFIX):
			var sec: = String(child.name).trim_suffix(Fob.SNOW_SUFFIX)
			if sec != "mast" and sec != "antenna":
				child.queue_free()

	var mast_foot: Vector3 = _feet()[0]
	var ant_foot: Vector3 = _feet()[1]
	var corners: = _corner_spots()
	var c0: = f.global_position


	var mk: = FobHouseDress.mast_scale(b)
	if sections.has("mast") and corners.size() > 0:
		var p: Vector3 = corners[0]
		var mast: = sections["mast"] as Node3D
		mast.scale = Vector3.ONE * mk
		mast.position = Vector3(p.x - c0.x, - Fob.STRUCTURE_LIFT, p.z - c0.z) - mast_foot * mk
		var ro: = mast.find_child("Ammo", true, false) as Node3D
		if ro != null and mk != 1.0 and ro.get_parent() == mast:
			ro.position = mast_foot + (ro.position - mast_foot) / mk
			ro.scale = Vector3.ONE / mk
	if sections.has("antenna"):
		if corners.size() > 1:
			var q: Vector3 = corners[1]
			(sections["antenna"] as Node3D).position = Vector3(q.x - c0.x, - Fob.STRUCTURE_LIFT, q.z - c0.z) - ant_foot
		else:

			(sections["antenna"] as Node3D).visible = false



	if FobHouseDress.on and FobHouseDress.big(b) and sections.has("mast") and corners.size() > 0:
		var spot: = _second_flag_spot(corners)
		if spot != Vector3.INF:
			var m2: = (sections["mast"] as Node3D).duplicate() as Node3D
			m2.name = "mast2"
			var readout: = m2.find_child("Ammo", true, false)
			if readout != null:
				m2.remove_child(readout)
				readout.free()
			structure.add_child(m2)
			m2.position = Vector3(spot.x - c0.x, - Fob.STRUCTURE_LIFT, spot.z - c0.z) - mast_foot * mk
			flags = 2
	structure.visible = false




static func chain_end(f) -> Vector3:
	if f != null and f.get("house") != null:
		return f.delivery_point()
	return f.global_position



const READOUT_UP: = 3.0
static func _feet() -> Array:
	var bake: = FobBunker.bake()
	var mast_foot: = Vector3(5.35, 1.842, -5.35)
	var ant_foot: = Vector3(-4.8, 1.837, 4.8)
	if bake.has("mast"):
		var m: Array = bake.mast
		mast_foot = Vector3(float(m[0]), float(m[1]), float(m[2]))
	if bake.has("antenna"):
		var a: Array = bake.antenna.at
		ant_foot = Vector3(float(a[0]), float(a[1]), float(a[2]))
	return [mast_foot, ant_foot]



var flags: = 1





func _mast_ok(p: Vector2) -> bool:
	if game == null or game.get("arena") == null:
		return true
	for other in game.arena.buildings:
		if other == b or other.fallen:
			continue
		if (other.rect as Rect2).grow(1.0).has_point(p):
			return false
	for w: Rect2 in b.wings:
		if w.grow(0.5).has_point(p):
			return false
	var plan = game.arena.get("plan")
	if plan != null and plan.has_method("rect_clear_of_roads")\
	and not _roads_clear(plan, Rect2(p - Vector2.ONE * 0.6, Vector2.ONE * 1.2), 0.2):
		return false
	var tr = game.get("trench")
	if tr != null and (tr.contains_point(Vector3(p.x, 0.0, p.y)) or tr._carve_near(Vector3(p.x, 0.0, p.y), 1.2)):
		return false
	return true






static func _roads_clear(plan, r: Rect2, pad: float) -> bool:
	if not ask_near_on or not plan.has_method("batch_begin") or bool(plan.get("_batch_on")):
		return plan.rect_clear_of_roads(r, pad)
	plan.batch_begin()
	var clear: bool = plan.rect_clear_of_roads(r, pad)
	plan.batch_end()
	near_roads += 1
	return clear



func _bound() -> Rect2:
	var out: Rect2 = b.rect
	var first: = true
	for w: Rect2 in b.wings:
		out = w if first else out.merge(w)
		first = false
	return out




func _others_near(reach: float) -> Array:
	var out: Array = []
	if game == null or game.get("arena") == null:
		return out
	var bound: = _bound().grow(reach)
	for other in game.arena.buildings:
		if other == b or other.fallen:
			continue
		if bound.intersects((other.rect as Rect2), true):
			out.append(other)
	return out





func _second_flag_spot(taken: Array) -> Vector3:
	var r: Rect2 = b.rect
	var c: = r.get_center()
	var raw: Array[Vector2] = [Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), 
		Vector2(r.position.x, r.end.y), Vector2(c.x, r.position.y), Vector2(r.end.x, c.y), Vector2(c.x, r.end.y), 
		Vector2(r.position.x, c.y)]
	var best: = Vector3.INF
	var best_d: = 6.0
	var first: Vector3 = taken[0]
	for q: Vector2 in raw:
		var out: = (q - c).normalized()
		var p2: = q + out * 1.1
		var p: = Vector3(p2.x, 0.0, p2.y)
		var good: = true
		for e: Vector3 in taken:
			if e.distance_to(p) < 3.0:
				good = false
		for m: Dictionary in mouths:
			if Vector2(m.at).distance_to(q) < 2.8:
				good = false
		for d in b.doors:
			if Vector2(d.pos.x, d.pos.z).distance_to(p2) < 2.4:
				good = false
		if stand != Vector3.INF and Vector2(stand.x, stand.z).distance_to(p2) < 3.5:
			good = false
		if good and not _mast_ok(p2):
			good = false
		if good and p.distance_to(first) > best_d:
			best_d = p.distance_to(first)
			best = p
	return best





func _corner_spots() -> Array:
	var r: Rect2 = b.rect
	var raw: = [Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), 
		Vector2(r.position.x, r.end.y)]
	var ok: Array = []
	for k in 4:
		var c: Vector2 = raw[k]
		var out: = (c - r.get_center()).normalized()
		var p: = c + out * 1.1
		var good: = true
		for m: Dictionary in mouths:
			if Vector2(m.at).distance_to(c) < 2.6:
				good = false
		for d in b.doors:
			if Vector2(d.pos.x, d.pos.z).distance_to(p) < 2.2:
				good = false
		if stand != Vector3.INF and Vector2(stand.x, stand.z).distance_to(p) < 3.5:
			good = false
		if good and not (_mast_ok(p) if FobHouseDress.on else _stand_ok(p)):
			good = false
		if good:
			ok.append(Vector3(p.x, 0.0, p.y))
	if ok.is_empty():
		var c: = r.get_center()
		return [Vector3(r.position.x - 1.0, 0.0, c.y), Vector3(r.end.x + 1.0, 0.0, c.y)]



	if FobHouseDress.on:
		ok.sort_custom( func(p: Vector3, q: Vector3) -> bool: return p.x + p.z > q.x + q.z + 0.01)
	if ok.size() == 1:
		return ok
	var first: Vector3 = ok[0]
	var far: Vector3 = ok[1]
	for p: Vector3 in ok:
		if p.distance_to(first) > far.distance_to(first):
			far = p
	return [first, far]





func _stroke_of(k: int) -> int:
	var tr = game.get("trench") if game != null else null
	if tr == null or k >= mouths.size():
		return 0
	var line: PackedVector2Array = mouths[k].line
	for id: int in tr.strokes:
		var s = tr.strokes[id]
		if s.line.size() < 2:
			continue
		if s.line[0].distance_squared_to(line[0]) < 0.0001 and s.line[1].distance_squared_to(line[1]) < 0.0001:
			return id
	return 0



func _plan(k: int, tr) -> int:
	if k >= mouths.size() or _dug[k] == 1:
		return 0
	_dug[k] = 1
	if tr == null or tr.get("runs") == null or _stroke_of(k) != 0:
		return 0
	var m: Dictionary = mouths[k]
	var n: Vector2 = m.n
	return int(tr.plan_stroke(m.line, FrontWorks.Kind.COMMS, Vector2( - n.y, n.x), team, {"fob_trench": true}))




func step(frac: float) -> void :
	if Net.puppet() or why != "":
		return
	var tr = game.get("trench") if game != null else null
	for k in mouths.size():
		if _dug[k] == 0 and frac >= (float(k) + 1.0) / 3.0:
			var id: = _plan(k, tr)
			if id != 0:
				tr.dig_stroke_now(id)
			return



func finish_trench() -> bool:
	var tr = game.get("trench") if game != null else null
	var ids: Array = []
	for k in mouths.size():
		var id: = _plan(k, tr)
		if id != 0:
			ids.append(id)
	if ids.is_empty():
		return false

	if NetWorks.outer(game) and Net.role == Net.Role.HOST:
		for id: int in ids:
			tr.dig_stroke_now(id)
		return false
	if ReplayRec.solo and NetWorks.outer(game):
		for id: int in ids:
			NetWorks.note(game, [NetWorks.Ev.DIGSTROKE, id, true, PackedInt32Array()])
	return bool(tr.dig_strokes_now(ids, false))



func show_build(frac: float) -> void :
	if _bags.is_empty():
		_lay_bags()
	var want: = int(floor(clampf(frac, 0.0, 1.0) * float(_bag_count)))
	var left: = want
	for mmi: MultiMeshInstance3D in _bags:
		var mm: = mmi.multimesh
		var k: = mini(left, mm.instance_count)
		mm.visible_instance_count = k
		left -= k




func raise() -> void :
	if raised or why != "":
		return
	raised = true
	b.fob_owner = fob


	var prof: bool = game != null and game.has_method("_prof_begin")
	var tp: int = game._prof_begin() if prof else 0
	_carve()
	_build_body()
	if prof:
		game._prof_end(&"hf_body", tp)
		tp = game._prof_begin()
	_build_cellar()
	_build_floor()
	if prof:
		game._prof_end(&"hf_cellar", tp)
		tp = game._prof_begin()
	show_build(1.0)
	if prof:
		game._prof_end(&"hf_show", tp)
		tp = game._prof_begin()
	_register_bags()
	_armour()
	if prof:
		game._prof_end(&"hf_bags", tp)
		tp = game._prof_begin()

	FobHouseDress.build(self)
	if prof:
		game._prof_end(&"hf_dress", tp)
	if not all.has(self):
		all.append(self)
	BasementWalk.any = true


func _carve() -> void :
	var tr = game.get("trench") if game != null else null
	if tr == null:
		return
	_carves.clear()
	_carves.append(cellar)
	for m: Dictionary in mouths:
		_carves.append(m.cut)
	for c: Rect2 in _carves:
		if not tr.carves.has(c):
			tr.carves.append(c)




func _build_body() -> void :
	_body = StaticBody3D.new()
	_body.name = "HouseFobBody"
	_body.collision_layer = Soldier.LAYER_WORLD
	_body.collision_mask = 0
	game.arena.add_child(_body)

	var top: = - PLANK_T * 0.5
	for r: Rect2 in _minus(cellar, hatch_rect):
		_shape(r, top, PLANK_T)

	_shape(hatch_rect, top, PLANK_T)
	for m: Dictionary in mouths:
		_shape(m.cut, top, PLANK_T)

	var all_r: = cellar
	for m: Dictionary in mouths:
		all_r = all_r.merge(m.cut)
	_shape(all_r.grow(0.1), - DEPTH - 0.15, 0.3)

	var wt: = 0.25
	var sides: = [Rect2(cellar.position.x - wt, cellar.position.y - wt, cellar.size.x + 2.0 * wt, wt), 
		Rect2(cellar.position.x - wt, cellar.end.y, cellar.size.x + 2.0 * wt, wt), 
		Rect2(cellar.position.x - wt, cellar.position.y, wt, cellar.size.y), 
		Rect2(cellar.end.x, cellar.position.y, wt, cellar.size.y)]
	for s: Rect2 in sides:
		var parts: Array[Rect2] = [s]
		for m: Dictionary in mouths:
			var next: Array[Rect2] = []
			for p: Rect2 in parts:
				next.append_array(_minus(p, (m.cut as Rect2)))
			parts = next
		for p: Rect2 in parts:
			_shape(p, - DEPTH * 0.5, DEPTH)

	for m: Dictionary in mouths:
		var n: Vector2 = m.n
		var t: Vector2 = m.t
		var at: Vector2 = Vector2(m.at) - n * (WALL_T + INSET)
		_shape(_rect_around(at, t, EXIT_W, n, 0.06), - DEPTH * 0.5, DEPTH)


func _shape(r: Rect2, cy: float, h: float) -> void :
	if r.size.x < 0.01 or r.size.y < 0.01:
		return
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(r.size.x, h, r.size.y)
	cs.shape = bs
	cs.position = Vector3(r.get_center().x, cy, r.get_center().y)
	_body.add_child(cs)



static func _minus(r: Rect2, hole: Rect2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var h: = r.intersection(hole)
	if h.size.x <= 0.0 or h.size.y <= 0.0:
		out.append(r)
		return out
	if h.position.y > r.position.y:
		out.append(Rect2(r.position.x, r.position.y, r.size.x, h.position.y - r.position.y))
	if h.end.y < r.end.y:
		out.append(Rect2(r.position.x, h.end.y, r.size.x, r.end.y - h.end.y))
	if h.position.x > r.position.x:
		out.append(Rect2(r.position.x, h.position.y, h.position.x - r.position.x, h.size.y))
	if h.end.x < r.end.x:
		out.append(Rect2(h.end.x, h.position.y, r.end.x - h.end.x, h.size.y))
	return out



static var _dry_bags: ShaderMaterial = null
static var _dry_bags_winter: = false
static func _indoor_bags() -> ShaderMaterial:
	if _dry_bags == null or _dry_bags_winter != StructureMat.winter:
		_dry_bags = TrenchBags.material().duplicate() as ShaderMaterial
		_dry_bags.set_shader_parameter("snow", 0.0)
		_dry_bags_winter = StructureMat.winter
	return _dry_bags





static var _dry: = {}
static func _indoors(key: String) -> Material:
	var src: ShaderMaterial = StructureMat.mat(key)
	var have = _dry.get(src.get_instance_id())
	if have != null:
		return have
	var m: = src.duplicate() as ShaderMaterial
	m.set_shader_parameter("snow", 0.0)
	_dry[src.get_instance_id()] = m
	return m





func _build_cellar() -> void :
	_cellar_node = Node3D.new()
	_cellar_node.name = "HouseFobCellar"
	game.arena.add_child(_cellar_node)
	var plank: = _indoors("plank")
	var beam: = _indoors("beam")
	var canvas: = _indoors("canvas_flat")
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(int(round(cellar.position.x * 10.0)), int(round(cellar.position.y * 10.0))))

	var long_x: = cellar.size.x >= cellar.size.y
	var run: = cellar.size.x if long_x else cellar.size.y
	var across: = cellar.size.y if long_x else cellar.size.x


	var u: = FLOOR_IN
	var i: = 0
	while u < run - FLOOR_IN - 0.05:
		var w: = minf(0.24, run - FLOOR_IN - u)
		var lift: = rng.randf_range(0.0, 0.012) + float(i % 2) * 0.003
		var c: = Vector3.ZERO
		var s: = Vector3.ZERO
		if long_x:
			c = Vector3(cellar.position.x + u + w * 0.5, - DEPTH + 0.025 + lift, cellar.get_center().y)
			s = Vector3(w - 0.02, 0.05, across - 2.0 * FLOOR_IN)
		else:
			c = Vector3(cellar.get_center().x, - DEPTH + 0.025 + lift, cellar.position.y + u + w * 0.5)
			s = Vector3(across - 2.0 * FLOOR_IN, 0.05, w - 0.02)
		_mesh_box(c, s, plank)
		u += w
		i += 1

	_mesh_box(Vector3(cellar.get_center().x, - DEPTH - 0.03, cellar.get_center().y), 
		Vector3(cellar.size.x + 0.04, 0.04, cellar.size.y + 0.04), beam)

	var top: = - PLANK_T - 0.02
	var sides: = [[Vector2(cellar.position.x, cellar.position.y), Vector2(cellar.end.x, cellar.position.y), Vector2(0, 1)], 
		[Vector2(cellar.position.x, cellar.end.y), Vector2(cellar.end.x, cellar.end.y), Vector2(0, -1)], 
		[Vector2(cellar.position.x, cellar.position.y), Vector2(cellar.position.x, cellar.end.y), Vector2(1, 0)], 
		[Vector2(cellar.end.x, cellar.position.y), Vector2(cellar.end.x, cellar.end.y), Vector2(-1, 0)]]
	for si in sides.size():
		var sd: Array = sides[si]

		var foot: = - DEPTH - (0.004 if si < 2 else 0.006)
		var head: = top - (0.0 if si < 2 else 0.002)
		var a: Vector2 = sd[0]
		var e: Vector2 = sd[1]
		var inward: Vector2 = sd[2]
		var len: = a.distance_to(e)
		var dir: = (e - a) / maxf(len, 0.001)
		var v: = 0.0
		var j: = 0
		while v < len - 0.05:
			var w: = minf(0.22 + rng.randf_range(-0.02, 0.03), len - v)
			var mid: = a + dir * (v + w * 0.5)
			var blocked: = false
			for m: Dictionary in mouths:
				if (m.cut as Rect2).grow(0.02).has_point(mid - inward * 0.1):
					blocked = true
					break
			if not blocked:
				var bt: = 0.035 + float(j % 3) * 0.004
				var c3: = Vector3(mid.x + inward.x * bt * 0.5, (foot + head) * 0.5, mid.y + inward.y * bt * 0.5)
				var s3: = Vector3(absf(dir.x) * (w - 0.015) + absf(inward.x) * bt, head - foot, 
					absf(dir.y) * (w - 0.015) + absf(inward.y) * bt)
				_mesh_box(c3, s3, plank)
			v += w
			j += 1

	for cx in [cellar.position.x + 0.09, cellar.end.x - 0.09]:
		for cz in [cellar.position.y + 0.09, cellar.end.y - 0.09]:
			_mesh_box(Vector3(cx, ( - DEPTH - 0.008 + top - 0.004) * 0.5, cz), Vector3(0.14, top - 0.004 + DEPTH + 0.008, 0.14), beam)

	for m: Dictionary in mouths:
		var n: Vector2 = m.n
		var t: Vector2 = m.t
		var edge: Vector2 = Vector2(m.at) - n * (WALL_T + INSET)
		for sg: float in [-1.0, 1.0]:
			var p: = edge + t * sg * (EXIT_W * 0.5 + 0.07)
			_mesh_box(Vector3(p.x, ( - DEPTH - 0.012 + top - 0.008) * 0.5, p.y), Vector3(0.13, top - 0.008 + DEPTH + 0.012, 0.13), beam)
		var lin: = Vector3(edge.x, top - 0.068, edge.y)
		_mesh_box(lin, Vector3(absf(t.x) * (EXIT_W + 0.3) + absf(n.x) * 0.14, 0.14, 
			absf(t.y) * (EXIT_W + 0.3) + absf(n.y) * 0.14), beam)
		var cur: = edge + n * 0.05
		_mesh_box(Vector3(cur.x, ( - DEPTH - 0.02 + top - 0.141) * 0.5, cur.y), 
			Vector3(absf(t.x) * EXIT_W + absf(n.x) * 0.03, top - 0.141 + DEPTH + 0.02, absf(t.y) * EXIT_W + absf(n.y) * 0.03), canvas)

		var inner_end: = edge
		var outer_end: Vector2 = Vector2(m.at) + n * 0.25
		var mid2: = (inner_end + outer_end) * 0.5
		var deep: = inner_end.distance_to(outer_end)
		for sg: float in [-1.0, 1.0]:
			var p2: = mid2 + t * sg * (EXIT_W * 0.5 + 0.02)
			_mesh_box(Vector3(p2.x, ( - DEPTH - 0.016 + top - 0.012) * 0.5, p2.y), 
				Vector3(absf(n.x) * deep + absf(t.x) * 0.04, top - 0.012 + DEPTH + 0.016, absf(n.y) * deep + absf(t.y) * 0.04), plank)

	FobCellarDress.build(self)


func _mesh_box(c: Vector3, s: Vector3, mat: Material) -> void :
	if not _batch.has(mat):
		_batch[mat] = []
	(_batch[mat] as Array).append(Transform3D(Basis.IDENTITY.scaled(s.max(Vector3.ONE * 0.001)), c))




var _batch: = {}
func _flush_batch() -> void :
	for mat in _batch:
		var xs: Array = _batch[mat]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = Arena.unit_box()
		mm.instance_count = xs.size()
		for i in xs.size():
			mm.set_instance_transform(i, xs[i])
		var mmi: = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = mat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_cellar_node.add_child(mmi)
	_batch.clear()




func _build_floor() -> void :
	var src_mat: Material = null
	for p in b.parts:
		if not (p is MeshInstance3D) or not is_instance_valid(p):
			continue
		var mi: = p as MeshInstance3D
		if not Arena.is_box_mesh(mi) or not mi.visible:
			continue
		var bs: = Arena.box_mesh_size(mi)
		if absf(bs.y - 0.08) > 0.005 or absf(mi.position.y - 0.04) > 0.01:
			continue
		var r: = Rect2(mi.position.x - bs.x * 0.5, mi.position.z - bs.z * 0.5, bs.x, bs.z)
		if not r.grow(0.05).encloses(hatch_rect):
			continue
		src_mat = mi.material_override
		mi.visible = false
		_floor_hidden.append(mi)
		for piece: Rect2 in _minus(r, hatch_rect):
			var pm: = Arena.box_mesh_instance(Vector3(piece.size.x, 0.08, piece.size.y), 
				Vector3(piece.get_center().x, 0.04, piece.get_center().y))
			pm.material_override = src_mat
			pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			game.arena.add_child(pm)
			_floor.append(pm)



	for part in (b.inside_parts as Array).duplicate():
		if not (part is MeshInstance3D) or not is_instance_valid(part):
			continue
		var fm: = part as MeshInstance3D
		if not Arena.is_box_mesh(fm):
			continue
		var fs: = Arena.box_mesh_size(fm)
		var fy: = fm.position.y
		if fs.y > 0.02 or fy < 0.06 or fy > 0.13:
			continue
		var fr: = Rect2(fm.position.x - fs.x * 0.5, fm.position.z - fs.z * 0.5, fs.x, fs.z)
		if not fr.intersects(hatch_rect.grow(0.02)):
			continue
		var was_shown: = fm.visible
		fm.visible = false
		(b.inside_parts as Array).erase(fm)
		_floor_hidden.append(fm)
		if fy > HouseInside.FLOOR_TOP + 0.012:
			continue
		for piece: Rect2 in _minus(fr, hatch_rect):
			var pm: = Arena.box_mesh_instance(Vector3(piece.size.x, fs.y, piece.size.y), 
				Vector3(piece.get_center().x, fy, piece.get_center().y))
			pm.material_override = fm.material_override
			pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pm.visible = was_shown

			if fm.has_meta(&"room_floor"):
				pm.set_meta(&"room_floor", fm.get_meta(&"room_floor"))
			game.arena.add_child(pm)
			(b.inside_parts as Array).append(pm)
			b.parts.append(pm)
	var beam: = _indoors("beam")
	var plank: = _indoors("plank")


	if _floor_hidden.is_empty() and (b.get("block") != null or b.get("hall") != null):
		for piece: Rect2 in _minus(cellar.grow(-0.03), hatch_rect):
			var pm: = Arena.box_mesh_instance(Vector3(piece.size.x, 0.044, piece.size.y), 
				Vector3(piece.get_center().x, 0.028, piece.get_center().y))
			pm.material_override = plank
			pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			game.arena.add_child(pm)
			_floor.append(pm)
		var hole: = Arena.box_mesh_instance(Vector3(hatch_rect.size.x - 0.03, 0.03, hatch_rect.size.y - 0.03), 
			Vector3(hatch.x, 0.036, hatch.z))
		hole.material_override = _indoors("dark")
		hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		game.arena.add_child(hole)
		_floor.append(hole)

	var hr: = hatch_rect.grow(-0.01)
	var fw: = 0.09
	for r: Rect2 in [Rect2(hr.position.x - fw, hr.position.y - fw, hr.size.x + 2.0 * fw, fw), 
			Rect2(hr.position.x - fw, hr.end.y, hr.size.x + 2.0 * fw, fw), 
			Rect2(hr.position.x - fw, hr.position.y, fw, hr.size.y), 
			Rect2(hr.end.x, hr.position.y, fw, hr.size.y)]:
		var fm: = Arena.box_mesh_instance(Vector3(r.size.x, 0.11, r.size.y), Vector3(r.get_center().x, 0.055, r.get_center().y))
		fm.material_override = beam
		game.arena.add_child(fm)
		_floor.append(fm)

	var far: = Vector2(hatch.x, hatch.z) + hatch_dir * ((hr.size.x if absf(hatch_dir.x) > 0.5 else hr.size.y) * 0.5 + 0.62)
	var lid_s: = Vector3(hr.size.x if absf(hatch_dir.x) < 0.5 else 1.0, 0.05, hr.size.y if absf(hatch_dir.x) > 0.5 else 1.0)
	var lm: = Arena.box_mesh_instance(lid_s, Vector3(far.x, 0.105, far.y))
	lm.material_override = plank
	game.arena.add_child(lm)
	_floor.append(lm)

	var foot: = hatch_foot()
	for k in 2:
		var tread: = Vector3(foot.x - hatch_dir.x * 0.42, - DEPTH + 0.38 + float(k) * 0.36, foot.z - hatch_dir.y * 0.42)
		_mesh_box(tread, Vector3(absf(hatch_dir.y) * 0.7 + absf(hatch_dir.x) * 0.06, 0.05, 
			absf(hatch_dir.x) * 0.7 + absf(hatch_dir.y) * 0.06), beam)
	_flush_batch()



func floor_nodes() -> Array:
	return _floor





func _lay_bags() -> void :
	var meshes: = TrenchBags.meshes()

	if big_on and (b.get("block") != null or b.get("hall") != null or (b.rect as Rect2).size.x + (b.rect as Rect2).size.y > 34.0):
		meshes = TrenchBags.meshes_lite()
	if meshes.is_empty():
		return
	var mat: = TrenchBags.material()
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(int(round(b.rect.position.x * 10.0)), int(round(b.rect.position.y * 10.0)))) ^ 23505
	var by_shape: Array = []
	for _s in meshes.size():
		by_shape.append([])
	for seg: Array in _outside_runs():
		var a: Vector2 = seg[0]
		var e: Vector2 = seg[1]
		var n: Vector2 = seg[2]
		var len: = a.distance_to(e)
		if len < 0.4:
			continue
		var dir: = (e - a) / len
		var yaw: = atan2( - dir.y, dir.x)
		for course in BAG_COURSES:
			var y: = float(course) * (TrenchBags.HEIGHT - 0.005)
			var u: = (TrenchBags.LEN * 0.5) * float(course % 2)
			while u + TrenchBags.LEN * 0.5 <= len:
				var at: = a + dir * (u + TrenchBags.LEN * 0.5)

				if course == BAG_COURSES - 1 and rng.randf() < 0.22:
					u += TrenchBags.LEN * rng.randf_range(0.98, 1.06)
					continue
				var off: = TrenchBags.WIDTH * 0.5 + BAG_OUT + rng.randf_range(-0.015, 0.03)
				var p: = Vector3(at.x + n.x * off, y, at.y + n.y * off)
				_bag_top = maxf(_bag_top, y + TrenchBags.HEIGHT)
				var basis: = Basis(Vector3.UP, yaw + rng.randf_range(-0.07, 0.07))\
				* Basis(Vector3.RIGHT, rng.randf_range(-0.03, 0.03))
				basis = basis.scaled(Vector3(rng.randf_range(0.95, 1.04), rng.randf_range(0.92, 1.04), rng.randf_range(0.95, 1.05)))
				(by_shape[rng.randi() % meshes.size()] as Array).append(Transform3D(basis, p))
				u += TrenchBags.LEN * rng.randf_range(0.98, 1.06)



		if FobHouseDress.on:
			for end in 2:
				var corner: Vector2 = a if end == 0 else e
				var inward: Vector2 = dir if end == 0 else - dir
				if not _wall_ends(corner, - inward, n):
					continue
				for extra in 4:
					var pier_course: = BAG_COURSES + extra
					var reach: = minf(1.62 - 0.4 * float(extra), len)
					if reach < TrenchBags.LEN + 0.05 or _window_by(corner, inward, n, reach + 0.25):
						break
					var py: = float(pier_course) * (TrenchBags.HEIGHT - 0.005)
					var pu: = (TrenchBags.LEN * 0.5) * float(pier_course % 2)
					while pu + TrenchBags.LEN <= reach + 0.02:
						var pat: = corner + inward * (pu + TrenchBags.LEN * 0.5)
						var poff: = TrenchBags.WIDTH * 0.5 + BAG_OUT + rng.randf_range(-0.015, 0.04)
						_pier_top = maxf(_pier_top, py + TrenchBags.HEIGHT)
						var pbasis: = Basis(Vector3.UP, yaw + rng.randf_range(-0.09, 0.09))\
						* Basis(Vector3.RIGHT, rng.randf_range(-0.04, 0.04))
						pbasis = pbasis.scaled(Vector3(rng.randf_range(0.95, 1.04), rng.randf_range(0.92, 1.04), rng.randf_range(0.95, 1.05)))
						(by_shape[rng.randi() % meshes.size()] as Array).append(
							Transform3D(pbasis, Vector3(pat.x + n.x * poff, py, pat.y + n.y * poff)))
						pu += TrenchBags.LEN * rng.randf_range(0.98, 1.06)
	_bag_count = 0
	for s in meshes.size():
		var xs: Array = by_shape[s]
		if xs.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[s]
		mm.instance_count = xs.size()
		for i in xs.size():
			mm.set_instance_transform(i, xs[i])
		mm.visible_instance_count = 0
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "HouseFobBags%d" % s
		mmi.multimesh = mm
		mmi.material_override = mat
		game.arena.add_child(mmi)
		_bags.append(mmi)
		_bag_count += xs.size()



var _pier_top: = 0.0




func _wall_ends(corner: Vector2, on_past: Vector2, n: Vector2) -> bool:
	var q: = corner + on_past * 0.35 - n * 0.2
	for w: Rect2 in b.wings:
		if w.has_point(q):
			return false
	return true



func _window_by(corner: Vector2, inward: Vector2, n: Vector2, reach: float) -> bool:
	for w in b.windows:
		if w.pos.y > 0.5:
			continue
		var d: Vector2 = Vector2(w.pos.x, w.pos.z) - corner
		if absf(d.dot(n)) < BuildingGen.WALL_T + 0.2 and d.dot(inward) > -0.3\
		and d.dot(inward) < reach + BuildingGen.WINDOW_W * 0.5:
			return true
	return false





func _outside_runs() -> Array:
	var out: Array = []


	var others: Array = []
	if game != null and game.get("arena") != null:
		if ask_near_on:
			others = _others_near(0.7)
			near_runs += 1
		else:
			others = game.arena.buildings
	for w: Rect2 in b.wings:
		var sides: = [[Vector2(w.position.x, w.position.y), Vector2(w.end.x, w.position.y), Vector2(0, -1)], 
			[Vector2(w.position.x, w.end.y), Vector2(w.end.x, w.end.y), Vector2(0, 1)], 
			[Vector2(w.position.x, w.position.y), Vector2(w.position.x, w.end.y), Vector2(-1, 0)], 
			[Vector2(w.end.x, w.position.y), Vector2(w.end.x, w.end.y), Vector2(1, 0)]]
		for sd: Array in sides:
			var a: Vector2 = sd[0]
			var e: Vector2 = sd[1]
			var n: Vector2 = sd[2]
			var len: = a.distance_to(e)
			var dir: = (e - a) / maxf(len, 0.001)

			var keep: = PackedByteArray()
			var steps: = int(ceil(len / 0.1))
			keep.resize(steps)
			for i in steps:
				var mid: = a + dir * ((float(i) + 0.5) * len / float(steps))
				keep[i] = 1 if _bag_ok(mid, n, others) else 0
			var run_s: = -1
			for i in steps + 1:
				var k: int = keep[i] if i < steps else 0
				if k == 1 and run_s < 0:
					run_s = i
				elif k == 0 and run_s >= 0:
					var p0: = a + dir * (float(run_s) * len / float(steps))
					var p1: = a + dir * (float(i) * len / float(steps))
					out.append([p0, p1, n])
					run_s = -1
	return out


func _bag_ok(at: Vector2, n: Vector2, others: Array) -> bool:
	var out: = at + n * 0.25
	for w: Rect2 in b.wings:
		if w.grow(-0.01).has_point(out):
			return false


	var door_half: = BuildingGen.DOOR_W * 0.5 + BAG_DOOR
	if mouths_fix and b.get("block") != null:


		door_half = 2.4
	elif mouths_fix and b.get("hall") != null:
		door_half = 3.6
	for d in b.doors:
		var dp: = Vector2(d.pos.x, d.pos.z)
		if dp.distance_to(at) < door_half:
			return false



	var mouth_half: = EXIT_W * 0.5 + BAG_MOUTH
	if mouths_fix and (b.get("block") != null or b.get("hall") != null):
		mouth_half = EXIT_W * 0.5 + 0.95
	for m: Dictionary in mouths:
		if Vector2(m.at).distance_to(at) < mouth_half:
			return false

	for other in others:
		if other == b or other.fallen:
			continue
		if (other.rect as Rect2).grow(0.1).has_point(at + n * 0.5):
			return false
	return true




func _register_bags() -> void :
	if game == null or game.get("arena") == null:
		return
	var h: = float(BAG_COURSES) * TrenchBags.HEIGHT
	var depth: = TrenchBags.WIDTH + 0.06
	var patch: = Rect2()
	for seg: Array in _outside_runs():
		var a: Vector2 = seg[0]
		var e: Vector2 = seg[1]
		var n: Vector2 = seg[2]
		var len: = a.distance_to(e)
		if len < 0.4:
			continue
		var mid: = (a + e) * 0.5 + n * (depth * 0.5 + BAG_OUT)
		var size: = Vector3(absf(e.x - a.x) + absf(n.x) * depth, h, absf(e.y - a.y) + absf(n.y) * depth)
		var id: int = game.arena.add_box(Vector3(mid.x, 0.0, mid.y), size, TrenchBags.material(), {
			"dress": false, "walk": true, "slots": false, "fixed": false, "frail": true, "rammable": true, 
			"draw": false})
		if id >= 0:
			_bag_boxes.append(id)
			var r: = Rect2(mid.x - size.x * 0.5, mid.y - size.z * 0.5, size.x, size.z)
			patch = r if patch.size.x <= 0.0 else patch.merge(r)



func _armour() -> void :
	for box: Dictionary in _to_armour(ask_near_on):
		box["armour"] = Fortification.WALL_ARMOUR
		_armoured.append(box)
	var frames = game.arena.get("frames")
	if frames != null:
		for f in frames:
			if f != null and f.get("building") == b:
				_frame = f
				f.fail_at = FAIL_AT
				break






func _to_armour(near: bool) -> Array:
	var out: Array = []
	var arena = game.arena
	if near and arena.has_method("box_indices_in"):
		var ids: PackedInt32Array = arena.box_indices_in(_bound().grow(0.5))
		ids.sort()
		var last: = -1
		for i in ids:
			if i == last:
				continue
			last = i
			if _armours(arena.boxes[i]):
				out.append(arena.boxes[i])
		near_armours += 1
		return out
	for box in arena.boxes:
		if _armours(box):
			out.append(box)
	return out


func _armours(box: Dictionary) -> bool:
	if box.get("dead", false) or float(box.get("armour", 1.0)) > 1.0:
		return false
	var c: Vector3 = box.center
	return b.contains(Vector3(c.x, 0.0, c.z), 0.4) and bool(box.get("dress", true))






func on_fallen() -> void :
	if fallen:
		return

	FobHouseDress.set_hidden(self, false)
	FobHouseDress.clear(self)
	fallen = true
	hatch_open = false
	for n in _floor:
		if is_instance_valid(n):
			n.queue_free()
	_floor.clear()
	_floor_hidden.clear()
	_unarmour()




func release() -> void :
	if b != null and b.get("fob_owner") == fob:
		b.fob_owner = null
	_unarmour()
	FobHouseDress.restore_banks(self)


func _unarmour() -> void :
	for box in _armoured:
		if box != null and typeof(box) == TYPE_DICTIONARY:
			box["armour"] = 1.0
	_armoured.clear()
	if _frame != null:
		_frame.fail_at = BuildingFrame.FAIL_AT
		_frame = null



static var _game: Node = null
static func reset(g: Node = null) -> void :
	all.clear()
	_plans.clear()
	_game = g
	BasementWalk.reset()

	if g != null and UserArgs.args.has("--nettest-housefob") and not g.has_meta("house_fob_test"):
		g.set_meta("house_fob_test", true)
		var t: Node = (load("res://tools/net_house_fob_test.gd") as GDScript).new()
		t.set("game", g)
		g.add_child.call_deferred(t)








const AI_REACH: = 38.0
static func ai_pick(net, team: int, at: Vector3) -> Vector3:
	if not enabled or net == null or net.game == null or net.game.get("arena") == null:
		return at
	if site_of(net.game, at) != null:
		return at
	var best = null
	var bd: = AI_REACH
	var flat: = Vector3(at.x, 0.0, at.z)
	for building in net.game.arena.buildings:
		if not eligible(building):
			continue
		var c2: Vector2 = (building.rect as Rect2).get_center()
		var d: = Vector3(c2.x, 0.0, c2.y).distance_to(flat)
		if d >= bd:
			continue
		if net.balance(team) < price_for(building, net.fob_price(team)):
			continue
		if placement_error(net, building, team) != "":
			continue
		best = building
		bd = d
	if best == null:
		return at
	var bc: Vector2 = (best.rect as Rect2).get_center()
	return Vector3(bc.x, 0.0, bc.y)





static func ai_first(side: int, sites: Array, centre: Vector2, r: float) -> Array:
	if not enabled or _game == null or not is_instance_valid(_game) or _game.get("arena") == null:
		return sites
	var houses: Array = []
	for building in _game.arena.buildings:
		if not eligible(building):
			continue
		var c2: Vector2 = (building.rect as Rect2).get_center()
		if c2.distance_to(centre) > r:
			continue
		var p = plan_for(_game, building, side)
		if p.why != "":
			continue
		houses.append(c2)
	if houses.is_empty():
		return sites
	houses.sort_custom( func(a: Vector2, c: Vector2) -> bool: return a.distance_squared_to(centre) < c.distance_squared_to(centre))
	houses.append_array(sites)
	return houses




static func floor_y_at(p: Vector3) -> float:
	for h in all:
		if h.raised and (h.b.rect as Rect2).has_point(Vector2(p.x, p.z)):
			return 0.0
	return INF




static func lidded(r: Rect2) -> bool:
	for h in all:
		if (h._carves as Array).has(r):
			return true
	return false




static func vault_top(path: PackedVector3Array, from: int, top: int) -> int:
	if not vault_stop_on or all.is_empty():
		return top
	for k in range(from, top + 1):
		if house_below(path[k]) != null:
			if not TickCrew.phase or TickCrew.tally(&"FobHouse.vault_stops"):
				vault_stops += 1
			return k - 1
	return top



static func house_below(p: Vector3):
	if p.y > -0.55:
		return null
	for h in all:
		if h.below(p):
			return h
	return null



static func house_at(p: Vector3):
	for h in all:
		if not h.fallen and h.raised and h.contains(p, 0.05):
			return h
	return null
