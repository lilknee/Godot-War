class_name Soldier
extends CharacterBody3D





signal died(who: Soldier)
signal went_down(who: Soldier)
signal fired(who: Soldier, from: Vector3, to: Vector3, hit: Node)




signal cover_entry_finished(point: CoverPoint)












const MODEL_SCALE: = 1.118 if Game.USE_NEW_SOLDIER else 1.13


const JAM_DRILL: = preload("res://scripts/units/jam_drill.gd")

const HAND_UP: = preload("res://scripts/ai/hand_up.gd")

const ROPE_RESCUE: = preload("res://scripts/ai/rope_rescue.gd")


const GUN_MOUNT: = preload("res://scripts/units/gun_mount.gd")

const BODY_FALL: = preload("res://scripts/units/body_fall.gd")


const TOW_JOIN: = preload("res://scripts/units/tow_join.gd")


const FALL_CARRY: = preload("res://scripts/units/fall_carry.gd")


const AIM_CONE: = preload("res://scripts/units/aim_cone.gd")


const ROUND_MEET: = preload("res://scripts/units/round_meet.gd")
const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")



const RECON_STEALTH: = preload("res://scripts/ai/recon_stealth.gd")
const GHILLIE: = preload("res://scripts/units/ghillie_suit.gd")
const RECON_RIFLE_GRADE: = 4


const SNIPER_BALLISTICS: = preload("res://scripts/weapons/sniper_ballistics.gd")

const GUN_FLASH_LIFT: = 1.0



const WALK_SPEED: = 1.74
const RUN_SPEED: = 4.48
const STRAFE_SPEED: = 2.24
const ACCEL: = 13.0
const TURN_RATE: = 8.0


const TURN_EASE: = 9.0
const STANCE_RATE: = 4.2
const LEAN_RATE: = 5.0

const MAX_HP: = 100.0



const DAMAGE: = 15.0












static var bleed_out: = 52.0 if UserArgs.args.has("--oldbleed") else 104.0
const BLEED_OUT: = 104.0
static var bleed_k: = 1.0
const REVIVE_HP: = 58.0
const WOUND_TIME_FALLOFF: = 0.6
const WOUND_HP_FALLOFF: = 0.7
const DRAG_SPEED: = 1.65


const DRAG_TRAIL: = 1.78
const DRAG_CROUCH: = 0.68


const SHOULDER_ALONG: = 1.16
const SHOULDER_LIFT: = 0.3
const SHOULDER_HALF: = 0.18


const DOWN_LIFT: = 0.05

const DOWN_SWITCH_FADE: = 0.3


const TAKE_LAID_LAYOUT: = 0.02









const FALL_SUPINE: = Quaternion(Vector3(1, 0, 0), PI * 0.5)
const FALL_PRONE: = Quaternion(Vector3(0, 0.70710678, 0.70710678), PI)





const SHOT_RUN_MIN: = 2.65
const SHOT_RUN_FALL_TIME: = Vector2(1.0, 1.18)
const SHOT_STAND_FALL_TIME: = Vector2(0.82, 0.98)
const SHOT_RUN_FRICTION: = 2.05
const SHOT_STAND_FRICTION: = 4.8









static var carry_share: float = FALL_CARRY.SHARE



const CARRY_SETTLE: = 0.42
const SHOT_IMPACT_AT: = 0.43









const XRAY_ALPHA: = 0.62
var _xray_on: = false
var _xray_tint: = Color.WHITE
var _xray_mat: StandardMaterial3D = null
var _xray_meshes: Array = []



const FLOOR_OUTLINE: = preload("res://scripts/ui/floor_outline.gd")
var _line_kept: = {}

const CRATE_BACK_H: = 1.0
const CRATE_BACK_OUT: = 0.24





var _crate_out: = CRATE_BACK_OUT




static var show_carried_crate: = UserArgs.args.has("--cratecarry")



const DIRECT_STANCE: = preload("res://scripts/ai/direct_stance.gd")
var posture: = 0
var fire_rule: = 0


enum TossStyle{NONE, CORNER, SHORT}
var toss_style: = 0
var toss_frame: = Vector3.ZERO

var throw_through = null




static var hole_weighed_on: bool = not UserArgs.args.has("--oldholerelease")
static var hole_weighed: = 0



static var toss_reset_on: bool = not UserArgs.args.has("--oldtosskeep")

const THROW_RELEASE_H: = 1.92
const THROW_RELEASE_OUT: = 0.55

const TOSS_RELEASE_H: = 1.05
const TOSS_RELEASE_OUT: = 0.72






const THROW_HAND_MAX: = 0.75










const THROW_VARIANTS: Array[String] = ["", "step", "run", "low"]
static var _throw_seq: = 0

static var throw_takes_on: = true

static var _throw_clips: = {}

static func throw_clips() -> Dictionary:
	if _throw_clips.is_empty():
		_throw_clips = ThrowAnim.build()
	return _throw_clips

const THROW_TIME: = 1.35
const THROW_RELEASE: = 0.72





const THROW_IN_TEMPO: = 0.15

const THROW_OUT_TEMPO: = 0.3



const PICKUP_TIME: = 0.78
const PICKUP_GRASP: = 0.58
const MAG_SIZE: = 30
const RELOAD_TIME: = 2.3
const MUZZLE_RANGE: = 80.0







const BASE_SPREAD: = 0.031


const MOVE_SPREAD: = 0.02





const HIPFIRE_SPREAD: = 4.2

const PISTOL_SPREAD: = 7.5

const LAYER_WORLD: = 1
const LAYER_SOLDIER: = 2







const LAYER_ROOF: = 8




const BODY_MASK: = LAYER_WORLD | LAYER_ROOF






const CONTACT_STRENGTH: = 0.46


















const FOOT_PLANT_MAX: = 0.26





const FOOT_PLANT_RATE: = 6.0







var _sole_drop: = 0.0



var _foot_bones: PackedInt32Array = PackedInt32Array()


var _foot_plant: = 0.0


static var _foot_plant_on: = true









const RUN_VARIANTS: = ["running_gun", "run_rifle", "run_firing"]









const RUN_FREE_VARIANTS: = ["running_nogun", "run_fast", "run_open"]
const WALK_VARIANTS: = ["walking_gun", "walking_nogun"]











const JOG_VARIANTS: = ["jog_easy", "jog_low"]


const HURT_JOG: = "jog_hurt"






const DAZED_CLEAR_SPEED: = 0.35




const ESCORT_CROUCH: = "escort_crouch"



const GUARD_WALK: = "walk_guard"
const GUARD_IDLE: = "idle_guard"

const CAPTIVE_IDLE: = "idle_easy"



const HURT_GAIT_AT: = 0.55








const IDLE_VARIANTS: = ["Idlecombat", "idle_easy"]


const CADENCE_SPREAD: = 0.09

static var _variant_seq: = 0


static var _gun_seq: = 0
static var _free_seq: = 0
static var _jog_seq: = 0
static var _idle_seq: = 0

@export var team: = 0






var force: = 0:
	set(v):
		if v == force:
			return
		force = v
		if _tinted:
			_retape()



var cls: = SoldierClass.make(SoldierClass.Kind.RIFLEMAN)



var is_leader: = false





var look: = 0




var winter_kit: = -1







static var rank_kit_on: = not UserArgs.args.has("--norankkit")
static var _ladders: = {}
var _ladder: Array = []
var _body: MeshInstance3D = null



var helmet_off: = false
const HELMET_OFF: = preload("res://scripts/units/helmet_off.gd")
var _worn: = 0


var _back: = -0.2
var _rocket_holder: Node3D = null

var hp: = MAX_HP
var dead: = false
var downed: = false


var retired: = false
var downed_t: = 0.0
var down_count: = 0



var downed_from: = Vector3.INF




var hit_from: = Vector3.INF
var being_dragged: = false
var being_healed: = false


var blood: RefCounted = null
var downed_blend: = 0.0
var rescue_holder: Soldier = null
var escort_touch: Soldier = null
var escort_touch_blend: = 0.0



var hull_body = null




var stack_touch: = false

var wall_brush_blend: = 0.0


var wall_brush_off: = false

static var _no_wall_brush: = -1




var _brush_off: = Vector3.ZERO
var drag_target: Soldier = null


var _cpr_t: = 0.0


var _cpr_on: = 0.0
var drag_blend: = 0.0
var heal_target: Soldier = null
var heal_progress: = 0.0
var medic_blend: = 0.0
var suppression: = 0.0



var aim_spread: = 1.0


var record: ServiceRecord = null


var steady_rate: = 1.0


var squad_steady: = 1.0




var nerve: = 1.0



var last_shot_kind: = 0
var ammo: = MAG_SIZE
var reloading: = false




var jam_state: = 0
var jam_t: = 0.0
var jam_n: = 0






var on_gun: Node = null
var gun_act: = 0
var gun_t: = 0.0


var _gun_wait: = 0.0
var _gun_posed: = false



static var puppet_gun_mounts: = 0
static var puppet_gun_offs: = 0
static var puppet_gun_mount_w: = 0.0
static var puppet_gun_off_w: = 1.0
var _pup_gun_act: = 0


var jam_rate: = 1.0


var jam_down: = false
var _jam_deal = null
var _jam_seed: = -1

var _fired_on_msec: = -100000

var fired_ms: = -100000



var spare_mags: = 7





var ammo_auto: = true
var ammo_save: = false
var ammo_seen_id: = 0
var ammo_seen_rev: = -1

var ammo_hold: = 0
var grenades: = 1







var kit_nades: = 0

var _throw_kit: = false






var smokes: = 0

var throw_pin: = false


var smokes_issued: = 0
var rockets: = 0
var throwing: = false
var throw_t: = 0.0
var throw_at: = Vector3.ZERO



var _throw_smoke: = false
var _throw_released: = false




var cqb_door_throw: = false
var throw_clip: ThrowAnim.Clip = null



var _throw_w: = 0.0
var _throw_drawn: ThrowAnim.Clip = null

var _return_nade: Grenade = null
var _pickup_t: = 0.0
var _throw_pickup: = 0.0
var _grasped: = true

var plant_on: = false
var plant_at: = Vector3.ZERO

var _nade_prop: MeshInstance3D = null
var _nade_held: = false


var firing_rpg: = false
var rpg_t: = 0.0
var rpg_at: = Vector3.ZERO







var rpg_hull = null
var _rpg_hull_dy: = 0.0
var _rpg_judge: = 1.0
static var rpg_track_on: bool = not UserArgs.args.has("--oldrpgtrack")


static var rpg_tracked: = 0
static var rpg_track_held: = 0
const RPG_LEAD: = preload("res://scripts/weapons/rpg_lead.gd")
var _rpg_released: = false
var _rpg: Node3D = null
var _rpg_muzzle: Marker3D = null





var _rpg_warhead: Node3D = null
var _rpg_round: Node3D = null
var _rpg_spares: Array[MeshInstance3D] = []
var _rpg_rocket_mesh: Mesh = null
var _rpg_rocket_mat: Material = null
var _rpg_loaded: = false
var _rpg_in_hand: = false


var _rpg_venturi: Marker3D = null


var manpads: ManpadsGunner = null




enum RpgStage{NONE, DRAW, AIM, LOWER, LOAD, READY, RAISE, STOW}
var rpg_stage: = RpgStage.NONE
var _rpg_stage_at: = 0.0


var _rpg_next: = Vector3.INF






var pistol_out: = false
var pistol_aim: = Vector3.ZERO





var blind_fire: = false:
	set(value):
		var now: = SimClock.ms()
		if value:
			if not BLIND_BODY.gate_on:



				if not blind_fire and now - _blind_last_active_msec > 750:
					_blind_started_msec = now
					blind_spells += 1
			elif not net_puppet:
				_blind_deal(now)
			_blind_last_active_msec = now
		elif blind_fire and BLIND_BODY.gate_on:

			_blind_last_active_msec = now


			if BLIND_BODY.burst_fired_on and not net_puppet:
				_blind_fell_firing = BLIND_BODY.in_burst(self)
				_blind_fell_frame = Engine.get_physics_frames()
		blind_fire = value




var _blind_started_msec: = 0:
	set(value):
		_blind_started_msec = value
		if net_puppet and value != 0 and absi(value - _blind_start_seen) > BLIND_SAME_MS and BLIND_BODY.gate_on:
			_blind_start_seen = value
			blind_spells += 1
var _blind_last_active_msec: = -10000

















const BLIND_GAP_MS: = 350
const BLIND_DOWN_MS: = 650
const BLIND_FRESH_AHEAD_MS: = 170
const BLIND_HOLD_KEEP_MS: = 6600

const BLIND_SIDE_AFTER_MS: = 300

const BLIND_SAME_MS: = 200

var blind_side: = false

var blind_left: = false




const BLIND_LEFT_AHEAD_MS: = 430
const BLIND_TURN_MS: = 800

var blind_fresh: = true
var _blind_take_down_msec: = -1000000
var _blind_start_seen: = 0


var _blind_fell_firing: = false
var _blind_fell_frame: = -1


const BLIND_SEMI_CD: = 0.25


var blind_walled: = 0




func blind_side_now() -> bool:
	return lean_target > SoldierPose.SIDE_BLIND_LEAN * 0.5 and lean_axis.length_squared() > 0.01




func _blind_deal(now: int) -> void :
	var side_now: bool = blind_side_now()


	var one_take: bool = BLIND_BODY.side_take() and BLIND_TAKE.enabled and BLIND_TAKE.ready()


	var left_now: bool = one_take and BLIND_BODY.hand_now(self) < 0


	var fell_firing: bool = BLIND_BODY.burst_fired_on and _blind_fell_firing and not blind_fire\
	and Engine.get_physics_frames() != _blind_fell_frame
	if blind_fire or (now - _blind_last_active_msec < BLIND_GAP_MS and not fell_firing):
		if (side_now == blind_side or one_take) and left_now == blind_left:
			blind_side = side_now
			return

		if not blind_side or one_take:
			_blind_take_down_msec = now
	elif not blind_side or one_take:

		_blind_take_down_msec = _blind_last_active_msec + (0 if fell_firing else BLIND_GAP_MS)

	var turned: bool = left_now != blind_left
	blind_side = side_now
	blind_left = left_now
	blind_spells += 1
	blind_fresh = true


	if BLIND_BODY.burst_fired_on and _fire_cd > BLIND_SEMI_CD and cls != null and not cls.ballistic:
		_fire_cd = BLIND_SEMI_CD
	blind_walled = 0
	var start: int = now
	if side_now and not one_take:
		start = maxi(now, _blind_take_down_msec + BLIND_DOWN_MS + BLIND_SIDE_AFTER_MS)
	elif BLIND_TAKE.enabled and BLIND_TAKE.ready() and now - _blind_take_down_msec < BLIND_HOLD_KEEP_MS:
		var i: int = BLIND_BODY.set_for(BLIND_BODY._who(self), blind_spells) - 1
		var rise: float = BLIND_BODY.rise_lead(i)
		start = maxi(now, _blind_take_down_msec + BLIND_DOWN_MS) + roundi(rise * 1000.0)
		if turned:
			start += BLIND_TURN_MS
		blind_fresh = false
	elif BLIND_TAKE.enabled and BLIND_TAKE.ready():
		start = now + BLIND_FRESH_AHEAD_MS + (BLIND_LEFT_AHEAD_MS if left_now else 0)



	if BLIND_BODY.burst_fired_on and (one_take or not side_now) and BLIND_TAKE.enabled and BLIND_TAKE.ready()\
	and blind_aim != Vector3.ZERO:
		var tm: int = BLIND_BODY.turn_ms(self, blind_aim)
		var j: int = BLIND_BODY.set_for(BLIND_BODY._who(self), blind_spells) - 1
		if tm > 0 and j >= 0 and j < BLIND_TAKE.c_fire.size() and j < BLIND_TAKE.c_entry.size():
			start = maxi(start, now + tm - roundi(((BLIND_TAKE.c_fire[j] as Vector2).x - BLIND_TAKE.c_entry[j]) * 1000.0))
	_blind_started_msec = start



const LIP_TAKE: = preload("res://scripts/units/lip_take.gd")
const LIP_BODY: = preload("res://scripts/units/lip_body.gd")
var lip_on: = false
var lip_up: = false
var lip_body: RefCounted = null



const CROUCH_TAKE: = preload("res://scripts/units/crouch_take.gd")
const CROUCH_BODY: = preload("res://scripts/units/crouch_body.gd")
var crouch_body: RefCounted = null
var crouch_lip: = false
var crouch_up: = false



const RIFLE_LOCO_TAKE: = preload("res://scripts/units/rifle_loco_take.gd")
const RIFLE_LOCO_BODY: = preload("res://scripts/units/rifle_loco_body.gd")
var rifle_loco_body: RefCounted = null



const BLIND_TAKE: = preload("res://scripts/units/blind_take.gd")
const BLIND_BODY: = preload("res://scripts/units/blind_body.gd")
var blind_spells: = 0
var blind_body: RefCounted = null
var blind_aim: = Vector3.ZERO
var blind_blend: = 0.0

var blind_style: = -1.0
var _aim_clear_t: = 0.0
var _aim_obstructed: = false




const BLIND_MUZZLE_H: = 1.42


const BLIND_MUZZLE_OUT: = 0.42


const BLIND_SPREAD: = 4.2

const BLIND_WALK_FADE: = Vector2(0.9, 1.6)





const SIDE_MUZZLE_UP: = 1.66
const SIDE_MUZZLE_OUT: = 0.52
const SIDE_MUZZLE_FWD: = 0.62



const FRONT_MUZZLE_UP_LOW: = 1.35
const FRONT_MUZZLE_SIDE: = 0.26







var brace_at: = Vector3.INF









var mass_lip: = Vector3.INF
var mass_crown: = Vector3.INF
var mass_edge: = Vector3.INF
var mass_depth: = INF
var mass_out: = Vector3.ZERO
var mass_blend: = 0.0









var clearance_off: = false
var _gun_solids: Array = []
var _gun_solids_t: = 0.0











const GUN_SOLID_R: = 1.5




var bracing: = false
var brace_blend: = 0.0









var mounting_weapon: = false
var mount_progress: = 0.0
var mount_height: = 0.2
var mount_at: = Vector3.INF
var _mount_support_reach: = 0.0




const WEAPON_MOUNT_TIME: = 1.05
const WEAPON_UNMOUNT_TIME: = 0.62

const BIPOD_MOUNT_TIME: = 0.55
const BIPOD_UNMOUNT_TIME: = 0.34












const MOUNT_FREE_AT: = 0.3
static var mount_hold_on: = not UserArgs.args.has("--oldmounthold")


static var mount_log: = UserArgs.args.has("--mountlog")
var _mount_log_moving: = false
const LMG_BIPOD_DROP: = CoverPoint.MOUNT_BORE_ABOVE_SUPPORT
const LMG_BIPOD_OVER: = 0.18
const LMG_BIPOD_Z: = 0.54
const LMG_BIPOD_HALF_SPAN: = 0.19
const LMG_BIPOD_FOOT_SIZE: = Vector3(0.085, 0.018, 0.05)
const LMG_BARREL_RADIUS: = 0.018
var _bipod_parts: Array[Dictionary] = []
var _lmg_control_parts: Array[Dictionary] = []
var _bipod_visual_progress: = -1.0


var _pkm_gun: Node3D = null
var _pkm_cover: Node3D = null
var _pkm_cover_rest: = Transform3D.IDENTITY
var _pkm_box: Node3D = null
var _pkm_box_rest: = Transform3D.IDENTITY
var _pkm_anim_on: = false
var _pkm_dropped: = false
var _pkm_rods_w: = 0.0


var _pkm_wr: = Vector3.ZERO
var _pkm_wl_carry: = Vector3.ZERO
var _pkm_wl_mount: = Vector3.ZERO
var _tripod_parts: Array[Dictionary] = []







const BLIND_LIP_UP: = 0.17
const BLIND_LIP_OUT: = 0.3





const BLIND_HOLD_MUZZLE: = Vector3(2.01, 1.0, 0.18)
const BLIND_HOLD_MUZZLE_LOW: = Vector3(1.63, 0.94, 0.15)
var _pistol: Node3D = null
var _pistol_cd: = 0.0





var knock_t: = 0.0
var _knock_vel: = Vector3.ZERO
var _tumble_axis: = Vector3.RIGHT
var _tumble_rate: = 0.0
var _fall_tween: Tween = null









enum ShotFall{NONE, STANDING, RUNNING, MEASURED}
var shot_fall: = ShotFall.NONE
var _shot_fall_t: = 0.0
var _shot_fall_len: = 0.0


var carry_key: = ""



var _carry_from: = Vector3.ZERO


var _carry_p0: = 0.0

const CARRY_ENTRY_MIN: = 0.04









func _carry_keys_for(from: Node) -> Array[String]:


	if _recline_fall:
		return FALL_CARRY.FRONT

	if _prone_fall:
		return FALL_CARRY.PRONE
	if shot_fall == ShotFall.RUNNING:
		return FALL_CARRY.RUNNING
	if not (hit_from != Vector3.INF or (is_instance_valid(from) and from is Soldier)):
		return FALL_CARRY.STANDING
	var to: = (hit_from if hit_from != Vector3.INF else (from as Soldier).global_position)\
	- global_position
	to.y = 0.0
	var f: = - global_transform.basis.z
	f.y = 0.0
	if to.length_squared() < 0.01 or f.length_squared() < 0.01:
		return FALL_CARRY.STANDING
	return FALL_CARRY.FRONT if f.normalized().dot(to.normalized()) > 0.0\
	else FALL_CARRY.BACK











func _carry_entry() -> float:
	if carry_key == "" or _prone_fall:
		return 0.0
	var share: = 1.0
	var head_share: = 1.0
	var hb: = _skel.find_bone("Hips") if _skel != null else -1
	var hd: = _skel.find_bone("Head") if _skel != null else -1
	if _anim_on and _pose != null and hb >= 0 and hd >= 0\
	and _pose.hips_local != Vector3.ZERO:
		var up: = _skel.global_transform.basis.get_scale().y
		var now_h: = (_skel.global_transform * _pose.hips_local).y - global_position.y
		var rest_h: = _skel.get_bone_rest(hb).origin.y * up



		share = now_h / maxf(rest_h * STAND_HIP_SHARE, 0.1)
		var now_head: = (_skel.global_transform * _pose.head_local).y - global_position.y
		var rest_head: = (_skel.get_bone_global_rest(hd).origin.y) * up
		head_share = now_head / maxf(rest_head * STAND_HIP_SHARE, 0.1)
	else:
		share = 1.0 - crouch_amount * CROUCH_HIP_DROP
		head_share = share
	if share > 0.93 and head_share > 0.93:
		return 0.0
	return maxf(FALL_CARRY.phase_at_hips(carry_key, share), 
		FALL_CARRY.phase_at_head(carry_key, head_share))




const STAND_HIP_SHARE: = 0.87

const CROUCH_HIP_DROP: = 0.38
var _shot_fall_velocity: = Vector3.ZERO
var _shot_fall_dir: = Vector3.FORWARD
var _shot_fall_axis: = Vector3.RIGHT
var _shot_fall_over: = Quaternion.IDENTITY
var _shot_fall_lie: = Quaternion.IDENTITY



var fall_crouch: = 0.0
var _shot_fall_impacted: = false



const DROP_HOLD: = 0.12

const DROP_KNEES: = 0.3


















static var drop_room_on: = not UserArgs.args.has("--olddroproom")

const DROP_REACH: = 1.8
const DROP_WIDE: = 0.17


const DROP_RAYS: Array[float] = [0.3, 0.85]

const DROP_TURNS: Array[float] = [35.0, 70.0, 90.0, 105.0, 145.0, 180.0]


const DROP_STEP: = 0.45




const DROP_LEAN_NEAR: = 1.0
const DROP_BACK: = 0.14
const DROP_SHOULDER: = 1.4
const DROP_LEAN_MAX: = 0.57
const DROP_LEAN_SHARE: = 0.35
const DROP_KNEES_WALL: = 0.55


var _drop_turned: = false
var _room_leans: = false
var _room_lean: = Quaternion.IDENTITY
var _room_over: = Quaternion.IDENTITY
var _room_lie: = Quaternion.IDENTITY



var _drop_by: = -1


var _drop_wire: = Quaternion.IDENTITY
var _drop_drawn: = Quaternion.IDENTITY
var _drop_send: = false












enum Blast{NONE, FLIGHT, ROLL, SETTLE, RISE, LIMP, FETCH}
var blast_state: = Blast.NONE

var blast_spared: = false


var drown_t: = -1.0


var drown_len: = 0.0
var drown_seed: = 0.0

var _drown_yaw: = 0.0


var _drown_seen: = -1.0

var _flight_wet: = false


var drown_how: = ""


func fell_from() -> Vector3:
	return _fall_from
var _roll_t: = 0.0
var _roll_len: = 0.0
var _roll_dir: = Vector3.ZERO
var _roll_speed: = 0.0
var _roll_spin: = 0.0
var _roll_rate: = 0.0
var _roll_lie: = Quaternion.IDENTITY
var _rise_t: = 0.0

var _rise_h0: = ROLL_PIVOT

var _tuck_drawn: = 0.0

var _down_crouch_drawn: = 0.0

var _rise_seen: = false


var _down_drawn: = false
var _flail_drawn: = 0.0
var _rise_drawn: = 0.0
var _rise_from: = Quaternion.IDENTITY







var _ragdoll: Ragdoll = null




var body_fall = null

var tumble_land = null
var rig_posed: = false
















var _ragdoll_tick: = -1
























static var tow_trail_on: = not UserArgs.args.has("--nodragtrail")
static var tow_rag_on: = not UserArgs.args.has("--notowrag")






static var tow_upper_on: = not UserArgs.args.has("--limpupper")


var _rag_reseed: = false













static var wall_back_on: = not UserArgs.args.has("--nowallback")


const WALL_BACK_GAP: = 0.26
var wall_back: = 0.0
var wall_side: = 1.0



var wall_gap: = 0.66
var _wall_want: = false
var _wall_v: = 0.0
var _wall_hit: = 0.0
var _wall_prev: = 0.0


var wall_normal: = Vector3.ZERO

var _wall_hit_t: = INF



const WALL_ALIGN: = Vector2(0.55, 0.95)



const WALL_IN: = 10.0
const WALL_OUT: = 15.0

const WALL_HIT_LEN: = 0.34


const WALL_STILL: = Vector2(0.35, 0.9)


const LEAN_SQUARE: = 0.35



const CQB_BODY: = preload("res://scripts/units/cqb_body.gd")
var cqb_body: CQB_BODY = null




const RUN_COVER_TAKE: = preload("res://scripts/units/run_cover_take.gd")
const RUN_COVER_BODY: = preload("res://scripts/units/run_cover_body.gd")
var run_cover: RUN_COVER_BODY = null














const WALL_TAKE: = preload("res://scripts/units/wall_take.gd")
const WALL_BODY: = preload("res://scripts/units/wall_body.gd")
var wall_body: WALL_BODY = null




var wall_take_k: = 0
var wall_take_p: = 0.0
var wall_take_w: = 0.0
var wall_draw: = Vector3.ZERO


var _wall_entry_on: = false
var _wall_entry_side: = 1.0


var _wall_planned: = false
var _wall_start: = Vector3.INF
var _wall_p0: = 0.0
var _wall_stray_t: = 0.0


var wall_why: = ""


const WALL_APPROACH: = 4.2

const WALL_RUN_IN_MAX: = 5.0


const WALL_PASS_P: = 0.22



const WALL_STOPPED: = 0.6
const WALL_SETTLED: = 0.8
const WALL_WAIT: = 0.5

var _wall_tree_ok: = false
var _wact_node: AnimationNodeAnimation = null
var _wact_clip: = &""
var _wact_w_set: = 0.0


var _wall_loco0: = Vector2.ZERO
var _last_loco: = Vector2.ZERO









const DOWN_LOCO_TAU: = 0.1
var _down_loco: = Vector2.ZERO
var _down_loco_t: = 0.0


var _loco_dir: = Vector2.ZERO
var _loco_dir_v: = 0.0





const COVER_TAKE: = preload("res://scripts/units/cover_take.gd")
const COVER_BODY: = preload("res://scripts/units/cover_body.gd")
var cover_body: COVER_BODY = null


var idle_body: IdleBody = null



const SCOOT_BODY: = preload("res://scripts/units/scoot_body.gd")
var scoot_body: SCOOT_BODY = null


var hurt_body: HurtBody = null



const DRAG_TAKE: = preload("res://scripts/units/drag_take.gd")
const DRAG_BODY: = preload("res://scripts/units/drag_body.gd")
var drag_body: DRAG_BODY = null
static var drag_takes: = true




var ktake_k0: = 0
var ktake_p0: = 0.0
var ktake_k1: = 0
var ktake_p1: = 0.0
var ktake_x: = 0.0
var ktake_w: = 0.0
var ktake_aim: = 0.0


var ktake_yaw: = 0.0


var ktake_wrap: = 0


var ktake_draw: = Vector3.ZERO

var _ktake_ok: = false
var _kact_node: Array = [null, null]
var _kact_clip: Array = [&"", &""]






const ROPE_TAKE: = preload("res://scripts/units/rope_take.gd")
const ROPE_BODY: = preload("res://scripts/units/rope_body.gd")
const ROPE_LINE: = preload("res://scripts/units/rope_line.gd")
var rope_body: ROPE_BODY = null





var rope_act: = 0
var rope_k0: = 0
var rope_p0: = 0.0
var rope_k1: = 0
var rope_p1: = 0.0
var rope_x: = 0.0
var rope_w: = 0.0
var rope_to: Soldier = null
var rope_lead: Soldier = null
var rope_side: = 1.0
var rope_aim: = Vector3.INF
var rope_pulled: = 0.0
var rope_recoils: = 0


var rope_by: Soldier = null
var rope_grab_t: = -1.0
var rope_hold: = 0.0
var rope_grab_at: = Vector3.INF

var rope_stroke: = 0.0

var rope_line: Node3D = null
var _rope_done: = false
var _rope_tree_ok: = false
var _ract_node: Array = [null, null]
var _ract_clip: Array = [&"", &""]
var _rope_set: = Vector3(-1.0, -1.0, -1.0)
var _rope_hand0: Array = [Vector3.INF, Vector3.INF]
var _rope_arm: = 0
const ROPE_SEEK: Array[StringName] = [&"parameters/rseek0/seek_request", 
	&"parameters/rseek1/seek_request"]


const ROPE_GRAB: = Vector2(0.5, 1.15)


static var rope_grab: = ROPE_GRAB if UserArgs.args.has("--oldropegrab") else Vector2(0.35, 0.8)


const ROPE_ARM: = 0.5
const ROPE_ARM_TURN: = 0.8


const TOW_LIFT_ROPE: = 0.13

const ROPE_STAND_HAND: = Vector3(0.26, 0.84, 0.04)



var _wall_d1: = Vector3.INF
var _wall_dv: = Vector3.ZERO


var _wall_wait: = 0.0




func _drawn_pelvis() -> Vector3:
	if _pose == null or _skel == null:
		return global_position
	var h: = _skel.global_transform * _pose.hips_local
	return Vector3(h.x, global_position.y, h.z)





func arm_wall_take(on: bool, side: = 1.0) -> void :
	var want: = on and wall_body != null and wall_back_on
	var s: = 1.0 if side >= 0.0 else -1.0
	if want == _wall_entry_on and s == _wall_entry_side:
		return
	_wall_entry_on = want
	_wall_entry_side = s
	_wall_planned = false
	_wall_start = Vector3.INF
	_wall_stray_t = 0.0
	_wall_d1 = Vector3.INF
	_wall_wait = 0.0
	wall_why = ""




func _wall_pelvis_out(e: WALL_TAKE.Ends) -> float:
	if _pose == null or e == null:
		return WALL_BACK_GAP
	return _pose.wall_take_pelvis_out(e.chest_ahead * MODEL_SCALE)







func _wall_approach(delta: float) -> bool:
	var point: = cover_entry_point
	var dp: = _drawn_pelvis()
	_wall_dv = (dp - _wall_d1) / maxf(delta, 0.0001) if _wall_d1 != Vector3.INF else Vector3.ZERO
	_wall_dv.y = 0.0
	_wall_d1 = dp
	if not _wall_planned:
		if path_index >= path.size()\
		or _flat_distance(global_position, point.position) > WALL_APPROACH:
			return false
		_wall_planned = true
		if not _plan_wall_run_in(point):
			_wall_entry_on = false
			return false
		wall_why = "planned"
	_wall_route()
	var d: = _flat_distance(global_position, _wall_start)
	var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
	var through: = _wall_p0 >= WALL_PASS_P




	if d <= WALL_BODY.ENTRY_REACH:
		if through:
			return _begin_wall_run_in(delta)
		var settled: = speed < WALL_STOPPED and _wall_dv.length() < WALL_SETTLED
		if path_index >= path.size() or speed < WALL_STOPPED:
			_wall_wait += delta
		if settled or _wall_wait > WALL_WAIT:
			return _begin_wall_run_in(delta)
		return false


	if path_index >= path.size():
		_wall_entry_on = false
		wall_why = "stopped short"
	return false






func _plan_wall_run_in(point: CoverPoint) -> bool:





	for side in [_wall_entry_side, - _wall_entry_side]:
		if _plan_wall_side(point, side):
			return true
	return false




func _plan_wall_side(point: CoverPoint, side: float) -> bool:
	var wb: = wall_body
	var e: = WALL_TAKE.ends(WALL_TAKE.key_for(side))
	if e == null or not wb.frame(point.normal, point.position, CoverSystem.STANDOFF, 
			_wall_pelvis_out(e), side):
		return false
	var plan: = wb.plan_entry(global_position)
	if float(plan.off) > WALL_BODY.ENTRY_TURN:
		wall_why = "the way he comes in"
		return false
	var at: Vector3 = plan.at
	at.y = point.position.y
	var to_start: = at - global_position
	var to_slot: = point.position - global_position
	to_start.y = 0.0
	to_slot.y = 0.0
	if to_start.dot(to_slot) <= 0.0:
		wall_why = "start behind him"
		return false
	if not _wall_lane(global_position, at, 0.0) or not _wall_lane(at, point.position, 0.3):
		wall_why = "no room"
		return false
	_wall_start = at
	_wall_p0 = plan.phase
	return true





func _wall_lane(a: Vector3, b: Vector3, spare: float) -> bool:
	var m: = b - a
	m.y = 0.0
	var len: = m.length() - spare
	if len <= 0.05:
		return true
	var from: = Transform3D(global_transform.basis, Vector3(a.x, a.y + 0.06, a.z))
	return not test_move(from, m.normalized() * len)




func _wall_route() -> void :
	var n: = path.size()
	if n == 0 or path_index >= n or cover_entry_point == null:
		return
	var slot: = cover_entry_point.position
	if _flat_distance(path[n - 1], slot) > 0.3:
		return
	if _wall_p0 >= WALL_PASS_P:
		if n >= 2 and _flat_distance(path[n - 2], _wall_start) < 0.05:
			return
		path.insert(n - 1, _wall_start)
	else:
		path[n - 1] = _wall_start




func _begin_wall_run_in(delta: float) -> bool:
	var wb: = wall_body
	var r: = wb.entry_for_yaw(rotation.y)
	if float(r[1]) > WALL_BODY.ENTRY_TURN:
		_wall_entry_on = false
		wall_why = "facing at the start"
		return false
	var p: = _wall_p0
	if _flat_distance(wb.anchored(float(r[0])), global_position) <= WALL_BODY.ENTRY_REACH:
		p = r[0]

	var vel: = _wall_dv if _wall_d1 != Vector3.INF\
	else Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)
	var drawn: = _wall_d1 + vel * delta if _wall_d1 != Vector3.INF else _drawn_pelvis()
	var take_v: = wb.ends.speed_at(p) * MODEL_SCALE
	var pace: = vel.length() / take_v if take_v > 0.5 else 1.0
	wb.begin_run_in(p, drawn, global_position, rotation.y, vel, pace, 
		Vector3(_planar_velocity.x, 0.0, _planar_velocity.z))
	_wall_d1 = Vector3.INF



	_wall_loco0 = _last_loco
	cover_entry = CoverEntry.WALL
	_cover_entry_t = 0.0
	_cover_entry_phase = 0.0
	_wall_stray_t = 0.0



	var to_slot: = PackedVector3Array()
	to_slot.append(cover_entry_point.position)
	path = to_slot
	path_index = 0
	stop_aiming()
	blind_fire = false
	bracing = false
	brace_at = Vector3.INF
	mounting_weapon = false
	lean_target = 0.0
	crouch_target = 0.0
	style_blend = 0.0
	return _advance_wall_run_in(delta)




func _advance_wall_run_in(delta: float) -> bool:
	var wb: = wall_body
	var going: = wb.tick_run_in(delta)
	var drawn: = wb.pelvis_at(wb.phase)
	var want: = wb.capsule_at(wb.phase)
	var to: = want - global_position
	to.y = 0.0
	var v: = to / maxf(delta, 0.0001)
	if v.length() > WALL_RUN_IN_MAX:
		v = v.normalized() * WALL_RUN_IN_MAX
	_planar_velocity = v
	velocity.x = v.x
	velocity.z = v.z
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()
	rotation.y = wb.yaw_at(wb.phase)
	desired_facing = - global_transform.basis.z
	_yaw_rate = 0.0
	wb.draw_off = Vector3(drawn.x - global_position.x, 0.0, drawn.z - global_position.z)
	_wall_sync()
	if not going:
		_finish_wall_entry()
		return true


	if _flat_distance(want, global_position) > 0.3:
		_wall_stray_t += delta
		if _wall_stray_t > 0.25:
			wall_why = "held up"
			cancel_cover_entry()
			return false
	else:
		_wall_stray_t = 0.0
	return true




func _finish_wall_entry() -> void :
	var point: = cover_entry_point
	cover_entry = CoverEntry.NONE
	cover_entry_point = null
	_cover_entry_selected = false
	_cover_entry_runup = 0.0
	_cover_entry_last_pos = Vector3.INF
	_wall_entry_on = false
	_wall_planned = false
	path.clear()
	path_index = 0
	_planar_velocity = Vector3.ZERO
	velocity.x = 0.0
	velocity.z = 0.0
	_foot_acc = 0.0



	wall_normal = wall_body.normal


	wall_side = _wall_entry_side
	wall_gap = clampf((global_position - wall_body.face_at).dot(wall_body.normal), 0.2, 1.5)
	if point != null:
		cover_entry_finished.emit(point)





func _advance_wall_take(delta: float) -> void :
	var wb: = wall_body
	var square: = 0.0
	var f: = - global_transform.basis.z
	f.y = 0.0
	if wall_normal != Vector3.ZERO and f.length_squared() > 1e-06:
		square = f.normalized().dot(wall_normal)
	var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
	if dead or downed:
		wb.drop()
	elif not cover_entry_active() and wb.may_settle(_wall_want, square, speed):
		var e: = WALL_TAKE.ends(WALL_TAKE.key_for(wall_side))
		if e != null and wb.frame(wall_normal, global_position, wall_gap, 
				_wall_pelvis_out(e), wall_side):
			wb.begin_settle(global_position, _drawn_pelvis())
			_wall_loco0 = _last_loco
	wb.tick(delta, _wall_want and not dead and not downed, square, speed, global_position)




	if blind_body != null:
		(blind_body as BlindBody).settle()
	if BlindBody.hand_over_on and wb.active() and blind_body != null and (blind_body as BlindBody).hides_set():
		wb.cut()


	if CoverBody.aid_hides_set_on and wb.active() and aid_body != null and aid_body.owns and aid_body.w > 0.0:
		wb.cut()
	wall_back = wb.on
	_wall_sync()



func _wall_sync() -> void :
	var wb: = wall_body
	var on: = wb.active()
	wall_take_k = WALL_TAKE.clip_index(wb.clip) if on else 0
	wall_take_p = wb.phase


	wall_take_w = wb.drawn_w() if on else 0.0
	wall_draw = wb.draw_off if on else Vector3.ZERO





func set_wall_back(on: bool, side: = 1.0, gap: = 0.66, normal: = Vector3.ZERO) -> void :
	_wall_want = on and wall_back_on
	if on:
		wall_side = 1.0 if side >= 0.0 else -1.0
		wall_gap = clampf(gap, 0.2, 1.5)
		wall_normal = Vector3(normal.x, 0.0, normal.z).normalized()\
		if normal.length_squared() > 1e-06 else Vector3.ZERO

















func _advance_wall_back(delta: float) -> void :

	if wall_body != null:
		_advance_wall_take(delta)
		return
	var target: = 0.0
	if _wall_want:
		target = 1.0
		if wall_normal != Vector3.ZERO:
			var f: = - global_transform.basis.z
			f.y = 0.0
			if f.length_squared() > 1e-06:
				target = smoothstep(WALL_ALIGN.x, WALL_ALIGN.y, f.normalized().dot(wall_normal))




		target *= 1.0 - smoothstep(WALL_STILL.x, WALL_STILL.y, 
			Vector2(_planar_velocity.x, _planar_velocity.z).length())
	var k: = WALL_IN if target > wall_back else WALL_OUT
	_wall_v += (k * k * (target - wall_back) - 2.0 * k * _wall_v) * delta
	wall_back = clampf(wall_back + _wall_v * delta, 0.0, 1.0)
	if (wall_back <= 0.0 and _wall_v < 0.0) or (wall_back >= 1.0 and _wall_v > 0.0):
		_wall_v = 0.0





func sight_facing() -> Vector3:
	var f: = - global_transform.basis.z
	if wall_back > 0.5:
		var right: = global_transform.basis.x

		f = (right * wall_side - f * 0.6).normalized()
	return f


func _push_wall_back(delta: float) -> void :


	if wall_back >= 0.85 and _wall_prev < 0.85:
		_wall_hit_t = 0.0


	var rate: = (_wall_prev - wall_back) / maxf(delta, 0.0001)
	_wall_prev = wall_back


	_wall_hit = 0.0
	if _wall_hit_t < WALL_HIT_LEN:
		var x: = _wall_hit_t / WALL_HIT_LEN
		_wall_hit = clampf(sin(PI * x) * (1.0 - x) * 2.6, 0.0, 1.0)
		_wall_hit_t += delta
	_pose.wall_back = wall_back
	_pose.wall_side = wall_side
	_pose.wall_gap = wall_gap
	_pose.wall_hit = _wall_hit


	if _rpg_sling != null and _rpg_sling_flat != null:
		var band: Mesh = _rpg_sling_flat if wall_back > SoldierPose.WALL_FLAT_BAND\
		else _rpg_sling_mesh
		if _rpg_sling.mesh != band:
			_rpg_sling.mesh = band
	_pose.wall_push = _approach(_pose.wall_push, 
		clampf(rate / 3.2, 0.0, 1.0) * (1.0 if wall_back > 0.02 else 0.0), 18.0, delta)
	_push_wall_take()





func _push_wall_take() -> void :
	var wc: FluidTake = WALL_TAKE.clip_at(wall_take_k) if wall_take_k > 0 else null
	var ww: = wall_take_w if wc != null and _wall_tree_ok else 0.0
	if _wall_tree_ok:
		if ww > 0.0:
			if _wact_clip != wc.baked:
				_wact_clip = wc.baked
				_wact_node.animation = StringName("robot/" + String(wc.baked))
			_tree.set(&"parameters/wseek/seek_request", wc.time_at(wall_take_p))
		if ww != _wact_w_set:
			_wact_w_set = ww
			_tree.set(&"parameters/wmix/blend_amount", ww)
	_pose.wall_take_w = ww
	_pose.wall_draw = wall_draw if ww > 0.0 else Vector3.ZERO
	_pose.wall_target = global_position + wall_draw if ww > 0.0 else Vector3.INF
	_pose.wall_take_ends = WALL_TAKE.ends(wc.key) if ww > 0.0 else null
	_pose.wall_take_phase = wall_take_p





func _advance_rope(delta: float) -> void :
	rope_stroke = 0.0
	if rope_body == null:
		return
	if rope_body.busy():
		rope_body.tick(delta)
		rope_stroke = rope_body.pulled * MODEL_SCALE
		_rope_sync()
	elif rope_act != 0 or rope_w > 0.0:
		_rope_sync()

	if _rope_done and not rope_body.busy() and (rope_to != null or rope_lead != null):
		rope_to = null
		rope_lead = null


func _rope_sync() -> void :
	var rb: = rope_body
	rope_act = rb.act
	rope_k0 = ROPE_TAKE.clip_index(rb.keys[0])
	rope_p0 = rb.ps[0]
	rope_k1 = ROPE_TAKE.clip_index(rb.keys[1])
	rope_p1 = rb.ps[1]
	rope_x = rb.x
	rope_w = rb.w
	rope_side = rb.side


func _rope_ready() -> bool:
	if not ROPE_TAKE.enabled or not _rope_tree_ok or net_puppet or not ROPE_TAKE.ready():
		return false
	if rope_body == null:
		rope_body = ROPE_BODY.new()
	return true



func rope_throw(to: Soldier, aim: Vector3) -> void :
	if not _rope_ready():
		return
	_rope_done = false
	rope_to = to
	rope_lead = null
	rope_aim = aim
	rope_body.throw_begin()
	_rope_sync()





func rope_take(to: Soldier, side: float, rate: float, lead: Soldier = null, off: = 0.0) -> void :
	if not _rope_ready():
		return
	_rope_done = false
	rope_to = to
	rope_lead = lead
	rope_body.take_begin(side, rate)
	rope_body.lock_to = lead.rope_body if lead != null and is_instance_valid(lead) else null
	rope_body.lock_off = off
	_rope_sync()



func rope_let_go() -> void :
	if _rope_down():
		rope_stop()
		return
	if rope_body != null:
		rope_body.let_go()
		_rope_done = true






func rope_stop() -> void :
	if rope_body != null:
		rope_body.abort()
		_rope_done = true
		if _rope_down():
			rope_body.cut()
			_rope_sync()
			rope_to = null
			rope_lead = null



func _rope_down() -> bool:
	return (downed or dead) and ROPE_RESCUE.end_fix



func rope_recoil() -> void :
	rope_recoils = (rope_recoils + 1) % 256


func rope_hauling() -> bool:
	return rope_act == ROPE_BODY.Act.TAKE or rope_act == ROPE_BODY.Act.PULL\
	or rope_act == ROPE_BODY.Act.LET





func rope_grip() -> Vector3:
	return _rope_hand(true)



func rope_tail() -> Vector3:
	return _rope_hand(false)


func _rope_hand(front: bool) -> Vector3:
	var xf: = global_transform
	var stand: = xf * FluidTake.to_body(ROPE_STAND_HAND)
	if rope_w <= 0.0:
		return stand
	var both: Array[Vector3] = []
	for i in 2:
		var key: = ROPE_TAKE.key_at(rope_k0 if i == 0 else rope_k1)
		var p: = rope_p0 if i == 0 else rope_p1
		if key == "":
			both.append(stand)
		elif key == "throw":
			both.append(ROPE_TAKE.hand_world(xf, key, 0, p))
		elif front:
			both.append(ROPE_TAKE.grip_world(xf, key, p))
		else:
			both.append(ROPE_TAKE.tail_world(xf, key, p))
	return stand.lerp(both[0].lerp(both[1], rope_x), rope_w)



func rope_heave() -> float:
	for i in 2:
		var key: = ROPE_TAKE.key_at(rope_k0 if i == 0 else rope_k1)
		if key.begins_with("pull"):
			return rope_p0 if i == 0 else rope_p1
	return 0.0




func rope_grab_begin(at: Vector3, by: Soldier) -> void :
	rope_by = by
	rope_grab_at = Vector3(at.x, global_position.y, at.z)
	rope_grab_t = 0.0
	rope_hold = 0.0
	if crawling:
		stop_crawl()

	set_drag_pose()



func rope_drop() -> void :
	if rope_by != null and rescue_holder == rope_by:
		rescue_holder = null
		being_dragged = false
	rope_by = null
	rope_grab_t = -1.0
	rope_hold = 0.0
	rope_grab_at = Vector3.INF



func _advance_rope_grab(delta: float) -> void :
	if rope_by == null:
		return
	if not is_instance_valid(rope_by) or rope_by.dead or rope_by.downed:
		rope_drop()
		return
	if rope_grab_t >= 0.0:
		rope_grab_t += delta
		rope_hold = smoothstep(rope_grab.x + 0.15, rope_grab.y, rope_grab_t)




func rope_hands_at() -> Vector3:
	var chest: = lying_chest() + Vector3.UP * 0.2
	if not being_dragged or not is_instance_valid(rope_by):
		return chest
	var sh: = global_transform * rescue_anchor
	var to: = rope_by.rope_grip() - sh
	to.y = 0.0
	if to.length_squared() < 0.0001:
		return chest



	var head: = global_transform.basis * rescue_axis
	head.y = 0.0
	var dir: = to.normalized()
	if head.length_squared() > 0.0001:
		head = head.normalized()
		var ang: = head.signed_angle_to(dir, Vector3.UP)
		dir = head.rotated(Vector3.UP, clampf(ang, - ROPE_ARM_TURN, ROPE_ARM_TURN))
	var g: = sh + dir * ROPE_ARM
	g.y = global_position.y + 0.24
	return g





func _push_rope_grab(delta: float) -> void :
	if not downed or dead or rope_grab_t < 0.0:
		_rope_hand0 = [Vector3.INF, Vector3.INF]
		_pose.rope_grab_w = move_toward(_pose.rope_grab_w, 0.0, delta / 0.3)
		return
	var chest: = lying_chest()
	var ax: = lying_axis()
	var across: = Vector3( - ax.z, 0.0, ax.x)
	var sh: = shoulder_points()
	if not (_rope_hand0[0] as Vector3).is_finite():

		for i in 2:
			var hw: Vector3 = _pose.hand_world[i]
			_rope_hand0[i] = hw if _anim_on and hw != Vector3.ZERO\
			else (sh[i] as Vector3) + Vector3.DOWN * 0.1
		_rope_arm = 0 if (sh[0] as Vector3).distance_squared_to(rope_grab_at)\
		<= (sh[1] as Vector3).distance_squared_to(rope_grab_at) else 1
	var arm: = _rope_arm
	var other: = 1 - arm
	var t: = rope_grab_t
	var at: = rope_grab_at + Vector3.UP * 0.05
	var hold: = chest + Vector3.UP * 0.2
	var side_a: Vector3 = (sh[arm] as Vector3) - chest
	side_a.y = 0.0
	side_a = side_a.normalized() * 0.06 if side_a.length_squared() > 1e-06 else across * 0.06
	var g: = [Vector3.INF, Vector3.INF]
	var reach: = rope_grab.x
	if t < reach:
		g[arm] = (_rope_hand0[arm] as Vector3).lerp(at, _rope_smooth(t / reach))
	elif t < reach + 0.15:
		g[arm] = at
	else:
		var k: = _rope_smooth((t - reach - 0.15) / maxf(rope_grab.y - reach - 0.15, 0.05))
		g[arm] = at.lerp(hold + side_a, k)
		if t > reach + 0.25:
			var k2: = _rope_smooth((t - reach - 0.25) / maxf(rope_grab.y - reach - 0.25, 0.05))
			g[other] = (_rope_hand0[other] as Vector3).lerp(hold - side_a, k2)
	if _pose.tow_upper <= 0.002:
		_pose.tow_grip[0] = g[0]
		_pose.tow_grip[1] = g[1]
	_pose.rope_grab_w = move_toward(_pose.rope_grab_w, 1.0, delta / 0.15)


static func _rope_smooth(x: float) -> float:
	var v: = clampf(x, 0.0, 1.0)
	return v * v * (3.0 - 2.0 * v)




func _rope_tow_grips() -> void :
	var g: = rope_hands_at()
	var to: = rope_by.rope_grip() - g
	to.y = 0.0
	var dir: = to.normalized() if to.length_squared() > 0.0001 else Vector3.FORWARD
	var across: = Vector3( - dir.z, 0.0, dir.x)
	var sh: = shoulder_points()
	var t0: = g - dir * 0.05 + across * 0.05
	var t1: = g + dir * 0.06 - across * 0.05

	if (sh[0] as Vector3).distance_squared_to(t0) + (sh[1] as Vector3).distance_squared_to(t1)\
	> (sh[0] as Vector3).distance_squared_to(t1) + (sh[1] as Vector3).distance_squared_to(t0):
		var sw: = t0
		t0 = t1
		t1 = sw
	_pose.tow_grip[0] = t0
	_pose.tow_grip[1] = t1
	_pose.tow_heave = rope_by.rope_heave()





func _push_rope(delta: float) -> void :
	var w: = rope_w if _rope_tree_ok else 0.0
	if _rope_tree_ok and (w > 0.0 or _rope_set.x > 0.0):
		for i in 2:
			var key: = ROPE_TAKE.key_at(rope_k0 if i == 0 else rope_k1)
			if key == "":
				continue
			var c: = ROPE_TAKE.take(key)
			if c == null:
				continue
			if _ract_clip[i] != c.baked:
				_ract_clip[i] = c.baked
				(_ract_node[i] as AnimationNodeAnimation).animation = \
				StringName("robot/" + String(c.baked))
			_tree.set(ROPE_SEEK[i], c.time_at(rope_p0 if i == 0 else rope_p1))
		if rope_x != _rope_set.y:
			_rope_set.y = rope_x
			_tree.set(&"parameters/rab/blend_amount", rope_x)
		if w != _rope_set.x:
			_rope_set.x = w
			_tree.set(&"parameters/rmix/blend_amount", w)
	_pose.rope_w = w
	_pose.rope_hands = w
	_push_rope_grab(delta)




func _rope_line_keep() -> void :
	if rope_line != null and not is_instance_valid(rope_line):
		rope_line = null
	if rope_line == null and rope_act != 0 and rope_lead == null and rope_to != null\
	and game != null and ROPE_TAKE.enabled:
		var line: = ROPE_LINE.new()
		line.lead = self
		rope_line = line
		game.add_child(line)



const TOW_TRAIL: = 1.0



const TOW_LIFT: = 0.36



const TOW_G: = 13.0

const TOW_PELVIS_SPRING: = 3.0


const TOW_REST: = 0.06
const TOW_REST_MAX: = 2.5




enum RagHold{NONE, TOW, SETTLE, PARK, FADE}
var rag_hold: = RagHold.NONE
var _rag_t: = 0.0
var _rag_fade: = 0.4
var _rag_park_at: = Vector3.ZERO

var _rag_sh0: = PackedVector3Array()



var _tow_join = null
var _rag_last_at: = Vector3.INF


var _rise_clip: RiseAnim.Clip = null
var _rise_phase: = 0.0
var _rise_take: = 0.0


var _rise_from_pos: = Vector3.ZERO
var _rise_yaw: = 0.0
var _settle_t: = 0.0



var _rig_rise_wait: = false
var _rise_hold: = -1.0




const RIG_RISE_WAIT: = 0.25
const THROW_RISE_FADE: = {"hard": 0.55, "quick": 0.7}
const THROW_RISE_HOLD: = {"hard": 0.1, "quick": 0.5}











var helped_by: Soldier = null
var hand_up_to: Soldier = null
var hand_up_t: = -1.0
var _up_due: = false
var _held_arm: = 0
var _lie_pts: = PackedVector3Array()
var _lie_on: = false
var _lie_more: = 0.0
var _help_wait: = 0.0
var _seek_t: = 0.0
var _up_wait: = 0.0



var _shake_pt: = -1
var _shake_at: = Vector3.INF


var _hand_up_said: = false
var _hand_up_acked: = false
var _hand_up_w: = 0.0
var _let_go_t: = -1.0



var _hand_up_side: = -1


var _hand_up_reach: = 0.0











var revive_due: = false
var _revive_due_t: = 0.0


const REVIVE_COME_ROUND: = 0.35

var _revive_snap_asked: = false

static var revive_debug: = UserArgs.args.has("--revivedebug")

var last_rise_key: = ""


var limp_w: = 0.0
var limp_leg: = -1
var _limp_t: = 0.0
var _limp_hold: = 0.0
var _limp_ease: = 0.0



const LIMP_TAKE: = preload("res://scripts/units/limp_take.gd")
var _limp_tree_ok: = false
var _limp_take_w: = 0.0
var _limp_take_set: = 0.0
var _limp_pace_set: = -1.0
var _limp_mirror_set: = -1
var _limp_leg_drawn: = -1
var limp_hurry: = 0.0
var _limp_hurry_hold: = 0.0
var _limp_refused: = false





var hit_limp: = 0.0
var hit_limp_leg: = -1
var _hit_limp_w: = 0.0


var _wound_still_t: = 0.0

var _pace_warped: = false

var _hurt_clear_due: = false



var _revive_hang: = 0.0
const REVIVE_HANG_OUT: = 0.7
var _dust_t: = 0.0




var _pivot_h: = 0.0




var stagger: = 0.0
var stagger_t: = 0.0


var _stagger_phase: = 0.0


var _daze_turn: = 0.0
var _daze_pace: = 1.0




const BLAST_SURVIVAL: = 0.65
const BLAST_SPARED_HP: = 11.0




static var spare_once_on: = not UserArgs.args.has("--oldsparetwice")



const SPARED_POWER: = 7.4
const SPARED_LIFT: = 1.34


const FLIGHT_G: = 26.0









const FLIGHT_SLACK: = 0.6
const FLIGHT_MAX: = 3.6




























const FLING_GRENADE: = 1.0
const FLING_ROCKET: = 1.35
const FLING_SHELL: = 1.75
const FLING_ARTILLERY: = 2.25



const FLING_BOMB: = 2.7



const FLING_CHANCE: = 0.3
const FLING_CHANCE_POW: = 0.7


const FLING_MIN_POWER: = 4.6



const FLING_LIFT: = 9.6
const FLING_LIFT_POW: = 0.9



const FLING_OUT: = 0.55



const FLING_G: = 21.0
const FLING_G_POW: = 0.35






const FLING_SPIN: = 1.25
const FLING_SPIN_POW: = 0.3
const FLING_TILT: = 0.42
const FLING_TWIST: = 2.6
const FLING_SPIN_DRAG: = 0.55


const FLING_POWER_POW: = 0.35


const FLING_HEADROOM: = 4.5










static func fling_headroom(fling: float) -> float:
	var f: = maxf(fling, 0.05)
	var up: = FLING_LIFT * pow(f, FLING_LIFT_POW)
	var g: = FLING_G / pow(f, FLING_G_POW)
	return maxf(FLING_HEADROOM, up * up / (2.0 * g) + 0.5)




const ROLL_DROP_FLOOR: = 1.3



static var fling_on: = true
static var fling_always: = false
































const KNOCK_OUT: = 0.5
const KNOCK_UP: = 0.3
const KNOCK_G: = 18.0
const KNOCK_SPIN: = 0.75


const KNOCK_VEER: = 0.22
const KNOCK_TILT: = 0.35
const KNOCK_TWIST: = 1.6


const KNOCK_SKID_KEEP: = 0.6
const KNOCK_SKID: = 5.0


const KNOCK_SHOVE_LEAN: = 0.26

var _knock_small: = false





static func knocks(fling: float) -> bool:
	return fling >= FLING_GRENADE - 0.01\
	and fling <= FLING_ROCKET + 0.01



static func _deal(deal: int, k: int) -> float:
	return float((deal >> (k * 10)) & 1023) / 511.5 - 1.0





static func fling_for(kind: int) -> float:
	match kind:
		ExplosionFX.Kind.ROCKET:
			return FLING_ROCKET
		ExplosionFX.Kind.SHELL, ExplosionFX.Kind.VEHICLE:
			return FLING_SHELL
		ExplosionFX.Kind.BOMB, ExplosionFX.Kind.BOMB_SMALL, \
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			return FLING_ARTILLERY
		ExplosionFX.Kind.AIR_BOMB:
			return FLING_BOMB
	return FLING_GRENADE

var _flight_g: = FLIGHT_G
var blast_high: = false


var _launch_y: = 0.0




const ROLL_TIME: = Vector2(1.05, 1.55)
const ROLL_FRICTION: = 1.35







static var old_roll: = UserArgs.args.has("--oldroll")
const ROLL_FLOOR: = 2.6
const ROLL_FLOOR_OLD: = 4.6
const ROLL_TOP: = 8.0
const ROLL_TOP_OLD: = 11.0
const ROLL_DECAY: = 2.2
const ROLL_PIVOT: = 0.26
const FLIGHT_PIVOT: = 0.92
const ROLL_STOP: = 0.65





const ROLL_CALM: = 1.15
const ROLL_MIN: = 0.34
const RISE_TIME: = 1.15

const STAGGER_TIME: = 5.6



const STAGGER_AFTER: = 4.2
const STAGGER_SLOW: = 0.34
const STAGGER_SPREAD: = 3.2






const RAGDOLL_FADE_IN: = 0.085
const RAGDOLL_FADE_OUT: = 0.42



const RAGDOLL_SPIN: = 1.35





var carried_crate: Node3D = null
var carry_blend: = 0.0


var crouch_amount: = 0.0
var crouch_target: = 0.0
var lean_amount: = 0.0
var lean_target: = 0.0
var lean_axis: = Vector3.ZERO






var flinch_amount: = 0.0
var flinch_from: = Vector3.ZERO
var _flinch_peak: = 0.0
var _flinch_t: = 0.0



const FLINCH_ATTACK: = 0.055
const FLINCH_HOLD: = 0.06
const FLINCH_RELEASE: = 0.42



const FLINCH_REFRACTORY: = 0.22
var _flinch_lock: = 0.0










var _hit_j: = Vector3.ZERO
var _hit_jv: = Vector3.ZERO
var _hit_b: = Vector3.ZERO
var _hit_bv: = Vector3.ZERO



var _hit_jd: = Vector3.ZERO
var _hit_bd: = Vector3.ZERO



var _hit_run: = 0.0



var _hurt_gait_due: = false













var _duck_t: = -1.0


var _duck_env: = 0.0


var _duck_power: = 0.0

var _duck_side: = 0


var _duck_arm: = 0.0


var _duck_rate: = 1.0
var _duck_delay: = 0.0


var _duck_hold: = 0.0
var _duck_rise: = 0.0



var _duck_seq: = 0



static var duck_take_on: = not UserArgs.args.has("--noducktake")


const DUCK_MIN: = 0.3


const DUCK_HOLD: = Vector2(0.12, 0.6)
const DUCK_RISE: = Vector2(0.55, 0.95)

const DUCK_REDUCK: = 0.22



const DUCK_FIRE_AT: = 0.35


const DUCK_ARM_AT: = 0.5




const SIGN_TAKE: = preload("res://scripts/units/sign_take.gd")
var sign_extra: = false
var sign_cut: = false
var sign_count: = 0
var sign_shown_at: = -100.0


var sign_busy: = 0.0

var sign_kind: = SoldierPose.Sign.NONE
var sign_at: = Vector3.ZERO
var sign_directed: = false
var _sign_t: = 0.0
var _sign_len: = 0.0
var _sign_blend: = 0.0






const HIGH_FIVE_REACH: = 1.45
const HIGH_FIVE_SIDE: = 0.3
const HIGH_FIVE_UP: = 1.72

const SIGN_TIME: = {
	SoldierPose.Sign.ENEMY_AHEAD: 1.55, 
	SoldierPose.Sign.SUPPRESS: 1.35, 
	SoldierPose.Sign.FLANK_LEFT: 1.2, 
	SoldierPose.Sign.FLANK_RIGHT: 1.5, 
	SoldierPose.Sign.MOVE_UP: 1.4, 
	SoldierPose.Sign.HALT: 1.1, 
	SoldierPose.Sign.GET_DOWN: 1.3, 
	SoldierPose.Sign.RALLY: 1.6, 
	SoldierPose.Sign.COVER_ME: 1.35, 
	SoldierPose.Sign.LISTEN: 1.2, 
	SoldierPose.Sign.AMMO: 1.25, 
	SoldierPose.Sign.CASUALTY: 1.2, 
	SoldierPose.Sign.WEDGE: 1.3, 
	SoldierPose.Sign.HIGH_FIVE: 1.45, 
}





var run_style: = SoldierPose.RunStyle.TIGHT
var style_blend: = 0.0





var crawling: = false
var crawl_to: = Vector3.ZERO
var crawl_blend: = 0.0
var _crawl_phase: = 0.0

const CRAWL_ARRIVE: = 0.55





const CRAWL_TURN_RATE: = deg_to_rad(24.0)
const CRAWL_TURN_EASE: = 3.2



const CRAWL_MOVE_ARC: = deg_to_rad(62.0)

const CRAWL_RESERVE: = 0.3

















const CRAWL_STROKE: = 0.4
const CRAWL_STROKE_LOW: = 0.6

const CRAWL_RATE: = Vector2(0.95, 1.45)


const CRAWL_PULL_FROM: = 0.35


const CRAWL_GLIDE: = 0.18


const CRAWL_LAME: = 0.72


const CRAWL_REST_LEN: = Vector2(1.1, 2.6)



const CRAWL_CHEST_ALONG: = 1.15


const CRAWL_WALL_AHEAD: = 0.62
var crawl_rest: = 0.0
var _crawl_resting: = 0.0
var _crawl_strokes: = 0
var _crawl_rest_every: = 4


var crawl_bad_leg: = -1


var crawl_roll: = 0.0
var _crawl_roll_t: = -1.0
var _crawl_leg_dealt: = false
const CRAWL_ROLL_TIME: = 0.8




const CRAWL_WAIT: = Vector2(5.0, 10.0)
var crawl_wait: = 0.0


var frag_down: = false
const FRAG_LIE_MORE: = 8.0






var prone: ProneBody = null


var _pact_node: Array[AnimationNodeAnimation] = [null, null]
var _pact_clip: Array[StringName] = [&"", &""]
var _prone_tree_ok: = false


var prone_phase: = 0
var prone_tree: = 0.0
var prone_clip: = 0
var prone_clip_t: = 0.0
var prone_fade: = 0
var prone_fade_t: = 0.0
var prone_slot: = 0
var prone_xf: = 1.0
var prone_w: = 0.0
var prone_lean: = 0.0
var prone_low: = 0.0
var prone_hug: = 0.0

var _prone_aim_draw: = 0.0




const PRONE_SPREAD: = 0.6

const PRONE_SETTLE: = 0.7


const PRONE_EYE_H: = 0.4
const PRONE_EYE_FWD: = 0.7
const PRONE_CHEST_H: = 0.24
const PRONE_CHEST_FWD: = 0.4


const RECLINE_EYE_H: = 0.62
const RECLINE_EYE_FWD: = -0.3
const RECLINE_CHEST_H: = 0.4
const RECLINE_CHEST_FWD: = -0.18

const PRONE_CAP_R: = 0.21
const PRONE_CAP_LEN: = 1.72
const PRONE_CAP_Z: = 0.1


const PRONE_LEAN_SLIDE: = 0.32
var _prone_cap_on: = false


var _prone_fall: = false

var _recline_fall: = false


var _laid_fall: = false

var _take_laid: = false



var _from_prone: = false


var _prone_lay: = 0


const PRONE_FREEZE_MAX: = 1.4
var _prone_frozen_t: = 0.0


static var prone_throw_on: = not UserArgs.args.has("--oldpronethrow")
const PRONE_THROW_FADE: = 0.35
static var prone_throw_fades: = 0








const PRONE_BLAST: = 0.3
const PRONE_BLAST_OLD: = 0.45
static var old_prone_blast: = UserArgs.args.has("--oldproneblast")
const PRONE_KNOCK: = 0.45
const PRONE_KNOCK_FROM: = 0.62


func blast_share() -> float:
	if prone != null and prone.low > 0.0:
		return lerpf(1.0, PRONE_BLAST_OLD if old_prone_blast else PRONE_BLAST, prone.low)
	return 1.0


func knock_floor() -> float:
	return PRONE_KNOCK_FROM if prone != null and prone.lying() else 0.12


func knock_scale() -> float:
	return PRONE_KNOCK if prone != null and prone.lying() else 1.0













var salvage_mags: = 0
var salvage_nades: = 0



var salvage_cls: SoldierClass = null




var salvaging: = false
var salvage_from: Soldier = null
var _salvage_t: = 0.0
var salvage_blend: = 0.0

const SALVAGE_TIME: = 1.3
const SALVAGE_GRASP: = 0.55


const SALVAGE_REACH: = 2.1












var digging: = false
var dig_at: = Vector3.ZERO
var dig_phase: = 0.0
var dig_blend: = 0.0




const DIG_CYCLE: = 1.45


const DIG_THROW_AT: = 0.62

const DIG_SPREAD: = 0.16





const SPADE_BLADE: = 0.25
const SPADE_HAFT: = 0.8

var _dig_spade: Node3D = null
var _dig_rate: = 1.0











var seated: = false
var seat_blend: = 0.0


const PAD_W: = 0.24
const PAD_H: = 0.11
var _controller: Node3D = null


var path: PackedVector3Array = PackedVector3Array()
var path_index: = 0


var dk_act: RefCounted = null
var dk_gen: = 0





var bw_on: FobHouse = null
var bw_lip: FobHouse = null
var bw_owed: Array = []
var bw_gen: = 0


var stairs = null



var stair_hold: = Vector3.INF


var stair_hold_until: = 0
var move_speed: = RUN_SPEED













var suppress_gain: = 1.0



var line_gain: = 1.0





















var station_at: = Vector3.INF

var station_vel: = Vector3.ZERO







const STATION_DEADBAND: = 0.12



const STATION_GAIN: = 3.2



const STATION_CORRECT_MAX: = 2.1


var terrain_scale: = 1.0
var desired_facing: = Vector3.FORWARD
var _planar_velocity: = Vector3.ZERO


var _yaw_rate: = 0.0



static var motion_pose_on: = not UserArgs.args.has("--nomotionpose")
var _kin_v: = Vector3.ZERO
var _kin_yaw: = 0.0
var _kin_acc: = Vector3.ZERO
var _kin_w: = 0.0
var _kin_ready: = false
var _crouch_draw: = 0.0
var _crouch_draw_v: = 0.0
var _lean_draw: = 0.0
var _lean_draw_v: = 0.0
var _aim_draw_v: = 0.0




var _draw_ready: = false



const KIN_SMOOTH: = 10.0


const KIN_ACC_MAX: = 20.0
const KIN_W_MAX: = 14.0



const ACC_LEAN: = deg_to_rad(1.35)
const ACC_LEAN_FWD: = deg_to_rad(9.0)
const ACC_LEAN_BACK: = deg_to_rad(9.0)


const BANK_LEAN: = deg_to_rad(1.35)
const BANK_MAX: = deg_to_rad(11.0)


const LEAD_TIME: = 0.18
const LEAD_MAX: = deg_to_rad(32.0)




const STEP_TURN_GAIN: = 0.14
const STEP_TURN_MAX: = 1.05
const STEP_TURN_BELOW: = 0.9






const LOCO_DIR_W: = 8.4



const LOCO_DIR_SLIP: = 0.35




const STANCE_DRAW_W: = 22.0

const AIM_DRAW_UP: = 16.0
const AIM_DRAW_DOWN: = 11.0



const AIM_DRAW_UP_TEMPO: = 10.5
const AIM_DRAW_DOWN_TEMPO: = 8.0




const AIM_SLEW_W: = 10.5



const AIM_SWING_BASE: = 0.22
const AIM_SWING_PER_RAD: = 0.3
const AIM_SWING_RAISE: = 0.22

const AIM_SWING_MIN: = deg_to_rad(15.0)

const SPRING_REST: = 0.0001




var _route_dir: = Vector3.ZERO




var _travel_face_frame: = -1000000





var route_goal: = Vector3.INF




var route_serial: = 0






var wall_press_t: = 0.0



var spot_veto: = PackedVector3Array()
var spot_veto_at: = Vector3.ZERO
var spot_veto_until: = 0



var spot_ticks: = 0
var spot_legs: = 0



var spot_faces: = PackedVector3Array()









const ORBIT_NEAR: = 1.2
const ORBIT_COS: = 0.85







const ORBIT_GIVE_UP: = 2.0
const ORBIT_SPEED: = 0.8
var _orbit_key: = -1
var _orbit_t: = 0.0
static var orbit_skips: = 0
static var circle_guard_on: = not UserArgs.args.has("--nocircleguard")

static var look_ahead_on: = not UserArgs.args.has("--nolookahead")



const IDLE_PHYSICS_REFRESH: = 0.4
var _idle_slide_t: = 0.0













const MASS_MOVE_SLIDE_REFRESH: = 0.16
const MASS_SEPARATION_REFRESH: = 0.18














const MASS_CROWD_PUSH: = 0.9


const MASS_STUCK_SOLVE: = 1.0
const MASS_STUCK_PROBE: = 0.25
const MASS_STUCK_M: = 0.05



























const HULL_AVOID: = 1.15







const HULL_LOOK: = 3.4








const HULL_REPEL: = 1.6
const HULL_TANGENT: = 2.1



const TIE: = 0.12





static var hull_avoid: = true



















var _avoid_hull: = 0
var _avoid_dir: = Vector3.ZERO
















const AVOID_RESCAN: = 0.18
var _avoid_scan_t: = 0.0
var _avoid_near: Array = []
var _move_slide_t: = 0.0
var _separation_t: = 0.0
var _mass_probe_t: = 0.0
var _mass_probe_pos: = Vector3.ZERO
var _mass_force_solve: = 0.0
var _separation_cached: = Vector3.ZERO








enum CoverEntry{NONE, ARMED, PREP, SLIDE, SETTLE, WALL, TAKE}



const COVER_SLIDE_PLAYTEST_FORCE: = true










static var slide_force: = COVER_SLIDE_PLAYTEST_FORCE and UserArgs.args.has("--alwaysslide")


const SLIDE_UNDER_FIRE: = 0.2
const COVER_SLIDE_CHANCE: = 1.0
const COVER_SLIDE_TRIGGER_MIN: = 0.72
const COVER_SLIDE_TRIGGER_MAX: = 3.25
const COVER_SLIDE_AUTO_RUNUP: = 1.2
const COVER_SLIDE_MIN_SPEED: = RUN_SPEED * 0.5
const COVER_SLIDE_MIN_ALIGNMENT: = 0.35
const COVER_SLIDE_PREP_TIME: = 0.16
const COVER_SLIDE_TIME: = 0.62
const COVER_SLIDE_SETTLE_TIME: = 0.26
const COVER_SLIDE_SETTLE_LIMIT: = 0.56
const COVER_SLIDE_ARRIVE: = 0.34
const COVER_SLIDE_SUCCESS: = 0.52
const COVER_SLIDE_CAP_HEIGHT: = 0.84
const COVER_SLIDE_CAP_Y: = 0.42
const COVER_STAND_CAP_HEIGHT: = 1.72
const COVER_STAND_CAP_Y: = 0.86
const COVER_SLIDE_DUST_STEP: = 0.24



const COVER_SLIDE_ACT_TIME: = COVER_SLIDE_PREP_TIME + COVER_SLIDE_TIME\
+ COVER_SLIDE_SETTLE_TIME





















const COVER_SLIDE_TAKE_SHARE: = 0.5





static var slide_take_share: = COVER_SLIDE_TAKE_SHARE

const COVER_SLIDE_TAKE_SALT: = 104729




const COVER_SLIDE_BLEND: = 0.11







const COVER_SLIDE_BLEND_TEMPO: = 0.25










const COVER_SLIDE_TAKE_RATE: = 1.6

var cover_entry: = CoverEntry.NONE
var cover_entry_point: CoverPoint = null
var _cover_entry_phase: = 0.0
var _cover_entry_t: = 0.0
var _cover_entry_runup: = 0.0
var _cover_entry_last_pos: = Vector3.INF
var _cover_entry_dir: = Vector3.FORWARD
var _cover_entry_speed: = 0.0
var _cover_entry_serial: = 0
var _cover_entry_selected: = false
var _cover_entry_side: = 1.0
var _cover_entry_stuck_t: = 0.0
var _cover_entry_dust_acc: = 0.0
var _cover_entry_scrape_acc: = 0.0

var _cover_entry_clip: SlideAnim.Clip = null


var _cover_entry_take: = 0.0










enum TrenchTraverse{NONE, JUMP_IN, CLIMB_OUT, CLIMB_DOWN}
const TRENCH_JUMP_TIME: = 0.66
const TRENCH_CLIMB_TIME: = 1.08
var trench_traverse: = TrenchTraverse.NONE
var trench_traverse_phase: = 0.0
var trench_traverse_crest: = Vector3.INF


const TRENCH_CLIMB: = preload("res://scripts/units/trench_climb_body.gd")
var climb_crest: = Vector3.INF
var climb_ground: = 0.0
var climb_wait_frame: = -1
var climb_wait_n: = 0

var climb_seen: = false
var climb_t0: = 0.0



const TRENCH_DROP: = preload("res://scripts/units/trench_drop_take.gd")
var drop_wait_frame: = -1000
var drop_wait_since: = 0
var drop_wait_best: = INF






















static var tow_lip_on: = not UserArgs.args.has("--notowlip")




var lip_refused: = false


const TOW_SLIDE: = 0.7

const TOW_PIT_NEAR: = 2.6

const TOW_EDGE: = 0.5



const TOW_HAUL_SPEED: = 1.0
const TOW_HAUL_TIME: = 1.6

var _tow_haul: = 0.0



const TOW_PULL_IN: = 1.1









enum Ladder{NONE, WAIT, UP, DOWN}
var ladder: = Ladder.NONE

var _lad_tower: Node = null
var _lad_up: = true

var ladder_phase: = 0.0


var ladder_line: = {}
const LADDER_RATE: = 1.35
const LADDER_STEP_TIME: = 0.7
const LADDER_APPROACH: = 0.35



var _lad_peek: = 0.0


const LADDER_PEEK_EYES: = 1.42
var _lad_t: = 0.0
var _lad_dur: = 0.0
var _lad_from: = Vector3.ZERO
var _lad_foot: = Vector3.ZERO
var _lad_top: = Vector3.ZERO
var _lad_head: = Vector3.ZERO
var _lad_dir: = Vector3.FORWARD












static var hatch_nade_on: = not UserArgs.args.has("--nohatchnade")


const HATCH_NADE_HOLD: = Grenade.FUSE + 1.6

const HATCH_NADE_FOOT_R: = 4.0


const HATCH_NADE_FRIEND_R: = 9.0


var throw_hatch: Node = null

var _hatch_nade: Node = null
var _hatch_nade_t: = 0.0

var hatch_nades: = 0



var _hatch_mask: = 0
var _hatch_shut_asked: = false



var hatch_breach: Node = null
var _hatch_tossed: = false

var _hatch_crouch: = 0.0
var _trench_t: = 0.0
var _trench_from: = Vector3.ZERO
var _trench_to: = Vector3.ZERO
var _trench_dir: = Vector3.FORWARD



var _trench_loco0: = Vector2.ZERO
var _trench_gait0: = 0.0

var _land_crouch: = 0.0

var _bank_lift: = 0.0

static var _no_bank_lift: = -1



const BANK_RISE: = 9.0
const BANK_SETTLE: = 5.0













var in_melee: = false
var _melee_clip: MeleeAnim.Clip = null
var _melee_phase: = 0.0
var _melee_prev: MeleeAnim.Clip = null
var _melee_prev_phase: = 0.0
var _melee_blend: = 1.0
var _melee_w: = 0.0



var _melee_want: = Vector3.INF
var _melee_face: = Vector3.INF


var _melee_hold: = 0
var _melee_hand: = -1



var _knife: Node3D = null












const MELEE_RECOVER: = 0.26
const MELEE_REGRIP: = 0.32

var _melee_recover: = 0.0



var _melee_regrip: = 1.0
var _had_melee_take: = false

var _puppet_hold: = -1









func melee_begin() -> void :
	if in_melee:
		return
	in_melee = true
	_melee_recover = 0.0
	_melee_w = 0.0
	_melee_blend = 1.0
	_melee_want = Vector3.INF
	_melee_face = Vector3.INF
	halt()
	stop_aiming()
	crouch_target = 0.0
	lean_target = 0.0
	_planar_velocity = Vector3.ZERO


	_show_weapon(false)


	if MeleeAnim.rifle_melee_on and _pose != null and _pose.rifle_node != null\
	and is_instance_valid(_pose.rifle_node):
		_pose.rifle_node.visible = true




func melee_end() -> void :
	if not in_melee:
		return
	in_melee = false
	_melee_want = Vector3.INF
	_melee_face = Vector3.INF


	if dead and _melee_recover > 0.0:
		return



	if not dead and not downed and _melee_clip != null\
	and _melee_w > 0.002 and is_inside_tree():
		_melee_recover = MELEE_RECOVER
		_melee_prev = null
		_melee_blend = 1.0
		return
	_drop_melee_take()




func _drop_melee_take() -> void :
	_melee_recover = 0.0
	_melee_hold = MeleeAnim.Hold.NONE
	_melee_hand = -1
	if _knife != null and is_instance_valid(_knife):
		_knife.visible = false
	_melee_clip = null
	_melee_prev = null
	_melee_w = 0.0
	_melee_phase = 0.0
	_melee_blend = 1.0
	if not dead:
		_show_weapon(true)








func _advance_melee_recover(delta: float) -> void :
	if _melee_recover <= 0.0:
		return
	if in_melee or (downed and not dead) or _melee_clip == null:
		if not in_melee:
			_drop_melee_take()
		return
	if dead:
		if body_fall == null or not body_fall.capturing():
			_melee_recover = maxf(0.0, _melee_recover - delta)
	else:
		_melee_recover = maxf(0.0, _melee_recover - delta)
		_melee_phase = minf(1.0, _melee_phase
			+ delta * (Melee.RATE_TEMPO if BodyTempo.joins_on else Melee.RATE)
			/ maxf(_melee_clip.length, 0.05))
	var k: = _melee_recover / MELEE_RECOVER
	_melee_w = k * k * (3.0 - 2.0 * k)
	if _melee_recover <= 0.0:
		_drop_melee_take()




func _show_weapon(v: bool) -> void :




	for n in [
			_pose.rifle_node if _pose != null else null, 
			_pose.rpg_node if _pose != null else null, 
			_pistol]:
		if n != null and is_instance_valid(n):
			n.visible = v









func melee_hold(kind: int, hand: int) -> void :
	_melee_hold = kind
	_melee_hand = hand
	var want_rifle: bool = kind == MeleeAnim.Hold.RIFLE
	var want_knife: bool = kind == MeleeAnim.Hold.KNIFE
	if want_knife and _knife == null:
		_make_knife()
	if _knife != null and is_instance_valid(_knife):
		_knife.visible = want_knife
	if _pose != null and _pose.rifle_node != null and is_instance_valid(_pose.rifle_node):
		_pose.rifle_node.visible = want_rifle or MeleeAnim.rifle_melee_on
	if _pose != null and _pose.rpg_node != null and is_instance_valid(_pose.rpg_node):


		_pose.rpg_node.visible = false












func _make_knife() -> void :
	if _knife != null or _skel == null:
		return
	var u: = 1.0 / MODEL_SCALE
	var root: = Node3D.new()
	root.name = "Knife"

	var grip: = MeshInstance3D.new()
	grip.mesh = _shared_box(Vector3(0.028, 0.03, 0.095) * u)
	grip.material_override = _shared_mat("knife_grip", Color(0.13, 0.13, 0.14), 0.0, 0.85)
	grip.position = Vector3(0, 0, -0.03) * u

	var guard: = MeshInstance3D.new()
	guard.mesh = _shared_box(Vector3(0.07, 0.016, 0.014) * u)
	guard.material_override = _shared_mat("knife_guard", Color(0.31, 0.32, 0.33), 0.6, 0.4)
	guard.position = Vector3(0, 0, 0.02) * u




	var blade: = MeshInstance3D.new()






	blade.mesh = _shared_box(Vector3(0.03, 0.009, 0.19) * u)
	blade.material_override = _gun_metal("knife_blade", Color(0.78, 0.8, 0.82), 0.9, 0.12)
	blade.position = Vector3(0, 0, 0.122) * u

	for n in [grip, guard, blade]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(n)
	root.visible = false



	_skel.add_child(root)
	_knife = root
	if _pose != null:
		_pose.knife_node = root




func melee_pose(clip, phase: float, prev, prev_phase: float, 
		blend: float, weight: float) -> void :
	_melee_clip = clip
	_melee_phase = phase
	_melee_prev = prev
	_melee_prev_phase = prev_phase
	_melee_blend = blend
	_melee_w = weight



func melee_move(want: Vector3, face: Vector3, _delta: float) -> void :
	_melee_want = want
	_melee_face = face













func melee_die(killer: Node) -> void :
	if dead or (SandboxTest.on and SandboxTest.guarded(self)):
		return



	_show_weapon(false)
	_go_down(killer)
	_die()
	if _melee_clip != null:
		_melee_recover = MELEE_RECOVER
		_melee_prev = null
		_melee_blend = 1.0












func _advance_melee(delta: float) -> bool:
	if not in_melee:
		return false

	if _melee_face != Vector3.INF and _melee_face.length_squared() > 0.0001:
		desired_facing = _melee_face
		_advance_facing(delta, true)

	var step: = Vector3.ZERO
	if _melee_want != Vector3.INF:
		step = _melee_want - global_position
		step.y = 0.0
	velocity.x = step.x / maxf(delta, 0.001)
	velocity.z = step.z / maxf(delta, 0.001)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()



	_planar_velocity = Vector3.ZERO
	_advance_stance(delta)
	_push_to_animation(delta)
	return true















var surrendered: = false

var cuffed: = false



var captor: Soldier = null
var guarding: Soldier = null



var penned: = false




var _sur_clock: = 0.0



var _sur_w: = 0.0
var _cuff_w: = 0.0


var _rag: MeshInstance3D = null
var _dropped: Node3D = null




const SURRENDER_RISE: = 3.4
const CUFF_BLEND: = 1.6

const RAG_SIZE: = Vector2(0.4, 0.3)
const RAG_LIFT: = 0.05





static var _sur_clips: = {}
static var _sur_built: = false
static var _rag_mat: ShaderMaterial = null


static func surrender_clips() -> Dictionary:
	if not _sur_built:
		_sur_built = true
		_sur_clips = SurrenderAnim.build()
	return _sur_clips










func surrender_now() -> void :
	if surrendered or dead or downed:
		return




	if prone != null and prone.active():
		prone.get_up(0.35, false)
	surrendered = true
	cuffed = false
	_sur_clock = 0.0
	halt()
	stop_aiming()
	stop_dig()
	if crawling:
		stop_crawl()
	release_hands()
	crouch_target = 0.0
	set_lean(Vector3.ZERO, 0.0)
	blind_fire = false
	set_brace(Vector3.ZERO, false)
	set_weapon_mount(false)
	reloading = false
	clear_jam()
	_planar_velocity = Vector3.ZERO
	_show_weapon(false)
	_drop_weapon()
	_raise_rag()
	_set_captive_idle(true)
	surrender_clips()
	if game:
		game.on_sound(self, global_position, Game.Sfx.BOUNCE)





func cuff_now() -> void :
	if not surrendered or cuffed:
		return
	cuffed = true

	if not net_puppet:
		Veterancy.credit_capture(game, captor, self)
	if _rag != null and is_instance_valid(_rag):
		_rag.visible = false
	if game:
		game.on_sound(self, global_position, Game.Sfx.RELOAD)






func release_captivity(rearm: bool) -> void :
	surrendered = false
	cuffed = false
	captor = null
	penned = false
	if _rag != null and is_instance_valid(_rag):
		_rag.visible = false
	if _dropped != null and is_instance_valid(_dropped):
		_dropped.queue_free()
	_dropped = null
	_set_captive_idle(false)
	if rearm and not dead:
		_show_weapon(true)




func _advance_captivity(delta: float) -> void :
	if not surrendered and _sur_w <= 0.0 and _cuff_w <= 0.0:
		return
	var up: = 1.0 if surrendered and not cuffed else 0.0
	var tied: = 1.0 if cuffed else 0.0
	_sur_w = move_toward(_sur_w, up, delta * SURRENDER_RISE)
	_cuff_w = move_toward(_cuff_w, tied, delta * CUFF_BLEND)
	if surrendered:
		_sur_clock += delta
	_place_rag()












func _set_captive_idle(on: bool) -> void :
	if _loco == null or _anims == null or _idle_point < 0:
		return
	if on and not _captive_idle and _anims.has_animation(CAPTIVE_IDLE):
		_captive_idle = true
		_loco.set_blend_point_node(_idle_point, _clip(CAPTIVE_IDLE))
	elif not on and _captive_idle:
		_captive_idle = false
		_loco.set_blend_point_node(_idle_point, 
			_clip(_idle_now()))













func _set_glass_idle(on: bool) -> void :
	_glass_idle = on
	if _loco == null or _anims == null or _idle_point < 0:
		return

	if _idle_clip == CAPTIVE_IDLE:
		return
	if _captive_idle or _guard_idle:
		return
	if not _anims.has_animation(CAPTIVE_IDLE):
		return
	_loco.set_blend_point_node(_idle_point, _clip(_idle_now()))




func _idle_now() -> String:
	if _glass_idle and _anims != null and _anims.has_animation(CAPTIVE_IDLE):
		return CAPTIVE_IDLE
	return _idle_clip



func surrender_weight() -> float:
	return _sur_w


func bound_weight() -> float:
	return _cuff_w






const PLAIN_COPY: = preload("res://scripts/units/plain_copy.gd")












func _drop_weapon() -> void :
	if game == null or _pose == null or _pose.rifle_node == null\
	or not is_instance_valid(_pose.rifle_node):
		return


	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena):
		arena = get_parent()
	if arena == null:
		return
	if _dropped != null and is_instance_valid(_dropped):
		_dropped.queue_free()
	var prop: Node3D = PLAIN_COPY.of(_pose.rifle_node as Node3D)
	if prop == null:
		return
	prop.name = "DroppedWeapon"
	prop.visible = true
	arena.add_child(prop)
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD
	var right: = Vector3.UP.cross(fwd).normalized()


	var bore: = right.rotated(Vector3.UP, randf_range(-0.55, 0.55))
	var b: = Basis(Vector3.UP, bore.cross(Vector3.UP), bore).scaled(
		Vector3.ONE * MODEL_SCALE)
	var at: = global_position + fwd * 0.62 - bore * 0.2
	at.y = global_position.y + 0.04
	prop.global_transform = Transform3D(b, at)
	_dropped = prop






func _raise_rag() -> void :
	if _rag == null or not is_instance_valid(_rag):
		if _rag_mat == null:
			var src: = StructureMat.flag(0, Color(0.94, 0.93, 0.89))
			_rag_mat = src.duplicate() as ShaderMaterial
			_rag_mat.set_shader_parameter("team_col", Color(0.94, 0.93, 0.89))
			_rag_mat.set_shader_parameter("band", 0.0)
			_rag_mat.set_shader_parameter("amp", 0.07)
			_rag_mat.set_shader_parameter("waves", 1.2)
			_rag_mat.set_shader_parameter("speed", 5.2)
			_rag_mat.set_shader_parameter("wear", 0.25)
		_rag = MeshInstance3D.new()
		_rag.name = "WhiteRag"
		_rag.mesh = ShapedMesh.flag_cloth(8, 5)
		_rag.material_override = _rag_mat
		_rag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


		_rag.top_level = true
		_rag.custom_aabb = AABB(Vector3(-0.3, -0.3, -0.6), Vector3(1.6, 1.6, 1.2))
		add_child(_rag)
	_rag.visible = true
	_place_rag()






func _place_rag() -> void :
	if _rag == null or not is_instance_valid(_rag) or not _rag.visible:
		return
	if _pose == null or not _anim_on:
		return
	var hand: Vector3 = _pose.hand_world[1]
	if hand == Vector3.ZERO:
		hand = global_position + Vector3.UP * 2.0
	var right: = global_transform.basis.x
	right.y = 0.0
	right = right.normalized() if right.length_squared() > 0.0001 else Vector3.RIGHT
	var back: = right.cross(Vector3.UP)
	var b: = Basis(right * RAG_SIZE.x, Vector3.UP * RAG_SIZE.y, back)
	_rag.global_transform = Transform3D(b, 
		hand + Vector3.UP * (RAG_LIFT - RAG_SIZE.y * 0.5))









var dive_clip: DiveAnim.Clip = null
var dive_phase: = 0.0
var dive_weight: = 0.0
var _dive_t: = 0.0
var _dive_len: = 0.0
var _dive_from: = Vector3.ZERO
var _dive_dir: = Vector3.ZERO
var _dive_marked: = false
var _dive_cool: = 0.0

var _dive_dodge: = false

var _dive_dir_seen: = false









static var dive_stale_on: bool = not UserArgs.args.has("--olddivecarry")



var _tick_n: = 0
var _dive_tick: = -1


const DIVE_STALE_TICKS: = 2

const DIVE_CATCH_K: = 3.0


static var drone_dodges: = 0





var dives: = 0











static var _dive_seq: Array[int] = [0, 0]

static var _dive_offer: = 0




const DIVE_COOL: = 2.6

















const DIVE_WHEEL: = 20
const DIVE_DECLINE_AT: Array[int] = [3, 9, 15]







const DIVE_DECLINE_LOCK: = 2.2










const DIVE_RAMP_T: = 0.26
const DIVE_RAMP_MAX: = 0.3

































enum Vault{NONE, APPROACH, CROSS}


const VAULT_MAX_DEPTH: = 2.9



const VAULT_HOP_DEPTH: = 1.05




const VAULT_LOOK: = 22.0



const VAULT_LOOKAHEAD: = 4

































const VAULT_DETOUR: = 1.1
const VAULT_DETOUR_MIN: = 0.9












const VAULT_AT_MARK: = 0.06
const VAULT_APPROACH_MAX: = 12.0




const VAULT_APPROACH_LIMIT: = 4.5


const VAULT_PRESS_GIVE_UP: = 0.4
const VAULT_PRESS_COOL: = 6.0
static var vault_press_cancels: = 0
const VAULT_MIN_SPEED: = WALK_SPEED * 0.55

const VAULT_PROBE_EVERY: = 0.33



const VAULT_COOLDOWN: = 1.7





const VAULT_HIP_MARGIN: = 0.26



const VAULT_LIFT_MAX: = 0.6








const VAULT_RATE: = 1.0







const VAULT_STANDOFF_MIN: = 0.58
const VAULT_STANDOFF_MAX: = 1.2




const VAULT_PLANT_CATCH: = 0.5




const VAULT_BLEND: = 0.16


const VAULT_STANDOFF: = 0.55
var vault_state: = Vault.NONE
var vault_phase: = 0.0




var vault_plant: = Vector3.INF


var vault_hand: = -1



var vault_deep: = 0.0


var _vault_clip: VaultAnim.Clip = null



var _vault_extra: = 0.0



var _vault_mid: = Vector3.ZERO


var _vault_span: = 0.0
var _vault_t: = 0.0
var _vault_len: = 0.0
var _vault_from: = Vector3.ZERO
var _vault_to: = Vector3.ZERO
var _vault_dir: = Vector3.FORWARD
var _vault_top: = 0.0
var _vault_entry_speed: = 0.0
var _vault_box: = -1


var _vault_log: Dictionary = {}



var _vault_goal: = -1
var _vault_goal_at: = Vector3.INF
var _vault_probe_t: = 0.0
var _vault_approach_t: = 0.0
var _vault_cool: = 0.0






var _vault_start: = Vector3.INF
const VAULT_START_R: = 1.6







static var vault_enabled: = true



var vaults_done: = 0


var aim_point: = Vector3.ZERO
var aiming: = false
var _fire_cd: = 0.0
var _reload_t: = 0.0
var _rounds_out: = 0
var _aim_settle: = 0.0

var brain: Node = null




var carrier: Vehicle = null



var on_hull: = false














const RIDE_SETTLE: = 3.4





enum Ride{NONE, SEAT, KNEEL, ROPE, STAND}
var ride_pose: = Ride.NONE



var ride_clip: RideAnim.Clip = null
var ride_phase: = 0.0
var ride_weight: = 0.0


var ride_seat_blend: = 0.0
var ride_kneel_blend: = 0.0
var ride_rope_blend: = 0.0




var drone_op: Node = null



var mortar_team: Node = null


var atgm_team: Node = null

var recon_team: Node = null


var recon_round: = false


var recon_zero: = 100.0


var mark_line: = Vector3.ZERO
var mark_ms: = 0
var mark_asked_ms: = 0


var recon_hidden: = false









enum StretcherRole{NONE, SIDE, FRONT, REAR, BACK, LOAD, FOLD}



var evac_job: Object = null

var evac_claim: Object = null
var stretcher: Stretcher = null
var stretcher_role: int = StretcherRole.NONE
var stretcher_blend: = 0.0




var load_target: Soldier = null
var load_along: = 0.0


var barrow: Barrow = null
var barrow_blend: = 0.0
var _barrow_drawn: Barrow = null


var carry2: RefCounted = null


var post_steady: = 1.0

var on_stretcher: Stretcher = null
var on_bed_blend: = 0.0
var _bed_hid_rifle: = false
var _stretcher_drawn: Stretcher = null


var ghost_at: = Vector3.INF
var ghost_speed: = 1.2



var net_puppet: = false


var net_on_floor: = true


var net_cid: = -1
var net_xf: = Transform3D.IDENTITY


var net_shift: = 0
var net_msec: = false



var net_variety: = {}

var _variety_v: = 0
var game: Node = null













var _game_full: = -1

var _model: Node3D
var _cap: CollisionShape3D
var _fall: Node3D
var _ring_col: = Color.WHITE























var selected: = false:
	set(v):
		selected = v
		if _ring != null:
			_ring.visible = v and blast_state != Blast.FLIGHT

var _writhe_phase: = 0.0
var _skel: Skeleton3D
var _tree: AnimationTree
var _pose: SoldierPose
var _ring: MeshInstance3D
var _contact: MeshInstance3D
var _muzzle: Marker3D
var _pack_nodes: Array[MeshInstance3D] = []
var _radio: MeshInstance3D = null
var _radio_nodes: Array[MeshInstance3D] = []
var _cadence: = 1.0
var _gait_phase: = 0.0


func setup(model_scene: PackedScene, anims: AnimationLibrary, in_team: int, in_game: Node, 
		in_class: SoldierClass = null) -> void :
	team = in_team





	if look == 0 and model_scene != null:
		look = maxi(0, Faction.look_of(Game.faction_of(team), model_scene.resource_path))
	game = in_game
	if in_class != null:
		cls = in_class
	ammo = cls.mag_size
	spare_mags = cls.mags
	grenades = cls.grenades
	kit_nades = cls.kit_extra()
	rockets = cls.rockets
	collision_layer = LAYER_SOLDIER
	collision_mask = BODY_MASK
	floor_snap_length = 0.4


	var motion_phase: = float(get_instance_id() % 31) / 31.0
	_move_slide_t = MASS_MOVE_SLIDE_REFRESH * motion_phase
	_separation_t = MASS_SEPARATION_REFRESH * motion_phase

	var cap: = CollisionShape3D.new()
	var cs: = CapsuleShape3D.new()
	cs.radius = 0.38
	cs.height = 1.72
	cap.shape = cs
	cap.position = Vector3(0, 0.86, 0)
	add_child(cap)
	_cap = cap



	_fall = Node3D.new()
	_fall.name = "Fall"
	add_child(_fall)

	_model = model_scene.instantiate()
	_model.scale = Vector3.ONE * MODEL_SCALE



	_model.rotation.y = PI
	_fall.add_child(_model)
	_writhe_phase = randf() * TAU

	_skel = _find_class(_model, "Skeleton3D") as Skeleton3D
	_take_ladder(model_scene.resource_path)
	var ap: = _find_class(_model, "AnimationPlayer") as AnimationPlayer





	if ap == null:
		ap = AnimationPlayer.new()
		ap.name = "AnimationPlayer"
		_model.add_child(ap)

	_tint()
	_build_anim_tree(ap, anims)

	_pose = SoldierPose.new()
	_pose.name = "Pose"
	_pose.run_style = run_style
	_pose.bipod_weapon = cls.has_bipod



	var faction: = Game.faction_of(team)
	_pose.recoil_gain = cls.recoil * Faction.recoil(faction)


	_pose.carry_out = Faction.kit_val(faction, "carry_out", 0.0, look)
	_pose.aim_out = Faction.kit_val(faction, "aim_out", 0.0, look)

	_pose.lean_gain = Faction.kit_val(faction, "lean", 1.0, look)
	_crate_out = Faction.kit_val(faction, "crate_out", CRATE_BACK_OUT, look)
	aim_spread = Faction.aim_spread(faction)
	jam_rate = Faction.jam(faction)
	_skel.add_child(_pose)


	PlateSwing.attach(_skel)



	if _prone_tree_ok and ProneAnim.ready():
		prone = ProneBody.new(self)
		_pose.prone_heavy = cls.has_bipod

	if _wall_tree_ok and WALL_TAKE.ready():
		wall_body = WALL_BODY.new(self)


	if _ktake_ok:
		cover_body = COVER_BODY.new(self)



















	_skel.modifier_callback_mode_process = \
	Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_PHYSICS




	_make_rifle()
	_publish_muzzle()
	_make_launcher()
	_make_pistol()
	_make_kit()
	_make_ribbons()


	GHILLIE.dress(self, model_scene.resource_path)

	_make_ring()
	_make_contact_shadow()
	_make_screen_notifier()
	_collect_skin()
	_measure_feet()
	_anim_phase = randi() & 7
	if diag_silent:
		_diag_silence(self)


	BloodWarm.seen(game, self)




	if first_pose_on and _tree != null:
		_tree.advance(0.0)




static var first_pose_on: = not UserArgs.args.has("--nofirstpose")


















static var _tint_cache: = {}















static var _prop_mats: = {}
static var _prop_meshes: = {}






static func clear_shared_cache() -> void :
	_tint_cache.clear()
	_retape_cache.clear()
	_prop_mats.clear()
	_prop_meshes.clear()
	_tape_albedos.clear()


static func _shared_mat(key: String, col: Color, metallic: float, 
		rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = _prop_mats.get(key)
	if m == null:
		m = StandardMaterial3D.new()
		m.albedo_color = col
		m.metallic = metallic
		m.roughness = rough
		_prop_mats[key] = m
	return m

















static func _gun_metal(key: String, col: Color, metallic: float, 
		rough: float) -> StandardMaterial3D:
	if not Game.USE_NEW_SOLDIER:
		return _shared_mat(key, col, metallic, rough)
	return _shared_mat(key + "_field", Color(0.25, 0.25, 0.2), 
		metallic * 0.35, rough * 1.25)


static func _shared_box(size: Vector3) -> BoxMesh:
	var key: = "box%v" % size
	var m: BoxMesh = _prop_meshes.get(key)
	if m == null:
		m = BoxMesh.new()
		m.size = size
		_prop_meshes[key] = m
	return m


static func _shared_cyl(top: float, bottom: float, h: float) -> CylinderMesh:
	var key: = "cyl%.4f,%.4f,%.4f" % [top, bottom, h]
	var m: CylinderMesh = _prop_meshes.get(key)
	if m == null:
		m = CylinderMesh.new()
		m.top_radius = top
		m.bottom_radius = bottom
		m.height = h
		_prop_meshes[key] = m
	return m






static func _whip_mesh() -> ArrayMesh:
	var m: ArrayMesh = _prop_meshes.get("whip")
	if m != null:
		return m
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RINGS: = 8
	const SIDES: = 6

	var rows: Array = [Vector3(0.0, 0.011, 0.0), Vector3(0.045, 0.011, 0.0)]
	for i in RINGS - 2:
		var u: = float(i) / float(RINGS - 3)
		rows.append(Vector3(0.045 + u * (WHIP_LEN - 0.045), 
			lerpf(WHIP_R0, WHIP_R1, u), - WHIP_BOW * u * u))
	var ring_pts: Array = []
	for r in rows:
		var row: = r as Vector3
		var pts: = PackedVector3Array()
		for k in SIDES:
			var a: = TAU * float(k) / float(SIDES)
			pts.append(Vector3(cos(a) * row.y, row.x, row.z + sin(a) * row.y))
		ring_pts.append(pts)
	for i in ring_pts.size() - 1:
		var lo: PackedVector3Array = ring_pts[i]
		var hi: PackedVector3Array = ring_pts[i + 1]
		for k in SIDES:
			var k2: = (k + 1) % SIDES

			for v in [lo[k], hi[k2], hi[k], lo[k], lo[k2], hi[k2]]:
				st.add_vertex(v)

	var top: PackedVector3Array = ring_pts[ring_pts.size() - 1]
	var tip: = Vector3(0.0, WHIP_LEN + 0.004, - WHIP_BOW)
	for k in SIDES:
		st.add_vertex(top[k])
		st.add_vertex(top[(k + 1) % SIDES])
		st.add_vertex(tip)
	st.generate_normals()
	m = st.commit()
	_prop_meshes["whip"] = m
	return m


static func _shared_capsule(r: float, h: float) -> CapsuleMesh:
	var key: = "cap%.4f,%.4f" % [r, h]
	var m: CapsuleMesh = _prop_meshes.get(key)
	if m == null:
		m = CapsuleMesh.new()
		m.radius = r
		m.height = h
		_prop_meshes[key] = m
	return m



const POSE_BOUNDS: = AABB(Vector3(-2.4, -1.0, -2.4), Vector3(4.8, 4.0, 4.8))

func _tint() -> void :
	var body_col: Color = Game.TEAM_BODY[team]
	var accent: Color = Game.TEAM_ACCENT[team]
	var uniform: = _uniform_textures(_model)



	var faction: = Game.faction_of(team)
	var own_kit: = Faction.own_kit(faction, look)

	var tape: = Faction.tape_mask(faction, look)


	tape = PlayerColour.mask(faction, look, tape)
	tape = RoyaleTape.mask(faction, look, tape)
	var tape_col: = RoyaleTape.colour(team, PlayerColour.tape(team, force, Faction.cloth_colour(faction, team)))

	var winter: = _winter_swap(faction)
	for mi in _all_meshes(_model):



		mi.custom_aabb = POSE_BOUNDS





		if Game.USE_NEW_SOLDIER and not Quality.is_compat() and not Quality.slots_short():
			mi.set_instance_shader_parameter(&"camo_offset", randf())
		for s in mi.mesh.get_surface_count():
			var src: Material = mi.mesh.surface_get_material(s)
			if src is not BaseMaterial3D:
				continue
			var tex: = (src as BaseMaterial3D).albedo_texture
			var camo: = tex != null and uniform.has(tex.get_instance_id())



			var plain: = cls != null and cls.plain_kit

			var wtex: Texture2D = winter[1] if not winter.is_empty() and tex != null\
			and tex.resource_path == winter[0] else null
			var key: = [team, src.get_instance_id(), plain, own_kit, 
				wtex.get_instance_id() if wtex != null else 0, tape_col.to_html()]
			var m: Material = _tint_cache.get(key)
			if m == null:
				if own_kit:
					m = _plain_material(src as BaseMaterial3D, 
						Faction.is_skin(faction, src.resource_name), wtex)
					if tape != "":
						_paint_tape(m as BaseMaterial3D, tape, tape_col)
				else:
					m = _camo_material(src as BaseMaterial3D, plain) if camo\
					else _team_material(src as BaseMaterial3D, body_col, accent)
				_tint_cache[key] = m
			mi.set_surface_override_material(s, m)
	_tinted = true
	_tape_was = tape_col



var _tinted: = false
var _tape_was: = Color(0, 0, 0, 0)

static var _retape_cache: = {}




func _retape() -> void :
	if _model == null or not is_instance_valid(_model):
		return
	var faction: = Game.faction_of(team)
	var col: = RoyaleTape.colour(team, PlayerColour.tape(team, force, Faction.cloth_colour(faction, team)))
	if col.is_equal_approx(_tape_was):
		return
	_tape_was = col
	var html: = col.to_html()
	for mi in _all_meshes(_model):
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var m: = mi.get_surface_override_material(s) as BaseMaterial3D
			if m == null or not m.detail_enabled or m.detail_mask == null:
				continue
			var key: = [m.get_instance_id(), html]
			var m2: BaseMaterial3D = _retape_cache.get(key)
			if m2 == null:
				m2 = m.duplicate()
				_paint_tape(m2, m.detail_mask.resource_path, col)
				_retape_cache[key] = m2
			mi.set_surface_override_material(s, m2)





func _team_material(src: BaseMaterial3D, body_col: Color, 
		accent: Color) -> BaseMaterial3D:
	var m: BaseMaterial3D = src.duplicate()
	if src.resource_name.contains("Visor"):
		m.albedo_color = accent
		m.emission_enabled = true
		m.emission = accent
		m.emission_energy_multiplier = 1.2
		return m
	if not Game.USE_NEW_SOLDIER:
		m.albedo_color = Color.WHITE.lerp(body_col, 0.5)
		return m











	m.albedo_color = SKIN_CAST
	return m




const SKIN_CAST: = Color(0.84, 0.76, 0.7)














const KIT_CAST: = Color(1.0, 0.97, 0.93)
















func _plain_material(src: BaseMaterial3D, skin: = false, 
		winter: Texture2D = null) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_texture = winter if winter != null else src.albedo_texture



	m.albedo_color = src.albedo_color * SKIN_CAST if src.albedo_texture == null\
	else (SKIN_CAST if skin else KIT_CAST)
	m.roughness = 0.78
	m.metallic = 0.0
	m.cull_mode = BaseMaterial3D.CULL_BACK
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m









func _winter_swap(faction: int) -> Array:


	if SpecialForces.making:
		return []
	if not (Game.winter or Game.grass) or (cls != null and cls.plain_kit):
		return []
	if winter_kit < 0 and not net_puppet:
		winter_kit = Faction.winter_for_name(faction, look, String(name))
	return Faction.winter_swap(faction, look, winter_kit)














const TAPE_COVER: = 0.9
static var _tape_albedos: = {}

static func _paint_tape(m: BaseMaterial3D, mask: String, col: Color) -> void :
	var key: = col.to_html()
	var tex: ImageTexture = _tape_albedos.get(key)
	if tex == null:
		var img: = Image.create_empty(4, 4, false, Image.FORMAT_RGBA8)
		img.fill(Color(col, TAPE_COVER))
		tex = ImageTexture.create_from_image(img)
		_tape_albedos[key] = tex
	m.detail_enabled = true
	m.detail_mask = load(mask)
	m.detail_albedo = tex
	m.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	m.detail_uv_layer = BaseMaterial3D.DETAIL_UV_1
















func _camo_material(src: BaseMaterial3D, plain: = false) -> ShaderMaterial:
	var m: = ShaderMaterial.new()

	m.shader = preload("res://shaders/soldier_camo_shared.gdshader") if Quality.slots_short()\
	else preload("res://shaders/soldier_camo.gdshader")
	m.set_shader_parameter(&"albedo_tex", src.albedo_texture)
	var nrm: = src.get_texture(BaseMaterial3D.TEXTURE_NORMAL)
	m.set_shader_parameter(&"use_normal", nrm != null)
	if nrm != null:
		m.set_shader_parameter(&"normal_tex", nrm)



	var sets: Array = Game.TEAM_CAMO_SNOW if Game.winter else Game.TEAM_CAMO
	var pal: Dictionary = sets[team % sets.size()]
	if plain:


		pal = CREW_KIT[team % CREW_KIT.size()]
	m.set_shader_parameter(&"camo_base", pal.base)
	m.set_shader_parameter(&"camo_blotch", pal.blotch)
	m.set_shader_parameter(&"camo_dark", pal.dark)
	m.set_shader_parameter(&"camo_light", pal.light)
	return m







const CREW_KIT: = [
	{"base": Color(0.24, 0.26, 0.2), "blotch": Color(0.22, 0.24, 0.18), 
		"dark": Color(0.17, 0.18, 0.14), "light": Color(0.27, 0.29, 0.23)}, 
	{"base": Color(0.16, 0.16, 0.17), "blotch": Color(0.15, 0.15, 0.16), 
		"dark": Color(0.11, 0.11, 0.12), "light": Color(0.19, 0.19, 0.2)}, 
	{"base": Color(0.26, 0.27, 0.27), "blotch": Color(0.24, 0.25, 0.25), 
		"dark": Color(0.18, 0.19, 0.19), "light": Color(0.29, 0.3, 0.3)}, 
	{"base": Color(0.28, 0.24, 0.19), "blotch": Color(0.26, 0.22, 0.17), 
		"dark": Color(0.19, 0.16, 0.13), "light": Color(0.31, 0.27, 0.22)}, 
]






















static func _uniform_textures(model: Node) -> Dictionary:
	var out: = {}
	if not Game.USE_NEW_SOLDIER:
		return out
	var body: MeshInstance3D = null
	var best: = -1.0
	for mi: MeshInstance3D in _all_meshes(model):
		var v: float = mi.mesh.get_aabb().get_volume()
		if v > best:
			best = v
			body = mi
	if body == null:
		return out
	for s in body.mesh.get_surface_count():
		var src: = body.mesh.surface_get_material(s)
		if src is BaseMaterial3D and (src as BaseMaterial3D).albedo_texture != null:
			out[(src as BaseMaterial3D).albedo_texture.get_instance_id()] = true
	return out
































var _anim_on: = true




var lod_stride: = 1
var lod_turn: = true
var _lod_acc: = 0.0


var _coasted: = false


var _lod_turn_frame: = 0




var lod_drawn: = false
var _lod_anim_paid: = 0.0
var _clip_stride: = 1
var _lod_n: = 0
var _lod_k: = 1


var hull_close_frame: = -1


var grenade_near_frame: = -1






static var diag_no_anim: = false
static var diag_no_pose: = false



static var diag_silent: = false



static var defer_anim: = true






static var push_dedupe: = not UserArgs.args.has("--oldanimpush")
var _dmix_set: = -1.0
var _loco_set: = Vector2.ZERO
var _loco_set_ok: = false
var _pmix_set: = -1.0





static var tick_fold: = not UserArgs.args.has("--oldtickfold")



static var push_count: = 0
static var tick_count: = 0





static var _lod_key_frame: = -1
static var _lod_key_px: = -1.0
static var _lod_key_preset: = -1
static var _lod_key_men: = -1
static var _lod_kit: = false
static var _lod_shadow: = false
static var _lod_stride: = 1

var _anim_deferred: = false
var _anim_mode_set: = false

var _clip_due: = false
var _pose_due: = false
var _pose_accum: = 0.0



var _push_due: = false
var _push_accum: = 0.0


var _pose_owed_ticks: = 0



static var frame_pose_on: = not UserArgs.args.has("--noframepose")
static var frame_pose_all: = UserArgs.args.has("--frameposeall")

var frame_posed: = false


static var input_skip_fix_on: = not UserArgs.args.has("--oldinputskip")
const INPUT_SKIP_MOST: = 0.08


var pose_serial: = 0
var pose_clock: = 0.0
var _screen: VisibleOnScreenNotifier3D = null

















var _detail: Array[Node3D] = []


var _skin: Array[GeometryInstance3D] = []
var _detail_on: = true
var _casts_shadow: = true




static var far_men_on: bool = not SpeedSwitch.old("farmen")


static var far_men_all: bool = UserArgs.args.has("--farmen") or OS.get_environment("DEFILADE_FARMEN").strip_edges() == "1"


static var far_men_live: = false

var _far_shown: = false





const FAR_OUT: = preload("res://scripts/units/far_out.gd")
static var far_out_live: = false
static var far_out_bias: = 1.0
static var far_out_px: = 15.0
var _far_out_skin: Array[GeometryInstance3D] = []
var _far_out_shown: = false







static var kit_far_on: bool = not SpeedSwitch.old("kitfar")
var _kit_far_shown: = false



var _anim_phase: = 0

var _walk_variant: = 0



var _jog_clip: = ""






var _run_clip: = ""
var _idle_clip: = ""


var _loco: AnimationNodeBlendSpace2D = null
var _jog_point: = -1
var _hurt_gait: = false


var _walk_point: = -1
var _idle_point: = -1



var _escort_point: = -1



var _guard_point: = -1
var _guard_idle: = false








var carrying: = false

var _captive_idle: = false

var _glass_idle: = false

var _anims: AnimationLibrary = null


var _gait_per_m: = 1.68



var _anim_accum: = 0.0
var _pose_input_accum: = 0.0














var chest_pt: = Vector3.ZERO
var eye_pt: = Vector3.ZERO





func _cache_points() -> void :
	chest_pt = chest_position()
	eye_pt = eye_position()



var _corpse_settled: = false



const CORPSE_SETTLE_TIME: = 2.5
var _dead_t: = 0.0
















static func _lod_enabled() -> bool:
	return DisplayServer.get_name() != "headless"


func _make_screen_notifier() -> void :
	if not _lod_enabled():
		return
	_screen = VisibleOnScreenNotifier3D.new()



	_screen.aabb = POSE_BOUNDS
	add_child(_screen)







func _collect_skin() -> void :
	var stack: Array[Node] = [_model]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			_skin.append(n)


			if far_out_live and (n != _body or _far_out_rungs()):
				FAR_OUT.dress(n as MeshInstance3D, _far_out_skin)
		for c in n.get_children():
			stack.append(c)






func _far_out_rungs() -> bool:
	if _body == null or _ladder.is_empty():
		return true
	var cut: Array = FAR_OUT.rungs(_ladder, FAR_OUT.drawn_scale(_body))
	if cut.size() != _ladder.size():
		return false
	_ladder = cut
	return true





func _take_ladder(rig: String) -> void :
	if _skel == null:
		return
	var rungs: Array = []
	for g in Veterancy.GRADES:
		var mi: = _skel.get_node_or_null("Body" if g == 0 else "Body%d" % g) as MeshInstance3D
		if mi == null:
			break
		rungs.append(mi)
	if rungs.size() < 2:
		return
	if not _ladders.has(rig):
		_ladders[rig] = rungs.map( func(mi: MeshInstance3D) -> Mesh: return mi.mesh)
	_ladder = _ladders[rig]
	_body = rungs[0]
	for mi: MeshInstance3D in rungs.slice(1):
		_skel.remove_child(mi)
		mi.free()






func wear_rank(g: int) -> void :
	if _body == null or not rank_kit_on:
		return
	g = clampi(g, 0, _ladder.size() - 1)
	if g == _worn:
		return
	_worn = g
	var b: = blood as BloodBody
	var bled: = b != null and b.drawn
	if bled:
		b.draw_off()
	var mat: = _body.get_surface_override_material(0)

	_body.mesh = HELMET_OFF.worn(self, _ladder[g])
	_body.set_surface_override_material(0, mat)
	if bled:
		b.draw_on()
		b.push()
	_fit_kit(g)







func _fit_kit(g: int) -> void :
	var f: = Game.faction_of(team)
	_pose.carry_out = Faction.kit_val(f, "carry_out", 0.0, look, g)
	_pose.aim_out = Faction.kit_val(f, "aim_out", 0.0, look, g)
	_pose.lean_gain = Faction.kit_val(f, "lean", 1.0, look, g)
	_crate_out = Faction.kit_val(f, "crate_out", CRATE_BACK_OUT, look, g)
	var back: = Faction.kit_val(f, "pack_back", -0.2, look, g)
	var d: = back - _back
	_back = back
	_pose.back_rig = maxf(0.0, - back - 0.016) * MODEL_SCALE
	if _rpg != null:
		_pose.rpg_slung_pos.z += d
	for n in [_rocket_holder, _rpg_sling]:
		if is_instance_valid(n) and (n as Node).has_meta(&"kit_rest"):
			var rest: Transform3D = n.get_meta(&"kit_rest")
			rest.origin.z += d
			n.set_meta(&"kit_rest", rest)
			if n != _rpg_sling:
				n.remove_meta(&"kit_back")










func _mark_detail(n: Node3D) -> void :
	n.visible = _detail_on
	_detail.append(n)






func _lod_answers(px: float) -> void :
	var frame: = Engine.get_physics_frames()
	var men: = _roster()
	var preset: int = game.quality.preset
	if frame == _lod_key_frame and px == _lod_key_px and preset == _lod_key_preset\
	and men == _lod_key_men:
		return
	_lod_key_frame = frame
	_lod_key_px = px
	_lod_key_preset = preset
	_lod_key_men = men
	_lod_kit = game.quality.kit_visible(px)
	_lod_shadow = game.quality.casts_shadow(px)
	_lod_stride = game.quality.pose_stride(px, men)


func _update_range_lod(px: float) -> void :
	if game == null or game.quality == null:
		return
	var want_detail: bool
	var want_shadow: bool
	if tick_fold:
		_lod_answers(px)
		want_detail = _lod_kit
		want_shadow = _lod_shadow
	else:
		want_detail = game.quality.kit_visible(px)
		want_shadow = game.quality.casts_shadow(px)
	if want_detail != _detail_on:
		_detail_on = want_detail
		for n in _detail:
			if is_instance_valid(n) and n != _rocket_holder:
				n.visible = want_detail




	if _rocket_holder != null and is_instance_valid(_rocket_holder):
		var carried: = _detail_on and not surrendered
		if carried != _carrier_shown:
			_carrier_shown = carried
			_rocket_holder.visible = carried



	if _rpg_sling != null and _pose != null:
		var sling: = _detail_on and _pose.rpg_sling_want
		if sling != _sling_shown:
			_sling_shown = sling
			_rpg_sling.visible = sling







	if far_men_live or _far_shown:
		var want_far: bool = far_men_live and px < Quality.FAR_MAN_PX
		if want_far != _far_shown:
			_far_shown = want_far
			var fb: float = game.quality.far_man_bias() if want_far else 1.0
			for m in _skin:
				if is_instance_valid(m):
					m.lod_bias = fb


	if far_men_live:
		_far_out_shown = false
	elif far_out_live or _far_out_shown:
		var want_out: bool = far_out_live and px < far_out_px
		if want_out != _far_out_shown:
			_far_out_shown = want_out
			var ob: float = far_out_bias if want_out else 1.0
			for fo in _far_out_skin:
				if is_instance_valid(fo):
					fo.lod_bias = ob

	if kit_far_on or _kit_far_shown:
		var want_kit: bool = kit_far_on and far_out_live and not far_men_live and px < far_out_px
		if want_kit != _kit_far_shown:
			_kit_far_shown = want_kit
			var kb: = 0.0 if want_kit else 1.0
			for m in _skin:

				if not is_instance_valid(m):
					continue
				var kmi: = m as MeshInstance3D
				if kmi != null and kmi.skin == null:
					kmi.lod_bias = kb
	if want_shadow != _casts_shadow:
		_casts_shadow = want_shadow
		var mode: = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if want_shadow\
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for m in _skin:
			if is_instance_valid(m):
				m.cast_shadow = mode



func _update_anim_lod(delta: float) -> void :
	if dead:
		_dead_t += delta




		if not _corpse_settled and _dead_t >= CORPSE_SETTLE_TIME\
		and carrier == null\
		and shot_fall == ShotFall.NONE and not blast_helpless() and not rig_posed\
		and rag_hold != RagHold.TOW and rag_hold != RagHold.SETTLE\
		and (_fall_tween == null or not _fall_tween.is_running()):







			if _pose != null and not _pose.bake_ready:
				_pose.request_bake()
			else:
				_corpse_settled = true

				Blood.corpse(self)

	var px: float = game.soldier_px if game != null else 100.0
	_update_range_lod(px)


	var want: = _screen == null or (_screen.is_on_screen() and is_visible_in_tree())
	if _corpse_settled:
		want = false
	if throwing:
		want = true
	elif BodyTempo.joins_on and _throw_w > 0.0 and not (dead or downed):



		want = true
	if being_dragged and is_instance_valid(rescue_holder) and rescue_holder._anim_on:
		want = true


	if on_stretcher != null and is_instance_valid(on_stretcher)\
	and on_stretcher.any_holder_drawn():
		want = true
	if stretcher != null and is_instance_valid(stretcher)\
	and stretcher_role != StretcherRole.NONE and stretcher.party_drawn(self):
		want = true
	if diag_no_anim:
		want = false

	if want != _anim_on:
		_anim_on = want


		if TickCrew.phase and not old_anim_switch:
			TickCrew.note(_anim_switch.bind(want, delta))
		else:
			_anim_switch(want, delta)
		if not want:


			_anim_accum = 0.0
			_pose_accum = 0.0
			_clip_due = false
			_pose_due = false
			_push_due = false
			_push_accum = 0.0




			if _corpse_settled:
				_freeze_pose()

	if skel_early_on and not _anim_mode_set and _tree != null and _full_game():
		_anim_mode_decide()
	if not _anim_on or _tree == null:
		return
	if diag_no_pose and _pose != null and _pose.active:
		_pose.active = false
	if not _anim_mode_set:
		_anim_mode_decide()





	if _anim_deferred and _pose_due:
		_pose_owed_ticks += 1
		if _pose_owed_ticks >= 2 and not frame_posed:
			_serve_pose_now(true)
			game.count_tick_fallback(&"anim")












	var anim_dt: = delta
	if _lod_anim_paid > 0.0:
		anim_dt = maxf(delta - _lod_anim_paid, 0.0)
		_lod_anim_paid = 0.0
	_anim_accum += anim_dt
	var stride: = 1
	if game != null and game.quality != null:
		if tick_fold:
			_lod_answers(px)
			stride = _lod_stride
		else:
			stride = game.quality.pose_stride(px, _roster())





	var fz = game.get(&"far_anim_zoom") if game != null else null
	var far_zoom: float = float(fz) if fz != null else 0.0
	if far_zoom > 0.0 and game.camera != null:
		var cam_zoom: float = game.camera.size
		if cam_zoom >= far_zoom * 1.5:
			stride = maxi(stride, 3)
		elif cam_zoom >= far_zoom:
			stride = maxi(stride, 2)


















	_clip_stride = stride
	if _anim_deferred:



		_pose_due = true
		_pose_accum += anim_dt
		if rig_posed:
			_anim_accum = 0.0
		elif stride <= 1 or (Engine.get_physics_frames() + _anim_phase) % stride == 0:
			_clip_due = true
		return
	if rig_posed:
		_anim_accum = 0.0
		return
	if stride > 1 and (Engine.get_physics_frames() + _anim_phase) % stride != 0:
		return


	var _tt: int = game._prof_begin() if _full_game() else 0
	_tree.advance(_anim_accum)
	if _full_game():
		game._prof_end(&"tree", _tt)
	_anim_accum = 0.0





















static var old_anim_switch: bool = UserArgs.args.has("--oldanimswitch")







func _anim_switch(want: bool, delta: float) -> void :

	if want != _anim_on:
		return
	if _tree != null:
		_tree.active = want
	if _pose != null:
		_pose.active = want
	if want and _tree != null:


		_push_to_animation(delta, true)
		_tree.advance(0.0)




		if _anim_deferred and _skel != null:
			_skel.advance(0.0)















static var skel_early_on: bool = not SpeedSwitch.old("skelmode")



func _anim_mode_decide() -> void :
	_anim_mode_set = true
	_anim_deferred = defer_anim and _full_game()\
	and game.cfg.mode != MatchConfig.Mode.STUDIO
	if _anim_deferred and _skel != null:

		if TickCrew.phase and not old_anim_switch:
			TickCrew.note(_skel_manual)
		else:
			_skel_manual()




func _skel_manual() -> void :
	if _skel != null:
		_skel.modifier_callback_mode_process = Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL





























func serve_animation(frame_ok: = true) -> bool:
	if not _anim_deferred or not _pose_due or not frame_ok:
		return false
	_serve_pose_now()
	return true



func _serve_pose_now(here: = false) -> void :
	_pose_due = false
	_pose_owed_ticks = 0

	if _tree == null or _skel == null or PerfLab.no_animation:
		_clip_due = false
		_push_due = false
		_anim_accum = 0.0
		_pose_accum = 0.0
		_push_accum = 0.0
		return
	if _push_due:
		_push_due = false
		_crew_split = not here and _crew_push_ok()
		var _at: int = game._prof_begin() if _full_game() else 0
		_push_to_animation(_push_accum, true)
		if _full_game():
			game._prof_end(&"anim", _at)
		_crew_split = false
		_push_accum = 0.0
	var clip: = -1.0
	if _clip_due:
		_clip_due = false


		if _anim_accum > 0.0:
			clip = _anim_accum
			pose_clock += _anim_accum
			_anim_accum = 0.0

	var dt: = maxf(_pose_accum, 0.0)
	_pose_accum = minf(_pose_accum, 0.0)
	pose_serial += 1


	if not here and (_crew_push or _crew_ok()):
		_crew_queue(clip, dt)
		return
	_pose_tail(clip, dt)





func _pose_tail(clip: float, dt: float) -> void :
	if clip >= 0.0:
		var _tt: int = game._prof_begin() if _full_game() else 0
		_tree.advance(clip)
		if _full_game():
			game._prof_end(&"tree", _tt)
	_skel.advance(dt)
	_skel_watch()













const SKEL_DRY: = 3
static var skel_watch_on: bool = not UserArgs.args.has("--noskelwatch")
static var skel_stuck: = 0
static var skel_kicks: = 0
var _skel_seen: = -1
var _skel_dry: = 0


func _skel_watch() -> void :


	if _pose == null or not _pose.active or TickCrew.phase or PoseCrew.passing:
		return
	var n: int = _pose.solves
	if n != _skel_seen:
		_skel_seen = n
		_skel_dry = 0
		return
	_skel_dry += 1
	if _skel_dry < SKEL_DRY:
		return
	if _skel_dry == SKEL_DRY:
		skel_stuck += 1
	if skel_watch_on:
		_skel_dry = 0
		skel_kicks += 1
		_skel.notify_deferred_thread_group(Skeleton3D.NOTIFICATION_UPDATE_SKELETON)





var pose_watchers: = 0

var crew_passes: = 0
var _crew_clip: = -1.0
var _crew_dt: = 0.0



var _crew_split: = false
var _crew_push: = false
var _crew_push_dt: = 0.0
var _crew_snap: = false
var _crew_left: = false

var crew_pushes: = 0







func _crew_push_ok() -> bool:
	if not PoseCrew.push_on or not PoseCrew.on or net_puppet or dead or downed or pose_watchers > 0\
	or _pose == null or rig_posed or (Net.role != Net.Role.OFF and not PoseCrew.mp_on):
		return false





	if global_position.y < - TrenchNet.DEPTH * 0.45:
		if crouch_body != null or CROUCH_TAKE.enabled:
			return false
	elif crouch_body != null and not (fall_pose_on and crouch_body.act == 0):
		return false


	if not _limp_tree_ok and not _limp_refused and limp_w > 0.0 and LIMP_TAKE.on():
		return false



	if RIFLE_LOCO_TAKE.enabled and RIFLE_LOCO_BODY.wants_main(self):
		return false



	if cqb_body != null and (cqb_body.act != CQB_BODY.Act.NONE or cqb_body._spliced):
		return false

	if hull_body != null:
		return false




	if global_position.y < -0.3:
		return false

	if (_ragdoll != null and not (fall_pose_on and not _ragdoll.active))\
	or rag_hold != RagHold.NONE or rescue_holder != null or rope_by != null\
	or hand_up_to != null or helped_by != null or _hand_up_w > 0.0 or rope_w > 0.0 or _rope_set.x > 0.0\
	or rope_grab_t >= 0.0 or ktake_w > 0.0 or wall_take_k > 0 or wall_take_w > 0.0\
	or trench_traverse != TrenchTraverse.NONE or ladder != Ladder.NONE or cover_entry != CoverEntry.NONE:
		return false
	if _melee_clip != null or _melee_w > 0.0 or _had_melee_take or _melee_recover > 0.0 or in_melee\
	or _sur_w > 0.0 or _cuff_w > 0.0 or surrendered or carrier != null or ride_pose != Ride.NONE\
	or ride_weight > 0.0 or _rise_clip != null or _rise_take > 0.0 or dive_weight > 0.0\
	or _vault_clip != null or vault_state != Vault.NONE or crawling or crawl_blend > 0.0\
	or blast_state != Blast.NONE or drown_t >= 0.0 or revive_due\
	or (tumble_land != null and not (fall_pose_on and tumble_land.kind == 0)):
		return false
	if carried_crate != null or carry_blend > 0.0 or on_stretcher != null or on_bed_blend > 0.0 or _bed_hid_rifle\
	or pistol_out or escort_touch != null or escort_touch_blend > 0.0 or drag_target != null\
	or drag_blend > 0.0 or _rescue_clip != null or _rescue_take > 0.0 or heal_target != null\
	or medic_blend > 0.0 or _heal_clip != null or _heal_take > 0.0 or barrow != null or barrow_blend > 0.0\
	or carry2 != null\
	or _barrow_drawn != null or stretcher != null or stretcher_role != StretcherRole.NONE\
	or stretcher_blend > 0.0 or _stretcher_drawn != null or load_target != null or being_dragged:
		return false
	if throwing or _throw_w > 0.0 or _nade_held or plant_on or firing_rpg or salvaging or salvage_blend > 0.0\
	or _rifle_fetch != 0 or rifle_down or digging or dig_blend > 0.0 or mortar_loading\
	or mortar_load_blend > 0.0 or mortar_kneel or mortar_kneel_blend > 0.0 or mortar_sight\
	or mortar_sight_blend > 0.0 or crate_drill or crate_blend > 0.0 or aiding or aid_blend > 0.0\
	or glassing or glass_blend > 0.0 or _glass_idle or seated or seat_blend > 0.0 or on_gun != null\
	or gun_act != 0 or _gun_posed:
		return false
	return true




func _crew_ok() -> bool:
	return PoseCrew.on and (Net.role == Net.Role.OFF or PoseCrew.mp_on) and pose_watchers == 0\
	and _pose != null and _pose.crew_plain()


func _crew_queue(clip: float, dt: float) -> void :
	_crew_clip = clip
	_crew_dt = dt
	_pose.crewed = true
	crew_passes += 1
	PoseCrew.add(self)





func crew_tail() -> void :
	if _crew_push:

		_crew_push = false
		crew_pushes += 1
		_push_inputs(_crew_push_dt, _crew_snap)
		if not _pose.crew_plain():


			_crew_left = true
			return
	if _crew_clip >= 0.0:
		_tree.advance(_crew_clip)
	_skel.advance(_crew_dt)
	_skel.notification(Skeleton3D.NOTIFICATION_UPDATE_SKELETON)



func crew_inline() -> void :
	_pose.crewed = false
	if _crew_push:
		_crew_push = false
		_push_inputs(_crew_push_dt, _crew_snap)
	_pose_tail(_crew_clip, _crew_dt)



func crew_done() -> void :
	_pose.crew_apply()
	_pose.crewed = false
	if _crew_left:
		_crew_left = false
		_pose_tail(_crew_clip, _crew_dt)




func crew_audit_solve(k: int) -> void :
	_pose.audit_into = k
	_skel.advance(0.0)
	_skel.notification(Skeleton3D.NOTIFICATION_UPDATE_SKELETON)
	_pose.audit_into = -1











func serve_frame_pose(dt: float, sample: = false) -> void :
	frame_posed = true
	_pose_due = false
	_clip_due = false
	_pose_owed_ticks = 0
	if _tree == null or _skel == null or PerfLab.no_animation:
		return
	if _push_due:
		_push_due = false
		_crew_split = not sample and _crew_push_ok()
		var _at: int = game._prof_begin() if _full_game() else 0
		_push_to_animation(_push_accum, true)
		if _full_game():
			game._prof_end(&"anim", _at)
		_crew_split = false
		_push_accum = 0.0
	_anim_accum -= dt
	_pose_accum -= dt
	pose_clock += dt
	pose_serial += 1

	if not sample and (_crew_push or _crew_ok()):
		_crew_queue(-1.0 if rig_posed else dt, dt)
		return
	if sample and _pose != null:
		_pose.sample = true
	_pose_tail(-1.0 if rig_posed else dt, dt)






func frame_pose_ok() -> bool:
	return _anim_deferred and _anim_on and not throwing and _tree != null\
	and _skel != null and (_screen != null or frame_pose_all)


































const RING_SEGMENTS: = 48
const RING_RADIUS: = 0.3
const RING_BAND: = 0.05


const RING_ALPHA: = 0.5








static var firm_ring: bool = not UserArgs.args.has("--oldring")
const RING_BAND_FIRM: = 0.065
const RING_ALPHA_FIRM: = 0.85
const RING_EDGE: = 0.05
const RING_EDGE_ALPHA: = 0.42

const RING_SHADER: = "\nshader_type spatial;\nrender_mode unshaded, blend_mix, cull_disabled, shadows_disabled;\n\n#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\nuniform vec4 ring_col : source_color = vec4(1.0);\n#else\ninstance uniform vec4 ring_col : source_color = vec4(1.0);\n#endif\nuniform float edge_alpha = 0.42;\n\n// COLOR.r: 1 on the ring's own band, 0 on its soft dark edge; COLOR.a: how much of the edge (1 at the band, 0 at its\n// rim). THE RING FOUND ON ANY GROUND.\nvoid fragment() {\n\tALBEDO = mix(vec3(0.0), ring_col.rgb, COLOR.r);\n\tALPHA = mix(edge_alpha * COLOR.a * smoothstep(0.0, 0.6, ring_col.a), ring_col.a, COLOR.r);\n}\n"


















static var _ring_mesh: ArrayMesh = null
static var _ring_shader_mat: ShaderMaterial = null




static func _build_ring_mesh() -> ArrayMesh:
	var band: = RING_BAND_FIRM if firm_ring else RING_BAND
	var inner: = RING_RADIUS - band * 0.5
	var outer: = RING_RADIUS + band * 0.5
	var v: = PackedVector3Array()
	var nm: = PackedVector3Array()
	var col: = PackedColorArray()

	var bands: Array = [[inner, outer, Color(1, 1, 1, 1), Color(1, 1, 1, 1)]]
	if firm_ring:
		bands = [[inner - RING_EDGE, inner, Color(0, 0, 0, 0), Color(0, 0, 0, 1)], 
			[inner, outer, Color(1, 1, 1, 1), Color(1, 1, 1, 1)], 
			[outer, outer + RING_EDGE, Color(0, 0, 0, 1), Color(0, 0, 0, 0)]]
	for bd: Array in bands:
		var r0: float = bd[0]
		var r1: float = bd[1]
		var k0: Color = bd[2]
		var k1: Color = bd[3]
		for i in RING_SEGMENTS:
			var a0: = TAU * float(i) / float(RING_SEGMENTS)
			var a1: = TAU * float(i + 1) / float(RING_SEGMENTS)
			var c0: = Vector3(cos(a0), 0.0, sin(a0))
			var c1: = Vector3(cos(a1), 0.0, sin(a1))





			v.append(c0 * r0);v.append(c0 * r1);v.append(c1 * r1)
			v.append(c0 * r0);v.append(c1 * r1);v.append(c1 * r0)
			col.append(k0);col.append(k1);col.append(k1)
			col.append(k0);col.append(k1);col.append(k0)
			for _k in 6:
				nm.append(Vector3.UP)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nm
	arr[Mesh.ARRAY_COLOR] = col
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


func _make_ring() -> void :
	if _ring_mesh == null:
		_ring_mesh = _build_ring_mesh()
	if _ring_shader_mat == null:
		var sh: = Shader.new()
		sh.code = RING_SHADER
		_ring_shader_mat = ShaderMaterial.new()
		_ring_shader_mat.shader = sh

	_ring = MeshInstance3D.new()
	_ring.mesh = _ring_mesh



	_ring.material_override = _ring_shader_mat.duplicate() if Quality.is_compat()\
	else _ring_shader_mat
	_ring.position = Vector3(0, 0.05, 0)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_ring.visible = false
	add_child(_ring)
	_set_ring_col(Color(Game.TEAM_ACCENT[team], RING_ALPHA_FIRM if firm_ring else RING_ALPHA))






func _set_ring_col(c: Color) -> void :
	if _ring == null:
		return
	_ring_col = c




	if Quality.is_compat():
		(_ring.material_override as ShaderMaterial).set_shader_parameter(&"ring_col", c)
	else:
		_ring.set_instance_shader_parameter(&"ring_col", c)






static var _contact_mesh: QuadMesh = null
static var _contact_mat: ShaderMaterial = null






static func release_static_materials() -> void :
	_ring_mesh = null
	_ring_shader_mat = null
	_contact_mesh = null
	_contact_mat = null

const CONTACT_SHADER: = "\nshader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;\n\n#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\nuniform float strength : hint_range(0.0, 1.0) = 0.34;\n#else\ninstance uniform float strength : hint_range(0.0, 1.0) = 0.34;\n#endif\n\nvoid fragment() {\n\tfloat d = length(UV - vec2(0.5)) * 2.0;\n\tALBEDO = vec3(0.04, 0.04, 0.06);\n\t// Solid out to ~45% of the radius, then fade. A gentle falloff from the\n\t// centre looks fine in isolation but the body covers the middle, so the\n\t// only part you actually see is the rim -- which has to carry the weight.\n\tALPHA = smoothstep(1.0, 0.45, d) * strength;\n}\n"



























func _make_contact_shadow() -> void :
	if _contact_mesh == null:
		_contact_mesh = QuadMesh.new()
		_contact_mesh.size = Vector2(1.15, 1.15)
		_contact_mesh.orientation = PlaneMesh.FACE_Y
	if _contact_mat == null:
		var sh: = Shader.new()
		sh.code = CONTACT_SHADER
		_contact_mat = ShaderMaterial.new()
		_contact_mat.shader = sh
		_contact_mat.render_priority = -1

	var mi: = MeshInstance3D.new()
	mi.mesh = _contact_mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	mi.material_override = _contact_mat.duplicate() if Quality.is_compat()\
	else _contact_mat
	mi.position = Vector3(0, 0.02, 0)
	add_child(mi)
	_contact = mi
	_set_contact_strength(CONTACT_STRENGTH)






var _contact_strength: = -1.0




func _set_contact_strength(v: float) -> void :
	if _contact == null or v == _contact_strength:
		return
	_contact_strength = v
	if Quality.is_compat():
		(_contact.material_override as ShaderMaterial).set_shader_parameter(&"strength", v)
	else:
		_contact.set_instance_shader_parameter(&"strength", v)














func _publish_muzzle() -> void :
	if _muzzle != null:
		_pose.muzzle_local = _muzzle.position


func _make_rifle() -> void :







	if _skel == null or not is_instance_valid(_skel) or _pose == null:
		return



	var mount: = Node3D.new()
	mount.name = "Rifle"
	_skel.add_child(mount)
	_pose.rifle_node = mount
	_rifle_grade = -1
	_pose.set_rifle_grips(null, 1.0)
	_pose.butt_local = SoldierPose.BUTT_AK
	_pose.bipod_weapon = cls.has_bipod
	_bipod_parts.clear()
	_lmg_control_parts.clear()
	_tripod_parts.clear()
	_pose.exact_grips = false
	_pose.exact_fists = false
	_pose.exact_fist_w = 1.0
	_pkm_gun = null
	_pkm_cover = null
	_pkm_box = null
	_pkm_anim_on = false
	_bipod_visual_progress = -1.0






	if cls.has_bipod:
		_make_lmg(mount)
		return

	if Game.USE_NEW_SOLDIER and _make_ak(mount):
		return

	var wood: = _shared_mat("rifle_wood", Color(0.3, 0.2, 0.12), 0.0, 0.75)
	var steel: = _shared_mat("rifle_steel", Color(0.16, 0.16, 0.18), 0.7, 0.45)



	var stock: = MeshInstance3D.new()
	stock.mesh = _shared_box(Vector3(0.05, 0.09, cls.stock_len))
	stock.position = Vector3(0, -0.015, 0.04)
	stock.material_override = wood
	mount.add_child(stock)





	var barrel: = MeshInstance3D.new()
	barrel.mesh = _shared_cyl(cls.barrel_radius, cls.barrel_radius, cls.barrel_len)
	barrel.rotation_degrees = Vector3(90, 0, 0)
	var muzzle_z: float = 0.34 + cls.barrel_len * 0.5
	barrel.position = Vector3(0, 0.022, muzzle_z)
	barrel.material_override = steel
	mount.add_child(barrel)

	if cls.has_drum:
		var drum: = MeshInstance3D.new()
		drum.mesh = _shared_cyl(0.075, 0.075, 0.09)
		drum.rotation_degrees = Vector3(0, 0, 90)
		drum.position = Vector3(0, -0.1, 0.24)
		drum.material_override = steel
		mount.add_child(drum)

	if cls.has_bipod:
		for s in [-1.0, 1.0]:
			var leg: = MeshInstance3D.new()
			leg.mesh = _shared_cyl(0.008, 0.008, 0.26)
			leg.rotation_degrees = Vector3(28, 0, 16.0 * s)
			leg.position = Vector3(0.05 * s, -0.1, muzzle_z * 0.86)
			leg.material_override = steel
			mount.add_child(leg)

	if cls.has_scope:
		var scope: = MeshInstance3D.new()
		scope.mesh = _shared_cyl(0.026, 0.026, 0.26)
		scope.rotation_degrees = Vector3(90, 0, 0)
		scope.position = Vector3(0, 0.075, 0.2)
		scope.material_override = _shared_mat("scope_glass", 
			Color(0.09, 0.1, 0.12), 0.5, 0.25)
		mount.add_child(scope)

	_muzzle = Marker3D.new()
	_muzzle.position = Vector3(0, 0.022, muzzle_z + cls.barrel_len * 0.5 + 0.02)
	mount.add_child(_muzzle)






func _make_lmg(mount: Node3D) -> void :
	if _make_pkm(mount):
		return
	var u: = 1.0 / MODEL_SCALE
	var steel: = _gun_metal("lmg_steel", Color(0.13, 0.14, 0.13), 0.62, 0.42)
	var dark: = _shared_mat("lmg_dark", Color(0.085, 0.075, 0.055), 0.08, 0.72)
	var box_mat: = _shared_mat("lmg_ammo_box", Color(0.25, 0.25, 0.15), 0.18, 0.68)
	var brass: = _shared_mat("lmg_brass", Color(0.52, 0.34, 0.11), 0.55, 0.34)

	_lmg_box(mount, "Butt", Vector3(0.18, 0.18, 0.075), 
		Vector3(0.0, 0.0, -0.39), dark, u)
	_lmg_box(mount, "Stock", Vector3(0.13, 0.14, 0.34), 
		Vector3(0.0, -0.015, -0.2), dark, u)
	_lmg_box(mount, "Receiver", Vector3(0.18, 0.18, 0.34), 
		Vector3(0.0, 0.025, 0.075), steel, u)
	_lmg_box(mount, "TopCover", Vector3(0.2, 0.055, 0.3), 
		Vector3(0.0, 0.135, 0.085), steel, u)
	_lmg_box(mount, "PistolGrip", Vector3(0.075, 0.18, 0.085), 
		Vector3(0.0, -0.14, -0.055), dark, u)


	_lmg_box(mount, "AmmoBox", Vector3(0.23, 0.27, 0.23), 
		Vector3(0.145, -0.17, 0.095), box_mat, u)
	for i in 4:
		_lmg_box(mount, "BeltRound%d" % i, Vector3(0.022, 0.065, 0.022), 
			Vector3(0.105 - float(i) * 0.027, -0.025, 0.055), brass, u)

	_lmg_cylinder(mount, "Barrel", LMG_BARREL_RADIUS, 0.58, 
		Vector3(0.0, 0.065, 0.47), steel, u)
	_lmg_cylinder(mount, "GasTube", 0.026, 0.38, 
		Vector3(0.0, 0.015, 0.42), steel, u)
	_lmg_cylinder(mount, "MuzzleBrake", 0.032, 0.095, 
		Vector3(0.0, 0.065, 0.805), steel, u)
	_lmg_box(mount, "FrontSight", Vector3(0.04, 0.095, 0.035), 
		Vector3(0.0, 0.135, 0.7), steel, u)
	_lmg_box(mount, "CarryHandle", Vector3(0.025, 0.12, 0.22), 
		Vector3(-0.08, 0.2, 0.13), dark, u)





	var control_mesh: = _shared_cyl(0.014 * u, 0.014 * u, 1.0)
	for side: float in [-1.0, 1.0]:
		var control: = MeshInstance3D.new()
		control.name = "RearControlL" if side > 0.0 else "RearControlR"
		control.mesh = control_mesh
		control.material_override = dark
		control.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mount.add_child(control)
		_lmg_control_parts.append({"side": side, "rod": control})
	_pose.mount_leg_drop = LMG_BIPOD_DROP * u
	_pose.mount_foot_over = LMG_BIPOD_OVER * u
	_pose.mount_foot_z = LMG_BIPOD_Z * u

	var rod_mesh: = _shared_cyl(0.009 * u, 0.009 * u, 1.0)
	for side: float in [-1.0, 1.0]:
		var leg: = MeshInstance3D.new()
		leg.name = "BipodLegL" if side > 0.0 else "BipodLegR"
		leg.mesh = rod_mesh
		leg.material_override = steel
		leg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mount.add_child(leg)
		var foot: = MeshInstance3D.new()
		foot.name = "BipodFootL" if side > 0.0 else "BipodFootR"
		foot.mesh = _shared_box(LMG_BIPOD_FOOT_SIZE * u)
		foot.material_override = steel
		foot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mount.add_child(foot)
		_bipod_parts.append({"side": side, "leg": leg, "foot": foot})

	_muzzle = Marker3D.new()
	_muzzle.name = "Muzzle"
	_muzzle.position = Vector3(0.0, 0.065, 0.88) * u
	mount.add_child(_muzzle)
	_update_bipod_visual(0.0)
	_update_lmg_controls(0.2, 0.0, 0.0)


func _lmg_box(under: Node3D, node_name: String, size: Vector3, at: Vector3, 
		mat: Material, u: float) -> void :
	var mi: = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = _shared_box(size * u)
	mi.position = at * u
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(mi)


func _lmg_cylinder(under: Node3D, node_name: String, radius: float, length: float, 
		at: Vector3, mat: Material, u: float) -> void :
	var mi: = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = _shared_cyl(radius * u, radius * u, length * u)
	mi.rotation_degrees.x = 90.0
	mi.position = at * u
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(mi)


func _update_bipod_visual(amount: float) -> void :
	if not _tripod_parts.is_empty():
		_update_tripod_visual(amount)
		return
	if _bipod_parts.is_empty():
		return
	if absf(amount - _bipod_visual_progress) < 0.0001:
		return
	_bipod_visual_progress = amount
	var u: = 1.0 / MODEL_SCALE
	var w: = clampf(amount, 0.0, 1.0)

	w = w * w * (3.0 - 2.0 * w)
	for part in _bipod_parts:
		var side: float = part.side
		var hinge: = Vector3(0.045 * side, -0.005, LMG_BIPOD_Z) * u
		var folded: = Vector3(0.055 * side, -0.055, 0.31) * u
		var planted: = Vector3(LMG_BIPOD_HALF_SPAN * side, 
			- LMG_BIPOD_DROP, LMG_BIPOD_Z) * u
		var foot_at: = folded.lerp(planted, w)
		_set_lmg_rod(part.leg, hinge, foot_at)
		(part.foot as MeshInstance3D).position = foot_at







func _update_lmg_controls(clearance: float, support_reach: float, 
		amount: float) -> void :
	if _pkm_gun != null and _pose != null:
		_update_pkm_grips(clearance, support_reach, amount)
		return
	if _lmg_control_parts.is_empty() or _pose == null:
		return
	var u: = 1.0 / MODEL_SCALE
	var w: = clampf(amount, 0.0, 1.0)
	w = w * w * (3.0 - 2.0 * w)




	var target_drop: = clampf(clearance - 0.15, 0.12, 0.64)
	var drop: = lerpf(0.12, target_drop, w)
	var target_back: = -0.1 - maxf(support_reach - 0.48, 0.0)
	var back: = lerpf(-0.1, target_back, w)
	for part in _lmg_control_parts:
		var side: float = part.side
		var top: = Vector3(0.1 * side, -0.055, -0.08) * u
		var grip: = Vector3(0.18 * side, - drop, back) * u
		_set_lmg_rod(part.rod, top, grip)
		if side > 0.0:
			_pose.grip_l = grip
		else:
			_pose.grip_r = grip


func _set_lmg_rod(rod: MeshInstance3D, from: Vector3, to: Vector3) -> void :
	var d: = to - from
	if d.length_squared() < 1e-06:
		return
	rod.position = (from + to) * 0.5
	rod.quaternion = Quaternion(Vector3.UP, d.normalized())
	rod.scale = Vector3(1.0, d.length(), 1.0)











const PKM_MODEL: = "res://Assets/models/pkm.glb"



static var weapon_models: = not UserArgs.args.has("--noweaponmodels")




const PKM_GRIP_R: = Vector3(0.02, -0.055, -0.085)



const PKM_BUTT: = Vector3(0.0, -0.03, -0.33)


const PKM_GRIP_L_CARRY: = Vector3(0.02, -0.05, 0.25)
const PKM_GRIP_L_MOUNT: = Vector3(0.035, 0.0, -0.2)











const PKM_FIST_R: = Vector3(0.0, -0.035, -0.035)
const PKM_FIST_R_PALM: = Vector3(1.0, 0.0, 0.0)
const PKM_FIST_R_AXIS: = Vector3(0.0, 0.916, 0.4)
const PKM_FIST_L_CARRY: = Vector3(0.0, 0.015, 0.27)
const PKM_FIST_L_MOUNT: = Vector3(0.0, -0.03, -0.21)
const PKM_FIST_L_PALM: = Vector3(0.34, 0.94, 0.0)
const PKM_FIST_L_AXIS: = Vector3(0.0, 0.0, 1.0)


const PKM_DEEP_AT: = 0.2
const PKM_COVER_OPEN: = deg_to_rad(74.0)




const TRIPOD_HEAD: = Vector3(0.0, -0.075, 0.4)
const TRIPOD_PLANT: = [Vector3(0.21, 0.0, 0.45), Vector3(-0.21, 0.0, 0.45), 
	Vector3(0.0, 0.0, 0.72)]

const TRIPOD_FOLD: = [Vector3(0.035, -0.088, 0.7), Vector3(-0.035, -0.088, 0.7), 
	Vector3(0.0, -0.066, 0.76)]



const TRIPOD_WINDOW: = [Vector2(0.12, 0.72), Vector2(0.22, 0.82), Vector2(0.45, 1.0)]
const TRIPOD_NAMES: = ["L", "R", "F"]


func _make_pkm(mount: Node3D) -> bool:
	if not weapon_models or not ResourceLoader.exists(PKM_MODEL):
		return false
	var packed: = load(PKM_MODEL) as PackedScene
	if packed == null:
		return false
	var gun: = packed.instantiate() as Node3D
	if gun == null:
		return false
	var u: = 1.0 / MODEL_SCALE
	gun.name = "PKM"
	gun.scale = Vector3.ONE * u
	mount.add_child(gun)
	_pkm_gun = gun
	_pose.exact_grips = true
	_pose.butt_local = PKM_BUTT * u
	_pkm_wr = _pkm_wrist_r(u)
	_pkm_wl_carry = _pkm_wrist_l(u, 0.0)
	_pkm_wl_mount = _pkm_wrist_l(u, 1.0)
	_pose.reach_probe_l = _pkm_wl_mount
	_pose.reach_probe_r = _pkm_wr
	if SoldierPose.gunner_hands_on:
		_pose.set_exact_fists(PKM_FIST_R_PALM, PKM_FIST_R_AXIS, PKM_FIST_L_PALM, PKM_FIST_L_AXIS)


	var steel: = _gun_metal("pkm_steel", Color(0.1, 0.1, 0.1), 0.62, 0.42)
	var wood: = _shared_mat("pkm_wood", Color(0.3, 0.16, 0.08), 0.0, 0.72)
	var olive: = _shared_mat("pkm_box", Color(0.23, 0.25, 0.15), 0.18, 0.68)
	var brass: = _shared_mat("lmg_brass", Color(0.52, 0.34, 0.11), 0.55, 0.34)
	for mi: MeshInstance3D in _all_meshes(gun):
		var n: = String(mi.name)
		if n.ends_with("wood"):
			mi.material_override = wood
		elif n.ends_with("olive"):
			mi.material_override = olive
		elif n.ends_with("brass"):
			mi.material_override = brass
		else:
			mi.material_override = steel
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pkm_cover = gun.get_node_or_null("Cover_steel") as Node3D
	if _pkm_cover != null:
		_pkm_cover_rest = _pkm_cover.transform


	var box_olive: = gun.get_node_or_null("Box_olive") as Node3D
	if box_olive != null:
		var box: = Node3D.new()
		box.name = "Box"
		box.transform = box_olive.transform
		gun.add_child(box)
		for part_name: String in ["Box_olive", "Box_brass"]:
			var part: = gun.get_node_or_null(part_name) as Node3D
			if part != null:
				gun.remove_child(part)
				box.add_child(part)
				part.transform = Transform3D.IDENTITY
		_pkm_box = box
		_pkm_box_rest = box.transform
		_pose.lmg_box_rest = _pkm_box_rest




	var dark: = _shared_mat("lmg_dark", Color(0.085, 0.075, 0.055), 0.08, 0.72)
	var control_mesh: = _shared_cyl(0.014 * u, 0.014 * u, 1.0)
	for side: float in [-1.0, 1.0]:
		var control: = MeshInstance3D.new()
		control.name = "RearControlL" if side > 0.0 else "RearControlR"
		control.mesh = control_mesh
		control.material_override = dark
		control.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		control.visible = false
		mount.add_child(control)
		_lmg_control_parts.append({"side": side, "rod": control})
	_pose.mount_leg_drop = LMG_BIPOD_DROP * u
	_pose.mount_foot_over = LMG_BIPOD_OVER * u
	_pose.mount_foot_z = LMG_BIPOD_Z * u
	_make_tripod(mount)


	var mz: = gun.get_node_or_null("Muzzle") as Node3D
	_muzzle = Marker3D.new()
	_muzzle.name = "Muzzle"
	_muzzle.position = (mz.position if mz != null else Vector3(0.0, 0.065, 0.841)) * u
	mount.add_child(_muzzle)
	_update_bipod_visual(0.0)
	_update_lmg_controls(0.2, 0.0, 0.0)
	return true







func _make_tripod(mount: Node3D) -> void :
	var u: = 1.0 / MODEL_SCALE
	var steel: = _gun_metal("tripod_steel", Color(0.12, 0.13, 0.11), 0.55, 0.5)
	var off: = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var head: = MeshInstance3D.new()
	head.name = "TripodHead"
	head.mesh = _shared_box(Vector3(0.06, 0.035, 0.12) * u)
	head.position = TRIPOD_HEAD * u
	head.material_override = steel
	head.cast_shadow = off
	mount.add_child(head)
	var post: = MeshInstance3D.new()
	post.name = "TripodPost"
	post.mesh = _shared_cyl(0.012 * u, 0.016 * u, 0.085 * u)
	post.position = (TRIPOD_HEAD + Vector3(0.0, 0.05, 0.0)) * u
	post.material_override = steel
	post.cast_shadow = off
	mount.add_child(post)
	var leg_mesh: = _shared_cyl(0.0105 * u, 0.0105 * u, 1.0)
	var foot_mesh: = _shared_box(Vector3(0.045, 0.014, 0.045) * u)
	for i in 3:
		var leg: = MeshInstance3D.new()
		leg.name = "TripodLeg%s" % TRIPOD_NAMES[i]
		leg.mesh = leg_mesh
		leg.material_override = steel
		leg.cast_shadow = off
		mount.add_child(leg)
		var foot: = MeshInstance3D.new()
		foot.name = "TripodFoot%s" % TRIPOD_NAMES[i]
		foot.mesh = foot_mesh
		foot.material_override = steel
		foot.cast_shadow = off
		mount.add_child(foot)
		_tripod_parts.append({"i": i, "leg": leg, "foot": foot})





func _update_tripod_visual(amount: float) -> void :
	if absf(amount - _bipod_visual_progress) < 0.0001:
		return
	_bipod_visual_progress = amount
	var u: = 1.0 / MODEL_SCALE
	var hinge: = TRIPOD_HEAD * u
	for part in _tripod_parts:
		var i: int = part.i
		var win: Vector2 = TRIPOD_WINDOW[i]
		var k: = smoothstep(win.x, win.y, amount)
		var plant: Vector3 = TRIPOD_PLANT[i]
		var a: Vector3 = (TRIPOD_FOLD[i] as Vector3) * u - hinge
		var b: Vector3 = Vector3(plant.x, - LMG_BIPOD_DROP, plant.z) * u - hinge
		var dir: = a.normalized().slerp(b.normalized(), k)
		var foot_at: = hinge + dir * lerpf(a.length(), b.length(), k)
		_set_lmg_rod(part.leg, hinge, foot_at)
		(part.foot as MeshInstance3D).position = foot_at






func _update_pkm_grips(clearance: float, support_reach: float, amount: float) -> void :
	var u: = 1.0 / MODEL_SCALE
	var w: = smoothstep(0.0, 1.0, clampf(amount, 0.0, 1.0))
	var target_drop: = clampf(clearance - 0.15, 0.12, 0.64)



	var need: = clampf((_pose.reach_short - 0.01) / 0.06, 0.0, 1.0) if amount > 0.5 else 0.0
	_pkm_rods_w = lerpf(_pkm_rods_w, need, 0.25)
	var deep: = maxf(clampf((target_drop - PKM_DEEP_AT) / 0.1, 0.0, 1.0), 
		_pkm_rods_w) * w
	var drop: = lerpf(0.12, target_drop, w)
	var back: = lerpf(-0.1, -0.1 - maxf(support_reach - 0.48, 0.0), w)
	var grip_r_su: = _pkm_wr
	var grip_l_su: = _pkm_wl_carry.lerp(_pkm_wl_mount, w)
	for part in _lmg_control_parts:
		var side: float = part.side
		var rod: MeshInstance3D = part.rod
		rod.visible = deep > 0.01
		var top: = Vector3(0.1 * side, -0.055, -0.08) * u
		var end: = Vector3(0.18 * side, - drop, back) * u









		if _pkm_rods_w > 0.01 and _pose.arm_reach > 0.0:
			var sh: Vector3 = _pose.shoulder_gun[0 if side > 0.0 else 1]
			var to_top: = top - sh
			var in_reach: = sh + to_top.normalized()\
			* minf(to_top.length(), _pose.arm_reach * 0.85)
			end = end.lerp(in_reach, _pkm_rods_w)
		_set_lmg_rod(rod, top, end)
		if side > 0.0:
			grip_l_su = grip_l_su.lerp(end, deep)
		else:
			grip_r_su = grip_r_su.lerp(end, deep)
	_pose.grip_r = grip_r_su
	_pose.grip_l = grip_l_su

	_pose.exact_fist_w = 1.0 - deep




func _pkm_wrist_r(u: float) -> Vector3:
	if SoldierPose.gunner_hands_on:
		return SoldierPose.fist_wrist(SoldierPose.RIGHT, PKM_FIST_R * u, 
			PKM_FIST_R_PALM, PKM_FIST_R_AXIS)
	return PKM_GRIP_R * u



func _pkm_wrist_l(u: float, mounted: float) -> Vector3:
	if SoldierPose.gunner_hands_on:
		return SoldierPose.fist_wrist(SoldierPose.LEFT, PKM_FIST_L_CARRY.lerp(PKM_FIST_L_MOUNT, 
			mounted) * u, PKM_FIST_L_PALM, PKM_FIST_L_AXIS)
	return PKM_GRIP_L_CARRY.lerp(PKM_GRIP_L_MOUNT, mounted) * u











const PKM_POUCH: = Vector3(0.17, -0.4, 0.12)
const PKM_HAND_KEYS: = [
	[0.0, "rest"], [0.06, "cover"], [0.14, "cover"], [0.2, "box"], 
	[0.27, "box"], [0.36, "pouch"], [0.41, "pouch"], [0.5, "below"], 
	[0.58, "box"], [0.64, "tray"], [0.69, "cover"], [0.78, "cover"], 
	[0.83, "handle"], [0.87, "pulled"], [0.91, "handle"], [0.97, "rest"], 
]


func _animate_pkm_reload() -> void :
	if _pkm_gun == null or _pose == null:
		return
	var p: = -1.0
	if reloading and cls.reload_time > 0.0 and not dead and not downed:
		p = 1.0 - clampf(_reload_t / cls.reload_time, 0.0, 1.0)
	if p < 0.0:
		if _pkm_anim_on:
			_pkm_anim_on = false
			_pkm_dropped = false
			if _pkm_cover != null:
				_pkm_cover.transform = _pkm_cover_rest
			if _pkm_box != null:
				_pkm_box.transform = _pkm_box_rest
				_pkm_box.visible = true
			_pose.lmg_reload_w = 0.0
			_pose.left_reach_w = 0.0
			_pose.lmg_box_hand = 0.0
		return
	_pkm_anim_on = true
	var open: = smoothstep(0.08, 0.15, p) * (1.0 - smoothstep(0.71, 0.78, p))
	if _pkm_cover != null:
		_pkm_cover.transform = _pkm_cover_rest\
		* Transform3D(Basis(Vector3.RIGHT, PKM_COVER_OPEN * open), Vector3.ZERO)
	if _pkm_box != null:
		if p >= 0.27 and not _pkm_dropped:
			_pkm_dropped = true
			_drop_pkm_box()
		_pkm_box.visible = p < 0.27 or p >= 0.4




		if p < 0.27:
			_pkm_box.transform = _pkm_box_rest.translated(
				Vector3(0.035, -0.09, 0.0) * smoothstep(0.2, 0.27, p))
		elif p >= 0.6:
			_pkm_box.transform = _pkm_box_rest

		_pose.lmg_box_node = _pkm_box
		_pose.lmg_box_hand = smoothstep(0.38, 0.4, p) * (1.0 - smoothstep(0.55, 0.6, p))

	var i: = 0
	while i < PKM_HAND_KEYS.size() - 2 and p >= float(PKM_HAND_KEYS[i + 1][0]):
		i += 1
	var a: Array = PKM_HAND_KEYS[i]
	var b: Array = PKM_HAND_KEYS[i + 1]
	var k: = smoothstep(0.0, 1.0, clampf((p - float(a[0]))
		/ maxf(float(b[0]) - float(a[0]), 0.001), 0.0, 1.0))
	var ta: = _pkm_hand_at(a[1], open)
	var tb: = _pkm_hand_at(b[1], open)


	if a[1] == "pouch":
		ta = tb
	if b[1] == "pouch":
		tb = ta
	_pose.grip_l = ta.lerp(tb, k)
	_pose.left_reach = PKM_POUCH
	_pose.left_reach_w = lerpf(1.0 if a[1] == "pouch" else 0.0, 
		1.0 if b[1] == "pouch" else 0.0, k)
	_pose.lmg_reload_w = smoothstep(0.0, 0.04, p) * (1.0 - smoothstep(0.96, 1.0, p))





func _pkm_hand_at(key: String, open: float) -> Vector3:
	var u: = 1.0 / MODEL_SCALE
	match key:
		"cover":

			var rim: = _pkm_cover_rest\
			* (Basis(Vector3.RIGHT, PKM_COVER_OPEN * open) * Vector3(0.02, -0.01, -0.29))
			return (rim + Vector3(0.06, 0.03, -0.05)) * u
		"box":
			var box_x: = _pkm_box.transform if _pkm_box != null else _pkm_box_rest
			return (box_x * Vector3(0.115, -0.08, 0.0) + Vector3(0.05, -0.02, -0.06)) * u
		"below":
			return (_pkm_box_rest * Vector3(0.115, -0.08, 0.0)
				+ Vector3(0.1, -0.14, -0.1)) * u
		"tray":
			return Vector3(0.05, 0.15, 0.13) * u
		"handle":
			return Vector3(-0.01, 0.14, 0.15) * u
		"pulled":
			return Vector3(-0.01, 0.14, 0.05) * u
	return _pose.grip_l





func _drop_pkm_box() -> void :

	if crew_ticked and TickCrew.phase:
		crew_out.append(_drop_pkm_box)
		return
	if _pkm_box == null or not is_inside_tree() or not _pkm_box.is_visible_in_tree():
		return
	var parent: Node = game if game != null else get_parent()
	if parent == null:
		return
	var from: = _pkm_box.global_transform
	var copy: Node3D = PLAIN_COPY.of(_pkm_box)
	if copy == null:
		return
	parent.add_child(copy)
	copy.global_transform = from
	var floor_y: = global_position.y
	var world: = get_world_3d()
	if world != null:
		var q: = PhysicsRayQueryParameters3D.create(from.origin + Vector3.UP * 0.05, 
			from.origin + Vector3.DOWN * 3.0, LAYER_WORLD)
		var hit: = world.direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			floor_y = (hit.position as Vector3).y

	var land: = floor_y + 0.07
	var t: = maxf(sqrt(2.0 * maxf(from.origin.y - land, 0.0) / 9.8), 0.12)
	var out: = from.basis.x.normalized() * 0.14
	var tw: = copy.create_tween()
	tw.set_parallel(true)
	tw.tween_property(copy, "global_position", 
		Vector3(from.origin.x + out.x, land, from.origin.z + out.z), t)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(copy, "rotation:z", copy.rotation.z + 1.45, t)
	tw.chain().tween_interval(14.0)
	tw.chain().tween_callback(copy.queue_free)


























static var _rifle_mats: = {}

var _rifle_grade: = -1




const MARKSMAN_GRADE: = 3
static var marksman_glass: bool = not UserArgs.args.has("--oldmarksmanglass")



func _class_grade(g: int) -> int:
	if marksman_glass and cls != null and cls.kind == SoldierClass.Kind.MARKSMAN:
		return maxi(g, MARKSMAN_GRADE)
	return g

func _make_ak(mount: Node3D) -> bool:
	var g: int = record.grade if record != null else 0



	if cls != null and SoldierClass.is_recon(cls.kind):
		g = RECON_RIFLE_GRADE
	g = _class_grade(g)
	var gun: = _rifle_model(g)
	if gun == null:
		return false
	mount.add_child(gun)
	_muzzle = Marker3D.new()
	mount.add_child(_muzzle)
	_fit_rifle(gun)
	_rifle_grade = g
	return true





func _rifle_model(g: int) -> Node3D:
	var f: = Game.faction_of(team)


	if cls != null and cls.kind == SoldierClass.Kind.SNIPER:
		var sr: Node3D = GHILLIE.sniper_rifle(MODEL_SCALE)
		if sr != null:
			return sr
	var path: = Faction.rifle_model(f, g)
	if not ResourceLoader.exists(path):
		return null
	var packed: = load(path) as PackedScene
	if packed == null:
		return null
	var gun: = packed.instantiate() as Node3D
	if gun == null:
		return null
	gun.name = path.get_file().get_basename().to_upper()
	gun.scale = Vector3.ONE / MODEL_SCALE
	var mat: = _rifle_material(f)
	for mi: MeshInstance3D in _all_meshes(gun):
		mi.material_override = mat
	return gun




func _fit_rifle(gun: Node3D) -> void :
	var u: = 1.0 / MODEL_SCALE
	var muz: = gun.get_node_or_null("Muzzle") as Node3D
	if _muzzle != null:

		_muzzle.position = (muz.position if muz != null else Vector3(0.0, 0.062, 0.571)) * u
	if _pose == null:
		return
	var butt: = gun.get_node_or_null("Butt") as Node3D
	_pose.butt_local = butt.position * u if butt != null else SoldierPose.BUTT_AK
	_pose.set_rifle_grips(gun, u)







func arm_rank(g: int) -> void :
	g = _class_grade(g)
	if _rifle_grade < 0 or g == _rifle_grade or _pose == null\
	or _pose.rifle_node == null or not is_instance_valid(_pose.rifle_node):
		return

	if cls != null and SoldierClass.is_recon(cls.kind):
		return
	var gun: = _rifle_model(g)
	if gun == null:
		return
	var mount: = _pose.rifle_node
	var old: = mount.get_child(0) if mount.get_child_count() > 0 else null
	if old != null and old != _muzzle:
		mount.remove_child(old)
		old.queue_free()
	mount.add_child(gun)
	mount.move_child(gun, 0)
	_fit_rifle(gun)
	_publish_muzzle()
	_rifle_grade = g


	var mode: = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _casts_shadow\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for mi: MeshInstance3D in _all_meshes(gun):
		mi.cast_shadow = mode

		if _kit_far_shown and mi.skin == null:
			mi.lod_bias = 0.0
		_skin.append(mi)




static func _rifle_material(f: int) -> StandardMaterial3D:
	var path: = Faction.rifle_atlas(f)
	var m: StandardMaterial3D = _rifle_mats.get(path)
	if m == null:
		m = StandardMaterial3D.new()
		if ResourceLoader.exists(path):
			m.albedo_texture = load(path)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.metallic = 0.25
		m.roughness = 0.55
		_rifle_mats[path] = m
	return m
























func _make_ribbons() -> void :
	if not Game.USE_NEW_SOLDIER:
		return
	var f: = Game.faction_of(team)
	if Faction.cloth_band(f):
		_make_cloth_bands(f)
		return



	if Faction.tape_mask(f, look) != "":
		return
	var col: Color = Game.TEAM_RIBBON[team]
	var mat_key: = "ribbon%d" % team
	var mat: StandardMaterial3D = _prop_mats.get(mat_key)
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.albedo_color = col
		mat.roughness = 0.85




		mat.emission_enabled = true
		mat.emission = col
		mat.emission_energy_multiplier = 0.35
		_prop_mats[mat_key] = mat

	var band_r: = Faction.kit_val(f, "arm_band_r", ARM_BAND_R, look)
	for bone in ARM_BAND_BONES:
		var att: = BoneAttachment3D.new()
		att.bone_name = bone
		_skel.add_child(att)
		var band: = MeshInstance3D.new()
		band.mesh = _shared_cyl(band_r, band_r, ARM_BAND_H)

		band.position = Vector3(0, ARM_BAND_UP, 0)
		band.material_override = mat
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		att.add_child(band)
		_mark_detail(band)


	if Faction.head_band(f) and Faction.kit_val(f, "head_band", 1.0, look) > 0.5:
		_make_helmet_band(mat)



























const CLOTH_BAND_R: = 0.0685

const CLOTH_TILT: = 0.1


const CLOTH_KNOT: = Vector3(0.024, 0.024, 0.024)
const CLOTH_TAIL: = Vector3(0.007, 0.06, 0.018)



const CLOTH_BAND_UP: = 0.122
static var _cloth_weave: NoiseTexture2D = null
func _make_cloth_bands(f: int) -> void :


	if Faction.tape_mask(f, look) != "":
		return
	var mat_key: = "cloth%d" % team
	var mat: StandardMaterial3D = _prop_mats.get(mat_key)
	if mat == null:
		if _cloth_weave == null:
			var n: = FastNoiseLite.new()
			n.noise_type = FastNoiseLite.TYPE_CELLULAR
			n.frequency = 0.9
			_cloth_weave = NoiseTexture2D.new()
			_cloth_weave.width = 64
			_cloth_weave.height = 64
			_cloth_weave.seamless = true
			_cloth_weave.noise = n
		mat = StandardMaterial3D.new()
		mat.albedo_color = Faction.cloth_colour(f, team)
		mat.albedo_texture = _cloth_weave
		mat.roughness = 1.0
		mat.metallic = 0.0
		mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		mat.normal_enabled = true
		mat.normal_texture = _cloth_weave
		mat.normal_scale = 0.45
		mat.uv1_scale = Vector3(6.0, 2.0, 1.0)
		_prop_mats[mat_key] = mat


	var band_r: = Faction.kit_val(f, "cloth_band_r", CLOTH_BAND_R, look)



	var tied: = Faction.cloth_tied(f)
	var strip: = Faction.cloth_strip(f)
	var up: = CLOTH_BAND_UP if tied else ARM_BAND_UP
	for i in ARM_BAND_BONES.size():
		var att: = BoneAttachment3D.new()
		att.bone_name = ARM_BAND_BONES[i]
		_skel.add_child(att)



		var out: = -1.0 if i == 0 else 1.0
		var band: = MeshInstance3D.new()


		band.mesh = _shared_cyl(band_r * (0.94 if tied else 0.97), band_r, strip)
		band.position = Vector3(0, up, 0)
		band.rotation = Vector3(0.0, 0.0, out * CLOTH_TILT if tied else 0.0)
		band.material_override = mat
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		att.add_child(band)
		_mark_detail(band)
		if not tied:
			continue
		var knot: = MeshInstance3D.new()
		knot.mesh = _shared_box(CLOTH_KNOT)
		knot.position = Vector3(out * (band_r + CLOTH_KNOT.x * 0.3), CLOTH_BAND_UP, 0.0)
		knot.rotation = Vector3(PI * 0.25, 0.0, out * CLOTH_TILT)
		knot.material_override = mat
		knot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		att.add_child(knot)
		_mark_detail(knot)


		for t in 2:
			var tail: = MeshInstance3D.new()
			tail.mesh = _shared_box(CLOTH_TAIL)
			var splay: = (0.42 if t == 0 else -0.3)
			tail.position = Vector3(out * (CLOTH_BAND_R + 0.006), 
				CLOTH_BAND_UP - CLOTH_KNOT.y * 0.4 - CLOTH_TAIL.y * 0.4, 
				(0.009 if t == 0 else -0.009))

			tail.rotation = Vector3(splay, 0.0, out * -0.28)
			tail.material_override = mat
			tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			att.add_child(tail)
			_mark_detail(tail)






















const ARM_BAND_BONES: = ["LeftLowerArm", "RightLowerArm"]




const ARM_BAND_R: = 0.072
const ARM_BAND_H: = 0.062
const ARM_BAND_UP: = 0.095


























const HEAD_BAND_R: = 0.104
const HEAD_BAND_THICK: = 0.014
const HEAD_BAND_LONG: = 1.17
const HEAD_BAND_UP: = 0.138
const HEAD_BAND_BACK: = -0.028
func _make_helmet_band(mat: StandardMaterial3D) -> void :
	var head: = _skel.find_bone("Head")
	if head < 0:
		return
	var att: = BoneAttachment3D.new()
	att.bone_name = "Head"
	_skel.add_child(att)

	var ring: TorusMesh = _prop_meshes.get("headband")
	if ring == null:
		ring = TorusMesh.new()
		ring.inner_radius = HEAD_BAND_R - HEAD_BAND_THICK
		ring.outer_radius = HEAD_BAND_R + HEAD_BAND_THICK


		ring.rings = 20
		ring.ring_segments = 6
		_prop_meshes["headband"] = ring

	var band: = MeshInstance3D.new()
	band.mesh = ring



	var f: = Game.faction_of(team)
	var up: = Faction.kit_val(f, "head_band_up", HEAD_BAND_UP, look)
	var back: = Faction.kit_val(f, "head_band_back", HEAD_BAND_BACK, look)
	var r: = Faction.kit_val(f, "head_band_r", HEAD_BAND_R, look) / HEAD_BAND_R
	band.position = Vector3(0, up, back)
	band.scale = Vector3(r, 1.0, HEAD_BAND_LONG * r)
	band.material_override = mat
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	att.add_child(band)















func _make_launcher() -> void :
	if cls.rockets <= 0:
		return
	if cls.kind == SoldierClass.Kind.MANPADS and manpads == null:
		manpads = ManpadsGunner.new(self)
	var mount: = Node3D.new()
	mount.name = "RPG"
	_skel.add_child(mount)
	_pose.rpg_node = mount
	_rpg = mount
	if _make_rpg7(mount):
		return

	var steel: = _gun_metal("rpg_steel", Color(0.17, 0.18, 0.16), 0.6, 0.55)
	var wood: = _shared_mat("rpg_wood", Color(0.32, 0.22, 0.13), 0.0, 0.8)



	var tube: = MeshInstance3D.new()
	tube.mesh = _shared_cyl(0.038, 0.038, 0.84)
	tube.rotation_degrees = Vector3(90, 0, 0)
	tube.position = Vector3(0, 0, 0.14)
	tube.material_override = steel
	mount.add_child(tube)



	var bell: = MeshInstance3D.new()
	bell.mesh = _shared_cyl(0.038, 0.078, 0.2)
	bell.rotation_degrees = Vector3(90, 0, 0)
	bell.position = Vector3(0, 0, -0.37)
	bell.material_override = steel
	mount.add_child(bell)



	var head: = MeshInstance3D.new()
	head.mesh = _shared_capsule(0.075, 0.32)
	head.name = "Warhead"
	head.rotation_degrees = Vector3(90, 0, 0)
	head.position = Vector3(0, 0, 0.66)
	head.material_override = steel
	mount.add_child(head)

	var grip: = MeshInstance3D.new()
	grip.mesh = _shared_box(Vector3(0.045, 0.16, 0.06))
	grip.position = Vector3(0, -0.1, 0.02)
	grip.material_override = wood
	mount.add_child(grip)

	_rpg_muzzle = Marker3D.new()
	_rpg_muzzle.position = Vector3(0, 0, 0.82)
	mount.add_child(_rpg_muzzle)
	_rpg_warhead = head








const RPG_MODEL: = "res://Assets/models/rpg7.glb"


const VERBA_GRIP_R: = Vector3(0.0, -0.14, -0.03)
const VERBA_GRIP_L: = Vector3(0.03, -0.08, 0.24)


const RPG_WARHEAD_OUT: = 0.35




const RPG7_GRIP_R: = Vector3(0.0, -0.12, -0.05)
const RPG7_GRIP_L: = Vector3(0.04, -0.07, 0.11)
const RPG7_SLUNG_POS: = Vector3(-0.08, -0.03, -0.253)
const RPG7_SLUNG_AXIS: = Vector3(-0.32, 0.94, -0.1)








const RPG7_SLUNG_FOLD: = Vector3(-0.032, 0.094, -0.03)



const RPG7_CARRIER_BACK: = -0.072
const RPG7_CARRIER_FOLD: = Vector3(-0.032, 0.094, 0.0)






const RPG7_SLUNG_AIM: = Vector3(0.0, 0.0, -0.05)




const RPG7_DOWN_POS: = Vector3(-0.08, -0.03, -0.28)
const RPG7_DOWN_BACK: = -0.11














static var kit_boxes: = UserArgs.args.has("--kitboxes")










const WHIP_LEN: = 0.62
const WHIP_R0: = 0.0055
const WHIP_R1: = 0.002

const WHIP_BOW: = 0.085
const WHIP_COL: = Color(0.05, 0.052, 0.05)
var _rpg_sling: MeshInstance3D = null

var _rpg_sling_mesh: Mesh = null
var _rpg_sling_flat: Mesh = null
var _sling_shown: = true

var _carrier_shown: = true





const ROCKET_CARRIER_SIZE: = Vector3(0.3, 0.4, 0.15)
const ROCKET_CARRIER_POS: = Vector3(0.0, -0.15, -0.2)
const ROCKET_SLEEVE_SIZE: = Vector3(0.085, 0.36, 0.085)
const ROCKET_SLEEVE_POS: = Vector3(0.12, -0.17, -0.2)


func _make_rpg7(mount: Node3D) -> bool:


	var path: = ManpadsGunner.MODEL if manpads != null else RPG_MODEL
	if not weapon_models or not ResourceLoader.exists(path):
		return false
	var packed: = load(path) as PackedScene
	if packed == null:
		return false
	var tube: = packed.instantiate() as Node3D
	if tube == null:
		return false
	var u: = 1.0 / MODEL_SCALE
	tube.name = "Rpg7"
	tube.scale = Vector3.ONE * u
	mount.add_child(tube)
	var muzzle_at: = Vector3(0.0, 0.0, 0.195)
	var mz: = tube.get_node_or_null("Muzzle") as Node3D
	if mz != null:
		muzzle_at = mz.position
	var rocket: = tube.get_node_or_null("Rocket") as MeshInstance3D
	if rocket != null:


		rocket.position = muzzle_at
		_rpg_warhead = rocket
		_rpg_rocket_mesh = rocket.mesh
		_rpg_rocket_mat = rocket.get_active_material(0)

	_rpg_muzzle = Marker3D.new()
	_rpg_muzzle.position = (muzzle_at + Vector3(0.0, 0.0, RPG_WARHEAD_OUT)) * u
	mount.add_child(_rpg_muzzle)

	var rear: = -0.755
	var body: = tube.get_node_or_null("Launcher") as MeshInstance3D
	if body != null and body.mesh != null:
		var bb: = body.transform * body.mesh.get_aabb()
		rear = bb.position.z
	_rpg_venturi = Marker3D.new()
	_rpg_venturi.position = Vector3(0.0, 0.0, rear) * u
	mount.add_child(_rpg_venturi)
	_pose.rpg_seat = muzzle_at * u
	_pose.rpg_grip_r = RPG7_GRIP_R
	_pose.rpg_grip_l = RPG7_GRIP_L
	if manpads != null:



		_pose.rpg_grip_r = VERBA_GRIP_R
		_pose.rpg_grip_l = VERBA_GRIP_L
		_pose.rpg_aim_fire = ManpadsGunner.AIM_FIRE
		_pose.rpg_lay_pitch = ManpadsGunner.LAY_PITCH
		_pose.rpg_lay_yaw = ManpadsGunner.LAY_YAW
	_pose.rpg_slung_pos = RPG7_SLUNG_POS
	_pose.rpg_slung_axis = RPG7_SLUNG_AXIS
	_pose.rpg_slung_fold = RPG7_SLUNG_FOLD
	_pose.rpg_slung_aim = RPG7_SLUNG_AIM
	_pose.rpg_down_pos = RPG7_DOWN_POS
	_pose.rpg_down_fold = SoldierPose.RPG_SLUNG_FOLD

	if _rpg_rocket_mesh != null and cls.rockets > 1:
		var held: = Node3D.new()
		held.name = "RpgRound"
		_skel.add_child(held)
		var mi: = MeshInstance3D.new()
		mi.mesh = _rpg_rocket_mesh
		mi.material_override = _rpg_rocket_mat
		mi.scale = Vector3.ONE * u
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		held.add_child(mi)
		held.visible = false
		_rpg_round = held
		_pose.rpg_round_node = held
	return true











func _make_rocket_carrier(back: = -0.2) -> bool:
	_rpg_spares.clear()
	if _rpg_rocket_mesh == null or cls.rockets <= 1:
		return false
	var u: = 1.0 / MODEL_SCALE
	var spares: = mini(cls.rockets - 1, 3)
	var big: = cls.has_pack
	var size: Vector3 = ROCKET_CARRIER_SIZE if big else ROCKET_SLEEVE_SIZE
	var holder: = MeshInstance3D.new()
	holder.name = "RocketCarrier"
	_rocket_holder = holder


	if kit_boxes:
		holder.mesh = _shared_box(size)
		holder.material_override = _shared_mat("pack%s" % cls.pack_color, 
			cls.pack_color, 0.0, 0.92) if big\
			else _shared_mat("rocket_sleeve", Color(0.27, 0.28, 0.21), 0.0, 0.92)
	holder.position = ROCKET_CARRIER_POS if big else ROCKET_SLEEVE_POS

	holder.position.z = back
	holder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var upright: = Basis(Vector3.RIGHT, - PI * 0.5)
	for i in spares:
		var r: = MeshInstance3D.new()
		r.name = "SpareRound%d" % i
		r.mesh = _rpg_rocket_mesh
		r.material_override = _rpg_rocket_mat
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var lat: = (float(i) - float(spares - 1) * 0.5) * 0.092


		var splay: = Basis(Vector3.BACK, - lat * 1.4) * Basis(Vector3.RIGHT, -0.08)
		r.transform = Transform3D((splay * upright).scaled(Vector3.ONE * u), 
			Vector3(lat, size.y * 0.5 - 0.015, 0.0))
		holder.add_child(r)
		_rpg_spares.append(r)
	_pack_nodes.append(holder)
	_mark_detail(holder)



	if big:
		_pose.rpg_slung_back = RPG7_CARRIER_BACK
		_pose.rpg_slung_fold = RPG7_CARRIER_FOLD


		_pose.rpg_slung_aim = Vector3.ZERO
		_pose.rpg_down_pos = RPG7_DOWN_POS + Vector3(0.0, 0.0, RPG7_DOWN_BACK)
	else:
		_pose.rpg_slung_back = 0.0
	return big





















const SLING_PATH: = [
	Vector3(-0.155, 0.235, -0.145), 
	Vector3(-0.155, 0.272, -0.08), 
	Vector3(-0.15, 0.278, -0.02), 
	Vector3(-0.145, 0.24, 0.045), 
	Vector3(-0.13, 0.17, 0.088), 
	Vector3(-0.09, 0.09, 0.11), 
	Vector3(-0.04, 0.02, 0.205), 
	Vector3(0.04, -0.08, 0.208), 
	Vector3(0.12, -0.18, 0.19), 
	Vector3(0.19, -0.26, 0.12), 
	Vector3(0.235, -0.31, 0.01), 
	Vector3(0.235, -0.34, -0.09), 
	Vector3(0.19, -0.36, -0.17), 
	Vector3(0.13, -0.38, -0.23), 
]
const SLING_WIDTH: = 0.032
const SLING_THICK: = 0.01

const SLING_T_UP: = 0.2
const SLING_T_DOWN: = -0.42
static var _sling_meshes: = {}


func _make_rpg_sling() -> void :
	if _rpg == null or _rpg.get_node_or_null("Rpg7") == null:
		return
	var ax: = _pose.rpg_slung_axis.normalized()
	var at: = _pose.rpg_slung_pos + Vector3(0.0, 0.0, _pose.rpg_slung_back)\
	- SoldierPose.KIT_OFFSET
	var mesh: = _sling_mesh(at, ax)




	var flat: = Vector3(ax.x, ax.y, 0.0)
	_rpg_sling_mesh = mesh
	_rpg_sling_flat = _sling_mesh(at, flat.normalized()) if flat.length_squared() > 0.0001 else mesh
	var sling: = MeshInstance3D.new()
	sling.name = "RpgSling"
	sling.mesh = mesh

	sling.set_meta(&"kit_back", 0.0)
	var mat: StandardMaterial3D = _prop_mats.get("rpg_sling")
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.085, 0.085, 0.07)
		mat.roughness = 0.92

		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_prop_mats["rpg_sling"] = mat
	sling.material_override = mat
	sling.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pack_nodes.append(sling)
	_rpg_sling = sling
	_sling_shown = true




static func _sling_mesh(at: Vector3, ax: Vector3) -> ArrayMesh:
	var key: = "%s|%s" % [at, ax]
	var mesh: ArrayMesh = _sling_meshes.get(key)
	if mesh == null:
		var path: Array[Vector3] = [at + ax * SLING_T_UP]
		for p in SLING_PATH:
			path.append(p)
		path.append(at + ax * SLING_T_DOWN)
		mesh = _sling_band(path)
		_sling_meshes[key] = mesh
	return mesh




static func _sling_band(path: Array[Vector3]) -> ArrayMesh:
	var n: = path.size()
	var rings: Array = []
	for i in n:
		var p: Vector3 = path[i]
		var t: Vector3 = (path[mini(i + 1, n - 1)] - path[maxi(i - 1, 0)]).normalized()
		var out: = Vector3(p.x, maxf(p.y - 0.12, 0.0) * 1.5, p.z + 0.02)
		out = (out - t * out.dot(t)).normalized()
		var w: = t.cross(out).normalized() * (SLING_WIDTH * 0.5)
		var o: = out * SLING_THICK
		rings.append([p - w, p + w, p + w + o, p - w + o])
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n - 1:
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		for f in 4:
			var g: = (f + 1) % 4
			st.add_vertex(a[f])
			st.add_vertex(b[f])
			st.add_vertex(b[g])
			st.add_vertex(a[f])
			st.add_vertex(b[g])
			st.add_vertex(a[g])
	st.generate_normals()
	return st.commit()



func _make_pistol() -> void :
	var mount: = Node3D.new()
	mount.name = "Pistol"
	_skel.add_child(mount)
	_pose.pistol_node = mount
	_pistol = mount

	var steel: = _gun_metal("pistol_steel", Color(0.13, 0.13, 0.15), 0.65, 0.4)

	var slide: = MeshInstance3D.new()
	slide.mesh = _shared_box(Vector3(0.032, 0.055, 0.2))
	slide.position = Vector3(0, 0.01, 0.06)
	slide.material_override = steel
	mount.add_child(slide)

	var butt: = MeshInstance3D.new()
	butt.mesh = _shared_box(Vector3(0.03, 0.115, 0.045))
	butt.position = Vector3(0, -0.07, 0.0)
	butt.rotation_degrees = Vector3(-14, 0, 0)
	butt.material_override = steel
	mount.add_child(butt)
	mount.visible = false

















const PACK_SIZE: = Vector3(0.28, 0.3, 0.16) if Game.USE_NEW_SOLDIER\
else Vector3(0.3, 0.34, 0.17)
const PACK_UP: = -0.1 if Game.USE_NEW_SOLDIER else 0.02
func _make_kit() -> void :







	var back: = Faction.kit_val(Game.faction_of(team), "pack_back", -0.2, look)
	_back = back
	if _rpg != null:
		_pose.rpg_slung_pos.z += back + 0.2



	_pose.back_rig = maxf(0.0, - back - 0.016) * MODEL_SCALE
	var carrier: = _make_rocket_carrier(back)


	_make_rpg_sling()



	if kit_boxes and cls.has_pack and not carrier\
	and Faction.kit_val(Game.faction_of(team), "pack", 1.0, look) > 0.5:
		var pack: = MeshInstance3D.new()
		pack.mesh = _shared_box(PACK_SIZE)



		pack.material_override = _shared_mat("pack%s" % cls.pack_color, 
			cls.pack_color, 0.0, 0.92)



		pack.position = Vector3(0, Faction.kit_val(Game.faction_of(team), "pack_up", 
			PACK_UP, look), back)
		pack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_pack_nodes.append(pack)
		_mark_detail(pack)




	if cls.kind == SoldierClass.Kind.DRONE:
		var amat: = _shared_mat("radio_whip", WHIP_COL, 0.0, 0.62)
		for s in [-1.0, 1.0]:
			var ant: = MeshInstance3D.new()
			ant.material_override = amat
			ant.mesh = _whip_mesh()
			ant.scale = Vector3.ONE * 0.72
			ant.rotation_degrees = Vector3(-10, 0, 17.0 * s)
			ant.position = Vector3(0.1 * s, 0.12, -0.22)
			_mark_detail(ant)
			ant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_pack_nodes.append(ant)














	if cls.kind == SoldierClass.Kind.MORTAR:
		var tube: = MeshInstance3D.new()
		tube.mesh = _shared_cyl(0.036, 0.042, 0.86)
		tube.material_override = _shared_mat("mortar_tube", 
			Color(0.13, 0.14, 0.12), 0.25, 0.55)


		tube.rotation_degrees = Vector3(14.0, 0.0, 24.0)
		tube.position = Vector3(-0.03, 0.13, -0.22)
		tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_pack_nodes.append(tube)
		_slung_tube.append(tube)
		var plate: = MeshInstance3D.new()


		if kit_boxes:
			plate.mesh = _shared_box(Vector3(0.26, 0.26, 0.045))
			plate.material_override = _shared_mat("mortar_plate", 
				Color(0.16, 0.17, 0.15), 0.2, 0.62)
		plate.position = Vector3(0.09, -0.14, -0.24)
		plate.rotation_degrees = Vector3(0.0, 0.0, 12.0)
		plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_pack_nodes.append(plate)
		_slung_tube.append(plate)

	for n in _pack_nodes:
		_mount_kit(n)



















	_pose.kit_nodes = _pack_nodes
	set_leader(is_leader)
	_rpg_loaded = rockets > 0
	_refresh_rocket_kit()




func _mount_kit(n: Node3D) -> void :
	n.set_meta(&"kit_rest", Transform3D(n.basis, n.position))
	_skel.add_child(n)









func set_leader(v: bool) -> void :
	is_leader = v
	if _skel == null:
		return
	var have: = _radio != null
	if v == have:
		return
	if not v:
		for n in _radio_nodes:
			_pack_nodes.erase(n)




			_detail.erase(n)
			n.queue_free()
		_radio_nodes.clear()
		_radio = null
		return


	_radio = MeshInstance3D.new()



	if kit_boxes:
		_radio.mesh = _shared_box(Vector3(0.22, 0.28, 0.14))
		_radio.material_override = _shared_mat("radio_box", 
			Color(0.13, 0.14, 0.13), 0.0, 0.85)
	_radio.position = Vector3(-0.02, 0.06, -0.21)


	_mark_detail(_radio)



	var whip: = MeshInstance3D.new()
	whip.mesh = _whip_mesh()
	whip.material_override = _shared_mat("radio_whip", WHIP_COL, 0.0, 0.62)
	whip.rotation_degrees = Vector3(-6, 0, 0)
	whip.position = Vector3(0.09, 0.1, -0.22)
	_mark_detail(whip)

	_radio_nodes = [_radio, whip]
	for n in _radio_nodes:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_pack_nodes.append(n)
		_mount_kit(n)


func _build_anim_tree(ap: AnimationPlayer, anims: AnimationLibrary) -> void :



	SIGN_TAKE.warm()
	ap.add_animation_library(&"robot", anims)
	_anims = anims

	var tree: = AnimationNodeBlendTree.new()





	var loco: = AnimationNodeBlendSpace2D.new()
	loco.min_space = Vector2( - RUN_SPEED, - RUN_SPEED)
	loco.max_space = Vector2(RUN_SPEED, RUN_SPEED)
	loco.blend_mode = AnimationNodeBlendSpace2D.BLEND_MODE_INTERPOLATED



	var v: int = int(net_variety.get("v", _variant_seq))
	if net_variety.is_empty():
		_variant_seq += 1
	_variety_v = v







	run_style = v % 4
	var free_arm: bool = run_style == SoldierPose.RunStyle.ONE_HAND_LOW\
	or run_style == SoldierPose.RunStyle.ONE_HAND_HIGH




	var run_clip: = ""
	if net_variety.has("run"):
		run_clip = str(net_variety.run)
	elif free_arm:
		run_clip = _pick(RUN_FREE_VARIANTS, anims, _free_seq)
		_free_seq += 1
	else:
		run_clip = _pick(RUN_VARIANTS, anims, _gun_seq)
		_gun_seq += 1
	_run_clip = run_clip
	_walk_variant = (v / 2) % WALK_VARIANTS.size()
	var walk_clip: String = WALK_VARIANTS[_walk_variant]
	if net_variety.has("jog"):
		_jog_clip = str(net_variety.jog)
	else:
		_jog_clip = _pick(JOG_VARIANTS, anims, _jog_seq)
		_jog_seq += 1
	_measure_gait(anims, run_clip)




	if net_variety.has("idle"):
		_idle_clip = str(net_variety.idle)
	else:
		_idle_clip = _pick(IDLE_VARIANTS, anims, _idle_seq)
		_idle_seq += 1
	loco.add_blend_point(_clip(_idle_clip), Vector2(0.0, 0.0), -1, &"idle")
	_idle_point = loco.get_blend_point_count() - 1
	loco.add_blend_point(_clip(walk_clip), Vector2(0.0, WALK_SPEED), -1, &"walk")
	_walk_point = loco.get_blend_point_count() - 1




	_loco = loco


	if _jog_clip != "":
		loco.add_blend_point(_clip(_jog_clip), Vector2(0.0, GaitAnim.JOG_SPEED), 
			-1, &"jog")
		_loco = loco
		_jog_point = loco.get_blend_point_count() - 1
	loco.add_blend_point(_clip(run_clip), Vector2(0.0, RUN_SPEED), -1, &"run")
	loco.add_blend_point(_clip("strafe_back"), Vector2(0.0, - STRAFE_SPEED), -1, &"back")


	loco.add_blend_point(_clip("strafe_left"), Vector2(STRAFE_SPEED, 0.0), -1, &"right")
	loco.add_blend_point(_clip("strafe_right"), Vector2( - STRAFE_SPEED, 0.0), -1, &"left")

	var hit: = AnimationNodeOneShot.new()
	hit.fadein_time = 0.04
	hit.fadeout_time = 0.18


	var pace: = AnimationNodeTimeScale.new()

	tree.add_node("loco", loco)
	tree.add_node("pace", pace)
	tree.add_node("hit", hit)
	tree.add_node("flinch", _clip("flinch1"))




	tree.add_node("downclip", _clip("Idlecombat"))
	tree.add_node("dmix", AnimationNodeBlend2.new())
	_add_crouch_walk(tree, loco, anims)
	tree.connect_node("hit", 0, "pace")
	tree.connect_node("hit", 1, "flinch")



	var stand: = "hit"
	_wall_tree_ok = WALL_TAKE.enabled and anims != null\
	and anims.has_animation(&"wall_back_r") and anims.has_animation(&"wall_back_l")
	if _wall_tree_ok:
		var wa: = _clip("wall_back_r")
		var wh: = AnimationNodeTimeScale.new()
		var ws: = AnimationNodeTimeSeek.new()
		ws.explicit_elapse = false
		tree.add_node("wact", wa)
		tree.add_node("whold", wh)
		tree.add_node("wseek", ws)
		tree.connect_node("whold", 0, "wact")
		tree.connect_node("wseek", 0, "whold")
		tree.add_node("wmix", AnimationNodeBlend2.new())
		tree.connect_node("wmix", 0, "hit")
		tree.connect_node("wmix", 1, "wseek")
		_wact_node = wa
		_wact_clip = &"wall_back_r"
		stand = "wmix"





	_rope_tree_ok = ROPE_TAKE.enabled and anims != null\
	and anims.has_animation(&"rope_throw") and anims.has_animation(&"rope_pull_r")\
	and anims.has_animation(&"rope_pull_l")
	if _rope_tree_ok:
		for i in 2:
			var ra: = _clip("rope_throw")
			var rh: = AnimationNodeTimeScale.new()
			var rs: = AnimationNodeTimeSeek.new()
			rs.explicit_elapse = false
			tree.add_node("ract%d" % i, ra)
			tree.add_node("rhold%d" % i, rh)
			tree.add_node("rseek%d" % i, rs)
			tree.connect_node("rhold%d" % i, 0, "ract%d" % i)
			tree.connect_node("rseek%d" % i, 0, "rhold%d" % i)
			_ract_node[i] = ra
			_ract_clip[i] = &"rope_throw"
		tree.add_node("rab", AnimationNodeBlend2.new())
		tree.connect_node("rab", 0, "rseek0")
		tree.connect_node("rab", 1, "rseek1")
		tree.add_node("rmix", AnimationNodeBlend2.new())
		tree.connect_node("rmix", 0, stand)
		tree.connect_node("rmix", 1, "rab")
		stand = "rmix"



	_ktake_ok = COVER_TAKE.ready() and anims != null\
	and anims.has_animation(StringName(String(COVER_TAKE.take("lo_hold_r").baked)))
	if _ktake_ok:
		var first: = String(COVER_TAKE.take("lo_hold_r").baked)
		for i in 2:
			var ka: = _clip(first)
			var kh: = AnimationNodeTimeScale.new()
			var ks: = AnimationNodeTimeSeek.new()
			ks.explicit_elapse = false
			tree.add_node("kact%d" % i, ka)
			tree.add_node("khold%d" % i, kh)
			tree.add_node("kseek%d" % i, ks)
			tree.connect_node("khold%d" % i, 0, "kact%d" % i)
			tree.connect_node("kseek%d" % i, 0, "khold%d" % i)
			_kact_node[i] = ka
			_kact_clip[i] = StringName(first)
		tree.add_node("kab", AnimationNodeBlend2.new())
		tree.connect_node("kab", 0, "kseek0")
		tree.connect_node("kab", 1, "kseek1")
		tree.add_node("kmix", AnimationNodeBlend2.new())
		tree.connect_node("kmix", 0, stand)
		tree.connect_node("kmix", 1, "kab")
		stand = "kmix"






	_prone_tree_ok = ProneAnim.enabled and anims != null\
	and anims.has_animation(&"prone_idle")
	if _prone_tree_ok:
		var pidle: = _clip("prone_idle")
		var prate: = AnimationNodeTimeScale.new()
		tree.add_node("pidle", pidle)
		tree.add_node("prate", prate)
		tree.connect_node("prate", 0, "pidle")
		for i in 2:
			var a: = _clip("prone_idle")
			var hold: = AnimationNodeTimeScale.new()
			var seek: = AnimationNodeTimeSeek.new()
			seek.explicit_elapse = false
			tree.add_node("pact%d" % i, a)
			tree.add_node("phold%d" % i, hold)
			tree.add_node("pseek%d" % i, seek)
			tree.connect_node("phold%d" % i, 0, "pact%d" % i)
			tree.connect_node("pseek%d" % i, 0, "phold%d" % i)
			_pact_node[i] = a
			_pact_clip[i] = &"prone_idle"
		tree.add_node("pab", AnimationNodeBlend2.new())
		tree.connect_node("pab", 0, "pseek0")
		tree.connect_node("pab", 1, "pseek1")
		tree.add_node("pact", AnimationNodeBlend2.new())
		tree.connect_node("pact", 0, "prate")
		tree.connect_node("pact", 1, "pab")
		tree.add_node("pmix", AnimationNodeBlend2.new())
		tree.connect_node("pmix", 0, stand)
		tree.connect_node("pmix", 1, "pact")
		tree.connect_node("dmix", 0, "pmix")
	else:
		tree.connect_node("dmix", 0, stand)
	tree.connect_node("dmix", 1, "downclip")
	tree.connect_node("output", 0, "dmix")

	_tree = AnimationTree.new()
	_tree.tree_root = tree

	_dmix_set = -1.0
	_loco_set_ok = false
	_pmix_set = -1.0
	if cover_body != null:
		cover_body._kmix_set = -1.0
	add_child(_tree)
	_tree.anim_player = _tree.get_path_to(ap)



	_tree.active = true















	_tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_cadence = float(net_variety.get("cadence", 
		1.0 + randf_range( - CADENCE_SPREAD, CADENCE_SPREAD)))
	_tree.set("parameters/pace/scale", _cadence)
	if _cloco_ok:
		_tree.set("parameters/cmix/blend_amount", 0.0)
	if _prone_tree_ok:

		_tree.set("parameters/phold0/scale", 0.0)
		_tree.set("parameters/phold1/scale", 0.0)
		_tree.set("parameters/prate/scale", _cadence)
		_tree.set("parameters/pmix/blend_amount", 0.0)
		_tree.set("parameters/pact/blend_amount", 0.0)
	if _wall_tree_ok:

		_tree.set("parameters/whold/scale", 0.0)
		_tree.set("parameters/wmix/blend_amount", 0.0)

	if _rope_tree_ok:

		_tree.set("parameters/rhold0/scale", 0.0)
		_tree.set("parameters/rhold1/scale", 0.0)
		_tree.set("parameters/rab/blend_amount", 0.0)
		_tree.set("parameters/rmix/blend_amount", 0.0)
	if _ktake_ok:

		_tree.set("parameters/khold0/scale", 0.0)
		_tree.set("parameters/khold1/scale", 0.0)
		_tree.set("parameters/kab/blend_amount", 0.0)
		_tree.set("parameters/kmix/blend_amount", 0.0)































func _measure_gait(anims: AnimationLibrary, run_clip: String) -> void :
	if anims == null or not anims.has_animation(run_clip):
		return
	var cycle: float = anims.get_animation(run_clip).length
	if cycle <= 0.001:
		return




	_gait_per_m = TAU / (RUN_SPEED * cycle)
















static func _pick(list: Array, anims: AnimationLibrary, seq: int) -> String:
	if list.is_empty():
		return ""
	for i in list.size():
		var n: String = list[(seq + i) % list.size()]
		if anims != null and anims.has_animation(n):
			return n
	return ""
























func set_escort_gait() -> void :
	if _escort_point >= 0 or _loco == null or _anims == null:
		return


	if drag_mate_on():
		return
	if not _anims.has_animation(ESCORT_CROUCH):
		return
	_loco.add_blend_point(_clip(ESCORT_CROUCH), 
		Vector2(0.0, - GaitAnim.ESCORT_SPEED), -1, &"escort")
	_escort_point = _loco.get_blend_point_count() - 1













func clear_escort_gait() -> void :
	if _escort_point < 0 or _loco == null:
		return

	if _escort_point == _loco.get_blend_point_count() - 1:
		_pop_loco_point(_escort_point)
	_escort_point = -1



















func _pop_loco_point(i: int) -> void :
	_loco.remove_blend_point(i)
	_loco.auto_triangles = false
	_loco.auto_triangles = true

















func set_guard_gait() -> void :
	if _loco == null or _anims == null:
		return
	clear_escort_gait()
	if _guard_point < 0 and _anims.has_animation(GUARD_WALK):
		_loco.add_blend_point(_clip(GUARD_WALK), 
			Vector2(0.0, GaitAnim.GUARD_SPEED), -1, &"guard")
		_guard_point = _loco.get_blend_point_count() - 1
	if not _guard_idle and _idle_point >= 0\
	and _anims.has_animation(GUARD_IDLE):
		_loco.set_blend_point_node(_idle_point, _clip(GUARD_IDLE))
		_guard_idle = true




func clear_guard_gait() -> void :
	if _loco == null:
		return
	if _guard_point >= 0 and _guard_point == _loco.get_blend_point_count() - 1:
		_pop_loco_point(_guard_point)
	_guard_point = -1
	if _guard_idle:
		_guard_idle = false
		if _idle_point >= 0:
			_loco.set_blend_point_node(_idle_point, _clip(_idle_now()))



func guard_gait_on() -> bool:
	return _guard_point >= 0






func set_carry_gait() -> void :
	if carrying:
		return
	clear_escort_gait()
	carrying = true


func clear_carry_gait() -> void :
	carrying = false


















func escort_clip_weight() -> float:
	if _escort_point < 0:
		return 0.0
	var v: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)
	var back: = (global_transform.basis.inverse() * v).z
	if back <= 0.0:
		return 0.0
	if back <= GaitAnim.ESCORT_SPEED:
		return back / GaitAnim.ESCORT_SPEED
	if back >= STRAFE_SPEED:
		return 0.0
	return (STRAFE_SPEED - back) / (STRAFE_SPEED - GaitAnim.ESCORT_SPEED)




















func set_hurt_gait() -> void :
	if _hurt_gait or _loco == null or _jog_point < 0:
		return
	if _anims == null or not _anims.has_animation(HURT_JOG):
		return
	_hurt_gait = true
	_loco.set_blend_point_node(_jog_point, _clip(HURT_JOG))






func clear_hurt_gait() -> void :
	if not _hurt_gait or _loco == null or _jog_point < 0:
		return
	if _jog_clip == "" or _anims == null or not _anims.has_animation(_jog_clip):
		return
	_hurt_gait = false
	_loco.set_blend_point_node(_jog_point, _clip(_jog_clip))













const CW_KEYS: = ["cw_fwd", "cw_fl", "cw_fr", "cw_right", "cw_left", "cw_back", 
	"cw_slow_fwd", "cw_slow_back", "cw_slow_right", "cw_slow_left"]
var _cloco_ok: = false
var _crouch_walk_w: = 0.0
var _crouch_walk_set: = -1.0


func _add_crouch_walk(tree: AnimationNodeBlendTree, loco: AnimationNodeBlendSpace2D, 
		anims: AnimationLibrary) -> void :
	_cloco_ok = anims != null
	if _cloco_ok:
		for k in CW_KEYS:
			if not anims.has_animation(StringName(k)):
				_cloco_ok = false
				break
	if not _cloco_ok:
		tree.connect_node("pace", 0, "loco")
		return
	var cl: = AnimationNodeBlendSpace2D.new()
	cl.min_space = loco.min_space
	cl.max_space = loco.max_space
	cl.blend_mode = AnimationNodeBlendSpace2D.BLEND_MODE_INTERPOLATED
	var s: = GaitAnim.CROUCH_WALK_SPEED
	var r: = GaitAnim.CROUCH_RUN_SPEED
	var d: = r * 0.7071


	cl.add_blend_point(_clip(_idle_clip), Vector2.ZERO, -1, &"idle")
	cl.add_blend_point(_clip("cw_slow_fwd"), Vector2(0.0, s), -1, &"slow_fwd")
	cl.add_blend_point(_clip("cw_slow_back"), Vector2(0.0, - s), -1, &"slow_back")
	cl.add_blend_point(_clip("cw_slow_right"), Vector2(s, 0.0), -1, &"slow_right")
	cl.add_blend_point(_clip("cw_slow_left"), Vector2( - s, 0.0), -1, &"slow_left")
	cl.add_blend_point(_clip("cw_fwd"), Vector2(0.0, r), -1, &"fwd")
	cl.add_blend_point(_clip("cw_fl"), Vector2( - d, d), -1, &"fl")
	cl.add_blend_point(_clip("cw_fr"), Vector2(d, d), -1, &"fr")
	cl.add_blend_point(_clip("cw_right"), Vector2(r, 0.0), -1, &"right")
	cl.add_blend_point(_clip("cw_left"), Vector2( - r, 0.0), -1, &"left")
	cl.add_blend_point(_clip("cw_back"), Vector2(0.0, - r), -1, &"back")
	tree.add_node("cloco", cl)
	tree.add_node("cmix", AnimationNodeBlend2.new())
	tree.connect_node("cmix", 0, "loco")
	tree.connect_node("cmix", 1, "cloco")
	tree.connect_node("pace", 0, "cmix")


func _clip(n: String) -> AnimationNodeAnimation:
	var a: = AnimationNodeAnimation.new()
	a.animation = "robot/" + n
	return a







func _confine_to_arena() -> void :
	if not _full_game() or game.arena == null or carrier != null:
		return


	if BasementWalk.any and BasementWalk.holds(self):
		return
	var edge: float = game.arena.half - 0.45
	var p: = global_position
	var bounded: = Vector3(clampf(p.x, - edge, edge), p.y, clampf(p.z, - edge, edge))
	if bounded.x != p.x:
		velocity.x = 0.0
		_knock_vel.x = 0.0
	if bounded.z != p.z:
		velocity.z = 0.0
		_knock_vel.z = 0.0
	if bounded != p:
		global_position = bounded

	if Terraces.on and (Engine.get_physics_frames() + _anim_phase) % RockGuard.ASK_EVERY == 0\
	and RockGuard.out_of_rock(self, bounded):
		bounded.y = global_position.y














	if push_guard_on and _last_tick_y != INF and _last_tick_y > -0.3 and bounded.y < _last_tick_y - 0.6 and bounded.y > -2.2\
	and not traversing_ladder() and not traversing_trench() and not ragdoll_driving()\
	and not blast_helpless() and not dead and _fall_tween == null\
	and not vault_committed() and not diving() and not cover_entry_active():
		var back: = Vector3(bounded.x, _last_tick_y, bounded.z)
		if game.get("map") != null:
			var cell: Vector2i = game.map.nearest_free(back)
			var w: Vector3 = game.map.fine_to_world(cell.x, cell.y)
			if Vector2(w.x - back.x, w.z - back.z).length() < 6.0:
				back.x = w.x
				back.z = w.z
		if not TickCrew.phase or TickCrew.tally(&"Soldier.pushed_under"):
			pushed_under += 1
		print("[pushed] %s (%s) went %.2f m down in one tick at %v (from y=%.2f): back on the deck at %v | state=%s digging=%s dig_cell=%s trench=%s phase=%.2f in_trench=%s crouch=%.2f floor=%s vy=%.1f crawl=%s melee=%s" % [name, 
			Game.TEAM_NAME[team % Game.TEAM_NAME.size()], _last_tick_y - bounded.y, bounded.round(), _last_tick_y, back.round(), 
			brain.state_name() if brain != null else "-", str(digging), str(brain.dig_cell) if brain != null else "-", 
			str(traversing_trench()), trench_traverse_phase, str(brain.in_trench()) if brain != null else "-", 
			crouch_amount, str(is_on_floor()), velocity.y, str(crawling), str(in_melee)])
		global_position = back
		bounded = back
		velocity = Vector3.ZERO
		_knock_vel = Vector3.ZERO
		reset_physics_interpolation()


	if channel_keep_on and bounded.y < -0.5 and bounded.y > - TrenchNet.DEPTH - 0.6\
	and game.get("trench") != null and game.trench.runs != null:
		var cs: float = game.trench.runs.sdf(bounded.x, bounded.z)
		if cs < - CHANNEL_IN:
			_chan_at = Vector2(bounded.x, bounded.z)
		elif cs > 0.0 and _chan_at != Vector2.INF and not digging and not traversing_trench()\
		and not traversing_ladder() and not ragdoll_driving() and not blast_helpless() and not dead\
		and _fall_tween == null and Vector2(bounded.x, bounded.z).distance_to(_chan_at) < CHANNEL_BACK\
		and (game.get("tunnels") == null or not game.tunnels.cells.has(game.tunnels.cell_of(bounded))):
			bounded.x = _chan_at.x
			bounded.z = _chan_at.y
			if bounded.y < - TrenchNet.DEPTH:
				bounded.y = - TrenchNet.DEPTH + 0.03
				velocity.y = 0.0
			global_position = bounded
			velocity.x = 0.0
			velocity.z = 0.0
			_knock_vel.x = 0.0
			_knock_vel.z = 0.0
			if not TickCrew.phase or TickCrew.tally(&"Soldier.channel_kept"):
				channel_kept += 1
	elif bounded.y >= -0.5:
		_chan_at = Vector2.INF









	if bounded.y < - TrenchNet.DEPTH - 0.15 and bounded.y > TunnelNet.BELOW_Y - 0.6\
	and game.get("trench") != null and game.trench.runs != null\
	and game.trench.runs.owns(bounded.x, bounded.z)\
	and (game.get("tunnels") == null or not game.tunnels.cells.has(game.tunnels.cell_of(bounded)))\
	and not traversing_ladder() and not _on_ground_below_deck(bounded):
		var in_channel: bool = game.trench.runs.contains(Vector3(bounded.x, - TrenchNet.DEPTH, bounded.z))
		if not TickCrew.phase or TickCrew.tally(&"Soldier.pushed_under"):
			pushed_under += 1


		var set_down: Vector3 = _lift_ground(bounded) if lift_loop_on and not in_channel and _lift_looping(bounded)\
		else Vector3.INF
		if set_down != Vector3.INF:
			if not TickCrew.phase or TickCrew.tally(&"Soldier.lift_loops"):
				lift_loops += 1
			print("[pushed] %s (%s) under the trench ground at %v, lifted %d times there: set down on the ground at %v" % [
				name, Game.TEAM_NAME[team % Game.TEAM_NAME.size()], bounded.round(), _lift_n, set_down.round()])
			_lift_n = 0
			global_position = set_down
			bounded = set_down
			velocity = Vector3.ZERO
			_knock_vel = Vector3.ZERO
			reset_physics_interpolation()
		else:
			print("[pushed] %s (%s) under the trench ground at %v: lifted onto the %s%s" % [name, 
				Game.TEAM_NAME[team % Game.TEAM_NAME.size()], bounded.round(), "floor" if in_channel else "deck", 
				(" (began at %v)" % _fall_from.round()) if _fall_from != Vector3.INF else ""])
			global_position.y = ( - TrenchNet.DEPTH + 0.03) if in_channel else 0.03
			bounded.y = global_position.y
			velocity.y = 0.0
			_knock_vel.y = 0.0
			reset_physics_interpolation()


	if _last_tick_y != INF and _last_tick_y >= -0.25 and bounded.y < -0.25:
		_fall_from = Vector3(bounded.x, _last_tick_y, bounded.z)
	elif bounded.y >= -0.25:
		_fall_from = Vector3.INF
	_last_tick_y = bounded.y





	if bounded.y < -0.25 and bounded.y > -1.6 and is_on_floor() and velocity.y < -3.0\
	and _probe_notes < 24 and _full_game() and game.get("trench") != null\
	and game.trench.runs != null and not game.trench.runs.contains(bounded)\
	and (game.get("tunnels") == null or not game.tunnels.below(bounded)):
		_probe_notes += 1
		print("[probe] %s falling on a 'floor' at %v vy=%.1f owns=%s sdf=%.2f slides=%d normal=%s" % [name, 
			bounded.round(), velocity.y, str(game.trench.runs.owns(bounded.x, bounded.z)), 
			game.trench.runs.sdf(bounded.x, bounded.z), get_slide_collision_count(), 
			str(get_floor_normal().snapped(Vector3(0.01, 0.01, 0.01)))])
	if bounded.y < -8.0 or (bounded != p and bounded.y < -0.2)\
	or (bounded.y < -0.2 and not is_on_floor()\
	and (Engine.get_physics_frames() + _anim_phase) % 8 == 0):









		var top: = 0.25
		if bounded.y < TunnelNet.BELOW_Y:
			top = TunnelNet.FLOOR + TunnelNet.WALL_H - 0.1
		var q: = PhysicsRayQueryParameters3D.create(
			Vector3(bounded.x, top, bounded.z), Vector3(bounded.x, -8.0, bounded.z), LAYER_WORLD)
		q.exclude = [get_rid()]
		var hit: = get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty() and top > 0.0 and _probe_notes < 24 and _full_game()\
		and game.get("trench") != null and game.trench.runs != null:
			_probe_notes += 1
			print("[probe] %s ray from %.2f found nothing at %v owns=%s contains=%s sdf=%.2f" % [name, top, 
				bounded.round(), str(game.trench.runs.owns(bounded.x, bounded.z)), 
				str(game.trench.runs.contains(bounded)), game.trench.runs.sdf(bounded.x, bounded.z)])
		if not hit.is_empty() and hit.position.y > bounded.y + 0.12:
			global_position.y = hit.position.y + 0.02
			velocity.y = 0.0
			_knock_vel.y = 0.0
			reset_physics_interpolation()
		elif bounded.y < TunnelNet.FLOOR - 1.0:







			var q2: = PhysicsRayQueryParameters3D.create(
				Vector3(bounded.x, 0.25, bounded.z), Vector3(bounded.x, TunnelNet.FLOOR - 1.0, bounded.z), 
				LAYER_WORLD)
			q2.exclude = [get_rid()]
			var hit2: = get_world_3d().direct_space_state.intersect_ray(q2)
			var y: float = hit2.position.y + 0.02 if not hit2.is_empty() else 0.05
			global_position.y = y
			velocity.y = 0.0
			_knock_vel.y = 0.0
			reset_physics_interpolation()

			set_below(y < TunnelNet.BELOW_Y)
			if not TickCrew.phase or TickCrew.tally(&"Soldier.fell_through"):
				fell_through += 1



			var why: = ""
			var over: = Vector3(bounded.x, 0.5, bounded.z)
			var inside: Array = []
			for ab: AABB in game.arena.solids_near(over, 0.6, 0.25):
				if ab.has_point(over) or ab.grow(0.45).has_point(over):
					inside.append("%s@%v" % [str(ab.size.round()), ab.position.round()])
			if not inside.is_empty():
				why += " in boxes " + ", ".join(inside)
			var house = game.arena.building_at(over)
			if house != null:
				why += " in a house"
			if carrier != null:
				why += " carrier=%s on_hull=%s" % [str(carrier.name), str(on_hull)]
			if ride_pose != Ride.NONE:
				why += " ride=%d" % ride_pose
			if game.get("tunnels") != null and game.tunnels.cells.has(game.tunnels.cell_of(over)):
				why += " over a tunnel cell"
			var tr = game.get("trench")
			if tr != null:
				var near_cell: = INF
				for c: Vector2i in tr.cells:
					near_cell = minf(near_cell, Vector2(tr.centre_of(c).x - over.x, tr.centre_of(c).z - over.z).length())
				var near_work: = INF
				var work_meta: = ""
				for k: Vector2i in tr.works:
					if TrenchNet.is_tunnel(k):
						continue
					var wc: Vector3 = tr.centre_of(k)
					var d: = Vector2(wc.x - over.x, wc.z - over.z).length()
					if d < near_work:
						near_work = d
						work_meta = str((tr.works[k] as Dictionary).get("meta", {}))
				why += " dug-cell@%.1fm work@%.1fm%s" % [near_cell, near_work, ("[" + work_meta + "]") if near_work < 6.0 else ""]
				if tr.runs != null:
					why += " runs(contains=%s sdf=%.2f owns=%s)" % [str(tr.runs.contains(over)), 
						tr.runs.sdf(over.x, over.z), str(tr.runs.owns(over.x, over.z))]
			if brain != null and is_instance_valid(brain):
				why += " state=%s susp=%s" % [brain.state_name(), str(brain.suspended)]
			why += " digging=%s dragged=%s moving=%s v=%.1f" % [str(digging), str(being_dragged), str(is_moving()), 
				Vector2(velocity.x, velocity.z).length()]
			if _fall_from != Vector3.INF:


				var qf: = PhysicsRayQueryParameters3D.create(Vector3(_fall_from.x, 0.25, _fall_from.z), 
					Vector3(_fall_from.x, -6.0, _fall_from.z), LAYER_WORLD)
				qf.exclude = [get_rid()]
				var hf: = get_world_3d().direct_space_state.intersect_ray(qf)
				why += " | began at %v: ray now %s" % [_fall_from.round(), 
					("hits y=%.2f" % hf.position.y) if not hf.is_empty() else "finds nothing"]
				if game.get("trench") != null and game.trench.runs != null:
					why += " sdf=%.2f owns=%s contains=%s" % [game.trench.runs.sdf(_fall_from.x, _fall_from.z), 
						str(game.trench.runs.owns(_fall_from.x, _fall_from.z)), 
						str(game.trench.runs.contains(Vector3(_fall_from.x, 0.0, _fall_from.z)))]
			print("[fell] %s (%s) fell out of the world at %v: put back at y=%.2f (%s)%s" % [name, 
				Game.TEAM_NAME[team % Game.TEAM_NAME.size()], p.round(), y, 
				"ground found" if not hit2.is_empty() else "no ground under him: the deck's height", why])



static var fell_through: = 0


static var pushed_under: = 0






static var old_bank_lift: bool = UserArgs.args.has("--oldbanklift")


func _on_ground_below_deck(at: Vector3) -> bool:
	if old_bank_lift or not is_inside_tree():
		return false
	var q: = PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.1, at + Vector3.DOWN * 0.4, LAYER_WORLD)
	q.exclude = [get_rid()]
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)

	return not hit.is_empty() and not (hit.collider is Vehicle)










static var lift_loop_on: bool = not UserArgs.args.has("--oldliftloop")
const LIFT_LOOP_S: = 4.0
const LIFT_LOOP_R: = 3.0

static var lift_loops: = 0
var _lift_at: = Vector2.INF
var _lift_n: = 0
var _lift_ms: = 0



func _lift_looping(at: Vector3) -> bool:
	var now: = SimClock.ms()
	var p: = Vector2(at.x, at.z)
	if _lift_at != Vector2.INF and p.distance_to(_lift_at) <= LIFT_LOOP_R and now - _lift_ms <= int(LIFT_LOOP_S * 1000.0):
		_lift_n += 1
	else:
		_lift_n = 1
		_lift_at = p
	_lift_ms = now
	return _lift_n >= 3





func _lift_ground(at: Vector3) -> Vector3:
	var m = game.get("map") if game != null else null
	var tr = game.get("trench") if game != null else null
	if m == null or tr == null or tr.runs == null or not is_inside_tree():
		return Vector3.INF
	var dss: = get_world_3d().direct_space_state
	var n: int = int(m.N)
	for r: float in [2.0, 3.5, 5.0, 6.5, 8.0, 10.0, 12.0, 14.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var w: = Vector3(at.x + cos(a) * r, 0.0, at.z + sin(a) * r)
			if tr.runs.contains(Vector3(w.x, - TrenchNet.DEPTH, w.z)):
				continue
			var wet: = false
			for h: Rect2 in tr.holes:
				if h.grow(0.6).has_point(Vector2(w.x, w.z)):
					wet = true
					break
			if wet:
				continue
			var c: Vector2i = m.world_to_fine(w)
			if c.x < 0 or c.y < 0 or c.x >= n or c.y >= n or int(m.solid[c.y * n + c.x]) != 0:
				continue
			var q: = PhysicsRayQueryParameters3D.create(Vector3(w.x, 1.2, w.z), Vector3(w.x, -0.6, w.z), LAYER_WORLD)
			q.exclude = [get_rid()]
			var hit: = dss.intersect_ray(q)
			if hit.is_empty() or hit.collider is Vehicle or absf((hit.position as Vector3).y) > 0.35:
				continue
			return Vector3(w.x, (hit.position as Vector3).y + 0.03, w.z)
	return Vector3.INF


static var push_guard_on: = UserArgs.args.has("--pushguard")


var _last_tick_y: = INF
var _fall_from: = Vector3.INF










static var channel_keep_on: = not UserArgs.args.has("--oldchannelkeep")


const CHANNEL_IN: = 0.12
const CHANNEL_BACK: = 2.6

static var channel_kept: = 0
var _chan_at: = Vector2.INF

static var _probe_notes: = 0







var crew_id: = 0
var crew_group: Array = []
var crew_rng: RandomNumberGenerator = null

var crew_out: Array = []

var crew_tally: = {}


var crew_ticked: = false
var crew_mind: = false

var _crew_kept: Array = []



var crew_regroup: = true












func crew_ok() -> bool:
	return ( not net_puppet or (pup_crew_on and _pup_plain())) and not dead and not downed and carrier == null and not revive_due and drown_t < 0.0\
	and rag_hold == RagHold.NONE and blast_state == Blast.NONE and shot_fall == ShotFall.NONE\
	and (body_fall == null or (fall_crew_on and body_fall.idle()))\
	and (tumble_land == null or (fall_crew_on and tumble_land.kind == 0))\
	and (_ragdoll == null or (fall_crew_on and not _ragdoll.active))\
	and not in_melee and trench_pass == null and squeeze <= 0.0\
	and vault_state == Vault.NONE and trench_traverse == TrenchTraverse.NONE\
	and (cover_entry == CoverEntry.NONE or (cover_entry == CoverEntry.ARMED and _entry_still_out()))\
	and ladder == Ladder.NONE\
	and not throwing and not firing_rpg and not salvaging and ( not digging or _dig_plain()) and not mortar_loading\
	and not crate_drill and not aiding and hand_up_t < 0.0 and hand_up_to == null and helped_by == null\
	and rope_act == 0 and rope_line == null and rope_body == null and rope_by == null\
	and gun_act == 0 and not _gun_posed and not surrendered and _sur_w <= 0.0 and _cuff_w <= 0.0\
	and not being_dragged and not being_healed and not carrying and evac_job == null\
	and _escort_point < 0 and _guard_point < 0 and escort_touch == null and hull_body == null\
	and not (TRENCH_PASS.on and not trench_crew_on and global_position.y < -0.5) and stairs == null\
	and not (drag_bar_on and (drag_target != null or (drag_body != null and (drag_body.planned or drag_body.on()))))\
	and not (_anim_deferred and _pose_due and _pose_owed_ticks >= 1 and not frame_posed)\
	and not (BasementWalk.any and BasementWalk.crew_bars(self))\
	and is_physics_processing()











static var pup_crew_on: bool = not SpeedSwitch.old("pupcrew")


func _pup_plain() -> bool:
	return not retired and _drown_seen < 0.0 and not _up_due and not _revive_snap_asked and rope_by == null\
	and (aid == null or aid.began() == SELF_AID.Act.NONE)\
	and (jam_state == JAM_DRILL.State.DRILL) == _jam_was_on and prone_phase == _wire_prone_seen\
	and not (HatchClimb.on and (_hatch_mask != 0 or HatchClimb.is_on(self)))










static var trench_crew_on: bool = not SpeedSwitch.old("trenchcrew")










static var drag_bar_on: bool = not UserArgs.args.has("--olddragcrew")
















static var fall_crew_on: bool = not SpeedSwitch.old("fallcrew")





static var fall_pose_on: bool = not SpeedSwitch.old("fallpose")











static var entry_crew_on: bool = not SpeedSwitch.old("entrycrew")

const ENTRY_OUT: = 1.0






func _dig_plain() -> bool:
	return SoldierBrain.dig_crew_on and _dig_spade != null

var _entry_due: = false



func _entry_still_out() -> bool:
	if not entry_crew_on or _entry_due or _wall_entry_on:
		return false
	var point: = cover_entry_point
	if point == null or not point.is_valid() or (point.reserved_by != null and point.reserved_by != self):
		return false

	if run_cover != null and run_cover.armed:
		if run_cover.planned:
			return false
		return path_index >= path.size()\
		or RUN_COVER_BODY._route_left(self) > RUN_COVER_BODY.APPROACH + ENTRY_OUT

	return path_index >= path.size()\
	or _flat_distance(global_position, point.position) > COVER_SLIDE_TRIGGER_MAX + ENTRY_OUT





func crew_why() -> StringName:
	if net_puppet and not (pup_crew_on and _pup_plain()):
		return &"puppet"
	if dead:
		return &"dead"
	if downed:
		return &"downed"
	if carrier != null:
		return &"aboard"
	if revive_due:
		return &"revive"
	if drown_t >= 0.0:
		return &"drown"
	if rag_hold != RagHold.NONE or blast_state != Blast.NONE or shot_fall != ShotFall.NONE\
	or (body_fall != null and not (fall_crew_on and body_fall.idle()))\
	or (tumble_land != null and not (fall_crew_on and tumble_land.kind == 0))\
	or (_ragdoll != null and not (fall_crew_on and not _ragdoll.active)):
		return &"fall"
	if in_melee:
		return &"melee"
	if trench_pass != null or squeeze > 0.0:
		return &"squeeze"
	if vault_state != Vault.NONE:
		return &"vault"
	if trench_traverse != TrenchTraverse.NONE:
		return &"traverse"
	if cover_entry != CoverEntry.NONE and not (cover_entry == CoverEntry.ARMED and _entry_still_out()):
		return &"entry"
	if ladder != Ladder.NONE:
		return &"ladder"
	if throwing:
		return &"throw"
	if firing_rpg:
		return &"rpg"
	if salvaging:
		return &"salvage"
	if digging and not _dig_plain():
		return &"dig"
	if mortar_loading:
		return &"mortar"
	if crate_drill:
		return &"crate"
	if aiding:
		return &"aid"
	if hand_up_t >= 0.0 or hand_up_to != null or helped_by != null:
		return &"handup"
	if rope_act != 0 or rope_line != null or rope_body != null or rope_by != null:
		return &"rope"
	if gun_act != 0 or _gun_posed:
		return &"gun"
	if surrendered or _sur_w > 0.0 or _cuff_w > 0.0:
		return &"surrender"
	if being_dragged:
		return &"dragged"
	if being_healed:
		return &"healed"
	if carrying:
		return &"carrying"
	if evac_job != null:
		return &"evac"
	if _escort_point >= 0:
		return &"escort"
	if _guard_point >= 0:
		return &"guard"
	if escort_touch != null:
		return &"touch"
	if hull_body != null:
		return &"hullcover"
	if TRENCH_PASS.on and not trench_crew_on and global_position.y < -0.5:
		return &"trench"
	if stairs != null:
		return &"stairs"
	if drag_bar_on and (drag_target != null or (drag_body != null and (drag_body.planned or drag_body.on()))):
		return &"drag"
	if _anim_deferred and _pose_due and _pose_owed_ticks >= 1 and not frame_posed:
		return &"poseowed"
	if BasementWalk.any and BasementWalk.crew_bars(self):
		return &"basement"
	if not is_physics_processing():
		return &"held"
	return &""




func crew_group_keep() -> void :
	var b: = brain
	var pa: Object = b.prone_ai if b != null else null
	var ow: Object = b.other_wall if b != null else null
	var sg: Object = b.spot if b != null else null
	crew_regroup = false
	if crew_group_same():
		return





	_crew_kept = [b, blood, aid, TickCrew.audit, prone, cover_body, wall_body, pa, ow, sg, 
		blind_body, idle_body, scoot_body, hurt_body, lip_body, crouch_body, aid_body, run_cover, drag_body, 
		body_fall, tumble_land, _ragdoll]
	crew_group = [self]
	for o in [b, prone, cover_body, wall_body, blood, aid, pa, ow, sg, 
			blind_body, idle_body, scoot_body, hurt_body, lip_body, crouch_body, aid_body, run_cover, drag_body, 
			body_fall, tumble_land, _ragdoll]:
		if o != null:
			crew_group.append(o)


	if TickCrew.audit > 0 and _pose != null:
		crew_group.append(_pose)
	WorkerThreadPool.call(&"defilade_crew_tag", crew_id, crew_group)




func crew_group_same() -> bool:
	var b: = brain
	var k: = _crew_kept
	return k.size() == 22 and k[0] == b and k[1] == blood and k[2] == aid and k[3] == TickCrew.audit and k[4] == prone\
	and k[5] == cover_body and k[6] == wall_body and k[7] == (b.prone_ai if b != null else null)\
	and k[8] == (b.other_wall if b != null else null) and k[9] == (b.spot if b != null else null)\
	and k[10] == blind_body and k[11] == idle_body and k[12] == scoot_body and k[13] == hurt_body\
	and k[14] == lip_body and k[15] == crouch_body and k[16] == aid_body and k[17] == run_cover\
	and k[18] == drag_body and k[19] == body_fall and k[20] == tumble_land and k[21] == _ragdoll




func crew_warm() -> void :
	if tick_fold and game != null and game.quality != null:
		_lod_answers(game.soldier_px)
	if _no_trench_step < 0:
		_no_trench_step = 1 if UserArgs.args.has("--notrenchstep") else 0


func _physics_process(delta: float) -> void :


	if crew_ticked:
		crew_ticked = false
		TickCrew.land(self)
		return

	if TickCrew.why_cost:
		var why: = crew_why()
		var t0: = Time.get_ticks_usec()
		_physics_tick(delta)
		TickCrew.why_timed(why, Time.get_ticks_usec() - t0)
		return
	_physics_tick(delta)






func _physics_tick(delta: float) -> void :



	if lod_stride > 1 or _lod_acc > 0.0:
		_lod_acc += delta
		_lod_n += 1
		lod_turn = lod_stride <= 1 or (Engine.get_physics_frames() + get_instance_id()) % lod_stride == 0\
		or vault_state != Vault.NONE or trench_traverse != TrenchTraverse.NONE\
		or cover_entry != CoverEntry.NONE or ladder != Ladder.NONE or downed or dead
		if not lod_turn:


			if lod_drawn and _anim_on and _anim_deferred and _tree != null and not rig_posed:
				_anim_accum += delta
				_pose_accum += delta
				_lod_anim_paid += delta
				_pose_due = true
				if _clip_stride <= 1 or (Engine.get_physics_frames() + _anim_phase) % _clip_stride == 0:
					_clip_due = true
			return
		delta = _lod_acc
		_lod_acc = 0.0
		_lod_k = maxi(_lod_n, 1)
		_lod_n = 0


		_lod_turn_frame = Engine.get_physics_frames()
		if _coasted and not TickCrew.phase:
			coast_end()
	else:
		lod_turn = true
		_lod_k = 1
	if _full_game():
		var _st: int = game._prof_begin()
		_tick_soldier(delta)
		game._prof_end(&"soldier", _st)
	else:
		_tick_soldier(delta)



	if body_fall != null and body_fall.awake:
		var _bt: int = game._prof_begin() if _full_game() else 0
		body_fall.tick(delta)
		if _full_game():
			game._prof_end(&"bodyrig", _bt)
	if rope_act != 0 or rope_line != null:
		_rope_line_keep()



	if gun_act != 0 or _gun_posed:
		var _gt: int = game._prof_begin() if _full_game() else 0
		if not net_puppet:
			GUN_MOUNT.tick(self, delta)
		GUN_MOUNT.push(self)
		if net_puppet:
			if gun_act != _pup_gun_act:
				if gun_act == GUN_MOUNT.Act.MOUNT:
					puppet_gun_mounts += 1
				elif gun_act == GUN_MOUNT.Act.OFF:
					puppet_gun_offs += 1
				_pup_gun_act = gun_act
			if _pose != null and gun_act == GUN_MOUNT.Act.MOUNT:
				puppet_gun_mount_w = maxf(puppet_gun_mount_w, _pose.gun_w)
			elif _pose != null and gun_act == GUN_MOUNT.Act.OFF:
				puppet_gun_off_w = minf(puppet_gun_off_w, _pose.gun_w)
		if _full_game():
			game._prof_end(&"gunmount", _gt)









func _tick_puppet(delta: float) -> void :
	if _ragdoll_stale():
		_stop_ragdoll()


	if carrier != null and visible != ( not bay_hidden and (bay_fog_old or not fog_hidden)):
		visible = not bay_hidden and (bay_fog_old or not fog_hidden)


	if downed or dead or rag_hold != RagHold.NONE:
		_advance_rag_hold(delta)
	_animate_pkm_reload()
	_update_bipod_visual(mount_progress)
	_update_anim_lod(delta)

	if (jam_state == JAM_DRILL.State.DRILL) != _jam_was_on:
		_jam_was_on = not _jam_was_on
		if _jam_was_on:
			puppet_jam_drills += 1


	_puppet_lie(delta)
	_puppet_hand_up_seen()
	if rope_act != 0 or rope_by != null or rope_line != null:
		_puppet_rope_seen()
	_puppet_revive()


	if body_fall != null:
		_stand_free(true)

	_puppet_aid()

	if squeeze > 0.0:
		_puppet_pass()
	if drown_t >= 0.0 or _drown_seen >= 0.0:
		_puppet_drown()


	_prone_wire_in()
	if prone != null:
		_prone_fx(delta)

	if puppet_prints_on:
		_puppet_prints()



	if HatchClimb.on:
		if HatchClimb.is_on(self):
			HatchClimb.sync_layers(self)
		elif _hatch_mask != 0:
			_hatch_mask = 0
			_apply_layer(self, TunnelNet.LAYER if below else 1)
	_push_to_animation(delta)






func _puppet_revive() -> void :
	if _pose == null:
		return




	var rig_up: = rig_throwing() and (blast_state == Blast.ROLL or blast_state == Blast.SETTLE)
	if revive_due or (_up_due and blast_state == Blast.ROLL) or rig_up:
		if _anim_on:
			_pose.request_snapshot()
			_revive_snap_asked = true
		return
	if not _revive_snap_asked:
		return
	if blast_state == Blast.RISE and _rise_clip != null:
		_revive_snap_asked = false
		var fade: = _rise_clip.fade
		if rig_throwing():
			body_fall.release_for_rise()
			if fade <= 0.0:
				fade = float(THROW_RISE_FADE.get(_rise_clip.key, 0.6))
		if _pose.snap_ready and fade > 0.0:
			_pose.start_snapshot_fade(fade, true, true)
	elif dead or downed:
		_revive_snap_asked = false






func puppet_die() -> void :
	if dead:
		return
	if _drown_seen >= 0.0:
		puppet_drowned += 1
	dead = true
	crawling = false
	being_dragged = false
	being_healed = false
	collision_layer = 0
	if _ring:
		_ring.queue_free()
		_ring = null





func net_gaits(hurt: bool, escort: bool, guard: bool, 
		captive: bool, carry: = false) -> void :

	if carry and not carrying:
		set_carry_gait()
	elif not carry and carrying:
		clear_carry_gait()
	if hurt and not _hurt_gait:
		set_hurt_gait()
	elif not hurt and _hurt_gait:
		clear_hurt_gait()
	if escort and _escort_point < 0:
		set_escort_gait()
	elif not escort and _escort_point >= 0:
		clear_escort_gait()
	if guard and _guard_point < 0:
		set_guard_gait()
	elif not guard and _guard_point >= 0:
		clear_guard_gait()
	if captive != _captive_idle:
		_set_captive_idle(captive)



		if captive:
			_show_weapon(false)
		elif not dead and not downed:
			_show_weapon(true)


func _tick_soldier(delta: float) -> void :
	if net_puppet:
		_tick_puppet(delta)
		return
	if not TickCrew.phase or TickCrew.tally(&"Soldier.tick_count"):
		tick_count += 1

	_tick_n += 1


	if prone != null and prone.frozen:
		_prone_release_check(delta)
	_confine_to_arena()





	if _ragdoll_stale():
		_stop_ragdoll()



	_advance_weapon_mount(delta)
	_animate_pkm_reload()


	var _lt: int = game._prof_begin() if _full_game() else 0
	_update_anim_lod(delta)
	if _full_game():
		game._prof_end(&"animlod", _lt)

	_cache_points()


	_advance_duck(delta)


	if aiding:
		_aid_guard(delta)











	if carrier != null:
		if not is_instance_valid(carrier):




			carrier = null
			on_hull = false
			collision_layer = LAYER_SOLDIER
			collision_mask = BODY_MASK
			visible = bay_fog_old or not fog_hidden
			if brain != null:
				brain.suspended = false
		else:
			velocity = Vector3.ZERO








			_planar_velocity = _carried_drive
			_carried_drive = Vector3.ZERO







			_tick_mounted_weapon(delta)


			if firing_rpg:
				_advance_rpg(delta)

			if carried_crouch >= 0.0:
				crouch_target = carried_crouch
				crouch_amount = _approach(crouch_amount, carried_crouch, STANCE_RATE * 1.6, delta)
			_advance_facing(delta)
			_push_to_animation(delta)
			return

	if dead:

		_advance_rag_hold(delta)

		_advance_melee_recover(delta)

		if not _layout_by_carry():
			downed_blend = minf(_downed_cap(), downed_blend + delta * 2.5)
		if _advance_knock(delta):
			_push_to_animation(delta)
			return
		if shot_fall != ShotFall.NONE and _advance_shot_fall(delta):
			_push_to_animation(delta)
			return
		if not is_on_floor():
			velocity.y -= 18.0 * delta
			move_and_slide()
		_push_to_animation(delta)
		return

	if downed:
		_tick_downed(delta)
		return

	if revive_due:
		_tick_come_round(delta)
		return

	if drown_t >= 0.0:
		_tick_drown(delta)
		return
	_advance_wound_limp(delta)



	if rag_hold != RagHold.NONE:
		_advance_rag_hold(delta)



	if TRENCH_PASS.on:
		if trench_pass != null:
			TRENCH_PASS.tick(self, delta)
		elif global_position.y < -0.5:
			_tp_scan -= delta
			if _tp_scan <= 0.0:
				TRENCH_PASS.look(self)
		if trench_pass != null or squeeze > 0.0:
			squeeze = move_toward(squeeze, trench_pass.muzzle if trench_pass != null else 0.0, 
				SQUEEZE_RATE * delta)


	if not tick_fold or wall_body != null or _wall_want or wall_back != 0.0 or _wall_v != 0.0:
		_advance_wall_back(delta)

	if cqb_body != null and cqb_body.act == CQB_BODY.Act.LEAVE:
		cqb_body.tick_after(delta)

	if run_cover != null and run_cover.act == RUN_COVER_BODY.Act.LEAVE:
		run_cover.tick_after(delta)





	if in_melee and _advance_melee(delta):
		return
	_advance_melee_recover(delta)

	downed_blend = maxf(0.0, downed_blend - delta * 2.5)
	suppression = maxf(0.0, suppression - delta * 0.42 * steady_rate * squad_steady * nerve * post_steady)



	if stagger_t > 0.0:
		stagger_t = maxf(0.0, stagger_t - delta)


		stagger = clampf(stagger_t / (STAGGER_TIME * 0.5), 0.0, 1.0)


		if _stagger_phase <= 0.0:
			_stagger_phase = 1.0 + randf() * DazeMotion.SEED_SPAN
		_stagger_phase += delta
	elif stagger > 0.0:
		stagger = 0.0
	if _hurt_clear_due and _planar_velocity.length_squared()\
	< DAZED_CLEAR_SPEED * DAZED_CLEAR_SPEED:
		_hurt_clear_due = false
		clear_hurt_gait()
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_pistol_cd = maxf(0.0, _pistol_cd - delta)
	if reloading:
		_reload_t -= delta
		if _reload_t <= 0.0:
			reloading = false
			if spare_mags > 0:
				spare_mags -= 1
				ammo = cls.mag_size
				if game:
					game.on_sound(self, global_position, Game.Sfx.RELOAD)

	if jam_state != JAM_DRILL.State.NONE:
		JAM_DRILL.tick(self, delta)



	if _advance_knock(delta):
		_advance_stance(delta)
		_push_to_animation(delta)
		return


	if body_fall != null:
		_stand_free(false)

	var was: = global_position
	var _pt: int = game._prof_begin() if _full_game() else 0
	if tick_fold:


		if throwing:
			_advance_throw(delta)
		if firing_rpg:
			_advance_rpg(delta)
		if salvaging:
			_advance_salvage(delta)
		if digging:
			_advance_dig(delta)
		if mortar_loading:
			_advance_mortar_load(delta)
		if crate_drill:
			_advance_crate_drill(delta)
		if aiding and aid_act == SELF_AID.Act.DRESS:
			_advance_aid(delta)
	else:
		_advance_throw(delta)
		_advance_rpg(delta)
		_advance_salvage(delta)
		_advance_dig(delta)
		_advance_mortar_load(delta)
		_advance_crate_drill(delta)
		_advance_aid(delta)
	_advance_reactions(delta)
	_advance_hit(delta)
	if not tick_fold or surrendered or _sur_w > 0.0 or _cuff_w > 0.0:
		_advance_captivity(delta)

	if not tick_fold or hand_up_t >= 0.0:
		_advance_hand_up(delta)



	if tick_fold and rope_body == null:
		rope_stroke = 0.0
	else:
		_advance_rope(delta)



	if prone != null:
		prone.tick(delta)
		_prone_wire_out(delta)



		if not tick_fold or prone.phase != ProneBody.Phase.UP or prone_impact != 0.0\
		or _prone_fx_at != Vector3.INF or _prone_fx_slid != 0.0\
		or _prone_fx_clip != null or _prone_fx_phase != prone.clip_phase\
		or _prone_fx_low != prone.low:
			_prone_fx(delta)
	_advance_stance(delta)
	_advance_movement(delta)


	if not Parliament.all.is_empty() and _model != null:
		var stair_tilt: float = ParlRoute.lying_tilt(self)
		if absf(_model.rotation.x - stair_tilt) > 0.002:
			_model.rotation.x = stair_tilt

		var drop: float = ParlRoute.lying_drop(self)
		if absf(drop - _stair_drop) > 0.01:
			_stair_drop = drop
			_apply_model_y()

	if cover_body != null:
		cover_body.advance(delta)




	if trench_pass == null and not in_melee:

		spot_ticks += _lod_k
		if _planar_velocity.x * _planar_velocity.x + _planar_velocity.z * _planar_velocity.z\
		> SpotGuard.LEGS_SQ:
			spot_legs += _lod_k

		if spot_ticks >= SpotGuard.win_ticks and brain != null:

			if crew_ticked and TickCrew.phase:
				crew_out.append(brain.spot.close.bind(brain))
			else:
				brain.spot.close(brain)
	_advance_facing(delta)
	_lay_prints(was)
	if _full_game():
		game._prof_end(&"body", _pt)
	var _at: int = game._prof_begin() if _full_game() else 0
	_push_to_animation(delta)
	if _full_game():
		game._prof_end(&"anim", _at)










func _advance_throw(delta: float) -> void :
	if not throwing:
		return


	if prone != null and prone.lying():
		return

	if _pickup_t > 0.0:
		_pickup_t -= delta
		_throw_pickup = clampf(1.0 - _pickup_t / PICKUP_TIME, 0.0, 1.0)



		crouch_target = 0.94
		if not _grasped and _throw_pickup >= PICKUP_GRASP:
			_grasped = true
			if _return_nade != null and is_instance_valid(_return_nade):



				if _return_nade.on_net():
					_leave_throwback()
					return
				_return_nade.pick_up(self)
		if _pickup_t > 0.0:
			return
		crouch_target = 0.0

	_throw_pickup = 0.0
	throw_t += delta
	var phase: = clampf(throw_t / THROW_TIME, 0.0, 1.0)


	if throw_clip != null and throw_clip.key == "door":
		crouch_target = throw_clip.crouch_at(phase)
	if not _throw_released and phase >= THROW_RELEASE:
		_throw_released = true
		_release_grenade()
	if phase >= 1.0:
		throwing = false
		throw_t = 0.0
		throw_hatch = null
		if toss_reset_on:
			toss_style = TossStyle.NONE
			toss_frame = Vector3.ZERO






		throw_clip = null




func _leave_throwback() -> void :
	if _return_nade != null and is_instance_valid(_return_nade)\
	and _return_nade.claimed_by == self:
		_return_nade.claimed_by = null
	_return_nade = null
	throwing = false
	throw_t = 0.0
	throw_hatch = null
	throw_clip = null
	_pickup_t = 0.0
	_throw_pickup = 0.0
	crouch_target = 0.0




func start_throw(at: Vector3, returning: Grenade = null, smoke: = false) -> bool:
	if throwing or dead or downed or (traversing_trench() or traversing_ladder()) or cover_entry_active():
		return false

	if recon_team != null and returning == null and RECON_STEALTH.holds(self, at):
		return false



	if gun_act != 0:
		return false



	if prone != null and prone.active() and ( not prone.lying() or returning != null):
		return false



	if returning == null and duck_holds_fire():
		return false
	if returning != null:
		_end_duck()
		toss_style = TossStyle.NONE
	_throw_kit = false
	if returning == null:
		if smoke and smokes <= 0:
			return false
		if not smoke:



			var kit: bool = kit_nades > 0 and _kit_free()
			if grenades <= 0 and not kit:
				return false
			_throw_kit = kit
	_throw_smoke = smoke and returning == null


	if returning != null or smoke:
		throw_hatch = null



	throw_clip = null
	if returning == null and throw_takes_on and toss_style == TossStyle.NONE:
		var clips: = throw_clips()
		if not clips.is_empty():
			var order: Array[String] = THROW_VARIANTS

			var in_crew: bool = crew_ticked and TickCrew.phase
			var seq: int = (randi() & 65535) if in_crew else _throw_seq
			for i in order.size():
				var name: String = order[(seq + i) % order.size()]
				if name == "":
					break
				if clips.has(name):
					throw_clip = clips[name]
					break
			if not in_crew:
				_throw_seq += 1


	if cqb_door_throw:
		cqb_door_throw = false
		var dclips: = throw_clips()
		if returning == null and throw_takes_on and dclips.has("door"):
			throw_clip = dclips["door"]
	throwing = true
	_throw_released = false
	_grasped = returning == null
	throw_t = 0.0
	throw_at = at
	_return_nade = returning


	_pickup_t = PICKUP_TIME if returning != null else 0.0
	_throw_pickup = 0.0
	if returning != null:


		returning.claim(self)
	return true




func throw_is_smoke() -> bool:
	return throwing and _throw_smoke









func predict_throw(at: Vector3, cap: float = Grenade.THROW_CAP) -> Vector3:
	var from: = throw_release_point(at)


	if not Grenade.can_reach(from, at, cap):
		return Vector3.INF
	return Grenade.predict_throw(get_world_3d().direct_space_state, from, at, cap)






















func throw_hand_point(at: Vector3) -> Vector3:
	var formula: = throw_release_point(at)
	if _pose == null or not _pose.active:
		return formula
	var hand: Vector3 = _pose.hand_grip[1] if toss_style != TossStyle.NONE else _pose.hand_world[1]

	if throw_clip != null and throw_clip.key == "door" and toss_style == TossStyle.NONE:
		hand = _pose.hand_world[0]
	if formula.distance_squared_to(hand) > THROW_HAND_MAX * THROW_HAND_MAX:
		return formula
	return hand






func _on_drill() -> bool:
	if brain == null or not is_instance_valid(brain):
		return false
	var sq = brain.squad
	if sq == null or not is_instance_valid(sq):
		return false
	var ap = sq.get("assault")
	return ap != null and ap.active()




func _kit_free() -> bool:
	if SoldierClass.kit_for_all:
		return true
	if brain != null and is_instance_valid(brain) and brain.direct_job != null:
		return true
	return _on_drill()



func nades_all() -> int:
	return grenades + kit_nades



func nades_ready() -> int:
	return grenades + (kit_nades if kit_nades > 0 and _kit_free() else 0)



func take_nades(n: int) -> int:
	var a: int = clampi(cls.grenades - grenades, 0, maxi(n, 0))
	grenades += a
	var b: int = clampi(cls.kit_extra() - kit_nades, 0, maxi(n - a, 0))
	kit_nades += b
	return a + b


func can_throw_to(at: Vector3) -> bool:
	var land: = predict_throw(at)
	return land != Vector3.INF and land.distance_to(at) <= Grenade.THROW_ACCURACY





func grenade_hand_position() -> Vector3:
	if _pose != null:
		return _pose.throw_hand_world
	return global_position + Vector3.UP * 1.2


func _release_grenade() -> void :














	give_away()
	if _return_nade != null:
		var back: Grenade = _return_nade
		_return_nade = null
		if is_instance_valid(back) and back.live:
			back.throw_back(self, team, throw_at)
		return

	if game == null:
		return
	var from: = throw_hand_point(throw_at)
	if _throw_smoke:
		if smokes <= 0:
			return
		smokes -= 1
		var s: = SmokeGrenade.new()
		s.pinpoint = throw_pin
		throw_pin = false
		game.add_child(s)
		s.launch(game, self, team, from, 
			Grenade.clear_arc(get_world_3d().direct_space_state, from, throw_at, SmokeGrenade.cap()))
		return
	if grenades <= 0 and kit_nades <= 0:
		throw_hatch = null
		return


	var rel: Array = []
	if (throw_hatch == null or not is_instance_valid(throw_hatch)) and throw_through == null:
		rel = GrenadeRelease.solve(self, from, throw_at)
		if rel.is_empty():
			throw_pin = false
			return


	var breach_v: = Vector3.ZERO
	if throw_through != null and (throw_hatch == null or not is_instance_valid(throw_hatch)):
		breach_v = DirectBreach.release_velocity(self, from, throw_through)


		if breach_v == Vector3.ZERO and hole_weighed_on:
			var weighed: Vector3 = throw_release_point(throw_at)
			if weighed.distance_squared_to(from) > 0.0004:
				breach_v = DirectBreach.release_velocity(self, weighed, throw_through)
				if breach_v != Vector3.ZERO:
					from = weighed
					hole_weighed += 1
		if breach_v == Vector3.ZERO:
			throw_through = null
			throw_pin = false
			return
	if kit_nades > 0 and (_throw_kit or grenades <= 0):
		kit_nades -= 1
	else:
		grenades -= 1
	_throw_kit = false
	var g: = Grenade.new()
	g.pinpoint = throw_pin
	throw_pin = false
	game.add_child(g)



	if throw_hatch != null and is_instance_valid(throw_hatch):
		var hole: Vector3 = throw_hatch.global_position
		g.hatch = throw_hatch
		_hatch_nade = g
		_hatch_nade_t = _clock_s()
		g.launch(game, self, team, from, Grenade.make_arc_at(from, hole, 42.0))
		throw_hatch = null
		return

	if throw_through != null:
		throw_through = null
		g.pinpoint = false
		g.launch(game, self, team, from, breach_v)
		return
	g.launch(game, self, team, rel[0], rel[1])











func throw_release_point(at: Vector3) -> Vector3:
	var d: = at - global_position
	d.y = 0.0
	var dir: = d.normalized() if d.length_squared() > 0.01\
	else - global_transform.basis.z


	if throw_clip != null and throw_clip.key == "door" and toss_style == TossStyle.NONE:
		return global_position + preload("res://scripts/ai/cqb_kick.gd").low_hand(dir)

	if toss_style != TossStyle.NONE:
		return global_position + Vector3.UP * TOSS_RELEASE_H + dir * TOSS_RELEASE_OUT
	if prone != null and prone.lying():


		return global_position + Vector3.UP * PRONE_THROW_H\
		+ dir * (PRONE_CHEST_FWD + 0.25)
	return global_position + Vector3.UP * THROW_RELEASE_H + dir * THROW_RELEASE_OUT




const PRONE_THROW_H: = 1.02







































const RPG_TIME: = 2.15

const RPG_FOLLOW_ASK: = 0.6



var _rpg_blocked_ms: = -100000
var _rpg_blocked_at: = Vector3.INF




var _rpg_by_hand: = false


func start_rocket(at: Vector3, by_hand: = false) -> bool:
	if not by_hand and fire_rule != 0 and not DIRECT_STANCE.may_fire(self):
		return false
	if RocketArm.on and SimClock.ms() - _rpg_blocked_ms < int(RocketArm.BLOCKED_S * 1000.0)\
	and global_position.distance_to(_rpg_blocked_at) < RocketArm.BLOCKED_SPOT:
		return false
	if firing_rpg or throwing or dead or downed or (traversing_trench() or traversing_ladder())\
	or cover_entry_active() or rockets <= 0 or _rpg == null or duck_holds_fire():
		return false
	firing_rpg = true
	_rpg_by_hand = by_hand
	give_away()
	_rpg_released = false
	rpg_t = 0.0
	rpg_at = at
	rpg_hull = null
	_rpg_next = Vector3.INF



	_rpg_loaded = true
	_rpg_in_hand = false
	_rpg_set_stage(RpgStage.DRAW)
	_refresh_rocket_kit()
	halt()
	return true


func _rpg_set_stage(st: int) -> void :
	rpg_stage = st
	_rpg_stage_at = rpg_t



func rpg_stage_time() -> float:
	return maxf(0.0, rpg_t - _rpg_stage_at)





func rpg_wants_follow_up() -> bool:
	if not firing_rpg or _rpg_next != Vector3.INF or rockets <= 0:
		return false
	if rpg_stage == RpgStage.READY:
		return true
	return rpg_stage == RpgStage.LOAD\
	and rpg_stage_time() >= SoldierPose.RPG_LOAD - RPG_FOLLOW_ASK





func rpg_follow_up(at: Vector3) -> bool:
	if not rpg_wants_follow_up():
		return false
	_rpg_next = at
	_rpg_next_hull = null
	return true




var _rpg_next_hull = null






func rpg_track(v, dy: float) -> void :
	rpg_hull = null
	if not rpg_track_on or v == null or not is_instance_valid(v) or not (v is Vehicle) or _rpg_by_hand:
		return
	rpg_hull = v
	_rpg_hull_dy = dy
	_rpg_judge = RPG_LEAD.judge()



func rpg_track_next(v, dy: float) -> void :
	_rpg_next_hull = null
	if not rpg_track_on or v == null or not is_instance_valid(v) or not (v is Vehicle):
		return
	_rpg_next_hull = v
	_rpg_hull_dy = dy
	_rpg_judge = RPG_LEAD.judge()



func _rpg_from() -> Vector3:
	if _rpg_muzzle != null and is_instance_valid(_rpg_muzzle):
		return _rpg_muzzle.global_position
	return global_position + Vector3.UP * 1.5



func _rpg_track_lay(from: Vector3) -> Vector3:
	if rpg_hull == null or not is_instance_valid(rpg_hull) or rpg_hull.dead or _rpg_by_hand:
		return Vector3.INF
	var p: Vector3 = rpg_hull.global_position + Vector3.UP * _rpg_hull_dy
	return RPG_LEAD.lead_judged(from, rpg_hull, p, _rpg_judge)




func rpg_seek(t: float) -> void :
	rpg_t = t
	var at: = 0.0
	for m in [[RpgStage.DRAW, SoldierPose.RPG_DRAW], [RpgStage.AIM, SoldierPose.RPG_AIM], 
			[RpgStage.LOWER, SoldierPose.RPG_LOWER], [RpgStage.LOAD, SoldierPose.RPG_LOAD], 
			[RpgStage.READY, SoldierPose.RPG_READY], [RpgStage.STOW, SoldierPose.RPG_STOW]]:
		if t < at + float(m[1]) or int(m[0]) == RpgStage.STOW:
			rpg_stage = int(m[0])
			_rpg_stage_at = at
			return
		at += float(m[1])


func _advance_rpg(delta: float) -> void :
	if not firing_rpg:
		return
	rpg_t += delta

	if rpg_hull != null and not _rpg_released and not net_puppet:
		var lay: = _rpg_track_lay(_rpg_from())
		if lay != Vector3.INF:
			rpg_at = lay
	var st: = rpg_stage_time()
	match rpg_stage:
		RpgStage.DRAW:
			if st >= SoldierPose.RPG_DRAW:
				_rpg_set_stage(RpgStage.AIM)
		RpgStage.RAISE:
			if st >= SoldierPose.RPG_RAISE:
				_rpg_set_stage(RpgStage.AIM)
		RpgStage.AIM:
			if not _rpg_released and st >= _pose.rpg_aim_fire:
				_rpg_released = true
				_release_rocket()
			if st >= (ManpadsGunner.AIM if manpads != null else SoldierPose.RPG_AIM):
				_rpg_set_stage(RpgStage.LOWER)
		RpgStage.LOWER:
			if st >= SoldierPose.RPG_LOWER:


				_rpg_set_stage(RpgStage.LOAD if rockets > 0 and _rpg_round != null\
				else RpgStage.STOW)
		RpgStage.LOAD:



			if not _rpg_in_hand and not _rpg_loaded and st >= SoldierPose.RPG_LOAD_TAKE:
				_rpg_in_hand = true
				_refresh_rocket_kit()
			elif _rpg_in_hand and st >= SoldierPose.RPG_LOAD_SEAT:
				_rpg_in_hand = false
				_rpg_loaded = rockets > 0
				_refresh_rocket_kit()
				if game:
					game.on_sound(self, global_position, Game.Sfx.RELOAD)
			if st >= SoldierPose.RPG_LOAD:
				_rpg_set_stage(RpgStage.READY)
		RpgStage.READY:
			if _rpg_next != Vector3.INF and _rpg_loaded:
				rpg_at = _rpg_next
				rpg_hull = _rpg_next_hull
				_rpg_next_hull = null
				_rpg_next = Vector3.INF
				_rpg_by_hand = false
				_rpg_released = false
				_rpg_set_stage(RpgStage.RAISE)
			elif st >= SoldierPose.RPG_READY:
				_rpg_set_stage(RpgStage.STOW)
		RpgStage.STOW:
			if st >= SoldierPose.RPG_STOW:
				_end_rpg()
		_:
			_end_rpg()


func _end_rpg() -> void :
	firing_rpg = false
	rpg_t = 0.0
	rpg_stage = RpgStage.NONE
	_rpg_stage_at = 0.0
	_rpg_next = Vector3.INF
	rpg_hull = null
	_rpg_next_hull = null
	_rpg_in_hand = false
	_refresh_rocket_kit()


func _release_rocket() -> void :
	if rockets <= 0 or game == null or _rpg_muzzle == null:
		return
	rockets -= 1


	_rpg_loaded = false
	_refresh_rocket_kit()

	var from: = _rpg_muzzle.global_position
	var dir: = - global_transform.basis.z



	if manpads != null:
		dir = (rpg_at - from).normalized() if from.distance_squared_to(rpg_at) > 0.01 else dir
		if not manpads.release(from, dir, rpg_venturi_point(from, dir)):
			rockets += 1
			_rpg_loaded = true
			_refresh_rocket_kit()
		return


	if rpg_hull != null:
		var lay: = _rpg_track_lay(from)
		rpg_hull = null
		if lay != Vector3.INF:
			if brain != null and is_instance_valid(brain) and brain.has_method("_lane_spares_friends")\
			and ( not brain._blast_spares_friends(lay) or not brain._lane_spares_friends(from, lay)):
				rockets += 1
				_rpg_loaded = true
				_refresh_rocket_kit()
				rpg_track_held += 1
				return
			rpg_at = lay
			rpg_tracked += 1
	if from.distance_squared_to(rpg_at) > 0.01:



		dir = Rocket.aim_dir(from, rpg_at)





	var arm_ex: Array = [get_rid()]
	if carrier != null and is_instance_valid(carrier) and carrier is CollisionObject3D:
		arm_ex.append((carrier as CollisionObject3D).get_rid())
	if RocketArm.on and not RocketArm.clear_ahead(get_world_3d().direct_space_state, from, dir, arm_ex):
		rockets += 1
		_rpg_loaded = true
		_refresh_rocket_kit()
		RocketArm.held += 1
		_rpg_blocked_ms = SimClock.ms()
		_rpg_blocked_at = global_position
		return



	if not _rpg_by_hand and brain != null and is_instance_valid(brain) and brain.has_method(&"release_line_holds")\
	and brain.release_line_holds(from, rpg_at, dir, arm_ex):
		rockets += 1
		_rpg_loaded = true
		_refresh_rocket_kit()
		_rpg_blocked_ms = SimClock.ms()
		_rpg_blocked_at = global_position
		return



	if not Rocket.old_aim and not _rpg_by_hand:
		var spread: = (Rocket.SPREAD + suppression * Rocket.SPREAD_FEAR)\
		* (1.0 + stagger * STAGGER_SPREAD) * aim_spread
		dir = (dir + Vector3(randfn(0.0, spread), randfn(0.0, spread * 0.75), 
			randfn(0.0, spread))).normalized()

	var r: = Rocket.new()
	game.add_child(r)
	r.launch(game, self, team, from, dir, from.distance_to(rpg_at))
	game.rockets_fired += 1






	if game.has_method("rpg_launch_fx"):
		game.rpg_launch_fx(from, rpg_venturi_point(from, dir), dir, global_position.y)
	game.on_sound(self, from, Game.Sfx.ROCKET)




func manpads_net_launched(pos: Vector3, dir: Vector3) -> void :
	if game == null:
		return
	ManpadsGunner.fx(game, pos, rpg_venturi_point(pos, dir), dir, global_position.y)





func rpg_venturi_point(from: Vector3, dir: Vector3) -> Vector3:
	if _rpg_venturi != null and is_instance_valid(_rpg_venturi):
		var v: = _rpg_venturi.global_position
		if v.distance_to(from) < 2.2:
			return v
	return from - dir * 1.35


func _show_warhead(v: bool) -> void :
	if _rpg_warhead != null and is_instance_valid(_rpg_warhead):
		_rpg_warhead.visible = v





func _refresh_rocket_kit() -> void :
	_show_warhead(_rpg_loaded and rockets > 0)
	var held: = _rpg_in_hand and firing_rpg and not dead and not downed
	if _rpg_round != null and is_instance_valid(_rpg_round):
		_rpg_round.visible = held
	var spare: = clampi(rockets - (1 if _rpg_loaded else 0) - (1 if held else 0), 
		0, _rpg_spares.size())
	for i in _rpg_spares.size():
		if is_instance_valid(_rpg_spares[i]):
			_rpg_spares[i].visible = i < spare
	if _pose != null:
		var take: = spare if held else spare - 1
		_pose.rpg_spare = _rpg_spares[take]\
		if take >= 0 and take < _rpg_spares.size() else null





func _cancel_rpg() -> void :
	firing_rpg = false
	rpg_t = 0.0
	rpg_stage = RpgStage.NONE
	_rpg_stage_at = 0.0
	_rpg_next = Vector3.INF
	_rpg_in_hand = false
	_refresh_rocket_kit()


func has_rocket() -> bool:
	return rockets > 0 and _rpg != null








func fire_pistol_at(at: Vector3) -> void :
	if dead or _pistol_cd > 0.0 or not downed:
		return
	_pistol_cd = randf_range(0.65, 1.4)
	pistol_out = true
	pistol_aim = at

	var origin: = chest_position() + Vector3.UP * 0.18
	var dir: = (at - origin)
	if dir.length_squared() < 0.01:
		return
	dir = dir.normalized()
	var spread: = BASE_SPREAD * PISTOL_SPREAD
	dir = (dir + Vector3(
		randfn(0.0, spread), randfn(0.0, spread * 0.6), randfn(0.0, spread))).normalized()

	var to: = origin + dir * 34.0
	var space: = get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(origin, to, 
		LAYER_WORLD | LAYER_SOLDIER, [get_rid()])
	q.collide_with_areas = false
	var res: = space.intersect_ray(q)
	var end: = to
	var hit_normal: = - dir
	var victim: Node = null
	if res:
		end = res.position
		hit_normal = res.normal
		if res.collider is Soldier and not res.collider.dead:
			victim = res.collider
	if victim and victim.team != team:
		victim.take_damage(cls.damage * 0.55, self)
	if game:
		game.on_shot(self, origin, end, victim, hit_normal, res.size() > 0, true)
		game.on_sound(self, origin, Game.Sfx.SHOT)



























func clear_pending_knock() -> void :
	if blast_state != Blast.FLIGHT:
		return
	blast_state = Blast.NONE
	knock_t = 0.0
	_knock_vel = Vector3.ZERO
	blast_spared = false
	blast_high = false
	_flight_g = FLIGHT_G
	_rise_clip = null
	_rise_take = 0.0
	_lie_clear()
	_planar_velocity = Vector3.ZERO









func _headroom_clear(height: float) -> bool:
	if not is_inside_tree():
		return true
	var from: = chest_position()
	var q: = PhysicsRayQueryParameters3D.create(from, from + Vector3.UP * height, 
		BODY_MASK)
	q.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()














func support_lost() -> void :
	if not is_inside_tree() or carrier != null:
		return
	if retired:
		_lower_retired()
		return
	var was: = velocity
	velocity = Vector3.DOWN
	move_and_slide()
	velocity = was
	_idle_slide_t = 0.0
	_move_slide_t = 0.0





func _lower_retired() -> void :
	var q: = PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.3, 
		global_position + Vector3.DOWN * 40.0, BODY_MASK)
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return
	var floor_y: float = (hit.position as Vector3).y
	var drop: = global_position.y - floor_y
	if drop < 0.05:
		return
	var tw: = create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(self, "global_position:y", floor_y, 
		sqrt(2.0 * drop / 18.0)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)





static func support_lost_over(men: Array, foot: Rect2, above_y: float) -> void :
	for s in men:
		if s == null or not is_instance_valid(s):
			continue
		var p: Vector3 = (s as Node3D).global_position
		if p.y < above_y or not foot.has_point(Vector2(p.x, p.z)):
			continue
		(s as Soldier).support_lost()




static func arc_time(vy: float, g: float) -> float:
	return 2.0 * maxf(vy, 0.0) / maxf(g, 0.01)





func knock_back(from: Vector3, power: float, spared: = false, fling: = 1.0) -> void :

	if drown_t >= 0.0:
		return

	if lying_stay_on and (downed or dead) and _down_frame >= 0\
	and _down_frame < Engine.get_physics_frames():
		if not TickCrew.phase or TickCrew.tally(&"Soldier.lying_stays"):
			lying_stays += 1
		return


	if prone != null and prone.active():
		_prone_frozen_t = 0.0
		prone.go_wounded()


		if prone_throw_on and prone.frozen and _anim_on and _pose != null:
			_pose.request_snapshot()
	_flight_wet = false
	tripped = false



	_end_duck()




	var away: = global_position - from
	away.y = 0.0
	if away.length_squared() < 0.04:
		away = - global_transform.basis.z
	away = away.normalized()




	fling = maxf(fling, 0.05)



	var small: = knocks(fling)
	var deal: = absi(hash(str(name) + str(Engine.get_physics_frames())))
	if small:
		away = away.rotated(Vector3.UP, KNOCK_VEER * _deal(deal, 0))




	var high: = false
	if fling_on:
		if fling_always:
			high = true
		elif power >= FLING_MIN_POWER:
			var near: = clampf((power - FLING_MIN_POWER) / (9.5 - FLING_MIN_POWER), 
				0.0, 1.0)
			var chance: = FLING_CHANCE * near * pow(fling, FLING_CHANCE_POW)
			high = randf() < chance


		if small:
			high = false



		if high and not _headroom_clear(fling_headroom(fling)):
			high = false
	blast_high = high
	_knock_small = small





	blast_spared = (spared or high) and not dead and not downed


	_lie_clear()
	hand_up_clear()

	_lie_more = HAND_UP.deal(self, clampf((power - 2.2) / 7.3, 0.0, 1.0), high)\
	if blast_spared and _full_game() else 0.0
	var p: = maxf(power, SPARED_POWER) if blast_spared else power

	p *= pow(fling, FLING_POWER_POW)
	var lift: = SPARED_LIFT if blast_spared else 1.0
	_flight_g = FLIGHT_G
	if high:



		_flight_g = FLING_G / pow(fling, FLING_G_POW)
		var up: = FLING_LIFT * pow(fling, FLING_LIFT_POW)
		var side: = Vector3.UP.cross(away).normalized()
		var out: = (away + side * randf_range(-0.28, 0.28)).normalized()
		_knock_vel = out * (p * FLING_OUT) + Vector3.UP * up
	elif small:

		_flight_g = KNOCK_G
		_knock_vel = away * (p * KNOCK_OUT)\
		+ Vector3.UP * ((p * 0.52 + 1.4) * lift * KNOCK_UP)
	else:
		_knock_vel = away * p + Vector3.UP * ((p * 0.52 + 1.4) * lift)

	knock_t = clampf(arc_time(_knock_vel.y, _flight_g) + FLIGHT_SLACK, 0.5, 
		FLIGHT_MAX)
	_launch_y = global_position.y
	blast_state = Blast.FLIGHT
	_roll_dir = away
	halt()
	stop_aiming()
	throwing = false
	throw_hatch = null
	_cancel_rpg()
	crouch_target = 0.0
	lean_target = 0.0
	crouch_amount = 0.0
	_planar_velocity = Vector3.ZERO
	add_suppression(0.65)
	if blast_spared:



		stagger_t = STAGGER_TIME
		stagger = 1.0
		_stagger_phase = 1.0 + randf() * DazeMotion.SEED_SPAN





	var shoved: = small and not blast_spared and not dead and not downed
	_set_pivot(0.0 if shoved else FLIGHT_PIVOT)



	_tumble_axis = Vector3.UP.cross(away).normalized()
	if _tumble_axis.length_squared() < 0.01:
		_tumble_axis = global_transform.basis.x
	var draw: = randf_range(3.4, 6.2)
	_tumble_rate = draw * clampf(p / 7.0, 0.4, 1.6)


	if randf() < 0.5 and not small:
		_tumble_rate = - _tumble_rate



	if high:
		_tumble_rate *= FLING_SPIN * pow(fling, FLING_SPIN_POW)
		_tumble_axis = (_tumble_axis + Vector3.UP * randf_range( - FLING_TILT, FLING_TILT)
			+ away * randf_range( - FLING_TILT * 0.5, FLING_TILT * 0.5)).normalized()
	elif small:




		_tumble_rate = signf(_tumble_rate) * KNOCK_SPIN * draw / 4.8\
		* p * KNOCK_OUT / (FLIGHT_PIVOT * RAGDOLL_SPIN)
		_tumble_axis = _tumble_axis.rotated(away, KNOCK_TILT * _deal(deal, 1))
		if shoved:
			_tumble_rate = signf(_tumble_rate) * KNOCK_SHOVE_LEAN\
			* clampf(p / 6.0, 0.4, 1.0) / maxf(arc_time(_knock_vel.y, _flight_g), 0.08)







	if not shoved:
		var twist: = KNOCK_TWIST * _deal(deal, 2) if small else 0.0


		_send_throw(twist)
		_start_ragdoll(away, p, twist)
	_rise_hold = -1.0


	_rise_clip = null
	_rise_phase = 0.0
	_rise_take = 0.0
	_cancel_shot_fall()
	_kill_fall_tween()


	if _tree != null:
		_tree.set("parameters/hit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


	HELMET_OFF.blown(self, high, small, shoved)













static var trip_on: = not UserArgs.args.has("--notrip")
static var trip_always: = UserArgs.args.has("--triptest")


const TRIP_CHANCE: = 0.45


const TRIP_CARRY: = 0.9
const TRIP_LIFT: = 0.9
const TRIP_SPIN: = 3.2


const TRIP_FIGHT: = 0.12

var tripped: = false
static var trips: = 0







static var trip_fetch_on: = not UserArgs.args.has("--oldtripfetch")




func leg_hit_at_run(n: int) -> void :
	if not trip_on or net_puppet or dead or downed or blast_state != Blast.NONE:
		return
	if not _stumble_ok() or _hit_run < 0.5:
		return
	var v: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)
	if v.length() < 2.2:
		return
	var u: = float(absi(hash("%s#trip%d" % [String(name), n])) % 1000) / 999.0
	if not trip_always and u >= TRIP_CHANCE * _hit_run:
		return
	trip(v)




func trip(v: Vector3) -> void :
	if blast_state != Blast.NONE or dead or downed or drown_t >= 0.0:
		return
	_flight_wet = false
	_end_duck()
	_lie_clear()
	hand_up_clear()
	_lie_more = 0.0
	blast_high = false
	_knock_small = false
	blast_spared = true
	tripped = true
	if not TickCrew.phase or TickCrew.tally(&"Soldier.trips"):
		trips += 1
	_flight_g = KNOCK_G
	var dir: = v.normalized()
	_knock_vel = v * TRIP_CARRY + Vector3.UP * TRIP_LIFT
	knock_t = clampf(arc_time(_knock_vel.y, _flight_g) + FLIGHT_SLACK, 0.5, FLIGHT_MAX)
	_launch_y = global_position.y
	blast_state = Blast.FLIGHT
	_roll_dir = dir
	halt()
	stop_aiming()
	throwing = false
	throw_hatch = null
	_cancel_rpg()
	crouch_target = 0.0
	lean_target = 0.0
	crouch_amount = 0.0
	_planar_velocity = Vector3.ZERO
	add_suppression(0.3)
	stagger_t = 0.0
	stagger = 0.0
	_set_pivot(FLIGHT_PIVOT)

	_tumble_axis = Vector3.UP.cross(dir).normalized()
	_tumble_rate = TRIP_SPIN
	_send_throw(0.0)
	_start_ragdoll(dir, TRIP_CARRY * v.length(), 0.0)
	_rise_hold = -1.0
	_rise_clip = null
	_rise_phase = 0.0
	_rise_take = 0.0
	_cancel_shot_fall()
	_kill_fall_tween()
	if game:
		game.on_sound(self, global_position, Game.Sfx.DOWN)















static var edge_fall_on: = not UserArgs.args.has("--oldedgefall")
const EDGE_REACH: = [0.35, 0.6, 0.85]
const EDGE_DROP: = 0.6
const EDGE_OVER: = 0.6
const EDGE_PACE: = 1.8
static var edge_falls: = 0
var _edge_fall: = false
var _edge_left: = 0.0




func _edge_drop() -> Vector3:
	if not is_inside_tree() or game == null or game.trench == null:
		return Vector3.ZERO

	if global_position.y < -0.35 or global_position.y > 1.2 or ladder != Ladder.NONE\
	or on_hull or carrier != null or below:
		return Vector3.ZERO


	if not game.trench.near_dug(global_position, float(EDGE_REACH[-1]) + 0.3):
		return Vector3.ZERO
	var dss: = get_world_3d().direct_space_state
	var best: = Vector3.ZERO
	var best_d: = INF
	for k in 12:
		var dir: = Vector3(cos(TAU * float(k) / 12.0), 0.0, sin(TAU * float(k) / 12.0))
		for d in EDGE_REACH:
			if float(d) >= best_d:
				break
			var p: Vector3 = global_position + dir * float(d)
			var q: = PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, 
				p + Vector3.DOWN * 2.5, LAYER_WORLD)
			var hit: = dss.intersect_ray(q)

			if hit.is_empty():
				break
			var hp: Vector3 = hit.position
			if global_position.y - hp.y > EDGE_DROP:
				if game.trench.contains_point(hp + Vector3.UP * 0.1):
					best = dir
					best_d = float(d)
				break
	return best * best_d if best != Vector3.ZERO else Vector3.ZERO











static var lying_stay_on: = not UserArgs.args.has("--oldlyingthrow")
static var lying_stays: = 0
var _down_frame: = -1

















static var rig_limp_on: = not UserArgs.args.has("--oldriglimp")


static var rig_limps: = 0
static var stand_strays: = 0

static var stand_stray_last: = ""

const STRAY_FADE: = 0.3



const PUPPET_UP_AFTER: = 1.0








func _stand_free(puppet: bool) -> void :
	if not rig_limp_on or dead or downed or revive_due:
		return
	var limp: = blast_state == Blast.LIMP
	if blast_state != Blast.NONE and not (puppet and limp):
		return
	if not body_fall.holds_standing():
		return
	if puppet and not limp and (body_fall.phase == BODY_FALL.Phase.CAPTURE
			or (body_fall.phase == BODY_FALL.Phase.FALL and body_fall.t < PUPPET_UP_AFTER)):
		return
	if not puppet:
		if not TickCrew.phase or TickCrew.tally(&"Soldier.stand_strays"):
			stand_strays += 1
		stand_stray_last = "%s with %s" % [name, body_fall.state_text()]
		if BODY_FALL.log_on:
			print("[bodyrig] %s on his feet with %s: let go of" % [name, body_fall.state_text()])
	body_fall.hand_back(RAGDOLL_FADE_OUT if limp else STRAY_FADE, false)















static var rifle_fetch_on: = not UserArgs.args.has("--oldrifleback")
const RIFLE_FETCH_MAX: = 10.0
const FETCH_REACH: = 0.6
const FETCH_PACE: = 1.2
const FETCH_BEND: = 0.9
const FETCH_GRASP: = 0.55
const FETCH_GIVE_UP: = 6.0
var rifle_down: = false
var rifle_down_at: = Transform3D.IDENTITY

var _rifle_down_pts: = PackedVector3Array()
var _rifle_fetch: = 0
var _fetch_t: = 0.0
var _fetch_give: = FETCH_GIVE_UP
var _fetch_point: = Vector3.ZERO
static var fetches: = 0

static var fetch_none: = 0
static var fetch_far: = 0


func _set_rifle_down(at: Transform3D) -> void :
	rifle_down = true
	rifle_down_at = at
	_rifle_down_pts = PackedVector3Array([at.origin, at.basis.x.normalized(), 
		at.basis.y.normalized()])


func _clear_rifle_down() -> void :
	rifle_down = false
	_rifle_fetch = 0
	_rifle_down_pts = PackedVector3Array()



func _advance_fetch(delta: float) -> bool:
	_fetch_t += delta
	if not rifle_down and _rifle_fetch != 2:
		_end_fetch()
		return false
	var to: = rifle_down_at.origin - global_position
	to.y = 0.0
	var d: = to.length()
	if _rifle_fetch == 1:
		if d > FETCH_REACH and _fetch_t < _fetch_give:
			var dir: = to / d
			desired_facing = dir
			velocity = dir * FETCH_PACE
			velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
			move_and_slide()
			_planar_velocity = Vector3(velocity.x, 0.0, velocity.z)
			return true
		_rifle_fetch = 2
		_fetch_t = 0.0
		_fetch_point = rifle_down_at.origin
		_planar_velocity = Vector3.ZERO
		if d > 0.05:
			desired_facing = to / d
		return true

	velocity = Vector3(0.0, -1.0 if is_on_floor() else velocity.y - 18.0 * delta, 0.0)
	move_and_slide()
	_planar_velocity = Vector3.ZERO
	crouch_target = 0.9 * sin(PI * clampf(_fetch_t / FETCH_BEND, 0.0, 1.0))
	if rifle_down and _fetch_t >= FETCH_BEND * FETCH_GRASP:
		rifle_down = false
		_rifle_down_pts = PackedVector3Array()
		fetches += 1
	if _fetch_t < FETCH_BEND:
		return true
	_end_fetch()
	return false


func _end_fetch() -> void :
	_rifle_fetch = 0
	crouch_target = 0.0
	if blast_state == Blast.FETCH:
		blast_state = Blast.NONE





func _begin_fetch() -> bool:
	if not rifle_down:
		return false
	blast_state = Blast.FETCH
	_rifle_fetch = 1
	_fetch_t = 0.0
	var off: = rifle_down_at.origin - global_position
	_fetch_give = maxf(FETCH_GIVE_UP, Vector2(off.x, off.z).length() / FETCH_PACE + 3.0)
	_planar_velocity = Vector3.ZERO
	return true

















func _exit_tree() -> void :
	_stop_ragdoll()

	if body_fall != null:
		body_fall.left_tree()




	if not dead and not _free_quiet and is_queued_for_deletion():
		var g: = get_parent()
		var in_roster: bool = g != null and g.get("soldiers") != null and g.soldiers.has(self)
		print("[freed-alive] %s team=%d below=%s downed=%s in_roster=%s frame=%d" % [name, team, 
			str(below), str(downed), str(in_roster), Engine.get_physics_frames()])




static var _free_quiet: = false










func _ragdoll_stale() -> bool:
	if not is_instance_valid(_ragdoll) or not _ragdoll.active:
		return false
	return Engine.get_physics_frames() - _ragdoll_tick > 1





func ragdoll_driving() -> bool:
	return is_instance_valid(_ragdoll) and _ragdoll.active










func _start_ragdoll(away: Vector3, power: float, twist: = 0.0) -> void :
	if rag_hold != RagHold.NONE or ragdoll_driving():
		_end_rag_hold()
	if _skel != null and _anim_on and BODY_FALL.throw_ok(self):
		BODY_FALL.throw(self, _knock_vel, _throw_spin(twist), _throw_flail(), _flight_g)







func _throw_spin(twist: float) -> Vector3:
	var spin: = _tumble_axis * (_tumble_rate * RAGDOLL_SPIN)
	var along: = global_transform.basis.y.normalized()
	if blast_high:
		var u: = float(absi(hash(String(name) + "#twist" + str(Engine.get_physics_frames())))
			%2001) / 1000.0 - 1.0
		spin += along * (FLING_TWIST * u)
	else:
		spin += along * twist
	return spin




func _throw_flail() -> float:
	if tripped and not dead:
		return TRIP_FIGHT
	return 0.0 if dead or _knock_small else (1.0 if blast_spared and not downed else 0.3)




func _send_throw(twist: float) -> void :
	if net_puppet or game == null or not BODY_FALL.enabled:
		return
	var ng = game.get("net_game")
	if ng == null or ng.get("body") == null:
		return
	ng.body.ev_throw(self, _knock_vel, _throw_spin(twist), _throw_flail(), _flight_g)








func thrown_off_hull(vel: Vector3, g: float) -> void :
	if net_puppet:
		return
	BODY_FALL.throw(self, vel, Vector3.ZERO, 0.0, g, true)
	if game == null or not BODY_FALL.enabled:
		return
	var ng = game.get("net_game")
	if ng != null and ng.get("body") != null:
		ng.body.ev_throw(self, vel, Vector3.ZERO, 0.0, g)




func rig_throwing() -> bool:
	return body_fall != null and body_fall.has_throw()









func _hold_pivot_for_rig() -> void :
	if net_puppet or (dead and not downed):
		return
	_kill_fall_tween()
	_fall.quaternion = Quaternion.IDENTITY
	_set_pivot(0.0)












func _stop_ragdoll() -> void :
	if is_instance_valid(_ragdoll):
		_ragdoll.release()






func _step_ragdoll(delta: float, simulate: = true) -> void :
	if not is_instance_valid(_ragdoll) or not _ragdoll.active:
		return



	if not _anim_on:
		_stop_ragdoll()
		return


	_ragdoll_tick = Engine.get_physics_frames()
	if simulate:
		_ragdoll.step(delta, global_position, global_position.y)
	_ragdoll.weight = move_toward(_ragdoll.weight, 1.0, delta / RAGDOLL_FADE_IN)







func _set_pivot(h: float) -> void :
	if is_equal_approx(_pivot_h, h):
		return
	_pivot_h = h
	_fall.position.y = h
	_apply_model_y()







var _stair_drop: = 0.0


func _apply_model_y() -> void :
	if _model != null:
		var y: = - _pivot_h - _foot_plant + _bank_lift + _stair_drop


		if push_dedupe and _model.position.y == y:
			return
		_model.position.y = y








func _measure_feet() -> void :
	_foot_bones = PackedInt32Array()
	_sole_drop = 0.0
	if _skel == null:
		return
	var lo: = INF
	for i in _skel.get_bone_count():
		var nm: String = _skel.get_bone_name(i)
		if "Foot" in nm or "Toe" in nm:
			_foot_bones.append(i)
			lo = minf(lo, _skel.get_bone_global_rest(i).origin.y)
	if lo < INF:
		_sole_drop = lo * _model.scale.y

















var _foot_plant_snap: = false


func _update_foot_plant(delta: float) -> void :
	var want: = 0.0
	var eligible: bool = not dead and not downed\
	and blast_state == Blast.NONE\
	and vault_state == Vault.NONE\
	and drown_t < 0.0\
	and not cover_entry_active()\
	and (net_on_floor if net_puppet else is_on_floor())
	if eligible and _skel != null and not _foot_bones.is_empty():
		var lo: = INF
		var st: Transform3D = _skel.global_transform
		for i in _foot_bones:
			lo = minf(lo, (st * _skel.get_bone_global_pose(i)).origin.y)
		if lo < INF:






			want = clampf(lo - global_position.y - _sole_drop + _foot_plant
				- _bank_lift, 0.0, FOOT_PLANT_MAX)
	if _foot_plant_snap:
		_foot_plant_snap = false
		_foot_plant = want
	else:
		var step: float = FOOT_PLANT_RATE * maxf(delta, 0.0001)
		_foot_plant = move_toward(_foot_plant, want, step)
	_apply_model_y()






















func _update_bank_lift(delta: float, snap: bool) -> void :
	if _no_bank_lift < 0:
		_no_bank_lift = 1 if UserArgs.args.has("--nobanklift") else 0
	if throwing or firing_rpg:
		if _bank_lift != 0.0:
			_bank_lift = 0.0
			_apply_model_y()
		return
	var want: = 0.0
	if _no_bank_lift == 0 and game != null and not dead and not downed\
	and blast_state == Blast.NONE and vault_state == Vault.NONE\
	and not cover_entry_active() and ladder == Ladder.NONE\
	and carrier == null:
		var p: = global_position
		if traversing_trench() or p.y > - TrenchNet.DEPTH * 0.45:
			var tr = game.get(&"trench")
			if tr != null:
				want = maxf(0.0, float(tr.drawn_ground_y(p)) - p.y)



				if trench_traverse == TrenchTraverse.JUMP_IN and TRENCH_DROP.on():
					want *= TRENCH_DROP.lift_w(trench_traverse_phase)
				elif trench_traverse == TrenchTraverse.CLIMB_OUT:
					want *= _smooth01((trench_traverse_phase - 0.7) / 0.1)
				elif trench_traverse == TrenchTraverse.CLIMB_DOWN:
					want *= _smooth01((0.3 - trench_traverse_phase) / 0.1)
	if snap:
		_bank_lift = want
	else:
		_bank_lift = move_toward(_bank_lift, want, 
			(BANK_RISE if want > _bank_lift else BANK_SETTLE) * maxf(delta, 0.0001))
	_apply_model_y()




func _kill_fall_tween() -> void :
	if _fall_tween != null and _fall_tween.is_valid():
		_fall_tween.kill()
	_fall_tween = null
	_drop_send = false










func _advance_knock(delta: float) -> bool:


	if tumble_land != null:
		TumbleLand.tick(self, delta)
	match blast_state:
		Blast.FLIGHT:
			return _advance_flight(delta)
		Blast.ROLL:
			return _advance_roll(delta)
		Blast.SETTLE:
			return _advance_settle(delta)
		Blast.RISE:
			return _advance_rise(delta)
		Blast.LIMP:
			return _advance_limp(delta)
		Blast.FETCH:
			return _advance_fetch(delta)
	return false


func _advance_flight(delta: float) -> bool:
	knock_t -= delta
	_knock_vel.y -= _flight_g * delta
	velocity = _knock_vel
	move_and_slide()



	if not rig_throwing():





		_fall.rotate((global_transform.basis.inverse() * _tumble_axis).normalized(), 
			_tumble_rate * delta)
		if blast_high:
			_tumble_rate *= exp( - FLING_SPIN_DRAG * delta)





	if not _flight_wet and _knock_vel.y < 0.0\
	and global_position.y < WaterNet.WATER_Y - 0.15:
		var deep: = _river_depth()
		if deep > DrownMotion.DEEP:
			_flight_wet = true
			var hit: = clampf(0.3 + _knock_vel.length() * 0.035, 0.3, 0.75)
			if dead or downed or not DrownMotion.enabled:
				_drown_splash(global_position, hit, true)
				if downed and not dead and DrownMotion.enabled:
					_drowned_out()
			else:
				_end_flight_wet()
				into_the_river(hit, "thrown")
				return true

	var landed: = is_on_floor() and _knock_vel.y <= 0.0
	if not landed and knock_t > 0.0:
		return true

	knock_t = 0.0
	var speed: = Vector2(_knock_vel.x, _knock_vel.z).length()


	var drop: = maxf( - _knock_vel.y, 0.0)



	_mark_ground(_knock_vel, true)
	_knock_vel = Vector3.ZERO
	if blast_spared and not dead and not downed:
		_start_roll(speed, drop)
		return true


	if game != null and drop > 7.0:
		game.spawn_dust(global_position, _roll_dir, 4 + int(drop * 0.35), 
			clampf(0.9 + drop * 0.05, 0.9, 1.9))





	if rig_limp_on and not dead and not downed and rig_throwing():
		body_fall.hand_back(RAGDOLL_FADE_OUT)
		rig_limps += 1
		_roll_speed = 0.0
		_start_limp()
		return true
	blast_state = Blast.NONE
	blast_high = false
	_flight_g = FLIGHT_G



	if TumbleLand.enabled and not rig_throwing() and _fall != null:
		if downed or dead:
			TumbleLand.lie(self, crawling)
		else:
			TumbleLand.stand(self)
		if game:
			game.on_sound(self, global_position, Game.Sfx.DOWN)
		return false
	_set_pivot(0.0)
	_land_from_knock()
	return false









func _start_roll(speed: float, drop: = 0.0) -> void :
	blast_state = Blast.ROLL
	_roll_len = randf_range(ROLL_TIME.x, ROLL_TIME.y)
	_roll_t = _roll_len






	var steep: = clampf(drop / maxf(drop + speed, 0.01), 0.0, 1.0)
	_roll_speed = clampf(speed * 0.86, lerpf(ROLL_FLOOR_OLD if old_roll else ROLL_FLOOR, 
		ROLL_DROP_FLOOR, steep), ROLL_TOP_OLD if old_roll else ROLL_TOP)
	_roll_spin = 0.0
	_roll_rate = randf_range(9.5, 14.0) * (1.0 if randf() < 0.5 else -1.0)



	if _knock_small:
		_roll_speed = speed * KNOCK_SKID_KEEP
		_roll_rate = 0.0
	_dust_t = 0.0
	_scrape_at = global_position




	var along: = global_transform.basis.inverse() * _roll_dir
	along.y = 0.0
	if along.length_squared() < 0.001:
		along = Vector3(0, 0, -1)
	along = along.normalized()


	var z_col: = - Vector3.UP
	var x_col: = along.cross(z_col).normalized()
	_roll_lie = Basis(x_col, along, z_col).orthonormalized().get_rotation_quaternion()







	if not rig_throwing():
		if TumbleLand.enabled:



			TumbleLand.nearest_roll(self)



			_roll_rate = 0.0
			TumbleLand.roll(self)
		else:
			_fall.quaternion = _roll_lie
			_set_pivot(ROLL_PIVOT)

	if game:
		game.on_sound(self, global_position, Game.Sfx.IMPACT)

		game.spawn_dust(global_position, _roll_dir, 6 + int(drop * 0.35), 
			clampf(1.25 + drop * 0.05, 1.25, 2.1))


func _advance_roll(delta: float) -> bool:

	if _lie_on:
		return _advance_lie(delta)
	_roll_t -= delta
	_roll_speed *= exp( - (KNOCK_SKID if _knock_small
		else (ROLL_FRICTION if old_roll else ROLL_DECAY)) * delta)
	_roll_spin += _roll_rate * delta


	_roll_rate *= exp( - ROLL_FRICTION * 0.42 * delta)

	velocity = _roll_dir * _roll_speed
	velocity.y = -2.0 if is_on_floor() else velocity.y - 26.0 * delta
	move_and_slide()












	if not rig_throwing() and not TumbleLand.active(self):
		_set_pivot(_approach(_pivot_h, ROLL_PIVOT, 16.0, delta))
		_fall.quaternion = _lie_spun()


	_dust_t -= delta
	if _dust_t <= 0.0 and game != null and not _knock_small:
		_dust_t = 0.075
		game.spawn_dust(global_position, _roll_dir, 2, 0.7)
	_scrape_ground()










	var still: bool = rig_throwing() and not _knock_small\
	and _roll_t < _roll_len - ROLL_MIN and body_fall.throw_calm()
	var moving: = _roll_speed > ROLL_STOP or _knock_small
	if _roll_t > 0.0 and moving and not still:
		return true

	if _lie_more > 0.0 and HAND_UP.enabled:
		_lie_on = true
		_seek_t = 0.0
		if rig_throwing():
			_store_lie_pts()
		return true
	_start_settle()
	return true




func _lie_spun() -> Quaternion:
	var axis: = _roll_lie * Vector3.UP
	if axis.length_squared() < 0.001:
		return _roll_lie
	return Quaternion(axis.normalized(), _roll_spin) * _roll_lie






func _start_settle() -> void :
	blast_state = Blast.SETTLE
	_settle_t = 0.0
	_rig_rise_wait = false
	if rig_throwing():
		_rig_rise_wait = true
		if _anim_on and _pose != null:
			_pose.request_snapshot()
		return
	_rise_clip = null
	_start_rise()


func _advance_settle(delta: float) -> bool:
	_settle_t += delta


	velocity.x = 0.0
	velocity.z = 0.0
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()

	if _rig_rise_wait:
		if not _anim_on or _pose == null or _pose.snap_ready or _settle_t > RIG_RISE_WAIT:
			_rig_rise_wait = false
			_rig_rise(_anim_on and _pose != null and _pose.snap_ready)
		return true
	_start_rise()
	return true








func _rig_rise(faded: bool) -> void :
	var body: = _pose.snap_body() if faded and _pose != null else PackedVector3Array()
	var pts: = _pose.snap_particles() if faded and _pose != null else PackedVector3Array()
	var face_up: = true
	var axis: = Vector3.ZERO
	if body.size() == 3:
		var up: Vector3 = (body[1] + body[2]) * 0.5 - body[0]
		axis = Vector3(up.x, 0.0, up.z)
		face_up = (body[1] - body[2]).cross(up).y >= 0.0


	rifle_down = false
	if rifle_fetch_on and body_fall != null and not net_puppet:
		var rt = body_fall.rifle_on_ground()
		if rt == null:
			if not TickCrew.phase or TickCrew.tally(&"Soldier.fetch_none"):
				fetch_none += 1
		else:
			var ro: Vector3 = (rt as Transform3D).origin
			var rd: = Vector2(ro.x - global_position.x, ro.z - global_position.z).length()
			if BodyFall.log_on:
				print("[bodyrig] %s up: his rifle %.1f m off" % [name, rd])
			if rd < RIFLE_FETCH_MAX:
				_set_rifle_down(rt)
			else:
				if not TickCrew.phase or TickCrew.tally(&"Soldier.fetch_far"):
					fetch_far += 1
	if body_fall != null:
		body_fall.release_for_rise()
	_kill_fall_tween()
	_fall.quaternion = Quaternion.IDENTITY
	_fall.position.y = 0.0
	_set_pivot(0.0)
	crouch_amount = 0.0
	crouch_target = 0.0
	_planar_velocity = Vector3.ZERO
	var rc: = rise_clips()
	var on_back: RiseAnim.Clip = rc.get("hard") if rise_takes else null
	var on_face: RiseAnim.Clip = rc.get("quick") if rise_takes else null
	if pts.size() == Ragdoll.N and axis.length_squared() > 0.01\
	and on_back != null and on_face != null:
		var lying_face: Vector3 = (body[1] - body[2]).cross(
			(body[1] + body[2]) * 0.5 - body[0]).normalized()
		face_up = _entry_cost(on_back, pts, axis, body[0], lying_face)\
		<= _entry_cost(on_face, pts, axis, body[0], lying_face)
	var clip: RiseAnim.Clip = on_back if face_up else on_face
	if BODY_FALL.log_on:
		var off0: = Vector3.INF
		if clip != null and body.size() == 3:
			off0 = body[0] - _skel.global_transform * clip.entry_hips
			off0.y = 0.0
		print("[bodyrig] %s up off the throw: copy %s, %s, the take's pelvis %.2f m off his" % [
			name, "in hand" if faded else "MISSING", clip.key if clip != null else "no take", 
			off0.length() if off0 != Vector3.INF else -1.0])
	if clip == null:

		_rise_clip = null
		_fall.quaternion = _lie_spun()
		_set_pivot(ROLL_PIVOT)
		_start_rise()
		return


	if axis.length_squared() > 0.01:
		var a: Vector3 = _skel.global_transform.basis * clip.entry_axis
		a.y = 0.0
		if a.length_squared() > 1e-06:
			rotate_y(a.normalized().signed_angle_to(axis.normalized(), Vector3.UP))
		var off: Vector3 = body[0] - _skel.global_transform * clip.entry_hips
		off.y = 0.0
		if off.length() < 1.4:
			global_position += off
	_yaw_snap = (_yaw_snap + 1) % 256
	reset_physics_interpolation()
	pose_this_frame()
	blast_state = Blast.RISE
	_rise_clip = clip
	_rise_phase = 0.0
	_rise_take = 1.0
	_rise_t = 0.0
	_rise_yaw = 0.0
	_rise_from_pos = global_position
	_rise_hold = float(THROW_RISE_HOLD.get(clip.key, 0.0))
	desired_facing = - global_transform.basis.z
	if faded:
		_pose.start_snapshot_fade(float(THROW_RISE_FADE.get(clip.key, 0.6)), true, true)
	if game:
		game.on_sound(self, global_position, Game.Sfx.DOWN, false)






func _start_rise() -> void :
	blast_state = Blast.RISE
	_rise_t = 0.0
	_rise_phase = 0.0
	_rise_take = 0.0


	_rise_from = _fall.quaternion if TumbleLand.enabled else _lie_spun()
	_rise_h0 = _pivot_h if TumbleLand.enabled else ROLL_PIVOT
	_rise_from_pos = global_position
	_rise_yaw = 0.0
	_roll_speed = 0.0
	crouch_amount = 1.0
	crouch_target = 0.0
	if game:
		game.on_sound(self, global_position, Game.Sfx.DOWN, false)


func _advance_rise(delta: float) -> bool:
	if _rise_clip != null:
		return _advance_rise_take(delta)
	_rise_t += delta
	var f: = clampf(_rise_t / RISE_TIME, 0.0, 1.0)


	var e: = f * f * (3.0 - 2.0 * f)
	_fall.quaternion = _rise_from.slerp(Quaternion.IDENTITY, e)
	_set_pivot(lerpf(_rise_h0, 0.0, e))


	crouch_amount = (1.0 - e) * 0.9
	crouch_target = crouch_amount

	velocity.x = 0.0
	velocity.z = 0.0
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()

	if f < 1.0:
		return true
	return _finish_rise()










func _advance_rise_take(delta: float) -> bool:
	_rise_t += delta



	if TumbleLand.enabled and _pose != null and _anim_on:
		_pose.keep_snapshot_fresh()
	var prev: = _rise_phase



	var hold: = _rise_hold if _rise_hold >= 0.0 else _rise_clip.hold
	if _rise_t > hold:
		_rise_phase = clampf(_rise_phase + delta / maxf(_rise_clip.play_time, 0.05), 0.0, 1.0)

	_tq_rest(delta)




	_rise_take = clampf(_rise_take + delta / RAGDOLL_FADE_OUT, 0.0, 1.0)





	var yaw: = _rise_clip.yaw_at(_rise_phase)
	rotate_y(yaw - _rise_yaw)
	_rise_yaw = yaw













	var along: = _rise_clip.travel_at(_rise_phase) - _rise_clip.travel_at(prev)
	var frame: = global_transform.basis if _skel == null\
	else Basis(Vector3.UP, - _rise_yaw) * _skel.global_transform.basis
	var step: = (frame * _rise_clip.travel_dir) * (along * _rise_clip.travel_m)
	step.y = 0.0
	velocity = step / maxf(delta, 0.0001)
	velocity.y = -1.0 if is_on_floor() else -18.0 * delta
	move_and_slide()




	crouch_amount = 0.0
	crouch_target = 0.0

	if _rise_phase < 1.0:
		return true
	return _finish_rise()



func _finish_rise() -> bool:


	var revived: = _rise_clip != null and _rise_clip.favours >= 0
	var helped: = _rise_clip != null and _rise_clip.helped
	_fall.quaternion = Quaternion.IDENTITY
	_set_pivot(0.0)
	crouch_amount = 0.0
	crouch_target = 0.0
	blast_state = Blast.NONE
	blast_spared = false
	blast_high = false
	_flight_g = FLIGHT_G
	_rise_clip = null
	_rise_take = 0.0
	_rise_hold = -1.0
	if revived:
		_planar_velocity = Vector3.ZERO
		start_wound_limp()
		return false



	if helped:
		if not (is_instance_valid(helped_by) and helped_by.hand_up_to == self):
			helped_by = null
		stagger_t = maxf(stagger_t, HAND_UP.DAZE_AFTER)
		stagger = clampf(stagger_t / (STAGGER_TIME * 0.5), 0.0, 1.0)
		_planar_velocity = Vector3.ZERO
		return false



	if tripped:
		tripped = false
		_planar_velocity = Vector3.ZERO
		return _begin_fetch() if trip_fetch_on else false















	stagger_t = maxf(stagger_t, STAGGER_AFTER)
	stagger = 1.0







	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	_planar_velocity = fwd.normalized() * DazeMotion.RISE_STEP\
	if fwd.length_squared() > 0.01 else Vector3.ZERO

	return _begin_fetch()










func _start_limp() -> void :
	blast_state = Blast.LIMP
	_set_pivot(0.0)
	_land_from_knock()


func _advance_limp(delta: float) -> bool:


	velocity.x = 0.0
	velocity.z = 0.0
	if _knock_small:
		_roll_speed *= exp( - KNOCK_SKID * delta)
		velocity.x = _roll_dir.x * _roll_speed
		velocity.z = _roll_dir.z * _roll_speed
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()


	if body_fall != null and body_fall.lie_fading():
		return true
	blast_state = Blast.NONE
	blast_high = false
	_flight_g = FLIGHT_G
	return false





func _land_from_knock() -> void :
	_kill_fall_tween()
	var tw: = create_tween()
	_fall_tween = tw
	tw.set_parallel(true)
	var rest: = Quaternion.IDENTITY
	if downed or dead:


		rest = FALL_PRONE if crawling else FALL_SUPINE
	tw.tween_property(_fall, "quaternion", rest, 0.45)\
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_fall, "position:y", DOWN_LIFT if (downed or dead) else 0.0, 0.35)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if game:
		game.on_sound(self, global_position, Game.Sfx.DOWN)





func blast_helpless() -> bool:




	return blast_state != Blast.NONE or revive_due or drown_t >= 0.0






func _end_blast(going_down: = false) -> void :





	_take_laid = false
	if going_down and TumbleLand.enabled and _rise_clip != null and _pose != null\
	and _pose.snap_fresh() and not rig_throwing():
		_face_body_axis()
		var eq = _lying_pivot()
		if eq == null:
			eq = FALL_SUPINE
		_kill_fall_tween()
		_set_pivot(0.0)
		_fall.quaternion = eq
		_fall.position = Vector3(0.0, DOWN_LIFT, 0.0)


		TumbleLand.under_copy(self)
		_take_laid = true
		_pose.start_snapshot_fade(TumbleLand.TAKE_CUT_FADE, false, false, false, 
			SoldierPose.SNAP_SMOOTH)
	blast_spared = false
	stagger = 0.0
	stagger_t = 0.0
	_rise_clip = null
	_rise_take = 0.0
	_rise_hold = -1.0
	tripped = false


	_rig_rise_wait = false







	if blast_state == Blast.FLIGHT:
		return
	blast_high = false
	_flight_g = FLIGHT_G
	if blast_state == Blast.ROLL or blast_state == Blast.SETTLE\
	or blast_state == Blast.RISE or blast_state == Blast.LIMP\
	or blast_state == Blast.FETCH:
		blast_state = Blast.NONE



		if going_down and TumbleLand.enabled and not rig_throwing() and not _take_laid\
		and TumbleLand.pivot_off_upright(self):
			TumbleLand.lie(self, crawling, true)
		else:
			_set_pivot(0.0)
	_lie_clear()








func _advance_lie(delta: float) -> bool:
	velocity.x = 0.0
	velocity.z = 0.0
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()
	_lie_body(delta)
	if _up_due:
		_come_round_helped(delta)
		return true


	if helped_by != null:
		if is_instance_valid(helped_by) and not helped_by.dead and not helped_by.downed\
		and helped_by.hand_up_to == self:
			_help_wait += delta
			if _help_wait < HAND_UP.WAIT_MAX or helped_by.hand_up_t >= 0.0:
				return true
			HAND_UP.waited_out += 1
			helped_by.hand_up_clear()
		helped_by = null
	_lie_more -= delta
	if _lie_more > 0.0:
		_seek_t -= delta
		if _seek_t <= 0.0:
			_seek_t = HAND_UP.SEEK_EVERY
			if _lie_more > HAND_UP.LEFT_MIN:
				HAND_UP.seek(self)
		return true

	HAND_UP.alone += 1
	_lie_clear()
	_start_settle()
	return true







func _lie_body(delta: float) -> void :



	if rig_throwing():
		if not net_puppet and _lie_pts.is_empty() and body_fall.lying():
			_store_lie_pts()
		return
	if not ragdoll_driving():
		if not net_puppet:
			_lie_pts = PackedVector3Array()
		_set_pivot(_approach(_pivot_h, ROLL_PIVOT, 16.0, delta))
		_fall.quaternion = _lie_spun()
		return

	var push: = _shake_push()
	if push != Vector3.INF:
		if not _ragdoll.parked() or _ragdoll.claim():
			_ragdoll.set_pins(PackedInt32Array([_shake_pt]), 
				PackedVector3Array([_shake_at + push]))
			_step_ragdoll(delta)
			return

		_shake_pt = -1
	if _ragdoll.pin_count() > 0:
		_ragdoll.clear_pins()
	if not _ragdoll.parked():
		_step_ragdoll(delta)
		if ragdoll_driving() and _ragdoll.motion(delta) < ROLL_CALM:
			_ragdoll.park()
		return

	_step_ragdoll(delta, false)




func _store_lie_pts() -> void :
	if net_puppet or not rig_throwing():
		return
	var pts: PackedVector3Array = body_fall.lie_points()
	if pts.size() == Ragdoll.N:
		var at: = global_position
		_lie_pts.resize(Ragdoll.N)
		for p in Ragdoll.N:
			_lie_pts[p] = pts[p] - at





func _shake_push() -> Vector3:
	var m: = helped_by
	if not is_instance_valid(m) or m.hand_up_to != self or not HAND_UP.shaking(m.hand_up_t):
		_shake_pt = -1
		_shake_at = Vector3.INF
		return Vector3.INF
	if _shake_pt < 0:
		if not ragdoll_driving():
			return Vector3.INF
		var l: = _ragdoll.at(Ragdoll.SH_L)
		var r: = _ragdoll.at(Ragdoll.SH_R)
		var mp: = m.global_position
		_shake_pt = Ragdoll.SH_L if l.distance_squared_to(mp) <= r.distance_squared_to(mp)\
		else Ragdoll.SH_R
		_shake_at = _ragdoll.at(_shake_pt)
	return HAND_UP.shake(m.hand_up_t, _shake_at - m.global_position)





func _come_round_helped(delta: float) -> void :
	_up_wait += delta
	var faded: = false
	if _up_wait < HAND_UP.COME_ROUND:
		if _anim_on and _pose != null:
			_pose.request_snapshot()
		return
	if _anim_on and _pose != null and _pose.snap_ready:
		faded = true
	elif _anim_on and _pose != null and _up_wait < HAND_UP.COME_ROUND + 0.5:
		_pose.request_snapshot()
		return
	var m: = helped_by
	_lie_clear()
	helped_by = m
	if _skel == null or _pose == null or not rise_clips().has(RiseAnim.helped_key(true))\
	or not rise_clips().has(RiseAnim.helped_key(false)):
		_start_settle()
		return
	_held_arm = _near_arm_to(m, faded)
	HAND_UP.pulled += 1
	_start_revive_rise(faded, true)




func _near_arm_to(m: Soldier, faded: bool) -> int:
	if not is_instance_valid(m):
		return SoldierPose.LEFT
	var mp: = m.global_position
	var body: = _pose.snap_body() if faded else PackedVector3Array()
	if body.size() == 3:
		return SoldierPose.LEFT if body[1].distance_squared_to(mp)\
		<= body[2].distance_squared_to(mp) else SoldierPose.RIGHT
	var sh: = shoulder_points()
	return SoldierPose.LEFT if (sh[0] as Vector3).distance_squared_to(mp)\
	<= (sh[1] as Vector3).distance_squared_to(mp) else SoldierPose.RIGHT



func _lie_clear() -> void :
	_lie_on = false
	_lie_more = 0.0
	_up_due = false
	_up_wait = 0.0
	_help_wait = 0.0
	_lie_pts = PackedVector3Array()
	_shake_pt = -1
	_shake_at = Vector3.INF
	helped_by = null



func lying_on() -> bool:
	return _lie_on and not _up_due and blast_state == Blast.ROLL and not dead and not downed



func pull_up_by(m: Soldier) -> void :
	if not lying_on() or m != helped_by:
		return
	_up_due = true
	_up_wait = 0.0





func lying_chest() -> Vector3:
	if ragdoll_driving():
		return _ragdoll.at(Ragdoll.CHEST)
	if _pose != null and _pose.shoulders_ready and _skel != null:
		var g: = _skel.global_transform
		return (g * _pose.shoulder_local[0] + g * _pose.shoulder_local[1]) * 0.5
	var along: = Vector3(_roll_dir.x, 0.0, _roll_dir.z)
	along = along.normalized() if along.length_squared() > 0.0001 else Vector3.FORWARD
	return global_position + along * 1.04 + Vector3.UP * ROLL_PIVOT







func lying_shoulder(from: Vector3) -> Vector3:
	if _pose != null and _pose.shoulders_ready and _skel != null:
		return near_shoulder(from)
	if ragdoll_driving():
		var l: = _ragdoll.at(Ragdoll.SH_L)
		var r: = _ragdoll.at(Ragdoll.SH_R)
		return l if l.distance_squared_to(from) <= r.distance_squared_to(from) else r
	var c: = lying_chest()
	var a: = lying_axis()
	var across: = Vector3( - a.z, 0.0, a.x) * 0.18
	var p: = c + a * 0.12
	return p + across if (p + across).distance_squared_to(from)\
	<= (p - across).distance_squared_to(from) else p - across


func lying_axis() -> Vector3:
	var a: = _roll_dir
	if ragdoll_driving():
		a = _ragdoll.at(Ragdoll.HEAD) - _ragdoll.at(Ragdoll.HIPS)
	elif _pose != null and _pose.shoulders_ready and _skel != null:
		var g: = _skel.global_transform
		a = (g * _pose.shoulder_local[0] + g * _pose.shoulder_local[1]) * 0.5\
		- g * _pose.hips_local
	a.y = 0.0
	return a.normalized() if a.length_squared() > 0.0001 else Vector3.FORWARD




func hand_up_begin(to: Soldier) -> void :
	if to == null or not is_instance_valid(to) or to != hand_up_to:
		return
	hand_up_t = 0.0
	_hand_up_said = false
	_hand_up_acked = false
	_let_go_t = -1.0
	_hand_up_side = -1
	halt()
	stop_aiming()
	lean_target = 0.0
	set_stance(1.0)



func hand_up_clear() -> void :
	if hand_up_to == null and hand_up_t < 0.0:
		return
	if is_instance_valid(hand_up_to) and hand_up_to.helped_by == self\
	and not hand_up_to._up_due and hand_up_to.blast_state != Blast.RISE:
		hand_up_to.helped_by = null

	if hand_up_t >= 0.0 and keeping_station():
		end_station()
	_hand_up_side = -1
	hand_up_to = null
	hand_up_t = -1.0
	_let_go_t = -1.0



func handing_up() -> bool:
	return hand_up_to != null





func _advance_hand_up(delta: float) -> void :
	if hand_up_t < 0.0:
		return
	var to: = hand_up_to
	if not is_instance_valid(to) or to.dead or to.downed or to.helped_by != self\
	or dead or downed or blast_helpless() or in_melee or carrier != null:
		hand_up_clear()
		return
	hand_up_t += delta
	var clip: = to._helped_clip()
	var phase: = to._rise_phase if clip != null else 0.0

	var up: = clip != null and phase >= float(HAND_UP.STAND_AT.get(clip.key, 
		clip.grip.x - HAND_UP.STAND_LEAD))
	set_stance(0.0 if up else 1.0)



	if up and _let_go_t < 0.0:
		var sh: = to.near_shoulder(global_position)
		var off: = Vector3(global_position.x - sh.x, 0.0, global_position.z - sh.z)
		if off.length_squared() > 0.0001:
			var spot: = Vector3(sh.x, global_position.y, sh.z) + off.normalized() * HAND_UP.HAUL_GAP
			if spot.distance_to(global_position) > 0.1:



				keep_station(spot, Vector3(to.velocity.x, 0.0, to.velocity.z))
			elif keeping_station():
				end_station()
	elif keeping_station():
		end_station()

	var at: = to.lying_shoulder(global_position) if clip == null else to.global_position
	var f: = Vector3(at.x - global_position.x, 0.0, at.z - global_position.z)
	if f.length_squared() > 0.01:
		face(f.normalized())
	if not _hand_up_said and hand_up_t >= HAND_UP.SAY_AT:
		_hand_up_said = true
		_say_hand_up(&"handup", to)
	if clip == null and hand_up_t >= HAND_UP.KNEEL + HAND_UP.SHAKE:
		to.pull_up_by(self)
	if _let_go_t < 0.0 and clip != null and phase >= clip.grip.z:
		_let_go_t = 0.0
		if not _hand_up_acked:
			_hand_up_acked = true
			to._say_hand_up(&"handup_ack", self)
	if _let_go_t < 0.0 and (hand_up_t > HAND_UP.KNEEL + HAND_UP.SHAKE + HAND_UP.PULL_MAX\
	or (clip == null and not to._up_due and to.blast_state != Blast.ROLL)):
		_let_go_t = 0.0
	if _let_go_t >= 0.0:
		_let_go_t += delta
		if _let_go_t >= HAND_UP.LET_GO:
			hand_up_clear()



func _helped_clip() -> RiseAnim.Clip:
	if blast_state == Blast.RISE and _rise_clip != null and _rise_clip.helped:
		return _rise_clip
	return null



func _say_hand_up(bank: StringName, about: Soldier) -> void :
	if game == null or net_puppet:
		return
	var talk = game.get("squad_talk")
	if talk != null and talk.has_method("hand_up_line"):
		talk.hand_up_line(self, bank, about)







func _push_hand_up(delta: float) -> void :


	if hand_up_to == null and helped_by == null and _hand_up_w <= 0.0\
	and _pose.hand_up_bend == 0.0 and _pose.held <= 0.0:
		_pose.hand_up_requested = false
		return

	_pose.hand_up_requested = helped_by != null or hand_up_t >= 0.0
	var to: = hand_up_to
	var want: = 0.0
	var bend: = 0.0
	if hand_up_t >= 0.0 and is_instance_valid(to) and to._pose != null and _skel != null:
		var t: = hand_up_t
		want = smoothstep(0.12, HAND_UP.REACH_BY, t)
		var my_sh: = global_position + Vector3.UP * 1.2
		if _pose.shoulders_ready:
			my_sh = _skel.global_transform * _pose.shoulder_local[SoldierPose.LEFT]
		if _hand_up_side < 0:
			_hand_up_side = to.side_nearer(global_position)
		var sh: Vector3 = to.shoulder_points()[_hand_up_side]
		var toward: = Vector3(my_sh.x - sh.x, 0.0, my_sh.z - sh.z)
		toward = toward.normalized() if toward.length_squared() > 0.0001 else Vector3.ZERO



		var on: = sh + Vector3.UP * 0.1 + toward * 0.1
		if to._shake_pt < 0:
			on += HAND_UP.shake(t, - toward)
		bend = HAND_UP.BOW * smoothstep(0.0, HAND_UP.REACH_BY, t)
		var clip: = to._helped_clip()
		if clip != null:
			var p: = to._rise_phase
			on = on.lerp(_grip_point(sh, my_sh), smoothstep(clip.grip.x, clip.grip.y, p))
			bend = lerpf(lerpf(HAND_UP.BOW, HAND_UP.BOW_OFFER, smoothstep(0.0, clip.grip.y, p)), 
				HAND_UP.LEAN_BACK, smoothstep(clip.grip.y, clip.grip.z, p))
			want *= 1.0 - smoothstep(clip.grip.z, minf(clip.grip.z + 0.1, 1.0), p)
		elif _let_go_t >= 0.0:
			want = 0.0




		var over: = my_sh.distance_to(on) - _pose._arm_len * MODEL_SCALE * 0.96
		if over > 0.0:
			_hand_up_reach = minf(_hand_up_reach + over * 12.0 * delta, HAND_UP.BOW_MORE)
		elif over < -0.06:
			_hand_up_reach = maxf(_hand_up_reach - 0.6 * delta, 0.0)
		bend += _hand_up_reach
		_pose.hand_up_at = on
	if hand_up_t < 0.0:
		_hand_up_side = -1
		_hand_up_reach = 0.0
	_hand_up_w = _approach(_hand_up_w, want, 12.0, delta)
	_pose.hand_up = _hand_up_w
	_pose.hand_up_bend = _approach(_pose.hand_up_bend, bend * minf(1.0, _hand_up_w * 1.5), 
		8.0, delta)

	var hold: = 0.0
	var clip_m: = _helped_clip()
	if clip_m != null and is_instance_valid(helped_by) and helped_by._pose != null\
	and helped_by.hand_up_to == self and _skel != null:
		var p: = _rise_phase
		hold = smoothstep(clip_m.grip.x, clip_m.grip.y, p)\
		* (1.0 - smoothstep(clip_m.grip.z, minf(clip_m.grip.z + 0.08, 1.0), p))
		var hand: Vector3 = helped_by._pose.hand_world[SoldierPose.LEFT]
		if hand == Vector3.ZERO:
			hold = 0.0
		else:
			var mine: = near_shoulder(hand)
			var back: = mine - hand
			_pose.held_at = hand + (back.normalized() * 0.12 if back.length_squared() > 0.0001\
			else Vector3.ZERO)
			_pose.held_arm = _held_arm
	_pose.held = _approach(_pose.held, hold, 14.0, delta)




func _grip_point(theirs: Vector3, my_sh: Vector3) -> Vector3:
	var mid: = my_sh.lerp(theirs, 0.5)
	mid.y = lerpf(theirs.y, my_sh.y, 0.35) - 0.12
	return mid




func side_nearer(from: Vector3) -> int:
	var sh: = shoulder_points()
	return SoldierPose.LEFT if (sh[0] as Vector3).distance_squared_to(from)\
	<= (sh[1] as Vector3).distance_squared_to(from) else SoldierPose.RIGHT



func near_shoulder(from: Vector3) -> Vector3:
	var sh: = shoulder_points()
	var a: Vector3 = sh[0]
	var b: Vector3 = sh[1]
	return a if a.distance_squared_to(from) <= b.distance_squared_to(from) else b





static var puppet_rope_throws: = 0
static var puppet_rope_holds: = 0
static var puppet_rope_hauls: = 0
static var puppet_rope_lines: = 0
var _rope_seen: = 0


func _puppet_rope_seen() -> void :
	if (_rope_seen & 1) == 0 and rope_act == ROPE_BODY.Act.THROW:
		_rope_seen |= 1
		puppet_rope_throws += 1
	if (_rope_seen & 2) == 0 and rope_hold >= 0.99 and rope_by != null:
		_rope_seen |= 2
		puppet_rope_holds += 1
	if (_rope_seen & 4) == 0 and rope_by != null and being_dragged and rope_hold > 0.5:
		_rope_seen |= 4
		puppet_rope_hauls += 1
	if (_rope_seen & 8) == 0 and rope_line != null:
		_rope_seen |= 8
		puppet_rope_lines += 1






static var puppet_lies: = 0
static var puppet_hand_ups: = 0
static var puppet_pulled: = 0
var _hu_seen: = 0


func _puppet_hand_up_seen() -> void :
	if (_hu_seen & 1) == 0 and blast_state == Blast.ROLL and _lie_pts.size() == Ragdoll.N:
		_hu_seen |= 1
		puppet_lies += 1
	if (_hu_seen & 2) == 0 and hand_up_t >= 0.0 and hand_up_to != null:
		_hu_seen |= 2
		puppet_hand_ups += 1
	if (_hu_seen & 4) == 0 and _helped_clip() != null:
		_hu_seen |= 4
		puppet_pulled += 1





func _puppet_lie(delta: float) -> void :

	if rig_throwing():
		return
	var lying: = blast_state == Blast.ROLL or blast_state == Blast.SETTLE
	if not lying or _lie_pts.size() != Ragdoll.N or not _anim_on or _skel == null:
		if is_instance_valid(_ragdoll) and _ragdoll.active and rag_hold == RagHold.NONE:
			_stop_ragdoll()
		return
	if not ragdoll_driving():
		if not is_instance_valid(_ragdoll):
			_ragdoll = Ragdoll.new()
		var pts: = PackedVector3Array()
		pts.resize(Ragdoll.N)
		for p in Ragdoll.N:
			pts[p] = global_position + _lie_pts[p]
		if not _ragdoll.seed_at(_skel, MODEL_SCALE, pts, global_position.y, TOW_G):
			_ragdoll.release()
			return
		_ragdoll.park()
	_lie_body(delta)







func into_the_river(entry: = 0.45, how: = "") -> void :
	if dead or drown_t >= 0.0 or net_puppet or not DrownMotion.enabled:
		return
	drown_how = how
	if downed:
		_drown_splash(global_position, entry, true)
		_drowned_out()
		return
	drown_t = 0.0
	drown_len = randf_range(DrownMotion.STRUGGLE.x, DrownMotion.STRUGGLE.y)
	drown_seed = 1.0 + randf() * DrownMotion.SEED_SPAN
	_drown_yaw = atan2(global_basis.z.x, global_basis.z.z)
	_drown_seen = 0.0

	_end_duck()
	halt()
	stop_aiming()
	throwing = false
	throw_hatch = null
	_cancel_rpg()
	release_hands()
	if ladder != Ladder.NONE:
		_end_ladder()
	crawling = false
	concealed = false
	mounting_weapon = false
	mount_progress = 0.0
	mount_at = Vector3.INF
	crouch_target = 0.0
	crouch_amount = 0.0
	lean_target = 0.0
	lean_amount = 0.0
	stagger = 0.0
	stagger_t = 0.0
	_planar_velocity = Vector3.ZERO
	velocity = Vector3.ZERO


	_show_weapon(false)
	_drown_splash(global_position, entry, true)
	if game != null and game.has_method("on_drowning"):
		game.on_drowning(self)



func drowning() -> bool:
	return drown_t >= 0.0



func _river_depth() -> float:
	if not _full_game() or game.arena == null or game.arena.water == null:
		return 0.0
	return float(game.arena.water.depth_at(Vector2(global_position.x, global_position.z)))




func _end_flight_wet() -> void :
	knock_t = 0.0
	_knock_vel = Vector3.ZERO
	blast_state = Blast.NONE
	blast_high = false
	blast_spared = false
	_flight_g = FLIGHT_G
	_kill_fall_tween()
	if _fall != null:
		_fall.quaternion = Quaternion.IDENTITY
	_set_pivot(0.0)
	_rise_clip = null
	_rise_phase = 0.0
	_rise_take = 0.0
	_lie_clear()





func _tick_drown(delta: float) -> void :
	var was: = drown_t
	drown_t += delta
	var c: = drown_t + drown_seed
	var p: = global_position
	var w = game.arena.water if _full_game() and game.arena != null else null
	var bed: = - INF
	if w != null:


		var flow: Vector2 = DrownMotion.drift(w._flow_at(Vector2(p.x, p.z)), c, drown_seed)
		var to: = Vector2(p.x, p.z) + flow * delta

		if float(w.depth_at(to)) > DrownMotion.DEEP\
		and not game.on_bridge(Vector3(to.x, 0.0, to.y)):
			p.x = to.x
			p.z = to.y
		bed = float(w.ground_y(Vector2(p.x, p.z))) + 0.03
	var want: = WaterNet.WATER_Y + DrownMotion.depth(c, drown_t, drown_len)
	p.y = maxf(want, bed)
	global_position = p
	global_basis = Basis(Vector3.UP, _drown_yaw + DrownMotion.turn(c))
	velocity = Vector3.ZERO
	_planar_velocity = Vector3.ZERO

	if _fall != null:
		var lay: = clampf((bed - want) / 0.9, 0.0, 1.0) * DrownMotion.under(drown_t, drown_len)
		_fall.quaternion = Quaternion.IDENTITY.slerp(FALL_SUPINE, lay)
	_drown_fx(was, drown_t)
	if drown_t >= drown_len + DrownMotion.SINK:
		_finish_drowning()
		return
	_push_to_animation(delta)




func _drown_fx(t0: float, t1: float) -> void :
	if t1 <= t0:
		return
	var c0: = t0 + drown_seed
	var c1: = t1 + drown_seed
	if t0 < drown_len:
		var side_ax: = global_basis.x
		var fwd: = global_basis.z
		for side in 2:
			if DrownMotion.slapped(c0, c1, side):
				var at: = global_position + side_ax * (0.45 if side == 0 else -0.45)\
				+ fwd * 0.4
				_drown_splash(at, randf_range(0.16, 0.27), side == 0 or randf() < 0.4)
	if t0 < drown_len and t1 >= drown_len:
		_drown_splash(global_position, 0.42, true)




func _drown_splash(at: Vector3, s: float, heard: = false) -> void :
	if game == null:
		return
	var fx: = BridgeBreakFX.of_map(game)
	if fx != null:
		fx.splash(at, s)

	if not heard or s >= 0.5:
		return
	var au = game.get("audio")
	if au == null or not is_instance_valid(au):
		return
	var bank = au.get("_bank")
	if bank != null and bank.has("splash"):
		au.play("splash", at, randf_range(1.3, 1.75), -17.0 + 14.0 * s)



func _finish_drowning() -> void :
	drown_t = -1.0
	_drown_seen = -1.0
	if game != null and game.has_method("on_drowned"):
		game.on_drowned(self)
	_die()




func _drowned_out() -> void :
	if dead:
		return
	if game != null and game.has_method("on_drowned"):
		game.on_drowned(self)
	_die()




static var puppet_drowns: = 0
static var puppet_drowned: = 0





func _puppet_drown() -> void :
	if drown_t < 0.0:
		_drown_seen = -1.0
		return
	if _drown_seen < 0.0:
		_drown_seen = drown_t
		puppet_drowns += 1
		_show_weapon(false)
		_drown_splash(global_position, 0.45, true)
		return
	_drown_fx(_drown_seen, drown_t)
	_drown_seen = maxf(_drown_seen, drown_t)











static func _approach(current: float, target: float, rate: float, delta: float) -> float:
	var k: = 1.0 - exp( - rate * delta)
	var v: = current + (target - current) * k

	return target if absf(target - v) < 0.001 else v


func _advance_stance(delta: float) -> void :






	if drag_target != null and ( not is_instance_valid(drag_target) or drag_target.dead
			or not drag_target.downed or drag_target.rescue_holder != self):
		release_hands()
	if heal_target != null and ( not is_instance_valid(heal_target) or heal_target.dead
			or not heal_target.downed or heal_target.rescue_holder != self):
		release_hands()
	crouch_amount = _approach(crouch_amount, crouch_target, STANCE_RATE * 1.6, delta)
	lean_amount = _approach(lean_amount, lean_target, LEAN_RATE * 1.6, delta)










	if drag_target == null or not is_instance_valid(drag_target) or drag_target.dead\
	or not drag_target.transport_pose_ready():
		drag_blend = 0.0
	else:
		drag_blend = _approach(drag_blend, 1.0, 5.5, delta)
	medic_blend = _approach(medic_blend, 
		1.0 if heal_target != null and not heal_target.dead else 0.0, 4.6, delta)






	_advance_rescue_takes(delta)
	_advance_heal_take(delta)














func _advance_rescue_takes(delta: float) -> void :
	var towing: bool = drag_target != null and is_instance_valid(drag_target)\
	and not drag_target.dead and drag_target.transport_pose_ready()


	if _advance_drag_take(delta, towing):
		_grip_t = INF
		_rescue_take = _approach(_rescue_take, 0.0, RESCUE_FADE, delta)
		if _rescue_take <= 0.002:
			_rescue_clip = null
		return
	var clips: = rescue_clips()
	if not towing:
		_grip_t = INF
		_rescue_take = _approach(_rescue_take, 0.0, RESCUE_FADE, delta)
		if _rescue_take <= 0.002:
			_rescue_clip = null
		return
	if _grip_t == INF:
		_grip_t = 0.0
		_rescue_phase = 0.0
	var grip = clips.get("grip")
	var haul = clips.get("haul")
	if grip != null and _grip_t < GRIP_TIME:
		_grip_t += delta
		_rescue_clip = grip
		_rescue_phase = clampf(_grip_t / maxf(grip.play_time, 0.05), 0.0, 1.0)
	elif haul != null:
		if _rescue_clip != haul:



			_rescue_clip = haul
			_rescue_phase = 0.0





		var speed: = Vector2(velocity.x, velocity.z).length()
		var rate: = clampf(speed / DRAG_SPEED, HAUL_RATE_MIN, HAUL_RATE_MAX)
		_rescue_phase = fposmod(
			_rescue_phase + delta * rate / maxf(haul.play_time, 0.05), 1.0)
	else:
		_rescue_clip = null
	_rescue_take = _approach(_rescue_take, 1.0, RESCUE_FADE, delta)










func _advance_heal_take(delta: float) -> void :






	var treating: bool = heal_target != null and is_instance_valid(heal_target)\
	and not heal_target.dead
	if not treating:
		_heal_take = _approach(_heal_take, 0.0, RESCUE_FADE, delta)
		if _heal_take <= 0.002:
			_heal_clip = null
			_heal_take_t = 0.0
		return
	var clips: = rescue_clips()
	var checking: bool = heal_progress >= SoldierPose.CPR_UNTIL
	var want = clips.get("check") if checking else clips.get("pump")
	if want == null:
		_heal_take = _approach(_heal_take, 0.0, RESCUE_FADE, delta)
		_heal_clip = null
		return
	if want != _heal_clip:
		_heal_clip = want
		_heal_take_t = 0.0
	if checking:



		_heal_take_t = clampf(_heal_take_t + delta / maxf(want.play_time, 0.05), 0.0, 1.0)
	elif heal_progress >= SoldierPose.DRESS_UNTIL:
		_heal_take_t = _cpr_t
	else:
		_heal_take_t = fposmod(_heal_take_t
			+ delta * HEAL_DRESS_RATE / maxf(want.play_time, 0.05), 1.0)
	_heal_take = _approach(_heal_take, 1.0, RESCUE_FADE, delta)






func grip_hands() -> float:
	if drag_body != null and drag_body.on():
		return drag_body.reach()
	if _grip_t == INF or _rescue_clip == null:
		return 1.0
	if _grip_t >= GRIP_TIME:
		return 1.0
	return smoothstep(GRIP_HANDS_FROM, 1.0, _rescue_phase)




func rescue_grip_busy() -> bool:
	if drag_body != null and drag_body.on():
		return drag_body.standing()
	return _grip_t != INF and _grip_t < GRIP_TIME and _rescue_take > 0.002










const DRAG_JOG_FROM: = 3.4
const DRAG_ASK_FRAMES: = 120
var _drag_asked: = -100000
var _drag_stray_t: = 0.0



func drag_take_on() -> bool:
	return drag_takes and not net_puppet and _tree != null and _pose != null and DRAG_TAKE.ready()


func _drag_body_made() -> DRAG_BODY:
	if drag_body == null:
		drag_body = DRAG_BODY.new()
		drag_body.setup(self)
	return drag_body



func drag_planned(c: Soldier) -> bool:
	return drag_body != null and drag_body.planned and drag_body.whom == c\
	and (drag_body.on() or not drag_body.stale(c))




func drag_plan(c: Soldier, dest: Vector3) -> bool:
	if not drag_take_on() or c == null:
		return false
	var db: = _drag_body_made()
	if db.on():
		return db.planned and db.whom == c
	return db.plan(c, dest, global_position)



func drag_goal(c: Soldier) -> Vector3:
	if drag_body == null or not drag_body.planned or drag_body.whom != c:
		return Vector3.INF
	_drag_asked = Engine.get_physics_frames()
	return drag_body.goal(global_position)



func drag_unplan() -> void :
	if drag_body != null and not drag_body.on():
		drag_body.planned = false
		drag_body.whom = null


func drag_running_in() -> bool:
	return drag_body != null and drag_body.running_in()





func drag_way_in() -> bool:
	return drag_body != null and drag_body.planned and (drag_body.way_in or drag_body.may_begin())




func tow_lift() -> float:
	if drag_body != null and drag_body.act != DRAG_BODY.Act.NONE:
		var h: float = drag_body.strap_lift()
		if h >= 0.0:
			return h
	return TOW_LIFT




func _drag_pace_cap() -> float:
	var db: = drag_body
	if db.act != DRAG_BODY.Act.NONE:
		return db.pace()
	if db.planned and Engine.get_physics_frames() - _drag_asked <= DRAG_ASK_FRAMES\
	and _flat_distance(global_position, db.hold_at) < DRAG_JOG_FROM:
		return GaitAnim.JOG_SPEED
	return INF




func _advance_drag_approach(delta: float) -> bool:
	var db: = drag_body
	if db.running_in():
		return _advance_drag_run_in(delta)
	if db.on() or not db.planned or not is_instance_valid(db.whom)\
	or Engine.get_physics_frames() - _drag_asked > DRAG_ASK_FRAMES:
		return false
	var c: Soldier = db.whom

	if not c.rescue_ready() or (is_instance_valid(c.rescue_holder) and c.rescue_holder != self):
		db.say("no run-in yet: the man is not ready to be taken hold of")
		return false
	var p: float = db.entry_for(global_position, _planar_velocity)
	if p < 0.0:
		db.waited(delta)
		if DRAG_BODY.log_on:
			db.say("no run-in yet: %.1f m from his place, going %.1f m/s" % [
				snappedf(_flat_distance(global_position, db.hold_at), 0.5), 
				snappedf(Vector2(_planar_velocity.x, _planar_velocity.z).length(), 0.5)])
		return false

	if not _wall_lane(global_position, db.hold_at, 0.0):
		db.say("no run-in: something stands between him and his place")
		return false
	db.begin_run_in(p, global_position, rotation.y, Vector3(_planar_velocity.x, 0.0, _planar_velocity.z))


	rotation.y = DRAG_BODY.yaw_of(db.ahead)
	desired_facing = db.ahead
	_yaw_rate = 0.0
	_drag_stray_t = 0.0


	var to: = PackedVector3Array()
	to.append(db.hold_at)
	path = to
	path_index = 0
	stop_aiming()
	blind_fire = false
	bracing = false
	brace_at = Vector3.INF
	mounting_weapon = false
	lean_target = 0.0
	crouch_target = 0.0
	style_blend = 0.0
	return _advance_drag_run_in(delta)




func _advance_drag_run_in(delta: float) -> bool:
	var db: = drag_body
	var going: bool = db.tick_run_in(delta)
	var want: Vector3 = db.capsule_at(db.in_phase())
	var to: = want - global_position
	to.y = 0.0
	var v: = to / maxf(delta, 0.0001)
	if v.length() > DRAG_BODY.RUN_IN_MAX:
		v = v.normalized() * DRAG_BODY.RUN_IN_MAX
	_planar_velocity = v
	velocity.x = v.x
	velocity.z = v.z
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()
	rotation.y = DRAG_BODY.yaw_of(db.ahead)
	desired_facing = db.ahead
	_yaw_rate = 0.0
	if not going:

		path.clear()
		path_index = 0
		_planar_velocity = Vector3.ZERO
		velocity.x = 0.0
		velocity.z = 0.0
		_foot_acc = 0.0
		return true


	if _flat_distance(want, global_position) > DRAG_BODY.STRAY:
		_drag_stray_t += delta
		if _drag_stray_t > DRAG_BODY.STRAY_T:
			db.let_go()
			return false
	else:
		_drag_stray_t = 0.0
	return true




func _advance_drag_take(delta: float, towing: bool) -> bool:
	if drag_body == null:
		if not towing or not drag_take_on():
			return false
		_drag_body_made()
	var db: = drag_body
	if towing and db.act == DRAG_BODY.Act.NONE and drag_take_on() and drag_tick_free():


		db.begin_cold(drag_target, rotation.y)
	if not db.on():
		return false
	if db.running_in():


		db.watch_run_in(delta)
	else:
		db.tick(delta, towing)
	return true





func drag_tick_free() -> bool:
	return drag_tick_owner() == ""


func drag_tick_owner() -> String:
	if in_melee:
		return "melee"
	if blast_state != Blast.NONE:
		return "a blast's knock"
	if ghost_at.x < INF:
		return "a ghost's move"
	if gun_act != 0:
		return "a gun"
	if mount_hold_on and cls.has_bipod and mount_progress > MOUNT_FREE_AT:
		return "his bipod"
	if cover_entry != CoverEntry.NONE:
		return "a cover entry"
	if trench_traverse != TrenchTraverse.NONE:
		return "a trench's climb"
	if _pull_to.x != INF:
		return "a pull over a trench's lip"
	if ladder != Ladder.NONE:
		return "a ladder"
	if typeof(stairs) != TYPE_NIL:
		return "stairs"
	if prone != null and prone.active():
		return "the prone body"
	return ""







const HOLD_HERE_REACH: = 1.5
func drag_hold_here(c: Soldier) -> bool:
	if drag_body == null or c == null or not DRAG_BODY.stall_watch:
		return false
	var waiting: bool = drag_body.act == DRAG_BODY.Act.GRAB and drag_body.arrived and drag_body.whom == c
	if not waiting and drag_body.refused_for != c.get_instance_id():
		return false
	var a: Vector3 = DRAG_BODY.shoulders_of(c)
	if absf(a.y - global_position.y) > 1.0:
		return false
	return Vector2(a.x - global_position.x, a.z - global_position.z).length() <= HOLD_HERE_REACH





func drag_mate_on() -> bool:
	return drag_take_on() and DRAG_TAKE.mate_ready()


func drag_mate_walk(side: = 0, other: Soldier = null) -> void :
	if drag_mate_on():
		_drag_body_made().mate_walk(side, other)


func drag_mate_out() -> void :

	if drag_body != null:
		drag_body.mate_out()







static var drag_lap_on: = not UserArgs.args.has("--nodraglap")
var _drag_lap: = false
func _drag_lap_tick() -> void :
	if _drag_lap:
		if dead or not downed:
			_drag_lap = false
	elif drag_lap_on and downed and not dead and being_dragged and _drag_strap_tow():
		_drag_lap = true
		if rifle_down and not net_puppet:
			_clear_rifle_down()
	if _pose != null:
		_pose.drag_lap = _drag_lap











const TOW_LAY_DOWN: = 0.55
const TOW_LAY_SH: = 0.13
static var drag_lay_down_on: = not UserArgs.args.has("--nodraglaydown")

var _lay_t: = -1.0
var _lay_sh: = PackedVector3Array()
var _lay_grip: = [Vector3.INF, Vector3.INF]




func _lay_step(delta: float) -> bool:
	if not is_instance_valid(_ragdoll):
		_lay_t = -1.0
		return false
	if _lay_t < 0.0:
		_lay_t = 0.0
		_lay_sh = PackedVector3Array([_ragdoll.at(Ragdoll.SH_L), _ragdoll.at(Ragdoll.SH_R)])
		_lay_grip = [_pose.tow_grip[0], _pose.tow_grip[1]] if _pose != null else [Vector3.INF, Vector3.INF]
	_lay_t += delta
	if _lay_t >= TOW_LAY_DOWN:


		_lay_t = -1.0
		_ragdoll.clear_pins()
		_ragdoll.park()
		rag_hold = RagHold.PARK
		_rag_park_at = global_position
		_rag_last_at = Vector3.INF
		return true
	var k: = _smooth01(_lay_t / TOW_LAY_DOWN)
	var pts: = PackedVector3Array()
	for i in 2:
		var p: Vector3 = _lay_sh[i]
		pts.append(Vector3(p.x, lerpf(p.y, minf(p.y, global_position.y + TOW_LAY_SH), k), p.z))
	_ragdoll.write_mask = PackedByteArray(Ragdoll.LOWER_BODY) if tow_upper_on else PackedByteArray()
	_ragdoll.set_pins(PackedInt32Array([Ragdoll.SH_L, Ragdoll.SH_R]), pts)
	_ragdoll.pit = _tow_pit()
	_ragdoll.step(delta, _rag_pelvis_at(), global_position.y)
	return true



func _drag_strap_tow() -> bool:
	return is_instance_valid(rescue_holder) and rescue_holder.drag_body != null and rescue_holder.drag_body.has_him()


func _advance_reactions(delta: float) -> void :
	_flinch_lock = maxf(0.0, _flinch_lock - delta)
	if _flinch_peak > 0.0:
		_flinch_t += delta
		var f: = 0.0
		if _flinch_t < FLINCH_ATTACK:
			f = _flinch_t / FLINCH_ATTACK
		elif _flinch_t < FLINCH_ATTACK + FLINCH_HOLD:
			f = 1.0
		else:
			var k: = (_flinch_t - FLINCH_ATTACK - FLINCH_HOLD) / FLINCH_RELEASE
			f = 1.0 - clampf(k, 0.0, 1.0)

			f = f * f * (3.0 - 2.0 * f)
			if k >= 1.0:
				_flinch_peak = 0.0
		flinch_amount = _flinch_peak * f
	else:
		flinch_amount = maxf(0.0, flinch_amount - delta * 3.0)

	if sign_kind != SoldierPose.Sign.NONE:
		_sign_t += delta
		if SIGN_TAKE.on:
			SIGN_TAKE.tick(self)
		if _sign_t >= _sign_len:
			sign_kind = SoldierPose.Sign.NONE
	if sign_busy > 0.0:
		sign_busy -= delta
	_sign_blend = _approach(_sign_blend, 
		1.0 if sign_kind != SoldierPose.Sign.NONE else 0.0, 9.0, delta)







func _take_hit(amount: float, from: Node) -> void :
	var power: = HitReact.power_of(amount, MAX_HP)
	var push: = Vector3.ZERO
	if is_instance_valid(from) and from is Node3D:
		push = global_position - (from as Node3D).global_position
	push.y = 0.0
	if push.length_squared() < 0.01:
		var a: = randf() * TAU
		push = Vector3(cos(a), 0.0, sin(a))
	push = push.normalized()
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 1e-06 else Vector3.FORWARD
	var left: = Vector3(fwd.z, 0.0, - fwd.x)

	var p: = Vector3(push.dot(left), 0.0, push.dot(fwd))

	var side: = - signf(p.x) if absf(p.x) > 0.35 else (1.0 if randf() < 0.5 else -1.0)

	var twist: = - side * p.z
	_hit_jv += Vector3(p.x, twist, p.z) * power * HitReact.KICK_JOLT
	_hit_bv += Vector3(p.x, 1.0, p.z) * power * HitReact.KICK_BUCKLE
	var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
	var run: = HitReact.run_share(speed)





	_hit_run = maxf(_hit_run, run) if _stumble_ok() else 0.0




func _stumble_ok() -> bool:
	return is_on_floor() and blast_state == Blast.NONE and carrier == null\
	and not in_melee and vault_state == Vault.NONE and not cover_entry_active()\
	and not traversing_trench() and not traversing_ladder() and not downed



func _advance_hit(delta: float) -> void :
	if _hurt_gait_due and _hurt_gait_swap_ok():
		_hurt_gait_due = false
		set_hurt_gait()
	if _hit_j == Vector3.ZERO and _hit_jv == Vector3.ZERO\
	and _hit_b == Vector3.ZERO and _hit_bv == Vector3.ZERO\
	and _hit_jd == Vector3.ZERO and _hit_bd == Vector3.ZERO:
		return
	var rest: = true
	var lag: = 1.0 - exp( - delta / HitReact.TAU_DRAW)
	for i in 3:
		var j: = HitReact.step(_hit_j[i], _hit_jv[i], HitReact.TAU_JOLT, delta)
		var b: = HitReact.step(_hit_b[i], _hit_bv[i], HitReact.TAU_BUCKLE, delta)
		_hit_j[i] = j.x
		_hit_jv[i] = j.y
		_hit_b[i] = b.x
		_hit_bv[i] = b.y
		_hit_jd[i] = lerpf(_hit_jd[i], j.x, lag)
		_hit_bd[i] = lerpf(_hit_bd[i], b.x, lag)
		if absf(j.x) > HitReact.REST_X or absf(j.y) > HitReact.REST_V\
		or absf(b.x) > HitReact.REST_X or absf(b.y) > HitReact.REST_V\
		or absf(_hit_jd[i]) > HitReact.REST_X or absf(_hit_bd[i]) > HitReact.REST_X:
			rest = false
	if rest:
		_hit_j = Vector3.ZERO
		_hit_jv = Vector3.ZERO
		_hit_b = Vector3.ZERO
		_hit_bv = Vector3.ZERO
		_hit_jd = Vector3.ZERO
		_hit_bd = Vector3.ZERO
		_hit_run = 0.0




func _hurt_gait_swap_ok() -> bool:
	var sp: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
	return sp <= DAZED_CLEAR_SPEED or sp >= RUN_SPEED * 0.97



func stumble_debug() -> String:
	return "j(%+.2f %+.2f %+.2f) b(%+.2f %+.2f %+.2f) run %.2f" % [_hit_jd.x, _hit_jd.y, 
		_hit_jd.z, _hit_bd.x, _hit_bd.y, _hit_bd.z, _hit_run]






func flinch_at(power: float, from: Vector3) -> void :
	if dead or power <= 0.02 or _flinch_lock > 0.0:
		return


	if power < flinch_amount:
		return
	_flinch_lock = FLINCH_REFRACTORY
	_flinch_peak = clampf(power, 0.0, 1.0)





	_flinch_t = FLINCH_ATTACK * clampf(flinch_amount / _flinch_peak, 0.0, 1.0)\
	if BodyTempo.joins_on else 0.0
	var d: = global_position - from
	d.y = 0.0
	flinch_from = d.normalized() if d.length_squared() > 0.01 else Vector3.ZERO










func duck_at(power: float, from: Vector3, arm: = -1.0) -> bool:


	if prone != null and prone.active():
		return false
	if not duck_take_on or net_puppet or power < DUCK_MIN:
		return false
	var c: = duck_clip()
	if c == null:
		return false


	if dead or downed or blast_state != Blast.NONE or carrier != null or in_melee\
	or surrendered or cuffed or vaulting() or diving() or cover_entry_active()\
	or traversing_trench() or traversing_ladder() or seated\
	or throwing or firing_rpg or gun_act != 0:
		return false
	power = clampf(power, 0.0, 1.0)
	var steady: float = brain.discipline if brain != null else 0.6
	var green: = 1.0 - steady
	if _duck_t >= 0.0:
		_duck_hold = maxf(_duck_hold, _duck_t - c.spent_after(_duck_delay, _duck_rate)
			+ lerpf(DUCK_HOLD.x, DUCK_HOLD.y, power) * lerpf(0.8, 1.25, green))
		return true
	_duck_seq += 1
	var h: = _duck_draws()


	var to: = from - global_position
	to.y = 0.0
	var left: = - to.normalized().dot(body_right()) if to.length_squared() > 0.01 else 0.0
	if absf(left) > 0.25:
		_duck_side = DuckAnim.AUTHORED if left > 0.0 else DuckAnim.MIRROR
	else:
		_duck_side = DuckAnim.AUTHORED if h.x < 0.5 else DuckAnim.MIRROR
	if arm < 0.0:



		var busy_hands: = aiming or blind_fire or bracing or reloading\
		or mounting_weapon or weapon_mounted() or drag_target != null\
		or heal_target != null or digging or mortar_loading or salvaging\
		or glassing or carried_crate != null or crate_drill or aiding
		var chance: = clampf(0.3 + 0.55 * green + 0.3 * (power - 0.5), 0.0, 0.95)
		arm = 1.0 if not busy_hands and power >= DUCK_ARM_AT and h.y < chance else 0.0
	_duck_arm = clampf(arm, 0.0, 1.0)
	_duck_power = power


	_duck_delay = lerpf(0.02, 0.11, h.z) * lerpf(1.2, 0.5, power)
	_duck_rate = lerpf(0.94, 1.14, h.w) * lerpf(0.92, 1.1, power)
	_duck_hold = lerpf(DUCK_HOLD.x, DUCK_HOLD.y, power) * lerpf(0.8, 1.25, green)
	_duck_rise = lerpf(DUCK_RISE.x, DUCK_RISE.y, power)
	_duck_t = 0.0
	_duck_env = 1.0
	return true



func ducking() -> bool:
	return _duck_t >= 0.0





func duck_holds_fire() -> bool:
	if _duck_t < 0.0:
		return false
	var e: = _duck_env
	return _duck_power * e * e * e * (e * (e * 6.0 - 15.0) + 10.0) >= DUCK_FIRE_AT


static var _duck_clip_cache: DuckAnim.Clip = null
static var _duck_clip_built: = false




static func duck_clip() -> DuckAnim.Clip:
	if not _duck_clip_built:
		_duck_clip_built = true
		_duck_clip_cache = DuckAnim.build()
	return _duck_clip_cache





func _duck_draws() -> Vector4:
	var k: = hash(get_instance_id() * 1000003 + _duck_seq * 7919)
	var out: = Vector4.ZERO
	for i in 4:
		k = hash(k + i * 104729)
		out[i] = float(k & 65535) / 65536.0
	return out





func _advance_duck(delta: float) -> void :
	if _duck_t < 0.0:
		return
	var c: = duck_clip()
	if c == null:
		_end_duck()
		return
	_duck_t += delta
	if _duck_t < c.spent_after(_duck_delay, _duck_rate) + _duck_hold:
		_duck_env = move_toward(_duck_env, 1.0, delta / DUCK_REDUCK)
	else:
		_duck_env = move_toward(_duck_env, 0.0, delta / maxf(_duck_rise, 0.05))
		if _duck_env <= 0.0:
			_end_duck()


func _end_duck() -> void :
	_duck_t = -1.0
	_duck_env = 0.0







func _push_duck() -> void :
	var c: DuckAnim.Clip = duck_clip() if _duck_t >= 0.0 else null
	if c == null:
		if _pose.duck > 0.0 or _pose.duck_arm > 0.0:
			_pose.duck = 0.0
			_pose.duck_arm = 0.0
		return
	var e: = _duck_env
	e = e * e * e * (e * (e * 6.0 - 15.0) + 10.0)
	var x: = c.coord(c.time_at(_duck_t, _duck_delay, _duck_rate))
	_pose.duck_clip = c
	_pose.duck_x = x
	_pose.duck_side = _duck_side
	_pose.duck = _duck_power * e
	_pose.duck_arm = _duck_arm * e * c.lift_at(_duck_side, x)


	var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
	_pose.duck_still = 1.0 - smoothstep(0.35, 1.8, speed)





func signal_to(kind: int, at: = Vector3.ZERO, directed: = false) -> void :
	if dead or downed or kind == SoldierPose.Sign.NONE:
		return







	if throwing or firing_rpg or drag_target != null or heal_target != null\
	or mortar_loading or mortar_kneel or mortar_sight or glassing or jammed()\
	or gun_act != 0 or (SIGN_TAKE.carry_cut and carry2 != null):
		return



	if SIGN_TAKE.on and kind < SIGN_TAKE.FIRST:
		sign_busy = float(SIGN_TIME.get(kind, 1.3))
	if SIGN_TAKE.on and kind != SoldierPose.Sign.HIGH_FIVE:
		if SIGN_TAKE.busy(self):
			return
		SIGN_TAKE.warm()
		kind = SIGN_TAKE.deal(self, kind)
		var take: = SIGN_TAKE.row(kind)
		if take != null and take.two and not SIGN_TAKE.calm(self):
			return
	if not SIGN_TAKE.has(kind) and kind >= SIGN_TAKE.FIRST:
		return
	sign_extra = false
	sign_cut = false
	sign_kind = kind
	sign_at = at
	sign_directed = directed and at != Vector3.ZERO
	_sign_t = 0.0
	_sign_len = SIGN_TAKE.length(kind) if SIGN_TAKE.has(kind) else float(SIGN_TIME.get(kind, 1.3))


func signalling() -> bool:

	return sign_busy > 0.0 if SIGN_TAKE.on else sign_kind != SoldierPose.Sign.NONE








func high_five(other: Soldier) -> bool:
	if other == null or not is_instance_valid(other) or other == self:
		return false
	for s: Soldier in [self, other]:
		if s.dead or s.downed or s.throwing or s.firing_rpg or s.reloading\
		or s.drag_target != null or s.heal_target != null or s.signalling()\
		or s.carrier != null or s.in_melee:
			return false
	var a: = global_position
	var b: = other.global_position
	var ab: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	if ab.length() > HIGH_FIVE_REACH or ab.length() < 0.35:
		return false
	ab = ab.normalized()
	var left: = Vector3(ab.z, 0.0, - ab.x)
	var meet: = (a + b) * 0.5 + left * HIGH_FIVE_SIDE
	meet.y = maxf(a.y, b.y) + HIGH_FIVE_UP
	face(ab)
	other.face( - ab)


	stop_aiming()
	other.stop_aiming()
	signal_to(SoldierPose.Sign.HIGH_FIVE, meet, true)
	other.signal_to(SoldierPose.Sign.HIGH_FIVE, meet, true)
	return sign_kind == SoldierPose.Sign.HIGH_FIVE





func start_crawl(to: Vector3) -> bool:
	if not downed or dead or being_dragged or being_healed or evac_job != null:
		return false

	if scoot_body != null and scoot_body.has_him():
		return false



	if downed_t < crawl_wait:
		return false
	if crawl_effort() <= 0.0:
		return false
	crawling = true
	crawl_to = to
	_crawl_strokes = 0
	_crawl_resting = 0.0

	_crawl_rest_every = 3 + absi(hash(name)) % 4
	crawl_bad_leg = _crawl_leg()



	if crawl_takes and _take_ok():
		_take_pending = 1
		if _anim_on and _pose != null:
			_pose.request_snapshot()
		return true



	set_prone_pose()
	return true




func _crawl_leg() -> int:
	var l: = WOUND_STAY.leg_of(self)
	return l if l >= 0 else crawl_leg_of(name)





static func crawl_leg_of(who: String) -> int:
	return absi(hash(who + "#leg")) % 3 - 1


func stop_crawl() -> void :
	_prone_pending = false
	_take_pending = 0
	if not crawling:
		return
	crawling = false
	if crawl_take:
		_leave_take()


	if downed and not dead and not being_dragged:
		set_drag_pose()






func crawl_effort() -> float:
	if bleed_limit() <= 0.01:
		return 0.0
	var left: = 1.0 - clampf(downed_t / bleed_limit(), 0.0, 1.0)
	return clampf((left - CRAWL_RESERVE) / (1.0 - CRAWL_RESERVE), 0.0, 1.0)




func _advance_crawl(delta: float) -> bool:
	var to: = crawl_to - global_position
	to.y = 0.0
	var d: = to.length()
	var eff: = crawl_effort()



	var head: = global_transform.basis.z
	head.y = 0.0
	head = head.normalized() if head.length_squared() > 1e-06 else Vector3.BACK
	var chest: = global_position + head * CRAWL_CHEST_ALONG
	var dc: = Vector2(crawl_to.x - chest.x, crawl_to.z - chest.z).length()
	if dc < CRAWL_ARRIVE or d < CRAWL_ARRIVE or eff <= 0.0 or _crawl_blocked(chest, head):
		stop_crawl()
		return false
	if chest.distance_squared_to(crawl_to) < to.length_squared():

		to = crawl_to - chest
		to.y = 0.0
		d = maxf(to.length(), 0.001)

	var dir: = to / d




	var cur: = global_transform.basis.z
	cur.y = 0.0
	if cur.length_squared() > 0.001:
		cur = cur.normalized()
		var ang: = cur.signed_angle_to(dir, Vector3.UP)
		var eased: = ang * (1.0 - exp( - CRAWL_TURN_EASE * delta))
		var turn: = clampf(eased, - CRAWL_TURN_RATE * delta, 
			CRAWL_TURN_RATE * delta)
		crawl_turn = ang



















		var gate: = _crawl_pull_gate() * CRAWL_TURN_OUTSIDE
		var pulling_right: = fposmod(_crawl_phase, 1.0) >= 0.5
		var toward_left: = _pose != null and _pose.crawl_left_w.dot(dir) > 0.0
		if pulling_right != toward_left:
			gate = 0.0
		turn = clampf(eased, - CRAWL_TURN_RATE * gate * delta, 
			CRAWL_TURN_RATE * gate * delta)
		if _crawl_resting <= 0.0 and _crawl_roll_t < 0.0:







			var pivot: = global_position + cur * CRAWL_PIVOT_ALONG
			var off: = global_position - pivot
			rotate_y(turn)
			_crawl_swing = (pivot + off.rotated(Vector3.UP, turn) - global_position) / maxf(delta, 0.0001)
		cur = global_transform.basis.z
		cur.y = 0.0
		cur = cur.normalized()
	else:
		cur = dir

	var remaining: = absf(cur.signed_angle_to(dir, Vector3.UP))
	var travel: = clampf(1.0 - remaining / CRAWL_MOVE_ARC, 0.0, 1.0)
	travel = travel * travel * (3.0 - 2.0 * travel)



	var speed: = 0.0
	if _crawl_resting > 0.0:
		_crawl_resting -= delta
	elif _crawl_roll_t >= 0.0:

		pass
	else:


		var rate: = lerpf(CRAWL_RATE.x, CRAWL_RATE.y, eff) * lerpf(0.45, 1.0, travel)
		var was: = _crawl_phase
		_crawl_phase = wrapf(_crawl_phase + delta * rate * 0.5, 0.0, 1.0)


		if (was < 0.5 and _crawl_phase >= 0.5) or _crawl_phase < was:
			_crawl_strokes += 1
			if _crawl_strokes >= _crawl_rest_every:
				_crawl_strokes = 0
				_crawl_resting = lerpf(CRAWL_REST_LEN.x, CRAWL_REST_LEN.y, 1.0 - eff)\
				* (0.8 + 0.4 * float(absi(hash(name)) % 7) / 6.0)
				_crawl_phase = 0.5 if was < 0.5 else 0.0
		if _crawl_resting <= 0.0:


			var s: = fmod(_crawl_phase * 2.0, 1.0)
			var pull: = 0.0
			if s > CRAWL_PULL_FROM:
				pull = sin(PI * (s - CRAWL_PULL_FROM) / (1.0 - CRAWL_PULL_FROM))\
				* (PI * 0.5) / (1.0 - CRAWL_PULL_FROM)
			var surge: = CRAWL_GLIDE + (1.0 - CRAWL_GLIDE) * pull
			var stroke: = CRAWL_STROKE * lerpf(CRAWL_STROKE_LOW, 1.0, eff)



			var lame: = crawl_bad_leg >= 0 and (_crawl_phase < 0.5) == (crawl_bad_leg == 1)
			if lame:
				stroke *= CRAWL_LAME
			speed = stroke * rate * surge * travel
	velocity.x = cur.x * speed + _crawl_swing.x
	velocity.z = cur.z * speed + _crawl_swing.z
	_crawl_swing = Vector3.ZERO
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()
	return true



var _crawl_swing: = Vector3.ZERO



var crawl_turn: = 0.0




const CRAWL_TURN_OUTSIDE: = 1.2





func _crawl_pull_gate() -> float:
	var s: = fmod(_crawl_phase * 2.0, 1.0)
	if s <= CRAWL_PULL_FROM:
		return 0.0
	return sin(PI * (s - CRAWL_PULL_FROM) / (1.0 - CRAWL_PULL_FROM))\
	* (PI * 0.5) / (1.0 - CRAWL_PULL_FROM)

const CRAWL_PIVOT_ALONG: = 1.0





var _crawl_probe_t: = 0.0
var _crawl_probe_hit: = false

func _crawl_blocked(chest: Vector3, head: Vector3) -> bool:
	_crawl_probe_t -= get_physics_process_delta_time()
	if _crawl_probe_t > 0.0:
		return _crawl_probe_hit
	_crawl_probe_t = 0.2
	var world: = get_world_3d()
	if world == null:
		return false
	var from: = chest + Vector3.UP * 0.25
	var q: = PhysicsRayQueryParameters3D.create(from, from + head * CRAWL_WALL_AHEAD, LAYER_WORLD)
	q.collide_with_areas = false
	q.exclude = [get_rid()]
	_crawl_probe_hit = not world.direct_space_state.intersect_ray(q).is_empty()
	return _crawl_probe_hit





func worth_stripping(b: Soldier) -> bool:
	if b == null or not is_instance_valid(b) or not b.dead:
		return false
	if b.salvage_cls != null:
		return true
	if b.salvage_mags <= 0 and b.salvage_nades <= 0:
		return false


	return spare_mags < cls.mags or grenades < cls.grenades or kit_nades < cls.kit_extra()




func start_salvage(b: Soldier) -> bool:
	if dead or downed or salvaging or throwing or firing_rpg or cover_entry_active():
		return false
	if not worth_stripping(b):
		return false
	if global_position.distance_to(b.global_position) > SALVAGE_REACH:
		return false
	salvaging = true
	salvage_from = b
	_salvage_t = 0.0
	halt()
	stop_aiming()
	return true






func _advance_salvage(delta: float) -> void :
	if not salvaging:
		return
	var b: = salvage_from
	if b == null or not is_instance_valid(b):
		salvaging = false
		return
	var was: = _salvage_t
	_salvage_t += delta
	var k: = _salvage_t / SALVAGE_TIME
	crouch_target = clampf(sin(clampf(k, 0.0, 1.0) * PI) * 1.25, 0.0, 0.95)
	face(_flat_to(b.global_position))


	if was < SALVAGE_TIME * SALVAGE_GRASP and _salvage_t >= SALVAGE_TIME * SALVAGE_GRASP:
		_take_from(b)

	if _salvage_t >= SALVAGE_TIME:
		salvaging = false
		salvage_from = null
		crouch_target = 0.0









func start_dig(at: Vector3) -> bool:
	if dead or downed or throwing or firing_rpg or salvaging or cover_entry_active():
		return false
	dig_at = at
	if digging:
		return true
	digging = true



	dig_phase = randf()
	_dig_rate = 1.0 + randf_range( - DIG_SPREAD, DIG_SPREAD)
	halt()
	stop_aiming()
	_show_spade()
	return true






func stop_dig() -> void :
	digging = false




func _advance_dig(delta: float) -> void :
	if not digging:
		return
	var was: = dig_phase
	dig_phase = fposmod(dig_phase + delta * _dig_rate / DIG_CYCLE, 1.0)



	crouch_target = 0.34
	face(_flat_to(dig_at))



	var crossed: = (was < DIG_THROW_AT and dig_phase >= DIG_THROW_AT)\
	or (was > dig_phase and DIG_THROW_AT <= dig_phase)
	if crossed and game != null:

		if crew_ticked and TickCrew.phase:
			TickCrew.note(_throw_spoil)
		else:
			_throw_spoil()






func _throw_spoil() -> void :
	if game == null or not game.has_method("dig_puff"):
		return
	game.dig_puff(dig_at + Vector3.UP * 0.05, _flat_to(dig_at))





func _show_spade() -> void :
	if _dig_spade == null or not is_instance_valid(_dig_spade):
		_make_spade()
	if _dig_spade != null:
		_dig_spade.visible = true
		if _pose != null:
			_pose.spade_node = _dig_spade


func _make_spade() -> void :
	var root: = Node3D.new()
	root.name = "Spade"










	var u: = 1.0 / MODEL_SCALE



	var haft: = MeshInstance3D.new()
	haft.mesh = _shared_cyl(0.017 * u, 0.02 * u, SPADE_HAFT * u)
	haft.material_override = _shared_mat("spade_haft", Color(0.42, 0.32, 0.2), 
		0.0, 0.75)
	haft.position = Vector3(0, SPADE_HAFT * 0.5 * u, 0)




	var blade: = MeshInstance3D.new()
	blade.mesh = _shared_box(Vector3(0.2, 0.24, 0.028) * u)
	blade.material_override = _shared_mat("spade_blade", Color(0.3, 0.31, 0.32), 
		0.55, 0.42)
	blade.position = Vector3(0, -0.11, 0.01) * u

	var edge: = MeshInstance3D.new()
	edge.mesh = _shared_box(Vector3(0.19, 0.05, 0.02) * u)
	edge.material_override = _shared_mat("spade_edge", Color(0.46, 0.47, 0.48), 
		0.7, 0.3)
	edge.position = Vector3(0, - SPADE_BLADE + 0.025, 0.01) * u

	for n in [haft, blade, edge]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(n)



	_skel.add_child(root)
	_dig_spade = root










func sit_down() -> void :
	if dead or downed:
		return
	seated = true
	halt()
	stop_aiming()
	stop_dig()
	crouch_target = 0.0
	lean_target = 0.0
	_show_controller()


func stand_up() -> void :
	seated = false





func _show_controller() -> void :
	if _controller == null or not is_instance_valid(_controller):
		_make_controller()
	if _controller != null:
		_controller.visible = true
		if _pose != null:
			_pose.controller_node = _controller


func _make_controller() -> void :
	var root: = Node3D.new()
	root.name = "Controller"




	var u: = 1.0 / MODEL_SCALE

	var case: = MeshInstance3D.new()
	case.mesh = _shared_box(Vector3(PAD_W, PAD_H, 0.055) * u)
	case.material_override = _shared_mat("pad_case", Color(0.13, 0.14, 0.16), 
		0.1, 0.6)
	root.add_child(case)




	var screen: = MeshInstance3D.new()
	screen.mesh = _shared_box(Vector3(PAD_W * 0.62, PAD_H * 0.86, 0.012) * u)
	screen.material_override = _shared_mat("pad_screen", Color(0.34, 0.44, 0.52), 
		0.0, 0.35)
	screen.position = Vector3(0.0, PAD_H * 0.88, -0.012) * u
	root.add_child(screen)

	for s in [-1.0, 1.0]:
		var stick: = MeshInstance3D.new()
		stick.mesh = _shared_cyl(0.01 * u, 0.008 * u, 0.045 * u)
		stick.material_override = _shared_mat("pad_stick", Color(0.36, 0.37, 0.39), 
			0.4, 0.5)
		stick.position = Vector3(PAD_W * 0.26 * s, PAD_H * 0.5, 0.012) * u
		root.add_child(stick)


	for s in [-1.0, 1.0]:
		var ant: = MeshInstance3D.new()
		ant.mesh = _shared_cyl(0.006 * u, 0.006 * u, 0.13 * u)
		ant.material_override = _shared_mat("pad_ant", Color(0.2, 0.21, 0.22), 
			0.3, 0.6)
		ant.position = Vector3(PAD_W * 0.44 * s, PAD_H * 0.9, 0.0) * u
		ant.rotation_degrees = Vector3(-22.0, 0.0, 18.0 * s)
		root.add_child(ant)

	for n in root.get_children():
		(n as GeometryInstance3D).cast_shadow = \
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


	_skel.add_child(root)
	_controller = root






















const MORTAR_CYCLE: = 2.55





const MORTAR_DROP_AT: = 0.685






const MORTAR_HANG_AT: = 0.655
var mortar_hang: = false

var mortar_loading: = false
var mortar_phase: = 0.0
var mortar_load_blend: = 0.0

var mortar_mouth: = Vector3.INF
var mortar_bore: = Vector3.ZERO
var mortar_crate_at: = Vector3.INF
var _bomb_prop: Node3D = null
var _posted: = false




var _slung_tube: Array[MeshInstance3D] = []

var glassing: = false
var glass_at: = Vector3.INF
var glass_blend: = 0.0
var _binos: Node3D = null






var mortar_kneel: = false
var mortar_kneel_blend: = 0.0
var mortar_sight: = false
var mortar_sight_blend: = 0.0


signal posted_round(who: Soldier)





func start_mortar_load(mouth: Vector3, bore: Vector3, crate: Vector3) -> bool:
	if dead or downed or mortar_loading or throwing or firing_rpg or seated\
	or cover_entry_active():
		return false
	mortar_mouth = mouth
	mortar_bore = bore
	mortar_crate_at = crate
	mortar_loading = true
	mortar_phase = 0.0
	_posted = false
	halt()
	stop_aiming()
	stop_dig()
	lean_target = 0.0



	_show_bomb()
	return true





func aim_mortar(mouth: Vector3, bore: Vector3, crate: Vector3) -> void :
	mortar_mouth = mouth
	mortar_bore = bore
	mortar_crate_at = crate


func stop_mortar_load() -> void :
	mortar_loading = false
	mortar_phase = 0.0
	mortar_hang = false



func set_mortar_kneel(on: bool) -> void :
	mortar_kneel = on and not dead and not downed




func set_mortar_sight(on: bool, mouth: = Vector3.INF, bore: = Vector3.ZERO) -> void :
	mortar_sight = on and not dead and not downed and mouth != Vector3.INF
	if mortar_sight:
		mortar_mouth = mouth
		mortar_bore = bore


func _advance_mortar_load(delta: float) -> void :
	if not mortar_loading:
		return
	if mortar_hang and mortar_phase >= MORTAR_HANG_AT:
		mortar_phase = MORTAR_HANG_AT
		return
	mortar_phase += delta / MORTAR_CYCLE
	if not _posted and mortar_phase >= MORTAR_DROP_AT:
		_posted = true
		posted_round.emit(self)
	if mortar_phase >= 1.0:
		mortar_phase = 1.0
		mortar_loading = false











var crate_drill: = false
var crate_act: = CrateDrill.Act.NONE
var crate_t: = 0.0

var crate_box: = Vector3.INF
var crate_lip: = Vector3.INF
var crate_blend: = 0.0
var _box_prop: Node3D = null
var _mag_prop: Node3D = null

var _drill_crate: AmmoCrate = null
var _drill_look: = 0





func start_crate_drill(act: int, box: Vector3, lip: = Vector3.INF) -> bool:
	if dead or downed or throwing or firing_rpg or seated or mortar_loading\
	or surrendered or cover_entry_active() or blast_state != Blast.NONE:
		return false
	crate_drill = true
	crate_act = act
	crate_t = 0.0 if act == CrateDrill.Act.UNLOAD else CrateDrill.draw_start()
	crate_box = box
	crate_lip = lip
	_drill_crate = null
	halt()
	stop_aiming()
	stop_dig()
	lean_target = 0.0
	_show_drill_props()
	return true



func crate_on_to_draw() -> void :
	if crate_drill and crate_act == CrateDrill.Act.UNLOAD:
		crate_act = CrateDrill.Act.DRAW
		_drill_crate = null


func stop_crate_drill() -> void :
	crate_drill = false



func crate_facing() -> Vector3:
	if not crate_drill:
		return Vector3.ZERO
	return CrateDrill.facing(crate_act, crate_t, global_position, crate_lip, crate_box)


func _advance_crate_drill(delta: float) -> void :
	if not crate_drill:
		return
	if dead or downed or surrendered or blast_state != Blast.NONE:
		stop_crate_drill()
		return
	crate_t = minf(crate_t + delta, CrateDrill.end_t() + 2.0)










const SELF_AID: = preload("res://scripts/units/self_aid.gd")



const WOUND_STAY: = preload("res://scripts/units/wound_stay.gd")
var aid: SELF_AID = null
var aiding: = false
var aid_act: = 0
var aid_t: = 0.0
var aid_site: = 0
var aid_blend: = 0.0


const AID_BODY: = preload("res://scripts/units/aid_body.gd")
var aid_body: AID_BODY = null



func aid_take_begin(p: RefCounted) -> bool:
	if aid_body == null:
		aid_body = AID_BODY.new().setup(self)
	return aid_body.begin(p)




func start_aid() -> bool:
	if aid == null or aiding or not SELF_AID.enabled or dead or downed or surrendered\
	or throwing or firing_rpg or reloading or jammed() or in_melee or on_hull\
	or carrier != null or seated or mortar_loading or crate_drill or digging\
	or carried_crate != null or drag_target != null or heal_target != null\
	or is_moving() or blast_state != Blast.NONE\
	or (prone != null and prone.active()) or not aid.may_begin():
		return false
	aid.resolve_now()
	var i: = aid.undressed()
	if i < 0:
		return false
	aiding = true
	aid_act = SELF_AID.Act.DRESS
	aid_t = 0.0
	aid_site = i
	aid.begin(aid_act, i)
	halt()
	stop_aiming()
	lean_target = 0.0
	return true




func stop_aid(why: = "") -> void :
	if not aiding:
		return
	aiding = false
	_aid_at = Vector3.INF
	_aid_carried_t = 0.0
	if aid != null:
		aid.end(aid_act, aid_t, why)




func _advance_aid(delta: float) -> void :
	if not aiding or aid_act != SELF_AID.Act.DRESS:
		return
	if aid == null or dead or downed or surrendered or blast_state != Blast.NONE\
	or on_hull or carrier != null or in_melee or (prone != null and prone.active()):
		stop_aid("his body taken")
		return
	if throwing or firing_rpg:
		stop_aid("a throw or a rocket")
		return
	if is_moving():
		stop_aid("moved")
		return
	aid_t += delta * aid.rate
	if aid_t >= aid.dress_len():
		stop_aid()











static var aid_guard_on: = not UserArgs.args.has("--oldaidguard")
const AID_CARRIED_SPEED: = 0.6
const AID_CARRIED_T: = 0.15
var _aid_at: = Vector3.INF
var _aid_carried_t: = 0.0

var _aid_quick_out: = false
const AID_QUICK_OUT: = 6.0

func _aid_guard(delta: float) -> void :
	if not aid_guard_on:
		return
	if aid_act == SELF_AID.Act.TQ:
		if blast_state != Blast.RISE:
			_aid_quick_out = true
			stop_aid("the rise is over")
		return
	var here: = global_position
	if _aid_at != Vector3.INF and delta > 0.0:
		var v: = Vector2(here.x - _aid_at.x, here.z - _aid_at.z).length() / delta
		_aid_carried_t = _aid_carried_t + delta if v > AID_CARRIED_SPEED else 0.0
	_aid_at = here
	if _aid_carried_t > AID_CARRIED_T:
		_aid_quick_out = true
		stop_aid("carried off")



var _tq_sit: = Vector2.ZERO






func _tq_rest(delta: float) -> void :
	if net_puppet or _rise_clip == null or _rise_clip.favours < 0:
		return
	if _rise_t - delta < 0.0005 and not aiding and SELF_AID.tq_on and aid != null\
	and aid.deal_tq(_rise_clip.key):
		aiding = true
		aid_act = SELF_AID.Act.TQ
		aid_t = 0.0
		aid_site = 0
		aid.begin(aid_act, 0)
		_tq_sit = SELF_AID.sit_phases(_rise_clip)
	if not aiding or aid_act != SELF_AID.Act.TQ:
		return
	if aid_t <= 0.0 and _rise_phase < _tq_sit.x:
		return
	aid_t += delta * aid.rate
	_rise_phase = lerpf(_tq_sit.x, _tq_sit.y, clampf(aid_t / SELF_AID.T_END, 0.0, 1.0))
	if aid_t >= SELF_AID.T_END:
		stop_aid()




var _aid_seen_t: = 0.0

func _puppet_aid() -> void :
	if aid == null:
		if not aiding:
			return
		SELF_AID.of(self)
	if aiding:
		_aid_seen_t = aid_t
		aid.follow(aid_act, aid_site)
	elif aid.began() != SELF_AID.Act.NONE:
		aid.end(aid.began(), _aid_seen_t)





func _show_drill_props() -> void :
	if _skel == null:
		return
	if _box_prop == null or not is_instance_valid(_box_prop):
		var root: = Node3D.new()
		root.name = "DrillBox"
		_skel.add_child(root)


		var c: = AmmoCrate.new()
		root.add_child(c)
		c.setup(team, root.global_position)
		c.position = Vector3.ZERO
		c.scale = Vector3.ONE / MODEL_SCALE
		root.visible = false
		_box_prop = root
	if _mag_prop == null or not is_instance_valid(_mag_prop):
		var mi: = MeshInstance3D.new()
		mi.name = "DrillMag"
		mi.mesh = _shared_box(Vector3(0.032, 0.19, 0.075) / MODEL_SCALE)
		mi.material_override = _shared_mat("drill_mag", Color(0.075, 0.075, 0.07), 0.35, 0.55)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		_skel.add_child(mi)
		_mag_prop = mi
	if _pose != null:
		_pose.box_node = _box_prop
		_pose.mag_node = _mag_prop





func show_slung_tube(v: bool) -> void :
	for n in _slung_tube:
		if is_instance_valid(n):
			n.visible = v





func set_glassing(at: Vector3, on: bool) -> void :
	glassing = on and not dead and not downed
	glass_at = at
	if glassing:
		_show_binos()






func _show_bomb() -> void :
	if _bomb_prop == null or not is_instance_valid(_bomb_prop):
		_make_bomb()
	if _bomb_prop != null and _pose != null:
		_pose.bomb_node = _bomb_prop


func _make_bomb() -> void :
	var root: = Node3D.new()
	root.name = "Bomb"





	var u: = 1.0 / MODEL_SCALE
	var ps: = load(MortarBomb.MODEL) as PackedScene
	if ps != null:
		var m: = ps.instantiate() as Node3D
		m.scale = Vector3.ONE * u
		root.add_child(m)
	else:
		var mi: = MeshInstance3D.new()
		mi.mesh = _shared_capsule(0.055 * u, 0.24 * u)
		mi.material_override = _shared_mat("bomb60", Color(0.13, 0.14, 0.12), 
			0.2, 0.62)
		root.add_child(mi)
	for n: GeometryInstance3D in _all_meshes(root):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.visible = false


	_skel.add_child(root)
	_bomb_prop = root


func _show_binos() -> void :
	if _binos == null or not is_instance_valid(_binos):
		_make_binos()
	if _binos != null and _pose != null:
		_pose.binos_node = _binos






func _make_binos() -> void :
	var root: = Node3D.new()
	root.name = "Binos"
	var u: = 1.0 / MODEL_SCALE
	var mat: = _shared_mat("binos", Color(0.1, 0.11, 0.1), 0.15, 0.55)
	for s in [-1.0, 1.0]:
		var barrel: = MeshInstance3D.new()
		barrel.mesh = _shared_cyl(0.026 * u, 0.03 * u, 0.115 * u)
		barrel.material_override = mat


		barrel.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		barrel.position = Vector3(SoldierPose.BINO_HALF * s, 0.0, -0.02) * u
		root.add_child(barrel)
	var bridge: = MeshInstance3D.new()
	bridge.mesh = _shared_box(Vector3(SoldierPose.BINO_HALF * 2.0, 0.03, 0.05) * u)
	bridge.material_override = mat
	bridge.position = Vector3(0.0, 0.0, 0.012) * u
	root.add_child(bridge)
	for n: GeometryInstance3D in _all_meshes(root):
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.visible = false
	_skel.add_child(root)
	_binos = root


func _flat_to(p: Vector3) -> Vector3:
	var d: = p - global_position
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.01 else - global_transform.basis.z



func _take_from(b: Soldier) -> void :
	var took: = false
	if b.salvage_mags > 0:
		var room: int = maxi(cls.mags - spare_mags, 0)
		var n: int = mini(room, b.salvage_mags)
		if n > 0:
			spare_mags += n
			b.salvage_mags -= n
			took = true
	if b.salvage_nades > 0 and (grenades < cls.grenades or kit_nades < cls.kit_extra()):
		var n2: int = take_nades(b.salvage_nades)
		b.salvage_nades -= n2
		took = true


	if b.salvage_cls != null and b.salvage_cls.worth_inheriting():
		take_weapon(b.salvage_cls)
		b.salvage_cls = null
		took = true




	if took and game:
		game.on_sound(self, global_position, Game.Sfx.RESUPPLY)


















func take_weapon(nc: SoldierClass, redraw: = true) -> void :
	if nc == null:
		return
	cls = nc



	ammo = maxi(int(nc.mag_size * 0.5), 1)
	spare_mags = 0
	reloading = false
	_reload_t = 0.0
	clear_jam()
	_aim_settle = 0.0
	_fire_cd = 0.0
	mounting_weapon = false
	mount_progress = 0.0
	mount_at = Vector3.INF
	_mount_support_reach = 0.0
	if not redraw:
		return
	_bipod_parts.clear()
	_lmg_control_parts.clear()




	if _pose != null and _pose.rifle_node != null and is_instance_valid(_pose.rifle_node):
		_pose.rifle_node.queue_free()
		_pose.rifle_node = null
	_muzzle = null
	_make_rifle()
	_publish_muzzle()
	_update_bipod_visual(0.0)


	if Royale.on and _skel != null:
		if cls.rockets > 0 and (_rpg == null or not is_instance_valid(_rpg)):
			_make_launcher()
		elif cls.rockets <= 0 and _rpg != null and is_instance_valid(_rpg):
			_rpg.queue_free()
			_rpg = null
			if _pose != null:
				_pose.rpg_node = null





func _advance_weapon_mount(delta: float) -> void :



	if blast_helpless():
		mounting_weapon = false
		mount_progress = 0.0
		mount_at = Vector3.INF
		_mount_support_reach = 0.0
		_update_bipod_visual(0.0)
		_update_lmg_controls(mount_height, 0.0, 0.0)
		return
	var deploy: bool = mounting_weapon and cls.has_bipod and brace_at.x < INF\
	and not dead and not downed and not throwing and not firing_rpg\
	and not (traversing_trench() or traversing_ladder()) and carrier == null and not digging\
	and not salvaging and drag_target == null and heal_target == null\
	and not is_moving()\
	and Vector2(_planar_velocity.x, _planar_velocity.z).length() < 0.22
	var tripod: = not _tripod_parts.is_empty()
	var rate: = 1.0 / ((WEAPON_MOUNT_TIME if tripod else BIPOD_MOUNT_TIME) if deploy
		else (WEAPON_UNMOUNT_TIME if tripod else BIPOD_UNMOUNT_TIME))
	mount_progress = move_toward(mount_progress, 1.0 if deploy else 0.0, 
		delta * rate)
	if mount_log:
		var sp: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
		var left_behind: bool = mount_progress > 0.5 and sp > 0.3
		if left_behind and not _mount_log_moving:
			print("[mountlog] %s WALKS OFF HIS GUN mount=%.2f v=%.2f req=%s route=%s station=%s entry=%d" % [
				name, mount_progress, sp, str(mounting_weapon), str(path_index < path.size()), 
				str(keeping_station()), cover_entry])
		_mount_log_moving = left_behind
	_update_bipod_visual(mount_progress)
	_update_lmg_controls(mount_height, _mount_support_reach, mount_progress)



	if not mounting_weapon and mount_progress <= 0.0:
		mount_at = Vector3.INF
		_mount_support_reach = 0.0





static func cover_slide_sample(unit_key: int, arrival_serial: int) -> float:
	var x: = unit_key * 374761393 + arrival_serial * 668265263
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(x & 2147483647) / 2147483600.0


static func cover_slide_chosen(unit_key: int, arrival_serial: int) -> bool:
	return cover_slide_sample(unit_key, arrival_serial) < COVER_SLIDE_CHANCE





static func cover_slide_take_chosen(unit_key: int, arrival_serial: int) -> bool:
	if not slide_take_enabled:
		return false
	return cover_slide_sample(unit_key, arrival_serial + COVER_SLIDE_TAKE_SALT)\
	< slide_take_share






static var slide_take_enabled: = true










static var _slide_clip: SlideAnim.Clip = null
static var _slide_clip_built: = false


static func slide_clip() -> SlideAnim.Clip:
	if not _slide_clip_built:
		_slide_clip_built = true
		_slide_clip = SlideAnim.build()
	return _slide_clip




func arm_cover_entry(point: CoverPoint) -> void :
	if point == null or not point.is_valid()\
	or point.kind == CoverPoint.Kind.TRENCH or point.upper\
	or point.window or point.carrier != null\
	or (prone != null and prone.active()):
		cancel_cover_entry()
		return
	if cover_entry_point == point and cover_entry != CoverEntry.NONE:
		return
	cancel_cover_entry()
	_cover_entry_serial += 1
	cover_entry_point = point
	cover_entry = CoverEntry.ARMED
	_cover_entry_phase = 0.0
	_cover_entry_runup = 0.0
	_cover_entry_last_pos = global_position
	_cover_entry_selected = cover_slide_chosen(get_instance_id(), _cover_entry_serial)
	_cover_entry_side = -1.0 if cover_slide_sample(
		get_instance_id(), _cover_entry_serial + 7919) < 0.5 else 1.0

	if RUN_COVER_TAKE.enabled and RUN_COVER_BODY.takes(point):
		if run_cover == null:
			run_cover = RUN_COVER_BODY.new(self)
		run_cover.arm(point)






func _slide_wanted() -> bool:
	return cover_entry == CoverEntry.ARMED and _cover_entry_selected\
	and (slide_force or suppression >= SLIDE_UNDER_FIRE) and not _wall_entry_on


func cover_entry_active() -> bool:
	return cover_entry == CoverEntry.PREP or cover_entry == CoverEntry.SLIDE\
	or cover_entry == CoverEntry.SETTLE or cover_entry == CoverEntry.WALL\
	or cover_entry == CoverEntry.TAKE




func is_cover_sliding() -> bool:
	return cover_entry == CoverEntry.SLIDE


func cover_slide_phase() -> float:
	return _cover_entry_phase


func _cover_slide_enter() -> float:
	if not cover_entry_active():
		return 0.0
	return _smooth01((_cover_entry_phase - 0.02) / 0.22)




func cover_slide_clip() -> SlideAnim.Clip:
	return _cover_entry_clip






func cover_slide_take_phase() -> float:
	return _cover_entry_take


func _advance_slide_take(delta: float) -> void :
	if _cover_entry_clip == null:
		return
	var target: = clampf(_cover_entry_phase, 0.0, 1.0)




	_cover_entry_take = clampf(_cover_entry_take + delta * COVER_SLIDE_TAKE_RATE, 
		_cover_entry_take, maxf(target, _cover_entry_take))










func _cover_slide_take_weight() -> float:
	if _cover_entry_clip == null or not cover_entry_active():
		return 0.0
	var blend: = COVER_SLIDE_BLEND_TEMPO if BodyTempo.joins_on else COVER_SLIDE_BLEND
	var ramp: = clampf(blend / COVER_SLIDE_ACT_TIME, 0.02, 0.32)
	var up: = clampf(_cover_entry_take / ramp, 0.0, 1.0)




	var gone: = maxf(_cover_entry_take, _cover_entry_phase) if BodyTempo.joins_on\
	else _cover_entry_take
	var down: = clampf((1.0 - gone) / ramp, 0.0, 1.0)
	var w: = minf(up, down)
	return w * w * (3.0 - 2.0 * w)


func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _point_segment_distance(point: Vector3, a: Vector3, b: Vector3) -> float:
	var ab: = b - a
	ab.y = 0.0
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return _flat_distance(point, a)
	var ap: = point - a
	ap.y = 0.0
	var t: = clampf(ap.dot(ab) / l2, 0.0, 1.0)
	return _flat_distance(point, a + ab * t)





func can_begin_cover_slide(point: CoverPoint) -> bool:
	if point == null or not point.is_valid() or dead or downed or carrier != null:
		return false
	if point.kind == CoverPoint.Kind.TRENCH or point.upper or point.window\
	or point.carrier != null:
		return false
	if point.reserved_by != null and point.reserved_by != self:
		return false
	if cover_entry_active() or (traversing_trench() or traversing_ladder()) or blast_state != Blast.NONE:
		return false
	if reloading or throwing or firing_rpg or salvaging or digging or mounting_weapon\
	or mortar_loading or crate_drill or seated or crawling or stagger > 0.18:
		return false
	if carried_crate != null or drag_target != null or heal_target != null:
		return false
	if stretcher_role != StretcherRole.NONE or evac_job != null:
		return false
	if not is_on_floor():
		return false
	var floor_n: = get_floor_normal()
	if floor_n.length_squared() > 0.25 and floor_n.dot(Vector3.UP) < 0.94:
		return false
	if path_index >= path.size():
		return false



	if not slide_force and path_index != path.size() - 1:
		return false
	if _flat_distance(path[path.size() - 1], point.position) > 0.72:
		return false
	var to: = point.position - global_position
	to.y = 0.0
	var distance: = to.length()
	if distance < COVER_SLIDE_TRIGGER_MIN or distance > COVER_SLIDE_TRIGGER_MAX:
		return false
	var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
	if speed < COVER_SLIDE_MIN_SPEED:
		return false
	var travel: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z).normalized()
	var approach: = to / distance
	if travel.dot(approach) < COVER_SLIDE_MIN_ALIGNMENT:
		return false
	var cover_bearing: = - point.normal
	cover_bearing.y = 0.0
	if not slide_force and cover_bearing.length_squared() > 0.01\
	and approach.dot(cover_bearing.normalized()) < 0.42:
		return false




	var sweep_len: = maxf(distance - COVER_SLIDE_SUCCESS, 0.0)
	if sweep_len > 0.05:




		var sweep_from: = global_transform
		sweep_from.origin += Vector3.UP * 0.06
		if test_move(sweep_from, approach * sweep_len):
			return false




	if not slide_force\
	and game != null and game.has_method("near"):
		var end: = global_position + approach * sweep_len
		for other in game.near((global_position + end) * 0.5, sweep_len * 0.5 + 1.1):
			if not (other is Soldier) or other == self or other.dead:
				continue
			if _point_segment_distance(other.global_position, global_position, end) < 0.86:
				return false
	return true





func begin_cover_slide(point: CoverPoint) -> bool:
	if not can_begin_cover_slide(point):
		return false
	cover_entry_point = point
	cover_entry = CoverEntry.PREP
	_cover_entry_t = 0.0
	_cover_entry_phase = 0.0
	_cover_entry_stuck_t = 0.0
	_cover_entry_dust_acc = 0.0
	_cover_entry_scrape_acc = 0.0
	_foot_acc = 0.0
	var to: = point.position - global_position
	to.y = 0.0
	_cover_entry_dir = to.normalized()
	_cover_entry_speed = maxf(
		Vector2(_planar_velocity.x, _planar_velocity.z).length(), COVER_SLIDE_MIN_SPEED)
	if _cover_entry_serial == 0:
		_cover_entry_side = -1.0 if cover_slide_sample(get_instance_id(), 7919) < 0.5 else 1.0




	_cover_entry_take = 0.0
	_cover_entry_clip = null
	if cover_slide_take_chosen(get_instance_id(), _cover_entry_serial):
		_cover_entry_clip = slide_clip()




		if _cover_entry_clip != null:
			_cover_entry_side = _cover_entry_clip.contact_side
	desired_facing = _cover_entry_dir
	crouch_target = 1.0
	lean_target = 0.0
	stop_aiming()
	blind_fire = false
	bracing = false
	brace_at = Vector3.INF
	mounting_weapon = false
	style_blend = 0.0
	return true


func _set_cover_slide_capsule(low: bool) -> void :
	if _cap == null or not (_cap.shape is CapsuleShape3D):
		return
	var capsule: = _cap.shape as CapsuleShape3D
	var want_h: float = COVER_SLIDE_CAP_HEIGHT if low else COVER_STAND_CAP_HEIGHT
	var want_y: float = COVER_SLIDE_CAP_Y if low else COVER_STAND_CAP_Y


	if is_equal_approx(capsule.height, want_h) and is_equal_approx(_cap.position.y, want_y):
		return
	capsule.height = want_h
	_cap.position.y = want_y


func _emit_cover_slide_dust(count: int, strength: float) -> void :
	if game == null:
		return
	if game.has_method("spawn_slide_dust"):
		game.call("spawn_slide_dust", global_position, _cover_entry_dir, count, 
			strength, _cover_entry_side)
	elif game.has_method("spawn_dust"):
		game.call("spawn_dust", global_position, _cover_entry_dir, count, strength, 0.65)


func _begin_cover_slide_phase() -> void :
	cover_entry = CoverEntry.SLIDE
	_cover_entry_t = 0.0
	_cover_entry_phase = 0.18
	_cover_entry_stuck_t = 0.0
	_set_cover_slide_capsule(true)
	_emit_cover_slide_dust(5, 1.0)
	_mark_slide_ground(_cover_entry_dir, true)


func _begin_cover_settle() -> void :
	if cover_entry == CoverEntry.SETTLE:
		return
	cover_entry = CoverEntry.SETTLE
	_cover_entry_t = 0.0
	_cover_entry_phase = maxf(_cover_entry_phase, 0.8)
	_cover_entry_stuck_t = 0.0
	crouch_target = 1.0




func _move_cover_entry(speed: float, delta: float) -> float:
	if cover_entry_point == null:
		return 0.0
	var to: = cover_entry_point.position - global_position
	to.y = 0.0
	var distance: = to.length()
	var dir: = _cover_entry_dir
	if distance > 0.001:
		var correction: = to / distance
		dir = (_cover_entry_dir * 0.78 + correction * 0.22).normalized()
	var room: = maxf(distance - COVER_SLIDE_ARRIVE, 0.0)
	var capped_speed: = minf(maxf(speed, 0.0), room / maxf(delta, 0.0001))
	var before: = global_position
	_planar_velocity = dir * capped_speed
	velocity.x = _planar_velocity.x
	velocity.z = _planar_velocity.z
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()
	var moved: = _flat_distance(before, global_position)
	if moved > 0.0001:
		var actual: = global_position - before
		actual.y = 0.0
		if actual.length_squared() > 0.0001:
			_cover_entry_dir = actual.normalized()
	_cover_entry_dust_acc += moved
	_cover_entry_scrape_acc += moved
	while _cover_entry_dust_acc >= COVER_SLIDE_DUST_STEP:
		_cover_entry_dust_acc -= COVER_SLIDE_DUST_STEP
		_emit_cover_slide_dust(1, 0.78)
	while _cover_entry_scrape_acc >= TrackField.SLIDE_STEP:
		_cover_entry_scrape_acc -= TrackField.SLIDE_STEP
		_mark_slide_ground(_cover_entry_dir)
	return moved


func _finish_cover_entry() -> void :
	var point: = cover_entry_point



	_mark_slide_ground(_cover_entry_dir)
	_cover_entry_phase = 1.0
	cover_entry = CoverEntry.NONE
	cover_entry_point = null
	_cover_entry_selected = false
	_cover_entry_runup = 0.0
	_cover_entry_last_pos = Vector3.INF
	_cover_entry_clip = null
	_cover_entry_take = 0.0
	_set_cover_slide_capsule(false)
	path.clear()
	path_index = 0
	_planar_velocity = Vector3.ZERO
	velocity.x = 0.0
	velocity.z = 0.0
	_foot_acc = 0.0
	crouch_target = 1.0
	_emit_cover_slide_dust(2, 0.62)
	if point != null:
		cover_entry_finished.emit(point)


func cancel_cover_entry() -> void :

	if run_cover != null:
		run_cover.disarm()
		if run_cover.has_him():
			run_cover.begin_leave()


	_wall_entry_on = false
	_wall_planned = false
	if cover_entry == CoverEntry.WALL and wall_body != null:
		wall_body.begin_leave()
	if cover_entry == CoverEntry.NONE and cover_entry_point == null:
		return
	cover_entry = CoverEntry.NONE
	cover_entry_point = null
	_entry_due = false
	_cover_entry_phase = 0.0
	_cover_entry_t = 0.0
	_cover_entry_runup = 0.0
	_cover_entry_last_pos = Vector3.INF
	_cover_entry_selected = false
	_cover_entry_stuck_t = 0.0
	_cover_entry_clip = null
	_cover_entry_take = 0.0
	_set_cover_slide_capsule(false)



func _advance_cover_entry(delta: float) -> bool:
	if cover_entry == CoverEntry.NONE:
		return false

	var crew_now: bool = crew_ticked and TickCrew.phase
	if not crew_now:
		_entry_due = false
	elif cover_entry != CoverEntry.ARMED:
		_entry_due = true
		return false
	if cover_entry_point == null or not cover_entry_point.is_valid()\
	or (cover_entry_point.reserved_by != null\
	and cover_entry_point.reserved_by != self):
		cancel_cover_entry()
		return false

	if cover_entry == CoverEntry.WALL:
		if dead or downed or blast_state != Blast.NONE or wall_body == null\
		or not wall_body.running_in():
			cancel_cover_entry()
			return false
		return _advance_wall_run_in(delta)


	if cover_entry == CoverEntry.TAKE:
		if run_cover == null or not run_cover.has_him():
			cancel_cover_entry()
			return false
		return run_cover.advance(delta)
	if cover_entry == CoverEntry.ARMED and run_cover != null and run_cover.armed and not _wall_entry_on:
		return run_cover.approach(delta)

	if cover_entry == CoverEntry.ARMED:
		if _cover_entry_last_pos != Vector3.INF:
			_cover_entry_runup += _flat_distance(_cover_entry_last_pos, global_position)
		_cover_entry_last_pos = global_position


		if _wall_entry_on and wall_body != null:
			if crew_now:
				_entry_due = true
				return false
			if reloading or throwing or firing_rpg or salvaging or digging\
			or mortar_loading or crate_drill or carrier != null:
				_wall_d1 = Vector3.INF
				return false
			return _wall_approach(delta)
		if path_index >= path.size():







			return false
		if not slide_force\
		and path_index != path.size() - 1:
			return false
		var gap: = _flat_distance(global_position, cover_entry_point.position)
		if gap > COVER_SLIDE_TRIGGER_MAX:
			return false
		if not _cover_entry_selected or gap < COVER_SLIDE_TRIGGER_MIN:
			cancel_cover_entry()
			return false


		if not _slide_wanted():
			return false
		if _cover_entry_runup < COVER_SLIDE_AUTO_RUNUP:
			return false
		if crew_now:
			_entry_due = true
			return false
		if not begin_cover_slide(cover_entry_point):
			return false


		return _advance_cover_entry(delta)

	if reloading or throwing or firing_rpg or salvaging or digging\
	or mortar_loading or crate_drill or dead or downed or blast_state != Blast.NONE:
		cancel_cover_entry()
		return false

	_cover_entry_t += delta
	desired_facing = _cover_entry_dir
	crouch_target = 1.0
	var moved: = 0.0
	var expected: = 0.0
	match cover_entry:
		CoverEntry.PREP:
			var u: = clampf(_cover_entry_t / COVER_SLIDE_PREP_TIME, 0.0, 1.0)
			_cover_entry_phase = u * 0.18
			expected = lerpf(_cover_entry_speed, _cover_entry_speed * 0.92, u)
			moved = _move_cover_entry(expected, delta)
			if u >= 1.0:
				_begin_cover_slide_phase()
		CoverEntry.SLIDE:
			var u: = clampf(_cover_entry_t / COVER_SLIDE_TIME, 0.0, 1.0)
			var eased: = _smooth01(u)
			_cover_entry_phase = 0.18 + u * 0.62
			expected = lerpf(_cover_entry_speed * 1.02, 0.82, eased)
			moved = _move_cover_entry(expected, delta)
			if _flat_distance(global_position, cover_entry_point.position)\
			<= COVER_SLIDE_SUCCESS or u >= 1.0:
				_begin_cover_settle()
		CoverEntry.SETTLE:
			var u: = clampf(_cover_entry_t / COVER_SLIDE_SETTLE_TIME, 0.0, 1.0)
			_cover_entry_phase = 0.8 + u * 0.2
			expected = lerpf(1.85, 0.34, _smooth01(u))
			moved = _move_cover_entry(expected, delta)
			var gap: = _flat_distance(global_position, cover_entry_point.position)
			if u >= 1.0 and gap <= COVER_SLIDE_SUCCESS:
				_finish_cover_entry()
				return true
			if _cover_entry_t >= COVER_SLIDE_SETTLE_LIMIT:
				cancel_cover_entry()
				return false




	_advance_slide_take(delta)

	if cover_entry_active() and expected > 0.25\
	and _flat_distance(global_position, cover_entry_point.position)\
	> COVER_SLIDE_SUCCESS:
		if moved < expected * delta * 0.12:
			_cover_entry_stuck_t += delta
		else:
			_cover_entry_stuck_t = maxf(0.0, _cover_entry_stuck_t - delta * 2.0)
		if _cover_entry_stuck_t > 0.18 and cover_entry != CoverEntry.SETTLE:



			_begin_cover_settle()
	return true





func _separation_for(delta: float) -> Vector3:
	if not _mass_motion():
		return _separation()
	_separation_t -= delta
	if _separation_t <= 0.0:
		var phase: = float(get_instance_id() % 17) / 17.0
		_separation_t = MASS_SEPARATION_REFRESH * (0.82 + phase * 0.36)
		_separation_cached = _separation()
	return _separation_cached













func _station_velocity(delta: float) -> Vector3:
	var err: = station_at - global_position
	err.y = 0.0

	if drag_body != null and drag_body.mate_drives():
		return drag_body.mate_velocity(err, station_vel, _separation_for(delta) * 0.55, delta)
	var d: = err.length()
	var cmd: = station_vel
	if d > STATION_DEADBAND:
		cmd += err / d * minf((d - STATION_DEADBAND) * STATION_GAIN, 
			STATION_CORRECT_MAX)
	cmd += _separation_for(delta) * 0.55
	cmd.y = 0.0



	var cap: = minf(RUN_SPEED * cls.move_scale * terrain_scale\
	* (1.0 - crouch_amount * 0.55) * lerpf(1.0, STAGGER_SLOW, stagger), _limp_cap())
	if cmd.length() > cap:
		cmd = cmd.normalized() * cap
	return cmd






func keep_station(at: Vector3, vel: Vector3) -> void :
	if mount_log and cls.has_bipod and mount_progress > MOUNT_FREE_AT\
	and station_at.x == INF:
		_mount_log_route("station")
	if cover_entry_active():
		cancel_cover_entry()
	if not path.is_empty():
		path.clear()
		path_index = 0
	station_at = Vector3(at.x, global_position.y, at.z)
	station_vel = Vector3(vel.x, 0.0, vel.z)


func end_station() -> void :
	station_at = Vector3.INF
	station_vel = Vector3.ZERO



func _mount_log_route(what: String) -> void :
	var st: = get_stack()
	var who: = []
	for i in range(2, mini(st.size(), 8)):
		who.append("%s:%d" % [str(st[i].function), int(st[i].line)])
	print("[mountlog] %s %s mount=%.2f req=%s at (%.1f, %.1f) < %s" % [name, what, 
		mount_progress, str(mounting_weapon), global_position.x, global_position.z, 
		" < ".join(who)])


func keeping_station() -> bool:
	return station_at.x < INF


func _advance_movement(delta: float) -> void :
	var want: = Vector3.ZERO



	const DOOR_KICK: = preload("res://scripts/units/door_kick.gd")
	if DOOR_KICK.live and DOOR_KICK.advance(self, delta):
		return



	if preload("res://scripts/ai/cqb_kick.gd").feet_held(self):
		return





	if ghost_at.x < INF:
		var to: = ghost_at - global_position
		to.y = 0.0
		var d: = to.length()
		var step: = ghost_speed * delta
		if d <= step or d < 0.02:
			global_position = ghost_at
			_planar_velocity = Vector3.ZERO
			ghost_at = Vector3.INF
		else:
			var dir: = to / d
			global_position += dir * step
			global_position.y = move_toward(global_position.y, ghost_at.y, step)
			_planar_velocity = dir * ghost_speed


			if stretcher_role != StretcherRole.REAR and drag_target == null:
				desired_facing = dir
		velocity = Vector3.ZERO
		return



	if gun_act != 0 and GUN_MOUNT.holds(self):
		_planar_velocity = Vector3.ZERO
		velocity = Vector3.ZERO
		return






	if mount_hold_on and cls.has_bipod and mount_progress > MOUNT_FREE_AT\
	and not dead and not downed\
	and (path_index < path.size() or keeping_station() or cover_entry_active())\
	and not blast_helpless() and not (prone != null and prone.active())\
	and dive_clip == null and vault_state == Vault.NONE:
		_planar_velocity = Vector3.ZERO
		velocity = Vector3.ZERO
		return




	if BasementWalk.any and BasementWalk.advance(self, delta):
		return




	if cover_entry != CoverEntry.NONE and not spot_veto.is_empty()\
	and SpotGuard.holding(self):
		cancel_cover_entry()

	if cqb_body != null and cqb_body.owns() and not net_puppet:
		cqb_body.advance(delta)
		return
	if _advance_cover_entry(delta):
		return

	if _advance_trench_traverse(delta):
		return

	if _advance_pull_in(delta):
		return

	if _advance_ladder(delta):
		return



	if stairs != null and stairs.advance(self, delta):
		return




	if prone != null and prone.advance(delta):
		return


	if drag_body != null and _advance_drag_approach(delta):
		return




	if _advance_dive(delta):
		return





	if _advance_vault(delta):
		return





	var station_v: = Vector3.INF


	var speed_cap: = INF
	if path_index >= path.size() and station_at.x == INF:
		_route_dir = Vector3.ZERO
	if vault_state == Vault.APPROACH:
		var to_mark: = _vault_from - global_position
		to_mark.y = 0.0
		var mark_d: = to_mark.length()
		if mark_d > 0.02:
			want = to_mark / mark_d
	elif station_at.x < INF:
		station_v = _station_velocity(delta)
		want = station_v.normalized() if station_v.length_squared() > 1e-06\
		else Vector3.ZERO
		_route_dir = want
	elif path_index < path.size():






		var hops: = 3
		while hops > 0 and path_index < path.size():
			hops -= 1
			var tgt: Vector3 = path[path_index]





			if BasementWalk.any and BasementWalk.begin(self, tgt):
				return

			if StairWalk.begin(self, tgt):
				stairs.advance(self, 0.0)
				return
			if _begin_ladder(tgt):
				_advance_ladder(0.0)
				return
			if _begin_trench_traverse(tgt):
				_advance_trench_traverse(0.0)
				return
			var to: = tgt - global_position
			to.y = 0.0
			var d: = to.length()
			var last: = path_index == path.size() - 1


			var trench_leg: = TrenchRuns.polish_on and tgt.y < -0.5 and global_position.y < -0.5


			if d < (0.24 if last else (0.16 if trench_leg else 0.55))\
			or (trench_pass != null and not last and TRENCH_PASS.beside(self, tgt)):
				path_index += 1
				if path_index >= path.size():
					path.clear()
					path_index = 0
				continue


			if circle_guard_on and d < ORBIT_NEAR and not trench_leg:
				var okey: = (route_serial << 12) | (path_index & 4095)
				if okey != _orbit_key:
					_orbit_key = okey
					_orbit_t = 0.0
				elif _planar_velocity.length_squared() > ORBIT_SPEED * ORBIT_SPEED:
					_orbit_t += delta
					if _orbit_t > ORBIT_GIVE_UP:
						_orbit_t = 0.0
						if not TickCrew.phase or TickCrew.tally(&"Soldier.orbit_skips"):
							orbit_skips += 1
						path_index += 1
						if path_index >= path.size():
							path.clear()
							path_index = 0
						continue
			want = to / d
			_route_dir = want

			if _faces_travel():
				desired_facing = want
				_travel_face_frame = Engine.get_physics_frames()




			if d < ROUTE_LOOK:
				speed_cap = _route_speed_cap(tgt, d, trench_leg)
			break





	if trench_pass != null and station_v.x == INF:
		want = TRENCH_PASS.steer(self, want, delta)
		if trench_pass != null:
			speed_cap = minf(speed_cap, trench_pass.cap)

	if want != Vector3.ZERO and station_v.x == INF:
		if trench_pass == null:
			want += _separation_for(delta) * 0.85












		want += _hull_avoid(want, delta)
		want.y = 0.0
		if want.length() > 0.001:
			want = want.normalized()











	_daze_turn = 0.0
	_daze_pace = 1.0
	if stagger > 0.002 and want != Vector3.ZERO:
		_daze_turn = DazeMotion.heading(_stagger_phase, stagger)
		_daze_pace = DazeMotion.pace(_stagger_phase, stagger)
		want = want.rotated(Vector3.UP, _daze_turn)



	var stumble: = 0.0
	if _hit_run > 0.002:
		stumble = clampf(_hit_b.y, 0.0, 1.0) * _hit_run
		if want != Vector3.ZERO and station_v.x == INF:
			want = want.rotated(Vector3.UP, 
				HitReact.WEAVE * clampf(_hit_j.x, -1.0, 1.0) * _hit_run)








	var target_v: = station_v if station_v.x < INF\
	else want * move_speed * cls.move_scale * terrain_scale\
	* (1.0 - crouch_amount * 0.55) * lerpf(1.0, STAGGER_SLOW, stagger)\
	* _daze_pace * lerpf(1.0, HitReact.SLOW, stumble)



	var limp_cap: = _limp_cap()
	if limp_cap < INF and station_v.x == INF and target_v.length() > limp_cap:
		target_v = target_v.normalized() * limp_cap


	if drag_body != null and station_v.x == INF:
		var haul_pace: float = _drag_pace_cap()
		if haul_pace < INF and target_v.length() > haul_pace:
			target_v = target_v.normalized() * haul_pace if haul_pace > 0.0 else Vector3.ZERO


	if station_v.x == INF and (_pace_frame >= 0 or file_ahead != null):
		var pace: = _pace_limit()
		if pace < INF and target_v.length() > pace:
			target_v = target_v.normalized() * pace if pace > 0.0 else Vector3.ZERO
	if station_v.x < INF:


		_planar_velocity = HumanMotion.step(_planar_velocity, target_v, 
			target_v.length(), delta, 1.0, HumanMotion.STATION_GAIN)

		if drag_body != null and drag_body.mate_drives():
			_planar_velocity = target_v
	else:




		var top: = target_v.length()


		if top > speed_cap and not (cover_body != null and cover_body.walking()):
			target_v *= speed_cap / top


		var push: = 1.0
		if _planar_velocity.x != target_v.x or _planar_velocity.z != target_v.z:
			push = _travel_push(want)
		_planar_velocity = HumanMotion.step(_planar_velocity, target_v, top, 
			delta, push)


		if drag_body != null and drag_body.drives():
			_planar_velocity = target_v



	var held: = false
	if not spot_veto.is_empty():
		_planar_velocity = SpotGuard.veto(self, _planar_velocity)
		held = _planar_velocity.x == 0.0 and _planar_velocity.z == 0.0
	if (want == Vector3.ZERO or held) and _planar_velocity.length_squared() < 0.0004\
	and is_on_floor():
		_planar_velocity = Vector3.ZERO
		wall_press_t = 0.0
		_stationary_floor_step(delta)
		return
	_idle_slide_t = 0.0

	if global_position.y < WaterNet.WATER_Y + SHORE_ABOVE:
		_shore_hold(delta)

	velocity.x = _planar_velocity.x
	velocity.z = _planar_velocity.z
	if is_on_floor():
		velocity.y = -1.0
	else:
		velocity.y -= 18.0 * delta
	if _try_mass_ground_step(delta):
		if _full_game():
			if not TickCrew.phase or TickCrew.tally(&"game._mass_steps"):
				game._mass_steps += 1
		wall_press_t = maxf(wall_press_t - delta * 2.0, 0.0)
		return
	if _full_game():
		var st: int = game._prof_begin()
		if not TickCrew.phase or TickCrew.tally(&"game._mass_slides"):
			game._mass_slides += 1
		_slide_lod()
		_trench_step_up(want)
		_note_wall_press(delta, want)
		game._prof_end(&"slide", st)
		return
	_slide_lod()
	_trench_step_up(want)
	_note_wall_press(delta, want)







func coast(frame: int, dt: float) -> void :
	var n: = _ticks_behind(frame)
	if n == 0 or _model == null:
		if _coasted:
			coast_end()
		return
	var par: = _model.get_parent() as Node3D
	if par == null:
		return
	var off: Vector3 = par.global_transform.basis.inverse() * (Vector3(velocity.x, 0.0, velocity.z) * (float(n) * dt))
	_model.position.x = off.x
	_model.position.z = off.z
	_coasted = true




func _ticks_behind(frame: int) -> int:
	if lod_stride <= 1 or dead or downed or body_fall != null or carrier != null\
	or vault_state != Vault.NONE or trench_traverse != TrenchTraverse.NONE\
	or cover_entry != CoverEntry.NONE or ladder != Ladder.NONE:
		return 0
	if velocity.x * velocity.x + velocity.z * velocity.z < 0.04:
		return 0



	var n: = frame - _lod_turn_frame
	return n if n > 0 and n < lod_stride else 0





func wire_pos() -> Vector3:
	var n: = _ticks_behind(Engine.get_physics_frames())
	if n == 0:
		return global_position
	return global_position + Vector3(velocity.x, 0.0, velocity.z)\
	* (float(n) / float(maxi(Engine.physics_ticks_per_second, 1)))




func rest_end() -> void :
	lod_drawn = false
	coast_end()


func coast_end() -> void :
	if not _coasted:
		return
	_coasted = false
	if _model != null:
		_model.position.x = 0.0
		_model.position.z = 0.0





func _slide_lod() -> void :
	if _lod_k <= 1:
		move_and_slide()
		return
	var k: = float(_lod_k)
	velocity *= k
	move_and_slide()
	velocity /= k

















static var water_wall: = not UserArgs.args.has("--nowaterwall")



const SHORE_ABOVE: = 0.6


const SHORE_LOOK: = 0.35
static var water_holds: = 0


func _shore_hold(delta: float) -> void :
	if not water_wall or below or not _full_game():
		return

	if game.arena == null:
		return
	var w = game.arena.water
	if w == null:
		return
	var v: = Vector2(_planar_velocity.x, _planar_velocity.z)
	var sp: = v.length()
	if sp < 0.01:
		return
	var here: = Vector2(global_position.x, global_position.z)
	var ahead: = here + v / sp * maxf(SHORE_LOOK, sp * delta)
	var deep: float = w.depth_at(ahead)
	if deep <= WaterNet.WADE_DEPTH or deep <= float(w.depth_at(here)):
		return
	var m = game.map
	if m != null and m.covers(Vector3(ahead.x, 0.0, ahead.y))\
	and not m.is_solid_world(Vector3(ahead.x, 0.0, ahead.y)) and _footing_ahead(ahead):
		return

	var e: = 0.4
	var n: = Vector2(
		float(w.edge_at(here + Vector2(e, 0.0))) - float(w.edge_at(here - Vector2(e, 0.0))), 
		float(w.edge_at(here + Vector2(0.0, e))) - float(w.edge_at(here - Vector2(0.0, e))))
	if not TickCrew.phase or TickCrew.tally(&"Soldier.water_holds"):
		water_holds += 1
	if n.length_squared() < 1e-08:
		_planar_velocity = Vector3.ZERO
		return
	n = n.normalized()
	var into: = v.dot(n)
	if into < 0.0:
		v -= n * into
	_planar_velocity.x = v.x
	_planar_velocity.z = v.y










static var shore_footing_on: = not UserArgs.args.has("--oldshorefooting")


func _footing_ahead(ahead: Vector2) -> bool:
	if not shore_footing_on or not is_inside_tree():
		return true
	var y: = global_position.y
	var low: = WaterNet.WATER_Y - 0.15
	if y + 0.6 <= low:
		return false
	var q: = PhysicsRayQueryParameters3D.create(Vector3(ahead.x, y + 0.6, ahead.y), Vector3(ahead.x, low, ahead.y), 
		LAYER_WORLD)
	q.exclude = [get_rid()]
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	return not hit.is_empty() and (hit.normal as Vector3).y > 0.7




const ROUTE_LOOK: = 4.0



const ROUTE_THROUGH: = 1.6

const CORNER_LOOK: = 2.3


const TRAVEL_PUSH_MIN: = 0.3


const TRAVEL_PUSH_TEMPO: = 0.12









func _route_speed_cap(tgt: Vector3, d: float, trench_leg: bool) -> float:
	var cap: = INF
	var rem: = d
	var i: = path_index
	var at: = tgt
	while i < path.size() - 1 and rem < ROUTE_LOOK:
		var nxt: Vector3 = path[i + 1]
		rem += Vector2(nxt.x - at.x, nxt.z - at.z).length()
		at = nxt
		i += 1
	if i == path.size() - 1 and rem < ROUTE_LOOK:
		var through: = 0.0
		if _slide_wanted():



			through = COVER_SLIDE_MIN_SPEED * 1.15
		elif route_goal.x < INF\
		and Vector2(at.x - route_goal.x, at.z - route_goal.z).length() > 1.5:
			through = ROUTE_THROUGH
		cap = maxf(HumanMotion.arrival_cap(rem - 0.24), through)



	var sw: = 0.16 if trench_leg else 0.55
	if path_index < path.size() - 1 and d - sw < CORNER_LOOK:
		var nxt: Vector3 = path[path_index + 1]
		var leg: = Vector3(nxt.x - tgt.x, 0.0, nxt.z - tgt.z)
		if leg.length_squared() > 0.0025:
			var here: = Vector3(tgt.x - global_position.x, 0.0, tgt.z - global_position.z)
			cap = minf(cap, HumanMotion.corner_cap(here.angle_to(leg), sw, d - sw))





	if circle_guard_on and d < ORBIT_NEAR:
		var v2: = Vector2(_planar_velocity.x, _planar_velocity.z)
		var sp: = v2.length()
		var to2: = Vector2(tgt.x - global_position.x, tgt.z - global_position.z)
		if sp > 0.4 and v2.dot(to2) < ORBIT_COS * sp * to2.length():
			cap = minf(cap, sqrt(HumanMotion.LATERAL * maxf(d, 0.1) * 0.5))
			if not TickCrew.phase or TickCrew.tally(&"Soldier.orbit_caps"):
				orbit_caps += 1
	return cap



static var orbit_caps: = 0




func _note_wall_press(delta: float, want: Vector3) -> void :
	if not look_ahead_on:
		return
	if want != Vector3.ZERO and is_on_wall():
		var n: = get_wall_normal()
		var h: = Vector2(n.x, n.z)
		var hl: = h.length()
		if hl > 0.2 and (h.x * want.x + h.y * want.z) / hl < -0.5:
			wall_press_t += delta
			SpotGuard.note_face(self, Vector3(h.x / hl, 0.0, h.y / hl))
			return
	wall_press_t = maxf(wall_press_t - delta * 2.0, 0.0)










func _travel_push(dir: Vector3) -> float:
	if dir == Vector3.ZERO or Engine.get_physics_frames() - _travel_face_frame > 2:
		return 1.0




	if cover_body != null and cover_body.walking():
		return 1.0
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return 1.0




	return lerpf(TRAVEL_PUSH_TEMPO if BodyTempo.turn_on else TRAVEL_PUSH_MIN, 1.0, 
		smoothstep(0.17, 0.87, fwd.normalized().dot(dir)))






const TRENCH_STEP_UP: = 0.46


var trench_steps: = 0

static var _no_trench_step: = -1



















func _trench_step_up(want: Vector3) -> void :
	if global_position.y > - TrenchNet.DEPTH * 0.45:
		return
	if _no_trench_step < 0:
		_no_trench_step = 1 if UserArgs.args.has("--notrenchstep") else 0
	if _no_trench_step == 1:
		return
	var flat: = Vector3(want.x, 0.0, want.z)
	if flat.length_squared() < 0.0001:
		return
	for i in get_slide_collision_count():
		var col: = get_slide_collision(i)
		var nrm: = col.get_normal()



		if absf(nrm.y) > (cos(floor_max_angle) if TrenchRuns.polish_on else 0.35):
			continue
		var h: = col.get_position().y - global_position.y
		if h <= 0.03 or h > TRENCH_STEP_UP:
			continue
		if Vector3(nrm.x, 0.0, nrm.z).dot(flat) > -0.2:
			continue
		var lift_h: = TRENCH_STEP_UP + 0.02
		if TrenchRuns.stable_on:



			lift_h = minf(lift_h, - TrenchNet.DEPTH + TrenchNet.STEP_H + 0.15 - global_position.y)
			if lift_h < 0.04:
				return
		var lift: = Vector3.UP * lift_h
		if test_move(global_transform, lift):
			return




		var stride: = flat.normalized() * 0.42
		if test_move(global_transform.translated(lift), stride):
			return


		if channel_keep_on and game != null and game.get("trench") != null and game.trench.runs != null\
		and game.trench.runs.sdf(global_position.x + stride.x, global_position.z + stride.z) > -0.05:
			return
		global_position += lift + stride
		velocity.y = 0.0
		trench_steps += 1
		return


func _full_game() -> bool:
	if _game_full < 0:
		if game == null:
			return false
		_game_full = 1 if game.has_method("_prof_begin")\
		and game.has_method("large_battle_ai") else 0
	return _game_full == 1




func _roster() -> int:
	return (game.soldiers as Array).size() if _full_game() else 0






func _mass_motion() -> bool:
	return _full_game() and game.large_battle_ai()







func _try_mass_ground_step(delta: float) -> bool:


	if TrenchRuns.stable_on and global_position.y < -0.5:
		return false
	if not _mass_motion() or game.map == null or not is_on_floor()\
	or absf(velocity.y) > 1.01 or path_index >= path.size():
		return false






	_mass_probe_t -= delta
	if _mass_probe_t <= 0.0:
		var went: = global_position.distance_to(_mass_probe_pos)
		_mass_probe_pos = global_position
		_mass_probe_t = MASS_STUCK_PROBE







		if went < MASS_STUCK_M and Vector2(_planar_velocity.x, _planar_velocity.z).length()\
		* MASS_STUCK_PROBE > 2.0 * MASS_STUCK_M:



			_mass_force_solve = MASS_STUCK_SOLVE
	if _mass_force_solve > 0.0:
		_mass_force_solve -= delta
		return false
	if _separation_cached.length_squared() > MASS_CROWD_PUSH * MASS_CROWD_PUSH:
		return false














	if hull_close_frame == Engine.get_physics_frames():
		return false
	var tgt: Vector3 = path[path_index]
	if absf(tgt.y - global_position.y) > 0.32:
		return false
	var step: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z) * delta
	if step.length_squared() < 1e-06:
		return false
	var next: = global_position + step
	if not game.map.covers(next) or game.map.is_solid_world(next):
		return false

	_move_slide_t -= delta
	if _move_slide_t <= 0.0:
		var phase: = float(get_instance_id() % 23) / 23.0
		_move_slide_t = MASS_MOVE_SLIDE_REFRESH * (0.86 + phase * 0.28)
		return false
	global_position = next
	velocity.y = 0.0
	return true


func _stationary_floor_step(delta: float) -> void :
	velocity.x = 0.0
	velocity.z = 0.0
	_idle_slide_t -= delta
	if is_on_floor() and _idle_slide_t > 0.0:
		velocity.y = 0.0
		return


	var phase: = float(get_instance_id() % 19) / 38.0
	_idle_slide_t = IDLE_PHYSICS_REFRESH * (0.75 + phase)
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	if _full_game():
		var st: int = game._prof_begin()
		if not TickCrew.phase or TickCrew.tally(&"game._mass_slides"):
			game._mass_slides += 1
		move_and_slide()
		game._prof_end(&"slide", st)
		return
	move_and_slide()


func traversing_trench() -> bool:
	return trench_traverse != TrenchTraverse.NONE



const TRENCH_BLEND: = 0.1












func _trench_pose_weight() -> float:
	if not traversing_trench():
		return 0.0

	if TRENCH_CLIMB.on(self):
		return TRENCH_CLIMB.weight(self)

	if trench_traverse == TrenchTraverse.JUMP_IN and TRENCH_DROP.on():
		return TRENCH_DROP.weight(trench_traverse_phase)
	var dur: = TRENCH_JUMP_TIME if trench_traverse == TrenchTraverse.JUMP_IN\
	else TRENCH_CLIMB_TIME
	var ramp: = clampf(TRENCH_BLEND / dur, 0.02, 0.32)
	var w: = minf(clampf(trench_traverse_phase / ramp, 0.0, 1.0), 
		clampf((1.0 - trench_traverse_phase) / ramp, 0.0, 1.0))
	return w * w * (3.0 - 2.0 * w)


























func _landing_crouch(delta: float) -> float:
	if trench_traverse == TrenchTraverse.JUMP_IN and TRENCH_DROP.on():

		_land_crouch = TRENCH_DROP.land_crouch(trench_traverse_phase)
	elif trench_traverse == TrenchTraverse.JUMP_IN:
		_land_crouch = SoldierPose.TRENCH_LAND_CROUCH\
		* SoldierPose.trench_land(trench_traverse_phase)
	elif _land_crouch > 0.0:
		_land_crouch = _approach(_land_crouch, 0.0, STANCE_RATE * 1.6, delta)
	return _land_crouch


func _trench_lead_in() -> float:
	if not traversing_trench() or trench_traverse_phase >= 0.5:
		return 0.0
	return 1.0 - _trench_pose_weight()




func _ladder_pose_weight() -> float:
	if (ladder != Ladder.UP and ladder != Ladder.DOWN) or _lad_dur <= 0.0:
		return 0.0
	var u: = clampf(_lad_t / _lad_dur, 0.0, 1.0)
	var ramp: = clampf(TRENCH_BLEND / _lad_dur, 0.02, 0.32)
	var w: = minf(clampf(u / ramp, 0.0, 1.0), clampf((1.0 - u) / ramp, 0.0, 1.0))
	return w * w * (3.0 - 2.0 * w)






func _begin_trench_traverse(tgt: Vector3) -> bool:
	if (traversing_trench() or traversing_ladder()) or game == null or game.trench == null\
	or not game.trench.has_channels():
		return false


	if global_position.y < TunnelNet.BELOW_Y or tgt.y < TunnelNet.BELOW_Y:
		return false
	var inside_now: bool = global_position.y < (-0.1 if TrenchRuns.stable_on else - TrenchNet.DEPTH * 0.45)\
	and game.trench.contains_point(global_position)


	if TrenchRuns.polish_on and inside_now and tgt.y < -0.5\
	and game.trench.contains_point(tgt):
		return false
	var crossing: Dictionary = game.trench.traversal_between(
		global_position, tgt, inside_now)
	if crossing.is_empty():
		return false


	if crossing.get("barred", false):
		return _net_barred(tgt, crossing)
	var entering: bool = crossing.entering



	if tow_lip_on and (stretcher_role == StretcherRole.FRONT\
	or stretcher_role == StretcherRole.REAR):
		lip_refused = true
		halt()
		return true
	if TrenchRuns.stable_on and not entering and game.trench.runs != null\
	and not path.is_empty() and game.trench.contains_point(path[-1]):
		var runs: TrenchRuns = game.trench.runs
		var destination: = path[-1]
		var sys: = runs.system_at(Vector2(global_position.x, global_position.z))

		if sys >= 0 and sys == runs.system_at(Vector2(destination.x, destination.z))\
		and not (brain != null and brain.over_block_on()):



			if brain != null:
				brain.route_blocked()
			return false



	if TrenchRuns.stable_on and entering and global_position.y < -0.5:
		return false


	if tow_lip_on and is_instance_valid(drag_target):
		if not entering:
			lip_refused = true
			halt()
			return true




		var crest: = crossing.crest as Vector3
		if Vector2(crest.x - global_position.x, crest.z - global_position.z).length()\
		> TOW_EDGE:
			return false
		trench_traverse = TrenchTraverse.CLIMB_DOWN
		trench_traverse_phase = 0.0
		_trench_t = 0.0
		_trench_loco0 = Vector2.ZERO
		_trench_gait0 = 0.0
		_trench_from = global_position
		_trench_to = crossing.inside
		_trench_dir = - crossing.direction
		trench_traverse_crest = crossing.crest
		face(_trench_dir)
		stop_aiming()
		blind_fire = false
		bracing = false
		brace_at = Vector3.INF
		crouch_target = 0.0
		_planar_velocity = Vector3.ZERO
		velocity = Vector3.ZERO
		return true

	if not entering and TRENCH_CLIMB.wait(self, crossing):
		return false


	var local: = global_transform.basis.inverse()\
	* Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)
	_trench_loco0 = Vector2(local.x, - local.z)
	_trench_gait0 = clampf((Vector2(local.x, local.z).length() - WALK_SPEED * 0.5)
		/ (RUN_SPEED - WALK_SPEED * 0.5), 0.0, 1.0)


	if entering and TRENCH_DROP.wait(self, crossing):
		return false
	trench_traverse = TrenchTraverse.JUMP_IN if entering else TrenchTraverse.CLIMB_OUT
	trench_traverse_phase = 0.0
	_trench_t = 0.0
	_trench_from = global_position
	_trench_to = crossing.inside if entering else crossing.outside
	_trench_dir = crossing.direction
	trench_traverse_crest = crossing.crest
	face(_trench_dir)
	stop_aiming()
	blind_fire = false
	bracing = false
	brace_at = Vector3.INF
	crouch_target = 0.0
	_planar_velocity = Vector3.ZERO
	velocity = Vector3.ZERO
	TRENCH_CLIMB.begin(self, crossing)
	return true















static var net_bars: = 0



static var net_end_on: = not UserArgs.args.has("--oldnetend")
static var net_ends: = 0
var _net_end_t: = -1000000000.0
const NET_BAR_REPLAN: = 0.75
var _net_bar_t: = -1000000000.0


static var net_log: = UserArgs.args.has("--netlog")


func _net_barred(tgt: Vector3, crossing: Dictionary) -> bool:
	if not TickCrew.phase or TickCrew.tally(&"Soldier.net_bars"):
		net_bars += 1
	if net_log:
		print("[netbar] %s team %d at %s -> waypoint %s (%d/%d), %s, crest %s, brain state %s" % [
			name, team, global_position.snapped(Vector3.ONE * 0.1), tgt.snapped(Vector3.ONE * 0.1), 
			path_index, path.size(), "in" if crossing.get("entering", false) else "out", 
			(crossing.get("crest", Vector3.ZERO) as Vector3).snapped(Vector3.ONE * 0.1), 
			str(brain.state) if brain != null and is_instance_valid(brain) else "-"])
	_planar_velocity = Vector3.ZERO
	velocity = Vector3.ZERO
	var now: = float(SimClock.ms()) * 0.001






	if net_end_on and bool(crossing.get("entering", false)) and now - _net_end_t > NET_BAR_REPLAN\
	and game != null and game.trench != null and game.trench.runs != null:
		_net_end_t = now
		var way: Vector3 = game.trench.runs.open_way_in(global_position, tgt)
		if way != Vector3.INF:
			path.insert(path_index, way)
			if not TickCrew.phase or TickCrew.tally(&"Soldier.net_ends"):
				net_ends += 1
			return true
	if brain != null and is_instance_valid(brain) and now - _net_bar_t > NET_BAR_REPLAN:
		_net_bar_t = now
		var serial: = route_serial
		brain.route_blocked()
		if route_serial != serial:
			return true
	halt()
	return true






func _advance_trench_traverse(delta: float) -> bool:
	if not traversing_trench():
		return false
	var duration: = (TRENCH_DROP.length() if TRENCH_DROP.on() else TRENCH_JUMP_TIME)\
	if trench_traverse == TrenchTraverse.JUMP_IN else TRENCH_CLIMB.time(self)
	_trench_t = minf(_trench_t + delta, duration)
	var u: = clampf(_trench_t / duration, 0.0, 1.0)
	trench_traverse_phase = u
	desired_facing = _trench_dir
	_planar_velocity = Vector3.ZERO
	velocity = Vector3.ZERO

	if trench_traverse == TrenchTraverse.CLIMB_DOWN:


		global_position = trench_path_point(false, _trench_to, _trench_from, 
			trench_traverse_crest, _trench_dir, 1.0 - u)
	else:
		global_position = trench_path_point(trench_traverse == TrenchTraverse.JUMP_IN, 
			_trench_from, _trench_to, trench_traverse_crest, _trench_dir, u)


	if TRENCH_CLIMB.on(self):
		global_position = TRENCH_CLIMB.capsule(self, _trench_t)
	if u < 1.0:
		return true
	global_position = _trench_to
	if trench_traverse == TrenchTraverse.CLIMB_DOWN and is_instance_valid(drag_target):
		_pull_in()
	trench_traverse = TrenchTraverse.NONE
	trench_traverse_phase = 0.0
	trench_traverse_crest = Vector3.INF
	_trench_t = 0.0
	return true











static func trench_path_point(jumping: bool, from: Vector3, to: Vector3, 
		crest: Vector3, dir: Vector3, u: float) -> Vector3:
	if jumping:

		if TRENCH_DROP.on():
			return TRENCH_DROP.path_point(from, to, crest, dir, u)
		var p: = from.lerp(to, u)


		p.y = lerpf(from.y, to.y, u) + sin(u * PI) * 0.96
		return p
	var p2: = from



	var grip_feet_y: = - TrenchNet.DEPTH + 0.12
	if u < 0.42:

		var q: = u / 0.42
		p2 = from.lerp(crest - dir * 0.18, q)
		p2.y = lerpf(from.y, grip_feet_y, q * q * (3.0 - 2.0 * q))
	elif u < 0.72:

		var q2: = (u - 0.42) / 0.3
		p2 = (crest - dir * 0.18).lerp(crest + dir * 0.16, q2)
		p2.y = lerpf(grip_feet_y, 0.18, q2 * q2 * (3.0 - 2.0 * q2))
	else:

		var q3: = (u - 0.72) / 0.28
		p2 = (crest + dir * 0.16).lerp(to, q3)
		p2.y = lerpf(0.18, to.y, q3)
	return p2




func traversing_ladder() -> bool:
	return ladder != Ladder.NONE



func _begin_ladder(tgt: Vector3) -> bool:
	if ladder != Ladder.NONE or absf(tgt.y - global_position.y) < 2.0:
		return false
	if game == null or not game.has_method("ladder_for"):
		return false
	var leg: Dictionary = game.ladder_for(global_position, tgt)
	if leg.is_empty():
		return false
	var t = leg.tower
	_lad_tower = t
	_lad_up = leg.up
	_lad_foot = t.ladder_foot()
	_lad_top = t.ladder_top()
	_lad_head = t.ladder_head()
	ladder_line = t.ladder_line()
	_lad_dir = ladder_line.toward
	_lad_from = global_position
	_lad_t = 0.0
	_lad_peek = float(t.get("ladder_peek")) if leg.up and t.get("ladder_peek") != null else 0.0
	_lad_dur = LADDER_APPROACH + _ladder_climb_time() + _lad_peek + LADDER_STEP_TIME



	if not _lad_up and HatchClimb.on and t is TunnelEntrance and _hatch_breach_ok(t):
		hatch_breach = t
		HatchClimb.begin(self, t, true)
		print("[tunnel] %s tosses a grenade down %s's hatch at %v before going in" % [
			Game.TEAM_NAME[team % Game.TEAM_NAME.size()], 
			Game.TEAM_NAME[int(t.team) % Game.TEAM_NAME.size()], (t.global_position as Vector3).round()])
		face( - _lad_dir)
		stop_aiming()
		blind_fire = false
		bracing = false
		brace_at = Vector3.INF
		_planar_velocity = Vector3.ZERO
		velocity = Vector3.ZERO
		return true

	if not _lad_up and not HatchClimb.on and _hatch_drill(t):
		_hatch_nade_t = _clock_s()



	ladder = Ladder.WAIT
	if _rungs_free(t) and t.claim_ladder(self):


		if t is TunnelEntrance and HatchClimb.on:
			HatchClimb.begin(self, t)
		else:
			ladder = Ladder.UP if _lad_up else Ladder.DOWN
	face(_lad_dir)
	stop_aiming()
	blind_fire = false
	bracing = false
	brace_at = Vector3.INF
	crouch_target = 0.0
	_planar_velocity = Vector3.ZERO
	velocity = Vector3.ZERO
	return true


func _ladder_climb_time() -> float:
	return absf(_lad_top.y - _lad_foot.y) / LADDER_RATE




func ladder_going_up() -> bool:
	return _lad_up


static func _clock_s() -> float:
	return float(SimClock.ms()) * 0.001






func _hatch_breach_ok(t: Node) -> bool:
	if not hatch_nade_on or not (t is TunnelEntrance) or int(t.team) == team\
	or grenades <= 0 or throwing or game == null:
		return false
	if t.has_method("ladder_busy") and t.ladder_busy():
		return false
	if _nade_going_down(t):
		return false
	var foot: Vector3 = t.ladder_foot()
	for s in game.near(foot, HATCH_NADE_FRIEND_R + 1.0):
		if s == null or not is_instance_valid(s) or s.dead or s.team != team or not s.below:
			continue
		if Vector2(s.global_position.x - foot.x, s.global_position.z - foot.z).length() < HATCH_NADE_FRIEND_R:
			return false
	return true





func hatch_toss(t: TunnelEntrance, from: Vector3) -> void :
	if game == null or grenades <= 0 or t == null or not is_instance_valid(t):
		return
	give_away()
	grenades -= 1
	hatch_nades += 1
	var g: = Grenade.new()
	game.add_child(g)
	g.hatch = t
	_hatch_nade = g
	_hatch_nade_t = _clock_s()
	var hole: Vector3 = t.global_position
	var out: = Vector3(hole.x - from.x, 0.0, hole.z - from.z)
	g.launch(game, self, team, from, out * 1.6 + Vector3.UP * 0.9)
	t.breach_at(Grenade.FUSE + 0.5)






func _hatch_drill(t: Node) -> bool:
	if not hatch_nade_on or not (t is TunnelEntrance) or int(t.team) == team\
	or grenades <= 0 or throwing or game == null:
		return false
	if t.has_method("ladder_busy") and t.ladder_busy():
		return false
	var foot: Vector3 = t.ladder_foot()
	if _nade_going_down(t):
		return false
	for s in game.near(foot, HATCH_NADE_FRIEND_R + 1.0):
		if s == null or not is_instance_valid(s) or s.dead or s.team != team or not s.below:
			continue
		if Vector2(s.global_position.x - foot.x, s.global_position.z - foot.z).length() < HATCH_NADE_FRIEND_R:
			return false



	var hole: Vector3 = t.global_position
	throw_hatch = t
	if not start_throw(hole):
		throw_hatch = null
		return false
	hatch_nades += 1
	print("[tunnel] %s tosses a grenade down %s's hatch at %v before going in" % [
		Game.TEAM_NAME[team % Game.TEAM_NAME.size()], 
		Game.TEAM_NAME[int(t.team) % Game.TEAM_NAME.size()], hole.round()])
	return true





func _rungs_free(t: Node) -> bool:
	if throwing:
		return false
	if _hatch_nade != null:
		if is_instance_valid(_hatch_nade) and _hatch_nade.get("live") == true\
		and _clock_s() - _hatch_nade_t < HATCH_NADE_HOLD:
			return false
		_hatch_nade = null
	if not _lad_up and game != null and t is TunnelEntrance and _nade_going_down(t):
		return false
	return true







func _nade_going_down(t: Node) -> bool:
	var foot: Vector3 = t.ladder_foot()
	for g in game.grenades:
		if g != null and is_instance_valid(g) and g.live\
		and (g.global_position.distance_to(foot) < HATCH_NADE_FOOT_R or g.get("hatch") == t):
			return true
	for s in game.near(t.global_position, 6.0):
		if s == null or not is_instance_valid(s) or s == self or s.dead:
			continue

		if s.hatch_breach == t:
			return true
		if s.throwing and s.throw_hatch == t:
			return true
	return false




func _ladder_ahead_y() -> float:
	if _lad_tower == null or not is_instance_valid(_lad_tower)\
	or not _lad_tower.has_method("ladder_ahead_y"):
		return INF
	return float(_lad_tower.ladder_ahead_y(self))



func ladder_progress() -> float:
	if ladder == Ladder.NONE or ladder == Ladder.WAIT or _lad_dur <= 0.0:
		return 0.0
	return _lad_t / _lad_dur







func _advance_ladder(delta: float) -> bool:
	if ladder == Ladder.NONE:
		return false
	if dead or downed or blast_helpless():
		_end_ladder()
		return false
	desired_facing = _lad_dir
	_planar_velocity = Vector3.ZERO
	velocity = Vector3.ZERO
	if HatchClimb.on and _lad_tower is TunnelEntrance and is_instance_valid(_lad_tower):
		return HatchClimb.advance(self, _lad_tower, delta)
	if ladder == Ladder.WAIT:

		if _lad_tower == null or not is_instance_valid(_lad_tower)\
		or not _lad_tower.built or _lad_tower.fallen:
			_end_ladder()
			return false
		if _rungs_free(_lad_tower) and _lad_tower.claim_ladder(self):
			ladder = Ladder.UP if _lad_up else Ladder.DOWN
			_lad_from = global_position
			_lad_t = 0.0
		else:
			if not is_on_floor():
				velocity.y -= 18.0 * delta
			move_and_slide()
			ladder_phase = 0.0
			return true



	var ahead_y: = _ladder_ahead_y()
	if ahead_y != INF:
		var gap: float = (global_position.y - ahead_y) if ladder == Ladder.DOWN\
		else (ahead_y - global_position.y)
		if gap < TunnelEntrance.LADDER_GAP:
			delta = 0.0
	_lad_t = minf(_lad_t + delta, _lad_dur)
	var climb: = _ladder_climb_time()
	var over: = _lad_top + Vector3.UP * 0.06
	var p: = global_position
	var t: = _lad_t
	if ladder == Ladder.UP:
		if t < LADDER_APPROACH:
			p = _lad_from.lerp(_lad_foot, t / LADDER_APPROACH)
			ladder_phase = 0.0
		elif t < LADDER_APPROACH + climb + _lad_peek:


			var tc: = t - LADDER_APPROACH
			var peek_y: = _lad_head.y - LADDER_PEEK_EYES
			var at_peek: = clampf((peek_y - _lad_foot.y) / maxf(over.y - _lad_foot.y, 0.01), 0.0, 1.0) * climb
			if _lad_peek > 0.0 and tc > at_peek:
				tc = at_peek if tc < at_peek + _lad_peek else tc - _lad_peek
			var q: = tc / maxf(climb, 0.01)
			p = _lad_foot
			p.y = lerpf(_lad_foot.y, over.y, q)
			ladder_phase = (p.y - _lad_foot.y) / 0.3
		else:
			var q2: = clampf((t - LADDER_APPROACH - climb - _lad_peek) / LADDER_STEP_TIME, 0.0, 1.0)
			p = over.lerp(_lad_head, q2 * q2 * (3.0 - 2.0 * q2))
			ladder_phase = (over.y - _lad_foot.y) / 0.3
	else:
		if t < LADDER_STEP_TIME:
			var q3: = t / LADDER_STEP_TIME
			p = _lad_from.lerp(over, q3 * q3 * (3.0 - 2.0 * q3))
			ladder_phase = (over.y - _lad_foot.y) / 0.3
		elif t < LADDER_STEP_TIME + climb:
			var q4: = (t - LADDER_STEP_TIME) / maxf(climb, 0.01)
			p = _lad_foot
			p.y = lerpf(over.y, _lad_foot.y, q4)
			ladder_phase = (p.y - _lad_foot.y) / 0.3
		else:
			var q5: = clampf((t - LADDER_STEP_TIME - climb) / LADDER_APPROACH, 0.0, 1.0)
			p = _lad_foot.lerp(_lad_foot - _lad_dir * 0.35, q5)
			ladder_phase = 0.0
	global_position = p
	if t < _lad_dur:
		return true
	global_position = _lad_head if ladder == Ladder.UP else _lad_foot - _lad_dir * 0.35
	_end_ladder()
	return true


func _end_ladder() -> void :
	if _lad_tower != null and is_instance_valid(_lad_tower):
		_lad_tower.release_ladder(self)
	_lad_tower = null
	ladder = Ladder.NONE
	ladder_phase = 0.0
	ladder_line = {}
	_lad_t = 0.0


	set_below(global_position.y < TunnelNet.BELOW_Y)
	_hatch_shut_asked = false
	hatch_breach = null
	if _hatch_mask != 0:


		_hatch_mask = 0
		_apply_layer(self, TunnelNet.LAYER if below else 1)
		HELMET_OFF.restore_layer(self)
		if carried_crate != null and is_instance_valid(carried_crate):
			_apply_layer(carried_crate, TunnelNet.LAYER if below else 1)











var below: = false














var concealed: = false



var spot_r: = 15.0


var gave_away: = false



var seen_t: = -1000000000.0




func give_away() -> void :
	concealed = false
	gave_away = true






func hidden_from(at: Vector3) -> bool:
	return concealed and at.distance_squared_to(global_position) > spot_r * spot_r







func hidden_from_above(at: Vector3) -> bool:
	if game == null:
		return false
	var tr = game.get("trench")
	return tr != null and tr.hides_from_above(global_position, at)
var _torch: SpotLight3D = null

const TORCH_COL: = Color(1.0, 0.93, 0.8)
const TORCH_ENERGY: = 3.4
const TORCH_RANGE: = 9.5
const TORCH_ANGLE: = 30.0


func set_below(b: bool) -> void :
	if b == below:
		return
	below = b
	var layer: int = TunnelNet.LAYER if b else 1
	_apply_layer(self, layer)

	HELMET_OFF.restore_layer(self)
	if carried_crate != null and is_instance_valid(carried_crate):
		_apply_layer(carried_crate, layer)
	if brain != null and is_instance_valid(brain) and brain.has_method("set_below"):
		brain.set_below(b)
	if b and _torch == null:
		_torch = SpotLight3D.new()
		_torch.name = "Torch"

		_torch.set_script(TunnelNet.DOUSED)
		_torch.light_color = TORCH_COL
		_torch.light_energy = TORCH_ENERGY
		_torch.spot_range = TORCH_RANGE
		_torch.spot_angle = TORCH_ANGLE
		_torch.spot_attenuation = 1.1
		_torch.shadow_enabled = false
		_torch.light_cull_mask = TunnelNet.LAYER
		_torch.layers = TunnelNet.LAYER
		_torch.position = Vector3(0.12, 1.28, -0.1)
		_torch.rotation_degrees = Vector3(-9.0, 0.0, 0.0)
		add_child(_torch)
	set_torch_view(game != null and bool(game.get("view_below")))



func set_torch_view(view_below: bool) -> void :
	if _torch != null:
		_torch.visible = below and view_below




















static func _apply_layer(n: Node, layer: int) -> void :
	if n is VisualInstance3D and not (n is Light3D):
		var vi: = n as VisualInstance3D
		if vi.layers != layer:
			var rid: = vi.get_instance()
			RenderingServer.instance_set_visible(rid, false)
			vi.layers = layer
			RenderingServer.instance_set_visible(rid, vi.is_visible_in_tree())
	for c in n.get_children():
		_apply_layer(c, layer)







static var dive_takes_on: = true



func diving() -> bool:
	return dive_clip != null


static var _dive_clips: = {}

static func dive_clips() -> Dictionary:
	if _dive_clips.is_empty():
		_dive_clips = DiveAnim.build()
	return _dive_clips








func begin_dive(dir: Vector3, dodge: = false) -> bool:
	if not dive_takes_on or dive_clip != null or _dive_cool > 0.0:
		return false


	if dead or downed or in_melee or vaulting() or carrier != null\
	or throwing or firing_rpg or cover_entry_active()\
	or (traversing_trench() or traversing_ladder()) or weapon_mounted()\
	or (prone != null and prone.active()):
		return false
	var flat: = Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() < 0.01:
		return false
	flat = flat.normalized()




	var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
	var clips: = dive_clips()
	var running: = speed >= DiveAnim.RUN_AT
	var bucket: = DiveAnim.BUCKET_RUN if running else DiveAnim.BUCKET_STAND
	var wheel: = DiveAnim.wheel(running)
	if wheel.is_empty():
		return false
	var clip: DiveAnim.Clip = clips.get(wheel[_dive_seq[bucket] %wheel.size()], null)
	if clip == null:
		return false



	var dive_face: = flat
	if DiveTake.has_takes() and prone != null and ProneAnim.ready():
		var fwd_now: = - global_transform.basis.z
		fwd_now.y = 0.0
		if fwd_now.length_squared() > 0.0001:
			var dkey: = DiveTake.pick(fwd_now.normalized().signed_angle_to(flat, Vector3.UP))
			var dclip: DiveAnim.Clip = clips.get(dkey, null)
			if dclip != null:
				clip = dclip
				dive_face = flat.rotated(Vector3.UP, - DiveTake.travel_yaw(dkey))





	var to: = global_position + flat * clip.carry_m
	if game != null and game.map != null\
	and not game.map.walk_clear(global_position, to):
		return false










	if not dodge:
		_dive_offer += 1
		if DIVE_DECLINE_AT.has(_dive_offer % DIVE_WHEEL):
			_dive_cool = DIVE_DECLINE_LOCK
			return false

	dive_clip = clip
	dive_phase = 0.0
	dive_weight = 0.0
	_dive_t = 0.0


	_dive_len = clip.play_time
	_dive_from = global_position
	_dive_tick = _tick_n
	_dive_dir = flat
	_dive_marked = false
	_dive_cool = DIVE_COOL
	_dive_seq[bucket] += 1
	dives += 1
	desired_facing = dive_face
	stop_aiming()
	blind_fire = false
	halt()
	return true



func _advance_dive(delta: float) -> bool:
	_dive_cool = maxf(0.0, _dive_cool - delta)
	if dive_clip == null:
		return false



	if dead or downed or knock_t > 0.0 or in_melee or carrier != null:
		_dive_cut_fade()
		_end_dive()
		return false


	if dive_stale_on and _tick_n - _dive_tick > DIVE_STALE_TICKS:
		_dive_cut_fade()
		_end_dive()
		return false
	_dive_tick = _tick_n

	if dive_fade_on and _anim_on and _pose != null and not _pose.snapshot_fading():
		_pose.keep_snapshot_fresh()

	_dive_t += delta
	var u: = clampf(_dive_t / maxf(_dive_len, 0.01), 0.0, 1.0)
	dive_phase = u



	var ramp: = minf(DIVE_RAMP_T / maxf(_dive_len, 0.01), DIVE_RAMP_MAX)
	var up: = clampf(u / ramp, 0.0, 1.0)
	var down: = clampf((1.0 - u) / ramp, 0.0, 1.0)


	if DiveTake.is_dir(dive_clip.key):
		down = 1.0
	var w: = minf(up, down)





	dive_weight = w * w * w * (w * (w * 6.0 - 15.0) + 10.0)



	var want: = _dive_from + _dive_dir * (dive_clip.carry_m * dive_clip.travel_at(u))
	var step: = want - global_position
	step.y = 0.0
	var dive_v: = step / maxf(delta, 0.001)


	if dive_stale_on:
		var dive_cap: = maxf(DIVE_CATCH_K * dive_clip.carry_m / maxf(_dive_len, 0.01), RUN_SPEED * 1.5)
		if dive_v.length() > dive_cap:
			dive_v = dive_v.normalized() * dive_cap
	velocity.x = dive_v.x
	velocity.z = dive_v.z
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()




















	var want_v: = _dive_dir * (dive_clip.carry_m
		* (dive_clip.travel_at(minf(u + 0.06, 1.0)) - dive_clip.travel_at(u))
		/ 0.06 / maxf(_dive_len, 0.01))
	_planar_velocity = _planar_velocity.move_toward(want_v, ACCEL * delta)

	if not _dive_marked and u >= dive_clip.ground_phase:
		_dive_marked = true
		if game != null and game.has_method("spawn_dust"):
			game.spawn_dust(global_position, _dive_dir, 3, 0.62)
		_mark_ground(_dive_dir, true)

	if u < 1.0:
		return true

	if DiveTake.is_dir(dive_clip.key):
		DiveTake.land(self)
		return false
	_end_dive()
	return false






static var dive_fade_on: = not UserArgs.args.has("--olddivecut")
const DIVE_CUT_FADE: = 0.25


func _dive_cut_fade() -> void :
	if dive_fade_on and dive_weight > 0.05 and _anim_on and _pose != null and _pose.snap_fresh()\
	and not _pose.snapshot_fading():
		_pose.start_snapshot_fade(DIVE_CUT_FADE, false, true, false)


func _end_dive() -> void :
	dive_clip = null
	dive_weight = 0.0
	dive_phase = 0.0
	_dive_marked = false
	_dive_dodge = false
















func begin_dodge(drone_at: Vector3, drone_vel: Vector3) -> bool:
	var off: = Vector3(global_position.x - drone_at.x, 0.0, global_position.z - drone_at.z)
	var track: = Vector3(drone_vel.x, 0.0, drone_vel.z)
	if track.length_squared() < 0.25:
		track = off
	if track.length_squared() < 0.0001:
		track = - global_transform.basis.z
	track.y = 0.0
	track = track.normalized()
	var side: = Vector3.UP.cross(track).normalized()
	var sgn: = signf(off.dot(side))
	if absf(off.dot(side)) < 0.3:
		sgn = 1.0 if randf() < 0.5 else -1.0
	var ways: Array[Vector3] = [side * sgn, - side * sgn, 
		(side * sgn - track * 0.6).normalized(), ( - side * sgn - track * 0.6).normalized(), 
		track, - track]
	for d in ways:
		if begin_dive(d, true):
			_dive_dodge = true
			if not TickCrew.phase or TickCrew.tally(&"Soldier.drone_dodges"):
				drone_dodges += 1
			return true
	return false




func dodging() -> bool:
	return dive_clip != null and _dive_dodge



func dodge_from() -> Vector3:
	return _dive_from







func vaulting() -> bool:
	return vault_state == Vault.CROSS





func vault_committed() -> bool:
	return vault_state != Vault.NONE


func cancel_vault() -> void :
	if vault_state == Vault.NONE:
		return
	vault_state = Vault.NONE
	vault_phase = 0.0
	vault_plant = Vector3.INF
	vault_hand = -1
	vault_deep = 0.0
	_vault_clip = null
	_vault_goal = -1
	_vault_goal_at = Vector3.INF
	_vault_box = -1
	_vault_log = {}
	_vault_t = 0.0
	_vault_approach_t = 0.0











func _may_vault() -> bool:
	if dead or downed or carrier != null or not is_on_floor():
		return false
	if reloading or throwing or firing_rpg or salvaging or digging\
	or mortar_loading or crate_drill or seated or crawling or mounting_weapon:
		return false
	if blast_state != Blast.NONE or shot_fall != ShotFall.NONE:
		return false
	if (traversing_trench() or traversing_ladder()) or cover_entry != CoverEntry.NONE:
		return false
	if carried_crate != null or drag_target != null or heal_target != null:
		return false

	if stretcher_role != StretcherRole.NONE or evac_job != null:
		return false
	if stagger > 0.18 or game == null or game.arena == null:
		return false
	return true












func _probe_vault() -> void :
	if not vault_enabled or _vault_cool > 0.0 or not _may_vault():
		return
	if path_index >= path.size():
		return
	var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()

	var start: = _vault_start if Arena.window_vault_on and _vault_start != Vector3.INF\
	and _flat_distance(global_position, _vault_start) < VAULT_START_R else Vector3.INF
	if speed < VAULT_MIN_SPEED and start == Vector3.INF:
		return
	var back: = _flat_distance(global_position, start) if start != Vector3.INF else 0.0
	var last: = path.size() - 1
	var top: = mini(path_index + VAULT_LOOKAHEAD, last)


	top = FobHouse.vault_top(path, path_index, top)
	if top < path_index:
		return


	var routed: = PackedFloat32Array()
	routed.resize(top - path_index + 1)
	var walked: = _flat_distance(global_position, path[path_index])
	routed[0] = walked
	for k in range(path_index + 1, top + 1):
		walked += _flat_distance(path[k - 1], path[k])
		routed[k - path_index] = walked
	for k in range(top, path_index - 1, -1):
		var goal: Vector3 = path[k]
		var detour: float = routed[k - path_index]
		var cross: = {}
		if speed >= VAULT_MIN_SPEED:
			cross = _vault_over(global_position, goal, detour)




		if cross.is_empty() and start != Vector3.INF and (back > 0.2 or speed < VAULT_MIN_SPEED):
			cross = _vault_over(start, goal, detour + back)
			if not cross.is_empty() and _flat_distance(start, cross.takeoff) > VAULT_START_R:
				cross = {}
		if cross.is_empty():
			continue
		var takeoff: Vector3 = cross.takeoff
		var reach: = _flat_distance(global_position, takeoff)
		if reach > VAULT_APPROACH_MAX:
			continue







		var ex: Vector3 = cross.exit
		if not OLD_VAULT_ROOM and (BlockRoute.block_over(game, takeoff) != null or BlockRoute.block_over(game, ex) != null)\
		and not (_vault_air_over(Vector3(takeoff.x, global_position.y, takeoff.z))\
		and _vault_air_over(Vector3(ex.x, global_position.y, ex.z))):
			if not TickCrew.phase or TickCrew.tally(&"Soldier.vault_room_refusals"):
				vault_room_refusals += 1
			continue
		_arm_vault(cross, k)
		return



static var OLD_VAULT_ROOM: = UserArgs.args.has("--oldvaultroom")

static var vault_room_refusals: = 0
static var vault_approach_timeouts: = 0

const VAULT_ROOM_H: = 1.9




func _vault_air_over(p: Vector3) -> bool:
	if not is_inside_tree():
		return true
	var from: = Vector3(p.x, p.y + 0.25, p.z)
	var q: = PhysicsRayQueryParameters3D.create(from, Vector3(p.x, p.y + VAULT_ROOM_H, p.z), BODY_MASK)
	q.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()




func _vault_over(from: Vector3, goal: Vector3, detour: float) -> Dictionary:
	var straight: = _flat_distance(from, goal)
	if straight < 1.2 or straight > VAULT_LOOK:
		return {}
	if detour < straight * VAULT_DETOUR or detour - straight < VAULT_DETOUR_MIN:
		return {}




	if game.has_method("pit_crossed") and game.pit_crossed(from, goal, 0.3):
		return {}
	return game.arena.vault_crossing(from, goal, 
		TacticalMap.SOLDIER_RADIUS * 0.88, VAULT_MAX_DEPTH, VAULT_STANDOFF)








static var _ride_clips: = {}

static func ride_clips() -> Dictionary:
	if _ride_clips.is_empty():
		_ride_clips = RideAnim.build()
	return _ride_clips









static func _carry_wanted() -> bool:
	return carry_share > 0.0 and randf() < carry_share





static var _rise_clips: = {}

static func rise_clips() -> Dictionary:
	if _rise_clips.is_empty():
		_rise_clips = RiseAnim.build()
	return _rise_clips





static var rise_takes: = true







static var _rescue_clips: = {}

static func rescue_clips() -> Dictionary:
	if _rescue_clips.is_empty():
		_rescue_clips = RescueAnim.build()
	return _rescue_clips






static var rescue_takes: = true













const GRIP_TIME: = 1.05




const GRIP_HANDS_FROM: = 0.34




const RESCUE_FADE: = 6.2



const HAUL_RATE_MIN: = 0.3
const HAUL_RATE_MAX: = 1.55



var _grip_t: = INF
var _rescue_clip = null
var _heal_clip = null




var _rescue_phase: = 0.0
var _rescue_take: = 0.0






var _heal_take_t: = 0.0
var _heal_take: = 0.0






const HEAL_DRESS_RATE: = 0.34









static var _vault_clips: = {}


static func vault_clips() -> Dictionary:
	if _vault_clips.is_empty():
		_vault_clips = VaultAnim.build()
	return _vault_clips











func _arm_vault(cross: Dictionary, goal: int) -> void :
	var depth: = float(cross.depth)
	var clips: = vault_clips()
	vault_deep = 0.0 if depth <= VAULT_HOP_DEPTH else 1.0
	var clip: VaultAnim.Clip = clips.get("slide" if vault_deep > 0.5 else "hop")
	if clip == null:
		clip = clips.get("hop", clips.values()[0] if not clips.is_empty() else null)
	if clip == null:
		return
	_vault_clip = clip
	vault_state = Vault.APPROACH
	vault_phase = 0.0
	_vault_approach_t = 0.0
	_vault_goal = goal
	_vault_goal_at = path[goal]
	_vault_box = int(cross.box)
	_vault_log = cross.get("log", {})
	_vault_top = float(cross.top)
	_vault_dir = cross.dir
	_vault_len = clip.length / VAULT_RATE

	var stand: = _vault_standoffs(clip, depth)
	var entry: Vector3 = cross.entry
	var exit_at: Vector3 = cross.exit
	_vault_from = entry - _vault_dir * stand.x
	_vault_to = exit_at + _vault_dir * stand.y
	_vault_mid = (entry + exit_at) * 0.5
	_vault_span = depth
	_vault_from.y = global_position.y
	_vault_to.y = global_position.y
	_vault_mid.y = global_position.y


	VaultFinish.arm(self, clip)
	_vault_measure_lift(global_position.y)




	vault_hand = clip.plant_hand

	vault_plant = Vector3.INF





















func _vault_standoffs(clip: VaultAnim.Clip, depth: float) -> Vector2:
	var travel: = clip.travel_metres()
	var peak: = clampf(clip.peak_travel, 0.05, 0.95)
	return Vector2(
		clampf(travel * peak - depth * 0.5, VAULT_STANDOFF_MIN, VAULT_STANDOFF_MAX), 
		clampf(travel * (1.0 - peak) - depth * 0.5, VAULT_STANDOFF_MIN, VAULT_STANDOFF_MAX))

















func _vault_measure_lift(ground: float) -> void :
	if _vault_clip == null:
		_vault_extra = 0.0
		return
	_vault_extra = clampf(
		(_vault_top + VAULT_HIP_MARGIN) - (ground + _vault_clip.hips_peak), 
		0.0, VAULT_LIFT_MAX)






func _vault_still_wanted() -> bool:
	if not _may_vault():
		return false
	if _vault_goal < 0 or _vault_goal >= path.size():
		return false
	if path[_vault_goal].distance_squared_to(_vault_goal_at) > 0.04:
		return false

	if _vault_box < 0 and not _vault_log.is_empty() and game.arena != null\
	and game.arena.growth != null:
		return game.arena.growth.log_alive(_vault_log)
	if _vault_box < 0 or game.arena == null\
	or _vault_box >= game.arena.boxes.size():
		return false


	return not bool(game.arena.boxes[_vault_box].get("dead", false))





func _advance_vault(delta: float) -> bool:
	_vault_cool = maxf(0.0, _vault_cool - delta)
	match vault_state:
		Vault.NONE:
			_vault_probe_t -= delta
			if _vault_probe_t <= 0.0:
				_vault_probe_t = VAULT_PROBE_EVERY\
				* (0.8 + float(get_instance_id() % 13) / 13.0 * 0.4)
				_probe_vault()
			return false
		Vault.APPROACH:
			_vault_approach_t += delta
			if not _vault_still_wanted():
				cancel_vault()
				return false
			var gap: = _flat_distance(global_position, _vault_from)
			var speed: = Vector2(_planar_velocity.x, _planar_velocity.z).length()


			var at_mark: = gap <= speed * delta * 1.25 + VAULT_AT_MARK\
			or (gap < 0.6 and (_vault_from - global_position).dot(_vault_dir) <= 0.0)
			if at_mark:
				_begin_vault(speed)


				return _advance_vault(0.0)
			if _vault_approach_t > VAULT_APPROACH_LIMIT:
				cancel_vault()
				if not TickCrew.phase or TickCrew.tally(&"Soldier.vault_approach_timeouts"):
					vault_approach_timeouts += 1




			elif look_ahead_on and wall_press_t > VAULT_PRESS_GIVE_UP:
				cancel_vault()
				_vault_cool = VAULT_PRESS_COOL
				if not TickCrew.phase or TickCrew.tally(&"Soldier.vault_press_cancels"):
					vault_press_cancels += 1
			return false
		Vault.CROSS:
			return _advance_vault_cross(delta)
	return false


func _begin_vault(speed: float) -> void :
	vault_state = Vault.CROSS
	vault_phase = 0.0
	_vault_t = 0.0
	_vault_entry_speed = maxf(speed, VAULT_MIN_SPEED)



	var here: = global_position
	_vault_from = Vector3(here.x, here.y, here.z)
	_vault_to.y = here.y
	_vault_mid.y = here.y
	_vault_measure_lift(here.y)
	desired_facing = _vault_dir
	stop_aiming()
	blind_fire = false
	bracing = false
	brace_at = Vector3.INF
	mounting_weapon = false
	crouch_target = 0.0
	lean_target = 0.0
	style_blend = 0.0








func _vault_pose_weight() -> float:
	if vault_state != Vault.CROSS or _vault_clip == null or _vault_len <= 0.0:
		return 0.0

	if VaultFinish.for_clip(_vault_clip):
		return VaultFinish.weight(_vault_clip, vault_phase)
	var ramp: = clampf(VAULT_BLEND / _vault_len, 
		0.02, 0.32)
	var up: = clampf(vault_phase / ramp, 0.0, 1.0)
	var down: = clampf((1.0 - vault_phase) / ramp, 0.0, 1.0)
	var w: = minf(up, down)
	return w * w * (3.0 - 2.0 * w)













func _vault_point(u: float) -> Vector3:
	if _vault_clip == null:
		return _vault_from.lerp(_vault_to, u)
	var f: = _vault_clip.travel_at(u)
	var peak: float = clampf(_vault_clip.peak_travel, 0.05, 0.95)
	if f <= peak:
		return _vault_from.lerp(_vault_mid, f / peak)
	return _vault_mid.lerp(_vault_to, (f - peak) / (1.0 - peak))


func _advance_vault_cross(delta: float) -> bool:






	if dead or downed or blast_state != Blast.NONE or _vault_clip == null:
		cancel_vault()
		return false
	_vault_t = minf(_vault_t + delta, _vault_len)
	var u: = clampf(_vault_t / maxf(_vault_len, 0.001), 0.0, 1.0)
	vault_phase = u
	desired_facing = _vault_dir
	var before: = global_position
	var p: = _vault_point(u)



	p.y = lerpf(_vault_from.y, _vault_to.y, u)\
	+ _vault_extra * _vault_clip.lift_at(u)

	if VaultFinish.for_clip(_vault_clip):
		p = VaultFinish.place(self, u)
	global_position = p
	_catch_vault_plant(VaultFinish.hop_phase(_vault_clip, u))


	var moved: = p - before
	moved.y = 0.0
	_planar_velocity = moved / maxf(delta, 0.0001) if delta > 0.0001\
	else _vault_dir * _vault_entry_speed
	velocity = Vector3.ZERO
	if u < 1.0:
		return true
	_land_vault()
	return true




















func _catch_vault_plant(u: float) -> void :
	if vault_plant != Vector3.INF or vault_hand < 0 or _vault_clip == null:
		return






	if _vault_clip.plant_weight(u) < VAULT_PLANT_CATCH:
		return
	var wrist: Vector3 = _pose.hand_world[vault_hand]


	if wrist == Vector3.ZERO:
		wrist = global_position + _vault_dir * 0.3



	var flat: = Vector3(wrist.x, _vault_mid.y, wrist.z) - _vault_mid
	var reach: = maxf(_vault_span * 0.5 - 0.1, 0.02)
	var along: = clampf(flat.dot(_vault_dir), - reach, reach)
	var lateral: = flat - _vault_dir * flat.dot(_vault_dir)
	var on_top: = _vault_mid + lateral + _vault_dir * along
	vault_plant = Vector3(on_top.x, _vault_top, on_top.z)


func _land_vault() -> void :

	var finish_v: = VaultFinish.land_velocity(self)
	global_position = _vault_to




	_planar_velocity = _vault_dir * _vault_entry_speed
	if finish_v.is_finite():
		_planar_velocity = finish_v
	velocity.x = _planar_velocity.x
	velocity.z = _planar_velocity.z
	velocity.y = -1.0



	if _vault_goal >= 0 and _vault_goal < path.size():
		path_index = _vault_goal
	vaults_done += 1
	_vault_start = Vector3.INF
	if game != null and game.has_method("spawn_dust"):
		game.call("spawn_dust", global_position, - _vault_dir, 3, 0.55, 0.7)
	_vault_cool = VAULT_COOLDOWN
	_foot_acc = 0.0
	vault_state = Vault.NONE
	vault_phase = 0.0
	vault_plant = Vector3.INF
	vault_hand = -1
	vault_deep = 0.0
	_vault_clip = null
	_vault_goal = -1
	_vault_goal_at = Vector3.INF
	_vault_box = -1
	_vault_log = {}












const TRENCH_PASS: = preload("res://scripts/units/trench_pass.gd")
var trench_pass = null

var _tp_scan: = 0.0




var squeeze: = 0.0

const SQUEEZE_RATE: = 4.0


static var puppet_pass_walls: = 0
static var puppet_pass_bys: = 0
var _pass_drawn: = 0






var file_ahead = null







var pace_cap: = INF
var _pace_frame: = -10





var trench_run_until: = 0


func cap_pace(v: float) -> void :
	pace_cap = v
	_pace_frame = Engine.get_physics_frames()



func _pace_limit() -> float:
	var pc: = pace_cap if Engine.get_physics_frames() - _pace_frame <= 1 else INF


	if rifle_loco_body != null:
		pc = minf(pc, float(rifle_loco_body.pace_limit()))



	if crouch_body != null:
		pc = minf(pc, float(crouch_body.pace_limit()))
	if file_ahead != null:
		pc = minf(pc, TRENCH_PASS.file_cap(self))
	return pc




func _puppet_pass() -> void :
	if squeeze < 0.5:
		return
	if wall_back > 0.8 and _pass_drawn & 1 == 0:
		_pass_drawn |= 1
		puppet_pass_walls += 1
	elif wall_back < 0.3 and _pass_drawn & 2 == 0:
		_pass_drawn |= 2
		puppet_pass_bys += 1






func _separation() -> Vector3:
	var push: = Vector3.ZERO
	if game == null:
		return push
	for s: Soldier in game.near(global_position, 1.5):
		if s == self or s.dead:
			continue


		if s.below != below and not old_tunnel_push:
			continue


		if s == escort_touch or s.escort_touch == self:
			continue

		if s == hand_up_to or s.hand_up_to == self:
			continue


		if rope_to != null and (s == rope_to or s.rope_to == rope_to):
			continue
		var d: Vector3 = global_position - s.global_position
		d.y = 0.0
		var l: float = d.length()
		if l < 1.5 and l > 0.001:
			push += d / l * (1.5 - l) / 1.5
	if push.length_squared() < 1e-06 or game.map == null:
		return push


















	const REACH: = 0.75






	if below and not old_tunnel_push:
		var tn = game.get("tunnels")
		if tn != null and is_instance_valid(tn):
			var reach: = TacticalMap.SOLDIER_RADIUS



			var on: = Vector3(_route_dir.x, 0.0, _route_dir.z) * TunnelNet.CELL
			var runs_x: = absf(_route_dir.x) >= absf(_route_dir.z)
			if absf(push.x) > 0.001:
				var px: = global_position + Vector3(signf(push.x) * reach, 0.0, 0.0)
				if not tn.in_channel(px, 0.0) or ( not runs_x and not tn.in_channel(px + on, 0.0)):
					push.x = 0.0
			if absf(push.z) > 0.001:
				var pz: = global_position + Vector3(0.0, 0.0, signf(push.z) * reach)
				if not tn.in_channel(pz, 0.0) or (runs_x and not tn.in_channel(pz + on, 0.0)):
					push.z = 0.0
			return push
	if absf(push.x) > 0.001 and game.map.is_solid_world(
			global_position + Vector3(signf(push.x) * REACH, 0.0, 0.0)):
		push.x = 0.0
	if absf(push.z) > 0.001 and game.map.is_solid_world(
			global_position + Vector3(0.0, 0.0, signf(push.z) * REACH)):
		push.z = 0.0
	return push









func _hulls_near(delta: float) -> Array:
	_avoid_scan_t -= delta
	if _avoid_scan_t > 0.0:
		return _avoid_near


	var phase: = float(get_instance_id() % 13) / 13.0
	_avoid_scan_t = AVOID_RESCAN * (0.8 + phase * 0.4)
	_avoid_near = []
	var all = game.get("vehicles")
	if all == null:
		return _avoid_near
	var here: = global_position
	var slack: = RUN_SPEED * AVOID_RESCAN
	for v: Vehicle in all:
		if v == null or not is_instance_valid(v):
			continue



		if v.heli != null:
			continue
		var box: Vector3 = Vehicle.HULL[v.kind]
		var bound: = maxf(box.x, box.z) * 0.5 + HULL_AVOID + HULL_LOOK + slack
		if here.distance_squared_to(v.avoid_at) <= bound * bound:
			_avoid_near.append(v)
	return _avoid_near































func _hull_avoid(want: Vector3, delta: float) -> Vector3:
	if not hull_avoid or game == null or want == Vector3.ZERO:
		return Vector3.ZERO
	var hulls: = _hulls_near(delta)
	if hulls.is_empty():
		return Vector3.ZERO



	var heading: = Vector3(want.x, 0.0, want.z)
	if heading.length_squared() < 1e-06:
		return Vector3.ZERO
	heading = heading.normalized()
	var here: = global_position
	var push: = Vector3.ZERO









	var best_w: = 0.0
	var best_t: = Vector3.ZERO
	var best_id: = 0




	for hv in hulls:
		if not is_instance_valid(hv):
			continue
		var v: Vehicle = hv


		if hull_body != null and hull_body.own_way and hull_body.hull == v:
			continue


		if TrenchRuns.polish_on and here.y < -0.5 and v.global_position.y - here.y > 0.9\
		and game.get("trench") != null and game.trench.contains_point(here)\
		and not game.trench.contains_point(v.global_position):
			continue
		var box: Vector3 = Vehicle.HULL[v.kind]
		var hx: = box.x * 0.5 + HULL_AVOID
		var hz: = box.z * 0.5 + HULL_AVOID
		var local: Vector3 = v.avoid_inv * here




		var fx: = absf(local.x) / hx
		var fz: = absf(local.z) / hz
		var n: = Vector3.ZERO
		if fx > fz:
			n = Vector3(signf(local.x) if absf(local.x) > 0.01 else 1.0, 0.0, 0.0)
		else:
			n = Vector3(0.0, 0.0, signf(local.z) if absf(local.z) > 0.01 else 1.0)

		var ox: = hx - absf(local.x)
		var oz: = hz - absf(local.z)
		if ox > 0.0 and oz > 0.0:




			var deep: float = (ox if ox < oz else oz) / HULL_AVOID
			push += (v.avoid_basis * n).normalized()\
			* clampf(deep, 0.0, 1.0) * HULL_REPEL




		var want_local: Vector3 = v.avoid_inv.basis * heading
		var ahead: = local + want_local * HULL_LOOK
		if absf(ahead.x) >= hx or absf(ahead.z) >= hz:
			continue








		var block: = minf(1.0 - absf(ahead.x) / hx, 1.0 - absf(ahead.z) / hz)
		if block <= 0.0:
			continue
		var dx: = maxf(absf(local.x) - hx, 0.0)
		var dz: = maxf(absf(local.z) - hz, 0.0)
		var near: = clampf(1.0 - Vector2(dx, dz).length() / HULL_LOOK, 0.0, 1.0)
		var w: = near * block
		if w <= best_w:
			continue


		var t: = Vector3( - n.z, 0.0, n.x)
		var id: = v.get_instance_id()
		if _avoid_hull != id or _avoid_dir == Vector3.ZERO:













			var pick: float = t.dot(want_local)
			if absf(pick) < TIE:
				pick = t.dot(local)
			if absf(pick) < TIE:
				pick = 1.0 if (hash(get_instance_id()) % 2) == 0 else -1.0
			if pick < 0.0:
				t = - t
		var t_world: Vector3 = (v.avoid_basis * t).normalized()
		if _avoid_hull == id and _avoid_dir != Vector3.ZERO\
		and _avoid_dir.dot(t_world) < 0.0:



			t_world = - t_world
		best_w = w
		best_t = t_world
		best_id = id
	if best_id != 0:
		_avoid_hull = best_id
		_avoid_dir = best_t
		push += best_t * best_w * HULL_TANGENT
	if push == Vector3.ZERO:


		_avoid_hull = 0
		_avoid_dir = Vector3.ZERO
	return push

















func _advance_facing(delta: float, snap: = false) -> void :


	if prone != null and prone.phase != ProneBody.Phase.UP:
		_yaw_rate = 0.0
		return


	if rifle_loco_body != null and rifle_loco_body.holds_facing():
		_yaw_rate = 0.0
		return


	if crouch_body != null and crouch_body.holds_facing():
		_yaw_rate = 0.0
		return
	var f: = desired_facing
	f.y = 0.0
	if f.length_squared() < 0.0001:
		_yaw_rate = 0.0
		return
	f = f.normalized()
	var cur: = - global_transform.basis.z
	cur.y = 0.0
	if cur.length_squared() < 0.0001:
		return
	cur = cur.normalized()
	var ang: = cur.signed_angle_to(f, Vector3.UP)
	if absf(ang) < 0.0008:
		_yaw_rate = 0.0
		return
	if not snap:
		var sp: = Vector2(_planar_velocity.x, _planar_velocity.z).length()


		var r: = BodyTempo.yaw_step(ang, _yaw_rate, sp, delta, _tempo_alert(delta))\
		if BodyTempo.turn_on else HumanMotion.yaw_step(ang, _yaw_rate, sp, delta)
		_yaw_rate = r.y
		rotate_y(r.x)
		return





	if BodyTempo.joins_on and BodyTempo.turn_on:
		var rb: = BodyTempo.yaw_step(ang, _yaw_rate, 0.0, delta, 1.0)
		_yaw_rate = rb.y
		rotate_y(rb.x)
		return
	_yaw_rate = 0.0
	var eased: = ang * (1.0 - exp( - TURN_EASE * delta))
	var step: = clampf(eased, - TURN_RATE * delta, TURN_RATE * delta)
	rotate_y(step)





var _alert_w: = 0.0
const TEMPO_ALERT_RATE: = 3.0

func _tempo_alert(delta: float) -> float:
	var want: = 0.0
	var b: = brain as SoldierBrain
	if suppression > 0.12 or Vector2(_planar_velocity.x, _planar_velocity.z).length() > 2.2:
		want = 1.0
	elif b != null and (b.has_target() or b.cqb_at != Vector3.INF
			or b._now() - b._last_hurt_at < 4.0):
		want = 1.0
	_alert_w = move_toward(_alert_w, want, TEMPO_ALERT_RATE * delta)
	return _alert_w




















func _place_carried_crate() -> void :
	if carried_crate == null or not is_instance_valid(carried_crate):
		return



	carried_crate.visible = show_carried_crate and visible and not stowed()
	if carry_blend <= 0.01:
		return







	carried_crate.global_position = global_transform\
	* Vector3(0.0, CRATE_BACK_H - crouch_amount * 0.34, _crate_out)
	carried_crate.rotation = Vector3(0.0, rotation.y, 0.0)




func _process(_delta: float) -> void :
	if carrier != null and carried_crate != null:
		_place_carried_crate()











const RUN_STYLE_TAG: = ["TIGHT", "LOOSE", "1H-LOW", "1H-HIGH"]
func anim_debug() -> String:
	var stride: = 1
	if game != null and game.quality != null:
		stride = game.quality.pose_stride(game.soldier_px, _roster())
	return "%s %s\n%s+%s cad%.2f\n%s/walk%d\nph%d /%d%s" % [
		cls.tag(), RUN_STYLE_TAG[run_style % RUN_STYLE_TAG.size()], 
		_run_clip, _jog_clip if _jog_clip != "" else "-", _cadence, 
		_idle_clip, _walk_variant, _anim_phase, stride, 
		"" if _anim_on else " FROZEN"]



var _foot_acc: = 0.0
var _foot_side: = 1.0


















func _lay_prints(was: Vector3) -> void :
	if game == null or game.arena == null or game.arena.tracks == null:
		return



	if cover_entry_active():
		return




	if vaulting():
		return


	if not (net_on_floor if net_puppet else is_on_floor()):
		return
	var step: = Vector2(global_position.x - was.x, global_position.z - was.z).length()
	if step <= 0.0001:
		return
	_foot_acc += step
	if _foot_acc < TrackField.FOOT_STEP:
		return
	_foot_acc = 0.0
	_foot_side = - _foot_side




	var dir: = global_position - was

	if crew_ticked and TickCrew.phase:
		crew_out.append(_print_here.bind(global_position, dir))
		return
	_print_here(global_position, dir)




func _print_here(at: Vector3, dir: Vector3) -> void :
	game.arena.tracks.print_boot(at, dir, _foot_side)
	boot_prints += 1
	if at.y < -0.9 and at.y > TunnelNet.BELOW_Y:
		boot_prints_low += 1



	if not net_puppet:
		Blood.walked(self, at - Vector3(dir.x, 0.0, dir.z).normalized()
			* TrackField.FOOT_STEP, at)











static var puppet_prints_on: = not UserArgs.args.has("--nopuppetprints")


static var boot_prints: = 0
static var boot_prints_low: = 0

var _net_prev_pos: = Vector3.INF


func _puppet_prints() -> void :
	var was: = _net_prev_pos
	_net_prev_pos = global_position
	if was == Vector3.INF or dead or downed or revive_due or drown_t >= 0.0\
	or carrier != null or on_hull or in_melee or blast_state != Blast.NONE:
		return


	if Vector2(global_position.x - was.x, global_position.z - was.z).length_squared() > 4.0:
		return
	_lay_prints(was)
















func _scrape_ground() -> void :
	var here: = global_position
	var step: = Vector2(here.x - _scrape_at.x, here.z - _scrape_at.z).length()
	if _scrape_at == Vector3.INF:
		_scrape_at = here
		return
	if step < TrackField.BODY_STEP:
		return
	_scrape_at = here
	_mark_ground(_roll_dir, false)





func _mark_ground(dir: Vector3, land: bool) -> void :
	if game == null or game.arena == null or game.arena.tracks == null:
		return
	if not is_on_floor():
		return
	game.arena.tracks.print_body(global_position, dir, land)


func _mark_slide_ground(dir: Vector3, impact: = false) -> void :
	if game == null or game.arena == null or game.arena.tracks == null:
		return
	if not is_on_floor():
		return
	if game.arena.tracks.has_method("print_slide"):
		game.arena.tracks.print_slide(global_position, dir, _cover_entry_side, impact)
	else:
		game.arena.tracks.print_body(global_position, dir, false)





var _scrape_at: = Vector3.INF




const LOCO_EASE: = preload("res://scripts/units/loco_ease.gd")
var _loco_eased: = Vector2.INF




func _set_loco(v: Vector2) -> void :
	if push_dedupe and _loco_set_ok and v == _loco_set:
		return
	_loco_set = v
	_loco_set_ok = true
	_tree.set("parameters/loco/blend_position", v)


func _push_to_animation(delta: = 0.0, now: = false) -> void :


	if rig_posed and not now:
		return



	if not now and TumbleLand.enabled and not net_puppet and _fall != null\
	and (downed or dead or blast_state != Blast.NONE or tumble_land != null):
		TumbleLand.keep(self, delta)


	if not now and TumbleLand.enabled and body_fall != null:
		body_fall.hold_in_world()
	if delta <= 0.0:
		delta = get_physics_process_delta_time()



	if _anim_deferred and not now and _anim_on:
		_push_accum += delta
		_push_due = true
		return
	if not TickCrew.phase or TickCrew.tally(&"Soldier.push_count"):
		push_count += 1



	if not _anim_on:
		_pose_input_accum = 0.0
















		_foot_plant_snap = true
		return


	var snap: = _foot_plant_snap


	if snap or not _draw_ready:
		_draw_ready = true
		_crouch_draw = crouch_amount
		_crouch_draw_v = 0.0
		_lean_draw = lean_amount
		_lean_draw_v = 0.0
		_aim_draw_v = 0.0
		_kin_ready = false
		_kin_w = 0.0
		_kin_acc = Vector3.ZERO
		_loco_dir = Vector2.ZERO
		_loco_dir_v = 0.0
	if _foot_plant_on:
		_update_foot_plant(delta)
	else:
		_foot_plant_snap = false
	_update_bank_lift(delta, snap)



	if _crew_split:
		_crew_split = false
		_crew_push = true
		_crew_push_dt = delta
		_crew_snap = snap
		return
	_push_inputs(delta, snap)




func _push_inputs(delta: float, snap: bool) -> void :
	_pose_input_accum += delta












	var doll_ok: = is_instance_valid(_ragdoll)
	_pose.ragdoll_body = _ragdoll if doll_ok else null
	_pose.ragdoll = _ragdoll.weight if doll_ok and _ragdoll.active else 0.0
	_pose.rag_hold = rag_hold_weight()





	_pose.airborne = 1.0 if blast_state == Blast.FLIGHT\
	else move_toward(_pose.airborne, 0.0, delta / 0.3)
	_push_towed_upper()
	_push_wall_back(delta)
	_push_jam()
	_push_hand_up(delta)
	_push_rope(delta)
	if cover_body != null:
		cover_body.push(delta)

	if idle_body != null:
		idle_body.push(delta)

	if cqb_body != null:
		cqb_body.push_soldier()

	if run_cover != null:
		run_cover.push_soldier()

	if scoot_body != null:
		scoot_body.push(delta)

	if hurt_body != null:
		hurt_body.push(delta)

	if drag_body != null:
		drag_body.push()



	if _mass_motion() and game != null and game.soldier_px < 40.0\
	and not frame_posed\
	and (Engine.get_physics_frames() + _anim_phase) % 2 != 0:







		if not input_skip_fix_on or _pose_input_accum < INPUT_SKIP_MOST:
			return
	delta = _pose_input_accum
	_pose_input_accum = 0.0


	var take_w: = _crawl_take_w()
	var dmix: = downed_blend * (1.0 - take_w)
	if not push_dedupe or dmix != _dmix_set:
		_dmix_set = dmix
		_tree.set("parameters/dmix/blend_amount", dmix)
	if net_puppet:
		var tk: = take_w > 0.5
		if tk != _take_seen:
			_take_seen = tk
			if _pose != null and _pose.snap_fresh():
				_pose.start_snapshot_fade(CRAWL_TAKE_FADE)
		if crawling and downed and _pose != null and not _pose.snapshot_fading():
			_pose.request_snapshot()


		DiveTake.puppet_tick(self)



		if TumbleLand.enabled and _pose != null:
			var in_take: = _rise_clip != null
			if in_take:
				_pose.keep_snapshot_fresh()
			elif _rise_seen and (downed or dead) and _pose.snap_fresh():
				_pose.start_snapshot_fade(TumbleLand.TAKE_CUT_FADE, false, false, false, 
					SoldierPose.SNAP_SMOOTH)
			_rise_seen = in_take
	_push_prone(delta)


	_pose.ground_y = global_position.y





	var airborne: = blast_state == Blast.FLIGHT
	if _ring != null:
		_ring.visible = selected and not airborne
	if _contact:




		var want_contact: bool = not _full_game()\
		or (game.quality as Quality).contact_shadow()
		if _contact.visible != want_contact:
			_contact.visible = want_contact



		_set_contact_strength(0.0 if airborne
			else lerpf(CONTACT_STRENGTH, 0.1, downed_blend))
	_pose.downed = downed_blend * (1.0 - take_w)






	if TumbleLand.enabled and _pose != null:
		var drawn_down: bool = _pose.downed > 0.002
		if drawn_down and not _down_drawn:
			if _pose.snap_fresh() and not _pose.snapshot_fading():
				_pose.start_snapshot_fade(DOWN_SWITCH_FADE, true, true, true)
		elif not drawn_down and (downed or dead) and not rig_posed and take_w < 0.5:
			_pose.keep_snapshot_fresh()
		_down_drawn = drawn_down
	_pose.fall_crouch = fall_crouch

	_pose.drop_take = trench_traverse == TrenchTraverse.JUMP_IN and TRENCH_DROP.on()
	_pose.trench_traverse = _trench_pose_weight()
	_pose.trench_climb_out = trench_traverse == TrenchTraverse.CLIMB_OUT\
	or trench_traverse == TrenchTraverse.CLIMB_DOWN
	_pose.trench_phase = 1.0 - trench_traverse_phase\
	if trench_traverse == TrenchTraverse.CLIMB_DOWN else trench_traverse_phase
	_pose.trench_crest = trench_traverse_crest
	TRENCH_CLIMB.push(self, _pose)
	_pose.ladder = _ladder_pose_weight()
	_pose.ladder_phase = ladder_phase
	if not ladder_line.is_empty():
		_pose.ladder_at = ladder_line.at
		_pose.ladder_toward = ladder_line.toward
		_pose.ladder_across = ladder_line.across


		_pose.ladder_rim = float(ladder_line.rim) if ladder_line.has("rim") else INF




	_pose.slide = 1.0 if cover_entry_active() and cover_entry != CoverEntry.WALL\
	and cover_entry != CoverEntry.TAKE else 0.0
	_pose.slide_phase = _cover_entry_phase
	_pose.slide_side = _cover_entry_side


	_pose.slide_clip = _cover_entry_clip
	_pose.slide_take_phase = _cover_entry_take
	_pose.slide_take = _cover_slide_take_weight()




	_pose.melee_clip = _melee_clip
	_pose.melee_phase = _melee_phase
	_pose.melee_prev = _melee_prev
	_pose.melee_prev_phase = _melee_prev_phase
	_pose.melee_blend = _melee_blend
	_pose.melee = _melee_w
	_pose.melee_hold = _melee_hold
	_pose.melee_hand = _melee_hand




	var fighting: = _melee_clip != null
	if fighting != _had_melee_take:
		_had_melee_take = fighting
		if not fighting and not dead and not downed:
			_melee_regrip = 0.0
		if net_puppet and not dead:
			if fighting:
				_show_weapon(false)
				if MeleeAnim.rifle_melee_on and _pose.rifle_node != null\
				and is_instance_valid(_pose.rifle_node):
					_pose.rifle_node.visible = true
				_puppet_hold = -1
			else:
				if _knife != null and is_instance_valid(_knife):
					_knife.visible = false
				_show_weapon(true)


	if net_puppet and dead and fighting and _pose.rifle_node != null\
	and is_instance_valid(_pose.rifle_node) and _pose.rifle_node.visible:
		_show_weapon(false)
	if net_puppet and fighting and _melee_hold != _puppet_hold:
		_puppet_hold = _melee_hold
		melee_hold(_melee_hold, _melee_hand)
	if _melee_recover > 0.0 and downed and not dead and not in_melee and not net_puppet:
		_drop_melee_take()
	if _melee_regrip < 1.0:
		_melee_regrip = minf(1.0, _melee_regrip + delta / MELEE_REGRIP)
	_pose.melee_regrip = _melee_regrip * _melee_regrip * (3.0 - 2.0 * _melee_regrip)



	if _sur_w > 0.0 or _cuff_w > 0.0:
		var sc: = surrender_clips()
		_pose.surrender_clip = sc.get("raise")
		_pose.surrender_t = SurrenderAnim.raise_time(_sur_clock)
		_pose.surrender = _sur_w
		_pose.bound_clip = sc.get("bound")
		_pose.bound_t = SurrenderAnim.BOUND_AT
		_pose.bound = _cuff_w
	elif _pose.surrender > 0.0 or _pose.bound > 0.0:
		_pose.surrender = 0.0
		_pose.bound = 0.0












	ride_seat_blend = _approach(ride_seat_blend, 
		1.0 if ride_pose == Ride.SEAT and not downed and not dead else 0.0, 
		RIDE_SETTLE, delta)
	ride_kneel_blend = _approach(ride_kneel_blend, 
		1.0 if ride_pose == Ride.KNEEL and not downed and not dead else 0.0, 
		RIDE_SETTLE, delta)



	ride_rope_blend = _approach(ride_rope_blend, 
		1.0 if ride_pose == Ride.ROPE and not downed and not dead else 0.0, 
		RIDE_SETTLE * 2.2, delta)
	_pose.ride_seat = ride_seat_blend
	_pose.ride_kneel = ride_kneel_blend
	_pose.ride_rope = ride_rope_blend



	_pose.seat_fit = Vehicle.JEEP.CHAIR if carrier != null and is_instance_valid(carrier)\
	and carrier.kind == Vehicle.Kind.JEEP else Vector4.ZERO

	if carrier != null and is_instance_valid(carrier) and carrier.zu != null:
		_pose.seat_fit = Vehicle.ZU.CHAIR


	if on_hull and carrier != null and is_instance_valid(carrier) and carrier.kind == Vehicle.Kind.TRUCK\
	and carrier.has_meta(&"open_bed"):
		_pose.seat_fit = Vehicle.OPEN_LORRY.chair_of(carrier)
	_pose.ride_clip = ride_clip
	_pose.ride_phase = ride_phase
	_pose.ride = ride_weight




	if HatchClimb.on and ladder != Ladder.NONE and ladder != Ladder.WAIT and HatchClimb.is_on(self):
		var hm: Dictionary = HatchClimb.sample(ladder == Ladder.UP, ladder_line, _lad_from, _lad_t)
		_pose.ladder = float(hm.lad)


		_pose.trench_traverse = float(hm.lip)
		_pose.trench_climb_out = true
		_pose.trench_phase = float(hm.lip_u)
		_pose.trench_crest = hm.crest
		_hatch_crouch = float(hm.crouch)
		_pose.hatch_reach = float(hm.reach)
		_pose.hatch_reach_at = hm.reach_at
		_pose.hatch_reach_arm = int(hm.reach_arm)
		_pose.hatch_look = float(hm.look)
		_pose.ladder_foot_h = SoldierPose.HATCH_FOOT_H
	else:


		_hatch_crouch = 1.0 if ladder == Ladder.WAIT and HatchClimb.on and _lad_tower is TunnelEntrance\
		and is_instance_valid(_lad_tower) and _lad_tower.breach_live() else 0.0
		_pose.hatch_reach = 0.0
		_pose.hatch_look = 0.0
		_pose.ladder_foot_h = SoldierPose.LADDER_FOOT_H





	_pose.rise_clip = _rise_clip
	_pose.rise_phase = _rise_phase
	_pose.rise_take = _rise_take
	_pose.rise_unyaw = Quaternion(Vector3.UP, - _rise_yaw)
	_pose.dive_clip = dive_clip
	_pose.dive_phase = dive_phase
	_pose.dive = dive_weight
	_pose.throw_clip = throw_clip
	_pose.vault_clip = _vault_clip
	_pose.vault_phase = vault_phase
	_pose.vault = _vault_pose_weight()
	_pose.vault_plant = vault_plant
	_pose.vault_hand = vault_hand



	crawl_blend = _approach(crawl_blend, 1.0 if crawling and not dead else 0.0, 
		3.4, delta)
	_pose.crawl = crawl_blend * (1.0 - _crawl_take_w())
	_pose.crawl_phase = _crawl_phase
	_pose.crawl_effort = crawl_effort()



	if crawl_blend > 0.0 and not _crawl_leg_dealt:
		crawl_bad_leg = _crawl_leg()
		_crawl_leg_dealt = true
	_pose.crawl_rest = crawl_rest
	_pose.crawl_bad_leg = crawl_bad_leg
	_pose.crawl_roll = crawl_roll
	_pose.crawl_turn = crawl_turn if crawling else 0.0



	var still: = crawl_blend * (1.0 - 0.3 * crawl_rest)
	_pose.writhe = 0.0 if dead else downed_blend\
	* (0.3 if being_dragged else 1.0) * (1.0 - still)
	_pose.writhe_phase = _writhe_phase



	if downed and not dead:
		_pose.wound_vigour = 1.0 - clampf(downed_t / maxf(bleed_limit(), 0.01), 0.0, 1.0)
		_pose.wound_leg = _crawl_leg() if crawl_bad_leg < 0 else crawl_bad_leg
		_pose.wound_treated = being_healed
		_pose.wound_held = being_dragged or rag_hold != RagHold.NONE\
		or on_stretcher != null or carrier != null

	_pose.flinch = flinch_amount
	_pose.flinch_from = flinch_from
	_pose.hit_j = _hit_jd
	_pose.hit_b = _hit_bd
	_pose.hit_run = _hit_run
	_push_duck()
	_pose.mount = mount_progress
	_pose.mount_requested = mounting_weapon
	_pose.mount_height = mount_height / MODEL_SCALE
	_pose.mount_support = mount_at









	var tuck: = 0.0
	var flail: = 0.0
	var rise: = 0.0
	var sim: = ragdoll_driving()
	match blast_state:
		Blast.FLIGHT:




			flail = clampf((knock_t - FLIGHT_SLACK) / 0.38, 0.0, 1.0)
			tuck = 1.0 - flail
		Blast.ROLL, Blast.SETTLE:
			tuck = 1.0
		Blast.RISE:
			if _rise_clip != null:

				pass
			else:
				var e: = clampf(_rise_t / RISE_TIME, 0.0, 1.0)
				e = e * e * (3.0 - 2.0 * e)
				tuck = 1.0 - e
				rise = 1.0 - e
	if sim:


		var give: = 1.0 - (_ragdoll.weight if is_instance_valid(_ragdoll) else 0.0)
		tuck *= give
		flail *= give

	if rig_throwing():
		tuck = 0.0
		flail = 0.0







	elif TumbleLand.enabled:
		var in_r: = maxf(delta, 0.0) / TumbleLand.POSE_EASE
		var out_r: = maxf(delta, 0.0) / TumbleLand.POSE_RELAX
		tuck = move_toward(_tuck_drawn, tuck, in_r if tuck > _tuck_drawn else out_r)
		flail = move_toward(_flail_drawn, flail, in_r if flail > _flail_drawn else out_r)
		rise = move_toward(_rise_drawn, rise, in_r if rise > _rise_drawn else out_r)
	_tuck_drawn = tuck
	_flail_drawn = flail
	_rise_drawn = rise
	_pose.blast_tuck = tuck
	_pose.blast_flail = flail
	_pose.rise = rise
	_pose.stagger = stagger
	_pose.stagger_phase = _stagger_phase

	_pose.drown_t = drown_t
	_pose.drown_len = drown_len
	_pose.drown_seed = drown_seed


	carry_blend = _approach(carry_blend, 
		1.0 if carried_crate != null and not downed and not dead else 0.0, 5.0, delta)
	_pose.carry = carry_blend
	_place_carried_crate()










	if MedicTent.enabled() and (on_stretcher != null or on_bed_blend > 0.0\
	or _bed_hid_rifle):
		var bed: bool = on_stretcher != null and is_instance_valid(on_stretcher)
		on_bed_blend = _approach(on_bed_blend, 1.0 if bed else 0.0, 3.0, delta)
		_pose.on_bed = on_bed_blend
		if bed:
			_pose.ground_y = on_stretcher.bed_height()
		if bed != _bed_hid_rifle and _pose.rifle_node != null\
		and is_instance_valid(_pose.rifle_node):
			_bed_hid_rifle = bed
			_pose.rifle_node.visible = not bed

	if downed or dead:



		if BodyTempo.joins_on:
			_down_loco_t += delta
			if snap or _down_loco.length_squared() < 0.0001\
			or (body_fall != null and body_fall.lying()):
				_down_loco = Vector2.ZERO
			elif _down_loco_t > DROP_HOLD:
				_down_loco *= exp( - delta / DOWN_LOCO_TAU)
		_set_loco(_down_loco if BodyTempo.joins_on else Vector2.ZERO)



		var want_crouch: = crouch_amount if _fall_low() else 0.0



		if TumbleLand.enabled and want_crouch < _down_crouch_drawn:
			want_crouch = move_toward(_down_crouch_drawn, want_crouch, 
				maxf(delta, 0.0) / TumbleLand.POSE_RELAX)
		_down_crouch_drawn = want_crouch
		_pose.crouch = want_crouch
		_pose.aim_blend = 0.0
		_pose.lean = 0.0
		_pose.mount = 0.0

		_draw_ready = false
		_pose.motion_pitch = 0.0
		_pose.motion_bank = 0.0
		_pose.turn_lead = 0.0





















		_pose.drag = 0.0
		_pose.medic = 0.0
		_pose.carry = 0.0
		_pose.dig = 0.0
		_land_crouch = 0.0
		wall_brush_blend = 0.0
		_pose.wall_brush = 0.0
		_pose.brush_requested = false

		_pose.pistol = 1.0 if pistol_out and not dead else 0.0
		_pose.pistol_aim = pistol_aim
		if _pistol:
			_pistol.visible = pistol_out and not dead

		_drag_lap_tick()




		if left_on_fix:
			if blind_body != null and (blind_body as BlindBody).act != BlindBody.Act.NONE:
				blind_body.push(delta)
			if lip_body != null and (lip_body as LipBody).act != LipBody.Act.NONE:
				lip_body.push(delta)


		if left_on_fix and crouch_body != null and crouch_body.active():
			crouch_body.push(delta)

		if rifle_loco_body != null and rifle_loco_body.active():
			rifle_loco_body.push(delta)
		return
	_pose.pistol = 0.0
	if _pistol:
		_pistol.visible = false


	var v: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)
	var local: = global_transform.basis.inverse() * v
	var speed: = Vector2(local.x, local.z).length()



	var slide_run: = 1.0 - _cover_slide_enter()
	var loco: = Vector2(local.x, - local.z) * slide_run






	if motion_pose_on and _kin_w != 0.0 and speed < STEP_TURN_BELOW:
		loco.y += minf(absf(_kin_w) * STEP_TURN_GAIN, STEP_TURN_MAX)\
		* (1.0 - speed / STEP_TURN_BELOW) * slide_run

	var lead_in: = _trench_lead_in()
	if lead_in > 0.0:
		loco = _trench_loco0 * lead_in


	if BodyTempo.joins_on:
		loco = _swing_loco(loco, delta)

	loco = LOCO_EASE.ease(self, loco, delta)




	_last_loco = loco
	if _pose.wall_take_w > 0.0:
		loco = _wall_loco0

	elif run_cover != null and run_cover.act == RUN_COVER_BODY.Act.RUN_IN:
		loco = run_cover.loco0

	_down_loco = loco
	_down_loco_t = 0.0
	_set_loco(loco)
	if _cloco_ok:


		if _crouch_walk_w > 0.001:
			_tree.set("parameters/cloco/blend_position", loco)
		if absf(_crouch_walk_w - _crouch_walk_set) > 0.002:
			_crouch_walk_set = _crouch_walk_w
			_tree.set("parameters/cmix/blend_amount", _crouch_walk_w)


	if _limp_tree_ok or limp_w > 0.0:
		LIMP_TAKE.push(self, loco, delta)





	_pose.gait = clampf((speed - WALK_SPEED * 0.5) / (RUN_SPEED - WALK_SPEED * 0.5), 
		0.0, 1.0) * slide_run * (1.0 - maxf(_pose.wall_take_w, _pose.rope_w))
	if lead_in > 0.0:
		_pose.gait = maxf(_pose.gait, _trench_gait0 * lead_in)
	_pose.planar_speed = speed





	_gait_phase = wrapf(_gait_phase + speed * _cadence * _gait_per_m * delta, 
		0.0, TAU)
	_pose.gait_phase = _gait_phase
	_push_motion(delta, v, speed)
	if _pose.wall_take_w > 0.0 or _pose.rope_w > 0.0:


		var keep_motion: = 1.0 - maxf(_pose.wall_take_w, _pose.rope_w)
		_pose.motion_pitch *= keep_motion
		_pose.motion_bank *= keep_motion
		_pose.turn_lead *= keep_motion

	const DOOR_KICK_POSE: = preload("res://scripts/units/door_kick.gd")
	DOOR_KICK_POSE.push(self, _pose)




	_pose.limp_w = limp_w
	_pose.limp_leg = limp_leg

	_pose.limp_draw = 1.0 - LIMP_TAKE.cover(self, loco) if _limp_tree_ok else 1.0
	_revive_hang = 1.0 if revive_busy()\
	else move_toward(_revive_hang, 0.0, delta / REVIVE_HANG_OUT)
	_pose.revive_hang = _revive_hang
	if limp_w > 0.0:
		if speed > 0.05:
			_pose.limp_travel = Vector3( - local.x, 0.0, - local.z) / speed
		_tree.set("parameters/pace/scale", _cadence * LimpMotion.warp(_pose.limp_stance, 
			limp_w * _pose.limp_draw * LimpMotion.gait_share(speed)))
		_pace_warped = true
	elif _pace_warped:
		_pace_warped = false
		_tree.set("parameters/pace/scale", _cadence)






	var may_style: = 1.0 if not (aiming or blind_fire or throwing or firing_rpg
		or carried_crate != null or drag_target != null or heal_target != null
		or jam_state == JAM_DRILL.State.DRILL) else 0.0

	may_style *= 1.0 - _limp_take_w
	if cover_entry_active():
		style_blend = 0.0
	else:
		style_blend = _approach(style_blend, 
			may_style * _pose.gait * (1.0 - crouch_amount), 6.5, delta)
	_pose.style = style_blend



	_pose.sign_blend = _sign_blend
	_pose.sign_kind = sign_kind
	_pose.sign_at = sign_at
	_pose.sign_directed = sign_directed

	_pose.squeeze = squeeze
	_pose.sign_t = _sign_t
	_pose.sign_len = _sign_len
	_pose.sign_phase = clampf(_sign_t / maxf(_sign_len, 0.01), 0.0, 1.0)







	var side: = 0.0
	if lean_axis.length_squared() > 0.001:
		var d: = lean_axis.normalized().dot(body_right())
		side = signf(d) * smoothstep(0.0, LEAN_SQUARE, absf(d))



	_pose.lean = side * _drawn_lean(delta) * (1.0 - _pose.duck)

	_pose.escort_contact_requested = is_instance_valid(escort_touch)
	var touch_ok: = is_instance_valid(escort_touch) and not escort_touch.dead\
	and not escort_touch.downed\
	and (stack_touch or is_instance_valid(escort_touch.drag_target))\
	and not reloading and not throwing and not firing_rpg\
	and not downed and not dead and global_position.distance_to(escort_touch.global_position) < 1.05\
	and global_transform.basis.z.dot(escort_touch.global_transform.basis.z) > 0.65
	_pose.escort_reach = _approach(_pose.escort_reach, 1.0 if touch_ok else 0.0, 7.0, delta)
	if is_instance_valid(escort_touch):
		var shoulder: = global_position + Vector3.UP
		if _pose.shoulders_ready:
			shoulder = _skel.global_transform * _pose.shoulder_local[SoldierPose.LEFT]
		_pose.escort_touch_at = escort_touch.support_shoulder_point(shoulder)


		touch_ok = touch_ok and shoulder.distance_to(_pose.escort_touch_at)\
		<= _pose._arm_len * MODEL_SCALE + 0.04
	escort_touch_blend = _approach(escort_touch_blend, 1.0 if touch_ok else 0.0, 9.0, delta)
	_pose.escort_touch = escort_touch_blend
	_push_wall_brush(delta, v, speed)


	if hull_body != null:
		hull_body.push(self, delta)

	_pose.drag = drag_blend




	_pose.rescue_clip = _rescue_clip
	_pose.rescue_take = _rescue_take
	_pose.rescue_phase = _rescue_phase
	_pose.drag_reach = grip_hands()
	if drag_target != null:


		var pts: Array = drag_target.shoulder_points()
		if (pts[0] - pts[1]).dot(body_right()) > 0.0:
			pts = [pts[1], pts[0]]
		_pose.drag_grip = pts

	_pose.medic = medic_blend
	_pose.heal_clip = _heal_clip
	_pose.heal_take = _heal_take
	_pose.heal_phase = _heal_take_t
	if heal_target != null:
		_pose.medic_phase = heal_progress
		_pose.medic_focus = heal_target.wound_point()






		var cpr_on: bool = heal_progress >= SoldierPose.DRESS_UNTIL\
		and heal_progress < SoldierPose.CPR_UNTIL
		if cpr_on:
			_cpr_t = fposmod(_cpr_t + delta * SoldierPose.CPR_HZ, 1.0)
		else:
			_cpr_t = 0.0







		var beat: = 0.0
		if cpr_on:
			var pump = _heal_clip
			beat = pump.push_at(_cpr_t) if pump != null and pump.key == "pump"\
			and _heal_take > 0.5 else SoldierPose.cpr_curve(_cpr_t)
		_pose.cpr_beat = beat
		heal_target.take_compression(beat, cpr_on)



	if barrow != null or barrow_blend > 0.0 or is_instance_valid(_barrow_drawn):
		var pushing: bool = barrow != null and is_instance_valid(barrow)\
		and barrow.mode == Barrow.Mode.PUSHED and barrow.holder == self
		if pushing:
			_barrow_drawn = barrow
		barrow_blend = _approach(barrow_blend, 1.0 if pushing else 0.0, 5.0, delta)
		if not is_instance_valid(_barrow_drawn) or ( not pushing and barrow_blend <= 0.0):
			_barrow_drawn = null
		_pose.barrow = _barrow_drawn
		_pose.barrow_w = barrow_blend if _barrow_drawn != null else 0.0

	if carry2 != null or _pose.carry2 != null:
		CarryBody.push(self, _pose)

	if global_position.y < -0.5 or _pose.plank_w > 0.0:
		_pose.plank_w = PlankDuck.want(self)



	if MedicTent.enabled() and (stretcher != null or stretcher_role != StretcherRole.NONE\
	or stretcher_blend > 0.0 or is_instance_valid(_stretcher_drawn)):
		var holding: bool = stretcher != null and is_instance_valid(stretcher)\
		and stretcher_role != StretcherRole.NONE
		if holding:
			_stretcher_drawn = stretcher
		stretcher_blend = _approach(stretcher_blend, 1.0 if holding else 0.0, 5.5, delta)





		if not is_instance_valid(_stretcher_drawn) or ( not holding and stretcher_blend <= 0.0):
			_stretcher_drawn = null
		_pose.stretcher = _stretcher_drawn
		_pose.stretcher_role = stretcher_role
		_pose.stretcher_w = stretcher_blend if _stretcher_drawn != null else 0.0
		if stretcher_role == StretcherRole.LOAD and holding and load_target != null\
		and is_instance_valid(load_target):




			var c: Soldier = load_target
			var axis: = c.global_transform.basis.z
			axis.y = 0.0
			axis = axis.normalized() if axis.length_squared() > 0.001 else Vector3.BACK
			var mid: = c.global_position + axis * (c.rescue_anchor.z * 0.62 + load_along)
			mid.y = c.global_position.y + (c._fall.position.y if c._fall != null else 0.0) + 0.16
			var pts: Array = [mid + axis * 0.19, mid - axis * 0.19]
			if (pts[0] - pts[1]).dot(body_right()) > 0.0:
				pts = [pts[1], pts[0]]
			_pose.drag = maxf(_pose.drag, stretcher_blend)
			_pose.drag_reach = 1.0
			_pose.drag_grip = pts

	if BodyTempo.joins_on:






		_throw_w = move_toward(_throw_w, 1.0 if throwing else 0.0, 
			delta / (THROW_IN_TEMPO if throwing else THROW_OUT_TEMPO))
		_pose.throw_blend = smoothstep(0.0, 1.0, _throw_w)
		if throwing:
			_throw_drawn = throw_clip
		elif _throw_w > 0.0:
			_pose.throw_clip = _throw_drawn
		else:
			_throw_drawn = null
	else:
		_pose.throw_blend = 1.0 if throwing else 0.0
	if throwing:
		_pose.throw_phase = clampf(throw_t / THROW_TIME, 0.0, 1.0)
		_pose.toss_style = toss_style
		_pose.toss_at = throw_at
		_pose.toss_frame = toss_frame
		_pose.throw_slung = throw_through != null
		_pose.throw_pickup = _throw_pickup
		_pose.pickup_active = _pickup_t > 0.0
		if _return_nade != null and is_instance_valid(_return_nade):
			_pose.pickup_point = _return_nade.global_position
	if throwing or _nade_held:
		NadeInHand.tick(self)
	if plant_on or _pose.plant_w > 0.0:
		_pose.plant_w = move_toward(_pose.plant_w, 1.0 if plant_on else 0.0, delta / 0.25)
		_pose.plant_at = plant_at

	_pose.rpg_blend = 1.0 if firing_rpg else 0.0
	if firing_rpg:
		_pose.rpg_target = rpg_at
		_pose.rpg_stage = rpg_stage
		_pose.rpg_stage_t = rpg_stage_time()
		_pose.rpg_loaded = _rpg_loaded
	else:
		_pose.rpg_stage = RpgStage.NONE



	salvage_blend = _approach(salvage_blend, 1.0 if salvaging else 0.0, 8.0, delta)
	_pose.salvage = salvage_blend
	if salvaging:
		_pose.salvage_phase = clampf(_salvage_t / SALVAGE_TIME, 0.0, 1.0)
		if salvage_from != null and is_instance_valid(salvage_from):


			_pose.pickup_point = salvage_from.chest_position()


	if net_puppet and _rifle_down_pts.size() == 3:
		rifle_down_at = Transform3D(Basis(_rifle_down_pts[1], _rifle_down_pts[2], 
			_rifle_down_pts[1].cross(_rifle_down_pts[2])).orthonormalized(), _rifle_down_pts[0])

	_drag_lap_tick()
	_pose.rifle_ground = rifle_down
	_pose.rifle_ground_at = rifle_down_at
	if _rifle_fetch == 2:
		var u: = clampf(_fetch_t / FETCH_BEND, 0.0, 1.0)
		_pose.salvage = maxf(_pose.salvage, sin(PI * u))
		_pose.salvage_phase = u
		_pose.pickup_point = _fetch_point



	dig_blend = _approach(dig_blend, 1.0 if digging else 0.0, 5.0, delta)
	_pose.dig = dig_blend
	if dig_blend > 0.002:
		_pose.dig_phase = dig_phase
		_pose.dig_focus = dig_at



	if _dig_spade != null and is_instance_valid(_dig_spade):
		_dig_spade.visible = dig_blend > 0.01





	mortar_load_blend = _approach(mortar_load_blend, 
		1.0 if mortar_loading and not downed and not dead else 0.0, 7.0, delta)
	_pose.mortar_load = mortar_load_blend
	if mortar_load_blend > 0.002:
		_pose.mortar_phase = mortar_phase
		_pose.mortar_mouth = mortar_mouth
		_pose.mortar_bore = mortar_bore
		_pose.mortar_crate = mortar_crate_at
	if _bomb_prop != null and is_instance_valid(_bomb_prop)\
	and mortar_load_blend <= 0.01:


		_bomb_prop.visible = false



	mortar_kneel_blend = _approach(mortar_kneel_blend, 
		1.0 if mortar_kneel and not downed and not dead else 0.0, 3.0, delta)
	_pose.mortar_kneel = mortar_kneel_blend
	mortar_sight_blend = _approach(mortar_sight_blend, 
		1.0 if mortar_sight and not downed and not dead and not mortar_loading\
		and not glassing else 0.0, 4.0, delta)
	_pose.mortar_sight = mortar_sight_blend
	if mortar_sight_blend > 0.002 and mortar_load_blend <= 0.002:
		_pose.mortar_mouth = mortar_mouth
		_pose.mortar_bore = mortar_bore




	crate_blend = _approach(crate_blend, 
		1.0 if crate_drill and not downed and not dead else 0.0, 3.0, delta)
	_pose.crate_drill = crate_blend
	if crate_drill:


		if _box_prop == null or not is_instance_valid(_box_prop):
			_show_drill_props()
		_pose.crate_act = crate_act
		_pose.crate_t = crate_t
		_pose.crate_box = crate_box
		_pose.crate_lip = crate_lip


		if crate_act == CrateDrill.Act.DRAW and crate_t >= CrateDrill.LAND + 0.08:
			if (_drill_crate == null or not is_instance_valid(_drill_crate))\
			and game != null and game.has_method("crate_at"):
				_drill_look -= 1
				if _drill_look <= 0:
					_drill_look = 10
					_drill_crate = game.crate_at(crate_box)
			if _drill_crate != null and is_instance_valid(_drill_crate):
				_drill_crate.lid_hold()
	if crate_blend <= 0.01:
		if _box_prop != null and is_instance_valid(_box_prop):
			_box_prop.visible = false
		if _mag_prop != null and is_instance_valid(_mag_prop):
			_mag_prop.visible = false




	aid_blend = _approach(aid_blend, 1.0 if aiding and not downed and not dead else 0.0, 
		3.0 if aiding else (AID_QUICK_OUT if _aid_quick_out else 2.2), delta)
	if aiding or aid_blend <= 0.0:
		_aid_quick_out = false
	_pose.aid_w = aid_blend
	if aiding and aid != null:
		_pose.aid_ref = aid
		_pose.aid_act = aid_act
		_pose.aid_t = aid_t
	_pose.kneel_down = aid.kneel_side if aid != null and aid_blend > 0.002\
	and _pose.aid_act == SELF_AID.Act.DRESS else 0.0


	if aid_body != null:
		aid_body.push(aiding and aid_act == SELF_AID.Act.DRESS and not downed and not dead, aid_t, 
			dead or downed or blast_state != Blast.NONE or carrier != null or (prone != null and prone.active()))
		_pose.aid_take_w = aid_body.w
		_pose.aid_take_ref = aid_body
		if aid_body.owns or aid_body.released:
			aid_blend = aid_body.w
			_pose.aid_w = aid_blend
			_pose.kneel_down = 0.0


	if aid != null:
		var spd: = Vector2(_planar_velocity.x, _planar_velocity.z).length()
		_wound_still_t = _wound_still_t + delta if spd < WOUND_STAY.STILL_SPEED else 0.0
		WOUND_STAY.push(self, _pose, _wound_still_t)
		if aid_body != null and aid_body.active():
			_pose.press_want = 0.0
			_pose.guard_want = 0.0
			_pose.hunch_want = 0.0

	glass_blend = _approach(glass_blend, 
		1.0 if glassing and not downed and not dead and not mortar_loading\
		else 0.0, 3.4, delta)
	_pose.binos = glass_blend
	var easy: = glassing and not dead
	if easy != _glass_idle:
		_set_glass_idle(easy)
	if glass_blend > 0.002:
		_pose.bino_aim = glass_at
	if _binos != null and is_instance_valid(_binos) and glass_blend <= 0.02:
		_binos.visible = false





	seat_blend = _approach(seat_blend, 
		1.0 if seated and not downed and not dead else 0.0, 2.6, delta)
	_pose.seated = seat_blend
	if _controller != null and is_instance_valid(_controller):
		_controller.visible = seat_blend > 0.02


	var drawn_crouch: = maxf(_drawn_crouch(delta), _landing_crouch(delta))
	_push_kneel(delta, speed, snap, drawn_crouch)



	_crouch_walk_w = _crouch_walk_weight(delta, drawn_crouch, snap)
	var keep_moving: = lerpf(CW_MOVE_KEEP.x, CW_MOVE_KEEP.y, 
		smoothstep(GaitAnim.CROUCH_WALK_SPEED, GaitAnim.CROUCH_RUN_SPEED, speed))
	var keep_still: = 1.0 - CW_STILL_CUT if _pose.kneel_cap == INF else 1.0





	if cap_keep_on and not snap:
		_cw_keep = move_toward(_cw_keep, keep_still, delta * CW_STILL_CUT
			/ (CW_EASE_TEMPO if BodyTempo.joins_on else CW_EASE_T))
		keep_still = _cw_keep
	else:
		_cw_keep = keep_still
	var keep: = lerpf(keep_still, keep_moving, smoothstep(0.1, 0.8, speed))
	_pose.crouch = drawn_crouch * lerpf(1.0, keep, _crouch_walk_w)\
	* (1.0 - maxf(_pose.wall_take_w, _pose.rope_w))


	if _hatch_crouch > 0.0:
		_pose.crouch = maxf(_pose.crouch, _hatch_crouch)






	if aiming and on_gun == null:

		_pose.aim_target = _drawn_aim_point(delta) if BodyTempo.joins_on else aim_point
		var aim_to: = clampf(1.0 - speed / RUN_SPEED, 0.25, 1.0) * (1.0 - _pose.duck)
		if motion_pose_on:
			_pose.aim_blend = _spring_aim(aim_to, 
				AIM_DRAW_UP_TEMPO if BodyTempo.joins_on else AIM_DRAW_UP, delta)
		else:
			_pose.aim_blend = _approach(_pose.aim_blend, aim_to, 11.0, delta)
	elif motion_pose_on:
		_aim_dir_draw = Vector3.ZERO
		_pose.aim_blend = _spring_aim(0.0, 
			AIM_DRAW_DOWN_TEMPO if BodyTempo.joins_on else AIM_DRAW_DOWN, delta)
	else:
		_pose.aim_blend = _approach(_pose.aim_blend, 0.0, 7.0, delta)





	if blind_fire:
		_pose.aim_target = blind_aim

		var up: = 1.0 - smoothstep(BLIND_WALK_FADE.x, BLIND_WALK_FADE.y, speed)\
		if SoldierBrain.blind_still_on else 1.0
		blind_blend = _approach(blind_blend, up, 9.0, delta)
	else:
		blind_blend = _approach(blind_blend, 0.0, 6.0, delta)
	_pose.blind = blind_blend

	_pose.blind_started_msec = mini(_blind_started_msec, SimClock.ms())
	_pose.blind_style = blind_style if TrenchRuns.polish_on else -1.0



	if BLIND_TAKE.enabled and (blind_fire or blind_body != null):
		if blind_body == null and BLIND_TAKE.ready():
			blind_body = BLIND_BODY.new(self)
		if blind_body != null:
			blind_body.push(delta)
			_pose.crouch *= 1.0 - _pose.blind_take_w * (1.0 - _pose.blind_take_up)



			if blind_body.active():
				_pose.blind = 0.0


	if LIP_TAKE.enabled and (lip_on or lip_body != null):
		if lip_body == null and LIP_TAKE.ready():
			lip_body = LIP_BODY.new(self)
		if lip_body != null:
			lip_body.push(delta)


	if CROUCH_TAKE.enabled and (crouch_body != null or global_position.y < - TrenchNet.DEPTH * 0.45):
		if crouch_body == null and CROUCH_TAKE.ready():
			crouch_body = CROUCH_BODY.new(self)
		if crouch_body != null:
			crouch_body.push(delta)



	if RIFLE_LOCO_TAKE.enabled and RIFLE_LOCO_BODY.wants_main(self):
		if rifle_loco_body == null and RIFLE_LOCO_TAKE.ready():
			rifle_loco_body = RIFLE_LOCO_BODY.new(self)
		if rifle_loco_body != null:
			rifle_loco_body.push(delta)
	var supported: = TrenchRuns.polish_on and global_position.y < -0.5\
	and brace_at.x < INF and (bracing or aiming) and speed < 0.25\
	and not reloading and not blind_fire and jam_state != JAM_DRILL.State.DRILL
	_pose.defence = _approach(_pose.defence, 
		(1.0 if supported else 0.0) * (1.0 - _pose.duck), 3.0, delta)
	if supported:
		var wall: = brace_at - global_position
		wall.y = 0.0
		var ahead: = - global_transform.basis.z
		_pose.defence_along = 1.0 - smoothstep(0.3, 0.75, absf(wall.normalized().dot(ahead)))









	_pose.parapet = brace_at
























	_gun_solids_t -= delta
	if _gun_solids_t <= 0.0:
		_gun_solids_t = AIM_CLEAR_INTERVAL
		_gun_solids = []
		var stage = game
		var in_hand: = not dead and not downed\
		and _pose.vault <= 0.002 and _pose.slide <= 0.002\
		and _pose.drag <= 0.002 and _pose.medic <= 0.002\
		and _pose.dig <= 0.002 and _pose.trench_traverse <= 0.002\
		and _pose.mortar_load <= 0.002
		if in_hand and not clearance_off and stage != null\
		and stage.arena != null and _muzzle != null:
			var mz: Vector3 = _muzzle.global_position
			_gun_solids = stage.arena.solids_near(mz, GUN_SOLID_R)





			if stage.trench != null and is_instance_valid(stage.trench):
				_gun_solids.append_array(
					stage.trench.solids_near(mz, GUN_SOLID_R))
	_pose.mass_boxes = _gun_solids
	if _gun_solids_t >= AIM_CLEAR_INTERVAL:


		_pose.mass_boxes_fresh = true
	if mass_lip.x < INF:
		_pose.mass_lip = mass_lip
		_pose.mass_crown = mass_crown
		_pose.mass_edge = mass_edge
		_pose.mass_depth = mass_depth
		_pose.mass_out = mass_out
	mass_blend = _approach(mass_blend, 
		1.0 if mass_lip.x < INF else 0.0, 8.0, delta)
	_pose.mass_w = mass_blend
	if mass_blend <= 0.001:
		_pose.mass_lip = Vector3.INF
	brace_blend = _approach(brace_blend, 
		1.0 if bracing and brace_at.x < INF and not blind_fire else 0.0, 
		5.0 if bracing else 3.4, delta)
	_pose.brace = brace_blend * (1.0 - _pose.defence_along * _pose.defence)\
	* (1.0 - _pose.duck)

	if cqb_body != null and _pose.cqb_w > 0.0:
		_pose.gait *= 1.0 - _pose.cqb_w
		_pose.crouch *= 1.0 - _pose.cqb_w
		_pose.kneel *= 1.0 - _pose.cqb_w


	if run_cover != null and _pose.run_cover_w > 0.0:
		_pose.gait *= 1.0 - _pose.run_cover_w
		_pose.crouch *= 1.0 - _pose.run_cover_w
		_pose.kneel *= 1.0 - _pose.run_cover_w






static func _spring(x: float, v: float, to: float, w: float, delta: float) -> Vector2:


	if x == to and v == 0.0:
		return Vector2(to, 0.0)
	var e: = exp( - w * delta)
	var off: = x - to
	var k: = v + w * off
	var nx: = to + (off + k * delta) * e
	var nv: = (v - w * k * delta) * e



	if absf(nx - to) < SPRING_REST and absf(nv) < SPRING_REST * 10.0:
		return Vector2(to, 0.0)
	return Vector2(nx, nv)









func _swing_loco(loco: Vector2, delta: float) -> Vector2:
	var s: = loco.length()
	if s < 0.001:
		_loco_dir = Vector2.ZERO
		_loco_dir_v = 0.0
		return loco
	var want: = loco / s
	var ang: = 0.0 if _loco_dir == Vector2.ZERO else _loco_dir.angle_to(want)
	if absf(ang) < 0.002:
		_loco_dir = want
		_loco_dir_v = 0.0
		return loco
	var r: = _spring(absf(ang), _loco_dir_v, 0.0, LOCO_DIR_W, delta)

	var most: = 2.0 * asin(minf(1.0, LOCO_DIR_SLIP / (2.0 * s)))
	var left: = clampf(r.x, 0.0, minf(absf(ang), most))
	_loco_dir_v = r.y
	_loco_dir = want.rotated( - signf(ang) * left)
	return _loco_dir * s














const KNEEL_STILL: = Vector2(0.3, 0.6)





static var kneel_drift_on: = not UserArgs.args.has("--oldkneeldrift")
const KNEEL_DRIFT: = 0.15
var _kneel_drift: = 0.0
const KNEEL_SETTLE: = 0.22
const KNEEL_DOWN_T: = 0.42
const KNEEL_UP_T: = 0.24

const KNEEL_CROUCH: = Vector2(0.55, 0.92)

const KNEEL_TURN_RATE: = 1.1




const KNEEL_DOWN_TEMPO: = 0.75
const KNEEL_UP_TEMPO: = 0.55



const KNEEL_TURN_TEMPO: = 1.6
var _kneel_lin: = 0.0
var _kneel_still_t: = 0.0
var _kneel_moving: = true
var _kneel_dealt: = false
var _kneel_yaw: = 0.0





const CW_CROUCH: = Vector2(0.45, 0.85)
const CW_EASE_T: = 0.2

const CW_EASE_TEMPO: = 0.45


const CW_STILL_CUT: = 0.55

static var cap_keep_on: = not UserArgs.args.has("--oldcapkeep")
var _cw_keep: = 1.0



const CW_MOVE_KEEP: = Vector2(0.3, 0.12)
var _crouch_walk_lin: = 0.0


func _crouch_walk_weight(delta: float, crouch: float, snap: bool) -> float:
	if not _cloco_ok:
		return 0.0
	var plain: = not (dead or downed or seated or carrying or surrendered\
	or drag_target != null or heal_target != null or barrow != null\
	or stretcher_role != StretcherRole.NONE or _escort_point >= 0\
	or _guard_point >= 0 or _hurt_gait\
	or (prone != null and prone.low > 0.001))
	var want: = smoothstep(CW_CROUCH.x, CW_CROUCH.y, crouch) if plain else 0.0
	if snap:
		_crouch_walk_lin = want
	else:

		_crouch_walk_lin = move_toward(_crouch_walk_lin, want, 
			delta / (CW_EASE_TEMPO if BodyTempo.joins_on else CW_EASE_T))
	return smoothstep(0.0, 1.0, _crouch_walk_lin)


func _push_kneel(delta: float, speed: float, snap: bool, crouch: float) -> void :
	if not _kneel_dealt:
		_kneel_dealt = true
		_pose.kneel_deal = float(absi(hash(String(name) + ":kneel")) % 1009) / 1008.0





	var yaw_rate: = absf(wrapf(rotation.y - _kneel_yaw, - PI, PI)) / maxf(delta, 0.001)
	_kneel_yaw = rotation.y


	var turn_still: = KNEEL_TURN_TEMPO if BodyTempo.turn_on else KNEEL_TURN_RATE
	if speed < KNEEL_STILL.x and yaw_rate < turn_still:
		_kneel_moving = false
		_kneel_drift = 0.0
	elif speed > KNEEL_STILL.y or yaw_rate > turn_still * 1.6:
		_kneel_moving = true
	elif kneel_drift_on and not _kneel_moving:

		_kneel_drift += speed * delta
		if _kneel_drift > KNEEL_DRIFT:
			_kneel_moving = true
	_kneel_still_t = 0.0 if _kneel_moving else _kneel_still_t + delta
	var want: = smoothstep(KNEEL_CROUCH.x, KNEEL_CROUCH.y, crouch)
	if _kneel_still_t < KNEEL_SETTLE or dead or downed or cover_entry_active()\
	or blind_fire or firing_rpg or digging or seated or carrying\
	or (prone != null and prone.low > 0.001):
		want = 0.0
	want *= 1.0 - _pose.kneel_blocked()
	var down_t: = KNEEL_DOWN_TEMPO if BodyTempo.joins_on else KNEEL_DOWN_T
	var up_t: = KNEEL_UP_TEMPO if BodyTempo.joins_on else KNEEL_UP_T
	if snap:
		_kneel_lin = want
	elif want > _kneel_lin:
		_kneel_lin = minf(want, _kneel_lin + delta / down_t)
	else:
		_kneel_lin = maxf(want, _kneel_lin - delta / up_t)
	_pose.kneel = smoothstep(0.0, 1.0, _kneel_lin)





	var cap: = INF
	if mass_crown.x < INF and mass_crown.y - global_position.y < Arena.HIGH_AT\
	and _skel != null:
		cap = mass_crown.y - SoldierPose.KNEEL_HELMET - _skel.global_transform.origin.y
	_pose.kneel_cap = cap


func _drawn_crouch(delta: float) -> float:
	if not motion_pose_on:
		return crouch_amount
	var r: = _spring(_crouch_draw, _crouch_draw_v, crouch_amount, STANCE_DRAW_W, delta)
	_crouch_draw = r.x
	_crouch_draw_v = r.y
	return clampf(_crouch_draw, 0.0, 1.0)



func _drawn_lean(delta: float) -> float:
	if not motion_pose_on:
		return lean_amount
	var r: = _spring(_lean_draw, _lean_draw_v, lean_amount, STANCE_DRAW_W, delta)
	_lean_draw = r.x
	_lean_draw_v = r.y
	return clampf(_lean_draw, 0.0, 1.0)



func _spring_aim(to: float, w: float, delta: float) -> float:
	var r: = _spring(_pose.aim_blend, _aim_draw_v, to, w, delta)
	_aim_draw_v = r.y
	return clampf(r.x, 0.0, 1.0)







var _aim_dir_draw: = Vector3.ZERO
var _aim_dir_v: = 0.0

func _drawn_aim_point(delta: float) -> Vector3:
	var chest: = global_position + Vector3.UP * 1.35
	var to: = aim_point - chest
	var dist: = to.length()
	if dist < 0.2:
		return aim_point
	var want: = to / dist
	if _aim_dir_draw == Vector3.ZERO or _pose.aim_blend < 0.02 or not _draw_ready:
		_aim_dir_draw = want
		_aim_dir_v = 0.0
		return aim_point
	var ang: = _aim_dir_draw.angle_to(want)
	if ang < 0.002:
		_aim_dir_draw = want
		_aim_dir_v = 0.0
		return aim_point
	var r: = _spring(ang, _aim_dir_v, 0.0, AIM_SLEW_W, delta)
	var left: = clampf(r.x, 0.0, ang)
	_aim_dir_v = r.y
	_aim_dir_draw = _aim_dir_draw.slerp(want, 1.0 - left / ang).normalized()
	return chest + _aim_dir_draw * dist





var _aim_line: = Vector3.ZERO
var _aim_line_ms: = -100000
var _swing_until_ms: = 0

func _note_aim_line(at: Vector3) -> void :
	var now: = SimClock.ms()
	var to: = at - (global_position + Vector3.UP * 1.35)
	if to.length_squared() < 0.04:
		return
	var dir: = to.normalized()
	if _aim_line == Vector3.ZERO or now - _aim_line_ms > 600:

		_swing_until_ms = maxi(_swing_until_ms, now + int(AIM_SWING_RAISE * 1000.0))
	else:
		var ang: = _aim_line.angle_to(dir)
		if ang > AIM_SWING_MIN:
			_swing_until_ms = maxi(_swing_until_ms, 
				now + int((AIM_SWING_BASE + AIM_SWING_PER_RAD * ang) * 1000.0))
	_aim_line = dir
	_aim_line_ms = now



func aim_swing_left() -> float:
	return maxf(0.0, float(_swing_until_ms - SimClock.ms()) * 0.001)













func _push_motion(delta: float, v: Vector3, speed: float) -> void :
	if not motion_pose_on or delta <= 0.0005:
		return
	var fwd: = - global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		return
	fwd = fwd.normalized()
	var yaw: = atan2( - fwd.x, - fwd.z)



	if _kin_ready and _kin_w == 0.0 and _kin_acc == Vector3.ZERO\
	and v == _kin_v and yaw == _kin_yaw:
		return
	if not _kin_ready:
		_kin_ready = true
		_kin_v = v
		_kin_yaw = yaw
		_kin_acc = Vector3.ZERO
		_kin_w = 0.0
	else:
		var a: = (v - _kin_v) / delta
		if a.length_squared() > KIN_ACC_MAX * KIN_ACC_MAX:
			a = Vector3.ZERO
		var w: = wrapf(yaw - _kin_yaw, - PI, PI) / delta
		if absf(w) > KIN_W_MAX:
			w = 0.0
		var k: = 1.0 - exp( - KIN_SMOOTH * delta)
		_kin_acc = _kin_acc.lerp(a, k)
		_kin_w = lerpf(_kin_w, w, k)


		if _kin_acc.length_squared() < 1e-06:
			_kin_acc = Vector3.ZERO
		if absf(_kin_w) < 0.0001:
			_kin_w = 0.0
		_kin_v = v
		_kin_yaw = yaw
	var pitch: = clampf(_kin_acc.dot(fwd) * ACC_LEAN, - ACC_LEAN_BACK, ACC_LEAN_FWD)
	var bank: = clampf( - speed * _kin_w * BANK_LEAN, - BANK_MAX, BANK_MAX)


	var lead: = BodyTempo.lead(_kin_w) if BodyTempo.turn_on\
	else clampf(_kin_w * LEAD_TIME, - LEAD_MAX, LEAD_MAX)


	_pose.motion_pitch = pitch if absf(pitch) > 0.002 else 0.0
	_pose.motion_bank = bank if absf(bank) > 0.002 else 0.0
	_pose.turn_lead = lead if absf(lead) > 0.002 else 0.0





const BRUSH_IN: = 5.0
const BRUSH_OUT: = 7.0



const BRUSH_AHEAD: = 0.08
const BRUSH_SWING: = 0.07
const BRUSH_BOB: = 0.025


const BRUSH_REACH: = 0.86
const BRUSH_REACH_END: = 0.97


const BRUSH_DROP_MAX: = 0.52
const BRUSH_DROP_MIN: = 0.12

const BRUSH_WRIST_OFF: = 0.05












static var edge_hand_on: = not (UserArgs.args.has("--oldwallbrush") or UserArgs.args.has("--oldtrenchhands"))

const EDGE_PROBE_DOWN: = 0.12

const EDGE_ONTO: = 0.08
const EDGE_PALM: = 0.05

const EDGE_AHEAD: = 0.34


const EDGE_BEHIND: = 0.2
const EDGE_LET_GO: = 0.84
const EDGE_STEP_T: = 0.24
const EDGE_LIFT: = 0.08


const EDGE_FAST: = Vector2(2.3, 3.3)
const EDGE_SLOW: = Vector2(0.25, 0.6)
var _edge_from: = Vector3.INF
var _edge_to: = Vector3.INF
var _edge_t: = 1.0

















static var edge_reach_on: = not (UserArgs.args.has("--oldedgereach") or UserArgs.args.has("--oldtrenchhands"))
const EDGE_DRIFT_GOAL: = 0.8
const EDGE_DRIFT_SWING: = 0.25
const EDGE_DRIFT_MAX: = 0.55
const EDGE_DRIFT_CLEAR: = 0.24

const EDGE_DRIFT_EASE: = 4.0
const EDGE_PLANT_REACH: = 0.78


const EDGE_BODY_IN: = 4.0
const EDGE_BODY_OUT: = 3.0
const EDGE_BODY_STILL: = 1.2
const EDGE_BODY_TAKEN: = 10.0
var _edge_drift: = 0.0
var _edge_drift_v: = Vector3.ZERO
var _edge_body_w: = 0.0




func _edge_hand(tr, face: Vector3, n: Vector3, shoulder: Vector3, fwd: Vector3, 
		arm: float, delta: float) -> Vector3:
	var spot: = face - n * EDGE_ONTO
	spot.y = _lip_top(tr, face, - n) + EDGE_PALM
	if _edge_to == Vector3.INF or wall_brush_blend < 0.05:

		_edge_from = spot
		_edge_to = spot
		_edge_t = 1.0
	elif _edge_t >= 1.0:
		var rel: = _edge_to - shoulder
		if - rel.dot(fwd) > EDGE_BEHIND or rel.length() > EDGE_LET_GO * arm:
			_edge_from = _edge_to
			_edge_to = spot
			_edge_t = 0.0
	if _edge_t < 1.0:
		_edge_t = minf(1.0, _edge_t + delta / EDGE_STEP_T)
		var s: = _edge_t * _edge_t * (3.0 - 2.0 * _edge_t)
		return _edge_from.lerp(_edge_to, s) + Vector3.UP * sin(_edge_t * PI) * EDGE_LIFT
	return _edge_to








func _edge_drift_want(gap: float, up: float, arm: float) -> float:
	var g: = EDGE_DRIFT_GOAL * arm
	if up >= g:
		return 0.0
	var room: = g * g - up * up - EDGE_DRIFT_SWING * EDGE_DRIFT_SWING
	return maxf(gap + EDGE_ONTO - sqrt(maxf(room, 0.0)), 0.0)




func _lip_top(tr, at: Vector3, out: Vector3) -> float:
	if tr.runs != null and tr.runs.near(at, TrenchRuns.BAND - 0.2):
		return tr.runs.lip_height(at, out)
	return tr.lip_grip_height(at, out)




















func _push_wall_brush(delta: float, v: Vector3, speed: float) -> void :
	if _no_wall_brush < 0:



		_no_wall_brush = 0 if UserArgs.args.has("--edgehand") and not UserArgs.args.has("--nowallbrush") else 1
	var target: = 0.0
	var tr = null
	if _no_wall_brush == 0 and not wall_brush_off and game != null and speed > 0.3\
	and global_position.y < - TrenchNet.DEPTH * 0.45\
	and not (aiming or blind_fire or bracing or throwing or reloading
			or firing_rpg or digging or carried_crate != null
			or drag_target != null or heal_target != null
			or is_instance_valid(escort_touch) or _sign_blend > 0.002
			or sign_kind != SoldierPose.Sign.NONE or mounting_weapon
			or mount_progress > 0.002 or seated or salvaging
			or mortar_loading or glassing or crawling
			or traversing_trench() or traversing_ladder()
			or vault_state != Vault.NONE or cover_entry_active()
			or _melee_w > 0.002 or carrier != null or ride_pose != Ride.NONE
			or blast_state != Blast.NONE or dive_weight > 0.002
			or _sur_w > 0.0 or _cuff_w > 0.0):
		tr = game.get("trench")
	var fwd: = Vector3( - global_transform.basis.z.x, 0.0, - global_transform.basis.z.z)
	if (tr != null or wall_brush_blend > 0.001) and fwd.length_squared() > 0.0001:
		fwd = fwd.normalized()
		var arm: float = _pose._arm_len * MODEL_SCALE


		var shoulder: = global_position + Vector3.UP * lerpf(1.6, 1.12, crouch_amount)\
		+ Vector3(fwd.z, 0.0, - fwd.x) * 0.2
		if _pose.shoulders_ready:


			shoulder = _skel.global_transform\
			* (_pose.shoulder_local[SoldierPose.LEFT] - _pose.brush_drift_sk)


		var on_sh: = shoulder + _edge_drift_v
		if tr != null:
			var gait: float = _pose.gait
			var ahead: = BRUSH_AHEAD - sin(_pose.gait_phase) * BRUSH_SWING * gait
			var probe: = shoulder + fwd * ahead + Vector3.UP * -0.3






			if edge_hand_on:
				probe = shoulder + fwd * (0.0 if edge_reach_on else EDGE_AHEAD)
				probe.y = global_position.y + TrenchNet.DEPTH - EDGE_PROBE_DOWN
			if tr.wall_beside(probe, fwd, SoldierPose.LEFT):
				var wc = tr.wall_contact
				var n: Vector3 = wc.normal
				var along: Vector3 = wc.along
				var wrist: Vector3
				var pace: = 0.0
				if edge_hand_on:


					pace = _smooth01((speed - EDGE_SLOW.x) / (EDGE_SLOW.y - EDGE_SLOW.x))\
					* (1.0 - _smooth01((speed - EDGE_FAST.x) / (EDGE_FAST.y - EDGE_FAST.x)))
					var face: Vector3 = wc.point
					if edge_reach_on and pace > 0.0:


						var gap: = float(wc.gap)
						var lip: = _lip_top(tr, face, - n) + EDGE_PALM
						var cap: = minf(EDGE_DRIFT_MAX, maxf(gap - EDGE_DRIFT_CLEAR, 0.0))
						var want: = minf(_edge_drift_want(gap, lip - shoulder.y, arm), cap)
						_edge_drift = minf(lerpf(_edge_drift, want, 
							1.0 - exp( - EDGE_DRIFT_EASE * delta)), cap)
						_edge_drift_v = - n * _edge_drift
						on_sh = shoulder + _edge_drift_v


						var across: = gap + EDGE_ONTO - _edge_drift
						var up: = lip - on_sh.y
						var reach: = EDGE_PLANT_REACH * arm
						var fit: = minf(sqrt(maxf(reach * reach - across * across - up * up, 
							0.0)), EDGE_AHEAD)
						face += (along if along.dot(fwd) >= 0.0 else - along) * fit
					wrist = _edge_hand(tr, face, n, on_sh, fwd, arm, delta)
				else:
					wrist = wc.point + n * BRUSH_WRIST_OFF



					var lateral: = (shoulder - wrist).dot(n)
					var reach: = BRUSH_REACH * arm
					var drop: = clampf(sqrt(maxf(reach * reach - lateral * lateral
						- ahead * ahead, 0.0)), BRUSH_DROP_MIN, BRUSH_DROP_MAX)
					wrist.y = shoulder.y - drop\
					+ cos(_pose.gait_phase * 2.0) * BRUSH_BOB * gait
				_brush_off = wrist - on_sh
				var need: = _brush_off.length() / maxf(arm, 0.01)
				var vdir: = v / maxf(v.length(), 0.001)
				target = (1.0 - _smooth01((need - BRUSH_REACH)
					/ (BRUSH_REACH_END - BRUSH_REACH)))\
					* _smooth01((absf(fwd.dot(along)) - 0.55) / 0.3)\
					* _smooth01((absf(vdir.dot(along)) - 0.55) / 0.3)
				if edge_hand_on:
					target *= pace
				else:
					target *= _smooth01((speed - 0.3) / 0.9)
		_pose.brush_at = on_sh + _brush_off
		_pose.brush_edge = edge_hand_on
	wall_brush_blend = _approach(wall_brush_blend, target, 
		BRUSH_IN if target > wall_brush_blend else BRUSH_OUT, delta)
	_pose.wall_brush = _smooth01(wall_brush_blend)
	_pose.brush_requested = tr != null


	if edge_hand_on and edge_reach_on:
		if target > _edge_body_w:
			_edge_body_w = _approach(_edge_body_w, target, EDGE_BODY_IN, delta)
		elif _edge_body_w > 0.0:
			_edge_body_w = _approach(_edge_body_w, target, EDGE_BODY_TAKEN if _edge_taken()
				else (EDGE_BODY_OUT if speed > 0.3 else EDGE_BODY_STILL), delta)
		_pose.brush_drift = _edge_drift_v * _smooth01(_edge_body_w)\
		if _edge_body_w > 0.0 else Vector3.ZERO
	else:
		_pose.brush_drift = Vector3.ZERO




func _edge_taken() -> bool:
	return dead or downed or traversing_trench() or traversing_ladder()\
	or vault_state != Vault.NONE or cover_entry_active() or crawling or seated\
	or _melee_w > 0.002 or carrier != null or ride_pose != Ride.NONE\
	or blast_state != Blast.NONE or dive_weight > 0.002 or _sur_w > 0.0\
	or _cuff_w > 0.0 or (prone != null and prone.low > 0.001)




func body_right() -> Vector3:
	return global_transform.basis.x


func eye_height() -> float:
	var ordinary: = lerpf(CoverPoint.STAND_EYE, CoverPoint.CROUCH_EYE, crouch_amount)
	if prone != null and prone.low > 0.001:
		return lerpf(ordinary, RECLINE_EYE_H if prone.reclined() else PRONE_EYE_H, prone.low)
	if not cover_entry_active():
		return ordinary



	if _cover_entry_phase < 0.24:
		return lerpf(ordinary, 0.62, 
			_smooth01(_cover_entry_phase / 0.24))
	if _cover_entry_phase < 0.8:
		return 0.62
	return lerpf(0.62, CoverPoint.CROUCH_EYE, 
		_smooth01((_cover_entry_phase - 0.8) / 0.2))
















func set_view_hidden(v: bool) -> void :
	if _model != null and is_instance_valid(_model):
		_model.visible = not v












func set_weapon_hidden(v: bool) -> void :
	if _pose != null and _pose.rifle_node != null\
	and is_instance_valid(_pose.rifle_node):
		_pose.rifle_node.visible = not v





func eye_position() -> Vector3:
	if downed or dead:
		return global_position + Vector3.UP * 0.32
	var e: = global_position + Vector3.UP * eye_height()
	if lean_amount > 0.001 and lean_axis.length_squared() > 0.001:
		e += lean_axis * (CoverPoint.LEAN_HEAD * lean_amount)


	if bracing and brace_at.x < INF and global_position.y > BlockRoute.UPPER_Y and brain != null:
		var bcp = brain.cp
		if bcp != null and bcp.upper and bcp.climb > 0.0:
			e = CoverPoint.lean_over(e, brace_at)
	if prone != null and prone.low > 0.001:



		var lie: = global_position + _prone_fwd() * PRONE_EYE_FWD\
		+ Vector3.UP * PRONE_EYE_H + _prone_side() * 0.26
		if prone.reclined():
			lie = global_position + _prone_fwd() * RECLINE_EYE_FWD + Vector3.UP * RECLINE_EYE_H
		e = e.lerp(lie, prone.low)
	return e





func head_measured_local() -> Vector3:
	if _pose == null or _skel == null:
		return Vector3(0, CoverPoint.STAND_EYE, 0)
	return to_local(_skel.global_transform * _pose.head_local)





func support_shoulder_point(from: Vector3) -> Vector3:


	if drag_body != null:
		var touch: Vector3 = drag_body.touch_point(from)
		if touch != Vector3.INF:
			return touch
	if _pose != null and _pose.shoulders_ready and _skel != null:
		var a: Vector3 = _skel.global_transform * _pose.shoulder_local[0]
		var b: Vector3 = _skel.global_transform * _pose.shoulder_local[1]
		var shoulder: = a if a.distance_squared_to(from) < b.distance_squared_to(from) else b

		var out: = from - shoulder
		out.y = 0.0
		return shoulder + out.normalized() * 0.1 + Vector3.UP * 0.04
	return global_position + Vector3.UP * 1.15


func shoulder_points() -> Array:
	if _pose != null and _pose.shoulders_ready and _skel != null:
		return [_skel.global_transform * _pose.shoulder_local[0], 
			_skel.global_transform * _pose.shoulder_local[1]]
	var b: = global_transform.basis
	var mid: = global_position + b.z * SHOULDER_ALONG + Vector3.UP * SHOULDER_LIFT
	return [mid + b.x * SHOULDER_HALF, mid - b.x * SHOULDER_HALF]




func rear_leg_trail() -> float:
	return _pose.trail_deg if _pose != null else 0.0




func skeleton() -> Skeleton3D:
	return _skel




func wound_point() -> Vector3:
	if _pose != null and _pose.shoulders_ready and _skel != null:
		return _skel.global_transform * _pose.wound_local
	return global_position + global_transform.basis.z * (SHOULDER_ALONG - 0.22)\
	+ Vector3.UP * 0.24





func lowest_drawn_y() -> float:
	return _pose.low_world_y if _pose != null else global_position.y


func chest_position() -> Vector3:
	if downed or dead:
		return global_position + Vector3.UP * 0.28
	var c: = global_position + Vector3.UP * (eye_height() - 0.28)\
	+ (lean_axis * CoverPoint.LEAN_HEAD * lean_amount if lean_amount > 0.001 else Vector3.ZERO)
	if prone != null and prone.low > 0.001:


		var lie: = global_position + _prone_fwd() * PRONE_CHEST_FWD\
		+ Vector3.UP * PRONE_CHEST_H + _prone_side() * 0.12
		if prone.reclined():
			lie = global_position + _prone_fwd() * RECLINE_CHEST_FWD + Vector3.UP * RECLINE_CHEST_H
		c = c.lerp(lie, prone.low)
	return c



func _prone_fwd() -> Vector3:
	var f: = - global_transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD



func _prone_side() -> Vector3:
	if prone == null or absf(prone.lean) < 0.001:
		return Vector3.ZERO
	return prone.right() * prone.lean



func muzzle_visual() -> Vector3:
	if _gun_fires():
		return on_gun.muzzle_point()
	if _muzzle:
		return _muzzle.global_position
	return eye_position()





func _gun_fires() -> bool:
	return gun_act == GUN_MOUNT.Act.ON and on_gun != null and is_instance_valid(on_gun)\
	and on_gun.has_method("muzzle_point") and MgNest.gun_fire_on






func muzzle_origin(toward: Vector3) -> Vector3:
	if _gun_fires():
		return on_gun.muzzle_point()

	if gun_blind_until_ms > 0 and gun_blind_now():
		return mounted_muzzle(toward)
	if blind_fire:
		return blind_muzzle(toward)





	if weapon_mounted():
		return mounted_muzzle(toward)
	var e: = eye_position()
	var d: = toward - e
	if d.length_squared() < 0.01:
		return e
	return e + d.normalized() * 0.3 - Vector3.UP * 0.08


func mounted_muzzle(toward: Vector3) -> Vector3:
	var d: = toward - mount_at
	if d.length_squared() < 0.01:
		d = - global_transform.basis.z
	d = d.normalized()

	var basis: = Basis.looking_at( - d, Vector3.UP)
	var foot_to_muzzle: = Vector3(0.0, LMG_BIPOD_DROP + 0.065, 
		0.88 - LMG_BIPOD_Z)
	return mount_at + Vector3.UP * (SoldierPose.MOUNT_FOOT_CLEAR * MODEL_SCALE)\
	+ basis * foot_to_muzzle




func blind_on_ledge() -> bool:
	return SoldierPose.ledge_on and BlindFireAnim.enabled and brace_at.x < INF\
	and not (lean_target > SoldierPose.SIDE_BLIND_LEAN * 0.5 and lean_axis.length_squared() > 0.01)


const LEDGE_MUZZLE_UP: = 0.16
const LEDGE_MUZZLE_FWD: = 0.42




func _ledge_bore(toward_flat: Vector3, wander_yaw: float) -> Array:
	var lipb: = Vector3(brace_at.x - global_position.x, 0.0, brace_at.z - global_position.z)
	var out: = lipb.normalized() if lipb.length_squared() > 0.0004 else toward_flat
	var turn: = clampf(out.signed_angle_to(toward_flat, Vector3.UP), 
		- SoldierPose.LEDGE_TURN_MAX, SoldierPose.LEDGE_TURN_MAX)
	return [out, out.rotated(Vector3.UP, turn + wander_yaw)]



func _ledge_dir(dir: Vector3, shot_time: int) -> Vector3:
	var wv: = _pose.ledge_wander(shot_time) if _pose != null else Vector3.ZERO
	var flat: = Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() < 0.0001:
		return dir
	var bore: Vector3 = _ledge_bore(flat.normalized(), wv.x)[1]
	var elev: = asin(clampf(dir.y, -1.0, 1.0)) + wv.y
	return (bore * cos(elev) + Vector3.UP * sin(elev)).normalized()













func blind_muzzle(toward: Vector3) -> Vector3:

	if BLIND_TAKE.enabled and BLIND_TAKE.ready() and BLIND_BODY.owns(self):
		return BLIND_BODY.muzzle(self, toward)
	var out: = toward - global_position
	out.y = 0.0
	if out.length_squared() < 0.01:
		out = - global_transform.basis.z
	out = out.normalized()




	if SoldierPose.ledge_on and BlindFireAnim.enabled and brace_at.x == INF:
		var right: = body_right()
		right.y = 0.0
		right = right.normalized()
		var d: = 0.0
		if lean_target > 0.01 and lean_axis.length_squared() > 0.01:
			d = Vector3(lean_axis.x, 0.0, lean_axis.z).normalized().dot(right)
		var sgn: = signf(d) if absf(d) > 0.05 else 1.0
		var low_s: = smoothstep(0.12, 0.55, crouch_amount)
		return global_position + Vector3.UP * lerpf(SIDE_MUZZLE_UP, FRONT_MUZZLE_UP_LOW, low_s)\
		+ right * sgn * lerpf(FRONT_MUZZLE_SIDE, SIDE_MUZZLE_OUT, smoothstep(0.0, 0.35, absf(d)))\
		+ out * SIDE_MUZZLE_FWD


	if lean_target > SoldierPose.SIDE_BLIND_LEAN * 0.5 and lean_axis.length_squared() > 0.01:
		var across: = Vector3(lean_axis.x, 0.0, lean_axis.z).normalized()
		return global_position + Vector3.UP * SIDE_MUZZLE_UP + across * SIDE_MUZZLE_OUT\
		+ out * SIDE_MUZZLE_FWD
	if blind_on_ledge():
		var wv: = _pose.ledge_wander(SimClock.ms()) if _pose != null else Vector3.ZERO
		var b: = _ledge_bore(out, wv.x)
		var m: Vector3 = brace_at + Vector3.UP * LEDGE_MUZZLE_UP\
		+ b[0] * SoldierPose.LEDGE_OVER + b[1] * LEDGE_MUZZLE_FWD
		if mass_crown.x < INF:
			m.y = maxf(m.y, mass_crown.y + BLIND_LIP_UP)
		return m
	if TrenchRuns.polish_on and BlindFireAnim.enabled:



		var low: = smoothstep(0.12, 0.55, maxf(crouch_amount, 1.0 if seated else 0.0))
		var age: = maxf((SimClock.ms() - _blind_started_msec) * 0.001, 0.0)
		out = out.rotated(Vector3.UP, BlindFireAnim.sweep(age, blind_style))
		var height: = lerpf(2.16, 1.77, low)
		var reach: = out * 0.44
		if SoldierPose.blind_hold_on:
			var held: = BLIND_HOLD_MUZZLE.lerp(BLIND_HOLD_MUZZLE_LOW, low)
			height = held.x
			reach = out * held.y + Vector3.UP.cross(out) * held.z
		if brace_at.x < INF:
			height = maxf(height, brace_at.y - global_position.y + BLIND_LIP_UP)



		if SoldierPose.blind_hold_on and mass_crown.x < INF:
			height = maxf(height, mass_crown.y - global_position.y + BLIND_LIP_UP)
		return global_position + Vector3.UP * height + reach






	if brace_at.x < INF:
		return brace_at + Vector3.UP * BLIND_LIP_UP + out * BLIND_LIP_OUT
	return global_position + Vector3.UP * BLIND_MUZZLE_H + out * BLIND_MUZZLE_OUT




func follow(new_path: PackedVector3Array, speed: float) -> void :

	if posture != 0:
		speed = DIRECT_STANCE.pace(self, speed)
	if mount_log and cls.has_bipod and mount_progress > MOUNT_FREE_AT:
		_mount_log_route("follow %.2f m/s %.1f m" % [speed, 
			global_position.distance_to(new_path[new_path.size() - 1]) if new_path.size() > 0 else 0.0])



	if prone != null and prone.active():
		if speed <= CRAWL_ORDER and prone.lying():
			prone.crawl(new_path, clampf(suppression * 1.3, 0.0, 1.0), false)
			move_speed = speed
			return
		if speed <= CRAWL_ORDER and prone.phase != ProneBody.Phase.GETTING_UP:

			prone.crawl_on_landing(new_path, clampf(suppression * 1.3, 0.0, 1.0))
			move_speed = speed
			return
		prone.get_up(clampf(speed / RUN_SPEED, 0.2, 1.0), speed >= RUN_SPEED * 0.75)



	if cover_entry_active():
		cancel_cover_entry()
	end_station()
	path = _channel_bound(new_path) if below else new_path


	if TacticalMap.route_copies:
		path = path.duplicate()
	path_index = 0
	move_speed = speed
	route_goal = Vector3.INF
	route_serial += 1
	_vault_start = global_position



	if stairs != null and not StairWalk.old_replan:
		stairs.replan = false


	if stairs != null and bool(stairs.get("grand")) and (new_path.is_empty()
			or (new_path[0] as Vector3).distance_to(stairs.goal) > 0.6):
		stairs = null













static var channel_guard_on: = not UserArgs.args.has("--nochannelguard")
static var channel_bound_legs: = 0




static var old_tunnel_paths: = UserArgs.args.has("--oldtunnelpaths")


static var old_tunnel_push: = UserArgs.args.has("--oldtunnelpaths") or UserArgs.args.has("--oldtunnelpush")


func _channel_bound(p: PackedVector3Array) -> PackedVector3Array:
	if not channel_guard_on or game == null or p.is_empty():
		return p
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn) or tn.get("tmap") == null:
		return p
	var out: = PackedVector3Array()
	var prev: = global_position
	var tm: TunnelMap = null if old_tunnel_paths else tn.tmap
	for i in p.size():
		var w: Vector3 = p[i]
		if w.y < TunnelNet.BELOW_Y and prev.y < TunnelNet.BELOW_Y:
			if tm != null:
				if not tm.floor_clear(w, 0.0):
					var wc: Vector2i = tm.cell_for(w)
					if wc != TrenchNet.NONE:
						w = tm.floor_near(w, wc)
						if not TickCrew.phase or TickCrew.tally(&"Soldier.channel_bound_legs"):
							channel_bound_legs += 1
			elif not tn.in_channel(w, 0.0):
				var moved: Vector3 = tn.nearest_channel_point(w, TacticalMap.SOLDIER_RADIUS)
				if tn.in_channel(moved, 0.0):
					w = moved
					if not TickCrew.phase or TickCrew.tally(&"Soldier.channel_bound_legs"):
						channel_bound_legs += 1

			if not (tm.line_clear(prev, w, 0.15, i > 0) if tm != null else tn.line_in_channel(prev, w, 0.15)):
				var tmap: TacticalMap = tn.tmap


				var ok: bool = tmap.last_path_ok
				var failed: bool = tmap.last_path_failed
				var deferred: bool = tmap.last_path_deferred
				var leg: PackedVector3Array = tmap.find_path(prev, w)
				tmap.last_path_ok = ok
				tmap.last_path_failed = failed
				tmap.last_path_deferred = deferred
				if not leg.is_empty():
					out.append_array(leg)

					prev = w if tm == null else leg[leg.size() - 1]
					if not TickCrew.phase or TickCrew.tally(&"Soldier.channel_bound_legs"):
						channel_bound_legs += 1
					continue
		out.append(w)
		prev = w
	return out




const CRAWL_ORDER: = 0.7


func halt() -> void :



	if stairs != null and bool(stairs.get("grand")):
		stairs = null
	if prone != null and prone.lying():
		if ProneTactics.log_on and prone.on_route():
			var st: = get_stack()
			var who: = []
			for i in range(1, mini(st.size(), 5)):
				who.append("%s:%d" % [str(st[i].function), int(st[i].line)])
			print("[pronelog] %s BODY crawl halted by %s" % [name, " < ".join(who)])
		prone.stop_crawl()
	cancel_cover_entry()
	end_station()
	path.clear()
	path_index = 0
	route_serial += 1


func is_moving() -> bool:






	return cover_entry_active() or path_index < path.size() or keeping_station()







func stowed() -> bool:
	return carrier != null and not on_hull











func drive_carried(v: Vector3) -> void :
	_planar_velocity = Vector3(v.x, 0.0, v.z)
	_carried_drive = _planar_velocity






var bay_hidden: = false




var fog_hidden: = false

static var bay_fog_old: bool = UserArgs.args.has("--oldbayfog")


func set_bay_hidden(h: bool) -> void :
	bay_hidden = h
	visible = not h and (bay_fog_old or not fog_hidden)






var carried_crouch: = -1.0






var _carried_drive: = Vector3.ZERO


func face(dir: Vector3, at_once: = false) -> void :
	if cover_entry_active():
		return




	if dive_clip != null and DiveTake.on and not dead and not downed and _tick_n - _dive_tick <= DIVE_STALE_TICKS:
		return






	if BodyTempo.goals_on and not at_once and not quick_face:
		dir = BodyTempo.react(dir, desired_facing, _react_pend, _alert_w)
	desired_facing = dir
	_face_told = Engine.get_physics_frames()



var _react_pend: = {}

var quick_face: = false









func face_travel() -> void :
	var f: = _route_dir


	if _daze_turn != 0.0 and f != Vector3.ZERO:
		f = f.rotated(Vector3.UP, _daze_turn)
	var v: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)
	var sp: = v.length()
	if sp >= 2.0:


		f = v / sp
	elif sp > 0.05:
		var vd: = v / sp
		if f == Vector3.ZERO:
			f = vd
		else:
			var k: = smoothstep(0.7, 2.0, sp)
			var m: = f * (1.0 - k) + vd * k
			f = m.normalized() if m.length_squared() > 0.0001\
			else (vd if k > 0.5 else f)
	if f.length_squared() < 0.0001:
		return
	face(f, true)
	_travel_face_frame = Engine.get_physics_frames()





var _face_told: = -1000000

















func _faces_travel() -> bool:
	if brain != null and not brain.get("suspended"):
		return false
	if stretcher_role == StretcherRole.REAR or drag_target != null:
		return false
	return Engine.get_physics_frames() - _face_told > 2


func set_stance(c: float) -> void :
	if cover_entry_active():
		return


	if RIFLE_LOCO_TAKE.enabled and RIFLE_LOCO_BODY.in_drill(self):
		c = 0.0

	if posture != 0:
		c = DIRECT_STANCE.crouch_of(self)
	crouch_target = clampf(c, 0.0, 1.0)








func set_brace(at: Vector3, on: bool) -> void :
	if cover_entry_active():
		return
	brace_at = at
	bracing = on












func set_cover_mass(cp: CoverPoint) -> void :
	if cp == null or cp.mass_lip.x == INF:
		mass_lip = Vector3.INF
		mass_crown = Vector3.INF
		mass_edge = Vector3.INF
		mass_depth = INF
		mass_out = Vector3.ZERO
		return
	mass_lip = cp.mass_lip
	mass_crown = cp.mass_crown
	mass_edge = cp.mass_edge
	mass_depth = cp.mass_depth
	mass_out = cp.normal






func set_weapon_mount(on: bool, clearance: = 0.2, 
		support: = Vector3.INF) -> void :
	if cover_entry_active() and on:
		return
	mounting_weapon = on and cls.has_bipod and brace_at.x < INF
	if mounting_weapon:
		mount_height = maxf(clearance, LMG_BIPOD_DROP + 0.02)
		mount_at = support if support.x < INF else brace_at
		var reach: = mount_at - brace_at
		reach.y = 0.0
		_mount_support_reach = reach.length()








func snatch_gun() -> void :
	if not cls.has_bipod:
		return
	mounting_weapon = false
	if mount_progress > MOUNT_FREE_AT:
		mount_progress = MOUNT_FREE_AT
		_update_bipod_visual(mount_progress)
		_update_lmg_controls(mount_height, _mount_support_reach, mount_progress)











var gun_blind_until_ms: = 0


var gun_blind_from_ms: = 0




func gun_planted() -> bool:
	return cls.has_bipod and mounting_weapon and mount_progress >= 0.92 and mount_at.x < INF\
	and not dead and not downed and not throwing and not firing_rpg and not cover_entry_active()\
	and Vector2(_planar_velocity.x, _planar_velocity.z).length() < 0.22


func gun_blind_now() -> bool:
	return gun_blind_until_ms > SimClock.ms() and gun_planted()


func weapon_mounted() -> bool:
	return cls.has_bipod and mounting_weapon and mount_progress >= 0.92\
	and bracing and brace_at.x < INF and mount_at.x < INF and not blind_fire\
	and not dead and not downed and not throwing and not firing_rpg\
	and not cover_entry_active()\
	and Vector2(_planar_velocity.x, _planar_velocity.z).length() < 0.22


func set_lean(axis: Vector3, amount: float) -> void :
	if cover_entry_active():
		return

	if prone != null and prone.active():
		prone.set_lean(axis, amount)
		lean_target = 0.0
		return
	if amount > 0.001 and axis.length_squared() > 0.001:
		lean_axis = axis.normalized()
	lean_target = clampf(amount, 0.0, 1.0)























const AIM_CLEAR_INTERVAL: = 0.12
const AIM_CLEAR_RANGE: = 2.6

func aim(at: Vector3, delta: float, known_clear: = false) -> void :

	if aim_held_to >= 0:
		if aim_held_to >= Engine.get_physics_frames():
			return
		aim_held_to = -1
	if (traversing_trench() or traversing_ladder()) or cover_entry_active():
		stop_aiming()
		return
	if aiming and aim_point.distance_to(at) < 2.0:
		_aim_settle = minf(_aim_settle + delta, 1.6)
	else:
		_aim_settle = 0.0
	aiming = true

	_aim_clear_t -= delta
	if _aim_clear_t <= 0.0:
		_aim_clear_t = AIM_CLEAR_INTERVAL
		_aim_obstructed = false



		if not blind_fire and not known_clear:
			var o: = muzzle_origin(at)
			var d: = at - o
			if d.length_squared() > 0.01:
				var space: = get_world_3d().direct_space_state
				var q: = PhysicsRayQueryParameters3D.create(
					o, o + d.normalized() * AIM_CLEAR_RANGE, LAYER_WORLD, [get_rid()])
				q.collide_with_areas = false
				_aim_obstructed = not space.intersect_ray(q).is_empty()

	if BodyTempo.joins_on:
		_note_aim_line(at)
	aim_point = at
	if _aim_obstructed:










		aiming = false
		_aim_settle = 0.0


func stop_aiming() -> void :
	aiming = false
	_aim_settle = 0.0






var aim_held_to: = -1


func hold_aim(at: Vector3, delta: float) -> void :
	aim_held_to = -1
	aim(at, delta, true)
	aim_held_to = Engine.get_physics_frames() + 1










func _tick_mounted_weapon(delta: float) -> void :
	_fire_cd = maxf(0.0, _fire_cd - delta)
	if reloading:
		_reload_t -= delta
		if _reload_t <= 0.0:
			reloading = false
			if spare_mags > 0:
				spare_mags -= 1
				ammo = cls.mag_size
				if game:
					game.on_sound(self, global_position, Game.Sfx.RELOAD)
	elif needs_reload():
		start_reload()
	if jam_state != JAM_DRILL.State.NONE:
		JAM_DRILL.tick(self, delta)



const RIFLE_SLUNG: = preload("res://scripts/units/rifle_slung.gd")


func can_fire() -> bool:
	return not dead and not in_melee and not surrendered and not reloading\
	and ammo > 0 and _fire_cd <= 0.0 and jam_state == JAM_DRILL.State.NONE\
	and not throwing and not (traversing_trench() or traversing_ladder()) and not cover_entry_active()\
	and ( not mounting_weapon or weapon_mounted() or gun_blind_now())\
	and not duck_holds_fire() and GUN_MOUNT.hands_free(self)\
	and (prone == null or not prone.active() or prone.can_fire())\
	and (cover_body == null or cover_body.can_fire())\
	and not RIFLE_SLUNG.on_back(_pose) and not (RIFLE_SLUNG.on and rifle_down)


func needs_reload() -> bool:
	return ammo <= 0 and not reloading and spare_mags > 0




func dry() -> bool:
	return ammo <= 0 and spare_mags <= 0


func start_reload() -> void :
	if reloading or ammo == cls.mag_size or spare_mags <= 0 or cover_entry_active():
		return

	if prone != null and prone.active() and not prone.lying():
		return


	if jam_state == JAM_DRILL.State.DRILL:
		return
	clear_jam()
	reloading = true
	_reload_t = cls.reload_time
	if prone != null and prone.lying():
		_reload_t = cls.reload_time * ProneBody.RELOAD_SLOW






func jammed() -> bool:
	return jam_state != JAM_DRILL.State.NONE





func jam_now() -> void :
	if jammed() or net_puppet or not JAM_DRILL.enabled:
		return
	jam_n += 1
	JAM_DRILL.count(self, 0)
	_jam_deal = null
	jam_state = JAM_DRILL.State.STUCK
	jam_t = 0.0
	jam_down = brain != null and brain.has_method("jam_wants_down")\
	and bool(brain.jam_wants_down())
	if game:
		game.on_sound(self, global_position, Game.Sfx.JAM_DRY)




func clear_jam() -> void :
	jam_state = JAM_DRILL.State.NONE
	jam_t = 0.0
	jam_down = false




func jam_deal():

	var n: = jam_n & 255
	if _jam_deal == null or _jam_deal.n != n:
		_jam_deal = JAM_DRILL.deal(jam_seed(), n, 
			JAM_DRILL.family_of(Game.faction_of(team)))
	return _jam_deal



func jam_seed() -> int:
	if _jam_seed < 0:
		_jam_seed = absi(hash(String(name)))
	return _jam_seed




func _jam_event(kind: int) -> void :
	match kind:
		JAM_DRILL.Ev.SLAP:
			if game:
				game.on_sound(self, global_position, Game.Sfx.JAM_SLAP)
		JAM_DRILL.Ev.RACK:
			ammo = maxi(ammo - 1, 0)
			if game:
				game.on_sound(self, global_position, Game.Sfx.JAM_RACK)





func _push_jam() -> void :
	var on: = jam_state == JAM_DRILL.State.DRILL and not dead and not downed
	_pose.jam_on = on
	if on:
		_pose.jam_clock = jam_t
		_pose.jam_deal = jam_deal()





static var puppet_jam_drills: = 0
var _jam_was_on: = false




func resupply(mag_count: int, nades: int) -> bool:
	var took: = false
	if spare_mags < cls.mags:
		spare_mags = mini(cls.mags, spare_mags + mag_count)
		took = true
	if grenades < cls.grenades or kit_nades < cls.kit_extra():

		if take_nades(nades * (SoldierClass.KIT_GRENADES if SoldierClass.kit_on else 1)) > 0:
			took = true



	if smokes < smokes_issued and (nades > 0 or SoldierClass.kit_on):
		smokes = smokes_issued
		took = true




	if rocket_box_on and nades > 0 and cls.rockets > 0 and rockets < cls.rockets:
		rockets = cls.rockets
		_refresh_rocket_kit()
		took = true




	if nades > 0 and drones_short():
		drone_op.drones_left = DroneOperator.DRONES
		took = true
	if took and game:
		game.on_sound(self, global_position, Game.Sfx.RESUPPLY)
	return took



static var rocket_box_on: bool = not UserArgs.args.has("--oldrocketbox")

static var drone_box_on: bool = not UserArgs.args.has("--olddronebox")





func drones_short() -> bool:
	return drone_box_on and drone_op != null and is_instance_valid(drone_op) and drone_op is DroneOperator\
	and int(drone_op.drones_left) < DroneOperator.DRONES

















static var own_cover_on: = not UserArgs.args.has("--oldcoverfire")




const OWN_COVER_R: = 3.0


const OWN_COVER_AT: = 0.6



const OWN_COVER_AIMED: = 1.5


static var own_cover_moved: = 0
static var own_cover_held: = 0















static var eye_line_on: = not UserArgs.args.has("--oldeyeline")

const EYE_LINE_SHORT: = 2.0
const EYE_LINE_REACH: = 45.0


static var eye_line_short: = 0
static var eye_line_moved: = 0




func _past(res2: Dictionary, from2: Vector3, at: Vector3) -> bool:
	return res2.is_empty() or res2.collider is Soldier or res2.collider is Vehicle\
	or from2.distance_to(res2.position) >= from2.distance_to(at) - EYE_LINE_SHORT



func _short_on_solid(res: Dictionary, origin: Vector3, at: Vector3) -> bool:
	if res.is_empty() or res.collider is Soldier or res.collider is Vehicle:
		return false
	var p: Vector3 = res.position
	var d: = origin.distance_to(p)
	return d > OWN_COVER_R and d < EYE_LINE_REACH and d < origin.distance_to(at) - EYE_LINE_SHORT



func _own_cover(res: Dictionary, at: Vector3) -> bool:
	if res.is_empty() or res.collider is Soldier:
		return false
	var p: Vector3 = res.position
	if Vector2(p.x - global_position.x, p.z - global_position.z).length() > OWN_COVER_R\
	or p.distance_to(at) < OWN_COVER_AT:
		return false
	var c = res.collider
	return not (c is Vehicle and not c.dead and c.team != team)














func fire_at(at: Vector3, wildness: = 1.0, reach: = MUZZLE_RANGE) -> void :



	if not MindDials.on or game == null:
		_fire_round(at, wildness, reach)
		return
	var _tr: int = game._prof_begin()
	_fire_round(at, wildness, reach)
	if _tr > 0:
		game._prof_end(&"act_rounds", _tr)











static var blind_level_on: = not UserArgs.args.has("--oldblinddive")
const BLIND_UP_SHARE: = 0.6
const BLIND_UNDER: = 0.012
const BLIND_OVER: = 0.2


const BLIND_CONE_WILD: = 0.1
const BLIND_CONE_CALM: = 0.06


const BLIND_WILD_UP: = 0.035


func _blind_level(dir: Vector3, origin: Vector3, at: Vector3, wild: = false) -> Vector3:
	var line: = at - origin
	var flat: = Vector3(dir.x, 0.0, dir.z)
	if line.length_squared() < 0.01 or flat.length_squared() < 0.0001:
		return dir
	var line_pitch: = atan2(line.y, Vector2(line.x, line.z).length())
	var off: = (atan2(dir.y, flat.length()) - line_pitch) * BLIND_UP_SHARE
	if off < - BLIND_UNDER:
		off = - BLIND_UNDER * 2.0 - off
	if wild:
		off += BLIND_WILD_UP
	off = minf(off, BLIND_OVER)
	var pitch: = line_pitch + off
	return (flat.normalized() * cos(pitch) + Vector3.UP * sin(pitch)).normalized()





func _blind_drawn_low() -> bool:


	var settle: int = SIDE_SETTLE_GUN_MS if cls != null and cls.has_bipod else SIDE_SETTLE_MS
	return SimClock.ms() - _blind_started_msec < settle


const SIDE_SETTLE_MS: = 650
const SIDE_SETTLE_GUN_MS: = 1250


func _fire_round(at: Vector3, wildness: = 1.0, reach: = MUZZLE_RANGE) -> void :
	if not can_fire():
		return

	if fire_rule != 0 and not DIRECT_STANCE.may_fire(self):
		return


	if recon_team != null and RECON_STEALTH.holds(self, at):
		return


	if lip_body != null and not lip_body.can_fire():
		return


	if crouch_body != null and not crouch_body.can_fire():
		return



	var on_the_gun: = _gun_fires()




	if BodyTempo.face_gate_on and not blind_fire and not on_the_gun and carrier == null\
	and (prone == null or not prone.active())\
	and not BodyTempo.faces( - global_transform.basis.z, global_position, at):
		return



	if BodyTempo.joins_on and not blind_fire and not on_the_gun and carrier == null:
		_note_aim_line(at)
		if aim_swing_left() > 0.0:
			return





	var settled: = _aim_settle
	if cls.ballistic and not recon_round and SNIPER_BALLISTICS.on:
		var held: float = SNIPER_BALLISTICS.held_on(self, at)
		if held < cls.settle_time and not SNIPER_BALLISTICS.hurried(self):
			return
		settled = maxf(settled, held)
	if not on_the_gun and JAM_DRILL.rolls(self):
		jam_now()
		return


	if recon_team == null or not RECON_STEALTH.quiet_shot(self):
		give_away()
	var origin: = muzzle_origin(at)



	var ballistic: bool = cls.ballistic and SNIPER_BALLISTICS.on and game != null\
	and not on_the_gun
	if ballistic:
		at = SNIPER_BALLISTICS.lay(self, origin, at)
	var dir: = (at - origin).normalized()
	if blind_fire and BlindFireAnim.enabled:


		var shot_time: = SimClock.ms()
		if BLIND_TAKE.enabled and BLIND_TAKE.ready() and BLIND_BODY.owns(self):



			if not BLIND_BODY.can_fire(self) or not BLIND_BODY.faces(self, at):
				return
			var b: Vector3 = BLIND_BODY.bore(self, at)
			var flat: = Vector3(b.x, 0.0, b.z)
			var to: = Vector3(dir.x, 0.0, dir.z)
			if flat.length_squared() > 0.0001 and to.length_squared() > 0.0001:
				var yaw: = to.signed_angle_to(flat, Vector3.UP)
				var elev: = asin(clampf(dir.y, -1.0, 1.0)) + 0.5 * (asin(clampf(b.y, -1.0, 1.0)) - BLIND_TAKE.pitch)
				var h: = to.normalized().rotated(Vector3.UP, yaw)
				dir = (h * cos(elev) + Vector3.UP * sin(elev)).normalized()
		elif TrenchRuns.polish_on and shot_time - _blind_started_msec < 350:
			return
		elif BLIND_BODY.gate_on and _blind_drawn_low():

			return
		elif blind_on_ledge():
			dir = _ledge_dir(dir, shot_time)
		elif SoldierPose.side_toe_on and BLIND_BODY.gate_on and BLIND_BODY._side_of(self):



			dir = dir.rotated(Vector3.UP, BlindFireAnim.sweep((shot_time - _blind_started_msec) * 0.001, 
				blind_style if TrenchRuns.polish_on else -1.0) * SoldierPose.SIDE_SWEEP)
		else:
			dir = dir.rotated(Vector3.UP, BlindFireAnim.sweep((shot_time - _blind_started_msec) * 0.001, 
				blind_style if TrenchRuns.polish_on else -1.0))








	var posted: bool = TRENCH_REST.at_post(self)
	var spread: float = AIM_CONE.spread(cls, suppression, 
		Vector2(_planar_velocity.x, _planar_velocity.z).length(), 
		settled * TRENCH_REST.settle_k(posted), crouch_amount, 
		prone != null and prone.lying(), weapon_mounted(), stagger, wildness, aim_spread, 
		TRENCH_REST.cone_k(self, posted))

	if ballistic and recon_round:
		spread = SNIPER_BALLISTICS.RIFLE_SPREAD





	var gun_blind: = gun_blind_until_ms > 0 and gun_blind_now()
	var wild_round: = wildness >= BLIND_SPREAD - 0.01
	if (blind_fire or gun_blind) and blind_level_on:
		spread = minf(spread, BLIND_CONE_WILD if wild_round else BLIND_CONE_CALM)
	if InfantryFight.tally_rounds:
		InfantryFight.note_cone(origin, at, spread, settled, cls.settle_time, prone != null and prone.lying(), 
			Vector2(_planar_velocity.x, _planar_velocity.z).length(), wildness, suppression, 
			(brain.state_name() if brain != null else "-") + (" blind" if blind_fire else (" hip" if wildness >= HIPFIRE_SPREAD else "")))



	if reach == MUZZLE_RANGE and TRENCH_REST.round_reach_on:
		reach = maxf(MUZZLE_RANGE, cls.sight_range
			* (TRENCH_REST.REACH if posted and TRENCH_REST.reach_on else 1.0) + TRENCH_REST.ROUND_PAST)


	if brain != null and brain.roof_k > 1.0 and reach >= MUZZLE_RANGE:
		reach = maxf(reach, cls.sight_range * brain.roof_k + TRENCH_REST.ROUND_PAST)

	dir = (dir + Vector3(
		randfn(0.0, spread), randfn(0.0, spread * 0.75), randfn(0.0, spread))).normalized()

	if blind_fire and TrenchRuns.polish_on:

		var front: = Vector3(at.x - origin.x, 0, at.z - origin.z).normalized()
		var flat: = Vector3(dir.x, 0, dir.z).normalized()
		var yaw: = clampf(front.signed_angle_to(flat, Vector3.UP), - PI * 0.25, PI * 0.25)
		var y: = dir.y


		if at.y >= global_position.y + 1.4:
			y = maxf(y, 0.025)


		elif SoldierBrain.pin_more_on and Vector2(at.x - origin.x, at.z - origin.z).length() > InfantryFight.BLIND_REACH:
			y = maxf(y, (at - origin).normalized().y)
		dir = (front.rotated(Vector3.UP, yaw) + Vector3.UP * y).normalized()
	if (blind_fire or gun_blind) and blind_level_on:
		dir = _blind_level(dir, origin, at, wild_round)
	var to: = origin + dir * reach
	var space: = get_world_3d().direct_space_state



	var q: = PhysicsRayQueryParameters3D.create(origin, to, LAYER_WORLD | LAYER_SOLDIER | IndGlass.LAYER, [get_rid()])


	if hull_body != null:
		var past: Array[RID] = [get_rid()]
		hull_body.fire_excludes(past)
		q.exclude = past
	q.collide_with_areas = false
	q.hit_from_inside = blind_fire and TrenchRuns.polish_on
	var res: = space.intersect_ray(q)
	if not res.is_empty() and res.collider is IndGlass:
		res = (res.collider as IndGlass).round_meets(self, space, q, res)
	if blind_fire and TrenchRuns.polish_on and not res.is_empty()\
	and not (res.collider is Soldier) and origin.distance_to(res.position) < 3.0:


		_fire_cd = 0.08

		blind_walled += 1
		return


	if own_cover_on and not blind_fire and not on_the_gun and _own_cover(res, at):
		var eye: = eye_position()
		var line: = at - eye
		var from_eye: = eye + line.normalized() * 0.3 if line.length_squared() > 0.01 else eye
		q.from = from_eye
		q.to = from_eye + dir * reach
		res = space.intersect_ray(q)
		var clean: = (at - from_eye).normalized()
		if _own_cover(res, at):



			var mirrored: = (clean * 2.0 - dir).normalized()
			q.to = from_eye + mirrored * reach
			res = space.intersect_ray(q)
			dir = mirrored
		if _own_cover(res, at) and wildness <= OWN_COVER_AIMED:


			dir = clean
			q.to = from_eye + dir * reach
			res = space.intersect_ray(q)
		if _own_cover(res, at):
			if not TickCrew.phase or TickCrew.tally(&"Soldier.own_cover_held"):
				own_cover_held += 1
			_fire_cd = 0.08
			return
		if not TickCrew.phase or TickCrew.tally(&"Soldier.own_cover_moved"):
			own_cover_moved += 1
		origin = from_eye
		to = q.to
	elif not blind_fire and not on_the_gun and not ballistic and _short_on_solid(res, origin, at):

		if not TickCrew.phase or TickCrew.tally(&"Soldier.eye_line_short"):
			eye_line_short += 1
		var eye2: = eye_position()
		var line2: = at - eye2
		var from2: = eye2 + line2.normalized() * 0.3 if line2.length_squared() > 0.01 else eye2
		var res2: = res
		var dir2: = dir
		if eye_line_on:
			q.from = from2
			q.to = from2 + dir * reach
			res2 = space.intersect_ray(q)
			if not res2.is_empty() and res2.collider is IndGlass:
				res2 = (res2.collider as IndGlass).round_meets(self, space, q, res2)
			if not _past(res2, from2, at):


				var clean2: = (at - from2).normalized()
				dir2 = (clean2 * 2.0 - dir).normalized()
				q.to = from2 + dir2 * reach
				res2 = space.intersect_ray(q)
				if not res2.is_empty() and res2.collider is IndGlass:
					res2 = (res2.collider as IndGlass).round_meets(self, space, q, res2)


		if eye_line_on and _past(res2, from2, at):
			res = res2
			dir = dir2
			origin = from2
			to = q.to
			if not TickCrew.phase or TickCrew.tally(&"Soldier.eye_line_moved"):
				eye_line_moved += 1
		else:
			q.from = origin
			q.to = to


	if not ballistic:
		res = ROUND_MEET.resolve(space, q, res, dir)
	_fire_cd = cls.fire_interval
	blind_walled = 0



	if blind_fire and _fire_cd > BLIND_SEMI_CD and BLIND_BODY.burst_fired_on and not cls.ballistic\
	and BLIND_TAKE.enabled and BLIND_TAKE.ready() and BLIND_BODY.owns(self):
		_fire_cd = BLIND_SEMI_CD
	ammo -= 1
	_rounds_out += 1
	fired_ms = SimClock.ms()
	last_shot_kind = 1 if blind_fire or gun_blind else (2 if wildness >= HIPFIRE_SPREAD else 0)
	if _pose != null:


		_pose.record_shot(SimClock.ms())
		if blind_fire:
			_pose.record_blind_shot(SimClock.ms())
	if ballistic:

		if crew_ticked and TickCrew.phase:
			crew_out.append(_fire_flight.bind(origin, dir, res, to))
			return
		_fire_flight(origin, dir, res, to)
		return
	if crew_ticked and TickCrew.phase:
		crew_out.append(_fire_land.bind(at, wildness, origin, dir, res, to, on_the_gun, posted))
		return
	_fire_land(at, wildness, origin, dir, res, to, on_the_gun, posted)





func _fire_land(at: Vector3, wildness: float, origin: Vector3, dir: Vector3, res: Dictionary, to: Vector3, 
		on_the_gun: bool, posted: bool) -> void :
	var end: = to
	var hit_normal: = - dir
	var victim: Node = null



	var airframe: Vehicle = null
	var did_hit: = res.size() > 0
	if res:
		end = res.position

		if InfantryFight.tally_rounds:
			InfantryFight.note_round(origin, end, at, res.collider)
		hit_normal = res.normal
		var c = res.collider









		if c is Soldier and not c.dead and not c.in_melee and not c.surrendered:
			victim = c
		elif c is Vehicle and c.heli != null and not c.dead:


			var on: Vector3 = c.airframe_strike(origin, end)
			if on == Vector3.INF:
				did_hit = false
			else:
				airframe = c
				end = on
		elif c is Vehicle and c.kind == Vehicle.Kind.UGV and not c.dead and c.team != team:


			Vehicle.UGV_HULL.round_hit(c, SoldierBrain.UGV_FIRE.TRIPOD_WORTH if on_the_gun
				else SoldierBrain.UGV_FIRE.worth(cls.damage), origin, self)





	var draw_from: = origin if (weapon_mounted() or on_the_gun) else muzzle_visual()
	if game:





		game.flash_light(draw_from + (Vector3.UP * GUN_FLASH_LIFT if on_the_gun else Vector3.ZERO), 
			cls.tracer_color, cls.muzzle_energy)



	var bomber: Bomber = null
	if victim == null and airframe == null and game != null:
		var bh: = AirTarget.bomber_on_round(game, origin, end, team)
		if not bh.is_empty():
			bomber = bh[0]
			end = bh[1]
			hit_normal = - dir
			did_hit = true
	if victim and victim.team != team:


		victim.take_damage(cls.damage * TRENCH_REST.damage_k(self, posted, wildness), self)
	if airframe != null and airframe.team != team:
		airframe.take_fire(cls.air_damage, origin)
	if bomber != null:
		bomber.hit_by = self
		bomber.take_fire(cls.air_damage, origin)
	if game:
		game.on_shot(self, draw_from, end, victim, hit_normal, did_hit, 
			_rounds_out % maxi(cls.tracer_every, 1) == 0, airframe != null or bomber != null)
		game.on_sound(self, draw_from, Game.Sfx.SHOT)

	fired.emit(self, draw_from, end, victim)






func _fire_flight(origin: Vector3, dir: Vector3, res: Dictionary, to: Vector3) -> void :
	var draw_from: = muzzle_visual()
	var ahead: Vector3 = res.position if not res.is_empty() else to
	game.flash_light(draw_from, cls.tracer_color, cls.muzzle_energy)
	game.on_shot(self, draw_from, ahead, null, - dir, false, 
		_rounds_out % maxi(cls.tracer_every, 1) == 0, false, 1)
	game.on_sound(self, draw_from, Game.Sfx.SHOT)
	SNIPER_BALLISTICS.launch(self, origin, dir, draw_from)










func _die_riding(from: Node) -> void :
	hp = 0.0
	if _tree != null:
		_tree.set("parameters/hit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	if game:
		game.on_sound(self, chest_position(), Game.Sfx.FLESH)
	if brain and from is Soldier:
		brain.on_hurt(from)
	if not net_puppet:
		Veterancy.credit_casualty(game, self, from)
	_die()
	if game:
		game.on_sound(self, global_position, Game.Sfx.DOWN)


func take_damage(amount: float, from: Node) -> void :
	if dead:
		return

	if SandboxTest.on and SandboxTest.guarded(self):
		amount = 0.0



	if SkirmishBalance.sf_tough_on and has_meta(&"sf"):
		amount /= SkirmishBalance.SF_TOUGH



	if on_hull and carrier != null and not downed and amount >= hp:
		_die_riding(from)
		return
	if downed:

		downed_t += amount * 0.55




		if evac_job != null:
			downed_t = minf(downed_t, bleed_limit() - 0.5)
			return
		if downed_t >= bleed_limit():
			_die()
		return

	hp -= amount
	suppression = minf(1.0, suppression + 0.32)


	if _tree != null:




		if hp > 0.0:
			_take_hit(amount, from)


		elif not (TumbleLand.enabled and TumbleLand.lying(self)):
			_tree.set("parameters/hit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

		if prone != null and hp > 0.0:
			prone.on_hit()



		if hp <= MAX_HP * HURT_GAIT_AT:
			if hp > 0.0 and not _hurt_gait_swap_ok():
				_hurt_gait_due = true
			else:
				set_hurt_gait()
	if game:
		game.on_sound(self, chest_position(), Game.Sfx.FLESH)
	if brain and from is Soldier:
		brain.on_hurt(from)
	if hp <= 0.0:
		_go_down(from)








func _go_down(from: Node) -> void :


	var rig_ok: bool = BODY_FALL.eligible(self)
	_cancel_rpg()


	if not net_puppet:
		Veterancy.credit_casualty(game, self, from)



	var hit_velocity: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)


	_end_blast(true)


	_laid_fall = TumbleLand.active(self) or _take_laid


	drown_t = -1.0

	revive_due = false
	end_wound_limp()
	_hurt_clear_due = false

	stop_aid()

	if ladder != Ladder.NONE:
		_end_ladder()
	downed = true
	downed_t = 0.0
	_down_frame = Engine.get_physics_frames()

	concealed = false

	_wall_want = false
	wall_back = 0.0
	_wall_v = 0.0

	if cqb_body != null:
		cqb_body.cut()

	if run_cover != null:
		run_cover.cut()
	if wall_body != null:
		wall_body.cut()
		_wall_sync()

	if drag_body != null:
		drag_body.cut()
	downed_from = (from as Soldier).eye_position()\
	if is_instance_valid(from) and from is Soldier else Vector3.INF



	release_hands()
	crawl_wait = randf_range(CRAWL_WAIT.x, CRAWL_WAIT.y)
	down_count += 1
	hp = 0.0
	halt()
	stop_aiming()
	crouch_target = 0.0
	lean_target = 0.0
	_planar_velocity = Vector3.ZERO




	if _tree != null and not _laid_fall:
		_tree.set("parameters/hit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)









	_recline_fall = prone != null and prone.reclined() and prone.low >= 0.5
	_prone_fall = prone != null and prone.active() and prone.low >= 0.5 and not _recline_fall
	_from_prone = false
	if prone != null and prone.active():
		_from_prone = true
		_prone_frozen_t = 0.0


		crouch_amount = 0.0
		prone.go_wounded()

	if _fall != null:
		_start_shot_fall(from, hit_velocity)



		BODY_FALL.start(self, rig_ok)

	if game:
		game.on_sound(self, global_position, Game.Sfx.DOWN)
	went_down.emit(self)








func _start_shot_fall(from: Node, hit_velocity: Vector3) -> void :



	if blast_state == Blast.FLIGHT:
		return

	_kill_fall_tween()
	var speed: = Vector2(hit_velocity.x, hit_velocity.z).length()
	shot_fall = ShotFall.RUNNING if speed >= SHOT_RUN_MIN else ShotFall.STANDING




	carry_key = ""
	_carry_p0 = 0.0










	var lying_down: = TumbleLand.enabled and (_laid_fall or rig_throwing())
	var drop: = _edge_drop() if edge_fall_on and not net_puppet and not lying_down\
	else Vector3.ZERO
	_edge_fall = drop != Vector3.ZERO
	var measured: = _carry_wanted() or _from_prone
	if lying_down:
		measured = false
	if measured and not _edge_fall:
		var keys: Array[String] = _carry_keys_for(from)
		if not keys.is_empty():
			carry_key = keys[FALL_CARRY.seq % keys.size()]
			FALL_CARRY.seq += 1
	_shot_fall_t = 0.0
	_shot_fall_len = randf_range(
		SHOT_RUN_FALL_TIME.x if shot_fall == ShotFall.RUNNING else SHOT_STAND_FALL_TIME.x, 
		SHOT_RUN_FALL_TIME.y if shot_fall == ShotFall.RUNNING else SHOT_STAND_FALL_TIME.y)
	_shot_fall_impacted = false
	fall_crouch = 0.0

	var away: = Vector3.ZERO
	if hit_from != Vector3.INF:
		away = global_position - hit_from
		away.y = 0.0
	elif from is Soldier:
		away = global_position - from.global_position
		away.y = 0.0
	if away.length_squared() < 0.01:
		away = global_transform.basis.z
	away = away.normalized()

	if shot_fall == ShotFall.RUNNING:



		_shot_fall_dir = (hit_velocity.normalized() + away * 0.18).normalized()
		_shot_fall_velocity = hit_velocity * 0.94 + away * 0.42
	else:


		var side: = global_transform.basis.x * randf_range(-0.32, 0.32)
		_shot_fall_dir = (away + side).normalized()
		_shot_fall_velocity = _shot_fall_dir * randf_range(0.28, 0.46)

	if lying_down:
		_shot_fall_velocity = Vector3.ZERO

	if _take_laid:
		_shot_fall_over = _fall.quaternion
		_shot_fall_lie = _fall.quaternion
	_edge_left = 0.0
	if _edge_fall:




		if not TickCrew.phase or TickCrew.tally(&"Soldier.edge_falls"):
			edge_falls += 1
		_shot_fall_dir = Vector3(drop.x, 0.0, drop.z).normalized()
		_shot_fall_velocity = _shot_fall_dir * _shot_fall_velocity.length()
		_edge_left = drop.length() + EDGE_OVER


	if carry_key != "":
		var planted: = shot_fall == ShotFall.STANDING
		shot_fall = ShotFall.MEASURED
		_shot_fall_len = FALL_CARRY.length(carry_key)
		_carry_from = global_position
		if planted:





			var f: = - global_transform.basis.z
			f.y = 0.0
			if f.length_squared() > 0.01:
				f = f.normalized()
				_shot_fall_dir = - f if FALL_CARRY.FALLS_BACK.has(carry_key) else f

		_carry_p0 = _carry_entry()
		_shot_fall_t = _carry_p0 * _shot_fall_len

	if _fall_low():
		crouch_target = crouch_amount


	if not (_prone_fall or _recline_fall):
		fall_crouch = maxf(crouch_amount, DROP_KNEES)

	var local_dir: = global_transform.basis.inverse() * _shot_fall_dir
	local_dir.y = 0.0
	if local_dir.length_squared() < 0.001:
		local_dir = Vector3(0, 0, 1)
	local_dir = local_dir.normalized()
	_shot_fall_axis = Vector3.UP.cross(local_dir).normalized()
	if _shot_fall_axis.length_squared() < 0.01:
		_shot_fall_axis = Vector3.RIGHT



	var over: = deg_to_rad(randf_range(98.0, 104.0))



	if TumbleLand.enabled:
		over = minf(over, PI * 0.5)
	_shot_fall_over = Quaternion(_shot_fall_axis, over)
	_shot_fall_lie = Quaternion(_shot_fall_axis, PI * 0.5)


	if _prone_fall or _recline_fall:
		_shot_fall_lie = Quaternion.IDENTITY

	_drop_room(over)
	_prone_lay = 1 if _from_prone else 0
	_scrape_at = Vector3.INF


	if not _laid_fall:
		_pivot_h = 0.0
		_fall.position.y = 0.0
		_foot_plant = 0.0
		_apply_model_y()
		_fall.quaternion = Quaternion.IDENTITY


	if _prone_lay == 1 and ( not _anim_on or prone == null or not prone.frozen):
		_lay_prone_fall(false)
		_prone_lay = 0





func _drop_room(over: float) -> void :
	_drop_turned = false
	_drop_by = -1
	_drop_send = false
	_room_leans = false
	if not drop_room_on or net_puppet or _prone_fall or _recline_fall or _edge_fall\
	or not is_inside_tree():
		return
	var d: = Vector3(_shot_fall_dir.x, 0.0, _shot_fall_dir.z)
	if d.length_squared() < 0.01:
		return
	d = d.normalized()
	var dss: = get_world_3d().direct_space_state


	var at: = global_position
	var go: = _drop_carry_m()
	if go > 0.02:
		var r: = 0.38
		if _cap != null and _cap.shape is CapsuleShape3D:
			r = (_cap.shape as CapsuleShape3D).radius
		var lo: = at + Vector3.UP * 0.5
		var hit: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(lo, 
			lo + d * (go + r), LAYER_WORLD))
		if not hit.is_empty() and absf((hit.normal as Vector3).y) < 0.5:
			go = maxf(0.0, lo.distance_to(hit.position) - r)
		at += d * go



	var g: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, 
		at + Vector3.DOWN * 0.6, LAYER_WORLD))
	var deck: = INF if g.is_empty() else (g.position as Vector3).y
	var here: = _drop_line(dss, at, d, deck)
	if here.x >= DROP_REACH:
		return


	var best: = here.x
	var turn: = 0.0
	var mine: = 1.0 if _writhe_phase < PI else -1.0
	for t: float in DROP_TURNS:
		var a: = deg_to_rad(t) * mine
		var r1: = _drop_line(dss, at, d.rotated(Vector3.UP, a), deck).x
		var r2: = _drop_line(dss, at, d.rotated(Vector3.UP, - a), deck).x
		if r2 > r1:
			r1 = r2
			a = - a
		if r1 > best:
			best = r1
			turn = a
		if best >= DROP_REACH:
			break

	if turn == 0.0 or best < here.x + 0.3:
		return
	var e: = global_transform.basis.inverse() * d.rotated(Vector3.UP, turn)
	e.y = 0.0
	if e.length_squared() < 0.001:
		return
	var axis: = Vector3.UP.cross(e.normalized()).normalized()
	_room_over = Quaternion(axis, over)
	_room_lie = Quaternion(axis, PI * 0.5)


	if here.y < DROP_LEAN_NEAR:
		var s: = clampf((here.y - DROP_BACK) / DROP_SHOULDER, 0.0, DROP_LEAN_MAX)
		if s > 0.03:
			_room_lean = Quaternion(_shot_fall_axis, asin(s))
			_room_leans = true
		fall_crouch = maxf(fall_crouch, DROP_KNEES_WALL)
	_drop_turned = true






func _drop_line(dss: PhysicsDirectSpaceState3D, at: Vector3, e: Vector3, 
		deck: float) -> Vector2:
	var clear: = DROP_REACH
	var hips: = INF
	var across: = Vector3( - e.z, 0.0, e.x) * DROP_WIDE
	for h: float in DROP_RAYS:
		for side: float in [-1.0, 1.0]:
			var a: = at + Vector3.UP * h + across * side
			var hit: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(a, 
				a + e * DROP_REACH, LAYER_WORLD))

			if hit.is_empty() or absf((hit.normal as Vector3).y) >= 0.5:
				continue
			var k: = a.distance_to(hit.position)
			clear = minf(clear, k)
			if h > 0.5:
				hips = minf(hips, k)

	if deck != INF:
		for k: float in [0.9, 1.5]:
			if k >= clear:
				break
			var c: = at + e * k
			var g: = dss.intersect_ray(PhysicsRayQueryParameters3D.create(
				Vector3(c.x, deck + 0.5, c.z), Vector3(c.x, deck - DROP_STEP, c.z), 
				LAYER_WORLD))
			if g.is_empty():
				clear = minf(clear, k - 0.3)
				break
	return Vector2(clear, hips)





func _drop_carry_m() -> float:
	if shot_fall == ShotFall.MEASURED:
		return FALL_CARRY.travel_m(carry_key)\
		* (1.0 - FALL_CARRY.travel_at(carry_key, _carry_p0))
	var f: = SHOT_RUN_FRICTION if shot_fall == ShotFall.RUNNING else SHOT_STAND_FRICTION
	return _shot_fall_velocity.length() / f * (1.0 - exp( - f * _shot_fall_len))





func _room_tip(p: float, hold: float, land: float) -> Quaternion:
	if p < hold:
		return Quaternion.IDENTITY
	if p >= land:
		return _room_over.slerp(_room_lie, _smooth01((p - land) / (1.0 - land)))
	var u: = (p - hold) / (land - hold)
	if not _room_leans:
		return Quaternion.IDENTITY.slerp(_room_over, u * u)
	if u < DROP_LEAN_SHARE:
		return Quaternion.IDENTITY.slerp(_room_lean, _smooth01(u / DROP_LEAN_SHARE))
	u = (u - DROP_LEAN_SHARE) / (1.0 - DROP_LEAN_SHARE)
	return _room_lean.slerp(_room_over, u * u)




func _drop_rigged() -> int:
	if body_fall == null:
		return 0
	if body_fall.posing():
		return 1
	return -1 if body_fall.capturing() else 0





func wire_fall_q() -> Quaternion:
	if _drop_send and _fall.quaternion.is_equal_approx(_drop_drawn):
		return _drop_wire
	return _fall.quaternion


















func _advance_shot_fall(delta: float) -> bool:
	if shot_fall == ShotFall.NONE:
		return false

	_shot_fall_t = minf(_shot_fall_t + delta, _shot_fall_len)
	var p: = clampf(_shot_fall_t / maxf(_shot_fall_len, 0.01), 0.0, 1.0)
	var measured: = shot_fall == ShotFall.MEASURED
	var impact: float = FALL_CARRY.ground_phase(carry_key) if measured else SHOT_IMPACT_AT

	if not (_prone_fall or _recline_fall or _laid_fall):
		var hold: = _carry_p0 + DROP_HOLD / maxf(_shot_fall_len, 0.01)


		var land: = minf(maxf(impact, hold + (maxf(0.1, TumbleLand.TIP_MIN / maxf(_shot_fall_len, 0.01))
			if TumbleLand.enabled else 0.1)), 0.95)
		if p < hold:
			_fall.quaternion = Quaternion.IDENTITY
		elif p < land:

			var u: = (p - hold) / (land - hold)
			_fall.quaternion = Quaternion.IDENTITY.slerp(_shot_fall_over, u * u)
		else:
			_fall.quaternion = _shot_fall_over.slerp(_shot_fall_lie, 
				_smooth01((p - land) / (1.0 - land)))


		if _drop_turned:
			_drop_wire = _room_tip(p, hold, land)
			if _drop_by < 0 and p >= hold:
				_drop_by = _drop_rigged()
			if _drop_by == 0:
				_fall.quaternion = _drop_wire
			_drop_drawn = _fall.quaternion
			_drop_send = _drop_by != 0
	var move_weight: = 1.0
	if measured:





		var left: = (1.0 - impact) * _shot_fall_len
		var over: = clampf((p - impact) / maxf(1.0 - impact, 0.01), 0.0, 1.0)\
		if left <= CARRY_SETTLE\
		else clampf((p - impact) * _shot_fall_len / CARRY_SETTLE, 0.0, 1.0)
		over = over * over * (3.0 - 2.0 * over)
		downed_blend = maxf(downed_blend, over)
	elif shot_fall == ShotFall.STANDING:


		move_weight = _smooth01(clampf((p - 0.3) / 0.46, 0.0, 1.0))

	if not _shot_fall_impacted and p >= impact:
		_shot_fall_impacted = true
		if game:
			game.on_sound(self, global_position, Game.Sfx.IMPACT)


			if game.has_method("spawn_dust"):
				var hard: = shot_fall != ShotFall.STANDING
				game.spawn_dust(global_position, _shot_fall_dir, 
					4 if hard else 2, 0.82 if hard else 0.58)
		_mark_ground(_shot_fall_dir, true)

	if measured:



		var along: = FALL_CARRY.travel_at(carry_key, p)\
		- FALL_CARRY.travel_at(carry_key, _carry_p0)
		var want: = _carry_from + _shot_fall_dir * (FALL_CARRY.travel_m(carry_key) * along)
		var step: = want - global_position
		step.y = 0.0
		velocity.x = step.x / maxf(delta, 0.001)
		velocity.z = step.z / maxf(delta, 0.001)
	else:
		var friction: = SHOT_RUN_FRICTION if shot_fall == ShotFall.RUNNING\
		else SHOT_STAND_FRICTION
		_shot_fall_velocity *= exp( - friction * delta)
		velocity.x = _shot_fall_velocity.x * move_weight
		velocity.z = _shot_fall_velocity.z * move_weight

		if _edge_left > 0.0:
			var go: = minf(EDGE_PACE, _edge_left / maxf(delta, 0.0001))
			velocity.x = _shot_fall_dir.x * go
			velocity.z = _shot_fall_dir.z * go
			_edge_left -= go * delta
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()

	if p < 1.0:
		return true
	_finish_shot_fall()
	return false




func rig_done() -> void :
	rig_posed = false

	if downed and not dead and SCOOT_BODY.on():
		SCOOT_BODY.note(self)


	if downed and not dead:
		HurtLife.note(self)
	if _anim_deferred and _anim_on:
		_push_due = true
		_clip_due = true






func _fall_low() -> bool:
	if shot_fall == ShotFall.MEASURED:
		return _carry_p0 > CARRY_ENTRY_MIN
	return shot_fall != ShotFall.NONE










func _lay_prone_fall(faded: bool) -> void :
	if _prone_fall or _recline_fall:
		var eq = null
		if faded:
			_face_body_axis()
			eq = _lying_pivot()
		if eq == null:
			eq = FALL_SUPINE if _recline_fall else FALL_PRONE
		_fall.quaternion = eq
		_shot_fall_lie = eq
		downed_blend = 1.0
	if faded:
		_pose.start_snapshot_fade(CRAWL_SNAP_FADE)







func release_lie(secs: float) -> void :
	if body_fall != null:
		body_fall.release_lie(secs)
	_let_go_rag_hold(secs)




func lying_in_lie() -> bool:
	return body_fall != null and body_fall.phase == BODY_FALL.Phase.LIE\
	and body_fall.lie != null

















func _downed_cap() -> float:
	if shot_fall == ShotFall.NONE:
		return 1.0
	var p: = clampf(_shot_fall_t / maxf(_shot_fall_len, 0.01), 0.0, 1.0)
	if shot_fall == ShotFall.MEASURED:
		p = clampf((p - _carry_p0) / maxf(1.0 - _carry_p0, 0.01), 0.0, 1.0)





	if _take_laid and TumbleLand.enabled:
		return maxf(TAKE_LAID_LAYOUT, smoothstep(0.3, 0.85, p))
	return smoothstep(0.3, 0.85, p)







func _layout_by_carry() -> bool:
	if shot_fall != ShotFall.MEASURED:
		return false
	return _prone_fall or _recline_fall\
	or (body_fall != null and body_fall.capturing())


func _finish_shot_fall() -> void :
	if shot_fall == ShotFall.NONE:
		return
	shot_fall = ShotFall.NONE
	carry_key = ""
	_shot_fall_t = 0.0
	fall_crouch = 0.0
	_shot_fall_velocity = Vector3.ZERO
	_edge_fall = false
	_edge_left = 0.0
	velocity = Vector3.ZERO

	if _laid_fall:
		_laid_fall = false
		return
	_set_pivot(0.0)
	_fall.position.y = DOWN_LIFT
	_fall.quaternion = _shot_fall_lie

	if _drop_turned:
		_drop_wire = _room_lie
		if _drop_by < 0:
			_drop_by = 1 if _drop_rigged() != 0 else 0
		if _drop_by == 0:
			_fall.quaternion = _room_lie
		_drop_drawn = _fall.quaternion
		_drop_send = _drop_by != 0




func _cancel_shot_fall() -> void :
	shot_fall = ShotFall.NONE
	carry_key = ""
	_shot_fall_t = 0.0
	fall_crouch = 0.0
	_shot_fall_velocity = Vector3.ZERO
	_edge_fall = false
	_edge_left = 0.0


static func _smooth01(v: float) -> float:
	v = clampf(v, 0.0, 1.0)
	return v * v * (3.0 - 2.0 * v)



static var left_on_fix: = not UserArgs.args.has("--oldlefton")


func _tick_downed(delta: float) -> void :




	if left_on_fix and _pose != null and _pose.downed >= 0.998:
		if cover_body != null and (ktake_w > 0.0 or cover_body.act != 0):
			cover_body.cut()
			ktake_w = 0.0
			ktake_k0 = 0
			ktake_k1 = 0
		if aid_body != null and aid_body.w > 0.0:
			aid_body.push(false, 0.0, true)
			_pose.aid_take_w = aid_body.w

	Blood.downed(self)
	_advance_rag_hold(delta)

	_advance_rope_grab(delta)


	if not _layout_by_carry():
		downed_blend = minf(_downed_cap(), downed_blend + delta * 2.4)
	_advance_reactions(delta)


	if not being_healed and evac_job == null:
		downed_t += delta
	suppression = maxf(0.0, suppression - delta * 0.42 * steady_rate * squad_steady)
	_pistol_cd = maxf(0.0, _pistol_cd - delta)



	if not being_dragged:
		pistol_out = false





	if not being_healed and _cpr_on > 0.0:
		_cpr_on = maxf(0.0, _cpr_on - delta * 4.0)
		if _pose != null:
			_pose.cpr = _cpr_on

	if _advance_knock(delta):
		_pulse_ring()
		_push_to_animation(delta)
		return
	if shot_fall != ShotFall.NONE and _advance_shot_fall(delta):
		_pulse_ring()
		_push_to_animation(delta)
		return



	if being_dragged or being_healed:
		stop_crawl()

	if _prone_pending and _pose != null and _pose.snap_ready:
		_do_prone(true)
	elif _prone_pending and not _anim_on:
		_do_prone(false)




	if _prone_shift_due and _pose != null and _pose.pre_hips_w != Vector3.INF\
	and _pose.snap_hips_w != Vector3.INF:
		_prone_shift_due = false
		var off: = _pose.snap_hips_w - _pose.pre_hips_w
		off.y = 0.0
		if off.length() < 1.4:
			global_position += off


	if _crawl_roll_t >= 0.0:
		_crawl_roll_t += delta
		crawl_roll = sin(PI * clampf(_crawl_roll_t / CRAWL_ROLL_TIME, 0.0, 1.0))
		if _crawl_roll_t >= CRAWL_ROLL_TIME:
			_crawl_roll_t = -1.0
			crawl_roll = 0.0
	crawl_rest = _approach(crawl_rest, 1.0 if crawling and _crawl_resting > 0.0 else 0.0, 
		5.5, delta)


	if _take_pending == 1 and ( not _anim_on or _pose == null or _pose.snap_ready):
		_enter_take(_anim_on and _pose != null and _pose.snap_ready)

	if scoot_body != null and scoot_body.has_him():
		scoot_body.tick(delta)
	elif crawling:
		if crawl_take:
			_take_crawl_tick(delta)
		elif _take_pending == 0:
			_advance_crawl(delta)

		Blood.moved(self, true)
	elif not being_dragged:
		_stationary_floor_step(delta)

	_pulse_ring()
	_push_to_animation(delta)

	if downed_t >= bleed_limit():
		_die()




func _pulse_ring() -> void :
	if _ring == null:
		return
	var t: = float(SimClock.ms()) * 0.001
	if being_healed:
		var p: = 0.5 + 0.5 * sin(t * 7.0)
		_set_ring_col(Color(0.25, 1.0, 0.45, 0.4 + 0.45 * p))
	else:

		var urgency: = clampf(downed_t / bleed_limit(), 0.0, 1.0)
		var p: = 0.5 + 0.5 * sin(t * lerpf(3.0, 11.0, urgency))
		_set_ring_col(Color(1.0, 0.22, 0.18, 0.3 + 0.45 * p))










func take_compression(beat: float, on: bool) -> void :
	_cpr_on = move_toward(_cpr_on, 1.0 if on else 0.0, 4.0 * get_physics_process_delta_time())
	if _pose == null:
		return
	_pose.cpr_beat = beat
	_pose.cpr = _cpr_on


func bleed_limit() -> float:
	return bleed_out * pow(WOUND_TIME_FALLOFF, maxi(down_count - 1, 0)) * bleed_k





const REVIVE_RISE: = 0.8




func lie_down_now() -> void :
	downed = true
	hp = 0.0
	downed_t = 0.0
	down_count = maxi(down_count, 1)
	release_hands()
	halt()
	stop_aiming()
	crouch_target = 0.0
	lean_target = 0.0
	_planar_velocity = Vector3.ZERO
	downed_blend = 1.0
	crawl_wait = CRAWL_WAIT.y
	_kill_fall_tween()
	_set_pivot(0.0)
	_fall.quaternion = FALL_SUPINE
	_fall.position.y = DOWN_LIFT


func revive() -> void :
	if dead or not downed:
		return
	if is_instance_valid(rescue_holder):
		rescue_holder.release_hands()
	rescue_holder = null

	if gun_act != 0 or _gun_posed:
		GUN_MOUNT.clear(self)
	_finish_shot_fall()
	downed = false
	crawling = false
	being_dragged = false
	release_hands()
	being_healed = false
	_cpr_on = 0.0
	if _pose != null:
		_pose.cpr = 0.0
	downed_t = 0.0
	hp = REVIVE_HP * pow(WOUND_HP_FALLOFF, maxi(down_count - 1, 0))
	suppression = 0.5
	clear_jam()
	_set_ring_col(Color(Game.TEAM_ACCENT[team], RING_ALPHA_FIRM if firm_ring else RING_ALPHA))




	if _pose != null and _skel != null and not rise_clips().is_empty():
		revive_due = true
		_revive_due_t = 0.0
		halt()
		stop_aiming()
		return
	_revive_swing()





func _revive_swing() -> void :





	release_lie(REVIVE_RISE)
	_kill_fall_tween()
	var tw: = create_tween()
	_fall_tween = tw
	tw.set_parallel(true)
	tw.tween_property(_fall, "quaternion", Quaternion.IDENTITY, REVIVE_RISE)\
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_fall, "position:y", 0.0, REVIVE_RISE)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)





func _tick_come_round(delta: float) -> void :
	_revive_due_t += delta
	if rag_hold != RagHold.NONE:
		_advance_rag_hold(delta)

	if _cpr_on > 0.0:
		_cpr_on = maxf(0.0, _cpr_on - delta * 4.0)
		_pose.cpr = _cpr_on
	velocity.x = 0.0
	velocity.z = 0.0
	velocity.y = -1.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()
	_push_to_animation(delta)


	if _revive_due_t < REVIVE_COME_ROUND:
		if _anim_on:
			_pose.request_snapshot()
	elif _anim_on and _pose.snap_ready:
		_start_revive_rise(true)
	elif not _anim_on or _revive_due_t >= REVIVE_COME_ROUND + 0.5:

		_start_revive_rise(false)
	else:
		_pose.request_snapshot()















func _start_revive_rise(faded: bool, helped: = false) -> void :
	revive_due = false

	_clear_rifle_down()
	var body: = _pose.snap_body() if faded else PackedVector3Array()



	if body.is_empty() and _pose.shoulders_ready:
		var g: = _skel.global_transform
		body = PackedVector3Array([g * _pose.hips_local, 
			g * _pose.shoulder_local[SoldierPose.LEFT], 
			g * _pose.shoulder_local[SoldierPose.RIGHT]])
	var pts: = _pose.snap_particles() if faded else PackedVector3Array()
	var face_up: = true
	var axis: = Vector3.ZERO
	if body.size() == 3:
		var up: Vector3 = (body[1] + body[2]) * 0.5 - body[0]
		axis = Vector3(up.x, 0.0, up.z)
		var front: Vector3 = (body[1] - body[2]).cross(up)
		face_up = front.y >= 0.0
	elif _fall != null:


		face_up = (_fall.quaternion * Vector3.FORWARD).y >= -0.2
	if not helped:
		limp_leg = LimpMotion.leg_of(name, _hurt_leg())

	if rag_hold != RagHold.NONE:
		_end_rag_hold()

	if body_fall != null:
		body_fall.release_lie(0.0)
	_kill_fall_tween()
	_fall.quaternion = Quaternion.IDENTITY
	_fall.position.y = 0.0
	_set_pivot(0.0)
	downed_blend = 0.0
	crawl_blend = 0.0
	crawl_roll = 0.0
	_crawl_roll_t = -1.0
	crouch_amount = 0.0
	crouch_target = 0.0
	_planar_velocity = Vector3.ZERO





	if pts.size() == Ragdoll.N and axis.length_squared() > 0.01:
		var on_back: RiseAnim.Clip = rise_clips().get(RiseAnim.helped_key(true) if helped
			else RiseAnim.revive_key(true, limp_leg))
		var on_face: RiseAnim.Clip = rise_clips().get(RiseAnim.helped_key(false) if helped
			else RiseAnim.revive_key(false, limp_leg))
		if on_back != null and on_face != null:
			var lying_face: Vector3 = (body[1] - body[2]).cross(
				(body[1] + body[2]) * 0.5 - body[0]).normalized()
			var cb: = _entry_cost(on_back, pts, axis, body[0], lying_face)
			var cf: = _entry_cost(on_face, pts, axis, body[0], lying_face)
			face_up = cb <= cf
			if revive_debug:
				print("[revivedebug] %s nearest: off his back %.2f, off his face %.2f" % [
					name, cb, cf])
	var key: = RiseAnim.helped_key(face_up) if helped else RiseAnim.revive_key(face_up, limp_leg)
	var clip: RiseAnim.Clip = rise_clips().get(key)
	if clip == null:
		_revive_swing()
		return


	if axis.length_squared() > 0.01:
		var a: Vector3 = _skel.global_transform.basis * clip.entry_axis
		a.y = 0.0
		if a.length_squared() > 1e-06:
			rotate_y(a.normalized().signed_angle_to(axis.normalized(), Vector3.UP))
		var off: Vector3 = body[0] - _skel.global_transform * clip.entry_hips
		off.y = 0.0
		if off.length() < 1.4:
			global_position += off
	if revive_debug:
		var a2: Vector3 = _skel.global_transform.basis * clip.entry_axis
		var h2: Vector3 = _skel.global_transform * clip.entry_hips

		var chest_up: = INF
		if faded and not _pose._spine.is_empty()\
		and _pose._spine[-1] < _pose._snap_world.size():
			chest_up = (_pose._snap_world[_pose._spine[-1]] as Transform3D).basis.z.normalized().y
		print("[revivedebug] %s chest bone faces %+.2f (physics frame %d)" % [name, chest_up, 
			Engine.get_physics_frames()])
		print("[revivedebug] %s faded=%s face_up=%s key=%s axis %s -> take axis %s, pelvis %s -> take pelvis %s" % [
			name, faded, face_up, key, axis.normalized().snapped(Vector3.ONE * 0.01), 
			Vector3(a2.x, 0.0, a2.z).normalized().snapped(Vector3.ONE * 0.01), 
			(body[0] if body.size() == 3 else Vector3.INF).snapped(Vector3.ONE * 0.01), 
			h2.snapped(Vector3.ONE * 0.01)])
	_yaw_snap = (_yaw_snap + 1) % 256
	reset_physics_interpolation()
	pose_this_frame()
	blast_state = Blast.RISE
	_rise_clip = clip
	_rise_phase = 0.0
	_rise_take = 1.0
	_rise_t = 0.0
	_rise_yaw = 0.0
	_rise_from_pos = global_position
	last_rise_key = key
	_rise_hold = -1.0
	desired_facing = - global_transform.basis.z
	_revive_hang = 1.0
	if faded:
		_pose.start_snapshot_fade(clip.fade, true, true)









const REVIVE_FACE_COST: = 4.0

func _entry_cost(clip: RiseAnim.Clip, pts: PackedVector3Array, axis: Vector3, 
		hips: Vector3, face: Vector3) -> float:
	var g: = _skel.global_transform
	var a: Vector3 = g.basis * clip.entry_axis
	a.y = 0.0
	if a.length_squared() < 1e-06 or clip.first_pose.size() < Ragdoll.N:
		return INF
	var o: = global_position
	var r: = Basis(Vector3.UP, a.normalized().signed_angle_to(axis.normalized(), Vector3.UP))
	var off: Vector3 = hips - (o + r * (g * clip.entry_hips - o))
	off.y = 0.0
	var pin: Vector3 = clip.entry_hips - clip.first_pose[Ragdoll.HIPS]
	pin.y = 0.0
	var cost: = 0.0
	for p in Ragdoll.N:
		cost += (o + r * (g * (clip.first_pose[p] + pin) - o) + off).distance_squared_to(pts[p])
	var take_face: Vector3 = (r * (g.basis * clip.entry_face)).normalized()
	return cost + REVIVE_FACE_COST * (1.0 - clampf(take_face.dot(face), -1.0, 1.0))



func revive_busy() -> bool:
	return revive_due or (blast_state == Blast.RISE and _rise_clip != null\
	and _rise_clip.favours >= 0)





func start_wound_limp(hold: = -1.0) -> void :
	if limp_leg < 0:
		limp_leg = LimpMotion.leg_of(name, _hurt_leg())
	var d: = LimpMotion.deal(name, down_count)
	_limp_hold = d.x if hold < 0.0 else hold
	_limp_ease = d.y
	_limp_t = 0.0
	limp_w = 0.0


func end_wound_limp() -> void :
	limp_w = 0.0
	limp_leg = -1
	_limp_t = 0.0
	_limp_hold = 0.0


	_hit_limp_w = 0.0



func heal_wound_limp() -> void :
	end_wound_limp()
	hit_limp = 0.0
	hit_limp_leg = -1




func wound_hurt_gait() -> void :
	_hurt_gait_due = true




func _hurt_leg() -> int:
	var l: = WOUND_STAY.leg_of(self)
	return l if l >= 0 else crawl_bad_leg





func _advance_wound_limp(delta: float) -> void :

	if _limp_hold <= 0.0 and hit_limp <= 0.0 and _hit_limp_w <= 0.0:
		return
	var clock_w: = 0.0
	if _limp_hold > 0.0:
		if downed or dead:
			end_wound_limp()
		else:
			_limp_t += delta
			clock_w = LimpMotion.weight(_limp_t, _limp_hold, _limp_ease)

			if _limp_hold == INF and LIMP_TAKE.on():
				clock_w *= LIMP_TAKE.TENT_W
			if _limp_hold != INF and _limp_t >= _limp_hold + _limp_ease:
				_limp_t = 0.0
				_limp_hold = 0.0
				clock_w = 0.0





				if hit_limp <= 0.0:
					_hurt_clear_due = true

	if LIMP_TAKE.on():
		LIMP_TAKE.step_hurry(self, delta)
	var want: = hit_limp if not downed and not dead and hit_limp_leg >= 0 else 0.0
	_hit_limp_w = move_toward(_hit_limp_w, want, delta / LimpMotion.ONSET)
	if _hit_limp_w > clock_w and hit_limp_leg >= 0:
		limp_leg = hit_limp_leg
	limp_w = maxf(clock_w, _hit_limp_w)
	if limp_w <= 0.0 and _limp_hold <= 0.0:
		limp_leg = -1




func _limp_cap() -> float:
	if limp_w <= 0.0 or limp_leg < 0:
		return INF

	if LIMP_TAKE.on():
		return LIMP_TAKE.cap(self)
	var c: = LimpMotion.cap(limp_w)
	if c == INF or _pose == null:
		return c
	var share: = limp_w * LimpMotion.gait_share(_planar_velocity.length())
	return c * LimpMotion.surge(_pose.limp_stance, share)




func rescue_ready() -> bool:
	return downed and not dead and shot_fall == ShotFall.NONE\
	and not blast_helpless()


var rescue_anchor: = Vector3(0, 0.3, 1.16)
var rescue_axis: = Vector3.BACK

var _rescue_frame_msec: = -100000










func _measure_rescue_frame() -> void :
	if _skel == null:
		return
	_rescue_frame_msec = SimClock.ms()
	if rag_hold != RagHold.NONE and rag_hold != RagHold.FADE and is_instance_valid(_ragdoll)\
	and _ragdoll.active:
		var inv: = global_transform.affine_inverse()
		var mid: = (_ragdoll.at(Ragdoll.SH_L) + _ragdoll.at(Ragdoll.SH_R)) * 0.5
		rescue_anchor = inv * mid
		var ax: = mid - _ragdoll.at(Ragdoll.HIPS)
		ax.y = 0.0
		if ax.length_squared() > 0.0001:
			rescue_axis = (inv.basis * ax.normalized()).normalized()
		return
	var left: = _skel.find_bone("LeftUpperArm")
	var right: = _skel.find_bone("RightUpperArm")
	var hips: = _skel.find_bone("Hips")
	if lying_in_lie():
		var rel: Array[Transform3D] = body_fall.lie.rel
		if left >= 0 and right >= 0 and hips >= 0 and rel.size() == _skel.get_bone_count():
			rescue_anchor = (rel[left].origin + rel[right].origin) * 0.5
			rescue_axis = rescue_anchor - rel[hips].origin
			rescue_axis.y = 0.0
			rescue_axis = rescue_axis.normalized()
		return
	var saved: Array[Transform3D] = []
	for i in _skel.get_bone_count():
		saved.append(_skel.get_bone_pose(i))
		_skel.reset_bone_pose(i)

	var frame: = Transform3D(Basis(FALL_SUPINE), Vector3.UP * DOWN_LIFT)\
	* _model.transform * _model.get_global_transform().affine_inverse() * _skel.global_transform
	if left >= 0 and right >= 0 and hips >= 0:
		rescue_anchor = frame * ((_skel.get_bone_global_pose(left).origin\
		+ _skel.get_bone_global_pose(right).origin) * 0.5)
		rescue_axis = rescue_anchor - frame * _skel.get_bone_global_pose(hips).origin
		rescue_axis.y = 0.0
		rescue_axis = rescue_axis.normalized()
	for i in saved.size():
		_skel.set_bone_pose(i, saved[i])


	if _anim_deferred:
		_skel.advance(0.0)


func transport_pose_ready() -> bool:
	return rescue_ready() and (_fall_tween == null or not _fall_tween.is_running())


func active_drag() -> bool:
	return not dead and not downed and drag_blend > 0.25 and is_instance_valid(drag_target)\
	and drag_target.transport_pose_ready() and drag_target.rescue_holder == self\
	and drag_target.being_dragged\
	and global_position.distance_to(drag_target.global_position) < 3.0\
	and global_position.distance_to(drag_target.global_transform * drag_target.rescue_anchor) < 1.25


func set_drag_pose() -> void :


	_prone_pending = false



	_finish_shot_fall()
	_kill_fall_tween()
	_measure_rescue_frame()







	if lying_in_lie():
		return
	var tw: = create_tween()
	_fall_tween = tw
	tw.tween_property(_fall, "quaternion", FALL_SUPINE, 0.35)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)











const TOW_REACH: = 0.6










func rescue_station() -> Vector3:
	if SimClock.ms() - _rescue_frame_msec > 1500:
		_measure_rescue_frame()
	var axis: = global_transform.basis * rescue_axis
	axis.y = 0.0
	if axis.length_squared() < 0.0001:
		return global_position
	var at: = global_transform * rescue_anchor + axis.normalized() * TOW_REACH
	at.y = global_position.y
	return at










const TOW_SWING: = 2.2

var _tow_turn: = 0.0












func tow_plan(hands: Vector3, delta: float) -> Vector3:
	var u: = global_transform.basis * rescue_axis
	u.y = 0.0
	var off: = global_transform.basis * rescue_anchor
	var a: = global_position + off
	_tow_turn = 0.0
	if u.length_squared() < 0.0001:
		return global_position
	u = u.normalized()
	var tail: = a - u * TOW_TRAIL
	var d: = hands - tail
	d.y = 0.0
	if d.length_squared() > 0.0001:
		_tow_turn = clampf(u.signed_angle_to(d.normalized(), Vector3.UP), 
			- TOW_SWING * delta, TOW_SWING * delta)
	var u2: = u.rotated(Vector3.UP, _tow_turn)
	var a2: = tail + u2 * TOW_TRAIL
	var gap: = hands - a2
	gap.y = 0.0



	var step: = (DRAG_SPEED + 2.5) * delta
	if _tow_haul > 0.0:
		_tow_haul = maxf(_tow_haul - delta, 0.0)
		if gap.length() > 0.35:
			step = TOW_HAUL_SPEED * delta


	a2 += u2 * clampf(gap.dot(u2), 0.0 if _drag_strap_tow() else -0.25 * step, step)
	var off2: = off.rotated(Vector3.UP, _tow_turn)
	return Vector3(a2.x - off2.x, global_position.y, a2.z - off2.z)











func rope_tow_plan(hands: Vector3, delta: float) -> Vector3:
	var u: = global_transform.basis * rescue_axis
	u.y = 0.0
	var off: = global_transform.basis * rescue_anchor
	var a: = global_position + off
	_tow_turn = 0.0
	if u.length_squared() < 0.0001:
		return global_position
	u = u.normalized()
	var tail: = a - u * TOW_TRAIL
	var from_tail: = hands - tail
	from_tail.y = 0.0
	if from_tail.length_squared() < 0.0001 or u.dot(from_tail.normalized()) < 0.0:
		return tow_plan(hands, delta)
	var gap: = hands - a
	gap.y = 0.0
	var step: = (DRAG_SPEED + 2.5) * delta
	if _tow_haul > 0.0:
		_tow_haul = maxf(_tow_haul - delta, 0.0)
		if gap.length() > 0.35:
			step = TOW_HAUL_SPEED * delta

	var mv: = gap.limit_length(step)
	var back: = mv.dot(u)
	if back < -0.25 * step:
		mv -= u * (back + 0.25 * step)
	var a2: = a + mv
	var axis: = a2 - tail
	axis.y = 0.0
	if axis.length_squared() > 0.0001:
		_tow_turn = u.signed_angle_to(axis.normalized(), Vector3.UP)
	var off2: = off.rotated(Vector3.UP, _tow_turn)
	return Vector3(a2.x - off2.x, global_position.y, a2.z - off2.z)





func tow_apply(at: Vector3, y: float, delta: float) -> void :
	rotation.y += _tow_turn
	_tow_turn = 0.0
	global_position = Vector3(at.x, 
		move_toward(global_position.y, y, (DRAG_SPEED + 2.5) * delta), at.z)

	Blood.moved(self, false)








func tow_ground(at: Vector3, fallback: float) -> float:
	if not tow_lip_on or fallback > 0.6 or fallback < - TrenchNet.DEPTH - 0.4:
		return fallback


	if global_position.y < - TrenchNet.DEPTH + 0.15:
		return - TrenchNet.DEPTH
	var tr = game.get("trench") if game != null else null
	if tr == null or tr.runs == null:
		return fallback
	var sh: = at + global_transform.basis * rescue_anchor
	var d: float = tr.runs.sdf(sh.x, sh.z)
	if d >= TrenchRuns.BAND - 0.05:
		return fallback
	if d >= 0.0:
		return 0.0
	return - TrenchNet.DEPTH * smoothstep(0.0, TOW_SLIDE, - d)




func tow_hands() -> Vector3:

	if drag_body != null and drag_body.act != DRAG_BODY.Act.NONE:
		var at: Vector3 = drag_body.tow_point()
		if at != Vector3.INF:
			return at
	return global_position - global_transform.basis.z * TOW_REACH





func tow_slack(c: Soldier) -> float:
	var hands: = tow_hands()
	var a: = c.global_transform * c.rescue_anchor
	return Vector2(hands.x - a.x, hands.z - a.z).length()












func _towed_now() -> bool:


	if being_dragged and downed and not dead and is_instance_valid(rope_by)\
	and rescue_holder == rope_by and not rope_by.downed and not rope_by.dead\
	and rope_hold > 0.5:
		return true
	return being_dragged and downed and not dead\
	and is_instance_valid(rescue_holder) and rescue_holder.drag_target == self\
	and not rescue_holder.downed and not rescue_holder.dead\
	and not (tow_lip_on and rescue_holder.traversing_trench())













func _pull_in() -> void :
	if is_instance_valid(drag_target):
		drag_target._tow_haul = TOW_HAUL_TIME
	var tr = game.get("trench") if game != null else null
	if tr == null or tr.runs == null:
		return
	for k: float in [1.0, 0.75, 0.5]:
		var back: = global_position - _trench_dir * (TOW_PULL_IN * k)
		if tr.runs.sdf(back.x, back.z) < -0.3:
			_pull_to = Vector3(back.x, global_position.y, back.z)
			_pull_face = _trench_dir
			return




var _pull_to: = Vector3.INF
var _pull_face: = Vector3.FORWARD






func _advance_pull_in(delta: float) -> bool:
	if _pull_to.x == INF:
		return false
	if not tow_lip_on or not is_instance_valid(drag_target) or downed or dead:
		_pull_to = Vector3.INF
		return false
	desired_facing = _pull_face
	velocity = Vector3.ZERO
	if tow_slack(drag_target) > 0.4:
		_planar_velocity = Vector3.ZERO
		return true
	var to: = _pull_to - global_position
	to.y = 0.0
	var d: = to.length()
	var step: = TOW_HAUL_SPEED * delta
	if d <= step or d < 0.02:
		global_position = Vector3(_pull_to.x, global_position.y, _pull_to.z)
		_planar_velocity = Vector3.ZERO
		_pull_to = Vector3.INF
		return true
	global_position += to / d * step
	_planar_velocity = to / d * TOW_HAUL_SPEED
	return true




func _tow_pit() -> TrenchRuns:
	if not tow_lip_on or game == null:
		return null
	var y: = global_position.y
	if y > 0.6 or y < - TrenchNet.DEPTH - 0.4:
		return null
	var tr = game.get("trench")
	if tr == null or tr.runs == null:
		return null
	return tr.runs if tr.runs.near(global_position, TOW_PIT_NEAR) else null




func rag_hold_weight() -> float:
	if rag_hold == RagHold.NONE or not is_instance_valid(_ragdoll) or not _ragdoll.active:
		return 0.0
	return _ragdoll.weight











func _start_rag_hold() -> bool:
	if not tow_rag_on or _skel == null or _pose == null\
	or blast_state != Blast.NONE or not _anim_on:
		return false
	if not _pose.rag_pose_ready:
		_pose.request_rag_pose()
		return false
	if not is_instance_valid(_ragdoll):
		_ragdoll = Ragdoll.new()
	if not _ragdoll.claim():
		_pose.rag_pose_ready = false
		return false
	var xf: = _skel.global_transform
	var pts: = PackedVector3Array()
	pts.resize(Ragdoll.N)
	for p in Ragdoll.N:
		pts[p] = xf * _pose.rag_pose[p]
	_pose.rag_pose_ready = false
	if not _ragdoll.seed_at(_skel, MODEL_SCALE, pts, global_position.y, TOW_G):
		_ragdoll.release()
		return false
	_ragdoll.pelvis_spring = TOW_PELVIS_SPRING
	_rag_sh0 = PackedVector3Array([_ragdoll.at(Ragdoll.SH_L), _ragdoll.at(Ragdoll.SH_R)])
	_rag_lift = 0.0
	_rag_half = maxf(_ragdoll.rest_span(Ragdoll.SH_L, Ragdoll.SH_R) * 0.5, 0.12)


	if net_puppet:
		_measure_rescue_frame()
	_rag_t = 0.0
	rag_hold = RagHold.TOW
	_ragdoll_tick = Engine.get_physics_frames()
	_tow_begin()
	return true






func _tow_joined() -> bool:
	return net_puppet and TOW_JOIN.on




func _tow_begin() -> void :
	_rag_last_at = Vector3.INF
	if not _tow_joined():
		return
	if _tow_join == null:
		_tow_join = TOW_JOIN.new()
	_tow_join.begin(self, _ragdoll)

	_rag_sh0 = PackedVector3Array([_ragdoll.at(Ragdoll.SH_L), _ragdoll.at(Ragdoll.SH_R)])


var _rag_lift: = 0.0
var _rag_half: = 0.18




func _rag_pelvis_at() -> Vector3:

	if _tow_join != null and TOW_JOIN.held_by_hands(self) and _tow_join.c != Vector3.INF:
		var at: Vector3 = _tow_join.c - (_tow_join.u as Vector3) * 0.5
		return Vector3(at.x, global_position.y, at.z)
	var u: = global_transform.basis * rescue_axis
	u.y = 0.0
	var a: = global_transform * rescue_anchor
	if u.length_squared() > 0.0001:
		a -= u.normalized() * 0.5
	return Vector3(a.x, global_position.y, a.z)





func _pin_shoulders(delta: float) -> void :
	var g: = 1.0
	var lift_h: = TOW_LIFT
	if is_instance_valid(rope_by) and rescue_holder == rope_by:
		g = rope_hold
		lift_h = TOW_LIFT_ROPE
	elif is_instance_valid(rescue_holder):
		g = rescue_holder.grip_hands()

		lift_h = rescue_holder.tow_lift()

		if _tow_join != null and _tow_joined():
			g = _tow_join.grip(self, _ragdoll, g, delta)
	var sl: = _ragdoll.at(Ragdoll.SH_L)
	var sr: = _ragdoll.at(Ragdoll.SH_R)


	if g < _rag_lift and _tow_joined():
		_rag_sh0 = TOW_JOIN.keep_place(_rag_sh0, sl, sr, global_position.y)
	_rag_lift = move_toward(_rag_lift, g, delta / 0.35)
	var u: = global_transform.basis * rescue_axis
	var centre: = global_transform * rescue_anchor


	var in_hands: bool = _tow_join != null and TOW_JOIN.held_by_hands(self)
	if in_hands:
		centre = _tow_join.hold(self, _ragdoll, centre.y, delta)
		u = _tow_join.u
	u.y = 0.0
	if u.length_squared() < 0.0001:
		return
	u = u.normalized()
	var across: = Vector3( - u.z, 0.0, u.x)
	if (sr - sl).dot(across) < 0.0:
		across = - across
	var lift: = _smooth01(_rag_lift)
	var want_l: = centre - across * _rag_half
	var want_r: = centre + across * _rag_half
	want_l.y = lerpf(_rag_sh0[0].y, global_position.y + lift_h, lift)
	want_r.y = lerpf(_rag_sh0[1].y, global_position.y + lift_h, lift)


	want_l = Vector3(lerpf(_rag_sh0[0].x, want_l.x, lift), want_l.y, 
		lerpf(_rag_sh0[0].z, want_l.z, lift))
	want_r = Vector3(lerpf(_rag_sh0[1].x, want_r.x, lift), want_r.y, 
		lerpf(_rag_sh0[1].z, want_r.z, lift))

	if _ragdoll.pin_count() == 2 and _tow_joined():
		want_l = TOW_JOIN.paced(sl, want_l, delta)
		want_r = TOW_JOIN.paced(sr, want_r, delta)
	_ragdoll.set_pins(PackedInt32Array([Ragdoll.SH_L, Ragdoll.SH_R]), 
		PackedVector3Array([want_l, want_r]))





func _advance_rag_hold(delta: float) -> void :
	if rag_hold == RagHold.NONE:
		if _towed_now() and tow_rag_on and _anim_on:
			_start_rag_hold()
		return

	if not is_instance_valid(_ragdoll) or not _ragdoll.active\
	or blast_state != Blast.NONE:
		rag_hold = RagHold.NONE
		return
	_ragdoll_tick = Engine.get_physics_frames()
	if not _anim_on:

		_end_rag_hold()
		return


	if rag_hold != RagHold.FADE and not _towed_now()\
	and (on_stretcher != null or evac_job != null):
		_let_go_rag_hold(0.4)
	_rag_t += delta
	match rag_hold:
		RagHold.TOW:
			if not _towed_now():

				if drag_lay_down_on and _lay_step(delta):
					return
				_ragdoll.clear_pins()
				_ragdoll.pelvis_spring = TOW_PELVIS_SPRING
				rag_hold = RagHold.SETTLE
				_rag_t = 0.0



				if not _ragdoll.write_mask.is_empty() and _pose != null:
					_pose.request_rag_pose()
					_rag_reseed = true
			else:
				_lay_t = -1.0
				_ragdoll.write_mask = PackedByteArray(Ragdoll.LOWER_BODY)\
				if tow_upper_on else PackedByteArray()
				_pin_shoulders(delta)
				_ragdoll.pit = _tow_pit()
				_ragdoll.step(delta, _rag_pelvis_at(), global_position.y)
				_ragdoll.weight = move_toward(_ragdoll.weight, 1.0, 
					delta / RAGDOLL_FADE_IN)
				return
		RagHold.PARK:
			if _towed_now():
				if not _ragdoll.claim():


					_let_go_rag_hold(0.3)
					return
				_ragdoll.pelvis_spring = TOW_PELVIS_SPRING
				_rag_sh0 = PackedVector3Array([_ragdoll.at(Ragdoll.SH_L), 
					_ragdoll.at(Ragdoll.SH_R)])
				_rag_lift = 0.0
				rag_hold = RagHold.TOW
				_tow_begin()
				return


			var moved: = global_position - _rag_park_at
			if moved.length_squared() > 1e-06:
				_ragdoll.shift(moved)
				_rag_park_at = global_position
			return
		RagHold.FADE:
			_ragdoll.weight = move_toward(_ragdoll.weight, 0.0, 
				delta / maxf(_rag_fade, 0.01))
			if _ragdoll.weight <= 0.0:
				_end_rag_hold()
			return



	if _towed_now():
		rag_hold = RagHold.TOW
		_rag_sh0 = PackedVector3Array([_ragdoll.at(Ragdoll.SH_L), _ragdoll.at(Ragdoll.SH_R)])
		_rag_lift = 0.0
		_tow_begin()
		return



	if _tow_joined():
		if _rag_last_at != Vector3.INF:
			var went: = global_position - _rag_last_at
			if went.length_squared() > 1e-06:
				_ragdoll.shift(went)
		_rag_last_at = global_position
	if _rag_reseed:
		if _pose != null and _pose.rag_pose_ready:
			var xf: = _skel.global_transform
			for pt in [Ragdoll.HEAD, Ragdoll.SH_L, Ragdoll.ELB_L, Ragdoll.HAND_L, 
					Ragdoll.SH_R, Ragdoll.ELB_R, Ragdoll.HAND_R]:
				_ragdoll.place(pt, xf * _pose.rag_pose[pt])
			_pose.rag_pose_ready = false
			_rag_reseed = false
			_ragdoll.write_mask = PackedByteArray()
		elif _rag_t > 0.25:


			_rag_reseed = false
			_ragdoll.write_mask = PackedByteArray()
	var hips: = _ragdoll.at(Ragdoll.HIPS)


	_ragdoll.pit = _tow_pit()
	var hy: = global_position.y if _ragdoll.pit == null else _ragdoll.pit.floor_y(hips)
	_ragdoll.step(delta, Vector3(hips.x, hy, hips.z), global_position.y)
	if not _rag_reseed and (_ragdoll.motion(delta) < TOW_REST or _rag_t > TOW_REST_MAX):
		_ragdoll.park()
		rag_hold = RagHold.PARK
		_rag_park_at = global_position
		_rag_last_at = Vector3.INF







const TOW_GRIP_EASE: = preload("res://scripts/units/tow_grip_ease.gd")


func _push_towed_upper() -> void :
	var w: = 0.0
	if tow_upper_on and rag_hold == RagHold.TOW and is_instance_valid(_ragdoll)\
	and not _ragdoll.write_mask.is_empty():
		w = _ragdoll.weight

	if _lay_t >= 0.0 and w > 0.0:
		_pose.tow_upper = w * (1.0 - _smooth01(_lay_t / TOW_LAY_DOWN))
		_pose.tow_grip[0] = _lay_grip[0]
		_pose.tow_grip[1] = _lay_grip[1]
		return
	_pose.tow_upper = w
	if w <= 0.0:
		return
	var h: = rescue_holder
	_pose.tow_grip[0] = Vector3.INF
	_pose.tow_grip[1] = Vector3.INF
	if not is_instance_valid(h) or h._pose == null:
		return

	if is_instance_valid(rope_by) and h == rope_by:
		_rope_tow_grips()
		return
	_pose.tow_heave = h._rescue_phase
	var hands: Array = h._pose.hand_world
	var mine: = shoulder_points()
	var chest: = h.global_position + Vector3.UP * 1.05
	for i in 2:
		var a: Vector3 = hands[0]
		var b: Vector3 = hands[1]
		if a == Vector3.ZERO or b == Vector3.ZERO:
			return


		var hw: = a if a.distance_squared_to(mine[i]) <= b.distance_squared_to(mine[i]) else b
		var up_arm: = chest - hw
		if up_arm.length_squared() > 0.0001:
			hw += up_arm.normalized() * 0.13

		hw = TOW_GRIP_EASE.ease(self, i, hw)
		_pose.tow_grip[i] = hw





func _let_go_rag_hold(secs: float) -> void :
	if rag_hold == RagHold.NONE or rag_hold == RagHold.FADE:
		return
	if not is_instance_valid(_ragdoll) or not _ragdoll.active:
		rag_hold = RagHold.NONE
		return
	if _ragdoll.parked():
		pass
	else:
		_ragdoll.park()
	_rag_fade = maxf(secs, 0.05)
	_rag_t = 0.0
	rag_hold = RagHold.FADE




func _end_rag_hold() -> void :
	rag_hold = RagHold.NONE
	if is_instance_valid(_ragdoll):
		_ragdoll.release()











func go_prone(urgency: = 0.5, face: = Vector3.ZERO) -> bool:
	return prone != null and prone.go_down(urgency, face)













static var prone_lip_on: = not UserArgs.args.has("--oldpronelip")
const PRONE_REACH: = [1.35, 0.9, 0.45, -0.45, -0.95]
const PRONE_DROP: = 0.3
static var prone_lip_refused: = 0
static var prone_ground_asks: = 0

func prone_ground_ok(face: = Vector3.ZERO, from: = Vector3.INF) -> bool:
	if not prone_lip_on or not is_inside_tree():
		return true
	if not TickCrew.phase or TickCrew.tally(&"Soldier.prone_ground_asks"):
		prone_ground_asks += 1
	var f: = face
	f.y = 0.0
	if f.length_squared() < 0.0001:
		f = - global_transform.basis.z
		f.y = 0.0
	if f.length_squared() < 0.0001:
		return true
	f = f.normalized()
	var across: = f.cross(Vector3.UP).normalized()
	var dss: = get_world_3d().direct_space_state
	var at: = global_position if from == Vector3.INF else from


	var stair_pl = ParlRoute.grand_at(game, at) if game != null else null
	for d in PRONE_REACH:
		for side in ([0.0] if absf(d) > 0.5 else [-0.3, 0.3]):
			var p: Vector3 = at + f * float(d) + across * float(side)

			var q: = PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.6, 
				p + Vector3.DOWN * 3.0, LAYER_WORLD)
			var hit: = dss.intersect_ray(q)
			var stair_fall: = 0.0
			if stair_pl != null and not hit.is_empty():
				stair_fall = ParlRoute.grand_fall(stair_pl, at, hit.position)
			if not hit.is_empty() and at.y - (hit.position as Vector3).y - stair_fall > PRONE_DROP:
				if not TickCrew.phase or TickCrew.tally(&"Soldier.prone_lip_refused"):
					prone_lip_refused += 1
				return false
	return true






func go_recline(face: Vector3, urgency: = 0.8, turn: = 0.0) -> bool:
	return prone != null and prone.go_recline(face, urgency, turn)



func is_reclined() -> bool:
	return prone != null and prone.reclined()



func get_up_from_prone(urgency: = 0.4, run: = false) -> void :
	if prone != null:
		prone.get_up(urgency, run)



func is_prone() -> bool:
	return prone != null and prone.active()



func prone_settled() -> bool:
	return prone != null and prone.settled()



func prone_crawl(p: PackedVector3Array, urgency: = 0.3, back: = false) -> void :
	if prone != null:
		prone.crawl(p, urgency, back)






func may_go_prone() -> bool:
	if dead or downed or revive_due or drown_t >= 0.0 or carrier != null:
		return false
	if below or in_melee or surrendered or cuffed:
		return false
	if traversing_trench() or traversing_ladder() or cover_entry_active():
		return false
	if vault_state != Vault.NONE or dive_clip != null or blast_state != Blast.NONE:
		return false
	if drag_target != null or heal_target != null or being_dragged or stretcher_role != StretcherRole.NONE:
		return false
	if digging or mortar_loading or crate_drill or seated or on_hull:
		return false
	if firing_rpg or mounting_weapon:
		return false

	if global_position.y < -0.35 or global_position.y > 1.2:
		return false
	if global_position.y < WaterNet.WATER_Y + SHORE_ABOVE:
		return false
	if brain != null and (brain.in_trench() or brain.garrisoned()):
		return false
	return true





func set_prone_capsule(on: bool) -> void :
	if on == _prone_cap_on or _cap == null or not (_cap.shape is CapsuleShape3D):
		return
	_prone_cap_on = on


	if crew_ticked and TickCrew.phase:
		crew_out.append(_lay_capsule.bind(on))
		return
	_lay_capsule(on)



func _lay_capsule(on: bool) -> void :
	if _cap == null or not (_cap.shape is CapsuleShape3D):
		return
	var capsule: = _cap.shape as CapsuleShape3D
	if on:
		capsule.radius = PRONE_CAP_R
		capsule.height = PRONE_CAP_LEN
		_cap.position = Vector3(0.0, PRONE_CAP_R, PRONE_CAP_Z)
		_cap.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	else:
		capsule.radius = 0.38
		capsule.height = COVER_STAND_CAP_HEIGHT
		_cap.position = Vector3(0.0, COVER_STAND_CAP_Y, 0.0)
		_cap.rotation = Vector3.ZERO



func on_prone_change(down: bool) -> void :
	if down:
		halt_stance_draw()
	if game != null and game.has_method("on_soldier_prone"):
		game.call("on_soldier_prone", self, down)




func set_crouch_now(c: float) -> void :
	crouch_amount = clampf(c, 0.0, 1.0)
	crouch_target = crouch_amount
	_crouch_draw = crouch_amount
	_crouch_draw_v = 0.0



func halt_stance_draw() -> void :
	lean_target = 0.0
	lean_amount = 0.0
	_lean_draw = 0.0
	_lean_draw_v = 0.0




const _PSEEK: = [&"parameters/pseek0/seek_request", &"parameters/pseek1/seek_request"]

func _push_prone(delta: float) -> void :
	if not _prone_tree_ok:
		return
	var pb: = prone
	var tw: = pb.tree if pb != null else 0.0
	if not push_dedupe or tw != _pmix_set:
		_pmix_set = tw
		_tree.set(&"parameters/pmix/blend_amount", tw)
	if tw <= 0.0:
		if _pose.prone > 0.0:
			_pose.prone = 0.0
			_pose.prone_aim = 0.0
			_pose.prone_lean = 0.0
			_pose.prone_hug = 0.0
			_pose.prone_back = 0.0
			_prone_aim_draw = 0.0
		return
	_pose.prone = tw
	_pose.prone_back = _approach(_pose.prone_back, 1.0 if pb.reclined() else 0.0, 3.5, delta)
	var cur: = pb.clip
	var old: = pb.fade_clip
	_set_pact(pb.slot, cur, pb.clip_phase)
	_set_pact(1 - pb.slot, old, pb.fade_phase)


	var exf: = ProneBody.ease_w(pb.xf)
	var aw: = ProneBody.ease_w(pb.act_w)
	var bw: = exf if pb.slot == 1 else 1.0 - exf
	if old == null:
		bw = 1.0 if pb.slot == 1 else 0.0
	_tree.set(&"parameters/pab/blend_amount", bw)
	_tree.set(&"parameters/pact/blend_amount", aw if (cur != null or old != null) else 0.0)
	var aim_on: = aiming and pb.can_aim()
	_prone_aim_draw = _approach(_prone_aim_draw, 1.0 if aim_on else 0.0, 5.0, delta)
	_pose.prone_aim = _prone_aim_draw
	if aim_on:
		_pose.aim_target = aim_point
	_pose.prone_lean = pb.lean
	_pose.prone_hug = prone_hug
	_pose.prone_impact = prone_impact
	_pose.prone_carry = pb.carry
	_pose.prone_act = aw if cur != null else 0.0
	_pose.prone_act_seq = ProneAnim.clip_index(cur) * 2 + pb.slot

	_pose.aim_blend = 0.0
	_pose.lean = 0.0


func _set_pact(i: int, c: FluidTake, phase: float) -> void :
	if c == null or _pact_node[i] == null:
		return
	if _pact_clip[i] != c.baked:
		_pact_clip[i] = c.baked
		_pact_node[i].animation = StringName("robot/" + String(c.baked))
	_tree.set(_PSEEK[i], c.time_at(phase))



func _prone_wire_out(delta: float) -> void :
	var pb: = prone
	prone_phase = pb.phase
	prone_tree = pb.tree
	prone_clip = ProneAnim.clip_index(pb.clip)
	prone_clip_t = pb.clip_phase
	prone_fade = ProneAnim.clip_index(pb.fade_clip)
	prone_fade_t = pb.fade_phase
	prone_slot = pb.slot
	prone_xf = pb.xf
	prone_w = pb.act_w
	prone_lean = pb.lean
	prone_low = pb.low


	var hug_to: = 0.0

	if pb.lying() and not pb.reclined():
		hug_to = clampf((suppression - 0.5) / 0.4, 0.0, 1.0) * (0.35 if aiming else 1.0)
	prone_hug = move_toward(prone_hug, hug_to, delta / 0.4)






func _prone_release_check(delta: float) -> void :
	_prone_frozen_t += delta
	var covered: = not _anim_on or _prone_frozen_t > PRONE_FREEZE_MAX


	var lay_due: = _prone_lay > 0 and blast_state == Blast.NONE
	var bf = body_fall
	var rig_ph: int = int(bf.phase) if bf != null else -1
	var rig_on: = rig_ph == BODY_FALL.Phase.FALL or rig_ph == BODY_FALL.Phase.LIE
	if lay_due:
		if rig_on:




			_lay_prone_fall(false)
			covered = true
		elif not covered and rig_ph != BODY_FALL.Phase.CAPTURE and _pose != null:
			if _prone_lay == 2 and _pose.snap_ready:
				_lay_prone_fall(true)
				_prone_lay = 0
				covered = true
			elif _prone_lay == 1:
				_prone_lay = 2
				_pose.request_snapshot()
	if is_instance_valid(_ragdoll) and _ragdoll.active and _ragdoll.weight >= 0.97:
		covered = true








	if prone_throw_on and blast_state != Blast.NONE and _anim_on and not covered:
		var f = body_fall
		var rig_has: bool = f != null and f.thrown\
		and (int(f.phase) == BODY_FALL.Phase.FALL or int(f.phase) == BODY_FALL.Phase.LIE)
		var rig_coming: bool = f != null and f.thrown and int(f.phase) == BODY_FALL.Phase.CAPTURE
		if rig_has:
			covered = true
		elif not rig_coming and _pose != null and _pose.snap_ready:
			covered = true
			_pose.start_snapshot_fade(PRONE_THROW_FADE)
			if not TickCrew.phase or TickCrew.tally(&"Soldier.prone_throw_fades"):
				prone_throw_fades += 1
	if covered:


		if _prone_lay > 0 and not rig_on and blast_state == Blast.NONE:
			_lay_prone_fall(false)
		_prone_lay = 0
		prone.release()
		_prone_frozen_t = 0.0
	_prone_wire_out(delta)








const PRONE_KNEE_LOW: = 0.6
const PRONE_PRINT_STEP: = 0.32
var _prone_fx_clip: FluidTake = null
var _prone_fx_phase: = 0.0
var _prone_fx_low: = 0.0
var _prone_fx_slid: = 0.0
var _prone_fx_at: = Vector3.INF


var prone_impact: = 0.0

func _prone_fx(delta: float) -> void :
	prone_impact = maxf(0.0, prone_impact - delta / 0.32)
	var pb: = prone
	var going: = pb.phase == ProneBody.Phase.GOING_DOWN
	var c: = pb.clip
	var fwd: = _prone_fwd()
	var v: = Vector3(_planar_velocity.x, 0.0, _planar_velocity.z)
	var dir: = v.normalized() if v.length_squared() > 0.04 else fwd
	if going:
		var strong: = clampf(v.length() / RUN_SPEED, 0.25, 1.0)

		if _prone_fx_low < PRONE_KNEE_LOW and pb.low >= PRONE_KNEE_LOW:
			_prone_ground(0, dir, strong)

		if c != null and c == _prone_fx_clip:
			var at: = ProneAnim.chest_phase(c)
			if _prone_fx_phase < at and pb.clip_phase >= at:
				_prone_ground(1, dir, strong)
				prone_impact = clampf(0.55 + strong * 0.45, 0.0, 1.0)

	var moving: = going and v.length() > 0.5 or pb.crawling()
	if moving:
		if _prone_fx_at == Vector3.INF:
			_prone_fx_at = global_position
		_prone_fx_slid += global_position.distance_to(_prone_fx_at)
		_prone_fx_at = global_position
		if _prone_fx_slid >= PRONE_PRINT_STEP:
			_prone_fx_slid = 0.0
			_prone_ground(2, dir, 0.6)
	else:
		_prone_fx_at = Vector3.INF
		_prone_fx_slid = 0.0
	_prone_fx_clip = c
	_prone_fx_phase = pb.clip_phase
	_prone_fx_low = pb.low




func _prone_ground(kind: int, dir: Vector3, strong: float) -> void :
	if game == null:
		return
	var fwd: = _prone_fwd()
	var tracks = game.arena.tracks if "arena" in game and game.arena != null\
	and "tracks" in game.arena else null
	match kind:
		0:
			if game.has_method("spawn_slide_dust"):
				game.call("spawn_slide_dust", global_position, dir, 
					maxi(1, roundi(3.0 * strong)), 0.8 * strong, 1.0)
			if tracks != null and is_on_floor() and tracks.has_method("print_slide"):
				tracks.print_slide(global_position, dir, 1.0, true)
		1:
			var at: = global_position + fwd * PRONE_CHEST_FWD
			if game.has_method("spawn_dust"):
				game.call("spawn_dust", at, dir, maxi(2, roundi(6.0 * strong)), 
					1.15 * strong, 1.1)
			if tracks != null and is_on_floor() and tracks.has_method("print_body"):
				tracks.print_body(at, dir, true)
			if not net_puppet and game.has_method("on_sound"):
				game.call("on_sound", self, at, Game.Sfx.DOWN, false)
		_:
			if tracks != null and is_on_floor() and tracks.has_method("print_body"):
				tracks.print_body(global_position + fwd * 0.2, dir, false)



func _prone_wire_in() -> void :
	if prone == null:
		return
	prone.from_wire(prone_phase, prone_tree, prone_clip, prone_clip_t, prone_fade, 
		prone_fade_t, prone_slot, prone_xf, prone_w, prone_lean, prone_low)
	set_prone_capsule(prone_low >= ProneBody.LOW_AT)


	if prone_phase != _wire_prone_seen:
		if prone_phase == ProneBody.Phase.DOWN:
			puppet_prone_downs += 1
		elif prone_phase == ProneBody.Phase.GETTING_UP:
			puppet_prone_ups += 1
		_wire_prone_seen = prone_phase

	if prone.clip != null and prone_w > 0.5 and not puppet_prone_keys.has(prone.clip.key):
		TickCrew.keep(puppet_prone_keys, prone.clip.key, true)



static var puppet_prone_downs: = 0
static var puppet_prone_ups: = 0
static var puppet_prone_keys: = {}
var _wire_prone_seen: = 0







func set_prone_pose() -> void :













	if _anim_on and _pose != null and _skel != null:
		_prone_pending = true
		_pose.request_snapshot()
		return
	_do_prone(false)



var _prone_pending: = false
var _prone_shift_due: = false

const CRAWL_SNAP_FADE: = 0.42













static var crawl_takes: = not UserArgs.args.has("--oldwoundcrawl")
const CRAWL_TAKE_RATE: = 0.7
const CRAWL_TAKE_FADE: = 0.8





static var slow_crawl_in: = not UserArgs.args.has("--oldcrawlin")
const CRAWL_IN_FADE: = 2.4
const CRAWL_IN_HOLD: = 2.0
const CRAWL_IN_ROLL: = 0.4
var _take_hold: = 0.0
var _take_path: = PackedVector3Array()
var crawl_take: = false

var _take_pending: = 0
var _take_t: = 0.0

var _take_seen: = false

func _do_prone(faded: bool) -> void :
	_prone_pending = false
	if dead:
		return
	_face_body_axis()
	_kill_fall_tween()
	if faded:
		var eq = _lying_pivot()




		release_lie(0.05)
		if eq != null:
			_fall.quaternion = eq



		crawl_blend = 1.0
		_pose.start_snapshot_fade(CRAWL_SNAP_FADE)
		_prone_shift_due = true
	else:
		release_lie(CRAWL_ROLL_TIME)
	var tw: = create_tween()
	_fall_tween = tw
	tw.tween_property(_fall, "quaternion", FALL_PRONE, CRAWL_ROLL_TIME)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_crawl_roll_t = 0.0
	_yaw_snap = (_yaw_snap + 1) % 256



func _take_ok() -> bool:
	return prone != null and _prone_tree_ok and ProneAnim.ready()\
	and not net_puppet and _fall != null




func _crawl_take_w() -> float:
	if crawl_take:
		return 1.0
	if net_puppet and downed and not dead and prone_tree > 0.5:
		return 1.0
	return 0.0




func _enter_take(faded: bool) -> void :
	_take_pending = 0
	if not crawling or dead or not downed or prone == null:
		return


	var head: = - global_transform.basis.z
	var face_up: = false
	if _pose != null and _skel != null and _pose.shoulders_ready:
		var g: = _skel.global_transform
		var hips: Vector3 = g * _pose.hips_local
		var sl: Vector3 = g * _pose.shoulder_local[SoldierPose.LEFT]
		var sr: Vector3 = g * _pose.shoulder_local[SoldierPose.RIGHT]
		var up_body: = (sl + sr) * 0.5 - hips
		if up_body.length_squared() > 0.0001 and (sl - sr).length_squared() > 0.0001:
			face_up = (sl - sr).normalized().cross(up_body.normalized()).y > 0.2
			up_body.y = 0.0
			if up_body.length_squared() > 0.0001:
				head = up_body.normalized()
	crawl_take = true
	_take_t = 0.0
	_kill_fall_tween()




	release_lie(0.05)


	head.y = 0.0
	if head.length_squared() > 0.0001:
		head = head.normalized()
		rotation.y = atan2( - head.x, - head.z)
	_yaw_snap = (_yaw_snap + 1) % 256
	_fall.quaternion = Quaternion.IDENTITY
	_snap_turn()
	prone.enter_lying(CRAWL_TAKE_RATE * (CRAWL_IN_ROLL if slow_crawl_in and face_up else 1.0))
	var path: = PackedVector3Array([crawl_to])
	var side: = 1 if (crawl_to - global_position).dot(global_transform.basis.x) >= 0.0 else -1
	_take_hold = 0.0
	if face_up and prone.roll_from_back(side):
		prone.crawl_on_landing(path, 0.0)
	elif slow_crawl_in:

		_take_hold = CRAWL_IN_HOLD
		_take_path = path
	else:
		prone.crawl(path, 0.0)
	if faded:
		_pose.start_snapshot_fade(CRAWL_IN_FADE if slow_crawl_in else CRAWL_TAKE_FADE, 
			false, false, false, SoldierPose.SNAP_SMOOTH, true)




func _take_crawl_tick(delta: float) -> void :
	_take_t += delta
	prone.tick(delta)
	prone.advance(delta)
	_prone_wire_out(delta)

	if _take_hold > 0.0:
		_take_hold -= delta
		if _take_hold <= 0.0:
			prone.crawl(_take_path, 0.0)

	if slow_crawl_in and prone.wounded_rate < CRAWL_TAKE_RATE and not prone.rolling()\
	and not prone.landing_pending():
		prone.wounded_rate = CRAWL_TAKE_RATE


	var going: = _take_hold > 0.0 or prone.on_route() or prone.rolling()\
	or prone.landing_pending()
	if crawl_effort() <= 0.0 or (_take_t > 1.0 and not going):
		stop_crawl()
		return


	if _anim_on and _pose != null and not _pose.snapshot_fading():
		_pose.request_snapshot()


	elif crawl_copy_on and _anim_on and _pose != null:
		_pose.refresh_in_fade()





static var crawl_copy_on: = not UserArgs.args.has("--oldcrawlcopy")

static var crawl_leaves: = 0
static var crawl_leaves_unfaded: = 0

static var crawl_leaves_in_fade: = 0
static var crawl_leaves_far: = 0


func _leave_take() -> void :
	crawl_take = false
	_take_pending = 0
	var faded: = _anim_on and _pose != null and _pose.snap_fresh()
	crawl_leaves += 1
	if _anim_on and _pose != null and not faded:
		crawl_leaves_unfaded += 1
		if _pose.snapshot_fading():
			crawl_leaves_in_fade += 1
		if _mass_motion() and game != null and game.soldier_px < 40.0:
			crawl_leaves_far += 1
	if prone != null:
		prone.reset()
		_prone_wire_out(0.0)
	_kill_fall_tween()
	rotate_y(PI)
	_yaw_snap = (_yaw_snap + 1) % 256
	if _fall != null:
		_fall.quaternion = FALL_PRONE
	_snap_turn()
	if faded:
		_pose.start_snapshot_fade(CRAWL_TAKE_FADE, false, false, false, SoldierPose.SNAP_SMOOTH, true)






func _lying_pivot():
	if _pose == null or _skel == null or not _pose.shoulders_ready:
		return null
	var g: = _skel.global_transform
	var hips: Vector3 = g * _pose.hips_local
	var head: Vector3 = g * _pose.head_local
	var sl: Vector3 = g * _pose.shoulder_local[SoldierPose.LEFT]
	var sr: Vector3 = g * _pose.shoulder_local[SoldierPose.RIGHT]




	var up: = global_transform.basis.z
	up.y = 0.0
	var left: = sl - sr
	if up.length_squared() < 0.0001 or left.length_squared() < 0.004:
		return null
	up = up.normalized()
	left = left - up * left.dot(up)
	if left.length_squared() < 1e-06:
		return null
	left = left.normalized()
	var m: = Basis(left, up, left.cross(up))
	var p: = global_transform.basis.orthonormalized().inverse() * m\
	* Basis(Vector3.UP, PI).inverse()
	return p.orthonormalized().get_rotation_quaternion()






var _yaw_snap: = 0














static var snap_turn_on: = not UserArgs.args.has("--oldsnapturn")








static var snap_nodes_on: = not UserArgs.args.has("--oldsnapnodes")

func _snap_turn() -> void :
	if not snap_turn_on:
		return
	reset_physics_interpolation()
	pose_this_frame()






func pose_this_frame() -> void :
	if snap_turn_on and _skel != null and _anim_on:


		if TickCrew.phase and not old_anim_switch:
			TickCrew.note(pose_this_frame)
			return
		_skel.advance(0.0)

		if snap_nodes_on:
			call_deferred(&"_snap_placed")



func _snap_placed() -> void :
	if is_inside_tree():
		reset_physics_interpolation()




func _face_body_axis() -> void :
	if _pose == null or _skel == null or _fall == null:
		return
	var g: = _skel.global_transform
	var hips: Vector3 = g * _pose.hips_local




	var chest: = hips
	if _pose.shoulders_ready:
		chest = (g * _pose.shoulder_local[SoldierPose.LEFT]
			+ g * _pose.shoulder_local[SoldierPose.RIGHT]) * 0.5
	else:
		chest = g * _pose.head_local
	var along: = chest - hips
	along.y = 0.0
	if along.length_squared() < 0.04:
		return
	var z: = global_transform.basis.z
	z.y = 0.0
	if z.length_squared() < 1e-06:
		return
	var dyaw: = z.normalized().signed_angle_to(along.normalized(), Vector3.UP)
	if absf(dyaw) < 0.08:
		return
	rotate_y(dyaw)
	_fall.quaternion = Quaternion(Vector3.UP, - dyaw) * _fall.quaternion
	_yaw_snap = (_yaw_snap + 1) % 256
	_snap_turn()


func add_suppression(v: float) -> void :
	suppression = minf(1.0, suppression + v / nerve)
	if v > 0.01:
		_fired_on_msec = SimClock.ms()




func under_fire() -> bool:
	return suppression > JAM_DRILL.UNDER_FIRE_SUPP\
	or SimClock.ms() - _fired_on_msec < JAM_DRILL.UNDER_FIRE_MS






















func release_hands() -> void :
	clear_escort_gait()

	if rope_to != null and is_instance_valid(rope_to) and rope_to.rope_by == self:
		rope_to.rope_drop()


	if rope_body != null and (rope_body.busy() or _rope_down()):
		rope_stop()
	for patient in [drag_target, heal_target]:
		if is_instance_valid(patient) and patient.rescue_holder == self:
			patient.rescue_holder = null
			patient.being_dragged = false
			patient.being_healed = false
	escort_touch = null
	escort_touch_blend = 0.0
	if _pose != null:
		_pose.drag = 0.0
		_pose.medic = 0.0
		_pose.escort_touch = 0.0
		_pose.escort_reach = 0.0
		_pose.escort_contact_requested = false
	drag_target = null
	heal_target = null
	drag_blend = 0.0
	medic_blend = 0.0
	lip_refused = false
	_pull_to = Vector3.INF


	stretcher_role = StretcherRole.NONE
	stretcher_blend = 0.0
	ghost_at = Vector3.INF
	if _pose != null:
		_pose.stretcher_w = 0.0


func _die() -> void :
	if dead:
		return


	if not downed:
		_down_frame = Engine.get_physics_frames()




	if prone != null and prone.active() and not downed:
		_go_down(null)
	stop_aid()


	if gun_act != 0 or _gun_posed:
		GUN_MOUNT.clear(self)
	dead = true
	concealed = false
	_cancel_rpg()
	if is_instance_valid(rescue_holder):
		rescue_holder.release_hands()
	rescue_holder = null
	release_hands()
	_end_blast(true)
	drown_t = -1.0
	revive_due = false
	end_wound_limp()




	if ladder != Ladder.NONE:
		_end_ladder()



	salvage_mags = spare_mags
	salvage_nades = grenades + kit_nades
	if cls.worth_inheriting():
		salvage_cls = cls

	if Royale.on and not net_puppet and game != null and game.get("royale") != null and game.royale.loot != null:
		game.royale.loot.on_death(self)

	if crawl_take:
		_leave_take()
	crawling = false
	being_dragged = false
	being_healed = false
	collision_layer = 0
	collision_mask = BODY_MASK
	halt()
	if _ring:
		_ring.queue_free()
		_ring = null




	if not downed and knock_t <= 0.0:
		_kill_fall_tween()
		var tw: = create_tween()
		_fall_tween = tw
		tw.set_parallel(true)
		tw.tween_property(_fall, "quaternion", FALL_SUPINE, 0.55)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(_fall, "position:y", DOWN_LIFT, 0.55)
	died.emit(self)







func _freeze_pose() -> void :
	if _pose == null:
		return
	if not _pose.bake_ready:




		var was: = _anim_on
		_anim_on = true
		_push_to_animation(0.0, true)
		_anim_on = was
		_pose.bake_now()
	_pose.apply_baked()

















func retire() -> void :
	if retired or not dead:
		return
	retired = true




	_anim_on = false
	if _tree != null:
		_tree.active = false
	if _pose != null:
		_pose.active = false

	if _screen != null:
		_screen.queue_free()
		_screen = null

	if brain != null and is_instance_valid(brain):
		_leave_squad()
		brain.queue_free()
		brain = null




	_freeze_pose()

	_kill_fall_tween()
	set_physics_process(false)
	set_process(false)
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0


	if _cap != null:
		_cap.set_deferred("disabled", true)






















func _leave_squad() -> void :
	if brain == null or not is_instance_valid(brain):
		return
	var sq = brain.get("squad")
	if sq != null and is_instance_valid(sq) and sq.has_method("forget"):
		sq.forget(self)


func vanish() -> void :
	if retired:
		return
	retired = true
	surrendered = true
	cuffed = false
	captor = null
	guarding = null
	clear_guard_gait()
	visible = false
	_anim_on = false
	if _tree != null:
		_tree.active = false
	if _pose != null:
		_pose.active = false
	if _screen != null and is_instance_valid(_screen):
		_screen.queue_free()
		_screen = null
	if _rag != null and is_instance_valid(_rag):
		_rag.queue_free()
		_rag = null
	if brain != null and is_instance_valid(brain):
		_leave_squad()
		brain.queue_free()
		brain = null
	_kill_fall_tween()
	halt()
	set_physics_process(false)
	set_process(false)
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	if _cap != null:
		_cap.set_deferred("disabled", true)















func set_xray(on: bool, tint: Color) -> void :
	if on == _xray_on and ( not on or tint == _xray_tint):
		return
	_xray_on = on
	_xray_tint = tint
	if on and _xray_mat == null:
		_xray_mat = StandardMaterial3D.new()
		_xray_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_xray_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


		_xray_mat.no_depth_test = true
		_xray_mat.render_priority = 120
		_xray_mat.cull_mode = BaseMaterial3D.CULL_BACK
	if _xray_mat != null:
		_xray_mat.albedo_color = Color(tint.r, tint.g, tint.b, XRAY_ALPHA)
	_apply_overlay()







static var thermal_mat: Material = null
static var thermal_suit_mat: Material = null

var thermal_on: = false


func _apply_thermal() -> void :
	var gun: Array = []
	if _pose != null and _pose.rifle_node != null and is_instance_valid(_pose.rifle_node):
		gun = _all_meshes(_pose.rifle_node)
	for mi in _all_meshes(self):
		if not is_instance_valid(mi) or not (mi is MeshInstance3D) or not mi.visible:
			continue
		if mi == _ring or mi == _contact:
			continue
		var suit: = (mi as Node).has_meta(&"ghillie")
		(mi as MeshInstance3D).material_overlay = thermal_suit_mat if suit else thermal_mat
		(mi as MeshInstance3D).set_instance_shader_parameter(&"heat_scale", 
			0.45 if gun.has(mi) else 1.0)
	thermal_on = true





func _apply_overlay() -> void :
	if thermal_mat != null:

		FLOOR_OUTLINE.shed(_line_kept)
		_apply_thermal()
		return
	if thermal_on:

		thermal_on = false
		for mi in _all_meshes(self):
			if is_instance_valid(mi) and mi is MeshInstance3D:
				(mi as MeshInstance3D).material_overlay = null



	var line: bool = _xray_on and FLOOR_OUTLINE.on
	if line:
		FLOOR_OUTLINE.wear(self, _line_kept, _xray_tint)
	else:
		FLOOR_OUTLINE.shed(_line_kept)
	var m: Material = null
	if line:
		pass
	elif _xray_on:
		m = _xray_mat
	elif net_outline_on:
		m = _net_outline_mat()
	if _xray_meshes.is_empty() or (m != null and _overlay_stale):
		_xray_meshes = _all_meshes(_model)
		_overlay_stale = false




	for mi in _xray_meshes:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).material_overlay = m





func line_refresh() -> void :
	if _xray_on and FLOOR_OUTLINE.on and thermal_mat == null:
		FLOOR_OUTLINE.wear(self, _line_kept, _xray_tint)



func line_worn() -> bool:
	return not _line_kept.is_empty()









var net_outline_on: = false


var _overlay_stale: = false
static var _outline_mat: ShaderMaterial = null


func set_net_outline(on: bool) -> void :
	if on == net_outline_on:
		return
	net_outline_on = on
	if on:
		_overlay_stale = true
	_apply_overlay()


static func _net_outline_mat() -> ShaderMaterial:
	if _outline_mat == null:





		var ring: = ShaderMaterial.new()
		ring.shader = preload("res://shaders/net_outline_ring.gdshader")
		ring.render_priority = StructureMat.net_priority() + 2
		_outline_mat = ShaderMaterial.new()
		_outline_mat.shader = preload("res://shaders/net_outline.gdshader")
		_outline_mat.render_priority = StructureMat.net_priority() + 1
		_outline_mat.next_pass = ring
	return _outline_mat


static func _all_meshes(n: Node) -> Array:
	var out: = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_all_meshes(c))
	return out


static func _find_class(n: Node, cls: String) -> Node:
	if n.get_class() == cls:
		return n
	for c in n.get_children():
		var r: = _find_class(c, cls)
		if r:
			return r
	return null


func _diag_silence(n: Node) -> void :
	if n is VisualInstance3D:
		(n as Node3D).set_notify_transform(false)
	for c in n.get_children():
		_diag_silence(c)
