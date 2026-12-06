class_name BlindTactics
extends RefCounted





































static var on: = not UserArgs.args.has("--oldblindtactics")
static var trench_on: = on and not UserArgs.args.has("--noblindtrench")
static var suppressed_on: = on and not UserArgs.args.has("--noblindsuppressed")
static var spam_on: = on and not UserArgs.args.has("--noblindspam")
static var mg_on: = on and not UserArgs.args.has("--noblindmg")
static var react_on: = on and not UserArgs.args.has("--oldtrenchreact")
static var grade_on: = on and not UserArgs.args.has("--oldblindgrade")






static var corner_on: = on and not UserArgs.args.has("--noblindcorner")

static var gun_planted_on: = UserArgs.args.has("--gunplanted")
static var gun_low_on: = UserArgs.args.has("--gunlow")









static var hull_on: = on and not UserArgs.args.has("--nohullblind")


const HULL_STILL: = 0.3







static var gun_lift_on: = on and not UserArgs.args.has("--oldgunlift")







static var shot_reach_on: = on and not UserArgs.args.has("--oldshotreach")


const CALM: = 2.4


const SUPPRESSED_AT: = 0.26
const SUPPRESSED_SHARE: = Vector2(0.5, 0.92)

const TRENCH_SHARE: = 0.5


const CQB_BLIND: = preload("res://scripts/ai/cqb_blind.gd")
const CORNER_SHARE: = 0.45

const SPELL: = Vector2(2.6, 4.6)
const REST: = Vector2(1.8, 3.8)


const SPAM_R: = 14.0
const SPAM_SHARE: = 0.8
const SPAM_BURST: = 1.5
const SPAM_BREATH: = 0.4
const SPAM_REST: = Vector2(0.6, 1.4)


const BEND_SOON: = 0.4



const GUN_OVER_BURST: = Vector2(18.0, 34.0)
const GUN_SPELL: = 1.8
const GUN_STANCE: = 0.6

const GUN_SETTLE_MS: = 700


const REACT_R: = 28.0
const REACT_K: = 0.5


static var stats: = {"trench": 0, "suppressed": 0, "spam": 0, "gun_over": 0, "gun_side": 0, "quick": 0, "corner": 0}




static var tally_on: = UserArgs.args.has("--blindasked")
static var asked: = {}




static func _slot_ok(b) -> bool:
	var cp: CoverPoint = b.cp
	if cp == null:
		return false

	if _busy(b):
		return false
	if cp.kind == CoverPoint.Kind.HIGH and not b._is_dug(cp) and not b._side_blind(cp):
		return false
	if b.body.cls.has_bipod and not gunner_may(b):
		return false
	return true



static func hull_corner(p: CoverPoint) -> bool:
	return hull_on and p.hull_end and p.velocity.length_squared() < HULL_STILL * HULL_STILL



static func gun_lift(_b) -> bool:
	return gun_lift_on and mg_on and not gun_planted_on




static func shot_reach(b) -> float:
	if not shot_reach_on or b == null or b.body == null:
		return 0.0
	return InfantryFight.PINNED_REACH if b.body.suppression >= SUPPRESSED_AT * (1.0 - b._blind_bias) else 0.0





static func _busy(b) -> bool:
	var s = b.body
	return s.on_gun != null or s.gun_act != 0 or s.carrier != null or s.seated


static func _ready_for(b) -> bool:
	return not b.body.reloading and b.body.ammo > 0 and not b.body.jammed() and not b.fire_saving()\
	and b._target_conf >= 0.25



static func latched(b) -> bool:
	return on and b._now() < b.btac_until




