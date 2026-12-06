class_name NetHullWalk
extends NetPart


























const HULL_WALK: = preload("res://scripts/ai/hull_walk.gd")
const HULL_BODY: = preload("res://scripts/units/hull_body.gd")
const KIND_STATE: = 81
const EVERY_MS: = 250
const STALE_MS: = 1300

static var test_on: bool = UserArgs.args.has("--nettest-hullwalk")



static var told: = {}



static func card(v) -> int:
	if told.is_empty() or v == null or not is_instance_valid(v):
		return 0
	var e = told.get(v.get_instance_id())
	if e == null or Time.get_ticks_msec() - int(e[0]) > STALE_MS:
		return 0
	return 2 if bool(e[1]) else 1

var _sent_at: = -1000000

var _seen: = {}
var _sweep: = 0


var _t: = 0.0
var _stage: = 0
var _hull: Vehicle = null
var _men: Array = []
var _start: = Vector3.INF
var _h_men: = 0
var _h_wants: = 0
var _h_speed: = 0.0
var _h_moved: = 0.0
var _h_gap: = 0.0
var _h_shape: = ""



var _h_held: = 0.0
var _h_slow: = 0.0
var _h_idle: = 0.0
var _h_lone: = 0.0
var _h_brake: = 0.0


var _h_allow: = 0.0
var _said: = PackedStringArray()

var _c_states: = 0
var _c_walkers: = 0
var _c_wants: = 0
var _c_moved: = 0.0
var _c_far: = 0.0
var _c_start: = Vector3.INF
var _c_n: = 0
var _c_card: = 0

var _c_far_t0: = 0

var _ca_hull: Vehicle = null


var _b_hull: Vehicle = null
var _b_men: Array = []
var _b_stage: = 0
var _b_t: = 0.0
var _hb_men: = 0
var _hb_hand: = false
var _hb_moved: = 0.0
var _hb_speed: = 0.0
var _hb_start: = Vector3.INF
var _hb_gone_at: = -1.0
var _hb_ordered: = 0


var _hb_undriven: = 0.0
var _hb_held: = 0.0
var _hb_idle: = 0.0

var _cb_hull: Vehicle = null
var _cb_men: = {}
var _cb_step: = 0
var _cb_t0: = 0
var _cb_offer: = false
var _cb_sent: = false
var _cb_n: = 0
var _cb_walkers: = 0
var _cb_out: = false


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000


	HULL_WALK.clear_all()


func reset_client() -> void :
	told.clear()
	for s in _seen:
		if is_instance_valid(s) and s.hull_body != null:
			s.hull_body.end(s)
			s.hull_body = null
	_seen.clear()


func host_pack(b: StreamPeerBuffer) -> int:

	var offer: bool = test_on and _b_stage == 0 and _b_hull != null and is_instance_valid(_b_hull) and not _b_men.is_empty()
	if HULL_WALK.live.is_empty() and not offer:
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	var n: = 0
	if offer:
		var bid: int = ng.id_of(_b_hull)
		var bids: = PackedInt32Array()
		for m in _b_men:
			if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
				var mid0: int = ng.id_of(m.body)
				if mid0 > 0:
					bids.append(mid0)
		if bid > 0 and not bids.is_empty():
			b.put_u32(bid)
			b.put_u8(KIND_STATE)
			b.put_u8(bids.size())
			for i in bids.size():
				b.put_u32(bids[i])
				b.put_u8(4)
			n += 1
	for w in HULL_WALK.live:
		if w.hull == null or not is_instance_valid(w.hull) or w.hull.dead:
			continue
		var hid: int = ng.id_of(w.hull)
		if hid <= 0:
			continue
		var ids: = PackedInt32Array()
		var bits: = PackedByteArray()
		for m in w.men:
			if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body) or ids.size() >= 255:
				continue
			var mid: int = ng.id_of(m.body)
			if mid <= 0:
				continue
			ids.append(mid)

			bits.append((1 if m.body.hull_body != null and m.body.hull_body.wanted() else 0)
				| (2 if bool(w.holding) else 0))
		b.put_u32(hid)
		b.put_u8(KIND_STATE)
		b.put_u8(ids.size())
		for i in ids.size():
			b.put_u32(ids[i])
			b.put_u8(bits[i])
		n += 1
	return n


