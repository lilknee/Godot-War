class_name QuietUnits
extends RefCounted















































const WAKE_R: = 250.0
const QUIET_R: = 330.0
const HULL_R: = 420.0
const AIR_R: = 900.0
const DRONE_R: = 450.0
const ROUND_R: = 260.0
const DIRECT_REACH: = 700.0
const DIRECT_W: = 60.0
const BLAST_R: = 220.0
const SCREEN_PAD: = 60.0

const SIDES: = 8

const POINT_PAD_IN: = 60.0
const POINT_PAD_OUT: = 20.0





const SIGHT_WAKE: = 40.0
const SIGHT_QUIET: = 120.0
const LONG_SIGHT: = WAKE_R - SIGHT_WAKE
const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")
const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
const HOLD: = 6.0
const LOOK: = 0.25
const STRIDE: = 4
const HULL_STRIDE: = 3

const HULL_MEN_R: = 520.0
const RATE: = 0.4

const ROUND_KEEP: = 3.0
const BLAST_KEEP: = 8.0

const CELL: = 125.0




const SAFE_BLOCKS: int = (1 << NetSoldier.B.AIM) | (1 << NetSoldier.B.COVER) | (1 << NetSoldier.B.RELOAD)\
| (1 << NetSoldier.B.WORK)



static var on: bool = not UserArgs.args.has("--noquietunits")


static var stride: = STRIDE
static var hull_stride: = HULL_STRIDE
static var current: QuietUnits = null












static var far_rest: bool = not SpeedSwitch.old("farrest")

static var coast_on: bool = not UserArgs.args.has("--nofarcoast")






static var peer_far: bool = UserArgs.args.has("--peerfarrest")
const PEER_FAR_IN: = 185.0
const PEER_FAR_OUT: = 160.0


const FAR_PX_IN: = 24.0
const FAR_PX_OUT: = 28.0





static var all_men: bool = not SpeedSwitch.old("quietall")


var c = null
var game = null
var _look_t: = 0.0
var _was_on: = true

var _sq: = {}

var _hl: = {}

var _rounds: Array = []
var _blasts: Array = []

var _hp: = {}


var _strided: = {}


var _own_far: = false

var _peer_far: = {}
var peer_far_n: = 0
var _coast: Array = []
var coast_men: = 0
var loose_squads: = 0

var quiet_squads: = 0
var quiet_men: = 0
var quiet_hulls: = 0

var point_lorries: = 0
var squads_seen: = 0
var wakes: = 0
var looks: = 0
var rounds_heard: = 0



func _init(owner) -> void :
	if owner is Game:
		game = owner
	else:
		c = owner
		game = owner.game
	current = self


static func now() -> float:
	return float(SimClock.ms()) * 0.001



func tick(delta: float) -> void :
	if not on:
		if _was_on:
			_was_on = false
			release_all()
		return
	_was_on = true
	if not _coast.is_empty():
		_coast_pass()
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = LOOK
	var g = game
	var t: int = g._prof_begin()
	_look()
	g._prof_end(&"om_quiet", t)



func release_all() -> void :
	var g = game
	if g == null or not is_instance_valid(g):
		return
	for s in g.soldiers:
		if is_instance_valid(s):
			s.lod_stride = 1
			s.rest_end()
	_coast = []
	for v in g.vehicles:
		if is_instance_valid(v):
			v.lod_stride = 1
			v.point_ride = false
	for k in _sq:
		_sq[k].quiet = false
	for k in _hl:
		_hl[k].quiet = false
		_hl[k].point = false
	quiet_hulls = 0
	point_lorries = 0
	quiet_squads = 0
	quiet_men = 0






static func hull_parked(v) -> bool:
	return not v.has_orders() and absf(v._speed) < 0.3 and v._shuffle_t <= 0.0 and v._uturn_t <= 0.0\
	and v.pit_state == Vehicle.PitState.NONE and not v.railed



static func stride_ok(s) -> bool:
	if s.dead or s.downed or s.carrier != null or s.net_puppet or s.in_melee or s.surrendered\
	or s.body_fall != null or s.drown_t >= 0.0 or s.squeeze > 0.0 or TroopBay.boarding(s):
		return false


	if s.hull_body != null:
		return false


	if s.brain is SoldierBrain and (s.brain.direct_job != null or s.brain.direct_on):
		return false
	return NetSoldier.mask_of(s) & ~ SAFE_BLOCKS == 0