static func spell(b) -> bool:
	if not on or b.cp == null or not b.has_target():
		return false
	var now: float = b._now()

	if preload("res://scripts/ai/cqb_home.gd").no_spell(b):
		return false
	if now < b.btac_until:
		return true
	if now < b.btac_rest:
		return false
	if not _slot_ok(b) or not _ready_for(b) or InfantryFight.blind_far(b):
		b.btac_rest = now + 1.0

		if tally_on:
			var why_not: = "slot" if not _slot_ok(b) else ("not ready" if not _ready_for(b) else "far")
			asked[why_not] = int(asked.get(why_not, 0)) + 1
		return false
	var sup: float = b.body.suppression
	var share: = 0.0
	var why: = ""
	if suppressed_on and sup >= SUPPRESSED_AT * (1.0 - b._blind_bias):
		share = lerpf(SUPPRESSED_SHARE.x, SUPPRESSED_SHARE.y, 
			clampf(inverse_lerp(SUPPRESSED_AT, SoldierBrain.PEEK_RISE, sup), 0.0, 1.0))
		why = "suppressed"
	elif trench_on and (b.in_trench() or b._is_dug(b.cp)):
		share = TRENCH_SHARE
		why = "trench"
	elif corner_on and _side_slot(b):
		share = CORNER_SHARE
		why = "corner"


	share = CQB_BLIND.share(b, share, why)
	if share <= 0.0:
		b.btac_rest = now + 1.0
		if tally_on:
			asked["no reason"] = int(asked.get("no reason", 0)) + 1
		return false
	if randf() >= share:

		b.btac_rest = now + randf_range(REST.x, REST.y) * 0.6
		if tally_on:
			asked["toss lost"] = int(asked.get("toss lost", 0)) + 1
		return false
	if tally_on:
		asked["dealt"] = int(asked.get("dealt", 0)) + 1
	var k: = GUN_SPELL if b.body.cls.has_bipod and not _side_slot(b) else 1.0
	b.btac_until = now + randf_range(SPELL.x, SPELL.y) * k
	b.btac_rest = b.btac_until + randf_range(REST.x, REST.y)
	TickCrew.stat(stats, why)
	return true






const BLOCKED_REST: = 1.0


static func blocked(b) -> void :
	if not on:
		return
	var now: float = b._now()
	if now < b.btac_until and now >= b.btac_spam_until:
		b.btac_until = now
		b.btac_rest = now + BLOCKED_REST




static func spam(b) -> bool:
	if not spam_on or b.cp == null or not b.trench_fight():
		return false
	var now: float = b._now()
	if now < b.btac_spam_until:
		return true
	if now < b.btac_rest:
		return false
	if b.body.global_position.distance_to(b.cqb_at) > SPAM_R or not _slot_ok(b)\
	or b.body.reloading or b.body.ammo <= 0 or b.body.jammed() or b.ammo_band >= SoldierBrain.Ammo.DRY:
		return false
	if randf() >= SPAM_SHARE:
		b.btac_rest = now + randf_range(SPAM_REST.x, SPAM_REST.y)
		return false
	b.btac_spam_until = now + randf_range(SPELL.x, SPELL.y)
	b.btac_until = maxf(b.btac_until, b.btac_spam_until)
	b.btac_rest = b.btac_spam_until + randf_range(SPAM_REST.x, SPAM_REST.y)
	TickCrew.stat(stats, "spam")
	return true


static func spamming(b) -> bool:
	return spam_on and b._now() < b.btac_spam_until







static func spam_mark(b, space: PhysicsDirectSpaceState3D, down: Vector3) -> Vector3:
	if not spam_on or not (spamming(b) or latched(b)):
		return Vector3.INF
	var cp: CoverPoint = b.cp
	var here: Vector3 = b.body.global_position
	if _side_slot(b):
		var out: = - Vector3(cp.normal.x, 0.0, cp.normal.z)
		var lean: = Vector3(cp.lean_axis.x, 0.0, cp.lean_axis.z)
		if out.length_squared() < 0.01 or lean.length_squared() < 0.01:
			return Vector3.INF
		var far: = clampf(here.distance_to(down), SPAM_LEG.x, SPAM_LEG.y)
		var leg: = here + lean.normalized() * 0.6 + out.normalized() * far
		leg.y = here.y + 1.0
		var from: Vector3 = b.body.blind_muzzle(leg)
		return leg if b._clear(space, from, from.lerp(leg, 0.7)) else Vector3.INF
	var crest: Vector3 = b.fight_crest()
	if crest.x == INF:
		return Vector3.INF
	var over: = Vector3(down.x, maxf(down.y, crest.y + SPAM_OVER), down.z)
	var mz: Vector3 = b.body.blind_muzzle(over)
	var d: = mz.distance_to(over)
	if d < 1.0:
		return Vector3.INF
	return over if b._clear(space, mz, mz.lerp(over, maxf(0.3, (d - 2.5) / d))) else Vector3.INF



