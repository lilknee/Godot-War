class_name HowitzerCrew
extends RefCounted







































enum Ph{RIDING, STOP, OUT, TO_TRAIL, UNHITCH, PUSH, SWING, LOWER, TO_POSTS, LAY, SERVING, 
	SHIFT_LIFT, SHIFT_SWING, SHIFT_LOWER, 
	PACK_LEVEL, PACK_TO_TRAIL, PACK_LIFT, PACK_SWING, PACK_PUSH, PACK_HITCH, PACK_TO_CAB, PACK_IN, LOST}

enum Ld{IDLE, TO_TRUCK, FETCH, CARRY, LOAD, CLEAR}

enum Gn{SIGHT, READY, PULL, RECOVER}


const T_STOP: = 0.55
const T_DOOR: = 0.42

const T_OUT: = 1.25
const T_UNHITCH: = 1.15
const T_LOWER: = 1.1
const T_LAY_MIN: = 1.8
const T_LIFT: = 0.95
const T_HITCH: = 1.0
const T_IN: = 1.5
const T_FETCH: = 2.6
const T_LOAD: = 1.05
const T_CLEAR: = 0.45
const T_READY: = 0.55
const T_PULL: = 0.22
const T_RECOVER: = 0.75

const PUSH_DIST: = 1.9

const UNHITCH_RISE: = 0.1

const RUN: = 4.2
const JOG: = 2.7
const HEAVE: = 1.25

const TIME_OUT: = 9.0

const SHIFT_PAST: = HowitzerRig.TRAVERSE

const CLEAR_PAST: = deg_to_rad(100.0)

const CLEAR_AHEAD: = 6.5
const CLEAR_SIDE: = 8.0

var launcher = null
var rig: HowitzerRig = null
var veh: Vehicle = null
var game: Node = null
var men: Array = [null, null]
var drills: Array = [null, null]
var records: Array = [null, null]
var squad = null

var ph: = Ph.RIDING
var t: = 0.0
var ld: = Ld.IDLE
var lt: = 0.0
var gn: = Gn.SIGHT
var gt: = 0.0

var loaded: = false
var holding: = false

var lay_yaw: = 0.0
var lay_elev: = deg_to_rad(40.0)


var _laid_yaw: = INF
var _laid_elev: = INF

var want_fire: = false

var _pulled: = false

var _going: Array = [Vector3.INF, Vector3.INF]
var _push_axle: = Vector3.ZERO
var _end_from: = Vector3.ZERO
var _yaw_from: = 0.0
var _left: = false
var _net: = false

var _arrived: = INF

var _masks: Array = [-1, -1]


func _init(l, r: HowitzerRig) -> void :
	launcher = l
	rig = r
	veh = r.veh
	game = l.game






func deploy(bearing: float) -> void :
	lay_yaw = bearing
	if ph == Ph.RIDING:
		_go(Ph.STOP)
	elif ph == Ph.PACK_LEVEL:

		gn = Gn.SIGHT
		_go(Ph.LAY)
	elif ph >= Ph.PACK_TO_TRAIL and ph <= Ph.PACK_HITCH:

		_go(Ph.SWING if ph != Ph.PACK_TO_TRAIL else Ph.TO_TRAIL)
	elif ph == Ph.PACK_TO_CAB or ph == Ph.PACK_IN:
		_go(Ph.TO_TRAIL)



func pack() -> void :
	want_fire = false
	if ph == Ph.RIDING or ph == Ph.LOST or ph >= Ph.PACK_LEVEL:
		return
	if ph == Ph.STOP:
		_go(Ph.RIDING)
		return
	if ph == Ph.OUT or ph == Ph.TO_TRAIL:

		_go(Ph.PACK_TO_CAB if _have_men() else Ph.RIDING)
		return
	if ph == Ph.UNHITCH:

		_go(Ph.PACK_HITCH)
		return

	rig.lay(HowitzerRig.TRAVEL_ELEV, 0.0)
	if rig.laid():
		_go(Ph.PACK_TO_TRAIL)
	else:
		gn = Gn.SIGHT
		gt = 0.0
		_go(Ph.PACK_LEVEL)



func relay(bearing: float) -> void :
	lay_yaw = bearing
	if ph != Ph.SERVING:
		return
	if _past_traverse():
		_go(Ph.SHIFT_LIFT)
	else:
		_lay_now()











func _past_traverse() -> bool:
	return absf(wrapf(lay_yaw - rig.yaw, - PI, PI)) > SHIFT_PAST




func _lay_now() -> void :
	rig.lay(lay_elev, wrapf(lay_yaw - rig.yaw, - PI, PI))
	_laid_yaw = lay_yaw
	_laid_elev = lay_elev


func deployed() -> bool:
	return ph == Ph.SERVING


func packed() -> bool:
	return ph == Ph.RIDING


func lost() -> bool:
	return ph == Ph.LOST



func progress() -> float:
	match ph:
		Ph.RIDING, Ph.LOST: return 0.0
		Ph.SERVING, Ph.SHIFT_LIFT, Ph.SHIFT_SWING, Ph.SHIFT_LOWER: return 1.0
	if ph >= Ph.PACK_TO_TRAIL:
		return clampf(1.0 - float(ph - Ph.PACK_TO_TRAIL + 1) / 8.0, 0.0, 1.0)
	return clampf(float(ph) / float(Ph.SERVING), 0.0, 0.99)



func take_pull() -> bool:
	var p: = _pulled
	_pulled = false
	return p



