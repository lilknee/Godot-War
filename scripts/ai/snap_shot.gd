class_name SnapShot
extends RefCounted
















static var on: = not UserArgs.args.has("--nosnapshot")

const FIGHT: = preload("res://scripts/ai/infantry_fight.gd")






static var relook_on: = not UserArgs.args.has("--norelook")

const RELOOK: = 4.0

const HURT_S: = 3.0
static var relooks: = 0

const CALM: = 0.3

const WALL_NEAR: = 3.0

const HOLD: = 1.8

const AGAIN: = 3.5

const BURST: = Vector2i(2, 4)

static var snaps: = 0
static var ends: = {}




static func think(b) -> bool:
	if not on or b.body == null or b.net_stub:
		return false
	var s = b.body
	var now: float = b._now()

	var seen: bool = b.target_visible() or FIGHT.move_seen(b)
	if b._snap_until > 0.0:
		if now >= b._snap_until:
			_end(b, "spent")
			return false
		if not b.has_target() or not seen:
			_end(b, "lost sight")
			return false

		if preload("res://scripts/ai/cqb_home.gd").snap_keep(b):
			return true
		if s.suppression > CALM or b._pinned:
			_end(b, "fire found him")
			return false
		if b._snap_rounds >= b._snap_burst:
			_end(b, "burst")
			return false
		return true


	if preload("res://scripts/ai/cqb_home.gd").snap_start(b):
		return true
	if now < b._snap_next or not b.has_target() or not seen:
		return false
	if s.suppression > CALM or b._pinned or s.dead or s.downed:
		return false

	if s.global_position.distance_to(b._target_pos) > FIGHT.snap_reach():
		return false


	var on_move: bool = b._obeying() and b.order_kind == SoldierBrain.OrderKind.MOVE


	if b.direct_on or (b._order_back and not on_move) or (b._obeying() and b.order_kind == SoldierBrain.OrderKind.DIRECT):
		return false
	if on_move and not FIGHT.move_snap(b):
		return false

	var has_wall: bool = b.cp != null and is_instance_valid(b.cp)
	if has_wall and b.cp.carrier != null:
		return false
	var goal: Vector3 = b.cp.position if has_wall else (b.order_at if on_move else Vector3.INF)
	if goal == Vector3.INF or s.global_position.distance_to(goal) < WALL_NEAR:
		return false
	if b.in_trench() or s.stairs != null or s.is_prone() or s.carrier != null or s.throwing or s.reloading\
	or s.cover_entry_active() or s.traversing_ladder() or (s.cover_body != null and s.cover_body.active()):
		return false
	if b._target == null or not is_instance_valid(b._target) or not b._live_shot(b._target.chest_position()):
		return false
	s.halt()
	b._snap_until = now + HOLD
	b._snap_next = now + AGAIN
	b._snap_rounds = 0
	b._snap_burst = randi_range(BURST.x, BURST.y)
	if not TickCrew.phase or TickCrew.tally(&"SnapShot.snaps"):
		snaps += 1
	return true




static func act(b, delta: float) -> void :
	var s = b.body
	s.set_stance(0.0)
	s.set_lean(Vector3.ZERO, 0.0)
	if b._target == null or not is_instance_valid(b._target):
		return
	var aim_at: Vector3 = b._target.chest_position()
	s.face(b._flat_dir(s.global_position, b._target_pos))
	var al: Array = b._aim_live(aim_at)
	if al[1]:
		s.aim(al[0], delta, true)
	else:
		s.aim(al[0], delta)
	if not al[1] or not s.can_fire():
		return
	var before: int = s._rounds_out
	s.fire_at(al[0])
	if s._rounds_out != before:
		b._snap_rounds += 1


static func holding(b) -> bool:
	return on and b._snap_until > 0.0



static func _end(b, why: String) -> void :
	b._snap_until = 0.0
	TickCrew.count(ends, why)




static func relook(b) -> bool:
	if not relook_on or b.body == null or b.net_stub:
		return false
	var s = b.body



	if (s.blind_fire and not FIGHT.blind_dry(s)) or s.suppression > CALM or b._pinned\
	or b._now() - b._last_hurt_at < HURT_S or b.direct_on\
	or b.in_trench() or b._obeying() or s.is_prone() or s.reloading:
		b._relook_t = 0.0
		return false
	b._relook_t += b.think_dt
	if b._relook_t < RELOOK or not b._worth_leaving_yet():
		return false
	b._relook_t = 0.0
	if not TickCrew.phase or TickCrew.tally(&"SnapShot.relooks"):
		relooks += 1
	b._cover_cd = 0.0
	return b._choose_cover(true, false, false)
