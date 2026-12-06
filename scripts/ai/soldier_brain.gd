class_name SoldierBrain
extends Node



























const SQUAD_DRILL: = preload("res://scripts/ai/squad_drill.gd")

const ESCORT_COVER: = preload("res://scripts/ai/escort_cover.gd")

const RPG_LEAD: = preload("res://scripts/weapons/rpg_lead.gd")
const SELF_AID: = preload("res://scripts/units/self_aid.gd")

const HAND_UP: = preload("res://scripts/ai/hand_up.gd")

const HULL_WALK: = preload("res://scripts/ai/hull_walk.gd")



const TREAT_WALK: = preload("res://scripts/ai/treat_walk.gd")
const ROPE_RESCUE: = preload("res://scripts/ai/rope_rescue.gd")

const AMMO_ORDERS: = preload("res://scripts/ai/ammo_orders.gd")


const AMMO_ERRAND: = preload("res://scripts/ai/ammo_errand.gd")


const POST_AMMO: = preload("res://scripts/ai/post_ammo.gd")

const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")


const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")

const RECON_STEALTH: = preload("res://scripts/ai/recon_stealth.gd")

const HATCH_GUNNER: = preload("res://scripts/vehicles/hatch_gunner.gd")

const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")

const FAR_FIRE: = preload("res://scripts/ai/far_fire.gd")

const SNAP: = preload("res://scripts/ai/snap_shot.gd")

const LOOK_OVER: = preload("res://scripts/ai/look_over.gd")

const FIGHT: = preload("res://scripts/ai/infantry_fight.gd")


const TRENCH_GUNNER: = preload("res://scripts/ai/trench_gunner.gd")





func _trench_swing(p: CoverPoint) -> bool:
	return TRENCH_GUNNER.swings(p) and in_trench()


static var aim_head_on: = not UserArgs.args.has("--oldaimchest")

enum State{
	ADVANCE, MOVE_TO_COVER, IN_COVER, PEEK, REPOSITION, LAST_STAND, 
	MANOEUVRE, RESCUE_GO, RESCUE_DRAG, RESCUE_HEAL, DOWNED, DEAD, 
	RESUPPLY, DEPLOY_CRATE, WITHDRAW, FETCH_CRATE, SCAVENGE, SALLY, DIG, 
	DRAW_AMMO, 




	ESCORT, 



	CREW_UP, REPAIR, 



	PRONE, 


	HAND_UP, 



	ROPE, 


	HULL_WALK, 
}


enum Sally{OUT, FIRE, BACK}





const HOLD_STATES: Array[int] = [State.IN_COVER, State.PEEK, State.SALLY]


const REPOSITION_STATES: Array[int] = [
	State.ADVANCE, State.MOVE_TO_COVER, State.WITHDRAW, 
	State.MANOEUVRE, State.REPOSITION, 
]






static func mountable_cover(p: CoverPoint) -> bool:
	return p != null and p.kind != CoverPoint.Kind.HIGH\
	and p.brace_at.x < INF and p.mount_at.x < INF






const MOUNT_TRAVERSE_COS: = 0.70710678


static func mount_can_bear(p: CoverPoint, target: Vector3) -> bool:
	if not mountable_cover(p):
		return false
	var out: = - p.normal
	out.y = 0.0
	var toward: = target - p.mount_at
	toward.y = 0.0
	if out.length_squared() < 0.0001 or toward.length_squared() < 0.0001:
		return true
	return out.normalized().dot(toward.normalized())\
	>= MOUNT_TRAVERSE_COS - 0.0001











static var mount_face_on: = not UserArgs.args.has("--oldmountface")
const MOUNT_FACE_AT: = 0.3


static func mount_facing(p: CoverPoint, want: Vector3) -> Vector3:
	if not mountable_cover(p):
		return want
	var out: = - p.normal
	out.y = 0.0
	var w: = Vector3(want.x, 0.0, want.z)
	if out.length_squared() < 0.0001 or w.length_squared() < 0.0001:
		return want
	out = out.normalized()
	w = w.normalized()
	if out.dot(w) >= MOUNT_TRAVERSE_COS - 0.0001:
		return w
	var side: = Vector3.UP.cross(out).normalized()
	var s: = 1.0 if w.dot(side) >= 0.0 else -1.0

	return (out * MOUNT_TRAVERSE_COS + side * (s * MOUNT_TRAVERSE_COS)).normalized()



















enum Ammo{STOCKED, STEADY, HUSBAND, CRITICAL, DRY}

const AMMO_NAME: = ["STOCKED", "STEADY", "HUSBAND", "CRITICAL", "DRY"]



const AMMO_FLOOR: = [0.6, 0.3, 0.1, 0.0001, 0.0]











const AMMO_HYST: = 0.06



var ammo_band: int = Ammo.STOCKED





var peek_through: = Vector3.INF
var peek_post: = Vector3.INF
var peek_side: = true












static var frame_walk_on: bool = not UserArgs.args.has("--oldframe")

static var frame_run_on: bool = not UserArgs.args.has("--oldframefight")
const FRAME_IN: = 1.5
const FRAME_OUT: = 2.3
var _frame_at: = false
var _frame_post: = Vector3.INF





const RUN_FIRE: = preload("res://scripts/ai/run_fire.gd")
var run_mark: = Vector3.INF
var run_mark_t: = - INF
var run_left: = 0
var run_cd: = 0.0


var fire_team_t: = - INF


const POST_KEEP: = preload("res://scripts/ai/post_keep.gd")

const DRILL_POSTS: = preload("res://scripts/ai/drill_posts.gd")
var room_fight_t: = - INF
var room_look_t: = - INF
var stack_at: = Vector3.INF





var served: = 0.0


var lot: = 0.0


var formation_station: = false

var hull_walk = null

var formation_kneel: = false



var net_end: = Vector3.INF

var _meet_at: = Vector3.INF
var _meet_with: Soldier = null
var _meet_until: = 0.0

const PERCEPTION_HZ: = 11.0


const IDLE_PERCEPTION_HZ: = 6.0
const THINK_HZ: = 6.5



const IDLE_THINK_HZ: = 2.0


const CREW_THINK_HZ: = 2.0
const CREW_PERCEPTION_HZ: = 0.8




const MASS_PERCEPTION_HZ: = 6.0
const MASS_IDLE_PERCEPTION_HZ: = 3.0
const MASS_THINK_HZ: = 3.0
const MASS_IDLE_THINK_HZ: = 1.5
const FOV_COS: = -0.34
const CLOSE_AWARENESS: = 5.0
const MEMORY_TIME: = 9.0
const SIGHT_RANGE: = 46.0

const TREAT_REACH: = 0.46















const HEAR_RANGE: = 64.0



const HEAR_FUZZ: = 0.16
const HEAR_FUZZ_MIN: = 3.0

const HEAR_STARTLE: = 14.0


const STRIKE_NOT_SHOOTER: = 3.0


const HEARD_HOLD: = 1.2
const HEARD_SAME: = deg_to_rad(45.0)


const HEARD_KEEP: = 6.0
const HEARD_FIRM: = 0.35


const CQB_STICK: = 3.0
const CQB_KEEP_CONF: = 0.18



const LIVE_HOLD: = 0.3




const ROUTE_LETHAL: = 1.35

const BALK_TIME: = 1.6



const DEPLOY_TIME: = 1.1
const RESUPPLY_GIVE_UP: = 16.0









const BASE_RESUPPLY_RANGE: = 150.0


const BASE_GIVE_UP: = 42.0








const SWITCH_EVERY: = 1.0
const SWITCH_FRAC: = 0.7
const SWITCH_GAIN: = 12.0
const SWITCH_NEAR: = 8.0

const CRATE_WAIT: = 1.9
static var ammo_switch: = not UserArgs.args.has("--noammoswitch")

const BASE_REACH: = 7.0



const FEAR_STOOP: = 0.3



const CRATE_STRANDED: = 30.0


















const COVER_COMMIT: = 2.2



const COVER_DWELL: = 6.5





const SWITCH_MARGIN: = 2.6


























const COVER_SETTLE: = 6.0









static var settle_on: = true

















const RELAY_CONFIRM: = 1.1


























const MNV_PIN: = 0.66





const MNV_CLEAR: = 0.3





























const MNV_ARRIVE_IN: = 4.5
const MNV_ARRIVE_OUT: = 7.0



static var arrive_run_on: bool = not UserArgs.args.has("--oldarrive")

const ARRIVE_STOREY: = 1.5

const ARRIVE_BARE_S: = 4.0
var _arrive_bare_until: = -1000.0


















const MNV_PIN_MIN: = 2.5
























const WRONG_SIDE: = 0.3
const WRONG_SIDE_PENALTY: = 7.5



const THREAT_FRESH: = 4.5



const HURT_FRESH: = 6.0












const FLANK_COS: = 0.05



const FLANK_CONFIRM: = 0.55


















const DUG_BONUS: = 4.4
const DUG_PER_THREAT: = 1.3
const DUG_WALK_DISCOUNT: = 0.55

const COVER_SEARCH: = 20.0



const DUG_SEARCH: = 32.0
const DUG_PREFERENCE_RANGE: = 15.0
const BOUND_MAX: = 13.0



































static var cqb_on: = not UserArgs.args.has("--nocqb")
const CQB_FAR: = 30.0
const CQB_NEAR: = 10.0

const CQB_WALK: = 0.4
const CQB_UNDER_FIRE: = 0.24

const BUMP_R: = 18.0

const BUMP_HOLD: = 5.0


const BUMP_ARRIVE: = 16.0
const CQB_HOLD_R: = 30.0
const CQB_HOLD_WAIT: = 14.0

const COVER_MATE_R: = 18.0


const CQB_SNAP_R: = 22.0

var _bump_at: = - INF
var _mnv_was_bumped: = false




const HOLD_MULTIPLIER: = 1.9






































const PEEK_DUCK: = 0.62
const PEEK_RISE: = PEEK_DUCK - 0.14
const PEEK_MIN_UP: = 0.6
const PEEK_MIN_DOWN: = 0.45



static var trench_duck_on: = not UserArgs.args.has("--oldtrenchduck")




static var ring_duck_on: = not UserArgs.args.has("--oldringduck")





const PIN_RELEASE: = 0.14
const PIN_MIN: = 0.9









static var pin_more_on: = not UserArgs.args.has("--oldpinning")
const PIN_AT: = Vector2(0.42, 0.28)
const PIN_FIRE_BONUS: = 0.16
const PIN_CAP: = 0.86

const BLIND_NEAR_HIM: = 3.0




const BLIND_HOLD: = 0.8



const SPRAY_HOLD: = 2.4










const HIPFIRE_INTERVAL: = 0.55
const HIPFIRE_RANGE: = 34.0
















const VOLUME_CADENCE: = 0.4
const VOLUME_MEMORY: = 6.5








const ESCORT_STILL_CROUCH: = 0.72







const WITHDRAW_SUPPRESSION: = 0.72
const WITHDRAW_TIME: = 4.5
const WITHDRAW_COOLDOWN: = 9.0








const ROCKET_MIN_RANGE: = 11.0
const ROCKET_MAX_RANGE: = 420.0





const RPG_COOLDOWN_LO: = 6.0
const RPG_COOLDOWN_HI: = 11.0



















static var rpg_choosy: = not UserArgs.args.has("--oldrpgtargets")
const RPG_GROUP: = 3
const RPG_GROUP_R: = 4.5
const RPG_AUTO_LO: = 16.0
const RPG_AUTO_HI: = 26.0
const RPG_ARMOUR_LO: = 9.0
const RPG_ARMOUR_HI: = 14.0

static var rpg_held: = 0








const ARMOUR_SIGHT: = 90.0




const ARMOUR_SHOT_RANGE: = 58.0







const LONG_SHOT: = 90.0
const LONG_SHOT_STILL: = 1.2
static var long_shot_on: bool = not UserArgs.args.has("--oldrpgreach")



const ARMOUR_WANT_REAR: = 2



const ARMOUR_PATIENCE: = 15.0


const ARMOUR_POINT_BLANK: = 22.0


const ARMOUR_STANDOFF: = 27.0






























const SALLY_RINGS: = [2.0, 3.4, 4.8]



const SALLY_FEAR: = 0.34

const SALLY_REACH_TIME: = 2.6


const SALLY_BURST_MIN: = 1.2
const SALLY_BURST_MAX: = 2.5


const SALLY_COOLDOWN_LO: = 9.0
const SALLY_COOLDOWN_HI: = 21.0


const SALLY_MIN_RANGE: = 9.0




const SIDEARM_RANGE: = 24.0
const SIDEARM_INTERVAL: = 0.45








const BLIND_SUPPRESSION: = 0.26








const BLIND_STANCE: = 0.55




const TREE_BLIND_LEAN: = 0.3

static var tree_blind_on: = not UserArgs.args.has("--notreeblind")









static var corner_blind_on: = not UserArgs.args.has("--nocornerblind")
const CORNER_BLIND_STEP: = 0.25




func _tree_blind(p: CoverPoint) -> bool:
	return tree_blind_on and p != null and p.is_tree()







func _corner_blind(p: CoverPoint) -> bool:
	return corner_blind_on and p != null and p.kind == CoverPoint.Kind.HIGH\
	and not p.is_tree() and p.lean_axis.length_squared() > 0.01\
	and ( not p.upper or p.hall) and not p.window and not _is_dug(p)\
	and (p.carrier == null or BLIND_TACTICS.hull_corner(p))




func _corner_step() -> Vector3:
	return cp.position + Vector3(cp.lean_axis.x, 0.0, cp.lean_axis.z).normalized() * CORNER_BLIND_STEP



func _side_blind(p: CoverPoint) -> bool:
	return _tree_blind(p) or _corner_blind(p)





const TREE_BACK_SHIFT: = 0.2







func _tree_hold(across: float) -> void :
	var cur: = (body.global_position - cp.position).dot(cp.lean_axis)
	var d: = across - cur
	var aim_at: = across
	if absf(d) > 0.02:
		aim_at += signf(d) * Soldier.STATION_DEADBAND * 0.95
	body.keep_station(cp.position + cp.lean_axis * aim_at, Vector3.ZERO)



















const ORDER_COVER_RADIUS: = 11.0





const ORDER_SLACK: = 4.0
const ORDER_LEASH: = 1.15


const ORDER_ARRIVE: = 2.2






























const DANGER_MEMORY: = 6.0



const DANGER_SUPPRESSION: = 0.16



const DANGER_HEARD: = 4.0









const BUILD_ORDER_RADIUS: = 14.0












const BUILD_FOLLOW: = 40.0














































const TRENCH_CQB: = 22.0










const TRENCH_NADE_LO: = 2.2
const TRENCH_NADE_HI: = 5.0


















const TRENCH_NADE_MIN: = 8.0



const TRENCH_HIPFIRE: = 10.0





const TRENCH_DUCK: = 11.0











const GARRISON_MARGIN: = 6.5






const HOUSE_PAD: = 1.3







const HOUSE_ORDER_RADIUS: = 22.0






const DRAG_TRAIL_MIN: = 0.62





















const DRAG_PATH_GRACE: = 1.6




















const DRAG_BLOCK_GRACE: = 1.4


const ROPE_RUNGS: Array[float] = [1.0, 0.75, 0.5, 0.25]


















const BAY_HOLD_NEAR: = 18.0


















const SENTRY_SHARE: = 0.45



const SENTRY_STANCE: = 0.34







const SENTRY_ROTATE_LO: = 20.0
const SENTRY_ROTATE_HI: = 46.0


class Contact:
	var enemy: Soldier
	var last_pos: = Vector3.ZERO
	var last_seen: = -999.0
	var first_seen: = -999.0
	var visible: = false
	var actionable: = false
	var from_radio: = false

	func confidence(now: float) -> float:
		if visible:
			return 1.0
		return clampf(1.0 - (now - last_seen) / SoldierBrain.MEMORY_TIME, 0.0, 1.0)


var body: Soldier
var squad: Squad
var cover: CoverSystem
var map: TacticalMap
var game: Node



var _clear_query: = PhysicsRayQueryParameters3D.new()



var _hull_query: = PhysicsRayQueryParameters3D.new()
var _rocket_query: = PhysicsRayQueryParameters3D.new()
var _body_exclude: Array[RID] = []

var state: = State.ADVANCE
var contacts: = {}

static var hull_way_on: bool = not UserArgs.args.has("--oldhullchase")
var cp: CoverPoint = null
var objective: = Vector3.ZERO



var order_at: = Vector3.INF













var order_radius: = ORDER_COVER_RADIUS














var build_ordered: = false






var build_job_at: = Vector3.INF










var order_garrison: = false





















var order_house = null





















var order_direct: = false
static var direct_orders: = true





var order_posted: = false




var direct_serial: = 0


var _order_slot: CoverPoint = null











var _order_carrier = null
static var hull_order_on: = not UserArgs.args.has("--oldhullorder")


var _hull_slot: CoverPoint = null
var _hull_slot_at: = Vector3.INF
var _direct_t: = 0.0


var _direct_arrived: = false
var _direct_stalls: = 0

var _direct_best: = INF
var _direct_best_t: = 0.0






static var climb_progress: bool = not UserArgs.args.has("--oldorderclock")
var _order_best: = INF

var _no_route_at: = - INF


var _no_line_at: = - INF



static var stuck_memory_on: bool = not UserArgs.args.has("--oldstuckmemory")
const REFUSED_KEEP: = 60.0
const REFUSED_R: = 1.6
var _refused_spots: Array = []


func _refuse_spot(p: Vector3) -> void :
	if not stuck_memory_on or p == Vector3.INF:
		return
	var until: float = _now() + REFUSED_KEEP
	for e in _refused_spots:
		if (e[0] as Vector3).distance_to(p) < REFUSED_R:
			e[1] = until
			return
	_refused_spots.append([p, until])
	if _refused_spots.size() > 8:
		_refused_spots.pop_front()



func _refused(p: Vector3) -> bool:
	if _refused_spots.is_empty():
		return false
	var now: = _now()
	for i in range(_refused_spots.size() - 1, -1, -1):
		var e: Array = _refused_spots[i]
		if float(e[1]) < now:
			_refused_spots.remove_at(i)
		elif (e[0] as Vector3).distance_to(p) < REFUSED_R:
			return true
	return false
const DIRECT_ORDER_MAX: = 40.0
const DIRECT_STALLS: = 5





































static var order_fights: = not UserArgs.args.has("--oldmoveorder")


const ORDER_FALLBACK_COS: = 0.0



const ORDER_BACK_MARGIN: = 2.0


const ORDER_FIGHT_HOLD: = 2.5

const ORDER_BOUND_REACH: = 14.0

const ORDER_BOUND_BACK: = 3.0


const ORDER_BOUND_DWELL: = Vector2(2.4, 4.2)

const ORDER_BOUND_ASK: = 0.6




const ORDER_PUSH_GRACE: = 1.0
const ORDER_PIN_MAX: = 5.0
const ORDER_PUSH: = 3.0

var _bound_cp: CoverPoint = null

var _order_back: = false
var _fight_seen: = - INF
var _bound_ask_t: = - INF


var _slot_since: = - INF
var _push_until: = - INF


static var order_bounds: = 0
static var order_pushes: = 0
static var order_bound_asks: = 0
static var order_bound_usec: = 0
































static var order_stops: = not UserArgs.args.has("--oldattackmove")

const ORDER_STOP_REACH: = 20.0

const ORDER_STOP_BACK: = 8.0

const ORDER_STOP_HOLD: = 5.0

const ORDER_STOP_MAX: = 30.0

const ORDER_STOP_RESET: = 10.0


const ORDER_STOP_NEAR: = 40.0


const ORDER_SLOT_RUN: = 14.0

var _order_stop: = false


var _stop_t: = 0.0
var _stop_calm_t: = 0.0
var _stop_spent: = false
var _stop_live: = false

static var order_stop_n: = 0
static var order_stop_spent: = 0




























static var orders_on: = not UserArgs.args.has("--oldorders")

static var gun_walk_hold: = not UserArgs.args.has("--oldgunwalk")











static var move_rush_on: = not UserArgs.args.has("--oldmovefire")
enum OrderKind{MOVE, ATTACK, SECURE, DIRECT}




const DIRECT: = preload("res://scripts/ai/direct_control.gd")
var direct_on: = false

var direct_until: = 0

var direct_job = null

var direct_no_shot: = 0.0

var direct_off_t: = 0.0

var direct_op = null

const DIRECT_STANCE: = preload("res://scripts/ai/direct_stance.gd")
var fof_at: = Vector3.INF
var fof_r: = 0.0

var _own_word: = false


var order_kind: int = OrderKind.MOVE


var field_order = null


var order_goal: = Vector3.INF


var secure_at: = Vector3.INF
var secure_r: = 0.0

var secure_hold: = false


const SECURE_RIM: = 2.5





var waypoints: Array = []
var _wp_popping: = false
const WAYPOINTS_MAX: = 8

const SECURE_FETCH: = 6.0


















































enum Stance{ATTACK_MOVE, DEFEND, AMBUSH}
var stance: int = Stance.ATTACK_MOVE



var stance_until: = 0
static var stances_on: = not UserArgs.args.has("--nostances")




const DEFEND_RADIUS: = 7.0




const DEFEND_RESCUE: = 15.0




const DEFEND_RETURN: = 3.0


const DEFEND_FLANK_WAIT: = 3.0


static var ambush_on: = not UserArgs.args.has("--noambush")




const AMBUSH_SETTLE: = 4.0




const AMBUSH_SPOT: = 15.0






const AMBUSH_SPRING: = 22.0


const AMBUSH_SUPPRESSED: = 0.45

var _quiet_since: = 0.0


var _hide_tried: = -1000000000.0

const TREE_HIDE_REACH: = 7.0

var _sprung: = false

var _post_stalls: = 0






















var attack_man: Soldier = null
var attack_hull: Vehicle = null




var attack_house = null







var attack_wall = null



var _wall_issuing: = false
var _wall_approach_t: = 0.0

var word_hull = null
var word_walk_at: = 0.0
var word_spot: = 0





const WALL_SHOT_MIN: = 13.0
const WALL_SHOT_MAX: = 36.0
const WALL_STAND: = 22.0




const STRUCT_SHOT_MIN: = 4.0
const STRUCT_SHOT_MAX: = 55.0




const STRUCT_RAY_ON: = 16.0



static var struct_rounds: = {}
const STRUCT_STAND: = 18.0
const STRUCT_RIFLE_DAMAGE: = 0.9


const STRUCT_LOOK: = 3.0
const STRUCT_OBJECTIVE_NEAR: = 30.0














static var struct_take_on: bool = not UserArgs.args.has("--oldstructauto")
const STRUCT_OBJECTIVE_FAR: = 48.0
var _struct_look_t: = 0.0

var _struct_auto: = false


const WALL_REAPPROACH: = 4.0





var _attack_at: = -999.0
var _attack_seen: = -999.0






const ATTACK_WEIGHT: = 40.0


const CLOSE_PICK: = 12.0

const ATTACK_LAPSE: = 26.0


var reaction: = 0.3
var aggression: = 0.6
var discipline: = 0.6
var patience: = 1.0










static var nerve_on: = not UserArgs.args.has("--oldnerve")
const NERVE_FLOOR: = 0.55


var mind_rate: = 1.0




var ears: = 1.0


const EARS_GUESS: = 2.6
var fire_reach: = 1.0



var roof_k: = 1.0


const LONG_SHOT_ROUNDS: = 3
const LONG_SHOT_GAP: = Vector2(0.7, 1.2)




const CRAWL_RANGE: = 7.0
const CRAWL_MIN: = 1.7
var _crawl_cd: = 0.0




const UPSTAIRS_Y: = 1.6





const UPPER_TRIP: = 6.0


const STOREY_BAND: = 1.4


var _was_upstairs: = false

var _route_left: = 2147483647


var _perc_t: = 0.0
var _perc_cursor: = 0
var _radio_cursor: = 0



var _perc_candidates: Array = []
var _perc_order: Array[Soldier] = []
var _perc_queued: = {}
var _think_t: = 0.0

var _elbow_at: = 0






















var think_dt: float = 1.0 / THINK_HZ
const THINK_DT_MIN: = 0.02
const THINK_DT_MAX: = 1.2
var _last_think_at: = -1.0
var _peek_cd: = 0.0
var _burst_left: = 0
var _burst_pause: = 0.0

var _aim_wait: = 0.0
var _exposed_t: = 0.0
var _no_target_t: = 0.0
var _state_t: = 0.0
var _repath_t: = 0.0


var _path_pending_dest: = Vector3.INF
var _path_pending_speed: = Soldier.WALK_SPEED


var route_deferred_t: = - INF




const MASS_PATH_REUSE_SEC: = 2.2


var _path_fail_streak: = 0
const PATH_FAIL_EXACT_AT: = 2
var _wedge_t: = 0.0
var _wedge_pos: = Vector3.ZERO
var _wedge_tries: = 0



var spot: = SpotGuard.new()



var _force_repath: = false



var _urgent_path: = false
const MASS_PATH_SAME_GOAL_SQ: = 0.8 * 0.8
var _path_goal: = Vector3.INF
var _path_issued_at: = - INF


static var route_why_on: = false
var route_ask: = ""
var route_ask_to: = Vector3.INF
var _last_hurt_at: = -999.0
var _hurt_from: = Vector3.ZERO



var far_dir: = Vector3.ZERO
var far_at: = -1000000000.0

var far_try: = -1000000000.0
var _advance_hold: = 0.0
var _cover_cd: = 0.0
var _dest_dist: = 1000000000.0
var _stuck_t: = 0.0
var _drag_dest: = Vector3.ZERO

var _drag_from: = Vector3.INF

static var drag_astray: = 0

var _drag_since: = 0.0

var _drag_block_t: = 0.0




var _escort_side: = 0
var _heal_t: = 0.0
var _heal_station: = Vector3.INF
var _nade_cd: = 0.0
var _balk_t: = 0.0


var _invalid_t: = 0.0



var _peek_invalid_t: = 0.0

var _flank_t: = 0.0

var _wrong_t: = 0.0
var _wrong_sample_t: = 0.0









var cqb_at: = Vector3.INF

var _cqb_id: = 0

var _live_at: = -999.0



var cqb_ticks: = 0
var cqb_nades: = 0

var _sentry: = false
var _sentry_t: = 0.0



var _pinned: = false
var _pinned_t: = 0.0


var _blind_hold: = 0.0




var other_wall: = OtherWall.new()



func fight_slot() -> CoverPoint:
	return other_wall.fight_slot(cp)




func _fight_mark() -> Vector3:
	if has_target():
		return _target_pos
	if trench_fight():
		return cqb_at
	return Vector3.INF





func fight_crest() -> Vector3:
	var p: = fight_slot()
	if p == null or other_wall.crossing(body):
		return Vector3.INF
	return OtherWall.crest_toward(p.brace_at, body.global_position, _fight_mark())



func _other_wall_think() -> void :
	other_wall.think(game, cp, _fight_mark(), state == State.PEEK, _now())








var peek_entries: = 0










var peek_gap_min: = 999.0
var _last_peek_at: = -999.0



































var cover_holds: = 0
var cover_hold_total: = 0.0
var cover_hold_min: = 999.0










var cover_holds_brief: = 0




const BRIEF_HOLD: = 3.0






var _hold_t: = -1.0


var _relay_t: = 0.0







var _mnv_pinned: = false



var _mnv_was_pinned: = false


var _mnv_arrived: = false











var move_why: = {}
var _why: = "?"


var prone_ai: ProneTactics = null


var _unwedged: = false
var _withdraw_cd: = 0.0
var _hipfire_cd: = 0.0

var _snap_until: = 0.0
var _snap_next: = - INF
var _snap_rounds: = 0
var _snap_burst: = 0

var _relook_t: = 0.0
var _rpg_cd: = 0.0


var _armour: Vehicle = null
var _armour_hunt: = 0.0


var _armour_flush: = 0.0




var _sally_at: = Vector3.INF
var _sally_home: = Vector3.INF
var _sally_phase: = Sally.OUT
var _sally_rocket: = false
var _sally_t: = 0.0
var _sally_cd: = 0.0
var _sidearm_cd: = 0.0
var _crate_target: AmmoCrate = null



var _base_target = null
var _crate_t: = 0.0
var _deploy_cd: = 0.0



var _kneel_at: = Vector3.INF
var _slot_box: AmmoCrate = null



var _kneel_try: = -1.0

var _kneel_best: = INF
var _kneel_prog: = -1.0


var _box_wait_t: = 0.0


const KNEEL_STUCK: = 2.0
const KNEEL_NEAR: = 1.3
var _switch_t: = 0.0

var ammo_switches: = 0






var gun_run: MgNest = null




var gun_walk: Node = null





var ammo_refused: = {}
var ammo_refusals: = 0
var top_up_t: = 0.0
var ammo_top_ups: = 0




var ammo_post = null







var dig_cell: = Vector2i(-9999, -9999)
const NO_CELL: = Vector2i(-9999, -9999)



const DIG_ARRIVE: = 1.25


const DIG_REACH: = 1.15


const DIG_GIVE_UP: = 22.0



const DIG_STUCK_FOR: = 2.5




const DIG_REFUSE_FOR: = 40.0


var _heard_dir: = Vector3.ZERO
var _heard_at: = -999.0

var _target: Soldier = null
var _target_pos: = Vector3.ZERO
var _target_conf: = 0.0













var suspended: = false





var net_stub: = false







var air_threat: Node = null











var air_seen_left: = 0.0
var air_heard_left: = 0.0
var _air_cd: = 0.0
var _air_burst: = 0




var _air_hull = null
var _aa_cd: = 0.0
var _aa_burst: = 0
var aa_rounds: = 0


var ugv_target = null
var ugv_look: = 0.0
var ugv_cd: = 0.0
var ugv_burst: = 0
var ugv_burst_t: = 0.0
const UGV_FIRE: = preload("res://scripts/ai/ugv_fire.gd")


var _air_snap: = 0.0
var _air_snapping: = false
var _air_snapped: = false



const AIR_MEMORY: = 1.2


const AIR_INTERVAL: = 1.5


const AIR_BURST: = 5


const AIR_SPREAD: = 6.5





const AIR_INTERVAL_NOW: = 0.8


const AIR_GUARD: = 9.0


const AIR_SPREAD_NOW: = 3.4


const AIR_LEAD: = 0.1

const AIR_HEARD: = 5.0




















const AA_RANGE: = 96.0
const AA_REACH: = 104.0



const AA_INTERVAL: = 1.1
const AA_BURST: = Vector2i(10, 18)
const AA_WILD: = 1.15

const AA_GROUND_FIRST: = 28.0


func init(b: Soldier, sq: Squad, cv: CoverSystem, mp: TacticalMap, g: Node) -> void :
	body = b
	squad = sq
	cover = cv
	map = mp
	game = g
	body.brain = self
	if not body.cover_entry_finished.is_connected(_on_cover_entry_finished):
		body.cover_entry_finished.connect(_on_cover_entry_finished)
	_body_exclude.clear()
	_body_exclude.append(body.get_rid())
	_wall = TunnelNet.wall
	var f: = Game.faction_of(body.team)
	_blind_bias = Faction.blind_bias(f)
	_hipfire_gap = Faction.hipfire_gap(f)

	reaction = randf_range(0.2, 0.48)
	aggression = randf_range(NERVE_FLOOR if nerve_on else 0.32, 1.0)
	discipline = randf_range(NERVE_FLOOR if nerve_on else 0.35, 1.0)
	patience = randf_range(0.75, 1.35)



	lot = float(absi(hash([get_instance_id(), b.name])) % 100000) / 100000.0

	_perc_t = randf() * 0.1
	_think_t = randf() * 0.15
	_perc_cursor = randi()



	_hunt_side = randf() < 0.5
	objective = squad.objective




func has_order() -> bool:
	return order_at != Vector3.INF




func defending() -> bool:
	return (stances_on and posts(stance) and order_at != Vector3.INF) or securing()






func securing() -> bool:
	return orders_on and secure_at != Vector3.INF and secure_hold




func in_secure(p: Vector3, rim: = SECURE_RIM) -> bool:
	if secure_at == Vector3.INF:
		return true
	return Vector2(p.x - secure_at.x, p.z - secure_at.z).length() <= secure_r + rim





func _holds_reach(p: Vector3, reach: float) -> bool:
	if securing():
		return in_secure(p, SECURE_FETCH)
	return order_at.distance_to(p) <= reach





static func posts(st: int) -> bool:
	return st == Stance.DEFEND or st == Stance.AMBUSH



func ambushing() -> bool:
	return ambush_on and stance == Stance.AMBUSH and defending()



func _waiting() -> bool:
	return not _sprung and ambushing()




func ambush_sprung() -> bool:
	return _sprung and ambushing()




static func stance_allowed(st: int, team: int) -> bool:
	if st != Stance.AMBUSH:
		return st >= 0 and st < Stance.size()
	return ambush_on and Faction.ambushes(Game.faction_of(team))













func _ambush_tick() -> void :

	if body.recon_team != null and RECON_STEALTH.tick(self):
		return
	if not ambushing():
		_sprung = false

		if _net_hide_tick():
			return
		if body.concealed:
			body.concealed = false
		body.gave_away = false
		return
	var now: = _now()


	if body.gave_away:
		body.gave_away = false
		_quiet_since = now
		_spring()

	if body.suppression > AMBUSH_SUPPRESSED:
		_spring()
	var quiet: = body.suppression <= AMBUSH_SUPPRESSED and now - body.seen_t > 1.0\
	and not (_sprung and _sees_anyone()) and _in_hide()
	if not quiet:
		_quiet_since = now
		body.concealed = false
		return
	if not body.concealed and now - _quiet_since >= AMBUSH_SETTLE:
		body.concealed = true
		_sprung = false














static var net_hide_on: = not UserArgs.args.has("--nonethide")


const NET_SETTLE: = 3.0


var _net_quiet: = 0.0
var _net_was: = false





func _net_hide_tick() -> bool:
	if not net_hide_on or below or game == null or body.on_hull or body.carrier != null:
		_net_was = false
		return false
	var tr = game.get("trench")
	if tr == null or tr.netting.is_empty()\
	or tr.under_net(body.global_position) == TrenchNet.NONE:
		_net_was = false
		return false
	var now: = _now()
	if not _net_was:
		_net_was = true
		_net_quiet = now
	if body.gave_away:
		body.gave_away = false
		_net_quiet = now
	if body.suppression > AMBUSH_SUPPRESSED or now - body.seen_t <= 1.0:
		_net_quiet = now
		body.concealed = false
		return true
	if not body.concealed and now - _net_quiet >= NET_SETTLE:
		body.concealed = true
	return true




func _spring() -> void :
	if _sprung:
		return
	_sprung = true
	if squad == null:
		return

	if TickCrew.phase:
		TickCrew.note(_spring_rest)
		return
	_spring_rest()


func _spring_rest() -> void :
	if squad == null:
		return
	for m in squad.members:
		if m != self and is_instance_valid(m) and not m._sprung and m.ambushing():
			m._sprung = true



func _sees_anyone() -> bool:
	for id in contacts:
		var c: Contact = contacts[id]
		if c.visible and c.enemy != null and is_instance_valid(c.enemy)\
		and not c.enemy.dead and not c.enemy.downed:
			return true
	return false









func _in_hide() -> bool:
	if below or body.is_moving() or body.carrier != null or body.on_hull\
	or body.stowed():
		return false
	var at: = body.global_position
	if cp != null and state in HOLD_STATES\
	and Vector2(at.x - cp.position.x, at.z - cp.position.z).length_squared() < 1.0:
		return true
	if game == null:
		return false
	var tr = game.get("trench")
	if tr != null and at.y < -0.5 and tr.contains_point(at):
		return true
	var ar = game.get("arena")
	if ar == null or ar.growth == null:
		return false
	for t in ar.growth.trees_near(at, TREE_HIDE_REACH):
		if float(t.d) < float(t.crown) and hides(t.id):
			return true
	return false





static func hides(id: StringName) -> bool:
	return TreeBlast.GROUP.get(id, &"broad") != &"dead"




func _plain_order() -> bool:
	return order_at != Vector3.INF and not order_garrison and order_house == null\
	and not build_ordered and (is_equal_approx(order_radius, ORDER_COVER_RADIUS)
		or is_equal_approx(order_radius, DEFEND_RADIUS))







func set_stance(s: int) -> void :
	if net_stub:
		return
	s = clampi(s, 0, Stance.size() - 1)



	if body != null and not stance_allowed(s, body.team):
		s = Stance.DEFEND

	if s != Stance.AMBUSH:
		_sprung = false
		if body != null:
			body.concealed = false
	stance = s
	if not stances_on or body == null or body.dead or body.downed:
		return
	if posts(stance):
		if not has_order():




			if cp != null and state == State.MOVE_TO_COVER:
				hold_here()
				order_at = cp.position
				objective = order_at
			else:
				if body.is_moving() and (state == State.ADVANCE
						or state == State.MOVE_TO_COVER or state == State.MANOEUVRE):
					body.halt()
				hold_here()
		elif _plain_order():
			order_radius = DEFEND_RADIUS
	elif _plain_order():
		order_radius = ORDER_COVER_RADIUS















func take_order(at: Vector3, slot: CoverPoint = null, 
		radius: = ORDER_COVER_RADIUS, direct: = false, kind: = -1) -> void :
	if net_stub:
		return

	if direct_on and kind != OrderKind.DIRECT and DIRECT.hand <= 0 and not _wp_popping and not _wall_issuing:
		return





	if kind < 0:
		kind = OrderKind.MOVE
		if field_order != null and is_instance_valid(field_order):
			kind = field_order.man_kind()
	order_kind = kind


	if direct and not _wp_popping:
		waypoints.clear()





	if _hull_target != null and not direct\
	and (state == State.REPAIR or state == State.CREW_UP):
		return






	if not direct and gun_walk_hold and gun_walk != null and is_instance_valid(gun_walk)\
	and gun_walk.get("walker") == body and game != null\
	and game.has_method("human_team") and not game.human_team(body.team):
		var gst: Vector3 = gun_walk.call("station")
		if Vector2(at.x - gst.x, at.z - gst.z).length() > 0.5:
			return


	gun_run = null

	ammo_post = null


	if direct:
		ammo_refused.clear()




	if not _wall_issuing:
		attack_wall = null
	order_at = Vector3(at.x, at.y, at.z)
	order_radius = maxf(radius, 1.0)


	if stances_on and posts(stance)\
	and is_equal_approx(radius, ORDER_COVER_RADIUS):
		order_radius = DEFEND_RADIUS


	order_direct = direct and direct_orders
	order_posted = direct
	_order_slot = slot if order_direct else null



	_order_carrier = slot.carrier if slot != null and not HULL_WALK.on else null
	_direct_t = 0.0
	_direct_stalls = 0
	_direct_arrived = false
	_direct_best = INF
	_direct_best_t = _now()
	_order_best = INF
	if order_direct:
		direct_serial += 1
	_bound_cp = null
	_fight_seen = - INF
	_slot_since = _now()
	_push_until = - INF
	_order_back = order_direct and order_fights and _sent_back()





	_order_stop = order_direct and order_stops and order_fights and body != null\
	and (order_kind == OrderKind.ATTACK if orders_on
		else stance == Stance.ATTACK_MOVE and not in_danger())
	_stop_t = 0.0
	_stop_calm_t = 0.0
	_stop_spent = false
	_stop_live = false



	if order_direct and order_fights and body != null and body.drone_op != null\
	and is_instance_valid(body.drone_op) and body.drone_op.busy():
		body.drone_op.stand_down()


	if order_direct:
		_force_repath = true
	objective = order_at




	build_ordered = false
	build_job_at = Vector3.INF

	_hull_target = null





	order_garrison = game != null and game.trench != null\
	and game.trench.contains_point(order_at)\
	and not (game.get("tunnels") != null and game.tunnels.below(order_at))



	order_house = null



	squad.end_rescue(squad.my_casualty(self))
	squad.release_move(self)

	if state == State.DOWNED or state == State.DEAD:
		return




	if state == State.DIG:
		stop_digging()

	_balk_t = 0.0
	_advance_hold = 0.0
	_invalid_t = 0.0
	_cover_cd = 0.0

	if slot != null:
		_take(slot)
		_path_to(cp.position, Soldier.RUN_SPEED)
		_cover_cd = COVER_COMMIT
		_goto(State.MOVE_TO_COVER)
	else:



		if cp != null:
			cp.reserved_by = null
			cp.last_released_at = _now()
			cp = null
		_path_to(order_at, Soldier.RUN_SPEED)
		_goto(State.ADVANCE)




	if direct and body.mortar_team != null and is_instance_valid(body.mortar_team)\
	and body.mortar_team.has_method("heard_order"):
		body.mortar_team.heard_order(self)

	if direct and body.atgm_team != null and is_instance_valid(body.atgm_team)\
	and body.atgm_team.has_method("heard_order"):
		body.atgm_team.heard_order(self)



















func order_build_at(at: Vector3, radius: = BUILD_ORDER_RADIUS) -> void :
	take_order(at, null, radius)
	build_ordered = true
	build_job_at = order_at
	_dig_refused.clear()














func follow_build(at: Vector3, radius: = BUILD_ORDER_RADIUS) -> void :
	if net_stub or not build_ordered:
		return
	order_at = Vector3(at.x, at.y, at.z)
	order_radius = maxf(radius, 1.0)
	objective = order_at
	order_garrison = game != null and game.trench != null\
	and game.trench.contains_point(order_at)\
	and not (game.get("tunnels") != null and game.tunnels.below(order_at))













func flee_from(threat_at: Vector3) -> void :
	if body.dead or body.downed or suspended:
		return


	if prone_ai != null and body.is_prone() and prone_ai.crawl_away(threat_at):
		if threat_at != Vector3.INF:
			_hurt_from = threat_at
			_last_hurt_at = _now()
		return
	if threat_at != Vector3.INF:
		_hurt_from = threat_at
		_last_hurt_at = _now()
	_cover_cd = 0.0
	_advance_hold = 0.0
	_balk_t = 0.0
	if not _choose_cover(has_target(), false, true):


		_goto(State.ADVANCE)
		if threat_at != Vector3.INF:
			var away: = body.global_position - threat_at
			away.y = 0.0
			if away.length_squared() > 0.01:
				_path_to(body.global_position + away.normalized() * 12.0, 
					Soldier.RUN_SPEED)



















func evacuate(centre: Vector3, clear_r: float) -> void :
	if net_stub or body.dead or body.downed or suspended:
		return
	cover.release_all_for(body)
	cp = null


	_cover_cd = maxf(_cover_cd, 4.0)
	_advance_hold = 0.0
	_balk_t = 0.0
	order_garrison = false






	order_house = null
	var away: = body.global_position - centre
	away.y = 0.0
	if away.length_squared() < 0.01:


		away = Vector3(cos(float(body.get_instance_id() % 360)), 0.0, 
			sin(float(body.get_instance_id() % 360)))
	_goto(State.ADVANCE)
	_path_to(centre + away.normalized() * clear_r, Soldier.RUN_SPEED)















func hold_building(b, at: Vector3, slot: CoverPoint = null, direct: = false, radius: = HOUSE_ORDER_RADIUS) -> void :
	take_order(at, slot, radius, direct, OrderKind.DIRECT if direct_on else -1)
	order_house = b















static var fire_first_on: bool = not UserArgs.args.has("--nofirefirst")
const FIRE_FIRST_HOLD: = 7.0
const FIRE_FIRST_R: = 45.0




const FIRE_FIRST_PRONE_FROM: = 22.0
const FIRE_FIRST_PRONE_AFTER: = 2.5
const FIRE_FIRST_SUPPRESSED: = 0.55
var _fire_first_until: = - INF
var _fire_first_hp: = 0.0
var _fire_first_t: = 0.0

static var fire_first_n: = 0
static var fire_first_ends: = {}



func fire_first_at(at: Vector3) -> void :
	if not fire_first_on or body == null or body.dead or body.downed or body.below:
		return
	if body.global_position.distance_to(at) > FIRE_FIRST_R:
		return
	_fire_first_until = _now() + FIRE_FIRST_HOLD
	_fire_first_t = _now()
	_fire_first_hp = body.hp
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.fire_first_n"):
		fire_first_n += 1


func _fire_first_live() -> bool:
	return _fire_first_until > _now()


func _fire_first_end(why: String) -> void :
	_fire_first_until = - INF
	TickCrew.count(fire_first_ends, why)



func _fire_first() -> bool:
	if not _fire_first_live():
		return false
	if body.hp < _fire_first_hp - 0.5:
		_fire_first_end("hit")
		return false
	if _pinned or body.suppression > FIRE_FIRST_SUPPRESSED:
		_fire_first_end("suppressed")
		return false
	if not target_visible():
		_fire_first_end("lost sight")
		return false
	if body.is_moving():
		body.halt()



	if not body.is_prone() and prone_ai != null and _now() - _fire_first_t > FIRE_FIRST_PRONE_AFTER\
	and body.global_position.distance_to(_target_pos) > FIRE_FIRST_PRONE_FROM\
	and prone_ai.stop_here():
		_fire_first_end("prone")
		return true
	_advance_hold = 0.3
	return true




func _act_fire_first(delta: float) -> void :
	body.set_lean(Vector3.ZERO, 0.0)
	body.set_stance(FORMATION_KNEEL)
	var aim_at: Vector3 = _target.chest_position()
	body.face(_flat_dir(body.global_position, _target_pos))
	var al: = _aim_live(aim_at)
	aim_at = al[0]
	var live: bool = al[1]
	if live:
		body.aim(aim_at, delta, true)
	else:
		body.aim(aim_at, delta)
	if body.needs_reload() and not body.reloading:
		body.start_reload()
	if not body.can_fire() or not live or not target_visible():
		return
	_burst_pause -= delta
	if _burst_pause > 0.0:
		return
	if _burst_left <= 0:
		_burst_left = FIGHT.pair(self, _afford_burst(int(randf_range(3, 6))))
		if _burst_left <= 0:
			_burst_pause = 0.6
			return

	if FIGHT.aim_held(self, delta):
		return
	body.fire_at(aim_at)
	_burst_left -= 1
	if _burst_left <= 0:
		_burst_pause = FIGHT.pair_gap(self, randf_range(0.25, 0.6) * (1.5 - discipline))


















func attack(who) -> bool:
	if net_stub or who == null or not is_instance_valid(who):
		return false

	if direct_job != null and direct_job.kind == DIRECT.Kind.SUPPRESS:
		DIRECT.end_job(self)




	if (who is Vehicle or who is Soldier) and body != null\
	and body.drone_op != null and is_instance_valid(body.drone_op)\
	and body.drone_op.attack_target(who):
		clear_attack()
		return true
	if who is WallNet.Target or who is StructureDamage.Target:








		if not who.standing() or body == null:
			return false
		if who is WallNet.Target and not body.has_rocket():
			return false
		if who is StructureDamage.Target and who.team() == body.team:
			return false
		clear_attack()
		attack_wall = who
		_attack_at = _now()
		_attack_seen = _attack_at
		_approach_wall()
		return true
	var hull: Vehicle = null
	var man: Soldier = null
	var house = null
	if who is Vehicle:
		if who.dead or who.team == body.team:
			return false
		hull = who
	elif who is Soldier:
		if who.dead or who.team == body.team:
			return false
		man = who
	else:


		if who.fallen:
			return false
		house = who
	clear_attack()
	attack_hull = hull
	attack_house = house
	if man != null:
		_adopt_target(man)

		if _clear(body.get_world_3d().direct_space_state, body.eye_position(), man.chest_position()):
			fire_first_at(man.global_position)


		if direct_on and body != null and not _clear(body.get_world_3d().direct_space_state, 
				body.eye_position(), man.chest_position()):
			_no_line_at = _now()
	_attack_at = _now()
	_attack_seen = _attack_at
	return true





func _adopt_target(who: Soldier) -> void :
	attack_man = who
	var now: = _now()
	var id: = who.get_instance_id()
	var c: Contact = contacts.get(id)
	if c == null:
		c = Contact.new()
		c.enemy = who
		c.first_seen = now
		contacts[id] = c
	if not c.visible:
		c.last_pos = who.global_position
		c.last_seen = now
		c.from_radio = true




	c.actionable = true






func note_contact(who: Soldier) -> void :
	var now: = _now()
	var id: = who.get_instance_id()
	var c: Contact = contacts.get(id)
	if c == null:
		c = Contact.new()
		c.enemy = who
		c.first_seen = now - 1.0
		contacts[id] = c
	c.last_pos = who.global_position
	c.last_seen = now
	c.visible = true
	c.actionable = true


func clear_attack() -> void :
	attack_man = null
	attack_hull = null
	attack_house = null
	attack_wall = null
	_struct_auto = false


func attacking() -> bool:
	return attack_man != null or attack_hull != null or attack_house != null\
	or attack_wall != null









func _tick_attack() -> void :
	if not attacking():
		return
	var now: = _now()

	if attack_wall != null:


		if not attack_wall.standing() or body == null\
		or (attack_wall is WallNet.Target and not body.has_rocket()):
			clear_attack()


		elif _struct_auto and has_target():
			clear_attack()


		elif _struct_auto and struct_take_on and _struct_section_gone():
			clear_order(true)
		return

	if attack_hull != null:
		if not is_instance_valid(attack_hull) or attack_hull.dead or attack_hull.team == body.team:
			clear_attack()
			return


		if _sees_hull(HullWord.eye(self), attack_hull):
			_attack_seen = now
		HullWord.walk_in(self, now)
	else:
		if attack_house != null and attack_house.fallen:
			clear_attack()
			return
		if attack_man != null and ( not is_instance_valid(attack_man)
				or attack_man.dead or attack_man.downed or attack_man.surrendered
				or attack_man.team == body.team):
			attack_man = null
		if attack_man == null and attack_house != null:
			var next: = _enemy_in_house(attack_house)
			if next != null:
				_adopt_target(next)
				_attack_seen = now
		if attack_man == null and attack_house == null:
			clear_attack()
			return
		if attack_man != null:
			var c: Contact = contacts.get(attack_man.get_instance_id())
			if c != null and c.visible:
				_attack_seen = now




	if now - maxf(_attack_at, _attack_seen) > ATTACK_LAPSE:
		clear_attack()










func _enemy_in_house(b) -> Soldier:
	if game == null or b == null:
		return null
	var best: Soldier = null
	var best_d: = INF
	var here: = body.global_position
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.downed or s.team == body.team:
			continue
		if not b.contains(s.global_position):
			continue
		var d: = here.distance_squared_to(s.global_position)
		if d < best_d:
			best_d = d
			best = s
	return best
























func clear_order(to_leader: = false) -> void :
	if net_stub:
		return
	if direct_on and DIRECT.hand <= 0:
		return
	clear_attack()
	waypoints.clear()
	var hold: = not to_leader and _holds_when_released()
	if not has_order():
		if hold:
			hold_here()
		return
	order_at = Vector3.INF
	order_radius = ORDER_COVER_RADIUS
	order_garrison = false
	order_house = null
	build_ordered = false
	build_job_at = Vector3.INF
	order_direct = false
	order_posted = false
	_order_slot = null
	_order_carrier = null
	objective = squad.objective
	if hold:
		hold_here()







func _holds_when_released() -> bool:
	if game == null or body == null or body.dead:
		return false
	if squad == null or not is_instance_valid(squad) or squad.medical\
	or squad.cmd != Squad.Cmd.NONE:
		return false
	if game.get("supply") == null:



		return VehicleCrew.stays(game, body.team) and body.cls != null\
		and body.cls.kind == SoldierClass.Kind.CREW
	return game.human_team(body.team)








func hold_here() -> void :
	if net_stub or body == null:
		return
	if direct_on and DIRECT.hand <= 0 and not _own_word:
		return
	var at: Vector3 = body.global_position
	order_at = Vector3(at.x, at.y, at.z)

	order_radius = DEFEND_RADIUS if stances_on and posts(stance)\
	else ORDER_COVER_RADIUS
	if direct_on:
		order_radius = DIRECT.HOLD_R
	order_direct = false
	_order_slot = null
	_order_carrier = null
	objective = order_at
	order_garrison = game != null and game.trench != null\
	and game.trench.contains_point(order_at)\
	and not (game.get("tunnels") != null and game.tunnels.below(order_at))



func _obeying() -> bool:
	return order_direct and order_at != Vector3.INF





func push_order() -> void :
	_order_stop = false




func _order_stopping() -> bool:
	return _order_stop and not _stop_spent and _order_fight()



func _tick_direct() -> void :
	if not has_order():
		_drop_direct(false)
		return





	if body.traversing_ladder() or body.throwing or (body.stairs != null and StairWalk.on):
		return



	if order_kind == OrderKind.DIRECT:
		if body.is_moving():
			_direct_stalls = 0
		var dd: = body.global_position.distance_to(order_at)
		if dd <= DIRECT.ARRIVE:
			_drop_direct(false)
			return
		if dd < _direct_best - 0.15:
			_direct_best = dd
			_direct_best_t = _now()
		elif dd <= DIRECT.NEAR and _now() - _direct_best_t > DIRECT.NEAR_WAIT:
			_drop_direct(false)
		return



	var fighting: = _order_fight() or (body.is_prone() and move_rush())
	if not fighting:
		_direct_t += think_dt



	if _order_stop:
		if fighting:
			_stop_calm_t = 0.0
			if not _stop_spent:
				if not _stop_live:
					_stop_live = true
					if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.order_stop_n"):
						order_stop_n += 1


				if not has_target() or body.global_position.distance_to(_target_pos) > ORDER_STOP_NEAR:
					_stop_t += think_dt
				if _stop_t > ORDER_STOP_MAX:
					_stop_spent = true
					if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.order_stop_spent"):
						order_stop_spent += 1
		else:
			_stop_calm_t += think_dt
			if _stop_calm_t > ORDER_STOP_RESET:
				_stop_t = 0.0
				_stop_spent = false
				_stop_live = false
	if body.is_moving():
		_direct_stalls = 0
	var d: = body.global_position.distance_to(order_at)
	if climb_progress and d < _order_best - 1.0:
		_order_best = d
		_direct_t = 0.0
	if d <= ORDER_ARRIVE:
		_drop_direct(false)
	elif _order_slot == null and d <= order_radius and in_danger():



		_drop_direct(false)
	elif _direct_t > DIRECT_ORDER_MAX:
		_drop_direct(true)


func _drop_direct(no_route: bool) -> void :
	order_direct = false
	_order_slot = null
	if no_route:
		_no_route_at = _now()
	else:
		_direct_arrived = true

	if not waypoints.is_empty() and has_order():
		_next_waypoint()




func _next_waypoint() -> bool:
	while not waypoints.is_empty():
		var w: Array = waypoints.pop_front()
		var spot: Vector3 = w[0]
		if spot == Vector3.INF:
			continue
		var slot = w[1] if w.size() > 1 else null
		if slot != null and ( not is_instance_valid(slot) or not slot.is_valid()
				or (slot.reserved_by != null and is_instance_valid(slot.reserved_by)
					and slot.reserved_by != body)):
			slot = null
		_wp_popping = true
		take_order(slot.position if slot != null else spot, slot, 
			DIRECT.HOLD_R if direct_on else ORDER_COVER_RADIUS, true, 
			OrderKind.DIRECT if direct_on else OrderKind.MOVE)
		_wp_popping = false
		return true
	return false





func _resume_direct_order() -> void :

	if not (order_fights and cp != null and cp == _bound_cp):
		_direct_stalls += 1
	if _direct_stalls > _stall_limit():
		_drop_direct(true)
		return
	body.blind_fire = false
	var slot: = _order_slot
	if slot != null and ( not slot.is_valid()\
	or (slot.reserved_by != null and slot.reserved_by != body)):
		slot = null
		_order_slot = null
	_force_repath = true
	if slot != null:
		_take(slot)
		_path_to(slot.position, Soldier.RUN_SPEED)
		_cover_cd = COVER_COMMIT
		_goto(State.MOVE_TO_COVER)
		return
	if cp != null:
		if cp.reserved_by == body:
			cp.reserved_by = null
			cp.last_released_at = _now()
		cp = null
	_path_to(order_at, Soldier.RUN_SPEED)
	_goto(State.ADVANCE)
	_advance_hold = 0.0



func _stall_limit() -> int:
	return DIRECT.STALLS if direct_on else DIRECT_STALLS



func _stop_area_fire() -> void :
	if body != null and body.blind_fire:
		body.blind_fire = false
	_blind_burst_live = false
	_blind_hold = 0.0








func _order_fight() -> bool:
	if not order_fights or not _obeying() or _order_back:
		return false


	if orders_on and (order_kind == OrderKind.MOVE or order_kind == OrderKind.DIRECT):
		return false
	var now: = _now()
	var stopping: = _order_stop and not _stop_spent
	if has_target():
		var here: = body.global_position
		var way: = Vector2(order_at.x - here.x, order_at.z - here.z)
		var foe: = Vector2(_target_pos.x - here.x, _target_pos.z - here.z)
		if way.length_squared() > 1.0 and foe.length_squared() > 0.25\
		and (stopping or way.normalized().dot(foe.normalized()) > ORDER_FALLBACK_COS):
			_fight_seen = now
	return now - _fight_seen < (ORDER_STOP_HOLD if stopping else ORDER_FIGHT_HOLD)






func move_rush() -> bool:
	return move_rush_on and orders_on and order_fights and order_kind == OrderKind.MOVE\
	and _obeying() and not _order_back and game != null and game.human_team(body.team)





func _sent_back() -> bool:
	if body == null or order_at == Vector3.INF:
		return false
	var here: = body.global_position
	var foe: = Vector3.INF
	if has_target():
		foe = _target_pos
	elif squad != null and is_instance_valid(squad):
		var best: = INF
		for t: Vector3 in squad.threat_positions():
			var d: = Vector2(t.x - here.x, t.z - here.z).length_squared()
			if d < best:
				best = d
				foe = t
	if foe == Vector3.INF:
		return false
	return Vector2(order_at.x - foe.x, order_at.z - foe.z).length()\
	> Vector2(here.x - foe.x, here.z - foe.z).length() + ORDER_BACK_MARGIN








func _order_bound() -> bool:

	if body.recon_team != null and body.concealed and RECON_STEALTH.on(body):
		return false
	var now: = _now()
	if now < _push_until or now - _bound_ask_t < ORDER_BOUND_ASK:
		return false
	_bound_ask_t = now
	var t0: = Time.get_ticks_usec()
	var picked: = _best_cover(true, false)
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.order_bound_asks"):
		order_bound_asks += 1
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.order_bound_usec", Time.get_ticks_usec() - t0):
		order_bound_usec += Time.get_ticks_usec() - t0
	if picked == null and _order_stopping() and prone_ai != null and prone_ai.stop_here():
		return true
	if picked == null or picked == cp:
		return false
	_take(picked)
	_bound_cp = picked
	_path_to(picked.position, Soldier.RUN_SPEED)
	_cover_cd = COVER_COMMIT
	_goto(State.MOVE_TO_COVER)
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.order_bounds"):
		order_bounds += 1
	return true







func _order_push_due() -> bool:
	if _order_stopping():
		return false
	var held: = _now() - _slot_since
	return held > (ORDER_PIN_MAX if _pinned else ORDER_BOUND_DWELL.y + ORDER_PUSH_GRACE)





func _push_on() -> void :
	_push_until = _now() + ORDER_PUSH
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.order_pushes"):
		order_pushes += 1
	_why = "push-on"
	if prone_ai != null:
		prone_ai.begin_rush()
	_resume_direct_order()






func forget_soldiers(gone: Dictionary) -> void :



	if gone.size() < contacts.size():
		for id in gone:
			contacts.erase(id)
	else:
		var remembered: Array = contacts.keys()
		for id in remembered:
			if gone.has(id):
				contacts.erase(id)
	if _target != null and gone.has(_target.get_instance_id()):
		_target = null
		_target_conf = 0.0




	if attack_man != null and gone.has(attack_man.get_instance_id()):
		attack_man = null











func lend_body() -> void :


	_goto(State.ADVANCE)
	suspended = true
	if cover != null:
		cover.release_all_for(body)
	if squad != null:
		squad.release_move(self)
	cp = null
	_target = null
	_target_conf = 0.0
	dig_cell = NO_CELL
	body.stop_dig()
	body.halt()
	body.stop_aiming()







func _rehome() -> void :
	if game == null or not is_instance_valid(game) or body == null:
		return
	var best = null
	var best_d: = INF
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != body.team or sq.medical or (sq.alive() as Array).is_empty():
			continue
		var d: float = (sq.centre() as Vector3).distance_to(body.global_position)
		if d < best_d:
			best_d = d
			best = sq
	if best == null:
		best = game._crew_squad(body.team)
	game.transfer_man(self, best)


func take_body_back() -> void :
	suspended = false
	_force_repath = true
	_cover_cd = 0.0
	cp = null



	if not is_instance_valid(squad):
		squad = null
		_rehome()
	_goto(State.ADVANCE)




	if squad != null and is_instance_valid(squad) and squad.formed and squad.drill != null:
		squad.drill.take_in([self], false)










var below: = false





var _wall: = true




var _blind_bias: = 0.0
var _hipfire_gap: = 1.0



var _spray_t: = -100.0


func set_below(b: bool) -> void :
	if b == below:
		return
	below = b
	if cover != null:
		cover.release_all_for(body)
	cp = null
	var tn = game.get("tunnels") if game != null else null
	if b and tn != null and tn.tmap != null:
		map = tn.tmap
		cover = tn.cover
	elif game != null and game.get("map") != null:
		map = game.map
		cover = game.cover
	_force_repath = true




	if _wall:
		for id in contacts.keys():
			var c: Contact = contacts[id]
			if c.enemy == null or not is_instance_valid(c.enemy) or c.enemy.below != b:
				contacts.erase(id)
		_target = null
		_target_conf = 0.0
		_last_hurt_at = -999.0
		_heard_at = -999.0



func _storey() -> int:
	return Squad.STOREY_BELOW if below else Squad.STOREY_DECK






var _lod_acc: = 0.0


func _physics_process(delta: float) -> void :


	if body != null and body.crew_mind:
		body.crew_mind = false
		return
	_physics_tick(delta)







static var crew_states: Array = [State.IN_COVER, State.PEEK, State.PRONE] + (
	[State.ADVANCE, State.MOVE_TO_COVER, State.REPOSITION, State.MANOEUVRE, State.WITHDRAW, State.LAST_STAND]
	if not UserArgs.args.has("--nocrewmoving") else [])












static var dig_crew_on: bool = not SpeedSwitch.old("digcrew")
const DIG_OUT: = 2.0
var _dig_out: = false




func crew_ok() -> bool:
	return not suspended and not net_stub and not direct_on and direct_job == null and not _deal_due\
	and not MindDials.on and squad != null and is_instance_valid(squad)\
	and (state in crew_states or (state == State.DIG and dig_crew_on and (_dig_out or body.digging)))\
	and not body.cls.ballistic and body.manpads == null and body.fire_rule == 0 and body.recon_team == null\
	and body.grenade_near_frame != Engine.get_physics_frames() and is_physics_processing()




func crew_why() -> StringName:
	if suspended:
		return &"suspended"
	if net_stub:
		return &"stub"
	if direct_on or direct_job != null:
		return &"direct"
	if _deal_due:
		return &"dealdue"
	if MindDials.on:
		return &"dials"
	if squad == null or not is_instance_valid(squad):
		return &"nosquad"
	if not (state in crew_states) and not (state == State.DIG and dig_crew_on and (_dig_out or body.digging)):
		return StringName("st_" + state_name().to_lower().replace(" ", "_").replace("-", "_"))
	if body.cls.ballistic:
		return &"ballistic"
	if body.manpads != null:
		return &"manpads"
	if body.fire_rule != 0:
		return &"firerule"
	if body.recon_team != null:
		return &"recon"
	if body.grenade_near_frame == Engine.get_physics_frames():
		return &"grenade"
	if not is_physics_processing():
		return &"held"
	return &""



func _physics_tick(delta: float) -> void :


	if body != null and (body.lod_stride > 1 or _lod_acc > 0.0):
		_lod_acc += delta
		if not body.lod_turn:
			return
		delta = _lod_acc
		_lod_acc = 0.0


	if _deal_due:
		_deal_due = false
		if not TickCrew.phase or TickCrew.tally(&"ActDeal.owed"):
			ActDeal.owed += 1
		_run_tick(_deal_delta)

	if ActDeal.dealing and not (body.crew_mind and TickCrew.phase) and ActDeal.take():
		_deal_due = true
		_deal_delta = delta
		ActDeal.deal(self)
		return
	_run_tick(delta)



var _deal_due: = false
var _deal_delta: = 0.0



func serve_dealt() -> bool:
	if not _deal_due:
		return false
	_deal_due = false
	_run_tick(_deal_delta)
	return true


func _run_tick(delta: float) -> void :

	if body.crew_mind and TickCrew.phase:
		_tick_brain(delta)
		return
	var _mt: = Time.get_ticks_usec()
	ActDeal.ticks += 1
	var _bt: int = game._prof_begin() if game != null else 0
	_tick_brain(delta)
	if game != null:
		game._prof_end(&"brain", _bt)
	ActDeal.minds_acc_us += Time.get_ticks_usec() - _mt


func _tick_brain(delta: float) -> void :
	if body.dead:
		if state != State.DEAD:
			state = State.DEAD
			cover.release_all_for(body)


			if is_instance_valid(squad):
				squad.release_move(self)
				squad.end_rescue(self)
				squad.end_rescue(squad.my_casualty(self))
			cp = null



			dig_cell = NO_CELL
			body.stop_dig()

			body.hand_up_clear()
		return




	if suspended:
		return





	if not is_instance_valid(squad):
		squad = null
		_rehome()
		if squad == null:
			return







	if body.in_melee:
		cover.release_all_for(body)
		squad.release_move(self)
		cp = null
		return




	if body.cover_entry_point != null\
	and (state != State.MOVE_TO_COVER or cp != body.cover_entry_point):
		body.cancel_cover_entry()

	if body.downed:



		if BLIND_BODY_SCRIPT.burst_fired_on and body.blind_fire:
			body.blind_fire = false
		if state != State.DOWNED:
			state = State.DOWNED
			cover.release_all_for(body)
			squad.release_move(self)
			cp = null
			dig_cell = NO_CELL
			body.stop_dig()

			squad.end_rescue(squad.my_casualty(self))
			body.hand_up_clear()
			_crawl_cd = 0.0
		var _td: int = game._prof_begin()
		_sidearm(delta)
		_self_extract(delta)
		game._prof_end(&"b_downed", _td)
		return







	if body.blast_helpless():
		body.halt()
		body.stop_aiming()

		body.hand_up_clear()
		return



	if state == State.DOWNED:
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		_no_target_t = 0.0
		body.stop_crawl()

	_state_t += delta
	_pinned_t += delta
	if _hold_t >= 0.0:
		_hold_t += delta







	_wrong_sample_t -= delta if not MindDials.on else delta * MindDials.rate[MindDials.Part.WRONG]
	if _wrong_sample_t <= 0.0 and not (MindDials.on and MindDials.off(MindDials.Part.WRONG)):
		_wrong_sample_t = 0.2
		var _tw: int = game._prof_begin() if MindDials.on else 0
		if on_wrong_side():
			if _wrong_since < 0.0:
				_wrong_since = _now()
			wrong_worst = maxf(wrong_worst, _now() - _wrong_since)
		else:
			_wrong_since = -1.0
		if MindDials.on:
			MindDials.runs[MindDials.Part.WRONG] += 1
			game._prof_end(&"b_wrong", _tw)
	_peek_cd = maxf(0.0, _peek_cd - delta)
	_blind_hold = maxf(0.0, _blind_hold - delta)
	_cover_cd = maxf(0.0, _cover_cd - delta)
	_withdraw_cd = maxf(0.0, _withdraw_cd - delta)
	_rpg_cd = maxf(0.0, _rpg_cd - delta)
	_burst_pause = maxf(0.0, _burst_pause - delta)
	_repath_t = maxf(0.0, _repath_t - delta)
	_nade_cd = maxf(0.0, _nade_cd - delta)
	_sally_cd = maxf(0.0, _sally_cd - delta)
	_sentry_t -= delta
	if _sentry_t <= 0.0:
		_sentry_t = randf_range(SENTRY_ROTATE_LO, SENTRY_ROTATE_HI)
		_sentry = randf() < SENTRY_SHARE



	var nade: = false
	var dn: = delta if not MindDials.on else _md(MindDials.Part.NADE, delta)
	if dn >= 0.0:
		var _tn: int = game._prof_begin()
		nade = _handle_grenades(dn)
		game._prof_end(&"b_nade", _tn)
	if nade:

		if body.handing_up():
			_drop_hand_up()
		_act_dialled(delta)
		return







	var screened: = false
	if not MindDials.on or _md(MindDials.Part.SCREEN, delta) >= 0.0:
		var _tsc: int = game._prof_begin()
		screened = _try_screen()
		game._prof_end(&"b_screen", _tsc)
	if screened:
		_act_dialled(delta)
		return




	if body.below and not direct_on and _trap_nade():
		_act_dialled(delta)
		return




	_perc_t -= delta if not MindDials.on else delta * MindDials.rate[MindDials.Part.LOOK]
	if _perc_t <= 0.0 and not (MindDials.on and MindDials.off(MindDials.Part.LOOK)):















		if not (_can_schedule() and game.schedule_ai_perception(self)):
			run_scheduled_perception()

	_think_t -= delta if not MindDials.on else delta * MindDials.rate[MindDials.Part.THINK]
	if _think_t <= 0.0 and not (MindDials.on and MindDials.off(MindDials.Part.THINK)):
		if not (_can_schedule() and game.schedule_ai_think(self)):
			run_scheduled_think()

	var t2: int = game._prof_begin()
	if not MindDials.on:
		_act(delta)
	else:
		_act_dialled(delta)
	game._prof_end(&"act", t2)





	var da: = delta if not MindDials.on else _md(MindDials.Part.AIR, delta)
	if da < 0.0:
		return
	var _ta: int = game._prof_begin()
	_air_defence(da)
	if body.cls.shoots_aircraft:
		_aa_defence(da)


	if not Vehicle.UGV_HULL.live.is_empty() or ugv_target != null:
		UGV_FIRE.tick(self, da)


	if body.manpads != null:
		body.manpads.tick(da)
	game._prof_end(&"b_air", _ta)







var _md_acc: = PackedFloat64Array()
var _md_dt: = PackedFloat64Array()
var _md_gen: = -1




func _md(p: int, delta: float) -> float:
	var k: float = MindDials.rate[p]
	MindDials.asked[p] += 1
	if k >= 1.0:
		MindDials.runs[p] += 1
		return delta
	if _md_gen != MindDials.gen or _md_acc.size() != MindDials.N:
		_md_gen = MindDials.gen
		_md_acc.resize(MindDials.N)
		_md_dt.resize(MindDials.N)
		_md_acc.fill(lot)
		_md_dt.fill(0.0)
	_md_dt[p] += delta
	_md_acc[p] += k
	if _md_acc[p] < 1.0:
		return -1.0
	_md_acc[p] -= 1.0
	var d: float = minf(_md_dt[p], MindDials.MAX_DT)
	_md_dt[p] = 0.0
	MindDials.runs[p] += 1
	return d



func _act_dialled(delta: float) -> void :
	if not MindDials.on:
		_act(delta)
		return
	var d: = _md(MindDials.Part.ACT, delta)
	if d >= 0.0:
		_act(d)



func _act_key() -> StringName:
	match state:
		State.IN_COVER:
			return &"act_cover"
		State.PEEK:
			return &"act_peek"
		State.PRONE:
			return &"act_prone"
		State.LAST_STAND:
			return &"act_last"
		State.ADVANCE, State.MOVE_TO_COVER, State.REPOSITION, State.MANOEUVRE, State.WITHDRAW, \
		State.RESUPPLY, State.FETCH_CRATE, State.SCAVENGE, State.DRAW_AMMO, State.CREW_UP:
			return &"act_move"
	return &"act_other"













var _has_mass: = -1
var _has_prof: = -1
var _has_sched: = -1


func _profiled() -> bool:
	if _has_prof < 0:
		_has_prof = 1 if game != null and game.has_method("_prof_begin")\
		and game.has_method("_prof_end") else 0
	return _has_prof == 1


var _has_stamps: = -1


func _stamps_grenades() -> bool:
	if _has_stamps < 0:
		_has_stamps = 1 if game != null\
		and game.has_method("_stamp_grenade_neighbours") else 0
	return _has_stamps == 1


func _can_schedule() -> bool:
	if _has_sched < 0:
		_has_sched = 1 if game != null\
		and game.has_method("schedule_ai_perception")\
		and game.has_method("schedule_ai_think") else 0
	return _has_sched == 1


func _large_battle_ai() -> bool:
	if _has_mass < 0:
		_has_mass = 1 if game != null\
		and game.has_method("large_battle_ai") else 0
	return _has_mass == 1 and game.large_battle_ai()


func _perception_interval() -> float:




	if body.cls != null and body.cls.kind == SoldierClass.Kind.CREW:
		return 1.0 / CREW_PERCEPTION_HZ / _rate_div()
	var busy: = has_target() or _now() - _last_hurt_at < 4.0
	if _large_battle_ai():
		var preferred: = MASS_PERCEPTION_HZ if busy else MASS_IDLE_PERCEPTION_HZ
		return 1.0 / game.mass_ai_hz(CombatScheduler.Job.PERCEIVE, preferred) / _rate_div()
	return 1.0 / (PERCEPTION_HZ if busy else IDLE_PERCEPTION_HZ) / _rate_div()







func _rate_div() -> float:
	var s: = RtsSettings.i()
	var r: = s.ai_rate * mind_rate
	if s.ai_rate_offscreen != 1.0 and body != null and not body._anim_on:
		r *= s.ai_rate_offscreen


	if body != null and body.lod_stride > 1:
		r *= QuietUnits.RATE
	return maxf(r, 0.05)




func run_scheduled_perception() -> void :



	_perc_t = _perception_interval() * randf_range(0.9, 1.1)
	if body == null or body.dead or body.downed or suspended or body.blast_helpless():
		return
	var profiled: = _profiled()
	var t0: int = game._prof_begin() if profiled else 0
	_perceive()
	if profiled:
		game._prof_end(&"perceive", t0)
	if MindDials.on:
		MindDials.runs[MindDials.Part.LOOK] += 1


func run_scheduled_think() -> void :
	_think_t = _think_interval() * randf_range(0.85, 1.15)




	var now: = _now()
	think_dt = clampf(now - _last_think_at, THINK_DT_MIN, THINK_DT_MAX)\
	if _last_think_at >= 0.0 else 1.0 / THINK_HZ
	_last_think_at = now
	if body == null or body.dead or body.downed or suspended or body.blast_helpless():
		return
	_below_watch()
	var profiled: = _profiled()
	var t0: int = game._prof_begin() if profiled else 0
	_think()

	FIGHT.elbow_room(self)
	if profiled:
		game._prof_end(&"think", t0)
	if MindDials.on:
		MindDials.runs[MindDials.Part.THINK] += 1























const BELOW_STALL_S: = 6.0
const BELOW_CUT_S: = 20.0
const BELOW_MOVED: = 0.6
static var below_watch_on: = not UserArgs.args.has("--nobelowwatch")
static var below_unstuck: = 0
static var below_dug_out: = 0
var _bw_pos: = Vector3.INF
var _bw_since: = 0.0
var _bw_cut_since: = -1.0
var _bw_tries: = 0































static var old_tunnel_paths: = UserArgs.args.has("--oldtunnelpaths")
const LOOK_BELOW_M: = 6.0
const LOOK_BELOW_R: = 0.25
const LOOK_BELOW_END: = 1.0
const LOOK_BELOW_GAP: = 0.45
static var look_below_checks: = 0
static var look_below_replans: = 0
static var look_below_falls: = 0
static var look_below_us: = 0
var _lb_at: = -1000.0
var _tn_falls: = -1





























const LOOK_PAST_M: = 1.5
const LOOK_END_NEAR: = ORDER_ARRIVE
const LOOK_END_WAIT: = 1.2
static var look_below_skips: = 0
static var look_below_ends: = 0
var _le_serial: = -1
var _le_best: = INF
var _le_at: = 0.0


func _look_below() -> void :
	var tn = game.get("tunnels") if game != null else null
	if tn == null or not is_instance_valid(tn) or tn.tmap == null:
		return
	if body.traversing_ladder() or body.digging or state == State.DIG or body.is_prone()\
	or body.carrier != null or body.cover_entry_active() or body.keeping_station()\
	or body.surrendered or body.cuffed or body.throwing:
		return
	var moving: bool = body.path_index < body.path.size()
	var fell: = false
	var falls: int = int(tn.collapsed)
	if falls != _tn_falls:
		fell = _tn_falls >= 0
		_tn_falls = falls
	if not moving:
		return
	var now: = _now()
	if not fell:
		if now - _lb_at < LOOK_BELOW_GAP:
			return
		var wp: Vector3 = body.path[body.path_index]
		if wp.y > TunnelNet.BELOW_Y:
			return
		_lb_at = now
		var t0: = Time.get_ticks_usec()
		var here: = body.global_position
		var a: = Vector3(here.x, TunnelNet.FLOOR, here.z)
		var b: = Vector3(wp.x, TunnelNet.FLOOR, wp.z)
		var d: = a.distance_to(b)
		var last: bool = body.path_index == body.path.size() - 1
		if last:

			if body.route_serial != _le_serial or d < _le_best - 0.1:
				_le_serial = body.route_serial
				_le_best = d
				_le_at = now
			elif d < LOOK_END_NEAR and now - _le_at > LOOK_END_WAIT and state == State.ADVANCE:
				if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_below_ends"):
					look_below_ends += 1
				body.halt()
				return
		elif d < LOOK_PAST_M and _path_goal != Vector3.INF\
		and body.route_goal.distance_squared_to(_path_goal) <= 0.01:

			var nx: Vector3 = body.path[body.path_index + 1]
			if nx.y < TunnelNet.BELOW_Y and tn.tmap.line_clear(a, Vector3(nx.x, TunnelNet.FLOOR, nx.z), 
					TacticalMap.SOLDIER_RADIUS, true):
				if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_below_skips"):
					look_below_skips += 1
				if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_below_us", Time.get_ticks_usec() - t0):
					look_below_us += Time.get_ticks_usec() - t0
				body.path_index += 1
				return
		var reach: = minf(d - LOOK_BELOW_END if last else d, LOOK_BELOW_M)
		var clear: bool = reach < 0.3 or tn.tmap.line_clear(a, a.lerp(b, reach / d), LOOK_BELOW_R)
		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_below_checks"):
			look_below_checks += 1
		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_below_us", Time.get_ticks_usec() - t0):
			look_below_us += Time.get_ticks_usec() - t0
		if clear:
			return
		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_below_replans"):
			look_below_replans += 1
	else:
		_lb_at = now
		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_below_falls"):
			look_below_falls += 1


	var goal: Vector3 = body.path[body.path.size() - 1]
	if _path_goal != Vector3.INF and body.route_goal.distance_squared_to(_path_goal) <= 0.01:
		goal = _path_goal
	var serial: int = body.route_serial
	_force_repath = true
	_path_to(goal, body.move_speed)


	if body.route_serial == serial and _path_pending_dest == Vector3.INF and not TickCrew.phase:
		body.halt()


func _below_watch() -> void :
	if body.below and not old_tunnel_paths:
		_look_below()
	if not below_watch_on or not body.below:
		_bw_pos = Vector3.INF
		_bw_cut_since = -1.0
		_bw_tries = 0
		return
	if body.traversing_ladder() or body.digging or state == State.DIG\
	or body.surrendered or body.cuffed:
		_bw_pos = Vector3.INF
		_bw_tries = 0
		return
	var tn = game.get("tunnels") if game != null else null
	if tn == null or not is_instance_valid(tn):
		return
	var now: = _now()
	var p: = body.global_position
	if _bw_pos == Vector3.INF or p.distance_to(_bw_pos) > BELOW_MOVED:
		_bw_pos = p
		_bw_since = now
		_bw_tries = 0


	var cell: Vector2i = tn.cell_near(p)
	var e = tn.entrance_for(cell) if cell != NO_CELL else null
	if e == null:
		if _bw_cut_since < 0.0:
			_bw_cut_since = now
		elif now - _bw_cut_since > BELOW_CUT_S:
			_below_dig_out(tn, "cut off from every hatch")
		return
	_bw_cut_since = -1.0
	var moving: bool = body.path_index < body.path.size()





	var wants: = false
	if state == State.ADVANCE and _path_fail_streak > 0:
		var to: Vector3 = order_at if has_order() else objective
		if to != Vector3.INF and to != Vector3.ZERO:
			wants = Vector2(to.x - p.x, to.z - p.z).length() > (5.0 if has_order() else 8.0)
	if not moving and not wants:
		_bw_since = now
		return
	if now - _bw_since < BELOW_STALL_S * float(_bw_tries + 1):
		return
	_bw_tries += 1
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.below_unstuck"):
		below_unstuck += 1
	match _bw_tries:
		1:
			var goal: Vector3 = body.path[body.path.size() - 1] if moving\
			else (order_at if has_order() else objective)
			_force_repath = true
			_repath_t = 0.0
			_path_to(goal, Soldier.RUN_SPEED)
		2:
			var floor_p: Vector3 = tn.nearest_channel_point(p, TacticalMap.SOLDIER_RADIUS)
			body.halt()
			body.global_position = Vector3(floor_p.x, p.y, floor_p.z)
			body.velocity = Vector3.ZERO
			_force_repath = true
			_path_to(e.floor_point(), Soldier.RUN_SPEED)
		3:
			_force_repath = true
			_path_to(e.surface_point(), Soldier.RUN_SPEED)
		_:
			_below_dig_out(tn, "stalled below through every rung")





func _below_dig_out(tn, why: String) -> void :
	var p: = body.global_position
	var cell: Vector2i = tn.cell_of(p)
	var w: Vector3 = tn.centre_of(cell) if cell != NO_CELL else p


	var up: = Vector3(w.x, 0.15, w.z)
	if game.has_method("_free_spot"):
		up = game._free_spot(up)
	body.halt()
	body.global_position = up
	body.velocity = Vector3.ZERO
	body.reset_physics_interpolation()
	body.set_below(false)
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.below_dug_out"):
		below_dug_out += 1
	_bw_pos = Vector3.INF
	_bw_cut_since = -1.0
	_bw_tries = 0
	_force_repath = true
	print("[tunnel] %s (%s) dug out onto the deck at %v: %s" % [body.name, 
		Game.TEAM_NAME[body.team % Game.TEAM_NAME.size()], w.round(), why])



func see_aircraft(d: Node) -> void :
	air_threat = d
	air_seen_left = AIR_MEMORY



func hear_aircraft() -> void :
	air_heard_left = AIR_HEARD





static var air_tree_guard: bool = not UserArgs.args.has("--oldtreeguard")













func _air_defence(delta: float) -> void :
	_air_cd = maxf(0.0, _air_cd - delta)
	air_seen_left -= delta
	air_heard_left -= delta
	if air_threat == null:
		return
	if not is_instance_valid(air_threat) or not air_threat.live\
	or air_seen_left <= 0.0:
		air_threat = null
		_air_burst = 0
		_air_snapping = false
		_air_snapped = false
		return
	if air_tree_guard and ( not air_threat.is_inside_tree() or not body.is_inside_tree()):
		if not air_threat.is_inside_tree():
			air_threat = null
			_air_burst = 0
			_air_snapping = false
			_air_snapped = false
		return
	if not air_threat.shoot_model:
		_air_defence_old()
		return
	if body.throwing or body.firing_rpg or body.reloading\
	or body.digging or body.salvaging or body.crawling or body.diving():
		return
	if body.cover_entry_active():
		return
	if body.needs_reload():
		body.start_reload()
		return

	var at: Vector3 = air_threat.global_position\
	+ air_threat.velocity_now() * AIR_LEAD
	var dive: bool = air_threat.diving_near(body.global_position, AIR_GUARD)





	if _air_burst > 0:
		body.face(_flat_dir(body.global_position, at))
		if body.can_fire():
			var before: = body.ammo
			body.fire_at(at, AIR_SPREAD_NOW)
			_air_burst -= 1
			if body.ammo < before:
				air_threat.take_round(body)
		return



	var snap: = dive and not _air_snapped
	if snap:
		if not _air_snapping:
			_air_snapping = true
			_air_snap = reaction * 0.6
		_air_snap -= delta
		if _air_snap > 0.0:
			return
	elif _air_cd > 0.0:
		return
	if not body.can_fire():
		return
	_air_cd = AIR_INTERVAL_NOW * randf_range(0.6, 1.3) / maxf(discipline, 0.5)

	if air_heard_left > 0.0:
		_air_cd *= 0.6
	_air_burst = roundi(float(AIR_BURST) * (1.6 if snap else 1.0)
		* clampf(body.cls.suppression_weight, 1.0, 2.4))
	if snap:
		_air_snapped = true



func _aa_defence(delta: float) -> void :
	_aa_cd = maxf(0.0, _aa_cd - delta)
	if _air_hull == null:
		return
	if not AirTarget.alive(_air_hull) or not Vehicle.aa_on:
		_air_hull = null
		_aa_burst = 0
		return
	if body.throwing or body.firing_rpg or body.reloading or body.digging\
	or body.salvaging or body.crawling or body.diving() or body.below:
		return
	if body.cover_entry_active():
		return
	if body.needs_reload():
		body.start_reload()
		return
	var at: Vector3 = _air_hull.air_centre()
	if _aa_burst > 0:




		_burst_pause = maxf(_burst_pause, 0.12)
		body.face(_flat_dir(body.global_position, at))
		body.aim(at, delta, true)
		if body.can_fire():
			body.fire_at(at, AA_WILD, AA_REACH)
			_aa_burst -= 1
			aa_rounds += 1
		if _aa_burst <= 0:
			_aa_cd = AA_INTERVAL * randf_range(0.7, 1.4) / maxf(discipline, 0.5)
		return
	if _aa_cd > 0.0 or not body.can_fire():
		return
	if body.global_position.distance_to(at) > AA_RANGE:
		return

	if has_target() and _target != null and is_instance_valid(_target)\
	and not _target.dead and target_visible()\
	and body.global_position.distance_to(_target.global_position) < AA_GROUND_FIRST:
		return
	_aa_burst = randi_range(AA_BURST.x, AA_BURST.y)





func _sight_aircraft() -> Node3D:
	if game == null or (_wall and below):
		return null
	var best: Node3D = null
	var best_d: = AA_RANGE * AA_RANGE
	for v: Node3D in AirTarget.all(game, body.team):
		var d: = body.global_position.distance_squared_to(v.air_centre())
		if d < best_d:
			best_d = d
			best = v
	if best is Vehicle and not _sees_hull(body.eye_position(), best):
		return null
	if best is Bomber and not _sees_bomber(body.eye_position(), best):
		return null
	return best




func _sees_bomber(from: Vector3, b: Bomber) -> bool:
	_hull_query.from = from
	_hull_query.to = b.air_centre()
	_hull_query.collision_mask = Soldier.LAYER_WORLD
	_hull_query.collide_with_areas = false
	_hull_query.collide_with_bodies = true
	_hull_query.exclude = _body_exclude
	return body.get_world_3d().direct_space_state.intersect_ray(_hull_query).is_empty()



func _air_defence_old() -> void :
	if _air_cd > 0.0 or body.throwing or body.firing_rpg or body.reloading\
	or body.digging or body.salvaging or body.crawling:
		return
	if body.cover_entry_active():
		return
	if body.needs_reload():
		body.start_reload()
		return
	var at: Vector3 = air_threat.global_position



	if _air_burst > 0:
		body.face(_flat_dir(body.global_position, at))
		if body.can_fire():


			body.fire_at(at, AIR_SPREAD)
			_air_burst -= 1
		return

	if not body.can_fire():
		return


	_air_cd = AIR_INTERVAL * randf_range(0.7, 1.6) / maxf(discipline, 0.25)
	_air_burst = AIR_BURST
	air_threat.take_pot_shot(body)
























func _think_interval() -> float:
	if body.cls != null and body.cls.kind == SoldierClass.Kind.CREW:
		return 1.0 / CREW_THINK_HZ / _rate_div()
	var busy: = has_target() or _now() - _last_hurt_at < 4.0
	busy = busy or (state != State.ADVANCE and state != State.IN_COVER)
	busy = busy or (squad != null and squad.breach != Squad.Breach.NONE)






	if game != null and game.quality != null:
		if game.soldier_px >= Quality.POSE_PX_FULL:
			busy = true
	if _large_battle_ai():
		var preferred: = MASS_THINK_HZ if busy else MASS_IDLE_THINK_HZ
		return 1.0 / game.mass_ai_hz(CombatScheduler.Job.THINK, preferred) / _rate_div()
	return 1.0 / (THINK_HZ if busy else IDLE_THINK_HZ) / _rate_div()
























func _try_screen() -> bool:
	if body.smokes <= 0 or body.throwing or body.firing_rpg or body.digging\
	or body.salvaging or body.crawling or body.dead or body.downed:
		return false
	if _obeying() or direct_on:
		return false
	var at: = squad.screen_task(self)

	var for_rescue: = false
	if at == Vector3.INF:
		at = squad.rescue_smoke_task(self)
		for_rescue = at != Vector3.INF
	if at == Vector3.INF:
		return false
	if body.suppression > SMOKE_SUPPRESSION:
		return false
	var land: = body.predict_throw(at, SmokeGrenade.cap())
	if land == Vector3.INF:
		return false








	if land.distance_to(at) > (SMOKE_ACCURACY_RESCUE if for_rescue else SMOKE_ACCURACY):
		return false
	if not body.start_throw(at, null, true):
		return false
	if for_rescue:
		squad.rescue_smoke_thrown(self)
	else:
		squad.screen_thrown(self)
	body.face(_flat_dir(body.global_position, at))
	return true





const SMOKE_SUPPRESSION: = 0.55

const SMOKE_ACCURACY: = 5.5
const SMOKE_ACCURACY_RESCUE: = 8.5























const TRAP_NADE_MIN: = 6.5
const TRAP_NADE_MAX: = 11.0
const TRAP_NADE_SKIP: = 3.5


var trap_nades: = 0
var trap_backs: = 0


func _trap_nade() -> bool:
	if not Soldier.hatch_nade_on or game == null:
		return false
	var tn = game.get("tunnels")
	if tn == null:
		return false
	var found: Array = tn.spotted_traps(body.team)
	if found.is_empty():
		return false
	var me: Vector3 = body.global_position
	var best = null
	var best_d: = INF
	for f in found:
		if f == null or not is_instance_valid(f) or f.sprung:
			continue
		var c: Vector3 = f.global_position
		var d: = Vector2(c.x - me.x, c.z - me.z).length()
		if d > TRAP_NADE_MAX or d >= best_d:
			continue
		if not tn.line_in_channel(Vector3(me.x, TunnelNet.FLOOR, me.z), c, 0.15):
			continue
		best = f
		best_d = d
	if best == null:
		return false
	var at: Vector3 = best.global_position



	if best_d < TRAP_NADE_MIN:
		if body.throwing or body.is_moving():
			return true
		var away: = Vector3(me.x - at.x, 0.0, me.z - at.z)
		away = away.normalized() if away.length_squared() > 0.01 else Vector3.FORWARD
		var back: Vector3 = tn.nearest_channel_point(at + away * (TRAP_NADE_MIN + 1.5), 
			TacticalMap.SOLDIER_RADIUS)
		if Vector2(back.x - at.x, back.z - at.z).length() < TRAP_NADE_MIN\
		or not tn.line_in_channel(Vector3(me.x, TunnelNet.FLOOR, me.z), back, 0.15):
			return false
		var p: = PackedVector3Array()
		p.append(back)
		body.follow(p, Soldier.WALK_SPEED)
		trap_backs += 1




		if has_order() and Vector2(order_at.x - at.x, order_at.z - at.z).length() < TRAP_NADE_MIN:
			order_at = Vector3(back.x, back.y, back.z)
			objective = order_at
		return true
	if body.throwing or body.grenades <= 0 or _nade_cd > 0.0:
		return false

	for g in game.grenades:
		if g != null and is_instance_valid(g) and g.live and g.team == body.team\
		and g.global_position.distance_to(at) < TRAP_NADE_MIN:
			return false

	for s: Soldier in game.near(at, TRAP_NADE_MIN + 1.0):
		if s == body or s.dead or s.team != body.team or not s.below:
			continue
		if Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length() < TRAP_NADE_MIN:
			return false
	_nade_cd = 4.0
	var dir: = _flat_dir(me, at)
	body.face(dir)
	var aim: Vector3 = at - dir * minf(TRAP_NADE_SKIP, maxf(best_d - 2.5, 0.0))
	if body.start_throw(aim):
		trap_nades += 1
		print("[tunnel] %s puts a grenade on a spotted %s %.1f m down the channel" % [
			Game.TEAM_NAME[body.team % Game.TEAM_NAME.size()], 
			TunnelTrap.KIND_NAME[int(best.kind)], best_d])
		return true
	return false



const OWN_NADE: = preload("res://scripts/ai/own_nade.gd")

const CQB_DIALS: = preload("res://scripts/ai/cqb_dials.gd")

const DOOR_LINE: = preload("res://scripts/ai/door_line.gd")

const CQB_MUZZLE: = preload("res://scripts/ai/cqb_muzzle.gd")











static var own_nade_on: = not UserArgs.args.has("--oldownnade")



func _own_nade_flying(g: Grenade) -> bool:
	return own_nade_on and g.team == body.team and not g.landed






func _handle_grenades(_delta: float) -> bool:
	if body.throwing:
		return true



	if _stamps_grenades() and body.grenade_near_frame != Engine.get_physics_frames():
		return false
	var near: Grenade = null
	var near_d_sq: = INF
	for g in game.grenades:
		if not is_instance_valid(g) or not g.live:
			continue



		if not g.lethal:
			continue






		if not TunnelNet.same_storey(body.global_position, g.global_position):
			continue
		if g.hatch != null and g.team == body.team:
			continue
		if _own_nade_flying(g):
			continue
		var d_sq: = body.global_position.distance_squared_to(g.global_position)
		if d_sq < near_d_sq:
			near_d_sq = d_sq
			near = g
	if near == null or near_d_sq > Grenade.SUPPRESS_RADIUS * Grenade.SUPPRESS_RADIUS:
		return false
	var near_d: = sqrt(near_d_sq)





	if near.on_net():
		var tr = game.get("trench")
		if tr != null and tr.under_net(body.global_position) != TrenchNet.NONE:
			body.add_suppression(0.35)
			return false



	if near.team == body.team and near_d > Grenade.BLAST:
		return false



	var own_ans: int = OWN_NADE.answer(self, near, near_d)
	if own_ans != OWN_NADE.OLD:
		return own_ans == OWN_NADE.HELD














	if near_d > Grenade.LETHAL and not _blast_reaches(near.global_position):
		return false

	if direct_op != null and near.team == body.team and direct_op.has_method(&"shelters") and direct_op.shelters(near):
		return false




	if prone_ai != null and body.is_prone() and prone_ai.grenade_near(near, near_d):
		return true

	if _throwback_wanted(near, near_d):
		var back: = _throwback_target(near)
		if back != Vector3.INF and body.start_throw(back, near):
			return true


	body.add_suppression(0.5)

	if trench_moves_on and in_trench():
		return _trench_dodge(near, near_d)
	var away: = body.global_position - near.global_position
	away.y = 0.0
	if away.length_squared() < 0.04:
		away = - body.global_transform.basis.z
	var run_to: = body.global_position + away.normalized() * (Grenade.BLAST + 2.5)

















	if in_trench():
		var duck: = _trench_escape(near.global_position)
		if duck != Vector3.INF:
			run_to = duck
























	body.snatch_gun()
	if near_d <= Grenade.BLAST and not in_trench() and body.begin_dive(away):
		cover.release_all_for(body)
		cp = null
		_repath_t = 0.0
		_goto(State.ADVANCE)
		return true

	if not body.is_moving() or _repath_t <= 0.0:
		_repath_t = 0.5
		cover.release_all_for(body)
		cp = null
		_path_to(run_to, Soldier.RUN_SPEED)
		_goto(State.ADVANCE)
	return true




























const BLAST_MARGIN: = 3.0

const LANE_CLEAR: = 1.6



func _blast_spares_friends(at: Vector3, shielded: = false) -> bool:
	var r: = Grenade.BLAST + BLAST_MARGIN
	if game == null:
		return body.chest_position().distance_to(at) >= r
	var space: = body.get_world_3d().direct_space_state













	var mine: = body.chest_position().distance_to(at)
	if shielded:
		if mine < TRENCH_NADE_MIN:
			return false
	elif mine < r:
		return false





	for s: Soldier in game.near(at, r):
		if s == body or s.dead or s.team != body.team:
			continue


		if not TunnelNet.reaches(at, s):
			continue
		var chest: Vector3 = s.chest_position()
		var d: = chest.distance_to(at)
		if d >= r:
			continue




		if d < Grenade.LETHAL + BLAST_MARGIN or _clear(space, at, chest):
			return false
	return true



func _lane_spares_friends(from: Vector3, at: Vector3) -> bool:
	if game == null:
		return true
	for s: Soldier in game.soldiers:
		if s == body or s.dead or s.team != body.team:
			continue
		var chest: Vector3 = s.chest_position()
		if Geometry3D.get_closest_point_to_segment(chest, from, at)\
		.distance_to(chest) < LANE_CLEAR:
			return false
	return true









static var old_throwback: = UserArgs.args.has("--oldthrowback")
const THROWBACK_NEAR: = 2.3
const THROWBACK_FUSE: = 2.6
const THROWBACK_SHARE: = 0.3

const THROWBACK_FEAR: = 0.65
var _tb_nade: = 0
var _tb_roll: = 1.0

func _throwback_wanted(near: Grenade, near_d: float) -> bool:
	if near.team == body.team or discipline <= 0.45 or not near.can_throw_back():
		return false
	if old_throwback:
		return near_d < Grenade.THROWBACK_RANGE
	if near_d >= THROWBACK_NEAR or near.fuse <= THROWBACK_FUSE or body.suppression > THROWBACK_FEAR:
		return false


	var nid: = near.get_instance_id()
	if nid != _tb_nade:
		_tb_nade = nid
		_tb_roll = randf()
	return _tb_roll < THROWBACK_SHARE * clampf(0.6 + discipline * 0.6, 0.6, 1.2)










func _throwback_target(near: Grenade) -> Vector3:
	var away: = body.global_position - near.global_position
	away.y = 0.0
	if away.length_squared() < 0.04:
		away = - body.global_transform.basis.z
	away = away.normalized()
	var tries: Array[Vector3] = []
	if has_target():
		tries.append(_target_pos)



	if not old_throwback and near.thrower != null and is_instance_valid(near.thrower) and near.thrower is Node3D:
		var to_src: Vector3 = (near.thrower as Node3D).global_position - body.global_position
		to_src.y = 0.0
		if to_src.length() > 4.0:
			for r: float in [12.0, 9.0]:
				tries.append(body.global_position + to_src.normalized() * minf(r, to_src.length()))



	for r: float in [14.0, 10.0, 7.0]:
		tries.append(body.global_position + away * r)




	var arm: float = Grenade.THROW_CAP if old_throwback else Grenade.THROWBACK_CAP
	for t: Vector3 in tries:
		var land: = body.predict_throw(t, arm)
		if land == Vector3.INF:
			continue


		if _blast_spares_friends(land) and (old_throwback or _no_mate_within(land, Grenade.BLAST)):
			return t
	return Vector3.INF



func _no_mate_within(at: Vector3, r: float) -> bool:
	if game == null:
		return true
	for s: Soldier in game.near(at, r):
		if s == body or s.dead or s.team != body.team:
			continue
		if TunnelNet.reaches(at, s) and s.global_position.distance_to(at) < r:
			return false
	return true









func _blast_reaches(at: Vector3) -> bool:
	var space: = body.get_world_3d().direct_space_state




	var t0: int = game._prof_begin()
	_clear_query.from = at
	_clear_query.to = body.chest_position()
	_clear_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
	_clear_query.collide_with_areas = false
	_clear_query.collide_with_bodies = true
	var open: = space.intersect_ray(_clear_query).is_empty()
	game._prof_end(&"rays", t0)
	return open













func _sight_armour() -> Vehicle:
	if game == null:
		return null
	var here: = HullWord.eye(self)








	if attack_hull != null and is_instance_valid(attack_hull)\
	and not attack_hull.dead and attack_hull.team != body.team\
	and _sees_hull(here, attack_hull):
		return attack_hull
	var best: Vehicle = null
	var best_d: = INF
	var best_soft: = true


	if _wall and below:
		return null
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team == body.team:
			continue
		var d: = body.global_position.distance_to(v.global_position)




		if d > ARMOUR_SIGHT * roof_k:
			continue

		if d > AMBUSH_SPRING and _waiting():
			continue
		var soft: bool = v.is_soft_skin()






		if best != null:
			if soft and not best_soft:
				continue
			if soft == best_soft and d >= best_d:
				continue
		if not _sees_hull(here, v):
			continue
		best_d = d
		best_soft = soft
		best = v
	return best













func _sees_hull(from: Vector3, v: Vehicle) -> bool:

	var to: Vector3 = v.global_position + Vector3.UP * (Vehicle.UGV_HULL.AIM_Y if v.kind == Vehicle.Kind.UGV else 1.2)
	var dug: bool = v.hull_down() and not TankPit.old_shelter
	if dug:
		to = Vector3(to.x, v.pit.aim_y(v.kind), to.z)
	_hull_query.from = from
	_hull_query.to = to
	_hull_query.collision_mask = Soldier.LAYER_WORLD
	_hull_query.collide_with_areas = false
	_hull_query.collide_with_bodies = true
	_hull_query.exclude = _body_exclude
	var hit: = body.get_world_3d().direct_space_state.intersect_ray(_hull_query)
	if not (hit.is_empty() or hit.get("collider") == v):
		return false
	if dug and game != null and game.has_method("pit_berm_hit")\
	and game.pit_berm_hit(from, to) != Vector3.INF:
		return false
	return true






func _hunts_armour() -> bool:
	return _armour != null and is_instance_valid(_armour) and not _armour.dead\
	and body.has_rocket() and ( not order_garrison or (HullWord.on and attack_hull == _armour))








static var post_rocket: bool = not UserArgs.args.has("--oldpostrocket")


func _hunts_from_post() -> bool:
	return post_rocket and order_garrison and _armour != null and is_instance_valid(_armour)\
	and not _armour.dead and body.has_rocket()















func _armour_exposed() -> bool:
	if _armour == null or not is_instance_valid(_armour) or _armour.dead:
		return false
	var reach: float = _armour.weapon_range()
	var d: = body.global_position.distance_to(_armour.global_position)
	return d < reach and d > 1.0









func _armour_hunt_point() -> Vector3:
	if _armour == null or not is_instance_valid(_armour):
		return Vector3.INF
	var tail: = _armour.global_transform.basis.z
	tail.y = 0.0
	if tail.length_squared() < 0.01:
		return Vector3.INF
	tail = tail.normalized()



	var side: = Vector3( - tail.z, 0.0, tail.x) * (1.0 if _hunt_side else -1.0)
	var want: Vector3 = _armour.global_position\
	+ (tail * 0.86 + side * 0.5).normalized() * ARMOUR_STANDOFF
	if map != null and map.covers(want):
		var c: = map.nearest_free(want)
		var w: = map.fine_to_world(c.x, c.y)
		return Vector3(w.x, 0.0, w.z)
	return Vector3(want.x, 0.0, want.z)





var _hunt_side: = false










func _armour_shot_worth_it(from: Vector3) -> bool:
	if _armour == null or not is_instance_valid(_armour):
		return false

	if HullWord.on and attack_hull == _armour:
		return true
	if _armour.facing_of(from) >= ARMOUR_WANT_REAR:
		return true
	if not _armour.is_tank():
		return true
	if body.global_position.distance_to(_armour.global_position) < ARMOUR_POINT_BLANK:
		return true
	return _armour_hunt > ARMOUR_PATIENCE





func hunting_armour() -> bool:
	return _hunts_armour()



func _armour_shot() -> bool:
	if body.throwing or body.firing_rpg or body.salvaging or body.reloading:
		return false

	if _obeying():
		return false
	if state == State.DOWNED or state == State.DEAD:
		return false
	var at: = _armour_aim()
	if at == Vector3.INF:
		return false
	_rpg_cd = _rpg_cooldown(true)
	_armour_hunt = 0.0
	body.halt()
	body.face(_flat_dir(body.global_position, at))
	if not body.start_rocket(at):
		return false
	_track_armour(at)
	return true




func _track_armour(at: Vector3, next: = false) -> void :
	if _armour == null or not is_instance_valid(_armour):
		return
	var dy: = at.y - _armour.global_position.y
	if next:
		body.rpg_track_next(_armour, dy)
	else:
		body.rpg_track(_armour, dy)















func _think_wall_shot() -> bool:
	if attack_wall == null or body.dead or body.downed:
		return false
	if body.firing_rpg:
		return true
	if attack_wall is StructureDamage.Target:
		return _think_structure_shot()
	if body.throwing or _rpg_cd > 0.0:
		return false
	var at: = _wall_aim()
	if at != Vector3.INF:


		_rpg_cd = randf_range(RPG_COOLDOWN_LO, RPG_COOLDOWN_HI) * 0.5
		body.face(_flat_dir(body.global_position, at))
		if body.start_rocket(at):
			return true



	_wall_approach_t -= think_dt
	if _wall_approach_t <= 0.0 and not body.is_moving():
		_approach_wall()
	return false








func _wall_aim(from: = Vector3.INF) -> Vector3:
	if attack_wall == null or not attack_wall.standing() or not body.has_rocket():
		return Vector3.INF
	var here: = body.eye_position() if from == Vector3.INF else from
	var at: Vector3 = attack_wall.aim_point(here)
	var d: = here.distance_to(at)
	if d < WALL_SHOT_MIN or d > WALL_SHOT_MAX:
		return Vector3.INF
	var space: = body.get_world_3d().direct_space_state
	_rocket_query.from = here

	_rocket_query.to = at + (at - here).normalized() * 0.6
	_rocket_query.collision_mask = Soldier.LAYER_WORLD
	_rocket_query.collide_with_areas = false
	_rocket_query.collide_with_bodies = true
	var hit: = space.intersect_ray(_rocket_query)
	if hit.is_empty() or Vector3(hit.get("position", at)).distance_to(at) > 1.4:
		return Vector3.INF
	if not _blast_spares_friends(at) or not _lane_spares_friends(here, at):
		return Vector3.INF
	return at










func _approach_wall() -> void :
	_wall_approach_t = WALL_REAPPROACH
	if attack_wall == null or not attack_wall.standing():
		return
	var here: = body.global_position
	var at: Vector3 = attack_wall.aim_point(here)
	if attack_wall is StructureDamage.Target:


		if _structure_rifle_aim() != Vector3.INF or _wall_aim() != Vector3.INF:
			return
		var out: Vector3 = at - attack_wall.centre()
		out.y = 0.0
		if out.length_squared() < 0.0001:
			out = here - attack_wall.centre()
			out.y = 0.0
		out = out.normalized() if out.length_squared() > 0.0001 else Vector3.FORWARD
		var post: = Vector3(at.x, 0.0, at.z) + out * STRUCT_STAND
		if map != null and map.is_solid_world(post):
			var fc: = map.nearest_free(post)
			var fq: = map.fine_to_world(fc.x, fc.y)
			post = Vector3(fq.x, 0.0, fq.z)
		_wall_issuing = true
		take_order(post)
		_wall_issuing = false
		return
	var d: = Vector2(here.x - at.x, here.z - at.z).length()
	if d >= WALL_SHOT_MIN + 1.0 and d <= WALL_SHOT_MAX - 2.0\
	and _wall_aim() != Vector3.INF:
		return
	var mid: Vector3 = attack_wall.centre()
	var n: Vector3 = at - mid
	n.y = 0.0
	n = n.normalized() if n.length_squared() > 0.0001 else Vector3.FORWARD
	var lateral: = here - mid
	lateral.y = 0.0
	lateral -= n * lateral.dot(n)
	var stand: = mid + n * WALL_STAND + lateral.limit_length(6.0)
	if map != null and map.is_solid_world(stand):
		var c: = map.nearest_free(stand)
		var q: = map.fine_to_world(c.x, c.y)
		stand = Vector3(q.x, 0.0, q.z)
	_wall_issuing = true
	take_order(stand)
	_wall_issuing = false





func _think_structure_shot() -> bool:
	if body.throwing:
		return false
	if _rpg_cd <= 0.0 and body.has_rocket():
		var at: = _wall_aim()
		if at != Vector3.INF:
			_rpg_cd = randf_range(RPG_COOLDOWN_LO, RPG_COOLDOWN_HI) * 0.5
			body.face(_flat_dir(body.global_position, at))
			if body.start_rocket(at):
				return true
	var aim: = _structure_rifle_aim()
	if aim != Vector3.INF:
		body.face(_flat_dir(body.global_position, aim))
		body.aim(aim, think_dt, true)
		if body.can_fire():
			body.fire_at(aim, 1.15)
			(attack_wall as StructureDamage.Target).chip(STRUCT_RIFLE_DAMAGE)
			TickCrew.count(struct_rounds, body.team)
		elif body.needs_reload():
			body.start_reload()
		return true
	_wall_approach_t -= think_dt
	if _wall_approach_t <= 0.0 and not body.is_moving():
		_approach_wall()
	return false





func _structure_rifle_aim() -> Vector3:
	if not (attack_wall is StructureDamage.Target) or not attack_wall.standing():
		return Vector3.INF
	var here: = body.eye_position()
	var at: Vector3 = attack_wall.aim_point(here)
	var d: = here.distance_to(at)
	if d < STRUCT_SHOT_MIN or d > STRUCT_SHOT_MAX:
		return Vector3.INF
	var space: = body.get_world_3d().direct_space_state







	_rocket_query.from = here
	_rocket_query.to = at + (at - here).normalized() * STRUCT_RAY_ON
	_rocket_query.collision_mask = Soldier.LAYER_WORLD
	_rocket_query.collide_with_areas = false
	_rocket_query.collide_with_bodies = true
	var hit: = space.intersect_ray(_rocket_query)
	if hit.is_empty():
		return Vector3.INF
	var struck: Vector3 = hit.get("position", at)
	if not (attack_wall as StructureDamage.Target).footprint_has(struck, 1.0):
		return Vector3.INF
	if not _lane_spares_friends(here, struck):
		return Vector3.INF
	return struck








func _look_for_structure() -> void :
	if attack_wall != null or attacking() or has_order() or has_target():
		return
	if squad == null or squad.player or body == null or body.game == null:
		return
	_struct_look_t -= think_dt
	if _struct_look_t > 0.0:
		return
	_struct_look_t = STRUCT_LOOK
	var t: = StructureDamage.nearest(body.game, body.global_position, body.team, 
		STRUCT_SHOT_MAX)
	if t == null:
		return


	if struct_take_on and _base_is_walked_into(t):
		return


	var obj: Vector3 = squad.objective
	if not obj.is_finite():
		return
	var skin: Vector3 = t.aim_point(obj)
	if Vector2(skin.x - obj.x, skin.z - obj.z).length() > STRUCT_OBJECTIVE_NEAR:
		return
	if attack(t):
		_struct_auto = true






func _base_is_walked_into(t: StructureDamage.Target) -> bool:
	if not (t.host is Fob):
		return false
	var f: Fob = t.host as Fob
	if not f.built or f.post or f.invulnerable:
		return false
	if game == null:
		return false
	var c = game.get("rts_commander")
	if c == null:
		return false
	var eb = c.get("empty_base")
	return eb != null and bool(eb.live(body.team))




func _struct_section_gone() -> bool:
	if squad == null or not is_instance_valid(squad) or not (attack_wall is StructureDamage.Target):
		return false
	var obj: Vector3 = squad.objective
	if not obj.is_finite():
		return false
	var skin: Vector3 = (attack_wall as StructureDamage.Target).aim_point(obj)
	return Vector2(skin.x - obj.x, skin.z - obj.z).length() > STRUCT_OBJECTIVE_FAR
















func _rocket_aim(from: = Vector3.INF) -> Vector3:
	if not body.has_rocket() or body.throwing:
		return Vector3.INF



	if not _follow_up_query and (_rpg_cd > 0.0 or body.firing_rpg):
		return Vector3.INF





	if attack_wall != null:
		return _wall_aim(from)




	var hull: = _armour_aim(from)
	_rocket_hull = hull != Vector3.INF
	if hull != Vector3.INF:
		return hull
	if not has_target() or _now() - _target_last_seen() > 5.0:
		return Vector3.INF

	if rpg_choosy and not _player_target() and not _rocket_worth():
		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.rpg_held"):
			rpg_held += 1
		return Vector3.INF
	var here: = body.eye_position() if from == Vector3.INF else from
	var chest: = _target_pos + Vector3.UP * 1.1
	var d: = here.distance_to(chest)
	if d < ROCKET_MIN_RANGE or d > ROCKET_MAX_RANGE:
		return Vector3.INF

	var at: = chest
	var space: = body.get_world_3d().direct_space_state
	_rocket_query.from = here
	_rocket_query.to = chest
	_rocket_query.collision_mask = Soldier.LAYER_WORLD
	_rocket_query.collide_with_areas = false
	_rocket_query.collide_with_bodies = true
	var hit: = space.intersect_ray(_rocket_query)
	if not hit.is_empty():


		var face: Vector3 = hit.position
		if face.distance_to(chest) > Grenade.BLAST * 0.85:
			return Vector3.INF
		if here.distance_to(face) < ROCKET_MIN_RANGE:
			return Vector3.INF
		at = face


	if _roof_in_way(here, at):
		return Vector3.INF



	if not _blast_spares_friends(at):
		return Vector3.INF
	if not _lane_spares_friends(here, at):
		return Vector3.INF
	return at



var _rocket_hull: = false




func _player_target() -> bool:
	return (attack_man != null and is_instance_valid(attack_man) and attack_man == _target)\
	or attack_house != null or attack_hull != null





func _rocket_worth() -> bool:
	var t = _target
	if t == null or not is_instance_valid(t) or not (t is Soldier):
		return false
	if game != null:
		for n in game.nests:
			if is_instance_valid(n) and n.gunner == t:
				return true
	var tb = t.brain
	if tb != null and is_instance_valid(tb) and (tb.order_house != null or tb.order_garrison):
		return true
	var n_near: = 0
	if squad != null and is_instance_valid(squad):
		for id in squad.known:
			var k: Dictionary = squad.known[id]
			var e = k.enemy
			if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
				continue
			if (k.pos as Vector3).distance_to(_target_pos) <= RPG_GROUP_R:
				n_near += 1
				if n_near >= RPG_GROUP:
					return true
	return false




func _rpg_cooldown(hull: bool) -> float:
	if not rpg_choosy or _player_target():
		return randf_range(RPG_COOLDOWN_LO, RPG_COOLDOWN_HI)
	if hull:
		return randf_range(RPG_ARMOUR_LO, RPG_ARMOUR_HI)
	return randf_range(RPG_AUTO_LO, RPG_AUTO_HI)













static var roof_way_on: bool = not UserArgs.args.has("--oldrocketroof")
const ROOF_NEAR_TARGET: = 6.0
const ROOF_WAY_LOW: = 0.5

static var roof_way_held: = 0



func _roof_in_way(from: Vector3, at: Vector3) -> bool:
	if not roof_way_on or body == null or not body.is_inside_tree():
		return false
	var space: = body.get_world_3d().direct_space_state
	for low: float in [0.0, ROOF_WAY_LOW]:
		_rocket_query.from = from + Vector3.DOWN * low
		_rocket_query.to = at + Vector3.DOWN * low
		_rocket_query.collision_mask = Soldier.LAYER_ROOF
		_rocket_query.collide_with_areas = false
		_rocket_query.collide_with_bodies = true
		var hit: = space.intersect_ray(_rocket_query)
		if not hit.is_empty() and (hit.position as Vector3).distance_to(at) > ROOF_NEAR_TARGET:
			if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.roof_way_held"):
				roof_way_held += 1
			return true
	return false












static var release_line_on: bool = not UserArgs.args.has("--oldreleaseline")

static var release_line_held: = 0
static var release_line_roofs: = 0
static var release_line_walls: = 0

static var _release_query: = PhysicsRayQueryParameters3D.new()




func release_line_holds(from: Vector3, at: Vector3, dir: Vector3, exclude: Array) -> bool:
	if not release_line_on or not roof_way_on or body == null or not body.is_inside_tree():
		return false
	var space: = body.get_world_3d().direct_space_state
	var ex: Array[RID] = []
	for r in exclude:
		ex.append(r)
	var q: = _release_query
	q.exclude = ex
	q.collide_with_areas = false
	q.collide_with_bodies = true
	q.collision_mask = Soldier.LAYER_ROOF


	var low: = Vector3.DOWN * ROOF_WAY_LOW
	var lay_end: = from + dir.normalized() * from.distance_to(at)
	for ends: Array in [[from, at], [from + low, at + low], [from - low, at - low], [from, lay_end]]:
		q.from = ends[0]
		q.to = ends[1]
		if not q.from.is_equal_approx(q.to):
			var rh: = space.intersect_ray(q)
			if not rh.is_empty() and (rh.position as Vector3).distance_to(at) > ROOF_NEAR_TARGET:
				release_line_roofs += 1
				release_line_held += 1
				return true

	q.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER
	q.from = from
	q.to = at
	var wh: = space.intersect_ray(q)
	if not wh.is_empty() and (wh.position as Vector3).distance_to(at) > ROOF_NEAR_TARGET:
		var c = wh.get("collider")
		var theirs: bool = is_instance_valid(c) and ((c is Vehicle and (c as Vehicle).team != body.team)
			or (c is Soldier and (c as Soldier).team != body.team))
		if not theirs:
			release_line_walls += 1
			release_line_held += 1
			return true
	return false








func _armour_aim(from: = Vector3.INF) -> Vector3:
	if not _hunts_armour() and not _hunts_from_post():
		return Vector3.INF
	var here: = HullWord.eye(self) if from == Vector3.INF else from

	var at: Vector3 = _armour.global_position + Vector3.UP\
	* (Vehicle.UGV_HULL.AIM_Y if _armour.kind == Vehicle.Kind.UGV else 1.1)

	if _armour.hull_down() and not TankPit.old_shelter:
		at = Vector3(at.x, _armour.pit.aim_y(_armour.kind), at.z)
	var d: = here.distance_to(at)

	var reach: = ARMOUR_SHOT_RANGE * roof_k

	if long_shot_on and d > reach and absf(float(_armour._speed)) < LONG_SHOT_STILL:
		reach = maxf(reach, LONG_SHOT * roof_k)
	if d < ROCKET_MIN_RANGE or d > reach:
		return Vector3.INF
	if not _sees_hull(here, _armour):
		return Vector3.INF
	if not _armour_shot_worth_it(here):
		return Vector3.INF


	at = RPG_LEAD.lead(here, _armour, at)

	if _roof_in_way(here, at):
		return Vector3.INF
	if not _blast_spares_friends(at):
		return Vector3.INF
	if not _lane_spares_friends(here, at):
		return Vector3.INF
	return at











func _try_sally() -> bool:
	if _sally_cd > 0.0 or cp == null or not has_target() or direct_on:
		return false
	if body.throwing or body.firing_rpg or body.reloading or body.salvaging:
		return false


	if body.suppression > SALLY_FEAR or _now() - _last_hurt_at < 2.5:
		return false


	if _target_conf < 0.55:
		return false
	if body.global_position.distance_to(_target_pos) < SALLY_MIN_RANGE:
		return false




	if cp.kind == CoverPoint.Kind.TRENCH or cp.upper:
		return false
	if game != null and game.trench != null\
	and game.trench.contains_point(body.global_position):
		return false



	if has_order() or order_garrison or squad.garrison:
		return false

	var rocket: = body.has_rocket() and _rpg_cd <= 0.0
	if not rocket and not _gunner_would_sally():
		return false

	var spot: = _sally_spot(rocket)
	if spot == Vector3.INF:






		_sally_cd = randf_range(2.0, 4.0)
		return false
	_begin_sally(spot, rocket)
	return true



func _gunner_would_sally() -> bool:
	if body.cls.kind != SoldierClass.Kind.LMG:
		return false


	if body.ammo < body.cls.mag_size * 0.45:
		return false



	var wanted: = squad.wants_suppression(self)
	var blocked: = not _can_engage_from(fight_slot(), _target_pos)
	if not (wanted or blocked):
		return false




	var odds: = 0.1 * aggression + (0.09 if wanted else 0.0)
	return randf() < odds












func _sally_spot(for_rocket: bool) -> Vector3:
	var here: = cp.position




	var first: = Vector3( - cp.normal.z, 0.0, cp.normal.x)
	if cp.kind == CoverPoint.Kind.HIGH and cp.lean_axis.length_squared() > 0.01:
		first = cp.lean_axis
	var dirs: Array[Vector3] = [
		first, 
		- first, 
		(first + cp.normal * 0.6).normalized(), 
		( - first + cp.normal * 0.6).normalized(), 
	]

	var space: = body.get_world_3d().direct_space_state
	var chest: = _target_pos + Vector3.UP * 1.1
	for r: float in SALLY_RINGS:
		for d: Vector3 in dirs:
			var p: = here + d * r
			p.y = here.y
			if map.is_solid_world(p) or not map.walk_clear(here, p):
				continue
			if p.distance_to(_target_pos) < SALLY_MIN_RANGE:
				continue


			var eye: = p + Vector3.UP * CoverPoint.STAND_EYE
			if for_rocket:
				if _rocket_aim(eye) == Vector3.INF:
					continue
			elif not _clear(space, eye, chest):
				continue
			return p
	return Vector3.INF


func _begin_sally(at: Vector3, rocket: bool) -> void :
	_sally_at = at
	_sally_home = cp.position
	_sally_rocket = rocket
	_sally_phase = Sally.OUT
	_sally_t = SALLY_REACH_TIME
	_burst_left = 0
	_burst_pause = 0.0





	_sally_cd = randf_range(SALLY_COOLDOWN_LO, SALLY_COOLDOWN_HI)
	_goto(State.SALLY)
	_sally_run_to(at)





func _sally_run_to(p: Vector3) -> void :
	var run: = PackedVector3Array()
	run.append(p)
	body.follow(run, Soldier.RUN_SPEED)



func _sally_aborts() -> bool:
	return body.suppression > SALLY_FEAR + 0.18\
	or _now() - _last_hurt_at < 0.8\
	or body.throwing


func _think_sally() -> void :


	if _sally_home == Vector3.INF:
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		return

	_sally_t -= think_dt
	match _sally_phase:
		Sally.OUT:
			if _sally_aborts() or not has_target():
				_sally_back()
				return
			if _sally_t <= 0.0:
				_sally_back()
				return


			if body.global_position.distance_to(_sally_at) < 0.7\
			or not body.is_moving():
				_sally_open_up()
		Sally.FIRE:



			if body.firing_rpg:
				return
			if _sally_t <= 0.0 or not has_target() or _sally_aborts()\
			or body.ammo <= 0 or body.reloading:
				_sally_back()
		Sally.BACK:
			var home: = body.global_position.distance_to(_sally_home) < 0.8
			if home or not body.is_moving() or _sally_t <= 0.0:
				_end_sally()



func _sally_open_up() -> void :
	_sally_phase = Sally.FIRE
	body.halt()







	if body.global_position.distance_to(_target_pos) < SALLY_MIN_RANGE:
		_sally_back()
		return
	if _sally_rocket:



		var at: = _rocket_aim()
		if at != Vector3.INF:
			_rpg_cd = _rpg_cooldown(_rocket_hull)
			body.face(_flat_dir(body.global_position, at))
			if body.start_rocket(at):
				if _rocket_hull:
					_track_armour(at)
				_sally_t = Soldier.RPG_TIME + 0.35
				return
		_sally_back()
		return
	_sally_t = randf_range(SALLY_BURST_MIN, SALLY_BURST_MAX)
	_burst_left = _afford_burst(int(randf_range(body.cls.burst_hi, body.cls.burst_hi * 1.7)))
	_burst_pause = 0.0


func _sally_back() -> void :
	if _sally_phase == Sally.BACK:
		return
	_sally_phase = Sally.BACK
	_sally_t = 4.0
	_burst_left = 0
	_sally_cd = randf_range(SALLY_COOLDOWN_LO, SALLY_COOLDOWN_HI)
	_sally_run_to(_sally_home)



func _end_sally() -> void :
	_sally_at = Vector3.INF
	_sally_home = Vector3.INF
	if cp != null and cp.reserved_by == body:
		_goto(State.IN_COVER)


		_peek_cd = randf_range(0.35, 0.9) * patience
		_cover_cd = maxf(_cover_cd, 1.5)
		return


	if not _choose_cover(true, false, true) and state == State.SALLY:
		_goto(State.ADVANCE)
		_advance_hold = 0.0








func _grenade_aim() -> Vector3:


	if _now() - fire_team_t < 1.6:
		return Vector3.INF


	if direct_on or body.nades_ready() <= 0 or body.throwing or _nade_cd > 0.0:
		return Vector3.INF





















	if trench_fight() and _nade_reaches_trench():
		var at: = Vector3(cqb_at.x, cqb_at.y, cqb_at.z)
		var drop: = body.predict_throw(at)
		if drop != Vector3.INF\
		and drop.distance_to(at) <= Grenade.THROW_ACCURACY\
		and _blast_spares_friends(drop, true):
			return at
		return Vector3.INF

	if not has_target():
		return Vector3.INF
	if target_visible() and _live_shot(_target_pos):
		return Vector3.INF
	if _now() - _target_last_seen() > 4.0:
		return Vector3.INF



	var lead: = body.global_position.lerp(_target_pos, 0.92)
	var aim: = Vector3(lead.x, _target_pos.y, lead.z)

	var land: = body.predict_throw(aim)
	if land == Vector3.INF:
		return Vector3.INF
	if land.distance_to(aim) > Grenade.THROW_ACCURACY:
		return Vector3.INF




	if land.distance_to(_target_pos) > Grenade.LETHAL + 1.5:
		return Vector3.INF
	if not _blast_spares_friends(land):
		return Vector3.INF
	return aim








func _nade_reaches_trench() -> bool:
	return body.global_position.distance_to(cqb_at) > TRENCH_NADE_MIN














const PERC_RAYS: = 12
const MASS_PERC_RAYS: = 8

















const PERC_SCAN: = 20
const MASS_PERC_SCAN: = 13




const MASS_RADIO_SCAN: = 24










const MAX_CONTACTS: = 28





const PERC_STALE: = 3.0 / PERCEPTION_HZ
const MASS_PERC_STALE: = 1.1


func _perceive() -> void :

	if PerfLab.no_sight:
		return
	var now: = _now()

	var space: PhysicsDirectSpaceState3D = TickCrew.look_space if TickCrew.look_space != null\
	else body.get_world_3d().direct_space_state


	var eye: Vector3 = LOOK_OVER.eye(self)


	var facing: = body.sight_facing()


	var close_aware: float = CQB_HOME.aware_r(self, CLOSE_AWARENESS)
	var budget: = MASS_PERC_RAYS if _large_battle_ai() else PERC_RAYS














	roof_k = ROOF_REACH.reach_k(body) if body.global_position.y >= ROOF_REACH.LOW_ROOF else 1.0
	var sight: float = body.cls.sight_range * TRENCH_REST.reach_k(body) * roof_k
	var all: Array = game.enemies_near_into(body.team, body.global_position, 
		sight, _perc_candidates)



	var far_seen: Dictionary = SCOUT_DRONE.far_seen(body)
	var far_r: float = sight
	if not far_seen.is_empty():
		far_r = maxf(sight, SCOUT_DRONE.RIFLE_REACH)
		SCOUT_DRONE.add_far(body, far_r, far_seen, all)


	if not HATCH_GUNNER.live.is_empty():
		HATCH_GUNNER.offer(body.team, body.global_position, sight, all)
	var n: = all.size()
	if n == 0:
		_forget_unseen(now)
		_pick_target(now)
		return










	_perc_order.clear()
	_perc_queued.clear()
	var order: Array[Soldier] = _perc_order
	var queued: Dictionary = _perc_queued
	for id in contacts:
		var c0: Contact = contacts[id]
		if not c0.visible or c0.enemy == null or not is_instance_valid(c0.enemy):
			continue
		if c0.enemy.dead or c0.enemy.downed or c0.enemy.surrendered:
			continue
		order.append(c0.enemy)
		queued[id] = true
	var scan: = mini(n, MASS_PERC_SCAN if _large_battle_ai() else PERC_SCAN)
	for k in scan:
		var e: Soldier = all[(_perc_cursor + k) % n]


		if e.dead or e.downed or e.surrendered:
			continue
		var eid: = e.get_instance_id()
		if queued.has(eid):
			continue
		order.append(e)
		queued[eid] = true
	_perc_cursor = (_perc_cursor + maxi(1, scan)) % n


	var dark_r: = NightSight.dark_reach(body.cls.kind, sight)

	for e: Soldier in order:








		if e.stowed() or (_wall and e.below != below):
			var c_in: Contact = contacts.get(e.get_instance_id())
			if c_in != null:
				c_in.visible = false
			continue
		var c: Contact = contacts.get(e.get_instance_id())






		if c == null and not late_contacts:
			c = _contact_for(e)

		var seen: = false




		var to: Vector3 = e.chest_pt - eye
		var dist: float = to.length()








		if (dist < sight or (dist < far_r and far_seen.has(e.get_instance_id())))\
		and (dist < dark_r or NightSight.shown(e))\
		and not (e.concealed and dist > e.spot_r):
			var dir: Vector3 = to / dist
			if dist < close_aware or facing.dot(dir) > FOV_COS:
				if budget <= 0:
					continue
				budget -= 1








				if not game.smoke_blocks(eye, e.chest_pt):
					if _clear(space, eye, e.chest_pt)\
					or _clear(space, eye, e.eye_pt):
						seen = true
		elif c != null and c.visible:
			c.visible = false

		if seen:






			var in_phase: = TickCrew.phase
			if in_phase:
				_seen_now.append(e)
				_seen_at.append(e.global_position)
			else:
				e.seen_t = now
				if e.concealed:
					e.give_away()
			if c == null:
				c = _contact_for(e)
			if not c.visible and now - c.last_seen > 1.5:
				c.first_seen = now
			c.visible = true
			c.last_seen = now
			c.last_pos = e.global_position
			c.from_radio = false
			if now - c.first_seen >= reaction * react_k:
				if not c.actionable:
					c.actionable = true
			if not in_phase:
				squad.report_contact(e, e.global_position, now, self)
		elif c != null:
			c.visible = false

	if not _seen_now.is_empty():
		TickCrew.note(_land_seen.bind(_seen_now.duplicate(), _seen_at.duplicate(), now))
		_seen_now.clear()
		_seen_at.clear()






	_forget_unseen(now)
	for e_id in contacts:
		if squad.known.has(e_id):
			_merge_radio_contact(e_id, squad.known[e_id], now, false)

	var radio_ids: Array[int] = squad.contact_ids()
	var radio_n: = radio_ids.size()
	var radio_scan: = radio_n
	if _large_battle_ai():
		radio_scan = mini(radio_n, MASS_RADIO_SCAN)
	var replace_id: = -1
	var replace_time: = INF
	if contacts.size() >= MAX_CONTACTS:
		for e_id in contacts:
			var held: Contact = contacts[e_id]
			if not held.visible and held.last_seen < replace_time:
				replace_time = held.last_seen
				replace_id = e_id
	if radio_n > 0:
		var radio_base: = (_radio_cursor + body.get_instance_id()) % radio_n
		for i in radio_scan:
			var e_id: int = radio_ids[(radio_base + i) % radio_n]
			if contacts.has(e_id) or not squad.known.has(e_id):
				continue
			var k: Dictionary = squad.known[e_id]
			var room: = contacts.size() < MAX_CONTACTS



			if not room and replace_id >= 0 and float(k.time) > replace_time:
				contacts.erase(replace_id)
				replace_id = -1
				room = true
			if room:
				_merge_radio_contact(e_id, k, now, true)
		_radio_cursor = (_radio_cursor + maxi(radio_scan, 1)) % radio_n

	_forget_unseen(now)
	_pick_target(now)



static var late_contacts: = not UserArgs.args.has("--oldcontactmake")



func _contact_for(e: Soldier) -> Contact:
	var c: = Contact.new()
	if TickCrew.phase and TickCrew.audit > 0:
		TickCrew.mine(c)
	c.enemy = e
	contacts[e.get_instance_id()] = c
	return c



var _seen_now: Array = []

var _seen_at: = PackedVector3Array()




func _land_seen(list: Array, places: PackedVector3Array, now: float) -> void :
	var sq_ok: = squad != null and is_instance_valid(squad)
	for i in list.size():
		var e = list[i]
		if is_instance_valid(e):
			e.seen_t = now
			if e.concealed:
				e.give_away()
			if sq_ok:
				squad.report_contact(e, places[i], now, self)




func _merge_radio_contact(e_id: int, k: Dictionary, now: float, 
		allow_new: bool) -> bool:
	var c: Contact = contacts.get(e_id)





	if not is_instance_valid(k.enemy) or (_wall and k.enemy.below != below):
		return false
	var e: Soldier = k.enemy
	if c == null:
		if not allow_new:
			return false
		if e.dead or e.downed:
			return false
		c = Contact.new()
		if TickCrew.phase and TickCrew.audit > 0:
			TickCrew.mine(c)
		c.enemy = e
		c.first_seen = k.time
		contacts[e_id] = c
	if not c.visible and float(k.time) > c.last_seen:
		c.last_seen = k.time
		c.last_pos = k.pos
		c.from_radio = true
		if now - c.first_seen >= reaction * react_k:
			c.actionable = true
	return true


















func _forget_unseen(now: float) -> void :
	var stale: Array = []
	for id in contacts:
		var c: Contact = contacts[id]
		if c.enemy == null or not is_instance_valid(c.enemy):
			stale.append(id)
			continue


		var visible_stale: = MASS_PERC_STALE if _large_battle_ai() else PERC_STALE
		if c.visible and c.last_seen < now - visible_stale:
			c.visible = false
		if now - c.last_seen > MEMORY_TIME * 2.0:
			stale.append(id)
	for id in stale:
		contacts.erase(id)




	if contacts.size() > MAX_CONTACTS:
		var by_age: Array = []
		for id in contacts:
			var c: Contact = contacts[id]
			if c.visible:
				continue
			by_age.append([c.last_seen, id])
		by_age.sort_custom( func(a, b): return a[0] < b[0])
		var drop: int = mini(contacts.size() - MAX_CONTACTS, by_age.size())
		for i in drop:
			contacts.erase(by_age[i][1])


func _pick_target(now: float) -> void :
	var best: Contact = null
	var best_score: = -1000000000.0
	for id in contacts:
		var c: Contact = contacts[id]
		if c.enemy == null or c.enemy.dead or c.enemy.downed or not c.actionable:
			continue

		if _wall and c.enemy.below != below:
			continue





		if c.enemy.in_melee:
			continue




		if c.enemy.surrendered:
			continue
		var conf: = c.confidence(now)
		if conf < 0.12:
			continue
		var d: = body.global_position.distance_to(c.last_pos)



		if fire_reach < 0.999 and d > body.cls.sight_range * fire_reach * roof_k\
		and not (attack_man != null and c.enemy == attack_man)\
		and not (c.enemy.aiming\
		and c.enemy.aim_point.distance_to(body.global_position) < 3.0):
			continue



		if d > AMBUSH_SPRING and _waiting()\
		and not (attack_man != null and c.enemy == attack_man)\
		and not (c.enemy.aiming\
		and c.enemy.aim_point.distance_to(body.global_position) < 3.0):
			continue


		if body.recon_team != null and RECON_STEALTH.skips(self, c.enemy, d):
			continue
		var score: = conf * 3.0 - d * 0.045
		if c.visible:
			score += 2.2





			if d < CLOSE_PICK and ProneTactics.close_on:
				score += (CLOSE_PICK - d) * 0.2

		if c.enemy.aiming and c.enemy.aim_point.distance_to(body.global_position) < 3.0:
			score += 1.8
		if c.enemy.hp < 35.0:
			score += 0.5

		if squad.focus != null and c.enemy == squad.focus:
			score += 0.7




		if attack_man != null and c.enemy == attack_man:
			score += ATTACK_WEIGHT

		if fof_at != Vector3.INF and DIRECT_STANCE.in_field(self, c.last_pos):
			score += DIRECT_STANCE.FIELD_WEIGHT





		if c.enemy == _target:
			score += 1.6
		if score > best_score:
			best_score = score
			best = c

	if best == null:
		_target = null
		_target_conf = 0.0
		return


	if _waiting():
		_spring()
	_target = best.enemy
	_target_pos = best.last_pos if not best.visible else best.enemy.global_position
	_target_conf = best.confidence(now)


func has_target() -> bool:
	return _target != null and not _target.dead and _target_conf > 0.12










func target_point() -> Vector3:
	return _target_pos


func target_visible() -> bool:
	if _target == null:
		return false
	var c: Contact = contacts.get(_target.get_instance_id())
	return c != null and c.visible


func _target_last_seen() -> float:
	if _target == null:
		return -999.0
	var c: Contact = contacts.get(_target.get_instance_id())
	return c.last_seen if c != null else -999.0






func on_blast_near(at: Vector3, d: float, radius: float) -> void :
	if net_stub:
		return
	if prone_ai == null and body.prone != null and ProneTactics.enabled:
		prone_ai = ProneTactics.new(self)
	if prone_ai != null:
		prone_ai.on_blast(at, d, radius)


func _think() -> void :




	_update_ammo_band()


	AMMO_ORDERS.sync(self)





	_tick_attack()



	_ambush_tick()













	_armour = _sight_armour()


	if _armour != null and _waiting():
		_spring()



	if body.cls.shoots_aircraft and Vehicle.aa_on:
		_air_hull = _sight_aircraft() if not _waiting() else null



	_scan_trench_contact()



	_look_ahead()

	_tick_wedge()
	if _hunts_armour() or _hunts_from_post():
		_armour_hunt += think_dt
	else:
		_armour_hunt = 0.0











	if has_order() and cp != null and cp.carrier != null\
	and ( not hull_order_on or (_order_carrier != null and is_instance_valid(_order_carrier)
			and cp.carrier == _order_carrier)):
		order_at = cp.position





	elif hull_order_on and has_order() and not _obeying() and cp != null\
	and cp == _hull_slot and cp.carrier != null\
	and Vector2(cp.position.x - _hull_slot_at.x, cp.position.z - _hull_slot_at.z).length()\
	> order_radius:
		if cp.reserved_by == body:
			cp.reserved_by = null
			cp.last_released_at = _now()
		cp = null
		_hull_slot = null
		_hull_slot_at = Vector3.INF
		_why = "hull-gone"
		if state == State.IN_COVER or state == State.PEEK or state == State.MOVE_TO_COVER:
			_goto(State.ADVANCE)
			_advance_hold = 0.0

	objective = order_at if has_order() else squad.objective


	if order_direct:
		_tick_direct()


	if direct_on and direct_job != null and direct_op != null:
		direct_op.pulse()
	if direct_job != null and DIRECT.think_job(self):
		return

	if direct_on:
		DIRECT_STANCE.tick(self)

		if direct_op != null and direct_op.think(self):
			return
		if DIRECT.leash_tick(self):
			return




	if _think_wall_shot():
		return
	_look_for_structure()







	if body.drone_op != null and is_instance_valid(body.drone_op) and has_target()\
	and not (order_fights and _obeying()):
		body.drone_op.attack_automatically(_target_pos, _target_conf)









	if _hunts_armour() and not has_order()\
	and not _armour_shot_worth_it(body.eye_position()):
		var round_the_back: = _armour_hunt_point()
		if round_the_back != Vector3.INF:
			objective = round_the_back







	if cp != null and not cp.is_valid():
		cp = null
		_cover_cd = 0.0
		if state == State.IN_COVER or state == State.PEEK\
		or state == State.MOVE_TO_COVER or state == State.REPOSITION:
			_goto(State.ADVANCE)
			_advance_hold = 0.0





	if state == State.DIG and not can_dig():
		stop_digging()














	var casualty = squad.my_casualty(self)
	if casualty != null and not rescue_in_range(casualty.body.global_position):
		casualty = null
	if casualty != null:


		body.hand_up_clear()



		if ROPE_RESCUE.enabled and ROPE_RESCUE.end_fix:
			var rope_was = ROPE_RESCUE.job_of(self)
			if rope_was != null:
				ROPE_RESCUE.leave(self, rope_was, "the thrower sent for a casualty")
				body.rope_stop()
		if state != State.RESCUE_GO and state != State.RESCUE_DRAG\
		and state != State.RESCUE_HEAL:
			cover.release_all_for(body)
			cp = null
			_goto(State.RESCUE_GO)
			_rescue_close_at = -1
			_path_to(_rescue_goal(casualty.body), Soldier.RUN_SPEED)
		_think_rescue(casualty)
		return
	elif state == State.RESCUE_GO or state == State.RESCUE_DRAG\
	or state == State.RESCUE_HEAL:
		_goto(State.ADVANCE)
		_advance_hold = 0.0






	var rope_job = ROPE_RESCUE.job_of(self) if ROPE_RESCUE.enabled else null
	if rope_job != null and is_instance_valid(rope_job.c)\
	and not rescue_in_range(rope_job.c.body.global_position):
		ROPE_RESCUE.leave(self, rope_job)
		rope_job = null
	if rope_job != null:
		body.hand_up_clear()
		if state != State.ROPE:
			cover.release_all_for(body)
			cp = null
			_goto(State.ROPE)
		ROPE_RESCUE.think(self, rope_job)
		return
	elif state == State.ROPE:
		body.rope_stop()
		_goto(State.ADVANCE)
		_advance_hold = 0.0











	var walk_out = squad.my_escort_of(self)
	if walk_out != null and not rescue_in_range(walk_out.body.global_position):
		walk_out = null
	if walk_out != null:
		body.hand_up_clear()
		if state != State.ESCORT:
			cover.release_all_for(body)
			cp = null
			_goto(State.ESCORT)
		_think_escort(walk_out)
		return
	elif state == State.ESCORT:
		_goto(State.ADVANCE)
		_advance_hold = 0.0




	if hull_walk != null and HULL_WALK.holds(self):
		body.hand_up_clear()
		if state != State.HULL_WALK:
			cover.release_all_for(body)
			cp = null
			_why = "with the hull"
			_goto(State.HULL_WALK)
		HULL_WALK.think(self)
		return
	elif state == State.HULL_WALK:
		_goto(State.ADVANCE)
		_advance_hold = 0.0


	if _think_hand_up():
		return

	if _think_meet():
		return














	if cqb_kick_to != Vector3.INF and not direct_on and not body.is_prone():
		if state != State.ADVANCE:
			if cp != null and cp.reserved_by == body:
				cp.reserved_by = null
				cp.last_released_at = _now()
			cp = null
			_why = "the kick"
			_goto(State.ADVANCE)
		_advance_hold = 0.0
		if _path_pending_dest == Vector3.INF and ( not body.is_moving()\
		or _path_goal == Vector3.INF or _path_goal.distance_to(cqb_kick_to) > 0.3):
			_force_repath = true
			_path_to(cqb_kick_to, Soldier.WALK_SPEED)
		return
	var frame_run: bool = frame_run_on and frame_walk_on and peek_post != Vector3.INF and has_target()\
	and Squad.wall_stack_on and squad != null and is_instance_valid(squad) and squad.block_clear == null\
	and direct_op == null and not direct_on and not body.is_prone() and _frame_far()
	if frame_walk_on and peek_post != Vector3.INF and direct_op == null and not direct_on\
	and (frame_run or POST_KEEP.frame(self) or not (has_target() and target_visible())) and not body.is_prone():
		var frame_far: = _frame_far()
		if state != State.ADVANCE:
			if cp != null and cp.reserved_by == body:
				cp.reserved_by = null
				cp.last_released_at = _now()
			cp = null
			_why = "to the frame"
			_goto(State.ADVANCE)
		_advance_hold = 0.0
		if frame_far:
			if _path_pending_dest == Vector3.INF and ( not body.is_moving()\
			or _path_goal == Vector3.INF or _path_goal.distance_to(peek_post) > 0.5):
				_force_repath = true
				_path_to(peek_post, Soldier.RUN_SPEED)
		elif body.is_moving() and not body.keeping_station() and body.move_speed > Soldier.STRAFE_SPEED + 0.1:
			body.halt()
		return





	var to_file: bool = stack_at != Vector3.INF and has_target() and Squad.wall_stack_on and not body.is_prone()\
	and squad != null and is_instance_valid(squad) and squad.block_clear == null\
	and Vector2(stack_at.x - body.global_position.x, stack_at.z - body.global_position.z).length() > 1.1
	if stack_at != Vector3.INF and ( not has_target() or to_file or POST_KEEP.file(self)) and not direct_on:
		var here: = body.global_position
		if to_file and state != State.ADVANCE:
			if cp != null and cp.reserved_by == body:
				cp.reserved_by = null
				cp.last_released_at = _now()
			cp = null
			_why = "to the file"
			_goto(State.ADVANCE)
			_advance_hold = 0.0
		if Vector2(stack_at.x - here.x, stack_at.z - here.z).length() > 0.9\
		and _path_pending_dest == Vector3.INF and ( not body.is_moving()\
		or _path_goal == Vector3.INF or _path_goal.distance_to(stack_at) > 0.5):
			_force_repath = true
			_path_to(stack_at, Soldier.RUN_SPEED)
		return





	if prone_ai == null and body.prone != null and ProneTactics.enabled:
		prone_ai = ProneTactics.new(self)
	if prone_ai != null and prone_ai.think():
		return




	if _grab_underfoot():
		return




	if not has_order() and _think_scavenge():
		return




	if _think_ammo():
		return




	if _think_hull_errand():
		return











	if _armour_shot():
		return







	if not has_order() and squad.order_of(self) == Squad.Order.MANOEUVRE\
	and squad.plan == Squad.Plan.FLANK:
		_think_manoeuvre()
		return
	if state == State.MANOEUVRE:
		_goto(State.ADVANCE)



	_mnv_pinned = false
	_mnv_was_pinned = false
	_mnv_arrived = false
	_mnv_was_bumped = false




	if state == State.DIG and _think_dig():
		return


	if (_dodge_back != null or _dodge_nade != null) and _resume_dodge():
		return

	match state:
		State.ADVANCE: _think_advance()
		State.MOVE_TO_COVER: _think_move_to_cover()
		State.IN_COVER: _think_in_cover()
		State.PEEK: _think_peek()
		State.REPOSITION: _think_move_to_cover()
		State.LAST_STAND: _think_last_stand()
		State.MANOEUVRE: _think_manoeuvre()
		State.WITHDRAW: _think_withdraw()
		State.SALLY: _think_sally()



















static var old_hire_on_move: bool = UserArgs.args.has("--oldhireonmove")


func can_dig() -> bool:
	if net_stub or body.dead or body.downed or body.blast_helpless():
		return false






	if body.stowed() or suspended:
		return false


	if body.recon_team != null:
		return false
	if body.throwing or body.firing_rpg or body.salvaging:
		return false

	if gun_walk != null and is_instance_valid(gun_walk) and gun_walk.get("walker") == body:
		return false

	if build_ordered and not BuildUnderFire.gives_way(self, _now() - _last_hurt_at < BuildUnderFire.HURT_S
			or body.suppression > FEAR_STOOP):
		return true
	if build_ordered and BuildUnderFire.on:
		return false
	if has_target() or direct_on:
		return false



	if _obeying() and not old_hire_on_move\
	and body.global_position.distance_to(order_at) > ORDER_ARRIVE:
		return false


	if squad != null and squad.marching():
		return false




	if squad != null and squad.drill != null and squad.drill.marching():
		return false





	var under_fire: = _now() - _last_hurt_at < 5.0\
	or body.suppression > FEAR_STOOP
	if under_fire and not _sheltered_dig_available():
		return false
	if squad != null and squad.my_casualty(self) != null:
		return false
	match state:
		State.RESCUE_GO, State.RESCUE_DRAG, State.RESCUE_HEAL, \
		State.RESUPPLY, State.FETCH_CRATE, State.SCAVENGE, State.DRAW_AMMO, \
		State.DEPLOY_CRATE, State.SALLY, State.WITHDRAW, State.LAST_STAND, \
		State.CREW_UP, State.REPAIR, State.ROPE, State.HULL_WALK:
			return false

	if body.ammo <= 0 and body.spare_mags <= 0:
		return false
	return true





func _sheltered_dig_available() -> bool:
	var t = game.trench if game != null else null
	if t == null:
		return false
	if dig_cell != NO_CELL and t.can_dig_from_inside(dig_cell, body.global_position):
		return true
	for c: Vector2i in t.works:
		if int(t.works[c].get("team", -1)) == body.team\
		and dig_in_range(t.centre_of(c))\
		and t.can_dig_from_inside(c, body.global_position):
			return true
	return false















func in_danger() -> bool:
	if has_target():
		return true
	if _now() - _last_hurt_at < DANGER_MEMORY:
		return true
	if body.suppression > DANGER_SUPPRESSION:
		return true

	if far_dir != Vector3.ZERO and FAR_FIRE.fresh(self):
		return true



	return _now() - _heard_at < DANGER_HEARD



















static var OLD_HOUSE_DIG: bool = UserArgs.args.has("--oldhousedig")


func dig_in_range(at: Vector3) -> bool:
	if not has_order():





		if squad != null and not squad.player and squad.there()\
		and Vector2(at.x - squad.cmd_at.x, at.z - squad.cmd_at.z).length()\
		> Squad.CAPTURE_CLOSE:
			return false
		return _dig_worth_the_detour(at)






	if TunnelNet.under_deck(at) != TunnelNet.under_deck(order_at):


		var below_work: bool = not TunnelNet.under_deck(at) and game != null\
		and game.trench != null and game.get("tunnels") != null\
		and game.tunnels.dig_from_below(game.trench.cell_of(at))
		if not below_work:
			return false




	if holds_a_house() and not build_ordered and not OLD_HOUSE_DIG and game != null and game.has_method("human_team")\
	and game.human_team(body.team):
		return false
	return at.distance_to(order_at) < order_radius + ORDER_SLACK



































func rescue_in_range(at: Vector3) -> bool:
	if direct_on:
		return false
	if not has_order():
		return true




	if Squad.order_veto:
		return false






	if squad != null and is_instance_valid(squad) and squad.force_rescue:
		return true




	if _obeying():
		return false





	if defending():
		return _holds_reach(at, DEFEND_RESCUE)




	if order_at.distance_to(at) <= order_radius + Grenade.BLAST:
		return true
















	var here: = body.global_position
	return here.distance_to(at) + at.distance_to(order_at)\
	- here.distance_to(order_at) <= RESCUE_DETOUR































func _dig_worth_the_detour(at: Vector3) -> bool:
	if not _may_march():
		return true
	var here: = body.global_position
	var direct: = here.distance_to(objective)
	var via: = here.distance_to(at) + at.distance_to(objective)
	return via - direct <= MARCH_DIG_DETOUR




func start_digging(c: Vector2i) -> void :
	if dig_cell == c and state == State.DIG:
		return
	dig_cell = c
	_dig_out = false
	_dig_progress = INF
	_dig_stuck_t = 0.0
	_dig_recovered = false
	cover.release_all_for(body)
	cp = null
	_goto(State.DIG)
	_path_to(_dig_stand(), Soldier.RUN_SPEED)


func stop_digging() -> void :
	dig_cell = NO_CELL
	_dig_out = false
	_dig_progress = INF
	_dig_stuck_t = 0.0
	_dig_recovered = false
	body.stop_dig()


	body.halt()
	if state == State.DIG:
		_goto(State.ADVANCE)
		_advance_hold = 0.0















func _dig_stand() -> Vector3:
	var t = game.trench
	if t == null:
		return body.global_position
	var i: int = t.crew_index(dig_cell, body)
	var p: Vector3 = t.dig_stand(dig_cell, maxi(i, 0), body.global_position)

	if map != null and not TrenchNet.is_tunnel(dig_cell) and map.is_solid_world(p):
		var c: = map.nearest_free(p)
		var q: = map.fine_to_world(c.x, c.y)
		p = Vector3(q.x, p.y, q.z)
	return p


func _dig_focus() -> Vector3:
	var t = game.trench
	if t == null:
		return body.global_position
	var i: int = t.crew_index(dig_cell, body)
	return t.dig_focus(dig_cell, maxi(i, 0), body.global_position)





func _dig_footing(here: Vector3, stand: = Vector3.INF) -> bool:
	var t = game.trench
	if t == null:
		return true
	return t.section_footing(dig_cell, here, stand)




func _think_dig() -> bool:
	var t = game.trench
	if t == null or dig_cell == NO_CELL or not t.staked(dig_cell)\
	or t.crew_index(dig_cell, body) < 0\
	or not dig_in_range(t.centre_of(dig_cell)):
		stop_digging()
		return false












	if _state_t > DIG_GIVE_UP and not body.digging:
		_dig_refused[dig_cell] = _now() + DIG_REFUSE_FOR
		stop_digging()
		return false

	var stand: = _dig_stand()
	var focus: = _dig_focus()
	var here: = body.global_position




	var to_stand: = Vector2(here.x - stand.x, here.z - stand.z).length()
	var to_cut: = Vector2(here.x - focus.x, here.z - focus.z).length()









	var footing: = not TrenchNet.is_section(dig_cell) or _dig_footing(here, stand)


	if TrenchNet.is_tunnel(dig_cell) and absf(here.y - stand.y) > 1.2:
		footing = false




	elif stand.y < -0.5 and absf(here.y - stand.y) > 0.6:
		footing = false

	_dig_out = to_stand > DIG_ARRIVE + DIG_OUT and to_cut > DIG_REACH + DIG_OUT
	if footing and (to_stand < DIG_ARRIVE or to_cut < DIG_REACH):

		if not body.digging and body.crew_ticked and TickCrew.phase:
			_dig_out = false
			_think_t = 0.0
			return true
		_dig_progress = 0.0
		_dig_stuck_t = 0.0
		body.start_dig(focus)
		return true

	body.stop_dig()


	var gap: = minf(to_stand, to_cut) if footing else to_stand
	if gap < _dig_progress - 0.2:
		_dig_progress = gap
		_dig_stuck_t = 0.0
	else:
		_dig_stuck_t += think_dt
	if _dig_stuck_t > DIG_STUCK_FOR:
		if _dig_recovered:
			_dig_refused[dig_cell] = _now() + DIG_REFUSE_FOR
			stop_digging()
			return false



		_dig_recovered = true
		_dig_stuck_t = 0.0
		_dig_progress = INF
		_repath_t = 0.7
		var escape: = _free_ground_near()
		if escape != Vector3.INF:
			var route: = PackedVector3Array()
			route.append(escape)

			if _leg_open(escape, stand):
				route.append(stand)
			body.follow(route, Soldier.RUN_SPEED)
		else:
			_path_to(stand, Soldier.RUN_SPEED)
		return true
	if _repath_t <= 0.0:
		_repath_t = 0.7
		_path_to(stand, Soldier.RUN_SPEED)
	return true





var _dig_refused: = {}
var _dig_progress: = INF
var _dig_stuck_t: = 0.0
var _dig_recovered: = false


func refuses_dig(c: Vector2i) -> bool:
	if not _dig_refused.has(c):
		return false
	if _now() >= _dig_refused[c]:
		_dig_refused.erase(c)
		return false
	return true


func _act_dig(delta: float) -> void :
	if body.digging:



		body.set_lean(Vector3.ZERO, 0.0)
		body.stop_aiming()
		return
	_act_moving(delta)












func _grab_underfoot() -> bool:
	if body.salvaging:
		return true
	if _obeying():
		return false
	if body.suppression > FEAR_STOOP or body.throwing or body.firing_rpg:
		return false
	if state == State.PEEK or state == State.WITHDRAW or state == State.SALLY:
		return false
	for s: Soldier in game.near(body.global_position, Soldier.SALVAGE_REACH):
		if s.team != body.team or not s.dead:
			continue


		var mine = squad.my_legacy(self)
		if s.salvage_cls != null and mine != s:
			continue
		if body.start_salvage(s):
			return true
	return false






func _think_scavenge() -> bool:
	var b = squad.my_legacy(self)
	if b == null:
		if state == State.SCAVENGE:
			_goto(State.ADVANCE)
			_advance_hold = 0.0
		return false

	if state != State.SCAVENGE:
		cover.release_all_for(body)
		cp = null
		_goto(State.SCAVENGE)
		_path_to(b.global_position, Soldier.RUN_SPEED)
		return true



	if _state_t > RESUPPLY_GIVE_UP:
		squad.end_legacy(self)
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		return true

	if body.salvaging:
		return true
	if body.global_position.distance_to(b.global_position) <= Soldier.SALVAGE_REACH:
		if body.start_salvage(b):
			return true

		squad.end_legacy(self)
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		return true

	if not body.is_moving() or _repath_t <= 0.0:
		_repath_t = 0.8
		_path_to(b.global_position, Soldier.RUN_SPEED)
	return true










func ammo_load() -> float:
	var have: = float(body.ammo + body.spare_mags * body.cls.mag_size)
	return have / maxf(float(body.cls.total_rounds()), 1.0)







func _update_ammo_band() -> void :
	var load: = ammo_load()
	var want: = Ammo.DRY
	for i in AMMO_FLOOR.size():

		var floor_i: float = AMMO_FLOOR[i]
		if i < ammo_band:
			floor_i += AMMO_HYST
		if load >= floor_i:
			want = i
			break
	ammo_band = want



func husbanding() -> bool:
	return ammo_band >= Ammo.HUSBAND








func fire_band() -> int:
	if body.ammo_save and ammo_band < Ammo.HUSBAND:
		return Ammo.HUSBAND
	return ammo_band



func fire_saving() -> bool:
	return fire_band() >= Ammo.HUSBAND









static var rocket_first: = not UserArgs.args.has("--oldrocketdry")





func _wants_ammo_trip() -> bool:
	if rocket_first and _hunts_armour():
		return false
	if not body.ammo_auto:
		return body.dry()


	if Soldier.rocket_box_on and body.cls.rockets > 0 and body.rockets <= 0:
		return true


	if body.drones_short() and int(body.drone_op.drones_left) <= 0:
		return true
	return husbanding()




func eyes_only() -> bool:
	return fire_band() >= Ammo.CRITICAL














func _afford_burst(n: int) -> int:

	if _long_shot():
		n = mini(n, LONG_SHOT_ROUNDS)
	match fire_band():
		Ammo.STOCKED:
			return n
		Ammo.STEADY:
			return maxi(1, int(round(float(n) * 0.65)))
		Ammo.HUSBAND:
			return clampi(n, 1, 2)
		_:
			return 1











static var crate_near_on: bool = not UserArgs.args.has("--oldcratefetch")
const CRATE_FETCH_MAX: = 80.0

static var crate_far_refused: = 0




func _crate_to_fetch(was: AmmoCrate) -> AmmoCrate:
	if not crate_near_on:
		return was
	var best: AmmoCrate = null
	if body.ammo_auto:
		var c0: Vector3 = squad.centre()
		var best_d: = CRATE_FETCH_MAX
		for c in game.crates:
			if not is_instance_valid(c) or c.spent() or c.team != body.team or c.depot != null or not c.on_ground():
				continue
			var d: float = c.global_position.distance_to(c0)
			if d < best_d:
				best_d = d
				best = c
	if best == null and was != null and is_instance_valid(was) and was.on_ground()\
	and was.global_position.distance_to(squad.centre()) > CRATE_STRANDED:
		crate_far_refused += 1
	return best









func _think_ammo() -> bool:
	_deploy_cd = maxf(0.0, _deploy_cd - think_dt)

	if direct_on and state != State.DEPLOY_CRATE:
		if state == State.FETCH_CRATE or state == State.RESUPPLY or state == State.DRAW_AMMO:
			_goto(State.ADVANCE)
			_advance_hold = 0.0
		return false





	if state == State.DEPLOY_CRATE:
		if _state_t >= DEPLOY_TIME:
			game.place_crate(body)
			_deploy_cd = 20.0
			_goto(State.IN_COVER if cp != null else State.ADVANCE)
		return true



	if state == State.FETCH_CRATE:
		if _crate_target == null or not is_instance_valid(_crate_target)\
		or not _crate_target.on_ground() or _state_t > RESUPPLY_GIVE_UP:
			_crate_target = null
			_goto(State.ADVANCE)
			_advance_hold = 0.0
			return false
		if body.global_position.distance_to(_crate_target.global_position) < AmmoCrate.REACH:
			body.halt()
			_crate_t += think_dt
			if _crate_t >= DEPLOY_TIME:
				game.take_crate(body, _crate_target)
				_crate_target = null
				_deploy_cd = 6.0
				_goto(State.ADVANCE)
				_advance_hold = 0.0
			return true
		if not body.is_moving() or _repath_t <= 0.0:
			_repath_t = 0.8
			_path_to(_crate_target.global_position, Soldier.RUN_SPEED)
		return true



	if body.carried_crate != null and gun_run == null and _deploy_cd <= 0.0 and AmmoRunner.is_runner(self):
		if AmmoRunner.carrying(self):
			return true
		body.halt()
		_goto(State.DEPLOY_CRATE)
		return true






	if ammo_post != null and POST_AMMO.home(self):
		return true
	if _obeying():
		return AMMO_ERRAND.sent_to(self)












	if body.carried_crate != null and _deploy_cd <= 0.0 and gun_run == null\
	and state == State.IN_COVER and squad.wants_crate(self):
		body.halt()
		_goto(State.DEPLOY_CRATE)
		return true







	if body.carried_crate != null and _deploy_cd <= 0.0 and husbanding()\
	and gun_run == null\
	and (state == State.ADVANCE or state == State.IN_COVER):
		body.halt()
		_goto(State.DEPLOY_CRATE)
		return true

	if body.cls.crates > 0 and gun_run == null:




		if body.carried_crate == null and _deploy_cd <= 0.0\
		and body.suppression < Squad.CALM_SUPPRESSION:
			var mine: AmmoCrate = game.team_crate(body.team)

			mine = _crate_to_fetch(mine)
			if mine != null and mine.on_ground()\
			and mine.global_position.distance_to(squad.centre()) > CRATE_STRANDED\
			and _route_survivable(mine.global_position):
				cover.release_all_for(body)
				cp = null
				squad.release_move(self)
				_crate_target = mine
				_crate_t = 0.0
				_goto(State.FETCH_CRATE)
				_path_to(mine.global_position, Soldier.RUN_SPEED)
				return true




	if rocket_first and (state == State.DRAW_AMMO or state == State.RESUPPLY)\
	and gun_run == null and body.carried_crate == null and _crate_t <= 0.0\
	and not body.crate_drill and _hunts_armour():
		_crate_target = null
		_base_target = null
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		return false

	if state == State.DRAW_AMMO:
		return _think_fetch_ammo()

	if state == State.RESUPPLY:



		var give_up: = RESUPPLY_GIVE_UP + (minf(_box_wait_t, AMMO_ERRAND.QUEUE_MAX)
			if AMMO_ERRAND.on else 0.0) + POST_AMMO.allow(self)
		if _crate_target == null or not is_instance_valid(_crate_target)\
		or _crate_target.spent() or _state_t > give_up:






			if _state_t > give_up and _crate_target != null and is_instance_valid(_crate_target):
				AMMO_ERRAND.refuse(self, _crate_target)
			_crate_target = null

			if gun_run != null:
				_back_to_gun()
				return true
			_goto(State.ADVANCE)
			_advance_hold = 0.0
			return false
		var gap: = body.global_position.distance_to(_crate_target.global_position)


		if CrateDrill.enabled and not _kneel_draw_done(gap):
			return true
		if CrateDrill.enabled or gap < AmmoCrate.REACH:
			body.halt()
			_crate_t += think_dt
			if CrateDrill.enabled or _crate_t >= AmmoCrate.DRAW_TIME:


				if gun_run != null:
					if is_instance_valid(gun_run):
						gun_run.inbound += _crate_target.draw_for_gun()
					_crate_target = null
					_back_to_gun()
					return true
				var drew_at: Vector3 = _crate_target.global_position


				if not _crate_target.draw_from(body):
					AMMO_ERRAND.refuse(self, _crate_target)
				_crate_target = null
				_goto(State.ADVANCE)
				_advance_hold = 0.0

				if CrateDrill.enabled:
					var away: = Vector3(body.global_position.x - drew_at.x, 0.0, 
						body.global_position.z - drew_at.z)
					if away.length_squared() > 0.0001:
						_path_to(body.global_position + away.normalized() * 1.1, Soldier.WALK_SPEED)
			return true
		if not body.is_moving() or _repath_t <= 0.0:
			_repath_t = 0.8
			_path_to(_crate_target.global_position, Soldier.RUN_SPEED)
		return true













	if gun_run != null:
		return false
	if not _wants_ammo_trip():




		if AmmoAura.covers(body):
			return false
		return AMMO_ERRAND.top_up(self)


	if body.carried_crate != null:
		return false

	if AmmoAura.covers(body):
		return false





	var crate: AmmoCrate = AMMO_ERRAND.nearest_crate(self)


	if crate != null and not _ammo_near_order(crate.global_position):
		crate = null



	if crate != null and defending()\
	and not _holds_reach(crate.global_position, DEFEND_RESCUE):
		crate = null




	if (_block_post() or POST_AMMO.up_post(self))\
	and (crate == null or not _holds_reach(crate.global_position, DEFEND_RESCUE)
			or absf(crate.global_position.y - body.global_position.y) > STOREY_BAND):




		return POST_AMMO.go(self)
	if crate == null:
		return _fetch_from_base()
	if not _route_survivable(crate.global_position):
		return _fetch_from_base()

	POST_AMMO.note_draw(self)
	cover.release_all_for(body)
	cp = null
	squad.release_move(self)
	_crate_target = crate
	_crate_t = 0.0



	squad.tell(self, SoldierPose.Sign.AMMO)
	_goto(State.RESUPPLY)
	_path_to(crate.global_position, Soldier.RUN_SPEED)
	return true

























static var order_trip_on: bool = not UserArgs.args.has("--oldordertrip")
const ORDER_AMMO_REACH: = 45.0


func _ammo_near_order(at: Vector3) -> bool:
	if not order_trip_on or not has_order() or body == null or game == null or not game.has_method("human_team")\
	or not game.human_team(body.team):
		return true
	var p: = Vector2(at.x, at.z)
	return p.distance_to(Vector2(body.global_position.x, body.global_position.z)) <= ORDER_AMMO_REACH\
	or p.distance_to(Vector2(order_at.x, order_at.z)) <= ORDER_AMMO_REACH


func _fetch_from_base() -> bool:
	if game == null:
		return false

	var best = _nearest_issue(AmmoRunner.RANGE if AmmoRunner.on else BASE_RESUPPLY_RANGE)

	if best != null and defending()\
	and not _holds_reach(best.global_position, DEFEND_RESCUE):
		best = null



	if best != null and not AmmoRunner.frees_order(self) and not _ammo_near_order(_issue_goal(best)):
		best = null
	if best == null:
		return false



	var goal: = _issue_goal(best)
	if not _route_survivable(goal):
		return false

	if not AmmoRunner.take(self):
		return false
	cover.release_all_for(body)
	cp = null
	squad.release_move(self)
	_base_target = best
	_crate_target = null
	_crate_t = 0.0
	squad.tell(self, SoldierPose.Sign.AMMO)
	_goto(State.DRAW_AMMO)
	_path_to(goal, Soldier.RUN_SPEED)
	return true




func _issue_goal(at) -> Vector3:
	return at.issue_point(body.global_position)\
	if Fob.fix_on() or not (at is Fob) else at.global_position





func _nearest_issue(reach: = BASE_RESUPPLY_RANGE):
	var best = null
	var best_d: float = reach


	var fobs: Array = game.supply.fobs if game.supply != null else []
	for f: Fob in fobs:
		if not is_instance_valid(f) or f.team != body.team:
			continue




		if not f.can_issue() or AMMO_ERRAND.refused(self, f):
			continue
		var d: = body.global_position.distance_to(f.global_position)


		if body.below:
			d += 60.0
		if d < best_d:
			best_d = d
			best = f






	for t in SupplyNet.ammo_points_of(game, body.team, body.below):
		if AMMO_ERRAND.refused(self, t):
			continue
		var d: float = body.global_position.distance_to(t.global_position)
		if d < best_d:
			best_d = d
			best = t
	return best














func gun_ammo_source():
	if net_stub or game == null or body == null or body.dead or body.downed:
		return null
	var crate: AmmoCrate = AMMO_ERRAND.nearest_crate(self)
	if crate != null and _route_survivable(crate.global_position):
		return crate
	var at = _nearest_issue()
	if at != null and _route_survivable(_issue_goal(at)):
		return at
	return null





func fetch_for_gun(nest: MgNest, src) -> bool:
	if net_stub or src == null or nest == null or body == null or body.dead\
	or body.downed or suspended:
		return false
	cover.release_all_for(body)
	cp = null
	squad.release_move(self)
	gun_run = nest
	_crate_t = 0.0
	_repath_t = 0.8

	squad.tell(self, SoldierPose.Sign.AMMO)
	if src is AmmoCrate:
		_crate_target = src
		_base_target = null
		_goto(State.RESUPPLY)
		_path_to(src.global_position, Soldier.RUN_SPEED)
	else:
		_base_target = src
		_crate_target = null
		_goto(State.DRAW_AMMO)
		_path_to(_issue_goal(src), Soldier.RUN_SPEED)
	return true





func _back_to_gun() -> void :
	_goto(State.ADVANCE)
	_advance_hold = 0.0
	if not is_instance_valid(gun_run):
		gun_run = null
		return
	if not gun_run.order_to_man(body, self):
		gun_run = null








func _think_fetch_ammo() -> bool:

	var unloading: bool = body.crate_drill and body.crate_act == CrateDrill.Act.UNLOAD
	if unloading and _base_target is AmmoTruck and is_instance_valid(_base_target):
		return _think_truck_draw(_base_target)
	if _base_target == null or not is_instance_valid(_base_target)\
	or not _base_target.can_issue() or _state_t > BASE_GIVE_UP + POST_AMMO.allow(self) + AmmoRunner.longer():





		if _state_t > BASE_GIVE_UP + POST_AMMO.allow(self) + AmmoRunner.longer() and _base_target != null\
		and is_instance_valid(_base_target):
			AMMO_ERRAND.refuse(self, _base_target)
		_base_target = null

		if gun_run != null:
			_back_to_gun()
			return true
		_goto(State.ADVANCE)
		return false

	if _switch_ammo_point():
		return true



	if CrateDrill.enabled and _base_target is AmmoTruck and not AmmoRunner.is_runner(self):
		return _think_truck_draw(_base_target)




	var there: bool = _base_target.issue_gap(body.global_position) < Fob.ISSUE_REACH\
	if Fob.fix_on() or not (_base_target is Fob)\
	else body.global_position.distance_to(_base_target.global_position) < BASE_REACH
	if there:
		body.halt()

		if _crate_t == 0.0 and _base_target.has_method("begin_draw"):
			_base_target.begin_draw()
		_crate_t += think_dt
		if _crate_t >= AmmoCrate.DRAW_TIME:
			if _base_target.issue():
				game.give_crate(body)
			_base_target = null


			if gun_run != null:
				_back_to_gun()
				return true
			_goto(State.ADVANCE)
		return true
	_repath_t -= think_dt
	if _repath_t <= 0.0:
		_repath_t = 0.8
		_path_to(_base_target.issue_point(body.global_position)
			if Fob.fix_on() or not (_base_target is Fob)
			else _base_target.global_position, Soldier.RUN_SPEED)
	return true




func box_handed(box) -> void :
	if body == null or body.crate_drill or body.carried_crate != null or gun_run != null:
		return
	if (state == State.RESUPPLY and _crate_target == box) or state == State.DRAW_AMMO:
		_crate_target = null
		_base_target = null
		_goto(State.ADVANCE)
		_advance_hold = 0.0





func ring_fed() -> void :
	if body == null or body.crate_drill or body.carried_crate != null or gun_run != null:
		return
	if state != State.RESUPPLY and state != State.DRAW_AMMO:
		return
	if state == State.DRAW_AMMO and AmmoRunner.is_runner(self) and AmmoRunner.needed(self):
		return
	AmmoRunner.release(self)
	_crate_target = null
	_base_target = null
	_goto(State.ADVANCE)
	_advance_hold = 0.0





func _to_box(box: AmmoCrate) -> bool:
	_crate_target = box
	_base_target = null
	_crate_t = 0.0
	_kneel_at = Vector3.INF
	_kneel_try = -1.0
	_kneel_best = INF
	_kneel_prog = -1.0
	_goto(State.RESUPPLY)
	_path_to(box.global_position, Soldier.RUN_SPEED)
	return true





func top_up_at(src) -> bool:
	if src == null or not is_instance_valid(src):
		return false
	POST_AMMO.note_draw(self)
	cover.release_all_for(body)
	cp = null
	squad.release_move(self)
	ammo_top_ups += 1
	if src is AmmoCrate:
		return _to_box(src)
	_base_target = src
	_crate_target = null
	_crate_t = 0.0
	_repath_t = 0.8
	_goto(State.DRAW_AMMO)
	_path_to(_issue_goal(src), Soldier.RUN_SPEED)
	return true






func _kneel_draw_done(gap: float) -> bool:
	var box: = _crate_target
	if body.crate_drill and body.crate_act == CrateDrill.Act.DRAW:
		body.halt()
		if body.crate_t < CrateDrill.end_t():
			return false
		body.stop_crate_drill()
		_release_slot()
		return true
	if gap < 5.0 and (_kneel_at == Vector3.INF or _slot_box != box):
		_kneel_at = _kneel_spot(box)




	if _kneel_at == Vector3.INF and gap < 5.0\
	and ( not AMMO_ERRAND.on or AMMO_ERRAND.queued(self, box)):
		_box_wait_t += think_dt
		var away: = Vector3(body.global_position.x - box.global_position.x, 0.0, 
			body.global_position.z - box.global_position.z)
		away = away.normalized() if away.length_squared() > 0.0001 else Vector3.BACK
		var wait: = box.global_position + away * CRATE_WAIT
		if Vector2(wait.x - body.global_position.x, wait.z - body.global_position.z).length() < 0.6:
			body.halt()
			body.face( - away)
		elif not body.is_moving() or _repath_t <= 0.0:
			_repath_t = 0.8
			_path_to(wait, Soldier.WALK_SPEED)
		return false
	var aim: = _kneel_at if _kneel_at != Vector3.INF else box.global_position
	var to: = Vector2(aim.x - body.global_position.x, aim.z - body.global_position.z).length()
	if gap < AmmoCrate.REACH:
		_crate_t += think_dt


	var now: = _now()
	if to < _kneel_best - 0.12:
		_kneel_best = to
		_kneel_prog = now
	elif _kneel_prog < 0.0:
		_kneel_best = to
		_kneel_prog = now
	if now - _kneel_prog > KNEEL_STUCK:
		aim = box.global_position


	if gap > KNEEL_NEAR:
		_kneel_try = -1.0
	elif _kneel_try < 0.0:
		_kneel_try = now
	var stalled: = _kneel_try >= 0.0 and now - _kneel_try > 1.4
	if (_kneel_at != Vector3.INF and to < 0.4) or stalled:
		body.halt()


		body.start_crate_drill(CrateDrill.Act.DRAW, box.global_position)
		return false
	if not body.is_moving() or _repath_t <= 0.0:
		_repath_t = 0.8
		_path_to(aim, Soldier.RUN_SPEED if gap > 3.0 else Soldier.WALK_SPEED)
	return false




func _kneel_spot(box: AmmoCrate) -> Vector3:
	if _slot_box != null and _slot_box != box:
		_release_slot()
	var i: = box.claim_slot(body, body.global_position, _spot_clear)
	if i < 0:
		return Vector3.INF
	_slot_box = box
	var p: = box.slot_point(i)
	return Vector3(p.x, body.global_position.y, p.z)





func _spot_clear(p: Vector3) -> bool:
	if game.map != null:
		var c: Vector2i = game.map.world_to_fine(p)
		if game.map.solid[c.y * game.map.N + c.x] != 0:
			return false
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.heli != null:
			continue
		var l: Vector3 = v.global_transform.affine_inverse() * p
		var h: Vector3 = Vehicle.HULL[v.kind] * 0.5
		if absf(l.x) < h.x + 0.45 and absf(l.z) < h.z + 0.45:
			return false
	for o: Soldier in game.soldiers:
		if o == body or not is_instance_valid(o) or o.dead:
			continue
		if Vector2(o.global_position.x - p.x, o.global_position.z - p.z).length() < 0.45:
			return false
	return true


func _release_slot() -> void :
	if _slot_box != null and is_instance_valid(_slot_box):
		_slot_box.release(body)
	_slot_box = null







func _think_truck_draw(t: AmmoTruck) -> bool:
	if body.crate_drill and body.crate_act == CrateDrill.Act.UNLOAD:
		body.halt()
		if body.crate_t < CrateDrill.LAND:
			return true
		var box: = t.unloaded(body)
		if box == null:
			_base_target = null
			_goto(State.ADVANCE)
			return false
		body.crate_on_to_draw()
		_crate_target = box
		_base_target = null
		_crate_t = 0.0
		_goto(State.RESUPPLY)

		_kneel_at = _kneel_spot(box)
		return true
	if t.box_live():
		return _to_box(t.ground_box)
	var stand: = t.unload_stand()
	var gap: = Vector2(stand.x - body.global_position.x, stand.z - body.global_position.z).length()
	var at_door: bool = t.issue_gap(body.global_position) < Fob.ISSUE_REACH
	if t.unloading():

		var wait: = t.wait_point(body.global_position)
		if Vector2(wait.x - body.global_position.x, wait.z - body.global_position.z).length() < 0.7:
			body.halt()
			return true
		_repath_t -= think_dt
		if _repath_t <= 0.0 or not body.is_moving():
			_repath_t = 0.8
			_path_to(wait, Soldier.WALK_SPEED if gap < 4.0 else Soldier.RUN_SPEED)
		return true
	elif gap < 0.4 or (gap < 2.2 and not body.is_moving() and _crate_t > 2.0):
		body.halt()
		if t.begin_unload(body):
			if body.start_crate_drill(CrateDrill.Act.UNLOAD, t.box_spot_for(body.global_position), 
					t.hold_edge()):
				return true
			t._unloader = null
		return true
	if gap < 2.2 and not body.is_moving():
		_crate_t += think_dt
	_repath_t -= think_dt
	if _repath_t <= 0.0 or not body.is_moving():
		_repath_t = 0.8
		_path_to(stand, Soldier.RUN_SPEED if gap > 4.0 else Soldier.WALK_SPEED)
	return true





func _switch_ammo_point() -> bool:
	if not ammo_switch or body.crate_drill or _base_target == null:
		return false
	_switch_t -= think_dt
	if _switch_t > 0.0:
		return false
	_switch_t = SWITCH_EVERY
	var here: = body.global_position
	var left: = here.distance_to(_issue_goal(_base_target))
	if left < SWITCH_NEAR:
		return false
	var crate: AmmoCrate = AMMO_ERRAND.nearest_crate(self)
	if crate != null and ( not defending()\
	or _holds_reach(crate.global_position, DEFEND_RESCUE)):
		var dc: = here.distance_to(crate.global_position)
		if dc < left * SWITCH_FRAC and left - dc > SWITCH_GAIN\
		and _route_survivable(crate.global_position):
			return _to_box(crate)
	var best = _nearest_issue()
	if best == null or best == _base_target:
		return false
	if defending() and not _holds_reach(best.global_position, DEFEND_RESCUE):
		return false
	var goal: = _issue_goal(best)
	var d: = here.distance_to(goal)
	if d < left * SWITCH_FRAC and left - d > SWITCH_GAIN and _route_survivable(goal):
		_base_target = best
		_crate_t = 0.0
		_state_t = 0.0
		ammo_switches += 1
		_path_to(goal, Soldier.RUN_SPEED)
		return true
	return false






var _hull_target: Vehicle = null
var _hull_role: = 0
var _repair_t: = 0.0
var _repair_cue: = 0.0
var _repair_scan_t: = 0.0


var _fitter_post: = Vector3.INF
var _fitter_radius: = 0.0
var _fitter_kind: = -1



const ENGINEER_SCAN: = 80.0
const HULL_ERRAND_GIVE_UP: = 75.0
const HATCH_REACH: = 1.7
const REPAIR_REACH: = 2.0


const REPAIR_TRACK_TIME: = 22.0
const REPAIR_TYRE_TIME: = 8.0
const REPAIR_HP: = 45.0


static var hull_errands_on: = not UserArgs.args.has("--nohullerrands")




func crew_order(v: Vehicle, role: int) -> bool:
	if net_stub or not hull_errands_on or v == null or not is_instance_valid(v)\
	or v.dead or v.crew == null or body.dead or body.downed or suspended:
		return false
	_hull_target = v
	_hull_role = role
	cover.release_all_for(body)
	cp = null
	squad.release_move(self)
	squad.end_rescue(squad.my_casualty(self))
	if state == State.DIG:
		stop_digging()
	_goto(State.CREW_UP)
	_repath_t = 0.0
	return true




func repair(v: Vehicle) -> bool:
	if net_stub or not hull_errands_on or v == null or not is_instance_valid(v)\
	or v.dead or body.dead or body.downed or suspended\
	or body.cls == null or not body.cls.repairs or not v.gear_damaged():
		return false
	_hull_target = v
	_repair_t = 0.0
	cover.release_all_for(body)
	cp = null
	squad.release_move(self)
	squad.end_rescue(squad.my_casualty(self))
	if state == State.DIG:
		stop_digging()
	_goto(State.REPAIR)
	_repath_t = 0.0
	return true


func repairing() -> bool:
	return state == State.REPAIR and _hull_target != null




func hull_errand() -> Vehicle:
	return _hull_target if state == State.REPAIR or state == State.CREW_UP else null



func _think_hull_errand() -> bool:
	if state == State.CREW_UP:
		return _think_crew_up()
	if state == State.REPAIR:
		return _think_repair()
	if not hull_errands_on or body.cls == null or not body.cls.repairs:
		return false
	if has_target():
		return false


	if (has_order() or _obeying()) and not SupportSquad.fitter_free(self):
		return false
	_repair_scan_t -= think_dt
	if _repair_scan_t > 0.0:
		return false
	_repair_scan_t = 3.0
	if in_danger() or body.suppression > FEAR_STOOP:
		return false
	var best: Vehicle = null
	var best_d: = ENGINEER_SCAN
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team != body.team or v.dead\
		or not v.gear_damaged() or v.net_puppet:
			continue

		if v.has_meta(&"fitter"):
			var other = v.get_meta(&"fitter")
			if other != null and is_instance_valid(other) and other != self\
			and (other as SoldierBrain).hull_errand() == v:
				continue
		var d: = body.global_position.distance_to(v.global_position)
		if d < best_d:
			best_d = d
			best = v
	if best == null:
		return false

	var post: = order_at if has_order() else Vector3.INF
	var post_r: = order_radius
	var post_k: = order_kind
	if not repair(best):
		return false
	_fitter_post = post
	_fitter_radius = post_r
	_fitter_kind = post_k
	return true


func _think_crew_up() -> bool:
	var v: = _hull_target
	if v == null or not is_instance_valid(v) or v.dead or v.crew == null\
	or not v.crew.wants(_hull_role) or _state_t > HULL_ERRAND_GIVE_UP:
		_hull_target = null
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		return false
	var at: Vector3 = v.crew.hatch_ground(_hull_role)
	if body.global_position.distance_to(at) < HATCH_REACH:
		body.halt()
		var vv: = v
		_hull_target = null
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		vv.crew.board(body, _hull_role)
		return true
	_repath_t -= think_dt
	if _repath_t <= 0.0 or not body.is_moving():
		_repath_t = 0.8

		_path_to(v.crew.approach(_hull_role, body.global_position), Soldier.RUN_SPEED)
	return true


func _think_repair() -> bool:
	var v: = _hull_target
	if v == null or not is_instance_valid(v) or v.dead or not v.gear_damaged()\
	or _state_t > HULL_ERRAND_GIVE_UP + v.repair_time():
		if v != null and is_instance_valid(v) and v.has_meta(&"fitter")\
		and v.get_meta(&"fitter") == self:
			v.remove_meta(&"fitter")
		_hull_target = null
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		_fitter_back()
		return false
	v.set_meta(&"fitter", self)
	var at: Vector3 = v.repair_point(body.global_position)
	if body.global_position.distance_to(at) < REPAIR_REACH:
		body.halt()
		var to_hull: = v.global_position - body.global_position
		to_hull.y = 0.0
		if to_hull.length_squared() > 0.01:
			body.face(to_hull.normalized())



		if _repair_t >= v.repair_time():
			v.repair_gear()
			v.hp = minf(v.max_hp(), v.hp + REPAIR_HP)
			if v.has_meta(&"fitter"):
				v.remove_meta(&"fitter")
			_hull_target = null
			_goto(State.ADVANCE)
			_advance_hold = 0.0
			_fitter_back()
		return true
	_repath_t -= think_dt
	if _repath_t <= 0.0 or not body.is_moving():
		_repath_t = 0.8
		_path_to(at, Soldier.RUN_SPEED)
	return true










func _fitter_back() -> void :
	var post: = _fitter_post
	_fitter_post = Vector3.INF
	if post == Vector3.INF or not SupportSquad.fitter_back_on or net_stub or body == null or body.dead or body.downed:
		return
	if order_at == Vector3.INF or order_direct or not order_at.is_equal_approx(post):
		return
	if body.global_position.distance_to(post) <= ORDER_ARRIVE:
		return
	take_order(post, null, _fitter_radius, true, _fitter_kind)
	if not TickCrew.phase or TickCrew.tally(&"SupportSquad.fitter_backs"):
		SupportSquad.fitter_backs += 1



func _act_repair(delta: float) -> void :
	var v: = _hull_target
	if v != null and is_instance_valid(v)\
	and body.global_position.distance_to(v.repair_point(body.global_position)) < REPAIR_REACH:
		body.set_lean(Vector3.ZERO, 0.0)
		body.stop_aiming()
		body.set_stance(0.88)
		_repair_t += delta
		_repair_cue -= delta
		if _repair_cue <= 0.0:
			_repair_cue = 1.3
			v.repair_cue(v.repair_point(body.global_position))
		return
	_act_moving(delta)









func _settled_in() -> float:
	return _hold_t if _hold_t >= 0.0 else INF










func _worth_leaving_yet() -> bool:
	var settle: = maxf(COVER_SETTLE, 12.0 * patience) if TrenchRuns.polish_on and in_trench() else COVER_SETTLE
	if not settle_on or _settled_in() >= settle:
		return true












	if on_wrong_side():
		return true
	return _obeying() if TrenchRuns.polish_on and in_trench() else (has_order() or squad.order_of(self) == Squad.Order.MANOEUVRE)


func _dwell() -> float:
	var d: = COVER_DWELL * patience
	if squad.order_of(self) == Squad.Order.BASE_OF_FIRE:
		d *= HOLD_MULTIPLIER









	if in_trench() or garrisoned():
		d *= 3.0
	elif holds_a_house() and _in_house(body.global_position):
		d *= 3.0
	return d


func _goto(s: int) -> void :
	if s != State.MOVE_TO_COVER and body != null:
		body.cancel_cover_entry()
	if state == s:
		return

	_blind_burst_live = false

	if body != null:
		body.gun_blind_until_ms = 0




	var arrived: bool = s == State.IN_COVER\
	and (state == State.MOVE_TO_COVER or state == State.MANOEUVRE
		or state == State.ADVANCE)
	if s == State.PEEK:
		peek_entries += 1
		var now: = _now()
		if _last_peek_at > 0.0:
			peek_gap_min = minf(peek_gap_min, now - _last_peek_at)
		_last_peek_at = now





	var was_holding: = state in HOLD_STATES
	var now_holding: = s in HOLD_STATES
	if now_holding and not was_holding:
		_hold_t = 0.0
	elif was_holding and not now_holding:
		if _hold_t >= 0.0 and s in REPOSITION_STATES:
			cover_holds += 1
			cover_hold_total += _hold_t
			cover_hold_min = minf(cover_hold_min, _hold_t)
			if _hold_t < BRIEF_HOLD:
				cover_holds_brief += 1



			var w: String = _why
			if w == "?":
				w = "->" + str(State.keys()[s])
			move_why[w] = int(move_why.get(w, 0)) + 1
			_why = "?"
		_hold_t = -1.0





	if body != null:
		if s == State.ESCORT:
			_burst_left = 0
			_hipfire_cd = 0.0
		elif state == State.ESCORT:
			body.escort_touch = null
			body.clear_escort_gait()
			body.end_station()
			_escort_side = 0

		if s == State.HULL_WALK:
			_burst_left = 0
			_hipfire_cd = 0.0
		elif state == State.HULL_WALK:
			HULL_WALK.left(self)
	if state in [State.RESCUE_GO, State.RESCUE_DRAG, State.RESCUE_HEAL]\
	and s not in [State.RESCUE_GO, State.RESCUE_DRAG, State.RESCUE_HEAL]\
	and squad != null:
		var patient = squad.my_casualty(self)
		if patient != null:
			squad.end_rescue(patient)
		body.release_hands()



	if body != null and body.crate_drill and s != State.RESUPPLY and s != State.DRAW_AMMO:
		body.stop_crate_drill()
	if s != State.RESUPPLY:
		_release_slot()
		_box_wait_t = 0.0
	state = s
	_state_t = 0.0
	_snap_until = 0.0
	_relook_t = 0.0
	_dest_dist = 1000000000.0
	_route_left = 2147483647
	_stuck_t = 0.0
	_unwedged = false
	_peek_invalid_t = 0.0



	if s != State.IN_COVER:
		_blind_hold = 0.0
	if arrived:
		squad.report_set(self)



func _think_advance() -> void :



	if has_target() and not _obeying():

		if _fire_first():
			return



		_choose_cover(true, false, true)
		return



	if far_dir != Vector3.ZERO and not _obeying() and FAR_FIRE.again(self):
		return


	if has_target() and _obeying() and order_kind == OrderKind.MOVE and SNAP.think(self):
		return


	if _order_fight() and _order_bound():
		return



	if body.needs_reload() or (body.ammo < body.cls.mag_size * 0.4 and randf() < 0.3):
		body.start_reload()





	if _think_formation():
		return

	if body.is_moving():
		return











	if garrisoned() and (cp == null or not _is_dug(cp)):
		if _choose_cover(has_target(), false, true):
			return









	if has_order() and cp == null and in_danger()\
	and body.global_position.distance_to(order_at) < order_radius:
		if _choose_cover(has_target(), false, true):
			return










	var off_post: bool = not in_secure(body.global_position, 0.0) if securing()\
	else body.global_position.distance_to(order_at) > DEFEND_RETURN
	if defending() and not _obeying() and cp == null and off_post:
		if _path_pending_dest != Vector3.INF:
			return
		_post_stalls += 1
		if _post_stalls > _stall_limit():
			_post_stalls = 0
			_own_word = true
			hold_here()
			_own_word = false
			return
		_force_repath = true
		_path_to(order_at, Soldier.RUN_SPEED)
		_advance_hold = 0.6
		return
	_post_stalls = 0






	if _obeying():
		if _path_pending_dest != Vector3.INF:
			return




		if body.traversing_ladder() or body.throwing:
			return


		if map != null and map.last_path_deferred and direct_on:
			_force_repath = true
			_path_to(order_at, Soldier.RUN_SPEED)
			return
		_direct_stalls += 1
		if _direct_stalls <= _stall_limit():
			_force_repath = true
			_path_to(order_at, Soldier.RUN_SPEED)
			return
		_drop_direct(true)



	if direct_on and has_order():


		if cp != null and is_instance_valid(cp) and cp.reserved_by == body\
		and body.global_position.distance_to(cp.position) > 0.45 and not body.is_moving():
			_path_to(cp.position, Soldier.RUN_SPEED)
			_cover_cd = COVER_COMMIT
			_goto(State.MOVE_TO_COVER)
			return
		if cp == null and not in_danger() and _path_pending_dest == Vector3.INF\
		and body.global_position.distance_to(order_at) > DIRECT.ARRIVE + 0.4:


			DIRECT._send_back(self)
		_advance_hold = 0.6
		return

	_advance_hold -= think_dt
	if _advance_hold > 0.0:
		return











	if has_order() and body.global_position.distance_to(order_at) < ORDER_ARRIVE:
		if in_danger() and _choose_cover(has_target(), false, true):
			return



		if ambushing() and cp == null and _now() - _hide_tried > 3.0:
			_hide_tried = _now()
			if _choose_cover(false, false, true):
				return
		_advance_hold = 0.6
		return







	if _objective_across():
		_path_to(objective, Soldier.RUN_SPEED)
		_advance_hold = MARCH_STRIDE
		return




























	if _may_march():
		squad.release_move(self)











		var step: Vector3 = body.global_position\
		+ (objective - body.global_position).normalized() * MARCH_LEG


		if march_snap:
			step = _march_foot(step)
		_path_to(step, Soldier.RUN_SPEED)
		_advance_hold = MARCH_STRIDE
		return

	if not squad.request_move(self):
		_advance_hold = 0.4
		return

	var next: = _pick_advance_cover()
	if next == null:


		var fo = squad.field_order if squad != null else null
		if fo != null and fo.wary(body.global_position):
			var dash: Vector3 = body.global_position\
			+ (objective - body.global_position).normalized() * OPEN_DASH
			_path_to(_march_foot(dash) if march_snap else dash, Soldier.RUN_SPEED)
			_advance_hold = 1.2
			return


		if order_leg_on and _order_leg():
			return
		_advance_hold = 1.0
		return





	if not has_order() and not _route_survivable(next.position):
		squad.release_move(self)
		_advance_hold = BALK_TIME
		return
	_take(next)
	_path_to(cp.position, Soldier.RUN_SPEED)
	_goto(State.MOVE_TO_COVER)






var _formation_serial: = -1


var _march_full_asked: = -1
var _march_full_bad: = -1





var _march_full_walked: = -1

var _whole_asked: = -1



const FORMATION_KNEEL: = 0.94


const STATION_FAR: = 26.0




















static var trench_station_on: = not UserArgs.args.has("--oldtrenchstation")


const STATION_IN_CHANNEL: = 0.28

static var station_level_asks: = 0
static var station_level_routes: = 0
static var station_level_us: = 0




func _station_level(here: Vector3, mark: Vector3) -> bool:
	if not trench_station_on or game == null or game.trench == null\
	or not game.trench.has_channels():
		return true
	var t0: = Time.get_ticks_usec()
	var ok: = _station_level_line(here, mark)
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.station_level_asks"):
		station_level_asks += 1
	if not ok:
		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.station_level_routes"):
			station_level_routes += 1
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.station_level_us", Time.get_ticks_usec() - t0):
		station_level_us += Time.get_ticks_usec() - t0
	return ok


func _station_level_line(here: Vector3, mark: Vector3) -> bool:
	var a: = Vector2(here.x, here.z)
	var b: = Vector2(mark.x, mark.z)
	var runs: TrenchRuns = game.trench.runs
	var ok: = true
	if in_trench():


		if runs != null:
			ok = runs.sdf(b.x, b.y) < 0.0 and runs._clear(a, b, STATION_IN_CHANNEL)
		else:
			ok = _lattice_line(here, mark, true)
	elif runs != null:
		ok = not runs.line_dips(a, b)
	else:
		ok = _lattice_line(here, mark, false)
	return ok




func _lattice_line(here: Vector3, mark: Vector3, inside: bool) -> bool:
	var tr: TrenchNet = game.trench
	var d: = Vector3(mark.x - here.x, 0.0, mark.z - here.z)
	var n: = maxi(int(ceil(d.length() / 0.5)), 1)
	for i in range(1, n + 1):
		var q: = here + d * (float(i) / float(n))
		if tr.cells.has(tr.cell_of(q)) != inside:
			return false
	return true














func _think_formation() -> bool:
	var d: SQUAD_DRILL = squad.drill if squad != null else null
	if d == null or not d.walks(self):
		if formation_station:
			formation_station = false
			body.end_station()
		formation_kneel = _firm_kneel(d)
		return false
	formation_kneel = false
	var L = squad.leader
	if self == L:
		return _lead_formation(d)
	var mark: = d.mark_now(self)
	var here: = body.global_position
	var gap: = Vector2(mark.x - here.x, mark.z - here.z).length()
	var lv: = d.mark_vel(self)
	if d.halted() and gap < 1.1:
		if formation_station or body.is_moving():
			formation_station = false
			body.halt()
		body.face(d.sector_of(self))
		formation_kneel = true
		_advance_hold = 0.4
		return true






	if gap < STATION_FAR and (map == null or not map.covers(here) or not map.covers(mark)\
	or map.walk_clear(here, mark)) and _station_level(here, mark):
		body.keep_station(mark, lv)
		formation_station = true
		return true
	if formation_station:
		formation_station = false
		body.end_station()


	if _path_pending_dest != Vector3.INF or body.traversing_trench():
		return true
	if not body.is_moving() or _path_goal == Vector3.INF\
	or _path_goal.distance_to(mark) > 4.5 or _now() - _path_issued_at > 2.2:
		_path_to(mark, Soldier.RUN_SPEED)
	return true


func _lead_formation(d: SQUAD_DRILL) -> bool:
	if formation_station:
		formation_station = false
		body.end_station()
	var goal: Vector3 = squad.cmd_at
	var here: = body.global_position
	var to: = Vector3(goal.x - here.x, 0.0, goal.z - here.z)
	var dist: = to.length()
	if dist < 1.0:
		if body.is_moving():
			body.halt()
		body.face(d.sector_of(self))
		_advance_hold = 0.4
		return true
	if _path_pending_dest != Vector3.INF:
		return true
	var fresh: = _formation_serial != d.marches
	_formation_serial = d.marches


	var whole: bool = SQUAD_DRILL.out_on and d.whole_way == d.marches
	var whole_new: = whole and _whole_asked != d.marches
	if whole_new:
		_whole_asked = d.marches
	var leg: = goal
	if dist > MARCH_LEG and not whole:
		leg = here + to / dist * MARCH_LEG


		if SQUAD_DRILL.out_on and squad.player and here.y > goal.y + 1.0 and _up_in_building(here):
			leg.y = goal.y




		if TunnelNet.river_cut_on and here.y < TunnelNet.BELOW_Y and not body.below and not TunnelNet.in_cut(leg):
			leg.y = maxf(goal.y, 0.0)
		if march_snap:
			leg = _march_foot(leg)
	var near_end: = _path_goal != Vector3.INF\
	and Vector2(_path_goal.x - here.x, _path_goal.z - here.z).length() < 7.0\
	and _path_goal.distance_to(goal) > 1.0
	if whole_new:
		_force_repath = true

	if _march_full_asked == d.marches and body.is_moving() and not body.path.is_empty()\
	and _path_goal != Vector3.INF and _path_goal.distance_to(goal) < 1.5:
		_march_full_walked = d.marches
	if fresh or whole_new or not body.is_moving() or near_end:


		if leg != goal and march_ground_on and _march_full_bad != d.marches and _march_cut(here, leg):



			if _march_full_asked == d.marches and body.path.is_empty()\
			and not (SQUAD_DRILL.march_parts_on and _march_full_walked == d.marches):
				_march_full_bad = d.marches
			else:
				leg = goal
				_march_full_asked = d.marches


				_march_full_walked = -1
		_path_to(leg, d.pace())
	else:
		body.move_speed = d.pace()
	return true



func _up_in_building(p: Vector3) -> bool:
	if game == null:
		return false
	if BlockRoute.block_over(game, p) != null:
		return true
	return _storey_building_at(p) != null










func march_now() -> void :
	if net_stub or body == null or body.dead or body.downed or suspended\
	or body.carrier != null or has_target() or squad == null\
	or squad.drill == null or not squad.drill.walks(self):
		return
	match state:
		State.IN_COVER, State.MOVE_TO_COVER, State.PEEK, State.REPOSITION:
			if cp != null and cp.reserved_by == body:
				cp.reserved_by = null
				cp.last_released_at = _now()
			cp = null
			_why = "formation"
			_goto(State.ADVANCE)
		State.DIG:
			stop_digging()
	if state != State.ADVANCE or _meet_with != null:
		return
	_advance_hold = 0.0
	if self == squad.leader:

		_path_pending_dest = Vector3.INF
		_force_repath = true
	_think_formation()




func _firm_kneel(d: SQUAD_DRILL) -> bool:
	if d == null or not d.firm or cp != null or not has_order() or has_target():
		return false
	if body.is_moving() or in_danger():
		return false
	return body.global_position.distance_to(order_at) < ORDER_ARRIVE + 0.5






func _act_stack(delta: float) -> void :

	if direct_op == null and (squad == null or not (squad.breach == Squad.Breach.STACK\
	or squad.breach == Squad.Breach.PEEK or squad.breach == Squad.Breach.FRAG or squad.rush_on())):
		stack_at = Vector3.INF
		return
	body.set_lean(Vector3.ZERO, 0.0)
	body.set_stance(0.38)
	body.stop_aiming()
	var into: Vector3 = (direct_op.get("into") if direct_op != null else Vector3.INF) if direct_op != null\
	else (squad.breach_into if squad.breach_into != Vector3.INF else squad.cmd_at)
	if into == Vector3.INF or into == null:
		into = body.global_position - body.global_transform.basis.z
	var f: = _flat_dir(body.global_position, into)
	if f != Vector3.ZERO and not body.is_moving():
		body.face(f)
	if not body.is_moving():


		var off: = body.global_position.distance_to(stack_at)
		if off > 0.4 and off < 1.5:
			var p: = PackedVector3Array()
			p.append(stack_at)
			body.follow(p, Soldier.STRAFE_SPEED)
	else:
		body.face_travel()


	if POST_KEEP.file_fire(self, delta):
		return
	if has_target() and target_visible():
		body.aim(_target.chest_position(), delta)





func meet(mate: Soldier, at: Vector3, within: = 6.0) -> void :
	_meet_with = mate
	_meet_at = at
	_meet_until = _now() + within


func meeting() -> bool:
	return _meet_with != null


func end_meet() -> void :
	_meet_with = null
	_meet_at = Vector3.INF
	if formation_station:
		formation_station = false
		if body != null:
			body.end_station()



func _think_meet() -> bool:
	if _meet_with == null:
		return false
	if direct_on:
		body.end_station()
		end_meet()
		return false
	if not is_instance_valid(_meet_with) or _meet_with.dead or _meet_with.downed\
	or has_target() or in_danger() or _now() > _meet_until\
	or body.carrier != null:
		body.end_station()
		end_meet()
		return false

	if state != State.ADVANCE:
		if cp != null and cp.reserved_by == body:
			cp.reserved_by = null
			cp.last_released_at = _now()
		cp = null
		_goto(State.ADVANCE)
	var here: = body.global_position
	var mate: Vector3 = _meet_with.global_position
	body.face(_flat_dir(here, mate))
	body.stop_aiming()
	if _meet_at == Vector3.INF or Vector2(_meet_at.x - here.x, _meet_at.z - here.z).length() < 0.25:
		if body.is_moving():
			body.halt()
		return true
	body.keep_station(_meet_at, Vector3.ZERO)
	formation_station = true
	return true










var _hand_up_spot: = Vector3.INF
var _hand_up_close_at: = -1.0


func hand_up_go(man: Soldier) -> void :
	if meeting():
		end_meet()
	_hand_up_spot = Vector3.INF
	_hand_up_close_at = -1.0
	if state != State.HAND_UP:
		cover.release_all_for(body)
		cp = null
		_goto(State.HAND_UP)
	_repath_t = 0.0
	_force_repath = true


func _drop_hand_up() -> void :
	body.hand_up_clear()
	_hand_up_spot = Vector3.INF
	_hand_up_close_at = -1.0
	if state == State.HAND_UP:
		body.halt()
		_goto(State.ADVANCE)
		_advance_hold = 0.0



func _think_hand_up() -> bool:
	var man: Soldier = body.hand_up_to
	if man == null:
		if state == State.HAND_UP:
			_drop_hand_up()
		return false
	if direct_on:
		_drop_hand_up()
		return false
	if not is_instance_valid(man) or man.dead or man.downed or man.helped_by != body:
		_drop_hand_up()
		return false


	if body.hand_up_t >= 0.0:
		if _obeying():
			_drop_hand_up()
			return false
		return true
	if not man.lying_on() or not HAND_UP.still_free(self, man):
		_drop_hand_up()
		return false
	var here: = body.global_position


	_hand_up_spot = HAND_UP.spot_for(man, here, map)
	var gap: = Vector2(_hand_up_spot.x - here.x, _hand_up_spot.z - here.z).length()


	if body.suppression > HAND_UP.FEAR and gap > HAND_UP.CLOSE:
		_drop_hand_up()
		return false


	var tick: = float(Engine.get_physics_frames())
	if gap < 0.7:
		if _hand_up_close_at < 0.0:
			_hand_up_close_at = tick
	else:
		_hand_up_close_at = -1.0

	if gap < 0.2 or (_hand_up_close_at >= 0.0\
	and tick - _hand_up_close_at > 1.6 * Engine.physics_ticks_per_second):
		if HAND_UP.debug:
			print("[handupdebug] %s by %s: at %s, spot %s (%.2f off), his shoulder %s, chest %s" % [
				body.name, man.name, str(here.snapped(Vector3.ONE * 0.01)), 
				str(_hand_up_spot.snapped(Vector3.ONE * 0.01)), gap, 
				str(man.lying_shoulder(here).snapped(Vector3.ONE * 0.01)), 
				str(man.lying_chest().snapped(Vector3.ONE * 0.01))])
		body.halt()
		body.hand_up_begin(man)
		return true


	if gap < 1.6 and (map == null or map.walk_clear(here, _hand_up_spot)):
		if not body.is_moving() or _repath_t <= 0.0:
			_repath_t = 0.3
			body.follow(PackedVector3Array([_hand_up_spot]), Soldier.WALK_SPEED)
		return true
	if not body.is_moving() or _repath_t <= 0.0:
		_repath_t = 0.6
		_path_to(_hand_up_spot, Soldier.RUN_SPEED if gap > 2.5 else Soldier.WALK_SPEED)
	return true




func _act_hand_up(_delta: float) -> void :
	body.stop_aiming()
	body.set_lean(Vector3.ZERO, 0.0)
	var man: Soldier = body.hand_up_to
	if body.hand_up_t >= 0.0 or not is_instance_valid(man):
		return
	var to: = man.lying_shoulder(body.global_position) - body.global_position
	to.y = 0.0
	if body.is_moving() and to.length() > 1.8:
		body.face_travel()
	elif to.length_squared() > 0.01:
		body.face(to.normalized())


func _think_move_to_cover() -> void :
	if cp == null:
		_choose_cover(true, false, true)
		return



	if not body.is_moving() and body.global_position.distance_to(cp.position) < 0.55:
		_finish_cover_arrival()
		return
	if body.cover_body != null and body.cover_body.walked_to(cp):
		_finish_cover_arrival()
		return


	if SNAP.think(self):
		return





	if order_stops and _obeying() and cp == _order_slot and _order_fight()\
	and body.global_position.distance_to(cp.position) > ORDER_SLOT_RUN\
	and _order_bound():
		return














	if cp.carrier != null:
		_stuck_t = 0.0
		_dest_dist = 1000000000.0
		if not map.covers(cp.position)\
		or map.walk_clear(body.global_position, cp.position):
			var straight: = PackedVector3Array()
			straight.append(cp.position)
			body.follow(straight, Soldier.RUN_SPEED)
		elif _state_t > 0.3:
			_path_to(cp.position, Soldier.RUN_SPEED)
		return



	var up_now: bool = body.global_position.y > UPSTAIRS_Y
	if up_now != _was_upstairs:
		_was_upstairs = up_now
		_dest_dist = 1000000000.0
		_stuck_t = 0.0



	if _made_progress():
		_stuck_t = 0.0
	else:
		_stuck_t += think_dt
		if _stuck_t > 2.5:



















			if not _unwedged:
				_unwedged = true
				_stuck_t = 0.0
				_dest_dist = 1000000000.0
				_repath_t = 0.0
				_path_to(cp.position, Soldier.RUN_SPEED)








				var out: = _free_ground_near()






				var aloft: = out != Vector3.INF and not cp.upper and _aloft()
				if aloft:
					if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.unwedge_aloft"):
						unwedge_aloft += 1
				if out != Vector3.INF and not cp.upper and (OLD_UNWEDGE or not aloft)\
				and not (TrenchRuns.stable_on and in_trench()):
					var esc: = PackedVector3Array()
					esc.append(out)




					if _leg_open(out, cp.position):
						esc.append(cp.position)
					body.follow(esc, Soldier.RUN_SPEED)
				return
			_unwedged = false
			cp.reserved_by = null
			cp.last_released_at = _now() + 5.0
			cp = null
			_cover_cd = 0.0
			squad.release_move(self)
			if not _choose_cover(has_target(), false, true):
				_goto(State.ADVANCE)
				_advance_hold = 0.0
			return








	if has_target() and ( not _obeying() or (_order_fight() and cp == _bound_cp))\
	and _state_t > 0.7 and not _still_hides(cp, _target_pos):
		_invalid_t += think_dt
		if _invalid_t > 0.55:
			_invalid_t = 0.0
			_choose_cover(true, false, true)
			return
	else:
		_invalid_t = 0.0















	if body.is_moving():
		return

	if _state_t > 0.4:
		if body.global_position.distance_to(cp.position) < 0.55:
			_finish_cover_arrival()
		else:
			_path_to(cp.position, Soldier.RUN_SPEED)


			if body.path.is_empty() and _path_answered_no():


				if _obeying() and order_fights and cp != null and cp == _bound_cp:
					_resume_direct_order()
					return


				if _obeying():
					_drop_direct(true)
				_choose_cover(true, false, true)





func _finish_cover_arrival() -> void :
	if state != State.MOVE_TO_COVER or cp == null:
		return
	squad.release_move(self)
	_goto(State.IN_COVER)
	_peek_cd = randf_range(0.15, 0.55) * patience




	if cqb_on and has_target()\
	and body.global_position.distance_to(_target_pos) < CQB_SNAP_R:
		_peek_cd = randf_range(0.04, 0.16)
	_cover_cd = _dwell()



	if order_fights and cp == _bound_cp and _obeying():
		if not _order_stopping():
			_cover_cd = lerpf(ORDER_BOUND_DWELL.x, ORDER_BOUND_DWELL.y, 
				clampf((patience - 0.75) / 0.6, 0.0, 1.0))
		_direct_stalls = 0
		_slot_since = _now()


func _on_cover_entry_finished(point: CoverPoint) -> void :
	if body == null or point == null or cp != point\
	or state != State.MOVE_TO_COVER:
		return
	if not point.is_valid() or body.global_position.distance_to(point.position) > 0.55:
		return
	_finish_cover_arrival()












func _think_aid() -> bool:
	if body.aiding:
		if body.aid_act != SELF_AID.Act.DRESS:
			return false
		if _aid_threat(SELF_AID.BREAK_CLEAR):
			body.stop_aid("an enemy close")
			return false
		if trench_fight() and target_visible():
			body.stop_aid("a man in the ditch")
			return false
		if _now() - _last_hurt_at < 0.6 and cp != null and not _still_hides(cp, _hurt_from):
			body.stop_aid("shot from round the wall")
			return false
		return true


	if not SELF_AID.enabled or body.aid == null or cp == null or cp.carrier != null\
	or _state_t < 0.6:
		return false
	var i: int = body.aid.undressed()
	if i < 0 or body.aid.since(i) < body.aid.dress_after():
		return false
	if _aid_threat(SELF_AID.START_CLEAR) or trench_fight() or body.weapon_mounted()\
	or body.mounting_weapon:
		return false
	return body.start_aid()



func _aid_threat(r: float) -> bool:
	return has_target() and target_visible()\
	and body.global_position.distance_to(_target_pos) < r


func _think_in_cover() -> void :
	_other_wall_think()






	if _obeying() and not _order_fight():
		_resume_direct_order()
		return
	if _obeying() and _order_push_due():
		_push_on()
		return












	if _blind_hold <= 0.0:
		body.blind_fire = false



	if squad != null and squad.drill != null and not has_target()\
	and squad.drill.walks(self):
		if cp != null and cp.reserved_by == body:
			cp.reserved_by = null
			cp.last_released_at = _now()
		cp = null
		_why = "formation"
		_goto(State.ADVANCE)
		_advance_hold = 0.0
		return
	if cp == null:
		_why = "no-slot"
		_choose_cover(true, false, true)
		return

	if body.needs_reload()\
	or (body.ammo < body.cls.mag_size * 0.27 and not target_visible()):
		body.start_reload()


















	if on_wrong_side():
		_wrong_t += think_dt
		if _wrong_t > 0.5:
			_wrong_t = 0.0
			_why = "wrong-side"
			_choose_cover(has_target(), false, true)
			return
	else:
		_wrong_t = 0.0

	if _perch_move():
		return

	if _stair_post_move():
		return





	if _flanked():
		_flank_t += think_dt
	else:
		_flank_t = 0.0
	if _flank_t > FLANK_CONFIRM and _should_withdraw():
		_why = "flanked"
		_begin_withdraw()
		return





	if _flank_t > FLANK_CONFIRM and defending():
		_flank_t = - DEFEND_FLANK_WAIT
		_why = "flanked"
		if _choose_cover(has_target(), false, true):
			return




	if _think_aid():
		return














	if trench_fight():
		var post: = _grenade_aim()
		if post != Vector3.INF:
			_nade_cd = randf_range(TRENCH_NADE_LO, TRENCH_NADE_HI)
			cqb_nades += 1
			body.face(_flat_dir(body.global_position, post))
			body.start_throw(post)
			return
















		if BLIND_TACTICS.spam(self):
			_think_blind()
			if body.blind_fire:
				return
		if not target_visible()\
		and not (has_target() and _can_engage_from(cp, _target_pos)):
			_think_blind()
			return

	if not has_target():
		_no_target_t += think_dt

		if direct_on:
			DIRECT.hold_tick(self)
			return



		var wait: = 4.5 + patience * 3.5
		if TrenchRuns.polish_on and in_trench():
			wait = 18.0 + patience * 8.0
		if squad.known.is_empty():
			wait *= 0.5


		elif cqb_on and _close_contact_known():
			wait = maxf(wait, CQB_HOLD_WAIT + patience * 5.0)



































		if holds_a_bay() or (holds_a_house() and _in_house(body.global_position)):
			return


		if far_dir != Vector3.ZERO and FAR_FIRE.holds(self):
			_no_target_t = 0.0
			return
		if has_order():
			if body.global_position.distance_to(order_at) > ORDER_ARRIVE:
				wait = minf(wait, 0.7)
			else:
				return
		if _no_target_t > wait:
			_no_target_t = 0.0
			_why = "lull"


			if order_fights and _obeying():
				_resume_direct_order()
				return
			_goto(State.ADVANCE)
			_advance_hold = 0.0
		return
	_no_target_t = 0.0

	if direct_on and DIRECT.wall_tick(self):
		return









	if _flank_t <= FLANK_CONFIRM\
	and target_visible() and not _still_hides(cp, _target_pos):
		_invalid_t += think_dt
		if _invalid_t > 0.45:
			_invalid_t = 0.0
			_why = "uncovered"
			_choose_cover(true, false, true)
			return
	else:
		_invalid_t = 0.0




	if _should_withdraw():
		_why = "withdraw"
		_begin_withdraw()
		return











	var pinned_at: = (PIN_AT.x + discipline * PIN_AT.y) if pin_more_on else (0.55 + discipline * 0.35)
	if squad.wants_suppression(self):
		pinned_at = minf(pinned_at + PIN_FIRE_BONUS, PIN_CAP) if pin_more_on else pinned_at + 0.28
	var want_pinned: bool = body.suppression > (pinned_at - PIN_RELEASE)\
	if _pinned else body.suppression > pinned_at


	if _pinned and _pinned_t < PIN_MIN:
		want_pinned = true
	if want_pinned != _pinned:
		_pinned = want_pinned
		_pinned_t = 0.0
	if _pinned:




		_think_blind()
		return
	if _blind_hold <= 0.0:
		body.blind_fire = false




	if _now() - _last_hurt_at < 1.2 and not _still_hides(cp, _hurt_from):
		_why = "shot-from"
		_choose_cover(true, false, true)
		return

































	if has_order() and body.global_position.distance_to(order_at) > order_radius:
		_why = "order"
		if _choose_cover(true, false, false):
			return











	if _armour_exposed() and not _hunts_armour() and not _hunts_from_post() and _state_t > 0.8:
		_armour_flush += think_dt
		if _armour_flush > 0.6:
			_armour_flush = 0.0
			_cover_cd = 0.0
			_why = "armour"
			if _choose_cover(has_target(), false, true):
				return
	else:
		_armour_flush = 0.0


	if not defending() and squad.wants_flank(self) and _state_t > 1.2\
	and _worth_leaving_yet() and squad.request_move(self):
		_why = "flank"
		if _choose_cover(true, true):
			return
		squad.release_move(self)






	_bend_t -= think_dt
	if has_target() and cp != null and not cp.low and _is_dug(cp) and _bend_t <= 0.0\
	and _ditch_fight(_target_pos) and _worth_leaving_yet():



		_bend_t = BEND_LOOK * (BLIND_TACTICS.BEND_SOON if BLIND_TACTICS.spam_on and trench_fight() else 1.0)
		if _bend_near():
			_why = "to-bend"
			if _choose_cover(true):
				return



	if trench_moves_on and cp != null and cp.low and has_target():
		if _can_engage_from(cp, _target_pos):
			_bend_blind_t = 0.0
		else:
			_bend_blind_t += think_dt
			if _bend_blind_t > BEND_BLIND and _worth_leaving_yet():
				_bend_blind_t = 0.0
				_why = "bend-blind"
				if _choose_cover(true):
					return





	if _try_sally():
		return





	var rocket: = _rocket_aim()
	if rocket != Vector3.INF:
		_rpg_cd = _rpg_cooldown(_rocket_hull)
		body.face(_flat_dir(body.global_position, rocket))
		if body.start_rocket(rocket) and _rocket_hull:
			_track_armour(rocket)
		return



	var nade: = _grenade_aim()
	if nade != Vector3.INF:
		_nade_cd = randf_range(TRENCH_NADE_LO, TRENCH_NADE_HI)\
		if trench_fight() else randf_range(7.0, 13.0)
		body.face(_flat_dir(body.global_position, nade))
		body.start_throw(nade)
		return















	if cqb_on and _peek_cd > PEEK_MIN_DOWN and _mate_needs_cover():
		_peek_cd = PEEK_MIN_DOWN

	if _peek_cd > 0.0 and CQB_HOME.peek_now(self):
		_peek_cd = 0.0
	if _peek_cd > 0.0 or body.reloading or body.ammo <= 0 or body.jammed()\
	or body.suppression > PEEK_RISE:


		_think_blind()
		return




	if BLIND_TACTICS.burst_owed(self) and not CQB_HOME.peek_now(self):
		_think_blind()
		return

	if TrenchRuns.polish_on and in_trench() and body.blind_fire and _blind_hold > 0.0\
	and not cp.low:
		_think_blind()
		return






	if body.cls.has_bipod and mountable_cover(cp)\
	and not mount_can_bear(cp, _target_pos) and not _trench_swing(cp):






		_relay_t += think_dt
		if (_relay_t > RELAY_CONFIRM or not settle_on) and _worth_leaving_yet():
			_relay_t = 0.0
			_why = "traverse"
			if _choose_cover(true, false, true):
				return
		_think_blind()
		return
	_relay_t = 0.0




	if BLIND_TACTICS.spell(self):
		_spray_t = _now()
		_peek_cd = maxf(_peek_cd, PEEK_MIN_DOWN)
		_think_blind()
		if body.blind_fire:
			return







	if _blind_bias > 0.0 and cp != null and not (cp.kind == CoverPoint.Kind.HIGH and not _is_dug(cp)
			and not _side_blind(cp))\
			and not body.cls.has_bipod and not fire_saving()\
			and _target_conf >= 0.25 and randf() < _blind_bias:
		_spray_t = _now()
		_peek_cd = SPRAY_HOLD * randf_range(0.8, 1.2)
		_think_blind()
		if body.blind_fire:
			return


	if (_can_engage_from(fight_slot(), _target_pos) or LOOK_OVER.engages(self))\
	and not other_wall.crossing(body):
		_relook_t = 0.0
		_goto(State.PEEK)
		_exposed_t = 0.0




		_burst_left = int(randf_range(body.cls.burst_lo, body.cls.burst_hi + 1)
			+ discipline * body.cls.burst_lo * 0.6)
		if squad.wants_suppression(self):
			_burst_left += int(randf_range(2, 5) * body.cls.suppression_weight)

		_burst_left = FIGHT.pair(self, _afford_burst(_burst_left))
		_burst_pause = 0.0
	else:





		if SNAP.relook(self):
			return
		_think_blind()
















static var blind_bursts_on: = not (UserArgs.args.has("--oldblindbursts") or UserArgs.args.has("--oldtrenchhands"))

const BLIND_BURST: = Vector2(1.0, 2.0)

const BLIND_LONG: = Vector2(0.15, 0.3)
const BLIND_LONG_MUL: = Vector2(2.2, 3.4)

const BLIND_SHORT: = 0.12

const BLIND_BREATH: = Vector2(0.45, 1.15)

const BLIND_SEMI: = 0.4






var _blind_burst_live: = false
var _blind_breath: = 0.0
const BLIND_RAISE_MS: = 360






static var blind_still_on: = not (UserArgs.args.has("--oldblindwalk") or UserArgs.args.has("--oldtrenchhands"))
const BLIND_OFF_SLOT: = 0.6


const BLIND_START_SPEED: = 0.35





static func blind_burst(cls: SoldierClass, discipline_v: float, patience_v: = 1.0, 
		rng: RandomNumberGenerator = null) -> Vector2:
	var r: = func(lo: float, hi: float) -> float:
		return rng.randf_range(lo, hi) if rng != null else randf_range(lo, hi)
	if not blind_bursts_on:
		return Vector2(int(r.call(1.0, 3.0)), r.call(0.5, 1.3) * patience_v)
	var wild: = clampf(1.0 - discipline_v, 0.0, 1.0)
	var breath: float = r.call(BLIND_BREATH.x, BLIND_BREATH.y) * patience_v
	if cls.fire_interval >= BLIND_SEMI:
		return Vector2(int(r.call(1.0, 3.99)), breath)
	var base: = float(maxi(cls.burst_hi, 3))
	var roll: float = r.call(0.0, 1.0)
	var n: float
	if roll < lerpf(BLIND_LONG.x, BLIND_LONG.y, wild):
		n = base * r.call(BLIND_LONG_MUL.x, BLIND_LONG_MUL.y)
		breath *= 1.3
	elif roll > 1.0 - BLIND_SHORT:
		n = r.call(2.0, 3.99)
		breath *= 0.7
	else:
		n = base * r.call(BLIND_BURST.x, BLIND_BURST.y)
	return Vector2(maxi(int(n), 1), breath)











static var blind_ledge_on: = not (UserArgs.args.has("--oldblindledge") or UserArgs.args.has("--oldtrenchhands"))


const BLIND_TAKE_SCRIPT: = preload("res://scripts/units/blind_take.gd")
const BLIND_BODY_SCRIPT: = preload("res://scripts/units/blind_body.gd")





const HESCO_COVER: = preload("res://scripts/ai/hesco_cover.gd")
const BLIND_TACTICS: = preload("res://scripts/ai/blind_tactics.gd")
var btac_until: = 0.0
var btac_rest: = 0.0
var btac_spam_until: = 0.0

var btac_quiet_until: = 0.0
var _blind_wild: = Soldier.BLIND_SPREAD



const CQB_HOME: = preload("res://scripts/ai/cqb_home.gd")
var cqb_quick: = false


var cqb_kick_to: = Vector3.INF


var react_k: = 1.0


static var trench_aimed_on: = not UserArgs.args.has("--oldtrenchblind")
const LEDGE_EYE_UNDER: = 0.1


const LEDGE_STANCE_MIN: = 0.3


static func blind_stance(p: CoverPoint, man: Soldier, discipline_v: float) -> float:
	var stance: = 1.0 if p != null and (p.kind != CoverPoint.Kind.HIGH or p.low) else 0.0
	if p == null or p.kind == CoverPoint.Kind.HIGH:
		return stance


	if BLIND_TAKE_SCRIPT.enabled and p.brace_at.x < INF and BLIND_TAKE_SCRIPT.ready():
		return BLIND_BODY_SCRIPT.stance_for(p.brace_at.y - man.global_position.y)
	if blind_ledge_on and p.brace_at.x < INF:
		var h: = p.brace_at.y - man.global_position.y
		var eye: = h - LEDGE_EYE_UNDER
		var s: = (CoverPoint.STAND_EYE - eye) / (CoverPoint.STAND_EYE - CoverPoint.CROUCH_EYE)
		return clampf(s, LEDGE_STANCE_MIN, 1.0)
	stance = minf(stance, BLIND_STANCE)
	if TrenchRuns.polish_on and p.position.y < -0.5 and not man.seated:


		stance = 0.08 if discipline_v < 0.78 else BLIND_STANCE
	return stance























func _pinned_blind_ok() -> bool:
	return pin_more_on and _pinned and BLIND_TAKE_SCRIPT.enabled


func _think_blind() -> void :






	var held: = BodyTempo.goals_on and body.blind_fire and _blind_hold > 0.0
	var was_up: = body.blind_fire
	body.blind_fire = false
	if cp == null:
		return

	if not was_up and BLIND_TACTICS.quiet_rest(self):
		return



	if body.is_prone():
		return












	if trench_aimed_on and not cp.low and (in_trench() or _is_dug(cp)) and not _pinned_blind_ok()\
	and not BLIND_TACTICS.trench_ok(self):
		return





	if body.cls.has_bipod and not BLIND_TACTICS.gunner_may(self):
		return

	if BLIND_TACTICS.bolt_gun(self):
		return













	if cp.kind == CoverPoint.Kind.HIGH and not _is_dug(cp) and not _side_blind(cp):
		return
	if body.reloading or body.ammo <= 0 or body.jammed():
		return




	if OtherWall.on and cp.kind != CoverPoint.Kind.HIGH and not cp.low\
	and fight_slot().brace_at.x < INF and fight_crest().x == INF:
		return


	var station: = fight_slot().position
	if blind_still_on and Vector2(body.global_position.x - station.x, 
			body.global_position.z - station.z).length() > BLIND_OFF_SLOT:
		return





	if blind_still_on and not was_up\
	and Vector2(body._planar_velocity.x, body._planar_velocity.z).length() > BLIND_START_SPEED:
		return





	if cp.low and not _pinned and not BLIND_TACTICS.spamming(self) and not BLIND_TACTICS.latched(self):
		var mark: = _target_pos if has_target() else cqb_at
		if mark != Vector3.INF and _can_engage_from(cp, mark):
			return














	if trench_fight():
		if ammo_band >= Ammo.DRY:
			return
		var down: = cqb_at + Vector3.UP * 1.0

		if cp.low:
			body.set_lean(cp.lean_axis, TREE_BLIND_LEAN)
		var space_t: = body.get_world_3d().direct_space_state
		if not _clear(space_t, body.blind_muzzle(down), down):


			down = BLIND_TACTICS.spam_mark(self, space_t, down)
			if down == Vector3.INF:
				return

		if BLIND_TACTICS.too_steep(self, down):
			return
		if was_up and BLIND_TACTICS.mark_swung(self, down):
			return

		if BLIND_BODY_SCRIPT.burst_fired_on:
			body.blind_aim = down
		body.blind_fire = true
		body.blind_aim = down
		if not TrenchRuns.polish_on or not in_trench() or _blind_hold <= 0.0:
			_blind_hold = (3.0 + patience * 1.2) if TrenchRuns.polish_on and in_trench()\
			and not cp.low else BLIND_HOLD

		BLIND_TACTICS.hold_burst(self)

		body.face(_flat_dir(body.global_position, down if BLIND_TACTICS.take_fires(self) else cqb_at))
		if _burst_pause > 0.0:
			return
		if blind_bursts_on:


			if not _blind_burst_live:
				var b: = blind_burst(body.cls, discipline, patience)

				if BLIND_TACTICS.spamming(self):
					b = BLIND_TACTICS.spam_burst(b)
				if body.cls.has_bipod:
					b = BLIND_TACTICS.gunner_burst(self, b)
				_blind_wild = BLIND_TACTICS.wildness(self)
				_burst_left = _afford_burst(maxi(int(b.x), 3))
				_blind_breath = b.y * 0.6
				_blind_burst_live = true
			return
		if _burst_left <= 0:



			_burst_left = _afford_burst(int(randf_range(3, 7)))
			_burst_pause = randf_range(0.2, 0.55)
			return
		_burst_left -= 1
		_burst_pause = body.cls.fire_interval
		body.fire_at(down, Soldier.BLIND_SPREAD)
		return
	if not has_target():
		return







	if not held and fire_saving():
		return



	if not held and _target_conf < HESCO_COVER.blind_conf(game, cp, 0.25):
		return


















	var shot_at: = body.suppression >= BLIND_SUPPRESSION * (1.0 - _blind_bias)\
	or _now() - _last_hurt_at < 2.5\
	or _now() - _spray_t < SPRAY_HOLD
	var told_to: = squad.wants_suppression(self)
	var no_peek: = not _can_engage_from(fight_slot(), _target_pos)
	var trench_volley: = TrenchRuns.polish_on and in_trench()\
	and (body.blind_fire or _blind_hold > 0.0 or _peek_cd > 0.0)

	if not held and not (shot_at or told_to or no_peek or trench_volley or BLIND_TACTICS.latched(self)):
		return

	if not held and FIGHT.blind_far(self):
		return

	var at: = _target_pos + Vector3.UP * 1.0



	if body.cls.has_bipod and BLIND_TACTICS.planted(self):
		var gspace: = body.get_world_3d().direct_space_state
		var gm: = body.mounted_muzzle(at)
		var gend: = at
		if pin_more_on and gm.distance_to(at) > BLIND_NEAR_HIM + 1.0:
			gend = at - (at - gm).normalized() * BLIND_NEAR_HIM
		if not _clear(gspace, gm, gend):
			return
		if not body.gun_blind_now():
			body.gun_blind_from_ms = SimClock.ms()
		body.gun_blind_until_ms = SimClock.ms() + 700
		body.blind_aim = at
		if _burst_pause > 0.0:
			return
		if not _blind_burst_live:
			var gb: Vector2 = BLIND_TACTICS.gunner_burst(self, blind_burst(body.cls, discipline, patience))
			_blind_wild = BLIND_TACTICS.wildness(self)
			_burst_left = _afford_burst(int(gb.x))
			_blind_breath = gb.y
			_blind_burst_live = true
		return



	if body.cls.has_bipod and body.mounting_weapon and not (cp.low or _side_blind(cp))\
	and not BLIND_TACTICS.gun_lift(self):
		return



	if _side_blind(cp) or cp.low:
		body.set_lean(cp.lean_axis, TREE_BLIND_LEAN)



	var space: = body.get_world_3d().direct_space_state
	var muzzle: = body.blind_muzzle(at)


	if _corner_blind(cp):
		var step: = _corner_step()
		muzzle += Vector3(step.x - body.global_position.x, 0.0, step.z - body.global_position.z)




	var end: = at
	if pin_more_on and muzzle.distance_to(at) > BLIND_NEAR_HIM + 1.0:
		end = at - (at - muzzle).normalized() * BLIND_NEAR_HIM
	if not _clear(space, muzzle, end):

		BLIND_TACTICS.blocked(self)
		return

	if BLIND_TACTICS.too_steep(self, at):
		return


	if was_up and BLIND_TACTICS.mark_swung(self, at):
		TickCrew.stat(BLIND_TACTICS.stats, "mark_swung")
		return


	if BLIND_BODY_SCRIPT.burst_fired_on:
		body.blind_aim = at
	body.blind_fire = true
	body.blind_aim = at



	if not TrenchRuns.polish_on or not in_trench() or _blind_hold <= 0.0:
		_blind_hold = (3.0 + patience * 1.2) if TrenchRuns.polish_on and in_trench()\
		and not cp.low else BLIND_HOLD

	BLIND_TACTICS.hold_burst(self)
	body.face(_flat_dir(body.global_position, _target_pos))

	if _corner_blind(cp):
		var step: = _corner_step()
		if Vector2(step.x - body.global_position.x, step.z - body.global_position.z).length() > 0.15:
			return
	if _burst_pause > 0.0:
		return
	if blind_bursts_on:

		if not _blind_burst_live:
			var b: = blind_burst(body.cls, discipline, patience)


			if body.cls.has_bipod:
				b = BLIND_TACTICS.gunner_burst(self, b)
			_blind_wild = BLIND_TACTICS.wildness(self)
			_burst_left = _afford_burst(int(b.x))
			_blind_breath = b.y
			_blind_burst_live = true
		return
	if _burst_left <= 0:


		_burst_left = _afford_burst(int(randf_range(1, 3)))
		_burst_pause = randf_range(0.5, 1.3) * patience
		return
	_burst_left -= 1
	_burst_pause = body.cls.fire_interval
	body.fire_at(at, Soldier.BLIND_SPREAD)





func _blind_trigger() -> void :

	if BLIND_TACTICS.take_trigger(self):
		return
	if not _blind_burst_live:
		return

	var gunner: bool = body.gun_blind_until_ms > 0 and body.gun_blind_now()
	if not (body.blind_fire or gunner) or _burst_left <= 0:
		_blind_burst_live = false
		return
	if _burst_pause > 0.0 or not body.can_fire():
		return
	if not gunner and SimClock.ms() - body._blind_started_msec < BLIND_RAISE_MS:
		return


	if gunner and (SimClock.ms() - body.gun_blind_from_ms < BLIND_TACTICS.GUN_SETTLE_MS
			or not body.weapon_mounted() or absf(body.crouch_amount - BLIND_TACTICS.GUN_STANCE) > 0.1):
		return

	if _corner_blind(cp):
		var step: = _corner_step()
		if Vector2(step.x - body.global_position.x, step.z - body.global_position.z).length() > 0.15:
			return


	var before: = body._rounds_out
	body.fire_at(body.blind_aim, _blind_wild)
	if body._rounds_out == before:
		return
	_burst_left -= 1
	if _burst_left <= 0:
		_burst_pause = _blind_breath
		_blind_burst_live = false
	else:
		_burst_pause = body.cls.fire_interval


func _think_peek() -> void :
	_other_wall_think()
	if cp == null:
		_goto(State.MOVE_TO_COVER)
		return









	if has_target() and body.cls.has_bipod and mountable_cover(cp)\
	and not mount_can_bear(cp, _target_pos) and not _trench_swing(cp):






		_goto(State.IN_COVER)
		_relay_t += think_dt
		if (_relay_t > RELAY_CONFIRM or not settle_on) and _worth_leaving_yet():
			_relay_t = 0.0
			_why = "traverse"
			_choose_cover(true, false, true)
		return















	var min_up: = PEEK_MIN_UP * (0.75 + discipline * 0.5)
	if TrenchRuns.polish_on and in_trench():
		min_up = maxf(min_up, 3.2 + discipline * 1.8)

	var duck: = false
	if body.jam_down:



		duck = true
	elif not has_target():
		duck = _exposed_t > 1.1
	elif body.suppression > PEEK_DUCK:
		duck = true
	elif body.ammo <= 0:
		duck = true
	elif _burst_left <= 0 and _burst_pause <= 0.0 and _exposed_t > min_up:
		duck = true
	elif _exposed_t > (6.0 + discipline * 2.0 if TrenchRuns.polish_on and in_trench() else 2.6 + discipline * 1.6):
		duck = true
	elif not _can_engage_from(fight_slot(), _target_pos) and _exposed_t > 0.9:
		duck = true
	elif not _peek_hides(fight_slot(), _target_pos):






















		_peek_invalid_t += think_dt
		if _peek_invalid_t > 0.3:
			_peek_invalid_t = 0.0
			_goto(State.IN_COVER)
			_cover_cd = 0.0










			_peek_cd = maxf(_peek_cd, PEEK_MIN_DOWN)
			return
	else:
		_peek_invalid_t = 0.0

	if duck:
		_goto(State.IN_COVER)



		_peek_cd = maxf(randf_range(0.28, 1.0) * patience
			+ body.suppression * 1.6 * (1.4 - discipline), PEEK_MIN_DOWN)
		if body.ammo <= 0:
			body.start_reload()






func _think_manoeuvre() -> void :




	if cqb_on and target_visible()\
	and body.global_position.distance_to(_target_pos) < squad.bump_reach():
		_bump_at = _now()
	if cqb_on and _now() - _bump_at < BUMP_HOLD:
		_think_bumped()
		return

	var stage: Vector3 = squad.stage_for(self)
	var gap: = body.global_position.distance_to(stage)

	if _mnv_arrived and gap > (MNV_ARRIVE_OUT if settle_on else MNV_ARRIVE_IN):
		_mnv_arrived = false
	if gap < MNV_ARRIVE_IN:
		_mnv_arrived = true
	if _mnv_arrived:








		_mnv_pinned = false
		_mnv_was_pinned = false











		if arrive_run_on and cp != null and state == State.MOVE_TO_COVER:
			_why = "mnv-arrive"
			_think_move_to_cover()
			return
		_goto(State.IN_COVER if cp != null else State.ADVANCE)
		_why = "mnv-arrive"















		if arrive_run_on and cp == null and _now() < _arrive_bare_until:
			pass
		elif _choose_cover(true, false, cp == null or on_wrong_side() or not settle_on) and arrive_run_on\
		and cp != null and absf(cp.position.y - body.global_position.y) > ARRIVE_STOREY:
			cp.reserved_by = null
			cp.last_released_at = _now() + 5.0
			cp = null
			body.halt()
			_goto(State.ADVANCE)
			_arrive_bare_until = _now() + ARRIVE_BARE_S


		if cp == null and squad.bounding and squad.bound_bare and prone_ai != null\
		and not body.is_prone():
			prone_ai.stop_here()
		return











	var clear_at: = MNV_CLEAR if settle_on else MNV_PIN
	var settled: = MNV_PIN_MIN if settle_on else 0.0
	if _mnv_pinned:












		if on_wrong_side():
			_mnv_pinned = false
			_mnv_was_pinned = true
			_why = "mnv-pinned"
			_choose_cover(true, false, true)
			return
		if body.suppression > clear_at or _settled_in() < settled:
			_why = "mnv-pinned"


			_choose_cover(true, false, cp == null or not settle_on)
			return
		_mnv_pinned = false
		_mnv_was_pinned = true
	elif body.suppression > MNV_PIN:
		_mnv_pinned = true
		_why = "mnv-pinned"
		_choose_cover(true, false, cp == null or not settle_on)
		return

	if state != State.MANOEUVRE:








		_why = "mnv-resume" if _mnv_was_pinned else ("mnv-unbump" if _mnv_was_bumped else "mnv-go")
		_mnv_was_pinned = false
		_mnv_was_bumped = false
		_goto(State.MANOEUVRE)
		cover.release_all_for(body)
		cp = null
		_repath_t = 0.0

	if body.is_moving() and _repath_t > 0.0:
		return
	_repath_t = 1.1
	_path_to(stage, Soldier.RUN_SPEED)
	if body.path.is_empty() and _path_answered_no():



		_goto(State.ADVANCE)




func _think_bumped() -> void :
	_mnv_pinned = false
	_mnv_was_bumped = true
	match state:
		State.IN_COVER: _think_in_cover()
		State.PEEK: _think_peek()
		State.MOVE_TO_COVER, State.REPOSITION: _think_move_to_cover()
		State.LAST_STAND: _think_last_stand()
		State.WITHDRAW: _think_withdraw()
		State.SALLY: _think_sally()
		_:
			_why = "bumped"
			_choose_cover(true, false, true)




func engaged_on_flank() -> bool:
	return cqb_on and _now() - _bump_at < BUMP_HOLD




func _close_contact_known() -> bool:
	var here: = body.global_position
	for id in squad.known:
		var k: Dictionary = squad.known[id]
		if here.distance_squared_to(k.pos) < CQB_HOLD_R * CQB_HOLD_R:
			return true
	return false




func _mate_needs_cover() -> bool:
	if not squad.in_contact():
		return false
	var here: = body.global_position
	for m in squad.members:
		if m == self or not is_instance_valid(m) or m.body == null or m.body.dead\
		or m.body.downed:
			continue
		if m.body.global_position.distance_squared_to(here) > COVER_MATE_R * COVER_MATE_R:
			continue
		if m.body.reloading or m.body.jammed() or m._pinned\
		or m.state == State.MOVE_TO_COVER or m.state == State.REPOSITION:
			return true
	return false






func jam_wants_down() -> bool:
	return state == State.PEEK and cp != null and (_pinned or body.under_fire())











func _should_withdraw() -> bool:
	if _withdraw_cd > 0.0:
		return false






	if _must_hold_trench():
		return false






	if holds_a_house() and _in_house(body.global_position):
		return false
	if squad.order_of(self) == Squad.Order.MANOEUVRE:
		return false
	if squad.my_casualty(self) != null:
		return false



	if defending():
		return false




	if order_fights and _obeying():
		return false


















	if _flank_t > FLANK_CONFIRM:
		return _worth_leaving_yet()





	if not has_target():
		return false
	if body.suppression < WITHDRAW_SUPPRESSION * (0.6 + discipline * 0.7):
		return false


	if body.global_position.distance_to(_target_pos) > body.cls.ideal_range * 0.8:
		return false
	return _now() - _last_hurt_at < 3.0 or not _still_hides(cp, _target_pos)















func _begin_withdraw() -> void :
	var here: = body.global_position
	var live: = _live_threats()




	var focus: = _target_pos
	if not live.is_empty():
		var sum: = Vector3.ZERO
		for t in live:
			sum += t
		focus = sum / float(live.size())
	var away: = _flat_dir(focus, here)
	var best: CoverPoint = null
	var best_score: = -1000000000.0





	var dug_only: = in_trench()
	for p: CoverPoint in cover.near(here, 13.0, body.team):
		if not p.is_free(body):
			continue



		if storey_veto(p):
			continue
		if dug_only and not _is_dug(p):
			continue
		var d: = here.distance_to(p.position)
		if d < 2.0 or d > 13.0:
			continue
		var dir: = _flat_dir(here, p.position)
		if dir.dot(away) < 0.35:
			continue





		if not _is_dug(p) and _wrong_side(p, live) > WRONG_SIDE:
			continue
		var score: = dir.dot(away) * 3.0 - d * 0.12
		score += (p.position.distance_to(focus) - here.distance_to(focus)) * 0.22


		var worst: = 1.0
		for t in live:
			worst = minf(worst, p.protection_from(t))
		score += worst * 3.0
		score -= map.exposure_at(body.team, p.position) * 1.4
		if score > best_score:
			best_score = score
			best = p
	_withdraw_cd = WITHDRAW_COOLDOWN




	_flank_t = 0.0
	squad.release_move(self)
	if best == null:

		return
	_take(best)

	_path_to(best.position, Soldier.STRAFE_SPEED)
	_cover_cd = COVER_COMMIT
	_goto(State.WITHDRAW)


func _think_withdraw() -> void :
	if cp == null or _state_t > WITHDRAW_TIME\
	or ( not body.is_moving()
			and body.global_position.distance_to(cp.position) < 0.9):
		_goto(State.IN_COVER if cp != null else State.ADVANCE)
		_cover_cd = _dwell()
		_peek_cd = randf_range(0.2, 0.7) * patience
		return
	if not body.is_moving():
		_path_to(cp.position, Soldier.STRAFE_SPEED)
		if body.path.is_empty() and _path_answered_no():
			_goto(State.IN_COVER if cp != null else State.ADVANCE)






func _act_withdraw(delta: float) -> void :
	body.set_lean(Vector3.ZERO, 0.0)
	body.set_stance(0.28)
	var look: = _target_pos if has_target() else\
	body.global_position - body.velocity
	body.face(_flat_dir(body.global_position, look))
	if not has_target():
		body.stop_aiming()
		return
	var aim_at: = _target_pos + Vector3.UP * 1.25
	if target_visible():
		aim_at = _target.chest_position()
	body.aim(aim_at, delta)
	_try_hipfire(delta, aim_at)























func _try_hipfire(delta: float, aim_at: Vector3, volume: = false) -> void :
	_hipfire_cd -= delta
	if _hipfire_cd > 0.0:
		return
	if not target_visible():
		if not volume:
			return


		if _now() - _target_last_seen() > VOLUME_MEMORY:
			return










	if fire_saving() and not trench_fight():
		return
	if body.reloading or body.ammo <= 0 or body.throwing:
		if body.needs_reload():
			body.start_reload()
		return
	var fire_range: = body.cls.sight_range if state == State.ESCORT else HIPFIRE_RANGE
	if body.global_position.distance_to(_target_pos) > fire_range:
		return


	if not _live_shot(aim_at) and not ESCORT_COVER.into_smoke(self, aim_at):
		return
	if state == State.ESCORT:
		if not body.can_fire() or not _rescue_fire_lane_clear(aim_at):
			return


		if _burst_left <= 0:
			_burst_left = _afford_burst(body.cls.burst_hi + 2)
		body.fire_at(aim_at, Soldier.HIPFIRE_SPREAD)
		_burst_left -= 1
		_hipfire_cd = body.cls.fire_interval if _burst_left > 0 else 0.32
		return


	_hipfire_cd = HIPFIRE_INTERVAL * randf_range(0.7, 1.5) * (1.6 - aggression) * _hipfire_gap

	if cqb_on and body.global_position.distance_to(_target_pos) < CQB_SNAP_R:
		_hipfire_cd *= 0.55


	if not volume and CQB_HOME.entry_fire(self, aim_at):
		_hipfire_cd = HIPFIRE_INTERVAL * CQB_HOME.ENTRY_FIRE_CD
		body.fire_at(aim_at, CQB_HOME.ENTRY_FIRE_SPREAD)
		return
	if volume:
		_hipfire_cd *= VOLUME_CADENCE
	body.fire_at(aim_at, Soldier.HIPFIRE_SPREAD)


func _rescue_fire_lane_clear(at: Vector3) -> bool:
	var casualty = squad.my_escort_of(self)
	var r = squad.rescuer.get(casualty)
	if not squad._escortable(casualty, r):
		return false
	var origin: = body.muzzle_origin(at)
	var dir: = (at - origin).normalized()
	for man: Soldier in [r.body, casualty.body]:
		var points: = man.shoulder_points()
		var center: Vector3 = (points[0] + points[1]) * 0.5
		var along: = (center - origin).dot(dir)
		if along > 0.0 and along < 3.0\
		and (origin + dir * along).distance_to(center) < 0.46:
			return false
	return true


func _think_last_stand() -> void :


	if order_fights and _obeying():
		_resume_direct_order()
		return
	if _choose_cover(true, false, true):
		return
	if not has_target():
		_goto(State.ADVANCE)







const RESCUE_STATION_NEAR: = 0.55


const RESCUE_SAME_FLOOR: = 1.0
static var OLD_THROUGH_FLOOR: = UserArgs.args.has("--oldthroughfloor")


const RESCUE_STATION_WAIT: = 2.5

var _rescue_close_at: = -1.0



static var rescue_clock_old: = UserArgs.args.has("--oldrescueclock")







func _drag_other_mate(casualty) -> Soldier:
	if squad == null:
		return null
	for e in squad.escort:
		if e != self and is_instance_valid(e) and squad.escort[e] == casualty and is_instance_valid(e.body):
			return e.body
	return null



const DRAG_PLAN_AT: = 8.0


var _drag_take_no: = 0





func _drag_take_goal(c: Soldier) -> Vector3:
	if not body.drag_take_on() or _drag_take_no == c.get_instance_id()\
	or body.global_position.distance_to(c.global_position) > DRAG_PLAN_AT:
		return Vector3.INF
	if not body.drag_planned(c) and not body.drag_plan(c, _pick_drag_destination(c)):
		return Vector3.INF
	var g: Vector3 = body.drag_goal(c)
	if g == Vector3.INF:
		return g
	var place: Vector3 = body.drag_body.hold_at
	var refused: = map != null and map.covers(place) and map.is_solid_world(place)
	if not refused and Soldier.tow_lip_on and game != null and game.trench != null\
	and game.trench.runs != null:
		var runs: TrenchRuns = game.trench.runs
		var cp: = c.global_position
		refused = runs.near(place, 1.2)\
		and (runs.sdf(place.x, place.z) < 0.0) != (runs.sdf(cp.x, cp.z) < 0.0)
	if refused:
		if not body.drag_running_in():
			body.drag_unplan()
			_drag_take_no = c.get_instance_id()
		return Vector3.INF
	return g








const TOW_SLACK_GRACE: = 1.5
const TOW_SLACK_GAIN: = 0.05
static var tow_slack_watch: = not UserArgs.args.has("--oldtowslack")
var _tow_slack_best: = INF
var _tow_slack_t: = 0.0
var _tow_slack_since: = -1.0


func _tow_slack_stuck(slack: float, delta: float) -> bool:
	if not tow_slack_watch:
		return false
	if _tow_slack_since != _drag_since or slack <= 0.45:
		_tow_slack_since = _drag_since
		_tow_slack_best = slack
		_tow_slack_t = 0.0
		return false
	if slack < _tow_slack_best - TOW_SLACK_GAIN:
		_tow_slack_best = slack
		_tow_slack_t = 0.0
		return false
	_tow_slack_t += delta
	return _tow_slack_t > TOW_SLACK_GRACE


func _rescue_goal(c: Soldier) -> Vector3:
	if not Soldier.tow_trail_on:
		return c.global_position

	var take_goal: = _drag_take_goal(c)
	if take_goal != Vector3.INF:
		return take_goal
	var s: = c.rescue_station()
	if map != null and map.covers(s) and map.is_solid_world(s):
		return c.global_position



	if Soldier.tow_lip_on and game != null and game.trench != null\
	and game.trench.runs != null:
		var runs: TrenchRuns = game.trench.runs
		var cp: = c.global_position
		if runs.near(s, 1.2)\
		and (runs.sdf(s.x, s.z) < 0.0) != (runs.sdf(cp.x, cp.z) < 0.0):
			return cp
	return s


func _think_rescue(casualty) -> void :
	var c: Soldier = casualty.body
	if c.dead or not c.downed:
		squad.end_rescue(casualty)
		_goto(State.ADVANCE)
		return

	match state:
		State.RESCUE_GO:


			if body.drag_running_in():
				return




			if body.suppression > Squad.FEAR_SUPPRESSION and direct_op == null:
				_mass_path_failed()
				return
			var gap: = body.global_position.distance_to(c.global_position)






			var goal: = _rescue_goal(c)





			var at_goal: = Vector2(body.global_position.x - goal.x, 
				body.global_position.z - goal.z).length() < RESCUE_STATION_NEAR\
				and (OLD_THROUGH_FLOOR or absf(body.global_position.y - c.global_position.y) < RESCUE_SAME_FLOOR)\
				and not body.drag_way_in()\
				or body.drag_hold_here(c)
			if gap < 2.6:
				if _rescue_close_at < 0:
					_rescue_close_at = _now()
			else:
				_rescue_close_at = -1
			var waited: = _rescue_close_at >= 0\
			and (_now() - _rescue_close_at) * (0.001 if rescue_clock_old else 1.0) > RESCUE_STATION_WAIT



			var same_ground: = not Soldier.tow_lip_on\
			or absf(body.global_position.y - c.global_position.y) < 0.6
			if at_goal or (gap < 1.5 and same_ground and (waited or not Soldier.tow_trail_on)):


				if not c.rescue_ready():
					body.halt()
					return
				_drag_dest = _pick_drag_destination(c)
				_drag_from = c.global_position
				c.rescue_holder = body
				body.drag_target = c
				c.being_dragged = true
				c.set_drag_pose()
				_goto(State.RESCUE_DRAG)
				_drag_since = _now()
				_drag_block_t = 0.0
				_tow_wait_since = -1
				_path_to(_drag_dest, Soldier.DRAG_SPEED)
				return
			if not body.is_moving() or _repath_t <= 0.0:
				_repath_t = 0.7
				_path_to(goal, Soldier.RUN_SPEED)

		State.RESCUE_DRAG:












			if body.rescue_grip_busy():
				_drag_since = _now()
				return



			if body.lip_refused:
				body.lip_refused = false
				note_drag_exit("the way on climbs out of a trench")
				note_drag_state("trench lip", body.global_position.distance_to(_drag_dest), 
					(_now() - _drag_since) * 0.001)
				_begin_treatment(c)
				body.halt()
				return


			if DragAway.on:
				if DragAway.nearer(c.global_position, _drag_from, 
						DragAway.in_reach(squad.threat_positions(_storey()), _drag_from)) > DragAway.NEARER:
					if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.drag_astray"):
						drag_astray += 1
					note_drag_exit("taken nearer the enemy than he lay")
					note_drag_state("nearer", body.global_position.distance_to(_drag_dest), 
						(_now() - _drag_since) * 0.001)
					_begin_treatment(c)
					body.halt()
					return
				match DragAway.astray(body, c, _drag_from, _drag_dest, _path_pending_dest, map != null):
					1:
						if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.drag_astray"):
							drag_astray += 1
						_force_repath = true
						_path_to(_drag_dest, Soldier.DRAG_SPEED)
					2:
						if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.drag_astray"):
							drag_astray += 1
						note_drag_exit("carried past the point picked")
						note_drag_state("past", body.global_position.distance_to(_drag_dest), 
							(_now() - _drag_since) * 0.001)
						_begin_treatment(c)
						body.halt()
						return
			if body.global_position.distance_to(_drag_dest) < 0.9 and _tow_settled(c):
				note_drag_exit("arrived at the point picked")
				note_drag_state("arrived", body.global_position.distance_to(_drag_dest), 
					(_now() - _drag_since) * 0.001)
				_begin_treatment(c)
				body.halt()
				return
			if not body.is_moving():
				_path_to(_drag_dest, Soldier.DRAG_SPEED)
				if body.path.is_empty():




					if not _path_answered_no():
						if (_now() - _drag_since) * (0.001 if rescue_clock_old else 1.0) < DRAG_PATH_GRACE:
							body.halt()
							return
						note_drag_exit("no answer inside the grace")
						note_drag_state("no answer", 
							body.global_position.distance_to(_drag_dest), 
							(_now() - _drag_since) * 0.001)
						_begin_treatment(c)
						return

					note_drag_exit("no route to it")
					note_drag_state("no route", body.global_position.distance_to(_drag_dest), 
						(_now() - _drag_since) * 0.001)
					_begin_treatment(c)

		State.RESCUE_HEAL:
			if _heal_t >= heal_time():
				c.revive()
				Veterancy.credit_revive(game, body, c)
				squad.end_rescue(casualty)
				_goto(State.ADVANCE)
				_advance_hold = 0.0
















func _think_escort(casualty) -> void :
	var c: Soldier = casualty.body
	var r = squad.rescuer.get(casualty)
	if c.dead or not c.downed or r == null or not is_instance_valid(r):
		squad.escort.erase(self)
		_goto(State.ADVANCE)
		return

	var party: Soldier = r.body
	if _escort_side == 0:


		var to_him: = body.global_position - party.global_position
		_escort_side = 1 if to_him.dot(party.global_transform.basis.x) >= 0.0 else -1



		for e in squad.escort:
			if e != self and squad.escort[e] == casualty and e.escort_side() == _escort_side:
				_escort_side = - _escort_side
				break

















	var mark: = _escort_station(party)
	var gap: = body.global_position.distance_to(mark)
	if gap > Squad.ESCORT_CLOSE or not party.active_drag() or not _escort_walk_clear(mark):
		body.end_station()

		if not body.is_moving() or _repath_t <= 0.0:
			_repath_t = 0.45
			_path_to(mark, Soldier.RUN_SPEED)
	else:
		body.keep_station(mark, party.velocity)



func _escort_station(party: Soldier) -> Vector3:
	var p: = party.global_position\
	+ party.global_transform.basis.x * ((Squad.ESCORT_BESIDE if _escort_side > 0 else Squad.ESCORT_OUTER) * float(_escort_side))
	if _escort_side > 0:
		p += party.global_transform.basis.z * Squad.ESCORT_LEAD
	p.y = party.global_position.y
	if TrenchRuns.stable_on and game != null and game.trench != null\
	and game.trench.runs != null and party.global_position.y < -0.5:
		var runs: TrenchRuns = game.trench.runs
		var origin: = party.global_position
		var a: = Vector2(origin.x, origin.z)
		if runs.contains(origin):


			if runs.sdf(p.x, p.z) >= -0.35 or not runs._clear(a, Vector2(p.x, p.z), 0.28):
				var rear: = origin + party.global_transform.basis.z * (1.3 if _escort_side > 0 else 2.2)
				rear.y = origin.y
				if runs.sdf(rear.x, rear.z) < -0.35 and runs._clear(a, Vector2(rear.x, rear.z), 0.28):
					p = rear
				else:
					for i in 4:
						p = origin.lerp(p, 0.5)
						if runs.sdf(p.x, p.z) < -0.28 and runs._clear(a, Vector2(p.x, p.z), 0.28):
							break
					if not runs.contains(p):
						p = origin



	elif escort_wall_on and map != null and map.covers(party.global_position)\
	and map.covers(p) and not map.walk_clear(party.global_position, p):
		var origin: = party.global_position
		var rear: = origin + party.global_transform.basis.z * (1.3 if _escort_side > 0 else 2.2)
		rear.y = origin.y
		if map.covers(rear) and map.walk_clear(origin, rear):
			p = rear
		else:
			for i in 4:
				p = origin.lerp(p, 0.5)
				if map.walk_clear(origin, p):
					break
	return p









static var escort_wall_on: = not UserArgs.args.has("--oldescortwalk")


func _escort_walk_clear(mark: Vector3) -> bool:
	var here: = body.global_position
	if TrenchRuns.stable_on and in_trench() and game.trench.runs != null:
		return game.trench.runs._clear(Vector2(here.x, here.z), Vector2(mark.x, mark.z), 0.28)
	if not escort_wall_on or map == null or not map.covers(here) or not map.covers(mark):
		return true
	return map.walk_clear(here, mark)



func escort_side() -> int:
	return _escort_side






































































func _act_escort(_delta: float) -> void :
	var casualty = squad.my_escort_of(self)
	var r = squad.rescuer.get(casualty)
	if not squad._escortable(casualty, r):
		squad._drop_escort(self)
		body.escort_touch = null
		return
	var party: Soldier = r.body
	var mark: = _escort_station(party)
	var gap: = body.global_position.distance_to(mark)
	var towing: bool = r.state == State.RESCUE_DRAG and party.active_drag()
	var beside: bool = towing and gap < (1.1 if body._escort_point >= 0 else 0.85)\
	and _escort_walk_clear(mark)
	if not beside:
		body.clear_escort_gait()
		body.escort_touch = null


		if r.state == State.RESCUE_HEAL and gap < 2.0:
			body.end_station()
			body.halt()
			body.set_stance(0.72)
			if has_target():
				body.face(_flat_dir(body.global_position, _target_pos))
				var at: = _target_pos + Vector3.UP
				body.aim(at, _delta)
				_try_hipfire(_delta, at, true)
			else:
				body.stop_aiming()
			return
		body.end_station()
		if not body.is_moving() or _repath_t <= 0.0:
			_repath_t = 0.45
			_path_to(mark, Soldier.RUN_SPEED)
		_act_moving(_delta)
		return
	body.set_escort_gait()

	body.drag_mate_walk(_escort_side, _drag_other_mate(casualty))
	body.keep_station(mark, party.velocity)
	body.escort_touch = party if _escort_side > 0 and r.state == State.RESCUE_DRAG else null
	body.set_lean(Vector3.ZERO, 0.0)
	var clip: = body.escort_clip_weight()


	body.set_stance(lerpf(ESCORT_STILL_CROUCH, 0.65 if _escort_side > 0 else 0.0, clip))

	var face: = Vector3.ZERO
	if has_target():
		face = _flat_dir(body.global_position, _target_pos)
	if face == Vector3.ZERO:
		if r != null and is_instance_valid(r):



			face = - r.body.global_transform.basis.z
	if face != Vector3.ZERO:
		body.face(face)





	if not has_target():
		body.stop_aiming()
		return
	var aim_at: Vector3 = _target_pos + Vector3.UP * 1.0
	if target_visible():
		aim_at = _target.chest_position()
	body.aim(aim_at, _delta)
	_try_hipfire(_delta, aim_at, true)



func _begin_treatment(c: Soldier) -> void :
	c.being_dragged = false
	c.being_healed = true
	c.rescue_holder = body
	body.heal_target = c
	_heal_t = 0.0
	_goto(State.RESCUE_HEAL)
	body.drag_target = null
	body.drag_blend = 0.0
	if body._pose != null:
		body._pose.drag = 0.0



	var wound: = c.wound_point()
	var side: = c.global_transform.basis.x * 0.58
	var a: = wound + side
	var b: = wound - side
	a.y = body.global_position.y
	b.y = a.y
	_heal_station = a if body.global_position.distance_squared_to(a) < body.global_position.distance_squared_to(b) else b
	if map != null and map.is_solid_world(_heal_station):
		_heal_station = b if _heal_station == a else a
		if map.is_solid_world(_heal_station):
			_heal_station = wound - _flat_dir(body.global_position, wound) * 0.58
			_heal_station.y = body.global_position.y


	var reachable: Vector3 = TREAT_WALK.station(self, c)
	if reachable != Vector3.INF:
		_heal_station = reachable
	body.heal_target = null
	body.halt()









const TOW_SETTLE_WAIT: = 2.5
var _tow_wait_since: = -1


func _tow_settled(c: Soldier) -> bool:
	if not Soldier.tow_lip_on or absf(c.global_position.y - body.global_position.y) < 0.35:
		_tow_wait_since = -1
		return true
	var now: = Engine.get_physics_frames()
	if _tow_wait_since < 0:
		_tow_wait_since = now
	return float(now - _tow_wait_since) / float(Engine.physics_ticks_per_second)\
	> TOW_SETTLE_WAIT






static func _crosses_channel(runs: TrenchRuns, a: Vector3, b: Vector3) -> bool:
	var flat: = Vector2(b.x - a.x, b.z - a.z)
	var total: = flat.length()
	if total < 0.05:
		return false
	var dir: = flat / total
	var t: = 0.25
	while t < total - 0.25:
		var d: = runs.sdf(a.x + dir.x * t, a.z + dir.y * t)
		if d < 0.0:
			return true
		t += maxf(d, 0.25)
	return false
















func _self_extract(delta: float) -> void :
	_crawl_cd -= delta

	if body.rope_by != null:
		return
	if body.being_dragged or body.being_healed:
		body.stop_crawl()
		return
	if body.crawling or _crawl_cd > 0.0:
		return


	_crawl_cd = 1.4
	if body.crawl_effort() <= 0.06:
		return








	if _defers_crawl():
		crawl_due = true
		return
	var dest: = _pick_crawl_destination()
	if dest != Vector3.INF:
		body.start_crawl(dest)



var crawl_due: = false


func _defers_crawl() -> bool:
	if _has_stamps < 0:
		_stamps_grenades()
	return _has_stamps == 1



func serve_crawl_decision() -> bool:
	if not crawl_due:
		return false
	crawl_due = false
	if body == null or not is_instance_valid(body) or body.dead\
	or not body.downed or body.being_dragged or body.being_healed or body.rope_by != null\
	or body.crawling:
		return true
	var dest: = _pick_crawl_destination()
	if dest != Vector3.INF:
		body.start_crawl(dest)
	return true






func _pick_crawl_destination() -> Vector3:
	var threats: = squad.threat_positions(_storey())
	var here: = body.global_position
	var space: = body.get_world_3d().direct_space_state

	var low: = here + Vector3.UP * 0.3
	var best: = Vector3.INF
	var best_score: = 0.6








	var runs: TrenchRuns = game.trench.runs if Soldier.prone_lip_on and game != null\
	and game.trench != null and game.trench.runs != null else null
	var in_line: bool = runs != null and here.y < -0.5 and game.trench.contains_point(here)
	var my_line: = runs.system_at(Vector2(here.x, here.z)) if in_line else -1

	for p: CoverPoint in cover.near(here, CRAWL_RANGE, body.team):
		var d: = here.distance_to(p.position)
		if d < CRAWL_MIN or d > CRAWL_RANGE:
			continue


		if not map.walk_clear(here, p.position):
			continue
		if runs != null:
			if in_line != _is_dug(p):
				continue
			if in_line:
				if my_line >= 0:
					var their: = runs.system_at(Vector2(p.position.x, p.position.z))
					if their >= 0 and their != my_line:
						continue
			elif _crosses_channel(runs, here, p.position):
				continue




		var score: = - d * 0.9
		if threats.is_empty():
			score += (map.exposure_at(body.team, here)
				- map.exposure_at(body.team, p.position)) * 2.5
		else:
			var seen_now: = 0
			var seen_there: = 0
			for t in threats:
				var eye: Vector3 = t + Vector3.UP * 1.2
				if _clear(space, low, eye):
					seen_now += 1
				if _clear(space, p.position + Vector3.UP * 0.3, eye):
					seen_there += 1

			score += float(seen_now - seen_there) * 3.6
		if score > best_score and ( not Soldier.prone_lip_on or body.prone_ground_ok(p.position - here, p.position)):
			best_score = score
			best = p.position
	return best


func _pick_drag_destination(c: Soldier) -> Vector3:

	if direct_op != null and direct_op.get("home") != null and direct_op.get("home") != Vector3.INF:
		return direct_op.get("home")
	var threats: = squad.threat_positions(_storey())


	if DragAway.on:
		threats = DragAway.in_reach(threats, c.global_position)

	if far_dir != Vector3.ZERO:
		var far: = FAR_FIRE.proxy(self)
		if far != Vector3.INF:
			threats = threats.duplicate()
			threats.append(far)
	var here: = c.global_position
	var best: CoverPoint = null
	var best_score: = -1000000000.0
	var space: = body.get_world_3d().direct_space_state















	var in_line: bool = game != null and game.trench != null\
	and game.trench.contains_point(here) and here.y < -0.5





	var runs: TrenchRuns = game.trench.runs if Soldier.tow_lip_on and game != null\
	and game.trench != null and game.trench.runs != null else null
	var my_line: = runs.system_at(Vector2(here.x, here.z)) if runs != null and in_line else -1


	var post: = order_at if defending() else Vector3.INF
	for p: CoverPoint in cover.near(here, 15.0, body.team):
		var d: = here.distance_to(p.position)
		if d < 1.5 or d > 15.0:
			continue
		if in_line and not _is_dug(p):
			continue
		if runs != null:
			if in_line:
				if my_line >= 0:
					var their: = runs.system_at(Vector2(p.position.x, p.position.z))
					if their >= 0 and their != my_line:
						continue
			elif not _is_dug(p) and _crosses_channel(runs, here, p.position):
				continue
		if post != Vector3.INF and not _holds_reach(p.position, DEFEND_RESCUE):
			continue

		if DragAway.on and not DragAway.allowed(here, p.position, threats):
			continue
		var score: = - d * 0.25
		if threats.is_empty():
			score -= map.exposure_at(body.team, p.position) * 1.5
		else:
			var safe: = true
			var screened: = true
			var gain: = 0.0
			for t in threats:
				if _clear(space, p.position + Vector3.UP * 0.5, t + Vector3.UP * 1.2):
					safe = false



					if not game.smoke_blocks(t + Vector3.UP * 1.2, p.position + Vector3.UP * 0.5):
						screened = false
				gain += p.position.distance_to(t) - here.distance_to(t)
			if not safe:
				score -= 2.5 if screened else 6.0
			score += gain / float(threats.size()) * 0.35
			score -= map.exposure_at(body.team, p.position) * 1.6
		if score > best_score:
			best_score = score
			best = p
	if best != null:
		return best.position



	if DragAway.on and not in_line and not threats.is_empty():
		for q in DragAway.back_spots(here, threats, space):
			var spot: Vector3 = q
			if not DragAway.allowed(here, spot, threats) or not map.walk_clear(here, spot):
				continue
			if runs != null and _crosses_channel(runs, here, spot):
				continue
			if post != Vector3.INF and not _holds_reach(spot, DEFEND_RESCUE):
				continue
			return spot
	return here




func _act(delta: float) -> void :



	body.set_weapon_mount(false)


	if state != State.IN_COVER:
		body.set_wall_back(false)



	if preload("res://scripts/units/lip_take.gd").enabled:
		var lip_ok: bool = preload("res://scripts/units/lip_body.gd").wants(self)
		body.lip_on = lip_ok


		body.lip_up = lip_ok and (state == State.PEEK or body.bracing)



	if preload("res://scripts/units/crouch_take.gd").enabled:
		var crouch_ok: bool = preload("res://scripts/units/crouch_body.gd").wants_lip(self)
		body.crouch_lip = crouch_ok
		body.crouch_up = crouch_ok and (state == State.PEEK or body.bracing)


	if body.cover_body != null:
		body.cover_body.hear(self)


	if state != State.RESCUE_DRAG:
		body.drag_target = null
	if state != State.RESCUE_HEAL:
		body.heal_target = null



	if DRILL_POSTS.blind_on and state != State.IN_COVER:
		body.blind_fire = false




	if body.cover_entry_active():
		body.stop_aiming()
		body.blind_fire = false
		return














	if cp != null and cp.carrier != null and cp.is_valid()\
	and (state == State.IN_COVER or state == State.PEEK):
		body.keep_station(cp.position, cp.velocity)
	elif formation_station:





		if _meet_with == null and squad != null and squad.drill != null\
		and squad.drill.walks_now(self):
			if body.keeping_station():
				body.keep_station(squad.drill.mark_now(self), squad.drill.mark_vel(self))
		elif _meet_with == null:




			formation_station = false
	elif body.keeping_station() and state != State.ESCORT and state != State.HAND_UP\
	and state != State.HULL_WALK and not formation_station:
















		body.end_station()








	if (body.throwing or body.firing_rpg) and body.blind_fire and BLIND_BODY_SCRIPT.burst_fired_on:
		body.blind_fire = false
	if body.throwing:
		_act_throw(delta)
		return
	if body.firing_rpg:
		_act_rocket(delta)
		return



	if body.salvaging:
		body.set_lean(Vector3.ZERO, 0.0)
		body.stop_aiming()
		body.halt()
		return


	if state == State.HAND_UP:
		_act_hand_up(delta)
		return


	if OWN_NADE.act(self, delta):
		DRILL_POSTS.down(self)
		return



	var drill_may: bool = not DRILL_POSTS.busy_state(state)


	if drill_may and preload("res://scripts/ai/cqb_entry.gd").wait_act(self, delta):
		DRILL_POSTS.down(self)
		return



	if drill_may and peek_through != Vector3.INF and not _frame_far():
		DRILL_POSTS.down(self)
		_act_threshold_peek(delta)
		return

	if drill_may and stack_at != Vector3.INF:
		_act_stack(delta)
		if stack_at != Vector3.INF:
			DRILL_POSTS.down(self)
			return



	if state != State.IN_COVER:
		body.blind_fire = false











	if state != State.IN_COVER and state != State.PEEK:
		body.set_brace(Vector3.INF, false)
		body.set_cover_mass(null)
	else:
		var _tfs: int = game._prof_begin() if MindDials.on else 0
		body.set_cover_mass(fight_slot())
		if _tfs > 0:
			game._prof_end(&"act_slot", _tfs)



	var _tst: int = game._prof_begin() if MindDials.on else 0
	var _tkey: StringName = _act_key() if _tst > 0 else &""
	match state:
		State.ADVANCE, State.MOVE_TO_COVER, State.REPOSITION, State.MANOEUVRE:
			_act_moving(delta)
		State.WITHDRAW:
			_act_withdraw(delta)
		State.IN_COVER:
			_act_in_cover(delta)
		State.PEEK:
			_act_peek(delta)
		State.SALLY:
			_act_sally(delta)
		State.LAST_STAND:
			_act_last_stand(delta)
		State.PRONE:
			if prone_ai != null:
				prone_ai.act(delta)
		State.RESCUE_GO:
			_act_rescue_go(delta)
		State.ROPE:
			var rj = ROPE_RESCUE.job_of(self)
			if rj != null:
				ROPE_RESCUE.act(self, rj, delta)
			else:
				body.halt()
		State.RESCUE_DRAG:
			_act_drag(delta)
		State.RESCUE_HEAL:
			_act_heal(delta)
		State.ESCORT:
			_act_escort(delta)
		State.HULL_WALK:
			HULL_WALK.act(self, delta)
		State.RESUPPLY, State.FETCH_CRATE, State.SCAVENGE, State.DRAW_AMMO, \
		State.CREW_UP:
			_act_moving(delta)
		State.REPAIR:
			_act_repair(delta)
		State.DIG:
			_act_dig(delta)
		State.DEPLOY_CRATE:


			body.set_lean(Vector3.ZERO, 0.0)
			body.set_stance(0.85)
			body.stop_aiming()
	if _tst > 0:
		game._prof_end(_tkey, _tst)





func _act_rocket(_delta: float) -> void :
	body.set_lean(Vector3.ZERO, 0.0)
	body.set_stance(0.12)
	body.stop_aiming()
	body.halt()
	body.face(_flat_dir(body.global_position, body.rpg_at))
	_rocket_follow_up()



var _follow_up_query: = false









func _rocket_follow_up() -> void :
	if not body.rpg_wants_follow_up():
		return
	_follow_up_query = true
	var at: = _wall_aim() if attack_wall != null else _rocket_aim()
	_follow_up_query = false


	if at != Vector3.INF and rpg_choosy and attack_wall == null and not _rocket_hull\
	and not _player_target():
		at = Vector3.INF
	if at != Vector3.INF and body.rpg_follow_up(at):
		_rpg_cd = _rpg_cooldown(_rocket_hull)
		if _rocket_hull and attack_wall == null:
			_track_armour(at, true)





func _act_throw(_delta: float) -> void :
	body.set_lean(Vector3.ZERO, 0.0)
	body.stop_aiming()
	body.halt()
	body.face(_flat_dir(body.global_position, body.throw_at))





func _act_drag(_delta: float) -> void :
	body.set_lean(Vector3.ZERO, 0.0)
	body.set_stance(Soldier.DRAG_CROUCH)
	body.stop_aiming()

	var casualty = squad.my_casualty(self)
	if not is_instance_valid(casualty) or casualty.body.dead or not casualty.body.downed:
		body.release_hands()
		squad.end_rescue(casualty)
		body.halt()
		_goto(State.ADVANCE)










		body.drag_target = null
		return
	var c: Soldier = casualty.body
	if not c.rescue_ready():
		body.release_hands()
		body.halt()
		_goto(State.RESCUE_GO)
		return
	if is_instance_valid(c.rescue_holder) and c.rescue_holder != body:
		squad.end_rescue(casualty)
		return
	if not c.transport_pose_ready():

		body.halt()
		body.drag_blend = 0.0
		if body._pose != null:
			body._pose.drag = 0.0
		return
	c.rescue_holder = body
	body.drag_target = c







	c.being_dragged = true





	if body.rescue_grip_busy():
		body.halt()




	if Soldier.tow_lip_on and body.traversing_trench():
		return



	var v: = body.velocity
	v.y = 0.0
	var take_has: bool = body.drag_body != null and body.drag_body.has_him()

	if v.length_squared() > (0.03 if take_has else 0.3):
		body.face( - v.normalized())
	elif take_has:

		body.face(body.drag_body.ahead)
	elif Soldier.tow_trail_on:






		var tail: = c.global_transform * c.rescue_anchor\
		- (c.global_transform.basis * c.rescue_axis) * Soldier.TOW_TRAIL
		var to_tail: = tail - body.global_position
		to_tail.y = 0.0
		if to_tail.length_squared() > 0.25:
			body.face(to_tail.normalized())
	var facing: = - body.global_transform.basis.z

	if Soldier.tow_trail_on:
		_tow_trailed(c, _delta)
		return

	var axis: = c.global_transform.basis * c.rescue_axis
	if axis.length_squared() > 0.01:
		var turn: = axis.signed_angle_to( - facing, Vector3.UP)
		c.rotation.y += turn * (1.0 - exp(-5.0 * _delta))


	var grip: = body.global_position + facing * 0.6
	var offset: = c.global_transform.basis * c.rescue_anchor
	var p: = grip - Vector3(offset.x, 0.0, offset.z)
	p.y = body.global_position.y



















	var rope: = _shorten_rope(c, p)
	if rope == Vector3.INF:



		_drag_block_t += _delta
		if _drag_block_t < DRAG_BLOCK_GRACE:
			body.halt()
			return
		note_drag_exit("the towed body hit masonry")
		note_drag_state("masonry", body.global_position.distance_to(_drag_dest), 
			(_now() - _drag_since) * 0.001)
		_begin_treatment(c)
		return
	p = rope
	_drag_block_t = 0.0
	if c.global_position.distance_to(p) > 0.45:
		body.halt()
		body.drag_blend = 0.0
		if body._pose != null:
			body._pose.drag = 0.0
	c.global_position = c.global_position.move_toward(p, (Soldier.DRAG_SPEED + 2.5) * _delta)













func _tow_trailed(c: Soldier, delta: float) -> void :
	var p: = c.tow_plan(body.tow_hands(), delta)
	p.y = body.global_position.y
	var rope: = _shorten_rope(c, p)
	if rope == Vector3.INF:
		_drag_block_t += delta
		if _drag_block_t < DRAG_BLOCK_GRACE:
			body.halt()
			return
		note_drag_exit("the towed body hit masonry")
		note_drag_state("masonry", body.global_position.distance_to(_drag_dest), 
			(_now() - _drag_since) * 0.001)
		_begin_treatment(c)
		return
	_drag_block_t = 0.0
	var slack: float = body.tow_slack(c)


	if _tow_slack_stuck(slack, delta):
		note_drag_exit("the body never came into his hands")
		note_drag_state("slack", body.global_position.distance_to(_drag_dest), 
			(_now() - _drag_since) * 0.001)
		_begin_treatment(c)
		return
	if slack > 0.45:
		body.halt()
		body.drag_blend = 0.0
		if body._pose != null:
			body._pose.drag = 0.0



	c.tow_apply(rope, c.tow_ground(rope, body.global_position.y), delta)
















func _shorten_rope(c: Soldier, want: Vector3) -> Vector3:
	if map == null:
		return want
	var here: = body.global_position
	var rope: = want - here
	rope.y = 0.0
	var full: = rope.length()
	if full < 0.01:
		return want
	for k: float in ROPE_RUNGS:
		var span: = full * k
		if k < 1.0 and span < DRAG_TRAIL_MIN:
			break
		var end: = here + rope * k
		end.y = here.y
		var mid: = here + rope * (k * 0.5)
		mid.y = here.y





		if map.covers(end) and map.is_solid_world(end):
			continue
		if map.covers(mid) and map.is_solid_world(mid):
			continue
		if not map.walk_clear(c.global_position, end):
			continue
		return end
	return Vector3.INF




func _act_rescue_go(delta: float) -> void :

	if body.drag_running_in():
		return
	if body.suppression > Squad.FEAR_SUPPRESSION:
		body.set_lean(Vector3.ZERO, 0.0)
		body.set_stance(1.0)
		body.stop_aiming()
		if has_target():
			body.face(_flat_dir(body.global_position, _target_pos))
		return
	_act_moving(delta)




func _act_heal(delta: float) -> void :
	var patient = squad.my_casualty(self)
	if not is_instance_valid(patient) or patient.body.dead or not patient.body.downed:
		body.release_hands()
		squad.end_rescue(patient)
		_goto(State.ADVANCE)
		return
	if is_instance_valid(patient.body.rescue_holder) and patient.body.rescue_holder != body:
		squad.end_rescue(patient)
		return
	patient.body.rescue_holder = body
	patient.body.being_healed = true

	if _heal_station != Vector3.INF and body.global_position.distance_to(_heal_station) > TREAT_WALK.arrive_r(self):
		body.heal_target = null
		body.set_stance(0.2)
		body.stop_aiming()
		body.face(_flat_dir(body.global_position, _heal_station))
		if not body.is_moving() or _repath_t <= 0.0:
			_repath_t = 0.7
			if map != null:
				_path_to(_heal_station, Soldier.WALK_SPEED)
			else:
				body.follow(PackedVector3Array([_heal_station]), Soldier.WALK_SPEED)



		if _state_t > TREAT_WALK.walk_max(self, _heal_station):
			if TREAT_WALK.work_here(self, patient.body):
				_heal_station = Vector3.INF
				return

			squad.end_rescue(patient)
			_goto(State.ADVANCE)
		return
	body.halt()
	_heal_t += delta
	body.set_lean(Vector3.ZERO, 0.0)
	body.set_stance(0.86)
	body.stop_aiming()
	var casualty = squad.my_casualty(self)
	if casualty != null:
		body.heal_target = casualty.body
		body.heal_progress = clampf(_heal_t / heal_time(), 0.0, 1.0)
		body.face(_flat_dir(body.global_position, casualty.body.wound_point()))






func heal_time() -> float:
	return Squad.HEAL_TIME * body.cls.heal_scale


func _act_moving(delta: float) -> void :
	body.set_lean(Vector3.ZERO, 0.0)




	_low_t -= delta
	if _low_t <= 0.0:
		_low_t = 0.25


		_low = (_trench_gear() != Gear.RUN) if trench_gears_on else _trench_low()
	if _low:




		var by: bool = trench_pace_on and body.trench_pass != null\
		and body.trench_pass.role == Soldier.TRENCH_PASS.Role.PASS and body.squeeze > PASS_UP_FROM
		body.set_stance(PASS_STANCE if by else 1.0)

		if trench_pace_on and not (order_direct and has_order()) and ( not trench_gears_on or _gear == Gear.FIGHT):
			body.cap_pace(GaitAnim.CROUCH_WALK_SPEED)
	else:


		var knee: = formation_kneel
		if not knee and open_knee_on and cp == null and squad != null\
		and squad.field_order != null:
			knee = open_knee()
		body.set_stance(FORMATION_KNEEL if knee and not body.is_moving()\
		and not has_target() else 0.0)


	if _fire_first_live() and not body.is_moving() and has_target() and _target != null\
	and is_instance_valid(_target):
		_act_fire_first(delta)
		return

	if SNAP.holding(self):
		SNAP.act(self, delta)
		return


	if body.cover_body != null and body.cover_body.act_moving():
		return

	if body.crate_drill:
		body.stop_aiming()
		var f: = body.crate_facing()
		if f != Vector3.ZERO:
			body.face(f)
		return



	if RUN_FIRE.act(self, delta):
		return


	if not target_visible() and preload("res://scripts/ai/cqb_entry.gd").sector_act(self, delta):
		return


	if not target_visible() and CQB_MUZZLE.act(self, delta):
		return
	if body.is_moving():




		body.face_travel()
	elif has_target():
		body.face(_flat_dir(body.global_position, _target_pos))



	if squad.order_of(self) == Squad.Order.MANOEUVRE and state == State.MANOEUVRE:
		body.stop_aiming()
		return


	if not target_visible() or state == State.RESUPPLY or state == State.DRAW_AMMO:
		body.stop_aiming()
		return
	var aim_at: Vector3 = _target.chest_position()
	body.aim(aim_at, delta)
	_try_hipfire(delta, aim_at)


func _act_in_cover(_delta: float) -> void :

	if prone_ai != null and cp != null and cp.kind == CoverPoint.Kind.HIGH\
	and prone_ai.corner_posture() == ProneTactics.Corner.PRONE\
	and prone_ai.act_corner(_delta, false):
		return


	if body.aiding:
		body.set_lean(Vector3.ZERO, 0.0)
		body.set_brace(Vector3.INF, false)
		body.set_weapon_mount(false, 0.2, Vector3.INF)
		body.set_wall_back(false, 1.0, CoverSystem.STANDOFF, Vector3.ZERO)
		body.set_stance(1.0)
		body.stop_aiming()
		return
	body.blind_style = clampf((1.0 - discipline) / 0.65, 0.0, 1.0)
	body.set_lean(Vector3.ZERO, 0.0)




	if body.blind_fire and cp != null and (_side_blind(cp) or cp.low):
		body.set_lean(cp.lean_axis, TREE_BLIND_LEAN)








	var watching: bool = _sentry and cp != null and cp.brace_at.x < INF\
	and cp.kind != CoverPoint.Kind.HIGH\
	and ((_is_dug(cp) and garrisoned()) or _block_post())\
	and not trench_fight() and not in_danger() and not body.blind_fire


	var fs: = fight_slot()
	body.set_brace(fight_crest() if cp != null else Vector3.INF, watching)
	var can_mount: bool = body.cls.has_bipod and mountable_cover(fs)\
	and not trench_fight() and not other_wall.crossing(body)

	if can_mount and has_target() and not mount_can_bear(fs, _target_pos) and _trench_swing(fs):
		can_mount = false




	if can_mount and body.blind_fire and not BLIND_TACTICS.gun_planted_on:
		can_mount = false
	body.set_weapon_mount(can_mount, fs.mount_height if can_mount else 0.2, 
		fs.mount_at if can_mount else Vector3.INF)





	var stance: = 1.0 if cp != null and (cp.kind != CoverPoint.Kind.HIGH or cp.low) else 0.0


















	if body.blind_fire and cp != null and cp.kind != CoverPoint.Kind.HIGH:
		stance = blind_stance(fs, body, discipline)


	if watching:
		stance = minf(stance, SENTRY_STANCE)

	var wall: = _wall_back_wanted()


	var gap: = CoverSystem.STANDOFF
	if wall:
		gap = (body.global_position - (cp.position - cp.normal * CoverSystem.STANDOFF)).dot(cp.normal)
	body.set_wall_back(wall, _corner_side() if wall else 1.0, gap, 
		cp.normal if wall else Vector3.ZERO)
	if wall:
		stance = minf(stance, WALL_BACK_STANCE)


	if body.blind_fire and body.blind_side and BLIND_BODY_SCRIPT.side_take():
		stance = maxf(stance, BLIND_BODY_SCRIPT.KNEEL_STANCE)




	var gunning: bool = body.gun_blind_until_ms > 0 and body.gun_blind_now()
	if gunning:
		body.set_brace(fight_crest(), true)
		stance = minf(stance, BLIND_TACTICS.GUN_STANCE)
	body.set_stance(stance)
	if gunning:
		body.aim(body.blind_aim, _delta, true)
	else:
		body.stop_aiming()


























	if cp != null and cp.carrier != null:


		body.keep_station(_corner_step() if body.blind_fire and _corner_blind(cp) else cp.position, cp.velocity)
	elif cp != null and cp.is_tree() and not (body.is_moving() and not body.keeping_station()):






		var across: = 0.0
		if body.blind_fire and _tree_blind(cp):
			across = cp.blind_step()
		elif wall:
			across = - TREE_BACK_SHIFT
		_tree_hold(across)
	elif cp != null and not body.is_moving():




		var spot: = fs.position
		var within: = 0.4

		if body.blind_fire and _corner_blind(cp):
			spot = _corner_step()
			within = 0.12

			if BLIND_TACTICS.step_onto(self):
				within = INF
		var off: = body.global_position.distance_to(spot)
		if TrenchRuns.polish_on and _is_dug(cp):
			off = Vector2(body.global_position.x - fs.position.x, body.global_position.z - fs.position.z).length()
		if off > within:
			var p: = PackedVector3Array()
			p.append(spot)



			if TrenchRuns.polish_on and _is_dug(cp) and fs == cp:
				_path_to(fs.position, Soldier.STRAFE_SPEED if off < 1.6 else Soldier.WALK_SPEED)
			else:
				body.follow(p, Soldier.STRAFE_SPEED if off < 1.6 else Soldier.WALK_SPEED)

	if cp != null:










		var planted: bool = mount_face_on and can_mount\
		and body.mount_progress > MOUNT_FACE_AT
		if wall:


			body.face(cp.normal, true)
		elif body.recon_team != null and not target_visible()\
		and RECON_STEALTH.watch_of(body) != Vector3.ZERO:



			body.face(RECON_STEALTH.watch_of(body), true)
		elif BLIND_TACTICS.faces_blind(self):

			body.face(_flat_dir(body.global_position, body.blind_aim))
		elif has_target():
			var to_man: = _flat_dir(cp.position, _target_pos)
			body.face(mount_facing(fs, to_man) if planted else to_man)
		elif trench_fight():




			body.face(_flat_dir(cp.position, cqb_at))
		elif _now() - _heard_at < 3.0 and _heard_dir.length_squared() > 0.01:
			body.face(mount_facing(fs, _heard_dir) if planted else _heard_dir)
		else:
			body.face(mount_facing(fs, - cp.normal) if planted else - cp.normal)


	_blind_trigger()











	if trench_fight() and target_visible()\
	and body.global_position.distance_to(_target_pos) < TRENCH_HIPFIRE\
	and not body.blind_fire:
		body.face(_flat_dir(body.global_position, _target_pos))
		if TrenchRuns.polish_on:
			body.set_stance(0.18)
			body.aim(_target_pos + Vector3.UP * 1.0, _delta)
		_try_hipfire(_delta, _target_pos + Vector3.UP * 1.0)














func _act_threshold_peek(delta: float) -> void :


	if frame_walk_on and direct_op == null and body.is_moving() and not body.keeping_station()\
	and body.move_speed > Soldier.STRAFE_SPEED + 0.1:
		body.set_lean(Vector3.ZERO, 0.0)
		body.stop_aiming()
		body.face_travel()
		return
	var to: = peek_through - body.global_position
	to.y = 0.0
	if to.length() < 0.05:
		to = - body.global_transform.basis.z
	to = to.normalized()

	body.set_stance(0.45)


	var side: = Vector3( - to.z, 0.0, to.x) * (1.0 if peek_side else -1.0)
	body.set_lean(side, 1.0)
	body.face(to)
	body.aim(peek_through + Vector3.UP * 1.1, delta)


	preload("res://scripts/ai/cqb_entry.gd").frame_fire(self, delta)



	if not body.is_moving() and peek_post != Vector3.INF:
		var off: = body.global_position.distance_to(peek_post)

		if off > (0.2 if direct_op != null else 0.45):
			var p: = PackedVector3Array()
			p.append(peek_post)
			body.follow(p, Soldier.STRAFE_SPEED)




func _frame_far() -> bool:
	if not frame_walk_on or peek_post == Vector3.INF or direct_op != null or direct_on:
		_frame_post = Vector3.INF
		_frame_at = false
		return false
	if peek_post != _frame_post:
		_frame_post = peek_post
		_frame_at = false
	var here: = body.global_position
	var off: = Vector2(peek_post.x - here.x, peek_post.z - here.z).length()
	if absf(peek_post.y - here.y) > 1.5:
		off = INF
	if _frame_at:
		if off > FRAME_OUT:
			_frame_at = false
	elif off < FRAME_IN:
		_frame_at = true
	return not _frame_at



const WALL_BACK_STANCE: = 0.12



const WALL_BACK_SHARE: = 0.7

static var wall_back_share: = WALL_BACK_SHARE

var _wall_deal_cp: CoverPoint = null
var _wall_deal: = false








func _wall_back_wanted() -> bool:
	if not Soldier.wall_back_on or cp == null or cp.kind != CoverPoint.Kind.HIGH:
		return false

	if body.cover_body != null and body.cover_body.takes_high(self, cp):
		return false
	if cp.lean_axis.length_squared() < 0.01 or cp.carrier != null or cp.upper\
	or cp.window or _is_dug(cp) or body.below or trench_fight():
		return false



	if body.blind_fire and (cp.is_tree() or _corner_blind(cp)):
		return false

	if cp != _wall_deal_cp:
		_wall_deal_cp = cp
		var key: = absi(hash([body.get_instance_id(), 
			Vector3i(roundi(cp.position.x * 4.0), 0, roundi(cp.position.z * 4.0))]))
		_wall_deal = float(key % 1000) < wall_back_share * 1000.0
	return _wall_deal




func _corner_side() -> float:
	var right: = cp.normal.cross(Vector3.UP)
	return 1.0 if cp.lean_axis.dot(right) >= 0.0 else -1.0


func _act_peek(delta: float) -> void :
	if cp == null:
		return
	_exposed_t += delta

	var area: = DIRECT.aim_of(self) if direct_job != null else Vector3.INF
	if area != Vector3.INF:
		_target_pos = area

	if cp.kind == CoverPoint.Kind.HIGH:



		var posture: int = prone_ai.corner_posture() if prone_ai != null\
		else ProneTactics.Corner.STAND
		if posture == ProneTactics.Corner.PRONE and prone_ai.act_corner(delta, true):
			return



		body.set_brace(Vector3.INF, false)
		body.set_weapon_mount(false)
		body.set_stance(ProneTactics.KNEEL_PEEK if posture == ProneTactics.Corner.KNEEL
			or cp.low else 0.0)
		body.set_lean(cp.lean_axis, 1.0)
		var want: = cp.peek_position()

		if body.cover_body != null:
			want = body.cover_body.peek_at(want)
		if cp.is_tree():


			_tree_hold(cp.step)
		elif cp.carrier != null:






			body.keep_station(want, cp.velocity)
		elif not body.is_moving()\
		and body.global_position.distance_to(want) > 0.4:
			var p: = PackedVector3Array()
			p.append(want)
			body.follow(p, Soldier.STRAFE_SPEED)
	else:




		var fs: = fight_slot()

		var swung: bool = has_target() and body.cls.has_bipod and mountable_cover(fs)\
		and not mount_can_bear(fs, _target_pos) and _trench_swing(fs)
		if has_target() and body.cls.has_bipod and mountable_cover(fs)\
		and not mount_can_bear(fs, _target_pos) and not swung:
			body.set_stance(1.0)
			body.set_lean(Vector3.ZERO, 0.0)
			body.set_brace(fight_crest(), false)
			body.set_weapon_mount(false)
			body.face( - fs.normal)
			body.stop_aiming()
			return


		if other_wall.crossing(body) and not body.is_moving():
			var across: = PackedVector3Array()
			across.append(fs.position)
			body.follow(across, Soldier.STRAFE_SPEED)


		body.set_stance(0.06)
		body.set_lean(Vector3.ZERO, 0.0)












		body.set_brace(fight_crest(), true)
		body.set_weapon_mount(body.cls.has_bipod and mountable_cover(fs)
			and not other_wall.crossing(body) and not swung, fs.mount_height, fs.mount_at)

	var aim_at: = _target_pos + Vector3.UP * 1.25
	if _target != null and not _target.dead:
		if target_visible():
			aim_at = _target.chest_position()
	if area != Vector3.INF:
		aim_at = area
	body.face(_flat_dir(body.global_position, _target_pos))












	var al: = _aim_live(aim_at) if area == Vector3.INF\
	else [aim_at, _clear(body.get_world_3d().direct_space_state, body.eye_position(), aim_at)]
	aim_at = al[0]
	var live: bool = al[1]

	if prone_ai != null:
		prone_ai.peek_seen(live, delta)



	if live:
		_live_at = _now()
	if live or (BodyTempo.goals_on and _now() - _live_at < LIVE_HOLD):
		body.aim(aim_at, delta, true)
	else:
		var out: = _flat_dir(body.global_position, _target_pos)
		body.aim(body.global_position + out * 6.0 + Vector3.UP * 1.75, delta)

	if area != Vector3.INF:
		DIRECT.trigger(self, aim_at, live)
		return
	if not body.can_fire():
		return
	if _burst_pause > 0.0 or _burst_left <= 0:
		return


	if not live:
		return





	if not target_visible():





		if eyes_only():
			return
		var window: = 2.5
		var chance: = 0.3 + 0.25 * aggression
		if squad.wants_suppression(self):
			window = 6.5
			chance = 0.9
		if _now() - _target_last_seen() > window:
			return
		if randf() > chance:
			return


	if FIGHT.aim_held(self, delta):
		return
	body.fire_at(aim_at)
	_burst_left -= 1


	if _long_shot():
		_burst_pause = randf_range(LONG_SHOT_GAP.x, LONG_SHOT_GAP.y)
	elif _burst_left <= 0:
		_burst_pause = FIGHT.pair_gap(self, randf_range(0.18, 0.5) * (1.5 - discipline))
		if randf() < 0.55 * aggression and body.ammo > 4:
			_burst_left = FIGHT.pair(self, _afford_burst(int(randf_range(3, 6))))











func _act_sally(delta: float) -> void :
	match _sally_phase:
		Sally.FIRE:
			_act_sally_fire(delta)
		_:
			_act_moving(delta)


func _act_sally_fire(delta: float) -> void :
	body.set_lean(Vector3.ZERO, 0.0)
	body.set_stance(0.0)
	body.halt()
	if not has_target():
		body.stop_aiming()
		return

	var aim_at: = _target_pos + Vector3.UP * 1.25
	if target_visible():
		aim_at = _target.chest_position()
	body.face(_flat_dir(body.global_position, _target_pos))
	body.aim(aim_at, delta)

	if body.reloading or body.ammo <= 0:
		return
	if _burst_pause > 0.0 or _burst_left <= 0:



		if _burst_left <= 0 and _burst_pause <= 0.0:
			_burst_left = _afford_burst(int(randf_range(body.cls.burst_hi, body.cls.burst_hi * 1.7)))
			_burst_pause = randf_range(0.12, 0.3)
		return
	var al: = _aim_live(aim_at)
	aim_at = al[0]
	if not al[1]:
		return
	body.fire_at(aim_at)
	_burst_left -= 1














static var open_knee_on: = not UserArgs.args.has("--oldopenstand")



func open_knee() -> bool:

	if direct_on and cp == null:
		return true
	return open_knee_on and cp == null and squad != null and squad.attack_moving()\
	and squad.in_contact()


func _act_last_stand(delta: float) -> void :
	if direct_job != null and DIRECT.act_open(self, delta):
		return
	body.set_stance(FORMATION_KNEEL if open_knee() else 0.35)
	body.set_lean(Vector3.ZERO, 0.0)
	if not has_target():
		body.stop_aiming()
		return
	var aim_at: = _target_pos + Vector3.UP * 1.25
	if target_visible():
		aim_at = _target.chest_position()
	body.face(_flat_dir(body.global_position, _target_pos))
	body.aim(aim_at, delta)
	if body.can_fire():
		var al: = _aim_live(aim_at)
		if al[1]:
			if direct_on:
				DIRECT.hold_burst(self, al[0])
			else:
				body.fire_at(al[0])
	elif body.needs_reload():
		body.start_reload()










func _aim_live(aim_at: Vector3) -> Array:
	var head_first: = aim_head_on and _target != null and _target == _head_for\
	and _now() < _head_until
	if head_first and target_visible():
		var h: = _target.eye_position()
		if _live_shot(h):
			_head_until = _now() + HEAD_KEEP
			return [h, true]
	var live: = _live_shot(aim_at)
	if live or not aim_head_on or _target == null or _target.dead or not target_visible():
		return [aim_at, live]
	var head: = _target.eye_position()
	if _live_shot(head):
		_head_for = _target
		_head_until = _now() + HEAD_KEEP
		return [head, true]
	return [aim_at, false]



const HEAD_KEEP: = 0.6
var _head_for: Soldier = null
var _head_until: = -1.0


func _live_shot(at: Vector3) -> bool:
	var eye: = body.eye_position()










	if game.smoke_blocks(eye, at):
		return false
	var space: = body.get_world_3d().direct_space_state
	return _clear(space, eye, at)











func _choose_cover(engaging: bool, flanking: = false, forced: = false, within: = INF) -> bool:




	if body.recon_team != null and body.concealed and RECON_STEALTH.on(body):
		return false




	if not forced and _cover_cd > 0.0 and cp != null:
		return false







	var voluntary: = not forced and not has_order() and cp != null\
	and state == State.IN_COVER
	if voluntary and squad.in_contact() and not squad.request_move(self):
		_cover_cd = 0.7
		return false

	var picked: = _best_cover(engaging, flanking, within)
	if picked == null:
		if engaging and has_target():
			_goto(State.LAST_STAND)
		if voluntary:
			squad.release_move(self)
		return false
	if picked == cp:
		_cover_cd = COVER_COMMIT
		if voluntary:
			squad.release_move(self)
		if state == State.MOVE_TO_COVER or state == State.IN_COVER:
			return false









	if not has_order() and cp != null and state == State.IN_COVER\
	and not _route_survivable(picked.position):
		_balk_t += think_dt
		_cover_cd = BALK_TIME
		squad.release_move(self)
		if _balk_t < 4.0:
			return false


	_balk_t = 0.0
	_take(picked)
	if order_fights and _order_fight():
		_bound_cp = picked
	_path_to(cp.position, Soldier.RUN_SPEED)
	_cover_cd = COVER_COMMIT
	_goto(State.MOVE_TO_COVER)
	return true





func _aloft() -> bool:
	var p: = body.global_position
	if p.y < UPSTAIRS_Y or game == null or game.arena == null:
		return false
	return BlockRoute.block_at(game, p) != null or _storey_of(p) != null or _on_stairs()\
	or StairWalk.on_house_flight(body)



static var OLD_UNWEDGE: = UserArgs.args.has("--oldunwedge")

static var unwedge_aloft: = 0










func _free_ground_near() -> Vector3:
	var here: = body.global_position
	var toward: = _flat_dir(here, cp.position) if cp != null else Vector3.FORWARD





	var in_trench: bool = game != null and game.trench != null\
	and game.trench.contains_point(here)
	var best: = Vector3.INF
	var best_score: = -1000000000.0
	for i in 8:
		var a: = TAU * float(i) / 8.0
		var d: = Vector3(cos(a), 0.0, sin(a))
		var p: = here + d * 1.3
		if map.is_solid_world(p):
			continue
		if in_trench and not game.trench.contains_point(p):
			continue
		if not map.walk_clear(here, p):
			continue
		var score: = d.dot(toward)
		if score > best_score:
			best_score = score
			best = Vector3(p.x, here.y, p.z)
	return best








func _is_dug(p: CoverPoint) -> bool:
	return p.position.y < -0.5









func _block_post() -> bool:
	return not BLOCK_TAKE.old and cp != null and cp.upper and cp.climb > 0.0\
	and (holds_a_house() or has_order())







func _long_shot() -> bool:
	return roof_k > 1.0 and not BLOCK_TAKE.old and has_target()\
	and body.global_position.distance_to(_target_pos) > body.cls.sight_range














func _near_dug_line(here: Vector3) -> bool:
	if game == null or game.trench == null:
		return false
	return game.trench.near_dug(here, DUG_PREFERENCE_RANGE)











static var stair_post_on: bool = not UserArgs.args.has("--oldstairpost")

const STAIR_GROUND: = 3.4
const STAIR_POST: = 6.5
const STAIR_POST_EVERY: = 3.0
static var stair_post_moves: = 0
var _stair_post_t: = -99.0
var _stair_mouth_t: = -99.0
var _stair_mouth_at: = Vector3.INF




func _stair_mouth() -> Vector3:
	if not stair_post_on or squad == null or not is_instance_valid(squad) or game == null:
		return Vector3.INF
	var now: = _now()
	if now - _stair_mouth_t < 1.0:
		return _stair_mouth_at
	_stair_mouth_t = now
	_stair_mouth_at = Vector3.INF
	var here: = body.global_position
	if here.y < UPSTAIRS_Y or squad.known.is_empty():
		return Vector3.INF
	var blk = BlockRoute.block_at(game, here)
	if blk == null:
		return Vector3.INF
	var L: PanelLayout = blk.layout
	var k: int = L.storey_of_y(here.y)
	if k < 1 or k >= L.storeys:
		return Vector3.INF

	var below: = false
	for id in squad.known:
		var kp: Vector3 = squad.known[id].pos
		if (L.rect as Rect2).grow(0.4).has_point(Vector2(kp.x, kp.z)) and kp.y < L.floor_y(k) - 1.2:
			below = true
			break
	if not below:
		return Vector3.INF
	var sec: = clampi(int(floor(L.to_local(here).x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
	_stair_mouth_at = L.landing_point(sec, k)
	return _stair_mouth_at



func _stair_post_move() -> bool:
	var at: = _stair_mouth()
	if at == Vector3.INF or body.global_position.distance_to(at) > STAIR_GROUND:
		return false
	var now: = _now()
	if now - _stair_post_t < STAIR_POST_EVERY or _obeying() or direct_on:
		return false
	_stair_post_t = now
	var better: = _best_cover(has_target(), false)

	if better == null or better == cp or better.position.distance_to(at) < STAIR_GROUND\
	or absf(better.position.y - body.global_position.y) > STOREY_GAP:
		return false
	_take(better)
	_path_to(cp.position, Soldier.RUN_SPEED)
	_cover_cd = COVER_COMMIT
	_why = "off the stair's head"
	_goto(State.MOVE_TO_COVER)
	stair_post_moves += 1
	return true















static var storey_keep_on: bool = not UserArgs.args.has("--oldstoreyhop")

static var storey_kept: = 0
const STOREY_GAP: = 1.6






func storey_veto(p: CoverPoint) -> bool:
	if not storey_keep_on or p == null or p == cp or squad == null or not is_instance_valid(squad) or body == null:
		return false
	var here: = body.global_position
	if absf(p.position.y - here.y) < STOREY_GAP or not squad.fought_lately():
		return false
	return _stair_between(here, p, squad.held_buildings(), _aloft(), true)


func _stair_between(here: Vector3, p: CoverPoint, held: Array, aloft: bool, fight: bool) -> bool:
	if not fight or absf(p.position.y - here.y) < STOREY_GAP:
		return false

	if not p.upper and not aloft:
		return false



	if aloft:
		storey_kept += 1
		return true
	for b in held:
		if b.contains(p.position, 0.5) or b.contains(here, 0.5):
			storey_kept += 1
			return true
	return false










func _shortlist(here: Vector3, primary: Vector3, have_primary: bool, 
		dug_only: bool, live: Array = [], reachable_only: = true) -> Array:
	var cand: Array = []
	var prefer_dug: bool = dug_only or _near_dug_line(here)
	var search: = DUG_SEARCH if prefer_dug else COVER_SEARCH
	var runs: TrenchRuns = game.trench.runs if TrenchRuns.stable_on and dug_only\
	and in_trench() else null
	var held_system: = runs.system_at(Vector2(here.x, here.z)) if runs != null else -1



	var tree_face: = Vector3.INF
	var tree_asked: = false




	var river = null
	var my_land: = -1
	if reachable_only and river_walls and game != null:
		var arena = game.get("arena")
		river = arena.get("water") if arena != null else null
		if river != null:
			my_land = river.land_at(Vector2(here.x, here.z))
	var stair_held: Array = squad.held_buildings() if storey_keep_on and squad != null and is_instance_valid(squad) else []
	var stair_fight: bool = storey_keep_on and squad != null and is_instance_valid(squad) and squad.fought_lately()
	var stair_aloft: bool = stair_fight and _aloft()
	for p: CoverPoint in cover.near(here, search, body.team):
		if not p.is_free(body):
			continue



		if hull_way_on and p.carrier != null and p != cp and hull_walk == null and HullWalk.under_way(p):
			continue

		if _refused(p.position):
			continue



		if squad != null and is_instance_valid(squad) and squad.block_clear != null\
		and not squad.block_clear.same_room(here, p.position):
			continue


		if storey_keep_on and p != cp and _stair_between(here, p, stair_held, stair_aloft, stair_fight):
			continue
		if my_land >= 0:
			var pl: int = river.land_at(Vector2(p.position.x, p.position.z))
			if pl >= 0 and pl != my_land:
				continue
		if p.anchor.x < INF and p.reserved_by == null:
			if not tree_asked:
				tree_asked = true
				tree_face = primary if have_primary else _threat_bearing()
			if tree_face.x < INF:
				p.orient(tree_face)
		if dug_only and not _is_dug(p):
			continue



		if held_system >= 0 and runs.system_at(Vector2(p.position.x, p.position.z)) != held_system:
			continue




		if reachable_only and p != cp:
			if p.upper:







				if map.is_solid_world(p.access)\
				and map.is_solid_world(p.access + Vector3(0.6, 0, 0))\
				and map.is_solid_world(p.access + Vector3(-0.6, 0, 0))\
				and map.is_solid_world(p.access + Vector3(0, 0, 0.6))\
				and map.is_solid_world(p.access + Vector3(0, 0, -0.6)):
					continue
			elif map.is_solid_world(p.position):
				continue



















		var dug: = _is_dug(p)









		var raw: = here.distance_to(p.position)
		if raw > (DUG_SEARCH if dug and prefer_dug else COVER_SEARCH):
			continue



		var d: = raw
		if p.upper:
			d = here.distance_to(p.access) + UPPER_TRIP + p.climb
		if have_primary:














			if not dug and p.protection_from(primary) < 0.18:
				continue

			if p.position.distance_to(primary) < 3.0:
				continue











		if not dug and not live.is_empty() and _wrong_side(p, live) > WRONG_SIDE:
			continue









		var pre: = 0.0
		if have_primary:
			pre += p.protection_from(primary) * 3.0
		pre -= raw * 0.1






		if dug and prefer_dug:
			pre += 4.0




		if body.cls.has_bipod and mountable_cover(p):
			pre += 1.25
		cand.append([pre, p, d])
	return cand




func _best_cover(engaging: bool, flanking: bool, within: = INF) -> CoverPoint:

	if PerfLab.no_cover:
		return null
	var here: = body.global_position
	var threats: = squad.threat_positions(_storey())



	var live: = _live_threats()
	var primary: = _target_pos if has_target() else Vector3.ZERO
	var have_primary: = has_target()















	if _armour_exposed() and ( not have_primary
			or here.distance_to(_armour.global_position) < here.distance_to(primary) * 1.6):
		primary = _armour.global_position + Vector3.UP * 1.3
		have_primary = true

	var space: = body.get_world_3d().direct_space_state



	var keep_shot: bool = engaging and not flanking and have_primary and primary == _target_pos and FIGHT.keep_shot(self)












	var my_team: int = squad.team_index(self)\
	if Squad.fire_teams_on and squad.team_count >= 2 else -1
	var mates: = 0
	var muster: = Vector3.ZERO
	var all_n: = 0
	var all_mid: = Vector3.ZERO
	for m in squad.members:
		if m == self or not is_instance_valid(m) or m.body.dead or m.body.downed:
			continue
		if m.state == State.IN_COVER or m.state == State.PEEK:
			all_mid += m.body.global_position
			all_n += 1
			if my_team < 0 or squad.team_index(m) == my_team:
				muster += m.body.global_position
				mates += 1
	if mates > 0:
		muster /= float(mates)
	elif all_n > 0:
		muster = all_mid / float(all_n)
		mates = all_n
		my_team = -1
	var squad_mid: = all_mid / float(all_n) if all_n > mates and my_team >= 0 else Vector3.INF
















	var dug_only: bool = garrisoned() or _must_hold_trench()\
	or (TrenchRuns.polish_on and in_trench() and ( not _obeying() or _sent_into_trench()))

	var keep_below: bool = trench_stay_on and dug_only and TrenchRuns.stable_on and in_trench()
	var house_only: bool = holds_a_house()



	var prefer_dug: bool = dug_only or _near_dug_line(here)
	var cand: = _shortlist(here, primary, have_primary, dug_only, live)
	if cand.is_empty() and dug_only\
	and not (TrenchRuns.stable_on and in_trench()):
		cand = _shortlist(here, primary, have_primary, false, live)





	if house_only and not cand.is_empty():
		var in_house: Array = []
		for e in cand:
			if _in_house(e[1].position):
				in_house.append(e)
		if not in_house.is_empty():
			cand = in_house


	cand = CQB_HOME.inside_slots(self, cand)


	cand = CQB_HOME.off_doorways(game, cand)









	if cand.is_empty() and not live.is_empty():
		cand = _shortlist(here, primary, have_primary, keep_below)



	if cand.is_empty():


		if keep_below:
			if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.kept_below"):
				kept_below += 1
			return cp if cp != null and cp.is_valid() and cp.position.y < -0.5 else null
		cand = _shortlist(here, primary, have_primary, false, [], false)
	if within < INF:
		var in_reach: Array = []
		for e in cand:
			if float(e[2]) <= within:
				in_reach.append(e)
		cand = in_reach




















	var up_blk = null
	var up_k: = -1
	if StairWalk.on and has_order() and not BLOCK_TAKE.old and order_at.y > BlockRoute.UPPER_Y:
		up_blk = BlockRoute.block_at(game, order_at)
		if up_blk != null:
			up_k = up_blk.layout.storey_of_y(order_at.y)
	if has_order() and here.distance_to(order_at) < COVER_SEARCH\
	and not (orders_on and secure_at != Vector3.INF):
		var near_point: Array = []
		for e in cand:
			if e[1].position.distance_to(order_at) < order_radius\
			or (up_blk != null and up_blk.storey_of(e[1].position) == up_k):
				near_point.append(e)
		if not near_point.is_empty():
			cand = near_point
		elif keep_below and _sent_into_trench():




			if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.kept_below"):
				kept_below += 1
			return cp if cp != null and cp.is_valid() and cp.position.y < -0.5\
			and cp.position.distance_to(order_at) < order_radius else null






	if StairWalk.on and has_order() and order_at.y > BlockRoute.UPPER_Y\
	and BlockRoute.block_at(game, order_at) != null:
		var on_storey: Array = []
		for e in cand:
			if absf(e[1].position.y - order_at.y) < STOREY_BAND:
				on_storey.append(e)
		if not on_storey.is_empty():
			cand = on_storey









	var on_way: = _order_fight()
	if on_way:
		var stopping: = _order_stopping()
		var reach: = ORDER_STOP_REACH if stopping else ORDER_BOUND_REACH
		var back: = ORDER_STOP_BACK if stopping else ORDER_BOUND_BACK
		var to_pt: = Vector2(order_at.x - here.x, order_at.z - here.z).length()
		var way_cand: Array = []
		for e in cand:
			var pp: Vector3 = e[1].position
			if Vector2(order_at.x - pp.x, order_at.z - pp.z).length() <= to_pt + back\
			and Vector2(pp.x - here.x, pp.z - here.z).length() <= reach:
				way_cand.append(e)
		cand = way_cand






	var area_only: = orders_on and secure_at != Vector3.INF
	var post_only: = defending() and not area_only




	var keep_cp: bool = cp != null and cp.is_free(body) and ( not post_only
		or cp.position.distance_to(order_at) < order_radius)\
		and ( not area_only or in_secure(cp.position))\
		and not (order_stops and on_way and here.distance_to(cp.position) > ORDER_SLOT_RUN)
	if post_only:
		var on_post: Array = []
		for e in cand:
			if e[1].position.distance_to(order_at) < order_radius:
				on_post.append(e)
		cand = on_post


		if direct_on and not _obeying():
			keep_cp = keep_cp and DIRECT.in_stride(self, cp) and DIRECT.wall_serves(self, cp)
			var strides: Array = []
			for e in cand:
				if DIRECT.in_stride(self, e[1]) and DIRECT.wall_serves(self, e[1]):
					strides.append(e)
			cand = strides
	elif area_only:
		var in_area: Array = []
		for e in cand:
			if in_secure(e[1].position):
				in_area.append(e)
		cand = in_area
		post_only = true

	if cand.is_empty() and not ((post_only or on_way) and keep_cp):
		return null
	cand.sort_custom( func(a, b): return a[0] > b[0])
	if cand.size() > 26:
		cand.resize(26)



	if keep_cp:
		var found: = false
		for e in cand:
			if e[1] == cp:
				found = true
				break
		if not found:
			cand.append([0.0, cp, here.distance_to(cp.position)])

	var best: CoverPoint = null
	var best_score: = -1000000000.0





	var best_mountable: CoverPoint = null
	var best_mountable_score: = -1000000000.0
	var cur_score: = -1000000000.0



	var walk_w: = 0.19
	if cqb_on:
		if have_primary:
			walk_w += CQB_WALK * clampf((CQB_FAR - here.distance_to(primary))
				/ (CQB_FAR - CQB_NEAR), 0.0, 1.0)
		elif body.suppression > 0.35:
			walk_w += CQB_UNDER_FIRE


	var ditch: = have_primary and _ditch_fight(primary)





	var far_hide: Array = [] if have_primary or far_dir == Vector3.ZERO\
	else FAR_FIRE.doubt_points(self)

	var stair_at: Vector3 = _stair_mouth()
	var perch_at: Array = squad.perch_positions() if Squad.perch_on and squad != null and is_instance_valid(squad)\
	and not squad.perches.is_empty() else []
	for entry in cand:
		var p: CoverPoint = entry[1]
		var d: float = entry[2]
		var score: = 0.0




















		var dug: bool = _is_dug(p)
		if dug and prefer_dug:
			score += DUG_BONUS + DUG_PER_THREAT * float(mini(threats.size(), 4))
		var valid_mount_firing_position: bool = body.cls.has_bipod\
		and mountable_cover(p)\
		and ( not have_primary or mount_can_bear(p, primary))















		if p.carrier != null:
			score += 3.6
















		var wrong: = _wrong_side(p, live)
		if wrong > 0.0 and not (dug and prefer_dug):
			score -= wrong * WRONG_SIDE_PENALTY

		if have_primary:

			var hidden: bool = not _clear(space, p.hidden_eye(), 
				primary + Vector3.UP * 1.2)
			if hidden:
				score += 4.2
			elif p == cp:
				score -= 4.0
			else:
				continue
			var exposed_clear: bool = _clear(space, p.exposed_eye(), 
				primary + Vector3.UP * 1.2)
			if exposed_clear:
				score += 3.4
			elif engaging:

				if keep_shot and p != cp and not dug:
					continue
				score -= 2.2



			if ditch and hidden and exposed_clear:
				if p.low:
					score += DITCH_BEND
				elif p.kind == CoverPoint.Kind.TRENCH:
					score -= DITCH_OVER
			valid_mount_firing_position = valid_mount_firing_position\
			and hidden and exposed_clear


			var others: = 0.0
			for t in threats:
				if t.distance_to(primary) < 1.0:
					continue
				others += p.protection_from(t)
			if threats.size() > 1:
				others /= float(threats.size() - 1)
			score += others * 1.5

			var range_to: = p.position.distance_to(primary)





			score -= absf(range_to - body.cls.ideal_range) * 0.055

			score += (here.distance_to(primary) - range_to) * 0.1 * aggression













			if p.position.y - primary.y > 2.0:
				score += 3.2

			if flanking:
				var want: = squad.flank_bearing(self)
				var have: = _flat_dir(primary, p.position)
				score += have.dot(want) * 3.2
		else:
			score += (here.distance_to(objective) - p.position.distance_to(objective)) * 0.34
			if p.kind == CoverPoint.Kind.HIGH:
				score += 0.4











			if p.upper:
				score += 2.4










			var bearing: = _threat_bearing()
			if bearing != Vector3.INF:
				score += p.protection_from(bearing) * 3.6
			for fh: Vector3 in far_hide:
				if _clear(space, p.hidden_eye(), fh):
					score -= FAR_FIRE.SEEN_SLOT
					break



			if not far_hide.is_empty():
				var at_him: = (p.position - here).dot(far_dir)
				if at_him > 0.0:
					score -= at_him * FAR_FIRE.AT_HIM


		if stair_at != Vector3.INF and p.position.distance_to(stair_at) < STAIR_GROUND:
			score -= STAIR_POST



		if not perch_at.is_empty() and not p.upper and not dug:
			for pe: Vector3 in perch_at:
				var he: Vector3 = p.hidden_eye()
				if p.position.y < pe.y - Squad.PERCH_UP and _perch_ray(space, pe, he):
					score -= PERCH_SEEN
					break




		if valid_mount_firing_position:
			score += 1.7







		if has_order() and not (up_blk != null and up_blk.storey_of(p.position) == up_k):
			score -= maxf(p.position.distance_to(order_at) - ORDER_SLACK, 0.0) * ORDER_LEASH











		score -= d * (walk_w * DUG_WALK_DISCOUNT if dug and prefer_dug else walk_w)
		if squad.suppressing.has(self):
			score -= d * 0.35
		score -= map.exposure_at(body.team, p.position) * 1.35
		if not map.walk_clear(here, p.position):
			score -= 0.8












		var spread: float = 3.2
		var spread_w: float = 0.55
		if dug and prefer_dug:
			spread = 3.6
			spread_w = 1.3
		for m in squad.members:
			if m == self or m.body.dead:
				continue
			var md: float = m.body.global_position.distance_to(p.position)
			if md < spread:
				score -= (spread - md) * spread_w




		if mates > 0 and have_primary:
			score -= maxf(p.position.distance_to(muster) - 11.0, 0.0) * 0.3
		if squad_mid != Vector3.INF and have_primary:
			score -= maxf(p.position.distance_to(squad_mid) - Squad.TEAM_SUPPORT_R, 0.0) * 0.15


		if p == cp:
			score += 1.2 if state == State.IN_COVER else -0.4
		if _now() - p.last_released_at < 3.0 and p != cp:
			score -= 0.5

		score += randf() * 0.45

		if p == cp:
			cur_score = score
		if score > best_score:
			best_score = score
			best = p
		if valid_mount_firing_position and score > best_mountable_score:
			best_mountable_score = score
			best_mountable = p




	if best_mountable != null:
		best = best_mountable
		best_score = best_mountable_score


































	var current_mount_valid: bool = body.cls.has_bipod and cp != null\
	and mountable_cover(cp)\
	and ( not have_primary or mount_can_bear(cp, primary) or _trench_swing(cp))
	var upgrading_to_mount: bool = body.cls.has_bipod and best != null\
	and mountable_cover(best)\
	and ( not have_primary or mount_can_bear(best, primary))\
	and not current_mount_valid


	var margin: = switch_margin()
	if ditch and best != null and best.low and cp != null and not cp.low:
		margin = SWITCH_MARGIN
	if cp != null and best != cp and not upgrading_to_mount and cur_score > -100000000.0\
	and best_score < cur_score + margin:
		return cp

	return best







const MARCH_MIN: = 26.0

const OPEN_DASH: = 8.0









const MARCH_STRIDE: = 1.4




const MARCH_LEG: = 35.0


static var march_snap: = not UserArgs.args.has("--nomarchsnap")










static var march_ground_on: bool = not UserArgs.args.has("--oldmarchleg")














static var drag_watch: = false
static var drag_exits: = {}


static func note_drag_exit(why: String) -> void :
	if drag_watch:
		TickCrew.count(drag_exits, why)




static func note_drag_state(why: String, left: float, held: float) -> void :
	if not drag_watch:
		return
	var k: = "%s | %s to go, held %s" % [why, 
		("<1m" if left < 1.0 else ("1-5m" if left < 5.0 else ("5-10m" if left < 10.0 else "10m+"))), 
		("<0.3s" if held < 0.3 else ("0.3-1s" if held < 1.0 else ("1-3s" if held < 3.0 else "3s+")))]
	TickCrew.count(drag_exits, k)


const MARCH_DIG_DETOUR: = 26.0










const RESCUE_DETOUR: = 30.0














static var order_leg_on: = not UserArgs.args.has("--oldorderleg")


func _order_leg() -> bool:
	if not has_order() or _obeying() or objective == Vector3.INF:
		return false
	if body.global_position.distance_to(objective) < MARCH_MIN:
		return false
	if has_target() or in_danger() or body.suppression > 0.05:
		return false
	if squad != null and (squad.in_contact() or (squad.drill != null and squad.drill.wary())):
		return false
	if squad != null and squad.field_order != null and squad.field_order.wary(body.global_position):
		return false
	if garrisoned() or holds_a_house() or _must_hold_trench():
		return false
	squad.release_move(self)


	if cp != null:
		if cp.reserved_by == body:
			cp.reserved_by = null
			cp.last_released_at = _now()
		cp = null
		_hull_slot = null
		_hull_slot_at = Vector3.INF
	var step: Vector3 = body.global_position\
	+ (objective - body.global_position).normalized() * MARCH_LEG
	if march_snap:
		step = _march_foot(step)
	_path_to(step, Soldier.RUN_SPEED)
	_advance_hold = MARCH_STRIDE
	return true







func _may_march() -> bool:
	if objective == Vector3.INF:
		return false
	if body.global_position.distance_to(objective) < MARCH_MIN:
		return false



	if has_target() or in_danger() or body.suppression > 0.05:
		return false



	if squad != null and squad.in_contact():
		return false


	if squad != null and squad.drill != null and squad.drill.wary():
		return false


	if squad != null and squad.field_order != null and squad.field_order.wary(body.global_position):
		return false



	if garrisoned() or holds_a_house() or _must_hold_trench() or in_trench():
		return false

	return not has_order()





















func _march_cut(a: Vector3, b: Vector3) -> bool:
	var w = game.arena.water if game != null and game.arena != null else null
	var ts: TerraceSet = Terraces.cur if Terraces.on else null
	if w == null and ts == null:
		return false
	var a2: = Vector2(a.x, a.z)
	var d: = Vector2(b.x - a.x, b.z - a.z)
	var n: = maxi(1, int(d.length() / 3.0))
	var lv0: int = ts.level_at(a2) if ts != null else 0
	for k in range(1, n + 1):
		var p: = a2 + d * (float(k) / float(n))
		if w != null and w.wet(p):
			return true
		if ts != null and ts.level_at(p) != lv0:
			return true
	return false


func _march_foot(step: Vector3) -> Vector3:
	if map == null or not map.covers(step) or not map.is_solid_world(step):
		return step
	var c: Vector2i = map.nearest_free(step)
	var free: Vector3 = map.fine_to_world(c.x, c.y)
	if not map.is_solid_world(free):
		return Vector3(free.x, step.y, free.z)
	var back: = body.global_position - step
	back.y = 0.0
	var n: = int(back.length())
	if n <= 1:
		return step
	back = back.normalized()
	for k in range(1, n):
		var p: = step + back * float(k)
		if not map.is_solid_world(p):
			return p
	return step


func _pick_advance_cover() -> CoverPoint:
	if PerfLab.no_cover:
		return null
	var here: = body.global_position
	var best: CoverPoint = null
	var best_score: = -1000000000.0
	var to_obj: = here.distance_to(objective)





	var live: = _live_threats()
	for p: CoverPoint in cover.near(here, BOUND_MAX, body.team):
		if not p.is_free(body):
			continue
		if hull_way_on and p.carrier != null and hull_walk == null and HullWalk.under_way(p):
			continue
		if storey_veto(p):
			continue
		if (garrisoned() or _must_hold_trench()) and not _is_dug(p):
			continue






		if holds_a_house() and not _in_house(p.position):
			continue
		if map.is_solid_world(p.position):
			continue
		var d: = here.distance_to(p.position)
		if d < 2.5 or d > BOUND_MAX:
			continue
		var gain: = to_obj - p.position.distance_to(objective)
		if gain < 1.5:
			continue
		if not _is_dug(p) and not live.is_empty()\
		and _wrong_side(p, live) > WRONG_SIDE:
			continue
		var score: = gain * 1.0 - d * 0.12



		if p.carrier != null:
			score += 2.4
		score -= map.exposure_at(body.team, p.position) * 1.1
		for m in squad.members:
			if m == self or m.body.dead:
				continue
			var md: float = m.body.global_position.distance_to(p.position)
			if md < 3.5:
				score -= (3.5 - md) * 0.5
		score += randf() * 0.8
		if score > best_score:
			best_score = score
			best = p











	if best == null and not garrisoned() and not has_order()\
	and not trench_fight() and not in_trench():
		for p: CoverPoint in cover.near(here, 20.0, body.team):
			if not p.is_free(body):
				continue
			if storey_veto(p):
				continue
			var d: = here.distance_to(p.position)
			if d < 5.0 or d > 20.0:
				continue
			if _now() - p.last_released_at < 8.0:
				continue
			var score: = - map.exposure_at(body.team, p.position) * 1.1 + randf() * 2.0
			if score > best_score:
				best_score = score
				best = p
	return best




static var storey_trace: bool = UserArgs.args.has("--storeytrace")
static var _storey_traced: = 0


func _take(p: CoverPoint) -> void :
	if storey_trace and p != null and body != null and _storey_traced < 40\
	and absf(p.position.y - body.global_position.y) > STOREY_GAP and body.global_position.y > 1.6:
		_storey_traced += 1
		print("[storeytrace] team %d man at y %.1f takes a place at y %.1f (%s, has_order %s):" % [body.team, 
			body.global_position.y, p.position.y, State.keys()[int(state)], str(has_order())])
		print_stack()







	if cp != null and cp != p and cp.reserved_by == body:
		cp.reserved_by = null
		cp.last_released_at = _now()
	if p != cp:
		_hull_slot = p if p != null and p.carrier != null else null
		_hull_slot_at = p.position if _hull_slot != null else Vector3.INF
	cp = p
	if cp != null:
		cp.reserved_by = body
		body.arm_cover_entry(cp)



		var wall: = _wall_back_wanted() and body.cover_entry == Soldier.CoverEntry.ARMED
		body.arm_wall_take(wall, _corner_side() if wall else 1.0)










func _sidearm(delta: float) -> void :
	_sidearm_cd -= delta
	if not body.being_dragged or body.dead:
		return
	if _sidearm_cd > 0.0:
		return
	_sidearm_cd = SIDEARM_INTERVAL

	var from: = body.chest_position() + Vector3.UP * 0.18
	var space: = body.get_world_3d().direct_space_state
	var best: Soldier = null
	var best_d: = SIDEARM_RANGE
	for e: Soldier in game.near(body.global_position, SIDEARM_RANGE):
		if e.team == body.team or e.dead or e.downed:
			continue
		var d: float = body.global_position.distance_to(e.global_position)
		if d >= best_d:
			continue
		if not _clear(space, from, e.chest_position()):
			continue
		best_d = d
		best = e
	if best == null:
		return
	body.fire_pistol_at(best.chest_position())



func _slot_protects(p: CoverPoint, threat: Vector3) -> bool:
	if p == null:
		return false
	if p.protection_from(threat) < 0.1:
		return false
	var space: = body.get_world_3d().direct_space_state
	return not _clear(space, p.hidden_eye(), threat + Vector3.UP * 1.2)

















func _down_hides(p: CoverPoint, threat: Vector3) -> bool:
	if p == null or not trench_duck_on or not _is_dug(p):
		return _slot_protects(p, threat)
	var space: = body.get_world_3d().direct_space_state
	return not _clear(space, p.hidden_eye(), threat + Vector3.UP * 1.2)




















func _peek_hides(p: CoverPoint, threat: Vector3) -> bool:
	if p == null or not ring_duck_on or _is_dug(p):
		return _down_hides(p, threat)
	var space: = body.get_world_3d().direct_space_state
	return not _clear(space, p.hidden_eye(), threat + Vector3.UP * 1.2)


func _can_engage_from(p: CoverPoint, threat: Vector3) -> bool:
	if p == null:
		return false
	if body.cls.has_bipod and mountable_cover(p)\
	and not mount_can_bear(p, threat) and not _trench_swing(p):
		return false
	var space: = body.get_world_3d().direct_space_state
	return _clear(space, p.exposed_eye(), threat + Vector3.UP * 1.2)





















func _live_threats() -> Array:
	var out: Array = squad.recent_threats(THREAT_FRESH, _storey())
	if _now() - _last_hurt_at < HURT_FRESH and _hurt_from != Vector3.ZERO:
		out.append(_hurt_from)
	if has_target():
		out.append(_target_pos)


	if far_dir != Vector3.ZERO:
		var far: = FAR_FIRE.proxy(self)
		if far != Vector3.INF:
			out.append(far)
	return out









func _threat_bearing() -> Vector3:
	if has_target():
		return _target_pos
	if _now() - _last_hurt_at < HURT_FRESH and _hurt_from != Vector3.ZERO:
		return _hurt_from

	if far_dir != Vector3.ZERO:
		var far: = FAR_FIRE.proxy(self)
		if far != Vector3.INF:
			return far
	if _now() - _heard_at < 4.0 and _heard_dir.length_squared() > 0.01:
		return body.global_position + _heard_dir * 20.0
	var here: = body.global_position
	var best: = Vector3.INF
	var best_d: = 1000000000.0
	for t in squad.recent_threats(THREAT_FRESH, _storey()):
		var d: float = here.distance_to(t)
		if d < best_d:
			best_d = d
			best = t
	return best










func _wrong_side(p: CoverPoint, threats: Array) -> float:
	var worst: = 0.0
	for t in threats:



		if p.position.distance_to(t) > SIGHT_RANGE:
			continue
		worst = maxf(worst, p.exposure_from(t))


	if far_dir != Vector3.ZERO and FAR_FIRE.fresh(self):
		worst = maxf(worst, p.exposure_from(p.position + far_dir * FAR_FIRE.PROXY))
	return worst



















func on_wrong_side() -> bool:





	if cp == null or _is_dug(cp):
		return false
	if state != State.IN_COVER and state != State.PEEK:
		return false
	return _wrong_side(cp, _live_threats()) > 0.3






const PERCH_LOOK: = 1.4

const PERCH_SEEN: = 7.5
var _perch_look_t: = -99.0


func _perch_ray(space: PhysicsDirectSpaceState3D, pe: Vector3, he: Vector3) -> bool:
	Squad.perch_rays += 1
	return _clear(space, Squad.perch_eye(pe, he), he)


var _perch_sees_me: = false


func _under_a_perch() -> bool:
	if not Squad.perch_on or squad == null or not is_instance_valid(squad) or squad.perches.is_empty()\
	or cp == null or cp.upper:
		_perch_sees_me = false
		return false
	var now: = _now()
	if now - _perch_look_t < PERCH_LOOK:
		return _perch_sees_me
	_perch_look_t = now
	_perch_sees_me = false
	var space: = body.get_world_3d().direct_space_state
	var he: Vector3 = cp.hidden_eye()
	for pe: Vector3 in squad.perch_positions():
		if cp.position.y < pe.y - Squad.PERCH_UP and _perch_ray(space, pe, he):
			_perch_sees_me = true
			break
	return _perch_sees_me



func _hidden_from_perches(p: CoverPoint) -> bool:
	if p == null:
		return false
	var space: = body.get_world_3d().direct_space_state
	var he: Vector3 = p.hidden_eye()
	for pe: Vector3 in squad.perch_positions():
		if p.position.y < pe.y - Squad.PERCH_UP and _perch_ray(space, pe, he):
			return false
	return true





const PERCH_MOVE_EVERY: = 5.0
var _perch_move_t: = -99.0


func _perch_move() -> bool:
	if not _under_a_perch():
		return false
	var now: = _now()
	if now - _perch_move_t < PERCH_MOVE_EVERY or _obeying() or direct_on:
		return false
	_perch_move_t = now
	var better: = _best_cover(has_target(), false)
	if better == null or better == cp or not _hidden_from_perches(better):
		return false
	Squad.perch_moves += 1
	_why = "under-a-window"
	_take(better)
	_path_to(cp.position, Soldier.RUN_SPEED)
	_cover_cd = COVER_COMMIT
	_goto(State.MOVE_TO_COVER)
	return true












var wrong_worst: = 0.0
var _wrong_since: = -1.0























static var trench_moves_on: = not UserArgs.args.has("--oldtrenchmoves")
static var trench_crouch_on: = not UserArgs.args.has("--notrenchcrouch")










static var trench_pace_on: = not UserArgs.args.has("--oldtrenchpace")



const PASS_STANCE: = 0.35
const PASS_UP_FROM: = 0.25


const DODGE_SETTLED: = 0.8
const DODGE_ROLL: = 1.8



const DODGE_PAD: = 1.0
const DODGE_KEEP: = 1.0

const DODGE_BANK: = 1.2

static var dodge_why: = {}



var _dodge_nade = null
var _dodge_to: = Vector3.INF
var _dodge_at: = -100.0

var _dodge_post: CoverPoint = null

const DODGE_POST_R: = 9.0

const DODGE_REPICK: = 0.4
var _dodge_back: CoverPoint = null





const DITCH_BEND: = 2.5
const DITCH_OVER: = 1.5


const BEND_LOOK: = 3.0
var _bend_t: = 0.0

const BEND_BLIND: = 5.0
var _bend_blind_t: = 0.0




const BEND_NEAR: = 12.0
func _bend_near() -> bool:
	for p: CoverPoint in cover.near(body.global_position, BEND_NEAR, body.team):
		if p.low and p.is_free(body):
			return true
	return false



func _ditch_fight(at: Vector3) -> bool:
	return trench_moves_on and TrenchRuns.bends_on and at.y < -0.4 and in_trench()\
	and game != null and game.trench != null and game.trench.contains_point(at)





func _still_hides(p: CoverPoint, threat: Vector3) -> bool:
	return _down_hides(p, threat) if trench_moves_on else _slot_protects(p, threat)







func _trench_dodge(near: Grenade, near_d: float) -> bool:


	if near_d > _nade_reach(near):

		return is_instance_valid(_dodge_nade) and _dodge_nade.live


	var nades: = _nades_near()
	var fresh: bool = _dodge_to == Vector3.INF or not is_instance_valid(_dodge_nade)\
	or not _dodge_nade.live
	if fresh or (_now() - _dodge_at > DODGE_REPICK and not _dodge_kept(_dodge_to, nades)):
		if route_why_on:
			var k: = "first" if _dodge_to == Vector3.INF else ("next nade" if fresh else "unclear")
			TickCrew.count(dodge_why, k)
		_dodge_nade = near
		_dodge_at = _now()


		_dodge_post = _dodge_slot(nades)
		_dodge_to = _dodge_post.position if _dodge_post != null else _dodge_spot(nades)
		if _dodge_to == Vector3.INF:
			_dodge_to = _trench_escape(near.global_position)
		_repath_t = 0.0

		_low_t = 0.0
		if _dodge_to == Vector3.INF:
			return false
	if _dodge_post != null:
		if cp != _dodge_post:
			if _dodge_back != null and _dodge_back.reserved_by == body:
				_dodge_back.reserved_by = null
				_dodge_back.last_released_at = _now()
			_dodge_back = null
			_take(_dodge_post)
			_why = "nade-post"
			_cover_cd = COVER_COMMIT
			_goto(State.MOVE_TO_COVER)
	else:
		if cp != null:
			if _dodge_back == null and cp.reserved_by == body:
				_dodge_back = cp
			cp = null
		if state != State.ADVANCE:
			_goto(State.ADVANCE)
			_advance_hold = 0.0
	var here: = body.global_position
	if _repath_t <= 0.0 and Vector2(_dodge_to.x - here.x, _dodge_to.z - here.z).length() > 0.5\
	and ( not body.is_moving() or _path_goal.distance_to(_dodge_to) > 0.5):
		_repath_t = 0.6
		_path_to(_dodge_to, Soldier.RUN_SPEED)
	return true




func _nade_reach(g: Grenade) -> float:
	return Grenade.BLAST + (DODGE_SETTLED if g._resting else DODGE_ROLL)




func _nades_near() -> Array:
	var out: Array = []
	var here: = body.global_position
	for g in game.grenades:
		if not is_instance_valid(g) or not g.live or not g.lethal:
			continue
		if not TunnelNet.same_storey(here, g.global_position):
			continue
		if here.distance_to(g.global_position) > Grenade.SUPPRESS_RADIUS + 4.0:
			continue
		if _own_nade_flying(g):
			continue
		out.append([g.global_position, _nade_reach(g)])
	return out






func _dodge_kept(at: Vector3, nades: Array) -> bool:
	for n: Array in nades:
		if Vector2(at.x - n[0].x, at.z - n[0].z).length() < Grenade.LETHAL + DODGE_KEEP:
			return false
	return true




func _dodge_clear(at: Vector3, nades: Array, pad: float) -> bool:
	for n: Array in nades:
		if not _dodge_safe(at, n[0], float(n[1]) + pad):
			return false
	return true




func _dodge_safe(at: Vector3, burst: Vector3, reach: float) -> bool:
	var d: = Vector2(at.x - burst.x, at.z - burst.z).length()
	if d > reach:
		return true
	if d < Grenade.LETHAL + DODGE_BANK:
		return false
	var space: = body.get_world_3d().direct_space_state
	_clear_query.from = burst + Vector3.UP * 0.25
	_clear_query.to = Vector3(at.x, at.y + 1.0, at.z)
	_clear_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
	_clear_query.collide_with_areas = false
	_clear_query.collide_with_bodies = true
	return not space.intersect_ray(_clear_query).is_empty()





func _dodge_slot(nades: Array) -> CoverPoint:
	var here: = body.global_position
	var flat: = Vector2(here.x, here.z)
	var runs: TrenchRuns = game.trench.runs
	var sys: = runs.system_at(flat) if runs != null else -1
	var cand: Array = []
	for p: CoverPoint in cover.near(here, DODGE_POST_R, body.team):
		if p == cp or not _is_dug(p) or not p.is_free(body) or p.carrier != null:
			continue
		if sys >= 0 and runs.system_at(Vector2(p.position.x, p.position.z)) != sys:
			continue
		cand.append(p)
	cand.sort_custom( func(a: CoverPoint, b: CoverPoint) -> bool:
		return a.position.distance_squared_to(here) < b.position.distance_squared_to(here))
	for p: CoverPoint in cand:
		var q: = Vector2(p.position.x, p.position.z)
		var past: = false
		for n: Array in nades:
			var bomb: = Vector2(n[0].x, n[0].z)
			if Geometry2D.get_closest_point_to_segment(bomb, flat, q).distance_to(bomb)\
			< minf(Grenade.LETHAL, flat.distance_to(bomb) - 0.3):
				past = true
				break
		if not past and _dodge_clear(p.position, nades, DODGE_PAD):
			return p
	return null





func _dodge_spot(nades: Array) -> Vector3:
	var here: = body.global_position
	var flat: = Vector2(here.x, here.z)
	var cand: Array = []
	if game.trench.runs != null:
		for q: Vector2 in game.trench.runs.nodes_near(flat, TRENCH_DUCK):
			cand.append(q)
	for c: Vector2i in game.trench.cells_near(here, TRENCH_DUCK):
		var w: Vector3 = game.trench.centre_of(c)
		cand.append(Vector2(w.x, w.z))
	cand.sort_custom( func(a: Vector2, b: Vector2) -> bool:
		return a.distance_squared_to(flat) < b.distance_squared_to(flat))
	for q: Vector2 in cand:
		var past: = false
		for n: Array in nades:
			var bomb: = Vector2(n[0].x, n[0].z)

			if Geometry2D.get_closest_point_to_segment(bomb, flat, q).distance_to(bomb)\
			< minf(Grenade.LETHAL, flat.distance_to(bomb) - 0.3):
				past = true
				break
		if past:
			continue
		var at: = Vector3(q.x, here.y, q.y)
		if _dodge_clear(at, nades, DODGE_PAD):
			return at
	return Vector3.INF







func _resume_dodge() -> bool:
	if is_instance_valid(_dodge_nade) and _dodge_nade.live:
		return state == State.ADVANCE and cp == null

	if _dodge_back != null and state == State.ADVANCE and cp == null\
	and not _dodge_clear(_dodge_back.position, _nades_near(), 0.0):
		return true
	var back: = _dodge_back
	_dodge_back = null
	_dodge_nade = null
	_dodge_to = Vector3.INF
	_dodge_post = null
	if back == null:
		return false
	if state != State.ADVANCE or cp != null or back.reserved_by != body\
	or not back.is_valid():
		if back.reserved_by == body and cp != back:
			back.reserved_by = null
			back.last_released_at = _now()
		return false
	_why = "nade-back"
	_take(back)
	_path_to(back.position, Soldier.RUN_SPEED)
	_cover_cd = COVER_COMMIT
	_goto(State.MOVE_TO_COVER)
	return true





















static var trench_gears_on: bool = not UserArgs.args.has("--oldtrenchgears")
enum Gear{RUN, BENT, FIGHT}
const GEAR_ABOUT_IN: = 110.0
const GEAR_ABOUT_OUT: = 125.0
const GEAR_FIGHT_IN: = 30.0
const GEAR_FIGHT_OUT: = 40.0
const GEAR_CALM: = 4.0
const GEAR_RUN_MS: = 700
var _gear: int = Gear.RUN
var _gear_calm_at: = -1.0



func _trench_gear() -> int:
	body.trench_run_until = 0
	if not trench_crouch_on or not in_trench():
		_gear = Gear.RUN
		_gear_calm_at = -1.0
		return _gear

	if is_instance_valid(_dodge_nade) and _dodge_nade.live and _dodge_to != Vector3.INF\
	and Vector2(_dodge_to.x - body.global_position.x, 
			_dodge_to.z - body.global_position.z).length() > 0.6:
		_gear = Gear.RUN
		_gear_calm_at = -1.0
		return _gear
	var here: = body.global_position
	var near: = INF
	if squad != null and is_instance_valid(squad) and not squad.known.is_empty():
		for id in squad.known:
			var k: Dictionary = squad.known[id]
			var q: Vector3 = k.pos
			var d2: = (q.x - here.x) * (q.x - here.x) + (q.z - here.z) * (q.z - here.z)
			if d2 < near:
				near = d2
		near = sqrt(near)
	var sighted: = INF
	if has_target():
		sighted = Vector2(_target_pos.x - here.x, _target_pos.z - here.z).length()
	var fight_r: = GEAR_FIGHT_OUT if _gear == Gear.FIGHT else GEAR_FIGHT_IN
	var about_r: = GEAR_ABOUT_IN if _gear == Gear.RUN else GEAR_ABOUT_OUT
	var want: int = Gear.RUN
	if trench_fight() or near <= fight_r or sighted <= fight_r:
		want = Gear.FIGHT
	elif near <= about_r or sighted < INF or in_danger() or PlankDuck.want(body) > 0.0:
		want = Gear.BENT
	if want >= _gear:
		_gear = want
		_gear_calm_at = -1.0
	else:
		var now: = _now()
		if _gear_calm_at < 0.0:
			_gear_calm_at = now
		elif now - _gear_calm_at >= GEAR_CALM:
			_gear = want
			_gear_calm_at = -1.0
	if _gear == Gear.RUN:
		body.trench_run_until = SimClock.ms() + GEAR_RUN_MS
	return _gear




var _low: = false
var _low_t: = 0.0
func _trench_low() -> bool:



	if is_instance_valid(_dodge_nade) and _dodge_nade.live and _dodge_to != Vector3.INF\
	and Vector2(_dodge_to.x - body.global_position.x, 
			_dodge_to.z - body.global_position.z).length() > 0.6:
		return false
	return trench_crouch_on and in_trench() and (trench_fight() or has_target()
		or in_danger() or (squad != null and squad.in_contact()))








const TRENCH_LIP: = 2.2









func in_trench() -> bool:
	if game == null or game.trench == null:
		return false

	if body.global_position.y < TunnelNet.BELOW_Y:
		return false
	return body.global_position.y < -0.5\
	and game.trench.contains_point(body.global_position)



func garrisoned() -> bool:

	return (squad != null and squad.garrison) or order_garrison







func holds_a_house() -> bool:
	return order_house != null and not order_house.fallen










func _in_house(p: Vector3) -> bool:
	if order_house == null:
		return false



	if order_house.has_method("same_storey"):
		return order_house.same_storey(order_at, p, HOUSE_PAD)
	return order_house.contains(p, HOUSE_PAD)






func trench_fight() -> bool:
	return cqb_at != Vector3.INF










func _scan_trench_contact() -> void :
	cqb_at = Vector3.INF
	var quick: bool = BLIND_TACTICS.react_on and in_trench()
	react_k = BLIND_TACTICS.REACT_K if quick else 1.0

	cqb_quick = CQB_HOME.quick(self)
	if cqb_quick:
		react_k = minf(react_k, CQB_DIALS.react_inside)
		quick = true
	body.quick_face = quick
	if not in_trench():
		return
	var trench = game.trench
	var here: = body.global_position
	var now: = _now()
	var best: = 1000000000.0
	var best_id: = 0




	var keep: = BodyTempo.goals_on
	for id in contacts:
		var c: Contact = contacts[id]
		if c.enemy == null or not is_instance_valid(c.enemy)\
		or c.enemy.dead or c.enemy.downed:
			continue
		var held: bool = keep and id == _cqb_id
		if c.confidence(now) < (CQB_KEEP_CONF if held else 0.25):
			continue
		var d: = here.distance_to(c.last_pos)
		if d > TRENCH_CQB:
			continue
		var score: = d - (CQB_STICK if held else 0.0)
		if score >= best:
			continue
		if not trench.near_dug(c.last_pos, TRENCH_LIP):
			continue
		best = score
		best_id = id
		cqb_at = c.last_pos
	_cqb_id = best_id
	if cqb_at != Vector3.INF:
		cqb_ticks += 1











func _trench_escape(from: Vector3) -> Vector3:
	if game == null or game.trench == null:
		return Vector3.INF
	var here: = body.global_position
	var best: = Vector3.INF
	var best_score: = -1000000000.0
	for c: Vector2i in game.trench.cells_near(here, TRENCH_DUCK):
		var at: Vector3 = game.trench.centre_of(c)
		at.y = here.y
		var out_of_it: float = at.distance_to(from)
		if out_of_it < 2.0:
			continue
		var score: float = minf(out_of_it, Grenade.BLAST + 2.0) * 1.0\
		- here.distance_to(at) * 0.32
		if score > best_score:
			best_score = score
			best = at





	if game.trench.runs != null:
		for q: Vector2 in game.trench.runs.nodes_near(Vector2(here.x, here.z), TRENCH_DUCK):
			var at: = Vector3(q.x, here.y, q.y)
			var out_of_it: float = at.distance_to(from)
			if out_of_it < 2.0:
				continue
			var score: float = minf(out_of_it, Grenade.BLAST + 2.0) * 1.0\
			- here.distance_to(at) * 0.32
			if score > best_score:
				best_score = score
				best = at
	return best






























func holds_a_bay() -> bool:
	if cp == null or not _is_dug(cp):
		return false
	if not (in_trench() or garrisoned()):
		return false
	if game == null or game.trench == null:
		return true
	return game.trench.near_dug(objective, BAY_HOLD_NEAR)



func switch_margin() -> float:







	if holds_a_bay() or (TrenchRuns.polish_on and in_trench())\
	or (holds_a_house() and _in_house(body.global_position)):
		return GARRISON_MARGIN
	return SWITCH_MARGIN








func _must_hold_trench() -> bool:
	return in_trench() and (garrisoned() or trench_fight())





static var trench_stay_on: bool = not UserArgs.args.has("--oldtrenchstay")

static var kept_below: = 0



func _sent_into_trench() -> bool:
	return trench_stay_on and order_at != Vector3.INF and game != null and game.trench != null\
	and game.trench.contains_point(order_at)


func _flanked() -> bool:



















	if in_trench():
		return false








	if holds_a_house() and _in_house(body.global_position):
		return false
	var here: = body.global_position
	var dirs: Array[Vector3] = []
	for t in _live_threats():
		var d: = _flat_dir(here, t)
		if d.length_squared() < 0.01 or here.distance_to(t) > SIGHT_RANGE:
			continue

		var fresh: = true
		for e in dirs:
			if e.dot(d) > 0.94:
				fresh = false
				break
		if fresh:
			dirs.append(d)
	for i in dirs.size():
		for j in range(i + 1, dirs.size()):
			if dirs[i].dot(dirs[j]) < FLANK_COS:
				return true
	return false



































































static var look_ahead_on: = not UserArgs.args.has("--nolookahead")



static var look_leg_on: = look_ahead_on and not UserArgs.args.has("--nolookleg")
static var press_wedge_on: = look_ahead_on and not UserArgs.args.has("--nopresswedge")


const LOOK_START_ZONE: = 0.8
const LOOK_END_ZONE: = 1.0


const LOOK_REPLAN_GAP: = 1.2


const LOOK_RAY_H: = 0.35
var _look_serial: = -1
var _look_index: = -1
var _look_at: = -1000.0
var _look_query: PhysicsRayQueryParameters3D = null


static var look_checks: = 0
static var look_blocked: = 0
static var look_replans: = 0
static var look_setdowns: = 0
static var look_us: = 0


func _look_ahead() -> void :
	if not look_leg_on or map == null or body == null or body.dead or body.downed:
		return
	if not body.is_moving() or body.below or body.carrier != null or body.seated:
		return


	if body.is_prone():
		return
	var i: int = body.path_index
	if body.route_serial == _look_serial and i == _look_index:
		return
	_look_serial = body.route_serial
	_look_index = i
	if body.traversing_trench() or body.traversing_ladder() or body.crawling\
	or body.vault_committed() or body.keeping_station():
		return
	var here: = body.global_position
	var wp: Vector3 = body.path[i]


	if absf(here.y) > 0.6 or absf(wp.y) > 0.6:
		return
	if not map.covers(here) or not map.covers(wp):
		return
	var t0: = Time.get_ticks_usec()
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_checks"):
		look_checks += 1
	var blocked: = _leg_blocked(here, wp)
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_us", Time.get_ticks_usec() - t0):
		look_us += Time.get_ticks_usec() - t0
	if not blocked:
		return
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_blocked"):
		look_blocked += 1
	var now: = _now()
	if now - _look_at < LOOK_REPLAN_GAP:




		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_setdowns"):
			look_setdowns += 1
		var was: = body.global_position
		_unstick_body()
		if body.global_position.distance_squared_to(was) < 0.0001:
			body.halt()
		return
	_look_at = now
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.look_replans"):
		look_replans += 1
	var goal: Vector3 = body.path[body.path.size() - 1]
	var serial: int = body.route_serial
	_force_repath = true
	_path_to(goal, body.move_speed)


	if body.route_serial == serial and _path_pending_dest == Vector3.INF:
		body.halt()







func _leg_blocked(a: Vector3, b: Vector3) -> bool:
	return not leg_open_on(map, a, b) and _leg_ray(a, b)









const KNEE_RAY_H: = 0.45

static var knee_ray_on: bool = not UserArgs.args.has("--oldstraight")


func _leg_ray(a: Vector3, b: Vector3, unknown: = true, h: = LOOK_RAY_H) -> bool:
	if body == null or not body.is_inside_tree():
		return unknown
	var space: = body.get_world_3d().direct_space_state
	if space == null:
		return unknown
	if _look_query == null:
		_look_query = PhysicsRayQueryParameters3D.new()
		_look_query.collision_mask = Soldier.LAYER_WORLD
		_look_query.collide_with_areas = false
		_look_query.collide_with_bodies = true
	var up: = Vector3.UP * h
	_look_query.from = Vector3(a.x, a.y, a.z) + up
	_look_query.to = Vector3(b.x, a.y, b.z) + up
	var hit: = space.intersect_ray(_look_query)


	if not hit.is_empty() and not (hit.get("collider") is Vehicle):
		return true



	return _leg_wet(a, b) or _leg_net(a, b)






var _lead_out: = Vector3.INF



func _net_lead(serial: int) -> void :
	if _lead_out == Vector3.INF or body == null:
		return
	if body.route_serial != serial and body.path_index < body.path.size():
		body.path.insert(body.path_index, _lead_out)
	_lead_out = Vector3.INF


func _leg_net(a: Vector3, b: Vector3) -> bool:
	return game != null and game.trench != null and game.trench.has_method(&"net_leg_barred")\
	and game.trench.net_leg_barred(a, b)


















static var river_walls: = not UserArgs.args.has("--wadeacross")


func _leg_wet(a: Vector3, b: Vector3) -> bool:
	if not river_walls or game == null or map == null:
		return false
	var arena = game.get("arena")
	if arena == null or arena.get("water") == null:
		return false
	return leg_wet_on(map, arena.water, a, b)











static func leg_wet_on(m: TacticalMap, w: WaterNet, a: Vector3, b: Vector3) -> bool:
	if m == null or w == null:
		return false
	var a2: = Vector2(a.x, a.z)
	if w.depth_at(a2) > WaterNet.WADE_DEPTH:
		return false
	var d: = Vector2(b.x - a.x, b.z - a.z)
	var len: = d.length()
	if len < 0.05:
		return false
	var u: = d / len
	var t: = 0.0
	while true:
		var q: = a2 + u * t
		var e: = w.edge_at(q)
		if e < 0.0 and w.depth_at(q) > WaterNet.WADE_DEPTH:
			var c: = Vector3(q.x, 0.0, q.y)
			if m.covers(c) and m.is_solid_world(c):
				return true
		if t >= len:
			return false
		t = minf(t + maxf(e, WET_STEP), len)
	return false




const WET_STEP: = 0.4















static var crossing_routes: = river_walls and not UserArgs.args.has("--nocrossroute")


const CROSS_END: = 1.5



const CROSS_OPEN_MS: = 4000

static var _cross_open: = {}


var _cross_whole: = false


var _cross_shut: = false



var _cross_pick: = Vector3.INF
var _cross_goal: = Vector3.INF

const CROSS_KEEP: = 0.85



const CROSS_RETRY: = 6.0
var _cross_none_at: = - INF





func _objective_across() -> bool:
	if not crossing_routes or objective == Vector3.INF or game == null:
		return false
	if _now() - _cross_none_at < CROSS_RETRY:
		return false
	var arena = game.get("arena")
	if arena == null or arena.get("water") == null or arena.bridges.is_empty():
		return false
	if garrisoned() or holds_a_house() or _must_hold_trench():
		return false
	var w: WaterNet = arena.water
	var here: = body.global_position
	var la: = w.land_at(Vector2(here.x, here.z))
	var lb: = w.land_at(Vector2(objective.x, objective.z))
	if la >= 0 and lb >= 0 and la != lb:
		return true




	if la < 0 or la != lb or _cross_goal == Vector3.INF\
	or _cross_goal.distance_to(objective) > 3.0:
		return false
	if here.distance_to(objective) <= ORDER_ARRIVE or has_target() or in_danger():
		_cross_goal = Vector3.INF
		return false
	return true






const CROSS_DRY_NEAR: = 60.0


func _crossing_route(from: Vector3, dest: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	_cross_whole = false
	_cross_shut = false
	if not crossing_routes or game == null or map == null:
		return out
	var arena = game.get("arena")
	if arena == null or arena.get("water") == null or arena.bridges.is_empty():
		return out
	var w: WaterNet = arena.water




	if deck_route_on and _on_roadway(arena, from):
		return out
	var la: = w.land_at(Vector2(from.x, from.z))
	var lb: = w.land_at(Vector2(dest.x, dest.z))
	if la < 0 or lb < 0 or la == lb:
		return out


	if not WaterNet.old_bank_land and from.distance_squared_to(dest) < CROSS_DRY_NEAR * CROSS_DRY_NEAR\
	and w.dry_between(Vector2(from.x, from.z), Vector2(dest.x, dest.z)):
		return out
	var flags: = [map.last_path_ok, map.last_path_partial, map.last_path_failed, 
		map.last_path_deferred]
	var chain: = _crossing_chain(arena, w, la, lb, from, dest)
	if chain.is_empty():
		_cross_none_at = _now()
		_cross_shut = true
	else:
		var cur: = from
		var whole: = true
		for hop: Array in chain:
			var near: Vector3 = hop[0]
			var far: Vector3 = hop[1]
			var leg: = map.find_path(cur, near)
			if leg.is_empty():
				whole = false
				break
			if map.last_path_partial:
				_keep_last_hop(leg, cur, near)
				out.append_array(leg)
				whole = false
				break
			out.append_array(leg)
			var span: = map.find_path(near, far)
			if span.is_empty() or map.last_path_partial:
				whole = false
				break
			out.append_array(span)
			cur = far
		if whole:
			var tail: = map.find_path(cur, dest)
			if tail.is_empty():
				whole = false
			else:
				if map.last_path_partial:
					_keep_last_hop(tail, cur, dest)
					whole = false
				out.append_array(tail)
		_cross_whole = whole
	if out.is_empty():
		map.last_path_ok = flags[0]
		map.last_path_partial = flags[1]
		map.last_path_failed = flags[2]
		map.last_path_deferred = flags[3]
	return out


static var deck_route_on: = not UserArgs.args.has("--olddeckroute")



static func _on_roadway(arena, p: Vector3) -> bool:
	for b in arena.bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		var lo: Vector2 = b.local(p)
		if absf(lo.x) <= b.ramp_end() and absf(lo.y) <= Bridge.LANE_W * 0.5 and p.y >= float(b.deck_y) - 0.6:
			return true
	return false





func _crossing_chain(arena, w: WaterNet, la: int, lb: int, from: Vector3, 
		dest: Vector3) -> Array:
	var edges: Array = []
	for b in arena.bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		var reach: float = b.ramp_end() + CROSS_END
		var e0: Vector3 = b.origin + b.ax * reach
		var e1: Vector3 = b.origin - b.ax * reach
		e0.y = 0.0
		e1.y = 0.0
		var l0: = w.land_at(Vector2(e0.x, e0.z))
		var l1: = w.land_at(Vector2(e1.x, e1.z))
		if l0 < 0 or l1 < 0 or l0 == l1:
			continue
		if not _crossing_open(b, e0, e1):
			continue
		edges.append([l0, e0, l1, e1])
	var keep: = _cross_goal != Vector3.INF and _cross_goal.distance_to(dest) < 3.0
	var best: Array = []
	var best_d: = INF
	var stack: Array = [[la, from, [], 0.0, {la: true}]]
	while not stack.is_empty():
		var st: Array = stack.pop_back()
		var land: int = st[0]
		var at: Vector3 = st[1]
		var hops: Array = st[2]
		var d: float = st[3]
		if land == lb:
			var total: = d + at.distance_to(dest)
			if keep and (hops[0][0] as Vector3).distance_to(_cross_pick) < 1.0:
				total *= CROSS_KEEP
			if total < best_d:
				best_d = total
				best = hops
			continue
		if hops.size() >= 3 or d >= best_d:
			continue
		var seen: Dictionary = st[4]
		for e: Array in edges:
			for side in 2:
				if int(e[side * 2]) != land or seen.has(int(e[(1 - side) * 2])):
					continue
				var near: Vector3 = e[side * 2 + 1]
				var far: Vector3 = e[(1 - side) * 2 + 1]
				var s2: = seen.duplicate()
				s2[int(e[(1 - side) * 2])] = true
				var h2: = hops.duplicate()
				h2.append([near, far])
				stack.append([int(e[(1 - side) * 2]), far, h2, 
					d + at.distance_to(near) + near.distance_to(far), s2])
	if not best.is_empty():
		_cross_pick = best[0][0]
		_cross_goal = dest
	return best




func _crossing_open(b, e0: Vector3, e1: Vector3) -> bool:
	var id: int = b.get_instance_id()
	var now: = SimClock.ms()
	var c: Array = _cross_open.get(id, [])
	if not c.is_empty() and now < int(c[0]):
		return bool(c[1])
	if _cross_open.size() > 64:
		_cross_open.clear()
	var p: = map.find_path(e0, e1)
	var ok: = not p.is_empty() and not map.last_path_partial
	_cross_open[id] = [now + CROSS_OPEN_MS, ok]
	return ok




func _leg_open(a: Vector3, b: Vector3) -> bool:
	return leg_open_on(map, a, b) or not _leg_ray(a, b, false)








func _keep_last_hop(p: PackedVector3Array, from: Vector3, dest: Vector3) -> void :
	if p.is_empty() or absf(dest.y) > 0.6:
		return
	var last: Vector3 = p[p.size() - 1]
	if Vector2(last.x - dest.x, last.z - dest.z).length_squared() > 0.0025:
		return
	var prev: Vector3 = p[p.size() - 2] if p.size() > 1 else from
	if absf(prev.y) > 0.6:
		return
	if _leg_ray(prev, dest, false):
		p.remove_at(p.size() - 1)
		if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.hops_dropped"):
			hops_dropped += 1



static var hops_dropped: = 0






func _hop_open(p: PackedVector3Array, from: Vector3, dest: Vector3) -> bool:
	if map == null or not map.covers(dest)\
	or not map.is_solid_world(dest) or absf(dest.y) > 0.6:
		return true
	var prev: Vector3 = p[p.size() - 2] if p.size() > 1 else from
	if absf(prev.y) > 0.6:
		return true
	return not _leg_ray(prev, dest, false)




static func leg_open_on(map: TacticalMap, a: Vector3, b: Vector3) -> bool:
	if map == null or not map.covers(a) or not map.covers(b):
		return true
	var d: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var len: = d.length()
	var skip_a: = LOOK_START_ZONE if map.is_solid_world(a) else 0.0
	var skip_b: = LOOK_END_ZONE if map.is_solid_world(b) else 0.0
	if len <= skip_a + skip_b + 0.1:
		return true
	var steps: = int(len / (TacticalMap.CELL * 0.7)) + 1
	for k in range(1, steps):
		var along: = len * float(k) / float(steps)
		if along < skip_a or along > len - skip_b:
			continue
		if map.is_solid_world(a + d * (along / len)):
			return false
	return true








const WEDGE_FOR: = 1.1













const WEDGE_RETRY: = 0.7

const WEDGE_MOVE_M: = 0.35


const WEDGE_PRESS_T: = 0.3

var _trench_wedge_goal: = Vector3.INF

static var trench_wedge_gave_up: = 0





const PIT_PRESS_T: = 0.8
var _pit_repathed: = false
static var pit_unsticks: = 0


const PIT_WALK_OUT_T: = 2.0
var _pit_repath_at: = - INF
static var pit_walkouts: = 0


const PIT_STALL_T: = 1.5
var _pit_stall_t: = 0.0
var _pit_stall_at: = 0.0
var _pit_stall_pos: = Vector3.ZERO




func _pit_way_out() -> PackedVector3Array:
	var list = game.get("pits") if game != null else null
	if list == null:
		return PackedVector3Array()
	for t in list:
		if is_instance_valid(t) and t.built and t.in_hole(body.global_position):
			return t.way_out(body.global_position)
	return PackedVector3Array()




func _in_tank_pit() -> bool:
	return TankPit.evict_on and game != null and game.has_method("pit_ride_y")\
	and game.pit_ride_y(body.global_position) < -0.4























func _tick_wedge() -> void :








	var trench_route: = TrenchRuns.polish_on and body != null and in_trench()\
	and body.path_index < body.path.size() and body.path[body.path_index].y < -0.5



















	if TankPit.evict_on and body != null\
	and body.global_position.y < -0.4 and not body.traversing_trench()\
	and not body.is_prone() and not body.digging and body.carrier == null\
	and _in_tank_pit():




		var now: = _now()
		var dt: = clampf(now - _pit_stall_at, 0.0, 0.5)
		_pit_stall_at = now
		if body.global_position.distance_to(_pit_stall_pos) > 0.3\
		or _path_goal == Vector3.INF or Vector2(_path_goal.x - body.global_position.x, 
				_path_goal.z - body.global_position.z).length() <= 1.5:
			_pit_stall_pos = body.global_position
			_pit_stall_t = 0.0
		elif body.is_moving():
			_pit_stall_t += dt
			if _pit_stall_t > PIT_STALL_T:
				_pit_stall_t = 0.0
				var way: = _pit_way_out()
				if way.size() > 0:
					if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.pit_walkouts"):
						pit_walkouts += 1
					body.follow(way, body.move_speed)
					_path_goal = way[way.size() - 1]
					_path_issued_at = _now()
					return
	else:
		_pit_stall_t = 0.0
		_pit_stall_at = _now()
		if body != null:
			_pit_stall_pos = body.global_position
	var pressing: = press_wedge_on and body != null and body.wall_press_t > WEDGE_PRESS_T\
	and (body.global_position.y > -0.5 or _in_tank_pit())




	if pressing and body.global_position.y <= -0.5:
		if body.wall_press_t > PIT_PRESS_T and not _pit_repathed\
		and _path_goal != Vector3.INF:
			_pit_repathed = true
			_pit_repath_at = _now()
			if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.pit_unsticks"):
				pit_unsticks += 1
			_path_fail_streak = maxi(_path_fail_streak, PATH_FAIL_EXACT_AT)
			_force_repath = true
			_path_to(_path_goal, _path_pending_speed if _path_pending_speed > 0.0\
			else body.move_speed)
			return




		if _pit_repathed and body.wall_press_t > PIT_PRESS_T\
		and _now() - _pit_repath_at > PIT_WALK_OUT_T and _in_tank_pit():
			var way: = _pit_way_out()
			if way.size() > 0:
				_pit_repath_at = _now()
				if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.pit_walkouts"):
					pit_walkouts += 1
				body.follow(way, body.move_speed)
				_path_goal = way[way.size() - 1]
				_path_issued_at = _now()
				return
	elif body != null and body.wall_press_t <= WEDGE_PRESS_T:
		_pit_repathed = false
	if not _large_battle_ai() and not trench_route and not _fob_wedge_zone()\
	and not pressing:
		_wedge_t = 0.0
		_wedge_tries = 0
		if body != null:
			_wedge_pos = body.global_position
		return



	if body == null or body.dead or body.downed or not body.is_moving()\
	or body.traversing_trench() or body.traversing_ladder() or body.crawling or body.throwing\
	or body.digging or body.salvaging or body.carrier != null or body.is_prone()\
	or body.trench_pass != null:
		_wedge_t = 0.0
		_wedge_pos = body.global_position if body != null else Vector3.ZERO

		if body != null and not body.is_moving():
			_trench_wedge_goal = Vector3.INF
		return
	if body.global_position.distance_to(_wedge_pos) >= WEDGE_MOVE_M:
		_wedge_t = 0.0
		_wedge_pos = body.global_position
		return
	_wedge_t += think_dt
	if _wedge_t < (WEDGE_FOR if _wedge_tries == 0 else WEDGE_RETRY):
		return
	_wedge_t = 0.0
	_wedge_pos = body.global_position
	_wedge_tries += 1
	if trench_route and _path_goal != Vector3.INF and game.trench.runs != null:













		var again: = _trench_wedge_goal.distance_squared_to(_path_goal) < 0.25\
		and state in [State.ADVANCE, State.MOVE_TO_COVER, State.REPOSITION, State.MANOEUVRE]
		_trench_wedge_goal = _path_goal
		if again:
			if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.trench_wedge_gave_up"):
				trench_wedge_gave_up += 1
			_mass_path_failed()
			return
		var runs: TrenchRuns = game.trench.runs
		var here: = Vector2(body.global_position.x, body.global_position.z)
		var node: = runs._gnearest(here, 3.0, true)
		if node >= 0:
			var q: = runs._gp[node]
			var centre: = Vector3(q.x, - TrenchRuns.DEPTH, q.y)
			var tail: = runs.route(centre, _path_goal, body.team)
			if not tail.is_empty():
				tail.insert(0, centre)


				body.follow(tail, body.move_speed if trench_gears_on and _gear == Gear.RUN else Soldier.WALK_SPEED)
				return





	if _wedge_tries == 1 and _path_goal != Vector3.INF:




		var goal: = _path_goal
		if look_ahead_on and body.path_index < body.path.size()\
		and body.route_goal.distance_squared_to(_path_goal) > 0.01:
			goal = body.path[body.path.size() - 1]
		_path_fail_streak = maxi(_path_fail_streak, PATH_FAIL_EXACT_AT)
		_force_repath = true
		_path_to(goal, _path_pending_speed if _path_pending_speed > 0.0\
		else body.move_speed)
		return
	if _wedge_tries == 2:

		_mass_path_failed()
		return
	_wedge_tries = 0
	_unstick_body()














const FOB_WEDGE_PAD: = 6.0
var _fob_near: = false
var _fob_near_t: = 0.0

static var fob_zone_calls: = 0
static var fob_zone_us: = 0


func _fob_wedge_zone() -> bool:
	if body == null or game == null or not body.is_moving() or not Fob.fix_on()\
	or in_trench():
		return false
	_fob_near_t -= think_dt
	if _fob_near_t > 0.0:
		return _fob_near
	_fob_near_t = 0.5
	var t0: = Time.get_ticks_usec()
	_fob_near = false
	var net = game.get("supply")
	if net != null:
		var p: = body.global_position
		for f in net.fobs:
			if is_instance_valid(f) and f.built and f.in_zone(p, FOB_WEDGE_PAD):
				_fob_near = true
				break
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.fob_zone_calls"):
		fob_zone_calls += 1
	if not TickCrew.phase or TickCrew.tally(&"SoldierBrain.fob_zone_us", Time.get_ticks_usec() - t0):
		fob_zone_us += Time.get_ticks_usec() - t0
	return _fob_near










func _unstick_body() -> void :
	if map == null or body == null:
		return
	var free: Vector3
	if TrenchRuns.stable_on and in_trench() and game.trench.runs != null:
		var runs: TrenchRuns = game.trench.runs
		var n: = runs._gnearest(Vector2(body.global_position.x, body.global_position.z), 2.5, true)
		if n < 0:
			return
		free = Vector3(runs._gp[n].x, body.global_position.y, runs._gp[n].y)
	else:
		var cell: = map.nearest_free(body.global_position)
		free = map.fine_to_world(cell.x, cell.y)
		free.y = body.global_position.y



		if game != null and game.trench != null and game.trench.has_method(&"net_off_band"):
			var out: Vector3 = game.trench.net_off_band(body.global_position)
			if out != body.global_position:
				free = out
	if free.distance_to(body.global_position) > 2.5:
		return
	body.halt()
	body.global_position = free
	body.velocity = Vector3.ZERO





	body._planar_velocity = Vector3.ZERO
	_wedge_pos = free


func _made_progress() -> bool:


	if body.trench_pass != null:
		return true


	if body.cover_body != null and body.cover_body.walking():
		return true





	if body.stairs != null and StairWalk.on:
		_dest_dist = 1000000000.0
		return true



	if cp != null and (cp.upper or _routed_to(cp)\
	or (TrenchRuns.stable_on and in_trench())):
		var left: int = body.path.size() - body.path_index
		if left != _route_left:
			_route_left = left
			_dest_dist = 1000000000.0
			return true
		if body.path_index < body.path.size():
			var leg: = body.global_position.distance_to(body.path[body.path_index])
			if leg < _dest_dist - 0.25:
				_dest_dist = leg
				return true
		return false

	var gap: = body.global_position.distance_to(cp.position)
	if gap < _dest_dist - 0.25:
		_dest_dist = gap
		return true
	return false








func _routed_to(p: CoverPoint) -> bool:
	if game == null or game.trench == null or not game.trench.has_channels():
		return false
	return _is_dug(p) != (body.global_position.y < -0.5)


func _storey_of(p: Vector3):
	if p.y <= UPSTAIRS_Y or game == null or game.arena == null:
		return null
	var b = _storey_building_at(p)



	if b == null or not b.has_upper or b.get("block") != null:
		return null




	return b if p.y > b.upper_y - 0.9 else null




func _on_stairs() -> bool:
	var y: = body.global_position.y
	if y < 0.6 or game == null or game.arena == null:
		return false
	var b = _storey_building_at(body.global_position)


	var g0: float = b.centre.y if b is BuildingGen.Building and not RoofWalk.off else 0.0
	return b != null and b.has_upper and b.get("block") == null and y <= b.upper_y - 0.9 and y >= g0 + 0.6






func _storey_building_at(p: Vector3):
	var b = game.storey_at(p) if game.has_method("storey_at") else game.arena.building_at(p)

	if b == null and RoofBridge.on:
		b = RoofBridge.building_at(p)
	return b
















func _path_to(dest: Vector3, speed: float) -> void :
	if Royale.line_r >= 0.0 and not _obeying():
		dest = Royale.held_in(dest, body.team, game)
	if route_why_on:
		var st: = get_stack()
		var who: = []
		for i in range(1, mini(st.size(), 4)):
			who.append(str(st[i].function))
		route_ask = "<".join(who)
		route_ask_to = dest


	if map == null:
		var direct: = PackedVector3Array()
		direct.append(dest)
		body.follow(direct, speed)
		_path_goal = dest
		_path_issued_at = _now()
		return
	if _force_repath:
		_force_repath = false
		_urgent_path = true
	elif _large_battle_ai() and body != null and body.is_moving()\
	and _path_goal != Vector3.INF\
	and _path_goal.distance_squared_to(dest) <= MASS_PATH_SAME_GOAL_SQ\
	and _now() - _path_issued_at < MASS_PATH_REUSE_SEC:
		return


	if MindDials.on and not MindDials.route_due():
		return
	_path_pending_dest = dest
	_path_pending_speed = speed
	if ProneTactics.log_on and body != null and body.is_prone() and speed > Soldier.CRAWL_ORDER:
		var st: = get_stack()
		var who: = []
		for i in range(1, mini(st.size(), 5)):
			who.append("%s:%d" % [str(st[i].function), int(st[i].line)])
		print("[pronelog] %s PATH at %.1f m/s asked by %s" % [body.name, speed, " < ".join(who)])
	var urgent: = _urgent_path
	_urgent_path = false


	if not urgent and game != null and game.has_method("schedule_ai_path")\
	and game.schedule_ai_path(self):
		return


	if TickCrew.phase:
		TickCrew.note(run_scheduled_path)
		return
	run_scheduled_path()







func errand_path(dest: Vector3, speed: float) -> void :
	if body == null or body.dead or body.downed:
		return
	_path_pending_dest = Vector3.INF
	_path_goal = dest
	_path_issued_at = _now()
	_urgent_path = true
	var serial_a: int = body.route_serial
	_path_to_inner(dest, speed)
	_net_lead(serial_a)


	body.route_goal = dest










func route_blocked() -> void :
	if body == null or body.dead or body.downed or suspended\
	or _path_goal == Vector3.INF or not body.is_moving():
		return
	_force_repath = true
	_path_to(_path_goal, body.move_speed)




const SLOW_PATH_MS: = 15.0



var _path_us: = PackedInt32Array([0, 0, 0, 0])



func _rungs() -> PackedInt32Array:
	if map == null:
		return PackedInt32Array()
	return PackedInt32Array([map.path_window, map.path_partial, map.path_long, 
		map.path_coarse, map.path_coarse_rejects, map.path_leg_fix, map.path_fine])


func run_scheduled_path() -> void :
	if _path_pending_dest == Vector3.INF:
		return
	var dest: = _path_pending_dest
	var speed: = _path_pending_speed
	_path_pending_dest = Vector3.INF
	if body == null or body.dead or body.downed or suspended or body.blast_helpless():
		return
	var profiled: = game != null and game.has_method("_prof_begin")\
	and game.has_method("_prof_end")
	var _pt: int = game._prof_begin() if profiled else 0
	_path_goal = dest
	_path_issued_at = _now()


	if map != null:
		map.want_exact = _path_fail_streak >= PATH_FAIL_EXACT_AT
	var logging: bool = profiled and bool(game.get("_log"))
	var rungs0: = _rungs() if logging else PackedInt32Array()
	var serial_b: int = body.route_serial
	_path_to_inner(dest, speed)
	_net_lead(serial_b)
	if MindDials.on:
		MindDials.runs[MindDials.Part.ROUTE] += 1
	var ok: = map != null and map.last_path_ok




	if ok or map == null:
		body.route_goal = dest
	var deferred: = map != null and map.last_path_deferred
	if deferred and not ok:
		route_deferred_t = _now()
	if map != null:
		map.want_exact = false
		if map.last_path_ok:
			_path_fail_streak = 0
			_wedge_t = 0.0
			_wedge_pos = body.global_position
	if profiled:
		game._prof_end(&"path", _pt)




		if _pt > 0 and game.get("_log"):
			var ms: = float(Time.get_ticks_usec() - _pt) * 0.001
			if ms > SLOW_PATH_MS:
				var op: String = body.drone_op.status()\
				if body.drone_op != null and is_instance_valid(body.drone_op) else "-"
				print("[slowpath] %.1f ms team %d %s state %d op %s: %s -> %s (%.0f m) %s, goal solid %s"
					%[ms, body.team, SoldierClass.Kind.keys()[body.cls.kind], state, op, 
						body.global_position.snapped(Vector3.ONE * 0.1), 
						dest.snapped(Vector3.ONE * 0.1), body.global_position.distance_to(dest), 
						"ok" if ok else ("deferred" if deferred else "FAILED"), 
						map.is_solid_world(dest) if map != null else false])
				var r1: = _rungs()
				var d: Array = []
				for i in r1.size():
					d.append(r1[i] - (rungs0[i] if i < rungs0.size() else 0))
				var win: = ""
				if map != null and map.big:
					win = " | win upd %.1f load %.1f wgt %.1f search %.1f" % [
						map.win_us[0] * 0.001, map.win_us[1] * 0.001, 
						map.win_us[2] * 0.001, map.win_us[3] * 0.001]
				print("[slowpath]   runs %.1f gate %.1f weights %.1f grid %.1f ms; window+%d partial+%d long+%d coarse+%d coarse_rej+%d legfix+%d fine+%d%s"
					%([_path_us[0] * 0.001, _path_us[1] * 0.001, _path_us[2] * 0.001, 
						_path_us[3] * 0.001] + d + [win]))











func _gated_path(runs: TrenchRuns, from: Vector3, dest: Vector3) -> Dictionary:
	if TrenchRuns.no_gate:
		return {}
	var fa: = Vector2(from.x, from.z)
	var fb: = Vector2(dest.x, dest.z)
	var sa: = runs.system_at(fa)
	var sb: = runs.system_at(fb)
	if TrenchRuns.stable_on:
		if not runs.contains(from):
			sa = -1
		if not runs.contains(dest):
			sb = -1
		elif dest.y >= -0.5:
			dest.y = - TrenchNet.DEPTH
	if (sa < 0 and sb < 0) or (sa >= 0 and sa == sb):
		return {}
	var out: = PackedVector3Array()
	var cur: = from
	if sa >= 0:
		var g: Array = runs.gate(sa, fa, fb)
		if g.is_empty():
			return {}
		var inside: Vector3 = g[0]
		if inside.distance_to(from) > 2.0:
			var r1: = runs.route(from, inside, body.team)
			if r1.is_empty():
				return {}
			out.append_array(r1)
		out.append(g[1])
		cur = g[1]
	var tail: = PackedVector3Array()
	var target: = dest
	if sb >= 0:
		var g2: Array = runs.gate(sb, fb, Vector2(cur.x, cur.z))
		if g2.is_empty():
			return {}
		target = g2[1]
		var inside2: Vector3 = g2[0]
		tail.append(inside2)
		if inside2.distance_to(dest) > 2.0:
			var r2: = runs.route(inside2, dest, body.team)
			if r2.is_empty():
				return {}
			tail.append_array(r2)
		else:
			tail.append(dest)
	map.apply_weights(body.team)
	var mid: = map.find_path(cur, target)
	if mid.is_empty() and map.last_path_deferred:
		return {deferred = true}


	if mid.is_empty() or map.last_path_partial:
		var over: = _crossing_route(cur, target)
		if not over.is_empty():
			out.append_array(over)
			if _cross_whole:
				out.append_array(tail)
			return {path = out}
	if mid.is_empty():
		return {}
	if map.last_path_partial:

		_keep_last_hop(mid, cur, target)
		out.append_array(mid)
		return {path = out} if not out.is_empty() else {}
	mid[mid.size() - 1] = target
	out.append_array(mid)
	out.append_array(tail)
	return {path = out}





const OVER_STUCK: = 2.2
const OVER_BAD: = 25.0
const OVER_MAX: = 45.0
var _over_to: = Vector3.INF
var _over_exit: = Vector3.INF
var _over_t: = 0.0
var _over_mark: = Vector3.INF
var _over_mark_t: = 0.0
var _over_bad: = {}




func over_block_on() -> bool:
	return _over_to != Vector3.INF and OutpostBlock.shut_to(game, body.team)



func _over_going(dest: Vector3) -> bool:
	if _over_to == Vector3.INF or _over_to.distance_to(dest) > 1.5:
		return false
	var now: = _now()
	var here: = body.global_position
	if now - _over_t > OVER_MAX or body.path.is_empty() or body.path_index >= body.path.size():
		_over_to = Vector3.INF
		return false
	if here.distance_to(_over_mark) > 0.45:
		_over_mark = here
		_over_mark_t = now
	elif now - _over_mark_t > OVER_STUCK:
		if _over_exit != Vector3.INF and here.y < -0.5:
			_over_bad[Vector2i(roundi(_over_exit.x), roundi(_over_exit.z))] = now + OVER_BAD
		_over_to = Vector3.INF
		return false
	return true





func _over_block(runs: TrenchRuns, from: Vector3, dest: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if not runs.contains(from) or not runs.contains(dest):
		OutpostBlock.over_why = "not contained: from %s dest %s" % [str(runs.contains(from)), str(runs.contains(dest))]
		return out
	var fa: = Vector2(from.x, from.z)
	var fb: = Vector2(dest.x, dest.z)
	var sys: = runs.system_at(fa)
	if sys < 0 or sys != runs.system_at(fb) or not runs.route(from, dest, body.team).is_empty():
		OutpostBlock.over_why = "sys %d/%d or the floor is open" % [sys, runs.system_at(fb)]
		return out
	var ends: Array = []
	var now_ob: = _now()
	var planks = RoadPlanks.of(game)
	for k0 in _over_bad.keys():
		if float(_over_bad[k0]) < now_ob:
			_over_bad.erase(k0)
	for w in 2:
		var p: = fa if w == 0 else fb
		var other: = fb if w == 0 else fa
		var p3: = from if w == 0 else dest
		p3.y = - TrenchNet.DEPTH
		var best: Array = []
		var best_c: = INF

		var outs: Array[Vector2] = [fb if w == 0 else fa]
		for k in 8:
			var dk: = Vector2.from_angle(TAU * float(k) / 8.0)
			outs.append(p + dk * 6.0)
			outs.append(p + dk * 12.0)
		if w == 1:
			outs.append(Vector2(ends[0][1].x, ends[0][1].z))
		for o2: Vector2 in outs:
			var g: Array = runs.gate(sys, p, o2)
			if g.is_empty():
				continue
			var lip: Vector3 = g[1]
			if map == null or not map.covers(lip) or map.is_solid_world(lip):
				continue
			if w == 0 and _over_bad.has(Vector2i(roundi(lip.x), roundi(lip.z))):
				continue
			var in3: Vector3 = g[0]

			if planks != null and (planks.over(Vector2(lip.x, lip.z), 1.6) or planks.over(Vector2(in3.x, in3.z), 1.6)):
				continue
			var leg: = PackedVector3Array()
			if in3.distance_to(p3) > 1.2:
				leg = runs.route(p3, in3, body.team) if w == 0 else runs.route(in3, p3, body.team)
				if leg.is_empty():
					continue
			var c: = Vector2(lip.x, lip.z).distance_to(other) + 1.3 * Vector2(in3.x, in3.z).distance_to(p)
			if c < best_c:
				best_c = c
				best = [in3, lip, leg]
		if best.is_empty():
			OutpostBlock.over_why = "no gate at end %d" % w
			return out
		ends.append(best)
	map.apply_weights(body.team)
	var mid: = map.find_path(ends[0][1], ends[1][1])
	if mid.is_empty():
		OutpostBlock.over_why = "no way over the ground (deferred %s failed %s)" % [str(map.last_path_deferred), str(map.last_path_failed)]
		return out
	_over_to = dest
	_over_exit = ends[0][1]
	_over_t = now_ob
	_over_mark = body.global_position
	_over_mark_t = now_ob
	out.append_array(ends[0][2])
	out.append(ends[0][1])
	out.append_array(mid)
	out.append(ends[1][0])
	var tail: PackedVector3Array = ends[1][2]
	OutpostBlock.over_why = "a way, %d points" % out.size()
	if tail.is_empty():
		out.append(dest)
	else:
		out.append_array(tail)
	return out








func _straight_ok(a: Vector3, b: Vector3) -> bool:
	if map == null:
		return true
	if Vector2(b.x - a.x, b.z - a.z).length() < 1.0:
		return true
	if not map.covers(a) or not map.covers(b):
		return true
	if map.walk_clear(a, b):
		return true
	if _leg_ray(a, b, false):
		return false





	if knee_ray_on and game != null and game.arena != null and game.arena.building_at(b, 0.3) != null\
	and _leg_ray(a, b, false, KNEE_RAY_H):
		return false
	return true


const POCKET_AGAIN_S: = 3.0
var _pocket_again: = 0.0



func _led_out(from: Vector3, dest: Vector3, speed: float) -> bool:
	if not SpotFree.pocket_on or Vector2(dest.x - from.x, dest.z - from.z).length() <= SpotFree.POCKET_GAIN * 2.0:
		return false

	if _now() < _pocket_again:
		return false
	var led: = SpotFree.lead_out(self, from, dest)
	if led.is_empty():
		_pocket_again = _now() + POCKET_AGAIN_S
		return false
	map.last_path_ok = true
	map.last_path_partial = false
	map.last_path_failed = false
	body.follow(led, speed)
	return true


func _path_to_inner(dest: Vector3, speed: float) -> void :









	if _on_stairs() and body.path_index < body.path.size()\
	and not StairWalk.on_house_flight(body)\
	and not (StairWalk.house_rescue_on and body.stairs != null and body.stairs.house and _obeying()):
		return






	if not StairWalk.on:
		if body.stairs != null and body.path_index < body.path.size():
			return
	elif body.stairs == null:
		StairWalk.off_flight(body, dest, false)
	elif _obeying():
		StairWalk.turn_for(body, dest)
	_path_us.fill(0)
	_urgent_path = false
	var route_from: = body._trench_to if TrenchRuns.stable_on and body.traversing_trench() else body.global_position
	if StairWalk.on and body.stairs != null:
		route_from = StairWalk.landing_of(body)




	_lead_out = Vector3.INF
	if game != null and game.trench != null and game.trench.has_method(&"net_off_band"):
		var shifted: Vector3 = game.trench.net_off_band(route_from)
		if shifted != route_from:
			_lead_out = shifted
		route_from = shifted
		dest = game.trench.net_off_band(dest)


	if HouseFobRoute.splice(self, route_from, dest, speed):
		return

	if ParlRoute.splice(self, route_from, dest, speed):
		return


	if BlockRoute.splice(self, route_from, dest, speed):
		return
	var from_b = _storey_of(route_from)
	var to_b = _storey_of(dest)

	if from_b != null and from_b == to_b:



		body.follow(RoofWalk.across(from_b, route_from, dest), speed)
		return


	if from_b != null and to_b != null:
		var over: PackedVector3Array = RoofBridge.hop(from_b, to_b, route_from)
		if not over.is_empty():
			over.append_array(RoofWalk.across(to_b, over[over.size() - 1], dest))
			body.follow(over, speed)
			return

	var out: = PackedVector3Array()
	var ground_from: = route_from
	var ground_to: = dest
	if from_b != null:

		out.append_array(RoofWalk.to_head(from_b, route_from))
		out.append(from_b.stair_foot)
		ground_from = from_b.stair_foot
	if to_b != null:
		ground_to = to_b.stair_foot

	if from_b != null or to_b != null:
		var tw0: = Time.get_ticks_usec()
		map.apply_weights(body.team)
		var tf0: = Time.get_ticks_usec()
		var mid: = map.find_path(ground_from, ground_to)
		_path_us[2] = tf0 - tw0
		_path_us[3] = Time.get_ticks_usec() - tf0
		if mid.is_empty():
			if _large_battle_ai():











				if map.last_path_deferred:
					_path_fail_streak += 1
					return
				_mass_path_failed()
				return

			if not _straight_ok(ground_from, ground_to):
				_path_fail_streak += 1
				if out.is_empty():
					return
				body.follow(out, speed)
				return
			out.append(ground_to)
		elif map.last_path_partial:



			_keep_last_hop(mid, ground_from, ground_to)
			for v in mid:
				out.append(v)
			if out.is_empty():
				_path_fail_streak += 1
				return
			body.follow(out, speed)
			return
		else:
			mid[mid.size() - 1] = ground_to
			for v in mid:
				out.append(v)
		if to_b != null:
			out.append(to_b.stair_head)
			out.append_array(RoofWalk.from_head(to_b, dest))
		body.follow(out, speed)
		return






	var tn = game.get("tunnels") if game != null else null
	if tn != null and (tn.below(route_from) or tn.below(dest)):
		var tp: = _tunnel_route(tn, route_from, dest)
		if tp.is_empty():


			_path_fail_streak += 1
			return
		map.last_path_ok = true
		body.follow(tp, speed)







		if not old_tunnel_paths and order_direct and has_order() and tn.below(dest)\
		and order_at.distance_squared_to(dest) < 0.01 and not tn.tmap.floor_clear(dest, 0.0):
			var end: Vector3 = tp[tp.size() - 1]
			if end.y < TunnelNet.BELOW_Y:
				order_at = Vector3(end.x, TunnelNet.FLOOR, end.z)
				objective = order_at
		return




	if game != null and game.trench != null and game.trench.runs != null:
		var tr0: = Time.get_ticks_usec()
		var tp: PackedVector3Array = game.trench.runs.route(route_from, dest, body.team)
		_path_us[0] = Time.get_ticks_usec() - tr0
		if not tp.is_empty():
			map.last_path_ok = true
			body.follow(tp, speed)
			return
		if TrenchRuns.polish_on and not TrenchRuns.no_route and in_trench()\
		and dest.y < -0.5:
			var runs: TrenchRuns = game.trench.runs
			var sys: = runs.system_at(Vector2(body.global_position.x, body.global_position.z))
			if sys >= 0 and sys == runs.system_at(Vector2(dest.x, dest.z)):


				if OutpostBlock.shut_to(game, body.team):
					if _over_going(dest):
						map.last_path_ok = true
						return
					var over_top: = _over_block(game.trench.runs, route_from, dest)
					if not over_top.is_empty():
						map.last_path_ok = true
						body.follow(over_top, speed)
						return


				map.last_path_ok = false
				_path_fail_streak += 1
				return



		var tg0: = Time.get_ticks_usec()
		var gated: = _gated_path(game.trench.runs, route_from, dest)
		_path_us[1] = Time.get_ticks_usec() - tg0
		if gated.get("deferred", false):
			_path_fail_streak += 1
			return
		var gp: PackedVector3Array = gated.get("path", PackedVector3Array())
		if not gp.is_empty():
			map.last_path_ok = true
			body.follow(gp, speed)
			return
	var tw1: = Time.get_ticks_usec()
	map.apply_weights(body.team)
	var tf1: = Time.get_ticks_usec()


	if SpotFree.pocket_on and SpotFree.under_deck(game, route_from):
		if _led_out(route_from, dest, speed):
			return



		if Vector2(dest.x - route_from.x, dest.z - route_from.z).length() > SpotFree.POCKET_GAIN * 2.0:
			_path_fail_streak += 1
			return
	var p: = map.find_path(route_from, dest)
	_path_us[2] = tf1 - tw1
	_path_us[3] = Time.get_ticks_usec() - tf1
	if p.is_empty():
		if _large_battle_ai():






			if map.last_path_deferred:


				_path_fail_streak += 1
				return
			_mass_path_failed()
			return


		var over: = _crossing_route(route_from, dest)
		if not over.is_empty():
			map.last_path_ok = true
			body.follow(over, speed)
			return
		if _cross_shut:
			_path_fail_streak += 1
			return



		if not _straight_ok(route_from, dest):
			_path_fail_streak += 1
			return
		var direct: = PackedVector3Array()
		direct.append(dest)
		body.follow(direct, speed)
	elif map.last_path_partial:



		var over: = _crossing_route(route_from, dest)
		if not over.is_empty():
			map.last_path_ok = true
			body.follow(over, speed)
			return





		if _cross_shut:
			map.last_path_ok = false
			_path_fail_streak += 1
			return









		_keep_last_hop(p, route_from, dest)
		if p.is_empty():
			_path_fail_streak += 1
			return

		p = DOOR_LINE.thread(self, p, route_from)
		body.follow(p, speed)
	else:

























		if _hop_open(p, route_from, dest):
			p[p.size() - 1] = dest
		else:
			var c: = map.nearest_free(dest)
			var w: = map.fine_to_world(c.x, c.y)
			p[p.size() - 1] = Vector3(w.x, p[p.size() - 1].y, w.z)

		p = DOOR_LINE.thread(self, p, route_from)
		body.follow(p, speed)






static var tunnel_refusals: = {"no_cell": 0, "no_hatch": 0, "deferred": 0, "no_cell_up": 0, 
	"no_hatch_up": 0, "deferred_up": 0}


func _tunnel_route(tn, from: Vector3, dest: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var from_b: bool = tn.below(from)
	var to_b: bool = tn.below(dest)


	var stop_team: int = body.team if _section_nades_below() else -1
	if from_b and to_b:
		var direct: PackedVector3Array = tn.tmap.find_path_team(from, dest, stop_team)
		if not direct.is_empty() or old_tunnel_paths or bool(tn.tmap.last_trap_stop):
			return direct





		return _tunnel_over(tn, from, dest, stop_team)
	var surface: TacticalMap = game.map
	if to_b:
		var cell: Vector2i = tn.cell_near(dest) if old_tunnel_paths else tn.tmap.cell_for(dest)
		if cell == NO_CELL:
			tunnel_refusals.no_cell += 1
			return out
		var e = tn.entrance_for(cell, from)
		if e == null:
			tunnel_refusals.no_hatch += 1
			return out
		var head: Vector3 = e.surface_point()
		var tw: = Time.get_ticks_usec()
		surface.apply_weights(body.team)
		var tf: = Time.get_ticks_usec()
		var up: PackedVector3Array = surface.find_path(from, head)
		_path_us[2] = tf - tw
		_path_us[3] = Time.get_ticks_usec() - tf
		if up.is_empty():








			if _large_battle_ai() and surface.last_path_deferred\
			and not _splice_leg_clear(surface, from, head):
				tunnel_refusals.deferred += 1
				return out
			out.append(head)
		elif surface.last_path_partial:


			_keep_last_hop(up, from, head)
			out.append_array(up)
			return out
		else:
			up[up.size() - 1] = head
			out.append_array(up)


		out.append(e.ladder_foot())
		var down: PackedVector3Array = tn.tmap.find_path_team(e.floor_point(), dest, stop_team)
		if down.is_empty():


			if not bool(tn.tmap.last_trap_stop):
				out.append(dest if old_tunnel_paths else tn.tmap.floor_near(dest, cell))
		else:
			out.append_array(down)
		return out


	var here: Vector2i = tn.cell_near(from)
	if here == NO_CELL:
		tunnel_refusals.no_cell_up += 1


		if tunnel_refusals.no_cell_up <= 8 or tunnel_refusals.no_cell_up % 1000 == 0:
			print("[tunnel] no_cell_up #%d: %s at %v below=%s ladder=%d state=%s lent=%s dest=%v" % [
				tunnel_refusals.no_cell_up, body.name, from.round(), str(body.below), body.ladder, 
				state_name(), str(suspended), dest.round()])
		return out
	var e2 = tn.entrance_for(here, dest)
	if e2 == null:
		tunnel_refusals.no_hatch_up += 1
		return out
	var along: PackedVector3Array = tn.tmap.find_path_team(from, e2.floor_point(), stop_team)
	if along.is_empty():
		if bool(tn.tmap.last_trap_stop):
			return PackedVector3Array()
		out.append(e2.floor_point())
	else:
		out.append_array(along)
	var head2: Vector3 = e2.surface_point()
	out.append(head2)
	var tw2: = Time.get_ticks_usec()
	surface.apply_weights(body.team)
	var tf2: = Time.get_ticks_usec()
	var on: PackedVector3Array = surface.find_path(head2, dest)
	_path_us[2] = tf2 - tw2
	_path_us[3] = Time.get_ticks_usec() - tf2
	if on.is_empty():
		if _large_battle_ai() and surface.last_path_deferred\
		and not _splice_leg_clear(surface, head2, dest):
			tunnel_refusals.deferred_up += 1
			return PackedVector3Array()
		out.append(dest)
	elif surface.last_path_partial:
		_keep_last_hop(on, head2, dest)
		out.append_array(on)
	else:
		on[on.size() - 1] = dest
		out.append_array(on)
	return out













static var tunnel_overs: = 0


func _tunnel_over(tn, from: Vector3, dest: Vector3, stop_team: int) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var here: Vector2i = tn.cell_near(from)
	var there: Vector2i = tn.tmap.cell_for(dest)
	if here == NO_CELL or there == NO_CELL:
		tunnel_refusals.no_cell += 1
		return out
	var down = tn.entrance_for(there, Vector3(from.x, 0.0, from.z))
	if down == null:
		tunnel_refusals.no_hatch += 1
		return out
	var up = tn.entrance_for(here, down.surface_point())
	if up == null or up == down:
		tunnel_refusals.no_hatch_up += 1
		return out
	var along: PackedVector3Array = tn.tmap.find_path_team(from, up.floor_point(), stop_team)
	if along.is_empty():
		if bool(tn.tmap.last_trap_stop):
			return out
		out.append(up.floor_point())
	else:
		out.append_array(along)
	var head_up: Vector3 = up.surface_point()
	var head_down: Vector3 = down.surface_point()
	out.append(head_up)
	var surface: TacticalMap = game.map
	surface.apply_weights(body.team)
	var over: PackedVector3Array = surface.find_path(head_up, head_down)
	if over.is_empty():
		if _large_battle_ai() and surface.last_path_deferred\
		and not _splice_leg_clear(surface, head_up, head_down):
			tunnel_refusals.deferred_up += 1
			return PackedVector3Array()
		out.append(head_down)
	elif surface.last_path_partial:

		_keep_last_hop(over, head_up, head_down)
		out.append_array(over)
		tunnel_overs += 1
		return out
	else:
		over[over.size() - 1] = head_down
		out.append_array(over)
	out.append(down.ladder_foot())
	var last: PackedVector3Array = tn.tmap.find_path_team(down.floor_point(), dest, stop_team)
	if last.is_empty():
		if not bool(tn.tmap.last_trap_stop):
			out.append(tn.tmap.floor_near(dest, there))
	else:
		out.append_array(last)
	tunnel_overs += 1
	return out




func _section_nades_below() -> bool:
	if not Soldier.hatch_nade_on:
		return false
	if body.below and body.grenades > 0:
		return true
	if squad == null:
		return false
	for m in squad.alive():
		if m.body.below and m.body.grenades > 0:
			return true
	return false





const SPLICE_STRAIGHT: = 45.0


func _splice_leg_clear(surface: TacticalMap, a: Vector3, b: Vector3) -> bool:
	if Vector2(a.x - b.x, a.z - b.z).length() > SPLICE_STRAIGHT:
		return false
	return surface.walk_clear(a, b)











































func _path_answered_no() -> bool:
	if _path_pending_dest != Vector3.INF:
		return false
	if map != null and map.last_path_deferred:
		return false
	return true


func _mass_path_failed() -> void :


	if body.crew_mind and TickCrew.phase:
		TickCrew.note(_mass_path_failed)
		return
	_path_fail_streak += 1
	if state not in [State.ADVANCE, State.MOVE_TO_COVER, 
			State.REPOSITION, State.MANOEUVRE]:
		if not body.is_moving():
			body.halt()
		return









	if cp != null:
		_refuse_spot(cp.position)
		cp.reserved_by = null
		cp.last_released_at = _now() + 5.0
		cp = null
	elif _path_goal != Vector3.INF:
		_refuse_spot(_path_goal)



	body.halt()
	_cover_cd = 0.0
	squad.release_move(self)
	_goto(State.ADVANCE)



	_advance_hold = randf_range(0.1, 0.3)


func _clear(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> bool:
	var t0: int = game._prof_begin()
	_clear_query.from = a
	_clear_query.to = b
	_clear_query.collision_mask = Soldier.LAYER_WORLD
	_clear_query.collide_with_areas = false
	_clear_query.collide_with_bodies = true
	var open: = space.intersect_ray(_clear_query).is_empty()
	game._prof_end(&"rays", t0)
	return open


func _flat_dir(from: Vector3, to: Vector3) -> Vector3:
	var d: = to - from
	d.y = 0.0
	if d.length_squared() < 0.0001:
		return Vector3.FORWARD
	return d.normalized()


func _now() -> float:
	return float(SimClock.ms()) * 0.001


func on_hurt(from: Soldier) -> void :
	if net_stub:
		return
	if prone_ai != null:
		prone_ai.on_hurt()
	_last_hurt_at = _now()
	_hurt_from = from.global_position
	_cover_cd = 0.0

	var c: Contact = contacts.get(from.get_instance_id())
	if c == null:
		c = Contact.new()
		c.enemy = from
		c.first_seen = _now() - reaction
		contacts[from.get_instance_id()] = c
	if not c.visible:
		c.last_pos = from.global_position
		c.last_seen = _now()
	c.actionable = true


	if not body.surrendered and is_instance_valid(squad):
		squad.report_contact(from, from.global_position, _now(), self)












func hear(from: Soldier, at: Vector3, loud: float, d: = -1.0) -> void :
	if body.dead or body.downed:
		return






	if body.surrendered or not is_instance_valid(squad):
		return




	if _wall and below != (from.below if from != null else at.y < TunnelNet.BELOW_Y):
		return
	if d < 0.0:
		d = body.global_position.distance_to(at)
	var reach: = HEAR_RANGE * loud
	if d > reach:
		return





	var hostile: = from == null or from.team != body.team







	var src: = at
	var src_d: = d
	if BodyTempo.goals_on and from != null and is_instance_valid(from)\
	and at.distance_to(from.global_position) > STRIKE_NOT_SHOOTER:
		src = from.global_position
		src_d = body.global_position.distance_to(src)
	var dir: = _flat_dir(body.global_position, src)





	if hostile and (d < HEAR_STARTLE or loud >= 1.0) and not (BodyTempo.goals_on
			and _now() - _heard_at < HEARD_HOLD and _heard_dir.length_squared() > 0.01
			and absf(_heard_dir.signed_angle_to(dir, Vector3.UP)) > HEARD_SAME):
		_heard_dir = dir
		_heard_at = _now()





		if not has_target():
			squad.tell(self, SoldierPose.Sign.LISTEN)






	if from == null or from.team == body.team or from.dead:
		return

	var now: = _now()
	var c: Contact = contacts.get(from.get_instance_id())
	if c == null:
		c = Contact.new()
		c.enemy = from
		c.first_seen = now
		contacts[from.get_instance_id()] = c
	if c.visible:
		return


	var fuzz: = maxf(src_d * HEAR_FUZZ, HEAR_FUZZ_MIN)
	if now - c.last_seen > 1.0:
		var guess: = src + Vector3(randf_range( - fuzz, fuzz), 0.0, randf_range( - fuzz, fuzz))



		if BodyTempo.goals_on and c.last_seen > 0.0 and now - c.last_seen < HEARD_KEEP\
		and c.last_pos.distance_to(guess) < fuzz * 2.5:
			guess = c.last_pos.lerp(guess, HEARD_FIRM)
		c.last_pos = guess



		c.last_seen = now - 0.5
		c.from_radio = false
	if now - c.first_seen >= reaction:
		c.actionable = true
		squad.report_contact(from, c.last_pos, c.last_seen, self)










func _route_survivable(dest: Vector3) -> bool:
	if map == null:
		return true
	if squad.order_of(self) == Squad.Order.MANOEUVRE:
		return true
	var risk: = map.route_risk(body.team, body.global_position, dest)


	var limit: = ROUTE_LETHAL * (0.72 + aggression * 0.55) + body.suppression * 0.8
	return risk <= limit




func on_near_miss(from: Soldier) -> void :
	if net_stub or (_wall and from.below != below):
		return
	if prone_ai != null:
		prone_ai.on_near_miss()
	var now: = _now()
	var c: Contact = contacts.get(from.get_instance_id())
	if c == null:
		c = Contact.new()
		c.enemy = from
		c.first_seen = now
		contacts[from.get_instance_id()] = c
	if not c.visible and now - c.last_seen > 0.8:
		c.last_pos = from.global_position\
		+ Vector3(randf_range( - EARS_GUESS, EARS_GUESS) * ears, 0.0, 
			randf_range( - EARS_GUESS, EARS_GUESS) * ears)
		c.last_seen = now - 0.4
	if now - c.first_seen >= reaction:
		c.actionable = true









func status_word() -> String:
	if body == null or body.dead or body.downed:
		return ""
	if body.in_melee:
		return "IN MELEE"
	if _now() - _no_route_at < 4.0:
		return "NO ROUTE"



	var word: = state_name()
	if word in ["TO CASUALTY", "DRAGGING", "REVIVING", "WITHDRAW", "FETCH AMMO", 
			"TO BASE", "ESCORTING"]:
		return word
	if state == State.IN_COVER and _pinned:
		return "PINNED"

	if state == State.PRONE and prone_ai != null and prone_ai.why != ProneTactics.Why.NONE:
		return ProneTactics.WHY[prone_ai.why]
	if body.dry():
		return "NO AMMO"

	if body.concealed:
		return "HIDDEN"
	return ""






func state_name() -> String:
	return ["ADVANCE", "TO COVER", "IN COVER", "PEEK", "REPOSITION", "LAST STAND", 
		"FLANKING", "TO CASUALTY", "DRAGGING", "REVIVING", "DOWN", "KIA", 
		"RESUPPLY", "DROP AMMO", "WITHDRAW", "FETCH AMMO", "SCAVENGE", 
		"IN THE OPEN", "DIGGING", "TO BASE", "ESCORTING", "TO HATCH", 
		"REPAIRING", "PRONE", "HAND UP", "ROPE", "WITH THE HULL"][state]