func ready_to_fire() -> bool:
	return ph == Ph.SERVING and loaded and rig.laid() and (gn == Gn.READY or gn == Gn.SIGHT)\
	and (ld != Ld.LOAD)


func alive(i: int) -> bool:
	var m = men[i]
	return m != null and is_instance_valid(m) and not m.dead and not m.downed


func _have_men() -> bool:
	return alive(0) or alive(1)



func _who(i: int) -> int:
	if alive(i):
		return i
	return 1 - i if alive(1 - i) else -1




func _go(p: int) -> void :
	ph = p
	t = 0.0
	_going = [Vector3.INF, Vector3.INF]
	_arrived = INF

	_at_wheels = false
	match p:
		Ph.TO_TRAIL:


			var door: = _sill(1)
			_left = door.distance_squared_to(rig.handle_w(0)) < door.distance_squared_to(rig.handle_w(1))
		Ph.SHIFT_LIFT:

			ld = Ld.IDLE
			lt = 0.0
			holding = false
			gn = Gn.SIGHT
			gt = 0.0
		Ph.PUSH:
			_push_axle = rig.axle




			if absf(wrapf(lay_yaw - rig.yaw, - PI, PI)) > CLEAR_PAST and not PitTow.in_pit(veh):
				launcher.crew_drive(_clear_point())
		Ph.SWING, Ph.SHIFT_SWING, Ph.PACK_SWING:
			_yaw_from = rig.yaw
		Ph.SERVING:
			gn = Gn.SIGHT
			gt = 0.0
			if ld == Ld.IDLE:
				ld = Ld.TO_TRUCK
				lt = 0.0



func tick(delta: float) -> void :
	if veh == null or not is_instance_valid(veh):
		return
	t += delta
	_clock += delta

	for i in 2:
		if men[i] != null and ( not is_instance_valid(men[i]) or men[i].dead):
			_drop_man(i)
	if ph > Ph.OUT and ph != Ph.LOST and not _have_men():
		_lose()
		return
	match ph:
		Ph.RIDING, Ph.LOST:
			return
		Ph.STOP:
			if t >= T_STOP:
				_make_men()
				_go(Ph.OUT)
		Ph.OUT:
			_tick_out()
			if t >= T_OUT:
				_go(Ph.TO_TRAIL)
		Ph.TO_TRAIL, Ph.PACK_TO_TRAIL:
			if _walk_to_stations(RUN) or t > TIME_OUT:
				_go(Ph.UNHITCH if ph == Ph.TO_TRAIL else Ph.PACK_LIFT)
		Ph.UNHITCH:
			_hold_still()
			var k: = AtgmDrill.seg(t, 0.25, T_UNHITCH)
			rig.hold_trail(rig.lunette_w(), rig.towed_lift() + UNHITCH_RISE * k, true)
			if t >= T_UNHITCH:
				_go(Ph.PUSH)
		Ph.PUSH, Ph.PACK_PUSH:
			_tick_push(delta)
		Ph.SWING, Ph.SHIFT_SWING, Ph.PACK_SWING:
			_tick_swing(delta)
		Ph.LOWER, Ph.SHIFT_LOWER:
			_hold_still()
			var k: = 1.0 - AtgmDrill.seg(t, 0.1, T_LOWER)
			rig.hold_trail(rig.end_at(rig.yaw), rig.towed_lift() * k, true)
			if t >= T_LOWER:
				rig.emplace()
				_go(Ph.TO_POSTS if ph == Ph.LOWER else Ph.SERVING)
				if ph == Ph.SERVING:
					_lay_now()
		Ph.TO_POSTS:
			_lay_now()
			var g: = _who(0)
			var arrived: = true
			if g >= 0:
				arrived = _walk(g, _post_gunner(), RUN) and arrived
			if alive(1) and g != 1:
				_walk(1, _post_tail(), RUN)
			if arrived or t > TIME_OUT:
				_go(Ph.LAY)
		Ph.LAY:


			if _past_traverse():
				_go(Ph.SHIFT_LIFT)
			else:
				_lay_now()
				_to_wheels()
				_crank(delta)
				_tick_loader(delta)
				if t >= T_LAY_MIN and rig.laid():
					_go(Ph.SERVING)
		Ph.PACK_LEVEL:

			rig.lay(HowitzerRig.TRAVEL_ELEV, 0.0)
			var g2: = _who(0)
			if g2 >= 0 and not _walk(g2, _post_gunner(), RUN, 0.18):
				pass
			else:
				_hold_post(0)
				_crank(delta)
			if alive(1) and g2 != 1:
				_walk(1, _station(1), RUN)
			if rig.laid() or t > TIME_OUT * 3.0:
				_go(Ph.PACK_TO_TRAIL)
		Ph.SERVING:


			if _past_traverse():
				_go(Ph.SHIFT_LIFT)
			else:
				if lay_yaw != _laid_yaw or lay_elev != _laid_elev:
					_lay_now()
				_tick_loader(delta)
				_tick_gunner(delta)
		Ph.SHIFT_LIFT:
			if _arrived == INF and (_walk_to_stations(RUN) or t > TIME_OUT):
				_arrived = t
			var since: = t - _arrived if _arrived != INF else 0.0
			rig.hold_trail(rig.end_at(rig.yaw), rig.towed_lift() * AtgmDrill.seg(since, 0.15, T_LIFT), true)
			if _arrived != INF:
				_hold_still()
				if since >= T_LIFT:
					_go(Ph.SHIFT_SWING)
		Ph.PACK_LIFT:
			_hold_still()
			var k: = AtgmDrill.seg(t, 0.15, T_LIFT)
			rig.hold_trail(rig.end_at(rig.yaw), rig.towed_lift() * k, true)
			if t >= T_LIFT:
				_go(Ph.PACK_SWING)
		Ph.PACK_HITCH:
			_hold_still()
			var k: = AtgmDrill.seg(t, 0.2, T_HITCH)
			var p: = rig.pintle_w()
			rig.hold_trail(Vector3(p.x, 0.0, p.z), rig.towed_lift() + UNHITCH_RISE * (1.0 - k), false)
			if t >= T_HITCH:
				rig.hitch_on()
				_go(Ph.PACK_TO_CAB)
		Ph.PACK_TO_CAB:
			var done: = true
			for i in 2:
				if alive(i):
					done = _walk(i, _sill(i), RUN) and done
			if done or t > TIME_OUT:
				_go(Ph.PACK_IN)
		Ph.PACK_IN:
			_tick_in()
			if t >= T_IN:
				_put_away_men()
				_go(Ph.RIDING)
	_pose_doors()
	rig.tick_laid(delta)





