class_name MortarTeam
extends Node
























































































const ROUNDS: = 18

const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")





const GAP: = 0.55









const POST_SEARCH: = 20.0
const TRENCH_SEARCH: = 46.0




const TRENCH_WORTH: = 26.0
const POST_ARRIVE: = 2.4
const POST_TIMEOUT: = 16.0
const POST_TIMEOUT_PER_M: = 0.55










static var close_up_on: bool = not UserArgs.args.has("--oldcloseup")
const CLOSE_UP: = 3.5
const POST_LEASH: = 2.0












static var smoke_here_on: bool = not UserArgs.args.has("--oldsmokepost")
const HERE_WAIT: = 2.0
var _here: = false





static var walk_in_on: bool = not UserArgs.args.has("--oldmortarwalkin")
const WALK_IN_S: = 14.0
var _walk_in_left: = 0.0


const SET_UP: = 2.2
const PACK_UP: = 1.4












const TUBE_AHEAD: = 1.05





const STATION_SLACK: = 0.55



const STATION_REACH: = 6.0




const AUTO_MIN_CLUSTER: = 2
const AUTO_LOOK: = 3.0


const AUTO_REST: = 14.0


const AUTO_ROUNDS: = 5
















const SHEAF_MIN: = 8.0
const SHEAF_MAX: = 34.0





const REARM_NEAR: = 12.0
const REARM_TIME: = 22.0










const REARM_CRATES: = 3.0






const DRY_RETRY: = 10.0








const SETTLE: = 3.0

const STILL_SPAN: = 0.8

const PAIR_NEAR: = 6.0



const PACK_REST: = 6.0






const CLOSE_IN: = 40.0
const CLOSE_OUT: = 30.0
const THREAT_REST: = 15.0

const THREAT_LOOK: = 1.0



const RELAY_EVERY: = 4.0

const RELAY_TURN: = deg_to_rad(35.0)




const LEASH_IN: = 18.0
const LEASH_OUT: = 34.0


const ATTACK_ROUNDS: = 6



const DISPLACE_MARGIN: = 24.0
const DISPLACE_MAX: = 160.0





const SIGHT_TIME: = 1.15














const OP_GARRISON: = preload("res://scripts/logistics/outpost_garrison.gd")





static var smoke_beat_on: bool = not UserArgs.args.has("--oldsmokebeat")
static var pace_on: bool = not UserArgs.args.has("--oldmortarpace")
static var wide_on: bool = not UserArgs.args.has("--oldmortarfall")
const SIGHT_SLOW: = 3.45
const AUTO_REST_SLOW: = 22.0
const ERR_K: = 0.1
const ERR_K_SEEN: = 0.05
const SCATTER_K: = 0.05
const SCATTER_K_SEEN: = 0.03
const WALK_IN: = 0.62
const WALK_IN_SEEN: = 0.42

const ERR_KEEP: = 12.0

var _err: = Vector3.ZERO
var _err_for: = Vector3.INF

static var fall_n: = 0
static var fall_off: = 0.0
const WATCH_MAX: = 6.0



static var deploy_enabled: = not UserArgs.args.has("--nomortardeploy")




enum State{IDLE, POSTING, SETTING, FIRING, PACKING, REARM_WALK, REARM_LOAD, 
	LAID, DISPLACING}

signal state_changed()
signal round_fired(at: Vector3)

var no1: Soldier = null
var no2: Soldier = null
var brain1: SoldierBrain = null
var brain2: SoldierBrain = null
var game: Node = null
var team: = 0

var rounds: = ROUNDS
var state: int = State.IDLE


var target: = Vector3.INF
var sheaf: = SHEAF_MIN
var owed: = 0




var standing_at: = Vector3.INF
var standing_r: = 0.0
var standing_from: = Vector3.INF
var standing_n: = 0

var tube: MortarEmplacement = null
var auto_enabled: = true

var _t: = 0.0
var _gap: = 0.0
var _post: CoverPoint = null
var _post_deadline: = POST_TIMEOUT
var _look_t: = 0.0
var _rest_t: = 0.0
var _station: = Vector3.INF
var _depot: = Vector3.INF




var _depot_base = null
var _depot_paid: = false


var _depot_truck: AmmoTruck = null








static var carrier_rearm_on: bool = not UserArgs.args.has("--oldmortarcrates")
var _depot_crates = null

static var carrier_rearms: = 0
var _topup_t: = 0.0


const TOPUP_ROUNDS: = 3
const TOPUP_STEP: = REARM_TIME / float(ROUNDS) * float(TOPUP_ROUNDS)


var _dry_t: = 0.0
var _dry_at1: = Vector3.INF
var _dry_at2: = Vector3.INF




var _still_t: = 0.0
var _still_at1: = Vector3.INF
var _still_at2: = Vector3.INF
var _threat_t: = THREAT_REST
var _settle_rest: = 0.0
var _threat_look: = 0.0
var _relay_t: = 0.0


var _track: Node3D = null


var _fire_point: = Vector3.INF
var _displace_deadline: = 0.0



var _orders: = {}
var _reissuing: = false

var _stand_watch: = {}

var _close_ups: = 0


var _sight_t: = 0.0
var _watch_t: = 0.0
var _first: = true





var missions: = 0
var fired: = 0

var last_shot: = {}


var smoke: = false
var smoke_marks: = PackedVector3Array()
var smoke_takes: = PackedInt32Array()
var smoke_axis: = Vector3.RIGHT
var _smoke_i: = 0
var smoke_missions: = 0


func init(a: Soldier, b: Soldier, ba: SoldierBrain, bb: SoldierBrain, 
		g: Node) -> void :
	no1 = a
	no2 = b
	brain1 = ba
	brain2 = bb
	game = g
	team = a.team
	name = "MortarTeam"
























func _serviceable() -> bool:
	return no1 != null and is_instance_valid(no1) and not no1.dead and not no1.downed\
	and not no1.blast_helpless() and not no1.retired and not no1.surrendered\
	and is_instance_valid(brain1)\
	and no2 != null and is_instance_valid(no2) and not no2.dead and not no2.downed\
	and not no2.blast_helpless() and not no2.retired and not no2.surrendered\
	and is_instance_valid(brain2)


func ready_to_fire() -> bool:
	return rounds > 0 and _serviceable()





func busy() -> bool:
	return state != State.IDLE and state != State.LAID



func in_action() -> bool:
	return state == State.SETTING or state == State.LAID or state == State.FIRING


func status() -> String:
	match state:
		State.POSTING: return "MOVING TO POSITION"
		State.DISPLACING: return "MOVING INTO RANGE"
		State.SETTING: return "COMING INTO ACTION"
		State.LAID: return "READY"
		State.FIRING: return "FIRING"
		State.PACKING: return "OUT OF ACTION"
		State.REARM_WALK: return "GOING FOR AMMUNITION"
		State.REARM_LOAD: return "RE-ARMING"
	return "READY" if rounds > 0 else "OUT OF AMMUNITION"


func label() -> String:
	return "%d/%d" % [rounds, ROUNDS]




func min_sheaf() -> float:
	return SHEAF_MIN


func max_sheaf() -> float:
	return SHEAF_MAX





func gun_position() -> Vector3:
	if tube != null and is_instance_valid(tube):
		return tube.global_position
	return no1.global_position if no1 != null and is_instance_valid(no1)\
	else Vector3.INF






func arc_from() -> Vector3:
	if tube != null and is_instance_valid(tube):
		return tube.muzzle_point()
	if no1 == null or not is_instance_valid(no1):
		return Vector3.INF

	if in_action():
		var t: = MortarEmplacement.nearest(no1.global_position, 3.0)
		if t != null:
			return t.muzzle_point()
	return no1.global_position + Vector3.UP * 1.1













static var roof_sky_on: bool = not UserArgs.args.has("--oldmortarsky")
const SKY_UP: = 30.0

