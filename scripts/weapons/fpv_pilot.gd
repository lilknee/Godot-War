class_name FpvPilot
extends Node













































































enum Role{LOCAL, REMOTE, VIEWER}
enum Phase{WAIT, FLY, LOST}


enum Loss{NONE, JAMMED, MAN, ENDED}


enum Sub{START = 1, STICK = 2, END = 3, LOST = 4, REFUSED = 5}


static var enabled: = not UserArgs.args.has("--nofpvpilot")

static var current: FpvPilot = null



const SHADOW_FAR: = 110.0
static var shadow_cap: bool = not UserArgs.args.has("--oldfpvshadow")



static func drawing() -> bool:
	return current != null and is_instance_valid(current) and current._view != null\
	and current._view.is_inside_tree()

static var _remote: = {}




const CRUISE: = 19.0

const REVERSE: = 5.0
const STRAFE: = 9.0
const CLIMB: = 7.0


const COAST: = 0.55


const CEILING: = 110.0




const SHOT_ODDS: = 0.25


const GUST: = 0.7
const WASH_H: = 2.5


const LOOK: = 0.0026
const SWIPE: = 0.011
const KEY_TURN: = 1.9
const KEY_TILT: = 1.2
const PITCH_MIN: = -1.4
const PITCH_MAX: = 0.6


const PAD_PITCH: = -0.08
const FLY_PITCH: = -0.3





const RASTER_H: = 480


const FOV: = 100.0
const FOV_BOOST: = 7.0



const OVERSCAN: = 1.25
const FAR: = 520.0


const HAZE: = 0.0022
const SKY: = Color(0.86, 0.87, 0.86)


const ATTITUDE: = 15.0


const BANK: = 0.045
const BANK_TURN: = 0.11
const BANK_MAX: = 0.6

const NOD: = 0.013
const SHAKE: = 0.0055

const LAYER: = 35
const SHADER: = "res://shaders/fpv_vhs.gdshader"
const NETTEST: = "res://tools/fpv_nettest.gd"
const OSD_INK: = Color(0.97, 0.97, 0.95)

const CALLSIGNS: = ["BLINK", "HORNET", "WASP", "KESTREL", "MAGPIE", "RAVEN", 
	"SWIFT", "OWL"]



const RANGE_GOOD: = 350.0
const RANGE_LOST: = 820.0


const BLOCKED: = 0.9
const BLOCKED_FAR: = 0.5

const MAST: = 2.0
const LOS_EVERY: = 0.25
const SCAN_EVERY: = 0.1


const JAM_RANGE: = 55.0
const JAM_HARD: = 8.0
const JAM_ETA: = 0.65

const MAN_ETA: = 0.34
const MAN_LOOK: = 30.0


const HULL_SLACK: = 1.5
const MAN_SLACK: = 1.6

const HOLD_JAM: = 0.32
const HOLD_MAN: = 0.1
const HOLD_HIT: = 0.3

const FAILSAFE: = 1.6

const SILENCE: = 1.2


const CUT_ZOOM: = 30.0

const REVEAL: = 34.0


const WAIT_GRACE: = 1.0
const WAIT_MAX: = 90.0
const HISS_DB: = -11.0

const HISS_PATH: = "res://Assets/Audio/radio/fx/goggles_0.wav"

var game: Game = null
var op: DroneOperator = null
var drone: FPVDrone = null
var role: int = Role.LOCAL
var phase: int = Phase.WAIT
var loss: int = Loss.NONE
var peer: = 0


var aim_yaw: = 0.0
var aim_pitch: = FLY_PITCH
var fwd: = 0.0
var side: = 0.0
var up: = 0.0
var boost: = false

var shot_odds: = SHOT_ODDS


var scripted: = false
var _boom: = false
var _frozen: = Vector3.ZERO
var _last_stick_ms: = 0


var quality: = 1.0
var _los: = 1.0
var _los_want: = 1.0
var _los_t: = 0.0
var _scan_t: = 0.0
var _alt: = 20.0
var _near_hull: Node3D = null
var _aim_hull: Node3D = null
var _aim_man: Soldier = null
var _shown: Array = []

var _t: = 0.0
var _waited: = 0.0
var _lost_t: = 0.0
var _failsafe_t: = 0.0
var _hold: = HOLD_HIT
var _send_t: = 0.0
var _osd_t: = 0.0
var _gust_phase: = Vector3.ZERO


var _view: CanvasLayer = null
var _screen: TextureRect = null
var _mat: ShaderMaterial = null
var _cam_vp: SubViewport = null
var _cam: Camera3D = null
var _osd_vp: SubViewport = null
var _osd: Control = null
var _font: FontVariation = null
var _listener: AudioListener3D = null
var _hiss: AudioStreamPlayer = null
var _caption: Label = null
var _cam_yaw: = 0.0
var _cam_pitch: = 0.0
var _bank: = 0.0
var _nod: = 0.0
var _fov: = FOV
var _lock: = 1.0
var _last_p: = Vector3.INF
var _view_v: = Vector3.ZERO
var _view_a: = Vector3.ZERO
var _raster: = Vector2i(854, RASTER_H)
var _callsign: = ""
var _mouse0: int = Input.MOUSE_MODE_VISIBLE
var _had_3d_off: = false
var _zoom0: = -1.0
var _mark_layers: = -1







static func request(g: Game, o: DroneOperator) -> void :
	if not enabled or g == null or o == null or not is_instance_valid(o)\
	or o.body == null or o.body.dead or o.body.downed:
		return
	if current != null and is_instance_valid(current):
		current.leave()
	if Net.puppet():
		var f: = _make(g, o, Role.VIEWER, 0)
		f._send(Sub.START)
		return
	_start(g, o, Role.LOCAL, 0)