func _make_men() -> void :
	if not game.has_method("_make_soldier") or not game.has_method("_attach_brain"):
		return
	var sq = _section()
	if sq == null:
		return
	_pick_doors()
	for i in 2:
		if men[i] != null and is_instance_valid(men[i]) and not men[i].dead:
			continue
		var seat: = _seat(i)
		var out: = _sill(i) - seat
		out.y = 0.0
		var cls: = SoldierClass.make(SoldierClass.Kind.RIFLEMAN)
		var s: Soldier = game._make_soldier(veh.team, "%s_gun%d_%d" % [veh.name, i, game.soldiers.size()], 
			Vector3(seat.x, veh.global_position.y, seat.z), out.normalized() if out.length_squared() > 0.01\
			else Vector3.FORWARD, cls, i == 0)
		if s == null:
			continue
		s.force = int(veh.force)
		if records[i] != null:
			s.record = records[i]
		var b: SoldierBrain = game._attach_brain(s, sq)
		if sq.leader == null or not is_instance_valid(sq.leader):
			sq.leader = b
		b.lend_body()
		s.set_meta(&"howitzer", true)
		men[i] = s
		_attach(i)


func _attach(i: int) -> void :
	if drills[i] != null:
		drills[i].detach()
	drills[i] = HowitzerDrill.new(self, men[i], i)


func _drop_man(i: int) -> void :
	if drills[i] != null:
		drills[i].detach()
		drills[i] = null
	var m = men[i]
	if m != null and is_instance_valid(m):
		if m.has_meta(&"howitzer"):
			m.remove_meta(&"howitzer")
		records[i] = m.record if not m.dead else null
	men[i] = null
	if i == 1:
		holding = false



func _section():
	if squad != null and is_instance_valid(squad):
		return squad
	var sq: = Squad.new()
	sq.name = "%s_GunCrew" % veh.name
	sq.team = veh.team
	sq.game = game
	sq.player = true
	sq.set_meta(&"howitzer_crew", true)
	game.add_child(sq)
	game.squads.append(sq)
	if game.has_method("default_objective"):
		sq.objective = game.default_objective(veh.team, veh.global_position)
	squad = sq
	return sq



func _put_away_men() -> void :
	for i in 2:
		var m = men[i]
		if drills[i] != null:
			drills[i].detach()
			drills[i] = null
		men[i] = null
		if m == null or not is_instance_valid(m) or m.dead:
			continue
		records[i] = m.record
		if m.has_meta(&"howitzer"):
			m.remove_meta(&"howitzer")
		if game.has_method("unhook_soldier"):
			game.unhook_soldier(m)
		m.vanish()
	holding = false
	loaded = false




func abandon() -> void :
	for i in 2:
		var m = men[i]
		if drills[i] != null:
			drills[i].detach()
			drills[i] = null
		men[i] = null
		if m == null or not is_instance_valid(m) or m.dead:
			continue
		if m.has_meta(&"howitzer"):
			m.remove_meta(&"howitzer")
		m.ride_clip = null
		m.ride_weight = 0.0
		if m.brain != null and is_instance_valid(m.brain):
			m.brain.take_body_back()
	if squad != null and is_instance_valid(squad):
		squad.remove_meta(&"howitzer_crew")
		squad.player = bool(veh.player) if veh != null and is_instance_valid(veh) else false
	holding = false
	rig.cord_to = Vector3.INF
	if ph != Ph.RIDING:
		ph = Ph.LOST
		t = 0.0


func _lose() -> void :
	abandon()
	ph = Ph.LOST
	t = 0.0




func _body_marker(name: String) -> Vector3:
	var n: = veh.get_node_or_null("Model/Body/" + name) as Node3D
	return n.global_position if n != null else veh.global_position




func _seat(i: int) -> Vector3:
	return _body_marker("SeatL" if _door[i] == 0 else "SeatR")


func _sill(i: int) -> Vector3:
	var p: = _body_marker("SillL" if _door[i] == 0 else "SillR")
	return Vector3(p.x, veh.global_position.y, p.z)



var _door: = [0, 1]





func _pick_doors() -> void :
	_door = [0, 1]
	var map = game.get("map") if game != null else null
	if map == null:
		return
	var free: = [true, true]
	for d in 2:
		var p: = _body_marker("SillL" if d == 0 else "SillR")
		var out: = p - veh.global_position
		out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.01 else Vector3.ZERO
		for k: float in [0.0, 0.45]:
			if map.is_solid_world(p + out * k):
				free[d] = false
	for i in 2:
		if not free[i] and free[1 - i]:
			_door[i] = 1 - i





