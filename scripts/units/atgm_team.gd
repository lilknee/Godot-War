class_name AtgmTeam
extends Node



































































const MISSILES: = 2

const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")



const SITE: = preload("res://scripts/units/atgm_site.gd")



const GO_NEAR: = 0.9

const TURN_ONLY: = 1.5
const GO_STALL: = 6.0
const GO_CLOSE: = 3.0
const GO_GIVE_UP: = 30.0
const GO_MAX: = 240.0




const RANGE: = 460.0
const MIN_RANGE: = 32.0





const REACH_GROUND: = 200.0
static var reach_on: bool = not UserArgs.args.has("--oldatgmreach")







const HIT_CHANCE: = 0.7
const AIR_HIT_CHANCE: = 0.25


static func hit_chance() -> float:
	return SkirmishBalance.atgm_hit(HIT_CHANCE)
static var miss_on: bool = not UserArgs.args.has("--oldatgmhit")

static var hit_override: = -1.0

const SET_UP: = 20.0
const PACK_UP: = 7.0
const RELOAD: = 6.0

const RELAY: = 3.2

const SIT_DOWN: = 1.6

const LOCK: = 1.6


const WATCH: = 2.4

const LOOK_EVERY: = 0.7

const KILL_CHANCE: = 0.95



const REARM_CRATES: = 2.0
const REARM_TIME: = 6.0
const REARM_NEAR: = 3.2
const REARM_GIVE_UP: = 140.0

const DRY_RETRY: = 8.0



const CLOSE_IN: = 26.0
const CLOSE_OUT: = 36.0
const QUIET: = 8.0
const THREAT_LOOK: = 1.0



const SETTLE: = 5.0
const STILL_SPAN: = 0.8
const PAIR_NEAR: = 7.0
const LEASH_IN: = 18.0
const LEASH_OUT: = 36.0
const PACK_REST: = 8.0


const STATION_SLACK: = 0.35
const STATION_REACH: = 5.5





const SEAT: = Vector3(-0.14, 0.0, 0.44)
const NO2_AT: = Vector3(0.66, 0.0, 0.3)
const SPARE_AT: = Vector3(1.02, 0.0, -0.02)
const BUNDLE_AT: = Vector3(0.3, 0.0, 0.06)

const ABANDON_LIFE: = 150.0


enum State{IDLE, SETTING, READY, AIMING, FIRING, RELOADING, PACKING, RELAY, 
	MANNING, STOOD_TO, BROKEN}

enum Run{NONE, OUT, LOAD, BACK}

enum Rail{EMPTY, LIVE, SPENT}



enum ReloadKind{SWAP, CLEAR, RUN, MOUNT}

static var enabled: = not UserArgs.args.has("--noatgm")

static var kill_override: = -1.0


static var freeze: = false

static var teams: Array = []

signal state_changed()
signal fired_missile(at: Vector3)

var no1: Soldier = null
var no2: Soldier = null
var brain1: SoldierBrain = null
var brain2: SoldierBrain = null
var game: Node = null
var team: = 0
var launcher: AtgmLauncher = null
var drill1: AtgmDrill = null
var drill2: AtgmDrill = null



var missiles: = MISSILES

var bundle_can: = true
var back_can: = true

var rail: int = Rail.EMPTY
var ground_can: = false
var reload_kind: int = ReloadKind.SWAP
var state: int = State.IDLE
var run: int = Run.NONE

var clock: = 0.0
var run_clock: = 0.0

var deployed: = false

var target: Vehicle = null
var ordered: Vehicle = null

var relay_from: = 0.0
var relay_to: = 0.0

var auto_setup: = true





static var human_reach_setup: bool = not UserArgs.args.has("--oldatgmhold")
var _hull_look_t: = 0.0


var site_kind: = 0
var rise: = 0.0
var stand: = false
var _seat_w: = Vector3.INF
var _no2_w: = Vector3.INF


var spare_l: = SPARE_AT
var _spare_for: = Transform3D.IDENTITY
var _spare_stand: = false

var going: = false
var _site: = {}
var _go_t: = 0.0
var _go_best: = INF
var _go_best_t: = 0.0


static var placed: = 0
static var sited: = 0
static var turned: = 0


var fired: = 0

var missed: = 0
var kills: = 0
var set_ups: = 0
var runs: = 0
var survived: = 0

var _look_t: = 0.0
var _threat_t: = 0.0
var _quiet_t: = 0.0
var _still_t: = 0.0
var _still_at1: = Vector3.INF
var _still_at2: = Vector3.INF
var _pack_rest: = 0.0
var _dry_t: = 0.0
var _orders: = {}
var _reissuing: = false

var _stand_watch: = {}
var _depot: = Vector3.INF
var _depot_base = null
var _depot_truck = null
var _after_pack: = -1
var _missile = null

var _manned: = false
var _manned_at: = 0.0


var _dropped_for: = -1
var _act_serial: = 0


var _sighted: = {}

var net_copy: = false
var _ray: = PhysicsRayQueryParameters3D.new()


func init(a: Soldier, b: Soldier, ba: SoldierBrain, bb: SoldierBrain, g: Node) -> void :
	no1 = a
	no2 = b
	brain1 = ba
	brain2 = bb
	game = g
	team = a.team
	name = "AtgmTeam"
	auto_setup = not (g != null and g.has_method("human_team") and g.human_team(team))
	_build_props()


func _enter_tree() -> void :
	if not teams.has(self):
		teams.append(self)


func _exit_tree() -> void :
	teams.erase(self)
	_release_brains()
	if launcher != null and is_instance_valid(launcher):
		launcher.queue_free()
	launcher = null
	for d in [drill1, drill2]:
		if d != null:
			d.detach()


func _build_props() -> void :
	if launcher != null:
		return
	launcher = AtgmLauncher.new()
	var host: Node = game if game != null else get_parent()
	host.add_child(launcher)
	if not launcher.build():
		push_warning("[atgm] no weapon model: the team fights without one")
	drill1 = AtgmDrill.new(self, no1, 0)
	drill2 = AtgmDrill.new(self, no2, 1)





static func pair(g: Node, for_team: int) -> void :
	if g == null or g.get("soldiers") == null:
		return
	var ones: Array[Soldier] = []
	var twos: Array[Soldier] = []
	for s: Soldier in g.soldiers:
		if s.team != for_team or s.dead or s.atgm_team != null:
			continue
		if s.cls.kind == SoldierClass.Kind.ATGM:
			ones.append(s)
		elif s.cls.kind == SoldierClass.Kind.ATGM_AMMO:
			twos.append(s)
	for a: Soldier in ones:
		var best: Soldier = null
		var best_d: = INF
		for b: Soldier in twos:
			if b.atgm_team != null:
				continue
			var d: float = a.global_position.distance_squared_to(b.global_position)
			if d < best_d:
				best_d = d
				best = b
		if best == null:
			continue
		var t: = AtgmTeam.new()
		a.add_child(t)
		t.init(a, best, a.brain as SoldierBrain, best.brain as SoldierBrain, g)
		a.atgm_team = t
		best.atgm_team = t



static func of(s) -> AtgmTeam:
	if s == null or not is_instance_valid(s) or not (s is Soldier):
		return null
	var t = (s as Soldier).atgm_team
	return t as AtgmTeam if t != null and is_instance_valid(t) and t is AtgmTeam else null






