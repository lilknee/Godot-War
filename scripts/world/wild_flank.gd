class_name WildFlank
extends RefCounted





























static var off: bool = UserArgs.args.has("--nowildflank")




const WORD: = "CITY AND WORKS"
const CODE: = "W2-1C1I0T-R0H0W1-FW-4242"


const SHARE: = 0.275
const FLANK_MIN: = 330.0

const RIVER_IN: = 0.105
const RIVER_MIN: = 135.0


const VALLEY: = 34.0


const STEP: = 14.0
const PAST: = 500.0




const LEDGE: = 24.0
const LEDGE_FRONT: = 10.0

const WORKS_EAST: = 0.31



const TREE_STEP: = 8.3
const VALLEY_STEP: = 13.0
const CLEARING: = 0.25
const TREE_CAP: = 3600


const SLAB: = 3.0


static var planted: = {}

static var _rects: Array = []
static var _rects_for: = ""


static func on(s) -> bool:
	return not off and s != null and bool(s.get("wild"))



static func active() -> bool:
	return on(MapGen.active)


static func _ph(seed: int, k: int) -> float:
	return MapGen._h01(seed, 16154, k) * TAU



static func flank_w(w: float) -> float:
	return maxf(w * SHARE, FLANK_MIN)



static func lip_x(mr: Rect2, seed: int, y: float) -> float:
	return mr.position.x + flank_w(mr.size.x) + 26.0 * sin(y / 610.0 * TAU + _ph(seed, 1))\
	+ 11.0 * sin(y / 233.0 * TAU + _ph(seed, 2)) + 5.0 * sin(y / 87.0 * TAU + _ph(seed, 3))



static func river_x(mr: Rect2, seed: int, y: float) -> float:
	return mr.position.x + maxf(mr.size.x * RIVER_IN, RIVER_MIN) + 20.0 * sin(y / 540.0 * TAU + _ph(seed, 4))\
	+ 8.0 * sin(y / 210.0 * TAU + _ph(seed, 5))



static func valley_hw(seed: int, y: float) -> float:
	return VALLEY + 5.0 * sin(y / 170.0 * TAU + _ph(seed, 6))



static func closed_front(mr: Rect2, seed: int, p: Vector2, pad: = 0.0) -> bool:
	return p.x < lip_x(mr, seed, p.y) + pad




static func keep_out(front, p: Vector2, pad: float) -> Vector2:
	if not active() or front == null:
		return p
	var mr: Rect2 = OneMapFront.map_rect(front)
	var seed: int = int(MapGen.active.seed)
	if not closed_front(mr, seed, p, pad):
		return p
	return Vector2(lip_x(mr, seed, p.y) + pad, p.y)



static func works_at(mr: Rect2) -> Vector2:
	return mr.get_center() + Vector2(mr.size.x * WORKS_EAST, 0.0)



static func course(mr: Rect2, seed: int) -> PackedVector2Array:
	var pts: = PackedVector2Array()
	var y0: = mr.position.y - MapGen.WATER_OUT
	var y1: = mr.end.y + MapGen.WATER_OUT
	var n: = int(ceil((y1 - y0) / 40.0))
	for i in n + 1:
		var y: = lerpf(y0, y1, float(i) / float(n))
		pts.append(Vector2(river_x(mr, seed, y), y))
	return pts




