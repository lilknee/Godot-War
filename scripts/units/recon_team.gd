class_name ReconTeam
extends Node


































const RECON_STEALTH: = preload("res://scripts/ai/recon_stealth.gd")
const PATH: = "res://scripts/units/recon_team.gd"

static var enabled: = not UserArgs.args.has("--norecon")

static var teams: Array = []



const LOOK_EVERY: = 1.2
const AFTER_SHOT: = 4.0

const BREAK_NEAR: = 30.0
const BREAK_RUN: = 45.0

const STEALTH_EVERY: = 0.25


const VALUE: = {
	SoldierClass.Kind.LMG: 2.6, SoldierClass.Kind.MARKSMAN: 2.4, 
	SoldierClass.Kind.ATGM: 2.8, SoldierClass.Kind.ATGM_AMMO: 2.2, 
	SoldierClass.Kind.MORTAR: 2.5, SoldierClass.Kind.MORTAR_AMMO: 1.9, 
	SoldierClass.Kind.DRONE: 2.6, SoldierClass.Kind.ROCKET: 2.2, 
	SoldierClass.Kind.MANPADS: 2.2, SoldierClass.Kind.MEDIC: 1.8, 
	SoldierClass.Kind.ENGINEER: 1.6, SoldierClass.Kind.SNIPER: 3.0, 
	SoldierClass.Kind.SPOTTER: 2.6, 
}

var sniper: Soldier = null
var spotter: Soldier = null
var game: Node = null
var team: = 0

var stealth: = false


var scoped: = false
var scope_point: = Vector3.INF

var scope_zero: = 100.0




var watch: = Vector3.ZERO


var found_until: = {}
var quiet_since: = {}

var shots: = 0
var hits: = 0
var reveals: = 0
var net_copy: = false

var _look_t: = 0.0
var _stealth_t: = 0.0

var _posted: = false

var _applied: = false


var _owed_t: = 0.0
var _owed_at: = Vector3.INF
var _owed_zero: = 100.0
const OWED_HOLD: = 0.6
var _shot_t: = -1000000000.0
var _break_t: = -1000000000.0
var _rounds_seen: = 0


const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")
var drone = null


func init(a: Soldier, b: Soldier, g: Node) -> void :
	sniper = a
	spotter = b
	game = g
	team = a.team
	name = "ReconTeam"

	net_copy = Net.puppet()

	if g != null and g.has_method("human_team") and not g.human_team(team):
		stealth = true


func _enter_tree() -> void :
	if not teams.has(self):
		teams.append(self)


func _exit_tree() -> void :
	teams.erase(self)
	for m in [sniper, spotter]:
		if m != null and is_instance_valid(m) and m.recon_team == self:
			m.spot_r = SoldierBrain.AMBUSH_SPOT
	if drone != null and is_instance_valid(drone):
		drone.queue_free()
	drone = null





func the_drone(make: = true):
	if drone != null and is_instance_valid(drone):
		return drone
	drone = null
	if not make or not SCOUT_DRONE.enabled or game == null or not _ok(spotter):
		return null
	drone = SCOUT_DRONE.make(game, self, net_copy)
	return drone



func drone_go(at: Vector3) -> bool:
	if net_copy:
		return false
	var d = the_drone()
	return d != null and d.go(at)



func drone_home() -> bool:
	var d = the_drone(false)
	return d != null and d.recall()



func drone_word() -> String:
	var d = the_drone(false)
	if d == null:
		return "DRONE READY" if SCOUT_DRONE.enabled and _ok(spotter) else ""
	return d.word()



func drone_up() -> bool:
	var d = the_drone(false)
	return d != null and d.flying()



func drone_can_go() -> bool:
	if not SCOUT_DRONE.enabled or not _ok(spotter):
		return false
	var d = the_drone(false)
	return d == null or d.can_go() or d.flying()




