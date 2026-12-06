class_name DroneOperator
extends Node

































const DRONES: = 4




const POST_SEARCH: = 22.0

















const TRENCH_SEARCH: = 42.0










const TRENCH_WORTH: = 22.0









static var hands_post_on: bool = not UserArgs.args.has("--oldflypost")
const HANDS_SEARCH: = 6.0

var hands: = false

const POST_ARRIVE: = 1.9









const POST_TIMEOUT: = 14.0


const POST_TIMEOUT_PER_M: = 0.55


const SET_UP: = 1.5
const PACK_UP: = 1.1




const PAD_AHEAD: = 1.6





const AUTO_CONFIRM: = 0.42



static var orders_on: = not UserArgs.args.has("--nodroneorder")












static var rooftop_on: = not UserArgs.args.has("--nodronerooftop")


const UP_MIN: = 1.6

const STOREY_BAND: = 1.4


const SKY_LOOK: = 12.0



const CLIMB_WALK: = 4.0

const SKY_TRIES: = 8

enum State{IDLE, POSTING, SETTING, FLYING, PACKING}

signal state_changed()

var body: Soldier = null
var brain: SoldierBrain = null
var game: Node = null

var drones_left: = DRONES
var state: = State.IDLE
var flying: FPVDrone = null




var area: = Vector3.INF
var area_radius: = 26.0


var auto_launch: = false



var target: Node3D = null

var _t: = 0.0
var _post: CoverPoint = null



var _post_deadline: = POST_TIMEOUT
var _queued: = false
var auto_enabled: = true


func init(b: Soldier, br: SoldierBrain, g: Node) -> void :
	body = b
	brain = br
	game = g
	name = "DroneOperator"



func ready_to_launch() -> bool:
	return drones_left > 0 and body != null and not body.dead and not body.downed\
	and (flying == null or not is_instance_valid(flying))



func busy() -> bool:
	return state != State.IDLE


func status() -> String:
	match state:
		State.POSTING: return "MOVING TO POST"
		State.SETTING: return "SETTING UP"
		State.FLYING: return "AIRBORNE"
		State.PACKING: return "PACKING UP"
	return "READY"











func launch_at(at: Vector3, radius: = 26.0, automatic: = false) -> bool:
	if body == null or body.dead or body.downed:
		return false
	if drones_left <= 0:
		return false


	if body.below:
		return false

	target = null
	area = Vector3(at.x, 0.0, at.z)
	area_radius = maxf(radius, 6.0)




	if automatic and SoldierBrain.DIRECT.any_held([brain]):
		return false
	if not automatic:
		SoldierBrain.DIRECT.release_crew([brain])
	auto_launch = automatic
	if state == State.FLYING or (flying != null and is_instance_valid(flying)):
		_queued = true
		return true
	if state == State.IDLE or state == State.PACKING:
		_begin_post()
	return true






func attack_automatically(at: Vector3, confidence: float) -> bool:

	if _target_alive():
		return false
	if not auto_enabled or confidence < AUTO_CONFIRM or not ready_to_launch():
		return false



	if body != null and DroneJammer.cuts(game, at + Vector3.UP * 11.0, int(body.team)):
		return false

	if body != null and Surrender.holds_fire(game, int(body.team), at, 
			FPVDrone.COMMIT * 2.0 + FPVDrone.BLAST):
		return false
	return launch_at(at, FPVDrone.COMMIT * 2.0, true)












func attack_target(t: Node3D) -> bool:
	if not orders_on:
		return false
	if t == null or not is_instance_valid(t) or not (t is Vehicle or t is Soldier):
		return false
	if t.dead or body == null or body.dead or body.downed or t.team == body.team:
		return false



	if body.below or (t is Soldier and (t as Soldier).below):
		return false
	var up: = flying != null and is_instance_valid(flying) and flying.live
	if drones_left <= 0 and not up:
		return false
	target = t
	area = Vector3(t.global_position.x, 0.0, t.global_position.z)
	if up:
		flying.assign(t)
		return true
	if state == State.IDLE or state == State.PACKING:
		_begin_post()
	return true


func _target_alive() -> bool:
	if target == null or not is_instance_valid(target) or target.dead:
		target = null
		return false
	return true






