class_name AirEvade
extends RefCounted























































static var on: bool = not UserArgs.args.has("--noairevade")
static var debug: bool = UserArgs.args.has("--airevadedebug")

enum Mode{NONE, JINK, BREAK, MASK, OUT}
const MODE_NAME: = ["none", "weave", "break", "mask", "out"]


const GUN_KEEP: = 2.8


const JINK_LEG: = Vector2(0.8, 1.4)
const JINK_ANGLE: = deg_to_rad(40.0)
const JINK_FLOOR: = Vector2(6.5, 12.5)
const JINK_SPEED: = 1.18


const REV_TTG: = 1.45
const REV_MIN_HELD: = 0.6
const REV_AT: = 0.6
const REV_POP: = 5.0



const MAN_FLOOR: = 0.35
const MAN_GAIN: = 1.15
const MAN_TAU: = 0.2




const MASK_RINGS: = [0.0, 26.0, 44.0, 64.0]
const MASK_BEARINGS: = 12
const MASK_ALT: = 4.5
const MASK_SPARE: = 0.4
const MASK_REACH: = 3.2
const MASK_HOLD: = 3.0

const OUT_MARGIN: = 28.0
const KEEP_OUT_T: = 90.0

const OUT_FRESH: = 7.0

const UNKNOWN_REACH: = 260.0

const TELL_EVERY: = 8.0




const AHEAD: = [8.0, 16.0, 24.0, 32.0, 40.0, 50.0, 60.0, 72.0, 84.0]
const AHEAD_TURN: = [12.0, 26.0, 44.0]


const WALL_MARGIN: = 2.0
const WALL_SLOW: = 52.0
const WALL_CRAWL: = 0.3





const RING: = [14.0, 28.0, 44.0]
const RING_BEARINGS: = 12
const RING_STEP: = 6
const RING_KEEP: = 1.2

const HOLD: = 0.5

var heli: Helicopter = null
var mode: int = Mode.NONE

var jinks: = 0
var reversals: = 0
var masks: = 0
var outs: = 0
var gun_warnings: = 0

var _clock: = 0.0

var _known: = {}

var _gun_id: = 0
var _gun_t: = -1000000000.0
var _gun_ready: = 0.0
var _leg_t: = 0.0
var _jside: = 1.0
var _jlow: = true

var _mis_id: = 0
var _mis_t0: = 0.0
var _side: = 1.0
var _reversed: = false
var _pop: = false

var _mask_at: = Vector3.INF
var _mask_eye: = Vector3.INF
var _mask_ring: = -1
var _mask_cand: = Vector3.INF
var _mask_cost: = INF
var _mask_until: = 0.0

var _post: = false

var _wall_at: = INF

var _seen_h: = PackedFloat32Array()
var _seen_t: = PackedFloat32Array()

var _ring_i: = 0

var _out_id: = 0

var _last_vel: = Vector3.ZERO
var _man_k: = 0.0
var _ray: = PhysicsRayQueryParameters3D.new()


func setup(h: Helicopter) -> void :
	heli = h
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true





func gun_warning(hull: Vehicle) -> void :
	if not on or heli == null or hull == null or not is_instance_valid(hull):
		return
	if not heli.airborne() or heli.state == Helicopter.State.CRASHING:
		return
	gun_warnings += 1
	_note(hull)
	if _clock - _gun_t > GUN_KEEP:

		_gun_ready = _clock + randf_range(Helicopter.REACT.x, Helicopter.REACT.y)
		_leg_t = 0.0
	_gun_id = hull.get_instance_id()
	_gun_t = _clock



func missile_warning(m: SamMissile) -> void :
	if not on or m == null or heli == null:
		return
	var by = m.shooter
	if by != null and is_instance_valid(by) and by is Vehicle and (by as Vehicle).aad != null:
		_note(by as Vehicle)