static func _start(g: Game, o: DroneOperator, r: int, p: int) -> FpvPilot:
	var d = o.flying
	var up_now: bool = is_instance_valid(d) and d is FPVDrone and d.live
	if up_now and d.pilot != null:
		return null
	if not up_now:
		if o.drones_left <= 0 or o.body.below:
			return null

		o.hands = true
		if not o.launch_at(_ground_ahead(g, o, r == Role.LOCAL), 26.0):
			o.hands = false
			return null
	return _make(g, o, r, p)


static func _make(g: Game, o: DroneOperator, r: int, p: int) -> FpvPilot:
	var f: = FpvPilot.new()
	f.name = "FpvPilot"
	f.game = g
	f.op = o
	f.role = r
	f.peer = p
	g.add_child(f)
	if r == Role.REMOTE:
		_remote[p] = f
	else:
		current = f
	return f






static func _ground_ahead(g: Game, o: DroneOperator, by_view: bool) -> Vector3:
	var from: Vector3 = o.body.global_position
	var at: Vector3 = g.camera_position() if by_view else from
	var flat: = Vector3(at.x - from.x, 0.0, at.z - from.z)
	if flat.length() < 20.0:
		var f: Vector3 = - o.body.global_transform.basis.z
		f.y = 0.0
		flat = f.normalized() * 40.0 if f.length_squared() > 0.01 else Vector3(0.0, 0.0, -40.0)
	return from + flat.limit_length(120.0)





static func offer(cl: CommandLayer, o: DroneOperator) -> void :
	if not enabled or cl == null or o == null:
		return
	var c: = Chip.new()
	c.cl = cl
	c.op = o
	cl.add_child(c)




func leave() -> void :
	if role == Role.VIEWER:
		_send(Sub.END)
	var at: = Vector3.INF
	if drone != null and is_instance_valid(drone):
		at = drone.global_position
	_hand_back()
	if _view != null:
		_drop_view()
		if at != Vector3.INF:
			game.look_at_ground(Vector3(at.x, 0.0, at.z))
		if _zoom0 > 0.0:
			game.set_showcase_view(_zoom0, float(game.get("_cam_yaw")))
	queue_free()



func cancel() -> void :
	if role == Role.VIEWER:
		_send(Sub.END)
	elif op != null and is_instance_valid(op) and op.flying == null:
		op.stand_down()
	queue_free()


func _hand_back() -> void :
	if role == Role.VIEWER or drone == null or not is_instance_valid(drone)\
	or drone.pilot != self:
		return
	drone.pilot = null
	if drone.live:


		drone.area = Vector3(drone.global_position.x, 0.0, drone.global_position.z)
		drone.area_radius = 30.0
		drone._target = null
		drone.state = FPVDrone.State.HUNT


func _ready() -> void :


	process_mode = Node.PROCESS_MODE_ALWAYS
	_gust_phase = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
	if role != Role.REMOTE:
		_build_caption()


func _exit_tree() -> void :
	_hand_back()
	_drop_view()
	if current == self:
		current = null
	if role == Role.REMOTE and _remote.get(peer) == self:
		_remote.erase(peer)





func steer(delta: float) -> Vector3:
	var d: = drone


	if d.state == FPVDrone.State.LAUNCH:
		return d._commanded_velocity(delta)




	d.state = FPVDrone.State.DIVE
	_link(delta, d.global_position, d._vel)
	if phase != Phase.FLY:
		_failsafe_t += delta
		if _failsafe_t >= FAILSAFE and d.live:
			d.lose_link.call_deferred()
		return _frozen
	_frozen = _want(d)
	return _frozen


func _want(d: FPVDrone) -> Vector3:
	var cp: = cos(aim_pitch)
	var nose: = Vector3(sin(aim_yaw) * cp, sin(aim_pitch), cos(aim_yaw) * cp)
	var flat: = Vector3(sin(aim_yaw), 0.0, cos(aim_yaw))
	var right: = Vector3( - cos(aim_yaw), 0.0, sin(aim_yaw))
	var v: = Vector3.ZERO
	if fwd > 0.0:
		v += nose * fwd * (FPVDrone.DIVE_SPEED if boost else CRUISE)
	elif fwd < 0.0:
		v += flat * fwd * REVERSE
	v += right * side * STRAFE
	v.y += up * CLIMB
	if fwd == 0.0 and side == 0.0:

		v += Vector3(d._vel.x, 0.0, d._vel.z) * COAST
	if _alt > CEILING:
		v.y = minf(v.y, 0.0)

	var g: = Vector3(sin(_t * 1.3 + _gust_phase.x) + 0.5 * sin(_t * 2.9 + _gust_phase.y), 
		0.4 * sin(_t * 1.7 + _gust_phase.z), 
		sin(_t * 1.1 + _gust_phase.y) + 0.5 * sin(_t * 3.3 + _gust_phase.x))
	return v + g * GUST * (2.5 if _alt < WASH_H else 1.0)