static func lay(front, _nature) -> TerraceSet:
	var mr: Rect2 = OneMapFront.map_rect(front)
	var seed: int = int(MapGen.active.seed) if MapGen.active != null else int(front.seed)
	var ts: = TerraceSet.new()
	var y0: = mr.position.y - PAST
	var y1: = mr.end.y + PAST
	var n: = int(ceil((y1 - y0) / STEP))
	var lip: = PackedVector2Array()
	var ve: = PackedVector2Array()
	var vw: = PackedVector2Array()
	for i in n + 1:
		var y: = lerpf(y0, y1, float(i) / float(n))
		var rx: = river_x(mr, seed, y)
		var hw: = valley_hw(seed, y)
		lip.append(Vector2(lip_x(mr, seed, y), y))
		ve.append(Vector2(rx + hw, y))
		vw.append(Vector2(rx - hw, y))

	var east: = lip.duplicate()
	for i in range(n, -1, -1):
		east.append(ve[i])
	var eid: = ts._add(InfantryCity._thinned(east), TerraceSet.Kind.MESA, 1, -1)
	if eid >= 0:
		ts.terraces[eid].name = "the river hills"
		_open_far(ts.terraces[eid], mr)




		var k: = 0
		var half_len: = lerpf(95.0, 165.0, MapGen._h01(seed, 16154, 30))
		var yc: = y0 + 90.0 + MapGen._h01(seed, 16154, 20) * 120.0 + half_len
		while yc < y1 - 90.0:
			var most: = lerpf(56.0, 88.0, MapGen._h01(seed, 16154, 60 + k))

			var lean: = lerpf(0.55, 1.0, MapGen._h01(seed, 16154, 90 + k))
			var a: = PackedVector2Array()
			var b: = PackedVector2Array()
			var m: = maxi(int(ceil(half_len * 2.0 / STEP)), 6)
			for j in m + 1:
				var u: = -0.97 + 1.94 * float(j) / float(m)
				var y: = yc + u * half_len
				var lo: = river_x(mr, seed, y) + valley_hw(seed, y) + LEDGE
				var hi: = lip_x(mr, seed, y) - LEDGE_FRONT
				var room: = (hi - lo) * 0.5
				var w: = minf(most, room) * pow(1.0 - u * u, 0.6)
				var cx: = (lo + hi) * 0.5 + lean * maxf(room - w, 0.0) + 7.0 * sin(y / 61.0 * TAU + _ph(seed, 7 + k))
				cx = clampf(cx, lo + w, hi - w)
				if room < 9.0 or w < 2.5:
					continue
				a.append(Vector2(cx + w, y))
				b.append(Vector2(cx - w, y))
			if a.size() >= 5:
				var knoll: = a.duplicate()
				for j in range(b.size() - 1, -1, -1):
					knoll.append(b[j])
				var sid: = ts._add(InfantryCity._thinned(knoll), TerraceSet.Kind.MESA, 2, eid)
				if sid >= 0:
					ts.terraces[sid].name = "the river hills"
					_open_far(ts.terraces[sid], mr)
			var next_len: = lerpf(95.0, 165.0, MapGen._h01(seed, 16154, 30 + k + 1))
			yc += half_len + lerpf(26.0, 60.0, MapGen._h01(seed, 16154, 120 + k)) + next_len
			half_len = next_len
			k += 1

	var far_x: = mr.position.x - PAST - 60.0
	var west: = vw.duplicate()
	west.append(Vector2(far_x, y1 + 60.0))
	west.append(Vector2(far_x, y0 - 60.0))
	var wid: = ts._add(InfantryCity._thinned(west), TerraceSet.Kind.MESA, 1, -1)
	if wid >= 0:
		ts.terraces[wid].name = "the far bank"
		_open_far(ts.terraces[wid], mr)

		var back: = PackedVector2Array()
		for i in n + 1:
			var y: float = vw[i].y
			back.append(Vector2(vw[i].x - (LEDGE + 12.0 + 13.0 * sin(y / 310.0 * TAU + _ph(seed, 40))
				+ 6.0 * sin(y / 97.0 * TAU + _ph(seed, 41))), y))
		back.append(Vector2(far_x + 34.0, y1 + 26.0))
		back.append(Vector2(far_x + 34.0, y0 - 26.0))
		var bid: = ts._add(InfantryCity._thinned(back), TerraceSet.Kind.MESA, 2, wid)
		if bid >= 0:
			ts.terraces[bid].name = "the far bank"
			_open_far(ts.terraces[bid], mr)

	var valley: = ve.duplicate()
	for i in range(n, -1, -1):
		valley.append(vw[i])
	ts.shut.append(valley)
	ts._finish()


	var e: Vector2 = front.extent()
	ts.build_raster_over(Vector2.ZERO, maxf(e.x, e.y))
	ts.set_meta(&"no_sites", true)
	ts.set_meta(&"wild", [mr.position.x, mr.position.y, mr.size.x, mr.size.y, seed])
	return ts




static func _open_far(t: TerraceSet.Terrace, mr: Rect2) -> void :
	var m: = t.outline.size()
	var lim: = PAST - 60.0
	for i in m:
		if _beyond(t.outline[i], mr) > lim and _beyond(t.outline[(i + 1) % m], mr) > lim:
			t.open[i] = 1


static func _beyond(p: Vector2, mr: Rect2) -> float:
	return maxf(maxf(mr.position.x - p.x, p.x - mr.end.x), maxf(mr.position.y - p.y, p.y - mr.end.y))






static func here() -> Dictionary:
	var ts: TerraceSet = Terraces.cur
	if off or ts == null or not Terraces.on or not ts.has_meta(&"wild"):
		return {}
	var w: Array = ts.get_meta(&"wild")
	return {"mr": Rect2(float(w[0]), float(w[1]), float(w[2]), float(w[3])), "seed": int(w[4]), "origin": ts.origin}



