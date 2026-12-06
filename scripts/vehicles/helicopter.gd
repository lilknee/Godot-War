class_name Helicopter
extends Node3D




































































const AIRFRAME_PATH: = "res://scripts/vehicles/heli_airframe.gd"

const HELLFIRE_PATH: = "res://scripts/weapons/hellfire.gd"


const DOOR_GUN_PATH: = "res://scripts/vehicles/door_gun.gd"
static var _airframe_script = null
static var _hellfire_script = null


static func airframe():
	if _airframe_script == null:
		_airframe_script = load(AIRFRAME_PATH)
	return _airframe_script


static func hellfire_script():
	if _hellfire_script == null:
		_hellfire_script = load(HELLFIRE_PATH)
	return _hellfire_script



static func scene_for(kind: int) -> String:
	return String(airframe().scene(kind))


static func bake_for(kind: int) -> String:
	return String(airframe().bake(kind))



static func name_for(kind: int) -> String:
	return String(airframe().name_of(kind))




static func gunship_of(f: int) -> int:
	var k: = Faction.hull_for(f, Vehicle.Kind.HIND, 0, true)
	return k if k >= 0 and k < Vehicle.ROLE.size() and Vehicle.ROLE[k] == Vehicle.Kind.HIND\
	else Vehicle.Kind.HIND


static func gunship_label(f: int) -> String:
	return "%s GUNSHIP" % name_for(gunship_of(f))




const MAIN_ROTOR: = "MainRotor"
const TAIL_ROTOR: = "TailRotor"
const CANNON: = "Cannon"
const CANNON_MUZZLE: = "Cannon/Muzzle"
const POD_L: = "PodL"
const POD_R: = "PodR"





const ROTOR_R: = 8.65
const MAST_Y: = 3.5






const SKY_TOP: = 8.0













const ROTOR_RATE: = TAU * 3.6
const TAIL_RATE: = TAU * 7.4




const SPIN_UP: = 6.2
const SPIN_DOWN: = 9.0

const LIFT_AT: = 0.86



const G: = 9.81


const CRUISE_ALT: = 19.0




const OBSTACLE_CLEAR: = 11.0



const LOOK_AHEAD: = 26.0







const TOP_SPEED: = 24.0



const SLOW_SPEED: = 7.0




const ACCEL: = 5.4



const VEL_GAIN: = 0.62

const MAX_PITCH: = deg_to_rad(31.0)
const MAX_BANK: = deg_to_rad(40.0)















const ATTITUDE_RATE: = 1.55
const ATT_WN: = 3.4
const ATT_ZETA: = 0.88



const YAW_RATE: = deg_to_rad(62.0)


const HOVER_YAW_RATE: = deg_to_rad(84.0)
const YAW_WN: = 2.4
const YAW_ZETA: = 1.0

const CLIMB_RATE: = 7.2
const DESCEND_RATE: = 4.6


const VERT_GAIN: = 1.05


const ARRIVE: = 6.0
const SLOW_AT: = 34.0




const BOB_AMP: = 0.34
const BOB_RATE: = 0.63
const SWAY_AMP: = deg_to_rad(1.9)








const ROPE_DOORS: Array[Vector3] = [
	Vector3(-1.55, 2.45, -0.9), Vector3(-1.55, 2.45, 1.1), 
	Vector3(1.55, 2.45, -0.9), Vector3(1.55, 2.45, 1.1), 
]



const DOOR_SIDE: = Vector3(1.55, 0.0, 0.1)
const BOARD_STANDOFF: = 2.2



const ROPE_ALT: = 11.0





const PICKUP_ALT: = 7.5




const ROPE_CARRY_SPEED: = 10.0



const ROPE_ALT_TOL: = 0.9
const ROPE_SETTLE: = 0.7



const DISC_CLEAR: = 4.0





const LZ_SEARCH_R: = 14.0
const LZ_RING: = 7.5
const LZ_FLAT: = 1.1





const LZ_CLEAR: = 13.0







const HIT_MAJOR: = 120.0





const UPSET_T: = 3.6
const UPSET_YAW: = deg_to_rad(150.0)
const UPSET_ROLL: = deg_to_rad(30.0)
const UPSET_SINK: = 3.6
const UPSET_SHOVE: = 4.5


const JOLT: = 0.32



const DAMAGE_SMOKE: = 0.12
const DAMAGE_FIRE: = 0.3
const ENGINE_AT: = Vector3(0.55, 3.25, -1.1)
























const FIRE_HEAT_DECAY: = 2.4
const FLINCH_AT: = 5.0
const FLINCH_T: = 1.35
const FLINCH_SHOVE: = 6.8
const FLINCH_ROLL: = deg_to_rad(12.0)
const FLINCH_YAW: = deg_to_rad(26.0)

const FLINCH_SINK: = Vector2(-2.6, 2.0)
const FLINCH_CD: = Vector2(1.9, 3.4)
const FLINCH_MIN_ALT: = 6.0








const SEP_R: = 36.0
const SEP_ACCEL: = 4.2



const SEP_CLIMB: = 5.0


const STAND_APART: = ROTOR_R * 2.0 + 4.0



const LAND_SEP_R: = ROTOR_R * 2.0 + 2.0







const LIFT_CLEAR: = 13.0


const TOUCH_SPEED: = 1.9

const PAD_NEAR: = 4.5




const WALK_BOARD: = 90.0










const ROCKETS: = 16
const RIPPLE: = 0.115












const PASS_ROCKETS: = 8







const BREAK_TIME: = 5.2
const BREAK_RANGE: = 190.0









const EMPTY_LOITER: = 26.0








const REARM_TIME: = 60.0
const REARM_CRATES: = 5.0
const REARM_PRICE: = 400.0




































const FLARE_SALVOS: = 2
const REACT: = Vector2(0.35, 0.8)
const FLARE_TTG: = 1.7




const EVADE_T: = 3.4
const EVADE_SPEED: = 1.1
const EVADE_ACCEL: = 9.6
const EVADE_BANK: = deg_to_rad(58.0)
const EVADE_YAW_RATE: = deg_to_rad(115.0)
const EVADE_FLOOR: = 7.0
const EVADE_DIVE: = 1.8

const EVADE_EASE: = 3.2


const REARM_WAIT: = 3.0

const HOME_R: = 40.0


static var home_rules: bool = not UserArgs.args.has("--oldhelihome")


const HURT_HOME: = 0.55
const REPAIR_TIME: = 90.0

static var mend_wait: bool = not UserArgs.args.has("--oldhelimend")

static var mend_gradual: bool = not UserArgs.args.has("--oldhelimendall")
var _repair_t: = 0.0
static var flares_on: = not UserArgs.args.has("--noflares")
static var break_on: = not UserArgs.args.has("--nobreak")




const AIR_EVADE: = preload("res://scripts/vehicles/air_evade.gd")
var evade = null
var evade_speed: = EVADE_SPEED
var evade_floor: = EVADE_FLOOR


static var old_pad_land: = UserArgs.args.has("--oldpadland")




const ROCKET_MIN: = 26.0
const ROCKET_MAX: = 145.0



const ROCKET_ARC: = deg_to_rad(9.0)



const RUN_IN_ARC: = deg_to_rad(52.0)
















const ROCKET_BIAS: = 0.046
const ROCKET_SPREAD: = 0.034








const CANNON_ARMOUR: = 30.0
const CANNON_RATE: = 0.24
const CANNON_BURST: = 6
const CANNON_GAP: = 1.35
const CANNON_RANGE: = 96.0



const CANNON_ARC: = deg_to_rad(58.0)
const CANNON_TRAVERSE: = deg_to_rad(105.0)
const CANNON_DEPRESS: = deg_to_rad(52.0)



const CANNON_SPREAD: = deg_to_rad(1.15)






const HF_MIN: = 45.0
const HF_MAX: = 235.0
const HF_ARC: = deg_to_rad(20.0)
const HF_LAY: = 0.9
const HF_GAP: = 2.4
const HF_STANDOFF: = 165.0

const CHIN_STOW: = deg_to_rad(8.0)
const CHIN_LAID: = 0.06

const TADS_ARC: = deg_to_rad(120.0)
const TADS_RATE: = deg_to_rad(140.0)

var _hf_t: = 0.0
var _hf_lay: = 0.0

var _hf_live = null







const SEARCH_R: = 165.0
const LOOK_EVERY: = 1.1


const TARGET_LAPSE: = 6.0



const STANDOFF: = 78.0

const RANGE_K: = 0.92

var range_attack: = false


const DOOR_STANDOFF: = 46.0












const SPIN_START: = deg_to_rad(60.0)
const SPIN_ACCEL: = deg_to_rad(70.0)
const SPIN_MAX: = deg_to_rad(400.0)



const CRASH_DRAG: = 0.3
const CRASH_G: = 12.5









const CRASH_LIFT_FADE: = 9.5
const CRASH_SINK0: = 0.9
const CRASH_SINK_MAX: = 8.5















const CRASH_FLARE: = deg_to_rad(11.0)
const CRASH_LAST_FLARE: = deg_to_rad(14.0)
const CRASH_BUCK: = deg_to_rad(20.0)
const CRASH_ROCK: = deg_to_rad(26.0)



const CRASH_ROLL: = deg_to_rad(32.0)



const CRASH_WN: = 2.3




const CRASH_DISC_FADE: = 1.4




















enum CrashKind{SPIN, SPIRAL, GLIDE}

const CRASH_KIND_W: = [0.5, 0.28, 0.22]




const CRASH_SMOKE: = 0.055
const CRASH_ROTOR_KEEP: = 0.42




const CRASH_BLAST: = 1.35












const BLADE_THROW: = 13.0
const BLADE_LIFT: = 7.5
const BLADE_SPIN: = 9.0


const BLADE_CARRY: = 0.55



const DEBRIS_G: = 16.0



const DEBRIS_DRAG: = 3.4
const DEBRIS_LIFE: = 5.0






const WASH_REACH = 32.0


const WASH_MIN = 0.035



const EXCLUDE_REFRESH: = 60

enum State{GROUNDED, SPOOLING, LIFTING, CRUISE, HOVER, LANDING, CRASHING, 
	ROPING}

var veh: Vehicle = null
var game: Node = null

var state: int = State.GROUNDED


var dest: = Vector3.INF
var target_man: Soldier = null
var target_hull: Vehicle = null



var target_struct = null


var pad: = Vector3.INF

var rockets: = ROCKETS

var hellfires: = 0
var hellfires_fired: = 0

var flares: = FLARE_SALVOS
var fired: = 0



var warnings: = 0
var flares_fired: = 0
var breaks: = 0
var rearm_short: = false


var _rearm_paid: = false

var net_rearm_left: = 0.0
var _rearm_ring: RearmRing = null

const _MARKS: = preload("res://scripts/ui/hull_readout.gd")
var bursts: = 0
var passes: = 0
var sorties: = 0



var _vel: = Vector3.ZERO
var _rpm: = 0.0
var _alt: = 0.0
var _pitch: = 0.0
var _roll: = 0.0
var _yaw: = 0.0
var _want_yaw: = 0.0
var _bob: = 0.0

var _rotor: Node3D = null
var _tail: Node3D = null
var _cannon: Node3D = null


var _elev: Node3D = null
var _muzzle: Node3D = null
var _pods: Array[Node3D] = []

var _tubes: Array = []
var _disc: MeshInstance3D = null


var _disc_alpha: = 0.235
var _tail_disc: MeshInstance3D = null

var _blades: Array = []
var _flap: = INF


var _sensor: Node3D = null
var _pnvs: Node3D = null
var _sensor_yaw: = 0.0
var _pnvs_yaw: = 0.0
var _rails: Array[MeshInstance3D] = []
var _pod_rounds: Array[MeshInstance3D] = []
var _shown_stores: = -1


var airframe_name: = "HIND"
var rotor_r: = ROTOR_R
var mast_y: = MAST_Y
var sky_top: = SKY_TOP
var engine_at: = ENGINE_AT
var rotor_rate: = ROTOR_RATE
var tail_rate: = TAIL_RATE
var rotor_dir: = 1.0
var droop: = 0.0
var cone: = 0.0
var top_speed: = TOP_SPEED
var accel_max: = ACCEL
var max_bank: = MAX_BANK
var att_wn: = ATT_WN
var yaw_rate: = YAW_RATE
var hover_yaw_rate: = HOVER_YAW_RATE
var search_r: = SEARCH_R
var radar_r: = 0.0
var rockets_max: = ROCKETS
var pass_rockets: = PASS_ROCKETS
var ripple: = RIPPLE
var rocket_max: = ROCKET_MAX
var hellfires_max: = 0
var cannon_rate: = CANNON_RATE
var cannon_burst: = CANNON_BURST
var cannon_gap: = CANNON_GAP
var cannon_range: = CANNON_RANGE
var cannon_arc: = CANNON_ARC
var cannon_depress: = CANNON_DEPRESS
var cannon_elevate: = 0.2
var cannon_traverse: = CANNON_TRAVERSE
var cannon_spread: = CANNON_SPREAD
var cannon_armour: = CANNON_ARMOUR
var door_side: = DOOR_SIDE


var air_boxes: Array = []



var door_gun: Node3D = null


var _beam_side: = 0.0
var _wash: RotorWash = null

var _look_t: = 0.0
var _seen_t: = 0.0
var _ripple_t: = 0.0
var _ripple_left: = 0


var _break_t: = 0.0
var _empty_t: = 0.0



var _going_home: = false




