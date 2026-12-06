class_name HandUp
extends RefCounted



























































static var enabled: = not UserArgs.args.has("--nohandup")
static var all_long: = UserArgs.args.has("--handupall")

static var debug: = UserArgs.args.has("--handupdebug")



const LONG_CHANCE: = 0.5
const LONG_NEAR: = 0.25




const LONG_LIE: = Vector2(4.5, 8.0)

const SEEK_EVERY: = 0.3


const LEFT_MIN: = 1.4

const RANGE: = 10.0



const STEADY: = 0.62
const FEAR: = 0.85
const CLOSE: = 3.2



const SAME_FLOOR: = 1.2

const WAIT_MAX: = 6.0



const KNEEL: = 0.88
const SHAKE: = 0.85
const SAY_AT: = 0.4
const REACH_BY: = 0.7

const SHAKE_HZ: = 3.1
const SHAKE_M: = 0.035



const SIDE: = 0.55



const BOW: = 0.95


const BOW_MORE: = 0.45
const BOW_OFFER: = 0.34
const LEAN_BACK: = -0.12




const STAND_LEAD: = 0.08
const STAND_AT: = {"helped_front": 0.45}


const HAUL_GAP: = 0.6

const PULL_MAX: = 4.5

const LET_GO: = 0.3

const DAZE_AFTER: = 1.8


const CLEARS: = 1.0

const COME_ROUND: = 0.12


static var lies: = 0
static var sent: = 0
static var pulled: = 0
static var alone: = 0
static var waited_out: = 0


static func line() -> String:
	return "[handup] lay on %d  mates sent %d  pulled up %d  up alone %d  waited out %d" % [
		lies, sent, pulled, alone, waited_out]





static func deal(s: Soldier, near: float, high: bool) -> float:
	if not enabled or s == null:
		return 0.0
	var h: = absi(hash(String(s.name) + ":up" + str(Engine.get_physics_frames())))
	var a: = float(h % 1000) / 1000.0
	var b: = float((h / 1000) % 1000) / 1000.0
	if not (all_long or high or a < LONG_CHANCE + LONG_NEAR * clampf(near, 0.0, 1.0)):
		return 0.0
	lies += 1
	return lerpf(LONG_LIE.x, LONG_LIE.y, b)




static func seek(s: Soldier) -> void :
	if not enabled or s == null or s.game == null or s.net_puppet:
		return
	var at: = s.global_position
	var best: SoldierBrain = null
	var best_d: = RANGE
	var near_men: Array = s.game.near(at, RANGE) if s.game.has_method("near")\
	else s.game.get("soldiers")
	for o in near_men:
		var m: = o as Soldier
		if m == null or m == s or m.team != s.team or m.dead:
			continue
		var d: = Vector2(m.global_position.x - at.x, m.global_position.z - at.z).length()
		if d >= best_d:
			continue
		if absf(m.global_position.y - at.y) > SAME_FLOOR and not SoldierBrain.OLD_THROUGH_FLOOR:
			continue
		var br: = m.brain as SoldierBrain
		if br == null or not free_for(br, s, d):
			continue
		best_d = d
		best = br
	if best != null:
		assign(best, s)




static func free_for(br: SoldierBrain, man: Soldier, d: float) -> bool:
	var b: Soldier = br.body
	if b == null or b.dead or b.downed or b.net_puppet or br.net_stub or br.suspended:
		return false


	if b.blast_helpless() or b.is_prone() or b.surrendered or b.cuffed\
	or b.carrier != null or b.in_melee or b.being_dragged:
		return false
	if b.hand_up_to != null and b.hand_up_to != man:
		return false


	if b.drag_target != null or b.heal_target != null or b.guarding != null\
	or b.evac_job != null or b.stretcher != null or b.on_stretcher != null:
		return false
	if b.throwing or b.firing_rpg or b.salvaging or b.digging or b.crate_drill\
	or b.mortar_loading or b.mortar_kneel or b.mortar_sight or b.glassing\
	or b.seated or b.mounting_weapon:
		return false
	if b.ladder != Soldier.Ladder.NONE or b.trench_traverse != Soldier.TrenchTraverse.NONE\
	or b.vault_state != Soldier.Vault.NONE or b.cover_entry_active()\
	or b.drowning() or b.below != man.below:
		return false
	match br.state:
		SoldierBrain.State.RESCUE_GO, SoldierBrain.State.RESCUE_DRAG, \
		SoldierBrain.State.RESCUE_HEAL, SoldierBrain.State.ESCORT, \
		SoldierBrain.State.CREW_UP, SoldierBrain.State.REPAIR, \
		SoldierBrain.State.ROPE:
			return false
	if br.stack_at != Vector3.INF or br.peek_through != Vector3.INF:
		return false

	if b.cls != null and b.cls.kind == SoldierClass.Kind.LMG and br.has_target():
		return false

	if b.suppression > STEADY and d > CLOSE:
		return false


	return br.rescue_in_range(man.global_position)



static func still_free(br: SoldierBrain, man: Soldier) -> bool:
	var b: Soldier = br.body
	if absf(b.global_position.y - man.global_position.y) > SAME_FLOOR and not SoldierBrain.OLD_THROUGH_FLOOR:
		return false
	var d: = Vector2(b.global_position.x - man.global_position.x, 
		b.global_position.z - man.global_position.z).length()
	return free_for(br, man, minf(d, CLOSE))



static func assign(br: SoldierBrain, man: Soldier) -> void :
	man.helped_by = br.body
	man._help_wait = 0.0
	br.body.hand_up_to = man
	br.body.hand_up_t = -1.0


	br.body.stagger_t = minf(br.body.stagger_t, CLEARS)
	br.hand_up_go(man)
	sent += 1





static func spot_for(man: Soldier, from: Vector3, map: TacticalMap) -> Vector3:
	var axis: = man.lying_axis()
	var side: = Vector3( - axis.z, 0.0, axis.x)
	var chest: = man.lying_chest()
	var to: = Vector3(from.x - chest.x, 0.0, from.z - chest.z)
	if side.dot(to) < 0.0:
		side = - side
	var sh: = man.lying_shoulder(chest + side)
	var y: = man.global_position.y
	var spot: = Vector3(sh.x, y, sh.z) + side * SIDE
	if map != null and map.covers(spot) and map.is_solid_world(spot):
		var far: = man.lying_shoulder(chest - side)
		var other: = Vector3(far.x, y, far.z) - side * SIDE
		if not map.is_solid_world(other):
			return other
		if to.length_squared() > 0.0001:
			return Vector3(sh.x, y, sh.z) + to.normalized() * SIDE
	return spot





static func shake(t: float, push: Vector3) -> Vector3:
	if t < KNEEL or t > KNEEL + SHAKE or push.length_squared() < 1e-06:
		return Vector3.ZERO
	var u: = (t - KNEEL) / SHAKE
	var dir: = (Vector3(push.x, 0.0, push.z).normalized() + Vector3.UP * 0.35).normalized()
	return dir * (SHAKE_M * sin(PI * u) * sin(TAU * SHAKE_HZ * (t - KNEEL)))



static func shaking(t: float) -> bool:
	return t >= KNEEL and t <= KNEEL + SHAKE