func strike(step: Vector3) -> bool:
	var d: = drone
	if d.state == FPVDrone.State.LAUNCH:
		return false
	if _boom:
		_boom = false
		if phase == Phase.FLY:
			d._impact(null)
			return true
	var from: = d.global_position
	var to: = from + step
	var tn: = game.get("trench") as TrenchNet
	if tn != null:
		var cell: = tn.net_hit(from, to)
		if cell != TrenchNet.NONE:
			d._snagged(tn, cell)
			return true
	if game.has_method("pit_net_hit"):
		var pit: TankPit = game.pit_net_hit(from, to)
		if pit != null:
			d._snagged_on_pit(pit)
			return true

	if game.has_method("bunker_hit"):
		var bk = game.bunker_hit(from, to)
		if bk != null:
			d._on_bunker_roof(bk)
			return true
	if step.length_squared() < 1e-08:
		return false
	var dir: = step.normalized()


	if FPVDrone.roof_on:
		var on_roof: = FPVDrone.roof_hit(d.get_world_3d().direct_space_state, from, 
			to + dir * FPVDrone.RADIUS)
		if on_roof != Vector3.INF:
			d._on_house_roof(on_roof)
			return true



	var t = d._target
	if is_instance_valid(t) and t is Soldier and not t.dead:
		var c: Vector3 = (t as Soldier).chest_position()
		var along: = clampf((c - from).dot(dir), 0.0, step.length())
		if (from + dir * along).distance_to(c) < FPVDrone.STRIKE:
			d.global_position = from + dir * along
			d._impact(t)
			return true
	var man: = d._man_in_way(from, to + dir * FPVDrone.RADIUS)
	if man != null:



		d.global_position = man.chest_position().lerp(from, 0.3)
		d._impact(man)
		return true
	var q: = PhysicsRayQueryParameters3D.create(from, to + dir * FPVDrone.RADIUS, 
		Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = d.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		d.global_position = (hit.position as Vector3) + (hit.normal as Vector3) * 0.4



		var at_him: Soldier = t if is_instance_valid(t) and t is Soldier and not t.dead\
		and (t as Soldier).chest_position().distance_to(d.global_position)\
		< FPVDrone.AIMED_AT else null


		if at_him != null and tn != null and tn.net_between(at_him.global_position, d.global_position):
			at_him = null
		d._impact(at_him)
		return true
	return false




func _link(delta: float, pos: Vector3, vel: Vector3) -> void :
	_t += delta if role == Role.REMOTE else 0.0
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = SCAN_EVERY
		_scan(pos, vel)
	_los_t -= delta
	if _los_t <= 0.0:
		_los_t = LOS_EVERY
		_los_want = lerpf(BLOCKED, BLOCKED_FAR, smoothstep(60.0, RANGE_GOOD, 
			_range(pos))) if _blocked(pos) else 1.0
		_alt = _height(pos)
	_los = move_toward(_los, _los_want, delta * 2.0)
	var reach: = 1.0 - smoothstep(RANGE_GOOD, RANGE_LOST, _range(pos))
	var near: = _hull_gap(_near_hull, pos)
	var jam: = pow(1.0 - near / JAM_RANGE, 1.3) if near < JAM_RANGE else 0.0


	var side: int = drone.team if drone != null and is_instance_valid(drone) else 0
	var lorry: = DroneJammer.noise(game, pos, side)
	jam = maxf(jam, lorry)
	var want: = reach * _los * (1.0 - jam * 0.95)
	if _alt < 1.6:
		want *= 0.8 + 0.2 * absf(sin(_t * 23.0))
	quality = move_toward(quality, want, delta * (5.0 if want < quality else 1.2))
	if phase != Phase.FLY or drone == null or drone.state == FPVDrone.State.LAUNCH:
		return
	if lorry >= 1.0:



		_lose(Loss.JAMMED)
		if role != Role.VIEWER and drone.live:
			drone.jam.call_deferred()
		return
	if near < JAM_HARD or (_aim_hull != null and _eta(_hull_gap(_aim_hull, pos), 
			_aim_hull.global_position - pos, vel) < JAM_ETA):
		_lose(Loss.JAMMED)
	elif _aim_man != null and is_instance_valid(_aim_man) and not _aim_man.dead:
		var to: = _aim_man.chest_position() - pos
		if _eta(to.length(), to, vel) < MAN_ETA:
			_lose(Loss.MAN)
	elif reach < 0.03:
		_lose(Loss.JAMMED)



static func _eta(gap: float, to: Vector3, vel: Vector3) -> float:
	var closing: = vel.dot(to.normalized()) if to.length_squared() > 1e-06 else 0.0
	return gap / closing if closing > 3.0 else INF




static func _hull_gap(v, pos: Vector3) -> float:
	if v == null or not is_instance_valid(v):
		return INF
	var mid: Vector3 = v.global_position + Vector3.UP * _box(v).y * 0.5
	return maxf(pos.distance_to(mid) - _half(v), 0.0)


static func _box(v) -> Vector3:
	var k: int = v.kind
	return Vehicle.HULL[k] if k >= 0 and k < Vehicle.HULL.size() else Vector3(3.0, 2.5, 6.0)


static func _half(v) -> float:
	var b: = _box(v)
	return 0.5 * maxf(b.x, b.z)






static func _on_line(at: Vector3, pos: Vector3, dir: Vector3) -> float:
	var to: = at - pos
	var along: = to.dot(dir)
	return (to - dir * along).length() if along > 0.0 else INF





func _scan(pos: Vector3, vel: Vector3) -> void :
	var team: int = drone.team if drone != null and is_instance_valid(drone) else 0
	var sp: = vel.length()
	var dir: = vel / sp if sp > 0.5 else Vector3(sin(aim_yaw), 0.0, cos(aim_yaw))
	_near_hull = null
	_aim_hull = null
	_aim_man = null
	var best_near: = INF
	var best_aim: = INF


	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team == team:
			continue
		var gap: = _hull_gap(v, pos)
		if gap < best_near:
			best_near = gap
			_near_hull = v
		if gap < JAM_RANGE and sp > 3.0 and gap < best_aim\
		and _on_line(v.global_position + Vector3.UP, pos, dir) < _half(v) + HULL_SLACK:
			best_aim = gap
			_aim_hull = v
	var best_man: = INF
	_shown.clear()
	for s: Soldier in game.near(pos, maxf(MAN_LOOK, REVEAL)):
		if s.dead or s.team == team or s.stowed() or s.below:
			continue



		if s.hidden_from_above(pos):
			continue

		if game.has_method("roofed") and game.roofed(s.global_position):
			continue
		var to: = s.chest_position() - pos
		var dd: = to.length()
		if dd < REVEAL * 2.0:
			_shown.append(s)
		if dd > MAN_LOOK or sp < 3.0 or dd >= best_man:
			continue
		if _on_line(s.chest_position(), pos, dir) < MAN_SLACK:
			best_man = dd
			_aim_man = s
	if role != Role.VIEWER:
		drone._target = _aim_hull if _aim_hull != null and best_aim < best_man + 6.0\
		else _aim_man
	elif _aim_hull != null and best_aim < best_man + 6.0:
		_aim_man = null
	if role != Role.REMOTE:
		if _near_hull != null and best_near < REVEAL * 2.0:
			_shown.append(_near_hull)
		var sh = game.get("shroud")
		if sh != null and is_instance_valid(sh) and drone != null and is_instance_valid(drone):
			sh.reveal_told(drone, pos, REVEAL)



func _range(pos: Vector3) -> float:
	if op == null or not is_instance_valid(op) or op.body == null\
	or not is_instance_valid(op.body):
		return 0.0
	return pos.distance_to(op.body.global_position)



func _blocked(pos: Vector3) -> bool:
	if op == null or not is_instance_valid(op) or op.body == null\
	or not is_instance_valid(op.body) or drone == null or not is_instance_valid(drone):
		return false
	var from: Vector3 = op.body.global_position + Vector3.UP * MAST
	var q: = PhysicsRayQueryParameters3D.create(from, pos, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	return not drone.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _height(pos: Vector3) -> float:
	if drone == null or not is_instance_valid(drone):
		return _alt
	var q: = PhysicsRayQueryParameters3D.create(pos, pos + Vector3.DOWN * 200.0, 
		Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = drone.get_world_3d().direct_space_state.intersect_ray(q)
	return pos.y - (hit.position as Vector3).y if not hit.is_empty() else 200.0


func _lose(kind: int) -> void :
	if phase != Phase.FLY:
		return
	phase = Phase.LOST
	loss = kind
	_lost_t = 0.0
	_failsafe_t = 0.0
	_hold = HOLD_JAM if kind == Loss.JAMMED else (HOLD_MAN if kind == Loss.MAN else HOLD_HIT)
	if role == Role.VIEWER:
		_send(Sub.LOST)




func _process(delta: float) -> void :
	if get_tree().paused:
		if _view != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = _mouse0
		return

	if _view != null and phase == Phase.FLY and not scripted\
	and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED\
	and DisplayServer.window_is_focused():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if role != Role.REMOTE:
		_t += delta
	match phase:
		Phase.WAIT:
			_wait(delta)
		_:
			_flight(delta)


func _wait(delta: float) -> void :
	_waited += delta
	if op == null or not is_instance_valid(op) or op.body == null\
	or not is_instance_valid(op.body) or op.body.dead or op.body.downed:
		queue_free()
		return
	var d = op.flying
	if is_instance_valid(d) and d is FPVDrone and d.live and not d._crash\
	and (d.pilot == null or d.pilot == self):
		_attach(d)
		return
	var grace: = WAIT_GRACE * (3.0 if role == Role.VIEWER else 1.0)
	if (_waited > grace and op.state == DroneOperator.State.IDLE) or _waited > WAIT_MAX:
		queue_free()
		return
	if _caption != null:
		_caption.text = "FPV  %s" % op.status()


func _attach(d: FPVDrone) -> void :
	drone = d
	if role != Role.VIEWER:
		d.pilot = self
	var v: Vector3 = d._vel
	aim_yaw = atan2(v.x, v.z) if Vector2(v.x, v.z).length() > 2.0 else d._yaw
	aim_pitch = PAD_PITCH if d.state == FPVDrone.State.LAUNCH else FLY_PITCH
	phase = Phase.FLY
	_last_stick_ms = SimClock.ms()
	if role != Role.REMOTE:
		_build_view()


func _flight(delta: float) -> void :
	var alive: = drone != null and is_instance_valid(drone) and not drone._crash\
	and (drone.live or role == Role.VIEWER)
	if phase == Phase.FLY and not alive:

		var jammed: = drone != null and is_instance_valid(drone)\
		and drone.crash_cause == FPVDrone.Cause.JAM and drone._crash
		_lose(Loss.JAMMED if jammed else Loss.ENDED)
	if role == Role.REMOTE:
		if phase == Phase.FLY and SimClock.ms() - _last_stick_ms > int(SILENCE * 1000.0):
			leave()
		elif drone == null or not is_instance_valid(drone) or not drone.live:
			queue_free()
		return
	if phase == Phase.FLY and not scripted:
		_poll_sticks(delta)
	if _view != null:
		_update_view(delta)
	if role == Role.VIEWER and phase == Phase.FLY:
		_send_t -= delta
		if _send_t <= 0.0:
			_send_t = 1.0 / 30.0
			_send(Sub.STICK)
	if phase == Phase.LOST:
		_lost_t += delta
		if _view != null and _lost_t >= _hold:
			_cut_to_iso()
	if _view == null and (role == Role.VIEWER or drone == null or not is_instance_valid(drone)
			or not drone.live):
		queue_free()


func _poll_sticks(delta: float) -> void :
	if ChatBox.typing or DevPanel.typing or RtsPanel.typing or PlayLog.typing:
		fwd = 0.0
		side = 0.0
		up = 0.0
		boost = false
		return
	fwd = _axis(KEY_W, KEY_S)
	side = _axis(KEY_D, KEY_A)
	up = clampf(_axis(KEY_SPACE, KEY_C) - (1.0 if _held(KEY_CTRL) else 0.0), -1.0, 1.0)
	boost = _held(KEY_SHIFT)
	var turn: = clampf(_axis(KEY_E, KEY_Q) + _axis(KEY_RIGHT, KEY_LEFT), -1.0, 1.0)
	aim_yaw = wrapf(aim_yaw - turn * KEY_TURN * delta, - PI, PI)
	aim_pitch = clampf(aim_pitch + _axis(KEY_UP, KEY_DOWN) * KEY_TILT * delta, 
		PITCH_MIN, PITCH_MAX)


static func _held(k: Key) -> bool:
	return Input.is_key_pressed(k) or Input.is_physical_key_pressed(k)


static func _axis(pos: Key, neg: Key) -> float:
	return (1.0 if _held(pos) else 0.0) - (1.0 if _held(neg) else 0.0)


func _input(e: InputEvent) -> void :
	if role == Role.REMOTE or scripted or get_tree().paused:
		return
	if phase == Phase.WAIT:
		if e is InputEventKey and e.pressed and not e.echo\
		and (e as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			cancel()
		return
	if _view == null:
		return
	var flying: = phase == Phase.FLY
	if e is InputEventMouseMotion:
		if flying:
			var r: Vector2 = (e as InputEventMouseMotion).relative.limit_length(240.0)
			aim_yaw = wrapf(aim_yaw - r.x * LOOK, - PI, PI)
			aim_pitch = clampf(aim_pitch - r.y * LOOK, PITCH_MIN, PITCH_MAX)
	elif e is InputEventPanGesture:
		if flying:
			var g: Vector2 = (e as InputEventPanGesture).delta
			aim_yaw = wrapf(aim_yaw - g.x * SWIPE, - PI, PI)
			aim_pitch = clampf(aim_pitch - g.y * SWIPE, PITCH_MIN, PITCH_MAX)
	elif e is InputEventMouseButton:
		var b: = e as InputEventMouseButton
		if flying and b.pressed:
			if b.button_index == MOUSE_BUTTON_LEFT:
				_boom = true
			elif b.button_index == MOUSE_BUTTON_RIGHT:
				get_viewport().set_input_as_handled()
				leave()
				return
	elif e is InputEventKey:
		var k: = e as InputEventKey

		if k.keycode == KEY_F3 or k.alt_pressed or k.meta_pressed:
			return
		if flying and k.pressed and not k.echo and k.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			leave()
			return
	elif not (e is InputEventGesture):
		return

	get_viewport().set_input_as_handled()




func _build_caption() -> void :
	var cl: = CanvasLayer.new()
	cl.layer = LAYER + 1
	add_child(cl)
	_caption = Label.new()
	_caption.add_theme_font_override("font", MenuStyle.font(600, 14, 0.08))
	_caption.add_theme_font_size_override("font_size", 14)
	_caption.add_theme_color_override("font_color", Color(0.3, 0.86, 0.9))

	if DronePanel.new_look and HudLook.u2_rest:
		_caption.add_theme_color_override("font_color", Dossier.INK)
	_caption.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_caption.add_theme_constant_override("outline_size", 4)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_caption.offset_left = -400.0
	_caption.offset_right = 400.0
	_caption.offset_top = -64.0
	_caption.offset_bottom = -40.0
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_caption)


func _build_view() -> void :
	if _view != null:
		return
	if _caption != null:
		_caption.get_parent().queue_free()
		_caption = null
	var root: = get_viewport()
	var vs: = root.get_visible_rect().size
	_raster = Vector2i(int(round(float(RASTER_H) * vs.x / maxf(vs.y, 1.0))), RASTER_H)
	_callsign = "%s %d" % [CALLSIGNS[absi(op.get_instance_id()) % CALLSIGNS.size()], 
		clampi(DroneOperator.DRONES - op.drones_left, 1, 9)] if op != null\
		and is_instance_valid(op) else "BLINK 1"


	_cam_vp = SubViewport.new()
	_cam_vp.name = "FpvCamera"
	_cam_vp.size = Vector2i(int(round(float(_raster.x) * OVERSCAN)), 
		int(round(float(_raster.y) * OVERSCAN)))
	_cam_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_cam_vp)
	_cam = Camera3D.new()
	_cam.fov = _overscanned(FOV)
	_cam.near = 0.05
	_cam.far = FAR
	_cam.cull_mask = Game._surface_cull_mask()


	_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_cam.environment = _haze()
	_cam_vp.add_child(_cam)
	_cam.make_current()



	_osd_vp = SubViewport.new()
	_osd_vp.name = "FpvOsd"
	_osd_vp.size = _raster
	_osd_vp.transparent_bg = true
	_osd_vp.disable_3d = true
	_osd_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_osd_vp)
	_osd = Control.new()
	_osd.size = Vector2(_raster)
	_osd.draw.connect(_draw_osd)
	_osd_vp.add_child(_osd)
	var sys: = SystemFont.new()
	sys.font_names = PackedStringArray(["Menlo", "Consolas", "DejaVu Sans Mono", 
		"Liberation Mono", "Courier New", "monospace"])
	sys.font_weight = 700
	_font = FontVariation.new()
	_font.base_font = sys
	_font.spacing_glyph = 6


	_view = CanvasLayer.new()
	_view.layer = LAYER
	add_child(_view)
	_screen = TextureRect.new()
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.stretch_mode = TextureRect.STRETCH_SCALE
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.texture = _cam_vp.get_texture()
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER)
	_mat.set_shader_parameter("osd_tex", _osd_vp.get_texture())
	_mat.set_shader_parameter("raster", Vector2(_raster))
	_mat.set_shader_parameter("overscan", OVERSCAN)
	_screen.material = _mat
	_view.add_child(_screen)



	_had_3d_off = root.disable_3d
	root.disable_3d = true


	var marks = game.command.get("_marks") if game.command != null else null
	if marks is MeshInstance3D:
		_mark_layers = (marks as MeshInstance3D).layers
		(marks as MeshInstance3D).layers = TunnelNet.LAYER
		var ghost = game.command.get("_ghost")
		if ghost is MeshInstance3D:
			(ghost as MeshInstance3D).layers = TunnelNet.LAYER

	var uc = game.get("_unit_cam")
	if uc != null and is_instance_valid(uc):
		uc.stop()
	if game.view_below:
		game.set_view_below(false)
	_zoom0 = game.camera_zoom()
	if _zoom0 > CUT_ZOOM:
		game.set_showcase_view(CUT_ZOOM, float(game.get("_cam_yaw")))
	else:
		_zoom0 = -1.0
	_show_airframe(false)


	_listener = AudioListener3D.new()
	_listener.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_listener)
	_listener.make_current()
	_hiss = AudioStreamPlayer.new()
	_hiss.stream = _hiss_stream()
	_hiss.bus = MenuMusic.sfx_bus()
	_hiss.volume_db = -60.0
	add_child(_hiss)
	_hiss.play()

	_mouse0 = Input.mouse_mode
	if not scripted:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_cam_yaw = aim_yaw
	_cam_pitch = aim_pitch
	_last_p = Vector3.INF
	_lock = 1.0