var _told_target: = false
static var old_helitold: bool = UserArgs.args.has("--oldhelitold")




var _resume_at: = Vector3.INF
var _tube: = 0
var _bias: = Vector3.ZERO
var _rearm_t: = 0.0



var _threats: Array[SamMissile] = []
var _flared: = {}
var _react_t: = -1.0
var _evade_t: = 0.0
var _evade_dir: = Vector3.ZERO
var _evade_w: = 0.0
var _cannon_yaw: = 0.0
var _cannon_pitch: = 0.0
var _cannon_t: = 0.0
var _cannon_left: = 0

var _thump_t: = 0.0

var _bed: = -1

var _doppler: = 0.0



var _debris: Array = []
var _debris_t: = 0.0

var _crash_t: = 0.0


var _crash_phase: = 0.0
var _crash_side: = 1.0

var crash_kind: int = CrashKind.SPIN
var _spin_dir: = 1.0
var _spin_top: = SPIN_MAX
var _spin_acc: = SPIN_ACCEL
var _crash_turn: = 0.0
var _crash_fade: = CRASH_LIFT_FADE
var _crash_sink_max: = CRASH_SINK_MAX
var _crash_drag: = CRASH_DRAG
var _crash_amp: = 1.0
var _crash_wob: = 1.0
var _crash_catch_at: = 0.0
var _crash_catch_len: = 1.0
var _crash_catch_k: = 0.0
var _spin: = 0.0
var _smoke_t: = 0.0
var _crashed: = false



var aircrew: Array = []




var _lz: = Vector3.INF


var _land_at: = Vector3.INF



var _rope_pending: = false
var _rope_toward: = Vector3.INF
var _rope_out: = false
var _rope_at: = Vector3.INF

var _pickup: = false






var roof: RoofDrop = null
var _rope_deck: = INF
var _rope_lift: = ROPE_ALT


var _rope_spot: = Vector3.INF


var _damaged: = false
var _upset_t: = 0.0
var _upset_len: = 1.0
var _upset_yaw: = 0.0
var _upset_roll: = 0.0
var _upset_sink: = 0.0
var _upset_side: = 0.0
var _dmg_smoke_t: = 0.0
var _dmg_fire_t: = 0.0

var _fire_heat: = 0.0
var _flinch_cd: = 0.0
var _flinch_side: = 0.0

var fire_hits: = 0
var flinches: = 0



var _pitch_v: = 0.0
var _roll_v: = 0.0
var _yaw_v: = 0.0


var _sep_w: = 0.0

var _ground_q: = PhysicsRayQueryParameters3D.new()


var _exclude: Array[RID] = []
var _exclude_t: = 0


func setup(v: Vehicle, g: Node, model: Node3D) -> void :
	veh = v
	game = g
	_read_airframe()
	Veterancy.man_aircraft(g, v, self)
	_rotor = model.get_node_or_null(MAIN_ROTOR) as Node3D
	_tail = model.get_node_or_null(TAIL_ROTOR) as Node3D
	_cannon = model.get_node_or_null(CANNON) as Node3D
	_elev = model.get_node_or_null(CANNON + "/Elev") as Node3D


	_muzzle = model.get_node_or_null(CANNON_MUZZLE) as Node3D
	if _muzzle == null and _elev != null:
		_muzzle = _elev.get_node_or_null("Muzzle") as Node3D
	for nm in [POD_L, POD_R]:
		var mk: = model.get_node_or_null(nm) as Node3D
		if mk != null:
			_pods.append(mk)
			var tubes: Array[Node3D] = []
			for c in mk.get_children():
				if c is Node3D and String(c.name).begins_with("Tube"):
					tubes.append(c as Node3D)
			_tubes.append(tubes)
	_sensor = model.get_node_or_null("Sensor") as Node3D
	_pnvs = model.get_node_or_null("Pnvs") as Node3D
	for i in hellfires_max:
		var r: = model.get_node_or_null("Hellfire%d" % i) as MeshInstance3D
		if r != null:
			_rails.append(r)
	for nm in ["RocketsL", "RocketsR"]:
		var r: = model.get_node_or_null(nm) as MeshInstance3D
		if r != null:
			_pod_rounds.append(r)
	if _rotor != null:
		for c in _rotor.get_children():
			if c is MeshInstance3D and String(c.name).begins_with("Blade"):
				var span: Vector3 = (c as MeshInstance3D).get_aabb().get_center()
				span.y = 0.0
				if span.length_squared() < 0.01:
					continue

				_blades.append([c, (c as Node3D).basis, 
					span.normalized().cross(Vector3.UP).normalized()])
	if _rotor == null or _tail == null:
		push_warning("%s is missing its rotors -- re-run its bake" % airframe_name)
	if rockets_max > 0 and (_cannon == null or _pods.size() < 2):
		push_warning("%s is missing a moving part -- re-run its bake" % airframe_name)


	if UserArgs.args.has("--nodoorguns"):
		for n in ["GunL", "GunR"]:
			var gn: = model.get_node_or_null(n) as Node3D
			if gn != null:
				gn.visible = false
	elif model.get_node_or_null("GunL") != null or model.get_node_or_null("GunR") != null:
		var dg: Node3D = load(DOOR_GUN_PATH).new()
		dg.name = "DoorGuns"
		add_child(dg)
		if dg.setup(self, v, g, model):
			door_gun = dg
		else:
			dg.queue_free()
	_build_disc()
	_droop_blades()
	_show_stores()
	_yaw = veh.global_rotation.y
	_want_yaw = _yaw
	_bob = randf() * TAU
	_ground_q.collision_mask = Soldier.LAYER_WORLD
	_ground_q.collide_with_areas = false

	evade = AIR_EVADE.new()
	evade.setup(self)















func _build_disc() -> void :
	if _rotor == null:
		return


	_tail_disc = _blur_of(_tail, "TailBlur")
	var own: = _blur_of(_rotor, "Blur")
	if own != null:
		_disc = own
		_disc_alpha = 1.0
		return
	_disc = MeshInstance3D.new()
	_disc.name = "Disc"
	var cm: = CylinderMesh.new()
	cm.top_radius = rotor_r * 0.99
	cm.bottom_radius = rotor_r * 0.99
	cm.height = 0.02
	cm.radial_segments = 28
	cm.rings = 0
	_disc.mesh = cm
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED


	m.albedo_color = Color(0.2, 0.21, 0.22, 0.2)
	_disc.material_override = m
	_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_disc.position = Vector3(0.0, airframe().get_f(veh.kind, "disc_y", 0.12), 0.0)
	_disc.visible = false
	_rotor.add_child(_disc)





func _blur_of(under: Node3D, nm: String) -> MeshInstance3D:
	if under == null:
		return null
	var mi: = under.get_node_or_null(nm) as MeshInstance3D
	if mi == null or mi.mesh == null:
		return null
	var src: = mi.get_active_material(0) as StandardMaterial3D
	var m: = StandardMaterial3D.new()
	if src != null:
		m.albedo_texture = src.albedo_texture
		m.albedo_color = src.albedo_color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color.a = 0.0
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	return mi




func _read_airframe() -> void :
	var af = airframe()
	var k: int = veh.kind
	airframe_name = String(af.name_of(k))
	rotor_r = af.get_f(k, "rotor_r", ROTOR_R)
	mast_y = af.get_f(k, "mast_y", MAST_Y)
	sky_top = af.get_f(k, "sky_top", SKY_TOP)
	engine_at = af.get_v(k, "engine_at", ENGINE_AT)
	rotor_rate = af.get_f(k, "rotor_rate", ROTOR_RATE)
	tail_rate = af.get_f(k, "tail_rate", TAIL_RATE)
	rotor_dir = af.get_f(k, "rotor_dir", 1.0)
	droop = af.get_f(k, "droop", 0.0)
	cone = af.get_f(k, "cone", 0.0)
	top_speed = af.get_f(k, "top_speed", TOP_SPEED)
	accel_max = af.get_f(k, "accel", ACCEL)
	max_bank = af.get_f(k, "max_bank", MAX_BANK)
	att_wn = af.get_f(k, "att_wn", ATT_WN)
	yaw_rate = af.get_f(k, "yaw_rate", YAW_RATE)
	hover_yaw_rate = af.get_f(k, "hover_yaw_rate", HOVER_YAW_RATE)
	search_r = af.get_f(k, "search_r", SEARCH_R)
	radar_r = af.get_f(k, "radar_r", 0.0)
	rockets_max = af.get_i(k, "rockets", ROCKETS)
	pass_rockets = af.get_i(k, "pass_rockets", PASS_ROCKETS)
	ripple = af.get_f(k, "ripple", RIPPLE)
	rocket_max = af.get_f(k, "rocket_max", ROCKET_MAX)
	hellfires_max = af.get_i(k, "hellfires", 0)
	cannon_rate = af.get_f(k, "cannon_rate", CANNON_RATE)
	cannon_burst = af.get_i(k, "cannon_burst", CANNON_BURST)
	cannon_gap = af.get_f(k, "cannon_gap", CANNON_GAP)
	cannon_range = af.get_f(k, "cannon_range", CANNON_RANGE)
	cannon_arc = af.get_f(k, "cannon_arc", CANNON_ARC)
	cannon_depress = af.get_f(k, "cannon_depress", CANNON_DEPRESS)
	cannon_elevate = af.get_f(k, "cannon_elevate", 0.2)
	cannon_traverse = af.get_f(k, "cannon_traverse", CANNON_TRAVERSE)
	cannon_spread = af.get_f(k, "cannon_spread", CANNON_SPREAD)
	cannon_armour = af.get_f(k, "cannon_armour", CANNON_ARMOUR)
	door_side = af.door_side(k)
	air_boxes = (af.spec(k) as Dictionary).get("air_boxes", [])
	rockets = rockets_max
	hellfires = hellfires_max






func _show_stores() -> void :
	var key: = rockets * 16 + hellfires
	if key == _shown_stores:
		return
	_shown_stores = key
	var gone: = hellfires_max - hellfires
	for i in _rails.size():
		_rails[i].visible = i >= gone
	if _pod_rounds.size() == 2 and rockets_max > 0:

		var fired_n: = rockets_max - rockets
		var per: = rockets_max / 2
		_pod_rounds[0].visible = (fired_n + 1) / 2 < per
		_pod_rounds[1].visible = fired_n / 2 < per







func _droop_blades() -> void :
	if _blades.is_empty() or (droop == 0.0 and cone == 0.0):
		return
	var lift: = clampf((_rpm - 0.25) / 0.65, 0.0, 1.0)
	lift = lift * lift * (3.0 - 2.0 * lift)
	var up: = cone if airborne() else cone * 0.35
	var flap: = lerpf( - droop, up, lift)
	if absf(flap - _flap) < 0.0004:
		return
	_flap = flap
	for b: Array in _blades:
		var n: = b[0] as Node3D
		if is_instance_valid(n) and n.get_parent() == _rotor:
			n.basis = Basis(b[2] as Vector3, flap) * (b[1] as Basis)












func order_to(at: Vector3) -> void :






	if state != State.CRASHING and HeliLand.take(self, at):
		return
	if home_rules and pad != Vector3.INF and state != State.CRASHING\
	and Vector2(at.x - pad.x, at.z - pad.z).length() <= HOME_R:
		land(pad)
		return


	if evade != null and not veh.player and evade.remembers():
		at = evade.edge_of(at)
	dest = Vector3(at.x, 0.0, at.z)
	target_man = null
	target_hull = null
	target_struct = null



	_going_home = false
	_resume_at = Vector3.INF
	_break_t = 0.0



	_cancel_pickup()
	_rope_pending = false
	if state == State.ROPING:


		return
	_forget_drop()
	if state == State.GROUNDED or state == State.LANDING:
		_begin_launch()
	elif state != State.CRASHING and state != State.SPOOLING:
		state = State.CRUISE














func can_attack(who) -> bool:
	if veh == null or veh.dead or state == State.CRASHING:
		return false
	if who == null or not is_instance_valid(who):
		return false


	if door_gun != null:
		return door_gun.can_hit(who)
	if who is Soldier:
		var s: = who as Soldier


		return not s.dead and not s.downed and s.team != veh.team and not s.below
	if who is Vehicle:
		var v: = who as Vehicle
		if v.dead or v.team == veh.team or v == veh:
			return false
		return v.heli == null or not v.heli.airborne()




	if who is StructureDamage.Target:
		return who.standing() and who.team() != veh.team
	return false



func attack(who) -> bool:
	if not can_attack(who):
		return false


	if evade != null and not veh.player and evade.remembers():
		var tn: Node3D = (who.host as Node3D) if who is StructureDamage.Target else (who as Node3D)
		if _keeps_out_of(tn):
			return false

	range_attack = false
	target_struct = null
	if who is Soldier:
		target_man = who
		target_hull = null
	elif who is Vehicle:
		target_hull = who
		target_man = null
	else:
		target_struct = who
		target_man = null
		target_hull = null
	_seen_t = 0.0
	_told_target = veh.player and not old_helitold
	dest = Vector3.INF
	_going_home = false
	_resume_at = Vector3.INF
	_break_t = 0.0
	_cancel_pickup()
	_rope_pending = false
	if state == State.ROPING:
		return true
	_forget_drop()
	if state == State.GROUNDED or state == State.LANDING:
		_begin_launch()
	elif state != State.CRASHING and state != State.SPOOLING:
		state = State.CRUISE
	return true


