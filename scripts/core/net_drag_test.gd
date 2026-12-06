class_name NetDragTest
extends RefCounted
























static var on: = UserArgs.args.has("--nettest-drag")
static var log_on: = UserArgs.args.has("--dragtestlog")



static var film_on: = false
static var film_dir: = ""


static var side: = 1



const PAIRS: = 3
const BEGIN_S: = 5.0
const LEGS: Array[float] = [1.6, 5.0, 1.6]

const OFF_M: = 2.6

const RUN_M: = 11.0

const RESCUE_WAIT: = 4.0




const OFF_MAX: = 2.3
const PACE_MAX: = 7.0
const GAP_MAX: = 0.5


const PICKUP: = 1.6

const HANDOVER: = 0.25



const FILM_ZOOM: = 10.0
const FILM_EVERY: = 1.25
const FILM_MAX: = 40
const FILM_SECS: = 58.0
static var _film_t: = 0.0
static var _film_n: = 0
static var _film_read: = false
static var _grabber: Node = null


static var _t: = 0.0
static var _staged: = false
static var _pairs: Array = []
static var _said: = PackedStringArray()
static var grabs_host: = 0
static var _host_read: = {}
static var _host_sum: = {"men": 0, "off": 0.0, "pace": 0.0, "gap": 0.0, "bad": 0, "worst": ""}

static var _read: = {}
static var _sum: = {"men": 0, "grabs": 0, "off": 0.0, "pace": 0.0, "gap": 0.0, "bad": 0, "worst": ""}
static var _said_n: = 0



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null or game.map == null:
		return
	_t += delta
	if not _staged:
		if _t < BEGIN_S:
			return
		_staged = true
		_begin(game)
	for p in _pairs:
		_pair_tick(game, p, delta)
	_measure_all(game, delta, _host_read, _host_sum, "host")
	_film(game, delta)



static func _film_args() -> void :
	if _film_read:
		return
	_film_read = true
	for a in UserArgs.args:
		var w: = String(a)
		if w.begins_with("--dragside="):
			side = clampi(int(w.substr(11)), 0, 1)
		elif w == "--dragfilm":
			film_on = true
		elif w.begins_with("--dragfilm="):
			film_on = true
			film_dir = w.substr(11)





static func _film(game: Node, delta: float) -> void :
	_film_args()
	var ng = game.get("net_game")
	var shots: bool = ng != null and str(ng.get("_shots_dir")) != ""
	if not (film_on or shots) or _pairs.is_empty() or game.get("_cam_pivot") == null:
		return
	var p: Dictionary = _pairs[0]
	if int(p.stage) < 1 or not is_instance_valid(p.c):
		return
	var c: Soldier = p.c.body
	var cam: Vector3 = game._cam_pivot.position
	game._cam_pivot.position = Vector3(c.global_position.x, cam.y, c.global_position.z)
	game._zoom_to = FILM_ZOOM
	game._cam_zoom = FILM_ZOOM
	game._apply_camera()
	if not shots or int(p.leg) < 1:
		return
	_film_t -= delta
	if _film_t <= 0.0 and _film_n < FILM_MAX:
		_film_t = FILM_EVERY
		_film_n += 1
		ng.ask_shot()



class Grabber extends Node:
	var dir: = ""
	var n: = 0
	var left: = 0
	var due: = 0

	func _ready() -> void :
		RenderingServer.frame_post_draw.connect(_drawn)

	func _drawn() -> void :
		if left <= 0:
			return
		var now: = Time.get_ticks_usec()
		if now < due:
			return
		due = maxi(due + 33333, now - 33333)
		var tex: = get_viewport().get_texture()
		var img: = tex.get_image() if tex != null else null
		if img == null:
			return
		img.save_jpg("%s/f_%05d.jpg" % [dir, n], 0.82)
		n += 1
		left -= 1
		if left == 0:
			print("[dragtest] joiner: %d frames of its screen saved in %s" % [n, dir])


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)



