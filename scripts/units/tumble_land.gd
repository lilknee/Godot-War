class_name TumbleLand
extends RefCounted




























enum Kind{NONE, LIE, ROLL, STAND}



const LIE_TIME: = 0.4
const ROLL_TIME: = 0.26
const STAND_TIME: = 0.3




const SHIFT_MIN: = 0.05
const SHIFT_STEP: = 0.4





const KEEP_CLEAR: = 0.06
const KEEP_UP: = 3.0
const KEEP_DOWN: = 0.8
const KEEP_MAX: = 0.7


const KEEP_AWAKE: = 3.0



const TAKE_CUT_FADE: = 0.45
const TIP_MIN: = 0.3


const POSE_EASE: = 0.15
const POSE_RELAX: = 0.5


const WAIST: = 0.92
const CROWN: = 1.72

static var enabled: = not UserArgs.args.has("--oldtumbleland")


static var seat_stands: = not UserArgs.args.has("--oldkeeplift")


static var debug_name: = ""
static var stats: = {"lie": 0, "roll": 0, "stand": 0, "turned": 0, "shifted": 0, "roomed": 0, 
	"under_copy": 0, "onto_deck": 0}


const ROOM_CLEAR: = 1.6

const ROOM_WIDE: = 0.32

const ONTO_DECK: Array[float] = [0.25, 0.45, 0.7]

var kind: = Kind.NONE
var t: = 0.0
var length: = LIE_TIME

var q0: = Quaternion.IDENTITY
var w0: = Vector3.ZERO

var lie_q: = Quaternion.IDENTITY



var from_rest: = false


var lifted: = 0.0
var lift_y: = INF
var _kept_tick: = -1

var calm_t: = 0.0




static func active(s: Soldier) -> bool:
	return s != null and s.tumble_land != null and s.tumble_land.kind != Kind.NONE






static func pivot_off_upright(s: Soldier) -> bool:
	if s == null or s._fall == null:
		return false
	var up: = s._fall.quaternion * Vector3.UP
	return up.y < 0.996 or absf(s._pivot_h) > 0.01\
	or Vector2(s._fall.position.x, s._fall.position.z).length() > 0.01




static func lying(s: Soldier) -> bool:
	if s == null or s._fall == null or rigged(s):
		return false
	return (s._fall.quaternion * Vector3.UP).y < 0.5



static func rigged(s: Soldier) -> bool:
	if s.rig_throwing():
		return true
	var f = s.body_fall
	return f != null and (int(f.phase) == 1 or int(f.phase) == 2)






static func drawn_in_world(s: Soldier) -> bool:
	if rigged(s):
		return true
	var p = s._pose
	return p != null and ((p.lie_clip != null and float(p.lie_w) > 0.002)\
	or float(p.ragdoll) > 0.002)





static func held_elsewhere(s: Soldier) -> bool:
	return s.being_dragged or s.on_stretcher != null or s.evac_claim != null\
	or s.being_healed or s.drown_t >= 0.0



static func _middle(s: Soldier) -> Vector3:
	return s._fall.position + s._fall.quaternion * (s._model.position + Vector3.UP * WAIST)


static func _for(s: Soldier) -> TumbleLand:
	if s.tumble_land == null:
		s.tumble_land = TumbleLand.new()
	return s.tumble_land





static func lie(s: Soldier, prone: = false, rest: = false) -> void :
	if not enabled or s == null or s._fall == null or s._model == null or rigged(s):
		return
	var tl: = _for(s)

	var head: = s._fall.quaternion * Vector3.UP
	var flat: = Vector3(head.x, 0.0, head.z)
	if flat.length_squared() > 0.06:
		var dyaw: = Vector3(0.0, 0.0, 1.0).signed_angle_to(flat.normalized(), Vector3.UP)
		if absf(dyaw) > 0.02:
			var back: = Quaternion(Vector3.UP, - dyaw)
			s.rotate_y(dyaw)
			s._fall.quaternion = back * s._fall.quaternion
			s._fall.position = back * s._fall.position
			s._yaw_snap = (s._yaw_snap + 1) % 256
			s._snap_turn()
			TickCrew.stat(stats, "turned")
	var q: = s._fall.quaternion
	if prone:
		tl.lie_q = Soldier.FALL_PRONE
	else:
		tl.lie_q = Soldier.FALL_SUPINE if q.angle_to(Soldier.FALL_SUPINE)\
		<= q.angle_to(Soldier.FALL_PRONE) else Soldier.FALL_PRONE
	tl.from_rest = rest
	tl._begin(s, Kind.LIE, LIE_TIME)
	TickCrew.stat(stats, "lie")





