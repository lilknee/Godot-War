class_name HullMotion
extends RefCounted




















































static var on: bool = not UserArgs.args.has("--olddrive")
static var momentum_on: bool = on and not UserArgs.args.has("--oldmomentum")
static var grip_on: bool = on and not UserArgs.args.has("--oldgrip")
static var slide_on: bool = on and not UserArgs.args.has("--oldslide")
static var road_on: bool = on and not UserArgs.args.has("--oldroadkeep")
static var reverse_on: bool = on and not UserArgs.args.has("--oldreverse")




static func set_all(v: bool, game: Node = null) -> void :
	on = v
	momentum_on = v
	grip_on = v
	slide_on = v
	road_on = v
	reverse_on = v
	Vehicle.REVERSE_SPEED = reverse_table()
	if game != null:
		var m = game.get("map")
		if m != null and m.has_method("hull_road_weights"):
			m.hull_road_weights()










const REVERSE_NEW: = [3.4, 3.86, 2.1, 2.8, 4.0, 2.5, 7.0, 3.4, 3.7, 3.7, 2.3, 1.9, 
	3.4, 3.7, 2.6, 7.0, 7.0, 3.86, 2.7, 3.6, 3.6, 4.1, 3.56, 4.3, 3.4, 4.5, 2.3, 3.4, 3.5]


static func reverse_table() -> Array:
	var out: Array = Vehicle.REVERSE_SPEED_BASE.duplicate()
	if not reverse_on:
		return out
	for k in mini(out.size(), REVERSE_NEW.size()):
		out[k] = maxf(float(out[k]), float(REVERSE_NEW[k]))
	return out





const PICKUP_FADE: = 0.6

const REVERSE_PICKUP: = 0.85


const COAST_TRACK: = 1.25
const COAST_WHEEL: = 0.75

const COAST_BAND: = 0.6
const BRAKE_BAND: = 1.8


const CORNER_BRAKE: = 2.6
const STOP_BRAKE: = 2.2

const OFF_ROAD_EASE: = 2.0


const FEEL_BRAKE: = 3.0


const FOLLOW_GAP: = 5.0
const FOLLOW_HEADWAY: = 0.8
const FOLLOW_GAIN: = 0.4

const FOLLOW_FLOOR: = 0.6


const FEEL_MARGIN: = 1.0
const FEEL_MARGIN_HULL: = 1.5



static func speed_step(v: Vehicle, target: float, delta: float) -> float:
	var s: float = v._speed
	var k: int = v.kind
	var slowing: = s * target < 0.0 or absf(target) < absf(s)
	if slowing:
		var excess: = absf(s) + absf(target) if s * target < 0.0 else absf(s) - absf(target)
		var coast: = COAST_TRACK if k in Vehicle.NEUTRAL_STEER else COAST_WHEEL
		var f: = clampf((excess - COAST_BAND) / BRAKE_BAND, 0.0, 1.0)
		var dec: = lerpf(coast, float(Vehicle.BRAKE[k]), f)
		var n: = move_toward(s, target, dec * delta)

		if s * n < 0.0:
			return 0.0
		return n
	var a: float = Vehicle.ACCEL[k]
	if s >= 0.0 and target > 0.0:
		var top: = maxf(float(Vehicle.TOP_SPEED[k]) * Vehicle.road_pace(k), 0.1)
		a *= clampf(1.0 - PICKUP_FADE * s / top, 1.0 - PICKUP_FADE, 1.0)
	elif target < 0.0:
		a *= REVERSE_PICKUP
	return move_toward(s, target, a * delta)



static func road_k_step(v: Vehicle, k_now: float, k_want: float, dt: float) -> float:
	if k_want >= k_now:
		return k_want
	var top: float = maxf(float(Vehicle.TOP_SPEED[v.kind]), 0.1)
	return maxf(k_want, k_now - OFF_ROAD_EASE / top * dt)