const SIDE_OUT: = 0.5


const ALONG: = 0.25

const END_PAST: = 0.46


func _station(i: int) -> Vector3:
	var side: = _handle_side(i)
	var h: = rig.handle_w(side)
	var out: = rig.left() * (1.0 if side == 0 else -1.0)
	var p: = h + out * SIDE_OUT + rig.ahead() * ALONG
	return Vector3(p.x, rig.axle.y, p.z)


func _handle_side(i: int) -> int:
	if not alive(1 - i):

		var me: Vector3 = men[i].global_position if alive(i) else _sill(i)
		return 0 if me.distance_squared_to(rig.handle_w(0)) <= me.distance_squared_to(rig.handle_w(1)) else 1
	var loader_side: = 0 if _left else 1
	return loader_side if i == 1 else 1 - loader_side




const BEHIND_WHEEL: = 0.42


func _post_gunner() -> Vector3:
	if rig._hands[0] != null:
		var w: = rig.hand_w(0) - rig.ahead() * BEHIND_WHEEL + rig.left() * 0.04
		return Vector3(w.x, rig.axle.y, w.z)
	var p: = rig.breech_w() + rig.left() * 0.8 - rig.ahead() * 0.05
	return Vector3(p.x, rig.axle.y, p.z)





const AT_WHEELS: = 0.32

const REACH_WHEELS: = 1.2
var cranked: = false


var _kept_off: = 0.0
var _at_wheels: = false







func _crank(delta: float) -> void :
	cranked = false
	var i: = _who(0)
	if i < 0 or not alive(i):
		return
	if not (rig.cranking(0) or rig.cranking(1)):
		_kept_off = 0.0
		return
	var at: Vector3 = men[i].global_position
	var post: = _post_gunner()
	var off: = Vector2(at.x - post.x, at.z - post.z).length()
	if off <= AT_WHEELS:
		_at_wheels = true
	elif off > REACH_WHEELS:
		_at_wheels = false
	if not _at_wheels and _kept_off < TIME_OUT:
		_kept_off += delta
		return
	cranked = rig.crank(delta)





func _to_wheels() -> void :
	var g: = _who(0)
	if g < 0:
		return

	if g == 1 and (ld == Ld.TO_TRUCK or ld == Ld.FETCH or ld == Ld.CARRY or ld == Ld.LOAD):
		return
	if _walk(g, _post_gunner(), RUN, 0.18):
		men[g].face(rig.ahead())



func _post_lanyard() -> Vector3:
	var p: = rig.breech_rest_w() + rig.left() * 1.15 - rig.ahead() * 0.65
	return Vector3(p.x, rig.axle.y, p.z)



func _post_load() -> Vector3:
	var p: = rig.breech_rest_w() - rig.left() * 0.62 - rig.ahead() * 0.42
	return Vector3(p.x, rig.axle.y, p.z)


func _post_clear() -> Vector3:
	var p: = rig.breech_rest_w() - rig.left() * 1.35 - rig.ahead() * 0.25
	return Vector3(p.x, rig.axle.y, p.z)



func _post_tail() -> Vector3:
	var p: = _body_marker("Tailgate")
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.01 else Vector3.BACK
	var q: = p + back * 0.52
	return Vector3(q.x, veh.global_position.y, q.z)


func tailgate_w() -> Vector3:
	return _body_marker("Tailgate")



func _clear_point() -> Vector3:
	var fwd: = - veh.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3.FORWARD
	var side: = Vector3( - fwd.z, 0.0, fwd.x)
	var map = game.get("map")

	var from: = _post_load()
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.01 else Vector3.BACK
	var tail_off: = (_post_tail() - veh.global_position).dot(back)




	if HowitzerLauncher.gun_ground_on:
		var off: = _pull_off(veh.global_position, fwd, from, false)
		if off != Vector3.INF:
			return off
	if HowitzerLauncher.gun_room_on:
		var best: = Vector3.INF
		var best_score: = - INF
		for s: float in [1.0, -1.0]:
			for ahead: float in [CLEAR_AHEAD, CLEAR_AHEAD + 5.0]:
				var p: Vector3 = veh.global_position + fwd * ahead + side * s * CLEAR_SIDE
				if map != null and ( not map.covers(p) or map.is_vehicle_blocked(p)):
					continue
				var walk_ok: bool = map == null or map.walk_clear(from, p + back * tail_off)
				var score: = minf(_room_from_others(p), ROOM_ENOUGH) + (6.0 if walk_ok else 0.0)\
				- (ahead - CLEAR_AHEAD) * 0.3 - (0.01 if s < 0.0 else 0.0)
				if score > best_score:
					best_score = score
					best = p
		if best != Vector3.INF:
			return best
	var first: = Vector3.INF
	for s: float in [1.0, -1.0]:
		var p: Vector3 = veh.global_position + fwd * CLEAR_AHEAD + side * s * CLEAR_SIDE
		if map == null:
			return p
		if not map.covers(p) or map.is_vehicle_blocked(p):
			continue
		if first == Vector3.INF:
			first = p
		if map.walk_clear(from, p + back * tail_off):
			return p
	if first != Vector3.INF:
		return first
	return veh.global_position + fwd * (CLEAR_AHEAD + CLEAR_SIDE)







const PULL_ROOM: = 2.0