func _note(hull: Vehicle) -> void :
	var id: = hull.get_instance_id()
	var reach: = UNKNOWN_REACH
	if hull.aad != null:
		reach = float(hull.aad.spec.get("reach", UNKNOWN_REACH))
	var e: Dictionary = _known.get(id, {})
	var tell: bool = e.is_empty() or _clock - float(e.get("told", -1000000000.0)) > TELL_EVERY

	var ready: float = float(e.get("ready", 0.0))
	if e.is_empty() or _clock - float(e.get("t", -1000000000.0)) > GUN_KEEP * 2.0:
		ready = _clock + randf_range(Helicopter.REACT.x, Helicopter.REACT.y)
	_known[id] = {"pos": hull.global_position, "reach": reach, "t": _clock, "ready": ready, 
		"told": _clock if tell else float(e.get("told", -1000000000.0))}
	if tell:
		_tell(hull)



func _tell(hull: Vehicle) -> void :
	var g = heli.game
	if g == null or Net.puppet():
		return
	var cmd = g.get("rts_commander")
	if cmd == null or not is_instance_valid(cmd):
		return
	var air = cmd.get("air")
	if air != null and air.has_method("fired_on"):
		air.fired_on(heli.veh, hull)







func tick(delta: float, missile: SamMissile, ttg: float) -> bool:
	_clock += delta
	var h: = heli
	if h == null or h.veh == null:
		return false
	var radar: = missile != null and takes(missile)
	_measure(delta, h.veh.global_position - missile.global_position if radar else Vector3.ZERO)
	if missile != null and not radar:

		if mode != Mode.NONE:
			_stand_down()
		return false
	if _known.is_empty() and missile == null:
		if mode != Mode.NONE:
			_stand_down()
		return false
	if not _may():
		_stand_down()
		return false
	if radar:
		if not Helicopter.break_on:
			return false
		_fly_missile(delta, missile, ttg)
		return true
	if _mis_id != 0:


		_mis_id = 0
		if _mask_eye != Vector3.INF and mode != Mode.MASK:
			_begin_search(_mask_eye)
			_post = true
	if _post:
		_search_step()
		if _mask_ring >= 0:

			return false
		_post = false
		if _mask_at != Vector3.INF and _mask_ok(MASK_REACH, h.veh.global_position):
			mode = Mode.MASK
			masks += 1
			_mask_until = _clock + MASK_REACH + MASK_HOLD
			if debug:
				print("[airevade] %s: down behind cover %.0f m off" % [h.veh.name, _flat(h.veh.global_position, _mask_at)])
	if mode == Mode.MASK:
		if _mask_at != Vector3.INF and _clock < _mask_until:
			_hold_mask()
			return false
		mode = Mode.NONE
	_mask_at = Vector3.INF
	_mask_ring = -1
	var gun: = _gun()
	if not gun.is_empty():
		_fly_guns(delta, gun)
		return false
	if _begin_out():
		_fly_out(delta)
		return false
	_stand_down()
	_forget()
	return false



func takes(m: SamMissile) -> bool:
	return on and m != null and int(m.spec().get("seeker", SamMissile.Seeker.IR)) != SamMissile.Seeker.IR



func _may() -> bool:
	var h: = heli
	if not h.airborne():
		return false
	var s: = h.state
	if s == Helicopter.State.LANDING or s == Helicopter.State.ROPING or s == Helicopter.State.CRASHING:
		return false
	if h.veh.bay != null and h.veh.bay.on_ropes() > 0:
		return false

	if SandboxTest.on and SandboxTest.ai_off(h.veh):
		return false
	return true


func active() -> bool:
	return mode != Mode.NONE


func _stand_down() -> void :
	if mode != Mode.NONE and debug:
		print("[airevade] %s: over (%s)" % [heli.veh.name, MODE_NAME[mode]])
	mode = Mode.NONE
	_out_id = 0
	heli.evade_speed = Helicopter.EVADE_SPEED
	heli.evade_floor = Helicopter.EVADE_FLOOR