static func approach_speed(v: Vehicle, gap: float, top: float) -> float:
	var left: = maxf(gap - v._arrive_r(), 0.0)
	return clampf(sqrt(2.0 * STOP_BRAKE * left) + 0.6, 0.6, top)









const LANE_SIDE: = 0.75
const LANE_GAIN: = 0.12
const LANE_MAX: = 0.35


static func lane_keep(v: Vehicle, aim: Vector3) -> float:
	if not road_on or v._road_k <= 1.0 or v.game == null or v.game.arena == null or v.game.arena.field == null:
		return 0.0
	var f: RoadField = v.game.arena.field
	if f.distance_at(aim) >= Vehicle.ROAD_NEAR:
		return 0.0
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return 0.0
	fwd = fwd.normalized()

	var left: = Vector3(fwd.z, 0.0, - fwd.x)
	var p: = v.global_position
	var dl: = f.distance_at(p + left * LANE_SIDE)
	var dr: = f.distance_at(p - left * LANE_SIDE)

	var pull: = clampf((dr - dl) * LANE_GAIN, - LANE_MAX, LANE_MAX)
	return pull if v._speed >= 0.0 else - pull





const CORNER_EVERY: = 0.25
const CORNER_R_MIN: = 2.5




static func corner_cap(v: Vehicle, delta: float) -> float:
	v._corner_t -= delta
	if v._corner_t > 0.0:
		return v._corner_v
	v._corner_t = CORNER_EVERY
	v._corner_v = INF
	var route: PackedVector3Array = v._route
	if route.size() < 2 or v._leg >= route.size() - 1:
		return INF
	var here: = Vector3(v.global_position.x, 0.0, v.global_position.z)
	var s: = absf(v._speed)
	var look: float = Vehicle.LOOKAHEAD + s * Vehicle.LOOKAHEAD_TIME
	var reach: = s * s / (2.0 * CORNER_BRAKE) + look * 2.0 + 6.0
	var grip: = grip_of(v.kind)
	var prev: = here
	var d: = 0.0
	var cap: = INF
	var i: int = v._leg
	while i < route.size() - 1:
		var a: = Vector3(route[i].x, 0.0, route[i].z)
		var b: = Vector3(route[i + 1].x, 0.0, route[i + 1].z)
		var in_dir: = a - prev
		var out_dir: = b - a
		d += in_dir.length()
		if in_dir.length_squared() > 0.01 and out_dir.length_squared() > 0.01:
			var th: = in_dir.normalized().angle_to(out_dir.normalized())
			if th > 0.12:

				var r: = maxf(look * 0.5 / tan(minf(th, 2.9) * 0.5), CORNER_R_MIN)
				var vc: = minf(sqrt(grip * r), float(Vehicle.TURN_RATE[v.kind]) * r)
				var room: = maxf(d - look * 0.5, 0.0)
				cap = minf(cap, sqrt(vc * vc + 2.0 * CORNER_BRAKE * room))
		if d > reach:
			break
		prev = a
		i += 1
	v._corner_v = cap
	return cap





static func corner_speed(v: Vehicle, dist: float, ang: float) -> float:
	var s: = absf(sin(ang))
	if s < 0.02 or dist < 0.5:
		return v.top_speed()
	var radius: = dist / (2.0 * s)
	var by_turn: float = float(Vehicle.TURN_RATE[v.kind]) * radius
	return maxf(minf(by_turn, sqrt(grip_of(v.kind) * radius)), float(Vehicle.TOP_SPEED[v.kind]) * 0.22)






const GRIP_TRACK: = 4.0
const GRIP_WHEEL: = 4.2
const GRIP_LIGHT: = 5.2

const YAW_ACCEL: = 3.2

const WHEELBASE: = {Vehicle.Kind.TRUCK: 4.2, Vehicle.Kind.GRAD: 4.6, Vehicle.Kind.ARTILLERY: 4.8, 
	Vehicle.Kind.AMMO: 3.8, Vehicle.Kind.RADAR: 4.2, Vehicle.Kind.SCUD: 5.6, Vehicle.Kind.BM13: 4.0}