static var roof_held: = 0



func _open_sky_near(from: Vector3) -> Vector3:
	if game == null or not game.has_method("_free_spot"):
		return from
	for r: float in [6.0, 10.0, 15.0, 22.0]:
		for k in 8:
			var a: = float(k) * TAU / 8.0
			var p: Vector3 = game._free_spot(from + Vector3(cos(a), 0.0, sin(a)) * r)
			if Vector2(p.x - from.x, p.z - from.z).length() <= 30.0 and not _roof_over(p + Vector3.UP * 0.6):
				return p
	return from



func _roof_over(at: Vector3) -> bool:
	if not roof_sky_on or at == Vector3.INF or no1 == null or not is_instance_valid(no1) or not no1.is_inside_tree():
		return false
	var q: = PhysicsRayQueryParameters3D.create(at, at + Vector3.UP * SKY_UP, Soldier.LAYER_ROOF)
	return not no1.get_world_3d().direct_space_state.intersect_ray(q).is_empty()





func refusal(at: Vector3) -> String:
	if not _serviceable():
		return "NO CREW"
	if rounds <= 0:
		return "OUT OF AMMUNITION"

	if in_action() and _roof_over(arc_from()):
		return "UNDER A ROOF"
	var d: = _flat_range(at)
	if d < MortarBomb.MIN_RANGE:
		return "TOO CLOSE"
	if d > MortarBomb.max_range():
		return "OUT OF RANGE"
	return ""











func fire_mission(at: Vector3, radius: = -1.0, count: = 0, standing: = false) -> bool:
	if not refusal(at).is_empty():
		return false


	SoldierBrain.DIRECT.release_crew([brain1, brain2])

	_end_smoke()
	target = Vector3(at.x, _ground_y(at), at.z)
	sheaf = SHEAF_MIN if radius < 0.0 else clampf(radius, SHEAF_MIN, SHEAF_MAX)
	owed = rounds if count <= 0 else mini(count, rounds)
	missions += 1
	_take_standing(standing)
	_rest_t = 0.0


	_track = null
	_fire_point = Vector3.INF

	_first = true
	if state == State.FIRING or state == State.LAID:




		if tube != null:
			tube.lay_to(target)
		if state == State.LAID:
			_begin_firing()
		return true
	if state == State.SETTING:

		if tube != null:
			tube.lay_to(target)
		return true
	if state == State.PACKING:




		_orders.clear()
		return true

	if state == State.POSTING and _here:
		_begin_post()
		return true
	if state == State.IDLE or state == State.DISPLACING:
		_begin_post()
	return true



func _take_standing(standing: bool) -> void :
	if not standing or not GradLauncher.standing_on:
		standing_at = Vector3.INF
		return
	if not standing_on_at(target) or absf(standing_r - sheaf) > 0.5:
		standing_n = 0
		standing_from = no1.global_position if no1 != null and is_instance_valid(no1) else Vector3.INF
	standing_at = target
	standing_r = sheaf
	standing_n += 1



func standing() -> bool:
	return standing_at != Vector3.INF



func standing_on_at(at: Vector3) -> bool:
	return standing() and Vector2(standing_at.x - at.x, standing_at.z - at.z).length() < 1.0



func clear_mission() -> void :
	standing_at = Vector3.INF
	standing_r = 0.0
	standing_from = Vector3.INF






func ceasable() -> bool:
	return standing() or owed > 0


func cease() -> bool:
	var had: = ceasable()
	clear_mission()
	owed = 0
	_end_smoke()
	_track = null
	_fire_point = Vector3.INF
	_rest_t = maxf(_rest_t, auto_rest())
	return had




func restand(at: Vector3, r: float) -> void :
	if not GradLauncher.standing_on:
		return
	standing_at = Vector3(at.x, _ground_y(at), at.z)
	standing_r = clampf(r, SHEAF_MIN, SHEAF_MAX)
	standing_from = Vector3.INF
	standing_n = 0





func _resume_standing() -> bool:
	var no: = refusal(standing_at)
	if no == "":
		return fire_mission(standing_at, standing_r, 0, true)
	if no != "OUT OF RANGE" and no != "TOO CLOSE":
		return false
	_end_smoke()
	target = standing_at
	sheaf = standing_r
	owed = rounds
	_first = true
	_track = null
	_fire_point = standing_from if standing_from != Vector3.INF else _firing_point(standing_at)
	if _flat_dist(_fire_point, standing_at) < MortarBomb.MIN_RANGE + 6.0\
	or _flat_dist(_fire_point, standing_at) > MortarBomb.max_range() - 6.0:
		_fire_point = _firing_point(standing_at)
	standing_n += 1
	_begin_displacing()
	return true







func smoke_mission(at: Vector3, radius: = -1.0, axis: = Vector3.INF) -> bool:
	if not MortarSmoke.on or not refusal(at).is_empty():
		return false
	var r: = clampf(radius if radius > 0.0 else MortarSmoke.CALL_R, SHEAF_MIN, SHEAF_MAX)
	var n: = mini(MortarSmoke.rounds_for(r), rounds)
	var ax: = axis if axis != Vector3.INF and Vector2(axis.x, axis.z).length_squared() > 0.0001\
	else MortarSmoke.axis_for(gun_position(), at)
	_here = smoke_here_on
	var took: = n > 0 and fire_mission(at, r, n, false)
	_here = false
	if not took:
		return false
	smoke = true
	smoke_axis = ax
	smoke_marks = MortarSmoke.marks(target, r, n, ax)
	smoke_takes = SmokeCloud.deal_takes(n, target)
	_smoke_i = 0
	_first = false
	smoke_missions += 1
	MortarSmoke.missions += 1

	NetVehicles.pair_smoke(game, self, n)
	return true



func laying_smoke() -> bool:
	return smoke and owed > 0







func answers_smoke(n: int, person: bool, force: int) -> bool:
	if not MortarSmoke.call_on or not auto_enabled or not ready_to_fire() or rounds < n + MortarSmoke.KEEP:
		return false
	if int(no1.force) != force or waits() or standing() or _track != null or laying_smoke():
		return false
	if SoldierBrain.DIRECT.any_held([brain1, brain2]) or _roof_over(arc_from()):
		return false
	if state == State.LAID or state == State.SETTING:
		return true
	return not person and state == State.FIRING



func _end_smoke() -> void :
	if smoke:
		NetVehicles.pair_smoke(game, self, 0)
	smoke = false
	smoke_marks = PackedVector3Array()
	smoke_takes = PackedInt32Array()
	_smoke_i = 0





func net_smoke(at: Vector3, r: float, ax: Vector3, n: int) -> void :
	if n <= 0:
		_end_smoke()
		return
	smoke = true
	smoke_axis = ax
	smoke_marks = MortarSmoke.marks(at, r, n, ax)
	smoke_takes = PackedInt32Array()
	_smoke_i = 0









func fire_on(t: Object) -> bool:
	if not refusal_on(t).is_empty():
		return false
	var at: = thing_at(t)
	var d: = _flat_range(at)
	if MortarBomb.in_range(d):
		if not fire_mission(at, SHEAF_MIN, ATTACK_ROUNDS):
			return false
		_track = t as Node3D if (t is Soldier or t is Vehicle) else null
		return true

	_end_smoke()
	target = Vector3(at.x, _ground_y(at), at.z)
	sheaf = SHEAF_MIN
	owed = mini(ATTACK_ROUNDS, rounds)
	missions += 1
	_first = true
	_track = t as Node3D if (t is Soldier or t is Vehicle) else null
	_fire_point = _firing_point(at)
	if in_action():


		_begin_packing()
	else:
		_begin_displacing()
	return true




