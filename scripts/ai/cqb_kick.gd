class_name CqbKick
extends RefCounted






































static var on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--oldcqbkick")
static var bang_on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--oldcqbkick")\
and not UserArgs.args.has("--oldcqbbang")
const META: = &"cqb_kick"


const FRONT: = 1.0
const THROUGH: = 1.3

const ON_FRONT: = 0.5
const FRONT_WAIT: = 4.0

const FILE_NEAR: = 3.2

const GIVE_UP: = 10.0
const PHASE_FRONT: = 0
const PHASE_KICK: = 1
const PHASE_OPEN: = 2
const PHASE_GAVE_UP: = 3
static var log_on: = UserArgs.args.has("--cqbkicklog")
static var stats: = {"breachers": 0, "kicked_open": 0, "opened_else": 0, "gave_up": 0, "posted": 0, "posted_at_once": 0, 
	"no_post": 0, "partner": 0, "partner_none": 0, "partner_no_arc": 0, "lone": 0}
const CQB_HOME: = preload("res://scripts/ai/cqb_home.gd")




const POST_IN: = 2.6
const POST_WAIT: = 2.0

const KICKER_IN: = Vector2(2.2, 3.0)
const KICKER_SIDE: = 0.5





const PARTNER_R: = 2.6
const PARTNER_DELAY: = 0.2
const PARTNER_WAIT: = 2.0
const PARTNER_IN: = Vector2(1.8, 3.2)
const PARTNER_MAX_DEG: = 55.0
const PARTNER_APART: = 1.0






static var storm_on: bool = not UserArgs.args.has("--nocqbhome") and not UserArgs.args.has("--oldcqbkick")\
and not UserArgs.args.has("--oldcqbbang") and not UserArgs.args.has("--oldcqbstorm")
const PARTNER_LOOK: = 0.6





static var team_on: bool = on and not UserArgs.args.has("--oldcqbkickteam")
const TEAM_N: = 3
const TEAM_WAIT: = 5.0

const CQB_DIALS: = preload("res://scripts/ai/cqb_dials.gd")

const ROOM_PAD: = 0.35
const MIN_IN: = 1.2


const DEEP_MIN: = 1.4


static func _now() -> float:
	return float(SimClock.ms()) * 0.001



static func _door(sq: Squad):
	if sq.breach_at == Vector3.INF or sq.game == null:
		return null
	var ar: Arena = sq.game.get("arena")
	if ar == null:
		return null
	var vd = preload("res://scripts/world/village_doors.gd").of(ar)
	if vd == null:
		return null
	var at: Vector3 = sq.breach_at
	for d in vd.near(at):
		var dc: Vector3 = d.centre
		if bool(d.shown) and Vector2(dc.x - at.x, dc.z - at.z).length() <= 1.6:
			return d
	return null



