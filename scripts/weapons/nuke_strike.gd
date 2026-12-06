class_name NukeStrike
extends Node3D










































































































const SIZE: = 0.585









const BURST_H: = 90.0 * SIZE


const FIREBALL_R: = 36.0 * SIZE





const CHUTE_T: = 0.7
const CHUTE_SINK: = 7.5
const CHUTE_TAU_H: = 0.55
const CHUTE_TAU_V: = 0.5

const CHUTE_OPEN: = 0.45



const CANOPY_R: = 7.5
const CANOPY_LINES: = 10.0


const SIREN_LEAD: = 15.5



const SIREN_S: = 11.0

const CARRIER_HP: = 3.0

enum Delivery{BOMBER, MISSILE}


const RED_SMOKE: = Color(0.6, 0.07, 0.065)


const MISSILE_FRAME_LEAD: = 7.0

const MISSILE_SCRIPT: = preload("res://scripts/weapons/nuke_missile.gd")


const RELEASE_LATE: = 6.0


const RELEASE_WAIT: = 1.0


const CLOUD_S: = 90.0


















const OPEN_PACE: = 0.5
const FRONT_R0: = 40.0 * SIZE
static var FRONT_C: = 260.0 * SIZE * (1.0 if UserArgs.args.has("--oldnukeopen") else OPEN_PACE)
const FRONT_A: = 80.0 * SIZE
static var FRONT_T0: = 0.3 / (1.0 if UserArgs.args.has("--oldnukeopen") else OPEN_PACE)

const FRONT_END: = 470.0 * SIZE

const SURGE_R0: = 30.0 * SIZE
const SURGE_SPAN: = 330.0 * SIZE
const SURGE_TAU: = 2.4
const SURGE_LIFE: = 18.0

const SURGE_H: = 22.0 * SIZE




const SKIRT_H: = 14.0 * SIZE
const SKIRT_TAIL: = 1.4


const SKIRT_TALL: = 1.3
const SKIRT_TALL_R: = 110.0 * SIZE






const SHELL_STRENGTH: = 1.7






const SHELL_STRENGTH_DARK: = 1.0
const SHELL_CAP_THIN: = 0.7


const SHELL_GLOW_MAX: = 1.0

static var SHELL_GLOW_S: = Vector2(1.2, 3.0) if UserArgs.args.has("--oldnukeopen")\
else Vector2(2.0, 4.6)
const SHELL_SHEET: = Vector2(0.025, 0.065)


const SHELL_GAIN: = 1.9


const SHELL_LOBES: = 0.04
const SKIRT_STRENGTH: = 14.0


const SHELL_GLOW_R: = 100.0 * SIZE




const VAPOUR_R: = 70.0 * SIZE

const KILL_R: = 150.0 * SIZE

const DOWN_R: = 270.0 * SIZE

const STUN_R: = 430.0 * SIZE

const HULL_KILL_R: = 120.0 * SIZE
const HULL_HURT_R: = 230.0 * SIZE





const AIR_KILL_R: = DOWN_R
const AIR_HURT_R: = STUN_R
static var old_air: = UserArgs.args.has("--oldnukeair")


static var crews_on: = not UserArgs.args.has("--oldnukecrews")

const HOUSE_R: = 175.0 * SIZE


const CARVE_R: = 175.0 * SIZE
const CARVE_STEP: = 25.0 * SIZE


const TREE_STEP: = 8.0 * SIZE




const FIELD_LEAD: = 30.0 * SIZE
const FIELD_BAND: = 9.0 * SIZE
const FIELD_AREA: = 3400.0 * SIZE * SIZE
const FIELD_BAND_MIN: = 2.5 * SIZE


const CARVE_POWER: = 80.0

const TREE_R: = 240.0 * SIZE

const FLING: = 3.0



const TOPPLE_POWER: = Vector2(4.2, 2.6)

static var topple_on: = not UserArgs.args.has("--nonuketopple")







const ROCK_PEAK: = Vector2(0.07, 0.012)
const HOUSE_DUST: = 3
const HOUSE_DUST_POINTS: = 3
static var shake_on: = not UserArgs.args.has("--nonukeshake")



const MEN_A_TICK: = 18
const HULLS_A_TICK: = 3
const HOUSES_A_TICK: = 3



const SIREN: = "res://Assets/Audio/nuke/siren.wav"
const BLAST: = "res://Assets/Audio/nuke/blast.wav"
const ROAR: = "res://Assets/Audio/nuke/roar.wav"

const FIREBALL: = preload("res://scripts/fx/nuke_fireball.gd")

const GROUND_WAVE: = preload("res://scripts/fx/nuke_ground_wave.gd")

const FLASH_LAYER: = 60
































const FLASH_FIRST: = 0.035
static var FLASH_ONSET: = 0.0 if UserArgs.args.has("--oldnukeopen") else 0.2
const FLASH_DIP_AT: = 0.075
static var FLASH_DIP: = 0.4 if UserArgs.args.has("--oldnukeopen") else 0.6
const FLASH_SECOND: = 0.2
static var FLASH_HOLD: = 0.3 if UserArgs.args.has("--oldnukeopen") else 0.5
static var FLASH_FALL: = 0.16 if UserArgs.args.has("--oldnukeopen") else 0.25
const FLASH_TAIL: = 0.07
static var FLASH_TAIL_TAU: = 0.9 if UserArgs.args.has("--oldnukeopen") else 1.4
static var FLASH_GONE: = 3.2 if UserArgs.args.has("--oldnukeopen") else 4.5
static var FLASH_EDGE: = 1.0 if UserArgs.args.has("--oldnukeopen") else 0.75
const FLASH_BLUE: = Color(0.88, 0.93, 1.0)
const FLASH_WHITE: = Color(1.0, 0.99, 0.96)
const FLASH_WARM: = Color(1.0, 0.84, 0.6)





const GLARE_UP: = 1.0
static var GLARE_IN: = 0.03 if UserArgs.args.has("--oldnukeopen") else 0.2
static var GLARE_LET: = Vector2(0.2, 0.35) if UserArgs.args.has("--oldnukeopen")\
else Vector2(0.5, 1.2)
const GLARE_DIM: = 0.3
static var GLARE_TAU: = 1.3 if UserArgs.args.has("--oldnukeopen") else 1.8
static var GLARE_GONE: = 7.0 if UserArgs.args.has("--oldnukeopen") else 8.5
const BLOOM_ADD: = 1.4
static var BLOOM_TAU: = 1.6 if UserArgs.args.has("--oldnukeopen") else 2.6


static var GLARE_WARM: = Vector2(0.3, 3.0) if UserArgs.args.has("--oldnukeopen")\
else Vector2(0.5, 3.6)











static var GLARE_R0: = 0.42 if UserArgs.args.has("--oldnukeopen") else 0.5




static var GLARE_FLAT: = 0.35 if UserArgs.args.has("--oldnukeopen") else 0.0
const GLARE_R1: = 0.06
static var GLARE_BALL: = 0.0 if UserArgs.args.has("--oldnukeopen") else 2.5
static var GLARE_SHRINK: = 1.1 if UserArgs.args.has("--oldnukeopen") else 1.4
static var GLARE_FALL: = 0.45 if UserArgs.args.has("--oldnukeopen") else 0.7
static var HALO_SCREEN: = 0.2 if UserArgs.args.has("--oldnukeopen") else 0.22
static var HALO_SCREEN_TAU: = 0.8 if UserArgs.args.has("--oldnukeopen") else 1.4
static var glare_ring_on: = not UserArgs.args.has("--nonukeglarering")









const SPOT_ANGLE: = 80.0
const SPOT_CRACK: = 34.0
static var SPOT_CRACK_TAU: = 0.7 if UserArgs.args.has("--oldnukeopen") else 1.2
const SPOT_GLOW: = 5.0
static var SPOT_SHADOW_S: = 2.6 if UserArgs.args.has("--oldnukeopen") else 3.6
static var SPOT_GONE: = 3.4 if UserArgs.args.has("--oldnukeopen") else 4.6

