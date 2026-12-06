class_name FirstBattleStage
extends RefCounted










const FENCE_NEAR: = 24.0
const FENCE_FAR: = 52.0
const FENCE_BEST: = 36.0

const PICKET_FROM: = 0.42
const PICKET_TO: = 0.74
const PICKET_MIN: = 110.0
const PICKET_LATERAL: = 36.0


const HOUSE_PAD: = 7.0

const BASE_CLEAR: = 26.0

const FOB_NEAR: = 28.0
const FOB_FAR: = 78.0

const POST_NEAR: = 34.0
const POST_FAR: = 70.0

const TRENCH_OUT: = 22.0
const TRENCH_LEN: = 26.0






const ATTACK_FROM: = 130.0
const ATTACK_FAR: = 250.0
const ATTACK_STEP: = 10.0
const UNSEEN_MAN: = 100.0
const UNSEEN_HULL: = 145.0





const WAY_FROM: = 40.0
const WAY_PAD: = 20.0
const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")


static func _flat(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z)


static func _dir(a: Vector3, b: Vector3) -> Vector3:
	var d: = _flat(b) - _flat(a)
	return d.normalized() if d.length_squared() > 0.01 else Vector3.FORWARD


static func _usable(p) -> bool:
	if p == null:
		return false
	if bool(p.hall) or bool(p.upper) or bool(p.window) or bool(p.roofed) or p.carrier != null:
		return false
	return true



static func _off_bases(game: Node, at: Vector3, r: float) -> bool:
	var net = game.get("supply")
	if net == null:
		return true
	for list in [net.fobs, net.posts]:
		for f in list:
			if is_instance_valid(f) and _flat(f.global_position).distance_to(_flat(at)) < r:
				return false
	for fa in net.facilities:
		if is_instance_valid(fa) and _flat(fa.global_position).distance_to(_flat(at)) < r * 0.6:
			return false
	return true


static func _off_houses(game: Node, at: Vector3, pad: float) -> bool:
	var a = game.get("arena")
	return a == null or a.building_at(at, pad) == null



static func _inside(game: Node, at: Vector3, m: float) -> Vector3:
	var a = game.get("arena")
	var h: float = float(a.half) - m if a != null else 1000000000.0
	return Vector3(clampf(at.x, - h, h), 0.0, clampf(at.z, - h, h))




static func fence(game: Node, from: Vector3, toward: Vector3) -> Vector3:
	var dir: = _dir(from, toward)
	var best = null
	var best_s: = - INF
	var cs = game.get("cover")
	if cs != null:
		for p in cs.points:
			if not _usable(p) or int(p.kind) == CoverPoint.Kind.TRENCH:
				continue
			var off: Vector3 = _flat(p.position) - _flat(from)
			var d: = off.length()
			if d < FENCE_NEAR or d > FENCE_FAR:
				continue
			if not _off_bases(game, p.position, BASE_CLEAR):
				continue
			var a: = off.normalized().dot(dir)
			if a < 0.35:
				continue
			var s: = a * 2.0 - absf(d - FENCE_BEST) / 18.0 + (0.7 if int(p.kind) == CoverPoint.Kind.LOW else 0.25)

			s += - (p.normal as Vector3).dot(dir) * 0.8
			if not _off_houses(game, p.position, 2.0):
				s -= 3.0
			if s > best_s:
				best_s = s
				best = p
	if best != null:
		return _flat(best.position)
	return _inside(game, _flat(from) + dir * FENCE_BEST, 20.0)





const PICKET_OFF_TRENCH: = 6.0
static func picket_post(game: Node, from: Vector3, point: Vector3) -> Vector3:
	var dir: = _dir(from, point)
	var run: = _flat(point).distance_to(_flat(from))
	var lo: = maxf(run * PICKET_FROM, PICKET_MIN)
	var hi: = maxf(run * PICKET_TO, lo + 20.0)
	var best = null
	var best_s: = - INF
	var cs = game.get("cover")
	if cs != null:
		var tr = game.get("trench")
		for p in cs.points:
			if not _usable(p) or int(p.kind) == CoverPoint.Kind.TRENCH:
				continue
			if tr != null and is_instance_valid(tr) and tr.near_dug(p.position, PICKET_OFF_TRENCH):
				continue
			var off: Vector3 = _flat(p.position) - _flat(from)
			var along: = off.dot(dir)
			if along < lo or along > hi:
				continue
			var lateral: = absf(off.dot(Vector3( - dir.z, 0.0, dir.x)))
			if lateral > PICKET_LATERAL:
				continue
			if not _off_houses(game, p.position, HOUSE_PAD) or not _off_bases(game, p.position, BASE_CLEAR):
				continue

			var s: = (p.normal as Vector3).dot(dir) * 1.2 - lateral / 40.0
			s += 0.5 if int(p.kind) == CoverPoint.Kind.LOW else 0.1
			s -= absf(along - (lo + hi) * 0.5) / 120.0
			if s > best_s:
				best_s = s
				best = p
	if best != null:
		return _flat(best.position)
	return _inside(game, _flat(from) + dir * ((lo + hi) * 0.5), 20.0)



