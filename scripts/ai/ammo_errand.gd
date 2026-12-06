extends RefCounted







































static var on: bool = not UserArgs.args.has("--oldammoerrand")



const REFUSE_FOR: = 60.0
const REFUSE_MAX: = 5


const QUEUE_MAX: = 30.0


const AT_BOX: = 1.5
const NEARING_S: = 3.0

const AT_HAND: = 12.0
const STOREY: = 1.4


const TOP_UP_BAND: = 1

const TOP_UP_EVERY: = 2.0


const SENT_R: = 7.0



const STRIDE: = 0.85
const STRIDE_FAR: = 1.4


const STEP_UP: = 0.35
const STEP_DOWN: = 0.75
const LEDGE: = 1.35

const KNEE: = 0.45











static func box_spot(g, who: Soldier) -> Vector3:
	var foot: = who.global_position
	var fwd: = - who.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD
	var right: = Vector3( - fwd.z, 0.0, fwd.x)
	var ways: = [fwd, - fwd, right, - right, (right - fwd).normalized(), ( - right - fwd).normalized()]
	for pass_i in 3:
		var reach: = STRIDE if pass_i == 0 else STRIDE_FAR
		var drop: = STEP_DOWN if pass_i < 2 else LEDGE
		for d: Vector3 in ways:
			var p: Vector3 = foot + d * reach
			p.y = g._deck_under(p + Vector3.UP)
			if _clear(g, who, p, drop):
				return p
	return Vector3(foot.x, g._deck_under(foot + Vector3.UP), foot.z)