func _pull_off(pos: Vector3, fwd: Vector3, from: Vector3, strict: bool) -> Vector3:
	var side: = Vector3( - fwd.z, 0.0, fwd.x)
	var map = game.get("map")
	var vb: = veh.global_transform.basis.z
	vb.y = 0.0
	vb = vb.normalized() if vb.length_squared() > 0.01 else Vector3.BACK
	var tail_off: = (_post_tail() - veh.global_position).dot(vb)
	var best: = Vector3.INF
	var best_score: = - INF
	for c: Vector2 in [Vector2(1.0, CLEAR_AHEAD), Vector2(-1.0, CLEAR_AHEAD), Vector2(1.0, CLEAR_AHEAD + 5.0), 
			Vector2(-1.0, CLEAR_AHEAD + 5.0), Vector2(0.0, 12.0), Vector2(0.0, 17.0)]:
		var p: Vector3 = pos + fwd * c.y + side * c.x * CLEAR_SIDE
		if map != null and ( not map.covers(p) or map.is_vehicle_blocked(p)):
			continue
		var room: = _room_from_others(p)
		var lane: bool = HowitzerLauncher.on_door_lane(game, p, 3.0)
		if strict and (room < PULL_ROOM or lane):
			continue
		var walk_ok: bool = map == null or map.walk_clear(from, p - fwd * tail_off)
		var score: = minf(room, ROOM_ENOUGH) + (6.0 if walk_ok else 0.0) - (c.y - CLEAR_AHEAD) * 0.3\
		- (0.01 if c.x < 0.0 else 0.0) - (3.0 if c.x == 0.0 else 0.0) - (20.0 if lane else 0.0)
		if score > best_score:
			best_score = score
			best = p
	return best




func pull_off_from(pos: Vector3, fwd: Vector3) -> Vector3:
	return _pull_off(pos, fwd, pos - fwd * HowitzerLauncher.ROOM_BACK, true)




const ROOM_ENOUGH: = 10.0


func _room_from_others(p: Vector3) -> float:
	var room: = INF
	for v in game.vehicles:
		if not is_instance_valid(v) or v == veh or v.dead:
			continue
		if v is Helicopter and (v as Helicopter).airborne():
			continue
		var hv: Vector3 = Vehicle.HULL[v.kind] if v.kind < Vehicle.HULL.size() else Vector3(3.0, 2.0, 6.0)
		var q: Vector3 = v.global_position
		room = minf(room, Vector2(q.x - p.x, q.z - p.z).length() - maxf(hv.x, hv.z) * 0.5)



		if v.launcher is HowitzerLauncher:
			var site: Vector3 = (v.launcher as HowitzerLauncher).gun_ground()
			room = minf(room, Vector2(site.x - p.x, site.z - p.z).length() - 4.5)
	return room







const STATION_NEAR: = 1.4





func _walk(i: int, to: Vector3, speed: float, near: = 0.32, vel: = Vector3.ZERO) -> bool:
	var m = men[i]
	if m == null or not is_instance_valid(m) or m.dead:
		return true
	var here: Vector3 = m.global_position
	var flat: = Vector2(to.x - here.x, to.z - here.z)
	if flat.length() <= near and vel.length_squared() < 0.01:
		if m.is_moving():
			m.halt()
		_going[i] = Vector3.INF
		_stall_d[i] = INF
		return true


	var still: = vel.length_squared() < 0.01
	if HowitzerLauncher.gun_ground_on and still and _held(i, to):
		if m.is_moving():
			m.halt()
		return true
	if flat.length() < STATION_NEAR or not still:
		m.keep_station(to, vel)
		_going[i] = Vector3.INF
		if flat.length() <= near:
			return true



		return still and _stalled(i, to, flat.length())
	var was: Vector3 = _going[i]
	var fresh: = was == Vector3.INF or Vector2(was.x - to.x, was.z - to.z).length() > 0.25
	if fresh or not m.is_moving():
		m.follow(_way(here, to), speed)
		_going[i] = to
		if fresh:
			_blk_n[i] = 0
			_blk_at[i] = here
			_blk_since[i] = _clock
	if HowitzerLauncher.gun_ground_on and not fresh and _blocked(i, here):
		if int(_blk_n[i]) == 0:

			_blk_n[i] = 1
			var map = game.get("map") if game != null else null
			var path: PackedVector3Array = map.find_path(here, to) if map != null else PackedVector3Array()
			m.follow(path if not path.is_empty() else PackedVector3Array([to]), speed)
			_blk_at[i] = here
			_blk_since[i] = _clock
		else:
			_hold(i, to)
			m.halt()
			_going[i] = Vector3.INF
			return true
	m.face_travel()
	return false







const STALL_S: = 1.6
static var stall_on: = not UserArgs.args.has("--oldcrewstall")

var _stall_d: Array = [INF, INF]
var _stall_to: Array = [Vector3.INF, Vector3.INF]
var _stall_since: Array = [0.0, 0.0]

var _clock: = 0.0


func _stalled(i: int, to: Vector3, d: float) -> bool:
	if not stall_on:
		return false
	var was: Vector3 = _stall_to[i]
	var same: = was != Vector3.INF and Vector2(was.x - to.x, was.z - to.z).length() <= 0.25
	if not same or d < float(_stall_d[i]) - 0.05:
		_stall_to[i] = to
		_stall_d[i] = d
		_stall_since[i] = _clock
		return false
	return _clock - float(_stall_since[i]) >= STALL_S