static func pair(g: Node, for_team: int) -> void :
	if g == null or g.get("soldiers") == null:
		return
	var ones: Array[Soldier] = []
	var twos: Array[Soldier] = []
	for s: Soldier in g.soldiers:
		if s.team != for_team or s.dead or s.recon_team != null or s.cls == null:
			continue
		if s.cls.kind == SoldierClass.Kind.SNIPER:
			ones.append(s)
		elif s.cls.kind == SoldierClass.Kind.SPOTTER:
			twos.append(s)
	for a: Soldier in ones:
		var best: Soldier = null
		var best_d: = INF
		for b: Soldier in twos:
			if b.recon_team != null:
				continue
			var d: float = a.global_position.distance_squared_to(b.global_position)
			if d < best_d:
				best_d = d
				best = b
		if best == null:
			continue
		var t = load(PATH).new()
		a.add_child(t)
		t.init(a, best, g)
		a.recon_team = t
		best.recon_team = t



static func of(s):
	if s == null or not is_instance_valid(s) or not (s is Soldier):
		return null
	var t = (s as Soldier).recon_team
	return t if t != null and is_instance_valid(t) and t.get_script() == load(PATH) else null


func men() -> Array:
	var out: Array = []
	for m in [sniper, spotter]:
		if m != null and is_instance_valid(m) and not m.dead:
			out.append(m)
	return out


static func _ok(m) -> bool:
	return m != null and is_instance_valid(m) and not m.dead and not m.downed\
	and not m.surrendered




func set_stealth(on: bool) -> void :
	stealth = on and enabled
	var post: = false
	for m in [sniper, spotter]:
		if m == null or not is_instance_valid(m):
			continue
		var b = m.brain
		if not stealth:
			m.concealed = false
			m.spot_r = SoldierBrain.AMBUSH_SPOT

			if _posted and b != null and is_instance_valid(b) and not net_copy\
			and b.stance == SoldierBrain.Stance.DEFEND:
				b.set_stance(SoldierBrain.Stance.ATTACK_MOVE)
		else:

			if b != null and is_instance_valid(b):
				quiet_since[m.get_instance_id()] = b._now()
				found_until[m.get_instance_id()] = -1000000000.0




				if not net_copy and b.stance == SoldierBrain.Stance.ATTACK_MOVE:
					b.set_stance(SoldierBrain.Stance.DEFEND)
					post = true
	if stealth:
		_posted = _posted or post
	else:
		_posted = false
	_applied = stealth




func set_watch(dir: Vector3) -> void :
	var flat: = Vector3(dir.x, 0.0, dir.z)
	watch = flat.normalized() if flat.length_squared() > 0.0001 else Vector3.ZERO



func can_scope() -> bool:
	return _ok(sniper) and not sniper.stowed() and sniper.carrier == null\
	and not sniper.below



func status() -> String:
	if not _ok(sniper) and not _ok(spotter):
		return "OUT OF ACTION"
	if scoped:
		return "ON THE SCOPE"
	if not stealth:
		return "OPEN FIRE"
	for m in men():
		if not m.concealed:
			return "SPOTTED" if _found(m) else "HIDING"
	return "HIDDEN"


func _found(m: Soldier) -> bool:
	var b = m.brain
	if b == null or not is_instance_valid(b):
		return false
	return float(found_until.get(m.get_instance_id(), -1000000000.0)) > b._now()






func scope_on() -> bool:
	if not can_scope():
		return false
	scoped = true
	var b = sniper.brain
	if b != null and is_instance_valid(b):
		b.clear_order()
		b.suspended = true
	sniper.halt()





	sniper.cancel_cover_entry()
	sniper._end_duck()
	return true



func scope_off() -> void :
	if not scoped:
		return
	scoped = false
	scope_point = Vector3.INF
	if sniper != null and is_instance_valid(sniper):
		var b = sniper.brain
		if b != null and is_instance_valid(b):
			b.suspended = false
		sniper.stop_aiming()
	if spotter != null and is_instance_valid(spotter):
		spotter.set_glassing(Vector3.INF, false)





func scope_aim(at: Vector3, delta: float) -> void :
	if not scoped or not _ok(sniper):
		return
	scope_point = at


	if sniper.needs_reload():
		sniper.start_reload()
	_stealth_t -= delta
	if _stealth_t <= 0.0:
		_stealth_t = STEALTH_EVERY
		var sb = sniper.brain
		if sb != null and is_instance_valid(sb):
			RECON_STEALTH.tick(sb)
	var flat: = Vector3(at.x - sniper.global_position.x, 0.0, 
		at.z - sniper.global_position.z)
	if flat.length_squared() > 0.01:
		sniper.face(flat.normalized(), true)
	sniper.aim(at, delta, true)
	if _ok(spotter) and not spotter.glassing:
		spotter.set_glassing(at, true)
	elif _ok(spotter):
		spotter.glass_at = at






