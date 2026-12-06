class_name SoldierPose
extends SkeletonModifier3D














@export_range(0.0, 1.0) var crouch: = 0.0
@export_range(0.0, 1.0) var aim_blend: = 0.0
var aim_target: = Vector3.ZERO






@export_range(0.0, 1.0) var blind: = 0.0
var blind_started_msec: = 0
var blind_style: = -1.0

const DEFENCE_OVER: Animation = preload("res://Assets/animations/blindfire/defence_over.tres")
const DEFENCE_ALONG: Animation = preload("res://Assets/animations/blindfire/defence_along.tres")
var defence: = 0.0
var defence_along: = 0.0
var defence_preview_time: = -1.0
var blind_shot_msec: = -10000



const LIP_POSE: = preload("res://scripts/units/lip_pose.gd")
var lip_take_w: = 0.0
var lip_take_aim: = 0.0
var lip_ref: RefCounted = null
var lip_draw: = Vector3.ZERO
var lip_aim_local: = Vector3.ZERO



const CROUCH_POSE: = preload("res://scripts/units/crouch_pose.gd")
var crouch_w: = 0.0


var carry2_w: = 0.0
var carry2: RefCounted = null
const CARRY_BODY: = preload("res://scripts/units/carry_body.gd")


var plank_w: = 0.0
var plank_bend: = 0.0
var plank_map: = PackedInt32Array()
const PLANK_DUCK: = preload("res://scripts/world/plank_duck.gd")
var crouch_aim: = 0.0
var crouch_lh: = 1.0



var rl_body = null



const RIFLE_LOCO_POSE: = preload("res://scripts/units/rifle_loco_pose.gd")
var rl_w: = 0.0
var rl_aim: = 0.0
var rl_lh: = 1.0





const BLIND_POSE: = preload("res://scripts/units/blind_pose.gd")
var blind_take_w: = 0.0
var blind_take_up: = 0.0
var blind_ref: RefCounted = null
var blind_lift: = Vector3.ZERO
var blind_lift_frame: = -1000


var _blind_shots: = PackedInt64Array([-10000, -10000, -10000, -10000])




















static var ledge_on: = not (UserArgs.args.has("--oldblindledge") or UserArgs.args.has("--oldtrenchhands"))

const LEDGE_REST: = 0.05
const LEDGE_OVER: = 0.07

const LEDGE_PITCH: = deg_to_rad(4.0)


const LEDGE_TURN_MAX: = deg_to_rad(38.0)

const LEDGE_SWEEP: = 0.3


const LEDGE_CLIMB: = deg_to_rad(0.7)
const LEDGE_DRIFT: = deg_to_rad(0.6)
const LEDGE_CLIMB_ROUNDS: = 12
const LEDGE_WILD: = Vector2(0.55, 1.45)

const LEDGE_RATTLE: = deg_to_rad(1.6)

const LEDGE_SETTLE: = 0.42

const LEDGE_KICK: = 0.55


const LEDGE_HIP_GAIN: = 1.15
const LEDGE_HIP_MAX: = 0.32

const LEDGE_HIP_EASE: = 2.5
var _ledge_in: = 0.0
var _ledge_in_t: = 0.0

const LEDGE_BURST_GAP_MS: = 400
var _ledge_burst_n: = 0
var _ledge_burst_i: = 0
var _ledge_blind_from: = -1


func record_blind_shot(at_msec: int) -> void :


	if _ledge_blind_from != blind_started_msec:
		_ledge_blind_from = blind_started_msec
		_ledge_burst_i = 0
		_ledge_burst_n = 0
	if at_msec - blind_shot_msec > LEDGE_BURST_GAP_MS:
		if _ledge_burst_n > 0:
			_ledge_burst_i += 1
		_ledge_burst_n = 0
	_ledge_burst_n += 1
	blind_shot_msec = at_msec
	for i in range(3, 0, -1):
		_blind_shots[i] = _blind_shots[i - 1]
	_blind_shots[0] = at_msec





func ledge_wander(now_msec: int) -> Vector3:
	var style: = blind_style if blind_style >= 0.0 else 0.5
	var t: = (now_msec - blind_started_msec) * 0.001
	var yaw: = BlindFireAnim.sweep(t, blind_style) * LEDGE_SWEEP
	var since: = (now_msec - blind_shot_msec) * 0.001
	if since < 0.0 or since > LEDGE_SETTLE or _ledge_burst_n <= 0:
		return Vector3(yaw, 0.0, 0.0)
	var held: = 1.0 - since / LEDGE_SETTLE
	held = held * held * (3.0 - 2.0 * held)
	var wild: = lerpf(LEDGE_WILD.x, LEDGE_WILD.y, style)
	var n: = float(mini(_ledge_burst_n, LEDGE_CLIMB_ROUNDS))
	var side: = 1.0 if (int(style * 7.0) + _ledge_burst_i) % 2 == 0 else -1.0


	var k: = float(_ledge_burst_n)
	var rattle: = Vector2(sin(k * 2.39 + style * 5.0), cos(k * 1.71 + style * 3.0))\
	* LEDGE_RATTLE * wild
	return Vector3(yaw + (LEDGE_DRIFT * n * side * wild + rattle.x) * held, 
		(LEDGE_CLIMB * n * wild + absf(rattle.y)) * held, rattle.x * 0.8 * held)

func _blind_kick(track: int, now: int, age: float) -> Vector3:
	if not BlindFireAnim.body_recoil or blind_preview_kick >= 0.0:
		return BlindFireAnim.kick(track, age)
	var total: = Vector3.ZERO
	for stamp in _blind_shots:
		var elapsed: = (now - stamp) * 0.001
		if elapsed >= BlindFireAnim.RECOIL.length:
			break
		total += BlindFireAnim.kick(track, elapsed)
	return total


var blind_preview_time: = -1.0
var blind_preview_kick: = -1.0


























var recoil_gain: = 0.3
static var fire_recoil: = not UserArgs.args.has("--nofirerecoil")
var _shots: = PackedInt64Array([-10000, -10000, -10000, -10000])

var recoil_preview_age: = -1.0
var _recoil_weapon: = Vector3.ZERO
var _recoil_angles: = Vector3.ZERO


const RECOIL_MOUNT_HOLD: = 0.72
const RECOIL_LOW_HIPS: = 0.55
const RECOIL_HEAVY_WEAPON: = 0.45
const RECOIL_HIPS_FROM: = 0.45


func record_shot(at_msec: int) -> void :
	for i in range(3, 0, -1):
		_shots[i] = _shots[i - 1]
	_shots[0] = at_msec




func _fire_kick(track: int, now: int) -> Vector3:
	if recoil_preview_age >= 0.0:
		return BlindFireAnim.kick_fast(track, recoil_preview_age)
	var total: = Vector3.ZERO
	for stamp in _shots:
		var elapsed: = (now - stamp) * 0.001
		if elapsed >= BlindFireAnim.RECOIL.length:
			break
		if elapsed >= 0.0:
			total += BlindFireAnim.kick_fast(track, elapsed)
	return total




func recoil_live(now: int) -> bool:
	if recoil_preview_age >= 0.0:
		return recoil_preview_age < BlindFireAnim.RECOIL.length
	return (now - _shots[0]) * 0.001 < BlindFireAnim.RECOIL.length
var _blind_offset: = Vector3.ZERO
var _blind_angles: = Vector3.ZERO
var _blind_torso: = Vector3.ZERO
var _blind_hips: = Vector3.ZERO
var _blind_head: = Vector3.ZERO
var _blind_fingers: Array = []
var _blind_legs: = Vector3.ZERO
var _blind_foot_basis: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY]


const BLIND_TOE_CONTACT: = Vector3(0.0, -0.08, 0.13)












static var blind_hold_on: = not UserArgs.args.has("--noblindhold")
const BLIND_HOLD_UP: = 0.31
const BLIND_HOLD_FWD: = 0.38










const SIDE_BLIND_LEAN: = 0.3



const SIDE_HOLD_OUT: = 0.1
const SIDE_HOLD_UP: = 0.02
const SIDE_HOLD_FWD: = 0.12


const SIDE_BLADE: = deg_to_rad(14.0)

const SIDE_SWEEP: = 0.45





static var side_toe_on: = not UserArgs.args.has("--oldsidehold")
const SIDE_TOE_MAX: = deg_to_rad(40.0)
const SIDE_PITCH_MAX: = deg_to_rad(25.0)
const SIDE_TOE_NEAR: = 0.6
const SIDE_TILT: = 0.0
const SIDE_TAKE: = 0.12


const SIDE_HUNCH_OFF: = 0.6









func side_blind() -> float:
	if blind <= 0.002:
		return 0.0
	if ledge_on and parapet.x == INF and BlindFireAnim.enabled:
		return 1.0
	return smoothstep(SIDE_BLIND_LEAN * 0.33, SIDE_BLIND_LEAN, absf(lean))

const BLIND_HOLD_LEAN: = deg_to_rad(11.0)



const BLIND_POLE_R: = Vector3(-0.8, -0.3, 0.05)
const BLIND_POLE_L: = Vector3(0.8, -0.3, 0.05)






const BLIND_BLADE: = deg_to_rad(22.0)
const BLIND_SHRUG: = deg_to_rad(20.0)
const BLIND_PROTRACT: = deg_to_rad(22.0)
const BLIND_GRIP_BACK: = 0.07
var _blind_clav: Array[int] = []

func _sample_blind() -> void :
	var now: = _now_msec() if blind_preview_time < 0.0 else roundi(blind_preview_time * 1000.0)
	var t: = (now - blind_started_msec) * 0.001 if blind_preview_time < 0.0 else blind_preview_time
	var age: = (now - blind_shot_msec) * 0.001 if blind_preview_kick < 0.0 else blind_preview_kick
	var low: = smoothstep(0.12, 0.55, maxf(crouch, seated))
	t = BlindFireAnim.performance_time(t, blind_style)
	var recoil_gain: = lerpf(1.0, 0.86, low) * BlindFireAnim.recoil_gain(blind_style)
	_blind_offset = BlindFireAnim.channel(0, t, low) + _blind_kick(0, now, age) * recoil_gain
	_blind_angles = BlindFireAnim.channel(1, t, low) + _blind_kick(1, now, age) * recoil_gain
	_blind_torso = BlindFireAnim.channel(2, t, low) + _blind_kick(2, now, age) * recoil_gain
	if blind_hold_on:
		_blind_torso.x += BLIND_HOLD_LEAN * lerpf(1.0, 0.6, low)
	if blind_style >= 0.0:
		var sweep_scale: = lerpf(0.56, 1.0, blind_style)
		_blind_angles.y *= sweep_scale
		_blind_torso.y *= sweep_scale
	_blind_hips = BlindFireAnim.channel(3, t, low)
	if BlindFireAnim.body_recoil:
		_blind_hips += _blind_kick(3, now, age).rotated(Vector3.UP, _blind_angles.y) * recoil_gain * lerpf(1.0, 0.65, low)
	_blind_head = BlindFireAnim.channel(4, t, low) + _blind_kick(4, now, age) * recoil_gain
	_blind_legs = BlindFireAnim.channel(5, t, low) + _blind_kick(5, now, age) * recoil_gain if BlindFireAnim.body_recoil else Vector3.ZERO



	_blind_now = now
	_ledge_w = ledge_weight()
	if _ledge_w > 0.002:
		_ledge_kick_off = _blind_kick(0, now, age) * recoil_gain * LEDGE_KICK
		_ledge_kick_ang = _blind_kick(1, now, age) * recoil_gain * LEDGE_KICK
		_blind_torso.y *= lerpf(1.0, LEDGE_SWEEP, _ledge_w)


var _blind_now: = 0
var _ledge_w: = 0.0
var _ledge_kick_off: = Vector3.ZERO
var _ledge_kick_ang: = Vector3.ZERO




func ledge_weight() -> float:
	if not ledge_on or blind <= 0.002 or parapet.x == INF or not BlindFireAnim.enabled:
		return 0.0
	return 1.0 - side_blind()










const BLIND_LIFT: = 0.62


const BLIND_REACH: = 0.16






const BLIND_HEAD_DUCK: = deg_to_rad(46.0)


const BLIND_HEAD_TURN: = deg_to_rad(26.0)



const BLIND_HUNCH: = deg_to_rad(15.0)


const BLIND_CLEAR: = 0.21
const BLIND_OVER: = 0.11







const REACH_FRAC: = 0.97


























@export_range(0.0, 1.0) var brace: = 0.0






var parapet: = Vector3.INF














var mass_lip: = Vector3.INF
var mass_crown: = Vector3.INF
var mass_edge: = Vector3.INF
var mass_depth: = INF
var mass_out: = Vector3.ZERO










var mass_boxes: Array = []




const MOUNT_EXACT_AT: = 0.9



@export_range(0.0, 1.0) var mass_w: = 0.0








var muzzle_local: = Vector3(0.0, 0.03, 0.55)





var clearance_shift: = 0.0







var uncleared_x: = Transform3D.IDENTITY



var cleared_x: = Transform3D.IDENTITY


var asked_x: = Transform3D.IDENTITY




var clearance_ok: = true




var gun_fit: GunFit = GunFit.new()
var _fit_pass: = false







var mass_boxes_fresh: = false
var _carry_turn: = Vector3.ZERO
var _carry_cached: = false
var _carry_was_clear: = false

var _carry_since: = - INF
















static var clear_ease_on: = not UserArgs.args.has("--oldgunclear")







const CLEAR_EASE_OUT: = 0.03
const CLEAR_EASE_BACK: = 0.1
const CLEAR_EASE_TURN_OUT: = deg_to_rad(600.0)
const CLEAR_EASE_TURN_BACK: = deg_to_rad(300.0)
const CLEAR_EASE_MOVE_OUT: = 3.0
const CLEAR_EASE_MOVE_BACK: = 1.2



const CLEAR_EASE_CARRY: = 0.08
const CLEAR_EASE_TURN_CARRY: = deg_to_rad(300.0)
const CLEAR_EASE_MOVE_CARRY: = 2.4



const CLEAR_EASE_DONE_TURN: = deg_to_rad(1.5)
const CLEAR_EASE_DONE_MOVE: = 0.01


const CLEAR_EASE_GAP: = 0.25



const CARRY_HOLD: = 0.6




const CARRY_BACK_MARGIN: = 0.05


const CARRY_PICK_MARGIN: = 0.03


var _clear_d: = Transform3D.IDENTITY
var _clear_clock: = -1.0




const CLEAR_MARGIN: = 0.055













const CLEAR_LIFT_MAX: = 0.26
const CLEAR_SLIDE_MAX: = 0.13
const CLEAR_PULL_MAX: = 0.44












const CLEAR_SAMPLES: = 5



const CLEAR_ELBOW_AT: = 0.1



const CLEAR_PITCH_MAX: = deg_to_rad(15.0)








const CLEAR_PITCH_MAX_CARRY: = deg_to_rad(78.0)





const CARRY_TRY_CAP: = 70













static var CARRY_TRIES: Array = _build_carry_tries()


static func _build_carry_tries() -> Array:
	var out: Array = []
	for pitch in [0.0, 18.0, 38.0, 58.0, 78.0]:
		for yaw in [0.0, 24.0, -24.0, 48.0, -48.0, 72.0, -72.0, 96.0, -96.0, 
				124.0, -124.0]:












			for back in [0.0, 0.05, 0.11, 0.18]:
				out.append([deg_to_rad(yaw), deg_to_rad(pitch), back, 
					absf(yaw) * 0.62 + pitch + back * 210.0])
	out.sort_custom( func(a, b): return a[3] < b[3])
	return out









var _clear_basis: = Basis()



const BRACE_FOLD: = deg_to_rad(23.0)
const BRACE_HEAD_LEVEL: = 0.78

const BRACE_HIP_IN: = 0.085
const BRACE_SINK: = 0.045


const BRACE_STRIDE: = 0.19
const BRACE_STRIDE_REAR: = 0.62



const BRACE_REST: = 0.055


const BRACE_ELBOW_BACK: = 0.15
const BRACE_ELBOW_SIDE: = 0.15
const BRACE_ELBOW_UP: = 0.035


const BRACE_ELBOW_R: = Vector3(0.33, -0.16, 0.02)






@export_range(-1.0, 1.0) var lean: = 0.0

const MAX_LEAN_ROLL: = deg_to_rad(46.0)
const LEAN_SHARE: = [0.3, 0.34, 0.36]
const LEAN_HEAD_LEVEL: = 0.26



var lean_gain: = 1.0






@export_range(0.0, 1.0) var downed: = 0.0



@export_range(0.0, 1.0) var fall_crouch: = 0.0
@export_range(0.0, 1.0) var writhe: = 0.0
var writhe_phase: = 0.0


























enum WoundAct{REST, CLUTCH, LEG, CALL, PROP, CURL, SPASM, LOOK, 
	D_REST, D_PUSH, D_REACH, D_CALL, D_CLUTCH}
const WOUND_ACT_NAMES: = ["rest", "clutch", "leg", "call", "prop", "curl", 
	"spasm", "look", "rest down", "push up", "reach", "call down", "clutch down"]

const WOUND_DEAL_UP: = [
	[WoundAct.REST, 0.8, 2.6], [WoundAct.CLUTCH, 1.5, 1.0], [WoundAct.LEG, 1.5, 0.9], 
	[WoundAct.CALL, 1.2, 0.3], [WoundAct.PROP, 1.0, 0.15], [WoundAct.CURL, 0.9, 0.6], 
	[WoundAct.SPASM, 0.7, 0.4], [WoundAct.LOOK, 1.0, 0.7], 
]
const WOUND_DEAL_DOWN: = [
	[WoundAct.D_REST, 0.9, 2.6], [WoundAct.D_PUSH, 1.3, 0.15], [WoundAct.D_REACH, 1.2, 0.5], 
	[WoundAct.D_CALL, 1.0, 0.3], [WoundAct.D_CLUTCH, 1.1, 0.9], 
]
const WOUND_FADE: = 0.9
const WOUND_LEN: = Vector2(3.4, 6.8)


var wound_vigour: = 1.0
var wound_leg: = -1
var wound_treated: = false



var wound_held: = false
var _wound_free: = 1.0
const WOUND_HELD_EASE: = 0.3


const WOUND_HEAD_CLEAR: = 0.07


var _wact: = -1
var _wact_prev: = -1
var _wact_t: = 0.0
var _wact_len: = 0.0
var _wact_prev_len: = 0.0
var _wact_slot: = 0
var _wact_side: = 1.0
var _wact_prev_side: = 1.0
var _wact_clock: = -1.0


var _wact_w: = 0.0
var _wact_face: = 1.0





var _wact_long: = Vector3(0, 1, 0)
var _wact_across: = Vector3(1, 0, 0)
var _wact_front: = Vector3(0, 0, 1)


static var lie_line_on: = not UserArgs.args.has("--oldrigsink")






var _wact_up: = Vector3.UP
var _wact_lift: = Vector3(1, 0, 0)
var _t: = 0.0




const HIP_DROP: = 0.5 * (1.13 / Soldier.MODEL_SCALE)
const HIP_PITCH: = deg_to_rad(26.0)
const MAX_SPINE_PITCH: = deg_to_rad(40.0)
const MAX_SPINE_YAW: = deg_to_rad(32.0)
const SPINE_SHARE: = [0.22, 0.3, 0.48]




const FWD: = Vector3(0, 0, 1)
const PITCH_FWD_AXIS: = Vector3(1, 0, 0)
const PITCH_UP_AXIS: = Vector3(-1, 0, 0)




@export_range(0.0, 1.0) var drag: = 0.0
var escort_touch: = 0.0
var escort_contact_requested: = false
var escort_reach: = 0.0
var escort_touch_at: = Vector3.ZERO






var hand_up: = 0.0
var hand_up_at: = Vector3.ZERO
var hand_up_bend: = 0.0
var hand_up_requested: = false
var held: = 0.0
var held_arm: = 0
var held_at: = Vector3.ZERO



const HAND_UP_ELBOW: = Vector3(0.8, -0.1, -0.45)
const HELD_ELBOW: = Vector3(0.65, -0.7, 0.0)



var wall_brush: = 0.0
var brush_at: = Vector3.ZERO
var brush_requested: = false


var brush_edge: = false
const EDGE_FINGERS: = Vector3(0.32, 0.0, 1.0)




var brush_drift: = Vector3.ZERO
var brush_drift_sk: = Vector3.ZERO



var hull_hand: = 0.0
var hull_hand_at: = Vector3.ZERO
var hull_hand_n: = Vector3.UP
var hull_hand_top: = false


var hull_walker: = false

const HULL_HAND_ELBOW: = Vector3(0.55, -0.55, -0.3)


const BRUSH_ELBOW: = Vector3(0.62, -0.22, -0.5)
var shoulder_local: = [Vector3.ZERO, Vector3.ZERO]
var shoulders_ready: = false
var wound_local: = Vector3.ZERO
var drag_grip: = [Vector3.ZERO, Vector3.ZERO]





var drag_fit: = Vector3.ZERO

const DRAG_ELBOW: = Vector3(0.3, -0.14, 0.14)



















var rescue_clip = null
@export_range(0.0, 1.0) var rescue_take: = 0.0
@export_range(0.0, 1.0) var rescue_phase: = 0.0



var rescue_elbow: = [Vector3.INF, Vector3.INF]







var drag_reach: = 1.0


var hips_local: = Vector3.ZERO

var hips_world: = Vector3.ZERO
var head_world: = Vector3.ZERO



static var record_drawn: = false
var hips_drawn: = Vector3.ZERO
var head_drawn: = Vector3.ZERO
var hands_drawn: = [Vector3.ZERO, Vector3.ZERO]
var knees_drawn: = [Vector3.ZERO, Vector3.ZERO]
var feet_drawn: = [Vector3.ZERO, Vector3.ZERO]


var rifle_ground: = false
var rifle_ground_at: = Transform3D.IDENTITY
var _rifle_ground_w: = 0.0
var chest_bend: = 0.0






@export_range(0.0, 1.0) var medic: = 0.0
@export_range(0.0, 1.0) var medic_phase: = 0.0
var medic_focus: = Vector3.ZERO



var cpr_beat: = 0.0




@export_range(0.0, 1.0) var cpr: = 0.0














var heal_clip = null
@export_range(0.0, 1.0) var heal_take: = 0.0
@export_range(0.0, 1.0) var heal_phase: = 0.0

const DRESS_UNTIL: = 0.44
const CPR_UNTIL: = 0.88





















const CPR_HZ: = 1.5
const CPR_DEPTH: = 0.135
const CPR_LIFT: = 0.285



const CPR_REACH: = 0.075
const CPR_SPINE: = 24.0
const CPR_NECK: = 13.0

const CPR_CHEST: = 15.0
const CPR_HEAD: = 22.0
const CPR_ARM: = 17.0
const MEDIC_ELBOW: = Vector3(0.26, -0.06, 0.1)













static func cpr_curve(u: float) -> float:
	if u < 0.34:


		var k: = u / 0.34
		return k * k * (3.0 - 2.0 * k) * 0.5 + k * 0.5
	if u < 0.46:
		return 1.0
	var k2: = (u - 0.46) / 0.54
	return 1.0 - k2 * k2 * (3.0 - 2.0 * k2)






@export_range(0.0, 1.0) var throw_blend: = 0.0
@export_range(0.0, 1.0) var throw_phase: = 0.0

const ARM_UNTIL: = 0.34
const COCK_UNTIL: = 0.6
const RELEASE_AT: = 0.72









@export_range(0.0, 1.0) var throw_pickup: = 0.0
var pickup_active: = false
var pickup_point: = Vector3.ZERO

const PICKUP_FOLD: = deg_to_rad(52.0)






@export_range(0.0, 1.0) var salvage: = 0.0
@export_range(0.0, 1.0) var salvage_phase: = 0.0



var hand_world: = [Vector3.ZERO, Vector3.ZERO]


var hand_grip: = [Vector3.ZERO, Vector3.ZERO]





var foot_world: = [Vector3.ZERO, Vector3.ZERO]


var head_fwd_world: = Vector3.ZERO
static var publish_feet: = false




var throw_hand_world: = Vector3.ZERO

var held_nade: MeshInstance3D = null



















var dig: = 0.0
var dig_phase: = 0.0
var dig_focus: = Vector3.ZERO
var spade_node: Node3D = null






const DIG_STAB: = 0.2
const DIG_LEVER: = 0.4
const DIG_LIFT: = 0.62
const DIG_THROW: = 0.8


const DIG_FOLD: = deg_to_rad(40.0)
const DIG_TWIST: = deg_to_rad(38.0)










const DIG_GRIP_LO: = 0.44
const DIG_GRIP_HI: = 0.82
const DIG_ELBOW: = Vector3(0.3, -0.1, 0.16)
















var seated: = 0.0
var controller_node: Node3D = null


const SEAT_HIP: = 0.3

const SEAT_FOOT_FWD: = 0.56
const SEAT_FOOT_Y: = 0.06


const SEAT_SPINE: = deg_to_rad(9.0)
const SEAT_HEAD: = deg_to_rad(21.0)







const RIDE_HIP: = 0.44
const RIDE_FOOT_FWD: = 0.46
const RIDE_FOOT_Y: = 0.02




const RIDE_LEAN: = deg_to_rad(7.0)



















const ROPE_HIP: = 0.78
const ROPE_FOOT_Y: = 0.04
const ROPE_FOOT_Z: = 0.1
const ROPE_HAND_LO: = Vector3(0.0, 1.88, 0.06)
const ROPE_HAND_HI: = Vector3(0.0, 2.08, 0.06)
const ROPE_LEAN: = deg_to_rad(4.0)
const KNEEL_HIP: = 0.62
const KNEEL_DOWN_Z: = -0.16
const KNEEL_UP_Z: = 0.34
const KNEEL_FOOT_Y: = 0.02
const KNEEL_LEAN: = deg_to_rad(4.0)


const PAD_OUT: = Vector3(0.0, -0.09, 0.3)
const PAD_TILT: = 0.7
const PAD_ELBOW: = Vector3(0.3, -0.2, 0.06)


























var kneel: = 0.0

var kneel_cap: = INF


var kneel_deal: = 0.5


const KNEEL_TORSO: = Vector2(deg_to_rad(6.0), deg_to_rad(13.0))
const KNEEL_TORSO_AIM: = deg_to_rad(3.0)


const KNEEL_LOOK: = deg_to_rad(7.0)


const KNEEL_TURN: = Vector2(deg_to_rad(10.0), deg_to_rad(22.0))



const KNEEL_HELMET: = 0.16


const KNEEL_SIT: = 0.09
const KNEEL_HUNCH: = deg_to_rad(48.0)

const KNEEL_ANKLE_UP: = 0.13

const KNEEL_BREATH: = deg_to_rad(1.1)
const KNEEL_BREATH_T: = 3.6
var _kneel_clock: = 0.0
var _kneel_hunch: = 0.0


const KNEEL_TUBE_FOLD: = 0.8


const KNEEL_TUBE_ACROSS: = 1.9
const KNEEL_TUBE_UP: = Vector3(0.0, 0.06, -0.05)


const KNEEL_TUBE_AIM_UP: = 1.3







@export_range(0.0, 1.0) var pistol: = 0.0
var pistol_aim: = Vector3.ZERO
var pistol_node: Node3D = null




@export_range(0.0, 1.0) var rpg_blend: = 0.0
var rpg_target: = Vector3.ZERO
var rpg_node: Node3D = null




const RPG_SLUNG_POS: = Vector3(-0.04, -0.11, -0.3)



const RPG_SLUNG_AXIS: = Vector3(-0.3, 0.92, -0.25)

const RPG_SLUNG_FOLD: = Vector3(0.0, 0.1, -0.3)
const RPG_GRIP_R: = Vector3(0.0, -0.11, 0.02)
const RPG_GRIP_L: = Vector3(-0.02, -0.06, 0.34)

var rpg_round_node: Node3D = null
var rpg_spare: Node3D = null
var rpg_seat: = Vector3(0.0, 0.0, 0.66)
var rpg_slung_pos: = RPG_SLUNG_POS
var rpg_slung_axis: = RPG_SLUNG_AXIS
var rpg_slung_back: = 0.0
var rpg_slung_fold: = RPG_SLUNG_FOLD


var rpg_slung_aim: = Vector3.ZERO



var rpg_down_pos: = RPG_SLUNG_POS
var rpg_down_fold: = RPG_SLUNG_FOLD



var rpg_sling_want: = true
var rpg_grip_r: = RPG_GRIP_R
var rpg_grip_l: = RPG_GRIP_L



var rpg_aim_fire: = RPG_AIM_FIRE
var rpg_lay_pitch: = RPG_LAY_PITCH
var rpg_lay_yaw: = RPG_LAY_YAW
var _rpg_round_x: = Transform3D.IDENTITY





var rpg_stage: = 0
var rpg_stage_t: = 0.0
var rpg_loaded: = true


const RPG_DRAW: = 1.35
const RPG_DRAW_GRAB: = 0.28
const RPG_AIM: = 0.75
const RPG_AIM_FIRE: = 0.4
const RPG_LOWER: = 0.4









static var RPG_LOAD: float = 1.5 if UserArgs.args.has("--oldrpgload") else 3.6
static var RPG_LOAD_REACH: float = 0.45 if UserArgs.args.has("--oldrpgload") else 0.7
static var RPG_LOAD_TAKE: float = 0.45 if UserArgs.args.has("--oldrpgload") else 1.45
static var RPG_LOAD_ALIGN: float = 0.95 if UserArgs.args.has("--oldrpgload") else 2.35
static var RPG_LOAD_ENTER: float = 0.95 if UserArgs.args.has("--oldrpgload") else 2.75
static var RPG_LOAD_SEAT: float = 1.25 if UserArgs.args.has("--oldrpgload") else 3.15
static var RPG_LOAD_REGRIP: float = 1.45 if UserArgs.args.has("--oldrpgload") else 3.45


const RPG_LOAD_TUG: = 0.025
const RPG_LOAD_TWIST: = deg_to_rad(9.0)
const RPG_READY: = 0.45
const RPG_RAISE: = 0.45
const RPG_STOW: = 0.9


const RPG_T_FIRE: = RPG_DRAW + RPG_AIM_FIRE





const RPG_LIFT_POS: = Vector3(-0.13, 0.08, -0.3)
const RPG_LIFT_AXIS: = Vector3(-0.28, 0.87, 0.26)
const RPG_OVER_POS: = Vector3(-0.21, 0.3, 0.08)
const RPG_OVER_AXIS: = Vector3(-0.07, 0.55, 0.83)
const RPG_SWING_POS: = Vector3(-0.2, -0.1, 0.27)
const RPG_SWING_AXIS: = Vector3(0.05, 0.22, 0.97)



const RPG_ON_SHOULDER: = Vector3(-0.155, 0.175, -0.03)
const RPG_ON_AHEAD: = 0.2

const RPG_LAY_YAW: = deg_to_rad(35.0)
const RPG_LAY_PITCH: = deg_to_rad(30.0)



const RPG_LOAD_POS: = Vector3(-0.14, -0.18, 0.22)


const RPG_ELBOW_R2: = Vector3(-0.3, -0.12, 0.02)
const RPG_ELBOW_L2: = Vector3(0.06, -0.22, 0.22)
const RPG_REACH_POLE: = Vector3(-0.4, 0.18, -0.35)


const RPG_SHOVE: = 0.05
const RPG_JOLT_BODY: = deg_to_rad(7.0)
const RPG_JOLT_T: = 0.06




const RPG_PORT_AXIS: = Vector3(0.3, 0.55, 0.78)
const RPG_PRE_INSERT: = 0.18



const RPG_ROUND_ARC: = Vector3(0.08, 0.24, 0.1)

const RPG_ROUND_GRIP: = Vector3(0.0, -0.065, 0.1)


const RPG_RIFLE_HANG: = Vector3(-0.17, -0.36, 0.1)







const JAM_DRILL: = preload("res://scripts/units/jam_drill.gd")
const WOUND_STAY: = preload("res://scripts/units/wound_stay.gd")

const JAM_LOOK_MAX: = 0.75


const JAM_REACH_SOFT: = 0.03
const JAM_REACH_FRAC: = 0.94
var jam_on: = false
var jam_clock: = 0.0
var jam_deal = null



var jam_w: = 0.0
var _jam_t: = 0.0
var _jam_draw = null
var _jam_at: = -1.0
var _jam_seen: = -1
var _jam_sample = null




var lmg_reload_w: = 0.0


var exact_grips: = false











static var gunner_hands_on: = not UserArgs.args.has("--oldgunnerhands")
var exact_fists: = false


var exact_fist_w: = 1.0
var _exact_turn_r: = Basis.IDENTITY
var _exact_turn_l: = Basis.IDENTITY
var _exact_turned_r: = Basis.IDENTITY
var _exact_turned_l: = Basis.IDENTITY
var _exact_turned_ok: = false




var reach_probe_l: = Vector3.ZERO
var reach_probe_r: = Vector3.ZERO
var reach_short: = 0.0



var shoulder_gun: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var arm_reach: = 0.0
var left_reach: = Vector3.ZERO
var left_reach_w: = 0.0
var lmg_box_node: Node3D = null
var lmg_box_hand: = 0.0
var lmg_box_rest: = Transform3D.IDENTITY

const LMG_BOX_HELD: = Vector3(-0.09, -0.01, 0.02)











@export_range(0.0, 1.0) var carry: = 0.0


var barrow: Barrow = null
var barrow_w: = 0.0






var gun_w: = 0.0
var gun_grips: = [Vector3.INF, Vector3.INF]
var gun_mid: = Vector3.INF
var gun_look: = Vector3.INF
var gun_shake: = 0.0




var gun_stand: = false
var gun_sling: = 0.0


var stretcher: Stretcher = null
var stretcher_role: = 0
var stretcher_w: = 0.0


var on_bed: = 0.0



var limp_w: = 0.0


var limp_draw: = 1.0
var limp_leg: = -1
var limp_travel: = Vector3(0, 0, 1)


var door_kick: = 0.0
var door_kick_t: = 0.0






var press_want: = 0.0
var press_row: = -1
var press_local: = Vector3.ZERO
var press_out: = Vector3.UP
var guard_want: = 0.0
var hunch_want: = 0.0
var _press: = 0.0
var _guard: = 0.0
var _hunch: = 0.0

var _press_w: = 0.0
var _guard_w: = 0.0
var _arms_free: = false
var _press_bone_row: = -2
var _press_bone: = -1



var revive_hang: = 0.0


var limp_stance: = 0.0
var _lm_d: = 0.0
var _lm_hi: = 0.0
var _lm_lo: = 0.0
var _lm_ready: = false
































@export_range(0.0, 1.0) var mortar_load: = 0.0
@export_range(0.0, 1.0) var mortar_phase: = 0.0

var mortar_mouth: = Vector3.INF
var mortar_crate: = Vector3.INF




var mortar_bore: = Vector3.ZERO


var bomb_node: Node3D = null






@export_range(0.0, 1.0) var mortar_kneel: = 0.0


@export_range(0.0, 1.0) var mortar_sight: = 0.0




const SIGHT_ALONG_R: = 0.3
const SIGHT_ALONG_L: = 0.55
const SIGHT_OUT: = 0.06
const SIGHT_TUBE: = 0.98


const SIGHT_FOLD: = deg_to_rad(30.0)
const SIGHT_HEAD: = deg_to_rad(16.0)
const SIGHT_ELBOW: = Vector3(0.55, -0.7, 0.2)







@export_range(0.0, 1.0) var crate_drill: = 0.0
var crate_act: = 0
var crate_t: = 0.0
var crate_box: = Vector3.INF
var crate_lip: = Vector3.INF
var box_node: Node3D = null
var mag_node: Node3D = null





@export_range(0.0, 1.0) var aid_w: = 0.0
var aid_act: = 0
var aid_t: = 0.0
var aid_ref: RefCounted = null


var aid_take_w: = 0.0
var aid_take_ref: RefCounted = null





var atgm_ref: RefCounted = null
var atgm_w: = 0.0
var atgm_hands: = 0.0


var kneel_down: = 0.0


const CRATE_HOLD_UP: = 0.92
const CRATE_HOLD_OUT: = 0.34

const CRATE_GRIP_HALF: = 0.225

const KNEEL_KNEE: = 0.085


const KNEEL_BOX_BACK: = 0.46
const KNEEL_BOX_SIDE: = 0.16
const KNEEL_REACH: = 0.9


var crate_knee_local: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var crate_ankle_local: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var crate_leg_side: Array[float] = [0.0, 0.0]

const CRATE_POUCH_X: = [0.075, -0.055, 0.01]

const MORTAR_REACH: = 0.24
const MORTAR_LIFT: = 0.46
const MORTAR_POST: = 0.66
const MORTAR_CLEAR: = 0.78


const MORTAR_FOLD: = deg_to_rad(46.0)

const MORTAR_DUCK: = deg_to_rad(21.0)
const MORTAR_AVERT: = deg_to_rad(52.0)

const MORTAR_SNAP: = Vector3(0.23, -0.08, -0.13)





const MORTAR_SNAP_KNEEL: = Vector3(0.2, -0.34, 0.1)
const MORTAR_SNAP_ELBOW: = Vector3(0.3, -0.16, -0.02)




const MORTAR_ELBOW_CARRY: = Vector3(0.32, -0.2, 0.1)
const MORTAR_ELBOW_POST: = Vector3(0.4, -0.06, 0.16)

const MORTAR_GRIP_HALF: = 0.085







@export_range(0.0, 1.0) var binos: = 0.0

var bino_aim: = Vector3.INF
var binos_node: Node3D = null



const BINO_OUT: = 0.13
const BINO_HALF: = 0.043
const BINO_ELBOW: = Vector3(0.62, -0.58, 0.1)






const BINO_HEAD_UP: = deg_to_rad(9.0)







const BINO_GRIP_OUT: = 0.03
const BINO_GRIP_DOWN: = 0.046
const BINO_GRIP_BACK: = 0.035


const BINO_KNUCKLE: = Vector3(0.18, 0.62, 0.76)





























const SIGN_TAKE: = preload("res://scripts/units/sign_take.gd")
const SIGN_POSE: = preload("res://scripts/units/sign_pose.gd")

const FLOOR_LIMBS: = preload("res://scripts/units/floor_limbs.gd")

var floor_lift_w: = 0.0
var floor_lift_t: = -1000000000.0
const LEFT: = 0
const RIGHT: = 1















enum RunStyle{TIGHT, LOOSE, ONE_HAND_LOW, ONE_HAND_HIGH}

var run_style: = RunStyle.TIGHT


@export_range(0.0, 1.0) var style: = 0.0

const LOOSE_SWING: = 1.9
const LOOSE_ROLL: = deg_to_rad(9.0)
const LOOSE_HEAD: = deg_to_rad(6.0)

const RUN_LOW_POS: = Vector3(-0.24, -0.3, 0.1)
const RUN_LOW_PITCH: = deg_to_rad(36.0)
const RUN_LOW_ROLL: = deg_to_rad(24.0)

const RUN_HIGH_POS: = Vector3(-0.2, 0.02, 0.06)
const RUN_HIGH_PITCH: = deg_to_rad(-58.0)
const RUN_HIGH_ROLL: = deg_to_rad(-16.0)























enum Sign{
	NONE, 
	ENEMY_AHEAD, 
	SUPPRESS, 
	FLANK_LEFT, 
	FLANK_RIGHT, 
	MOVE_UP, 
	HALT, 
	GET_DOWN, 
	RALLY, 
	COVER_ME, 
	LISTEN, 
	AMMO, 
	CASUALTY, 
	WEDGE, 



	HIGH_FIVE, 
}

@export_range(0.0, 1.0) var sign_blend: = 0.0




@export_range(0.0, 1.0) var squeeze: = 0.0
@export_range(0.0, 1.0) var sign_phase: = 0.0
var sign_kind: = Sign.NONE


var sign_at: = Vector3.ZERO
var sign_directed: = false



var sign_t: = 0.0
var sign_len: = 1.0
var sign_man: RefCounted = null
var sign_sling: = 0.0

var _sign_five: = false

const SIGN_REACH: = 0.6
const SIGN_TUCK: = 0.26
const SIGN_HEAD_YAW: = 0.62















@export_range(0.0, 1.0) var flinch: = 0.0


var flinch_from: = Vector3.ZERO

const FLINCH_HEAD: = deg_to_rad(34.0)
const FLINCH_NECK: = deg_to_rad(20.0)
const FLINCH_SPINE: = deg_to_rad(15.0)
const FLINCH_HIP: = deg_to_rad(7.0)
const FLINCH_AWAY: = deg_to_rad(17.0)









var hit_j: = Vector3.ZERO
var hit_b: = Vector3.ZERO
var hit_run: = 0.0











var duck_clip: DuckAnim.Clip = null

@export_range(0.0, 1.0) var duck: = 0.0


@export_range(0.0, 1.0) var duck_arm: = 0.0

var duck_x: = 0.0

var duck_side: = 0



@export_range(0.0, 1.0) var duck_still: = 1.0




const DUCK_LOW_SINK: = 0.6
const DUCK_LOW_FOLD: = 0.5
const DUCK_LOW_TURN: = 0.45
const DUCK_LOW_HUNCH: = 0.7


const DUCK_STANCE_SPAN: = 0.3


const DUCK_RIFLE_POS: = Vector3(-0.22, -0.3, 0.14)
const DUCK_RIFLE_PITCH: = deg_to_rad(10.0)
const DUCK_RIFLE_ROLL: = deg_to_rad(20.0)

const DUCK_RUN_SINK: = 0.55
const DUCK_RUN_FOLD: = 0.6



const DUCK_DRIFT: = 0.7




var _duck_arm_w: = 0.0

var _duck_turn: = Quaternion.IDENTITY
var _duck_spine: = PackedInt32Array()
var _duck_arm_bones: = PackedInt32Array()





















@export_range(0.0, 1.0) var blast_flail: = 0.0
@export_range(0.0, 1.0) var blast_tuck: = 0.0
@export_range(0.0, 1.0) var rise: = 0.0

const FLAIL_ARCH: = deg_to_rad(21.0)
const FLAIL_ARM: = deg_to_rad(96.0)
const FLAIL_SPREAD: = deg_to_rad(38.0)
const FLAIL_LEG: = deg_to_rad(26.0)
const FLAIL_HEAD: = deg_to_rad(26.0)
const TUCK_SPINE: = deg_to_rad(26.0)
const TUCK_HEAD: = deg_to_rad(30.0)
const TUCK_HIP: = deg_to_rad(46.0)
const TUCK_KNEE: = deg_to_rad(62.0)
const TUCK_ARM: = deg_to_rad(40.0)
const TUCK_ELBOW: = deg_to_rad(72.0)
const RISE_FOLD: = deg_to_rad(38.0)
const RISE_REACH: = deg_to_rad(54.0)








@export_range(0.0, 1.0) var stagger: = 0.0
var stagger_phase: = 0.0


var drown_t: = -1.0
var drown_len: = 0.0
var drown_seed: = 0.0

var _drown_w: = 0.0


var _daze_w: = 0.0


var _rise_copied: = false


var _daze_hand_w: = 0.0


const DAZE_HAND_AT: = Vector3(0.13, 0.04, 0.03)

const DAZE_HAND_ELBOW: = Vector3(0.55, -0.75, 0.45)



var planar_speed: = 0.0















@export_range(0.0, 1.0) var crawl: = 0.0
@export_range(0.0, 1.0) var crawl_effort: = 1.0
var crawl_phase: = 0.0



var crawl_rest: = 0.0
var crawl_bad_leg: = -1
var crawl_roll: = 0.0





var crawl_turn: = 0.0
const CRAWL_TURN_REACH: = deg_to_rad(25.0)
const CRAWL_TURN_LEAD: = deg_to_rad(18.0)


var crawl_left_w: = Vector3.ZERO







const TRENCH_DROP: = preload("res://scripts/units/trench_drop_take.gd")
var drop_take: = false
var drop_map: = PackedInt32Array()
@export_range(0.0, 1.0) var trench_traverse: = 0.0
var trench_climb_out: = false
var trench_phase: = 0.0
var trench_crest: = Vector3.INF



const TRENCH_CLIMB_POSE: = preload("res://scripts/units/trench_climb_pose.gd")
var climb_take: = false
var climb_take_t: = 0.0
var climb_ground: = 0.0
var _climb_for: Animation = null
var _climb_rot: = PackedInt32Array()
var _climb_hips: = -1
var _climb_leg: = 0.0
var _climb_feet: = PackedInt32Array()
var _climb_plant: = PackedInt32Array()

var climb_solves: = 0










var ladder: = 0.0
var ladder_phase: = 0.0
var ladder_at: = Vector3.INF
var ladder_toward: = Vector3.FORWARD
var ladder_across: = Vector3.RIGHT




var ladder_rim: = INF
const LADDER_HAND_H: = 1.46
const LADDER_FOOT_H: = 0.3
const LADDER_LEAN: = deg_to_rad(11.0)








const HATCH_FOOT_H: = 0.02
const HATCH_REACH_ELBOW: = Vector3(0.55, -0.35, 0.25)
var ladder_foot_h: = LADDER_FOOT_H
var hatch_reach: = 0.0
var hatch_reach_at: = Vector3.ZERO
var hatch_reach_arm: = 1
var hatch_look: = 0.0

const TRENCH_FOLD: = deg_to_rad(28.0)




const TRENCH_LAND_CROUCH: = 0.76


static func trench_land(u: float) -> float:
	var land: = clampf((u - 0.7) / 0.3, 0.0, 1.0)
	return land * land * (3.0 - 2.0 * land)

const TRENCH_KNEE: = deg_to_rad(58.0)
const TRENCH_ARM: = deg_to_rad(48.0)





@export_range(0.0, 1.0) var slide: = 0.0
var slide_phase: = 0.0
var slide_side: = 1.0














var slide_clip: SlideAnim.Clip = null
@export_range(0.0, 1.0) var slide_take: = 0.0
var slide_take_phase: = 0.0




var _slide_bones: = {}


var _ride_bones: = {}
var _ride_bones_for: RideAnim.Clip = null
var _rise_bones: = {}
var _rise_bones_for: RiseAnim.Clip = null



var _thrown: = false






var _rescue_bones: = {}
var _rescue_bones_for = null
var _heal_bones: = {}
var _heal_bones_for = null
var _dive_bones: = {}
var _dive_bones_for: DiveAnim.Clip = null
var _throw_bones: = {}
var _throw_bones_for: ThrowAnim.Clip = null

const SLIDE_HIP_H: = 0.36
const SLIDE_HIP_ROLL: = deg_to_rad(19.0)
const SLIDE_HIP_YAW: = deg_to_rad(11.0)
const SLIDE_FOLD: = deg_to_rad(35.0)
const SLIDE_TORSO_ROLL: = deg_to_rad(14.0)
const SLIDE_RIFLE_POS: = Vector3(0.05, -0.14, 0.16)
const SLIDE_RIFLE_PITCH: = deg_to_rad(-25.0)
const SLIDE_RIFLE_YAW: = deg_to_rad(21.0)
const SLIDE_RIFLE_ROLL: = deg_to_rad(10.0)










@export_range(0.0, 1.0) var vault: = 0.0
var vault_phase: = 0.0
var vault_clip: VaultAnim.Clip = null


var vault_plant: = Vector3.INF
var vault_hand: = -1











var ride_clip: RideAnim.Clip = null
var ride_phase: = 0.0












var ragdoll_body: Ragdoll = null
@export_range(0.0, 1.0) var ragdoll: = 0.0



var airborne: = 0.0






@export_range(0.0, 1.0) var rag_hold: = 0.0







@export_range(0.0, 1.0) var tow_upper: = 0.0
var tow_grip: = [Vector3.INF, Vector3.INF]
var tow_heave: = 0.0






var rope_w: = 0.0
var rope_hands: = 0.0
var rope_grab_w: = 0.0





@export_range(0.0, 1.0) var wall_back: = 0.0
var wall_side: = 1.0
var wall_hit: = 0.0

var wall_gap: = 0.66

const WALL_LOOK: = 0.95
const WALL_HIT_NOD: = 0.1






var back_rig: = 0.21



var _rpg_back: = 0.0


var wall_push: = 0.0


var cqb_w: = 0.0



const CQB_POSE: = preload("res://scripts/units/cqb_pose.gd")
var cqb_target: = Vector3.INF
var cqb_row: RefCounted = null
var cqb_t: = 0.0
var cqb_span: RefCounted = null
var cqb_chest: = -2



const RUN_COVER_POSE: = preload("res://scripts/units/run_cover_pose.gd")
var run_cover_w: = 0.0
var run_cover_target: = Vector3.INF




var wall_take_w: = 0.0






var cover_take_w: = 0.0
var cover_take_aim: = 0.0
var cover_take_left: = 1.0


var cover_take_yaw: = 0.0


var cover_take_draw: = Vector3.ZERO




var cover_take_hips_ok: = false
var cover_take_cb = null



var cover_take_push: = Vector3.ZERO
var cover_take_push_v: = Vector3.ZERO
var cover_take_push_want: = Vector3.ZERO
var cover_take_push_t: = -1.0


var cover_take_fire: = 0.0


var _k_sock: = Transform3D.IDENTITY
var _k_sock_ok: = false



var _k_sight: = Transform3D.IDENTITY
var _k_sight_ok: = false


var _k_sight_live: = true


var _k_sight_w: = 0.0


var cover_take_left_raw: = 1.0


var cover_take_rifle: = Transform3D.IDENTITY
var cover_take_rifle_ok: = false

var cover_take_left_at: = Vector3.ZERO

var _k_aim_q: = Quaternion.IDENTITY
var _k_aim_ok: = false
var _k_chest: = -2

const COVER_TAKE_POSE: = preload("res://scripts/units/cover_take_pose.gd")


const IDLE_POSE: = preload("res://scripts/units/idle_pose.gd")
var idle_w: = 0.0
var idle_arms: = 0.0
var idle_ref = null



const DRAG_POSE: = preload("res://scripts/units/drag_pose.gd")
var drag_take_w: = 0.0
var drag_take_turn: = 0.0


var drag_strap: Array = []


var drag_arms: = 1.0


var drag_lap: = false




const HURT_POSE: = preload("res://scripts/units/hurt_pose.gd")
var hurt_w: = 0.0
var hurt_quiet: = 0.0
var hurt_keep: = false
var hurt_ref = null



const SCOOT_POSE: = preload("res://scripts/units/scoot_pose.gd")
var scoot_on: = false
var scoot_w: = 0.0
var scoot_keep: = false
var scoot_ref = null
var wall_draw: = Vector3.ZERO




var wall_target: = Vector3.INF
var wall_take_ends = null
var wall_take_phase: = 0.0


var _wl_at: = [Vector3.INF, Vector3.INF]
var _wl_w: = [0.0, 0.0]

const WALL_LOCK_IN: = 0.06
const WALL_LOCK_OUT: = 0.1



const WALL_FLIP_LOOK: = 2.26

const WALL_KIT_AIR: = 0.03

const RPG_TUBE_R: = 0.05


const WALL_FLAT_BY: = 0.45
const WALL_FLAT_BAND: = 0.22





const WALL_HEAD_UNDER: = 0.1



const WALL_HAND_REACH: = Vector2(0.46, 0.6)


const WALL_STEP: = [Vector2(0.0, 0.58), Vector2(0.38, 0.96)]
const WALL_STEP_LIFT: = 0.07


const WALL_FOOT_HALF: = 0.165
const WALL_FOOT_AHEAD: = 0.15

const WALL_PUSH_PITCH: = 0.16




var rag_pose: = PackedVector3Array()
var rag_pose_ready: = false





var body = null
var lie_clip = null
var lie_w: = 0.0
var lie_in: = 1.0
var lie_man: Node3D = null
var _lie_nat: = 0.0
var _rag_pose_wanted: = false
var _rag_bones: = PackedInt32Array()


func request_rag_pose() -> void :
	_rag_pose_wanted = true













var _snap_want: = false
var _snap_world: Array[Transform3D] = []
var snap_ready: = false
var _snap_w: = 0.0
var _snap_t: = 0.0
var _snap_len: = 0.4




var _snap_local: = false
var _snap_loc: Array[Transform3D] = []

var _snap_rifle: = false
var _snap_rifle_w: = Transform3D.IDENTITY



var _snap_rpg: = false
var _snap_rpg_w: = Transform3D.IDENTITY


var pre_hips_w: = Vector3.INF




var live_hips_local: = Vector3.ZERO
var live_head_local: = Vector3.ZERO

var snap_hips_w: = Vector3.INF




var _snap_body: = false
var _snap_skel_g: = Transform3D.IDENTITY


const SNAP_SMOOTH: = 0
const SNAP_EASE_IN: = 1




const SNAP_MIN_TEMPO: = 0.12
var _snap_curve: = SNAP_SMOOTH

var _snap_frame: = -1000



const SNAP_TURN: = preload("res://scripts/units/snap_turn.gd")
var _snap_turn: = 0
var _snap_turn_ok: = false
var _snap_turn_d: = 0.0
var _snap_turn_hc: = 0.0
var _snap_turn_a: = -1
var _snap_turn_b: = -1
var _snap_turn_ch: = Transform3D.IDENTITY
var _snap_turn_cp_inv: = Transform3D.IDENTITY


func request_snapshot() -> void :
	_snap_want = true
	snap_ready = false







func refresh_in_fade() -> void :
	if _snap_w <= 0.0 or _snap_local or _snap_turn != 0:
		return
	_snap_rebase = true
	_snap_want = true



var _snap_div: = 1.0
var _snap_w_raw: = 0.0
var _snap_rebase: = false






func keep_snapshot_fresh() -> void :
	_snap_want = true





func snap_fresh() -> bool:
	return snap_ready and Engine.get_process_frames() - _snap_frame <= 4


func start_snapshot_fade(secs: float, local: = false, rifle: = false, 
		body: = false, curve: = SNAP_SMOOTH, rpg: = false, turn: = 0) -> void :
	if not snap_ready:
		return
	_snap_t = 0.0
	_snap_len = maxf(secs, SNAP_MIN_TEMPO if BodyTempo.joins_on else 0.05)
	_snap_w = 1.0
	_snap_div = 1.0
	_snap_rebase = false
	pre_hips_w = Vector3.INF
	live_hips_local = hips_local
	live_head_local = head_local
	_snap_local = local
	_snap_loc.clear()
	_snap_rifle = rifle and rifle_node != null
	_snap_rpg = rpg and rpg_node != null and rpg_node.visible
	_snap_body = body
	_snap_curve = curve
	_snap_turn = turn if SNAP_TURN.enabled else 0
	_snap_turn_ok = false


func snapshot_fading() -> bool:
	return _snap_w > 0.0





func snap_particles() -> PackedVector3Array:
	var skel: = get_skeleton()
	if not snap_ready or skel == null:
		return PackedVector3Array()
	if _rag_bones.size() != Ragdoll.N:
		_rag_bones.resize(Ragdoll.N)
		for p in Ragdoll.N:
			_rag_bones[p] = skel.find_bone(Ragdoll.AT_BONE[p])
	var out: = PackedVector3Array()
	out.resize(Ragdoll.N)
	for p in Ragdoll.N:
		var b: int = _rag_bones[p]
		if b < 0 or b >= _snap_world.size():
			return PackedVector3Array()
		out[p] = _snap_world[b].origin
	return out





func snap_body() -> PackedVector3Array:
	if not snap_ready or _hips < 0 or _arm_up.size() < 2:
		return PackedVector3Array()
	var n: = _snap_world.size()
	if _hips >= n or _arm_up[LEFT] < 0 or _arm_up[LEFT] >= n\
	or _arm_up[RIGHT] < 0 or _arm_up[RIGHT] >= n:
		return PackedVector3Array()
	return PackedVector3Array([_snap_world[_hips].origin, 
		_snap_world[_arm_up[LEFT]].origin, _snap_world[_arm_up[RIGHT]].origin])


func _capture_snapshot(skel: Skeleton3D) -> void :
	_snap_want = false





	var g: = skel.get_global_transform_interpolated() if TumbleLand.enabled\
	else skel.global_transform
	var n: = skel.get_bone_count()
	_snap_world.resize(n)
	for b in n:
		_snap_world[b] = g * skel.get_bone_global_pose(b)
	snap_hips_w = _snap_world[_hips].origin if _hips >= 0 else Vector3.INF
	if rifle_node != null:
		_snap_rifle_w = rifle_node.global_transform
	if rpg_node != null:
		_snap_rpg_w = rpg_node.global_transform
	_snap_skel_g = g
	_snap_frame = Engine.get_process_frames()
	snap_ready = true
	if _snap_rebase:
		_snap_rebase = false
		if _snap_w > 0.0:
			_snap_div = maxf(_snap_w_raw, 0.02)


func _apply_snapshot(skel: Skeleton3D, delta: float) -> void :
	var n: = skel.get_bone_count()
	if _snap_world.size() != n:
		_snap_w = 0.0
		return
	var g: = skel.get_global_transform_interpolated() if TumbleLand.enabled\
	else skel.global_transform
	if _hips >= 0:
		live_hips_local = skel.get_bone_global_pose(_hips).origin
		pre_hips_w = g * live_hips_local
	if _head >= 0:
		live_head_local = skel.get_bone_global_pose(_head).origin
	_snap_t += delta
	var inv: = g.affine_inverse()




	if _snap_local and _snap_loc.size() != n:
		_snap_loc.resize(n)
		var root_inv: = _snap_skel_g.affine_inverse() if _snap_body else inv
		for b in n:
			var pb: = skel.get_bone_parent(b)
			_snap_loc[b] = root_inv * _snap_world[b] if pb < 0\
			else _snap_world[pb].affine_inverse() * _snap_world[b]

		if _snap_turn != 0:
			SNAP_TURN.begin(self, skel, root_inv, g)
	var k: = clampf(_snap_t / _snap_len, 0.0, 1.0)
	var w: = 1.0 - k * k * (3.0 - 2.0 * k)
	if _snap_curve == SNAP_EASE_IN:
		w = 1.0 - k * k
	if w <= 0.0:
		_snap_w = 0.0
		return
	_snap_w_raw = w
	if _snap_div < 1.0:
		w = clampf(w / _snap_div, 0.0, 1.0)
	if _snap_local:
		if _snap_turn != 0:

			SNAP_TURN.blend(self, skel, w, g)
		else:
			for b in n:
				skel.set_bone_pose(b, skel.get_bone_pose(b).interpolate_with(_snap_loc[b], w))
	else:


		for b in n:
			var cur: = skel.get_bone_global_pose(b)
			skel.set_bone_global_pose(b, cur.interpolate_with(inv * _snap_world[b], w))
	if _snap_rifle and rifle_node != null and (_snap_turn == 0 or not _snap_local):
		var held: = _snap_rifle_w
		if _snap_body:

			held = g * _snap_skel_g.affine_inverse() * _snap_rifle_w
		rifle_node.global_transform = rifle_node.global_transform.interpolate_with(
			held, w)
	_snap_w = w
	_publish(skel)


func _capture_rag_pose(skel: Skeleton3D) -> void :
	_rag_pose_wanted = false
	if _rag_bones.size() != Ragdoll.N:
		_rag_bones.resize(Ragdoll.N)
		for p in Ragdoll.N:
			_rag_bones[p] = skel.find_bone(Ragdoll.AT_BONE[p])
	rag_pose.resize(Ragdoll.N)
	for p in Ragdoll.N:
		var b: int = _rag_bones[p]
		if b < 0:
			return
		rag_pose[p] = skel.get_bone_global_pose(b).origin
	rag_pose_ready = true



var rise_clip: RiseAnim.Clip = null
var rise_phase: = 0.0
@export_range(0.0, 1.0) var rise_take: = 0.0


var rise_unyaw: = Quaternion.IDENTITY







var throw_clip: ThrowAnim.Clip = null







var dive_clip: DiveAnim.Clip = null
var dive_phase: = 0.0
@export_range(0.0, 1.0) var dive: = 0.0


var dive_hold: = 0.0


var ride: = 0.0














var ride_seat: = 0.0
var ride_kneel: = 0.0
var ride_rope: = 0.0






var seat_fit: = Vector4.ZERO




var _vault_bones: = {}









const VAULT_PLANT_MAX: = 0.3



const VAULT_RIFLE_POS: = Vector3(0.06, -0.11, 0.14)
const VAULT_RIFLE_PITCH: = deg_to_rad(-18.0)
const VAULT_RIFLE_YAW: = deg_to_rad(26.0)














var surrender: = 0.0
var surrender_clip = null
var surrender_t: = 0.0
var bound: = 0.0
var bound_clip = null
var bound_t: = 0.0
var _sur_bones: = {}
var _sur_bones_for = null
var _bound_bones: = {}
var _bound_bones_for = null

@export_range(0.0, 1.0) var melee: = 0.0
var melee_clip: MeleeAnim.Clip = null
var melee_phase: = 0.0
var melee_prev: MeleeAnim.Clip = null
var melee_prev_phase: = 0.0
var melee_blend: = 1.0



var melee_regrip: = 1.0





var _melee_plans: = {}


var melee_hold: = 0
var melee_hand: = -1


var knife_node: Node3D = null



var melee_rifle_w: = 0.0
var _mrw_clock: = -1.0
const MELEE_RIFLE_EASE: = 0.2






const MELEE_TRAIL: = {
	"backhand": Vector3(0.5, 0.12, -0.28), 
	"smash": Vector3(0.08, 0.8, -0.22), 
	"uppercut": Vector3(0.18, -0.62, -0.1), 
}









const MELEE_RIFLE_POS: = Vector3(0.02, -0.03, 0.05)
const MELEE_RIFLE_YAW: = PI
const MELEE_RIFLE_PITCH: = deg_to_rad(-8.0)


const MELEE_KNIFE_POS: = Vector3(0.0, -0.015, 0.035)
const MELEE_KNIFE_PITCH: = deg_to_rad(-12.0)







@export_range(0.0, 1.0) var gait: = 0.0
var gait_phase: = 0.0




var trail_deg: = 0.0

const RUN_LEAN: = deg_to_rad(12.0)
const COUNTER_SWING: = deg_to_rad(8.0)
const MAX_TRAIL: = deg_to_rad(37.0)


















var motion_pitch: = 0.0
var motion_bank: = 0.0
var turn_lead: = 0.0


const MOTION_HEAD_LEVEL: = 0.45

const LEAD_CHEST: = 0.25
const LEAD_HEAD: = 0.75





var head_local: = Vector3.ZERO



var low_world_y: = 0.0


var ground_y: = 0.0



const GROUND_MARGIN: = 0.13
const ANKLE_MARGIN: = 0.09
const WRIST_MARGIN: = 0.06
const ELBOW_MARGIN: = 0.09








var rifle_node: Node3D = null

const RIFLE_OFFSET: = Vector3(0.1, -0.17, 0.28)
const RIFLE_REST_PITCH: = deg_to_rad(8.0)


const DOWN_RIFLE_SIDE: = 0.46
const DOWN_RIFLE_LIFT: = 0.05
const GRIP_R: = Vector3(0.02, -0.04, -0.08)
const GRIP_L: = Vector3(-0.01, -0.04, 0.24)


































const LOW_READY_POS: = Vector3(-0.08, -0.16, 0.14)








var carry_out: = 0.0
var aim_out: = 0.0
const LOW_READY_YAW: = deg_to_rad(40.0)
const LOW_READY_PITCH: = deg_to_rad(25.0)

const FIVE_MUZZLE_PITCH: = deg_to_rad(58.0)
const FIVE_MUZZLE_YAW: = deg_to_rad(55.0)




const CARRY_GRIP_L: = Vector3(-0.01, -0.04, 0.12)



const CARRY_POLE_R: = Vector3(-0.55, -1.0, -0.3)
const CARRY_POLE_L: = Vector3(0.55, -1.0, -0.3)
static var low_ready_on: = not UserArgs.args.has("--nolowready")





























const STOCK_POCKET: = Vector3(0.05, -0.045, 0.075)



const BUTT_AK: = Vector3(0.0, -0.035, -0.245)
var butt_local: = BUTT_AK


const AIM_BLADE: = deg_to_rad(20.0)

const CHEEK_PITCH: = deg_to_rad(11.0)
const CHEEK_ROLL: = deg_to_rad(8.0)


const AIM_REACH: = 0.93
const AIM_GRIP_Z_MIN: = 0.14


const AIM_POLE_R: = Vector3(-0.85, -0.6, -0.1)
const AIM_POLE_L: = Vector3(0.25, -1.0, 0.05)


const FIT_BACK_MAX: = 0.42
const FIT_DOWN_MAX: = 0.3
static var stock_on: = not UserArgs.args.has("--nostock")


var left_grip_used: = GRIP_L

var fit_back: = 0.0
var fit_down: = 0.0










const STOCK_JAM_ON: = 0.26
const STOCK_JAM_OFF: = 0.16
const STOCK_JAM_EASE: = 0.25
var stock_jam: = 0.0
var _stock_jam_want: = 0.0
var _stock_jam_clock: = -1.0






var grip_r: = GRIP_R
var grip_l: = GRIP_L



























const FIST: = Vector3(0.065, 0.028, 0.0)



const FIST_REST_R: = Basis(Vector3(-1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, 1))
const FIST_REST_L: = Basis(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, 1))

var fist_on: = false

var carry_grip_l: = CARRY_GRIP_L


var grip_r_turn: = Basis.IDENTITY
var grip_l_turn: = Basis.IDENTITY

var has_foregrip: = false
var grip_f: = GRIP_L
var grip_f_turn: = Basis.IDENTITY

var fore_w: = 0.0


var _turned_r: = Basis.IDENTITY
var _turned_l: = Basis.IDENTITY
var _turned_f: = Basis.IDENTITY
var _turned_ok: = false






var bipod_weapon: = false
@export_range(0.0, 1.0) var mount: = 0.0



static var mount_hands_on: = not UserArgs.args.has("--oldmounthands")




var mount_requested: = false


var mount_height: = 0.18


var mount_leg_drop: = 0.18
var mount_foot_over: = 0.18
var mount_foot_z: = 0.43



var mount_support: = Vector3.INF
const MOUNT_FOOT_CLEAR: = 0.018






var kit_nodes: Array = []

const KIT_OFFSET: = Vector3(0.0, -0.06, 0.02)

var _rifle_x: = Transform3D.IDENTITY

var _hips: = -1
var _head: = -1
var _neck: = -1
var _spine: Array[int] = []
var _legs: Array[Dictionary] = []
var _arm_up: Array[int] = []
var _arm_lo: Array[int] = []
var _hand: Array[int] = []
var _arm_len: = 0.0
var _upper_len: = 0.0
var _probe: Array[int] = []
var _prepared: = false
var _sign_arm: = LEFT


func _prepare() -> void :
	var skel: = get_skeleton()
	if skel == null:
		return
	_hips = skel.find_bone("Hips")
	_head = skel.find_bone("Head")
	_neck = skel.find_bone("Neck")
	_arm_up.clear()
	_arm_lo.clear()
	_hand.clear()
	for side in ["Left", "Right"]:
		_arm_up.append(skel.find_bone(side + "UpperArm"))
		_arm_lo.append(skel.find_bone(side + "LowerArm"))
		_hand.append(skel.find_bone(side + "Hand"))






	_arm_len = 0.0
	if _arm_up[LEFT] >= 0 and _arm_lo[LEFT] >= 0 and _hand[LEFT] >= 0:
		var au: = skel.get_bone_global_rest(_arm_up[LEFT]).origin
		var al: = skel.get_bone_global_rest(_arm_lo[LEFT]).origin
		var ah: = skel.get_bone_global_rest(_hand[LEFT]).origin
		_upper_len = au.distance_to(al)
		_arm_len = _upper_len + al.distance_to(ah)
	_spine.clear()
	for n in ["Spine", "Chest", "UpperChest"]:
		var i: = skel.find_bone(n)
		if i >= 0:
			_spine.append(i)
	_legs.clear()
	for side in ["Left", "Right"]:
		var a: = skel.find_bone(side + "UpperLeg")
		var b: = skel.find_bone(side + "LowerLeg")
		var c: = skel.find_bone(side + "Foot")
		if a < 0 or b < 0 or c < 0:
			continue
		var pa: = skel.get_bone_global_rest(a).origin
		var pb: = skel.get_bone_global_rest(b).origin
		var pc: = skel.get_bone_global_rest(c).origin
		_legs.append({
			"hip": a, "knee": b, "ankle": c, 
			"l1": pa.distance_to(pb), "l2": pb.distance_to(pc), 





			"side": signf(pa.x) if absf(pa.x) > 0.001 else (1.0 if _legs.is_empty() else -1.0), 
		})



	_probe = [_hips]
	_probe.append_array(_spine)
	_prepared = true













static var measure: = false
static var solve_usec: = 0
static var solve_count: = 0




var sample: = false
static var sample_usec: = 0























var baked_pose: Array[Transform3D] = []
var bake_ready: = false
var _bake_wanted: = false









func request_bake() -> void :
	if not bake_ready:
		_bake_wanted = true




func apply_baked() -> void :
	if not bake_ready:
		return
	var skel: = get_skeleton()
	if skel == null:
		return
	for i in mini(baked_pose.size(), skel.get_bone_count()):
		skel.set_bone_pose(i, baked_pose[i])







func bake_now() -> void :
	var skel: = get_skeleton()
	if skel == null:
		return
	if not _prepared:
		_prepare()
		if not _prepared:
			return
	_solve(skel, 0.0)
	_capture(skel)


func _capture(skel: Skeleton3D) -> void :
	_bake_wanted = false
	baked_pose.resize(skel.get_bone_count())
	for i in skel.get_bone_count():
		baked_pose[i] = skel.get_bone_pose(i)
	bake_ready = true




static var drill_crew_old: bool = UserArgs.args.has("--olddrillcrew")





var solves: = 0


func _process_modification_with_delta(delta: float) -> void :
	solves += 1
	var skel: = get_skeleton()
	if skel == null:
		return
	if not _prepared:
		_prepare()
		if not _prepared:
			return
	if body != null and body.posing():

		_t += delta
		body.write(self, skel)
	elif (measure or sample) and not crewed:
		var t0: = Time.get_ticks_usec()
		_solve(skel, delta)
		var us: = Time.get_ticks_usec() - t0
		if measure:
			solve_usec += us
			solve_count += 1
		if sample:
			sample = false
			sample_usec = maxi(us, 1)
	else:
		_solve(skel, delta)

	if body != null and body.capturing():
		body.capture(self, skel)


	elif lie_w > 0.002 and lie_clip != null and lie_man != null and downed <= 0.002\
	and not (body != null and body.posing()):
		lie_clip.apply(skel, lie_man.global_transform, lie_w)
		_thrown = true
		_update_rifle(skel)
		lie_clip.place_rifle(rifle_node, lie_man.global_transform, lie_w)
		_update_kit(skel)
		_update_rpg(skel)
		_publish(skel)




	if _snap_w > 0.0:
		_apply_snapshot(skel, delta)




		_update_kit(skel)
		_update_rpg(skel)
		if _snap_rpg and rpg_node != null:
			rpg_node.global_transform = rpg_node.global_transform.interpolate_with(
				_snap_rpg_w, _snap_w)

	_rifle_ground_w = 1.0 if rifle_ground and not drag_lap else (0.0 if drag_lap else move_toward(_rifle_ground_w, 0.0, delta / 0.25))
	if rifle_node != null and _rifle_ground_w > 0.002:
		if _rifle_ground_w >= 0.999:

			_place_global(rifle_node, rifle_ground_at)
		else:

			rifle_node.global_transform = rifle_node.global_transform.interpolate_with(rifle_ground_at, _rifle_ground_w)
	if _bake_wanted:
		_capture(skel)
	if _rag_pose_wanted:
		_capture_rag_pose(skel)
	if _snap_want:
		_capture_snapshot(skel)


	if audit_into >= 0:
		var n: = skel.get_bone_count()
		var out: Array[Transform3D] = []
		out.resize(n + 1)
		for i in n:
			out[i] = skel.get_bone_global_pose(i)
		out[n] = _rifle_x
		audit_out[audit_into] = out




var crewed: = false

var audit_into: = -1
var audit_out: Array = [null, null, null]



static var clock_hold: = -1


func _now_msec() -> int:
	return clock_hold if clock_hold >= 0 else SimClock.ms()



var _crew_n: Array[Node3D] = []
var _crew_x: Array[Transform3D] = []
var _crew_gn: Array[Node3D] = []
var _crew_gx: Array[Transform3D] = []







func _place(n: Node3D, x: Transform3D) -> void :
	if crewed and not PoseCrew.direct_nodes:
		_crew_n.append(n)
		_crew_x.append(x)
	else:
		n.transform = x



func _place_global(n: Node3D, x: Transform3D) -> void :
	if crewed and not PoseCrew.direct_nodes:
		_crew_gn.append(n)
		_crew_gx.append(x)
	else:
		n.global_transform = x



func crew_apply() -> void :
	for i in _crew_n.size():
		_crew_n[i].transform = _crew_x[i]
	_crew_n.clear()
	_crew_x.clear()
	for i in _crew_gn.size():
		_crew_gn[i].global_transform = _crew_gx[i]
	_crew_gn.clear()
	_crew_gx.clear()








func crew_plain() -> bool:

	if crouch_w > 0.0:
		return false

	if carry2_w > 0.0:
		return false

	if plank_w > 0.0:
		return false

	if rl_w > 0.0:
		return false


	if cqb_w > 0.0:
		return false

	if scoot_on:
		return false

	if door_kick > 0.0:
		return false
	if drown_t >= 0.0 or held_nade != null\
	or _snap_want or _bake_wanted or _rag_pose_wanted or _thrown or wall_back > 0.5:
		return false





	if atgm_ref != null and not drill_crew_old:
		return false



	if lie_clip != null:
		if not (PoseCrew.downed_on and lie_man != null and downed > 0.002 and lie_w >= 0.999):
			return false
	elif lie_w > 0.0:
		return false


	if _rifle_ground_w > 0.0 and not rifle_ground:
		return false


	if body != null and (body.posing() or body.capturing()):
		return false
	var busy: = ragdoll + rise_take + _drown_w + slide + slide_take + melee + vault\
	+ ride + ride_seat + ride_kneel + ride_rope + dive + heal_take + surrender + bound\
	+ trench_traverse + ladder + gun_w + seated + crate_drill + mortar_kneel + mortar_load + mortar_sight\
	+ binos + atgm_w + atgm_hands + aid_w + throw_blend + salvage + escort_reach + escort_touch + medic\
	+ absf(hand_up_bend) + hand_up + held + rescue_take + drag + stretcher_w + barrow_w + rope_hands\
	+ rope_grab_w + tow_upper + on_bed + plant_w + dig + rpg_blend + blast_flail\
	+ blast_tuck + rise + cover_take_w + cover_take_aim + _snap_w + pistol + wall_take_w\
	+ squeeze + hull_hand + drag_take_w
	if busy > 0.0:
		return false








	if downed > 0.002 or crawl > 0.0 or crawl_roll > 0.0 or rifle_ground or lie_clip != null:
		return PoseCrew.downed_on
	return true


func _solve(skel: Skeleton3D, delta: float) -> void :

	if cqb_w > 0.002:
		CQB_POSE.quiet(self)

	if lip_take_w > 0.002:
		LIP_POSE.quiet(self)


	if carry2_w > 0.002:
		CARRY_BODY.quiet(self)
	if crouch_w > 0.002:
		CROUCH_POSE.quiet(self)


	if crouch_w > 0.002:
		CROUCH_POSE.warp(self, skel)

	if rl_w > 0.002:
		RIFLE_LOCO_POSE.quiet(self)
	_t += delta
	brush_drift_sk = Vector3.ZERO
	_duck_arm_w = 0.0
	_daze_hand_w = 0.0
	_press_w = 0.0
	_guard_w = 0.0
	_arms_free = false
	_ease_wounds(delta)
	_duck_turn = Quaternion.IDENTITY
	if blind > 0.002 and BlindFireAnim.enabled and blind_take_w < 0.998:
		_sample_blind()
	if not SIGN_TAKE.on:
		_sign_arm = _pick_sign_arm(skel)
	elif sign_kind != Sign.NONE or sign_man != null:

		_sign_five = sign_kind == Sign.HIGH_FIVE or (_sign_five and sign_kind == Sign.NONE and sign_blend > 0.002)
		_sign_arm = SIGN_POSE.pick(self, skel)
		if sign_kind == Sign.HIGH_FIVE:
			_sign_arm = _pick_sign_arm(skel)


	_drown_w = minf(1.0, _drown_w + delta / DrownMotion.ONSET) if drown_t >= 0.0 else 0.0
	if _drown_w > 0.002:
		_apply_drown(skel, _drown_w)
		_update_kit(skel)
		_publish(skel)
		return
	_lie_nat = lie_w if lie_clip != null and lie_man != null else 0.0
	var holding: bool = body != null and body.capturing()
	if downed > 0.002:




		_thrown = ragdoll > 0.002




		if ragdoll <= 0.002 and duck > 0.002 and duck_clip != null:
			_apply_duck_body(skel, duck * (1.0 - downed))






		if scoot_on and scoot_ref != null:
			SCOOT_POSE.draw(self, skel)
		elif hurt_ref != null and hurt_ref.turn_on and hurt_w < 0.999 and lie_clip != null:



			HURT_POSE.turn(self, skel)
			HURT_POSE.limbs(self, skel)
		else:
			if hurt_w > 0.002:
				HURT_POSE.place(self, skel)


			if _lie_nat > 0.002:
				lie_clip.apply(skel, lie_man.global_transform, lie_w * (1.0 - hurt_w))


		if hurt_w > 0.002 and not (scoot_on and scoot_ref != null)\
		and (FLOOR_LIMBS.in_turns or not (hurt_ref != null and hurt_ref.turn_on and hurt_w < 0.999 and lie_clip != null)):
			FLOOR_LIMBS.lift(self, skel, true)

		if hurt_keep and lie_clip != null:
			HURT_POSE.keep(self, skel)



		if ragdoll > 0.002:
			_apply_ragdoll(skel)





		if fall_crouch > 0.002 and downed < 0.98 and _lie_nat < 0.5 and not holding:
			_apply_crouch(skel, fall_crouch * (1.0 - downed))





		if TumbleLand.enabled and downed < 0.98 and _lie_nat < 0.5 and not holding:
			var up: = 1.0 - downed
			if blast_flail > 0.002:
				_apply_flail(skel, blast_flail * up)
			if blast_tuck > 0.002:
				_apply_tuck(skel, blast_tuck * up)
			if rise > 0.002:
				_apply_rise(skel, rise * up)
		var on_deck: = downed * (1.0 - airborne)
		_apply_downed(skel, on_deck, rag_hold)
		if tow_upper > 0.002:
			_apply_towed_upper(skel, tow_upper * downed)
		if on_bed > 0.002:
			_bed_arms(skel, on_bed * downed)
		if crawl > 0.002:
			_apply_crawl(skel, crawl * downed)
		else:
			_crawl_forget()


		if crawl_roll > 0.002:
			_apply_crawl_roll(skel, crawl_roll * downed)


		var seat: = on_deck * (1.0 - _lie_nat)
		_clamp_to_ground(skel, seat)




		_ground_legs(skel, seat * (1.0 - crawl))




		_ground_arms(skel, seat * (1.0 - crawl) * (1.0 - tow_upper) * (1.0 - rope_grab_w))


		if (scoot_on and scoot_ref != null) or hurt_w > 0.002:
			FLOOR_LIMBS.lift(self, skel, false, 1.0 - crawl)


		_wound_arms(skel)
		if tow_upper > 0.002:
			_towed_hands(skel, tow_upper * downed)
		elif rope_grab_w > 0.002:


			_towed_hands(skel, rope_grab_w * downed)


		if pistol > 0.002:
			_apply_pistol(skel, pistol * downed)
		_update_rifle(skel)

		if _lie_nat > 0.002 and not drag_lap:
			if _lie_nat >= 0.999 and lie_clip.has_rifle and rifle_node != null:


				_place_global(rifle_node, lie_man.global_transform * lie_clip.rifle)
			else:
				lie_clip.place_rifle(rifle_node, lie_man.global_transform, _lie_nat)
		_update_kit(skel)
		_update_rpg(skel)
	else:
		var sliding: = slide > 0.002




		var brawling: = melee > 0.002 and melee_clip != null
		var vaulting: = ( not brawling) and vault > 0.002 and vault_clip != null





		var riding: = ( not brawling) and ( not vaulting)\
		and ride > 0.002 and ride_clip != null


		var diving: = dive > 0.002 and dive_clip != null






		var thrown: = ragdoll > 0.002\
		or (rise_take > 0.002 and rise_clip != null)
		_thrown = thrown







		var taking: = ragdoll <= 0.002 and rise_take > 0.002 and rise_clip != null
		if taking and rise_phase >= 0.9:
			_snap_want = true
			_rise_copied = true
		elif _rise_copied and not taking:
			_rise_copied = false
			if ragdoll <= 0.002:
				start_snapshot_fade(DazeMotion.RISE_BLEND)










		var healing: = ( not (thrown or sliding or vaulting or brawling\
		or riding or diving))\
		and heal_take > 0.002 and heal_clip != null







		var captive: = ( not (thrown or sliding or vaulting or brawling\
		or riding or diving or healing))\
		and ((surrender > 0.002 and surrender_clip != null)\
		or (bound > 0.002 and bound_clip != null))




		var lying: = prone > 0.002 and not thrown
		var busy: = thrown or sliding or vaulting or brawling or riding\
		or diving or healing or captive or lying


		if not busy and cover_take_w > 0.002\
		and (absf(cover_take_yaw) > 0.0005 or cover_take_draw != Vector3.ZERO\
		or cover_take_hips_ok):
			COVER_TAKE_POSE.turn(self, skel)


		if not busy and absf(drag_take_turn) > 0.0005:
			DRAG_POSE.turn(self, skel)





		var duck_w: = 0.0
		if duck > 0.002 and duck_clip != null:
			var give: = 1.0 - _duck_yield()
			duck_w = duck * give
			_duck_arm_w = duck_arm * give * (1.0 - _duck_hands_busy())
		if thrown:


			_apply_ragdoll(skel)
			if rise_take > 0.002:
				_apply_rise_take(skel, rise_take)


			if aid_w > 0.002 and aid_ref != null and aid_act == 2:
				aid_ref.pose_body(self, skel, aid_w, aid_act, aid_t)
		elif lying:


			_apply_prone_body(skel)
		elif diving:









			if gait > 0.002:
				_clamp_stride(skel, gait)
				_apply_gait(skel, gait * (1.0 - dive))
			_apply_dive(skel, dive)
		elif brawling:




			if gait > 0.002 and melee < 0.998:
				_clamp_stride(skel, gait)
				_apply_gait(skel, gait * (1.0 - melee))
			_apply_melee(skel, melee)
		elif vaulting:





			if VaultFinish.for_clip(vault_clip):
				VaultFinish.body(self, skel, vault)
			else:
				_apply_vault(skel, vault)
		elif riding:



















			if ride_seat > 0.002:
				_apply_ride_seat(skel, ride_seat)
			elif ride_kneel > 0.002:
				_apply_ride_kneel(skel, ride_kneel)
			elif ride_rope > 0.002:
				_apply_ride_rope(skel, ride_rope)
			_apply_ride(skel, ride)
		elif trench_traverse > 0.002:






			if gait > 0.002:
				_clamp_stride(skel, gait)
				_apply_gait(skel, gait * (1.0 - trench_traverse))


			if ladder > 0.002 and trench_traverse < 0.998:
				_apply_ladder_body(skel, ladder * (1.0 - trench_traverse))
			_apply_trench_body(skel, trench_traverse)
		elif ladder > 0.002:
			_apply_ladder_body(skel, ladder)
		elif sliding:



			if gait > 0.002:
				_clamp_stride(skel, gait)
				_apply_gait(skel, gait)
			if slide_clip != null:





				if crouch > 0.002:
					_apply_crouch(skel, crouch)
				_apply_slide_take(skel, slide_take)
			else:
				_apply_cover_slide_body(skel, slide)
		elif healing:











			if crouch > 0.002:
				_apply_crouch(skel, crouch)
			_apply_heal_take(skel, heal_take)
		elif gait > 0.002:

			_clamp_stride(skel, gait * (1.0 - drag_take_w))
			_apply_gait(skel, gait * (1.0 - drag_take_w))
		if diving:

			if crouch > 0.002:
				_apply_crouch(skel, crouch * (1.0 - dive))
		elif thrown or brawling or vaulting or riding or healing or lying:
			pass
		elif trench_traverse > 0.002 or ladder > 0.002:






			if crouch > 0.002 and not ((drop_take or climb_take) and trench_traverse >= 0.998):
				_apply_crouch(skel, crouch * (1.0 - maxf(trench_traverse, ladder)))
		elif sliding:
			pass
		elif gun_w > 0.002:


			_apply_gun_seat(skel, gun_w)
		elif ride_seat > 0.002:




			_apply_ride_seat(skel, ride_seat)
		elif ride_kneel > 0.002:
			_apply_ride_kneel(skel, ride_kneel)
		elif ride_rope > 0.002:
			_apply_ride_rope(skel, ride_rope)
		elif seated > 0.002:



			_apply_seated(skel, seated)



		elif crouch > 0.002 and cover_take_w < 0.998 and drag_take_w < 0.998 and aid_take_w < 0.998:





			var kt: = (1.0 - cover_take_w) * (1.0 - drag_take_w) * (1.0 - aid_take_w)
			var kw: = _kneel_weight()
			_apply_crouch(skel, crouch * (1.0 - kw) * kt)
			if kw * kt > 0.002:
				_apply_crouch_kneel(skel, kw * kt, delta)


		if not busy and idle_w > 0.002:
			IDLE_POSE.body(self, skel)



		if not busy and (motion_pitch != 0.0 or motion_bank != 0.0 or turn_lead != 0.0):
			_apply_motion(skel)


		if not busy and blind_take_w * blind_take_up > 0.002:
			BLIND_POSE.chest(self, skel)


		if not busy and blind_take_w > 0.002 and absf(lean) > 0.02:
			BLIND_POSE.side(self, skel)
		if not busy and blind > 0.002 and BlindFireAnim.enabled and blind_take_w < 0.998:
			_apply_blind_base(skel, blind * (1.0 - blind_take_w))

		if captive:
			_apply_captive(skel)


		if not busy and crate_drill > 0.002:
			_apply_crate_body(skel, crate_drill)
		elif not busy and mortar_kneel > 0.002:
			_apply_mortar_kneel(skel, mortar_kneel)


		if not busy and atgm_w > 0.002 and atgm_ref != null:
			atgm_ref.pose_body(self, skel, atgm_w)


		if not busy and aid_w > 0.002 and aid_ref != null and aid_act == 1 and aid_take_w <= 0.002:
			aid_ref.pose_body(self, skel, aid_w, aid_act, aid_t)
		if not busy and throw_blend > 0.002 and throw_pickup > 0.002 and pickup_active:
			_apply_pickup_fold(skel, throw_blend, throw_pickup)
		elif not busy and salvage > 0.002:
			_apply_pickup_fold(skel, salvage, salvage_phase)
		if not busy and escort_reach > 0.002:
			var reach_at: = skel.global_transform.affine_inverse() * escort_touch_at
			var side: = signf(reach_at.x - skel.get_bone_global_pose(_hips).origin.x)
			for bone in _spine:
				_rotate_global(skel, bone, Vector3(0, 0, 1), 
					- deg_to_rad(18.0) * side * escort_reach / float(_spine.size()))
		if not busy and medic > 0.002:
			for bone in _spine:
				_rotate_global(skel, bone, PITCH_FWD_AXIS, 
					deg_to_rad(24.0) * medic / float(_spine.size()))


		if not busy and absf(hand_up_bend) > 0.002:
			for bone in _spine:
				_rotate_global(skel, bone, PITCH_FWD_AXIS, hand_up_bend / float(_spine.size()))





		if not busy and rescue_take > 0.002:
			_apply_rescue_take(skel, rescue_take)
		elif rescue_elbow[0] != Vector3.INF:
			rescue_elbow = [Vector3.INF, Vector3.INF]
		if not busy and drag > 0.002:






			if drag_take_w < 0.998:
				_fit_drag_body(skel, drag * (1.0 - drag_take_w))
		if not busy and stretcher_w > 0.002 and stretcher != null:
			_fit_stretcher_body(skel, stretcher_w)
		if not busy and barrow_w > 0.002 and barrow != null:
			_fit_barrow_body(skel, barrow_w)

		if not busy and limp_w * limp_draw > 0.002:
			_apply_limp_motion(skel, limp_w * limp_draw, delta)
		elif _lm_ready:
			_lm_ready = false
			limp_stance = 0.0


		if not busy and door_kick > 0.002:
			const DOOR_KICK: = preload("res://scripts/units/door_kick.gd")
			DOOR_KICK.apply(skel, door_kick_t, door_kick)



		if not busy:
			if _hunch > 0.002:
				_apply_hunch(skel, _hunch)
			var free: = 1.0 - _duck_hands_busy()
			_press_w = _press * free
			_guard_w = _guard * free
		if not busy and absf(lean) * (1.0 - cover_take_w) > 0.002:
			_apply_lean(skel, lean * (1.0 - cover_take_w))






		if not busy and defence > 0.002 and TrenchRuns.polish_on:
			_apply_defence(skel, defence * (1.0 - blind) * (1.0 - cover_take_w))
		if not busy and brace * (1.0 - cover_take_w) > 0.002:
			_apply_brace(skel, brace * (1.0 - cover_take_w))



		if not busy and (aim_blend * (1.0 - cover_take_w) > 0.002 or blind * (1.0 - blind_take_w) > 0.002)\
		and rpg_blend <= 0.002:
			_apply_aim(skel, aim_blend * (1.0 - cover_take_w))


		if not busy and cover_take_aim > 0.002:
			COVER_TAKE_POSE.aim(self, skel)

		if not busy and lip_take_aim > 0.002:
			LIP_POSE.aim(self, skel)

		if not busy and crouch_aim > 0.002:
			CROUCH_POSE.aim(self, skel)

		if not busy and rl_aim > 0.002:
			RIFLE_LOCO_POSE.aim(self, skel)



		if not busy and blind * (1.0 - blind_take_w) > 0.002:
			_apply_blind_hunch(skel, blind * (1.0 - blind_take_w) * (1.0 - SIDE_HUNCH_OFF * side_blind()))


		_recoil_weapon = Vector3.ZERO
		_recoil_angles = Vector3.ZERO
		var recoil_w: = aim_blend * (1.0 - cover_take_w) + cover_take_aim * (1.0 - cover_take_fire)


		recoil_w = minf(recoil_w + blind_take_w, 1.0)

		recoil_w = minf(recoil_w + lip_take_aim, 1.0)

		recoil_w = minf(recoil_w + crouch_aim, 1.0)

		recoil_w = minf(recoil_w + rl_aim, 1.0)
		if not busy and fire_recoil and recoil_w > 0.002 and blind * (1.0 - blind_take_w) <= 0.002\
		and rpg_blend <= 0.002:
			_apply_recoil(skel, recoil_w)














		if ( not busy or healing) and flinch > 0.002:
			_apply_flinch(skel, flinch)



		if ( not busy or healing) and (hit_j != Vector3.ZERO or hit_b != Vector3.ZERO):
			_apply_hit(skel, 1.0, not healing)



		if duck_w > 0.002:
			_apply_duck_body(skel, duck_w)

		if not busy and lip_take_w > 0.002:
			LIP_POSE.body(self, skel)

		if not busy and cqb_w > 0.002:
			CQB_POSE.body(self, skel)



		if not busy and run_cover_w > 0.002:
			RUN_COVER_POSE.body(self, skel)


		if not busy and carry2_w > 0.002:
			CARRY_BODY.body(self, skel)


		if not busy and plank_w > 0.002:
			PLANK_DUCK.body(self, skel)


		if not busy and rl_w > 0.002:
			RIFLE_LOCO_POSE.lock_feet(self, skel, delta)



		if not busy and wall_take_w > 0.002:
			_apply_wall_take_body(skel, delta)
		elif not busy and wall_back > 0.002:
			_apply_wall_back_body(skel, wall_back)
		elif _wl_at[0] != Vector3.INF or _wl_at[1] != Vector3.INF:
			_wl_at = [Vector3.INF, Vector3.INF]
			_wl_w = [0.0, 0.0]


		if blast_flail > 0.002:
			_apply_flail(skel, blast_flail)
		if blast_tuck > 0.002:
			_apply_tuck(skel, blast_tuck)
		if not busy and rise > 0.002:
			_apply_rise(skel, rise)


		_daze_w = 0.0 if busy else minf(stagger, _daze_w + delta / DazeMotion.ONSET)
		if _daze_w > 0.002:
			_apply_daze(skel, _daze_w * _daze_w * (3.0 - 2.0 * _daze_w))




		if (brush_edge or hull_walker) and brush_drift != Vector3.ZERO:
			_apply_brush_drift(skel)


		if SIGN_TAKE.on and (sign_kind != Sign.NONE or sign_sling > 0.0):
			if busy:
				sign_sling = 0.0
			else:
				SIGN_POSE.back(self, skel)




		if brawling:
			_update_kit(skel)
		else:
			_update_rifle(skel)

			if not busy and cover_take_w > 0.002:
				COVER_TAKE_POSE.rifle(self, skel)


			if not busy:
				_fit_to_weapon(skel)
			_update_kit(skel)
			_update_rpg(skel)


		if not busy and wall_back > 0.5:
			_wall_settle(skel)
		elif wall_back <= 0.01:
			_wall_extra = 0.0
		if thrown:






			if held > 0.002 and rise_take > 0.002:
				var pole: = HELD_ELBOW if held_arm == LEFT\
				else Vector3( - HELD_ELBOW.x, HELD_ELBOW.y, HELD_ELBOW.z)
				_solve_arm_to(skel, held_arm, skel.global_transform.affine_inverse() * held_at, 
					pole, held)


			if aid_w > 0.002 and aid_ref != null and aid_act == 2:
				aid_ref.pose_arms(self, skel, aid_w, aid_act, aid_t)
		elif brawling:




			_update_melee_weapon(skel)
		elif captive:



			pass
		elif lying:


			_apply_prone_arms(skel)
		elif vaulting:

			if VaultFinish.for_clip(vault_clip):
				VaultFinish.arms(self, skel, vault)
			else:
				_apply_vault_arms(skel, vault)
		elif riding:






			pass
		elif carry2_w > 0.002:


			if carry2_w < 0.998:
				_apply_carry(skel, 1.0 - carry2_w, 1.0 - carry2_w)
			CARRY_BODY.hands(self, skel)
		elif trench_traverse > 0.002:



			if trench_traverse < 0.998:
				if ladder > 0.002:
					_apply_ladder_arms(skel, ladder * (1.0 - trench_traverse))
				else:
					_apply_carry(skel, 1.0 - trench_traverse, 1.0 - trench_traverse)
			_apply_trench_arms(skel, trench_traverse)
		elif ladder > 0.002:

			if ladder < 0.998:
				_apply_carry(skel, 1.0 - ladder, 1.0 - ladder)
			_apply_ladder_arms(skel, ladder)
		elif sliding:


			_apply_carry(skel, 1.0, 1.0)
		elif gun_w > 0.002:



			if gun_stand and gun_w < 0.998:
				_apply_carry(skel, 1.0 - gun_w, 1.0 - gun_w)
			_apply_gun_arms(skel, gun_w)
		elif rpg_blend > 0.002 and rpg_stage != 0:



			var cr: = _rpg_carry_w(RIGHT)
			var cl: = _rpg_carry_w(LEFT)
			if cr > 0.002 or cl > 0.002:
				_apply_carry(skel, cr, cl)
			_apply_rpg(skel, rpg_blend)
		elif seated > 0.002:



			_apply_controller(skel, seated)
		elif aid_w > 0.002 and aid_ref != null and aid_act == 1 and aid_take_w > 0.002:


			aid_ref.take_props(self, skel, aid_t)
		elif aid_w > 0.002 and aid_ref != null and aid_act == 1:


			if aid_w < 0.998:
				_apply_carry(skel, 1.0 - aid_w, 1.0 - aid_w)
			aid_ref.pose_arms(self, skel, aid_w, aid_act, aid_t)
		elif rope_hands > 0.002:



			if rope_hands < 0.998:
				_apply_carry(skel, 1.0 - rope_hands, 1.0 - rope_hands)
		elif crate_drill > 0.002:



			if crate_drill < 0.998:
				_apply_carry(skel, 1.0 - crate_drill, 1.0 - crate_drill)
			_apply_crate_arms(skel, crate_drill)
		elif atgm_hands > 0.002 and atgm_ref != null:


			if atgm_hands < 0.998:
				_apply_carry(skel, 1.0 - atgm_hands, 1.0 - atgm_hands)
			atgm_ref.pose_arms(self, skel, atgm_hands)
		elif mortar_load > 0.002:







			if mortar_kneel > 0.002:
				_apply_mortar_rest(skel, mortar_kneel)
			_apply_mortar_load(skel, mortar_load)
		elif binos > 0.002 or mortar_sight > 0.002:



			if mortar_kneel > 0.002:
				_apply_mortar_rest(skel, mortar_kneel)
			if mortar_sight > 0.002:
				_apply_mortar_sight(skel, mortar_sight)
			if binos > 0.002:
				_apply_binos(skel, binos)
		elif mortar_kneel > 0.002:


			_apply_mortar_rest(skel, mortar_kneel)
		elif dig > 0.002:
			_apply_dig(skel, dig)
		elif ride_rope > 0.002:







			_apply_rope_arms(skel, ride_rope)
		elif stretcher_w > 0.002 and stretcher != null and _stretcher_hands():
			_apply_stretcher_arms(skel, stretcher_w)
		elif barrow_w > 0.002 and barrow != null:
			_apply_barrow_arms(skel, barrow_w)
		elif drag_take_w * drag_arms > 0.002:



			if drag_take_w * drag_arms < 0.998:
				if drag > 0.002:
					_apply_drag(skel, drag * clampf(drag_reach, 0.0, 1.0) * (1.0 - drag_take_w * drag_arms))
				else:
					_apply_carry(skel, 1.0 - drag_take_w * drag_arms, 1.0 - drag_take_w * drag_arms)
			if not drag_strap.is_empty():
				DRAG_POSE.strap(self, skel)
		elif drag > 0.002:
			_apply_drag(skel, drag * clampf(drag_reach, 0.0, 1.0))
		elif medic > 0.002:
			_apply_medic(skel, medic)
		elif plant_w > 0.002:
			_apply_plant(skel, plant_w)
		elif throw_blend > 0.002:




			if BodyTempo.joins_on and throw_blend < 0.998:
				_apply_carry(skel, 1.0 - throw_blend, 1.0 - throw_blend)
			if throw_clip != null and not pickup_active:




				_apply_throw_take(skel, throw_blend)
			else:
				_apply_throw(skel, throw_blend)
		elif salvage > 0.002:


			_apply_pickup_reach(skel, salvage)
		else:
			_arms_free = true




			var sign_off: = sign_blend if not SIGN_TAKE.on or _sign_five else 0.0
			var free_r: = sign_off if _sign_arm == RIGHT else 0.0
			var free_l: = maxf(escort_touch, maxf(_one_handed(), 
				sign_off if _sign_arm == LEFT else 0.0))

			if idle_arms > 0.002:
				free_r = maxf(free_r, idle_arms)
				free_l = maxf(free_l, idle_arms)


			if dive_hold > 0.002:
				free_r *= 1.0 - dive_hold
				free_l *= 1.0 - dive_hold



			var kt: = 1.0 - cover_take_w
			if kt > 0.002:
				_apply_carry(skel, (1.0 - free_r) * melee_regrip * kt, 
					(1.0 - free_l) * melee_regrip * kt)
			if cover_take_w > 0.002:
				COVER_TAKE_POSE.hands(self, skel)



			if wall_brush > 0.002:
				_solve_arm_to(skel, LEFT, 
					skel.global_transform.affine_inverse() * brush_at, 
					BRUSH_ELBOW, wall_brush)
				if brush_edge:
					_crawl_hand_flat(skel, LEFT, EDGE_FINGERS.normalized(), 
						Vector3(-1.0, 0.0, 0.0), wall_brush)
			if escort_touch > 0.002:
				_solve_arm_to(skel, LEFT, 
					skel.global_transform.affine_inverse() * escort_touch_at, 
					Vector3(0.8, -0.25, 0.15), escort_touch)


			if hull_hand > 0.002:
				_apply_hull_hand(skel, hull_hand)



		if _duck_arm_w > 0.002:
			_apply_duck_arm(skel, _duck_arm_w)


		if _daze_hand_w > 0.002:
			_apply_daze_hand(skel, _daze_hand_w)



		if _arms_free and _guard_w > 0.002:
			_apply_guard(skel, _guard_w)
		elif _arms_free and _press_w > 0.002:
			_apply_press(skel, _press_w)



		if not busy and wall_back > 0.002:
			_apply_wall_back_hand(skel, wall_back)



		if not busy and hand_up > 0.002:
			_solve_arm_to(skel, LEFT, skel.global_transform.affine_inverse() * hand_up_at, 
				HAND_UP_ELBOW, hand_up)





		if SIGN_TAKE.on and not sliding and not lying\
		and (sign_kind != Sign.NONE or (sign_man != null and SIGN_POSE.showing(self))):
			SIGN_POSE.arms(self, skel)
		if not sliding and not lying and escort_touch < 0.01 and sign_blend > 0.002\
		and sign_kind != Sign.NONE and sign_kind < SIGN_TAKE.FIRST and not SIGN_TAKE.has(sign_kind):
			_apply_sign(skel, sign_blend)



		if hatch_reach > 0.002:
			var side_r: = 1.0 if hatch_reach_arm == LEFT else -1.0
			_solve_arm_to(skel, hatch_reach_arm, 
				skel.global_transform.affine_inverse() * hatch_reach_at, 
				Vector3(HATCH_REACH_ELBOW.x * side_r, HATCH_REACH_ELBOW.y, HATCH_REACH_ELBOW.z), 
				hatch_reach)


	if idle_w > 0.002 and idle_ref != null:
		IDLE_POSE.prop(self, skel)


	if hurt_ref != null and hurt_ref.capture_due:
		HURT_POSE.capture(self, skel)
	_publish(skel)






func _publish(skel: Skeleton3D) -> void :
	if _hand[1] >= 0:
		throw_hand_world = skel.global_transform\
		* skel.get_bone_global_pose(_hand[1]).origin

	if throw_clip != null and throw_clip.key == "door" and _hand[0] >= 0:
		throw_hand_world = skel.global_transform * skel.get_bone_global_pose(_hand[0]).origin






	for i in 2:
		if _hand[i] >= 0:
			var hp: = skel.get_bone_global_pose(_hand[i])
			hand_world[i] = skel.global_transform * hp.origin
			hand_grip[i] = skel.global_transform * (hp.origin + hp.basis.y.normalized() * HAND_GRIP_LEN)
	if held_nade != null and _hand[1] >= 0:
		held_nade.global_transform = Transform3D(
			(skel.global_transform.basis * skel.get_bone_global_pose(_hand[1]).basis).orthonormalized(), hand_grip[1])
	if publish_feet:
		for i in mini(2, _legs.size()):
			foot_world[i] = skel.global_transform\
			* skel.get_bone_global_pose(_legs[i].ankle).origin
		if _head >= 0:


			var turn: = skel.get_bone_global_pose(_head).basis\
			* skel.get_bone_global_rest(_head).basis.inverse()
			var f: = skel.global_transform.basis * (turn * Vector3(0.0, 0.0, 1.0))
			head_fwd_world = Vector3(f.x, 0.0, f.z).normalized()

	shoulders_ready = downed > 0.002 or drag > 0.002 or escort_contact_requested\
	or brush_requested or hand_up_requested or hull_walker
	if shoulders_ready:
		wound_local = skel.get_bone_global_pose(_spine[-1]).origin
		for i in 2:
			if _arm_up[i] >= 0:
				shoulder_local[i] = skel.get_bone_global_pose(_arm_up[i]).origin
	if _head >= 0:
		head_local = skel.get_bone_global_pose(_head).origin









	if crate_drill > 0.002:
		for i in mini(2, _legs.size()):
			crate_knee_local[i] = skel.get_bone_global_pose(_legs[i].knee).origin
			crate_ankle_local[i] = skel.get_bone_global_pose(_legs[i].ankle).origin
			crate_leg_side[i] = float(_legs[i].side)
	if _hips >= 0:
		hips_local = skel.get_bone_global_pose(_hips).origin




		hips_world = skel.global_transform * hips_local
		if _head >= 0:
			head_world = skel.global_transform * head_local
		if record_drawn:
			var shown: = skel.get_global_transform_interpolated()
			hips_drawn = shown * hips_local
			head_drawn = shown * head_local
			for i in 2:
				if _hand[i] >= 0:
					hands_drawn[i] = shown * skel.get_bone_global_pose(_hand[i]).origin
			for i in mini(2, _legs.size()):
				knees_drawn[i] = shown * skel.get_bone_global_pose(_legs[i].knee).origin
				feet_drawn[i] = shown * skel.get_bone_global_pose(_legs[i].ankle).origin
		if not _spine.is_empty():






			var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).basis
			chest_bend = - asin(clampf((chest * FWD).y, -1.0, 1.0))
	low_world_y = _lowest(skel)




func _apply_crouch(skel: Skeleton3D, w: float) -> void :

	var targets: Array[Vector3] = []
	var bases: Array[Basis] = []
	for leg in _legs:
		var g: = skel.get_bone_global_pose(leg.ankle)
		targets.append(g.origin)
		bases.append(g.basis)


	if _hips >= 0:
		var hp: = skel.get_bone_global_pose(_hips)
		hp.origin.y -= HIP_DROP * w
		hp.basis = Basis(PITCH_FWD_AXIS, HIP_PITCH * w) * hp.basis
		skel.set_bone_global_pose(_hips, hp)


	for i in _legs.size():
		_solve_leg(skel, _legs[i], targets[i])
		var fp: = skel.get_bone_global_pose(_legs[i].ankle)
		fp.basis = bases[i]
		skel.set_bone_global_pose(_legs[i].ankle, fp)


	if _spine.size() >= 2:
		_rotate_global(skel, _spine[0], PITCH_FWD_AXIS, - HIP_PITCH * 0.45 * w)
		_rotate_global(skel, _spine[_spine.size() - 1], PITCH_FWD_AXIS, - HIP_PITCH * 0.3 * w)


func _solve_leg(skel: Skeleton3D, leg: Dictionary, target: Vector3, knee_forward: Vector3 = FWD) -> void :
	var a: Vector3 = skel.get_bone_global_pose(leg.hip).origin
	var l1: float = leg.l1
	var l2: float = leg.l2

	var to_t: = target - a
	var dist: = clampf(to_t.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.01)
	if to_t.length_squared() < 1e-06:
		return
	var dir: = to_t.normalized()


	var along: = (dist * dist + l1 * l1 - l2 * l2) / (2.0 * dist)
	var lift: = sqrt(maxf(l1 * l1 - along * along, 0.0))


	var pole: = knee_forward - dir * knee_forward.dot(dir)
	if pole.length_squared() < 1e-05:
		pole = Vector3(0, 1, 0) - dir * dir.y
	pole = pole.normalized()

	var knee: = a + dir * along + pole * lift

	var cur_knee: = skel.get_bone_global_pose(leg.knee).origin
	_aim_segment(skel, leg.hip, a, cur_knee, knee)

	var cur_ankle: = skel.get_bone_global_pose(leg.ankle).origin
	_aim_segment(skel, leg.knee, knee, cur_ankle, target)















func _apply_seated(skel: Skeleton3D, w: float) -> void :
	if _hips < 0:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE


	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin.y = lerpf(hp.origin.y, SEAT_HIP * u, w)


	hp.basis = Basis(PITCH_FWD_AXIS, - deg_to_rad(16.0) * w) * hp.basis
	skel.set_bone_global_pose(_hips, hp)





	for leg in _legs:
		var cur: = skel.get_bone_global_pose(leg.ankle)
		var want: = Vector3(cur.origin.x, SEAT_FOOT_Y * u, SEAT_FOOT_FWD * u)
		_solve_leg(skel, leg, cur.origin.lerp(want, w))


		var fp: = skel.get_bone_global_pose(leg.ankle)
		fp.basis = fp.basis.slerp(Basis.IDENTITY, w * 0.7)
		skel.set_bone_global_pose(leg.ankle, fp)


	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, SEAT_SPINE * w)
	if _neck >= 0:
		_rotate_global(skel, _neck, PITCH_FWD_AXIS, SEAT_HEAD * 0.4 * w)
	if _head >= 0:
		_rotate_global(skel, _head, PITCH_FWD_AXIS, SEAT_HEAD * w)


























const GUN_HIP: = 0.47
const GUN_FOOT_FWD: = 0.38
const GUN_FOOT_Y: = 0.07
const GUN_FOOT_SPREAD: = 0.17
const GUN_LEAN: = deg_to_rad(17.0)




const GUN_STAND_LEAN: = deg_to_rad(5.0)




const GUN_STAND_HOLD: = 0.5


const GUN_STAND_KNEE: = 0.04
const GUN_STAND_FOOT: = Vector3(0.13, 0.0, 0.07)
const GUN_DIP_LEAN: = 0.35
const GUN_HOLD: = 0.36
const GUN_REACH_MAX: = deg_to_rad(32.0)
const GUN_TWIST: = 0.6
const GUN_TWIST_MAX: = deg_to_rad(40.0)
const GUN_HEAD_MAX: = deg_to_rad(70.0)

const GUN_ELBOW: = Vector3(0.75, -0.6, -0.15)

const GUN_SHAKE_DEG: = 1.6

var _gun_square: Array[int] = []
var _gun_square_found: = false





func _gun_square_bones(skel: Skeleton3D) -> Array[int]:
	if not _gun_square_found:
		_gun_square_found = true
		for b in _spine:
			_gun_square.append(b)
		for b in [_neck, _head, skel.find_bone("LeftShoulder"), skel.find_bone("RightShoulder")]:
			if b >= 0:
				_gun_square.append(b)
	return _gun_square


func _apply_gun_seat(skel: Skeleton3D, w: float) -> void :
	if _hips < 0:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE



	if gun_stand:
		if crouch > 0.002:
			_apply_crouch(skel, crouch)





		var hr: = skel.get_bone_global_rest(_hips)
		var hp: = skel.get_bone_global_pose(_hips)
		var hy: = minf(hp.origin.y, hr.origin.y - GUN_STAND_KNEE * u)
		skel.set_bone_global_pose(_hips, hp.interpolate_with(
			Transform3D(hr.basis, Vector3(hr.origin.x, hy, hr.origin.z)), w))
		for b in _gun_square_bones(skel):
			var r0: = skel.get_bone_rest(b).basis.get_rotation_quaternion()
			skel.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b).slerp(r0, w))

		for i in _legs.size():
			var leg: Dictionary = _legs[i]
			var cur: = skel.get_bone_global_pose(leg.ankle)
			var side: = 1.0 if cur.origin.x >= 0.0 else -1.0
			var ay: float = skel.get_bone_global_rest(leg.ankle).origin.y
			var want: = Vector3(side * GUN_STAND_FOOT.x * u, ay, side * GUN_STAND_FOOT.z * u)
			_solve_leg(skel, leg, cur.origin.lerp(want, w))
			var fp: = skel.get_bone_global_pose(leg.ankle)
			fp.basis = fp.basis.slerp(Basis.IDENTITY, w * 0.7)
			skel.set_bone_global_pose(leg.ankle, fp)
		_gun_upper(skel, w, u)
		return


	var hr: = skel.get_bone_global_rest(_hips)
	var hp: = skel.get_bone_global_pose(_hips)

	var fit: = seat_fit.x > 0.0
	skel.set_bone_global_pose(_hips, hp.interpolate_with(
		Transform3D(hr.basis, Vector3(hr.origin.x, (seat_fit.x if fit else GUN_HIP) * u, hr.origin.z)), w))
	for b in _gun_square_bones(skel):
		var r: = skel.get_bone_rest(b).basis.get_rotation_quaternion()
		skel.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b).slerp(r, w))
	for i in _legs.size():
		var leg: Dictionary = _legs[i]
		var cur: = skel.get_bone_global_pose(leg.ankle)

		var side: = 1.0 if cur.origin.x >= 0.0 else -1.0
		var want: = Vector3(side * GUN_FOOT_SPREAD * u, (seat_fit.z if fit else GUN_FOOT_Y) * u, 
			(seat_fit.y if fit else GUN_FOOT_FWD) * u)
		_solve_leg(skel, leg, cur.origin.lerp(want, w))
		var fp: = skel.get_bone_global_pose(leg.ankle)
		fp.basis = fp.basis.slerp(Basis.IDENTITY, w * 0.7)
		skel.set_bone_global_pose(leg.ankle, fp)
	_gun_upper(skel, w, u)






func _gun_upper(skel: Skeleton3D, w: float, u: float) -> void :
	if _spine.is_empty():
		return


	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).origin
	var yaw: = 0.0
	var dip: = 0.0
	if gun_look != Vector3.INF:
		var to: = gun_look - chest
		yaw = atan2(to.x, to.z)
		dip = atan2( - to.y, Vector2(to.x, to.z).length())
	var n: = float(_spine.size())
	var lean: = ((GUN_STAND_LEAN if gun_stand else (seat_fit.w if seat_fit.x > 0.0 else GUN_LEAN))
		+ clampf(dip, 0.0, deg_to_rad(60.0)) * GUN_DIP_LEAN) * w
	var twist: = clampf(yaw * GUN_TWIST, - GUN_TWIST_MAX, GUN_TWIST_MAX) * w
	for b in _spine:
		_rotate_global(skel, b, PITCH_FWD_AXIS, lean / n)
		_rotate_global(skel, b, Vector3.UP, twist / n)

	if gun_grips[0] != Vector3.INF and gun_grips[1] != Vector3.INF\
	and _arm_up[LEFT] >= 0 and _arm_up[RIGHT] >= 0:
		var hands: Vector3 = (gun_grips[0] + gun_grips[1]) * 0.5
		var sh: = (skel.get_bone_global_pose(_arm_up[LEFT]).origin
			+ skel.get_bone_global_pose(_arm_up[RIGHT]).origin) * 0.5
		var to_h: = Vector3(hands.x - sh.x, 0.0, hands.z - sh.z)
		var over: = to_h.length() - (GUN_STAND_HOLD if gun_stand else GUN_HOLD) * u
		if over > 0.0:


			var lever: = 0.0
			for b in _spine:
				lever += sh.distance_to(skel.get_bone_global_pose(b).origin)
			lever = maxf(lever / n, 0.05 * u)
			var ang: = minf(asin(minf(over / lever, 1.0)), GUN_REACH_MAX) * w
			var axis: = Vector3.UP.cross(to_h.normalized())
			for b in _spine:
				_rotate_global(skel, b, axis, ang / n)

	if gun_shake > 0.01:
		var k: = deg_to_rad(GUN_SHAKE_DEG) * gun_shake * w
		var top: = _spine[_spine.size() - 1]
		_rotate_global(skel, top, PITCH_FWD_AXIS, sin(_t * 71.0) * k)
		_rotate_global(skel, top, Vector3.UP, sin(_t * 53.0 + 1.3) * k * 0.6)
	if _head >= 0:
		var rest: = clampf(yaw - twist, - GUN_HEAD_MAX, GUN_HEAD_MAX) * w
		if _neck >= 0:
			_rotate_global(skel, _neck, Vector3.UP, rest * 0.45)
		_rotate_global(skel, _head, Vector3.UP, rest * 0.55)


		var nod: = clampf(dip - lean / maxf(w, 0.01) * 0.5, -0.35, 0.9) * w
		if _neck >= 0:
			_rotate_global(skel, _neck, PITCH_FWD_AXIS, nod * 0.35)
		_rotate_global(skel, _head, PITCH_FWD_AXIS, nod * 0.55)





var gun_reach: = 0.0


func _apply_gun_arms(skel: Skeleton3D, w: float) -> void :
	gun_reach = 0.0
	for i in 2:
		var g: Vector3 = gun_grips[i]
		if g == Vector3.INF:
			continue
		if _arm_up[i] >= 0:
			var sh: = skel.get_bone_global_pose(_arm_up[i]).origin
			gun_reach = maxf(gun_reach, (sh.distance_to(g) - _arm_len) * Soldier.MODEL_SCALE)
		var side: = 1.0 if i == LEFT else -1.0
		_solve_arm_to(skel, i, g, Vector3(GUN_ELBOW.x * side, GUN_ELBOW.y, GUN_ELBOW.z), w)














func _apply_ragdoll(skel: Skeleton3D) -> void :



	if not is_instance_valid(ragdoll_body) or ragdoll <= 0.002:
		return



	if not ragdoll_body.active:
		return
	ragdoll_body.weight = ragdoll
	ragdoll_body.write(skel)








func _apply_rise_take(skel: Skeleton3D, w: float) -> void :
	if rise_clip == null:
		return
	if rise_clip != _rise_bones_for:
		_rise_bones_for = rise_clip
		_rise_bones.clear()
		for name in rise_clip.tracks:
			_rise_bones[name] = skel.find_bone(name)
	rise_clip.apply(skel, rise_phase, w, _rise_bones, rise_unyaw)


func _apply_ride(skel: Skeleton3D, w: float) -> void :
	if ride_clip == null:
		return





	if ride_clip != _ride_bones_for:
		_ride_bones_for = ride_clip
		_ride_bones.clear()
		for name in ride_clip.tracks:
			_ride_bones[name] = skel.find_bone(name)
	ride_clip.apply(skel, ride_phase, w, _ride_bones)



func _apply_throw_take(skel: Skeleton3D, w: float) -> void :
	if throw_clip == null:
		return
	if throw_clip != _throw_bones_for:
		_throw_bones_for = throw_clip
		_throw_bones.clear()
		for name in throw_clip.tracks:
			_throw_bones[name] = skel.find_bone(name)
	throw_clip.apply(skel, throw_phase, w, _throw_bones)



func _apply_dive(skel: Skeleton3D, w: float) -> void :
	if dive_clip == null:
		return
	if dive_clip != _dive_bones_for:
		_dive_bones_for = dive_clip
		_dive_bones.clear()
		for name in dive_clip.tracks:
			_dive_bones[name] = skel.find_bone(name)
	dive_clip.apply(skel, dive_phase, w, _dive_bones)
















func _apply_ride_seat(skel: Skeleton3D, w: float) -> void :
	if _hips < 0:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE

	var fit: = seat_fit.x > 0.0
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin.y = lerpf(hp.origin.y, (seat_fit.x if fit else RIDE_HIP) * u, w)
	hp.basis = Basis(PITCH_FWD_AXIS, - (seat_fit.w if fit else RIDE_LEAN) * w) * hp.basis
	skel.set_bone_global_pose(_hips, hp)

	for leg in _legs:
		var cur: = skel.get_bone_global_pose(leg.ankle)


		var want: = Vector3(cur.origin.x, (seat_fit.z if fit else RIDE_FOOT_Y) * u, 
			(seat_fit.y if fit else RIDE_FOOT_FWD) * u)
		_solve_leg(skel, leg, cur.origin.lerp(want, w))
		var fp: = skel.get_bone_global_pose(leg.ankle)
		fp.basis = fp.basis.slerp(Basis.IDENTITY, w * 0.7)
		skel.set_bone_global_pose(leg.ankle, fp)














func _apply_ride_kneel(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _legs.size() < 2:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin.y = lerpf(hp.origin.y, KNEEL_HIP * u, w)
	hp.basis = Basis(PITCH_FWD_AXIS, KNEEL_LEAN * w) * hp.basis
	skel.set_bone_global_pose(_hips, hp)

	for i in _legs.size():
		var leg: Dictionary = _legs[i]
		var cur: = skel.get_bone_global_pose(leg.ankle)


		var z: float = KNEEL_DOWN_Z if i == 0 else KNEEL_UP_Z
		var want: = Vector3(cur.origin.x, KNEEL_FOOT_Y * u, z * u)
		_solve_leg(skel, leg, cur.origin.lerp(want, w))
		var fp: = skel.get_bone_global_pose(leg.ankle)
		fp.basis = fp.basis.slerp(Basis.IDENTITY, w * 0.6)
		skel.set_bone_global_pose(leg.ankle, fp)



func _apply_ride_rope(skel: Skeleton3D, w: float) -> void :
	if _hips < 0:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin.y = lerpf(hp.origin.y, ROPE_HIP * u, w)
	hp.basis = Basis(PITCH_FWD_AXIS, - ROPE_LEAN * w) * hp.basis
	skel.set_bone_global_pose(_hips, hp)
	for leg in _legs:
		var cur: = skel.get_bone_global_pose(leg.ankle)


		var want: = Vector3(cur.origin.x * 0.35, ROPE_FOOT_Y * u, ROPE_FOOT_Z * u)
		_solve_leg(skel, leg, cur.origin.lerp(want, w))
		var fp: = skel.get_bone_global_pose(leg.ankle)
		fp.basis = fp.basis.slerp(Basis.IDENTITY, w * 0.6)
		skel.set_bone_global_pose(leg.ankle, fp)




func _apply_rope_arms(skel: Skeleton3D, w: float) -> void :
	var u: = 1.0 / Soldier.MODEL_SCALE
	for arm in _arm_up.size():
		var target: Vector3 = (ROPE_HAND_HI if arm == 0 else ROPE_HAND_LO) * u
		var pole: = Vector3(-1.0 if arm == 0 else 1.0, 0.2, -0.3)
		_solve_arm_to(skel, arm, target, pole, w)






func _apply_controller(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var u: = 1.0 / Soldier.MODEL_SCALE
	var pad_at: Vector3 = chest.origin + chest.basis * (PAD_OUT * u)




	var pad_basis: = Basis(Vector3(1, 0, 0), PAD_TILT)

	for i in 2:




		var side: = 1.0 if i == LEFT else -1.0
		var elbow: Vector3 = chest.origin + chest.basis\
		* Vector3(PAD_ELBOW.x * side * u, PAD_ELBOW.y * u, PAD_ELBOW.z * u)

		var grip: Vector3 = pad_at + pad_basis\
		* Vector3(Soldier.PAD_W * 0.58 * side * u, -0.02 * u, 0.02 * u)
		_place_arm(skel, i, elbow, grip, w)

	if controller_node != null and is_instance_valid(controller_node):
		controller_node.transform = Transform3D(pad_basis, pad_at)



func _aim_segment(skel: Skeleton3D, bone: int, origin: Vector3, have: Vector3, want: Vector3) -> void :
	var v0: = have - origin
	var v1: = want - origin
	if v0.length_squared() < 1e-08 or v1.length_squared() < 1e-08:
		return
	var q: = Quaternion(v0.normalized(), v1.normalized())
	var gp: = skel.get_bone_global_pose(bone)
	gp.basis = Basis(q) * gp.basis
	skel.set_bone_global_pose(bone, gp)




func _apply_downed(skel: Skeleton3D, w: float, lw: = 0.0) -> void :


	var bw: = w * (1.0 - lw)
	var ww: = bw * writhe



	if _lie_nat > 0.002:
		ww *= lerpf(1.0, lie_in, _lie_nat)
	var cx: = _wact_across if _lie_nat > 0.5 else Vector3(1, 0, 0)
	var cz: = _wact_front if _lie_nat > 0.5 else Vector3(0, 0, 1)
	var bw0: = bw
	bw *= 1.0 - _lie_nat




	_rotate_global(skel, _hips, Vector3(1, 0, 0), deg_to_rad(-4.0) * bw)
	for i in _spine.size():
		_rotate_global(skel, _spine[i], Vector3(1, 0, 0), deg_to_rad(1.5) * bw)



	_rotate_global(skel, _legs[0].hip, Vector3(1, 0, 0), deg_to_rad(-3.0) * bw)
	_rotate_global(skel, _legs[0].knee, Vector3(1, 0, 0), deg_to_rad(11.0) * bw)
	_rotate_global(skel, _legs[0].hip, Vector3(0, 0, 1), deg_to_rad(8.0) * bw)
	_rotate_global(skel, _legs[1].hip, Vector3(1, 0, 0), deg_to_rad(-1.5) * bw)
	_rotate_global(skel, _legs[1].knee, Vector3(1, 0, 0), deg_to_rad(5.0) * bw)
	for i in 2:
		var sd: = 1.0 if i == 0 else -1.0
		_rotate_global(skel, _arm_up[i], Vector3(0, 0, 1), deg_to_rad(46.0) * sd * bw)
		_rotate_global(skel, _arm_up[i], Vector3(1, 0, 0), deg_to_rad(10.0) * bw)
		_rotate_global(skel, _arm_lo[i], Vector3(1, 0, 0), deg_to_rad(-24.0) * bw)
















	bw = bw0
	if cpr > 0.002 and not _spine.is_empty():
		var cw: = w * cpr
		var pu: = cpr_beat


		for i in _spine.size():
			var share: = (float(i) + 1.0) / float(_spine.size())
			_rotate_global(skel, _spine[i], cx, 
				deg_to_rad( - CPR_CHEST) * pu * cw * share / float(_spine.size()))
		_rotate_global(skel, _neck, cx, deg_to_rad(CPR_HEAD) * pu * cw)
		for i in 2:
			var sd: = 1.0 if i == 0 else -1.0
			_rotate_global(skel, _arm_up[i], cz, 
				deg_to_rad(CPR_ARM) * sd * pu * cw)
			_rotate_global(skel, _arm_lo[i], cx, 
				deg_to_rad( - CPR_ARM * 0.7) * pu * cw)




	_wound_body(skel, ww * (1.0 - hurt_quiet))






func _wound_advance(face: float) -> void :
	var dt: = 0.0 if _wact_clock < 0.0 else clampf(_t - _wact_clock, 0.0, 0.25)
	_wact_clock = _t
	var down: = face < -0.45

	_wact_t += dt * lerpf(0.72, 1.0, wound_vigour)
	var wrong_way: = _wact >= 0 and (down != (_wact >= WoundAct.D_REST))
	if _wact >= 0 and _wact_t < _wact_len and not wrong_way:
		return
	_wact_prev = -1 if (_wact < 0 or wrong_way) else _wact
	_wact_prev_len = _wact_len
	_wact_prev_side = _wact_side
	_wact_slot += 1
	_wact = _wound_deal(down)
	_wact_len = lerpf(WOUND_LEN.x, WOUND_LEN.y, _wound_hash(_wact_slot * 3 + 1))
	_wact_side = 1.0 if _wound_hash(_wact_slot * 5 + 2) < 0.5 else -1.0

	_wact_t = 0.0




func _wound_hash(n: int) -> float:
	return float(absi(hash(n * 7919 + int(writhe_phase * 100003.0))) % 10007) / 10007.0


func _wound_deal(down: bool) -> int:
	if wound_treated:
		return WoundAct.D_REST if down else WoundAct.REST
	var table: Array = WOUND_DEAL_DOWN if down else WOUND_DEAL_UP
	var spent: = 1.0 - clampf(wound_vigour, 0.0, 1.0)
	var total: = 0.0
	var weights: Array[float] = []
	for row in table:
		var act: int = row[0]
		var wt: = lerpf(float(row[1]), float(row[2]), spent)

		if act == _wact_prev or (act == WoundAct.LEG and wound_leg < 0):
			wt = 0.0
		weights.append(wt)
		total += wt
	var pick: = _wound_hash(_wact_slot) * total
	for k in table.size():
		pick -= weights[k]
		if pick <= 0.0 and weights[k] > 0.0:
			return int(table[k][0])
	return int(table[0][0])



func wound_act_name() -> String:
	if _wact < 0 or _wact >= WOUND_ACT_NAMES.size():
		return "-"
	return WOUND_ACT_NAMES[_wact]



func _wound_mix() -> Vector2:


	var a_now: = smoothstep(0.0, WOUND_FADE, _wact_t)
	var a_prev: = 0.0
	if _wact_prev >= 0:
		a_prev = 1.0 - a_now
	return Vector2(a_now, a_prev)





func _wound_body(skel: Skeleton3D, w: float) -> void :
	var g: = skel.global_transform
	var up_s: = (g.basis.inverse() * Vector3.UP).normalized()
	_wact_face = 1.0 if up_s.z >= -0.45 else -1.0
	_wact_up = up_s
	_wact_long = Vector3(0, 1, 0)
	_wact_across = Vector3(1, 0, 0)
	_wact_front = Vector3(0, 0, 1)
	if _lie_nat > 0.5 and _hips >= 0:

		var dev: = (skel.get_bone_global_pose(_hips).basis
			* skel.get_bone_global_rest(_hips).basis.inverse()).orthonormalized()
		_wact_long = (dev * Vector3.UP).normalized()
		_wact_across = (dev * Vector3(1, 0, 0)).normalized()
		_wact_front = (dev * FWD).normalized()
		_wact_face = 1.0 if _wact_front.dot(up_s) >= -0.45 else -1.0





		if lie_line_on and _head >= 0:
			var line: = skel.get_bone_global_pose(_head).origin - skel.get_bone_global_pose(_hips).origin
			if line.length_squared() > 1e-06:
				_wact_long = line.normalized()
	_wact_lift = _wact_long.cross(up_s)
	_wact_lift = _wact_lift.normalized() if _wact_lift.length_squared() > 0.0001 else _wact_across





	if HURT_POSE.acts_off or hurt_quiet >= 0.999:
		_wact_w = 0.0
		return



	var prev_clock: = _wact_clock
	_wound_advance(up_s.z)
	var edt: = 0.0 if prev_clock < 0.0 else clampf(_t - prev_clock, 0.0, 0.25)
	_wound_free = move_toward(_wound_free, 0.0 if wound_held else 1.0, edt / WOUND_HELD_EASE)
	_wact_w = w * (1.0 - clampf(cpr * 4.0, 0.0, 1.0)) * (1.0 - clampf(tow_upper, 0.0, 1.0))\
	* (1.0 - clampf(on_bed, 0.0, 1.0)) * _wound_free
	if _wact_w <= 0.002:
		return
	var mix: = _wound_mix()
	if mix.y > 0.002:
		_wound_act_body(skel, _wact_prev, mix.y * _wact_w, _wact_prev_len + _wact_t, _wact_prev_side)
	if mix.x > 0.002:
		_wound_act_body(skel, _wact, mix.x * _wact_w, _wact_t, _wact_side)


func _wound_act_body(skel: Skeleton3D, act: int, w: float, t: float, side: float) -> void :
	var vig: = lerpf(0.55, 1.0, clampf(wound_vigour, 0.0, 1.0))

	var br: = sin(t * TAU * lerpf(0.42, 0.3, vig)) * deg_to_rad(1.6) * w
	for i in range(1, _spine.size()):
		_rotate_global(skel, _spine[i], _wact_lift, br * 0.5)
	match act:
		WoundAct.REST:
			_whead(skel, 4.0, 34.0 * side + 6.0 * sin(t * 0.35), w)
			_wflex(skel, 0 if side > 0.0 else 1, 12.0, w)
		WoundAct.CLUTCH:
			var rock: = sin(t * 2.4) * 7.0 * vig
			_rotate_global(skel, _hips, _wact_long, deg_to_rad(rock) * w)
			_wflex(skel, 0, 30.0, w)
			_wflex(skel, 1, 22.0, w)
			_whead(skel, 24.0 + 6.0 * sin(t * 1.3), 6.0 * sin(t * 0.8), w)
			_wspine(skel, 8.0, w)
		WoundAct.LEG:
			var leg: = clampi(wound_leg, 0, 1)
			_wflex(skel, leg, 46.0, w)
			_wflex(skel, 1 - leg, 8.0, w)
			_whead(skel, 26.0, 12.0 * (1.0 if leg == 0 else -1.0), w)
			_wspine(skel, 14.0 + 3.0 * sin(t * 1.9), w)
			_rotate_global(skel, _hips, _wact_long, deg_to_rad(sin(t * 2.1) * 5.0 * vig) * w)
		WoundAct.CALL:
			_whead(skel, 18.0, 22.0 * side, w)
			_wspine(skel, 7.0, w)
			_wflex(skel, 0 if side < 0.0 else 1, 16.0, w)
		WoundAct.PROP:


			var up: = smoothstep(0.2, 1.6, t) * vig
			_wspine(skel, 36.0 * up, w)
			_whead(skel, -8.0 * up + 10.0, 32.0 * sin(t * 0.7) * up, w)
			_wflex(skel, 0, 20.0, w)
			_wflex(skel, 1, 14.0, w)
		WoundAct.CURL:
			var roll: = smoothstep(0.0, 1.2, t) * 52.0
			_rotate_global(skel, _hips, _wact_long, deg_to_rad(roll * side) * w)
			_wflex(skel, 0, 52.0, w)
			_wflex(skel, 1, 46.0, w)
			_wspine(skel, 14.0, w)
			_whead(skel, 22.0, 0.0, w)
		WoundAct.SPASM:

			var p: = pow(maxf(sin(t * PI / 1.3), 0.0), 6.0)
			_wflex(skel, 0, 26.0 + 22.0 * p, w)
			_wflex(skel, 1, 20.0 + 26.0 * p, w)
			_wspine(skel, 6.0 - 6.0 * p, w)
			_whead(skel, 16.0 - 12.0 * p, 8.0 * side * p, w)
			_rotate_global(skel, _hips, _wact_long, deg_to_rad(9.0 * side * p) * w)
		WoundAct.LOOK:
			_whead(skel, 20.0, 44.0 * sin(t * 0.85 + side), w)
			_wspine(skel, 6.0, w)
			_wflex(skel, 0 if side > 0.0 else 1, 18.0, w)
		WoundAct.D_REST:

			_whead(skel, 2.0, 72.0 * side, w)
		WoundAct.D_PUSH:
			var up: = smoothstep(0.3, 1.8, t) * vig * (1.0 - smoothstep(0.62, 0.78, t / maxf(_wact_len, 0.1)))
			var shake: = sin(t * 52.0) * 1.2 * up
			_wspine(skel, (24.0 + shake) * up, w)
			_whead(skel, 20.0 * up + 6.0, 0.0, w)
		WoundAct.D_REACH:
			_whead(skel, 20.0, 8.0 * side, w)
			_wspine(skel, 7.0, w)
			_rotate_global(skel, _hips, _wact_long, deg_to_rad(-10.0 * side) * w)
		WoundAct.D_CALL:
			_wspine(skel, 12.0 * vig, w)
			_whead(skel, 30.0, 22.0 * side, w)
		WoundAct.D_CLUTCH:
			_rotate_global(skel, _hips, _wact_long, deg_to_rad(-26.0 * side) * w)
			var leg: = 0 if side > 0.0 else 1
			_rotate_global(skel, _legs[leg].hip, _wact_front, 
				deg_to_rad(24.0 * (1.0 if leg == 0 else -1.0)) * w)
			_whead(skel, 4.0, -64.0 * side, w)




func _whead(skel: Skeleton3D, lift: float, turn: float, w: float) -> void :
	var l: = deg_to_rad(lift) * w
	var r: = deg_to_rad(turn) * w
	_rotate_global(skel, _neck, _wact_lift, l * 0.45)
	_rotate_global(skel, _head, _wact_lift, l * 0.55)
	_rotate_global(skel, _neck, _wact_long, r * 0.4)
	_rotate_global(skel, _head, _wact_long, r * 0.6)



func _wspine(skel: Skeleton3D, lift: float, w: float) -> void :
	var l: = deg_to_rad(lift) * w
	var shares: = [0.45, 0.35, 0.2]
	for i in _spine.size():
		_rotate_global(skel, _spine[i], _wact_lift, l * (shares[i] if i < 3 else 0.1))




func _wflex(skel: Skeleton3D, leg: int, deg: float, w: float) -> void :
	if leg < 0 or leg >= _legs.size() or _wact_face < 0.0:
		return
	_rotate_global(skel, _legs[leg].hip, _wact_across, - deg_to_rad(deg) * w)





func _wound_arms(skel: Skeleton3D) -> void :
	if _wact_w <= 0.002 or _wact < 0:
		return

	if _head >= 0 and _neck >= 0:
		var g: = skel.global_transform
		var head_p: = skel.get_bone_global_pose(_head).origin
		var need: = ground_y + WOUND_HEAD_CLEAR - (g * head_p).y
		if need > 0.001:
			var neck_len: = head_p.distance_to(skel.get_bone_global_pose(_neck).origin)
			var ang: = asin(clampf(need / maxf(neck_len, 0.05), 0.0, 0.9))
			_rotate_global(skel, _neck, _wact_lift, ang)
	var w: = _wact_w * (1.0 - clampf(pistol * 2.0, 0.0, 1.0))
	if w <= 0.002:
		return
	var mix: = _wound_mix()
	if mix.y > 0.002:
		_wound_act_arms(skel, _wact_prev, mix.y * w, _wact_prev_len + _wact_t, _wact_prev_side)
	if mix.x > 0.002:
		_wound_act_arms(skel, _wact, mix.x * w, _wact_t, _wact_side)


func _wound_act_arms(skel: Skeleton3D, act: int, w: float, t: float, side: float) -> void :
	var hp: = skel.get_bone_global_pose(_hips)
	var dev: = (hp.basis * skel.get_bone_global_rest(_hips).basis.inverse()).orthonormalized()
	var front: = dev * FWD
	var along: = dev * Vector3.UP
	var left: = dev * Vector3(1, 0, 0)
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var cdev: = (chest.basis * skel.get_bone_global_rest(_spine[_spine.size() - 1]).basis.inverse()).orthonormalized()
	var cfront: = cdev * FWD
	var calong: = cdev * Vector3.UP
	var cleft: = cdev * Vector3(1, 0, 0)

	var belly: = hp.origin + along * 0.16 + front * 0.15
	var wound: = belly
	var leg: = wound_leg
	if leg >= 0 and leg < _legs.size():
		var hip: = skel.get_bone_global_pose(_legs[leg].hip).origin
		var knee: = skel.get_bone_global_pose(_legs[leg].knee).origin
		var ldev: = dev
		wound = hip.lerp(knee, 0.45) + ldev * FWD * 0.09
	var chest_pt: = chest.origin + cfront * 0.17 + calong * 0.02

	var arm: = LEFT if side > 0.0 else RIGHT
	var other: = RIGHT if arm == LEFT else LEFT
	var out: = func(i: int) -> Vector3:
		return cleft * (1.0 if i == LEFT else -1.0)
	match act:
		WoundAct.REST:
			_solve_arm_to(skel, arm, chest_pt + out.call(arm) * 0.05, 
				out.call(arm) * 0.9 + cfront * 0.2, w * 0.9)
		WoundAct.CLUTCH, WoundAct.SPASM, WoundAct.CURL:
			var press: = sin(t * 2.2) * 0.012
			var at: = belly if act != WoundAct.SPASM or leg < 0 else wound
			for i in [LEFT, RIGHT]:
				_solve_arm_to(skel, i, at + out.call(i) * 0.055 + front * press, 
					out.call(i) * 0.9 + front * 0.35, w)
		WoundAct.LEG:
			for i in [LEFT, RIGHT]:
				var k: = 1.0 if i == LEFT else -1.0
				var ldir: = (skel.get_bone_global_pose(_legs[clampi(leg, 0, 1)].knee).origin
					- skel.get_bone_global_pose(_legs[clampi(leg, 0, 1)].hip).origin).normalized()
				_solve_arm_to(skel, i, wound + ldir * 0.07 * k + front * (0.01 * sin(t * 2.6)), 
					out.call(i) * 0.9 + front * 0.4, w)
		WoundAct.CALL:

			var wave: = sin(t * 3.4) * 0.15
			var sh: = skel.get_bone_global_pose(_arm_up[arm]).origin
			_solve_arm_to(skel, arm, sh + _wact_up * 0.5 + calong * (0.1 + wave) + out.call(arm) * 0.08, 
				out.call(arm) * 0.8 - calong * 0.3, w)
			_solve_arm_to(skel, other, wound + out.call(other) * 0.04, 
				out.call(other) * 0.9 + front * 0.3, w * 0.9)
		WoundAct.PROP:

			for i in [LEFT, RIGHT]:
				var sh: = skel.get_bone_global_pose(_arm_up[i]).origin
				var on: = _on_deck(skel, sh - calong * 0.3 + out.call(i) * 0.06)
				_solve_arm_to(skel, i, on, calong * 0.8 - cfront * 0.4 + out.call(i) * 0.4, w)
		WoundAct.LOOK:
			_solve_arm_to(skel, arm, wound + out.call(arm) * 0.04, 
				out.call(arm) * 0.9 + front * 0.3, w * 0.85)
		WoundAct.D_REST:

			var sh: = skel.get_bone_global_pose(_arm_up[arm]).origin
			_solve_arm_to(skel, arm, _on_deck(skel, sh + calong * 0.22 + out.call(arm) * 0.12), 
				out.call(arm) * 0.9 - cfront * 0.3, w * 0.8)
		WoundAct.D_PUSH:
			for i in [LEFT, RIGHT]:
				var sh: = skel.get_bone_global_pose(_arm_up[i]).origin
				_solve_arm_to(skel, i, _on_deck(skel, sh + calong * 0.04 + out.call(i) * 0.1), 
					out.call(i) * 0.8 - cfront * 0.5 - calong * 0.2, w)
		WoundAct.D_REACH:

			var claw: = fposmod(t * 0.45, 1.0)
			var sh: = skel.get_bone_global_pose(_arm_up[arm]).origin
			var reach_to: Vector3 = sh + calong * lerpf(0.52, 0.3, smoothstep(0.35, 1.0, claw))\
			+ out.call(arm) * 0.1
			_solve_arm_to(skel, arm, _on_deck(skel, reach_to), 
				out.call(arm) * 0.9 - cfront * 0.3, w)
		WoundAct.D_CALL:
			var wave: = sin(t * 3.2) * 0.12
			var sh: = skel.get_bone_global_pose(_arm_up[arm]).origin
			_solve_arm_to(skel, arm, sh + _wact_up * 0.42 + calong * (0.16 + wave) + out.call(arm) * 0.1, 
				out.call(arm) * 0.8 - calong * 0.3, w)
		WoundAct.D_CLUTCH:
			_solve_arm_to(skel, arm, belly - front * 0.02 + out.call(arm) * 0.03, 
				out.call(arm) * 0.9 - front * 0.4, w)




func _on_deck(skel: Skeleton3D, p: Vector3) -> Vector3:
	var g: = skel.global_transform
	var wp: = g * p
	wp.y = ground_y + WRIST_MARGIN
	return g.affine_inverse() * wp












func _apply_wall_take_body(skel: Skeleton3D, delta: float) -> void :
	if _hips < 0 or wall_target == Vector3.INF:
		return





	var at: = skel.global_transform.affine_inverse() * wall_target
	var k: = smoothstep(0.0, 0.6, wall_take_w)
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin.x = lerpf(hp.origin.x, at.x, k)



	var on_w: = maxf(wall_back, wall_take_w) if BodyTempo.joins_on else wall_back
	hp.origin.z = lerpf(hp.origin.z, at.z, k)\
	+ _wall_extra / Soldier.MODEL_SCALE * smoothstep(0.5, 1.0, on_w)
	skel.set_bone_global_pose(_hips, hp)




	var e = wall_take_ends
	if e != null and _neck >= 0 and _head >= 0 and (e.key == "back_r") != (wall_side > 0.0):
		var look: = smoothstep(0.6, 1.0, wall_back) * WALL_FLIP_LOOK
		_rotate_global(skel, _neck, Vector3.UP, - look * 0.4 * wall_side)
		_rotate_global(skel, _head, Vector3.UP, - look * 0.6 * wall_side)
	_wall_foot_lock(skel, delta)







func _wall_foot_lock(skel: Skeleton3D, delta: float) -> void :
	var e = wall_take_ends
	if e == null or _legs.size() < 2:
		return
	var g: = skel.global_transform
	var gi: = g.affine_inverse()
	for i in 2:
		var leg: Dictionary = _legs[i]
		var ankle: = skel.get_bone_global_pose(leg.ankle)
		var down: bool = e.planted_at(i, wall_take_phase) and wall_take_w > 0.5
		if down:


			if _wl_at[i] == Vector3.INF:
				_wl_at[i] = g * ankle.origin
				_wl_w[i] = 1.0
			_wl_w[i] = minf(1.0, float(_wl_w[i]) + delta / WALL_LOCK_IN)
		else:
			_wl_w[i] = maxf(0.0, float(_wl_w[i]) - delta / WALL_LOCK_OUT)
			if _wl_w[i] <= 0.0:
				_wl_at[i] = Vector3.INF
		if _wl_at[i] == Vector3.INF or _wl_w[i] <= 0.0:
			continue
		var held: Vector3 = gi * (_wl_at[i] as Vector3)
		var k: float = _wl_w[i] * wall_take_w
		var at: = ankle.origin.lerp(held, k * k * (3.0 - 2.0 * k))
		if at.distance_squared_to(ankle.origin) < 1e-08:
			continue
		var rot: = ankle.basis
		_solve_leg(skel, leg, at)


		var now: = skel.get_bone_global_pose(leg.ankle)
		now.basis = rot
		skel.set_bone_global_pose(leg.ankle, now)







func wall_take_pelvis_out(chest_ahead: float) -> float:
	var chest: = maxf(WALL_CHEST, _back_depth() + WALL_KIT_AIR)
	return maxf(chest - chest_ahead, 0.12)











func _apply_wall_back_body(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _hips < 0:
		return















	var u: = 1.0 / Soldier.MODEL_SCALE
	var chest_gap: = maxf(WALL_CHEST, _back_depth() + WALL_KIT_AIR) + _wall_extra
	var pelvis_gap: = chest_gap + Soldier.WALL_BACK_GAP - WALL_CHEST
	var head_gap: = maxf(WALL_HEAD, chest_gap - WALL_HEAD_UNDER)
	var wall_z: = - wall_gap * u







	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	var hp: = skel.get_bone_global_pose(_hips)
	var hips0: = hp.origin
	var want_z: = wall_z + pelvis_gap * u
	var e: = w * w * (3.0 - 2.0 * w)
	hp.origin.z = lerpf(hp.origin.z, want_z, e)
	skel.set_bone_global_pose(_hips, hp)
	for i in mini(_legs.size(), 2):
		var leg: Dictionary = _legs[i]
		var f0: Transform3D = feet[i]
		var sx: = signf(f0.origin.x - hips0.x)
		if sx == 0.0:
			sx = float(leg.side)



		var rest: = skel.get_bone_global_rest(leg.ankle)
		var end: = Vector3(hp.origin.x + sx * WALL_FOOT_HALF * u, rest.origin.y, 
			want_z + WALL_FOOT_AHEAD * u)
		var span: Vector2 = WALL_STEP[i]
		var k: = smoothstep(span.x, span.y, w)
		var at: = f0.origin.lerp(end, k)
		at.y += WALL_STEP_LIFT * u * sin(PI * k)
		_solve_leg(skel, leg, at)
		var foot: = skel.get_bone_global_pose(leg.ankle)
		foot.basis = f0.basis.orthonormalized().slerp(rest.basis.orthonormalized(), k)
		skel.set_bone_global_pose(leg.ankle, foot)





	var lean: = _lean_to_z(skel, _spine[0], _spine[_spine.size() - 1], 
		wall_z + chest_gap * u, -0.6, 0.2)
	_rotate_global(skel, _spine[0], PITCH_FWD_AXIS, 
		(lean + WALL_HIT_NOD * wall_hit) * e + WALL_PUSH_PITCH * wall_push)
	if _neck >= 0 and _head >= 0:
		var nod: = _lean_to_z(skel, _neck, _head, wall_z + head_gap * u, -0.5, 0.3)
		_rotate_global(skel, _neck, PITCH_FWD_AXIS, (nod + WALL_HIT_NOD * 0.8 * wall_hit) * e)




		_rotate_global(skel, _head, PITCH_FWD_AXIS, - (lean + nod) * 0.85 * e)



		var look: = smoothstep(0.35, 1.0, w)
		_rotate_global(skel, _neck, Vector3.UP, - WALL_LOOK * 0.4 * wall_side * look)
		_rotate_global(skel, _head, Vector3.UP, - WALL_LOOK * 0.6 * wall_side * look)








var _wall_extra: = 0.0
const WALL_SETTLE_GAIN: = 0.7

func _wall_settle(skel: Skeleton3D) -> void :
	var u: = 1.0 / Soldier.MODEL_SCALE
	var wall_z: = ( - wall_gap + WALL_KIT_AIR) * u
	var lowest: = INF
	var worn: Array = []
	if rpg_node != null and is_instance_valid(rpg_node) and rpg_node.visible:
		worn.append(rpg_node)
	for n in kit_nodes:
		if is_instance_valid(n) and n.visible and float(n.get_meta(&"kit_back", 1.0)) > 0.0:
			worn.append(n)
	for n in worn:
		var x: Transform3D = n.transform
		for e in _worn_boxes(n):
			var rel: Transform3D = e[0]
			var box: AABB = e[1]
			for c in 8:
				lowest = minf(lowest, (x * (rel * box.get_endpoint(c))).z)
	if rifle_node != null:
		for z in [-0.36, muzzle_local.z]:
			lowest = minf(lowest, (_rifle_x * Vector3(0.0, 0.0, z)).z)
	if lowest == INF:
		return
	var inside: = (wall_z - lowest) * Soldier.MODEL_SCALE


	if inside > 0.0:
		_wall_extra = minf(_wall_extra + inside * WALL_SETTLE_GAIN, 0.35)
	elif inside < -0.02:
		_wall_extra = maxf(0.0, _wall_extra + (inside + 0.02) * 0.2)





func _worn_boxes(n: Node3D) -> Array:
	if n.has_meta(&"worn_boxes"):
		return n.get_meta(&"worn_boxes")
	var out: Array = []
	var inv: = n.global_transform.affine_inverse()
	var parts: Array = n.find_children("*", "VisualInstance3D", true, false)
	parts.append(n)
	for p in parts:
		if not (p is VisualInstance3D):
			continue
		var box: AABB = (p as VisualInstance3D).get_aabb()
		if box.size.length() > 3.0 or box.size.length() < 0.0001:
			continue
		out.append([Transform3D.IDENTITY if p == n else inv * (p as Node3D).global_transform, box])
	n.set_meta(&"worn_boxes", out)
	return out






func _back_depth() -> float:
	var d: = back_rig
	for n in kit_nodes:
		if is_instance_valid(n) and n.visible:
			d = maxf(d, _kit_depth(n))
	if rpg_node != null and is_instance_valid(rpg_node) and rpg_node.visible\
	and rpg_blend <= 0.002:
		d = maxf(d, _rpg_back)
	return d




func _kit_depth(n: Node3D) -> float:
	if n.has_meta(&"kit_back"):
		return float(n.get_meta(&"kit_back"))
	var rest: Transform3D = n.get_meta(&"kit_rest", Transform3D.IDENTITY)
	var minz: = rest.origin.z



	var inv: = n.global_transform.affine_inverse()
	var parts: Array = n.find_children("*", "VisualInstance3D", true, false)
	parts.append(n)
	for p in parts:
		if not (p is VisualInstance3D):
			continue
		var box: AABB = (p as VisualInstance3D).get_aabb()

		if box.size.length() > 3.0:
			continue
		var rel: Transform3D = Transform3D.IDENTITY if p == n else inv * (p as Node3D).global_transform
		for c in 8:
			minz = minf(minz, (rest * (rel * box.get_endpoint(c))).z)
	var depth: = maxf(0.0, - (KIT_OFFSET.z + minz)) * Soldier.MODEL_SCALE
	n.set_meta(&"kit_back", depth)
	return depth




const WALL_CHEST: = 0.17
const WALL_HEAD: = 0.14






func _lean_to_z(skel: Skeleton3D, pivot: int, point: int, want_z: float, 
		lo: float, hi: float) -> float:
	var p: = skel.get_bone_global_pose(pivot).origin
	var v: = skel.get_bone_global_pose(point).origin - p
	var l: = Vector2(v.y, v.z).length()
	if l < 0.0001:
		return 0.0
	var now: = atan2(v.z, v.y)
	var want: = asin(clampf((want_z - p.z) / l, -1.0, 1.0))
	return clampf(want - now, lo, hi)




func _apply_wall_back_hand(skel: Skeleton3D, w: float) -> void :
	if _arm_up.size() < 1 or _arm_up[LEFT] < 0:
		return




	var hw: = smoothstep(0.62, 1.0, w)\
	* (1.0 - smoothstep(WALL_HAND_REACH.x, WALL_HAND_REACH.y, _back_depth()))
	if hw <= 0.002:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE
	var sh: = skel.get_bone_global_pose(_arm_up[LEFT]).origin
	var wall_z: = - wall_gap * u
	var target: = Vector3(sh.x + 0.17 * u, sh.y - 0.1 * u, wall_z + 0.06 * u)
	_solve_arm_to(skel, LEFT, target, Vector3(1.0, -0.4, 0.2), hw)






const TOW_CHIN: = 0.62

const HAND_GRIP_LEN: = 0.075

const TOW_NOD: = 7.0




















func _apply_towed_upper(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _spine.is_empty() or _arm_up.size() < 2:
		return
	var hips: = skel.get_bone_global_pose(_hips).origin
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).origin
	var sh_l: = skel.get_bone_global_pose(_arm_up[0]).origin
	var sh_r: = skel.get_bone_global_pose(_arm_up[1]).origin
	var up: = chest - hips
	var across: = sh_r - sh_l
	if up.length_squared() < 1e-06 or across.length_squared() < 1e-06:
		return
	var down: = - up.normalized()


	var front: = up.normalized().cross(across.normalized()).normalized()


	if _neck >= 0 and _head >= 0:
		var want: = (down * 0.75 + front * 0.66).normalized()
		var nod: = deg_to_rad(TOW_NOD) * sin(tow_heave * TAU)
		want = want.rotated(across.normalized(), nod)
		for pair in [[_neck, 0.45], [_head, 1.0]]:
			var bone: int = pair[0]
			var share: float = pair[1]
			var face: = _face_dir(skel, bone)
			if face.length_squared() < 1e-06:
				continue
			var q: = Quaternion(face.normalized(), want)
			q = Quaternion.IDENTITY.slerp(q, clampf(TOW_CHIN * share * w, 0.0, 1.0))
			var g: = skel.get_bone_global_pose(bone)
			g.basis = Basis(q) * g.basis
			skel.set_bone_global_pose(bone, g)


	_towed_hands(skel, w)








func _towed_hands(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _spine.is_empty() or _arm_up.size() < 2:
		return
	var hips: = skel.get_bone_global_pose(_hips).origin
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).origin
	var up: = chest - hips
	if up.length_squared() < 1e-06:
		return
	var down: = - up.normalized()
	var inv: = skel.global_transform.affine_inverse()
	for i in 2:
		var grip: Vector3 = tow_grip[i]
		if not grip.is_finite():
			continue
		var sh: = skel.get_bone_global_pose(_arm_up[i]).origin
		var out: = (sh - chest)
		out -= up.normalized() * out.dot(up.normalized())
		var pole: = (down * 0.8 + out.normalized() * 0.6).normalized()
		_solve_arm_to(skel, i, inv * grip, pole, w)





func _face_dir(skel: Skeleton3D, bone: int) -> Vector3:
	var rest: = skel.get_bone_global_rest(bone).basis
	var now: = skel.get_bone_global_pose(bone).basis
	return (now * rest.inverse()) * Vector3.BACK




func _apply_trench_body(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var u: = clampf(trench_phase, 0.0, 1.0)
	if trench_climb_out:

		if climb_take:
			TRENCH_CLIMB_POSE.body(self, skel, w)
			return


		var fold: = sin(clampf(u / 0.88, 0.0, 1.0) * PI) * w
		for i in _spine.size():
			_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, 
				TRENCH_FOLD * fold / float(_spine.size()))
		_rotate_global(skel, _neck, PITCH_UP_AXIS, TRENCH_FOLD * 0.36 * fold)
		_rotate_global(skel, _head, PITCH_UP_AXIS, TRENCH_FOLD * 0.3 * fold)
		if not _legs.is_empty():
			var knee: = sin(clampf((u - 0.18) / 0.72, 0.0, 1.0) * PI) * w
			_rotate_global(skel, _legs[0].hip, PITCH_UP_AXIS, TRENCH_KNEE * knee)
			_rotate_global(skel, _legs[0].knee, PITCH_FWD_AXIS, 
				TRENCH_KNEE * 1.15 * knee)


			var plant: = _slide_smooth(0.42, 0.54, u)\
			* (1.0 - _slide_smooth(0.62, 0.72, u)) * w
			if plant > 0.002 and trench_crest != Vector3.INF:
				_plant_lead_boot(skel, plant)
		return


	if drop_take:
		TRENCH_DROP.pose(self, skel, w)
		return

	var air: = sin(u * PI) * w
	if not _legs.is_empty():
		_rotate_global(skel, _legs[0].hip, PITCH_UP_AXIS, TRENCH_KNEE * air)
		_rotate_global(skel, _legs[0].knee, PITCH_FWD_AXIS, TRENCH_KNEE * air)
	if _legs.size() > 1:
		_rotate_global(skel, _legs[1].hip, PITCH_FWD_AXIS, TRENCH_KNEE * 0.28 * air)
	var land: = trench_land(u)
	_apply_crouch(skel, land * TRENCH_LAND_CROUCH * w)
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, 
			TRENCH_FOLD * (0.35 * air + 0.55 * land) * w / float(_spine.size()))



const TRENCH_STEP_BACK: = 0.06










func _plant_lead_boot(skel: Skeleton3D, w: float) -> void :
	var leg: Dictionary = _legs[0]
	var crest: Vector3 = skel.global_transform.affine_inverse() * trench_crest
	var hip: = skel.get_bone_global_pose(leg.hip).origin
	var toward: = Vector3(crest.x - hip.x, 0.0, crest.z - hip.z)
	if toward.length_squared() < 1e-06:
		return
	toward = toward.normalized()
	var rest: = skel.get_bone_global_rest(leg.ankle)
	var want: = crest - toward * (TRENCH_STEP_BACK / Soldier.MODEL_SCALE)
	want.x = hip.x
	want.y = crest.y + rest.origin.y
	var ankle: = skel.get_bone_global_pose(leg.ankle)
	_solve_leg(skel, leg, ankle.origin.lerp(want, w))
	var fp: = skel.get_bone_global_pose(leg.ankle)
	fp.basis = fp.basis.slerp(rest.basis, w)
	skel.set_bone_global_pose(leg.ankle, fp)


func _apply_trench_arms(skel: Skeleton3D, w: float) -> void :
	var u: = clampf(trench_phase, 0.0, 1.0)
	if not trench_climb_out or trench_crest == Vector3.INF:

		if drop_take:
			return


		var air: = sin(u * PI) * w
		var catch: = clampf((u - 0.68) / 0.24, 0.0, 1.0) * w
		for i in 2:
			var side: = 1.0 if i == LEFT else -1.0
			_rotate_global(skel, _arm_up[i], PITCH_FWD_AXIS, 
				TRENCH_ARM * (catch - air * 0.42))
			_rotate_global(skel, _arm_up[i], FWD, TRENCH_ARM * 0.62 * side * air)
			_rotate_global(skel, _arm_lo[i], PITCH_FWD_AXIS, TRENCH_ARM * 0.52 * catch)
		return


	if climb_take:
		TRENCH_CLIMB_POSE.arms(self, skel, w)
		return


	var take: = clampf(u / 0.22, 0.0, 1.0)
	take = take * take * (3.0 - 2.0 * take)
	var release_t: = clampf((u - 0.5) / 0.22, 0.0, 1.0)
	var release: = 1.0 - release_t * release_t * (3.0 - 2.0 * release_t)
	var grip: = take * release * w
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var crest: = skel.global_transform.affine_inverse() * trench_crest
	var left: = (chest.basis * Vector3(1, 0, 0)).normalized()
	var toward: = crest - chest.origin
	toward.y = 0.0
	if toward.length_squared() > 0.001:
		toward = toward.normalized()
	for i in 2:
		var side: = 1.0 if i == LEFT else -1.0
		var wrist: = crest + toward * 0.02 + left * (0.2 * side) + Vector3.UP * 0.035
		var pole: = left * side + Vector3.UP * 0.3 - toward * 0.2
		_solve_arm_to(skel, i, wrist, pole, grip)






func _rung_point(skel: Skeleton3D, h: float, side: float) -> Vector3:
	var world: = Vector3(ladder_at.x, ground_y + h, ladder_at.z) + ladder_across * side
	return skel.global_transform.affine_inverse() * world




func _apply_ladder_body(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or ladder_at == Vector3.INF:
		return
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, LADDER_LEAN * w / float(_spine.size()))


	var hatch: = ladder_foot_h < LADDER_FOOT_H - 0.01
	var look_n: = hatch_look * 0.62 if hatch else deg_to_rad(22.0)
	var look_h: = hatch_look * 0.38 if hatch else deg_to_rad(10.0)
	_rotate_global(skel, _neck, PITCH_UP_AXIS, look_n * w)
	_rotate_global(skel, _head, PITCH_UP_AXIS, look_h * w)


	for k in _legs.size():
		var leg: Dictionary = _legs[k]
		var side: = 1.0 if k == 0 else -1.0
		var alt: = sin(ladder_phase * TAU + (0.0 if k == 0 else PI))
		var h: = ladder_foot_h + 0.15 + alt * 0.15
		var cur: = skel.get_bone_global_pose(leg.ankle).origin
		var want: = _rung_point(skel, h, side * 0.15)
		_solve_leg(skel, leg, cur.lerp(want, w))




func _apply_ladder_arms(skel: Skeleton3D, w: float) -> void :
	if ladder_at == Vector3.INF:
		return
	var inv: = skel.global_transform.affine_inverse()
	for i in 2:
		var side: = 1.0 if i == LEFT else -1.0
		var alt: = sin(ladder_phase * TAU + (PI if i == LEFT else 0.0))
		var h: = LADDER_HAND_H + alt * 0.15


		var on_lip: = 0.0
		if ladder_rim < INF:
			var top: = ladder_rim + 0.06 - ground_y



			if ladder_foot_h < LADDER_FOOT_H - 0.01:
				on_lip = clampf((h - top + 0.1) / 0.1, 0.0, 1.0)
			h = maxf(minf(h, top), 0.62)
		var wrist: = _rung_point(skel, h, side * (0.24 + 0.08 * on_lip))
		if on_lip > 0.0:
			wrist += inv.basis * (ladder_toward * (0.16 * on_lip))
		var pole: = (inv.basis * (ladder_across * side * 0.7 + Vector3.UP * 0.25
			- ladder_toward * 0.35)).normalized()
		_solve_arm_to(skel, i, wrist, pole, w)


























func _apply_captive(skel: Skeleton3D) -> void :
	if surrender > 0.002 and surrender_clip != null:
		if surrender_clip != _sur_bones_for:
			_sur_bones_for = surrender_clip
			_sur_bones.clear()
			for name in surrender_clip.tracks:
				_sur_bones[name] = skel.find_bone(name)
		surrender_clip.apply(skel, surrender_t, surrender, _sur_bones)
	if bound > 0.002 and bound_clip != null:
		if bound_clip != _bound_bones_for:
			_bound_bones_for = bound_clip
			_bound_bones.clear()
			for name in bound_clip.tracks:
				_bound_bones[name] = skel.find_bone(name)
		bound_clip.apply(skel, bound_t, bound, _bound_bones)


func _update_melee_weapon(skel: Skeleton3D) -> void :
	if MeleeAnim.rifle_melee_on and rifle_node != null and is_instance_valid(rifle_node):
		_update_melee_rifle(skel)
		if melee_hold == MeleeAnim.Hold.RIFLE:
			return
	if melee_hold == MeleeAnim.Hold.NONE:
		return
	var hand: int = melee_hand
	if hand < 0 or hand > 1 or _hand.is_empty() or _hand[hand] < 0:
		return
	var node: Node3D = rifle_node if melee_hold == MeleeAnim.Hold.RIFLE else knife_node
	if node == null or not is_instance_valid(node):
		return








	var grip: = skel.get_bone_global_pose(_hand[hand]).orthonormalized()
	var local: = Transform3D.IDENTITY
	if melee_hold == MeleeAnim.Hold.RIFLE:
		local.basis = Basis(Vector3(0, 1, 0), MELEE_RIFLE_YAW)\
		* Basis(Vector3(1, 0, 0), MELEE_RIFLE_PITCH)
		local.origin = MELEE_RIFLE_POS
	else:
		local.basis = Basis(Vector3(1, 0, 0), MELEE_KNIFE_PITCH)
		local.origin = MELEE_KNIFE_POS


	if hand == LEFT:
		local.origin.x = - local.origin.x
	node.transform = grip * local













func _update_melee_rifle(skel: Skeleton3D) -> void :
	var dt: = 0.0 if _mrw_clock < 0.0 else clampf(_t - _mrw_clock, 0.0, 0.1)
	_mrw_clock = _t
	var want: = 1.0 if melee_hold == MeleeAnim.Hold.RIFLE and melee_clip != null\
	and MELEE_TRAIL.has(melee_clip.key) else 0.0
	melee_rifle_w = move_toward(melee_rifle_w, want, dt / MELEE_RIFLE_EASE)
	var chest_bone: int = _spine[_spine.size() - 1]
	var chest: = skel.get_bone_global_pose(chest_bone)

	var hang: = Transform3D(Basis(Vector3.UP, deg_to_rad(-12.0))
		* Basis(Vector3(1, 0, 0), deg_to_rad(78.0)) * Basis(FWD, PI), 
		chest.origin + RPG_RIFLE_HANG)
	var rw: = melee_rifle_w * melee_rifle_w * (3.0 - 2.0 * melee_rifle_w)
	var x: = hang
	if rw > 0.002 and _hand.size() > RIGHT and _hand[RIGHT] >= 0:
		var cdev: = (chest.basis * skel.get_bone_global_rest(chest_bone).basis.inverse()).orthonormalized()
		var key: String = melee_clip.key if melee_clip != null else ""
		var trail_c: Vector3 = MELEE_TRAIL.get(key, MELEE_TRAIL["backhand"])
		var hand: = skel.get_bone_global_pose(_hand[RIGHT]).origin
		var trail: = chest.origin + cdev * trail_c
		var along: = trail - hand
		if along.length_squared() > 0.0004:

			var b: = Basis.looking_at( - along.normalized(), cdev * Vector3.UP)
			x = hang.interpolate_with(Transform3D(b, hand - b * grip_r), rw)
	rifle_node.transform = x
	_rifle_x = x
	if rw > 0.002:
		var w: = rw * clampf(melee, 0.0, 1.0)
		var pose_c: = chest
		_solve_arm_to(skel, RIGHT, x * grip_r, pose_c.basis * Vector3(-0.6, -0.4, -0.2), w)
		_solve_arm_to(skel, LEFT, x * grip_l, 
			pose_c.basis * Vector3(0.6, -0.5, 0.0), w)

















func _apply_melee(skel: Skeleton3D, w: float) -> void :
	if melee_clip == null:
		return
	if melee_prev != null and melee_blend < 1.0:
		melee_prev.apply(skel, melee_prev_phase, w, _melee_plan(skel, melee_prev))
		melee_clip.apply(skel, melee_phase, w * melee_blend, 
			_melee_plan(skel, melee_clip))
	else:
		melee_clip.apply(skel, melee_phase, w, _melee_plan(skel, melee_clip))









func _melee_plan(skel: Skeleton3D, clip: MeleeAnim.Clip) -> PackedInt32Array:
	var got: Variant = _melee_plans.get(clip)
	if got != null:
		return got
	var built: = clip.plan_for(skel)
	_melee_plans[clip] = built
	return built










func _apply_vault(skel: Skeleton3D, w: float) -> void :
	if vault_clip == null:
		return
	if _vault_bones.is_empty():
		for name in vault_clip.tracks:
			_vault_bones[name] = skel.find_bone(name)
	vault_clip.apply(skel, vault_phase, w, _vault_bones)







func _apply_vault_arms(skel: Skeleton3D, w: float) -> void :
	if vault_clip == null:
		return
	var plant: = vault_clip.plant_weight(vault_phase) * w
	var free_hand: = RIGHT if vault_hand == LEFT else LEFT




	if free_hand == RIGHT:
		_apply_carry(skel, w, 0.0)
	else:
		_apply_carry(skel, 0.0, w)

	if plant <= 0.002 or vault_hand < 0 or vault_plant == Vector3.INF:
		return








	var target: Vector3 = skel.global_transform.affine_inverse() * vault_plant












	var shoulder: = skel.get_bone_global_pose(_arm_up[vault_hand]).origin
	var over: = (shoulder.distance_to(target) - _arm_len) * Soldier.MODEL_SCALE
	if over > 0.0:
		plant *= clampf(1.0 - over / VAULT_PLANT_MAX, 0.0, 1.0)
		if plant <= 0.002:
			return




	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var out: = (chest.basis * Vector3(1, 0, 0)).normalized()\
	* (1.0 if vault_hand == RIGHT else -1.0)
	_solve_arm_to(skel, vault_hand, target, 
		out * 0.6 + Vector3.UP * 0.3 - (chest.basis * FWD) * 0.24, plant)







func low_ready() -> float:
	if not low_ready_on:
		return 0.0
	var up: = maxf(maxf(aim_blend, blind), maxf(brace, mount))
	return 1.0 - clampf(maxf(up, defence), 0.0, 1.0)







func _bent_elbow(skel: Skeleton3D, arm: int, target: Vector3, pole_hint: Vector3) -> Vector3:
	if arm < 0 or arm >= _arm_up.size() or _arm_up[arm] < 0 or _upper_len <= 0.0:
		return target
	var shoulder: = skel.get_bone_global_pose(_arm_up[arm]).origin
	var l1: = _upper_len
	var l2: = maxf(_arm_len - _upper_len, 0.01)
	var to_target: = target - shoulder
	if to_target.length_squared() < 1e-06:
		return target
	var dist: = clampf(to_target.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.01)
	var dir: = to_target.normalized()
	var along: = (dist * dist + l1 * l1 - l2 * l2) / (2.0 * dist)
	var lift: = sqrt(maxf(l1 * l1 - along * along, 0.0))
	var pole: = pole_hint - dir * pole_hint.dot(dir)
	if pole.length_squared() < 0.0001:
		pole = Vector3.UP - dir * dir.y
	pole = pole.normalized()
	return shoulder + dir * along + pole * lift







func _solve_arm_to(skel: Skeleton3D, arm: int, target: Vector3, 
		pole_hint: Vector3, w: float) -> void :
	if w <= 0.002 or arm < 0 or arm >= _arm_up.size()\
	or _arm_up[arm] < 0 or _arm_lo[arm] < 0 or _hand[arm] < 0:
		return
	var shoulder: = skel.get_bone_global_pose(_arm_up[arm]).origin
	var current_wrist: = skel.get_bone_global_pose(_hand[arm]).origin
	target = current_wrist.lerp(target, clampf(w, 0.0, 1.0))
	var l1: = _upper_len
	var l2: = maxf(_arm_len - _upper_len, 0.01)
	var to_target: = target - shoulder
	if to_target.length_squared() < 1e-06:
		return
	var dist: = clampf(to_target.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.01)
	var dir: = to_target.normalized()


	target = shoulder + dir * dist
	var along: = (dist * dist + l1 * l1 - l2 * l2) / (2.0 * dist)
	var lift: = sqrt(maxf(l1 * l1 - along * along, 0.0))
	var pole: = pole_hint - dir * pole_hint.dot(dir)
	if pole.length_squared() < 0.0001:
		pole = Vector3.UP - dir * dir.y
	pole = pole.normalized()
	var elbow: = shoulder + dir * along + pole * lift
	var current_elbow: = skel.get_bone_global_pose(_arm_lo[arm]).origin
	_aim_segment(skel, _arm_up[arm], shoulder, current_elbow, elbow)
	elbow = skel.get_bone_global_pose(_arm_lo[arm]).origin
	current_wrist = skel.get_bone_global_pose(_hand[arm]).origin
	_aim_segment(skel, _arm_lo[arm], elbow, current_wrist, target)







func _clamp_stride(skel: Skeleton3D, w: float) -> void :
	trail_deg = 0.0
	for leg in _legs:
		var hip: = skel.get_bone_global_pose(leg.hip).origin
		var knee: = skel.get_bone_global_pose(leg.knee).origin
		var d: = knee - hip
		if d.length_squared() < 1e-06:
			continue
		d = d.normalized()


		var trail: = atan2( - d.z, maxf( - d.y, 0.001))
		if trail > MAX_TRAIL:
			_rotate_global(skel, leg.hip, PITCH_FWD_AXIS, - (trail - MAX_TRAIL) * w)
			trail = MAX_TRAIL
		trail_deg = maxf(trail_deg, rad_to_deg(trail))










func _apply_gait(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, RUN_LEAN * w * share)
	_rotate_global(skel, _neck, PITCH_FWD_AXIS, - RUN_LEAN * w * 0.5)
	_rotate_global(skel, _head, PITCH_FWD_AXIS, - RUN_LEAN * w * 0.3)

	var swing: = sin(gait_phase)
	var amp: = 1.0
	if run_style == RunStyle.LOOSE:
		amp = lerpf(1.0, LOOSE_SWING, style)



		_rotate_global(skel, _hips, FWD, LOOSE_ROLL * style * cos(gait_phase))
		_rotate_global(skel, _head, Vector3.UP, LOOSE_HEAD * style * sin(gait_phase * 0.5))
	elif run_style == RunStyle.ONE_HAND_LOW or run_style == RunStyle.ONE_HAND_HIGH:


		amp = lerpf(1.0, 1.45, style)
	_rotate_global(skel, _spine[_spine.size() - 1], Vector3.UP, 
		COUNTER_SWING * swing * w * amp)








func _apply_motion(skel: Skeleton3D) -> void :
	if _spine.is_empty():
		return
	var aim_w: = maxf(aim_blend, blind)



	var steady: = (1.0 - 0.6 * aim_w) * (1.0 - cover_take_w) * (1.0 - drag_take_w)
	var pitch: = motion_pitch * steady
	var bank: = motion_bank * steady
	var share: = 1.0 / float(_spine.size())
	var q: = Quaternion(PITCH_FWD_AXIS, pitch * share) * Quaternion(FWD, bank * share)
	var ang: = q.get_angle()
	if ang > 0.0004:


		var axis: = q.get_axis().normalized()
		for b in _spine:
			_rotate_global(skel, b, axis, ang)
	var hq: = Quaternion(PITCH_FWD_AXIS, - pitch * MOTION_HEAD_LEVEL)\
	* Quaternion(FWD, - bank * MOTION_HEAD_LEVEL)
	var lead: = turn_lead * (1.0 - aim_w) * (1.0 - cover_take_w) * (1.0 - drag_take_w)
	if absf(lead) > 0.0004:
		_rotate_global(skel, _spine[_spine.size() - 1], Vector3.UP, lead * LEAD_CHEST)
		hq = Quaternion(Vector3.UP, lead * LEAD_HEAD) * hq
	var ha: = hq.get_angle()
	if ha > 0.0004:
		_rotate_global(skel, _head, hq.get_axis().normalized(), ha)


func _slide_smooth(a: float, b: float, u: float) -> float:
	var x: = clampf((u - a) / maxf(b - a, 0.001), 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)










func _slide_enter() -> float:
	if slide_clip != null:
		return slide_take
	return _slide_smooth(0.02, 0.24, clampf(slide_phase, 0.0, 1.0)) * slide


func _slide_shape() -> float:
	if slide_clip != null:
		return slide_take
	var u: = clampf(slide_phase, 0.0, 1.0)
	return _slide_smooth(0.08, 0.25, u)\
	* (1.0 - _slide_smooth(0.74, 0.98, u)) * slide






func _apply_slide_take(skel: Skeleton3D, w: float) -> void :
	if slide_clip == null:
		return
	if _slide_bones.is_empty():
		for name in slide_clip.tracks:
			_slide_bones[name] = skel.find_bone(name)
	slide_clip.apply(skel, slide_take_phase, w, _slide_bones)






func _apply_cover_slide_body(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _spine.is_empty() or _legs.size() < 2:
		return
	var u: = clampf(slide_phase, 0.0, 1.0)
	var down: = _slide_smooth(0.02, 0.24, u) * w
	var shape: = _slide_smooth(0.08, 0.25, u)\
	* (1.0 - _slide_smooth(0.74, 0.98, u)) * w
	_apply_crouch(skel, down)
	if shape <= 0.002:
		return
	var side: = 1.0 if slide_side >= 0.0 else -1.0
	var unit: = 1.0 / Soldier.MODEL_SCALE
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin.y = lerpf(hp.origin.y, SLIDE_HIP_H * unit, shape)
	hp.basis = Basis(Vector3.UP, SLIDE_HIP_YAW * side * shape)\
	* Basis(FWD, SLIDE_HIP_ROLL * side * shape) * hp.basis
	skel.set_bone_global_pose(_hips, hp)
	var hips_at: = skel.get_bone_global_pose(_hips).origin
	for leg in _legs:
		var contact: bool = float(leg.side) * side > 0.0
		var knee_target: Vector3
		var ankle_target: Vector3
		if contact:
			knee_target = Vector3(hips_at.x + 0.07 * side * unit, 
				0.12 * unit, hips_at.z + 0.2 * unit)
			ankle_target = Vector3(hips_at.x + 0.1 * side * unit, 
				0.19 * unit, hips_at.z - 0.24 * unit)
		else:
			knee_target = Vector3(hips_at.x - 0.07 * side * unit, 
				0.24 * unit, hips_at.z + 0.34 * unit)
			ankle_target = Vector3(hips_at.x - 0.1 * side * unit, 
				0.09 * unit, hips_at.z + 0.56 * unit)
		_place_slide_leg(skel, leg, knee_target, ankle_target, shape)

	var share: = 1.0 / float(_spine.size())
	for bone in _spine:
		_rotate_global(skel, bone, PITCH_FWD_AXIS, SLIDE_FOLD * shape * share)
		_rotate_global(skel, bone, FWD, 
			- SLIDE_TORSO_ROLL * side * shape * share)
	_rotate_global(skel, _neck, PITCH_UP_AXIS, SLIDE_FOLD * 0.32 * shape)
	_rotate_global(skel, _head, PITCH_UP_AXIS, SLIDE_FOLD * 0.28 * shape)
	_rotate_global(skel, _neck, FWD, SLIDE_TORSO_ROLL * side * 0.28 * shape)
	_rotate_global(skel, _head, FWD, SLIDE_TORSO_ROLL * side * 0.42 * shape)


func _place_slide_leg(skel: Skeleton3D, leg: Dictionary, 
		knee_target: Vector3, ankle_target: Vector3, w: float) -> void :
	var hip: = skel.get_bone_global_pose(leg.hip).origin
	var knee: = skel.get_bone_global_pose(leg.knee).origin
	_aim_segment(skel, leg.hip, hip, knee, knee.lerp(knee_target, w))
	knee = skel.get_bone_global_pose(leg.knee).origin
	var ankle: = skel.get_bone_global_pose(leg.ankle).origin
	_aim_segment(skel, leg.knee, knee, ankle, ankle.lerp(ankle_target, w))






func _apply_brush_drift(skel: Skeleton3D) -> void :
	if _hips < 0 or brush_drift.length_squared() < 1e-06:
		return
	var d: Vector3 = skel.global_transform.basis.inverse() * brush_drift
	d.y = 0.0
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin += d
	skel.set_bone_global_pose(_hips, hp)
	brush_drift_sk = d





func _apply_hull_hand(skel: Skeleton3D, w: float) -> void :
	var inv: = skel.global_transform.affine_inverse()
	_solve_arm_to(skel, LEFT, inv * hull_hand_at, HULL_HAND_ELBOW, w)
	var n: Vector3 = (inv.basis * hull_hand_n).normalized()
	if hull_hand_top:
		_crawl_hand_flat(skel, LEFT, EDGE_FINGERS.normalized(), Vector3(-1.0, 0.0, 0.0), w)
	elif absf(n.x) >= absf(n.z):

		_crawl_hand_flat(skel, LEFT, Vector3(0.0, 0.5, 1.0).normalized(), Vector3(0.0, 1.0, 0.0), w)
	else:

		_crawl_hand_flat(skel, LEFT, Vector3(0.0, 1.0, 0.12).normalized(), Vector3(-1.0, 0.0, 0.0), w)





func _one_handed() -> float:

	if lip_take_w >= 0.998:
		return 0.0

	if crouch_w >= 0.998:
		return 0.0

	if rl_w >= 0.998:
		return 0.0


	if blind_take_w >= 0.998:
		return 0.0
	var own: = 0.0
	if run_style == RunStyle.ONE_HAND_LOW or run_style == RunStyle.ONE_HAND_HIGH:
		own = style * (1.0 - _slide_enter())








	return maxf(maxf(maxf(maxf(maxf(maxf(own, wall_brush), _duck_arm_w), _daze_hand_w), hand_up), 
		maxf(_press_w, _guard_w)), hull_hand)








func _apply_lean(skel: Skeleton3D, w: float) -> void :
	w *= lean_gain
	for k in _spine.size():
		var share: float = LEAN_SHARE[k] if k < LEAN_SHARE.size() else 0.33
		_rotate_global(skel, _spine[k], FWD, MAX_LEAN_ROLL * w * share)
	_rotate_global(skel, _neck, FWD, - MAX_LEAN_ROLL * w * LEAN_HEAD_LEVEL * 0.55)
	_rotate_global(skel, _head, FWD, - MAX_LEAN_ROLL * w * LEAN_HEAD_LEVEL * 0.45)











var prone: = 0.0


var prone_aim: = 0.0

var prone_lean: = 0.0

var prone_hug: = 0.0



var prone_carry: = 0
var prone_act: = 0.0
var prone_act_seq: = 0

var prone_heavy: = false

var prone_impact: = 0.0



var prone_back: = 0.0

const PRONE_SLAM_CHEST: = 0.16
const PRONE_SLAM_HEAD: = 0.42
var _prone_carry_seen: = -1
var _prone_carry_rel: = Transform3D.IDENTITY




const PRONE_TRAVERSE: = 0.52
const PRONE_PITCH: = Vector2(-0.22, 0.36)

const PRONE_SPINE_SHARE: = [0.18, 0.26, 0.3]



const PRONE_LEAN_YAW: = 0.42
const PRONE_LEAN_CANT: = 0.22

const PRONE_HUG_HEAD: = 0.62
const PRONE_HUG_CHEST: = 0.2


func _apply_prone_body(skel: Skeleton3D) -> void :
	if _spine.is_empty():
		return
	var n: = _spine.size()



	if prone_aim > 0.002 and aim_target != Vector3.ZERO:
		var lt: Vector3 = skel.global_transform.affine_inverse() * aim_target
		var chest: = skel.get_bone_global_pose(_spine[n - 1]).origin
		var d: = lt - chest
		var flat: = Vector2(d.x, d.z)
		if flat.length_squared() > 0.25:
			var yaw: = clampf(atan2(d.x, d.z), - PRONE_TRAVERSE, PRONE_TRAVERSE)
			var pitch: = clampf(atan2(d.y, flat.length()), PRONE_PITCH.x, PRONE_PITCH.y)
			for k in n:
				var share: float = PRONE_SPINE_SHARE[k] if k < PRONE_SPINE_SHARE.size() else 0.3
				_rotate_global(skel, _spine[k], Vector3.UP, yaw * share * prone_aim)

				_rotate_global(skel, _spine[k], Vector3.RIGHT, 
					- pitch * share * 0.6 * prone_aim)

	if absf(prone_lean) > 0.002:
		for k in n:
			var share2: float = LEAN_SHARE[k] if k < LEAN_SHARE.size() else 0.33

			_rotate_global(skel, _spine[k], Vector3.UP, - PRONE_LEAN_YAW * prone_lean * share2)
			_rotate_global(skel, _spine[k], FWD, PRONE_LEAN_CANT * prone_lean * share2)


	if prone_impact > 0.002:
		var j: = sin(prone_impact * PI) * prone_impact
		_rotate_global(skel, _spine[n - 1], Vector3.RIGHT, PRONE_SLAM_CHEST * j)
		_rotate_global(skel, _head, Vector3.RIGHT, PRONE_SLAM_HEAD * j)

	if prone_hug > 0.002:
		_rotate_global(skel, _spine[n - 1], Vector3.RIGHT, PRONE_HUG_CHEST * prone_hug)
		_rotate_global(skel, _neck, Vector3.RIGHT, PRONE_HUG_HEAD * 0.55 * prone_hug)
		_rotate_global(skel, _head, Vector3.RIGHT, PRONE_HUG_HEAD * 0.45 * prone_hug)


	var kick: = _prone_kick(_now_msec())
	if kick.y != 0.0:
		_rotate_global(skel, _head, Vector3.RIGHT, - kick.y * 1.8)
		_rotate_global(skel, _spine[n - 1], Vector3.RIGHT, - kick.y * 0.6)





func _prone_kick(now: int) -> Vector2:
	if not recoil_live(now):
		return Vector2.ZERO
	var c: FluidTake = ProneAnim.take("fire_heavy" if prone_heavy else "fire")
	if c == null:
		return Vector2.ZERO
	var total: = Vector2.ZERO
	var len: float = maxf(c.length, 0.05)
	var hand0: Vector3 = c.hand_at(1, 0.0)
	var head0: float = c.head_at(0.0)
	for stamp in _shots:
		var age: = (now - stamp) * 0.001
		if age < 0.0 or age >= len:
			continue
		var p: = age / len
		total.x += (c.hand_at(1, p) - hand0).z
		total.y += c.head_at(p) - head0
	return total * Soldier.MODEL_SCALE





func _prone_rifle(skel: Skeleton3D) -> void :
	var hr: = skel.get_bone_global_pose(_hand[RIGHT]).origin
	var hl: = skel.get_bone_global_pose(_hand[LEFT]).origin
	var x: = _rifle_from_hands(skel, hr, hl)
	if prone_carry == ProneAnim.Carry.CRAWL and prone_act > 0.002:
		x = x.interpolate_with(_rifle_crawl(skel, hr), prone_act)
	elif prone_carry != ProneAnim.Carry.BOTH and prone_act > 0.002:
		var side: = RIGHT if prone_carry == ProneAnim.Carry.RIGHT else LEFT
		var hb: = skel.get_bone_global_pose(_hand[side])
		if _prone_carry_seen != prone_act_seq:
			_prone_carry_seen = prone_act_seq
			_prone_carry_rel = hb.affine_inverse() * _rifle_x
		x = x.interpolate_with(hb * _prone_carry_rel, prone_act)
	if prone_aim > 0.002 and aim_target != Vector3.ZERO\
	and prone_carry == ProneAnim.Carry.BOTH:
		var chest_bone: int = _spine[_spine.size() - 1]
		var pocket: = _stock_pocket(skel, chest_bone, skel.get_bone_global_pose(chest_bone))
		var lt: Vector3 = skel.global_transform.affine_inverse() * aim_target
		var d: = lt - pocket
		var flat: = Vector2(d.x, d.z)
		if flat.length_squared() > 0.25:

			var yaw: = clampf(atan2(d.x, d.z), - PRONE_TRAVERSE, PRONE_TRAVERSE)
			var pitch: = clampf(atan2(d.y, flat.length()), PRONE_PITCH.x, PRONE_PITCH.y)
			var dir: = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
			var b: = Basis.looking_at( - dir, Vector3.UP)
			x = x.interpolate_with(Transform3D(b, pocket - b * butt_local), prone_aim)
	var kick: = _prone_kick(_now_msec())
	if kick.x != 0.0:

		x.origin += x.basis.z * kick.x
		x.basis = x.basis * Basis(Vector3.RIGHT, kick.x * 1.6)

	if jam_w > 0.002:
		x = _jam_seat_prone(x)
	uncleared_x = x
	_rifle_x = x
	_place(rifle_node, x)










const CRAWL_RIFLE_PITCH: = Vector2(0.0, 0.2)


const CRAWL_HOLD: = Vector3(0.0, -0.02, 0.36)

func _rifle_crawl(skel: Skeleton3D, hr: Vector3) -> Transform3D:
	var hips: = skel.get_bone_global_pose(_hips).origin
	var head: = skel.get_bone_global_pose(_head).origin
	var along: = head - hips
	along.y = 0.0
	along = along.normalized() if along.length_squared() > 0.0001 else FWD
	var el: = skel.get_bone_global_pose(_arm_lo[RIGHT]).origin
	var fore: = hr - el
	fore.y = 0.0
	var dir: = along * 0.5 + (fore.normalized() if fore.length_squared() > 0.0001 else along) * 0.5
	dir.y = 0.0
	dir = dir.normalized() if dir.length_squared() > 0.0001 else along
	var pitch: = clampf((hr - el).normalized().y * 0.5, CRAWL_RIFLE_PITCH.x, CRAWL_RIFLE_PITCH.y)
	dir = (dir * cos(pitch) + Vector3.UP * sin(pitch)).normalized()

	var b: = Basis.looking_at( - dir, Vector3.UP) * Basis(FWD, PI * 0.5)
	return Transform3D(b, hr - b * CRAWL_HOLD)






func _rifle_from_hands(skel: Skeleton3D, hr: Vector3, hl: Vector3) -> Transform3D:
	var ds: = hl - hr
	var dr: = grip_l - grip_r
	if ds.length_squared() < 0.0016 or dr.length_squared() < 0.0016:
		var cb: int = _spine[_spine.size() - 1]
		var cp: = skel.get_bone_global_pose(cb)
		return Transform3D(cp.basis, cp.origin + cp.basis * Vector3(0.0, 0.0, 0.25))
	var dsn: = ds.normalized()
	var up: = Vector3.UP
	if absf(dsn.dot(up)) > 0.95:
		up = Vector3.BACK
	var bs: = Basis.looking_at( - dsn, up)
	var br: = Basis.looking_at( - dr.normalized(), Vector3.UP)
	var b: = (bs * br.inverse()).orthonormalized()
	return Transform3D(b, hr - b * grip_r)





func _apply_prone_arms(skel: Skeleton3D) -> void :
	if rifle_node == null:
		return
	for side: int in [LEFT, RIGHT]:
		if _arm_up[side] < 0 or _arm_lo[side] < 0:
			continue
		var w: = 1.0
		if prone_carry != ProneAnim.Carry.BOTH:
			w = 1.0 - clampf(prone_act, 0.0, 1.0)
		if prone_carry == ProneAnim.Carry.CRAWL and side == RIGHT:

			w = 1.0 - clampf(prone_act, 0.0, 1.0)
		if w <= 0.002:
			continue
		var target: = _rifle_x * (grip_r if side == RIGHT else grip_l)
		var shoulder: = skel.get_bone_global_pose(_arm_up[side]).origin
		var elbow: = skel.get_bone_global_pose(_arm_lo[side]).origin
		_solve_arm_to(skel, side, target, elbow - (shoulder + target) * 0.5, w)
	if jam_w > 0.002 and prone_carry == ProneAnim.Carry.BOTH:
		_jam_hands_prone(skel)
















func _apply_recoil(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _hips < 0:
		return
	var now: = _now_msec()
	if not recoil_live(now):
		return
	var g: = recoil_gain * w

	if blind_take_w > 0.002:
		g = lerpf(g, minf(g, BLIND_POSE.RECOIL_MOST * w), blind_take_w)
	var anchored: = RECOIL_MOUNT_HOLD * clampf(mount, 0.0, 1.0) if bipod_weapon else 0.0





	var heavy: = RECOIL_HEAVY_WEAPON if exact_grips else 1.0
	_recoil_weapon = _fire_kick(0, now) * g * (1.0 - anchored) * heavy
	_recoil_angles = _fire_kick(1, now) * g * (1.0 - anchored) * heavy
	var torso: = _fire_kick(2, now) * g
	var head: = _fire_kick(4, now) * g







	if recoil_gain >= RECOIL_HIPS_FROM and _legs.size() >= 2:
		var hips: = _fire_kick(3, now) * g * lerpf(1.0, RECOIL_LOW_HIPS, clampf(crouch, 0.0, 1.0))
		var boot0: = skel.get_bone_global_pose(_legs[0].ankle)
		var boot1: = skel.get_bone_global_pose(_legs[1].ankle)
		var hp: = skel.get_bone_global_pose(_hips)
		hp.origin += hips
		skel.set_bone_global_pose(_hips, hp)
		for i in 2:
			var boot: = boot0 if i == 0 else boot1
			_solve_leg(skel, _legs[i], boot.origin, FWD)
			skel.set_bone_global_pose(_legs[i].ankle, boot)

	for i in _spine.size():
		var share: float = SPINE_SHARE[i] if i < SPINE_SHARE.size() else 0.3
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, torso.x * share)
		_rotate_global(skel, _spine[i], FWD, torso.z * share)
	_rotate_global(skel, _head, PITCH_FWD_AXIS, head.x)


func _apply_flinch(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return




	var lat: = 0.0
	if flinch_from.length_squared() > 0.01:
		var d: = skel.global_transform.basis.inverse() * flinch_from.normalized()
		lat = clampf(d.x, -1.0, 1.0)

	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, FLINCH_SPINE * w * share)
		_rotate_global(skel, _spine[i], FWD, FLINCH_SPINE * 0.55 * lat * w * share)
	_rotate_global(skel, _hips, PITCH_FWD_AXIS, FLINCH_HIP * w)
	_rotate_global(skel, _neck, PITCH_FWD_AXIS, FLINCH_NECK * w)
	_rotate_global(skel, _head, PITCH_FWD_AXIS, FLINCH_HEAD * w)
	_rotate_global(skel, _neck, Vector3.UP, - FLINCH_AWAY * lat * w)









func _apply_hit(skel: Skeleton3D, w: float, legs: = true) -> void :
	if _spine.is_empty() or _hips < 0:
		return
	var jx: = HitReact.soft(hit_j.x) * w
	var jt: = HitReact.soft(hit_j.y) * w
	var jz: = HitReact.soft(hit_j.z) * w
	var bx: = HitReact.soft(hit_b.x) * w
	var bh: = maxf(HitReact.soft(hit_b.y), 0.0) * w
	var bz: = HitReact.soft(hit_b.z) * w



	if maxf(maxf(absf(jx), absf(jt)), maxf(absf(jz), bh)) < HitReact.DRAW_FLOOR:
		return
	var run: = clampf(hit_run, 0.0, 1.0)
	var low: = clampf(crouch, 0.0, 1.0)
	var drop: = lerpf(HitReact.DROP_STAND, HitReact.DROP_RUN, run) * bh * (1.0 - 0.6 * low)


	if legs and _legs.size() >= 2 and drop > HitReact.DROP_FLOOR:
		var boot0: = skel.get_bone_global_pose(_legs[0].ankle)
		var boot1: = skel.get_bone_global_pose(_legs[1].ankle)
		var hp: = skel.get_bone_global_pose(_hips)
		hp.origin += Vector3(bx * HitReact.HIP_SHIFT, - drop, bz * HitReact.HIP_SHIFT)
		hp.basis = Basis(FWD, - HitReact.BANK * 0.35 * jx) * hp.basis
		skel.set_bone_global_pose(_hips, hp)
		for i in 2:
			var boot: = boot0 if i == 0 else boot1
			_solve_leg(skel, _legs[i], boot.origin, FWD)
			skel.set_bone_global_pose(_legs[i].ankle, boot)
	var gain: = 1.0 + HitReact.RUN_GAIN * run
	var pitch: = (HitReact.PITCH_PUSH * jz + HitReact.HUNCH * bh) * gain
	var bank: = - HitReact.BANK * jx
	var twist: = HitReact.TWIST * jt


	var even: = _spine.size() != SPINE_SHARE.size()
	for i in _spine.size():
		var share: float = 1.0 / float(_spine.size()) if even else SPINE_SHARE[i]
		var q: = Quaternion(Vector3.UP, twist * share) * Quaternion(FWD, bank * share)\
		* Quaternion(PITCH_FWD_AXIS, pitch * share)
		var ang: = q.get_angle()
		if ang > 0.0004:
			_rotate_global(skel, _spine[i], q.get_axis().normalized(), ang)

	_rotate_global(skel, _neck, PITCH_FWD_AXIS, - HitReact.HEAD_WHIP * jz * 0.6)
	var hq: = Quaternion(FWD, HitReact.BANK * 0.5 * jx) * Quaternion(PITCH_FWD_AXIS, 
		- HitReact.HEAD_WHIP * jz * 0.4 + HitReact.HUNCH * 0.3 * bh)
	var ha: = hq.get_angle()
	if ha > 0.0004:
		_rotate_global(skel, _head, hq.get_axis().normalized(), ha)


	if blind <= 0.002:
		var jolt: = clampf(absf(jz) + absf(jx) + absf(jt), 0.0, 1.2)
		_recoil_angles.x += HitReact.MUZZLE_DIP * jolt * (1.0 - clampf(mount, 0.0, 1.0))












func _apply_duck_body(skel: Skeleton3D, w: float) -> void :
	var c: = duck_clip
	if c == null or _hips < 0 or _legs.size() < 2 or _spine.is_empty()\
	or not _duck_bones(skel):
		return
	var side: = duck_side
	var x: = duck_x
	var low: = clampf(crouch, 0.0, 1.0)
	var still: = clampf(duck_still, 0.0, 1.0)


	var boot0: = skel.get_bone_global_pose(_legs[0].ankle)
	var boot1: = skel.get_bone_global_pose(_legs[1].ankle)
	var hp: = skel.get_bone_global_pose(_hips)
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).origin












	var lean: = atan2(chest.z - hp.origin.z, chest.y - hp.origin.y)
	var pitch: = c.hips_pitch_at(side, x)
	var fold: = 1.0
	if pitch > 0.01:
		fold = clampf((pitch - maxf(lean - c.lean0, 0.0)) / pitch, 0.0, 1.0)
	var reach: = clampf((hp.origin.y - minf(boot0.origin.y, boot1.origin.y))
		/ maxf(c.reach0, 0.05), 0.0, 1.0)
	var stance: = Vector2(boot0.origin.x - boot1.origin.x, 
		boot0.origin.z - boot1.origin.z).length()
	var step: = clampf(1.0 - (stance - c.stance0) / DUCK_STANCE_SPAN, 0.0, 1.0)
	var sink_w: = w * reach * lerpf(1.0, DUCK_LOW_SINK, low) * lerpf(DUCK_RUN_SINK, 1.0, still)
	var fold_w: = w * fold * lerpf(1.0, DUCK_LOW_FOLD, low) * lerpf(DUCK_RUN_FOLD, 1.0, still)
	var legs_w: = w * still * lerpf(1.0, DUCK_LOW_TURN, low)
	var step_w: = legs_w * step
	var stepping: = c.step_foot if side == DuckAnim.AUTHORED else 1 - c.step_foot


	var move: = c.hips_move_at(side, x)
	var drift: = legs_w * lerpf(0.5, 1.0, step) * DUCK_DRIFT
	var yaw: = Quaternion(Vector3.UP, c.hips_yaw_at(side, x) * legs_w)
	hp.origin += Vector3(move.x * drift, move.y * sink_w, move.z * drift)
	hp.basis = Basis(yaw * Quaternion.IDENTITY.slerp(c.hips_swing_at(side, x), fold_w))\
	* hp.basis
	skel.set_bone_global_pose(_hips, hp)
	_duck_turn = yaw



	var knee_fwd: = yaw * FWD
	for i in 2:
		var boot: = boot0 if i == 0 else boot1
		var fw: = step_w if i == stepping else legs_w
		_solve_leg(skel, _legs[i], boot.origin + c.foot_move_at(side, i, x) * step_w, knee_fwd)
		var fp: = skel.get_bone_global_pose(_legs[i].ankle)
		fp.basis = Basis(Quaternion.IDENTITY.slerp(c.foot_turn_at(side, i, x), fw))\
		* boot.basis
		skel.set_bone_global_pose(_legs[i].ankle, fp)


	var hunch_w: = w * lerpf(1.0, DUCK_LOW_HUNCH, low)
	for b in _duck_spine.size():
		var bone: = _duck_spine[b]
		if bone >= 0:
			skel.set_bone_pose_rotation(bone, skel.get_bone_pose_rotation(bone)
				* Quaternion.IDENTITY.slerp(c.spine_at(side, b, x), hunch_w))




func _apply_duck_arm(skel: Skeleton3D, w: float) -> void :
	var c: = duck_clip
	if c == null or not _duck_bones(skel):
		return
	for b in _duck_arm_bones.size():
		var bone: = _duck_arm_bones[b]
		if bone >= 0:
			skel.set_bone_pose_rotation(bone, skel.get_bone_pose_rotation(bone)
				.slerp(c.arm_at(duck_side, b, duck_x), w))






func _duck_yield() -> float:
	var y: = maxf(maxf(dive, vault), maxf(ride, trench_traverse))
	y = maxf(y, maxf(ladder, _slide_enter()))
	y = maxf(y, maxf(melee, heal_take))
	y = maxf(y, maxf(ragdoll, rise_take))
	y = maxf(y, maxf(surrender, bound))
	y = maxf(y, maxf(blast_flail, blast_tuck))
	y = maxf(y, maxf(seated, maxf(ride_seat, maxf(ride_kneel, ride_rope))))


	y = maxf(y, prone)
	return clampf(y, 0.0, 1.0)





func _duck_hands_busy() -> float:
	var h: = maxf(maxf(throw_blend, rpg_blend), maxf(drag, medic))
	h = maxf(h, maxf(maxf(dig, mortar_load), maxf(salvage, binos)))
	h = maxf(h, maxf(barrow_w, mortar_sight))
	h = maxf(h, maxf(maxf(sign_blend, escort_touch), maxf(wall_brush, carry)))
	h = maxf(h, maxf(maxf(aim_blend, blind), maxf(mount, brace)))
	h = maxf(h, maxf(rescue_take, lmg_reload_w))
	h = maxf(h, maxf(stretcher_w, crate_drill))
	h = maxf(h, atgm_hands)
	return clampf(h, 0.0, 1.0)




func _duck_bones(skel: Skeleton3D) -> bool:
	if _duck_spine.is_empty():
		for name in DuckAnim.SPINE:
			_duck_spine.append(skel.find_bone(name))
		for name in DuckAnim.ARM:
			_duck_arm_bones.append(skel.find_bone(name))
	return _duck_spine.find(-1) < 0 and _duck_arm_bones.find(-1) < 0








func _apply_flail(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_UP_AXIS, FLAIL_ARCH * w * share * 3.0)
	_rotate_global(skel, _hips, PITCH_UP_AXIS, FLAIL_ARCH * 0.5 * w)
	_rotate_global(skel, _neck, PITCH_UP_AXIS, FLAIL_HEAD * 0.4 * w)
	_rotate_global(skel, _head, PITCH_UP_AXIS, FLAIL_HEAD * 0.6 * w)
	for i in 2:
		var sd: = 1.0 if i == 0 else -1.0
		_rotate_global(skel, _arm_up[i], Vector3(0, 0, 1), FLAIL_SPREAD * sd * w)
		_rotate_global(skel, _arm_up[i], PITCH_UP_AXIS, FLAIL_ARM * w)
		_rotate_global(skel, _arm_lo[i], PITCH_UP_AXIS, FLAIL_ARM * 0.28 * w)



	for leg in _legs:
		_rotate_global(skel, leg.hip, PITCH_FWD_AXIS, FLAIL_LEG * w)
		_rotate_global(skel, leg.knee, PITCH_FWD_AXIS, FLAIL_LEG * 1.3 * w)





func _apply_tuck(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, TUCK_SPINE * w * share * 3.0)
	_rotate_global(skel, _hips, PITCH_FWD_AXIS, TUCK_SPINE * 0.4 * w)
	_rotate_global(skel, _neck, PITCH_FWD_AXIS, TUCK_HEAD * 0.45 * w)
	_rotate_global(skel, _head, PITCH_FWD_AXIS, TUCK_HEAD * 0.55 * w)
	for i in 2:
		var sd: = 1.0 if i == 0 else -1.0
		_rotate_global(skel, _arm_up[i], PITCH_FWD_AXIS, TUCK_ARM * w)
		_rotate_global(skel, _arm_up[i], Vector3(0, 0, 1), TUCK_ARM * 0.4 * sd * w)
		_rotate_global(skel, _arm_lo[i], PITCH_FWD_AXIS, TUCK_ELBOW * w)




	for k in _legs.size():
		var leg: Dictionary = _legs[k]
		var bias: = 1.0 if k == 0 else 0.82
		_rotate_global(skel, leg.hip, PITCH_UP_AXIS, TUCK_HIP * bias * w)
		_rotate_global(skel, leg.knee, PITCH_FWD_AXIS, TUCK_KNEE * bias * w)





func _apply_rise(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, RISE_FOLD * w * share * 3.0)


	_rotate_global(skel, _neck, PITCH_UP_AXIS, RISE_FOLD * 0.5 * w)
	_rotate_global(skel, _head, PITCH_UP_AXIS, RISE_FOLD * 0.4 * w)

	_rotate_global(skel, _arm_up[LEFT], PITCH_FWD_AXIS, RISE_REACH * w)
	_rotate_global(skel, _arm_up[LEFT], Vector3(0, 0, 1), RISE_REACH * 0.4 * w)
	_rotate_global(skel, _arm_lo[LEFT], PITCH_FWD_AXIS, RISE_REACH * 0.3 * w)

	if not _legs.is_empty():
		_rotate_global(skel, _legs[0].hip, PITCH_UP_AXIS, RISE_FOLD * 0.7 * w)
		_rotate_global(skel, _legs[0].knee, PITCH_FWD_AXIS, RISE_FOLD * 1.1 * w)







func _apply_daze(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _hips < 0:
		return
	var c: = stagger_phase
	var u: = 1.0 / Soldier.MODEL_SCALE



	var slump: = w * (1.0 - maxf(aim_blend, blind))

	_daze_hand_w = DazeMotion.hand(c) * slump * (1.0 - _duck_hands_busy())
	var bal: = DazeMotion.balance(c)
	var trip: = DazeMotion.stumble(c)

	var side: = (DazeMotion.SWAY_SIDE * bal.x + DazeMotion.TRIP_SIDE * trip.x) * w
	var fore: = (DazeMotion.SWAY_FORE * bal.y + DazeMotion.TRIP_FORE * trip.z) * w
	var dip: = DazeMotion.SLUMP_DIP * slump + DazeMotion.TRIP_DIP * trip.y * w




	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	var still: = 1.0 - clampf((planar_speed - 0.15) / 0.3, 0.0, 1.0)
	var step: = DazeMotion.trip_step(c) * (w * still)
	var stepper: = -1
	if step != Vector3.ZERO and feet.size() == 2:

		stepper = 0 if (feet[0].origin.x > feet[1].origin.x) == (step.x > 0.0) else 1
	var at: Array[Vector3] = []
	for i in feet.size():
		at.append(feet[i].origin + (step * u if i == stepper else Vector3.ZERO))




	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin += Vector3(side, - dip, fore) * u
	skel.set_bone_global_pose(_hips, hp)
	var sink: = 0.0
	for i in _legs.size():
		var leg: Dictionary = _legs[i]
		var d: Vector3 = at[i] - skel.get_bone_global_pose(leg.hip).origin
		var reach: float = float(leg.l1) + float(leg.l2) - 0.012
		var flat: = d.x * d.x + d.z * d.z
		if flat < reach * reach:
			sink = maxf(sink, - d.y - sqrt(reach * reach - flat))
	if sink > 0.0:
		hp.origin.y -= sink
		skel.set_bone_global_pose(_hips, hp)

	for i in _legs.size():
		_solve_leg(skel, _legs[i], at[i])
		var fp: = skel.get_bone_global_pose(_legs[i].ankle)
		fp.basis = feet[i].basis
		skel.set_bone_global_pose(_legs[i].ankle, fp)




	var lean_roll: = - atan(side / DazeMotion.HIP_H)
	var lean_pitch: = atan(fore / DazeMotion.HIP_H)
	var share: = 1.0 / float(_spine.size())
	var q: = Quaternion(PITCH_FWD_AXIS, (lean_pitch + DazeMotion.SLUMP_SPINE * slump) * share)\
	* Quaternion(FWD, lean_roll * share)
	var ang: = q.get_angle()
	if ang > 0.0004:

		var axis: = q.get_axis().normalized()
		for b in _spine:
			_rotate_global(skel, b, axis, ang)




	var hq: = Quaternion(Vector3.UP, DazeMotion.LOOK_YAW * DazeMotion.look(c) * slump)\
	* Quaternion(PITCH_FWD_AXIS, DazeMotion.SLUMP_HEAD * slump
		- lean_pitch * DazeMotion.HEAD_LEVEL)\
		* Quaternion(FWD, - lean_roll * DazeMotion.HEAD_LEVEL)
	var ha: = hq.get_angle()
	if ha > 0.0004:
		_rotate_global(skel, _head, hq.get_axis().normalized(), ha)





func _ease_wounds(delta: float) -> void :
	_press = move_toward(_press, press_want, delta / (WOUND_STAY.PRESS_IN
		if press_want > _press else WOUND_STAY.PRESS_OUT))
	_guard = move_toward(_guard, guard_want, delta / (0.3 if guard_want > _guard else 0.45))
	_hunch = move_toward(_hunch, hunch_want, delta / 0.25)



func _apply_hunch(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var a: = WOUND_STAY.HUNCH * w / float(_spine.size())
	for bone in _spine:
		_rotate_global(skel, bone, PITCH_FWD_AXIS, a)






func _apply_press(skel: Skeleton3D, w: float) -> void :
	if _press_bone_row != press_row:
		_press_bone_row = press_row
		_press_bone = skel.find_bone(String(BloodBody.LIMBS[press_row][0]))\
		if press_row >= 0 and press_row < BloodBody.LIMBS.size() else -1
	if _press_bone < 0 or _hand.size() <= LEFT or _hand[LEFT] < 0:
		return
	var bp: = skel.get_bone_global_pose(_press_bone)
	var out: = bp.basis * press_out
	if out.length_squared() < 1e-08:
		return
	out = out.normalized()
	var at: = bp * press_local + out * (WOUND_STAY.PRESS_OFF / Soldier.MODEL_SCALE)

	var P: = - out
	var T: = Vector3.DOWN - P * P.dot(Vector3.DOWN)
	if T.length_squared() < 1e-06:
		T = FWD - P * P.dot(FWD)
	T = T.normalized()
	var L: = T.cross(P)
	_solve_arm_to(skel, LEFT, at - L * FIST.x - P * FIST.y, WOUND_STAY.PRESS_ELBOW, w)
	var hb: int = _hand[LEFT]
	var rest: = skel.get_bone_global_rest(hb).basis
	var want: = (Basis(L, P, T) * FIST_REST_L * rest).orthonormalized()
	var hp: = skel.get_bone_global_pose(hb)
	hp.basis = hp.basis.orthonormalized().slerp(want, clampf(w, 0.0, 1.0))
	skel.set_bone_global_pose(hb, hp)





func _apply_guard(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var c: = _spine[_spine.size() - 1]
	var cg: = skel.get_bone_global_pose(c)
	var cd: = cg.basis.orthonormalized() * skel.get_bone_global_rest(c).basis.orthonormalized().inverse()
	_solve_arm_to(skel, LEFT, cg.origin + cd * WOUND_STAY.GUARD_AT, 
		WOUND_STAY.GUARD_ELBOW, w)







func _apply_daze_hand(skel: Skeleton3D, w: float) -> void :
	if _head < 0:
		return
	var hg: = skel.get_bone_global_pose(_head)
	var dev: = hg.basis * skel.get_bone_global_rest(_head).basis.inverse()
	_solve_arm_to(skel, LEFT, hg.origin + dev * (DAZE_HAND_AT / Soldier.MODEL_SCALE), 
		DAZE_HAND_ELBOW, w)










func _apply_drown(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _hips < 0:
		return
	var c: = drown_t + drown_seed
	var gone: = DrownMotion.under(drown_t, drown_len)
	var keep: = 1.0 - gone
	var u: = 1.0 / Soldier.MODEL_SCALE


	var share: = 1.0 / float(_spine.size())
	var q: = Quaternion(PITCH_FWD_AXIS, - DrownMotion.LEAN_BACK * (1.0 + 0.4 * gone) * share)\
	* Quaternion(FWD, - DrownMotion.ROLL * DrownMotion.roll(c) * keep * share)
	var ang: = q.get_angle() * w
	if ang > 0.0004:
		var axis: = q.get_axis().normalized()
		for b in _spine:
			_rotate_global(skel, b, axis, ang)

	_rotate_global(skel, _neck, PITCH_UP_AXIS, DrownMotion.HEAD_BACK * 0.4 * w)
	_rotate_global(skel, _head, PITCH_UP_AXIS, 
		DrownMotion.HEAD_BACK * (0.6 + 0.4 * gone) * w)
	_rotate_global(skel, _head, Vector3.UP, 
		DrownMotion.HEAD_LOOK * DrownMotion.look(c) * keep * w)


	for i in _legs.size():
		var k: = DrownMotion.kick(c, i)
		_rotate_global(skel, _legs[i].hip, PITCH_UP_AXIS, 
			DrownMotion.KICK * (0.5 + 0.4 * k) * w)
		_rotate_global(skel, _legs[i].knee, PITCH_FWD_AXIS, 
			DrownMotion.KICK * (1.0 + 0.6 * k) * w)


	for arm in [LEFT, RIGHT]:
		if arm >= _arm_up.size() or _arm_up[arm] < 0:
			continue
		var sh: = skel.get_bone_global_pose(_arm_up[arm]).origin
		var h: = DrownMotion.hand(c, arm, gone)
		var sgn: = 1.0 if arm == LEFT else -1.0
		_solve_arm_to(skel, arm, sh + Vector3(h.x * sgn, h.y, h.z) * u, 
			Vector3(DrownMotion.ELBOW.x * sgn, DrownMotion.ELBOW.y, DrownMotion.ELBOW.z), w)




func _update_rifle(skel: Skeleton3D) -> void :
	if rifle_node == null or _spine.is_empty():
		return
	clearance_shift = 0.0

	dive_hold = DiveTake.hold_w(self) if dive > 0.002 else 0.0
	if jam_on or jam_w > 0.0:
		_jam_tick()


	if prone > 0.002 and downed <= 0.002 and not _thrown:
		_prone_rifle(skel)
		return


	var cleared: = false
	var _placed_apart: = false
	var chest_bone: int = _spine[_spine.size() - 1]
	var chest_pose: = skel.get_bone_global_pose(chest_bone)


	var down: = low_ready()
	if GunFit.on and stock_jam > 0.0 and down >= 0.998:

		stock_jam = 0.0
		_stock_jam_want = 0.0



	var down_pos: = LOW_READY_POS + Vector3(0, 0, carry_out)
	var down_basis: = Basis(Vector3.UP, LOW_READY_YAW) * Basis(Vector3(1, 0, 0), LOW_READY_PITCH)


	var gate_pos: = down_pos
	var gate_basis: = down_basis
	if GunFit.on:
		var tuck: = gun_fit.tuck(self, skel, chest_pose.origin, chest_pose.origin + down_pos, down_basis, 
			chest_pose.origin + RIFLE_OFFSET + Vector3(0, 0, aim_out), Basis(Vector3(1, 0, 0), RIFLE_REST_PITCH), down)
		if tuck > 0.002:
			var up: float = gun_fit.up_w
			gate_pos = down_pos.lerp(GunFit.tuck_pos(self), tuck)
			gate_basis = down_basis.slerp(GunFit.tuck_basis(self), tuck)
			down_pos = down_pos.lerp(GunFit.ready_pos(self).lerp(GunFit.tuck_pos(self), up), tuck)
			down_basis = down_basis.slerp(GunFit.ready_basis(self).slerp(GunFit.tuck_basis(self), up), tuck)
	var seat: = (RIFLE_OFFSET + Vector3(0, 0, aim_out)).lerp(down_pos, down)
	var origin: = chest_pose.origin + seat
	var basis: = Basis(Vector3(1, 0, 0), RIFLE_REST_PITCH)
	if down > 0.002:
		basis = basis.slerp(down_basis, down)


	if sign_kind == Sign.HIGH_FIVE and sign_blend > 0.002:
		var off: = 1.0 if _sign_arm == RIGHT else -1.0
		basis = basis.slerp(Basis(Vector3.UP, FIVE_MUZZLE_YAW * off)
			* Basis(Vector3(1, 0, 0), FIVE_MUZZLE_PITCH), clampf(sign_blend, 0.0, 1.0))



	if squeeze > 0.002 and down > 0.002:
		basis = basis.slerp(Basis(Vector3.UP, FIVE_MUZZLE_YAW)
			* Basis(Vector3(1, 0, 0), FIVE_MUZZLE_PITCH), squeeze * down)
	if _thrown:















		var dev: = chest_pose.basis\
		* skel.get_bone_global_rest(chest_bone).basis.inverse()
		origin = chest_pose.origin + dev * seat
		basis = dev * basis



	if _duck_turn != Quaternion.IDENTITY:
		origin = chest_pose.origin + _duck_turn * seat
		basis = Basis(_duck_turn) * basis
	if aid_take_w > 0.002 and aid_take_ref != null and downed <= 0.002 and _hips >= 0 and _legs.size() >= 2:



		_placed_apart = true
		var rest_at: Transform3D = aid_take_ref.rifle_at(self, skel)
		if rest_at.origin != Vector3.ZERO:
			basis = rest_at.basis
			origin = rest_at.origin
	elif downed > 0.002 and drag_lap and _hips >= 0 and _legs.size() >= 2:


		_placed_apart = true
		var lap: Transform3D = DRAG_POSE.lap(self, skel)
		basis = basis.slerp(lap.basis, downed)
		origin = origin.lerp(lap.origin, downed)
	elif downed > 0.002:



















		var g: = skel.global_transform

		var long: = g.basis.y
		long.y = 0.0
		if long.length_squared() < 0.0004:



			long = g.basis.z
			long.y = 0.0
		long = long.normalized() if long.length_squared() > 0.0004 else Vector3(0, 0, 1)
		var lay: Vector3 = g * chest_pose.origin
		lay += long.cross(Vector3.UP).normalized() * DOWN_RIFLE_SIDE
		lay.y = ground_y + DOWN_RIFLE_LIFT



		var flat: = Transform3D(Basis.looking_at(long, Vector3.UP), lay)
		var want: = g.affine_inverse() * flat
		basis = basis.slerp(want.basis.orthonormalized(), downed)
		origin = origin.lerp(want.origin, downed)
	elif revive_hang > 0.002:
		_placed_apart = true






		var hang: = Basis(Vector3(0, 1, 0), deg_to_rad(96.0))\
		* Basis(Vector3(1, 0, 0), deg_to_rad(24.0))
		var back: = Vector3(-0.02, -0.04, -0.19)
		var at: = chest_pose.origin + back
		if _thrown:
			var hdev: = chest_pose.basis\
			* skel.get_bone_global_rest(chest_bone).basis.inverse()
			at = chest_pose.origin + hdev * back
			hang = hdev * hang
		basis = basis.slerp(hang.orthonormalized(), revive_hang)
		origin = origin.lerp(at, revive_hang)
	elif vault > 0.002 and vault_clip != null:
		_placed_apart = true





		var vw: = vault
		var vside: = 1.0 if vault_hand == LEFT else -1.0
		var vtuck: = Basis(Vector3.UP, VAULT_RIFLE_YAW * vside)\
		* Basis(Vector3(1, 0, 0), VAULT_RIFLE_PITCH)
		basis = basis.slerp(vtuck, vw)
		origin = origin.lerp(chest_pose.origin + Vector3(
			VAULT_RIFLE_POS.x * vside, VAULT_RIFLE_POS.y, VAULT_RIFLE_POS.z), vw)
	elif slide > 0.002:
		_placed_apart = true



		var sw: = _slide_shape()
		var side: = 1.0 if slide_side >= 0.0 else -1.0
		var tucked: = Basis(Vector3.UP, SLIDE_RIFLE_YAW * side)\
		* Basis(Vector3(1, 0, 0), SLIDE_RIFLE_PITCH)\
		* Basis(FWD, SLIDE_RIFLE_ROLL * side)
		basis = basis.slerp(tucked, sw)
		origin = origin.lerp(chest_pose.origin + Vector3(
			SLIDE_RIFLE_POS.x * side, SLIDE_RIFLE_POS.y, SLIDE_RIFLE_POS.z), sw)
	elif rpg_blend > 0.002 and rpg_node != null:
		_placed_apart = true




		var hang_w: = 1.0 - _rpg_hands_back()


		var hang: = Basis(Vector3.UP, deg_to_rad(-12.0))\
		* Basis(Vector3(1, 0, 0), deg_to_rad(78.0)) * Basis(FWD, PI)
		basis = basis.slerp(hang, hang_w)
		origin = origin.lerp(chest_pose.origin + RPG_RIFLE_HANG, hang_w)
	elif drag > 0.002 or drag_take_w * drag_arms > 0.002 or medic > 0.002 or dig > 0.002 or trench_traverse > 0.002\
	or ride_rope > 0.002 or stretcher_w > 0.002 or barrow_w > 0.002\
	or crate_drill > 0.002 or mortar_load > 0.002 or mortar_sight > 0.002\
	or binos > 0.002 or mortar_kneel > 0.002 or (aid_w > 0.002 and aid_act == 1)\
	or rope_hands > 0.002 or gun_sling > 0.002 or atgm_hands > 0.002 or carry2_w > 0.002:
		_placed_apart = true






		var busy: = maxf(maxf(maxf(maxf(maxf(maxf(maxf(drag, medic), dig), trench_traverse), 
			ride_rope), stretcher_w), barrow_w), crate_drill)
		busy = maxf(busy, maxf(maxf(mortar_load, mortar_kneel), maxf(mortar_sight, binos)))
		if aid_act == 1:
			busy = maxf(busy, aid_w)

		busy = maxf(busy, rope_hands)

		busy = maxf(busy, gun_sling)

		busy = maxf(busy, atgm_hands)

		busy = maxf(busy, carry2_w)

		busy = maxf(busy, drag_take_w * drag_arms)
		var slung: = Basis(Vector3(0, 1, 0), deg_to_rad(96.0))\
		* Basis(Vector3(1, 0, 0), deg_to_rad(24.0))
		basis = basis.slerp(slung, busy)
		origin = origin.lerp(chest_pose.origin + Vector3(-0.02, -0.04, -0.19), busy)


	elif aim_blend > 0.002 or blind > 0.002 or brace > 0.002 or mount > 0.002 or blind_take_w > 0.002:







		if blind > 0.002:
			origin += Vector3(0.0, BLIND_LIFT, BLIND_REACH) * blind



		if bipod_weapon and mount > 0.002 and parapet.x < INF:
			var supported: = Basis.looking_at( - _lip_bearing(skel), Vector3.UP)
			basis = basis.slerp(supported, mount)
		var local_target: Vector3 = skel.global_transform.affine_inverse() * aim_target


		var stock: = 0.0
		var pocket: = origin
		if stock_on and aim_blend > 0.002:
			stock = aim_blend * (1.0 - clampf(blind, 0.0, 1.0))
			pocket = _stock_pocket(skel, chest_bone, chest_pose)
		var d: = local_target - (pocket if stock > 0.002 else origin)
		if d.length_squared() > 0.25:

			var aimed: = Basis.looking_at( - d.normalized(), Vector3.UP)





			basis = basis.slerp(aimed, maxf(aim_blend * _aim_front(d), blind))
		if stock > 0.002:
			var seated: = pocket - basis * butt_local
			var jdt: = 0.0 if _stock_jam_clock < 0.0 else clampf(_t - _stock_jam_clock, 0.0, 0.1)
			_stock_jam_clock = _t
			if GunFit.on:




				var full: = basis
				if d.length_squared() > 0.25:
					full = Basis.looking_at( - d.normalized(), Vector3.UP)
				var probe: = _over_the_lip(skel, pocket - full * butt_local, full, false)
				stock_jam = gun_fit.gate(self, GunFit.depth(self, skel.global_transform, probe, full), stock_jam, jdt)
				_stock_jam_want = stock_jam
			else:
				var jam: = _barrel_jam(skel.global_transform, seated, basis)
				if jam > STOCK_JAM_ON:
					_stock_jam_want = 1.0
				elif jam < STOCK_JAM_OFF:
					_stock_jam_want = 0.0
				stock_jam = move_toward(stock_jam, _stock_jam_want, jdt / STOCK_JAM_EASE)
			origin = origin.lerp(seated, stock * _aim_front(d))
			if stock_jam > 0.002 and not GunFit.on:


				var down_w: = stock_jam * stock
				origin = origin.lerp(chest_pose.origin + down_pos, down_w)
				basis = basis.slerp(down_basis, down_w)
		elif stock_jam > 0.0:
			if GunFit.on:


				var gdt: = 0.0 if _stock_jam_clock < 0.0 else clampf(_t - _stock_jam_clock, 0.0, 0.1)
				_stock_jam_clock = _t
				stock_jam = move_toward(stock_jam, 0.0, gdt / GunFit.GATE_AIM)
			else:
				stock_jam = 0.0
			_stock_jam_want = stock_jam
		if GunFit.on and stock_jam > 0.002:


			var gate_w: = stock_jam * (1.0 - clampf(blind, 0.0, 1.0)) * (1.0 - blind_take_w)
			origin = origin.lerp(chest_pose.origin + gate_pos, gate_w)
			basis = basis.slerp(gate_basis, gate_w)




		origin = _over_the_lip(skel, origin, basis)
		if blind > 0.002 and BlindFireAnim.enabled and blind_take_w < 0.998:
			var overhead: = _blind_weapon(skel, basis)
			var bw: = blind * (1.0 - blind_take_w)
			origin = origin.lerp(overhead.origin, bw)
			basis = basis.slerp(overhead.basis, bw)

		if blind_take_w > 0.002 and _hand.size() > RIGHT and _hand[RIGHT] >= 0:
			var tx: Transform3D = BLIND_POSE.rifle(self, skel)
			origin = origin.lerp(tx.origin, blind_take_w)
			basis = basis.slerp(tx.basis, blind_take_w)
		if defence > 0.002 and TrenchRuns.polish_on and blind <= 0.002 and mount <= 0.002:
			var fitted: = origin
			for pass_i in 3:
				for hand in [LEFT, RIGHT]:
					var wrist: = fitted + basis * blind_grip(hand)
					fitted += _within_reach(skel, wrist, hand) - wrist
			origin = origin.lerp(fitted, defence)




		if _recoil_angles != Vector3.ZERO or _recoil_weapon != Vector3.ZERO:
			basis = basis * Basis(Vector3.RIGHT, _recoil_angles.x)\
			* Basis(FWD, _recoil_angles.z)
			origin += basis * _recoil_weapon




		if blind_take_w > 0.002 and blind_ref != null:
			var grip_at: = origin + basis * grip_r
			var lv: Basis = BLIND_POSE.level(basis.orthonormalized(), float(blind_ref.floor_now))
			basis = basis.orthonormalized().slerp(lv, blind_take_w).orthonormalized()
			origin = grip_at - basis * grip_r






		if jam_w > 0.002:
			var jx: = _jam_seat(skel, chest_pose, Transform3D(basis, origin))
			basis = jx.basis
			origin = jx.origin
		uncleared_x = Transform3D(basis, origin)
		_clear_basis = basis




		_fit_pass = GunFit.on and blind <= 0.002
		origin = _clear_the_mass(skel, origin, basis)
		_fit_pass = false
		basis = _clear_basis
		var eased: = _ease_clear(Transform3D(basis, origin))
		cleared_x = eased
		basis = eased.basis
		origin = eased.origin
		cleared = true





	var oh: = _one_handed()
	if oh > 0.002 and downed <= 0.002:





		var low: = wall_brush if run_style == RunStyle.ONE_HAND_HIGH else 1.0
		var pitch: float = RUN_LOW_PITCH if low >= 1.0\
		else lerpf(RUN_HIGH_PITCH, RUN_LOW_PITCH, low)
		var roll: float = RUN_LOW_ROLL if low >= 1.0\
		else lerpf(RUN_HIGH_ROLL, RUN_LOW_ROLL, low)
		var pos: Vector3 = RUN_LOW_POS if low >= 1.0\
		else RUN_HIGH_POS.lerp(RUN_LOW_POS, low)



		var swing: = sin(gait_phase) * gait * 0.1
		var carried: = Basis(Vector3(1, 0, 0), pitch)\
		* Basis(Vector3(0, 0, 1), roll + swing * 1.6)
		var at: = chest_pose.origin + pos + Vector3(0.0, swing * 0.5, 0.0)



		var duck_share: = clampf(_duck_arm_w / oh, 0.0, 1.0)
		if duck_share > 0.002:
			carried = carried.slerp(Basis(_duck_turn) * Basis(Vector3(1, 0, 0), DUCK_RIFLE_PITCH)
				* Basis(Vector3(0, 0, 1), DUCK_RIFLE_ROLL), duck_share)
			at = at.lerp(chest_pose.origin + _duck_turn * DUCK_RIFLE_POS, duck_share)
		basis = basis.slerp(carried, oh)
		origin = origin.lerp(at, oh)




	var sling_w: float = maxf(throw_blend if toss_style != 0 or throw_slung else 0.0, plant_w)
	if sling_w > 0.002:
		_placed_apart = true
		var sling: = Basis(FWD, TOSS_RIFLE_LEAN) * Basis(Vector3(1, 0, 0), deg_to_rad(78.0)) * Basis(FWD, PI)
		basis = basis.slerp(sling, sling_w)
		origin = origin.lerp(chest_pose.origin + TOSS_RIFLE_HANG, sling_w)



	if sign_sling > 0.002 and downed <= 0.002:
		_placed_apart = true
		var shang: = Basis(Vector3.UP, deg_to_rad(-12.0))\
		* Basis(Vector3(1, 0, 0), deg_to_rad(78.0)) * Basis(FWD, PI)
		basis = basis.slerp(shang, sign_sling)
		origin = origin.lerp(chest_pose.origin + RPG_RIFLE_HANG, sign_sling)




	if idle_arms > 0.002 and downed <= 0.002:
		_placed_apart = true
		var ihang: = Basis(Vector3.UP, deg_to_rad(-12.0))\
		* Basis(Vector3(1, 0, 0), deg_to_rad(78.0)) * Basis(FWD, PI)
		basis = basis.slerp(ihang, idle_arms)
		origin = origin.lerp(chest_pose.origin + RPG_RIFLE_HANG, idle_arms)



	if rl_w > 0.002 and _hand.size() > RIGHT and _hand[RIGHT] >= 0 and downed <= 0.002:
		var rlx: Transform3D = RIFLE_LOCO_POSE.rifle(self, skel)
		origin = origin.lerp(rlx.origin, rl_w)
		basis = basis.slerp(rlx.basis, rl_w)

	if lip_take_w > 0.002 and _hand.size() > RIGHT and _hand[RIGHT] >= 0 and downed <= 0.002:
		var lpx: Transform3D = LIP_POSE.rifle(self, skel)
		origin = origin.lerp(lpx.origin, lip_take_w)
		basis = basis.slerp(lpx.basis, lip_take_w)

	if crouch_w > 0.002 and _hand.size() > RIGHT and _hand[RIGHT] >= 0 and downed <= 0.002:
		var crx: Transform3D = CROUCH_POSE.rifle(self, skel)
		origin = origin.lerp(crx.origin, crouch_w)
		basis = basis.slerp(crx.basis, crouch_w)

	if cqb_w > 0.002 and _hand.size() > RIGHT and _hand[RIGHT] >= 0 and downed <= 0.002:
		var cqx: Transform3D = CQB_POSE.rifle(self, skel)
		origin = origin.lerp(cqx.origin, cqb_w)
		basis = basis.slerp(cqx.basis, cqb_w)


	if run_cover_w > 0.002 and _hand.size() > RIGHT and _hand[RIGHT] >= 0 and downed <= 0.002:
		var rcx: Transform3D = RUN_COVER_POSE.rifle(self, skel)
		origin = origin.lerp(rcx.origin, run_cover_w)
		basis = basis.slerp(rcx.basis, run_cover_w)




	if dive_hold > 0.002:
		_placed_apart = true
		var dive_seat_b: = Basis(Vector3(1, 0, 0), RIFLE_REST_PITCH)
		if down > 0.002:
			dive_seat_b = dive_seat_b.slerp(down_basis, down)
		var dvx: Transform3D = DiveTake.rifle(self, skel, chest_bone, chest_pose, seat, dive_seat_b, 
			Transform3D(basis, origin), dive_hold)
		basis = dvx.basis
		origin = dvx.origin














	if not cleared and not _placed_apart and downed <= 0.002:
		if jam_w > 0.002:
			var jc: = _jam_seat(skel, chest_pose, Transform3D(basis, origin))
			basis = jc.basis
			origin = jc.origin
		uncleared_x = Transform3D(basis, origin)
		_clear_basis = basis



		if GunFit.on and oh <= 0.002:
			clearance_ok = true
		else:
			origin = _clear_the_mass(skel, origin, basis)
			basis = _clear_basis
		var eased: = _ease_clear(Transform3D(basis, origin), false)
		cleared_x = eased
		basis = eased.basis
		origin = eased.origin
	elif not cleared:
		uncleared_x = Transform3D(basis, origin)


		var eased: = _ease_clear(uncleared_x, false)
		cleared_x = eased
		basis = eased.basis
		origin = eased.origin

	_rifle_x = Transform3D(basis, origin)
	_place(rifle_node, _rifle_x)








func _stock_pocket(skel: Skeleton3D, chest_bone: int, chest_pose: Transform3D) -> Vector3:
	var dev: = (chest_pose.basis
		* skel.get_bone_global_rest(chest_bone).basis.inverse()).orthonormalized()
	var sh: = skel.get_bone_global_pose(_arm_up[RIGHT]).origin
	return sh + dev * (STOCK_POCKET + Vector3(0.0, 0.0, aim_out))




func _barrel_jam(gt: Transform3D, o: Vector3, b: Basis) -> float:
	if mass_boxes.is_empty():
		return 0.0
	var from_w: Vector3 = gt * (o + b * grip_l)
	var to_w: Vector3 = gt * (o + b * muzzle_local)
	var worst: = 0.0
	for box in mass_boxes:
		var a: AABB = box
		if a.has_point(from_w):
			worst = maxf(worst, from_w.distance_to(to_w))
			continue
		var hit: Variant = a.intersects_segment(from_w, to_w)
		if hit != null:
			worst = maxf(worst, (hit as Vector3).distance_to(to_w))
	return worst







func _aim_left_grip(skel: Skeleton3D, rifle: Transform3D, z_max: = -1.0) -> Vector3:
	var top: = grip_l.z if z_max < 0.0 else z_max
	if _arm_up[LEFT] < 0 or _arm_len <= 0.0:
		return Vector3(grip_l.x, grip_l.y, top)
	var s: = skel.get_bone_global_pose(_arm_up[LEFT]).origin
	var a: = rifle * Vector3(grip_l.x, grip_l.y, 0.0) - s
	var b: = rifle.basis * Vector3(0.0, 0.0, 1.0)
	var bb: = b.length_squared()
	var r: = _arm_len * AIM_REACH
	var ab: = a.dot(b)
	var disc: = ab * ab - bb * (a.length_squared() - r * r)
	var z: = minf(AIM_GRIP_Z_MIN, top)
	if disc >= 0.0 and bb > 1e-06:
		z = clampf(( - ab + sqrt(disc)) / bb, minf(AIM_GRIP_Z_MIN, top), top)
	return Vector3(grip_l.x, grip_l.y, z)














func _fit_to_weapon(skel: Skeleton3D) -> void :
	fit_back = 0.0
	fit_down = 0.0
	if not stock_on or rifle_node == null or _hips < 0 or _legs.size() < 2\
	or _spine.is_empty() or _arm_up.size() < 2 or _arm_up[RIGHT] < 0:
		return
	var rest_w: float = brace if parapet.x < INF else 0.0
	if bipod_weapon:
		rest_w = maxf(rest_w, mount)
	var operate: = clampf(maxf(aim_blend, brace), 0.0, 1.0)

	var keep: = (1.0 - clampf(blind, 0.0, 1.0)) * (1.0 - clampf(reach_short / 0.1, 0.0, 1.0))\
	* (1.0 - cover_take_w)





	var sit_w: = mount * (1.0 - operate) * keep if bipod_weapon and gunner_hands_on else 0.0


	rest_w *= operate * keep
	if rest_w <= 0.002 and sit_w <= 0.002:
		return
	var chest_bone: int = _spine[_spine.size() - 1]
	var chest_pose: = skel.get_bone_global_pose(chest_bone)
	var pocket: = _stock_pocket(skel, chest_bone, chest_pose)
	var butt: = _rifle_x * butt_local
	var along: = _rifle_x.basis * Vector3(0.0, 0.0, 1.0)
	along.y = 0.0
	if along.length_squared() < 0.0001:
		return
	along = along.normalized()
	var back: = clampf((pocket - butt).dot(along), 0.0, FIT_BACK_MAX) * maxf(rest_w, sit_w)
	var down: = clampf(pocket.y - butt.y, 0.0, FIT_DOWN_MAX) * rest_w
	if back < 0.002 and down < 0.002:
		return







	if not exact_grips and _arm_up[LEFT] >= 0 and _arm_len > 0.0:
		var move: = - along * back + Vector3.DOWN * down
		var a: = skel.get_bone_global_pose(_arm_up[LEFT]).origin\
		- _rifle_x * Vector3(grip_l.x, grip_l.y, AIM_GRIP_Z_MIN)
		var r: = _arm_len * AIM_REACH
		var mm: = move.length_squared()
		if mm > 1e-08 and a.length_squared() <= r * r:

			var am: = a.dot(move)
			var disc: = am * am - mm * (a.length_squared() - r * r)
			var t: = 1.0
			if disc >= 0.0:
				t = clampf(( - am + sqrt(disc)) / mm, 0.0, 1.0)
			back *= t
			down *= t
		elif mm > 1e-08:
			back = 0.0
			down = 0.0
		if back < 0.002 and down < 0.002:
			return
	fit_back = back
	fit_down = down
	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin += - along * back + Vector3.DOWN * down
	skel.set_bone_global_pose(_hips, hp)
	for i in _legs.size():
		var f: Transform3D = feet[i]
		_solve_leg(skel, _legs[i], f.origin - along * back)
		var fp: = skel.get_bone_global_pose(_legs[i].ankle)
		fp.basis = f.basis
		skel.set_bone_global_pose(_legs[i].ankle, fp)





func _update_kit(skel: Skeleton3D) -> void :


	if atgm_ref != null and not _spine.is_empty():
		atgm_ref.place(self, skel)
	if kit_nodes.is_empty() or _spine.is_empty():
		return
	var chest: int = _spine[_spine.size() - 1]
	var pose: = skel.get_bone_global_pose(chest)





	var dev: = pose.basis * skel.get_bone_global_rest(chest).basis.inverse()
	var x: = Transform3D(dev, pose.origin + dev * KIT_OFFSET)
	for n in kit_nodes:
		if is_instance_valid(n):
			_place(n, x * (n.get_meta(&"kit_rest", Transform3D.IDENTITY) as Transform3D))
	if stretcher != null and stretcher_role == Soldier.StretcherRole.BACK\
	and is_instance_valid(stretcher):
		_place_back_stretcher(skel, x)





























const DRAG_BOW: = deg_to_rad(35.0)










const DRAG_HIP_DROP: = 0.3
const DRAG_HIP_SHIFT: = 0.22

func _fit_drag_body(skel: Skeleton3D, w: float) -> void :






	_bow_spine(skel, DRAG_BOW * w)

	var shift: = _drag_excess(skel)
	shift.y = clampf(shift.y, - HIP_DROP * DRAG_HIP_DROP, 0.0)
	var flat: = Vector2(shift.x, shift.z).limit_length(DRAG_HIP_SHIFT)
	shift.x = flat.x
	shift.z = flat.y
	drag_fit = shift * w
	if shift.length_squared() < 1e-06:
		return
	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	var hips: = skel.get_bone_global_pose(_hips)
	hips.origin += shift * w
	skel.set_bone_global_pose(_hips, hips)
	for i in _legs.size():
		_solve_leg(skel, _legs[i], feet[i].origin)
		var foot: = skel.get_bone_global_pose(_legs[i].ankle)
		foot.basis = feet[i].basis
		skel.set_bone_global_pose(_legs[i].ankle, foot)



func _bow_spine(skel: Skeleton3D, angle: float) -> void :
	if _spine.is_empty() or absf(angle) < 0.0004:
		return
	var share: = angle / float(_spine.size())
	for bone in _spine:
		_rotate_global(skel, bone, PITCH_FWD_AXIS, share)




func _drag_excess(skel: Skeleton3D) -> Vector3:
	var inv: = skel.global_transform.affine_inverse()
	var shift: = Vector3.ZERO
	for i in 2:
		var shoulder: = skel.get_bone_global_pose(_arm_up[i]).origin
		var to_grip: Vector3 = inv * drag_grip[i] - shoulder
		var excess: = maxf(to_grip.length() - _arm_len * 0.94, 0.0)
		if excess > shift.length():
			shift = to_grip.normalized() * excess
	return shift

























func _apply_rescue_take(skel: Skeleton3D, w: float) -> void :
	rescue_elbow = [Vector3.INF, Vector3.INF]
	if rescue_clip == null or w <= 0.002:
		return
	if rescue_clip != _rescue_bones_for:
		_rescue_bones_for = rescue_clip
		_rescue_bones.clear()
		for name in rescue_clip.tracks:
			_rescue_bones[name] = skel.find_bone(name)

	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))


	var before: = _chest_pitch(skel)

	rescue_clip.apply(skel, rescue_phase, w, _rescue_bones)







	if not _spine.is_empty():
		var untwist: float = rescue_clip.untwist_at(rescue_phase) * w
		var unroll: float = rescue_clip.unroll_at(rescue_phase) * w
		var n: = float(_spine.size())
		for bone in _spine:
			if absf(untwist) > 0.0004:
				_rotate_global(skel, bone, Vector3(0, 1, 0), - untwist / n)
			if absf(unroll) > 0.0004:
				_rotate_global(skel, bone, FWD, - unroll / n)
































	var want: float = before + maxf(
		rescue_clip.lean_at(rescue_phase) - rescue_clip.lean_mean, 0.0) * w










	if _hips >= 0:
		_rotate_global(skel, _hips, PITCH_FWD_AXIS, want - _chest_pitch(skel))

	for i in _legs.size():
		_solve_leg(skel, _legs[i], feet[i].origin)
		var foot: = skel.get_bone_global_pose(_legs[i].ankle)
		foot.basis = feet[i].basis
		skel.set_bone_global_pose(_legs[i].ankle, foot)

	for i in 2:
		if i < _arm_lo.size() and _arm_lo[i] >= 0:
			rescue_elbow[i] = skel.get_bone_global_pose(_arm_lo[i]).origin




func _chest_pitch(skel: Skeleton3D) -> float:
	if _spine.is_empty():
		return 0.0
	var b: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).basis
	return - asin(clampf((b * FWD).y, -1.0, 1.0))









func _apply_heal_take(skel: Skeleton3D, w: float) -> void :
	if heal_clip == null or w <= 0.002:
		return
	if heal_clip != _heal_bones_for:
		_heal_bones_for = heal_clip
		_heal_bones.clear()
		for name in heal_clip.tracks:
			_heal_bones[name] = skel.find_bone(name)
	heal_clip.apply(skel, heal_phase, w, _heal_bones)


func _apply_drag(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var inv: = skel.global_transform.affine_inverse()
	for i in 2:
		var side: = 1.0 if i == 0 else -1.0
		var elbow: = chest_pose.origin + chest_pose.basis\
		* Vector3(DRAG_ELBOW.x * side, DRAG_ELBOW.y, DRAG_ELBOW.z)




		if rescue_elbow[i] != Vector3.INF:
			elbow = elbow.lerp(rescue_elbow[i], rescue_take)
		_solve_arm_to(skel, i, inv * drag_grip[i], elbow - chest_pose.origin, w)





func _apply_medic(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var inv: = skel.global_transform.affine_inverse()
	var wound: Vector3 = inv * medic_focus

	var left: = wound
	var right: = wound
	if medic_phase < DRESS_UNTIL:


		var s: = _t * 2.4
		right = wound + Vector3(0.05 * sin(s), 0.05 + 0.02 * sin(s * 2.3), 0.05 * cos(s))
		left = wound + Vector3(0.17, 0.02, -0.16)
	elif medic_phase < CPR_UNTIL:


		var push: = cpr_beat


		var lift: = lerpf(CPR_LIFT, - CPR_DEPTH, push)


		var out: = (wound - chest_pose.origin)
		out.y = 0.0
		if out.length_squared() > 0.0004:
			out = out.normalized() * (CPR_REACH * push)
		else:
			out = Vector3.ZERO
		var stack: = wound + Vector3(0, lift, 0) + out
		left = stack + Vector3(0.045, 0.0, 0.012)
		right = stack + Vector3(-0.045, 0.0, -0.012)










		var own: float = w * (1.0 - clampf(heal_take, 0.0, 1.0))
		if own > 0.002:
			for k in _spine.size():
				_rotate_global(skel, _spine[k], PITCH_FWD_AXIS, 
					deg_to_rad(CPR_SPINE) * push * own / float(_spine.size()))
			_rotate_global(skel, _neck, PITCH_FWD_AXIS, deg_to_rad(CPR_NECK) * push * own)
	else:

		right = wound + Vector3(-0.02, 0.16, 0.1)
		left = wound + Vector3(0.2, 0.04, -0.14)



	chest_pose = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	for i in 2:
		var side: = 1.0 if i == 0 else -1.0
		var elbow: = chest_pose.origin + chest_pose.basis\
		* Vector3(MEDIC_ELBOW.x * side, MEDIC_ELBOW.y, MEDIC_ELBOW.z)
		_solve_arm_to(skel, i, left if i == 0 else right, elbow - chest_pose.origin, w)












func _apply_dig(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var xf: = skel.global_transform
	var inv: = xf.affine_inverse()
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var chest_w: Vector3 = xf * chest_pose.origin



	var fwd: = dig_focus - Vector3(chest_w.x, dig_focus.y, chest_w.z)
	if fwd.length_squared() < 0.0004:
		fwd = - xf.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right: = fwd.cross(Vector3.UP)

	var p: = clampf(dig_phase, 0.0, 1.0)
	var up: = 0.0
	var into: = 0.0
	var out: = 0.0
	if p < DIG_STAB:


		var k: = p / DIG_STAB
		k = k * k
		up = lerpf(0.7, -0.1, k)
		into = lerpf(-0.24, -0.14, k)
		out = lerpf(0.06, 0.0, k)
	elif p < DIG_LEVER:

		var k: = (p - DIG_STAB) / (DIG_LEVER - DIG_STAB)
		up = lerpf(-0.1, -0.02, k)
		into = lerpf(-0.14, -0.26, k)
	elif p < DIG_LIFT:

		var k: = (p - DIG_LEVER) / (DIG_LIFT - DIG_LEVER)
		up = lerpf(-0.02, 0.58, k)
		into = lerpf(-0.26, -0.4, k)
		out = lerpf(0.0, 0.18, k)
	elif p < DIG_THROW:


		var k: = (p - DIG_LIFT) / (DIG_THROW - DIG_LIFT)
		up = lerpf(0.58, 0.9, k)
		into = lerpf(-0.4, -0.58, k)
		out = lerpf(0.18, 0.78, k)
	else:
		var k: = (p - DIG_THROW) / maxf(1.0 - DIG_THROW, 0.01)
		up = lerpf(0.9, 0.7, k)
		into = lerpf(-0.58, -0.24, k)
		out = lerpf(0.78, 0.06, k)

	var tip: = dig_focus + Vector3.UP * up + fwd * into + right * out




	var haft: = (chest_w + Vector3.UP * 0.12) - tip
	var reach: = maxf(haft.length(), 0.55)
	haft /= reach
	var lo: Vector3 = tip + haft * minf(DIG_GRIP_LO, reach * 0.52)
	var hi: Vector3 = tip + haft * minf(DIG_GRIP_HI, reach * 0.88)



	var fold: = clampf(1.0 - (up + 0.12) / 0.84, 0.0, 1.0)
	var twist: = 0.0
	if p >= DIG_LIFT and p < DIG_THROW:
		twist = (p - DIG_LIFT) / (DIG_THROW - DIG_LIFT)
	elif p >= DIG_THROW:
		twist = 1.0 - (p - DIG_THROW) / maxf(1.0 - DIG_THROW, 0.01)
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, DIG_FOLD * fold * w * share)


		_rotate_global(skel, _spine[i], Vector3.UP, - DIG_TWIST * twist * w * share)
	_rotate_global(skel, _neck, PITCH_FWD_AXIS, deg_to_rad(15.0) * fold * w)



	chest_pose = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	for i in 2:
		var side: = 1.0 if i == LEFT else -1.0
		var elbow: = chest_pose.origin + chest_pose.basis\
		* Vector3(DIG_ELBOW.x * side, DIG_ELBOW.y, DIG_ELBOW.z)

		_place_arm(skel, i, elbow, inv * (lo if i == LEFT else hi), w)

	_update_spade(inv, tip, haft, fwd)





func _update_spade(inv: Transform3D, tip: Vector3, 
		haft: Vector3, fwd: Vector3) -> void :
	if spade_node == null or not is_instance_valid(spade_node):
		return
	var y: = (inv.basis * haft).normalized()
	var f: = (inv.basis * fwd).normalized()
	var x: = y.cross(f)
	if x.length_squared() < 0.0004:
		x = y.cross(Vector3(f.z, f.x, f.y))
	x = x.normalized()
	var z: = x.cross(y).normalized()




	var socket: Vector3 = (inv * tip)\
	+ y * (Soldier.SPADE_BLADE / Soldier.MODEL_SCALE)
	spade_node.transform = Transform3D(Basis(x, y, z), socket)











func _apply_mortar_load(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or mortar_mouth.x == INF:
		return
	var xf: = skel.global_transform
	var inv: = xf.affine_inverse()
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var chest_w: Vector3 = xf * chest_pose.origin




	var toward: = mortar_mouth - Vector3(chest_w.x, mortar_mouth.y, chest_w.z)
	if toward.length_squared() < 0.0004:
		toward = - xf.basis.z
	toward.y = 0.0
	toward = toward.normalized()





	var crate: = mortar_crate
	if crate.x == INF:
		crate = Vector3(xf.origin.x, xf.origin.y + 0.12, xf.origin.z)\
		- toward * 0.34 - Vector3.UP.cross(toward) * 0.3

	var p: = clampf(mortar_phase, 0.0, 1.0)
	var stage: Vector3 = chest_w - toward * 0.1 + Vector3.UP * 0.06
	var hold: = crate
	var fold: = 0.0
	var avert: = 0.0
	var grip: = 1.0
	var reach: = 0.0
	if p < MORTAR_REACH:


		var k: = p / MORTAR_REACH
		k = k * k
		hold = stage.lerp(crate, k)
		fold = k
	elif p < MORTAR_LIFT:
		var k: = (p - MORTAR_REACH) / (MORTAR_LIFT - MORTAR_REACH)
		hold = crate.lerp(stage, k * k * (3.0 - 2.0 * k))
		fold = 1.0 - k
	elif p < MORTAR_POST:
		var k: = (p - MORTAR_LIFT) / (MORTAR_POST - MORTAR_LIFT)
		hold = stage.lerp(mortar_mouth, k * k * (3.0 - 2.0 * k))
		reach = k
	elif p < MORTAR_CLEAR:


		var k: = (p - MORTAR_POST) / (MORTAR_CLEAR - MORTAR_POST)
		hold = mortar_mouth
		grip = 0.0
		reach = 1.0 - k
		avert = k
	else:
		var k: = (p - MORTAR_CLEAR) / maxf(1.0 - MORTAR_CLEAR, 0.01)
		hold = mortar_mouth
		grip = 0.0
		avert = 1.0 - k




	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, 
			(MORTAR_FOLD * fold + MORTAR_DUCK * avert) * w * share)
	if _neck >= 0:
		_rotate_global(skel, _neck, PITCH_FWD_AXIS, 
			deg_to_rad(16.0) * fold * w)
	if _head >= 0:
		_rotate_global(skel, _head, PITCH_FWD_AXIS, 
			(deg_to_rad(12.0) * fold + MORTAR_DUCK * avert) * w)






		var turn: = -1.0
		var out_l: = Vector3(mortar_bore.x, 0.0, mortar_bore.z)
		if out_l.length_squared() > 0.0001:
			var left_w: = (xf.basis.x * Vector3(1.0, 0.0, 1.0)).normalized()
			turn = 1.0 if ( - out_l.normalized()).dot(left_w) > 0.0 else -1.0
		_rotate_global(skel, _head, Vector3.UP, MORTAR_AVERT * avert * w * turn)



	chest_pose = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var across: = Vector3.UP.cross(toward).normalized()
	var hold_l: Vector3 = inv * (hold + across * MORTAR_GRIP_HALF)
	var hold_r: Vector3 = inv * (hold - across * MORTAR_GRIP_HALF)
	var hint: = MORTAR_ELBOW_CARRY.lerp(MORTAR_ELBOW_POST, reach)
	for i in 2:
		var side: = 1.0 if i == LEFT else -1.0
		var elbow: = chest_pose.origin + chest_pose.basis\
		* Vector3(hint.x * side, hint.y, hint.z)
		var wrist: Vector3 = hold_l if i == LEFT else hold_r
		if grip < 0.5:




			if mortar_kneel > 0.5:
				var u: = 1.0 / Soldier.MODEL_SCALE
				wrist = chest_pose.origin + Vector3(MORTAR_SNAP_KNEEL.x * side, 
					MORTAR_SNAP_KNEEL.y, MORTAR_SNAP_KNEEL.z) * u
				elbow = chest_pose.origin + Vector3(MORTAR_SNAP_ELBOW.x * side, 
					MORTAR_SNAP_ELBOW.y, MORTAR_SNAP_ELBOW.z) * u
			else:
				wrist = chest_pose.origin + chest_pose.basis\
				* Vector3(MORTAR_SNAP.x * side, MORTAR_SNAP.y, MORTAR_SNAP.z)
				elbow = chest_pose.origin + chest_pose.basis\
				* Vector3(MORTAR_SNAP.x * 1.4 * side, MORTAR_SNAP.y - 0.12, 0.0)
		_place_arm(skel, i, elbow, wrist, w)

	_update_bomb(inv, hold, toward, grip > 0.5)









func _update_bomb(inv: Transform3D, hold: Vector3, toward: Vector3, 
		held: bool) -> void :
	if bomb_node == null or not is_instance_valid(bomb_node):
		return
	bomb_node.visible = held
	if not held:
		return








	var into: = - mortar_bore if mortar_bore.length_squared() > 0.5\
	else ( - toward - Vector3.UP).normalized()
	var lean: = clampf(1.0 - (mortar_mouth - hold).length() / 0.55, 0.0, 1.0)
	var y: = Vector3.UP.slerp(into, lean).normalized()
	var yl: = (inv.basis * y).normalized()
	var f: = (inv.basis * toward).normalized()
	var x: = yl.cross(f)
	if x.length_squared() < 0.0004:
		x = yl.cross(Vector3(f.z, f.x, f.y))
	x = x.normalized()
	var z: = x.cross(yl).normalized()
	bomb_node.transform = Transform3D(Basis(x, yl, z), inv * hold)




func _apply_mortar_kneel(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _legs.size() < 2:
		return
	_center_body(skel, w)
	_kneel(skel, w)






func _apply_mortar_rest(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _legs.size() < 2:
		return
	var di: = 0 if float(_legs[0].side) < 0.0 else 1
	var up: Dictionary = _legs[1 - di]
	var knee: Vector3 = skel.get_bone_global_pose(up.knee).origin
	var u: = 1.0 / Soldier.MODEL_SCALE
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	for i in 2:
		var sgn: = 1.0 if i == LEFT else -1.0

		var wrist: = knee + Vector3(0.07 * sgn, 0.05, 0.12) * u
		var pole: Vector3 = chest_pose.basis * Vector3(0.6 * sgn, -0.7, 0.1)
		_solve_arm_to(skel, i, wrist, pole, w)







func _apply_mortar_sight(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or mortar_mouth.x == INF or mortar_bore.length_squared() < 0.25:
		return
	var xf: = skel.global_transform
	var inv: = xf.affine_inverse()
	var bore: = mortar_bore.normalized()
	var muzzle: = mortar_mouth - bore * MortarEmplacement.MOUTH_CLEAR
	var socket: = muzzle - bore * SIGHT_TUBE
	var flat: = Vector3(bore.x, 0.0, bore.z)
	flat = flat.normalized() if flat.length_squared() > 0.0001 else - xf.basis.z

	var side: = Vector3.UP.cross(flat).normalized()
	var s: = signf((xf.origin - socket).dot(side))
	if s == 0.0:
		s = 1.0
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, SIGHT_FOLD * w * share)
	if _head >= 0:
		_rotate_global(skel, _head, PITCH_FWD_AXIS, SIGHT_HEAD * w)
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	for i in 2:
		var sgn: = 1.0 if i == LEFT else -1.0
		var f: float = SIGHT_ALONG_L if i == LEFT else SIGHT_ALONG_R
		var on: = socket.lerp(muzzle, f) + side * (s * SIGHT_OUT) + Vector3.DOWN * 0.02
		var pole: Vector3 = chest_pose.basis\
		* Vector3(SIGHT_ELBOW.x * sgn, SIGHT_ELBOW.y, SIGHT_ELBOW.z)
		_solve_arm_to(skel, i, inv * on, pole, w)








func _crate_fold(act: int, t: float) -> float:
	var f: = 0.0
	if act == CrateDrill.Act.UNLOAD and t < CrateDrill.LAND:
		if t < CrateDrill.REACH:
			f = lerpf(0.0, 17.0, CrateDrill.seg(t, 0.0, CrateDrill.REACH))
		elif t < CrateDrill.PULL:
			f = lerpf(17.0, -8.0, CrateDrill.seg(t, CrateDrill.REACH, CrateDrill.PULL))
		elif t < CrateDrill.TURN:
			f = lerpf(-8.0, 3.0, CrateDrill.seg(t, CrateDrill.PULL, CrateDrill.TURN))
		else:
			f = lerpf(3.0, 40.0, CrateDrill.seg(t, CrateDrill.TURN, CrateDrill.LAND))
		return f
	if t < CrateDrill.LAND:
		return lerpf(0.0, 36.0, CrateDrill.seg(t, CrateDrill.draw_start(), CrateDrill.LAND))
	f = lerpf(40.0 if act == CrateDrill.Act.UNLOAD else 36.0, 32.0, 
		CrateDrill.seg(t, CrateDrill.LAND, CrateDrill.LAND + CrateDrill.LID))
	var mv: = CrateDrill.mag_at(t)
	if mv.x >= 0.0:

		f += 8.0 * sin(clampf(mv.y / 0.42, 0.0, 1.0) * PI * 0.5)\
		* (1.0 - CrateDrill.seg(mv.y, 0.42, 0.84))
	return f




func _apply_crate_body(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _spine.is_empty():
		return
	var t: = crate_t
	var k: = CrateDrill.kneel(crate_act, t) * w



	_center_body(skel, w)
	if k > 0.002:



		var bl: = Vector3.INF
		if crate_box != Vector3.INF:
			bl = skel.global_transform.affine_inverse() * crate_box
		_kneel(skel, k, bl)
	elif crate_act == CrateDrill.Act.UNLOAD and t < CrateDrill.TURN:



		var dip: = sin(CrateDrill.seg(t, CrateDrill.REACH, CrateDrill.PULL + 0.2) * PI)
		if dip > 0.002:
			_apply_crouch(skel, dip * 0.22 * w)
	var fold: = deg_to_rad(_crate_fold(crate_act, t)) * w
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, fold * share)

	var look: = deg_to_rad(8.0 + 16.0 * CrateDrill.kneel(crate_act, t)) * w
	if _neck >= 0:
		_rotate_global(skel, _neck, PITCH_FWD_AXIS, look * 0.4)
	if _head >= 0:
		_rotate_global(skel, _head, PITCH_FWD_AXIS, look * 0.6)





func _center_body(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _legs.size() < 2:
		return
	var hp: = skel.get_bone_global_pose(_hips)
	var d: = Vector3( - hp.origin.x, 0.0, -0.02 / Soldier.MODEL_SCALE - hp.origin.z) * w
	if d.length_squared() < 1e-06:
		return
	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	hp.origin += d
	skel.set_bone_global_pose(_hips, hp)
	for i in _legs.size():
		_solve_leg(skel, _legs[i], feet[i].origin + d)
		var fp: = skel.get_bone_global_pose(_legs[i].ankle)
		fp.basis = feet[i].basis
		skel.set_bone_global_pose(_legs[i].ankle, fp)












func _kneel(skel: Skeleton3D, k: float, box: = Vector3.INF, reach: = 0.92, 
		turn: = 0.0, ankle_up: = 0.05, sit: = 0.0, out: = 0.03, down_side: = 0.0) -> void :
	if _legs.size() < 2:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE


	var di: = 0 if signf(float(_legs[0].side)) == (down_side if down_side != 0.0 else -1.0) else 1
	var down: Dictionary = _legs[di]
	var up: Dictionary = _legs[1 - di]
	var l1: float = down.l1
	var l2: float = down.l2
	var kr: = KNEEL_KNEE * u

	var up_ankle: = skel.get_bone_global_pose(up.ankle)
	var down_ankle: = skel.get_bone_global_pose(down.ankle)
	var foot_y: = up_ankle.origin.y



	var hp: = skel.get_bone_global_pose(_hips)
	var want: = Vector3(hp.origin.x, kr + l1 * 0.975 - sit * u, 
		hp.origin.z - 0.03 * u - sit * 0.55 * u)
	if box != Vector3.INF:

		var to: = Vector2(box.x + KNEEL_BOX_SIDE * u - hp.origin.x, 
			box.z - KNEEL_BOX_BACK * u - hp.origin.z).limit_length(KNEEL_REACH * u)
		want.x = hp.origin.x + to.x
		want.z = hp.origin.z + to.y
	hp.origin = hp.origin.lerp(want, k)


	var yaw: = - turn * k * signf( - float(down.side)) if float(down.side) != 0.0 else 0.0
	hp.basis = Basis(Vector3.UP, yaw) * Basis(PITCH_FWD_AXIS, deg_to_rad(7.0) * k) * hp.basis
	skel.set_bone_global_pose(_hips, hp)



	var h: Vector3 = skel.get_bone_global_pose(down.hip).origin
	var knee: = Vector3(h.x, kr, h.z - l1 * 0.2)
	var rise: = minf(ankle_up * u, l2 * 0.6)
	var ankle: = knee + Vector3(0.0, rise, - sqrt(maxf(l2 * l2 - rise * rise, 0.0)) * 0.98)
	var cur: = down_ankle.origin
	var target: = cur.lerp(ankle, k)
	var pole: = FWD.lerp((knee - (h + ankle) * 0.5).normalized(), k).normalized()
	_solve_leg(skel, down, target, pole)
	if ankle_up > 0.06:


		var dp: = skel.get_bone_global_pose(down.ankle)
		var tucked: = Basis(Vector3.UP, yaw) * Basis(PITCH_FWD_AXIS, deg_to_rad(104.0))\
		* skel.get_bone_global_rest(down.ankle).basis
		dp.basis = down_ankle.basis.slerp(tucked, k)
		skel.set_bone_global_pose(down.ankle, dp)


	var h2: Vector3 = skel.get_bone_global_pose(up.hip).origin
	var foot: = Vector3(h2.x + out * u * float(up.side), foot_y, h2.z + l1 * reach)
	var cur2: = up_ankle.origin
	_solve_leg(skel, up, cur2.lerp(foot, k), 
		FWD.lerp(Vector3(0.0, 0.8, 0.6).normalized(), k).normalized())
	var fp: = skel.get_bone_global_pose(up.ankle)
	fp.basis = up_ankle.basis
	skel.set_bone_global_pose(up.ankle, fp)




func _bone_lean(skel: Skeleton3D, bone: int) -> float:
	var dev: = skel.get_bone_global_pose(bone).basis\
	* skel.get_bone_global_rest(bone).basis.inverse()
	return - asin(clampf((dev * FWD).y, -1.0, 1.0))






func kneel_blocked() -> float:
	var a: = maxf(maxf(maxf(slide, slide_take), maxf(vault, melee)), 
		maxf(maxf(ride, maxf(ride_seat, maxf(ride_kneel, ride_rope))), 
			maxf(trench_traverse, ladder)))
	var b: = maxf(maxf(dive, maxf(ragdoll, rise_take)), 
		maxf(maxf(surrender, bound), maxf(maxf(downed, prone), maxf(seated, dig))))
	var c: = maxf(maxf(maxf(heal_take, crate_drill), maxf(mortar_kneel, medic)), 
		maxf(maxf(drag, maxf(stretcher_w, barrow_w)), maxf(limp_w, duck)))
	return clampf(maxf(maxf(maxf(a, b), c), atgm_w), 0.0, 1.0)




func _kneel_weight() -> float:
	if kneel <= 0.002:
		return 0.0
	var other: = maxf(maxf(maxf(crate_drill, mortar_kneel), maxf(medic, drag)), 
		maxf(maxf(stretcher_w, barrow_w), maxf(limp_w, maxf(blind, defence))))
	other = maxf(other, maxf(maxf(brace, throw_blend), maxf(rescue_take, salvage)))
	other = maxf(other, atgm_w)
	return kneel * (1.0 - clampf(other, 0.0, 1.0))




func _apply_crouch_kneel(skel: Skeleton3D, k: float, delta: float) -> void :
	if _hips < 0 or _legs.size() < 2 or _spine.is_empty():
		return
	var d: = clampf(kneel_deal, 0.0, 1.0)
	var turn: = lerpf(KNEEL_TURN.x, KNEEL_TURN.y, d)

	var sit: = KNEEL_SIT * clampf(_kneel_hunch / (KNEEL_HUNCH * 0.55), 0.0, 1.0)
	_center_body(skel, k)
	_kneel(skel, k, Vector3.INF, lerpf(0.86, 1.02, fmod(d * 7.31, 1.0)), turn, 
		KNEEL_ANKLE_UP, sit, lerpf(0.02, 0.09, fmod(d * 3.17, 1.0)), kneel_down)
	var share: = 1.0 / float(_spine.size())

	var di: = 0 if signf(float(_legs[0].side)) == (kneel_down if kneel_down != 0.0 else -1.0) else 1
	var back: = turn * k * signf( - float(_legs[di].side))
	for b in _spine:
		_rotate_global(skel, b, Vector3.UP, back * share)

	_kneel_clock = fmod(_kneel_clock + delta, KNEEL_BREATH_T * 8.0)
	var breath: = sin(_kneel_clock * TAU / KNEEL_BREATH_T + d * 5.0) * KNEEL_BREATH
	var lean_in: = lerpf(lerpf(KNEEL_TORSO.x, KNEEL_TORSO.y, d), KNEEL_TORSO_AIM, 
		clampf(aim_blend, 0.0, 1.0))
	var fix: = (lean_in + breath - _bone_lean(skel, _spine[_spine.size() - 1])) * k
	for b in _spine:
		_rotate_global(skel, b, PITCH_FWD_AXIS, fix * share)



	var hunch: = 0.0
	if kneel_cap < INF and _head >= 0:
		var xf: = skel.global_transform

		var base: = xf.origin.y
		for _pass in 4:
			var head_w: Vector3 = xf * skel.get_bone_global_pose(_head).origin
			head_w.y -= base
			if head_w.y <= kneel_cap + 0.005:
				break
			var hips_w: Vector3 = xf * skel.get_bone_global_pose(_hips).origin
			hips_w.y -= base
			var arm: = head_w - hips_w
			if arm.length() < 0.05:
				break
			var a0: = acos(clampf(arm.y / arm.length(), -1.0, 1.0))
			var a1: = acos(clampf((kneel_cap - 0.01 - hips_w.y) / arm.length(), -1.0, 1.0))
			var more: = clampf(a1 - a0, 0.0, KNEEL_HUNCH - hunch)
			if more < 0.002:
				break
			hunch += more
			for b in _spine:
				_rotate_global(skel, b, PITCH_FWD_AXIS, more * k * share)
	_kneel_hunch = lerpf(_kneel_hunch, hunch, 1.0 - exp( - delta * 6.0))


	if _head >= 0 and _neck >= 0:
		var face: = _bone_lean(skel, _head)
		var look: = KNEEL_LOOK + hunch * 0.35
		var turn_head: = (look - face) * k * (1.0 - clampf(aim_blend, 0.0, 1.0))


		var neck_share: = 0.4 * (1.0 - clampf(hunch / 0.12, 0.0, 1.0))
		_rotate_global(skel, _neck, PITCH_FWD_AXIS, turn_head * neck_share)
		_rotate_global(skel, _head, PITCH_FWD_AXIS, turn_head * (1.0 - neck_share))






func _apply_crate_arms(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var xf: = skel.global_transform
	var inv: = xf.affine_inverse()
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var chest_w: Vector3 = xf * chest_pose.origin
	var fwd: Vector3 = xf.basis * FWD
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD

	var left: = Vector3.UP.cross(fwd).normalized()
	var me: = Vector3(xf.origin.x, xf.origin.y, xf.origin.z)
	var t: = crate_t
	var act: = crate_act
	var carry: = MORTAR_ELBOW_CARRY
	var box_at: = Vector3.INF
	var hand_l: = Vector3.INF
	var hand_r: = Vector3.INF
	var arm_w: = w
	var mag_on: = false

	if CrateDrill.holding(act, t):




		var stage: = Vector3(chest_w.x, me.y, chest_w.z) + Vector3.UP * CRATE_HOLD_UP\
		+ fwd * CRATE_HOLD_OUT
		var lip: = crate_lip if crate_lip != Vector3.INF else stage
		var out: = Vector3(stage.x - lip.x, 0.0, stage.z - lip.z)
		out = out.normalized() * 0.22 if out.length_squared() > 0.0001 else Vector3.ZERO
		if t < CrateDrill.REACH:
			box_at = lip
		elif t < CrateDrill.PULL:
			var s: = clampf((t - CrateDrill.REACH) / (CrateDrill.PULL - CrateDrill.REACH), 0.0, 1.0)
			if s < CrateDrill.SLIDE:
				var a: = s / CrateDrill.SLIDE
				box_at = lip + out * (a * a * (3.0 - 2.0 * a))
			else:
				var b: = (s - CrateDrill.SLIDE) / (1.0 - CrateDrill.SLIDE)
				box_at = (lip + out).lerp(stage, b * b * (3.0 - 2.0 * b))
		elif t < CrateDrill.TURN:
			box_at = stage
		else:
			var d: = CrateDrill.seg(t, CrateDrill.TURN + 0.08, CrateDrill.LAND)
			var ground: = crate_box if crate_box != Vector3.INF else me + fwd * CrateDrill.BOX_OUT
			box_at = stage.lerp(ground, d)


		var mid: = box_at + Vector3.UP * 0.13
		var across: = left
		if t < CrateDrill.PULL and crate_lip != Vector3.INF:

			var into: = Vector3(lip.x - me.x, 0.0, lip.z - me.z)
			if into.length_squared() > 0.0001:
				across = Vector3.UP.cross(into.normalized()).normalized()
		hand_l = mid + across * CRATE_GRIP_HALF
		hand_r = mid - across * CRATE_GRIP_HALF
		arm_w = w * CrateDrill.seg(t, 0.0, CrateDrill.REACH * 0.9)
		carry = MORTAR_ELBOW_CARRY.lerp(Vector3(0.36, -0.1, 0.14), 
			1.0 - CrateDrill.seg(t, CrateDrill.REACH, CrateDrill.PULL))
		if box_node != null and is_instance_valid(box_node):
			box_node.visible = true

			var bx: Vector3 = (inv.basis * ( - across)).normalized()
			var bz: = bx.cross(Vector3.UP).normalized()
			box_node.transform = Transform3D(Basis(bx, Vector3.UP, bz), inv * box_at)
	else:
		if box_node != null and is_instance_valid(box_node):
			box_node.visible = false
		if crate_box == Vector3.INF:
			return
		var c: = crate_box
		var to_me: = Vector3(me.x - c.x, 0.0, me.z - c.z)
		to_me = to_me.normalized() if to_me.length_squared() > 0.0001 else - fwd
		var side: = Vector3.UP.cross(to_me).normalized()
		var near: = c + to_me * 0.13 + Vector3.UP * 0.25
		var inside: = c + Vector3.UP * 0.17 - side * 0.05


		var rest_l: = near - side * 0.14
		var lid_u: = CrateDrill.seg(t, CrateDrill.LAND, CrateDrill.LAND + CrateDrill.LID)
		var flick: = c - to_me * 0.02 + Vector3.UP * 0.46
		if lid_u > 0.0 and lid_u < 1.0:
			var arc: = sin(lid_u * PI)
			hand_l = rest_l.lerp(flick, arc)
		else:
			hand_l = rest_l

		var rest_r: = near + side * 0.1 + Vector3.UP * 0.04
		var mv: = CrateDrill.mag_at(t)
		if mv.x < 0.0:


			hand_r = rest_r
		else:
			var i: = int(mv.x)
			var p: = mv.y
			var pouch: = chest_w + fwd * 0.17 + Vector3.UP * -0.16\
			+ left * float(CRATE_POUCH_X[i % CRATE_POUCH_X.size()])
			var from: = rest_r if i == 0 else chest_w + fwd * 0.17 + Vector3.UP * -0.16\
			+ left * float(CRATE_POUCH_X[(i - 1) % CRATE_POUCH_X.size()])
			if p < 0.3:
				var a: = p / 0.3
				hand_r = from.lerp(inside, a * a * (3.0 - 2.0 * a))
			elif p < 0.42:
				hand_r = inside + Vector3.UP * (-0.03 * sin((p - 0.3) / 0.12 * PI))
			elif p < 0.84:
				var b: = (p - 0.42) / 0.42
				hand_r = inside.lerp(pouch, b * b * (3.0 - 2.0 * b))
				mag_on = true
			else:

				var q: = (p - 0.84) / 0.16
				hand_r = pouch - fwd * 0.035 * sin(q * PI)
				mag_on = q < 0.55

		if act == CrateDrill.Act.DRAW:
			arm_w = w * CrateDrill.seg(t, CrateDrill.draw_start() + 0.1, CrateDrill.LAND)
		carry = Vector3(0.3, -0.24, 0.12)

	chest_pose = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	for i in 2:
		var s: = 1.0 if i == LEFT else -1.0
		var elbow: = chest_pose.origin + chest_pose.basis * Vector3(carry.x * s, carry.y, carry.z)
		var wrist: Vector3 = hand_l if i == LEFT else hand_r
		if wrist == Vector3.INF:
			continue
		_place_arm(skel, i, elbow, inv * wrist, arm_w)


	if mag_node != null and is_instance_valid(mag_node):
		mag_node.visible = mag_on and arm_w > 0.5
		if mag_node.visible and _hand[RIGHT] >= 0:
			var hp: = skel.get_bone_global_pose(_hand[RIGHT]).origin
			var tip: = (inv.basis * (Vector3.UP * 0.8 + fwd * 0.2)).normalized()
			var mx: = tip.cross(inv.basis * left).normalized()
			if mx.length_squared() < 0.001:
				mx = Vector3.RIGHT
			var mz: = mx.cross(tip).normalized()
			mag_node.transform = Transform3D(Basis(mx, tip, mz), hp + tip * 0.05)



func _apply_binos(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _head < 0:
		return
	var xf: = skel.global_transform
	var inv: = xf.affine_inverse()
	var head: = skel.get_bone_global_pose(_head)
	var look: = - xf.basis.z
	if bino_aim.x != INF:
		var d: = bino_aim - (xf * head.origin)
		if d.length_squared() > 0.04:
			look = d.normalized()




	_rotate_global(skel, _head, PITCH_UP_AXIS, BINO_HEAD_UP * w)
	head = skel.get_bone_global_pose(_head)





	var look_l: = (inv.basis * look).normalized()
	var eyes: Vector3 = head.origin + look_l * (0.06 / Soldier.MODEL_SCALE)\
	+ Vector3.UP * (0.02 / Soldier.MODEL_SCALE)
	var glass: Vector3 = eyes + look_l * (BINO_OUT / Soldier.MODEL_SCALE)
	var across: = Vector3.UP.cross(look_l).normalized()











	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])


	var up_g: = ( - look_l).cross(Vector3.UP.cross( - look_l)).normalized()
	if up_g.length_squared() < 0.0004:
		up_g = Vector3.UP
	for i in 2:
		var side: = 1.0 if i == LEFT else -1.0
		var pole: Vector3 = chest_pose.basis\
		* Vector3(BINO_ELBOW.x * side, BINO_ELBOW.y, BINO_ELBOW.z)
		var barrel: = glass + across * (BINO_HALF / Soldier.MODEL_SCALE) * side



		var out: = across * side
		_solve_arm_to(skel, i, barrel + (out * BINO_GRIP_OUT - up_g * BINO_GRIP_DOWN
			- look_l * BINO_GRIP_BACK) / Soldier.MODEL_SCALE, pole, w)
		_crawl_hand_flat(skel, i, ( - out * BINO_KNUCKLE.x + up_g * BINO_KNUCKLE.y
			+ look_l * BINO_KNUCKLE.z).normalized(), - look_l, w)

	if binos_node != null and is_instance_valid(binos_node):
		binos_node.visible = w > 0.02
		var y: = Vector3.UP
		var z: = - look_l
		var x: = y.cross(z).normalized()
		if x.length_squared() < 0.0004:
			x = Vector3.RIGHT
		y = z.cross(x).normalized()
		binos_node.transform = Transform3D(Basis(x, y, z), glass)






func _apply_throw(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _arm_up[1] < 0:
		return


	if pickup_active:
		_apply_pickup_reach(skel, w)
		return
	if toss_style != 0:
		_apply_toss(skel, w)
		return
	var t: = throw_phase
	var wind: = 0.0
	var lift: = 0.0

	if t < ARM_UNTIL:

		var k: = t / ARM_UNTIL
		wind = k * 0.25
		lift = k * 0.35
	elif t < COCK_UNTIL:
		var k: = (t - ARM_UNTIL) / (COCK_UNTIL - ARM_UNTIL)
		wind = lerpf(0.25, 1.0, k)
		lift = lerpf(0.35, 1.0, k)
	elif t < RELEASE_AT:

		var k: = (t - COCK_UNTIL) / (RELEASE_AT - COCK_UNTIL)
		k = k * k
		wind = lerpf(1.0, -0.55, k)
		lift = lerpf(1.0, 0.15, k)
	else:
		var k: = (t - RELEASE_AT) / maxf(1.0 - RELEASE_AT, 0.01)
		wind = lerpf(-0.55, 0.0, k)
		lift = lerpf(0.15, 0.0, k)


	for i in _spine.size():
		var share: = 1.0 / float(_spine.size())
		_rotate_global(skel, _spine[i], Vector3.UP, deg_to_rad(-26.0) * wind * w * share)
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, 
			deg_to_rad(-9.0) * maxf(wind, 0.0) * w * share)


	_rotate_global(skel, _arm_up[1], PITCH_UP_AXIS, deg_to_rad(118.0) * lift * w)
	_rotate_global(skel, _arm_up[1], Vector3(0, 0, 1), deg_to_rad(-22.0) * wind * w)
	_rotate_global(skel, _arm_lo[1], PITCH_UP_AXIS, 
		deg_to_rad(74.0) * clampf(wind, 0.0, 1.0) * w)


	_rotate_global(skel, _arm_up[0], PITCH_UP_AXIS, deg_to_rad(52.0) * w * (0.4 + 0.6 * lift))
	_rotate_global(skel, _arm_lo[0], PITCH_UP_AXIS, deg_to_rad(-28.0) * w)











var toss_style: = 0
var toss_at: = Vector3.ZERO
var toss_frame: = Vector3.ZERO


const TOSS_ARM: = 0.26
const TOSS_BACK: = 0.54
const TOSS_FOLLOW: = 0.82

const TOSS_RIFLE_HANG: = Vector3(-0.08, -0.34, 0.18)
const TOSS_RIFLE_LEAN: = 0.35

var throw_slung: = false



var plant_w: = 0.0
var plant_at: = Vector3.ZERO


func _apply_plant(skel: Skeleton3D, w: float) -> void :
	var inv: = skel.global_transform.affine_inverse()
	var p: Vector3 = inv * plant_at
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var sh: = skel.get_bone_global_pose(_arm_up[1]).origin
	var sh_l: = skel.get_bone_global_pose(_arm_up[0]).origin
	var most: = _arm_len * 0.97 if _arm_len > 0.0 else 0.56
	var press: = sin(_t * 6.0) * 0.012
	var r: Vector3 = p + chest.basis * Vector3(-0.08, press, 0.0)
	var l: Vector3 = p + chest.basis * Vector3(0.08, - press + 0.03, 0.0)
	if r.distance_to(sh) > most:
		r = sh + (r - sh).normalized() * most
	if l.distance_to(sh_l) > most:
		l = sh_l + (l - sh_l).normalized() * most
	_place_arm(skel, 1, (sh + r) * 0.5 + chest.basis * Vector3(-0.12, -0.12, -0.02), r, w)
	_place_arm(skel, 0, (sh_l + l) * 0.5 + chest.basis * Vector3(0.12, -0.12, -0.02), l, w)


func _apply_toss(skel: Skeleton3D, w: float) -> void :
	var t: = throw_phase
	var inv: = skel.global_transform.affine_inverse()
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var sh: = skel.get_bone_global_pose(_arm_up[1]).origin
	var sh_l: = skel.get_bone_global_pose(_arm_up[0]).origin
	var to: Vector3 = inv * toss_at - sh
	to.y = 0.0
	to = to.normalized() if to.length_squared() > 0.001 else chest.basis * Vector3(0.0, 0.0, 1.0)
	var rel: = RELEASE_AT

	var wind: = 0.0
	var hang: = 0.0
	if t < TOSS_ARM:
		wind = 0.1 * t / TOSS_ARM
	elif t < TOSS_BACK:
		var k: = smoothstep(TOSS_ARM, TOSS_BACK, t)
		wind = lerpf(0.1, 0.8, k)
		hang = k * 0.6
	elif t < rel:
		var k: = (t - TOSS_BACK) / maxf(rel - TOSS_BACK, 0.01)
		wind = lerpf(0.8, -0.5, k * k)
		hang = lerpf(0.6, 1.0, k)
	elif t < TOSS_FOLLOW:
		wind = -0.5
		hang = 1.0
	else:
		var k: = smoothstep(TOSS_FOLLOW, 1.0, t)
		wind = lerpf(-0.5, 0.0, k)
		hang = 1.0 - k
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], Vector3.UP, deg_to_rad(-30.0) * wind * w * share)
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, deg_to_rad(7.0) * hang * w * share)

	chest = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	sh = skel.get_bone_global_pose(_arm_up[1]).origin
	sh_l = skel.get_bone_global_pose(_arm_up[0]).origin

	var rest: = chest.origin + chest.basis * Vector3(-0.2, -0.34, 0.2)
	var armed: = chest.origin + chest.basis * Vector3(-0.05, -0.14, 0.26)
	var back: = sh + chest.basis * Vector3(-0.05, -0.48, -0.3)
	var out: = sh + to * 0.5 + Vector3(0.0, -0.28, 0.0)
	var follow: = sh + to * 0.52 + Vector3(0.0, -0.08, 0.0)
	var wrist: = rest
	var tucked: = chest.origin + chest.basis * Vector3(-0.3, -0.26, 0.02)
	var elbow: = tucked
	if t < TOSS_ARM:
		wrist = rest.lerp(armed, smoothstep(0.0, TOSS_ARM, t))
	elif t < TOSS_BACK:
		wrist = armed.lerp(back, smoothstep(TOSS_ARM, TOSS_BACK, t))
		elbow = (sh + wrist) * 0.5 + chest.basis * Vector3(-0.08, 0.0, -0.04)
	elif t < rel:

		var k: = (t - TOSS_BACK) / maxf(rel - TOSS_BACK, 0.01)
		var mid: = sh + (to * 0.15 + Vector3(0.0, -0.56, 0.0))
		wrist = back.lerp(mid, k).lerp(mid.lerp(out, k), k)
		elbow = (sh + wrist) * 0.5 + Vector3(0.0, -0.05, 0.0)
	elif t < TOSS_FOLLOW:
		wrist = out.lerp(follow, smoothstep(rel, TOSS_FOLLOW, t))
		elbow = (sh + wrist) * 0.5 + Vector3(0.0, -0.06, 0.0)
	else:
		wrist = follow.lerp(rest, smoothstep(TOSS_FOLLOW, 1.0, t))
		elbow = ((sh + wrist) * 0.5).lerp(tucked, smoothstep(TOSS_FOLLOW, 1.0, t))
	_place_arm(skel, 1, elbow, wrist, w)

	var pin: = armed + chest.basis * Vector3(0.09, 0.02, 0.02)
	var pull: = pin + chest.basis * Vector3(0.18, 0.06, 0.05)
	var lh: = pin
	if t < TOSS_ARM:
		lh = (chest.origin + chest.basis * Vector3(0.2, -0.3, 0.22)).lerp(pin, smoothstep(0.0, TOSS_ARM * 0.7, t))
	elif t < 0.36:
		lh = pin.lerp(pull, smoothstep(TOSS_ARM, 0.36, t))
	else:
		var hold: = chest.origin + chest.basis * Vector3(0.3, -0.22, 0.3)
		if toss_style == 1:
			var f: Vector3 = inv * toss_frame

			var reach: = f - sh_l
			var most: = _arm_len * 0.97 if _arm_len > 0.0 else 0.56
			if reach.length() > most:
				f = sh_l + reach.normalized() * most
			hold = f
		var on: = smoothstep(0.36, 0.5, t) * (1.0 - smoothstep(0.86, 1.0, t))
		lh = pull.lerp(hold, on)
	var el: = (sh_l + lh) * 0.5 + chest.basis * Vector3(0.12, -0.14, -0.02)
	_place_arm(skel, 0, el, lh, w)

	var yaw: = atan2(to.x, to.z) - atan2((chest.basis * Vector3(0.0, 0.0, 1.0)).x, (chest.basis * Vector3(0.0, 0.0, 1.0)).z)
	_rotate_global(skel, _neck, Vector3.UP, clampf(wrapf(yaw, - PI, PI), -0.8, 0.8) * 0.6 * w)






func _apply_pickup_fold(skel: Skeleton3D, w: float, phase: float) -> void :
	if _spine.is_empty():
		return

	var fold: = sin(clampf(phase, 0.0, 1.0) * PI)
	fold = fold * fold * 0.6 + fold * 0.4
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, PICKUP_FOLD * fold * w * share)
	_rotate_global(skel, _neck, PITCH_FWD_AXIS, deg_to_rad(22.0) * fold * w)
	_rotate_global(skel, _head, PITCH_FWD_AXIS, deg_to_rad(14.0) * fold * w)




func _apply_pickup_reach(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var inv: = skel.global_transform.affine_inverse()
	var grab: Vector3 = inv * pickup_point

	var elbow_r: = chest_pose.origin + chest_pose.basis * Vector3(0.24, -0.16, 0.18)
	_place_arm(skel, 1, elbow_r, grab, w)
	var elbow_l: = chest_pose.origin + chest_pose.basis * Vector3(-0.26, -0.2, 0.06)
	_place_arm(skel, 0, elbow_l, 
		chest_pose.origin + chest_pose.basis * Vector3(-0.2, -0.46, 0.2), w)









func _apply_pistol(skel: Skeleton3D, w: float) -> void :
	if _arm_up[1] < 0 or _spine.is_empty():
		return
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var inv: = skel.global_transform.affine_inverse()
	var target: Vector3 = inv * pistol_aim


	var shoulder: = skel.get_bone_global_pose(_arm_up[1]).origin
	var to: = target - shoulder
	if to.length_squared() < 0.01:
		return
	to = to.normalized()
	var reach: = shoulder + to * 0.52
	var elbow: = shoulder + to * 0.26 + Vector3(0.0, 0.06, 0.0)
	_place_arm(skel, 1, elbow, reach, w)



	var yaw: = atan2(to.x, to.z)
	_rotate_global(skel, _neck, Vector3.UP, 
		clampf(wrapf(yaw, - PI, PI), -0.7, 0.7) * 0.45 * w)

	if pistol_node != null:
		var basis: = Basis.looking_at( - to, Vector3.UP)
		pistol_node.transform = Transform3D(basis, 
			skel.get_bone_global_pose(_hand[1]).origin)





func _update_rpg(skel: Skeleton3D) -> void :
	if rpg_node == null or _spine.is_empty():
		return
	var chest: = _spine[_spine.size() - 1]
	var chest_pose: = skel.get_bone_global_pose(chest)












	var slung: = Basis.looking_at( - rpg_slung_axis.normalized(), Vector3.UP)






	if wall_back > 0.002:
		var flat: = Vector3(rpg_slung_axis.x, rpg_slung_axis.y, 0.0)
		if flat.length_squared() > 0.0001:
			slung = slung.slerp(Basis.looking_at( - flat.normalized(), Vector3.UP), 
				smoothstep(0.0, WALL_FLAT_BY, wall_back))




	var lie_flat: = prone
	if lie_flat > 0.002:
		var flat2: = Vector3(rpg_slung_axis.x, rpg_slung_axis.y, 0.0)
		if flat2.length_squared() > 0.0001:
			slung = slung.slerp(Basis.looking_at( - flat2.normalized(), Vector3.UP), 
				clampf(lie_flat, 0.0, 1.0))




	var kneel_w: = _kneel_weight()
	if kneel_w > 0.002:
		var across: = rpg_slung_axis.normalized()
		across = Vector3(across.x * KNEEL_TUBE_ACROSS, across.y, across.z).normalized()
		slung = slung.slerp(Basis.looking_at( - across, Vector3.UP), kneel_w)













	var dev: = chest_pose.basis * skel.get_bone_global_rest(chest).basis.inverse()







	var fold: = clampf(maxf(maxf(crouch * (1.0 - _kneel_weight() * KNEEL_TUBE_FOLD), seated), 
		maxf(maxf(ride_seat, ride_kneel), ride_rope)), 0.0, 1.0)



	var on_back: = rpg_slung_pos + Vector3(0.0, 0.0, rpg_slung_back) + rpg_slung_fold * fold\
	+ rpg_slung_aim * (fold * aim_blend)\
	+ KNEEL_TUBE_UP * (kneel_w * (1.0 + KNEEL_TUBE_AIM_UP * aim_blend))
	var lay_w: = clampf(maxf(downed, prone_back * prone), 0.0, 1.0)
	var hang: = on_back.lerp(rpg_down_pos + rpg_down_fold * fold, lay_w)
	var origin: = chest_pose.origin\
	+ dev * hang.lerp(Vector3(-0.04, -0.11, -0.22), maxf(drag, medic))
	var slung_at: = origin
	var basis: = dev * slung


	_rpg_back = maxf(0.0, - hang.z) * Soldier.MODEL_SCALE + RPG_TUBE_R

	if rpg_blend > 0.002 and rpg_stage != 0:
		var staged: = _rpg_stage_x(skel, chest_pose, dev, Transform3D(basis, origin))
		basis = staged.basis
		origin = staged.origin










	if lay_w > 0.002 and _hips >= 0:
		var g: = skel.global_transform
		var long: = (g * chest_pose.origin) - (g * skel.get_bone_global_pose(_hips).origin)
		long.y = 0.0
		if long.length_squared() < 0.0004:
			long = g.basis.z
			long.y = 0.0
		long = long.normalized() if long.length_squared() > 0.0004 else Vector3(0, 0, 1)
		var lay: = Basis.looking_at( - long.rotated(Vector3.UP, 0.32), Vector3.UP)
		basis = basis.slerp((g.basis.inverse() * lay).orthonormalized(), lay_w)
	elif downed > 0.002:
		basis = basis.slerp(Basis(Vector3(1, 0, 0), deg_to_rad(-90.0)), downed)
	var tube_x: = Transform3D(basis, origin)
	_place(rpg_node, tube_x)



	rpg_sling_want = rpg_node.visible and lay_w <= 0.002\
	and maxf(drag, medic) <= 0.002 and origin.distance_squared_to(slung_at) < 0.0025
	if rpg_blend > 0.002 and rpg_stage == Soldier.RpgStage.LOAD:
		_place_rpg_round(tube_x, dev)









func _apply_rpg(skel: Skeleton3D, w: float) -> void :
	if rpg_node == null or _spine.is_empty():
		return
	var t: = rpg_stage_t
	var up: = _rpg_aimed()
	var back: = _rpg_back_w()



	var yaw: = deg_to_rad(-16.0) * up + deg_to_rad(-11.0) * back
	var pitch: = deg_to_rad(6.0) * up
	if rpg_stage == Soldier.RpgStage.AIM and t > rpg_aim_fire:

		pitch -= RPG_JOLT_BODY * _rpg_jolt(t - rpg_aim_fire)
	if rpg_stage == Soldier.RpgStage.LOAD:

		pitch += deg_to_rad(10.0) * _rpg_ease(t / 0.35)\
		* (1.0 - _rpg_ease((t - (RPG_LOAD - 0.3)) / 0.3))
	var share: = 1.0 / float(_spine.size())
	for i in _spine.size():
		_rotate_global(skel, _spine[i], Vector3.UP, yaw * w * share)
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, pitch * w * share)


	_rotate_global(skel, _head, FWD, deg_to_rad(12.0) * up * w)
	_rotate_global(skel, _neck, PITCH_FWD_AXIS, deg_to_rad(6.0) * up * w)

	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var x: = rpg_node.transform
	var rw: = _rpg_hand_w(RIGHT) * w
	var lw: = _rpg_hand_w(LEFT) * w
	var right_t: = x * rpg_grip_r
	var left_t: = _rpg_left_target(x)
	if rw > 0.002:
		_place_arm(skel, RIGHT, chest_pose.origin + chest_pose.basis * RPG_ELBOW_R2, right_t, rw)
	if lw > 0.002:
		_place_arm(skel, LEFT, chest_pose.origin + chest_pose.basis * RPG_ELBOW_L2, left_t, lw)
	var reach: = _rpg_reach_w()
	_solve_arm_to(skel, RIGHT, right_t, chest_pose.basis
		* Vector3(-0.45, -0.15, 0.0).lerp(RPG_REACH_POLE, back), rw)
	_solve_arm_to(skel, LEFT, left_t, chest_pose.basis
		* Vector3(0.45, -0.1, 0.05).lerp(Vector3(0.35, 0.45, 0.1), reach), lw)





func _rpg_stage_x(skel: Skeleton3D, chest_pose: Transform3D, dev: Basis, 
		slung: Transform3D) -> Transform3D:
	var t: = rpg_stage_t
	var aim: = _rpg_aim_x(skel, chest_pose, dev)
	var loading: = _rpg_key(chest_pose, dev, RPG_LOAD_POS, RPG_PORT_AXIS)
	match rpg_stage:
		Soldier.RpgStage.DRAW:
			if t <= RPG_DRAW_GRAB:
				return slung



			var u: = _smoother((t - RPG_DRAW_GRAB) / (RPG_DRAW - RPG_DRAW_GRAB))
			return _rpg_path([slung, 
				_rpg_key(chest_pose, dev, RPG_LIFT_POS, RPG_LIFT_AXIS), 
				_rpg_key(chest_pose, dev, RPG_OVER_POS, RPG_OVER_AXIS), 
				_rpg_key(chest_pose, dev, RPG_SWING_POS, RPG_SWING_AXIS), aim], u)
		Soldier.RpgStage.AIM:
			if t > rpg_aim_fire:




				aim.origin -= aim.basis.z * RPG_SHOVE * _rpg_jolt(t - rpg_aim_fire)
			return aim
		Soldier.RpgStage.LOWER:
			return _rpg_path([aim, loading], _smoother(t / RPG_LOWER))
		Soldier.RpgStage.LOAD:

			var shove: = _rpg_ease((t - RPG_LOAD_ENTER) / (RPG_LOAD_SEAT - RPG_LOAD_ENTER))
			loading.origin -= loading.basis.z * 0.025 * sin(shove * PI)
			return loading
		Soldier.RpgStage.READY:
			return loading
		Soldier.RpgStage.RAISE:
			return _rpg_path([loading, aim], _smoother(t / RPG_RAISE))
		Soldier.RpgStage.STOW:


			return _rpg_path([loading, 
				_rpg_key(chest_pose, dev, RPG_SWING_POS, RPG_SWING_AXIS), 
				_rpg_key(chest_pose, dev, RPG_OVER_POS, RPG_OVER_AXIS), 
				_rpg_key(chest_pose, dev, RPG_LIFT_POS, RPG_LIFT_AXIS), slung], 
				_smoother(t / RPG_STOW))
	return slung




func _rpg_key(chest_pose: Transform3D, dev: Basis, pos: Vector3, axis: Vector3) -> Transform3D:
	return Transform3D(dev * Basis.looking_at( - axis.normalized(), Vector3.UP), 
		chest_pose.origin + dev * pos)




func _rpg_aim_x(skel: Skeleton3D, chest_pose: Transform3D, dev: Basis) -> Transform3D:
	var on: = chest_pose.origin + dev * RPG_ON_SHOULDER
	var local_target: Vector3 = skel.global_transform.affine_inverse() * rpg_target
	var d: = local_target - on
	var front: = dev * FWD
	front.y = 0.0
	front = front.normalized() if front.length_squared() > 1e-06 else FWD
	if d.length_squared() < 0.25:
		d = front
	var flat: = Vector3(d.x, 0.0, d.z)
	var yaw: = 0.0
	if flat.length_squared() > 1e-06:
		yaw = clampf(front.signed_angle_to(flat.normalized(), Vector3.UP), 
			- rpg_lay_yaw, rpg_lay_yaw)
	var pitch: = clampf(atan2(d.y, maxf(flat.length(), 0.01)), - rpg_lay_pitch, rpg_lay_pitch)
	var along: = front.rotated(Vector3.UP, yaw)
	var dir: = (along * cos(pitch) + Vector3.UP * sin(pitch)).normalized()
	return Transform3D(Basis.looking_at( - dir, Vector3.UP), on + dir * RPG_ON_AHEAD)





func _rpg_path(keys: Array, u: float) -> Transform3D:
	var n: = keys.size() - 1
	if n <= 0:
		return keys[0]
	var f: = clampf(u, 0.0, 1.0) * float(n)
	var i: = mini(int(f), n - 1)
	var w: = f - float(i)
	var a: Transform3D = keys[i]
	var b: Transform3D = keys[i + 1]
	var pa: Transform3D = keys[maxi(i - 1, 0)]
	var pb: Transform3D = keys[mini(i + 2, n)]
	var pos: = a.origin.cubic_interpolate(b.origin, pa.origin, pb.origin, w)
	var qa: = a.basis.orthonormalized().get_rotation_quaternion()
	var qb: = _same_side(qa, b.basis.orthonormalized().get_rotation_quaternion())
	var qpa: = _same_side(qa, pa.basis.orthonormalized().get_rotation_quaternion())
	var qpb: = _same_side(qb, pb.basis.orthonormalized().get_rotation_quaternion())
	var q: = qa.spherical_cubic_interpolate(qb, qpa, qpb, w).normalized()
	return Transform3D(Basis(q), pos)




static func _rpg_jolt(dt: float) -> float:
	if dt <= 0.0:
		return 0.0
	var u: = dt / RPG_JOLT_T
	return u * u * exp(2.0 - 2.0 * u)


static func _same_side(ref: Quaternion, q: Quaternion) -> Quaternion:
	return q if ref.dot(q) >= 0.0 else - q


static func _smoother(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)




func _rpg_carry_w(hand: int) -> float:
	var t: = rpg_stage_t
	if rpg_stage == Soldier.RpgStage.DRAW:
		return 1.0 - _rpg_ease(t / (0.18 if hand == RIGHT else 0.22))
	if rpg_stage == Soldier.RpgStage.STOW:
		var span: = 0.22 if hand == RIGHT else 0.3
		return _rpg_ease((t - (RPG_STOW - span)) / span)
	return 0.0



func _rpg_hand_w(hand: int) -> float:
	var t: = rpg_stage_t
	if rpg_stage == Soldier.RpgStage.DRAW:
		if hand == RIGHT:
			return _rpg_ease(t / RPG_DRAW_GRAB)

		return _rpg_ease((t - 0.85) / 0.3)
	if rpg_stage == Soldier.RpgStage.STOW:
		if hand == RIGHT:
			return 1.0 - _rpg_ease((t - (RPG_STOW - 0.22)) / 0.22)
		return 1.0 - _rpg_ease(t / 0.25)
	return 1.0




func _rpg_back_w() -> float:
	var t: = rpg_stage_t
	if rpg_stage == Soldier.RpgStage.DRAW:
		return 1.0 - _rpg_ease((t - RPG_DRAW_GRAB) / 0.35)
	if rpg_stage == Soldier.RpgStage.STOW:
		return _rpg_ease((t - 0.4) / 0.25) * (1.0 - _rpg_ease((t - (RPG_STOW - 0.22)) / 0.22))
	return 0.0


static func _rpg_ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)




func _rpg_aimed() -> float:
	var t: = rpg_stage_t
	match rpg_stage:
		Soldier.RpgStage.DRAW:
			return _rpg_ease((t - (RPG_DRAW - 0.4)) / 0.4)
		Soldier.RpgStage.AIM:
			return 1.0
		Soldier.RpgStage.LOWER:
			return 1.0 - _rpg_ease(t / RPG_LOWER)
		Soldier.RpgStage.RAISE:
			return _rpg_ease((t - (RPG_RAISE - 0.32)) / 0.32)
	return 0.0




func _rpg_hands_back() -> float:


	if rpg_stage == Soldier.RpgStage.DRAW:
		return 1.0 - _rpg_ease(rpg_stage_t / 0.3)
	if rpg_stage == Soldier.RpgStage.STOW:
		return _rpg_ease((rpg_stage_t - (RPG_STOW - 0.3)) / 0.3)
	return 0.0



func _rpg_reach_w() -> float:
	if rpg_stage != Soldier.RpgStage.LOAD:
		return 0.0
	var t: = rpg_stage_t
	return _rpg_ease(t / RPG_LOAD_REACH)\
	* (1.0 - _rpg_ease((t - RPG_LOAD_TAKE) / (RPG_LOAD_ALIGN - RPG_LOAD_TAKE)))





func _rpg_left_target(x: Transform3D) -> Vector3:
	var grip: = x * rpg_grip_l
	if rpg_stage != Soldier.RpgStage.LOAD:
		return grip
	var t: = rpg_stage_t
	if t < RPG_LOAD_TAKE:
		var at: = grip.lerp(_rpg_spare_grip(), _rpg_ease(t / RPG_LOAD_REACH))
		if t > RPG_LOAD_REACH and rpg_spare != null and is_instance_valid(rpg_spare):


			var u: = (t - RPG_LOAD_REACH) / (RPG_LOAD_TAKE - RPG_LOAD_REACH)
			at += _rpg_spare_x().basis.z.normalized() * RPG_LOAD_TUG\
			* absf(sin(u * PI * 3.0)) * (0.6 + 0.4 * u)
		return at
	if t < RPG_LOAD_SEAT + 0.04:
		return _rpg_round_x * RPG_ROUND_GRIP
	var seated: = (x * Transform3D(Basis.IDENTITY, rpg_seat)) * RPG_ROUND_GRIP
	return seated.lerp(grip, _rpg_ease((t - RPG_LOAD_SEAT - 0.04)
		/ (RPG_LOAD_REGRIP - RPG_LOAD_SEAT - 0.04)))




func _rpg_spare_x() -> Transform3D:
	var holder: = rpg_spare.get_parent() as Node3D
	var sx: = (holder.transform if holder != null else Transform3D.IDENTITY)\
	* rpg_spare.transform
	return sx


func _rpg_spare_grip() -> Vector3:
	if rpg_spare == null or not is_instance_valid(rpg_spare):
		return _rpg_round_x * RPG_ROUND_GRIP

	return _rpg_spare_x() * Vector3(0.0, -0.06, 0.13)




func _place_rpg_round(x: Transform3D, dev: Basis) -> void :
	if rpg_round_node == null or not is_instance_valid(rpg_round_node):
		return
	var seat_x: = x * Transform3D(Basis.IDENTITY, rpg_seat)
	var from: = seat_x
	if rpg_spare != null and is_instance_valid(rpg_spare):
		var sx: = _rpg_spare_x()
		from = Transform3D(sx.basis.orthonormalized(), sx.origin)
	var pre: = seat_x.translated_local(Vector3(0.0, 0.0, RPG_PRE_INSERT))
	var t: = rpg_stage_t
	var k1: = _rpg_ease((t - RPG_LOAD_TAKE) / (RPG_LOAD_ALIGN - RPG_LOAD_TAKE))
	var k2: = _rpg_ease((t - RPG_LOAD_ENTER) / (RPG_LOAD_SEAT - RPG_LOAD_ENTER))
	var rx: = from.interpolate_with(pre, k1)
	rx.origin += dev * RPG_ROUND_ARC * sin(k1 * PI)
	if RPG_LOAD_ENTER > RPG_LOAD_ALIGN:

		var u: = clampf((rpg_stage_t - RPG_LOAD_ALIGN) / (RPG_LOAD_ENTER - RPG_LOAD_ALIGN), 
			0.0, 1.0)
		if u > 0.0 and u < 1.0:
			rx.basis = rx.basis * Basis(Vector3.BACK, RPG_LOAD_TWIST * sin(u * TAU * 1.5) * (1.0 - u))
	rx = rx.interpolate_with(seat_x, k2)
	rpg_round_node.transform = rx
	_rpg_round_x = rx









func set_rifle_grips(gun: Node3D, u: float) -> void :
	var r: Node3D = gun.get_node_or_null("GripR") if gun != null else null
	var l: Node3D = gun.get_node_or_null("GripL") if gun != null else null
	var f: Node3D = gun.get_node_or_null("GripF") if gun != null else null
	fist_on = r != null and l != null
	has_foregrip = fist_on and f != null
	fore_w = 0.0
	_turned_ok = false
	if not fist_on:
		grip_r = GRIP_R
		grip_l = GRIP_L
		carry_grip_l = CARRY_GRIP_L
		return
	var fr: = _fist(RIGHT, r.basis)
	grip_r = r.position * u - fr * FIST
	grip_r_turn = fr * FIST_REST_R
	var fl: = _fist(LEFT, l.basis)
	grip_l = l.position * u - fl * FIST
	grip_l_turn = fl * FIST_REST_L
	carry_grip_l = Vector3(grip_l.x, grip_l.y, CARRY_GRIP_L.z)
	var c: Node3D = gun.get_node_or_null("GripC")
	if c != null:
		carry_grip_l = c.position * u - fl * FIST
	if has_foregrip:
		var ff: = _fist(LEFT, f.basis)
		grip_f = f.position * u - ff * FIST
		grip_f_turn = ff * FIST_REST_L





static func _fist(side: int, m: Basis) -> Basis:
	var p: = m.y.normalized()
	var t: = m.z.normalized()
	var l: = p.cross(t) if side == RIGHT else t.cross(p)
	return Basis(l.normalized(), p, t)






func set_exact_fists(p_r: Vector3, t_r: Vector3, p_l: Vector3, t_l: Vector3) -> void :
	_exact_turn_r = _fist(RIGHT, Basis(Vector3.RIGHT, p_r, t_r)) * FIST_REST_R
	_exact_turn_l = _fist(LEFT, Basis(Vector3.RIGHT, p_l, t_l)) * FIST_REST_L
	_exact_turned_ok = false
	exact_fists = true






static func fist_wrist(side: int, at: Vector3, p: Vector3, t: Vector3) -> Vector3:
	return at - _fist(side, Basis(Vector3.RIGHT, p, t)) * FIST






func _close_exact_hands(skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	if not exact_fists or not gunner_hands_on or exact_fist_w <= 0.002\
	or _hand.size() <= LEFT or _hand[RIGHT] < 0 or _hand[LEFT] < 0:
		return
	if not _exact_turned_ok:
		_exact_turned_r = (_exact_turn_r * skel.get_bone_global_rest(_hand[RIGHT]).basis).orthonormalized()
		_exact_turned_l = (_exact_turn_l * skel.get_bone_global_rest(_hand[LEFT]).basis).orthonormalized()
		_exact_turned_ok = true
	left_w *= 1.0 - clampf(maxf(maxf(lmg_reload_w, left_reach_w), jam_w), 0.0, 1.0)
	for side: int in [RIGHT, LEFT]:
		var w: = (right_w if side == RIGHT else left_w) * exact_fist_w
		if w <= 0.002:
			continue
		var want: = rifle.basis * (_exact_turned_r if side == RIGHT else _exact_turned_l)
		var hp: = skel.get_bone_global_pose(_hand[side])
		hp.basis = want if w >= 0.998 else hp.basis.orthonormalized().slerp(want, w)
		skel.set_bone_global_pose(_hand[side], hp)





func _close_hands(skel: Skeleton3D, rifle: Transform3D, right_w: float, left_w: float) -> void :
	if not fist_on or exact_grips or _hand.size() <= RIGHT or _hand[RIGHT] < 0 or _hand[LEFT] < 0:
		return
	if not _turned_ok:
		var rest_r: = skel.get_bone_global_rest(_hand[RIGHT]).basis
		var rest_l: = skel.get_bone_global_rest(_hand[LEFT]).basis
		_turned_r = (grip_r_turn * rest_r).orthonormalized()
		_turned_l = (grip_l_turn * rest_l).orthonormalized()
		_turned_f = (grip_f_turn * rest_l).orthonormalized()
		_turned_ok = true
	for side: int in [RIGHT, LEFT]:
		var w: = right_w if side == RIGHT else left_w
		if w <= 0.002:
			continue
		var turned: = _turned_r
		if side == LEFT:
			if fore_w >= 0.998:
				turned = _turned_f
			elif fore_w > 0.002:
				turned = _turned_l.slerp(_turned_f, fore_w)
			else:
				turned = _turned_l
		var want: = rifle.basis * turned
		var hp: = skel.get_bone_global_pose(_hand[side])


		hp.basis = want if w >= 0.998 else hp.basis.orthonormalized().slerp(want, w)
		skel.set_bone_global_pose(_hand[side], hp)


func _apply_carry(skel: Skeleton3D, right_w: = 1.0, left_w: = 1.0) -> void :
	if _spine.is_empty() or rifle_node == null:
		return
	var chest_pose: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var rifle: = _rifle_x








	var braced: float = brace if parapet.x < INF else 0.0
	var carry_from: = carry_grip_l
	if fist_on and not exact_grips:



		carry_from = _aim_left_grip(skel, rifle, carry_grip_l.z)
	var carry_l: = grip_l if exact_grips else carry_from.lerp(grip_l, braced)
	var carry_pole_r: = CARRY_POLE_R
	var carry_pole_l: = CARRY_POLE_L
	if stock_on:


		var aimed_up: = clampf(aim_blend * (1.0 - blind) * (1.0 - braced)
			* (1.0 - stock_jam), 0.0, 1.0)
		if not exact_grips and braced > 0.002 and blind <= 0.002:
			carry_l = carry_l.lerp(_aim_left_grip(skel, rifle), braced)
		if aimed_up > 0.002:
			if not exact_grips:
				carry_l = carry_l.lerp(_aim_left_grip(skel, rifle), aimed_up)
			carry_pole_r = carry_pole_r.lerp(AIM_POLE_R, aimed_up)
			carry_pole_l = carry_pole_l.lerp(AIM_POLE_L, aimed_up)



	fore_w = 0.0
	if has_foregrip and fist_on and not exact_grips and _arm_up[LEFT] >= 0\
	and _arm_len > 0.0:
		var out_w: = clampf(maxf(braced, aim_blend * (1.0 - blind) * (1.0 - stock_jam)), 0.0, 1.0)
		if out_w > 0.002 and skel.get_bone_global_pose(_arm_up[LEFT]).origin\
		.distance_to(rifle * grip_f) <= _arm_len * AIM_REACH:
			fore_w = out_w
			carry_l = carry_l.lerp(grip_f, fore_w)
	left_grip_used = carry_l
	var el_r: = _bent_elbow(skel, RIGHT, rifle * grip_r, chest_pose.basis * carry_pole_r)
	var el_l: = _bent_elbow(skel, LEFT, rifle * carry_l, chest_pose.basis * carry_pole_l)

	if dive_hold > 0.002:
		el_r = DiveTake.elbow(self, skel, RIGHT, rifle * grip_r, chest_pose.basis * carry_pole_r, el_r, dive_hold)
		el_l = DiveTake.elbow(self, skel, LEFT, rifle * carry_l, chest_pose.basis * carry_pole_l, el_l, dive_hold)





	if bipod_weapon and mount > 0.002 and slide <= 0.002:
		if exact_grips and _arm_len > 0.0:



			var short: = 0.0
			for side: int in [LEFT, RIGHT]:
				if _arm_up[side] < 0:
					continue
				var probe: Vector3 = reach_probe_l if side == LEFT else reach_probe_r
				short = maxf(short, skel.get_bone_global_pose(_arm_up[side]).origin
					.distance_to(rifle * probe) - _arm_len)
			reach_short = maxf(short, 0.0)


			var inv: = rifle.affine_inverse()
			for side: int in [LEFT, RIGHT]:
				if _arm_up[side] >= 0:
					shoulder_gun[side] = inv\
					* skel.get_bone_global_pose(_arm_up[side]).origin
			arm_reach = _arm_len
		var operate: = maxf(brace, aim_blend)











		var controls: = 1.0
		if not mount_hands_on:




			controls = maxf(operate, 0.0 if mount_requested else 1.0)
		var hold_w: = lerpf(1.0, controls, mount)
		right_w *= hold_w
		left_w *= hold_w





		if controls > 0.002:
			if right_w > 0.002:
				_solve_arm_to(skel, RIGHT, rifle * grip_r, 
					chest_pose.basis * Vector3(-0.45, -0.1, 0.08), right_w)
			if left_w > 0.002:
				_solve_arm_to(skel, LEFT, _left_grip(skel, rifle, chest_pose), 
					chest_pose.basis * Vector3(0.45, -0.1, 0.1), left_w)
			_close_exact_hands(skel, rifle, right_w, left_w)
			_lmg_reload_hands(skel, rifle, chest_pose)
			return



	if rl_w > 0.002:
		RIFLE_LOCO_POSE.arms(self, skel, rifle, right_w, left_w)
		if rl_w >= 0.998:
			return
		right_w *= 1.0 - rl_w
		left_w *= 1.0 - rl_w

	if lip_take_w > 0.002:
		LIP_POSE.arms(self, skel, rifle, right_w, left_w)
		if lip_take_w >= 0.998:
			return


	if crouch_w > 0.002:
		CROUCH_POSE.arms(self, skel, rifle, right_w, left_w)
		if crouch_w >= 0.998:
			return
		right_w *= 1.0 - crouch_w
		left_w *= 1.0 - crouch_w


	if cqb_w > 0.002:
		CQB_POSE.arms(self, skel, rifle, right_w, left_w)
		if cqb_w >= 0.998:
			return
		right_w *= 1.0 - cqb_w
		left_w *= 1.0 - cqb_w

	if run_cover_w > 0.002:
		RUN_COVER_POSE.arms(self, skel, rifle, right_w, left_w)
		if run_cover_w >= 0.998:
			return

	if blind_take_w > 0.002:
		BLIND_POSE.arms(self, skel, rifle, right_w, left_w)
		if blind_take_w >= 0.998:
			return
	if blind > 0.002 and BlindFireAnim.enabled:


		var pole_r: = BLIND_POLE_R if blind_hold_on else Vector3(-0.7, 0.25, -0.3)
		var pole_l: = BLIND_POLE_L if blind_hold_on else Vector3(0.7, 0.25, -0.3)
		if right_w > 0.002:
			_place_arm(skel, RIGHT, el_r, rifle * grip_r, right_w)
			_solve_arm_to(skel, RIGHT, rifle * blind_grip(RIGHT), pole_r, blind * right_w)
		if left_w > 0.002:
			_place_arm(skel, LEFT, el_l, rifle * grip_l, left_w)
			_solve_arm_to(skel, LEFT, rifle * blind_grip(LEFT), pole_l, blind * left_w)
		_blind_grips(skel, rifle.basis, blind)
		return




	if brace > 0.002 and parapet.x < INF:
		var lip: Vector3 = skel.global_transform.affine_inverse() * parapet
		var out: = _lip_bearing(skel)


		var side: = Vector3.UP.cross(out).normalized()
		el_l = el_l.lerp(_within_reach(skel, lip
			+ side * BRACE_ELBOW_SIDE
			- out * BRACE_ELBOW_BACK
			+ Vector3.UP * BRACE_ELBOW_UP, LEFT), brace)
		el_r = el_r.lerp(chest_pose.origin + chest_pose.basis * BRACE_ELBOW_R, brace)
	elif blind > 0.002:












		el_r = el_r.lerp(_toward(skel, RIGHT, rifle * grip_r), blind)
		el_l = el_l.lerp(_toward(skel, LEFT, rifle * grip_l), blind)





















	var cw: = clampf(clearance_shift / CLEAR_ELBOW_AT, 0.0, 1.0) * braced
	if cw > 0.002:
		el_r = el_r.lerp(_toward(skel, RIGHT, rifle * grip_r), cw)
		el_l = el_l.lerp(_toward(skel, LEFT, rifle * carry_l), cw)
	if right_w > 0.002:
		_place_arm(skel, RIGHT, el_r, rifle * grip_r, right_w)
	if left_w > 0.002:
		_place_arm(skel, LEFT, el_l, rifle * carry_l, left_w)



	if stock_on and braced > 0.002 and blind <= 0.002:
		if right_w > 0.002:
			_solve_arm_to(skel, RIGHT, rifle * grip_r, chest_pose.basis * AIM_POLE_R, 
				braced * right_w)
		if left_w > 0.002 and _arm_up[LEFT] >= 0:
			var sh_l: = skel.get_bone_global_pose(_arm_up[LEFT]).origin
			_solve_arm_to(skel, LEFT, rifle * carry_l, el_l - sh_l, braced * left_w)
	_close_hands(skel, rifle, right_w * (1.0 - defence), left_w * (1.0 - defence))
	if defence > 0.002 and TrenchRuns.polish_on:

		_solve_arm_to(skel, RIGHT, rifle * blind_grip(RIGHT), Vector3(-0.6, -0.15, -0.1), defence * right_w)
		_solve_arm_to(skel, LEFT, rifle * blind_grip(LEFT), Vector3(0.6, -0.1, 0.1), defence * left_w)
		_blind_grips(skel, rifle.basis, defence)
	if exact_grips:




		if right_w > 0.002:
			_solve_arm_to(skel, RIGHT, rifle * grip_r, 
				chest_pose.basis * Vector3(-0.45, -0.1, 0.08), right_w)
		if left_w > 0.002:
			_solve_arm_to(skel, LEFT, _left_grip(skel, rifle, chest_pose), 
				chest_pose.basis * Vector3(0.45, -0.1, 0.1), left_w)
		_close_exact_hands(skel, rifle, right_w, left_w)


	if jam_w > 0.002:
		_jam_hands(skel, rifle, chest_pose, left_w, carry_l, carry_pole_l)
	_lmg_reload_hands(skel, rifle, chest_pose)




func _lmg_reload_hands(skel: Skeleton3D, rifle: Transform3D, 
		chest_pose: Transform3D) -> void :
	if lmg_reload_w > 0.002:
		_solve_arm_to(skel, LEFT, _left_grip(skel, rifle, chest_pose), 
			chest_pose.basis * Vector3(0.45, -0.1, 0.1), lmg_reload_w)
	if lmg_box_hand > 0.002 and lmg_box_node != null and is_instance_valid(lmg_box_node)\
	and _hand.size() > LEFT and _hand[LEFT] >= 0:
		var root: = lmg_box_node.get_parent() as Node3D
		if root == null:
			return
		var wrist: = skel.get_bone_global_pose(_hand[LEFT]).origin
		var at: Vector3 = (rifle * root.transform).affine_inverse()\
		* (wrist + rifle.basis * LMG_BOX_HELD)
		_place(lmg_box_node, lmg_box_rest.interpolate_with(
			Transform3D(lmg_box_rest.basis, at), lmg_box_hand))




func _left_grip(skel: Skeleton3D, rifle: Transform3D, chest_pose: Transform3D) -> Vector3:
	var t: = rifle * grip_l
	if left_reach_w > 0.002 and not _spine.is_empty():
		var chest: int = _spine[_spine.size() - 1]
		var dev: = chest_pose.basis * skel.get_bone_global_rest(chest).basis.inverse()
		t = t.lerp(chest_pose.origin + dev * left_reach, left_reach_w)
	return t










func _jam_tick() -> void :
	if _jam_sample == null:
		_jam_sample = JAM_DRILL.Sample.new()
	var dt: = clampf(_t - _jam_at, 0.0, 0.1) if _jam_at >= 0.0 else 0.0
	_jam_at = _t
	var now: = Engine.get_physics_frames()
	var woke: = _jam_seen < 0 or now - _jam_seen > 6
	_jam_seen = now
	if woke:

		_jam_draw = jam_deal if jam_on else null
		_jam_t = jam_clock
		jam_w = 1.0 if jam_on and jam_deal != null and jam_clock > JAM_DRILL.FADE_IN else 0.0
	elif jam_on and jam_deal != null:
		if _jam_draw != jam_deal or jam_clock < _jam_t - 0.08 or jam_clock > _jam_t + 0.25:
			if jam_w > 0.002 and _jam_draw != null:
				jam_w = move_toward(jam_w, 0.0, dt / JAM_DRILL.FADE_OUT)
			else:
				jam_w = 0.0
				_jam_draw = jam_deal
				_jam_t = jam_clock
		else:
			_jam_t = maxf(_jam_t + dt, jam_clock)
			jam_w = move_toward(jam_w, 1.0, dt / JAM_DRILL.FADE_IN)
	else:
		jam_w = move_toward(jam_w, 0.0, dt / JAM_DRILL.FADE_OUT)
	if _jam_draw == null:
		jam_w = 0.0
	if jam_w > 0.002:
		JAM_DRILL.body(_jam_draw, _jam_t, _jam_sample)






func _jam_seat(skel: Skeleton3D, chest_pose: Transform3D, x: Transform3D) -> Transform3D:
	var o = _jam_sample
	var w: = _jam_weight()
	var h: float = o.hold * w
	var b: = x.basis
	var at: = x.origin
	if h > 0.0005:
		var seat: = Basis(Vector3.UP, o.yaw) * Basis(Vector3.RIGHT, o.pitch)\
		* Basis(FWD, - o.cant)
		b = b.slerp(seat, h)
		at = at.lerp(chest_pose.origin + o.seat + Vector3(0.0, 0.0, carry_out), h)
	b = b * Basis(Vector3.RIGHT, o.jolt_turn.x * w) * Basis(FWD, o.jolt_turn.y * w)
	at += b * (o.jolt * w)







	if w > 0.002 and (o.tap > 0.0 or o.rack > 0.0):
		var x0: = Transform3D(b, at)
		var need: = Vector3.ZERO
		if o.tap > 0.0:
			need += _jam_furthest(skel, x0, o.tap_pts) * float(o.tap)
		if o.rack > 0.0:
			need += _jam_furthest(skel, x0, o.rack_pts) * float(o.rack)
		at += need * w
	return Transform3D(b, at)




func _jam_furthest(skel: Skeleton3D, x0: Transform3D, pts: PackedVector3Array) -> Vector3:
	var best: = Vector3.ZERO
	for p in pts:
		var n: = _jam_reach(skel, x0 * p)
		if n.length_squared() > best.length_squared():
			best = n
	return best






func _jam_reach(skel: Skeleton3D, p: Vector3) -> Vector3:
	if _arm_len <= 0.0 or _arm_up[LEFT] < 0:
		return Vector3.ZERO
	var d: = p - skel.get_bone_global_pose(_arm_up[LEFT]).origin
	var dl: = d.length()
	if dl < 0.0001:
		return Vector3.ZERO
	var over: = dl - _arm_len * JAM_REACH_FRAC
	var m: = JAM_REACH_SOFT
	if over <= - m:
		return Vector3.ZERO
	var take: = over if over >= m else (over + m) * (over + m) / (4.0 * m)
	return - d / dl * take





func _jam_weight() -> float:
	return jam_w * (1.0 - clampf(maxf(downed, ragdoll), 0.0, 1.0))




func _jam_seat_prone(x: Transform3D) -> Transform3D:
	var o = _jam_sample
	var w: = _jam_weight()
	var h: float = o.hold * w
	var b: = x.basis * Basis(FWD, - o.cant * 1.3 * h) * Basis(Vector3.RIGHT, -0.06 * h)
	var at: = x.origin + x.basis * (Vector3(0.02, 0.03, -0.07) * h / Soldier.MODEL_SCALE)
	b = b * Basis(Vector3.RIGHT, o.jolt_turn.x * w) * Basis(FWD, o.jolt_turn.y * w)
	at += b * (o.jolt * w)
	return Transform3D(b, at)







func _jam_hands(skel: Skeleton3D, rifle: Transform3D, chest_pose: Transform3D, 
		left_w: float, grip: Vector3, pole: Vector3) -> void :
	var w: = _jam_weight() * clampf(left_w, 0.0, 1.0)
	if w <= 0.002 or _jam_draw == null or _hand.size() <= LEFT or _hand[LEFT] < 0:
		return
	var turn0: = grip_l_turn.slerp(grip_f_turn, fore_w) if fore_w > 0.002 else grip_l_turn
	var o = _jam_sample
	JAM_DRILL.hand(_jam_draw, _jam_t, grip, turn0, pole, o)
	_solve_arm_to(skel, LEFT, rifle * o.wrist, chest_pose.basis * o.pole, w)
	_jam_turn_hand(skel, rifle, o.turn, w)
	_jam_look(skel, rifle)



func _jam_hands_prone(skel: Skeleton3D) -> void :
	if _jam_draw == null or _hand.size() <= LEFT or _hand[LEFT] < 0\
	or _arm_up[LEFT] < 0 or _arm_lo[LEFT] < 0:
		return
	var o = _jam_sample
	JAM_DRILL.hand(_jam_draw, _jam_t, grip_l, grip_l_turn, Vector3.ZERO, o)
	var target: Vector3 = _rifle_x * o.wrist
	var shoulder: = skel.get_bone_global_pose(_arm_up[LEFT]).origin
	var elbow: = skel.get_bone_global_pose(_arm_lo[LEFT]).origin
	var w: = _jam_weight()
	_solve_arm_to(skel, LEFT, target, elbow - (shoulder + target) * 0.5, w)
	_jam_turn_hand(skel, _rifle_x, o.turn, w)
	_jam_look(skel, _rifle_x)




func _jam_turn_hand(skel: Skeleton3D, rifle: Transform3D, turn: Basis, w: float) -> void :
	if not fist_on or exact_grips:
		return
	var rest_l: = skel.get_bone_global_rest(_hand[LEFT]).basis
	var want: = rifle.basis * (turn * rest_l).orthonormalized()
	var hp: = skel.get_bone_global_pose(_hand[LEFT])
	hp.basis = want if w >= 0.998 else hp.basis.orthonormalized().slerp(want, w)
	skel.set_bone_global_pose(_hand[LEFT], hp)





func _jam_look(skel: Skeleton3D, rifle: Transform3D) -> void :
	var lw: float = _jam_weight() * float(_jam_sample.look)
	if lw <= 0.002 or _head < 0:
		return
	var head: = skel.get_bone_global_pose(_head).origin
	var want: Vector3 = rifle * _jam_sample.port - head
	if want.length_squared() < 0.0001:
		return
	want = want.normalized()
	var face: = _face_dir(skel, _head)
	var ang: = face.angle_to(want)
	var axis: = face.cross(want)
	if ang < 0.01 or axis.length_squared() < 1e-06:
		return
	axis = axis.normalized()
	ang = minf(ang, JAM_LOOK_MAX) * lw
	if _neck >= 0:
		_rotate_global(skel, _neck, axis, ang * 0.45)
		_rotate_global(skel, _head, axis, ang * 0.55)
	else:
		_rotate_global(skel, _head, axis, ang)














func _toward(skel: Skeleton3D, side: int, target: Vector3) -> Vector3:
	if _arm_up[side] < 0 or _upper_len <= 0.0:
		return target
	var sh: = skel.get_bone_global_pose(_arm_up[side]).origin
	var d: = target - sh
	if d.length_squared() < 1e-06:
		return target
	return sh + d.normalized() * _upper_len


func _pick_sign_arm(skel: Skeleton3D) -> int:
	if sign_kind == Sign.NONE or _spine.is_empty():
		return LEFT
	if sign_kind == Sign.FLANK_RIGHT:
		return RIGHT
	if not sign_directed:
		return LEFT
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).origin
	var d: Vector3 = skel.global_transform.affine_inverse() * sign_at - chest
	d.y = 0.0
	if d.length_squared() < 0.01:
		return LEFT

	return RIGHT if d.normalized().x < -0.42 else LEFT










func _apply_sign(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var arm: = _sign_arm
	if _arm_up[arm] < 0:
		return

	var ph: = clampf(sign_phase, 0.0, 1.0)


	var env: = clampf(ph / 0.14, 0.0, 1.0) * clampf((1.0 - ph) / 0.16, 0.0, 1.0)
	var ww: = w * env
	if ww <= 0.002:
		return

	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1])
	var fwd: = chest.basis * FWD
	var left: = chest.basis * Vector3(1, 0, 0)
	var up: = Vector3.UP
	var sd: = 1.0 if arm == LEFT else -1.0
	var out: = left * sd
	var shoulder: = skel.get_bone_global_pose(_arm_up[arm]).origin



	var to: = fwd
	if sign_directed:
		var d: Vector3 = skel.global_transform.affine_inverse() * sign_at - shoulder
		if d.length_squared() > 0.04:
			to = d.normalized()

	var wrist: = shoulder + to * SIGN_TUCK
	var elbow: = shoulder + out * 0.22

	match sign_kind:
		Sign.ENEMY_AHEAD:


			var jab: = 0.5 - 0.5 * cos(ph * TAU * 4.0)
			var r: = lerpf(SIGN_TUCK + 0.08, SIGN_REACH, jab)
			wrist = shoulder + to * r
			elbow = shoulder + to * (r * 0.5) + up * 0.05 + out * 0.08

		Sign.SUPPRESS:


			var pump: = 0.5 - 0.5 * cos(ph * TAU * 3.0)
			elbow = shoulder + out * 0.3 + fwd * 0.04 - up * 0.02
			wrist = elbow + up * (0.28 + 0.06 * pump) - out * 0.05 + fwd * 0.03

		Sign.FLANK_LEFT, Sign.FLANK_RIGHT:




			var going: = left if sign_kind == Sign.FLANK_LEFT else - left
			var dir: = (going * 0.88 + fwd * 0.42 - up * 0.1).normalized()
			var beats: = 2.0 if sign_kind == Sign.FLANK_LEFT else 3.0
			var push: = 0.5 - 0.5 * cos(ph * TAU * beats)
			var r2: = lerpf(0.34, SIGN_REACH, push)
			wrist = shoulder + dir * r2
			elbow = shoulder + dir * (r2 * 0.48) + up * 0.04

		Sign.MOVE_UP:



			var beat: = fposmod(ph * 2.0, 1.0)
			var k: = 0.5 - 0.5 * cos(beat * TAU)
			wrist = shoulder + to * lerpf(SIGN_REACH, 0.12, k)\
			+ up * lerpf(0.02, 0.34, k) - out * (0.1 * k)
			elbow = shoulder + to * 0.22 + up * (0.06 + 0.1 * k) + out * 0.14

		Sign.HALT:


			var settle: = clampf(ph / 0.22, 0.0, 1.0)
			settle = settle * settle * (3.0 - 2.0 * settle)
			elbow = shoulder + out * 0.2 + up * 0.04
			wrist = elbow + up * (0.38 * settle) + fwd * 0.05

		Sign.GET_DOWN:

			var press: = 0.5 - 0.5 * cos(ph * TAU * 3.0)
			elbow = shoulder + out * 0.26 + fwd * 0.1 - up * 0.04
			wrist = shoulder + out * 0.22 + fwd * 0.26\
			+ up * lerpf(0.12, -0.3, press)

		Sign.RALLY:

			var ang: = ph * TAU * 2.5
			elbow = shoulder + up * 0.26 + out * 0.1
			wrist = shoulder + up * 0.58 + (left * cos(ang) + fwd * sin(ang)) * 0.17

		Sign.COVER_ME:



			var k2: = clampf((ph - 0.32) / 0.42, 0.0, 1.0)
			k2 = k2 * k2 * (3.0 - 2.0 * k2)
			var face: = shoulder + up * 0.3 + fwd * 0.14 + out * 0.02
			wrist = face.lerp(shoulder + to * SIGN_REACH, k2)
			elbow = (shoulder + up * 0.14 + out * 0.18).lerp(
				shoulder + to * 0.3 + out * 0.06, k2)

		Sign.LISTEN:

			elbow = shoulder + out * 0.3 - fwd * 0.08
			wrist = shoulder + up * 0.32 + out * 0.13 - fwd * 0.05

		Sign.AMMO:


			var tap: = 0.5 - 0.5 * cos(ph * TAU * 3.0)
			elbow = shoulder + out * 0.22 - up * 0.22
			wrist = shoulder + fwd * 0.16 + out * 0.04\
			- up * (0.44 - 0.05 * tap)

		Sign.CASUALTY:

			var tap2: = 0.5 - 0.5 * cos(ph * TAU * 2.0)
			elbow = shoulder + out * 0.28 + up * 0.16
			wrist = shoulder + up * (0.46 - 0.06 * tap2) - out * 0.09 - fwd * 0.02

		Sign.WEDGE:


			_apply_wedge(skel, chest, ww)
			return

		Sign.HIGH_FIVE:




			var meet: Vector3 = skel.global_transform.affine_inverse() * sign_at
			var reach: = meet - shoulder
			if reach.length() > SIGN_REACH:
				meet = shoulder + reach.normalized() * SIGN_REACH
			var cock: = shoulder + up * 0.31 + out * 0.15 - fwd * 0.07
			var rise: = smoothstep(0.04, 0.34, ph)
			var land: = smoothstep(0.34, 0.47, ph) * (1.0 - smoothstep(0.62, 0.92, ph))

			var through: = sin(clampf((ph - 0.4) / 0.12, 0.0, 1.0) * PI) * 0.03
			wrist = shoulder.lerp(cock, rise).lerp(meet + (meet - shoulder).normalized() * through, land)
			elbow = shoulder + out * 0.26 + up * lerpf(0.04, 0.16, rise)\
			+ fwd * (0.05 + 0.1 * land) - up * 0.06 * land

	_place_arm(skel, arm, elbow, wrist, ww)



	if sign_directed:
		var yaw: = clampf(wrapf(atan2(to.x, to.z), - PI, PI), -1.0, 1.0)
		_rotate_global(skel, _neck, Vector3.UP, yaw * SIGN_HEAD_YAW * 0.55 * ww)
		_rotate_global(skel, _head, Vector3.UP, yaw * SIGN_HEAD_YAW * 0.45 * ww)
		for i in _spine.size():
			_rotate_global(skel, _spine[i], Vector3.UP, 
				yaw * 0.22 * ww / float(_spine.size()))




func _apply_wedge(skel: Skeleton3D, chest: Transform3D, w: float) -> void :
	var fwd: = chest.basis * FWD
	var left: = chest.basis * Vector3(1, 0, 0)
	for i in 2:
		if _arm_up[i] < 0:
			continue
		var sd: = 1.0 if i == LEFT else -1.0
		var dir: = (left * sd * 0.78 - Vector3.UP * 0.56 + fwd * 0.28).normalized()
		var shoulder: = skel.get_bone_global_pose(_arm_up[i]).origin
		_place_arm(skel, i, shoulder + dir * 0.26, shoulder + dir * SIGN_REACH, w)













































const CRAWL_ARM_REACH: = 0.4
const CRAWL_ARM_OUT: = 0.13
const CRAWL_ARM_RIDE: = Vector2(0.06, 0.17)
const CRAWL_ARM_LIFT: = 0.07
const CRAWL_REACH_END: = 0.175
const CRAWL_KNEE_UP: = 0.4
const CRAWL_KNEE_OUT: = 0.34
const CRAWL_LEG_BACK: = 0.84
const CRAWL_LEG_OUT: = 0.11
const CRAWL_TWIST: = deg_to_rad(11.0)
const CRAWL_HIP_TWIST: = deg_to_rad(7.0)
const CRAWL_LIFT: = deg_to_rad(7.0)
const CRAWL_HIP_ROLL: = deg_to_rad(9.0)
const CRAWL_LOOK: = deg_to_rad(24.0)
const CRAWL_NOD: = deg_to_rad(6.0)
const CRAWL_REST_TURN: = deg_to_rad(62.0)
const CRAWL_REST_BREATH: = deg_to_rad(2.2)

var _cr_hand_w: = [Vector3.INF, Vector3.INF]
var _cr_hand_s: = [Vector3.INF, Vector3.INF]
var _cr_from_s: = [Vector3.INF, Vector3.INF]
var _cr_foot_w: = [Vector3.INF, Vector3.INF]
var _cr_foot_s: = [Vector3.INF, Vector3.INF]
var _cr_u: = [-1.0, -1.0]
var _cr_rests: = 0
var _cr_was_resting: = false



func _crawl_forget() -> void :
	if _cr_u[0] < 0.0:
		return
	for i in 2:
		_cr_hand_w[i] = Vector3.INF
		_cr_hand_s[i] = Vector3.INF
		_cr_from_s[i] = Vector3.INF
		_cr_foot_w[i] = Vector3.INF
		_cr_foot_s[i] = Vector3.INF
		_cr_u[i] = -1.0


func _apply_crawl(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or _legs.size() < 2 or _arm_up.size() < 2 or _hips < 0:
		return
	var eff: = clampf(crawl_effort, 0.0, 1.0)
	var rest: = clampf(crawl_rest, 0.0, 1.0)
	var g: = skel.global_transform
	var inv: = g.affine_inverse()

	var up_s: = (g.basis.inverse() * Vector3.UP).normalized()
	var fwd_w: = g.basis * Vector3(0, 1, 0)
	fwd_w.y = 0.0
	if fwd_w.length_squared() < 1e-06:
		return
	fwd_w = fwd_w.normalized()
	var left_w: = g.basis * Vector3(1, 0, 0)
	left_w.y = 0.0
	left_w = left_w.normalized() if left_w.length_squared() > 1e-06 else fwd_w.cross(Vector3.UP)
	var long_s: = Vector3(0, 1, 0)
	var lift_axis: = long_s.cross(up_s).normalized()
	crawl_left_w = left_w


	_crawl_neutral(skel, w)


	if crawl_roll > 0.002:
		_crawl_forget()

	var ph: = wrapf(crawl_phase, 0.0, 1.0)
	var s: = fmod(ph * 2.0, 1.0)
	var stroke: = 0 if ph < 0.5 else 1
	var pull: = 0.0
	if s > 0.35:
		pull = sin(PI * clampf((s - 0.35) / 0.65, 0.0, 1.0))
	var reach: = sin(PI * clampf(s / 0.35, 0.0, 1.0)) if s < 0.35 else 0.0
	var move: = w * (1.0 - rest)


	var side: = 1.0 if stroke == 0 else -1.0
	var twist: = CRAWL_TWIST * pull * side * move * (0.6 + 0.4 * eff)
	for i in _spine.size():
		_rotate_global(skel, _spine[i], up_s, twist / float(_spine.size()))
	_rotate_global(skel, _hips, up_s, - CRAWL_HIP_TWIST * pull * side * move)


	var knee_side: = - side
	var roll_axis: = Vector3(1, 0, 0).cross(up_s).normalized()
	var drawn: = pull
	if crawl_bad_leg >= 0 and _leg_for_side(knee_side) == crawl_bad_leg:
		drawn *= 0.25
	_rotate_global(skel, _hips, roll_axis.normalized(), CRAWL_HIP_ROLL * drawn * knee_side * move)

	var breath: = sin(_t * TAU * (0.33 + 0.25 * (1.0 - eff))) * CRAWL_REST_BREATH * rest * w
	_rotate_global(skel, _spine[0], lift_axis, CRAWL_LIFT * pull * move + breath)


	if absf(crawl_turn) > 0.02:
		var lead: = clampf(crawl_turn, - CRAWL_TURN_LEAD, CRAWL_TURN_LEAD) * w * (1.0 - rest)
		for i in _spine.size():
			_rotate_global(skel, _spine[i], up_s, lead * 0.55 / float(_spine.size()))
		_rotate_global(skel, _hips, up_s, - lead * 0.18)



	_clamp_to_ground(skel)
	g = skel.global_transform
	inv = g.affine_inverse()






	var gy: = ground_y + WRIST_MARGIN + 0.012\
	+ 0.012 * clampf(absf(crawl_turn) / 0.35, 0.0, 1.0)
	var jump: = false
	for i in 2:


		var u: = wrapf(ph + (0.0 if i == LEFT else 0.5), 0.0, 1.0)
		var was: float = _cr_u[i]
		_cr_u[i] = u
		if was >= 0.0 and absf(wrapf(u - was, -0.5, 0.5)) > 0.3:
			jump = true
		var out: = left_w if i == LEFT else - left_w
		var sh_w: = g * skel.get_bone_global_pose(_arm_up[i]).origin


		var reach_w: = fwd_w
		if absf(crawl_turn) > 0.02:
			reach_w = fwd_w.rotated(Vector3.UP, 
				clampf(crawl_turn, - CRAWL_TURN_REACH, CRAWL_TURN_REACH))
		var plant: = sh_w + reach_w * CRAWL_ARM_REACH * lerpf(0.8, 1.0, eff) + out * CRAWL_ARM_OUT
		plant.y = gy
		var ride_w: = sh_w + fwd_w * CRAWL_ARM_RIDE.x + out * CRAWL_ARM_RIDE.y
		ride_w.y = gy
		var target_w: = ride_w
		if u < CRAWL_REACH_END:

			if was < 0.0 or was >= CRAWL_REACH_END or _cr_from_s[i] == Vector3.INF:
				_cr_from_s[i] = _cr_hand_s[i] if _cr_hand_s[i] != Vector3.INF else inv * ride_w
			var k: = smoothstep(0.0, 1.0, u / CRAWL_REACH_END)
			target_w = (g * _cr_from_s[i]).lerp(plant, k)
			target_w.y = gy + CRAWL_ARM_LIFT * sin(PI * k)
			_cr_hand_w[i] = Vector3.INF
		elif u < 0.5:

			if _cr_hand_w[i] == Vector3.INF:
				_cr_hand_w[i] = plant
			target_w = _cr_hand_w[i]
			_cr_hand_s[i] = inv * target_w
		else:

			if _cr_hand_s[i] == Vector3.INF:
				_cr_hand_s[i] = inv * ride_w
			_cr_hand_w[i] = Vector3.INF


			var settle: = smoothstep(0.5, 0.7, u)
			_cr_hand_s[i] = _cr_hand_s[i].lerp(inv * ride_w, settle * 0.25)
			target_w = g * _cr_hand_s[i]

		if rest > 0.002:
			var pillow: = sh_w + fwd_w * 0.3 + out * 0.02
			pillow.y = gy
			target_w = target_w.lerp(pillow, rest)


		var pole: = (inv.basis * out).normalized() * 0.9 + up_s * 0.12
		_solve_arm_to(skel, i, inv * target_w, pole, w)






		_crawl_hand_flat(skel, i, (inv.basis * reach_w).normalized() * 0.96 - up_s * 0.12, 
			- (inv.basis * out).normalized(), w)


	var ay: = ground_y + ANKLE_MARGIN
	for j in mini(_legs.size(), 2):
		var leg: Dictionary = _legs[j]
		var lside: float = leg.side


		var arm_i: = LEFT if lside < 0.0 else RIGHT
		var v: = wrapf(ph + (0.0 if arm_i == LEFT else 0.5), 0.0, 1.0)
		var out: = left_w * lside
		var sock: = g * skel.get_bone_global_pose(leg.hip).origin
		var straight: = sock - fwd_w * CRAWL_LEG_BACK + out * CRAWL_LEG_OUT
		straight.y = ay
		var drawn_up: = sock - fwd_w * CRAWL_KNEE_UP * lerpf(1.15, 1.0, eff) + out * CRAWL_KNEE_OUT
		drawn_up.y = ay
		var bad: = crawl_bad_leg >= 0 and j == crawl_bad_leg
		var target: = straight


		var pole_s: = ((inv.basis * out).normalized() * 0.8 + up_s * 0.2).normalized()
		if not bad:
			if v >= CRAWL_REACH_END and v < 0.5:

				if _cr_foot_w[j] == Vector3.INF:
					_cr_foot_w[j] = drawn_up
				target = _cr_foot_w[j]
				_cr_foot_s[j] = inv * target
			else:


				_cr_foot_w[j] = Vector3.INF
				var from_w: Vector3 = straight
				if _cr_foot_s[j] != Vector3.INF:
					from_w = g * (_cr_foot_s[j] as Vector3)
				var span: = wrapf(v - 0.5, 0.0, 1.0) / (0.5 + CRAWL_REACH_END)
				target = from_w.lerp(drawn_up, smoothstep(0.0, 1.0, clampf(span, 0.0, 1.0)))
				target.y = ay


			pole_s = ((inv.basis * out).normalized() * 0.85
				+ long_s * 0.3 + up_s * 0.2).normalized()

		if rest > 0.002:
			target = target.lerp(straight, rest)
		var cur: = g * skel.get_bone_global_pose(leg.ankle).origin
		_solve_leg(skel, leg, inv * cur.lerp(target, w), pole_s)



		var toe_dir: = - long_s * 0.95 - up_s * 0.15
		if not bad and not (rest > 0.5):
			toe_dir = ( - long_s * 0.55 + (inv.basis * out).normalized() * 0.6 - up_s * 0.25)
		_crawl_foot_flat(skel, j, toe_dir, w)

	if jump:


		for k in 2:
			_cr_hand_w[k] = Vector3.INF
			_cr_foot_w[k] = Vector3.INF


	if _neck >= 0 and _head >= 0:
		var nod: = CRAWL_NOD * (reach - 0.5 * pull)
		var look: = (CRAWL_LOOK * (0.7 + 0.3 * eff) - nod) * (1.0 - rest)


		if rest > 0.002 and not _cr_was_resting:
			_cr_rests += 1
		_cr_was_resting = rest > 0.5
		var turn_side: = 1.0 if _cr_rests % 2 == 0 else -1.0
		var glance: = clampf(sin(_t * 0.9 + float(_cr_rests)) * 2.2 - 1.3, 0.0, 1.0)
		var turn: = (CRAWL_REST_TURN + deg_to_rad(40.0) * glance) * turn_side * rest
		look -= deg_to_rad(10.0) * rest * (1.0 - glance)
		_rotate_global(skel, _neck, lift_axis, look * 0.45 * w)
		_rotate_global(skel, _head, lift_axis, look * 0.55 * w)
		_rotate_global(skel, _neck, long_s, turn * 0.4 * w)
		_rotate_global(skel, _head, long_s, turn * 0.6 * w)








var _fingers: = [[], []]

func _crawl_hand_flat(skel: Skeleton3D, i: int, dir: Vector3, inward: Vector3, w: float) -> void :
	if _hand[i] < 0 or w <= 0.002:
		return
	if (_fingers[i] as Array).is_empty():
		var found: = {"middle": -1, "index": -1, "pinky": -1}
		for c in skel.get_bone_children(_hand[i]):
			var n: = skel.get_bone_name(c).to_lower()
			for key in found:
				if n.contains(key) or (key == "pinky" and n.contains("little")):
					found[key] = c
		_fingers[i] = [found.middle, found.index, found.pinky] if found.middle >= 0 else [-1]
	var fb: Array = _fingers[i]
	if int(fb[0]) < 0:
		return
	var wrist: = skel.get_bone_global_pose(_hand[i]).origin
	var now: = skel.get_bone_global_pose(int(fb[0])).origin
	var span: = now.distance_to(wrist)
	if span < 0.0001:
		return
	var aim: = dir.normalized()
	_aim_segment(skel, _hand[i], wrist, now, now.lerp(wrist + aim * span, clampf(w, 0.0, 1.0)))
	if fb.size() < 3 or int(fb[1]) < 0 or int(fb[2]) < 0:
		return


	var across: = skel.get_bone_global_pose(int(fb[1])).origin\
	- skel.get_bone_global_pose(int(fb[2])).origin
	across -= aim * across.dot(aim)
	var want: = inward - aim * inward.dot(aim)
	if across.length_squared() < 1e-08 or want.length_squared() < 1e-08:
		return
	var ang: = across.normalized().signed_angle_to(want.normalized(), aim)
	_rotate_global(skel, _hand[i], aim, ang * clampf(w, 0.0, 1.0))





var _toes: = [-2, -2]

func _crawl_foot_flat(skel: Skeleton3D, j: int, dir: Vector3, w: float) -> void :
	if j < 0 or j >= _legs.size() or w <= 0.002:
		return
	var ankle: int = _legs[j].ankle
	if int(_toes[j]) == -2:
		_toes[j] = -1
		var kids: = skel.get_bone_children(ankle)
		if kids.size() > 0:
			_toes[j] = kids[0]
	var toe: int = _toes[j]
	if toe < 0:
		return
	var a: = skel.get_bone_global_pose(ankle).origin
	var now: = skel.get_bone_global_pose(toe).origin
	var span: = now.distance_to(a)
	if span < 0.0001:
		return
	_aim_segment(skel, ankle, a, now, now.lerp(a + dir.normalized() * span, clampf(w, 0.0, 1.0)))



func _leg_for_side(side: float) -> int:
	for j in mini(_legs.size(), 2):
		if signf(float(_legs[j].side)) == signf(side):
			return j
	return -1






func _crawl_neutral(skel: Skeleton3D, w: float) -> void :
	if w <= 0.002:
		return
	var bones: Array[int] = [_hips]
	bones.append_array(_spine)
	for b in [_neck, _head]:
		bones.append(b)
	for i in 2:
		for b in [_arm_up[i], _arm_lo[i], _hand[i]]:
			bones.append(b)
	for leg in _legs:
		for key in ["hip", "knee", "ankle"]:
			bones.append(int(leg[key]))
	for b in _crawl_extra_bones(skel):
		bones.append(b)
	for b in bones:
		if b < 0:
			continue
		var r: = skel.get_bone_rest(b).basis.get_rotation_quaternion()
		var q: = skel.get_bone_pose_rotation(b)
		skel.set_bone_pose_rotation(b, q.slerp(r, w))


var _cr_extra: Array[int] = []
var _cr_extra_found: = false




func _crawl_extra_bones(skel: Skeleton3D) -> Array[int]:
	if not _cr_extra_found:
		_cr_extra_found = true
		for n in ["LeftShoulder", "RightShoulder", "LeftToes", "RightToes"]:
			var b: = skel.find_bone(n)
			if b >= 0:
				_cr_extra.append(b)
		for i in 2:
			if _hand[i] < 0:
				continue
			var stack: Array[int] = []
			stack.append_array(Array(skel.get_bone_children(_hand[i])))
			while not stack.is_empty():
				var c: int = stack.pop_back()


				if skel.get_bone_name(c).to_lower().contains("thumb"):
					continue
				_cr_extra.append(c)
				stack.append_array(Array(skel.get_bone_children(c)))
	return _cr_extra






func _apply_crawl_roll(skel: Skeleton3D, w: float) -> void :
	if w <= 0.002 or _arm_up.size() < 2 or _legs.size() < 2:
		return
	var g: = skel.global_transform
	var inv: = g.affine_inverse()
	var up_s: = (g.basis.inverse() * Vector3.UP).normalized()

	var sh_l: = skel.get_bone_global_pose(_arm_up[LEFT]).origin
	var chest: = skel.get_bone_global_pose(_spine[-1]).origin
	var across: = chest.lerp(sh_l, 0.8) + up_s * 0.1
	_solve_arm_to(skel, RIGHT, across, up_s * 0.6 + Vector3(0, -1, 0) * 0.4, w * 0.85)

	var j: = _leg_for_side(-1.0)
	if j >= 0:
		var leg: Dictionary = _legs[j]
		var ank: = skel.get_bone_global_pose(leg.ankle).origin
		var sock: = skel.get_bone_global_pose(leg.hip).origin
		var over: = sock + Vector3(0.22, -0.55, 0.0) + up_s * 0.12
		_solve_leg(skel, leg, ank.lerp(over, w * 0.8), up_s * 0.7 + Vector3(0, 0.3, 0))




func _place_arm(skel: Skeleton3D, i: int, elbow_t: Vector3, wrist_t: Vector3, w: float) -> void :
	if _arm_up[i] < 0 or _arm_lo[i] < 0 or _hand[i] < 0:
		return
	var shoulder: = skel.get_bone_global_pose(_arm_up[i]).origin
	var cur_elbow: = skel.get_bone_global_pose(_arm_lo[i]).origin
	_aim_segment(skel, _arm_up[i], shoulder, cur_elbow, cur_elbow.lerp(elbow_t, w))
	var elbow: = skel.get_bone_global_pose(_arm_lo[i]).origin
	var cur_wrist: = skel.get_bone_global_pose(_hand[i]).origin
	_aim_segment(skel, _arm_lo[i], elbow, cur_wrist, cur_wrist.lerp(wrist_t, w))











func _clamp_to_ground(skel: Skeleton3D, w: = -1.0) -> void :
	if _hips < 0:
		return
	var shift: = (ground_y + GROUND_MARGIN - _lowest(skel)) * (downed if w < 0.0 else w)
	if absf(shift) < 0.001:
		return



	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin += skel.global_transform.basis.inverse() * Vector3(0, shift, 0)
	skel.set_bone_global_pose(_hips, hp)






func _ground_legs(skel: Skeleton3D, w: float) -> void :



	if w <= 0.002:
		return
	var g: = skel.global_transform
	var inv: = g.affine_inverse()
	for leg in _legs:
		var ankle: Vector3 = g * skel.get_bone_global_pose(leg.ankle).origin
		var down: = ankle
		down.y = ground_y + ANKLE_MARGIN


		var pole: = FWD
		if crawl > 0.002:
			var hip: = skel.get_bone_global_pose(leg.hip).origin
			var knee: = skel.get_bone_global_pose(leg.knee).origin
			var a: = skel.get_bone_global_pose(leg.ankle).origin
			var d: = (a - hip).normalized()
			var off: = (knee - hip) - d * (knee - hip).dot(d)
			if off.length_squared() > 1e-06:
				pole = off.normalized()
		_solve_leg(skel, leg, inv * ankle.lerp(down, w), pole)


















func _ground_arms(skel: Skeleton3D, w: float) -> void :
	if w <= 0.002:
		return
	var g: = skel.global_transform
	var inv: = g.affine_inverse()
	for i in 2:
		if _arm_up[i] < 0 or _arm_lo[i] < 0 or _hand[i] < 0:
			continue
		var elbow: Vector3 = g * skel.get_bone_global_pose(_arm_lo[i]).origin
		var wrist: Vector3 = g * skel.get_bone_global_pose(_hand[i]).origin
		var e: = elbow
		e.y = ground_y + ELBOW_MARGIN
		var wr: = wrist
		wr.y = ground_y + WRIST_MARGIN
		_place_arm(skel, i, inv * elbow.lerp(e, w), inv * wrist.lerp(wr, w), 1.0)


func _lowest(skel: Skeleton3D) -> float:
	var g: = skel.global_transform
	var lo: = 1000000000.0
	for b in _probe:
		if b >= 0:
			lo = minf(lo, (g * skel.get_bone_global_pose(b).origin).y)
	return lo
















func _apply_defence(skel: Skeleton3D, w: float) -> void :
	if w < 0.002 or parapet.x == INF or _hips < 0:
		return
	var t: = defence_preview_time if defence_preview_time >= 0.0 else _now_msec() * 0.001
	t = fposmod(t * lerpf(0.85, 1.13, maxf(blind_style, 0.0)) + maxf(blind_style, 0.0) * 7.0, 8.0)
	var angles: Vector3 = (DEFENCE_OVER.value_track_interpolate(0, t) as Vector3).lerp(
		DEFENCE_ALONG.value_track_interpolate(0, t), defence_along)
	var hips: Vector3 = (DEFENCE_OVER.value_track_interpolate(1, t) as Vector3).lerp(
		DEFENCE_ALONG.value_track_interpolate(1, t), defence_along)
	var head: Vector3 = (DEFENCE_OVER.value_track_interpolate(2, t) as Vector3).lerp(
		DEFENCE_ALONG.value_track_interpolate(2, t), defence_along)
	var out: = _lip_bearing(skel)
	var side: = - signf(out.x) if absf(out.x) > 0.15 else 1.0
	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin += (out * hips.z + Vector3(hips.x * 0.65, hips.y - 0.035, 0)) * w
	skel.set_bone_global_pose(_hips, hp)
	for i in _legs.size():
		_solve_leg(skel, _legs[i], feet[i].origin)
		var foot: = skel.get_bone_global_pose(_legs[i].ankle)
		foot.basis = feet[i].basis
		skel.set_bone_global_pose(_legs[i].ankle, foot)
	for i in _spine.size():
		var share: = 0.42 if i == 0 else (0.34 if i == 1 else 0.24)
		_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, angles.x * w * share)
		_rotate_global(skel, _spine[i], FWD, angles.z * side * w * share)
		_rotate_global(skel, _spine[i], Vector3.UP, angles.y * w * share)
	_rotate_global(skel, _head, PITCH_FWD_AXIS, head.x * w)
	_rotate_global(skel, _head, FWD, head.z * side * w)


func _apply_brace(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty() or parapet.x == INF:
		return
	var out: = _lip_bearing(skel)



	var targets: Array[Vector3] = []
	var bases: Array[Basis] = []
	for leg in _legs:
		var g: = skel.get_bone_global_pose(leg.ankle)




		var lead: float = 1.0 if leg.side > 0.0 else - BRACE_STRIDE_REAR
		targets.append(g.origin + out * (BRACE_STRIDE * lead * w))
		bases.append(g.basis)


	if _hips >= 0:
		var hp: = skel.get_bone_global_pose(_hips)
		hp.origin += out * (BRACE_HIP_IN * w)
		hp.origin.y -= BRACE_SINK * w
		skel.set_bone_global_pose(_hips, hp)


	for i in _legs.size():
		_solve_leg(skel, _legs[i], targets[i])
		var fp: = skel.get_bone_global_pose(_legs[i].ankle)
		fp.basis = bases[i]
		skel.set_bone_global_pose(_legs[i].ankle, fp)



	for k in _spine.size():
		var share: float = SPINE_SHARE[k] if k < SPINE_SHARE.size() else 0.3
		_rotate_global(skel, _spine[k], PITCH_FWD_AXIS, BRACE_FOLD * w * share)
	_rotate_global(skel, _neck, PITCH_FWD_AXIS, 
		- BRACE_FOLD * w * BRACE_HEAD_LEVEL * 0.45)
	_rotate_global(skel, _head, PITCH_FWD_AXIS, 
		- BRACE_FOLD * w * BRACE_HEAD_LEVEL * 0.55)





func _apply_blind_hunch(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	if BlindFireAnim.enabled:


		for i in _spine.size():
			var share: = 0.42 if i == 0 else (0.34 if i == 1 else 0.24)
			_rotate_global(skel, _spine[i], PITCH_FWD_AXIS, _blind_torso.x * share * w)
			_rotate_global(skel, _spine[i], Vector3.UP, _blind_torso.y * share * w)
			_rotate_global(skel, _spine[i], FWD, _blind_torso.z * share * w)
		_rotate_global(skel, _head, PITCH_FWD_AXIS, _blind_head.x * w)
		_rotate_global(skel, _head, Vector3.UP, _blind_head.y * w)
	_rotate_global(skel, _spine[_spine.size() - 1], PITCH_FWD_AXIS, BLIND_HUNCH * w)
	if _spine.size() >= 2:
		_rotate_global(skel, _spine[0], PITCH_FWD_AXIS, BLIND_HUNCH * 0.45 * w)
	if BlindFireAnim.enabled and blind_hold_on:
		_apply_blind_reach(skel, w)





func _apply_blind_reach(skel: Skeleton3D, w: float) -> void :


	var blade: = - BLIND_BLADE - SIDE_BLADE * side_blind() * signf(lean if absf(lean) > 0.01 else 1.0)
	for i in _spine.size():
		_rotate_global(skel, _spine[i], Vector3.UP, blade * w / float(_spine.size()))

	_rotate_global(skel, _neck, Vector3.UP, BLIND_BLADE * 0.6 * w)
	if _blind_clav.is_empty():
		_blind_clav = [skel.find_bone("LeftShoulder"), skel.find_bone("RightShoulder")]
	for i in 2:
		var sgn: = 1.0 if i == LEFT else -1.0
		_rotate_global(skel, _blind_clav[i], FWD, BLIND_SHRUG * sgn * w)
		_rotate_global(skel, _blind_clav[i], Vector3.UP, - BLIND_PROTRACT * sgn * w)



func _apply_blind_base(skel: Skeleton3D, w: float) -> void :
	if _hips < 0 or _legs.size() < 2:
		return
	var low: = smoothstep(0.12, 0.55, crouch) * (1.0 - seated)


	for i in 2:
		_blind_foot_basis[i] = skel.get_bone_global_pose(_legs[i].ankle).basis
	var hp: = skel.get_bone_global_pose(_hips)
	var rest: = skel.get_bone_global_rest(_hips)
	var want_hips: = rest.origin
	want_hips.y = lerpf(rest.origin.y - 0.07, 0.6 / Soldier.MODEL_SCALE, low)
	hp.origin = hp.origin.lerp(want_hips + _blind_hips, w * (1.0 - seated))

	var pelvis: = Basis(Vector3.UP, _blind_torso.y * 0.24)\
	* Basis(FWD, _blind_torso.z * 0.35)\
	* Basis(PITCH_FWD_AXIS, _blind_torso.x * (0.28 if BlindFireAnim.body_recoil else 0.0)) * rest.basis
	hp.basis = hp.basis.slerp(pelvis, w * 0.85 * (1.0 - seated))
	skel.set_bone_global_pose(_hips, hp)


	if _ledge_w > 0.002 and _arm_up[LEFT] >= 0 and _arm_len > 0.0:
		var lip: Vector3 = skel.global_transform.affine_inverse() * parapet
		var out: = _lip_bearing(skel)
		var rest_at: = lip + (Vector3.UP * LEDGE_REST + out * LEDGE_OVER) / Soldier.MODEL_SCALE
		var sh: = skel.get_bone_global_pose(_arm_up[LEFT]).origin
		var short: = (rest_at - sh).length() - _arm_len * REACH_FRAC
		var want: = clampf(short * LEDGE_HIP_GAIN, 0.0, LEDGE_HIP_MAX / Soldier.MODEL_SCALE)


		var dt: = clampf(_t - _ledge_in_t, 0.0, 0.1)
		_ledge_in_t = _t
		_ledge_in += (want - _ledge_in) * (1.0 - exp( - LEDGE_HIP_EASE * dt))
		if _ledge_in > 0.0005:
			hp.origin += out * _ledge_in * w * _ledge_w
			skel.set_bone_global_pose(_hips, hp)
	for i in _legs.size():
		var leg: Dictionary = _legs[i]
		var foot: = skel.get_bone_global_rest(leg.ankle)
		var cur: = skel.get_bone_global_pose(leg.ankle)
		var target: = foot.origin
		target.x *= 1.32
		target.z += -0.1 if i == 0 else 0.16
		var low_z: = -0.39 if i == 0 else 0.34
		target.z = lerpf(target.z, low_z / Soldier.MODEL_SCALE, low)
		var rock: = Basis.IDENTITY
		var knee_forward: = FWD
		if BlindFireAnim.body_recoil:
			var angle: = _blind_legs.x if i == 0 else _blind_legs.y
			angle *= lerpf(1.0, 0.4 if i == 0 else 0.7, low)
			rock = Basis(PITCH_FWD_AXIS, angle)
			target += BLIND_TOE_CONTACT - rock * BLIND_TOE_CONTACT
			knee_forward = FWD.rotated(Vector3.UP, _blind_legs.z * leg.side)
		_solve_leg(skel, leg, cur.origin.lerp(target, w * (1.0 - seated)), knee_forward)
		var fp: = skel.get_bone_global_pose(leg.ankle)
		fp.basis = fp.basis.slerp(rock * _blind_foot_basis[i] if BlindFireAnim.body_recoil else foot.basis, w * (1.0 - seated))
		skel.set_bone_global_pose(leg.ankle, fp)




func _blind_grips(skel: Skeleton3D, basis: Basis, w: float) -> void :
	for i in 2:
		var hp: = skel.get_bone_global_pose(_hand[i])
		var roll: = deg_to_rad(12.0 if i == LEFT else -40.0)
		var target: = basis * Basis(FWD, roll) * skel.get_bone_global_rest(_hand[i]).basis
		hp.basis = hp.basis.slerp(target, w)
		skel.set_bone_global_pose(_hand[i], hp)
	if _blind_fingers.is_empty():
		for side in ["Left", "Right"]:
			for finger in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
				for joint in range(1, 4):
					var b: = skel.find_bone("mixamorig_" + side + "Hand" + finger + str(joint))
					if b < 0:
						continue
					var axis: = skel.get_bone_global_rest(b).basis.inverse() * FWD
					var sign_axis: = 1.0 if side == "Left" else -1.0
					var angle: = 58.0 if joint == 1 else 78.0
					if finger == "Thumb":
						angle = 30.0
					elif finger == "Index" and side == "Right":
						angle = 28.0 if joint == 1 else 48.0
					_blind_fingers.append([b, Quaternion(axis.normalized(), deg_to_rad(angle) * sign_axis)])
	for entry in _blind_fingers:
		var b: int = entry[0]
		var rest: = skel.get_bone_rest(b).basis.get_rotation_quaternion()
		skel.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b).slerp(rest * entry[1], w))


func blind_grip(hand: int) -> Vector3:



	if hand == LEFT:
		var back: = BLIND_GRIP_BACK * blind if blind_hold_on and BlindFireAnim.enabled else 0.0
		return grip_l + Vector3(-0.055, -0.035, - back)
	return grip_r + Vector3(0.015, -0.065, 0.08)




func _blind_weapon(skel: Skeleton3D, aimed: Basis) -> Transform3D:
	var facing: = Vector3(aimed.z.x, 0, aimed.z.z).normalized()
	if facing.length_squared() < 0.01:
		facing = FWD


	var side_w: = side_blind()
	var ang: = _blind_angles
	if side_w > 0.0:
		ang = ang.lerp(Vector3(ang.x * SIDE_TILT, ang.y * SIDE_SWEEP, ang.z * SIDE_TILT), side_w)
	var basis: = Basis(Vector3.UP, ang.y) * Basis.looking_at( - facing, Vector3.UP) * Basis(Vector3.RIGHT, ang.x) * Basis(FWD, ang.z)
	var r: = skel.get_bone_global_pose(_arm_up[RIGHT]).origin
	var l: = skel.get_bone_global_pose(_arm_up[LEFT]).origin
	var mid: = (r + l) * 0.5
	var right: = blind_grip(RIGHT)
	var left: = blind_grip(LEFT)
	var grip_mid: = (right + left) * 0.5
	var hold: = mid + Vector3(0, _arm_len * 0.82, 0.13) + basis * _blind_offset
	if blind_hold_on:
		var heading: = Basis(Vector3.UP, _blind_angles.y) * facing
		hold = mid + (Vector3.UP * BLIND_HOLD_UP + heading * BLIND_HOLD_FWD) / Soldier.MODEL_SCALE\
		+ basis * _blind_offset
	if side_w > 0.0:




		var heading_s: = Basis(Vector3.UP, ang.y) * facing
		var out_s: = facing.cross(Vector3.UP).normalized() * signf(lean)
		var sh: = r if out_s.dot(r - l) >= 0.0 else l
		var side_hold: = sh + (out_s * SIDE_HOLD_OUT + Vector3.UP * SIDE_HOLD_UP
			+ heading_s * SIDE_HOLD_FWD) / Soldier.MODEL_SCALE + basis * (_blind_offset * SIDE_TAKE)
		hold = hold.lerp(side_hold, side_w)

		if side_toe_on:
			var mark: Vector3 = skel.global_transform.affine_inverse() * aim_target
			var tom: = mark - hold
			var flat_len: = Vector2(tom.x, tom.z).length()
			if flat_len > SIDE_TOE_NEAR / Soldier.MODEL_SCALE:
				var turn: = clampf(facing.signed_angle_to(Vector3(tom.x, 0.0, tom.z) / flat_len, Vector3.UP), 
					- SIDE_TOE_MAX, SIDE_TOE_MAX)
				var pitch: = clampf(atan2(tom.y, flat_len), - SIDE_PITCH_MAX, SIDE_PITCH_MAX)
				var toed: = Basis(Vector3.UP, ang.y) * Basis.looking_at( - facing.rotated(Vector3.UP, turn), Vector3.UP)\
				* Basis(Vector3.RIGHT, ang.x - pitch) * Basis(FWD, ang.z)
				basis = basis.slerp(toed, side_w)
	if parapet.x < INF:
		var lip: Vector3 = skel.global_transform.affine_inverse() * parapet
		hold.y = maxf(hold.y, lip.y + BLIND_CLEAR)
	var origin: = hold - basis * grip_mid

	for pass_i in 3:
		origin += _within_reach(skel, origin + basis * left, LEFT) - (origin + basis * left)
		origin += _within_reach(skel, origin + basis * right, RIGHT) - (origin + basis * right)
	var xf: = Transform3D(basis, origin)
	if _ledge_w > 0.002:
		xf = xf.interpolate_with(_ledge_weapon(skel, facing), _ledge_w)
	return xf







func _ledge_weapon(skel: Skeleton3D, facing: Vector3) -> Transform3D:
	var lip: Vector3 = skel.global_transform.affine_inverse() * parapet
	var out: = _lip_bearing(skel)
	var turn: = clampf(out.signed_angle_to(facing, Vector3.UP), - LEDGE_TURN_MAX, LEDGE_TURN_MAX)
	var w: = ledge_wander(_blind_now)
	var heading: = out.rotated(Vector3.UP, turn + w.x + _ledge_kick_ang.y)
	var basis: = Basis.looking_at( - heading, Vector3.UP)\
	* Basis(Vector3.RIGHT, _ledge_kick_ang.x - LEDGE_PITCH - w.y)\
	* Basis(FWD, w.z + _ledge_kick_ang.z)
	var left: = blind_grip(LEFT)
	var right: = blind_grip(RIGHT)
	var rest: = lip + (Vector3.UP * LEDGE_REST + out * LEDGE_OVER) / Soldier.MODEL_SCALE
	var origin: = rest - basis * left + basis * _ledge_kick_off
	for pass_i in 3:
		origin += _within_reach(skel, origin + basis * left, LEFT) - (origin + basis * left)
		origin += _within_reach(skel, origin + basis * right, RIGHT) - (origin + basis * right)
	return Transform3D(basis, origin)








func _lip_bearing(skel: Skeleton3D) -> Vector3:
	var lip: Vector3 = skel.global_transform.affine_inverse() * parapet
	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).origin
	var out: = Vector3(lip.x - chest.x, 0.0, lip.z - chest.z)
	if out.length_squared() < 0.0004:
		return FWD
	return out.normalized()











func _over_the_lip(skel: Skeleton3D, origin: Vector3, basis: Basis, drawn: = true) -> Vector3:
	var w: = maxf(maxf(brace, blind), mount)
	var exact_mount: bool = bipod_weapon and mount > 0.002\
	and mount_support.x < INF
	if w <= 0.002 or _spine.is_empty()\
	or (parapet.x == INF and not exact_mount):
		return origin
	var lip: = Vector3.ZERO
	var out: = FWD
	if parapet.x < INF:
		lip = skel.global_transform.affine_inverse() * parapet
		out = _lip_bearing(skel)
	var hold: Vector3
	if blind > 0.002:



		hold = lip + Vector3.UP * BLIND_CLEAR + out * BLIND_OVER
	elif bipod_weapon and mount > 0.002:




		if exact_mount:
			hold = skel.global_transform.affine_inverse() * mount_support\
			+ Vector3.UP * MOUNT_FOOT_CLEAR
		else:
			var foot_up: = maxf(mount_height - mount_leg_drop, 0.0)
			hold = lip + Vector3.UP * (foot_up + MOUNT_FOOT_CLEAR)\
			+ out * mount_foot_over
		var foot_on_weapon: = Vector3(0.0, - mount_leg_drop, mount_foot_z)
		var planted: = hold - basis * foot_on_weapon


		if GunFit.on:
			return GunFit.up_and_over(origin, planted, mount, mount)
		return origin.lerp(planted, mount)
	else:




		var rest_up: = BRACE_REST
		if TrenchRuns.polish_on and defence > 0.002 and mass_crown.x < INF:
			var crown: = skel.global_transform.affine_inverse() * mass_crown
			rest_up = lerpf(rest_up, maxf(rest_up, crown.y - lip.y + 0.07), defence * (1.0 - defence_along))
		hold = lip + Vector3.UP * rest_up




		if stock_on:
			var chest_b: int = _spine[_spine.size() - 1]
			var chest_p: = skel.get_bone_global_pose(chest_b)
			var across: = Vector3.UP.cross(out)
			if across.length_squared() > 1e-06:
				across = across.normalized()
				hold += across * (_stock_pocket(skel, chest_b, chest_p) - chest_p.origin).dot(across)












	hold = _within_reach(skel, hold, LEFT)
	if GunFit.on and blind <= 0.002:



		return GunFit.up_and_over(origin, hold - basis * grip_l, w, w * (1.0 - stock_jam) if drawn else w)
	return origin.lerp(hold - basis * grip_l, w)





































func _clear_the_mass(skel: Skeleton3D, origin: Vector3, basis: Basis) -> Vector3:
	clearance_shift = 0.0
	var ramp: = mass_w > 0.002 and mass_lip.x < INF and mass_crown.x < INF
	if not ramp and mass_boxes.is_empty():
		return origin











	if bipod_weapon and mount > MOUNT_EXACT_AT and mount_support.x < INF:
		return origin

	var inv: = skel.global_transform.affine_inverse()
	var gt: = skel.global_transform


	var lip: = Vector3.ZERO
	var crown_u: = 0.0
	var rise: = 0.0
	var out: = FWD
	var edge: = Vector3.ZERO
	var lat: = Vector3.ZERO
	if ramp:
		lip = inv * mass_lip
		var crown: Vector3 = inv * mass_crown
		var o: = inv.basis * mass_out
		o.y = 0.0
		if o.length_squared() < 0.0004:
			ramp = false
		else:
			out = o.normalized()
			var to_crown: = crown - lip
			crown_u = - Vector3(to_crown.x, 0.0, to_crown.z).dot(out)
			rise = crown.y - lip.y
			if mass_edge.x < INF:
				edge = inv * mass_edge
				lat = Vector3(edge.x - lip.x, 0.0, edge.z - lip.z)
				lat -= out * lat.dot(out)
				lat = lat.normalized() if lat.length_squared() > 0.0025\
				else Vector3.ZERO




	var pivot: = origin + basis * grip_l
	var b: = basis
	var shift: = Vector3.ZERO
	var w: float = mass_w if ramp else 1.0
	if not mass_boxes.is_empty():
		w = 1.0



	var firing: bool = aim_blend > 0.002 or blind > 0.002 or brace > 0.002\
	or mount > 0.002
	var pitch_max: float = CLEAR_PITCH_MAX if firing else CLEAR_PITCH_MAX_CARRY
	if _fit_pass:

		w *= smoothstep(GunFit.SETTLED, 1.0, maxf(maxf(aim_blend, brace), maxf(blind, mount))) * (1.0 - stock_jam)
		if w <= 0.002:
			return origin
	if not firing and not mass_boxes.is_empty():
		var carried: Variant = _carry_clear(gt, origin, basis, pivot)
		if carried != null:
			return carried as Vector3

	for pass_i in 3:
		var need_pitch: = 0.0
		var need_lift: = 0.0
		var need_slide: = 0.0
		var need_pull: = 0.0
		for i in range(CLEAR_SAMPLES + 1):
			var along: Vector3 = grip_l.lerp(muzzle_local, 
				float(i) / float(CLEAR_SAMPLES))
			var p: Vector3 = origin + shift + b * along



			var top: = - INF
			var depth_in: = 0.0
			if ramp:
				var rel: = p - lip
				var u: = - Vector3(rel.x, 0.0, rel.z).dot(out)
				if u > 0.0 and u < mass_depth:
					var h: = lip.y + CLEAR_MARGIN
					h += rise * (clampf(u / crown_u, 0.0, 1.0)
						if crown_u > 0.01 else 1.0)
					if p.y < h:
						var free: = false
						if lat != Vector3.ZERO:
							var side: = (p - edge).dot(lat)
							if side >= CLEAR_MARGIN:
								free = true
							else:
								need_slide = maxf(need_slide, 
									CLEAR_MARGIN - side)
								if CLEAR_MARGIN - side <= CLEAR_SLIDE_MAX:
									free = true
						if not free and not (_fit_pass and h - p.y > GunFit.OVER):
							top = maxf(top, h)
							depth_in = maxf(depth_in, u + CLEAR_MARGIN)
			if not mass_boxes.is_empty():
				var wp: Vector3 = gt * p
				for box in mass_boxes:
					var a: AABB = box
					if not a.has_point(wp):
						continue


					var lift_w: float = a.position.y + a.size.y - wp.y

					if _fit_pass and lift_w > GunFit.OVER * gt.basis.get_scale().y:
						continue
					top = maxf(top, p.y + (lift_w / maxf(gt.basis.get_scale().y, 
						0.001)) + CLEAR_MARGIN)
					depth_in = maxf(depth_in, (float(i) / float(CLEAR_SAMPLES))
						* grip_l.distance_to(muzzle_local) + CLEAR_MARGIN)
			if top <= - INF + 1.0:
				continue
			need_lift = maxf(need_lift, top - p.y)
			need_pull = maxf(need_pull, depth_in)




			var arm: = (p - (pivot + shift)).length()
			if arm > 0.05:
				need_pitch = maxf(need_pitch, atan2(top - p.y, arm))
		match pass_i:
			0:








				if lat != Vector3.ZERO and need_slide > 0.0:
					shift += lat * minf(need_slide, CLEAR_SLIDE_MAX)
				elif need_pitch > 0.0005:
					var axis: = b.z.cross(Vector3.UP)
					if axis.length_squared() > 1e-06:
						b = (Basis(axis.normalized(), 
							minf(need_pitch, pitch_max)) * b).orthonormalized()
						shift = pivot + shift - (origin + b * grip_l)
			1:
				shift += Vector3.UP * minf(need_lift, CLEAR_LIFT_MAX)
			2:
				shift += - b.z * minf(need_pull, CLEAR_PULL_MAX)
		if pass_i == 0 and shift.length_squared() < 1e-08 and b == basis:
			return origin

		if _fit_pass:
			break









	var hold: = origin + shift + b * grip_l
	shift += _within_reach(skel, hold, LEFT, _held_at(skel, pivot)) - hold






	clearance_shift = pivot.distance_to(origin + shift + b * grip_l) * w
	_clear_basis = basis.slerp(b, w)
	return origin + shift * w








func _ease_clear(want: Transform3D, firing: = true) -> Transform3D:
	asked_x = want
	if not clear_ease_on:
		return want
	var d: = uncleared_x.affine_inverse() * want
	var dt: = _t - _clear_clock
	_clear_clock = _t
	if dt < 0.0 or dt > CLEAR_EASE_GAP:
		_clear_d = d
		return want
	var turn: = _clear_d.basis.get_rotation_quaternion().angle_to(
		d.basis.get_rotation_quaternion())
	var move: = (_clear_d * muzzle_local).distance_to(d * muzzle_local)

	var out: = (d * muzzle_local).distance_to(muzzle_local)\
	> (_clear_d * muzzle_local).distance_to(muzzle_local) + 0.005
	var ease: = CLEAR_EASE_CARRY
	var rate: = CLEAR_EASE_TURN_CARRY
	var speed: = CLEAR_EASE_MOVE_CARRY
	if firing:
		ease = CLEAR_EASE_OUT if out else CLEAR_EASE_BACK
		rate = CLEAR_EASE_TURN_OUT if out else CLEAR_EASE_TURN_BACK
		speed = CLEAR_EASE_MOVE_OUT if out else CLEAR_EASE_MOVE_BACK
		if GunFit.on:

			ease = GunFit.EASE
			rate = GunFit.EASE_TURN
			speed = GunFit.EASE_MOVE
	var f: = 1.0 - exp( - dt / ease)
	if turn > 0.0001:
		f = minf(f, rate * dt / turn)
	if move > 0.0001:
		f = minf(f, speed * dt / move)
	if turn * (1.0 - f) < CLEAR_EASE_DONE_TURN and move * (1.0 - f) < CLEAR_EASE_DONE_MOVE:
		f = 1.0
	_clear_d = _clear_d.interpolate_with(d, f)
	var x: = uncleared_x * _clear_d


	clearance_shift = (uncleared_x * grip_l).distance_to(x * grip_l)
	return x

































func _carry_clear(gt: Transform3D, origin: Vector3, basis: Basis, 
		pivot: Vector3) -> Variant:






	if _carry_cached and (clear_ease_on or not mass_boxes_fresh):
		var cb: = _carry_basis(basis, _carry_turn.x, _carry_turn.y)
		var co: = pivot - cb * grip_l - cb.z * _carry_turn.z
		var hits: = _carry_hits(gt, co, cb)






		var keep: = not mass_boxes_fresh and (hits == 0 or not _carry_was_clear)
		if clear_ease_on:






			var held: = _t - _carry_since < CARRY_HOLD
			keep = (hits == 0 and (held or _carry_turn == Vector3.ZERO
				or _carry_hits(gt, origin, basis, CARRY_BACK_MARGIN) > 0))\
				or ( not _carry_was_clear and (held or not mass_boxes_fresh))
		if keep:
			_clear_basis = cb
			clearance_shift = _carry_turn.z
			clearance_ok = hits == 0
			return co
	mass_boxes_fresh = false
	var was_turn: = _carry_turn if _carry_cached else Vector3.INF

	var best_b: = basis
	var best_back: = 0.0
	var best_yaw: = 0.0
	var best_pitch: = 0.0
	var best_in: = 99
	var found: = false
	var tried: = 0


	var grow: = CARRY_PICK_MARGIN * gt.basis.get_scale().y if clear_ease_on else 0.0
	var just: = Vector3.INF
	var just_b: = basis
	var just_o: = Vector3.ZERO
	for c in CARRY_TRIES:
		tried += 1
		if tried > CARRY_TRY_CAP and (found or just.x < INF):
			break
		var yaw: float = c[0]
		var pitch: float = c[1]
		var back: float = c[2]


		var b: = basis
		if absf(pitch) > 0.0005:
			var ax: = b.z.cross(Vector3.UP)
			if ax.length_squared() > 1e-06:
				b = (Basis(ax.normalized(), pitch) * b).orthonormalized()
		if absf(yaw) > 0.0005:
			b = (Basis(Vector3.UP, yaw) * b).orthonormalized()


		var o: = pivot - b * grip_l - b.z * back






		var from_w: Vector3 = gt * (o + b * grip_l)
		var to_w: Vector3 = gt * (o + b * muzzle_local)
		var inside: = 0
		var near: = 0
		for box in mass_boxes:
			var a: AABB = box
			if a.intersects_segment(from_w, to_w) or a.has_point(from_w):
				inside += 1
			elif grow > 0.0:
				var ag: = a.grow(grow)
				if ag.intersects_segment(from_w, to_w) or ag.has_point(from_w):
					near += 1
		if inside == 0 and near == 0:
			return _carry_take(Vector3(yaw, pitch, back), b, o, was_turn)
		if inside == 0 and just.x == INF:
			just = Vector3(yaw, pitch, back)
			just_b = b
			just_o = o
		if inside < best_in:
			best_in = inside
			best_b = b
			best_back = back
			best_yaw = yaw
			best_pitch = pitch
			found = true
	if just.x < INF:
		return _carry_take(just, just_b, just_o, was_turn)
	clearance_ok = false


	_carry_turn = Vector3(best_yaw, best_pitch, best_back)
	_carry_cached = found
	_carry_was_clear = false
	if _carry_turn != was_turn:
		_carry_since = _t
	if not found:
		return null



	_clear_basis = best_b
	clearance_shift = best_back
	return pivot - best_b * grip_l - best_b.z * best_back




func _carry_take(turn: Vector3, b: Basis, o: Vector3, was_turn: Vector3) -> Vector3:
	clearance_ok = true
	_clear_basis = b
	clearance_shift = turn.z
	_carry_turn = turn
	_carry_cached = true
	_carry_was_clear = true
	if turn != was_turn:
		_carry_since = _t
	return o



func _carry_basis(basis: Basis, yaw: float, pitch: float) -> Basis:
	var b: = basis
	if absf(pitch) > 0.0005:
		var ax: = b.z.cross(Vector3.UP)
		if ax.length_squared() > 1e-06:
			b = (Basis(ax.normalized(), pitch) * b).orthonormalized()
	if absf(yaw) > 0.0005:
		b = (Basis(Vector3.UP, yaw) * b).orthonormalized()
	return b










func _carry_hits(gt: Transform3D, o: Vector3, b: Basis, margin: = 0.0) -> int:
	var from_w: Vector3 = gt * (o + b * grip_l)
	var to_w: Vector3 = gt * (o + b * muzzle_local)
	var grow: = margin * gt.basis.get_scale().y
	var n: = 0
	for box in mass_boxes:
		var a: AABB = box
		if grow > 0.0:
			a = a.grow(grow)
		if a.intersects_segment(from_w, to_w) or a.has_point(from_w):
			n += 1
	return n




func _held_at(skel: Skeleton3D, hold: Vector3) -> float:
	if _arm_len <= 0.0 or _arm_up[LEFT] < 0:
		return REACH_FRAC
	return maxf(REACH_FRAC, hold.distance_to(
		skel.get_bone_global_pose(_arm_up[LEFT]).origin) / _arm_len)



func _within_reach(skel: Skeleton3D, hold: Vector3, side: int, 
		frac: = REACH_FRAC) -> Vector3:
	if _arm_len <= 0.0 or _arm_up[side] < 0:
		return hold
	var sh: = skel.get_bone_global_pose(_arm_up[side]).origin
	var d: = hold - sh
	var over: = d.length() - _arm_len * frac
	if over <= 0.0 or d.length_squared() < 1e-06:
		return hold
	return hold - d.normalized() * over




func _apply_aim(skel: Skeleton3D, w: float) -> void :
	if _spine.is_empty():
		return
	var chest: int = _spine[_spine.size() - 1]
	var origin: = skel.get_bone_global_pose(chest).origin
	var local_target: Vector3 = skel.global_transform.affine_inverse() * aim_target
	var d: = local_target - origin
	if d.length_squared() < 0.04:
		return
	d = d.normalized()


	w *= _aim_front(d)

	var pitch: = asin(clampf(d.y, -1.0, 1.0))
	var yaw: = atan2(d.x, d.z)
	pitch = clampf(pitch, - MAX_SPINE_PITCH, MAX_SPINE_PITCH) * w
	yaw = clampf(wrapf(yaw, - PI, PI), - MAX_SPINE_YAW, MAX_SPINE_YAW) * w






	if blind > 0.002:
		pitch *= 1.0 - blind





	var sw: = w * (1.0 - clampf(blind, 0.0, 1.0)) * (1.0 - stock_jam) if stock_on else 0.0
	var blade: = AIM_BLADE * sw
	for k in _spine.size():
		var share: float = SPINE_SHARE[k] if k < SPINE_SHARE.size() else 0.3
		_rotate_global(skel, _spine[k], PITCH_UP_AXIS, pitch * share)
		_rotate_global(skel, _spine[k], Vector3.UP, (yaw - blade) * share)
	if sw > 0.002:
		_rotate_global(skel, _neck, Vector3.UP, blade * 0.45)
		_rotate_global(skel, _head, Vector3.UP, blade * 0.55)
		_rotate_global(skel, _neck, PITCH_FWD_AXIS, CHEEK_PITCH * sw * 0.4)
		_rotate_global(skel, _head, PITCH_FWD_AXIS, CHEEK_PITCH * sw * 0.6)
		_rotate_global(skel, _head, FWD, CHEEK_ROLL * sw)





	if blind > 0.002:
		_rotate_global(skel, _neck, PITCH_UP_AXIS, - BLIND_HEAD_DUCK * blind * 0.45)
		_rotate_global(skel, _head, PITCH_UP_AXIS, - BLIND_HEAD_DUCK * blind * 0.55)
		_rotate_global(skel, _neck, Vector3.UP, BLIND_HEAD_TURN * blind * 0.4)
		_rotate_global(skel, _head, Vector3.UP, BLIND_HEAD_TURN * blind * 0.6)






static func _aim_front(d: Vector3) -> float:
	var f: = Vector2(d.x, d.z)
	if f.length_squared() < 1e-06:
		return 1.0
	return smoothstep(-0.15, 0.4, f.normalized().y)


func _rotate_global(skel: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void :
	if absf(angle) < 0.0004 or bone < 0:
		return
	var gp: = skel.get_bone_global_pose(bone)
	gp.basis = Basis(axis, angle) * gp.basis
	skel.set_bone_global_pose(bone, gp)







const STRETCHER_BACK_AT: = Vector3(0.0, 0.36, -0.34)

const STRETCHER_FRONT_ELBOW: = Vector3(0.3, -0.25, -0.55)
const STRETCHER_REAR_ELBOW: = Vector3(0.55, -0.35, -0.15)
const STRETCHER_SIDE_ELBOW: = Vector3(-0.65, -0.2, -0.25)
const STRETCHER_FOLD_ELBOW: = Vector3(0.55, 0.1, 0.25)




func _stretcher_hands() -> bool:
	return stretcher_role == Soldier.StretcherRole.FRONT\
	or stretcher_role == Soldier.StretcherRole.REAR\
	or stretcher_role == Soldier.StretcherRole.SIDE\
	or stretcher_role == Soldier.StretcherRole.FOLD










func _apply_stretcher_arms(skel: Skeleton3D, w: float) -> void :
	if not is_instance_valid(stretcher):
		return
	var inv: = skel.get_global_transform_interpolated().affine_inverse()
	var xf: Transform3D = stretcher.world_xf()
	match stretcher_role:
		Soldier.StretcherRole.FRONT, Soldier.StretcherRole.REAR:
			var end: = 1 if stretcher_role == Soldier.StretcherRole.FRONT else -1
			var up: = Vector3.UP * Stretcher.WRIST_ABOVE
			var a: Vector3 = inv * (stretcher.grip_world(xf, end, 1) + up)
			var b: Vector3 = inv * (stretcher.grip_world(xf, end, -1) + up)

			var left: = a if a.x > b.x else b
			var right: = b if a.x > b.x else a
			var hint: = STRETCHER_FRONT_ELBOW if end > 0 else STRETCHER_REAR_ELBOW
			_solve_arm_to(skel, LEFT, left, hint, w)
			_solve_arm_to(skel, RIGHT, right, 
				Vector3( - hint.x, hint.y, hint.z), w)
		Soldier.StretcherRole.SIDE:

			var grip: Vector3 = inv * (stretcher.side_grip_world(xf)
				+ Vector3.UP * Stretcher.WRIST_ABOVE)
			_solve_arm_to(skel, RIGHT, grip, STRETCHER_SIDE_ELBOW, w)
			_hang_arm(skel, LEFT, w)
		Soldier.StretcherRole.FOLD:

			for side in [1, -1]:
				var p: Vector3 = inv * stretcher.fold_grip_world(side)
				var i: = LEFT if p.x > 0.0 else RIGHT
				var hint: = STRETCHER_FOLD_ELBOW
				_solve_arm_to(skel, i, p, 
					Vector3(hint.x * (1.0 if i == LEFT else -1.0), hint.y, hint.z), w)





func _hang_arm(skel: Skeleton3D, i: int, w: float) -> void :
	if i < 0 or i >= _arm_up.size() or _arm_up[i] < 0:
		return
	var shoulder: = skel.get_bone_global_pose(_arm_up[i]).origin
	var side: = 1.0 if i == LEFT else -1.0
	var swing: = sin(gait_phase + (PI if i == LEFT else 0.0)) * 0.16\
	* clampf(gait * 3.0, 0.0, 1.0)
	var hand: = shoulder + Vector3(0.07 * side, - _arm_len * 0.92, 0.05 + swing)
	_solve_arm_to(skel, i, hand, Vector3(0.15 * side, 0.0, -1.0), w)






func _fit_stretcher_body(skel: Skeleton3D, w: float) -> void :
	match stretcher_role:
		Soldier.StretcherRole.FRONT:
			_bow_spine(skel, deg_to_rad(4.0) * w)
			_reach_stretcher(skel, 1, deg_to_rad(14.0), w)
		Soldier.StretcherRole.REAR:
			_bow_spine(skel, deg_to_rad(7.0) * w)
			_reach_stretcher(skel, -1, deg_to_rad(34.0), w)
		Soldier.StretcherRole.SIDE:
			for bone in _spine:
				_rotate_global(skel, bone, Vector3(0, 0, 1), 
					deg_to_rad(5.0) * w / float(_spine.size()))
			_bow_spine(skel, deg_to_rad(3.0) * w)
		Soldier.StretcherRole.FOLD:
			_bow_spine(skel, deg_to_rad(38.0) * w)









func _bed_arms(skel: Skeleton3D, w: float) -> void :
	for i in 2:
		if _arm_up[i] < 0 or _arm_lo[i] < 0:
			continue
		var sd: = 1.0 if i == 0 else -1.0
		_rotate_global(skel, _arm_up[i], Vector3(0, 0, 1), deg_to_rad(-40.0) * sd * w)
		_rotate_global(skel, _arm_lo[i], Vector3(1, 0, 0), deg_to_rad(-38.0) * w)
	if _legs.size() < 2 or _spine.is_empty() or w <= 0.002:
		return






	var chest: = skel.get_bone_global_pose(_spine[_spine.size() - 1]).origin
	var hips: = skel.get_bone_global_pose(_hips).origin
	var down: = hips - chest
	if down.length_squared() < 1e-05:
		return
	down = down.normalized()
	for leg in _legs:
		var hip: Vector3 = skel.get_bone_global_pose(leg.hip).origin
		var out: = hip - hips
		out -= down * out.dot(down)
		var ankle: Vector3 = skel.get_bone_global_pose(leg.ankle).origin
		var straight: Vector3 = hip + out * 0.35 + down * (float(leg.l1) + float(leg.l2)) * 0.97
		_solve_leg(skel, leg, ankle.lerp(straight, w), FWD)





func _place_back_stretcher(skel: Skeleton3D, kit: Transform3D) -> void :
	var u: = 1.0 / Soldier.MODEL_SCALE


	var stand: = Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0))
	var local: = Transform3D(kit.basis * stand, 
		kit.origin + kit.basis * (STRETCHER_BACK_AT * u))
	var world: = skel.get_global_transform_interpolated() * local
	world.basis = world.basis.orthonormalized()
	stretcher.global_transform = stretcher.back_blend(world)










func _apply_limp_motion(skel: Skeleton3D, w: float, delta: float) -> void :
	if _legs.size() < 2 or limp_leg < 0 or limp_leg > 1 or _hips < 0:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE
	var bad: Dictionary = _legs[limp_leg]
	var good: Dictionary = _legs[1 - limp_leg]


	var out_x: = 1.0 if float(bad.side) >= 0.0 else -1.0
	var fb: = skel.get_bone_global_pose(bad.ankle)
	var fg: = skel.get_bone_global_pose(good.ankle)
	var walk: = LimpMotion.gait_share(planar_speed)
	var still: = 1.0 - clampf(planar_speed / 0.5, 0.0, 1.0)
	var lower: = 1.0 - crouch * 0.8


	var d: = (fb.origin - fg.origin).dot(limp_travel)
	if _lm_ready and delta > 0.0:
		var rate: = (d - _lm_d) / delta * Soldier.MODEL_SCALE
		var s: = clampf( - rate / maxf(planar_speed * 1.6, 0.6), -1.0, 1.0) * walk
		limp_stance = lerpf(limp_stance, s, 1.0 - exp( - delta / LimpMotion.STANCE_TAU))
		var env: = LimpMotion.ENVELOPE * u * delta
		_lm_hi = maxf(d, _lm_hi - env)
		_lm_lo = minf(d, _lm_lo + env)
	else:
		_lm_hi = d
		_lm_lo = d
		limp_stance = 0.0
	_lm_d = d
	_lm_ready = true
	var span: = _lm_hi - _lm_lo
	var on_bad: = clampf(limp_stance, 0.0, 1.0)
	var on_good: = clampf( - limp_stance, 0.0, 1.0)


	var p: = clampf((_lm_hi - d) / span, 0.0, 1.0) if span > 0.04 * u else 0.5
	var dip: = sin(PI * pow(p, 0.7)) * on_bad * walk
	var lean: = sin(PI * p) * on_bad * walk - 0.25 * sin(PI * (1.0 - p)) * on_good * walk
	var swing: = sin(PI * (1.0 - p)) * on_good * walk



	var hp: = skel.get_bone_global_pose(_hips)
	hp.origin.y -= LimpMotion.DIP * u * dip * w * lower
	hp.origin.x -= out_x * LimpMotion.STAND_SHIFT * u * still * w * lower
	var tilt: = (LimpMotion.HIKE * swing - LimpMotion.STAND_TILT * still) * w * lower * out_x
	hp.basis = Basis(FWD, tilt) * hp.basis
	skel.set_bone_global_pose(_hips, hp)




	var t: = fb.origin
	var lift: = maxf(fb.origin.y - fg.origin.y, 0.0)
	t.y -= LimpMotion.STIFF * lift * swing * w
	t.x += out_x * LimpMotion.SWING_OUT * u * swing * w
	t.y += LimpMotion.STAND_HEEL * u * still * w * lower
	t += FWD * LimpMotion.STAND_FORE * u * still * w * lower
	t.y = maxf(t.y, minf(fb.origin.y, fg.origin.y))
	_solve_leg(skel, bad, t)
	var fp: = skel.get_bone_global_pose(bad.ankle)
	fp.basis = fb.basis
	skel.set_bone_global_pose(bad.ankle, fp)
	_solve_leg(skel, good, fg.origin)
	fp = skel.get_bone_global_pose(good.ankle)
	fp.basis = fg.basis
	skel.set_bone_global_pose(good.ankle, fp)



	var over: = LimpMotion.LEAN * lean * w * lower
	var roll: = - out_x * over - tilt
	if not _spine.is_empty():
		for bone in _spine:
			_rotate_global(skel, bone, FWD, roll / float(_spine.size()))
	_bow_spine(skel, LimpMotion.BOW * w * (0.5 + 0.5 * walk) * lower)
	if _head >= 0:
		_rotate_global(skel, _head, FWD, out_x * over * LimpMotion.HEAD_LEVEL)







func _reach_stretcher(skel: Skeleton3D, end: int, bow_max: float, w: float) -> void :
	if not is_instance_valid(stretcher):
		return
	var xf: Transform3D = stretcher.world_xf()
	var up: = Vector3.UP * Stretcher.WRIST_ABOVE
	var grips: = [stretcher.grip_world(xf, end, 1) + up, 
		stretcher.grip_world(xf, end, -1) + up]
	var need: = _stretcher_excess(skel, grips)
	if need.y >= -0.002:
		return
	var bow: = clampf( - need.y / 0.55, 0.0, 1.0) * bow_max
	_bow_spine(skel, bow * w)
	need = _stretcher_excess(skel, grips)
	var drop: = clampf(need.y, - HIP_DROP * 1.35, 0.0)
	if drop >= -0.002:
		return
	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	var hips: = skel.get_bone_global_pose(_hips)
	hips.origin.y += drop * w
	skel.set_bone_global_pose(_hips, hips)
	for i in _legs.size():
		_solve_leg(skel, _legs[i], feet[i].origin)
		var foot: = skel.get_bone_global_pose(_legs[i].ankle)
		foot.basis = feet[i].basis
		skel.set_bone_global_pose(_legs[i].ankle, foot)






const BARROW_ELBOW: = Vector3(0.55, -0.3, -0.35)





func _apply_barrow_arms(skel: Skeleton3D, w: float) -> void :
	if not is_instance_valid(barrow):
		return
	var inv: = skel.get_global_transform_interpolated().affine_inverse()
	var xf: Transform3D = barrow.world_xf()
	var up: = Vector3.UP * Barrow.WRIST_ABOVE
	var a: Vector3 = inv * (barrow.grip_world(xf, 1) + up)
	var b: Vector3 = inv * (barrow.grip_world(xf, -1) + up)

	var left: = a if a.x > b.x else b
	var right: = b if a.x > b.x else a
	_solve_arm_to(skel, LEFT, left, BARROW_ELBOW, w)
	_solve_arm_to(skel, RIGHT, right, Vector3( - BARROW_ELBOW.x, BARROW_ELBOW.y, BARROW_ELBOW.z), w)







const BARROW_BOW: = deg_to_rad(30.0)


func _fit_barrow_body(skel: Skeleton3D, w: float) -> void :
	if not is_instance_valid(barrow):
		return
	var xf: Transform3D = barrow.world_xf()
	var up: = Vector3.UP * Barrow.WRIST_ABOVE
	var grips: = [barrow.grip_world(xf, 1) + up, barrow.grip_world(xf, -1) + up]
	_bow_spine(skel, deg_to_rad(10.0) * w)
	var need: = _stretcher_excess(skel, grips)
	if need.y >= -0.002:
		return
	var bow: = clampf( - need.y / 0.45, 0.0, 1.0) * (BARROW_BOW - deg_to_rad(10.0))
	_bow_spine(skel, bow * w)
	need = _stretcher_excess(skel, grips)
	var drop: = clampf(need.y, - HIP_DROP * 1.2, 0.0)
	if drop >= -0.002:
		return
	var feet: Array[Transform3D] = []
	for leg in _legs:
		feet.append(skel.get_bone_global_pose(leg.ankle))
	var hips: = skel.get_bone_global_pose(_hips)
	hips.origin.y += drop * w
	skel.set_bone_global_pose(_hips, hips)
	for i in _legs.size():
		_solve_leg(skel, _legs[i], feet[i].origin)
		var foot: = skel.get_bone_global_pose(_legs[i].ankle)
		foot.basis = feet[i].basis
		skel.set_bone_global_pose(_legs[i].ankle, foot)




func _stretcher_excess(skel: Skeleton3D, grips: Array) -> Vector3:
	var inv: = skel.get_global_transform_interpolated().affine_inverse()
	var shift: = Vector3.ZERO
	for g in grips:
		var p: Vector3 = inv * g
		var best: = INF
		var best_v: = Vector3.ZERO
		for i in 2:
			var to: Vector3 = p - skel.get_bone_global_pose(_arm_up[i]).origin
			if to.length() < best:
				best = to.length()
				best_v = to
		var excess: = maxf(best - _arm_len * 0.95, 0.0)
		if excess > shift.length():
			shift = best_v.normalized() * excess
	return shift