static func report() -> String:
	var by: = {}
	for t in teams:
		if not is_instance_valid(t) or t.net_copy:
			continue
		var tm: = t as AtgmTeam
		var row: Array = by.get(tm.team, [0, 0, 0, 0, 0, 0, 0, 0])
		row[0] += 1
		row[1] += 1 if tm.deployed else 0
		row[2] += tm.set_ups
		row[3] += tm.fired
		row[4] += tm.kills
		row[5] += tm.survived
		row[6] += tm.runs
		row[7] += tm.missiles
		by[tm.team] = row
	if by.is_empty():
		return ""
	var parts: = PackedStringArray()
	for side: int in by:
		var r: Array = by[side]
		parts.append("%s teams=%d up=%d set_ups=%d fired=%d kills=%d hit=%d runs=%d missiles=%d" % [
			Game.TEAM_NAME[side % Game.TEAM_NAME.size()], r[0], r[1], r[2], r[3], r[4], r[5], 
			r[6], r[7]])
	return "[atgm] " + " | ".join(parts)





func _serviceable() -> bool:
	return _ok(no1) and _ok(no2)


static func _ok(m: Soldier) -> bool:
	return m != null and is_instance_valid(m) and not m.dead and not m.downed\
	and not m.blast_helpless() and not m.surrendered



func in_action() -> bool:
	return deployed and (state == State.READY or state == State.AIMING
		or state == State.FIRING or state == State.RELOADING or state == State.RELAY)



func busy() -> bool:
	return state != State.IDLE and state != State.STOOD_TO and state != State.BROKEN


func can_set_up() -> bool:
	return enabled and _serviceable() and not deployed and state == State.IDLE\
	and run == Run.NONE and not no1.stowed() and not no2.stowed()\
	and not no1.below and not no2.below



static func reload_time(kind: int) -> float:
	match kind:
		ReloadKind.CLEAR: return 3.0
		ReloadKind.RUN: return 4.0
		ReloadKind.MOUNT: return 3.4
	return RELOAD


func can_pack() -> bool:
	return deployed and (state == State.READY or state == State.AIMING
		or state == State.STOOD_TO or state == State.MANNING) and _serviceable()


func status() -> String:
	if run == Run.OUT:
		return "GOING FOR MISSILES"
	if run == Run.LOAD:
		return "DRAWING MISSILES"
	if run == Run.BACK:
		return "BRINGING MISSILES"
	if going or _after_pack == 2:
		return "MOVING TO SET UP"
	match state:
		State.SETTING: return "SETTING UP"
		State.READY: return "READY" if missiles > 0 else "OUT OF MISSILES"
		State.AIMING: return "LOCKING ON"
		State.FIRING: return "MISSILE AWAY"
		State.RELOADING: return "RELOADING"
		State.PACKING: return "PACKING UP"
		State.RELAY: return "TURNING THE WEAPON"
		State.MANNING: return "BACK TO THE WEAPON"
		State.STOOD_TO: return "DEFENDING THE WEAPON"
		State.BROKEN: return "WEAPON UNMANNED"
	return "PACKED" if missiles > 0 else "OUT OF MISSILES"


func label() -> String:
	return "%d/%d" % [missiles, MISSILES]





func reach() -> float:
	if not reach_on:
		return RANGE
	return REACH_GROUND * ROOF_REACH.reach_k(no1 if is_instance_valid(no1) else null)



static func reach_at(p: Vector3) -> float:
	if not reach_on:
		return SITE.FAN_REACH
	return REACH_GROUND * (ROOF_REACH.REACH if ROOF_REACH.on and p.y >= ROOF_REACH.LOW_ROOF else 1.0)


func refusal_on(t) -> String:
	if not enabled:
		return "NO WEAPON"
	if not _serviceable():
		return "NO CREW"
	if missiles <= 0 and run == Run.NONE:
		return "OUT OF MISSILES"
	if not (t is Vehicle) or not is_instance_valid(t) or (t as Vehicle).dead:
		return "NOT A VEHICLE"
	var v: = t as Vehicle
	if v.team == team:
		return "FRIENDLY"
	var d: = _flat(_origin(), v.global_position)
	if d < MIN_RANGE:
		return "TOO CLOSE"
	if d > reach():
		return "OUT OF RANGE"
	return ""





func set_up() -> bool:
	if Net.puppet() or not can_set_up():
		return false
	_begin_setting(_threat_point())
	return true



func pack_up() -> bool:
	if Net.puppet() or not can_pack():
		return false
	_after_pack = -1
	_begin_packing()
	return true





func place(at: Vector3, face: Vector3) -> bool:
	if Net.puppet() or not can_place():
		return false
	var s: Dictionary = SITE.find(game, team, at, face, _threat_point())
	if not bool(s.ok):
		return false

	SoldierBrain.DIRECT.release_crew([brain1, brain2])


	if deployed and (state == State.READY or state == State.AIMING) and launcher != null\
	and _flat(s.base.origin, launcher.base.origin) < TURN_ONLY\
	and absf((s.base.origin as Vector3).y - launcher.base.origin.y) < 0.6:
		var nf: Vector3 = s.face
		target = null
		ordered = null
		relay_from = atan2( - launcher.facing().x, - launcher.facing().z)
		relay_to = atan2( - nf.x, - nf.z)
		turned += 1
		_go(State.RELAY)
		return true
	if run != Run.NONE:
		_end_run(false)
	ordered = null
	_orders.clear()
	_site = s
	placed += 1
	match state:
		State.IDLE:
			_go_to_site()
		State.PACKING:
			_after_pack = 2
		State.STOOD_TO:
			_go_manning()
			_after_pack = 2
			_begin_packing()
		_:
			_after_pack = 2
			_begin_packing()
	state_changed.emit()
	return true



func can_place() -> bool:
	return enabled and SITE.on and _serviceable() and state != State.BROKEN\
	and not no1.stowed() and not no2.stowed() and not no1.below and not no2.below




func _go_to_site() -> void :
	if _site.is_empty():
		return
	going = true
	_go_t = 0.0
	_go_best = INF
	_go_best_t = 0.0
	_pack_rest = 0.0
	_send_to_site()


func _send_to_site() -> void :
	_reissuing = true
	for k in 2:
		var b: SoldierBrain = brain1 if k == 0 else brain2
		if b == null or not is_instance_valid(b):
			continue
		b.suspended = false
		var to: Vector3 = _site.seat if k == 0 else _site.no2

		if int(_site.get("kind", 0)) == SITE.Kind.TRENCH:
			to.y = 0.0
		b.take_order(to, null, 1.0, true)
	_reissuing = false



func _drop_site() -> void :
	if going or not _site.is_empty():
		going = false
		_site = {}
		state_changed.emit()


func _tick_going(delta: float) -> void :
	_go_t += delta
	var seat: Vector3 = _site.seat
	var at: Vector3 = no1.global_position
	var level: = absf(at.y - seat.y) < 0.9
	if level and _flat(at, seat) < GO_NEAR:
		var s: = _site
		going = false
		_site = {}
		_begin_setting_at(s)
		return
	var d: = at.distance_to(seat)
	if d < _go_best - 0.25:
		_go_best = d
		_go_best_t = _go_t
		return
	var stuck: = _go_t - _go_best_t
	if stuck > GO_GIVE_UP or _go_t > GO_MAX:
		_drop_site()
		return
	if stuck > GO_STALL and level and _flat(at, seat) < GO_CLOSE:


		var s2: Dictionary = SITE.find(game, team, at, _site.face, Vector3.INF, true)
		going = false
		_site = {}
		if bool(s2.ok):
			_begin_setting_at(s2)
		else:
			state_changed.emit()
		return
	if stuck > GO_STALL and fmod(_go_t, GO_STALL) < delta:
		_send_to_site()




