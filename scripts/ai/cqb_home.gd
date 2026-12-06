class_name CqbHome
extends RefCounted




























































static var on: = not UserArgs.args.has("--nocqbhome")

const CQB_DIALS: = preload("res://scripts/ai/cqb_dials.gd")
static var quick_on: = on and not UserArgs.args.has("--oldcqbquick")
static var feet_on: = on and not UserArgs.args.has("--oldcqbprone")
static var room_first_on: = on and not UserArgs.args.has("--oldcqbrescue")
static var pack_on: = on and not UserArgs.args.has("--oldcqbpack")
static var aware_on: = on and not UserArgs.args.has("--oldcqbhear")
static var doorw_on: = on and not UserArgs.args.has("--oldcqbdoorw")
static var snap_on: = on and not UserArgs.args.has("--oldcqbsnap")
static var shut_on: = on and not UserArgs.args.has("--oldcqbshut")
static var entryfire_on: = on and not UserArgs.args.has("--oldcqbentryfire")





static var pair_on: = on and not UserArgs.args.has("--oldcqbpair")
const PAIR_STACK: = 3





static var corner_on: = on and not UserArgs.args.has("--oldcqbcorner")
const FIT_R: = 0.38
const FIT_H: = 1.72
const FIT_STEP: = 0.25
const FIT_TRIES: = 6



static func fit_place(game: Node, p: Vector3, toward: Vector3) -> Vector3:
	if not corner_on or game == null:
		return p
	var gm: Game = game as Game
	if gm == null or not gm.is_inside_tree():
		return p
	var dss: PhysicsDirectSpaceState3D = gm.get_world_3d().direct_space_state
	var cs: = CapsuleShape3D.new()
	cs.radius = CQB_DIALS.fit_r
	cs.height = FIT_H
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = cs
	q.collision_mask = Soldier.BODY_MASK
	var at: Vector3 = p
	for k: int in FIT_TRIES + 1:
		q.transform = Transform3D(Basis.IDENTITY, Vector3(at.x, at.y + FIT_H * 0.5 + 0.06, at.z))
		if dss.intersect_shape(q, 1).is_empty():
			if k > 0 and not TickCrew.phase:
				stats["corner_fit"] = int(stats.get("corner_fit", 0)) + 1
			return at
		at = at.move_toward(Vector3(toward.x, at.y, toward.z), FIT_STEP)
	if not TickCrew.phase:
		stats["corner_nofit"] = int(stats.get("corner_nofit", 0)) + 1
	return p














static var narrow_on: = on and UserArgs.args.has("--cqbnarrow") and not UserArgs.args.has("--oldcqbnarrow")
const NARROW_WALL: = 0.5
const NARROW_MIN: = 1.2



static func room_inset(rc: Rect2, wall: float) -> Rect2:
	if not narrow_on:

		return rc.grow( - (wall if not CQB_DIALS.enabled else CQB_DIALS.corner_wall))
	var cw: float = CQB_DIALS.corner_wall
	var wx: float = clampf((rc.size.x - NARROW_MIN) * 0.5, CQB_DIALS.narrow_wall, cw)
	var wz: float = clampf((rc.size.y - NARROW_MIN) * 0.5, CQB_DIALS.narrow_wall, cw)
	return rc.grow_individual( - wx, - wz, - wx, - wz)



static func along_wall(t: float, lo: float, hi: float) -> float:
	if not narrow_on:
		return t
	return clampf(t, lo, hi)









static var nosurrender_on: = on and not UserArgs.args.has("--oldcqbsurrender")



static func no_surrender(s: Soldier) -> bool:
	if not nosurrender_on or s == null or not is_instance_valid(s) or s.game == null:
		return false
	if building_of(s.game, s.global_position, AT_PAD) != null:
		return true
	return in_frame(s)











static var doorpost_on: = on and UserArgs.args.has("--cqbdoorpost") and not UserArgs.args.has("--oldcqbdoorpost")
const POST_D: = 0.55




static func off_doorways(game: Node, cand: Array) -> Array:
	if not doorpost_on or cand.is_empty():
		return cand
	var keep: Array = []
	for e: Variant in cand:
		var row: Array = e as Array
		var p: CoverPoint = row[1] as CoverPoint if row.size() > 1 else null
		if p == null or not _in_a_frame(game, p.position):
			keep.append(e)
	if keep.is_empty() or keep.size() == cand.size():
		return cand
	if not TickCrew.phase:
		stats["doorpost_dropped"] = int(stats.get("doorpost_dropped", 0)) + cand.size() - keep.size()
	return keep