static func tick(sq: Squad, live: Array) -> void :
	if not on or sq == null or sq.block_clear != null:
		return
	var st: Dictionary = sq.get_meta(META, {})
	var b: = int(sq.breach)
	if b != Squad.Breach.STACK and b != Squad.Breach.PEEK and b != Squad.Breach.FRAG:
		if not st.is_empty():
			_let_go(st)
			sq.remove_meta(META)
		return
	var d = _door(sq)
	var now: = _now()
	if log_on and st.is_empty() and now > float(sq.get_meta(&"cqb_kick_log", 0.0)):
		sq.set_meta(&"cqb_kick_log", now + 1.0)
		var nn: = 0
		for mv in live:
			if (mv.body.global_position as Vector3).distance_to(sq.breach_at) < FILE_NEAR:
				nn += 1
		print("[cqbkick] %s stage %d door %s shut %s near %d of %d breach_at %s" % [sq.name, b, "yes" if d != null else "NO", 
			str(d.shut) if d != null else "-", nn, live.size(), str(sq.breach_at.snapped(Vector3.ONE * 0.1))])
	if st.is_empty():
		if d == null or not bool(d.shut):
			return
		var front: Vector3 = (d.centre as Vector3) + (d.normal as Vector3) * FRONT
		var near: = 0
		var best: SoldierBrain = null
		var best_d: = INF
		for mv in live:
			var m: SoldierBrain = mv
			if m == null or m.body == null or m.body.dead or m.body.downed or m.direct_on:
				continue
			var p: Vector3 = m.body.global_position
			if p.distance_to(sq.breach_at) < FILE_NEAR:
				near += 1
			var dd: = p.distance_to(front)
			if dd < best_d:
				best_d = dd
				best = m

		var need: int = mini(2, live.size())

		if team_on and near >= need and near < mini(CQB_DIALS.team_n, live.size()):


			var w: Array = sq.get_meta(&"cqb_kick_team_t", []) as Array
			if w.size() != 2 or (w[1] as Vector3).distance_to(sq.breach_at) > 1.0 or now - float(w[0]) > maxf(CQB_DIALS.team_wait * 4.0, 1.0):
				sq.set_meta(&"cqb_kick_team_t", [now, sq.breach_at])
				return
			if now - float(w[0]) < CQB_DIALS.team_wait:
				return
		if near < need or best == null:
			return
		if sq.has_meta(&"cqb_kick_team_t"):
			sq.remove_meta(&"cqb_kick_team_t")
		st = {"door": d, "man": best, "phase": PHASE_FRONT, "t": now}
		best.cqb_kick_to = Vector3(front.x, best.body.global_position.y, front.z)
		stats["breachers"] = int(stats["breachers"]) + 1
	var ph: int = int(st.phase)
	if ph == PHASE_OPEN:
		_post(sq, st, now)
		_partner(sq, st, now, live)
		return
	if ph > PHASE_OPEN:
		return

	if not is_instance_valid(st.man):
		_give_up(sq, st)
		return
	var man: SoldierBrain = st.man
	if man.body == null or man.body.dead or man.body.downed:
		_give_up(sq, st)
		return
	var door = st.door
	var open: bool = d == null or d != door or not bool(door.shut)
	if open:
		_opened(sq, st, now, ph == PHASE_KICK)
		return
	if ph == PHASE_FRONT:
		var front2: Vector3 = (door.centre as Vector3) + (door.normal as Vector3) * FRONT
		var here: Vector3 = man.body.global_position
		if Vector2(here.x - front2.x, here.z - front2.z).length() <= ON_FRONT or now - float(st.t) > FRONT_WAIT:
			var through: Vector3 = (door.centre as Vector3) - (door.normal as Vector3) * THROUGH
			man.cqb_kick_to = Vector3(through.x, here.y, through.z)
			st.phase = PHASE_KICK
	if now - float(st.t) > GIVE_UP:
		_give_up(sq, st)
		return


	sq._breach_since = maxf(sq._breach_since, now - 1.0)
	sq._team_up_t = -1.0
	sq.set_meta(META, st)



static func _opened(sq: Squad, st: Dictionary, now: float, kicked: bool) -> void :
	if is_instance_valid(st.get("man")):
		var man: SoldierBrain = st.man
		man.cqb_kick_to = Vector3.INF
	st.phase = PHASE_OPEN
	st.open_t = now
	st.post_due = kicked
	var k: = "kicked_open" if kicked else "opened_else"
	stats[k] = int(stats[k]) + 1
	sq.set_meta(META, st)





static func kick_done(s: Soldier, d, face: Vector3) -> void :
	if not on or not is_instance_valid(s) or s.brain == null:
		return
	var br: SoldierBrain = s.brain
	var sq: Squad = br.squad
	if sq != null and is_instance_valid(sq) and sq.has_meta(META):
		var st: Dictionary = sq.get_meta(META)
		if is_instance_valid(st.get("man")) and st.man == br:
			if not bang_on:
				return
			var now: = _now()
			if int(st.phase) == PHASE_KICK and (d == null or not bool(d.shut)):
				_opened(sq, st, now, true)
			if int(st.phase) == PHASE_OPEN and bool(st.get("post_due", false)):
				st.kick_end_t = now
				if _post(sq, st, now, true):
					stats["posted_at_once"] = int(stats["posted_at_once"]) + 1
			return
	lone_throw(s, d, face)