func stand_down() -> void :
	_queued = false
	target = null
	if state == State.IDLE:
		return
	_release_post()
	if state == State.SETTING or state == State.FLYING:
		_go(State.PACKING)
		_t = 0.0
		body.stand_up()
	else:
		_finish()




func _begin_post() -> void :
	_release_post()
	_post = _pick_post()
	_post_deadline = POST_TIMEOUT
	if _post != null:
		_post_deadline += POST_TIMEOUT_PER_M\
		* body.global_position.distance_to(_post.position)

		var rise: = absf(_post.position.y - body.global_position.y)
		if rooftop_on and rise > STOREY_BAND:
			_post_deadline += POST_TIMEOUT_PER_M * CLIMB_WALK * rise
		_post.reserved_by = body
		if brain != null:
			brain.take_order(_post.position, null)




	elif brain != null:
		brain.take_order(body.global_position, null)
	_t = 0.0
	_go(State.POSTING)








func _pick_post() -> CoverPoint:
	if game == null or game.cover == null:
		return null
	if not rooftop_on:
		return _best_post(INF, false)

	var want: = _post_storey()
	var p: = _best_post(want, true)

	if p == null and want != INF and not _open_sky(body.global_position):
		p = _best_post(INF, true)
	return p






func _best_post(want: float, sky: bool) -> CoverPoint:
	var here: Vector3 = body.global_position


	var near_only: bool = hands_post_on and hands and _open_sky(here)
	var cands: Array = []
	var best: CoverPoint = null
	var best_score: = -1000000000.0
	for p: CoverPoint in game.cover.near(here, TRENCH_SEARCH, body.team):
		if p.reserved_by != null and is_instance_valid(p.reserved_by)\
		and p.reserved_by != body:
			continue
		if want != INF:
			if absf(p.position.y - want) > STOREY_BAND:
				continue
		elif p.upper:
			continue



		var trenched: bool = p.kind == CoverPoint.Kind.TRENCH
		var reach: = here.distance_to(p.position)
		if reach > (TRENCH_SEARCH if trenched else POST_SEARCH):
			continue

		if near_only and reach > HANDS_SEARCH:
			continue
		var score: = - reach * 0.5
		if trenched:
			score += TRENCH_WORTH
		elif p.kind == CoverPoint.Kind.LOW:
			score += 2.0
		if game.map != null:
			score -= game.map.exposure_at(body.team, p.position) * 2.2
		if sky:
			cands.append([score, p])
		if score > best_score:
			best_score = score
			best = p
	if not sky or best == null:
		return best


	for i in mini(SKY_TRIES, cands.size()):
		var top: = 0
		for j in range(1, cands.size()):
			if float(cands[j][0]) > float(cands[top][0]):
				top = j
		var c: CoverPoint = cands[top][1]
		if _open_sky(c.position):
			return c
		cands.remove_at(top)
	return best






func _post_storey() -> float:
	if body == null or body.below or body.get("on_hull") == true or body.get("carrier") != null:
		return INF
	var here: Vector3 = body.global_position
	if here.y - _ground_y(here) < UP_MIN:
		return INF
	if _open_sky(here):
		return here.y
	var blk = BlockRoute.block_over(game, here)
	if blk != null and blk.building != null and not blk.building.fallen:
		return float(blk.layout.roof_y())
	return INF



static func _ground_y(p: Vector3) -> float:
	return Terraces.y_at(p) if Terraces.on else 0.0




func _open_sky(p: Vector3) -> bool:
	if body == null or not body.is_inside_tree():
		return true
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.3, p + Vector3.UP * SKY_LOOK, 
		Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
	q.collide_with_areas = false
	return body.get_world_3d().direct_space_state.intersect_ray(q).is_empty()






func _clear_pad(ahead: Vector3) -> Vector3:
	var here: Vector3 = body.global_position
	var space: = body.get_world_3d().direct_space_state
	for k in [0, 1, -1, 2, -2, 3, -3, 4]:
		var d: = ahead.rotated(Vector3.UP, float(k) * PI * 0.25)
		var c: = here + d * PAD_AHEAD
		var reach: = PhysicsRayQueryParameters3D.create(here + Vector3.UP * 0.6, 
			c + Vector3.UP * 0.6, Soldier.LAYER_WORLD)
		reach.collide_with_areas = false
		if not space.intersect_ray(reach).is_empty():
			continue
		var down: = PhysicsRayQueryParameters3D.create(c + Vector3.UP * 0.6, 
			c + Vector3.DOWN * 0.8, Soldier.LAYER_WORLD)
		down.collide_with_areas = false
		var deck: = space.intersect_ray(down)
		if deck.is_empty() or absf((deck.position as Vector3).y - here.y) > 0.45:
			continue
		if not _open_sky(c):
			continue
		return Vector3(c.x, (deck.position as Vector3).y + 0.25, c.z)
	return Vector3.INF


