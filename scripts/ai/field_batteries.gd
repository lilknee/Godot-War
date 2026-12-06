class_name FieldBatteries
extends RefCounted















static var on: = not UserArgs.args.has("--nofieldbatteries")
const GAP: = 18.0
const IDLE_MOVE: = 14.0
const MOVE_GAP: = 30.0
const STANDOFF: = 0.7
const DANGER: = 35.0
const FRESH: = 12.0
const KNOT_R: = 30.0

static var missions: = 0
static var drives: = 0
static var why: = {}




static func step(fg, sd, now: float, state: Dictionary) -> void :
	if not on or fg == null or fg.game == null or Net.puppet():
		return
	var game = fg.game
	for v in game.vehicles:
		if not _theirs(fg, sd, v):
			continue
		var l = v.launcher
		var id: int = v.get_instance_id()
		var st: Dictionary = state.get(id, {})
		if st.is_empty():
			st = {"fire": - INF, "move": - INF, "idle": now}
			state[id] = st
		if int(l.rounds) <= 0 or l.busy() or (l.has_method("on_errand") and l.on_errand()):
			st.idle = now
			continue
		if IndirectReach.waits(v.team, v.force, v.player):
			continue
		var pick: = _knot(fg, sd, v, l, now)
		if pick.is_empty():
			if _any_fresh(sd, now) and now - float(st.idle) >= IDLE_MOVE and now - float(st.move) >= MOVE_GAP:
				if _come_up(fg, sd, v, l, now):
					st.move = now
					st.idle = now
					drives += 1
					fg._add(sd, &"battery_drives")
			continue
		st.idle = now
		if now - float(st.fire) < GAP:
			continue
		var at: Vector3 = pick.at
		var sheaf: = clampf(24.0 + 5.0 * float(pick.n), l.min_sheaf(), l.max_sheaf())
		var ok: = false


		HowitzerFuze.general(l, at)
		if l is HowitzerLauncher and HowitzerLauncher.orders_on:
			ok = l.order_mission(at, sheaf, false)
		else:
			ok = l.fire_mission(at, sheaf)
		if not ok:
			HowitzerFuze.drop(l)
		if ok:
			st.fire = now
			missions += 1
			fg._add(sd, &"battery_missions")



static func _theirs(fg, sd, v) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or int(v.team) != int(sd.team) or v.launcher == null:
		return false
	if v.player or v.net_puppet or v.launcher is ScudLauncher or not v.launcher.has_method("fire_mission"):
		return false
	if fg.group and not (sd.troop.has(v) or sd.home.has(v.get_instance_id())):
		return false
	if not fg.in_hand.is_empty() and fg.in_hand.has(v.get_instance_id()):
		return false
	return true


static func _any_fresh(sd, now: float) -> bool:
	for id in sd.seen:
		if now - float(sd.seen[id].t) <= FRESH:
			return true
	return false



static func _knot(fg, sd, v, l, now: float) -> Dictionary:
	var best: = {}
	var best_w: = 0.0
	for id in sd.seen:
		var r: Dictionary = sd.seen[id]
		if now - float(r.t) > FRESH:
			continue
		var at: Vector3 = fg._ground(r.pos)
		var no: = String(l.refusal(at))
		if no != "":
			why[no] = int(why.get(no, 0)) + 1
			continue
		if fg._nearest_to(sd, at) < DANGER:
			why["DANGER CLOSE"] = int(why.get("DANGER CLOSE", 0)) + 1
			continue
		if Surrender.holds_fire(fg.game, int(v.team), at, DANGER):
			why["PRISONERS"] = int(why.get("PRISONERS", 0)) + 1
			continue
		var w: = 0.0
		var n: = 0
		for id2 in sd.seen:
			var r2: Dictionary = sd.seen[id2]
			if now - float(r2.t) > FRESH:
				continue
			var p2: Vector3 = r2.pos
			if Vector2(p2.x - at.x, p2.z - at.z).length() <= KNOT_R:
				w += float(r2.w)
				n += 1
		if w > best_w:
			best_w = w
			best = {"at": at, "n": n}
	return best



static func _come_up(fg, sd, v, l, now: float) -> bool:
	if v.tracks_dead or v.has_orders():
		return false
	var mark: = Vector3.INF
	var best: = INF
	for id in sd.seen:
		var r: Dictionary = sd.seen[id]
		if now - float(r.t) > FRESH:
			continue
		var p: Vector3 = r.pos
		var d: float = Vector2(p.x - v.global_position.x, p.z - v.global_position.z).length()
		if d < best:
			best = d
			mark = p
	if mark == Vector3.INF:
		return false


	var back: = Vector3(v.global_position.x - mark.x, 0.0, v.global_position.z - mark.z)
	if back.length_squared() < 1.0:
		return false
	var reach: = float(l.reach_max())
	var post: = mark + back.normalized() * maxf(reach * STANDOFF, float(l.reach_min()) + 20.0)
	var arena = fg.game.get("arena")
	var half: float = arena.half - 14.0 if arena != null else 100.0
	post.x = clampf(post.x, - half, half)
	post.z = clampf(post.z, - half, half)
	var map = fg.game.get("map")
	if map != null and map.has_method("covers") and map.covers(post):
		post = map.nearest_free_vehicle(post)
	post = Vector3(post.x, 0.0, post.z)
	if Vector2(post.x - v.global_position.x, post.z - v.global_position.z).length() < 12.0:
		return false
	v.order_to(post)
	return true