static func grip_of(k: int) -> float:
	if k in Vehicle.NEUTRAL_STEER:
		return GRIP_TRACK
	if k == Vehicle.Kind.JEEP or k == Vehicle.Kind.TECHNICAL:
		return GRIP_LIGHT
	return GRIP_WHEEL


static func wheelbase(k: int) -> float:
	return float(Vehicle.STEER_BASE.get(k, WHEELBASE.get(k, 3.8)))




static func yaw_step(v: Vehicle, steer: float, delta: float) -> float:
	var k: int = v.kind
	var s: float = v._speed
	if k in Vehicle.NEUTRAL_STEER:
		var moving: = clampf(absf(s) / maxf(float(Vehicle.TOP_SPEED[k]), 0.01), 0.0, 1.0)
		var rate: float = lerpf(float(Vehicle.PIVOT_RATE[k]), float(Vehicle.TURN_RATE[k]), moving)
		if absf(s) > 0.5:
			rate = minf(rate, maxf(GRIP_TRACK / absf(s), float(Vehicle.PIVOT_RATE[k]) * 0.5))
		if v.hull_walk != null:
			rate = v.hull_walk.turn_cap(rate)
		var want: = steer * rate * (-1.0 if s < 0.0 else 1.0)
		v._yaw_rate = move_toward(v._yaw_rate, want, YAW_ACCEL * delta)
		return v._yaw_rate * delta

	v._steer_lock = move_toward(v._steer_lock, clampf(steer, -1.0, 1.0) * Vehicle.STEER_MAX, 
		Vehicle.STEER_RATE * delta)
	var w: = s * tan(v._steer_lock) / wheelbase(k)
	var cap: float = Vehicle.TURN_RATE[k]
	if absf(s) > 0.5:
		cap = minf(cap, grip_of(k) / absf(s))
	if v.hull_walk != null:
		cap = v.hull_walk.turn_cap(cap)
	v._yaw_rate = clampf(w, - cap, cap)
	return v._yaw_rate * delta










static func note_give_up(v: Vehicle) -> void :
	if not PlayLog.on or v == null or v.net_puppet:
		return
	var against: = PackedStringArray()
	var cols: Array = []
	for i in v.get_slide_collision_count():
		var c: = v.get_slide_collision(i)
		if c.get_normal().y > 0.7:
			continue
		cols.append(c.get_collider())
	if is_instance_valid(v._turn_blocker):
		cols.append(v._turn_blocker)
	for col in cols:
		var w: = PlayLog.thing(col) if (col is Vehicle or col is Soldier) else SpotGuard._name_of(col, v.game, v.global_position)
		if not against.has(w):
			against.append(w)
	var p: = v.global_position
	var short: = "no drive" if v.dest == Vector3.INF else "%.0f m short of (%.0f,%.0f)" % [
		Vector2(v.dest.x - p.x, v.dest.z - p.z).length(), v.dest.x, v.dest.z]
	PlayLog.note("STUCK", "%s gave up its drive at %.0f,%.0f after %d backings-out, %s; against %s" % [
		PlayLog.thing(v), p.x, p.z, v.shuffles, short, ", ".join(against) if not against.is_empty() else "nothing it touched"])

























static var stall_floor: bool = not UserArgs.args.has("--oldstallfloor")
const FLOOR_NET: = 0.4
const FLOOR_S: = 1.6

static var floor_ticks: = 0


static func moving(v: Vehicle, before: Vector3, want: float, delta: float) -> bool:
	var ref: = v._move_speed if on else absf(v._speed)
	var moved: = before.distance_to(v.global_position)
	if on and stall_floor:
		if absf(want) * (0.0 if v.fuel_dry else v.mobility) >= Vehicle.CRAWL - 0.001:
			if v._floor_from == Vector3.INF or v.global_position.distance_squared_to(v._floor_from) > FLOOR_NET * FLOOR_NET:
				v._floor_from = v.global_position
				v._floor_t = 0.0
			else:
				v._floor_t += delta
				if v._floor_t > FLOOR_S:
					if moved > ref * delta * 0.4:
						floor_ticks += 1
					return false
		else:
			v._floor_from = Vector3.INF
			v._floor_t = 0.0
	return moved > ref * delta * 0.4