static func _overscanned(shown: float) -> float:
	return rad_to_deg(2.0 * atan(OVERSCAN * tan(deg_to_rad(shown) * 0.5)))



func _haze() -> Environment:
	var base: Environment = null
	var w: = game.get_world_3d()
	if w != null:
		base = w.environment
	var env: Environment = base.duplicate() as Environment if base != null\
	else Environment.new()

	var sky: = env.background_color.lerp(SKY, 0.78)
	env.background_mode = Environment.BG_COLOR
	env.background_color = sky
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = HAZE
	env.fog_light_color = sky
	env.fog_sky_affect = 0.0
	return env


func _show_airframe(on: bool) -> void :
	if drone == null or not is_instance_valid(drone):
		return
	var hull: = drone.get_node_or_null("Airframe") as Node3D
	if hull != null:
		hull.visible = on
	var lamp = drone.get("_light")
	if lamp is OmniLight3D and drone.live:
		(lamp as OmniLight3D).visible = on


func _drop_view() -> void :
	if _view == null:
		return
	var root: = get_viewport()
	if root != null:
		root.disable_3d = _had_3d_off
	var marks = game.command.get("_marks") if game != null and game.command != null else null
	if marks is MeshInstance3D and _mark_layers >= 0:
		(marks as MeshInstance3D).layers = _mark_layers
		var ghost = game.command.get("_ghost")
		if ghost is MeshInstance3D:
			(ghost as MeshInstance3D).layers = _mark_layers
	var ear = game.get("_listener") if game != null else null
	if ear is AudioListener3D and is_instance_valid(ear):
		(ear as AudioListener3D).make_current()
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = _mouse0
	_show_airframe(true)
	for n in [_view, _cam_vp, _osd_vp, _listener, _hiss]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_view = null
	_screen = null
	_mat = null
	_cam_vp = null
	_cam = null
	_osd_vp = null
	_osd = null
	_listener = null
	_hiss = null
	if current == self:
		current = null