func stop() -> void :
	dest = Vector3.INF
	_resume_at = Vector3.INF
	_cancel_pickup()
	_rope_pending = false
	_forget_drop()
	if state == State.CRUISE:
		state = State.HOVER




var held: = false







func land(at: Vector3) -> void :
	if veh == null or veh.dead or state == State.CRASHING:
		return







	if state == State.LANDING and _land_at != Vector3.INF\
	and Vector2(at.x - _land_at.x, at.z - _land_at.z).length() <= PAD_NEAR:
		return
	target_man = null
	target_hull = null
	target_struct = null
	_going_home = false
	_resume_at = Vector3.INF
	_break_t = 0.0
	_cancel_pickup()
	_rope_pending = false
	_forget_drop()
	_land_at = Vector3(at.x, 0.0, at.z)
	dest = _land_at
	if state == State.GROUNDED and Vector2(at.x - veh.global_position.x, 
			at.z - veh.global_position.z).length() <= PAD_NEAR * 3.0:
		_land_at = Vector3.INF
		dest = Vector3.INF
		return
	if state == State.GROUNDED or state == State.LANDING:
		_begin_launch()
	elif state != State.SPOOLING:
		state = State.CRUISE




func repaired() -> void :
	_damaged = false


func cancel_orders() -> void :
	stop()
	target_man = null
	target_hull = null
	target_struct = null


func has_orders() -> bool:
	return dest != Vector3.INF or _live_target() != null or _lz != Vector3.INF\
	or _rope_pending or state == State.ROPING





func order_point() -> Vector3:
	if dest != Vector3.INF:
		return dest
	return _lz


func airborne() -> bool:
	return state != State.GROUNDED and state != State.SPOOLING


func label() -> String:
	var s: = "%d/%d" % [rockets, rockets_max]
	if hellfires_max > 0:
		s = "%dHF %s" % [hellfires, s]
	if door_gun != null:
		s = "%d%%" % int(round(100.0 * float(door_gun.belt()) / maxf(float(door_gun.belt_full()), 1.0)))
	if veh != null and veh.bay != null and veh.bay.aboard() > 0:
		s += " +%d" % veh.bay.aboard()
	return s



func dry() -> bool:
	return _dry()





func _dry() -> bool:

	if door_gun != null:
		return door_gun.dry()
	if rockets_max + hellfires_max <= 0:
		return false
	return rockets <= 0 and hellfires <= 0



func _short_of_stores() -> bool:
	return rockets < rockets_max or hellfires < hellfires_max\
	or (flares_on and flares < FLARE_SALVOS)\
	or (door_gun != null and door_gun.short())


func damaged() -> bool:
	return _damaged















func collect(at: Vector3, walk: = false) -> void :
	if veh == null or veh.dead or state == State.CRASHING:
		return


	if state == State.ROPING:
		return






	if TroopBay.board_fix and walk and veh.player and _boards_on_ground(at):
		_lz = Vector3.INF
		_pickup = false
		return
	var lz: = _find_lz(Vector3(at.x, 0.0, at.z))



	if state == State.GROUNDED and Vector2(lz.x - veh.global_position.x, 
			lz.z - veh.global_position.z).length() <= PAD_NEAR * 3.0:
		_lz = Vector3.INF
		return
	_lz = lz
	_pickup = true
	dest = lz
	target_man = null
	target_hull = null
	target_struct = null
	_going_home = false
	_resume_at = Vector3.INF
	_rope_pending = false
	_forget_drop()
	if state == State.GROUNDED or state == State.LANDING:
		_begin_launch()
	elif state != State.CRASHING and state != State.SPOOLING\
	and state != State.ROPING:
		state = State.CRUISE



func _boards_on_ground(at: Vector3) -> bool:
	var here: = Vector2(at.x, at.z)
	if state == State.GROUNDED:
		return here.distance_to(Vector2(veh.global_position.x, veh.global_position.z))\
		<= WALK_BOARD
	if state == State.LANDING:
		var spot: = _landing_spot()
		if spot == Vector3.INF:
			spot = veh.global_position
		return here.distance_to(Vector2(spot.x, spot.z)) <= WALK_BOARD
	return false




func pickup_spot() -> Vector3:
	if state == State.ROPING and _rope_at != Vector3.INF:
		return _rope_at
	if _lz != Vector3.INF:
		return _lz
	return Vector3(veh.global_position.x, 0.0, veh.global_position.z)


func pickup_yaw() -> float:
	return _yaw



func deck_at(p: Vector3) -> float:
	return _ground_under(p)


func _begin_pickup_hover() -> void :
	state = State.ROPING
	roof = null
	_rope_at = Vector3(_lz.x, 0.0, _lz.z)
	_rope_deck = _ground_under(_rope_at)
	_rope_lift = _clear_lift(_rope_at, _rope_deck, PICKUP_ALT)
	_rope_out = false
	_break_t = 0.0
	dest = Vector3.INF



func pickup_finished() -> void :
	if not _pickup:
		return
	_pickup = false
	_lz = Vector3.INF
	_rope_out = false
	_rope_deck = INF
	if state == State.ROPING:
		state = State.CRUISE if dest != Vector3.INF or _live_target() != null\
		else State.HOVER



func can_board() -> bool:
	return state == State.GROUNDED




func boarding_point() -> Vector3:
	if veh == null:
		return Vector3.INF
	if state == State.GROUNDED or _lz == Vector3.INF:
		var p: Vector3 = veh.global_transform\
		* (door_side + Vector3(BOARD_STANDOFF, 0.0, 0.0))
		return Vector3(p.x, _ground_under(p), p.z)
	var side: = Vector3(cos(_yaw), 0.0, - sin(_yaw))
	var nose: = Vector3( - sin(_yaw), 0.0, - cos(_yaw))
	var at: = _lz + side * (door_side.x + BOARD_STANDOFF) + nose * - door_side.z
	return Vector3(at.x, _ground_under(at), at.z)



func _collecting() -> bool:
	if veh == null or veh.bay == null:
		return false
	return veh.bay.has_claims() or veh.bay.aboard() > 0





func _cancel_pickup() -> void :
	if _lz == Vector3.INF and not _pickup:
		return
	var hovering: = _pickup and state == State.ROPING
	_lz = Vector3.INF
	_pickup = false
	if hovering:
		_rope_out = false
		_rope_deck = INF
		state = State.HOVER
	if veh != null and veh.bay != null:
		veh.bay.close_pickup()









func _find_lz(at: Vector3) -> Vector3:
	var cands: Array[Vector3] = [at]
	for ring in [LZ_SEARCH_R * 0.5, LZ_SEARCH_R]:
		for k in 8:
			var a: = float(k) * TAU / 8.0
			cands.append(at + Vector3(cos(a), 0.0, sin(a)) * float(ring))
	for c in cands:
		var deck: = _ground_under(c)
		var flat: = true
		if game != null and ("vehicles" in game):
			for v: Vehicle in game.vehicles:
				if v == veh or not is_instance_valid(v) or v.heli != null:
					continue
				if Vector2(v.global_position.x - c.x, 
						v.global_position.z - c.z).length() < LZ_CLEAR:
					flat = false
					break
		if not flat:
			continue
		for k in 6:
			var a: = float(k) * TAU / 6.0
			var d: = _ground_under(c + Vector3(cos(a), 0.0, sin(a)) * LZ_RING)
			if absf(d - deck) > LZ_FLAT:
				flat = false
				break
		if flat:
			return Vector3(c.x, 0.0, c.z)
	return at





func _forget_drop() -> void :
	if state == State.ROPING:
		return
	roof = null
	_rope_spot = Vector3.INF








func request_rope(toward: = Vector3.INF) -> void :
	if veh == null or not airborne():
		return
	if state == State.CRASHING:




		if not _crashed and veh.bay != null:
			veh.bay.begin_rope(toward)
		return
	if veh.dead:
		return
	_rope_toward = toward
	_rope_pending = true
	_cancel_pickup()



	_forget_drop()
	if state == State.HOVER or (state == State.CRUISE and dest == Vector3.INF):
		_begin_rope_descent()













func deliver(at: Vector3, toward: = Vector3.INF) -> bool:
	if not can_deliver():
		return false
	var spot: = Vector3(at.x, 0.0, at.z)




	var on_roof: = RoofDrop.plan_for(game, at, veh)
	if on_roof == null and state == State.GROUNDED and Vector2(spot.x - veh.global_position.x, 
			spot.z - veh.global_position.z).length() <= PAD_NEAR * 3.0:
		return veh.bay.unload(toward) > 0
	if on_roof != null:
		spot = Vector3(on_roof.hover.x, 0.0, on_roof.hover.z)
	else:
		spot = RoofDrop.off_blocks(game, spot, veh.kind)
	order_to(spot)
	roof = on_roof
	_rope_spot = spot if on_roof == null else Vector3.INF
	_rope_toward = toward
	_rope_pending = true
	return true






func can_deliver() -> bool:
	if veh == null or veh.dead or state == State.CRASHING or veh.bay == null\
	or veh.bay.aboard() <= 0:
		return false
	return not (state == State.ROPING and not _pickup)


func _begin_rope_descent() -> void :
	state = State.ROPING



	if roof == null and _rope_spot == Vector3.INF:
		roof = RoofDrop.plan(game, veh.global_position, veh.kind, _yaw)
	var at: Vector3 = veh.global_position
	if roof != null:
		at = roof.hover
	elif _rope_spot != Vector3.INF and not RoofDrop.old:
		at = _rope_spot
	else:
		at = RoofDrop.off_blocks(game, at, veh.kind)
	_rope_at = Vector3(at.x, 0.0, at.z)
	_rope_deck = roof.deck if roof != null else _ground_under(_rope_at)
	_rope_lift = _clear_lift(_rope_at, _rope_deck, ROPE_ALT)
	_rope_out = false
	_break_t = 0.0



func rope_finished() -> void :
	_rope_out = false
	_rope_pending = false
	roof = null
	_rope_spot = Vector3.INF
	_rope_deck = INF
	if state != State.ROPING:
		return
	state = State.CRUISE if dest != Vector3.INF or _live_target() != null\
	else State.HOVER



func ground_here() -> float:
	return _ground_under(veh.global_position) if veh != null else 0.0





func rope_deck() -> float:
	if state == State.ROPING and _rope_deck != INF and not RoofDrop.old:
		return _rope_deck
	return ground_here()






func _clear_lift(at: Vector3, deck: float, base: float) -> float:
	if RoofDrop.old:
		return base
	var top: = RoofDrop.top_near(game, at, rotor_r + 1.0)
	for r: float in [rotor_r * 0.5, rotor_r + 1.0]:
		for k in 8:
			var a: = (float(k) + 0.5 * float(r < rotor_r)) * TAU / 8.0
			top = maxf(top, _ground_under(at + Vector3(cos(a), 0.0, sin(a)) * r))


	return maxf(base, top - deck + DISC_CLEAR - mast_y)


func _tick_roping() -> void :
	if _rope_out or veh.bay == null:
		return
	var here: = veh.global_position
	if _rope_deck != INF and not RoofDrop.old:


		if roof != null and not roof.standing():
			roof = null
			_rope_deck = _ground_under(_rope_at)
			_rope_lift = _clear_lift(_rope_at, _rope_deck, ROPE_ALT)
		if absf(_rope_deck + _rope_lift - here.y) > ROPE_ALT_TOL\
		or absf(_vel.y) > ROPE_SETTLE:
			return


		if roof != null:
			if not roof.can_rope(here, _vel, _yaw, veh.bay._rope_doors()):
				return
			_rope_at = Vector3(here.x, 0.0, here.z)
	else:
		var want: = PICKUP_ALT if _pickup else ROPE_ALT
		if absf(_alt - want) > ROPE_ALT_TOL or absf(_vel.y) > ROPE_SETTLE:
			return


	_rope_out = veh.bay.begin_pickup() if _pickup\
	else veh.bay.begin_rope(_rope_toward)


func _begin_launch() -> void :
	if state == State.LANDING:

		state = State.LIFTING
		return
	state = State.SPOOLING
	sorties += 1
	if pad == Vector3.INF:
		pad = Vector3(veh.global_position.x, 0.0, veh.global_position.z)







func net_tick(delta: float) -> void :
	_spin_rotors(delta)
	_tick_sound(delta)
	_tick_damage_fx(delta)
	_tick_debris(delta)


	if door_gun != null:
		door_gun.net_tick(delta)


	_show_stores()
	if _elev != null:
		_cannon_yaw = veh._turret_yaw
		_cannon_pitch = veh._mg_yaw
		_apply_chin_gun()
		_tick_sensors(delta)


	if veh.bay != null:
		veh.bay.net_rope_tick(delta)
	if veh.dead or state == State.CRASHING:
		return
	_alt = veh.global_position.y - _ground_under(veh.global_position)
	_tick_wash()

	_show_rearm()




func net_impact(travel: Vector3) -> void :
	if _crashed:
		return
	_crashed = true
	state = State.CRASHING
	if _disc != null:
		_disc.visible = false
	if door_gun != null:
		door_gun.on_wreck()
	_break_rotors(travel)
	veh.start_cookoff(Vector3(0.0, 1.4, 0.0))