func _way(from: Vector3, to: Vector3) -> PackedVector3Array:
	var r: = _route(from, to)


	if HowitzerLauncher.gun_ground_on:
		r = _round_hulls(from, r)
	var map = game.get("map") if game != null else null


	if map == null or PitTow.in_pit(veh):
		return r
	var a: = from
	var clear: = true
	for w in r:
		if not map.walk_clear(a, w):
			clear = false
			break
		a = w
	if clear:
		return r
	var path: PackedVector3Array = map.find_path(from, to)
	return path if not path.is_empty() else r



func _route(from: Vector3, to: Vector3) -> PackedVector3Array:
	return _route_past(veh.global_transform, Vehicle.HULL[veh.kind] * 0.5 + Vector3(0.45, 0.0, 0.45), from, to)




static func _route_past(xf: Transform3D, box: Vector3, from: Vector3, to: Vector3) -> PackedVector3Array:
	var inv: = xf.affine_inverse()
	var a: = inv * from
	var b: = inv * to

	var t0: = 0.0
	var t1: = 1.0
	var d: = b - a
	for axis in [0, 2]:
		var p0: float = a[axis]
		var dd: float = d[axis]
		var lim: float = box[axis]
		if absf(dd) < 1e-05:
			if absf(p0) > lim:
				return PackedVector3Array([to])
			continue
		var u0: = ( - lim - p0) / dd
		var u1: = (lim - p0) / dd
		if u0 > u1:
			var tmp: = u0
			u0 = u1
			u1 = tmp
		t0 = maxf(t0, u0)
		t1 = minf(t1, u1)
		if t0 > t1:
			return PackedVector3Array([to])

	var cx: = box.x * (1.0 if a.x >= 0.0 else -1.0)
	var cz: = box.z * (1.0 if b.z >= 0.0 else -1.0)
	var corner: = xf * Vector3(cx, 0.0, cz)
	return PackedVector3Array([Vector3(corner.x, from.y, corner.z), to])





const BLOCK_S: = 1.1
const BLOCK_AGAIN_S: = 0.6
const BLOCK_MOVE: = 0.45

const HOLD_S: = 30.0
var _blk_at: Array = [Vector3.INF, Vector3.INF]
var _blk_since: Array = [0.0, 0.0]
var _blk_n: Array = [0, 0]
var _held_to: Array = [Vector3.INF, Vector3.INF]
var _held_until: Array = [0.0, 0.0]

var holds: = 0


func _blocked(i: int, here: Vector3) -> bool:
	var at0: Vector3 = _blk_at[i]
	if at0 == Vector3.INF or Vector2(here.x - at0.x, here.z - at0.z).length() > BLOCK_MOVE:
		_blk_at[i] = here
		_blk_since[i] = _clock
		return false
	return _clock - float(_blk_since[i]) >= (BLOCK_S if int(_blk_n[i]) == 0 else BLOCK_AGAIN_S)


func _hold(i: int, to: Vector3) -> void :
	_held_to[i] = to
	_held_until[i] = _clock + HOLD_S
	_stall_d[i] = INF
	holds += 1


func _held(i: int, to: Vector3) -> bool:
	var h: Vector3 = _held_to[i]
	if h == Vector3.INF or _clock >= float(_held_until[i]):
		return false
	return Vector2(h.x - to.x, h.z - to.z).length() <= 0.3



func _round_hulls(from: Vector3, r: PackedVector3Array) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var a: = from
	for w in r:
		var best: = PackedVector3Array()
		var best_d: = INF
		for v in game.vehicles:
			if not is_instance_valid(v) or v == veh or (v is Helicopter and (v as Helicopter).airborne()):
				continue
			var q: Vector3 = v.global_position
			var d: = Vector2(q.x - a.x, q.z - a.z).length()
			if d > 30.0 or d >= best_d:
				continue
			var hv: Vector3 = Vehicle.HULL[v.kind] if v.kind < Vehicle.HULL.size() else Vector3(3.0, 2.0, 6.0)
			var leg: = _route_past(v.global_transform, hv * 0.5 + Vector3(0.45, 0.0, 0.45), a, w)
			if leg.size() > 1:
				best_d = d
				best = leg
		if best.is_empty():
			out.append(w)
		else:
			out.append_array(best)
		a = w
	return out


func _walk_to_stations(speed: float) -> bool:
	var done: = true
	for i in 2:
		if alive(i):
			done = _walk(i, _station(i), speed) and done
	if done:
		_face_trail()
	return done



func _face_trail() -> void :
	for i in 2:
		if alive(i):
			var side: = _handle_side(i)
			men[i].face( - rig.left() * (1.0 if side == 0 else -1.0))


func _hold_still() -> void :
	for i in 2:
		if alive(i):
			var m = men[i]
			if m.is_moving():
				m.halt()
	_face_trail()


func _hold_post(i: int) -> void :
	var g: = _who(i)
	if g < 0:
		return
	var m = men[g]
	if m.is_moving() and Vector2(m.global_position.x - _post_gunner().x, 
			m.global_position.z - _post_gunner().z).length() < 0.4:
		m.halt()
	m.face(rig.ahead())


static func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 0.0001 else Vector3.FORWARD




func _hands_end() -> Vector3:
	var n: = 0
	var at: = Vector3.ZERO
	for i in 2:
		if alive(i):
			var m = men[i]
			var p: Vector3 = m.global_position
			if not alive(1 - i):
				var side: = _handle_side(i)
				p -= rig.left() * (1.0 if side == 0 else -1.0) * SIDE_OUT
			at += p
			n += 1
	if n == 0:
		return rig.end_at(rig.yaw)
	at /= float(n)
	var back: = Vector3(sin(rig.yaw), 0.0, cos(rig.yaw))
	var p2: = at + back * (END_PAST + ALONG)
	return Vector3(p2.x, rig.axle.y, p2.z)