func refusal_on(t: Object) -> String:
	if not _serviceable():
		return "NO CREW"
	if rounds <= 0:
		return "OUT OF AMMUNITION"
	var at: = thing_at(t)
	if at == Vector3.INF:
		return "NO TARGET"
	var d: = _flat_range(at)
	if d < MortarBomb.MIN_RANGE:
		return "TOO CLOSE"
	if d > MortarBomb.max_range() + DISPLACE_MAX:
		return "OUT OF RANGE"
	return ""








static func of_man(body) -> MortarTeam:
	if body == null or not is_instance_valid(body):
		return null
	var t = body.mortar_team
	return t as MortarTeam if t != null and is_instance_valid(t) else null


static func thing_at(t: Object) -> Vector3:
	if t == null or not is_instance_valid(t):
		return Vector3.INF
	if t is Node3D and (t is Soldier or t is Vehicle):
		return (t as Node3D).global_position
	if t.has_method("centre"):
		return t.centre()
	var c = t.get("centre")
	if c is Vector3:
		return c
	if t is Node3D:
		return (t as Node3D).global_position
	return Vector3.INF





func _firing_point(at: Vector3) -> Vector3:
	var here: Vector3 = no1.global_position
	var flat: = Vector3(at.x - here.x, 0.0, at.z - here.z)
	var d: = flat.length()
	if d < 0.5:
		return here
	var dir: = flat / d
	var want: float = MortarBomb.max_range() - DISPLACE_MARGIN if d > MortarBomb.max_range()\
	else MortarBomb.MIN_RANGE + DISPLACE_MARGIN
	var p: = Vector3(at.x, 0.0, at.z) - dir * want
	if game != null and game.has_method("_free_spot"):
		p = game._free_spot(p)
	p.y = _ground_y(p)
	return p









func heard_order(b: Object) -> void :
	if _reissuing or (b != brain1 and b != brain2) or b == null:
		return

	clear_mission()
	_orders[b] = [b.order_at, b.get("_order_slot"), b.order_radius]
	_still_t = 0.0
	match state:
		State.SETTING, State.LAID, State.FIRING:
			owed = 0
			_track = null
			_fire_point = Vector3.INF




			if b.body != null and is_instance_valid(b.body):
				b.body.halt()
			_begin_packing()
		State.PACKING:
			owed = 0
			_track = null
			_fire_point = Vector3.INF
			if b.body != null and is_instance_valid(b.body):
				b.body.halt()
		State.POSTING, State.DISPLACING, State.REARM_WALK, State.REARM_LOAD:
			owed = 0
			_track = null
			_fire_point = Vector3.INF
			_release_post()
			_go(State.IDLE)
		_:
			pass








func _carry_out_orders(reissue: bool) -> void :
	if _orders.is_empty():
		return
	var told: Array = _orders.keys()
	_reissuing = true
	for b in told:
		if not reissue:
			break
		if b == null or not is_instance_valid(b) or b.body == null\
		or not is_instance_valid(b.body) or b.body.dead:
			continue
		var o: Array = _orders[b]
		var slot = o[1]
		if slot != null and ( not is_instance_valid(slot) or (slot.reserved_by != null
				and is_instance_valid(slot.reserved_by) and slot.reserved_by != b.body)):
			slot = null
		b.take_order(o[0], slot, float(o[2]), true)

	var lead = told[0]
	for b in [brain1, brain2]:
		if b == null or not is_instance_valid(b) or told.has(b):
			continue
		if b.body == null or not is_instance_valid(b.body) or b.body.dead:
			continue
		var at: Vector3 = (_orders[lead] as Array)[0]
		if at != Vector3.INF:
			b.take_order(at + _beside(at), null)
	_reissuing = false
	_orders.clear()





func attack_automatically(at: Vector3) -> bool:
	if not auto_enabled or not ready_to_fire() or waits():
		return false

	if _holds_own_fire(at):
		return false

	if _roof_over(arc_from()):
		roof_held += 1
		return false

	if SoldierBrain.DIRECT.any_held([brain1, brain2]):
		return false
	return fire_mission(at, SHEAF_MIN * 1.4, AUTO_ROUNDS)









static var move_holds: bool = not UserArgs.args.has("--oldmortarmove")


func _holds_own_fire(at: Vector3) -> bool:
	if not move_holds or no1 == null or not is_instance_valid(no1) or game == null:
		return false
	if not (game.human_team(team) if game.has_method(&"human_team") else false):
		return false
	if state == State.IDLE and (no1.is_moving() or (no2 != null and is_instance_valid(no2) and no2.is_moving())):
		return true


	for b in [brain1, brain2]:
		if b != null and is_instance_valid(b) and b._obeying():
			return true
	return _arc_masked(at)




func _arc_masked(at: Vector3) -> bool:
	var from: = arc_from()
	if from == Vector3.INF or not no1.is_inside_tree():
		return false
	var v: = MortarBomb.solve(from, at)
	if v == Vector3.ZERO:
		return false
	var t_arm: float = MortarBomb.ARM_M / maxf(v.length(), 1.0)
	var space: = no1.get_world_3d().direct_space_state
	var p: = from
	for i in 4:
		var t: = t_arm * float(i + 1) / 4.0
		var q2: = from + v * t + Vector3.DOWN * (0.5 * MortarBomb.GRAVITY * t * t)
		var q: = PhysicsRayQueryParameters3D.create(p, q2, Soldier.LAYER_WORLD)
		if not space.intersect_ray(q).is_empty():
			return true
		p = q2
	return false





func waits() -> bool:
	return IndirectReach.waits(team, no1.force if no1 != null and is_instance_valid(no1) else 0, false)




func stand_down() -> void :
	owed = 0
	_track = null
	_fire_point = Vector3.INF
	clear_mission()
	if state == State.IDLE:
		return
	_release_post()
	if in_action():
		_begin_packing()
	elif state != State.PACKING:
		_finish()




func _begin_post() -> void :
	_release_post()

	var here: = _here or (smoke_here_on and laying_smoke())
	_post = _pick_post() if not here else null
	_post_deadline = POST_TIMEOUT
	var at: Vector3 = _post.position if _post != null else no1.global_position

	if here and close_up_on and no2 != null and is_instance_valid(no2) and _apart() > CLOSE_UP:
		at = (no1.global_position + no2.global_position) * 0.5

	if _post == null and _roof_over(at + Vector3.UP * 0.6):
		at = _open_sky_near(at)
		_post_deadline += POST_TIMEOUT_PER_M * no1.global_position.distance_to(at)
	if _post != null:
		_post_deadline += POST_TIMEOUT_PER_M * no1.global_position.distance_to(at)
		_post.reserved_by = no1

	var leash: = SoldierBrain.ORDER_COVER_RADIUS
	if close_up_on:
		leash = POST_LEASH
		if no2 != null and is_instance_valid(no2):
			_post_deadline = maxf(_post_deadline, POST_TIMEOUT + POST_TIMEOUT_PER_M * no2.global_position.distance_to(at))
	if here and no2 != null and is_instance_valid(no2):
		_post_deadline = HERE_WAIT + POST_TIMEOUT_PER_M * maxf(no2.global_position.distance_to(at), 
			no1.global_position.distance_to(at))




	if brain1 != null:
		brain1.take_order(at, null, leash)
	if brain2 != null:



		brain2.take_order(at + _beside(at), null, leash)
	_t = 0.0
	_go(State.POSTING)





func _beside(at: Vector3) -> Vector3:
	var out: = _aim_bearing(at)
	return Vector3.UP.cross(out).normalized() * 1.3


func _aim_bearing(from: Vector3) -> Vector3:
	var aim: Vector3 = target if target.x != INF else _fallback_aim()
	var d: = Vector3(aim.x - from.x, 0.0, aim.z - from.z)
	return d.normalized() if d.length_squared() > 0.01\
	else - no1.global_transform.basis.z




func _fallback_aim() -> Vector3:
	return no1.global_position - no1.global_transform.basis.z * 60.0