static func _open(game: Node, p: Vector3, r: float) -> bool:
	var k: = - r
	while k <= r:
		var l: = - r
		while l <= r:
			var q: = p + Vector3(k, 0.0, l)
			if not game.map.covers(q) or game.map.is_solid_world(q):
				return false
			l += 0.75
		k += 0.75
	return true



static func _find_run(game: Node, near: Vector3, taken: Array) -> Array:
	for ring in [10.0, 16.0, 22.0, 30.0, 40.0, 52.0, 66.0]:
		for k in 12:
			var ang: = TAU * float(k) / 12.0
			var spot: Vector3 = near + Vector3(cos(ang), 0.0, sin(ang)) * float(ring)
			var crowded: = false
			for o in taken:
				if (o as Vector3).distance_to(spot) < 22.0:
					crowded = true
					break
			if crowded or not game.map.covers(spot) or not _open(game, spot, 3.0):
				continue
			for j in 8:
				var a2: = TAU * float(j) / 8.0
				var dir: = Vector3(cos(a2), 0.0, sin(a2))
				var end: = spot + dir * (RUN_M + 2.0)
				if not game.map.covers(end) or not _open(game, end, 1.5):
					continue
				var clear: = true
				var d: = 1.0
				while d <= RUN_M + 2.0:
					var q: = spot + dir * d
					if game.map.is_solid_world(q) or not game.map.walk_clear(spot, q):
						clear = false
						break
					d += 1.0
				if clear:
					return [spot, dir]
	return []


static func _begin(game: Node) -> void :
	_film_args()
	var home: Vector3 = game._home(side)
	var taken: Array = []
	for k in PAIRS:
		var got: = _find_run(game, home, taken)
		if got.is_empty():
			_said.append("no open ground with a clear run by side 1's home for section %d" % (k + 1))
			continue
		var spot: Vector3 = got[0]
		var dir: Vector3 = got[1]
		taken.append(spot)
		var kinds: Array = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN]
		var sq = game._spawn_squad(side, game.squads.size(), spot, kinds)
		if sq == null or sq.alive().size() < 3:
			_said.append("no section of three spawned for pair %d" % (k + 1))
			continue
		sq.objective = spot
		var men: Array = sq.alive()
		_pairs.append({"sq": sq, "c": men[0], "spot": spot, "dir": dir, "stage": 0, "t": 0.0, "leg": 0, 
			"from": Vector3.INF, "held": false, "wait": 0.0, "orders": 0, "asked": 0})
	print("[nettest] host: drag: %d sections of side %d put on open ground for it" % [_pairs.size(), side])