func fire_on(t) -> bool:
	if Net.puppet() or not refusal_on(t).is_empty():
		return false

	SoldierBrain.DIRECT.release_crew([brain1, brain2])
	ordered = t as Vehicle
	if deployed:
		if state == State.READY and missiles > 0:
			_engage(ordered)
		return true
	if can_set_up():
		_begin_setting(ordered.global_position)
		return true
	return false





func heard_order(b: Object) -> void :
	if _reissuing or (b != brain1 and b != brain2) or b == null:
		return

	_drop_site()
	if b == brain2 and run != Run.NONE:

		_end_run(false)
		return
	_orders[b] = [b.order_at, b.get("_order_slot"), b.order_radius]
	ordered = null
	match state:
		State.SETTING, State.READY, State.AIMING, State.FIRING, State.RELOADING, \
		State.RELAY, State.MANNING:
			if b.body != null and is_instance_valid(b.body):
				b.body.halt()
			_after_pack = 0
			_begin_packing()
		State.PACKING:
			if b.body != null and is_instance_valid(b.body):
				b.body.halt()
			_after_pack = 0
		State.STOOD_TO:




			_go_manning()
			_after_pack = 0
			_begin_packing()
		_:
			pass


func _carry_out_orders() -> void :
	if _orders.is_empty():
		return
	var told: Array = _orders.keys()
	_reissuing = true
	for b in told:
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
			b.take_order(at + Vector3(1.2, 0.0, 0.6), null)
	_reissuing = false
	_orders.clear()




func _go(s: int) -> void :
	if state == s:
		return
	state = s
	clock = 0.0
	_act_serial += 1
	state_changed.emit()


func _suspend_brains() -> void :
	for b in [brain1, brain2]:
		if b != null and is_instance_valid(b):
			b.clear_order()
			b.suspended = true
	for m in [no1, no2]:
		if m != null and is_instance_valid(m):
			m.halt()
			m.stop_aiming()


func _release_brains() -> void :
	for b in [brain1, brain2]:
		if b != null and is_instance_valid(b):
			b.suspended = false
	for m in [no1, no2]:
		if m != null and is_instance_valid(m):
			m.set_glassing(Vector3.INF, false)





func _begin_setting(toward: Vector3) -> void :
	var here: Vector3 = no1.global_position
	var f: = _flat_dir(toward - here) if toward != Vector3.INF\
	else _flat_dir( - no1.global_transform.basis.z)
	if SITE.on:
		var s: Dictionary = SITE.find(game, team, here, f, Vector3.INF, true)
		if bool(s.ok):
			_begin_setting_at(s)
			return
	var yaw: = atan2( - f.x, - f.z)
	var basis: = Basis(Vector3.UP, yaw)

	var at: = here - basis * SEAT
	at.y = _ground_y(at)
	_begin_setting_at({"kind": 0, "rise": 0.0, "stand": false, "base": Transform3D(basis, at)})




func _begin_setting_at(s: Dictionary) -> void :
	going = false
	_site = {}
	_suspend_brains()
	site_kind = int(s.get("kind", 0))
	rise = float(s.get("rise", 0.0))
	stand = bool(s.get("stand", false))
	launcher.base = s.base
	launcher.yaw = 0.0
	launcher.pitch = 0.0
	launcher.want_yaw = 0.0
	launcher.want_pitch = 0.0
	_restation()
	deployed = true
	set_ups += 1
	if site_kind == SITE.Kind.TRENCH:
		_trench_wait = 0.0
	if rise > 0.0 or site_kind != 0:
		sited += 1
	_go(State.SETTING)


	if (no2.global_position.distance_to(no2_at()) > STATION_REACH * 0.8\
	or CrewStand.walled(no2, no2_at())) and brain2 != null:
		if not TickCrew.phase or TickCrew.tally(&"CrewStand.sent_round"):
			CrewStand.sent_round += 1
		brain2.suspended = false
		_reissuing = true
		brain2.take_order(_told(no2_at()), null)
		_reissuing = false



static var old_midpack: bool = UserArgs.args.has("--oldmidpack")


func _begin_packing() -> void :



	if state == State.SETTING and not old_midpack:
		_set_up_done()
	target = null
	if no2 != null and is_instance_valid(no2):
		no2.set_glassing(Vector3.INF, false)
	_go(State.PACKING)


func _finish_packing() -> void :
	bundle_can = rail == Rail.LIVE
	back_can = ground_can
	rail = Rail.EMPTY
	ground_can = false
	deployed = false
	_recount()
	_pack_rest = PACK_REST
	_still_t = 0.0
	_release_brains()
	site_kind = 0
	rise = 0.0
	stand = false
	_seat_w = Vector3.INF
	_no2_w = Vector3.INF
	_go(State.IDLE)
	if _after_pack == 0:
		_carry_out_orders()
	elif _after_pack == 2:
		_go_to_site()
	_after_pack = -1
	if missiles <= 0:
		_dry_t = DRY_RETRY


func _engage(v: Vehicle) -> void :
	target = v
	if launcher.needs_relay(v.global_position):
		relay_from = atan2( - launcher.facing().x, - launcher.facing().z)
		relay_to = launcher.bearing_to(v.global_position)
		_go(State.RELAY)
		return
	launcher.lay_to(_aim_at(v))
	_go(State.AIMING)


func _launch() -> void :
	if target == null or not is_instance_valid(target) or target.dead or missiles <= 0:
		_go(State.READY)
		return
	var from: = launcher.muzzle_point()
	var dir: = launcher.bore()

	if roof_shot_on and from.y >= ROOF_REACH.LOW_ROOF:
		var space: = no1.get_world_3d().direct_space_state
		var aim: = _aim_at(target)
		var q: = PhysicsRayQueryParameters3D.create(from, aim, Soldier.LAYER_WORLD)
		q.exclude = [target.get_rid()]
		var first: = space.intersect_ray(q)
		if not first.is_empty() and (first.position as Vector3).distance_to(aim) >= 1.2:
			var over: = _over_edge(space, from, aim, first, target)
			if over != Vector3.INF:
				dir = (over - from).normalized()
				edge_shots += 1
	var m: = SpikeMissile.new()
	m.guide_to = target
	m.kill_chance = KILL_CHANCE if kill_override < 0.0 else kill_override

	if miss_on and kill_override < 0.0 and randf() >= (hit_override if hit_override >= 0.0
			else (AIR_HIT_CHANCE if target.heli != null else hit_chance())):
		m.miss_side = 1 if randf() < 0.5 else -1
		missed += 1
	m.crew = self
	var host: Node = game if game != null else get_parent()
	host.add_child(m)
	m.launch(game, no1, team, from, dir, from.distance_to(target.global_position))
	_missile = m
	SpikeMissile.launch_fx(game, no1, from, launcher.venturi_point(), dir, 
		_ground_y(launcher.base.origin))
	missiles -= 1
	rail = Rail.SPENT
	fired += 1
	if ordered == target:
		ordered = null
	fired_missile.emit(target.global_position)
	_go(State.FIRING)



func missile_ended(killed: bool, hit_hull: bool) -> void :
	if killed:
		kills += 1
	elif hit_hull:
		survived += 1