func _pick_post() -> CoverPoint:
	if game == null or game.get("cover") == null:
		return null
	var here: Vector3 = no1.global_position
	var best: CoverPoint = null
	var best_score: = -1000000000.0
	for p: CoverPoint in game.cover.near(here, TRENCH_SEARCH, team):
		if p.reserved_by != null and is_instance_valid(p.reserved_by)\
		and p.reserved_by != no1:
			continue
		if p.upper:
			continue

		if _roof_over(p.position + Vector3.UP * 0.6):
			continue
		var trenched: bool = p.kind == CoverPoint.Kind.TRENCH
		var reach: = here.distance_to(p.position)



		if reach > (TRENCH_SEARCH if trenched else POST_SEARCH):
			continue



		if target.x != INF and not MortarBomb.in_range(
				Vector2(target.x - p.position.x, target.z - p.position.z).length()):
			continue
		var score: = - reach * 0.5
		if trenched:
			score += TRENCH_WORTH
		elif p.kind == CoverPoint.Kind.LOW:
			score += 2.0
		if game.get("map") != null:
			score -= game.map.exposure_at(team, p.position) * 2.2
		if score > best_score:
			best_score = score
			best = p
	return best


func _release_post() -> void :
	if _post != null and _post.reserved_by == no1:
		_post.reserved_by = null
	_post = null


func _begin_setting() -> void :
	_close_ups = 0
	for b in [brain1, brain2]:
		if b != null:
			b.clear_order()
			b.suspended = true
	for m in [no1, no2]:
		m.halt()
		m.stop_aiming()
	_still_t = 0.0
	_relay_t = RELAY_EVERY
	_threat_look = THREAT_LOOK
	_first = true







	var lay: Vector3 = target if target.x != INF and owed > 0 else _threat_point()
	var out: = _flat(lay - no1.global_position) if lay != Vector3.INF\
	else _flat( - no1.global_transform.basis.z)
	var at: Vector3 = CrewStand.site(no1, out, TUBE_AHEAD)
	at.y = _ground_y(at)
	_raise_tube(at, lay)
	_walk_in_left = 0.0


	if walk_in_on and owed > 0 and tube != null and no2 != null and is_instance_valid(no2) and brain2 != null\
	and no2.global_position.distance_to(tube.loader_stand()) > STATION_REACH:
		brain2.suspended = false
		_reissuing = true
		brain2.take_order(tube.loader_stand(), null, 1.0, true)
		_reissuing = false
		_walk_in_left = WALK_IN_S
	_t = 0.0
	_go(State.SETTING)


func _raise_tube(at: Vector3, lay: = Vector3.INF) -> void :
	if tube != null and is_instance_valid(tube):
		tube.queue_free()
	tube = MortarEmplacement.new()
	tube.name = "Mortar"
	var host: Node = game if game != null else get_parent()
	host.add_child(tube)
	tube.setup(game, team, at, no1)
	no1.show_slung_tube(false)
	if lay != Vector3.INF:
		tube.lay_to(lay)
	elif target.x != INF:
		tube.lay_to(target)



	tube.advance(10.0)



	tube.place_box(float(rounds) / float(ROUNDS))
	_station = at


func _begin_firing() -> void :
	_gap = 0.0
	_sight_t = 0.0
	_watch_t = 0.0
	_go(State.FIRING)


func _begin_packing() -> void :
	if no2 != null and is_instance_valid(no2):
		no2.stop_mortar_load()
	if no1 != null and is_instance_valid(no1):
		no1.set_glassing(Vector3.INF, false)
	_watch_t = 0.0
	_sight_t = 0.0
	_t = 0.0
	_go(State.PACKING)




func sandbox_fill() -> void :
	var rearming: = state == State.REARM_WALK or state == State.REARM_LOAD
	if rounds >= ROUNDS and not rearming:
		return
	rounds = ROUNDS
	if rearming:
		if _depot_base != null and is_instance_valid(_depot_base) and _depot_paid:
			_depot_base.leave_reload_line(self)
		_finish()


func _finish() -> void :
	_release_post()
	_drop_tube()



	_rest_t = auto_rest()
	_settle_rest = PACK_REST
	_still_t = 0.0
	for b in [brain1, brain2]:
		if b != null:
			b.suspended = false
	_stand_up()
	_go(State.IDLE)

	_carry_out_orders(true)





	if not _serviceable():
		owed = 0
		_fire_point = Vector3.INF
		_track = null
	elif _fire_point != Vector3.INF and owed > 0:
		_begin_displacing()
	elif owed > 0 and target.x != INF and rounds > 0:
		_begin_post()




func _stand_up() -> void :
	for m in [no1, no2]:
		if m != null and is_instance_valid(m):
			m.stop_mortar_load()
			m.set_glassing(Vector3.INF, false)
			m.set_mortar_kneel(false)
			m.set_mortar_sight(false)
			m.set_stance(0.0)






func dismantle() -> void :
	owed = 0
	_track = null
	_fire_point = Vector3.INF
	clear_mission()
	_orders.clear()
	_release_post()
	_drop_tube()
	_stand_up()
	_go(State.IDLE)




func _begin_displacing() -> void :
	if _fire_point == Vector3.INF:
		_begin_post()
		return
	if tube != null and is_instance_valid(tube):
		_release_post()
		_drop_tube()
		_stand_up()
	for b in [brain1, brain2]:
		if b != null:
			b.suspended = false
	if brain1 != null:
		brain1.take_order(_fire_point, null)
	if brain2 != null:
		brain2.take_order(_fire_point + _beside(_fire_point), null)
	_displace_deadline = 25.0\
	+ no1.global_position.distance_to(_fire_point) / (Soldier.WALK_SPEED * 0.6)
	_t = 0.0
	_go(State.DISPLACING)


func _drop_tube() -> void :
	if tube != null and is_instance_valid(tube):
		tube.queue_free()
	tube = null
	_station = Vector3.INF
	if no1 != null and is_instance_valid(no1):
		no1.show_slung_tube(true)


func _go(s: int) -> void :
	if state == s:
		return
	state = s
	state_changed.emit()




func _begin_rearm() -> void :
	_drop_tube()
	_stand_up()
	_track = null
	_fire_point = Vector3.INF
	_depot = _depot_point()
	if _depot == Vector3.INF:
		_finish()
		return
	for b in [brain1, brain2]:
		if b != null:
			b.suspended = false
	if brain1 != null:
		brain1.take_order(_depot, null)
	if brain2 != null:
		brain2.take_order(_depot + _beside(_depot), null)
	_t = 0.0
	_go(State.REARM_WALK)










func _depot_point() -> Vector3:
	_depot_base = null
	_depot_paid = false
	_depot_truck = null
	_depot_crates = null
	if game == null:
		return Vector3.INF



	var truck: = TruckRearm.nearest(game, team, no1.global_position, 
		INF if GradLauncher.fob_ammo_on else TruckRearm.REACH)
	var truck_d: = INF if truck == null else no1.global_position.distance_to(truck.global_position)

	var crates = _nearest_crates() if carrier_rearm_on else null
	var crates_d: float = INF if crates == null else no1.global_position.distance_to(crates.veh.global_position)
	if crates != null and crates_d < truck_d and crates_d < _nearest_base_d():
		_depot_crates = crates
		return crates.issue_point(no1.global_position)
	var net = game.get("supply")
	if net != null:
		var best: Fob = null
		var best_d: = INF
		for f: Fob in net.fobs:
			if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
				continue
			if net.has_method("is_live") and not net.is_live(f):
				continue
			var d: float = no1.global_position.distance_to(f.global_position)


			if GradLauncher.fob_ammo_on and f.ammo < rearm_crates():
				d += 20000.0
			if d < best_d:
				best_d = d
				best = f
		if truck != null and truck_d < best_d:
			_depot_truck = truck
			return truck.issue_point(no1.global_position)
		if best != null:
			_depot_base = best
			_depot_paid = true
			return best.issue_point(no1.global_position)
	if truck != null:
		_depot_truck = truck
		return truck.issue_point(no1.global_position)
	if game.has_method("_home"):
		return game._home(team)
	var arena = game.get("arena")
	if arena != null and arena.spawns.size() > 0:
		return arena.spawns[team % arena.spawns.size()]
	return Vector3.INF