const SPAM_LEG: = Vector2(4.0, 9.0)
const SPAM_OVER: = 0.35







const NEAR_R: = 2.5
const STEEP: = -0.42


static func too_steep(b, at: Vector3) -> bool:
	if not on or _side_slot(b):
		return false
	var mz: Vector3 = b.body.blind_muzzle(at)
	var d: = at - mz
	var flat: = Vector2(d.x, d.z).length()
	return flat < NEAR_R or atan2(d.y, flat) < STEEP




static func trench_ok(b) -> bool:
	if not on or _busy(b):
		return false
	if latched(b) or spamming(b):
		return true
	return suppressed_on and b.body.suppression >= SUPPRESSED_AT * (1.0 - b._blind_bias)



static func wildness(b) -> float:
	if not grade_on:
		return Soldier.BLIND_SPREAD
	if b._pinned or b.body.suppression >= SUPPRESSED_AT or b._now() - b._last_hurt_at < 2.5:
		return Soldier.BLIND_SPREAD
	return CALM



static func _side_slot(b) -> bool:
	var cp: CoverPoint = b.cp
	return cp != null and (cp.low or b._side_blind(cp))




static func gunner_may(b) -> bool:
	if not mg_on or not b.body.cls.has_bipod:
		return false




	if gun_low_on and not _side_slot(b):
		var s = b.body
		if s.brace_at.x < INF and SoldierBrain.BLIND_BODY_SCRIPT.stance_for(s.brace_at.y - s.global_position.y)\
		< SoldierBrain.BLIND_BODY_SCRIPT.KNEEL_AT:
			return false
	return true




static func planted(b) -> bool:



	if not gun_planted_on:
		return false
	if not mg_on or not b.body.cls.has_bipod or _side_slot(b) or not b.has_target():
		return false
	var fs: CoverPoint = b.fight_slot()
	return fs != null and b.body.gun_planted() and SoldierBrain.mountable_cover(fs)\
	and SoldierBrain.mount_can_bear(fs, b._target_pos)




static func gunner_burst(b, base: Vector2) -> Vector2:
	if _side_slot(b):
		TickCrew.stat(stats, "gun_side")
		return Vector2(maxf(base.x, float(b.body.cls.burst_hi) * 1.5), base.y)
	TickCrew.stat(stats, "gun_over")
	return Vector2(randf_range(GUN_OVER_BURST.x, GUN_OVER_BURST.y), base.y * 1.2)



static func spam_burst(base: Vector2) -> Vector2:
	return Vector2(maxf(base.x * SPAM_BURST, 4.0), base.y * SPAM_BREATH)




static func react(b, at: Vector3) -> float:
	if not react_on or not b.in_trench():
		return 1.0
	if b.body.global_position.distance_to(at) <= REACT_R:
		return REACT_K
	if b.game != null and b.game.trench != null and b.game.trench.near_dug(at, SoldierBrain.TRENCH_LIP):
		return REACT_K
	return 1.0










const TAKE_BODY: = preload("res://scripts/units/blind_body.gd")
const TAKE_ROWS: = preload("res://scripts/units/blind_take.gd")


const STEP_NEAR: = 0.15

const STEP_ONTO_MAX: = 1.0


const QUIET_END: = 0.5
const QUIET_REST: = 3.0


const WALLED_END: = 2

const WALLED_REST: = 8.0

static var quiet_log_on: = false
static var quiet_log: Array[String] = []