func tick(delta: float) -> void :
	if veh == null or game == null:
		return
	_spin_rotors(delta)
	_tick_sound(delta)
	_tick_damage_fx(delta)
	_fire_heat = maxf(0.0, _fire_heat - FIRE_HEAT_DECAY * delta)
	_flinch_cd = maxf(0.0, _flinch_cd - delta)


	if door_gun != null:
		door_gun.tick(delta)
	if state == State.CRASHING:
		_tick_crash(delta)
		return
	if veh.dead:
		return
	_alt = veh.global_position.y - _ground_under(veh.global_position)
	_tick_threats(delta)
	match state:
		State.GROUNDED:
			_tick_grounded(delta)
		State.SPOOLING:
			_tick_spooling(delta)
		_:
			_tick_flight(delta)
	_tick_wash()

	if not (SandboxTest.on and SandboxTest.ai_off(veh)):
		_tick_weapons(delta)


func _tick_grounded(delta: float) -> void :
	_vel = Vector3.ZERO
	_pitch_v = 0.0
	_roll_v = 0.0
	_yaw_v = 0.0
	_sep_w = 0.0
	veh.global_position.y = _ground_under(veh.global_position)
	_pitch = move_toward(_pitch, 0.0, ATTITUDE_RATE * delta)
	_roll = move_toward(_roll, 0.0, ATTITUDE_RATE * delta)
	_apply_attitude()


	if home_rules and _at_pad() and (_damaged or veh.hp < veh.max_hp()):





		if mend_gradual:
			veh.hp = minf(veh.max_hp(), veh.hp + veh.max_hp() * delta / REPAIR_TIME)
			_repair_t += delta
			if veh.hp >= veh.max_hp() - 0.001:
				_repair_t = 0.0
				repaired()
		else:
			_repair_t += delta
			if _repair_t >= REPAIR_TIME:
				_repair_t = 0.0
				veh.hp = veh.max_hp()
				repaired()
	else:
		_repair_t = 0.0






	if mend_wait and home_rules and _at_pad() and (_damaged or veh.hp < veh.max_hp() * HURT_HOME):
		return








	if _collecting() or held:
		return
	if veh.player:



		if _resume_at != Vector3.INF and not _short_of_stores() and _rearm_t <= 0.0:
			var back: = _resume_at
			_resume_at = Vector3.INF
			order_to(back)
		return


	if door_gun != null:
		return
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = LOOK_EVERY * 2.0
	if _dry():
		return
	if _pick_target():
		_begin_launch()


func _tick_spooling(delta: float) -> void :
	veh.global_position.y = _ground_under(veh.global_position)
	_apply_attitude()
	if _rpm >= LIFT_AT:
		state = State.LIFTING




func _tick_flight(delta: float) -> void :
	var here: = veh.global_position
	var aim: = _flight_target()
	var want_v: = _want_velocity(aim, here)


	if _evade_w > 0.0:
		want_v = want_v.lerp(_evade_dir * (top_speed * evade_speed), _evade_w)






	var err: = want_v - Vector3(_vel.x, 0.0, _vel.z)
	var accel: = err * VEL_GAIN



	accel += _separation(here)



	var nose: = Vector3( - sin(_yaw), 0.0, - cos(_yaw))
	var side: = Vector3(cos(_yaw), 0.0, - sin(_yaw))
	var up_e: = 0.0
	if _upset_t > 0.0:
		_upset_t = maxf(_upset_t - delta, 0.0)
		up_e = clampf(_upset_t / maxf(_upset_len, 0.01), 0.0, 1.0)
		up_e *= up_e
		accel += side * (_upset_side * up_e)
	var accel_lim: = lerpf(accel_max, EVADE_ACCEL, _evade_w)
	if accel.length() > accel_lim:
		accel = accel.normalized() * accel_lim

	_vel.x += accel.x * delta
	_vel.z += accel.z * delta


	var want_alt: = _want_altitude(here, aim)
	var alt_err: = want_alt - _alt
	var want_climb: = clampf(alt_err * VERT_GAIN, - DESCEND_RATE, CLIMB_RATE)
	if state == State.LANDING:





		want_climb = - clampf(_alt * VERT_GAIN, TOUCH_SPEED, DESCEND_RATE)
	want_climb -= _upset_sink * up_e


	if _evade_w > 0.0 and state != State.LANDING:



		var over: = _alt - evade_floor
		var dive: = - minf(DESCEND_RATE * EVADE_DIVE, sqrt(2.0 * 4.5 * maxf(over, 0.0)))\
		if over > 0.0 else - over * VERT_GAIN
		want_climb = lerpf(want_climb, dive, _evade_w)
	_vel.y = move_toward(_vel.y, want_climb, 5.5 * delta)

	veh.global_position += _vel * delta







	var along: = accel.dot(nose)
	var across: = accel.dot(side)
	var want_pitch: = clampf(atan2( - along, G), - MAX_PITCH, MAX_PITCH)
	var bank_lim: = lerpf(max_bank, EVADE_BANK, _evade_w)
	var want_roll: = clampf(atan2(across, G) + _upset_roll * up_e, 
		- bank_lim, bank_lim)





	_pitch_v += (att_wn * att_wn * (want_pitch - _pitch)
		- 2.0 * ATT_ZETA * att_wn * _pitch_v) * delta
	_roll_v += (att_wn * att_wn * (want_roll - _roll)
		- 2.0 * ATT_ZETA * att_wn * _roll_v) * delta
	_pitch = clampf(_pitch + _pitch_v * delta, - MAX_PITCH, MAX_PITCH)
	_roll = clampf(_roll + _roll_v * delta, - bank_lim, bank_lim)

	_steer_nose(delta, aim, here)
	if up_e > 0.0:
		_yaw = wrapf(_yaw + _upset_yaw * up_e * delta, - PI, PI)
	_bob += delta * BOB_RATE
	_apply_attitude()
	if state == State.ROPING:
		_tick_roping()
	_tick_arrival(here, aim)




func _separation(here: Vector3) -> Vector3:
	_sep_w = 0.0
	if game == null or not ("vehicles" in game):
		return Vector3.ZERO
	var push: = Vector3.ZERO
	var my_id: = veh.get_instance_id()
	var climb: = false
	for v: Vehicle in game.vehicles:
		if v == veh or not is_instance_valid(v) or v.heli == null:
			continue
		if v.dead or not v.heli.airborne():
			continue
		var away: = here - v.global_position
		away.y = 0.0
		var d: = away.length()




		var r: = LAND_SEP_R if _stands_apart(v.heli) else SEP_R
		if d >= r:
			continue
		if d < 0.5:


			var a: = float(my_id % 360) * TAU / 360.0
			away = Vector3(cos(a), 0.0, sin(a))
			d = 0.5


		var x: = 1.0 - d / SEP_R
		var w: = x * x * (3.0 - 2.0 * x)
		push += away.normalized() * (SEP_ACCEL * w)
		_sep_w = maxf(_sep_w, w)
		if my_id > v.get_instance_id():
			climb = true
	if not climb:
		_sep_w = - _sep_w
	return push





func _landing_spot() -> Vector3:
	if _land_at != Vector3.INF:
		return _land_at
	if _going_home and pad != Vector3.INF:
		return pad
	return Vector3.INF





func _stands_apart(o: Helicopter) -> bool:
	if o == null or o.veh == null:
		return false
	var mine: = _landing_spot()
	var theirs: = o._landing_spot()
	if mine == Vector3.INF or theirs == Vector3.INF:
		return false
	if Vector2(mine.x - theirs.x, mine.z - theirs.z).length() < STAND_APART - 0.5:
		return false
	var here: = veh.global_position
	var there: = o.veh.global_position
	var my_d: = Vector2(here.x - mine.x, here.z - mine.z).length()
	var their_d: = Vector2(there.x - theirs.x, there.z - theirs.z).length()



	if my_d >= Vector2(here.x - theirs.x, here.z - theirs.z).length()\
	or their_d >= Vector2(there.x - mine.x, there.z - mine.z).length():
		return false
	return my_d < SEP_R and their_d < SEP_R














static func stand_for(g: Node3D, at: Vector3) -> Vector3:

	if Terraces.on:
		at = Terraces.off_rock(at)
	var flat_at: = Vector3(at.x, 0.0, at.z)
	if g == null or not g.is_inside_tree() or not ("vehicles" in g):
		return flat_at
	var taken: Array[Vector3] = []
	var hulls: Array[Vector3] = []
	var exclude: Array[RID] = []
	for v: Vehicle in g.vehicles:
		if not is_instance_valid(v):
			continue
		exclude.append(v.get_rid())
		if v.dead:
			continue
		if v.heli == null:
			hulls.append(v.global_position)
			continue
		if v.heli.pad != Vector3.INF:
			taken.append(v.heli.pad)
		if not v.heli.airborne():
			taken.append(v.global_position)
	if _stand_free(flat_at, taken):
		return flat_at
	var q: = PhysicsRayQueryParameters3D.new()
	q.collision_mask = Soldier.LAYER_WORLD
	q.collide_with_areas = false
	q.exclude = exclude
	var space: = g.get_world_3d().direct_space_state
	var half: = INF
	if "arena" in g and g.arena != null:
		half = float(g.arena.half) - ROTOR_R
	var fallback: = Vector3.INF


	for ring: float in [STAND_APART, STAND_APART * 1.5, STAND_APART * 2.2]:
		for k in 8:
			var a: = float(k) * TAU / 8.0
			var c: = flat_at + Vector3(cos(a), 0.0, sin(a)) * ring
			if absf(c.x) > half or absf(c.z) > half or not _stand_free(c, taken):
				continue
			if fallback == Vector3.INF:
				fallback = c
			if _stand_flat(space, q, c, hulls):
				return c
	return fallback if fallback != Vector3.INF else flat_at


static func _stand_free(c: Vector3, taken: Array[Vector3]) -> bool:
	for t: Vector3 in taken:
		if Vector2(t.x - c.x, t.z - c.z).length() < STAND_APART - 0.5:
			return false
	return true




static func _stand_flat(space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D, 
		c: Vector3, hulls: Array[Vector3]) -> bool:
	for h: Vector3 in hulls:
		if Vector2(h.x - c.x, h.z - c.z).length() < LZ_CLEAR:
			return false
	var deck: = _deck_at(space, q, c)
	for k in 6:
		var a: = float(k) * TAU / 6.0
		if absf(_deck_at(space, q, c + Vector3(cos(a), 0.0, sin(a)) * ROTOR_R) - deck) > LZ_FLAT:
			return false
	return true


static func _deck_at(space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D, 
		at: Vector3) -> float:
	q.from = Vector3(at.x, 120.0, at.z)
	q.to = Vector3(at.x, -6.0, at.z)
	var hit: = space.intersect_ray(q)
	return (hit.position as Vector3).y if not hit.is_empty() else 0.0
















func _flight_target() -> Vector3:
	if state == State.ROPING and _rope_at != Vector3.INF:



		return _rope_at





	if state == State.LANDING and _land_at != Vector3.INF and not old_pad_land:
		return _land_at
	if dest != Vector3.INF:
		return dest
	var t: = _live_target()
	if t != null and _break_t > 0.0:


		var out: = veh.global_position - t.global_position
		out.y = 0.0
		if out.length_squared() < 1.0:
			out = - veh.global_transform.basis.z
		return t.global_position + out.normalized() * BREAK_RANGE
	if t != null:



		var at: Vector3 = t.global_position
		var away: = veh.global_position - at
		away.y = 0.0
		if away.length_squared() < 1.0:
			away = Vector3.FORWARD
		return at + away.normalized() * _standoff_for(t)
	return Vector3(veh.global_position.x, 0.0, veh.global_position.z)


func _want_velocity(aim: Vector3, here: Vector3) -> Vector3:
	if state == State.LIFTING:



		return Vector3.ZERO
	var to: = Vector3(aim.x - here.x, 0.0, aim.z - here.z)
	var d: = to.length()
	if d < 0.5:
		return Vector3.ZERO


	var cap: = top_speed
	if d < SLOW_AT:
		cap = lerpf(0.0, top_speed, clampf(d / SLOW_AT, 0.0, 1.0))



	var nose: = Vector3( - sin(_yaw), 0.0, - cos(_yaw))
	var ahead: = to.normalized().dot(nose)
	cap = minf(cap, lerpf(SLOW_SPEED, top_speed, clampf(ahead, 0.0, 1.0)))

	if veh.bay != null and veh.bay.on_ropes() > 0:
		cap = minf(cap, ROPE_CARRY_SPEED)
	return to.normalized() * cap


func _want_altitude(here: Vector3, aim: Vector3) -> float:
	if state == State.LANDING:
		return 0.0
	if state == State.ROPING:
		if _rope_deck != INF and not RoofDrop.old:




			return _rope_deck + _rope_lift - _ground_under(here)
		return PICKUP_ALT if _pickup else ROPE_ALT




	var deck: = _ground_under(here)
	var lead: = here
	var flat: = Vector3(_vel.x, 0.0, _vel.z)
	if flat.length_squared() > 1.0:
		lead = here + flat.normalized() * LOOK_AHEAD
	elif aim != Vector3.INF:
		var to: = Vector3(aim.x - here.x, 0.0, aim.z - here.z)
		if to.length_squared() > 1.0:
			lead = here + to.normalized() * LOOK_AHEAD
	var over: = _ground_under(lead) - deck


	var sep: = SEP_CLIMB * maxf(_sep_w, 0.0)
	var want: = maxf(CRUISE_ALT, over + OBSTACLE_CLEAR) + sep


	if roof != null and not RoofDrop.old and Vector2(roof.hover.x - here.x, 
			roof.hover.z - here.z).length() < RoofDrop.CLIMB_AT:
		want = maxf(want, roof.deck + ROPE_ALT + RoofDrop.OVER - deck)
	return want








