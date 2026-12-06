class_name ReconStealth
extends RefCounted





































const HIDE_SPOT: = 7.0
const OPEN_SPOT: = 32.0


const MOVE_SPOT: = 40.0

const SHOT_SPOT: = 45.0


const REVEAL: = 6.0
const SETTLE: = 1.5

const SUPPRESSED: = 0.55

const DEFEND: = 14.0



static func on(s) -> bool:
	if s == null or not is_instance_valid(s):
		return false
	var t = s.get("recon_team")
	return t != null and is_instance_valid(t) and bool(t.get("stealth"))





static func tick(b) -> bool:
	var s: Soldier = b.body

	var rt = s.recon_team
	if rt != null and is_instance_valid(rt) and rt.sniper == s:
		rt.think(b)


	var w: = watch_of(s)
	if w != Vector3.ZERO and not s.is_moving() and not b.target_visible():


		s.face(w, true)
	if not on(s):
		if s.spot_r != SoldierBrain.AMBUSH_SPOT:
			s.spot_r = SoldierBrain.AMBUSH_SPOT
		return false
	var t = s.recon_team
	var now: float = b._now()
	var id: = s.get_instance_id()
	var found_until: float = float(t.found_until.get(id, -1000000000.0))
	var quiet_since: float = float(t.quiet_since.get(id, -1000000000.0))

	if s.gave_away:
		s.gave_away = false
		found_until = now + REVEAL
	if now - s.seen_t <= 1.0:
		found_until = maxf(found_until, now + REVEAL * 0.5)
	var quiet: bool = now >= found_until and s.suppression <= SUPPRESSED\
	and not s.downed and not s.stowed() and s.carrier == null
	if not quiet:
		quiet_since = now
		s.concealed = false
	elif not s.concealed and now - quiet_since >= SETTLE:
		s.concealed = true
	var moving: = s.is_moving()
	var hide: = hiding_ground(b)
	if hide and not moving:
		s.spot_r = HIDE_SPOT
	elif moving and not hide:
		s.spot_r = MOVE_SPOT
	else:
		s.spot_r = OPEN_SPOT if not hide else HIDE_SPOT * 1.6
	t.found_until[id] = found_until
	t.quiet_since[id] = quiet_since
	return true




static func watch_of(s) -> Vector3:
	var t = s.recon_team
	if t == null or not is_instance_valid(t) or bool(t.scoped):
		return Vector3.ZERO
	return t.watch






static func hiding_ground(b) -> bool:
	var s: Soldier = b.body
	if b.below or s.on_hull or s.carrier != null:
		return false
	var at: = s.global_position
	var cp = b.cp
	if cp != null and b.state in SoldierBrain.HOLD_STATES\
	and Vector2(at.x - cp.position.x, at.z - cp.position.z).length_squared() < 2.25:
		return true
	var g = b.game
	if g == null:
		return false
	var tr = g.get("trench")
	if tr != null and at.y < -0.5 and tr.contains_point(at):
		return true
	var ar = g.get("arena")
	if ar == null:
		return false
	if ar.building_at(at, 0.2) != null:
		return true
	if ar.growth == null:
		return false
	for tree in ar.growth.trees_near(at, SoldierBrain.TREE_HIDE_REACH):
		if float(tree.d) < float(tree.crown) * 1.25 and SoldierBrain.hides(tree.id):
			return true
	return false



static func enemy_within(s: Soldier, r: float) -> bool:
	var g = s.game
	if g == null or not g.has_method("enemies_near_into"):
		return false

	var at: = s.global_position
	var r2: = r * r
	var near: Array = g.enemies_near_into(s.team, at, r, [])
	for e in near:
		if is_instance_valid(e) and not e.dead and not e.downed and not e.surrendered\
		and not e.stowed() and e.global_position.distance_squared_to(at) <= r2:
			return true
	return false




static func quiet_shot(s: Soldier) -> bool:
	return on(s) and not enemy_within(s, SHOT_SPOT)




static func holds(s: Soldier, at: Vector3) -> bool:
	if not on(s):
		return false
	if s.recon_round:
		return false
	var b = s.brain
	if b != null and is_instance_valid(b):
		var m = b.attack_man
		if m != null and is_instance_valid(m) and not m.dead\
		and m.global_position.distance_to(at) < 4.0:
			return false
	return not ( not s.concealed and enemy_within(s, DEFEND))




static func skips(b, e: Soldier, d: float) -> bool:
	if not on(b.body):
		return false
	if b.attack_man != null and e == b.attack_man:
		return false
	return not ( not b.body.concealed and d < DEFEND)
