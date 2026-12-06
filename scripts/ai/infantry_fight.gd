class_name InfantryFight
extends RefCounted




















static var dead_blind_on: = not (UserArgs.args.has("--olddeadblind") or UserArgs.args.has("--oldinfantryfight"))


const BLIND_DRY_MS: = 2500



static func blind_dry(s) -> bool:
	return dead_blind_on and s.blind_fire and SimClock.ms() - int(s.fired_ms) > BLIND_DRY_MS









static var snap_reach_on: = not (UserArgs.args.has("--oldsnapreach") or UserArgs.args.has("--oldinfantryfight"))



static func snap_reach() -> float:
	if not snap_reach_on or SoldierClass.old_sight:
		return SoldierBrain.HIPFIRE_RANGE
	return SoldierBrain.HIPFIRE_RANGE * SoldierClass.SIGHT_K
















static var keep_shot_on: = not (UserArgs.args.has("--oldkeepshot") or UserArgs.args.has("--oldinfantryfight"))



static func keep_shot(b) -> bool:
	if not keep_shot_on or b.body == null or b._obeying():
		return false

	if b.squad != null and is_instance_valid(b.squad) and b.squad.order_of(b) == Squad.Order.MANOEUVRE:
		return false
	var s = b.body
	if not b.target_visible() or b._target == null or not is_instance_valid(b._target) or b._target.dead:
		return false
	if s.suppression >= SnapShot.CALM or b._pinned or b._now() - b._last_hurt_at < SnapShot.HURT_S:
		return false
	return b._live_shot(b._target.chest_position())















static var elbow_on: = not (UserArgs.args.has("--oldelbow") or UserArgs.args.has("--oldinfantryfight"))

const ELBOW_R: = 0.55

const ELBOW_STEP: = 1.1

const ELBOW_EVERY_MS: = 600

const ELBOW_DECK: = 0.5

static var elbow_steps: = 0




static func elbow_room(b) -> void :
	if not elbow_on or b.net_stub:
		return
	var now: = SimClock.ms()
	if now < b._elbow_at:
		return
	b._elbow_at = now + ELBOW_EVERY_MS
	var t0: = Time.get_ticks_usec()
	_elbow(b)
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.elbow_usec", Time.get_ticks_usec() - t0):
		elbow_usec += Time.get_ticks_usec() - t0
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.elbow_looks"):
		elbow_looks += 1



static var elbow_looks: = 0
static var elbow_usec: = 0


static func _elbow(b) -> void :
	var s = b.body
	if not _may_step(b, s):
		return
	var g = b.game
	if g == null or g.map == null:
		return
	var here: Vector3 = s.global_position


	if absf(here.y) > ELBOW_DECK:
		return
	var other = null
	var best: = ELBOW_R
	for o in g.near(here, ELBOW_R):
		if o == s or o.team != s.team or o.dead or o.is_moving() or o.carrier != null or _paired(s, o):
			continue
		if absf(o.global_position.y - here.y) > 1.0:
			continue
		var d: = Vector2(o.global_position.x - here.x, o.global_position.z - here.z).length()
		if d < best:
			best = d
			other = o
	if other == null:
		return

	var mine: bool = b.cp != null and is_instance_valid(b.cp) and b.cp.reserved_by == s\
	and Vector2(b.cp.position.x - here.x, b.cp.position.z - here.z).length() < ELBOW_R
	var ob = other.brain
	var his: bool = ob != null and ob.cp != null and is_instance_valid(ob.cp) and ob.cp.reserved_by == other\
	and Vector2(ob.cp.position.x - other.global_position.x, ob.cp.position.z - other.global_position.z).length() < ELBOW_R

	if mine:
		return

	if not his and ob != null and _may_step(ob, other):
		if s.is_prone() and not other.is_prone():
			return
		if s.is_prone() == other.is_prone() and s.get_instance_id() < other.get_instance_id():
			return
	var away: = Vector3(here.x - other.global_position.x, 0.0, here.z - other.global_position.z)
	if away.length_squared() < 0.0001:
		var a: = float(s.get_instance_id() % 360)
		away = Vector3(cos(deg_to_rad(a)), 0.0, sin(deg_to_rad(a)))
	away = away.normalized()
	var space: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	for deg in [0.0, 45.0, -45.0, 90.0, -90.0, 135.0, -135.0]:
		var dir: = away.rotated(Vector3.UP, deg_to_rad(deg))
		var to: = here + dir * ELBOW_STEP
		if g.map.is_solid_world(to):
			continue
		var taken: = false
		for o in g.near(to, ELBOW_R):
			if o != s and not o.dead and absf(o.global_position.y - here.y) < 1.0\
			and Vector2(o.global_position.x - to.x, o.global_position.z - to.z).length() < ELBOW_R:
				taken = true
				break
		if taken:
			continue
		var q: = PhysicsRayQueryParameters3D.create(here + Vector3.UP * 0.9, to + Vector3.UP * 0.9, Soldier.LAYER_WORLD)
		if not space.intersect_ray(q).is_empty():
			continue
		var p: = PackedVector3Array()
		p.append(Vector3(to.x, here.y, to.z))
		s.follow(p, Soldier.STRAFE_SPEED)
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.elbow_steps"):
			elbow_steps += 1
		return


