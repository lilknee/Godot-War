class_name HatchGunner
extends Node3D






























































enum {EMPTY, UP, DUCK, BLIND, SLUMP, FALLEN}
const STATE_NAME: = ["EMPTY", "UP", "DUCK", "BLIND", "SLUMP", "FALLEN"]

static var enabled: = not UserArgs.args.has("--nohatchgunner")

static var live: Array = []







const STAND_BACK: = 0.3
const STAND_Y: = -0.8


const DUCK_DROP: = 0.88
const BLIND_DROP: = 0.55
const GONE_DROP: = 1.4

const DROP_RATE: = 5.6
const RISE_RATE: = 2.2



const FEAR_R: = 2.6
const FEAR_ROUND: = 0.34
const FEAR_DECAY: = 0.55
const BLAST_FEAR: = 26.0
const BLAST_FEAR_K: = 1.7
const DUCK_AT: = 0.62
const RISE_AT: = 0.22
const DUCK_MIN: = 1.1
const PANIC: = 1.7

const BLIND_BURST: = Vector2(0.9, 1.7)
const BLIND_GAP: = Vector2(1.0, 2.4)
const BLIND_WILD: = 3.4

const BLIND_TRAVERSE: = 0.35













const MOUNT_GAIN: = 0.46
const MOUNT_SETTLE: = 1.6

const MOUNT_STILL: = 1.0
static var mount_on: = not UserArgs.args.has("--oldmountaim")

static var mount_gain: = MOUNT_GAIN

const HIT_R: = 0.34
const HIT_P: = 0.22
const BLIND_EXPOSE: = 0.1
const BLAST_KILL: = 0.85
const BLAST_ON_TOP: = 1.4

const HEAD_UP: = 1.62
const CHEST_UP: = 1.3





const SLUMP_DROP: = 0.3
const SLUMP_BEND: = 1.12
const SLUMP_NOD: = 0.55
const SLUMP_ROLL: = 0.22

const SLUMP_WN: = 9.0
const SLUMP_ZETA: = 0.42

const FALL_G: = 9.8
const FALL_BACK: = 0.55
const SLUMP_SHARE: = 0.55
const LID_OPEN: = deg_to_rad(105.0)
const LID_RATE: = 2.4

var veh: Vehicle = null
var game: Node = null
var turret: Node3D = null
var gun: Node3D = null
var lid: Node3D = null
var grip_l: Node3D = null
var grip_r: Node3D = null
var muzzle: Node3D = null
var man: Soldier = null
var state: = EMPTY
var fear: = 0.0
var _hold: = 0.0
var _blind_t: = 0.0
var _blind_on: = false
var _drop: = GONE_DROP
var _rest: = Vector3.ZERO
var _deaths: = 0
var _death_t: = 0.0
var _bend: = 0.0
var _bend_v: = 0.0
var _fall_v: = 0.0
var _lid: = 0.0
var _mod: HatchPose = null
var _dead_hull: = false

var _laid_id: = 0
var _laid_t: = 0.0




var _head_pt: = Vector3.ZERO
var _team: = -1
var _in_fire: = false
var _seen: = false

var _ticked: = -1

var near_rounds: = 0
var hits_taken: = 0
var ducks: = 0
var blind_bursts: = 0




func setup(v: Vehicle, g: Node, t: Node3D) -> bool:
	veh = v
	game = g
	turret = t
	gun = t.get_node_or_null("Gun") as Node3D
	lid = t.get_node_or_null("Lid") as Node3D
	if gun == null:
		return false
	grip_l = gun.get_node_or_null("GripL") as Node3D
	grip_r = gun.get_node_or_null("GripR") as Node3D
	muzzle = gun.get_node_or_null("Muzzle") as Node3D
	if grip_l == null or grip_r == null or muzzle == null:
		return false
	var mid: Vector3 = turret.to_local((grip_l.global_position + grip_r.global_position) * 0.5)\
	if turret.is_inside_tree() else gun.position + (grip_l.position + grip_r.position) * 0.5
	_rest = Vector3(mid.x, STAND_Y, mid.z + STAND_BACK)


	var stand: = t.get_node_or_null("Stand") as Node3D
	if stand != null:
		_rest = stand.position
	man = _build_man()
	if man == null:
		return false
	process_mode = Node.PROCESS_MODE_ALWAYS
	state = UP if _seat_alive() else EMPTY
	_drop = 0.0 if state == UP else GONE_DROP
	_lid = 1.0 if state == UP else 0.0
	live.append(self)



	if turret.is_inside_tree():
		_place(0.0)
	else:
		_place.call_deferred(0.0)
	return true