static func _post(sq: Squad, st: Dictionary, now: float, kick_end: = false) -> bool:
	if not bool(st.get("post_due", false)):
		return false
	if now - float(st.get("open_t", now)) > POST_WAIT or not is_instance_valid(st.man)\
	or (sq._frag_out and not bang_on):
		st.post_due = false
		stats["no_post"] = int(stats["no_post"]) + 1
		if bang_on and not st.has("partner_t"):
			st.partner_t = now
		sq.set_meta(META, st)
		return false
	var man: SoldierBrain = st.man
	var s: Soldier = man.body




	if bang_on and not UserArgs.args.has("--olddoorbowl") and s != null and (s.dead or s.downed):
		st.post_due = false
		stats["no_post"] = int(stats["no_post"]) + 1
		if not st.has("partner_t"):
			st.partner_t = now
		sq.set_meta(META, st)
		return false
	if s == null or s.dead or s.downed or (s.dk_act != null and not kick_end) or s.throwing:
		return false
	if s.nades_all() <= 0:
		st.post_due = false
		stats["no_post"] = int(stats["no_post"]) + 1

		if bang_on and not st.has("partner_t"):
			st.partner_t = now
		sq.set_meta(META, st)
		return false
	var door = st.door
	var dc: Vector3 = door.centre
	var dn: Vector3 = door.normal
	var at: Vector3 = dc - dn * POST_IN
	if bang_on:
		var along: = Vector3( - dn.z, 0.0, dn.x)
		var pick: Vector3 = _in_room(sq, door, dc - dn * randf_range(KICKER_IN.x, KICKER_IN.y) + along * randf_range( - KICKER_SIDE, KICKER_SIDE))

		at = _in_room(sq, door, dc - dn * POST_IN)
		for c: Vector3 in [pick, at, _in_room(sq, door, dc - dn * 1.8)]:
			if (dc - c).dot(dn) >= DEEP_MIN and _clear_to(s, Vector3(c.x, dc.y, c.z)):
				at = c
				break
	at.y = dc.y
	var had: int = s.nades_all()
	if bang_on:

		s.halt()
		_clean_hand(s)
	s.cqb_door_throw = true
	if not s.start_throw(at):
		s.cqb_door_throw = false
		return false
	_books(sq, man, had, now)
	st.post_due = false
	st.kick_aim = at
	if bang_on and not st.has("partner_t"):
		st.partner_t = now + PARTNER_DELAY
	stats["posted"] = int(stats["posted"]) + 1
	if log_on:
		var here: Vector3 = s.global_position
		print("[cqbkick] %s posts: %.2f m out of the leaf, %.2f s after his kick ended, aimed %.1f m in" % [sq.name, 
			(here - dc).dot(dn), now - float(st.get("kick_end_t", now)), (dc - at).dot(dn)])
	sq.set_meta(META, st)
	return true