func _nearest_crates():
	var vs = game.get("vehicles") if game != null else null
	if vs == null or no1 == null:
		return null
	var best = null
	var best_d: = INF
	for v in vs:
		if not is_instance_valid(v) or v.dead or int(v.team) != team or v.crates == null or not v.crates.can_issue():
			continue
		var d: = Vector2(v.global_position.x - no1.global_position.x, v.global_position.z - no1.global_position.z).length()
		if d < best_d:
			best_d = d
			best = v.crates
	return best



func _nearest_base_d() -> float:
	var net = game.get("supply") if game != null else null
	if net == null:
		return INF
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if net.has_method("is_live") and not net.is_live(f):
			continue
		var d: float = no1.global_position.distance_to(f.global_position)
		if GradLauncher.fob_ammo_on and f.ammo < rearm_crates():
			d += 20000.0
		best_d = minf(best_d, d)
	return best_d




func _physics_process(delta: float) -> void :
	if no1 == null or not is_instance_valid(no1):
		return


	if not _serviceable():
		if state != State.IDLE:
			_finish()
		return

	match state:
		State.IDLE:
			_tick_idle(delta)
		State.POSTING:
			_t += delta
			var reached: bool = _post != null\
			and no1.global_position.distance_to(_post.position) < POST_ARRIVE
			if _post == null:
				reached = not no1.is_moving()

			if reached and close_up_on and _t <= _post_deadline and _apart() > CLOSE_UP:
				reached = false
			if reached or _t > _post_deadline:
				_begin_setting()
		State.DISPLACING:
			_tick_displacing(delta)
		State.SETTING:
			if tube != null and is_instance_valid(tube):
				tube.advance(delta)
				_crew_poses(Vector3.INF)
			_hold_station(delta)
			_t += delta
			if _t >= SET_UP:
				if owed > 0 and target.x != INF:
					_begin_firing()
				else:
					_go(State.LAID)
		State.LAID:
			_tick_laid(delta)
		State.FIRING:
			_tick_firing(delta)
		State.PACKING:
			if tube != null and is_instance_valid(tube):
				_crew_poses(Vector3.INF)
			_hold_station(delta)
			_t += delta
			if _t >= PACK_UP:
				if rounds <= 0:
					_begin_rearm()
				else:
					_finish()
		State.REARM_WALK:
			_t += delta
			if no1.global_position.distance_to(_depot) < REARM_NEAR:
				_t = 0.0
				_go(State.REARM_LOAD)
			elif _t > 90.0:
				_finish()
		State.REARM_LOAD:
			_tick_rearm_load(delta)








func _tick_rearm_load(delta: float) -> void :


	if _depot_crates != null:
		if not is_instance_valid(_depot_crates) or not _depot_crates.can_issue()\
		or _depot_crates.issue_gap(no1.global_position) > REARM_NEAR:
			_depot_crates = null
			_begin_rearm()
			return
		_t += delta
		if _t < REARM_TIME:
			return
		var want: = maxi(ceili(REARM_CRATES * float(ROUNDS - rounds) / float(ROUNDS)), 1)
		var got: = 0
		for k in want:
			if _depot_crates.issue():
				got += 1
		rounds = mini(ROUNDS, rounds + roundi(float(ROUNDS) * float(got) / REARM_CRATES))
		if got > 0:
			carrier_rearms += 1
		_depot_crates = null
		_finish()
		return


	if _depot_truck != null:
		if not TruckRearm.usable(_depot_truck):
			_depot_truck = null
			_begin_rearm()
			return
		_t += delta
		if _t < REARM_TIME:
			return
		var got: = TruckRearm.take(_depot_truck, REARM_CRATES * float(ROUNDS - rounds) / float(ROUNDS))
		rounds = mini(ROUNDS, rounds + roundi(float(ROUNDS) * got / REARM_CRATES))
		_depot_truck = null
		_finish()
		return
	if _depot_paid:
		if not is_instance_valid(_depot_base) or _depot_base.team != team\
		or _depot_base.hp <= 0.0:
			_begin_rearm()
			return


		if not _depot_base.reload_turn(self, rearm_crates()):
			_t = 0.0
			return
	_t += delta
	if _t < REARM_TIME:
		return
	if _depot_paid:


		_depot_base.deliver( - rearm_crates())
		_depot_base.leave_reload_line(self)
	rounds = ROUNDS
	_finish()





static func rearm_crates() -> float:
	return REARM_CRATES if SupplyNet.rule_on("--oldfobammo") else 0.0





func _truck_topup(delta: float) -> void :
	if rounds >= ROUNDS or not TruckRearm.on:
		_topup_t = 0.0
		return
	_topup_t += delta
	if _topup_t < TOPUP_STEP:
		return
	_topup_t = 0.0
	var t: = TruckRearm.nearest(game, team, no1.global_position, TruckRearm.BESIDE)
	if t == null:
		return
	var n: = mini(TOPUP_ROUNDS, ROUNDS - rounds)
	var got: = TruckRearm.take(t, REARM_CRATES * float(n) / float(ROUNDS))
	rounds = mini(ROUNDS, rounds + roundi(float(ROUNDS) * got / REARM_CRATES))










static var post_feed_on: bool = not UserArgs.args.has("--nomortarpost")
const POST_FEED_R: = 9.0
const POST_KEEP: = 4.0
var _post_t: = 0.0

static var post_topups: = 0







static var pit_place_on: bool = not UserArgs.args.has("--nomortarpit")
const PIT_AT: = 1.2
const PIT_WALK: = 7.0
var _pit_look: = 0.0
var _pit_hold: = 0.0
var _pit_at: = Vector3.INF

var _pit_done: = 0

static var pit_sent: = 0



func _to_pit_place(delta: float) -> bool:
	_pit_look -= delta
	if _pit_look > 0.0:
		return false
	_pit_look = 0.5
	if no1 == null or no2 == null or brain1 == null or brain2 == null or game == null:
		return false
	var net = game.get("supply")
	if net == null or net.get("posts") == null:
		return false
	var here: Vector3 = no1.global_position
	var in_post: = 0
	for f in net.posts:
		if not is_instance_valid(f) or f.outpost == null or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var o: Outpost = f.outpost
		if here.y > -0.5 or not o.contains(here, 0.2):
			continue
		in_post = f.get_instance_id()
		if _pit_done == in_post:
			return false
		var at1: Vector3 = OP_GARRISON.mortar_spot(o, false)
		var at2: Vector3 = OP_GARRISON.mortar_spot(o, true)
		_pit_done = in_post
		if _flat_dist(here, at1) <= PIT_AT and _flat_dist(no2.global_position, at2) <= PIT_AT + 0.8:
			return false

		for other in game.get("mortars"):
			if other != self and is_instance_valid(other) and other.no1 != null and is_instance_valid(other.no1)\
			and not other.no1.dead and _flat_dist(other.no1.global_position, at1) < PIT_AT + 1.0:
				return false
		brain1.take_order(at1, null, 0.8, true)
		brain2.take_order(at2, null, 0.8, true)
		_still_t = 0.0
		_pit_hold = PIT_WALK
		_pit_at = at1
		pit_sent += 1
		return true
	if in_post == 0:
		_pit_done = 0
	return false