func _cut_to_iso() -> void :
	var at: = Vector3.INF
	if drone != null and is_instance_valid(drone):
		var p: = drone.global_position
		var v: = _view_v if role == Role.VIEWER else drone._vel
		at = p + v * 0.3
	_drop_view()
	if at != Vector3.INF:
		game.look_at_ground(Vector3(at.x, 0.0, at.z))


func _update_view(delta: float) -> void :
	var d: = drone
	var live: = d != null and is_instance_valid(d)
	var p: Vector3 = d.get_global_transform_interpolated().origin if live else _last_p
	if p == Vector3.INF:
		return
	if _last_p == Vector3.INF:
		_last_p = p
	var v: = (p - _last_p) / maxf(delta, 0.0001)
	_view_a = _view_a.lerp((v - _view_v) / maxf(delta, 0.0001), 1.0 - exp(-10.0 * delta))
	_view_v = v
	_last_p = p
	if role == Role.VIEWER and phase == Phase.FLY:
		_link(delta, p, _view_v)



	var k: = 1.0 - exp( - ATTITUDE * delta)
	var was: = _cam_yaw
	_cam_yaw = lerp_angle(_cam_yaw, aim_yaw, k)
	_cam_pitch = lerpf(_cam_pitch, aim_pitch, k)
	var yaw_rate: = angle_difference(was, _cam_yaw) / maxf(delta, 0.0001)
	var flat: = Vector3(sin(_cam_yaw), 0.0, cos(_cam_yaw))
	var right: = Vector3( - cos(_cam_yaw), 0.0, sin(_cam_yaw))
	var kb: = 1.0 - exp(-8.0 * delta)
	_bank = lerpf(_bank, clampf(_view_a.dot(right) * BANK - yaw_rate * BANK_TURN, 
		- BANK_MAX, BANK_MAX), kb)
	_nod = lerpf(_nod, clampf( - _view_a.dot(flat) * NOD, -0.35, 0.35), kb)
	var speed: = _view_v.length()
	var shake: = SHAKE * (0.4 + speed / FPVDrone.DIVE_SPEED)\
	* (2.2 if _alt < WASH_H else 1.0)
	var pitch: = clampf(_cam_pitch + _nod + sin(_t * 31.0) * shake, -1.5, 1.2)
	var cp: = cos(pitch)
	var f: = Vector3(sin(_cam_yaw) * cp, sin(pitch), cos(_cam_yaw) * cp)





	var b: = Basis.looking_at(f, Vector3.UP)
	var roll: = _bank + cos(_t * 27.0) * shake
	if live and d._crash:

		b = d.get_global_transform_interpolated().basis\
		* Basis(Vector3.RIGHT, deg_to_rad(20.0))
		roll = 0.0
	_cam.global_transform = Transform3D(b, p)
	_mat.set_shader_parameter("roll", roll)
	_fov = lerpf(_fov, FOV + (FOV_BOOST if boost and speed > 24.0 else 0.0), kb)
	_cam.fov = _overscanned(_fov)



	_listener.global_position = p - flat * 1.2 + Vector3.UP * 0.4
	game.look_at_ground(Vector3(p.x, 0.0, p.z))


	if game.shroud == null and game.fog != null:
		for n in _shown:
			if is_instance_valid(n):
				n.visible = true

	_signal(delta)
	_osd_t -= delta
	if _osd_t <= 0.0:
		_osd_t = 1.0 / 15.0
		_osd.queue_redraw()
		_osd_vp.render_target_update_mode = SubViewport.UPDATE_ONCE