func _begin_run() -> void :
	if run != Run.NONE or not _serviceable():
		return

	if _ring_src() != null:
		return
	_depot = _depot_point()
	if _depot == Vector3.INF:
		return
	if brain2 != null and is_instance_valid(brain2):
		brain2.suspended = false
		_reissuing = true
		brain2.take_order(_depot, null)
		_reissuing = false
	no2.set_glassing(Vector3.INF, false)
	run = Run.OUT
	runs += 1
	run_clock = 0.0
	state_changed.emit()




func _ring_src():
	if not AmmoAura.on or game == null or no1 == null or not is_instance_valid(no1):
		return null
	var at: Vector3 = no1.global_position
	for src in AmmoAura.sources(game, team, bool(no1.below)):
		if (src is AmmoTruck and float(src.stock) < 1.0) or not src.can_issue():
			continue
		if Vector2(src.global_position.x - at.x, src.global_position.z - at.z).length() <= AmmoAura.radius_of(src):
			return src
	return null




var _ring_t: = 0.0
func _ring_topup(delta: float) -> void :
	if missiles >= MISSILES:
		_ring_t = 0.0
		return
	_ring_t += delta
	if _ring_t < REARM_TIME:
		return
	_ring_t = 0.0
	var src = _ring_src()
	if src == null or not src.issue():
		return
	missiles += 1
	AmmoAura.handed += 1
	if game.has_method("on_sound"):
		game.on_sound(no1, no1.global_position, Game.Sfx.RESUPPLY, false)
	state_changed.emit()


func _end_run(filled: bool) -> void :
	if filled:
		missiles = MISSILES
	run = Run.NONE
	run_clock = 0.0
	if _depot_base != null and is_instance_valid(_depot_base):
		_depot_base.leave_reload_line(self)
	_depot_base = null
	_depot_truck = null
	_depot = Vector3.INF
	if not filled:
		_dry_t = 0.0
	state_changed.emit()


func _depot_point() -> Vector3:
	_depot_base = null
	_depot_truck = null
	if game == null:
		return Vector3.INF
	var from: Vector3 = no2.global_position
	var best_d: = INF
	var best: = Vector3.INF
	var net = game.get("supply")
	if net != null:
		for f: Fob in net.fobs:
			if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
				continue
			if net.has_method("is_live") and not net.is_live(f):
				continue
			var d: float = from.distance_to(f.global_position)
			if d < best_d:
				best_d = d
				best = f.issue_point(from)
				_depot_base = f
	var vs = game.get("vehicles")
	if vs != null:
		for v in vs:
			if not is_instance_valid(v) or v.team != team or v.dead or v.ammo == null:
				continue
			var tr: AmmoTruck = v.ammo
			if not tr.deployed() or tr.stock < REARM_CRATES:
				continue
			var d: float = from.distance_to(v.global_position)
			if d < best_d:
				best_d = d
				best = tr.issue_point(from)
				_depot_truck = tr
				_depot_base = null
	if best != Vector3.INF:
		return best
	if game.has_method("_home"):
		return game._home(team)
	return Vector3.INF


func _tick_run(delta: float) -> void :
	run_clock += delta
	match run:
		Run.OUT:
			if _flat(no2.global_position, _depot) < REARM_NEAR:
				run = Run.LOAD
				run_clock = 0.0
				no2.halt()
				state_changed.emit()
			elif run_clock > REARM_GIVE_UP:
				_end_run(false)
		Run.LOAD:
			if _depot_base != null:
				if not is_instance_valid(_depot_base) or _depot_base.team != team\
				or _depot_base.hp <= 0.0:
					_end_run(false)
					return
				if not _depot_base.reload_turn(self, REARM_CRATES):
					run_clock = 0.0
					return
			elif _depot_truck != null:
				if not is_instance_valid(_depot_truck) or _depot_truck.veh == null\
				or _depot_truck.veh.dead or not _depot_truck.deployed():
					_end_run(false)
					return
				if _depot_truck.stock < REARM_CRATES:
					run_clock = 0.0
					return
			if run_clock < REARM_TIME:
				return
			if _depot_base != null and is_instance_valid(_depot_base):
				_depot_base.deliver( - REARM_CRATES)
				_depot_base.leave_reload_line(self)
			elif _depot_truck != null and is_instance_valid(_depot_truck):
				_depot_truck.stock = maxf(_depot_truck.stock - REARM_CRATES, 0.0)
			missiles = MISSILES
			run = Run.BACK
			run_clock = 0.0
			_reissuing = true
			brain2.take_order(_told(_back_point()), null)
			_reissuing = false
			state_changed.emit()
		Run.BACK:
			var home: = _back_point()
			if _flat(no2.global_position, home) < 1.4:
				_arrive_back()
			elif run_clock > REARM_GIVE_UP:
				_end_run(false)
				missiles = 0
			elif fmod(run_clock, 3.0) < delta and brain2 != null:


				_reissuing = true
				brain2.take_order(_told(home), null)
				_reissuing = false




func _back_point() -> Vector3:
	if deployed:
		return no2_at()
	return no1.global_position + Vector3(1.2, 0.0, 0.4)


func _arrive_back() -> void :
	run = Run.NONE
	run_clock = 0.0
	_depot_base = null
	_depot_truck = null
	missiles = MISSILES
	if deployed and (state == State.READY or state == State.AIMING
			or state == State.STOOD_TO or state == State.MANNING):
		brain2.clear_order()
		if state == State.READY or state == State.AIMING:
			brain2.suspended = true
			no2.halt()
			_begin_reload(ReloadKind.RUN)
		else:

			rail = Rail.LIVE
			ground_can = true
	else:
		bundle_can = true
		back_can = true
		brain2.clear_order()
	state_changed.emit()











const FLOOR_OUTLINE: = preload("res://scripts/ui/floor_outline.gd")
static var floor_line_on: bool = not UserArgs.args.has("--oldatgmfloor")

static var lined: = 0
var _line: = {}
var _line_b = null
var _line_at: = Vector3.INF
var _line_tick: = 0




static func storey_off(b, y: float) -> bool:
	if b == null or b.fallen:
		return false
	if b.block != null:
		var f: int = b.block.focus
		return f >= 0 and f < int(b.block.storeys) and int(b.block.layout.storey_of_y(y)) != f
	if not b.has_upper or float(b.roof_alpha) > 0.5:
		return false
	return (int(b.focus_floor) >= 2) != (y > float(b.upper_y) - 1.0)


func _tick_floor_line() -> void :
	if launcher == null or not is_instance_valid(launcher):
		return
	var off: = false
	if floor_line_on and FLOOR_OUTLINE.on:
		if deployed:
			var p: Vector3 = launcher.base.origin
			if p.y > 1.2:
				if not p.is_equal_approx(_line_at):
					_line_at = p
					_line_b = game.arena.building_at(p) if game != null and game.get("arena") != null else null
				off = storey_off(_line_b, p.y)
		else:
			off = no1.line_worn()
	if off:

		_line_tick += 1
		if _line.is_empty() or _line_tick >= FLOOR_OUTLINE.EVERY:
			if _line.is_empty():
				lined += 1
			_line_tick = 0
			FLOOR_OUTLINE.wear(launcher, _line, FLOOR_OUTLINE.tint_of(no1))
	elif not _line.is_empty():
		FLOOR_OUTLINE.shed(_line)