func _look() -> void :
	looks += 1
	var g = game
	var t: = now()
	_rounds = _rounds.filter( func(e): return float(e[1]) > t)
	_blasts = _blasts.filter( func(e): return float(e[1]) > t)


	var grid: Array = []
	var long: Array = []
	var hulls: Array = []
	var air: Array = []
	var drones: Array = []
	for i in SIDES:
		grid.append({})
		long.append([])
		hulls.append([])
		air.append([])
		drones.append([])

	var every_sq: = {}
	for sq0 in g.squads:
		if is_instance_valid(sq0):
			every_sq[sq0.get_instance_id()] = sq0
	var listed: = every_sq.size()
	for s in g.soldiers:
		if not is_instance_valid(s) or s.dead or s.team < 0 or s.team >= SIDES:
			continue
		if s.lod_stride > 1 and not _strided.has(s.get_instance_id()):
			s.lod_stride = 1
		var p: Vector3 = s.global_position
		var key: = Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))
		var cell = grid[s.team].get(key)
		if cell == null:
			grid[s.team][key] = [Vector2(p.x, p.z)]
		else:
			cell.append(Vector2(p.x, p.z))
		var reach: = _reach_of(s)
		if reach > LONG_SIGHT:
			long[s.team].append(Vector3(p.x, p.z, reach))

		if all_men and s.brain != null and is_instance_valid(s.brain) and s.brain is SoldierBrain:
			var bq = s.brain.squad
			if bq != null and is_instance_valid(bq):
				every_sq[bq.get_instance_id()] = bq
	for v in g.vehicles:
		if not is_instance_valid(v) or v.dead or v.team < 0 or v.team >= SIDES:
			continue
		var p: Vector3 = v.global_position
		if v.heli != null:
			air[v.team].append(Vector2(p.x, p.z))
		else:
			hulls[v.team].append(Vector2(p.x, p.z))
	for d in g.drones:
		if is_instance_valid(d) and d is Node3D:
			var tm = d.get("team")
			if tm != null and int(tm) >= 0 and int(tm) < SIDES:
				var p: Vector3 = d.global_position
				drones[int(tm)].append(Vector2(p.x, p.z))

	var ns: = 2
	for i in SIDES:
		if not grid[i].is_empty() or not hulls[i].is_empty() or not air[i].is_empty() or not drones[i].is_empty():
			ns = maxi(ns, i + 1)
	grid.resize(ns)
	long.resize(ns)
	hulls.resize(ns)
	air.resize(ns)
	drones.resize(ns)

	var px: float = g.soldier_px
	if px < FAR_PX_IN:
		_own_far = true
	elif px > FAR_PX_OUT:
		_own_far = false
	var resting: bool = far_rest and _own_far
	var screens: = _screens()

	var own: = _own_screen()

	var own_pad: Array = _own_screen(SCREEN_PAD) if resting else []
	var in_hand = g.command.selected_squad() if resting and g.command != null and is_instance_valid(g.command) else null
	var coast_now: Array = []
	loose_squads = every_sq.size() - listed
	var hp_now: = {}

	var seen: = {}
	var strided_now: = {}
	quiet_squads = 0
	quiet_men = 0
	for sq in every_sq.values():
		if not is_instance_valid(sq) or sq.is_queued_for_deletion():
			continue
		var men: Array = []
		var mid: = Vector2.ZERO
		var team: = -1
		for b in sq.members:
			if not is_instance_valid(b) or b.body == null or not is_instance_valid(b.body) or b.body.dead:
				continue
			men.append(b.body)
			var p: Vector3 = b.body.global_position
			mid += Vector2(p.x, p.z)
			team = b.body.team
		if men.is_empty() or team < 0 or team >= ns:
			continue
		mid /= float(men.size())
		var r: = 5.0
		var own_reach: = 0.0
		var hurt: = false
		for s in men:
			var p: Vector3 = s.global_position
			r = maxf(r, Vector2(p.x, p.z).distance_to(mid) + 5.0)
			own_reach = maxf(own_reach, _reach_of(s))
			var id: int = s.get_instance_id()
			var hp: = float(s.hp)
			if hp < float(_hp.get(id, hp)) - 0.01 or s.downed:
				hurt = true
			hp_now[id] = hp
		var sid: int = sq.get_instance_id()
		seen[sid] = true
		var st = _sq.get(sid)
		if st == null:
			st = {"sq": sq, "quiet": false, "calm": t, "at": mid, "r": r}
			_sq[sid] = st
		st.at = mid
		st.r = r
		var near: bool = hurt or _foe_men(grid, team, mid, maxf(WAKE_R, own_reach + SIGHT_WAKE) + r)\
		or _foe_long(long, team, mid, SIGHT_WAKE + r)\
		or _foe_any(hulls, team, mid, HULL_R + r) or _foe_any(air, team, mid, AIR_R + r)\
		or _foe_any(drones, team, mid, DRONE_R + r) or _marks_within(_rounds, mid, ROUND_R + r)\
		or _marks_within(_blasts, mid, BLAST_R + r) or _on_screen(screens, mid, r)

		var drawn_here: bool = resting and _on_screen(own_pad, mid, r)
		if drawn_here and sq == in_hand:
			near = true
		if near:
			st.calm = t
			st.quiet = false
		elif not st.quiet and t - float(st.calm) >= HOLD\
		and not _foe_men(grid, team, mid, maxf(QUIET_R, own_reach + SIGHT_QUIET) + r)\
		and not _foe_long(long, team, mid, SIGHT_QUIET + r):
			st.quiet = true
		var n: = 0
		for s in men:
			var want: int = stride if st.quiet and stride > 1 and stride_ok(s) else 1
			if s.lod_stride != want:
				s.lod_stride = want

				if want > 1:
					s._lod_turn_frame = Engine.get_physics_frames()
			if want > 1:
				n += 1
				strided_now[s.get_instance_id()] = true
				if drawn_here and coast_on:
					coast_now.append(s)
					s.lod_drawn = true
		if st.quiet:
			quiet_squads += 1
			quiet_men += n
	_hp = hp_now
	_strided = strided_now

	if not _coast.is_empty():
		var keep: = {}
		for s in coast_now:
			keep[s.get_instance_id()] = true
		for s in _coast:
			if is_instance_valid(s) and not keep.has(s.get_instance_id()):
				s.rest_end()
	_coast = coast_now
	coast_men = coast_now.size()
	squads_seen = seen.size()
	for k in _sq.keys():
		if not seen.has(k):
			_sq.erase(k)

	quiet_hulls = 0
	point_lorries = 0
	var seen_h: = {}
	for v in g.vehicles:
		if not is_instance_valid(v) or v.dead or v.heli != null or v.net_puppet or v.team < 0 or v.team >= ns:
			continue
		var p3: Vector3 = v.global_position
		var at: = Vector2(p3.x, p3.z)
		var hid: int = v.get_instance_id()
		seen_h[hid] = true
		var hs = _hl.get(hid)
		if hs == null:
			hs = {"v": v, "quiet": false, "calm": t, "at": at, "hp": float(v.hp), "point": false}
			_hl[hid] = hs
		var hurt_h: bool = float(v.hp) < float(hs.hp) - 0.01
		hs.hp = float(v.hp)
		hs.at = at
		var hteam: = int(v.team)
		var busy: bool = v.bay != null and (v.bay.holds_vehicle() or not v.bay._walk_in.is_empty()\
		or not v.bay._walk_out.is_empty())
		var threat: bool = hurt_h or busy or _foe_men(grid, hteam, at, HULL_MEN_R)\
		or _foe_any(hulls, hteam, at, HULL_R) or _foe_any(air, hteam, at, AIR_R)\
		or _foe_any(drones, hteam, at, DRONE_R) or _marks_within(_rounds, at, ROUND_R)\
		or _marks_within(_blasts, at, BLAST_R)
		var hnear: bool = threat or _on_screen(screens, at, 8.0)
		if hnear:
			hs.calm = t
			hs.quiet = false
		elif not hs.quiet and t - float(hs.calm) >= HOLD and not _foe_men(grid, hteam, at, HULL_MEN_R + 80.0):
			hs.quiet = true



		var pt: = false
		if LorryPoint.on and v.kind == Vehicle.Kind.TRUCK and LorryPoint.may(v):
			pt = not _on_screen(own, at, POINT_PAD_OUT if hs.point else POINT_PAD_IN)
		hs.point = pt
		if v.point_ride != pt:
			v.point_ride = pt
		if pt:
			point_lorries += 1

		if not hull_parked(v):
			hs.calm = t
			hs.quiet = false
		var hwant: int = hull_stride if hs.quiet and hull_stride > 1 else 1
		if v.lod_stride != hwant:
			v.lod_stride = hwant
		if hwant > 1:
			quiet_hulls += 1
	for k in _hl.keys():
		if not seen_h.has(k):
			_hl.erase(k)