static func _may_step(b, s) -> bool:
	return s != null and not s.dead and not s.downed and not s.is_moving() and s.carrier == null\
	and not s.in_melee and not s.surrendered and not s.throwing and s.stairs == null\
	and not s.traversing_ladder() and not s.being_dragged and not b.direct_on and not b.net_stub\
	and s.velocity.length() < 0.3 and STEPPERS.has(b.state)




const STEPPERS: = [SoldierBrain.State.ADVANCE, SoldierBrain.State.MOVE_TO_COVER, SoldierBrain.State.IN_COVER, 
	SoldierBrain.State.PEEK, SoldierBrain.State.REPOSITION, SoldierBrain.State.LAST_STAND, SoldierBrain.State.MANOEUVRE, 
	SoldierBrain.State.WITHDRAW, SoldierBrain.State.PRONE]




static func _paired(a, o) -> bool:
	return a.escort_touch == o or o.escort_touch == a or a.hand_up_to == o or o.hand_up_to == a\
	or (a.rope_to != null and (o == a.rope_to or o.rope_to == a.rope_to))















static var frontage_on: = not (UserArgs.args.has("--oldfrontage") or UserArgs.args.has("--oldinfantryfight"))


const FRONT_GAP: = 18.0





static func frontage(orders: Array, to: Vector3) -> void :
	if not frontage_on or orders.size() < 2:
		return
	var rows: Array = []
	var mid: = Vector3.ZERO
	for fo in orders:
		if fo.goal != 0 or fo.squad == null or not is_instance_valid(fo.squad):
			return
		var c: = Vector3.ZERO
		var n: = 0
		for m in fo.squad.alive():
			c += m.body.global_position
			n += 1
		if n == 0:
			return
		c /= float(n)
		rows.append([fo, c])
		mid += c
	mid /= float(rows.size())
	var ahead: = Vector3(to.x - mid.x, 0.0, to.z - mid.z)
	if ahead.length_squared() < 1.0:
		return
	ahead = ahead.normalized()
	var across: = Vector3( - ahead.z, 0.0, ahead.x)
	rows.sort_custom( func(a, b): return (a[1] as Vector3).dot(across) < (b[1] as Vector3).dot(across))
	var half: = float(rows.size() - 1) * 0.5
	for i in rows.size():
		var fo = rows[i][0]
		var p: Vector3 = to + across * (float(i) - half) * FRONT_GAP
		fo.at = Vector3(p.x, 0.0, p.z)
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.spreads"):
		spreads += 1



static var spreads: = 0
















static var aimed_pair_on: = not (UserArgs.args.has("--oldaimedpair") or UserArgs.args.has("--oldinfantryfight"))

const PAIR_R: = 30.0

const PAIR: = Vector2i(1, 2)

const PAIR_GAP: = Vector2(0.45, 0.85)

static var pairs: = 0



static func at_range(b) -> bool:
	return aimed_pair_on and _rifle_far(b)



static func _rifle_far(b) -> bool:
	if b.body == null:
		return false
	var c = b.body.cls
	if c.has_bipod or c.fire_interval >= 0.4 or c.burst_hi <= 2:
		return false
	return b.has_target() and b.body.global_position.distance_to(b._target_pos) > PAIR_R




static func pair(b, n: int) -> int:
	if n <= 0 or not at_range(b):
		return n
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.pairs"):
		pairs += 1
	if save_on and b.fire_saving():
		return 1
	return mini(n, randi_range(PAIR.x, PAIR.y))



static func pair_gap(b, gap: float) -> float:
	if not at_range(b):
		return gap
	if save_on and b.fire_saving():
		return maxf(gap, randf_range(SAVE_GAP.x, SAVE_GAP.y))
	return maxf(gap, randf_range(PAIR_GAP.x, PAIR_GAP.y))














static var aimed_shot_on: = not (UserArgs.args.has("--oldaimedshot") or UserArgs.args.has("--oldinfantryfight"))

static var save_on: = not (UserArgs.args.has("--oldaimedsave") or UserArgs.args.has("--oldinfantryfight"))

const AIM_READY: = 0.8

const AIM_WAIT: = 1.8

const SAVE_GAP: = Vector2(0.9, 1.5)

static var holds: = 0
static var held_s: = 0.0