static func fob_site(game: Node, team: int, near: Vector3, home: Vector3) -> Vector3:
	var net = game.get("supply")
	var back: = _dir(near, home)
	var best: = Vector3.INF
	var best_s: = INF
	for ring in [FOB_NEAR, (FOB_NEAR + FOB_FAR) * 0.5, FOB_FAR]:
		for k in 13:
			var ang: = deg_to_rad(-90.0 + 15.0 * float(k))
			var d: = back.rotated(Vector3.UP, ang)
			var at: = _inside(game, _flat(near) + d * float(ring), 24.0)
			if net != null and net.has_method("placement_error") and String(net.placement_error(at, team)) != "":
				continue
			var s: = float(ring) + absf(rad_to_deg(ang)) * 0.4
			if s < best_s:
				best_s = s
				best = at
		if best != Vector3.INF:
			return best
	return _inside(game, _flat(near) + back * FOB_NEAR, 24.0)



static func post_site(game: Node, team: int, fob: Vector3, enemy: Vector3) -> Vector3:
	var net = game.get("supply")
	var fwd: = _dir(fob, enemy)
	for ring in [POST_NEAR, (POST_NEAR + POST_FAR) * 0.5, POST_FAR]:
		for k in [0, 1, -1, 2, -2, 3, -3]:
			var d: = fwd.rotated(Vector3.UP, deg_to_rad(14.0 * float(k)))
			var at: = _inside(game, _flat(fob) + d * float(ring), 24.0)
			if net != null and net.has_method("outpost_error") and String(net.outpost_error(at, team)) != "":
				continue
			return at
	return _inside(game, _flat(fob) + fwd * POST_NEAR, 24.0)



static func trench_line(game: Node, fob: Vector3, enemy: Vector3) -> Array:
	var fwd: = _dir(fob, enemy)
	var across: = Vector3( - fwd.z, 0.0, fwd.x)
	var mid: = _flat(fob) + fwd * TRENCH_OUT
	return [_inside(game, mid - across * TRENCH_LEN * 0.5, 16.0), _inside(game, mid + across * TRENCH_LEN * 0.5, 16.0)]







static func attack_from(game: Node, target: Vector3, enemy: Vector3, team: int) -> Vector3:
	var fwd: = _dir(target, enemy)
	var eyes: = _eyes(game, team)
	var best: = Vector3.INF
	var best_s: = INF
	way_seen_to = -1.0
	for k in [0, 15, -15, 30, -30, 45, -45, 60, -60]:
		var d: = fwd.rotated(Vector3.UP, deg_to_rad(float(k)))

		var seen_to: = 0.0
		var at: = Vector3.INF
		var far: = Vector3.INF
		var r: = WAY_FROM
		while r <= ATTACK_FAR:
			var raw: = _flat(target) + d * r
			var p: = _inside(game, raw, 26.0)
			if p.distance_to(raw) > 1.0:
				break
			if _in_eyes(eyes, p):
				seen_to = r
				at = Vector3.INF
			elif r >= ATTACK_FROM and _off_houses(game, p, 6.0):
				far = p
				if at == Vector3.INF and r >= seen_to + WAY_PAD and unseen(game, team, p):
					at = p
			r += ATTACK_STEP
		var hidden: = at != Vector3.INF
		if not hidden:
			at = far
		if at == Vector3.INF:
			continue
		var blocked: = 0
		for i in 12:
			var p: = _flat(target).lerp(at, (float(i) + 0.5) / 12.0)
			if not _off_houses(game, p, 9.0):
				blocked += 1
		var s: = float(blocked) * 10.0 + absf(float(k)) / 15.0 + seen_to / 10.0\
		+ (_flat(target).distance_to(at) - ATTACK_FROM) / 25.0
		if not hidden:
			s += 1000.0
		if s < best_s:
			best_s = s
			best = at
			way_seen_to = seen_to
	if best == Vector3.INF:
		best = _inside(game, _flat(target) + fwd * ATTACK_FROM, 26.0)
	return _free(game, best)