static var SPOT_WARM: = Vector2(0.25, 2.4) if UserArgs.args.has("--oldnukeopen")\
else Vector2(0.45, 3.4)
const SPOT_WHITE: = Color(1.0, 0.97, 0.92)
const SPOT_GOLD: = Color(1.0, 0.84, 0.6)
static var shadows_on: = not UserArgs.args.has("--nonukeshadows")




const LIGHT_RANGE: = 620.0 * SIZE
const LIGHT_CRACK: = 24.0




static var LIGHT_CRACK_TAU: = 0.45 if UserArgs.args.has("--oldnukeopen") else 0.9
static var LIGHT_IN: = 0.03 if UserArgs.args.has("--oldnukeopen") else 0.2
const LIGHT_CRACK_SHARED: = 0.35

const LIGHT_GLOW: = 4.0
const LIGHT_GLOW_T: = 6.5


const SURGE_DUST: = Color(0.58, 0.53, 0.47)









const RUMBLE_SIREN: = 0.04
const RUMBLE_FALL: = 0.08
const RUMBLE_HIT: = 0.22

const RUMBLE_TAIL: = 0.025
const RUMBLE_TAIL_TAU: = 10.0



const KICK_SHARE: = 0.006
const KICK_M: = 1.49


static var shake_k: = _arg_float("--nukeshake=", 1.0)

static var enabled: = not UserArgs.args.has("--nonuke")






static var shown: = UserArgs.args.has("--nuke")


static func offered() -> bool:
	return enabled and shown


static var wave_on: = not UserArgs.args.has("--nonukewave")
static var flash_on: = not UserArgs.args.has("--nonukeflash")
static var surge_on: = not UserArgs.args.has("--nonukesurge")
static var shell_on: = not UserArgs.args.has("--nonukeshell")
static var skirt_on: = not UserArgs.args.has("--nonukeskirt")
static var glare_on: = not UserArgs.args.has("--nonukeglare")
static var ball_on: = not UserArgs.args.has("--nonukeball")


static var wide_on: = not UserArgs.args.has("--nonukewoods")



static var open_new: = not UserArgs.args.has("--oldnukeopen")











const TAKE_IN: = 1.6
const TAKE_FULL: = 5.0
const TAKE_SHOW: = Vector2(1.6, 2.6)

static var live: Array = []


