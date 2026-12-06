class_name WideHull
extends RefCounted



































static var on: bool = not UserArgs.args.has("--oldwidecorner")

const SPARE: = 0.35

const START_FREE: = 1.2

const NEAR: = 1.2

const AIM_MIN: = 2.0
const AIM_STEP: = 1.0

const LOOK_MAX: = 16.0

static var pulled: = 0
static var kept: = 0



static func grid_half() -> float:
	return TacticalMap.VEHICLE_RADIUS + TacticalMap.SOLDIER_RADIUS



static func wide_kind(kind: int) -> bool:
	return float(Vehicle.HULL[kind].x) * 0.5 > grid_half() + 0.05



static func applies(v: Vehicle) -> bool:
	return on and v._wide and v.heli == null and not v.railed




static func need(v: Vehicle) -> float:
	return float(Vehicle.HULL[v.kind].x) * 0.5 - TacticalMap.SOLDIER_RADIUS + SPARE



static func _least(m: TacticalMap, ax: float, az: float, bx: float, bz: float, skip: float, floor: float) -> float:
	var dx: = bx - ax
	var dz: = bz - az
	var l: = sqrt(dx * dx + dz * dz)
	var least: = 1000000000.0
	if l < 0.05:
		return least
	var step: = TacticalMap.CELL * 0.7
	var n: int = m.N
	var origin: float = m.ORIGIN
	var t: = maxf(skip, 0.0)
	while t <= l:
		var k: = t / l
		var cx: = clampi(int((ax + dx * k - origin) / TacticalMap.CELL), 0, n - 1)
		var cz: = clampi(int((az + dz * k - origin) / TacticalMap.CELL), 0, n - 1)
		var c: = m.clearance[cz * n + cx]
		if c < least:
			least = c
			if least <= floor:
				return least
		t += step
	return least




static func _sees(v: Vehicle, to: Vector3, route_least: float) -> bool:
	var want: = minf(need(v), route_least - 0.05)
	var p: = v.global_position
	return _least(v.map, p.x, p.z, to.x, to.z, START_FREE, want - 0.001) >= want




static func _along(v: Vehicle, try: float, out: PackedFloat32Array) -> Vector3:
	var m: TacticalMap = v.map
	var prev: = v.global_position
	prev.y = 0.0
	var left: = try
	var route_least: = 1000000000.0
	var at: = prev
	var skip: = START_FREE
	for i in range(v._leg, v._route.size()):
		var w: Vector3 = v._route[i]
		w.y = 0.0
		var seg: = w - prev
		var l: = seg.length()
		if l >= left:
			at = prev + seg / maxf(l, 0.001) * left
			route_least = minf(route_least, _least(m, prev.x, prev.z, at.x, at.z, skip, -1.0))
			break
		route_least = minf(route_least, _least(m, prev.x, prev.z, w.x, w.z, skip, -1.0))
		skip = maxf(skip - l, 0.0)
		left -= l
		prev = w
		at = w
	out[0] = route_least
	return at




static func aim(v: Vehicle, ahead: float, far: Vector3) -> Vector3:
	var m: TacticalMap = v.map
	if m == null or m.clearance.is_empty() or v._route.is_empty() or v._reversing or v._bulldozing:
		return far
	var room: = PackedFloat32Array([0.0])
	var try: = minf(ahead, LOOK_MAX)
	var at: = _along(v, try, room)
	if _sees(v, at, room[0]):
		return far if try >= ahead - 0.001 else at
	pulled += 1

	var bad: = try
	var good: = -1.0
	while try > AIM_MIN + 0.001:
		try = maxf(try - AIM_STEP, AIM_MIN)
		at = _along(v, try, room)
		if _sees(v, at, room[0]):
			good = try
			break
		bad = try
	if good < 0.0:
		return at
	for k in 3:
		var mid: = (good + bad) * 0.5
		var q: = _along(v, mid, room)
		if _sees(v, q, room[0]):
			good = mid
			at = q
		else:
			bad = mid
	return at