static var way_seen_to: = -1.0




static func _reach(s) -> float:
	if s == null or not is_instance_valid(s) or s.get("cls") == null:
		return 0.0
	var roof: = 1.0
	if s.brain != null:
		roof = maxf(float(s.brain.get("roof_k")), 1.0)
	return float(s.cls.sight_range) * TRENCH_REST.reach_k(s) * roof



static func _eyes(game: Node, team: int) -> Array:
	var out: Array = []
	for s in game.soldiers:
		if not is_instance_valid(s) or int(s.team) != team or s.dead or s.downed:
			continue
		out.append([_flat(s.global_position), _reach(s)])
	return out


static func _in_eyes(eyes: Array, p: Vector3) -> bool:
	for e: Array in eyes:
		if (e[0] as Vector3).distance_to(p) < float(e[1]):
			return true
	return false





static func unseen(game: Node, team: int, at: Vector3) -> bool:
	var p: = _flat(at)
	for s in game.soldiers:
		if not is_instance_valid(s) or int(s.team) != team or s.dead:
			continue
		var r: = maxf(UNSEEN_MAN, _reach(s) * 1.1)
		if _flat(s.global_position).distance_to(p) < r:
			return false
	for v in game.vehicles:
		if not is_instance_valid(v) or int(v.team) != team:
			continue
		if _flat(v.global_position).distance_to(p) < UNSEEN_HULL:
			return false
	return true


static func _free(game: Node, at: Vector3) -> Vector3:
	if game.has_method("_free_spot"):
		var p: Vector3 = game.call("_free_spot", at)
		return Vector3(p.x, 0.0, p.z)
	return at






static func picket(game: Node, team: int, at: Vector3, tool: int) -> Array:
	var out: Array = []
	var sq = game.spawn_squad_card(team, _free(game, at), tool)
	if sq != null:
		SandboxGoals.hold_squad(sq)
		out.append(sq)
	return out




static func attack(game: Node, team: int, from: Vector3, target: Vector3, tools: Array) -> Array:
	var out: Array = []
	var k: = 0
	var across: = Vector3( - _dir(from, target).z, 0.0, _dir(from, target).x)
	for t in tools:
		var at: = _free(game, _flat(from) + across * (10.0 * float(k) - 5.0 * float(tools.size() - 1)))
		var sq = game.spawn_squad_card(team, at, int(t))
		k += 1
		if sq == null:
			continue
		send(sq, target)
		out.append(sq)
	return out




static func withdraw(sq, at: Vector3) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	var p: = _flat(at)
	if sq.field_order != null and is_instance_valid(sq.field_order):
		sq.field_order.let_squad_go()
	sq.waypoints.clear()
	sq.objective = p
	sq.cmd = Squad.Cmd.WITHDRAW
	sq.cmd_at = p



static func send(sq, target: Vector3) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	var at: = _flat(target)
	if sq.field_order != null and is_instance_valid(sq.field_order):
		sq.field_order.let_squad_go()
	sq.waypoints.clear()
	sq.objective = at
	sq.cmd = Squad.Cmd.ASSAULT
	sq.cmd_at = at













const TRENCH_MAX: = 150.0
const TRENCH_AHEAD: = 20.0
const TRENCH_MIN_SLOTS: = 6
const TRENCH_GROUP: = 16.0


const HOUSE_MIN_AREA: = 40.0
const HOUSE_MAX_AREA: = 200.0
const HOUSE_NEAR: = 45.0
const HOUSE_FAR: = 150.0







const TANK_ASIDE: = [34.0, 40.0, 28.0, 46.0]
const TANK_LINE_PAD: = 9.0
const TANK_SHORT: = 24.0


const TANK_ROUND: = [0.0, 8.0, -8.0, 16.0]
const TANK_T_NEAR: = 76.0
const TANK_T_FAR: = 112.0
const TANK_T_BEST: = 84.0