func _tick_out() -> void :


	for i in 2:
		if not alive(i):
			continue
		var m = men[i]
		_ghost(i, t < T_OUT - 0.08)
		var k: = AtgmDrill.seg(t, T_DOOR * 0.6, T_OUT)
		var from: = _seat(i)
		var to: = _sill(i)
		var p: = from.lerp(to, k)
		p.y = lerpf(from.y, to.y, k * k) + sin(k * PI) * 0.18
		m.global_position = p
		m.face(_flat(to - from))


func _tick_in() -> void :
	for i in 2:
		if not alive(i):
			continue
		var m = men[i]
		_ghost(i, true)
		var k: = AtgmDrill.seg(t, T_DOOR * 0.8, T_IN - 0.35)
		var from: = _sill(i)
		var to: = _seat(i)
		var p: = from.lerp(to, k)
		p.y = lerpf(from.y, to.y, sqrt(k))
		m.global_position = p
		m.face(_flat(to - from))
		if k >= 0.98:
			m.visible = false




func _ghost(i: int, on: bool) -> void :
	var m = men[i]
	if m == null or not is_instance_valid(m):
		return
	if on and _masks[i] < 0:
		_masks[i] = int(m.collision_mask)
		m.collision_mask = 0
	elif not on and _masks[i] >= 0:
		m.collision_mask = _masks[i]
		_masks[i] = -1


func _tick_push(_delta: float) -> void :
	var packing: = ph == Ph.PACK_PUSH
	var dest: = Vector3.ZERO
	if packing:

		var p: = rig.pintle_w()
		dest = Vector3(p.x, rig.axle.y, p.z)
	else:

		dest = _end_from_axle(_push_axle + rig.ahead() * (PitTow.PUSH if PitTow.in_pit(veh) else PUSH_DIST))

	var end_now: = rig.end_at(rig.yaw)
	var shift: = dest - end_now
	var done: = true

	var way: = rig.ahead() if not packing else - rig.ahead()
	var to_go: = Vector2(shift.x, shift.z).length()
	var pace: = way * HEAVE * clampf(to_go / 0.6, 0.15, 1.0)
	for i in 2:
		if alive(i):
			var st: = _station(i) + way * minf(to_go, 0.35)
			done = _walk(i, st, HEAVE, 0.12, pace) and done
			men[i].face(way)
	done = to_go < 0.1
	rig.hold_trail(_hands_end(), rig.towed_lift() + (UNHITCH_RISE if packing else 0.0), false)
	var gap: = Vector2(rig.end_at(rig.yaw).x - dest.x, rig.end_at(rig.yaw).z - dest.z).length()
	if gap < 0.12 or done or t > TIME_OUT:
		if t > TIME_OUT or done:
			rig.hold_trail(dest, rig.towed_lift(), false)
		_go(Ph.PACK_HITCH if packing else Ph.SWING)



func _end_from_axle(axle_at: Vector3) -> Vector3:
	return axle_at + Vector3(sin(rig.yaw), 0.0, cos(rig.yaw)) * rig.trail_len


func _tick_swing(_delta: float) -> void :
	var goal: = lay_yaw
	if ph == Ph.PACK_SWING:
		var p: = rig.pintle_w()
		goal = atan2(p.x - rig.axle.x, p.z - rig.axle.z)
	var off: = wrapf(goal - rig.yaw, - PI, PI)

	var step: = clampf(off, -0.35, 0.35)
	var next_yaw: = rig.yaw + step
	var done: = true
	for i in 2:
		if alive(i):
			var here: = _station(i)
			var lead: = clampf(step, -0.12, 0.12)
			var there: = rig.axle + (here - rig.axle).rotated(Vector3.UP, lead)

			var radial: = _flat(here - rig.axle)
			var tangent: = Vector3.UP.cross(radial) * (1.0 if step >= 0.0 else -1.0)
			var pace: = tangent * HEAVE * clampf(absf(off) / 0.25, 0.15, 1.0)
			done = _walk(i, Vector3(there.x, rig.axle.y, there.z), HEAVE, 0.1, pace) and done
			men[i].face(tangent)
	rig.hold_trail(_hands_end(), rig.towed_lift(), true)
	if absf(off) < deg_to_rad(1.5) or t > TIME_OUT + absf(wrapf(goal - _yaw_from, - PI, PI)) * 3.0:
		rig.yaw = goal
		rig.hold_trail(rig.end_at(goal), rig.towed_lift(), true)
		match ph:
			Ph.SWING: _go(Ph.LOWER)
			Ph.SHIFT_SWING: _go(Ph.SHIFT_LOWER)
			Ph.PACK_SWING: _go(Ph.PACK_PUSH)
	elif done and absf(step) < 0.02:
		rig.yaw = next_yaw