const SQUEEZE_CHECK: = 2.5
const SQUEEZE_LOOK: = 3.5
const SQUEEZE_K: = 0.45
const BOX_TICKS: = 3


static func squeeze_v(v: Vehicle) -> float:
	return float(Vehicle.TOP_SPEED[v.kind]) * SQUEEZE_K




static func box_reach(v: Vehicle, dir: Vector3, d: float) -> float:
	if v.collision_mask == 0:
		return d
	if v._box_n > 0:
		v._box_n -= 1
		v._box_v = maxf(v._box_v - absf(v._speed) * v.get_physics_process_delta_time(), 0.0)
		return v._box_v
	var col: = KinematicCollision3D.new()
	var got: = d
	if v.test_move(v.global_transform, Vector3(dir.x, 0.0, dir.z).normalized() * d, col, 0.001, false):
		got = col.get_travel().length()
	v._box_v = got
	v._box_n = BOX_TICKS
	return got







const KTURN_BACK: = 0.45
const KTURN_DONE: = deg_to_rad(80.0)









static var kturn_back_clear: bool = not UserArgs.args.has("--oldkturnback")
const KTURN_OPEN: = 3.5

static var kturn_backs_kept: = 0
const KTURN_TAIL: = 2.0
const KTURN_LEG_S: = 4.0






static func k_turn(v: Vehicle, ang: float, delta: float) -> Vector2:
	var side: = signf(ang) if ang != 0.0 else 1.0
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001 or v.map == null:
		return Vector2(side, float(Vehicle.TOP_SPEED[v.kind]) * 0.28)
	fwd = fwd.normalized()
	var half: float = Vehicle.HULL[v.kind].z * 0.5
	var r_min: float = wheelbase(v.kind) / tan(Vehicle.STEER_MAX)
	v._kturn_t += delta
	if v._kturn == 0:
		var nose: = v.global_position + fwd * half
		var arc: = v.map.drive_reach(nose, fwd.rotated(Vector3.UP, side * 0.7), r_min * 1.6)
		var ahead: = v.map.drive_reach(nose, fwd, r_min)
		v._kturn = 1 if arc >= r_min * 1.2 and ahead >= r_min * 0.8 else -1
		v._kturn_t = 0.0
		if v._kturn < 0:
			v.kturns += 1
	if v._kturn < 0:
		var tail: = v.global_position - fwd * half
		var behind: = v.map.drive_reach(tail, - fwd, KTURN_TAIL + 0.5)
		var done: = absf(ang) < KTURN_DONE


		if done and kturn_back_clear:
			var nose_b: = v.global_position + fwd * half
			if v.map.drive_reach(nose_b, fwd.rotated(Vector3.UP, side * 0.4), KTURN_OPEN) < KTURN_OPEN - 0.01:
				done = false
				if not TickCrew.phase or TickCrew.tally(&"HullMotion.kturn_backs_kept"):
					kturn_backs_kept += 1
		if done or behind < KTURN_TAIL or v._kturn_t > KTURN_LEG_S:
			v._kturn = 1
			v._kturn_t = 0.0
		else:
			return Vector2( - side, - float(Vehicle.REVERSE_SPEED[v.kind]) * KTURN_BACK)

	var nose2: = v.global_position + fwd * half
	if v._kturn_t > 0.8 and v.map.drive_reach(nose2, fwd.rotated(Vector3.UP, side * 0.4), 2.5) < 2.0:
		v._kturn = -1
		v._kturn_t = 0.0
		return Vector2( - side, - float(Vehicle.REVERSE_SPEED[v.kind]) * KTURN_BACK)
	return Vector2(side, float(Vehicle.TOP_SPEED[v.kind]) * 0.28)