static func _arg_float(prefix: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(prefix):
			return float(a.substr(prefix.length()))
	return fallback

var game: Node = null
var team: = 0


var gz: = Vector3.ZERO
var seed_v: = 1


var authority: = true

var t: = 0.0
var burst: = false
var done: = false

var aborted: = false


var front: = 0.0

var heading: = Vector3.FORWARD

var t_release: = SIREN_S
var t_burst: = SIREN_S + 6.0


var released_at: = -1.0
var rel_from: = Vector3.ZERO
var rel_vel: = Vector3.ZERO



var bomber: Bomber = null
var _carried: = false


var delivery: = Delivery.BOMBER
var launch_from: = Vector3.INF
var _missile: Node3D = null
var _red: Node3D = null


var men_hit: = 0
var men_killed: = 0
var men_toppled: = 0



var shake_peak: = 0.0
var hulls_hit: = 0
var houses_hit: = 0
var rings: = 0

var _siren: AudioStreamPlayer = null
var _blast_snd: AudioStreamPlayer = null
var _roar: AudioStreamPlayer = null
var _siren_started: = false
var _boomed: = false
var _boom_t: = -1.0
var _weapon: Node3D = null
var _canopy: Node3D = null
var _flash_layer: CanvasLayer = null
var _flash: ColorRect = null
var _flash_mat: ShaderMaterial = null
var _light: OmniLight3D = null
var _spot: SpotLight3D = null
var _ground_wave = null
var _ball = null
var _clouds: ShockCloudFX = null
var _shell_i: = -1
var _skirt_i: = -1
var _surge_i: = -1
var _plate: = -1
var _cloud_s: = CLOUD_S
var _prefetched: Array = []

var _men: Array = []
var _hulls: Array = []
var _houses: Array = []
var _ring_r: = 0.0
var _wave_frame: = -1
var _framed: = false
var _tree_r: = 0.0
var _field_r: = 0.0
var _wave_told: = false
var _abort_t: = -1.0

var _woods_n: = 0
var _woods_k: = 0


var _rocking: Array = []
var _dusting: Array = []
var hulls_rocked: = 0
var houses_dusted: = 0






static func shock_radius(tau: float) -> float:
	if tau <= 0.0:
		return 0.0
	return FRONT_R0 + FRONT_C * tau + FRONT_A * (1.0 - exp( - tau / FRONT_T0))





static func shock_time(rs: float) -> float:
	if rs <= FRONT_R0:
		return 0.0
	var tau: = (rs - FRONT_R0) / (FRONT_C + FRONT_A / FRONT_T0 * 0.5)
	for _i in 6:
		var f: = shock_radius(tau) - rs
		var df: = FRONT_C + FRONT_A / FRONT_T0 * exp( - tau / FRONT_T0)
		tau = maxf(tau - f / df, 0.0)
	return tau






static func front_radius(tau: float) -> float:
	var rs: = shock_radius(tau)
	return sqrt(maxf(rs * rs - BURST_H * BURST_H, 0.0))



static func front_time(r: float) -> float:
	return shock_time(sqrt(maxf(r, 0.0) * maxf(r, 0.0) + BURST_H * BURST_H))


static func surge_radius(tau: float) -> float:
	return SURGE_R0 + SURGE_SPAN * (1.0 - exp( - maxf(tau, 0.0) / SURGE_TAU))




static func flash_at(tau: float) -> float:
	if tau < 0.0:
		return 0.0
	if tau < FLASH_FIRST:
		return tau / FLASH_FIRST
	if tau < FLASH_DIP_AT:
		return lerpf(1.0, FLASH_DIP, smoothstep(FLASH_FIRST, FLASH_DIP_AT, tau))
	if tau < FLASH_SECOND:
		return lerpf(FLASH_DIP, 1.0, smoothstep(FLASH_DIP_AT, FLASH_SECOND, tau))
	if tau < FLASH_HOLD:
		return 1.0
	var f: = tau - FLASH_HOLD
	return minf(exp( - f / FLASH_FALL) + FLASH_TAIL * exp( - f / FLASH_TAIL_TAU), 1.0)\
	* (1.0 - smoothstep(FLASH_GONE * 0.6, FLASH_GONE, tau))





static func glare_at(tau: float) -> float:
	if tau < 0.0:
		return 0.0
	var let: = smoothstep(GLARE_LET.x, GLARE_LET.y, tau)
	var up: = GLARE_UP * smoothstep(0.0, GLARE_IN, tau) * (1.0 - let)
	var dim: = - GLARE_DIM * let * exp( - maxf(tau - FLASH_HOLD, 0.0) / GLARE_TAU)
	return (up + dim) * (1.0 - smoothstep(GLARE_GONE * 0.6, GLARE_GONE, tau))



static func bloom_at(tau: float) -> float:
	if tau < 0.0:
		return 0.0
	return BLOOM_ADD * smoothstep(0.0, maxf(GLARE_IN, 0.05), tau) * exp( - tau / BLOOM_TAU)\
	* (1.0 - smoothstep(GLARE_GONE * 0.6, GLARE_GONE, tau))







static func take_tau(tau: float) -> float:
	if not open_new:
		return maxf(tau, 0.0)
	if tau <= TAKE_IN:
		return 0.0
	var span: = TAKE_FULL - TAKE_IN
	if tau >= TAKE_FULL:
		return span * 0.5 + (tau - TAKE_FULL)
	var x: = (tau - TAKE_IN) / span
	return span * (x * x * x - 0.5 * x * x * x * x)



static func take_lag() -> float:
	return TAKE_IN + (TAKE_FULL - TAKE_IN) * 0.5 if open_new else 0.0



static func take_show(tau: float) -> float:
	return smoothstep(TAKE_SHOW.x, TAKE_SHOW.y, tau) if open_new else 1.0








static func fall_at(s: float, from: Vector3, v: Vector3) -> Vector3:
	var g: = AirBomb.GRAVITY
	var vh: = Vector3(v.x, 0.0, v.z)
	if s <= CHUTE_T:
		return from + vh * s + Vector3.UP * (v.y * s - 0.5 * g * s * s)
	var u: = s - CHUTE_T
	var ph: = from + vh * CHUTE_T + vh * (CHUTE_TAU_H * (1.0 - exp( - u / CHUTE_TAU_H)))
	var vyc: = v.y - g * CHUTE_T
	var yc: = from.y + v.y * CHUTE_T - 0.5 * g * CHUTE_T * CHUTE_T
	var y: = yc - CHUTE_SINK * u + (vyc + CHUTE_SINK) * CHUTE_TAU_V * (1.0 - exp( - u / CHUTE_TAU_V))
	return Vector3(ph.x, y, ph.z)




static func fall_time(from: Vector3, v: Vector3, burst_y: float) -> float:
	if from.y <= burst_y:
		return 0.0
	var lo: = 0.0
	var hi: = 2.0
	while fall_at(hi, from, v).y > burst_y and hi < 240.0:
		hi *= 2.0
	for _i in 40:
		var mid: = (lo + hi) * 0.5
		if fall_at(mid, from, v).y > burst_y:
			lo = mid
		else:
			hi = mid
	return hi





func release_lead(drop_h: float) -> float:
	var v: = Vector3(Bomber.SPEED, 0.0, 0.0)
	var from: = Vector3(0.0, drop_h, 0.0)
	return fall_at(fall_time(from, v, gz.y + BURST_H), from, v).x



static func any_live() -> bool:
	for s in live:
		if is_instance_valid(s) and not (s as NukeStrike).done:
			return true
	return false



static func current() -> NukeStrike:
	for s in live:
		if is_instance_valid(s) and not (s as NukeStrike).done:
			return s as NukeStrike
	return null









func setup(g: Node, in_team: int, at: Vector3, s: int, elapsed: = 0.0, auth: = true, 
		way: = Vector3.ZERO, plan: Array = []) -> void :
	game = g
	team = in_team
	seed_v = s
	authority = auth
	t = maxf(elapsed, 0.0)
	gz = Vector3(at.x, _deck(at), at.z)
	heading = Vector3(way.x, 0.0, way.z)
	if heading.length_squared() > 0.01:
		heading = heading.normalized()
	elif game != null and game.has_method("view_up"):
		var up: Vector3 = game.view_up()
		heading = Vector3(up.x, 0.0, up.z).normalized() if Vector2(up.x, up.z).length() > 0.1\
		else Vector3.FORWARD
	else:
		heading = Vector3.FORWARD
	if plan.size() >= 3:
		t_release = float(plan[0])
		rel_from = plan[1]
		rel_vel = plan[2]
		t_burst = t_release + _flight(rel_from, rel_vel)
		if plan.size() >= 4 and float(plan[3]) >= 0.0:
			released_at = float(plan[3])
	name = "Nuke%d" % (s % 1000)




func _flight(from: Vector3, v: Vector3) -> float:
	if delivery == Delivery.MISSILE:
		return MISSILE_SCRIPT.flight_time(launch_from)
	return fall_time(from, v, gz.y + BURST_H)


func _deck(at: Vector3) -> float:
	if game == null or not game.is_inside_tree():
		return at.y
	var q: = PhysicsRayQueryParameters3D.create(Vector3(at.x, 400.0, at.z), 
		Vector3(at.x, -60.0, at.z), Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = (game as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


	if hit.is_empty() or float((hit.position as Vector3).y) > 3.0:
		return 0.0
	return float((hit.position as Vector3).y)


func _ready() -> void :
	live.append(self)
	_build_sound()
	_build_flash()
	if game != null and game.get("_explosions") != null:
		_prefetched = game._explosions.prefetch_nuke()

	_prefetched.append_array(GROUND_WAVE.prefetch(ExplosionFX.plate_style))


	var woods = _tree_fx()
	if wide_on and woods != null and woods.has_method("prepare_wide"):
		woods.prepare_wide()
	if authority:
		_launch()


	if delivery == Delivery.MISSILE:
		_missile = MISSILE_SCRIPT.new()
		_missile.setup(game, self, launch_from, gz, BURST_H)
		add_child(_missile)
		_red_smoke()
	if game != null and game.get("_log"):
		print("[nuke] called at (%.0f, %.1f, %.0f) team %d seed %d, heading (%.2f, %.2f), %s, release %.1f s, burst %.1f s%s" % [
			gz.x, gz.y, gz.z, team, seed_v, heading.x, heading.z, 
			("by %s" % bomber.name if _carried else ("by missile from (%.0f, %.0f)" % [launch_from.x, 
				launch_from.z] if delivery == Delivery.MISSILE and launch_from != Vector3.INF
				else ("by missile from beyond the map" if delivery == Delivery.MISSILE else "no aircraft"))), 
			t_release, t_burst, "" if authority else " (the host's, replayed)"])


func _exit_tree() -> void :
	live.erase(self)
	if game != null and is_instance_valid(game):
		if game.has_method("nuke_rumble"):
			game.nuke_rumble(0.0, self)
		if game.has_method("nuke_glare"):
			game.nuke_glare(0.0, 0.0, 0.0, self)

	if not _prefetched.is_empty() and game != null and is_instance_valid(game)\
	and game.get("_explosions") != null:
		game._explosions.release_nuke(_prefetched)
		_prefetched.clear()





func _launch() -> void :

	if delivery == Delivery.MISSILE:
		t_release = t
		rel_from = launch_from
		rel_vel = Vector3.ZERO
		released_at = t
		t_burst = t + _flight(rel_from, rel_vel)
		return
	var drop_h: = Bomber.ALT
	if Bomber.enabled and game != null and game.has_method("spawn_bomber")\
	and game.get("arena") != null:
		var b = game.spawn_bomber(team, gz, gz + heading * 100.0, seed_v % 100000, self)
		if b != null and is_instance_valid(b):
			bomber = b
			_carried = true
			b.hp = Bomber.HP * CARRIER_HP
			b.hp_max = b.hp
			if b.has_signal("shot_down"):
				b.shot_down.connect(_on_carrier_down)
			if b._drop != null:
				drop_h = Bomber.ALT + float(b._drop.position.y)
			var back: = float(b._releases[0]) if not b._releases.is_empty() else 0.0
			t_release = t + back / Bomber.SPEED
	if not _carried:
		t_release = t + SIREN_S
	var lead: = release_lead(drop_h)
	rel_from = Vector3(gz.x, drop_h, gz.z) - heading * lead
	rel_vel = heading * Bomber.SPEED
	t_burst = t_release + fall_time(rel_from, rel_vel, gz.y + BURST_H)



func plan() -> Array:
	return [t_release, rel_from, rel_vel, released_at]


func _process(delta: float) -> void :
	if done:
		return
	var tp: int = game._prof_begin() if game != null else 0
	t += delta
	if aborted:
		_tick_abort()
	elif not burst:
		_before(delta)
		if released_at >= 0.0 and t >= t_burst:
			_go_off()
	else:
		_after(delta)
	if game != null:
		game._prof_end(&"nuke_fx", tp)


func _physics_process(_delta: float) -> void :
	if not burst or done or not wave_on:
		return



	var f: = Engine.get_process_frames()
	if f == _wave_frame:
		return
	_wave_frame = f
	if authority:
		_wave()
	else:
		_doom_houses()






func jump(to: float) -> void :
	if to >= t_release and released_at < 0.0:
		_let_go(t_release, rel_from, rel_vel)
	t = to






func _siren_at() -> float:
	return maxf(t_burst - SIREN_LEAD, 0.0)


func _before(_delta: float) -> void :
	if not _siren_started and _siren != null and t >= _siren_at():
		_siren_started = true
		_siren.play(clampf(t - _siren_at(), 0.0, 15.0))

	var fall_k: = 0.0
	if released_at >= 0.0:
		fall_k = clampf((t - released_at) / maxf(t_burst - released_at, 0.1), 0.0, 1.0)
	_rumble(lerpf(RUMBLE_SIREN * smoothstep(0.0, 2.5, t), RUMBLE_FALL, fall_k * fall_k))
	if released_at < 0.0:
		_await_release()
		return


	if delivery == Delivery.MISSILE:
		if not _framed and t >= t_burst - MISSILE_FRAME_LEAD:
			_framed = true
			if game != null and game.has_method("nuke_frame"):
				game.nuke_frame(gz)
		return
	_draw_fall()


	if not _framed:
		_framed = true
		if game != null and game.has_method("nuke_frame"):
			game.nuke_frame(gz)





func _await_release() -> void :
	if authority:
		if _carried:
			var gone: bool = not is_instance_valid(bomber) or not bomber.live\
			or int(bomber.state) >= Bomber.State.GONE
			if gone or t > t_release + RELEASE_LATE:
				abort("its aircraft never reached the release point")
		elif t >= t_release:
			_let_go(t_release, rel_from, rel_vel)
	elif t > t_release + RELEASE_WAIT:
		_let_go(t_release, rel_from, rel_vel)





func released(_b: Node, from: Vector3, v: Vector3) -> void :
	if released_at >= 0.0 or aborted or burst or done:
		return
	_let_go(t, from, v)
	if authority and game != null and game.get("net_game") != null\
	and Net.tells() and game.net_game.nuke != null:
		game.net_game.nuke.ev_release(self)



func net_release(at_t: float, from: Vector3, v: Vector3) -> void :
	if burst or aborted:
		return
	released_at = -1.0
	_let_go(at_t, from, v)


func _let_go(at_t: float, from: Vector3, v: Vector3) -> void :
	released_at = at_t
	rel_from = from
	rel_vel = v
	t_burst = at_t + _flight(from, v)
	if game != null and game.get("_log"):
		print("[nuke] released at %.2f s from (%.0f, %.0f, %.0f): bursts at %.2f s, %.0f m up" % [
			at_t, from.x, from.y, from.z, t_burst, BURST_H])



func _weapon_at(at_t: float) -> Vector3:
	if delivery == Delivery.MISSILE and _missile != null and is_instance_valid(_missile):
		return _missile.at(maxf(at_t - released_at, 0.0))
	return fall_at(maxf(at_t - released_at, 0.0), rel_from, rel_vel)






func _flat(p: Vector3, cam: Camera3D) -> Vector3:
	if cam == null:
		return p
	var back: = cam.global_transform.basis.z.normalized()
	return p - back * (p - gz).dot(back)


func _draw_fall() -> void :
	var cam: Camera3D = get_viewport().get_camera_3d()
	if _weapon == null:
		_build_weapon()
	var s: = maxf(t - released_at, 0.0)
	var p: = fall_at(s, rel_from, rel_vel)
	var vel: = (fall_at(s + 0.02, rel_from, rel_vel) - p) / 0.02
	_weapon.global_position = _flat(p, cam)


	var dir: = vel.normalized() if vel.length() > 0.1 else Vector3.DOWN
	var swing: = sin(s * 1.7 + float(seed_v % 7)) * 0.07 * smoothstep(CHUTE_T, CHUTE_T + 1.5, s)
	dir = (dir + heading * swing).normalized()
	var up_hint: = Vector3.UP if absf(dir.y) < 0.98 else heading
	_weapon.look_at(_weapon.global_position + dir, up_hint)

	if _canopy != null:
		var o: = clampf((s - CHUTE_T) / CHUTE_OPEN, 0.0, 1.0)
		_canopy.visible = s >= CHUTE_T * 0.8
		var round_k: = smoothstep(0.0, 1.0, o)

		round_k *= 1.0 + 0.08 * sin(clampf(o, 0.0, 1.0) * PI) * (1.0 - o)
		var across: = lerpf(0.12, 1.0, round_k)
		var along: = lerpf(1.8, 1.0, round_k)
		_canopy.scale = Vector3(across, across, along)







func _on_carrier_down(_b: Node) -> void :
	if released_at >= 0.0 or burst:
		return
	abort("its aircraft was shot down")




func abort(why: String) -> void :
	if aborted or burst or done:
		return
	aborted = true
	_abort_t = t
	if _weapon != null:
		_weapon.queue_free()
		_weapon = null
		_canopy = null
	if _siren != null and _siren.playing:
		var tw: = create_tween()
		tw.tween_property(_siren, "volume_db", -60.0, 2.5)
		tw.tween_callback(_siren.stop)
	_rumble(0.0)
	if authority and game != null and game.get("net_game") != null\
	and Net.tells() and game.net_game.nuke != null:
		game.net_game.nuke.ev_abort(self)
	if game != null and game.get("_log"):
		print("[nuke] called off at %.1f s: %s" % [t, why])


func _tick_abort() -> void :
	if t - _abort_t > 3.0:
		done = true
		_rumble(0.0)
		queue_free()





func _red_smoke() -> void :
	if game == null or not game.is_inside_tree():
		return


	for k in 2:
		var off: = Vector3(3.2, 0.0, -2.1) if k == 1 else Vector3.ZERO
		var c: = SmokeCloud.new()
		game.add_child(c)
		c.ignite(Vector3(gz.x + off.x, gz.y, gz.z + off.z), team, -1, false)
		c.tint(RED_SMOKE)
		if game.has_method("register_smoke"):
			game.register_smoke(c)
		_red = c




func _go_off() -> void :
	burst = true


	var p: = _weapon_at(t_burst)
	gz = Vector3(p.x, gz.y, p.z)
	if _siren != null and _siren.playing:
		var tw: = create_tween()
		tw.tween_property(_siren, "volume_db", -60.0, 0.12)
		tw.tween_callback(_siren.stop)
	if _weapon != null:
		_weapon.queue_free()
		_weapon = null
		_canopy = null
	var tau: = t - t_burst

	_tick_flash(tau)
	_build_spot()
	_build_light()
	_build_ball()
	_build_ground_wave()
	var fx = game.get("_explosions") if game != null else null
	if fx != null:



		_plate = fx.nuke_plate(gz, gz.y, ExplosionFX.NUKE_BALL_LEAD + take_tau(tau))
		_tick_take(tau)
		var d: float = fx.nuke_duration()
		if d > 1.0:
			_cloud_s = d - ExplosionFX.NUKE_BALL_LEAD + take_lag()
	_build_clouds()
	_shake_trees()
	_gather_shaken()
	if game != null and game.has_method("nuke_burst"):
		game.nuke_burst(self)

	if wave_on:
		_gather()
	if game != null and game.get("_log"):
		print("[nuke] burst at (%.0f, %.1f, %.0f), %.0f m up: plate %d, shell %d, skirt %d, surge %d, cloud %.0f s, %d men %d hulls %d houses in reach" % [
			gz.x, gz.y, gz.z, BURST_H, _plate, _shell_i, _skirt_i, _surge_i, _cloud_s, 
			_men.size(), _hulls.size(), _houses.size()])


func _after(delta: float) -> void :
	var tau: = t - t_burst
	front = front_radius(tau)
	_stamp_field(tau)
	_tick_flash(tau)
	_tick_ball(tau)
	_tick_take(tau)
	_tick_spot(tau)
	_tick_light(tau)
	_tick_clouds(tau, delta)


	_tick_woods(front)
	_tick_shaken(front)
	if _ground_wave != null and is_instance_valid(_ground_wave):
		_ground_wave.set_view()


	var focus: Vector3 = game.camera_focus() if game != null and game.has_method("camera_focus")\
	else gz
	var dist: = Vector2(focus.x - gz.x, focus.z - gz.z).length()
	var arrive: = front_time(dist) if dist <= FRONT_END else front_time(FRONT_END)\
	+ (dist - FRONT_END) / (340.0 * SIZE)
	if not _boomed and tau >= arrive:
		_boomed = true
		_boom_t = tau
		if _blast_snd != null:

			_blast_snd.volume_db = lerpf(-1.0, -10.0, clampf(dist / (700.0 * SIZE), 0.0, 1.0))
			_blast_snd.play()
		if game != null and game.has_method("kick_camera"):


			var cam: Camera3D = game.view_camera() if game.has_method("view_camera") else null
			var view: = cam.size if cam != null and cam.projection == Camera3D.PROJECTION_ORTHOGONAL\
			else 120.0
			var share: = KICK_SHARE * shake_k * lerpf(1.0, 0.45, clampf(dist / (500.0 * SIZE), 0.0, 1.0))
			game.kick_camera(focus, share * view / KICK_M)
			shake_peak = maxf(shake_peak, share)
	if _roar != null and not _roar.playing and tau >= 2.5:
		_roar.volume_db = -24.0
		_roar.play()
		var tw: = create_tween()
		tw.tween_property(_roar, "volume_db", -9.0, 3.0)
	if _roar != null and _roar.playing and tau > _cloud_s * 0.55:
		_roar.volume_db = lerpf(-9.0, -45.0, clampf((tau - _cloud_s * 0.55) / (_cloud_s * 0.4), 0.0, 1.0))

	var r: = 0.0
	if _boomed:
		var since: = tau - _boom_t
		r = RUMBLE_HIT * exp( - since / 1.5) + RUMBLE_TAIL * exp( - since / RUMBLE_TAIL_TAU)
	_rumble(r)
	if tau >= _cloud_s + 2.0:
		_finish()


func _finish() -> void :
	done = true
	_rumble(0.0)
	if game != null and game.has_method("nuke_glare"):
		game.nuke_glare(0.0, 0.0, 0.0, self)
	if _clouds != null:
		_clouds.clear()
	if game != null and game.get("_explosions") != null:
		game._explosions.release_nuke(_prefetched)
	_prefetched.clear()
	if game != null and game.get("_log"):
		print("[nuke] done: %d men hit (%d killed, %d knocked over), %d hulls, %d houses, %d rings" % [
			men_hit, men_killed, men_toppled, hulls_hit, houses_hit, rings])
	queue_free()


func _rumble(level: float) -> void :

	shake_peak = maxf(shake_peak, level * shake_k * 0.02)
	if game != null and game.has_method("nuke_rumble"):
		game.nuke_rumble(level * shake_k, self)








func _gather() -> void :
	_men.clear()
	_hulls.clear()
	_houses.clear()
	var soldiers: Array = game.get("soldiers") if game != null else []
	for s: Soldier in soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var d: = Vector2(s.global_position.x - gz.x, s.global_position.z - gz.z).length()
		if d <= STUN_R:
			_men.append([d, s])
	var vehicles: Array = game.get("vehicles") if game != null else []
	for v: Vehicle in vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		var d: = Vector2(v.global_position.x - gz.x, v.global_position.z - gz.z).length()
		if d <= (AIR_HURT_R if v.heli != null and not old_air else HULL_HURT_R):
			_hulls.append([d, v])
	var arena = game.get("arena") if game != null else null
	if arena != null:
		for i in arena.buildings.size():
			var b = arena.buildings[i]
			if b == null:
				continue


			var r: Rect2 = b.rect
			var dx: = maxf(absf(gz.x - r.get_center().x) - r.size.x * 0.5, 0.0)
			var dz: = maxf(absf(gz.z - r.get_center().y) - r.size.y * 0.5, 0.0)
			var d: = sqrt(dx * dx + dz * dz)
			if d <= HOUSE_R:
				_houses.append([d, i])
	var near_first: = func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0])
	_men.sort_custom(near_first)
	_hulls.sort_custom(near_first)
	_houses.sort_custom(near_first)
	_ring_r = 0.0


func _wave() -> void :
	var tau: = t - t_burst
	var r: = front_radius(tau)
	var n: = 0
	var tp: int = game._prof_begin()
	while not _men.is_empty() and float(_men[0][0]) <= r and n < MEN_A_TICK:
		var e: Array = _men.pop_front()
		_hit_man(e[1], float(e[0]))
		n += 1
	n = 0
	while not _hulls.is_empty() and float(_hulls[0][0]) <= r and n < HULLS_A_TICK:
		var e: Array = _hulls.pop_front()
		_hit_hull(e[1], float(e[0]))
		n += 1
	game._prof_end(&"nuke_men", tp)
	tp = game._prof_begin()
	n = 0
	while not _houses.is_empty() and float(_houses[0][0]) <= r and n < HOUSES_A_TICK:
		var e: Array = _houses.pop_front()
		_hit_house(int(e[1]), float(e[0]))
		n += 1
	game._prof_end(&"nuke_houses", tp)


	if _ring_r < CARVE_R and r >= _ring_r + CARVE_STEP:
		_ring_r = minf(_ring_r + CARVE_STEP, CARVE_R)
		if game != null and game.has_method("nuke_ring"):
			game.nuke_ring(gz + Vector3.UP * minf(BURST_H, 6.0 * SIZE), _ring_r, CARVE_POWER, false)
			rings += 1

	var tree_end: = TREE_R / TerrainProps.TREE_BLAST
	if _tree_r < tree_end and r * 1.0 / TerrainProps.TREE_BLAST >= _tree_r + TREE_STEP:
		_tree_r = minf(_tree_r + TREE_STEP, tree_end)
		if game != null and game.has_method("nuke_trees"):
			game.nuke_trees(gz + Vector3.UP * minf(BURST_H, 6.0 * SIZE), _tree_r)
			rings += 1
	if not _wave_told and _men.is_empty() and _hulls.is_empty() and _houses.is_empty()\
	and _ring_r >= CARVE_R - 0.01 and _tree_r >= tree_end - 0.01:
		_wave_told = true
		if game != null and game.get("_log"):
			print("[nuke] wave done at %.2f s, front %.0f m: %d men hit (%d killed, %d knocked over), %d hulls, %d houses, %d rings" % [
				tau, r, men_hit, men_killed, men_toppled, hulls_hit, houses_hit, rings])





func _stamp_field(tau: float) -> void :
	if _field_r >= CARVE_R or game == null or not game.has_method("nuke_field"):
		return
	var want: = minf(front_radius(tau) + FIELD_LEAD, CARVE_R)
	if want <= _field_r:
		return
	var band: = clampf(FIELD_AREA / (TAU * maxf(_field_r, 1.0)), FIELD_BAND_MIN, FIELD_BAND)
	var r1: = minf(want, _field_r + band)
	var burst_at: = tau
	game.nuke_field(gz, _field_r, r1, func(d: float) -> float:
		return front_time(d) - burst_at)
	_field_r = r1


func _hit_man(s: Soldier, d: float) -> void :
	if not is_instance_valid(s) or s.dead:
		return


	if s.below:
		s.add_suppression(0.6)
		return
	men_hit += 1

	if s.stowed():
		return
	var shelter: = 0.0
	var trench = game.get("trench") if game != null else null
	if trench != null and d > VAPOUR_R:
		shelter = trench.blast_shelter(gz, s.global_position)
	var k: = 1.0 - smoothstep(KILL_R, DOWN_R, d)
	var lethal: = d <= VAPOUR_R or (d <= KILL_R and shelter < 0.5)
	var dmg: = 0.0
	if lethal:
		dmg = 10000.0
	elif d <= DOWN_R:




		dmg = lerpf(18.0, 140.0, k * k) * (1.0 - shelter * 0.75)
	if dmg > 0.0:
		s.take_damage(dmg, null)


		if lethal and s.downed and not s.dead:
			s.take_damage(dmg, null)
	if s.dead:
		men_killed += 1

	if shelter < 0.5 and d <= DOWN_R:
		s.knock_back(gz, lerpf(4.0, 11.0, k), not s.dead and not s.downed, FLING)
	elif topple_on and shelter < 0.5 and not s.dead and not s.downed:





		var far_k: = clampf((d - DOWN_R) / maxf(STUN_R - DOWN_R, 1.0), 0.0, 1.0)
		s.knock_back(gz, lerpf(TOPPLE_POWER.x, TOPPLE_POWER.y, far_k), true, 
			Soldier.FLING_GRENADE)
		men_toppled += 1
	elif not s.dead and not s.downed:

		s.duck_at(1.0, gz)
	s.add_suppression(1.0 - shelter * 0.5)


func _hit_hull(v: Vehicle, d: float) -> void :
	if not is_instance_valid(v) or v.dead:
		return
	hulls_hit += 1
	if v.heli != null and not old_air:
		if d <= AIR_KILL_R:
			v.take_blast(1000000.0, gz)
		else:


			var ka: = 1.0 - smoothstep(AIR_KILL_R, AIR_HURT_R, d)
			v.take_blast(lerpf(40.0, 400.0, ka * ka), gz)
		return
	if d <= HULL_KILL_R:

		if crews_on:
			v.lost_whole = true
		v.take_blast(1000000.0, gz)
	else:
		var k: = 1.0 - smoothstep(HULL_KILL_R, HULL_HURT_R, d)
		v.take_blast(lerpf(250.0, 2600.0, k * k), gz)





func _doom_houses() -> void :
	var r: = front_radius(t - t_burst)
	while not _houses.is_empty() and float(_houses[0][0]) <= r:
		var e: Array = _houses.pop_front()
		if game != null and game.has_method("nuke_doom_house"):
			game.nuke_doom_house(int(e[1]))


func _hit_house(i: int, d: float) -> void :
	if game == null or not game.has_method("nuke_house"):
		return
	houses_hit += 1

	game.nuke_house(i, lerpf(0.12, 0.55, clampf(d / HOUSE_R, 0.0, 1.0)))





func _gather_shaken() -> void :
	_rocking.clear()
	_dusting.clear()
	if not shake_on or game == null:
		return
	var vehicles: Array = game.get("vehicles")
	for o in vehicles:
		if not is_instance_valid(o):
			continue
		var v: = o as Vehicle
		if v == null or v.dead:
			continue
		var d: = Vector2(v.global_position.x - gz.x, v.global_position.z - gz.z).length()
		if d <= STUN_R:
			_rocking.append([d, v])
	var arena = game.get("arena")
	if arena != null:
		for i in arena.buildings.size():
			var b = arena.buildings[i]
			if b == null or b.fallen:
				continue
			var r: Rect2 = b.rect
			var dx: = maxf(absf(gz.x - r.get_center().x) - r.size.x * 0.5, 0.0)
			var dz: = maxf(absf(gz.z - r.get_center().y) - r.size.y * 0.5, 0.0)
			var d: = sqrt(dx * dx + dz * dz)


			if d > HOUSE_R and d <= STUN_R:
				_dusting.append([d, i])
	var near_first: = func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0])
	_rocking.sort_custom(near_first)
	_dusting.sort_custom(near_first)