func _steer_nose(delta: float, aim: Vector3, here: Vector3) -> void :
	if state == State.ROPING:


		if roof != null and not _rope_out:
			var re: = wrapf(roof.yaw - _yaw, - PI, PI)
			_yaw_v += (YAW_WN * YAW_WN * re - 2.0 * YAW_ZETA * YAW_WN * _yaw_v) * delta
			_yaw_v = clampf(_yaw_v, - hover_yaw_rate, hover_yaw_rate)
			_yaw = wrapf(_yaw + _yaw_v * delta, - PI, PI)
			return


		_yaw_v = 0.0
		return
	if _evade_w > 0.3 and _evade_dir != Vector3.ZERO:


		_want_yaw = atan2( - _evade_dir.x, - _evade_dir.z)
		var ee: = wrapf(_want_yaw - _yaw, - PI, PI)
		_yaw_v += (YAW_WN * YAW_WN * 1.6 * ee - 2.0 * YAW_ZETA * YAW_WN * _yaw_v) * delta
		_yaw_v = clampf(_yaw_v, - EVADE_YAW_RATE, EVADE_YAW_RATE)
		_yaw = wrapf(_yaw + _yaw_v * delta, - PI, PI)
		return
	var t: = _live_target()
	var flat: = Vector3(_vel.x, 0.0, _vel.z)






	var sw: = clampf((flat.length() - SLOW_SPEED * 0.6) / (SLOW_SPEED * 0.8), 
		0.0, 1.0)
	sw = sw * sw * (3.0 - 2.0 * sw)
	var face: = Vector3.ZERO
	if flat.length_squared() > 1.0:
		face = flat
	elif aim != Vector3.INF:
		face = aim - here
	face.y = 0.0
	if t != null and is_instance_valid(t):
		var to: = t.global_position - here
		to.y = 0.0













		if to.length_squared() > 1.0:
			if face.length_squared() < 0.25\
			or face.normalized().angle_to(to.normalized()) < RUN_IN_ARC:
				face = to
			else:


				var blend: = to.normalized() * (1.0 - sw) + face.normalized() * sw
				face = blend if blend.length_squared() > 0.04 else face
	if face.length_squared() > 0.25:
		_want_yaw = atan2( - face.x, - face.z)





	if door_gun != null and t != null and is_instance_valid(t):
		var tw: = t.global_position - here
		tw.y = 0.0
		if tw.length_squared() > 1.0:
			var b: = atan2( - tw.x, - tw.z)

			var on_left: = wrapf(b - PI * 0.5, - PI, PI)
			var on_right: = wrapf(b + PI * 0.5, - PI, PI)
			var dl: = absf(wrapf(on_left - _yaw, - PI, PI))
			var dr: = absf(wrapf(on_right - _yaw, - PI, PI))
			if _beam_side == 0.0:
				_beam_side = -1.0 if dl <= dr else 1.0
			elif _beam_side < 0.0 and dr < dl - PI / 3.0:
				_beam_side = 1.0
			elif _beam_side > 0.0 and dl < dr - PI / 3.0:
				_beam_side = -1.0
			var beam: = on_left if _beam_side < 0.0 else on_right
			_want_yaw = lerp_angle(beam, _want_yaw, sw)
	else:
		_beam_side = 0.0
	var rate: = lerpf(hover_yaw_rate, yaw_rate, sw)
	var e: = wrapf(_want_yaw - _yaw, - PI, PI)

	_yaw_v += (YAW_WN * YAW_WN * e - 2.0 * YAW_ZETA * YAW_WN * _yaw_v) * delta
	_yaw_v = clampf(_yaw_v, - rate, rate)
	_yaw = wrapf(_yaw + _yaw_v * delta, - PI, PI)


func _apply_attitude() -> void :





	var b: = Basis.from_euler(Vector3(_pitch, _yaw, _roll), EULER_ORDER_YXZ)
	if state != State.CRASHING and airborne():


		b = b * Basis.from_euler(Vector3(sin(_bob * 1.7) * SWAY_AMP, 0.0, 
			sin(_bob) * SWAY_AMP))
	veh.global_transform.basis = b
	if airborne() and state != State.CRASHING:
		veh.global_position.y += sin(_bob * 0.9) * BOB_AMP * 0.02


func _tick_arrival(here: Vector3, aim: Vector3) -> void :
	match state:
		State.LIFTING:
			if _alt >= LIFT_CLEAR:
				state = State.CRUISE if dest != Vector3.INF\
				or _live_target() != null else State.HOVER
		State.CRUISE:



			if _evade_w > 0.3:
				return
			var d: = Vector2(aim.x - here.x, aim.z - here.z).length()







			if d <= ARRIVE or (_landing_spot() == Vector3.INF and absf(_sep_w) > 0.2\
			and d <= SEP_R):
				if _lz != Vector3.INF and d <= ARRIVE:
					_begin_pickup_hover()
				elif _rope_pending:
					_begin_rope_descent()
				elif _land_at != Vector3.INF and d <= ARRIVE:
					state = State.LANDING
				else:
					state = State.HOVER
				if _live_target() == null:
					dest = Vector3.INF
		State.HOVER:
			if _lz != Vector3.INF and Vector2(_lz.x - here.x, 
					_lz.z - here.z).length() <= ARRIVE:
				_begin_pickup_hover()
			elif _rope_pending:
				_begin_rope_descent()
			elif dest != Vector3.INF\
			and Vector2(dest.x - here.x, dest.z - here.z).length() > ARRIVE * 1.6:
				state = State.CRUISE
		State.LANDING:
			if _alt <= 0.35:
				state = State.GROUNDED
				veh.global_position.y = _ground_under(here)
				_vel = Vector3.ZERO



				if _land_at == Vector3.INF or _land_at == pad:


					_rearm_t = 0.0
				if _land_at == _lz:
					_lz = Vector3.INF
					dest = Vector3.INF
				_land_at = Vector3.INF
			elif _land_at != Vector3.INF\
			and Vector2(_land_at.x - here.x, _land_at.z - here.z).length() > PAD_NEAR * 2.5:


				state = State.CRUISE
				dest = _land_at















func _tick_rearm_run() -> void :


	var dry: = _dry()
	var bare: = flares_on and flares <= 0


	var hurt: = home_rules and (_damaged or (veh != null and veh.hp < veh.max_hp() * HURT_HOME))
	if ( not dry and not bare and not hurt) or pad == Vector3.INF or state == State.CRASHING:
		_going_home = false
		return
	if state == State.GROUNDED or state == State.LANDING:
		return


	if _lz != Vector3.INF or _rope_pending or state == State.ROPING\
	or (veh.bay != null and veh.bay.aboard() > 0):
		_going_home = false
		return












	if not _going_home:


		if not bare and not hurt and _live_target() != null and _empty_t < EMPTY_LOITER:
			return


		if veh.player and (dest != Vector3.INF\
		or ( not bare and not hurt and _live_target() != null)
				or (_told_target and not dry and _live_target() != null)):
			return
		if _evade_w > 0.0:
			return


		if evade != null and evade.remembers() and evade.keeps_out(pad):
			return
		_going_home = true
		if veh.player:
			_resume_at = Vector3(veh.global_position.x, 0.0, veh.global_position.z)
	target_man = null
	target_hull = null
	target_struct = null
	var d: = Vector2(pad.x - veh.global_position.x, 
		pad.z - veh.global_position.z).length()
	if d <= PAD_NEAR and airborne():
		dest = Vector3.INF
		state = State.LANDING
		_land_at = pad
		return
	dest = pad
	if state == State.HOVER:
		state = State.CRUISE










func _ground_under(at: Vector3) -> float:
	var space: = get_world_3d().direct_space_state
	if space == null:
		return 0.0
	_ground_q.from = Vector3(at.x, 120.0, at.z)
	_ground_q.to = Vector3(at.x, -6.0, at.z)
	_ground_q.exclude = _ground_exclude()
	var hit: = space.intersect_ray(_ground_q)
	return (hit.position as Vector3).y if not hit.is_empty() else 0.0






















func _ground_exclude() -> Array[RID]:
	_exclude_t -= 1
	if _exclude_t > 0 and not _exclude.is_empty():
		return _exclude
	_exclude_t = EXCLUDE_REFRESH
	_exclude.clear()
	_exclude.append(veh.get_rid())
	if game == null or not ("vehicles" in game):
		return _exclude
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and v != veh:
			_exclude.append(v.get_rid())
	return _exclude




func _spin_rotors(delta: float) -> void :
	var want: = 0.0
	if _crashed:





		_rpm = 0.0
		if _disc != null:
			_disc.visible = false
		return
	if state == State.CRASHING:



		want = CRASH_ROTOR_KEEP
	elif veh.dead:
		want = 0.0
	elif state != State.GROUNDED:
		want = 1.0
	elif _rearm_t > 0.0 or _collecting():


		want = 0.32
	var rate: = (1.0 / SPIN_UP) if want > _rpm else (1.0 / SPIN_DOWN)
	_rpm = move_toward(_rpm, want, rate * delta)


	if _rotor != null:
		_rotor.rotate_object_local(Vector3.UP, rotor_rate * rotor_dir * _rpm * delta)
	if _tail != null and state != State.CRASHING:
		_tail.rotate_object_local(Vector3.RIGHT, tail_rate * _rpm * delta)
	_droop_blades()
	if _disc != null:



		var a: = clampf((_rpm - 0.45) / 0.55, 0.0, 1.0)
		if state == State.CRASHING:
			a *= 1.0 - clampf(_crash_t / CRASH_DISC_FADE, 0.0, 1.0)
		_disc.visible = a > 0.02
		var m: = _disc.material_override as StandardMaterial3D
		if m != null:
			m.albedo_color.a = _disc_alpha * a
	if _tail_disc != null:
		var ta: = clampf((_rpm - 0.35) / 0.5, 0.0, 1.0)
		if state == State.CRASHING:
			ta = 0.0
		_tail_disc.visible = ta > 0.02
		var tm: = _tail_disc.material_override as StandardMaterial3D
		if tm != null:
			tm.albedo_color.a = ta






const SOUND_RPM: = 0.12


static var _rotor_quiet: bool = UserArgs.args.has("--nohelisound")



const NEAR_IN: = 22.0
const NEAR_OUT: = 110.0



const BED_FAR_DB: = -18.0
const BED_NEAR_DB: = 0.0



const DOPPLER_MAX: = 0.09
const SOUND_SPEED: = 343.0






static func bed_pitch(rpm: float, doppler: float) -> float:
	return clampf(rpm, 0.3, 1.0) * (1.0 + doppler)





static func thump_period(rpm: float, doppler: float) -> float:
	return TAU / (ROTOR_RATE * maxf(rpm, 0.3)) / (1.0 + doppler)



























func _tick_sound(delta: float) -> void :
	if game == null:
		return
	var audio: Audio = game.get("audio") as Audio



	if _rotor_quiet or (audio != null and audio.get("helis") != null):
		if _bed >= 0 and audio != null:
			audio.bed_stop(_bed)
		_bed = -1
		return
	if _rpm < SOUND_RPM or veh == null:
		if _bed >= 0 and audio != null:
			audio.bed_stop(_bed)
		_bed = -1
		_doppler = 0.0
		return
	var listener: Vector3 = audio.listener_at if audio != null\
	else (game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO)
	var rel: = veh.global_position - listener
	var d: = rel.length()
	var near: = 1.0 - clampf((d - NEAR_IN) / (NEAR_OUT - NEAR_IN), 0.0, 1.0)

	var closing: = 0.0
	if d > 1.0:
		closing = - _vel.dot(rel / d)
	var want: = clampf(closing / SOUND_SPEED, - DOPPLER_MAX, DOPPLER_MAX)
	_doppler = lerpf(_doppler, want, minf(1.0, 4.0 * delta))


	if audio != null and not (game.get("no_rotor_bed") == true):
		if _bed < 0:
			_bed = audio.bed_start("rotor_bed")
		if _bed >= 0:


			var rpm_db: = 20.0 * (log(clampf(_rpm, 0.2, 1.0)) / log(10.0))



			audio.bed_set(_bed, veh.global_position, 
				lerpf(BED_FAR_DB, BED_NEAR_DB, near) + rpm_db, 
				bed_pitch(_rpm, _doppler) * (rotor_rate / ROTOR_RATE))


	if not game.has_method("on_sound"):
		return
	_thump_t -= delta
	if _thump_t > 0.0:
		return
	_thump_t = thump_period(_rpm, _doppler) * (ROTOR_RATE / rotor_rate)
	game.on_sound(null, veh.global_position, Game.Sfx.ROTOR, false, 
		lerpf(-6.0, 1.5, near))




func _exit_tree() -> void :
	if _bed < 0:
		return
	if game != null and is_instance_valid(game):
		var audio: Audio = game.get("audio") as Audio
		if audio != null and is_instance_valid(audio):
			audio.bed_stop(_bed)
	_bed = -1




func _tick_wash() -> void :
	var strength: = 0.0
	if _rpm > 0.2:




		var f: = 1.0 - clampf(_alt / WASH_REACH, 0.0, 1.0)
		strength = f * f * _rpm

	if strength < WASH_MIN or (BlackFog.on and veh.fog_hid()):
		if _wash != null:
			_wash.set_strength(0.0)
		return
	if _wash == null:
		if not game.has_method("rotor_wash"):
			return
		_wash = game.rotor_wash()
		if _wash == null:
			return
	_wash.hold(Vector3(veh.global_position.x, 
		_ground_under(veh.global_position), veh.global_position.z), 
		rotor_r * RotorWash.QUAD_F, strength, Vector2(_vel.x, _vel.z))




