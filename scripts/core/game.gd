class_name Game
extends Node3D





















const USE_NEW_SOLDIER: = true
const SOLDIER_MODEL_PATH: = "res://Assets/New soldier/Swat.fbx"\
if USE_NEW_SOLDIER else "res://Assets/models/realistic_soldier.glb"






static var TEAM_NAME: = ["BLUE", "RED", "GREEN", "AMBER"]











static var TEAM_RIBBON: = [Color(0.16, 0.52, 1.0), Color(0.85, 0.1, 0.1), 
	Color(0.28, 0.86, 0.44), Color(1.0, 0.8, 0.12)]
















static var TEAM_CAMO: = [

	{"base": Color(0.4, 0.3, 0.19), "blotch": Color(0.24, 0.29, 0.16), 
		"dark": Color(0.17, 0.13, 0.09), "light": Color(0.56, 0.47, 0.31)}, 


	{"base": Color(0.27, 0.32, 0.18), "blotch": Color(0.36, 0.28, 0.17), 
		"dark": Color(0.13, 0.17, 0.1), "light": Color(0.47, 0.49, 0.3)}, 

	{"base": Color(0.22, 0.28, 0.17), "blotch": Color(0.31, 0.31, 0.19), 
		"dark": Color(0.11, 0.15, 0.1), "light": Color(0.42, 0.45, 0.28)}, 

	{"base": Color(0.45, 0.36, 0.22), "blotch": Color(0.29, 0.28, 0.17), 
		"dark": Color(0.2, 0.16, 0.1), "light": Color(0.59, 0.51, 0.34)}, 
]






















static var TEAM_CAMO_SNOW: = [

	{"base": Color(0.955, 0.945, 0.93), "blotch": Color(0.24, 0.29, 0.16), 
		"dark": Color(0.17, 0.13, 0.09), "light": Color(0.56, 0.47, 0.31)}, 

	{"base": Color(0.938, 0.955, 0.934), "blotch": Color(0.36, 0.28, 0.17), 
		"dark": Color(0.13, 0.17, 0.1), "light": Color(0.47, 0.49, 0.3)}, 

	{"base": Color(0.932, 0.95, 0.958), "blotch": Color(0.31, 0.31, 0.19), 
		"dark": Color(0.11, 0.15, 0.1), "light": Color(0.42, 0.45, 0.28)}, 

	{"base": Color(0.958, 0.94, 0.918), "blotch": Color(0.29, 0.28, 0.17), 
		"dark": Color(0.2, 0.16, 0.1), "light": Color(0.59, 0.51, 0.34)}, 
]











static var winter: = false


static var grass: = false

static var TEAM_BODY: = [Color(0.36, 0.43, 0.55), Color(0.55, 0.39, 0.33), 
	Color(0.34, 0.52, 0.4), Color(0.58, 0.52, 0.34)]
static var TEAM_ACCENT: = [Color(0.24, 0.62, 1.0), Color(1.0, 0.44, 0.15), 
	Color(0.28, 0.86, 0.44), Color(1.0, 0.8, 0.2)]








static var FORCE_ACCENT: = [PlayerColour.of(0, 1), PlayerColour.of(1, 1)]

static var force_colours_on: bool = not UserArgs.args.has("--noforcecolours")




static func force_accent(team: int, force: int) -> Color:
	var t: = clampi(team, 0, TEAM_ACCENT.size() - 1)

	if Hunt.on and force_colours_on:
		return PlayerColour.of(team, force)



	var dealt: bool = not PlayerColour.seats_deal.is_empty()
	if force_colours_on and (t <= 1 or dealt) and PlayerColour.pick_of(t, maxi(force, 0)) >= 0:
		return PlayerColour.of(t, maxi(force, 0))


	if (t > 1 and not dealt) or not force_colours_on or CampaignUnit.forces_of(t) < 2:
		return TEAM_ACCENT[t]
	if force <= 0 and not PlayerColour.enabled:
		return TEAM_ACCENT[t]
	return PlayerColour.of(t, maxi(force, 0))



static var SIDE_DEFAULTS: = {
	"name": TEAM_NAME.duplicate(), "ribbon": TEAM_RIBBON.duplicate(), 
	"camo": TEAM_CAMO.duplicate(true), "camo_snow": TEAM_CAMO_SNOW.duplicate(true), 
	"body": TEAM_BODY.duplicate(), "accent": TEAM_ACCENT.duplicate(), 
}


static var factions: Array = Faction.DEFAULT.duplicate()




static func faction_of(team: int) -> int:
	return Faction.of(factions, team)








static func apply_factions(fs: Array) -> void :
	factions = fs.duplicate() if not fs.is_empty() else Faction.DEFAULT.duplicate()
	for t in mini(2, TEAM_NAME.size()):
		var f: = Faction.of(factions, t)


		var alt: bool = t == 1 and Faction.of(factions, 0) == f
		TEAM_NAME[t] = Faction.ALT_NAME[f] if alt else Faction.NAME[f]
		TEAM_RIBBON[t] = Faction.ALT_RIBBON[f] if alt else Faction.RIBBON[f]
		TEAM_ACCENT[t] = Faction.ALT_ACCENT[f] if alt else Faction.ACCENT[f]
		TEAM_BODY[t] = Faction.BODY[f]
		TEAM_CAMO[t] = SIDE_DEFAULTS.camo[Faction.CAMO_ROW[f]]
		TEAM_CAMO_SNOW[t] = SIDE_DEFAULTS.camo_snow[Faction.CAMO_ROW[f]]




	if Hunt.on or Royale.on:
		return



	var rows: int = (SIDE_DEFAULTS.name as Array).size()
	var want: int = maxi(rows, factions.size())
	for tb: Array in [TEAM_NAME, TEAM_RIBBON, TEAM_CAMO, TEAM_CAMO_SNOW, TEAM_BODY, TEAM_ACCENT]:
		if tb.size() > want:
			tb.resize(want)
		while tb.size() < want:
			tb.append(tb[tb.size() % 2])
	for t in range(2, want):
		if t < factions.size():
			var f3: = Faction.of(factions, t)
			var again: = false
			for u in t:
				again = again or Faction.of(factions, u) == f3
			TEAM_NAME[t] = Faction.ALT_NAME[f3] if again else Faction.NAME[f3]
			TEAM_RIBBON[t] = Faction.ALT_RIBBON[f3] if again else Faction.RIBBON[f3]
			TEAM_ACCENT[t] = Faction.ALT_ACCENT[f3] if again else Faction.ACCENT[f3]
			TEAM_BODY[t] = Faction.BODY[f3]
			TEAM_CAMO[t] = SIDE_DEFAULTS.camo[Faction.CAMO_ROW[f3]]
			TEAM_CAMO_SNOW[t] = SIDE_DEFAULTS.camo_snow[Faction.CAMO_ROW[f3]]
		else:
			TEAM_NAME[t] = SIDE_DEFAULTS.name[t]
			TEAM_RIBBON[t] = SIDE_DEFAULTS.ribbon[t]
			TEAM_ACCENT[t] = SIDE_DEFAULTS.accent[t]
			TEAM_BODY[t] = SIDE_DEFAULTS.body[t]
			TEAM_CAMO[t] = SIDE_DEFAULTS.camo[t]
			TEAM_CAMO_SNOW[t] = SIDE_DEFAULTS.camo_snow[t]



	if factions.size() > 3 and not PlayerColour.seats_deal.is_empty():
		for t in factions.size():
			var own: = PlayerColour.of(t, 0)
			TEAM_ACCENT[t] = own
			TEAM_RIBBON[t] = own





static var three_sides: = false
static var three_sides_on: bool = not UserArgs.args.has("--nothird")


const MATCH_SEATS: = preload("res://scripts/core/match_seats.gd")

const EARLY_ACCESS: = preload("res://scripts/core/early_access.gd")

const ASSAULT_TEST: = preload("res://scripts/modes/assault_test.gd")


const DANGER_INTERVAL: = 0.55
const ROUND_PAUSE: = 3.2
const ROUND_TIME_LIMIT: = 150.0
const PUFF_LIFE: = 0.9



const PUFF_ALPHA: = 0.6
const PUFF_RISE: = 0.12



const EXPLOSION_PRESET: = "res://resources/grenade_blast.tres"


const RESPAWN_DELAY: = 6.0



const TRACER_POOL: = 96








const OVERLOOK: = 26.0












const TRACER_SPEED: = 168.0




const TRACER_GLOW: = 1.35


const TRACER_MIN_LEN: = 1.1




























const RICOCHET_SEEN_MIN: = 0.1
const RICOCHET_SEEN_MAX: = 0.46



const RICOCHET_TRACER_LEN: = Vector2(7.0, 22.0)













const RICOCHET_TRACER_START_SPEED: = 110.0
const RICOCHET_TRACER_DRAG: = 2.55



static var ricochet_curve: = _ricochet_curve_arg()



const RICOCHET_TRACER_SCATTER: = 0.42

const RICOCHET_TRACER_DROP: = 0.26









const RICOCHET_TRACER_COL: = Color(1.0, 0.4, 0.12)
const RICOCHET_TRACER_DIM: = 0.66
const RICOCHET_TRACER_WIDE: = 0.82



const RICOCHET_TRACER_FADE: = 0.62





const MUZZLE_SPARK_CHANCE: = 0.5






const BARREL_SMOKE_RATE: = 150.0
const BARREL_SMOKE_DEPTH: = 45.0

const BARREL_SMOKE_RANGE: = 70.0
static var barrel_smoke_on: = not UserArgs.args.has("--nobarrelsmoke")
var _barrel_smoke: BarrelSmoke


var _barrel_smoke_below: BarrelSmoke
var _barrel_rng: = RandomNumberGenerator.new()
var _barrel_tokens: = BARREL_SMOKE_DEPTH
var _barrel_usec: = 0
var _barrel_rate: = BARREL_SMOKE_RATE
var _barrel_style: = -1

















const STRIKE_HAZE_LIFE: = Vector2(2.0, 3.1)
const STRIKE_HAZE_ALPHA: = 0.27


const STRIKE_HAZE_RISE: = 0.3
const STRIKE_HAZE_SIZE: = Vector2(1.25, 2.25)
























enum Sfx{SHOT, IMPACT, RICOCHET, FLESH, DOWN, RELOAD, BLAST, BOUNCE, RADIO, 
	RESUPPLY, ROCKET, TALLY, ROTOR, CANNON, BOMB, SAM, MORTAR, 
	JAM_DRY, JAM_SLAP, JAM_RACK, HULL_MG, HULL_HMG, NADE_LAND, 
	HOWITZER, SALVO, TOS_LAUNCH, TANK_GUN, FAR_GUNS, FAR_ROCKETS, INCOMING, DEFLECT, 
	LIGHT_HOWITZER, KICK, SHELL_AIR}







const SFX_AS: = {Sfx.HOWITZER: Sfx.BLAST, Sfx.SALVO: Sfx.ROCKET, Sfx.TOS_LAUNCH: Sfx.ROCKET, 
	Sfx.TANK_GUN: Sfx.ROCKET, Sfx.FAR_GUNS: Sfx.BLAST, Sfx.FAR_ROCKETS: Sfx.ROCKET, 
	Sfx.DEFLECT: Sfx.RICOCHET, Sfx.LIGHT_HOWITZER: Sfx.BLAST, 

	Sfx.SHELL_AIR: Sfx.BLAST}
static var old_nade_sound: = UserArgs.args.has("--oldnadesound")

const KICK_THUMP: = preload("res://scripts/fx/kick_thump.gd")








const PAN_GESTURE: = 0.055
const DRAG_SCALE: = 0.0022
const KEY_PAN: = 4.5




const CAM_SPEEDS: = [0.5, 0.75, 1.0, 1.5, 2.0, 3.0]
var cam_speed: = 1.0
const PAN_DAMP: = 0.8





const ZOOM_EASE: = 10.0





const WHEEL_ZOOM: = 1.17




const FOLLOW_EASE: = 6.0



const SWIPE_QUIET_MS: = 150
const ZOOM_MIN: = 8.0








const ZOOM_MAX: = 176.0



const OPEN_ZOOM_MAX: = 150.0











const CAM_DIST: = 46.0


const PITCH_COS: = 0.8165
const PITCH_SIN: = 0.5774





const DEFAULT_CAM_PITCH: = 35.264

const DEFAULT_CAM_YAW: = 45.0












var cam_pitch: = DEFAULT_CAM_PITCH
var _pitch_c: = PITCH_COS
var _pitch_s: = PITCH_SIN




const NEAR_SLACK: = 30.0















const NEAR_KEEP: = 22.0







const SKY_MARGIN: = 6.0
const SKY_STEP: = 8.0
const SKY_RATE: = 120.0


















const SHADOW_BLUR: = 0.45


const SHADOW_SLACK: = 1.5































const SNOW_SHADOW_REACH: = 2.2502



















































const TONEMAP_WHITE: = 2.0
const DESERT_WHITE: = 6.0

const HAZE_DESERT: = Color(0.915, 0.716, 0.519)
const HAZE_PROTOTYPE: = Color(0.902, 0.882, 0.827)






const HAZE_GRASS: = Color(0.706, 0.757, 0.769)





const HAZE_SNOW: = Color(0.78, 0.812, 0.855)

var arena: Arena
var cover: CoverSystem
var map: TacticalMap


var _field_dirty: = false



var _geometry_updates: Array[Dictionary] = []





var _blast_query: = PhysicsRayQueryParameters3D.new()
var squads: Array[Squad] = []
var soldiers: Array[Soldier] = []


var melee: Melee = null


var _melee_test: = false
var _melee_test_n: = 3




var _escort_test: = false



var _surrender_test: = false
var _surrender_at: = 5.0
var _surrender_t: = 0.0
var _surrender_watch: Soldier = null
var _surrender_forced: = false




var _talk_test: = false
var _talk_at: = 6.0
var _talk_t: = 0.0


var surrender: Surrender = null



var interrogation: Interrogation = null



var squad_talk: SquadTalk = null



var net_game: NetGame = null
var _escort_t: = 0.0



var _escort_watch: Soldier = null
var _melee_t: = 0.0
var _melee_watch: = Vector3.INF



const AI_SCHEDULER_MIN_SOLDIERS: = 80
const AI_RENDER_MAX_WAIT_US: = 50000
var ai_scheduler: = CombatScheduler.new()

var _frame_ema_ms: = 0.0




var _mass_steps: = 0
var _mass_slides: = 0
var _ai_drain_pending: = false
var _ai_drain_queued_us: = 0
var _ai_last_process_physics_frame: = -1


var _ai_active_population: = 0



var vehicles: Array[Vehicle] = []

var cfg: = MatchConfig.new()




var player_team: = 0




var player_force: = 0
var menu: Menu


















var locked: = false




const EXPIRE_YEAR: = 2099
const EXPIRE_MONTH: = 12
const EXPIRE_DAY: = 31
var tester_menu: TesterMenu


var tester_map: int = TesterMenu.Map.WINTER

var tester_gen: = ""


var tester_size: = 0

var pause_menu: PauseMenu


var _menu_backdrop: = false


var _menu_town_centre: = Vector3.INF

var _menu_pan_t: = 0.0


var _backdrop_team_hulls: Array = []


var _fullbackdrop: = false

var _pausetest: = ""


var _no_bare_country: = false



const PERF_EVERY: = 15.0
var _perf_t: = 0.0

var _perf_ticks0: = 0
var _perf_frames0: = 0

var music: MenuMusic = null



var _no_prefetch: = false



var _prefetching: = PackedStringArray()



const MENU_PAN_M: = 12.0
const MENU_PAN_S: = 48.0








const MENU_VIEW_X: = -18.0




var loadout_menu: LoadoutMenu



var force_menu: ForceMenu




var army_menu: ArmyMenu
var _pending_cfg: MatchConfig = null


var _menu_in_match: = false
var conquest: Conquest
var operation: Operation
var supply: SupplyNet
var rts_commander: RtsCommander
var fog: FogOfWar


var shroud: FogShroud = null


var _noshroud: = false


var roof_view: RoofView


var collapse_fx: CollapseFX









var _failing: Array = []




var snowfall: Snowfall

var _kept_snowfall: Snowfall = null
var trench: TrenchNet


var raise_owed: RaiseOwed = null





const START_BASE: = preload("res://scripts/logistics/start_base.gd")
const TRENCH_RATS: = preload("res://scripts/world/trench_rats.gd")
var rats = null


const HELMET_OFF: = preload("res://scripts/units/helmet_off.gd")

const FAR_FIRE: = preload("res://scripts/ai/far_fire.gd")


const DEAD_DRESS: = preload("res://scripts/units/dead_dress.gd")

const FRAME_KEEP: = preload("res://scripts/world/frame_keep.gd")

const ROOF_ASK: = preload("res://scripts/world/roof_ask.gd")

const BLAST_WARM: = preload("res://scripts/fx/blast_warm.gd")
const FIGHT_WARM: = preload("res://scripts/fx/fight_warm.gd")
const IED_FIELD: = preload("res://scripts/weapons/ied_field.gd")

const TRENCH_FIRE: = preload("res://scripts/ai/trench_fire.gd")

const AMMO_ERRAND: = preload("res://scripts/ai/ammo_errand.gd")
const AMMO_ROUND: = preload("res://scripts/logistics/ammo_round.gd")


const ROOM_LIGHTS: = preload("res://scripts/fx/room_lights.gd")
const WALL_CUT: = preload("res://scripts/world/wall_cut.gd")

const ROOM_REAL: = preload("res://scripts/world/room_real.gd")

const BLOCK_CUTAWAY: = preload("res://scripts/ui/block_cutaway.gd")

const HOUSE_RUBBLE: = preload("res://scripts/world/house_rubble.gd")



const SELF_AID: = preload("res://scripts/units/self_aid.gd")

const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")


const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")
const SCOPE_VIEW: = preload("res://scripts/weapons/scope_view.gd")


const BODY_FALL: = preload("res://scripts/units/body_fall.gd")


const HATCH_GUNNER: = preload("res://scripts/vehicles/hatch_gunner.gd")
const BODY_RIG: = preload("res://scripts/units/body_rig.gd")

const ROPE_LINE: = preload("res://scripts/units/rope_line.gd")


const CAMO_NET: = preload("res://scripts/world/camo_net.gd")

const STRIKE_ARRIVAL: = preload("res://scripts/fx/strike_arrival.gd")

const HEAVY_GUN: = preload("res://scripts/fx/heavy_gun_look.gd")

const GUNNER_LOOK: = preload("res://scripts/fx/gunner_look.gd")



const BOOT_GUARD: = preload("res://scripts/core/boot_guard.gd")
const OLD_WORKS: = preload("res://scripts/core/old_works.gd")
const QUIT_GUARD: = preload("res://scripts/core/quit_guard.gd")
const VSYNC_GUARD: = preload("res://scripts/core/vsync_guard.gd")
const HEAP_WATCH: = preload("res://scripts/world/heap_watch.gd")
const HULL_KEEP_OUT: = preload("res://scripts/vehicles/hull_keep_out.gd")


var tunnels: TunnelNet = null


var view_below: = false




var helipad: Helipad









var walls: WallNet




const DROWN_DEPTH: = 1.5






var _drowning: = {}










var _drowned: = 0
var _drowned_men: = 0

const DROWN_HOLD: = 1.5







const WATER_WADE_Y: = WaterNet.WATER_Y - 0.55



const ROADWAY_NEAR: = 1.2




const MAN_DROWN_HOLD: = 6.0
const MAN_DROWN_STILL: = 0.45

var _no_water: = false
var _no_water_surface: = false
var _water_depth_debug: = false




var pits: Array[TankPit] = []




var towers: Array[Tower] = []




var bunkers: Array = []
const BUNKER_SCRIPT: = preload("res://scripts/world/bunker.gd")

const NUKE_MISSILE: = preload("res://scripts/weapons/nuke_missile.gd")






var nests: Array[MgNest] = []


var forts: Array[Fortification] = []
var trench_mode: TrenchMode








var sandbox: Sandbox




var survival: Survival


var royale: Royale = null

var hunt: Hunt = null





var campaign: Campaign









var studio: PhotoStudio




var studio_demo: = ""
var command: CommandLayer



var dev_panel: DevPanel





var rts_panel: RtsPanel




var expl_panel: ExplosionPanel



var ui_panel: UiPanel




var _explpanel_on: = false
var _explpanel: = ""




var match_over: = false
var winner: = -1

var win_reason: = ""



var _rts_fielded: = {}

var _reinforce: Array = []


var _corpse_at: = {}



var retired: Array[Soldier] = []


var stretchers: Array = []


var porter_kits: Array = []





const CLEANUP_NAME: = ["KEEP", "1 MIN", "3 MIN", "5 MIN"]
const CLEANUP_S: = [0.0, 60.0, 180.0, 300.0]
const CLEANUP_DEFAULT: = 2


const CLEANUP_SINK_BODY: = 3.5
const CLEANUP_SINK_WRECK: = 4.0
const CLEANUP_BODY_DEPTH: = 1.2


const CLEANUP_BODIES_PER_TICK: = 4
var cleanup_idx: = CLEANUP_DEFAULT

var _cleanup_force: = -1.0






var _retired_at: = {}
var _retired_head: = 0


var _wreck_q: Array = []

var _sinking: Array = []
var _skip_menu: = false
var _force_menu: = false

var camera: Camera3D
var _sun: DirectionalLight3D
var _fill: DirectionalLight3D
var _env: Environment
var _listener: AudioListener3D
var _cam_pivot: Node3D
var _cam_arm: Node3D
var _cam_yaw: = DEFAULT_CAM_YAW

var _turn: = ViewTurn.new()


var _canopy_slide: = Vector2.ZERO
var _slide_on: = false
var _slide_at: = Vector2.ZERO
var _slide_base: = Vector2.ZERO
var _cam_zoom: = 33.0
var _zoom_to: = 33.0
var _pan_vel: = Vector3.ZERO
var _drag: = false




var _follow_target: Node3D = null




var _follow_armed: = false



var _swipe_ms: = -100000




var _unit_cam: UnitCam = null

var debug_view: = false











var anim_view: = false
var score: Array = [0, 0]
var round_no: = 1

var _model: PackedScene
var _anims: AnimationLibrary









static var _faction_models: = {}
static var _faction_anims: = {}






func model_for(team: int, look: = 0) -> PackedScene:
	var path: = Faction.model_path(faction_of(team), look)
	if path == SOLDIER_MODEL_PATH:
		return _model
	if not _faction_models.has(path):
		var t0: = Time.get_ticks_usec()
		_faction_models[path] = load(path)



		var fam: String = Faction.FAMILY.get(path, path)
		var shared: = _faction_anims.has(fam)
		if not shared:
			_faction_anims[fam] = _build_shared_anims(fam)
		_faction_anims[path] = _faction_anims[fam]
		print("[faction] %s: model and %d clips %s in %.1f ms" % [path.get_file(), 
			(_faction_anims[path] as AnimationLibrary).get_animation_list().size(), 
			"shared from " + fam.get_file() if shared else "built", 
			(Time.get_ticks_usec() - t0) / 1000.0])
	return _faction_models[path]


func anims_for(team: int, look: = 0) -> AnimationLibrary:
	var path: = Faction.model_path(faction_of(team), look)
	if path == SOLDIER_MODEL_PATH:
		return _anims
	if not _faction_anims.has(path):
		model_for(team, look)
	return _faction_anims[path]
var _danger_t: = 0.0
var _danger_team: = 0




var _bins: = {}
const BIN: = 4.0





var quality: = Quality.new()

var frame_pacer: FramePacer = null









var soldier_px: = 100.0


var far_anim_zoom: = 0.0


func _update_soldier_px() -> void :
	if camera == null:
		return
	var h: = float(get_viewport().get_visible_rect().size.y)
	soldier_px = h * Quality.SOLDIER_H / maxf(camera.size, 0.001)


var _gfx_set: = false
var _round_over_t: = -1.0
var _round_t: = 0.0

var room_lights: Node3D = null
var _fx: Node3D
var _tracers: Array[MeshInstance3D] = []
var _tracer_from: Array[Vector3] = []
var _tracer_to: Array[Vector3] = []
var _tracer_t: Array[float] = []
var _tracer_life: Array[float] = []
var _tracer_len: Array[float] = []
var _tracer_wide: Array[float] = []
var _tracer_active: = PackedByteArray()






var _tracer_ric: = PackedByteArray()


var _tracer_least: = PackedByteArray()


var _tracer_tail: = PackedByteArray()



var _tracer_streak: = true
var _tracer_dir: = PackedVector3Array()
var _tracer_side: = PackedVector3Array()
var _tracer_up: = PackedVector3Array()
var _tracer_flight: = PackedFloat32Array()
var _tracer_val: = PackedFloat32Array()
var _active_tracers: Array[int] = []












var _tracer_cap: = TRACER_POOL
var _spark_cap: = 64
var _puff_cap: = 64
var _tracer_i: = 0
var _shot_candidates: Array = []


var _shot_sweep: = true




const SHOT_BIN_SLACK: = 2.0


var _shot_q_rounds: = 0
var _shot_q_boxfall: = 0
var _shot_q_cand: = 0
var _shot_q_us: = 0



var _shot_sweep_check: = false
var _shot_check_rounds: = 0
var _shot_check_bad: = 0
var _impacts: ImpactFX
var _muzzles: MuzzleFX

var _plumes: TurretPlumeFX





var _muzzle_blasts: MuzzleBlastFX


var _cannon_blasts: MuzzleBlastFX
var _hmg_blasts: MuzzleBlastFX


var _rifle_blasts: MuzzleBlastFX





var _mortar_blasts: MuzzleBlastFX



var era_fx: EraFX = null
var _hmg_rounds: = 0
const HMG_EVERY: = 3
static var muzzle_blast_on: = not UserArgs.args.has("--nomuzzleblast")






const BUILDING_FIRE_FX: = preload("res://scripts/fx/building_fire_fx.gd")

const CANNON_HIT_FX: = preload("res://scripts/fx/cannon_hit_fx.gd")
var _building_fire = null
var _collapse_dust_fx: CollapseDustFX

var _cookoffs: CookoffFX

var _ricochets: RicochetFX








var plate_hits: = 0


var struck_blasts: = 0




var struck_air_blasts: = 0
var plate_deflects: = 0
var _lights: LightPool
var audio: Audio



const BATTLE_SHOUTS: = preload("res://scripts/fx/battle_shouts.gd")
var shouts = null



var radio: RadioChatter = null
var crates: Array = []
var _sparks: Array[MeshInstance3D] = []
var _spark_active: = PackedByteArray()
var _active_sparks: Array[int] = []
var _spark_i: = 0



var _puffs: PuffBatch
var _puffs_below: PuffBatch



const BELOW_PUFF_DIM: = 0.5
var _debug_mesh: MeshInstance3D
var _explosions: ExplosionFX
var _explosion_preset: ExplosionPreset



var _shadow_flashes: = 0
var _labels: Array[Label3D] = []
var hud: Node

var film: FilmLook


var bokeh: EdgeBokeh


var turn_blur: TurnBlur


var men_mask: MenMask


var net_outline: Node

var wind: WindAmbience


var meadow: MeadowAmbience

var tunnel_sound: TunnelSound


var _film_want: = -1


var _filmreel: = false


var _noui: = false


var _ui_want: = false









var _clipcheck: = false
var _clip_t: = 0.0
var _clip_seen: = {}

var floor_view: Control = null



var _shot_dir: = ""
var _shot_every: = 2.0
var _shot_t: = 0.0
var _shot_n: = 0



var _shot_from: = 0.0





var _noinput: = false

var _truckcam: = false

var _gradcam: = false



var _gradcam_impact: = false


var _gradcam_grad: = false

var _gradcam_bm13: = false


var _gradtest: = false



var _rangetest: = false


var _hindtest: = false
var _hindtest_mode: = ""


var _airstriketest: = false
var _airstriketest_mode: = ""



var _bomber_down_at: = Vector3.INF
const BOMBER_DOWN_SHORT: = 290.0
var _airstrike_watch: = false
var _airstrike_lane: Array = []
var _airstrike_net_wait: = 0.0
var _airstrike_t: = 0.0
var _airstrike_impacts: Array = []


var bombers: Array = []




var _sky_keep: = 0.0
var _sky_want: = 0.0


var _no_sky_keep: = false



var _skytest: = false
var _skytest_t: = 0.0
var _skytest_at: = Vector3.INF


const CAMERA_JOLT: = preload("res://scripts/core/camera_jolt.gd")
var _cam_jolt: = CAMERA_JOLT.new()
var _hind_kill: = 0.0


var _hind_armour_on: = false
var _hind_armour_at: Vehicle = null
var _hind_armour_tanks: Array = []
var _hind_armour_t: = 0.0
var _hind_armour_say: = 0.0


var _hind_door_on: = false
var _hind_door_at: Vehicle = null
var _hind_door_men: Array = []
var _hind_door_t: = 0.0
var _hind_door_say: = 0.0


var _hind_hits_left: = 0
var _hind_hit_gap: = 9.0



var _hind_lift_on: = false
var _hind_lift_stage: = 0
var _hind_lift_t: = 0.0
var _hind_lift_hull: Vehicle = null
var _hind_lift_want: = 0
var _hind_lift_crash: = false

var _hind_lift_chaos: = false
var _hind_chaos_t: = 0.0


var _hind_leave: = false
var _hind_leave_watch: = false
var _hind_leave_at: = Vector3.ZERO
var _hind_leave_t: = 0.0

var _hind_lift_max_ropes: = 0
var _hind_lift_say: = 0.0

var _hind_pair_on: = false
var _hind_pair_t: = 0.0
var _hind_pair_min: = 1000000000.0
var _hind_pair_say: = 0.0


var _hind_click: = 0.0
var _hind_click_step: = 0
var _hind_click_sent: = false
var _hind_click_t: = 0.0
var _hind_click_picked: = false
var _hind_click_on: = false

var _hindcam: = false


var _mortartest: = false
var _mortartest_range: = 95.0



var _mortartest_idle: = false
var _mortarcam: = false








var _reqtest: = false
var _armytest: = false














var _showcase_arm: = false
var _showcase_t: = 0.0
var showcase: Showcase = null


var _ringtest: = false






var _devpanel: = ""
var _devpanel_on: = false
var _rtspanel: = ""
var _rtspanel_on: = false


var _devload: = ""
var _devload_on: = false



var _devexport: = ""
var _devexport_on: = false



var _roofcam: = false







var _replaytest: = 0.0
var _replay_t: = 0.0
var _replay_step: = 0
var _replay_round: = 0
var _replay_modes: = false
var _replay_cfg: MatchConfig = null



var _replay_moved: = 0
const REPLAY_MODES: = [MatchConfig.Mode.SKIRMISH, MatchConfig.Mode.OPERATION, 
	MatchConfig.Mode.RTS, MatchConfig.Mode.CONQUEST, MatchConfig.Mode.TRENCHES]


var _garrisontest: = false

































var _ridetest: = false
var _ridetest_kind: = ""
var _ride_t: = 0.0
var _ride_watch: = Vector3.INF
var _ridetest_hull: Vehicle = null
var _ride_off_at: = 0.0

var _ride_stage: = 0



const RIDE_TEST_GATHER: = 22.0
const RIDE_TEST_DRIVE: = 14.0
const RIDE_TEST_LEG: = 45.0

var _vaulttest: = false




var _vaulttest_kind: = ""
var _vault_t: = 0.0
var _vault_watch: = Vector3.INF













var _badgetest: = false
var _badge_t: = 0.0















var _unitview: = ""
var _unitview_t: = 0.0
var _unitview_step: = 0
const UNITVIEW_STEP: = 4.0


















var _attacktest: = false





var _attacktest_armour: = false




var _attacktest_hind: = false


var _attacktest_wall: = false
var _attack_wall_target = null
var _attack_hind: Vehicle = null
var _attack_t: = 0.0
var _attack_hover: Soldier = null
var _attack_mark: Soldier = null




var _attack_focus: = Vector3.INF
var _attack_say: = 0.0















var _walltest: = ""
var _wall_t: = 0.0
var _wall_staked: = false
var _wall_focus: = Vector3.INF


var _pittest: = false
var _pit_t: = 0.0
var _pit_watch: TankPit = null



var _pit_out_at: = 0.0




var _pit_dig: = false




var _pit_drone_at: = 0.0






var _pit_swap_at: = 0.0
var _pit_from: TankPit = null
var _pit_swap_prev_y: = INF
var _pit_swap_jump: = 0.0
var _pit_swap_left: = false


var _crushtest: = false
var _crush_t: = 0.0
var _crush_hull: Vehicle = null


var _crushtest_kind: = Vehicle.Kind.TANK
var _crushtest_house: = false











var _brewtest: = false
var _brewtest_all: = false
var _brew_t: = 0.0
var _brew_hull: Vehicle = null




















var _striketest: = -1.0
var _striketest_t: = 0.0


var _strike_face: = Vector3.INF
var _rictest: = -1.0
var _rictest_rpg: = false
var _rictest_t: = 0.0
var _ric_hull: Vehicle = null
var _ric_shots: = 0








const RIC_LADDER: = 6
var _garrison_t: = 0.0
var _garrison_target = null











var _mgtest: = false
var _mg_t: = 0.0





















var _medictest: = false
var _medic_mode: = ""









var _ammotest: = false
var _ammo_mode: = ""
var _ammo_t: = 0.0


var _aatest: = false
var _aa_mode: = "both"
var _aa_t: = 0.0
var _aa_hind: Vehicle = null
var _aa_tech: Vehicle = null
var _aa_log_t: = 0.0
var _aa_said: = {}
var _aa_flinches: = 0


var _aacam: = false


var _samtest: = false
var _sam_t: = 0.0
var _ammo_truck: Vehicle = null
var _ammo_base: Fob = null










var _radartest: = false
var _radar_mode: = ""
var _radar_t: = 0.0
var _radar_truck: Vehicle = null
var _radar_spot: = Vector3.INF
var _radar_done: = false
var _radar_log_t: = 0.0
var _ammo_spot: = Vector3.INF
var _ammo_rocket_t: = 0.0
var ammo_rockets_fired: = 0
var _medic_t: = 0.0
var _medic_tent: Facility = null
var _medic_cas: Array = []
var _medic_shot: = false
var _medic_log_t: = 0.0
var _medic_pick: = 0
var _medic_pin: = Vector3.INF


var _medic_down_at: = 1.5



var _towertest: = false
var _tower_t: = 0.0





var _bunkertest: = false
var _bunker_t: = 0.0
var _bunker_mode: = ""
var _bunker_watch = null
var _bunker_k: = 0
var _tower_mode: = ""
var _tower_watch: Tower = null
var _tower_stage: = 0


















var _tunneltest: = false


var _parltest: = false
var _parl_mode: = ""
var _parl_t: = 0.0


var _blocktest: = false
var _block_mode: = ""
var _block_t: = 0.0








var _dumptest: = false
var _dump_mode: = ""
var _dump_t: = 0.0
var _dump_stage: = 0
var _dump_fix: TunnelDump = null
var _dump_fob: Fob = null
var _dump_men: Array = []
var _dump_drawer: SoldierBrain = null
var _dump_at: = Vector3.INF


var _tunnel_clear_sq: Array = []
var _tunnel_clear_shots: = 0
var _tunnel_clear_t: = 0.0
var _tunnel_mode: = ""
var _tunnel_t: = 0.0
var _tunnel_stage: = 0
var _tunnel_hatch: TunnelEntrance = null
var _tunnel_cells: Array[Vector2i] = []
var _tunnel_view_t: = 0.0


var _tunnel_fob: Fob = null
var _tunnel_fix: Array = []
var _tunnel_foes: Array = []


const TUNNELTEST_TRAP_CELLS: = [1, 3, 5, 6]
const TUNNELTEST_FOE_EVERY: = 9.0
var _tunnel_foe_t: = 0.0
var _tunnel_foe_i: = 0


var _tunnel_calm: Array = []
var _tunnel_war_t: = 0.0
var _tunnel_war_shots: = 0
var _tunnel_alert_peak: = 0
var _tunnel_alert_secs: = 0
var _tunnel_war_sq: = -1
const TUNNELTEST_CELLS: = 8

var _nav_men: Array = []
var _nav_t: = 0.0
var _nav_inside: = 0
var _nav_min_gap: = INF
var _nav_goal: = Vector3.ZERO



var _nav_routes: Array = []
var _mg_target: MgNest = null
var _roof_target = null



















var _wallcam: = false
var _wall_target = null
var _wall_i: = 0
var _collapsetest: = -1.0

var _roofbreak: = -1.0
var _roofbreak_t: = 0.0
var _collapse_t: = 0.0
var _collapse_target = null
var _auto_quit: = -1.0

var _quit_backstop: = false


var _combat_bench: = false
var _combat_bench_started: = false
var _combat_bench_contact_at: = -1.0
var _combat_bench_start_us: = 0
var _combat_bench_ms: = PackedFloat32Array()
var _combat_bench_worst_ms: = 0.0
var _combat_bench_ai_age_max_ms: = 0.0
var _combat_bench_spikes: Array[Dictionary] = []






















var _bench_prev_pos: = {}
var _bench_start_pos: = {}
var _bench_still_run: = {}
var _bench_still_s: = 0.0
var _bench_move_s: = 0.0
var _bench_hold_s: = 0.0
var _bench_freeze_max: = 0.0
var _bench_freeze_why: = ""
var _bench_probe_t: = 0.0
const BENCH_PROBE: = 0.5






















var _bench_pan: = 0.0
var _bench_pan_t: = 0.0
var _bench_pan_dir: = Vector3.ZERO
var _bench_pan_settle: = 0.0
var _bench_cam_last: = Vector3.INF
var _bench_cam_speeds: = PackedFloat32Array()



var _bench_cam_ierr: = PackedFloat32Array()
var _bench_dt_prev: = 0.0
var _bench_jit: = PackedFloat32Array()




var _bench_ticks: = PackedByteArray()
var _bench_last_phys_frame: = 0
var _bench_dump: = ""



var _tick_gate: = Vector3(-1.0, -1.0, -1.0)



const BENCH_PAN_SETTLE: = 0.8




const BENCH_PROBE_MIN_M: = 0.12


const BENCH_MOVED_M: = 4.0
var _pending_at: = Vector3.ZERO



var _smoketest: = -1.0
var _smoketest_t: = 0.0



var _bay_test_apc: Vehicle = null
var _bay_test_t: = 0.0
const BAY_TEST_RIDE: = 9.0
const BAY_TEST_OUT: = 13.0
var _fxtest: = -1.0
var _fxtest_t: = 0.0


var _fxtest_kind: = ExplosionFX.Kind.GRENADE



var _fxtest_grad: = false


var _fxtest_air: = false
var _fxtest_size: = 1.0



var _fxframe: = 0.0




var _fxring: = 0.0
var _fxring_n: = 0








var _risetest: = 0.0
var _risetest_t: = 0.0





var _risetest_fling: = 1.0







var _ducktest: = 0.0
var _ducktest_t: = 0.0
var _ducktest_n: = 0

var _aidtest: = 0.0





var _rpgtest: = 0.0
var _rpgtest_t: = 0.0
var _rpgtest_man: Soldier = null
var _rpgtest_at: = Vector3.INF
var _rpgtest_stage: = -1
var _rpgtest_follow: = 0












var _explolab: = -1.0
var _explolab_t: = 0.0


var _explolab_i: = 0




var _explolab_scale: = 1.0










var _explolab_salvo: = 1



const EXPLOLAB_SCALES: = [0.5, 0.7, 1.0, 1.4, 1.9, 2.6, 3.5]


const EXPLOLAB_KINDS: = [
	ExplosionFX.Kind.GRENADE, ExplosionFX.Kind.ROCKET, ExplosionFX.Kind.SHELL, 
	ExplosionFX.Kind.BOMB_SMALL, ExplosionFX.Kind.VEHICLE]

var _nosnowfall: = false

var _no_craters: = false






var _no_blast_smoke: = false






var _no_turret_plume: = false






var _no_cookoff_jet: = false








var _no_ricochet: = false




















var _no_impact_fx: = false




var _strikes: StrikeFX
var _no_xg_strikes: = false






var shrapnel: Shrapnel
var _no_shrapnel: = false
var frag_hits_on: = true
var _frag_bursts: = false

var frag_downs: = 0



var _frag_nest: = -1
var _frag_kids: = 0

var _rkttest: = -1.0
var _rkttest_t: = 0.0

var _muztest: = -1.0
var _posetest: = false

var _cartest: = false
var _armourtest: = false
var _armourcheck: = false


var _drivecheck: = false
var _digtest: = false


var _staketest: = false
var _wavetest: = false

















var _trenchfight: = false


var _trenchfight_t: = 0.0
var _animcheck: = false

var _look_flag: = 0
var _opcheck: = false
var _upcheck: = false
var _breachcheck: = false


var _blastcheck: = false

var _dronecheck: = false


var _droneorders: = false


var _check_tag: = "opcheck"
var _checks_failed: = 0
var _zoom_set: = false
var _pt_t: = 0.0
var _pt_log: = 0.0
var _pt_puff: = 0.0
var _pt_drag: Array = []
var _pt_drag_leg: = 1.0
var _pt_medic: Array = []
var _pt_signals: Array = []
var _pt_flinch: Array = []
var _pt_flinch_t: = 0.0
var _pt_runners: Array = []
var _pt_crawler: Soldier = null




var _pt_blast: Array = []
var _pt_blast_t: = 0.0

var _probe_up: = 0
var _probe_down: = 0
var _pt_heal: = 0.0
































const SUN_ELEV: = -38.0




const GRASS_SUN_ELEV: = -24.0
const FILL_ELEV: = -38.0
const FILL_AZIM: = 62.0




















const SUN_AZIM: = -73.4






const SUN_SPECULAR: = 0.5
const SUN_INDIRECT: = 1.0
const SHADOW_OPACITY: = 1.0

var _sun_elev: = SUN_ELEV
var _sun_azim: = SUN_AZIM






var _sun_elev_set: = false



var _sun_azim_set: = false
































var _sun_bias: = 0.048
var _sun_nbias: = 0.035



const SUN_DEPTH_TEXELS: = 3.5
var _old_sun_bias: = false














const COMPAT_SUN_BIAS: = 24.0
var _compat_bias: = COMPAT_SUN_BIAS
var _sun_dist: = 62.0
var _sun_dist_set: = false
var _trace: = false
var _trace_prev: = Vector3.INF
var _log: = false
var _log_t: = 0.0
var shots: Array = [0, 0]
var hits: Array = [0, 0]




var blind_shots: Array = [0, 0]
var hip_shots: Array = [0, 0]


var smoke_laid: Array = [0, 0]


var men_lifted: = 0








var men_on_roof: = 0











const FLINCH_RADIUS: = 1.05

const COMBAT_CLIPS: = ["Idlecombat", "walking_gun", "walking_nogun", 
	"running_gun", "running_nogun", 
	"strafe_back", "strafe_left", "strafe_right", "flinch1"]



const RETARGET_FPS: = 30.0




const ROOT_TRAVEL_EPS: = 0.35


const MAX_BAKED_HIP_DRIFT: = 0.3








func _boot_steam() -> void :
	if UserArgs.args.has("--nosteam") or not SteamLink.extension_loaded():
		return
	if DisplayServer.get_name() == "headless" and not UserArgs.args.has("--steamtest"):
		return
	var link: = SteamLink.new()
	link.name = "SteamLink"
	add_child(link)
	link.start()
	if not link.on:
		return
	SteamLink.i = link
	var lobby: = NetLobby.new()
	lobby.name = "NetLobby"
	lobby.link = link
	add_child(lobby)
	NetLobby.i = lobby

	SteamClips.boot()


const LOST_CARD: = preload("res://scripts/core/lost_card.gd")
const GFX_FALLBACK: = preload("res://scripts/core/graphics_fallback.gd")


func _ready() -> void :

	if QUIT_GUARD.on and get_tree().root.get_node_or_null(^"QuitGuard") == null:
		get_tree().root.add_child.call_deferred(QUIT_GUARD.new())



	if not UserArgs.args.has("--oldlocale"):
		TranslationServer.set_locale("en")
		get_tree().root.set_layout_direction(Window.LAYOUT_DIRECTION_LTR)




	if BOOT_GUARD.caught(get_tree(), not TEAM_NAME.is_empty()):
		return


	LOST_CARD.boot()


	if GFX_FALLBACK.boot(get_tree()):
		return



	DepthPrepass.choose()


	UserDirMove.run()


	SoundLevels.setup()

	SoundKeeper.setup(get_tree())
	_parse_args()
	_boot_steam()



	if not UserArgs.args.has("--nonet"):
		net_game = NetGame.new()
		add_child(net_game)
		net_game.setup(self)


	MetalCacheGuard.check()
	_boot_mark("engine")


	ExplosionFX.plate_style = ExplosionPreset.style_plate_variant(cfg.style)


	FxSheets.half = FxSheets.half_for(_boot_preset())

	var mdef: = Quality.machine_default()


	var small_mb: int = 3000 if UserArgs.args.has("--oldsmall4gb") else CardMemory.HIGH_NEEDS_MB
	FxSheets.tank_small = (mdef >= 0 and mdef <= Quality.Preset.LOW) or _boot_preset() <= Quality.Preset.LOW\
	or (CardMemory.mb() > 0 and CardMemory.mb() < small_mb and not CardMemory.off())

	print("[fxtier] effect sheets at %s size from the boot" % ("half" if FxSheets.half else "full"))
	_prefetch_fx()




	if not _no_prefetch:
		FPVDrone.motor_stream()



	locked = OS.has_feature("tester") or UserArgs.args.has("--lock")


	PlayLog.start(self)


	SentryReport.start(self)




	print("[gpu] %s | %s | %s | api %s | %s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(), 
		Quality.renderer_label(), RenderingServer.get_video_adapter_api_version(), 
		"integrated" if RenderingServer.get_video_adapter_type()
			== RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU else "discrete/other"])



	print(CardMemory.line())

	MeshRead.attach()
	print("[version] %s" % BuildStamp.label())


	MetalCacheGuard.log_strategy()
	if Quality.direct_gl():
		print("[gl] direct path: 3D drawn at window size into the window, MSAA off, "
			+ "bloom/SSAO/adjustments off -- no post-copy (see Quality.direct_gl)")




	if locked and not _no_prefetch:
		BuildingGen.prewarm(MatchConfig.Style.SNOW)




	DestructionField.install_clock(self)
	_model = load(SOLDIER_MODEL_PATH)
	_anims = _build_shared_anims()





	_boot_mark("model")



	if Soldier.TRENCH_CLIMB.TAKE.enabled:
		Soldier.TRENCH_CLIMB.TAKE.ready()
	Soldier.TRENCH_DROP.ready()
	Soldier.vault_clips()






	Soldier.slide_clip()


	Soldier.dive_clips()

	Soldier.throw_clips()



	Soldier.rise_clips()



	Soldier.duck_clip()







	Soldier.rescue_clips()




	melee = Melee.new(self)


	Soldier.surrender_clips()
	surrender = Surrender.new(self)
	interrogation = Interrogation.new(self)
	squad_talk = SquadTalk.new(self)
	_boot_mark("takes")







	assert (Quality.tables_ok(), "quality.gd: a preset table is not LEVELS long")

	_load_display_prefs()


	frame_pacer = FramePacer.start(self)

	ActDeal.start_clock(self)

	CatchUp.apply()


	ScreenFill.apply(get_window())
	var screen_fill: = ScreenFill.new()
	screen_fill.game = self
	add_child(screen_fill)
	quality.apply(get_viewport())
	_apply_fx_quality()
	_apply_render_overrides()




	get_window().size_changed.connect(_apply_render_overrides)

	get_window().size_changed.connect(_on_screen_shape)
	_boot_mark("quality")
	_setup_environment()
	_boot_mark("environment")
	_setup_camera()
	_cam_pivot.position = _pending_at
	_boot_mark("camera")








	get_tree().process_frame.connect(_await_prefetch, CONNECT_ONE_SHOT)
	_boot_mark("fx_wait")
	_setup_fx()
	_boot_mark("fx")





	film = FilmLook.new()
	film.name = "FilmLook"
	add_child(film)
	if _film_want >= 0 and quality.film():
		film.set_look(_film_want)
	film.set_zoom(_cam_zoom)


	bokeh = EdgeBokeh.new()
	bokeh.name = "EdgeBokeh"
	add_child(bokeh)
	bokeh.set_taps(quality.bokeh_taps())
	bokeh.set_zoom(_cam_zoom)


	turn_blur = TurnBlur.new()
	turn_blur.name = "TurnBlur"
	add_child(turn_blur)
	turn_blur.set_taps(quality.turn_blur_taps())


	men_mask = MenMask.new()
	men_mask.name = "MenMask"
	men_mask.game = self
	add_child(men_mask)


	net_outline = preload("res://scripts/fx/net_outline.gd").new()
	net_outline.name = "NetOutline"
	net_outline.set("game", self)
	add_child(net_outline)

	hud = preload("res://scripts/ui/hud.gd").new()
	hud.game = self




	hud.ui_on = not _noui
	if _ui_want:
		hud.text_on = true
	add_child(hud)





	perf_overlay = PerfOverlay.new()
	perf_overlay.name = "PerfOverlay"
	perf_overlay.game = self
	perf_overlay.always = _fps_line_on()
	add_child(perf_overlay)



	TacticalPause.add_to(self)




	floor_view = preload("res://scripts/ui/floor_view.gd").new()
	floor_view.name = "FloorView"
	floor_view.game = self
	hud.add_child(floor_view)




	var lt: = LevelTab.new()
	lt.name = "LevelTab"
	lt.game = self
	hud.add_child(lt)




	dev_panel = DevPanel.new()
	dev_panel.name = "DevPanel"
	dev_panel.setup(self)
	add_child(dev_panel)

	rts_panel = RtsPanel.new()
	rts_panel.name = "RtsPanel"
	rts_panel.setup(self)
	add_child(rts_panel)





	expl_panel = ExplosionPanel.new()
	expl_panel.name = "ExplosionPanel"
	expl_panel.setup(self)
	add_child(expl_panel)



	ui_panel = UiPanel.new()
	ui_panel.name = "UiPanel"
	ui_panel.setup(self)
	add_child(ui_panel)





	if cfg != null and cfg.mode == MatchConfig.Mode.RANGE:
		_explpanel_on = true

	_boot_mark("ui")




	if locked:
		await _boot_locked()
		return

	if _animcheck:
		await _run_anim_check()
		return
	if _posetest:
		_build_world()
		_spawn_pose_test()
		return
	if _cartest:
		_build_world()
		_spawn_car_test()
		return
	if _armourtest:
		_build_world()
		_spawn_armour_test()
		return
	if _armourcheck:
		_build_world()
		_run_armour_check()
		return
	if _opcheck:
		await _run_op_check()
		return
	if _upcheck:
		await _check_storeys()
		return
	if _breachcheck:
		_build_world()
		_run_breach_check()
		return
	if _blastcheck:
		_build_world()
		await _run_blast_check()
		return
	if _dronecheck:
		_build_world()
		await _run_drone_check()
		return
	if _droneorders:
		_build_world()
		await _run_drone_orders()
		return

















	if ASSAULT_TEST.wanted():
		if OS.get_environment("DEFILADE_PLAY") != "":
			_apply_display_mode()
		ASSAULT_TEST.begin(self)
		return



	var cqb_lab_asked: = false
	for a: String in OS.get_cmdline_user_args():
		if a == "--cqblab" or a.begins_with("--cqblab="):
			cqb_lab_asked = true
	if cqb_lab_asked and not locked:
		if OS.get_environment("DEFILADE_PLAY") != "":
			_apply_display_mode()
		load("res://scripts/modes/cqb_lab.gd").open_in(self)
		return


	if _skip_menu and UserArgs.args.has("--nobootmatch"):
		return
	if _skip_menu and _replaytest <= 0.0 and not _reqtest and not _armytest:
		_start_match(cfg)
		if _meshdump:
			_dump_meshes()
			get_tree().quit()
		return




	_apply_display_mode()
	menu = Menu.new()
	menu.name = "Menu"
	add_child(menu)
	menu.start_requested.connect(_on_start_requested)

	menu.resume_requested.connect( func() -> void : get_tree().paused = TacticalPause.held_on(self))
	menu.force_requested.connect( func(c: MatchConfig) -> void :
		if force_menu != null:
			force_menu.open(c))

	menu.armies_requested.connect( func(c: MatchConfig) -> void :
		if army_menu != null:
			army_menu.open(c))

	army_menu = ArmyMenu.new()
	army_menu.name = "Armies"
	add_child(army_menu)
	army_menu.visible = false



	army_menu.done.connect( func() -> void :
		if menu != null:
			menu.open(_menu_in_match))

	force_menu = ForceMenu.new()
	force_menu.name = "OrderOfBattle"
	add_child(force_menu)
	force_menu.visible = false





	force_menu.done.connect( func() -> void :
		if menu != null:
			menu.open(_menu_in_match))

	loadout_menu = LoadoutMenu.new()
	loadout_menu.name = "Requisition"
	add_child(loadout_menu)
	loadout_menu.visible = false
	loadout_menu.deployed.connect(_on_deployed)



	loadout_menu.cancelled.connect( func() -> void :
		if menu != null:
			menu.open(_menu_in_match))



	_menu_in_match = false
	menu.open(false)


	_music().play()








func _on_start_requested(new_cfg: MatchConfig) -> void :

	SandboxGoals.mark_mine(new_cfg)

	if new_cfg.mode == MatchConfig.Mode.SURVIVAL and not new_cfg.spectator:
		_open_survival_page(new_cfg)
		return


	if new_cfg.mode == MatchConfig.Mode.CAMPAIGN and campaign == null:
		_pending_cfg = new_cfg
		get_tree().paused = arena != null

		new_cfg.campaign_fog = true
		var page: = CampaignPage.new()
		page.cfg = new_cfg
		add_child(page)
		page.started.connect( func() -> void :
			page.queue_free()
			var go: = _pending_cfg
			_pending_cfg = null
			get_tree().paused = false
			if go != null:
				_start_match(go))
		page.backed.connect( func() -> void :
			page.queue_free()
			_pending_cfg = null
			if menu != null:
				menu.open(_menu_in_match))
		return
	if new_cfg.mode != MatchConfig.Mode.OPERATION or new_cfg.spectator\
	or loadout_menu == null:
		_start_match(new_cfg)
		return
	_pending_cfg = new_cfg


	get_tree().paused = arena != null
	loadout_menu.open(new_cfg)




func _open_survival_page(c: MatchConfig) -> void :
	_pending_cfg = c
	get_tree().paused = arena != null
	var page: = SurvivalPage.new()
	page.cfg = c
	add_child(page)
	page.deployed.connect( func() -> void :
		page.queue_free()
		var go: = _pending_cfg
		_pending_cfg = null
		if go != null:
			_start_match(go))
	page.backed.connect( func() -> void :
		page.queue_free()
		_pending_cfg = null
		if menu != null:
			menu.open(_menu_in_match))


func _on_deployed(bought: Loadout) -> void :
	if _pending_cfg == null:
		return
	_pending_cfg.loadout = bought
	var c: = _pending_cfg
	_pending_cfg = null
	_start_match(c)










static func _expired() -> bool:

	if OS.has_feature("demo"):
		return false

	if EARLY_ACCESS.build():
		return false
	if not (OS.has_feature("template") or OS.has_feature("tester")):
		return UserArgs.args.has("--expiretest")
	var now: = Time.get_unix_time_from_system()
	var deadline: = Time.get_unix_time_from_datetime_dict({
		"year": EXPIRE_YEAR, "month": EXPIRE_MONTH, "day": EXPIRE_DAY, 
		"hour": 0, "minute": 0, "second": 0})
	return now >= deadline



static func _expiry_label() -> String:
	const MON: = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", 
		"Sep", "Oct", "Nov", "Dec"]
	return "%d %s %d" % [EXPIRE_DAY, MON[EXPIRE_MONTH], EXPIRE_YEAR]






func _tick_perf_line(delta: float) -> void :
	_perf_t += delta
	if _perf_t < PERF_EVERY:
		return
	_perf_t = 0.0
	var vp: = get_viewport()
	var px: = Quality.target_px(vp) if vp != null else Vector2i.ZERO
	var sc: float = vp.scaling_3d_scale if vp != null else 1.0


	var work: = frame_pacer.take_work_max() if frame_pacer != null else 0.0






	var pf: = Engine.get_physics_frames()
	var df: = Engine.get_process_frames()
	var steps: = float(pf - _perf_ticks0) / maxf(float(df - _perf_frames0), 1.0)
	_perf_ticks0 = pf
	_perf_frames0 = df
	print("[perf] fps %d | process %.1f ms%s, physics tick %.1f ms x %.1f a frame | draw %d, prim %dk | men %d, hulls %d | physics %d Hz | poses %s | 3D %dx%d | %s" % [
		Engine.get_frames_per_second(), 
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 
		" (work %.1f, paced)" % work if work > 0.0 else "", 
		FramePacer.physics_ms(), steps, 
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), 
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)) / 1000, 
		soldiers.size(), vehicles.size(), Engine.physics_ticks_per_second, 
		"by the frame %d/%d, %.0f us a man" % [frame_posed_n, frame_pose_eligible, 
			frame_pose_cost_us] if frame_posed_n > 0 else "by the tick", 
		roundi(px.x * sc), roundi(px.y * sc), quality.label()])




const LOAD_PROGRESS: = preload("res://scripts/ui/load_progress.gd")

const LOADING_TIPS: = preload("res://scripts/ui/loading_tips.gd")



func _show_loading(text: String) -> CanvasLayer:
	var layer: = CanvasLayer.new()
	layer.name = "Loading"
	layer.layer = 55
	add_child(layer)
	var bg: = ColorRect.new()
	bg.color = Color(0.03, 0.04, 0.06, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var l: = Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 34)
	l.add_theme_color_override("font_color", Color(0.93, 0.95, 0.97))
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.grow_vertical = Control.GROW_DIRECTION_BOTH
	layer.add_child(l)

	LOAD_PROGRESS.dress(layer, l)

	LOADING_TIPS.dress(layer)
	return layer




func _boot_locked() -> void :


	if _log:
		print("[boot] game ready %d ms after launch: %s" % [Time.get_ticks_msec(), _boot_ms])

	_apply_display_mode()
	if _expired():
		_show_expiry_screen()
		return

	if SteamGate.shut(self):
		return


	cfg.graphics = _tester_graphics()


	if hud != null:
		hud.ui_on = false
		hud.text_on = false


	_music_on_level()



	_music().play(false)


	if MenuPicture.enabled:
		MenuPicture.show_on(self)

		_open_tester_menu(true)
		await get_tree().process_frame
	else:



		var loading: = _show_loading("DEFILADE\n\nbuilding the battlefield ...")
		await get_tree().process_frame
		await get_tree().process_frame



		BuildWarm.covered = true
		_start_backdrop()
		BuildWarm.covered = false
		_open_tester_menu()
		await _settle_first_frames()
		loading.queue_free()


	print("[boot] tester menu up %d ms after launch" % Time.get_ticks_msec())
	_check_revoked()
	if _pausetest != "":
		_run_pausetest()






const FIRST_FRAMES: = 3

func _settle_first_frames() -> void :
	var f0: = Engine.get_process_frames()



	await FIGHT_WARM.late_sliced(self)


	ROOM_REAL.warm(self)
	await BuildWarm.settle(self)

	LOAD_PROGRESS.at(&"settle_buildings")
	await BloodWarm.settle(self)
	LOAD_PROGRESS.at(&"settle_blood")
	while Engine.get_process_frames() - f0 < FIRST_FRAMES and is_inside_tree():
		await get_tree().process_frame
	LOAD_PROGRESS.at(&"settle_frames")


	await preload("res://scripts/ui/map_photo.gd").take(self)
	LOAD_PROGRESS.at(&"map_photo")














func _prefetch_fx(style: String = "") -> void :
	if _no_prefetch:
		return
	var st: String = style if style != "" else ExplosionFX.plate_style
	var paths: = PackedStringArray()
	var preset: = ExplosionPreset.load_or_default(EXPLOSION_PRESET)
	if preset != null:
		var lists: Array = [preset.sheet_paths, preset.vehicle_sheet_paths, 
			preset.bomb_sheet_paths]


		if ExplosionFX.plate_mode != ExplosionFX.PlateMode.OLD:
			for l: PackedStringArray in preset.xg_lists():
				var sl: = ExplosionFX.style_paths(l, st, true)

				if FxSheets.tank_small and ExplosionFX.small_plates_on and sl.size() > ExplosionFX.SMALL_PLATES:
					sl = sl.slice(0, ExplosionFX.SMALL_PLATES)
				lists.append(sl)

			if RoomBlast.on and not preset.xg_room_sheet_paths.is_empty():
				lists.append(ExplosionFX.style_paths(preset.xg_room_sheet_paths, st, true))


		if preset.smoke_plates and not ExplosionFX.no_smoke_plates:
			lists.append(ExplosionFX.smoke_paths(preset.smoke_sheet_paths, st))


		if ExplosionFX.plate_mode == ExplosionFX.PlateMode.SOLO and ExplosionFX.only_sheet == "":
			lists = lists.slice(3)
		for list: PackedStringArray in lists:
			for path in list:
				_prefetch_plate(paths, path, "", "", true)
	if TurretPlumeFX.ENABLED and not _no_turret_plume:
		for n in TurretPlumeFX.SHEETS:
			_prefetch_plate(paths, TurretPlumeFX.DIR + n + ".png", n + "_data.png", 
				n + "_flow.png", false)
	if CookoffFX.ENABLED and not _no_cookoff_jet:
		for n in CookoffFX.SHEETS:
			_prefetch_plate(paths, CookoffFX.DIR + n + ".png", n + "_data.png", 
				n + "_flow.png", true)

	if HullDamageFX.enabled:
		_prefetch_one(paths, HullDamageFX.SHEET)
	for path in paths:
		if ResourceLoader.load_threaded_request(path) == OK:
			_prefetching.append(path)






func _prefetch_plate(into: PackedStringArray, path: String, data_default: String, 
		flow_default: String, flow_if_starved: bool) -> void :
	if not ResourceLoader.exists(path):
		return
	_prefetch_one(into, path)
	var meta: = {}
	var meta_path: = path.get_basename() + ".json"
	if FileAccess.file_exists(meta_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
		if parsed is Dictionary:
			meta = parsed
	var dir: = path.get_base_dir() + "/"
	_prefetch_one(into, dir + str(meta.get("data_sheet", data_default)))
	if not flow_if_starved or ExplosionFX._frame_starved(meta):
		_prefetch_one(into, dir + str(meta.get("flow_sheet", flow_default)))


func _prefetch_one(into: PackedStringArray, path: String) -> void :
	if path.ends_with("/") or not ResourceLoader.exists(path):
		return

	path = FxSheets.path(path)
	if into.has(path) or ResourceLoader.has_cached(path):
		return
	into.append(path)





func _boot_preset() -> int:
	if _gfx_set:
		return quality.preset
	if OS.has_feature("tester") or UserArgs.args.has("--lock"):
		return _tester_graphics()
	return cfg.graphics





func _apply_fx_tier() -> void :
	var want: = FxSheets.half_for(quality.preset)
	if want == FxSheets.half:
		return
	print("[fxtier] effect sheets at %s size from this match (%s)" % [
		"half" if want else "full", Quality.PRESET_NAME[clampi(quality.preset, 0, Quality.LEVELS - 1)]])
	FxSheets.half = want
	if _plumes != null:
		_plumes.set_tier()
















static var menu_sheets_off: bool = not UserArgs.args.has("--oldmenusheets")



func _picture_village() -> bool:
	return menu_sheets_off and cfg != null and cfg.backdrop and MenuPicture.enabled



func _release_match_sheets() -> void :

	if _impacts is StrikeMarks:
		(_impacts as StrikeMarks).release()
	StrikeSurface.forget()
	if _strikes != null:
		_strikes.release()
	if _cookoffs != null:
		_cookoffs.release()
	for fx: MuzzleBlastFX in [_muzzle_blasts, _cannon_blasts, _hmg_blasts, _rifle_blasts, _mortar_blasts]:
		if fx != null:
			fx.release()
	if era_fx != null and era_fx.has_method("release"):
		era_fx.release()
	if _collapse_dust_fx != null:
		_collapse_dust_fx.release()
	if _building_fire != null:
		_building_fire.release()


	var blood_mist: = get_node_or_null(^"BloodMist")
	var blood_burst: Variant = blood_mist.get("_burst") if blood_mist != null else null
	if is_instance_valid(blood_burst) and blood_burst is MuzzleBlastFX:
		(blood_burst as MuzzleBlastFX).release()

	var blood_dust: Variant = blood_mist.get("_dust") if blood_mist != null else null
	if is_instance_valid(blood_dust) and blood_dust is MuzzleBlastFX:
		(blood_dust as MuzzleBlastFX).release()
	print("[menusheets] the last match's effect sheets let go behind the menu's picture")


func _release_fx_for_tier(preset: int) -> void :
	var want: = FxSheets.half_for(preset)
	if want == FxSheets.half or get_node_or_null(^"MenuPicture") == null:
		return



	if _explosions != null:
		_explosions.release_sheets()
	if _cookoffs != null:
		_cookoffs.release()
	HullDamageFX.release()
	FxSheets.half = want
	if _plumes != null:
		_plumes.set_tier()
	print("[fxtier] effect sheets let go for %s size" % ("half" if want else "full"))


func _await_prefetch() -> void :


	for path in _prefetching:
		ResourceLoader.load_threaded_get(path)
	_prefetching.clear()




var _boot_ms: = {}
var _boot_us: = 0


func _boot_mark(k: String) -> void :
	var now: = Time.get_ticks_usec()
	_boot_ms[k] = snappedf((now - _boot_us) / 1000.0, 1.0)
	_boot_us = now




func _music() -> MenuMusic:
	if music == null or not is_instance_valid(music):
		music = MenuMusic.new()
		music.name = "MenuMusic"


		music.hold = func() -> bool: return audio != null and audio.gunfire != null and audio.gunfire.loading()
		add_child(music)
	return music






var _mapgen_page_shown: = false


func _open_tester_menu(reveal: = false) -> void :
	tester_menu = TesterMenu.new()
	tester_menu.name = "TesterMenu"
	tester_menu.reveal = reveal
	tester_menu.graphics_preset = clampi(cfg.graphics, TesterMenu.FIRST_PRESET, 
		TesterMenu.LAST_PRESET)
	tester_menu.map_idx = tester_map
	tester_menu.gen_code = tester_gen
	tester_menu.map_size = tester_size
	tester_menu.drones_on = cfg.drones

	tester_menu.fog_idx = (2 if cfg.black_fog else 1) if cfg.rts_fog else 0

	tester_menu.faction_idx = cfg.faction_of(0)
	tester_menu.enemy_idx = cfg.faction_of(1)
	tester_menu.three_sides = cfg.third_side

	tester_menu.set(&"many_sides", int(cfg.page_sides))



	tester_menu.rts_rules = TesterMenu.opening_rules()
	tester_menu.rts_tickets = TesterMenu.tickets_left if TesterMenu.rules_left >= 0 else 0


	tester_menu.ai_general = String(TesterMenu.AI_GENERAL_PICK.chosen)

	tester_menu.ai_supply = int(TesterMenu.AI_SUPPLY.chosen)
	add_child(tester_menu)


	if TesterMenu.demo():
		tester_menu.set_expiry_text("DEMO · %s · © 2026 RBGames" % BuildStamp.label())
	elif EARLY_ACCESS.shown():

		tester_menu.set_expiry_text(EARLY_ACCESS.foot())
		EARLY_ACCESS.say(SteamLink.app_id())
	else:
		tester_menu.set_expiry_text("TEST BUILD — expires %s · %s" % [_expiry_label(), BuildStamp.label()])
	tester_menu.set_graphics_preset(cfg.graphics)
	tester_menu.play_pressed.connect(_on_tester_play)

	tester_menu.tutorial_pressed.connect( func() -> void : preload("res://scripts/modes/first_battle_gate.gd").play_from_menu(self))

	tester_menu.royale_pressed.connect( func() -> void : Royale.play_from_menu(self))
	tester_menu.benchmark_pressed.connect( func() -> void : Benchmark.start(self))
	tester_menu.hunt_pressed.connect( func(h: HuntSlots) -> void : Hunt.play_from_menu(self, h))
	tester_menu.defend_pressed.connect( func(st: DefendSetup) -> void : Defend.play_from_menu(self, st))
	tester_menu.campaign_pressed.connect( func() -> void : TesterCampaign.open(self))
	tester_menu.auto_battle_pressed.connect(_on_tester_auto_battle)
	tester_menu.quit_pressed.connect( func() -> void : get_tree().quit())
	tester_menu.graphics_changed.connect(set_graphics)
	tester_menu.set_fullscreen(display_choice())
	tester_menu.display_toggled.connect(toggle_fullscreen)
	tester_menu.set_aa_mode(quality.aa_mode)
	tester_menu.aa_changed.connect(set_aa)
	tester_menu.set_full_res(quality.full_res)
	tester_menu.res_changed.connect(set_full_res)
	tester_menu.set_cam_speed(cam_speed)
	tester_menu.cam_speed_changed.connect(set_cam_speed)
	tester_menu.set_fps_cap(cfg.fps_cap)
	tester_menu.fps_changed.connect(set_fps_cap)
	tester_menu.set_vsync(quality.vsync)
	tester_menu.vsync_changed.connect(set_vsync)
	tester_menu.set_cleanup(cleanup_idx)
	tester_menu.cleanup_changed.connect(set_cleanup)
	if net_game != null:
		net_game.attach_menu(tester_menu)




	if TesterMenu.DEMO_FRONT.on:
		for sig: StringName in [&"royale_pressed", &"benchmark_pressed", &"hunt_pressed", &"defend_pressed", 
				&"campaign_pressed", &"auto_battle_pressed", &"host_pressed", &"join_requested", &"let_in_requested"]:
			for held: Dictionary in tester_menu.get_signal_connection_list(sig):
				tester_menu.disconnect(sig, held["callable"])

	if MapGenPage.wanted() and not _mapgen_page_shown:
		_mapgen_page_shown = true
		MapGenPage.open(self)

	_music().play()







func _start_backdrop(still: = false) -> void :
	var t0: = Time.get_ticks_msec()
	var c: = MatchConfig.new()
	c.mode = MatchConfig.Mode.SKIRMISH







	c.style = MatchConfig.Style.SNOW
	c.layout = MatchConfig.Layout.TOWNS



	c.backdrop = true
	c.scale_index = 3
	c.teams = 2




	c.map_seed = randi() % 1000000






	var small: = not _fullbackdrop
	if _fullbackdrop:
		c.squads_per_team = randi_range(3, 5)
		c.units_per_squad = randi_range(4, 6)
	else:
		c.squads_per_team = 0 if still else 2
		c.units_per_squad = 4






	_backdrop_team_hulls = [_backdrop_hulls(small), _backdrop_hulls(small)]
	if still:
		var none: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
		_backdrop_team_hulls = [none, none.duplicate()]
	c.bench_hulls = _backdrop_team_hulls[0]

	var hull_total: = 0
	for t in _backdrop_team_hulls:
		var n: = 0
		for v in t:
			n += v
		hull_total = maxi(hull_total, n)
	c.vehicles_per_team = maxi(hull_total, 1)
	c.graphics = clampi(cfg.graphics, TesterMenu.FIRST_PRESET, 
		TesterMenu.LAST_PRESET)
	c.fps_cap = cfg.fps_cap
	c.spectator = true
	c.fog = false
	_menu_backdrop = true



	Arena.town_count_override = 1


	VillagePlan.backdrop = small
	_start_match(c)
	Arena.town_count_override = 0
	VillagePlan.backdrop = false


	print("[backdrop] winter village built in %d ms: %d men, %d hulls" % [
		Time.get_ticks_msec() - t0, soldiers.size(), vehicles.size()])


	BuildingGen.settle_prewarm()





	if arena != null and arena.plan != null and not arena.plan.towns.is_empty():
		_menu_town_centre = arena.plan.towns[0]
	else:
		_menu_town_centre = Vector3.ZERO


	_cam_yaw = DEFAULT_CAM_YAW
	_cam_pivot.position = Vector3(_menu_town_centre.x, 0.0, _menu_town_centre.z)\
	+ Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(_cam_yaw)) * MENU_VIEW_X








	_zoom_to = 68.0
	_cam_zoom = 68.0
	_apply_camera()







func _backdrop_hulls(small: = false) -> Array[int]:




	var out: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0]
	var guns: = [0, 4, 7]
	var carriers: = [1, 5, 6]

	if small:
		var kinds: = guns + carriers
		out[kinds[randi() % kinds.size()]] = 1
		return out



	out[guns[randi() % guns.size()]] += randi_range(1, 2)

	for _i in randi_range(2, 3):
		out[carriers[randi() % carriers.size()]] += 1

	out[3] += randi_range(0, 1)
	if randf() < 0.25:
		out[2] += 1
	return out







var _backdrop_turning: = false

func _next_backdrop_round() -> void :
	var fade: = BackdropFade.of(self)
	fade.set_black(1.0)

	await get_tree().process_frame
	if not _menu_backdrop or not is_inside_tree():
		_backdrop_turning = false
		return
	BuildWarm.covered = true
	_start_backdrop()
	BuildWarm.covered = false
	_backdrop_turning = false
	await _settle_first_frames()
	if is_instance_valid(fade) and not fade.is_queued_for_deletion() and _menu_backdrop:
		fade.reveal()









func _tick_menu_pan(delta: float) -> void :
	if not _menu_backdrop or _cam_pivot == null:
		return
	_menu_pan_t = fmod(_menu_pan_t + delta, MENU_PAN_S)


	var right: = Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(_cam_yaw))
	var k: = sin(TAU * _menu_pan_t / MENU_PAN_S)
	var mid: = _menu_town_centre if _menu_town_centre != Vector3.INF else Vector3.ZERO
	_cam_pivot.position = Vector3(mid.x, 0.0, mid.z)\
	+ right * (MENU_VIEW_X + MENU_PAN_M * k)
	_apply_camera()






func _on_tester_play(map: = -1) -> void :
	if map >= 0:
		tester_map = clampi(map, 0, TesterMenu.MAP_NAME.size() - 1)
	_menu_backdrop = false


	var spectate: = false

	var infantry_on: = false
	if tester_menu != null:
		infantry_on = tester_menu.infantry and tester_map == TesterMenu.Map.NEWMAP
		cfg.drones = tester_menu.drones_on
		cfg.rts_fog = tester_menu.fog_idx > 0
		cfg.black_fog = tester_menu.fog_idx == 2

		tester_size = clampi(tester_menu.map_size, 0, TesterMenu.size_steps(tester_map) - 1)
		tester_gen = tester_menu.gen_code




		cfg.third_side = tester_menu.three_sides and TesterMenu.three_offered()


		var page_many = tester_menu.get(&"many_sides")
		cfg.page_sides = int(page_many) if page_many != null and TesterMenu.three_offered() and MATCH_SEATS.on else 0
		cfg.set_factions(tester_menu.faction_idx, tester_menu.enemy_idx)

		cfg.rts_rules = tester_menu.rts_rules
		cfg.rts_tickets = tester_menu.rts_tickets

		cfg.ai_general = String(tester_menu.ai_general)

		cfg.ai_supply = int(tester_menu.ai_supply)

		spectate = tester_menu.spectate




	if TesterMenu.DEMO_FRONT.on:
		tester_map = TesterMenu.Map.REALEAST
		tester_size = TesterMenu.DEMO_FRONT.size_of(tester_size)
		infantry_on = false
		spectate = false
		cfg.drones = true
		cfg.third_side = false
		cfg.page_sides = 0
		cfg.set_factions(Faction.Kind.BLUE, Faction.Kind.RED)
		cfg.ai_general = TesterMenu.DEMO_FRONT.GENERAL


		if TesterMenu.DEMO_FRONT.settings_held():
			cfg.rts_fog = TesterMenu.DEMO_FRONT.FOG > 0
			cfg.black_fog = TesterMenu.DEMO_FRONT.FOG == 2
			cfg.rts_rules = MatchConfig.RtsRules.LEGACY if RtsConquest.off else MatchConfig.RtsRules.CONQUEST
			cfg.rts_tickets = 0
	if tester_menu != null:
		tester_menu.queue_free()
		tester_menu = null
	if hud != null:
		hud.ui_on = true



	var loading: = _show_loading("building the front -- this takes longer ..."
		if TesterMenu.is_front(tester_map) else ("building the mission ..." if TesterMenu.size_plain(tester_size)
		else "building %s %s mission -- this takes longer ..."
			%["an" if TesterMenu.size_shown(tester_size).to_lower().begins_with("e") else "a", 
				TesterMenu.size_shown(tester_size).to_lower()]))
	await get_tree().process_frame
	await get_tree().process_frame
	var c: = MatchConfig.new()
	c.mode = MatchConfig.Mode.RTS

	c.versus = Net.is_host() and Net.session != null and Net.session.host_versus


	c.spectator = spectate and not c.versus




	var played: = MapPick.configure(c, tester_map, tester_size, tester_gen)
	if tester_map == TesterMenu.Map.NEWMAP:
		tester_gen = played







	c.map_seed = randi() % 1000000
	c.graphics = clampi(cfg.graphics, TesterMenu.FIRST_PRESET, 
		TesterMenu.LAST_PRESET)
	c.fps_cap = cfg.fps_cap
	c.drones = cfg.drones




	c.rts_fog = cfg.rts_fog
	c.black_fog = cfg.black_fog
	c.factions = cfg.factions.duplicate()

	c.third_side = cfg.third_side
	if c.third_side:
		c.teams = 3

	if int(cfg.page_sides) > 3:
		c.factions = [cfg.faction_of(0), cfg.faction_of(1)]
		c.set_seats(int(cfg.page_sides), 1)
	c.rts_rules = cfg.rts_rules
	c.rts_tickets = cfg.rts_tickets
	c.ai_general = cfg.ai_general
	c.ai_supply = cfg.ai_supply

	if infantry_on:
		c.infantry = true
		c.rts_rules = MatchConfig.RtsRules.LEGACY if RtsConquest.off else MatchConfig.RtsRules.CONQUEST



	await LoadSlices.build(self, c)
	await _settle_first_frames()
	loading.queue_free()
	_open_pause_menu()









func _on_tester_auto_battle(spectate: bool) -> void :
	var setup: AutoBattle = tester_menu.auto_page.battle\
	if tester_menu != null and tester_menu.auto_page != null else AutoBattle.load_saved()
	if not setup.can_start():
		return
	_menu_backdrop = false
	if tester_menu != null:
		tester_menu.queue_free()
		tester_menu = null
	if hud != null:
		hud.ui_on = true
	var loading: = _show_loading("building the battlefield ...")
	await get_tree().process_frame
	await get_tree().process_frame
	var c: = setup.config(spectate, Net.is_host() and Net.session != null
		and Net.session.host_versus)

	SandboxGoals.mark_mine(c)

	c.map_seed = randi() % 1000000
	c.graphics = clampi(cfg.graphics, TesterMenu.FIRST_PRESET, TesterMenu.LAST_PRESET)
	c.fps_cap = cfg.fps_cap



	await LoadSlices.build(self, c)
	await _settle_first_frames()
	loading.queue_free()
	_open_pause_menu()




func new_auto_battle() -> void :
	if not locked:
		leave_match()
		return
	_quit_to_tester_menu()
	if tester_menu != null:
		tester_menu.open_auto()





func _open_pause_menu() -> void :
	if pause_menu != null and is_instance_valid(pause_menu):
		pause_menu.queue_free()
	pause_menu = PauseMenu.new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	pause_menu.set_graphics_preset(cfg.graphics)
	pause_menu.set_fullscreen(display_choice())

	pause_menu.opened.connect( func() -> void :
		if Net.role == Net.Role.OFF:
			get_tree().paused = true)


	pause_menu.closed.connect( func() -> void :
		get_tree().paused = (Net.is_host() and NetPause.holds()) or TacticalPause.held_on(self))


	pause_menu.pause_all_pressed.connect( func() -> void :
		NetPause.ask_local(self, not NetPause.holds())
		pause_menu.close())
	pause_menu.opened.connect( func() -> void :
		pause_menu.set_pause_all(NetPause.offered(self) or NetPause.holds(), NetPause.holds(), NetPause.mine_left()))
	pause_menu.graphics_changed.connect(set_graphics)
	pause_menu.display_toggled.connect(toggle_fullscreen)
	pause_menu.set_aa_mode(quality.aa_mode)
	pause_menu.aa_changed.connect(set_aa)
	pause_menu.set_full_res(quality.full_res)
	pause_menu.res_changed.connect(set_full_res)
	pause_menu.set_cam_speed(cam_speed)
	pause_menu.cam_speed_changed.connect(set_cam_speed)
	pause_menu.set_fps_cap(cfg.fps_cap)
	pause_menu.fps_changed.connect(set_fps_cap)
	pause_menu.set_vsync(quality.vsync)
	pause_menu.vsync_changed.connect(set_vsync)
	pause_menu.set_cleanup(cleanup_idx)
	pause_menu.cleanup_changed.connect(set_cleanup)
	pause_menu.quit_pressed.connect(_quit_to_tester_menu)

	pause_menu.lab_pressed.connect( func() -> void :
		pause_menu.close()
		PerfLab.open_in(self))




	pause_menu.forfeit_pressed.connect(forfeit_match)
	pause_menu.end_battle_pressed.connect(end_battle)
	pause_menu.opened.connect( func() -> void :
		pause_menu.set_forfeit_available(can_forfeit() or can_end_battle(), 
			can_end_battle()))

	if perf_overlay != null:
		perf_overlay.set_top(PauseMenu.ICON_INSET + PauseMenu.ICON_SIZE + 8.0)






func _quit_to_tester_menu() -> void :


	SentryReport.building = true

	PlayerColour.picked = {}

	NetPause.drop()
	if net_game != null:
		net_game.lobby_cancel()


	if Net.puppet():
		if net_game != null:
			net_game.left_match()
		Net.session.stop("%s left the match." % Net.session.my_name)
	if pause_menu != null:
		pause_menu.queue_free()
		pause_menu = null
	if perf_overlay != null:
		perf_overlay.set_top(8.0)

	_end_intro()
	get_tree().paused = false
	if hud != null:
		hud.ui_on = false
		hud.text_on = false


	if MenuPicture.enabled:
		MenuPicture.show_on(self)
	_start_backdrop(MenuPicture.enabled)
	_open_tester_menu()





func restart_match() -> void :
	get_tree().paused = false
	_end_intro()
	var again: = cfg
	if locked:
		var loading: = _show_loading("building the mission ...")
		await get_tree().process_frame
		await get_tree().process_frame



		await LoadSlices.build(self, again)
		await _settle_first_frames()
		loading.queue_free()
		_open_pause_menu()
	else:
		_start_match(again)




func leave_match() -> void :
	if locked:
		_quit_to_tester_menu()
	elif menu != null:
		get_tree().paused = true
		_menu_in_match = true
		menu.open(true)








func _run_pausetest() -> void :
	DirAccess.make_dir_recursive_absolute(_pausetest)
	var tree: = get_tree()
	var fails: Array[String] = []
	var shot: = func(n: String) -> void :
		get_viewport().get_texture().get_image().save_png(_pausetest.path_join(n + ".png"))

	var picture_up: = func() -> bool:
		return get_node_or_null(^"MenuPicture") != null and tree.root.disable_3d
	await tree.create_timer(3.0).timeout
	shot.call("0_launch_menu")
	if MenuPicture.enabled and not picture_up.call():
		fails.append("no picture behind the menu at launch")
	_on_tester_play()


	var waited: = 0.0
	while pause_menu == null and waited < 90.0:
		await tree.create_timer(0.5).timeout
		waited += 0.5
	await tree.create_timer(2.0).timeout
	print("[pausetest] the match up %.1f s after PLAY" % waited)
	if pause_menu == null:
		fails.append("no pause menu in the match")
		print("[pausetest] FAIL: %s" % ", ".join(fails))
		tree.quit(1)
		return
	var start: = cfg.graphics
	shot.call("1_match")
	pause_menu.open()
	await tree.create_timer(1.0).timeout
	if not tree.paused:
		fails.append("opening did not pause")
	shot.call("2_paused")
	pause_menu._nudge_graphics(-2)
	await tree.create_timer(1.0).timeout
	var want: = clampi(start - 2, TesterMenu.FIRST_PRESET, TesterMenu.LAST_PRESET)
	if quality.preset != want:
		fails.append("graphics %d, wanted %d" % [quality.preset, want])
	shot.call("3_graphics_down")

	pause_menu.set_graphics_preset(start)
	set_graphics(start)
	pause_menu.close()
	await tree.create_timer(0.5).timeout
	if tree.paused:
		fails.append("closing did not unpause")
	pause_menu.open()
	pause_menu.quit_pressed.emit()
	await tree.create_timer(4.0).timeout
	if tester_menu == null or pause_menu != null or command != null or supply != null\
	or tree.paused or not _menu_backdrop:
		fails.append("quit did not return to the front end cleanly (menu=%s pause=%s command=%s supply=%s paused=%s)"
			%[tester_menu != null, pause_menu != null, command != null, 
				supply != null, tree.paused])
	shot.call("4_main_menu")


	if MenuPicture.enabled:
		if not picture_up.call():
			fails.append("no picture behind the menu after QUIT")
		if not soldiers.is_empty():
			fails.append("%d men behind the menu's picture" % soldiers.size())
		_on_tester_play()
		await tree.create_timer(6.0).timeout
		if picture_up.call() or tree.root.disable_3d or command == null:
			fails.append("PLAY again did not leave the picture (picture=%s 3d_off=%s command=%s)"
				%[get_node_or_null(^"MenuPicture") != null, tree.root.disable_3d, 
					command != null])
		shot.call("5_play_again")
	print("[pausetest] %s%s" % ["PASS" if fails.is_empty() else "FAIL: ", 
		", ".join(fails)])
	tree.quit(0 if fails.is_empty() else 1)





func set_graphics(preset: int) -> void :

	SentryReport.preset_switch_ms = Time.get_ticks_msec()

	cfg.graphics = CardMemory.fit(clampi(preset, 0, Quality.LEVELS - 1))
	quality.preset = cfg.graphics
	quality.apply(get_viewport())
	_apply_fx_quality()
	_apply_render_overrides()

	_release_fx_for_tier(cfg.graphics)
	if locked:
		_tester_save_graphics(cfg.graphics)

	SentryReport.set_preset(cfg.graphics)






func set_aa(mode: int) -> void :
	quality.aa_mode = clampi(mode, -1, Quality.AA_NAME.size() - 1)
	quality.apply(get_viewport())
	_apply_render_overrides()
	_save_display_pref("graphics", "aa", Quality.aa_name(quality.aa_mode))



func set_cam_speed(s: float) -> void :
	cam_speed = clampf(s, 0.25, 4.0)
	_save_display_pref("controls", "cam_speed", cam_speed)




func set_full_res(on: bool) -> void :
	quality.full_res = on
	quality.apply(get_viewport())
	_apply_render_overrides()
	_save_display_pref("graphics", "res", "full" if on else "auto")








func set_fps_cap(cap: int) -> void :
	cfg.fps_cap = maxi(cap, 0)
	quality.fps_cap = cfg.fps_cap
	quality.apply(get_viewport())
	_apply_render_overrides()
	_fps_pref = cfg.fps_cap
	_save_display_pref("display", "fps", cfg.fps_cap)



func set_vsync(on: bool) -> void :


	if PlayLog.on and on != bool(quality.vsync):
		PlayLog.note("MENU", "VSYNC %s" % ("on" if on else "off"))
	cfg.vsync = on
	quality.vsync = on

	VSYNC_GUARD.turned(self, on)
	quality.apply(get_viewport())
	_apply_render_overrides()
	_vsync_pref = int(on)
	_save_display_pref("display", "vsync", on)






func set_cleanup(idx: int) -> void :
	cleanup_idx = clampi(idx, 0, CLEANUP_NAME.size() - 1)
	_save_display_pref("world", "cleanup", CLEANUP_NAME[cleanup_idx])














var unit_markers: int = UnitBadge.Markers.OFF if UserArgs.args.has("--oldunitmarks")\
else UnitBadge.Markers.ALL

func set_unit_markers(idx: int) -> void :
	unit_markers = clampi(idx, 0, UnitBadge.MARKER_NAME.size() - 1)
	_save_display_pref("ui", "markers" if UserArgs.args.has("--oldunitmarks") else "marks", 
		UnitBadge.MARKER_NAME[unit_markers])







var unit_marks_opacity: = 0.8

func marks_opacity() -> float:
	return unit_marks_opacity


func set_marks_opacity(v: float) -> void :
	unit_marks_opacity = clampf(v, 0.0, 1.0)
	_save_display_pref("ui", "marks_opacity", roundi(unit_marks_opacity * 100.0))






func speech_bubbles() -> bool:
	return SpeechBubbles.enabled


func set_speech_bubbles(on: bool) -> void :
	SpeechBubbles.enabled = on
	_save_display_pref("ui", "bubbles", "ON" if on else "OFF")





















var soldier_ui: = not UserArgs.args.has("--nosoldierui")

func set_soldier_ui(on: bool) -> void :
	soldier_ui = on
	_save_display_pref("ui", "soldierui", "ON" if on else "OFF")


	for m in [pause_menu, tester_menu]:
		if m != null and is_instance_valid(m) and m.has_method("set_soldier_ui"):
			m.set_soldier_ui(on)







func blood_on() -> bool:
	return Blood.enabled


func set_blood(on: bool) -> void :
	Blood.set_enabled(on, self)
	_save_display_pref("world", "blood", "ON" if on else "OFF")












var water_reflect: = -1 if not UserArgs.args.has("--noreflections") else 0

func water_reflections() -> bool:
	if water_reflect >= 0:
		return water_reflect == 1
	return quality.water_refract()


func set_water_reflections(on: bool) -> void :
	water_reflect = 1 if on else 0
	if arena != null and is_instance_valid(arena) and arena.water != null:
		arena.water.set_quality(quality.water_detail(), water_reflections())
	_save_display_pref("graphics", "reflections", "ON" if on else "OFF")











func voice_level() -> float:
	return RadioRig.level


func set_voice_level(v: float) -> void :
	RadioRig.set_level(v)
	if radio != null:
		radio.preview()
	_save_display_pref("audio", "radio", roundi(RadioRig.level * 100.0))











var show_fps: = false


const FPS_OFF_ONCE: = "fps_off_1111"



var reports_on: = true
var reports_name: = ""


var reports_asked: = false






func _fps_line_on() -> bool:
	if not show_fps:
		return false

	if UserArgs.args.has("--fpsline"):
		return true
	if _noui or _shot_dir != "":
		return false
	return not OS.get_cmdline_args().has("--script")

func set_show_fps(on: bool) -> void :
	show_fps = on
	if perf_overlay != null:
		perf_overlay.set_always(_fps_line_on())
	_save_display_pref("ui", "showfps", "ON" if on else "OFF")

	_save_display_pref("ui", FPS_OFF_ONCE, true)




func set_reports(on: bool) -> void :
	reports_on = on
	_save_display_pref("reports", "on", on)
	SentryReport.set_enabled(on)



var save_every_report: = false


func set_save_every_report(on: bool) -> void :
	save_every_report = on
	PlayLog.save_every = on
	_save_display_pref("reports", "save_every", on)









const RECORD_REPLAYS_DEFAULT: = false
var record_replays: = RECORD_REPLAYS_DEFAULT


func set_record_replays(on: bool) -> void :
	record_replays = on
	if not UserArgs.args.has("--replaysolo"):
		ReplayRec.wanted = on and _replays_on_here()
	_save_display_pref("replays", "record", on)




func _replays_on_here() -> bool:
	if not ReplayRec.allowed or ReplayRec.off_flag or _gfx_set or _noui or _shot_dir != "":
		return false
	return not OS.get_cmdline_args().has("--script") and DisplayServer.get_name() != "headless"


func set_reports_name(name: String) -> void :
	reports_name = name.strip_edges().left(40)
	_save_display_pref("reports", "name", reports_name)
	SentryReport.set_tester(reports_name)


func set_reports_asked() -> void :
	reports_asked = true
	_save_display_pref("reports", "asked", true)













func master_level() -> float:
	return SoundLevels.master


func effects_level() -> float:
	return SoundLevels.effects


func music_level() -> float:
	return SoundLevels.music


func set_master_level(v: float) -> void :
	SoundLevels.set_master(v)
	_save_display_pref("audio", "master", roundi(SoundLevels.master * 100.0))


func set_effects_level(v: float) -> void :
	SoundLevels.set_effects(v)
	_save_display_pref("audio", "effects", roundi(SoundLevels.effects * 100.0))





const HQ_VOICE_ROW: = preload("res://scripts/fx/hq_voice.gd")


func set_hq_level(v: float) -> void :
	SoundLevels.set_hq(v)
	HQ_VOICE_ROW.preview(self)
	_save_display_pref("audio", "hq", roundi(SoundLevels.hq * 100.0))




func set_shouts_level(v: float) -> void :
	SoundLevels.set_shouts(v)
	if shouts != null and is_instance_valid(shouts):
		shouts.preview()
	_save_display_pref("audio", "shouts", roundi(SoundLevels.shouts * 100.0))


func set_music_level(v: float) -> void :
	var was_on: = MenuMusic.enabled
	SoundLevels.set_music(v)
	_music_on_level()
	if music != null and is_instance_valid(music):
		if MenuMusic.enabled:


			if not was_on and tester_menu != null and is_instance_valid(tester_menu):
				music.play()
			music.reduck()
		else:

			music.stop(true)
	_save_display_pref("audio", "music", roundi(SoundLevels.music * 100.0))



func _music_on_level() -> void :
	MenuMusic.enabled = SoundLevels.music > 0.0 and not UserArgs.args.has("--nomusic")



var _vsync_flag: = false



var _fps_pref: = 60
var _vsync_pref: = 1






func _load_display_prefs() -> void :
	var prefs: = ConfigFile.new()
	var found: = PlainVar.load_config(prefs, DISPLAY_PREFS) == OK



	if not OS.get_cmdline_args().has("--script"):
		var old: = ConfigFile.new()
		SoundLevels.read(prefs, old if PlainVar.load_config(old, TESTER_PREFS) == OK else null)

	record_replays = bool(prefs.get_value("replays", "record", RECORD_REPLAYS_DEFAULT))
	if not UserArgs.args.has("--replaysolo"):
		ReplayRec.wanted = record_replays and _replays_on_here()
	if not found:
		return
	reports_on = bool(prefs.get_value("reports", "on", true))
	save_every_report = bool(prefs.get_value("reports", "save_every", false))
	PlayLog.save_every = save_every_report
	reports_name = String(prefs.get_value("reports", "name", ""))
	reports_asked = bool(prefs.get_value("reports", "asked", false))
	if not _gfx_set:
		quality.aa_mode = Quality.aa_from_name(
			String(prefs.get_value("graphics", "aa", Quality.AA_AUTO)))
		quality.full_res = String(prefs.get_value("graphics", "res", "auto")) == "full"
		cam_speed = clampf(float(prefs.get_value("controls", "cam_speed", 1.0)), 0.25, 4.0)
		var mk: = UnitBadge.MARKER_NAME.find(
			String(prefs.get_value("ui", "markers" if UserArgs.args.has("--oldunitmarks") else "marks", "")))
		if mk >= 0:
			unit_markers = mk
		if prefs.has_section_key("ui", "marks_opacity"):
			unit_marks_opacity = clampf(float(prefs.get_value("ui", "marks_opacity", 80)) / 100.0, 0.0, 1.0)
		if prefs.has_section_key("ui", "bubbles") and not UserArgs.args.has("--nobubbles"):
			SpeechBubbles.enabled = String(prefs.get_value("ui", "bubbles", "ON")) != "OFF"
		if prefs.has_section_key("ui", "soldierui")\
		and not UserArgs.args.has("--nosoldierui"):
			soldier_ui = String(prefs.get_value("ui", "soldierui", "ON")) != "OFF"
		if prefs.has_section_key("world", "blood") and not UserArgs.args.has("--noblood"):
			Blood.enabled = String(prefs.get_value("world", "blood", "ON")) != "OFF"
		if prefs.has_section_key("graphics", "reflections")\
		and not UserArgs.args.has("--noreflections"):
			water_reflect = 0 if String(prefs.get_value("graphics", "reflections", 
				"ON")) == "OFF" else 1




		var fps: = int(prefs.get_value("display", "fps", -1))
		if fps >= 0:
			cfg.fps_cap = fps
			quality.fps_cap = fps
			_fps_pref = fps
		if not _vsync_flag and prefs.has_section_key("display", "vsync"):
			cfg.vsync = bool(prefs.get_value("display", "vsync", true))
			quality.vsync = cfg.vsync
			_vsync_pref = int(cfg.vsync)

			VSYNC_GUARD.turned(self, cfg.vsync)
	var c: = CLEANUP_NAME.find(String(prefs.get_value("world", "cleanup", "")))
	if c >= 0:
		cleanup_idx = c


	if prefs.has_section_key("audio", "radio"):
		RadioRig.set_level(float(prefs.get_value("audio", "radio", 75)) / 100.0)
	elif prefs.has_section_key("audio", "voice"):
		RadioRig.set_level(float(prefs.get_value("audio", "voice", 75)) / 100.0)

	if prefs.has_section_key("ui", "showfps"):
		show_fps = String(prefs.get_value("ui", "showfps", "ON")) != "OFF"




	if not bool(prefs.get_value("ui", FPS_OFF_ONCE, false)):
		show_fps = false
		_save_display_pref("ui", "showfps", "OFF")
		_save_display_pref("ui", FPS_OFF_ONCE, true)


func _save_display_pref(section: String, key: String, value: Variant) -> void :
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, DISPLAY_PREFS)
	prefs.set_value(section, key, value)
	prefs.save(DISPLAY_PREFS)







const TESTER_PREFS: = "user://tester.cfg"








func _tester_graphics() -> int:


	return CardMemory.fit(_tester_graphics_asked())



func _tester_graphics_asked() -> int:
	var prefs: = ConfigFile.new()
	if PlainVar.load_config(prefs, TESTER_PREFS) == OK:
		var i: = Quality.PRESET_NAME.find(String(prefs.get_value("graphics", "preset", "")))
		if i >= 0:
			return clampi(i, TesterMenu.FIRST_PRESET, TesterMenu.LAST_PRESET)
	var m: = Quality.machine_default()
	if m >= 0:
		return clampi(m, TesterMenu.FIRST_PRESET, TesterMenu.LAST_PRESET)
	return clampi(cfg.graphics, TesterMenu.FIRST_PRESET, TesterMenu.LAST_PRESET)


func _tester_save_graphics(preset: int) -> void :
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, TESTER_PREFS)
	prefs.set_value("graphics", "preset", 
		Quality.PRESET_NAME[clampi(preset, 0, Quality.LEVELS - 1)])
	prefs.save(TESTER_PREFS)







func _show_expiry_screen(withdrawn: = false) -> void :
	var layer: = CanvasLayer.new()
	layer.name = "Expired"
	layer.layer = 60
	add_child(layer)
	var bg: = ColorRect.new()
	bg.color = Color(0.04, 0.05, 0.07, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var box: = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	bg.add_child(box)
	var t: = Label.new()
	t.text = "This test build has been withdrawn." if withdrawn\
	else "This test build has expired."
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 34)
	t.add_theme_color_override("font_color", Color(0.93, 0.95, 0.97))
	box.add_child(t)
	var s: = Label.new()
	s.text = ("The developer has closed this copy of the test.\n"
		+ "Please contact them if you need a new build.") if withdrawn\
		else ("It stopped working on %s.\nPlease contact the developer for a new build."
		%_expiry_label())
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_theme_font_size_override("font_size", 18)
	s.add_theme_color_override("font_color", Color(0.62, 0.67, 0.73))
	box.add_child(s)
	var q: = Label.new()
	q.text = "press any key to quit"
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q.add_theme_font_size_override("font_size", 15)
	q.add_theme_color_override("font_color", Color(0.45, 0.49, 0.55))
	box.add_child(q)


















func _check_revoked() -> void :

	if OS.has_feature("demo"):
		return

	if EARLY_ACCESS.build():
		return
	var url: = BuildStamp.REVOKE_URL
	if not UserArgs.sealed():
		url = OS.get_environment("DEFILADE_REVOKE_URL")
	if url == "":
		return
	var req: = HTTPRequest.new()
	req.name = "RevokeCheck"
	req.timeout = 8.0
	add_child(req)
	req.request_completed.connect(_on_revoke_answer.bind(req))
	if req.request(url) != OK:
		req.queue_free()


func _on_revoke_answer(result: int, code: int, _headers: PackedStringArray, 
		body: PackedByteArray, req: HTTPRequest) -> void :
	req.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		return


	var json: = JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		return
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return
	var listed: Variant = (parsed as Dictionary).get("revoked", null)
	if not (listed is Array):
		return
	var mine: Array[String] = []
	for m in [BuildStamp.tag(), BuildStamp.VERSION, BuildStamp.BATCH, "*"]:
		if m != "":
			mine.append(m)
	for item in (listed as Array):
		if str(item) in mine:
			print("[revoke] this build (%s) has been withdrawn" % BuildStamp.label())
			if tester_menu != null:
				tester_menu.visible = false
			_show_expiry_screen(true)
			return
	if _log:
		print("[revoke] not withdrawn (%d listed)" % (listed as Array).size())





func _build_world() -> void :




	Shell.prewarm_resources()
	Rocket.prewarm_resources()
	Grenade.prewarm_resources()


	LorryFar.prewarm()

	if LoadSlices.active:
		await CampaignBuild.point(&"prewarm_rounds")


	SamMissile.prewarm_resources()
	SmokeRibbon.prewarm_resources()
	HeliFlares.prewarm_resources()
	IllumFlare.prewarm_resources()
	AirburstFX.prewarm_resources()
	if LoadSlices.active:
		await CampaignBuild.point(&"prewarm_air")

	AmmoCrate.prewarm_resources()
	if LoadSlices.active:
		await CampaignBuild.point(&"prewarm_crate")


	if cfg != null and cfg.mode == MatchConfig.Mode.RTS and not cfg.backdrop:
		SiloVisual.prewarm_resources(KitVisual.style_of(self))


	preload("res://scripts/world/camo_net.gd").prewarm()
	if LoadSlices.active:
		await CampaignBuild.point(&"prewarm_nets")


	if BUNKER_SCRIPT.enabled and (cfg == null or not cfg.backdrop):



		var bunker_held: Array = []
		if LoadSlices.slicing() and BuildWarm.sliced_on:
			bunker_held = await LoadSlices.load_side_by_side(PackedStringArray([BUNKER_SCRIPT.MODEL]))
		BUNKER_SCRIPT.prewarm()
		bunker_held.clear()
	if LoadSlices.active:
		await CampaignBuild.point(&"prewarm_bunker")




	Ragdoll.reset()


	BODY_FALL.reset()
	BODY_RIG.reset()

	IdleLife.reset()
	HurtLife.reset()
	Soldier.SCOOT_BODY.reset()


	if melee != null:
		melee.clear()

	if surrender != null:
		surrender.clear()
	if interrogation != null:
		interrogation.clear()
	if squad_talk != null:
		squad_talk.clear()



	for ns in NukeStrike.live.duplicate():
		if is_instance_valid(ns):
			(ns as NukeStrike).done = true
			(ns as Node).queue_free()
	NukeStrike.live.clear()
	_nuke_rumble.clear()


	_cam_jolt.reset()
	if camera != null:
		camera.h_offset = 0.0
		camera.v_offset = 0.0

	_glare_reset()
	_log_queue.clear()
	_nuke_cam = false
	_nuke_cam_back = false



	if _unit_cam != null and is_instance_valid(_unit_cam):
		_unit_cam.stop()








	OLD_WORKS.release(self)


	set_view_below(false)




	if CampaignBuild.dive and snowfall != null and is_instance_valid(snowfall):
		_kept_snowfall = snowfall
		snowfall = null


	if CampaignBuild.slicing:
		await CampaignBuild.take_down_world([arena, trench], [conquest, trench_mode, command, operation, fog, 
			shroud, roof_view, snowfall, supply, rts_commander, collapse_fx, helipad, tunnels, 
			walls, trench, arena, cover, map])
	for n in [arena, cover, map, conquest, trench, walls, trench_mode, command, 
			operation, fog, shroud, roof_view, snowfall, supply, rts_commander, 
			collapse_fx, helipad, tunnels]:
		if n != null:
			n.queue_free()
	helipad = null
	conquest = null
	trench = null
	tunnels = null
	walls = null
	trench_mode = null
	command = null
	operation = null
	fog = null
	shroud = null
	roof_view = null
	collapse_fx = null
	_failing.clear()
	snowfall = null
	supply = null
	rts_commander = null
	if CampaignBuild.timing:
		await CampaignBuild.point(&"world_free")

	arena = Arena.new()
	arena.name = "Arena"

	arena.bare_country = cfg.backdrop and not _no_bare_country

	arena.edge_spawns = cfg.is_rts_like() and not _no_edge_spawn
	add_child(arena)



	var density: = 1.0


	var clump: = 0.0
	if cfg.mode == MatchConfig.Mode.TRENCHES:
		density = 0.3
		clump = 1.0
	elif cfg.mode == MatchConfig.Mode.SIEGE:






		density = 0.34
		clump = 1.0
	elif cfg.mode == MatchConfig.Mode.OPERATION:
		density = 0.62
	elif cfg.is_rts_like():





		density = 0.44





	StructureMat.winter = cfg.style == MatchConfig.Style.SNOW




	Game.winter = cfg.style == MatchConfig.Style.SNOW

	Game.grass = cfg.style == MatchConfig.Style.GRASS

	VehicleSkin.set_style(cfg.style)


	TankFoliage.set_style(cfg.style)
	TankFoliage.set_quality(quality.foliage_detail(), quality.foliage_shadow())


	TerrainProps.near_quality = quality.near_trees()
	StructureMat.clear_cache()




	if cfg.is_city():
		density = 0.22

	if _map_seed_flag >= 0 and campaign == null:
		cfg.map_seed = _map_seed_flag

	RoyaleMap.apply(cfg)

	SandboxGround.apply(self, cfg)
	FrontStage.apply(self, cfg)
	var t_arena: = Time.get_ticks_usec()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"world_head")
	await arena.build(cfg.map_seed, cfg.scale_m(), cfg.teams, maxi(cfg.flag_count(), 3), 
		cfg.style, density, cfg.building_rate(), clump, cfg.is_city(), 
		cfg.town_scale_m(), cfg.is_rivers(), cfg.is_farmland(), cfg.is_village(), 
		cfg.is_villages())

	GenRuins.scar(self)

	if _log:
		var phases: Array = arena.build_ms.keys()
		phases.sort_custom( func(a, b) -> bool:
			return float(arena.build_ms[a]) > float(arena.build_ms[b]))
		var parts: = PackedStringArray()
		for k in phases:
			if float(arena.build_ms[k]) >= 1.0:
				parts.append("%s=%.0f" % [k, float(arena.build_ms[k])])
		print("[build] arena %.0f ms (%.0f m half-extent): %s"
			%[(Time.get_ticks_usec() - t_arena) / 1000.0, arena.half, " ".join(parts)])



	if arena.water != null:
		arena.water.show_parts( not _no_water_surface, not _no_water)
		arena.water.debug_depth = _water_depth_debug
		arena.water.set_quality(quality.water_detail(), water_reflections())




		_push_water_sun()



	for b in arena.bridges:
		b.game = self

	if arena.tracks != null:
		arena.tracks.set_pit_detail(quality.pit_detail())
	_apply_style_light(cfg.style)


	if cfg.is_villages() or (DesertMap.on and not UserArgs.args.has("--olddesertlook")):
		_apply_villages_light(cfg.style)

	NightLight.after_style(self)


	if arena.far != null and _env != null:
		arena.far.set_haze(_env.background_color)
	_push_water_sun()



	if _explosion_preset != null:
		_explosion_preset.shadow_spin = ExplosionPreset.style_shadow_spin(cfg.style)



		_explosion_preset.xg_dark_lift = _xg_dark_lift_pin if _xg_dark_lift_pin >= 0.0\
		else ExplosionPreset.style_xg_dark_lift(cfg.style)





		_explosion_preset.ground_dust_color = ExplosionPreset.style_ground_dust(cfg.style)
		_explosion_preset.ground_shadow_shade = \
		ExplosionPreset.style_ground_shadow_shade(cfg.style)
		for key: String in _xg_offs:
			_explosion_preset.set(key, _xg_offs[key])



		if LoadSlices.active:
			await CampaignBuild.point(&"style_light")

		if _explosions != null and not (_picture_village() and _explosions.plate_style != ""):
			_explosions.set_plate_style(ExplosionPreset.style_plate_variant(cfg.style))


			print("[smokeplates] %s" % _explosions.smoke_summary())
			if LoadSlices.active:
				await CampaignBuild.point(&"style_plates")


	if _strikes != null and not _picture_village():
		_strikes.set_style(ExplosionPreset.style_plate_variant(cfg.style))

		if _impacts is StrikeMarks:
			(_impacts as StrikeMarks).set_style(ExplosionPreset.style_plate_variant(cfg.style))
		_strikes.water = arena.water if arena != null else null

		_strikes.set_shadow_shade(ExplosionPreset.style_ground_shadow_shade(cfg.style))



	if LoadSlices.active:
		await CampaignBuild.point(&"style_strikes")
	if _cookoffs != null and not _picture_village():
		_cookoffs.set_style(ExplosionPreset.style_plate_variant(cfg.style))
	if LoadSlices.active:
		await CampaignBuild.point(&"style_cookoff")

	HullDamageFX.prepare()
	if LoadSlices.active:
		await CampaignBuild.point(&"style_hull")

	if _mortar_blasts != null and _explosions != null:
		_mortar_blasts.map_sun = _explosions.ground_sun
	for fx: MuzzleBlastFX in [_muzzle_blasts, _cannon_blasts, _hmg_blasts, _rifle_blasts, 
			_mortar_blasts]:
		if fx != null and not _picture_village():
			fx.set_style(MuzzleBlastFX.style_name(cfg.style))
			print("[muzzle] %s" % fx.summary())
			if LoadSlices.active:
				await CampaignBuild.point(&"style_muzzle")

	if era_fx != null and era_fx.take != null and not _picture_village():
		if _explosions != null:
			era_fx.set_sun(_explosions.ground_sun)
		era_fx.set_style(MuzzleBlastFX.style_name(cfg.style))
		print("[era] %s" % era_fx.summary())

	if _collapse_dust_fx != null and not _picture_village():

		_collapse_dust_fx.map_sun = _explosions.ground_sun if _explosions != null else Vector3.ZERO




		_collapse_dust_fx.set_style(ExplosionPreset.style_plate_variant(cfg.style))
		print("[collapsedust] %s" % _collapse_dust_fx.summary())


	if _building_fire != null and not _picture_village():
		_building_fire.set_style(ExplosionPreset.style_plate_variant(cfg.style))
		print("[buildingfire] %s" % _building_fire.summary())

	if _picture_village():
		_release_match_sheets()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"style")
	MatchSheets.close(self)

	cover = CoverSystem.new()
	cover.name = "Cover"
	add_child(cover)

	map = TacticalMap.new()
	map.name = "Map"
	add_child(map)

	map.box_index = arena

	map.water_detours = arena != null and arena.water != null


	map.idle_weights = TacticalMap.idle_push_on

	trench = TrenchNet.new()
	trench.name = "Trench"
	add_child(trench)
	trench.setup(self, arena.half)




	if arena.water != null:
		trench.holes = arena.water.deck_holes()







	helipad = Helipad.new()
	helipad.name = "Helipads"
	add_child(helipad)




	walls = WallNet.new()
	walls.name = "Walls"
	add_child(walls)
	walls.setup(self, trench)


	TunnelNet.set_river(arena.water if arena != null else null)


	if TunnelNet.enabled:
		tunnels = TunnelNet.new()
		tunnels.name = "Tunnels"
		add_child(tunnels)
		tunnels.setup(self, trench)

	if CampaignBuild.timing:
		await CampaignBuild.point(&"nets")
	_place_front_defences()

	if campaign != null and arena != null and arena.plan != null and arena.plan.farm is OneMapPlan:
		Airfield.build(self, (arena.plan.farm as OneMapPlan).airfield_sites)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"defences")


	if campaign != null:
		campaign.lay_works()
		if CampaignBuild.timing:
			await CampaignBuild.point(&"works")
	if _dig_at != Vector3.INF:
		_stage_dig_at(_dig_at)
	if _paint_at != Vector3.INF:
		_stage_paint_at(_paint_at)




	if not CampaignBuild.skip_world_rebuild and not OneRebuild.defer(self):
		await rebuild_terrain()


	rats = null
	if TRENCH_RATS.enabled and arena.runs != null:
		rats = TRENCH_RATS.new()
		rats.name = "Rats"
		trench.add_child(rats)
		rats.setup(self, arena.runs, cfg.map_seed)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"rats")

	if not _zoom_set:
		_cam_zoom = clampf(arena.half * 1.6, 14.0, OPEN_ZOOM_MAX * ScreenFill.zoom_cap(get_viewport()))
	_zoom_to = _cam_zoom
	_pan_vel = Vector3.ZERO
	_apply_camera()

	_build_view_layers()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"view")






	if sandbox != null:
		sandbox.apply()

















func _build_view_layers() -> void :







	roof_view = RoofView.new()
	roof_view.name = "RoofView"
	add_child(roof_view)
	roof_view.setup(self)





	collapse_fx = CollapseFX.new()
	collapse_fx.name = "CollapseFX"
	add_child(collapse_fx)


	BlastDebris.of(self)



	var kept: = _kept_snowfall
	_kept_snowfall = null
	if kept != null and is_instance_valid(kept) and (cfg.style != MatchConfig.Style.SNOW
			or _nosnowfall):
		kept.queue_free()
		kept = null
	if kept != null and is_instance_valid(kept):
		snowfall = kept
		snowfall.take_wind()
		snowfall.follow(_cam_pivot.position, _cam_zoom)


		snowfall.set_tint(NightLight.flake_k())
	elif cfg.style == MatchConfig.Style.SNOW and not _nosnowfall:
		snowfall = Snowfall.new()
		snowfall.name = "Snowfall"
		add_child(snowfall)
		snowfall.setup(quality.preset if quality != null else 1)
		snowfall.follow(_cam_pivot.position, _cam_zoom)














func rebuild_terrain() -> void :
	OneRebuild.owed = false
	var extra: Array = trench.blockers if trench != null else []
	var pts: Array = (trench.slots if trench != null else []).duplicate()




	pts.append_array(arena.upper_slots)


	if arena.growth != null:
		pts.append_array(arena.growth.log_slots())


	pts.append_array(_docks_slots())









	var seats: = _release_trench_slots()
	for s in soldiers:
		if s.brain != null and is_instance_valid(s.brain):
			s.brain.cp = null

	var all: Array[Dictionary] = arena.boxes.duplicate()
	for b in extra:
		all.append(b)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"rb_head")





	var t0: = Time.get_ticks_usec()
	await cover.generate(arena.boxes, arena.half - 1.1, extra, pts, CampaignBuild.slicing)
	_reseat_trench(seats)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"cover")
	var t1: = Time.get_ticks_usec()




	var carve: = _nav_carve()
	var block: = _nav_block()
	var mass: = large_battle_ai()
	var m: TacticalMap = map
	var bounds: float = arena.half - 1.1
	var teams: int = cfg.teams
	var rts: = cfg.mode == MatchConfig.Mode.RTS
	var nav: = func() -> void :
		m.build(all, bounds, carve, block)
		if mass:
			m.prepare_mass_pathing(teams)
		else:



			m.warm_grids(teams)
			if rts:




				m.warm_coarse()






	var nav_task: = -1
	if LoadSlices.slicing() and not CampaignBuild.workers():
		m.build(all, bounds, carve, block)
		await CampaignBuild.point(&"nav_build")
		if mass:
			m.prepare_mass_pathing(teams)
		else:
			m.warm_grids(teams)
			if rts:
				await CampaignBuild.point(&"nav_grids")
				m.warm_coarse()
		CampaignBuild.mark(&"nav")
	else:
		nav_task = CampaignBuild.start(nav, &"nav")
	var t_deck: = Time.get_ticks_usec()
	if trench != null:
		await arena.set_deck(trench.deck_rects(), Rect2(), trench)
	var deck_us: = Time.get_ticks_usec() - t_deck
	await CampaignBuild.join(nav_task, &"nav")

	if MapGen.active != null and Terraces.on and Terraces.cur != null and arena.spawns.size() > 0\
	and not UserArgs.args.has("--oldhulltops"):
		Terraces.cur.mark_hull_tops(map, arena.spawns[0])


	var t2: = Time.get_ticks_usec() - deck_us
	if trench != null:





		trench.stamp_fields()
		if CampaignBuild.timing:
			await CampaignBuild.point(&"deck_stamp")
	if trench != null and trench.field != null:
		trench.field.apply_to(arena.ground_material())
	if CampaignBuild.timing:
		await CampaignBuild.point(&"deck")
	if _log:
		var t3: = Time.get_ticks_usec()
		print("[terrain] full rebuild: cover %.1f  nav %.1f  deck %.1f  = %.1f ms  reseated %d/%d"
			%[(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0, 
				(t3 - t0) / 1000.0, _reseated, _reseated + _reseat_lost])





func _release_trench_slots() -> Array:
	var out: Array = []
	for s in soldiers:
		if s.brain == null or not is_instance_valid(s.brain):
			continue
		var c = s.brain.cp
		if c == null or c.position.y >= -0.5:
			continue
		out.append([s.brain, c.position])
		s.brain.cp = null
	return out





































const RESEAT_TOL: = 0.45







var _reseated: = 0
var _reseat_lost: = 0


func _reseat_trench(seats: Array) -> void :
	_reseated = 0
	_reseat_lost = seats.size()
	if seats.is_empty() or trench == null:
		return
	for e in seats:
		var br = e[0]
		if br == null or not is_instance_valid(br) or br.body == null:
			continue
		var was: Vector3 = e[1]
		var best: CoverPoint = null
		var best_d: = RESEAT_TOL
		for p: CoverPoint in trench.slots:



			if p.reserved_by != null and p.reserved_by != br.body:
				continue
			var d: = was.distance_to(p.position)
			if d < best_d:
				best_d = d
				best = p
		if best != null:
			br.cp = best
			best.reserved_by = br.body
			_reseated += 1
	_reseat_lost = seats.size() - _reseated


















func rebuild_terrain_near(region: Rect2, deck: = true, owe: = false) -> void :

	if terrain_batch and trench != null and region.size.x > 0.0:
		_terrain_owed.append([region, deck])
		return





	var was_slicing: = CampaignBuild.slicing
	var was_timing: = CampaignBuild.timing
	CampaignBuild.slicing = false
	CampaignBuild.timing = false
	_rebuild_terrain_near(region, deck, owe)
	CampaignBuild.slicing = was_slicing
	CampaignBuild.timing = was_timing









var terrain_batch: = false
var _terrain_owed: Array = []


func rebuild_terrain_owed() -> void :
	terrain_batch = false
	var owed: = _terrain_owed
	_terrain_owed = []
	if owed.is_empty() or trench == null:
		return
	var extra: Array = trench.blockers
	var pts: Array = trench.slots.duplicate()
	var seats: = _release_trench_slots()
	var all: Array[Dictionary] = arena.boxes.duplicate()
	for b in extra:
		all.append(b)
	cover.update_trench(extra, pts)
	_reseat_trench(seats)
	await CampaignBuild.point(&"works_cover")
	var deck: = false
	var union: = Rect2()
	for k in owed.size():
		var r: Rect2 = owed[k][0]
		map.dig_update(all, _nav_carve(), r, _nav_block())
		_reroute_through(r)
		deck = deck or bool(owed[k][1])
		union = r if k == 0 else union.merge(r)
		await CampaignBuild.point(&"works_nav")
	if deck:
		await arena.set_deck(trench.deck_rects(), union, trench)
		trench.stamp_fields()
		if trench.field != null:
			trench.field.apply_to(arena.ground_material())
		await CampaignBuild.point(&"works_deck")



func drop_terrain_owed() -> void :
	terrain_batch = false
	_terrain_owed = []




static var _old_rebuild_near_flag: = -1


static func _old_rebuild_near() -> bool:
	if _old_rebuild_near_flag < 0:
		_old_rebuild_near_flag = 1 if UserArgs.args.has("--oldrebuildnear") else 0
	return _old_rebuild_near_flag == 1


func _rebuild_terrain_near(region: Rect2, deck: bool, owe: bool) -> void :
	if trench == null or region.size.x <= 0.0:
		rebuild_terrain()
		return





	if owe and not deck and raise_owed != null:
		var td0: = _prof_begin()
		map.dig_update(_nav_near(region), _nav_carve(), region, _nav_block(), false)
		_prof_end(&"rb_dig", td0)
		var tr0: = _prof_begin()
		_reroute_through(region, true, false)
		_prof_end(&"rb_reroute", tr0)
		raise_owed.owe(&"owe_trench", raise_owed.refile_trench)
		raise_owed.owe(&"owe_veh", raise_owed.renav_hulls.bind(region))
		return

	var extra: Array = trench.blockers
	var pts: Array = trench.slots.duplicate()










	var seats: = _release_trench_slots()







	var all: Array[Dictionary] = []
	if _old_rebuild_near():
		all = arena.boxes.duplicate()
		for b in extra:
			all.append(b)
	else:
		all = _nav_near(region)

	var t0: = Time.get_ticks_usec()
	cover.update_trench(extra, pts)
	_reseat_trench(seats)
	var t1: = Time.get_ticks_usec()
	_prof_end(&"rb_trench", t0)
	var td: = _prof_begin()









	map.dig_update(all, _nav_carve(), region, _nav_block())
	_prof_end(&"rb_dig", td)
	var tr: = _prof_begin()
	_reroute_through(region)
	_prof_end(&"rb_reroute", tr)
	var t2: = Time.get_ticks_usec()

















	if deck:


		var tdk: = _prof_begin()
		arena.set_deck(trench.deck_rects(), region, trench)
		_prof_end(&"rb_deck", tdk)
		var tst: = _prof_begin()
		trench.stamp_fields()
		if trench.field != null:
			trench.field.apply_to(arena.ground_material())
		_prof_end(&"rb_stamp", tst)
	if _log:
		var t3: = Time.get_ticks_usec()
		print("[terrain] local rebuild: cover %.1f  nav %.1f  deck %.1f  = %.1f ms  reseated %d/%d"
			%[(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0, 
				(t3 - t0) / 1000.0, _reseated, _reseated + _reseat_lost])




















func _reroute_through(region: Rect2, men: = true, hulls: = true) -> void :
	if map == null:
		return
	var r: = region.grow(0.5)
	if men:
		_reroute_men(r)
	if not hulls:
		return
	for v in vehicles:
		if is_instance_valid(v) and v.route_crosses(r):
			v.plan_owed = true




func _reroute_men(r: Rect2) -> void :
	for s in soldiers:
		if not is_instance_valid(s) or s.dead or s.downed or s.brain == null\
		or not is_instance_valid(s.brain) or not s.is_inside_tree():
			continue
		if s.path_index >= s.path.size():
			continue
		var prev: Vector3 = s.global_position
		var blocked: = false
		for k in range(s.path_index, s.path.size()):
			var p: Vector3 = s.path[k]
			var seg: = Rect2(Vector2(minf(prev.x, p.x), minf(prev.z, p.z)), 
				Vector2(absf(p.x - prev.x), absf(p.z - prev.z))).grow(0.3)
			if seg.intersects(r):
				var n: = maxi(int(prev.distance_to(p) / 0.25), 1)






				var span: = _clip_span(prev, p, r)
				var i0: = clampi(int(floor(span.x * n)) - 2, 0, n)
				var i1: = clampi(int(ceil(span.y * n)) + 2, 0, n)
				for i in range(i0, i1 + 1):
					var q: = prev.lerp(p, float(i) / float(n))
					if r.has_point(Vector2(q.x, q.z)) and map.is_solid_world(q):
						blocked = true
						break
			if blocked:
				break
			prev = p
		if blocked:
			if defer_reroute:
				_owe_reroute(s.brain)
			else:
				s.brain.route_blocked()





func _nav_near(region: Rect2) -> Array[Dictionary]:
	var near: Array[Dictionary] = []
	var mid: = Vector3(region.get_center().x, 0.0, region.get_center().y)
	var reach: = region.size.length() * 0.5 + TacticalMap.SOLDIER_RADIUS + 2.0
	for i: int in arena._near_boxes(mid, reach, arena.boxes.size()):
		near.append(arena.boxes[i])
	if trench != null:
		var grown: = region.grow(reach)
		for b: Dictionary in trench.blockers:
			var c: Vector3 = b.center
			var z: Vector3 = b.size
			if grown.intersects(Rect2(c.x - z.x * 0.5, c.z - z.z * 0.5, z.x, z.z)):
				near.append(b)
	return near




static func _clip_span(a: Vector3, b: Vector3, r: Rect2) -> Vector2:
	var t0: = 0.0
	var t1: = 1.0
	var o: = Vector2(a.x, a.z)
	var d: = Vector2(b.x - a.x, b.z - a.z)
	for axis in 2:
		if absf(d[axis]) < 1e-09:
			if o[axis] < r.position[axis] or o[axis] > r.end[axis]:
				return Vector2(1.0, 0.0)
			continue
		var ta: = (r.position[axis] - o[axis]) / d[axis]
		var tb: = (r.end[axis] - o[axis]) / d[axis]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
	return Vector2(t0, t1)














var _reroute_owed: Array = []


const REROUTE_BUDGET_US: = 3000


static var defer_reroute: = true


func _owe_reroute(br) -> void :
	for e in _reroute_owed:
		if e[0] == br:
			return
	_reroute_owed.append([br, br._path_issued_at])




func _pay_reroutes() -> int:
	var started: = Time.get_ticks_usec()
	var paid: = 0
	while not _reroute_owed.is_empty():
		if paid > 0 and (Time.get_ticks_usec() - started >= REROUTE_BUDGET_US\
		or _idle_spent()):
			break
		var e: Array = _reroute_owed.pop_front()
		var br = e[0]
		if br == null or not is_instance_valid(br):
			continue


		if br._path_issued_at != e[1]:
			continue
		var t0: = Time.get_ticks_usec()
		br.route_blocked()
		var took: = Time.get_ticks_usec() - t0
		paid += 1



		if _log and took >= REROUTE_SLOW_US and br.body != null:
			var at: Vector3 = br.body.global_position
			print("[reroute] %.1f ms re-planning a man at (%.1f, %.1f) to (%.1f, %.1f): ok=%s deferred=%s failed=%s, on solid %s"
				%[took / 1000.0, at.x, at.z, br._path_goal.x, br._path_goal.z, 
					str(map.last_path_ok), str(map.last_path_deferred), 
					str(map.last_path_failed), str(map.is_solid_world(at))])
	return paid



const REROUTE_SLOW_US: = 20000


func _start_match(new_cfg: MatchConfig) -> void :

	Hunt.sync(new_cfg)

	Autumn.sync(new_cfg)
	DesertMap.sync(new_cfg)
	DesertRiver.sync(new_cfg)
	Royale.sync(new_cfg)
	CityAssault.sync(new_cfg)

	SovietCity.sync(new_cfg)

	IndustrialTown.sync(new_cfg)

	preload("res://scripts/world/capital.gd").sync(new_cfg)

	preload("res://scripts/world/real_east.gd").sync(new_cfg)

	preload("res://scripts/world/real_autumn.gd").sync(new_cfg)

	preload("res://scripts/modes/infantry_mode.gd").sync(new_cfg)

	preload("res://scripts/modes/front_infantry.gd").sync(new_cfg)

	FlagWorks.sync(new_cfg)
	SandboxGround.sync(new_cfg)


	SentryReport.building = true




	if MenuPicture.enabled:
		if not new_cfg.backdrop:
			MenuPicture.clear(self)
		BuildingGen.settle_prewarm()

	BloodWarm.reset()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"match_head")


	if raise_owed != null:
		raise_owed.clear()
	raise_owed = RaiseOwed.new(self)



	if music != null and not new_cfg.backdrop:
		music.stop()


	if wind != null:
		wind.start_match(new_cfg.backdrop)

	if meadow != null:
		meadow.start_match(new_cfg)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"wind")
	cfg = new_cfg


	if cfg.mode == MatchConfig.Mode.CAMPAIGN and not cfg.backdrop\
	and (cfg.campaign_continue or UserArgs.args.has("--campaigncontinue")):
		cfg.factions = CampaignSave.sides(cfg.factions)





	if cfg.third_side and not three_sides_on:
		cfg.set_third(false)
	three_sides = cfg.three_sided() and not cfg.backdrop



	if int(cfg.side_seats) > 0 and not MATCH_SEATS.on:
		cfg.set_third(false)
		cfg.side_seats = 0
		three_sides = false
	PlayerColour.deal_seats(cfg.factions, int(cfg.teams) if three_sides else 2, maxi(int(cfg.side_seats), 1))
	apply_factions(Faction.DEFAULT if cfg.backdrop else cfg.factions)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"factions")






	if not cfg.backdrop:
		var t0: = Time.get_ticks_usec()


		var rig_sides: int = int(cfg.teams) if three_sides else 2
		for t in rig_sides:
			for i in Faction.looks(faction_of(t)):


				if Faction.shown(faction_of(t), i):
					model_for(t, i)


		if cfg.style == MatchConfig.Style.SNOW or cfg.style == MatchConfig.Style.GRASS:
			var kit_sides: Array = [faction_of(0), faction_of(1)]
			if three_sides:
				for t in range(2, int(cfg.teams)):
					if not kit_sides.has(faction_of(t)):
						kit_sides.append(faction_of(t))
			Faction.warm_winter(kit_sides)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"rigs")


		TankFoliage.warm()
		if CampaignBuild.timing:
			await CampaignBuild.point(&"rigs_foliage")
		if Time.get_ticks_usec() - t0 > 1000:
			print("[faction] every rig on the field built in %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))


		SmokeCloud.warm()


	if CampaignBuild.timing:
		await CampaignBuild.point(&"smoke")


	TrenchRuns.log_on = TrenchRuns.log_on or _log




	if cfg.mode == MatchConfig.Mode.SURVIVAL:
		cfg.versus = false




	MATCH_SEATS.seat_offline(self)
	var seat_team: int = Net.session.my_team if Net.session != null else -1
	player_team = seat_team if seat_team >= 0 else (1 if cfg.versus and Net.is_client() else 0)
	player_force = Net.session.my_force if seat_team >= 0 else 0

	if Net.is_client() and not cfg.backdrop:
		print("[net] this machine plays side %d (%s) of %d" % [player_team, 
			TEAM_NAME[clampi(player_team, 0, TEAM_NAME.size() - 1)], int(cfg.teams)])
	Hunt.seat_me(self)
	Hunt.widen_tables()
	Royale.widen_tables(player_team)



	if sandbox != null:
		sandbox.queue_free()
		sandbox = null
	if survival != null:
		survival.queue_free()
		survival = null
	if royale != null:
		royale.queue_free()
		royale = null
	if hunt != null:
		hunt.queue_free()
		hunt = null
	if studio != null:
		studio.queue_free()
		studio = null




	Campaign._opening = false
	if cfg.mode == MatchConfig.Mode.CAMPAIGN:
		if campaign == null:
			campaign = Campaign.new()
			add_child(campaign)
			campaign.begin(self, cfg)
		campaign.prepare(cfg)
	elif campaign != null:
		campaign.finish()
		campaign.queue_free()
		campaign = null
	if CampaignBuild.timing:
		await CampaignBuild.point(&"prepare")


	SoldierClass.reach_scale = CampaignUnit.infantry_scale if campaign != null or Royale.on else 1.0

	if SandboxGround.campaign_reach(cfg):
		SoldierClass.reach_scale = CampaignUnit.infantry_scale


	IndirectReach.campaign_on(campaign != null)


	SoldierClass.front_load = campaign != null
	AmmoAura.reset()
	TruckFollow.reset()

	FobHouse.reset(self)

	IndirectReach.skirmish_on(cfg.mode == MatchConfig.Mode.RTS)

	CapturePoints.zone_held = false
	SupplyNet.zone_check = Callable()
	SupplyNet.zone_limit = Callable()

	RtsSidebar.foot_room = 0.0
	RtsSidebar.train_on = false
	RtsSidebar.train_tab = -1
	RtsSidebar.train_h = 0.0
	RtsSidebar.train_least = 0.0
	RtsSidebar.train_under = 0.0
	RtsSidebar.reserve_n = 0

	FogEyes.SKIRMISH_BALANCE.begin(cfg.mode == MatchConfig.Mode.RTS and not cfg.backdrop)
	ai_scheduler.reset()
	_ai_drain_pending = false
	_ai_drain_queued_us = 0
	_ai_last_process_physics_frame = Engine.get_physics_frames()
	_geometry_updates.clear()
	_reroute_owed.clear()





	if cfg.mode == MatchConfig.Mode.OPERATION:
		var bought: = cfg.player_loadout()



		var ai_bought: = cfg.ai_loadout()
		cfg.squads_per_team = maxi(maxi(bought.squads.size(), ai_bought.squads.size()), 1)
		cfg.units_per_squad = maxi(maxi(bought.widest(), ai_bought.widest()), 1)
		cfg.vehicles_per_team = maxi(bought.vehicles(), ai_bought.vehicles())
	elif cfg.mode == MatchConfig.Mode.SANDBOX:









		var lanes: = 1
		var wide: = 1
		var hulls: = 0
		for t in cfg.teams:
			var a: Army = cfg.sandbox_army(t)
			lanes = maxi(lanes, a.section_count())
			var per: int = int(ceil(float(a.total_men())
				/ float(maxi(a.section_count(), 1))))
			wide = maxi(wide, per)
			hulls = maxi(hulls, a.total_hulls())
		cfg.squads_per_team = lanes
		cfg.units_per_squad = wide
		cfg.vehicles_per_team = hulls
	elif cfg.mode == MatchConfig.Mode.SURVIVAL:



		var a: Army = SurvivalArmy.army(cfg)
		cfg.squads_per_team = maxi(a.section_count(), 1)
		cfg.units_per_squad = maxi(int(ceil(float(a.total_men())
			/ float(maxi(a.section_count(), 1)))), 1)
		cfg.vehicles_per_team = a.total_hulls()
	elif cfg.mode == MatchConfig.Mode.RTS:





		cfg.squads_per_team = maxi(cfg.rts_squads, 1)
		cfg.units_per_squad = maxi(cfg.rts_squad_size, 1)



		cfg.vehicles_per_team = 0




	if not _gfx_set:

		quality.preset = CardMemory.fit(cfg.graphics)
		quality.fps_cap = cfg.fps_cap
		if not _vsync_flag:
			quality.vsync = cfg.vsync




		if cfg.fps_cap != _fps_pref:
			_fps_pref = cfg.fps_cap
			_save_display_pref("display", "fps", cfg.fps_cap)
		if not _vsync_flag and int(cfg.vsync) != _vsync_pref:
			_vsync_pref = int(cfg.vsync)
			_save_display_pref("display", "vsync", cfg.vsync)



	quality.physics_hz = Quality.suggest_physics_hz(cfg.total_soldiers())



	Quality.FAR_OUT.held = cfg.backdrop



	quality.hold_recompile = false
	quality.apply(get_viewport())
	quality.hold_recompile = true


	if not cfg.backdrop:
		Quality.FAR_OUT.warm(self, Soldier.far_out_live, Soldier.MODEL_SCALE)
	_apply_fx_quality()
	_apply_render_overrides()


	_apply_fx_tier()

	MatchSheets.begin(self)
	get_tree().paused = false
	match_over = false
	winner = -1
	win_reason = ""
	_rts_fielded.clear()
	ThreeSides.reset()

	if _out_tucked:
		_out_tucked = false
		if hud != null and is_instance_valid(hud):
			hud.set_panels_tucked(false)
	score.clear()
	shots.clear()
	hits.clear()






	smoke_laid = []
	blind_shots = []
	hip_shots = []
	for t in cfg.teams:
		score.append(0)
		shots.append(0)
		hits.append(0)
		blind_shots.append(0)
		hip_shots.append(0)
		smoke_laid.append(0)
	explosions = 0
	rockets_fired = 0
	shells_fired = 0
	if CampaignBuild.timing:
		await CampaignBuild.point(&"quality")


	if campaign != null:

		if LoadSlices.active:
			await CampaignBuild.warm(self)
		else:
			CampaignBuild.warm(self)

	await _build_world()












	if trench != null and not trench.work_finished.is_connected(_on_work_finished):
		trench.work_finished.connect(_on_work_finished)

	if cfg.mode == MatchConfig.Mode.CONQUEST:
		conquest = Conquest.new()
		conquest.name = "Conquest"
		add_child(conquest)
		conquest.setup(self, arena.flags, cfg.teams, cfg.tickets)
		if Net.puppet():
			conquest.set_physics_process(false)

	if cfg.is_wave_defence():
		trench_mode = TrenchMode.new()
		trench_mode.name = "TrenchMode"
		add_child(trench_mode)
		trench_mode.setup(self)
		if Net.puppet():
			trench_mode.set_physics_process(false)

	if cfg.mode == MatchConfig.Mode.OPERATION:
		operation = Operation.new()
		operation.name = "Operation"
		add_child(operation)
		operation.setup(self)
		operation.finished.connect(_on_operation_finished)
		if Net.puppet():
			operation.set_physics_process(false)

	if cfg.mode == MatchConfig.Mode.SANDBOX:
		sandbox = Sandbox.new()
		sandbox.name = "Sandbox"
		add_child(sandbox)



		sandbox.setup(self)

	if cfg.mode == MatchConfig.Mode.SURVIVAL:



		supply = SupplyNet.new()
		supply.name = "Supply"
		add_child(supply)


		if LoadSlices.active:
			await supply.setup(self)
		else:
			supply.setup(self)
		survival = Survival.new()
		add_child(survival)
		survival.setup(self)
		if Net.puppet():
			supply.set_physics_process(false)

	if Royale.on and RoyaleRules.on:
		supply = SupplyNet.new()
		supply.name = "Supply"
		add_child(supply)
		if LoadSlices.active:
			await supply.setup(self)
		else:
			supply.setup(self)
		if Net.puppet():
			supply.set_physics_process(false)
	if Royale.on:
		royale = Royale.new()
		add_child(royale)
		royale.setup(self)

	if Hunt.on:

		supply = SupplyNet.new()
		supply.name = "Supply"
		add_child(supply)
		if LoadSlices.active:
			await supply.setup(self)
		else:
			supply.setup(self)
		if Net.puppet():
			supply.set_physics_process(false)
		hunt = Hunt.new()
		add_child(hunt)
		hunt.setup(self)


		SkirmishNote.attach(self, supply)

	if cfg.mode == MatchConfig.Mode.CAMPAIGN:



		supply = SupplyNet.new()
		supply.name = "Supply"
		add_child(supply)
		await supply.setup(self)
		if Net.puppet():
			supply.set_physics_process(false)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"supply")

	if cfg.mode == MatchConfig.Mode.STUDIO:





		studio = PhotoStudio.new()
		studio.name = "Studio"
		add_child(studio)
		studio.setup(self)

	if cfg.mode == MatchConfig.Mode.RTS:
		supply = SupplyNet.new()
		supply.name = "Supply"
		add_child(supply)


		if LoadSlices.active:
			await supply.setup(self)
		else:
			supply.setup(self)











		if Net.puppet():
			supply.set_physics_process(false)
		elif not cfg.versus or ai_sides() > 0:
			rts_commander = RtsCommander.new()
			rts_commander.name = "RtsCommander"
			add_child(rts_commander)
			rts_commander.setup(self)


		SkirmishNote.attach(self, supply)


		ThreeSides.attach(self, supply)

















	var warm_split: = LoadSlices.slicing() and BuildWarm.sliced_on
	if not cfg.backdrop:

		if warm_split:
			await BLAST_WARM.warm_sliced(self)
			await CampaignBuild.point(&"blastwarm")
		else:
			BLAST_WARM.warm(self)


		if warm_split:
			await FIGHT_WARM.warm_sliced(self)
			await CampaignBuild.point(&"fightwarm")
		else:
			FIGHT_WARM.warm(self)
	if supply != null and not CampaignBuild.dive:
		if warm_split:
			await BuildWarm.warm_sliced(self)
		else:
			BuildWarm.warm(self)

	if supply != null:
		if LoadSlices.active:
			await CampaignBuild.point(&"buildwarm_sheds")
		if warm_split:
			await Vehicle.UTILITY.warm_side_by_side(self)
		else:
			Vehicle.UTILITY.warm(self)
		if LoadSlices.active:
			await CampaignBuild.point(&"buildwarm_utility")

		if warm_split:
			await TosLauncher.warm_model_side_by_side(self)
		else:
			TosLauncher.warm_model(self)
	if supply != null and CampaignBuild.timing:
		await CampaignBuild.point(&"buildwarm")












	if cfg.is_wave_defence()\
	or cfg.mode == MatchConfig.Mode.OPERATION\
	or cfg.is_rts_like() or cfg.mode == MatchConfig.Mode.CAMPAIGN or Royale.on or Hunt.on:
		command = CommandLayer.new()
		command.name = "Command"
		command.spectating = cfg.spectator and not cfg.is_wave_defence()
		command.team = player_team
		command.force = player_force
		add_child(command)
		await command.setup(self)



		command.sandbags = cfg.supplies
		if CampaignBuild.timing:
			await CampaignBuild.point(&"command")

	_spawn_round()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"spawn_round")









	if cfg.mode == MatchConfig.Mode.SIEGE and trench_mode != null:
		var t: Vector3 = trench_mode.objective
		_cam_pivot.position = Vector3(t.x, 0.0, t.z)
		_apply_camera()





	elif _pending_at != Vector3.ZERO:
		_cam_pivot.position = Vector3(_pending_at.x, 0.0, _pending_at.z)
		_apply_camera()












	if command != null and not cfg.spectator and sandbox == null:
		for v in vehicles:
			if human_team(v.team):
				v.player = true
				v.stop()


	BlackFog.begin(cfg)
	if operation != null:
		for sq in squads:
			sq.player = human_team(sq.team)
		if command != null and not squads.is_empty():
			command.selected = 0
		if cfg.fog:
			fog = FogOfWar.new()
			fog.name = "Fog"
			add_child(fog)
			fog.setup(self, player_team)

	if royale != null and not cfg.spectator and cfg.fog:
		fog = FogOfWar.new()
		fog.name = "Fog"
		add_child(fog)
		fog.setup(self, player_team)
		fog.show_markers = false

	if hunt != null and not cfg.spectator and cfg.fog:
		fog = FogOfWar.new()
		fog.name = "Fog"
		add_child(fog)
		fog.setup(self, player_team)
		fog.show_markers = false

	if supply != null:
		for sq in squads:
			sq.player = human_team(sq.team)


			if sq.player and opening_hold:
				sq.objective = _opening_stand(sq.team, SupplyNet.squad_force(sq))
		if command != null and not squads.is_empty():
			command.selected = 0






		if cfg.rts_fog and not cfg.spectator and (campaign == null or campaign.fog) and hunt == null:
			fog = FogOfWar.new()
			fog.name = "Fog"
			add_child(fog)
			fog.setup(self, player_team)

			fog.show_markers = false



			if not _noshroud and campaign == null:
				shroud = FogShroud.new()
				shroud.name = "Shroud"
				add_child(shroud)
				shroud.setup(self, player_team)

	BlackFog.attach(self)

	preload("res://scripts/modes/start_stand.gd").apply(self)
	preload("res://scripts/modes/start_squad.gd").made(self)



	if supply != null and not cfg.spectator and campaign == null and hunt == null:
		_begin_intro()



	if survival != null:
		survival.on_round_spawned()
	if royale != null:
		royale.on_round_spawned()
	if hunt != null:
		hunt.on_round_spawned()

	preload("res://scripts/modes/first_battle_gate.gd").attach(self)


	if campaign != null:
		if CampaignBuild.timing:
			await CampaignBuild.point(&"squads")
		await campaign.on_round_spawned()
		if CampaignBuild.timing:
			await CampaignBuild.point(&"woken")

	if trench_mode != null:
		for sq in squads:
			sq.player = sq.team == 0
			if sq.team == 0:
				sq.objective = trench_mode.objective
		if command != null and not squads.is_empty():
			command.selected = 0
		if _digtest:
			_dig_test_pattern()
		if _staketest:
			_stake_test_pattern()
		if _wavetest:
			trench_mode.begin_assault()

	if debug_view:
		_debug_mesh.visible = true
		_set_tags_visible(true)


	if not BuildWarm.covered:
		FIGHT_WARM.late(self)
	print("[Defilade] %s on a %dm %s map -- %d cover slots from %d blocks."
		%[MatchConfig.MODE_NAME[cfg.mode], int(arena.half * 2.0), 
			MatchConfig.STYLE_NAME[cfg.style].to_lower(), 
			cover.points.size(), arena.boxes.size()])
	if arena.skin != null:
		print("[Defilade] %s" % arena.skin.summary())




	if arena.plan != null:
		print("[Defilade] %s" % arena.plan_summary())
	print("[Defilade] %s · %s · %s · %s"
		%["%s · %s" % [audio.summary() if audio != null else "no audio", 
				radio.summary() if radio != null else "no radio"], 
			"%s, %s" % [_impacts.summary() if _impacts != null else "no impact fx", 
				_strikes.summary() if _strikes != null else "no xg strikes"], 
			_muzzles.summary() if _muzzles != null else "no muzzle fx", 
			"%s, %s, %s, %s, %s" % [GaitAnim.summary(), 
				DiveAnim.summary(), ThrowAnim.summary(), RiseAnim.summary(), 
				RescueAnim.summary()]])
	if _auto_quit > 0.0:
		print("[Defilade] NOTE: --quit=%.0f is set, so this run will close"
			%_auto_quit + " itself after %.0f seconds. Drop the flag to play." % _auto_quit)




		if not _quit_backstop:
			_quit_backstop = true
			get_tree().create_timer(_auto_quit + 30.0, true).timeout.connect(get_tree().quit)









static func _build_shared_anims(target_path: = SOLDIER_MODEL_PATH) -> AnimationLibrary:
	var donor: Node = (load("res://Assets/models/soldier.glb") as PackedScene).instantiate()
	var target: Node = (load(target_path) as PackedScene).instantiate()
	var ap: = Soldier._find_class(donor, "AnimationPlayer") as AnimationPlayer
	var dskel: = Soldier._find_class(donor, "Skeleton3D") as Skeleton3D
	var tskel: = Soldier._find_class(target, "Skeleton3D") as Skeleton3D
	var src: AnimationLibrary = ap.get_animation_library("")




	var shared: = {}
	for i in dskel.get_bone_count():
		if tskel.find_bone(dskel.get_bone_name(i)) >= 0:
			shared[i] = dskel.get_bone_name(i)








	var collapse: = {}
	for i in shared:
		var chain: Array[int] = []
		var p: = dskel.get_bone_parent(i)
		while p >= 0 and not shared.has(p):
			if dskel.get_bone_name(p) != "Root":
				chain.push_front(p)
			p = dskel.get_bone_parent(p)
		collapse[i] = chain

	var root_rest: Transform3D = dskel.get_bone_rest(dskel.find_bone("Root"))
	var ms: = dskel.motion_scale

	var lib: = AnimationLibrary.new()
	for clip in COMBAT_CLIPS:
		if not src.has_animation(clip):
			push_error("Missing combat clip in donor GLB: " + clip)
			continue
		var s: Animation = src.get_animation(clip)
		var a: = Animation.new()
		a.length = s.length
		a.loop_mode = s.loop_mode
		a.step = 1.0 / RETARGET_FPS
		var steps: = maxi(2, int(ceil(s.length * RETARGET_FPS)) + 1)
		var frozen: = _clip_travels(s, ms)

		for i in shared:
			var bone: String = shared[i]
			var own: = s.find_track("%GeneralSkeleton:" + bone, Animation.TYPE_ROTATION_3D)
			var rest: = tskel.get_bone_rest(tskel.find_bone(bone)).basis.get_rotation_quaternion()

			if bone == "Hips":
				_bake_hips(s, a, steps, own, frozen, root_rest, ms, rest)
				continue



			var mods: = []
			for m in collapse[i]:
				var mt: = s.find_track("%GeneralSkeleton:" + dskel.get_bone_name(m), 
					Animation.TYPE_ROTATION_3D)
				if mt >= 0:
					mods.append([mt, 
						dskel.get_bone_rest(m).basis.get_rotation_quaternion().inverse()])
			if own < 0 and mods.is_empty():
				continue

			var rt: = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(rt, "%GeneralSkeleton:" + bone)
			for k in steps:
				var t: float = s.length * float(k) / float(steps - 1)
				var q: = Quaternion.IDENTITY
				for md in mods:



					q *= md[1] * s.rotation_track_interpolate(md[0], t)
				q *= s.rotation_track_interpolate(own, t) if own >= 0 else rest
				a.rotation_track_insert_key(rt, t, q.normalized())

		lib.add_animation(clip, a)
	donor.free()
	target.free()





	GaitAnim.extend(lib)



	ProneAnim.extend(lib)



	preload("res://scripts/units/wall_take.gd").extend(lib)



	preload("res://scripts/units/cqb_take.gd").extend(lib)




	preload("res://scripts/units/run_cover_take.gd").extend(lib)


	preload("res://scripts/units/rope_take.gd").extend(lib)


	preload("res://scripts/units/cover_take.gd").extend(lib)



	preload("res://scripts/units/scoot_take.gd").extend(lib)


	preload("res://scripts/units/idle_take.gd").extend(lib)



	preload("res://scripts/units/blind_take.gd").extend(lib)



	preload("res://scripts/units/lip_take.gd").extend(lib)



	preload("res://scripts/units/crouch_take.gd").extend(lib)


	preload("res://scripts/units/rifle_loco_take.gd").extend(lib)


	preload("res://scripts/units/hurt_take.gd").extend(lib)



	preload("res://scripts/units/drag_take.gd").extend(lib)



	preload("res://scripts/units/aid_take.gd").extend(lib)
	return lib















static func _clip_travels(s: Animation, ms: float) -> bool:
	var rp: = s.find_track("%GeneralSkeleton:Root", Animation.TYPE_POSITION_3D)
	if rp < 0:
		return false
	var lo: = Vector3(1000000000.0, 1000000000.0, 1000000000.0)
	var hi: = - lo
	for k in 24:
		var v: Vector3 = s.position_track_interpolate(rp, s.length * float(k) / 23.0) * ms
		lo = Vector3(minf(lo.x, v.x), minf(lo.y, v.y), minf(lo.z, v.z))
		hi = Vector3(maxf(hi.x, v.x), maxf(hi.y, v.y), maxf(hi.z, v.z))


	return Vector2(hi.x - lo.x, hi.z - lo.z).length() > ROOT_TRAVEL_EPS




static func _bake_hips(s: Animation, a: Animation, steps: int, own: int, frozen: bool, 
		root_rest: Transform3D, ms: float, rest: Quaternion) -> void :
	var hp: = s.find_track("%GeneralSkeleton:Hips", Animation.TYPE_POSITION_3D)
	var rp: = s.find_track("%GeneralSkeleton:Root", Animation.TYPE_POSITION_3D)
	var rr: = s.find_track("%GeneralSkeleton:Root", Animation.TYPE_ROTATION_3D)
	var pt: = a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(pt, "%GeneralSkeleton:Hips")
	var rt: = a.add_track(Animation.TYPE_ROTATION_3D)
	a.track_set_path(rt, "%GeneralSkeleton:Hips")
	for k in steps:
		var t: float = s.length * float(k) / float(steps - 1)
		var root: = root_rest
		if not frozen:
			var rb: Basis = Basis(s.rotation_track_interpolate(rr, t)) if rr >= 0\
			else root_rest.basis
			var ro: Vector3 = s.position_track_interpolate(rp, t) * ms if rp >= 0\
			else root_rest.origin
			root = Transform3D(rb, ro)


		var hv: Vector3 = s.position_track_interpolate(hp, t) if hp >= 0 else Vector3.ZERO
		a.position_track_insert_key(pt, t, (root.origin + root.basis * (hv * ms)) / ms)
		var hq: Quaternion = s.rotation_track_interpolate(own, t) if own >= 0 else rest
		a.rotation_track_insert_key(rt, t, 
			(root.basis.get_rotation_quaternion() * hq).normalized())


func _setup_environment() -> void :
	var we: = WorldEnvironment.new()
	var env: = Environment.new()
	env.background_mode = Environment.BG_COLOR



	env.background_color = HAZE_PROTOTYPE
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.74, 0.82)




	env.ambient_light_energy = 0.52

	env.ssao_enabled = quality.ssao() and not Quality.is_compat()
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.6
	env.ssao_power = 1.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = TONEMAP_WHITE







	env.glow_enabled = quality.glow() and not Quality.direct_gl()
	env.glow_intensity = 0.45
	env.glow_strength = 1.1
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.1
	env.glow_hdr_scale = 2.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.adjustment_enabled = not Quality.direct_gl()
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.04
	we.environment = env
	add_child(we)
	_env = env

	var sun: = DirectionalLight3D.new()



	sun.rotation_degrees = Vector3(_sun_elev, _sun_azim, 0.0)
	sun.light_energy = 1.75
	sun.light_color = Color(1.0, 0.97, 0.92)
	sun.shadow_enabled = not _no_sun_shadow and quality.sun_shadow()




	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL

	sun.directional_shadow_max_distance = _shadow_distance()

































	sun.shadow_blur = SHADOW_BLUR



	sun.light_cull_mask &= ~ TunnelNet.LAYER
	sun.shadow_caster_mask &= ~ TunnelNet.LAYER
	add_child(sun)
	_sun = sun
	_apply_sun_bias()

	var fill: = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(FILL_ELEV, FILL_AZIM, 0.0)
	fill.light_energy = 0.34
	fill.light_color = Color(0.82, 0.88, 1.0)
	fill.shadow_enabled = false
	fill.light_cull_mask &= ~ TunnelNet.LAYER
	add_child(fill)
	_fill = fill
	_apply_style_light(MatchConfig.Style.PROTOTYPE)




































func _push_water_sun() -> void :
	var d: = Basis.from_euler(Vector3(deg_to_rad(_sun_elev), 
		deg_to_rad(_sun_azim), 0.0)) * Vector3.FORWARD






	if _explosions != null:
		_explosions.sun_dir = d
		_explosions.ground_sun = - d

	if _strikes is StrikeMix:
		(_strikes as StrikeMix).sun_dir = - d


	RenderingServer.global_shader_parameter_set(&"canopy_sun", - d)
	if arena == null or arena.water == null or _sun == null:
		return

	arena.water.set_shade(NightLight.shade_left(self))
	arena.water.set_sun( - d, _sun.light_color)





















const VILLAGES_SUN_ELEV: = -35.0
const VILLAGES_EXPOSURE: = 0.97







const VILLAGES_AMBIENT: = Color(0.64, 0.68, 0.8)
const VILLAGES_AMBIENT_ENERGY: = 0.8
const VILLAGES_FILL: = Color(1.0, 0.76, 0.52)
const VILLAGES_FILL_ENERGY: = 0.4





const VILLAGES_FILL_ELEV: = 30.0














const VILLAGES_SKY_TOP: = Color(0.5, 0.6, 0.8)
const VILLAGES_SKY_HORIZON: = Color(0.78, 0.8, 0.84)
const VILLAGES_GROUND_HORIZON: = Color(0.84, 0.72, 0.56)
const VILLAGES_GROUND_BOTTOM: = Color(0.74, 0.64, 0.5)
const VILLAGES_SKY_ENERGY: = 1.3
static var _villages_sky: Sky = null



const VILLAGES_SHADOW_OPACITY: = 0.97


func _apply_villages_light(style: int) -> void :
	if style != MatchConfig.Style.DESERT or _env == null or _sun == null\
	or UserArgs.args.has("--novillagelight") or _no_hdr:
		return
	_env.tonemap_exposure = VILLAGES_EXPOSURE
	_env.ambient_light_color = VILLAGES_AMBIENT
	_env.ambient_light_energy = VILLAGES_AMBIENT_ENERGY
	if _fill != null:
		_fill.light_color = VILLAGES_FILL
		_fill.light_energy = VILLAGES_FILL_ENERGY
	_sun.shadow_opacity = VILLAGES_SHADOW_OPACITY
	_set_light_angles(VILLAGES_SUN_ELEV, VILLAGES_FILL_ELEV, _sun_azim, 
		_sun_azim + 180.0)
	if not UserArgs.args.has("--novillagesky"):
		if _villages_sky == null:
			var m: = ProceduralSkyMaterial.new()
			m.sky_top_color = VILLAGES_SKY_TOP
			m.sky_horizon_color = VILLAGES_SKY_HORIZON
			m.ground_horizon_color = VILLAGES_GROUND_HORIZON
			m.ground_bottom_color = VILLAGES_GROUND_BOTTOM
			m.energy_multiplier = VILLAGES_SKY_ENERGY
			_villages_sky = Sky.new()
			_villages_sky.sky_material = m
			_villages_sky.radiance_size = Sky.RADIANCE_SIZE_32
			_villages_sky.process_mode = Sky.PROCESS_MODE_QUALITY
		_env.sky = _villages_sky
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		_env.ambient_light_sky_contribution = 1.0
		_sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		if _fill != null:
			_fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY


func _apply_style_light(style: int) -> void :

	TracerLook.set_style(style)
	if _sun == null or _env == null:
		return







	_sun.light_specular = SUN_SPECULAR
	_sun.light_indirect_energy = SUN_INDIRECT
	_sun.shadow_opacity = SHADOW_OPACITY


	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	if _fill != null:
		_fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	match style:
		MatchConfig.Style.DESERT:
			_sun.light_color = Color(1.0, 0.945, 0.855)









			_sun.shadow_blur = SHADOW_BLUR * 3.78








			_sun.light_energy = 2.87







			_sun.light_specular = 1.431







			_sun.light_indirect_energy = 2.714





			_sun.shadow_opacity = 0.926
			_fill.light_color = Color(1.0, 0.865, 0.695)










			_fill.light_energy = 0.487

























			_env.ambient_light_color = Color(0.735, 0.76, 0.845)
			_env.ambient_light_energy = 0.625
			_env.background_color = HAZE_DESERT









			_env.adjustment_contrast = 1.12 if _no_hdr else 1.2
			_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC















			_env.tonemap_white = TONEMAP_WHITE if _no_hdr else DESERT_WHITE
			_env.tonemap_exposure = 1.0 if _no_hdr else 1.12













			_env.ssao_radius = 0.95
			_env.ssao_intensity = 2.1
			_env.ssao_power = 1.5








			_env.adjustment_saturation = 1.05 if _no_hdr else 1.16















			_set_light_angles(-23.2, 3.7, -123.5, -7.8)
		MatchConfig.Style.SNOW:



















			_sun.light_color = Color(1.0, 0.918, 0.812)










			_sun.shadow_blur = SHADOW_BLUR * 2.46












			_sun.light_energy = 2.23



			_fill.light_color = Color(0.86, 0.92, 1.0)
			_fill.light_energy = 0.46
			_env.ambient_light_color = Color(0.8, 0.85, 0.95)












			_env.ambient_light_energy = 0.26









			_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR




			_env.tonemap_white = TONEMAP_WHITE
			_env.tonemap_exposure = 1.091










			_env.adjustment_contrast = 0.96
			_env.background_color = HAZE_SNOW




			_env.ssao_radius = 1.0
			_env.ssao_intensity = 2.0


			_env.ssao_power = 1.7




			_env.adjustment_saturation = 0.94


























			_set_light_angles(-17.7, -13.8, -66.3)
















		MatchConfig.Style.GRASS:
















			_sun.light_color = Color(1.0, 0.9, 0.74)
			_sun.shadow_blur = SHADOW_BLUR




			_sun.light_energy = 2.8

			_fill.light_color = Color(0.96, 0.84, 0.66)
			_fill.light_energy = 0.14


			_env.ambient_light_color = Color(0.55, 0.64, 0.82)
			_env.ambient_light_energy = 0.62
			_env.background_color = HAZE_GRASS


			_env.adjustment_contrast = 1.12
			_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC




			_env.tonemap_white = TONEMAP_WHITE
			_env.tonemap_exposure = 1.0
			_env.ssao_radius = 1.2
			_env.ssao_intensity = 2.0
			_env.ssao_power = 1.7



			_env.adjustment_saturation = 1.05
			_set_light_angles(GRASS_SUN_ELEV, FILL_ELEV)

			if Autumn.on:
				Autumn.light(_sun, _fill, _env)
		_:
			_sun.light_color = Color(1.0, 0.97, 0.92)
			_sun.shadow_blur = SHADOW_BLUR
			_sun.light_energy = 1.75
			_fill.light_color = Color(0.82, 0.88, 1.0)
			_fill.light_energy = 0.28
			_env.ambient_light_color = Color(0.7, 0.74, 0.82)
			_env.ambient_light_energy = 0.52
			_env.background_color = HAZE_PROTOTYPE


			_env.adjustment_contrast = 1.12
			_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC




			_env.tonemap_white = TONEMAP_WHITE
			_env.tonemap_exposure = 1.0
			_env.ssao_radius = 1.4
			_env.ssao_intensity = 2.6
			_env.ssao_power = 1.7
			_env.adjustment_saturation = 1.04
			_set_light_angles(SUN_ELEV, FILL_ELEV)



	_sun_blur_base = _sun.shadow_blur
	_apply_sun_blur()
















func _set_light_angles(sun_elev: float, fill_elev: float, 
		sun_azim: float = SUN_AZIM, fill_azim: float = FILL_AZIM) -> void :


	if not _sun_elev_set:
		_sun_elev = sun_elev
	if not _sun_azim_set:
		_sun_azim = sun_azim
	_sun.rotation_degrees = Vector3(_sun_elev, _sun_azim, 0.0)
	_fill.rotation_degrees = Vector3(fill_elev, fill_azim, 0.0)


func _setup_camera() -> void :
	_cam_pivot = Node3D.new()
	_cam_pivot.name = "CamPivot"










	_cam_pivot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_cam_pivot)
	_cam_arm = Node3D.new()
	_cam_pivot.add_child(_cam_arm)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = _cam_zoom * ScreenFill.tall(get_viewport())
	camera.near = 0.05


	camera.cull_mask = _surface_cull_mask()


	_cam_arm.add_child(camera)












	_listener = AudioListener3D.new()
	_listener.name = "Listener"

	_listener.position = Vector3(0, 1.6, 0)
	_cam_pivot.add_child(_listener)
	_listener.make_current()

	_apply_camera()



















static var old_look_under: = UserArgs.args.has("--oldlookunder")



func _look_under(p: Vector3) -> Vector3:
	var at: = Vector3(p.x, 0.0, p.z)
	if old_look_under or camera == null or p.y < 1.0:
		return at
	var d: = - camera.global_transform.basis.z
	if d.y > -0.05:
		return at
	var t: = p.y / - d.y
	return at + Vector3(d.x, 0.0, d.z) * t


func look_at_ground(p: Vector3) -> void :
	if _cam_pivot == null:
		return
	_nuke_cam_off()
	_cam_pivot.position = _look_under(p)
	_pan_vel = Vector3.ZERO
	_pending_at = Vector3.ZERO
	_follow_target = null











func set_showcase_view(zoom: float, yaw: float) -> void :
	_zoom_to = clampf(zoom, ZOOM_MIN, ZOOM_MAX)
	_cam_yaw = yaw
	_apply_camera()

























func set_cam_pitch(deg: float) -> void :
	cam_pitch = clampf(deg, 8.0, 80.0)
	var r: = deg_to_rad(cam_pitch)
	_pitch_c = cos(r)
	_pitch_s = maxf(sin(r), 0.08)
	_apply_camera()



func camera_zoom() -> float:
	return _cam_zoom



func camera_position() -> Vector3:
	return _cam_pivot.position if _cam_pivot != null else Vector3.ZERO











func studio_harness_tick(delta: float) -> void :
	if _shot_dir != "":
		_shot_t -= delta
		if _shot_t <= 0.0:
			_shot_t = _shot_every
			_grab()
	if _auto_quit > 0.0:
		_auto_quit -= delta
		if _auto_quit <= 0.0:
			get_tree().quit()







func studio_camera_tick(delta: float) -> void :
	var dt: = _cam_dt(delta)
	_pan(dt)



	if not _old_paused_turn and _turn.live and _cam_pivot != null:
		_turn.step(dt)
		_apply_turn()







static var _old_cam_clock: bool = UserArgs.args.has("--oldcamclock")


static var _old_paused_turn: bool = UserArgs.args.has("--oldpausedturn")


func _cam_dt(delta: float) -> float:
	if _old_cam_clock or Engine.time_scale == 1.0:
		return delta
	return delta / maxf(Engine.time_scale, 0.01)





func studio_turn_key(e: InputEvent) -> bool:
	if _old_paused_turn or _menu_backdrop or _cam_pivot == null:
		return false
	if not (e is InputEventKey and e.pressed and not e.echo):
		return false
	var k: = (e as InputEventKey).keycode
	if k != KEY_Q and k != KEY_E:
		return false
	_turn_quarter(k == KEY_Q)
	return true




func _turn_quarter(left: bool) -> void :
	var by: = 90.0 if left else -90.0
	var was: = _cam_yaw
	_cam_yaw = wrapf(_cam_yaw + by, 0.0, 360.0)
	_turn.begin(was, by)
	_apply_camera()





func studio_zoom(mult: float) -> void :
	_zoom_to = clampf(_zoom_to * mult, ZOOM_MIN, ZOOM_MAX)



func studio_drag(rel: Vector2) -> void :
	_cam_pivot.position += Vector3( - rel.x, 0.0, - rel.y)\
	.rotated(Vector3.UP, deg_to_rad(_cam_yaw)) * _cam_zoom * DRAG_SCALE
	_clamp_pivot()



func studio_gesture_pan(delta: Vector2) -> void :
	_pan_vel += Vector3(delta.x, 0.0, delta.y)\
	.rotated(Vector3.UP, deg_to_rad(_cam_yaw)) * _cam_zoom * PAN_GESTURE





func studio_free_spot(p: Vector3) -> Vector3:
	return _free_spot(p)




func _unquiet_frees() -> void :
	await get_tree().process_frame
	await get_tree().process_frame
	Soldier._free_quiet = false











func studio_remove_soldier(s: Soldier) -> void :
	if s == null or not is_instance_valid(s):
		return
	soldiers.erase(s)

	var ri: = retired.find(s)
	if ri >= 0 and ri < _retired_head:
		_retired_head -= 1
	retired.erase(s)
	_corpse_at.erase(s)
	_retired_at.erase(s)
	_sinking.erase(s)
	for sq in squads:
		sq.forget(s)
	var gone: = {s.get_instance_id(): true}
	for other in soldiers:
		if other.brain != null:
			other.brain.forget_soldiers(gone)
	s.queue_free()









func toggle_follow_camera(target: Node3D) -> bool:
	if camera_following():
		stop_follow_camera()
		return false
	return follow_camera(target)
















func follow_camera(target: Node3D) -> bool:
	if target == null or not is_instance_valid(target) or _follow_gone(target):
		return false



	if _unit_cam != null and is_instance_valid(_unit_cam):
		_unit_cam.stop()
	_follow_target = target
	_follow_armed = false
	_pan_vel = Vector3.ZERO
	_drag = false
	_nuke_cam_off()
	return true


func stop_follow_camera() -> void :
	_follow_target = null
	_pan_vel = Vector3.ZERO
	_drag = false


func camera_following() -> bool:
	return _follow_target != null and is_instance_valid(_follow_target)\
	and not _follow_gone(_follow_target)



func camera_follow_target() -> Node3D:
	return _follow_target if camera_following() else null






static func _follow_gone(t: Node3D) -> bool:
	if t is Soldier:
		return (t as Soldier).dead or (t as Soldier).retired
	if t is Vehicle:
		return (t as Vehicle).dead
	return false






func _pan_takes_camera() -> bool:
	_nuke_cam_off()
	if not camera_following():
		return true
	if not _follow_armed:
		return false
	_follow_target = null
	return true













func cycle_unit_view(target: Node3D) -> int:
	if _unit_cam == null or not is_instance_valid(_unit_cam):
		_unit_cam = UnitCam.new()
		_unit_cam.name = "UnitCam"
		_unit_cam.game = self
		add_child(_unit_cam)
	var was: int = _unit_cam.mode()
	var now: int = _unit_cam.cycle(target)
	if now != UnitCam.Mode.OFF and was == UnitCam.Mode.OFF:




		_follow_target = null
		_nuke_cam_off()
		_pan_vel = Vector3.ZERO
		_drag = false
	return now


func unit_view_mode() -> int:
	if _unit_cam == null or not is_instance_valid(_unit_cam):
		return UnitCam.Mode.OFF
	return _unit_cam.mode()





func scope_view(t) -> bool:
	if not SCOPE_VIEW.open(self, t):
		return false
	_follow_target = null
	_pan_vel = Vector3.ZERO
	_drag = false
	return true


func scope_view_active() -> bool:
	return SCOPE_VIEW.active()


func unit_view_active() -> bool:
	return unit_view_mode() != UnitCam.Mode.OFF










func view_camera() -> Camera3D:
	if _unit_cam != null and is_instance_valid(_unit_cam)\
	and _unit_cam.active():
		var c: = _unit_cam.camera()
		if c != null and is_instance_valid(c):
			return c
	return camera












const SURFACE_LAYERS: = (1 << 20) - 1


const BELOW_AMBIENT: = 0.045
const BELOW_BACKGROUND: = Color(0.018, 0.016, 0.014)

const BELOW_LOWPASS_HZ: = 900.0
var _ambient_saved: = -1.0
var _background_saved: = Color.BLACK
var _below_lp_idx: = -1


static func _surface_cull_mask() -> int:

	return SURFACE_LAYERS & ~ TunnelNet.LAYER & ~ BlackFog.LAYER


func set_view_below(on: bool) -> void :
	if on == view_below or camera == null:
		return
	if on and (tunnels == null or not TunnelNet.enabled):
		return
	view_below = on
	if on:
		camera.cull_mask = TunnelNet.LAYER
		if _env != null:
			_ambient_saved = _env.ambient_light_energy
			_background_saved = _env.background_color
			_env.ambient_light_energy = BELOW_AMBIENT
			_env.background_color = BELOW_BACKGROUND
	else:
		camera.cull_mask = _surface_cull_mask()
		if _env != null and _ambient_saved >= 0.0:
			_env.ambient_light_energy = _ambient_saved
			_env.background_color = _background_saved
			_ambient_saved = -1.0
	if shroud != null and is_instance_valid(shroud):
		shroud.visible = not on
	if tunnels != null and is_instance_valid(tunnels):
		tunnels.set_view(on)
	_set_below_lowpass(on)
	if tunnel_sound != null:
		tunnel_sound.set_view(on)
	if meadow != null:
		meadow.set_below(on)


func _set_below_lowpass(on: bool) -> void :
	var bus: = AudioServer.get_bus_index(MenuMusic.sfx_bus())
	if bus < 0:
		return
	if _below_lp_idx < 0:
		if not on:
			return
		var lp: = AudioEffectLowPassFilter.new()
		lp.cutoff_hz = BELOW_LOWPASS_HZ
		AudioServer.add_bus_effect(bus, lp)
		_below_lp_idx = AudioServer.get_bus_effect_count(bus) - 1
	if _below_lp_idx < AudioServer.get_bus_effect_count(bus):
		AudioServer.set_bus_effect_enabled(bus, _below_lp_idx, on)





func _tick_follow_camera(delta: float) -> bool:
	if not camera_following():
		_follow_target = null
		return false
	var p: = _follow_target.global_position
	var to: = Vector3(p.x, 0.0, p.z)
	var weight: = 1.0 - exp( - FOLLOW_EASE * delta)
	_cam_pivot.position = _cam_pivot.position.lerp(to, weight)
	if _cam_pivot.position.distance_squared_to(to) < 1e-06:
		_cam_pivot.position = to
	_clamp_pivot()
	return true














func _follow_truck() -> void :
	for v: Vehicle in vehicles:
		if is_instance_valid(v) and v.kind == Vehicle.Kind.TRUCK and not v.dead:
			look_at_ground(v.global_position)
			return













func _follow_grad() -> void :
	var fallback: Vehicle = null
	for v: Vehicle in vehicles:
		if not is_instance_valid(v) or v.dead or v.launcher == null:
			continue
		if _gradcam_grad and v.kind != Vehicle.Kind.GRAD:
			continue
		if _gradcam_bm13 and v.kind != Vehicle.Kind.BM13:
			continue
		if v.launcher.busy():
			look_at_ground(_grad_view(v))
			return
		if fallback == null:
			fallback = v
	if fallback != null:
		look_at_ground(_grad_view(fallback))













func _grad_view(v: Vehicle) -> Vector3:
	if _gradcam_impact and v.launcher.owed > 0\
	and v.launcher.target != Vector3.INF:
		return v.launcher.target
	return v.global_position















func _follow_hind() -> void :
	var fallback: Vehicle = null
	for v: Vehicle in vehicles:
		if not is_instance_valid(v) or v.heli == null:
			continue
		if v.dead and v.heli.state != Helicopter.State.CRASHING:
			continue
		if v.heli.airborne() or v.heli.state == Helicopter.State.CRASHING:
			look_at_ground(v.global_position)
			return
		if fallback == null:
			fallback = v
	if fallback != null:
		look_at_ground(fallback.global_position)




















































func _hind_test() -> void :
	if arena == null:
		return


	if _hindtest_mode in ["armour", "doorgun"] and Net.role == Net.Role.HOST\
	and net_game != null and not net_game.is_live():
		return
	_hindtest = false
	var half: float = arena.half


	var cabin: = _hindtest_mode in ["lift", "ropecrash", "chaos", "climbleave", "drop"]
	var kind: = Vehicle.Kind.HIND if cabin else -1
	if _hindtest_mode == "doorgun":
		kind = Vehicle.Kind.BLACKHAWK
	var mine: = spawn_helicopter(0, Vector3( - half * 0.62, 0.0, - half * 0.55), Vector3.INF, kind)
	print("[hindtest] %s on its pad at %v" % [mine.name, mine.global_position])
	if _hindtest_mode == "fight":
		var theirs: = spawn_helicopter(1, Vector3(half * 0.62, 0.0, half * 0.55))
		theirs.heli.order_to(Vector3.ZERO)
		mine.heli.order_to(Vector3.ZERO)
		return
	if _hindtest_mode == "pair":


		var wing: = spawn_helicopter(0, Vector3( - half * 0.62 + 30.0, 0.0, - half * 0.55))
		wing.heli.order_to(Vector3(half * 0.15, 0.0, - half * 0.62))
		mine.heli.order_to(Vector3(half * 0.15, 0.0, - half * 0.62))
		_hind_pair_on = true
		return
	if _hindtest_mode == "drop":
		_hind_drop_begin(mine)
		return
	if _hindtest_mode == "armour":
		_hind_armour_begin(mine, half)
		return
	if _hindtest_mode == "doorgun":
		_hind_door_begin(mine, half)
		return
	if _hindtest_mode in ["lift", "ropecrash", "chaos", "climbleave"]:
		_hind_lift_begin(mine)
		return


	mine.heli.order_to(Vector3(half * 0.55, 0.0, half * 0.5))
	if _hindtest_mode == "crash":


		_hind_kill = 10.0
		_hind_hits_left = 2
		_hind_hit_gap = 2.0
	elif _hindtest_mode == "hit":
		_hind_kill = 10.0
		_hind_hits_left = 2
		_hind_hit_gap = 9.0
	elif _hindtest_mode == "click":

		mine.heli.stop()
		_hind_click = 0.5
		_hind_click_on = true









func _hind_armour_begin(mine: Vehicle, half: float) -> void :
	_hind_armour_at = mine
	_hind_armour_on = true
	_hind_armour_tanks.clear()
	var c: = Vector3(half * 0.18, 0.0, half * 0.12)
	for i in 3:
		var t: = spawn_rts_vehicle(1, c + Vector3(float(i) * 16.0 - 16.0, 0.0, float(i % 2) * 10.0), 
			Vehicle.Kind.T90 if Faction.fields(faction_of(1), Vehicle.Kind.T90) else Vehicle.Kind.TANK)
		t.player = false
		_hind_armour_tanks.append(t)
	var stand: = mine.global_position.lerp(c, 0.45)
	mine.heli.order_to(Vector3(stand.x, 0.0, stand.z))
	print("[hindtest] armour: %s (%s) sent toward three tanks at %v, %.0f m"
		%[mine.name, mine.heli.airframe_name, c, mine.global_position.distance_to(c)])


func _tick_hind_armour(delta: float) -> void :
	_hind_armour_t += delta
	_hind_armour_say -= delta
	var a: = _hind_armour_at
	var alive: = 0
	var near: = INF
	for t in _hind_armour_tanks:
		if is_instance_valid(t) and not (t as Vehicle).dead:
			alive += 1
			if a != null and is_instance_valid(a):
				near = minf(near, a.global_position.distance_to((t as Vehicle).global_position))
	if a == null or not is_instance_valid(a) or a.heli == null:
		_hind_armour_on = false
		return
	var h: = a.heli
	if _hind_armour_say <= 0.0:
		_hind_armour_say = 1.0
		print("[hindtest] armour t=%.0f state=%d alt=%.1f range=%.0f HF=%d/%d fired=%d rockets=%d/%d cannon=%d tanks=%d hp=%.0f"
			%[_hind_armour_t, h.state, h._alt, near, h.hellfires, h.hellfires_max, 
			h.hellfires_fired, h.rockets, h.rockets_max, h.bursts, alive, a.hp])
	if alive == 0 or _hind_armour_t > 90.0 or a.dead:
		print("[hindtest] armour DONE t=%.0f: %d of 3 tanks left, %d Hellfires fired, %d rockets, the Apache %s"
			%[_hind_armour_t, alive, h.hellfires_fired, h.fired, 
			"DOWN" if a.dead else "flying"])
		_hind_armour_on = false









func _hind_door_begin(mine: Vehicle, half: float) -> void :
	_hind_door_at = mine
	_hind_door_on = true
	_hind_door_men.clear()
	var c: = Vector3(half * 0.18, 0.0, half * 0.12)
	for i in 6:
		var p: = c + Vector3(float(i % 3) * 5.0 - 5.0, 0.0, float(i / 3) * 5.0)
		if map != null and map.is_vehicle_blocked(p):
			p = c
		var b: = spawn_rts_infantry(1, p, SoldierClass.Kind.RIFLEMAN)
		if b != null and b.body != null:
			_hind_door_men.append(b.body)
	if not _hind_door_men.is_empty():
		mine.heli.attack(_hind_door_men[0])
	print("[hindtest] doorgun: %s (%s) ordered onto %d men at %v, %.0f m"
		%[mine.name, mine.heli.airframe_name, _hind_door_men.size(), c, 
		mine.global_position.distance_to(c)])


func _tick_hind_door(delta: float) -> void :
	_hind_door_t += delta
	_hind_door_say -= delta
	var a: = _hind_door_at
	if a == null or not is_instance_valid(a) or a.heli == null or a.heli.door_gun == null:
		_hind_door_on = false
		return
	var up: = 0
	var near: = INF
	for s in _hind_door_men:
		if is_instance_valid(s) and not (s as Soldier).dead and not (s as Soldier).downed:
			up += 1
			near = minf(near, a.global_position.distance_to((s as Soldier).global_position))
	var dg = a.heli.door_gun
	if _hind_door_say <= 0.0:
		_hind_door_say = 1.0
		print("[hindtest] doorgun t=%.0f state=%d alt=%.1f range=%.0f firing=%s belts=%d/%d rounds=%d hits=%d bursts=%d men=%d hp=%.0f"
			%[_hind_door_t, a.heli.state, a.heli._alt, near, str(dg.firing()), 
			int(dg.guns[0]["belt"]) if dg.guns.size() > 0 else 0, 
			int(dg.guns[1]["belt"]) if dg.guns.size() > 1 else 0, 
			dg.rounds, dg.hits, dg.bursts, up, a.hp])
	if up == 0 or _hind_door_t > 60.0 or a.dead:
		print("[hindtest] doorgun DONE t=%.0f: %d of %d men up, %d rounds, %d hits, %d bursts, the Black Hawk %s"
			%[_hind_door_t, up, _hind_door_men.size(), dg.rounds, dg.hits, dg.bursts, 
			"DOWN" if a.dead else "flying"])
		_hind_door_on = false








func _tick_hind_kill(delta: float) -> void :
	_hind_kill -= delta
	if _hind_kill > 0.0:
		return
	_hind_kill = 0.0
	for v: Vehicle in vehicles:
		if not is_instance_valid(v) or v.dead or v.heli == null:
			continue
		if not v.heli.airborne():
			continue
		print("[hindtest] rocket into %s at %.1f m (hp %.0f)" % [v.name, 
			v.global_position.y, v.hp])
		v.take_blast(Vehicle.ROCKET_ARMOUR, 
			v.global_position - v.global_transform.basis.z * -12.0
			+ v.global_transform.basis.x * 9.0)
		print("[hindtest] ...hp %.0f, %s, %s" % [v.hp, 
			"DAMAGED" if v.heli.damaged() else "not damaged", 
			"CRASHING" if v.dead else "still flying"])
		_hind_hits_left -= 1
		if _hind_hits_left > 0:
			_hind_kill = _hind_hit_gap
		return



func _hind_lift_begin(mine: Vehicle) -> void :
	_hind_lift_hull = mine
	_hind_lift_on = true
	_hind_lift_stage = 0
	_hind_lift_t = 0.0
	_hind_lift_crash = _hindtest_mode == "ropecrash"
	_hind_lift_chaos = _hindtest_mode == "chaos"
	_hind_leave = _hindtest_mode == "climbleave"
	_hind_leave_watch = false
	_hind_lift_max_ropes = 0
	if mine.bay == null:
		print("[hindtest] lift: the Hind has NO BAY")
		_hind_lift_on = false
		return


	var men: Array = []
	for s: Soldier in soldiers:
		if s.dead or s.downed or s.team != 0 or s.brain == null or s.carrier != null:
			continue
		men.append(s)
	men.sort_custom(_nearer_centre)
	var took: = 0
	for s: Soldier in men:
		if took >= TroopBay.HIND_CAPACITY:
			break
		if mine.bay.order_aboard(s):
			took += 1
	_hind_lift_want = took
	print("[hindtest] lift: %d men told to board; the aircraft is on its pad %.0f m away"
		%[took, mine.global_position.distance_to(
			men[0].global_position if not men.is_empty() else Vector3.ZERO)])






func _hind_select_probe(h: Vehicle) -> void :
	var cam: = view_camera()
	if command == null or cam == null:
		print("[hindtest] select: no command layer or camera -- skipped")
		return
	var p: Vector2 = cam.unproject_position(h.global_position + Vector3.UP * 1.2)
	command._box_select(p - Vector2(90, 90), p + Vector2(90, 90), false)
	var boxed_men: int = command.selected_men.size()
	var boxed_hulls: int = command.selected_vehicles.size()
	Input.warp_mouse(p)
	var clicked = command._man_under_mouse()
	print("[hindtest] select: a box over the Hind with %d inside takes %d men and %d vehicles; a click on it finds %s"
		%[h.bay.inside.size(), boxed_men, boxed_hulls, 
		"NO MAN" if clicked == null else "A MAN"])
	command.selected_men.clear()
	command.selected_vehicles.clear()


func _hind_say_leave() -> bool:
	_hind_lift_say -= 0.0
	if _hind_lift_say <= 0.0:
		_hind_lift_say = 1.5
		return true
	return false


func _nearer_centre(a: Soldier, b: Soldier) -> bool:
	return a.global_position.length_squared() < b.global_position.length_squared()


func _tick_hind_lift(delta: float) -> void :
	var h: = _hind_lift_hull
	if h == null or not is_instance_valid(h) or h.heli == null:
		_hind_lift_on = false
		return
	_hind_lift_t += delta
	_hind_lift_say -= delta
	var half: float = arena.half if arena != null else 100.0



	var far: = Vector3(half * 0.15, 0.0, - half * 0.62)
	match _hind_lift_stage:
		0:
			if _hind_lift_say <= 0.0:
				_hind_lift_say = 3.0


				var near_hull: = 1000000000.0
				for v: Vehicle in vehicles:
					if is_instance_valid(v) and v.heli == null and h.heli._lz != Vector3.INF:
						near_hull = minf(near_hull, Vector2(v.global_position.x - h.heli._lz.x, 
							v.global_position.z - h.heli._lz.z).length())
				print("[hindtest] lift: gathering %.0fs -- state=%d alt=%.1f inside=%d climbing=%d claims=%s ropes=%s nearest hull %.0f m"
					%[_hind_lift_t, h.heli.state, h.heli._alt, h.bay.inside.size(), 
					h.bay.climbing(), str(h.bay.has_claims()), 
					str(h.bay.rope_active()), near_hull])
			_hind_lift_max_ropes = maxi(_hind_lift_max_ropes, h.bay.climbing())
			if _hind_leave and h.bay.inside.size() >= 3 and h.bay.climbing() >= 1:
				var walking: = 0
				for s: Soldier in h.bay.claimed:
					walking += 1
				print("[hindtest] lift: ORDERED AWAY at %.0fs with %d inside, %d on the ropes, %d still walking to it"
					%[_hind_lift_t, h.bay.inside.size(), h.bay.climbing(), walking])
				_hind_leave_at = h.global_position
				_hind_leave_watch = true
				_hind_leave_t = 0.0
				_hind_lift_max_ropes = 0
				h.heli.order_to(far)
				_hind_lift_stage = 1
				_hind_lift_t = 0.0
			elif (h.bay.inside.size() >= _hind_lift_want and h.bay.climbing() == 0)\
			or (_hind_lift_t > 90.0 and h.bay.inside.size() > 0 and h.bay.climbing() == 0):
				print("[hindtest] lift: %d of %d aboard after %.0fs (up to %d climbing at once) -- sending it across the map"
					%[h.bay.aboard(), _hind_lift_want, _hind_lift_t, _hind_lift_max_ropes])
				_hind_lift_max_ropes = 0
				_hind_select_probe(h)
				h.heli.order_to(far)
				_hind_lift_stage = 1
				_hind_lift_t = 0.0
			elif _hind_lift_t > 110.0:
				print("[hindtest] lift: NOBODY BOARDED in %.0fs (state=%d claims=%s)"
					%[_hind_lift_t, h.heli.state, str(h.bay.has_claims())])
				_hind_lift_on = false
		1:
			if _hind_leave_watch:
				_hind_leave_t += delta
				if h.bay.climbing() == 0:
					var sp: = Vector2(h.heli._vel.x, h.heli._vel.z).length()
					print("[hindtest] lift: last climber in %.1fs after leaving -- aircraft %.0f m from the pickup at alt %.1f doing %.1f m/s; %d inside; ropes %s"
						%[_hind_leave_t, Vector2(h.global_position.x - _hind_leave_at.x, 
						h.global_position.z - _hind_leave_at.z).length(), h.heli._alt, sp, 
						h.bay.inside.size(), "coming in" if h.bay.rope_active() else "in"])
					_hind_leave_watch = false
				elif _hind_say_leave():
					print("[hindtest] lift: in flight with %d on the ropes -- alt %.1f, %.1f m/s"
						%[h.bay.climbing(), h.heli._alt, 
						Vector2(h.heli._vel.x, h.heli._vel.z).length()])
			if _hind_lift_chaos and not h.dead and _hind_lift_t > 6.0:
				print("[hindtest] lift: TWO ROCKETS into it in transit with %d aboard, at %.1f m"
					%[h.bay.aboard(), h.global_position.y])
				var from: Vector3 = h.global_position + h.global_transform.basis.x * 14.0
				h.take_blast(Vehicle.ROCKET_ARMOUR, from)
				h.take_blast(Vehicle.ROCKET_ARMOUR, from)
				_hind_chaos_t = 1.2
			elif _hind_lift_chaos and h.dead:
				_hind_chaos_t -= delta
				if _hind_chaos_t <= 0.0:
					print("[hindtest] lift: falling -- DISMOUNT ordered at %.1f m with %d aboard"
						%[h.global_position.y, h.bay.aboard()])
					h.bay.unload(Vector3.INF)
					_hind_lift_stage = 2
					_hind_lift_t = 0.0
			elif h.dead:
				print("[hindtest] lift: SHOT DOWN on the way, %.0fs into the leg with %d aboard"
					%[_hind_lift_t, h.bay.aboard()])
				_hind_lift_on = false
			elif h.heli.state == Helicopter.State.HOVER and not h.heli.has_orders():
				print("[hindtest] lift: arrived after %.0fs with %d aboard -- unload"
					%[_hind_lift_t, h.bay.aboard()])
				h.bay.unload(Vector3.INF)
				_hind_lift_stage = 2
				_hind_lift_t = 0.0
			elif _hind_lift_t > 70.0:
				print("[hindtest] lift: NOT ARRIVED after %.0fs (state=%d dest=%v)"
					%[_hind_lift_t, h.heli.state, h.heli.dest])
				_hind_lift_on = false
		2:
			_hind_lift_max_ropes = maxi(_hind_lift_max_ropes, h.bay.on_ropes())
			if _hind_lift_say <= 0.0:
				_hind_lift_say = 1.0
				print("[hindtest] lift: roping %.1fs -- state=%d alt=%.1f inside=%d on_ropes=%d ropes=%s"
					%[_hind_lift_t, h.heli.state, h.heli._alt, h.bay.inside.size(), 
					h.bay.on_ropes(), str(h.bay.rope_active())])
			if _hind_lift_crash and not h.dead and h.bay.on_ropes() >= 2:
				print("[hindtest] lift: TWO ROCKETS into it with %d men on the ropes"
					%h.bay.on_ropes())
				var from: Vector3 = h.global_position + h.global_transform.basis.x * 14.0
				h.take_blast(Vehicle.ROCKET_ARMOUR, from)
				h.take_blast(Vehicle.ROCKET_ARMOUR, from)
				_hind_lift_crash = false
			if h.dead and h.heli.down():
				var alive: = 0
				for s: Soldier in soldiers:
					if s.team == 0 and not s.dead and s.carrier == null:
						alive += 1
				print("[hindtest] lift: it is down, %.1fs after the unload; %d men still counted aboard; %d of ours on their feet"
					%[_hind_lift_t, h.bay.aboard(), alive])
				_hind_lift_on = false
			elif h.bay.aboard() == 0 and h.heli.state != Helicopter.State.ROPING:
				print("[hindtest] lift: everybody on the ground %.1fs after the unload, never more than %d on the ropes at once; aircraft state=%d alt=%.1f"
					%[_hind_lift_t, _hind_lift_max_ropes, h.heli.state, h.heli._alt])
				_hind_lift_on = false
			elif _hind_lift_t > 60.0:
				print("[hindtest] lift: STUCK %.0fs after the unload (state=%d inside=%d on_ropes=%d)"
					%[_hind_lift_t, h.heli.state, h.bay.inside.size(), h.bay.on_ropes()])
				_hind_lift_on = false










var _hind_drop_on: = false
var _hind_drop_t: = 0.0
var _hind_drop_say: = 0.0
var _hind_drop_at: = Vector3.INF
var _hind_drop_hulls: Array = []
var _hind_drop_spots: Array = []
var _hind_drop_men: Array = []
var _hind_drop_given: = false
var _hind_drop_min: = 1000000000.0
var _hind_drop_roped: = [false, false]


func _hind_drop_begin(mine: Vehicle) -> void :
	var half: float = arena.half
	var wing: = spawn_helicopter(0, mine.global_position + Vector3(30.0, 0.0, 0.0), 
		Vector3.INF, mine.kind)
	_hind_drop_hulls = [mine, wing]
	var men: Array = []
	for s: Soldier in soldiers:
		if s.dead or s.downed or s.team != 0 or s.brain == null or s.carrier != null:
			continue
		men.append(s)
	var k: = 0
	for h: Vehicle in _hind_drop_hulls:
		var n: = 0
		while n < 6 and k < men.size():
			var s: Soldier = men[k]
			k += 1


			s.global_position = h.bay.door_point()
			if h.bay.embark(s):
				_hind_drop_men.append([s, h])
				n += 1

	_hind_drop_at = Vector3(half * 0.15, 0.0, - half * 0.62)





	_hindcam = false
	look_at_ground((mine.global_position + _hind_drop_at) * 0.5)
	if command == null:
		print("[hinddrop] no command layer -- skipped")
		return
	command.selected_men.clear()
	command.selected_vehicles = _hind_drop_hulls.duplicate()
	var armed: bool = command._drop_click(mine)
	print("[hinddrop] %d + %d aboard; the right-click on %s arms the drop: %s, %d aircraft waiting"
		%[mine.bay.aboard(), wing.bay.aboard(), mine.name, armed, 
			command._dropping.size()])
	_hind_drop_on = armed
	_hind_drop_t = 0.0


func _tick_hind_drop(delta: float) -> void :
	_hind_drop_t += delta
	var a: Vehicle = _hind_drop_hulls[0]
	var b: Vehicle = _hind_drop_hulls[1]
	if not _hind_drop_given:



		if camera != null and not camera.is_position_behind(_hind_drop_at):
			Input.warp_mouse(camera.unproject_position(_hind_drop_at))
		if _hind_drop_t < 3.0:
			return
		var took: bool = command._commit_drop(_hind_drop_at)
		_hind_drop_given = true
		_hind_drop_spots = [a.heli.dest, b.heli.dest]
		print("[hinddrop] the second click at %v: taken=%s; A to %v, B to %v, %.1f m apart (DROP_SPACING %.0f)"
			%[_hind_drop_at, took, a.heli.dest, b.heli.dest, 
				Vector2(a.heli.dest.x - b.heli.dest.x, 
					a.heli.dest.z - b.heli.dest.z).length(), 
				CommandLayer.DROP_SPACING])
		return
	var apart: = Vector2(a.global_position.x - b.global_position.x, 
		a.global_position.z - b.global_position.z).length()
	var roping: = false
	for i in 2:
		var h: Vehicle = _hind_drop_hulls[i]
		if h.dead:
			continue
		if h.heli.state == Helicopter.State.ROPING:
			if not _hind_drop_roped[i]:
				var sp0: Vector3 = _hind_drop_spots[i]
				print("[hinddrop] %.0fs  %s begins its rope descent %.1f m from its spot, %.0f m from the other"
					%[_hind_drop_t, "AB"[i], Vector2(h.global_position.x - sp0.x, 
						h.global_position.z - sp0.z).length(), apart])
			_hind_drop_roped[i] = true
			roping = true
	if roping and not a.dead and not b.dead:
		_hind_drop_min = minf(_hind_drop_min, apart)
	_hind_drop_say -= delta
	if _hind_drop_say <= 0.0:
		_hind_drop_say = 4.0
		var line: = "[hinddrop] %.0fs" % _hind_drop_t
		for i in 2:
			var h: Vehicle = _hind_drop_hulls[i]
			var sp: Vector3 = _hind_drop_spots[i]
			line += "  %s state=%d alt=%.1f to-spot=%.0f in=%d ropes=%d |" % [
				"AB"[i], h.heli.state, h.global_position.y - h.heli.ground_here(), 
				Vector2(h.global_position.x - sp.x, h.global_position.z - sp.z).length()
					if sp != Vector3.INF else -1.0, 
				h.bay.aboard(), h.bay.on_ropes()]
		print(line + "  apart %.0f m" % apart)
	var landed: = 0
	var off: = [0.0, 0.0]
	var n: = [0, 0]
	for rec in _hind_drop_men:
		var s: Soldier = rec[0]
		if s.dead or s.carrier != null:
			continue


		if rec.size() < 3:
			rec.append(s.global_position)
		landed += 1
		var i: = _hind_drop_hulls.find(rec[1])
		var sp2: Vector3 = _hind_drop_spots[i]
		if sp2 == Vector3.INF:
			continue
		var lp: Vector3 = rec[2]
		off[i] += Vector2(lp.x - sp2.x, lp.z - sp2.z).length()
		n[i] += 1
	var settled: = a.bay.aboard() == 0 and b.bay.aboard() == 0\
	and a.bay.on_ropes() == 0 and b.bay.on_ropes() == 0
	if settled or _hind_drop_t > 150.0:
		print("[hinddrop] %s at %.0fs: %d of %d men on the ground; A roped=%s, its men %.1f m from its spot on average; B roped=%s, %.1f m; closest while roping %.0f m (SEP_R %.0f)"
			%["DONE" if settled else "NOT DONE", _hind_drop_t, landed, 
				_hind_drop_men.size(), _hind_drop_roped[0], 
				off[0] / maxf(float(n[0]), 1.0), _hind_drop_roped[1], 
				off[1] / maxf(float(n[1]), 1.0), _hind_drop_min, Helicopter.SEP_R])
		_hind_drop_on = false








var _structtest: = ""
var _struct_wait: = 0.0
var _struct_hull: Vehicle = null
var _struct_target = null
var _struct_t: = 0.0
var _struct_say: = 0.0
var _struct_hp0: = 0.0


func _struct_test() -> void :
	var mode: = _structtest
	_structtest = ""
	if supply == null:
		print("[structtest] needs --mode=rts")
		return
	var host: Node3D = null
	for f in supply.fobs:
		if is_instance_valid(f) and int(f.team) != 0 and float(f.hp) > 0.0:
			host = f
			break
	if host == null:
		print("[structtest] no enemy base standing")
		return
	_struct_target = StructureDamage.Target.new(host)

	var away: = Vector3( - host.global_position.x, 0.0, - host.global_position.z)
	if away.length_squared() < 1.0:
		away = Vector3.FORWARD
	away = away.normalized()



	var standoff: float = {"grad": 110.0, "hind": 260.0}.get(mode, 60.0)
	var at: Vector3 = host.global_position + away * standoff
	var kinds: = {"bmp": Vehicle.Kind.BMP, "bradley": Vehicle.Kind.BRADLEY, 
		"leopard": Vehicle.Kind.LEOPARD, "tank": Vehicle.Kind.TANK, 
		"t90": Vehicle.Kind.T90, 
		"grad": Vehicle.Kind.GRAD}
	if mode == "hind":
		_struct_hull = spawn_helicopter(0, at)
	else:
		_struct_hull = spawn_rts_vehicle(0, at, int(kinds.get(mode, Vehicle.Kind.BMP)))
	_struct_hp0 = float(host.hp)
	var can: bool = _struct_hull.can_attack(_struct_target)
	var took: bool = _struct_hull.attack(_struct_target)
	print("[structtest] %s at %.0f m from %s (hp %.0f): can_attack=%s attack=%s"
		%[_struct_hull.name, _struct_hull.global_position.distance_to(
			host.global_position), host.name, _struct_hp0, can, took])
	_struct_t = 0.0
	_struct_say = 0.0


func _tick_struct_test(delta: float) -> void :
	if _structtest != "":

		_struct_wait += delta
		if _struct_wait >= 1.5:
			_struct_test()
		return
	if _struct_hull == null or _struct_target == null:
		return
	_struct_t += delta
	_struct_say -= delta


	var host = _struct_target.host
	var up: bool = _struct_target.standing()
	var v: = _struct_hull
	if _struct_say <= 0.0 or not up or v.dead:
		_struct_say = 5.0
		var shots: = 0
		if v.heli != null:
			shots = v.heli.fired
		elif v.launcher != null:
			shots = GradLauncher.ROUNDS - v.launcher.rounds
		else:
			shots = v.rounds_fired()
		var alive: = is_instance_valid(host)
		print("[structtest] %.0fs  hp %.0f of %.0f  %s  %.0f m  rounds=%d  attacking=%s%s"
			%[_struct_t, float(host.hp) if alive else 0.0, 
				_struct_hp0, "DEAD" if v.dead else "up", 
				v.global_position.distance_to(host.global_position) if alive
					else -1.0, shots, 
				v.attacking(), "" if up else "  -- DOWN"])
	if not up or v.dead or _struct_t > 90.0:
		_struct_hull = null


func _tick_hind_pair(delta: float) -> void :
	_hind_pair_t += delta
	_hind_pair_say -= delta
	var mine: Array[Vehicle] = []
	for v: Vehicle in vehicles:
		if is_instance_valid(v) and not v.dead and v.heli != null and v.team == 0:
			mine.append(v)
	if mine.size() < 2:
		print("[hindtest] pair: fewer than two aircraft left")
		_hind_pair_on = false
		return
	var a: = mine[0]
	var b: = mine[1]
	if a.heli.airborne() and b.heli.airborne():
		var d: = Vector2(a.global_position.x - b.global_position.x, 
			a.global_position.z - b.global_position.z).length()
		_hind_pair_min = minf(_hind_pair_min, d)
		if _hind_pair_say <= 0.0:
			_hind_pair_say = 2.0
			print("[hindtest] pair %.0fs: sep=%.1f m (min %.1f) alt=%.1f/%.1f states=%d/%d"
				%[_hind_pair_t, d, _hind_pair_min, a.heli._alt, b.heli._alt, 
				a.heli.state, b.heli.state])
	var both_there: = a.heli.state == Helicopter.State.HOVER\
	and b.heli.state == Helicopter.State.HOVER\
	and not a.heli.has_orders() and not b.heli.has_orders()
	if (both_there and _hind_pair_t > 10.0) or _hind_pair_t > 60.0:
		print("[hindtest] pair: closest approach %.1f m (SEP_R %.0f, disc %.1f) after %.0fs -- %s"
			%[_hind_pair_min, Helicopter.SEP_R, Helicopter.ROTOR_R * 2.0, 
			_hind_pair_t, "OK" if _hind_pair_min > Helicopter.ROTOR_R * 2.0
			else "TOO CLOSE"])
		_hind_pair_on = false












func _tick_hind_click(delta: float) -> void :
	_hind_click -= delta
	if _hind_click > 0.0:
		return
	if command == null or camera == null or arena == null:
		return
	var hind: Vehicle = null
	for v: Vehicle in vehicles:
		if is_instance_valid(v) and not v.dead and v.heli != null and v.team == 0:
			hind = v
			break
	if hind == null:



		print("[hindtest] no aircraft left -- it was shot down on leg %d"
			%_hind_click_step)
		_hind_click_on = false
		return


	var on_screen: Vector3 = hind.global_position + Vector3.UP * 1.2
	if not camera.is_position_behind(on_screen):
		Input.warp_mouse(camera.unproject_position(on_screen))
	var picked: Vehicle = command._vehicle_under_mouse()



	if (picked == hind) != _hind_click_picked:
		_hind_click_picked = picked == hind
		print("[hindtest] pick: %s" % ("SELECTED" if _hind_click_picked
			else "MISSED -- the click does not reach a flying aircraft"))
	if picked == hind:
		command.selected_vehicles = [hind]


	var half: float = arena.half * 0.45
	var spots: = [Vector3(half, 0.0, half), Vector3( - half, 0.0, half), 
		Vector3( - half, 0.0, - half), Vector3(half, 0.0, - half)]
	var want: Vector3 = spots[_hind_click_step % spots.size()]
	var d: = Vector2(want.x - hind.global_position.x, 
		want.z - hind.global_position.z).length()
	if _hind_click_sent and d <= Helicopter.ARRIVE * 1.6:
		print("[hindtest] leg %d ARRIVED (%.1f m off, %.0fs)"
			%[_hind_click_step, d, _hind_click_t])
		_hind_click_step += 1
		_hind_click_sent = false
		_hind_click_t = 0.0
		return
	if not _hind_click_sent:
		command._order_vehicles_to(want)
		print("[hindtest] leg %d ordered to %v (%.0f m away)"
			%[_hind_click_step, want, d])
		_hind_click_sent = true
		_hind_click_t = 0.0
		return
	_hind_click_t += delta


	if _hind_click_t > 6.0:
		print("[hindtest] leg %d NOT REACHED after %.0fs -- %.1f m off, dest=%v state=%d"
			%[_hind_click_step, _hind_click_t, d, hind.heli.dest, 
			hind.heli.state])
		_hind_click_t = 0.0

















func _grad_test() -> void :
	var given: = 0
	for v: Vehicle in vehicles:
		if not is_instance_valid(v) or v.dead or v.launcher == null:
			continue
		if not v.launcher.ready():
			continue


		if v.launcher is HeavyArtilleryLauncher and v.player:
			v.launcher.deploy()






		var to: = Vector3.ZERO
		var flat_at: = Vector3(v.global_position.x, 0.0, v.global_position.z)
		if v.global_position.length() < GradLauncher.min_range() * 1.2:
			to = v.global_position - v.global_transform.basis.z * (GradLauncher.min_range() * 1.8)
		elif flat_at.length() > v.launcher.reach_max() * 0.9:
			to = flat_at - flat_at.normalized() * v.launcher.reach_max() * 0.8
		if v.launcher.fire_mission(to, GradLauncher.SHEAF_MIN * 1.6):
			given += 1
		else:
			push_warning("[gradtest] %s refused: %s"
				%[v.name, v.launcher.refusal(to)])
	if given == 0:
		return
	_gradtest = false
	print("[gradtest] %d batteries firing on the centre" % given)




func _range_test() -> void :
	if command == null:
		return
	for v: Vehicle in vehicles:
		if is_instance_valid(v) and not v.dead and v.team == 0\
		and v.launcher != null:
			if command.selected_vehicles != [v]:
				command.selected_vehicles = [v]
			return








func _army_test() -> void :
	if army_menu == null:
		push_warning("[armytest] no armies screen -- it is built with the "
			+ "front end, so this flag has to keep that built")
		_armytest = false
		return
	_armytest = false
	if menu != null:
		menu.visible = false
	army_menu.open(cfg)







func _req_test() -> void :
	if loadout_menu == null:




		push_warning("[reqtest] no requisition screen -- it is built with the "
			+ "front end, so this flag has to keep that built")
		_reqtest = false
		return
	_reqtest = false
	var c: = cfg.duplicate_config()
	c.mode = MatchConfig.Mode.OPERATION
	_pending_cfg = c



	if menu != null:
		menu.visible = false
	loadout_menu.open(c)
	print("[reqtest] requisition open")


















func _mortar_test() -> void :
	if soldiers.is_empty() or arena == null:
		return
	_mortartest = false
	_mortarcam = true
	var home: = _home(0)
	var inward: = _inward(0)

	var at: Vector3 = home + inward * 8.0
	var brain: = spawn_rts_infantry(0, _free_spot(at), SoldierClass.Kind.MORTAR)
	if brain == null:
		push_warning("[mortartest] no detachment could be spawned")
		return
	var team_of: MortarTeam = brain.body.mortar_team as MortarTeam
	if team_of == null:
		push_warning("[mortartest] the pair was spawned and never married")
		return
	if _mortartest_idle:
		print("[mortartest] detachment at %.0f,%.0f with no mission: left to settle"
			%[at.x, at.z])
		return
	var to: Vector3 = at + inward * _mortartest_range
	if not team_of.fire_mission(to):
		push_warning("[mortartest] mission refused: %s" % team_of.refusal(to))
		return
	print("[mortartest] detachment at %.0f,%.0f firing %.0f m onto %.0f,%.0f"
		%[at.x, at.z, _mortartest_range, to.x, to.z])






func _follow_mortar() -> void :
	for t: MortarTeam in mortars:
		if not is_instance_valid(t) or t.no1 == null or not is_instance_valid(t.no1):
			continue
		if t.state == MortarTeam.State.IDLE:
			continue
		_cam_pivot.position = t.no1.global_position
		return


















func _hind_report() -> String:
	var owned: = 0
	var up: = 0
	var rkt: = 0
	var load: = 0
	var runs: = 0
	var shot: = 0
	var top: = 0.0
	for v: Vehicle in vehicles:
		if not is_instance_valid(v) or v.heli == null:
			continue
		owned += 1
		if v.dead:
			continue
		if v.heli.airborne():
			up += 1
		rkt += v.heli.rockets
		load += v.heli.rockets_max
		runs += v.heli.passes
		shot += v.heli.fired
		top = maxf(top, v.global_position.y)
	if owned == 0:
		return ""
	return "[hind] air=%d/%d rkt=%d/%d runs=%d fired=%d alt=%.0fm" % [
		up, owned, rkt, load, runs, shot, top]









func _aa_report() -> String:
	var tr: = 0
	var th: = 0
	var lr: = 0
	var struck: = 0
	var jinks: = 0
	for v: Vehicle in vehicles:
		if not is_instance_valid(v):
			continue
		tr += v.air_rounds
		th += v.air_hits
		if v.heli != null:
			struck += v.heli.fire_hits
			jinks += v.heli.flinches
	for sd: Soldier in soldiers:
		if sd.brain != null:
			lr += sd.brain.aa_rounds
	if tr == 0 and lr == 0 and struck == 0:
		return ""
	return "[aa] tech=%d/%d lmg=%d struck=%d flinch=%d" % [th, tr, lr, struck, jinks]







func _mortar_report() -> String:
	var teams: = 0
	var serving: = 0
	var missions: = 0
	var shot: = 0
	var left: = 0
	for t: MortarTeam in mortars:
		if not is_instance_valid(t):
			continue
		teams += 1
		if t.state != MortarTeam.State.IDLE:
			serving += 1
		missions += t.missions
		shot += t.fired
		left += t.rounds
	return "[mortar] teams=%d/%d missions=%d fired=%d rounds=%d" % [
		serving, teams, missions, shot, left]















func _roof_cam() -> void :
	if _roof_target == null or not is_instance_valid(_roof_target.roof):
		if arena == null or arena.buildings.is_empty():
			return
		_roof_target = arena.buildings[0]
		var i: = 0
		for s in soldiers:
			if s.dead or s.team != 0:
				continue
			s.global_position = _roof_target.centre + Vector3(
				float(i % 3) * 1.4 - 1.4, 0.2, float(i / 3) * 1.4 - 1.4)
			i += 1
			if i >= 4:
				break
	look_at_ground(_roof_target.centre)























func _wall_test(_delta: float) -> void :
	if command == null or trench == null or walls == null:
		return
	if not _wall_staked:
		if _wall_t < 0.5:
			return
		_wall_staked = true
		var men: Array = command.my_squads()
		if men.is_empty():
			return
		var here: Vector3 = men[0].centre()



		var out: = (_enemy_bearing(0) * 9.0)
		var c0: = trench.cell_of(here + out)
		var across: = Vector2i(1, 0) if absf(out.x) < absf(out.z)\
		else Vector2i(0, 1)
		var n: = 0
		for i in range(-3, 4):
			if trench.plan_job(c0 + across * i, TrenchNet.JOB_WALL, 0):
				n += 1
		_wall_focus = trench.centre_of(c0)












		command.selected_men = []
		for m in men[0].members:
			if is_instance_valid(m) and m.body != null and not m.body.dead:
				command.selected_men.append(m)
		command._build_click(c0)
		print("[wall] staked %d cells, %d men ordered onto it"
			%[n, command.selected_men.size()])
		return
	if _wall_focus != Vector3.INF:
		look_at_ground(_wall_focus)

	if _walltest == "hit" and walls.tally().x > 0 and _wall_t > 26.0:
		var beat: = int((_wall_t - 26.0) / 3.0)
		if beat > _wall_shots and _wall_shots < 3:
			_wall_shots = beat
			on_explosion(_wall_focus + Vector3(0.0, 0.4, 0.0), 0, 
				Vector3.UP, 1.0, ExplosionFX.Kind.ROCKET)


var _wall_shots: = 0



func _enemy_bearing(team: int) -> Vector3:
	var away: = Vector3.ZERO
	var n: = 0
	for s in soldiers:
		if s.team == team or s.dead:
			continue
		away += s.global_position
		n += 1
	if n == 0:
		return Vector3.FORWARD
	away /= float(n)
	var here: = Vector3.ZERO
	var m: = 0
	for s in soldiers:
		if s.team != team or s.dead:
			continue
		here += s.global_position
		m += 1
	if m == 0:
		return Vector3.FORWARD
	var d: = (away - here / float(m))
	d.y = 0.0
	return d.normalized() if d.length() > 0.01 else Vector3.FORWARD









func _badge_test() -> void :
	if command == null or squads.is_empty():
		return
	var mine: Array = command.my_squads()
	if mine.is_empty():
		return
	var sq = mine[0]
	command.selected = 0
	command.squad_held = true
	command.selected_men = []
	for m in sq.members:
		if is_instance_valid(m) and m.body != null and not m.body.dead:
			command.selected_men.append(m)
	for v in command.my_vehicles():
		command.selected_vehicles = [v]
		break
	_badge_target = sq
	print("[badge] holding %d men, %d hulls"
		%[command.selected_men.size(), command.selected_vehicles.size()])



var _badge_target = null









func _unit_view_test() -> void :
	if command == null or squads.is_empty():
		return
	var want: int = int(_unitview_t / UNITVIEW_STEP)
	if want == _unitview_step:
		return
	_unitview_step = want
	if _unitview == "hull":



		if command.selected_vehicles.is_empty():
			for v in command.my_vehicles():
				command.selected_vehicles = [v]
				command.selected_men = []
				command.squad_held = false
				break
	elif command.selected_men.is_empty():
		var mine: Array = command.my_squads()
		if mine.is_empty():
			return
		var pick = null
		var any = null
		for m in mine[0].members:
			if not is_instance_valid(m) or m.body == null or m.body.dead:
				continue
			if any == null:
				any = m
			if _unit_view_clear(m.body):
				pick = m
				break
		if pick == null:
			pick = any
		if pick == null:
			return
		command.selected = 0
		command.squad_held = false
		command.selected_men = [pick]
		command.selected_vehicles = []
	var to: = _camera_unit_target()
	if to == null:
		return

	if _unitview == "first" or _unitview == "third":
		if unit_view_mode() == UnitCam.Mode.OFF:
			cycle_unit_view(to)
			if _unitview == "third":
				cycle_unit_view(to)
	else:
		cycle_unit_view(to)
	print("[unitview] %5.1f s  mode=%d  %s"
		%[_unitview_t, unit_view_mode(), 
			"" if to == null else str(to.name)])



func _unit_view_clear(s: Soldier) -> bool:
	var eye: Vector3 = s.eye_position()
	var dir: Vector3 = s.desired_facing
	if dir.length_squared() < 0.001:
		dir = - s.global_transform.basis.z
	var space: = s.get_world_3d().direct_space_state
	if space == null:
		return true
	var q: = PhysicsRayQueryParameters3D.create(eye, 
		eye + dir.normalized() * 4.0, Soldier.LAYER_WORLD, [s.get_rid()])
	q.collide_with_areas = false
	return space.intersect_ray(q).is_empty()



func _camera_unit_target() -> Node3D:
	if command == null:
		return null
	for m in command.selected_men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
			return m.body
	for v in command.selected_vehicles:
		if is_instance_valid(v):
			return v
	return null








func _attack_test() -> void :
	if command == null or squads.is_empty():
		return
	var mine: Array = command.my_squads()
	if mine.is_empty():
		return
	var sq = mine[0]
	command.selected = 0
	command.squad_held = true
	command.selected_men = []
	for m in sq.members:
		if is_instance_valid(m) and m.body != null and not m.body.dead:
			command.selected_men.append(m)




	command.selected_vehicles = []
	for v in command.my_vehicles():
		command.selected_vehicles = [v]
		break
	if command.selected_men.is_empty():
		return
	if _attacktest_wall:
		_attack_test_wall(sq)
		return





	var here: Vector3 = sq.centre()
	var bearing: Vector3 = (sq.objective - here)
	bearing.y = 0.0
	if bearing.length_squared() < 1.0:
		bearing = Vector3.FORWARD
	bearing = bearing.normalized()
	var them: Array = []
	for s in soldiers:
		if s.dead or s.downed or s.team == 0 or s == _attack_hover\
		or s == _attack_mark:
			continue
		them.append(s)
		if them.size() >= 2:
			break
	if them.size() < 2:
		return
	for i in them.size():
		var s: Soldier = them[i]
		s.global_position = here + bearing * 13.0\
		+ bearing.cross(Vector3.UP) * (float(i) * 11.0 - 5.5)





		s.visible = true
	_attack_hover = them[0]
	_attack_mark = them[1]
	_attack_focus = here + bearing * 7.0

	var mark = _attack_mark
	if _attacktest_armour:



		var ours: Vehicle = command.selected_vehicles[0]\
		if not command.selected_vehicles.is_empty() else null
		var foe: Vehicle = null
		for v: Vehicle in vehicles:
			if is_instance_valid(v) and not v.dead and v.team != 0:
				foe = v
				break
		if ours != null and foe != null:
			foe.global_position = ours.global_position + bearing * 44.0
			foe.stop()
			mark = foe
			_attack_focus = ours.global_position + bearing * 22.0
	if _attacktest_hind:


		if _attack_hind == null or not is_instance_valid(_attack_hind)\
		or _attack_hind.dead:
			_attack_hind = spawn_helicopter(0, here - bearing * 16.0, bearing)
		command.selected_men = []
		command.squad_held = false
		command.selected_vehicles = [_attack_hind]
		_attack_focus = here - bearing * 1.5
	command._attack_click(mark)
	print("[attack] %d men and %d hulls holding, hovering %s, attacking %s"
		%[command.selected_men.size(), command.selected_vehicles.size(), 
			_attack_hover.name, mark.name])














var _fobtest: = false
var _fob_t: = 0.0
var _fob_stage: = 0
var _fob_base: Fob = null
var _fob_shed: Facility = null
var _fob_spot: = Vector3.INF


func _fob_test() -> void :
	if supply == null or command == null:
		return
	match _fob_stage:
		0:
			if _fob_t < 0.6:
				return
			_fob_stage = 1
			_end_intro()
			var men: Array = command.my_squads()
			var near: Vector3 = men[0].centre() if not men.is_empty() else Vector3.ZERO
			supply.credit(0, 3000.0)
			var at: = _fob_site(near)
			_fob_base = supply.build_fob(at, 0) if at != Vector3.INF else null
			if _fob_base == null:
				print("[fobtest] no base could be put down near the section")
				_fobtest = false
				return
			_fob_base._raise()



			if trench != null:
				trench.unplan(_fob_base.site_cell)
			var shed_at: = _shed_site(_fob_base.global_position, 
				Facility.Kind.BARRACKS)
			if shed_at != Vector3.INF:
				_fob_shed = supply.build_facility(shed_at, 0, Facility.Kind.BARRACKS)
				if _fob_shed != null:
					_fob_shed._raise()
			look_at_ground(_fob_base.global_position)
			command.selected_fob = _fob_base
			command._fob_menu.open_on(self, _fob_base)
			command._fob_buy(_fob_base)
			print("[fobtest] base at (%.0f, %.0f), shed %s, lorries bought %d, panel %s"
				%[at.x, at.z, "up" if _fob_shed != null else "none", 
					supply.fob_trucks(_fob_base), str(command._fob_menu.is_open())])
		1:
			if _fob_t < 5.0:
				return
			_fob_stage = 2
			command._drop_fob()
			command._ring_chose(CommandLayer.Tool.FACTORY)
			_fob_spot = _shed_site(_fob_base.global_position, Facility.Kind.FACTORY)
			print("[fobtest] factory tool up, a legal spot %s"
				%("found" if _fob_spot != Vector3.INF else "NOT found"))
		2:

			if _fob_spot != Vector3.INF and camera != null\
			and not camera.is_position_behind(_fob_spot):
				Input.warp_mouse(camera.unproject_position(_fob_spot))
			if _fob_t < 6.0:
				return
			if _fob_t < 9.0:
				if command._glow != null and _fob_t < 6.1:
					print("[fobtest] glow %s, build mode %s"
						%[str(command._glow.visible), str(command.build_mode)])
				return
			_fob_stage = 3
			command.build_mode = false
			command._refresh_ghost()
			_fob_base.take_blast(_fob_base.hp + 10.0)
			_fob_base = null
			if _fob_shed != null and is_instance_valid(_fob_shed):
				look_at_ground(_fob_shed.global_position)
		3:
			if _fob_t < 10.5:
				return
			_fob_stage = 4
			var shed_ok: = _fob_shed != null and is_instance_valid(_fob_shed)
			print("[fobtest] base destroyed: shed offline=%s orphaned=%s"
				%[str(shed_ok and not _fob_shed.supplied()), 
					str(shed_ok and _fob_shed.orphaned())])


func _fob_site(near: Vector3) -> Vector3:




	for r: float in [14.0, 22.0, 30.0, 40.0, 52.0, 66.0, 84.0, 104.0, 128.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var p: = near + Vector3(cos(a), 0.0, sin(a)) * r
			if supply.placement_error(p, 0) == "":
				return p
	return Vector3.INF


func _shed_site(base: Vector3, kind: int) -> Vector3:
	for r: float in [16.0, 22.0, 28.0, 34.0, 40.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var p: = base + Vector3(cos(a), 0.0, sin(a)) * r
			if Facility.placement_error(self, p, 0, kind) == "":
				return p
	return Vector3.INF











func _attack_test_wall(sq) -> void :
	if walls == null or trench == null:
		return
	var here: Vector3 = sq.centre()
	var bearing: Vector3 = sq.objective - here
	bearing.y = 0.0
	if bearing.length_squared() < 1.0:
		bearing = Vector3.FORWARD
	bearing = bearing.normalized()
	var across: = Vector2i(1, 0) if absf(bearing.x) < absf(bearing.z)\
	else Vector2i(0, 1)
	var side: = bearing.cross(Vector3.UP)




	var c0: = Vector2i(-9999, -9999)
	for dist: float in [26.0, 32.0, 20.0, 38.0, 44.0]:
		for lat: float in [0.0, 9.0, -9.0, 18.0, -18.0, 27.0, -27.0]:
			var c: = trench.cell_of(here + bearing * dist + side * lat)
			var ok: = 0
			for i in range(-3, 4):
				if walls.can_place(c + across * i):
					ok += 1
			if ok >= 6 and walls.can_place(c):
				c0 = c
				break
		if c0.x > -9000:
			break
	if c0.x < -9000:
		print("[attack] wall: nowhere in front of the section to raise one")
		_attack_wall_target = WallNet.Target.new(walls, trench.cell_of(here))
		return
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	var raised: = 0
	for i in range(-3, 4):
		var c: Vector2i = c0 + across * i
		if walls.can_place(c) and walls.raise_wall(c, 1):
			raised += 1
			var m: = trench.centre_of(c)
			lo = Vector2(minf(lo.x, m.x), minf(lo.y, m.z))
			hi = Vector2(maxf(hi.x, m.x), maxf(hi.y, m.z))
	if raised > 0:
		rebuild_terrain_near(Rect2(lo - Vector2.ONE * 6.0, 
			hi - lo + Vector2.ONE * 12.0), false)
	_attack_wall_target = walls.target_at(c0)
	if _attack_wall_target == null:
		print("[attack] wall: the middle cell could not be raised")

		_attack_wall_target = WallNet.Target.new(walls, c0)
		return
	var armed: = 0
	for m in command.selected_men:
		if is_instance_valid(m) and m.body != null and m.body.has_rocket():
			armed += 1




	var tank: Vehicle = null
	for v in command.my_vehicles():
		if is_instance_valid(v) and v.is_tank():
			tank = v
			break
	if tank == null:
		tank = spawn_rts_vehicle(0, here - bearing * 6.0
			+ bearing.cross(Vector3.UP) * 9.0, Vehicle.Kind.TANK)
		if tank != null:
			tank.player = true
			tank.stop()
	command.selected_vehicles = [tank] if tank != null else []
	_attack_focus = here.lerp(_attack_wall_target.centre(), 0.5)
	command._attack_click(_attack_wall_target)
	var took: = 0
	for m in command.selected_men:
		if is_instance_valid(m) and m.attacking():
			took += 1
	print("[attack] wall: %d cells raised, %d of %d men carry a rocket, %d took "
		%[raised, armed, command.selected_men.size(), took]
		+ "the order, tank %s" % ("on it" if tank != null and tank.attacking()
			else "none"))





func _attack_wall_hold() -> void :
	if _attack_wall_target == null or camera == null:
		return
	if _attack_wall_target.standing():
		var p: Vector3 = _attack_wall_target.centre() + Vector3.UP * 2.0


		if not camera.is_position_behind(p) and command != null:
			command.stage_pointer = camera.unproject_position(p)
	_attack_say += get_process_delta_time()
	if _attack_say <= 1.0:
		return
	_attack_say = 0.0
	var men: = 0
	var hulls: = 0
	if command != null:
		for m in command.selected_men:
			if is_instance_valid(m) and m.attacking():
				men += 1
		for v in command.selected_vehicles:
			if is_instance_valid(v) and v.attacking():
				hulls += 1
	print("[attack] wall hover=%s standing=%s hits=%d men=%d hulls=%d rockets=%d shells=%d"
		%[str(command != null and command._hover_attack_target() != null), 
			str(_attack_wall_target.standing()), 
			walls.hits_on(_attack_wall_target.cell), men, hulls, 
			rockets_fired, shells_fired])
















func _attack_ready() -> bool:
	if _attacktest_wall:
		return _attack_wall_target != null
	return _attack_hover != null and is_instance_valid(_attack_hover)\
	and not _attack_hover.dead and not _attack_hover.downed\
	and _attack_mark != null and is_instance_valid(_attack_mark)\
	and not _attack_mark.dead and not _attack_mark.downed


func _attack_test_hold() -> void :
	if _attacktest_wall:
		_attack_wall_hold()
		return
	if not _attack_ready() or camera == null:
		return
	_attack_mark.visible = true
	_attack_hover.visible = true
	var p: Vector3 = _attack_hover.global_position + Vector3.UP * 0.9

	if not camera.is_position_behind(p) and command != null:
		command.stage_pointer = camera.unproject_position(p)



	_attack_say += get_process_delta_time()
	if _attack_say > 1.0:
		_attack_say = 0.0
		var men: = 0
		var hulls: = 0
		if command != null:
			for m in command.selected_men:
				if is_instance_valid(m) and m.attacking():
					men += 1
			for v in command.selected_vehicles:
				if is_instance_valid(v) and v.attacking():
					hulls += 1



		var hp: = "-"
		for v in command.selected_vehicles if command != null else []:
			if is_instance_valid(v) and v.attack_hull != null\
			and is_instance_valid(v.attack_hull):
				hp = "%d" % int(v.attack_hull.hp)
		print("[attack] hover=%s men=%d hulls=%d targethp=%s"
			%[str(command != null and command._hover_attack_target() != null), 
				men, hulls, hp])








































func _fire_risetest() -> void :
	var up: Array[Soldier] = []
	for s in soldiers:
		if not s.dead and not s.downed and s.blast_state == Soldier.Blast.NONE and s.team == 0:
			up.append(s)
		if up.size() >= 5:
			break
	if up.is_empty():
		push_warning("[rise] risetest: nobody left standing to throw")
		return
	var centre: Vector3 = up[0].global_position


	var from: = centre + Vector3(-3.4, 0.0, 0.0)
	for s in up:
		s.knock_back(from + Vector3(0.0, 0.0, s.global_position.z - centre.z), 
			8.8, true, _risetest_fling)
	_melee_watch = centre
	var high: = 0
	for s in up:
		if s.blast_high:
			high += 1
	print("[rise] risetest: threw %d (%d high, tier %.2f) -- %s"
		%[up.size(), high, _risetest_fling, RiseAnim.summary()])







func _fire_aidtest() -> void :
	SELF_AID.tq_always = true
	for team in 2:
		var n: = 0
		for s in soldiers:
			if s.team != team or s.dead or s.downed or s.blast_state != Soldier.Blast.NONE\
			or s.carrier != null or s.on_hull or s.below:
				continue
			var skel: = s.skeleton()
			if skel == null:
				continue
			var bone: = "LeftUpperLeg" if n % 2 == 0 else "RightUpperLeg"
			var bi: = skel.find_bone(bone)
			var ci: = skel.find_bone(bone.replace("Upper", "Lower"))
			if bi < 0 or ci < 0:
				continue
			var g: = skel.global_transform
			var mid: Vector3 = (g * skel.get_bone_global_pose(bi).origin).lerp(
				g * skel.get_bone_global_pose(ci).origin, 0.5)
			var out: = mid - s.global_position
			out.y = 0.0
			out = out.normalized() if out.length_squared() > 0.0001 else Vector3.RIGHT
			SELF_AID.hit(s, mid + out * 0.1, - out)
			if n < 2:
				if s.brain != null and s.brain.has_method("hold_here"):
					s.brain.hold_here()
				s.halt()
				s.set_stance(1.0)
				get_tree().create_timer(0.3).timeout.connect( func() -> void :
					if is_instance_valid(s) and s.aid != null:
						s.aid.resolve_now()
						print("[aid] aidtest: %s begins: %s" % [s.name, s.start_aid()]))
			else:


				s.aid.resolve_now()
				s.take_damage(s.hp + 1.0, null)
				get_tree().create_timer(4.0).timeout.connect( func() -> void :
					if is_instance_valid(s) and s.downed and not s.dead:
						s.revive()
						print("[aid] aidtest: %s brought round" % s.name))
			n += 1
			if n >= 3:
				break




func _fire_ducktest() -> void :



	var up: Array[Soldier] = []
	for s in soldiers:
		if s.dead or s.downed or s.blast_state != Soldier.Blast.NONE\
		or s.carrier != null or s.team != 0:
			continue
		if up.is_empty() or s.global_position.distance_to(up[0].global_position) < 12.0:
			up.append(s)
		if up.size() >= 6:
			break
	if up.is_empty():
		push_warning("[duck] ducktest: nobody standing to frighten")
		return
	var centre: = Vector3.ZERO
	for s in up:
		centre += s.global_position
	centre /= float(up.size())



	var inner: = MortarBomb.LETHAL + 0.88 * (MortarBomb.BLAST - MortarBomb.LETHAL)




	var away: = Vector3(0.0, 0.0, -1.0)
	if camera != null:
		away = - camera.global_transform.basis.z
		away.y = 0.0
		away = away.normalized() if away.length_squared() > 0.01 else Vector3(0.0, 0.0, -1.0)
	var bearings: Array[float] = []
	for k in 12:
		bearings.append(TAU * (float(k) + float(_ducktest_n % 3) * 0.33) / 12.0)
	bearings.sort_custom( func(a: float, b: float) -> bool:
		return absf(Vector3(cos(a), 0.0, sin(a)).dot(away))\
		< absf(Vector3(cos(b), 0.0, sin(b)).dot(away)))
	var at: = Vector3.INF
	for ring in [inner + 1.5, inner + 3.0, inner + 4.5]:
		for a in bearings:
			var p: = centre + Vector3(cos(a), 0.0, sin(a)) * float(ring)
			var clear: = true
			for s in up:
				if Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length() < inner + 1.0:
					clear = false
					break
			if clear:
				at = p
				break
		if at != Vector3.INF:
			break
	_ducktest_n += 1
	if at == Vector3.INF:
		push_warning("[duck] ducktest: no clear bearing round the section")
		return
	at.y = centre.y + Rocket.STANDOFF
	on_explosion(at, 1, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
	apply_blast(at, 1, null, MortarBomb.LETHAL, MortarBomb.BLAST, MortarBomb.DAMAGE, 
		Vehicle.GRENADE_ARMOUR, null, Soldier.FLING_ROCKET)
	_melee_watch = centre
	var ducked: = 0
	var arms: = 0
	for s in up:
		if s.ducking():
			ducked += 1
			if s._duck_arm > 0.0:
				arms += 1
	print("[duck] ducktest: bomb %.1f m off %d men, %d ducked (%d arm up), %d thrown -- %s"
		%[Vector2(at.x - centre.x, at.z - centre.z).length(), up.size(), ducked, arms, 
			up.filter( func(s): return s.blast_state != Soldier.Blast.NONE).size(), 
			DuckAnim.summary()])


func _melee_test_setup() -> void :
	if melee == null:
		return
	var red: Array = []
	var blue: Array = []
	for s in soldiers:
		if s.dead or s.downed or s.brain == null:
			continue
		if s.team == 0:
			blue.append(s)
		else:
			red.append(s)
	var pairs: int = mini(_melee_test_n, mini(blue.size(), red.size()))
	if pairs <= 0:
		push_warning("[melee] meleetest: no opposing pair on the map")
		return




	var centre: Vector3 = blue[0].global_position
	var gap: = Melee.RANGE * 0.8
	for i in pairs:
		var a: Soldier = blue[i]
		var b: Soldier = red[i]
		var at: = centre + Vector3(float(i) * 6.0, 0.0, 0.0)


		var ground: float = a.global_position.y
		a.global_position = Vector3(at.x - gap * 0.5, ground, at.z)
		b.global_position = Vector3(at.x + gap * 0.5, ground, at.z)
		a.halt()
		b.halt()
		a.desired_facing = Vector3.RIGHT
		b.desired_facing = Vector3.LEFT
	_melee_watch = centre + Vector3(float(pairs - 1) * 3.0, 0.0, 0.0)
	print("[melee] meleetest: %d pair(s) stood off at %.2f m" % [pairs, gap])
	print(MeleeAnim.summary(melee.clips()))




























func _surrender_test_setup() -> void :
	if surrender == null:
		push_warning("[surrender] surrendertest: no surrender layer")
		return
	Surrender.always = true
	var c0: Vector3 = _team_centre(0)
	var v: Soldier = null
	var best: = INF
	for s in soldiers:
		if s.team != 1 or s.dead or s.downed or s.brain == null or s.brain.suspended:
			continue




		var k: int = s.cls.kind
		if k == SoldierClass.Kind.MORTAR or k == SoldierClass.Kind.MORTAR_AMMO\
		or k == SoldierClass.Kind.DRONE or s.in_melee or s.carrier != null\
		or s.guarding != null or s.retired:
			continue
		var d: = s.global_position.distance_to(c0)
		if d < best:
			best = d
			v = s
	if v == null:
		push_warning("[surrender] surrendertest: nobody of team 1 to surrender")
		return
	var at: = v.global_position
	var fwd: = - v.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.01 else Vector3.FORWARD

	var ours: Array[Soldier] = []
	for s in soldiers:
		if s.team == 0 and not s.dead and not s.downed and s.brain != null:
			ours.append(s)
	ours.sort_custom( func(a, b): return a.global_position.distance_to(at)\
	< b.global_position.distance_to(at))
	ours = ours.slice(0, mini(3, ours.size()))
	var bearing: = [0.0, 2.2, -2.2]
	for i in ours.size():
		var e: Soldier = ours[i]
		var p: = _free_spot(at + fwd.rotated(Vector3.UP, bearing[i]) * 15.0)
		e.halt()
		e.global_position = p
		e.reset_physics_interpolation()
		e.desired_facing = (at - p).normalized()

	var his: Array[Soldier] = []
	for s in soldiers:
		if s != v and s.team == 1 and not s.dead and not s.downed:
			his.append(s)
	his.sort_custom( func(a, b): return a.global_position.distance_to(at)\
	< b.global_position.distance_to(at))
	var shooter: Soldier = ours[0] if not ours.is_empty() else null
	for i in his.size():
		var s: Soldier = his[i]
		if i < 2:
			s.global_position = _free_spot(at + fwd.rotated(Vector3.UP, 1.2 + i * 2.4) * 1.8)
			s.reset_physics_interpolation()
			s.take_damage(s.hp, shooter)
		elif s.global_position.distance_to(at) < Surrender.MATES_R + 4.0:
			var away: = s.global_position - at
			away.y = 0.0
			away = away.normalized() if away.length_squared() > 0.01 else - fwd
			s.halt()
			s.global_position = _free_spot(at + away * (Surrender.MATES_R + 16.0))
			s.reset_physics_interpolation()
	for e in ours:
		v.brain.note_contact(e)
	v.suppression = maxf(v.suppression, 0.8)


	v.hp = Soldier.MAX_HP
	_surrender_watch = v
	_melee_watch = at
	print("[surrender] surrendertest: %s staged with %d of ours round him" % [
		SoldierClass.TAG[v.cls.kind], ours.size()])










func _talk_test_setup() -> void :
	if surrender == null:
		push_warning("[talk] talktest: no surrender layer")
		return
	Surrender.always = true
	var ours_team: int = player_team
	var home: Vector3 = _home(ours_team)
	if supply != null:
		for f in supply.fobs:
			if is_instance_valid(f) and f.team == ours_team and f.built and f.hp > 0.0:
				home = f.global_position
				break
	var toward: = Vector3.ZERO - home
	toward.y = 0.0
	toward = toward.normalized() if toward.length_squared() > 1.0 else _inward(ours_team)
	var spot: Vector3 = _free_spot(home + toward * 90.0)
	var v: Soldier = null
	var best: = INF
	for s in soldiers:
		if s.team == ours_team or s.dead or s.downed or s.brain == null or s.retired\
		or s.brain.suspended or s.surrendered or s.guarding != null:
			continue
		var k: int = s.cls.kind
		if k == SoldierClass.Kind.MORTAR or k == SoldierClass.Kind.MORTAR_AMMO\
		or k == SoldierClass.Kind.DRONE or s.in_melee or s.carrier != null:
			continue
		var d: = s.global_position.distance_to(spot)
		if d < best:
			best = d
			v = s
	if v == null:
		push_warning("[talk] talktest: nobody of theirs to stage")
		return
	var ours: Array[Soldier] = []
	for s in soldiers:
		if s.team == ours_team and not s.dead and not s.downed and s.brain != null\
		and not s.brain.suspended and s.carrier == null and s.guarding == null\
		and not s.surrendered:
			ours.append(s)
	ours.sort_custom( func(a, b): return a.global_position.distance_to(spot)\
	< b.global_position.distance_to(spot))
	ours = ours.slice(0, mini(3, ours.size()))
	if ours.is_empty():
		push_warning("[talk] talktest: nobody of ours to take him")
		return
	v.halt()
	v.global_position = spot
	v.reset_physics_interpolation()
	v.hp = Soldier.MAX_HP
	var bearing: = [0.0, 2.2, -2.2]
	for i in ours.size():
		var e: Soldier = ours[i]
		var p: = _free_spot(spot + toward.rotated(Vector3.UP, bearing[i]) * 14.0)
		e.halt()
		e.global_position = p
		e.reset_physics_interpolation()
		e.desired_facing = (spot - p).normalized()
		v.brain.note_contact(e)
	_surrender_watch = v
	_melee_watch = spot
	if surrender.force(v):
		_surrender_forced = true
		print("[talk] talktest: %s of theirs staged %.0f m from %s, %d of ours round him, and forced" % [
			SoldierClass.TAG[v.cls.kind], spot.distance_to(home), 
			"our base" if home != _home(ours_team) else "our spawn", ours.size()])
	else:
		print("[talk] talktest: staged but could not be forced (%s)" % surrender.explain(v))


func _escort_test_setup() -> void :
	var mine: Array[Soldier] = []
	for s in soldiers:
		if s.dead or s.downed or s.brain == null or s.team != 0:
			continue
		if s.brain.squad == null:
			continue
		mine.append(s)
	if mine.size() < 5:
		push_warning("[escort] escorttest: %d men of team 0 -- a section of four is the floor for an escort" % mine.size())
		if mine.is_empty():
			return



	var sq = mine[0].brain.squad
	var best: Soldier = null
	var best_d: = -1.0
	var here: Vector3 = sq.centre()
	for s in mine:
		if s.brain.squad != sq:
			continue




		if s.cls.kind == SoldierClass.Kind.MEDIC:
			continue
		var d: float = s.global_position.distance_to(here) + (10.0 if s.brain.has_target() else 0.0)
		if d > best_d:
			best_d = d
			best = s
	if best == null:
		best = mine[0]








	var shooter: Soldier = null
	var shot_d: = 1000000000.0
	for e in soldiers:
		if e.dead or e.downed or e.team == best.team:
			continue
		var d: float = e.global_position.distance_to(best.global_position)
		if d < shot_d:
			shot_d = d
			shooter = e







	best.take_damage(best.hp, shooter)
	_escort_watch = best
	_melee_watch = best.global_position
	print("[escort] escorttest: %s of %d down -- section of %d, %d enemy standing"
		%[SoldierClass.TAG[best.cls.kind], mine.size(), sq.alive().size(), 
			_standing(1)])




func _escort_test_watching() -> bool:
	if _escort_watch != null and is_instance_valid(_escort_watch)\
	and not _escort_watch.dead and _escort_watch.downed:
		return true
	if _escort_watch == null:
		return false
	for sq in squads:
		for e in sq.escort:
			var c = sq.escort[e]
			if c == null or not is_instance_valid(c) or c.body.dead:
				continue
			_escort_watch = c.body
			return true


	return false



func _ride_test() -> void :
	var want: = Vehicle.Kind.TANK
	match _ridetest_kind:
		"apc": want = Vehicle.Kind.APC
		"stryker": want = Vehicle.Kind.STRYKER
		"btr": want = Vehicle.Kind.BTR
		"bmp": want = Vehicle.Kind.BMP
		"technical": want = Vehicle.Kind.TECHNICAL
	var hull: Vehicle = null
	for v: Vehicle in vehicles:
		if v.dead or v.team != 0 or v.bay == null or v.heli != null:
			continue
		if v.kind == want or hull == null:
			hull = v
		if v.kind == want:
			break
	if hull == null:



		push_warning("[ride] no rideable hull of ours on the map")
		return
	var men: Array = []
	for s: Soldier in soldiers:
		if s.dead or s.downed or s.team != 0 or s.brain == null:
			continue
		if s.global_position.distance_to(hull.global_position) > 60.0:
			continue
		men.append(s)
		if men.size() >= hull.bay.top_capacity() + hull.bay.inside_capacity():
			break
	var took: = 0
	for s in men:
		if hull.bay.order_aboard(s):
			took += 1
	_ridetest_hull = hull
	_ride_watch = hull.global_position
	_ride_stage = 0
	_ride_t = 0.0

	hull.stop()
	print("[ride] %d men ordered onto a %s -- %d inside, %d on the outside"
		%[took, Vehicle.KIND_NAME[hull.kind], 
		hull.bay.inside_capacity(), hull.bay.top_capacity()])
















func _tick_ride_test(delta: float) -> void :
	var bay: TroopBay = _ridetest_hull.bay
	if bay == null:
		return
	if _ride_stage == 0:
		_ride_t += delta
		var enough: int = maxi(bay.top_capacity() - 1, 1)
		if bay.aboard() >= enough or _ride_t > RIDE_TEST_GATHER:
			_ride_stage = 1
			_ride_off_at = RIDE_TEST_DRIVE
			_ridetest_hull.order_to(_ridetest_hull.global_position
				- _ridetest_hull.global_transform.basis.z * RIDE_TEST_LEG)
			print("[ride] %d aboard after %.1f s -- driving" % [bay.aboard(), _ride_t])
		return
	if _ride_stage == 1:
		_ride_off_at -= delta
		if _ride_off_at <= 0.0:
			_ride_stage = 2
			bay.unload(_ridetest_hull.global_position
				+ _ridetest_hull.global_transform.basis.x * 30.0)
			print("[ride] unloading")


func _vault_test() -> void :
	if arena == null or map == null:
		return
	var men: Array = []
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null:
			continue
		men.append(s)
		if men.size() >= 6:
			break
	if men.is_empty():
		return



	var base: Vector3 = men[0].global_position
	var dir: = Vector3(0, 0, 1)
	var wall_at: = base + dir * 7.0
	var kinds: = []
	match _vaulttest_kind:
		"wall": kinds = ["wall"]
		"car": kinds = ["car"]
		_: kinds = ["wall", "car"]




	var span: = 22.0
	var built: = []
	for i in kinds.size():
		var kind: String = kinds[i]




		var deep: float = StreetProps.HULL_H if kind == "car" else Arena.LOW * 0.92
		var thick: float = 1.9 if kind == "car" else 0.5
		var at: = wall_at + Vector3(float(i) * 9.0 - 4.5, 0.0, 0.0)
		var id: = arena.add_box(Vector3(at.x, 0.0, at.z), 
			Vector3(span * 0.42, deep, thick), null, {"dress": kind != "car"})
		if id >= 0:
			built.append("%s %.2f m top, %.2f m thick" % [kind, deep, thick])
	if built.is_empty():
		return
	rebuild_terrain()


	var goal: = wall_at + dir * 9.0
	for i in men.size():
		var s = men[i]
		s.brain.take_order(goal + Vector3(
			(float(i) - float(men.size() - 1) * 0.5) * 1.5, 0.0, 0.0))
	_vault_watch = wall_at
	print("[vault] %d men ordered across: %s" % [men.size(), ", ".join(built)])










func _vault_report() -> String:
	var done: = 0
	var going: = 0
	var armed: = 0
	for s in soldiers:
		done += s.vaults_done
		if s.vaulting():
			going += 1
		elif s.vault_committed():
			armed += 1
	if done == 0 and going == 0 and armed == 0:
		return ""
	return "[vault] crossed=%d now=%d approaching=%d" % [done, going, armed]


func _garrison_test() -> void :
	if command == null or arena == null or arena.buildings.is_empty():
		return
	var b = null
	for cand in arena.buildings:
		if not cand.fallen and not cand.windows.is_empty():
			b = cand
			break
	if b == null:
		return


	var men: Array = []
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null:
			continue
		men.append(s.brain)
		if men.size() >= 8:
			break
	if men.is_empty():
		return
	var out: Vector3 = b.centre + Vector3(0, 0, 1) * (b.rect.size.y * 0.5 + 6.0)
	for i in men.size():
		men[i].body.global_position = out + Vector3(
			(float(i) - float(men.size() - 1) * 0.5) * 1.6, 0.2, 0.0)
	command.selected_men = men
	command._garrison_click(b)
	_garrison_target = b
	print("[garrison] %d men into a building with %d windows and %d doors"
		%[men.size(), b.windows.size(), b.doors.size()])





func _medic_test() -> void :
	_end_intro()
	supply.credit(0, 4000.0)
	var mine: Array = command.my_squads()
	if mine.is_empty():
		push_warning("[medictest] no squad on team 0")
		return
	var home: Vector3 = mine[0].centre()
	var site: = _medic_base_site(home, 0)
	var base: Fob = supply.build_fob(site, 0) if site != Vector3.INF else null
	if base == null:
		push_warning("[medictest] no base site near %v" % home)
		return
	_medic_finish(base.site_cell, base)
	var at: = _medic_tent_site(base, 0)
	if at == Vector3.INF:
		return
	var tent: Facility = supply.build_facility(at, 0, Facility.Kind.MEDIC_TENT)
	if tent == null:
		push_warning("[medictest] the tent was refused at %v" % at)
		return
	_medic_finish(tent.site_cell, tent)
	_medic_tent = tent
	MedicTent.no_helpers = _medic_mode == "solo"
	var n: = 2
	if _medic_mode == "solo" or _medic_mode == "helper":
		n = 1
	elif _medic_mode == "three" or _medic_mode == "idle":
		n = 3
	for i in n:
		spawn_medevac(tent, tent.spawn_point() + Vector3(float(i) * 1.3 - 1.3, 0.0, 0.0))


	var out: = - Vector3(tent.global_position.x, 0.0, tent.global_position.z)
	out = out.normalized() if out.length_squared() > 1.0 else Vector3.BACK
	var men: Array = []
	for s in soldiers:
		if is_instance_valid(s) and s.team == 0 and not s.dead and s.brain != null\
		and s.cls.kind == SoldierClass.Kind.RIFLEMAN:
			men.append(s)
	if men.is_empty():
		for s in soldiers:
			if is_instance_valid(s) and s.team == 0 and not s.dead and s.brain != null\
			and s.cls.kind != SoldierClass.Kind.MEDEVAC:
				men.append(s)


	var want: = 2 if _medic_mode == "three"\
	else (0 if _medic_mode == "idle" or _medic_mode == "train" else 1)



	var reach: = 20.0
	if _medic_mode == "solo":
		for r: float in [20.0, 32.0, 44.0, 56.0, 70.0]:
			reach = r
			var spot: = tent.door_point() + out * r
			var near_any: = false
			for o in soldiers:
				if is_instance_valid(o) and o.team == 0 and not o.dead\
				and o.cls.kind != SoldierClass.Kind.MEDEVAC and o != men[0]\
				and Vector2(o.global_position.x - spot.x, o.global_position.z - spot.z).length()\
				< MedicTent.HELPER_RANGE + 6.0:
					near_any = true
			if not near_any:
				break
	for i in mini(want, men.size()):
		var s: Soldier = men[i]
		var p: = _free_spot(tent.door_point() + out * reach + Vector3(out.z, 0.0, - out.x) * (float(i) * 6.0))



		for turn: float in [0.45, -0.45, 0.9, -0.9, 1.35, -1.35, 1.8, -1.8]:
			if _medic_open_ground(p) or _medic_mode == "cover" or _medic_mode == "ring":
				break
			var o: = out.rotated(Vector3.UP, turn)
			p = _free_spot(tent.door_point() + o * reach + Vector3(o.z, 0.0, - o.x) * (float(i) * 6.0))
		if _medic_mode == "cover":
			var against: = _medic_cover_spot(tent, _medic_pick + i)
			if against != Vector3.INF:
				p = against
		elif _medic_mode == "ring":
			var at_ring: = _medic_ring_spot(base, tent, _medic_pick + i)
			if at_ring != Vector3.INF:
				p = at_ring
		elif _medic_mode == "trench":
			var in_trench: = _medic_trench_spot(tent, p)
			if in_trench != Vector3.INF:
				p = in_trench
		s.global_position = p
		s.reset_physics_interpolation()
		s.brain.take_order(p, null)
		_medic_cas.append(s)
	if _medic_mode == "helper" and men.size() > want:
		var h: Soldier = men[want]
		var hp: = _free_spot(_medic_cas[0].global_position + Vector3(out.z, 0.0, - out.x) * 7.0)
		h.global_position = hp
		h.reset_physics_interpolation()
		h.brain.take_order(hp, null)
	_medic_t = 0.0
	print("[medictest] mode=%s tent=%v base=%v medevac=%d casualties=%d at %s"
		%[_medic_mode, tent.global_position, base.global_position, n, _medic_cas.size(), 
			" ".join(_medic_cas.map( func(c): return "%v" % c.global_position.snapped(Vector3.ONE * 0.1)))])
	if cfg != null and cfg.versus:
		_medic_test_versus()







var _ammo_ordered_at: = 0.0


func _ammo_test() -> void :
	_end_intro()
	supply.credit(0, 4000.0)
	var mine: Array = command.my_squads()
	if mine.is_empty():
		push_warning("[ammotest] no squad on team 0")
		return
	var home: Vector3 = mine[0].centre()
	var site: = _medic_base_site(home, 0)
	var base: Fob = supply.build_fob(site, 0) if site != Vector3.INF else null
	if base == null:
		push_warning("[ammotest] no base site near %v" % home)
		return
	_medic_finish(base.site_cell, base)
	_ammo_base = base



	if supply.buy_ammo_truck(0, base) == null:
		push_warning("[ammotest] the truck was refused at %v: %s"
			%[base.global_position, supply.ammo_truck_error(0, base)])
		return
	_ammo_ordered_at = float(SimClock.ms()) * 0.001
	var truck: Vehicle = null
	for i in 3000:
		for v in supply.ammo_trucks(0):
			if v.ammo != null and v.ammo.home == base:
				truck = v
		if truck != null or not is_instance_valid(base):
			break
		await get_tree().process_frame
	if truck == null or truck.ammo == null:
		push_warning("[ammotest] the base never delivered the truck (%s)"
			%supply.ammo_truck_error(0, base))
		return
	_ammo_truck = truck
	_ammo_men.clear()
	if _ammo_mode == "dry":
		truck.ammo.stock = 1.0
	if _ammo_mode == "idle":
		print("[ammotest] mode=idle truck=%v base=%v" % [truck.global_position, base.global_position])
		return


	var inward: = - Vector3(base.global_position.x, 0.0, base.global_position.z)
	inward = inward.normalized() if inward.length_squared() > 1.0 else Vector3.FORWARD
	var side: = Vector3(inward.z, 0.0, - inward.x)
	_ammo_spot = _free_vehicle_spot(base.global_position + inward * 60.0, [])


	if arena != null and arena.growth != null:
		for r: float in [60.0, 52.0, 68.0, 44.0, 76.0, 36.0, 84.0]:
			for lateral: float in [0.0, 12.0, -12.0, 24.0, -24.0]:
				var cand: = _free_vehicle_spot(base.global_position + inward * r + side * lateral, [])
				if not arena.growth.planted_near(cand, 8.0)\
				and base.issue_gap(cand) > Fob.HULL_CLEAR + 4.0:
					_ammo_spot = cand
					r = -1.0
					break
			if r < 0.0:
				break
	command.selected_vehicles = [truck]
	command._order_vehicles_to(_ammo_spot)
	command.selected_vehicles = []



	for c in crates.duplicate():
		if is_instance_valid(c) and c.team == 0:
			if c.carried_by != null and is_instance_valid(c.carried_by):
				c.carried_by.carried_crate = null
			crates.erase(c)
			c.queue_free()


	var men: Array = []
	for sq in mine:
		for m in sq.members:
			if is_instance_valid(m) and m.body != null and not m.body.dead\
			and m.body.cls.kind != SoldierClass.Kind.MEDEVAC:
				men.append(m)
	var n: = 0
	for i in mini(4, men.size()):
		var br: SoldierBrain = men[i]



		var p: = _free_spot(_ammo_spot - inward * 12.0 + side * (float(i) - 1.5) * 3.0)
		br.body.global_position = p
		br.body.reset_physics_interpolation()
		br.take_order(p, null)
		_ammo_men.append(br)
		n += 1


	look_at_ground(_ammo_spot)
	print("[ammotest] mode=%s truck=%v base=%v spot=%v men=%d"
		%[_ammo_mode, truck.global_position, base.global_position, _ammo_spot, n])




var _ammo_last_state: = -1
var _ammo_last_issued: = 0



var _ammo_men: Array = []

var _ammo_dried: Array = []




func _radar_test() -> void :
	_end_intro()
	supply.credit(0, 4000.0)
	if not RadarTruck.enabled:
		push_warning("[radartest] --noradar: the radar truck is off in this run")
		return
	if not Faction.has_radar(faction_of(0)):
		push_warning("[radartest] the player's side has no radar truck: run with --faction=rebels")
		return
	var mine: Array = command.my_squads()
	if mine.is_empty():
		push_warning("[radartest] no squad on team 0")
		return
	var home: Vector3 = mine[0].centre()
	var inward: = - Vector3(home.x, 0.0, home.z)
	inward = inward.normalized() if inward.length_squared() > 1.0 else Vector3.FORWARD
	var side: = Vector3(inward.z, 0.0, - inward.x)

	for r: float in [60.0, 48.0, 72.0, 36.0, 84.0, 24.0, 96.0, 12.0, 108.0]:
		for lateral: float in [0.0, 14.0, -14.0, 28.0, -28.0, 42.0, -42.0, 56.0, -56.0]:
			var cand: = _free_vehicle_spot(home + inward * r + side * lateral, [])
			if supply.radar_error(0, cand) == "":
				_radar_spot = cand
				r = -1.0
				break
		if r < 0.0:
			break
	if _radar_spot == Vector3.INF:
		push_warning("[radartest] no site for the radar near %v" % home)
		return
	var v: Vehicle = supply.call_radar(_radar_spot, 0)
	if v == null:
		push_warning("[radartest] the radar was refused at %v: %s"
			%[_radar_spot, supply.radar_error(0, _radar_spot)])
		return
	_radar_truck = v
	print("[radartest] mode=%s gate=%v spot=%v" % [_radar_mode, supply.gates[0], _radar_spot])


func _tick_radar_test(delta: float) -> void :
	var r: RadarTruck = _radar_truck.radar
	if r == null:
		return
	_radar_log_t += delta
	if _radar_log_t >= 1.0:
		_radar_log_t = 0.0
		print("[radartest] t=%.1f %s at=%v setup=%.2f rpm=%.1f calls=%d pending=%d arrived=%d hp=%d fold=%.2f jack=%.2f pitch=%.0f"
			%[_round_t, RadarTruck.STATE_NAME[r.state], _radar_truck.global_position, 
			r.setup_fraction(), r._rpm, r.calls, r.pending, r.arrived, int(_radar_truck.hp), 
			r._fold_x, r._jack, rad_to_deg(r._fold_node.rotation.x) if r._fold_node != null else -1.0])


	if _radar_done or not r.deployed() or r.up_t < 9.0:
		return
	_radar_done = true
	match _radar_mode:
		"tanks":
			for i in 2:
				if not supply.call_tank(0, Vehicle.Kind.TANK, 
						supply.unit_price(0, CommandLayer.Tool.TANK)):
					push_warning("[radartest] the tank call was refused: %s"
						%supply.tank_call_error(0, Vehicle.Kind.TANK))
			print("[radartest] two tanks called")
		"move":
			var inward: = - Vector3(_radar_spot.x, 0.0, _radar_spot.z).normalized()
			var side: = Vector3(inward.z, 0.0, - inward.x)
			var to: = _free_vehicle_spot(_radar_spot + side * 30.0, [])
			command.selected_vehicles = [_radar_truck]
			command._order_vehicles_to(to)
			command.selected_vehicles = []
			print("[radartest] ordered on to %v" % to)
		"kill":
			_radar_truck.take_blast(_radar_truck.max_hp() * 3.0, 
				_radar_truck.global_position + Vector3(6.0, 0.0, 0.0))
			print("[radartest] knocked out")























func _aa_test() -> void :
	_end_intro()
	if not Vehicle.aa_on:
		push_warning("[aatest] --noaa: the technical and the gunners ignore aircraft in this run")
	var mine: Array = command.my_squads()
	var home: Vector3 = mine[0].centre() if not mine.is_empty() else _home(0)
	var inward: = - Vector3(home.x, 0.0, home.z)
	inward = inward.normalized() if inward.length_squared() > 1.0 else Vector3.FORWARD
	var side: = Vector3(inward.z, 0.0, - inward.x)
	var hover: = home + inward * 30.0
	if _aa_mode != "gunner":
		_aa_tech = spawn_rts_vehicle(0, _free_vehicle_spot(home + side * 12.0, []), 
			Vehicle.Kind.TECHNICAL)
		_aa_tech.player = true
	if _aa_mode != "tech":
		var sq: = _spawn_squad(0, squads.size(), home - side * 10.0, 
			[SoldierClass.Kind.LMG, SoldierClass.Kind.LMG, SoldierClass.Kind.LMG, 
			SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN])
		sq.player = human_team(0)
		sq.objective = home - side * 10.0
	var pad: = home + inward * 150.0 + side * 60.0
	_aa_hind = spawn_helicopter(1, pad)


	_aa_hind.player = true
	if _aa_mode == "hover":


		_aa_hind.heli._look_t = 1000000000.0
		_aa_hind.heli.target_hull = null
		_aa_hind.heli.target_man = null
	_aa_hind.heli.order_to(hover)
	look_at_ground(_aa_tech.global_position if _aa_tech != null else home)
	print("[aatest] mode=%s hind %s from %v to %v (%.0f m); tech=%s; hp=%.0f"
		%[_aa_mode, _aa_hind.name, pad, hover, pad.distance_to(hover), 
		_aa_tech.name if _aa_tech != null else "none", _aa_hind.hp])


func _tick_aa_test(delta: float) -> void :
	var h: Helicopter = _aa_hind.heli
	if h == null:
		return
	if _aacam and not _aa_hind.dead and _cam_pivot != null:



		var back: = Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, deg_to_rad(_cam_yaw))
		look_at_ground(_aa_hind.global_position
			- back * (h._alt / maxf(tan(deg_to_rad(cam_pitch)), 0.2)))
	var lmg: = 0
	for sd: Soldier in soldiers:
		if sd.team == 0 and sd.brain != null:
			lmg += sd.brain.aa_rounds
	var tr: int = _aa_tech.air_rounds if _aa_tech != null and is_instance_valid(_aa_tech) else 0
	var th: int = _aa_tech.air_hits if _aa_tech != null and is_instance_valid(_aa_tech) else 0
	if tr > 0 and not _aa_said.has("up"):
		_aa_said["up"] = true
		print("[aatest] t=%.1f the technical's first round up (aircraft at %.0f m, alt %.1f)"
			%[_round_t, _aa_tech.global_position.distance_to(_aa_hind.global_position), h._alt])
	if h.fire_hits > 0 and not _aa_said.has("struck"):
		_aa_said["struck"] = true
		print("[aatest] t=%.1f the first round STRUCK it (hp %.0f)" % [_round_t, _aa_hind.hp])
	if h.flinches > _aa_flinches:
		_aa_flinches = h.flinches
		print("[aatest] t=%.1f FLINCH %d: struck %d times, hp %.0f, side=%+.0f shove=%.1f roll=%.0f sink=%.1f alt=%.1f"
			%[_round_t, h.flinches, h.fire_hits, _aa_hind.hp, h._flinch_side, 
			h._upset_side, rad_to_deg(h._upset_roll), h._upset_sink, h._alt])
	if h.damaged() and not _aa_said.has("wound"):
		_aa_said["wound"] = true
		print("[aatest] t=%.1f WOUNDED by fire: struck %d times, hp %.0f" % [_round_t, h.fire_hits, _aa_hind.hp])
	if _aa_hind.dead and not _aa_said.has("down"):
		_aa_said["down"] = true
		print("[aatest] t=%.1f DOWN: struck %d times (tech %d/%d, lmg rounds %d), %d flinches"
			%[_round_t, h.fire_hits, th, tr, lmg, h.flinches])
	_aa_log_t += delta
	if _aa_log_t < 1.0:
		return
	_aa_log_t = 0.0
	if _aa_hind.dead:
		return
	var tech_s: = "none"
	if _aa_tech != null and is_instance_valid(_aa_tech):
		tech_s = "%s %d/%d belt=%d pitch=%.0f on=%s d=%.0f" % [
			"dead" if _aa_tech.dead else "alive", th, tr, _aa_tech._mg_belt, 
			rad_to_deg(_aa_tech._mg_pitch), 
			"air" if _aa_tech._mg_air != null else "-", 
			_aa_tech.global_position.distance_to(_aa_hind.global_position)]
	print("[aatest] t=%.1f hind state=%d alt=%.1f hp=%.0f struck=%d flinch=%d %s | tech %s | lmg=%d"
		%[_round_t, h.state, h._alt, _aa_hind.hp, h.fire_hits, h.flinches, 
		"WOUNDED" if h.damaged() else "-", tech_s, lmg])


func _tick_ammo_test(delta: float) -> void :
	var a: AmmoTruck = _ammo_truck.ammo
	if a == null:
		return
	if a.can_issue() and not _ammo_men.is_empty():





		for br in _ammo_men:
			if is_instance_valid(br) and br.body != null and not br.body.dead:
				br.body.ammo = mini(br.body.ammo, 3)
				br.body.spare_mags = 0
		_ammo_dried.append_array(_ammo_men)
		_ammo_men.clear()
	if a.state != _ammo_last_state or a.issued != _ammo_last_issued:
		_ammo_last_state = a.state
		_ammo_last_issued = a.issued
		print("[ammotest] t=%.1f %s · issued %d · loads %d · intercepts %d at %v" % [_round_t, 
			a.words(), a.issued, a.loads, a.intercepts, 
			_ammo_truck.global_position.snapped(Vector3.ONE * 0.1)])
	if _log and Engine.get_physics_frames() % 300 == 0:
		var parts: = PackedStringArray()
		for s in soldiers:
			if s.team == 0 and not s.dead and s.brain != null and s.brain.ammo_band >= SoldierBrain.Ammo.HUSBAND:
				parts.append("%s:%s@%.0fm" % [s.name, SoldierBrain.State.keys()[s.brain.state], 
					s.global_position.distance_to(a.door_point())])
		print("[ammotest] dry men: %s" % " ".join(parts))
	if _ammo_mode != "rockets" or _ammo_truck.dead:
		return
	_ammo_rocket_t -= delta
	if _ammo_rocket_t > 0.0 or a.state != AmmoTruck.State.DEPLOYED:
		return
	_ammo_rocket_t = 4.0

	var k: = float(ammo_rockets_fired)
	var bearing: = Vector3(cos(k * 1.9), 0.0, sin(k * 1.9))
	var plate: Vector3 = _ammo_truck.global_position + Vector3.UP * 1.4
	var from: = plate + bearing * 30.0 + Vector3.UP * 0.8
	var dir: = (plate - from).normalized()
	var rk: = Rocket.new()
	add_child(rk)
	rk.launch(self, null, 1, from, dir, from.distance_to(plate))
	gun_flash(from, dir, 2.4)
	ammo_rockets_fired += 1






func _medic_test_versus() -> void :
	var home: = Vector3.INF
	for sq in squads:
		if is_instance_valid(sq) and sq.team == 1 and not sq.alive().is_empty():
			home = sq.centre()
			break
	if home == Vector3.INF:
		push_warning("[medictest] versus: no squad on team 1")
		return
	var site: = _medic_base_site(home, 1)
	var base: Fob = supply.build_fob(site, 1) if site != Vector3.INF else null
	if base == null:
		push_warning("[medictest] versus: no base site for team 1 near %v" % home)
		return
	_medic_finish(base.site_cell, base)
	var at: = _medic_tent_site(base, 1)
	var tent: Facility = supply.build_facility(at, 1, Facility.Kind.MEDIC_TENT)\
	if at != Vector3.INF else null
	if tent == null:
		push_warning("[medictest] versus: no medic tent for team 1 by %v" % base.global_position)
		return
	_medic_finish(tent.site_cell, tent)
	supply.credit(1, 4000.0)
	for i in Facility.MEDICS_PER_TENT - 1:
		spawn_medevac(tent, tent.spawn_point() + Vector3(float(i) * 1.3 - 0.65, 0.0, 0.0))
	print("[medictest] versus: team 1's tent=%v base=%v medevac=%d -- room for the joiner's purchase"
		%[tent.global_position, base.global_position, Facility.MEDICS_PER_TENT - 1])









func _medic_base_site(near: Vector3, team: int) -> Vector3:
	var clear: float = SupplyNet.ROAD_CLEAR + Facility.PAD[Facility.Kind.MEDIC_TENT] * 0.5
	var half: float = arena.half - 8.0
	var sites: Array = []
	for r: float in [14.0, 22.0, 30.0, 40.0, 52.0, 66.0, 84.0, 104.0, 128.0, 156.0]:
		for k in 16:
			var p: = near + Vector3(cos(TAU * k / 16.0), 0.0, sin(TAU * k / 16.0)) * r
			if supply.placement_error(p, team) == "":
				sites.append(p)
	for p: Vector3 in sites:
		for ring: float in [22.0, 28.0, 34.0, 40.0]:
			for j in 24:
				var q: = p + Vector3(cos(TAU * j / 24.0), 0.0, sin(TAU * j / 24.0)) * ring
				if absf(q.x) <= half and absf(q.z) <= half and supply.off_road(q, clear):
					return p

	var spots: Array = []
	var grid_sites: Array = []
	var x: = maxf(near.x - 170.0, - half)
	while x <= minf(near.x + 170.0, half):
		var z: = maxf(near.z - 170.0, - half)
		while z <= minf(near.z + 170.0, half):
			var q: = Vector3(x, 0.0, z)
			if supply.off_road(q, clear):
				spots.append(q)
			if int(x) % 4 == 0 and int(z) % 4 == 0 and supply.placement_error(q, team) == "":
				grid_sites.append(q)
			z += 2.0
		x += 2.0
	grid_sites.sort_custom( func(u: Vector3, v: Vector3) -> bool:
		return u.distance_squared_to(near) < v.distance_squared_to(near))
	for p: Vector3 in grid_sites:
		for q: Vector3 in spots:
			var d: = Vector2(q.x - p.x, q.z - p.z).length()
			if d >= 17.0 and d <= Facility.NEAR_BASE - 1.5:
				return p
	return sites[0] if not sites.is_empty() else (grid_sites[0] if not grid_sites.is_empty() else Vector3.INF)






func _medic_ring_spot(base: Fob, tent: Facility, pick: int) -> Vector3:
	if map == null or map.solid.is_empty():
		return Vector3.INF
	var n: int = map.N
	var c: Vector2i = map.world_to_fine(base.global_position)
	var away: = base.global_position - tent.global_position
	away.y = 0.0
	away = away.normalized()
	var found: Array = []
	for dj in range(-26, 27):
		for di in range(-26, 27):
			var i: = c.x + di
			var j: = c.y + dj
			if i < 2 or j < 2 or i >= n - 2 or j >= n - 2 or map.solid[j * n + i] == 1:
				continue
			var walls: int = map.solid[j * n + i - 1] + map.solid[j * n + i + 1]\
			+ map.solid[(j - 1) * n + i] + map.solid[(j + 1) * n + i]
			if walls != 1:
				continue
			var w: Vector3 = map.fine_to_world(i, j)
			var off: = w - base.global_position
			off.y = 0.0
			if off.length() > 13.0 or off.length() < 4.0 or off.normalized().dot(away) < 0.5:
				continue
			found.append(Vector3(w.x, 0.15, w.z))
	if found.is_empty():
		return Vector3.INF
	return found[(pick * 7919) % found.size()]



func _medic_open_ground(p: Vector3) -> bool:
	for list: Array in [supply.facilities, supply.fobs]:
		for f in list:
			if is_instance_valid(f) and Vector2(f.global_position.x - p.x, 
					f.global_position.z - p.z).length() < 16.0:
				return false
	return true





func _medic_tent_site(base: Fob, team: int) -> Vector3:
	var why: = {}


	var rings: Array = []
	var r: = 22.0
	while r <= Facility.NEAR_BASE - 1.0:
		rings.append(r)
		r += 2.0
	rings.append_array([20.0, 18.0, 16.0, 14.0])
	for ring: float in rings:
		for k in 48:
			var p: Vector3 = base.global_position\
			+ Vector3(cos(TAU * k / 48.0), 0.0, sin(TAU * k / 48.0)) * ring
			var err: = Facility.placement_error(self, p, team, Facility.Kind.MEDIC_TENT)
			if err == "":
				return p
			why[err] = int(why.get(err, 0)) + 1
	var x: = base.global_position.x - Facility.NEAR_BASE
	while x <= base.global_position.x + Facility.NEAR_BASE:
		var z: = base.global_position.z - Facility.NEAR_BASE
		while z <= base.global_position.z + Facility.NEAR_BASE:
			var q: = Vector3(x, 0.0, z)
			if Facility.placement_error(self, q, team, Facility.Kind.MEDIC_TENT) == "":
				return q
			z += 1.0
		x += 1.0
	push_warning("[medictest] nowhere by team %d's base at %v takes a medic tent: %s"
		%[team, base.global_position, why])
	return Vector3.INF







func _medic_trench_spot(tent: Facility, p: Vector3) -> Vector3:
	if trench == null or trench.runs == null:
		return Vector3.INF
	var to: = tent.door_point() - p
	to.y = 0.0
	to = to.normalized() if to.length_squared() > 0.01 else Vector3.BACK
	var along: = Vector3( - to.z, 0.0, to.x)
	var raw: = PackedVector2Array()
	for i in 29:
		var q: = p + along * (float(i) * 0.5 - 7.0)
		raw.append(Vector2(q.x, q.z))
	var front: = TrenchBrush.enemy_front(arena, 0)
	var made: = TrenchBrush.make(raw, TrenchBrush.style_named("drawn"), front, trench.runs)
	var line: PackedVector2Array = made.line
	if line.size() < 2:
		return Vector3.INF
	var id: = trench.plan_stroke(line, TrenchBrush.kind_named("fire"), front, 0)
	if id == 0:
		return Vector3.INF
	trench.dig_stroke_now(id, true)
	var best: = Vector3.INF
	var best_d: = INF
	for q in TrenchBrush.dense(line):
		var d: = Vector2(q.x - p.x, q.y - p.z).length()
		if d < best_d:
			best_d = d
			best = Vector3(q.x, - TrenchNet.DEPTH + 0.05, q.y)
	return best







func _medic_cover_spot(tent: Facility, pick: int) -> Vector3:
	if map == null or map.solid.is_empty():
		return Vector3.INF
	var door: = tent.door_point()
	var found: Array = []
	var seen: = {}
	var n: int = map.N
	for r: float in [12.0, 16.0, 20.0, 25.0, 30.0, 36.0, 44.0]:
		for k in 24:
			var ang: = TAU * float(k) / 24.0
			var c: Vector2i = map.world_to_fine(door + Vector3(cos(ang), 0.0, sin(ang)) * r)
			for dj in range(-4, 5):
				for di in range(-4, 5):
					var i: = c.x + di
					var j: = c.y + dj
					if i < 2 or j < 2 or i >= n - 2 or j >= n - 2 or seen.has(j * n + i):
						continue
					seen[j * n + i] = true
					if map.solid[j * n + i] == 1:
						continue
					var walls: int = map.solid[j * n + i - 1] + map.solid[j * n + i + 1]\
					+ map.solid[(j - 1) * n + i] + map.solid[(j + 1) * n + i]
					if walls != 1:
						continue
					var w: Vector3 = map.fine_to_world(i, j)
					if _medic_open_ground(w):
						found.append(Vector3(w.x, 0.15, w.z))
	if found.is_empty():
		return Vector3.INF
	return found[(pick * 7919) % found.size()]





func _medic_finish(cell: Vector2i, site: Node) -> void :
	if trench == null or cell.x < -9000:
		if site.has_method("_raise"):
			site._raise()
		return
	var done: = [cell]
	if NetWorks.outer(self):
		NetWorks.root(self, trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])
	else:
		trench.finish_works(done)


func _tick_medic_test(delta: float) -> void :
	var tent: Facility = _medic_tent
	var mt: MedicTent = tent.medic_tent
	var was: = _medic_t
	_medic_t += delta
	if was < _medic_down_at and _medic_t >= _medic_down_at:
		for s in _medic_cas:
			if is_instance_valid(s) and not s.dead:
				s.take_damage(s.hp + 5.0, null)
				if _medic_mode == "dead":
					s._die()
		print("[medictest] casualties down at t=%.1f" % _medic_t)
	if mt == null:
		return


	var pinned: SoldierBrain = null
	if not mt.jobs.is_empty():
		var j0 = mt.jobs[0]
		if _medic_mode == "late" and j0.b != null and not j0.b_helper and j0.t > 0.8\
		and j0.phase in [MedicTent.Phase.PICKUP, MedicTent.Phase.OUTBOUND, 
				MedicTent.Phase.LAY, MedicTent.Phase.LOAD, MedicTent.Phase.WAIT_HELPER]:
			pinned = j0.b
		elif _medic_mode == "stall" and j0.phase == MedicTent.Phase.OUTBOUND and j0.t > 2.0:
			pinned = j0.a
	if pinned != null and is_instance_valid(pinned) and pinned.body != null:
		if _medic_pin == Vector3.INF:
			_medic_pin = pinned.body.global_position
		pinned.body.global_position = Vector3(_medic_pin.x, pinned.body.global_position.y, _medic_pin.z)
		pinned.body.velocity = Vector3.ZERO
	else:
		_medic_pin = Vector3.INF
	var focus: = tent.global_position
	if not mt.jobs.is_empty():
		var job = mt.jobs[0]
		if job.a != null and is_instance_valid(job.a):
			focus = job.a.body.global_position
		if _medic_mode == "shot" and not _medic_shot and job.phase == MedicTent.Phase.CARRY\
		and job.t > 3.0 and job.a != null:
			_medic_shot = true
			job.a.body.take_damage(job.a.body.hp + 5.0, null)
			print("[medictest] front bearer shot at t=%.1f" % _medic_t)
	look_at_ground(focus)
	_medic_log_t -= delta
	if _medic_log_t > 0.0:
		return
	_medic_log_t = 1.0
	var parts: Array = []
	for job in mt.jobs:
		var c: Soldier = job.casualty
		parts.append("%s a=%s b=%s%s c=%s st=%s" % [MedicTent.Phase.keys()[job.phase], 
			_medic_at(job.a), _medic_at(job.b), "(helper)" if job.b_helper else "", 
			("%v dead=%s" % [c.global_position.snapped(Vector3.ONE * 0.1), c.dead])
				if c != null and is_instance_valid(c) else "-", 
			Stretcher.Mode.keys()[job.stretcher.mode] if job.stretcher != null\
			and is_instance_valid(job.stretcher) else "-"])
	print("[medictest] t=%5.1f %s | %s" % [_medic_t, mt.summary(), " / ".join(parts)])
	if UserArgs.args.has("--medicdebug"):

		for job in mt.jobs:
			if job.casualty == null or not is_instance_valid(job.casualty):
				continue
			var spot: Vector3 = mt._kneel_at(job, -0.55)
			for m in [job.a, job.b]:
				if m == null or not is_instance_valid(m) or m.body == null:
					continue
				var b: Soldier = m.body
				var cell: Vector2i = map.world_to_fine(spot)
				print("[medicdebug] %s pos=%v spot=%v d=%.2f moving=%s path=%d/%d speed=%.2f vel=%v walk_clear=%s spot_solid=%d suspended=%s" % [
					b.name, b.global_position.snapped(Vector3.ONE * 0.01), spot.snapped(Vector3.ONE * 0.01), 
					Vector2(b.global_position.x - spot.x, b.global_position.z - spot.z).length(), 
					b.is_moving(), b.path_index, b.path.size(), b.move_speed, 
					b.velocity.snapped(Vector3.ONE * 0.01), map.walk_clear(b.global_position, spot), 
					map.solid[cell.y * map.N + cell.x], m.suspended])
		for job in mt.jobs:
			var c: Soldier = job.casualty
			if c == null or not is_instance_valid(c) or c._skel == null:
				continue
			var g: = c._skel.global_transform
			var head: Vector3 = g * c._pose.head_local
			var hips: Vector3 = g * c._pose.hips_local
			var body: = head - hips
			body.y = 0.0
			var st_z: Vector3 = job.stretcher.tick_xf().basis.z if job.stretcher != null\
			and is_instance_valid(job.stretcher) else Vector3.ZERO
			print("[medicdebug] lie=%s fall_q=%s crawl=%s/%.2f on_bed=%.2f body_dir=%s st_z=%s node_z=%s angle=%.0f" % [
				c.lying_in_lie(), c._fall.quaternion, 
				c.crawling, c._pose.crawl, c._pose.on_bed, body.normalized().snapped(Vector3.ONE * 0.01), 
				st_z.snapped(Vector3.ONE * 0.01), c.global_transform.basis.z.snapped(Vector3.ONE * 0.01), 
				rad_to_deg(body.normalized().angle_to(Vector3(st_z.x, 0, st_z.z).normalized())) if st_z != Vector3.ZERO else -1.0])
	for s in _medic_cas:
		if is_instance_valid(s) and mt.jobs.is_empty():
			print("[medictest]   casualty score=%.1f downed=%s dead=%s dragged=%s healed=%s holder=%s fetching=%s claim=%s job=%s y=%.2f" % [
				mt._casualty_score(s, tent.door_point()), s.downed, s.dead, s.being_dragged, 
				s.being_healed, s.rescue_holder, s.brain.squad.fetching(s.brain) if s.brain != null else "-", 
				s.evac_claim, s.evac_job, s.global_position.y])


func _medic_at(m) -> String:
	if m == null or not is_instance_valid(m) or m.body == null:
		return "-"
	return "%v%s" % [m.body.global_position.snapped(Vector3.ONE * 0.1), 
		" DOWN" if m.body.downed else ""]









func _tower_test() -> void :
	if command == null or arena == null or trench == null:
		return
	var men: Array = []
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null:
			continue
		men.append(s.brain)
		if men.size() >= 8:
			break
	if men.is_empty():
		push_warning("[towertest] no men on team 0")
		return
	var here: Vector3 = men[0].body.global_position
	var tower: Tower = null
	for ring in [14.0, 20.0, 26.0, 34.0]:
		for step in 8:
			var a: = float(step) * TAU / 8.0
			var at: = Vector3(here.x + cos(a) * ring, 0.0, here.z + sin(a) * ring)
			tower = build_tower(at, 0)
			if tower != null:
				break
		if tower != null:
			break
	if tower == null:
		push_warning("[towertest] nowhere near %v would take a tower" % here)
		return
	_tower_watch = tower
	_tower_t = 0.0
	_tower_stage = 0
	if _tower_mode == "nav":
		tower.finish_now()
		_tower_nav_begin(tower, men)
		return
	if _tower_mode == "build":
		print("[towertest] staked at %v, leaving it to the working party" % tower.global_position)

		for m in men:
			m.order_build_at(tower.global_position)
		return
	tower.finish_now()
	command.selected_men = men
	command._garrison_click(tower)
	print("[towertest] %d men ordered up a tower at %v (%d stations)"
		%[men.size(), tower.global_position, tower.roof_slots(men).size()])






func _bunker_test() -> void :
	if command == null or arena == null or trench == null or trench.runs == null:
		return
	var id: int = load("res://scripts/world/net_line.gd").stage_trench(self, 0, 24.0, 34.0)
	if id == 0 or not trench.strokes.has(id):
		push_warning("[bunkertest] no trench would dig in front of team 0")
		return
	var st = trench.strokes[id]
	var total: float = st.arc[st.arc.size() - 1]
	var best: = {}
	var bd: = INF
	var d: = 1.0
	while d < total - 1.0:
		var q: = TrenchBrush.point_at(st.line, st.arc, d, 0.0)
		var f: Dictionary = BUNKER_SCRIPT.fit(self, Vector3(q.x, 0.0, q.y), -1)
		if bool(f.ok) and absf(d - total * 0.5) < bd:
			bd = absf(d - total * 0.5)
			best = f
		d += 0.5
	if best.is_empty():
		push_warning("[bunkertest] no fit along the trench")
		return
	var b = build_bunker(best, 0)
	if b == null:
		return
	_bunker_watch = b
	_bunker_t = 0.0
	_bunker_k = 0
	if _bunker_mode == "build":
		print("[bunkertest] staked at %v (%d modules), left to the working party" % [b.centre, int(b.n)])
		return
	b.finish_now()
	var men: Array = []
	for s in soldiers:
		if not s.dead and s.team == 0 and s.brain != null:
			men.append(s.brain)
			if men.size() >= 4:
				break
	command.selected_men = men
	command._garrison_click(b)
	print("[bunkertest] a bunker at %v (%d modules, %s) and %d men ordered into it"
		%[b.centre, int(b.n), b.dress, men.size()])


func _tick_bunker_test(delta: float) -> void :
	var b = _bunker_watch
	look_at_ground(b.centre)
	var was: = int(_bunker_t)
	_bunker_t += delta
	if _bunker_mode == "build" and b.built and _bunker_k == 0:
		_bunker_k = 1
		print("[bunkertest] built after %.1f s" % _bunker_t)
	if int(_bunker_t) == was:
		return
	var under: = 0
	var posted: = 0
	for s in soldiers:
		if s.dead or s.team != 0:
			continue
		if b.roofed(s.global_position):
			under += 1
		if s.brain != null and s.brain.cp != null and b.embrasures().has(s.brain.cp):
			posted += 1
	print("[bunkertest] t=%3d built=%s hp=%.2f stage=%d fallen=%s under=%d at the slits=%d ghost=%.2f"
		%[int(_bunker_t), str(b.built), b.hp, b.stage, str(b.fallen), under, posted, b.ghost_alpha()])
	if b.fallen or not b.built:
		return
	var every: = 8 if _bunker_mode == "hit" else (2 if _bunker_mode == "collapse" else 0)
	if every > 0 and int(_bunker_t) >= 6 and int(_bunker_t) % every == 0:
		b.hit_at = -999.0
		var c: Vector3 = b.roof_top() + Vector3.UP * Shell.STANDOFF
		on_explosion(c, 1, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
		apply_blast(c, 1, null, Vehicle.SHELL_LETHAL, Vehicle.SHELL_BLAST, 
			Vehicle.SHELL_DAMAGE, Vehicle.SHELL_ARMOUR, null, Soldier.FLING_SHELL)
		print("[bunkertest] a tank round on its roof")
	if _bunker_mode == "drone" and int(_bunker_t) >= 6 and int(_bunker_t) % 10 == 0:
		var man = null
		for s in soldiers:
			if not s.dead and s.team == 0 and b.roofed(s.global_position):
				man = s
				break
		if man != null:
			var dr: = FPVDrone.new()
			dr.name = "BunkerTestDrone"
			add_child(dr)
			dr.launch(self, null, 1, man.global_position + b.front * 40.0 + Vector3.UP * 10.0, 
				Vector3(man.global_position.x, 0.0, man.global_position.z), FPVDrone.COMMIT * 2.0, man)
			register_drone(dr)
			dr.finished.connect( func(x: FPVDrone) -> void :
				print("[bunkertest] the drone ended by %s; the man has %.0f hp" % [x.ended_by, 
					man.hp if is_instance_valid(man) else -1.0]))


func _tick_tower_test(delta: float) -> void :
	var t: Tower = _tower_watch
	look_at_ground(t.global_position + Vector3(0.0, 0.0, 2.0))
	if _tower_mode == "nav":
		_tick_tower_nav(delta)
		return
	var was: = int(_tower_t)
	_tower_t += delta
	if _tower_mode == "build" and t.built and _tower_stage == 0:
		_tower_stage = 1
		var men: Array = []
		for s in soldiers:
			if not s.dead and s.team == 0 and s.brain != null:
				men.append(s.brain)
				if men.size() >= 8:
					break
		command.selected_men = men
		command._garrison_click(t)
		print("[towertest] built after %.1f s; %d men ordered up" % [_tower_t, men.size()])
	if int(_tower_t) == was:
		return
	var on_deck: = 0
	var on_rungs: = 0
	var walking: = 0
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null or s.brain.order_house != t:
			continue
		if s.traversing_ladder():
			on_rungs += 1
		elif s.global_position.y > t.upper_y - 0.9 and t.contains(s.global_position):
			on_deck += 1
		else:
			walking += 1

	var who: = ""
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null or s.brain.order_house != t:
			continue
		who += " %s/L%d/%.0f%%/y%.1f" % [s.brain.state_name(), s.ladder, 
			s.ladder_progress() * 100.0, s.global_position.y]
	print("[towertest] t=%3d deck=%d rungs=%d walking=%d hp=%.1f stage=%d fallen=%s |%s"
		%[int(_tower_t), on_deck, on_rungs, walking, t.hp, t.stage, t.fallen, who])
	if _tower_mode == "hit" and not t.fallen:

		if on_deck >= 4 and int(_tower_t) % 8 == 0:
			var at: = t.global_position + Vector3(2.4, 0.3, 3.4)
			on_explosion(at, 1, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL, 6.0)
			print("[towertest] shell at the foot")
	if _tower_mode == "down" and _tower_stage < 2 and on_deck >= 6:

		_tower_stage = 2
		var men: Array = []
		for s in soldiers:
			if not s.dead and s.brain != null and s.brain.order_house == t:
				men.append(s.brain)
		command.selected_men = men
		command._order_men_to(t.global_position + Vector3(0.0, 0.0, 12.0))
		print("[towertest] %d men ordered back down" % men.size())










func _dump_test() -> void :
	if command == null or arena == null or trench == null:
		push_warning("[dumptest] no command layer or trench")
		return
	var men: Array = []
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null:
			continue
		men.append(s.brain)
		if men.size() >= 8:
			break
	if men.is_empty():
		push_warning("[dumptest] no men on team 0")
		return
	_dump_men = men
	var here: Vector3 = men[0].body.global_position
	var at: = Vector3.INF
	if _dump_mode == "paint" and trench.runs != null:


		var front: = TrenchBrush.enemy_front(arena, 0)
		var diag: = front.rotated(PI * 0.25)
		var kind: = TrenchBrush.kind_named("fire")
		var style: = TrenchBrush.style_named("zig")
		for dist: float in [16.0, 26.0, 38.0, 52.0]:
			for lat: float in [0.0, -16.0, 16.0, -32.0, 32.0]:
				var o: = Vector2(here.x, here.z) + front * dist + Vector2( - front.y, front.x) * lat
				var raw: = PackedVector2Array()
				for i in 31:
					raw.append(o + diag * (float(i) - 15.0))
				var made: = TrenchBrush.make(raw, style, front, trench.runs)
				var line: PackedVector2Array = made.line
				if line.size() < 2:
					continue
				var flags: = TrenchBrush.check_line(made.dense, kind, trench, trench.runs, arena.half, 
					made.snap_a != Vector2.INF, made.snap_b != Vector2.INF)
				if not TrenchBrush.all_ok(flags):
					continue
				var id: = trench.plan_stroke(line, kind, front, 0)
				if id == 0:
					continue
				trench.dig_stroke_now(id, true)
				var arc: = TrenchBrush.arc_of(line)
				var mid: = TrenchBrush.point_at(line, arc, arc[arc.size() - 1] * 0.5, 0.0)
				at = Vector3(mid.x, - TrenchNet.DEPTH, mid.y)
				break
			if at != Vector3.INF:
				break
	else:



		var c0: Vector2i = trench.cell_of(here)
		for r in range(3, 14):
			for dz in range( - r, r + 1):
				for dx in range( - r, r + 1):
					if maxi(absi(dx), absi(dz)) != r or at != Vector3.INF:
						continue
					var c: = c0 + Vector2i(dx, dz)
					for d: Vector2i in TrenchNet.DIRS:
						var ok: = true
						for i in 5:
							if not trench.can_place(c + d * i):
								ok = false
								break
						if not ok:
							continue
						for i in 5:
							trench.place(c + d * i)
						trench.rebuild()
						var a: Vector3 = trench.centre_of(c)
						var b: Vector3 = trench.centre_of(c + d * 4)
						var lo: = Vector2(minf(a.x, b.x) - TrenchNet.CELL, minf(a.z, b.z) - TrenchNet.CELL)
						var hi: = Vector2(maxf(a.x, b.x) + TrenchNet.CELL, maxf(a.z, b.z) + TrenchNet.CELL)
						rebuild_terrain_near(Rect2(lo, hi - lo), true)
						var m: Vector3 = trench.centre_of(c + d * 2)
						at = Vector3(m.x, - TrenchNet.DEPTH, m.z)
						break
	if at == Vector3.INF:
		push_warning("[dumptest] nowhere near %v would take a trench" % here)
		return


	if supply != null:
		supply.credit(0, 4000.0)
		var site: = _medic_base_site(here, 0)
		var base: Fob = supply.build_fob(site, 0) if site != Vector3.INF else null
		if base != null:
			_medic_finish(base.site_cell, base)
			base.deliver(base.ammo_max())
			_dump_fob = base
			print("[dumptest] base for the porters at %v, %.0f crates, %.0f m from the trench"
				%[base.global_position, base.ammo, base.global_position.distance_to(at)])
		else:
			push_warning("[dumptest] no base site near %v" % here)
	var why: = trench.dump_error(at, 0)
	if why != "":
		push_warning("[dumptest] the dump was refused at %v: %s" % [at, why])
		return
	var d: TunnelDump = trench.plan_dump(at, 0, TunnelDump.BUILD_WORK, TunnelDump.BUILD_CREW)
	if d == null:
		push_warning("[dumptest] plan_dump refused at %v" % at)
		return
	_dump_fix = d
	_dump_at = at
	_dump_t = 0.0
	_dump_stage = 0
	var deck: = Vector3(at.x, 0.0, at.z)
	for m in men:
		m.order_build_at(deck, SoldierBrain.BUILD_ORDER_RADIUS)
	var an: Dictionary = trench.dump_anchor(at, 0)
	print("[dumptest] dump staked at %v (cell %v) against the wall %v, shelf at %v; %d men set to build it"
		%[at, d.cell, an.dir, an.at, men.size()])


func _tick_dump_test(delta: float) -> void :
	var d: = _dump_fix
	var was: = _dump_t
	_dump_t += delta
	if int(was) == int(_dump_t):
		return
	if not d.built:
		var crew: = 0
		var on_floor: = 0
		if trench.works.has(d.cell):
			for s in trench.works[d.cell].crew:
				if is_instance_valid(s):
					crew += 1
					if s.digging and s.global_position.y < -0.5:
						on_floor += 1
		print("[dumptest] t=%3d building %.0f%% crew=%d digging_on_the_floor=%d" % [int(_dump_t), 
			trench.work_progress(d.cell) * 100.0, crew, on_floor])
		return
	if _dump_stage == 0:
		_dump_stage = 1
		print("[dumptest] built at t=%d: %d porters, %d kits; the men ordered off it" % [int(_dump_t), 
			d.jobs.size(), porter_kits.size()])
		for m in _dump_men:
			if is_instance_valid(m):


				m.clear_order(true)
	var kits: = ""
	for kit in porter_kits:
		if is_instance_valid(kit) and is_instance_valid(kit.porter):



			var pb: Soldier = kit.porter
			kits += " [%s y%.1f %s crates %d at %.0f,%.0f mv=%s path=%d/%d]" % ["below" if pb.below else "up", 
				pb.global_position.y, ["-", "UP", "DOWN"][kit.hand], kit.up.crates, 
				pb.global_position.x, pb.global_position.z, str(pb.is_moving()), pb.path_index, pb.path.size()]
	var drawn: = ""
	if _dump_drawer != null and is_instance_valid(_dump_drawer) and is_instance_valid(_dump_drawer.body):
		drawn = " | drawer state=%s at_dump=%s ammo=%d" % [SoldierBrain.State.keys()[_dump_drawer.state], 
			str(_dump_drawer._base_target == d), _dump_drawer.body.ammo]
	print("[dumptest] t=%3d %s delivered=%.0f issued=%d hoists=%d%s%s" % [int(_dump_t), d.words(), 
		d.delivered, d.issued, d.hoists, kits, drawn])


	if _dump_stage == 1 and d.stock >= 4.0:
		for m in _dump_men:
			if not is_instance_valid(m) or m.body == null or m.body.dead or m.body.downed:
				continue
			m.body.ammo = 0
			m.body.spare_mags = 0
			_dump_drawer = m
			_dump_stage = 2
			print("[dumptest] t=%3d %s emptied %.0f m from the shelf; he should draw from it" % [int(_dump_t), 
				m.body.name, m.body.global_position.distance_to(d.global_position)])
			break












func _tunnel_test() -> void :
	if command == null or arena == null or trench == null or tunnels == null:
		push_warning("[tunneltest] no command layer, trench or tunnels")
		return
	if _tunnel_mode in ["raid", "ambush"]:
		_tunnel_ai_test()
		return
	if _tunnel_mode in ["enemy", "enemyview"]:
		_tunnel_enemy_test()
		return
	var men: Array = []
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null:
			continue
		men.append(s.brain)
		if men.size() >= 8:
			break
	if men.is_empty():
		push_warning("[tunneltest] no men on team 0")
		return
	var here: Vector3 = men[0].body.global_position
	var hatch: TunnelEntrance = null
	var line: Array[Vector2i] = []



	if _tunnel_mode == "trench":
		var tt: = _tunnel_trench(here)
		if tt.is_empty():
			push_warning("[tunneltest] nowhere near %v would take a trench with a hatch in it" % here)
			return
		hatch = tt[0]
		line = tt[1]
	for ring in ([] if hatch != null else [12.0, 18.0, 26.0, 34.0]):
		for step in 8:
			var a: = float(step) * TAU / 8.0
			var at: = Vector3(here.x + cos(a) * ring, 0.0, here.z + sin(a) * ring)
			if TunnelEntrance.placement_error(self, at, 0) != "" or trench.contains_point(at):
				continue
			var c: = trench.cell_of(at)


			for d: Vector2i in TrenchNet.DIRS:
				var ok: = true
				var run: Array[Vector2i] = []
				for i in range(1, TUNNELTEST_CELLS + 1):
					var cc: = c + d * i
					var w: = tunnels.centre_of(cc)
					if not trench.in_bounds(cc) or absf(w.x) > arena.half - TrenchNet.CELL * 2.0\
					or absf(w.z) > arena.half - TrenchNet.CELL * 2.0:
						ok = false
						break
					for h: Rect2 in trench.holes:
						if h.grow(TrenchNet.CELL).has_point(Vector2(w.x, w.z)):
							ok = false
					if not ok:
						break
					run.append(cc)
				if ok:
					line = run
					break
			if line.is_empty():
				continue
			hatch = tunnels.build_entrance(at, 0)
			if hatch != null:
				break
			line = []
		if hatch != null:
			break
	if hatch == null:
		push_warning("[tunneltest] nowhere near %v would take a hatch" % here)
		return
	_tunnel_hatch = hatch
	_tunnel_cells = line
	var staked: = 0
	for c in line:
		if tunnels.plan_cell(c, 0):
			staked += 1
	_tunnel_t = 0.0
	_tunnel_stage = 0
	_tunnel_fix = []
	_tunnel_foes = []


	if _tunnel_mode in ["dump", "aid"] and supply != null:
		supply.credit(0, 4000.0)
		var site: = _medic_base_site(here, 0)
		var base: Fob = supply.build_fob(site, 0) if site != Vector3.INF else null
		if base != null:
			_medic_finish(base.site_cell, base)
			base.deliver(base.ammo_max())
			_tunnel_fob = base
			print("[tunneltest] base for the porters at %v, %.0f crates" % [base.global_position, base.ammo])
		else:
			push_warning("[tunneltest] no base site near %v" % here)
	for m in men:
		m.order_build_at(hatch.surface_point(), SoldierBrain.BUILD_ORDER_RADIUS)
	print("[tunneltest] hatch staked at %v, %d of %d cells staked, %d men set to dig"
		%[hatch.global_position, staked, line.size(), men.size()])







func _tunnel_trench(here: Vector3) -> Array:
	for ring in [12.0, 18.0, 26.0]:
		for step in 8:
			var a: = float(step) * TAU / 8.0
			var at: = Vector3(here.x + cos(a) * ring, 0.0, here.z + sin(a) * ring)
			var c0: = trench.cell_of(at)
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				var bays: Array = [c0 - d, c0, c0 + d]
				var ok: = true
				for b: Vector2i in bays:
					if not trench.can_place(b):
						ok = false
				if not ok:
					continue
				var side: = Vector2i( - d.y, d.x)
				var run: Array[Vector2i] = []
				for i in range(1, TUNNELTEST_CELLS + 1):
					var cc: Vector2i = c0 + side * i
					var w: = tunnels.centre_of(cc)
					if not trench.in_bounds(cc) or absf(w.x) > arena.half - TrenchNet.CELL * 2.0\
					or absf(w.z) > arena.half - TrenchNet.CELL * 2.0:
						ok = false
						break
					for h: Rect2 in trench.holes:
						if h.grow(TrenchNet.CELL).has_point(Vector2(w.x, w.z)):
							ok = false
					if not ok:
						break
					run.append(cc)
				if not ok:
					continue
				for b: Vector2i in bays:
					trench.plan(b, 0, {})



				if NetWorks.outer(self):
					NetWorks.root(self, trench.finish_works.bind(bays), [NetWorks.Ev.DONE, bays])
				else:
					trench.finish_works(bays)
				var w0: = trench.centre_of(c0)
				var why: = TunnelEntrance.placement_error(self, Vector3(w0.x, 0.0, w0.z), 0)
				var hatch: TunnelEntrance = tunnels.build_entrance(Vector3(w0.x, 0.0, w0.z), 0)\
				if why == "" else null
				if hatch == null:
					push_warning("[tunneltest] the trench at %v was dug but refused the hatch: %s" % [w0, why])
					continue
				print("[tunneltest] trench of %d bays dug at %v; hatch on its floor at %v, rungs toward %v, landing %s, deck %.2f"
					%[bays.size(), w0, hatch.global_position, hatch.toward(), str(hatch.landing), hatch.deck_y()])
				return [hatch, run]
	return []


func _tick_tunnel_test(delta: float) -> void :
	var h: TunnelEntrance = _tunnel_hatch
	if _tunnel_mode in ["raid", "ambush"]:
		var was0: = int(_tunnel_t)
		_tunnel_t += delta
		if int(_tunnel_t) != was0:
			_tunnel_ai_tick()
		return
	if _tunnel_mode in ["enemy", "enemyview"]:
		_tunnel_enemy_tick(delta)
		return
	if not view_below:
		look_at_ground(h.global_position + Vector3(0.0, 0.0, 2.0))
	var was: = int(_tunnel_t)
	_tunnel_t += delta
	var dug: = 0
	for c in _tunnel_cells:
		if tunnels.has(c):
			dug += 1
	var men: Array = []
	for s in soldiers:
		if not s.dead and s.team == 0 and s.brain != null:
			men.append(s.brain)
			if men.size() >= 8:
				break
	if _tunnel_stage == 0 and h.built and dug == _tunnel_cells.size() and not men.is_empty():


		_tunnel_stage = 1
		command.selected_men = men
		if _tunnel_mode == "click":
			command.net_mouse = [h.global_position, trench.cell_of(h.global_position)]
			var cue: Array = command._hover_hatch_target()
			var went: bool = command._hatch_click(command._hatch_under_mouse())
			command.net_mouse = null
			print("[tunneltest] tunnel through after %.1f s; right-click on the hatch: cue %s, spent %s, %d men"
				%[_tunnel_t, "down" if cue.size() == 2 and bool(cue[1]) else str(cue), str(went), men.size()])
		else:
			var far: Vector3 = tunnels.centre_of(_tunnel_cells[_tunnel_cells.size() - 1])
			command._order_men_to(far)
			print("[tunneltest] tunnel through after %.1f s; %d men ordered to %v" % [_tunnel_t, men.size(), far])
	if int(_tunnel_t) == was:
		return
	var below_n: = 0
	var rungs: = 0
	var walking: = 0
	var who: = ""
	for m in men:
		var s: Soldier = m.body
		if s.traversing_ladder():
			rungs += 1
		elif s.below:
			below_n += 1
		else:
			walking += 1
		who += " %s/L%d/y%.1f%s" % [m.state_name(), s.ladder, s.global_position.y, 
			"*" if s.digging else ""]
	print("[tunneltest] t=%3d hatch=%s dug=%d/%d below=%d rungs=%d up=%d view=%s |%s"
		%[int(_tunnel_t), "built" if h.built else "%.0f%%" % (trench.work_progress(h.cell) * 100.0), 
			dug, _tunnel_cells.size(), below_n, rungs, walking, view_below, who])
	if _tunnel_mode in ["view", "viewup", "watch"] and _tunnel_stage >= 1\
	and below_n > 0 and not view_below and _tunnel_stage < 3:
		set_view_below(true)
		_tunnel_view_t = _tunnel_t
		look_at_ground(tunnels.centre_of(_tunnel_cells[_tunnel_cells.size() / 2]))


	if _tunnel_mode == "viewup" and view_below and _tunnel_t - _tunnel_view_t > 20.0:
		set_view_below(false)
		_tunnel_stage = 3
		print("[tunneltest] back to the surface at t=%d" % int(_tunnel_t))
	if _tunnel_mode == "click" and _tunnel_stage == 1 and below_n >= men.size() and men.size() > 0:

		_tunnel_stage = 2
		set_view_below(true)
		command.selected_men = men
		command.net_mouse = [h.ladder_foot(), trench.cell_of(h.ladder_foot())]
		var cue2: Array = command._hover_hatch_target()
		var went2: bool = command._hatch_click(command._hatch_under_mouse())
		command.net_mouse = null
		print("[tunneltest] all %d below at t=%d; right-click on the ladder's foot: cue %s, spent %s"
			%[men.size(), int(_tunnel_t), "up" if cue2.size() == 2 and not bool(cue2[1]) else str(cue2), str(went2)])
	if _tunnel_mode == "click" and _tunnel_stage == 2 and below_n == 0 and rungs == 0:
		_tunnel_stage = 3
		set_view_below(false)
		print("[tunneltest] all %d men out at t=%d by the two clicks" % [men.size(), int(_tunnel_t)])
	if _tunnel_mode in ["up", "watch", "prisoner", "trench"] and _tunnel_stage == 1 and below_n >= men.size() and men.size() > 0:
		_tunnel_stage = 2
		command.selected_men = men
		command._order_men_to(h.surface_point() + Vector3(0.0, 0.0, 10.0))
		print("[tunneltest] %d men ordered back up" % men.size())



	if _tunnel_mode == "prisoner" and _tunnel_stage == 2 and below_n == 0 and rungs == 0 and men.size() > 0:
		_tunnel_stage = 7
		_tunnel_prisoner(men)
	if _tunnel_stage == 7:
		_tunnel_prisoner_tick(men)
	if _tunnel_mode in ["war", "warbelow"] and _tunnel_stage == 1 and below_n >= men.size() and men.size() > 0:
		_tunnel_stage = 4
		_tunnel_war(men)
	if _tunnel_stage == 4:
		_tunnel_war_tick(men)
	if _tunnel_mode == "clear" and _tunnel_stage == 1 and below_n >= men.size() and men.size() > 0:
		_tunnel_stage = 6
		_tunnel_clear(men)
	if _tunnel_stage == 6:
		_tunnel_clear_tick(men)




		if not view_below and not DisplayServer.get_name().begins_with("headless")\
		and not UserArgs.args.has("--deckview"):
			for sq in _tunnel_clear_sq:
				if not is_instance_valid(sq):
					continue
				for m in sq.members:
					if m.body.traversing_ladder() or m.body.below:
						set_view_below(true)
						look_at_ground(tunnels.centre_of(_tunnel_cells[_tunnel_cells.size() / 3]))
						break
				if view_below:
					break


	if _tunnel_mode in ["dump", "blow", "traps", "aid"] and _tunnel_stage == 1\
	and below_n >= men.size() and men.size() > 0:
		_tunnel_stage = 5
		_tunnel_fixtures(men)
	if _tunnel_stage >= 5:
		_tunnel_fixtures_tick(men)

		if _tunnel_mode == "aid" and not view_below and not _tunnel_fix.is_empty()\
		and is_instance_valid(_tunnel_fix[0]) and _tunnel_fix[0].built\
		and not DisplayServer.get_name().begins_with("headless"):
			set_view_below(true)
			look_at_ground(_tunnel_fix[0].global_position)





	if _tunnel_mode == "watch" and _tunnel_stage == 2 and view_below and below_n == 0 and rungs == 0:
		set_view_below(false)
		_tunnel_stage = 3
		print("[tunneltest] all %d men out at t=%d; back to the surface" % [men.size(), int(_tunnel_t)])










func _tunnel_fixtures(men: Array) -> void :
	var line: = _tunnel_cells
	var far_c: Vector2i = line[line.size() - 1]
	if supply != null:
		supply.credit(0, 4000.0)
	match _tunnel_mode:
		"dump":
			var at: = tunnels.centre_of(far_c)
			var d = tunnels.plan_fixture(at, 0, {"dump": true}, TunnelDump.BUILD_WORK, TunnelDump.BUILD_CREW)
			if d == null:
				push_warning("[tunneltest] the dump was refused at %v: %s" % [at, tunnels.fixture_error(at, 0)])
				return
			_tunnel_fix = [d]
			print("[tunneltest] dump staked at %v (cell %v); the section builds it" % [at, far_c])
		"blow":
			var at2: = tunnels.centre_of(line[2])
			var ch = tunnels.plan_fixture(at2, 0, {"charge": true}, TunnelCharge.BUILD_WORK, TunnelCharge.BUILD_CREW)
			if ch == null:
				push_warning("[tunneltest] the charge was refused at %v: %s" % [at2, tunnels.fixture_error(at2, 0)])
				return
			_tunnel_fix = [ch]
			print("[tunneltest] charge staked at %v (cell %v); the section arms it" % [at2, line[2]])
		"aid":




			var at3: = tunnels.centre_of(far_c)
			var post = tunnels.plan_fixture(at3, 0, {"aid": true}, TunnelAidPost.BUILD_WORK, TunnelAidPost.BUILD_CREW)
			if post == null:
				push_warning("[tunneltest] the aid post was refused at %v: %s" % [at3, tunnels.fixture_error(at3, 0)])
				return
			var at4: = tunnels.centre_of(line[mini(3, line.size() - 1)])
			var q = tunnels.plan_fixture(at4, 0, {"quarters": true}, TunnelQuarters.BUILD_WORK, TunnelQuarters.BUILD_CREW)
			if q == null:
				push_warning("[tunneltest] the barracks was refused at %v: %s" % [at4, tunnels.fixture_error(at4, 0)])
			_tunnel_fix = [post, q] if q != null else [post]
			print("[tunneltest] aid post staked at %v (cell %v) and a barracks at cell %v; the section builds them"
				%[at3, far_c, line[mini(3, line.size() - 1)]])
		"traps":


			for k in 4:
				var atk: = tunnels.centre_of(line[TUNNELTEST_TRAP_CELLS[k]])
				var t = tunnels.plan_fixture(atk, 0, {"trap": k}, TunnelTrap.WORK[k], TunnelTrap.CREW[k])
				if t == null:
					push_warning("[tunneltest] trap %d was refused at %v: %s" % [k, atk, tunnels.fixture_error(atk, 0)])
					continue
				_tunnel_fix.append(t)
			print("[tunneltest] %d traps staked down cells 1-4; the section sets them" % _tunnel_fix.size())


	for m in men:
		m.order_build_at(tunnels.centre_of(line[mini(4, line.size() - 1)]) if _tunnel_mode not in ["dump", "aid"]
			else tunnels.centre_of(far_c), SoldierBrain.BUILD_ORDER_RADIUS)


func _tunnel_fixtures_tick(men: Array) -> void :
	var all_built: = not _tunnel_fix.is_empty()
	for f in _tunnel_fix:
		if f == null or not is_instance_valid(f) or not f.built:
			all_built = false
	var line: = _tunnel_cells
	match _tunnel_mode:
		"aid":
			_tunnel_aid_tick(men, all_built)
		"dump":
			if _tunnel_fix.is_empty():
				return
			var d = _tunnel_fix[0]
			if d == null or not is_instance_valid(d):
				return
			var words: String = d.words() if d.built else "building %.0f%%" % (trench.work_progress(TunnelNet.fixture_key(d.cell)) * 100.0)
			var kits: = ""
			for kit in porter_kits:
				if is_instance_valid(kit) and is_instance_valid(kit.porter):
					kits += " [%s y%.1f %s crates u%d/d%d/h%d %.2f]" % [
						"below" if kit.porter.below else "up", kit.porter.global_position.y, 
						["-", "UP", "DOWN"][kit.hand], kit.up.crates, kit.down.crates, 
						kit.hoist_crates, kit.hoist_u]
			print("[tunneltest] dump t=%3d %s delivered=%.0f hoists=%d%s" % [int(_tunnel_t), words, 
				d.delivered if d.built else 0.0, d.hoists if d.built else 0, kits])
		"blow":
			if _tunnel_fix.is_empty():
				return
			var ch = _tunnel_fix[0]
			if ch == null or not is_instance_valid(ch):
				print("[tunneltest] blow t=%3d charge gone; cells dug %d rubble %d" % [int(_tunnel_t), 
					tunnels.cells.size(), tunnels.rubble_count()])
				return
			if not ch.built:
				print("[tunneltest] blow t=%3d arming %.0f%%" % [int(_tunnel_t), 
					trench.work_progress(TunnelNet.fixture_key(ch.cell)) * 100.0])
				return
			if _tunnel_stage == 5:

				_tunnel_stage = 6
				command.selected_men = men
				command._order_men_to(tunnels.centre_of(line[line.size() - 1]))
				print("[tunneltest] blow t=%3d charge armed; the section ordered to the far end" % int(_tunnel_t))
				return
			if _tunnel_stage == 6:
				var far_n: = 0
				var far_w: = tunnels.centre_of(line[line.size() - 1])
				for m in men:
					if m.body.global_position.distance_to(far_w) < 9.0:
						far_n += 1
				if far_n >= men.size() - 1:
					_tunnel_stage = 7
					var alive0: = 0
					for m in men:
						if not m.body.dead:
							alive0 += 1
					var dug0: = tunnels.cells.size()
					var went: bool = command.blow_charge(ch.cell)
					var alive1: = 0
					for m in men:
						if not m.body.dead:
							alive1 += 1
					var route: Array = tunnels.cell_route(line[line.size() - 1], line[0])
					print("[tunneltest] BLOWN t=%3d went=%s cells %d -> %d rubble=%d alive %d -> %d route to the hatch: %s"
						%[int(_tunnel_t), str(went), dug0, tunnels.cells.size(), tunnels.rubble_count(), 
							alive0, alive1, "CUT" if route.is_empty() else "%d cells" % route.size()])
					return
				print("[tunneltest] blow t=%3d %d of %d at the far end" % [int(_tunnel_t), far_n, men.size()])
		"traps":
			if _tunnel_fix.is_empty():
				return
			var st: = ""
			for t in _tunnel_fix:
				if t == null or not is_instance_valid(t):
					st += " gone"
					continue
				st += " %s:%s" % [TunnelTrap.KIND_NAME[t.kind].to_lower().replace(" ", "-"), 
					("SPRUNG(%d)" % t.caught) if t.sprung else ("set" if t.built else "%.0f%%"
						%(trench.work_progress(TunnelNet.fixture_key(t.cell)) * 100.0))]
			if all_built and _tunnel_stage == 5:



				_tunnel_stage = 6
				command.selected_men = men
				command.order_tunnel(false, _tunnel_hatch)
				print("[tunneltest] traps t=%3d all set; the section ordered out" % int(_tunnel_t))
			var ours_below: = 0
			for m in men:
				if m.body.below or m.body.traversing_ladder():
					ours_below += 1
			if _tunnel_stage == 6 and ours_below == 0:
				_tunnel_stage = 7
				for s in soldiers:
					if s.team == 1 and not s.dead and not s.downed and s.brain != null and _tunnel_foes.size() < 4:
						_tunnel_foes.append(s)
				var start: = tunnels.centre_of(line[0])
				var k: = 0
				for s in _tunnel_foes:


					s.global_position = start + Vector3(0.4 * float(k % 2) - 0.2, 0.05, -0.5 * float(k / 2))
					s.reset_physics_interpolation()
					s.set_below(true)
					s.halt()
					s.brain.suspended = true
					k += 1
				_tunnel_foe_t = 0.0
				_tunnel_foe_i = 0
				print("[tunneltest] traps t=%3d section out; %d of theirs put in at the hatch end, one let go every %.0f s"
					%[int(_tunnel_t), _tunnel_foes.size(), TUNNELTEST_FOE_EVERY])
			if _tunnel_stage >= 7:
				var far: = tunnels.centre_of(line[line.size() - 1])
				_tunnel_foe_t -= 1.0
				if _tunnel_foe_t <= 0.0 and _tunnel_foe_i < _tunnel_foes.size():
					var nxt: Soldier = _tunnel_foes[_tunnel_foe_i]
					_tunnel_foe_i += 1
					_tunnel_foe_t = TUNNELTEST_FOE_EVERY
					if is_instance_valid(nxt) and nxt.brain != null:
						nxt.brain.suspended = false
						nxt.brain.take_body_back()
				for s in _tunnel_foes:
					if is_instance_valid(s) and not s.dead and not s.downed and s.brain != null\
					and not s.brain.suspended:
						s.brain.take_order(far, null, SoldierBrain.ORDER_COVER_RADIUS, true)
				var foes: = ""
				for s in _tunnel_foes:
					if is_instance_valid(s):
						foes += " %s/y%.1f/%s" % [("dead" if s.dead else ("down" if s.downed else "up")), 
							s.global_position.y, s.brain.state_name() if s.brain != null else "-"]
				print("[tunneltest] traps t=%3d%s | theirs:%s" % [int(_tunnel_t), st, foes])
			else:
				print("[tunneltest] traps t=%3d%s" % [int(_tunnel_t), st])









func _tunnel_war(men: Array) -> void :
	var n: = _tunnel_cells.size()

	var a: Vector3 = tunnels.centre_of(_tunnel_cells[0])
	var b: Vector3 = tunnels.centre_of(_tunnel_cells[n - 1])
	var along: = Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
	var across: = Vector3( - along.z, 0.0, along.x)
	var over_mid: = Vector3((a.x + b.x) * 0.5, 0.0, (a.z + b.z) * 0.5)
	_tunnel_war_t = _tunnel_t
	_tunnel_war_shots = shots[0] + shots[1]
	_tunnel_alert_peak = 0
	_tunnel_alert_secs = 0
	_tunnel_calm.clear()





	var kinds: Array = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MARKSMAN, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN]
	if _tunnel_mode == "war":
		var theirs: = _spawn_squad(1, squads.size(), over_mid + across * 2.0, kinds)
		var ours: = _spawn_squad(0, squads.size(), over_mid - across * 24.0, kinds)
		var i: = 0
		for m in theirs.members:
			var c: Vector3 = tunnels.centre_of(_tunnel_cells[(i + 1) % n])
			var t: Soldier = m.body
			t.global_position = _free_spot(Vector3(c.x, 0.0, c.z) + across * 2.0)
			t.reset_physics_interpolation()
			t.desired_facing = - across
			m.take_order(t.global_position, null, 4.0, true)
			i += 1
		i = 0
		for m in ours.members:
			var c: Vector3 = tunnels.centre_of(_tunnel_cells[(i + 1) % n])
			var o: Soldier = m.body
			o.global_position = _free_spot(Vector3(c.x, 0.0, c.z) - across * 24.0)
			o.reset_physics_interpolation()
			o.desired_facing = across
			m.take_order(o.global_position, null, 4.0, true)
			i += 1
		for m in men:
			_tunnel_calm.append(m.body)
		print("[tunneltest] WAR ABOVE staged at t=%d: %d of theirs on the deck over the run, %d of ours 24 m across it; watching the %d below"
			%[int(_tunnel_t), theirs.members.size(), ours.members.size(), _tunnel_calm.size()])
	else:
		_tunnel_war_sq = squads.size()
		var theirs: = _spawn_squad(1, squads.size(), _tunnel_hatch.surface_point() + across * 6.0, 
			[SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN, 
			SoldierClass.Kind.RIFLEMAN])
		var ours: = _spawn_squad(0, squads.size(), over_mid + across * 2.0, kinds)
		var i: = 0
		for m in theirs.members:


			var c: Vector3 = tunnels.centre_of(_tunnel_cells[clampi(1 + i / 2, 0, n - 1)])
			var t: Soldier = m.body
			t.global_position = c + Vector3(0.0, 0.05, 0.0) + along * (0.8 if i % 2 == 0 else -0.8)
			t.reset_physics_interpolation()
			t.desired_facing = along
			t.set_below(true)
			m.take_order(t.global_position, null, 4.0, true)
			i += 1
		i = 0
		for m in ours.members:
			var c: Vector3 = tunnels.centre_of(_tunnel_cells[(i + 1) % n])
			var o: Soldier = m.body
			o.global_position = _free_spot(Vector3(c.x, 0.0, c.z) + across * (1.5 if i % 2 == 0 else -1.5))
			o.reset_physics_interpolation()
			m.take_order(o.global_position, null, 4.0, true)
			_tunnel_calm.append(o)
			i += 1
		print("[tunneltest] WAR BELOW staged at t=%d: %d of theirs in the tunnel two cells from the hatch, the section of %d at the far end; watching the %d of ours on the deck over it"
			%[int(_tunnel_t), theirs.members.size(), men.size(), _tunnel_calm.size()])








func _tunnel_war_tick(men: Array) -> void :
	var alert: = 0
	var words: = ""
	for s: Soldier in _tunnel_calm:
		if not is_instance_valid(s) or s.dead:
			continue
		var b: SoldierBrain = s.brain
		var hot: bool = b.has_target() or b.in_danger() or s.ducking() or s.suppression > 0.05
		if hot:
			alert += 1



			var now: float = b._now()
			words += " %s%s%s%s%s%s" % [b.state_name(), "+tgt" if b.has_target() else "", 
				("+hurt%.0fs" % (now - b._last_hurt_at)) if now - b._last_hurt_at < SoldierBrain.DANGER_MEMORY else "", 
				("+heard%.0fs" % (now - b._heard_at)) if now - b._heard_at < SoldierBrain.DANGER_HEARD else "", 
				("+sup%.2f" % s.suppression) if s.suppression > 0.05 else "", 
				"+duck" if s.ducking() else ""]
	var fighting: = 0
	for s in soldiers:
		if s.dead or s.brain == null or _tunnel_calm.has(s):
			continue

		if s.below == (_tunnel_mode == "war"):
			continue
		if s.brain.has_target() or s.suppression > 0.05:
			fighting += 1
	_tunnel_alert_peak = maxi(_tunnel_alert_peak, alert)
	if alert > 0:
		_tunnel_alert_secs += 1
	print("[tunneltest] war t=%3d shots=%d fighting=%d alert=%d/%d peak=%d alert_secs=%d |%s"
		%[int(_tunnel_t - _tunnel_war_t), shots[0] + shots[1] - _tunnel_war_shots, fighting, 
			alert, _tunnel_calm.size(), _tunnel_alert_peak, _tunnel_alert_secs, words])

	if _tunnel_mode == "warbelow" and (_tunnel_t - _tunnel_war_t < 12.0 or int(_tunnel_t - _tunnel_war_t) % 5 == 0):
		var foes: = ""
		for s in soldiers:
			if s.team == 1 and s.brain != null and s.name.begins_with("%s_%d" % [TEAM_NAME[1], _tunnel_war_sq]):
				foes += " %s/%v/%s/c%d/%s%s%s" % [s.brain.state_name(), s.global_position.round(), 
					"below" if s.below else "DECK", s.brain.contacts.size(), 
					"tgt" if s.brain.has_target() else "-", "/DEAD" if s.dead else "", 
					"/order" if s.brain.has_order() else "/noorder"]
		print("[tunneltest] theirs:%s" % foes)








var _tunnel_aid_stage: = 0
var _tunnel_aid_cas: Array = []
var _tunnel_aid_t0: = 0.0
var _tunnel_aid_men0: = 0


func _tunnel_aid_tick(men: Array, all_built: bool) -> void :
	if _tunnel_fix.is_empty():
		return
	var post = _tunnel_fix[0]
	var q = _tunnel_fix[1] if _tunnel_fix.size() > 1 else null
	if post == null or not is_instance_valid(post):
		return
	if _tunnel_aid_stage == 0:
		if not all_built:
			print("[tunneltest] aid t=%3d building: post %.0f%% barracks %.0f%%" % [int(_tunnel_t), 
				trench.work_progress(TunnelNet.fixture_key(post.cell)) * 100.0, 
				(trench.work_progress(TunnelNet.fixture_key(q.cell)) * 100.0) if q != null and is_instance_valid(q) else -1.0])
			return
		_tunnel_aid_stage = 1
		_tunnel_aid_t0 = _tunnel_t
		_tunnel_aid_men0 = 0
		for s in soldiers:
			if s.team == 0 and not s.dead:
				_tunnel_aid_men0 += 1


		var far: = tunnels.centre_of(line_cell(mini(5, _tunnel_cells.size() - 1)))
		command.selected_men = men
		command._order_men_to(far)

		if q != null and is_instance_valid(q) and supply != null:
			var got = supply.train(0, Facility.Kind.BARRACKS, SoldierClass.Kind.RIFLEMAN, 
				RtsSettings.cost(CommandLayer.Tool.RIFLEMAN), true)
			print("[tunneltest] aid: post and barracks built at t=%d; a rifleman ordered from %s" % [int(_tunnel_t), 
				"the tunnel barracks" if got == q else ("a shed on the deck" if got != null else "NOBODY")])
		return
	if _tunnel_aid_stage == 1 and _tunnel_t - _tunnel_aid_t0 > 12.0:
		_tunnel_aid_stage = 2
		_tunnel_aid_cas.clear()
		for m in men:
			var s: Soldier = m.body
			if s.dead or not s.below:
				continue
			s.take_damage(s.hp + 5.0, null)
			_tunnel_aid_cas.append(s)
			if _tunnel_aid_cas.size() >= 2:
				break
		print("[tunneltest] aid: %d of the section downed in the channel at t=%d" % [_tunnel_aid_cas.size(), int(_tunnel_t)])
	var cas: = ""
	for s in _tunnel_aid_cas:
		if not is_instance_valid(s):
			continue
		cas += " [%s%s%s%s hp%.0f]" % ["dead" if s.dead else ("downed" if s.downed else "UP"), 
			"/bed" if s.on_stretcher != null and is_instance_valid(s.on_stretcher) and s.on_stretcher.mode == Stretcher.Mode.GROUND else "", 
			"/carried" if s.on_stretcher != null and is_instance_valid(s.on_stretcher) and s.on_stretcher.mode != Stretcher.Mode.GROUND else "", 
			"/healing" if s.being_healed else "", s.hp]
	var below_now: = 0
	var new_below: = 0
	for s in soldiers:
		if s.team == 0 and not s.dead:
			below_now += 1

			if s.below and not men.has(s.brain) and not post.medics.has(s.brain) and s.brain != post.doctor:
				new_below += 1
	var doc: = "-"
	if post.doctor != null and is_instance_valid(post.doctor):
		var d: Soldier = post.doctor.body
		doc = "%s/y%.1f/crouch%.1f" % [post.doctor.state_name(), d.global_position.y, d.crouch_amount]
	print("[tunneltest] aid t=%3d post: %s | doctor %s | cas:%s | barracks: %s | men %d (+%d, %d new below)" % [
		int(_tunnel_t), post.words(), doc, cas, q.words() if q != null and is_instance_valid(q) else "-", 
		below_now, below_now - _tunnel_aid_men0, new_below])


func line_cell(i: int) -> Vector2i:
	return _tunnel_cells[clampi(i, 0, _tunnel_cells.size() - 1)]










var _tunnel_prisoner_v: Soldier = null
var _tunnel_prisoner_t0: = 0.0


func _tunnel_prisoner(men: Array) -> void :
	if surrender == null:
		push_warning("[tunneltest] no surrender layer")
		return
	Surrender.always = true
	var h: TunnelEntrance = _tunnel_hatch
	var head: Vector3 = h.surface_point()
	var spot: Vector3 = _free_spot(head + Vector3(14.0, 0.0, 6.0))
	var sq: = _spawn_squad(1, squads.size(), spot, [SoldierClass.Kind.RIFLEMAN])
	var v: Soldier = sq.members[0].body
	v.halt()
	v.global_position = spot
	v.reset_physics_interpolation()
	var bearing: = [0.0, 2.2, -2.2]
	var toward: Vector3 = (head - spot).normalized()
	for i in mini(3, men.size()):
		var e: Soldier = men[i].body
		var p: = _free_spot(spot + toward.rotated(Vector3.UP, bearing[i]) * 8.0)
		e.halt()

		men[i].clear_order(true)
		e.global_position = p
		e.reset_physics_interpolation()
		e.desired_facing = (spot - p).normalized()
		v.brain.note_contact(e)
	for i in range(3, men.size()):
		men[i].take_order(_free_spot(head + Vector3(-6.0 + float(i) * 1.5, 0.0, 8.0)), null, 3.0, true)
	_tunnel_prisoner_v = v
	_tunnel_prisoner_t0 = _tunnel_t
	if surrender.force(v):
		print("[tunneltest] prisoner: one of theirs staged %.0f m from the hatch and forced; three of ours round him"
			%spot.distance_to(head))
	else:
		print("[tunneltest] prisoner: staged but could not be forced (%s)" % surrender.explain(v))


func _tunnel_prisoner_tick(_men: Array) -> void :
	var v: Soldier = _tunnel_prisoner_v
	if v == null or not is_instance_valid(v):
		return
	var c = surrender.record_of(v) if surrender != null else null
	var phase: = "-"
	var guard: = "-"
	if c != null:
		phase = Surrender.PHASE_NAME[c.phase]
		if c.captor != null and is_instance_valid(c.captor):
			guard = "%s/%s%s" % ["below" if c.captor.below else "deck", 
				"rungs" if c.captor.traversing_ladder() else "", "/dead" if c.captor.dead else ""]
	var talk: = "-"
	var answers: = 0
	if interrogation != null:
		var t = interrogation.talk_of(v)
		if t != null:
			talk = "%s/rounds%d/held_i%d" % [Interrogation.STAGE_NAME[t.stage], t.rounds, t.held_i]
		answers = interrogation.answers
	var saying: = ""
	if interrogation != null:
		var u: Dictionary = interrogation.saying(v)
		if not u.is_empty():
			saying = " prisoner:\"%s\"" % String(u.get("text", ""))
		if c != null and c.captor != null and is_instance_valid(c.captor):
			var u2: Dictionary = interrogation.saying(c.captor)
			if not u2.is_empty():
				saying += " guard:\"%s\"" % String(u2.get("text", ""))
	print("[tunneltest] prisoner t=%3d phase=%s man=%s%s%s guard=%s talk=%s answers=%d held=%d%s" % [
		int(_tunnel_t - _tunnel_prisoner_t0), phase, "below" if v.below else "deck", 
		"/rungs" if v.traversing_ladder() else "", "/cuffed" if v.cuffed else "", 
		guard, talk, answers, surrender.held_count() if surrender != null else 0, saying])















const RAID_STAGE_SHORT: = 24.0
const AMBUSH_STAGE_PASS: = 11.0
const RUN_STAGE_M: = 110.0
var _tunnel_ai_exit: TunnelEntrance = null
var _tunnel_ai_walk: Squad = null
var _tunnel_ai_shots: = 0
var _tunnel_ai_dead: = [0, 0]


func _tunnel_ai_test() -> void :
	var foe: = 1
	if not Faction.can_tunnel(faction_of(foe)):
		push_warning("[tunneltest] team 1 is not a digging faction: run with --enemy=rebels")
		return
	if rts_commander == null or supply == null:
		push_warning("[tunneltest] no general (RTS only)")
		return



	supply.credit(0, 1500.0)
	supply.credit(foe, 1500.0)
	var rear: Fob = null
	var mine: Fob = null
	for t in [foe, 0]:
		for f: Fob in supply.fobs:
			if is_instance_valid(f) and f.built and f.team == t:
				if t == foe:
					rear = f
				else:
					mine = f
		if (t == foe and rear != null) or (t == 0 and mine != null):
			continue
		var site: = _medic_base_site(_home(t) + _inward(t) * 30.0, t)
		var base: Fob = supply.build_fob(site, t) if site != Vector3.INF else null
		if base == null:
			push_warning("[tunneltest] no base site for team %d near %v" % [t, _home(t)])
			return
		_medic_finish(base.site_cell, base)
		base.deliver(base.ammo_max())
		if t == foe:
			rear = base
		else:
			mine = base
	if rear == null or mine == null:
		push_warning("[tunneltest] both sides need a built base (rear %s, ours %s)" % [rear, mine])
		return





	var toward: Vector3 = mine.global_position - rear.global_position
	toward.y = 0.0
	toward = toward.normalized()
	var to: Vector3
	if _tunnel_mode == "raid":
		to = mine.global_position - toward * RAID_STAGE_SHORT
	else:
		to = rear.global_position.lerp(mine.global_position, 0.55)
	var start: Vector3 = to - toward * RUN_STAGE_M
	var home: TunnelEntrance = null
	for r in [0.0, 6.0, 12.0, 18.0, 26.0]:
		for k in 12:
			var a: = float(k) * TAU / 12.0
			var at: Vector3 = start + Vector3(cos(a), 0.0, sin(a)) * r
			if TunnelEntrance.placement_error(self, at, foe) != "":
				continue
			home = tunnels.build_entrance(at, foe)
			if home != null:
				break
		if home != null:
			break
	if home == null:
		push_warning("[tunneltest] no hatch site near %v" % start)
		return
	tunnels.finish_entrance_now(home)
	var cells: Array = RtsTunnel.l_path(home.cell, trench.cell_of(to))
	var opened: = 0
	var last: Vector2i = home.cell
	for c in cells:
		if not tunnels.can_hold(c) and not tunnels.has(c):
			break
		tunnels.finish_now(c, foe)
		opened += 1
		last = c

	var ex: TunnelEntrance = null
	for k in range(cells.size() - 1, -1, -1):
		var c: Vector2i = cells[k]
		if not tunnels.has(c):
			continue
		ex = tunnels.build_exit(c, foe)
		if ex != null:
			break
	if ex == null:
		push_warning("[tunneltest] no exit could be sunk along the run's end")
		return
	tunnels.finish_entrance_now(ex)
	_tunnel_hatch = home
	_tunnel_ai_exit = ex
	_tunnel_cells = []
	for c in cells:
		if tunnels.has(c):
			_tunnel_cells.append(c)
	_tunnel_t = 0.0
	_tunnel_stage = 0
	_tunnel_ai_shots = shots[0] + shots[1]
	_tunnel_ai_dead = [dead_count(0), dead_count(1)]


	var pic: RtsPicture = rts_commander._pic(foe)
	if _tunnel_mode == "raid":
		pic.told_by_prisoner(&"base", {"base": mine}, Interrogation.TOLD_CONF)
	else:
		for k in 6:
			var a: = float(k) * TAU / 6.0
			pic.note_activity(ex.surface_point() + Vector3(cos(a), 0.0, sin(a)) * 9.0, 1.5)
	print("[tunneltest] %s staged: home hatch at %v by their rear base, %d cells opened, exit at %v %.0f m from %s%s"
		%[_tunnel_mode.to_upper(), home.surface_point().round(), opened, ex.surface_point().round(), 
			ex.surface_point().distance_to(mine.global_position if _tunnel_mode == "raid" else to), 
			"our base" if _tunnel_mode == "raid" else "the open ground between the bases", 
			" (a cellar)" if ex.cellar else ""])
	look_at_ground(ex.surface_point())


func dead_count(team: int) -> int:
	var n: = 0
	for s in retired:
		if is_instance_valid(s) and s.team == team:
			n += 1
	for s in soldiers:
		if s.team == team and s.dead:
			n += 1
	return n


func _tunnel_ai_tick() -> void :
	var foe: = 1
	var op: = ""
	var phase: = -1
	var rally: = Vector3.INF
	var party: Array = []
	if rts_commander != null and rts_commander.ops != null:
		for o in rts_commander.ops._ops.get(foe, []):
			if int(o.kind) >= RtsOps.Kind.TUNNEL_CLEAR:
				phase = maxi(phase, int(o.phase))
				op += "%s:%s@%.0fs " % [RtsOps.KIND_NAME[int(o.kind)], RtsOps.PHASE_NAME[int(o.phase)], 
					rts_commander.ops._sim() - float(o.since)]
				if int(o.phase) == RtsOps.Phase.MUSTER or int(o.phase) == RtsOps.Phase.ENTER:
					rally = o.get("rally", Vector3.INF)
					party = rts_commander.ops._op_men(o)
	if op == "":
		op = "-"
	var below_n: = 0
	var rungs: = 0
	var up_at_exit: = 0
	var ex: TunnelEntrance = _tunnel_ai_exit
	for s in soldiers:
		if s.team != foe or s.dead:
			continue
		if s.traversing_ladder():
			rungs += 1
		elif s.below:
			below_n += 1
		elif ex != null and Vector2(s.global_position.x - ex.surface_point().x, 
				s.global_position.z - ex.surface_point().z).length() < 30.0:
			up_at_exit += 1


	if _tunnel_mode == "ambush" and _tunnel_stage == 0 and phase == RtsOps.Phase.LIE:
		_tunnel_stage = 1
		var head: Vector3 = ex.surface_point()
		var from: Vector3 = _free_spot(head + Vector3(28.0, 0.0, 6.0))
		var sq: = _spawn_squad(0, squads.size(), from, 
			[SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN, 
			SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MARKSMAN])
		_tunnel_ai_walk = sq
		var i: = 0
		for m in sq.members:
			var t: Soldier = m.body
			t.global_position = _free_spot(from + Vector3(float(i % 3) * 1.6, 0.0, float(i / 3) * 1.6))
			t.reset_physics_interpolation()
			m.take_order(_free_spot(head + Vector3( - AMBUSH_STAGE_PASS + float(i % 3) * 1.4, 0.0, 
				4.0 + float(i / 3) * 1.4)), null, 3.0, true)
			i += 1
		print("[tunneltest] ambush: the party lies under the exit; a section of ours (%d) walked to %.0f m past the hole"
			%[sq.members.size(), AMBUSH_STAGE_PASS])
	print("[tunneltest] %s t=%3d op=%s theirs: below=%d rungs=%d up_at_exit=%d | dead ours=%d theirs=%d | shots=%d"
		%[_tunnel_mode, int(_tunnel_t), op, below_n, rungs, up_at_exit, 
			dead_count(0) - int(_tunnel_ai_dead[0]), dead_count(1) - int(_tunnel_ai_dead[1]), 
			shots[0] + shots[1] - _tunnel_ai_shots])


	if int(_tunnel_t) % 5 == 0 and not party.is_empty():
		var words: = ""
		var head: Vector3 = _tunnel_hatch.surface_point()
		for m in party:
			var t: Soldier = m.body
			words += " %s/r%.0f/h%.0f%s%s" % [m.state_name(), 
				Vector2(t.global_position.x - rally.x, t.global_position.z - rally.z).length() if rally != Vector3.INF else -1.0, 
				Vector2(t.global_position.x - head.x, t.global_position.z - head.z).length(), 
				"/ord" if m.has_order() else "", "/B" if t.below else ""]
		print("[tunneltest] party:%s" % words)









const CLEAR_STAGE_R: = 30.0


func _tunnel_clear(men: Array) -> void :
	var h: TunnelEntrance = _tunnel_hatch
	var head: Vector3 = h.surface_point()
	var n: = _tunnel_cells.size()
	var a: Vector3 = tunnels.centre_of(_tunnel_cells[0])
	var b: Vector3 = tunnels.centre_of(_tunnel_cells[n - 1])
	var along: = Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()


	var kinds8: Array = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MARKSMAN, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN]
	var kinds6: Array = kinds8.slice(0, 6)
	_tunnel_clear_sq.clear()
	var foe: int = 1
	for k in 2:
		var across: = Vector3( - along.z, 0.0, along.x) * (1.0 if k == 0 else -1.0)
		var at: Vector3 = _free_spot(head - along * CLEAR_STAGE_R + across * 9.0)
		var sq: = _spawn_squad(foe, squads.size(), at, kinds8 if k == 0 else kinds6)
		_tunnel_clear_sq.append(sq)
		var i: = 0
		for m in sq.members:
			var t: Soldier = m.body
			t.global_position = _free_spot(at + across * float(i % 4) * 1.6 - along * float(i / 4) * 1.6)
			t.reset_physics_interpolation()
			t.desired_facing = along
			i += 1
	_tunnel_clear_shots = shots[0] + shots[1]
	_tunnel_clear_t = _tunnel_t


	print("[tunneltest] CLEAR staged at t=%d: %d of theirs in two sections %.0f m off the hatch with no orders; the section of %d holds the far end"
		%[int(_tunnel_t), _tunnel_clear_sq[0].members.size() + _tunnel_clear_sq[1].members.size(), 
			CLEAR_STAGE_R, men.size()])




func _tunnel_clear_tick(men: Array) -> void :
	var below_theirs: = 0
	var rungs_theirs: = 0
	var dead_theirs: = 0
	var alive_theirs: = 0
	for sq in _tunnel_clear_sq:
		if not is_instance_valid(sq):
			continue
		for m in sq.members:
			var t: Soldier = m.body
			if t.dead:
				dead_theirs += 1
				continue
			alive_theirs += 1
			if t.traversing_ladder():
				rungs_theirs += 1
			elif t.below:
				below_theirs += 1
	var ours_alive: = 0
	var ours_below: = 0
	for s in soldiers:
		if s.team == 0 and not s.dead and s.brain != null:
			ours_alive += 1
			if s.below:
				ours_below += 1
	var op: = "-"
	var pic: = ""
	if rts_commander != null and rts_commander.ops != null:
		for o in rts_commander.ops._ops.get(1, []):
			if int(o.kind) >= RtsOps.Kind.TUNNEL_CLEAR:
				op = "%s:%s@%.0fs" % [RtsOps.KIND_NAME[int(o.kind)], RtsOps.PHASE_NAME[int(o.phase)], 
					rts_commander.ops._sim() - float(o.since)]
		var p: RtsPicture = rts_commander.pictures.get(1)
		if p != null:
			pic = " known=%d walked=%d" % [p.hatches.size(), p.walked.size()]
	print("[tunneltest] clear t=%3d op=%s%s theirs: below=%d rungs=%d alive=%d dead=%d | ours alive=%d below=%d | shots=%d"
		%[int(_tunnel_t - _tunnel_clear_t), op, pic, below_theirs, rungs_theirs, alive_theirs, 
			dead_theirs, ours_alive, ours_below, shots[0] + shots[1] - _tunnel_clear_shots])


	if int(_tunnel_t - _tunnel_clear_t) % 5 == 0 and rts_commander != null and rts_commander.ops != null:
		var rally: = Vector3.INF
		for o in rts_commander.ops._ops.get(1, []):
			if int(o.kind) >= RtsOps.Kind.TUNNEL_CLEAR:
				rally = o.get("rally", Vector3.INF)
		var words: = ""
		for sq in _tunnel_clear_sq:
			if not is_instance_valid(sq):
				continue
			words += " [%s@%s]" % [Squad.CMD_NAME[sq.cmd], sq.plan_name() if sq.has_method("plan_name") else "?"]
			for m in sq.members:
				var t: Soldier = m.body
				if t.dead:
					continue
				words += " %s/r%.0f/h%.0f%s/p%d%s/o%.0f" % [m.state_name(), 
					Vector2(t.global_position.x - rally.x, t.global_position.z - rally.z).length() if rally != Vector3.INF else -1.0, 
					Vector2(t.global_position.x - _tunnel_hatch.surface_point().x, t.global_position.z - _tunnel_hatch.surface_point().z).length(), 
					"/ord" if m.has_order() else "", t.path.size(), "m" if t.is_moving() else "s", 
					Vector2(m.objective.x - rally.x, m.objective.z - rally.z).length() if rally != Vector3.INF else -1.0]
		print("[tunneltest] theirs:%s" % words)





func note_hatch_found(team: int, e: TunnelEntrance, _now: float) -> void :
	print("[tunnel] %s found a hatch of %s's at %v%s" % [TEAM_NAME[team % TEAM_NAME.size()], 
		TEAM_NAME[e.team % TEAM_NAME.size()], e.surface_point().round(), 
		" (a cellar)" if e.cellar else ""])


















const ENEMY_STAGE_R: = [58.0, 66.0, 74.0, 34.0, 44.0]
var _tunnel_enemy_stage: = 0
var _tunnel_enemy_picket: Squad = null
var _tunnel_enemy_shots: = 0


func _tunnel_enemy_test() -> void :
	var men: Array = []
	for s in soldiers:
		if s.dead or s.team != 0 or s.brain == null:
			continue
		men.append(s.brain)
		if men.size() >= 8:
			break
	if men.is_empty():
		push_warning("[tunneltest] no men on team 0")
		return
	var foe: = 1
	var here: Vector3 = men[0].body.global_position
	var hatch: TunnelEntrance = null
	var line: Array[Vector2i] = []
	for ring in ENEMY_STAGE_R:
		for step in 8:
			var a: = float(step) * TAU / 8.0 + 0.2
			var at: = Vector3(here.x + cos(a) * float(ring), 0.0, here.z + sin(a) * float(ring))
			if TunnelEntrance.placement_error(self, at, foe) != "":
				continue
			var c: = trench.cell_of(at)
			for d: Vector2i in TrenchNet.DIRS:
				var side: = Vector2i( - d.y, d.x)
				var run: Array[Vector2i] = []
				var ok: = true
				var half_n: = TUNNELTEST_CELLS / 2
				for i in range(1, half_n + 1):
					run.append(c + d * i)
				for i in range(1, TUNNELTEST_CELLS - half_n + 1):
					run.append(c + d * half_n + side * i)
				for cc in run:
					if not tunnels.can_hold(cc):
						ok = false
						break
				if ok:
					line = run
					break
			if line.is_empty():
				continue
			hatch = tunnels.build_entrance(at, foe)
			if hatch != null:
				break
			line = []
		if hatch != null:
			break
	if hatch == null:
		push_warning("[tunneltest] nowhere near %v would take a hatch of theirs" % here)
		return
	_tunnel_hatch = hatch
	_tunnel_cells = line
	_tunnel_t = 0.0
	_tunnel_enemy_stage = 0


	var keys: Array = [hatch.cell]
	for c in line:
		if tunnels.plan_cell(c, foe):
			keys.append(TunnelNet.key_of(c))
	if NetWorks.outer(self):
		NetWorks.root(self, trench.finish_works.bind(keys), [NetWorks.Ev.DONE, keys])
	else:
		trench.finish_works(keys)

	var far: Vector3 = tunnels.centre_of(line[line.size() - 1])
	var near_far: Vector3 = tunnels.centre_of(line[line.size() - 2])
	var sq: = _spawn_squad(foe, squads.size(), far, 
		[SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG])
	_tunnel_enemy_picket = sq
	var i: = 0
	for m in sq.members:
		var t: Soldier = m.body
		t.global_position = (far if i == 0 else near_far) + Vector3(0.0, 0.05, 0.0)
		t.reset_physics_interpolation()
		t.set_below(true)




		m.take_order(t.global_position, null, SoldierBrain.ORDER_COVER_RADIUS, true)
		m.suspended = true
		i += 1
	_tunnel_enemy_shots = shots[0] + shots[1]

	var head: Vector3 = hatch.surface_point()
	var toward: = Vector3(head.x - here.x, 0.0, head.z - here.z).normalized()
	command.selected_men = men
	command._order_men_to(head - toward * 8.0)
	print("[tunneltest] ENEMY tunnel staged: their hatch at %v (%.0f m off), %d cells open, a picket of %d at the far end; the section of %d walks to it; fog %s, known now %s"
		%[head.round(), Vector2(head.x - here.x, head.z - here.z).length(), tunnels.cells.size(), 
			sq.members.size(), men.size(), "on" if tunnels.fog != null and tunnels.fog.on() else "OFF", 
			str(command.hatch_known(hatch))])


func _tunnel_enemy_tick(delta: float) -> void :
	var h: TunnelEntrance = _tunnel_hatch
	if h == null or not is_instance_valid(h):
		return
	var was: = int(_tunnel_t)
	_tunnel_t += delta
	var men: Array = []
	for s in soldiers:
		if not s.dead and s.team == 0 and s.brain != null:
			men.append(s.brain)
			if men.size() >= 8:
				break
	var fog: TunnelFog = tunnels.fog
	var known: bool = command.hatch_known(h)
	if _tunnel_enemy_stage == 0 and known and not men.is_empty():


		_tunnel_enemy_stage = 1
		command.selected_men = men
		command.net_mouse = [h.global_position, trench.cell_of(h.global_position)]
		var cue: Array = command._hover_hatch_target()
		var went: bool = command._hatch_click(command._hatch_under_mouse())
		command.net_mouse = null
		print("[tunneltest] enemy t=%3d their hatch is KNOWN; right-click on it: cue %s, spent %s, %d men sent down it"
			%[int(_tunnel_t), "down" if cue.size() == 2 and bool(cue[1]) else str(cue), str(went), men.size()])
	if not view_below:
		look_at_ground(h.global_position + Vector3(0.0, 0.0, 2.0))
	var below_n: = 0
	var rungs: = 0
	for m in men:
		if m.body.traversing_ladder():
			rungs += 1
		elif m.body.below:
			below_n += 1
	if _tunnel_mode == "enemyview" and below_n > 0 and not view_below and _tunnel_enemy_stage < 3:
		set_view_below(true)
		look_at_ground(tunnels.centre_of(_tunnel_cells[_tunnel_cells.size() / 2]))


	if below_n > 0 and _tunnel_enemy_picket != null and is_instance_valid(_tunnel_enemy_picket):
		for m in _tunnel_enemy_picket.members:
			if is_instance_valid(m) and m.suspended:
				m.suspended = false
				m.take_order(m.body.global_position, null, SoldierBrain.ORDER_COVER_RADIUS, true)
	if int(_tunnel_t) == was:
		return
	var alive: = 0
	var drawn: = 0
	if _tunnel_enemy_picket != null and is_instance_valid(_tunnel_enemy_picket):
		for m in _tunnel_enemy_picket.members:
			if is_instance_valid(m) and m.body != null and not m.body.dead:
				alive += 1
				if m.body.visible:
					drawn += 1
	var known_cells: int = fog.known_of_theirs() if fog != null else -1
	print("[tunneltest] enemy t=%3d hatch=%s known_cells=%d/%d below=%d rungs=%d up=%d picket=%d alive %d drawn view=%s shots=%d"
		%[int(_tunnel_t), "known" if known else "unknown", known_cells, _tunnel_cells.size() + 1, 
			below_n, rungs, men.size() - below_n - rungs, alive, drawn, str(view_below), 
			shots[0] + shots[1] - _tunnel_enemy_shots])
	if alive > 0 and _tunnel_enemy_picket != null and is_instance_valid(_tunnel_enemy_picket):
		var words: = ""
		for m in _tunnel_enemy_picket.members:
			if is_instance_valid(m) and m.body != null and not m.body.dead:
				words += " %s/y%.1f%s%s/sq:%s" % [m.state_name(), m.body.global_position.y, 
					"/ord" if m.has_order() else "", "/L%d" % m.body.ladder if m.body.ladder != 0 else "", 
					str(_tunnel_enemy_picket.cmd)]
		print("[tunneltest] enemy picket:%s" % words)


	if _tunnel_enemy_stage == 1 and below_n >= men.size() and men.size() > 0:
		_tunnel_enemy_stage = 2
		command.selected_men = men
		command._order_men_to(tunnels.centre_of(_tunnel_cells[_tunnel_cells.size() - 1]))
		print("[tunneltest] enemy t=%3d all %d below; ordered on to the far end (known %d/%d)"
			%[int(_tunnel_t), men.size(), known_cells, _tunnel_cells.size() + 1])




















func _tower_nav_rects(t: Tower) -> Array:
	var c: = t.global_position
	var h: = Tower.SHAFT * 0.5
	var out: Array = [Rect2(c.x - h, c.z - h, Tower.SHAFT, Tower.SHAFT)]
	for e: float in [-1.0, 1.0]:
		var x0: float = c.x + e * (Tower.BODY * 0.5 - 0.05)
		var x1: float = x0 + e * Tower.STUB_LEN
		out.append(Rect2(minf(x0, x1), c.z - Tower.STUB_T * 0.5, Tower.STUB_LEN, Tower.STUB_T))
	return out


func _rect_gap(p: Vector3, r: Rect2) -> float:
	var dx: = maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0)
	var dz: = maxf(maxf(r.position.y - p.z, p.z - r.end.y), 0.0)
	return Vector2(dx, dz).length()



func _nav_free(p: Vector3) -> Vector3:
	if not map.is_solid_world(p):
		return p
	var c: = map.nearest_free(p)
	return map.fine_to_world(c.x, c.y)


func _tower_nav_static(t: Tower) -> void :
	var c: = t.global_position
	var h: = Tower.SHAFT * 0.5
	var rects: = _tower_nav_rects(t)

	var n_in: = 0
	var n_solid: = 0
	var x: = - h + 0.1
	while x <= h - 0.1:
		var z: = - h + 0.1
		while z <= h - 0.1:
			n_in += 1
			if map.is_solid_world(c + Vector3(x, 0.0, z)):
				n_solid += 1
			z += 0.25
		x += 0.25

	var d: = h + TacticalMap.SOLDIER_RADIUS + 0.35
	var n_ring: = 0
	var n_free: = 0
	for side in 4:
		var u: = - d
		while u <= d:
			var p: = c + (Vector3(u, 0.0, d) if side == 0 else Vector3(u, 0.0, - d) if side == 1\
			else Vector3(d, 0.0, u) if side == 2 else Vector3( - d, 0.0, u))
			var near_stub: = false
			for k in range(1, rects.size()):
				if (rects[k] as Rect2).grow(TacticalMap.SOLDIER_RADIUS + 0.3).has_point(Vector2(p.x, p.z)):
					near_stub = true
			if not near_stub:
				n_ring += 1
				if not map.is_solid_world(p):
					n_free += 1
			u += 0.25
	var foot_free: = not map.is_solid_world(t.ladder_foot())
	var veh_in: = map.is_vehicle_blocked(c)
	var dv: = h + TacticalMap.VEHICLE_RADIUS + 0.6
	var veh_free: = 0
	for a in 16:
		var ang: = TAU * float(a) / 16.0
		var q: = c + Vector3(cos(ang), 0.0, sin(ang)) * (dv / maxf(absf(cos(ang)), absf(sin(ang))))
		var stubby: = false
		for k in range(1, rects.size()):
			if _rect_gap(q, rects[k]) < TacticalMap.VEHICLE_RADIUS + 0.3:
				stubby = true
		if stubby or not map.is_vehicle_blocked(q):
			veh_free += 1
	print("[towernav] grid  shaft solid %d/%d  ring free %d/%d  ladder foot free=%s  hull grid: centre blocked=%s, ring %d/16 drivable"
		%[n_solid, n_in, n_free, n_ring, foot_free, veh_in, veh_free])

	_nav_routes = [[Vector3(-16, 0, 0), Vector3(16, 0, 0), 0], 
		[Vector3(0, 0, -16), Vector3(0, 0, 16), 0], 
		[Vector3(-12, 0, -12), Vector3(12, 0, 12), 0], 
		[Vector3(-12, 0, 12), Vector3(12, 0, -12), 0], 


		[Vector3(-4.0, 0, -2.2), Vector3(-4.0, 0, 2.2), 0], 
		[Vector3(4.0, 0, 2.2), Vector3(-4.0, 0, -2.2), 0]]

	var kinds: = {"HIGH": 0, "LOW": 0, "TRENCH": 0}
	for cp: CoverPoint in cover.points:
		if cp.source_box in t._boxes:
			kinds[["HIGH", "LOW", "TRENCH"][cp.kind]] += 1
	var up: = 0
	for cp in cover.near(c, 8.0):
		if cp.upper and t.contains(cp.position):
			up += 1
	print("[towernav] cover on the shaft and stubs: %d lean (HIGH), %d crouch (LOW); %d parapet stations findable by `near`"
		%[kinds.HIGH, kinds.LOW, up])




func _tower_nav_route(t: Tower, pair: Array) -> bool:
	var c: = t.global_position
	var rects: = _tower_nav_rects(t)
	var a: = _nav_free(c + (pair[0] as Vector3))
	var b: = _nav_free(c + (pair[1] as Vector3))
	map.want_exact = true
	var path: = map.find_path(a, b)
	map.want_exact = false
	if path.is_empty():
		if map.last_path_deferred and int(pair[2]) < 60:
			pair[2] = int(pair[2]) + 1
			return false
		print("[towernav] route %v -> %v  EMPTY (deferred=%s after %d tries)"
			%[pair[0], pair[1], map.last_path_deferred, int(pair[2])])
		return true
	var pts: = PackedVector3Array([a])
	pts.append_array(path)
	var inside: = 0
	var gap: = INF
	var length: = 0.0
	for i in range(1, pts.size()):
		var p0: Vector3 = pts[i - 1]
		var p1: Vector3 = pts[i]
		var seg: = Vector2(p1.x - p0.x, p1.z - p0.z).length()
		length += seg
		var steps: = maxi(1, int(ceil(seg / 0.2)))
		for k in steps + 1:
			var q: = p0.lerp(p1, float(k) / float(steps))
			for r: Rect2 in rects:
				if r.has_point(Vector2(q.x, q.z)):
					inside += 1
			gap = minf(gap, _rect_gap(q, rects[0]))
	print("[towernav] route %v -> %v  inside=%d  closest to the shaft %.2f m  length %.1f / straight %.1f"
		%[pair[0], pair[1], inside, gap, length, Vector2(b.x - a.x, b.z - a.z).length()])
	return true


func _tower_nav_begin(t: Tower, men: Array) -> void :
	_tower_nav_static(t)
	var c: = t.global_position
	var west: = _nav_free(c + Vector3(-16.0, 0.0, 0.0))
	_nav_goal = _nav_free(c + Vector3(16.0, 0.0, 0.0))
	_nav_men = men
	for i in men.size():
		var b: Soldier = men[i].body
		b.halt()
		b.global_position = _nav_free(west + Vector3(0.0, 0.0, (float(i) - 3.5) * 1.1)) + Vector3.UP * 0.1
		b.reset_physics_interpolation()
	command.selected_men = men
	command._order_men_to(_nav_goal)
	_tower_stage = 1
	_nav_t = 0.0
	print("[towernav] %d men from %v ordered to %v, straight through the tower" % [men.size(), west, _nav_goal])


func _tick_tower_nav(delta: float) -> void :
	var t: Tower = _tower_watch
	_nav_t += delta
	if not _nav_routes.is_empty():
		if _tower_nav_route(t, _nav_routes[0]):
			_nav_routes.pop_front()
	var shaft: Rect2 = _tower_nav_rects(t)[0]
	var inner: = shaft.grow(-0.05)
	for m in _nav_men:
		var b: Soldier = m.body
		if b.dead or b.global_position.y > 1.0:
			continue
		var q: = Vector2(b.global_position.x, b.global_position.z)
		if inner.has_point(q):
			_nav_inside += 1
		_nav_min_gap = minf(_nav_min_gap, _rect_gap(b.global_position, shaft))
	match _tower_stage:
		1:




			var past: = 0
			var settled: = 0
			for m in _nav_men:
				if m.body.global_position.x > shaft.end.x:
					past += 1
				if not m.body.is_moving():
					settled += 1
			if (settled == _nav_men.size() and _nav_t > 3.0) or _nav_t > 45.0:
				var who: = ""
				for m in _nav_men:
					var bp: Vector3 = m.body.global_position
					var cpt: CoverPoint = m.cp
					who += " x%+.1f/g%.1f/%s/%s" % [bp.x - t.global_position.x, 
						bp.distance_to(_nav_goal), m.state_name(), 
						"-" if cpt == null else ("T" if cpt.source_box in t._boxes else "o")]
				print("[towernav] across: %d/%d past the tower, %d/%d settled, after %.1f s  man-frames inside the shaft=%d  closest any man came to its face %.2f m |%s"
					%[past, _nav_men.size(), settled, _nav_men.size(), _nav_t, 
						_nav_inside, _nav_min_gap, who])
				_tower_stage = 2
				_nav_t = 0.0
				command.selected_men = _nav_men
				command._order_men_to(_nav_free(t.global_position
					+ Vector3( - (Tower.SHAFT * 0.5 + 1.4), 0.0, 1.2)))
		2, 3:
			if _nav_t < 18.0:
				return
			_tower_nav_cover_report("beside the west face" if _tower_stage == 2 else "beside the back face")
			if _tower_stage == 2:
				_tower_stage = 3
				_nav_t = 0.0
				command.selected_men = _nav_men
				command._order_men_to(_nav_free(t.global_position
					+ Vector3(1.0, 0.0, - (Tower.SHAFT * 0.5 + 1.4))))
			else:
				_tower_stage = 4
				print("[towernav] done: man-frames inside the shaft over the whole run=%d" % _nav_inside)


func _tower_nav_cover_report(where: String) -> void :
	var t: Tower = _tower_watch
	var shaft: Rect2 = _tower_nav_rects(t)[0]
	var on: = 0
	var line: = ""
	for m in _nav_men:
		var cp: CoverPoint = m.cp
		if cp == null:
			line += " -"
			continue
		var mine: bool = cp.source_box in t._boxes
		if mine:
			on += 1
		line += " %s%s@%.1fm" % ["T" if mine else "o", ["H", "L", "D"][cp.kind], 
			_rect_gap(m.body.global_position, shaft)]
		pass
	print("[towernav] cover %s: %d/%d holding a slot on the tower |%s   (T=tower o=other, H=lean L=crouch, @=metres from the shaft)"
		%[where, on, _nav_men.size(), line])











func _mg_test() -> void :
	if arena == null or soldiers.is_empty():
		return
	var gunner: Soldier = null
	for s in soldiers:
		if not s.dead and s.team == 0 and s.brain != null:
			gunner = s
			break
	if gunner == null:
		return


	var at: Vector3 = gunner.global_position + Vector3(3.0, 0.0, 0.0)
	var n: = build_mg_nest(at, 0)
	if n == null:
		return
	_mg_target = n
	_mg_t = 0.0
	n.order_to_man(gunner, gunner.brain)


	var face: = Vector3(sin(n.home_yaw), 0.0, cos(n.home_yaw))
	var placed: = 0
	for s in soldiers:
		if s.dead or s.team == 0:
			continue
		s.global_position = at + face * 34.0\
		+ Vector3(float(placed) * 2.4 - 2.4, 0.2, 0.0)
		placed += 1
		if placed >= 3:
			break
	print("[mgtest] nest at %v facing %.0f deg, %d enemies put in front of it"
		%[at, rad_to_deg(n.home_yaw), placed])

















func _pit_test() -> void :
	var hull: Vehicle = null


	for v: Vehicle in vehicles:
		if is_instance_valid(v) and not v.dead and v.team == 0 and v.is_tank()\
		and v.heli == null:
			hull = v
			break
	if hull == null:
		for v: Vehicle in vehicles:
			if is_instance_valid(v) and not v.dead and v.team == 0\
			and not v.is_soft_skin() and not v.is_battery() and v.heli == null:
				hull = v
				break


	if hull == null and cfg != null and cfg.mode == MatchConfig.Mode.RTS and arena != null:
		hull = spawn_rts_vehicle(0, _home(0) + _inward(0) * 30.0, Vehicle.Kind.TANK)
	if hull == null:
		push_warning("[pittest] no hull on team 0")
		return



	var nose: = - hull.global_transform.basis.z
	nose.y = 0.0
	nose = nose.normalized() if nose.length_squared() > 0.01 else Vector3.FORWARD
	var pit: TankPit = null
	for ring in [26.0, 34.0, 42.0, 20.0]:
		for step in 8:
			var a: = float(step) * TAU / 8.0
			var at: Vector3 = hull.global_position\
			+ nose.rotated(Vector3.UP, a) * ring
			pit = build_tank_pit(at, 0)
			if pit != null:
				break
		if pit != null:
			break
	if pit == null:
		push_warning("[pittest] nowhere on this map would take a pit")
		return
	if not _pit_dig:
		pit.finish_now()
	_pit_watch = pit
	if _pit_dig:


		print("[pittest] staked %d cells, leaving them to the working party"
			%pit.site_cells.size())
		return
	if command != null:
		command.selected_vehicles = [hull]
		command._order_vehicles_to(pit.bay_centre())
	_pit_hull = hull
	print("[pittest] %s -> pit at %v, facing %v, %.1f m away; dug for the %s: depth %.2f, bay %.2f, ramp %.2f"
		%[Vehicle.KIND_NAME[hull.kind], pit.bay_centre(), pit.axis(), 
			hull.global_position.distance_to(pit.bay_centre()), 
			Vehicle.KIND_NAME[pit.mbt], pit.depth, pit.bay_len, pit.ramp_len])






var _pit_hull: Vehicle = null
var _pit_seat_t: = -1.0
var _pit_log_t: = 0.0


func _pit_trace(delta: float) -> void :
	var v: = _pit_hull
	if v == null or not is_instance_valid(v) or _pit_watch == null\
	or not is_instance_valid(_pit_watch):
		return
	if _pit_from != null:
		_pit_swap_trace(v)
	if v.hull_down() and v.pit == _pit_watch:
		if _pit_seat_t < 0.0:
			_pit_seat_t = 0.0
			print("[pittest] seated: nose %.2f m off the front wall, yaw off the axis %.1f deg, %d men sent out of the hole; the net %.2f m over the deck, drawn in %.2f ms"
				%[_pit_watch.bay_len * 0.5 - (_pit_watch.to_pit(v.global_position).z
					+ Vehicle.HULL[v.kind].z * 0.5), 
					rad_to_deg(absf(v._bearing(_pit_watch.axis()))), _pit_watch.evicted, 
					_pit_watch.net_ridge(), float(_pit_watch.net_build_us) * 0.001])
		_pit_seat_t += delta
	_pit_log_t -= delta
	if _pit_log_t > 0.0:
		return
	_pit_log_t = 1.0
	var l: = _pit_watch.to_pit(v.global_position)
	print("[pittest] t=%.0f state=%s step=%s z=%.2f x=%.2f y=%.2f yaw=%.1f speed=%.2f pitch=%.1f deg heave=%.2f thumps=%d men=%d"
		%[_pit_t, Vehicle.PitState.keys()[v.pit_state], Vehicle.PitStep.keys()[v._pit_step], 
			l.z, l.x, v.global_position.y, rad_to_deg(v._bearing(_pit_watch.axis())), 
			v._speed, rad_to_deg(v._pose_x.x), v._pose_x.y, v.pit_thumps, 
			_pit_watch.men_in_hole()])

	if v.pit_state == Vehicle.PitState.ENTERING and v._pit_step >= Vehicle.PitStep.WAIT:
		var grown: = _pit_watch.carve.grow(0.3)
		var n: = 0
		for s in soldiers:
			if n >= 3 or not is_instance_valid(s) or s.dead or s.below or s.brain == null:
				continue
			if not grown.has_point(Vector2(s.global_position.x, s.global_position.z)):
				continue
			n += 1
			var sl: = _pit_watch.to_pit(s.global_position)
			print("[pittest]   in the hole: team %d %s at z=%.1f x=%.1f y=%.2f, order %s"
				%[s.team, SoldierBrain.State.keys()[s.brain.state], sl.z, sl.x, 
					s.global_position.y, "%.1f m off" % s.global_position.distance_to(s.brain.order_at)
						if s.brain.order_at != Vector3.INF else "none"])














func _crush_test() -> void :
	var hull: Vehicle = null
	for v: Vehicle in vehicles:
		if is_instance_valid(v) and not v.dead and v.team == 0\
		and v.kind == _crushtest_kind:
			hull = v
			break
	if hull == null or arena == null:
		push_warning("[crushtest] no hull on team 0")
		return
	var best: Dictionary = {}
	var best_d: = INF
	for b in arena.boxes:
		if b.dead or b.fixed or not b.get("dress", true):
			continue
		if _crushtest_house\
		and arena.building_at(b.center, BuildingGen.WALL_T) == null:
			continue
		if b.size.y < 1.0:
			continue
		var d: float = Vector2(b.center.x - hull.global_position.x, 
			b.center.z - hull.global_position.z).length()
		if d < best_d and d > 8.0:
			best_d = d
			best = b
	if best.is_empty():
		push_warning("[crushtest] nothing destructible near the hull")
		return
	var wall: Vector3 = best.center
	var through: = Vector3(wall.x - hull.global_position.x, 0.0, 
		wall.z - hull.global_position.z).normalized()
	_crush_hull = hull
	hull.order_to(Vector3(wall.x, 0.0, wall.z) + through * 14.0)
	print("[crushtest] %s at %.1f m from a %.1f x %.1f m %s, ordered through it"
		%[Vehicle.KIND_NAME[hull.kind], best_d, best.size.x, best.size.z, 
			"house wall" if _crushtest_house else "wall"])












func _brew_test() -> void :
	var hulls: Array[Vehicle] = []
	for v: Vehicle in vehicles:


		if is_instance_valid(v) and not v.dead and (v.is_tank() or v.is_ifv()):
			hulls.append(v)
	if hulls.is_empty():
		push_warning("[brewtest] no tank on the map")
		return
	if not _brewtest_all:
		hulls = [hulls[0]]
	_brew_hull = hulls[0]

	Vehicle.cook_always = true
	for v: Vehicle in hulls:


		v.take_blast(v.max_hp() * 4.0)
	print("[brewtest] %d tank(s) knocked out" % hulls.size())









func _ric_test() -> void :
	if _ric_hull == null or not is_instance_valid(_ric_hull) or _ric_hull.dead:
		_ric_hull = null
		for v: Vehicle in vehicles:

			if is_instance_valid(v) and not v.dead and v.is_tank():
				_ric_hull = v
				break
	if _ric_hull == null:
		push_warning("[rictest] no live tank on the map")
		return







	_ric_hull.hp = _ric_hull.max_hp()
	_ric_shots += 1
	if _ric_shots > RIC_LADDER:
		_ric_shots = 1
		_ric_hull.reset_plate()
	var nose: = - _ric_hull.global_transform.basis.z
	nose.y = 0.0
	if nose.length_squared() < 0.01:
		nose = Vector3.FORWARD
	nose = nose.normalized()



	var plate: Vector3 = _ric_hull.global_position\
	+ Vector3.UP * (Vehicle.HULL[_ric_hull.kind].y * 0.55)\
	+ nose * (Vehicle.HULL[_ric_hull.kind].z * 0.45)



	var from: = plate + nose * 26.0 + Vector3.UP * 0.6
	var dir: = (plate - from).normalized()


	var enemy: = 1 if _ric_hull.team == 0 else 0
	if _rictest_rpg:
		var rk: = Rocket.new()
		add_child(rk)
		rk.launch(self, null, enemy, from, dir, from.distance_to(plate))
	else:
		var sh: = Shell.new()
		add_child(sh)
		sh.launch(self, null, enemy, from, dir)
		shells_fired += 1
	gun_flash(from, dir, 2.4)
	print("[rictest] %s at %s glacis -- ric=%d/%d, plate has turned %d (%.0f%%)"
		%["rocket" if _rictest_rpg else "shell", 
			Vehicle.KIND_NAME[_ric_hull.kind], plate_deflects, plate_hits, 
			_ric_hull.deflections(), 
			_ric_hull.ricochet_chance(from) * 100.0])



func _pit_order_in() -> void :
	if command == null or _pit_watch == null or not is_instance_valid(_pit_watch):
		return
	for v: Vehicle in vehicles:
		if is_instance_valid(v) and not v.dead and v.team == 0\
		and v.kind in Vehicle.CRUSHERS:
			command.selected_vehicles = [v]
			command._order_vehicles_to(_pit_watch.bay_centre())
			_pit_hull = v
			print("[pittest] pit finished -- %s ordered in"
				%Vehicle.KIND_NAME[v.kind])
			return









func _pit_order_out() -> void :
	if _pit_watch == null or not is_instance_valid(_pit_watch):
		return
	var hull: Vehicle = _pit_watch.occupant
	if hull == null or not is_instance_valid(hull):
		push_warning("[pittest] nothing in the pit to order out")
		return
	var to: Vector3 = _pit_watch.bay_centre() - _pit_watch.axis() * 40.0
	hull.order_to(to)
	print("[pittest] ordered out to %v (the net drawn %d times, the last in %.2f ms on an idle frame)"
		%[to, _pit_watch.net_builds, float(_pit_watch.net_build_us) * 0.001])








func _pit_swap() -> void :
	var first: = _pit_watch
	if first == null or not is_instance_valid(first):
		return
	var hull: Vehicle = first.occupant
	if hull == null or not is_instance_valid(hull) or hull.dead or command == null:
		push_warning("[pittest] nothing in the pit to send into a second one")
		return
	var ax: = first.axis()
	var side: = Vector3( - ax.z, 0.0, ax.x)
	var second: TankPit = null
	for off in [16.0, -16.0, 22.0, -22.0, 28.0, -28.0]:
		for back in [0.0, -10.0, 10.0]:
			second = build_tank_pit(first.bay_centre() + side * off + ax * back, 
				first.team)
			if second != null:
				break
		if second != null:
			break
	if second == null:
		push_warning("[pittest] nowhere beside the pit would take a second one")
		return
	second.finish_now()
	_pit_from = first
	_pit_watch = second
	_pit_seat_t = -1.0

	_pit_swap_prev_y = hull.global_position.y
	_pit_swap_jump = 0.0
	_pit_swap_left = false
	command.selected_vehicles = [hull]
	command._order_vehicles_to(second.bay_centre())
	print("[pittest] swap: a second pit at %v, %.1f m off the first; the %s seated in the first ordered into it"
		%[second.bay_centre(), second.bay_centre().distance_to(first.bay_centre()), 
			Vehicle.KIND_NAME[hull.kind]])





func _pit_swap_trace(v: Vehicle) -> void :
	var y: = v.global_position.y
	if _pit_swap_prev_y != INF:
		_pit_swap_jump = maxf(_pit_swap_jump, absf(y - _pit_swap_prev_y))
	_pit_swap_prev_y = y
	if v.pit == _pit_from and v.pit_state == Vehicle.PitState.LEAVING:
		_pit_swap_left = true
	if not (v.hull_down() and v.pit == _pit_watch):
		return
	var first: = _pit_from
	_pit_from = null
	var flap_up: = is_instance_valid(first) and not first.net_shut
	var given: = is_instance_valid(first) and first.vacant()
	var good: = _pit_swap_left and _pit_swap_jump < 0.25 and flap_up and given
	print("[pittest] swap %s: backed out of the first pit by the drill %s, the biggest change of height in one frame %.3f m (a jump from the floor to the deck is %.2f), the first pit's rear flap %s and its claim %s; seated in the second"
		%["PASS" if good else "FAIL", "yes" if _pit_swap_left else "NO", 
			_pit_swap_jump, first.depth if is_instance_valid(first) else 0.0, 
			"up" if flap_up else "DOWN", "given back" if given else "STILL HELD"])






func _pit_drone() -> void :
	if _pit_watch == null or not is_instance_valid(_pit_watch):
		return
	var hull: Vehicle = _pit_watch.occupant
	if hull == null or not is_instance_valid(hull) or hull.dead:
		push_warning("[pittest] no hull in the pit for the drone")
		return
	var a: = _pit_watch.axis()
	var from: Vector3 = hull.global_position + a * 28.0\
	+ Vector3( - a.z, 0.0, a.x) * 6.0 + Vector3.UP * 14.0
	from.y = maxf(from.y, 12.0)
	var d: = FPVDrone.new()
	d.name = "PitDrone"
	add_child(d)
	d.launch(self, null, (hull.team + 1) % 2, from, hull.global_position, 
		FPVDrone.COMMIT * 2.0, hull)
	register_drone(d)
	var hp0: = hull.hp
	var pit: = _pit_watch
	d.finished.connect( func(x: FPVDrone) -> void :
		print("[pittest] drone at the seated %s: ended by %s, on the cloth at %v, net torn %s (tears %d), the hull lost %.1f of %.0f"
			%[Vehicle.KIND_NAME[hull.kind] if is_instance_valid(hull) else "?", 
				x.ended_by, pit.net_hit_point if is_instance_valid(pit) else Vector3.ZERO, 
				str(pit.net_torn) if is_instance_valid(pit) else "-", 
				pit.net_tears if is_instance_valid(pit) else 0, 
				hp0 - (hull.hp if is_instance_valid(hull) else 0.0), hp0]))
	print("[pittest] drone launched at the seated %s from %v" % [Vehicle.KIND_NAME[hull.kind], from])












func _clip_scan() -> void :
	if arena == null:
		return
	var r: = 0.3
	for s in soldiers:
		if s == null or not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		for b in arena.boxes:
			if b.get("dead", false) or not b.get("walk", true):
				continue
			var sz: Vector3 = b["size"]
			if sz.y < 1.0:
				continue
			var c: Vector3 = b["center"]
			if p.y < c.y - 0.4 or p.y > c.y + sz.y:
				continue
			if absf(p.x - c.x) > sz.x * 0.5 - r or absf(p.z - c.z) > sz.z * 0.5 - r:
				continue
			var key: = "%d:%d" % [s.get_instance_id(), int(b["id"])]
			if _clip_seen.has(key):
				break
			_clip_seen[key] = true
			var st: = "?"
			var ord: = "-"
			if s.brain != null and is_instance_valid(s.brain):
				st = SoldierBrain.State.keys()[s.brain.state]
				if s.brain.has_order():
					ord = "order"
				if s.brain.holds_a_house():
					ord = "garrison"
			print("[clip] team %d %s in box %d (%.1f x %.1f x %.1f) at %.1f,%.1f"
				%[s.team, st, int(b["id"]), sz.x, sz.y, sz.z, p.x, p.z]
				+ "  %s dragged=%s carried=%s"
				%[ord, s.being_dragged, s.get("carried") != null])
			break



func _wall_cam() -> void :
	if _wall_target == null or _wall_target.fallen:
		if arena == null:
			return
		for b in arena.buildings:
			if not b.fallen:
				_wall_target = b
				break
		if _wall_target == null:
			return
	look_at_ground(_wall_target.centre)





















func _strike_test() -> void :





	if _strike_face == Vector3.INF:
		if arena == null:
			return
		var best: = -1.0
		for b in arena.boxes:
			if b.get("dead", false) or not b.get("dress", true):
				continue
			var sz: Vector3 = b["size"]
			if sz.y < 1.9 or sz.x < 1.6:
				continue
			var c: Vector3 = b["center"]
			var score: float = sz.y * 3.0 - c.length() * 0.05
			if score > best:
				best = score
				_strike_face = Vector3(c.x, sz.y * 0.55, c.z + sz.z * 0.5)
		if _strike_face == Vector3.INF:
			push_warning("[striketest] no wall on the map tall enough to shoot at")
			_striketest = -1.0
			return
		print("[striketest] %.0f rounds/s into the wall at %.1f, %.1f"
			%[_striketest, _strike_face.x, _strike_face.z])
	var face: = _strike_face
	var cls: = SoldierClass.make(SoldierClass.Kind.RIFLEMAN)
	for k in 2:
		var at: = face + Vector3(randf_range(-0.8, 0.8), 
			randf_range(-0.45, 0.55), 0.0)







		var a: = randf_range(0.15, 1.28)
		var swing: = randf() * TAU
		var out: = (Vector3.BACK * cos(a)
			+ Vector3.RIGHT * (sin(a) * cos(swing))
			+ Vector3.UP * (sin(a) * sin(swing) * 0.55)).normalized()
		var from: = at + out * randf_range(7.0, 13.0)
		if from.y < 0.5:
			from.y = 0.5



		on_vehicle_shot(1, cls, from, at, null, Vector3.BACK, true, true)
	look_at_ground(Vector3(face.x, 0.0, face.z + 1.5))














func _wall_point() -> Vector3:
	if _wall_target == null:
		return _cam_pivot.position
	var w: Rect2 = _wall_target.wings[_wall_i % _wall_target.wings.size()]\
	if not _wall_target.wings.is_empty() else _wall_target.rect
	var t: = fmod(float(_wall_i) * 0.37, 1.0) * 0.7 + 0.15
	var p: = Vector2.ZERO
	var out: = Vector2.ZERO
	match _wall_i % 4:
		0:
			p = Vector2(w.position.x + w.size.x * t, w.position.y)
			out = Vector2(0, -1)
		1:
			p = Vector2(w.position.x + w.size.x, w.position.y + w.size.y * t)
			out = Vector2(1, 0)
		2:
			p = Vector2(w.position.x + w.size.x * t, w.position.y + w.size.y)
			out = Vector2(0, 1)
		_:
			p = Vector2(w.position.x, w.position.y + w.size.y * t)
			out = Vector2(-1, 0)
	_wall_i += 1
	p += out * 0.5
	return Vector3(p.x, 1.5, p.y)



















func _roof_break(delta: float) -> void :
	_roofbreak_t -= delta
	if _roofbreak_t > 0.0:
		return
	_roofbreak_t = _roofbreak
	var at: = _roof_break_point()
	if at == Vector3.INF:
		return
	on_explosion(at, 0, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)


func _roof_break_point() -> Vector3:
	if _wall_target == null or _wall_target.fallen:
		return Vector3.INF
	var w: Rect2 = _wall_target.wings[0] if not _wall_target.wings.is_empty()\
	else _wall_target.rect
	var long_x: bool = w.size.x >= w.size.y
	var span: float = w.size.x if long_x else w.size.y


	var t: = fmod(float(_wall_i) * 0.31, 1.0) * 0.24 + 0.03
	var along: float = (w.position.x if long_x else w.position.y) + span * t
	var lo: float = w.position.y if long_x else w.position.x
	var hi: float = w.end.y if long_x else w.end.x


	var across: float = (lo - 0.5) if (_wall_i % 2) == 0 else (hi + 0.5)
	_wall_i += 1
	return Vector3(along, 1.5, across) if long_x else Vector3(across, 1.5, along)















func _collapse_test(delta: float) -> void :
	if arena == null or arena.frames.is_empty():
		return
	if _collapse_target != null:
		var fr: BuildingFrame = _collapse_target




		if fr.state == BuildingFrame.State.FAILING:
			return
		_collapse_target = null
		_collapse_t = _collapsetest
	_collapse_t -= delta
	if _collapse_t > 0.0:
		return

	var best: = -1
	var best_area: = -1.0
	for i in arena.frames.size():
		if arena.frames[i] == null\
		or arena.frames[i].state != BuildingFrame.State.SOUND:
			continue
		var a: float = arena.buildings[i].rect.get_area()
		if a > best_area:
			best_area = a
			best = i
	if best < 0:
		_collapsetest = -1.0
		return

	var b = arena.buildings[best]
	var i2: = 0
	for s in soldiers:
		if s.dead or s.team != 0 or i2 >= 4:
			continue
		s.global_position = b.centre + Vector3(
			float(i2 % 2) * 1.8 - 0.9, 0.2, float(i2 / 2) * 1.8 - 0.9)
		i2 += 1
	look_at_ground(b.centre)
	arena.frames[best].condemn()
	_condemn_building(best)
	_collapse_target = arena.frames[best]
	print("[collapsetest] building %d, %d wings, %d men inside"
		%[best, arena.frames[best].wings.size(), i2])


func _apply_camera() -> void :
	_apply_turn()

	_cam_arm.rotation_degrees = Vector3( - cam_pitch, 0, 0)

	var fill_tall: = ScreenFill.tall(get_viewport())
	camera.size = _cam_zoom * fill_tall
	_fill_cam = fill_tall != 1.0


	if arena != null and arena.runs != null:
		arena.runs.set_view_span(_cam_zoom)


	if arena != null and arena.village != null:
		arena.village.set_view_span(_cam_zoom)

	if arena != null and arena.craters != null:
		arena.craters.set_view_span(_cam_zoom)

	if not Outpost.live.is_empty():
		Outpost.set_view_span(_cam_zoom)


	var dist: = _cam_dist()
	camera.position = Vector3(0, 0, dist)





	camera.far = dist + _ground_reach() * _pitch_c + 80.0






















	camera.near = maxf(0.05, dist - _ground_reach() * _pitch_c - NEAR_KEEP - _sky_keep)




	if _sun != null:
		_sun.directional_shadow_max_distance = _shadow_distance()




		_apply_sun_bias()



	if film != null:
		film.set_zoom(_cam_zoom)


	if bokeh != null:
		bokeh.set_zoom(_cam_zoom)
	if wind != null:
		wind.set_zoom(_cam_zoom)


	if arena != null and arena.grass_blades != null:
		arena.grass_blades.set_zoom(_cam_zoom)
	if meadow != null:
		meadow.set_zoom(_cam_zoom)




func _apply_turn() -> void :
	var yaw: = _turn.yaw_for(_cam_yaw)
	_cam_pivot.rotation_degrees = Vector3(0, yaw, 0)


	var turn: = deg_to_rad(yaw - 45.0)
	RenderingServer.global_shader_parameter_set(&"canopy_turn", turn)
	TerrainProps.cam_turn = turn
	_slide_canopy(turn)









func _slide_canopy(turn: float) -> void :
	if _turn.live and not _slide_on:
		_slide_on = true
		_slide_at = Vector2(_cam_pivot.position.x, - _cam_pivot.position.z)
		_slide_base = _canopy_slide + _canopy_turned(turn, _slide_at)
	if not _slide_on:
		return

	_canopy_slide = _slide_base - _canopy_turned(turn, _slide_at)
	RenderingServer.global_shader_parameter_set(&"canopy_slide", _canopy_slide)
	if not _turn.live:
		_slide_on = false



static func _canopy_turned(turn: float, p: Vector2) -> Vector2:
	var c: = cos(turn)
	var s: = sin(turn)
	return Vector2(c * p.x + s * p.y, - s * p.x + c * p.y)





func _tick_turn(delta: float) -> void :
	if _cam_pivot == null:
		return
	_turn.step(delta)
	_apply_turn()
	if turn_blur == null:
		return
	var rate: = _turn.rate if _turn.live and not _close_view() else 0.0
	var centre: = Vector2(0.5, 0.5)
	if rate != 0.0:


		var vs: = get_viewport().get_visible_rect().size
		if vs.x > 0.0 and vs.y > 0.0:
			centre = camera.unproject_position(_cam_pivot.global_position) / vs
	turn_blur.set_turn(rate, centre, cam_pitch)

















static var far_plants: = TerrainProps.far_level
static var far_shadow: = not UserArgs.args.has("--nofarshadow")

static var far_force: = UserArgs.args.has("--farforce")

var _band_plants: = false
var _band_belt: = false
var _band_stones: = false
var _band_shadow: = false
var _far_plants_on: = false
var _far_shadow_on: = false

var _band_near: = false





func _tick_far_view() -> void :


	DEAD_DRESS.view(self)
	var z: = 0.0 if _close_view() else _cam_zoom
	if far_force:
		z = INF
	if z > Quality.FAR_PLANTS_ON:
		_band_plants = true
	elif z < Quality.FAR_PLANTS_OFF:
		_band_plants = false
	if z > Quality.FAR_SHADOW_ON:
		_band_shadow = true
	elif z < Quality.FAR_SHADOW_OFF:
		_band_shadow = false
	_far_plants_on = _band_plants and far_plants

	var zn: = 0.0 if _close_view() else _cam_zoom
	if zn < Quality.NEAR_TREES_IN:
		_band_near = true
	elif zn > Quality.NEAR_TREES_OUT:
		_band_near = false


	if arena != null and arena.growth != null:
		arena.growth.set_far(_far_plants_on)
		if Autumn.on:
			arena.growth.set_foot_shadows( not _band_shadow)
		arena.growth.set_near(_band_near)

		arena.growth.felled_light.set_far(_band_shadow)


	if z > WaterNet.BELT_FAR_ON:
		_band_belt = true
	elif z < WaterNet.BELT_FAR_OFF:
		_band_belt = false
	if arena != null and arena.water != null:
		arena.water.set_far(_band_belt)

		arena.water.set_far_plants(_far_plants_on)

		if z > WaterNet.STONES_FAR_ON:
			_band_stones = true
		elif z < WaterNet.STONES_FAR_OFF:
			_band_stones = false
		arena.water.set_far_stones(_band_stones and far_plants)
	var sh: = _band_shadow and far_shadow
	if sh != _far_shadow_on:
		_far_shadow_on = sh
		_apply_far_shadow()

	if arena != null and arena.village != null and arena.village.walls != null:
		arena.village.walls.view(z)


	if arena != null:
		VillageHouseKit.view(arena, z)


	Quality.HULL_FAR.view(self, z)

	if arena != null and arena.skin != null:
		arena.skin.set_far_stones(_band_shadow)





func _close_view() -> bool:
	if camera == null or not camera.current:
		return true
	return FpvPilot.current != null


















func _apply_far_shadow() -> void :
	if quality == null:
		return
	quality.far_atlas = _far_shadow_on
	var share: = quality.far_share() and _sun != null and _sun.shadow_enabled
	if share and _sun_shares.is_empty():
		for k in 3:
			var d: = DirectionalLight3D.new()
			d.name = "SunShare%d" % k
			d.shadow_enabled = true
			d.shadow_caster_mask = 0
			d.light_cull_mask = 0
			d.light_energy = 0.0
			d.light_specular = 0.0
			d.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
			d.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			d.visible = false
			add_child(d)
			_sun_shares.append(d)
	for d in _sun_shares:
		if is_instance_valid(d):
			d.visible = share
	_apply_sun_blur()
	_apply_sun_bias()



var _sun_shares: Array[DirectionalLight3D] = []




var _sun_blur_base: = SHADOW_BLUR


func _apply_sun_blur() -> void :
	if _sun == null or quality == null:
		return
	_sun.shadow_blur = _sun_blur_base * float(quality.sun_atlas())\
	/ maxf(float(quality.shadow_size()), 1.0)









func _ground_reach() -> float:

	return (_cam_zoom * ScreenFill.tall(get_viewport()) * 0.5) / _pitch_s


















func _cam_dist(sky: = -1.0) -> float:







	return maxf(CAM_DIST, _ground_reach() * _pitch_c + NEAR_SLACK
		+ (_sky_keep if sky < 0.0 else sky))






















func _shadow_distance(sky: = -1.0) -> float:
	if _sun_dist_set:
		return _sun_dist
	var reach: = _cam_zoom * SHADOW_SLACK * quality.shadow_reach()


	if arena != null:
		reach = minf(reach, arena.half * 2.4)













	var d: = _cam_dist(sky) + _ground_reach() * _pitch_c\
	+ clampf(reach * 0.34, 12.0, 60.0)



	if cfg.style == MatchConfig.Style.SNOW:
		d *= SNOW_SHADOW_REACH

	if FpvPilot.shadow_cap and FpvPilot.drawing():
		d = minf(d, FpvPilot.SHADOW_FAR)
	return d



























func _apply_sun_bias() -> void :
	if _sun == null:
		return









	var texel: = (_shadow_distance(0.0) / maxf(float(quality.sun_atlas()), 1.0))\
	/ (196.0 / 8192.0)




	var k: = _compat_bias if Quality.is_compat() else 1.0









	var t: = maxf(texel, 1.0)
	var td: = t if _old_sun_bias else minf(t, SUN_DEPTH_TEXELS)
	_sun.shadow_bias = _sun_bias * td * k
	_sun.shadow_normal_bias = (_sun_nbias * t + _sun_bias * (t - td)) * k


func _setup_fx() -> void :
	_fx = Node3D.new()
	_fx.name = "FX"
	add_child(_fx)










	_build_tracers()

	var sm: = SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.24
	sm.radial_segments = 6
	sm.rings = 3
	for i in 24:
		var mi: = MeshInstance3D.new()
		mi.mesh = sm
		var m: = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.8, 0.4, 0.0)
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false

		FxPin.pin(mi)
		_fx.add_child(mi)
		_sparks.append(mi)
		_spark_active.append(0)



	_boot_mark("fx_pools")
	var puff_tex: = _radial_texture()





























	_puffs = PuffBatch.new()
	_fx.add_child(_puffs)
	_puffs.setup(puff_tex)



	_puffs_below = PuffBatch.new()
	_puffs_below.name = "PuffsBelow"
	_fx.add_child(_puffs_below)
	_puffs_below.setup(puff_tex)
	_puffs_below.layers = TunnelNet.LAYER
	_puffs_below.dim = BELOW_PUFF_DIM
	_boot_mark("fx_puffs")

	_debug_mesh = MeshInstance3D.new()
	_debug_mesh.mesh = ImmediateMesh.new()
	var dm: = StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.vertex_color_use_as_albedo = true
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.no_depth_test = true
	_debug_mesh.material_override = dm
	_debug_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_debug_mesh.visible = false
	add_child(_debug_mesh)




	_explosion_preset = ExplosionPreset.load_or_default(EXPLOSION_PRESET)

	if _no_blast_smoke:
		_explosion_preset.blast_smoke_enabled = false
	_explosions = ExplosionFX.new()
	_explosions.name = "Explosions"
	_fx.add_child(_explosions)
	_explosions.setup(_explosion_preset)
	_boot_mark("fx_explosions")




	_explosions.sun_dir = Basis.from_euler(
		Vector3(deg_to_rad(_sun_elev), deg_to_rad(_sun_azim), 0.0)) * Vector3.FORWARD



	_impacts = StrikeMarks.make()
	_impacts.name = "Impacts"
	_fx.add_child(_impacts)
	_impacts.setup()




	if not _no_xg_strikes:

		_strikes = StrikeMix.make()
		_strikes.name = "Strikes"
		_fx.add_child(_strikes)
		_strikes.setup()
	_boot_mark("fx_impacts")

	_muzzles = MuzzleFX.new()
	_muzzles.name = "Muzzles"
	_fx.add_child(_muzzles)
	_muzzles.setup()
	_boot_mark("fx_muzzles")


	if not _no_turret_plume:
		_plumes = TurretPlumeFX.new()
		_plumes.name = "TurretPlumes"
		_fx.add_child(_plumes)
		_plumes.setup()


	if muzzle_blast_on:
		_muzzle_blasts = MuzzleBlastFX.new()
		_muzzle_blasts.name = "MuzzleBlasts"


		_muzzle_blasts.lanes = 4
		for a: String in UserArgs.args:
			if a.begins_with("--muzzleatlas="):
				_muzzle_blasts.atlas_override = a.substr(14)
		_fx.add_child(_muzzle_blasts)
		_muzzle_blasts.setup()
		for spec: Array in [[&"cannon", 96, 0.3], [&"hmg", 128, 0.18]]:
			var fx: = MuzzleBlastFX.new()
			fx.name = "MuzzleBlasts_%s" % spec[0]
			fx.kind = spec[0]
			fx.pool = spec[1]
			fx.shadow_opacity = spec[2]
			fx.drifts = true


			fx.sort_at_latest = spec[0] == &"cannon"
			fx.lanes = 4 if spec[0] == &"cannon" else 1
			_fx.add_child(fx)
			fx.setup()
			if spec[0] == &"cannon":
				_cannon_blasts = fx
			else:
				_hmg_blasts = fx






	if muzzle_blast_on and not UserArgs.args.has("--norifleblast"):
		if RifleBlastFX.old:
			_rifle_blasts = MuzzleBlastFX.new()
			_rifle_blasts.kind = &"rifle"
			_rifle_blasts.atlas_kind = &"hmg"
			_rifle_blasts.pool = 128
			_rifle_blasts.drifts = true
			_rifle_blasts.shadows = false
			_rifle_blasts.end_from = 0.14
			_rifle_blasts.end_to = 0.32
			_rifle_blasts.opacity = 0.6

			_rifle_blasts.sort_at_latest = false
		else:
			_rifle_blasts = RifleBlastFX.new()
		_rifle_blasts.name = "MuzzleBlasts_rifle"
		_fx.add_child(_rifle_blasts)
		_rifle_blasts.setup()
	if muzzle_blast_on and not UserArgs.args.has("--nomortarblast"):
		_mortar_blasts = MuzzleBlastFX.new()
		_mortar_blasts.name = "MuzzleBlasts_mortar"
		_mortar_blasts.kind = &"mortar"
		_mortar_blasts.pool = 48
		_mortar_blasts.drifts = true
		_mortar_blasts.by_bearing = true
		_mortar_blasts.borrow_family = &"smoke"
		_mortar_blasts.shadow_opacity = 0.55
		_mortar_blasts.lanes = 4
		_fx.add_child(_mortar_blasts)
		_mortar_blasts.setup()

	if ReactiveArmour.on:
		era_fx = EraFX.new()
		era_fx.name = "ReactiveArmour"
		_fx.add_child(era_fx)
		era_fx.setup(self)


	if CollapseDustFX.on:
		_collapse_dust_fx = CollapseDustFX.new()
		_fx.add_child(_collapse_dust_fx)

	if BUILDING_FIRE_FX.on:
		_building_fire = BUILDING_FIRE_FX.new()
		_fx.add_child(_building_fire)


	_barrel_smoke = BarrelSmoke.new()
	_fx.add_child(_barrel_smoke)
	if not _barrel_smoke.setup():
		_barrel_smoke.queue_free()
		_barrel_smoke = null
	else:
		_barrel_smoke_below = BarrelSmoke.new()
		_barrel_smoke_below.name = "BarrelSmokeBelow"
		_fx.add_child(_barrel_smoke_below)
		if _barrel_smoke_below.setup():
			_barrel_smoke_below.layers = TunnelNet.LAYER
		else:
			_barrel_smoke_below.queue_free()
			_barrel_smoke_below = null


	if CookoffFX.ENABLED and not _no_cookoff_jet:
		_cookoffs = CookoffFX.new()
		_cookoffs.name = "CookoffJets"
		_fx.add_child(_cookoffs)
		_cookoffs.setup()


	if RicochetFX.ENABLED and not _no_ricochet:
		_ricochets = RicochetFX.new()
		_ricochets.name = "Ricochets"
		_fx.add_child(_ricochets)
		_ricochets.setup()
		_ricochets.strikes_on = not _no_impact_fx



	if CANNON_HIT_FX.on:
		CANNON_HIT_FX.of(self)
	_boot_mark("fx_plume_cook_ric")




	if not _no_shrapnel:
		shrapnel = Shrapnel.new()
		shrapnel.name = "Shrapnel"
		_fx.add_child(shrapnel)
		shrapnel.setup(_strikes, _impacts)
		shrapnel.log_bursts = _frag_bursts or _plates_log()

	_lights = LightPool.new()
	_lights.name = "MuzzleLights"
	_fx.add_child(_lights)
	_lights.setup()
	_boot_mark("fx_lights")


	room_lights = ROOM_LIGHTS.new()
	room_lights.name = "RoomLights"
	_fx.add_child(room_lights)
	room_lights.setup(self)
	audio = Audio.new()
	add_child(audio)
	audio.game = self
	audio.zoom_audio = zoom_audio
	audio.delay_scale = 1.0 if sound_delay else 0.0
	audio.far_delay = far_delay
	if audio.gunfire != null:
		audio.gunfire.land_cracks = far_crack
		audio.gunfire.far_shots = far_shots
		audio.gunfire.far_delay = far_delay
		audio.gunfire.far_db = far_db
		audio.gunfire.land_even = land_even
		audio.gunfire.enabled = audio.gunfire.enabled and not old_gun_sounds
		audio.gunfire.cracks = gun_cracks
		audio.gunfire.delay_scale = 1.0 if sound_delay else 0.0
		audio.gunfire.log_stats = gunfire_log
		audio.gunfire.crack_test = crack_test
		audio.gunfire.pitch_spread = gun_pitch
		audio.gunfire.booms = audio.gunfire.booms and not old_booms
		audio.gunfire.boom_test = boom_test
		audio.gunfire.boom_test_drone = boom_test_drone
		audio.gunfire.drone_set = not old_drone_sound
	audio.master_limit(master_limiter)
	_boot_mark("fx_audio")

	radio = RadioChatter.new(self)
	add_child(radio)

	shouts = BATTLE_SHOUTS.new(self)
	add_child(shouts)
	_boot_mark("fx_voice")

	wind = WindAmbience.new()
	wind.name = "WindAmbience"
	wind.full_zoom = ZOOM_MAX
	add_child(wind)
	meadow = MeadowAmbience.new()
	meadow.name = "MeadowAmbience"
	meadow.close_zoom = ZOOM_MIN
	meadow.full_zoom = ZOOM_MAX
	add_child(meadow)
	tunnel_sound = TunnelSound.new()
	add_child(tunnel_sound)



func _radial_texture() -> ImageTexture:
	var n: = 64
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c: = (n - 1) * 0.5
	for y in n:
		for x in n:
			var d: = Vector2(x - c, y - c).length() / c
			var a: = clampf(1.0 - d, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)










































func _puff_batch(at: Vector3) -> PuffBatch:
	if _puffs_below != null and TunnelNet.fx_layer(at) == TunnelNet.LAYER:
		return _puffs_below
	return _puffs


func spawn_trail_puff(at: Vector3, girth: = 1.0, 
		tint: = Color(0.6, 0.59, 0.58, 0.0), linger: = 1.0) -> void :

	if not BlackFog.fx_ok(at):
		return
	var i: = _puff_batch(at).claim(_puff_cap)
	var jitter: float = 0.1 * girth
	var pos: = at + Vector3(
		randf_range( - jitter, jitter), randf_range( - jitter * 0.6, jitter), 
		randf_range( - jitter, jitter))
	var size: = randf_range(1.5, 2.1) * girth
	var span: = randf_range(3.4, 5.0) * maxf(1.0, sqrt(girth)) * maxf(linger, 0.05)










	var peak: = 0.86 / sqrt(maxf(girth, 1.0))
	var vel: = Vector3(randf_range(-0.12, 0.12), randf_range(0.1, 0.3), 
		randf_range(-0.12, 0.12))




	_puff_batch(at).configure(i, pos, size, span, peak, 0.03, vel, tint, size * 0.35)















func spawn_dust(at: Vector3, dir: Vector3, count: = 4, strength: = 1.0, 
		linger: = 1.0, tint: = Color(0.66, 0.58, 0.46, 0.0)) -> void :

	if TickCrew.phase:
		TickCrew.note(spawn_dust.bind(at, dir, count, strength, linger, tint))
		return

	if not BlackFog.fx_ok(at):
		return
	var along: = dir
	along.y = 0.0
	if along.length_squared() > 0.001:
		along = along.normalized()
	for k in count:
		var i: = _puff_batch(at).claim(_puff_cap)
		var pos: = at + Vector3(
			randf_range(-0.35, 0.35), randf_range(0.05, 0.3), randf_range(-0.35, 0.35))
		var size: = randf_range(0.9, 1.5) * strength
		var span: = randf_range(0.7, 1.15) * maxf(linger, 0.1)



		var vel: = along * randf_range(0.8, 2.4) * strength\
		+ Vector3(randf_range(-0.5, 0.5), randf_range(0.5, 1.4), randf_range(-0.5, 0.5))



		_puff_batch(at).configure(i, pos, size, span, 0.44 * clampf(strength, 0.4, 1.4), 
			0.05, vel, tint, size * 0.3)






func ground_dust_tint() -> Color:
	var style: int = cfg.style if cfg != null else -1
	if style == MatchConfig.Style.SNOW:
		return Color(0.84, 0.88, 0.95, 0.0)
	if style == MatchConfig.Style.DESERT:
		return Color(0.86, 0.78, 0.62, 0.0)
	return Color(0.62, 0.57, 0.46, 0.0)
























func spawn_shake_off(v: Vehicle, amount: float, had: float, at: = Vector3.INF, 
		gun: = false, blast: = Vector3.INF) -> void :
	if v == null or cfg == null or amount <= 0.0:
		return
	if blast == Vector3.INF:
		blast = at
	var left: = clampf(1.0 - had, 0.0, 1.0)




	var moved: = clampf(amount * left / VehicleSkin.SHAKE_FIRE, 0.0, 1.3)
	var style: int = cfg.style
	var snow: = style == MatchConfig.Style.SNOW
	var box: Vector3 = Vehicle.HULL[v.kind]
	var xf: = v.global_transform
	if at == Vector3.INF:
		at = xf * Vector3(0.0, 1.0, - box.z * 0.6)
	var lp: Vector3 = xf.affine_inverse() * at

	var reach: = 0.0
	for sx in [-0.5, 0.5]:
		for sz in [-0.5, 0.5]:
			reach = maxf(reach, Vector2(sx * box.x - lp.x, sz * box.z - lp.z).length())


	var coat: float = VehicleSkin.STYLE_AMOUNT[style] * VehicleSkin.COAT_AMOUNT[v.kind]\
	if style < VehicleSkin.STYLE_AMOUNT.size() else 0.0
	var base: = 44.0 if snow else 26.0
	v._shake_t = 0.0
	v._shake_at = at
	v._shake_reach = reach
	v._shake_n = round(base * moved * (0.5 + 0.5 * moved) * clampf(coat / 0.66, 0.3, 1.3))



	var burst: = int(round(v._shake_n * VehicleSkin.SHAKE_JOLT))
	v._shake_n -= float(burst)
	for k in burst:
		_shake_puff(v, randf_range(-0.5, 0.5) * box.x, randf_range(-0.5, 0.5) * box.z)
	if gun and blast != Vector3.INF and blast.y - v.global_position.y < 2.8:
		_shake_ground_kick(v, blast, snow, coat)







func tick_shake_off(v: Vehicle, delta: float) -> void :
	var t0: float = v._shake_t
	v._shake_t += delta
	var end: float = v._shake_reach / VehicleSkin.SHAKE_V + 0.05
	if t0 >= end or v._shake_n <= 0.0 or cfg == null:
		v._shake_t = -1.0
		v._shake_n = 0.0
		return
	var share: float = v._shake_n * clampf(delta / maxf(end - t0, delta), 0.0, 1.0)
	var n: = int(floor(share))
	if randf() < share - float(n):
		n += 1
	if n <= 0:
		return
	v._shake_n -= float(n)
	var box: Vector3 = Vehicle.HULL[v.kind]
	var lp: Vector3 = v.global_transform.affine_inverse() * v._shake_at
	var d0: float = t0 * VehicleSkin.SHAKE_V
	var d1: float = v._shake_t * VehicleSkin.SHAKE_V
	for k in n:


		var x: float = randf_range(-0.5, 0.5) * box.x
		var d: float = randf_range(d0, d1)
		var dx: float = x - lp.x
		if absf(dx) > d:
			continue
		var dz: float = sqrt(d * d - dx * dx)
		var za: float = lp.z + dz
		var zb: float = lp.z - dz
		var ina: bool = absf(za) <= 0.5 * box.z
		var inb: bool = absf(zb) <= 0.5 * box.z
		if not ina and not inb:
			continue
		_shake_puff(v, x, za if (ina and ( not inb or randf() < 0.5)) else zb)







func _shake_puff(v: Vehicle, x: float, z: float) -> void :
	var style: int = cfg.style
	var snow: = style == MatchConfig.Style.SNOW


	var tint: = Color(0.8, 0.72, 0.56, 0.0)
	var peak: = 0.42
	if snow:
		tint = Color(0.88, 0.91, 0.97, 0.0)
		peak = 0.62
	elif style == MatchConfig.Style.GRASS or style == MatchConfig.Style.PROTOTYPE:
		tint = Color(0.62, 0.57, 0.46, 0.0)
		peak = 0.34
	var box: Vector3 = Vehicle.HULL[v.kind]
	var xf: = v.global_transform


	var edge: bool = randf() < 0.3
	var side: float = 1.0 if randf() < 0.5 else -1.0
	if edge:
		x = side * box.x * randf_range(0.47, 0.53)
	var roof: bool = absf(x) < 0.28 * box.x and absf(z) < 0.28 * box.z
	var y: float = box.y * (0.98 if roof else 0.62) + randf_range(0.0, 0.2)
	var pos: Vector3 = xf * Vector3(x, y, z)
	var away: Vector3 = pos - v._shake_at
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.01 else - xf.basis.z
	var out: Vector3 = (xf.basis * Vector3(side, 0.0, 0.0)).normalized()
	var i: = _puff_batch(pos).claim(_puff_cap)
	if snow:
		if edge:


			var vel: = out * randf_range(0.3, 0.8) + away * randf_range(0.4, 1.2)\
			+ Vector3(0.0, randf_range(-1.7, -0.9), 0.0)
			var size: = randf_range(0.3, 0.55)
			_puff_batch(pos).configure(i, pos, size, randf_range(0.9, 1.3), peak, 0.05, vel, 
				tint, size * 0.5)
		else:


			var vel: = away * randf_range(1.0, 2.4) + out * randf_range(-0.35, 0.35)\
			+ Vector3(0.0, randf_range(0.5, 1.1), 0.0)
			var size: = randf_range(0.55, 1.05)
			_puff_batch(pos).configure(i, pos, size, randf_range(1.3, 2.0), peak, 0.05, vel, 
				tint, size * 0.4)
	else:


		var vel: = away * randf_range(0.8, 1.8) + out * randf_range(-0.4, 0.4)\
		+ Vector3(0.0, randf_range(0.7, 1.6), 0.0)
		var size: = randf_range(0.5, 1.0)
		_puff_batch(pos).configure(i, pos, size, randf_range(1.2, 1.9), peak, 0.05, vel, 
			tint, size * 0.4)






func _shake_ground_kick(v: Vehicle, at: Vector3, snow: bool, coat: float) -> void :
	if coat <= 0.05:
		return
	var dir: Vector3
	if v._turret != null and is_instance_valid(v._turret):
		dir = - v._turret.global_transform.basis.z
	else:
		dir = at - v.global_position
	dir.y = 0.0
	dir = dir.normalized() if dir.length_squared() > 0.01 else - v.global_transform.basis.z
	var side: = dir.cross(Vector3.UP).normalized()
	var ground: = v.global_position.y
	var count: = int(round((12.0 if snow else 9.0) * clampf(coat / 0.66, 0.4, 1.2)))
	var tint: = Color(0.84, 0.88, 0.95, 0.0) if snow else Color(0.86, 0.78, 0.62, 0.0)
	if not snow and coat < 0.5:
		tint = Color(0.62, 0.57, 0.46, 0.0)
	var foot: = Vector3(at.x, ground, at.z)
	for k in count:
		var t: = float(k) / maxf(float(count - 1), 1.0)
		var pos: = foot + dir * randf_range(0.4, 3.6) * (0.5 + t)\
		+ side * randf_range(-1.3, 1.3) + Vector3(0.0, randf_range(0.05, 0.35), 0.0)
		var vel: = dir * randf_range(2.0, 4.6) + side * randf_range(-0.7, 0.7)\
		+ Vector3(0.0, randf_range(0.9, 2.2), 0.0)
		var size: = randf_range(1.2, 2.1) * (0.7 + 0.5 * t)
		var i: = _puff_batch(pos).claim(_puff_cap)
		_puff_batch(pos).configure(i, pos, size, randf_range(1.5, 2.3), 0.45, 
			0.06, vel, tint, size * 0.35)









func spawn_hull_parts(v: Vehicle, at: Vector3, out: Vector3, through: float, 
		zone: int) -> void :
	if collapse_fx == null or v == null or not hull_parts_on:
		return
	var rng: = RandomNumberGenerator.new()
	rng.randomize()
	var k: = clampf(through / 150.0, 0.35, 1.6)



	var grit: = HullDamageFX.enabled
	var lumps: = int(round(lerpf(2.0, 5.0, k))) * (2 if grit else 1)
	var plates: = int(round(lerpf(2.0, 4.0, k))) + (1 if grit else 0)
	var lump_m: = 0.15 if grit else 0.26
	var plate_m: = 0.24 if grit else 0.4
	var area: = Rect2(at.x - 0.35, at.z - 0.35, 0.7, 0.7)
	var o: = out
	o.y = 0.0
	o = o.normalized() if o.length_squared() > 0.01 else Vector3.RIGHT
	var bias: = o * 4.2 * k + Vector3.UP * 1.2
	collapse_fx.burst(area, at.y, lumps, lump_m * lerpf(0.8, 1.2, k), _part_steel(), rng, 
		5.5 * k, 1.5, 0.0, Vector3.INF, 1.0, 0.0, false, bias)
	collapse_fx.burst(area, at.y, plates, plate_m * lerpf(0.8, 1.15, k), 
		_part_paint(v.team, grit), rng, 4.8 * k, 1.3, 0.0, Vector3.INF, 1.0, 0.0, true, bias)
	if zone == Vehicle.Zone.GEAR_L or zone == Vehicle.Zone.GEAR_R:

		collapse_fx.burst(Rect2(at.x - 0.2, at.z - 0.2, 0.4, 0.4), maxf(at.y, 0.5), 1, 0.62, 
			_part_steel(), rng, 3.6, 1.0, 0.0, Vector3.INF, 1.0, 0.0, false, 
			o * 3.0 + Vector3.UP * 0.6, _wheel_mesh())
	hull_parts += 1


static var hull_parts_on: = not UserArgs.args.has("--nohullparts")
var hull_parts: = 0
static var _part_steel_mat: StandardMaterial3D = null
static var _part_paint_mats: = {}
static var _part_wheel: CylinderMesh = null


static func _part_steel() -> StandardMaterial3D:
	if _part_steel_mat == null:
		_part_steel_mat = StandardMaterial3D.new()
		_part_steel_mat.albedo_color = Color(0.13, 0.125, 0.115)
		_part_steel_mat.roughness = 0.72
		_part_steel_mat.metallic = 0.35
	return _part_steel_mat




static func _part_paint(team: int, burnt: = false) -> StandardMaterial3D:
	var key: = team * 2 + (1 if burnt else 0)
	if not _part_paint_mats.has(key):
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.27, 0.31, 0.22) if team % 2 == 0 else Color(0.25, 0.27, 0.19)
		if burnt:
			m.albedo_color = m.albedo_color.darkened(0.5)
		m.roughness = 0.85
		_part_paint_mats[key] = m
	return _part_paint_mats[key]


static func _wheel_mesh() -> CylinderMesh:
	if _part_wheel == null:
		_part_wheel = CylinderMesh.new()
		_part_wheel.top_radius = 0.5
		_part_wheel.bottom_radius = 0.5
		_part_wheel.height = 0.4
		_part_wheel.radial_segments = 14
		_part_wheel.rings = 1
	return _part_wheel




func spawn_engine_smoke(at: Vector3) -> void :

	if not BlackFog.fx_ok(at):
		return
	var i: = _puff_batch(at).claim(_puff_cap)
	var size: = randf_range(0.7, 1.1)
	var vel: = Vector3(randf_range(-0.2, 0.2), randf_range(0.7, 1.1), randf_range(-0.2, 0.2))
	_puff_batch(at).configure(i, at + Vector3(randf_range(-0.15, 0.15), 0.1, randf_range(-0.15, 0.15)), 
		size, randf_range(2.0, 2.8), 0.34, 0.12, vel, Color(0.16, 0.15, 0.14, 0.0), size * 0.35)







func spawn_crewman(team: int, at: Vector3, v: Vehicle = null, 
		rec: ServiceRecord = null) -> Soldier:



	var sq: = _wreck_section(team, v, at) if VehicleCrew.stays(self, team)\
	else _crew_squad(team)
	var facing: Vector3 = v.global_transform.basis.x if v != null else Vector3.FORWARD

	facing.y = 0.0
	facing = facing.normalized() if facing.length_squared() > 0.01 else Vector3.FORWARD
	var s: = _make_soldier(team, "%s_crew%d" % [TEAM_NAME[team % TEAM_NAME.size()], soldiers.size()], 
		at, facing, SoldierClass.make(SoldierClass.Kind.CREW), false)

	if v != null:
		s.force = int(v.force)




	if rec != null:
		s.record = rec
	var brain: = _attach_brain(s, sq)
	if sq.leader == null or not is_instance_valid(sq.leader) or sq.leader.body.dead:
		sq.leader = brain
	crewmen_spawned += 1
	return s


var crewmen_spawned: = 0
var _crew_squads: = {}


func _crew_squad(team: int) -> Squad:





	var have = _crew_squads.get(team)
	if have != null and is_instance_valid(have):
		return have
	var sq: = Squad.new()
	sq.name = "%s_CrewSection" % TEAM_NAME[team % TEAM_NAME.size()]
	sq.team = team
	sq.game = self
	add_child(sq)
	squads.append(sq)
	sq.objective = default_objective(team, _home(team))
	_crew_squads[team] = sq
	return sq












var _wreck_sections: = {}


func _wreck_section(team: int, v: Vehicle, at: Vector3) -> Squad:
	var key: int = v.get_instance_id() if v != null else -1
	if key != -1:
		var have = _wreck_sections.get(key)
		if have != null and is_instance_valid(have) and have.team == team:
			return have
	var sq: = Squad.new()
	sq.name = "%s_Crew%d" % [TEAM_NAME[team % TEAM_NAME.size()], squads.size()]
	sq.team = team
	sq.game = self
	sq.player = true


	sq.set_meta(&"wreck_crew", true)
	add_child(sq)
	squads.append(sq)
	sq.objective = v.global_position if v != null else at
	if key != -1:
		_wreck_sections[key] = sq
	return sq




func spawn_engineer_at(team: int, at: Vector3) -> Soldier:
	var sq: = _crew_squad(team)
	var s: = _make_soldier(team, "%s_eng%d" % [TEAM_NAME[team % TEAM_NAME.size()], soldiers.size()], 
		at, _inward(team), SoldierClass.make(SoldierClass.Kind.ENGINEER), false)
	var brain: = _attach_brain(s, sq)
	if sq.leader == null or not is_instance_valid(sq.leader) or sq.leader.body.dead:
		sq.leader = brain
	return s







func spawn_slide_dust(at: Vector3, dir: Vector3, count: = 1, 
		strength: = 1.0, contact_side: = 0.0) -> void :

	if TickCrew.phase:
		TickCrew.note(spawn_slide_dust.bind(at, dir, count, strength, contact_side))
		return

	if not BlackFog.fx_ok(at):
		return
	var along: = Vector3(dir.x, 0.0, dir.z)
	if along.length_squared() < 0.001:
		along = Vector3.FORWARD
	else:
		along = along.normalized()
	var side: = Vector3( - along.z, 0.0, along.x)
	var tint: = Color(0.58, 0.54, 0.47, 0.0)
	if cfg != null:
		match cfg.style:
			MatchConfig.Style.DESERT:
				tint = Color(0.58, 0.49, 0.36, 0.0)
			MatchConfig.Style.GRASS:
				tint = Color(0.38, 0.34, 0.27, 0.0)
			MatchConfig.Style.SNOW:
				tint = Color(0.72, 0.76, 0.82, 0.0)
	var wind_2d: = Weather.dir() * Weather.strength
	var wind: = Vector3(wind_2d.x, 0.0, wind_2d.y)
	for k in count:
		var i: = _puff_batch(at).claim(_puff_cap)



		var s: = clampf(strength, 0.35, 1.15)
		var u: = inverse_lerp(0.35, 1.15, s)
		var size: = randf_range(0.72, 1.06) * lerpf(0.94, 1.08, u)


		var contact_bias: = clampf(contact_side, -1.0, 1.0) * 0.08
		var pos: = at - along * randf_range(0.16, 0.52)\
		+ side * (randf_range(-0.25, 0.25) + contact_bias)\
		+ Vector3.UP * size * randf_range(0.22, 0.3)
		var span: = randf_range(0.74, 1.02) * lerpf(0.96, 1.06, u)
		var vel: = - along * randf_range(0.25, 0.85)\
		+ side * randf_range(-0.3, 0.3)\
		+ wind * randf_range(0.18, 0.32)\
		+ Vector3.UP * randf_range(0.34, 0.72)
		var peak: = lerpf(0.42, 0.52, u)
		_puff_batch(at).configure(i, pos, size, span, peak, 0.05, vel, tint, size * 0.42)








func rpg_launch_fx(from: Vector3, venturi: Vector3, dir: Vector3, ground_y: float) -> void :
	flash_light(from, Color(1.0, 0.72, 0.32), 7.0)
	BackblastFX.fire(self, from, venturi, dir, ground_y)



func _tick_rpgtest(delta: float) -> void :
	var s: = _rpgtest_man
	if s != null and is_instance_valid(s) and not s.dead and s.firing_rpg:
		if s.rpg_stage != _rpgtest_stage:
			_rpgtest_stage = s.rpg_stage
			print("[rpgtest] t=%.2f stage %s rockets %d loaded %s" % [s.rpg_t, 
				Soldier.RpgStage.keys()[s.rpg_stage], s.rockets, s._rpg_loaded])
		if _rpgtest_follow > 0 and s.rpg_wants_follow_up()\
		and s.rpg_follow_up(_rpgtest_at):
			_rpgtest_follow -= 1
			print("[rpgtest] follow-up asked at t=%.2f" % s.rpg_t)
		return
	_rpgtest_t -= delta
	if _rpgtest_t > 0.0:
		return
	_rpgtest_t = _rpgtest

	s = null
	for m in soldiers:
		if m.team == 0 and not m.dead and not m.downed and m.carrier == null\
		and m._rpg != null and not m.firing_rpg and m.blast_state == Soldier.Blast.NONE:
			s = m
			break
	if s == null:
		push_warning("[rpgtest] nobody of ours with a launcher")
		return
	s.rockets = maxi(s.rockets, 3)
	s._refresh_rocket_kit()

	var right: = Vector3.RIGHT
	if camera != null:
		right = camera.global_transform.basis.x
		right.y = 0.0
		right = right.normalized() if right.length_squared() > 0.01 else Vector3.RIGHT
	_rpgtest_at = s.global_position + right * 30.0 + Vector3.UP * 1.2
	s.halt()
	s.face(right)
	look_at_ground(s.global_position)
	if s.start_rocket(_rpgtest_at):
		_rpgtest_man = s
		_rpgtest_stage = -1
		_rpgtest_follow = 1
		print("[rpgtest] %s fires at %s, %d rockets" % [s.name, _rpgtest_at, s.rockets])










func spawn_turret_plume(at: Vector3, dir: Vector3, scale: = 1.0, draw: = true) -> void :

	if draw and not BlackFog.fx_ok(at):
		draw = false
	if _plumes != null:
		if draw:
			_plumes.fire(at, dir, scale)
		else:

			_plumes.skip()







func spawn_muzzle_blast(at: Vector3, dir: Vector3, scale: = 1.0, kind: = &"tank") -> bool:

	if not BlackFog.fx_ok(at):
		return true
	var fx: MuzzleBlastFX = _muzzle_blasts
	if kind == &"cannon":
		fx = _cannon_blasts
	elif kind == &"hmg":
		fx = _hmg_blasts
	elif kind == &"mortar":
		fx = _mortar_blasts
	return fx != null and fx.fire(at, dir, scale)




func muzzle_blast_ready(kind: = &"tank") -> bool:
	var fx: MuzzleBlastFX = _muzzle_blasts
	if kind == &"cannon":
		fx = _cannon_blasts
	elif kind == &"hmg":
		fx = _hmg_blasts
	elif kind == &"mortar":
		fx = _mortar_blasts
	return fx != null and fx.enabled





func _hull_gun_blast(cls: SoldierClass, from: Vector3, to: Vector3) -> void :


	if VehicleGunSmoke.on:
		return
	if _hmg_blasts == null or not _hmg_blasts.enabled or cls == null or cls.muzzle_scale < 1.6:
		return

	if Vehicle.ZU.fires_at(from):
		return
	_hmg_rounds += 1
	if _hmg_rounds % HMG_EVERY != 0:
		return
	var d: = to - from
	if d.length_squared() < 0.01:
		return
	_hmg_blasts.fire(from, d.normalized(), clampf(cls.muzzle_scale / 2.65, 0.5, 1.1))











func spawn_cookoff_jet(at: Vector3, axis: Vector3, scale: = 1.0, 
		life_scale: = 1.0) -> void :

	if not BlackFog.fx_ok(at):
		return
	if _cookoffs != null:
		_cookoffs.fire(at, axis, scale, life_scale)













func spawn_impact_sparks(at: Vector3, incoming: Vector3, normal: Vector3, 
		strength: = 1.0, deflected: = Vector3.ZERO) -> void :




	plate_hits += 1
	if deflected.length_squared() > 0.5:
		plate_deflects += 1
	if not BlackFog.fx_ok(at):
		return
	if _ricochets != null:
		_ricochets.fire(at, incoming, normal, strength, _deck_under(at), deflected)




func ricochets_on() -> bool:
	return _ricochets != null































func skip_gun_smoke(count: = 6) -> void :
	for k in count * 7:
		randf()


func spawn_gun_smoke(at: Vector3, dir: Vector3, count: = 6, strength: = 1.0, 
		speed: = 9.0, tint: = Color(0.56, 0.545, 0.52, 0.0)) -> void :

	if not BlackFog.fx_ok(at):
		return
	var along: = dir
	if along.length_squared() < 0.001:
		along = Vector3.FORWARD
	along = along.normalized()


	var side: = along.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = along.cross(Vector3.RIGHT)
	side = side.normalized()
	var lift: = side.cross(along).normalized()
	for k in count:
		var i: = _puff_batch(at).claim(_puff_cap)


		var t: = float(k) / maxf(float(count - 1), 1.0)
		var a: = randf() * TAU
		var r: float = randf_range(0.0, 0.28) * strength * (0.4 + t)







		var reach: float = sqrt(maxf(strength, 0.05))
		var pos: = at + along * (t * 1.5 * reach)\
		+ (side * cos(a) + lift * sin(a)) * r
		var size: = randf_range(1.1, 1.8) * strength * (0.7 + t * 0.6)
		var span: = randf_range(0.9, 1.6) * clampf(reach, 0.5, 1.9)










		var peak: = 0.62 * clampf(strength, 0.35, 1.3)\
		/ sqrt(maxf(strength, 1.0))



		var fwd: float = speed * randf_range(0.55, 1.0) * (1.0 - t * 0.35)
		var vel: = along * fwd\
		+ (side * cos(a) + lift * sin(a)) * fwd * randf_range(0.1, 0.26)\
		+ Vector3.UP * randf_range(0.2, 0.9) * reach
		_puff_batch(at).configure(i, pos, size, span, peak, 0.04, vel, tint, size * 0.3)




























func spawn_barrel_smoke(at: Vector3, dir: Vector3, scale: = 1.0) -> void :

	if not BlackFog.fx_ok(at):
		return
	if _barrel_smoke == null:
		return
	if _cam_pivot != null and Vector2(at.x - _cam_pivot.position.x, 
			at.z - _cam_pivot.position.z).length_squared()\
			> BARREL_SMOKE_RANGE * BARREL_SMOKE_RANGE:
		return
	var now: = Time.get_ticks_usec()
	_barrel_tokens = minf(BARREL_SMOKE_DEPTH, 
		_barrel_tokens + float(now - _barrel_usec) * 1e-06 * _barrel_rate)
	_barrel_usec = now
	if _barrel_tokens < 1.0:
		return








	if scale >= 1.6 and VehicleGunSmoke.on and TunnelNet.fx_layer(at) != TunnelNet.LAYER\
	and VehicleGunSmoke.hull_round(self, at, dir, scale):
		_barrel_tokens -= 1.0
		return
	if _rifle_blasts != null and _rifle_blasts.enabled and scale < 1.6\
	and TunnelNet.fx_layer(at) != TunnelNet.LAYER\
	and _rifle_blasts.fire(at, dir, clampf(scale / 2.65, 0.25, 0.6) if RifleBlastFX.old
			else RifleBlastFX.size_for(scale)):
		_barrel_tokens -= 1.0
		return
	if cfg.style != _barrel_style:
		_barrel_style = cfg.style
		_barrel_smoke.set_style(cfg.style)
		if _barrel_smoke_below != null:
			_barrel_smoke_below.set_style(cfg.style)
	if _sun != null:
		_barrel_smoke.set_light(_sun.global_transform.basis.z)
		if _barrel_smoke_below != null:
			_barrel_smoke_below.set_light(_sun.global_transform.basis.z)

	var bs: BarrelSmoke = _barrel_smoke
	if _barrel_smoke_below != null and TunnelNet.fx_layer(at) == TunnelNet.LAYER:
		bs = _barrel_smoke_below
	var along: = dir.normalized() if dir.length_squared() > 1e-06 else Vector3.FORWARD
	var side: = along.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = along.cross(Vector3.RIGHT)
	side = side.normalized()
	var lift: = side.cross(along).normalized()
	var rng: = _barrel_rng
	var big: = clampf(scale, 0.6, 1.6)
	var wind_2d: = Weather.dir() * Weather.strength
	var wind: = Vector3(wind_2d.x, 0.0, wind_2d.y) * 0.6


	bs.spawn(at + along * 0.05, 
		along * rng.randf_range(5.5, 8.5) * big
			+ (side * rng.randf_range(-1.0, 1.0) + lift * rng.randf_range(-0.6, 1.0)) * 0.45, 
		0.1 * big, rng.randf_range(5.0, 6.5), rng.randf_range(0.55, 0.85), 
		rng.randf_range(0.55, 0.7), rng.randf_range(9.0, 12.0), 0.15, wind)
	_barrel_tokens -= 1.0


	if _barrel_tokens >= 1.0 and rng.randf() < 0.65:
		bs.spawn(at, 
			(Vector3.UP * rng.randf_range(1.2, 2.2) + side * rng.randf_range(-1.4, 1.4)
				+ along * 0.6) * big, 
			0.06 * big, rng.randf_range(4.0, 5.5), rng.randf_range(0.35, 0.55), 
			rng.randf_range(0.42, 0.55), 7.0, 0.2, wind)
		_barrel_tokens -= 1.0


	if _barrel_tokens >= 1.0:
		bs.spawn(at + along * rng.randf_range(0.25, 0.55) * big
				+ side * rng.randf_range(-0.08, 0.08), 
			along * rng.randf_range(0.5, 1.1) + Vector3.UP * 0.1, 
			0.22 * big, rng.randf_range(3.2, 4.4), rng.randf_range(1.5, 2.6), 
			rng.randf_range(0.18, 0.26), 2.2, rng.randf_range(0.25, 0.45), wind)
		_barrel_tokens -= 1.0


func _spawn_puff(at: Vector3, normal: Vector3) -> void :
	for k in 2:
		var i: = _puff_batch(at).claim(_puff_cap)
		var pos: = at + normal * 0.07 + Vector3(
			randf_range(-0.09, 0.09), randf_range(-0.09, 0.09), randf_range(-0.09, 0.09))
		var size: = randf_range(0.7, 1.15)
		var vel: = normal * randf_range(0.55, 1.15)\
		+ Vector3.UP * randf_range(0.25, 0.65)\
		+ Vector3(randf_range(-0.3, 0.3), 0.0, randf_range(-0.3, 0.3))
		_puff_batch(at).configure(i, pos, size, PUFF_LIFE, PUFF_ALPHA, PUFF_RISE, vel, 
			Color(0.56, 0.54, 0.5, 0.0), size * 0.25)













func _spawn_strike_haze(at: Vector3, normal: Vector3) -> void :
	for k in 3:
		var i: = _puff_batch(at).claim(_puff_cap)


		var pos: = at + normal * randf_range(0.1, 0.34) + Vector3(
			randf_range(-0.22, 0.22), randf_range(-0.16, 0.26), 
			randf_range(-0.22, 0.22))
		var size: = randf_range(STRIKE_HAZE_SIZE.x, STRIKE_HAZE_SIZE.y)




		var vel: = normal * randf_range(0.18, 0.46)\
		+ Vector3.UP * randf_range(0.1, 0.34)\
		+ Vector3(randf_range(-0.12, 0.12), 0.0, randf_range(-0.12, 0.12))
		_puff_batch(at).configure(i, pos, size, 
			randf_range(STRIKE_HAZE_LIFE.x, STRIKE_HAZE_LIFE.y), 
			STRIKE_HAZE_ALPHA * randf_range(0.8, 1.2), STRIKE_HAZE_RISE, vel, 
			Color(0.58, 0.555, 0.515, 0.0), size * 0.42)




func _spawn_round() -> void :
	ai_scheduler.reset()

	Faction.reset_deal()

	Veterancy.new_round(self)
	_ai_drain_pending = false
	_ai_drain_queued_us = 0
	_ai_last_process_physics_frame = Engine.get_physics_frames()
	_geometry_updates.clear()
	_reroute_owed.clear()

	Soldier._free_quiet = true
	_unquiet_frees()


	for s in soldiers:
		if CampaignBuild.slicing:
			CampaignBuild.free_later(s)
		else:
			s.queue_free()
	soldiers.clear()



	for s in retired:
		if is_instance_valid(s):
			s.queue_free()
	DEAD_DRESS.reset()
	_roof_drops.clear()
	retired.clear()


	_retired_head = 0
	_retired_at.clear()
	for n in _sinking:
		if is_instance_valid(n):
			n.queue_free()
	_sinking.clear()
	_wreck_q.clear()

	if fog != null:
		fog.reset()

	if shroud != null:
		shroud.reset()
	for sq in squads:
		sq.queue_free()
	squads.clear()



	for t: MortarTeam in mortars:
		if is_instance_valid(t):
			t.dismantle()
	mortars.clear()
	for c in crates:
		if is_instance_valid(c):
			c.queue_free()
	crates.clear()



	for st in stretchers:
		if is_instance_valid(st):
			st.queue_free()
	stretchers.clear()
	_clear_munitions()
	if _impacts != null:
		_impacts.clear()
	if _strikes != null:
		_strikes.clear()

	if _collapse_dust_fx != null:
		_collapse_dust_fx.clear()
	if _building_fire != null:
		_building_fire.clear()

	if shrapnel != null:
		shrapnel.clear()
	frag_downs = 0
	if _muzzles != null:
		_muzzles.clear()

	if _plumes != null:
		_plumes.clear()
	if _barrel_smoke != null:
		_barrel_smoke.clear()
	if _barrel_smoke_below != null:
		_barrel_smoke_below.clear()

	if _cookoffs != null:
		_cookoffs.clear()




	Vehicle.cook_always = false

	if _ricochets != null:
		_ricochets.clear()
	if _lights != null:
		_lights.clear()


	Soldier.clear_shared_cache()
	Vehicle.clear_shared_cache()
	if audio != null:
		audio.stop_all()
	if radio != null:
		radio.clear()
	if shouts != null:
		shouts.clear()
	if tunnel_sound != null:
		tunnel_sound.stop()
	_labels.clear()
	_reinforce.clear()
	_corpse_at.clear()
	for p in cover.points:
		p.reserved_by = null
		p.last_released_at = -999.0



	for p in pits:
		if is_instance_valid(p):
			p.release()
			p.queue_free()
	pits.clear()
	clear_towers()
	clear_bunkers()
	if trench != null:
		trench.clear_parapets()

	if tunnels != null and is_instance_valid(tunnels):
		tunnels.clear()


	if trench != null and is_instance_valid(trench):
		trench.clear_fixtures()



	clear_nests()
	clear_forts()
	for v in vehicles:
		if is_instance_valid(v):





			v.name = "Gone%d" % v.get_instance_id()
			if CampaignBuild.slicing:
				CampaignBuild.free_later(v)
			else:
				v.queue_free()
	vehicles.clear()

	SupplyDrops.round_start(self)

	BaseAirdrop.round_start(self)

	ParaDrop.round_start(self)


	for b in bombers:
		if is_instance_valid(b):
			b.queue_free()
	bombers.clear()


	for w in BomberWreck.all.duplicate():
		if is_instance_valid(w):
			w.queue_free()
	BomberWreck.clear_all()



	var sides: int = 1 if cfg.is_wave_defence() or survival != null else cfg.teams
	if Royale.on:
		sides = 0

	if Hunt.on:
		sides = 0



	if sandbox != null and not sandbox.fighting():
		sides = 0




	if cfg.mode == MatchConfig.Mode.STUDIO:
		sides = 0


	if campaign != null:
		sides = 0


	if Net.puppet():
		sides = 0
	for team in sides:




		var bought: Loadout = _loadout_for(team)
		if bought != null:
			for si in bought.squads.size():
				_spawn_squad(team, si, Vector3.INF, bought.squads[si])
			continue










		if trench_mode != null:
			var secs: Array = cfg.defence_squads()
			for si in secs.size():
				var a: = TAU * float(si) / float(maxi(secs.size(), 1))
				_spawn_squad(team, si, trench_mode.objective
					+ Vector3(cos(a), 0.0, sin(a)) * 5.0, secs[si])
			continue




		var forces: = 1
		if cfg.mode == MatchConfig.Mode.RTS and supply != null and is_instance_valid(supply)\
		and not UserArgs.args.has("--oldforcestart"):
			forces = supply.forces_of(team)
		for f in forces:
			if forces > 1:
				SupplyNet.ordering_force = f
			for si in cfg.squads_per_team:
				_spawn_squad(team, f * cfg.squads_per_team + si)
		SupplyNet.ordering_force = -1

	for team in sides:
		_spawn_armour(team)



	var front_v: = vehicles.size()
	var front_n: = nests.size()
	_place_front_round()
	for i in range(front_v, vehicles.size()):
		vehicles[i].set_meta(&"net_map", true)
		if Net.puppet():
			vehicles[i].set_physics_process(false)
	for i in range(front_n, nests.size()):
		nests[i].set_meta(&"net_map", true)
		if Net.puppet():
			nests[i].set_physics_process(false)








	_round_over_t = -1.0
	_round_t = 0.0
	if _explosions != null:
		_explosions.clear()



	if sandbox != null:
		sandbox.on_round_spawned()


	if net_game != null:
		net_game.on_round_built()






	if not Net.puppet():

		if net_game != null and net_game.flags_host_due:
			bunkers_owed = true
		else:
			_place_point_bunkers()


		START_BASE.lay(self)












































static var match_gen: = 0
static var old_restart_clear: bool = UserArgs.args.has("--oldrestartclear")


func _clear_munitions() -> void :
	match_gen += 1
	for n in get_children():
		if n is SmokeCloud or n is Grenade or n is Rocket or n is Shell\
		or n is GradRocket or n is HeliRocket or n is CannonShell\
		or n is MortarBomb or n is HeavyArtilleryShell or n is FPVDrone\
		or ( not old_restart_clear and (n is AirBomb or n is ScudMissile or n is SamMissile
				or n is FlakShells or n is HeliFlares or n is ScoutDrone or n is NukeMissile or n is NukeStrike
				or n is AmmoCookoff or n is TosCookoff or n is DumpChain)):




			remove_child(n)
			n.queue_free()
	smokes.clear()
	grenades.clear()
	drones.clear()
















func owns(o) -> bool:
	if o == null or not is_instance_valid(o):
		return false
	if int(o.team) != player_team:
		return false
	if CampaignUnit.forces_of(player_team) < 2:
		return true
	var f = o.get("force")
	return f == null or int(f) == player_force


func human_team(team: int) -> bool:


	if Net.session != null and not Net.session.human_sides.is_empty():
		var hs: Array = Net.session.human_sides
		return team >= 0 and team < hs.size() and bool(hs[team])

	if Hunt.on:
		return Hunt.human_side(team)
	if cfg == null:
		return team == 0
	if team == 0:
		return not cfg.spectator
	return team == 1 and cfg.versus



func ai_sides() -> int:
	var n: = 0
	for t in cfg.teams:
		if not human_team(t):
			n += 1
	return n


func _loadout_for(team: int) -> Loadout:




	if cfg.mode == MatchConfig.Mode.SANDBOX:
		return cfg.sandbox_army(team).to_loadout()


	if cfg.mode == MatchConfig.Mode.SURVIVAL:
		return SurvivalArmy.army(cfg).to_loadout() if team == 0 else Loadout.new()
	if cfg.mode != MatchConfig.Mode.OPERATION:
		return null
	if human_team(team):
		return cfg.player_loadout()
	return cfg.ai_loadout()





































func _spawn_bought_aircraft(team: int, n: int, kind: = -1, from: = 0) -> void :
	if n <= 0:
		return
	var home: = _home(team)
	var inward: = _inward(team)
	var side: = Vector3( - inward.z, 0.0, inward.x)
	for i in n:



		var at: = home + side * ((float(i + from) - (n - 1) * 0.5) * (Helipad.SIZE + 6.0))\
		- inward * 18.0
		spawn_helicopter(team, at, inward, kind)




func _spawn_armour(team: int) -> void :



	if _menu_backdrop and team < _backdrop_team_hulls.size():
		cfg.bench_hulls = _backdrop_team_hulls[team]



	var bought: Loadout = _loadout_for(team)
	var kinds: Array[int] = []




	if not cfg.bench_hulls.is_empty():
		for _i in maxi(cfg.bench_hulls[0], 0):
			kinds.append(Vehicle.Kind.TANK)
		for _i in maxi(cfg.bench_hulls[1] if cfg.bench_hulls.size() > 1 else 0, 0):
			kinds.append(Vehicle.Kind.STRYKER)
		for _i in maxi(cfg.bench_hulls[2] if cfg.bench_hulls.size() > 2 else 0, 0):
			kinds.append(Vehicle.Kind.GRAD)
		for _i in maxi(cfg.bench_hulls[3] if cfg.bench_hulls.size() > 3 else 0, 0):
			kinds.append(Vehicle.Kind.TECHNICAL)
		var team_hulls: = [Vehicle.Kind.LEOPARD, Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, 
			Vehicle.Kind.T90, Vehicle.Kind.APC]
		for j in team_hulls.size():
			for _i in maxi(cfg.bench_hulls[4 + j] if cfg.bench_hulls.size() > 4 + j else 0, 0):
				kinds.append(team_hulls[j])
	elif bought != null:
		for _i in bought.tanks:
			kinds.append(Vehicle.Kind.TANK)

		for _i in bought.apcs:
			kinds.append(Vehicle.Kind.STRYKER)
		for _i in bought.utilities:
			kinds.append(Vehicle.Kind.APC)
		for _i in bought.grads:
			kinds.append(Vehicle.Kind.GRAD)
		for _i in bought.technicals:
			kinds.append(Vehicle.Kind.TECHNICAL)
		for _i in bought.artillery:
			kinds.append(Vehicle.Kind.ARTILLERY)



		for _i in bought.leopards:
			kinds.append(Vehicle.Kind.LEOPARD)
		for _i in bought.bmps:
			kinds.append(Vehicle.Kind.BMP)
		for _i in bought.bradleys:
			kinds.append(Vehicle.Kind.BRADLEY)
		for _i in bought.t90s:
			kinds.append(Vehicle.Kind.T90)

		for _i in bought.sams:
			kinds.append(Vehicle.Kind.SAM)

		if Faction.fields(faction_of(team), Vehicle.Kind.TOS):
			for _i in bought.tos:
				kinds.append(Vehicle.Kind.TOS)

		if Faction.fields(faction_of(team), Vehicle.Kind.KOZAK):
			for _i in bought.kozaks:
				kinds.append(Vehicle.Kind.KOZAK)
		if Faction.fields(faction_of(team), Vehicle.Kind.MAXXPRO):
			for _i in bought.maxxpros:
				kinds.append(Vehicle.Kind.MAXXPRO)

		if Faction.fields(faction_of(team), Vehicle.Kind.JEEP):
			for _i in bought.jeeps:
				kinds.append(Vehicle.Kind.JEEP)

		if Faction.fields(faction_of(team), Vehicle.Kind.EXCAVATOR):
			for _i in bought.diggers:
				kinds.append(Vehicle.Kind.EXCAVATOR)

		if Faction.fields(faction_of(team), Vehicle.Kind.UGV):
			for _i in bought.ugvs:
				kinds.append(Vehicle.Kind.UGV)
	elif trench_mode != null:





		var hulls: Array = cfg.defence_hulls()
		for _i in maxi(int(hulls[0]), 0):
			kinds.append(Vehicle.Kind.TANK)
		for _i in maxi(int(hulls[1]), 0):
			kinds.append(Vehicle.Kind.STRYKER)
		for _i in maxi(int(hulls[2]), 0):
			kinds.append(Vehicle.Kind.GRAD)
	else:
		for i in cfg.vehicles_per_team:


			kinds.append(Vehicle.Kind.TANK if i == 0 else Vehicle.Kind.STRYKER)







		for _i in maxi(cfg.op_grads, 0):
			kinds.append(Vehicle.Kind.GRAD)












	var gunships: int = cfg.op_hinds if cfg.op_hinds >= 0\
	else (bought.hinds if bought != null else 0)
	_spawn_bought_aircraft(team, gunships)

	if bought != null and bought.blackhawks > 0:
		_spawn_bought_aircraft(team, bought.blackhawks, Vehicle.Kind.BLACKHAWK, 
			maxi(gunships, 0))

	if kinds.is_empty():
		return

	var home: = _home(team)
	var inward: = _inward(team)
	var side: = Vector3( - inward.z, 0.0, inward.x)
	var placed: Array[Vector3] = []
	for i in kinds.size():
		var v: = Vehicle.new()
		var kind: int = kinds[i]

		if _team_armour > 0:
			kind = Vehicle.team_kind(kind, team)
		v.name = "%s_%s%d" % [TEAM_NAME[team], Vehicle.KIND_NAME[kind], i]
		add_child(v)
		var at: = home + side * ((i - (kinds.size() - 1) * 0.5) * 9.0)\
		+ inward * 6.0
		var spot: = _free_vehicle_spot(at, placed)
		placed.append(spot)
		v.setup(self, kind, team, spot, inward)
		v.player = false
		vehicles.append(v)

		if v.is_jeep():
			Vehicle.JEEP.crew_up(v, self)






		if not v.is_battery() and not v.is_digger():
			v.order_to(default_objective(team, home))

















func _free_vehicle_spot(p: Vector3, taken: Array[Vector3]) -> Vector3:
	var keep: float = Vehicle.HULL[Vehicle.Kind.BTR].z + 1.5


	if Terraces.on:
		p = Terraces.off_rock(p)
	var at: = HULL_GROUND.out_of_buildings(self, map.nearest_free_vehicle(p))
	for _pass in 10:
		var push: = Vector3.ZERO
		for o in taken:
			var d: = at - o
			d.y = 0.0
			var l: = d.length()
			if l < 0.01:
				d = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
				l = 0.01
			if l < keep:
				push += d / l * (keep - l)
		if push.length_squared() < 0.0001:
			break
		at = HULL_GROUND.out_of_buildings(self, map.nearest_free_vehicle(at + push))
	return Vector3(at.x, 0.0, at.z)

const HULL_GROUND: = preload("res://scripts/vehicles/hull_ground.gd")








































func send_to_rally(made: Object, who: Facility, unit: = -1) -> void :
	if who == null or not is_instance_valid(who) or who.rally == Vector3.INF:
		return
	var k: int = who.rally_sent % 9
	who.rally_sent += 1
	var at: Vector3 = who.rally
	var fan: = Vector3.RIGHT.rotated(Vector3.UP, TAU * float(k) / 8.0) if k > 0\
	else Vector3.ZERO
	if made is Vehicle:
		(made as Vehicle).order_to(at + fan * 8.0)
	elif made is SoldierBrain:
		if unit == SoldierClass.Kind.MORTAR:
			return

		if not OutpostRally.send(self, made as SoldierBrain, at, k):
			(made as SoldierBrain).take_order(at + fan * 2.8, null)









func rts_hull_kind(kind: int, team: int, nth: = 0, by_role: = false) -> int:
	if (cfg.mode == MatchConfig.Mode.RTS and _team_armour >= 0) or _team_armour > 0:






		if team >= 0 and team < factions.size():
			return Faction.hull_for(faction_of(team), kind, nth, by_role)
	return kind





func spawn_medevac(tent: Facility, at: Vector3) -> SoldierBrain:
	if tent == null or not is_instance_valid(tent) or tent.medic_tent == null:
		return null
	var mt: MedicTent = tent.medic_tent
	var sq: = mt.squad()


	var was_force: int = SupplyNet.ordering_force
	if tent.force >= 0:
		SupplyNet.ordering_force = tent.force
	var s: = _make_soldier(tent.team, "%s_medevac%d" % [TEAM_NAME[tent.team], soldiers.size()], 
		at, Vector3.BACK, SoldierClass.make(SoldierClass.Kind.MEDEVAC), false)
	SupplyNet.ordering_force = was_force
	var brain: = _attach_brain(s, sq)
	if sq.leader == null or not is_instance_valid(sq.leader):
		sq.leader = brain
	mt.take_man(brain)
	return brain









func spawn_porter(dump: TunnelDump, i: int) -> SoldierBrain:
	if dump == null or not is_instance_valid(dump) or (dump.below and tunnels == null):
		return null
	var at: = Vector3.INF
	var facing: = Vector3.FORWARD
	var best_d: = INF
	var fobs: Array = supply.fobs if supply != null else []
	for f in fobs:
		if not is_instance_valid(f) or f.team != dump.team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(dump.global_position)
		if d < best_d:
			best_d = d
			at = f.issue_point(dump.global_position) + Vector3(float(i) * 1.1 - 0.5, 0.0, 0.8)
			facing = (dump.global_position - f.global_position)
	if at == Vector3.INF and not dump.below:
		var ddir: Vector3 = dump._anchor.dir
		var across: = Vector3( - ddir.z, 0.0, ddir.x)
		at = dump.issue_point(dump.global_position) + across * (float(i) * 1.1 - 0.55)
		facing = - ddir
	elif at == Vector3.INF:
		var e: TunnelEntrance = tunnels.entrance_for(dump.cell)
		if e == null:
			return null
		at = e.surface_point() + Vector3(1.6 + float(i) * 1.1, 0.0, 1.2)
		facing = Vector3.BACK
	facing.y = 0.0
	facing = facing.normalized() if facing.length_squared() > 0.001 else Vector3.FORWARD
	var sq: = dump.squad()
	var s: = _make_soldier(dump.team, "%s_porter%d" % [TEAM_NAME[dump.team % TEAM_NAME.size()], soldiers.size()], 
		at, facing, SoldierClass.make(SoldierClass.Kind.PORTER), false)
	var brain: = _attach_brain(s, sq)
	if sq.leader == null or not is_instance_valid(sq.leader):
		sq.leader = brain
	return brain






func spawn_aid_post_men(post: TunnelAidPost) -> Array:
	var out: Array = []
	if post == null or not is_instance_valid(post) or tunnels == null:
		return out
	var at: = Vector3.INF
	var facing: = Vector3.FORWARD
	var best_d: = INF
	var fobs: Array = supply.fobs if supply != null else []
	for f in fobs:
		if not is_instance_valid(f) or f.team != post.team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(post.global_position)
		if d < best_d:
			best_d = d
			at = f.issue_point(post.global_position) + Vector3(0.0, 0.0, 1.4)
			facing = post.global_position - f.global_position
	if at == Vector3.INF:
		var e: TunnelEntrance = tunnels.entrance_for(post.cell)
		if e == null:
			return out
		at = e.surface_point() + Vector3(1.6, 0.0, 1.2)
		facing = Vector3.BACK
	facing.y = 0.0
	facing = facing.normalized() if facing.length_squared() > 0.001 else Vector3.FORWARD
	var sq: = post.squad()
	var kinds: = [SoldierClass.Kind.MEDEVAC, SoldierClass.Kind.MEDEVAC, SoldierClass.Kind.MEDIC]
	for i in kinds.size():
		var s: = _make_soldier(post.team, "%s_aid%d" % [TEAM_NAME[post.team % TEAM_NAME.size()], soldiers.size()], 
			at + Vector3(float(i) * 1.1 - 1.1, 0.0, 0.0), facing, SoldierClass.make(kinds[i]), false)
		var brain: = _attach_brain(s, sq)
		if sq.leader == null or not is_instance_valid(sq.leader):
			sq.leader = brain
		out.append(brain)
	return out






func spawn_evac_body(dead: Soldier, sq: Squad) -> Soldier:
	if dead == null or not is_instance_valid(dead):
		return null
	var at: = dead.global_position
	var axis: = dead.global_transform.basis * dead.rescue_axis
	axis.y = 0.0
	if axis.length_squared() < 0.01:
		axis = dead.global_transform.basis.z
		axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 0.001 else Vector3.BACK
	var shoulders: = dead.global_transform * dead.rescue_anchor
	var s: = _make_soldier(dead.team, "%s_evac%d" % [TEAM_NAME[dead.team], soldiers.size()], 
		at, axis, SoldierClass.make(dead.cls.kind), false)
	var brain: = _attach_brain(s, sq)
	if s.carried_crate != null:
		crates.erase(s.carried_crate)
		s.carried_crate.queue_free()
		s.carried_crate = null


	s.global_basis = Basis.looking_at( - axis, Vector3.UP)
	var root: = shoulders - axis * s.rescue_anchor.z
	s.global_position = Vector3(root.x, at.y, root.z)
	s.reset_physics_interpolation()
	s.lie_down_now()
	if brain != null:
		brain.lend_body()
	remove_body(dead)
	return s






func remove_body(s: Soldier) -> void :
	if s == null or not is_instance_valid(s):
		return
	if soldiers.has(s):
		unhook_soldier(s)
	_corpse_at.erase(s)
	_retired_at.erase(s)
	s.visible = false
	s.queue_free()


func spawn_rts_infantry(team: int, at: Vector3, kind: = -1) -> SoldierBrain:





	if kind == SoldierClass.Kind.MORTAR:
		var one: = _spawn_rts_man(team, at, kind)
		_spawn_rts_man(team, at, SoldierClass.Kind.MORTAR_AMMO)
		return one


	if kind == SoldierClass.Kind.ATGM:
		var gunner: = _spawn_rts_man(team, at, kind)
		_spawn_rts_man(team, at, SoldierClass.Kind.ATGM_AMMO)
		return gunner


	if kind == SoldierClass.Kind.SNIPER:
		return spawn_recon(team, at)
	return _spawn_rts_man(team, at, kind)





func spawn_recon(team: int, at: Vector3) -> SoldierBrain:
	var made: = _spawn_squad(team, squads.size(), at, 
		[SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER])
	if made == null:
		return null
	made.set_meta(&"recon", true)
	made.player = human_team(team)
	made.objective = at
	for m in made.alive():
		if m.body != null and m.body.cls.kind == SoldierClass.Kind.SNIPER:
			made.leader = m
			return m
	return made.leader









func spawn_squad_card(team: int, at: Vector3, tool: int, rally: = Vector3.INF) -> Squad:
	var cards: = preload("res://scripts/logistics/squad_cards.gd")
	var i: int = cards.index_of_tool(tool)
	if i < 0:
		return null
	var made: Squad = null
	if tool == CommandLayer.Tool.SQ_SNIPERS:
		var lead: = spawn_recon(team, at)
		made = lead.squad if lead != null else null
	else:
		var kinds: Array = cards.roster_for(self, team, i)
		if kinds.is_empty():
			return null
		var st: = _spawn_squad_begin(team, squads.size(), at, kinds)
		for k in kinds.size():
			var lateral: = lerpf(-3.0, 3.0, float(k) / float(maxi(kinds.size() - 1, 1)))
			var p: Vector3 = st.home + st.side * (float(st.lane) + lateral)\
			+ st.inward * randf_range(0.0, 1.8)
			var s: = _make_soldier(team, "%s_%d%d" % [TEAM_NAME[team], int(st.index), k], p, 
				st.inward, SoldierClass.make(int(kinds[k])), k == int(st.boss))
			var brain: = _attach_brain(s, st.sq)
			if k == int(st.boss):
				(st.sq as Squad).leader = brain
		made = _spawn_squad_end(st)
		if made == null:
			return null
		made.player = human_team(team)
		made.objective = at
	if made != null:
		cards.made(self, made, tool, at, rally)
	return made







func rts_class(kind: int) -> int:
	if kind == SoldierClass.Kind.MEDIC and cfg != null\
	and cfg.mode == MatchConfig.Mode.RTS and MedicTent.medics_tent_only():
		return SoldierClass.Kind.RIFLEMAN
	return kind


func _spawn_rts_man(team: int, at: Vector3, kind: = -1) -> SoldierBrain:





	var sq: = _under_strength_squad(team, at)
	if kind < 0:
		var n: int = sq.alive().size() if sq != null else 0
		kind = SoldierClass.SQUAD_TEMPLATE[n % SoldierClass.SQUAD_TEMPLATE.size()]
	kind = rts_class(kind)



	if sq == null:
		var made: = _spawn_squad(team, squads.size(), at, [kind])
		if made == null:
			return null
		made.player = human_team(team)
		made.objective = at
		return made.leader

	var inward: = - Vector3(at.x, 0.0, at.z)
	inward.y = 0.0
	inward = inward.normalized() if inward.length_squared() > 0.01 else _inward(team)
	var s: = _make_soldier(team, "%s_new%d" % [TEAM_NAME[team], soldiers.size()], 
		at, inward, SoldierClass.make(kind), false)
	var brain: = _attach_brain(s, sq)



	if sq.leader == null or not is_instance_valid(sq.leader)\
	or sq.leader.body.dead:
		sq.leader = brain

	_send_to_mates(brain, sq, at)



	_pair_mortars(team)
	return brain












func _send_to_mates(brain: SoldierBrain, sq: Squad, from: Vector3) -> void :
	if supply == null or brain == null\
	or not is_instance_valid(brain) or sq == null or not is_instance_valid(sq)\
	or not human_team(sq.team) or sq.cmd != Squad.Cmd.NONE:
		return
	var mate: SoldierBrain = null
	var best: = INF
	for m in sq.alive():
		if m == brain or m.suspended or m.body.stowed():
			continue
		var d: = from.distance_squared_to(m.body.global_position)
		if d < best:
			best = d
			mate = m
	if mate == null:
		return
	var to: Vector3 = mate.body.global_position
	var back: = Vector3(from.x - to.x, 0.0, from.z - to.z)
	if back.length_squared() > 0.01:
		to += back.normalized() * CommandLayer.OPEN_SPACING
	brain.take_order(_free_spot(to))









func _under_strength_squad(team: int, at: Vector3) -> Squad:
	var cap: int = maxi(cfg.units_per_squad, 1)





	const REINFORCE_NEAR: = 60.0
	var reach_sq: = INF
	if rts_commander != null and rts_commander.war != null\
	and not human_team(team):
		reach_sq = REINFORCE_NEAR * REINFORCE_NEAR
	var best: Squad = null
	var best_d: = INF


	var only: int = maxi(SupplyNet.ordering_force, 0) if supply != null and supply.split(team) else -1
	for sq in squads:
		if sq.team != team or sq.alive().size() >= cap:
			continue




		if sq.has_meta(&"op_garrison"):
			continue
		if sq.formed or sq.has_meta(&"wreck_crew") or sq.has_meta(&"recon"):
			continue
		if only >= 0 and SupplyNet.squad_force(sq) != only:
			continue
		var d: float = INF
		for m in sq.alive():
			d = minf(d, at.distance_squared_to(m.body.global_position))



		if d == INF or d >= best_d or d > reach_sq:
			continue
		best_d = d
		best = sq
	return best










func convert_prisoner(p: Soldier, to_team: int, prefer: Squad) -> SoldierBrain:
	if p == null or not is_instance_valid(p):
		return null
	var at: = p.global_position
	var facing: = - p.global_transform.basis.z
	facing.y = 0.0
	facing = facing.normalized() if facing.length_squared() > 0.001 else _inward(to_team)
	var kind: int = p.cls.kind
	if kind == SoldierClass.Kind.MORTAR or kind == SoldierClass.Kind.MORTAR_AMMO\
	or kind == SoldierClass.Kind.ATGM or kind == SoldierClass.Kind.ATGM_AMMO\
	or kind == SoldierClass.Kind.SPOTTER:
		kind = SoldierClass.Kind.RIFLEMAN

	elif kind == SoldierClass.Kind.SNIPER:
		kind = SoldierClass.Kind.MARKSMAN
	var hp: = p.hp
	unhook_soldier(p)
	p.vanish()
	var brain: SoldierBrain = null
	var room: = maxi(cfg.units_per_squad, 1) + 2
	if prefer != null and is_instance_valid(prefer) and prefer.team == to_team\
	and not prefer.alive().is_empty() and prefer.alive().size() < room:
		var s: = _make_soldier(to_team, "%s_turned%d" % [TEAM_NAME[to_team], soldiers.size()], 
			at, facing, SoldierClass.make(kind), false)
		brain = _attach_brain(s, prefer)
		if prefer.leader == null or not is_instance_valid(prefer.leader)\
		or prefer.leader.body.dead:
			prefer.leader = brain
		_send_to_mates(brain, prefer, at)



		if prefer.formed and prefer.drill != null and not brain.has_order():
			prefer.drill.take_in([brain], false)
	else:
		brain = _spawn_rts_man(to_team, at, kind)
	if brain != null and is_instance_valid(brain):
		brain.body.hp = clampf(hp, Soldier.MAX_HP * 0.5, Soldier.MAX_HP)
		brain.body.desired_facing = facing
	return brain







func transfer_man(brain: SoldierBrain, to: Squad) -> void :
	if brain == null or not is_instance_valid(brain) or to == null or not is_instance_valid(to):
		return
	if brain.squad == to or brain.body == null or to.team != brain.body.team:
		return
	var from: Squad = brain.squad
	if from != null and is_instance_valid(from):
		from.forget(brain.body)
	brain.squad = to


	brain.served = 0.0
	if not to.members.has(brain):
		to.members.append(brain)
	if to.leader == null or not is_instance_valid(to.leader) or to.leader.body == null\
	or to.leader.body.dead:
		to.leader = brain
	_send_to_mates(brain, to, brain.body.global_position)





func unhook_soldier(p: Soldier) -> void :
	soldiers.erase(p)
	_corpse_at.erase(p)
	var gone: = {p.get_instance_id(): true}
	for sq in squads:
		sq.forget(p)
		if sq.focus == p:
			sq.focus = null
		sq.known.erase(p.get_instance_id())
	for other in soldiers:
		if other.brain != null:
			other.brain.forget_soldiers(gone)
	if cover != null:
		cover.release_all_for(p)
	if command != null and p.brain != null:
		command.selected_men.erase(p.brain)
	if _follow_target == p:
		_follow_target = null
	var lbl: = p.get_node_or_null("Tag") as Label3D
	if lbl != null:
		_labels.erase(lbl)
	if _surrender_watch == p:
		_surrender_watch = null












func spawn_rts_vehicle(team: int, at: Vector3, want: = -1, 
		factory: Facility = null) -> Vehicle:
	var v: = _note_carrier(_spawn_rts_vehicle(team, at, want, factory))


	if v != null and v.is_jeep() and not Net.puppet():
		Vehicle.JEEP.crew_up(v, self)
	return v



var carriers_made: = {}


func _note_carrier(v: Vehicle) -> Vehicle:
	if v != null and Vehicle.ROLE[v.kind] == Vehicle.Kind.APC and not v.is_utility():
		carriers_made[v.team] = int(carriers_made.get(v.team, 0)) + 1
	return v






func carrier_turn(team: int) -> int:
	var n: = int(carriers_made.get(team, 0))
	var shed: Facility = supply.producer(team, Facility.Kind.FACTORY) if supply != null else null
	if shed != null:
		for u in shed.queue:
			if u >= 0 and u < Vehicle.ROLE.size() and Vehicle.ROLE[u] == Vehicle.Kind.APC and not Vehicle.utility_kind(u):
				n += 1
	return n


func _spawn_rts_vehicle(team: int, at: Vector3, want: int, factory: Facility) -> Vehicle:
	var made: = 0
	for v in vehicles:
		if is_instance_valid(v) and v.team == team and not v.is_soft_skin():
			made += 1
	var kind: int = want if want >= 0\
	else (Vehicle.Kind.TANK if made % 2 == 0 else Vehicle.Kind.STRYKER)







	if want < 0 and ((cfg.mode == MatchConfig.Mode.RTS and _team_armour >= 0)
			or _team_armour > 0) and team >= 0 and team < factions.size():
		var line: = Faction.line_hulls(faction_of(team))
		if not line.is_empty():
			kind = line[made % line.size()]
	else:
		var of_role: = 0
		if kind >= 0 and kind < Vehicle.ROLE.size():
			for v in vehicles:
				if is_instance_valid(v) and v.team == team and not v.dead\
				and Vehicle.ROLE[v.kind] == Vehicle.ROLE[kind]:
					of_role += 1
		kind = rts_hull_kind(kind, team, of_role)
	var v: = Vehicle.new()
	v.name = "%s_%s%d" % [TEAM_NAME[team % TEAM_NAME.size()], 
		Vehicle.KIND_NAME[kind], made]
	add_child(v)
	var facing: = Vector3.BACK if factory != null else _inward(team)
	var spawn_at: = at if factory != null else _free_vehicle_spot(at, [])
	v.setup(self, kind, team, spawn_at, facing)

	if SupplyNet.ordering_force > 0:
		v.force = SupplyNet.ordering_force
	v.player = human_team(team)
	vehicles.append(v)
	if factory != null:
		v.begin_factory_departure(factory, factory.vehicle_exit_point())
		factory.register_departure(v)
	return v























func spawn_helicopter(team: int, at: Vector3, facing: = Vector3.INF, kind: = -1) -> Vehicle:
	if kind < 0:
		kind = Faction.hull_for(faction_of(team), Vehicle.Kind.HIND, 0, true)
		if Vehicle.ROLE[kind] != Vehicle.Kind.HIND:
			kind = Vehicle.Kind.HIND


	at = Helicopter.stand_for(self, at)
	var v: = Vehicle.new()
	v.name = "%s_%s%d" % [TEAM_NAME[team % TEAM_NAME.size()], 
		String(Vehicle.KIND_NAME[kind]).capitalize().replace(" ", ""), vehicles.size()]
	add_child(v)
	var face: = facing if facing != Vector3.INF else _inward(team)
	v.setup(self, kind, team, at, face)

	if SupplyNet.ordering_force > 0:
		v.force = SupplyNet.ordering_force



	v.player = human_team(team) and sandbox == null
	if v.heli != null:
		v.heli.pad = Vector3(at.x, 0.0, at.z)
	vehicles.append(v)
	if helipad != null:
		helipad.mark(Vector3(at.x, 0.0, at.z), team)
	return v










func spawn_bomber(team: int, from: Vector3, to: Vector3, seed: = -1, 
		nuke: Node = null) -> Bomber:
	if not Bomber.enabled:
		return null
	var b: = Bomber.new()
	b.name = "%s_Strike%d" % [TEAM_NAME[team % TEAM_NAME.size()], bombers.size()]
	b.nuke = nuke
	add_child(b)
	b.launch(self, team, from, to, seed if seed >= 0 else randi() % 100000)
	bombers.append(b)


	if rts_commander != null and not Net.puppet():
		rts_commander.note_air_strike(b)
	if _log:
		print("[airstrike] %s: lane %v -> %v, %d bombs, over the target in %.1f s, banks %s" % [
			b.name, b.lane_from, b.lane_to, Bomber.PAYLOAD, b.time_to_target(), 
			"left" if b.bank_side < 0 else "right"])
	return b



func retire_bomber(b: Bomber) -> void :
	bombers.erase(b)
	if _airstrike_watch:
		_airstrike_report(b)
	b.queue_free()



const STRIKE_EYES: = preload("res://scripts/logistics/strike_eyes.gd")
const STRIKE_RUN_IN: = preload("res://scripts/logistics/strike_run_in.gd")







func call_airstrike(team: int, from: Vector3, to: Vector3) -> bool:
	if Net.puppet() or not Bomber.enabled:
		return false


	if STRIKE_RUN_IN.on:
		var ln: Array = STRIKE_RUN_IN.relay(self, team, from, to)
		from = ln[0]
		to = ln[1]


	if not STRIKE_EYES.lane_ok(self, team, from, to):
		if _log:
			print("[airstrike] %s's call refused: %s" % [TEAM_NAME[team % TEAM_NAME.size()], 
				"its first bombs' ground is not in sight" if STRIKE_EYES.first_only else "its lane is not all in sight"])
		return false
	if not free_strikes() and (supply == null or not supply.take_strike(team)):
		return false
	var b: = spawn_bomber(team, from, to)
	if b == null:
		return false
	on_sound(null, Vector3(from.x, 0.0, from.z), Sfx.RADIO, false)
	return true







func free_strikes() -> bool:
	return sandbox != null and sandbox.fighting()




func strikes_ready(team: int) -> int:
	return supply.strikes_ready(team) if supply != null else 0



func on_bomb_released(_b: Bomber, _i: int) -> void :
	pass





func cookoff_plates() -> Array:
	return _cookoffs.plates() if _cookoffs != null and CookoffFX.ENABLED\
	and not _no_cookoff_jet else []




func on_bomber_down(b: Bomber) -> void :
	if PlayLog.on and b != null:
		var by: = ""
		if b.hit_by != null and is_instance_valid(b.hit_by):
			by = "  by %s" % PlayLog.thing(b.hit_by)
		PlayLog.note("KNOCKED", "%s B-52 (shot down) at %s%s" % [PlayLog.side(b.team), 
			PlayLog.at(b), by])













const NUKE_ZOOM_MAX: = 325.0










const NUKE_FRAME_ZOOM: = 265.0
const NUKE_FRAME_LOW: = 0.26
const NUKE_FRAME_EASE: = 1.6
static var nuke_cam_on: = not UserArgs.args.has("--nonukecam")
var _nuke_cam: = false
var _nuke_cam_to: = Vector3.ZERO


var _nuke_cam_back: = false


var _nuke_rumble: = {}



var _nuke_glare: = {}
var _glare_base: = Vector3(-1.0, 0.0, 0.0)
var _rumble_t: = 0.0

var _nuketest: = false
var _nuketest_mode: = ""
var _nuketest_wait: = 0.0



func zoom_max() -> float:

	if campaign != null:
		return campaign.zoom_max()

	if NukeStrike.any_live():
		return maxf(ZOOM_MAX, NUKE_ZOOM_MAX)

	return ZOOM_MAX * ScreenFill.zoom_cap(get_viewport())





func view_zoom() -> float:
	return _cam_zoom * ScreenFill.reach_scale(get_viewport())




func view_reach(z: = -1.0) -> float:
	return ScreenFill.reach(_cam_zoom if z < 0.0 else z, get_viewport())



func frame_tall() -> float:
	return ScreenFill.tall(get_viewport())




var _fill_cam: = false




func _on_screen_shape() -> void :
	if camera == null or _cam_pivot == null or _cam_arm == null:
		return
	if not ScreenFill.on() and not _fill_cam:
		return
	_apply_camera()





func nuke_frame(gz: Vector3) -> bool:
	if not nuke_cam_on or camera == null or _cam_pivot == null or unit_view_active():
		return false
	var cam: = view_camera()
	if cam == null or cam.is_position_behind(gz):
		return false
	var sp: = cam.unproject_position(gz)
	if not Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).has_point(sp):
		return false
	_nuke_cam_to = Vector3(gz.x, 0.0, gz.z)\
	+ view_up() * (NUKE_FRAME_ZOOM * NUKE_FRAME_LOW / PITCH_SIN)
	_zoom_to = maxf(_zoom_to, NUKE_FRAME_ZOOM)
	_follow_target = null
	_pan_vel = Vector3.ZERO
	_nuke_cam = true
	_nuke_cam_back = true
	return true



func _nuke_cam_off() -> void :
	_nuke_cam = false



func _tick_nuke_cam(delta: float) -> void :
	if not _nuke_cam or _cam_pivot == null:
		return
	if not NukeStrike.any_live():
		_nuke_cam = false
		return
	var w: = 1.0 - exp( - NUKE_FRAME_EASE * delta)
	_cam_pivot.position = _cam_pivot.position.lerp(_nuke_cam_to, w)
	_clamp_pivot()












func call_nuke(team: int, at: Vector3, heading: = Vector3.ZERO, from: = Vector3.INF) -> bool:
	if Net.puppet() or not NukeStrike.enabled or NukeStrike.any_live() or arena == null:
		return false
	var seed_v: = randi() % 1000000 + 1
	var how: = NukeStrike.Delivery.MISSILE if CommandLayer.silo_flow()\
	else NukeStrike.Delivery.BOMBER
	var n: = spawn_nuke(team, at, seed_v, 0.0, true, heading, [], how, from)
	if n == null:
		return false
	if net_game != null and Net.tells() and net_game.nuke != null:
		net_game.nuke.ev_call(n)
	on_sound(null, Vector3(at.x, 0.0, at.z), Sfx.RADIO, false)
	return true




func spawn_nuke(team: int, at: Vector3, seed_v: int, elapsed: float, auth: bool, 
		heading: = Vector3.ZERO, plan: Array = [], how: = NukeStrike.Delivery.BOMBER, 
		from: = Vector3.INF) -> NukeStrike:
	if not NukeStrike.enabled:
		return null
	var n: = NukeStrike.new()
	n.delivery = how
	n.launch_from = from
	n.setup(self, team, at, seed_v, elapsed, auth, heading, plan)
	add_child(n)
	return n



func _glare_reset() -> void :
	_nuke_glare.clear()
	if _glare_base.x < 0.0 or _env == null:
		return
	_env.tonemap_exposure = _glare_base.x
	_env.glow_intensity = _glare_base.y
	_env.adjustment_saturation = _glare_base.z
	_glare_base = Vector3(-1.0, 0.0, 0.0)








func nuke_glare(level: float, bloom: float, warm: float, who: Object) -> void :
	if who == null or _env == null:
		return
	var id: = who.get_instance_id()
	if absf(level) < 0.0005 and bloom < 0.0005:
		if not _nuke_glare.has(id):
			return
		_nuke_glare.erase(id)
	else:
		if _glare_base.x < 0.0:
			_glare_base = Vector3(_env.tonemap_exposure, _env.glow_intensity, 
				_env.adjustment_saturation)
		_nuke_glare[id] = Vector3(level, bloom, warm)
	if _glare_base.x < 0.0:
		return
	if _nuke_glare.is_empty():
		_glare_reset()
		return
	var top: = Vector3.ZERO
	for v in _nuke_glare.values():
		if absf((v as Vector3).x) + (v as Vector3).y > absf(top.x) + top.y:
			top = v
	_env.tonemap_exposure = _glare_base.x * maxf(1.0 + top.x, 0.2)
	_env.glow_intensity = _glare_base.y + top.y

	_env.adjustment_saturation = _glare_base.z * lerpf(0.6, 1.0, clampf(top.z, 0.0, 1.0))




func nuke_rumble(level: float, who: Object) -> void :
	if who == null:
		return
	var id: = who.get_instance_id()
	if level <= 0.0:
		_nuke_rumble.erase(id)
	else:
		_nuke_rumble[id] = level





func _rumble_offset(delta: float) -> Vector2:
	if _nuke_rumble.is_empty() or _no_cam_kick or camera == null:
		return Vector2.ZERO
	var level: = 0.0
	for v in _nuke_rumble.values():
		level = maxf(level, float(v))
	_rumble_t += delta
	var t: = _rumble_t
	var n: = Vector2(sin(t * 41.0) * 0.55 + sin(t * 23.3 + 1.7) * 0.3 + sin(t * 7.1 + 0.3) * 0.15, 
		sin(t * 37.0 + 0.4) * 0.55 + sin(t * 19.7 + 2.9) * 0.3 + sin(t * 5.3 + 1.1) * 0.15)
	return n * (level * camera.size * 0.02)





func nuke_burst(n: NukeStrike) -> void :
	if map != null and not Net.puppet():
		for t in cfg.teams:
			map.stamp_fire(t, n.gz, 6.0)


	_scar_ground(n.gz, n.gz.y, 1.0, 9.0 * NukeStrike.SIZE / 0.3)









func nuke_ring(at: Vector3, radius: float, power: float, trees: = true) -> bool:
	if arena == null or radius <= 0.0:
		return false
	if net_game != null:
		if Net.tells() and net_game.nuke != null:
			net_game.nuke.ev_ring(at, radius, power if trees else - power)
		net_game.mute += 1
	var tp: = _prof_begin()
	_nuke_spread = true


	var ring_key: = Vector3i(roundi(at.x * 4.0), roundi(at.y * 4.0), roundi(at.z * 4.0))

	var ring_was: = float(_ring_last.get(ring_key, 0.0))
	ring_inner = ring_was if ring_band and radius > ring_was else 0.0
	in_nuke_ring = ring_band
	_ring_last[ring_key] = radius
	var changed: = _break_ground(at, radius, power, 1.2, false, 0.0, false, trees, false)
	ring_inner = 0.0
	in_nuke_ring = false
	_nuke_spread = false
	_prof_end(&"nuke_ring", tp)
	if net_game != null:
		net_game.mute -= 1
	return changed



func nuke_trees(at: Vector3, radius: float) -> void :
	if arena == null or arena.growth == null:
		return
	if net_game != null and Net.tells() and net_game.nuke != null:
		net_game.nuke.ev_ring(at, radius, 0.0)
	if not arena.growth.on_log.is_valid():
		arena.growth.on_log = _on_log
	var tp: = _prof_begin()
	var dirty: = PackedInt32Array()
	var opened: Array = []
	for tree in arena.growth.blast(at, radius, TerrainProps.TREE_POWER + 0.01, false, false):
		if int(tree.box) >= 0:
			dirty.append(int(tree.box))
		var cleared: Rect2 = tree.rect
		if cleared.size.x > 0.0:
			opened.append(cleared)
	if not dirty.is_empty():
		_queue_geometry_spread(dirty, opened)
	_prof_end(&"nuke_trees", tp)






func nuke_house(i: int, warn: float) -> void :
	if Net.puppet() or arena == null or i < 0 or i >= arena.frames.size():
		return
	var fr: BuildingFrame = arena.frames[i]
	if fr == null or fr.state == BuildingFrame.State.FALLEN:
		return
	if fr.state == BuildingFrame.State.FAILING:
		fr.hasten(warn)
		nuke_doom_house(i)
		return
	if fr.fail_from_ram(arena.boxes, warn):
		_condemn_building(i)
	nuke_doom_house(i)






func nuke_doom_house(i: int) -> void :
	if arena == null or i < 0 or i >= arena.frames.size():
		return
	var fr: BuildingFrame = arena.frames[i]
	if fr != null and fr.state != BuildingFrame.State.FALLEN:
		fr.last = 0.0






func nuke_field(at: Vector3, r0: float, r1: float, when : Callable) -> void :
	var field: DestructionField = arena.skin.destruction\
	if arena != null and arena.skin != null else null
	if field == null:
		return
	var tp: = _prof_begin()
	field.damage_ring(at, r0, r1, 1.0, when , 1.0)
	_field_dirty = true
	_prof_end(&"nuke_field", tp)





func _tick_nuke_zoom() -> void :
	if NukeStrike.any_live():
		return

	if _zoom_to > zoom_max():
		_zoom_to = zoom_max()
	if not _nuke_cam_back or _cam_pivot == null or arena == null:
		return
	var lim: = arena.half + 6.0
	var p: = _cam_pivot.position
	var inside: = Vector3(clampf(p.x, - lim, lim), p.y, clampf(p.z, - lim, lim))
	if p.distance_squared_to(inside) > 0.01:
		_cam_pivot.position = p.lerp(inside, 1.0 - exp(-2.0 * get_process_delta_time()))
	else:
		_nuke_cam_back = false






func _nuke_test() -> void :
	if arena == null:
		return

	if _nuketest_mode == "joiner":
		_nuke_test_joiner()
		return
	if Net.role == Net.Role.HOST and net_game != null:
		if not net_game.is_live():
			_nuketest_wait = 0.0
			return
		_nuketest_wait += get_process_delta_time()
		if _nuketest_wait < 4.0:
			return
	_nuketest = false
	var at: = Vector3.ZERO
	if _nuketest_mode == "far":
		at = _inward(0) * 120.0
	elif _nuketest_mode == "near":
		at = camera_focus()
	at.y = 0.0
	var ok: = call_nuke(0, at)
	print("[nuketest] %s at (%.0f, %.0f)" % ["called" if ok else "REFUSED", at.x, at.z])








func _nuke_test_joiner() -> void :
	if Net.role == Net.Role.HOST:
		if net_game == null or not net_game.is_live() or supply == null:
			_nuketest_wait = 0.0
			return
		_nuketest_wait += get_process_delta_time()
		if _nuketest_wait < 4.0:
			return
		_nuketest = false
		var them: = 1 if int(cfg.teams) > 1 else 0
		supply.stock_nuke(them)
		print("[nuketest] host: one stocked for the joiner's side, team %d" % them)
	elif Net.puppet():
		if command == null or command.nukes_ready() <= 0:
			return
		_nuketest = false
		var at: = _inward(command.team) * 90.0
		at.y = 0.0
		command._commit_nuke(at, view_up())
		print("[nuketest] joiner: its card READY, called at (%.0f, %.0f) for team %d" % [at.x, at.z, 
			command.team])



func inward_of(team: int) -> Vector3:
	return _inward(team)






func enemy_home(team: int) -> Vector3:
	if cfg == null or int(cfg.teams) <= 2 or not three_sides:
		return _home(1 - team if team == 0 or team == 1 else 0)
	var here: = _home(team)
	var best: = Vector3.ZERO
	var best_d: = INF
	for t in cfg.teams:
		if t == team or ThreeSides.is_out(t):
			continue
		var h: = _home(t)
		var d: = Vector2(h.x - here.x, h.z - here.z).length()
		if d < best_d:
			best_d = d
			best = h
	return best









func _sky_top() -> float:
	var top: = 0.0
	for b in bombers:
		if is_instance_valid(b) and b.live:
			top = maxf(top, b.global_position.y + Bomber.SKY_TOP)
	for v in vehicles:


		if not is_instance_valid(v) or v.heli == null or v.global_position.y < 0.5:
			continue
		top = maxf(top, v.global_position.y + v.heli.sky_top)


	if _explosions != null:
		top = maxf(top, _explosions.sky_top())


	top = maxf(top, SmokeRibbon.sky_top())


	top = maxf(top, NUKE_MISSILE.sky_top())

	if royale != null and royale.drop != null:
		top = maxf(top, royale.drop.sky_top())
	if hunt != null and hunt.drop != null:
		top = maxf(top, hunt.drop.sky_top())

	if SupplyDrops.i != null and is_instance_valid(SupplyDrops.i) and SupplyDrops.i.drop != null:
		top = maxf(top, SupplyDrops.i.sky_top())

	if BaseAirdrop.i != null and is_instance_valid(BaseAirdrop.i):
		top = maxf(top, BaseAirdrop.i.sky_top())

	if ParaDrop.i != null and is_instance_valid(ParaDrop.i):
		top = maxf(top, ParaDrop.i.sky_top())




	if arena != null:
		top = maxf(top, arena.block_top)
	return top










func _tick_sky_keep(delta: float) -> void :
	if _no_sky_keep:
		return
	var top: = _sky_top()
	var need: = -1000000000.0
	if top > 0.0:
		need = top / maxf(_pitch_s, 0.08) + SKY_MARGIN - NEAR_KEEP
	if need > _sky_want or need < _sky_want - SKY_STEP * 1.5:
		_sky_want = maxf(ceilf(need / SKY_STEP) * SKY_STEP, 0.0)
	if is_equal_approx(_sky_want, _sky_keep):
		return
	_sky_keep = move_toward(_sky_keep, _sky_want, delta * SKY_RATE)
	if camera != null and _cam_pivot != null:
		_apply_camera()


func sky_keep() -> float:
	return _sky_keep






func view_up() -> Vector3:
	return Vector3(0.0, 0.0, -1.0).rotated(Vector3.UP, deg_to_rad(_cam_yaw))







func kick_camera(at: Vector3, power: float) -> void :
	if camera == null or _no_cam_kick:
		return
	_cam_jolt.kick(power, Vector3(at.x, 0.0, at.z).distance_to(camera_focus()))


func _tick_camera_kick(delta: float) -> void :
	if camera == null:
		return

	var off: = _rumble_offset(delta)
	if _cam_jolt.on:
		off += _cam_jolt.tick(delta)
	if camera.h_offset != off.x or camera.v_offset != off.y:
		camera.h_offset = off.x
		camera.v_offset = off.y









func _airstrike_test() -> void :
	if arena == null:
		return



	if Net.role == Net.Role.HOST and net_game != null:
		if not net_game.is_live():
			_airstrike_net_wait = 0.0
			return
		_airstrike_net_wait += get_process_delta_time()
		if _airstrike_net_wait < 4.0:
			return
	_airstriketest = false
	var half: float = arena.half
	var inward: = _inward(1)



	var up: = view_up()
	var centre: = _home(1) + inward * 60.0
	var from: = centre - up * 120.0
	var to: = centre + up * 120.0
	if _airstriketest_mode == "short":


		var lane: Array = CommandLayer.lane_up_screen(centre, centre, up)
		from = lane[0]
		to = lane[1]
	if _airstriketest_mode == "lane":



		if supply != null:
			supply.stock_strike(0, 1)
		if command != null and command.has_method("stage_strike_lane"):
			command.stage_strike_lane(from, to)
		_end_intro()
		_airstrike_lane = [from, to]
		_airstrike_watch = true
		print("[airstrike] lane staged %v -> %v, stock=%d" % [from, to, 
			supply.strikes_ready(0) if supply != null else -1])
		return
	_end_intro()
	var b: = spawn_bomber(0, from, to, 4242)
	if b == null:
		print("[airstrike] disabled (--noairstrike)")
		return
	if _airstriketest_mode == "left":
		b.bank_side = -1
	elif _airstriketest_mode == "right":
		b.bank_side = 1




	if _airstriketest_mode == "down" or _airstriketest_mode == "downwing":


		_bomber_down_at = Vector3.ZERO
		if _airstriketest_mode == "downwing":
			b.set_meta(&"wing_off", true)
	elif _airstriketest_mode == "sam" or _airstriketest_mode == "tech":
		var side: = Vector3( - up.z, 0.0, up.x)
		var aa: = Vehicle.new()
		aa.name = "TestAA"
		add_child(aa)
		aa.setup(self, Vehicle.Kind.SAM if _airstriketest_mode == "sam" else Vehicle.Kind.TECHNICAL, 
			1, centre + side * 40.0 + up * 40.0, - up)
		aa.player = true
		vehicles.append(aa)
		print("[airstrike] %s for team 1 at %v" % [aa.name, aa.global_position])
	_airstrike_watch = true
	_airstrike_t = 0.0
	_airstrike_impacts.clear()
	look_at_ground(centre)
	_apply_camera()
	print("[airstrike] staged: half=%.0f lane %v -> %v, aircraft at %v, first bomb lands in %.1f s, banks %s" % [
		half, from, to, b.global_position, b.time_to_target(), 
		"left" if b.bank_side < 0 else "right"])


func _tick_airstrike_watch(delta: float) -> void :
	_airstrike_t += delta

	if not _airstrike_lane.is_empty():
		if not _zoom_set and not is_equal_approx(_cam_zoom, 90.0):
			_cam_zoom = 90.0
			_zoom_to = 90.0
			_apply_camera()
		look_at_ground(((_airstrike_lane[0] as Vector3) + (_airstrike_lane[1] as Vector3)) * 0.5)
		return




	if not _zoom_set and not is_equal_approx(_cam_zoom, 120.0):
		_cam_zoom = 120.0
		_zoom_to = 120.0
		_apply_camera()
	if _bomber_down_at != Vector3.INF:
		for b in bombers:
			if is_instance_valid(b) and (b as Bomber).air_alive() and Vector2(
					b.global_position.x - _bomber_down_at.x, b.global_position.z
					- _bomber_down_at.z).length() < BOMBER_DOWN_SHORT:
				_bomber_down_at = Vector3.INF
				(b as Bomber).take_warhead((b as Bomber).hp + 60.0, 
					(b as Bomber).global_transform * Vector3(16.0, 0.0, -2.0), null)
				print("[airstrike] t=%.1f %s shot down by the harness at %v" % [_airstrike_t, 
					b.name, b.global_position])
	for b in bombers:
		if not is_instance_valid(b):
			continue


		if b.state == Bomber.State.APPROACH or b.state == Bomber.State.DROPPING\
		or b.state == Bomber.State.FALLING or _airstriketest_mode == "follow":



			var ahead: = - camera.global_basis.z if camera != null else Vector3.FORWARD
			ahead.y = 0.0
			ahead = ahead.normalized() if ahead.length_squared() > 0.01 else Vector3.FORWARD
			look_at_ground(Vector3(b.global_position.x, 0.0, b.global_position.z)
				+ ahead * (b.global_position.y * _pitch_c / maxf(_pitch_s, 0.01)))
		else:
			look_at_ground((b.lane_from + b.lane_to) * 0.5)
		var key: = "%s_%d" % [b.name, b.state]
		if not has_meta(&"airstrike_said") or not (get_meta(&"airstrike_said") as Dictionary).has(key):
			var said: Dictionary = get_meta(&"airstrike_said") if has_meta(&"airstrike_said") else {}
			said[key] = true
			set_meta(&"airstrike_said", said)
			print("[airstrike] t=%.1f %s state=%s at %v" % [_airstrike_t, b.name, 
				Bomber.State.keys()[b.state], b.global_position])


func _airstrike_report(b: Bomber) -> void :
	var aims: = Bomber.lane_points(b.lane_from, b.lane_to, _inward(b.team))
	var worst: = 0.0
	var total: = 0.0
	for at in _airstrike_impacts:
		var best: = INF
		for a in aims:
			best = minf(best, Vector3(at.x, 0.0, at.z).distance_to(a))
		worst = maxf(worst, best)
		total += best
	var n: = _airstrike_impacts.size()
	print("[airstrike] done t=%.1f released=%d impacts=%d mean_off=%.1f max_off=%.1f banked=%s exit=%v hp=%.0f/%.0f fires=%d %s" % [
		_airstrike_t, b._next_bomb, n, total / maxf(float(n), 1.0), worst, 
		"left" if b.bank_side < 0 else "right", b.global_position, b.hp, b.hp_max, 
		b._burning(), "DOWN" if b.dead else "home"])
	_airstrike_watch = false















const SKYTEST_STRIKE_AT: = 14.0

func _sky_test() -> void :
	if arena == null:
		return
	_skytest = false
	_end_intro()
	var up: = view_up()
	var side: = Vector3( - up.z, 0.0, up.x)
	var at: = Vector3.ZERO
	if not _zoom_set:
		_cam_zoom = 30.0
		_zoom_to = 30.0
	_skytest_at = at
	look_at_ground(_sky_test_pivot(at))
	_apply_camera()
	var pad: = at - up * 90.0 + side * 30.0
	var h: = spawn_helicopter(0, pad)
	if h != null and h.heli != null:
		h.player = true
		h.heli._look_t = 1000000000.0
		h.heli.target_hull = null
		h.heli.target_man = null
		h.heli.order_to(at)
	_skytest_t = 0.0
	print("[skytest] zoom=%.0f hind from %v to hover at %v, held a quarter up the frame; strike at %.0f s up the screen %v" % [
		_cam_zoom, pad, at, SKYTEST_STRIKE_AT, up])







func _sky_test_pivot(ground: Vector3) -> Vector3:
	var r: = (_cam_zoom * 0.25 + Helicopter.CRUISE_ALT * _pitch_c) / maxf(_pitch_s, 0.08)
	return Vector3(ground.x, 0.0, ground.z) + view_up() * r


func _tick_sky_test(delta: float) -> void :
	_skytest_t += delta
	var hind: Vehicle = null
	for v in vehicles:
		if v.heli != null and v.team == 0 and not v.dead:
			hind = v
			break



	var ground: = _skytest_at
	if hind != null and hind.global_position.y > 5.0:
		ground = Vector3(hind.global_position.x, 0.0, hind.global_position.z)
	look_at_ground(_sky_test_pivot(ground))
	if _skytest_t >= SKYTEST_STRIKE_AT and bombers.is_empty() and not has_meta(&"skytest_called"):
		set_meta(&"skytest_called", true)
		var up: = view_up()
		var side: = Vector3( - up.z, 0.0, up.x)
		var b: = spawn_bomber(0, ground + side * 10.0 + up * 130.0, ground + side * 10.0 + up * 270.0, 4242)
		if b != null:
			print("[skytest] t=%.1f strike called: aircraft at %v, over the frame in %.1f s" % [
				_skytest_t, b.global_position, up.dot(ground - b.global_position) / Bomber.SPEED])
	if fmod(_skytest_t, 1.0) < delta:
		var hind_at: = hind.global_position if hind != null else Vector3.INF
		var hind_px: = camera.unproject_position(hind_at) if hind != null else Vector2.INF
		var vs: = get_viewport().get_visible_rect().size
		print("[skytest] t=%.0f keep=%.0f want=%.0f top=%.1f near=%.1f dist=%.1f hind=%v px=%v of %v" % [
			_skytest_t, _sky_keep, _sky_want, _sky_top(), camera.near, _cam_dist(), 
			hind_at, hind_px, vs])


func _spawn_squad(team: int, index: int, from: = Vector3.INF, 
		kinds: Array = [], records: Array = []) -> Squad:




	var pairs: Array = []
	if kinds.has(SoldierClass.Kind.SNIPER) or kinds.has(SoldierClass.Kind.SPOTTER):
		kinds = kinds.duplicate()
		records = records.duplicate()
		pairs = _recon_out(kinds, records)
	var st: = _spawn_squad_begin(team, index, from, kinds, records)
	for i in int(st.men):
		_spawn_squad_man(st, i)
	var made: = _spawn_squad_end(st)
	for p in pairs:
		var r: = _spawn_squad(team, squads.size(), from, p[0], p[1])
		if r != null and made != null:
			r.player = made.player
	return made






func _recon_out(kinds: Array, records: Array) -> Array:
	var at: Array = []
	for i in kinds.size():
		if SoldierClass.is_recon(int(kinds[i])):
			at.append(i)
	if at.is_empty() or (at.size() == kinds.size() and kinds.size() <= 2):
		return []
	var snipers: Array = []
	var spotters: Array = []
	for i in range(at.size() - 1, -1, -1):
		var j: int = at[i]
		var rec = records[j] if j < records.size() else null
		if int(kinds[j]) == SoldierClass.Kind.SNIPER:
			snipers.push_front([kinds[j], rec])
		else:
			spotters.push_front([kinds[j], rec])
		kinds.remove_at(j)
		if j < records.size():
			records.remove_at(j)
	var out: Array = []
	while not snipers.is_empty() or not spotters.is_empty():
		var k: Array = []
		var r: Array = []
		for side in [snipers, spotters]:
			if not side.is_empty():
				var e: Array = side.pop_front()
				k.append(e[0])
				r.append(e[1])
		if not r.any( func(x): return x != null):
			r = []
		out.append([k, r])

	if kinds.is_empty() and not out.is_empty():
		var first: Array = out.pop_front()
		kinds.append_array(first[0])
		records.append_array(first[1])
	return out






func _spawn_squad_begin(team: int, index: int, from: = Vector3.INF, 
		kinds: Array = [], records: Array = []) -> Dictionary:
	var sq: = Squad.new()
	sq.name = "%s_Squad%d" % [TEAM_NAME[team], index]
	sq.team = team
	sq.game = self
	add_child(sq)
	squads.append(sq)

	var home: = _home(team) if from == Vector3.INF else from
	sq.objective = default_objective(team, home)
	var inward: = _inward(team) if from == Vector3.INF\
	else ( - Vector3(home.x, 0.0, home.z)).normalized()
	var side: = Vector3( - inward.z, 0.0, inward.x)




	var of_squads: int = maxi(cfg.squads_per_team, 1)
	var lane: = (float(index % of_squads) - (of_squads - 1) * 0.5) * 6.5
	var men: int = kinds.size() if not kinds.is_empty() else cfg.units_per_squad
	men = maxi(men, 1)
	var boss: = randi() % men
	return {"sq": sq, "team": team, "index": index, "kinds": kinds, "home": home, 
		"inward": inward, "side": side, "lane": lane, "men": men, "boss": boss, 
		"records": records}


func _spawn_squad_man(st: Dictionary, i: int) -> void :
	var sq: Squad = st.sq
	var team: int = st.team
	var kinds: Array = st.kinds
	var men: int = st.men
	var lateral: = lerpf(-3.0, 3.0, float(i) / float(maxi(men - 1, 1)))
	var p: Vector3 = st.home + st.side * (float(st.lane) + lateral)\
	+ st.inward * randf_range(0.0, 1.8)



	var kind: int = rts_class(kinds[i] if not kinds.is_empty()\
	else SoldierClass.SQUAD_TEMPLATE[i % SoldierClass.SQUAD_TEMPLATE.size()])

	var was_sf: = SpecialForces.making
	if bool(st.get("sf", false)):
		SpecialForces.making = true
	var s: = _make_soldier(team, "%s_%d%d" % [TEAM_NAME[team], int(st.index), i], p, st.inward, 
		SoldierClass.make(kind), i == int(st.boss))
	SpecialForces.making = was_sf


	var records: Array = st.records
	if i < records.size() and records[i] != null: s.record = records[i]
	var brain: = _attach_brain(s, sq)
	if i == int(st.boss):
		sq.leader = brain


func _spawn_squad_end(st: Dictionary) -> Squad:


	var kinds: Array = st.kinds
	if not kinds.is_empty() and kinds.all( func(k): return SoldierClass.is_recon(int(k))):
		(st.sq as Squad).set_meta(&"recon", true)
	_pair_mortars(int(st.team))
	return st.sq























func _pair_mortars(team: int) -> void :
	var ones: Array[Soldier] = []
	var twos: Array[Soldier] = []
	for s: Soldier in soldiers:
		if s.team != team or s.dead or s.mortar_team != null:
			continue
		if s.cls.kind == SoldierClass.Kind.MORTAR:
			ones.append(s)
		elif s.cls.kind == SoldierClass.Kind.MORTAR_AMMO:
			twos.append(s)
	for a: Soldier in ones:
		var best: Soldier = null
		var best_d: = INF
		for b: Soldier in twos:
			if b.mortar_team != null:
				continue
			var d: float = a.global_position.distance_squared_to(b.global_position)
			if d < best_d:
				best_d = d
				best = b
		if best == null:




			continue
		var t: = MortarTeam.new()
		a.add_child(t)
		t.init(a, best, a.brain as SoldierBrain, best.brain as SoldierBrain, self)



		a.mortar_team = t
		best.mortar_team = t
		mortars.append(t)


	ATGM_TEAM.pair(self, team)

	RECON_TEAM.pair(self, team)










func _print_trench_status() -> void :
	var inside: = 0
	var exposed: = 0
	for s in soldiers:
		if s.team != 0 or s.dead or s.downed:
			continue
		if not trench.contains_point(s.global_position):
			continue
		inside += 1
		var space: = s.get_world_3d().direct_space_state
		for e in soldiers:
			if e.team == 0 or e.dead or e.downed:
				continue
			var q: = PhysicsRayQueryParameters3D.create(
				e.eye_position(), s.eye_position(), Soldier.LAYER_WORLD)
			q.collide_with_areas = false
			if space.intersect_ray(q).is_empty():
				exposed += 1
				break
	var kinds: = {}
	var far: = 0.0
	for s in soldiers:
		if s.team != 0 or s.dead:
			continue
		var br: SoldierBrain = s.brain
		var k: String = "none" if br.cp == null else ["HIGH", "LOW", "TRENCH"][br.cp.kind]
		kinds[k] = int(kinds.get(k, 0)) + 1
		var d: = 1000000000.0
		for tc: Vector2i in trench.cells:
			d = minf(d, s.global_position.distance_to(trench.centre_of(tc)))
		far = maxf(far, d)
	print("[trenches]   slots held %s, furthest man %.1f m from the line" % [kinds, far])
	if not trench.works.is_empty():
		var hands: = 0
		var swung: = 0
		var work: = 0.0
		for c: Vector2i in trench.works:
			hands += (trench.works[c].crew as Array).size()
			work += trench.works[c].done
		for s2 in soldiers:
			if s2.digging:
				swung += 1
		print("[trenches]   works %d staked, %d allocated, %d with spades in, %.0f%% mean"
			%[trench.works.size(), hands, swung, 
				work / float(trench.works.size()) * 100.0])





	print("[trenches] %s wave=%d t=%.0f  cells=%d slots=%d  in=%d/%d exposed=%d breach=%.0f%% ride=%d/%d"
		%[TrenchMode.PHASE_NAME[trench_mode.phase], trench_mode.wave, 
			trench_mode.time_left(), trench.cells.size(), trench.slots.size(), 
			inside, _standing(0), exposed, trench_mode.breach_fraction() * 100.0, 
			trench_mode.riding(), trench_mode.mounted])














func _seed_trench_fight() -> void :
	if trench == null or trench.cells.is_empty():
		return
	var men: Array = []
	for s in soldiers:
		if s.team == 0 or s.dead or s.downed:
			continue
		men.append(s)
	if men.is_empty():
		return


	var mid: = Vector3.ZERO
	var n: = 0
	for s in soldiers:
		if s.team == 0 and not s.dead:
			mid += s.global_position
			n += 1
	if n > 0:
		mid /= float(n)



	var ranked: Array = []
	for c: Vector2i in trench.cells:
		ranked.append([trench.centre_of(c).distance_to(mid), c])
	ranked.sort_custom( func(a, b): return a[0] > b[0])
	var cells: Array = []
	for r in ranked:
		cells.append(r[1])

	for i in men.size():
		var c: Vector2i = cells[mini(i / 2, cells.size() - 1)]
		var w: Vector3 = trench.centre_of(c)
		var jitter: = Vector3(randf_range(-0.5, 0.5), 0.0, randf_range(-0.5, 0.5))
		var man: Soldier = men[i]
		man.halt()
		cover.release_all_for(man)
		if man.brain != null:
			man.brain.cp = null
		man.global_position = Vector3(w.x, - TrenchNet.DEPTH + 0.05, w.z) + jitter


	for sq in squads:
		if sq.team == 0:
			continue
		sq.cmd = Squad.Cmd.ASSAULT
		sq.cmd_at = trench.centre_of(cells[cells.size() / 2])
		sq.objective = sq.cmd_at
	print("[trenchfight] %d attackers put in the channel over %d bays"
		%[men.size(), cells.size()])






func _dig_test_pattern() -> void :
	var c: = trench.cell_of(trench_mode.objective if trench_mode != null else Vector3.ZERO)




	for i in range(-6, 7):
		trench.place(Vector2i(c.x + i, c.y - 3))
	for j in range(-2, 1):
		trench.place(Vector2i(c.x - 6, c.y - 3 + j))
		trench.place(Vector2i(c.x + 6, c.y - 3 + j))






	for k in [-6, 0, 6]:
		trench.place_netting(Vector2i(c.x + k, c.y - 3))
	for i in range(-8, 9):
		if absi(i) > 2:
			trench.place_wire(Vector2i(c.x + i, c.y - 6))
	for i in range(-2, 3):
		for j in range(-7, -5):
			trench.place_mine(Vector2i(c.x + i, c.y + j))

	trench.rebuild()
	rebuild_terrain()



	var at: = trench.centre_of(Vector2i(c.x, c.y - 3))
	for sq in squads:
		if sq.team == 0:
			sq.cmd = Squad.Cmd.HOLD
			sq.cmd_at = at
	var walk: = 0
	for tc: Vector2i in trench.cells:
		if not map.is_solid_world(trench.centre_of(tc)):
			walk += 1
	var reach: = 0
	var from: = squads[0].centre() if not squads.is_empty() else Vector3.ZERO

















	var stuck: Array[String] = []
	for p: CoverPoint in trench.slots:
		if not map.find_path(from, p.position).is_empty():
			reach += 1
		elif stuck.size() < 6:
			stuck.append(str(trench.cell_of(p.position)))
	print("[trenches] dug %d cells -> %d slots, access any lip, %d net, %d wire, %d mines"
		%[trench.cells.size(), trench.slots.size(), 
			trench.netting.size(), trench.wire.size(), trench.mines.size()]
		+ " | walkable %d/%d, reachable slots %d/%d" % [walk, trench.cells.size(), 
			reach, trench.slots.size()]
		+ ("" if stuck.is_empty() else "\n[trenches] unreachable: %s"
			%", ".join(stuck)))









func _stake_test_pattern() -> void :
	var c: = trench.cell_of(trench_mode.objective if trench_mode != null else Vector3.ZERO)
	var n: = 0
	for i in range(-6, 7):
		if trench.plan(Vector2i(c.x + i, c.y - 3)):
			n += 1
	for j in range(-2, 1):
		if trench.plan(Vector2i(c.x - 6, c.y - 3 + j)):
			n += 1
		if trench.plan(Vector2i(c.x + 6, c.y - 3 + j)):
			n += 1




	print("[trenches] staked %d sections, %d men on the field, %.0f s of build left"
		%[n, _standing(0), trench_mode.time_left() if trench_mode != null else 0.0])


func _make_soldier(team: int, id: String, at: Vector3, facing: Vector3, 
		in_class: SoldierClass = null, leader: = false) -> Soldier:



	if in_class != null and in_class.kind == SoldierClass.Kind.DRONE\
	and cfg != null and not cfg.drones:
		in_class = SoldierClass.make(SoldierClass.Kind.RIFLEMAN)
	var s: = Soldier.new()
	s.name = id
	s.is_leader = leader



	s.look = Faction.deal_look(faction_of(team), in_class != null and in_class.plain_kit, 
		in_class != null and SoldierClass.is_recon(in_class.kind))
	if royale != null:
		s.look = royale.look_for(team, s.look)




	if (Game.winter or Game.grass) and not SpecialForces.making:
		s.winter_kit = Faction.deal_winter(faction_of(team), s.look, 
			in_class != null and in_class.plain_kit)
	add_child(s)
	s.setup(model_for(team, s.look), anims_for(team, s.look), team, self, in_class)




	if SupplyNet.ordering_force > 0:
		s.force = SupplyNet.ordering_force









	if not leader:
		var n: int = _smoke_tally.get(team, 0)
		_smoke_tally[team] = n + 1

		if SoldierClass.kit_on or n % SMOKE_EVERY == 0:
			s.smokes = 1
	elif not (in_class != null and in_class.plain_kit):





		s.smokes = 1

	s.smokes_issued = s.smokes
	s.global_position = _free_spot(at)
	s.look_at_from_position(s.global_position, s.global_position + facing, Vector3.UP)


	if tunnels != null and TunnelNet.under_deck(s.global_position):
		s.set_below(true)
	s.reset_physics_interpolation()
	s.desired_facing = facing
	s.died.connect(_on_soldier_died)
	soldiers.append(s)





	if s.cls != null and s.cls.crates > 0:
		give_crate(s)

	var lbl: = Label3D.new()
	lbl.name = "Tag"
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.font_size = 44
	lbl.outline_size = 14
	lbl.pixel_size = 0.0032
	lbl.position = Vector3(0, 2.25, 0)
	lbl.visible = debug_view
	s.add_child(lbl)
	_labels.append(lbl)
	return s


func _attach_brain(s: Soldier, sq: Squad) -> SoldierBrain:
	var brain: = SoldierBrain.new()
	brain.name = "Brain"
	s.add_child(brain)
	brain.init(s, sq, cover, map, self)



	Veterancy.enlist(self, s, brain)
	sq.members.append(brain)



	if s.below and brain.has_method("set_below"):
		brain.set_below(true)



	if s.cls.kind == SoldierClass.Kind.DRONE:
		var op: = DroneOperator.new()
		s.add_child(op)
		op.init(s, brain, self)
		s.drone_op = op
	return brain




















var _engage: = 0.0

var _no_flash_shadow: = false


var no_rotor_bed: = false

var no_jet_bed: = false

var _no_cam_kick: = false


var radio_chirp: = false








var old_gun_sounds: = false
var sound_delay: = true
var gun_cracks: = true
var zoom_audio: = true
var gunfire_log: = false
var crack_test: = false
var gun_pitch: = true




var far_crack: = true
var far_shots: = true
var far_delay: = true



var far_db: = 0.0
var land_even: = true





var old_booms: = false
var boom_test: = false
var master_limiter: = true



var old_drone_sound: = false
var boom_test_drone: = false

var _no_sun_shadow: = false

var _no_hdr: = false


func _home(team: int) -> Vector3:





	if _menu_backdrop and cfg.mode == MatchConfig.Mode.SKIRMISH\
	and arena != null and arena.plan != null\
	and not arena.plan.towns.is_empty():
		var tc: Vector3 = arena.plan.towns[0]
		var r: float = arena.plan.radius[0] if not arena.plan.radius.is_empty() else 20.0
		var d: float = minf(r + 10.0, arena.half - 6.0)
		var off: = Vector3(d, 0.0, 0.0)
		return Vector3(tc.x, 0.0, tc.z) + ( - off if team == 0 else off)








	if team == 0 and cfg.mode == MatchConfig.Mode.SIEGE and trench_mode != null:
		return trench_mode.objective


	if survival != null:
		return survival.home_of(team)
	if royale != null:
		return royale.home_of(team)
	if hunt != null:
		return hunt.home_of(team)
	var h: Vector3 = arena.spawns[team % arena.spawns.size()]
	return h * _engage if _engage > 0.0 else h



func _inward(team: int) -> Vector3:
	var d: = - _home(team)
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.01 else Vector3.FORWARD




func _free_spot(p: Vector3) -> Vector3:



	if tunnels != null and TunnelNet.under_deck(p):
		var q: Vector3 = tunnels.nearest_channel_point(p, 0.4)
		return Vector3(q.x, TunnelNet.FLOOR + 0.15, q.z)
	var c: = map.nearest_free(p)
	var w: = map.fine_to_world(c.x, c.y)

	if Terraces.on:
		return Vector3(w.x, 0.15 + Terraces.y_at(w), w.z)
	return Vector3(w.x, 0.15, w.z)





func default_objective(team: int, from: Vector3) -> Vector3:

	if hunt != null:
		return hunt.objective_for(team, from)
	if operation != null:
		return operation.objective_for(team, from)
	if conquest != null:
		return conquest.objective_for(team, from)
	var c: = Vector3.ZERO
	var n: = 0
	for t in cfg.teams:
		if t == team:
			continue
		c += _home(t)
		n += 1
	return c / maxf(float(n), 1.0)





const OPENING_WALK: = 34.0

const OPENING_LANE: = 16.0


static var opening_hold: = not UserArgs.args.has("--noopenhold")












func _opening_stand(team: int, lane: = 0) -> Vector3:

	var beside: Vector3 = START_BASE.stand(self, team, lane)
	if beside != Vector3.INF:
		return beside
	var home: = _home(team)
	var ahead: = default_objective(team, home) - home
	ahead.y = 0.0
	if ahead.length_squared() < 1.0:
		return home
	var fwd: = ahead.normalized()

	var across: = Vector3( - fwd.z, 0.0, fwd.x)
	return home + fwd * OPENING_WALK + across * (OPENING_LANE * float(lane))









static var dig_on_on: bool = not UserArgs.args.has("--olddigon")


func _on_work_finished(cell: Vector2i, meta: Dictionary) -> void :












	if trench != null:
		var w: = trench.centre_of(cell)
		var foot: = Rect2()
		var fid: int = meta.get("fob", 0)
		var sid: int = meta.get("facility", 0)
		if fid != 0 and Fob.fix_on():
			var built_base = instance_from_id(fid)
			if built_base != null and is_instance_valid(built_base) and built_base is Fob:


				foot = (built_base as Fob).traffic_rect().grow(Fob.ISSUE_OUT + 1.0)
		elif sid != 0 and Fob.fix_on():

			var shed = instance_from_id(sid)
			if shed != null and is_instance_valid(shed) and shed is Facility:
				var h: float = float(Facility.PAD[(shed as Facility).kind]) * 0.5 + 3.0
				var sc: Vector3 = (shed as Facility).global_position
				foot = Rect2(sc.x - h, sc.z - h, h * 2.0, h * 2.0)
		for s: Soldier in soldiers:
			var br = s.brain
			if br == null or not br.build_ordered:
				continue
			var o: Vector3 = br.order_at
			var on_cell: = Vector2(o.x - w.x, o.z - w.z).length_squared() < 0.25
			if foot.size.x > 0.0 and (on_cell or foot.has_point(Vector2(o.x, o.z))):
				br.clear_order()
			elif on_cell:




				var nxt: Vector3 = trench.next_work(int(s.team), w, SoldierBrain.BUILD_FOLLOW)\
				if dig_on_on else Vector3.INF
				if nxt != Vector3.INF:
					br.follow_build(nxt, SoldierBrain.BUILD_ORDER_RADIUS)
				else:
					br.build_ordered = false

	var bkid: int = meta.get("bunker", 0)
	if bkid != 0:
		var bko = instance_from_id(bkid)
		if bko != null and is_instance_valid(bko) and bko.has_method("on_cell_built"):
			bko.on_cell_built(cell)
		return


	var tid: int = meta.get("tower", 0)
	if tid != 0:
		var tw = instance_from_id(tid)
		if tw != null and is_instance_valid(tw) and tw is Tower:
			(tw as Tower).on_cell_built(cell)
		return


	var pid: int = meta.get("pit", 0)
	if pid != 0:
		var p = instance_from_id(pid)
		if p != null and is_instance_valid(p) and p is TankPit:
			(p as TankPit).on_cell_built(cell)
		return
	var id: int = meta.get("fob", 0)
	if id == 0 and not meta.has("facility"):
		return
	var f = instance_from_id(id)
	if f != null and is_instance_valid(f) and f is Fob:
		(f as Fob).on_cell_built(cell)
		return

	var fid: int = meta.get("facility", 0)
	if fid == 0:
		return
	var fac = instance_from_id(fid)
	if fac != null and is_instance_valid(fac) and fac is Facility:
		(fac as Facility).on_cell_built(cell)
















func build_tank_pit(at: Vector3, team: int, yaw: = INF) -> TankPit:
	var y: = TankPit.snap_yaw(yaw) if yaw != INF else TankPit._yaw_for(self, at, team)


	if NetWorks.outer(self):
		return NetWorks.root(self, build_tank_pit.bind(at, team, y), 
			[NetWorks.Ev.PIT, at, team, y, TankPit.mbt_for(team, self)]) as TankPit
	if trench == null or TankPit.placement_error(self, at, team, y) != "":
		return null
	var p: = TankPit.new()
	p.name = "TankPit"
	add_child(p)
	p.setup(self, team, at, y, TankPit.mbt_for(team, self))
	pits.append(p)
	_pit_reach_dirty = true
	return p







func build_tower(at: Vector3, team: int) -> Tower:

	if NetWorks.outer(self):
		return NetWorks.root(self, build_tower.bind(at, team), 
			[NetWorks.Ev.TOWER, at, team]) as Tower
	if trench == null or Tower.placement_error(self, at, team) != "":
		return null
	var t: = Tower.new()
	t.name = "Tower"
	add_child(t)
	t.setup(self, team, at)
	towers.append(t)
	return t




func tower_at(p: Vector3, team: = -1, built_only: = true) -> Tower:
	for t: Tower in towers:
		if not is_instance_valid(t) or t.fallen:
			continue
		if team >= 0 and t.team != team:
			continue
		if built_only and not t.built:
			continue
		if t.covers(p):
			return t
	return null




func storey_at(p: Vector3):
	if arena != null:
		var b = arena.building_at(p)
		if b != null:
			return b
	for t: Tower in towers:
		if is_instance_valid(t) and t.built and not t.fallen and t.contains(p):
			return t
	return null





func ladder_for(a: Vector3, b: Vector3) -> Dictionary:
	for t: Tower in towers:
		if not is_instance_valid(t):
			continue
		var leg: = t.ladder_leg(a, b)
		if not leg.is_empty():
			return leg

	if tunnels != null:
		return tunnels.ladder_for(a, b)
	return {}


func clear_towers() -> void :
	for t: Tower in towers:
		if is_instance_valid(t):
			t.release()
			t.queue_free()
	towers.clear()














var bunkers_owed: = false


func _place_point_bunkers() -> void :
	if arena == null or trench == null or not BUNKER_SCRIPT.enabled or not PointSites.look:
		return
	if arena.plan == null or not (arena.plan.farm is VillagePlan):
		return
	var ps: PointSites = (arena.plan.farm as VillagePlan).point_sites
	if ps == null:
		return
	var laid: = 0
	var tried: = 0
	var t0: = Time.get_ticks_usec()

	CapturePoints.laying_own = true
	for s: PointSites.Site in ps.sites:
		for spot: PackedVector2Array in s.bunker_spots:
			var why: = ""
			var whys: = {}
			for q in spot:


				var near: = false
				for bk in bunkers:
					if is_instance_valid(bk) and (bk.centre as Vector3).distance_to(Vector3(q.x, 0.0, q.y)) < 8.0:
						near = true
				if near:
					continue
				var f: Dictionary = BUNKER_SCRIPT.fit(self, Vector3(q.x, 0.0, q.y), -1)
				tried += 1
				if not bool(f.get("ok", false)):
					why = String(f.get("why", ""))
					whys[why] = int(whys.get(why, 0)) + 1
					continue
				var b = build_bunker(f, -1)
				if b != null:
					b.finish_now()
					laid += 1
				why = ""
				break
			if why != "" and _log:
				print("[front] a strongpoint's bunker found no fit along its line (%s)" % str(whys))
	CapturePoints.laying_own = false
	if _log:
		print("[front] %d strongpoint bunkers (%d fits tried, %.1f ms)" % [laid, tried, 
			(Time.get_ticks_usec() - t0) / 1000.0])






func build_bunker(f: Dictionary, team: int) -> Node:
	if not bool(f.get("ok", false)) or trench == null:
		return null
	if NetWorks.outer(self):
		return NetWorks.root(self, build_bunker.bind(f, team), 
			[NetWorks.Ev.BUNKER, BUNKER_SCRIPT.pack(f), team])
	var b = BUNKER_SCRIPT.new()
	b.name = "Bunker"
	add_child(b)
	b.setup(self, team, f)
	bunkers.append(b)
	return b




func bunker_at(p: Vector3, team: = -1, built_only: = true, grow: = 0.5) -> Node:
	for b in bunkers:
		if not is_instance_valid(b) or b.fallen:
			continue

		if team >= 0 and int(b.team) != team and int(b.team) >= 0:
			continue
		if built_only and not b.built:
			continue
		if b.covers(p, grow):
			return b
	return null




func bunker_hit(a: Vector3, b: Vector3) -> Object:
	var dugs: = FobBunker.enabled and supply != null and not (supply.fobs.is_empty() and supply.posts.is_empty())
	if bunkers.is_empty() and not dugs:
		return null
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z)) - Vector2(4.0, 4.0)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z)) + Vector2(4.0, 4.0)
	var box: = Rect2(lo, hi - lo)
	for bk in bunkers:
		if not is_instance_valid(bk) or not bk.built or bk.fallen:
			continue
		if not box.intersects(bk.rect):
			continue
		if bk.roof_hit(a, b):
			return bk

	if dugs:

		for f in supply.dug_hosts():
			if not is_instance_valid(f) or f.dug == null or not f.dug.built or f.dug.fallen:
				continue
			if box.intersects(f.dug.rect) and f.dug.roof_hit(a, b):
				return f.dug
	return null



func roofed(feet: Vector3) -> bool:

	return trench != null and not trench.bunkers.is_empty() and trench.bunker_over(feet) != null


func clear_bunkers() -> void :
	for b in bunkers:
		if is_instance_valid(b):
			b.release()
			b.queue_free()
	bunkers.clear()



func _bunker_line() -> String:
	if bunkers.is_empty():
		return ""
	var up: = 0
	var down: = 0
	var under: = 0
	for b in bunkers:
		if not is_instance_valid(b):
			continue
		if b.fallen:
			down += 1
		elif b.built:
			up += 1
	if trench != null:
		for s in soldiers:
			if not s.dead and trench.bunker_over(s.global_position) != null:
				under += 1
	return " bunker=%d/%d down=%d under=%d" % [up, bunkers.size(), down, under]



func _tower_line() -> String:
	if towers.is_empty():
		return ""
	var done: = 0
	var up: = 0
	for t: Tower in towers:
		if not is_instance_valid(t):
			continue
		if t.built and not t.fallen:
			done += 1
			for s in soldiers:
				if not s.dead and s.global_position.y > t.upper_y - 0.9\
				and t.contains(s.global_position):
					up += 1
	return " tower=%d/%d up=%d" % [done, towers.size(), up]











func fortify_building(b, team: int) -> Fortification:

	if NetWorks.outer(self) and b != null and arena != null:
		return NetWorks.root(self, fortify_building.bind(b, team), 
			[NetWorks.Ev.FORT, arena.buildings.find(b), team]) as Fortification
	if b == null or b.fallen:
		return null
	for f: Fortification in forts:
		if is_instance_valid(f) and f.building == b:
			return f
	var f: = Fortification.new()
	f.name = "Fortification"
	add_child(f)
	f.setup(self, b, team)
	forts.append(f)
	return f









const FORT_TICK: = 0.1
var _fort_t: = 0.0

func _tick_forts(delta: float) -> void :
	if forts.is_empty():
		return
	_fort_t -= delta
	if _fort_t > 0.0:
		return
	var step: float = FORT_TICK + absf(_fort_t)
	_fort_t = FORT_TICK
	for i in range(forts.size() - 1, -1, -1):
		var f: Fortification = forts[i]
		if not is_instance_valid(f):
			forts.remove_at(i)
			continue
		if f.building == null or f.building.fallen:
			forts.remove_at(i)
			f.remove()
			continue
		f.advance(step)


func clear_forts() -> void :
	for f: Fortification in forts:
		if is_instance_valid(f):



			f.remove(false)
	forts.clear()




















func build_mg_nest(at: Vector3, team: int, facing: = Vector3.INF, 
		out: = Vector3.ZERO) -> MgNest:

	if NetWorks.outer(self):
		return NetWorks.root(self, build_mg_nest.bind(at, team, facing, out), 
			[NetWorks.Ev.NEST, at, team, facing, out]) as MgNest
	var to: = Vector3(0.0, 0.0, -1.0)
	if facing != Vector3.INF:
		to = facing
	elif arena != null and not arena.spawns.is_empty():
		to = at - arena.spawns[team % arena.spawns.size()]
	to.y = 0.0
	if to.length_squared() < 0.01:
		to = Vector3(0.0, 0.0, -1.0)
	var n: = MgNest.new()
	n.name = "MgNest"

	n.neutral = team < 0
	add_child(n)
	n.setup(self, team, at, to.normalized(), out)
	nests.append(n)
	if trench != null:
		trench.note_nest(trench.cell_of(at), n)









	if not MgNest.on_grid():
		rebuild_terrain_near(Rect2(at.x - 4.0, at.z - 4.0, 8.0, 8.0), false)
	return n







func nest_at(p: Vector3, team: = 0, reach: = 2.2) -> MgNest:
	var best: MgNest = null
	var best_d: = reach * reach
	for n: MgNest in nests:
		if not is_instance_valid(n) or n.team != team:
			continue
		var d: float = Vector2(n.global_position.x - p.x, 
			n.global_position.z - p.z).length_squared()
		if d < best_d:
			best_d = d
			best = n
	return best






func clear_nests() -> void :
	for n: MgNest in nests:
		if is_instance_valid(n):
			n.dismount()
			n.queue_free()
	nests.clear()







func pit_at(p: Vector3, team: = 0, built_only: = true) -> TankPit:
	for t: TankPit in pits:
		if not is_instance_valid(t) or t.team != team:
			continue
		if built_only and not t.built:
			continue
		if t.covers(p):
			return t
	return null









func pit_net_hit(a: Vector3, b: Vector3) -> TankPit:
	for t: TankPit in pits:
		if is_instance_valid(t) and t.net_hit(a, b):
			return t
	return null












var _pit_reach: = Rect2()
var _pit_reach_dirty: = true
var pit_berm_asks: = 0
var pit_berm_hits: = 0


func pit_berm_hit(a: Vector3, b: Vector3) -> Vector3:
	if pits.is_empty() or TankPit.old:
		return Vector3.INF

	if minf(a.y, b.y) > TankPit.BERM_H + 0.05:
		return Vector3.INF
	if _pit_reach_dirty:
		_pit_reach_dirty = false
		_pit_reach = Rect2()
		var first: = true
		for t: TankPit in pits:
			if not is_instance_valid(t) or not t.built or t.released:
				continue
			_pit_reach = t.berm_rect() if first else _pit_reach.merge(t.berm_rect())
			first = false
	if _pit_reach.size.x <= 0.0:
		return Vector3.INF
	var seg: = Rect2(minf(a.x, b.x), minf(a.z, b.z), absf(b.x - a.x), absf(b.z - a.z))
	if not seg.grow(0.05).intersects(_pit_reach):
		return Vector3.INF
	var pt: = _prof_begin()
	pit_berm_asks += 1
	var best: = Vector3.INF
	var best_d: = INF
	for t: TankPit in pits:
		if not is_instance_valid(t) or not t.built or t.released:
			continue
		if not seg.grow(0.05).intersects(t.berm_rect()):
			continue
		var h: = t.berm_hit(a, b)
		if h != Vector3.INF:
			var d: = a.distance_squared_to(h)
			if d < best_d:
				best_d = d
				best = h
	if best != Vector3.INF:
		pit_berm_hits += 1
	_prof_end(&"pit_berm", pt)
	return best






const PIT_HULL_PAD: = 2.0







func pit_hole_free(p: Vector3) -> Vector3:
	if pits.is_empty() or TankPit.old:
		return p
	var q: = Vector2(p.x, p.z)
	for t: TankPit in pits:
		if not is_instance_valid(t) or not t.built or t.released:
			continue
		var r: = t.carve.grow(PIT_HULL_PAD)
		if not r.has_point(q):
			continue
		var dl: = q.x - r.position.x
		var dr: = r.end.x - q.x
		var dt: = q.y - r.position.y
		var db: = r.end.y - q.y
		var m: = minf(minf(dl, dr), minf(dt, db))
		if m == dl:
			q.x = r.position.x - 0.5
		elif m == dr:
			q.x = r.end.x + 0.5
		elif m == dt:
			q.y = r.position.y - 0.5
		else:
			q.y = r.end.y + 0.5
		var out: = Vector3(q.x, 0.0, q.y)
		if map != null and map.covers(out) and map.is_vehicle_blocked(out):
			out = map.nearest_free_vehicle(out)
		return out
	return p





func pit_crossed(a: Vector3, b: Vector3, pad: float) -> bool:
	if pits.is_empty() or TankPit.old:
		return false
	var a3: = Vector3(a.x, 0.0, a.z)
	var b3: = Vector3(b.x, 0.0, b.z)
	for t: TankPit in pits:
		if not is_instance_valid(t) or not t.built or t.released:
			continue
		var r: = t.carve.grow(pad)
		if TankPit._seg_box(a3, b3, AABB(Vector3(r.position.x, -1.0, r.position.y), 
				Vector3(r.size.x, 2.0, r.size.y))) <= 1.0:
			return true
	return false




func pit_ride_y(p: Vector3) -> float:
	if pits.is_empty():
		return 0.0
	var q: = Vector2(p.x, p.z)
	for t: TankPit in pits:
		if is_instance_valid(t) and t.built and not t.released and t.carve.has_point(q):
			return t.ride_y(p)
	return 0.0


func _on_operation_finished(w: int) -> void :
	winner = w
	match_over = true


	if fog != null:
		fog.reveal_all()
	if shroud != null:
		shroud.reveal_all()














func _run_op_check() -> void :
	print("[opcheck] building operation maps...")
	_checks_failed = 0

	var seeds: = [1, 7, 99, 4242, 31337]
	var total_b: = 0
	var total_rooms: = 0
	var sealed: = 0
	var filled: = 0
	var unreachable_door: = 0
	var doorless: = 0
	var windowless: = 0
	var flag_buildings: = 0
	var props_total: = 0
	var props_covered: = 0

	for sd in seeds:
		cfg = MatchConfig.new()
		cfg.mode = MatchConfig.Mode.OPERATION
		cfg.style = MatchConfig.Style.PROTOTYPE
		cfg.map_seed = sd
		cfg.teams = 2
		cfg.squads_per_team = 2
		_build_world()











		if arena.props != null:
			for h: Rect2 in arena.props.hulls:
				props_total += 1
				var mid: = h.get_center()
				var near: = 0
				for cp in cover.near(Vector3(mid.x, 0.0, mid.y), 6.0):
					var d: = Vector2(cp.position.x - mid.x, cp.position.z - mid.y)
					if absf(d.x) < h.size.x * 0.5 + 1.6\
					and absf(d.y) < h.size.y * 0.5 + 1.6:
						near += 1
				if near >= 4:
					props_covered += 1

		total_b += arena.buildings.size()
		for b in arena.buildings:
			total_rooms += b.rooms.size()
			if b.doors.is_empty():
				doorless += 1
			if b.windows.is_empty():
				windowless += 1











			for f in arena.flags:
				if b.rect.grow(OVERLOOK).has_point(Vector2(f.x, f.z)):
					flag_buildings += 1
					break






			var outside: = Vector3.INF
			for d in b.doors:
				var sp: Vector3 = d.stack_point()
				if not map.is_solid_world(sp):
					outside = sp
					break
			if outside == Vector3.INF:
				unreachable_door += 1
				continue
			for room in b.rooms:




				var goal: = _free_point_in(room.rect)
				if goal == Vector3.INF:
					filled += 1
					continue




				var p: = map.find_path(outside, goal)
				if p.is_empty() or p[p.size() - 1].distance_to(goal) > 2.5:
					sealed += 1
					if sealed == 1:
						_dump_building(b, outside, goal)

	_check("buildings generated", float(total_b), 8.0, 200.0)
	_check("rooms generated", float(total_rooms), 30.0, 2000.0)







	_check("rooms per building", float(total_rooms) / maxf(float(total_b), 1.0), 
		1.0, 12.0)
	_check("SEALED rooms (must be 0)", float(sealed), 0.0, 0.0)
	_check("rooms with no free floor", float(filled), 0.0, 0.0)



	_check("buildings with every door blocked", float(unreachable_door), 0.0, 3.0)
	_check("buildings with no door", float(doorless), 0.0, 0.0)
	_check("buildings with no window", float(windowless), 0.0, 0.0)
	_check("flags overlooked by buildings", float(flag_buildings), 1.0, 200.0)





	_check("props carrying cover", float(props_covered) / maxf(float(props_total), 1.0), 
		0.9, 1.0)


	_start_match(cfg)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check("operation created", 1.0 if operation != null else 0.0, 1.0, 1.0)
	_check("commander created", 
		1.0 if operation != null and operation.commander != null else 0.0, 1.0, 1.0)
	_check("fog created", 1.0 if fog != null else 0.0, 1.0, 1.0)



	_check("flags on the board", 
		float(operation.conquest.flags.size()) if operation != null else 0.0, 3.0, 3.0)
	if operation != null and arena.plan != null:
		var in_square: = 0
		for f in operation.conquest.flags:
			for c in arena.plan.squares:
				if f.position.distance_to(c) < 1.0:
					in_square += 1
					break
		_check("every flag in a town square", float(in_square), 3.0, 3.0)
	_check("ticket pool", 
		operation.tickets[0] if operation != null else 0.0, 20.0, 2000.0)




	var ai_force: = cfg.ai_loadout()
	_check("AI force deployable", 1.0 if ai_force.deployable() else 0.0, 1.0, 1.0)
	_check("AI force stays in credits", float(ai_force.cost()), 0.0, float(cfg.credits))
	_check("AI force has two drone operators", 
		float(ai_force.count_of(SoldierClass.Kind.DRONE)), 2.0, 2.0)



	if operation != null:
		operation.cooldown[1] = 0.0
		var before: float = operation.tickets[1]
		var ok: bool = operation.call_in(1, Vector3.ZERO)
		_check("call-in accepted", 1.0 if ok else 0.0, 1.0, 1.0)
		_check("call-in spends a man per man", before - operation.tickets[1], 
			float(operation.call_cost()), float(operation.call_cost()))
		_check("call-in not instant", operation.inbound_left(1), 1.0, 999.0)
		_check("no stacking", 0.0 if operation.can_call(1) else 0.0, 0.0, 0.0)



		var lz: Vector3 = operation.landing_point(1)
		var want: float = arena.half - Operation.CORNER_INSET
		_check("landing zone is a corner", 
			absf(absf(lz.x) - want) + absf(absf(lz.z) - want), 0.0, 0.01)



	if operation != null and operation.commander != null:
		var picture: Array = operation.commander.intel(1)
		_check("commander starts blind", float(picture.size()), 0.0, 0.0)

	print("[opcheck] %s" % ("ALL CHECKS PASSED" if _checks_failed == 0
		else "%d CHECK(S) FAILED" % _checks_failed))
	get_tree().quit(1 if _checks_failed > 0 else 0)










func _run_anim_check() -> void :
	print("[animcheck] driving a soldier through every state...")
	_check_tag = "animcheck"




	apply_factions(cfg.factions)
	var s: = Soldier.new()
	s.name = "Subject"
	s.look = _look_flag
	add_child(s)
	var subject_model: = model_for(0, s.look)
	var subject_anims: = anims_for(0, s.look)
	print("[animcheck] subject: %s, look %d, %s" % [Faction.label(faction_of(0)), s.look, 
		subject_model.resource_path.get_file()])
	s.setup(subject_model, subject_anims, 0, self)
	s.global_position = Vector3(0, 0.2, 0)
	for i in 20:
		await get_tree().physics_frame


	for clip in COMBAT_CLIPS:
		var a: Animation = subject_anims.get_animation(clip)
		_expect(a != null and a.get_track_count() > 8, 
			"clip '%s' present with tracks" % clip, 
			float(a.get_track_count()) if a else 0.0, 9.0, 400.0)





	for clip in COMBAT_CLIPS:
		_expect(true, "clip '%s' hips drift" % clip, 
			_baked_hip_drift(subject_anims.get_animation(clip)), 0.0, MAX_BAKED_HIP_DRIFT)



	var skel: = s.skeleton()
	for bone in ["Hips", "Spine", "UpperChest", "Neck", "Head", 
			"LeftUpperArm", "LeftLowerArm", "LeftHand", "RightHand", 
			"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"]:
		_expect(skel.find_bone(bone) >= 0, "bone '%s' on skeleton" % bone, 
			float(skel.find_bone(bone)), 0.0, 1000000000.0)



	s.set_stance(0.0)
	await _settle(s, 40)
	_expect(true, "standing head height", s.head_measured_local().y, 1.44, 1.64)
	_expect(true, "standing hip height", s.lowest_drawn_y() - s.global_position.y, 
		0.82, 1.1)
	s.set_stance(1.0)
	await _settle(s, 60)




	_expect(true, "crouched head height, kneeling in the open", 
		s.head_measured_local().y, 1.02, 1.3)


	var held: bool = s.brain != null and not s.brain.suspended
	if held:
		s.brain.set("suspended", true)



	var at: = s.global_position
	for i in 50:
		s.velocity = Vector3.ZERO
		s.global_position = at
		s.mass_crown = at + Vector3(0.0, 1.06, 0.0) - s.global_transform.basis.z * 0.55
		await get_tree().physics_frame
	_expect(true, "crouched head height, kneeling under a 1.06 m wall", 
		s.head_measured_local().y, 0.78, 1.06 - SoldierPose.KNEEL_HELMET + 0.03)
	s.mass_crown = Vector3.INF
	if held:
		s.brain.set("suspended", false)
	await _settle(s, 30)



	s.set_stance(0.0)
	await _settle(s, 40)
	var upright: = s.head_measured_local()
	s.set_lean(s.body_right(), 1.0)
	await _settle(s, 40)
	var leaned: = s.head_measured_local()





	_expect(true, "lean head travel", absf(leaned.x - upright.x), 
		CoverPoint.LEAN_HEAD - 0.07, CoverPoint.LEAN_HEAD + 0.1)
	s.set_lean(Vector3.ZERO, 0.0)
	await _settle(s, 40)




	await _check_gait(s, Soldier.RUN_SPEED, "run", 70.0, 165.0)
	await _check_gait(s, Soldier.WALK_SPEED, "walk", 45.0, 140.0)


	s.halt()
	await _settle(s, 20)
	s.take_damage(999.0, null)
	await _settle(s, 120)
	_expect(true, "casualty rests on ground", 
		s.lowest_drawn_y() - s.global_position.y, 0.04, 0.26)
	_expect(true, "casualty lies flat", s.head_measured_local().y, 0.1, 0.72)

	print("[animcheck] %s" % ("ALL CHECKS PASSED" if _checks_failed == 0
		else "%d CHECK(S) FAILED" % _checks_failed))
	get_tree().quit(1 if _checks_failed > 0 else 0)

















func _check_storeys() -> void :
	print("[upcheck] building operation maps...")
	_check_tag = "upcheck"
	_checks_failed = 0
	var two_storey: = 0
	var upper_slots: = 0
	var reachable: = 0
	var blocked_doors: = 0
	var attempts: = 0
	_probe_up = 0
	_probe_down = 0




	for sd in [1, 7, 4242]:
		cfg = MatchConfig.new()
		cfg.mode = MatchConfig.Mode.OPERATION
		cfg.style = MatchConfig.Style.PROTOTYPE
		cfg.map_seed = sd
		cfg.scale_index = 2
		cfg.teams = 2
		cfg.squads_per_team = 2
		_build_world()

		for b in arena.buildings:
			if not b.has_upper:
				continue
			two_storey += 1
			upper_slots += b.upper_slots.size()


			if not map.is_solid_world(b.stair_foot):
				reachable += 1









			for i in 8:
				var at: Vector3 = b.stair_foot.lerp(b.stair_head, float(i) / 7.0)
				at.y = 0.0
				var bad: = false
				for o in b.openings:
					if not o.is_door:
						continue
					if Vector2(at.x - o.pos.x, at.z - o.pos.z).length() < 1.6:
						bad = true
						break
				if bad:
					blocked_doors += 1
					break






		for target in arena.buildings:
			if not target.has_upper or target.upper_slots.is_empty():
				continue
			attempts += 1
			await _climb_probe(target)

	_check("two-storey buildings", float(two_storey), 3.0, 200.0)
	_check("first-floor cover slots", float(upper_slots), 30.0, 6000.0)

	_check("stair feet off the nav grid", float(two_storey - reachable), 0.0, 0.0)
	_check("staircases across a doorway", float(blocked_doors), 0.0, 0.0)
	_check("climbs attempted", float(attempts), 3.0, 999.0)
	_check("climbs completed", float(_probe_up), float(attempts), float(attempts))
	_check("descents completed", float(_probe_down), float(attempts), float(attempts))

	await _check_storey_used()













func _climb_probe(target) -> void :
	var s: = Soldier.new()
	add_child(s)
	s.setup(_model, _anims, 0, self)
	s.global_position = target.stair_foot + Vector3(0, 0.1, 0)
	soldiers.append(s)
	await get_tree().physics_frame

	var route: = PackedVector3Array()
	route.append(target.stair_head)
	route.append((target.upper_slots[0] as CoverPoint).position)
	s.follow(route, Soldier.RUN_SPEED)
	var best: = 0.0
	for i in 420:
		await get_tree().physics_frame
		best = maxf(best, s.global_position.y)
		if best > target.upper_y - 0.5:
			break

	if best > target.upper_y - 0.5:
		_probe_up += 1

		s.global_position = target.stair_head + Vector3(0, 0.1, 0)
		await get_tree().physics_frame
		var down: = PackedVector3Array()
		down.append(target.stair_foot)
		s.follow(down, Soldier.RUN_SPEED)
		var low: = s.global_position.y
		for i in 420:
			await get_tree().physics_frame
			low = minf(low, s.global_position.y)
			if low < 0.6:
				break
		if low < 0.6:
			_probe_down += 1
		else:
			print("[upcheck] stuck at y=%.2f coming down" % low)
	else:
		print("[upcheck] stuck at y=%.2f climbing to %.2f" % [best, target.upper_y])

	s.queue_free()
	soldiers.erase(s)















func _check_storey_used() -> void :
	cfg = MatchConfig.new()
	cfg.mode = MatchConfig.Mode.OPERATION
	cfg.style = MatchConfig.Style.PROTOTYPE
	cfg.map_seed = 7
	cfg.scale_index = 2
	cfg.teams = 2
	cfg.squads_per_team = 1
	cfg.spectator = true
	_upcheck = false
	_start_match(cfg)
	await get_tree().physics_frame

	var target = null
	for b in arena.buildings:
		if b.has_upper and not b.upper_slots.is_empty():
			target = b
			break
	if target == null:
		_check("a two-storey building to fight over", 0.0, 1.0, 1.0)
		_finish_upcheck()
		return







	for s in soldiers:
		if s.team == 1:
			s.global_position = target.centre + Vector3(
				randf_range(-3.0, 3.0), 0.2, randf_range(-3.0, 3.0))
		else:
			s.global_position = target.centre + Vector3(
				target.rect.size.x * 0.5 + 34.0 + randf_range(-2.0, 2.0), 0.2, 
				randf_range(-5.0, 5.0))
		if s.brain != null:
			s.brain.squad.objective = target.centre






	var been: = {}
	var peak: = 0







	var high_at: = {}
	var falls: = 0
	var t: = 0.0

	for i in 3600:
		await get_tree().physics_frame
		t += 1.0 / 60.0
		var n: = 0
		for s in soldiers:
			if s.dead:
				continue
			var id: = s.get_instance_id()
			var y: = s.global_position.y
			if y > target.upper_y - 0.5:
				high_at[id] = t
				n += 1
				been[id] = true
			elif y < 0.5 and high_at.has(id):
				if t - float(high_at[id]) < 0.65:
					falls += 1
				high_at.erase(id)
		peak = maxi(peak, n)

	print("[upcheck] most upstairs at once: %d" % peak)
	_check("men who fell off the first floor", float(falls), 0.0, 0.0)
	_check("men who fought from the first floor", float(been.size()), 2.0, 99.0)
	_finish_upcheck()


func _finish_upcheck() -> void :
	print("[upcheck] %s" % ("ALL CHECKS PASSED" if _checks_failed == 0
		else "%d CHECK(S) FAILED" % _checks_failed))
	get_tree().quit(1 if _checks_failed > 0 else 0)


func _check_gait(s: Soldier, speed: float, label: String, 
		lo: float, hi: float) -> void :
	var path: = PackedVector3Array()
	path.append(s.global_position + Vector3(0, 0, -40))
	s.follow(path, speed)
	var skel: = s.skeleton()
	var hip: = skel.find_bone("LeftUpperLeg")
	var knee: = skel.find_bone("LeftLowerLeg")
	var foot: = skel.find_bone("LeftFoot")
	var bend: = 0.0
	var trail: = -999.0
	for i in 90:
		await get_tree().physics_frame
		if i < 20:
			continue
		var a: Vector3 = skel.get_bone_global_pose(hip).origin
		var b: Vector3 = skel.get_bone_global_pose(knee).origin
		var c: Vector3 = skel.get_bone_global_pose(foot).origin
		bend = maxf(bend, rad_to_deg((b - a).angle_to(c - b)))


		trail = maxf(trail, s.rear_leg_trail())
	s.halt()
	_expect(true, "%s knee bend" % label, bend, lo, hi)


	_expect(true, "%s rear leg trail" % label, trail, 3.0, 
		rad_to_deg(SoldierPose.MAX_TRAIL) + 1.5)




func _baked_hip_drift(a: Animation) -> float:
	if a == null:
		return 999.0
	var t: = a.find_track("%GeneralSkeleton:Hips", Animation.TYPE_POSITION_3D)
	if t < 0:
		return 0.0
	var lo: = Vector3(1000000000.0, 1000000000.0, 1000000000.0)
	var hi: = - lo
	for k in 32:
		var v: Vector3 = a.position_track_interpolate(t, a.length * float(k) / 31.0)
		lo = Vector3(minf(lo.x, v.x), minf(lo.y, v.y), minf(lo.z, v.z))
		hi = Vector3(maxf(hi.x, v.x), maxf(hi.y, v.y), maxf(hi.z, v.z))
	return Vector2(hi.x - lo.x, hi.z - lo.z).length()


func _settle(s: Soldier, frames: int) -> void :
	for i in frames:
		await get_tree().physics_frame







func _dump_building(b, start: Vector3, goal: Vector3) -> void :
	var r: Rect2 = b.rect.grow(4.0)
	var step: = TacticalMap.CELL
	print("[opcheck]   --- building %.1fx%.1f at %.1f,%.1f, %d rooms, %d doors ---"
		%[b.rect.size.x, b.rect.size.y, b.centre.x, b.centre.z, 
			b.rooms.size(), b.doors.size()])
	var z: = r.position.y
	while z < r.position.y + r.size.y:
		var line: = "         "
		var x: = r.position.x
		while x < r.position.x + r.size.x:
			var p: = Vector3(x, 0.0, z)
			var blocked: = map.is_solid_world(p)
			var ch: = "#" if blocked else "."


			for o in b.openings:
				if absf(o.pos.x - x) < step and absf(o.pos.z - z) < step:
					if o.is_door:
						ch = "X" if blocked else "D"
					else:
						ch = "w"
			if absf(start.x - x) < step and absf(start.z - z) < step:
				ch = "S" if not blocked else "s"
			if absf(goal.x - x) < step and absf(goal.z - z) < step:
				ch = "G" if not blocked else "g"
			line += ch
			x += step
		print(line)
		z += step




func _free_point_in(r: Rect2) -> Vector3:
	var step: = TacticalMap.CELL
	var y: = r.position.y + step * 0.5
	while y < r.position.y + r.size.y:
		var x: = r.position.x + step * 0.5
		while x < r.position.x + r.size.x:
			var p: = Vector3(x, 0.0, y)
			if not map.is_solid_world(p):
				return p
			x += step
		y += step
	return Vector3.INF


























func _run_breach_check() -> void :
	_check_tag = "breachcheck"
	var boxes: = arena.boxes




	var thin: = -1
	for i in boxes.size():
		var b: Dictionary = boxes[i]
		if b.dead or b.fixed or b.size.y < 1.0 or b.size.y > Arena.MAX_CARVE_H:
			continue
		if maxf(b.size.x, b.size.z) < 3.0:
			continue
		if thin < 0 or minf(b.size.x, b.size.z)\
		< minf(boxes[thin].size.x, boxes[thin].size.z):
			thin = i
	if thin < 0:
		var free: = 0
		var longest: = 0.0
		for b in boxes:
			if b.dead or b.fixed:
				continue
			free += 1
			longest = maxf(longest, maxf(b.size.x, b.size.z))
		print("[breachcheck] %d boxes, %d destructible, longest run %.2f"
			%[boxes.size(), free, longest])
		print("[breachcheck] FAIL  no destructible wall on the map")
		_checks_failed += 1
		get_tree().quit(1)
		return








	var thick: = -1
	var spot: = _clear_ground(Vector2(6.0, 3.0))
	if spot != Vector3.INF:
		arena.add_box(spot, Vector3(5.0, 2.6, 1.6), arena.wall_material())
		thick = arena.boxes.size() - 1


		rebuild_terrain()

	var boxes0: = boxes.size()
	var slots0: = cover.points.size()




	var b0: Dictionary = boxes[thin]
	var run0: float = maxf(b0.size.x, b0.size.z)
	var at: Vector3 = b0.center + Vector3(0, 0.5, 0)
	var wall_before: Vector3 = b0.size
	on_explosion(at, 0, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
	var shrugged: bool = boxes[thin].size.is_equal_approx(wall_before)
	_expect(shrugged, "wall shrugs off grenade", 1.0 if shrugged else 0.0, 1.0, 1.0)




	var before: float = boxes[thin].size.x * boxes[thin].size.z
	on_explosion(at, 0, Vector3.UP, 1.0, ExplosionFX.Kind.ROCKET)
	var after: float = 0.0
	for b in boxes:
		if not b.dead and b.get("id", -1) == thin:
			after = b.size.x * b.size.z


	_check("rocket breaches wall", 1.0 - after / before, 0.15, 1.0)




	var thick_before: = Vector3.ZERO
	var thick_at: = Vector3.ZERO
	if thick >= 0:
		thick_before = boxes[thick].size

		thick_at = boxes[thick].center + Vector3(0, 0.5, 0)
	var worn: = 0
	if thick >= 0:
		for i in 12:
			worn = i + 1
			on_explosion(thick_at, 0, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
			if not boxes[thick].size.is_equal_approx(thick_before):
				break



	_check("grenades to wear through", float(worn) if worn < 12
		or not boxes[thick].size.is_equal_approx(thick_before) else 99.0, 2.0, 11.0)



	var orphans: = 0
	for p: CoverPoint in cover.points:
		if p.source_box < 0:
			continue
		var b: Dictionary = boxes[p.source_box]
		if b.dead:
			orphans += 1
	_check("orphaned cover slots", float(orphans), 0.0, 0.0)




	var open: = not map.is_solid_world(at)
	_expect(open, "breach is walkable", 1.0 if open else 0.0, 1.0, 1.0)




	var grew: = float(boxes.size() - boxes0)
	_check("boxes added", grew, 0.0, 16.0)
	_check("slots after vs before", float(cover.points.size()) / float(maxi(slots0, 1)), 
		0.55, 1.05)



	for k in [ExplosionFX.Kind.GRENADE, ExplosionFX.Kind.ROCKET, 
			ExplosionFX.Kind.SHELL]:
		var sz: = _explosion_preset.tier_size(k)
		print("[breachcheck]   kind %d  r=%.2f m  power=%.2f  pen=%.2f m"
			%[k, _explosion_preset.breach_radius(k) * sz, 
			_explosion_preset.breach_power(k) * sz, 
			_explosion_preset.breach_power(k) * sz * Arena.BLAST_PEN])
	print("[breachcheck] %d boxes, %d slots, run %.1f m, thick hp %.2f"
		%[boxes.size(), cover.points.size(), run0, 
		boxes[thick].hp if thick >= 0 else -1.0])


	print("[breachcheck] test wall at --at=%.1f,%.1f" % [at.x, at.z])
	get_tree().quit(1 if _checks_failed > 0 else 0)





func _clear_ground(size: Vector2) -> Vector3:
	var lim: = arena.half - 4.0
	var step: = 3.0
	var z: = - lim
	while z <= lim:
		var x: = - lim
		while x <= lim:
			var r: = Rect2(x - size.x * 0.5, z - size.y * 0.5, size.x, size.y)
			if arena.ground_free(r, 2.0):
				return Vector3(x, 0.0, z)
			x += step
		z += step
	return Vector3.INF




func _check(what: String, value: float, lo: float, hi: float) -> void :
	var ok: = value >= lo and value <= hi
	if not ok:
		_checks_failed += 1
	print("[%s] %s %-30s %8.3f  (want %.2f..%.2f)"
		%[_check_tag, "PASS" if ok else "FAIL", what, value, lo, hi])


func _expect(ok: bool, what: String, value: float, lo: float, hi: float) -> void :
	var pass_ok: = ok and value >= lo and value <= hi
	if not pass_ok:
		_checks_failed += 1
	print("[%s] %s %-28s %8.3f  (want %.2f..%.2f)"
		%[_check_tag, "PASS" if pass_ok else "FAIL", what, value, lo, hi])












func _spawn_car_test() -> void :
	var o: = Vector3(70, 0, 0)
	_cam_pivot.position = o + _pending_at if _pending_at != Vector3.ZERO else o
	if not _zoom_set:
		_cam_zoom = 26.0
	_apply_camera()

	var plate: = MeshInstance3D.new()
	var pm: = BoxMesh.new()
	pm.size = Vector3(44, 0.4, 30)
	plate.mesh = pm
	plate.position = o + Vector3(0, -0.2, 0)
	var pmat: = StandardMaterial3D.new()
	pmat.albedo_color = Arena.COL_FLOOR
	plate.material_override = pmat
	add_child(plate)

	var props: = StreetProps.new()
	add_child(props)
	props.build_row(props, o, 20260806)












func _spawn_armour_test() -> void :
	var o: = Vector3(70, 0, 0)
	_cam_pivot.position = o + _pending_at if _pending_at != Vector3.ZERO else o
	if not _zoom_set:
		_cam_zoom = 28.0
	_apply_camera()



	var pm: = BoxMesh.new()
	pm.size = Vector3(56, 0.4, 52)
	var plate: = MeshInstance3D.new()
	plate.mesh = pm
	plate.position = o + Vector3(0, -0.2, -6.0)
	var pmat: = StandardMaterial3D.new()
	pmat.albedo_color = Arena.COL_FLOOR
	plate.material_override = pmat
	add_child(plate)
	_test_solid(plate.position, pm.size)





	_test_solid(o + Vector3(0, Arena.HIGH * 0.5, -13.0), 
		Vector3(26.0, Arena.HIGH, 1.2))
	var wall: = MeshInstance3D.new()
	var wm: = BoxMesh.new()
	wm.size = Vector3(26.0, Arena.HIGH, 1.2)
	wall.mesh = wm
	wall.position = o + Vector3(0, Arena.HIGH * 0.5, -13.0)
	wall.material_override = arena.wall_material()
	add_child(wall)

	var tank: = Vehicle.new()
	tank.name = "TestTank"
	add_child(tank)
	tank.setup(self, Vehicle.Kind.TANK, 0, o + Vector3(-7.0, 0, 8.0), Vector3.FORWARD)
	vehicles.append(tank)

	var apc: = Vehicle.new()
	apc.name = "TestAPC"
	add_child(apc)
	apc.setup(self, Vehicle.Kind.APC, 1, o + Vector3(8.0, 0, 8.0), Vector3.FORWARD)
	vehicles.append(apc)






	_scale_man("SCALE", o + Vector3(0.5, 0, 11.0), null, null)
	var esc: = Squad.new()
	esc.name = "Escort"
	esc.team = 0
	esc.game = self
	add_child(esc)
	squads.append(esc)
	esc.objective = o + Vector3(-7.0, 0, -22.0)
	for i in [0, 2, 4]:
		var slot: CoverPoint = tank.slots()[i]
		var m: = _scale_man("ESC%d" % i, slot.position, esc, slot)
		if esc.leader == null:
			esc.leader = m.brain




	tank.order_to(o + Vector3(-7.0, 0, -22.0))
	apc.order_to(o + Vector3(15.0, 0, -22.0))













	_bay_test_apc = apc
	_bay_test_t = BAY_TEST_RIDE
	for i in 12:
		var pax: = _scale_man("PAX%d" % i, 
			o + Vector3(8.0 + float(i % 4) * 1.2, 0, 12.0 + float(i / 4) * 1.2), 
			esc, null)
		apc.bay.embark(pax, i >= TroopBay.CAPACITY)

















func _run_armour_check() -> void :
	_check_tag = "armourcheck"
	var cases: = [
		["front", Vector3(0, 0, -1), 3], 
		["flank", Vector3(1, 0, 0), 2], 
		["rear", Vector3(0, 0, 1), 1], 
	]
	for c in cases:
		var bearing: Vector3 = c[1]
		var want: int = c[2]
		var v: = Vehicle.new()
		v.name = "Check_%s" % c[0]
		add_child(v)


		v.setup(self, Vehicle.Kind.TANK, 1, Vector3(200, 0, 0), Vector3.FORWARD)
		vehicles.append(v)
		var hits: = 0
		while not v.dead and hits < 8:
			hits += 1





			var box: Vector3 = Vehicle.HULL[Vehicle.Kind.TANK]
			var reach: float = absf(bearing.x) * box.x * 0.5\
			+ absf(bearing.z) * box.z * 0.5 + Rocket.STANDOFF
			var at: Vector3 = v.global_position + Vector3.UP * 1.1 + bearing * reach
			apply_blast(at, 0, null, Grenade.LETHAL * 1.15, Grenade.BLAST * 1.15, 
				Grenade.MAX_DAMAGE * 1.2, Vehicle.ROCKET_ARMOUR)
		_expect(v.dead, "rockets into the %s" % c[0], float(hits), 
			float(want), float(want))
		vehicles.erase(v)
		v.queue_free()
	print("[armourcheck] %s" % ("ALL CHECKS PASSED" if _checks_failed == 0
		else "%d CHECK(S) FAILED" % _checks_failed))
	get_tree().quit(1 if _checks_failed > 0 else 0)

















func _run_blast_check() -> void :
	_check_tag = "blastcheck"
	_checks_failed = 0
	print("[blastcheck] putting a hundred and forty-four men on a deck...")




	var origin: = Vector3(400, 0, 400)
	var cols: = 12
	var rows: = 12


	var spacing: = 11.0
	var deck: = StaticBody3D.new()
	deck.collision_layer = Soldier.LAYER_WORLD
	deck.collision_mask = 0
	deck.position = origin + Vector3(0, -0.5, 0)
	var dcs: = CollisionShape3D.new()
	var dbs: = BoxShape3D.new()
	dbs.size = Vector3(cols * spacing + 40.0, 1.0, rows * spacing + 40.0)
	dcs.shape = dbs
	deck.add_child(dcs)
	add_child(deck)

	var men: Array[Soldier] = []
	for r in rows:
		for c in cols:
			var s: = Soldier.new()
			s.name = "Blast_%d_%d" % [r, c]
			add_child(s)
			s.setup(_model, _anims, 0, self)
			s.global_position = origin + Vector3(
				(float(c) - cols * 0.5) * spacing, 0.0, 
				(float(r) - rows * 0.5) * spacing)
			soldiers.append(s)
			men.append(s)




	for _i in 8:
		await get_tree().physics_frame

	var start: = {}
	for s in men:
		start[s] = s.global_position




	for s in men:
		apply_blast(s.chest_position(), 1, null, 
			Grenade.LETHAL, Grenade.BLAST, Grenade.MAX_DAMAGE)

	print("[blastcheck] one grenade each; following the survivors...")
	var spared: Array[Soldier] = []
	for s in men:
		if s.blast_spared:
			spared.append(s)
	_check("survived a point-blank burst", 
		float(spared.size()) / float(men.size()), 0.54, 0.76)


	var accounted: = spared.size()
	for s in men:
		if s.downed or s.dead:
			accounted += 1
	_check("the rest were casualties", 
		float(accounted) / float(men.size()), 1.0, 1.0)




	var seen: = {}
	for s in spared:
		seen[s] = {"flight": false, "roll": false, "rise": false, "up_at": -1.0}
	var t: = 0.0
	var upright_stagger: = 0.0
	var counted: = 0
	while t < 7.5:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		for s in spared:
			var d: Dictionary = seen[s]
			match s.blast_state:
				Soldier.Blast.FLIGHT:
					d.flight = true
				Soldier.Blast.ROLL:
					d.roll = true
				Soldier.Blast.RISE:
					d.rise = true
				Soldier.Blast.NONE:
					if d.rise and d.up_at < 0.0:
						d.up_at = t



						upright_stagger += s.stagger
						counted += 1

	var flew: = 0
	var rolled: = 0
	var rose: = 0
	var stood: = 0
	var square: = 0
	var alive: = 0
	var slowest: = 0.0
	var thrown: = 0.0
	for s in spared:
		var d: Dictionary = seen[s]
		if d.flight:
			flew += 1
		if d.roll:
			rolled += 1
		if d.rise:
			rose += 1
		if d.up_at >= 0.0:
			stood += 1
			slowest = maxf(slowest, float(d.up_at))


		if s._fall.quaternion.angle_to(Quaternion.IDENTITY) < 0.02\
		and absf(s._pivot_h) < 0.001:
			square += 1
		if not s.downed and not s.dead:
			alive += 1
		thrown += start[s].distance_to(s.global_position)

	var n: = maxf(float(spared.size()), 1.0)
	_check("flew", float(flew) / n, 1.0, 1.0)
	_check("rolled on landing", float(rolled) / n, 1.0, 1.0)
	_check("got back up", float(rose) / n, 1.0, 1.0)
	_check("finished standing", float(stood) / n, 1.0, 1.0)
	_check("square to the deck after", float(square) / n, 1.0, 1.0)
	_check("still alive after", float(alive) / n, 1.0, 1.0)
	_check("slowest recovery, s", slowest, 1.8, 4.6)


	_check("mean distance thrown, m", thrown / n, 3.5, 22.0)
	_check("still reeling on his feet", 
		upright_stagger / maxf(float(counted), 1.0), 0.35, 1.0)



	while t < Soldier.STAGGER_TIME + 2.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	var steady: = 0
	for s in spared:
		if s.stagger <= 0.0 and s.stagger_t <= 0.0:
			steady += 1
	_check("steady again by the end", float(steady) / n, 1.0, 1.0)

	print("[blastcheck] %d of %d spared, %s" % [spared.size(), men.size(), 
		"ALL CHECKS PASSED" if _checks_failed == 0
		else "%d CHECK(S) FAILED" % _checks_failed])
	get_tree().quit(1 if _checks_failed > 0 else 0)

































func _run_drone_check() -> void :
	_check_tag = "dronecheck"
	_checks_failed = 0
	print("[dronecheck] one operator, one target area, one aircraft...")


	var mine: = _spawn_squad(0, 0, _home(0), [SoldierClass.Kind.DRONE, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG])
	_spawn_squad(1, 0, _home(1), [SoldierClass.Kind.RIFLEMAN, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, 
		SoldierClass.Kind.MEDIC])
	await _settle(null, 20)

	var op: DroneOperator = null
	for m in mine.members:
		if m.body.drone_op != null:
			op = m.body.drone_op
			break
	_expect(op != null, "operator attached to the DRONE class", 1.0, 1.0, 1.0)
	if op == null:
		print("[dronecheck] 1 CHECK(S) FAILED")
		get_tree().quit(1)
		return




	op.auto_enabled = false
	var man: Soldier = op.body
	var post_from: = man.global_position

	var target: = _team_centre(1)
	_expect(op.launch_at(target, 26.0), "the order is accepted", 1.0, 1.0, 1.0)










	var posted_at: = -1.0
	var had_post: = false
	var seen_seated: = 0.0
	var launched: FPVDrone = null



	var did_launch: = false
	var closest: = 1000000000.0
	var top_speed: = 0.0
	var frames: = 0
	var flew_for: = 0.0


	var limit: = int((DroneOperator.POST_TIMEOUT + FPVDrone.ENDURANCE + 20.0) * 60.0)
	while frames < limit:
		await get_tree().physics_frame
		frames += 1
		if posted_at < 0.0 and op.state >= DroneOperator.State.SETTING:
			had_post = op._post != null
			posted_at = man.global_position.distance_to(op._post.position)\
			if had_post else 0.0
		seen_seated = maxf(seen_seated, man.seat_blend)





		if not did_launch and op.flying != null and is_instance_valid(op.flying):
			launched = op.flying
			did_launch = true
		if did_launch and is_instance_valid(launched) and launched.live:
			flew_for += get_physics_process_delta_time()
			closest = minf(closest, Vector2(launched.global_position.x - target.x, 
				launched.global_position.z - target.z).length())




			var tg = launched._target
			if tg != null and is_instance_valid(tg):
				closest = minf(closest, 
					launched.global_position.distance_to(tg.global_position))
			top_speed = maxf(top_speed, launched._vel.length())
		elif did_launch:
			break
		if not did_launch and (man.dead or man.downed):




			print("[dronecheck] the operator became a casualty before launching"
				+ " -- nothing below was exercised. Re-run.")
			get_tree().quit(2)
			return

	_expect(posted_at >= 0.0, "he set up before flying anything", 1.0, 1.0, 1.0)



	_check("metres from the cover he chose, when he sat", maxf(posted_at, 0.0), 
		0.0, DroneOperator.POST_ARRIVE if had_post else 0.001)
	_check("metres he moved to reach it", 
		post_from.distance_to(man.global_position), 0.0, DroneOperator.POST_SEARCH)


	_check("seated blend reached", seen_seated, 0.95, 1.001)
	_expect(did_launch, "an aircraft left the ground", 1.0, 1.0, 1.0)
	_expect(op.drones_left == DroneOperator.DRONES - 1, 
		"exactly one aircraft was spent", float(op.drones_left), 
		float(DroneOperator.DRONES - 1), float(DroneOperator.DRONES - 1))

	_check("closest approach to the target area, or its target, m", closest, 
		0.0, 26.0)


	_check("top speed, m/s", top_speed, FPVDrone.CRUISE_SPEED * 0.85, 
		FPVDrone.DIVE_SPEED * 1.05)

	_expect( not did_launch or not is_instance_valid(launched)
		or not launched.live, "the flight resolved", flew_for, 0.0, 
		FPVDrone.ENDURANCE)




	await _settle(null, int((DroneOperator.PACK_UP + 4.0) * 60.0))
	_expect( not man.brain.suspended, "the brain has him back", 1.0, 1.0, 1.0)
	_check("seated blend after packing up", man.seat_blend, 0.0, 0.05)

	print("[dronecheck] %s" % ("ALL CHECKS PASSED" if _checks_failed == 0
		else "%d CHECK(S) FAILED" % _checks_failed))
	get_tree().quit(1 if _checks_failed > 0 else 0)



















func _run_drone_orders() -> void :
	_check_tag = "droneorders"
	_checks_failed = 0
	var home: = _home(0)
	var axis: = _home(1) - home
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 0.01 else Vector3.FORWARD
	var side: = axis.cross(Vector3.UP).normalized()
	var hz: = float(Engine.physics_ticks_per_second)
	var dt: = 1.0 / hz


	var op: = _operator_of(_spawn_squad(0, 0, home, [SoldierClass.Kind.DRONE]))
	await _settle(null, 20)
	if op == null:
		print("[droneorders] no operator on the DRONE class")
		get_tree().quit(1)
		return


	op.auto_enabled = false
	var tank: = spawn_rts_vehicle(1, op.body.global_position + axis * 90.0, 
		Vehicle.Kind.TANK)


	tank.set_physics_process(false)
	tank.set_process(false)
	var hp0: float = tank.hp
	var took: bool = op.body.brain.attack(tank)
	_expect(took, "A: the operator takes the attack order", 1.0 if took else 0.0, 
		1.0, 1.0)
	_expect(op.target == tank, "A: ...as an order for his aircraft", 
		1.0 if op.target == tank else 0.0, 1.0, 1.0)



	var a_drone: FPVDrone = null
	var a_launched: = false
	var a_ordered: = false
	var a_closest: = 1000000000.0
	var a_t: = 0.0
	var a_launch_t: = -1.0
	var a_strike: = -1.0
	var a_moved: = 0.0
	var limit: = int(150.0 * hz)
	var f: = 0
	while f < limit:
		await get_tree().physics_frame
		f += 1
		a_t += dt
		if is_instance_valid(tank) and not tank.dead:
			tank.global_position += side * 4.0 * dt
			a_moved += 4.0 * dt
		if not a_launched and op.flying != null and is_instance_valid(op.flying):
			a_drone = op.flying
			a_launched = true
			a_launch_t = a_t
			a_ordered = a_drone.ordered == tank
		if a_launched:
			if is_instance_valid(a_drone) and a_drone.live:
				if is_instance_valid(tank):
					a_closest = minf(a_closest, a_drone.global_position.distance_to(
						a_drone._aim_point_of(tank)))
			else:
				a_strike = a_t - a_launch_t
				break
	await _settle(null, 3)
	var a_lost: float = hp0 - (tank.hp if is_instance_valid(tank) else 0.0)
	print("[droneorders] A attack order: took=%s ordered=%s; first aircraft closest %.2f m to the hull, went off %.1f s after launch, tank drove %.0f m; hull hp %.0f -> lost %.0f"
		%[took, a_ordered, a_closest, a_strike, a_moved, hp0, a_lost])
	_expect(a_launched, "A: an aircraft left the ground", 1.0 if a_launched
		else 0.0, 1.0, 1.0)
	_expect(a_ordered, "A: ...sent at the tank by name", 1.0 if a_ordered else 0.0, 
		1.0, 1.0)


	_check("A: closest approach to the moving hull, m", a_closest, 0.0, 
		FPVDrone.STRIKE * FPVDrone.VEHICLE_STRIKE + FPVDrone.DIVE_SPEED * dt)
	_check("A: hull hp the first aircraft took", a_lost, 1.0, hp0)
	if is_instance_valid(tank):
		tank.queue_free()
	await _settle(null, 5)


	var op_b: = _operator_of(_spawn_squad(0, 1, home + side * 10.0, 
		[SoldierClass.Kind.DRONE]))
	await _settle(null, 20)
	op_b.auto_enabled = false
	var centre: = op_b.body.global_position + axis * 70.0
	var foe_sq: = _spawn_squad(1, 1, centre + side * 40.0, [SoldierClass.Kind.RIFLEMAN])
	await _settle(null, 5)
	var foe: Soldier = foe_sq.members[0].body

	foe.brain.suspended = true
	foe.halt()
	var foe_off: = Vector2(foe.global_position.x - centre.x, 
		foe.global_position.z - centre.z).length()
	op_b.launch_at(centre, FPVDrone.COMMIT * 2.0)
	var b_drone: FPVDrone = null
	var b_launch_t: = -1.0
	var b_found: = -1.0
	var b_near: = 1000000000.0
	var b_t: = 0.0
	f = 0
	while f < limit:
		await get_tree().physics_frame
		f += 1
		b_t += dt
		if b_drone == null and op_b.flying != null and is_instance_valid(op_b.flying):
			b_drone = op_b.flying
			b_launch_t = b_t
		if b_drone == null:
			continue
		if not is_instance_valid(b_drone) or not b_drone.live:
			break
		if b_found < 0.0 and b_drone._target == foe:
			b_found = b_t - b_launch_t
		if is_instance_valid(foe):
			b_near = minf(b_near, b_drone.global_position.distance_to(
				foe.chest_position()))
	print("[droneorders] B search: foe %.0f m from the middle of an %.0f m circle; found %.1f s after launch; closest %.2f m"
		%[foe_off, FPVDrone.COMMIT * 2.0, b_found, b_near])
	_check("B: seconds from launch to picking him out", b_found, 0.0, 30.0)
	_check("B: closest approach to him, m", b_near, 0.0, FPVDrone.AIMED_AT)
	await _settle(null, 5)


	var op_c: = _operator_of(_spawn_squad(0, 2, home - side * 10.0, 
		[SoldierClass.Kind.DRONE]))
	await _settle(null, 20)
	op_c.auto_enabled = false
	op_c.launch_at(op_c.body.global_position + axis * 140.0, 26.0)
	var c_drone: FPVDrone = null
	var c_flown: = 0.0
	f = 0
	while f < limit:
		await get_tree().physics_frame
		f += 1
		if c_drone == null and op_c.flying != null and is_instance_valid(op_c.flying):
			c_drone = op_c.flying
		if c_drone != null and is_instance_valid(c_drone)\
		and c_drone.state >= FPVDrone.State.TRANSIT:
			c_flown += dt
			if c_flown >= 3.0:
				break
	var c_armed: = c_drone != null and is_instance_valid(c_drone) and c_drone.live
	var c_from: = c_drone.global_position if c_armed else Vector3.ZERO
	op_c.body.take_damage(op_c.body.hp + 200.0, null)
	var c_lost_at: = -1
	var c_fall: = 0.0
	var c_last: = c_from
	f = 0
	while f < int(20.0 * hz):
		await get_tree().physics_frame
		f += 1
		if not c_armed or not is_instance_valid(c_drone):
			break
		if c_lost_at < 0 and not c_drone.live:
			c_lost_at = f
		if c_lost_at >= 0:
			c_fall += dt
		c_last = c_drone.global_position
	var still_up: = c_armed and is_instance_valid(c_drone) and c_drone.live
	print("[droneorders] C pilot killed: link lost after %d frame(s); fell %.1f s, drifted %.1f m from %.1f m up; still flying: %s"
		%[c_lost_at, c_fall, Vector2(c_last.x - c_from.x, c_last.z - c_from.z).length(), 
			c_from.y, still_up])
	_expect(c_armed, "C: an aircraft was up and armed when he died", 
		1.0 if c_armed else 0.0, 1.0, 1.0)
	_check("C: frames from his death to losing the link", float(c_lost_at), 
		1.0, 2.0)
	_check("C: seconds falling before it went in", c_fall, 0.2, 
		FPVDrone.CRASH_MAX + 0.5)

	print("[droneorders] %s" % ("ALL CHECKS PASSED" if _checks_failed == 0
		else "%d CHECK(S) FAILED" % _checks_failed))
	get_tree().quit(1 if _checks_failed > 0 else 0)


func _operator_of(sq: Squad) -> DroneOperator:
	for m in sq.members:
		if m.body.drone_op != null:
			return m.body.drone_op
	return null


const ARMOUR_SCRIPT: = [[6.0, -9.0], [16.0, -34.0], [30.0, 26.0]]
const ARMOUR_KILL_AT: = 38.0
var _at_t: = 0.0
var _at_step: = 0


func _tick_armour_test(delta: float) -> void :
	var was: = _at_t
	_at_t += delta
	if was < ARMOUR_KILL_AT and _at_t >= ARMOUR_KILL_AT:
		for v in vehicles:
			if is_instance_valid(v) and v.kind == Vehicle.Kind.APC:
				v.take_blast(Vehicle.MAX_HP * 2.0, v.global_position)
				print("[armourtest] t=%.0f knocked the APC out" % _at_t)
	if _at_step >= ARMOUR_SCRIPT.size():
		return
	var step: Array = ARMOUR_SCRIPT[_at_step]
	if _at_t < float(step[0]):
		return
	_at_step += 1
	var back: float = step[1]
	for v in vehicles:
		if not is_instance_valid(v):
			continue


		var along: = - v.global_transform.basis.z
		along.y = 0.0
		v.order_to(v.global_position + along.normalized() * back)
	print("[armourtest] t=%.0f order %+.0f m along the hull axis" % [_at_t, back])


func _scale_man(id: String, at: Vector3, sq: Squad = null, 
		slot: CoverPoint = null) -> Soldier:
	var s: = Soldier.new()
	s.name = id
	add_child(s)
	s.setup(_model, _anims, 0, self, SoldierClass.make(SoldierClass.Kind.RIFLEMAN))
	s.global_position = Vector3(at.x, 0.0, at.z)
	s.desired_facing = Vector3.FORWARD
	if sq != null:
		var brain: = _attach_brain(s, sq)
		soldiers.append(s)
		if slot != null:
			brain.take_order(slot.position, slot)
	return s





func _test_solid(centre: Vector3, size: Vector3) -> void :
	var body: = StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = centre
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.add_child(cs)
	add_child(body)


func _spawn_pose_test() -> void :
	var o: = Vector3(70, 0, 0)
	_cam_pivot.position = o + _pending_at if _pending_at != Vector3.ZERO else o + Vector3(1.0, 0, 3.6)
	if not _zoom_set:
		_cam_zoom = 11.0
	_apply_camera()

	var plate: = MeshInstance3D.new()
	var pm: = BoxMesh.new()


	pm.size = Vector3(30, 0.4, 46)
	plate.mesh = pm
	plate.position = o + Vector3(0, -0.2, -12.0)
	var pmat: = StandardMaterial3D.new()
	pmat.albedo_color = Arena.COL_FLOOR
	plate.material_override = pmat
	add_child(plate)

	var pbody: = StaticBody3D.new()
	pbody.collision_layer = 1
	pbody.collision_mask = 0
	pbody.position = plate.position
	var pcs: = CollisionShape3D.new()
	var pbs: = BoxShape3D.new()
	pbs.size = pm.size
	pcs.shape = pbs
	pbody.add_child(pcs)
	add_child(pbody)

	_test_box(o + Vector3(-3.0, 0, 2.0), Vector3(6.0, Arena.LOW, 1.0))
	_test_box(o + Vector3(5.0, 0, 2.0), Vector3(6.0, Arena.HIGH, 0.9))



	var specs: = [
		{"pos": o + Vector3(-8.6, 0, 5.0), "crouch": 0.0, "lean": Vector3.ZERO}, 
		{"pos": o + Vector3(-7.0, 0, 5.0), "crouch": 1.0, "lean": Vector3.ZERO}, 
		{"pos": o + Vector3(-3.0, 0, 3.16), "crouch": 1.0, "lean": Vector3.ZERO}, 

		{"pos": o + Vector3(1.4, 0, 5.4), "crouch": 0.0, "lean": Vector3.ZERO, "down": true}, 
		{"pos": o + Vector3(4.2, 0, 5.6), "crouch": 0.0, "lean": Vector3.ZERO, "down": true}, 

		{"pos": o + Vector3(2.55, 0, 3.11), "crouch": 0.0, "lean": Vector3.ZERO}, 

		{"pos": o + Vector3(7.45, 0, 3.11) + Vector3(CoverPoint.STEP_OUT, 0, 0), 
			"crouch": 0.0, "lean": Vector3(1, 0, 0)}, 
	]



	var kinds: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, 
		SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.MEDIC, 
		SoldierClass.Kind.SUPPORT, SoldierClass.Kind.RIFLEMAN, 
		SoldierClass.Kind.LMG]
	for i in specs.size():
		var sp: Dictionary = specs[i]
		var s: = Soldier.new()
		s.name = "Pose%d" % i


		s.is_leader = i % 2 == 1
		add_child(s)
		s.setup(_model, _anims, i % 2, self, 
			SoldierClass.make(kinds[i % kinds.size()]))
		s.global_position = sp.pos
		s.desired_facing = Vector3(0, 0, -1)
		s.rotation.y = 0.0
		s.set_stance(sp.crouch)
		s.crouch_amount = sp.crouch
		if sp.lean != Vector3.ZERO:
			s.set_lean(sp.lean, 1.0)
			s.lean_amount = 1.0
		s.aim(sp.pos + Vector3(0, 1.4, -18), 0.1)
		if sp.get("down", false):
			s.take_damage(999.0, null)
		soldiers.append(s)



	var cas: = Soldier.new()
	cas.name = "DragBody"
	add_child(cas)
	cas.setup(_model, _anims, 1, self)
	cas.global_position = o + Vector3(-6.0, 0, 8.0)
	cas.take_damage(999.0, null)
	soldiers.append(cas)

	var med: = Soldier.new()
	med.name = "DragMedic"
	add_child(med)
	med.setup(_model, _anims, 0, self)
	med.global_position = o + Vector3(-6.0, 0, 8.0) - Vector3(0, 0, Soldier.DRAG_TRAIL)
	soldiers.append(med)
	_pt_drag = [med, cas]



	var pat: = Soldier.new()
	pat.name = "HealBody"
	add_child(pat)
	pat.setup(_model, _anims, 1, self)
	pat.global_position = o + Vector3(3.0, 0, 7.4)
	pat.take_damage(999.0, null)
	pat.being_healed = true
	soldiers.append(pat)

	var doc: = Soldier.new()
	doc.name = "HealMedic"
	add_child(doc)
	doc.setup(_model, _anims, 0, self)
	doc.global_position = o + Vector3(3.0, 0, 8.6)
	soldiers.append(doc)
	_pt_medic = [doc, pat]




	var sup: = Soldier.new()
	sup.name = "CrateCarrier"
	add_child(sup)
	sup.setup(_model, _anims, 0, self, SoldierClass.make(SoldierClass.Kind.SUPPORT))
	sup.global_position = o + Vector3(-11.0, 0, 2.0)
	sup.desired_facing = Vector3(0, 0, -1)
	sup.rotation.y = 0.0
	soldiers.append(sup)
	give_crate(sup)

	_spawn_signal_test(o)
	_spawn_run_test(o)
	_spawn_blast_test(o)









func _spawn_signal_test(o: Vector3) -> void :


	var kinds: = [
		SoldierPose.Sign.ENEMY_AHEAD, SoldierPose.Sign.SUPPRESS, 
		SoldierPose.Sign.FLANK_LEFT, SoldierPose.Sign.FLANK_RIGHT, 
		SoldierPose.Sign.MOVE_UP, SoldierPose.Sign.HALT, 
		SoldierPose.Sign.GET_DOWN, SoldierPose.Sign.RALLY, 
		SoldierPose.Sign.COVER_ME, SoldierPose.Sign.LISTEN, 
		SoldierPose.Sign.AMMO, SoldierPose.Sign.CASUALTY, 
		SoldierPose.Sign.WEDGE, 
	]
	_pt_signals.clear()
	for i in kinds.size():
		var s: = Soldier.new()
		s.name = "Sign%d" % i
		add_child(s)
		s.setup(_model, _anims, i % 2, self)
		s.global_position = o + Vector3(-9.0 + float(i) * 1.7, 0, -8.0)
		s.desired_facing = Vector3(0, 0, -1)
		s.rotation.y = 0.0
		soldiers.append(s)




		_pt_signals.append({"who": s, "kind": kinds[i]})




	_pt_flinch.clear()
	for i in 2:
		var s2: = Soldier.new()
		s2.name = "Flinch%d" % i
		add_child(s2)
		s2.setup(_model, _anims, i, self)
		s2.global_position = o + Vector3(-11.6 + float(i) * 1.7, 0, -8.0)
		s2.desired_facing = Vector3(0, 0, -1)
		s2.rotation.y = 0.0
		soldiers.append(s2)

		_pt_flinch.append({"who": s2, "power": 1.0 if i == 0 else 0.25})


	var cr: = Soldier.new()
	cr.name = "Crawler"
	add_child(cr)
	cr.setup(_model, _anims, 1, self)
	cr.global_position = o + Vector3(-9.0, 0, -4.4)
	cr.desired_facing = Vector3(1, 0, 0)
	cr.rotation.y = - PI * 0.5
	cr.take_damage(999.0, null)
	soldiers.append(cr)
	_pt_crawler = cr





func _spawn_run_test(o: Vector3) -> void :
	_pt_runners.clear()
	for i in 4:
		var s: = Soldier.new()
		s.name = "Run%d" % i
		add_child(s)
		s.setup(_model, _anims, i % 2, self)



		s.run_style = i
		s._pose.run_style = i
		var lane: = o + Vector3(-9.0 + float(i) * 2.4, 0, -22.0)
		s.global_position = lane
		soldiers.append(s)
		_pt_runners.append({"who": s, "a": lane, "b": lane + Vector3(0, 0, 8.0), 
			"to_b": true})









func _spawn_blast_test(o: Vector3) -> void :
	_pt_blast.clear()
	for i in 2:
		var s: = Soldier.new()
		s.name = "Blast%d" % i
		add_child(s)
		s.setup(_model, _anims, i, self)
		var home: = o + Vector3(-8.0, 0, -29.0 - float(i) * 3.2)
		s.global_position = home
		s.desired_facing = Vector3(0, 0, -1)
		s.rotation.y = 0.0
		soldiers.append(s)


		_pt_blast.append({"who": s, "home": home, 
			"at": home + Vector3(-1.5, 0.3, 0.0)})





func _tick_signal_demo(delta: float) -> void :



	for d in _pt_signals:
		var s: Soldier = d.who
		if s.signalling():
			continue




		s.signal_to(d.kind, s.global_position + Vector3(1.7, 1.15, 0.0), true)

	_pt_flinch_t -= delta
	if _pt_flinch_t <= 0.0:
		_pt_flinch_t = 1.3
		for d in _pt_flinch:
			var s2: Soldier = d.who
			s2.flinch_at(d.power, s2.global_position + Vector3(-3.0, 0, -1.5))

	if _pt_crawler != null and is_instance_valid(_pt_crawler):



		_pt_crawler.downed_t = _pt_crawler.crawl_wait
		if not _pt_crawler.crawling:
			var here: = _pt_crawler.global_position
			var far: = Vector3(70.0, 0, 0) + Vector3(6.0, 0, -4.4)
			var near: = Vector3(70.0, 0, 0) + Vector3(-9.0, 0, -4.4)
			_pt_crawler.start_crawl(near if here.distance_to(far) < 2.5 else far)





func _tick_blast_demo(delta: float) -> void :
	_pt_blast_t -= delta
	for d in _pt_blast:
		var s: Soldier = d.who


		if not s.blast_helpless() and s.stagger > 0.0 and not s.is_moving():
			var p: = PackedVector3Array()
			p.append(d.home)
			s.follow(p, Soldier.WALK_SPEED)
	if _pt_blast_t > 0.0:
		return
	_pt_blast_t = 8.0
	for d in _pt_blast:
		var s2: Soldier = d.who


		if s2.dead or s2.downed:
			continue
		s2.hp = Soldier.MAX_HP
		s2.global_position = d.home
		s2.knock_back(d.at, 8.4, true)



func _tick_run_demo(_delta: float) -> void :
	for d in _pt_runners:
		var s: Soldier = d.who
		if s.is_moving():
			continue
		d.to_b = not d.to_b
		var to: Vector3 = d.b if d.to_b else d.a
		var p: = PackedVector3Array()
		p.append(to)
		s.follow(p, Soldier.RUN_SPEED)


func _test_box(base: Vector3, size: Vector3) -> void :
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = base + Vector3(0, size.y * 0.5, 0)
	var m: = StandardMaterial3D.new()
	m.albedo_color = Arena.COL_WALL
	m.roughness = 0.9
	mi.material_override = m
	add_child(mi)


func _tick_pose_test(delta: float) -> void :
	_pt_t += delta
	var busy: = {}
	for d in _pt_runners:
		busy[d.who] = true
	for d in _pt_blast:
		busy[d.who] = true
	for s in soldiers:
		if _pt_drag.has(s) or _pt_medic.has(s) or busy.has(s) or s == _pt_crawler:
			continue
		s.aim(s.global_position + Vector3(0, 1.35, -18), delta)
	_tick_drag_demo(delta)
	_tick_medic_demo(delta)
	_tick_blast_demo(delta)
	_tick_signal_demo(delta)
	_tick_run_demo(delta)



	_pt_puff -= delta
	if _pt_puff <= 0.0:
		_pt_puff = 0.22
		_spawn_puff(Vector3(70.0, 0, 0) + Vector3(
			randf_range(2.5, 7.5), randf_range(0.4, 2.2), 2.55), Vector3(0, 0, 1))

	_pt_log -= delta
	if _pt_log <= 0.0:
		_pt_log = 1.0
		for i in soldiers.size():
			var s: Soldier = soldiers[i]
			var h: = s.head_measured_local()
			print("pose%d crouch=%.2f lean=%.2f | node.y=%+.4f floor=%s | head local (x=%+.3f y=%.3f z=%+.3f) | lowest=%+.3f" % [
				i, s.crouch_amount, s.lean_amount, s.global_position.y, 
				str(s.is_on_floor()), h.x, h.y, h.z, s.lowest_drawn_y()])




func _tick_drag_demo(delta: float) -> void :
	if _pt_drag.size() != 2:
		return
	var med: Soldier = _pt_drag[0]
	var cas: Soldier = _pt_drag[1]
	var o: = Vector3(70, 0, 0)

	if not med.is_moving():
		_pt_drag_leg = - _pt_drag_leg
		var dest: = o + Vector3(-6.0, 0, 8.0 + 3.0 * _pt_drag_leg)
		var path: = PackedVector3Array()
		path.append(dest)
		med.follow(path, Soldier.DRAG_SPEED)

	med.set_stance(Soldier.DRAG_CROUCH)
	med.stop_aiming()
	med.drag_target = cas
	cas.being_dragged = true
	var v: = med.velocity
	v.y = 0.0
	if v.length_squared() > 0.3:
		med.face( - v.normalized())
	var facing: = - med.global_transform.basis.z
	var p: = med.global_position + facing * Soldier.DRAG_TRAIL
	p.y = med.global_position.y
	cas.global_position = p
	cas.look_at_from_position(cas.global_position, cas.global_position + facing, Vector3.UP)




func _tick_medic_demo(delta: float) -> void :
	if _pt_medic.size() != 2:
		return
	var doc: Soldier = _pt_medic[0]
	var pat: Soldier = _pt_medic[1]
	_pt_heal = fposmod(_pt_heal + delta / Squad.HEAL_TIME, 1.0)

	doc.set_stance(0.86)
	doc.stop_aiming()
	doc.face(_flat(doc.global_position, pat.global_position))
	doc.heal_target = pat
	doc.heal_progress = _pt_heal


	var right: = doc.global_transform.basis.x
	var facing: = - doc.global_transform.basis.z
	pat.look_at_from_position(pat.global_position, pat.global_position - right, Vector3.UP)
	var want: = doc.global_position + facing * SoldierBrain.TREAT_REACH + Vector3.UP * 0.24
	var shift: = want - pat.wound_point()
	shift.y = 0.0
	pat.global_position += shift
	pat.global_position.y = doc.global_position.y


func _flat(from: Vector3, to: Vector3) -> Vector3:
	var d: = to - from
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.0001 else Vector3.FORWARD




func _team_threats(team: int) -> Array:
	var out: Array = []


	for sq in squads:
		if sq.team == team:
			out.append_array(sq.threat_positions(Squad.STOREY_DECK))
	return out




func _team_centre(team: int) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for s in soldiers:
		if s.team != team or s.dead:
			continue
		c += s.global_position
		n += 1
	return c / float(n) if n > 0 else Vector3.ZERO




func _tick_skirmish(delta: float) -> void :



	if sandbox != null and not sandbox.fighting():
		return















	if studio != null:
		return



	if _menu_backdrop and MenuPicture.enabled:
		return



	if match_over:
		return











	if sandbox != null:
		_round_t += delta
		return
	if _round_over_t >= 0.0:

		if _backdrop_turning:
			return
		_round_over_t -= delta


		var fading: = _menu_backdrop and BackdropFade.enabled
		if fading and _round_over_t < BackdropFade.OUT_S:
			BackdropFade.of(self).set_black(1.0 - maxf(_round_over_t, 0.0) / BackdropFade.OUT_S)
		if _round_over_t <= 0.0:
			round_no += 1
			if fading:
				_backdrop_turning = true
				call_deferred("_next_backdrop_round")
				return
			cfg.map_seed = cfg.map_seed + 1
			_build_world()
			_spawn_round()
		return

	_round_t += delta
	var up: = []
	var live: = 0
	var best: = -1
	for t in cfg.teams:
		var n: = _standing(t)
		up.append(n)
		if n > 0:
			live += 1
			if best < 0 or n > up[best]:
				best = t
	if _round_t > ROUND_TIME_LIMIT:
		if best >= 0:
			score[best] += 1
			winner = best
		_round_over_t = ROUND_PAUSE
	elif live <= 1:
		winner = best
		if best >= 0:
			score[best] += 1
		_round_over_t = ROUND_PAUSE













func begin_sandbox_fight() -> void :
	if Net.puppet():
		_sandbox_command()
		return
	var by_hand: = sandbox != null and sandbox.has_deployed()
	if by_hand:
		sandbox_hold(sandbox.held(), false)
		_round_t = 0.0
		_round_over_t = -1.0
	else:
		_spawn_round()
	_sandbox_command()




	if sandbox != null:
		sandbox.start_general()




	if cfg.auto_battle and not cfg.spectator and ( not by_hand or sandbox.harness_start):
		_begin_intro(cfg.sandbox_spawn(player_team))









func sandbox_deploy_side(team: int, hold: bool, squads_out: Array = []) -> Array:
	if Net.puppet():
		return []
	var s0: = soldiers.size()
	var v0: = vehicles.size()
	var q0: = squads.size()
	var bought: Loadout = _loadout_for(team)
	if bought != null:
		for si in bought.squads.size():
			_spawn_squad(team, si, Vector3.INF, bought.squads[si])
	_spawn_armour(team)
	var out: Array = []
	for i in range(s0, soldiers.size()):
		out.append(soldiers[i])
	for i in range(v0, vehicles.size()):
		out.append(vehicles[i])
	for i in range(q0, squads.size()):
		squads_out.append(squads[i])
	if hold:
		sandbox_hold(out + squads_out, true)
	return out












func sandbox_hold(nodes: Array, on: bool) -> void :
	var mode: = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	for n in nodes:
		if not is_instance_valid(n):
			continue
		if n is Soldier:
			var s: = n as Soldier


			if s.brain != null and is_instance_valid(s.brain) and (on or s.carrier == null):
				s.brain.suspended = on
			for c in [s.mortar_team, s.drone_op]:
				if c != null and is_instance_valid(c):
					c.process_mode = mode
		elif n is Squad:
			var sq: = n as Squad
			sq.process_mode = mode
			if not on:
				sq.objective = default_objective(sq.team, _home(sq.team))
		elif n is Vehicle:
			var v: = n as Vehicle
			v.set_physics_process( not on)
			if on:
				v.player = true
				v.stop()
			else:
				v.player = false

				if v.heli == null and not v.is_battery() and not v.is_digger() and not v.dead:
					v.order_to(default_objective(v.team, _home(v.team)))





















func _sandbox_command() -> void :
	if command != null:
		return
	command = CommandLayer.new()
	command.name = "Command"
	command.spectating = cfg.spectator
	command.team = player_team
	command.force = player_force







	var builds: = not locked or cfg.auto_battle
	command.orders_only = not builds
	if builds:
		command.sandbags = CommandLayer.FREE_BUILD
	command.claim_hulls = true


	command.free_strikes = true
	add_child(command)
	command.setup(self)

























func _tick_rts(delta: float) -> void :
	_round_t += delta
	if match_over:
		return
	var alive: = []
	for t in cfg.teams:
		alive.append(_rts_alive(t))


	var many: = ThreeSides.active(self)
	if many:
		for t in cfg.teams:
			if not alive[t] and not ThreeSides.is_out(t):
				ThreeSides.knock_out(self, t, rts_defeat_reason(t))
	var live: = 0
	var best: = -1
	for t in cfg.teams:
		if alive[t]:
			live += 1
			best = t
	if live > 1:
		return
	match_over = true
	winner = best
	if best >= 0:
		score[best] += 1
	win_reason = ""
	for t in cfg.teams:
		if not alive[t]:
			win_reason = rts_defeat_reason(t)
			break

	if many and ThreeSides.last_out() >= 0:
		win_reason = ThreeSides.why(ThreeSides.last_out())
	print("[rts] %s wins: %s." % [TEAM_NAME[best] if best >= 0 else "nobody", 
		win_reason])








func can_forfeit() -> bool:
	if cfg == null or cfg.spectator or match_over or arena == null or _menu_backdrop:
		return false
	if ReplayPlay.active:
		return false


	if Hunt.on and hunt != null and is_instance_valid(hunt):
		return hunt.may_forfeit(player_team)
	if not cfg.is_rts_like():
		return false
	if Net.is_client() and not cfg.versus and not coop_forfeit:
		return false
	return true






static var coop_forfeit: bool = not UserArgs.args.has("--nocoopforfeit")





func forfeit_match() -> void :
	if not can_forfeit():
		return
	if Net.is_client():
		if command != null:
			command._net_send("@forfeit", [])
		return
	forfeit_side(player_team)







func can_end_battle() -> bool:
	if cfg == null or cfg.mode != MatchConfig.Mode.SANDBOX or match_over\
	or arena == null or _menu_backdrop or sandbox == null or not sandbox.fighting():
		return false
	if Net.is_client() and not cfg.versus:
		return false
	return true


func end_battle() -> void :
	if not can_end_battle():
		return
	if Net.is_client():
		if command != null:
			command._net_send("@end_battle", [])
		return
	end_battle_for(player_team)






func end_battle_for(team: int) -> void :
	if match_over or cfg == null:
		return
	var best: = -1
	var best_k: = -1.0
	var level: = false
	for t in cfg.teams:
		var tally: = auto_tally(t)
		var k: = float(tally.x) / float(maxi(tally.y, 1))
		if k > best_k + 0.001:
			best_k = k
			best = t
			level = false
		elif absf(k - best_k) <= 0.001:
			level = true
	match_over = true
	winner = -1 if level else best
	if winner >= 0 and winner < score.size():
		score[winner] += 1
	win_reason = "%s ended the battle" % TEAM_NAME[clampi(team, 0, TEAM_NAME.size() - 1)]
	print("[sandbox] %s: %s." % [win_reason, 
		("%s holds the field" % TEAM_NAME[winner]) if winner >= 0 else "level"])
	if pause_menu != null and is_instance_valid(pause_menu) and pause_menu.is_open:
		pause_menu.close()






func forfeit_side(team: int) -> void :
	if match_over or cfg == null:
		return

	if Hunt.on and hunt != null and is_instance_valid(hunt):
		hunt.forfeit(team)
		if pause_menu != null and is_instance_valid(pause_menu) and pause_menu.is_open:
			pause_menu.close()
		return

	if rts_give_up(team, "%s forfeited the match" % TEAM_NAME[clampi(team, 0, TEAM_NAME.size() - 1)]):
		if pause_menu != null and is_instance_valid(pause_menu) and pause_menu.is_open:
			pause_menu.close()
		return
	var other: = -1
	for t in cfg.teams:
		if t != team and _rts_alive(t):
			other = t
			break
	if other < 0:
		for t in cfg.teams:
			if t != team:
				other = t
				break
	net_forfeit(other, "%s forfeited the match" % TEAM_NAME[clampi(team, 0, TEAM_NAME.size() - 1)])
	if pause_menu != null and is_instance_valid(pause_menu) and pause_menu.is_open:
		pause_menu.close()





func net_forfeit(win_team: int, reason: String) -> void :
	if match_over:
		return
	match_over = true
	winner = win_team
	if win_team >= 0 and win_team < score.size():
		score[win_team] += 1
	win_reason = reason
	print("[rts] %s wins: %s." % [TEAM_NAME[win_team] if win_team >= 0 else "nobody", reason])






func rts_give_up(team: int, reason: String) -> bool:
	if match_over or cfg == null or not ThreeSides.active(self) or ThreeSides.is_out(team):
		return false
	var others: = 0
	for t in cfg.teams:
		if t != team and not ThreeSides.is_out(t) and _rts_alive(t):
			others += 1
	if others < 2:
		return false
	ThreeSides.knock_out(self, team, reason)
	return true



var _out_tucked: = false




func on_side_out(team: int, _reason: String) -> void :
	if supply != null and supply.has_method(&"on_side_out"):
		supply.on_side_out(team)
	if rts_commander != null and rts_commander.has_method(&"on_side_out"):
		rts_commander.on_side_out(team)


	if team == player_team and not cfg.spectator and command != null and is_instance_valid(command):
		command.out_watching = true


		if fog != null and is_instance_valid(fog):
			fog.reveal_all()
			fog.queue_free()
			fog = null
		if shroud != null and is_instance_valid(shroud):
			shroud.reveal_all()



		if hud != null and is_instance_valid(hud) and not bool(hud.panels_tucked):
			hud.set_panels_tucked(true)
			_out_tucked = bool(hud.panels_tucked)
	PlayLog.note("RTS", "%s is out: %s" % [TEAM_NAME[clampi(team, 0, TEAM_NAME.size() - 1)], _reason])



func _rts_alive(team: int) -> bool:

	if ThreeSides.is_out(team):
		return false
	var men: = _standing(team)
	if men > 0:
		_rts_fielded[team] = true
	if supply == null:
		return men > 0

	if supply.rts_conquest != null:
		return supply.rts_conquest.alive(team, supply.fob_count(team), men, bool(_rts_fielded.get(team, false)))
	return not rts_side_out(supply.had_base(team), supply.fob_count(team), men, 
		bool(_rts_fielded.get(team, false)))




static func rts_side_out(had_base: bool, bases: int, men: int, fielded: bool) -> bool:
	if had_base:
		return bases <= 0
	return fielded and men <= 0



func rts_defeat_reason(team: int) -> String:
	var who: String = TEAM_NAME[team]
	if supply != null and supply.rts_conquest != null:
		return supply.rts_conquest.reason(team)
	if supply != null and supply.had_base(team):
		return "%s has lost its last base" % who
	return "%s has no infantry left and no base" % who





func on_fob_captured(f: Fob, old_team: int) -> void :
	on_sound(null, f.global_position, Sfx.RESUPPLY, false)
	if supply == null:
		return
	if f.team == player_team:
		supply.announce(f.global_position, 
			[["+1", "BASE TAKEN", Color(0.35, 0.92, 0.4)]])
	elif old_team == player_team:
		supply.announce(f.global_position, 
			[["-1", "BASE LOST", Color(1.0, 0.34, 0.26)]])





func _tick_conquest(delta: float) -> void :
	_round_t += delta
	if match_over:
		_round_over_t -= delta
		if _round_over_t <= 0.0:
			round_no += 1
			cfg.map_seed = cfg.map_seed + 1
			_build_world()












			conquest = Conquest.new()
			conquest.name = "Conquest"
			add_child(conquest)
			conquest.setup(self, arena.flags, cfg.teams, cfg.tickets)
			match_over = false
			winner = -1
			_spawn_round()
		return


	for i in range(_reinforce.size() - 1, -1, -1):
		if _round_t < _reinforce[i].at:
			continue
		var team: int = _reinforce[i].team
		_reinforce.remove_at(i)
		if conquest.tickets[team] > 0.0:
			_reinforce_one(team)



	for sq in squads:
		sq.objective = conquest.objective_for(sq.team, sq.centre())

	var lost: = conquest.loser()
	if lost >= 0:
		winner = conquest.leader()
		if winner >= 0:
			score[winner] += 1
		match_over = true
		_round_over_t = ROUND_PAUSE * 2.0














const CORPSE_LINGER: = 18.0

















func _on_soldier_died(who: Soldier) -> void :
	PlayLog.killed(who)
	if match_over:
		return
	_corpse_at[who] = _round_t


	if Defend.i != null:
		Defend.i.man_died(who)
	if supply != null:
		supply.note_man_lost(who.team)

		if supply.rts_conquest != null:
			supply.rts_conquest.man_lost(who)


	if rts_commander != null:
		rts_commander.note_death(who)

	if conquest == null:
		return
	conquest.tickets[who.team] = maxf(0.0, conquest.tickets[who.team] - 1.0)
	_reinforce.append({"team": who.team, "at": _round_t + RESPAWN_DELAY})












func _reap_corpses() -> void :
	var due: Array[Soldier] = []
	for s in _corpse_at.keys():
		if not is_instance_valid(s):
			_corpse_at.erase(s)
			continue


		var age: = _round_t - float(_corpse_at[s])
		if age >= 0.0 and age < CORPSE_LINGER:
			continue
		_corpse_at.erase(s)
		due.append(s)
	if due.is_empty():
		return






	var gone: = {}
	for s: Soldier in due:
		soldiers.erase(s)
		gone[s.get_instance_id()] = true
		for sq in squads:
			sq.forget(s)



	for other in soldiers:
		if other.brain != null:
			other.brain.forget_soldiers(gone)
	for s: Soldier in due:
		s.retire()
		retired.append(s)

		_retired_at[s] = _round_t




func cleanup_seconds() -> float:
	if _cleanup_force >= 0.0:
		return _cleanup_force
	return float(CLEANUP_S[clampi(cleanup_idx, 0, CLEANUP_S.size() - 1)])

















func _tick_cleanup() -> void :
	BridgeWreck.tick(self)
	var linger: = cleanup_seconds()
	if linger <= 0.0:
		return
	var started: = 0
	while _retired_head < retired.size() and started < CLEANUP_BODIES_PER_TICK:
		var s = retired[_retired_head]
		if not is_instance_valid(s):
			_retired_head += 1
			continue
		var age: = _round_t - float(_retired_at.get(s, _round_t))


		if age >= 0.0 and age < linger:
			break
		_retired_head += 1
		_retired_at.erase(s)
		_sink_and_free(s, CLEANUP_BODY_DEPTH, CLEANUP_SINK_BODY)
		started += 1


	if _retired_head >= 32 and _retired_head * 2 >= retired.size():
		var kept: Array[Soldier] = []
		for i in range(_retired_head, retired.size()):
			var r = retired[i]
			if is_instance_valid(r):
				kept.append(r)
		retired = kept
		_retired_head = 0
	while not _wreck_q.is_empty():
		var w: Array = _wreck_q[0]
		var v = w[0]
		if not is_instance_valid(v) or not v.dead or _sinking.has(v):
			_wreck_q.pop_front()
			continue
		var age: = _round_t - float(w[1])
		if age >= 0.0 and age < linger:
			break



		if v._glow != null and is_instance_valid(v._glow):
			break
		_wreck_q.pop_front()
		expire_wreck(v)
		break







func expire_wreck(v: Vehicle) -> void :
	if v == null or not is_instance_valid(v) or _sinking.has(v):
		return
	if net_game != null and Net.tells():
		net_game.vehicles_part.on_expire(v)
	vehicles.erase(v)
	var hull: Vector3 = Vehicle.HULL[v.kind]
	if arena != null and v.wreck_box_id >= 0:
		var r: = arena.remove_box(v.wreck_box_id)
		v.wreck_box_id = -1
		if r.size == Vector2.ZERO:
			var d: = maxf(hull.x, hull.z)
			r = Rect2(v.global_position.x - d * 0.5, v.global_position.z - d * 0.5, d, d)


		if map != null:
			_renav(r)

	if v.cover != null and is_instance_valid(v.cover):
		v.cover.detach(v)
	v.set_physics_process(false)
	v.collision_layer = 0
	v.collision_mask = 0
	_sink_and_free(v, hull.y + 1.0, CLEANUP_SINK_WRECK)




func _sink_and_free(n: Node3D, depth: float, secs: float) -> void :
	_sinking.append(n)
	var tw: = n.create_tween()
	tw.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(n, "global_position:y", n.global_position.y - depth, secs)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(_sunk.bind(n))


func _sunk(n: Node3D) -> void :
	_sinking.erase(n)
	if is_instance_valid(n):
		n.queue_free()



func _reinforce_one(team: int) -> void :
	var target: Squad = null
	var fewest: = 999
	for sq in squads:
		if sq.team != team:
			continue
		var n: int = sq.alive().size()
		if n < fewest:
			fewest = n
			target = sq
	if target == null:
		return
	var home: = _home(team)
	var at: = home + Vector3(randf_range(-3.0, 3.0), 0.0, randf_range(-3.0, 3.0))




	var s: = _make_soldier(team, "%s_r%d" % [TEAM_NAME[team], soldiers.size()], 
		at, _inward(team), SoldierClass.make(_missing_class(target)))
	_attach_brain(s, target)



func _missing_class(sq: Squad) -> int:
	var have: = {}
	for m in sq.alive():
		have[m.body.cls.kind] = true
	for k in SoldierClass.SQUAD_TEMPLATE:
		if not have.has(k):
			return k
	return SoldierClass.Kind.RIFLEMAN


func _set_tags_visible(v: bool) -> void :
	for s in soldiers:
		var lbl: = s.get_node_or_null("Tag") as Label3D
		if lbl:
			lbl.visible = v


func _alive(team: int) -> int:
	var n: = 0
	for s in soldiers:
		if s.team == team and not s.dead:
			n += 1
	return n




func _standing(team: int) -> int:
	var n: = 0
	for s in soldiers:


		if s.team == team and not s.dead and not s.downed and not s.surrendered:
			n += 1
	return n








func _auto_standing(team: int) -> int:
	var n: = _standing(team)
	for v in vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead or v.dressing:
			continue
		var c: VehicleCrew = v.crew
		if c == null or c.seats() == 0 or c.has(0) or c.has(1):
			n += 1
	return n





func auto_tally(team: int) -> Vector2i:
	var a: Army = cfg.sandbox_army(team) if cfg != null else null
	return Vector2i(_auto_standing(team), a.total_men() + a.total_hulls() if a != null else 0)







func large_battle_ai() -> bool:
	return cfg.total_soldiers() >= AI_SCHEDULER_MIN_SOLDIERS\
	or soldiers.size() >= AI_SCHEDULER_MIN_SOLDIERS


func schedule_ai_perception(brain: SoldierBrain) -> bool:

	if TickCrew.phase:
		if not large_battle_ai():
			return false
		TickCrew.note(schedule_ai_perception.bind(brain))
		return true
	return large_battle_ai() and ai_scheduler.request(
		CombatScheduler.Job.PERCEIVE, brain)


func schedule_ai_think(brain: SoldierBrain) -> bool:

	if TickCrew.phase:
		if not large_battle_ai():


			if TickCrew.small_minds:
				TickCrew.tally(&"TickCrew.small_thinks")
				TickCrew.note(brain.run_scheduled_think)
				return true
			return false
		TickCrew.note(schedule_ai_think.bind(brain))
		return true
	return large_battle_ai() and ai_scheduler.request(
		CombatScheduler.Job.THINK, brain)


func schedule_ai_path(brain: SoldierBrain) -> bool:

	if TickCrew.phase:
		if not large_battle_ai():

			if TickCrew.small_minds:
				TickCrew.note(brain.run_scheduled_path)
				return true
			return false
		TickCrew.note(schedule_ai_path.bind(brain))
		return true
	var enabled: = large_battle_ai()
	if map != null:
		map.mass_pathing = enabled
	if enabled:
		return ai_scheduler.request(CombatScheduler.Job.PATH, brain)






	if TacticalMap.sync_ration_on and map != null\
	and map.sync_spent_us >= TacticalMap.SYNC_PATH_BUDGET_US:
		return ai_scheduler.request(CombatScheduler.Job.PATH, brain)
	return false





func mass_ai_hz(job: int, preferred_hz: float) -> float:
	return ai_scheduler.sustainable_hz(job, preferred_hz, 
		maxi(_ai_active_population, 1))

func _physics_process(delta: float) -> void :



	_car_chain = 0
	if _animcheck:
		return
	if _posetest:
		_tick_pose_test(delta)
		return
	if _cartest:
		return
	if _armourtest:




		_tick_armour_test(delta)
		return





	if _upcheck or _blastcheck:
		return
	if arena == null:
		return
	sim_time += delta

	LorryBudget.tick(self, delta)

	if Net.puppet():

		_tick_live_hz()
		_physics_puppet(delta)


		if Soldier.pup_crew_on and (TickCrew.on or TickCrew.owed()):
			TickCrew.run(self, delta)
		return
	_tick_live_hz()
	var physics_t: = _prof_begin()
	if _prof_on:

		TickSplit.tick_begin(physics_t)
		if _phys_cb_start_us == 0:
			_phys_cb_start_us = physics_t
		if _tick_end == null:
			_tick_end = TickEnd.new()
			_tick_end.name = "TickEnd"
			_tick_end.game = self
			add_child(_tick_end)
		elif _tick_end.get_index() != get_child_count() - 1:
			move_child(_tick_end, get_child_count() - 1)
		var tmk: = _prof_begin()
		_tick_marks()
		_prof_end(&"prof_marks", tmk)



	var tfo: = _prof_begin()
	_tick_forts(delta)
	_prof_end(&"forts", tfo)


	QuietField.tick(self, delta)








	if _combat_bench_started:
		_tick_combat_bench_behaviour(delta)
	var mass_ai: = large_battle_ai()
	if map != null:


		map.sync_spent_us = 0
	if mass_ai and map != null:














		var target_ms: = _sim_target_ms()
		map.fine_budget = TacticalMap.FINE_PER_FRAME


		map.fine_spent_us = 0
		map.veh_budget = TacticalMap.VEH_PER_FRAME
		if _frame_ema_ms > target_ms:
			map.fine_budget = 1
		elif _frame_ema_ms > target_ms * 0.8:
			map.fine_budget = 2
	_danger_t -= delta
	if _danger_t <= 0.0:
		_danger_t = DANGER_INTERVAL / float(maxi(cfg.teams, 1))
		_danger_team = (_danger_team + 1) % maxi(cfg.teams, 1)































		map.queue_danger_update(_danger_team, _team_threats(_danger_team), 
			_team_centre(_danger_team))




	_danger_owed += 1
	if _danger_owed >= 2:
		_danger_owed -= 1
		var td: = _prof_begin()
		map.step_danger_updates()
		_prof_end(&"danger", td)
		count_tick_fallback(&"danger")
	var t1: = _prof_begin()
	map.decay_fire(delta)
	_prof_end(&"decay", t1)
	var t2: = _prof_begin()
	_rebuild_neighbours()
	_stamp_hull_neighbours()
	_stamp_grenade_neighbours()
	_prof_end(&"bins", t2)




	if melee != null:
		var tm: = _prof_begin()
		melee.tick(delta)
		_prof_end(&"melee", tm)



	if surrender != null:
		var tsr: = _prof_begin()
		surrender.tick(delta)
		_prof_end(&"surrender", tsr)


	if IED_FIELD.live(self):
		var tie: = _prof_begin()
		IED_FIELD.tick_of(self, delta)
		_prof_end(&"ied", tie)


	if (mass_ai or ai_scheduler.pending_count(CombatScheduler.Job.PATH) > 0)\
	and not _ai_drain_pending:
		_ai_drain_pending = true
		_ai_drain_queued_us = Time.get_ticks_usec()
	var tpx: = _prof_begin()
	_update_soldier_px()
	_prof_end(&"soldier_px", tpx)




	if audio != null:
		audio.listener_at = _cam_pivot.position
		audio.zoom = _cam_zoom
	if _lights != null:
		_lights.listener_at = _cam_pivot.position

	if _ricochets != null:
		_ricochets.listener_at = _cam_pivot.position





	_sound_prune_t -= delta
	if _sound_prune_t <= 0.0:
		_sound_prune_t = 8.0
		_sound_seen.clear()




	var ttr: = _prof_begin()
	if arena != null and arena.tracks != null:
		arena.tracks.flush(delta)
	_prof_end(&"track_flush", ttr)

	var tgr: = _prof_begin()
	_track_grenades()
	_track_crates()
	_prof_end(&"nade_track", tgr)
	var tar: = _prof_begin()
	if _drivecheck:
		_tick_drive_check(delta)
	else:
		_track_armour(delta)
	_prof_end(&"armour_track", tar)
	var trp: = _prof_begin()
	_reap_corpses()
	_prof_end(&"reap", trp)


	var tcl: = _prof_begin()
	_tick_cleanup()
	_prof_end(&"cleanup", tcl)



	var trv: = _prof_begin()
	if roof_view != null:
		roof_view.update(delta)
	_prof_end(&"roof_view", trv)



	if not _failing.is_empty():
		_tick_failing(delta)

	if trench_mode != null:
		pass
	elif survival != null:


		_round_t += delta
	elif royale != null:
		_round_t += delta
	elif hunt != null:
		_round_t += delta
	elif campaign != null:


		_round_t += delta
	elif operation != null:






		_round_t += delta
	elif supply != null:












		var trt: = _prof_begin()
		_tick_rts(delta)
		_prof_end(&"mode_tick", trt)
	elif conquest != null:
		_tick_conquest(delta)
	elif not _dronecheck and not _droneorders:






		_tick_skirmish(delta)

	if debug_view:
		_draw_debug()
	if anim_view:
		_draw_anim_tags()

	if _trace and soldiers.size() > 0:
		var s: Soldier = soldiers[0]
		var p: = s.global_position
		var step: = p.distance_to(_trace_prev) if _trace_prev != Vector3.INF else 0.0
		_trace_prev = p
		var v: = Vector3(s.velocity.x, 0.0, s.velocity.z)
		var loc: = s.global_transform.basis.inverse() * v

		print("trace step=%.4f (max %.4f)  speed=%.2f  local(strafe=%+.2f fwd=%+.2f)  state=%s" % [
			step, v.length() * delta + 0.02, v.length(), loc.x, - loc.z, 
			(s.brain.state_name() if s.brain else "?")])

	if _log:
		_log_t -= delta
		if _log_t <= 0.0:
			_log_t = 2.0
			var log_t: = _prof_begin()
			_print_status()
			_prof_end(&"log", log_t)
	_prof_end(&"game_physics", physics_t)


	if TickCrew.on or TickCrew.owed():
		TickCrew.run(self, delta)








const BELOW_STUCK_S: = 5.0
const BELOW_STUCK_M: = 0.6
var _below_track: = {}
var _below_still_s: = {}


func _print_below_status() -> void :
	var now: = _round_t
	for team in cfg.teams:
		var n: = 0
		var rungs: = 0
		var moving: = 0
		var stuck: = 0
		var nopath: = 0
		var why: = {}
		var cells_seen: = {}
		var detail: = []
		for s in soldiers:
			if not is_instance_valid(s) or s.dead or s.downed or not s.below or s.team != team:
				continue
			n += 1
			if s.ladder != Soldier.Ladder.NONE:
				rungs += 1
				continue
			cells_seen[tunnels.cell_of(s.global_position)] = true
			var has_path: bool = s.path_index < s.path.size()
			var tr: Array = _below_track.get(s, [])
			if tr.is_empty():
				tr = [s.global_position, now]
				_below_track[s] = tr
			var p: Vector3 = s.global_position
			if p.distance_to(tr[0]) > BELOW_STUCK_M:
				tr[0] = p
				tr[1] = now
			var since: float = now - float(tr[1])
			var st: String = s.brain.state_name() if s.brain != null else "lent"
			var bad: = false
			if has_path:
				moving += 1
				if since > BELOW_STUCK_S:
					stuck += 1
					bad = true
					_below_still_s[team] = float(_below_still_s.get(team, 0.0)) + 2.0
					why[st] = int(why.get(st, 0)) + 1
			elif since > BELOW_STUCK_S and s.brain != null and s.brain.state == SoldierBrain.State.ADVANCE\
			and _below_wants(s.brain):
				nopath += 1
				bad = true
				why["nopath:" + st] = int(why.get("nopath:" + st, 0)) + 1
			if bad and detail.size() < 4 and s.brain != null:
				var b: SoldierBrain = s.brain
				var goal: Vector3 = b._path_goal
				var wp: Vector3 = s.path[s.path_index] if has_path else Vector3.INF
				detail.append("%s[%s sq=%s ord=%s obj=%s goal=%s%s fail=%d legs=%d cell=%s ch=%s wp=%s%s%s]" % [
					s.name, st, 
					Squad.CMD_NAME[b.squad.cmd] if b.squad != null and b.squad.cmd < Squad.CMD_NAME.size() else "?", 
					_storey_word(b.order_at), _storey_word(b.objective), _storey_word(goal), 
					("@%.0fm" % Vector2(goal.x - s.global_position.x, goal.z - s.global_position.z).length()) if goal != Vector3.INF else "", 
					b._path_fail_streak, s.path.size() - s.path_index, str(tunnels.cell_of(s.global_position)), 
					str(tunnels.in_channel(s.global_position, 0.0)), 
					_storey_word(wp), 
					("@%.1fm" % s.global_position.distance_to(wp)) if wp != Vector3.INF else "", 
					(" wp_in_ch=%s" % str(tunnels.in_channel(wp, 0.0))) if wp != Vector3.INF and wp.y < TunnelNet.BELOW_Y else ""]
					+ " spd=%.1f v=%.2f y=%.1f floor=%s sup=%.2f ent=%s stn=%s thr=%s dig=%s carry=%s" % [
						s.move_speed, Vector2(s.velocity.x, s.velocity.z).length(), s.global_position.y, 
						str(s.is_on_floor()), s.suppression, str(s.cover_entry_active()), str(s.keeping_station()), 
						str(s.throwing), str(s.digging), str(s.carrier != null)])
		if n == 0:
			continue
		print("[below] %-5s n=%d rungs=%d moving=%d stuck=%d nopath=%d cells=%d still_s=%.0f why=%s %s" % [
			TEAM_NAME[team % TEAM_NAME.size()], n, rungs, moving, stuck, nopath, cells_seen.size(), 
			float(_below_still_s.get(team, 0.0)), str(why), " ".join(detail)])
	for k in _below_track.keys():
		if not is_instance_valid(k) or k.dead or not k.below:
			_below_track.erase(k)




func _below_wants(b: SoldierBrain) -> bool:
	if b._path_fail_streak <= 0:
		return false
	var to: Vector3 = b.order_at if b.has_order() else b.objective
	if to == Vector3.INF or to == Vector3.ZERO:
		return false
	var p: Vector3 = b.body.global_position
	return Vector2(to.x - p.x, to.z - p.z).length() > (5.0 if b.has_order() else 8.0)



func _storey_word(p: Vector3) -> String:
	if p == Vector3.INF or p == Vector3.ZERO:
		return "-"
	return "dn" if p.y < TunnelNet.BELOW_Y else "up"










func _armour_line() -> String:
	if vehicles.is_empty():
		return ""
	var alive: = 0
	for v in vehicles:
		if is_instance_valid(v) and not v.dead:
			alive += 1
	var rolling: = 0
	var laid: = 0
	var snagged: = 0
	for v in vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		if v.has_orders():
			rolling += 1
		if v.engaging():
			laid += 1
		if v.is_snagged():
			snagged += 1
	var escort: = 0
	var hunting: = 0
	for s in soldiers:
		if s.brain == null or not is_instance_valid(s.brain):
			continue
		if s.brain.cp != null and s.brain.cp.carrier != null:
			escort += 1
		if s.brain.hunting_armour():
			hunting += 1




	var worst: = 1.0
	for v in vehicles:




		if is_instance_valid(v) and not v.dead:
			worst = minf(worst, v.hp / maxf(v.max_hp(), 1.0))



	var mg: = 0



	var tows: = 0
	for v in vehicles:
		if is_instance_valid(v):
			mg += v.rounds_fired()
			tows += v.tows_fired





	var carried: = 0
	for v in vehicles:
		if is_instance_valid(v) and not v.dead:
			carried += v.carrying()
	return (" armour=%d/%d mov=%d stuck=%d tgt=%d shl=%d mg=%d tow=%d esc=%d hunt=%d"
		+ " car=%d lift=%d roof=%d hp=%.0f%% brk=%d crush=%d/%d ric=%d/%d"
		+ " drown=%d/%d%s") % [
		alive, vehicles.size(), rolling, snagged, laid, shells_fired, mg, tows, escort, 
		hunting, carried, men_lifted, men_on_roof, worst * 100.0, blast_kills, 
		crush_kills, crushes, plate_deflects, plate_hits, _drowned, 
		_drowned_men, _grad_line() + _pit_line() + _wall_line() + _tower_line() + _bunker_line()]














































func apply_rts_live(id: String, before: float) -> void :
	var s: = RtsSettings.i()
	match id:
		"start_supply":

			var d: float = float(s.start_supply) - before
			if supply != null and absf(d) > 0.001:
				for team in cfg.teams:
					supply.credit(team, d)
		"ammo_mags_mul":
			reissue_magazines(soldiers)
		"fob_hp":
			rescale_hp(supply.fobs if supply != null else [], before, 
				float(s.fob_hp))
		"facility_hp":
			rescale_hp(supply.facilities if supply != null else [], before, 
				float(s.facility_hp))


















static func reissue_magazines(who: Array) -> void :
	var fresh: Dictionary = {}
	for b in who:
		if not is_instance_valid(b) or b.dead:
			continue
		var k: int = b.cls.kind
		if not fresh.has(k):
			fresh[k] = SoldierClass.make(k).mags
		var want: int = int(fresh[k])
		var had: int = b.cls.mags
		if want == had:
			continue
		b.cls.mags = want




		b.spare_mags = clampi(b.spare_mags + (want - had), 0, want)












static func rescale_hp(list: Array, before: float, now: float) -> void :
	if before <= 0.0 or now <= 0.0 or is_equal_approx(before, now):
		return
	var k: float = now / before
	for f in list:
		if is_instance_valid(f) and f.hp > 0.0:
			f.hp = clampf(f.hp * k, 1.0, now)









func _wall_line() -> String:
	if walls == null:
		return ""
	var t: = walls.tally()
	if t.x <= 0 and t.y <= 0:
		return ""
	return " wall=%d/%dhit" % [t.x, t.y]












func _pit_line() -> String:
	if pits.is_empty():
		return ""
	var done: = 0
	var held: = 0
	var going: = 0
	for p: TankPit in pits:
		if not is_instance_valid(p):
			continue
		if p.built:
			done += 1
		if p.occupant != null and is_instance_valid(p.occupant):
			if p.occupant.hull_down():
				held += 1
			else:
				going += 1
	return " pit=%d/%d in=%d mov=%d" % [done, pits.size(), held, going]






















func _grad_line() -> String:
	var n: = 0
	var msn: = 0
	var rkt: = 0
	var arm: = 0
	var low: = GradLauncher.ROUNDS
	for v in vehicles:
		if not is_instance_valid(v) or v.launcher == null:
			continue
		n += 1
		msn += v.launcher.missions
		rkt += v.launcher.fired
		arm += v.launcher.rearms
		low = mini(low, v.launcher.rounds)
	if n == 0:
		return ""
	return " grad=%d msn=%d rkt=%d arm=%d load=%d" % [n, msn, rkt, arm, low]







var _meshdump: = false


func _dump_meshes() -> void :
	var tally: = {}
	var stack: Array[Node] = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var tris: = 0
		var mesh: Mesh = null
		var mult: = 1
		if n is MultiMeshInstance3D and n.multimesh != null:
			mesh = n.multimesh.mesh
			mult = n.multimesh.instance_count
		elif n is MeshInstance3D:
			mesh = n.mesh
		if mesh == null:
			continue
		for s in mesh.get_surface_count():
			var arr: = MeshRead.arrays(mesh, s)
			if arr.is_empty():
				continue
			var idx: Variant = arr[Mesh.ARRAY_INDEX]
			if idx is PackedInt32Array and (idx as PackedInt32Array).size() > 0:
				tris += (idx as PackedInt32Array).size() / 3
			else:
				var v: Variant = arr[Mesh.ARRAY_VERTEX]
				if v is PackedVector3Array:
					tris += (v as PackedVector3Array).size() / 3


		var key: = String(n.name).rstrip("0123456789")
		if key == "":
			key = n.get_class()
		var owner_name: = key
		if n.get_parent() != null:
			owner_name = "%s/%s" % [String(n.get_parent().name).rstrip("0123456789"), key]
		tally[owner_name] = int(tally.get(owner_name, 0)) + tris * mult
	var rows: = []
	var total: = 0
	for k in tally:
		rows.append([tally[k], k])
		total += int(tally[k])
	rows.sort_custom( func(a, b): return a[0] > b[0])
	print("=== mesh dump: %d triangles in the scene ===" % total)
	for r in rows:
		if r[0] < total / 200:
			continue
		print("  %9d  %5.1f%%  %s" % [r[0], 100.0 * float(r[0]) / maxf(float(total), 1.0), r[1]])















func _print_sandbox_status() -> void :
	var parts: Array = []
	for t in cfg.teams:
		var at: = Vector3.INF
		if arena != null and t < arena.spawns.size():
			at = arena.spawns[t]
		var up: = 0
		for s: Soldier in soldiers:
			if s.team == t and not s.dead and not s.downed:
				up += 1
		parts.append("%s spawn=%s up=%d" % [TEAM_NAME[t % TEAM_NAME.size()], 
			("(%d,%d)" % [int(at.x), int(at.z)]) if at != Vector3.INF else "none", 
			up])
	var apart: = 0.0
	if arena != null and arena.spawns.size() >= 2:
		apart = arena.spawns[0].distance_to(arena.spawns[1])
	print("[sandbox] round=%d phase=%s seed=%d apart=%dm | %s" % [
		round_no, "FIGHT" if sandbox.fighting() else "DEPLOY", cfg.map_seed, 
		int(round(apart)), " | ".join(parts)])


func _print_status() -> void :
	if trench_mode != null:
		_print_trench_status()
	if sandbox != null:
		_print_sandbox_status()



	if rts_commander != null and supply != null:
		for team in cfg.teams:
			print("[rts] %-5s %s" % [TEAM_NAME[team % TEAM_NAME.size()], 
				rts_commander.summary(team)])



			print("[mind] %-5s %s" % [TEAM_NAME[team % TEAM_NAME.size()], 
				rts_commander.mind_summary(team)])
	if tunnels != null:
		_print_below_status()
	var lines: = []
	for team in cfg.teams:
		var counts: = {}
		var tgt: = 0




		var peeks: = 0
		var wrong: = 0
		var gap: = 999.0
		var worst: = 0.0












		var holds: = 0
		var brief: = 0
		var held: = 0.0
		var held_min: = 999.0
		var why: = {}












		var grn_want: = 0
		var grn_in: = 0
		var cqb: = 0
		var cqb_n: = 0
		var dive_n: = 0
		for s in soldiers:
			if s.team != team or s.dead:
				continue
			var br: SoldierBrain = s.brain
			var n: String = br.state_name()
			counts[n] = int(counts.get(n, 0)) + 1
			peeks += br.peek_entries
			gap = minf(gap, br.peek_gap_min)
			holds += br.cover_holds
			brief += br.cover_holds_brief
			held += br.cover_hold_total
			held_min = minf(held_min, br.cover_hold_min)
			for k: String in br.move_why:
				why[k] = int(why.get(k, 0)) + int(br.move_why[k])
			worst = maxf(worst, br.wrong_worst)
			if br.on_wrong_side():
				wrong += 1
			if br.has_target():
				tgt += 1
			cqb_n += br.cqb_nades
			dive_n += s.dives
			if br.trench_fight():
				cqb += 1
			if br.garrisoned():
				grn_want += 1
				if br.in_trench():
					grn_in += 1
		var down: = 0
		var resc: = 0
		var esc: = 0
		var cov: = 0
		var pin: = 0.0
		var nsq: = 0
		var ammo: = 0.0
		var plans: = []


		var rsm_c: = 0
		var rsm_t: = 0
		for sq in squads:
			if sq.team != team:
				continue
			rsm_c += sq.rescue_smokes_called
			rsm_t += sq.rescue_smokes_thrown
			down += sq.casualties()
			resc += sq.rescuer.size()
			esc += sq.escort.size()
			cov += sq.suppressing.size()
			pin += sq.enemy_pinned
			ammo += sq.ammo_state()
			nsq += 1
			plans.append(sq.plan_name())
		var crate_n: = 0
		for c in crates:
			if is_instance_valid(c) and c.team == team:
				crate_n += 1
		lines.append("%s up=%d dn=%d resc=%d/%d pin=%.2f cov=%d am=%2d%% cr=%d sh=%d hi=%d bl=%d hp=%d sm=%d rsm=%d/%d pk=%d gap=%.2f hold=%.1f/%.1f brief=%d/%d why=%s bad=%d badt=%.1f grn=%d/%d cqb=%d qn=%d dv=%d %s %s%s" % [
			TEAM_NAME[team], _standing(team), down, resc, esc, 
			pin / maxf(float(nsq), 1.0), cov, 
			int(ammo / maxf(float(nsq), 1.0) * 100.0), crate_n, 
			shots[team], hits[team], 
			blind_shots[team] if team < blind_shots.size() else 0, 
			hip_shots[team] if team < hip_shots.size() else 0, 
			smoke_laid[team], rsm_c, rsm_t, peeks, 
			(0.0 if gap > 900.0 else gap), 
			held / maxf(float(holds), 1.0), 
			(0.0 if held_min > 900.0 else held_min), brief, holds, 
			str(why), wrong, worst, 
			grn_in, grn_want, cqb, cqb_n, dive_n, 
			str(plans), str(counts), 
			"" if conquest == null else "  tickets=%d flags=%d" % [
				int(conquest.tickets[team]), conquest.held_by(team)]])






	var op_s: = ""
	if operation != null:
		var flags_held: = []
		for t in cfg.teams:
			flags_held.append(operation.held_by(t))
		var breaching: = {}
		var inside: = 0
		for sq in squads:
			if sq.breach != Squad.Breach.NONE:
				var nm: String = Squad.BREACH_NAME[sq.breach]
				breaching[nm] = int(breaching.get(nm, 0)) + 1
		for s in soldiers:
			if not s.dead and not s.downed and arena.building_at(s.global_position) != null:
				inside += 1



		var dists: = []
		for sq in squads:
			if sq.breach == Squad.Breach.NONE or sq.breach_at == Vector3.INF:
				continue
			var best: = 1000000000.0
			var near: = 0
			for m in sq.alive():
				var d: float = m.body.global_position.distance_to(sq.breach_at)
				best = minf(best, d)
				if d < Squad.STACK_RANGE:
					near += 1
			if best < 100000000.0:
				dists.append("%d/%dn" % [int(best), near])

		var cmds: = {}
		for sq in squads:
			var cn: String = Squad.CMD_NAME[sq.cmd]
			cmds[cn] = int(cmds.get(cn, 0)) + 1










		var pts: = []
		for i in operation.conquest.flags.size():
			var f = operation.conquest.flags[i]
			var ring: = []
			for t in cfg.teams:
				ring.append(int(f.present.get(t, 0)))
			var closest: = 1000000000.0
			for s in soldiers:
				if s.dead or s.downed:
					continue
				closest = minf(closest, Vector2(s.global_position.x - f.position.x, 
					s.global_position.z - f.position.z).length())
			pts.append("%s%s/%s@%d%s" % [f.name, 
				str(f.owner) if f.owner >= 0 else "-", 
				"v".join(ring.map( func(n): return str(n))), 
				int(minf(closest, 999.0)), 
				"B" if arena.building_at(f.position) != null else ""])

		op_s = " | OP flags=%s tickets=%s pts=%s left=%.0fs breach=%s cmd=%s d2door=%s indoors=%d" % [
			str(flags_held), str(operation.tickets), " ".join(pts), 
			operation.time_left(), str(breaching), str(cmds), str(dists), inside]

	print("t=%5.1f r%d %s fps=%3d boom=%d rkt=%d%s%s | %s%s" % [
		_round_t, round_no, str(score), Engine.get_frames_per_second(), 
		explosions, rockets_fired, _armour_line(), op_s, 
		" | ".join(lines), _perf_line()])



	if not mortars.is_empty():
		print(_mortar_report())
	var atgm_line: String = ATGM_TEAM.report()
	if atgm_line != "":
		print(atgm_line)
	var recon_line: String = RECON_TEAM.report()

	recon_line += RECON_TEAM.SCOUT_DRONE.report()
	if recon_line != "":
		print("[recon]" + recon_line)
	var hind_line: = _hind_report()
	if hind_line != "":
		print(hind_line)
		var aa_line: = _aa_report()
		if aa_line != "":
			print(aa_line)



	var vault_line: = _vault_report()
	if vault_line != "":
		print(vault_line)


	if melee != null and melee.started > 0:
		print(melee.line())


	if surrender != null and surrender.gave > 0:
		print(surrender.line())
	if interrogation != null and interrogation.answers > 0:
		print(interrogation.line())
	if squad_talk != null and squad_talk.said + squad_talk.heard > 0:
		print(squad_talk.line())

	if shouts != null and shouts.talked > 0:
		print(shouts.line())

	if Soldier.HAND_UP.lies > 0:
		print(Soldier.HAND_UP.line())

	if SoldierBrain.DIRECT.went + SoldierBrain.DIRECT.thrown + SoldierBrain.DIRECT.laid + SoldierBrain.DIRECT.firebase_lays > 0:
		print(SoldierBrain.DIRECT.line())


	if Soldier.ROUND_MEET.RESCUE_GUARD.spared_n > 0:
		print(Soldier.ROUND_MEET.RESCUE_GUARD.line())
	if SoldierBrain.TREAT_WALK.placed > 0:
		print(SoldierBrain.TREAT_WALK.line())

	if Soldier.ROPE_RESCUE.wanted_n > 0 or Soldier.ROPE_RESCUE.started > 0:
		print(Soldier.ROPE_RESCUE.line())


	if not ProneTactics.drops.is_empty():
		var lying: = [0, 0, 0, 0]
		for s in soldiers:
			if not s.dead and not s.downed and s.is_prone() and s.team < lying.size():
				lying[s.team] += 1
		print("[prone] now %d/%d  %s" % [lying[0], lying[1], ProneTactics.census_line()])











func _perf_line() -> String:
	var corpses: = 0
	for s in soldiers:
		if s.dead:
			corpses += 1







	var phys: = FramePacer.physics_ms()
	var proc: = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	return " || men=%d(+%d dead,%d ret) nodes=%d draw=%d prim=%dk vram=%dM phys=%.1f proc=%.1fms %s" % [
		soldiers.size() - corpses, corpses, retired.size() - _retired_head, 
		get_tree().get_node_count(), 
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), 
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, 
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, 
		phys, proc, 
		_frame_ms_line()
			+ (" mv=%d/%d" % [_mass_steps, _mass_slides] if large_battle_ai() else "")
			+ (ai_scheduler.telemetry() if large_battle_ai() else "")
			+ (map.path_telemetry() if map != null and large_battle_ai() else "")
			+ _prof_line() + _spike_line()]












var _prof: = {}
var _prof_frame: = {}
var _prof_on: = false
var _prof_since: = 0


static var prof_statics: = false
static var proj_usec: = 0
static var proj_frame_usec: = 0








var _phys_cb_start_us: = 0
var _phys_cb_end_us: = 0
var _proc_cb_end_us: = 0




const PROC_MARKS: = 12
var _proc_marks: Array = []
var _mark_us: = PackedInt64Array()
var _mark_span: = PackedStringArray()
var _mark_spread_t: = 0
var _win_top_seg: = ""
var _win_top_ms: = 0.0





var _sig_end_us: = 0
var _gp_start_us: = 0
var _win_pre_ms: = 0.0

var _gp_scope_us: = 0
var _win_head_ms: = 0.0

var _gp_end_us: = 0
var _win_body_ms: = 0.0



var _gp_cuts: = PackedInt64Array()
var _win_gp: = PackedFloat32Array()
var _gp_rec: = -1
var _win_gp_rec: = -1

const IDLE_JOB_NAMES: Array[StringName] = [&"crawl", &"vehplan", &"dig", &"reroute", 
	&"mind", &"talk", &"shroud", &"tracks", &"buildmask", &"rats"]
var _idle_top_name: StringName = &""
var _idle_top_us: = 0
var _idle_note_us: = 0
var _win_idle_top: = ""


func _idle_note(job: StringName) -> void :
	if not _prof_on:
		return
	var now: = Time.get_ticks_usec()
	var took: = now - _idle_note_us
	_idle_note_us = now
	if took > _idle_top_us:
		_idle_top_us = took
		_idle_top_name = job


func _tick_marks() -> void :
	if _proc_marks.is_empty():
		_mark_us.resize(PROC_MARKS)
		_mark_us.fill(0)
		_mark_span.resize(PROC_MARKS)
		for i in PROC_MARKS:
			var m: = ProcMark.new()
			m.name = "ProcMark%d" % i
			m.game = self
			m.idx = i
			add_child(m)
			_proc_marks.append(m)
		_mark_spread_t = 0
	_mark_spread_t -= 1
	if _mark_spread_t <= 0:
		_mark_spread_t = 30
		_spread_marks()




func _spread_marks() -> void :
	var n: = get_child_count()
	for i in PROC_MARKS:
		var at: = clampi(int(float(i) * float(n) / float(PROC_MARKS)), 0, maxi(n - 2, 0))
		move_child(_proc_marks[i], at)
	for i in PROC_MARKS:
		var m: Node = _proc_marks[i]
		var j: = m.get_index() + 1
		var first: = "(end)"
		while j < n:
			var c: = get_child(j)
			if c is ProcMark or c == _tick_end:
				j += 1
				continue
			first = c.name
			break
		_mark_span[i] = first




func _top_mark_run() -> void :
	_win_top_ms = 0.0
	_win_top_seg = ""
	if _proc_marks.is_empty() or _proc_cb_end_us <= _last_proc_us:
		return
	var prev: = _last_proc_us
	var prev_name: = "Game._process"
	for i in PROC_MARKS:
		var t: = _mark_us[i]
		if t < _last_proc_us or t > _proc_cb_end_us:
			continue
		var seg: = float(t - prev) * 0.001
		if seg > _win_top_ms:
			_win_top_ms = seg
			_win_top_seg = prev_name
		prev = t
		prev_name = _mark_span[i]
	var last: = float(_proc_cb_end_us - prev) * 0.001
	if last > _win_top_ms:
		_win_top_ms = last
		_win_top_seg = prev_name
var _tick_end: Node = null
var _spike_top_cb: = 0.0
var _spike_top_eng: = 0.0


class TickEnd extends Node:
	var game: Node = null
	func _physics_process(_delta: float) -> void :
		game._phys_cb_end_us = Time.get_ticks_usec()

		TickSplit.tick_end(game._phys_cb_end_us)



	func _process(_delta: float) -> void :
		game._proc_cb_end_us = Time.get_ticks_usec()







class ProcMark extends Node:
	var game: Node = null
	var idx: = 0
	func _process(_delta: float) -> void :
		game._mark_us[idx] = Time.get_ticks_usec()




const SPIKE_MS: = 20.0
var _spike_n: = 0
var _spike_worst_ms: = 0.0
var _spike_top_ms: = 0.0
var _spike_top: = {}
var _spike_top_phys: = 0.0
var _spike_top_proc: = 0.0





func _spike_line() -> String:
	if not _prof_on or _spike_n == 0:
		return ""
	var rows: = []
	for k in _spike_top:
		rows.append([float(_spike_top[k]) * 0.001, k])
	rows.sort_custom( func(a, b): return a[0] > b[0])
	var out: = []
	for r in rows:
		if r[0] < 0.4:
			continue
		out.append("%s=%.1f" % [r[1], r[0]])
	var n: = _spike_n
	var worst: = _spike_worst_ms
	var top_phys: = _spike_top_phys
	var top_proc: = _spike_top_proc
	_spike_n = 0
	_spike_worst_ms = 0.0
	_spike_top_ms = 0.0
	_spike_top.clear()
	return " || SPIKES %d over %.0fms, worst %.1fms (phys=%.1f cb=%.1f eng=%.1f proc=%.1f): %s" % [
		n, SPIKE_MS, worst, top_phys, _spike_top_cb, _spike_top_eng, top_proc, 
		" ".join(out)]


func _prof_begin() -> int:
	return Time.get_ticks_usec() if _prof_on else 0


func _prof_end(key: StringName, t0: int) -> void :
	if not _prof_on:
		return
	var elapsed: = Time.get_ticks_usec() - t0
	_prof[key] = int(_prof.get(key, 0)) + elapsed
	_prof_frame[key] = int(_prof_frame.get(key, 0)) + elapsed


func _prof_line() -> String:
	if not _prof_on or _prof.is_empty():
		return ""
	var now: = Time.get_ticks_usec()
	var window: = maxf(float(now - _prof_since) * 1e-06, 0.001)
	_prof_since = now



	var pose_n: = 0
	var pose_us: = 0
	if SoldierPose.solve_usec > 0:
		pose_us = SoldierPose.solve_usec
		pose_n = SoldierPose.solve_count
		_prof[&"pose"] = int(_prof.get(&"pose", 0)) + SoldierPose.solve_usec
		SoldierPose.solve_usec = 0
		SoldierPose.solve_count = 0



	if RicochetFX.tick_usec > 0:
		_prof[&"sparks"] = int(_prof.get(&"sparks", 0)) + RicochetFX.tick_usec
		RicochetFX.tick_usec = 0

	if FPVDrone.tick_usec > 0:
		_prof[&"drone"] = int(_prof.get(&"drone", 0)) + FPVDrone.tick_usec
		FPVDrone.tick_usec = 0
	if DroneOperator.tick_usec > 0:
		_prof[&"drone_op"] = int(_prof.get(&"drone_op", 0)) + DroneOperator.tick_usec
		DroneOperator.tick_usec = 0


	if TroopBay.tick_usec > 0:
		_prof[&"bay"] = int(_prof.get(&"bay", 0)) + TroopBay.tick_usec
		TroopBay.tick_usec = 0

	if ROPE_LINE.tick_usec > 0:
		_prof[&"rope"] = int(_prof.get(&"rope", 0)) + ROPE_LINE.tick_usec
		ROPE_LINE.tick_usec = 0


	if SmokeRibbon.tick_usec > 0:
		_prof[&"trail"] = int(_prof.get(&"trail", 0)) + SmokeRibbon.tick_usec
		SmokeRibbon.tick_usec = 0
	if HeliFlares.tick_usec > 0:
		_prof[&"flares"] = int(_prof.get(&"flares", 0)) + HeliFlares.tick_usec
		HeliFlares.tick_usec = 0

	if FlakShells.tick_usec > 0:
		_prof[&"flak"] = int(_prof.get(&"flak", 0)) + FlakShells.tick_usec
		FlakShells.tick_usec = 0
	if IllumFlare.tick_usec > 0:
		_prof[&"illum"] = int(_prof.get(&"illum", 0)) + IllumFlare.tick_usec
		IllumFlare.tick_usec = 0
	if proj_usec > 0:
		_prof[&"proj"] = int(_prof.get(&"proj", 0)) + proj_usec
		proj_usec = 0
	var anim_us: = int(_prof.get(&"anim", 0))
	var soldier_us: = int(_prof.get(&"soldier", 0))
	var rows: = []
	for k in _prof:
		rows.append([float(_prof[k]) * 0.001 / window, k])
	rows.sort_custom( func(a, b): return a[0] > b[0])
	var out: = []
	for r in rows:
		if r[0] < 0.05:
			continue
		out.append("%s=%.1f" % [r[1], r[0]])
	_prof.clear()



	var tail: = ""
	if pose_n > 0:
		tail = " (pose %d solves, %.1fus ea)" % [
			pose_n, float(pose_us) / float(pose_n)]


	if Soldier.push_count > 0 and anim_us > 0:
		tail += " (anim %d pushes, %.1fus ea)" % [Soldier.push_count, 
			float(anim_us) / float(Soldier.push_count)]
	if Soldier.tick_count > 0 and soldier_us > 0:
		tail += " (soldier %d ticks, %.1fus ea)" % [Soldier.tick_count, 
			float(soldier_us) / float(Soldier.tick_count)]
	Soldier.push_count = 0
	Soldier.tick_count = 0
	return " || ms/s: " + " ".join(out) + tail



















const FRAME_SAMPLES: = 240

var _measure_render: = false
var _measure_armed: = false
var _rscale_force: = 0.0
var _frame_ms: = PackedFloat32Array()
var _frame_i: = 0
var _frame_last_us: = 0


func _record_frame(_delta: float) -> void :
	if not _iter_hooked:
		_iter_hooked = true
		get_tree().physics_frame.connect(_on_iter_physics)
		get_tree().process_frame.connect(_on_iter_process)
		return
	if not _win_ready:
		return
	_win_ready = false
	var ms: = _win_ms





	_frame_ema_ms = ms if _frame_ema_ms <= 0.0 else lerpf(_frame_ema_ms, ms, 0.06)












	if _prof_on and ms >= SPIKE_MS:
		_spike_n += 1
		_spike_worst_ms = maxf(_spike_worst_ms, ms)
		if ms > _spike_top_ms:
			_spike_top_ms = ms
			_spike_top = _win_scopes
			_spike_top_cb = _win_cb_ms
			_spike_top_eng = _win_eng_ms
			_spike_top_phys = _win_phys_ms
			_spike_top_proc = _win_proc_ms
	if _combat_bench_started:
		_combat_bench_ms.append(ms)
		_combat_bench_worst_ms = maxf(_combat_bench_worst_ms, ms)
		_bench_ticks.append(mini(_win_ticks, 255))
		_bench_sample_pan(ms)
		_combat_bench_ai_age_max_ms = maxf(_combat_bench_ai_age_max_ms, 
			ai_scheduler.max_age_ms)







		if ms >= 20.0:
			var entry: = {"ms": ms, "phys": _win_phys_ms, "proc": _win_proc_ms, 
				"cb": _win_cb_ms, "eng": _win_eng_ms, "ticks": _win_ticks, 
				"pcb": _win_pcb_ms, "ptail": _win_ptail_ms, "nodes": _win_nodes, 
				"top": _win_top_seg, "topms": _win_top_ms, "pre": _win_pre_ms, 
				"head": _win_head_ms, "body": _win_body_ms, "gp": _win_gp, "gprec": _win_gp_rec, 
				"idletop": _win_idle_top, 
				"scopes": _win_scopes}
			if _combat_bench_spikes.size() < 12:
				_combat_bench_spikes.append(entry)
			else:
				var worst_i: = -1
				var worst_ms: = ms
				for i in _combat_bench_spikes.size():
					var e: float = _combat_bench_spikes[i]["ms"]
					if e < worst_ms:
						worst_ms = e
						worst_i = i
				if worst_i >= 0:
					_combat_bench_spikes[worst_i] = entry
	if _frame_ms.size() < FRAME_SAMPLES:
		_frame_ms.append(ms)
		return
	_frame_ms[_frame_i] = ms
	_frame_i = (_frame_i + 1) % FRAME_SAMPLES





















var _iter_hooked: = false
var _it_open: = false
var _it_start_us: = 0
var _it_ticks: = 0
var _last_start_us: = 0
var _last_ticks: = 0
var _last_proc_us: = 0
var _last_cb_ms: = 0.0
var _last_eng_ms: = 0.0
var _last_phys_scopes: = {}
var _win_ready: = false
var _win_ms: = 0.0
var _win_ticks: = 0
var _win_phys_ms: = 0.0
var _win_proc_ms: = 0.0
var _win_cb_ms: = 0.0
var _win_eng_ms: = 0.0
var _win_scopes: = {}





var _win_pcb_ms: = 0.0
var _win_ptail_ms: = 0.0
var _win_nodes: = 0
var _last_nodes: = 0


func _fold_statics() -> void :
	if proj_frame_usec > 0:
		_prof_frame[&"proj"] = int(_prof_frame.get(&"proj", 0)) + proj_frame_usec
		proj_frame_usec = 0


func _on_iter_physics() -> void :
	if _it_open:
		_it_ticks += 1
		return
	_it_open = true
	_it_start_us = Time.get_ticks_usec()
	_it_ticks = 1


	if _prof_on:
		_fold_statics()
		_last_proc_scopes = _prof_frame
		_prof_frame = {}


var _last_proc_scopes: = {}


func _on_iter_process() -> void :
	var now: = Time.get_ticks_usec()

	TickSplit.frame(now)
	var phys_scopes: = {}
	if _it_open:

		if _prof_on:
			_fold_statics()
			phys_scopes = _prof_frame
			_prof_frame = {}
	else:
		_it_start_us = now
		_it_ticks = 0
		if _prof_on:
			_fold_statics()
			_last_proc_scopes = _prof_frame
			_prof_frame = {}
	_it_open = false
	var cb: = 0.0
	var eng: = 0.0
	if _it_ticks > 0 and _phys_cb_end_us > _phys_cb_start_us:
		cb = float(_phys_cb_end_us - _phys_cb_start_us) * 0.001
		eng = float(now - _phys_cb_end_us) * 0.001
	_phys_cb_end_us = 0
	_phys_cb_start_us = 0

	if _last_start_us > 0:
		_win_ms = float(_it_start_us - _last_start_us) * 0.001
		_win_ticks = _last_ticks
		_win_phys_ms = float(_last_proc_us - _last_start_us) * 0.001
		_win_proc_ms = float(_it_start_us - _last_proc_us) * 0.001
		_win_cb_ms = _last_cb_ms
		_win_eng_ms = _last_eng_ms
		if _proc_cb_end_us > _last_proc_us:
			_win_pcb_ms = float(_proc_cb_end_us - _last_proc_us) * 0.001
			_win_ptail_ms = float(_it_start_us - _proc_cb_end_us) * 0.001
		else:
			_win_pcb_ms = 0.0
			_win_ptail_ms = 0.0
		if _prof_on:
			var nodes: = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			_win_nodes = nodes - _last_nodes if _last_nodes > 0 else 0
			_last_nodes = nodes
		_top_mark_run()
		_win_pre_ms = float(_gp_start_us - _sig_end_us) * 0.001\
		if _gp_start_us > _sig_end_us and _sig_end_us >= _last_proc_us else 0.0
		_win_head_ms = float(_gp_scope_us - _gp_start_us) * 0.001\
		if _gp_scope_us > _gp_start_us and _gp_start_us >= _last_proc_us else 0.0
		_win_body_ms = float(_gp_end_us - _gp_start_us) * 0.001\
		if _gp_end_us > _gp_start_us and _gp_start_us >= _last_proc_us else 0.0
		_win_gp = PackedFloat32Array()
		if _gp_cuts.size() == 6 and _gp_cuts[5] > _gp_scope_us and _gp_scope_us >= _last_proc_us:
			var prev: = _gp_scope_us
			for i in 6:
				_win_gp.append(float(_gp_cuts[i] - prev) * 0.001)
				prev = _gp_cuts[i]
		_win_gp_rec = _gp_rec
		_win_idle_top = "%s:%.1f" % [String(_idle_top_name), float(_idle_top_us) * 0.001]
		if _prof_on:
			var merged: Dictionary = _last_phys_scopes.duplicate()
			for k in _last_proc_scopes:
				merged[k] = int(merged.get(k, 0)) + int(_last_proc_scopes[k])
			_win_scopes = merged
		_win_ready = true
	_last_start_us = _it_start_us
	_last_ticks = _it_ticks
	_last_proc_us = now
	_last_cb_ms = cb
	_last_eng_ms = eng
	_last_phys_scopes = phys_scopes
	_proc_cb_end_us = 0
	if not _proc_marks.is_empty():
		_mark_us.fill(0)
	_sig_end_us = Time.get_ticks_usec()




const BENCH_MOVE_STATES: = [SoldierBrain.State.ADVANCE, 
	SoldierBrain.State.MOVE_TO_COVER, SoldierBrain.State.REPOSITION, 
	SoldierBrain.State.MANOEUVRE, SoldierBrain.State.RESCUE_GO, 
	SoldierBrain.State.FETCH_CRATE, SoldierBrain.State.WITHDRAW, 
	SoldierBrain.State.SALLY]


func _tick_combat_bench_behaviour(delta: float) -> void :
	_bench_probe_t -= delta
	if _bench_probe_t > 0.0:
		return
	var step: = BENCH_PROBE - _bench_probe_t
	_bench_probe_t = BENCH_PROBE
	var n: = soldiers.size()







	if _bench_prev_pos.is_empty():
		for i in n:
			var s0: Soldier = soldiers[i]
			if s0 == null or not is_instance_valid(s0):
				continue
			var id0: = s0.get_instance_id()
			_bench_prev_pos[id0] = s0.global_position
			_bench_start_pos[id0] = s0.global_position
			_bench_still_run[id0] = 0.0
		return
	for i in n:
		var sol: Soldier = soldiers[i]
		if sol == null or not is_instance_valid(sol):
			continue
		var id: = sol.get_instance_id()
		if not _bench_start_pos.has(id):


			_bench_start_pos[id] = sol.global_position
			_bench_prev_pos[id] = sol.global_position
			_bench_still_run[id] = 0.0
			continue
		if sol.dead or sol.downed:
			_bench_still_run[id] = 0.0
			continue
		var moved: = sol.global_position.distance_to(_bench_prev_pos[id])
		_bench_prev_pos[id] = sol.global_position
		var b: SoldierBrain = sol.brain
		if b == null or not (b.state in BENCH_MOVE_STATES):
			_bench_still_run[id] = 0.0
			continue













		if b.state == SoldierBrain.State.ADVANCE and not sol.is_moving()\
		and b._advance_hold > 0.0:
			_bench_hold_s += step
			_bench_still_run[id] = 0.0
			continue
		_bench_move_s += step
		if moved >= BENCH_PROBE_MIN_M:
			_bench_still_run[id] = 0.0
			continue
		_bench_still_s += step
		_bench_still_run[id] = float(_bench_still_run[id]) + step
		if float(_bench_still_run[id]) > _bench_freeze_max:
			_bench_freeze_max = _bench_still_run[id]




			_bench_freeze_why = ("%s path=%d/%d hold=%.2f cp=%s tgt=%s mv=%s "\
			+ "v=%.2f sup=%.2f crouch=%.2f tt=%d st=%.1f dst=%.1f") % [
				b.state_name() if b.has_method("state_name") else str(b.state), 
				sol.path_index, sol.path.size(), b._advance_hold, 
				"y" if b.cp != null else "n", 
				"y" if b.has_target() else "n", 
				"y" if sol.is_moving() else "n", 
				Vector2(sol.velocity.x, sol.velocity.z).length(), 
				sol.suppression, sol.crouch_amount, int(sol.trench_traverse), 
				b._state_t, 
				sol.global_position.distance_to(sol.path[sol.path_index])\
				if sol.path_index < sol.path.size() else -1.0]



func _bench_sample_pan(ms: float) -> void :

	if _bench_dt_prev > 0.0:
		_bench_jit.append(absf(ms - _bench_dt_prev))
	_bench_dt_prev = ms
	if _bench_pan <= 0.0 or camera == null:
		return
	var dt: = ms * 0.001
	_bench_pan_t -= dt
	if _bench_pan_t <= 0.0:
		_bench_pan_t = _bench_pan


		_bench_pan_dir = Vector3.LEFT if _bench_pan_dir == Vector3.RIGHT\
		else Vector3.RIGHT
		_bench_pan_settle = BENCH_PAN_SETTLE
		_bench_cam_last = Vector3.INF
	var c: = camera.get_global_transform_interpolated().origin
	_bench_cam_ierr.append(c.distance_to(camera.global_position))
	if _bench_pan_settle > 0.0:
		_bench_pan_settle -= dt
		_bench_cam_last = c
		return
	if _bench_cam_last != Vector3.INF and dt > 0.0:
		_bench_cam_speeds.append(c.distance_to(_bench_cam_last) / dt)
	_bench_cam_last = c



func _bench_split_stats() -> Dictionary:
	var tick: = PackedFloat32Array()
	var idle: = PackedFloat32Array()
	var multi: = 0
	var ticks: = 0
	for i in mini(_combat_bench_ms.size(), _bench_ticks.size()):
		var n: = int(_bench_ticks[i])
		ticks += n
		if n >= 2:
			multi += 1
		if n >= 1:
			tick.append(_combat_bench_ms[i])
		else:
			idle.append(_combat_bench_ms[i])
	tick.sort()
	idle.sort()
	return {
		"ticks": ticks, "multi": multi, "tick_n": tick.size(), "idle_n": idle.size(), 
		"tick_med": tick[tick.size() / 2] if tick.size() > 0 else 0.0, 
		"tick_p95": tick[mini(int(tick.size() * 0.95), tick.size() - 1)]\
		if tick.size() > 0 else 0.0, 
		"idle_med": idle[idle.size() / 2] if idle.size() > 0 else 0.0, 
		"idle_p95": idle[mini(int(idle.size() * 0.95), idle.size() - 1)]\
		if idle.size() > 0 else 0.0, 
	}



func _bench_jit_ratio() -> float:
	if _bench_jit.size() < 8 or _combat_bench_ms.size() < 8:
		return 0.0
	var js: = _bench_jit.duplicate()
	js.sort()
	var ds: = _combat_bench_ms.duplicate()
	ds.sort()
	return js[js.size() / 2] / maxf(ds[ds.size() / 2], 0.001)



func _bench_deal_line() -> String:
	var keys: = idle_stats.keys()
	keys.sort()
	var out: = []
	for k in keys:
		out.append("%s=%d" % [k, idle_stats[k]])
	return " ".join(out) if not out.is_empty() else "(nothing dealt)"






func _bench_shots_line() -> String:
	var n: = maxi(_shot_q_rounds, 1)
	var line: = "rounds=%d boxfall=%d(%.0f%%) cand=%.1f/round %.1fus/round sweep=%s" % [
		_shot_q_rounds, _shot_q_boxfall, 100.0 * float(_shot_q_boxfall) / float(n), 
		float(_shot_q_cand) / float(n), float(_shot_q_us) / float(n), 
		"on" if _shot_sweep else "off"]
	if _shot_sweep_check:
		line += " check=%d rounds %d mismatches" % [_shot_check_rounds, _shot_check_bad]
	return line




func _bench_split_line(sample_s: float) -> String:
	var st: = _bench_split_stats()
	var ticks: int = st.ticks
	var multi: int = st.multi
	var hz: = Engine.physics_ticks_per_second
	var owed: = int(round(sample_s * float(hz)))
	var t_med: float = st.tick_med
	var t_p95: float = st.tick_p95
	var i_med: float = st.idle_med
	var i_p95: float = st.idle_p95


	var man_nodes: = 0
	var man_vis: = 0
	if not soldiers.is_empty() and is_instance_valid(soldiers[0]):
		var c: = _census_subtree(soldiers[0])
		man_nodes = c.x
		man_vis = c.y
	var hull_nodes: = 0
	var hull_vis: = 0
	if not vehicles.is_empty() and is_instance_valid(vehicles[0]):
		var c2: = _census_subtree(vehicles[0])
		hull_nodes = c2.x
		hull_vis = c2.y
	return ("split hz=%d ticks=%d/%d(owed) multi=%d tickf=%d(%.2f/%.2fms) "\
	+ "idlef=%d(%.2f/%.2fms) men=%d man=%dn/%dv hull=%dn/%dv "\
	+ "jolt=%d/%d(active/pairs) catchup=%d/%.1fs") % [hz, ticks, owed, multi, 
		int(st.tick_n), t_med, t_p95, int(st.idle_n), i_med, i_p95, soldiers.size(), 
		man_nodes, man_vis, hull_nodes, hull_vis, 
		int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)), 
		int(Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS)), 
		CatchUp.engages, CatchUp.engaged_s]




func _census_paths(root: Node) -> String:
	var rows: = {}
	var stack: Array = [[root, ""]]
	while not stack.is_empty():
		var e: Array = stack.pop_back()
		var x: Node = e[0]
		var path: String = e[1]
		if x is VisualInstance3D:
			var k: = "%s%s" % [path, "" if (x as Node3D).visible else "(h)"]
			rows[k] = int(rows.get(k, 0)) + 1
		for c in x.get_children():
			stack.append([c, path + "/" + String(c.name).rstrip("0123456789")])
	var keys: = rows.keys()
	keys.sort()
	var out: = []
	for k in keys:
		out.append("%dx%s" % [rows[k], k])
	return " ".join(out)



func _census_subtree(root: Node) -> Vector2i:
	var n: = 0
	var v: = 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var x: Node = stack.pop_back()
		n += 1
		if x is VisualInstance3D:
			v += 1
		for c in x.get_children():
			stack.append(c)
	return Vector2i(n, v)



func _bench_pan_line() -> String:
	var out: = ""
	if _bench_jit.size() >= 8 and _combat_bench_ms.size() >= 8:
		var js: = _bench_jit.duplicate()
		js.sort()
		var ds: = _combat_bench_ms.duplicate()
		ds.sort()
		var med_dt: float = maxf(ds[ds.size() / 2], 0.001)
		out += " jit=%.2f(%.1fms/%.1fms)" % [js[js.size() / 2] / med_dt, 
			js[js.size() / 2], med_dt]
	if _bench_cam_speeds.size() >= 8:
		var n: = _bench_cam_speeds.size()
		var mean: = 0.0
		for v in _bench_cam_speeds:
			mean += v
		mean /= float(n)
		var var_sum: = 0.0
		var off: = 0
		for v in _bench_cam_speeds:
			var_sum += (v - mean) * (v - mean)
			if absf(v - mean) > 0.25 * mean:
				off += 1
		var cv: = sqrt(var_sum / float(n)) / maxf(mean, 0.001)
		out += " pan_cv=%.3f pan_off25=%.1f%% pan_n=%d pan_mean=%.1fm/s" % [
			cv, 100.0 * float(off) / float(n), n, mean]
	if _bench_cam_ierr.size() >= 8:
		var worst: = 0.0
		var sum: = 0.0
		for e in _bench_cam_ierr:
			worst = maxf(worst, e)
			sum += e
		out += " pan_ierr=%.3f/%.3fm(mean/max)" % [
			sum / float(_bench_cam_ierr.size()), worst]
	return out


func _start_combat_bench_sample() -> void :
	_combat_bench_started = true
	_bench_cam_speeds.clear()
	_bench_cam_ierr.clear()
	_bench_jit.clear()
	_bench_ticks.clear()
	_bench_last_phys_frame = Engine.get_physics_frames()
	_bench_dt_prev = 0.0
	_bench_cam_last = Vector3.INF
	if _bench_pan > 0.0:
		_bench_pan_t = 0.0
		_bench_pan_dir = Vector3.ZERO
	_combat_bench_contact_at = _round_t
	_combat_bench_start_us = Time.get_ticks_usec()
	_combat_bench_ms.clear()
	_combat_bench_worst_ms = 0.0
	_combat_bench_ai_age_max_ms = 0.0
	_combat_bench_spikes.clear()
	_shot_q_rounds = 0
	_shot_q_boxfall = 0
	_shot_q_cand = 0
	_shot_q_us = 0
	_shot_check_rounds = 0
	_shot_check_bad = 0
	_bench_prev_pos.clear()
	_bench_start_pos.clear()
	_bench_still_run.clear()
	_bench_still_s = 0.0
	_bench_move_s = 0.0
	_bench_hold_s = 0.0
	_bench_freeze_max = 0.0
	_bench_freeze_why = ""
	_bench_probe_t = BENCH_PROBE
	if map != null:
		map.path_direct = 0
		map.path_coarse = 0
		map.path_cache_hits = 0
		map.path_fine = 0
		map.path_coarse_rejects = 0
		map.path_disconnected = 0
		map.path_mass_direct = 0
		map.path_mass_reject = 0
		map.path_local_repair = 0
		map.path_exact_rescue = 0
		map.path_defer = 0
	ai_scheduler.served = [0, 0, 0]
	ai_scheduler.worst_age_ms = 0.0

	_frame_ms.clear()
	_frame_i = 0
	_frame_last_us = _combat_bench_start_us
	print("[combatbench] CONTACT at %.2fs -- combat sampling started"\
	%_combat_bench_contact_at)


func _finish_combat_bench() -> void :
	if not _combat_bench_started or _combat_bench_ms.size() < 30:
		print("[combatbench] FAIL: no sustained contact sample (%d frames)"\
		%_combat_bench_ms.size())
		get_tree().quit(1)
		return
	var sorted: = _combat_bench_ms.duplicate()
	sorted.sort()
	var n: = sorted.size()
	var med: float = sorted[n / 2]
	var p95: float = sorted[mini(int(n * 0.95), n - 1)]
	var p99: float = sorted[mini(int(n * 0.99), n - 1)]
	var slow: = 0
	for ms in _combat_bench_ms:
		if ms > 16.667:
			slow += 1
	var rounds: = 0
	for count in shots:
		rounds += int(count)
	var sample_s: = float(Time.get_ticks_usec() - _combat_bench_start_us) * 1e-06
	var slow_ratio: = float(slow) / float(n)





	var still_ratio: = _bench_still_s / maxf(_bench_move_s, 0.001)
	var moved: = 0
	var alive: = 0


	var disp: = PackedFloat32Array()
	var dead_disp: = PackedFloat32Array()
	for sol: Soldier in soldiers:
		if sol == null or not is_instance_valid(sol):
			continue
		var id: = sol.get_instance_id()
		if not _bench_start_pos.has(id):
			continue
		var d: = sol.global_position.distance_to(_bench_start_pos[id])
		if sol.dead:
			dead_disp.append(d)
			continue
		alive += 1
		disp.append(d)
		if d >= BENCH_MOVED_M:
			moved += 1
	disp.sort()
	dead_disp.sort()
	var disp_line: = ""
	if disp.size() > 0:
		disp_line = " disp=%.1f/%.1f/%.1fm(p50/p90/max)" % [disp[disp.size() / 2], 
			disp[mini(int(disp.size() * 0.9), disp.size() - 1)], disp[disp.size() - 1]]
	if dead_disp.size() > 0:
		disp_line += " dead_disp=%.1f/%.1fm(p50/max)" % [dead_disp[dead_disp.size() / 2], 
			dead_disp[dead_disp.size() - 1]]
	var moved_ratio: = float(moved) / float(maxi(alive, 1))
	var asked: = map.path_direct + map.path_coarse + map.path_fine\
	+ map.path_mass_direct + map.path_mass_reject + map.path_defer\
	if map != null else 0
	var drop_ratio: = float(map.path_mass_reject) / float(maxi(asked, 1))\
	if map != null else 0.0








	var perf_ok: = med <= 8.334 and p95 <= 16.667 and p99 <= 20.0\
	and slow_ratio <= 0.05 and _combat_bench_ai_age_max_ms <= 500.0
	var behave_ok: = still_ratio <= 0.2 and _bench_freeze_max <= 3.0\
	and moved_ratio >= 0.7 and drop_ratio <= 0.05
	var passed: = perf_ok and behave_ok
	print(("[combatbench] %s 100v100 contact=%.2fs sample=%.1fs frames=%d shots=%d "\
	+ "frame=%.2f/%.2f/%.2fms(med/p95/p99) worst=%.2fms over16.67=%d(%.1f%%) "\
	+ "ai_age_peak=%.0fms%s")\
	%["PASS" if passed else "FAIL", _combat_bench_contact_at, sample_s, n, 
		rounds, med, p95, p99, _combat_bench_worst_ms, slow, 
		slow_ratio * 100.0, _combat_bench_ai_age_max_ms, ai_scheduler.telemetry()
			+ (map.path_telemetry() if map != null else "")])
	print(("[combatbench] %s behaviour still=%.1f%% freeze=%.1fs moved=%.0f%%(%d/%d) "\
	+ "drop=%.1f%% asked=%d bound-hold=%.1fs%s")\
	%["OK  " if behave_ok else "BAD ", still_ratio * 100.0, 
		_bench_freeze_max, moved_ratio * 100.0, moved, alive, 
		drop_ratio * 100.0, asked, _bench_hold_s, disp_line])
	var pan_line: = _bench_pan_line()
	if pan_line != "":
		print("[combatbench] pacing%s" % pan_line)
	print("[combatbench] %s" % _bench_split_line(sample_s))
	print("[combatbench] deal %s" % _bench_deal_line())
	print("[combatbench] shots %s" % _bench_shots_line())
	if map != null:
		print("[combatbench] hullroute %s" % map.hull_route_line())
	if _tick_gate.x > 0.0:
		var st: = _bench_split_stats()
		var jit: = _bench_jit_ratio()
		var gate_ok: bool = float(st.tick_med) <= _tick_gate.x\
		and float(st.tick_p95) <= _tick_gate.y\
		and (_tick_gate.z <= 0.0 or jit <= _tick_gate.z)
		print("[combatbench] tickgate %s tick=%.2f/%.2fms(med/p95) jit=%.2f against %.2f/%.2f/%.2f" % [
			"PASS" if gate_ok else "FAIL", float(st.tick_med), float(st.tick_p95), 
			jit, _tick_gate.x, _tick_gate.y, _tick_gate.z])
	if not soldiers.is_empty() and is_instance_valid(soldiers[0]):
		print("[combatbench] man visuals: %s" % _census_paths(soldiers[0]))
	if _bench_dump != "":
		var f: = FileAccess.open(_bench_dump, FileAccess.WRITE)
		if f != null:
			for i in _combat_bench_ms.size():
				f.store_line("%.3f %d" % [_combat_bench_ms[i], 
					_bench_ticks[i] if i < _bench_ticks.size() else 0])
			f.close()
	if _bench_freeze_max > 1.0:
		print("[combatbench] worst freeze: %s" % _bench_freeze_why)
	for spike in _combat_bench_spikes:
		var scope_rows: Array = []
		for key in spike.scopes:
			scope_rows.append([int(spike.scopes[key]), key])
		scope_rows.sort_custom( func(a, b): return a[0] > b[0])
		var scope_text: Array[String] = []
		for row in scope_rows:
			if int(row[0]) >= 100:
				scope_text.append("%s=%.2f" % [row[1], float(row[0]) * 0.001])
		var gp: PackedFloat32Array = spike.get("gp", PackedFloat32Array())
		var gp_text: = ""
		if gp.size() == 6:
			gp_text = " gp[drain=%.1f idle=%.1f(%s) anim=%.1f fxcam=%.1f flush=%.1f rest=%.1f rec=%d]" % [
				gp[0], gp[1], str(spike.get("idletop", "")), gp[2], gp[3], gp[4], gp[5], 
				int(spike.get("gprec", -1))]
		print("[combatbench] slow %.2fms ticks=%d phys=%.2f(cb=%.2f eng=%.2f) proc=%.2f(pre=%.2f head=%.2f body=%.2f cb=%.2f tail=%.2f) nodes=%+d top=%s:%.2f%s scopes[%s]" % [
			spike.ms, int(spike.get("ticks", 0)), spike.phys, 
			float(spike.get("cb", 0.0)), float(spike.get("eng", 0.0)), 
			spike.proc, float(spike.get("pre", 0.0)), float(spike.get("head", 0.0)), 
			float(spike.get("body", 0.0)), float(spike.get("pcb", 0.0)), 
			float(spike.get("ptail", 0.0)), int(spike.get("nodes", 0)), 
			str(spike.get("top", "")), float(spike.get("topms", 0.0)), gp_text, 
			" ".join(scope_text)])
	get_tree().quit(0 if passed else 1)



















func _render_time_line() -> String:
	if not _measure_render:
		return ""
	var vp: = get_viewport()
	if vp == null:
		return ""
	var rid: = vp.get_viewport_rid()


	if not _measure_armed:
		_measure_armed = true
		RenderingServer.viewport_set_measure_render_time(rid, true)
		return ""
	var win: = DisplayServer.window_get_size()






	var rt: = Quality.target_px(vp)
	var sc: = vp.scaling_3d_scale



	return " rcpu=%.2fms win=%dx%d rt=%dx%d res3d=%dx%d(%.2fM px) cap=%d vsync=%d panel=%.0fHz" % [
		RenderThread.render_time_cpu(rid), 
		win.x, win.y, rt.x, rt.y, 
		rt.x * sc, rt.y * sc, rt.x * sc * rt.y * sc / 1000000.0, 
		Engine.max_fps, DisplayServer.window_get_vsync_mode(), 
		DisplayServer.screen_get_refresh_rate()]




func _apply_render_overrides() -> void :
	var vp: = get_viewport()
	if vp == null:
		return
	if _rscale_force > 0.0:
		quality.apply_render_scale(vp, 1.0, _rscale_force)
	else:




		quality.apply_render_scale(vp, _adapt_scale)



	_apply_sun_bias()
	_apply_scene_quality()

	_apply_far_shadow()












func _apply_scene_quality() -> void :
	if _sun != null:
		_sun.shadow_enabled = not _no_sun_shadow and quality.sun_shadow()
	if _env != null:
		_env.ssao_enabled = quality.ssao() and not Quality.is_compat()
		_env.glow_enabled = quality.glow() and not Quality.direct_gl()
		_env.adjustment_enabled = not Quality.direct_gl()
	if arena != null and is_instance_valid(arena) and arena.water != null:
		arena.water.set_quality(quality.water_detail(), water_reflections())
	if arena != null and is_instance_valid(arena) and arena.tracks != null:
		arena.tracks.set_pit_detail(quality.pit_detail())
	TankFoliage.set_quality(quality.foliage_detail(), quality.foliage_shadow())

	TerrainProps.near_quality = quality.near_trees()
	if arena != null and is_instance_valid(arena) and arena.growth != null:
		arena.growth.near_quality_changed()


func _frame_ms_line() -> String:
	if _frame_ms.is_empty():
		return "frame=?"
	var sorted: = _frame_ms.duplicate()
	sorted.sort()
	var n: = sorted.size()
	return "frame=%.2f/%.2fms(med/p95)%s" % [
		sorted[n / 2], sorted[mini(int(n * 0.95), n - 1)], 
		_render_time_line()]







func _apply_fx_quality() -> void :
	if quality == null:
		return
	_tracer_cap = quality.fx_tracers()
	var frac: = quality.fx_impacts()
	_spark_cap = maxi(int(float(_sparks.size()) * frac), 8) if not _sparks.is_empty()\
	else _spark_cap
	_puff_cap = maxi(int(float(_puffs.capacity()) * frac), 8) if _puffs != null\
	else _puff_cap
	_barrel_rate = BARREL_SMOKE_RATE * frac
	if _impacts != null:
		_impacts.hole_cap = mini(quality.fx_holes(), ImpactFX.HOLES)

	if _strikes != null:
		_strikes.cap = maxi(int(float(StrikeFX.POOL) * frac), 48)
		_strikes.frag_cap = maxi(int(float(StrikeFX.FRAG_POOL) * frac), 48)

		_strikes.set_preset_shadows(quality.sun_shadow(), frac)


	if shrapnel != null:
		shrapnel.density = frac






	if _ricochets != null:
		_ricochets.strike_density = frac
	if _muzzles != null:
		_muzzles.flash_cap = mini(quality.fx_muzzles(), MuzzleFX.FLASHES)

	if bokeh != null:
		bokeh.set_taps(quality.bokeh_taps())

	if turn_blur != null:
		turn_blur.set_taps(quality.turn_blur_taps())

	CondensationDomeFX.steps = quality.dome_steps()





























var _danger_owed: = 0








var idle_stats: = {}


var _idle_frame_had_tick: = false


func _count_idle(job: StringName, n: = 1) -> void :
	var key: = StringName(String(job) + ("_tickframe" if _idle_frame_had_tick else "_idle"))
	idle_stats[key] = int(idle_stats.get(key, 0)) + n




func count_tick_fallback(job: StringName, n: = 1) -> void :
	var key: = StringName(String(job) + "_tick")
	idle_stats[key] = int(idle_stats.get(key, 0)) + n




var _ticks_without_idle: = 0



func _idle_frame_ok(_delta: float) -> bool:






	return not _idle_frame_had_tick or _ticks_without_idle >= 3




























var _headless_run: = DisplayServer.get_name() == "headless"




var frame_pose_cost_us: = 40.0

var frame_posed_n: = 0
var frame_pose_eligible: = 0


var _fp_ring2: = INF
var _fp_d2: = PackedFloat32Array()

var _fp_sample_k: = 0
var _fp_sample_sync: = 0





func _serve_animation(delta: float) -> void :
	var ok: = _idle_frame_ok(delta)
	var fit: = _frame_pose_fit()
	if not ok and fit < 0:
		return
	_frame_pose_sampled()
	var t: = _prof_begin()
	var served: = 0
	var framed: = 0
	var eligible: = 0
	var cap: = fit + fit / 4
	var ring: = _fp_ring2 < INF
	var pivot: = _cam_pivot.global_position if _cam_pivot != null else Vector3.ZERO
	_fp_d2.clear()
	for s in soldiers:
		if fit >= 0 and s.frame_pose_ok():
			eligible += 1
			var off: = s.global_position - pivot
			var d2: = off.x * off.x + off.z * off.z
			_fp_d2.append(d2)
			if framed < cap and ( not ring or d2 <= _fp_ring2):
				if framed == _fp_sample_k % maxi(frame_posed_n, 1):
					var ts: = Time.get_ticks_usec()
					s.serve_frame_pose(delta, true)
					_fp_sample_sync = Time.get_ticks_usec() - ts
				else:
					s.serve_frame_pose(delta)
				framed += 1
				continue
		if s.frame_posed:
			s.frame_posed = false
		if s.serve_animation(ok):
			served += 1
	_fp_sample_k += 1
	frame_posed_n = framed
	frame_pose_eligible = eligible
	_frame_pose_ring(eligible, fit)


	if PoseCrew.pending() > 0:
		var tc: = _prof_begin()
		if arena != null:
			arena.index_now()
		PoseCrew.run()
		_prof_end(&"crew", tc)
	if served + framed > 0:
		_prof_end(&"idle_anim", t)
	if served > 0:
		_count_idle(&"anim", served)
	if framed > 0:
		_count_idle(&"framepose", framed)







func _frame_pose_fit() -> int:
	if not Soldier.frame_pose_on or not Soldier.defer_anim or quality == null\
	or (_headless_run and not Soldier.frame_pose_all):
		return -1
	var us: = quality.frame_pose_us()
	if us <= 0 or (soldier_px < quality.frame_pose_px() and not Soldier.frame_pose_all):
		return -1
	return maxi(1, int(float(us) / maxf(frame_pose_cost_us, 1.0)))




func _frame_pose_sampled() -> void :
	if SoldierPose.sample_usec <= 0 or _fp_sample_sync <= 0:
		return
	var c: = float(SoldierPose.sample_usec + _fp_sample_sync)
	frame_pose_cost_us += (c - frame_pose_cost_us) * 0.05
	SoldierPose.sample_usec = 0
	_fp_sample_sync = 0









func _frame_pose_ring(eligible: int, fit: int) -> void :
	if fit < 0 or eligible <= fit * 9 / 10 or (_fp_ring2 == INF and eligible <= fit):
		_fp_ring2 = INF
		return
	_fp_d2.sort()
	var want: = _fp_d2[clampi(fit - 1, 0, _fp_d2.size() - 1)]
	_fp_ring2 = want if _fp_ring2 == INF else _fp_ring2 + (want - _fp_ring2) * 0.2










































const IDLE_WALLET_US: = 8000

const IDLE_JOBS: = 10

const IDLE_BUILDMASK: = 8

const IDLE_GEOM_MAX_WAIT: = 3
var idle_wallet: = true
var _idle_wallet_end: = 0
var _idle_rota: = 0
var _geom_waited: = 0



func _idle_spent() -> bool:
	return idle_wallet and Time.get_ticks_usec() >= _idle_wallet_end


func _idle_work(delta: float) -> void :
	if arena == null or map == null:
		return


	if not _idle_frame_ok(delta):
		return
	var next_dt: = get_physics_process_delta_time()
	_idle_top_us = 0
	_idle_top_name = &""
	_idle_note_us = Time.get_ticks_usec()


	if not FobHouse.all.is_empty():
		FobHouse.pump_views(self)


	if arena.field != null and arena.field.rebake_out():
		var trb: = _prof_begin()
		if arena.field.rebake_pay():
			arena.field.apply_to(arena.ground_material())
			_prof_end(&"idle_road_rebake", trb)
			_count_idle(&"road_rebake")
	_idle_note(&"road_rebake")

	if _danger_owed > 0:
		_danger_owed -= 1
		var td: = _prof_begin()
		map.step_danger_updates()
		_prof_end(&"idle_danger", td)
		_count_idle(&"danger")
	_idle_note(&"danger")



	var tpw: = _prof_begin()
	if map.idle_push_weights(TacticalMap.IDLE_PUSH_US):
		_prof_end(&"idle_weights", tpw)
		_count_idle(&"weights")
	_idle_note(&"weights")
	if melee != null and not Net.puppet():
		var tm: = _prof_begin()
		if melee.prescan(next_dt):
			_prof_end(&"idle_melee", tm)
			_count_idle(&"melee")
	_idle_note(&"melee")
	if surrender != null and not Net.puppet():
		var ts: = _prof_begin()
		if surrender.prescan(next_dt):
			_prof_end(&"idle_surrender", ts)
			_count_idle(&"surrender")
	_idle_note(&"surrender")


	if not Net.puppet():
		var ttf: = _prof_begin()
		if TRENCH_FIRE.pump(self):
			_prof_end(&"idle_trenchfire", ttf)
			_count_idle(&"trenchfire")
	_idle_note(&"trenchfire")


	var tzr: = _prof_begin()
	if ZoneRing.pump(self):
		_prof_end(&"idle_zone_ring", tzr)
		_count_idle(&"zone_ring")
	_idle_note(&"zone_ring")



	var tar: = _prof_begin()
	var ar_ran: = false
	if not Net.puppet():
		ar_ran = AmmoAura.pump(self)
		ar_ran = TruckFollow.pump(self) or ar_ran
	ar_ran = AmmoRing.pump(self) or ar_ran
	if ar_ran:
		_prof_end(&"idle_ammo_ring", tar)
		_count_idle(&"ammo_ring")
	_idle_note(&"ammo_ring")



	var tbc: = _prof_begin()
	if BLOCK_CUTAWAY.pump(self):
		_prof_end(&"idle_block_cut", tbc)
		_count_idle(&"block_cut")
	_idle_note(&"block_cut")


	var twc: = _prof_begin()
	if WALL_CUT.pump(self):
		_prof_end(&"idle_wall_cut", twc)
		_count_idle(&"wall_cut")
	_idle_note(&"wall_cut")
	if room_lights != null:
		var trl: = _prof_begin()
		if room_lights.pump():
			_prof_end(&"idle_room_lights", trl)
			_count_idle(&"room_lights")
		_idle_note(&"room_lights")


	var trr: = _prof_begin()
	if ROOM_REAL.pump(self):
		_prof_end(&"idle_room_real", trr)
		_count_idle(&"room_real")
	_idle_note(&"room_real")


	if not arena.halls.is_empty():
		var thc: = _prof_begin()
		if HallCutaway.pump(self):
			_prof_end(&"idle_hall_cut", thc)
			_count_idle(&"hall_cut")
		_idle_note(&"hall_cut")


	if not Parliament.all.is_empty():
		var tpc: = _prof_begin()
		if Parliament.pump_all(self):
			_prof_end(&"idle_parl_cut", tpc)
			_count_idle(&"parl_cut")
		_idle_note(&"parl_cut")


	if not Mall.live.is_empty():
		var tmc: = _prof_begin()
		if Mall.pump(self):
			_prof_end(&"idle_mall_cut", tmc)
			_count_idle(&"mall_cut")
		_idle_note(&"mall_cut")


	var til: = _prof_begin()
	if IdleLife.pump(self):
		_prof_end(&"idle_life", til)
		_count_idle(&"idle_life")
	_idle_note(&"idle_life")




	var tsc: = _prof_begin()
	if Soldier.SCOOT_BODY.pump(self):
		_prof_end(&"idle_scoot", tsc)
		_count_idle(&"scoot")
	_idle_note(&"scoot")
	var thl2: = _prof_begin()
	if HurtLife.pump(self):
		_prof_end(&"idle_hurt_life", thl2)
		_count_idle(&"hurt_life")
	_idle_note(&"hurt_life")

	var thw: = _prof_begin()
	if HEAP_WATCH.pump(self, delta):
		_prof_end(&"idle_heapwatch", thw)
		_count_idle(&"heapwatch")


	var dfield: DestructionField = arena.skin.destruction if arena.skin != null else null
	if dfield != null:
		if not dfield.defer and DestructionField.defer_on:
			dfield.defer = true
		if dfield.pending() > 0:
			var tdf: = _prof_begin()
			if dfield.pump(DestructionField.PUMP_US):
				_field_dirty = true
				_prof_end(&"idle_field", tdf)
				_count_idle(&"field")
	_idle_note(&"field")


	if supply != null and Fob.pocket_fix:
		var tfl: = _prof_begin()
		if Fob.pump_lanes(supply.fobs):
			_prof_end(&"idle_fob_lanes", tfl)
			_count_idle(&"fob_lanes")

	if not Outpost.live.is_empty() and Outpost.pump(self):
		_count_idle(&"outpost")

	if not _roof_drops.is_empty():
		var trd: = _prof_begin()
		_pump_roof_drops(ROOF_DROP_US)
		_prof_end(&"idle_roof", trd)
		_count_idle(&"roof")
	_idle_note(&"roof")


	if arena.village != null and VillageDress.owe_on and arena.village.owed_any():
		var tfo: = _prof_begin()
		if arena.village.pay_owed_idle(VillageDress.OWED_US):
			_prof_end(&"idle_fences", tfo)
			_count_idle(&"fences")
	_idle_note(&"fences")


	if arena.growth != null and arena.growth.low_owed():
		var tlp: = _prof_begin()
		arena.growth.pump_low(TerrainProps.LOW_PUMP_US)
		_prof_end(&"idle_plants", tlp)
		_count_idle(&"plants")
	_idle_note(&"plants")

	if not _log_queue.is_empty():
		var tl: = _prof_begin()
		_land_logs()
		_prof_end(&"idle_logs", tl)



	if _collapse_dust_fx != null:
		var tdw: = _prof_begin()
		if _collapse_dust_fx.warm_one():
			_prof_end(&"idle_dust", tdw)
			_count_idle(&"dust")
	_idle_note(&"dust")


	if _building_fire != null:
		var tbf: = _prof_begin()
		if _building_fire.warm_one():
			_prof_end(&"idle_fire", tbf)
			_count_idle(&"fire")
	_idle_note(&"fire")



	var tbr: = _prof_begin()
	if PanelBlock.pump_redraws(PanelBlock.REDRAW_US):
		_prof_end(&"idle_block_redraw", tbr)
		_count_idle(&"block_redraw")
	_idle_note(&"block_redraw")


	var thr: = _prof_begin()
	if HOUSE_RUBBLE.pump(HOUSE_RUBBLE.PUMP_US):
		_prof_end(&"idle_house_rubble", thr)
		_count_idle(&"house_rubble")
	_idle_note(&"house_rubble")







	var tbw: = _prof_begin()
	var copied: = BloodWarm.pump_ahead(_idle_spent(), false)
	if copied:
		_prof_end(&"idle_blood_copy", tbw)
	_idle_note(&"blood_copy")
	var thl: = _prof_begin()
	if HELMET_OFF.pump(_idle_spent() or copied, BloodWarm.owed() == 0):
		_prof_end(&"idle_helmet", thl)
		_count_idle(&"helmet")
	_idle_note(&"helmet")
	if not copied and not HELMET_OFF.did_heavy:
		tbw = _prof_begin()
		copied = BloodWarm.pump_ahead(_idle_spent(), true)
		if copied:
			_prof_end(&"idle_blood_copy", tbw)
	if copied:
		_count_idle(&"blood_copy")
	_idle_note(&"blood_copy")



	if trench != null and trench.runs != null and trench.runs.picture_owed():
		var tp: = _prof_begin()

		if trench.runs.pay_picture(false, _idle_wallet_end if idle_wallet else 0):
			_prof_end(&"idle_digpic", tp)
			_count_idle(&"digpic")
	_idle_note(&"digpic")



	if trench != null and trench.nets_owed():
		var tn: = _prof_begin()
		if trench.pay_nets():
			_prof_end(&"idle_nets", tn)
			_count_idle(&"nets")
	_idle_note(&"nets")






	if raise_owed != null and raise_owed.owed():
		var tro: = _prof_begin()
		var steps: = raise_owed.pay()
		_prof_end(&"idle_raise", tro)
		_count_idle(&"raise", maxi(steps, 1))
	_idle_note(&"raise")



	if not pits.is_empty():
		for t: TankPit in pits:
			if is_instance_valid(t) and t.renav_owed:
				var tpn: = _prof_begin()
				if t.pay_renav():
					_prof_end(&"idle_pitnav", tpn)
					_count_idle(&"pitnav")
				break


		for t: TankPit in pits:
			if is_instance_valid(t) and t.net_owed:
				var tpc: = _prof_begin()
				if t.pay_net():
					_prof_end(&"idle_pitnet", tpc)
					_count_idle(&"pitnet")
				break
	_idle_note(&"pitnav")



	if not bunkers.is_empty():
		var tbv: = _prof_begin()
		for bk in bunkers:
			if is_instance_valid(bk):
				bk.tick_view(player_team)
		_prof_end(&"idle_bunkerview", tbv)

	if FobBunker.enabled and supply != null and not (supply.fobs.is_empty() and supply.posts.is_empty()):
		var tdv: = _prof_begin()
		for f in supply.dug_hosts():
			if is_instance_valid(f) and f.dug != null:
				f.dug.tick_view(player_team)
		_prof_end(&"idle_dugview", tdv)



	if net_outline != null:
		var tno: = _prof_begin()
		net_outline.call("step")
		_prof_end(&"idle_netoutline", tno)






	var start: = _idle_rota
	_idle_rota = 0
	var mask_due: = _buildmask_due()
	var ran: = 0
	for k in IDLE_JOBS:
		var i: = (start + k) % IDLE_JOBS
		if i == IDLE_BUILDMASK and not mask_due:
			continue
		if ran > 0 and _idle_spent():
			_idle_rota = i
			var left: = IDLE_JOBS - k
			if not mask_due and (IDLE_BUILDMASK - i + IDLE_JOBS) % IDLE_JOBS < left:
				left -= 1
			_count_idle(&"wait", left)
			return
		_idle_job(i, delta)
		_idle_note(IDLE_JOB_NAMES[i])
		ran += 1



func _idle_job(i: int, delta: float) -> void :
	match i:
		0: _idle_crawl()
		1: _idle_vehplan()
		2: _idle_dig()
		3: _idle_reroute()
		4: _idle_mind()
		5: _idle_talk(delta)
		6: _idle_shroud()
		7: _idle_tracks()
		8: _idle_buildmask()
		9: _idle_rats()




func _idle_crawl() -> void :
	var tc: = _prof_begin()
	var crawled: = 0
	for s in soldiers:
		if s.brain != null and is_instance_valid(s.brain) and s.brain.crawl_due:
			if crawled > 0 and _idle_spent():
				break
			if s.brain.serve_crawl_decision():
				crawled += 1
	if crawled > 0:
		_prof_end(&"idle_crawl", tc)
		_count_idle(&"crawl", crawled)






const HULL_RELABEL_US: = 1000




func _idle_vehplan() -> void :
	if vehicles.is_empty():
		return
	var tv: = _prof_begin()
	var paid: = 0
	for v in vehicles:
		if v != null and is_instance_valid(v) and v.plan_owed:
			if paid > 0 and _idle_spent():
				break
			v.pay_plan()
			paid += 1
	if paid > 0:
		_prof_end(&"idle_vehplan", tv)
		_count_idle(&"vehplan")


	if map != null and map.hull_relabel_due() and (paid == 0 or not _idle_spent()):
		var tr: = _prof_begin()
		map.step_hull_relabel(HULL_RELABEL_US)
		_prof_end(&"idle_hullrelabel", tr)
		_count_idle(&"hullrelabel")





func _idle_dig() -> void :
	if trench == null or Net.puppet():
		return
	var tdig: = _prof_begin()
	if trench.finish_owed(idle_wallet):
		_prof_end(&"idle_dig", tdig)
		_count_idle(&"dig")




func _idle_reroute() -> void :
	if _reroute_owed.is_empty():
		return
	var trr: = _prof_begin()
	var rerouted: = _pay_reroutes()
	if rerouted > 0:
		_prof_end(&"idle_reroute", trr)
		_count_idle(&"reroute", rerouted)





func _idle_mind() -> void :


	if sandbox != null and sandbox.general != null:
		var tgen: = _prof_begin()
		if sandbox.general.idle_step(RtsSettings.i().ai_budget_us):
			_prof_end(&"idle_general", tgen)
			_count_idle(&"general")

	if survival != null and not Net.puppet():
		var tsur: = _prof_begin()
		if survival.idle_step(RtsSettings.i().ai_budget_us):
			_prof_end(&"idle_general", tsur)
			_count_idle(&"general")
	if royale != null and not Net.puppet():
		var troy: = _prof_begin()
		if royale.idle_step(RtsSettings.i().ai_budget_us):
			_prof_end(&"idle_general", troy)
			_count_idle(&"general")

	if hunt != null and not Net.puppet():
		var thun: = _prof_begin()
		if hunt.idle_step(RtsSettings.i().ai_budget_us):
			_prof_end(&"idle_general", thun)
			_count_idle(&"general")

	if campaign != null and not Net.puppet():
		var tcam: = _prof_begin()
		if campaign.idle_step(RtsSettings.i().ai_budget_us):
			_prof_end(&"idle_general", tcam)
			_count_idle(&"general")

	if NightSight.dark > 0.0 and not Net.puppet():
		var tnf: = _prof_begin()
		if NightFire.idle_step(self):
			_prof_end(&"idle_flares", tnf)
	if rts_commander == null:
		return
	var tmind: = _prof_begin()
	if rts_commander.idle_step(RtsSettings.i().ai_budget_us):
		_prof_end(&"idle_mind", tmind)
		_count_idle(&"mind")






func _idle_talk(delta: float) -> void :
	if interrogation != null:
		var ttalk: = _prof_begin()
		if interrogation.tick(delta):
			_prof_end(&"idle_talk", ttalk)
			_count_idle(&"talk")

	if squad_talk != null:
		var tsq: = _prof_begin()
		if squad_talk.tick(delta):
			_prof_end(&"idle_squadtalk", tsq)
			_count_idle(&"squadtalk")

	if radio != null:
		var trad: = _prof_begin()
		radio.idle_tick()
		_prof_end(&"idle_radio", trad)




func _idle_shroud() -> void :
	if shroud == null:
		return
	var tsh: = _prof_begin()
	if shroud.idle_step():
		_prof_end(&"idle_shroud", tsh)
		_count_idle(&"shroud")





func _idle_tracks() -> void :
	if arena.tracks == null:
		return
	var ttk: = _prof_begin()
	if arena.tracks.idle_step(view_camera()):
		_prof_end(&"idle_tracks", ttk)
		_count_idle(&"tracks")




func _buildmask_due() -> bool:
	return command != null and command.build_mask != null and command.build_mask.due()





func _idle_buildmask() -> void :
	if command == null or command.build_mask == null:
		return
	var tbm: = _prof_begin()
	if command.build_mask.idle_step():
		_prof_end(&"idle_buildmask", tbm)
		_count_idle(&"buildmask")





func _idle_rats() -> void :
	if rats == null or not is_instance_valid(rats):
		return
	var trt: = _prof_begin()
	if rats.idle_step():
		_prof_end(&"idle_rats", trt)
		_count_idle(&"rats")


var _drain_first_tick: = -1


func _drain_ai_between_physics(delta: float) -> void :


	_idle_wallet_end = Time.get_ticks_usec() + IDLE_WALLET_US
	var physics_frame: = Engine.get_physics_frames()
	var had_physics: = physics_frame != _ai_last_process_physics_frame
	_ai_last_process_physics_frame = physics_frame
	_idle_frame_had_tick = had_physics
	_ticks_without_idle = _ticks_without_idle + 1 if had_physics else 0
	if not _ai_drain_pending:
		return
	var waited_us: = Time.get_ticks_usec() - _ai_drain_queued_us










	var split: bool = ActDeal.dealing and ActDeal.split_drain
	if had_physics and _ticks_without_idle < 3\
	and waited_us < AI_RENDER_MAX_WAIT_US and not split:
		return
	_ai_drain_pending = false
	var ts: = _prof_begin()
	if split and had_physics:

		_drain_first_tick = physics_frame
		ai_scheduler.tick(_ai_budget_us() / 2, 1)
		_ai_drain_pending = true
		_ai_drain_queued_us = Time.get_ticks_usec()
	elif split and _drain_first_tick == physics_frame:
		ai_scheduler.tick(_ai_budget_us() / 2, 2)
	else:
		ai_scheduler.tick(_ai_budget_us())
	_prof_end(&"ai_queue", ts)
	_count_idle(&"drain")




























const ADAPT_STEP: = 0.03
const ADAPT_INTERVAL: = 0.35
var _adapt_scale: = 1.0
var _adapt_t: = 0.0


func _tick_adaptive_scale(delta: float) -> void :
	if quality == null or _rscale_force > 0.0:
		return
	if not quality.adaptive_scale():
		if _adapt_scale < 1.0:
			_adapt_scale = 1.0
			quality.apply_render_scale(get_viewport())
		return
	_adapt_t -= delta
	if _adapt_t > 0.0:
		return
	_adapt_t = ADAPT_INTERVAL
	var target_ms: = 1000.0 / 60.0
	if quality.fps_cap > 0:
		target_ms = 1000.0 / float(quality.fps_cap)
	if _frame_ema_ms <= 0.0:
		return
	var want: = _adapt_scale
	if _frame_ema_ms > target_ms * 1.02:
		want = maxf(_adapt_scale - ADAPT_STEP, quality.adaptive_floor())
	elif _frame_ema_ms < target_ms * 0.9:
		want = minf(_adapt_scale + ADAPT_STEP, 1.0)
	if is_equal_approx(want, _adapt_scale):
		return
	_adapt_scale = want
	quality.apply_render_scale(get_viewport(), _adapt_scale)









func _tick_replay_test(delta: float) -> void :
	if menu == null:
		return
	_replay_t += delta
	match _replay_step:
		0:




			_replay_step = 1
			_replay_t = 0.0
			_replay_cfg = cfg
			_replay_enter()
		1:



			for sd in soldiers:
				if is_instance_valid(sd) and not sd.dead and not sd.downed\
				and Vector2(sd.velocity.x, sd.velocity.z).length() > 0.35:
					_replay_moved += 1
					break
			if _replay_t < _replaytest:
				return










			var fired: = 0
			for n in shots:
				fired += int(n)
			var verdict: = ""
			if fired == 0 and _replay_moved == 0:
				verdict = "   << NOBODY MOVED AND NOBODY FIRED"
			elif _replay_moved == 0:
				verdict = "   << NOBODY MOVED"
			print("[replay] match %d over: men=%d shots=%d moving-frames=%d%s"
				%[_replay_round + 1, soldiers.size(), fired, _replay_moved, 
					verdict])
			print("[replay] to the menu")
			_replay_step = 2
			get_tree().paused = true
			_menu_in_match = true
			menu.open(true)




			get_tree().create_timer(1.0).timeout.connect( func() -> void :
				if _replay_step != 2:
					return




				_replay_step = 1
				_replay_t = 0.0
				_replay_round += 1
				print("[replay] match %d" % (_replay_round + 1))
				_replay_enter())





func _replay_enter() -> void :
	menu.visible = false
	var c: = _replay_cfg.duplicate_config()




	_replay_moved = 0
	if _replay_modes:
		c.mode = REPLAY_MODES[_replay_round % REPLAY_MODES.size()]
	_on_start_requested(c)
	if _pending_cfg != null and loadout_menu != null:
		loadout_menu.visible = false
		_on_deployed(_pending_cfg.player_loadout())











const SIM_TARGET_MS: = 1000.0 / 60.0
var _sim_target_off: = false


func _sim_target_ms() -> float:
	if _sim_target_off and quality != null and quality.fps_cap > 0:
		return 1000.0 / float(quality.fps_cap)
	return SIM_TARGET_MS











































const LIVE_HZ_DOWN: = 40.0
const LIVE_HZ_UP: = 24.0
const LIVE_HZ_EVERY: = 30
var live_hz: = true
var _live_hz_t: = 0


var sim_time: = 0.0














func heavy_roster() -> bool:
	return heavy_queue and Net.role == Net.Role.OFF and cfg != null\
	and cfg.mode == MatchConfig.Mode.SANDBOX\
	and float(soldiers.size()) + 3.0 * float(vehicles.size()) >= LIVE_HZ_DOWN


var heavy_queue: = true











static var host_hz: bool = not UserArgs.args.has("--nohosthz")












static var join_hz: bool = not UserArgs.args.has("--nojoinhz")


static var live_hz_hold: int = _live_hz_arg()


static func _live_hz_arg() -> int:
	for a in UserArgs.args:
		if String(a).begins_with("--livehz="):
			var hz: = int(String(a).get_slice("=", 1))
			return hz if hz == 30 or hz == 60 else 0
	return 0


func _tick_live_hz() -> void :
	var puppet: = Net.puppet()
	var shared_ok: bool = Net.role == Net.Role.OFF or (host_hz and Net.role == Net.Role.HOST)\
	or (join_hz and puppet)
	if not live_hz or cfg == null or not (cfg.is_rts_like()\
	or (cfg.mode == MatchConfig.Mode.SANDBOX or cfg.mode == MatchConfig.Mode.CAMPAIGN\
	or cfg.mode == MatchConfig.Mode.HUNT) and shared_ok)\
	or _menu_backdrop or (puppet and not join_hz):
		return
	_live_hz_t += 1
	if _live_hz_t < LIVE_HZ_EVERY:
		return
	_live_hz_t = 0
	var load: = float(soldiers.size()) + 3.0 * float(vehicles.size())
	var hz: = Engine.physics_ticks_per_second
	var want: = hz
	if hz > 30 and load >= LIVE_HZ_DOWN:
		want = 30
	elif hz < 60 and load <= LIVE_HZ_UP:
		want = 60
	if live_hz_hold > 0:
		want = live_hz_hold
	if want == hz:
		return

	quality.physics_hz = want
	Engine.physics_ticks_per_second = want
	if _log:
		print("[hz] %d -> %d Hz at t=%.0f: %d men, %d hulls (load %.0f)" % [
			hz, want, _round_t, soldiers.size(), vehicles.size(), load])


func _ai_budget_us() -> int:


	var fixed: float = RtsSettings.i().ai_think_ms
	if fixed > 0.0:
		return clampi(int(fixed * 1000.0), 250, 20000)
	var target_ms: = _sim_target_ms()
	if _frame_ema_ms <= 0.0:
		return CombatScheduler.DEFAULT_BUDGET_US
	var head_ms: = target_ms - _frame_ema_ms




	var ceiling: = mini(CombatScheduler.MAX_BUDGET_US, int(target_ms * 250.0))
	return clampi(CombatScheduler.DEFAULT_BUDGET_US + int(head_ms * 500.0), 
		CombatScheduler.MIN_BUDGET_US, ceiling)



const COVER_STAGE: = preload("res://scripts/units/cover_take_stage.gd")


func _process(delta: float) -> void :
	_gp_start_us = Time.get_ticks_usec()

	CatchUp.frame()

	NetCopyClock.frame()



	RenderingServer.global_shader_parameter_set(&"veh_clock", 
		Time.get_ticks_msec() * 0.001)
	_record_frame(delta)
	far_anim_zoom = RtsSettings.i().far_anim_zoom
	if locked:
		_tick_perf_line(delta)
	_tick_adaptive_scale(delta)
	_gp_scope_us = Time.get_ticks_usec()
	var game_process_t: = _prof_begin()
	if _gp_cuts.size() != 6:
		_gp_cuts.resize(6)
		_gp_cuts.fill(0)
	_drain_ai_between_physics(delta)


	ActDeal.frame(_idle_frame_had_tick, _ticks_without_idle, Net.role != Net.Role.OFF)
	if _prof_on:
		_gp_cuts[0] = Time.get_ticks_usec()
	_idle_work(delta)
	if _prof_on:
		_gp_cuts[1] = Time.get_ticks_usec()
	_serve_animation(delta)
	if _prof_on:
		_gp_cuts[2] = Time.get_ticks_usec()
	var fx_t: = _prof_begin()


	STRIKE_ARRIVAL.tick(self, delta)
	_fade_fx(delta)
	_prof_end(&"fx", fx_t)

	_serve_shrapnel(delta)

	_serve_debris(delta)
	_pan(_cam_dt(delta))
	_tick_menu_pan(delta)

	if _turn.live or (turn_blur != null and turn_blur.is_drawing()):
		_tick_turn(_cam_dt(delta))
	if _prof_on:
		_gp_cuts[3] = Time.get_ticks_usec()



	if _field_dirty:
		_field_dirty = false
		if arena != null and arena.skin != null and arena.skin.destruction != null:
			var tfd: = _prof_begin()
			arena.skin.destruction.flush()
			_prof_end(&"field_flush", tfd)




	if arena != null and arena.growth != null:
		var props_t: = _prof_begin()
		arena.growth.flush()
		_prof_end(&"props_upload", props_t)



	if arena != null and arena.craters != null:
		var tcr: = _prof_begin()
		arena.craters.flush(delta)
		_prof_end(&"craters", tcr)




	if arena != null and arena.settle != null:
		var tse: = _prof_begin()
		arena.settle.flush(delta)
		_prof_end(&"settle", tse)


	if arena != null and arena.blood != null:
		var tbl: = _prof_begin()
		arena.blood.flush(delta)
		_prof_end(&"blood", tbl)



	if _idle_frame_ok(delta):
		if not _geometry_updates.is_empty() and _idle_spent()\
		and _geom_waited < IDLE_GEOM_MAX_WAIT:
			_geom_waited += 1
			_count_idle(&"geomwait")
		else:
			_geom_waited = 0
			_drain_geometry_updates()
	if _prof_on:
		_gp_cuts[4] = Time.get_ticks_usec()



	if arena != null and arena.grass_blades != null:
		var tgb: = _prof_begin()
		arena.grass_blades.follow(_cam_pivot.position, _cam_zoom)
		_prof_end(&"grass_blades", tgb)





	if snowfall != null:
		snowfall.follow(_cam_pivot.position, _cam_zoom)




	if _unit_cam != null and is_instance_valid(_unit_cam):
		_unit_cam.tick(delta)


	_tick_far_view()

	if _replaytest > 0.0:
		_tick_replay_test(delta)
	if _truckcam:
		_follow_truck()
	if _gradcam:
		_follow_grad()
	if _gradtest:
		_grad_test()

	if TosStage.on or not TosStage._read:
		TosStage.tick(self, delta)

	if ScudStage.on or not ScudStage._read:
		ScudStage.tick(self, delta)
	if _rangetest:
		_range_test()
	if _hindtest:
		_hind_test()
	if _airstriketest:
		_airstrike_test()
	if _airstrike_watch:
		_tick_airstrike_watch(delta)

	if _nuketest:
		_nuke_test()
	_tick_nuke_zoom()
	if _skytest:
		_sky_test()
	if _skytest_at != Vector3.INF:
		_tick_sky_test(delta)
	var tsk: = _prof_begin()
	_tick_sky_keep(delta)
	_prof_end(&"sky_keep", tsk)
	_tick_camera_kick(delta)
	if _hind_kill > 0.0:
		_tick_hind_kill(delta)
	if _hind_lift_on:
		_tick_hind_lift(delta)
	if _hind_pair_on:
		_tick_hind_pair(delta)
	if _hind_drop_on:
		_tick_hind_drop(delta)
	if _hind_armour_on:
		_tick_hind_armour(delta)
	if _hind_door_on:
		_tick_hind_door(delta)
	if _structtest != "" or _struct_hull != null:
		_tick_struct_test(delta)




	if _hind_click_on:
		_tick_hind_click(delta)
	if _hindcam:
		_follow_hind()
	if _reqtest:
		_req_test()
	if _armytest:
		_army_test()
	if _mortartest:
		_mortar_test()
	if _mortarcam:
		_follow_mortar()
	if _ringtest and command != null:







		_ringtest = false
		command.open_ring(get_viewport().get_visible_rect().size * 0.5)
	if _devload_on and dev_panel != null:
		_devload_on = false
		var n: = dev_panel.load_preset(_devload)
		print("[devpanel] preset %s -> %d applied, %d unmatched"
			%[_devload, int(n.x), int(n.y)])
	if _devexport_on and dev_panel != null:
		_devexport_on = false
		print(dev_panel.export_now(_devexport == "all"))
	if _devpanel_on and dev_panel != null:
		_devpanel_on = false
		dev_panel.set_open(true)
		if _devpanel != "":
			dev_panel.focus_group(_devpanel)
	if _rtspanel_on and rts_panel != null:
		_rtspanel_on = false
		rts_panel.set_open(true)
		if _rtspanel != "":
			rts_panel.focus_group(_rtspanel)




	if _explpanel_on and expl_panel != null:
		_explpanel_on = false
		expl_panel.set_open(true)
		if _explpanel != "":
			expl_panel.focus_group(_explpanel)
	if _clipcheck:
		_clip_t -= delta
		if _clip_t <= 0.0:




			_clip_t = 0.1
			_clip_scan()
	if _roofcam:
		_roof_cam()
	if _crushtest:
		_crush_t += delta
		if _crush_t > 0.5:
			_crushtest = false
			_crush_test()
	if _brewtest:



		_brew_t += delta
		if _brew_t > 0.5:
			_brewtest = false
			_brew_test()
	if _brew_hull != null and is_instance_valid(_brew_hull):
		look_at_ground(_brew_hull.global_position)

	if _rictest > 0.0:
		_rictest_t -= delta
		if _rictest_t <= 0.0:
			_rictest_t = _rictest
			_ric_test()
	if _striketest > 0.0:
		_striketest_t -= delta
		if _striketest_t <= 0.0:
			_striketest_t = 1.0 / _striketest
			_strike_test()



	if _ric_hull != null and is_instance_valid(_ric_hull):
		look_at_ground(_ric_hull.global_position)
	if _crush_hull != null and is_instance_valid(_crush_hull):
		look_at_ground(_crush_hull.global_position)
	if _pittest:
		_pit_t += delta




		if _pit_t > 0.5:
			_pittest = false
			_pit_test()
	if _pit_watch != null and is_instance_valid(_pit_watch):
		look_at_ground(_pit_watch.bay_centre())
		if _pit_dig and _pit_watch.built:


			_pit_dig = false
			_pit_order_in()
		_pit_t += delta
		_pit_trace(delta)

		if _pit_drone_at > 0.0 and _pit_seat_t > _pit_drone_at and not Net.puppet():
			_pit_drone_at = 0.0
			_pit_drone()

		if _pit_swap_at > 0.0 and _pit_seat_t > _pit_swap_at and not Net.puppet():
			_pit_swap_at = 0.0
			_pit_swap()


		if _pit_out_at > 0.0:
			var since: = _pit_seat_t if not TankPit.old_drive else _pit_t
			if since > _pit_out_at:
				_pit_out_at = 0.0
				_pit_order_out()
	if _walltest != "":
		_wall_t += delta
		_wall_test(delta)
	if _attacktest:
		_attack_t += delta



		if _attack_t > 0.5 and not _attack_ready():
			_attack_test()
	_attack_test_hold()
	if _fobtest:
		_fob_t += delta
		_fob_test()
	if _unitview != "":
		_unitview_t += delta
		_unit_view_test()
	if _badgetest:
		_badge_t += delta



		if _badge_t > 0.5:
			_badgetest = false
			_badge_test()
	if _melee_test:
		_melee_t += delta



		if _melee_t > 0.5:
			_melee_test = false
			_melee_test_setup()
	if _surrender_test:
		_surrender_t += delta


		if _surrender_t > _surrender_at:
			_surrender_test = false
			_surrender_test_setup()
	if _talk_test:
		_talk_t += delta
		if _talk_t > _talk_at:
			_talk_test = false
			_talk_test_setup()
	if _surrender_watch != null and is_instance_valid(_surrender_watch)\
	and not _surrender_watch.retired:
		_melee_watch = _surrender_watch.global_position
		_surrender_t += delta



		if not _surrender_watch.surrendered and surrender != null\
		and fmod(_surrender_t, 2.0) < delta:
			print("[surrender] surrendertest: " + surrender.explain(_surrender_watch))



		if not _surrender_forced and not _surrender_watch.surrendered\
		and _surrender_t > _surrender_at + 9.0 and surrender != null:


			if surrender.force(_surrender_watch):
				_surrender_forced = true
				print("[surrender] surrendertest: the rule had not fired -- forced")
	if _escort_test:
		_escort_t += delta





		if _escort_t > 6.0:
			_escort_test = false
			_escort_test_setup()









	if _escort_test_watching():
		_melee_watch = _escort_watch.global_position
	if _melee_watch != Vector3.INF:
		look_at_ground(_melee_watch)
	if _ridetest:
		_ride_t += delta


		if _ride_t > 0.6:
			_ridetest = false
			_ride_test()
	if _ridetest_hull != null and is_instance_valid(_ridetest_hull):
		_ride_watch = _ridetest_hull.global_position
		_tick_ride_test(delta)
	if _ride_watch != Vector3.INF:
		look_at_ground(_ride_watch)
	if _vaulttest:
		_vault_t += delta




		if _vault_t > 0.5:
			_vaulttest = false
			_vault_test()
	if _vault_watch != Vector3.INF:
		look_at_ground(_vault_watch)
	if _showcase_arm:
		_showcase_t += delta






		if _showcase_t > 0.6:
			_showcase_arm = false
			showcase = Showcase.new()
			showcase.name = "Showcase"
			showcase.game = self
			add_child(showcase)
	if _garrisontest:
		_garrison_t += delta




		if _garrison_t > 0.5:
			_garrisontest = false
			_garrison_test()
	if _mgtest:
		_mg_t += delta



		if _mg_t > 0.5:
			_mgtest = false
			_mg_test()
	if _bunkertest:
		_bunker_t += delta
		if _bunker_t > 0.5:
			_bunkertest = false
			_bunker_test()
	if _towertest:
		_tower_t += delta
		if _tower_t > 0.5:
			_towertest = false
			_tower_test()
	if _tunneltest:
		_tunnel_t += delta
		if _tunnel_t > 0.5:
			_tunneltest = false
			_tunnel_test()
	if _parltest:
		_parl_t += delta
		if _parl_t > 0.5:
			_parltest = false
			ParliamentStage.run(self, _parl_mode)
	if _blocktest:
		_block_t += delta
		if _block_t > 0.5:
			_blocktest = false
			BlockStage.run(self, _block_mode)
	if _dumptest:
		_dump_t += delta
		if _dump_t > 0.5:
			_dumptest = false
			_dump_test()
	if _dump_fix != null and is_instance_valid(_dump_fix):
		_tick_dump_test(delta)
	if _medictest:
		_medic_t += delta
		if _medic_t > 1.0 and supply != null and command != null:
			_medictest = false
			_medic_test()
	if _ammotest:
		_ammo_t += delta
		if _ammo_t > 1.0 and supply != null and command != null:
			_ammotest = false
			_ammo_test()
	if _ammo_truck != null and is_instance_valid(_ammo_truck):
		_tick_ammo_test(delta)
	if _aatest:
		_aa_t += delta
		if _aa_t > 1.0 and command != null:
			_aatest = false
			_aa_test()
	if _aa_hind != null and is_instance_valid(_aa_hind):
		_tick_aa_test(delta)
	if _samtest:
		_sam_t += delta
		if _sam_t > 1.0 and command != null:
			_samtest = false
			SamStage.from_args(self)
	if _radartest:
		_radar_t += delta
		if _radar_t > 1.0 and supply != null and command != null:
			_radartest = false
			_radar_test()
	if _radar_truck != null and is_instance_valid(_radar_truck):
		_tick_radar_test(delta)
	if _medic_tent != null and is_instance_valid(_medic_tent):
		_tick_medic_test(delta)
	if _tower_watch != null and is_instance_valid(_tower_watch):
		_tick_tower_test(delta)
	if _bunker_watch != null and is_instance_valid(_bunker_watch):
		_tick_bunker_test(delta)
	if _tunnel_hatch != null and is_instance_valid(_tunnel_hatch):
		_tick_tunnel_test(delta)
	if _mg_target != null and is_instance_valid(_mg_target):
		look_at_ground(_mg_target.global_position)
		if int(_mg_t) != int(_mg_t + delta):
			print("[mgtest] manned=%s rounds=%d" % [
				_mg_target.manned(), _mg_target.fired])
		_mg_t += delta
	if _garrison_target != null:
		look_at_ground(_garrison_target.centre)
	if _badge_target != null and is_instance_valid(_badge_target):
		look_at_ground(_badge_target.centre())
	if _attack_focus != Vector3.INF:
		look_at_ground(_attack_focus)
	if _wallcam:
		_wall_cam()
	if _collapsetest > 0.0:
		_collapse_test(delta)
	if _roofbreak > 0.0:
		_roof_break(delta)
	if _trenchfight:
		_trenchfight_t += delta
		if _trenchfight_t > 0.5:
			_trenchfight = false
			_seed_trench_fight()
	if _shot_dir != "":
		_shot_from -= delta
		_shot_t -= delta
		if _shot_t <= 0.0 and _shot_from <= 0.0:
			_shot_t = _shot_every
			_grab()
	if _bay_test_apc != null and is_instance_valid(_bay_test_apc):
		_bay_test_t -= delta
		if _bay_test_t <= 0.0:




			if _bay_test_apc.bay.aboard() > 0:
				_bay_test_t = BAY_TEST_OUT
				_bay_test_apc.bay.unload(_bay_test_apc.global_position
					+ Vector3(0, 0, -20.0))
			else:
				_bay_test_t = BAY_TEST_RIDE
				for s2 in soldiers:
					if s2.name.begins_with("PAX") and not s2.dead:
						_bay_test_apc.bay.order_aboard(s2)
	if _fxtest > 0.0:
		_fxtest_t -= delta
		if _fxtest_t <= 0.0:
			_fxtest_t = _fxtest




			var lift: = 0.0 if ExplosionPreset.grounded(_fxtest_kind) else 0.15
			var at: = _wall_point() if _wallcam else _cam_pivot.position
			if _fxframe != 0.0:




				var back: = _cam_pivot.global_transform.basis.z
				back.y = 0.0
				at += back.normalized() * (_fxframe / maxf(sin(deg_to_rad(cam_pitch)), 0.1))
			if _fxring > 0.0:
				_fxring_n += 1
				var ang: = float(_fxring_n) * 2.39996
				at += Vector3(cos(ang), 0.0, sin(ang)) * _fxring\
				* sqrt(fmod(float(_fxring_n) * 0.618034, 1.0))
			on_explosion(at + Vector3.UP * lift, 0, 
				Vector3.UP, _fxtest_size, _fxtest_kind, 0.0, _fxtest_grad, _fxtest_air)
	if _risetest > 0.0:
		_risetest_t -= delta
		if _risetest_t <= 0.0:
			_risetest_t = _risetest
			_fire_risetest()
	if _aidtest > 0.0:
		_aidtest -= delta
		if _aidtest <= 0.0:
			_fire_aidtest()
	if _ducktest > 0.0:
		_ducktest_t -= delta
		if _ducktest_t <= 0.0:
			_ducktest_t = _ducktest
			_fire_ducktest()
	if _rpgtest > 0.0:
		_tick_rpgtest(delta)
	if _explolab > 0.0:
		_explolab_t -= delta
		if _explolab_t <= 0.0:
			_explolab_t = _explolab
			_fire_explolab()
	if _smoketest > 0.0:
		_smoketest_t -= delta
		if _smoketest_t <= 0.0:
			_smoketest_t = _smoketest










			for k in 3:
				var c: = SmokeCloud.new()
				add_child(c)
				c.ignite(_cam_pivot.position
					+ Vector3(float(k - 1) * Squad.SCREEN_SPACING, 0.0, 0.0), 0)
				register_smoke(c)
	if _rkttest > 0.0:
		_rkttest_t -= delta
		if _rkttest_t <= 0.0:
			_rkttest_t = _rkttest
			_rehearse_rocket()
	if _muztest > 0.0:
		_rehearse_muzzles()
	if COVER_STAGE.on:
		COVER_STAGE.tick(self, delta)
	_prof_end(&"game_process", game_process_t)
	_gp_end_us = Time.get_ticks_usec()
	if _prof_on:
		_gp_cuts[5] = _gp_end_us
		_gp_rec = int(_prof_frame.get(&"game_process", -1))
	if _auto_quit > 0.0:
		_auto_quit -= delta
		if _auto_quit <= 0.0:
			if _combat_bench:
				_finish_combat_bench()
			else:
				get_tree().quit()






















func _arg_int(arg: String, name: String, fallback: int) -> int:
	var v: = arg.substr(name.length() + 1)
	if v.is_valid_int():
		return int(v)
	push_error("%s=%s is not a whole number -- ignored, keeping %d." % [
		name, v, fallback])
	return fallback






func _arg_hulls(arg: String, name: String) -> Array:
	var out: = [0, 0, 0]
	var parts: = arg.substr(name.length() + 1).split(",", false)
	for i in mini(parts.size(), 3):
		out[i] = maxi(int(parts[i]), 0)
	return out










func _arg_force(arg: String, name: String, fallback: Array) -> Array:
	var out: = MatchConfig.zero_force()
	for part in arg.substr(name.length() + 1).split(",", false):
		var kv: = part.split(":")
		var tag: = kv[0].strip_edges().to_upper()
		var k: = SoldierClass.TAG.find(tag)
		if k < 0:
			push_error("%s: no class tagged %s. Known: %s -- flag ignored." % [
				name, tag, ", ".join(SoldierClass.TAG)])
			return fallback
		var n: = 1 if kv.size() < 2 else int(kv[1])
		out[k] = maxi(n, 0)
	return out





func _arg_float(arg: String, name: String, fallback: float) -> float:
	var v: = arg.substr(name.length() + 1)
	if v.is_valid_float():
		return float(v)
	push_error("%s=%s is not a number -- ignored, keeping %.1f." % [
		name, v, fallback])
	return fallback


func _parse_args() -> void :
	var seeded: = false
	for a in UserArgs.args:
		if a.begins_with("--shots="):
			_shot_dir = a.substr(8)
		elif a.begins_with("--interval="):
			_shot_every = float(a.substr(11))
		elif a.begins_with("--shotsfrom="):
			_shot_from = float(a.substr(12))
		elif a == "--noinput":
			_noinput = true
		elif a.begins_with("--quit="):
			_auto_quit = float(a.substr(7))
		elif a.begins_with("--speed="):
			Engine.time_scale = float(a.substr(8))
		elif a.begins_with("--seed="):
			seed(int(a.substr(7)))
			seeded = true
		elif a.begins_with("--mapseed="):




			_map_seed_flag = int(a.substr(10))
		elif a.begins_with("--zoom="):
			_cam_zoom = float(a.substr(7))
			_zoom_set = true
		elif a == "--showcase":






			_showcase_arm = true
			_skip_menu = true
			cfg.mode = MatchConfig.Mode.SKIRMISH
			cfg.style = MatchConfig.Style.PROTOTYPE
			cfg.spectator = true
			_noui = true







			cfg.scale_index = 3
			cfg.squads_per_team = 2
			cfg.units_per_squad = 5





			cfg.vehicles_per_team = 0
		elif a.begins_with("--ringtest"):
			_ringtest = true
		elif a.begins_with("--attacktest"):
			_attacktest = true
			_attacktest_armour = a.ends_with("=armour")
			_attacktest_hind = a.ends_with("=hind")
			_attacktest_wall = a.ends_with("=wall")
		elif a == "--noshroud":
			_noshroud = true
		elif a == "--nointro":
			_nointro = true
		elif a == "--nofullscreen":
			_nofullscreen = true
		elif a.begins_with("--cleanup="):

			_cleanup_force = maxf(float(a.get_slice("=", 1)), 0.0)
		elif a == "--nocleanup":

			_cleanup_force = 0.0
		elif a == "--noedgepan":
			_noedgepan = true
		elif a == "--edgepan":
			_edgepan_force = true
		elif a == "--fullbackdrop":
			_fullbackdrop = true
		elif a.begins_with("--pausetest="):
			_pausetest = a.get_slice("=", 1)
		elif a == "--nohover":
			HoverPlate.enabled = false
		elif a == "--noarmybar":
			ArmyBar.enabled = false
		elif a == "--nodirectorder":


			SoldierBrain.direct_orders = false
		elif a == "--fobtest":
			_fobtest = true
		elif a == "--nobuildhitch":




			Arena.corridor_cull = false
			SupplyNet.grade_patches = false
			CoverSystem.scoped_rebuild = false
			defer_reroute = false
		elif a.begins_with("--badgetest"):
			_badgetest = true
		elif a.begins_with("--unitview"):
			_unitview = a.split("=")[1] if "=" in a else "cycle"
		elif a.begins_with("--walltest"):
			_walltest = a.split("=")[1] if "=" in a else "build"
		elif a == "--noui":
			_noui = true
		elif a == "--ui":
			_ui_want = true
		elif a == "--clipcheck":
			_clipcheck = true
		elif a.begins_with("--filmreel"):
			_filmreel = true
			_film_want = FilmLook.Look.OFF
		elif a.begins_with("--film"):





			var want: = a.split("=")[1] if a.contains("=") else "COLD"
			_film_want = FilmLook.look_from_name(want)
			if _film_want < 0:
				push_error("--film=%s is not one of %s -- ignored."
					%[want, ", ".join(FilmLook.LOOK_NAME)])
		elif a.begins_with("--devpanel"):
			_devpanel_on = true
			if a.contains("="):
				_devpanel = a.split("=")[1]
		elif a.begins_with("--sprawl="):





			RtsSettings.i().map_sprawl = maxf(float(a.split("=")[1]), 1.0)
		elif a.begins_with("--opencover="):


			RtsSettings.i().open_cover = clampf(float(a.split("=")[1]), 0.0, 1.0)
		elif a.begins_with("--rtspanel"):


			_rtspanel_on = true
			if a.contains("="):
				_rtspanel = a.split("=")[1]
		elif a.begins_with("--explpanel"):
			_explpanel_on = true
			if a.contains("="):
				_explpanel = a.split("=")[1]
		elif a.begins_with("--devload"):
			_devload_on = true
			_devload = a.split("=")[1] if a.contains("=") else DevPanel.PRESET_PATH
		elif a.begins_with("--devexport"):
			_devexport_on = true
			_devexport = a.split("=")[1] if a.contains("=") else ""
		elif a.begins_with("--striketest"):



			_striketest = 8.0
			if a.contains("=") and a.split("=")[1].to_float() > 0.0:
				_striketest = a.split("=")[1].to_float()


			_striketest_t = 0.6
		elif a.begins_with("--rictest"):

			_rictest = 2.6
			if a.contains("="):
				for part in a.split("=")[1].to_lower().split(","):
					if part == "rpg" or part == "rocket":
						_rictest_rpg = true
					elif part.to_float() > 0.0:
						_rictest = part.to_float()



			_rictest_t = 0.6


			if cfg.vehicles_per_team < 1:
				cfg.vehicles_per_team = 1
		elif a.begins_with("--brewtest"):
			_brewtest = true
			_brewtest_all = a.contains("=") and a.split("=")[1].to_lower()\
			.contains("all")



			if cfg.vehicles_per_team < 1:
				cfg.vehicles_per_team = 3 if _brewtest_all else 1
		elif a.begins_with("--crushtest"):
			_crushtest = true
			var crush_which: = a.split("=")[1].to_lower()\
			if a.contains("=") else "tank"
			_crushtest_kind = Vehicle.Kind.APC if crush_which.contains("apc")\
			else Vehicle.Kind.TANK
			_crushtest_house = crush_which.contains("house")
			if _crushtest_kind == Vehicle.Kind.APC:



				var crush_loadout: = cfg.player_loadout().duplicate_loadout()
				crush_loadout.tanks = 0
				crush_loadout.apcs = maxi(crush_loadout.apcs, 1)
				cfg.loadout = crush_loadout
			elif cfg.vehicles_per_team < 1:
				cfg.vehicles_per_team = 1
		elif a.begins_with("--pittest=dig"):
			_pittest = true
			_pit_dig = true
			if cfg.vehicles_per_team < 1:
				cfg.vehicles_per_team = 1
		elif a.begins_with("--pittest=out"):
			_pittest = true


			_pit_out_at = float(a.get_slice("=", 2)) if a.count("=") >= 2\
			else (22.0 if TankPit.old_drive else 5.0)
			if cfg.vehicles_per_team < 1:
				cfg.vehicles_per_team = 1
		elif a.begins_with("--pitdrone"):
			_pit_drone_at = float(a.get_slice("=", 1)) if a.contains("=") else 1.5
		elif a.begins_with("--pittest=swap"):
			_pittest = true
			_pit_swap_at = float(a.get_slice("=", 2)) if a.count("=") >= 2 else 4.0
			if cfg.vehicles_per_team < 1:
				cfg.vehicles_per_team = 1
		elif a.begins_with("--pittest"):



			_pittest = true
			if cfg.vehicles_per_team < 1:
				cfg.vehicles_per_team = 1
		elif a.begins_with("--garrisontest"):
			_garrisontest = true
		elif a.begins_with("--medictest"):
			_medictest = true
			_medic_mode = a.get_slice("=", 1) if "=" in a else "pair"
			_skip_menu = true
		elif a.begins_with("--ammotest"):
			_ammotest = true
			_ammo_mode = a.get_slice("=", 1) if "=" in a else "issue"
			_skip_menu = true
		elif a.begins_with("--aatest"):
			_aatest = true
			_aa_mode = a.get_slice("=", 1) if "=" in a else "both"
			_skip_menu = true
		elif a == "--aacam":
			_aacam = true
		elif a.begins_with("--samtest"):
			_samtest = true
			_skip_menu = true
		elif a.begins_with("--radartest"):
			_radartest = true
			_radar_mode = a.get_slice("=", 1) if "=" in a else "hold"
			_skip_menu = true
		elif a.begins_with("--medicpick="):
			_medic_pick = int(a.substr(12))
		elif a.begins_with("--medicdown="):
			_medic_down_at = maxf(0.1, float(a.substr(12)))
		elif a.begins_with("--towertest"):
			_towertest = true
			_tower_mode = a.get_slice("=", 1) if "=" in a else ""
			_skip_menu = true
		elif a.begins_with("--bunkertest"):
			_bunkertest = true
			_bunker_mode = a.get_slice("=", 1) if "=" in a else ""
			_skip_menu = true
		elif a.begins_with("--tunneltest"):
			_tunneltest = true
			_tunnel_mode = a.get_slice("=", 1) if "=" in a else ""
			_skip_menu = true
		elif a.begins_with("--parliamenttest"):
			_parltest = true
			_parl_mode = a.get_slice("=", 1) if "=" in a else ""
			_skip_menu = true
		elif a.begins_with("--blocktest"):
			_blocktest = true
			_block_mode = a.get_slice("=", 1) if "=" in a else ""
			_skip_menu = true
		elif a.begins_with("--dumptest"):
			_dumptest = true
			_dump_mode = a.get_slice("=", 1) if "=" in a else ""
			_skip_menu = true
		elif a.begins_with("--mgtest"):
			_mgtest = true
			_skip_menu = true
		elif a == "--novault":
			Soldier.vault_enabled = false
		elif a == "--noslidetake":




			Soldier.slide_take_enabled = false
		elif a.begins_with("--slidetake="):






			var share: = clampf(float(a.get_slice("=", 1)), 0.0, 1.0)
			Soldier.slide_take_share = share
			Soldier.slide_take_enabled = share > 0.0
		elif a == "--nosurrender":


			Surrender.enabled = false
		elif a == "--surrenderalways":



			Surrender.always = true
		elif a == "--surrendertest" or a.begins_with("--surrendertest="):



			_surrender_test = true
			if a.contains("="):
				_surrender_at = maxf(float(a.get_slice("=", 1)), 1.0)
		elif a == "--talktest" or a.begins_with("--talktest="):



			_talk_test = true
			if a.contains("="):
				_talk_at = maxf(float(a.get_slice("=", 1)), 1.0)
		elif a == "--nomelee":



			Melee.enabled = false
		elif a == "--escorttest":
			_escort_test = true
		elif a == "--meleetest":
			_melee_test = true
			Melee.old_gate = true
		elif a.begins_with("--meleetest="):
			_melee_test = true
			_melee_test_n = maxi(1, int(a.get_slice("=", 1)))


			Melee.old_gate = true
		elif a == "--norideanim":


			TroopBay.take_enabled = false
		elif a.begins_with("--ridetest"):
			_ridetest = true
			_skip_menu = true
			if "=" in a:
				_ridetest_kind = a.split("=")[1]
		elif a.begins_with("--vaulttest"):
			_vaulttest = true
			if a.contains("="):
				_vaulttest_kind = a.split("=")[1]
		elif a.begins_with("--replaytest"):





			var spec: = a.split("=")[1] if a.contains("=") else "12"
			_replay_modes = spec.ends_with("modes")
			_replaytest = float(spec.split(",")[0])
			if _replaytest <= 0.0:
				_replaytest = 12.0
		elif a.begins_with("--roofcam"):
			_roofcam = true
		elif a.begins_with("--wallcam"):
			_wallcam = true
		elif a.begins_with("--roofbreak"):




			_roofbreak = float(a.split("=")[1]) if a.contains("=") else 2.2
			_roofbreak_t = 1.0
			_wallcam = true
		elif a.begins_with("--collapsetest"):
			_collapsetest = float(a.split("=")[1]) if a.contains("=") else 9.0
			_collapse_t = 0.6
		elif a.begins_with("--truckcam"):








			_truckcam = true
		elif a.begins_with("--at="):
			var xz: = a.substr(5).split(",")
			_pending_at = Vector3(float(xz[0]), 0, float(xz[1]))
		elif a.begins_with("--muztest"):




			_muztest = float(a.substr(10)) if a.length() > 9 else 8.0
		elif a.begins_with("--rkttest"):
			_rkttest = float(a.substr(10)) if a.length() > 9 else 3.0
			_rkttest_t = 0.6
		elif a.begins_with("--fxtest"):


			_fxtest = float(a.substr(9)) if a.length() > 8 else 4.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.GRENADE
		elif a.begins_with("--fxframe="):


			_fxframe = float(a.substr(10))
		elif a.begins_with("--risetest"):

			_risetest = float(a.substr(11)) if a.length() > 10 else 9.0
			_risetest_t = 1.4
		elif a.begins_with("--aidtest"):

			_aidtest = float(a.substr(10)) if a.length() > 9 else 8.0
		elif a.begins_with("--ducktest"):

			_ducktest = float(a.substr(11)) if a.length() > 10 else 6.0
			_ducktest_t = 2.0
		elif a.begins_with("--rpgtest"):

			_rpgtest = float(a.substr(10)) if a.length() > 9 else 12.0
			_rpgtest_t = 2.0
		elif a.begins_with("--flingtest"):

			var tier: = a.substr(12) if a.length() > 11 else "shell"
			match tier:
				"grenade":
					_risetest_fling = Soldier.FLING_GRENADE
				"rocket":
					_risetest_fling = Soldier.FLING_ROCKET
				"artillery":
					_risetest_fling = Soldier.FLING_ARTILLERY
				_:
					_risetest_fling = Soldier.FLING_SHELL
			Soldier.fling_always = true
			_risetest = 11.0
			_risetest_t = 1.4
		elif a == "--nofling":


			Soldier.fling_on = false
		elif a == "--flingalways":


			Soldier.fling_always = true
		elif a.begins_with("--explolab"):






			var lab: = a.substr(11).split(",") if a.length() > 11\
			else PackedStringArray()
			_explolab = float(lab[0]) if lab.size() > 0 and lab[0] != "" else 1.2
			if lab.size() > 1:
				_explolab_salvo = maxi(int(lab[1]), 1)
			_explolab_t = 0.8
			_skip_menu = true
		elif a.begins_with("--sheet="):





			ExplosionFX.only_sheet = a.substr(8)
		elif a.begins_with("--xgplates="):





			var pm: = ExplosionFX.plate_mode_named(a.substr(11))
			if pm < 0:
				push_warning("--xgplates=%s: expected old, mixed, blend or solo"
					%a.substr(11))
			else:
				ExplosionFX.plate_mode = pm
		elif a == "--noxgplates":


			ExplosionFX.plate_mode = ExplosionFX.PlateMode.OLD
		elif a.begins_with("--xgdarklift="):


			_xg_dark_lift_pin = clampf(float(a.substr(13)), 0.0, 1.0)
		elif a == "--noxgdarklift":
			_xg_dark_lift_pin = 0.0
		elif a == "--noxgimpactpuff":
			_xg_offs["xg_impact_puff"] = false
			_xg_offs["xg_skirt"] = false
		elif a == "--xgimpactpuff":
			_xg_offs["xg_impact_puff"] = true
		elif a == "--noxgedge":
			_xg_offs["xg_clean"] = false
		elif a == "--noxgground":
			_xg_offs["xg_ground_tint"] = 0.0
			_xg_offs["xg_ground_feather"] = 0.0
		elif a == "--noxgskirt":
			_xg_offs["xg_skirt"] = false
		elif a == "--noxglight":
			_xg_offs["xg_light"] = false
		elif a == "--noxgshadow":
			_xg_offs["xg_ground_shadow"] = false
		elif a.begins_with("--fxring="):
			_fxring = maxf(float(a.substr(9)), 0.0)
		elif a == "--noheavymix":


			_xg_offs["heavy_mix_share"] = 0.0
		elif a.begins_with("--heavymix="):

			_xg_offs["heavy_mix_share"] = clampf(float(a.substr(11)), 0.0, 1.0)
		elif a.begins_with("--heavymixsize="):

			_xg_offs["heavy_mix_size"] = clampf(float(a.substr(15)), 0.5, 2.0)
		elif a == "--noheavylinger":


			_xg_offs["heavy_linger"] = false
		elif a.begins_with("--xgscalegrad="):



			var g: = clampf(float(a.substr(14)), 0.05, 2.0)
			_xg_offs["xg_scale_grad"] = g
			_xg_offs["xg_scale_grad_bomb"] = g * 0.1305 / 0.4645
		elif a == "--noxgdepth":


			_xg_offs["xg_depth"] = 0.0
		elif a == "--noxgcontact":
			_xg_offs["xg_ground_ao"] = 0.0
			_xg_offs["xg_contact_smoke"] = 0.0
		elif a == "--noxgblend":


			_xg_offs["xg_pm_srgb"] = 0.0
			_xg_offs["xg_opacity"] = 1.0
			_xg_offs["xg_border_feather"] = 0.0
			_xg_offs["xg_feather"] = 0.0
			_xg_offs["xg_sheet_aa"] = 0.0
			_xg_offs["xg_small_roll"] = -1.0
			_xg_offs["xg_contact_ref"] = 0.0
			_xg_offs["xg_small_scar"] = 1.0
			_xg_offs["xg_small_masonry"] = true
			_xg_offs["xg_small_column"] = true
			_xg_offs["xg_linger"] = false
		elif a == "--xgblendall":
			_xg_offs["xg_blend_all"] = true
		elif a.begins_with("--xgfeather="):
			_xg_offs["xg_feather"] = float(a.substr(12))
		elif a.begins_with("--xgopacity="):
			_xg_offs["xg_opacity"] = float(a.substr(12))
		elif a == "--noxgpm":
			_xg_offs["xg_pm_srgb"] = 0.0
		elif a.begins_with("--xgsharpen="):
			_xg_offs["xg_sharpen"] = float(a.substr(12))
		elif a.begins_with("--xgsheetaa="):
			_xg_offs["xg_sheet_aa"] = float(a.substr(12))
		elif a == "--noxglinger":
			_xg_offs["xg_linger"] = false
		elif a == "--noxgtail":


			ExplosionFX.tail_smooth = false
		elif a.begins_with("--xgcompress="):




			var cm: = a.substr(13).to_lower()
			if cm in ["bptc", "astc"]:
				ExplosionFX.xg_compress = cm
			else:
				push_warning("--xgcompress=%s: expected bptc or astc" % cm)
		elif a.begins_with("--smoketest"):
			_smoketest = float(a.substr(12)) if a.length() > 12 else 30.0
			_smoketest_t = 0.6
			_skip_menu = true
		elif a.begins_with("--vfxtest"):



			_fxtest = float(a.substr(10)) if a.length() > 9 else 6.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.VEHICLE
		elif a.begins_with("--rfxtest"):



			_fxtest = float(a.substr(10)) if a.length() > 9 else 4.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.ROCKET
		elif a.begins_with("--sfxtest"):
			_fxtest = float(a.substr(10)) if a.length() > 9 else 5.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.SHELL
		elif a.begins_with("--gradfxtest"):
			_fxtest = float(a.substr(13)) if a.length() > 12 else 8.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.ROCKET
			_fxtest_grad = true
		elif a.begins_with("--hindfxtest"):
			_fxtest = float(a.substr(13)) if a.length() > 12 else 5.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.ROCKET
			_fxtest_air = true
			_fxtest_size = 0.86
		elif a.begins_with("--airfxtest"):

			_fxtest = float(a.substr(12)) if a.length() > 11 else 14.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.AIR_BOMB
		elif a.begins_with("--bfxtest"):





			_fxtest = float(a.substr(10)) if a.length() > 9 else 10.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.BOMB
		elif a.begins_with("--bsfxtest"):
			_fxtest = float(a.substr(11)) if a.length() > 10 else 9.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.BOMB_SMALL
		elif a.begins_with("--hfxtest"):


			_fxtest = float(a.substr(10)) if a.length() > 9 else 12.0
			_fxtest_t = 0.6
			_fxtest_kind = ExplosionFX.Kind.HEAVY_ARTILLERY
		elif a == "--bench":



			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0
			prof_statics = true



			quality.fps_cap = 0
			quality.vsync = false

			_measure_render = true
			_gfx_set = true
			_log = true
			_prof_on = true

			SoldierPose.measure = true

			RicochetFX.measure = true


			TroopBay.measure = true

			ROPE_LINE.measure = true
			_prof_since = Time.get_ticks_usec()
		elif a.begins_with("--combatbench"):


			_combat_bench = true
			_skip_menu = true
			_log = true
			_prof_on = true
			prof_statics = true

			SoldierPose.measure = true

			RicochetFX.measure = true


			TroopBay.measure = true

			ROPE_LINE.measure = true
			_prof_since = Time.get_ticks_usec()
			_measure_render = true
			_gfx_set = true
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0
			quality.fps_cap = 0
			quality.vsync = false
			cfg.teams = 2
			cfg.squads_per_team = 20
			cfg.units_per_squad = 5










			cfg.scale_index = MatchConfig.SCALE_NAME.find("LARGE")
			cfg.vehicles_per_team = 0
			_auto_quit = maxf(float(a.split("=")[1]), 12.0)\
			if a.contains("=") else 30.0
			seed(4242)
			seeded = true
		elif a.begins_with("--tickgate="):

			var parts: = a.substr(11).split(",")
			_tick_gate = Vector3(float(parts[0]) if parts.size() > 0 else -1.0, 
				float(parts[1]) if parts.size() > 1 else -1.0, 
				float(parts[2]) if parts.size() > 2 else -1.0)
		elif a.begins_with("--benchdump="):



			_bench_dump = a.substr(12)
		elif a == "--noidlewallet":



			idle_wallet = false
		elif a == "--noshotsweep":



			_shot_sweep = false
		elif a == "--shotsweepcheck":


			_shot_sweep_check = true
		elif a == "--nodeferanim":

			Soldier.defer_anim = false
		elif a == "--silentvis":


			Soldier.diag_silent = true
		elif a == "--noanim":



			Soldier.diag_no_anim = true
		elif a == "--nopose":

			Soldier.diag_no_pose = true
		elif a.begins_with("--benchpan"):



			_bench_pan = maxf(_arg_float(a, "--benchpan", 3.0), 0.5)\
			if a.contains("=") else 3.0
		elif a == "--nopathbound":


			TacticalMap.bound_search = false
		elif a == "--probefine":


			TacticalMap.probe_fine = true
		elif a == "--nohullpartial":


			TacticalMap.hull_partial_on = false
		elif a == "--hullprobe":



			TacticalMap.probe_hull = true
		elif a == "--log":
			_log = true
		elif a == "--trace":
			_trace = true
		elif a == "--noshoreplants":






			WaterNet.shore_plants = false
		elif a == "--nodunes":













			GroundStyle.no_dunes = true
		elif a == "--notallgrass":


			TerrainProps.no_tall_grass = true
		elif a == "--noimpostors":


			TerrainProps.no_impostors = true
		elif a == "--noleafcut":


			MenMask.enabled = false
		elif a == "--nocanopy":


			GroundStyle.no_canopy = true
		elif a == "--nograssskirt":


			GroundStyle.no_grass_skirt = true
		elif a == "--nowind":






			Weather.force(NAN, 0.0)
		elif a.begins_with("--wind="):


			var wf: = a.substr(7).split(",")
			var wdeg: = float(wf[0])
			var wstr: = NAN
			if wf.size() > 1:
				wstr = float(wf[1])
			Weather.force(wdeg, wstr)
		elif a.begins_with("--sun="):
			var ea: = a.substr(6).split(",")
			_sun_elev = float(ea[0])
			_sun_elev_set = true
			if ea.size() > 1:
				_sun_azim = float(ea[1])
				_sun_azim_set = true
		elif a.begins_with("--sdist="):
			_sun_dist = float(a.substr(8))
			_sun_dist_set = true
		elif a == "--oldsunbias":
			_old_sun_bias = true
		elif a.begins_with("--sbias="):
			var bn: = a.substr(8).split(",")
			_sun_bias = float(bn[0])
			if bn.size() > 1:
				_sun_nbias = float(bn[1])
		elif a == "--wave":

			_wavetest = true
		elif a == "--trenchfight":





			_trenchfight = true
			_digtest = true
			_wavetest = true
		elif a == "--dig":


			_digtest = true
		elif a == "--stake":




			_staketest = true
		elif a == "--posetest":
			_posetest = true
		elif a == "--cartest":
			_cartest = true
		elif a == "--armourcheck":




			_armourcheck = true
			_skip_menu = true
		elif a == "--drivecheck":


			_drivecheck = true
			_skip_menu = true
			_log = true
			if cfg.vehicles_per_team < 2:
				cfg.vehicles_per_team = 2
		elif a == "--armourtest":




			_armourtest = true
		elif a == "--nofootplant":
			Soldier._foot_plant_on = false
		elif a == "--nothrowtakes":


			Soldier.throw_takes_on = false
		elif a == "--nodives":


			Soldier.dive_takes_on = false
		elif a == "--norescueanim":




			Soldier.rescue_takes = false
		elif a == "--norisetakes":


			Soldier.rise_takes = false
		elif a == "--nosettle":






			SoldierBrain.settle_on = false
		elif a == "--noescorts":


			Squad.escorts_enabled = false
		elif a == "--orderveto":


			Squad.order_veto = true
		elif a == "--nowreckcover":


			Vehicle.wreck_cover_shared = false
		elif a == "--nohullavoid":




			Soldier.hull_avoid = false
		elif a == "--nogaits":







			GaitAnim.enabled = false
		elif a == "--nohdr":






			_no_hdr = true
		elif a == "--nosunshadow":




			_no_sun_shadow = true
		elif a == "--noplanting":
			TerrainProps.planting_on = false
		elif a == "--nostoneshadow":
			GroundStyle.stone_shadows = false
		elif a == "--nostones":
			GroundStyle.stones_on = false
		elif a == "--noflashshadow":






			_no_flash_shadow = true
		elif a == "--nowash":







			RotorWash.enabled = false
		elif a == "--radiochirp":


			radio_chirp = true
		elif a == "--oldgunsounds":

			old_gun_sounds = true
		elif a == "--nosounddelay":
			sound_delay = false
		elif a == "--nocracks":
			gun_cracks = false
		elif a == "--nozoomaudio":
			zoom_audio = false
		elif a == "--gunfirelog":
			gunfire_log = true
		elif a == "--cracktest":


			crack_test = true
		elif a == "--oldbooms":


			old_booms = true
		elif a == "--boomtest":

			boom_test = true
		elif a == "--boomtest=drone":

			boom_test = true
			boom_test_drone = true
		elif a == "--olddronesound":

			old_drone_sound = true
		elif a == "--nolimiter":
			master_limiter = false
		elif a == "--landspread":
			land_even = false
		elif a.begins_with("--fardb="):
			far_db = float(a.get_slice("=", 1))
		elif a == "--oldfarcrack":
			far_crack = false
		elif a == "--oldfarshots":
			far_shots = false
		elif a == "--nofardelay":
			far_delay = false
		elif a == "--oldfarsound":

			far_crack = false
			far_shots = false
			far_delay = false
			land_even = false
		elif a == "--nogunpitch":


			gun_pitch = false
		elif a == "--norotorbed":





			no_rotor_bed = true
		elif a == "--nojetbed":
			no_jet_bed = true
		elif a == "--nocamkick":
			_no_cam_kick = true
		elif a.begins_with("--hulls="):




			var hp: = a.substr(8).split(",")
			var hl: Array[int] = []
			for k in 8:
				hl.append(int(hp[k]) if k < hp.size() else 0)
			cfg.bench_hulls = hl
		elif a.begins_with("--engage"):


			_engage = clampf(float(a.split("=")[1]) if a.contains("=") else 0.22, 
				0.02, 1.0)
		elif a.begins_with("--armour="):
			cfg.vehicles_per_team = clampi(int(a.substr(9)), 0, 
				MatchConfig.MAX_VEHICLES)
		elif a.begins_with("--oparmour="):



			cfg.op_enemy_armour = clampi(_arg_int(a, "--oparmour", 
				cfg.op_enemy_armour), -1, MatchConfig.MAX_OP_ARMOUR)
		elif a.begins_with("--credits="):



			var cr: = _arg_int(a, "--credits", cfg.credits)
			cfg.credits = MatchConfig.UNLIMITED_CREDITS if cr <= 0 else cr
			cfg.loadout = null
		elif a.begins_with("--mirror="):



			cfg.op_mirror_force = _arg_int(a, "--mirror", 1) != 0
		elif a.begins_with("--defence="):












			cfg.trench_defence = _arg_force(a, "--defence", cfg.trench_defence)
		elif a.begins_with("--attack="):
			cfg.trench_attack = _arg_force(a, "--attack", cfg.trench_attack)
		elif a.begins_with("--defence-armour="):




			cfg.trench_defence_hulls = _arg_hulls(a, "--defence-armour")
		elif a.begins_with("--wave-armour="):

			var hulls: = _arg_hulls(a, "--wave-armour")
			cfg.trench_attack_tanks = int(hulls[0])
			cfg.trench_attack_apcs = int(hulls[1])
			cfg.trench_attack_grads = int(hulls[2])
		elif a.begins_with("--rts-supply="):













			cfg.rts_supply = maxi(_arg_int(a, "--rts-supply", 735), 0)
		elif a.begins_with("--rts-delivery="):
			cfg.rts_delivery = maxf(_arg_float(a, "--rts-delivery", 
				cfg.rts_delivery), 2.0)
		elif a.begins_with("--grads="):



			cfg.op_grads = clampi(_arg_int(a, "--grads", 1), 0, 
				MatchConfig.MAX_OP_ARMOUR)
		elif a.begins_with("--hinds="):




			cfg.op_hinds = clampi(_arg_int(a, "--hinds", 1), 0, 
				MatchConfig.MAX_OP_ARMOUR)
		elif a.begins_with("--reqtest"):
			_reqtest = true
		elif a.begins_with("--armytest"):





			_armytest = true
			cfg.mode = MatchConfig.Mode.SANDBOX
		elif a == "--mortaridle":
			_mortartest_idle = true
		elif a.begins_with("--mortartest"):






			_mortartest = true
			_mortarcam = true
			if a.contains("="):
				_mortartest_range = clampf(_arg_float(a, "--mortartest", 95.0), 
					MortarBomb.MIN_RANGE + 2.0, MortarBomb.MAX_RANGE - 2.0)
		elif a.begins_with("--mortarcam"):
			_mortarcam = true
		elif a.begins_with("--structtest"):


			_structtest = a.get_slice("=", 1) if a.contains("=") else "bmp"
		elif a.begins_with("--hindtest"):



			_hindtest = true
			_hindcam = true
			if a.contains("="):
				_hindtest_mode = a.get_slice("=", 1)
		elif a.begins_with("--hindcam"):
			_hindcam = true
		elif a.begins_with("--airstriketest"):


			_airstriketest = true
			if a.contains("="):
				_airstriketest_mode = a.get_slice("=", 1)
		elif a.begins_with("--nuketest"):

			_nuketest = true
			if a.contains("="):
				_nuketest_mode = a.get_slice("=", 1)
		elif a == "--noskykeep":
			_no_sky_keep = true
		elif a == "--skytest":



			_skytest = true
		elif a.begins_with("--rangetest"):


			_rangetest = true
			_gradcam = true
			if cfg.op_grads < 1:
				cfg.op_grads = 1
		elif a.begins_with("--gradtest"):





			_gradtest = true
			_gradcam = true
			if cfg.op_grads < 1:
				cfg.op_grads = 1
		elif a.begins_with("--gradcam"):









			_gradcam = true
			_gradcam_impact = a.ends_with("=impact")
			_gradcam_grad = a.ends_with("=grad")
			_gradcam_bm13 = a.ends_with("=bm13")
		elif a.begins_with("--optanks="):
			cfg.op_enemy_tanks = clampi(_arg_int(a, "--optanks", 
				cfg.op_enemy_tanks), 0, MatchConfig.MAX_OP_ARMOUR)
			if cfg.op_enemy_armour < cfg.op_enemy_tanks:
				cfg.op_enemy_armour = cfg.op_enemy_tanks
		elif a == "--nobuild":



			cfg.op_enemy_build = false
		elif a == "--animcheck":
			_animcheck = true
		elif a == "--breachcheck":




			_breachcheck = true
			_skip_menu = true









			seed(20260810)
			seeded = true






			cfg.scale_index = MatchConfig.SCALE_NAME.find("LARGE")
		elif a == "--blastcheck":



			_blastcheck = true
			_skip_menu = true
		elif a == "--dronecheck":






			_dronecheck = true
			_skip_menu = true








			cfg.scale_index = MatchConfig.SCALE_NAME.find("LARGE")
		elif a == "--droneorders":

			_droneorders = true
			_skip_menu = true
			cfg.scale_index = MatchConfig.SCALE_NAME.find("LARGE")
		elif a == "--nodrones":

			cfg.drones = false
		elif a.begins_with("--faction="):


			var f: = Faction.parse(a.substr(10), -1)
			if f < 0:
				push_warning("--faction=: unknown side '%s' (blue, red, rebels)" % a.substr(10))
			else:
				cfg.set_factions(f, cfg.faction_of(1))
		elif a.begins_with("--enemy="):
			var f: = Faction.parse(a.substr(8), -1)
			if f < 0:
				push_warning("--enemy=: unknown side '%s' (blue, red, rebels)" % a.substr(8))
			else:
				cfg.set_factions(cfg.faction_of(0), f)
		elif a == "--third" or a.begins_with("--third="):


			var f3: = Faction.parse(a.substr(8), -1) if a.begins_with("--third=") else -1
			if a.begins_with("--third=") and f3 < 0:
				push_warning("--third=: unknown side '%s' (blue, red, rebels)" % a.substr(8))
			cfg.set_third(true, f3)
		elif a.begins_with("--seats="):


			var lay: Vector2i = MATCH_SEATS.shell_layout()
			if lay == Vector2i.ZERO:
				push_warning("--seats=: '%s' is no layout (sides x seats, six commanders at most: 2x3, 3x2, 6x1)" % a.substr(8))
			else:
				cfg.set_seats(lay.x, lay.y)
		elif a == "--noseatfill":
			cfg.seat_fill = false
		elif a.begins_with("--campaignside="):


			var east: = a.substr(15).to_lower() == "east"
			cfg.set_factions(Faction.Kind.RED if east else Faction.Kind.BLUE, 
				Faction.Kind.BLUE if east else Faction.Kind.RED)
		elif a.begins_with("--look="):



			_look_flag = maxi(0, int(a.substr(7)))
			Faction.harness_look = _look_flag
		elif a == "--upcheck":
			_upcheck = true
			cfg.mode = MatchConfig.Mode.OPERATION
			_skip_menu = true
		elif a == "--opcheck":
			_opcheck = true
			cfg.mode = MatchConfig.Mode.OPERATION
			_skip_menu = true
		elif a.begins_with("--mode="):
			var want: = a.substr(7).to_upper()
			cfg.mode = MatchConfig.MODE_NAME.find(want)






			if cfg.mode < 0 and MatchConfig.MODE_ALIAS.has(want):
				cfg.mode = int(MatchConfig.MODE_ALIAS[want])
				if want == "DEFEND" and cfg.defend_kind == 0:
					cfg.defend_kind = Defend.Kind.LINE
			if cfg.mode < 0:
				for k in MatchConfig.MODE_NAME.size():
					var nm: = String(MatchConfig.MODE_NAME[k])
					if nm.begins_with(want) or nm.split(" ")[-1] == want:
						cfg.mode = k
						break
			if cfg.mode < 0:
				push_error("--mode=%s is not a mode; falling back to SKIRMISH"
					%want)
				cfg.mode = MatchConfig.Mode.SKIRMISH


			if cfg.mode == MatchConfig.Mode.SURVIVAL:
				cfg.survival_map()
		elif a.begins_with("--defend"):
			Defend.shell_word(cfg, a)
		elif a.begins_with("--studiotest"):










			cfg.mode = MatchConfig.Mode.STUDIO
			_skip_menu = true
			studio_demo = a.substr(13) if a.contains("=") else "set"
		elif a == "--sandbox":
			cfg.mode = MatchConfig.Mode.SANDBOX
			_skip_menu = true
		elif a.begins_with("--deploy="):










			cfg.sandbox_spawns = []
			for pair in a.substr(9).split(";", false):
				var xz: PackedStringArray = pair.split(",")
				if xz.size() != 2:
					push_error("--deploy= wants x,z pairs separated by ';'")
					continue
				cfg.sandbox_spawns.append(Vector3(
					float(xz[0]), 0.0, float(xz[1])))
			if cfg.mode != MatchConfig.Mode.SANDBOX:



				cfg.mode = MatchConfig.Mode.SANDBOX
				_skip_menu = true
		elif a.begins_with("--layout="):
			var want: = a.substr(9).to_upper()
			var i: = MatchConfig.LAYOUT_NAME.find(want)
			if i < 0 and want != "":
				for k in MatchConfig.LAYOUT_NAME.size():
					if String(MatchConfig.LAYOUT_NAME[k]).begins_with(want):
						i = k
						break
			cfg.layout = i if i >= 0 else MatchConfig.Layout.COUNTRY
		elif a == "--waterdepth":
			_water_depth_debug = true
		elif a == "--nowater":
			_no_water = true
		elif a == "--nowatersurface":
			_no_water_surface = true
		elif a == "--noruns":

			TrenchRuns.enabled = false
		elif a == "--notrenchroute":

			TrenchRuns.no_route = true
		elif a == "--nogate":



			TrenchRuns.no_gate = true
		elif a.begins_with("--digat="):



			var dxz: = a.substr(8).split(",")
			if dxz.size() >= 2:
				_dig_at = Vector3(float(dxz[0]), 0.0, float(dxz[1]))
			if dxz.size() >= 4:
				_dig_dir = Vector2i(int(dxz[2]), int(dxz[3]))
			if dxz.size() >= 5:
				_dig_len = int(dxz[4])
		elif a.begins_with("--paintat="):





			var pp: = a.substr(10).split(",")
			var at_spawn: = pp.size() >= 1 and pp[0] == "spawn"
			var i0: = 1 if at_spawn else 2
			if at_spawn:
				_paint_at_spawn = true
				_paint_at = Vector3.ZERO
			elif pp.size() >= 2:
				_paint_at = Vector3(float(pp[0]), 0.0, float(pp[1]))
			if pp.size() >= i0 + 2:
				_paint_dir = Vector2(float(pp[i0]), float(pp[i0 + 1]))
			if pp.size() >= i0 + 3:
				_paint_len = maxf(float(pp[i0 + 2]), TrenchBrush.MIN_LEN)
			if pp.size() >= i0 + 4:
				_paint_style = pp[i0 + 3]
			if pp.size() >= i0 + 5:
				_paint_kind = pp[i0 + 4]
			if pp.size() >= i0 + 6:
				_paint_stake = pp[i0 + 5] == "stake"
		elif a == "--nopaint":


			TrenchBrush.enabled = false
		elif a == "--nofront":



			_no_front = true
		elif a == "--noedgespawn":


			_no_edge_spawn = true
		elif a.begins_with("--mapsize="):



			var want: = a.substr(10).to_upper()
			var mi: = TesterMenu.MAP_SIZE_NAME.find(want)
			var step: = mi if mi >= 0 else clampi(int(want), 0, TesterMenu.MAP_SIZE_NAME.size() - 1)
			cfg.village_size = step
			cfg.country_size = step
			cfg.villages_size = step


			cfg.farm_size = step
			tester_size = step
		elif a.begins_with("--farmsize="):


			var want: = a.substr(11).to_upper()
			var fi: = MatchConfig.FARM_SIZE_NAME.find(want)
			cfg.farm_size = fi if fi >= 0 else clampi(int(want), 0, 
				MatchConfig.FARM_SIZES.size() - 1)


			cfg.village_size = clampi(cfg.farm_size, 0, MatchConfig.VILLAGE_SIZES.size() - 1)
		elif a == "--nochimneysmoke":


			ChimneySmoke.enabled = false
		elif a == "--nomusic":

			MenuMusic.enabled = false
		elif a.begins_with("--musicdb="):


			MenuMusic.level_db = float(a.substr(10))
		elif a == "--noprefetch":


			_no_prefetch = true
		elif a == "--villages":




			cfg.layout = MatchConfig.Layout.VILLAGES
			cfg.style = MatchConfig.Style.DESERT
			if cfg.building_rate() <= 0.0:
				cfg.mode = MatchConfig.Mode.OPERATION
		elif a == "--conquest":


			cfg.rts_rules = MatchConfig.RtsRules.LEGACY if RtsConquest.off else MatchConfig.RtsRules.CONQUEST
			if cfg.mode == MatchConfig.Mode.SKIRMISH:
				cfg.mode = MatchConfig.Mode.RTS
		elif a.begins_with("--rtstickets="):
			cfg.rts_tickets = maxi(int(a.substr(13)), 0)
		elif a.begins_with("--ground="):




			var parts: = a.substr(9).split(",")
			var gi: = SandboxGround.from_id(String(parts[0]).to_lower())
			if gi >= 0:
				if cfg.mode == MatchConfig.Mode.SKIRMISH:
					cfg.mode = MatchConfig.Mode.RTS
				var gs: = int(parts[1]) if parts.size() > 1 else SandboxGround.first_size(gi)
				SandboxGround.configure(cfg, gi, gs)
			else:
				push_error("[args] --ground=%s: not one of %s" % [parts[0], ", ".join(SandboxGround.ID)])
		elif a.begins_with("--mapgen="):


			var mg: = MapGen.from_code(a.substr(9))

			if a.substr(9).to_lower() == "new":
				mg = SandboxGround.MAP_DOOR.fresh()
			if mg != null:
				print("[mapgen] playing %s  (%s)" % [mg.code(), mg.summary()])
				if cfg.mode == MatchConfig.Mode.SKIRMISH:
					cfg.mode = MatchConfig.Mode.RTS
				cfg.mapgen = mg.code()
				SandboxGround.configure(cfg, SandboxGround.Ground.GENERATED, 0)
			else:
				push_error("[args] --mapgen=%s: not a map code" % a.substr(9))
		elif a == "--infantry" or a.begins_with("--infantry="):


			cfg.mode = MatchConfig.Mode.RTS
			cfg.infantry = true
			cfg.rts_rules = MatchConfig.RtsRules.LEGACY if RtsConquest.off else MatchConfig.RtsRules.CONQUEST
			var had: = MapGen.from_code(cfg.mapgen) if cfg.mapgen != "" else null

			for ua: String in OS.get_cmdline_user_args():
				if ua.begins_with("--mapgen="):
					var uc: = MapGen.from_code(ua.substr(9))
					if uc != null and uc.urban:
						had = uc
			if had == null or not had.urban:
				var ms: = MapGen.Settings.new()
				ms.urban = true
				var ip: = a.substr(11).split(",") if a.begins_with("--infantry=") else PackedStringArray()
				ms.size = clampi(int(ip[0]), 0, 2) if ip.size() > 0 and ip[0] != "" else 1
				ms.biome = maxi(MapGen.BIOME_KEY.find(String(ip[1]).to_upper()), 0) if ip.size() > 1 else 0
				ms.seed = MapGen.fresh_seed()
				ms.fit()
				var played: MapGen.Settings = SandboxGround.MAP_DOOR.fresh(ms)
				cfg.mapgen = played.code()
				SandboxGround.configure(cfg, SandboxGround.Ground.GENERATED, 0)
			print("[infantry] the infantry mode on %s" % cfg.mapgen)
		elif a == "--capital":


			if cfg.mode == MatchConfig.Mode.CAMPAIGN:
				cfg.capital = true
				cfg.real_east = true
				cfg.set("campaign_start", "onemap")
			else:
				if cfg.mode == MatchConfig.Mode.SKIRMISH:
					cfg.mode = MatchConfig.Mode.RTS
				SandboxGround.configure(cfg, SandboxGround.Ground.CAPITAL, 0)
		elif a == "--realautumn":



			if cfg.mode == MatchConfig.Mode.CAMPAIGN:
				cfg.autumn = true
				cfg.real_autumn = true
				cfg.set("campaign_start", "onemap")
			else:
				if cfg.mode == MatchConfig.Mode.SKIRMISH:
					cfg.mode = MatchConfig.Mode.RTS
				SandboxGround.configure(cfg, SandboxGround.Ground.REAL_AUTUMN, 0)
		elif a == "--realeastlook":


			cfg.real_east = true
		elif a == "--tutorialmission":

			preload("res://scripts/modes/first_battle_gate.gd").configure(cfg)



			_map_seed_flag = int(cfg.map_seed)
		elif a == "--realeast":

			cfg.layout = MatchConfig.Layout.TOWNS
			cfg.style = MatchConfig.Style.SNOW
			cfg.real_east = true
			if cfg.building_rate() <= 0.0:
				cfg.mode = MatchConfig.Mode.OPERATION
		elif a == "--towns" or a == "--village":


			cfg.layout = MatchConfig.Layout.TOWNS
			if cfg.building_rate() <= 0.0:
				cfg.mode = MatchConfig.Mode.OPERATION
		elif a == "--farm" or a == "--farmland":




			cfg.layout = MatchConfig.Layout.FARMLAND
			if cfg.building_rate() <= 0.0:
				cfg.mode = MatchConfig.Mode.OPERATION
		elif a == "--rivers":




			cfg.layout = MatchConfig.Layout.RIVERS
			if cfg.building_rate() <= 0.0:
				cfg.mode = MatchConfig.Mode.OPERATION
		elif a == "--city":





			cfg.layout = MatchConfig.Layout.CITY
			cfg.style = MatchConfig.Style.SNOW
			if cfg.mode == MatchConfig.Mode.SKIRMISH:



				cfg.mode = MatchConfig.Mode.OPERATION
		elif a.begins_with("--style="):
			var want: = a.substr(8).to_upper()

			cfg.autumn = want == "AUTUMN"
			if cfg.autumn:
				want = "GRASSLAND"

			cfg.desert_map = want == "DESERTMAP" or want == "DESERTRIVER"

			cfg.desert_river = want == "DESERTRIVER"
			if cfg.desert_map:
				want = "DESERT"
			var i: = MatchConfig.STYLE_NAME.find(want)




			if i < 0 and want != "":
				for k in MatchConfig.STYLE_NAME.size():
					if String(MatchConfig.STYLE_NAME[k]).begins_with(want):
						i = k
						break
			cfg.style = i if i >= 0 else MatchConfig.Style.PROTOTYPE
		elif a.begins_with("--scale="):
			var want: = a.substr(8).to_upper()
			var i: = MatchConfig.SCALE_NAME.find(want)
			cfg.scale_index = i if i >= 0 else clampi(int(want), 0, 
				MatchConfig.SCALES.size() - 1)
		elif a.begins_with("--teams="):
			cfg.teams = clampi(int(a.substr(8)), 2, 4)
		elif a.begins_with("--squads="):




			cfg.squads_per_team = clampi(_arg_int(a, "--squads", 
				cfg.squads_per_team), 1, MatchConfig.MAX_SQUADS)
		elif a.begins_with("--units="):
			cfg.units_per_squad = clampi(_arg_int(a, "--units", 
				cfg.units_per_squad), 3, MatchConfig.MAX_UNITS)
		elif a.begins_with("--battle="):




			var bw: = a.substr(9).to_upper()




			var bi: = -1
			for i in MatchConfig.BATTLE_NAME.size():
				if (MatchConfig.BATTLE_NAME[i] as String).begins_with(bw):
					bi = i
					break
			if bi < 0 and bw.is_valid_int():
				bi = clampi(int(bw), 0, MatchConfig.BATTLES.size() - 1)
			if bi < 0:
				push_error("--battle=%s is not a size. One of: %s" % [
					bw, ", ".join(MatchConfig.BATTLE_NAME)])
			else:
				cfg.set_battle(bi)
		elif a.begins_with("--reinf="):











			var n: = maxi(0, int(a.substr(8)))
			cfg.reinforce_enabled = n > 0
			if n > 0:
				cfg.op_tickets = n
		elif a.begins_with("--tickets="):
			cfg.tickets = maxi(5, int(a.substr(10)))
		elif a == "--versus":



			cfg.versus = true
		elif a == "--spectator":


			cfg.spectator = true
			_skip_menu = true
		elif a.begins_with("--general="):











			var names: = a.substr(10).split(",", false)
			if names.size() > 0:
				var k: = CommanderPersonality.from_name(names[0])
				if k < 0:
					push_warning("[rts] no general called '%s' -- one of %s"
						%[names[0], ", ".join(CommanderPersonality.KIND_NAME)])
				else:
					cfg.rts_enemy_general = k
			if names.size() > 1:
				var k2: = CommanderPersonality.from_name(names[1])
				if k2 < 0:
					push_warning("[rts] no general called '%s' -- one of %s"
						%[names[1], ", ".join(CommanderPersonality.KIND_NAME)])
				else:
					cfg.rts_ally_general = k2
		elif a == "--duel":






			cfg.mode = MatchConfig.Mode.RTS
			cfg.spectator = true
			_skip_menu = true
		elif a == "--nosnowfall":





			_nosnowfall = true
		elif a == "--noblastsmoke":

			_no_blast_smoke = true
		elif a == "--noturretplume":

			_no_turret_plume = true
		elif a == "--nocookoffjet":

			_no_cookoff_jet = true
		elif a == "--teamarmour":
			_team_armour = 1
		elif a == "--noteamarmour":
			_team_armour = -1
		elif a == "--nogear":


			Vehicle.gear_on = false
		elif a == "--noricochet":

			_no_ricochet = true
		elif a == "--noimpactfx":
			_no_impact_fx = true
		elif a == "--noxgstrikes":
			_no_xg_strikes = true
		elif a == "--noshrapnel":

			_no_shrapnel = true
		elif a == "--nofraghits":
			frag_hits_on = false
		elif a.begins_with("--fragrate="):
			Shrapnel.rate = maxf(float(a.substr(11)), 0.0)
		elif a == "--fragbursts":
			_frag_bursts = true
		elif a == "--nocraters":






			_no_craters = true
		elif a == "--nomenu":
			_skip_menu = true
		elif a == "--nobarecountry":
			_no_bare_country = true
		elif a == "--menu":
			_force_menu = true
		elif a.begins_with("--gfx="):




			var want: = a.substr(6).to_upper().replace("_", " ")
			var gi: = Quality.PRESET_NAME.find(want)
			quality.preset = gi if gi >= 0 else clampi(int(want), 0, 
				Quality.PRESET_NAME.size() - 1)
			_gfx_set = true
		elif a.begins_with("--rscale="):




			_rscale_force = clampf(_arg_float(a, "--rscale", 0.85), 0.2, 2.0)
			_gfx_set = true
		elif a.begins_with("--compatbias="):


			_compat_bias = clampf(_arg_float(a, "--compatbias", COMPAT_SUN_BIAS), 
				0.1, 20.0)
		elif a == "--realtime":











			quality.fps_cap = 30
			_gfx_set = true
			Engine.max_fps = 30
		elif a.begins_with("--fps="):


			quality.fps_cap = maxi(0, _arg_int(a, "--fps", 60))
			cfg.fps_cap = quality.fps_cap
			_gfx_set = true
		elif a == "--novsync" or a == "--vsync":






			quality.vsync = a == "--vsync"
			cfg.vsync = quality.vsync
			_vsync_flag = true
		elif a == "--nosimtarget":


			_sim_target_off = true
		elif a == "--noheavyqueue":



			heavy_queue = false
		elif a == "--nolivehz":



			live_hz = false
		elif a == "--meshdump":





			_meshdump = true
			_skip_menu = true
		elif a == "--debug":
			debug_view = true
	if not seeded:
		randomize()


	if _animcheck or _posetest or _cartest or _armourtest or _upcheck or _blastcheck:
		Soldier.defer_anim = false
	cfg.map_seed = randi() % 1000000 if not seeded else abs(int(randi() % 1000000))
	if _shot_dir != "":
		DirAccess.make_dir_recursive_absolute(_shot_dir)

	if _auto_quit > 0.0 or _log or _trace or _shot_dir != "":
		_skip_menu = true
	if _force_menu:
		_skip_menu = false


func _grab() -> void :






	await get_tree().process_frame
	RenderingServer.force_draw(false, 0.0)
	await get_tree().process_frame
	var img: = get_viewport().get_texture().get_image()
	img.save_png("%s/shot_%03d.png" % [_shot_dir, _shot_n])
	_shot_n += 1









	if _filmreel and film != null:
		film.set_look((film.look + 1) % FilmLook.LOOK_NAME.size())








func _fade_streaks(delta: float, least: Vector2, eye: Vector3, back: Vector3) -> int:
	var write: = 0
	for read in _active_tracers.size():
		var i: int = _active_tracers[read]
		_tracer_t[i] += delta
		var u: float = _tracer_t[i] / _tracer_life[i]
		var mi: = _tracers[i]
		if u >= 1.0:

			var v: float = _tracer_val[i] - delta * 9.0
			if v <= 0.01:
				mi.visible = false
				_tracer_t[i] = -1.0
				_tracer_active[i] = 0
				continue
			_tracer_val[i] = v
			var held: = mi.global_transform
			held.basis.z = _tracer_up[i] * v
			mi.global_transform = held
			_active_tracers[write] = i
			write += 1
			continue
		var flight: float = _tracer_flight[i]
		var v: = 1.0

		if _tracer_ric[i] != 0:
			u = clampf(_ricochet_travel(_tracer_t[i]) / maxf(flight, 0.01), 0.0, 1.0)
			v = 1.0 - u * RICOCHET_TRACER_FADE
		_tracer_val[i] = v
		var dir: Vector3 = _tracer_dir[i]
		var head: Vector3 = _tracer_from[i] + dir * (flight * u)
		var tail: = clampf(flight * u, TRACER_MIN_LEN, _tracer_len[i])
		var wide: float = _tracer_wide[i]
		if _tracer_least[i] != 0:
			wide = maxf(wide, least.x if least.y <= 0.0 else least.y * absf((eye - head).dot(back)))
		mi.global_transform = Transform3D(Basis(dir * tail, _tracer_side[i] * wide, _tracer_up[i] * v), 
			head - dir * (tail * (1.0 + u) * 0.5))
		_active_tracers[write] = i
		write += 1
	return write


func _fade_fx(delta: float) -> void :




	var tracer_write: = 0
	var tracer_count: = _active_tracers.size()



	var least: = TracerLook.least(get_viewport()) if tracer_count > 0 else Vector2.ZERO
	var least_eye: = Vector3.ZERO
	var least_back: = Vector3.ZERO
	if least.y > 0.0:
		var vc: = get_viewport().get_camera_3d()
		least_eye = vc.global_position
		least_back = vc.global_basis.z

	if _tracer_streak:
		tracer_count = 0
		tracer_write = _fade_streaks(delta, least, least_eye, least_back)
	for read in tracer_count:
		var i: int = _active_tracers[read]
		_tracer_t[i] += delta
		var u: float = _tracer_t[i] / _tracer_life[i]
		var mi: = _tracers[i]
		var m: StandardMaterial3D = mi.material_override
		if u >= 1.0:


			m.albedo_color.a = maxf(0.0, m.albedo_color.a - delta * 9.0)
			if m.albedo_color.a <= 0.01:
				mi.visible = false
				_tracer_t[i] = -1.0
				_tracer_active[i] = 0
				continue
			_active_tracers[tracer_write] = i
			tracer_write += 1
			continue
		var from: Vector3 = _tracer_from[i]
		var to: Vector3 = _tracer_to[i]
		var flight: = from.distance_to(to)





		if _tracer_ric[i] != 0:
			u = clampf(_ricochet_travel(_tracer_t[i]) / maxf(flight, 0.01), 0.0, 1.0)
		var head: Vector3 = from.lerp(to, u)


		var tail: = clampf(flight * u, TRACER_MIN_LEN, _tracer_len[i])
		var mid: Vector3 = head.lerp(from, tail * 0.5 / maxf(flight, 0.01))
		mi.global_position = mid
		mi.look_at(to, Vector3.UP)
		var wide: float = _tracer_wide[i]
		if _tracer_least[i] != 0:
			wide = maxf(wide, least.x if least.y <= 0.0
				else least.y * absf((least_eye - mid).dot(least_back)))
		mi.scale = Vector3(wide, wide, tail)






		m.albedo_color.a = 1.0 - u * RICOCHET_TRACER_FADE\
		if _tracer_ric[i] != 0 else 1.0
		_active_tracers[tracer_write] = i
		tracer_write += 1
	_active_tracers.resize(tracer_write)

	var spark_write: = 0
	var spark_count: = _active_sparks.size()
	for read in spark_count:
		var i: int = _active_sparks[read]
		var mi: = _sparks[i]
		var m: StandardMaterial3D = mi.material_override
		m.albedo_color.a = maxf(0.0, m.albedo_color.a - delta * 7.0)
		mi.scale *= 1.0 + delta * 3.0
		if m.albedo_color.a <= 0.0:
			mi.visible = false
			_spark_active[i] = 0
			continue
		_active_sparks[spark_write] = i
		spark_write += 1
	_active_sparks.resize(spark_write)




	if _puffs != null:






		var pt: = _prof_begin()
		_puffs.advance(delta)
		if _puffs_below != null:
			_puffs_below.advance(delta)
		_prof_end(&"puffs", pt)




var grenades: Array = []








var smokes: Array[SmokeCloud] = []








const SMOKE_EVERY: = 3


var _smoke_tally: = {}



var drones: Array = []


const WASH_POOL: = 4
var _washes: Array[RotorWash] = []




var mortars: Array = []







var crushes: = 0
var crush_kills: = 0


var blast_kills: = 0
var explosions: = 0
var rockets_fired: = 0
var shells_fired: = 0







var _team_armour: = 0





func give_crate(who: Soldier) -> AmmoCrate:







	if who == null or who.dead:
		return null
	var c: = AmmoCrate.new()
	c.name = "Crate%d" % crates.size()
	add_child(c)
	c.setup(who.team, who.global_position)
	c.pick_up(who)
	who.carried_crate = c
	crates.append(c)
	return c



func place_crate(who: Soldier) -> void :
	var c: AmmoCrate = who.carried_crate
	if c == null or not is_instance_valid(c):
		return
	who.carried_crate = null



	if AMMO_ERRAND.on:
		c.place(AMMO_ERRAND.box_spot(self, who))
		on_sound(who, c.global_position, Sfx.RESUPPLY, false)

		AMMO_ROUND.begin(self, c, who)
		return
	var at: = who.global_position + - who.global_transform.basis.z * 0.85

	c.place(Vector3(at.x, _deck_under(at + Vector3.UP), at.z))
	on_sound(who, c.global_position, Sfx.RESUPPLY, false)
	AMMO_ROUND.begin(self, c, who)



func take_crate(who: Soldier, c: AmmoCrate) -> void :
	if c == null or not is_instance_valid(c) or c.carried_by != null:
		return
	c.pick_up(who)
	who.carried_crate = c
	on_sound(who, c.global_position, Sfx.RESUPPLY, false)





func nearest_crate(who: Soldier) -> AmmoCrate:
	var best: AmmoCrate = null
	var best_d: = 42.0
	for c in crates:
		if not is_instance_valid(c) or not c.on_ground() or (c.team != who.team and not c.has_meta(&"royale_open")):
			continue
		var d: float = who.global_position.distance_to(c.global_position)
		if d < best_d:
			best_d = d
			best = c
	return best





func team_crate(team_id: int) -> AmmoCrate:
	for c in crates:
		if is_instance_valid(c) and not c.spent() and c.team == team_id\
		and c.depot == null:
			return c
	return null





func put_crate(team_id: int, at: Vector3, yaw: float, depot: Node = null) -> AmmoCrate:
	var c: = AmmoCrate.new()
	c.name = "Crate%d" % crates.size()
	add_child(c)
	var p: = Vector3(at.x, _deck_under(at + Vector3.UP), at.z)
	c.setup(team_id, p)
	c.depot = depot
	c.place(p)
	c.rotation.y = yaw
	crates.append(c)
	on_sound(null, p, Sfx.RESUPPLY, false)
	return c





func crate_at(at: Vector3, reach: = 0.9) -> AmmoCrate:
	var best: AmmoCrate = null
	var best_d: = reach
	for c in crates:
		if not is_instance_valid(c) or c.carried_by != null:
			continue
		var d: = Vector2(c.global_position.x - at.x, c.global_position.z - at.z).length()
		if d < best_d:
			best_d = d
			best = c
	return best


func _track_crates() -> void :
	for i in range(crates.size() - 1, -1, -1):
		var c = crates[i]
		if not is_instance_valid(c) or c.spent():
			crates.remove_at(i)
			continue


		if c.carried_by != null:
			if not is_instance_valid(c.carried_by)\
			or c.carried_by.dead or c.carried_by.downed:
				var owner_pos: Vector3 = c.global_position
				if is_instance_valid(c.carried_by):
					c.carried_by.carried_crate = null
				c.place(Vector3(owner_pos.x, _deck_under(owner_pos + Vector3.UP), owner_pos.z))































const ARMOUR_ORDER_INTERVAL: = 5.0



const ARMOUR_STANDOFF: = 34.0







const APC_STANDOFF: = 18.0
var _armour_t: = 0.0
















































const DRIVE_REACH: = 0.85
const DRIVE_SLACK: = 2.5

var _drive_t: = 0.0
var _drive_leg: = 0
var _drive_from: = {}
var _drive_made: = 0
var _drive_sent: = 0
var _drive_need: = 0.0
var _drive_went: = 0.0
var _drive_shuf: = 0
var _drive_quit: = 0
var _drive_lost: = 0


func _tick_drive_check(delta: float) -> void :
	for i in range(vehicles.size() - 1, -1, -1):
		if not is_instance_valid(vehicles[i]):
			vehicles.remove_at(i)









	for v in vehicles:
		if is_instance_valid(v) and not v.dead:
			v.hp = Vehicle.MAX_HP * 20.0
	_drive_t -= delta
	if _drive_t > 0.0:
		return
	if _drive_leg > 0:
		_score_drive_leg()
	_drive_leg += 1
	_drive_from.clear()



	var reach: float = (arena.half - 6.0) * DRIVE_REACH
	var slowest: = 1.0
	for n in vehicles.size():
		var v: Vehicle = vehicles[n]
		if v.dead:
			continue
		var a: float = TAU * (float(n) / maxf(float(vehicles.size()), 1.0)
			+ float(_drive_leg) * 0.37)
		var to: = map.nearest_free_vehicle(Vector3(cos(a) * reach, 0.0, sin(a) * reach))
		_drive_from[v.get_instance_id()] = [v.global_position, to, v.odometer, 
			v.shuffles, v.gave_up]
		v.order_to(to)
		_drive_sent += 1
		slowest = maxf(slowest, v.global_position.distance_to(to)
			/ Vehicle.TOP_SPEED[v.kind])
	_drive_t = slowest * DRIVE_SLACK






func _score_drive_leg() -> void :
	var lost: = _drive_from.size()
	for v in vehicles:
		if not is_instance_valid(v):
			continue
		var rec: Variant = _drive_from.get(v.get_instance_id())
		if rec == null:
			continue
		lost -= 1
		var start: Vector3 = rec[0]
		var to: Vector3 = rec[1]
		_drive_shuf += v.shuffles - int(rec[3])
		_drive_quit += v.gave_up - int(rec[4])


		var short: = v.global_position.distance_to(to)
		if short < Vehicle.ARRIVE * 2.5:
			_drive_made += 1
			_drive_need += start.distance_to(to)
			_drive_went += maxf(v.odometer - float(rec[2]), 0.01)
		else:





			print("[drivecheck]   %s short by %.1f m (went %.0f of %.0f, %d shuffles)%s"
				%[v.name, short, v.odometer - float(rec[2]), 
					start.distance_to(to), v.shuffles - int(rec[3]), 
					"" if v.has_orders() else "  [ORDER ENDED EARLY]"])
	_drive_lost += lost
	var eff: float = _drive_went / maxf(_drive_need, 0.01)



	print("[drivecheck] leg %d  made=%d/%d  eff=%.2f  shuf=%d  quit=%d  gone=%d"
		%[_drive_leg, _drive_made, _drive_sent - _drive_lost, eff, 
			_drive_shuf, _drive_quit, _drive_lost]
		+ "  drivable=%.0f%%  fallback=%d/%d  %s" % [map.drivable * 100.0, 
			map.veh_fallbacks, map.veh_paths, map.hull_route_line()])




























func _box_wrecks() -> void :
	if arena == null or map == null:
		return
	for v in vehicles:
		if not v.dead or v.wreck_boxed:
			continue



		if v.heli != null and not v.heli.down():
			continue
		v.wreck_boxed = true















		var hull: Vector3 = Vehicle.HULL[v.kind]
		var b: = v.global_transform.basis
		var at: = v.global_position
		var ex: Vector3 = (b * Vector3(hull.x, 0.0, 0.0)).abs()
		var ez: Vector3 = (b * Vector3(0.0, 0.0, hull.z)).abs()
		var fp: = Vector2(ex.x + ez.x, ex.z + ez.z)


		v.wreck_box_id = arena.add_box(Vector3(at.x, 0.0, at.z), 
			Vector3(fp.x, hull.y, fp.y), null, 
			{"phantom": true, "walk": not Vehicle.wreck_cover_shared})


		if net_game != null and Net.tells():
			net_game.vehicles_part.on_wreck_box(v, Vector3(at.x, 0.0, at.z), 
				Vector3(fp.x, hull.y, fp.y), not Vehicle.wreck_cover_shared)

		if not v.dressing:
			_wreck_q.append([v, _round_t])
		_renav(Rect2(at.x - fp.x * 0.5, at.z - fp.y * 0.5, fp.x, fp.y))













func _renav(region: Rect2) -> void :
	var all: Array[Dictionary] = arena.boxes.duplicate()
	if trench != null:
		for b in trench.blockers:
			all.append(b)
	map.dig_update(all, _nav_carve(), region, _nav_block())







func _renav_near(region: Rect2) -> void :
	if map == null or arena == null:
		return
	map.dig_update(_nav_near(region), _nav_carve(), region, _nav_block())











func _on_log(rec: Dictionary, what: StringName) -> void :
	match what:
		&"impact":


			if NukeStrike.any_live():
				var fr: = Engine.get_process_frames()
				if fr != _log_dust_frame:
					_log_dust_frame = fr
					_log_dust_n = 0
				_log_dust_n += 1
				if _log_dust_n > LOG_DUST_A_FRAME:
					return
			_log_dust(rec)
		&"landed":




			if NukeStrike.any_live():
				_log_queue.append(rec)
				return
			_land_log(rec)
		&"gone":

			var qi: = _log_queue.find(rec)
			if qi >= 0:
				_log_queue.remove_at(qi)
				return
			_log_gone(rec)



var _log_queue: Array = []
const LOGS_AN_IDLE_FRAME: = 4
var _log_dust_frame: = -1
var _log_dust_n: = 0
const LOG_DUST_A_FRAME: = 6



func _land_logs() -> void :
	var n: = 0
	while not _log_queue.is_empty() and n < LOGS_AN_IDLE_FRAME:
		var rec: Dictionary = _log_queue.pop_front()
		if not bool(rec.get("dead", false)):
			_land_log(rec)
		n += 1



func _land_log(rec: Dictionary) -> void :
	var t_land: = Time.get_ticks_usec()
	var rect: Rect2 = rec.rect
	if not Net.puppet():
		_evict_log(rec)
	if map != null:
		_renav_near(rect.grow(0.6))
		_reroute_through(rect)
	if cover != null:
		cover.add_static(rec.slots)
	if _log:
		print("[treefall] the trunk's ground and slots taken up in %.2f ms" % [
			(Time.get_ticks_usec() - t_land) / 1000.0])



func _log_gone(rec: Dictionary) -> void :
	if cover != null:
		var held: = {}
		for cp: CoverPoint in rec.slots:
			held[cp] = true
		cover.remove_static(rec.slots)
		for s in soldiers:
			if s.brain != null and is_instance_valid(s.brain)\
			and s.brain.cp != null and held.has(s.brain.cp):
				s.brain.cp = null
	if map != null:
		_renav_near((rec.rect as Rect2).grow(0.6))




func _log_dust(f: Dictionary) -> void :
	var along: Vector3 = Basis(f.axis, float(f.stop)) * Vector3.UP
	var pivot: Vector3 = f.pivot
	var L: float = f.L
	var dir: Vector3 = f.dir
	var tint: = ground_dust_tint()
	for share: float in [0.45, 0.66, 0.86]:
		var p: = pivot + along * (L * share)
		spawn_dust(Vector3(p.x, 0.1, p.z), dir * 0.6 + Vector3.UP, 5, 1.5, 2.6, tint)
	spawn_dust(Vector3(pivot.x, 0.2, pivot.z), dir, 3, 0.9, 1.6, tint)




func _evict_log(lg: Dictionary) -> void :
	var inv: Basis = (lg.basis as Basis).transposed()
	var c: Vector3 = lg.centre
	var hw: float = float(lg.half_w) + Sandbags.BODY_R
	var hl: float = float(lg.len) * 0.5 + Sandbags.BODY_R
	for s in soldiers:
		if not is_instance_valid(s) or s.dead or s.stowed():
			continue
		var p: Vector3 = s.global_position
		if p.y < -0.6 or p.y > 1.6:
			continue
		var l: Vector3 = inv * (p - c)
		if absf(l.x) >= hw or absf(l.z) >= hl:
			continue
		l.x = signf(l.x if absf(l.x) > 0.01 else 1.0) * (hw + 0.08)
		var out: Vector3 = c + (lg.basis as Basis) * l
		s.global_position = Vector3(out.x, p.y, out.z)




















func _drown_check(delta: float) -> void :
	if arena.water == null:
		return
	for v in vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		if v.heli != null:
			continue
		var p: = v.global_position
		if v.ride_y > 0.05 or on_bridge(p):
			continue
		var id: = v.get_instance_id()
		if arena.water.depth_at(Vector2(p.x, p.z)) < DROWN_DEPTH:
			_drowning.erase(id)
			continue







		var since: float = float(_drowning.get(id, 0.0))
		_drowning[id] = since + delta
		if since + delta < DROWN_HOLD:
			continue
		_drowning.erase(id)
		_drowned += 1
		v.take_blast(9999.0, p + Vector3(0, 6.0, 0))
	_drown_men(delta)




















const DROWN_SETTLE: = 0.25
const DROWN_GRACE: = 2.5
var _drownings: = 0


func _drown_men(delta: float) -> void :
	if not DrownMotion.enabled:
		_drown_men_old(delta)
		return
	var w: = arena.water
	for s in soldiers:
		if not is_instance_valid(s) or s.dead or s.drown_t >= 0.0:
			continue
		var p: = s.global_position
		if p.y > WaterNet.WATER_Y - DrownMotion.DEEP:
			continue
		var id: = s.get_instance_id()
		if s.carrier != null or s.being_dragged or s.below\
		or s.blast_state == Soldier.Blast.FLIGHT\
		or w.depth_at(Vector2(p.x, p.z)) <= WaterNet.WADE_DEPTH:
			_drowning.erase(id)
			continue
		var since: float = float(_drowning.get(id, 0.0)) + delta
		_drowning[id] = since
		var thrown: bool = s.downed or s.blast_state != Soldier.Blast.NONE
		if since < (DROWN_SETTLE if thrown else DROWN_GRACE):
			continue
		_drowning.erase(id)
		var how: = "found"
		if _log and s.brain != null:
			var br = s.brain
			how = "found (%s, %s, blast %d, path %d/%d, fell from %s, floor %s, v %s)" % [
				br.state_name(), "moving" if s.is_moving() else "still", s.blast_state, 
				s.path_index, s.path.size(), str(s.fell_from().round()), 
				str(s.is_on_floor()), str(s.velocity.snapped(Vector3.ONE * 0.1))]
		s.into_the_river(0.35, how)




func on_drowning(s: Soldier) -> void :
	_drownings += 1
	if _log:
		var p: = s.global_position
		print("[drown] %s (%s) into the river at %.0f,%.0f: %.2f m deep, %.1f s of struggle; %s"
			%[s.name, TEAM_NAME[s.team % TEAM_NAME.size()], p.x, p.z, 
				arena.water.depth_at(Vector2(p.x, p.z)) if arena.water != null else 0.0, 
				s.drown_len, s.drown_how])



func on_drowned(_s: Soldier) -> void :
	_drowned_men += 1




















func _drown_men_old(delta: float) -> void :
	for s in soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		if s.carrier != null or s.being_dragged or not s.is_on_floor():
			continue
		var p: = s.global_position
		if p.y > WATER_WADE_Y or _on_roadway(p):
			continue
		var id: = s.get_instance_id()
















		if WaterNet.WATER_Y - p.y < DROWN_DEPTH:
			_drowning.erase(id)
			continue

















		if Vector2(s.velocity.x, s.velocity.z).length() > MAN_DROWN_STILL:
			_drowning[id] = 0.0
			continue
		var since: float = float(_drowning.get(id, 0.0))
		_drowning[id] = since + delta
		if since + delta < MAN_DROWN_HOLD:
			continue
		_drowning.erase(id)
		_drowned_men += 1


		s.take_damage(9999.0, null)


func _nav_carve() -> Array:
	var out: Array = []


	out.append_array(DOOR_WAY.carves(arena))


	out.append_array(HescoFob.pit_ways_of(self))
	if trench != null:
		out.append_array(trench.walkable_rects())






		for t: TankPit in pits:
			if is_instance_valid(t) and t.blocking and t.is_inside_tree():
				var i: = out.find(t.carve)
				if i >= 0:
					out.remove_at(i)
					out.append_array(t.carve_pieces())
	for b in arena.bridges:
		if is_instance_valid(b):
			out.append_array(b.lanes())


	for d in _docks_all():
		out.append_array(d.lanes())



	for bk in bunkers:
		if is_instance_valid(bk) and bk.built:
			out.append_array(bk.lanes())


	if supply != null and Fob.pocket_fix:
		for f in supply.fobs:
			if is_instance_valid(f):
				out.append_array(f.lanes())

	if supply != null and FobBunker.enabled:
		for f in supply.dug_hosts():
			if is_instance_valid(f) and f.dug != null:
				out.append_array(f.dug.lanes())
	return out



const ROAD_PLANKS: = preload("res://scripts/world/road_planks.gd")

const DOOR_WAY: = preload("res://scripts/ai/door_way.gd")




func _docks_all() -> Array:
	var out: Array = []
	if supply == null:
		return out
	for f in supply.facilities:
		if is_instance_valid(f) and f.kind == Facility.Kind.DOCKS and f.built\
		and f._docks != null:
			out.append(f._docks)
	return out


func _docks_slots() -> Array:
	var out: Array = []
	for d in _docks_all():
		out.append_array(d.slots)
	return out




func _nav_block() -> Array:
	var out: Array = []












	if Vehicle.wreck_cover_shared:
		for v in vehicles:



			if is_instance_valid(v) and v.dead and v.wreck_boxed and v.is_inside_tree():
				out.append({"at": v.global_position, 
					"basis": v.global_transform.basis, 
					"size": Vehicle.HULL[v.kind]})


	if arena.growth != null and not arena.growth.logs.is_empty():
		out.append_array(arena.growth.nav_blocks())


	if not BomberWreck.all.is_empty():
		out.append_array(BomberWreck.all_nav_blocks())

	for d in _docks_all():
		out.append_array(d.nav_blocks())



	if trench != null:
		out.append_array(trench.nav_blocks())





	if not TankPit.old:
		for t: TankPit in pits:
			if not is_instance_valid(t) or not t.built or t.released:
				continue
			var hb: = t.hull_block()
			if not hb.is_empty():
				out.append(hb)
			out.append({"veh_only": t.carve.grow(PIT_HULL_PAD)})


	if not Outpost.live.is_empty():
		out.append_array(Outpost.nav_blocks_all(self))



	for bk in bunkers:
		if is_instance_valid(bk) and bk.built:
			out.append_array(bk.nav_blocks())


	if supply != null and FobBunker.enabled:
		for f in supply.dug_hosts():
			if is_instance_valid(f) and f.dug != null:
				out.append_array(f.dug.nav_blocks())

	for fh in FobHouse.all:
		out.append_array(fh.nav_blocks())


	if trench != null:
		for sp in trench.parapets:
			if is_instance_valid(sp) and sp.built:
				out.append_array(sp.nav_blocks())

	if arena.terraces != null and is_instance_valid(arena.terraces):
		out.append_array(arena.terraces.nav_blocks())


		out.append_array(WildFlank.nav_rects(arena.half))

	out.append_array(HULL_KEEP_OUT.blocks(self))

	if not arena.halls.is_empty():
		out.append_array(IndustrialDress.nav_blocks(arena))


	if PanelRubble.shut_to_hulls:
		for b in arena.blocks:
			if not is_instance_valid(b):
				continue
			for h in b.rubbles:
				var hr: Rect2 = h.hull_rect() if h != null else Rect2()
				if hr.size.x > 0.0:
					out.append({"veh_only": hr})
	if arena.water == null:
		return out
	out.append_array(arena.water.wade_blocks())



	out.append_array(arena.water.bank_veh_blocks())





	for b in arena.bridges:
		if is_instance_valid(b):
			out.append_array(b.nav_blocks())
	return out











func bridge_ride_y(p: Vector3) -> float:
	for b in arena.bridges:
		if not is_instance_valid(b):
			continue
		var y: = b.ride_y(p)
		if y > 0.0:
			return y
	return 0.0















func _on_roadway(p: Vector3) -> bool:
	var y: = bridge_ride_y(p)
	return y > 0.0 and absf(p.y - y) < ROADWAY_NEAR



func on_bridge(p: Vector3) -> bool:
	for b in arena.bridges:
		if is_instance_valid(b) and b.on_bridge(p):
			return true
	return false


func _track_armour(delta: float) -> void :
	for i in range(vehicles.size() - 1, -1, -1):
		if not is_instance_valid(vehicles[i]):
			vehicles.remove_at(i)
	_drown_check(delta)
	_box_wrecks()
	_armour_t -= delta
	if _armour_t > 0.0:
		return
	_armour_t = ARMOUR_ORDER_INTERVAL
	for v in vehicles:
		if v.player or v.dead:
			continue






		if v.is_logistics():
			continue



		if v.is_battery():
			continue





		if v.pit != null:
			continue





		if operation != null and operation.commander != null\
		and operation.commander.commanded(v):
			continue







		if rts_commander != null and rts_commander.armour != null\
		and rts_commander.armour.commanded(v):
			continue

		if rts_commander != null and rts_commander.air != null\
		and v.heli != null and rts_commander.air.commanded(v):
			continue




		if sandbox != null and sandbox.commands_hull(v):
			continue


		if survival != null and survival.commanded(v):
			continue

		if hunt != null and hunt.commanded(v):
			continue


		if campaign != null and campaign.commanded(v):
			continue






		if v.hull_direct != null and not UserArgs.args.has("--oldtrackdirect"):
			continue
		var to: = _armour_destination(v)
		if to != Vector3.INF:
			v.order_to(to)



func _armour_destination(v: Vehicle) -> Vector3:
	var focus: = _contact_centre(v.team)
	if focus == Vector3.INF:
		focus = default_objective(v.team, v.global_position)
	var stand: float = ARMOUR_STANDOFF if v.is_tank() else APC_STANDOFF




	var own: = _team_centre(v.team)
	var from: = own if own.distance_to(focus) > 4.0 else v.global_position
	var back: = from - focus
	back.y = 0.0
	if back.length() < 1.0:
		back = v.global_position - focus
		back.y = 0.0
	if back.length() < 1.0:
		return focus
	var want: = focus + back.normalized() * stand


	if v.global_position.distance_to(focus) < stand * 0.8:
		return v.global_position




	if map != null and map.covers(want):
		return map.nearest_free_vehicle(want)
	return Vector3(want.x, 0.0, want.z)








func _contact_centre(team: int) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for sq in squads:
		if sq.team != team:
			continue
		for pos in sq.threat_positions(Squad.STOREY_DECK):
			c += pos
			n += 1
	if n == 0:
		return Vector3.INF
	return c / float(n)






func _track_grenades() -> void :
	for i in range(grenades.size() - 1, -1, -1):
		if not is_instance_valid(grenades[i]) or not grenades[i].live:
			grenades.remove_at(i)
	for i in range(drones.size() - 1, -1, -1):
		if not is_instance_valid(drones[i]) or not drones[i].live:
			drones.remove_at(i)
	for i in range(mortars.size() - 1, -1, -1):
		if not is_instance_valid(mortars[i]):
			mortars.remove_at(i)
	for i in range(smokes.size() - 1, -1, -1):
		if not is_instance_valid(smokes[i]) or not smokes[i].live:
			smokes.remove_at(i)




func register_smoke(c: SmokeCloud) -> void :
	if not smokes.has(c):
		smokes.append(c)




	if c.team >= 0 and c.team < smoke_laid.size():
		smoke_laid[c.team] += 1















func smoke_blocks(a: Vector3, b: Vector3) -> bool:
	if smokes.is_empty():
		return false
	if not smoke_plan_on:
		return _smoke_blocks_plain(a, b)

	var out: = false
	var mid: = (a + b) * 0.5
	var half: = a.distance_to(b) * 0.5
	var px: = b.x - a.x
	var pz: = b.z - a.z
	var pl: = px * px + pz * pz
	var inv: = 1.0 / pl if pl > 1e-05 else 0.0
	for c in smokes:
		if not is_instance_valid(c):
			continue
		var sc: SmokeCloud = c
		if not sc.live or not sc.conceals:
			continue
		var rc: float = sc.reach_now
		var st: Vector3 = sc.seat
		var reach: = half + rc
		if mid.distance_squared_to(st) > reach * reach:
			continue

		if sc._plate_slot >= 0 and not sc.in_room:
			var cx: = st.x - a.x
			var cz: = st.z - a.z
			var u: = clampf((cx * px + cz * pz) * inv, 0.0, 1.0)
			var ex: = px * u - cx
			var ez: = pz * u - cz
			if ex * ex + ez * ez > rc * rc:
				continue
		if sc.blocks(a, b):
			out = true
			break
	if smoke_verify:
		_smoke_verify(a, b, out)
	return out


















static var smoke_plan_on: bool = not SpeedSwitch.old("smokeplan")



static var smoke_verify: = false
static var smoke_verify_asked: = 0
static var smoke_verify_wrong: = 0
static var smoke_verify_stale: = 0
static var smoke_verify_clouds: = 0
static var smoke_verify_skipped: = 0
static var smoke_verify_badskip: = 0


func _smoke_verify(a: Vector3, b: Vector3, out: bool) -> void :
	var wrong: = 1 if out != _smoke_blocks_plain(a, b) else 0
	var stale: = 0
	var n: = 0
	var skipped: = 0
	var bad: = 0
	var mid: = (a + b) * 0.5
	var half: = a.distance_to(b) * 0.5
	var px: = b.x - a.x
	var pz: = b.z - a.z
	var pl: = px * px + pz * pz
	var inv: = 1.0 / pl if pl > 1e-05 else 0.0
	for c in smokes:
		if not is_instance_valid(c):
			continue
		var sc: SmokeCloud = c
		if not sc.live or not sc.conceals:
			continue
		n += 1
		var rc: = sc.reach()
		if sc.reach_now != rc:
			stale += 1
		if sc._plate_slot < 0 or sc.in_room or mid.distance_squared_to(sc.seat) > (half + rc) * (half + rc):
			continue
		var cx: = sc.seat.x - a.x
		var cz: = sc.seat.z - a.z
		var u: = clampf((cx * px + cz * pz) * inv, 0.0, 1.0)
		var ex: = px * u - cx
		var ez: = pz * u - cz
		if ex * ex + ez * ez > rc * rc:
			skipped += 1
			if sc.blocks(a, b):
				bad += 1
	if TickCrew.phase:
		TickCrew.tally(&"Game.smoke_verify_asked")
		TickCrew.tally(&"Game.smoke_verify_clouds", n)
		if skipped > 0:
			TickCrew.tally(&"Game.smoke_verify_skipped", skipped)
		if wrong > 0:
			TickCrew.tally(&"Game.smoke_verify_wrong", wrong)
		if stale > 0:
			TickCrew.tally(&"Game.smoke_verify_stale", stale)
		if bad > 0:
			TickCrew.tally(&"Game.smoke_verify_badskip", bad)
		return
	smoke_verify_asked += 1
	smoke_verify_clouds += n
	smoke_verify_skipped += skipped
	smoke_verify_wrong += wrong
	smoke_verify_stale += stale
	smoke_verify_badskip += bad




func _smoke_blocks_plain(a: Vector3, b: Vector3) -> bool:
	for c in smokes:




		if not is_instance_valid(c) or not c.live or not c.conceals:
			continue



		var mid: = (a + b) * 0.5





		var reach: = a.distance_to(b) * 0.5 + c.reach()
		if mid.distance_squared_to(c.seat) > reach * reach:
			continue
		if c.blocks(a, b):
			return true
	return false




func register_drone(d: Node) -> void :
	if not drones.has(d):
		drones.append(d)




































func on_explosion(at: Vector3, _team: int, normal: = Vector3.UP, size: = 1.0, 
		kind: = ExplosionFX.Kind.GRENADE, sound_db: = 0.0, 
		ground_shock: = false, air: = false, frag_seed: = -1, drone: = false, 
		light_tint: = Color(1.0, 1.0, 1.0), struck: = false) -> void :

	if frag_seed < 0 and _frag_nest >= 0:
		_frag_kids += 1
		frag_seed = hash(_frag_nest * 131 + _frag_kids) & 2147483647
	elif frag_seed < 0:
		frag_seed = shrapnel.next_seed() if shrapnel != null else 0
	var frag_parent: = _frag_nest
	var frag_parent_kids: = _frag_kids
	_frag_nest = frag_seed
	_frag_kids = 0




	if net_game != null:
		if Net.tells():
			net_game.ev_explosion(at, _team, normal, size, kind, sound_db, ground_shock, air, 
				frag_seed, drone, struck, light_tint != Color(1.0, 1.0, 1.0))
		net_game.mute += 1

	if campaign != null:
		OneMapDepots.blast(self, at, _team, size, kind)

	if Net.role != Net.Role.CLIENT:
		IED_FIELD.blast_near(self, at, size)

	if not Outpost.live.is_empty() and Net.role != Net.Role.CLIENT:
		OutpostShelter.blast(self, at, kind)

	if not Mall.live.is_empty():
		Mall.on_blast(at, 3.0 + size * 3.0)
	var explosion_t: = _prof_begin()
	var explosion_part_t: = explosion_t
	explosions += 1





	var boom_size: = size
	size *= _explosion_preset.tier_size(kind)
	on_sound(null, at, Sfx.BOMB if kind == ExplosionFX.Kind.AIR_BOMB else Sfx.BLAST, 
		true, sound_db, audio.gunfire.boom_class(kind, ground_shock, drone, boom_size, air)
			if audio != null and audio.gunfire != null else -1, boom_size)


	if kind == ExplosionFX.Kind.AIR_BOMB and _airstrike_impacts.size() < 64:
		_airstrike_impacts.append(at)



	if map != null and not Net.puppet():
		for t in cfg.teams:
			map.stamp_fire(t, at, 1.6)




	var room: = {}
	if RoomBlast.on and _explosions != null and RoomBlast.KINDS.has(kind) and _explosions.has_room_takes():
		var room_floor: = _deck_under(at)
		var room_roof: = RoofStrike.deck_under(get_world_3d().direct_space_state, at)
		if is_nan(room_roof) or room_roof <= room_floor:
			room = RoomBlast.seat_of(self, at, kind, room_floor, ground_shock and kind == ExplosionFX.Kind.ROCKET)
	var flash: = OmniLight3D.new()


	flash.light_color = _explosion_preset.flash_color * light_tint

	var oomph: = BlastFlashFX.light_oomph()
	flash.light_energy = _explosion_preset.flash_energy * size * oomph
	flash.omni_range = _explosion_preset.flash_range * size

	if not room.is_empty():
		flash.omni_range = minf(flash.omni_range, RoomBlast.light_reach(room))
	flash.position = at










	var privileged: = kind == ExplosionFX.Kind.VEHICLE\
	and _explosion_preset.vehicle_shadow
	var reach: float = _explosion_preset.flash_shadow_range\
	* (_explosion_preset.vehicle_shadow_reach if privileged else 1.0)




	var ceiling: int = _explosion_preset.vehicle_shadow_max if privileged\
	else _explosion_preset.flash_shadow_max
	var shadowed: = _explosion_preset.flash_shadows and not _no_flash_shadow\
	and quality.flash_shadow() and _shadow_flashes < ceiling\
	and (camera == null or camera.global_position.distance_to(at) <= reach)
	if shadowed:




















		if _log:
			print("[flashshadow] kind=%d size=%.2f range=%.1f d=%.1f live=%d" % [
				kind, size, flash.omni_range, 
				0.0 if camera == null else camera.global_position.distance_to(at), 
				_shadow_flashes + 1])
		flash.shadow_enabled = true



		flash.shadow_bias = 0.04
		flash.shadow_normal_bias = 1.4
		_shadow_flashes += 1
	add_child(flash)




	if _explosion_preset.pop_enabled:
		var pop: = OmniLight3D.new()
		pop.light_color = _explosion_preset.pop_color * light_tint
		pop.light_energy = _explosion_preset.pop_energy * size * oomph
		pop.omni_range = _explosion_preset.pop_range * size
		if not room.is_empty():
			pop.omni_range = minf(pop.omni_range, RoomBlast.light_reach(room))
		pop.position = at


		add_child(pop)
		var pt: = create_tween()
		pt.tween_interval(_explosion_preset.pop_hold)
		pt.tween_property(pop, "light_energy", 0.0, _explosion_preset.pop_time)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		pt.tween_callback(pop.queue_free)





	var ft: = create_tween()
	ft.tween_interval(_explosion_preset.pop_hold)
	ft.tween_property(flash, "light_energy", 
		_explosion_preset.flash_energy * size * _explosion_preset.flash_glow_level * oomph, 
		_explosion_preset.flash_time)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	ft.tween_property(flash, "light_energy", 0.0, _explosion_preset.flash_glow_time)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if shadowed:


		ft.tween_callback( func() -> void : _shadow_flashes = maxi(_shadow_flashes - 1, 0))
	ft.tween_callback(flash.queue_free)



	var n: = normal.normalized() if normal.length_squared() > 0.01 else Vector3.UP
	var sideways: = absf(n.y) < 0.6
	for i in int(10.0 * size):
		var spark_idx: = _spark_i
		var sp: = _sparks[spark_idx]
		_spark_i = (_spark_i + 1) % maxi(mini(_spark_cap, _sparks.size()), 1)
		if _spark_active[spark_idx] == 0:
			_spark_active[spark_idx] = 1
			_active_sparks.append(spark_idx)
		sp.visible = true
		sp.global_position = at + n * randf_range(0.1, 0.9) * size + Vector3(
			randf_range(-0.45, 0.45), randf_range(-0.2, 0.6), randf_range(-0.45, 0.45)) * size
		sp.scale = Vector3.ONE * randf_range(1.0, 2.2) * size
		var m: StandardMaterial3D = sp.material_override
		m.albedo_color = Color(1.0, 0.86, 0.5, 1.0)


	if sideways:
		for i in 4:
			_spawn_puff(at + Vector3(randf_range(-0.5, 0.5), randf_range(-0.7, 0.9), 
				randf_range(-0.5, 0.5)), n)

	_prof_end(&"explosion_setup", explosion_part_t)
	explosion_part_t = _prof_begin()
	var ground_y: = _deck_under(at)



	var roof_y: = RoofStrike.deck_under(get_world_3d().direct_space_state, at)
	if not is_nan(roof_y) and roof_y > ground_y:
		ground_y = roof_y






	var cloth: = _cloth_under(at)
	if not is_nan(cloth):
		ground_y = cloth




	var on_block: = BlockHitFX.seat_of(arena, at, normal)
	if int(on_block.seat) == BlockHitFX.Seat.WALL:
		ground_y = float(on_block.deck)




	var deck_y: = ground_y
	if struck:
		struck_blasts += 1
		ground_y = at.y - 0.45
	else:
		_scar_ground(at, ground_y, size, _small_scar(kind, ground_shock))
	_prof_end(&"explosion_scar", explosion_part_t)




	var wall_k: float = SmokeCloud.ROOM_SMOKE.wall_k(self, at, kind, drone) if room.is_empty() else 1.0
	if _explosions != null:
		explosion_part_t = _prof_begin()
		_explosions.linger_k = SmokeCloud.ROOM_SMOKE.WALL_LINGER_K if wall_k < 1.0 else 1.0



		_house_wall_now = HouseHitDust.wall_hit(self, at, normal, kind, boom_size, ground_shock, air, not room.is_empty()
			or struck)
		_house_plays = HouseHitDust.played
		_explosions.plate_off_once = _house_wall_now

		_explosions.aircraft_once = struck and air
		var haze: = _explosions.blast(at, ground_y, size * wall_k, kind, ground_shock, air, 
			not is_nan(cloth), BlockHitFX.Seat.WALL if struck else int(on_block.seat), room)
		_explosions.linger_k = 1.0







		if _explosions.lights_own_fire() or not room.is_empty():
			ft.kill()
			ft = create_tween()
			ft.tween_interval(_explosion_preset.pop_hold)
			ft.tween_property(flash, "light_energy", 0.0, _explosion_preset.flash_time)\
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			if shadowed:
				ft.tween_callback( func() -> void : _shadow_flashes = maxi(_shadow_flashes - 1, 0))
			ft.tween_callback(flash.queue_free)
		_prof_end(&"explosion_visual", explosion_part_t)






		if _fxtest > 0.0 or _explolab > 0.0 or _brew_hull != null or _gradcam\
		or _plates_log():
			print("[plates]%s %s at (%.0f, %.0f): %s" % [
				"" if Net.role == Net.Role.OFF else (" host" if Net.role == Net.Role.HOST
					else " joiner"), 
				ExplosionFX.Kind.keys()[kind], at.x, at.z, _explosions.describe_last()])







		if haze != null and _explosion_preset.blast_smoke_conceal:
			register_smoke(haze)



	if _building_fire != null:
		_building_fire.on_blast(self, at, normal, kind, struck, not room.is_empty())






	if struck and air:
		struck_air_blasts += 1
	else:
		BlastDebris.on_blast(self, at, deck_y if struck else ground_y, n, boom_size, kind, ground_shock, frag_seed, 
			int(on_block.seat), not room.is_empty())

	CommTower.blast(at, kind, boom_size, ground_shock and kind == ExplosionFX.Kind.ROCKET)


	if int(on_block.seat) != BlockHitFX.Seat.NONE:
		var block_fx: = BlockHitFX.of(self)
		if block_fx != null:
			block_fx.on_blast(at, normal, kind, boom_size, 
				ground_shock and kind == ExplosionFX.Kind.ROCKET, on_block, not room.is_empty())

	if not room.is_empty():
		RoomBlast.on_blast(self, at, room, kind, boom_size, frag_seed)






	if shrapnel != null and not struck:
		shrapnel.burst(at, ground_y, n, size / maxf(_explosion_preset.tier_size(kind), 0.01), 
			kind, ground_shock, air, frag_seed, room)

	explosion_part_t = _prof_begin()



	if not PerfLab.no_destruction and not struck:
		var ugv_k: float = Vehicle.UGV_HULL.carve_k(kind, boom_size)
		if ugv_k > 0.0:
			Vehicle.UGV_HULL.drawn(boom_size)


		_room_blast_now = not room.is_empty()

		_hand_blast_now = SmokeCloud.ROOM_SMOKE.on and kind == ExplosionFX.Kind.GRENADE and not drone
		_damage_terrain(at, size * (ugv_k if ugv_k > 0.0 else TosRocket.carve_k(kind, boom_size)), kind, 
			TosRocket.building_k(kind, boom_size))
		_hand_blast_now = false
		_room_blast_now = false

	if _house_wall_now and HouseHitDust.played == _house_plays:
		HouseHitDust.play_unbreached(self, at, normal)
	_house_wall_now = false
	_prof_end(&"explosion_terrain", explosion_part_t)





	CAMO_NET.blast(self, at, _explosion_preset.breach_radius(kind) * size
		* TerrainProps.TREE_BLAST * TreeBlast.REACH)




	if trench != null and not Net.puppet() and not trench.netting.is_empty():
		trench.net_blast(at, _explosion_preset.breach_radius(kind) * size)
	_prof_end(&"explosion", explosion_t)

	_frag_nest = frag_parent
	_frag_kids = frag_parent_kids
	if net_game != null:
		net_game.mute -= 1




var _xg_dark_lift_pin: = -1.0







var _xg_offs: = {}





var _plates_log_state: = -1

func _plates_log() -> bool:
	if _plates_log_state < 0:
		_plates_log_state = 0
		for a in UserArgs.args:
			if a.begins_with("--nettest"):
				_plates_log_state = 1
	return _plates_log_state == 1


































func _small_scar(kind: int, grad: bool) -> float:
	if grad or _explosions == null:
		return 1.0
	if kind == ExplosionFX.Kind.GRENADE or kind == ExplosionFX.Kind.ROCKET:
		return _explosion_preset.xg_small_scar if _explosions.draws_layered(kind) else 1.0
	return 1.0


func _scar_ground(at: Vector3, ground_y: float, size: float, scale: = 1.0) -> void :
	if _no_craters or arena == null or arena.craters == null\
	or not _explosion_preset.scar_enabled:
		return


	if ground_y > 0.5 or ground_y < -0.4:
		return
	var r: = _explosion_preset.scar_radius(size) * scale
	var seat: = Vector3(at.x, 0.0, at.z)
	var develop: = _explosion_preset.scar_develop(r)
	if large_battle_ai():
		arena.craters.queue_stamp(seat, r, develop)
	else:
		arena.craters.stamp(seat, r, develop)















const CAR_CHAIN_MAX: = 5



const CAR_BLAST_SIZE: = 0.62

var _car_chain: = 0

func _car_brews_up(at: Vector3) -> void :
	if _car_chain >= CAR_CHAIN_MAX:
		return
	_car_chain += 1
	on_explosion(at + Vector3(0.0, 0.75, 0.0), -1, Vector3.UP, CAR_BLAST_SIZE, 
		ExplosionFX.Kind.VEHICLE)





func car_burst_seed() -> int:
	if _car_chain >= CAR_CHAIN_MAX:
		return -1
	_car_chain += 1
	if _frag_nest >= 0:
		_frag_kids += 1
		return hash(_frag_nest * 131 + _frag_kids) & 2147483647
	return shrapnel.next_seed() if shrapnel != null else 0



func car_burst(at: Vector3, spray: int) -> void :
	on_explosion(at + Vector3(0.0, 0.75, 0.0), -1, Vector3.UP, CAR_BLAST_SIZE, 
		ExplosionFX.Kind.VEHICLE, 0.0, false, false, spray)



func _damage_terrain(at: Vector3, size: float, kind: int, power_k: = 1.0) -> void :
	if arena == null:
		return
	var radius: = _explosion_preset.breach_radius(kind) * size
	var power: = _explosion_preset.breach_power(kind) * size * power_k
	if radius <= 0.0 or power <= 0.0:
		return
	_break_ground(at, radius, power)
















const CRUSH_HOUSE_WARNING: = 0.75



const CRUSH_HOUSE_INSET: = 0.75


func crush_terrain(at: Vector3, radius: float, power: float, 
		travel: = Vector3.ZERO, min_breach_width: = 0.0, 
		debris_throw: = 0.65) -> bool:
	if arena == null or radius <= 0.0 or power <= 0.0:
		return false



	if net_game != null:
		if Net.tells():
			net_game.ev_crush(at, radius, power, travel, min_breach_width, debris_throw)
		net_game.mute += 1
	crushes += 1
	var changed: = _break_ground(at, radius, power, debris_throw, true, 
		min_breach_width)
	if changed:



		spawn_dust(at + Vector3(0.0, 0.25, 0.0), travel, 
			8 + int(debris_throw * 7.0), 1.15 + debris_throw * 0.35, 1.8)
		on_sound(null, at + Vector3(0.0, 0.7, 0.0), Sfx.IMPACT, true, 
			2.0 + debris_throw * 3.0)
	if net_game != null:
		net_game.mute -= 1
	return changed


















func _damage_structures(at: Vector3, radius: float, power: float) -> void :
	if supply == null or radius <= 0.0 or power <= 0.0:
		return
	var take: float = RtsSettings.i().structure_blast_take
	if take <= 0.0:
		return
	for f in supply.fobs:
		if not is_instance_valid(f) or f.hp <= 0.0:
			continue
		var d: float = maxf(_flat_gap(at, f.global_position, f.pad() * 0.5), 0.0)
		if d > radius:
			continue
		f.take_blast(power * take * (1.0 - d / radius), at)

	for p in supply.posts:
		if not is_instance_valid(p) or p.hp <= 0.0:
			continue
		var dp: float = maxf(_flat_gap(at, p.global_position, p.pad() * 0.5), 0.0)
		if dp > radius:
			continue
		p.take_blast(power * take * (1.0 - dp / radius), at)
	for fac in supply.facilities:
		if not is_instance_valid(fac) or fac.hp <= 0.0:
			continue


		var d2: float = maxf(fac.blast_gap(at), 0.0)
		if d2 > radius:
			continue
		fac.take_blast(power * take * (1.0 - d2 / radius), at)




func _flat_gap(at: Vector3, centre: Vector3, half: float) -> float:
	var dx: = absf(at.x - centre.x) - half
	var dz: = absf(at.z - centre.z) - half
	return Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length()




func _break_ground(at: Vector3, radius: float, power: float, 
		throw: = 1.0, ramming: = false, min_breach_width: = 0.0, 
		shake: = true, trees: = true, stamp: = true) -> bool:
	var terrain_part_t: = _prof_begin()
	var hit: = arena.damage_sphere(at, radius, power, ramming, min_breach_width)
	_prof_end(&"terrain_boxes", terrain_part_t)
	var dirty: PackedInt32Array = hit.dirty
	var opened: Array = hit.opened


	if not (hit.get("plain", []) as Array).is_empty():
		HouseInside.burst(self, hit.plain, at, power)

	if not (hit.get("furniture", []) as Array).is_empty():
		HouseInside.splinter(self, hit.furniture, at)


	var carved: Array = opened.duplicate() if float(hit.breach_r) > 0.0 else []
	var loose_changed: = 0










	terrain_part_t = _prof_begin()
	var tp_sub: = _prof_begin()
	if arena.city_props != null:
		loose_changed += arena.city_props.blast(at, radius, power)
	_prof_end(&"tp_street", tp_sub)


	if arena.growth != null and trees:





		if not arena.growth.on_log.is_valid():
			arena.growth.on_log = _on_log
		var tpg: = _prof_begin()
		var felled_now: Array[Dictionary] = arena.growth.blast(at, radius, power, ramming, shake)
		_prof_end(&"tp_growth", tpg)
		for tree in felled_now:
			loose_changed += 1
			if int(tree.box) >= 0:
				dirty.append(int(tree.box))
			var cleared: Rect2 = tree.rect
			if cleared.size.x > 0.0:
				opened.append(cleared)
	tp_sub = _prof_begin()
	if arena.props != null:
		for wreck in arena.props.blast(at, radius, power, ramming):
			loose_changed += 1







			if int(wreck.box) >= 0:
				dirty.append(int(wreck.box))
			var lost: Rect2 = wreck.rect
			if lost.size.x > 0.0:
				opened.append(lost)


			if wreck.has("car"):
				if not wreck.has("crushed"):
					arena.props.cars.burst(int(wreck.car))
				continue
			_car_brews_up(wreck.at)
	_prof_end(&"tp_wrecks", tp_sub)
	tp_sub = _prof_begin()





	if arena.village != null and arena.village.has_method(&"blast"):
		for bay in arena.village.call(&"blast", at, radius, power, ramming):
			loose_changed += 1
			if int(bay.box) >= 0:
				dirty.append(int(bay.box))
			var down: Rect2 = bay.rect
			if down.size.x > 0.0:
				opened.append(down)





	_prof_end(&"tp_fences", tp_sub)
	tp_sub = _prof_begin()
	if supply != null and supply.points != null:
		for piece in supply.points.blast(at, radius, power, ramming):
			loose_changed += 1
			if int(piece.box) >= 0:
				dirty.append(int(piece.box))
			var cut: Rect2 = piece.rect
			if cut.size.x > 0.0:
				opened.append(cut)



	if not HescoFob.live.is_empty():
		for piece in HescoFob.blast_all(self, at, radius, power, ramming):
			loose_changed += 1
			if int(piece.box) >= 0:
				dirty.append(int(piece.box))
			var hesco_cut: Rect2 = piece.rect
			if hesco_cut.size.x > 0.0:
				opened.append(hesco_cut)

	OutpostBlock.blast_all(self, at, radius, power, ramming)


	if not Outpost.live.is_empty():
		ROAD_PLANKS.blast_all(self, at, radius, power, ramming)
		for piece in Outpost.blast_all(self, at, radius, power, ramming):
			loose_changed += 1
			if int(piece.box) >= 0:
				dirty.append(int(piece.box))
			var op_cut: Rect2 = piece.rect
			if op_cut.size.x > 0.0:
				opened.append(op_cut)
	_prof_end(&"tp_posts", tp_sub)



	if arena.terraces != null and is_instance_valid(arena.terraces) and arena.terraces.ruins != null:
		for piece in arena.terraces.ruins.blast(at, radius, power, ramming):
			loose_changed += 1
			if int(piece.box) >= 0:
				dirty.append(int(piece.box))
			var fell_r: Rect2 = piece.rect
			if fell_r.size.x > 0.0:
				opened.append(fell_r)
	_prof_end(&"terrain_props", terrain_part_t)









	terrain_part_t = _prof_begin()








	if not ramming and not Net.puppet():
		var tbs: = _prof_begin()
		_damage_structures(at, radius, power)
		_prof_end(&"tb_structures", tbs)








	var wall_hit: = Rect2()



	var own_walls: = not Net.puppet()
	if walls != null and own_walls:
		var tbw: = _prof_begin()
		wall_hit = walls.take_blast(at, radius, power)
		_prof_end(&"tb_walls", tbw)



	for tw: Tower in towers:
		if not is_instance_valid(tw) or not own_walls:
			continue
		var th: = tw.take_blast(at, radius, power)
		if th.size.x > 0.0:
			wall_hit = th if wall_hit.size.x <= 0.0 else wall_hit.merge(th)




	if own_walls and not ramming and not bunkers.is_empty():
		for bk in bunkers:
			if is_instance_valid(bk) and bk.built and not bk.fallen:
				bk.take_blast(at, radius, power)




















	if own_walls and not ramming and not Parliament.all.is_empty():
		Parliament.blast(arena, at, radius, power, dirty, opened)
	if own_walls and not ramming and not (arena.halls.is_empty() and arena.ind_yards.is_empty()):
		IndustrialDress.blast(arena, at, radius, power, dirty, opened)



	if own_walls and not ramming:
		const VILLAGE_GLASS: = preload("res://scripts/world/village_glass.gd")
		var tbg: = _prof_begin()
		VILLAGE_GLASS.blast(arena, at, radius)
		_prof_end(&"tb_glass", tbg)

		const VILLAGE_DOORS: = preload("res://scripts/world/village_doors.gd")
		var tbd: = _prof_begin()
		VILLAGE_DOORS.blast_at(arena, at, radius)
		_prof_end(&"tb_doors", tbd)
	if own_walls and not ramming and arena.get("blocks") != null:
		for blk in arena.blocks:
			if not is_instance_valid(blk):
				continue
			var tbb: = _prof_begin()
			blk.take_blast(at, radius, power)
			_prof_end(&"tb_blocks", tbb)


			dirty.append_array(blk.damage.last_dirty)
			opened.append_array(blk.damage.last_opened)
	for br in arena.bridges:



		if not is_instance_valid(br) or not own_walls or ramming:
			continue
		var bh: = br.take_blast(at, radius, power)
		if bh.size.x > 0.0:
			wall_hit = bh if wall_hit.size.x <= 0.0 else wall_hit.merge(bh)
	_prof_end(&"terrain_bases", terrain_part_t)

	terrain_part_t = _prof_begin()
	var field: DestructionField = arena.skin.destruction if arena.skin != null else null


	if field != null and stamp:
		field.damage(at, radius, power, hit.breach_r, 0.0, throw)


		for r: Rect2 in hit.get("carve", []):
			field.breach_rect(r, at, throw)
		_field_dirty = true
	_prof_end(&"terrain_field", terrain_part_t)



	if not ramming and float(hit.breach_r) > 0.0 and _collapse_dust_fx != null and not _room_blast_now:
		_breach_dust(at, carved, float(hit.breach_r))





	terrain_part_t = _prof_begin()


	var frame_changed: = _poll_frames(at, radius, hit.get("splits", []), 
		CRUSH_HOUSE_WARNING if ramming else -1.0) if stamp else false
	_prof_end(&"terrain_frames", terrain_part_t)

	if not dirty.is_empty():






		if ramming:
			crush_kills += dirty.size()
		else:
			blast_kills += dirty.size()






	if wall_hit.size.x > 0.0:
		rebuild_terrain_near(wall_hit, false)

	var changed: = not dirty.is_empty() or loose_changed > 0\
	or wall_hit.size.x > 0.0 or frame_changed
	if dirty.is_empty():
		return changed


















	if _nuke_spread:
		_queue_geometry_spread(dirty, opened)
	elif large_battle_ai() or heavy_roster():
		_queue_geometry_update(dirty, opened)
	else:
		terrain_part_t = _prof_begin()
		_after_geometry_change(dirty, opened)
		_prof_end(&"terrain_rebuild", terrain_part_t)
	return changed



var _room_blast_now: = false

var _hand_blast_now: = false



var _house_wall_now: = false
var _house_plays: = 0











func _breach_dust(at: Vector3, opened: Array, breach_r: float) -> void :
	if not _collapse_dust_fx.ready_for(&"breach") and not (_house_wall_now and _collapse_dust_fx.ready_for(&"hit_in")):
		return
	var best: = Rect2()
	var bd: = INF
	for r: Rect2 in opened:
		var d: = r.get_center().distance_to(Vector2(at.x, at.z))
		if d < bd:
			bd = d
			best = r
	if not best.has_area() or bd > breach_r + 3.0:
		return
	var c: = best.get_center()
	var off: = Vector2(at.x - c.x, at.z - c.y)
	var along_x: = best.size.x > best.size.y * 1.3
	var along_z: = best.size.y > best.size.x * 1.3
	var face: = Vector3.ZERO
	if along_x or ( not along_z and absf(off.y) >= absf(off.x)):
		face = Vector3(0.0, 0.0, 1.0 if off.y >= 0.0 else -1.0)
	else:
		face = Vector3(1.0 if off.x >= 0.0 else -1.0, 0.0, 0.0)




	if _house_wall_now and HouseHitDust.play(self, Vector3(c.x, at.y, c.y), face, at.y):
		return
	if not _collapse_dust_fx.ready_for(&"breach"):
		return
	var ground: = _deck_under(Vector3(c.x, at.y, c.y) + face * 0.8)

	var lift: = at.y - ground - 1.3 if at.y - ground > 2.6 else 0.0
	var s: = clampf(breach_r / 1.1, 0.45, 1.5)


	if _hand_blast_now:
		s *= SmokeCloud.ROOM_SMOKE.BREACH_K
	_collapse_dust_fx.play(&"breach", Vector3(c.x, ground + lift, c.y), s, face)














const NUKE_RECTS: = 6


const NUKE_FALLS_A_FRAME: = 1
var _nuke_fall_frame: = -1
var _nuke_falls: = 0
var _nuke_spread: = false




static var ring_band: = not UserArgs.args.has("--oldnukering")
static var ring_inner: = 0.0
static var in_nuke_ring: = false
var _ring_last: = {}


func _queue_geometry_spread(dirty: PackedInt32Array, opened: Array) -> void :
	var f: = Engine.get_process_frames() + 1
	if not _geometry_updates.is_empty():
		f = maxi(f, int(_geometry_updates[_geometry_updates.size() - 1].after_frame) + 1)
	var n: = maxi(1, ceili(float(opened.size()) / float(NUKE_RECTS)))
	var per_box: = ceili(float(dirty.size()) / float(n))
	for k in n:
		var d: = dirty.slice(k * per_box, mini((k + 1) * per_box, dirty.size()))
		var o: = opened.slice(k * NUKE_RECTS, mini((k + 1) * NUKE_RECTS, opened.size()))
		if d.is_empty() and o.is_empty():
			continue
		_geometry_updates.append({"dirty": d, "opened": o, "after_frame": f})
		f += 1


func _queue_geometry_update(dirty: PackedInt32Array, opened: Array) -> void :
	var after_frame: = Engine.get_process_frames() + 1
	if not _geometry_updates.is_empty():
		var tail: Dictionary = _geometry_updates[_geometry_updates.size() - 1]
		if int(tail.after_frame) == after_frame:
			var merged_dirty: PackedInt32Array = tail.dirty
			merged_dirty.append_array(dirty)
			tail.dirty = merged_dirty
			var merged_opened: Array = tail.opened
			merged_opened.append_array(opened)
			tail.opened = merged_opened
			return
	_geometry_updates.append({
		"dirty": dirty.duplicate(), 
		"opened": opened.duplicate(), 
		"after_frame": after_frame})









const COLLAPSE_SPLASH: = 3.4




const COLLAPSE_LETHAL: = 900.0



const COLLAPSE_SPLASH_DAMAGE: = 34.0



const DISTRESS_PUFF_SLOW: = 0.55
const DISTRESS_PUFF_FAST: = 0.13




















const COLLAPSE_SPAN: = 0.9










const FALL_THROW: = 0.3







const COLLAPSE_BAY: = BuildingFrame.ROOF_BAY

static var old_half_house: = UserArgs.args.has("--oldhalfhouse")


const SHED_THROW: = 0.22














const ROOF_SECTION_FAIL: = 0.42










func _poll_frames(at: Vector3, radius: float, splits: Array, 
		crush_warning: = -1.0) -> bool:
	if arena == null or arena.frames.is_empty():
		return false
	var changed: = false





	for sp: Vector2i in splits:
		for fr in arena.frames:
			if fr != null:
				fr.adopt(sp.x, sp.y)

	var here: = Vector2(at.x, at.z)
	for i in arena.frames.size():
		var fr: BuildingFrame = arena.frames[i]
		var b = arena.buildings[i]
		if b == null or not b.rect.grow(radius + 1.0).has_point(here):
			continue












		if (b.frame_node != null or not b.frame_mats.is_empty()) and not FRAME_KEEP.same(arena, b):
			var tfj: = _prof_begin()
			BuildingGen.rebuild_frames(arena, b, arena.style)
			FRAME_KEEP.rebuilt += 1
			_prof_end(&"tf_joinery", tfj)





		if fr != null and fr.state != BuildingFrame.State.FALLEN:
			var tfr: = _prof_begin()


			if ROOF_ASK.on:
				var sv: PackedFloat64Array = fr.survivals(arena.boxes)
				if fr.roof_seen == sv and fr.roof_seen_n == ROOF_ASK.live_count(b):
					ROOF_ASK.kept += 1
				else:
					_roof_sv = sv
					_roof_sv_for = fr
					_poll_roof_sections(b, fr)
					_roof_sv_for = null
					fr.roof_seen = sv
					fr.roof_seen_n = ROOF_ASK.live_count(b)
					ROOF_ASK.asked += 1
			else:
				_poll_roof_sections(b, fr)
			_prof_end(&"tf_roof", tfr)
		if fr == null:
			continue




		if crush_warning >= 0.0 and b.contains(at, - CRUSH_HOUSE_INSET):
			if fr.fail_from_ram(arena.boxes, crush_warning):
				_condemn_building(i)
				changed = true
			continue



		if fr.state == BuildingFrame.State.FAILING:
			if crush_warning >= 0.0:
				fr.hasten(crush_warning)
			continue
		if fr.state != BuildingFrame.State.SOUND:
			continue
		var before: float = fr.last
		var tfp: = _prof_begin()
		var failed: = fr.poll(arena.boxes)
		_prof_end(&"tf_poll", tfp)


		if fr.last < before - 0.0001:
			HouseInside.opened(b)



		if _log and before - fr.last > 0.15:
			print("[collapse] building %d: one blast, r %.1f at (%.0f, %.1f, %.0f), %.1f m from its middle: integrity %.2f -> %.2f"
				%[i, radius, at.x, at.y, at.z, here.distance_to(b.rect.get_center()), 
					before, fr.last])
		if failed:
			if crush_warning >= 0.0:
				fr.hasten(crush_warning)
			_condemn_building(i)
			changed = true
	return changed














func _poll_roof_sections(b, fr: BuildingFrame) -> void :
	if fr == null:
		return
	if b.roof_sections.is_empty():
		_poll_roof_gables(b, fr)
		return
	var live: Array = []
	var gone: Array = []
	for n in b.roof_sections:
		if n == null or not is_instance_valid(n):
			continue
		var foot: Rect2 = n.get_meta("roof_foot", Rect2())
		if foot.size.x <= 0.01 or foot.size.y <= 0.01:
			live.append(n)
			continue
		if _roof_still_carried(fr, foot):
			live.append(n)
			continue
		gone.append(n)
	if gone.is_empty():
		b.roof_sections = live
		_poll_roof_gables(b, fr)
		return
	for n in gone:
		_roof_drop(b, n)
	b.roof_sections = live



	_poll_roof_gables(b, fr)




	if _log:
		print("[roof] %d sections in, %d left on the building at %.0f,%.0f"
			%[gone.size(), live.size(), b.centre.x, b.centre.z])




	if b.roof == null or not is_instance_valid(b.roof):
		b.roof = null
		for n2 in live:
			if n2 != null and is_instance_valid(n2):
				b.roof = n2
				b.roof_parts.erase(n2)
				break













var _roof_sv: = PackedFloat64Array()
var _roof_sv_for: BuildingFrame = null


func _roof_still_carried(fr: BuildingFrame, foot: Rect2) -> bool:
	var on_building: = false
	for w: Rect2 in fr.wings:
		if w.intersection(foot).get_area() > foot.get_area() * 0.25:
			on_building = true
			break
	if not on_building:
		return false

	if _roof_sv_for == fr:
		return fr.support_under_read(_roof_sv, foot) >= ROOF_SECTION_FAIL
	return fr.support_under(arena.boxes, foot) >= ROOF_SECTION_FAIL







func _poll_roof_gables(b, fr: BuildingFrame) -> void :
	if b.roof_gables.is_empty():
		return
	var live: Array = []
	for n in b.roof_gables:
		if n == null or not is_instance_valid(n):
			continue
		var foot: Rect2 = n.get_meta("roof_foot", Rect2())
		if not foot.has_area() or (_roof_still_carried(fr, foot)
				and (BuildingGen.old_house or _gable_has_roof(b, foot))):
			live.append(n)
			continue
		_roof_drop(b, n)
	b.roof_gables = live







func _gable_has_roof(b, strip: Rect2) -> bool:
	for n in b.roof_sections:
		if is_instance_valid(n)\
		and (n.get_meta("roof_foot", Rect2()) as Rect2).intersects(strip):
			return true
	return false




















static var roof_spread: bool = not SpeedSwitch.old("roofspread")
const ROOF_DROP_US: = 2000
var _roof_drops: Array = []


func _roof_drop(b, n) -> void :
	if roof_spread and not in_nuke_ring and n is MeshInstance3D:
		_roof_drops.append([b, n])
	else:
		_drop_roof_section(b, n)



func _pump_roof_drops(budget_us: int) -> bool:
	if _roof_drops.is_empty():
		return false
	var t0: = Time.get_ticks_usec()
	while not _roof_drops.is_empty():
		var e: Array = _roof_drops.pop_front()
		var n = e[1]
		if n != null and is_instance_valid(n) and not (n as Node).is_queued_for_deletion():
			_drop_roof_section(e[0], n)
		if Time.get_ticks_usec() - t0 >= budget_us:
			break
	return true


func _drop_roof_section(b, n: MeshInstance3D) -> void :
	var foot: Rect2 = n.get_meta("roof_foot", Rect2())


	var ab: AABB = Transform3D(n.transform.basis, Vector3.ZERO) * n.get_aabb()


	var top: float = n.global_position.y + ab.position.y + ab.size.y * 0.55



	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2(foot.position.x, foot.position.y))
	if collapse_fx != null and not foot.has_area():
		foot = Rect2(b.centre.x - 1.0, b.centre.z - 1.0, 2.0, 2.0)
	if collapse_fx != null:
		var mat: StandardMaterial3D = BuildingGen.roof_mat_for(cfg.style, b)
		var count: = clampi(int(foot.get_area() / 0.5), 16, 90)



		collapse_fx.burst(foot, top, count, 0.34, mat, rng, 1.9, 1.7, 
			_deck_under(b.centre), Vector3(foot.get_center().x, top, 
			foot.get_center().y), maxf(foot.size.length() * 0.5, 1.0), 0.35, 
			true)
		if cfg.style == MatchConfig.Style.SNOW:



			var snow_mat: = StandardMaterial3D.new()
			snow_mat.albedo_color = BuildingGen.SNOW_ROOF
			snow_mat.roughness = BuildingGen.SNOW_ROOF_ROUGH
			collapse_fx.burst(foot.grow(-0.15), top + 0.12, int(count * 0.55), 
				0.24, snow_mat, rng, 2.2, 1.9, _deck_under(b.centre))





	var plated: = false
	if _collapse_dust_fx != null and not b.roof_gables.has(n):
		var fc: = foot.get_center()
		var deck: = _deck_under(Vector3(fc.x, b.centre.y + 0.3, fc.y))
		var eave: = maxf(n.global_position.y + ab.position.y - deck, 2.0)



		var rs: = clampf(pow(maxf(foot.get_area(), 4.0) / 35.0, 0.12)
			* (eave / 3.3), 0.8, 1.7)


		if _hand_blast_now:
			rs *= SmokeCloud.ROOM_SMOKE.ROOF_K
		plated = _collapse_dust_fx.play(&"roof", Vector3(fc.x, deck, fc.y), rs)
	if _explosions != null:
		_explosions.dust_cloud(Vector3(foot.get_center().x, top - 0.9, 
			foot.get_center().y), clampf(foot.size.length() * 0.34, 1.1, 3.2), not plated)
	on_sound(null, Vector3(foot.get_center().x, top, foot.get_center().y), 
		Sfx.IMPACT, true, 4.0)













	_hand_back_roof_things(b)
	HouseInside.opened(b)
	var riders: Array = _roof_dependents(b, [n])
	var shade = n.get_meta("roof_shade") if n.has_meta("roof_shade") else null
	if shade != null and is_instance_valid(shade):
		b.shadow_roofs.erase(shade)
		b.parts.erase(shade)
		(shade as Node).set_meta("rests_on", n)
		riders.append(shade)
	b.roof_parts.erase(n)
	b.parts.erase(n)
	if b.roof == n:
		b.roof = null



	BuildingGen.free_roof_body(n)


	_douse_chimney(n)
	var eave: float = n.global_position.y + ab.position.y - 0.6
	Soldier.support_lost_over(soldiers, foot.grow(0.8), eave)
	Soldier.support_lost_over(retired, foot.grow(0.8), eave)
	for r in riders:
		b.roof_parts.erase(r)
		b.parts.erase(r)
		b.roof_sections.erase(r)
		b.roof_gables.erase(r)
		if b.roof == r:
			b.roof = null
		BuildingGen.free_roof_body(r)
		_douse_chimney(r)
	var fall: Array = [n]
	fall.append_array(riders)
	if collapse_fx != null:
		var fc2: = foot.get_center()
		var floor_y: = _deck_under(Vector3(fc2.x, b.centre.y + 0.3, fc2.y))
		var at_once: = PackedFloat32Array()
		at_once.resize(fall.size())
		collapse_fx.drop(fall, at_once, floor_y, Vector3(fc2.x, floor_y, fc2.y))
	else:
		for r in fall:
			if is_instance_valid(r):
				(r as Node).queue_free()








func _hand_back_roof_things(b) -> void :
	if PanelFall.old_fall or b == null or not (b as Object).has_meta("roof_things"):
		return
	for n in RoofTerrace.hand_back(b, arena):
		b.parts.append(n)
		b.roof_parts.append(n)














func _roof_dependents(b, carriers: Array) -> Array:
	var out: Array = []
	var gone: = {}
	for c in carriers:
		if c != null and is_instance_valid(c):
			gone[c] = true
	var feet: Array[Rect2] = []
	for c in gone.keys():
		if (c as Object).has_meta("roof_foot"):
			feet.append((c as Object).get_meta("roof_foot"))
	var held: Array[Rect2] = []
	for sec in b.roof_sections:
		if sec != null and is_instance_valid(sec) and not gone.has(sec) and sec.has_meta("roof_foot"):
			held.append(sec.get_meta("roof_foot"))
	for n in b.roof_parts:
		if n == null or not is_instance_valid(n) or gone.has(n) or not (n is Node3D):
			continue
		if n.has_meta("rests_on"):
			var c: Variant = n.get_meta("rests_on")
			if c == null or not is_instance_valid(c) or gone.has(c):
				out.append(n)
			continue
		if n.has_meta("roof_section") or n.has_meta("roof_foot") or feet.is_empty():
			continue
		var f: = _foot(n as Node3D)
		var area: = f.get_area()
		if area <= 0.0:
			continue
		var over: = 0.0
		for g in feet:
			over += f.intersection(g).get_area()
		if over < area * 0.4:
			continue
		var still: = 0.0
		for h in held:
			still += f.intersection(h).get_area()
		if still < area * 0.4:
			out.append(n)
	return out



static func _foot(n: Node3D) -> Rect2:
	var box: = AABB(n.global_position, Vector3.ZERO)
	if n is VisualInstance3D:
		box = n.global_transform * (n as VisualInstance3D).get_aabb()
	return Rect2(box.position.x, box.position.z, maxf(box.size.x, 0.05), maxf(box.size.z, 0.05))













func _bring_down_rest(b, gone: Dictionary, origin: Vector3, reach: float, deck: float, 
		held: Array = []) -> void :
	var rest: Array = []
	var when : = PackedFloat32Array()
	var lists: Array = [b.roof_parts, b.roof_sections, b.roof_gables, b.shadow_roofs, 
		b.floor_parts, b.shadow_floors, b.parts]
	var seen: = {}
	if b.roof != null and is_instance_valid(b.roof):
		lists.push_front([b.roof])
	for list: Array in lists:
		for n in list:
			if n == null or not is_instance_valid(n) or not (n is Node3D) or seen.has(n) or gone.has(n):
				continue
			seen[n] = true
			if n.has_meta("skin_of"):
				continue
			var box: = AABB((n as Node3D).global_position, Vector3.ZERO)
			if n is VisualInstance3D:
				box = (n as Node3D).global_transform * (n as VisualInstance3D).get_aabb()
			if box.position.y < deck + 0.8:
				continue
			if not held.is_empty():
				var f: = Rect2(box.position.x, box.position.z, maxf(box.size.x, 0.05), 
					maxf(box.size.z, 0.05))
				var over: = 0.0
				for w: Rect2 in held:
					over += f.intersection(w.grow(0.6)).get_area()
				if over >= f.get_area() * 0.3:
					continue
			rest.append(n)
			when .append(COLLAPSE_SPAN * 0.6 + _wave_at(n, origin, reach) * 0.5)
			BuildingGen.free_roof_body(n)
			_douse_chimney(n)
	for n in rest:
		b.parts.erase(n)
		if not held.is_empty():

			b.roof_parts.erase(n)
			b.roof_sections.erase(n)
			b.roof_gables.erase(n)
			b.floor_parts.erase(n)


			if n is MeshInstance3D:
				b.shadow_roofs.erase(n)
				b.shadow_floors.erase(n)
			if b.roof == n:
				b.roof = null
	if rest.is_empty():
		return
	if collapse_fx != null:
		collapse_fx.drop(rest, when , deck, origin)
	else:
		for n in rest:
			(n as Node).queue_free()
	if _log:
		print("[collapse] %s: %d more pieces brought down"
			%["written off" if held.is_empty() else "left unheld", rest.size()])




func _douse_chimney(n) -> void :
	if n == null or not is_instance_valid(n) or not (n as Object).has_meta("chimney_top"):
		return
	if arena != null and arena.village != null and arena.village.get("smoke") != null:
		var smoke: ChimneySmoke = arena.village.smoke
		if smoke != null and is_instance_valid(smoke):
			smoke.douse((n as Object).get_meta("chimney_top"))



func _condemn_building(i: int) -> void :
	var b = arena.buildings[i]
	var fr: BuildingFrame = arena.frames[i]















	BuildingGen.release_roof_merges(b)
	_hand_back_roof_things(b)
	RoofTerrace.fallen(b)
	var shaking: Array = []
	if b.roof != null and is_instance_valid(b.roof):
		shaking.append(b.roof)
	shaking.append_array(b.roof_parts)
	shaking.append_array(b.floor_parts)
	shaking.append_array(b.shadow_roofs)
	shaking.append_array(b.shadow_floors)

	_failing.append({
		"i": i, 

		"sh": collapse_fx.shake(shaking, fr.failure_point(arena.boxes), 
			b.rect.size.length() * 0.5) if collapse_fx != null else null, 
		"puff": 0.0, 
		"shed": false, 
	})
	on_sound(null, b.centre + Vector3(0, 2.0, 0), Sfx.IMPACT, true, 8.0)
	var out: = _evacuate(b)
	if _log:
		print("[collapse] building %d condemned: integrity %.2f, %.1fs, %d men out"
			%[i, fr.last, fr.warn_t, out])



















func _evacuate(b) -> int:
	var clear_r: float = b.rect.size.length() * 0.5 + COLLAPSE_SPLASH + 2.0
	var n: = 0
	for s in soldiers:
		if s.dead or s.downed or s.stowed() or s.brain == null:
			continue
		if not is_instance_valid(s.brain):
			continue
		if not b.contains(s.global_position, COLLAPSE_SPLASH * 0.5):
			continue
		if s.brain.has_order():
			continue
		s.brain.evacuate(b.centre, clear_r)
		n += 1
	return n




func _tick_failing(delta: float) -> void :





	var cap: = 1 << 30
	if NukeStrike.any_live():
		var pf: = Engine.get_process_frames()
		if pf != _nuke_fall_frame:
			_nuke_fall_frame = pf
			_nuke_falls = 0
		cap = NUKE_FALLS_A_FRAME - _nuke_falls
	var falls: = 0
	for k in range(_failing.size() - 1, -1, -1):
		var e: Dictionary = _failing[k]
		var fr: BuildingFrame = arena.frames[e.i]


		if Net.puppet():
			fr.warn_t = maxf(fr.warn_t - delta, 0.001)
		elif falls >= cap and fr.warn_t <= delta:
			fr.warn_t = 0.001
		elif fr.tick(delta):
			_failing.remove_at(k)
			_collapse_building(e.i, e.sh)
			falls += 1
			_nuke_falls += 1
			continue
		var d: float = fr.distress()
		if e.sh != null:
			e.sh.amount = d
		e.puff -= delta
		if e.puff > 0.0:
			continue
		e.puff = lerpf(DISTRESS_PUFF_SLOW, DISTRESS_PUFF_FAST, d)



		e.shed = true
		_distress(arena.buildings[e.i], d, e.shed)


























func _distress(b, amount: float, shed: bool) -> void :
	if b.wings.is_empty():
		return
	var w: Rect2 = b.wings[randi() % b.wings.size()]

	var t: = randf()
	var p: = Vector2.ZERO
	var out: = Vector2.ZERO
	match randi() % 4:
		0:
			p = Vector2(w.position.x + w.size.x * t, w.position.y)
			out = Vector2(0, -1)
		1:
			p = Vector2(w.position.x + w.size.x * t, w.position.y + w.size.y)
			out = Vector2(0, 1)
		2:
			p = Vector2(w.position.x, w.position.y + w.size.y * t)
			out = Vector2(-1, 0)
		_:
			p = Vector2(w.position.x + w.size.x, w.position.y + w.size.y * t)
			out = Vector2(1, 0)




	var at: = Vector3(p.x + out.x * 0.7, randf_range(0.3, BuildingGen.WALL_H), 
		p.y + out.y * 0.7)










	spawn_dust(at, Vector3(out.x, 0.55, out.y), 
		4 + int(amount * 4.0), 1.9 + amount * 1.4, 3.2)

	if not shed:
		return
	var field: DestructionField = arena.skin.destruction if arena.skin != null else null
	if field == null:
		return





	field.damage(Vector3(p.x, randf_range(1.0, 2.6), p.y), 
		1.1 + amount * 0.8, 0.3 + amount * 0.55, 0.0, 0.0, SHED_THROW)
	_field_dirty = true








func _collapse_building(i: int, sh) -> void :


	if NetWorks.outer(self):
		NetWorks.root(self, _collapse_building.bind(i, sh), [NetWorks.Ev.COLLAPSE, i])
		return
	var b = arena.buildings[i]
	var fr: BuildingFrame = arena.frames[i]
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2(b.centre.x, b.centre.z))

	_hand_back_roof_things(b)


	var origin: = fr.failure_point(arena.boxes)
	var region: = _collapse_region(fr, origin, not b.is_church and not old_half_house)
	var reach: = 1.0
	for w: Rect2 in fr.wings:
		var part: = (w as Rect2).intersection(region)
		if part.size.x <= 0.0:
			continue
		for corner in [part.position, part.position + Vector2(part.size.x, 0.0), 
				part.position + Vector2(0.0, part.size.y), 
				part.position + part.size]:
			reach = maxf(reach, Vector2(corner.x - origin.x, 
				corner.y - origin.z).length())

	if not Net.puppet():
		_crush_occupants(b, region)



	if collapse_fx != null:




		collapse_fx.unshake(sh, true)

	var roof_y: float = (b.upper_y + BuildingGen.UPPER_H) if b.has_upper\
	else (BuildingGen.WALL_H + 0.2)
	var rubble: = BuildingGen.rubble_material(cfg.style)






	var hit: = arena.collapse_building(b, fr, rng, rubble, region)








	var roof_mat: StandardMaterial3D = BuildingGen.roof_mat_for(cfg.style, b)
	var snow_chunk_mat: StandardMaterial3D = null
	if cfg.style == MatchConfig.Style.SNOW:
		snow_chunk_mat = StandardMaterial3D.new()
		snow_chunk_mat.albedo_color = BuildingGen.SNOW_ROOF
		snow_chunk_mat.roughness = BuildingGen.SNOW_ROOF_ROUGH
	for w0: Rect2 in fr.wings:
		var w: = w0.intersection(region)
		if w.size.x <= 0.2 or w.size.y <= 0.2:
			continue
		var burst_y: = roof_y
		if b.roof_finish >= 0:
			var pitch_rise: = clampf(minf(w0.size.x, w0.size.y) * 0.54, 2.8, 6.4)
			burst_y = BuildingGen.WALL_H + 0.1 + pitch_rise * 0.55






		var n: = clampi(int(w.get_area() / 0.85), 45, 280)
		if collapse_fx != null:



			collapse_fx.burst(w, burst_y, n, 0.3, roof_mat, rng, 2.1, 2.2, 
				_deck_under(b.centre), origin, reach, COLLAPSE_SPAN, true)
			if snow_chunk_mat != null:
				collapse_fx.burst(w.grow(-0.25), burst_y + 0.1, 
					int(n * 0.34), 0.2, snow_chunk_mat, rng, 2.5, 2.5, 
					_deck_under(b.centre), origin, reach, COLLAPSE_SPAN)
			collapse_fx.burst(w.grow(-0.4), BuildingGen.WALL_H * 0.55, 
				int(n * 0.45), 0.38, rubble, rng, 2.2, 1.9, 
				_deck_under(b.centre), origin, reach, COLLAPSE_SPAN)
		_collapse_dust(w, origin, reach, roof_y, _deck_under(b.centre))





	var field: DestructionField = arena.skin.destruction if arena.skin != null else null
	if field != null:





		for r: Rect2 in hit.get("opened", []):
			field.breach_rect(r, origin, FALL_THROW, reach, COLLAPSE_SPAN)

		var builders: Array = arena.desert_tops.duplicate()
		builders.append(arena.desert)
		for dv in builders:
			if dv == null or not is_instance_valid(dv):
				continue
			for a: Vector2 in (dv as DesertVillages).awnings_against(region.grow(0.3)):
				field.breach_rect(Rect2(a - Vector2(0.05, 0.05), Vector2(0.1, 0.1)), origin, FALL_THROW, reach, 
					COLLAPSE_SPAN)
		if not field.paged:
			for w0: Rect2 in fr.wings:
				var w: = w0.intersection(region)
				if w.size.x > 0.2 and w.size.y > 0.2:
					_stamp_collapse(field, w, origin, reach)
		_field_dirty = true

	on_sound(null, b.centre + Vector3(0, 1.0, 0), Sfx.BLAST, true, 6.0)


	var deck_y: = _deck_under(b.centre)
	var gone_set: = {}





	if collapse_fx != null and not fr.props.is_empty():
		var doomed: Array[Node] = []
		var when : = PackedFloat32Array()
		var kept: Array[Node] = []



		var slabs: = {}
		if b.roof != null and is_instance_valid(b.roof)\
		and (b.roof as MeshInstance3D).mesh is BoxMesh:
			slabs[b.roof] = true
		for n2 in b.shadow_roofs:
			if n2 != null and is_instance_valid(n2)\
			and (n2 as MeshInstance3D).mesh is BoxMesh:
				slabs[n2] = true
		for n2 in b.floor_parts:
			slabs[n2] = true
		for n2 in b.shadow_floors:
			slabs[n2] = true
		for n in fr.props:



			if n == null or not is_instance_valid(n):
				continue
			if slabs.has(n) or not _prop_in(n, region):
				kept.append(n)
				continue
			doomed.append(n)
			when .append(_wave_at(n, origin, reach))






		if b.roof != null and b.roof in doomed\
		and not b.roof.has_meta("roof_section"):
			var roof_owned: Array = b.roof_parts.duplicate()
			roof_owned.append_array(b.shadow_roofs)
			for n2 in roof_owned:
				if n2 == null or not is_instance_valid(n2) or n2 in doomed:
					continue
				kept.erase(n2)
				doomed.append(n2)
				when .append(_wave_at(n2, origin, reach))





		for n in doomed:
			gone_set[n] = true
		for n2 in _roof_dependents(b, doomed):
			if gone_set.has(n2):
				continue
			gone_set[n2] = true
			kept.erase(n2)
			doomed.append(n2)
			when .append(_wave_at(n2, origin, reach))
		for n in doomed:
			BuildingGen.free_roof_body(n)
			_douse_chimney(n)
		collapse_fx.drop(doomed, when , deck_y, origin)
		fr.props = kept



		if b.roof in doomed:
			b.roof = null
			for n2 in kept:
				if n2 != null and is_instance_valid(n2)\
				and n2.has_meta("roof_section")\
				and n2.has_meta("roof_visible"):
					b.roof = n2
					b.roof_parts.erase(n2)
					break
		for n in doomed:
			b.roof_parts.erase(n)



			b.roof_sections.erase(n)
			b.roof_gables.erase(n)
			if n is MeshInstance3D:
				b.shadow_roofs.erase(n as MeshInstance3D)




	_cut_roof(b, region)

	Soldier.support_lost_over(soldiers, region.grow(0.8), 2.0)
	Soldier.support_lost_over(retired, region.grow(0.8), 2.0)

	_poll_roof_gables(b, fr)



	_forget_in(b.doors, region)
	_forget_in(b.windows, region)
	_forget_in(b.openings, region)


	var rooms_left: = []
	for r in b.rooms:
		if not region.encloses(r.rect):
			rooms_left.append(r)
	b.rooms.assign(rooms_left)
	if b.has_upper and region.has_point(Vector2(b.stair_foot.x, b.stair_foot.z)):
		b.has_upper = false










	var left: Array[Rect2] = []
	for w: Rect2 in fr.wings:
		var rest: = _outside(w, region)
		if rest.size.x > 1.0 and rest.size.y > 1.0:
			left.append(rest)
	fr.wings = left
	b.wings.assign(left)

	var standing: = fr.rebase(arena.boxes) and not left.is_empty()

	if not standing:




		_bring_down_rest(b, gone_set, origin, reach, deck_y)
	else:


		_poll_roof_sections(b, fr)



		_bring_down_rest(b, gone_set, origin, reach, deck_y, fr.wings)
	if not standing:




		fr.state = BuildingFrame.State.FALLEN
		b.fallen = true

		if b.get("fob_owner") != null and is_instance_valid(b.fob_owner) and b.fob_owner.get("house") != null:
			FobHouse.house_fell(b.fob_owner)
		release_fallen(b)
		b.has_upper = false


		BuildingGen.free_roof_bodies(b)
		Soldier.support_lost_over(soldiers, b.rect.grow(1.0), 2.0)
		Soldier.support_lost_over(retired, b.rect.grow(1.0), 2.0)
		b.roof = null
		b.roof_parts.clear()
		b.roof_sections.clear()
		b.roof_gables.clear()
		b.floor_parts.clear()
		b.upper_parts.clear()
		b.shadow_roofs.clear()
		b.shadow_floors.clear()
		b.upper_slots.clear()
		b.doors.clear()
		b.windows.clear()
		b.openings.clear()
		b.rooms.clear()







	if not b.frame_mats.is_empty():
		BuildingGen.rebuild_frames(arena, b, arena.style)

	_after_geometry_change(hit.dirty, hit.opened)


	_announce_rubble(hit.get("rubble", PackedInt32Array()))
	if _log:
		print("[collapse] building %d: %d boxes over %.0f x %.0f m, %s"
			%[i, hit.dirty.size(), region.size.x, region.size.y, 
				"gone" if not standing else "part standing"])








static var fall_lets_go: bool = not UserArgs.args.has("--oldfallorders")


func release_fallen(b) -> void :
	if not fall_lets_go or b == null or Net.puppet():
		return
	var r: Rect2 = (b.rect as Rect2).grow(1.0)
	for s in soldiers:
		if not is_instance_valid(s) or s.dead or s.brain == null or not is_instance_valid(s.brain):
			continue
		var br = s.brain
		var inside: bool = br.order_at != Vector3.INF and r.has_point(Vector2(br.order_at.x, br.order_at.z))
		if br.order_house == b or (inside and (br.order_garrison or br.order_house != null)):
			br.clear_order()




static var rubble_nav: = not UserArgs.args.has("--norubblenav")















func _announce_rubble(ids: PackedInt32Array) -> void :
	if not rubble_nav or ids.is_empty() or arena == null:
		return
	var rects: Array[Rect2] = []
	var patch: = Rect2()
	for id in ids:
		var b: Dictionary = arena.boxes[int(id)]
		if b.get("dead", false):
			continue
		var c: Vector3 = b.center
		var z: Vector3 = b.size
		var r: = Rect2(c.x - z.x * 0.5, c.z - z.z * 0.5, z.x, z.z)
		rects.append(r)
		patch = r if patch.size.x <= 0.0 else patch.merge(r)
	if rects.is_empty():
		return
	_evict_from(rects)
	if trench != null and map != null:
		rebuild_terrain_near(patch.grow(1.0), false)
	_heaps_later(rects)










static var heap_free_on: = not UserArgs.args.has("--oldheapstuck")

const HEAP_FREE_REACH: = 9.0
const HEAP_FREE_AT: = [0.5, 2.2]

var heap_freed: = 0




func heaps_came_down(ids: PackedInt32Array) -> void :



	if HEAP_WATCH.HEAP_GROUND.settle_on:
		return
	if arena == null or ids.is_empty():
		return
	var rects: Array[Rect2] = []
	for id in ids:
		if int(id) < 0 or int(id) >= arena.boxes.size():
			continue
		var b: Dictionary = arena.boxes[int(id)]
		if b.get("dead", false):
			continue
		var c: Vector3 = b.center
		var z: Vector3 = b.size
		rects.append(Rect2(c.x - z.x * 0.5, c.z - z.z * 0.5, z.x, z.z))
	if rects.is_empty():
		return
	_evict_from(rects)
	_heaps_later(rects)


func _heaps_later(rects: Array[Rect2]) -> void :
	if not heap_free_on or Net.puppet() or not is_inside_tree():
		return

	HEAP_WATCH.note(self, rects)
	for t: float in HEAP_FREE_AT:
		get_tree().create_timer(t, false).timeout.connect(_free_from_heaps.bind(rects))


func _free_from_heaps(rects: Array[Rect2]) -> void :
	if not heap_free_on or Net.puppet() or map == null or arena == null:
		return
	var patch: = Rect2()
	for q in rects:
		patch = q if patch.size.x <= 0.0 else patch.merge(q)
	var near: = patch.grow(1.2)
	for s in soldiers:
		if not is_instance_valid(s) or s.dead or s.stowed() or s.carrier != null:
			continue
		var p: Vector3 = s.global_position
		if p.y < -0.6 or p.y > 2.4 or not near.has_point(Vector2(p.x, p.z)):
			continue
		var here: = Vector2(p.x, p.z)
		var caught: = false
		for q in rects:
			if q.grow(Sandbags.BODY_R).has_point(here):
				caught = true
				break
		if not caught and not map.is_solid_world(Vector3(p.x, 0.0, p.z)):
			continue
		var cell: Vector2i = map.nearest_free(Vector3(p.x, 0.0, p.z))
		var w: Vector3 = map.fine_to_world(cell.x, cell.y)
		var to: = Vector2(w.x, w.z)
		var ok: = to.distance_to(here) <= HEAP_FREE_REACH
		for q in rects:
			if q.grow(Sandbags.BODY_R).has_point(to):
				ok = false
				break
		if not ok:

			var best_d: = INF
			var c: = patch.get_center()
			var out_r: = maxf(patch.size.x, patch.size.y) * 0.5 + 1.6
			for k in 8:
				var cand: = c + Vector2.from_angle(TAU * float(k) / 8.0) * out_r
				if map.is_solid_world(Vector3(cand.x, 0.0, cand.y)) or not map.covers(Vector3(cand.x, 0.0, cand.y)):
					continue
				var d: = cand.distance_to(here)
				if d < best_d and d <= HEAP_FREE_REACH + 4.0:
					best_d = d
					to = cand
			ok = best_d < INF
		if not ok:
			continue
		s.global_position = Vector3(to.x, maxf(p.y if p.y < 0.4 else 0.0, 0.0), to.y)
		s.velocity = Vector3.ZERO
		s.reset_physics_interpolation()
		heap_freed += 1
		if _log:
			print("[heap] %s set down out of the rubble at (%.1f, %.1f), %.1f m" % [s.name, to.x, to.y, to.distance_to(here)])





func _evict_from(rects: Array[Rect2]) -> void :
	for s in soldiers:
		if not is_instance_valid(s) or s.dead or s.stowed():
			continue
		var p: Vector3 = s.global_position
		if p.y < -0.6 or p.y > 1.6:
			continue
		var here: = Vector2(p.x, p.z)
		var best: = here
		var best_d: = INF
		for q in rects:
			if not q.grow(Sandbags.BODY_R).has_point(here):
				continue
			for cand: Vector2 in [
					Vector2(q.position.x - Sandbags.EVICT, p.z), 
					Vector2(q.end.x + Sandbags.EVICT, p.z), 
					Vector2(p.x, q.position.y - Sandbags.EVICT), 
					Vector2(p.x, q.end.y + Sandbags.EVICT)]:
				var clear: = true
				for o in rects:
					if o.grow(Sandbags.BODY_R).has_point(cand):
						clear = false
						break
				if clear and map != null\
				and map.is_solid_world(Vector3(cand.x, 0.0, cand.y)):
					clear = false
				if not clear:
					continue
				var d: = cand.distance_to(here)
				if d < best_d:
					best_d = d
					best = cand
		if best_d < INF:
			s.global_position = Vector3(best.x, p.y, best.y)
			s.halt()































func _collapse_region(fr: BuildingFrame, origin: Vector3, whole: = false) -> Rect2:






	if whole and not fr.wings.is_empty():
		var all: Rect2 = fr.wings[0]
		for k in fr.wings:
			all = all.merge(k as Rect2)
		return all.grow(0.6)
	var over: = clampf((BuildingFrame.FAIL_AT - fr.last)
		/ maxf(BuildingFrame.FAIL_AT, 0.01), 0.0, 1.0)


	var w: Rect2 = fr.wings[0] if not fr.wings.is_empty() else Rect2()
	var best: = 1000000000.0
	for k in fr.wings:
		var r: Rect2 = k
		var d: float = r.get_center().distance_to(Vector2(origin.x, origin.z))
		if d < best:
			best = d
			w = r
	var long_x: bool = w.size.x >= w.size.y
	var span: float = w.size.x if long_x else w.size.y



	var bays: = maxi(2, int(ceil(span / COLLAPSE_BAY)))
	var gone: = clampi(1 + int(floor(over * float(bays) * 1.35)), 1, bays)
	var take: float = span * float(gone) / float(bays)
	if gone >= bays:
		return w.grow(0.6)
	var lo: float = w.position.x if long_x else w.position.y
	var at: float = origin.x if long_x else origin.z



	var from: float = lo if (at - lo) < span * 0.5 else lo + span - take
	if long_x:
		return Rect2(from, w.position.y - 0.6, take, w.size.y + 1.2)
	return Rect2(w.position.x - 0.6, from, w.size.x + 1.2, take)













func _prop_in(n, region: Rect2) -> bool:
	if n == null or not is_instance_valid(n) or not (n is Node3D):
		return true
	var n3: = n as Node3D
	var p: Vector3 = n3.global_position
	if not (n is VisualInstance3D):
		return region.has_point(Vector2(p.x, p.z))



	var foot: = _foot(n3)
	var cut: = foot.intersection(region)
	if cut.size.x <= 0.0 or cut.size.y <= 0.0:
		return false
	return cut.get_area() > foot.get_area() * 0.25










func _cut_roof(b, region: Rect2) -> void :
	var slabs: Array[Node] = []
	if b.roof != null and is_instance_valid(b.roof):
		slabs.append(b.roof)
	slabs.append_array(b.shadow_roofs)
	slabs.append_array(b.floor_parts)
	slabs.append_array(b.shadow_floors)
	for n in slabs:
		if n == null or not is_instance_valid(n) or not (n is MeshInstance3D):
			continue
		var mi: = n as MeshInstance3D
		if not Arena.is_box_mesh(mi):
			continue
		var sz: = Arena.box_mesh_size(mi)
		var p: = mi.position
		var lo: = Vector2(p.x - sz.x * 0.5, p.z - sz.z * 0.5)
		var foot: = Rect2(lo, Vector2(sz.x, sz.z))
		var cut: = foot.intersection(region)
		if cut.size.x <= 0.01 or cut.size.y <= 0.01:
			continue
		var long_x: bool = cut.size.y >= cut.size.x\
		if absf(cut.size.x - sz.x) > absf(cut.size.y - sz.z) else false

		var eat_x: bool = cut.size.x < foot.size.x - 0.02
		var eat_z: bool = cut.size.y < foot.size.y - 0.02
		if not eat_x and not eat_z:
			mi.visible = false
			BuildingGen.free_roof_body(mi)
			continue
		if eat_x:
			var keep_lo: float = foot.position.x if cut.position.x > foot.position.x\
			else cut.position.x + cut.size.x
			var keep_hi: float = cut.position.x if cut.position.x > foot.position.x\
			else foot.position.x + foot.size.x
			Arena.set_box_mesh_size(mi, Vector3(maxf(keep_hi - keep_lo, 0.05), sz.y, sz.z))
			mi.position = Vector3((keep_lo + keep_hi) * 0.5, p.y, p.z)
		else:
			var klo: float = foot.position.y if cut.position.y > foot.position.y\
			else cut.position.y + cut.size.y
			var khi: float = cut.position.y if cut.position.y > foot.position.y\
			else foot.position.y + foot.size.y
			Arena.set_box_mesh_size(mi, Vector3(sz.x, sz.y, maxf(khi - klo, 0.05)))
			mi.position = Vector3(p.x, p.y, (klo + khi) * 0.5)


		BuildingGen.refit_roof_body(arena, mi)






func _outside(w: Rect2, region: Rect2) -> Rect2:
	var cut: = w.intersection(region)
	if cut.size.x <= 0.01 or cut.size.y <= 0.01:
		return w
	if cut.size.x >= w.size.x - 0.02 and cut.size.y >= w.size.y - 0.02:
		return Rect2()
	if cut.size.x < w.size.x - 0.02:
		if cut.position.x <= w.position.x + 0.01:
			return Rect2(cut.position.x + cut.size.x, w.position.y, 
				w.position.x + w.size.x - cut.position.x - cut.size.x, w.size.y)
		return Rect2(w.position.x, w.position.y, 
			cut.position.x - w.position.x, w.size.y)
	if cut.position.y <= w.position.y + 0.01:
		return Rect2(w.position.x, cut.position.y + cut.size.y, w.size.x, 
			w.position.y + w.size.y - cut.position.y - cut.size.y)
	return Rect2(w.position.x, w.position.y, w.size.x, 
		cut.position.y - w.position.y)



func _forget_in(list: Array, region: Rect2) -> void :
	var keep: = []
	for o in list:
		if not region.has_point(Vector2(o.pos.x, o.pos.z)):
			keep.append(o)
	list.assign(keep)



func _wave_to(at: Vector3, origin: Vector3, reach: float) -> float:
	return COLLAPSE_SPAN * clampf(
		Vector2(at.x - origin.x, at.z - origin.z).length() / reach, 0.0, 1.0)




func _wave_at(n, origin: Vector3, reach: float) -> float:
	if n == null or not is_instance_valid(n) or not (n is Node3D):
		return 0.0
	var n3: = n as Node3D
	var at: = n3.global_position
	if n is VisualInstance3D:



		at = n3.to_global((n as VisualInstance3D).get_aabb().get_center())
	return _wave_to(at, origin, reach)


func _stamp_collapse(field: DestructionField, w: Rect2, origin: Vector3, 
		reach: float) -> void :
	const STEP: = 2.2
	const R: = 2.6
	const INSET: = 0.6
	var r: = w.grow( - INSET)
	if r.size.x < 0.1 or r.size.y < 0.1:
		r = w
	var nx: = maxi(2, int(ceil(r.size.x / STEP)))
	var nz: = maxi(2, int(ceil(r.size.y / STEP)))
	for i in nx + 1:
		var x: float = r.position.x + r.size.x * float(i) / float(nx)
		for z0 in [r.position.y, r.position.y + r.size.y]:
			var at: = Vector3(x, 1.2, z0)
			field.damage(at, R, 1.0, R, _wave_to(at, origin, reach), FALL_THROW)
	for j in range(1, nz):
		var z: float = r.position.y + r.size.y * float(j) / float(nz)
		for x0 in [r.position.x, r.position.x + r.size.x]:
			var at2: = Vector3(x0, 1.2, z)
			field.damage(at2, R, 1.0, R, _wave_to(at2, origin, reach), FALL_THROW)


	var gx: = maxi(1, int(r.size.x / 4.2))
	var gz: = maxi(1, int(r.size.y / 4.2))
	for i in gx:
		for j in gz:
			var at3: = Vector3(
				r.position.x + r.size.x * (float(i) + 0.5) / float(gx), 1.2, 
				r.position.y + r.size.y * (float(j) + 0.5) / float(gz))
			field.damage(at3, R, 1.0, R, _wave_to(at3, origin, reach), FALL_THROW)








func _crush_occupants(b, region: Rect2) -> void :
	for s in soldiers:
		if s.dead or s.stowed():
			continue
		var p: Vector3 = s.global_position


		if not FobHouse.all.is_empty() and FobHouse.house_below(p) != null:
			continue




		if not region.grow(COLLAPSE_SPLASH).has_point(Vector2(p.x, p.z)):
			continue
		if region.grow(0.4).has_point(Vector2(p.x, p.z)) and b.contains(p, 0.4):





			s.take_damage(COLLAPSE_LETHAL, null)
			s.knock_back(b.centre, 7.0)
			continue
		s.take_damage(COLLAPSE_SPLASH_DAMAGE * randf_range(0.6, 1.0), null)
		s.knock_back(b.centre, 4.2)





func _collapse_dust(w: Rect2, origin: Vector3, reach: float, h: = 0.0, 
		deck: = INF) -> void :
	var c: = w.get_center()
	var at: = Vector3(c.x, 0.6, c.y)




	if _collapse_dust_fx != null and _collapse_dust_fx.ready_for(&"building"):
		var s: = clampf(pow(maxf(w.get_area(), 4.0) / 90.0, 0.35)
			* pow(maxf(h, 2.5) / 6.2, 0.3), 0.5, 1.7)
		var ground: = deck if deck != INF else 0.0
		if _collapse_dust_fx.play(&"building", Vector3(c.x, ground, c.y), s):
			if _explosions != null:
				var span0: = clampf(w.size.length() * 0.3, 2.0, 9.0)
				_explosions.dust_cloud(at, span0, false)
			return
	if _explosions != null:
		var span: = clampf(w.size.length() * 0.3, 2.0, 9.0)



		_explosions.dust_cloud(at, span)
		var seat: = Vector3(clampf(origin.x, w.position.x, w.end.x), 0.35, 
			clampf(origin.z, w.position.y, w.end.y))
		_explosions.dust_cloud(seat, span * 0.58)







	for k in 10:
		var a: = TAU * float(k) / 10.0
		var dir: = Vector3(cos(a), 0.12, sin(a))
		spawn_dust(Vector3(c.x, 0.35, c.y) + dir * (w.size.length() * 0.22), 
			dir, 3, 1.5, 3.0)




	var long_x: bool = w.size.x >= w.size.y
	for k in 5:
		var across: = (float(k) / 4.0 - 0.5) * (w.size.y if long_x else w.size.x) * 0.72
		var p: = Vector3(
			clampf(origin.x, w.position.x, w.end.x), 0.55, 
			clampf(origin.z, w.position.y, w.end.y))
		p += Vector3(0, 0, across) if long_x else Vector3(across, 0, 0)
		var lean: = Vector3(randf_range(-0.35, 0.35), 1.0, 
			randf_range(-0.35, 0.35))
		spawn_dust(p, lean, 3 + (k & 1), 2.0 + randf_range(0.0, 0.7), 4.6)










func heap_to_hulls(heap) -> void :
	if map == null or heap == null:
		return
	var hr: Rect2 = heap.hull_rect()
	if hr.size.x <= 0.0:
		return
	var t: = _prof_begin()
	map.close_to_hulls(hr)
	_prof_end(&"rb_nav", t)


func _after_geometry_change(dirty: PackedInt32Array, opened: Array) -> void :


	if dirty.is_empty() and opened.is_empty():
		return
	var t_cover: = _prof_begin()
	var lost: Array = cover.rebuild_boxes(arena.boxes, dirty) if not dirty.is_empty() else []
	_prof_end(&"rb_cover", t_cover)
	var t_nav: = _prof_begin()
	if map != null:
		map.open_rects(opened, arena.boxes)


		if trench != null and not opened.is_empty() and not trench.netting.is_empty():
			trench.net_band_opened(opened)
	_prof_end(&"rb_nav", t_nav)
	if lost.is_empty():
		return
	var t_rel: = _prof_begin()
	var gone: = {}
	for cp: CoverPoint in lost:
		gone[cp] = true
		cp.reserved_by = null
	for s in soldiers:
		if s.brain != null and is_instance_valid(s.brain) and gone.has(s.brain.cp):
			s.brain.cp = null
	_prof_end(&"rb_release", t_rel)


func _drain_geometry_updates() -> void :
	if _geometry_updates.is_empty()\
	or Engine.get_process_frames() < int(_geometry_updates[0].after_frame):
		return
	var update: Dictionary = _geometry_updates.pop_front()
	var terrain_t: = _prof_begin()
	_after_geometry_change(update.dirty, update.opened)
	_prof_end(&"terrain_rebuild", terrain_t)







































const BLAST_CONCUSSION: = 0.45







var blast_in: = Vector3.ZERO

var blast_plate: Object = null


func apply_blast(at: Vector3, _team: int, source: Node, 
		lethal: float, radius: float, max_damage: float, 
		armour: = 0.0, skip: Node = null, fling: = 1.0, steel: = true) -> void :
	var blast_t: = _prof_begin()

	QuietUnits.blast(at)
	var space: = get_world_3d().direct_space_state
	var suppress_r: = maxf(radius * 1.55, radius + 4.0)


	if not HATCH_GUNNER.live.is_empty():
		HATCH_GUNNER.blast(at, lethal, radius)





	var frag_r: = Shrapnel.reach(radius)\
	if steel and shrapnel != null and frag_hits_on else 0.0
	var blast_targets: Array = soldiers if _bins.is_empty()\
	else near(at, maxf(suppress_r, frag_r))



	var under: bool = TunnelNet.under_deck(at)
	var wall: bool = TunnelNet.wall
	for s: Soldier in blast_targets:
		if s.dead or s == skip:
			continue
		if wall and s.below != under:
			continue



















		if s.stowed():
			continue
		var target: Vector3 = s.chest_position()
		var d: = at.distance_to(target)
		if d > suppress_r:

			if d <= frag_r:
				_frag_roll(s, at, d, radius, source, space, false)
			continue
		_blast_query.from = at
		_blast_query.to = target


		_blast_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
		_blast_query.collide_with_areas = false
		_blast_query.collide_with_bodies = true
		var roofed: = trench != null and trench.under_roof(s.global_position, at)
		if roofed or not space.intersect_ray(_blast_query).is_empty():







			if roofed or (trench != null and trench.sheltered(s.global_position)):
				s.add_suppression(clampf(1.0 - d / suppress_r, 0.0, 1.0) * 0.9
					* BLAST_CONCUSSION)

			_duck_from_blast(s, at, d, lethal, radius, suppress_r, DUCK_SHIELDED)
			continue






		var shelter: = 0.0
		if trench != null:
			shelter = trench.blast_shelter(at, s.global_position)


		var frag_ok: = true
		if d < radius:
			var f: = 1.0 - clampf((d - lethal) / maxf(radius - lethal, 0.01), 0.0, 1.0)





















			var dmg: = max_damage * f * (1.0 - shelter) * s.blast_share()
			var spared: = false
			if not s.downed and dmg >= s.hp\
			and ( not Soldier.spare_once_on or s.hp > Soldier.BLAST_SPARED_HP + 0.5)\
			and randf() < Soldier.BLAST_SURVIVAL:
				dmg = maxf(s.hp - Soldier.BLAST_SPARED_HP, 0.0)
				spared = true
				frag_ok = false
			s.take_damage(dmg, source)


			if dmg > 0.5:
				Blood.blast(s, at, dmg)
				SELF_AID.blast(s, at)











			if (f > s.knock_floor() or spared) and shelter < 0.5:
				s.knock_back(at, lerpf(2.2, 9.5, f) * s.knock_scale(), spared, fling)



		if frag_ok and frag_r > 0.0:
			_frag_roll(s, at, d, radius, source, space, true, shelter)




		s.add_suppression(clampf(1.0 - d / suppress_r, 0.0, 1.0) * 0.9
			* (1.0 - shelter * 0.55))



		_duck_from_blast(s, at, d, lethal, radius, suppress_r, 1.0 - shelter * 0.35)









	if armour > 0.0:
		for v in vehicles:
			if not is_instance_valid(v) or v.dead:
				continue
			if blast_plate != null and v != blast_plate:
				continue





			var d: = v.hull_distance(at)
			if d > lethal * 1.6:
				continue
			var f: = 1.0 - clampf((d - lethal * 0.55) / maxf(lethal * 1.05, 0.01), 
				0.0, 1.0)

			v.hit_by = source
			v.hit_by_ms = SimClock.ms()
			v.take_blast(armour * f, at, false, blast_in)

	blast_in = Vector3.ZERO
	blast_plate = null


	if under and tunnels != null:
		tunnels.blast_below(at, radius)



	if under and tunnels != null and not Net.puppet():
		tunnels.spring_traps_near(at)
	_prof_end(&"blast", blast_t)












func _frag_roll(s: Soldier, at: Vector3, d: float, radius: float, source: Node, 
		space: PhysicsDirectSpaceState3D, seen: bool, shelter: = 0.0) -> void :
	if s.downed or s.dead:
		return
	if not seen and trench != null:
		shelter = trench.blast_shelter(at, s.global_position)
	var p: = Shrapnel.hit_chance(d, radius) * Shrapnel.exposed(s) * (1.0 - shelter)
	if p <= 0.0 or randf() >= p:
		return
	if not seen:
		if trench != null and trench.under_roof(s.global_position, at):
			return
		_blast_query.from = at
		_blast_query.to = s.chest_position()
		_blast_query.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
		_blast_query.collide_with_areas = false
		_blast_query.collide_with_bodies = true
		if not space.intersect_ray(_blast_query).is_empty():
			return
	var delay: = Shrapnel.flight_time(d)
	if delay < Shrapnel.HIT_NOW:
		_frag_wound(s, at, source)
	else:

		get_tree().create_timer(delay, false, true).timeout.connect(
			_frag_wound.bind(s, at, source))






func _frag_wound(s_obj: Variant, at: Vector3, source: Variant) -> void :
	if not is_instance_valid(s_obj) or not (s_obj is Soldier):
		return
	var s: = s_obj as Soldier
	if s.dead or s.downed or s.stowed():
		return
	var src: Node = source if is_instance_valid(source) else null
	s.hit_from = at

	s.frag_down = true
	s.take_damage(s.hp + Shrapnel.OVERKILL, src)
	s.frag_down = false
	if s.downed and not s.dead and BodyFall.frag_fall_on:
		s.crawl_wait += Soldier.FRAG_LIE_MORE
	s.hit_from = Vector3.INF
	Blood.blast(s, at, Shrapnel.WOUND)
	SELF_AID.blast(s, at)
	frag_downs += 1






func _serve_shrapnel(delta: float) -> void :
	if shrapnel == null or not shrapnel.owed() or not _idle_frame_ok(delta):
		return
	var t: = _prof_begin()
	var n: = shrapnel.drain(Shrapnel.DRAIN_US)
	_prof_end(&"idle_frags", t)
	if n > 0:
		_count_idle(&"frags", n)





func _serve_debris(delta: float) -> void :
	var fx: = BlastDebris.live
	if fx == null or not is_instance_valid(fx) or not fx.owed() or not _idle_frame_ok(delta):
		return
	var t: = _prof_begin()
	var n: = fx.drain(BlastDebris.DRAIN_US)
	_prof_end(&"idle_debris", t)
	if n > 0:
		_count_idle(&"debris", n)














const DUCK_SHIELDED: = 0.7


func _duck_from_blast(s: Soldier, at: Vector3, d: float, lethal: float, 
		radius: float, reach: float, shelter: float) -> void :


	if s.brain != null and not s.net_puppet and not s.dead and not s.downed:
		s.brain.on_blast_near(at, d, radius)
	if not Soldier.duck_take_on or s.net_puppet or s.dead or s.downed\
	or s.blast_state != Soldier.Blast.NONE:
		return
	var inner: = lethal + 0.88 * maxf(radius - lethal, 0.0)
	var near: = 1.0 - clampf((d - inner) / maxf(reach - inner, 0.5), 0.0, 1.0)
	var steady: float = s.brain.discipline if s.brain != null else 0.6
	var power: = clampf(lerpf(0.44, 1.0, near) * lerpf(1.1, 0.84, steady) * shelter, 
		0.0, 1.0)
	if not s.duck_at(power, at):
		s.flinch_at(power, at)











func dig_puff(at: Vector3, facing: Vector3) -> void :
	if _impacts == null or not _impacts.has_strike_sheet():
		return
	_impacts.strike(at, (Vector3.UP * 2.2 - facing).normalized(), 0.55)












func _rehearse_muzzles() -> void :
	var n: = maxi(int(_muztest), 3)
	var c: Vector3 = _cam_pivot.position + Vector3.UP * 1.3
	for i in n:
		var a: = TAU * float(i) / float(n)
		var dir: = Vector3(cos(a), 0.0, sin(a))
		_muzzles.flash(c + dir * 3.0, dir, 1.0, camera)














func _fire_explolab() -> void :




	var n: = maxi(_explolab_salvo, 1)
	var spread: = maxi(n, 8)
	for j in n:
		var kind: int = EXPLOLAB_KINDS[_explolab_i % EXPLOLAB_KINDS.size()]
		var ring: = _explolab_i % spread
		_explolab_i += 1

		var ang: = TAU * float(ring) / float(spread)


		var r: = 11.0 if n <= 8 else 16.0
		var at: = _cam_pivot.position + Vector3(cos(ang) * r, 0.0, sin(ang) * r)




		var lift: = 0.0 if ExplosionPreset.grounded(kind) else 0.15
		on_explosion(at + Vector3.UP * lift, 0, Vector3.UP, _explolab_scale, kind)






func _explolab_step(dir: int) -> void :
	var n: int = EXPLOLAB_SCALES.size()
	var cur: = 0
	for i in n:
		if is_equal_approx(float(EXPLOLAB_SCALES[i]), _explolab_scale):
			cur = i
			break
	cur = wrapi(cur + dir, 0, n)
	_explolab_scale = float(EXPLOLAB_SCALES[cur])
	print("[explolab] size x%.2f  (%d/%d)" % [_explolab_scale, cur + 1, n])

	if _explolab > 0.0:
		_explolab_t = _explolab
		_fire_explolab()


func _rehearse_rocket() -> void :
	var from: = _cam_pivot.position + Vector3(-16.0, 1.3, 12.0)
	var to: = _cam_pivot.position + Vector3(14.0, 1.1, -12.0)
	var r: = Rocket.new()
	add_child(r)
	r.launch(self, null, 0, from, (to - from).normalized())
	rockets_fired += 1
	on_sound(null, from, Sfx.ROCKET)







func camera_focus() -> Vector3:
	return _cam_pivot.position if _cam_pivot != null else Vector3.ZERO







static var old_net_burst: = UserArgs.args.has("--oldnetburst")


func _cloth_under(at: Vector3) -> float:
	if old_net_burst:
		return NAN
	if trench != null and not trench.netting.is_empty():
		var k: Vector2i = trench.nets().over(at)
		if k != TrenchNet.NONE:
			var cy: float = trench.nets().cloth_y(k, at)
			if not is_nan(cy):
				return cy
	for p: TankPit in pits:
		if is_instance_valid(p) and p.netted and p.built:
			var l: Vector3 = p.to_pit(at)
			var y: float = p.net_y(l.x, l.z)
			if y != - INF and absf(l.y - y) < 0.6:
				return at.y - (l.y - y)
	return NAN


func _deck_under(at: Vector3) -> float:
	var q: = PhysicsRayQueryParameters3D.create(
		at + Vector3.UP * 0.5, at + Vector3.DOWN * 30.0, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	return (hit.position as Vector3).y + 0.02 if not hit.is_empty() else at.y







func flash_light(at: Vector3, col: Color, energy: float) -> void :

	if TickCrew.phase:
		TickCrew.note(flash_light.bind(at, col, energy))
		return
	if _lights != null:
		_lights.flash(at, col, energy)


















func rotor_wash() -> RotorWash:
	if _washes.is_empty():
		for i in WASH_POOL:
			var w: = RotorWash.new()
			w.name = "RotorWash%d" % i
			add_child(w)
			_washes.append(w)
	var best: RotorWash = _washes[0]
	for w: RotorWash in _washes:
		if not w.visible:
			best = w
			break

	best.set_deck(arena.half if arena != null else 1000000.0)
	return best


func burning_smoke() -> GPUParticles3D:
	return _explosions.burning_column() if _explosions != null else null





func gun_flash(at: Vector3, dir: Vector3, scale: = 1.0, 
		throw_sparks: = true, shown: = true) -> void :


	var sparked: = randf() < MUZZLE_SPARK_CHANCE if throw_sparks else false
	if not shown:
		return
	if _muzzles != null:
		_muzzles.flash(at, dir, scale, camera)
	if sparked and _ricochets != null and _combat_fx_visible(at):
		_ricochets.muzzle(at, dir, scale)



func on_shot(shooter: Soldier, from: Vector3, to: Vector3, victim: Node, 
		hit_normal: = Vector3.UP, did_hit: = false, tracer: = true, 
		airframe: = false, flight: = 0) -> void :

	if TickCrew.phase:
		TickCrew.note(on_shot.bind(shooter, from, to, victim, hit_normal, did_hit, tracer, airframe, flight))
		return
	if shooter.team < blind_shots.size():
		if shooter.last_shot_kind == 1:
			blind_shots[shooter.team] += 1
		elif shooter.last_shot_kind == 2:
			hip_shots[shooter.team] += 1
	_trace_shot(shooter.team, shooter.cls, shooter, from, to, victim, hit_normal, 
		did_hit, tracer, airframe, flight)




















func on_vehicle_shot(team: int, cls: SoldierClass, from: Vector3, to: Vector3, 
		victim: Node, hit_normal: = Vector3.UP, did_hit: = false, 
		tracer: = true, airframe: = false) -> void :
	_trace_shot(team, cls, null, from, to, victim, hit_normal, did_hit, tracer, 
		airframe)

	_hull_gun_blast(cls, from, to)








func _trace_shot(team: int, cls: SoldierClass, shooter: Soldier, from: Vector3, 
		to: Vector3, victim: Node, hit_normal: Vector3, did_hit: bool, 
		tracer: bool, airframe: = false, flight: = 0) -> void :
	if _combat_bench and not _combat_bench_started:
		_start_combat_bench_sample()
	var landing: = flight == 2


	if audio != null and audio.gunfire != null and not landing:
		audio.gunfire.round_path(from, to, audio.gunfire.fam_of_round(shooter, cls))
	if not landing:
		shots[team] += 1
	if victim != null:
		hits[team] += 1
	if Net.tells() and net_game != null:


		net_game.mute += 1
		var skipped: = _trace_fx(cls, shooter, from, to, victim == null, 
			hit_normal, did_hit, tracer, -1, airframe, landing)
		net_game.mute -= 1
		net_game.ev_shot(team, cls, shooter, from, to, victim != null, 
			hit_normal, did_hit, tracer, skipped, airframe, landing)
	else:
		_trace_fx(cls, shooter, from, to, victim == null, hit_normal, did_hit, 
			tracer, -1, airframe, landing)


	if did_hit and victim == null and flight != 1 and arena != null and arena.props != null\
	and arena.props.cars != null:
		arena.props.cars.round_hit(to, cls)

	if flight != 1 and Net.role != Net.Role.CLIENT:
		IED_FIELD.round_through(self, from, to)
	if flight != 1:
		_suppress_round(team, cls, shooter, from, to, victim)


		if cls.kind == SoldierClass.Kind.SNIPER and shooter != null:
			FAR_FIRE.round_in(self, shooter, from, to, victim)


	if victim is Soldier and (victim as Soldier).team != team and not airframe:
		Blood.hit(victim, to, (to - from).normalized(), cls.damage)

		SELF_AID.hit(victim, to, (to - from).normalized())


		BODY_FALL.round_into(victim, to, (to - from).normalized())

		HELMET_OFF.shot(victim, to, (to - from).normalized())












func _trace_fx(cls: SoldierClass, shooter: Soldier, from: Vector3, to: Vector3, 
		no_victim: bool, hit_normal: Vector3, did_hit: bool, tracer: bool, 
		skip_in: = -1, airframe: = false, landing: = false) -> bool:
	var d: = to - from
	var len: = d.length()









	var behind: = not landing and SCOPE_VIEW.behind(shooter)
	if len > 0.05 and not landing:


		var zu_round: = shooter == null and Vehicle.ZU.fires_at(from)


		gun_flash(from, d / len, cls.muzzle_scale * GUNNER_LOOK.flash_k(cls, shooter) * HEAVY_GUN.flame_k(cls), true, 
			not behind and not zu_round)

		if barrel_smoke_on and not behind and not zu_round and _combat_fx_visible(from):
			spawn_barrel_smoke(from, d / len, cls.muzzle_scale)

		if view_below and from.y < TunnelNet.BELOW_Y:
			TunnelHaze.shot(self, from, d / len)



		if shooter != null and cls.muzzle_scale >= CAMO_NET.FIRE_MUZZLE\
		and _combat_fx_visible(from):
			CAMO_NET.fire(self, shooter, from, cls.muzzle_scale)




	if cls.heavy_gun and HEAVY_GUN.look_on and len > 0.05 and not landing and not behind:
		if _combat_fx_visible(from):
			HEAVY_GUN.jets(self, from, d / len, cls.muzzle_scale)
			if barrel_smoke_on:
				spawn_barrel_smoke(from + (d / len) * 0.35, d / len, cls.muzzle_scale * 1.25)
		if tracer and _combat_trace_visible(from, to):
			_lay_tracer(from, to, cls.tracer_len, cls.tracer_width, HEAVY_GUN.tracer(cls, shooter), 
				maxf(len / TRACER_SPEED, 0.02), false, cls.tracer_burns, HEAVY_GUN.tail_k(shooter))
		tracer = false

	if tracer and len > 0.05 and not behind and _combat_trace_visible(from, to):


		var his: = GUNNER_LOOK.is_his(cls, shooter)
		_lay_tracer(from, to, cls.tracer_len, cls.tracer_width, 
			GUNNER_LOOK.tracer(cls, shooter) if his else TracerLook.colour(cls.tracer_color, cls.tracer_burns), 
			maxf(len / TRACER_SPEED, 0.02), false, cls.tracer_burns, GUNNER_LOOK.tail_k(shooter) if his else 0)

	var skipped: = false
	if airframe and did_hit:






		if _combat_fx_visible(to):
			var along: = d / maxf(len, 0.001)


			var deck: = minf(0.0, to.y - 2.2)
			var showered: = _ricochets != null and _ricochets.airframe(
				to, along, hit_normal, 0.85 + cls.damage * 0.03, deck)
			if not showered:
				_impact_dot(to, cls.tracer_color)
			flash_light(to, RicochetFX.FLASH_COL, 2.6 + cls.damage * 0.05)
		on_sound(shooter, to, Sfx.RICOCHET)
		return false
	if no_victim and did_hit:



		var along: = d / maxf(len, 0.001)





		var graze: = 1.0 - clampf(absf(along.dot(hit_normal)), 0.0, 1.0)


		skipped = (skip_in > 0) if skip_in >= 0 else (randf() < RICOCHET_SEEN_MIN\
		+ (RICOCHET_SEEN_MAX - RICOCHET_SEEN_MIN) * graze)


		if not skipped and skip_in < 0 and cls.heavy_gun and HEAVY_GUN.look_on\
		and randf() < HEAVY_GUN.skip_more(RICOCHET_SEEN_MIN + (RICOCHET_SEEN_MAX - RICOCHET_SEEN_MIN) * graze):
			skipped = true




		if TrackField.pits_enabled and hit_normal.y > 0.8 and absf(to.y) < 0.08\
		and arena != null and arena.tracks != null:
			arena.tracks.pit(to)








		var seen: = _combat_fx_visible(to)
		if not landing and STRIKE_ARRIVAL.hold(self, cls, to, along, hit_normal, skipped, seen, 
				len / TRACER_SPEED):
			on_sound(shooter, to, Sfx.RICOCHET if skipped else Sfx.IMPACT, true, 0.0, -1, 1.0, true)
		else:
			if seen:
				_strike_picture(cls, to, along, hit_normal, skipped)



			on_sound(shooter, to, Sfx.RICOCHET if skipped else Sfx.IMPACT)
	return skipped






func _strike_picture(cls: SoldierClass, to: Vector3, along: Vector3, hit_normal: Vector3, 
		skipped: bool) -> void :
	STRIKE_ARRIVAL.pictures += 1










	var mix: StrikeMix = null if _no_impact_fx else (_strikes as StrikeMix)
	if mix != null and mix.mixed and not mix.look(self, to, hit_normal, along) and _ricochets != null:
		_ricochets.quiet_next = true
	var showered: = _ricochets != null and _ricochets.strike(
		to, along, hit_normal, 0.7 + cls.damage * 0.014)
	if not showered:
		_impact_dot(to, cls.tracer_color)




	var xg_struck: bool = not _no_impact_fx and _strikes != null\
	and _strikes.strike(to, hit_normal, along, StrikeFX.weapon_size(cls))




	if xg_struck:
		pass
	elif _impacts == null or not _impacts.has_strike_sheet():
		_spawn_puff(to, hit_normal)
	elif not _no_impact_fx:


		_spawn_strike_haze(to, hit_normal)

	if mix != null and mix.mixed and xg_struck and _impacts is StrikeMarks:
		(_impacts as StrikeMarks).arm(along, StrikeSurface.kind, mix.last_size)
	if _impacts != null:



		_impacts.strike(to, hit_normal, 0.75 + cls.damage * 0.012, not xg_struck)

	if skipped and not _no_impact_fx and cls.heavy_gun and HEAVY_GUN.look_on:
		HEAVY_GUN.skip(self, to, along, hit_normal, cls)
		return



	if skipped and not _no_impact_fx:
		_lay_ricochet_tracer(to, along, hit_normal, cls)




func _suppress_round(team: int, cls: SoldierClass, shooter: Soldier, 
		from: Vector3, to: Vector3, victim: Node) -> void :



	if not HATCH_GUNNER.live.is_empty():
		HATCH_GUNNER.round_past(team, from, to)







	var mounted: bool = shooter != null and shooter.weapon_mounted()
	var radius: = cls.suppress_radius_for(mounted)
	var suppression_weight: = cls.suppression_weight_for(mounted)







	if shooter != null:
		suppression_weight *= shooter.suppress_gain



	var line_k: float = shooter.line_gain if shooter != null else 1.0



	var box_r: = maxf(radius, FLINCH_RADIUS)
	var lo: = Vector3(minf(from.x, to.x), 0.0, minf(from.z, to.z)) - Vector3(box_r, 0, box_r)
	var hi: = Vector3(maxf(from.x, to.x), 0.0, maxf(from.z, to.z)) + Vector3(box_r, 0, box_r)




	var under: bool = TunnelNet.storey_below(shooter, from)
	var wall: bool = TunnelNet.wall
	var tq: = Time.get_ticks_usec()
	var cands: = _soldiers_near_segment(from, to, box_r)
	_shot_q_rounds += 1
	_shot_q_cand += cands.size()
	if _shot_sweep_check:
		_check_shot_sweep(cands, team, victim, wall, under, lo, hi, radius, from, to)
	for s: Soldier in cands:
		if s.dead or s.downed or s.team == team or s == victim:
			continue
		if wall and s.below != under:
			continue
		var sp: = s.global_position
		if sp.x < lo.x or sp.x > hi.x or sp.z < lo.z or sp.z > hi.z:
			continue
		var dist: = _point_seg_distance(s.chest_position(), from, to)
		if dist < radius:
			var amount: = (radius - dist) / radius
			s.add_suppression(amount * 0.26 * suppression_weight
				* (line_k if line_k > 1.0 and TRENCH_FIRE.in_open(s) else 1.0))
			if amount > 0.45 and s.brain and shooter != null:
				s.brain.on_near_miss(shooter)






		if dist < FLINCH_RADIUS:



			var green: float = 1.0 - s.brain.discipline if s.brain else 0.5
			s.flinch_at((1.0 - dist / FLINCH_RADIUS) * (0.24 + 0.76 * green), from)
	_shot_q_us += Time.get_ticks_usec() - tq
	_prof_end(&"suppress", tq)










func net_shot(cls: SoldierClass, shooter: Soldier, from: Vector3, to: Vector3, 
		hit_normal: Vector3, did_hit: bool, tracer: bool, skipped: bool, 
		had_victim: bool, airframe: = false, landing: = false) -> void :



	if shooter != null and is_instance_valid(shooter) and shooter.on_gun != null and is_instance_valid(shooter.on_gun):
		var gun_cls = shooter.on_gun.get(&"_cls")
		if gun_cls is SoldierClass:
			cls = gun_cls



	if landing:
		_trace_fx(cls, shooter, from, to, not had_victim, hit_normal, did_hit, 
			tracer, 1 if skipped else 0, airframe, true)

		if did_hit and not airframe and audio != null and audio.gunfire != null:
			audio.gunfire.impact(to)
		if shooter != null and is_instance_valid(shooter):
			SCOPE_VIEW.round_landed(shooter, to, had_victim)
		return
	if shooter != null and is_instance_valid(shooter) and not shooter.dead:
		flash_light(from, cls.tracer_color, cls.muzzle_energy)
		if shooter._pose != null:


			shooter._pose.record_shot(SimClock.ms())
			if shooter.blind_fire:
				shooter._pose.record_blind_shot(SimClock.ms())


		if audio != null and audio.gunfire != null:
			audio.gunfire.round_path(from, to, audio.gunfire.fam_of_round(shooter, cls))
		on_sound(shooter, from, Sfx.SHOT, false)
	elif audio != null and audio.gunfire != null:
		audio.gunfire.round_path(from, to, audio.gunfire.fam_of_round(null, cls))
	_trace_fx(cls, shooter, from, to, not had_victim, hit_normal, did_hit, 
		tracer, 1 if skipped else 0, airframe)



	if shooter == null and cls != null and cls.muzzle_scale >= 1.6:
		_hull_gun_blast(cls, from, to)






func net_build_match(c: MatchConfig) -> void :

	get_tree().paused = false
	_menu_backdrop = false
	if tester_menu != null:
		tester_menu.queue_free()
		tester_menu = null
	if menu != null:
		menu.visible = false
		_menu_in_match = false
	if hud != null:
		hud.ui_on = true
	_end_intro()
	var loading: = _show_loading("loading the replay ..." if ReplayPlay.active else "joining the mission ...")
	await get_tree().process_frame
	await get_tree().process_frame
	c.graphics = cfg.graphics
	c.fps_cap = cfg.fps_cap




	await LoadSlices.build(self, c)
	await _settle_first_frames()
	loading.queue_free()
	if locked:
		_open_pause_menu()








func _physics_puppet(delta: float) -> void :
	_update_soldier_px()
	if audio != null:
		audio.listener_at = _cam_pivot.position
		audio.zoom = _cam_zoom
	if _lights != null:
		_lights.listener_at = _cam_pivot.position
	if _ricochets != null:
		_ricochets.listener_at = _cam_pivot.position
	if arena.tracks != null:
		arena.tracks.flush(delta)
	if roof_view != null:
		roof_view.update(delta)
	if not _failing.is_empty():
		_tick_failing(delta)
	if debug_view:
		_draw_debug()


func _combat_fx_visible(at: Vector3) -> bool:
	return camera == null or not is_instance_valid(camera)\
	or camera.is_position_in_frustum(at) or SCOPE_VIEW.sees(at)


func _combat_trace_visible(from: Vector3, to: Vector3) -> bool:
	return _combat_fx_visible(from) or _combat_fx_visible(to)\
	or _combat_fx_visible((from + to) * 0.5)













func _build_tracers() -> void :
	for mi in _tracers:
		if is_instance_valid(mi):
			mi.queue_free()
	_tracers.clear()
	_tracer_from.clear()
	_tracer_to.clear()
	_tracer_t.clear()
	_tracer_life.clear()
	_tracer_len.clear()
	_tracer_wide.clear()
	_tracer_active.clear()
	_tracer_ric.clear()
	_tracer_least.clear()
	_tracer_tail.clear()
	_tracer_dir.clear()
	_tracer_side.clear()
	_tracer_up.clear()
	_tracer_flight.clear()
	_tracer_val.clear()
	_active_tracers.clear()
	_tracer_i = 0
	_tracer_streak = not TracerLook.old
	var tm: Mesh = TracerLook.streak_mesh()
	var shader: Shader = TracerLook.STREAK_SHADER if _tracer_streak else null
	if not _tracer_streak:
		var box: = BoxMesh.new()
		box.size = Vector3(1.0, 1.0, 1.0)
		tm = box
	for i in TRACER_POOL:
		var mi: = MeshInstance3D.new()
		mi.mesh = tm
		if _tracer_streak:
			var sm: = ShaderMaterial.new()
			sm.shader = shader
			mi.material_override = sm


			mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

			mi.extra_cull_margin = 1.0
		else:
			var m: = StandardMaterial3D.new()











			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(1.0, 0.92, 0.6, 0.0)
			m.disable_receive_shadows = true
			mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		_fx.add_child(mi)
		_tracers.append(mi)
		_tracer_from.append(Vector3.ZERO)
		_tracer_to.append(Vector3.ZERO)
		_tracer_t.append(-1.0)
		_tracer_life.append(1.0)
		_tracer_len.append(2.4)
		_tracer_wide.append(0.045)
		_tracer_active.append(0)
		_tracer_ric.append(0)
		_tracer_least.append(0)
		_tracer_tail.append(0)
		_tracer_dir.append(Vector3.FORWARD)
		_tracer_side.append(Vector3.RIGHT)
		_tracer_up.append(Vector3.UP)
		_tracer_flight.append(1.0)
		_tracer_val.append(0.0)




func _lay_tracer(from: Vector3, to: Vector3, tail: float, wide: float, 
		colour: Color, life: float, skipped: bool, least: = true, tail_k: = 0) -> void :
	var i: = _tracer_i
	_tracer_i = (_tracer_i + 1) % maxi(mini(_tracer_cap, _tracers.size()), 1)
	_tracer_from[i] = from
	_tracer_to[i] = to
	_tracer_t[i] = 0.0
	_tracer_life[i] = life
	_tracer_len[i] = tail
	_tracer_wide[i] = wide
	_tracer_ric[i] = 1 if skipped else 0
	_tracer_least[i] = 1 if least else 0
	if _tracer_active[i] == 0:
		_tracer_active[i] = 1
		_active_tracers.append(i)
	var mi: = _tracers[i]


	TunnelNet.relayer(mi, TunnelNet.fx_layer(from))
	mi.visible = true
	if not _tracer_streak:
		var m: StandardMaterial3D = mi.material_override
		m.albedo_color = Color(colour.r, colour.g, colour.b, 1.0)
		return


	var d: = to - from
	var fl: = d.length()
	var dir: = d / fl if fl > 0.001 else Vector3.FORWARD
	var side: = dir.cross(Vector3.UP)
	if side.length_squared() < 1e-06:
		side = dir.cross(Vector3.RIGHT)
	side = side.normalized()
	_tracer_dir[i] = dir
	_tracer_side[i] = side
	_tracer_up[i] = side.cross(dir)
	_tracer_flight[i] = fl
	_tracer_val[i] = 1.0
	var sm: ShaderMaterial = mi.material_override
	sm.set_shader_parameter(&"col", Color(colour.r, colour.g, colour.b))
	sm.set_shader_parameter(&"heat", 0.3 if skipped else 1.0)


	if _tracer_tail[i] != tail_k:
		_tracer_tail[i] = tail_k
		sm.set_shader_parameter(&"tail_tint", GUNNER_LOOK.tail_tint(tail_k))

	var t0: = clampf(0.0, TRACER_MIN_LEN, tail)
	mi.global_transform = Transform3D(Basis(dir * t0, side * wide, _tracer_up[i]), from - dir * (t0 * 0.5))










func _lay_ricochet_tracer(at: Vector3, along: Vector3, normal: Vector3, 
		cls: SoldierClass) -> void :
	var n: = normal
	if n.length_squared() < 0.001:
		n = Vector3.UP
	n = n.normalized()

	if n.dot(along) > 0.0:
		n = - n
	var mirror: = (along - 2.0 * n * n.dot(along)).normalized()
	var dir: = _cone_dir(mirror, RICOCHET_TRACER_SCATTER)




	dir = (dir + Vector3.DOWN * RICOCHET_TRACER_DROP).normalized()
	var into: = dir.dot(n)
	if into < 0.1:
		dir = (dir + n * (0.1 - into) * 1.6).normalized()




	if absf(dir.y) > 0.93:
		var sideways: = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
		if sideways.length_squared() < 0.0001:
			sideways = Vector3.RIGHT
		dir = (dir + sideways.normalized() * 0.42).normalized()
	var dist: = randf_range(RICOCHET_TRACER_LEN.x, RICOCHET_TRACER_LEN.y)
	_lay_tracer(at + n * 0.05, at + dir * dist, cls.tracer_len * 0.62, 
		cls.tracer_width * RICOCHET_TRACER_WIDE, 
		RICOCHET_TRACER_COL * TRACER_GLOW * RICOCHET_TRACER_DIM, 
		_ricochet_flight_time(dist), true)






static func _ricochet_travel(elapsed: float) -> float:
	var v0: = ricochet_curve.x
	var drag: = ricochet_curve.y
	return v0 / drag * (1.0 - exp( - drag * maxf(elapsed, 0.0)))





static func _ricochet_flight_time(distance: float) -> float:
	var drag: = ricochet_curve.y
	var reach: = ricochet_curve.x / drag
	var fraction: = clampf(maxf(distance, 0.0) / reach, 0.0, 0.96)
	return maxf( - log(1.0 - fraction) / drag, 0.05)





static func _ricochet_curve_arg() -> Vector2:
	var curve: = Vector2(RICOCHET_TRACER_START_SPEED, RICOCHET_TRACER_DRAG)
	for a in UserArgs.args:
		if a.begins_with("--ricochet="):
			var pair: = a.substr(11).split(",")
			if pair.size() == 2 and pair[0].to_float() > 0.0\
			and pair[1].to_float() > 0.0:
				curve = Vector2(pair[0].to_float(), pair[1].to_float())
	return curve









static func _cone_dir(axis: Vector3, half: float) -> Vector3:
	var a: = axis.normalized()
	var up: = Vector3.UP if absf(a.y) < 0.94 else Vector3.RIGHT
	var x: = a.cross(up).normalized()
	var y: = a.cross(x).normalized()
	var cz: = randf_range(cos(half), 1.0)
	var sz: = sqrt(maxf(1.0 - cz * cz, 0.0))
	var ph: = randf() * TAU
	return (a * cz + x * (sz * cos(ph)) + y * (sz * sin(ph))).normalized()










func _impact_dot(at: Vector3, colour: Color) -> void :
	var idx: = _spark_i
	var sp: = _sparks[idx]
	_spark_i = (_spark_i + 1) % maxi(mini(_spark_cap, _sparks.size()), 1)
	if _spark_active[idx] == 0:
		_spark_active[idx] = 1
		_active_sparks.append(idx)
	TunnelNet.relayer(sp, TunnelNet.fx_layer(at))
	sp.visible = true
	sp.global_position = at
	sp.scale = Vector3.ONE
	var m: StandardMaterial3D = sp.material_override
	m.albedo_color = Color(colour, 0.9)






















func _soldiers_near_segment(from: Vector3, to: Vector3, radius: float) -> Array:
	if _bins.is_empty():
		return soldiers
	var lo_x: = minf(from.x, to.x)
	var hi_x: = maxf(from.x, to.x)
	var lo_z: = minf(from.z, to.z)
	var hi_z: = maxf(from.z, to.z)
	var min_x: = int(floor((lo_x - radius) / BIN))
	var max_x: = int(floor((hi_x + radius) / BIN))
	var min_z: = int(floor((lo_z - radius) / BIN))
	var max_z: = int(floor((hi_z + radius) / BIN))
	var cells: = (max_x - min_x + 1) * (max_z - min_z + 1)
	if cells * 2 >= soldiers.size():
		_shot_q_boxfall += 1
		if not _shot_sweep:
			return soldiers
	_shot_candidates.clear()
	if not _shot_sweep:
		for z in range(min_z, max_z + 1):
			for x in range(min_x, max_x + 1):
				var key: = Vector2i(x, z)
				if _bins.has(key):
					_shot_candidates.append_array(_bins[key])
		return _shot_candidates
	var reach: = radius + SHOT_BIN_SLACK
	min_z = int(floor((lo_z - reach) / BIN))
	max_z = int(floor((hi_z + reach) / BIN))
	var dx: = to.x - from.x
	var dz: = to.z - from.z
	var steep: = absf(dz) > 1e-06
	for z in range(min_z, max_z + 1):


		var xa: = lo_x
		var xb: = hi_x
		if steep:
			var t0: = clampf((float(z) * BIN - reach - from.z) / dz, 0.0, 1.0)
			var t1: = clampf((float(z + 1) * BIN + reach - from.z) / dz, 0.0, 1.0)
			var x0: = from.x + dx * t0
			var x1: = from.x + dx * t1
			xa = minf(x0, x1)
			xb = maxf(x0, x1)
		var rx0: = int(floor((xa - reach) / BIN))
		var rx1: = int(floor((xb + reach) / BIN))
		for x in range(rx0, rx1 + 1):
			var cell: Variant = _bins.get(Vector2i(x, z))
			if cell != null:
				_shot_candidates.append_array(cell)
	return _shot_candidates







func _check_shot_sweep(cands: Array, team: int, victim: Node, wall: bool, under: bool, 
		lo: Vector3, hi: Vector3, radius: float, from: Vector3, to: Vector3) -> void :
	_shot_check_rounds += 1
	var got: = _shot_targets(cands, team, victim, wall, under, lo, hi, radius, from, to)
	var want: = _shot_targets(soldiers, team, victim, wall, under, lo, hi, radius, from, to)
	if got != want:
		_shot_check_bad += 1
		if _shot_check_bad <= 8:
			print("[shotsweep] MISMATCH round %d: swept %s roster %s (from %s to %s r=%.2f)"
				%[_shot_check_rounds, str(got), str(want), str(from), str(to), radius])


func _shot_targets(cands: Array, team: int, victim: Node, wall: bool, under: bool, 
		lo: Vector3, hi: Vector3, radius: float, from: Vector3, to: Vector3) -> Array:
	var out: Array = []
	for s: Soldier in cands:
		if s.dead or s.downed or s.team == team or s == victim:
			continue
		if wall and s.below != under:
			continue
		var sp: = s.global_position
		if sp.x < lo.x or sp.x > hi.x or sp.z < lo.z or sp.z > hi.z:
			continue
		var dist: = _point_seg_distance(s.chest_position(), from, to)
		if dist < radius or dist < FLINCH_RADIUS:
			out.append(s.get_instance_id())
	out.sort()
	return out
















func say(unit: int, act: int) -> void :
	if radio != null:
		radio.order(unit, act)



static var hear_skip_own: bool = not UserArgs.args.has("--oldhearall")

static var hear_skipped: = 0


func on_sound(from: Soldier, at: Vector3, kind: int, hostile: = true, 
		db: = 0.0, boom_cls: = -1, boom_size: = 1.0, quiet: = false) -> void :

	if TickCrew.phase:
		TickCrew.note(on_sound.bind(from, at, kind, hostile, db, boom_cls, boom_size, quiet))
		return


	var voice: = kind
	kind = SFX_AS.get(kind, kind)
	if voice == Sfx.INCOMING:
		if Net.tells() and net_game != null:
			net_game.ev_sound(null, at, voice, db)
		if audio != null and audio.gunfire != null:
			audio.gunfire.boom_sound(voice, at, db, -1, 1.0)
		return



	if radio != null:
		radio.heard(from, at, kind, db, boom_cls)




	if Net.tells() and net_game != null\
	and not (kind == Sfx.SHOT and from != null):
		net_game.ev_sound(from, at, voice, db)
	var stem: = ""
	var loud: = 1.0
	match kind:
		Sfx.SHOT:
			stem = from.cls.sound_stem if from != null else "shot_rifleman"
			loud = 0.75 + from.cls.suppression_weight * 0.25 if from != null else 1.0
		Sfx.IMPACT:
			stem = "impact_stone"
			loud = 0.4


		Sfx.KICK:
			stem = "kick_thump" if KICK_THUMP.on else "impact_stone"
			loud = 0.12
			if KICK_THUMP.on:
				var kz: float = KICK_THUMP.zoom_db(self)
				if kz <= -59.0:
					stem = ""
				else:
					db += kz
			else:
				db = -1.5
		Sfx.RICOCHET:
			stem = "ricochet"
			loud = 0.42
		Sfx.FLESH:
			stem = "flesh"
			loud = 0.2
		Sfx.DOWN:
			stem = "down"
			loud = 0.3
		Sfx.RELOAD:
			stem = "reload"
			loud = 0.14


			if SCOPE_VIEW.reloads_here(from):
				stem = ""
		Sfx.BLAST:
			stem = "blast"
			loud = 2.0
		Sfx.BOUNCE:
			stem = "bounce"
			loud = 0.18
		Sfx.NADE_LAND:


			stem = "bounce" if old_nade_sound else ""
			loud = 0.18
		Sfx.RADIO:









			stem = "radio_up" if radio_chirp else ""
			loud = 0.1
		Sfx.RESUPPLY:
			stem = "crate"
			loud = 0.2
		Sfx.ROCKET:
			stem = "rpg"
			loud = 1.5
		Sfx.ROTOR:
			stem = "rotor"






			loud = 0.05
		Sfx.CANNON:




			stem = "shot_rifleman"
			loud = 1.0
		Sfx.HULL_MG, Sfx.HULL_HMG:


			stem = "shot_rifleman"
			loud = 1.0
		Sfx.BOMB:


			stem = "bomb"
			loud = 2.6
		Sfx.SAM:


			stem = "sam_launch"
			loud = 1.5
		Sfx.MORTAR:



			stem = "mortar"
			loud = 1.5
		Sfx.TALLY:




			stem = "ui_tick"
			loud = 0.05



		Sfx.JAM_DRY:
			stem = "jam_dry"
			loud = 0.06
		Sfx.JAM_SLAP:
			stem = "mag_slap"
			loud = 0.1
		Sfx.JAM_RACK:
			stem = "rack"
			loud = 0.12




	if stem != "" and audio != null and audio.gunfire != null\
	and (kind == Sfx.SHOT or kind == Sfx.CANNON or kind == Sfx.HULL_MG\
	or kind == Sfx.HULL_HMG)\
	and audio.gunfire.shot(from, at, kind, db):
		stem = ""






	if stem != "" and audio != null and audio.gunfire != null\
	and (kind == Sfx.BLAST or kind == Sfx.BOMB or kind == Sfx.MORTAR or voice != kind
			or kind == Sfx.ROCKET or kind == Sfx.SAM)\
			and audio.gunfire.boom_sound(voice, at, db, boom_cls, boom_size):
		stem = ""


	if audio != null and stem != "" and not quiet:


		if kind == Sfx.BLAST or kind == Sfx.BOMB or kind == Sfx.MORTAR\
		or kind == Sfx.ROCKET or kind == Sfx.SAM:
			audio.play_far(stem, at, 1.0, db)
		else:
			audio.play(stem, at, 1.0, db)


	if rats != null and is_instance_valid(rats):
		rats.heard(at, loud)

	if Net.puppet():
		return




	if not hostile or loud < 0.16:
		return





















	if loud < 1.4:
		var ck: = Vector3i(int(floor(at.x / SOUND_CELL)), 0, 
			int(floor(at.z / SOUND_CELL)))
		var now_ms: = Time.get_ticks_msec()
		var last: int = _sound_seen.get(ck, -99999)
		if now_ms - last < SOUND_COALESCE_MS:
			return
		_sound_seen[ck] = now_ms






	var reach: = SoldierBrain.HEAR_RANGE * loud
	var heard: = {}













	var under: bool = TunnelNet.storey_below(from, at)
	var wall: bool = TunnelNet.wall




	var own: = -9
	if hear_skip_own and from != null and is_instance_valid(from):
		own = from.team
	for s: Soldier in near_coarse(at, reach):
		if s.team == own:
			hear_skipped += 1
			continue
		if s.dead or s.downed or s.brain == null:
			continue
		if wall and s.below != under:
			continue
		var d: = s.global_position.distance_to(at)
		if d > reach:
			continue
		s.brain.hear(from, at, loud, d)
		if from == null or from.team != s.team:
			if d < float(heard.get(s.team, 1000000000.0)):
				heard[s.team] = d


	if map != null and ( not wall or not under):
		for t in heard:
			map.stamp_fire(t, at, 
				clampf(loud * (1.0 - float(heard[t]) / reach), 0.05, 1.0))



















const CBIN: = 40.0
var _cbins: Array[Dictionary] = []





const SOUND_CELL: = 12.0
const SOUND_COALESCE_MS: = 160
var _sound_seen: = {}
var _sound_prune_t: = 8.0






const HULL_CLOSE: = 6.4









func _stamp_grenade_neighbours() -> void :
	if grenades.is_empty() or _bins.is_empty():
		return
	var frame: = Engine.get_physics_frames()
	var r: = Grenade.SUPPRESS_RADIUS + 0.6
	var r2: = r * r
	for g in grenades:
		if g == null or not is_instance_valid(g) or not g.live or not g.lethal:
			continue
		var p: Vector3 = g.global_position
		for s: Soldier in near(p, r):
			if s.global_position.distance_squared_to(p) < r2:
				s.grenade_near_frame = frame


func _stamp_hull_neighbours() -> void :
	if vehicles.is_empty() or _bins.is_empty():
		return
	var frame: = Engine.get_physics_frames()
	var r2: = HULL_CLOSE * HULL_CLOSE
	for v in vehicles:
		if v == null or not is_instance_valid(v):
			continue
		var p: Vector3 = v.global_position
		for s: Soldier in near(p, HULL_CLOSE):
			if s.global_position.distance_squared_to(p) < r2:
				s.hull_close_frame = frame


func _rebuild_neighbours() -> void :
	_bins.clear()
	_ai_active_population = 0
	var nteams: = maxi(cfg.teams, 1)
	if Royale.on:
		nteams = 1
	if _cbins.size() != nteams:
		_cbins.resize(nteams)
		for t in nteams:
			_cbins[t] = {}
	for t in nteams:
		(_cbins[t] as Dictionary).clear()
	for s in soldiers:
		if s.dead:
			continue
		if not s.downed and s.brain != null and is_instance_valid(s.brain):
			_ai_active_population += 1
		var p: = s.global_position
		var k: = Vector2i(int(floor(p.x / BIN)), int(floor(p.z / BIN)))
		if not _bins.has(k):
			_bins[k] = []
		(_bins[k] as Array).append(s)





		var ck: = Vector2i(int(floor(p.x / CBIN)), int(floor(p.z / CBIN)))
		var g: Dictionary = _cbins[clampi(s.team, 0, nteams - 1)]
		if not g.has(ck):
			g[ck] = []
		(g[ck] as Array).append(s)








func enemies_near(team: int, at: Vector3, radius: float) -> Array:
	return _coarse_near(at, radius, team)




func enemies_near_into(team: int, at: Vector3, radius: float, out: Array) -> Array:
	return _coarse_near_into(at, radius, team, out)





func friends_near_into(team: int, at: Vector3, radius: float, out: Array) -> Array:
	out.clear()
	if Royale.on:
		return Royale.friends_in_bins(_cbins, team, at, radius, CBIN, out)
	if team < 0 or team >= _cbins.size():
		return out
	var g: Dictionary = _cbins[team]
	if g.is_empty():
		return out
	var r: = int(ceil(radius / CBIN))
	var cx: = int(floor(at.x / CBIN))
	var cz: = int(floor(at.z / CBIN))
	for dz in range( - r, r + 1):
		for dx in range( - r, r + 1):
			var k: = Vector2i(cx + dx, cz + dz)
			if g.has(k):
				out.append_array(g[k])
	return out





func near_coarse(at: Vector3, radius: float) -> Array:
	return _coarse_near(at, radius, -1)


func _coarse_near(at: Vector3, radius: float, skip_team: int) -> Array:
	var out: Array = []
	return _coarse_near_into(at, radius, skip_team, out)


func _coarse_near_into(at: Vector3, radius: float, skip_team: int, 
		out: Array) -> Array:
	out.clear()
	if Royale.on:
		return Royale.others_in_bins(_cbins, skip_team, at, radius, CBIN, out)
	var r: = int(ceil(radius / CBIN))
	var cx: = int(floor(at.x / CBIN))
	var cz: = int(floor(at.z / CBIN))
	for t in _cbins.size():
		if t == skip_team:
			continue
		var g: Dictionary = _cbins[t]
		if g.is_empty():
			continue
		for dz in range( - r, r + 1):
			for dx in range( - r, r + 1):
				var k: = Vector2i(cx + dx, cz + dz)
				if g.has(k):
					out.append_array(g[k])
	return out




func near(at: Vector3, radius: float) -> Array:



	if _bins.is_empty():
		return soldiers
	var out: Array = []
	var r: = int(ceil(radius / BIN))
	var cx: = int(floor(at.x / BIN))
	var cz: = int(floor(at.z / BIN))
	for dz in range( - r, r + 1):
		for dx in range( - r, r + 1):
			var k: = Vector2i(cx + dx, cz + dz)
			if _bins.has(k):
				out.append_array(_bins[k])
	return out


func _point_seg_distance(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return p.distance_to(a)
	var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)








const NET_HOST_KEYS: Array[int] = [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_F5, KEY_O, 
	KEY_G, KEY_K, KEY_J]


func _unhandled_input(e: InputEvent) -> void :

	if locked and e is InputEventKey and e.pressed and has_node("Expired"):
		get_tree().quit()
		return





	if locked and pause_menu != null and e is InputEventKey and e.pressed\
	and not e.echo and e.keycode == KEY_ESCAPE:
		pause_menu.open()
		get_viewport().set_input_as_handled()
		return





	if hud != null and PanelTuck.enabled and e is InputEventKey and e.pressed\
	and not e.echo and e.physical_keycode == KEY_BACKSLASH:
		hud.call("set_panels_tucked", not bool(hud.get("panels_tucked")))
		get_viewport().set_input_as_handled()
		return



	if _intro_t >= 0.0 and (e is InputEventPanGesture or e is InputEventMagnifyGesture
			or (e is InputEventMouseButton and e.pressed and e.button_index in [
				MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_MIDDLE])
			or (e is InputEventKey and e.pressed and e.keycode in [KEY_Q, KEY_E])):
		_end_intro()









	if e is InputEventKey and e.pressed and not e.echo\
	and e.keycode in [KEY_Q, KEY_E] and not _menu_backdrop:
		_turn_quarter(e.keycode == KEY_Q)
		get_viewport().set_input_as_handled()
		return




	if not locked and e is InputEventKey and e.pressed and not e.echo\
	and not (Net.puppet() and e.keycode in NET_HOST_KEYS):
		match e.keycode:
			KEY_TAB:
				debug_view = not debug_view
				anim_view = false
				_debug_mesh.visible = debug_view
				if not debug_view:
					(_debug_mesh.mesh as ImmediateMesh).clear_surfaces()
				_set_tags_visible(debug_view)
			KEY_I:





				if hud != null:
					hud.text_on = not hud.text_on
			KEY_F2:



				anim_view = not anim_view
				if anim_view:
					debug_view = false
					_debug_mesh.visible = false
					(_debug_mesh.mesh as ImmediateMesh).clear_surfaces()
				_set_tags_visible(anim_view)
			KEY_ESCAPE:
				if menu:
					get_tree().paused = true
					_menu_in_match = true
					menu.open(true)
			KEY_SPACE:
				get_tree().paused = not get_tree().paused
			KEY_ENTER, KEY_KP_ENTER:













				if trench_mode != null and trench_mode.phase == TrenchMode.Phase.BUILD:
					trench_mode.begin_assault()
			KEY_F5:





				round_no += 1
				_spawn_round()
			KEY_APOSTROPHE:


				set_view_below( not view_below)
			KEY_O:


				var step: = -1 if Input.is_key_pressed(KEY_SHIFT) else 1
				_explolab_step(step)
			KEY_G:



				on_explosion(_cam_pivot.position + Vector3.UP * 0.15, 0)
			KEY_K:








				_rehearse_rocket()
			KEY_J:




				on_explosion(_cam_pivot.position, 0, Vector3.UP, 1.3, 
					ExplosionFX.Kind.VEHICLE)








	elif e is InputEventPanGesture:









		_swipe_ms = Time.get_ticks_msec()
		if _pan_takes_camera():
			var p: Vector2 = e.delta
			_pan_vel += Vector3(p.x, 0.0, p.y).rotated(Vector3.UP, deg_to_rad(_cam_yaw))\
			* _cam_zoom * PAN_GESTURE
	elif e is InputEventMagnifyGesture:


		_zoom_to = clampf(_zoom_to / maxf(e.factor, 0.05), ZOOM_MIN, zoom_max())
		_nuke_cam_off()
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN:




			var f: float = e.factor if e.factor > 0.0 else 1.0
			var k: = pow(WHEEL_ZOOM, clampf(f, 0.05, 3.0))
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				k = 1.0 / k
			_zoom_to = clampf(_zoom_to * k, ZOOM_MIN, zoom_max())
			_nuke_cam_off()
		elif e.button_index == MOUSE_BUTTON_MIDDLE:
			_drag = true
	elif e is InputEventMouseButton and not e.pressed:
		if e.button_index == MOUSE_BUTTON_MIDDLE:
			_drag = false
	elif e is InputEventMouseMotion:






		if (_drag or (e.button_mask & MOUSE_BUTTON_MASK_LEFT and e.shift_pressed))\
		and _pan_takes_camera():
			var r: Vector2 = e.relative
			_cam_pivot.position += Vector3( - r.x, 0.0, - r.y)\
			.rotated(Vector3.UP, deg_to_rad(_cam_yaw)) * _cam_zoom * DRAG_SCALE
			_clamp_pivot()










































const STUCK_KEYS: Array[int] = [
	KEY_W, KEY_A, KEY_S, KEY_D, 
	KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, 
	KEY_SHIFT, KEY_CTRL, KEY_META, KEY_ALT, 
]











const MODIFIERS: Array[int] = [KEY_SHIFT, KEY_CTRL, KEY_META, KEY_ALT]


func _input(e: InputEvent) -> void :



	if _noinput and (e is InputEventKey or e is InputEventMouseButton
			or e is InputEventMouseMotion or e is InputEventGesture
			or e is InputEventScreenTouch or e is InputEventScreenDrag):
		get_viewport().set_input_as_handled()
		return



	if e is InputEventKey:
		if _is_fullscreen_chord(e as InputEventKey):
			toggle_fullscreen()
			get_viewport().set_input_as_handled()


		elif e.pressed and not e.echo and (e as InputEventKey).keycode == KEY_F3\
		and perf_overlay != null:
			perf_overlay.toggle()
			get_viewport().set_input_as_handled()
		return
	if not (e is InputEventMouse):
		return
	var m: = e as InputEventMouse



	_mouse_pos = m.position
	_mouse_seen = true
	var real: = [m.shift_pressed, m.ctrl_pressed, m.meta_pressed, m.alt_pressed]
	for i in MODIFIERS.size():
		var k: int = MODIFIERS[i]
		if not real[i] and (Input.is_key_pressed(k) or Input.is_physical_key_pressed(k)):
			var up: = InputEventKey.new()
			up.keycode = k
			up.physical_keycode = k
			up.pressed = false
			Input.parse_input_event(up)


func _notification(what: int) -> void :




	if what == NOTIFICATION_PREDELETE:
		MeleeAnim.release_cache()
		VaultAnim.release_cache()
		SlideAnim.release_cache()
		SmokeCloud.release_warm()

		TerrainProps.release_caches()
		Soldier.release_static_materials()
		SnowCap.release()
		CityCars.release()
		Weather.clear()
		TerrainProps.winter_mats.clear()


		BuildingGen.drop_prewarm()

		HELMET_OFF.drop_jobs()

		BODY_FALL.reset()
		BODY_RIG.reset()

		FIGHT_WARM.wait_out()
		return




	if what == NOTIFICATION_EXIT_TREE or (what == NOTIFICATION_WM_CLOSE_REQUEST and not QUIT_GUARD.on):
		CampaignBuild.wait_out()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT\
	or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT\
	or what == NOTIFICATION_APPLICATION_FOCUS_IN\
	or what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		release_stuck_input()


		_window_focused = what == NOTIFICATION_APPLICATION_FOCUS_IN\
		or what == NOTIFICATION_WM_WINDOW_FOCUS_IN




		if is_inside_tree():
			BackgroundCap.update(_window_focused, get_tree().paused, quality)







	elif what == NOTIFICATION_WM_MOUSE_EXIT:
		_mouse_in_window = false
	elif what == NOTIFICATION_WM_MOUSE_ENTER:
		_mouse_in_window = true




func release_stuck_input() -> void :
	for k in STUCK_KEYS:
		if Input.is_key_pressed(k) or Input.is_physical_key_pressed(k):
			var e: = InputEventKey.new()
			e.keycode = k
			e.physical_keycode = k
			e.pressed = false
			Input.parse_input_event(e)

	_drag = false
	_pan_vel = Vector3.ZERO
	if command != null and is_instance_valid(command):
		command.release_stuck_input()
























const INTRO_HOLD: = 0.45
const INTRO_TIME: = 1.7
const INTRO_ZOOM: = 30.0

var _intro_t: = -1.0
var _intro_from: = Vector3.ZERO
var _intro_to: = Vector3.ZERO
var _intro_zoom_from: = OPEN_ZOOM_MAX
var _nointro: = false




func _begin_intro(fallback: = Vector3.INF) -> void :
	if _nointro or _zoom_set or _pending_at != Vector3.ZERO or _cam_pivot == null:
		return
	if royale != null:
		return
	var sum: = Vector3.ZERO
	var n: = 0
	for s in soldiers:
		if is_instance_valid(s) and s.team == player_team and not s.dead:
			sum += s.global_position
			n += 1
	if n == 0 and fallback == Vector3.INF:
		return
	_intro_to = Vector3(sum.x / float(n), 0.0, sum.z / float(n)) if n > 0\
	else Vector3(fallback.x, 0.0, fallback.z)

	_intro_to = START_BASE.intro_at(self, _intro_to)
	_intro_from = Vector3.ZERO
	_intro_zoom_from = OPEN_ZOOM_MAX * ScreenFill.zoom_cap(get_viewport())
	_cam_pivot.position = _intro_from
	_cam_zoom = _intro_zoom_from
	_zoom_to = _cam_zoom
	_pan_vel = Vector3.ZERO
	_apply_camera()
	_intro_t = 0.0



func _tick_intro(delta: float) -> bool:
	if _intro_t < 0.0:
		return false
	for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		if Input.is_key_pressed(k) and not _noinput:
			_end_intro()
			return false
	_intro_t += delta
	var t: = clampf((_intro_t - INTRO_HOLD) / INTRO_TIME, 0.0, 1.0)
	var kp: = 1.0 - pow(1.0 - clampf(t / 0.55, 0.0, 1.0), 3.0)
	var kz: = smoothstep(0.0, 1.0, t)
	_cam_pivot.position = _intro_from.lerp(_intro_to, kp)
	_cam_zoom = exp(lerpf(log(_intro_zoom_from), log(START_BASE.INTRO_ZOOM if START_BASE.wanted(self) else INTRO_ZOOM), kz))
	_zoom_to = _cam_zoom
	_apply_camera()
	if t >= 1.0:
		_intro_t = -1.0
	return true



func _end_intro() -> void :
	if _intro_t < 0.0:
		return
	_intro_t = -1.0
	_zoom_to = _cam_zoom




























const DISPLAY_PREFS: = "user://display.cfg"

var _nofullscreen: = false

var perf_overlay: PerfOverlay = null

var window_keeper: WindowKeeper = null


func _keeper() -> WindowKeeper:
	if window_keeper == null or not is_instance_valid(window_keeper):
		window_keeper = WindowKeeper.new()
		window_keeper.name = "WindowKeeper"
		add_child(window_keeper)
	return window_keeper


func _apply_display_mode() -> void :
	if _nofullscreen or DisplayServer.get_name() == "headless" or _window_flag_given():
		return
	_keeper().choose(_display_pref_fullscreen(), "boot")





func toggle_fullscreen() -> void :
	if DisplayServer.get_name() == "headless":
		return
	var on: = not _keeper().shown_fullscreen()
	_keeper().choose(on, "toggled")
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, DISPLAY_PREFS)
	prefs.set_value("display", "fullscreen", on)
	prefs.save(DISPLAY_PREFS)
	if tester_menu != null and is_instance_valid(tester_menu):
		tester_menu.set_fullscreen(on)
	if pause_menu != null and is_instance_valid(pause_menu):
		pause_menu.set_fullscreen(on)


func is_fullscreen() -> bool:
	return WindowKeeper.is_full(get_window().mode)



func display_choice() -> bool:
	return _keeper().shown_fullscreen()


func _display_pref_fullscreen() -> bool:
	var prefs: = ConfigFile.new()
	if PlainVar.load_config(prefs, DISPLAY_PREFS) == OK:
		return bool(prefs.get_value("display", "fullscreen", true))
	return true




func _window_flag_given() -> bool:
	for a in OS.get_cmdline_args():
		if a in ["-f", "--fullscreen", "-m", "--maximized", "-w", "--windowed", 
				"--resolution", "--position"]:
			return true
	return false


func _is_fullscreen_chord(k: InputEventKey) -> bool:
	if not k.pressed or k.echo:
		return false


	if k.keycode == KEY_F11 and not k.ctrl_pressed:
		return true
	if (k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER) and k.alt_pressed:
		return true

	return k.keycode == KEY_F and k.ctrl_pressed and k.meta_pressed





const EDGE_PAN_PX: = 4.0

var _mouse_pos: = Vector2.ZERO
var _mouse_seen: = false
var _mouse_in_window: = true
var _window_focused: = true
var _noedgepan: = false


var _edgepan_force: = false










func _edge_pan_dir() -> Vector2:
	if _noedgepan or not _mouse_seen or not _mouse_in_window or not _window_focused:
		return Vector2.ZERO
	if not _edgepan_force and not is_fullscreen():
		return Vector2.ZERO
	if _menu_backdrop or tester_menu != null or (menu != null and menu.visible):
		return Vector2.ZERO
	var size: = get_viewport().get_visible_rect().size
	var d: = Vector2.ZERO


	if _mouse_pos.x <= EDGE_PAN_PX:
		d.x = -1.0
	elif _mouse_pos.x >= size.x - EDGE_PAN_PX:
		d.x = 1.0
	if _mouse_pos.y <= EDGE_PAN_PX:
		d.y = -1.0
	elif _mouse_pos.y >= size.y - EDGE_PAN_PX:
		d.y = 1.0
	return d


static var _pan_focus_guard: bool = not UserArgs.args.has("--oldpantyping")



func _typing_in_field() -> bool:
	if not _pan_focus_guard:
		return false
	var focus: = get_viewport().gui_get_focus_owner()
	return focus is LineEdit or focus is TextEdit


func _pan(delta: float) -> void :
	if _tick_intro(delta):
		return
	var v: = Vector3.ZERO








	if not DevPanel.typing and not RtsPanel.typing\
	and not ChatBox.typing and not PlayLog.typing and not _noinput and not _typing_in_field():
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			v.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			v.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			v.z -= 1.0


		if (Input.is_key_pressed(KEY_S) and not Input.is_key_pressed(KEY_SHIFT))\
		or Input.is_key_pressed(KEY_DOWN):
			v.z += 1.0

	var edge: = _edge_pan_dir()
	v.x += edge.x
	v.z += edge.y

	if _bench_pan_dir != Vector3.ZERO:
		v += _bench_pan_dir




	if camera_following():
		if v == Vector3.ZERO and not _drag\
		and Time.get_ticks_msec() - _swipe_ms > SWIPE_QUIET_MS:
			_follow_armed = true
		elif v != Vector3.ZERO and _follow_armed:
			_follow_target = null
	var following: = _tick_follow_camera(delta)

	if v != Vector3.ZERO or _drag:
		_nuke_cam_off()
	elif not following:
		_tick_nuke_cam(delta)
	if v != Vector3.ZERO and not following:
		_pan_vel += v.normalized().rotated(Vector3.UP, deg_to_rad(_cam_yaw))\
		* _cam_zoom * KEY_PAN * cam_speed * delta

	if following:



		_pan_vel = Vector3.ZERO
	elif _pan_vel.length_squared() > 1e-06:
		_cam_pivot.position += _pan_vel * delta



		_pan_vel *= pow(PAN_DAMP, delta * 60.0)
		if _pan_vel.length_squared() < 0.004:
			_pan_vel = Vector3.ZERO
		_clamp_pivot()

	if absf(_zoom_to - _cam_zoom) > 0.005:





		_cam_zoom = exp(lerpf(log(maxf(_cam_zoom, 0.01)), log(maxf(_zoom_to, 0.01)), 
			1.0 - exp( - ZOOM_EASE * delta)))
		_apply_camera()




func _clamp_pivot() -> void :

	if campaign != null:
		campaign.clamp_pivot(_cam_pivot)
		return
	var lim: = (arena.half if arena != null else 30.0) + 6.0

	if NukeStrike.any_live():
		lim += NUKE_FRAME_ZOOM * NUKE_FRAME_LOW / PITCH_SIN
	_cam_pivot.position.x = clampf(_cam_pivot.position.x, - lim, lim)
	_cam_pivot.position.z = clampf(_cam_pivot.position.z, - lim, lim)
	if Defend.i != null and not cfg.spectator:
		_cam_pivot.position = Defend.i.camera_keep(_cam_pivot.position)




func _draw_debug() -> void :
	var im: ImmediateMesh = _debug_mesh.mesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_LINES)

	for p in cover.points:
		var free: = p.reserved_by == null
		var c: = Color(0.15, 0.85, 0.35, 0.55) if free else Color(1.0, 0.55, 0.1, 0.75)
		if p.kind == CoverPoint.Kind.LOW:
			c = c.lerp(Color(0.2, 0.6, 1.0, c.a), 0.55)
		elif p.kind == CoverPoint.Kind.TRENCH:
			c = c.lerp(Color(1.0, 0.85, 0.2, c.a), 0.65)
		var b: = p.position + Vector3.UP * 0.06
		_line(im, b + Vector3(-0.18, 0, 0), b + Vector3(0.18, 0, 0), c)
		_line(im, b + Vector3(0, 0, -0.18), b + Vector3(0, 0, 0.18), c)
		_line(im, b, b + p.normal * 0.5, c)



		if p.kind != CoverPoint.Kind.LOW:
			_line(im, p.hidden_eye(), p.exposed_eye(), Color(1, 1, 1, 0.3))

	for i in soldiers.size():
		var s: = soldiers[i]


		var lbl: = s.get_node_or_null("Tag") as Label3D
		if s.dead:
			if lbl: lbl.text = ""
			continue
		var br: SoldierBrain = s.brain
		if br == null:
			continue
		if lbl:
			lbl.text = "%s%s\n%s  %d%%%s" % [
				s.cls.tag(), " ≣" if s.is_leader else "", 
				br.state_name(), int(s.hp), "  !" if s.suppression > 0.4 else ""]
			lbl.modulate = TEAM_ACCENT[s.team]
		if br.cp != null:
			_line(im, s.global_position + Vector3.UP * 0.1, 
				br.cp.position + Vector3.UP * 0.1, Color(TEAM_ACCENT[s.team], 0.3))
		if br.has_target():
			var col: = Color(1.0, 0.2, 0.2, 0.65) if br.target_visible()\
			else Color(1.0, 0.85, 0.2, 0.32)
			_line(im, s.eye_position(), br._target_pos + Vector3.UP * 1.2, col)

	im.surface_end()







func _draw_anim_tags() -> void :
	for s in soldiers:
		var lbl: = s.get_node_or_null("Tag") as Label3D
		if lbl == null:
			continue
		if s.dead:
			lbl.text = ""
			continue
		lbl.text = s.anim_debug()
		lbl.modulate = Color(1, 1, 1, 0.92)


func _line(im: ImmediateMesh, a: Vector3, b: Vector3, c: Color) -> void :
	im.surface_set_color(c)
	im.surface_add_vertex(a)
	im.surface_set_color(c)
	im.surface_add_vertex(b)







var _map_seed_flag: = -1

var _no_front: = false



var _no_edge_spawn: = false

var _dig_at: = Vector3.INF
var _dig_dir: = Vector2i.ZERO
var _dig_len: = 6

var _paint_at: = Vector3.INF
var _paint_dir: = Vector2.ZERO
var _paint_len: = 60.0
var _paint_style: = "zig"
var _paint_kind: = "fire"
var _paint_stake: = false
var _paint_at_spawn: = false








func _place_front_defences() -> void :
	if _no_front or arena == null or not arena.is_farmland or trench == null\
	or arena.plan == null or arena.plan.farm == null\
	or arena.plan.farm.works == null:
		return
	var w: FrontWorks = arena.plan.farm.works
	var laid: = [0, 0, 0]





	var drawn: bool = not TrenchNet.FIELD_LINES.old()
	if drawn:
		for pts: PackedVector2Array in w.wire_lines:
			laid[0] += trench.lay_line_checked(pts, TrenchNet.JOB_WIRE, -1)
	else:
		for p in w.wire_pts:
			if trench.place_wire(trench.cell_of(Vector3(p.x, 0.0, p.y))):
				laid[0] += 1
	for p in w.mine_pts:
		if trench.place_mine(trench.cell_of(Vector3(p.x, 0.0, p.y)), -1):
			laid[1] += 1
	if drawn:
		for pts: PackedVector2Array in w.trap_lines:
			laid[2] += trench.lay_line_checked(pts, TrenchNet.JOB_TRAPS, -1)
	else:
		for p in w.trap_pts:
			if trench.place_traps(trench.cell_of(Vector3(p.x, 0.0, p.y))):
				laid[2] += 1


	var nets: = 0



	for ni in w.net_lines.size():
		nets += trench.lay_line_checked(w.net_lines[ni], TrenchNet.JOB_NET, w.net_team(ni))
	trench.rebuild()
	if _log:
		print("[front] %d wire, %d mines, %d tank traps, %d nets laid in front of the belts"
			%[laid[0], laid[1], laid[2], nets])







func _stage_dig_at(p: Vector3) -> void :
	if trench == null:
		return
	var LEN: = maxi(_dig_len, 1)
	var c0: Vector2i = trench.cell_of(p)
	for r in 12:
		for dz in range( - r, r + 1):
			for dx in range( - r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var c: = c0 + Vector2i(dx, dz)
				var dirs: Array = [_dig_dir] if _dig_dir != Vector2i.ZERO else TrenchNet.DIRS
				for d: Vector2i in dirs:
					var ok: = true
					for i in LEN:
						if not trench.can_place(c + d * i):
							ok = false
							break
					if not ok:
						continue
					for i in LEN:
						trench.cells[c + d * i] = true
					trench.rebuild()
					if _log:
						var w: Vector3 = trench.centre_of(c)
						print("[digat] %d bays from %.1f,%.1f along %d,%d"
							%[LEN, w.x, w.z, d.x, d.y])
					return
	if _log:
		print("[digat] nowhere to dig within 12 cells of %.0f,%.0f" % [p.x, p.z])








func _stage_paint_at(p: Vector3) -> void :
	if trench == null or trench.runs == null:
		if _log:
			print("[paintat] no trench field on this map")
		return
	var front: = TrenchBrush.enemy_front(arena, 0)
	var dir: = _paint_dir if _paint_dir.length_squared() > 1e-06\
	else Vector2( - front.y, front.x)
	dir = dir.normalized()
	var side: = Vector2( - dir.y, dir.x)
	var o: = Vector2(p.x, p.z)
	if _paint_at_spawn and not arena.spawns.is_empty():
		var sp: = arena.spawns[0]
		o = Vector2(sp.x, sp.z) + front * 14.0 - dir * (_paint_len * 0.5)
	var raw: = PackedVector2Array()
	var n: = maxi(int(ceil(_paint_len)), 2)
	for i in n + 1:
		var t: = float(i) / float(n)
		raw.append(o + dir * (_paint_len * t) + side * (sin(t * TAU) * _paint_len * 0.08))
	var kind: = TrenchBrush.kind_named(_paint_kind)
	var style: = TrenchBrush.style_named(_paint_style)
	var made: = TrenchBrush.make(raw, style, front, trench.runs)
	var line: PackedVector2Array = made.line
	if line.size() < 2:
		if _log:
			print("[paintat] the stroke came out too short to lay")
		return
	var flags: = TrenchBrush.check_line(made.dense, kind, trench, trench.runs, arena.half, 
		made.snap_a != Vector2.INF, made.snap_b != Vector2.INF)
	var bad: = 0
	for f in flags:
		if f != TrenchBrush.Bad.OK:
			bad += 1
	var id: = trench.plan_stroke(line, kind, front, 0)
	if id != 0 and not _paint_stake:
		trench.dig_stroke_now(id, false)
	if _log:
		var sections: = (trench.strokes[id] as TrenchNet.Stroke).spans.size() if id != 0 else 0
		print("[paintat] %s, %s: %.0f m laid from %.1f,%.1f, %d sections %s, %d of %d points flagged, cut %.1f ms"
			%[FrontWorks.Kind.keys()[kind], FrontWorks.Style.keys()[style], 
				TrenchBrush.length_of(line), o.x, o.y, sections, 
				"staked" if _paint_stake else "dug", bad, flags.size(), trench.last_cut_ms])








func _place_front_round() -> void :
	if _no_front or arena == null or not arena.is_farmland or arena.plan == null\
	or arena.plan.farm == null or arena.plan.farm.works == null:
		return
	var w: FrontWorks = arena.plan.farm.works
	for s: Array in w.nest_sites:
		var p: Vector2 = s[0]
		var f: Vector2 = s[1]
		build_mg_nest(Vector3(p.x, 0.0, p.y), -1, Vector3(f.x, 0.0, f.y))
	var i: = 0
	for s: Array in w.wreck_sites:
		var p: Vector2 = s[0]
		var yaw: float = s[1]
		var v: = Vehicle.new()
		v.name = "Wreck%d" % i
		add_child(v)
		v.setup(self, int(s[2]), 1, Vector3(p.x, 0.0, p.y), Vector3(sin(yaw), 0.0, cos(yaw)))
		vehicles.append(v)
		v.make_wreck()
		i += 1
	_box_wrecks()
	if _log:
		print("[front] %d empty guns, %d wrecks" % [w.nest_sites.size(), i])