func _tick_shaken(fr: float) -> void :
	var n: = 0
	while not _rocking.is_empty() and float(_rocking[0][0]) <= fr and n < HULLS_A_TICK * 2:
		var e: Array = _rocking.pop_front()
		n += 1
		var o = e[1]
		if not is_instance_valid(o):
			continue
		var v: = o as Vehicle
		if v == null or v.dead:
			continue
		var k: = 1.0 - smoothstep(HULL_KILL_R, STUN_R, float(e[0]))
		v.blast_rock(gz, lerpf(ROCK_PEAK.y, ROCK_PEAK.x, k))

		v.shake_coat(lerpf(0.4, VehicleSkin.SHAKE_HIT, k), gz + Vector3.UP * 2.0)
		hulls_rocked += 1
	n = 0
	var arena = game.get("arena") if game != null else null
	while not _dusting.is_empty() and float(_dusting[0][0]) <= fr and n < HOUSES_A_TICK * 3:
		var e: Array = _dusting.pop_front()
		n += 1
		if arena == null or not game.has_method("spawn_dust"):
			continue
		var b = arena.buildings[int(e[1])]
		if b == null or b.fallen:
			continue
		_dust_house(b, float(e[0]))
		houses_dusted += 1




func _dust_house(b, d: float) -> void :
	var r: Rect2 = b.rect
	var top: = 3.3
	for h in b.wing_h:
		top = maxf(top, float(h))
	var k: = 1.0 - smoothstep(HOUSE_R, STUN_R, d)
	var tint: Color = game.call("ground_dust_tint") if game.has_method("ground_dust_tint")\
	else Color(0.66, 0.58, 0.46, 0.0)
	var c: = Vector2(clampf(gz.x, r.position.x, r.end.x), clampf(gz.z, r.position.y, r.end.y))
	var away: = Vector3(r.get_center().x - gz.x, 0.0, r.get_center().y - gz.z).normalized()
	var side: = Vector3( - away.z, 0.0, away.x)
	var span: = minf(maxf(r.size.x, r.size.y), 14.0) * 0.4
	var y: float = (b.centre as Vector3).y
	for j in HOUSE_DUST_POINTS:
		var along: = (float(j) / maxf(float(HOUSE_DUST_POINTS - 1), 1.0) - 0.5) * 2.0 * span
		var at: = Vector3(c.x, y + top * lerpf(0.55, 1.0, float(j % 2)), c.y) + side * along
		game.spawn_dust(at, away, HOUSE_DUST, lerpf(1.3, 2.6, k), lerpf(1.6, 2.6, k), tint)