static func closed(p: Vector3, pad: = 0.0) -> bool:
	var w: = here()
	if w.is_empty():
		return false
	var o: Vector2 = w.origin
	return closed_front(w.mr, int(w.seed), Vector2(p.x + o.x, p.z + o.y), pad)






static func nav_rects(half: float) -> Array:
	var w: = here()
	if w.is_empty():
		return []
	var o: Vector2 = w.origin
	var mr: Rect2 = w.mr
	var seed: int = int(w.seed)
	var key: = "%d:%.1f:%.1f:%.1f" % [seed, half, o.x, o.y]
	if key == _rects_for:
		return _rects
	var out: Array = []
	var z: = - half - 2.0
	while z < half + 2.0:
		var x: = - INF
		for k in 4:
			x = maxf(x, lip_x(mr, seed, z + o.y + SLAB * float(k) / 3.0) - o.x)
		out.append(Rect2( - half - 4.0, z, x + half + 4.0, SLAB))
		z += SLAB
	_rects = out
	_rects_for = key
	return out




static func plant(tp) -> void :
	var w: = here()
	if w.is_empty() or tp == null or tp._arena == null:
		return
	var ts: TerraceSet = Terraces.cur
	var arena = tp._arena
	var half: float = arena.half
	var o: Vector2 = w.origin
	var mr: Rect2 = w.mr
	var seed: int = int(w.seed)
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed ^ 490013
	var desert: bool = tp.style == MatchConfig.Style.DESERT
	var grove: Array = tp._scrub_list() if desert else tp._winter(&"grove", TerrainProps.GRASS_GROVE)
	var dead: Array = [] if desert else tp._hedge_dead()
	var cat: Dictionary = tp._cat()
	var water = arena.get("water")

	var spots: Array = []
	var x_end: = - INF
	for k in 9:
		x_end = maxf(x_end, lip_x(mr, seed, mr.position.y + mr.size.y * float(k) / 8.0) - o.x)
	var step: = TREE_STEP * (2.2 if desert else 1.0)
	var z: = - half + 2.0
	while z < half - 2.0:
		var x: = - half + 2.0
		while x < x_end + step:
			var p2: = Vector2(x + rng.randf_range(-0.42, 0.42) * step, z + rng.randf_range(-0.42, 0.42) * step)
			x += step
			if absf(p2.x) > half - 1.5 or absf(p2.y) > half - 1.5:
				continue
			var fp: = p2 + o
			if not closed_front(mr, seed, fp, -3.0):
				continue
			var b: = ts.byte_at(p2)
			if b & (TerraceSet.B_EDGE | TerraceSet.B_RAMP) != 0:
				continue
			var lvl: = b & TerraceSet.B_LEVEL

			var den: = 0.65 * MapGen._vnoise(fp / 74.0, seed ^ 20931) + 0.35 * MapGen._vnoise(fp / 23.0, seed ^ 20932)
			if lvl == 0:

				if rng.randf() > (TREE_STEP / VALLEY_STEP) * (TREE_STEP / VALLEY_STEP) * 0.8:
					continue
				if water != null and water.wet(p2, 3.0):
					continue
			elif den < CLEARING:
				continue
			spots.append(Vector3(p2.x, float(lvl) * TerraceSet.STEP, p2.y))
		z += step
	var keep: = minf(1.0, float(TREE_CAP) / float(maxi(spots.size(), 1)))
	var top: = 0
	var low: = 0
	if grove.is_empty():
		planted = {"trees": 0, "top": 0, "valley": 0, "asked": spots.size()}
		return
	var main: StringName = grove[rng.randi() % grove.size()]
	var second: StringName = grove[rng.randi() % grove.size()]
	for p: Vector3 in spots:
		if keep < 1.0 and rng.randf() > keep:
			continue
		var roll: = rng.randf()
		var id: StringName = main if roll < 0.62 else (second if roll < 0.9 else grove[rng.randi() % grove.size()])
		if not dead.is_empty() and rng.randf() < 0.04:
			id = dead[rng.randi() % dead.size()]
		if not cat.has(id) or tp._solid(p, 0.5) or tp._crowded(p, tp._spread(id) * 0.6):
			continue
		tp._put(id, p, rng.randf_range(0.82, 1.22))
		if p.y > 0.1:
			top += 1
		else:
			low += 1
	planted = {"trees": top + low, "top": top, "valley": low, "asked": spots.size()}
	print("[wild] the flank planted: %d trees on the tops, %d in the valley (%d spots, %.0f %% kept)" % [top, low, spots.size(), 
		keep * 100.0])