static func roll(s: Soldier) -> void :
	if not enabled or s == null or s._fall == null or s._model == null or rigged(s):
		return
	var tl: = _for(s)
	tl.from_rest = false
	tl._begin(s, Kind.ROLL, ROLL_TIME)
	TickCrew.stat(stats, "roll")




static func stand(s: Soldier) -> void :
	if not enabled or s == null or s._fall == null or s._model == null or rigged(s):
		return
	var tl: = _for(s)
	tl.from_rest = false
	tl._begin(s, Kind.STAND, STAND_TIME)
	TickCrew.stat(stats, "stand")





static func nearest_roll(s: Soldier) -> void :
	if s == null or s._fall == null:
		return
	var q0: = s._fall.quaternion
	var best_err: = INF
	var best_l: = s._roll_lie
	var best_phi: = 0.0
	for flip: float in [1.0, -1.0]:
		var a: = (s._roll_lie * Vector3.UP).normalized() * flip
		var z_col: = - Vector3.UP
		var x_col: = a.cross(z_col).normalized()
		if x_col.length_squared() < 1e-06:
			continue
		var l: = Basis(x_col, a, z_col).orthonormalized().get_rotation_quaternion()
		var r: = q0 * l.inverse()
		var phi: = 2.0 * atan2(Vector3(r.x, r.y, r.z).dot(a), r.w)
		var err: = (Quaternion(a, phi) * l).angle_to(q0)
		if err < best_err:
			best_err = err
			best_l = l
			best_phi = phi
	s._roll_lie = best_l
	s._roll_spin = best_phi


func _begin(s: Soldier, k: int, secs: float) -> void :
	kind = k
	t = 0.0
	length = secs


	lifted = 0.0
	lift_y = INF
	q0 = s._fall.quaternion


	var m0: = s._model.position
	var o0: = s._fall.position
	var tg: = _target(s)
	s._set_pivot(float(tg[1]))
	var m1: = s._model.position
	s._fall.position = o0 + q0 * (m0 - m1)
	if k != Kind.STAND:
		_shift_under(s, tg)


	if k == Kind.LIE and room(s):
		q0 = s._fall.quaternion
	w0 = _middle(s)
	if debug_name != "" and String(s.name) == debug_name:
		print("  [tumble] begin kind %d phys %d q0 %s o0 %s m0 %.3f m1 %.3f fall now %s w0 %s cap %s on_floor %s" % [k, 
			Engine.get_physics_frames(), str(q0.get_euler().snapped(Vector3.ONE * 0.01)), str(o0.snapped(Vector3.ONE * 0.01)), 
			m0.y, m1.y, str(s._fall.position.snapped(Vector3.ONE * 0.01)), str(w0.snapped(Vector3.ONE * 0.01)), 
			str(s.global_position.snapped(Vector3.ONE * 0.01)), str(s.is_on_floor())])
	_draw(s, 0.0)