static func _pair_tick(game: Node, p: Dictionary, delta: float) -> void :
	var sq = p.sq
	var cm = p.c
	if not is_instance_valid(sq) or not is_instance_valid(cm):
		return
	var c: Soldier = cm.body
	p.t += delta
	match int(p.stage):
		0:

			if p.t < 1.5:
				return
			var target: = c.global_position + Vector3.UP * 1.3
			var from: Vector3 = target - (p.dir as Vector3) * 25.0 + Vector3.UP * 0.4
			c.hit_from = from
			c.take_damage(c.hp + 40.0, null)
			c.hit_from = Vector3.INF
			game.on_vehicle_shot(1 - side, SoldierClass.make(SoldierClass.Kind.RIFLEMAN), from, target, c, 
				(from - target).normalized(), true, true)
			p.stage = 1
			p.t = 0.0
		1:
			if c.dead:
				_said.append("pair at (%.0f, %.0f): the casualty died before the drags were done" % [p.spot.x, p.spot.z])
				p.stage = 9
				return
			if not c.downed:

				p.stage = 9
				return

			c.downed_t = minf(c.downed_t, 2.0)
			var holder: Soldier = c.rescue_holder if is_instance_valid(c.rescue_holder) else null
			var held: bool = c.being_dragged and holder != null
			if held and not bool(p.held):

				p.leg = int(p.leg) + 1
				p.from = c.global_position
				p.wait = 0.0
				grabs_host += 1
				var hb = holder.brain
				if hb != null:
					var far: Vector3 = (p.spot as Vector3) + (p.dir as Vector3) * RUN_M
					hb._drag_dest = Vector3(far.x, holder.global_position.y, far.z)
					hb._drag_from = c.global_position
					hb._force_repath = true
					hb._path_to(hb._drag_dest, Soldier.DRAG_SPEED)
			p.held = held
			if held and int(p.leg) <= LEGS.size() - 1\
			and _flat(c.global_position - (p.from as Vector3)).length() >= LEGS[int(p.leg) - 1]:





				var across: = Vector3( - (p.dir as Vector3).z, 0.0, (p.dir as Vector3).x)
				var away: Vector3 = holder.global_position - (p.dir as Vector3) * (OFF_M * 0.5) + across * OFF_M
				var k: = 0
				for m in sq.alive():
					if m == cm or m.body.downed:
						continue
					m.take_order(Vector3(away.x, m.body.global_position.y, away.z) + across * (1.2 * float(k)), null, 
						SoldierBrain.ORDER_COVER_RADIUS, true)
					k += 1
				p.orders = int(p.get("orders", 0)) + 1
				p.wait = 0.0
				return
			if not held:


				p.wait = float(p.get("wait", 0.0)) + delta
				if float(p.wait) > RESCUE_WAIT and not sq.rescuer.has(cm) and c.rescue_ready():
					for m in sq.alive():
						if m != cm and sq.order_rescue(m, cm):
							p.asked = int(p.get("asked", 0)) + 1
							break
					p.wait = 0.0