static func _in_a_frame(game: Node, at: Vector3) -> bool:
	var b: BuildingGen.Building = building_of(game, at, 1.0)
	if b == null:
		return false
	for o: BuildingGen.Opening in b.openings:
		if not o.is_door:
			continue
		var rel: Vector3 = at - o.pos
		if absf(rel.y) > 1.5:
			continue
		var n: = Vector3(o.normal.x, 0.0, o.normal.z)
		if n.length_squared() < 0.0001:
			continue
		n = n.normalized()
		if absf(rel.x * n.x + rel.z * n.z) > POST_D:
			continue
		if absf(rel.x * - n.z + rel.z * n.x) <= o.width() * 0.5 + 0.1:
			return true
	return false



static var bang_retry_on: = on and not UserArgs.args.has("--oldcqbkick") and not UserArgs.args.has("--oldcqbbang")\
and not UserArgs.args.has("--oldcqbstorm")


const QUICK_R: = 18.0

const QUICK_K: = 0.5

const AT_PAD: = 1.5


const HEAR_R: = 8.0

const ROOM_R: = 14.0


static var stats: = {"quick": 0, "feet": 0, "room_waits": 0, "room_called_off": 0, "peek_now": 0, "no_spell": 0, 
	"held_in": 0, "kept_again": 0}






const GRID: = 16.0
static var _grid: = {}
static var _grid_arena: = 0
static var _grid_n: = -1


static func _index(ar: Arena) -> void :
	_grid = {}
	_grid_arena = ar.get_instance_id()
	_grid_n = ar.buildings.size()
	for b: BuildingGen.Building in ar.buildings:
		var r: Rect2 = b.rect.grow(2.0)
		for gx in range(floori(r.position.x / GRID), floori(r.end.x / GRID) + 1):
			for gz in range(floori(r.position.y / GRID), floori(r.end.y / GRID) + 1):
				var k: = Vector2i(gx, gz)
				if not _grid.has(k):
					_grid[k] = []
				var cell: Array = _grid[k]
				cell.append(b)



static func _arena(game: Node) -> Arena:
	if game == null:
		return null


	var v = game.get("arena")
	if not is_instance_valid(v):
		return null
	return v as Arena



static func building_of(game: Node, p: Vector3, pad: = 0.0) -> BuildingGen.Building:
	var ar: Arena = _arena(game)
	if ar == null:
		return null
	var stale: bool = ar.get_instance_id() != _grid_arena or ar.buildings.size() != _grid_n
	if stale:
		if TickCrew.phase:
			return ar.building_at(p, pad)
		_index(ar)
	var k: = Vector2i(floori(p.x / GRID), floori(p.z / GRID))
	if not _grid.has(k):
		return null
	var cell: Array = _grid[k]
	for b: BuildingGen.Building in cell:
		if b.fallen:
			continue
		if b.contains(p, pad):
			return b
	return null



static func seen_close(b: SoldierBrain, r: float) -> Soldier:
	if b == null or b.body == null:
		return null
	var me: Soldier = b.body
	var here: Vector3 = me.global_position
	var best: Soldier = null
	var best_d: = r * r
	for k in b.contacts:
		var c: SoldierBrain.Contact = b.contacts[k]
		if c == null or not c.visible:
			continue
		var e: Soldier = c.enemy
		if e == null or not is_instance_valid(e) or e.dead or e.downed or e.surrendered or e.below != me.below:
			continue
		var d: = here.distance_squared_to(e.global_position)
		if d < best_d:
			best_d = d
			best = e
	return best




static func quick(b: SoldierBrain) -> bool:
	if not quick_on or b == null or b.body == null:
		return false
	var me: Soldier = b.body
	if me.below:
		return false
	var e: Soldier = seen_close(b, CQB_DIALS.quick_r)
	if e == null:
		return false
	if building_of(b.game, me.global_position, AT_PAD) == null\
	and building_of(b.game, e.global_position, 0.3) == null:
		return false
	if not TickCrew.phase:
		stats["quick"] = int(stats["quick"]) + 1
	return true



static func door_w(o) -> float:
	if doorw_on:
		return float(o.width())
	return BuildingGen.DOOR_W if bool(o.is_door) else BuildingGen.WINDOW_W



const SNAP_R: = 7.0
const SNAP_HOLD: = 1.2
const SNAP_AGAIN: = 0.8



const ENTRY_FIRE_SPREAD: = 1.4
const ENTRY_FIRE_CD: = 0.45

const FRAME_D: = 0.8



static func in_frame(me: Soldier) -> bool:
	var b: BuildingGen.Building = building_of(me.game, me.global_position, 1.0)
	if b == null:
		return false
	var p: Vector3 = me.global_position
	for o: BuildingGen.Opening in b.openings:
		if not o.is_door:
			continue
		var rel: Vector3 = p - o.pos
		if absf(rel.y) > 1.5:
			continue
		var n: = Vector3(o.normal.x, 0.0, o.normal.z)
		if n.length_squared() < 0.0001:
			continue
		n = n.normalized()
		var along: = Vector3( - n.z, 0.0, n.x)
		if absf(rel.dot(n)) < FRAME_D and absf(rel.dot(along)) < o.width() * 0.5 + 0.2:
			return true
	return false