static func _partner(sq: Squad, st: Dictionary, now: float, live: Array) -> void :
	if not bang_on or not st.has("partner_t") or bool(st.get("partner_done", false)):
		return
	if now < float(st.partner_t):
		return
	if now - float(st.partner_t) > PARTNER_WAIT:
		st.partner_done = true
		stats["partner_none"] = int(stats["partner_none"]) + 1
		sq.set_meta(META, st)
		return
	var door = st.door
	var dc: Vector3 = door.centre
	var dn: Vector3 = door.normal
	var front: Vector3 = dc + dn * 0.8
	var kicker = st.get("man")
	var best: SoldierBrain = null
	var best_d: = PARTNER_R
	for mv in live:
		var m: SoldierBrain = mv
		if m == null or m.body == null or m.direct_on:
			continue
		if is_instance_valid(kicker) and m == kicker:
			continue
		var b: Soldier = m.body
		if b.dead or b.downed or b.throwing or b.dk_act != null or b.nades_all() <= 0:
			continue
		var p: Vector3 = b.global_position

		if (p - dc).dot(dn) < 0.1:
			continue
		var dd: = Vector2(p.x - front.x, p.z - front.z).length()
		if dd < best_d:
			best_d = dd
			best = m
	if best == null:

		if storm_on and now - float(st.partner_t) > CQB_DIALS.partner_look:
			st.partner_done = true
			stats["partner_none"] = int(stats["partner_none"]) + 1
			sq.set_meta(META, st)
		return
	var s: Soldier = best.body
	var here: Vector3 = s.global_position
	var into_dir: = Vector3( - dn.x, 0.0, - dn.z).normalized()
	var to: = Vector3(dc.x - here.x, 0.0, dc.z - here.z)
	to = to.normalized() if to.length() > 0.2 else into_dir
	var ang: = to.signed_angle_to(into_dir, Vector3.UP)
	var lim: = deg_to_rad(PARTNER_MAX_DEG)
	if absf(ang) > lim:
		to = into_dir.rotated(Vector3.UP, - signf(ang) * lim)
	var depth: = randf_range(PARTNER_IN.x, PARTNER_IN.y)
	var ka: Vector3 = st.get("kick_aim", Vector3.INF)


	var at: = Vector3.INF
	var ang0: = to.signed_angle_to(into_dir, Vector3.UP)
	for k: float in [1.0, 0.7, 0.4]:
		var dir: Vector3 = to.rotated(Vector3.UP, ang0 * (1.0 - k))
		for dd: float in [depth, 3.0, 2.4]:
			var c: Vector3 = _in_room(sq, door, dc + dir * dd)
			c.y = dc.y
			if ka.x < INF and Vector2(c.x - ka.x, c.z - ka.z).length() < PARTNER_APART:
				continue

			if (dc - c).dot(dn) < DEEP_MIN:
				continue
			if _clear_to(s, c):
				at = c
				break
		if at.x < INF:
			break
	if at.x == INF:
		st.partner_done = true
		stats["partner_no_arc"] = int(stats.get("partner_no_arc", 0)) + 1
		if log_on:
			print("[cqbkick] %s partner: no clear arc from beside the door, %.2f m from its front" % [sq.name, best_d])
		sq.set_meta(META, st)
		return
	var had: int = s.nades_all()
	s.halt()
	_clean_hand(s)
	s.cqb_door_throw = true
	if not s.start_throw(at):
		s.cqb_door_throw = false
		return
	_books(sq, best, had, now)
	st.partner_done = true
	stats["partner"] = int(stats["partner"]) + 1
	if log_on:
		var aim_dir: = Vector3(at.x - dc.x, 0.0, at.z - dc.z).normalized()
		print("[cqbkick] %s partner throws: %.2f m from the door's front, aimed %.1f m in at %.0f deg off straight in" % [
			sq.name, best_d, (dc - at).dot(dn), rad_to_deg(absf(aim_dir.signed_angle_to(into_dir, Vector3.UP)))])
	sq.set_meta(META, st)





static func _clear_to(s: Soldier, at: Vector3) -> bool:
	var space: = s.get_world_3d().direct_space_state
	var feet: Vector3 = s.global_position
	var fwd: = Vector3(at.x - feet.x, 0.0, at.z - feet.z)
	if fwd.length() < 0.3:
		return false
	fwd = fwd.normalized()
	return Grenade.best_arc(space, feet + low_hand(fwd), at) != Vector3.ZERO





const LOW_HAND: = Vector3(0.33, 0.24, 0.04)



static func low_hand(dir: Vector3) -> Vector3:
	return Vector3.UP * LOW_HAND.y + dir * LOW_HAND.z + Vector3.UP.cross(dir) * LOW_HAND.x





static func _clean_hand(s: Soldier) -> void :
	s.throw_through = null
	s.throw_hatch = null
	s.toss_style = Soldier.TossStyle.NONE
	s.toss_frame = Vector3.ZERO



static func _books(sq: Squad, man: SoldierBrain, had: int, now: float) -> void :
	sq._frag_out = true
	sq._frag_t = now
	if sq._frag_first_t <= 0.0:
		sq._frag_first_t = now
	sq._frags_thrown += 1
	sq._frag_bys.append([man, had])