func _signal(delta: float) -> void :
	_lock = maxf(_lock - delta / 0.45, 0.0)
	var q: = quality
	var lost: = 0.0
	var tear: = 1.0
	var flash: = 0.0
	var tint: = Vector3(0.86, 0.86, 0.86)
	var level: = 0.8
	var colour: = 0.0
	if _lock > 0.72:
		lost = 1.0
	if phase == Phase.LOST:
		var u: = clampf(_lost_t / maxf(_hold, 0.01), 0.0, 1.0)
		match loss:
			Loss.JAMMED:



				q = minf(q, 0.1)
				tear = lerpf(0.72, 0.2, clampf(u / 0.45, 0.0, 1.0))
				lost = smoothstep(0.42, 0.58, u)
				colour = lerpf(0.5, 0.0, smoothstep(0.35, 0.9, u))
				level = 0.9
			Loss.MAN:


				q = minf(q, 0.25)
				if u < 0.35:
					tear = 0.7
					colour = 1.0
					level = 0.95
				elif u < 0.7:
					lost = 1.0
					level = 0.08
					tint = Vector3(0.9, 0.84, 0.95)
				else:
					lost = 1.0
					level = 0.85
					tint = Vector3(0.86, 0.76, 0.9)
			_:
				flash = clampf(1.0 - _lost_t / 0.07, 0.0, 1.0)
				lost = 1.0
	_mat.set_shader_parameter("quality", q)
	_mat.set_shader_parameter("lost", lost)
	_mat.set_shader_parameter("tear", tear)
	_mat.set_shader_parameter("lock", _lock)
	_mat.set_shader_parameter("flash", flash)
	_mat.set_shader_parameter("mono", smoothstep(0.35, 0.05, q))
	_mat.set_shader_parameter("snow_tint", Color(tint.x, tint.y, tint.z))
	_mat.set_shader_parameter("snow_level", level)
	_mat.set_shader_parameter("snow_colour", colour)
	var noise: = maxf(lost, pow(1.0 - q, 1.6) * 0.45)
	_hiss.volume_db = linear_to_db(maxf(noise, 0.001)) + HISS_DB