func _shift_under(s: Soldier, tg: Array) -> void :
	var q1: Quaternion = tg[0]
	var o1: Vector3 = tg[2]
	var to_mid: = s._model.position + Vector3.UP * WAIST
	var d: = _middle(s) - (o1 + q1 * to_mid)
	d.y = 0.0
	if d.length() < SHIFT_MIN or not s.is_on_floor():
		return
	var motion: = s.global_basis * d
	motion.y = 0.0
	var col: = s.move_and_collide(motion, true)
	var travel: = col.get_travel() if col != null else motion
	travel.y = 0.0
	if travel.length() < SHIFT_MIN:
		return


	var at: = s.global_position + travel
	var q: = PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.8, at + Vector3.DOWN * 1.2, 
		Soldier.LAYER_WORLD)
	var hit: = s.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or absf((hit.position as Vector3).y - s.global_position.y) > SHIFT_STEP:
		return
	s.global_position += travel
	s._fall.position -= s.global_basis.inverse() * travel
	s._yaw_snap = (s._yaw_snap + 1) % 256
	s._snap_turn()
	TickCrew.stat(stats, "shifted")








static func under_copy(s: Soldier) -> void :
	if not enabled or s == null or s._pose == null or s._fall == null or s._model == null\
	or not s.is_on_floor():
		return
	var copy_hips: Vector3 = s._pose.snap_hips_w
	if copy_hips == Vector3.INF:
		return

	var lie_hips: Vector3 = s.global_transform * (s._fall.position\
	+ s._fall.quaternion * (s._model.position + Vector3.UP * WAIST))
	var d: = copy_hips - lie_hips
	d.y = 0.0
	if d.length() < SHIFT_MIN:
		return
	var col: = s.move_and_collide(d, true)
	var travel: = col.get_travel() if col != null else d
	travel.y = 0.0
	if travel.length() < SHIFT_MIN:
		return

	var at: = s.global_position + travel
	var hit: = s.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(
		at + Vector3.UP * 0.8, at + Vector3.DOWN * 1.2, Soldier.LAYER_WORLD))
	if hit.is_empty() or absf((hit.position as Vector3).y - s.global_position.y) > SHIFT_STEP:
		return
	s.global_position += travel
	s._yaw_snap = (s._yaw_snap + 1) % 256
	s._snap_turn()
	TickCrew.stat(stats, "under_copy")
	if debug_name != "" and String(s.name) == debug_name:
		print("  [tumble] under the take's copy: %.2f m" % travel.length())











static func room(s: Soldier) -> bool:
	if not enabled or s == null or s._fall == null or not s.is_inside_tree() or s.net_puppet:
		return false
	var dss: = s.get_world_3d().direct_space_state
	var at: = s.global_position
	var g: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, 
		at + Vector3.DOWN * 0.6, Soldier.LAYER_WORLD))




	var deck: = at.y
	var hanging: = g.is_empty()
	if not hanging:
		deck = (g.position as Vector3).y
	elif not s.is_on_floor():
		return false
	var d: = s.global_basis * Vector3(0.0, 0.0, 1.0)
	d.y = 0.0
	if d.length_squared() < 0.01:
		return false
	d = d.normalized()
	var here: = _room_along(s, dss, at, d, deck)
	if debug_name != "" and String(s.name) == debug_name:
		print("  [tumble] room ahead %.2f m from %s (deck %.2f) along %s" % [here, 
			str(at.snapped(Vector3.ONE * 0.01)), deck, str(d.snapped(Vector3.ONE * 0.01))])
	if here >= ROOM_CLEAR:
		if hanging:
			_onto_deck(s, dss, d, deck)
		return false
	var best: = here
	var turn: = 0.0
	var mine: = 1.0 if s._writhe_phase < PI else -1.0
	for deg: float in Soldier.DROP_TURNS:
		var a: = deg_to_rad(deg) * mine
		var r1: = _room_along(s, dss, at, d.rotated(Vector3.UP, a), deck)
		var r2: = _room_along(s, dss, at, d.rotated(Vector3.UP, - a), deck)
		if r2 > r1:
			r1 = r2
			a = - a
		if r1 > best:
			best = r1
			turn = a
		if best >= ROOM_CLEAR:
			break



	if turn == 0.0 or (best < here + 0.3 and best < ROOM_CLEAR):
		if hanging:
			_onto_deck(s, dss, d, deck)
		return false
	var back: = Quaternion(Vector3.UP, - turn)
	s.rotate_y(turn)
	s._fall.quaternion = back * s._fall.quaternion
	s._fall.position = back * s._fall.position
	s._yaw_snap = (s._yaw_snap + 1) % 256
	s._snap_turn()
	TickCrew.stat(stats, "roomed")
	if debug_name != "" and String(s.name) == debug_name:
		print("  [tumble] room: %.2f m clear ahead, turned %.0f deg to %.2f m" % [here, rad_to_deg(turn), best])



	if hanging:
		_onto_deck(s, dss, d.rotated(Vector3.UP, turn), deck)
	return true