const MAP_TRENCH_NEAR: = 50.0
const MAP_TRENCH_FAR: = 82.0
const LAY_OUT: = [66.0, 70.0, 62.0, 74.0, 58.0]
const LAY_TURN: = [0.0, 10.0, -10.0, 20.0, -20.0]
const LAY_LEN: = 26.0
const MEN_BEHIND: = 30.0


const HOUSE_FROM: = 110.0
const HOUSE_OPEN: = 84.0

const MRAP_BEHIND: = 32.0
const DIRECT_STANCE: = preload("res://scripts/ai/direct_stance.gd")





static func trench_piece(game: Node, from: Vector3, toward: Vector3) -> Dictionary:
	var cs = game.get("cover")
	if cs == null:
		return {}
	var dir: = _dir(from, toward)
	var pts: Array = []
	for p in cs.points:
		if p == null or int(p.kind) != CoverPoint.Kind.TRENCH or p.carrier != null:
			continue
		var q: = _flat(p.position)
		var off: Vector3 = q - _flat(from)
		if off.length() > TRENCH_MAX or off.dot(dir) < TRENCH_AHEAD:
			continue
		if not _off_bases(game, q, BASE_CLEAR):
			continue
		pts.append(q)
	var best: Array = []
	var best_s: = INF
	for a: Vector3 in pts:
		var grp: Array = []
		for q: Vector3 in pts:
			if q.distance_to(a) <= TRENCH_GROUP:
				grp.append(q)
		if grp.size() < TRENCH_MIN_SLOTS:
			continue

		var s: = a.distance_to(_flat(from)) - float(grp.size()) * 0.4
		if s < best_s:
			best_s = s
			best = grp
	if best.is_empty():
		return {}
	var mid: = Vector3.ZERO
	for q: Vector3 in best:
		mid += q
	mid /= float(best.size())
	var at: Vector3 = best[0]
	var a_end: Vector3 = best[0]
	var b_end: Vector3 = best[0]
	var far: = -1.0
	for q: Vector3 in best:
		if q.distance_to(mid) < at.distance_to(mid):
			at = q
		for o: Vector3 in best:
			var d: = q.distance_to(o)
			if d > far:
				far = d
				a_end = q
				b_end = o
	return {"at": at, "mid": mid, "a": a_end, "b": b_end, "n": best.size()}




static func house_pick(game: Node, t_at: Vector3, from: Vector3) -> Dictionary:
	var a = game.get("arena")
	if a == null:
		return {}
	var fwd: = _dir(from, t_at)
	var best: = {}
	var best_d: = INF
	for i in a.buildings.size():
		var b = a.buildings[i]
		if b == null or bool(b.get("fallen")) or b.get("block") != null or bool(b.get("has_upper"))\
		or bool(b.get("is_church")) or b.get("fob_owner") != null:
			continue
		var fr = a.frames[i] if i < a.frames.size() else null
		if fr == null or int(fr.state) != BuildingFrame.State.SOUND:
			continue
		if not (b.get("rooms") is Array) or (b.rooms as Array).is_empty():
			continue
		var size: Vector2 = (b.rect as Rect2).size
		var area: = size.x * size.y
		if area < HOUSE_MIN_AREA or area > HOUSE_MAX_AREA:
			continue
		var c: = _flat(b.centre)
		var off: = c - _flat(t_at)
		var d: = off.length()
		if d < HOUSE_NEAR or d > HOUSE_FAR or off.dot(fwd) < HOUSE_NEAR * 0.6:
			continue
		var blocked: = false
		for k in 10:
			var o = a.building_at(_flat(t_at).lerp(c, (float(k) + 0.5) / 10.0), 2.0)
			if o != null and o != b:
				blocked = true
				break
		if blocked:
			continue
		if d < best_d:
			best_d = d
			best = {"b": b, "i": i, "at": c, "r": maxf(size.x, size.y) * 0.5, "d": d}
	return best



static func inside(b, men: Array, pad: = 0.0) -> int:
	if b == null:
		return 0
	var n: = 0
	for s in men:
		if s != null and is_instance_valid(s) and not s.dead and not s.downed and not s.surrendered\
		and b.contains(s.global_position, pad):
			n += 1
	return n