func _command(dir: Vector3, speed_k: float, floor_alt: float, look: float, ring: = true) -> void :
	var h: = heli
	h._evade_dir = dir
	h._evade_t = maxf(h._evade_t, HOLD)
	h.evade_floor = floor_alt + _rise(dir, look, ring)
	if _wall_at < WALL_SLOW:
		speed_k = minf(speed_k, lerpf(WALL_CRAWL, 1.0, _wall_at / WALL_SLOW))
	h.evade_speed = speed_k





func _rise(dir: Vector3, look: float, ring: = true) -> float:
	_wall_at = INF
	if look <= 1.0:
		return 0.0
	var h: = heli
	var here: = h.veh.global_position
	var deck: = here.y - h._alt
	var top: = deck
	var over: = here.y - WALL_MARGIN
	_wall_at = INF
	var flat: = Vector3(h._vel.x, 0.0, h._vel.z)
	var sp: = maxf(flat.length(), 6.0)
	var going: = flat.normalized() if flat.length_squared() > 9.0 else Vector3.ZERO

	if going == Vector3.ZERO:
		going = dir



	var i: = _seen_h.size() - 1
	while i >= 0:
		if _clock > _seen_t[i]:
			_seen_h.remove_at(i)
			_seen_t.remove_at(i)
		i -= 1
	if going != Vector3.ZERO:
		for d: float in AHEAD:
			var at: = minf(d, look)
			var gy: = h._ground_under(here + going * at)
			top = maxf(top, gy)
			if gy > deck + 1.5:
				_see(gy, _clock + at / sp + 0.8)
			if gy > over:
				_wall_at = minf(_wall_at, at)
			if d > look:
				break

	if dir != Vector3.ZERO and going.dot(dir) < 0.97:
		for d: float in AHEAD_TURN:
			if d > look:
				break
			var gy2: = h._ground_under(here + dir * d)
			top = maxf(top, gy2)
			if gy2 > deck + 1.5:
				_see(gy2, _clock + d / sp + 0.8)
			if gy2 > over:
				_wall_at = minf(_wall_at, d)

	if ring:
		var n: = RING.size() * RING_BEARINGS
		for _k in RING_STEP:
			var idx: = _ring_i % n
			_ring_i += 1
			var r: float = RING[int(float(idx) / float(RING_BEARINGS))]
			var a: = TAU * float(idx % RING_BEARINGS) / float(RING_BEARINGS)
			var gy3: = h._ground_under(here + Vector3(cos(a) * r, 0.0, sin(a) * r))
			if gy3 > deck + 1.5:
				_see(gy3, _clock + RING_KEEP)
	for j in _seen_h.size():
		top = maxf(top, _seen_h[j])

		if _seen_h[j] > over:
			_wall_at = minf(_wall_at, maxf((_seen_t[j] - _clock - 0.8) * sp, 0.0))
	return maxf(top - deck, 0.0)




func _see(gy: float, until: float) -> void :
	for j in _seen_h.size():
		if absf(_seen_h[j] - gy) < 1.0:
			_seen_t[j] = maxf(_seen_t[j], until)
			_seen_h[j] = maxf(_seen_h[j], gy)
			return
	if _seen_h.size() < 16:
		_seen_h.append(gy)
		_seen_t.append(until)