func _feeding_post() -> Fob:
	if not post_feed_on or game == null or no1 == null or not is_instance_valid(no1):
		return null
	var net = game.get("supply")
	if net == null or net.get("posts") == null:
		return null
	var here: Vector3 = no1.global_position
	for f in net.posts:
		if not is_instance_valid(f) or f.outpost == null or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if f.ammo <= POST_KEEP + 0.01:
			continue
		if Vector2(f.global_position.x - here.x, f.global_position.z - here.z).length() <= POST_FEED_R:
			return f
	return null



func _post_topup(delta: float) -> void :
	if rounds >= ROUNDS or not post_feed_on:
		_post_t = 0.0
		return
	_post_t += delta
	if _post_t < TOPUP_STEP:
		return
	_post_t = 0.0
	var f: = _feeding_post()
	if f == null:
		return
	var n: = mini(TOPUP_ROUNDS, ROUNDS - rounds)
	var cost: = minf(rearm_crates() * float(n) / float(ROUNDS), f.ammo - POST_KEEP)
	if cost > 0.0:
		f.deliver( - cost)
	rounds = mini(ROUNDS, rounds + n)
	post_topups += 1






func _tick_dry(delta: float) -> void :

	if rounds <= 0 and _serviceable() and _feeding_post() != null:
		_post_topup(delta)
		_dry_t = 0.0
		return
	if rounds > 0 or not _serviceable() or not SupplyNet.rule_on("--oldfobammo"):
		_dry_t = 0.0
		return
	var p1: Vector3 = no1.global_position
	var p2: Vector3 = no2.global_position
	if _dry_at1 == Vector3.INF or _flat_dist(p1, _dry_at1) > STILL_SPAN\
	or _flat_dist(p2, _dry_at2) > STILL_SPAN:
		_dry_at1 = p1
		_dry_at2 = p2
		_dry_t = 0.0
		return
	_dry_t += delta
	if _dry_t >= DRY_RETRY:
		_dry_t = 0.0
		_dry_at1 = Vector3.INF
		_begin_rearm()





func _tick_idle(delta: float) -> void :


	_carry_out_orders(false)
	_threat_t += delta
	_settle_rest = maxf(_settle_rest - delta, 0.0)
	if not ready_to_fire():
		_still_t = 0.0
		_tick_dry(delta)
		return
	_dry_t = 0.0


	if standing():
		if not _resume_standing():
			clear_mission()
		return



	if pit_place_on:
		if _pit_hold > 0.0:
			_pit_hold -= delta
			if no1 != null and is_instance_valid(no1) and _flat_dist(no1.global_position, _pit_at) > PIT_AT:
				return
			_pit_hold = 0.0
		elif _to_pit_place(delta):
			return
	if auto_enabled and not waits():
		_rest_t = maxf(_rest_t - delta, 0.0)
		if _rest_t <= 0.0:
			_look_t -= delta
			if _look_t <= 0.0:
				_look_t = AUTO_LOOK
				var at: = _auto_target()
				if at != Vector3.INF:














					attack_automatically(at)
					return
	if deploy_enabled and _can_settle(delta):
		_begin_setting()






func _can_settle(delta: float) -> bool:
	_apart_rest = maxf(_apart_rest - delta, 0.0)
	if pair_close_on and _flat_dist(no1.global_position, no2.global_position) >= PAIR_NEAR:
		_tick_apart(delta, no1.global_position, no2.global_position)
	else:
		_apart_t = 0.0
		_apart_at1 = Vector3.INF






	var p1: Vector3 = no1.global_position
	var p2: Vector3 = no2.global_position
	var still: = _flat_dist(p1, _still_at1) < STILL_SPAN\
	and _flat_dist(p2, _still_at2) < STILL_SPAN\
	and not no1.stowed() and not no2.stowed()\
	and not no1.below and not no2.below\
	and _flat_dist(p1, p2) < PAIR_NEAR
	if still:
		_still_t += delta
	else:
		_still_t = 0.0
		_still_at1 = p1
		_still_at2 = p2
	if _still_t < SETTLE or _settle_rest > 0.0 or _threat_t < THREAT_REST:
		return false
	if not _section_settled():
		return false
	_threat_look -= delta
	if _threat_look > 0.0:
		return false
	_threat_look = THREAT_LOOK
	if not _on_open_deck(no1) or not _on_open_deck(no2):
		return false
	if _close_enemy(CLOSE_IN):
		_threat_t = 0.0
		return false
	return not _pair_walled()









static var pair_close_on: = not UserArgs.args.has("--oldpairapart")
const APART_REST: = 9.0
const APART_TRIES: = 2
const APART_LONG: = 150.0

static var closed_up: = 0
var _apart_t: = 0.0
var _apart_n: = 0
var _apart_rest: = 0.0
var _apart_at1: = Vector3.INF
var _apart_at2: = Vector3.INF

func _tick_apart(delta: float, p1: Vector3, p2: Vector3) -> void :
	var stopped: = _apart_at1 != Vector3.INF and _flat_dist(p1, _apart_at1) < STILL_SPAN\
	and _flat_dist(p2, _apart_at2) < STILL_SPAN\
	and not no1.stowed() and not no2.stowed() and not no1.below and not no2.below
	if not stopped:
		_apart_t = 0.0
		_apart_at1 = p1
		_apart_at2 = p2
		return
	_apart_t += delta
	if _apart_t < SETTLE or _apart_rest > 0.0 or _threat_t < THREAT_REST or brain2 == null:
		return
	_apart_rest = APART_REST
	_apart_t = 0.0
	if not _section_settled() or _close_enemy(CLOSE_IN):
		return

	_apart_n += 1
	if _apart_n > APART_TRIES:
		_apart_n = 0
		_apart_rest = APART_LONG
		return
	if not TickCrew.phase or TickCrew.tally(&"MortarTeam.closed_up"):
		closed_up += 1
	_still_t = 0.0
	_reissuing = true
	brain2.take_order(p1 + _beside(p1), null)
	_reissuing = false




func _pair_walled() -> bool:
	if not CrewStand.walled(no2, no1.global_position):
		_close_ups = 0
		return false
	if brain2 == null or _close_ups >= CrewStand.CLOSE_UPS:
		return false
	_close_ups += 1
	if not TickCrew.phase or TickCrew.tally(&"CrewStand.sent_round"):
		CrewStand.sent_round += 1
	_still_t = 0.0
	_reissuing = true
	brain2.take_order(no1.global_position + _beside(no1.global_position), null)
	_reissuing = false
	return true






func _on_open_deck(m: Soldier) -> bool:
	if m.dead or m.downed or m.stowed() or m.carrier != null or m.seated\
	or m.below or m.in_melee or m.surrendered or m.blast_helpless():
		return false
	return absf(m.global_position.y - _ground_y(m.global_position)) < 0.9




func _section_moving(at: Vector3, r: float) -> bool:
	var sq = brain1.squad if brain1 != null else null
	if sq == null or not is_instance_valid(sq):
		return false
	return (sq.cmd == Squad.Cmd.MOVE or sq.cmd == Squad.Cmd.FLANK_L
		or sq.cmd == Squad.Cmd.FLANK_R or sq.cmd == Squad.Cmd.CAPTURE
		or sq.cmd == Squad.Cmd.WITHDRAW) and _flat_dist(sq.cmd_at, at) > r








func _section_settled() -> bool:
	var at: Vector3 = no1.global_position
	if _section_moving(at, LEASH_IN):
		return false
	if brain1.has_order() and brain1.order_at != Vector3.INF:




		return _flat_dist(brain1.order_at, at) <= LEASH_OUT
	if brain1._holds_when_released():
		return true
	var sq = brain1.squad
	if sq == null or not is_instance_valid(sq) or sq.cmd != Squad.Cmd.NONE:
		return true
	return _flat_dist(sq.objective, at) <= LEASH_IN