static func tank_stands(game: Node, house: Dictionary, t_at: Vector3) -> Array:
	var c: Vector3 = house.at
	var to_t: = _dir(c, t_at)
	var across: = Vector3( - to_t.z, 0.0, to_t.x)
	var scored: Array = []
	for side: float in [1.0, -1.0]:
		for o: float in TANK_ASIDE:
			for round_k: float in TANK_ROUND:
				var p: = _inside(game, c + across * side * (float(house.r) + o) + to_t * round_k, 24.0)
				if not _off_houses(game, p, 4.5):
					continue
				var d: = p.distance_to(_flat(t_at))
				var s: = absf(d - TANK_T_BEST) + o * 0.2 + absf(round_k) * 0.1
				if d < TANK_T_NEAR or d > TANK_T_FAR:
					s += 200.0

				var beyond: = p + _dir(t_at, p) * TANK_SHORT
				if not line_clear(game, t_at, beyond, TANK_LINE_PAD):
					s += 300.0
				scored.append([s, p])
	scored.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
	var out: Array = []
	for e: Array in scored:
		out.append(e[1])
	if out.is_empty():
		out.append(_inside(game, c + across * (float(house.r) + 20.0), 24.0))
	return out




static func shell_point(b, from: Vector3) -> Vector3:
	var r: Rect2 = b.rect
	var p: = Vector3(clampf(from.x, r.position.x, r.end.x), 0.0, clampf(from.z, r.position.y, r.end.y))
	var out: = _flat(from) - p
	out = out.normalized() if out.length() > 0.5 else Vector3.FORWARD
	var q: = p + out * 0.45
	return Vector3(q.x, 1.4, q.z)




static func house_spots(game: Node, b, n: int, toward: Vector3) -> Array:
	var out: Array = []
	var rooms: Array = (b.rooms as Array).duplicate()
	rooms.sort_custom( func(x, z): return _flat(x.centre).distance_to(_flat(toward)) < _flat(z.centre).distance_to(_flat(toward)))
	var y: float = float(b.centre.y)
	var map = game.get("map")
	var guard: = 0
	while out.size() < n and guard < 40 and not rooms.is_empty():
		var room = rooms[guard % rooms.size()]
		guard += 1
		var rc: Rect2 = room.rect
		var best: = Vector3.INF
		var best_d: = INF
		for cx: float in [rc.position.x + 0.75, rc.end.x - 0.75, rc.get_center().x]:
			for cz: float in [rc.position.y + 0.75, rc.end.y - 0.75, rc.get_center().y]:
				var q: = Vector3(cx, y, cz)
				if (map != null and map.is_solid_world(q)) or not b.contains(q, -0.3):
					continue
				var taken: = false
				for o: Dictionary in out:
					if (o.at as Vector3).distance_to(q) < 1.2:
						taken = true
				if taken:
					continue
				var d: = _flat(q).distance_to(_flat(toward))
				if d < best_d:
					best_d = d
					best = q
		if best != Vector3.INF:
			out.append({"at": best, "face": _dir(best, toward)})
	return out




static func garrison(game: Node, team: int, b, toward: Vector3, tool: int) -> Array:
	var out: Array = []
	var sq = game.spawn_squad_card(team, _free(game, _flat(b.centre)), tool)
	if sq == null:
		return out
	var live: Array = sq.alive()
	var spots: = house_spots(game, b, live.size(), toward)
	for i in live.size():
		var m = live[i]
		var s = m.body
		if s == null or not is_instance_valid(s):
			continue
		if i < spots.size():
			var sp: Dictionary = spots[i]
			s.halt()
			if m.cp != null:
				if m.cp.reserved_by == s:
					m.cp.reserved_by = null
				m.cp = null
			m.clear_order(true)
			s.global_position = Vector3(sp.at.x, sp.at.y + 0.05, sp.at.z)
			s.look_at_from_position(s.global_position, s.global_position + (sp.face as Vector3), Vector3.UP)
			s.desired_facing = sp.face
			s.reset_physics_interpolation()
		m.hold_building(b, s.global_position, null, true)
	sq.objective = _flat(b.centre)
	out.append(sq)
	return out