func _fly_missile(_delta: float, m: SamMissile, ttg: float) -> void :
	var h: = heli
	var here: = h.veh.global_position
	var los: = here - m.global_position
	los.y = 0.0
	if los.length_squared() <= 1.0:
		_command(h._evade_dir, Helicopter.EVADE_SPEED, Helicopter.EVADE_FLOOR, 30.0)
		return
	var away: = los.normalized()
	var beam: = away.cross(Vector3.UP)
	var id: = m.get_instance_id()
	if id != _mis_id:
		_mis_id = id
		_mis_t0 = _clock
		_reversed = false
		_pop = false
		h.breaks += 1
		var flat: = Vector3(h._vel.x, 0.0, h._vel.z)
		if mode == Mode.BREAK or mode == Mode.MASK:

			pass
		elif flat.length_squared() > 4.0:
			_side = 1.0 if beam.dot(flat) >= 0.0 else -1.0
		else:
			_side = 1.0 if randf() < 0.5 else -1.0


		_begin_search(_eye_of(m))
		if debug:
			print("[airevade] %s: a missile %.1f s out, break %s" % [h.veh.name, ttg, "right" if _side > 0.0 else "left"])
	_search_step()
	_post = false



	if mode == Mode.MASK and _mask_at != Vector3.INF and _flat(here, _mask_at) < 9.0 and h._alt < MASK_ALT + 2.5:
		_mask_until = maxf(_mask_until, _clock + MASK_HOLD)
		_hold_mask()
		return
	if _mask_at != Vector3.INF and not _reversed:

		var ms: = Vector3(_mask_at.x - here.x, 0.0, _mask_at.z - here.z)
		if ms.length_squared() > 4.0 and absf(beam.dot(ms.normalized())) > 0.25 and _clock - _mis_t0 < 0.2:
			_side = 1.0 if beam.dot(ms) >= 0.0 else -1.0
	mode = Mode.BREAK




	var along: = Vector3(h._vel.x, 0.0, h._vel.z).dot(beam * _side)
	if not _reversed and ttg <= REV_TTG and _clock - _mis_t0 >= REV_MIN_HELD\
	and along >= h.top_speed * Helicopter.EVADE_SPEED * REV_AT:
		_reversed = true
		_side = - _side
		reversals += 1
		_pop = h._alt < Helicopter.EVADE_FLOOR + 2.5
		if debug:
			print("[airevade] %s: reverses %.2f s out%s" % [h.veh.name, ttg, ", up" if _pop else ""])
	var dir: = (beam * _side + away * 0.35).normalized()
	var floor_alt: = Helicopter.EVADE_FLOOR + (REV_POP if _pop else 0.0)
	_command(dir, Helicopter.EVADE_SPEED, floor_alt, 66.0)




func _eye_of(m: SamMissile) -> Vector3:
	var by = m.shooter
	if by != null and is_instance_valid(by) and by is Vehicle:
		return _eye_of_hull(by as Vehicle)
	if m.guide != null and is_instance_valid(m.guide) and m.guide.is_inside_tree():
		return m.guide.global_position
	if by != null and is_instance_valid(by) and by is Node3D:
		return (by as Node3D).global_position + Vector3.UP * 1.6
	return m.global_position


func _eye_of_hull(v: Vehicle) -> Vector3:
	if v.aad != null and v.aad.tracker() != null:
		return (v.aad.tracker() as Node3D).global_position
	return v.global_position + Vector3.UP * 2.6



func _measure(delta: float, los: Vector3) -> void :
	var h: = heli
	var acc: = (h._vel - _last_vel) / maxf(delta, 0.001)
	_last_vel = h._vel
	var k: = 0.0
	if los.length_squared() > 1.0:
		var l: = los.normalized()
		acc -= l * acc.dot(l)
		k = clampf(acc.length() / Helicopter.EVADE_ACCEL, 0.0, 1.0)
	_man_k = lerpf(_man_k, k, clampf(delta / MAN_TAU, 0.0, 1.0))




func against() -> float:
	if not on:
		return heli._evade_w
	return heli._evade_w * (MAN_FLOOR + MAN_GAIN * _man_k)




func _begin_search(eye: Vector3) -> void :
	_mask_eye = eye
	_mask_ring = 0
	_mask_cand = Vector3.INF
	_mask_cost = INF
	if mode != Mode.MASK:
		_mask_at = Vector3.INF