static func _in_room(sq: Squad, door, at: Vector3) -> Vector3:
	var dc: Vector3 = door.centre
	var dn: Vector3 = door.normal
	var probe: Vector3 = dc - dn * 0.6
	var b: BuildingGen.Building = CQB_HOME.building_of(sq.game, probe, 0.5)
	if b == null:
		return at
	var room: BuildingGen.Room = null
	for r: BuildingGen.Room in b.rooms:
		if r.contains(probe):
			room = r
			break
	if room == null:
		return at
	var inner: Rect2 = room.rect.grow( - ROOM_PAD)
	var dir: = Vector3(at.x - dc.x, 0.0, at.z - dc.z)
	var far: = dir.length()
	if far < 0.01:
		return at
	dir /= far
	var k: = far
	while k > MIN_IN and not inner.has_point(Vector2(dc.x + dir.x * k, dc.z + dir.z * k)):
		k -= 0.2
	return Vector3(dc.x + dir.x * k, at.y, dc.z + dir.z * k)




static func bang_done(sq: Squad) -> bool:
	if not storm_on or sq == null or not sq.has_meta(META):
		return false
	var st: Dictionary = sq.get_meta(META)
	if int(st.get("phase", -1)) != PHASE_OPEN or bool(st.get("post_due", false)) or not st.has("partner_t"):
		return false

	if sq._frags_thrown <= 0 and not sq._frag_out:
		return false
	return bool(st.get("partner_done", false))







static func bang_pending(sq: Squad) -> bool:
	if not storm_on or sq == null or not sq.has_meta(META):
		return false
	var st: Dictionary = sq.get_meta(META)
	if int(st.get("phase", -1)) != PHASE_OPEN:
		return false
	return bool(st.get("post_due", false)) or not bool(st.get("partner_done", false)) or sq._frag_out



static func post_pending(sq: Squad) -> bool:
	if not on or sq == null or not sq.has_meta(META):
		return false
	var st: Dictionary = sq.get_meta(META)
	return bool(st.get("post_due", false))




static func feet_held(s: Soldier) -> bool:
	if not bang_on or not s.throwing or s.throw_clip == null or s.throw_clip.key != "door" or Net.puppet():
		return false
	s._planar_velocity = Vector3.ZERO
	s.velocity = Vector3.ZERO
	return true






static func lone_throw(s: Soldier, d, face: Vector3) -> void :
	if not on or not is_instance_valid(s) or s.dead or s.downed or s.throwing or s.brain == null or d == null:
		return
	var br: SoldierBrain = s.brain
	var sq: Squad = br.squad
	if sq != null and is_instance_valid(sq) and sq.has_meta(META):
		var st: Dictionary = sq.get_meta(META)
		if is_instance_valid(st.get("man")) and st.man == br:
			return
	if s.nades_all() <= 0:
		return
	var f: = Vector3(face.x, 0.0, face.z)
	if f.length_squared() < 0.0001:
		return
	f = f.normalized()
	var into: Vector3 = (d.centre as Vector3) + f * POST_IN
	into.y = (d.centre as Vector3).y
	var b: BuildingGen.Building = CQB_HOME.building_of(s.game, into, 0.5)
	if b == null or not _held(br, b):
		return
	s.halt()
	_clean_hand(s)
	s.cqb_door_throw = true
	if not s.start_throw(into):
		s.cqb_door_throw = false
		return
	stats["lone"] = int(stats["lone"]) + 1



static func _held(br: SoldierBrain, b: BuildingGen.Building) -> bool:
	for k in br.contacts:
		var c: SoldierBrain.Contact = br.contacts[k]
		if c == null or c.enemy == null or not is_instance_valid(c.enemy) or c.enemy.dead:
			continue
		if c.confidence(br._now()) > 0.12 and b.contains(c.last_pos, 0.3):
			return true
	var sq: Squad = br.squad
	if sq != null and is_instance_valid(sq):
		for id in sq.known:
			var kp = sq.known[id]
			if kp is Dictionary and kp.has("pos") and b.contains(kp.pos as Vector3, 0.3):
				return true
	return false


static func _give_up(sq: Squad, st: Dictionary) -> void :
	_let_go(st)
	st.phase = PHASE_GAVE_UP
	stats["gave_up"] = int(stats["gave_up"]) + 1
	sq.set_meta(META, st)


static func _let_go(st: Dictionary) -> void :
	if not is_instance_valid(st.get("man")):
		return
	var man: SoldierBrain = st.man
	man.cqb_kick_to = Vector3.INF