const TANK_FROM: = [130.0, 160.0, 100.0, 190.0, 75.0]
const TANK_FROM_TURN: = [0.0, 14.0, -14.0, 28.0, -28.0, 42.0, -42.0, 60.0, -60.0]
static func tank_from(game: Node, his_team: int, stand: Vector3, t_at: Vector3, skip: Array = []) -> Vector3:
	var away: = _dir(t_at, stand)
	var sh = game.get("shroud")
	var fogged: bool = sh != null and is_instance_valid(sh) and sh.has_method("explored_at")
	var unseen_best: = Vector3.INF
	var seen_best: = Vector3.INF
	for turn: float in TANK_FROM_TURN:
		var d: = away.rotated(Vector3.UP, deg_to_rad(turn))
		for r: float in TANK_FROM:
			var raw: = _flat(stand) + d * r
			var p: = _inside(game, raw, 26.0)
			if p.distance_to(raw) > 1.0 or not _off_houses(game, p, 6.0) or not _way_clear(game, p, stand):
				continue

			var tried: = false
			for q in skip:
				if p.distance_to(_flat(q)) < 25.0:
					tried = true
			if tried:
				continue
			if unseen(game, his_team, p):


				if not fogged or float(sh.explored_at(p)) < 0.5:
					return p
				if unseen_best == Vector3.INF:
					unseen_best = p
			elif seen_best == Vector3.INF:
				seen_best = p
	return unseen_best if unseen_best != Vector3.INF else seen_best




static func line_clear(game: Node, a: Vector3, b: Vector3, pad: float) -> bool:
	var ar = game.get("arena")
	if ar == null:
		return true
	var fa: = _flat(a)
	var fb: = _flat(b)
	var n: = maxi(int(ceil(fa.distance_to(fb) / 3.0)), 1)
	for i in n + 1:
		var q: = fa.lerp(fb, float(i) / float(n))
		for bd in ar.buildings:
			if bd != null and bd.contains(q, pad):
				return false
	return true



static func _way_clear(game: Node, a: Vector3, b: Vector3) -> bool:
	var fa: = _flat(a)
	var fb: = _flat(b)
	var n: = maxi(int(ceil(fa.distance_to(fb) / 5.0)), 1)
	for i in n + 1:
		if not _off_houses(game, fa.lerp(fb, float(i) / float(n)), 5.0):
			return false
	return true





static func tank(game: Node, team: int, from: Vector3, hp: float) -> Vehicle:
	var v: Vehicle = game.spawn_rts_vehicle(team, _flat(from), Vehicle.Kind.TANK)
	if v == null:
		return null
	v.hp = minf(v.hp, hp)
	for i in 24:
		v.note_deflection()
	HullDirect.set_on(v, true)
	return v





static func at_team(game: Node, team: int, gate: Vector3) -> Dictionary:
	var at: = _flat(gate)
	var kind: int = Vehicle.Kind.MAXXPRO if int(game.faction_of(team)) == Faction.Kind.BLUE else Vehicle.Kind.KOZAK
	var v: Vehicle = game.spawn_rts_vehicle(team, at, kind)
	var sq = game.spawn_squad_card(team, _free(game, at), CommandLayer.Tool.SQ_AT)
	if sq == null:
		return {"v": v, "sq": null}
	if not bool(sq.formed):
		preload("res://scripts/core/squad_book.gd").make_whole(game, sq)
	for m in sq.alive():
		DIRECT_STANCE.set_rule(m, DIRECT_STANCE.Rule.HOLD)
		if v != null and v.bay != null and m.body != null:
			v.bay.embark(m.body, false, false)
	return {"v": v, "sq": sq}



static func rocket_men(sq) -> Array:
	var out: Array = []
	if sq == null or not is_instance_valid(sq):
		return out
	for m in sq.alive():
		var s = m.body
		if s != null and is_instance_valid(s) and not s.dead and not s.downed and int(s.rockets) > 0\
		and s.cls != null and int(s.cls.kind) == SoldierClass.Kind.ROCKET:
			out.append(s)
	return out