func _screens() -> Array:
	var out: Array = []
	var g = game

	var own_counts: bool = not (far_rest and _own_far)
	if c == null:

		if own_counts:
			out = _own_screen(SCREEN_PAD)
		peer_far_n = 0
		if Net.is_host() and g.net_game != null and g.net_game.views_part != null:
			for v in g.net_game.views_part.peer_views():

				if peer_far and far_rest and v.has("id"):
					var pid: = int(v.id)
					var rr: = float(v.r)
					if rr >= PEER_FAR_IN:
						_peer_far[pid] = true
					elif rr <= PEER_FAR_OUT:
						_peer_far[pid] = false
					if bool(_peer_far.get(pid, false)):
						peer_far_n += 1
						continue
				out.append([v.at as Vector2, float(v.r) + SCREEN_PAD])
		return out
	if own_counts and g._cam_zoom <= Campaign.FAR_3D and c.onemap != null and g._cam_pivot != null:
		var piv: Vector3 = g._cam_pivot.global_position
		out.append([Vector2(piv.x, piv.z), c.onemap.view_r() + SCREEN_PAD])
	if Net.is_host() and g.net_game != null and g.net_game.campaign_part != null and c.built >= 0:
		for v in g.net_game.campaign_part.peer_views():
			var l: Vector3 = c.front.local_of(c.built, v.at)
			out.append([Vector2(l.x, l.z), float(v.r) + SCREEN_PAD])
	return out