func _search_step() -> void :
	if _mask_ring < 0 or _mask_ring >= MASK_RINGS.size():
		return
	var h: = heli
	var space: = h.get_world_3d().direct_space_state if h.is_inside_tree() else null
	if space == null:
		_mask_ring = -1
		return
	var here: = h.veh.global_position
	var r: float = MASK_RINGS[_mask_ring]
	_ray.exclude = h._ground_exclude()
	var eye_flat: = Vector3(_mask_eye.x - here.x, 0.0, _mask_eye.z - here.z)
	var eye_d: = eye_flat.length()
	for i in (MASK_BEARINGS if r > 0.5 else 1):
		var a: = TAU * float(i) / float(MASK_BEARINGS) + float(_mask_ring) * 0.26
		var p: = Vector3(here.x + cos(a) * r, 0.0, here.z + sin(a) * r)

		if eye_d > 1.0 and Vector2(p.x - _mask_eye.x, p.z - _mask_eye.z).length() < eye_d - 12.0:
			continue

		var toward: = 0.0
		if eye_d > 1.0 and r > 0.5:
			toward = maxf((Vector3(p.x - here.x, 0.0, p.z - here.z) / r).dot(eye_flat / eye_d), 0.0)
		var cost: = r * (1.0 + 0.35 * toward)
		if cost >= _mask_cost:
			continue
		var deck: = h._ground_under(p)
		p.y = deck
		if not _hidden(space, p) or not _level(p, deck) or not _way_clear(here, p):
			continue
		_mask_cost = cost
		_mask_cand = p
	_mask_ring += 1
	if _mask_cand != Vector3.INF or _mask_ring >= MASK_RINGS.size():

		_mask_ring = -1
		if mode != Mode.MASK:
			_mask_at = _mask_cand




func _hidden(space: PhysicsDirectSpaceState3D, p: Vector3) -> bool:
	for up: float in [MASK_ALT + 2.1, MASK_ALT + heli.mast_y]:
		_ray.from = _mask_eye
		_ray.to = Vector3(p.x, p.y + up, p.z)
		if space.intersect_ray(_ray).is_empty():
			return false
	return true




func _way_clear(here: Vector3, p: Vector3) -> bool:
	var to: = Vector3(p.x - here.x, 0.0, p.z - here.z)
	var d: = to.length()
	if d < 8.0:
		return true
	var dir: = to / d
	var top: = here.y - WALL_MARGIN
	var at: = 8.0
	while at < d - 4.0:
		if heli._ground_under(here + dir * at) > top:
			return false
		at += 8.0
	return true




func _level(p: Vector3, deck: float) -> bool:
	var h: = heli
	if h.game != null and ("vehicles" in h.game):
		for v: Vehicle in h.game.vehicles:
			if v == h.veh or not is_instance_valid(v) or v.heli != null:
				continue
			if _flat(v.global_position, p) < Helicopter.LZ_CLEAR:
				return false
	for i in 6:
		var a: = TAU * float(i) / 6.0
		var q: = Vector3(p.x + cos(a) * Helicopter.LZ_RING, 0.0, p.z + sin(a) * Helicopter.LZ_RING)
		if absf(h._ground_under(q) - deck) > Helicopter.LZ_FLAT:
			return false
	return true




func _mask_ok(ttg: float, here: Vector3) -> bool:
	var h: = heli
	var d: = _flat(here, _mask_at)
	var a: = Helicopter.EVADE_ACCEL
	var v: = h.top_speed * Helicopter.EVADE_SPEED
	var along: = Vector3(h._vel.x, 0.0, h._vel.z).dot(Vector3(_mask_at.x - here.x, 0.0, _mask_at.z - here.z).normalized())\
	if d > 0.5 else 0.0

	var v0: = clampf(along, 0.0, v)
	var d_acc: = (v * v - v0 * v0) / (2.0 * a)
	var t_h: = (sqrt(v0 * v0 + 2.0 * a * d) - v0) / a if d <= d_acc else (v - v0) / a + (d - d_acc) / v
	var drop: = maxf(h._alt - MASK_ALT, 0.0)
	var vd: = Helicopter.DESCEND_RATE * Helicopter.EVADE_DIVE
	var d_va: = vd * vd / (2.0 * 5.5)
	var t_v: = sqrt(2.0 * drop / 5.5) if drop <= d_va else vd / 5.5 + (drop - d_va) / vd
	return maxf(t_h, t_v) + MASK_SPARE < ttg