static func done_with(v: Vehicle, gap: float) -> bool:
	var m: TacticalMap = v.map
	if gap <= NEAR or m == null or m.clearance.is_empty() or v._reversing or v._bulldozing:
		return true
	var k: = v._leg
	if k < 0 or k >= v._route.size() - 1:
		return true
	var here: = v.global_position
	var a: Vector3 = v._route[k]
	var b: Vector3 = v._route[k + 1]

	var route_least: = minf(_least(m, here.x, here.z, a.x, a.z, START_FREE, -1.0), _least(m, a.x, a.z, b.x, b.z, 0.0, -1.0))
	if _sees(v, b, route_least):
		return true
	kept += 1
	return false
















static var route_on: bool = not UserArgs.args.has("--oldwideroute")

const SKIP: = 3.0

const SPOT_R: = 2.5

const TRIES: = 3

const DETOUR_K: = 2.0
const DETOUR_ADD: = 60.0

static var routes_wide: = 0
static var routes_kept: = 0



static func route_need(v: Vehicle) -> float:
	return need(v) if route_on and v._wide and v.heli == null and not v.railed else 0.0



static func tight_way(v: Vehicle, a: Vector3, route: PackedVector3Array) -> bool:
	var want: = route_need(v)
	return want > 0.0 and tight_on(v, a, route, want) != Vector3.INF





static func tight_on(v: Vehicle, from: Vector3, route: PackedVector3Array, need: float) -> Vector3:
	var m: TacticalMap = v.map
	if m == null or m.clearance.is_empty() or route.is_empty() or need <= 0.0:
		return Vector3.INF
	var growth = null
	if DiggerTrees.drives_over(v) and v.game != null and v.game.arena != null:
		growth = v.game.arena.get("growth")
	var n: int = m.N
	var org: float = m.ORIGIN
	var cell: = TacticalMap.CELL
	var step: = cell * 0.7
	var start: = Vector2(from.x, from.z)
	var last: Vector3 = route[route.size() - 1]
	var end: = Vector2(last.x, last.z)
	var prev: = start
	for p in route:
		var q: = Vector2(p.x, p.z)
		var seg: = q - prev
		var l: = seg.length()
		var timber = null
		var t: = 0.0
		while t <= l:
			var s: = prev + seg * (t / maxf(l, 0.001))
			t += step
			if s.distance_to(start) < SKIP or s.distance_to(end) < SKIP:
				continue
			var cx: = clampi(int((s.x - org) / cell), 0, n - 1)
			var cz: = clampi(int((s.y - org) / cell), 0, n - 1)
			if m.clearance[cz * n + cx] >= need:
				continue
			if growth != null:
				if timber == null:
					timber = growth.timber_cells(Vector3(prev.x, 0.0, prev.y), Vector3(q.x, 0.0, q.y), 
						need + DiggerTrees.BAND_PAD, TacticalMap.SOLDIER_RADIUS + cell, org, cell, n)
				if _by_trees(m, cx, cz, need, timber):
					continue
			return Vector3(s.x, 0.0, s.y)
		prev = q
	return Vector3.INF




static func _by_trees(m: TacticalMap, cx: int, cz: int, need: float, timber: Dictionary) -> bool:
	var n: int = m.N
	var cell: = TacticalMap.CELL
	var reach: = int(ceil((need + cell) / cell))
	var r2: = (need + cell) * (need + cell)
	var io: = m.inf_only if m.inf_only.size() == n * n else PackedByteArray()
	for j in range(maxi(cz - reach, 0), mini(cz + reach, n - 1) + 1):
		for i in range(maxi(cx - reach, 0), mini(cx + reach, n - 1) + 1):
			var ox: = float(i - cx) * cell
			var oz: = float(j - cz) * cell
			if ox * ox + oz * oz > r2:
				continue
			var k: = j * n + i
			if m.solid[k] == 0:
				continue
			if not io.is_empty() and io[k] == 1:
				continue
			if not timber.has(k):
				return false
	return true