func scope_fire(at: Vector3, reach: float, zero: = 100.0) -> bool:
	if not scoped or not _ok(sniper) or not sniper.can_fire():
		return false
	var before: int = sniper.ammo
	sniper.recon_round = true
	sniper.recon_zero = zero
	sniper.fire_at(at, 0.35, reach)
	sniper.recon_round = false
	var fired: bool = sniper.ammo < before
	if fired:
		shots += 1
		_shot_t = _clock()
	return fired






func scope_fire_owed(at: Vector3, reach: float, zero: = 100.0) -> bool:
	if scope_fire(at, reach, zero):
		_owed_t = 0.0
		return true
	if not scoped:
		return false
	_owed_t = OWED_HOLD
	_owed_at = at
	_owed_zero = zero
	set_physics_process(true)
	return true


func _ready() -> void :
	set_physics_process(false)


func _physics_process(delta: float) -> void :
	if _owed_t <= 0.0 or not scoped:
		_owed_t = 0.0
		set_physics_process(false)
		return
	_owed_t -= delta
	scope_aim(_owed_at, delta)
	if scope_fire(_owed_at, 650.0, _owed_zero):
		_owed_t = 0.0







func think(b) -> void :
	if net_copy or b == null or b.body != sniper or scoped:
		return
	if game == null or not game.has_method("human_team") or game.human_team(team):
		return
	var now: float = b._now()
	if not stealth or not _applied:
		set_stealth(true)
	if now - _look_t < LOOK_EVERY:
		return
	_look_t = now
	if sniper.ammo < _rounds_seen:
		_shot_t = now
	_rounds_seen = sniper.ammo
	if _ai_break(b, now):
		return


	if SCOUT_DRONE.enabled and now - _drone_t >= DRONE_EVERY:
		_drone_t = now
		if TickCrew.phase:
			TickCrew.note(_ai_drone)
		else:
			_ai_drone()
	if now - _shot_t < AFTER_SHOT or b.attack_man != null:



		var m = b.attack_man
		if m != null and is_instance_valid(m) and not m.dead and not m.downed\
		and now - _shot_t < AFTER_SHOT and _ok(spotter):
			var sb = spotter.brain
			if sb != null and is_instance_valid(sb) and not sb.suspended and sb.attack_man != m:
				sb.attack(m)
		return
	var t: = _ai_pick(b)
	if t != null:
		b.attack(t)





func _ai_pick(b) -> Soldier:
	if RECON_STEALTH.enemy_within(sniper, RECON_STEALTH.SHOT_SPOT):
		return null
	var best: Soldier = null
	var best_s: = -1000000000.0
	var here: = sniper.global_position


	var reach: float = sniper.cls.sight_range * b.roof_k
	if SCOUT_DRONE.any_up(team):
		reach = maxf(reach, SCOUT_DRONE.RIFLE_REACH)
	for id in b.contacts:
		var c = b.contacts[id]
		var e = c.enemy
		if not c.visible or not c.actionable or e == null or not is_instance_valid(e)\
		or e.dead or e.downed or e.surrendered or e.in_melee:
			continue
		var d: = here.distance_to(e.global_position)
		if d < RECON_STEALTH.SHOT_SPOT + 4.0 or d > reach:
			continue
		var v: float = float(VALUE.get(e.cls.kind, 1.0)) if e.cls != null else 1.0
		var eb = e.brain
		if eb != null and is_instance_valid(eb) and eb.squad != null\
		and is_instance_valid(eb.squad) and eb.squad.leader == eb:
			v += 0.8
		if not e.is_moving():
			v += 0.5
		var s: = v - d * 0.004
		if s > best_s:
			best_s = s
			best = e
	return best






const DRONE_EVERY: = 6.0

const DRONE_LOOK: = 150.0
const DRONE_REACH: = 340.0
var _drone_t: = -1000000000.0