func _hold_mask() -> void :
	var h: = heli
	var here: = h.veh.global_position
	var to: = Vector3(_mask_at.x - here.x, 0.0, _mask_at.z - here.z)
	var d: = to.length()
	var dir: = to / d if d > 0.5 else Vector3.ZERO




	var floor_alt: = MASK_ALT + maxf(h._alt - MASK_ALT, 0.0) / 3.0
	_command(dir, clampf(d / 14.0, 0.0, Helicopter.EVADE_SPEED), floor_alt, minf(d, 66.0), false)





func _gun() -> Dictionary:
	if _gun_id == 0 or _clock - _gun_t > GUN_KEEP or _clock < _gun_ready:
		return {}
	var hull = instance_from_id(_gun_id)
	if hull == null or not is_instance_valid(hull) or (hull as Vehicle).dead:
		_gun_id = 0
		return {}
	var e: Dictionary = _known.get(_gun_id, {})
	if e.is_empty():
		return {}
	e["pos"] = (hull as Vehicle).global_position
	return e



func ordered() -> bool:
	var h: = heli
	if h._lz != Vector3.INF or h._rope_pending:
		return true
	if not h.veh.player:
		return false
	return h.dest != Vector3.INF or (h._told_target and h._live_target() != null)



func homing() -> bool:
	return heli._going_home or heli._land_at != Vector3.INF


func _fly_guns(delta: float, gun: Dictionary) -> void :
	var h: = heli
	var here: = h.veh.global_position
	var gp: Vector3 = gun.pos
	var away: = Vector3(here.x - gp.x, 0.0, here.z - gp.z)
	away = away.normalized() if away.length_squared() > 1.0 else Vector3.FORWARD
	var base: = away
	if ordered():

		var aim: = h._flight_target()
		var to: = Vector3(aim.x - here.x, 0.0, aim.z - here.z)
		if to.length_squared() > 144.0:
			base = to.normalized()
		elif h._told_target and h._live_target() != null:


			if mode != Mode.NONE:
				_stand_down()
			return
		else:
			var flat: = Vector3(h._vel.x, 0.0, h._vel.z)
			base = flat.normalized() if flat.length_squared() > 16.0 else away
		_out_id = 0
	else:

		base = _on_map(away)
		if _out_id != _gun_id:
			_out_id = _gun_id
			outs += 1
			_drop_targets()
			if debug:
				print("[airevade] %s: under the guns %.0f m off, getting out" % [h.veh.name, _flat(here, gp)])
	if mode != Mode.JINK and debug:
		print("[airevade] %s: weaves" % h.veh.name)
	mode = Mode.JINK
	_leg_t -= delta
	if _leg_t <= 0.0:
		_leg_t = randf_range(JINK_LEG.x, JINK_LEG.y)

		if randf() < 0.82:
			_jside = - _jside
		_jlow = not _jlow if randf() < 0.75 else _jlow
		jinks += 1
	var dir: = base.rotated(Vector3.UP, JINK_ANGLE * _jside)
	_command(dir, JINK_SPEED, JINK_FLOOR.x if _jlow else JINK_FLOOR.y, 66.0)






func _begin_out() -> bool:
	if ordered() or homing():
		_out_id = 0
		return false
	var here: = heli.veh.global_position


	var fresh: = OUT_FRESH if heli.veh.player else KEEP_OUT_T
	if _out_id != 0:
		var e: Dictionary = _known.get(_out_id, {})
		if not e.is_empty() and _alive(_out_id) and _flat(here, e.pos) < float(e.reach) + OUT_MARGIN:
			return true
		_out_id = 0
	var best: = 0
	var best_d: = INF
	for id in _known:
		var k: Dictionary = _known[id]
		if _clock - float(k.t) > fresh or _clock < float(k.ready) or not _alive(id):
			continue
		var d: = _flat(here, k.pos)
		if d < float(k.reach) + OUT_MARGIN * 0.5 and d < best_d:
			best_d = d
			best = id
	if best == 0:
		return false
	_out_id = best
	outs += 1
	_drop_targets()
	if debug:
		print("[airevade] %s: getting out of a launcher's reach, %.0f m to go" % [heli.veh.name, 
			float(_known[best].reach) + OUT_MARGIN - best_d])
	return true


