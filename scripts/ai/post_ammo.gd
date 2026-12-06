extends RefCounted










































const AMMO_ERRAND: = preload("res://scripts/ai/ammo_errand.gd")
const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")


static var on: bool = not UserArgs.args.has("--nopostrearm")


const RUNNERS: = 2
const RUNNERS_FROM: = 5



const PER_STOREY: = 6.0
const STOREY_H: = 2.8
const GROUND_ALLOW: = 10.0


const HOME_MAX: = 45.0


const AT_POST: = 2.5


const AT_FEET: = 4.0


static var runs: = 0
static var homes: = 0
static var home_gave_up: = 0





class Run:
	var at: = Vector3.INF
	var slot: CoverPoint = null
	var house = null
	var down: = false
	var home_t: = -1.0







static func go(b) -> bool:
	if not on or b.defending() or b.gun_run != null or b.body.carried_crate != null:
		return false


	var here: = _box_at_feet(b)
	if here != null:
		_mark(b, false)
		_off_place(b)
		b._to_box(here)
		return true
	if _off_storey(b) >= _runners(b):
		return false
	var crate: AmmoCrate = AMMO_ERRAND.nearest_crate(b)
	if crate != null and not b._route_survivable(crate.global_position):
		crate = null
	var at = null
	if crate == null:
		at = b._nearest_issue()
		if at != null and not b._route_survivable(b._issue_goal(at)):
			at = null
	if crate == null and at == null:
		return false
	_mark(b, true)
	_off_place(b)
	if crate != null:
		b._to_box(crate)
	else:
		b._base_target = at
		b._crate_target = null
		b._crate_t = 0.0
		b._repath_t = 0.8
		b._goto(SoldierBrain.State.DRAW_AMMO)
		b._path_to(b._issue_goal(at), Soldier.RUN_SPEED)
	runs += 1
	return true





static func note_draw(b) -> void :
	if not on or b.ammo_post != null:
		return
	if b._block_post() or up_post(b):
		_mark(b, false)









static func up_post(b) -> bool:
	if not on or not b.has_order() or b.game == null:
		return false
	var h = b.order_house
	if h != null and h.get("block") == null and b.holds_a_house() and h.has_method("upstairs")\
	and h.upstairs(b.order_at):
		return true
	if BLOCK_TAKE.old or b.order_at.y <= BlockRoute.UPPER_Y:
		return false
	return BlockRoute.block_at(b.game, b.order_at) != null




static func _mark(b, down: bool) -> void :
	if b.ammo_post != null:
		b.ammo_post.down = b.ammo_post.down or down
		return
	var r: = Run.new()
	r.at = b.order_at if b.order_at != Vector3.INF else b.body.global_position
	r.slot = b.cp
	r.house = b.order_house
	r.down = down
	b.ammo_post = r




static func _off_place(b) -> void :
	b.cover.release_all_for(b.body)
	b.cp = null
	b.squad.release_move(b)
	b.squad.tell(b, SoldierPose.Sign.AMMO)




static func _box_at_feet(b) -> AmmoCrate:
	var s: Soldier = b.body
	var p0: = s.global_position
	for c in b.game.crates:
		if not is_instance_valid(c) or not c.on_ground() or c.cosmetic or c.spent()\
		or (c.team != s.team and not c.has_meta(&"royale_open")):
			continue
		var p: Vector3 = c.global_position
		if absf(p.y - p0.y) <= SoldierBrain.STOREY_BAND\
		and Vector2(p.x - p0.x, p.z - p0.z).length() < AT_FEET and not AMMO_ERRAND.refused(b, c):
			return c
	return null



static func _runners(b) -> int:
	return RUNNERS if b.squad != null and b.squad.alive().size() >= RUNNERS_FROM else 1



static func _off_storey(b) -> int:
	if b.squad == null:
		return 0
	var n: = 0
	for m in b.squad.alive():
		if m == b or m.ammo_post == null or not m.ammo_post.down\
		or m.ammo_post.house != b.order_house:
			continue
		var ms: Soldier = m.body
		if ms != null and not ms.dead and not ms.downed:
			n += 1
	return n




static func allow(b) -> float:
	var r = b.ammo_post
	if r == null or not r.down:
		return 0.0
	var ground: = 0.0
	if Terraces.on:
		ground = Terraces.y_at(r.at)
	return GROUND_ALLOW + maxf(0.0, r.at.y - ground) / STOREY_H * PER_STOREY












static func home(b) -> bool:
	var r = b.ammo_post
	if r == null:
		return false
	var s: Soldier = b.body
	if s == null or s.dead or s.downed:
		return false
	var st: int = b.state
	if st == SoldierBrain.State.FETCH_CRATE or st == SoldierBrain.State.RESUPPLY\
	or st == SoldierBrain.State.DRAW_AMMO or st == SoldierBrain.State.DEPLOY_CRATE:
		return false

	if r.house != b.order_house or (r.house != null and r.house.fallen):
		_arrive(b, false)
		return false


	if b.husbanding() and (s.carried_crate != null or _box_at_feet(b) != null):
		return false
	if r.home_t < 0.0:
		r.home_t = 0.0
		_head_home(b)
		return true
	r.home_t += b.think_dt
	var post: Vector3 = r.at
	var here: = s.global_position
	var slot: CoverPoint = r.slot
	if absf(post.y - here.y) < SoldierBrain.STOREY_BAND\
	and (Vector2(post.x - here.x, post.z - here.z).length() < AT_POST
			or (slot != null and b.cp == slot and st == SoldierBrain.State.IN_COVER)):
		_arrive(b, true)
		return false
	if r.home_t > HOME_MAX + allow(b):
		_arrive(b, false)
		return false
	if slot != null and b.cp != slot and _slot_ok(b, slot) and s.stairs == null:
		_head_home(b)
		return true
	return false




static func _head_home(b) -> void :
	var r = b.ammo_post
	var slot: CoverPoint = r.slot
	if slot != null and is_instance_valid(slot) and _slot_ok(b, slot):
		b._take(slot)
		b._goto(SoldierBrain.State.MOVE_TO_COVER)
		b._path_to(slot.position, Soldier.RUN_SPEED)
		return
	if b.state != SoldierBrain.State.ADVANCE:
		b._goto(SoldierBrain.State.ADVANCE)
	b._path_to(r.at, Soldier.RUN_SPEED)


static func _slot_ok(b, slot: CoverPoint) -> bool:
	return slot.reserved_by == null or slot.reserved_by == b.body\
	or not is_instance_valid(slot.reserved_by)



static func _arrive(b, at: bool) -> void :
	var r = b.ammo_post
	var slot: CoverPoint = r.slot
	b.ammo_post = null
	if at:
		homes += 1
	else:
		home_gave_up += 1
	if at and slot != null and is_instance_valid(slot) and _slot_ok(b, slot) and b.cp != slot:
		b._take(slot)
		if b.state != SoldierBrain.State.IN_COVER:
			b._goto(SoldierBrain.State.MOVE_TO_COVER)
			b._path_to(slot.position, Soldier.WALK_SPEED)