func _section_left() -> bool:
	var at: Vector3 = tube.global_position if tube != null and is_instance_valid(tube)\
	else no1.global_position
	if _section_moving(at, LEASH_OUT):
		return true
	if game != null and game.has_method("human_team") and game.human_team(team):
		return false
	var sq = brain1.squad if brain1 != null else null
	if sq == null or not is_instance_valid(sq) or sq.cmd != Squad.Cmd.NONE:
		return false
	return _flat_dist(sq.objective, at) > LEASH_OUT




func _tick_laid(delta: float) -> void :
	if tube == null or not is_instance_valid(tube):
		_finish()
		return
	_walk_in(delta)
	tube.advance(delta)
	_hold_station(delta)
	_crew_poses(Vector3.INF)
	if _threatened(delta) or _section_left():
		stand_down()
		return

	_post_topup(delta)
	if rounds <= 0 and _feeding_post() != null:
		return
	if rounds <= 0:
		_begin_packing()
		return
	_truck_topup(delta)
	_relay_t -= delta
	if _relay_t <= 0.0:
		_relay_t = RELAY_EVERY
		var p: = _threat_point()
		if p != Vector3.INF:


			var want: = atan2( - (p.x - tube.global_position.x), - (p.z - tube.global_position.z))
			if absf(wrapf(want - tube.bearing(), - PI, PI)) > RELAY_TURN:
				tube.lay_to(p)

	if standing() and owed <= 0:
		if not fire_mission(standing_at, standing_r, 0, true):
			clear_mission()
		return
	if not auto_enabled or waits():
		return
	_rest_t = maxf(_rest_t - delta, 0.0)
	if _rest_t > 0.0:
		return
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = AUTO_LOOK
	var at: = _auto_target()
	if at != Vector3.INF:
		attack_automatically(at)





func _tick_displacing(delta: float) -> void :
	_t += delta
	_follow_track()
	if owed <= 0 or target.x == INF:
		_fire_point = Vector3.INF
		_go(State.IDLE)
		return
	var d: = _flat_dist(no1.global_position, target)
	if d > MortarBomb.MIN_RANGE + 6.0 and d < MortarBomb.max_range() - 6.0:
		_fire_point = Vector3.INF
		_begin_post()
		return
	if _t > _displace_deadline or ( not no1.is_moving()
			and _flat_dist(no1.global_position, _fire_point) < 4.0):
		_fire_point = Vector3.INF
		_begin_post()


func _tick_firing(delta: float) -> void :
	if tube == null or not is_instance_valid(tube):
		_begin_packing()
		return
	tube.advance(delta)
	_hold_station(delta)
	if _threatened(delta):
		stand_down()
		return
	_sight_t = maxf(_sight_t - delta, 0.0)
	_watch_t = maxf(_watch_t - delta, 0.0)

	_follow_track()

	var look: Vector3 = target if target.x != INF else tube.muzzle_point()
	_crew_poses(look)


	if _walk_in(delta):
		return



	if no1.global_position.distance_to(tube.observer_stand()) > STATION_REACH\
	or no2.global_position.distance_to(tube.loader_stand()) > STATION_REACH:
		_begin_packing()
		return


	_post_topup(delta)
	if rounds <= 0 and owed > 0 and not no2.mortar_loading and _feeding_post() != null:
		no2.mortar_hang = false
		return
	if owed <= 0 or rounds <= 0:
		if not no2.mortar_loading:
			_end_smoke()
			if rounds <= 0:
				_begin_packing()
			else:



				_track = null
				_rest_t = auto_rest()
				_relay_t = RELAY_EVERY
				_go(State.LAID)
		return




	var wait: = _sight_t > 0.0 or _watch_t > 0.0 or not tube.laid()
	no2.mortar_hang = wait
	if no2.mortar_loading:
		return
	_gap -= delta
	if _gap > 0.0:
		return
	if no2.start_mortar_load(tube.mouth_point(), tube.bore(), _crate_point()):
		no2.mortar_hang = wait
		if not no2.posted_round.is_connected(_on_posted):
			no2.posted_round.connect(_on_posted)


















func _crew_poses(look: Vector3) -> void :



	if brain2 != null and is_instance_valid(brain2) and not brain2.suspended:
		no2.set_mortar_kneel(false)
	else:
		_pose_loader()
	_pose_no1(look)


func _pose_loader() -> void :



	no2.set_mortar_kneel(true)
	no2.aim_mortar(tube.mouth_point(), tube.bore(), _crate_point())






	no2.face(_flat(tube.mouth_point() - no2.global_position))
	no2.set_stance(0.0)


func _pose_no1(look: Vector3) -> void :




	no1.set_mortar_kneel(true)
	no1.set_stance(0.0)
	if _watch_t > 0.0 and look != Vector3.INF:
		no1.set_mortar_sight(false)
		no1.set_glassing(look + Vector3.UP * 1.2, true)
		no1.face(_aim_bearing(no1.global_position))
	else:
		no1.set_glassing(Vector3.INF, false)
		no1.set_mortar_sight(true, tube.mouth_point(), tube.bore())
		no1.face(_flat(tube.bore()))




func _threatened(delta: float) -> bool:
	_threat_look -= delta
	if _threat_look > 0.0:
		return false
	_threat_look = THREAT_LOOK
	if _close_enemy(CLOSE_OUT):
		_threat_t = 0.0
		return true
	return false


func _close_enemy(r: float) -> bool:
	if game == null or game.get("soldiers") == null:
		return false
	var at: Vector3 = tube.global_position if tube != null and is_instance_valid(tube)\
	else no1.global_position
	for s: Soldier in game.soldiers:
		if s.team == team or s.dead or s.downed or s.surrendered or s.stowed()\
		or s.below or s.concealed:
			continue
		if _flat_dist(s.global_position, at) > r:
			continue
		if _known(s):
			return true
	return false





func _threat_point() -> Vector3:
	var here: Vector3 = no1.global_position
	if game != null and game.get("soldiers") != null:
		var best: = Vector3.INF
		var best_d: = MortarBomb.max_range() * 1.5
		for s: Soldier in game.soldiers:
			if s.team == team or s.dead or s.surrendered or s.stowed() or s.below\
			or s.concealed:
				continue
			var d: = _flat_dist(s.global_position, here)
			if d >= best_d or d < 3.0:
				continue
			if _known(s):
				best_d = d
				best = s.global_position
		if best != Vector3.INF:
			return best

		if game.has_method("enemy_home") and (team == 0 or team == 1 or Game.three_sides):
			var h: Vector3 = game.enemy_home(team)
			if _flat_dist(h, here) > 5.0:
				return h
	return _fallback_aim()








func _follow_track() -> void :
	if _track == null:
		return
	if not is_instance_valid(_track) or _track.get("dead") == true\
	or _track.get("surrendered") == true:
		_track = null
		owed = 0
		return
	var at: Vector3 = _track.global_position
	if not _seen_at(at):
		return
	if _flat_dist(at, target) < 1.5:
		return
	target = Vector3(at.x, _ground_y(at), at.z)
	if tube != null and is_instance_valid(tube):
		tube.lay_to(target)





func _on_posted(_who: Soldier) -> void :
	if state != State.FIRING or tube == null or not is_instance_valid(tube):
		return
	if rounds <= 0 or target.x == INF:
		return
	var aim: = _aim_point()

	var smoking: = smoke and _smoke_i < smoke_marks.size()
	var take: = smoke_takes[_smoke_i] if smoking and _smoke_i < smoke_takes.size() else -1
	if not tube.fire(aim, smoking, take):




		owed = 0
		return
	rounds -= 1
	owed -= 1
	fired += 1
	if smoking:
		_smoke_i += 1
		MortarSmoke.rounds_out += 1
	var muzzle: = tube.muzzle_point()
	var mv: = MortarBomb.solve(muzzle, aim)
	last_shot = {"from": muzzle, "to": aim, "vel": mv, "ms": SimClock.ms(), 
		"tof": MortarBomb.time_of_flight(mv, muzzle.y - aim.y)}




	_gap = GAP




	if _first and not smoking:
		_first = false
		var from: = tube.muzzle_point()
		var tof: = MortarBomb.time_of_flight(MortarBomb.solve(from, aim), from.y - aim.y)
		_watch_t = minf(tof + 0.4, WATCH_MAX) if owed > 0 else 0.0
	else:
		_first = false
		_sight_t = SIGHT_TIME if (smoking and smoke_beat_on) else sight_time()

	if wide_on and not smoking and _err != Vector3.ZERO and _seen_at(target):
		_err *= WALK_IN_SEEN if observed(target) else WALK_IN
	round_fired.emit(target)