func _tree_fx() -> Node:
	var arena = game.get("arena") if game != null else null
	if arena == null or arena.growth == null:
		return null
	return arena.growth.get("blast_fx")


func _shake_trees() -> void :
	var fx = _tree_fx()
	if fx == null:
		return
	if wide_on and fx.has_method("blast_wide"):





		fx.blast_wide(gz, TREE_R / TerrainProps.TREE_BLAST, 1.0 / FRONT_C, (FRONT_R0 + FRONT_A) / FRONT_C)
		_woods_n = int(fx.wide_count())
	elif fx.has_method("blast"):
		fx.blast(gz, TREE_R / TerrainProps.TREE_BLAST, CARVE_POWER)







func _tick_woods(fr: float) -> void :
	if _woods_k >= _woods_n:
		return
	var fx = _tree_fx()
	if fx == null:
		_woods_k = _woods_n
		return

	if fr >= float(_woods_k) * TreeBlast.WIDE_BAND:
		fx.wide_band(_woods_k)
		_woods_k += 1




func _build_flash() -> void :
	if not flash_on:
		return
	_flash_layer = CanvasLayer.new()
	_flash_layer.layer = FLASH_LAYER
	add_child(_flash_layer)
	_flash = ColorRect.new()
	_flash.color = Color(FLASH_WHITE, 0.0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if glare_ring_on:
		_flash_mat = ShaderMaterial.new()
		_flash_mat.shader = load("res://shaders/nuke_flash.gdshader")

		if ScreenFill.on() and is_inside_tree():
			var vs: = get_viewport().get_visible_rect().size
			_flash_mat.set_shader_parameter(&"aspect", vs.x / maxf(vs.y, 1.0))
		_flash.material = _flash_mat
		_flash.color = Color.WHITE
	ScreenFit.picture(_flash)
	_flash_layer.add_child(_flash)


func _tick_flash(tau: float) -> void :


	if glare_on and game != null and game.has_method("nuke_glare"):
		game.nuke_glare(glare_at(tau), bloom_at(tau), smoothstep(GLARE_WARM.x, GLARE_WARM.y, tau), self)
	if _flash == null:
		return
	var a: = flash_at(tau)


	var col: = FLASH_BLUE.lerp(FLASH_WHITE, smoothstep(FLASH_FIRST, FLASH_SECOND, tau))
	col = col.lerp(FLASH_WARM, smoothstep(FLASH_HOLD, FLASH_HOLD + FLASH_FALL * 2.5, tau))
	if _flash_mat != null:
		_tick_glare(tau, a, col)
	else:
		_flash.color = Color(col, clampf(a, 0.0, 1.0))
	if tau > FLASH_GONE + 0.2:
		_flash_layer.queue_free()
		_flash_layer = null
		_flash = null




func _tick_glare(tau: float, cover: float, col: Color) -> void :
	var cam: Camera3D = get_viewport().get_camera_3d()
	var vs: = get_viewport().get_visible_rect().size
	var c: = Vector2(0.5, 0.5)
	var ball: = gz + Vector3.UP * (BURST_H + float(FIREBALL.rise_at(take_tau(tau), 
		ExplosionFX.NUKE_SCALE / 1.125)))
	if cam != null and vs.y > 0.0 and not cam.is_position_behind(ball):
		c = cam.unproject_position(ball) / vs


	var past: = maxf(tau - FLASH_HOLD, 0.0)
	var cover_k: = cover if tau < FLASH_HOLD else exp( - past / FLASH_FALL)\
	* (1.0 - smoothstep(FLASH_GONE * 0.6, FLASH_GONE, tau))
	var g: = smoothstep(0.0, FLASH_FIRST, tau) * exp( - past / GLARE_FALL)\
	* (1.0 - smoothstep(FLASH_GONE * 0.7, FLASH_GONE, tau))
	var r: = lerpf(GLARE_R0, GLARE_R1, smoothstep(0.0, GLARE_SHRINK, past))


	if GLARE_BALL > 0.0 and cam != null and cam.projection == Camera3D.PROJECTION_ORTHOGONAL\
	and cam.size > 0.0:
		r = maxf(r, GLARE_BALL * float(FIREBALL.radius_at(tau, FIREBALL_R)) / cam.size)
	var h: = HALO_SCREEN * smoothstep(0.0, FLASH_FIRST, tau) * exp( - past / HALO_SCREEN_TAU)\
	* (1.0 - smoothstep(FLASH_GONE * 0.6, FLASH_GONE, tau))
	var k: Color = FIREBALL.kelvin(FIREBALL.kelvin_at(tau))


	_flash_mat.set_shader_parameter(&"front", pow(maxf(tau, 0.0) / FLASH_ONSET, 1.5)
		if FLASH_ONSET > 0.0 else 100.0)
	_flash_mat.set_shader_parameter(&"edge_cover", FLASH_EDGE)
	_flash_mat.set_shader_parameter(&"glare_flat", GLARE_FLAT)
	_flash_mat.set_shader_parameter(&"centre", c)
	_flash_mat.set_shader_parameter(&"aspect", vs.x / maxf(vs.y, 1.0))
	_flash_mat.set_shader_parameter(&"cover", clampf(cover_k, 0.0, 1.0))
	_flash_mat.set_shader_parameter(&"glare", clampf(g, 0.0, 1.0))
	_flash_mat.set_shader_parameter(&"glare_r", r)
	_flash_mat.set_shader_parameter(&"halo", clampf(h, 0.0, 1.0))
	_flash_mat.set_shader_parameter(&"tint", Vector3(col.r, col.g, col.b))
	_flash_mat.set_shader_parameter(&"halo_tint", Vector3(k.r, k.g, k.b).lerp(Vector3(1.0, 0.96, 0.9), 0.6))




func _build_spot() -> void :
	if not shadows_on:
		return
	var q = game.get("quality") if game != null else null
	if q != null and q.has_method("flash_shadow") and not q.flash_shadow():
		return
	_spot = SpotLight3D.new()
	_spot.name = "Flash"
	_spot.light_color = Color(1.0, 0.97, 0.92)
	_spot.light_energy = 0.0
	_spot.spot_angle = SPOT_ANGLE
	_spot.spot_angle_attenuation = 0.35
	_spot.spot_range = BURST_H / cos(deg_to_rad(SPOT_ANGLE)) * 1.2
	_spot.spot_attenuation = 0.25
	_spot.light_specular = 0.15
	_spot.shadow_enabled = true
	_spot.shadow_bias = 0.04
	_spot.shadow_normal_bias = 1.4
	_spot.shadow_blur = 1.2
	add_child(_spot)
	_spot.global_position = gz + Vector3.UP * BURST_H

	_spot.global_basis = Basis(Vector3.RIGHT, - PI * 0.5)


func _tick_spot(tau: float) -> void :
	if _spot == null:
		return
	var crack: = SPOT_CRACK * smoothstep(0.0, LIGHT_IN, tau) * exp( - tau / SPOT_CRACK_TAU)
	var glow: = SPOT_GLOW * smoothstep(0.0, 0.3, tau) * exp( - tau / LIGHT_GLOW_T)
	_spot.light_energy = (crack + glow) * (1.0 - smoothstep(SPOT_GONE * 0.6, SPOT_GONE, tau))


	_spot.light_color = SPOT_WHITE.lerp(SPOT_GOLD, smoothstep(SPOT_WARM.x, SPOT_WARM.y, tau))
	var h: = BURST_H + float(FIREBALL.rise_at(minf(take_tau(tau), 20.0), ExplosionFX.NUKE_SCALE / 1.125))
	_spot.global_position = gz + Vector3.UP * h
	_spot.spot_range = h / cos(deg_to_rad(SPOT_ANGLE)) * 1.2
	if _spot.shadow_enabled and tau > SPOT_SHADOW_S:
		_spot.shadow_enabled = false
	if tau > SPOT_GONE:
		_spot.queue_free()
		_spot = null


func _build_light() -> void :
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.96, 0.9)
	_light.light_energy = 0.0
	_light.omni_range = LIGHT_RANGE
	_light.omni_attenuation = 0.35
	_light.shadow_enabled = false
	_light.light_specular = 0.2
	add_child(_light)
	_light.global_position = gz + Vector3.UP * BURST_H