static func house_near(game: Node, from: Vector3, toward: Vector3) -> Dictionary:
	var a = game.get("arena")
	if a == null:
		return {}
	var fwd: = _dir(from, toward)
	var best: = {}
	var best_d: = INF
	for i in a.buildings.size():
		var b = a.buildings[i]
		if b == null or bool(b.get("fallen")) or b.get("block") != null or bool(b.get("has_upper"))\
		or bool(b.get("is_church")) or b.get("fob_owner") != null:
			continue
		var fr = a.frames[i] if i < a.frames.size() else null
		if fr == null or int(fr.state) != BuildingFrame.State.SOUND:
			continue
		if not (b.get("rooms") is Array) or (b.rooms as Array).is_empty():
			continue
		var size: Vector2 = (b.rect as Rect2).size
		var area: = size.x * size.y
		if area < HOUSE_MIN_AREA or area > HOUSE_MAX_AREA:
			continue
		var c: = _flat(b.centre)
		var off: = c - _flat(from)
		var d: = off.length()
		if d < HOUSE_FROM or off.dot(fwd) < HOUSE_FROM * 0.6:
			continue
		var back: = _dir(c, from)
		var r: = maxf(size.x, size.y) * 0.5
		var blocked: = false
		for k in 12:
			var o = a.building_at(c + back * (r + 3.0 + (HOUSE_OPEN - 3.0) * float(k) / 11.0), 3.0)
			if o != null and o != b:
				blocked = true
				break
		if blocked or not _off_bases(game, c + back * (r + 66.0), BASE_CLEAR):
			continue
		if d < best_d:
			best_d = d
			best = {"b": b, "i": i, "at": c, "r": r, "d": 0.0}
	return best






static func lay_trench(game: Node, team: int, house: Dictionary, from: Vector3) -> Dictionary:
	var tr = game.get("trench")
	if tr == null or house.is_empty() or tr.get("runs") == null:
		return {}
	var c: Vector3 = house.at
	var back0: = _dir(c, from)
	for turn: float in LAY_TURN:
		var back: = back0.rotated(Vector3.UP, deg_to_rad(turn))
		var across: = Vector3( - back.z, 0.0, back.x)
		for out: float in LAY_OUT:
			var mid: = _inside(game, c + back * (float(house.r) + out), 26.0)
			var a: = mid - across * LAY_LEN * 0.5
			var b: = mid + across * LAY_LEN * 0.5
			if not _off_houses(game, mid, 8.0) or not _off_houses(game, a, 5.0) or not _off_houses(game, b, 5.0)\
			or not _off_bases(game, mid, BASE_CLEAR) or tr.near_dug(mid, 10.0):
				continue
			var raw: = PackedVector2Array()
			for i in 9:
				var q: = a.lerp(b, float(i) / 8.0)
				raw.append(Vector2(q.x, q.z))
			var front: = Vector2( - back.x, - back.z).normalized()
			var made: Dictionary = TrenchBrush.make(raw, 0, front, tr.runs)
			if not bool(made.get("ok", false)):
				continue
			var id: int = tr.plan_stroke(made.line, FrontWorks.Kind.FIRE, front, team, {"lesson": 1})
			if id == 0:
				continue
			var st = tr.strokes.get(id)
			var keys: Array = []
			if st != null:
				for k in (st.dug as Array).size():
					keys.append(TrenchNet.section_key(id, k))
			if keys.is_empty():
				continue
			tr.finish_works(keys)
			var line: PackedVector2Array = made.line
			var m2: = line[line.size() / 2]
			var at: = Vector3(m2.x, 0.0, m2.y)
			return {"at": at, "mid": at, "a": Vector3(line[0].x, 0.0, line[0].y), 
				"b": Vector3(line[line.size() - 1].x, 0.0, line[line.size() - 1].y), "n": keys.size(), "laid": true, "id": id, 
				"out": out}
	return {}




static func put_squad(game: Node, sq, at: Vector3) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	var live: Array = sq.alive()
	if live.is_empty():
		return
	var c: = Vector3.ZERO
	for m in live:
		c += (m.body as Node3D).global_position
	c /= float(live.size())
	var delta: = Vector3(at.x - c.x, 0.0, at.z - c.z)
	var mid: = Vector3.ZERO
	for m in live:
		var s = m.body
		var p: Vector3 = s.global_position + delta
		if game.has_method("_free_spot"):
			var f: Vector3 = game.call("_free_spot", p)
			if Vector2(f.x - p.x, f.z - p.z).length() < 6.0:
				p = Vector3(f.x, p.y, f.z)
		s.halt()
		if m.cp != null:
			if m.cp.reserved_by == s:
				m.cp.reserved_by = null
			m.cp = null
		m.clear_order(true)
		s.global_position = p
		s.reset_physics_interpolation()
		mid += p
	mid /= float(live.size())
	sq.objective = Vector3(mid.x, 0.0, mid.z)
	for m in live:
		m.hold_here()