static func _hiss_stream() -> AudioStreamWAV:
	if not ResourceLoader.exists(HISS_PATH):
		return null
	var s: = load(HISS_PATH) as AudioStreamWAV
	if s != null and s.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(s.get_length() * s.mix_rate)
	return s









func _draw_osd() -> void :

	if _osd == null or _font == null:
		return
	var w: = float(_raster.x)
	var h: = float(_raster.y)
	var c: = _osd
	var fs: = 18

	var bar: = Color(0.93, 0.91, 0.85, 0.92)
	c.draw_line(Vector2(0.0, h * 0.44), Vector2(w * 0.23, h * 0.29), bar, 4.0)
	c.draw_line(Vector2(w * 0.77, h * 0.29), Vector2(w, h * 0.43), bar, 4.0)
	var life: float = drone._life if drone != null and is_instance_valid(drone) else 0.0
	var spent: = clampf(life / FPVDrone.ENDURANCE, 0.0, 1.0)
	var load: = 0.5 * absf(fwd) + (0.35 if boost else 0.0) + 0.2 * absf(up)
	var cell: = 4.18 - 0.72 * pow(spent, 1.25) - 0.16 * load
	var speed: = _view_v.length() * 3.6
	_text(c, Vector2(w * 0.5, 28.0), _callsign, 0, fs)
	_text(c, Vector2(w * 0.5 + 10.0, 52.0), "500MW", 0, fs)

	var tx: = Vector2(w * 0.5 - 44.0, 52.0)
	c.draw_colored_polygon(PackedVector2Array([tx + Vector2(-9.0, 0.0), 
		tx + Vector2(9.0, 0.0), tx + Vector2(9.0, -12.0)]), OSD_INK)
	_text(c, Vector2(w - 26.0, 28.0), "LQ %2d" % int(round(quality * 99.0)), 1, fs)
	_text(c, Vector2(w - 26.0, 52.0), "-%d" % int(round(lerpf(95.0, 52.0, quality))), 1, fs)
	_text(c, Vector2(w - 22.0, h * 0.48), "%d" % int(speed), 1, fs)
	_text(c, Vector2(40.0, h * 0.62), "ACTIVE", -1, fs)
	_text(c, Vector2(40.0, h * 0.7), "%.2fV" % cell, -1, fs)
	_text(c, Vector2(40.0, h * 0.77), "%.1f" % (cell * 6.0), -1, fs)
	_text(c, Vector2(40.0, h * 0.84), "%.2f" % (1.45 * spent), -1, fs)
	_text(c, Vector2(w - 26.0, h * 0.77), "%02d:%02d" % [int(life) / 60, int(life) % 60], 1, fs)
	_text(c, Vector2(w - 26.0, h * 0.84), "ALT %dM" % int(clampf(_alt, 0.0, 999.0)), 1, fs)

	c.draw_rect(Rect2(18.0, h * 0.7 - 14.0, 9.0, 16.0), OSD_INK, false, 2.0)
	c.draw_rect(Rect2(20.0, h * 0.7 - 12.0 + 12.0 * spent, 5.0, 12.0 * (1.0 - spent)), OSD_INK)

	var m: = Vector2(w * 0.5, h * 0.5)
	c.draw_arc(m, 4.0, 0.0, TAU, 12, OSD_INK, 2.0)
	c.draw_line(m - Vector2(18.0, 0.0), m - Vector2(8.0, 0.0), OSD_INK, 2.0)
	c.draw_line(m + Vector2(8.0, 0.0), m + Vector2(18.0, 0.0), OSD_INK, 2.0)

	var blink: = fmod(_t, 0.8) < 0.5
	var warn: = ""
	if phase == Phase.LOST:
		warn = "FAILSAFE"
	elif spent > 0.85:
		warn = "LOW BATTERY"
	elif quality < 0.35:
		warn = "RSSI LOW"
	if warn != "" and blink:
		_text(c, Vector2(w * 0.5, h * 0.62), warn, 0, fs)