static func _onto_deck(s: Soldier, dss: PhysicsDirectSpaceState3D, e: Vector3, deck: float) -> void :
	for k: float in ONTO_DECK:
		var at: = s.global_position + e * k
		var hit: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, 
			at + Vector3.DOWN * 0.6, Soldier.LAYER_WORLD))
		if hit.is_empty() or absf((hit.position as Vector3).y - deck) > 0.15:
			continue
		var col: = s.move_and_collide(e * k, true)
		if col != null and col.get_travel().length() < k * 0.9:
			continue
		var travel: = e * k
		s.global_position += travel
		s._fall.position -= s.global_basis.inverse() * travel
		s._yaw_snap = (s._yaw_snap + 1) % 256
		s._snap_turn()
		TickCrew.stat(stats, "onto_deck")
		return







static func _room_along(s: Soldier, dss: PhysicsDirectSpaceState3D, at: Vector3, 
		e: Vector3, deck: float) -> float:
	var clear: float = s._drop_line(dss, at, e, deck).x
	var side: = Vector3( - e.z, 0.0, e.x) * ROOM_WIDE
	for k: float in [0.9, 1.5]:
		if k >= clear:
			break
		for sd: float in [-1.0, 1.0]:
			var c: = at + e * k + side * sd
			var hit: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(
				Vector3(c.x, deck + 0.5, c.z), Vector3(c.x, deck - Soldier.DROP_STEP, c.z), 
				Soldier.LAYER_WORLD))
			if hit.is_empty():
				clear = minf(clear, k - 0.3)
				break
	return clear



static func tick(s: Soldier, delta: float) -> bool:
	var tl: TumbleLand = s.tumble_land
	if tl == null or tl.kind == Kind.NONE:
		return false
	if rigged(s):
		tl.kind = Kind.NONE
		return false
	tl.t += delta
	var u: = clampf(tl.t / maxf(tl.length, 0.01), 0.0, 1.0)
	tl._draw(s, u)
	if u >= 1.0:
		tl.kind = Kind.NONE
	return tl.kind != Kind.NONE










static func keep(s: Soldier, delta: float) -> void :
	var tl: = _for(s)
	var tick: = Engine.get_physics_frames()
	if tl._kept_tick == tick:
		return
	tl._kept_tick = tick
	if tl.kind != Kind.NONE or s.blast_state != Soldier.Blast.NONE\
	or s.shot_fall != Soldier.ShotFall.NONE or (s._pose != null and s._pose.snapshot_fading()):
		tl.calm_t = 0.0
	else:
		tl.calm_t += delta
		if tl.calm_t > KEEP_AWAKE:
			return


	if s.crew_ticked and TickCrew.phase:
		TickCrew.note(_keep_work.bind(s, delta))
		return
	_keep_work(s, delta)