func _exit_tree() -> void :
	live.erase(self)





func _process(_delta: float) -> void :
	if man == null or _dead_hull or _ticked == Engine.get_process_frames():
		return
	_pose(0.0)


func _build_man() -> Soldier:
	if not (game is Game) or game._model == null or game._anims == null:
		return null
	var s: = Soldier.new()
	s.name = "HatchGunner"
	turret.add_child(s)


	s.look = Faction.look_for_name(Game.faction_of(veh.team), String(veh.name))
	s.setup(game.model_for(veh.team, s.look), game.anims_for(veh.team, s.look), 
		veh.team, game, SoldierClass.make(SoldierClass.Kind.LMG))
	s.carrier = veh
	s.on_hull = true
	s.collision_layer = 0
	s.collision_mask = 0
	for shape in s.find_children("*", "CollisionShape3D", true, false):
		(shape as CollisionShape3D).disabled = true
	s.set_weapon_hidden(true)
	s.stop_aiming()
	if s._pose != null:
		s._pose.gun_stand = true
		var skel: = s._pose.get_skeleton()
		if skel != null:


			skel.process_mode = Node.PROCESS_MODE_ALWAYS
			_mod = HatchPose.new()
			_mod.name = "HatchPose"
			_mod.pose = s._pose
			skel.add_child(_mod)
	return s


func _seat_alive() -> bool:
	return veh.crew == null or veh.crew.can_shoot()






func tick(delta: float) -> void :
	if man == null or _dead_hull:
		return
	fear = maxf(0.0, fear - FEAR_DECAY * delta)
	_hold = maxf(0.0, _hold - delta)
	var alive: = _seat_alive()
	match state:
		EMPTY:
			if alive:
				_rise()
		UP:
			if not alive:
				_die(man.global_position + Vector3.UP * HEAD_UP)
			elif fear > DUCK_AT:
				_duck()
		DUCK, BLIND:
			if not alive:
				_die(man.global_position + Vector3.UP * HEAD_UP)
			elif fear < RISE_AT and _hold <= 0.0:
				state = UP
				_blind_on = false
			else:
				_tick_blind(delta)
		SLUMP, FALLEN:
			_death_t += delta


			if alive and veh.crew != null:
				_rise()
	_place(delta)
	_tick_laid(delta)


	if state == UP:
		man._cache_points()



func _tick_laid(delta: float) -> void :
	var t = veh._mg_target
	var id: int = t.get_instance_id() if t != null and is_instance_valid(t) and not t.dead else 0
	if id == 0 or state != UP or absf(veh._speed) > MOUNT_STILL or id != _laid_id:
		_laid_id = id
		_laid_t = 0.0
		return
	_laid_t += delta


func _rise() -> void :
	state = UP
	_blind_on = false
	fear = 0.0
	_bend = 0.0
	_bend_v = 0.0
	_fall_v = 0.0
	if man != null:
		man.visible = true

	_drop = GONE_DROP


func _duck() -> void :
	state = DUCK
	_hold = DUCK_MIN
	_blind_t = randf_range(BLIND_GAP.x, BLIND_GAP.y) * 0.6
	_blind_on = false
	ducks += 1




func _tick_blind(delta: float) -> void :
	var has: = veh._mg_target != null and is_instance_valid(veh._mg_target)\
	and not veh._mg_target.dead
	if not has or fear > PANIC:
		_blind_on = false
		state = DUCK
		return
	_blind_t -= delta
	if _blind_t > 0.0:
		return
	_blind_on = not _blind_on
	if _blind_on:
		state = BLIND
		blind_bursts += 1
		_blind_t = randf_range(BLIND_BURST.x, BLIND_BURST.y)
	else:
		state = DUCK
		_blind_t = randf_range(BLIND_GAP.x, BLIND_GAP.y)


func _die(at: Vector3) -> void :
	_deaths += 1
	_death_t = 0.0
	_blind_on = false
	_bend_v = 0.0
	_fall_v = 0.0
	state = SLUMP if _deal(_deaths) < SLUMP_SHARE else FALLEN
	if game != null and game.has_method("on_sound") and state == SLUMP:
		game.on_sound(null, at, Game.Sfx.IMPACT)




func _deal(n: int) -> float:
	return float(hash(String(veh.name) + "#" + str(n)) % 1000) / 1000.0




func _killed(at: Vector3) -> void :
	if state == EMPTY or state == SLUMP or state == FALLEN:
		return
	hits_taken += 1
	if veh.crew != null and VehicleCrew.enabled:
		veh.crew.kill(VehicleCrew.GUNNER, at, true)
	_die(at)