const DEFLECT_RATE: = 0.9

const TOUCH_S: = 0.6





const CREEP_MIN: = 0.03
const CREEP_COOL: = 6

const HEAD_ON: = 0.94





static func after_move(v: Vehicle, before: Vector3, delta: float) -> void :
	v._touch_t = maxf(0.0, v._touch_t - delta)
	if v.get_slide_collision_count() == 0:
		return
	v._touch_t = TOUCH_S
	v.contacts += 1
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return
	fwd = fwd.normalized()
	var dir: = fwd if v._speed >= 0.0 else - fwd
	var d: = v.global_position - before
	d.y = 0.0
	var dl: = d.length()
	if dl > 0.002 and d.dot(dir) > 0.0:


		var md: = d / dl
		var crab: = atan2(dir.cross(md).y, dir.dot(md))
		var keep: = maxf(cos(crab), 0.0)
		if absf(crab) > 0.02:
			v.global_position = Vector3(before.x + d.x * keep, v.global_position.y, before.z + d.z * keep)
			v._speed *= keep
			v.slid += dl * (1.0 - keep)
			v.rotate_y(signf(crab) * minf(absf(crab), DEFLECT_RATE * delta))
			v._yaw_rate = 0.0
		return

	var c: = v.get_last_slide_collision()
	if c == null:
		return
	var n: = c.get_normal()
	n.y = 0.0
	if n.length_squared() < 0.01:
		return
	n = n.normalized()
	var into: = - dir.dot(n)
	if into <= 0.02:
		return
	v._speed *= sqrt(maxf(0.0, 1.0 - into * into))
	if into >= HEAD_ON:
		return
	var t: = dir - n * dir.dot(n)
	if t.length_squared() < 0.0001:
		return
	t = t.normalized()
	var ang: = atan2(dir.cross(t).y, dir.dot(t))
	v.rotate_y(signf(ang) * minf(absf(ang), DEFLECT_RATE * delta))
	v._yaw_rate = 0.0





static func turn_free(v: Vehicle, yaw: float, delta: float) -> float:
	if not slide_on or v._touch_t <= 0.0 or absf(yaw) < 0.0001 or v.collision_mask == 0:
		return yaw
	var xf: = v.global_transform
	var turned: = Transform3D(Basis(Vector3.UP, yaw) * xf.basis, xf.origin)
	var hit: = KinematicCollision3D.new()
	if not v.test_move(turned, Vector3.ZERO, hit, 0.0001, true):
		v._creep_cool = 0
		v._turn_blocker = null
		return yaw


	v._turn_blocker = hit.get_collider()
	if v._creep_cool > 0:
		v._creep_cool -= 1
		v.turn_blocks += 1
		v._yaw_rate = 0.0
		return 0.0
	var fwd: = - turned.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var step: = maxf(absf(v._speed) * delta, CREEP_MIN)
	var ways: Array = [signf(v._speed)] if absf(v._speed) > 0.05 else [1.0, -1.0]
	for k: float in [1.0, 2.0]:
		for sgn: float in ways:
			var off: = sgn * step * k
			var t2: = turned
			t2.origin += fwd * off
			if not v.test_move(t2, Vector3.ZERO, null, 0.0001, true):
				v.global_position += fwd * off
				v.crept += absf(off)
				v._turn_blocker = null
				return yaw
	v.turn_blocks += 1
	v._creep_cool = CREEP_COOL
	v._yaw_rate = 0.0
	return 0.0