static func _keep_work(s: Soldier, delta: float) -> void :
	if not is_instance_valid(s) or s.tumble_land == null or s._fall == null:
		return
	var tl: TumbleLand = s.tumble_land
	var in_world: = drawn_in_world(s)
	if not in_world and held_elsewhere(s):
		return
	var f: = s._fall


	var had: = tl.lifted
	if had != 0.0 and is_equal_approx(f.position.y, tl.lift_y):
		f.position.y -= had
	else:
		had = 0.0
	tl.lifted = 0.0
	tl.lift_y = INF


	if in_world or s.blast_state == Soldier.Blast.FLIGHT or s.velocity.y > 0.5:
		return
	var p = s._pose
	if p == null:
		return
	var sk: = s.skeleton()
	if sk == null:
		return







	var fading: bool = p.snapshot_fading()
	var hips: Vector3 = p.live_hips_local if fading else p.hips_local
	var head: Vector3 = p.live_head_local if fading else p.head_local
	var g: = sk.global_transform
	var floor_y: = s.global_position.y
	var low: = minf((g * hips).y, (g * head).y) - floor_y
	var want: = clampf(KEEP_CLEAR - low, 0.0, KEEP_MAX)









	if seat_stands:
		want *= 1.0 - _seated(p)
	var lift: = move_toward(had, want, (KEEP_UP if want > had else KEEP_DOWN) * maxf(delta, 0.0))
	if lift <= 0.0005:
		return
	f.position.y += lift
	tl.lifted = lift
	tl.lift_y = f.position.y




static func _seated(p) -> float:
	var lie: = float(p.lie_w) if p.lie_clip != null and p.lie_man != null else 0.0
	return clampf(float(p.downed) * (1.0 - float(p.airborne)) * (1.0 - lie), 0.0, 1.0)



func _target(s: Soldier) -> Array:
	if kind == Kind.ROLL:
		return [s._lie_spun(), Soldier.ROLL_PIVOT, Vector3(0.0, Soldier.ROLL_PIVOT, 0.0)]
	if kind == Kind.STAND:
		return [Quaternion.IDENTITY, 0.0, Vector3.ZERO]
	return [lie_q, 0.0, Vector3(0.0, Soldier.DOWN_LIFT, 0.0)]





func _draw(s: Soldier, u: float) -> void :
	var tg: = _target(s)
	var q1: Quaternion = tg[0]
	var h1: float = tg[1]
	var o1: Vector3 = tg[2]
	s._set_pivot(h1)
	if u >= 1.0:



		lifted += _hold_off_deck(s, o1, q1, o1.y)
		s._fall.quaternion = q1
		s._fall.position = o1
		_keep_lift(s)
		return
	var e: = u * u * (3.0 - 2.0 * u) if from_rest else 1.0 - (1.0 - u) * (1.0 - u)
	var m: = s._model.position + Vector3.UP * WAIST
	var q: = q0.slerp(q1, e)
	var w1: = o1 + q1 * m
	var w: = w0.lerp(w1, e)
	var o: = w - q * m
	o.y += _hold_off_deck(s, o, q, o1.y)
	s._fall.quaternion = q
	s._fall.position = o
	_keep_lift(s)





func _keep_lift(s: Soldier) -> void :
	if lifted != 0.0:
		s._fall.position.y += lifted
		lift_y = s._fall.position.y






static func _hold_off_deck(s: Soldier, o: Vector3, q: Quaternion, floor_y: float) -> float:
	if s.blast_state == Soldier.Blast.FLIGHT or s.velocity.y > 0.5:
		return 0.0
	var m: = s._model.position
	var low: = minf((o + q * m).y, minf((o + q * (m + Vector3.UP * WAIST)).y, 
		(o + q * (m + Vector3.UP * CROWN)).y))
	return maxf(maxf(minf(floor_y, 0.05) - low, KEEP_CLEAR - _pose_low(s, o, q)), 0.0)








static func _pose_low(s: Soldier, o: Vector3, q: Quaternion) -> float:
	var p = s._pose
	var sk: = s.skeleton()
	if p == null or sk == null:
		return INF
	var fading: bool = p.snapshot_fading()
	var hips: Vector3 = p.live_hips_local if fading else p.hips_local
	var head: Vector3 = p.live_head_local if fading else p.head_local
	if hips == Vector3.ZERO or head == Vector3.ZERO:
		return INF
	var xf: = Transform3D(Basis(q), o) * (s._fall.global_transform.affine_inverse() * sk.global_transform)
	return minf((xf * hips).y, (xf * head).y)