func _tick_light(tau: float) -> void :
	if _light == null:
		return
	var crack: = LIGHT_CRACK * smoothstep(0.0, LIGHT_IN, tau) * exp( - tau / LIGHT_CRACK_TAU)\
	* (LIGHT_CRACK_SHARED if _spot != null else 1.0)
	var glow: = LIGHT_GLOW * smoothstep(0.0, 0.3, tau) * exp( - tau / LIGHT_GLOW_T)
	_light.light_energy = crack + glow

	var k: Color = FIREBALL.kelvin(FIREBALL.kelvin_at(tau))
	_light.light_color = Color(k.r, k.g, k.b).lerp(Color(1.0, 0.72, 0.5), clampf(tau / 4.0, 0.0, 0.6))

	_light.global_position = gz + Vector3.UP * (BURST_H + float(FIREBALL.rise_at(minf(take_tau(tau), 20.0), 
		ExplosionFX.NUKE_SCALE / 1.125)))
	if tau > LIGHT_GLOW_T * 4.0:
		_light.queue_free()
		_light = null


func _build_ball() -> void :
	if not ball_on:
		return
	var b = FIREBALL.new()
	b.name = "Fireball"
	add_child(b)
	b.build(gz, BURST_H, seed_v, FIREBALL_R, ExplosionFX.NUKE_SCALE)
	_ball = b