func _tick_weapons(delta: float) -> void :
	_rearm_t = maxf(0.0, _rearm_t - delta)
	var short_of: bool = _short_of_stores()
	if state == State.GROUNDED and short_of and _at_pad():

		if not _rearm_paid:
			if _rearm_t <= 0.0:
				_pay_rearm()
		elif _rearm_t <= 0.0:
			_reload()
	_show_rearm()
	_tick_sensors(delta)
	if not airborne():
		if _elev != null:
			_tick_cannon(delta)
		return
	_seen_t += delta
	_break_t = maxf(0.0, _break_t - delta)
	if _dry():
		_empty_t += delta
	else:
		_empty_t = 0.0
	_look_t -= delta
	if _look_t <= 0.0:
		_look_t = LOOK_EVERY














		if _live_target() == null and door_gun == null:
			_pick_target()
	_tick_rearm_run()
	_tick_hellfire(delta)
	_tick_rockets(delta)
	_tick_cannon(delta)


func _at_pad() -> bool:
	if pad == Vector3.INF or veh == null:
		return false
	return Vector2(pad.x - veh.global_position.x, 
		pad.z - veh.global_position.z).length() <= PAD_NEAR * 2.5





func _pay_rearm() -> void :
	var cost: = rearm_cost()
	var net = game.get("supply") if game != null else null
	if cost > 0.0 and net != null and _rearm_costs():

		if not net.spend(veh.team, cost, int(veh.force)):
			rearm_short = true
			_rearm_t = REARM_WAIT
			return
	rearm_short = false
	_rearm_paid = true
	_rearm_t = REARM_TIME


func _reload() -> void :
	_rearm_paid = false
	rearm_short = false
	rockets = rockets_max
	hellfires = hellfires_max
	flares = FLARE_SALVOS
	if door_gun != null:
		door_gun.reload()
	_tube = 0
	_show_stores()
	if game.has_method("on_sound"):
		game.on_sound(null, veh.global_position, Game.Sfx.RESUPPLY)




func rearm_cost() -> float:
	return REARM_PRICE




func rearm_left() -> float:
	if Net.puppet():
		return net_rearm_left
	return _rearm_t if _rearm_paid and state == State.GROUNDED and _at_pad() else 0.0



func _show_rearm() -> void :
	var left: = rearm_left()
	var waiting: = rearm_short and state == State.GROUNDED


	if (left <= 0.0 and not waiting) or _MARKS.marks_on:
		if _rearm_ring != null:
			_rearm_ring.hide_ring()
		return
	if _rearm_ring == null:
		_rearm_ring = RearmRing.new()
		veh.add_child(_rearm_ring)
	var g: = _ground_under(veh.global_position)
	if waiting:
		_rearm_ring.show_state(0.0, 0.0, "RE-ARM WAITING FOR %d SUPPLY" % int(REARM_PRICE), g)
	else:
		_rearm_ring.show_state(1.0 - left / REARM_TIME, left, "", g)


func _rearm_costs() -> bool:
	var cfg = game.get("cfg") if game != null else null
	return cfg != null and cfg.has_supply_economy()


func _live_target() -> Node3D:
	if target_hull != null:
		if is_instance_valid(target_hull) and not target_hull.dead\
		and (_told_target or _seen_t < TARGET_LAPSE * 4.0):
			return target_hull
		target_hull = null
		_told_target = false
	if target_man != null:





		if is_instance_valid(target_man) and not target_man.dead\
		and not target_man.below and (_told_target or _seen_t < TARGET_LAPSE * 4.0):
			return target_man
		target_man = null
		_told_target = false





	if target_struct != null:
		if target_struct.standing():
			return target_struct.host
		target_struct = null
	return null









func _pick_target() -> bool:
	_told_target = false
	var best_hull: Vehicle = null
	var best_d: = search_r * search_r
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team == veh.team or v.dead:
			continue
		if v.is_soft_skin():
			continue

		if _keeps_out_of(v):
			continue



		if not _known(v.global_position, FogOfWar.HULL_SIGHT):
			continue

		if Surrender.holds_fire(game, veh.team, v.global_position, 12.0):
			continue
		var d: float = veh.global_position.distance_squared_to(v.global_position)
		if d < best_d:
			best_d = d
			best_hull = v
	if best_hull != null:
		target_hull = best_hull
		target_man = null
		_seen_t = 0.0
		return true
	var best_man: Soldier = null
	var best_n: = 1
	for s: Soldier in game.soldiers:





		if s.team == veh.team or s.dead or s.surrendered or s.stowed() or s.below\
		or s.concealed:
			continue
		if veh.global_position.distance_to(s.global_position) > search_r:
			continue
		if not _known(s.global_position, 0.0):
			continue
		if _keeps_out_of(s):
			continue


		if Surrender.holds_fire(game, veh.team, s.global_position, 18.0):
			continue
		var n: = 0
		for o: Soldier in game.soldiers:
			if o.team == veh.team or o.dead or o.surrendered or o.stowed() or o.below or o.concealed:
				continue
			if o.global_position.distance_squared_to(s.global_position) < 324.0:
				n += 1
		if n > best_n:
			best_n = n
			best_man = s
	if best_man != null:
		target_man = best_man
		target_hull = null
		_seen_t = 0.0
		return true
	return false






func _known(at: Vector3, pad: float) -> bool:
	if game == null or veh == null:
		return true
	if veh.global_position.distance_to(at) <= FogShroud.HELI_R and airborne():
		return true



	if radar_r > 0.0 and pad > 0.0 and airborne()\
	and veh.global_position.distance_to(at) <= radar_r:
		return true
	if game.get("soldiers") != null:
		for o: Soldier in game.soldiers:

			if o.team != veh.team or o.dead or o.downed or o.surrendered or o.stowed() or o.below:
				continue
			var r: float = float(o.cls.sight_range) + pad
			if o.global_position.distance_squared_to(at) <= r * r:
				return true
	if game.get("vehicles") != null:
		for v: Vehicle in game.vehicles:
			if not is_instance_valid(v) or v == veh or v.team != veh.team or v.dead:
				continue
			var r2: float = FogOfWar.HULL_SIGHT + pad
			if v.global_position.distance_squared_to(at) <= r2 * r2:
				return true
	return false




func _tick_rockets(delta: float) -> void :


	if state == State.ROPING or state == State.LANDING:
		return
	if _ripple_left > 0:
		_ripple_t -= delta
		if _ripple_t <= 0.0:
			_ripple_t = ripple
			_fire_rocket()
		return
	if rockets <= 0 or _break_t > 0.0:
		return
	var t: = _live_target()
	if t == null:
		return


	if hellfires > 0 and t is Vehicle and not (t as Vehicle).is_soft_skin():
		return
	var at: Vector3 = t.global_position
	var d: = Vector2(at.x - veh.global_position.x, 
		at.z - veh.global_position.z).length()
	if d < ROCKET_MIN or d > rocket_max:
		return



	var to: = at - veh.global_position
	to.y = 0.0
	var nose: = Vector3( - sin(_yaw), 0.0, - cos(_yaw))
	if to.length_squared() < 1.0 or nose.angle_to(to.normalized()) > ROCKET_ARC:
		return
	_begin_burst(at, d)








func _begin_burst(at: Vector3, d: float) -> void :
	_ripple_left = mini(rockets, pass_rockets)
	_ripple_t = 0.0
	bursts += 1
	var e: = d * ROCKET_BIAS * (float(Veterancy.ROCKET_BIAS_MUL[clampi(
		(aircrew[0] as ServiceRecord).grade, 0, Veterancy.GRADES - 1)])
		if not aircrew.is_empty() and aircrew[0] != null else 1.0)
	var a: = randf() * TAU
	_bias = Vector3(cos(a), 0.0, sin(a)) * randf() * e
















func _fire_rocket() -> void :
	var t: = _live_target()
	if t == null or rockets <= 0:
		_ripple_left = 0
		return
	if _ripple_left <= 0:
		return
	var side: = _tube % _pods.size()
	var pod: Node3D = _pods[side]




	var from: Vector3
	var tubes: Array = _tubes[side] if side < _tubes.size() else []
	if not tubes.is_empty():
		from = (tubes[(_tube / _pods.size()) % tubes.size()] as Node3D).global_position
	else:
		var row: = (_tube / 2) % 4
		var col: = (_tube / 8) % 2
		from = pod.global_position\
		+ veh.global_transform.basis * Vector3(
			(float(col) - 0.5) * 0.3, (float(row) - 1.5) * 0.22, 0.0)

	var at: Vector3 = t.global_position + _bias
	var d: = from.distance_to(at)
	var e: = d * ROCKET_SPREAD
	var a: = randf() * TAU
	at += Vector3(cos(a), 0.0, sin(a)) * randf() * e
	at.y += randf_range( - e, e) * 0.5

	var r: = HeliRocket.new()
	game.add_child(r)
	r.launch(game, veh, veh.team, from, (at - from).normalized(), d)
	rockets -= 1
	fired += 1
	_ripple_left -= 1
	_tube += 1
	_show_stores()


	if _ripple_left <= 0:
		_break_t = BREAK_TIME
		passes += 1
	if "rockets_fired" in game:
		game.rockets_fired += 1

	var bore: = (at - from).normalized()
	game.gun_flash(from, bore, 1.5)
	game.flash_light(from, Color(1.0, 0.72, 0.34), 5.0)
	game.on_sound(null, veh.global_position, Game.Sfx.ROCKET, true, -3.0)
	if game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(from, bore, 9, 1.25, 13.0, 
			Color(0.42, 0.4, 0.37, 0.0))




func _tick_cannon(delta: float) -> void :
	if _elev != null:
		_tick_chin_gun(delta)
		return
	var t: = _live_target()
	var want_yaw: = 0.0
	var want_pitch: = 0.0
	var can_fire: = false
	if t != null and is_instance_valid(t):
		var at: Vector3 = t.global_position
		if _muzzle != null:
			var local: Vector3 = veh.global_transform.affine_inverse() * at


			want_yaw = clampf(atan2(local.x, - local.z), - CANNON_ARC, CANNON_ARC)
			var flat: = Vector2(local.x, local.z).length()
			want_pitch = clampf(atan2( - local.y + 1.0, flat), -0.2, CANNON_DEPRESS)
			var d: float = veh.global_position.distance_to(at)
			can_fire = d <= CANNON_RANGE\
			and absf(atan2(local.x, - local.z)) <= CANNON_ARC
	_cannon_yaw = move_toward(_cannon_yaw, want_yaw, CANNON_TRAVERSE * delta)
	_cannon_pitch = move_toward(_cannon_pitch, want_pitch, CANNON_TRAVERSE * delta)
	if _cannon != null:
		_cannon.rotation = Vector3(_cannon_pitch, _cannon_yaw, 0.0)
	if not can_fire or _muzzle == null:
		return
	_cannon_t -= delta
	if _cannon_t > 0.0:
		return
	if _cannon_left <= 0:
		_cannon_left = CANNON_BURST
		_cannon_t = CANNON_GAP
		return
	_cannon_left -= 1
	_cannon_t = CANNON_RATE
	_fire_cannon(t)









func _tick_chin_gun(delta: float) -> void :
	var t: = _live_target()
	var want_yaw: = 0.0
	var want_pitch: = CHIN_STOW if not airborne() else 0.0
	var can_fire: = false
	if t != null and is_instance_valid(t) and airborne():
		var aim: Vector3 = t.global_position + Vector3.UP * 0.8
		var to_hull: = veh.global_transform.affine_inverse()
		var rel: Vector3 = to_hull * aim - to_hull * _elev.global_position
		var yaw: = atan2( - rel.x, - rel.z)
		var pitch: = atan2(rel.y, Vector2(rel.x, rel.z).length())
		want_yaw = clampf(yaw, - cannon_arc, cannon_arc)
		want_pitch = clampf(pitch, - cannon_depress, cannon_elevate)
		can_fire = veh.global_position.distance_to(t.global_position) <= cannon_range\
		and absf(yaw) <= cannon_arc and pitch >= - cannon_depress - 0.05\
		and pitch <= cannon_elevate + 0.05
	_cannon_yaw = move_toward(_cannon_yaw, want_yaw, cannon_traverse * delta)
	_cannon_pitch = move_toward(_cannon_pitch, want_pitch, cannon_traverse * 0.7 * delta)
	_apply_chin_gun()


	veh._turret_yaw = _cannon_yaw
	veh._mg_yaw = _cannon_pitch
	if not can_fire or _muzzle == null:
		return
	if absf(_cannon_yaw - want_yaw) > CHIN_LAID or absf(_cannon_pitch - want_pitch) > CHIN_LAID:
		return
	_cannon_t -= delta
	if _cannon_t > 0.0:
		return
	if _cannon_left <= 0:
		_cannon_left = cannon_burst
		_cannon_t = cannon_gap
		return
	_cannon_left -= 1
	_cannon_t = cannon_rate
	_fire_cannon(t)


func _apply_chin_gun() -> void :
	if _cannon != null:
		_cannon.rotation = Vector3(0.0, _cannon_yaw, 0.0)
	if _elev != null:
		_elev.rotation = Vector3(_cannon_pitch, 0.0, 0.0)