func round_gap() -> float:
	return GAP + sight_time()



static func sight_time() -> float:
	return SIGHT_SLOW if pace_on else SIGHT_TIME


static func auto_rest() -> float:
	return AUTO_REST_SLOW if pace_on else AUTO_REST




func observed(at: Vector3) -> bool:
	return OP_GARRISON.observed(team, at)








func _aim_point() -> Vector3:

	if smoke and _smoke_i < smoke_marks.size():
		var sa: = randf() * TAU
		var sr: = MortarSmoke.SCATTER * sqrt(randf())
		var m: Vector3 = smoke_marks[_smoke_i] + Vector3(cos(sa) * sr, 0.0, sin(sa) * sr)
		m.y = _ground_y(m)
		return m
	var a: = randf() * TAU
	var spread: = sheaf
	var centre: = target


	if wide_on and tube != null and is_instance_valid(tube):
		var rng_m: = _flat_range(target)
		var seen: = observed(target)
		if _err_for == Vector3.INF or _flat_dist(_err_for, target) > ERR_KEEP:
			var ea: = randf() * TAU
			_err = Vector3(cos(ea), 0.0, sin(ea)) * (rng_m * (ERR_K_SEEN if seen else ERR_K) * sqrt(randf()))
		_err_for = target
		centre = target + _err
		spread = sheaf + rng_m * (SCATTER_K_SEEN if seen else SCATTER_K)
	var r: float = spread * sqrt(randf())
	var at: Vector3 = centre + Vector3(cos(a) * r, 0.0, sin(a) * r)
	if wide_on and tube != null and is_instance_valid(tube):
		var from: Vector3 = tube.muzzle_point()
		var flat: = Vector2(at.x - from.x, at.z - from.z)
		var dist: = flat.length()
		var lo: = MortarBomb.MIN_RANGE + 0.5
		var hi: = MortarBomb.max_range() - 0.5
		if dist > 0.01 and (dist < lo or dist > hi):
			flat = flat / dist * clampf(dist, lo, hi)
			at = Vector3(from.x + flat.x, at.y, from.z + flat.y)
		if not TickCrew.phase:
			fall_n += 1
			fall_off += _flat_dist(at, target)
	at.y = _ground_y(at)
	return at







func _crate_point() -> Vector3:
	if tube != null and is_instance_valid(tube):
		var b: = tube.box_point()
		if b != Vector3.INF:
			return b
	var out: = _flat(tube.global_position - no2.global_position)\
	if tube != null and is_instance_valid(tube) else Vector3.FORWARD
	return no2.global_position - out * 0.42 + Vector3.UP * 0.16





func _walk_in(delta: float) -> bool:

	var awake: bool = walk_in_on and brain2 != null and is_instance_valid(brain2) and not brain2.suspended
	if _walk_in_left <= 0.0 and not awake:
		return false
	_walk_in_left = maxf(_walk_in_left - delta, 0.0)
	if no2 == null or not is_instance_valid(no2) or tube == null or not is_instance_valid(tube):
		_walk_in_left = 0.0
		return false
	if no2.global_position.distance_to(tube.loader_stand()) <= STATION_REACH:
		_walk_in_left = 0.0
		if brain2 != null:
			brain2.clear_order()
			brain2.suspended = true
		no2.halt()
		return false
	return _walk_in_left > 0.0


func _hold_station(delta: float) -> void :
	if _station == Vector3.INF or tube == null or not is_instance_valid(tube):
		return
	_walk_to(no1, tube.observer_stand(), delta)
	_walk_to(no2, tube.loader_stand(), delta)


func _walk_to(m: Soldier, at: Vector3, delta: float) -> void :


	if m.blast_helpless():
		return
	var d: = at - m.global_position
	d.y = 0.0
	if d.length() < STATION_SLACK:
		m.halt()
		return
	if d.length() > STATION_REACH:
		return

	if CrewStand.stop_short(_stand_watch, m, at, d.length()):
		m.halt()
		return











	var step: float = minf(Soldier.WALK_SPEED * delta, d.length())
	m.drive_carried(d.normalized() * Soldier.WALK_SPEED)
	m.global_position += d.normalized() * step



func _apart() -> float:
	if no2 == null or not is_instance_valid(no2):
		return 0.0
	return Vector2(no1.global_position.x - no2.global_position.x, no1.global_position.z - no2.global_position.z).length()


func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 0.0004 else Vector3.FORWARD







func _auto_target() -> Vector3:
	if game == null or game.get("soldiers") == null:
		return Vector3.INF
	var best: = Vector3.INF
	var best_n: = AUTO_MIN_CLUSTER - 1
	for s: Soldier in game.soldiers:





		if s.team == team or s.dead or s.surrendered or s.stowed() or s.below\
		or s.concealed:
			continue
		if not MortarBomb.in_range(_flat_range(s.global_position)):
			continue





		if not _known(s):
			continue


		if Surrender.holds_fire(game, team, s.global_position, SHEAF_MIN * 1.4 + MortarBomb.BLAST):
			continue
		var n: = 0
		for o: Soldier in game.soldiers:
			if o.team == team or o.dead or o.surrendered or o.stowed() or o.below or o.concealed:
				continue
			if o.global_position.distance_to(s.global_position) < MortarBomb.BLAST:
				n += 1




		var br = s.get("brain")
		if br != null and br.get("cp") != null:
			n += 1
		if n > best_n:
			best_n = n
			best = s.global_position



	var vs = game.get("vehicles") if not TankPit.old else null
	if vs != null:
		for v in vs:
			if not is_instance_valid(v) or v.dead or v.team == team or not v.hull_down():
				continue
			if not MortarBomb.in_range(_flat_range(v.global_position))\
			or not _seen_at(v.global_position)\
			or Surrender.holds_fire(game, team, v.global_position, SHEAF_MIN * 1.4 + MortarBomb.BLAST):
				continue
			if AUTO_MIN_CLUSTER + 1 > best_n:
				best_n = AUTO_MIN_CLUSTER + 1
				best = Vector3(v.global_position.x, 0.0, v.global_position.z)
	return best


















func _known(s: Soldier) -> bool:
	return _seen_at(s.global_position)




func _seen_at(at: Vector3) -> bool:
	if game == null or game.get("soldiers") == null:
		return false
	for o: Soldier in game.soldiers:

		if o.team != team or o.dead or o.downed or o.surrendered or o.stowed() or o.below:
			continue
		var r: float = o.cls.sight_range


		if o.global_position.y >= ROOF_REACH.LOW_ROOF:
			r *= ROOF_REACH.reach_k(o)
		if o.global_position.distance_to(at) <= r:
			return true
	return false




func _flat_range(to: Vector3) -> float:
	var from: Vector3 = tube.global_position if tube != null\
	and is_instance_valid(tube) else no1.global_position

	return HighGround.effective(from, to)


static func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()





func _ground_y(at: Vector3) -> float:
	var space: = no1.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(
		Vector3(at.x, 60.0, at.z), Vector3(at.x, -8.0, at.z), Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	return (hit.position as Vector3).y if not hit.is_empty() else 0.0


func _exit_tree() -> void :
	_drop_tube()
	_stand_up()