func _tick_ball(tau: float) -> void :
	if _ball == null:
		return
	if not _ball.tick(tau, get_viewport().get_camera_3d(), take_tau(tau)):
		_ball.queue_free()
		_ball = null




func _tick_take(tau: float) -> void :
	if _plate < 0 or not open_new:
		return
	var fx = game.get("_explosions") if game != null else null
	if fx == null or not fx.nuke_seek(_plate, ExplosionFX.NUKE_BALL_LEAD + take_tau(tau), 
			take_show(tau)):
		_plate = -1




func _build_clouds() -> void :
	if not (shell_on or surge_on or skirt_on):
		return
	_clouds = ShockCloudFX.new()
	_clouds.name = "NukeClouds"
	add_child(_clouds)
	_clouds.build(3)
	var fx = game.get("_explosions") if game != null else null
	var sun: = Vector3(0.4, 0.75, 0.3)
	var shade: = Color(0.55, 0.57, 0.62)
	var dust: = Color(0.82, 0.8, 0.76)
	if fx != null:
		var gs: Vector3 = fx.ground_sun
		sun = gs if gs != Vector3.ZERO else - (fx.sun_dir as Vector3)
		if fx.preset != null:
			shade = fx.preset.ground_shadow_shade
			dust = fx.preset.ground_dust_color
	var arena = game.get("arena") if game != null else null
	var half: float = float(arena.half) if arena != null else 1000000.0
	var wall: = SURGE_DUST.lerp(dust, 0.25)
	if shell_on:


		var end_rs: = sqrt(FRONT_END * FRONT_END + BURST_H * BURST_H)
		var strength: = SHELL_STRENGTH if ExplosionFX.plate_style == "snow" else SHELL_STRENGTH_DARK
		_shell_i = _clouds.fire(gz + Vector3.UP * BURST_H, end_rs, _shell_life(), 
			FIREBALL_R * 0.9, sun, shade, dust, strength, 1.0 + float(seed_v % 997), gz.y)
		_clouds.set_sheet(_shell_i, SHELL_SHEET.x, SHELL_SHEET.y, SHELL_GAIN, SHELL_LOBES)
		_clouds.set_cap_thin(_shell_i, SHELL_CAP_THIN)
		_clouds.drive(_shell_i, FRONT_R0, 0.0, 0.0)
	if skirt_on:

		_skirt_i = _clouds.fire(gz, FRONT_END, _shell_life() + SKIRT_TAIL, 4.0 * SIZE, sun, shade, 
			wall, SKIRT_STRENGTH, 5.0 + float(seed_v % 983))
		_clouds.set_surge(_skirt_i, SKIRT_H, wall, half, true)
		_clouds.drive(_skirt_i, 0.0, 0.0, 0.0)
	if surge_on:

		_surge_i = _clouds.fire(gz, SURGE_R0 + SURGE_SPAN, SURGE_LIFE, 36.0 * SIZE, sun, shade, 
			wall, 7.0, 3.0 + float(seed_v % 991))

		_clouds.set_surge(_surge_i, SURGE_H, wall, half)
		_clouds.drive(_surge_i, SURGE_R0, 0.0, 0.0)