static func entering(b: SoldierBrain) -> bool:
	if not b.has_meta(&"cqb_sector"):
		return false
	var mk: Array = b.get_meta(&"cqb_sector")
	return float(SimClock.ms()) * 0.001 < float(mk[3])




static func entry_fire(b: SoldierBrain, at: Vector3) -> bool:
	if not entryfire_on or b == null or b.body == null or not b.cqb_quick or not b.target_visible():
		return false
	if b.body.global_position.distance_to(at) > SNAP_R + 1.0:
		return false
	if not TickCrew.phase:
		stats["entry_fire"] = int(stats.get("entry_fire", 0)) + 1
	return true




static func snap_start(b: SoldierBrain) -> bool:
	if not snap_on or b == null or b.body == null or not b.cqb_quick or b.direct_on or b.net_stub:
		return false
	if b._snap_until > 0.0:
		return false
	var now: float = b._now()
	if now < b._snap_next or not b.has_target() or not b.target_visible():
		return false
	var me: Soldier = b.body
	var t: Soldier = b._target
	if t == null or not is_instance_valid(t) or me.global_position.distance_to(t.global_position) > SNAP_R:
		return false

	if me.dead or me.downed or me.is_prone() or is_instance_valid(me.stairs) or me.carrier != null or me.throwing or me.reloading\
	or me.cover_entry_active() or me.traversing_ladder() or b.in_trench():
		return false
	if me.cover_body != null and me.cover_body.active():
		return false


	if entryfire_on and (entering(b) or in_frame(me)):
		return false
	if not b._live_shot(t.chest_position()):
		return false
	me.halt()
	b._snap_until = now + SNAP_HOLD
	b._snap_next = now + SNAP_AGAIN
	b._snap_rounds = 0
	b._snap_burst = randi_range(2, 4)
	if not TickCrew.phase:
		stats["snap"] = int(stats.get("snap", 0)) + 1
	return true



static func snap_keep(b: SoldierBrain) -> bool:
	if not snap_on or b == null or b.body == null or not b.cqb_quick:
		return false
	if b._snap_rounds >= b._snap_burst or not b.has_target() or not b.target_visible():
		return false
	var t: Soldier = b._target
	return t != null and is_instance_valid(t) and b.body.global_position.distance_to(t.global_position) <= SNAP_R



static func door_shut(sq: Squad) -> bool:
	if not shut_on or sq == null or sq.breach_at == Vector3.INF or sq.game == null:
		return false



	if sq.has_meta(&"cqb_kick"):
		var st: Dictionary = sq.get_meta(&"cqb_kick")
		if int(st.get("phase", -1)) == 2:






			var in_play: bool = bool(st.get("post_due", false)) or st.has("partner_t")
			var failed: bool = bang_retry_on and ( not in_play or ( not bool(st.get("post_due", false))\
			and bool(st.get("partner_done", false)) and sq._frags_thrown <= 0 and not sq._frag_out))
			if not failed:
				return true
	var ar: Arena = _arena(sq.game)
	if ar == null:
		return false
	var vd = preload("res://scripts/world/village_doors.gd").of(ar)
	if vd == null:
		return false
	var at: Vector3 = sq.breach_at
	for d in vd.near(at):
		if not bool(d.shut):
			continue
		var dc: Vector3 = d.centre
		if Vector2(dc.x - at.x, dc.z - at.z).length() <= 1.6:
			stats["shut_holds"] = int(stats.get("shut_holds", 0)) + 1
			return true
	return false




static func aware_r(b: SoldierBrain, base: float) -> float:
	if not aware_on or b == null or b.body == null:
		return base
	var me: Soldier = b.body
	if me.below or building_of(b.game, me.global_position, 0.3) == null:
		return base
	return maxf(base, CQB_DIALS.hear_inside)







static func peek_now(bv) -> bool:
	var b: = bv as SoldierBrain
	if not quick_on or b == null or not b.cqb_quick:
		return false
	var t: Soldier = b._target
	if t == null or not is_instance_valid(t) or t.dead or not b.target_visible():
		return false
	var me: Soldier = b.body
	if me.global_position.distance_to(t.global_position) > CQB_DIALS.quick_r:
		return false
	if not TickCrew.phase:
		stats["peek_now"] = int(stats["peek_now"]) + 1
	return true



static func no_spell(bv) -> bool:
	if not peek_now(bv):
		return false
	if not TickCrew.phase:
		stats["no_spell"] = int(stats["no_spell"]) + 1
	return true