static func _clear(g, who: Soldier, p: Vector3, drop: = STEP_DOWN) -> bool:
	var dy: = p.y - who.global_position.y
	if dy > STEP_UP or dy < - drop:
		return false
	var m = g.get("map")
	if m != null and _solid(m, p):
		return false


	var a: = who.global_position + Vector3.UP * KNEE
	var q: = PhysicsRayQueryParameters3D.create(a, 
		Vector3(p.x, maxf(p.y, who.global_position.y) + KNEE, p.z), Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	if not who.get_world_3d().direct_space_state.intersect_ray(q).is_empty():
		return false
	if m == null:
		return true
	var free: = 0
	for i in AmmoCrate.SLOTS:
		var t: = TAU * float(i) / float(AmmoCrate.SLOTS)
		if not _solid(m, p + Vector3(sin(t), 0.0, cos(t)) * CrateDrill.BOX_OUT):
			free += 1
	return free >= 2


static func _solid(m, p: Vector3) -> bool:
	var c: Vector2i = m.world_to_fine(p)
	if c.x < 0 or c.y < 0 or c.x >= m.N or c.y >= m.N:
		return true
	return m.solid[c.y * m.N + c.x] != 0








static func refuse(b, src) -> void :
	if not on or src == null or not is_instance_valid(src):
		return
	var id: int = src.get_instance_id()
	var n: = 1
	if b.ammo_refused.has(id):
		n = int((b.ammo_refused[id] as Array)[1]) + 1
	b.ammo_refused[id] = [b._now() + REFUSE_FOR * float(mini(n, REFUSE_MAX)), n]
	b.ammo_refusals += 1



static func refused(b, src) -> bool:
	if not on or b.ammo_refused.is_empty() or src == null:
		return false
	var e = b.ammo_refused.get(src.get_instance_id())
	return e != null and b._now() < float(e[0])








static func queued(b, box: AmmoCrate) -> bool:
	var at: = box.global_position
	var now: float = b._now()
	for h in box.slots:
		if h == null or h == b.body or not is_instance_valid(h) or h.dead or h.downed:
			continue
		if h.crate_drill or Vector2(h.global_position.x - at.x, h.global_position.z - at.z).length() < AT_BOX:
			return true

		var hb = h.brain
		if hb != null and is_instance_valid(hb) and hb._crate_target == box\
		and float(hb._kneel_prog) >= 0.0 and now - float(hb._kneel_prog) < NEARING_S:
			return true
	return false




static func nearest_crate(b) -> AmmoCrate:
	if not on or b.ammo_refused.is_empty():
		return b.game.nearest_crate(b.body)
	var who: Soldier = b.body
	var best: AmmoCrate = null
	var best_d: = 42.0
	for c in b.game.crates:
		if not is_instance_valid(c) or not c.on_ground()\
		or (c.team != who.team and not c.has_meta(&"royale_open")):
			continue
		if refused(b, c):
			continue
		var d: float = who.global_position.distance_to(c.global_position)
		if d < best_d:
			best_d = d
			best = c
	return best










static func at_hand(b):
	var s: Soldier = b.body
	if not on or not s.ammo_auto:
		return null

	if not rockets_short(s) and (b.ammo_band < TOP_UP_BAND or s.spare_mags >= s.cls.mags):
		return null
	if b.has_target() or s.suppression >= Squad.CALM_SUPPRESSION or s.carried_crate != null\
	or b.gun_run != null or s.below or s.carrier != null or b._hunts_armour():
		return null
	var here: = s.global_position
	var best = null
	var best_d: = AT_HAND
	for c in b.game.crates:
		if not is_instance_valid(c) or not c.on_ground() or c.cosmetic\
		or (c.team != s.team and not c.has_meta(&"royale_open")):
			continue
		var p: Vector3 = c.global_position
		var d: = Vector2(p.x - here.x, p.z - here.z).length()
		if d < best_d and absf(p.y - here.y) < STOREY and not refused(b, c) and _may(b, p):
			best_d = d
			best = c
	for v in b.game.vehicles:
		if not is_instance_valid(v) or v.team != s.team or v.dead or v.ammo == null\
		or not v.ammo.can_issue():
			continue
		var p: Vector3 = v.ammo.door_point()
		var d: = Vector2(p.x - here.x, p.z - here.z).length()
		if d < best_d and not refused(b, v.ammo) and _may(b, p):
			best_d = d
			best = v.ammo
	return best



static func _may(b, p: Vector3) -> bool:
	if b.defending() and not b._holds_reach(p, SoldierBrain.DEFEND_RESCUE):
		return false
	if b._block_post() and absf(p.y - b.body.global_position.y) > SoldierBrain.STOREY_BAND:
		return false
	return true









static func sent_to(b) -> bool:
	if not on or b.order_at == Vector3.INF or not b.waypoints.is_empty():
		return false
	var s: Soldier = b.body
	if (s.spare_mags >= s.cls.mags and not rockets_short(s)) or s.carried_crate != null or b.gun_run != null\
	or s.below or s.carrier != null:
		return false
	b.top_up_t -= b.think_dt
	if b.top_up_t > 0.0:
		return false
	b.top_up_t = TOP_UP_EVERY
	var here: = s.global_position
	var to: Vector3 = b.order_at
	var best = null
	var best_d: = AT_HAND
	for c in b.game.crates:
		if not is_instance_valid(c) or not c.on_ground() or c.cosmetic\
		or (c.team != s.team and not c.has_meta(&"royale_open")):
			continue
		var p: Vector3 = c.global_position
		var d: = Vector2(p.x - here.x, p.z - here.z).length()
		if d < best_d and Vector2(p.x - to.x, p.z - to.z).length() < SENT_R\
		and absf(p.y - here.y) < STOREY:
			best_d = d
			best = c
	for v in b.game.vehicles:
		if not is_instance_valid(v) or v.team != s.team or v.dead or v.ammo == null\
		or not v.ammo.can_issue():
			continue
		var p: Vector3 = v.ammo.door_point()
		var d: = Vector2(p.x - here.x, p.z - here.z).length()
		if d < best_d and Vector2(p.x - to.x, p.z - to.z).length() < SENT_R:
			best_d = d
			best = v.ammo
	if best == null:
		return false
	b._drop_direct(false)
	return b.top_up_at(best)







static func rockets_short(s: Soldier) -> bool:
	return (Soldier.rocket_box_on and s.cls.rockets > 0 and s.rockets < s.cls.rockets)\
	or s.drones_short()




static func top_up(b) -> bool:
	if not on:
		return false
	b.top_up_t -= b.think_dt
	if b.top_up_t > 0.0:
		return false
	b.top_up_t = TOP_UP_EVERY
	var src = at_hand(b)
	if src == null:
		return false
	return b.top_up_at(src)