func _physics_process(delta: float) -> void :
	if no1 == null or not is_instance_valid(no1):
		return

	_tick_floor_line()
	if freeze:
		return
	if net_copy or Net.puppet():
		clock += delta
		if run != Run.NONE:
			run_clock += delta
		return
	if launcher != null:
		launcher.age_spent(delta)


	if no1.dead or (no2 == null or not is_instance_valid(no2) or no2.dead):
		_dissolve()
		return
	if not _serviceable():
		if state != State.BROKEN:
			_break()
		return
	if state == State.BROKEN:
		_mend()
		return
	if run != Run.NONE:
		_tick_run(delta)
	else:
		_ring_topup(delta)
	clock += delta
	match state:
		State.IDLE:
			_tick_idle(delta)
		State.SETTING:
			if brain2 != null and not brain2.suspended\
			and (no2.global_position.distance_to(no2_at()) < 1.2
					or (CrewStand.on and clock >= SET_UP + CrewStand.WALK_IN_S)):
				brain2.clear_order()
				brain2.suspended = true
				no2.halt()
			_hold_stations(delta)

			if clock >= SET_UP and ( not CrewStand.on or brain2 == null or brain2.suspended):
				_set_up_done()
				_go(State.READY)
				_look_t = 0.0
				if ordered != null and is_instance_valid(ordered) and not ordered.dead:
					_engage(ordered)
		State.READY:
			_hold_stations(delta)
			_tick_ready(delta)
		State.AIMING:
			_hold_stations(delta)
			_tick_aiming(delta)
		State.FIRING:
			_hold_stations(delta)
			launcher.advance(delta)
			if _threatened(delta):
				return
			if clock >= WATCH and (_missile == null or not is_instance_valid(_missile)
					or not _missile.live or clock > WATCH + 6.0):
				_missile = null


				_begin_reload(ReloadKind.SWAP if ground_can else ReloadKind.CLEAR)
		State.RELOADING:
			_hold_stations(delta)
			if clock >= reload_time(reload_kind):
				_reload_done()
		State.PACKING:
			_hold_stations(delta)
			if clock >= PACK_UP:
				_finish_packing()
		State.RELAY:
			_hold_stations(delta)
			var k: = AtgmDrill.seg(clock, 0.7, RELAY - 0.7)
			var yaw: = lerp_angle(relay_from, relay_to, k)
			launcher.base = Transform3D(Basis(Vector3.UP, yaw), launcher.base.origin)
			_restation()
			if clock >= RELAY:
				launcher.yaw = 0.0
				launcher.want_yaw = 0.0
				if target != null and is_instance_valid(target) and not target.dead:
					launcher.lay_to(_aim_at(target))
					_go(State.AIMING)
				else:
					_go(State.READY)
		State.MANNING:
			_tick_manning(delta)
		State.STOOD_TO:
			_tick_stood_to(delta)


func _tick_idle(delta: float) -> void :
	_carry_out_orders()
	if going:
		_tick_going(delta)
		return
	_pack_rest = maxf(_pack_rest - delta, 0.0)
	if missiles <= 0 and run == Run.NONE:
		_dry_t += delta
		if _dry_t >= DRY_RETRY:
			_dry_t = 0.0
			_begin_run()
		return
	if not enabled:
		return
	if not auto_setup:
		_human_reach_setup(delta)
		return
	_trench_wait = maxf(_trench_wait - delta, 0.0)
	if _can_settle(delta):

		if _settle_in_trench():
			return
		_begin_setting(_threat_point())



func _human_reach_setup(delta: float) -> void :
	if not human_reach_setup or going or missiles <= 0:
		return



	if _pack_rest > 0.0 or not _section_settled() or _close_enemy(CLOSE_OUT) or not _on_open_deck(no1):
		return
	_hull_look_t -= delta
	if _hull_look_t > 0.0:
		return
	_hull_look_t = LOOK_EVERY
	var v: = _scan()
	if v == null:
		return
	_begin_setting(v.global_position)


func _tick_ready(delta: float) -> void :
	launcher.advance(delta)
	if _threatened(delta):
		return
	if auto_setup and _section_left():
		_after_pack = -1
		_begin_packing()
		return
	if missiles <= 0:
		if run == Run.NONE:
			_dry_t += delta
			if _dry_t >= 1.0:
				_dry_t = 0.0
				_begin_run()
		_look_t -= delta
		if _look_t <= 0.0:
			_look_t = LOOK_EVERY
			_scan()
		return
	if rail != Rail.LIVE:
		if rail == Rail.SPENT:
			_begin_reload(ReloadKind.SWAP if ground_can else ReloadKind.CLEAR)
		elif ground_can:
			_begin_reload(ReloadKind.MOUNT)
		return
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = LOOK_EVERY
	var v: = _scan()
	if ordered != null and ( not is_instance_valid(ordered) or ordered.dead
			or not refusal_on(ordered).is_empty()):
		ordered = null
	if ordered != null and _clear_line(ordered):
		v = ordered
	if v != null:
		_engage(v)
	elif target == null:

		var p: = _threat_point()
		if p != Vector3.INF and not launcher.needs_relay(p):
			launcher.lay_to(p + Vector3.UP * 1.2)


func _tick_aiming(delta: float) -> void :
	if _threatened(delta):
		return
	if target == null or not is_instance_valid(target) or target.dead\
	or _flat(_origin(), target.global_position) > reach() * 1.05:
		target = null
		_go(State.READY)
		return
	if launcher.needs_relay(target.global_position):
		_engage(target)
		return
	launcher.lay_to(_aim_at(target))
	launcher.advance(delta)

	if fmod(clock, 0.5) < delta and not _clear_line(target):
		target = null
		_go(State.READY)
		return
	if clock >= LOCK and launcher.laid():
		_launch()






func _tick_manning(delta: float) -> void :
	var s1: = seat_at()
	var s2: = no2_at()
	if not _manned:
		var there: = _flat(no1.global_position, s1) < 1.3\
		and (run != Run.NONE or _flat(no2.global_position, s2) < 1.3)
		if there or clock > 30.0:
			_manned = true
			_manned_at = clock
			_suspend_brains()
		elif fmod(clock, 2.0) < delta:
			_reissuing = true
			brain1.take_order(_told(s1), null)
			if run == Run.NONE:
				brain2.take_order(_told(s2), null)
			_reissuing = false
		return
	_hold_stations(delta)
	if clock - _manned_at >= SIT_DOWN:
		_go(State.READY)


func _go_manning() -> void :
	_go(State.MANNING)
	_manned = false
	_reissuing = true
	if brain1 != null:
		brain1.suspended = false
		brain1.take_order(_told(seat_at()), null)
	if brain2 != null and run == Run.NONE:
		brain2.suspended = false
		brain2.take_order(_told(no2_at()), null)
	_reissuing = false


func _tick_stood_to(delta: float) -> void :
	_threat_t -= delta
	if _threat_t > 0.0:
		return
	_threat_t = THREAT_LOOK
	if _close_enemy(CLOSE_OUT):
		_quiet_t = 0.0
		return
	_quiet_t += THREAT_LOOK
	if _quiet_t >= QUIET:
		_go_manning()




func _set_up_done() -> void :
	if bundle_can:
		rail = Rail.LIVE
		ground_can = back_can
	elif back_can:
		rail = Rail.LIVE
		ground_can = false
	else:
		rail = Rail.EMPTY
		ground_can = false
	bundle_can = false
	back_can = false
	_recount()


func _begin_reload(kind: int) -> void :
	reload_kind = kind
	_go(State.RELOADING)