func _release_post() -> void :
	if _post != null and _post.reserved_by == body:
		_post.reserved_by = null
	_post = null


func _begin_setting() -> void :
	if brain != null:
		brain.clear_order()
		brain.suspended = true
	body.halt()
	body.stop_aiming()



	var look: = area - body.global_position
	look.y = 0.0
	if look.length_squared() > 0.04:
		body.face(look.normalized())
	body.sit_down()
	_t = 0.0
	_go(State.SETTING)


func _begin_flight() -> void :



	var cfg = game.get("cfg") if game != null else null
	if game == null or drones_left <= 0 or (cfg != null and not cfg.drones):
		_go(State.PACKING)
		return
	var d: = FPVDrone.new()
	d.name = "FPVDrone"
	game.add_child(d)
	var ahead: = - body.global_transform.basis.z
	ahead.y = 0.0
	if ahead.length_squared() < 0.04:
		ahead = Vector3.FORWARD
	var pad: Vector3 = body.global_position + ahead.normalized() * PAD_AHEAD\
	+ Vector3.UP * 0.25


	if rooftop_on and (body.global_position.y - _ground_y(body.global_position) >= UP_MIN\
	or not _open_sky(pad)):
		var clear: = _clear_pad(ahead.normalized())
		if clear != Vector3.INF:
			pad = clear
	var at_unit: Node3D = target if _target_alive() else null
	if at_unit != null:
		area = Vector3(at_unit.global_position.x, 0.0, at_unit.global_position.z)
	d.launch(game, body, body.team, pad, area, area_radius, at_unit)
	d.automatic = auto_launch and at_unit == null
	d.finished.connect(_on_drone_finished)
	flying = d
	hands = false
	drones_left -= 1
	if game.has_method("register_drone"):
		game.register_drone(d)
	_go(State.FLYING)


func _on_drone_finished(_d: FPVDrone) -> void :
	flying = null


	if (_queued or _target_alive()) and drones_left > 0 and body != null\
	and not body.dead and not body.downed:
		_queued = false



		_begin_flight()
		return
	_queued = false
	if state == State.FLYING:
		_go(State.PACKING)
		_t = 0.0
		if body != null and not body.dead and not body.downed:
			body.stand_up()
		else:
			_finish()


func _finish() -> void :
	hands = false
	_release_post()
	if brain != null:
		brain.suspended = false
	if body != null and not body.dead:
		body.stand_up()
	_go(State.IDLE)


func _go(s: int) -> void :
	if state == s:
		return
	state = s
	state_changed.emit()






static var tick_usec: = 0
static var tick_max_usec: = 0


func _physics_process(delta: float) -> void :
	var t0: = Time.get_ticks_usec()
	_tick(delta)
	var us: = Time.get_ticks_usec() - t0
	tick_usec += us
	tick_max_usec = maxi(tick_max_usec, us)


func _tick(delta: float) -> void :
	if body == null or not is_instance_valid(body):
		return




	if body.dead or body.downed:
		target = null
		if state != State.IDLE:
			_release_post()
			if brain != null:
				brain.suspended = false
			_queued = false






			body.stand_up()
			_go(State.IDLE)
		return

	match state:
		State.POSTING:
			_t += delta
			var reached: bool = _post != null\
			and body.global_position.distance_to(_post.position) < POST_ARRIVE
			if _post == null:
				reached = not body.is_moving()
			if reached or _t > _post_deadline:
				_begin_setting()

		State.SETTING:
			_t += delta


			if _t >= SET_UP:
				_begin_flight()

		State.FLYING:




			body.halt()
			body.stop_aiming()
			if flying == null or not is_instance_valid(flying):
				_on_drone_finished(null)

		State.PACKING:
			body.halt()
			_t += delta
			if _t >= PACK_UP:
				_finish()