static func _measure_all(game: Node, delta: float, read: Dictionary, sum: Dictionary, who: String) -> void :
	if delta <= 0.0:
		return
	for o in game.soldiers:
		if not is_instance_valid(o):
			continue
		var s: Soldier = o
		var id: = s.get_instance_id()
		var e = read.get(id)
		var towed: bool = s.downed and not s.dead and s.being_dragged and is_instance_valid(s.rescue_holder)
		if e == null:
			if not towed:
				continue
			e = {"at": Vector3.INF, "towed": false, "tow_t": 0.0, "hold": -1, "say_t": 0.0, "grabs": 0, 
				"off": 0.0, "pace": 0.0, "gap": 0.0, "body_t": 0.0, "rel": Vector3.ZERO, "since": 0.0}
			read[id] = e
			sum.men = int(sum.men) + 1
		if s.dead or not s.downed or s._pose == null or s.skeleton() == null:
			e.at = Vector3.INF
			e.towed = false
			continue
		if towed and not bool(e.towed):
			e.grabs = int(e.grabs) + 1
			e.tow_t = 0.0
			if sum.has("grabs"):
				sum.grabs = int(sum.grabs) + 1
		e.towed = towed
		if towed:
			e.tow_t = float(e.tow_t) + delta









		var hw: Vector3 = s._pose.hips_world
		var fresh: bool = (e.at as Vector3) == Vector3.INF or hw != (e.at as Vector3)


		var off: = _flat(hw - s.global_position).length() if fresh and ( not towed or float(e.tow_t) > PICKUP) else 0.0
		var rel: = hw - s.global_position


		e.body_t = 0.0 if s.rag_hold == Soldier.RagHold.NONE else float(e.body_t) + delta



		var pace: = 0.0
		e.since = float(e.since) + delta
		if (e.at as Vector3) == Vector3.INF:
			e.at = hw
			e.rel = rel
			e.since = 0.0
		elif hw != (e.at as Vector3):
			if float(e.body_t) > HANDOVER + float(e.since):
				pace = minf((hw - (e.at as Vector3)).length(), (rel - (e.rel as Vector3)).length()) / maxf(float(e.since), delta)
			e.at = hw
			e.rel = rel
			e.since = 0.0

		var gap: = 0.0
		if fresh and towed and float(e.tow_t) > PICKUP and s.rescue_holder.grip_hands() > 0.98\
		and s.rescue_holder._grip_t != INF and not s.rescue_holder.traversing_trench():
			var sh: Array = s.shoulder_points()
			gap = _flat(((sh[0] as Vector3) + (sh[1] as Vector3)) * 0.5 - s.rescue_holder.tow_hands()).length()
		var bad: = off > OFF_MAX or pace > PACE_MAX or gap > GAP_MAX
		if bad:
			sum.bad = int(sum.bad) + 1
		if off > float(sum.off) or pace > float(sum.pace) or gap > float(sum.gap):
			if bad:
				sum.worst = "%s: pelvis %.2f m off him, %.1f m/s, shoulders %.2f m off the hands (hold %s)" % [
					s.name, off, pace, gap, Soldier.RagHold.keys()[int(s.rag_hold)]]
		sum.off = maxf(float(sum.off), off)
		sum.pace = maxf(float(sum.pace), pace)
		sum.gap = maxf(float(sum.gap), gap)
		e.off = maxf(float(e.off), off)
		e.pace = maxf(float(e.pace), pace)
		e.gap = maxf(float(e.gap), gap)
		if not log_on:
			continue

		var cap_v: = 0.0
		if e.has("cap") and (e.cap as Vector3) != Vector3.INF:
			cap_v = _flat(s.global_position - (e.cap as Vector3)).length() / delta
		e.cap = s.global_position
		if cap_v > 2.5 and not towed and who == "host":
			var near: = ""
			for o2 in game.soldiers:
				if is_instance_valid(o2) and o2 != s and not (o2 as Soldier).dead\
				and (o2 as Soldier).global_position.distance_to(s.global_position) < 1.2:
					near += " %s@%.2f(v %.1f)" % [(o2 as Soldier).name, (o2 as Soldier).global_position.distance_to(s.global_position), (o2 as Soldier).velocity.length()]
			print("[dragtest] host %s moved %.1f m/s with nobody's hands on him: crawling %s, vel %s, shot_fall %d, blast %d, on_floor %s, healed %s, stretcher %s, evac %s; near:%s" % [
				s.name, cap_v, str(s.crawling), str(s.velocity.snapped(Vector3(0.1, 0.1, 0.1))), int(s.shot_fall), int(s.blast_state), 
				str(s.is_on_floor()), str(s.being_healed), str(s.on_stretcher != null), str(s.evac_job != null), near])
		if int(e.hold) != int(s.rag_hold):
			print("[dragtest] %s %s: hold %s -> %s (towed %s, pelvis %.2f m off him, anchor %s)" % [who, s.name, 
				"?" if int(e.hold) < 0 else Soldier.RagHold.keys()[int(e.hold)], Soldier.RagHold.keys()[int(s.rag_hold)], 
				str(towed), off, str(s.rescue_anchor.snapped(Vector3(0.01, 0.01, 0.01)))])
			e.hold = int(s.rag_hold)
		e.say_t = float(e.say_t) - delta
		if float(e.say_t) <= 0.0 or bad:
			e.say_t = 0.2
			var h: Soldier = s.rescue_holder if is_instance_valid(s.rescue_holder) else null
			print("[dragtest] %s %s: %s%s%s pelvis %.2f m off him, %.1f m/s, shoulders %.2f m off the hands; at (%.1f, %.1f) yaw %.0f; grip %.2f (t %.2f, phase %.2f) lift %.2f%s" % [
				who, s.name, Soldier.RagHold.keys()[int(s.rag_hold)], " TOWED" if towed else "", 
				" healed" if s.being_healed else "", off, pace, gap, 
				s.global_position.x, s.global_position.z, rad_to_deg(s.rotation.y), 
				h.grip_hands() if h != null else -1.0, minf(h._grip_t, 9.99) if h != null else -1.0, 
				h._rescue_phase if h != null else -1.0, s._rag_lift, 
				"" if h == null else "; holder %s %.2f m off" % [h.name, _flat(h.global_position - s.global_position).length()]])