func _tick_sensors(delta: float) -> void :
	if _sensor == null and _pnvs == null:
		return
	var want: = 0.0
	var t: Node3D = null
	if _hf_live != null and is_instance_valid(_hf_live) and _hf_live.live:
		t = _hf_live.guide_to
	if t == null or not is_instance_valid(t):
		t = _live_target() if veh != null and not veh.net_puppet else null
	if t != null and is_instance_valid(t) and airborne():
		var local: Vector3 = veh.global_transform.affine_inverse() * t.global_position
		want = clampf(atan2( - local.x, - local.z), - TADS_ARC, TADS_ARC)
	elif _elev != null:
		want = _cannon_yaw
	_sensor_yaw = move_toward(_sensor_yaw, want, TADS_RATE * delta)
	if _sensor != null:
		_sensor.rotation = Vector3(0.0, _sensor_yaw, 0.0)
	if _pnvs != null:
		var head: = clampf(_yaw_v * 0.7 + _sensor_yaw * 0.35, -1.2, 1.2)
		_pnvs_yaw = move_toward(_pnvs_yaw, head, TADS_RATE * 0.8 * delta)
		_pnvs.rotation = Vector3(0.0, _pnvs_yaw, 0.0)







func _standoff_for(t: Node3D) -> float:


	if door_gun != null:
		return DOOR_STANDOFF


	if range_attack:
		var near: = HF_STANDOFF if hellfires > 0 and t is Vehicle and not (t as Vehicle).is_soft_skin() else STANDOFF
		return maxf(near, ROCKET_MAX * RANGE_K)
	if hellfires > 0 and t is Vehicle and not (t as Vehicle).is_soft_skin():
		return HF_STANDOFF
	return STANDOFF










func _tick_hellfire(delta: float) -> void :
	_hf_t = maxf(0.0, _hf_t - delta)
	if hellfires <= 0:
		return
	if state == State.ROPING or state == State.LANDING or _evade_w > 0.3:
		_hf_lay = 0.0
		return
	if _hf_live != null:
		if is_instance_valid(_hf_live) and _hf_live.live:
			return
		_hf_live = null
	var t: = _live_target()
	if not (t is Vehicle):
		_hf_lay = 0.0
		return
	var v: = t as Vehicle
	if v.dead or (v.is_soft_skin() and rockets > 0):
		_hf_lay = 0.0
		return
	var to: = v.global_position - veh.global_position
	var flat: = Vector3(to.x, 0.0, to.z)
	var d: = flat.length()
	var nose: = Vector3( - sin(_yaw), 0.0, - cos(_yaw))
	if d < HF_MIN or d > HF_MAX or nose.angle_to(flat.normalized()) > HF_ARC:
		_hf_lay = 0.0
		return
	_hf_lay += delta
	if _hf_lay < HF_LAY or _hf_t > 0.0:
		return
	if not _sight_clear(v):

		_hf_lay = HF_LAY * 0.5
		return
	_fire_hellfire(v, d)



func _sight_clear(v: Vehicle) -> bool:
	var space: = get_world_3d().direct_space_state
	var from: Vector3 = _sensor.global_position if _sensor != null\
	else veh.global_transform * Vector3(0.0, 1.2, -6.0)
	var to: = v.global_position + Vector3.UP * Vehicle.HULL[v.kind].y * 0.6
	var q: = PhysicsRayQueryParameters3D.create(from, to, Soldier.LAYER_WORLD, 
		[veh.get_rid()])
	var hit: = space.intersect_ray(q)
	return hit.is_empty() or hit.get("collider") == v



func next_rail() -> MeshInstance3D:
	var k: = hellfires_max - hellfires
	return _rails[k] if k >= 0 and k < _rails.size() else null




func _fire_hellfire(v: Vehicle, d: float) -> void :
	var k: = hellfires_max - hellfires
	var rail: MeshInstance3D = _rails[k] if k >= 0 and k < _rails.size() else null
	var fwd: = - veh.global_transform.basis.z
	var from: Vector3 = (rail.global_position if rail != null\
	else veh.global_transform * Vector3(0.0, 0.8, -3.0)) + fwd * 0.9

	var dir: = (fwd + Vector3.UP * 0.06).normalized()
	var m = hellfire_script().new()
	m.guide_to = v
	if rail != null and rail.mesh != null:
		m.round_mesh = rail.mesh
		var mats: = []
		for i in rail.mesh.get_surface_count():
			mats.append(rail.get_active_material(i))
		m.round_materials = mats
	game.add_child(m)
	m.launch(game, veh, veh.team, from, dir, d)
	hellfires -= 1
	hellfires_fired += 1
	_hf_live = m
	_hf_t = HF_GAP
	_hf_lay = 0.0
	_show_stores()
	if "rockets_fired" in game:
		game.rockets_fired += 1
	game.gun_flash(from, dir, 1.6)
	game.flash_light(from, Color(1.0, 0.74, 0.38), 6.0)
	if game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(from, - dir, 7, 1.2, 7.0, Color(0.7, 0.69, 0.67, 0.0))
	game.on_sound(null, veh.global_position, Game.Sfx.ROCKET, true, -1.0)


func _fire_cannon(t: Node3D) -> void :
	var from: Vector3 = _muzzle.global_position
	var to: Vector3 = t.global_position + Vector3.UP * 0.8
	var dir: = (to - from).normalized()

	var a: = randf() * TAU
	var r: = sqrt(randf()) * cannon_spread
	var side: = dir.cross(Vector3.UP)
	if side.length_squared() < 0.001:
		side = Vector3.RIGHT
	side = side.normalized()
	var up: = side.cross(dir).normalized()
	dir = (dir + (side * cos(a) + up * sin(a)) * tan(r)).normalized()

	var sh: = CannonShell.new()
	sh.armour = cannon_armour

	sh.at_air = AirTarget.alive(t)
	game.add_child(sh)
	sh.launch(game, veh, veh.team, from, dir)
	game.gun_flash(from, dir, 0.85)



	if game.has_method("spawn_gun_smoke"):
		game.spawn_gun_smoke(from, dir, 7 + (_cannon_left % 2), 1.1, 8.5)
	game.on_sound(null, from, Game.Sfx.CANNON, true, -1.0)






















func velocity() -> Vector3:
	return _vel



func evading() -> float:
	return _evade_w




func missile_warning(m: SamMissile) -> void :
	if m == null or state == State.CRASHING or not airborne():
		return
	warnings += 1
	_threats.append(m)
	if _react_t < 0.0:
		_react_t = randf_range(REACT.x, REACT.y)
	if evade != null:
		evade.missile_warning(m)




func gun_warning(by: Vehicle) -> void :
	if evade != null:
		evade.gun_warning(by)




func against() -> float:
	if evade != null and AIR_EVADE.on:
		return evade.against()
	return _evade_w




func _keeps_out_of(t: Node3D) -> bool:
	if evade == null or t == null or not evade.remembers():
		return false
	var at: = t.global_position
	var back: = veh.global_position - at
	back.y = 0.0
	if back.length_squared() > 1.0:
		at += back.normalized() * minf(_standoff_for(t), back.length())
	return evade.keeps_out(at)



func _tick_threats(delta: float) -> void :
	var i: = _threats.size() - 1
	while i >= 0:
		var m: = _threats[i]
		if not is_instance_valid(m) or not m.flying:
			_threats.remove_at(i)
		i -= 1
	if _react_t >= 0.0:
		_react_t -= delta
	var nearest: SamMissile = null
	var ttg: = INF
	if _react_t < 0.0 and airborne() and state != State.CRASHING:
		for m in _threats:
			var t: = m.time_to(veh.global_position + Vector3.UP * 2.0, _vel)
			if t < ttg:
				ttg = t
				nearest = m



	var flown: = false
	if evade != null and AIR_EVADE.on:
		flown = evade.tick(delta, nearest, ttg)
	if nearest != null:


		if break_on and not flown:
			var los: = veh.global_position - nearest.global_position
			los.y = 0.0
			if los.length_squared() > 1.0:
				var beam: = los.normalized().cross(Vector3.UP)
				var flat: = Vector3(_vel.x, 0.0, _vel.z)
				if _evade_t <= 0.0:
					breaks += 1
					if flat.length_squared() > 4.0:
						_evade_dir = beam if beam.dot(flat) >= 0.0 else - beam
					else:
						_evade_dir = beam if randf() < 0.5 else - beam
				else:

					_evade_dir = beam if beam.dot(_evade_dir) >= 0.0 else - beam

				_evade_dir = (_evade_dir + los.normalized() * 0.35).normalized()
			_evade_t = EVADE_T

		if flares_on and flares > 0 and not _flared.has(nearest.get_instance_id())\
		and ttg <= FLARE_TTG:
			_flared[nearest.get_instance_id()] = true
			fire_flares()
	_evade_t = maxf(0.0, _evade_t - delta)
	var want: = 1.0 if _evade_t > 0.0 and state != State.LANDING\
	and state != State.ROPING and state != State.GROUNDED else 0.0
	_evade_w = move_toward(_evade_w, want, EVADE_EASE * delta)
	if _threats.is_empty() and _evade_t <= 0.0:
		_react_t = -1.0




func fire_flares() -> HeliFlares:
	if flares <= 0 or game == null:
		return null
	flares -= 1
	flares_fired += 1
	var s: = randi() & 2147483647
	NetVehicles.flares_fired(game, veh, s)
	return HeliFlares.fire(game, veh, s)


func on_hit(through: float, from: = Vector3.INF) -> void :
	if veh == null or state == State.CRASHING or not airborne():
		return
	var k: = 1.0 if through >= HIT_MAJOR else JOLT
	if through >= HIT_MAJOR:
		_damaged = true


	var sgn: = 1.0 if randf() < 0.5 else -1.0
	if from != Vector3.INF:
		var d: = from - veh.global_position
		d.y = 0.0
		if d.length_squared() > 1.0:
			var side: = Vector3(cos(_yaw), 0.0, - sin(_yaw))
			sgn = -1.0 if side.dot(d.normalized()) > 0.0 else 1.0
	var len: = UPSET_T * k
	if len >= _upset_t:
		_upset_t = len
		_upset_len = len
	_upset_yaw = UPSET_YAW * k * sgn * randf_range(0.8, 1.2)
	_upset_roll = UPSET_ROLL * k * - sgn
	_upset_sink = UPSET_SINK * k
	_upset_side = UPSET_SHOVE * k * sgn
	if game != null and game.has_method("flash_light"):
		game.flash_light(veh.global_transform * engine_at, 
			Color(1.0, 0.6, 0.25), 6.0 * k)





func on_fire(amount: float, from: = Vector3.INF) -> void :
	if veh == null or state == State.CRASHING or amount <= 0.0:
		return
	fire_hits += 1
	if not airborne():
		return


	if not _damaged and veh.max_hp() - veh.hp >= HIT_MAJOR:
		on_hit(HIT_MAJOR, from)
		_fire_heat = 0.0
		return
	_fire_heat += 1.0
	if _fire_heat < FLINCH_AT or _flinch_cd > 0.0 or _alt < FLINCH_MIN_ALT:
		return
	if state == State.LANDING or state == State.ROPING:
		return
	_flinch(from)



func _flinch(from: Vector3) -> void :
	flinches += 1
	_fire_heat = 0.0
	_flinch_cd = randf_range(FLINCH_CD.x, FLINCH_CD.y)



	var sgn: = 1.0 if randf() < 0.5 else -1.0
	if from != Vector3.INF:
		var d: = from - veh.global_position
		d.y = 0.0
		if d.length_squared() > 1.0:
			var side: = Vector3(cos(_yaw), 0.0, - sin(_yaw))
			sgn = -1.0 if side.dot(d.normalized()) > 0.0 else 1.0
	if _flinch_side == sgn and randf() < 0.55:
		sgn = - sgn
	_flinch_side = sgn


	if _upset_t >= FLINCH_T:
		return
	_upset_t = FLINCH_T
	_upset_len = FLINCH_T
	_upset_side = FLINCH_SHOVE * sgn * randf_range(0.8, 1.2)




	_upset_roll = FLINCH_ROLL * sgn * randf_range(0.8, 1.25)
	_upset_yaw = FLINCH_YAW * sgn * randf_range(0.4, 1.0)
	_upset_sink = randf_range(FLINCH_SINK.x, FLINCH_SINK.y)





func _tick_damage_fx(delta: float) -> void :
	if not _damaged or _crashed or game == null:
		return
	if state == State.CRASHING:
		return
	_dmg_smoke_t -= delta
	_dmg_fire_t -= delta
	var at: Vector3 = veh.global_transform * engine_at
	if _dmg_smoke_t <= 0.0 and game.has_method("spawn_trail_puff"):
		_dmg_smoke_t = DAMAGE_SMOKE






		game.spawn_trail_puff(at, 2.4, Color(0.22, 0.21, 0.2, 0.0), 1.6)
	if _dmg_fire_t <= 0.0:
		_dmg_fire_t = DAMAGE_FIRE * randf_range(0.6, 1.3)
		if game.has_method("spawn_trail_puff"):
			game.spawn_trail_puff(at + Vector3.UP * 0.15, 0.85, 
				Color(1.0, 0.48, 0.14, 0.0), 0.28)
		if game.has_method("flash_light"):
			game.flash_light(at, Color(1.0, 0.55, 0.2), randf_range(1.8, 3.4))