func _tick_loader(delta: float) -> void :
	lt += delta
	var i: = _who(1)
	if i < 0:
		return
	if i == 0 and gn != Gn.SIGHT:
		return
	var spare: int = int(launcher.rounds) - (1 if loaded else 0) - (1 if holding else 0)
	match ld:
		Ld.IDLE:
			if not loaded and not holding and spare > 0:
				_ld(Ld.TO_TRUCK)
			elif i == 1:

				if _walk(i, _post_clear(), RUN):
					men[i].face(rig.ahead())
		Ld.TO_TRUCK:
			if _walk(i, _post_tail(), RUN) or lt > TIME_OUT:
				_ld(Ld.FETCH)
		Ld.FETCH:
			if men[i].is_moving():
				men[i].halt()
			men[i].face(_flat(tailgate_w() - men[i].global_position))
			if lt >= T_FETCH * 0.55:
				holding = true
			if lt >= T_FETCH:
				_ld(Ld.CARRY)
		Ld.CARRY:
			if _walk(i, _post_load(), JOG, 0.2) or lt > TIME_OUT:
				_ld(Ld.LOAD)
		Ld.LOAD:
			if men[i].is_moving():
				men[i].halt()
			men[i].face(_flat(rig.breech_w() - men[i].global_position))
			if lt >= T_LOAD * 0.78 and holding:
				holding = false
				loaded = true
			if lt >= T_LOAD:
				_ld(Ld.CLEAR)
		Ld.CLEAR:
			if _walk(i, _post_clear(), RUN, 0.2) or lt > TIME_OUT:
				men[i].face(rig.ahead())
				if lt >= T_CLEAR and not loaded:
					_ld(Ld.IDLE)


func _ld(s: int) -> void :
	ld = s
	lt = 0.0


func _tick_gunner(delta: float) -> void :
	gt += delta
	var i: = _who(0)
	if i < 0:
		return
	if i == 1 and (ld == Ld.TO_TRUCK or ld == Ld.FETCH or ld == Ld.CARRY or ld == Ld.LOAD):
		return
	var m = men[i]
	match gn:
		Gn.SIGHT:
			_crank(delta)
			if _walk(i, _post_gunner(), RUN, 0.18):
				m.face(rig.ahead())
			if want_fire and loaded and rig.laid() and _loader_clear():
				_gn(Gn.READY)
		Gn.READY:
			if _walk(i, _post_lanyard(), RUN, 0.2):
				m.face(rig.ahead())
			if gt >= T_READY:
				if want_fire and loaded:
					_gn(Gn.PULL)
				elif not loaded or not want_fire:
					_gn(Gn.RECOVER)
		Gn.PULL:
			if gt >= T_PULL:
				_pulled = true
				loaded = false
				_gn(Gn.RECOVER)
		Gn.RECOVER:
			if gt >= T_RECOVER:
				_gn(Gn.SIGHT)


func _gn(s: int) -> void :
	gn = s
	gt = 0.0

	_at_wheels = false


func _loader_clear() -> bool:
	if not alive(1) or _who(1) == 0:
		return true
	return ld == Ld.CLEAR or ld == Ld.IDLE or ld == Ld.TO_TRUCK or ld == Ld.FETCH





func door_open(side: int) -> float:
	match ph:
		Ph.STOP:
			return AtgmDrill.seg(t, T_STOP - T_DOOR * 0.5, T_STOP + 0.01) * 0.25
		Ph.OUT:
			return AtgmDrill.seg(t, 0.0, T_DOOR)
		Ph.TO_TRAIL:
			return 1.0 - AtgmDrill.seg(t, 0.35 + 0.1 * side, 0.85 + 0.1 * side)
		Ph.PACK_IN:
			return AtgmDrill.seg(t, 0.0, T_DOOR) * (1.0 - AtgmDrill.seg(t, T_IN - 0.4, T_IN))
	return 0.0


func _pose_doors() -> void :
	var model: = veh.get_node_or_null("Model") as Node3D
	if model == null:
		return
	for side in 2:
		M35Truck.set_door(model, side, door_open(side))





func net_state() -> Dictionary:
	var ids: = [0, 0]
	return {"ph": ph, "t": t, "ld": ld, "lt": lt, "gn": gn, "gt": gt, "loaded": loaded, 
		"holding": holding, "axle": rig.axle, "yaw": rig.yaw, "trail": rig.trail, 
		"elev": rig.elev, "trav": rig.traverse, "men": ids}




func net_apply(d: Dictionary, man_a: Object, man_b: Object, delta: float) -> void :
	_net = true
	ph = int(d.get("ph", ph))
	t = float(d.get("t", t))
	ld = int(d.get("ld", ld))
	lt = float(d.get("lt", lt))
	gn = int(d.get("gn", gn))
	gt = float(d.get("gt", gt))
	loaded = bool(d.get("loaded", loaded))
	holding = bool(d.get("holding", holding))
	var towed: = ph == Ph.RIDING or ph == Ph.STOP or ph == Ph.OUT or ph == Ph.TO_TRAIL\
	or ph == Ph.PACK_TO_CAB or ph == Ph.PACK_IN
	if towed:
		rig.tow(delta)
	else:
		rig.axle = d.get("axle", rig.axle)
		rig.yaw = float(d.get("yaw", rig.yaw))
		rig.trail = float(d.get("trail", rig.trail))
		rig._dirty = true
	rig.lay(float(d.get("elev", rig.want_elev)), float(d.get("trav", rig.want_traverse)))
	for i in 2:
		var o: Object = man_a if i == 0 else man_b
		var s: Soldier = o as Soldier if o != null and is_instance_valid(o) else null
		if s != men[i]:
			if drills[i] != null:
				drills[i].detach()
				drills[i] = null
			men[i] = s
			if s != null:
				s.set_meta(&"howitzer", true)

				var b = s.get("brain")
				if b != null and is_instance_valid(b) and b.get("squad") != null and is_instance_valid(b.squad):
					b.squad.set_meta(&"howitzer_crew", true)
				_attach(i)
	_pose_doors()
	rig.tick_laid(delta)




static func hides_squad(sq) -> bool:
	return sq != null and is_instance_valid(sq) and sq.has_meta(&"howitzer_crew")