func _own_screen(pad: float = 0.0) -> Array:
	var g = game
	if g._cam_pivot == null or not is_instance_valid(g._cam_pivot):
		return []
	if c != null and (g._cam_zoom > Campaign.FAR_3D or c.onemap == null):
		return []
	var piv: Vector3 = g._cam_pivot.global_position
	return [[Vector2(piv.x, piv.z), view_r(g) + pad]]



static func view_r(g) -> float:

	return ScreenFill.reach(float(g._cam_zoom), g.get_viewport())


static func _on_screen(screens: Array, at: Vector2, r: float) -> bool:
	for e in screens:
		if at.distance_to(e[0]) <= float(e[1]) + r:
			return true
	return false



static func _foe_men(grids: Array, team: int, at: Vector2, rr: float) -> bool:
	for i in grids.size():
		if i != team and _men_within(grids[i], at, rr):
			return true
	return false


static func _foe_long(lists: Array, team: int, at: Vector2, pad: float) -> bool:
	for i in lists.size():
		if i != team and _long_within(lists[i], at, pad):
			return true
	return false


static func _foe_any(lists: Array, team: int, at: Vector2, rr: float) -> bool:
	for i in lists.size():
		if i != team and _any_within(lists[i], at, rr):
			return true
	return false


static func _men_within(grid: Dictionary, at: Vector2, rr: float) -> bool:
	if grid.is_empty():
		return false
	var k: = int(ceil(rr / CELL))
	var cx: = int(floor(at.x / CELL))
	var cz: = int(floor(at.y / CELL))
	var r2: = rr * rr
	for dx in range( - k, k + 1):
		for dz in range( - k, k + 1):
			var cell = grid.get(Vector2i(cx + dx, cz + dz))
			if cell == null:
				continue
			for p in cell:
				if at.distance_squared_to(p) <= r2:
					return true
	return false




static func _reach_of(s) -> float:
	var k: float = TRENCH_REST.REACH
	if s.global_position.y >= ROOF_REACH.LOW_ROOF:
		k *= ROOF_REACH.REACH
	return float(s.cls.sight_range) * k



static func _long_within(list: Array, at: Vector2, pad: float) -> bool:
	for e: Vector3 in list:
		var rr: = e.z + pad
		if at.distance_squared_to(Vector2(e.x, e.y)) <= rr * rr:
			return true
	return false


static func _any_within(list: Array, at: Vector2, rr: float) -> bool:
	var r2: = rr * rr
	for p in list:
		if at.distance_squared_to(p) <= r2:
			return true
	return false