static func client_tick(game: Node, delta: float) -> void :
	_measure_all(game, delta, _read, _sum, "joiner")
	_film_args()
	if film_dir == "" or _grabber != null or game.get("_cam_pivot") == null:
		return
	var cam: Vector3 = game._cam_pivot.position
	for o in game.soldiers:
		if is_instance_valid(o) and (o as Soldier).downed and not (o as Soldier).dead\
		and _flat((o as Soldier).global_position - cam).length() < 6.0:
			DirAccess.make_dir_recursive_absolute(film_dir)
			var g: = Grabber.new()
			g.dir = film_dir
			g.left = int(FILM_SECS * 30.0)
			game.add_child(g)
			_grabber = g
			print("[dragtest] joiner: filming its screen from %s going down" % (o as Soldier).name)
			return



static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["drag"] = _sum.duplicate()



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  drag: %s" % s)
		fails += 1
	var legs: = 0
	var orders: = 0
	var asked: = 0
	for p in _pairs:
		legs += int(p.leg)
		orders += int(p.get("orders", 0))
		asked += int(p.get("asked", 0))
	var ok_stage: = not _pairs.is_empty() and legs >= _pairs.size() * 2
	print("[nettest] %s  drag: the host's %d casualties were taken hold of %d times (%d wanted at least; %d orders took a section off its man, %d rescues asked for by hand); its own drawing: pelvis %.2f m off the man at most, %.1f m/s, shoulders %.2f m off the hands, %d ticks past a bound" % [
		"PASS" if ok_stage else "FAIL", _pairs.size(), legs, _pairs.size() * 2, orders, asked, 
		float(_host_sum.off), float(_host_sum.pace), float(_host_sum.gap), int(_host_sum.bad)])
	fails += 0 if ok_stage else 1
	if str(_host_sum.worst) != "":
		print("        the host's worst: %s" % str(_host_sum.worst))
	var j: Dictionary = last.get("drag", {})
	var seen: = int(j.get("men", 0))
	var jg: = int(j.get("grabs", 0))
	var ok_seen: = seen >= _pairs.size() and jg >= legs - _pairs.size()
	print("[nettest] %s  drag: the joiner saw %d casualties on the end of a drag, taken hold of %d times (the host's %d, %d)" % [
		"PASS" if ok_seen else "FAIL", seen, jg, _pairs.size(), legs])
	fails += 0 if ok_seen else 1
	var off: = float(j.get("off", -1.0))
	var pace: = float(j.get("pace", -1.0))
	var gap: = float(j.get("gap", -1.0))


	var off_max: = maxf(OFF_MAX, float(_host_sum.off) + 0.4)
	var pace_max: = maxf(PACE_MAX, float(_host_sum.pace) + 3.0)
	var gap_max: = maxf(GAP_MAX, float(_host_sum.gap) + 0.2)
	var ok_off: = seen > 0 and off <= off_max
	print("[nettest] %s  drag: a casualty's drawn body stays with the man on the joiner: his pelvis %.2f m off him at most (%.2f allowed; the host's own %.2f)" % [
		"PASS" if ok_off else "FAIL", off, off_max, float(_host_sum.off)])
	fails += 0 if ok_off else 1
	var ok_pace: = seen > 0 and pace <= pace_max
	print("[nettest] %s  drag: nobody's body is thrown on the joiner: its pace %.1f m/s at most (%.1f allowed; the host's own %.1f)" % [
		"PASS" if ok_pace else "FAIL", pace, pace_max, float(_host_sum.pace)])
	fails += 0 if ok_pace else 1
	var ok_gap: = seen > 0 and gap <= gap_max
	print("[nettest] %s  drag: his shoulders are in the hands that hold him on the joiner: %.2f m off them at most (%.2f allowed; the host's own %.2f)" % [
		"PASS" if ok_gap else "FAIL", gap, gap_max, float(_host_sum.gap)])
	fails += 0 if ok_gap else 1
	if int(j.get("bad", 0)) > 0:
		print("        the joiner's worst (%d ticks past a bound): %s" % [int(j.get("bad", 0)), str(j.get("worst", ""))])
	return fails