func may_fire() -> bool:
	if _dead_hull:
		return false
	if state == UP:
		return _drop < 0.12
	return state == BLIND and _blind_on and _drop > BLIND_DROP * 0.7



func traverse() -> float:
	if state == UP:
		return 1.0 if _drop < 0.4 else 0.0
	return BLIND_TRAVERSE if state == BLIND else 0.0



func wild() -> float:
	if state == BLIND:
		return BLIND_WILD
	if mount_on and state == UP and _laid_t > 0.0:
		return lerpf(1.0, mount_gain, clampf(_laid_t / MOUNT_SETTLE, 0.0, 1.0))
	return 1.0



func exposed() -> bool:
	return state == UP and _drop < 0.35 and not _dead_hull and man != null




func _exposure() -> float:
	if state == UP:
		return clampf(1.0 - _drop / 0.6, 0.0, 1.0)
	return BLIND_EXPOSE if state == BLIND else 0.0


func head_point() -> Vector3:
	return man.global_position + Vector3.UP * HEAD_UP if man != null else turret.global_position






static func round_past(team: int, from: Vector3, to: Vector3) -> void :

	var x0: = minf(from.x, to.x) - FEAR_R
	var x1: = maxf(from.x, to.x) + FEAR_R
	var z0: = minf(from.z, to.z) - FEAR_R
	var z1: = maxf(from.z, to.z) + FEAR_R
	for h in live:
		if not h._in_fire or h._team == team:
			continue
		var p: Vector3 = h._head_pt
		if p.x < x0 or p.x > x1 or p.z < z0 or p.z > z1:
			continue
		var d: = _seg_dist(p, from, to)
		var dc: = _seg_dist(p + Vector3.DOWN * (HEAD_UP - CHEST_UP), from, to)
		var dm: = minf(d, dc)
		if dm > FEAR_R:
			continue
		h.near_rounds += 1
		h.fear += (1.0 - dm / FEAR_R) * FEAR_ROUND
		if dm < HIT_R and randf() < HIT_P * h._exposure():
			h._killed(p)




static func blast(at: Vector3, lethal: float, radius: float) -> void :
	for h in live:
		if not h._in_fire:
			continue
		var p: Vector3 = h._head_pt
		var d: = p.distance_to(at)
		var reach: = BLAST_FEAR + radius * 2.0
		if d > reach:
			continue
		h.fear += (1.0 - d / reach) * BLAST_FEAR_K
		var kill_r: float = lethal * (BLAST_KILL if h.state == UP else BLAST_KILL * 0.33)

		var flat: = Vector2(at.x - p.x, at.z - p.z).length()
		var deck_y: float = h.veh.global_position.y + 1.6
		if d < kill_r or (flat < BLAST_ON_TOP and at.y > deck_y):
			h._killed(p)


static func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-06:
		return p.distance_to(a)
	var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)




static func offer(team: int, from: Vector3, reach: float, into: Array) -> void :
	var r2: = reach * reach
	for h in live:
		if not h._seen or h._team == team:
			continue
		if (h._head_pt as Vector3).distance_squared_to(from) < r2:
			into.append(h.man)




func hull_dead() -> void :
	_dead_hull = true
	_in_fire = false
	_seen = false
	live.erase(self)
	if man != null:
		man.visible = false





func _place(delta: float) -> void :
	if man == null:
		return
	var want: = 0.0
	match state:
		EMPTY:
			want = GONE_DROP
		UP:
			want = 0.0
		DUCK:
			want = DUCK_DROP
		BLIND:
			want = BLIND_DROP if _blind_on or delta == 0.0 else DUCK_DROP
		SLUMP:
			want = SLUMP_DROP
		FALLEN:
			want = GONE_DROP
	if state == FALLEN:

		_fall_v += FALL_G * delta
		_drop = minf(GONE_DROP, _drop + _fall_v * delta)
	elif delta <= 0.0:
		_drop = want
	else:
		var rate: = DROP_RATE if want > _drop else RISE_RATE
		_drop = move_toward(_drop, want, rate * delta)
	man.position = _rest + Vector3.DOWN * _drop
	_ticked = Engine.get_process_frames()
	_head_pt = man.global_position + Vector3.UP * HEAD_UP if man.is_inside_tree() else _head_pt
	_team = veh.team
	_in_fire = not _dead_hull and state != EMPTY and state != SLUMP and state != FALLEN
	_seen = _in_fire and state == UP and _drop < 0.35
	man.visible = not (state == EMPTY and _drop >= GONE_DROP - 0.01)\
	and not (state == FALLEN and _drop >= GONE_DROP - 0.05)

	var lid_want: = 0.0 if state == EMPTY else 1.0
	_lid = move_toward(_lid, lid_want, LID_RATE * maxf(delta, 0.0)) if delta > 0.0 else lid_want
	if lid != null:
		lid.rotation.x = LID_OPEN * _lid
	_pose(delta)