func _reload_done() -> void :
	match reload_kind:
		ReloadKind.SWAP, ReloadKind.MOUNT:
			rail = Rail.LIVE
			ground_can = false
		ReloadKind.CLEAR:
			rail = Rail.EMPTY
		ReloadKind.RUN:
			rail = Rail.LIVE
			ground_can = true
	_recount()
	_go(State.READY)
	if missiles <= 0:
		_begin_run()



func _recount() -> void :
	if run == Run.BACK:
		missiles = MISSILES
	elif deployed:
		missiles = int(rail == Rail.LIVE) + int(ground_can)
	else:
		missiles = int(bundle_can) + int(back_can)



func _threatened(delta: float) -> bool:
	_threat_t -= delta
	if _threat_t > 0.0:
		return false
	_threat_t = THREAT_LOOK
	if not _close_enemy(CLOSE_IN):
		return false
	target = null
	_quiet_t = 0.0
	_go(State.STOOD_TO)
	_reissuing = true
	for b in [brain1, brain2]:
		if b == null or not is_instance_valid(b):
			continue
		if b == brain2 and run != Run.NONE:
			continue
		b.suspended = false

		b.take_order(_told(launcher.base.origin), null, 9.0)
	_reissuing = false
	return true




func _break() -> void :
	if run != Run.NONE:
		_end_run(false)
	_drop_site()
	if _after_pack == 2:
		_after_pack = -1
	target = null
	_release_brains()
	for b in [brain1, brain2]:
		if b != null and is_instance_valid(b):
			b.clear_order()
	_go(State.BROKEN)


func _mend() -> void :
	if deployed:
		_go_manning()
	else:
		_go(State.IDLE)




func _dissolve() -> void :
	_release_brains()
	for m in [no1, no2]:
		if m != null and is_instance_valid(m) and m.atgm_team == self:
			m.atgm_team = null
	for d in [drill1, drill2]:
		if d != null:
			d.detach()
	drill1 = null
	drill2 = null

	FLOOR_OUTLINE.shed(_line)
	if launcher != null and is_instance_valid(launcher):
		if deployed:
			var l: = launcher
			launcher = null
			l.place_assembled(rail != Rail.EMPTY)
			l.can_spare.visible = false
			var tw: = l.create_tween()
			tw.tween_interval(ABANDON_LIFE)
			tw.tween_callback(l.queue_free)
			l.reparent(game if game != null else get_parent())
		else:
			launcher.queue_free()
			launcher = null
	teams.erase(self)
	queue_free()



func dismantle() -> void :
	_release_brains()
	if launcher != null and is_instance_valid(launcher):
		launcher.queue_free()
	launcher = null
	deployed = false
	_go(State.IDLE)







func seat_at() -> Vector3:
	return _seat_w if _seat_w != Vector3.INF else launcher.world(SEAT)


func no2_at() -> Vector3:
	return _no2_w if _no2_w != Vector3.INF else launcher.world(NO2_AT)




func _told(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z) if deployed and site_kind == SITE.Kind.TRENCH else p





const SPARE_ROOM: = 0.22


func _spare_fit() -> void :
	spare_l = SPARE_AT
	if launcher == null or game == null or not stand:
		return
	var runs = SITE._runs(game)
	if runs == null:
		return
	var hub: Vector3 = launcher.base.origin
	if float(runs.sdf(hub.x, hub.z)) >= 0.0:
		return
	var k: = 1.0
	while k > 0.35:
		var p: Vector3 = launcher.world(Vector3(SPARE_AT.x * k, 0.0, SPARE_AT.z))
		if float(runs.sdf(p.x, p.z)) <= - SPARE_ROOM:
			break
		k -= 0.1
	spare_l = Vector3(SPARE_AT.x * k, 0.0, SPARE_AT.z)



func _restation() -> void :
	_seat_w = Vector3.INF
	_no2_w = Vector3.INF
	_spare_fit()
	if not stand or launcher == null:
		return
	_seat_w = launcher.world(SITE.SEAT_STAND)
	_no2_w = launcher.world(NO2_AT)
	if site_kind == SITE.Kind.TRENCH and game != null:
		var runs = SITE._runs(game)
		if runs != null:
			var fy: float = launcher.base.origin.y
			_seat_w = SITE._into(runs, _seat_w, fy)
			_no2_w = SITE._into(runs, _no2_w, fy)


func _hold_stations(delta: float) -> void :
	if not deployed:
		return
	_walk_to(no1, seat_at(), delta)

	if run == Run.NONE and not (CrewStand.on and state == State.SETTING and brain2 != null and not brain2.suspended):
		_walk_to(no2, no2_at(), delta)
	var f: = launcher.facing()
	no1.face(f)
	if run == Run.NONE:

		no2.face((f + launcher.base.basis.x * -0.35).normalized())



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
	var step: float = minf(Soldier.WALK_SPEED * 0.7 * delta, d.length())
	m.drive_carried(d.normalized() * Soldier.WALK_SPEED * 0.7)
	m.global_position += d.normalized() * step










static var ai_trench_on: bool = not UserArgs.args.has("--noaiatgmtrench")
const AI_TRENCH_REACH: = 3.0
const AI_TRENCH_AGAIN: = 120.0

const AI_TRENCH_OPEN: = 5
const AI_TRENCH_FAR: = 149.0
var _trench_wait: = 0.0

static var ai_trenched: = 0


func _settle_in_trench() -> bool:
	if not ai_trench_on or not SITE.on or _trench_wait > 0.0 or game == null:
		return false
	var runs = SITE._runs(game)
	if runs == null:
		return false
	var at: Vector3 = no1.global_position
	if at.y > SITE.UP_Y - 0.2:
		return false
	var d: float = runs.sdf(at.x, at.z)
	if d < 0.0 or d >= AI_TRENCH_REACH:
		return false
	var mid: Vector2 = runs.ridge_point(Vector2(at.x, at.z), AI_TRENCH_REACH)
	if mid == Vector2.INF:
		return false
	_trench_wait = AI_TRENCH_AGAIN
	var tp: = _threat_point()
	var f: = _flat_dir(tp - at) if tp != Vector3.INF else Vector3.ZERO



	var st: Dictionary = SITE.find(game, team, Vector3(mid.x, 0.0, mid.y), f, tp)
	if not bool(st.ok):
		return false
	var open_n: = 0
	for r in SITE.fan(game, st, 9):
		if float(r) >= AI_TRENCH_FAR:
			open_n += 1
	if open_n < AI_TRENCH_OPEN:
		return false
	if not place(Vector3(mid.x, 0.0, mid.y), f):
		return false
	ai_trenched += 1
	return true


func _can_settle(delta: float) -> bool:
	var p1: Vector3 = no1.global_position
	var p2: Vector3 = no2.global_position
	var still: = _flat(p1, _still_at1) < STILL_SPAN and _flat(p2, _still_at2) < STILL_SPAN\
	and not no1.stowed() and not no2.stowed() and not no1.below and not no2.below\
	and _flat(p1, p2) < PAIR_NEAR and _on_open_deck(no1) and _on_open_deck(no2)
	if still:
		_still_t += delta
	else:
		_still_t = 0.0
		_still_at1 = p1
		_still_at2 = p2
	if _still_t < SETTLE or _pack_rest > 0.0:
		return false
	if not _section_settled():
		return false
	if _close_enemy(CLOSE_OUT):
		return false
	return true