func _fly_out(_delta: float) -> void :
	var h: = heli
	var e: Dictionary = _known[_out_id]
	var here: = h.veh.global_position
	var away: = Vector3(here.x - (e.pos as Vector3).x, 0.0, here.z - (e.pos as Vector3).z)
	away = away.normalized() if away.length_squared() > 1.0 else Vector3.FORWARD
	mode = Mode.OUT
	_command(_on_map(away), JINK_SPEED, Helicopter.EVADE_FLOOR + 3.0, 66.0)



func _on_map(dir: Vector3) -> Vector3:
	var g = heli.game
	if g == null or g.get("arena") == null:
		return dir
	var half: = float(g.arena.half) - 14.0
	var here: = heli.veh.global_position
	var to: = here + dir * 50.0
	if absf(to.x) <= half and absf(to.z) <= half:
		return dir
	var d: = Vector3(clampf(to.x, - half, half) - here.x, 0.0, clampf(to.z, - half, half) - here.z)
	return d.normalized() if d.length_squared() > 36.0 else Vector3.ZERO



func _drop_targets() -> void :
	var h: = heli
	if h._told_target:
		return
	var t: = h._live_target()
	if t != null and (keeps_out(t.global_position) or h._keeps_out_of(t)):
		h.target_man = null
		h.target_hull = null
		h.target_struct = null
	if not h.veh.player and h.dest != Vector3.INF and h._land_at == Vector3.INF and keeps_out(h.dest):
		h.dest = edge_of(h.dest)


func _alive(id: int) -> bool:
	var hull = instance_from_id(id)
	return hull != null and is_instance_valid(hull) and not (hull as Vehicle).dead


func _forget() -> void :
	if _known.is_empty():
		return
	for id in _known.keys():
		if _clock - float(_known[id].t) > KEEP_OUT_T or not _alive(id):
			_known.erase(id)





func remembers() -> bool:
	return on and not _known.is_empty()



func keeps_out(at: Vector3) -> bool:
	if not on or _known.is_empty():
		return false
	for id in _known:
		var k: Dictionary = _known[id]
		if _clock - float(k.t) > KEEP_OUT_T or not _alive(id):
			continue
		if _flat(at, k.pos) < float(k.reach) + OUT_MARGIN * 0.5:
			return true
	return false




func edge_of(at: Vector3) -> Vector3:
	if not on or _known.is_empty():
		return at
	var here: = heli.veh.global_position
	for id in _known:
		var k: Dictionary = _known[id]
		if _clock - float(k.t) > KEEP_OUT_T or not _alive(id):
			continue
		var c: Vector3 = k.pos
		var r: = float(k.reach) + OUT_MARGIN
		if _flat(at, c) >= r - OUT_MARGIN * 0.5:
			continue
		var out: = Vector3(at.x - c.x, 0.0, at.z - c.z)
		var mine: = Vector3(here.x - c.x, 0.0, here.z - c.z)
		if mine.length_squared() < 1.0:
			mine = Vector3.FORWARD
		if out.length_squared() < 1.0 or out.normalized().dot(mine.normalized()) < 0.3:
			out = mine
		at = Vector3(c.x, at.y, c.z) + out.normalized() * r

	var g = heli.game
	if g != null and g.get("arena") != null:
		var half: = float(g.arena.half) - 14.0
		at = Vector3(clampf(at.x, - half, half), at.y, clampf(at.z, - half, half))
	return at


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