static func aim_held(b, delta: float) -> bool:
	if not aimed_shot_on or not _rifle_far(b):
		b._aim_wait = 0.0
		return false
	var s = b.body

	if s._aim_settle + 0.05 < b._aim_wait:
		b._aim_wait = 0.0
	var lying: bool = s.prone != null and s.prone.lying()
	var need: float = s.cls.settle_time * (Soldier.PRONE_SETTLE if lying else 1.0) * AIM_READY
	if s._aim_settle >= need or b._aim_wait >= AIM_WAIT:
		b._aim_wait = 0.0
		return false
	if b._aim_wait <= 0.0 and ( not TickCrew.phase or TickCrew.tally(&"InfantryFight.holds")):
		holds += 1
	b._aim_wait += delta
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.held_s", delta):
		held_s += delta
	return true











static var blind_reach_on: = not (UserArgs.args.has("--oldblindreach") or UserArgs.args.has("--oldinfantryfight"))
const BLIND_REACH: = 45.0




const PINNED_REACH: = 100.0
static var blind_held: = 0



static func blind_far(b) -> bool:
	if not blind_reach_on or b == null or b.body == null or not b.has_target():
		return false
	var reach: = PINNED_REACH if SoldierBrain.pin_more_on and b._pinned else BLIND_REACH

	reach = maxf(reach, SoldierBrain.BLIND_TACTICS.shot_reach(b))
	var far: bool = b.body.global_position.distance_to(b._target_pos) > reach
	if far:
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.blind_held"):
			blind_held += 1
	return far




static var tally_rounds: = false
const FAR_SHOT: = 60.0
const SHORT_SHARE: = 0.45
static var far_rounds: = 0
static var short_rounds: = 0

static var landed: = PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0])


static var short_on_crest: = 0

static var short_by: = {}


static var cone_n: = 0
static var cone_sum: = 0.0
static var settle_sum: = 0.0
static var cone_unsettled: = 0
static var cone_lying: = 0


static var cone_moving: = 0
static var cone_wild: = 0
static var cone_suppressed: = 0
static var cone_speed_sum: = 0.0
static var cone_wild_sum: = 0.0

static var cone_by: = {}


static func note_round(origin: Vector3, end: Vector3, at: Vector3, c: Object = null) -> void :
	var d: = origin.distance_to(at)
	if d < FAR_SHOT:
		return
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.far_rounds"):
		far_rounds += 1
	var k: = origin.distance_to(end) / d
	landed[clampi(int(k * 10.0), 0, 9)] += 1
	if k < SHORT_SHARE:
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.short_rounds"):
			short_rounds += 1


		var on_line: = origin.lerp(at, k)
		if end.y > on_line.y - 0.6:
			if not TickCrew.phase or TickCrew.tally(&"InfantryFight.short_on_crest"):
				short_on_crest += 1
		var what: = "nothing"
		if c != null:
			var sc = c.get_script()
			what = String(sc.get_global_name()) if sc != null and String(sc.get_global_name()) != "" else c.get_class()
			if c is Node and (c as Node).get_parent() != null:
				var p: = (c as Node).get_parent()
				var ps = p.get_script()
				what += " in " + (String(ps.get_global_name()) if ps != null and String(ps.get_global_name()) != "" else p.get_class())
		TickCrew.count(short_by, what)


static func note_cone(origin: Vector3, at: Vector3, spread: float, settled: float, settle: float, lying: bool, 
		speed: = 0.0, wildness: = 1.0, suppression: = 0.0, by: = "") -> void :
	if origin.distance_to(at) < FAR_SHOT:
		return
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.cone_n"):
		cone_n += 1
	cone_sum += spread
	settle_sum += settled
	if settled < settle:
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.cone_unsettled"):
			cone_unsettled += 1
	if lying:
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.cone_lying"):
			cone_lying += 1
	cone_speed_sum += speed
	cone_wild_sum += wildness
	if speed > 0.5:
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.cone_moving"):
			cone_moving += 1
	if wildness > 1.01:
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.cone_wild"):
			cone_wild += 1
	if suppression > 0.1:
		if not TickCrew.phase or TickCrew.tally(&"InfantryFight.cone_suppressed"):
			cone_suppressed += 1
	if by != "":
		TickCrew.count(cone_by, by)












static var move_glance_on: = not (UserArgs.args.has("--oldmoveglance") or UserArgs.args.has("--oldinfantryfight"))

const MOVE_SNAP_R: = 18.0
static var glances: = 0






const MOVE_SEEN_S: = 2.0



static func move_seen(b) -> bool:
	return move_glance_on and b._obeying() and b.order_kind == SoldierBrain.OrderKind.MOVE\
	and b.has_target() and b._now() - b._target_last_seen() < MOVE_SEEN_S



static func move_snap(b) -> bool:
	if not move_glance_on or b.game == null or not b.game.human_team(b.body.team):
		return false
	if b.body.global_position.distance_to(b._target_pos) > MOVE_SNAP_R:
		return false
	if not TickCrew.phase or TickCrew.tally(&"InfantryFight.glances"):
		glances += 1
	return true