func _break_rotors(travel: Vector3) -> void :
	if _rotor == null or game == null:
		return
	var pieces: Array[Node3D] = []
	for c in _rotor.get_children():
		if c is MeshInstance3D and (c as Node3D).name.begins_with("Blade"):
			pieces.append(c as Node3D)


	if _tail != null:
		for c in _tail.get_children():

			if c is MeshInstance3D and not String(c.name).contains("Blur"):
				pieces.append(c as Node3D)
	if _tail_disc != null:
		_tail_disc.visible = false
	for piece in pieces:
		var out: = piece.global_position - _rotor.global_position
		out.y = 0.0
		if out.length_squared() < 0.04:


			var a: = randf() * TAU
			out = Vector3(cos(a), 0.0, sin(a))
		out = out.normalized()
		piece.reparent(game, true)
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var vel: = out * BLADE_THROW * randf_range(0.65, 1.25)\
		+ Vector3.UP * BLADE_LIFT * randf_range(0.5, 1.2)\
		+ travel * BLADE_CARRY


		var axis: = Vector3( - out.z, randf_range(-0.35, 0.35), out.x).normalized()
		_debris.append([piece, vel, axis * BLADE_SPIN * randf_range(0.6, 1.5), 
			_ground_under(piece.global_position) + 0.12])
	_debris_t = DEBRIS_LIFE


	_rpm = 0.0



func _tick_debris(delta: float) -> void :
	if _debris.is_empty():
		return
	_debris_t -= delta
	if _debris_t <= 0.0:


		_debris.clear()
		return
	for d: Array in _debris:
		var piece: Node3D = d[0]
		if not is_instance_valid(piece):
			continue
		var vel: Vector3 = d[1]
		var rest: float = d[3]
		if piece.global_position.y > rest:
			vel.y -= DEBRIS_G * delta
			piece.rotate(d[2].normalized(), (d[2] as Vector3).length() * delta)
		else:


			piece.global_position.y = rest
			vel.y = 0.0
			vel = vel.move_toward(Vector3.ZERO, DEBRIS_DRAG * delta * vel.length())
			var b: = piece.global_transform.basis







			var sc: = b.get_scale()
			var bo: = b.orthonormalized()
			piece.global_transform.basis = bo.slerp(
				Basis.from_euler(Vector3(0.0, bo.get_euler().y, 0.0)), 
				clampf(delta * 3.0, 0.0, 1.0)) * Basis.from_scale(sc)
		piece.global_position += vel * delta
		d[1] = vel











func begin_crash(from: = Vector3.INF) -> void :
	if state == State.CRASHING or _crashed:
		return
	if door_gun != null:
		door_gun.on_crash()
	if not airborne():


		Veterancy.aircrew_out(game, self, CrashKind.GLIDE, true)
		if door_gun != null:
			door_gun.on_wreck()
		return
	state = State.CRASHING
	_crash_t = 0.0
	_crash_phase = randf() * TAU
	_crash_side = 1.0 if randf() < 0.5 else -1.0
	_draw_crash(from)
	_lz = Vector3.INF
	_pickup = false
	_rope_pending = false
	_upset_t = 0.0



	_spin = SPIN_START
	if from != Vector3.INF:
		var d: = veh.global_position - from
		d.y = 0.0
		if d.length_squared() > 1.0:
			var nose: = Vector3( - sin(_yaw), 0.0, - cos(_yaw))
			_spin *= 1.0 + clampf(nose.dot(d.normalized()), -0.5, 0.5)
	_spin = minf(_spin, _spin_top)
	dest = Vector3.INF
	target_man = null
	target_hull = null
	target_struct = null



func _draw_crash(from: Vector3) -> void :
	var r: = randf()
	crash_kind = CrashKind.SPIN


	var w: Array = Veterancy.crash_weights(self) if Veterancy.aircrew_on else CRASH_KIND_W
	if r > float(w[0]):
		crash_kind = CrashKind.SPIRAL if r <= float(w[0]) + float(w[1])\
		else CrashKind.GLIDE


	_spin_dir = 1.0 if randf() < 0.5 else -1.0
	if from != Vector3.INF:
		var d: = from - veh.global_position
		d.y = 0.0
		if d.length_squared() > 1.0:
			var side: = Vector3(cos(_yaw), 0.0, - sin(_yaw))
			_spin_dir = 1.0 if side.dot(d) > 0.0 else -1.0
			if randf() < 0.33:
				_spin_dir = - _spin_dir
	match crash_kind:
		CrashKind.SPIN:
			_spin_top = deg_to_rad(randf_range(300.0, 440.0))
			_spin_acc = deg_to_rad(randf_range(55.0, 95.0))
			_crash_turn = deg_to_rad(randf_range(-12.0, 12.0))
			_crash_fade = randf_range(9.0, 11.0)
			_crash_sink_max = randf_range(7.8, 9.2)
			_crash_drag = randf_range(0.25, 0.35)
		CrashKind.SPIRAL:
			_spin_top = deg_to_rad(randf_range(170.0, 280.0))
			_spin_acc = deg_to_rad(randf_range(40.0, 65.0))
			_crash_turn = _spin_dir * deg_to_rad(randf_range(30.0, 60.0))
			_crash_fade = randf_range(9.0, 11.0)
			_crash_sink_max = randf_range(7.0, 8.5)
			_crash_drag = randf_range(0.16, 0.24)
		CrashKind.GLIDE:
			_spin_top = deg_to_rad(randf_range(45.0, 120.0))
			_spin_acc = deg_to_rad(randf_range(18.0, 35.0))
			_crash_turn = deg_to_rad(randf_range(-18.0, 18.0))
			_crash_fade = randf_range(10.0, 12.0)
			_crash_sink_max = randf_range(5.8, 7.2)
			_crash_drag = randf_range(0.08, 0.14)

	if crash_kind == CrashKind.SPIRAL:
		_crash_side = _spin_dir
	_crash_amp = randf_range(0.7, 1.3)
	_crash_wob = randf_range(0.6, 1.6)

	_crash_catch_k = randf_range(0.35, 0.7) if randf() < 0.7 else 0.0
	_crash_catch_at = randf_range(1.8, 4.5)
	_crash_catch_len = randf_range(1.2, 2.2)


func _tick_crash(delta: float) -> void :
	if _crashed:
		_tick_debris(delta)
		return
	_crash_t += delta


	var caught: = 0.0
	if _crash_catch_k > 0.0:
		var u: = (_crash_t - _crash_catch_at) / _crash_catch_len
		if u > 0.0 and u < 1.0:
			caught = sin(u * PI) * _crash_catch_k


	var spin_want: = _spin_top * (0.82 + 0.18 * sin(_crash_t * _crash_wob
		+ _crash_phase)) * (1.0 - caught)
	_spin = move_toward(_spin, spin_want, _spin_acc * delta)
	_yaw = wrapf(_yaw + _spin_dir * _spin * delta, - PI, PI)





	var flat: = Vector2(_vel.x, _vel.z)

	flat = flat.rotated(_crash_turn * delta)
	if crash_kind == CrashKind.GLIDE:


		var nose2: = Vector2( - sin(_yaw), - cos(_yaw))
		if flat.dot(nose2) < 9.0:
			flat += nose2 * 2.2 * delta
	flat = flat.move_toward(Vector2.ZERO, _crash_drag * flat.length() * delta)
	_vel.x = flat.x
	_vel.z = flat.y
	var f: = clampf(_crash_t / _crash_fade, 0.0, 1.0)
	var sink: = lerpf(CRASH_SINK0, _crash_sink_max, f * f) * (1.0 - 0.45 * caught)
	_vel.y = move_toward(_vel.y, - sink, CRASH_G * delta)
	veh.global_position += _vel * delta




	var auth: = clampf(1.0 - f + caught * 0.5, 0.0, 1.0)


	var calm: = 0.5 if crash_kind == CrashKind.GLIDE else 1.0
	var buck: = sin(_yaw + _crash_phase) * CRASH_BUCK * (1.0 - 0.55 * auth)\
	* _crash_amp * calm
	var rock: = sin(_yaw + _crash_phase + 1.9) * CRASH_ROCK * (1.0 - 0.5 * auth)\
	* _crash_amp * calm
	var flare: = CRASH_FLARE * (1.6 if crash_kind == CrashKind.GLIDE else 1.0)
	var want_pitch: = flare * auth + buck
	var alt_now: = veh.global_position.y - _ground_under(veh.global_position)
	if alt_now < 7.0:


		want_pitch += CRASH_LAST_FLARE * auth * clampf(1.0 - alt_now / 7.0, 0.0, 1.0)
	var roll_k: = 1.2 if crash_kind == CrashKind.SPIRAL\
	else (0.5 if crash_kind == CrashKind.GLIDE else 1.0)
	var want_roll: = CRASH_ROLL * roll_k * f * f * _crash_side + rock
	_pitch_v += (CRASH_WN * CRASH_WN * (want_pitch - _pitch)
		- 2.0 * 0.8 * CRASH_WN * _pitch_v) * delta
	_roll_v += (CRASH_WN * CRASH_WN * (want_roll - _roll)
		- 2.0 * 0.8 * CRASH_WN * _roll_v) * delta
	_pitch = clampf(_pitch + _pitch_v * delta, - MAX_PITCH, MAX_PITCH * 1.4)
	_roll = clampf(_roll + _roll_v * delta, - MAX_BANK * 1.3, MAX_BANK * 1.3)
	_apply_attitude()

	_smoke_t -= delta
	if _smoke_t <= 0.0 and game.has_method("spawn_trail_puff"):
		_smoke_t = CRASH_SMOKE
		game.spawn_trail_puff(veh.global_position
			+ veh.global_transform.basis * Vector3(0.0, 1.2, 3.4), 2.4)

	var deck: = _ground_under(veh.global_position)
	if veh.global_position.y - deck <= 0.6:
		_impact(deck)

















func down() -> bool:
	return _crashed










func rotor_audible() -> bool:
	return _rpm >= SOUND_RPM










static var wreck_settle_on: bool = not UserArgs.args.has("--oldwreckedge")
const SETTLE_DROP: = 1.5

static var wrecks_settled: = 0




func _settle_wreck(deck: float) -> float:
	var box: Vector3 = Vehicle.HULL[veh.kind] if veh.kind < Vehicle.HULL.size() else Vector3(4.0, 3.0, 14.0)
	var fwd: = - veh.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3.FORWARD
	var side: = Vector3(fwd.z, 0.0, - fwd.x)
	var arms: Array[Vector3] = [fwd * box.z * 0.45, - fwd * box.z * 0.45, side * box.x * 0.4, - side * box.x * 0.4]
	var here: = veh.global_position
	var off: = 0.0
	for arm: Vector3 in arms:
		off = maxf(off, absf(_ground_under(here + arm) - deck))
	if off <= SETTLE_DROP:
		return deck




	var reach: = maxf(box.z, box.x)
	var probe: Array[Vector3] = arms.duplicate()
	probe.append(Vector3.ZERO)
	var ways: Array[Vector3] = []
	for k in 8:
		ways.append(fwd.rotated(Vector3.UP, TAU * float(k) / 8.0))
	var step: = 1.0
	while step <= reach:
		for way: Vector3 in ways:
			var at: = here + way * step
			var level: = _ground_under(at)
			var ok: = true
			for arm: Vector3 in probe:
				if absf(_ground_under(at + arm) - level) > SETTLE_DROP * 0.5:
					ok = false
					break
			if ok:
				veh.global_position = Vector3(at.x, veh.global_position.y, at.z)
				if not TickCrew.phase or TickCrew.tally(&"Helicopter.wrecks_settled"):
					wrecks_settled += 1
				return level
		step += 1.0
	return deck


func _impact(deck: float) -> void :
	_crashed = true





	var travel: = Vector3(_vel.x, 0.0, _vel.z)
	_vel = Vector3.ZERO

	if wreck_settle_on:
		deck = _settle_wreck(deck)
	veh.global_position.y = deck


	veh.global_transform.basis = Basis.from_euler(
		Vector3(randf_range(-0.22, 0.22), _yaw, 
			CRASH_ROLL * _crash_side * randf_range(0.7, 1.3)), 
		EULER_ORDER_YXZ)
	if _disc != null:
		_disc.visible = false

	if door_gun != null:
		door_gun.on_wreck()



	if veh.bay != null:
		veh.bay.crash_out(veh.global_position)


	_break_rotors(travel)
	if Net.tells() and game.get("net_game") != null:
		game.net_game.vehicles_part.on_hind_down(veh, travel)
	if game.has_method("on_explosion"):
		game.on_explosion(veh.global_position + Vector3.UP * 0.6, veh.team, 
			Vector3.UP, CRASH_BLAST, ExplosionFX.Kind.BOMB)



	if game.has_method("apply_blast"):
		game.apply_blast(veh.global_position + Vector3.UP * 0.6, veh.team, null, 
			Vehicle.SHELL_LETHAL * 1.5, Vehicle.SHELL_BLAST * 1.7, 
			Vehicle.SHELL_DAMAGE * 1.6, Vehicle.SHELL_ARMOUR * 1.2, veh, 
			Soldier.FLING_SHELL)



	if game.has_method("crush_terrain"):
		game.crush_terrain(veh.global_position, 5.5, 2.0, 
			travel.normalized() * 3.0 if travel.length_squared() > 1.0\
			else Vector3.ZERO)



	veh.start_cookoff(Vector3(0.0, 1.4, 0.0))
	rockets = 0
	hellfires = 0


	Veterancy.aircrew_out(game, self, crash_kind, false)