func _on_open_deck(m: Soldier) -> bool:
	if m.dead or m.downed or m.stowed() or m.carrier != null or m.seated\
	or m.below or m.in_melee or m.surrendered or m.blast_helpless():
		return false
	return absf(m.global_position.y - _ground_y(m.global_position)) < 0.6


func _section_moving(at: Vector3, r: float) -> bool:
	var sq = brain1.squad if brain1 != null else null
	if sq == null or not is_instance_valid(sq):
		return false
	return (sq.cmd == Squad.Cmd.MOVE or sq.cmd == Squad.Cmd.FLANK_L
		or sq.cmd == Squad.Cmd.FLANK_R or sq.cmd == Squad.Cmd.CAPTURE
		or sq.cmd == Squad.Cmd.WITHDRAW) and _flat(sq.cmd_at, at) > r


func _section_settled() -> bool:
	var at: Vector3 = no1.global_position
	if _section_moving(at, LEASH_IN):
		return false
	if brain1.has_order() and brain1.order_at != Vector3.INF:
		return _flat(brain1.order_at, at) <= LEASH_OUT
	if brain1._holds_when_released():
		return true
	var sq = brain1.squad
	if sq == null or not is_instance_valid(sq) or sq.cmd != Squad.Cmd.NONE:
		return true
	return _flat(sq.objective, at) <= LEASH_IN


func _section_left() -> bool:
	var at: = launcher.base.origin
	if _section_moving(at, LEASH_OUT):
		return true
	var sq = brain1.squad if brain1 != null else null
	if sq == null or not is_instance_valid(sq) or sq.cmd != Squad.Cmd.NONE:
		return false
	return _flat(sq.objective, at) > LEASH_OUT






func _scan() -> Vehicle:
	_sighted.clear()
	if game == null or game.get("vehicles") == null:
		return null
	var best: Vehicle = null
	var best_s: = - INF
	var from: = _origin()
	var reach_now: = reach()
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team == team:
			continue
		var d: = _flat(from, v.global_position)
		if d > reach_now or d < MIN_RANGE:
			continue

		if v.heli != null and (miss_on or not _hover_target(v)):
			continue
		if not _clear_line(v):
			continue
		_sighted[v.get_instance_id()] = true
		var s: = _score(v, d)
		if s > best_s:
			best_s = s
			best = v
	return best




func _score(v: Vehicle, d: float) -> float:
	var k: = 3.0
	match v.kind:
		Vehicle.Kind.TANK, Vehicle.Kind.LEOPARD, Vehicle.Kind.T90, Vehicle.Kind.T72:
			k = 10.0
		Vehicle.Kind.APC, Vehicle.Kind.MTLB, Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, Vehicle.Kind.STRYKER, \
		Vehicle.Kind.BTR:
			k = 8.0
		Vehicle.Kind.SAM, Vehicle.Kind.ARTILLERY, Vehicle.Kind.GRAD, Vehicle.Kind.BM13:
			k = 6.5


		Vehicle.Kind.TOS:
			k = 9.5
		Vehicle.Kind.HIND, Vehicle.Kind.APACHE:
			k = 7.0
		Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO:
			k = 7.5
		Vehicle.Kind.TECHNICAL, Vehicle.Kind.BLACKHAWK:
			k = 5.0
		Vehicle.Kind.BRIDGE, Vehicle.Kind.AMMO, Vehicle.Kind.RADAR, Vehicle.Kind.EXCAVATOR:
			k = 3.5
		Vehicle.Kind.TRUCK:
			k = 2.0
	return k * 100.0 - d * 0.35




func _hover_target(v: Vehicle) -> bool:
	var agl: = v.global_position.y - _ground_y(v.global_position)
	if agl > 35.0:
		return false
	var vel = v.get("velocity")
	return vel is Vector3 and Vector2((vel as Vector3).x, (vel as Vector3).z).length() < 7.0



static var roof_shot_on: bool = not UserArgs.args.has("--oldroofatgm")
const ROOF_EDGE: = 14.0




func _clear_line(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v) or launcher == null:
		return false
	var space: = no1.get_world_3d().direct_space_state
	var from: = launcher.eye_point() + Vector3.UP * 0.15
	var to: = _aim_at(v)
	_ray.from = from
	_ray.to = to
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	_ray.exclude = [v.get_rid()]
	var hit: = space.intersect_ray(_ray)
	if hit.is_empty():
		return true

	if (hit.position as Vector3).distance_to(to) < 1.2:
		return true




	if roof_shot_on and from.y >= ROOF_REACH.LOW_ROOF:
		return _over_edge(space, launcher.muzzle_point(), to, hit, v) != Vector3.INF
	return false









const EDGE_CLEAR: = 0.8
const EDGE_RISE: = deg_to_rad(35.0)
static var edge_shots: = 0


static func _over_edge(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, hit: Dictionary, v: Vehicle) -> Vector3:
	var hp: = hit.position as Vector3
	var flat: = Vector2(hp.x - from.x, hp.z - from.z)
	if flat.length() > ROOF_EDGE or hp.y < from.y - 4.0:
		return Vector3.INF
	var along: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	if along.length_squared() < 0.01:
		return Vector3.INF
	along = along.normalized()

	var past: = hp + along * 0.35
	var top_q: = PhysicsRayQueryParameters3D.create(Vector3(past.x, from.y + 4.0, past.z), Vector3(past.x, hp.y - 3.0, past.z), 
		Soldier.LAYER_WORLD)
	var top_hit: = space.intersect_ray(top_q)
	var top: float = (top_hit.position as Vector3).y if not top_hit.is_empty() else hp.y
	var over: = Vector3(past.x, maxf(top, hp.y) + EDGE_CLEAR, past.z) + along * 0.4
	var run: = Vector2(over.x - from.x, over.z - from.z).length()
	if run < 0.5 or atan2(over.y - from.y, run) > EDGE_RISE:
		return Vector3.INF
	var q1: = PhysicsRayQueryParameters3D.create(from, over, Soldier.LAYER_WORLD)
	if not space.intersect_ray(q1).is_empty():
		return Vector3.INF
	var q2: = PhysicsRayQueryParameters3D.create(over, to, Soldier.LAYER_WORLD)
	if v != null:
		q2.exclude = [v.get_rid()]
	var h2: = space.intersect_ray(q2)
	if not h2.is_empty() and (h2.position as Vector3).distance_to(to) >= 1.2:
		return Vector3.INF
	return over