func _build_ground_wave() -> void :
	if not GROUND_WAVE.enabled:
		return
	var w = GROUND_WAVE.new()
	w.name = "GroundWave"
	add_child(w)
	var arena = game.get("arena") if game != null else null
	var half: float = float(arena.half) if arena != null else 1000000.0
	var share: = 1.0
	var q = game.get("quality") if game != null else null
	if q != null and q.has_method("nuke_wave_share"):
		share = float(q.nuke_wave_share())
	if w.fire(gz, BURST_H, Vector4(FRONT_R0, FRONT_C, FRONT_A, FRONT_T0), BURST_H * 0.5, 
			FRONT_END, half, seed_v, SIZE / 0.585, share):
		_ground_wave = w
	else:
		w.queue_free()


func _shell_life() -> float:
	return front_time(FRONT_END) + 0.6


func _tick_clouds(tau: float, delta: float) -> void :
	if _clouds == null:
		return
	if _shell_i >= 0:
		var life: = _shell_life()
		var end_rs: = sqrt(FRONT_END * FRONT_END + BURST_H * BURST_H)
		_clouds.drive(_shell_i, minf(shock_radius(tau), end_rs), tau / life, delta)


		var k: Color = FIREBALL.kelvin(FIREBALL.kelvin_at(tau))
		_clouds.set_glow(_shell_i, clampf(float(FIREBALL.energy_at(tau)) / 9.0, 0.0, SHELL_GLOW_MAX)
			* (1.0 - smoothstep(SHELL_GLOW_S.x, SHELL_GLOW_S.y, tau)), Color(k.r, k.g, k.b), SHELL_GLOW_R)
	if _skirt_i >= 0:
		var fr: = minf(front_radius(tau), FRONT_END)


		_clouds.set_surge_h(_skirt_i, SKIRT_H * (1.0 + SKIRT_TALL * exp( - fr / SKIRT_TALL_R)))
		_clouds.drive(_skirt_i, fr, tau / (_shell_life() + SKIRT_TAIL), delta)
	if _surge_i >= 0:
		_clouds.drive(_surge_i, surge_radius(tau), tau / SURGE_LIFE, delta)




func _build_sound() -> void :
	var bus: = MenuMusic.sfx_bus()


	_siren = _player(SIREN, bus, -9.0)
	_blast_snd = _player(BLAST, bus, -1.0)
	_roar = _player(ROAR, bus, -12.0)
	if _roar != null and _roar.stream is AudioStreamWAV:
		var w: = _roar.stream as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * float(w.mix_rate))


func _player(path: String, bus: StringName, db: float) -> AudioStreamPlayer:
	if not ResourceLoader.exists(path):
		return null
	var p: = AudioStreamPlayer.new()
	p.stream = load(path)
	p.bus = bus
	p.volume_db = db
	add_child(p)
	return p





func _build_weapon() -> void :
	_weapon = Node3D.new()
	_weapon.name = "Weapon"
	add_child(_weapon)
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.63, 0.6)
	mat.metallic = 0.45
	mat.roughness = 0.42
	var body: = CylinderMesh.new()
	body.top_radius = 0.55
	body.bottom_radius = 0.55
	body.height = 7.0
	body.radial_segments = 12
	var nose: = CylinderMesh.new()
	nose.top_radius = 0.04
	nose.bottom_radius = 0.55
	nose.height = 2.4
	nose.radial_segments = 12
	var fin: = BoxMesh.new()
	fin.size = Vector3(0.08, 1.8, 1.7)
	for part in [[body, Vector3.ZERO], [nose, Vector3(0.0, 0.0, -4.7)]]:
		var mi: = MeshInstance3D.new()
		mi.mesh = part[0]
		mi.material_override = mat
		mi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		mi.position = part[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_weapon.add_child(mi)
	for k in 4:
		var mi: = MeshInstance3D.new()
		mi.mesh = fin
		mi.material_override = mat
		mi.position = Vector3(0.0, 0.0, 3.2)
		mi.rotation_degrees = Vector3(0.0, 0.0, 45.0 + 90.0 * k)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_weapon.add_child(mi)

	_canopy = Node3D.new()
	_canopy.name = "Canopy"
	_canopy.position = Vector3(0.0, 0.0, 3.5)
	_canopy.visible = false
	_weapon.add_child(_canopy)
	var dome: = MeshInstance3D.new()
	dome.mesh = _canopy_mesh()
	var cmat: = StandardMaterial3D.new()
	cmat.vertex_color_use_as_albedo = true
	cmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cmat.roughness = 0.85
	dome.material_override = cmat
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_canopy.add_child(dome)
	var lines: = MeshInstance3D.new()
	lines.mesh = _lines_mesh()
	var lmat: = StandardMaterial3D.new()
	lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lmat.albedo_color = Color(0.86, 0.84, 0.78)
	lines.material_override = lmat
	lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_canopy.add_child(lines)




const GORES: = 16


func _canopy_mesh() -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings_n: = 6
	var orange: = Color(0.92, 0.42, 0.12)
	var white: = Color(0.93, 0.92, 0.88)
	for g in GORES:
		var col: = orange if g % 2 == 0 else white
		var a0: = TAU * float(g) / float(GORES)
		var a1: = TAU * float(g + 1) / float(GORES)
		for r in rings_n:


			var p0: = PI * 0.5 * 1.08 * float(r) / float(rings_n)
			var p1: = PI * 0.5 * 1.08 * float(r + 1) / float(rings_n)
			var q: = [_dome_pt(a0, p0), _dome_pt(a1, p0), _dome_pt(a1, p1), _dome_pt(a0, p1)]

			var c: = col if r % 2 == 0 else col.darkened(0.12)
			for idx in [0, 1, 2, 0, 2, 3]:
				st.set_color(c)
				st.add_vertex(q[idx])
	st.generate_normals()
	return st.commit()


func _dome_pt(az: float, polar: float) -> Vector3:
	var r: = CANOPY_R * sin(polar)

	var z: = CANOPY_LINES + CANOPY_R * 0.75 * cos(polar)
	return Vector3(r * cos(az), r * sin(az), z)


func _lines_mesh() -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	for g in GORES:
		var a: = TAU * float(g) / float(GORES)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(_dome_pt(a, PI * 0.5 * 1.08))
	return st.commit()