static func keep_off_face(v: Vehicle, from: Vector3, along: Vector3, delta: float) -> void :
	v.global_position = from
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	var a: = Vector3(along.x, 0.0, along.z)
	if fwd.length_squared() < 0.0001 or a.length_squared() < 1e-08:
		v._speed = 0.0
		return
	fwd = fwd.normalized()
	var dir: = fwd if v._speed >= 0.0 else - fwd
	a = a.normalized()
	v._speed *= maxf(clampf(dir.dot(a), -1.0, 1.0), 0.0)
	var ang: = atan2(dir.cross(a).y, dir.dot(a))
	v.rotate_y(signf(ang) * minf(absf(ang), DEFLECT_RATE * delta))
	v._yaw_rate = 0.0





static func apart(a: Vehicle, b: Vehicle, pad: float) -> bool:
	var ha: Vector3 = Vehicle.HULL[a.kind] * 0.5
	var hb: Vector3 = Vehicle.HULL[b.kind] * 0.5
	var ax: = a.global_transform.basis.x
	var az: = a.global_transform.basis.z
	var bx: = b.global_transform.basis.x
	var bz: = b.global_transform.basis.z
	var axes: Array[Vector2] = [Vector2(ax.x, ax.z), Vector2(az.x, az.z), Vector2(bx.x, bx.z), Vector2(bz.x, bz.z)]
	var dp: = Vector2(b.global_position.x - a.global_position.x, b.global_position.z - a.global_position.z)
	for u0: Vector2 in axes:
		if u0.length_squared() < 1e-06:
			continue
		var u: = u0.normalized()
		var ra: = ha.x * absf(u.dot(Vector2(ax.x, ax.z).normalized())) + ha.z * absf(u.dot(Vector2(az.x, az.z).normalized()))
		var rb: = hb.x * absf(u.dot(Vector2(bx.x, bx.z).normalized())) + hb.z * absf(u.dot(Vector2(bz.x, bz.z).normalized()))
		if absf(dp.dot(u)) > ra + rb + pad:
			return true
	return false


















static var jam_on: bool = not UserArgs.args.has("--oldjamavoid")

const JAM_SAME: = 3.0

const JAM_HOLD_S: = 60.0

const JAM_MAX: = 6
const JAM_PTS: = 4

static var jams_noted: = 0
static var jams_closed: = 0
static var routes_round: = 0



static func note_jam(v: Vehicle, want: float) -> void :
	if not jam_on or v == null or v.net_puppet:
		return




	if not (v.kind in Vehicle.NEUTRAL_STEER):
		return
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 1e-06:
		return
	fwd = fwd.normalized()
	var lead: = fwd if want >= 0.0 else - fwd
	var at: = v.global_position + lead * (float(Vehicle.HULL[v.kind].z) * 0.5)
	at.y = 0.0
	var now: = SimClock.ms()
	var hold: = int(JAM_HOLD_S * 1000.0)
	jams_noted += 1
	var kept: Array = []
	for j: Dictionary in v._jams:
		if now < int(j.until):
			kept.append(j)
	v._jams = kept
	for j: Dictionary in v._jams:



		var near: = false
		for q: Vector3 in j.pts:
			if q.distance_to(at) < JAM_SAME:
				near = true
				break
		if near:
			j.n = int(j.n) + 1
			j.until = now + hold
			if (j.pts as Array).size() < JAM_PTS:
				(j.pts as Array).append(at)
			if int(j.n) == 2:
				jams_closed += 1
				PlayLog.note("JAM", "%s backed out twice at %.0f,%.0f: that spot is closed to it for %d s, its route asked round it" % [
					PlayLog.thing(v), at.x, at.z, int(JAM_HOLD_S)])
			return
	v._jams.append({"pts": [at], "n": 1, "until": now + hold})
	while v._jams.size() > JAM_MAX:
		v._jams.pop_front()