static func _marks_within(list: Array, at: Vector2, rr: float) -> bool:
	var r2: = rr * rr
	for e in list:
		if at.distance_squared_to(e[0]) <= r2:
			return true
	return false



func wake_near(at: Vector2, rr: float) -> void :
	var t: = now()
	for k in _sq:
		var st = _sq[k]
		if at.distance_to(st.at) > rr + float(st.r):
			continue
		st.calm = t
		if not st.quiet:
			continue
		st.quiet = false
		wakes += 1
		_wake_men(st.sq)
	for k in _hl:
		var hs = _hl[k]
		if at.distance_to(hs.at) > rr + 8.0:
			continue
		hs.calm = t
		if hs.quiet:
			hs.quiet = false
			wakes += 1
			if is_instance_valid(hs.v):
				hs.v.lod_stride = 1



func wake_line(a: Vector2, b: Vector2, w: float) -> void :
	var t: = now()
	var ab: = b - a
	var len2: = maxf(ab.length_squared(), 0.0001)
	for k in _sq:
		var st = _sq[k]
		var p: Vector2 = st.at
		var u: = clampf((p - a).dot(ab) / len2, 0.0, 1.0)
		if p.distance_to(a + ab * u) > w + float(st.r):
			continue
		st.calm = t
		if not st.quiet:
			continue
		st.quiet = false
		wakes += 1
		_wake_men(st.sq)
	for k in _hl:
		var hs = _hl[k]
		var hp2: Vector2 = hs.at
		var hu: = clampf((hp2 - a).dot(ab) / len2, 0.0, 1.0)
		if hp2.distance_to(a + ab * hu) > w + 8.0:
			continue
		hs.calm = t
		if hs.quiet:
			hs.quiet = false
			wakes += 1
			if is_instance_valid(hs.v):
				hs.v.lod_stride = 1


static func _wake_men(sq) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	for b in sq.members:
		if is_instance_valid(b) and b.body != null and is_instance_valid(b.body):
			b.body.lod_stride = 1
			b.body.rest_end()





func _coast_pass() -> void :
	var f: = Engine.get_physics_frames()
	var dt: = 1.0 / float(maxi(Engine.physics_ticks_per_second, 1))
	for s in _coast:
		if is_instance_valid(s):
			s.coast(f, dt)





static func round_launched(kind: int, from: Vector3, v: Vector3) -> void :
	if not _live():
		return
	current._round(kind, from, v)


func _round(kind: int, from: Vector3, v: Vector3) -> void :
	rounds_heard += 1
	var P: = NetVehicles.P
	if kind == P.GRAD or kind == P.TOS or kind == P.MORTAR or kind == P.HEAVY or kind == P.AIR_BOMB:
		var grav: = 7.2 if kind == P.AIR_BOMB else 9.8
		var disc: = v.y * v.y + 2.0 * grav * maxf(from.y, 0.0)
		var tt: = (v.y + sqrt(maxf(disc, 0.0))) / grav
		var land: = Vector2(from.x + v.x * tt, from.z + v.z * tt)
		_rounds.append([land, now() + tt + ROUND_KEEP])
		wake_near(land, ROUND_R)
		return
	var d: = Vector2(v.x, v.z)
	if d.length_squared() < 0.0001:
		return
	var a: = Vector2(from.x, from.z)
	wake_line(a, a + d.normalized() * DIRECT_REACH, DIRECT_W)



static func blast(at: Vector3) -> void :
	if not _live():
		return
	var p: = Vector2(at.x, at.z)
	current._blasts.append([p, now() + BLAST_KEEP])
	current.wake_near(p, BLAST_R)



static func _live() -> bool:
	if current == null or not on:
		return false
	var g = current.game
	if g == null or not is_instance_valid(g):
		return false
	if current.c == null:

		return QuietField.live_is(current)
	return is_instance_valid(current.c) and g.campaign == current.c



func summary() -> String:
	return "quiet: %d of %d squads (%d of them out of the game's list), %d men strided (%d carried on this screen, far out %s), %d hulls strided, %d lorries a point, %d wakes, %d rounds heard, %d looks" % [
		quiet_squads, squads_seen, loose_squads, quiet_men, coast_men, str(_own_far), quiet_hulls, point_lorries, wakes, 
		rounds_heard, looks]