func client_unpack(kind: int, id: int, _t2: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var n: = b.get_u8()
	var hull = ng.obj(id)
	var ok: bool = hull != null and is_instance_valid(hull) and hull is Vehicle and not hull.dead
	var now: = Time.get_ticks_msec()
	var held: = false
	var staged: = false
	for _i in n:
		var mid: = b.get_u32()
		var bit: = b.get_u8()
		held = held or (bit & 2) != 0
		if not ok:
			continue
		var s = ng.obj(mid)
		if s == null or not is_instance_valid(s) or not (s is Soldier) or s.dead:
			continue

		if (bit & 4) != 0:
			staged = true
			if _cb_men.is_empty():
				_cb_t0 = now
			_cb_hull = hull
			_cb_men[s] = now
			continue
		if s.hull_body == null or s.hull_body.hull != hull:
			if s.hull_body != null:
				s.hull_body.end(s)
			s.hull_body = HULL_BODY.new()
			s.hull_body.begin(s, hull)
		s.hull_body.net_want((bit & 1) != 0)
		_seen[s] = now
	if staged:
		return
	if ok and n > 0:
		told[hull.get_instance_id()] = [now, held]
		if _ca_hull == null and hull != _cb_hull:
			_ca_hull = hull
	_c_states += 1


func client_physics(_rt: int) -> void :
	if test_on:
		_client_tally()
		_client_b()
	if _seen.is_empty():
		return

	_sweep += 1
	if _sweep % 8 != 0:
		return
	var now: = Time.get_ticks_msec()
	for s in _seen.keys():
		if not is_instance_valid(s):
			_seen.erase(s)
		elif now - int(_seen[s]) > STALE_MS or s.dead:
			if s.hull_body != null:
				s.hull_body.end(s)
				s.hull_body = null
			_seen.erase(s)




static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


var _dbg_t: = 0.0





func _dbg_line() -> void :
	var w = _hull.hull_walk
	var inv: = _hull.global_transform.affine_inverse()
	var touch: = PackedStringArray()
	for m in _men:
		if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		var b: Soldier = m.body
		for i in b.get_slide_collision_count():
			var c = b.get_slide_collision(i).get_collider()
			if c is Vehicle:
				var l: Vector3 = inv * b.global_position
				var whose: = "his own"
				if c != _hull:
					whose = "a %s of team %d at (%.0f,%.0f)" % [str(Vehicle.KIND_NAME[c.kind]), int(c.team), c.global_position.x, 
						c.global_position.z]
				touch.append("%s (%+.1f,%+.1f) on %s" % [str(b.name), l.x, l.z, whose])
	var la: = Vector3.ZERO
	if w != null:
		la = _hull.global_transform.basis.inverse() * (w.lee as Vector3)


	if _b_stage == 1 and _b_hull != null and is_instance_valid(_b_hull) and _b_hull.hull_walk != null:
		var wb = _b_hull.hull_walk
		var invb: = _b_hull.global_transform.affine_inverse()
		var parts: = PackedStringArray()
		for m in wb.men:
			if not is_instance_valid(m) or m.body == null or not wb.recs.has(m):
				continue
			var rb: Dictionary = wb.recs[m]
			var bb: Soldier = m.body
			var lb: Vector3 = invb * bb.global_position
			parts.append("%s%s (%+.1f,%+.1f) g%.1f %s%s%s rt%d/%d sup%.1f st%.1f v%.1f" % ["J" if bool(rb.joined) else "r", 
				"L" if bool(rb.lost) else "", lb.x, lb.z, float(rb.gap), str(m.state_name()).substr(0, 8), 
				" mv" if bb.is_moving() else "", " own" if (bb.hull_body != null and bool(bb.hull_body.own_way)) else "", 
				bb.path_index, bb.path.size(), float(bb.suppression), float(bb.crouch_amount), 
				Vector2(bb.velocity.x, bb.velocity.z).length()])
		print("[nettest] dbg B: t %.0f, hull v %.2f cap %.2f hold %s contact %s | %s" % [_b_t, _b_hull._speed, float(wb.cap), 
			str(wb.holding), str(wb.contact), " | ".join(parts)])
	print("[nettest] dbg: stage %d t %.0f, hull at (%.1f,%.1f) yaw %+.0f v %.2f orders %s shuffle %.1f uturn %.1f, lee in its axes (%+.2f,%+.2f) contact %s | %s"
		%[_stage, _t, _hull.global_position.x, _hull.global_position.z, rad_to_deg(_hull.rotation.y), _hull._speed, 
			str(_hull.has_orders()), _hull._shuffle_t, _hull._uturn_t, la.x, la.z, str(w.contact) if w != null else "-", 
			", ".join(touch)])


func host_physics(delta: float) -> void :
	if not test_on or not ng.is_live() or game.arena == null:
		return
	_t += delta
	_host_b(delta)
	if HULL_WALK.debug and _hull != null and is_instance_valid(_hull) and (_stage == 1 or _stage == 2):
		_dbg_t += delta
		if _dbg_t >= 1.0:
			_dbg_t = 0.0
			_dbg_line()
	match _stage:
		0:
			if _t < 5.0:
				return
			var none: Array[Vector3] = []



			var a_in: Vector3 = game._inward(0)
			var a_off: = Vector3(a_in.z, 0.0, - a_in.x) * (-44.0 if UserArgs.args.has("--versus") else 0.0)
			var at: Vector3 = game._free_vehicle_spot(game._home(0) + a_in * 45.0 + a_off, none)
			_hull = game.spawn_rts_vehicle(0, at, Vehicle.Kind.TANK)
			if _hull == null:
				_said.append("no tank could be put down")
				_stage = 9
				return
			_hull.hp = 100000.0
			_hull.cancel_orders()
			var tail: = _hull.global_transform.basis.z
			tail.y = 0.0
			tail = tail.normalized()




			var kinds: Array = []
			for i in 6:
				kinds.append(SoldierClass.Kind.RIFLEMAN)
			var staged: Squad = game._spawn_squad(0, game.squads.size(), at + tail * 10.0, kinds)
			var brains: Array = []
			if staged != null:
				staged.player = game.human_team(0)
				staged.objective = at + tail * 10.0
				for m in staged.members:
					if m != null and is_instance_valid(m) and m.body != null:
						m.body.hp = 100000.0
						brains.append(m)
			_men = brains
			_stage_b()
			if HULL_WALK.attach(game, _hull, brains, false) == null:
				_said.append("the men could not be put in its cover")
				_stage = 9
				return
			_stage = 1
			_t = 0.0
		1:
			if not is_instance_valid(_hull):
				_stage = 9
				return
			_host_tally()
			if _t < 9.0:
				return
			var nose: = - _hull.global_transform.basis.z
			nose.y = 0.0
			_start = _hull.global_position
			_hull.order_to(_hull.global_position + nose.normalized() * 45.0)
			_stage = 2
			_t = 0.0
		2:
			if not is_instance_valid(_hull):
				_stage = 9
				return
			_host_tally()
			_h_speed = maxf(_h_speed, absf(_hull._speed))
			_h_moved = maxf(_h_moved, _flat(_hull.global_position, _start))
			var hw = _hull.hull_walk
			if hw == null:
				_h_lone += delta
			elif not _hull.has_orders():
				_h_idle += delta
			elif float(hw.cap) < 0.05:
				_h_held += delta
			elif _t > 2.0 and absf(_hull._speed) < float(hw.cap) - 0.35:
				_h_brake += delta
			else:
				if float(hw.cap) < HULL_WALK.PACE_FIRE - 0.05:
					_h_slow += delta
				_h_allow += float(hw.cap) * delta
			if _t < 22.0:
				return
			var gaps: = PackedStringArray()
			if hw != null:
				for m in hw.men:
					if is_instance_valid(m) and hw.recs.has(m):
						var rec: Dictionary = hw.recs[m]
						gaps.append("%.1f%s" % [float(rec.gap), "" if bool(rec.joined) else " running up"])
			print("[nettest] host: the drive's 22 s: held for a man %.1f s, slowed for one %.1f s, braked by its driver %.1f s, no order left %.1f s, no walk %.1f s; at the end %s, the men's gaps to their places [%s]"
				%[_h_held, _h_slow, _h_brake, _h_idle, _h_lone, 
					("%.1f m from its order's end" % _flat(_hull.global_position, _hull.dest)) if _hull.has_orders()
					else "its order done", ", ".join(gaps)])
			print("[nettest] host: a walk staged: %d men in the tank's cover, %d hands wanted at once at most (in rows of %s), the hull %.2f m/s at most, %.1f m driven, a man %.1f m from it at most"
				%[_h_men, _h_wants, _h_shape, _h_speed, _h_moved, _h_gap])
			_stage = 5





func _stage_b() -> void :
	var jteam: = 1 if UserArgs.args.has("--versus") else 0
	var inw: Vector3 = game._inward(jteam)
	var none: Array[Vector3] = []


	var at: Vector3 = game._free_vehicle_spot(game._home(jteam) + inw * 45.0 + Vector3(inw.z, 0.0, - inw.x) * 64.0, none)
	_b_hull = game.spawn_rts_vehicle(jteam, at, Vehicle.Kind.TANK)
	if _b_hull == null:
		_said.append("no tank could be put down for the joiner's order")
		return
	_b_hull.hp = 100000.0
	_b_hull.cancel_orders()
	var shared: bool = CampaignUnit.forces_of(jteam) > 1
	if shared:
		_b_hull.set("force", 1)
	var tail: = _b_hull.global_transform.basis.z
	tail.y = 0.0
	tail = tail.normalized()
	var kinds: Array = []
	for i in 4:
		kinds.append(SoldierClass.Kind.RIFLEMAN)
	var sq: Squad = game._spawn_squad(jteam, game.squads.size(), at + tail * 9.0, kinds)
	if sq == null:
		_said.append("no men could be put down for the joiner's order")
		return
	sq.player = game.human_team(jteam)
	sq.objective = at + tail * 9.0
	for m in sq.members:
		if m != null and is_instance_valid(m) and m.body != null:
			m.body.hp = 100000.0
			if shared:
				m.body.force = 1
			_b_men.append(m)




func _host_b(delta: float) -> void :
	if _b_hull == null or not is_instance_valid(_b_hull) or _b_stage >= 2:
		return
	var w = _b_hull.hull_walk
	if _b_stage == 0:
		if w == null or w.men.is_empty():
			return
		_hb_hand = bool(w.by_hand)
		_hb_start = _b_hull.global_position

		var jt: = 1 if UserArgs.args.has("--versus") else 0
		_b_hull.order_to(_b_hull.global_position + (game._inward(jt) as Vector3).normalized() * 30.0)
		_b_stage = 1
		_b_t = 0.0
		return
	_b_t += delta
	if w != null and not w.men.is_empty():
		_hb_men = maxi(_hb_men, w.men.size())


		if _b_t > 3.0:
			_hb_speed = maxf(_hb_speed, absf(_b_hull._speed))
		_hb_moved = maxf(_hb_moved, _flat(_b_hull.global_position, _hb_start))
		if _b_hull.crew != null and not _b_hull.crew.can_drive():
			_hb_undriven += delta
		elif not _b_hull.has_orders():
			_hb_idle += delta
		elif float(w.cap) < 0.05:
			_hb_held += delta
		return
	_hb_gone_at = _b_t
	for m in _b_men:
		if is_instance_valid(m) and m.has_order():
			_hb_ordered += 1
	_b_stage = 2
	print("[nettest] host: the joiner's walk: %d of %d men behind its %s by %s, %.1f m at %.2f m/s at most (nobody at its sticks %.1f s, stood for a man %.1f s, no order %.1f s), over %.1f s after it began, %d men with the order that ended it"
		%[_hb_men, _b_men.size(), str(Vehicle.KIND_NAME[_b_hull.kind]), "its hand" if _hb_hand else "NOBODY'S HAND", _hb_moved, 
			_hb_speed, _hb_undriven, _hb_held, _hb_idle, _hb_gone_at, _hb_ordered])






func _client_b() -> void :
	if _cb_step >= 3 or _cb_hull == null or not is_instance_valid(_cb_hull) or _cb_men.is_empty():
		return
	var cl = game.command
	if cl == null or cl.spectating:
		return
	var now: = Time.get_ticks_msec()
	var walking: = 0
	var men: Array = []
	for s in _cb_men:
		if not is_instance_valid(s) or s.dead:
			continue
		if s.hull_body != null and s.hull_body.hull == _cb_hull:
			walking += 1
		if not s.downed and s.brain is SoldierBrain:
			men.append(s.brain)
	_cb_walkers = maxi(_cb_walkers, walking)
	match _cb_step:
		0:
			if now - _cb_t0 < 3000 or men.size() < 2:
				return
			cl.selected_vehicles = []
			cl.selected_men = men
			cl.squad_held = false
			_cb_n = men.size()
			_cb_offer = HULL_WALK.can_cover(_cb_hull) and int(_cb_hull.team) == int(cl.team)
			_cb_sent = cl._cover_hull(_cb_hull)
			print("[nettest] child: TAKE COVER behind its %s for %d men through the command layer (offered on its screen %s, sent %s)"
				%[str(Vehicle.KIND_NAME[_cb_hull.kind]), _cb_n, str(_cb_offer), str(_cb_sent)])
			_cb_step = 1
			_cb_t0 = now
		1:
			if now - _cb_t0 < 12000 or men.is_empty():
				return
			cl.selected_vehicles = []
			cl.selected_men = men
			cl.squad_held = false
			var side: Vector3 = _cb_hull.global_transform.basis.x
			side.y = 0.0
			cl._order_men_to(_cb_hull.global_position + side.normalized() * 24.0)
			print("[nettest] child: a plain move for the %d men it had in the hull's cover (%d of them walking with it on its screen till now)"
				%[men.size(), _cb_walkers])
			_cb_step = 2
			_cb_t0 = now
		2:
			if now - _cb_t0 > 2500 and walking == 0:
				_cb_out = true
				_cb_step = 3


func _host_tally() -> void :



	for m in _men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead\
		and not m.body.downed:
			m.body.hp = 100000.0
	var w = _hull.hull_walk
	if w == null:
		return
	_h_men = maxi(_h_men, w.men.size())
	var wants: = 0
	for m in w.men:
		if is_instance_valid(m) and m.body != null and m.body.hull_body != null:
			if m.body.hull_body.wanted():
				wants += 1
			if _stage == 2 and _h_moved > 9.0:
				_h_gap = maxf(_h_gap, _flat(m.body.global_position, _hull.global_position))
	if wants > _h_wants:
		_h_wants = wants
		_h_shape = str(w._shape)


func _client_tally() -> void :
	var walkers: = 0
	var wants: = 0
	var hull: Vehicle = _ca_hull if _ca_hull != null and is_instance_valid(_ca_hull) else null
	var far: = 0.0
	if hull == null:
		return
	for s in _seen:
		if not is_instance_valid(s) or s.hull_body == null or s.hull_body.hull != hull:
			continue
		walkers += 1
		if s.hull_body.wanted():
			wants += 1
		far = maxf(far, _flat(s.global_position, hull.global_position))
	_c_walkers = maxi(_c_walkers, walkers)
	_c_wants = maxi(_c_wants, wants)
	if hull != null and is_instance_valid(hull):
		_c_card = maxi(_c_card, card(hull))
		if _c_start == Vector3.INF:
			_c_start = hull.global_position
		var d: = _flat(hull.global_position, _c_start)
		_c_moved = maxf(_c_moved, d)




		if d > 9.0 and walkers > 0:
			var ms: = Time.get_ticks_msec()
			if _c_far_t0 == 0:
				_c_far_t0 = ms
			if ms - _c_far_t0 < 12000:
				_c_far = maxf(_c_far, far)
				_c_n += 1


func test_report(r: Dictionary) -> void :
	if not test_on:
		return
	r["hullwalk"] = {"states": _c_states, "walkers": _c_walkers, "wants": _c_wants, "moved": _c_moved, 
		"far": _c_far, "n": _c_n, "card": _c_card, 
		"b_offer": _cb_offer, "b_sent": _cb_sent, "b_n": _cb_n, "b_walkers": _cb_walkers, "b_out": _cb_out, 
		"b_step": _cb_step}


func test_finish(last: Dictionary) -> int:
	if not test_on:
		return 0
	var fails: = 0
	for line in _said:
		fails += ng._test_check(false, "THE WALK BEHIND: %s" % line)
	var tr: Dictionary = last.get("hullwalk", {})
	if tr.is_empty():
		return fails + ng._test_check(false, "THE WALK BEHIND: the joiner's report holds nothing of it")





	fails += ng._test_check(_h_men >= 5 and _h_moved > 12.0 and _h_moved >= 0.8 * _h_allow - 2.5
			and _h_speed <= HULL_WALK.PACE + 0.1 and _h_lone < 0.5 and _h_held <= HULL_WALK.STRAGGLE + 1.0, 
		"THE WALK BEHIND: on the host the tank drives at the walk's pace with its men (%d men, %.1f m of the %.1f m the walk allowed it, %.2f m/s at most, stood for a man %.1f s)"
		%[_h_men, _h_moved, _h_allow, _h_speed, _h_held])
	fails += ng._test_check(int(tr.get("states", 0)) > 20 and int(tr.get("walkers", 0)) >= _h_men - 1, 
		"THE WALK BEHIND: the joiner is told who walks with it (%d of the host's %d, %d states)" % [
		int(tr.get("walkers", 0)), _h_men, int(tr.get("states", 0))])
	fails += ng._test_check(float(tr.get("moved", 0.0)) > 12.0 and int(tr.get("n", 0)) > 10
			and float(tr.get("far", 99.0)) <= _h_gap + 2.5, 
		"THE WALK BEHIND: on the joiner's screen they keep to it as it drives (the hull %.1f m, a man %.1f m from it at most; the host's %.1f m)"
		%[float(tr.get("moved", 0.0)), float(tr.get("far", 99.0)), _h_gap])
	fails += ng._test_check(_h_wants == 0 or int(tr.get("wants", 0)) >= 1, 
		"THE WALK BEHIND: the hands on its plate reach the joiner (%d at once at most; the host's %d)" % [
		int(tr.get("wants", 0)), _h_wants])
	fails += ng._test_check(int(tr.get("card", 0)) >= 1, 
		"THE WALK BEHIND: the joiner's hull card can say whose pace it goes at (told %s)" % [
		["nothing", "AT THE MEN'S PACE", "WAITING FOR ITS MEN"][clampi(int(tr.get("card", 0)), 0, 2)]])

	var bn: int = _b_men.size()


	fails += ng._test_check(bool(tr.get("b_offer", false)) and bool(tr.get("b_sent", false)) and bn >= 3
			and _hb_men >= bn - 1 and _hb_hand and (_hb_moved > 6.0 or _hb_undriven > 6.0)
			and _hb_speed <= HULL_WALK.PACE + 0.1, 
		"THE WALK BEHIND: the joiner's own TAKE COVER is offered on its screen and carried out on the host (%d of its %d men behind its tank by its hand, the tank %.1f m at %.2f m/s at most, nobody at its sticks %.1f s; offered %s, sent %s)"
		%[_hb_men, bn, _hb_moved, _hb_speed, _hb_undriven, str(tr.get("b_offer", false)), str(tr.get("b_sent", false))])
	fails += ng._test_check(int(tr.get("b_walkers", 0)) >= maxi(bn - 1, 1), 
		"THE WALK BEHIND: on the joiner's own screen its men walk with that tank (%d of %d)" % [
		int(tr.get("b_walkers", 0)), bn])
	fails += ng._test_check(_hb_gone_at > 6.0 and _hb_ordered >= maxi(bn - 1, 1) and bool(tr.get("b_out", false)), 
		"THE WALK BEHIND: the joiner's next order takes them out of it (the walk over on the host %.1f s after it began, %d of %d men with the new order; out of it on its screen %s)"
		%[_hb_gone_at, _hb_ordered, bn, str(tr.get("b_out", false))])
	return fails