func _pose(delta: float) -> void :
	var pose: = man._pose
	if pose == null or not man.is_inside_tree():
		return
	var skel: = pose.get_skeleton()
	if skel == null:
		return
	man.desired_facing = - turret.global_transform.basis.z
	var inv: = skel.global_transform.affine_inverse()
	var on_gun: = state == UP or (state == BLIND and _blind_on)
	if state == SLUMP:

		var acc: = - SLUMP_WN * SLUMP_WN * (_bend - SLUMP_BEND) - 2.0 * SLUMP_ZETA * SLUMP_WN * _bend_v
		_bend_v += acc * delta
		_bend += _bend_v * delta
		var side: = 1.0 if _deal(_deaths + 7) < 0.5 else -1.0
		var k: = clampf(_bend / SLUMP_BEND, 0.0, 1.2)
		pose.gun_w = 1.0

		var ahead: = turret.global_transform * (_rest + Vector3(0.0, 1.0 - SLUMP_DROP, -0.62))
		pose.gun_grips = [inv * (ahead + turret.global_basis.x * -0.24), 
			inv * (ahead + turret.global_basis.x * 0.24)]
		pose.gun_mid = inv * ahead
		pose.gun_look = inv * (ahead + Vector3.DOWN * 2.0)
		pose.gun_shake = 0.0
		if _mod != null:
			_mod.active = true
			_mod.bend = _bend
			_mod.nod = SLUMP_NOD * k
			_mod.roll = SLUMP_ROLL * k * side
			_mod.back = 0.0
		return
	if state == FALLEN:
		pose.gun_w = move_toward(pose.gun_w, 0.0, delta * 4.0)
		if _mod != null:
			_mod.active = true
			_mod.bend = 0.0
			_mod.back = clampf(_drop / GONE_DROP, 0.0, 1.0) * FALL_BACK
			_mod.nod = -0.3 * _mod.back
			_mod.roll = 0.0
		return
	pose.gun_w = move_toward(pose.gun_w, 1.0 if on_gun else 0.0, 
		(delta * 6.0) if delta > 0.0 else 1.0)
	pose.gun_grips = [inv * grip_l.global_position, inv * grip_r.global_position]
	pose.gun_mid = inv * gun.global_position
	if state == BLIND:

		pose.gun_look = inv * (man.global_position + turret.global_basis.z * -1.0
			+ Vector3.DOWN * 0.6)
	else:
		pose.gun_look = inv * (muzzle.global_position - muzzle.global_transform.basis.z * 12.0)
	pose.gun_shake = clampf(veh._mg_flash * 1.6, 0.0, 1.0) if on_gun else 0.0
	if _mod != null:
		var blind: = state == BLIND or state == DUCK
		_mod.active = blind
		_mod.bend = 0.0
		_mod.back = 0.0
		_mod.roll = 0.0
		_mod.nod = 0.55 if blind else 0.0





func net_bits() -> int:
	return state & 7




func net_apply(bits: int) -> void :
	var s: = clampi(bits & 7, EMPTY, FALLEN)
	if s == state:
		return
	if (s == SLUMP or s == FALLEN) and state != SLUMP and state != FALLEN:
		_deaths += 1
		_death_t = 0.0
		_bend_v = 0.0
		_fall_v = 0.0
	if s == UP and state != UP and state != DUCK and state != BLIND:
		_rise()
	state = s
	_blind_on = s == BLIND


func net_tick(delta: float) -> void :
	if man == null or _dead_hull:
		return
	_place(delta)





class HatchPose extends SkeletonModifier3D:
	var pose: SoldierPose = null
	var bend: = 0.0
	var back: = 0.0
	var nod: = 0.0
	var roll: = 0.0

	func _process_modification_with_delta(_delta: float) -> void :
		var skel: = get_skeleton()
		if skel == null or pose == null or pose._spine.is_empty():
			return
		var n: = float(pose._spine.size())
		var pitch: = bend - back
		for b in pose._spine:
			pose._rotate_global(skel, b, SoldierPose.PITCH_FWD_AXIS, pitch / n)
			pose._rotate_global(skel, b, Vector3(0, 0, 1), roll / n)
		if pose._head >= 0:
			pose._rotate_global(skel, pose._head, SoldierPose.PITCH_FWD_AXIS, nod)