static func take_fires(b) -> bool:
	var s: Soldier = b.body
	return TAKE_BODY.burst_fired_on and TAKE_ROWS.enabled and TAKE_ROWS.ready() and TAKE_BODY.owns(s)\
	and not (s.gun_blind_until_ms > 0 and s.gun_blind_now())





static func take_trigger(b) -> bool:
	if not take_fires(b):
		return false
	var s: Soldier = b.body
	if not s.blind_fire:
		b._blind_burst_live = false
		return true
	var in_burst: = TAKE_BODY.in_burst(s)




	if in_burst:
		var quiet: = minf(TAKE_BODY.burst_in_s(s), (SimClock.ms() - s.fired_ms) * 0.001)
		if quiet >= QUIET_END or s.blind_walled >= WALLED_END:

			if quiet_log_on and quiet_log.size() < 40:
				var cs: Vector3 = b._corner_step() if b._corner_blind(b.cp) else Vector3.INF
				quiet_log.append("%s (%s) walled %d, can_fire %s (cycle %.2f, ammo %d, reloading %s, jam %d) faces %s, corner step %s, %s" % [
					s.name, SoldierClass.NAME[int(s.cls.kind)], s.blind_walled, str(s.can_fire()), s._fire_cd, s.ammo, str(s.reloading), 
					s.jam_state, str(TAKE_BODY.faces(s, s.blind_aim)), "-" if cs == Vector3.INF
					else "%.2f m" % Vector2(cs.x - s.global_position.x, cs.z - s.global_position.z).length(), 
					"the round's clock past its first moment" if TAKE_BODY.can_fire(s) else "the round's clock in its first moment"])
			s.blind_fire = false
			b._blind_hold = 0.0
			b._blind_burst_live = false

			b.btac_quiet_until = b._now() + (WALLED_REST if s.blind_walled >= WALLED_END else QUIET_REST)
			s.blind_walled = 0
			blocked(b)
			TickCrew.stat(stats, "quiet_end")
			return true
	if not in_burst or not s.can_fire():
		return true
	if b._corner_blind(b.cp) and not at_corner_step(b):
		return true
	s.fire_at(s.blind_aim, b._blind_wild)
	return true



static func quiet_rest(b) -> bool:
	return TAKE_BODY.burst_fired_on and b._now() < b.btac_quiet_until




static func at_corner_step(b) -> bool:
	var s: Soldier = b.body
	var st: Vector3 = b._corner_step()
	return Vector2(st.x - s.global_position.x, st.z - s.global_position.z).length() <= STEP_NEAR








static func step_onto(b) -> bool:
	if not take_fires(b) or not b.body.blind_fire or b.cp == null or b.cp.carrier != null or not b._corner_blind(b.cp):
		return false
	var s: Soldier = b.body
	var st: Vector3 = b._corner_step()
	var to: = Vector3(st.x - s.global_position.x, 0.0, st.z - s.global_position.z)
	var d: = to.length()
	if d > STEP_ONTO_MAX:
		return false
	var aim: = st
	if d > 0.02:
		aim += to / d * Soldier.STATION_DEADBAND * 0.95
	s.keep_station(Vector3(aim.x, s.global_position.y, aim.z), Vector3.ZERO)
	return true





static func hold_burst(b) -> void :
	if take_fires(b) and b.body.blind_fire:
		b._blind_hold = maxf(b._blind_hold, TAKE_BODY.burst_owed_s(b.body) + 0.05)
		b._blind_wild = wildness(b)



static func burst_owed(b) -> bool:
	return take_fires(b) and b.body.blind_fire and TAKE_BODY.burst_owed_s(b.body) > 0.0






static func faces_blind(b) -> bool:
	return take_fires(b) and b.body.blind_fire and b.body.blind_aim != Vector3.ZERO







static func mark_swung(b, at: Vector3) -> bool:
	if not take_fires(b):
		return false
	var s: Soldier = b.body
	return TAKE_BODY.in_burst(s) and not TAKE_BODY._faces_within(s, at, TAKE_BODY.RISE_FACE)



static func bolt_gun(b) -> bool:
	return TAKE_BODY.burst_fired_on and b.body.cls.ballistic