static func jam_spots(v: Vehicle, from: Vector3, to: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if not jam_on or v._jams.is_empty():
		return out
	var now: = SimClock.ms()
	var r: = jam_r(v)
	for j: Dictionary in v._jams:
		if int(j.n) < 2 or now >= int(j.until):
			continue
		for at: Vector3 in j.pts:
			if Vector2(at.x - from.x, at.z - from.z).length() < r or Vector2(at.x - to.x, at.z - to.z).length() < r + 0.5:
				continue
			out.append(at)
	return out



static func jam_r(v: Vehicle) -> float:
	return maxf(2.5, float(Vehicle.HULL[v.kind].x) * 0.5 + 1.0)




static func jammed_line(v: Vehicle, a: Vector3, route: PackedVector3Array) -> bool:
	if not jam_on or v._jams.is_empty() or route.is_empty():
		return false
	var spots: = jam_spots(v, a, route[route.size() - 1])
	if spots.is_empty():
		return false
	return _meets(a, route, spots, _radii(spots.size(), jam_r(v)))




static func kept_off(v: Vehicle, a: Vector3, route: PackedVector3Array) -> bool:
	return jammed_line(v, a, route) or WideHull.tight_way(v, a, route)


static func _radii(n: int, r: float) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(n)
	out.fill(r)
	return out



static func _meets(start: Vector3, route: PackedVector3Array, spots: PackedVector3Array, radii: PackedFloat32Array) -> bool:
	var prev: = Vector2(start.x, start.z)
	for p in route:
		var q: = Vector2(p.x, p.z)
		for i in spots.size():
			var s: = Vector2(spots[i].x, spots[i].z)
			if Geometry2D.get_closest_point_to_segment(s, prev, q).distance_to(s) < radii[i]:
				return true
		prev = q
	return false


static func _length(start: Vector3, route: PackedVector3Array) -> float:
	var prev: = Vector2(start.x, start.z)
	var l: = 0.0
	for p in route:
		var q: = Vector2(p.x, p.z)
		l += prev.distance_to(q)
		prev = q
	return l









static func route_for(v: Vehicle, to: Vector3) -> PackedVector3Array:
	var m: TacticalMap = v.map
	var from: = v.global_position
	var plain: PackedVector3Array = m.find_vehicle_path(from, to)
	var spots: = jam_spots(v, from, to)
	var need: = WideHull.route_need(v)
	if (spots.is_empty() and need <= 0.0) or plain.is_empty():
		return plain
	var t0: = Time.get_ticks_usec()
	var out: = _own_route(v, m, from, to, plain, spots, need)
	var us: = Time.get_ticks_usec() - t0
	own_asks += 1
	own_us += us
	own_worst_us = maxi(own_worst_us, us)
	return out




static var own_asks: = 0
static var own_us: = 0
static var own_worst_us: = 0


static func _own_route(v: Vehicle, m: TacticalMap, from: Vector3, to: Vector3, plain: PackedVector3Array, 
		spots: PackedVector3Array, need: float) -> PackedVector3Array:
	var radii: = _radii(spots.size(), jam_r(v))
	var round_jam: = not spots.is_empty() and _meets(from, plain, spots, radii)
	var tight: = WideHull.tight_on(v, from, plain, need) if need > 0.0 else Vector3.INF
	if not round_jam and tight == Vector3.INF:
		return plain
	if tight != Vector3.INF:
		spots.append(tight)
		radii.append(WideHull.SPOT_R)
	var plain_len: = _length(from, plain)
	var first: = PackedVector3Array()
	for k in WideHull.TRIES + 1:
		var r: PackedVector3Array = m.hull_route_round(from, to, spots, radii)
		if r.is_empty():
			break
		if first.is_empty():
			first = r
		var t2: = WideHull.tight_on(v, from, r, need) if need > 0.0 else Vector3.INF
		if t2 == Vector3.INF:
			if not round_jam and _length(from, r) > plain_len * WideHull.DETOUR_K + WideHull.DETOUR_ADD:
				WideHull.routes_kept += 1
				return plain
			routes_round += 1
			if not round_jam:
				WideHull.routes_wide += 1
			return r
		spots.append(t2)
		radii.append(WideHull.SPOT_R)
	if round_jam and not first.is_empty():
		routes_round += 1
		return first
	if need > 0.0:
		WideHull.routes_kept += 1
	return plain