static func line_open(space: PhysicsDirectSpaceState3D, eye: Vector3, muzzle: Vector3, to: Vector3, v: Vehicle) -> bool:
	var q: = PhysicsRayQueryParameters3D.create(eye, to, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	if v != null:
		q.exclude = [v.get_rid()]
	var hit: = space.intersect_ray(q)
	if hit.is_empty() or (v != null and (hit.position as Vector3).distance_to(to) < 1.2):
		return true
	if roof_shot_on and eye.y >= ROOF_REACH.LOW_ROOF:
		return _over_edge(space, muzzle, to, hit, v) != Vector3.INF
	return false



static func _aim_at(v: Vehicle) -> Vector3:
	var h: float = Vehicle.HULL[v.kind].y if v.kind < Vehicle.HULL.size() else 2.0
	return v.global_position + Vector3.UP * h * 0.6




static func sees_hull(v: Object, for_team: int) -> bool:
	if v == null:
		return false
	var id: = v.get_instance_id()
	for t in teams:
		if is_instance_valid(t) and t.team == for_team and t.in_action()\
		and t._sighted.has(id):
			return true
	return false


func _close_enemy(r: float) -> bool:
	if game == null or game.get("soldiers") == null:
		return false
	var at: = _origin()
	for s: Soldier in game.soldiers:
		if s.team == team or s.dead or s.downed or s.surrendered or s.stowed()\
		or s.below or s.concealed:
			continue
		if _flat(s.global_position, at) > r:
			continue
		if _seen_at(s.global_position):
			return true
	return false




func _seen_at(at: Vector3) -> bool:
	for o: Soldier in game.soldiers:
		if o.team != team or o.dead or o.downed or o.surrendered or o.stowed() or o.below:
			continue
		var r: float = o.cls.sight_range
		if o.global_position.y >= ROOF_REACH.LOW_ROOF:
			r *= ROOF_REACH.reach_k(o)
		if o.global_position.distance_to(at) <= r:
			return true
	return false




func _threat_point() -> Vector3:
	var here: Vector3 = no1.global_position
	var best: = Vector3.INF
	var best_d: = RANGE
	if game != null and game.get("vehicles") != null:
		for v in game.vehicles:
			if not is_instance_valid(v) or v.dead or v.team == team or v.heli != null:
				continue
			var d: = _flat(here, v.global_position)
			if d < best_d and d > MIN_RANGE and _seen_at(v.global_position):
				best_d = d
				best = v.global_position
	if best != Vector3.INF:
		return best
	if game != null and game.get("soldiers") != null:
		best_d = 160.0
		for s: Soldier in game.soldiers:
			if s.team == team or s.dead or s.surrendered or s.stowed() or s.below:
				continue
			var d: = _flat(here, s.global_position)
			if d < best_d and d > 8.0 and _seen_at(s.global_position):
				best_d = d
				best = s.global_position
	if best != Vector3.INF:
		return best

	if game != null and game.has_method("enemy_home") and (team == 0 or team == 1 or Game.three_sides):
		var h: Vector3 = game.enemy_home(team)
		if _flat(h, here) > 5.0:
			return h
	return here - no1.global_transform.basis.z * 60.0




func _origin() -> Vector3:
	if deployed and launcher != null:
		return launcher.base.origin
	return no1.global_position if no1 != null and is_instance_valid(no1) else Vector3.ZERO


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _flat_dir(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 0.0004 else Vector3.FORWARD


func _ground_y(at: Vector3) -> float:
	if no1 == null or not is_instance_valid(no1):
		return at.y
	var space: = no1.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(
		Vector3(at.x, at.y + 30.0, at.z), Vector3(at.x, at.y - 30.0, at.z), Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	return (hit.position as Vector3).y if not hit.is_empty() else at.y








func net_pack(ider: Callable) -> Array:
	var b: = launcher.base if launcher != null else Transform3D.IDENTITY
	var f: = (int(bundle_can) | int(back_can) << 1 | int(ground_can) << 2
		| int(deployed) << 3 | int(going or _after_pack == 2) << 4 | int(stand) << 5)
	var no2_id: = int(ider.call(no2)) if no2 != null and is_instance_valid(no2)\
	and ider.is_valid() else 0
	var tgt_id: = int(ider.call(target)) if target != null and is_instance_valid(target)\
	and ider.is_valid() else 0
	return [no2_id, state, run, clock, run_clock, missiles, f, rail, reload_kind, 
		b.origin, atan2(b.basis.z.x, b.basis.z.z), 
		launcher.yaw if launcher != null else 0.0, 
		launcher.pitch if launcher != null else 0.0, 
		tgt_id, relay_from, relay_to, rise]





func net_apply(a: Array, resolver: Callable) -> void :
	if a.size() < 16:
		return
	net_copy = true
	var no2_now = resolver.call(int(a[0])) if int(a[0]) != 0 and resolver.is_valid() else null
	if no2_now is Soldier and no2_now != no2:
		no2 = no2_now
		no2.atgm_team = self
		if drill2 != null:
			drill2.detach()
		drill2 = AtgmDrill.new(self, no2, 1)
	var s: = int(a[1])
	var c: = float(a[3])
	if s != state:
		state = s
		clock = c
		_act_serial += 1
		state_changed.emit()
	elif absf(clock - c) > 0.35:
		clock = c
	var r: = int(a[2])
	if r != run or absf(run_clock - float(a[4])) > 0.5:
		run_clock = float(a[4])
	run = r
	missiles = int(a[5])
	var f: = int(a[6])
	bundle_can = f & 1 != 0
	back_can = f & 2 != 0
	ground_can = f & 4 != 0
	deployed = f & 8 != 0

	going = f & 16 != 0
	stand = f & 32 != 0
	rise = float(a[16]) if a.size() > 16 else 0.0
	rail = int(a[7])
	reload_kind = int(a[8])
	if launcher != null:
		var at: Vector3 = a[9]
		launcher.base = Transform3D(Basis(Vector3.UP, float(a[10])), at)
		launcher.yaw = float(a[11])
		launcher.pitch = float(a[12])

		if _spare_stand != stand or not _spare_for.is_equal_approx(launcher.base):
			_spare_for = launcher.base
			_spare_stand = stand
			_spare_fit()
	var tv = resolver.call(int(a[13])) if int(a[13]) != 0 and resolver.is_valid() else null
	target = tv as Vehicle if tv is Vehicle else null
	relay_from = float(a[14])
	relay_to = float(a[15])




static func wire_of(s: Soldier, ider: Callable) -> Array:
	var t: = of(s)
	if t == null or t.no1 != s:
		return []
	return t.net_pack(ider)



static func wire_to(s: Soldier, v, resolver: Callable) -> void :
	if s == null:
		return
	var t: = of(s)
	if not (v is Array) or (v as Array).is_empty():


		if t != null and t.net_copy and t.no1 == s:
			t._dissolve()
		return
	if t == null:
		t = stand_in(s.game, s)
	t.net_apply(v as Array, resolver)




static func stand_in(g: Node, s: Soldier) -> AtgmTeam:
	var t: = AtgmTeam.new()
	t.name = "AtgmTeam"
	t.net_copy = true
	t.game = g
	t.team = s.team
	t.no1 = s
	t.auto_setup = false
	s.add_child(t)
	s.atgm_team = t
	t._build_props()
	return t







func _process(delta: float) -> void :
	if launcher == null or not is_instance_valid(launcher):
		return
	if net_copy:

		pass
	for d in [drill1, drill2]:
		if d != null and d._pose == null:
			d.attach()
	AtgmDrill.place_static(self)
	launcher.age_spent(delta if net_copy else 0.0)
	_throw_empties()




func _throw_empties() -> void :
	if _dropped_for == _act_serial or not deployed:
		return
	var when : = -1.0
	if state == State.RELOADING and (reload_kind == ReloadKind.SWAP
			or reload_kind == ReloadKind.CLEAR):
		when = 2.3
	elif state == State.PACKING and rail == Rail.SPENT:
		when = 2.2
	if when < 0.0 or clock < when :
		return
	_dropped_for = _act_serial
	var xf: = AtgmDrill._spent_xf(launcher)
	if stand and game != null:
		var runs = SITE._runs(game)
		if runs != null and float(runs.sdf(launcher.base.origin.x, launcher.base.origin.z)) < 0.0:
			var p: Vector3 = SITE._into(runs, xf.origin, xf.origin.y)
			xf.origin = Vector3(p.x, xf.origin.y, p.z)
	launcher.drop_spent(xf)