func _text(c: Control, at: Vector2, s: String, align: int, fs: int) -> void :
	var span: = 420.0
	var pos: = at
	var ha: = HORIZONTAL_ALIGNMENT_LEFT
	if align == 0:
		pos.x -= span * 0.5
		ha = HORIZONTAL_ALIGNMENT_CENTER
	elif align > 0:
		pos.x -= span
		ha = HORIZONTAL_ALIGNMENT_RIGHT
	c.draw_string_outline(_font, pos, s, ha, span, fs, 4, Color(0.0, 0.0, 0.0, 0.85))
	c.draw_string(_font, pos, s, ha, span, fs, OSD_INK)





static func install(ng: NetGame, s: Net) -> void :
	s.handlers[Net.Msg.FPV] = func(from: int, b: StreamPeerBuffer) -> void :
		_on_packet(ng, from, b)

	if UserArgs.args.has("--nettest-fpv") and ResourceLoader.exists(NETTEST):
		var t: Node = (load(NETTEST) as GDScript).new()
		t.set("ng", ng)
		t.name = "FpvNetTest"
		ng.add_child(t)


func _send(sub: int) -> void :
	if Net.session == null or game == null or game.net_game == null\
	or op == null or not is_instance_valid(op) or op.body == null:
		return
	var b: = Net.packet(Net.Msg.FPV)
	b.put_u8(sub)
	b.put_u32(game.net_game.id_of(op.body))
	if sub == Sub.STICK:
		b.put_half(aim_yaw)
		b.put_half(aim_pitch)
		b.put_8(int(fwd * 127.0))
		b.put_8(int(side * 127.0))
		b.put_8(int(up * 127.0))
		b.put_u8((1 if boost else 0) | (2 if _boom else 0))
	Net.session.send(b, 1, sub == Sub.STICK)


static func _on_packet(ng: NetGame, from: int, b: StreamPeerBuffer) -> void :
	if b.get_available_bytes() < 5:
		return
	var sub: = b.get_u8()
	var id: = b.get_u32()
	if Net.is_client():
		if sub == Sub.REFUSED and current != null and is_instance_valid(current)\
		and current.role == Role.VIEWER:
			current.queue_free()
		return
	if not Net.is_host():
		return
	var body = ng.obj(id)
	var mine: bool = is_instance_valid(body) and body is Soldier and not body.dead\
	and body.drone_op is DroneOperator and body.team == ng.team_of_peer(from)\
	and ng.game.human_team(body.team)
	var f = _remote.get(from)
	var flying: bool = f != null and is_instance_valid(f) and mine and f.op == body.drone_op
	match sub:
		Sub.START:
			if f != null and is_instance_valid(f):
				f.leave()
			if not enabled or not mine\
			or _start(ng.game, body.drone_op, Role.REMOTE, from) == null:
				var r: = Net.packet(Net.Msg.FPV)
				r.put_u8(Sub.REFUSED)
				r.put_u32(id)
				Net.session.send(r, from)
		Sub.STICK:
			if flying and b.get_available_bytes() >= 8:
				f._read_sticks(b)
		Sub.END:
			if flying:
				if f.phase == Phase.WAIT:
					f.cancel()
				else:
					f.leave()
		Sub.LOST:
			if flying:
				f._lose(Loss.JAMMED if f._near_hull != null else Loss.ENDED)


func _read_sticks(b: StreamPeerBuffer) -> void :
	aim_yaw = b.get_half()
	aim_pitch = clampf(b.get_half(), PITCH_MIN, PITCH_MAX)
	fwd = clampf(float(b.get_8()) / 127.0, -1.0, 1.0)
	side = clampf(float(b.get_8()) / 127.0, -1.0, 1.0)
	up = clampf(float(b.get_8()) / 127.0, -1.0, 1.0)
	var flags: = b.get_u8()
	boost = flags & 1 != 0
	if flags & 2 != 0:
		_boom = true
	_last_stick_ms = SimClock.ms()






class Chip extends CanvasLayer:
	var cl: CommandLayer = null
	var op: DroneOperator = null
	var btn: Button = null

	func _ready() -> void :
		layer = 38
		btn = Button.new()
		btn.text = "FLY IT YOURSELF"
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(0.0, 32.0)
		btn.add_theme_font_size_override("font_size", 14)
		var teal: = Color(0.16, 0.62, 0.66, 0.85)
		for st in ["normal", "hover", "pressed"]:
			var s: = StyleBoxFlat.new()
			s.bg_color = Color(0.1, 0.26, 0.28, 0.94) if st == "normal"\
			else Color(0.14, 0.34, 0.36, 0.97)
			s.border_color = teal if st == "normal" else Color(0.3, 0.86, 0.9)
			s.set_border_width_all(1)
			s.set_corner_radius_all(5)
			s.content_margin_left = 12.0
			s.content_margin_right = 12.0
			s.shadow_color = Color(0.0, 0.0, 0.0, 0.4)
			s.shadow_size = 8
			btn.add_theme_stylebox_override(st, s)
		btn.add_theme_color_override("font_color", Color(0.3, 0.86, 0.9))
		btn.add_theme_color_override("font_hover_color", Color(0.95, 0.99, 1.0))

		if DronePanel.new_look and HudLook.u2_rest:
			MenuStyle.chip(btn, "FLY IT YOURSELF")
		btn.pressed.connect(_press)
		add_child(btn)
		_place()

	func _process(_delta: float) -> void :
		if not is_instance_valid(cl) or not is_instance_valid(op) or cl._picking != op\
		or op.body == null or op.body.dead:
			queue_free()
			return
		_place()

	func _place() -> void :
		var g = cl.game
		var cam: Camera3D = g.view_camera() if g != null else null
		if cam == null or not is_instance_valid(op) or op.body == null:
			return
		var at: Vector3 = op.body.global_position + Vector3.UP * 2.3
		if cam.is_position_behind(at):
			return
		var vs: = btn.get_viewport_rect().size
		var p: = cam.unproject_position(at) + Vector2(22.0, -46.0)
		btn.position = p.clamp(Vector2(8.0, 8.0), vs - btn.size - Vector2(8.0, 8.0))

	func _press() -> void :
		if is_instance_valid(cl):
			cl.call("_fly_fpv")
		queue_free()