func _ai_drone() -> void :
	if not _ok(spotter) or not _ok(sniper) or game == null:
		return
	var here: = sniper.global_position
	var want: = Vector3.INF
	var rc = game.get("rts_commander")
	if rc != null and is_instance_valid(rc) and rc.get("air") != null:
		var sp = rc.air.strike()
		if sp != null and sp.get("look_wanted") != null:
			var lw = sp.look_wanted.get(team)
			if lw is Vector3:
				want = lw
	if want == Vector3.INF:
		var sb = sniper.brain
		var sq = sb.squad if sb != null and is_instance_valid(sb) else null
		var best: = INF
		if sq != null and is_instance_valid(sq):
			for id in sq.known:
				var k: Dictionary = sq.known[id]
				var p: Vector3 = k.pos
				var d: = Vector2(p.x - here.x, p.z - here.z).length()
				if d > sniper.cls.sight_range * 0.9 and d < DRONE_REACH and d < best:
					best = d
					want = p
	var d0 = the_drone(false)
	var up: bool = d0 != null and d0.flying()
	if want == Vector3.INF:
		if up:
			return
		var dir: = watch
		if dir == Vector3.ZERO and game.has_method("enemy_home"):
			var eh: Vector3 = game.enemy_home(team)
			dir = Vector3(eh.x - here.x, 0.0, eh.z - here.z).normalized()
		if dir == Vector3.ZERO:
			return
		want = here + dir * DRONE_LOOK
	var flat: = Vector3(want.x - here.x, 0.0, want.z - here.z)
	if flat.length() > DRONE_REACH:
		want = here + flat.normalized() * DRONE_REACH
	want.y = 0.0
	if up:
		if d0.target == Vector3.INF or Vector2(d0.target.x - want.x, d0.target.z - want.z).length() > 40.0:
			drone_go(want)
		return

	if sniper.is_moving() or spotter.is_moving():
		return
	drone_go(want)




func _ai_break(b, now: float) -> bool:
	if now - _break_t < 6.0:
		return true
	var found: = false
	for m in men():
		if not m.concealed and _found(m):
			found = true
	if not found or not RECON_STEALTH.enemy_within(sniper, BREAK_NEAR):
		return false

	if TickCrew.phase:
		TickCrew.note(drone_home)
	else:
		drone_home()

	var near: Array = game.enemies_near_into(team, sniper.global_position, BREAK_NEAR, [])
	var away: = Vector3.ZERO
	for e in near:
		if is_instance_valid(e) and not e.dead and not e.downed:
			var d: Vector3 = sniper.global_position - e.global_position
			d.y = 0.0
			if d.length_squared() > 0.01:
				away += d.normalized() / maxf(d.length(), 1.0)
	if away.length_squared() < 0.0001:
		return false
	var to: Vector3 = sniper.global_position + away.normalized() * BREAK_RUN
	if game.has_method("_free_spot"):
		to = game._free_spot(to)
	_break_t = now
	reveals += 1
	for m in men():
		var mb = m.brain
		if mb != null and is_instance_valid(mb) and not mb.suspended:
			mb.clear_attack()
			mb.take_order(to + Vector3(randf_range(-2.0, 2.0), 0.0, randf_range(-2.0, 2.0)))
	return true


func _clock() -> float:
	if sniper != null and is_instance_valid(sniper) and sniper.brain != null\
	and is_instance_valid(sniper.brain):
		return sniper.brain._now()
	return float(SimClock.ms()) * 0.001




static func report() -> String:
	var by: = {}
	for t in teams:
		if not is_instance_valid(t) or t.net_copy:
			continue
		var tm = t
		var row: Array = by.get(tm.team, [0, 0, 0, 0, 0, 0])
		row[0] += 1
		if tm.stealth:
			row[1] += 1
		for m in tm.men():
			if m.concealed:
				row[2] += 1
		row[3] += tm.shots
		if _ok(tm.sniper):
			row[4] += tm.sniper.cls.mag_size * (tm.sniper.cls.mags + 1)\
			- (tm.sniper.ammo + tm.sniper.spare_mags * tm.sniper.cls.mag_size)
		row[5] += tm.reveals
		by[tm.team] = row
	var out: = ""
	for k in by:
		var r: Array = by[k]
		out += " t%d[teams=%d stealth=%d hidden=%d scope=%d fired=%d slipped=%d]"\
		%[int(k), r[0], r[1], r[2], r[3], r[4], r[5]]
	return out