static var held_in_on: = on and not UserArgs.args.has("--oldhousein")



static func inside_slots(b: SoldierBrain, cand: Array) -> Array:
	if not held_in_on or cand.is_empty() or not b.holds_a_house():
		return cand
	var h: = b.order_house as BuildingGen.Building
	if h == null:
		return cand
	var keep: Array = []
	for e in cand:
		var cp: CoverPoint = e[1]
		if cp.upper or h.contains(cp.position):
			keep.append(e)
	if keep.is_empty() or keep.size() == cand.size():
		return cand
	if not TickCrew.phase:
		stats["held_in"] = int(stats["held_in"]) + 1
	return keep
















static var clear_last_on: = on and not UserArgs.args.has("--oldclearlast")
const KEPT_WATCH: = 90.0
const KEPT_EVERY: = 1.5
const KEPT_TRIES: = 3



static func clear_min() -> int:
	return 1 if clear_last_on else 2



static func kept_begin(sq: Squad, b) -> void :
	if not clear_last_on or b == null or not HouseClear.fits(b):
		return
	if b != sq.kept_b:
		sq.kept_tries = 0
	sq.kept_b = b
	sq.kept_t = sq._now()
	sq.kept_look = sq._now()



static func kept_tick(sq: Squad, live: Array) -> bool:
	if not clear_last_on or sq.kept_b == null:
		return false




	if preload("res://scripts/ai/garrison_hunt.gd").on:
		return false
	var b = sq.kept_b
	var now: float = sq._now()
	if b.fallen or now - sq.kept_t > KEPT_WATCH or sq.kept_tries >= KEPT_TRIES\
	or not (sq.cmd == Squad.Cmd.HOLD or sq.cmd == Squad.Cmd.ASSAULT) or not b.contains(sq.cmd_at, 3.0):
		sq.kept_b = null
		return false
	if sq.block_clear != null or sq.breach_at != Vector3.INF or now - sq.kept_look < KEPT_EVERY or live.is_empty():
		return false
	sq.kept_look = now
	var there: = false
	for m in live:
		if b.contains(m.body.global_position, 2.0):
			there = true
			break
	if not there or not HouseClear.make(b, sq.cmd_at, now).held_any(sq):
		return false
	if not sq._clear_house(b):
		return false
	sq.kept_tries += 1
	TickCrew.count(stats, "kept_again")
	PlayLog.note("CLEAR", "%s: a man of theirs is in the house it took: the clear again (%d of %d)" % [sq.name, 
		sq.kept_tries, KEPT_TRIES])
	return true



static func feet_inside(s: Soldier) -> bool:
	if not feet_on or s == null or s.below or s.brain == null:
		return false
	if building_of(s.game, s.global_position, 0.3) == null:
		return false
	if not TickCrew.phase:
		stats["feet"] = int(stats["feet"]) + 1
	return true








static var up_on: = on and not UserArgs.args.has("--oldcqbup")
const UP_AFTER: = 1.0



static func up_inside(s: Soldier) -> bool:
	if not up_on or s == null or s.prone == null or s.dead or s.downed or s.below:
		return false
	var p: ProneBody = s.prone
	if not p.lying() or p.reclined() or not p.may_rise() or p.down_for() < CQB_DIALS.up_after:
		return false


	if building_of(s.game, s.global_position, 0.3) == null and not in_frame(s):
		return false
	var gm: Game = s.game as Game
	if gm != null:
		var here: Vector3 = s.global_position
		for gv: Variant in gm.grenades:
			var gr: Grenade = gv as Grenade
			if gr == null or not is_instance_valid(gr) or not gr.live or not gr.lethal:
				continue
			if not TunnelNet.same_storey(here, gr.global_position):
				continue
			if here.distance_to(gr.global_position) <= Grenade.BLAST + 1.0:
				return false
	if not TickCrew.phase:
		stats["up_inside"] = int(stats.get("up_inside", 0)) + 1
	return true




static func room_first(sq: Squad, m: SoldierBrain) -> bool:
	if not room_first_on or sq == null or m == null or m.body == null:
		return false
	var down: Soldier = m.body
	var at: Vector3 = down.global_position
	if building_of(sq.game, at, 1.0) == null:
		return false
	for mate_v in sq.members:
		var mate: SoldierBrain = mate_v
		if mate == null or mate == m or mate.body == null or mate.body.dead or mate.body.downed:
			continue
		for k in mate.contacts:
			var c: SoldierBrain.Contact = mate.contacts[k]
			if c == null or not c.visible:
				continue
			var e: Soldier = c.enemy
			if e == null or not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
				continue
			if e.global_position.distance_to(at) <= ROOM_R:
				return true
	return false
