class_name LorryRide
extends RefCounted


const HIS_WORD: = preload("res://scripts/modes/campaign_his_word.gd")





























const PICK_R: = 45.0

const GOAL_NEAR: = 160.0


const LEVEL: = 12.0
const PAST: = 30.0

const WALK_LAST: = 120.0

const BOARD_MS: = 30000

const HIS_ORDER: = 6.0

var c = null

var hitch: = {}

var _routed: = {}
var roads_given: = 0

const ROAD_STEP: = 12.0



var _unloading: = {}

var picked: = 0
var carried: = 0
var dropped: = 0
var let_go: = 0


static func on() -> bool:
	return TroopBay.lorry_seats_on


func setup(campaign) -> void :
	c = campaign


func reset() -> void :
	hitch.clear()
	_routed.clear()
	_unloading.clear()



func holds(id: int) -> bool:
	return hitch.has(id)


func tick() -> void :
	if not on() or c == null or c.game == null or c.war == null:
		return
	_step()
	_unload_step()
	_onto_road()
	_look()









func _onto_road() -> void :
	for id in c._men_of.keys():
		if _routed.has(int(id)) or hitch.has(int(id)):
			continue
		var u: CampaignUnit = c.war.unit(int(id))
		if not _walker(u):
			continue
		var sq = c._squad_of.get(int(id))
		if sq == null or not is_instance_valid(sq) or not (sq.known as Dictionary).is_empty():
			continue
		if c.game.human_team(u.side) and not c._live.on_record(u, sq):
			continue
		var f: = _fob_for(u)
		if f.is_empty():
			continue
		_routed[int(id)] = true
		var r: PackedVector2Array = f.get("route", PackedVector2Array())
		if r.size() < 2:
			continue
		var mid: Vector2 = c.front.front_of(c.live, sq.centre())
		var ni: = 0
		var nd: = INF
		for i in r.size():
			var d: = r[i].distance_to(mid)
			if d < nd:
				nd = d
				ni = i
		var via: = PackedVector2Array()
		var last: = Vector2.INF
		for i in range(ni, r.size()):
			if last == Vector2.INF or r[i].distance_to(last) >= ROAD_STEP or i == r.size() - 1:
				via.append(r[i])
				last = r[i]
		if via.size() < 2:
			continue
		u.via = via
		u.by_road = true
		c._live._road_end.erase(u.id)
		roads_given += 1



func _walker(u: CampaignUnit) -> bool:
	return u != null and u.live and not u.empty() and u.hulls.is_empty() and not u.air\
	and u.goal != Vector2.INF and u.order == CampaignUnit.Order.MOVE



func _fob_for(u: CampaignUnit) -> Dictionary:
	var best: = {}
	var best_d: = GOAL_NEAR
	for f in c.war.fobs:
		if int(f.side) != u.side or float(f.built) < 1.0:
			continue
		var d: = (f.pos as Vector2).distance_to(u.goal)
		if d < best_d:
			best_d = d
			best = f
	return best



func _step() -> void :
	for id in hitch.keys():
		var e: Dictionary = hitch[id]
		var u: CampaignUnit = c.war.unit(int(id))
		var truck = e.truck
		var sq = c._squad_of.get(int(id))
		var men: Array = (c._men_of.get(int(id), []) as Array).filter(
			func(b): return is_instance_valid(b) and not b.dead and not b.downed)
		var aboard: = 0
		for b in men:
			if b.carrier != null:
				aboard += 1
		if u == null or u.empty() or men.is_empty():
			_release(int(id), e, false, "the men gone")
			continue



		if not is_instance_valid(truck) or truck.dead or truck.bay == null:
			hitch.erase(id)
			var fob: Dictionary = c.war.logistics.fob(int(e.get("fob", -1)))
			var near: bool = not fob.is_empty() and c.front.front_of(c.live, sq.centre() if sq != null and is_instance_valid(sq)\
			else (men[0] as Node3D).global_position).distance_to(fob.pos) < WALK_LAST
			if aboard == 0 and String(e.phase) != "board" and near:
				dropped += 1
				if CampaignLive.road_trace:
					print("[lorryride] unit %d put down at its FOB (the lorry gone after them)" % int(id))
			else:
				let_go += 1
				if CampaignLive.road_trace:
					print("[lorryride] unit %d let go (its lorry gone), phase %s, %d still aboard" % [int(id), String(e.phase), aboard])
			if not bool(e.get("handed", false)):
				c._live.hand(u)
			continue
		match String(e.phase):
			"board":
				if _his(u, sq, e) or SimClock.ms() - int(e.t) > BOARD_MS:
					_release(int(id), e, true, "his order" if _his(u, sq, e) else "boarding too long")
					continue

				var climbing: = false
				for b in men:
					if truck.bay._moving.has(b):
						climbing = true
				if aboard >= men.size() and not climbing:
					e.phase = "ride"
					carried += 1
					_drive_on(truck)
					if CampaignLive.road_trace:
						print("[lorryride] unit %d all %d aboard in %.1f s; on to its FOB" % [int(id), aboard, 
							float(SimClock.ms() - int(e.t)) * 0.001])
				else:

					var yields: bool = HIS_WORD.yields(c, u)
					for b in men:
						if b.carrier == null:
							truck.bay.order_aboard(b, true, yields)
			"ride":



				if truck.has_meta(&"lorry_out") and not bool(e.get("handed", false)):
					e.handed = true
					c._live.hand(u)
					if sq != null and is_instance_valid(sq):
						e.at = sq.cmd_at
				elif _his(u, sq, e):
					_release(int(id), e, true, "his order")
					continue
				if aboard == 0:

					e.phase = "drop"
			"drop":
				if aboard == 0:
					dropped += 1
					hitch.erase(id)
					if CampaignLive.road_trace:
						print("[lorryride] unit %d put down at its FOB" % int(id))
					_let_lorry_go(truck)
					if not bool(e.get("handed", false)):
						c._live.hand(u)





func _his(u: CampaignUnit, sq, e: Dictionary) -> bool:



	if HIS_WORD.on and HIS_WORD.unit_clicked_since(c, u, int(e.get("t", 0))):
		return true
	return sq != null and is_instance_valid(sq) and c._live._in_hand(u, sq)\
	and Vector2(sq.cmd_at.x - (e.at as Vector3).x, sq.cmd_at.z - (e.at as Vector3).z).length() > HIS_ORDER



func _drive_on(truck) -> void :
	for id in hitch:
		var e: Dictionary = hitch[id]
		if e.truck == truck and String(e.phase) == "board":
			return
	var m: = _lorry_of(truck)
	if not m.is_empty():
		truck.order_to(m.exit)




func _release(id: int, e: Dictionary, down: bool, why: = "") -> void :
	hitch.erase(id)
	let_go += 1
	if CampaignLive.road_trace:
		print("[lorryride] unit %d let go (%s), phase %s" % [id, why, String(e.get("phase", ""))])
	var truck = e.truck
	if is_instance_valid(truck) and not truck.dead and truck.bay != null:
		var mine: = false
		for b in c._men_of.get(id, []):
			if is_instance_valid(b) and (b.carrier == truck or truck.bay.claimed.has(b)):
				mine = true
		if mine:
			truck.bay.release_claims()
			if down and truck.bay.aboard() > 0:

				truck.stop()
				truck.bay.unload()
				_unloading[truck.get_instance_id()] = truck
				return
		_drive_on(truck)
		_let_lorry_go(truck)






func _unload_step() -> void :
	for k in _unloading.keys():
		var truck = _unloading[k]
		if not is_instance_valid(truck) or truck.dead or truck.bay == null:
			_unloading.erase(k)
			continue
		var bay: TroopBay = truck.bay
		if bay.aboard() > 0 or bay._exit_queue.size() > 0 or bay._moving.size() > 0:
			if truck.has_orders():
				truck.stop()
			continue
		_unloading.erase(k)
		_drive_on(truck)
		_let_lorry_go(truck)




func _let_lorry_go(truck) -> void :
	if not is_instance_valid(truck):
		return
	for id in hitch:
		if hitch[id].truck == truck:
			return
	if truck.bay == null or truck.bay.aboard() == 0:
		truck.remove_meta(&"lorry_ride")



func _lorry_of(truck) -> Dictionary:
	var amb = c.war.system("ambush")
	if amb == null:
		return {}
	for cid in amb._on_map:
		var m: Dictionary = amb._on_map[cid]
		if m.v == truck:
			return m
	return {}





func _look() -> void :
	var amb = c.war.system("ambush")
	if amb == null:
		return
	for cv in c.war.convoys:
		if not cv.has("id") or cv.has("off_map"):
			continue
		var f: Dictionary = c.war.logistics.fob(int(cv.to))
		if f.is_empty():
			continue
		var fp: Vector2 = f.pos
		var m: Dictionary = amb._on_map.get(int(cv.id), {})
		var truck = m.get("v")
		var at: Vector2 = cv.get("at", CampaignLogistics.point_along(cv.route, float(cv.d)))
		if truck != null:

			if not is_instance_valid(truck) or truck.dead or (truck.bay != null and not truck.bay.can_take()):
				continue
			at = c.front.front_of(c.live, truck.global_position)
		var t_left: = at.distance_to(fp)
		if t_left < WALK_LAST:
			continue
		for id in c._men_of.keys():
			if hitch.has(int(id)):
				continue
			var u: CampaignUnit = c.war.unit(int(id))
			if not _walker(u) or u.side != int(cv.side) or u.goal.distance_to(fp) > GOAL_NEAR:
				continue
			var sq = c._squad_of.get(int(id))
			if sq == null or not is_instance_valid(sq) or not (sq.known as Dictionary).is_empty():
				continue

			if c.game.human_team(u.side) and not c._live.on_record(u, sq):
				continue
			var men: Array = (c._men_of.get(int(id), []) as Array).filter(
				func(b): return is_instance_valid(b) and not b.dead and not b.downed)
			if men.is_empty() or men.size() > (truck.bay.free_seats() if truck != null and truck.bay != null else TroopBay.LORRY_CAPACITY):
				continue
			var aboard_any: = false
			for b in men:
				if b.carrier != null:
					aboard_any = true
			if aboard_any:
				continue
			var mid: Vector2 = c.front.front_of(c.live, sq.centre())
			var u_left: = mid.distance_to(fp)
			if u_left < WALK_LAST or t_left > u_left + LEVEL or t_left < u_left - PAST:
				continue
			if mid.distance_to(at) > PICK_R:
				continue
			_pick(amb, cv, f, at, u, sq, men)

			break





func _pick(amb, cv: Dictionary, f: Dictionary, at: Vector2, u: CampaignUnit, sq, men: Array) -> void :
	if not amb._on_map.has(int(cv.id)):
		amb._on_the_map(c, cv, at)
	var m: Dictionary = amb._on_map.get(int(cv.id), {})
	var truck = m.get("v")
	if truck == null or not is_instance_valid(truck) or TroopBay.lorry_bay(truck, c.game) == null:
		return

	m.exit = c.front.local_of(c.live, f.pos)
	m.base = amb.base_for(c, cv, m.exit)
	if m.base != null:
		m.exit = amb.stand_for(c, cv, m.base)
	m.exit_d = float(cv.length)
	m.arrive = true
	truck.set_meta(&"lorry_ride", true)
	truck.stop()
	sq.order_move(sq.centre())


	if c._live._given.has(u.id):
		c._live._given[u.id].cmd_at = sq.cmd_at
		c._live._given[u.id].fos = []

	var yields: bool = HIS_WORD.yields(c, u)
	for b in men:
		truck.bay.order_aboard(b, true, yields)
	hitch[u.id] = {"truck": truck, "fob": int(f.id), "at": sq.cmd_at, "t": SimClock.ms(), "phase": "board"}
	picked += 1
	if CampaignLive.road_trace:
		print("[lorryride] %s (%d men) picked up by convoy %d's lorry, %.0f m from %s" % [u.label, men.size(), int(cv.id), 
			at.distance_to(f.pos), String(f.get("name", "its FOB"))])





static func keeps(truck, toward: Vector3) -> bool:
	if not on() or truck == null or not is_instance_valid(truck) or truck.bay == null:
		return false
	var bay: TroopBay = truck.bay
	if bay.aboard() > 0 and not truck.has_meta(&"lorry_out"):
		truck.set_meta(&"lorry_out", true)
		bay.unload(toward)
	if bay.aboard() > 0 or bay._exit_queue.size() > 0 or bay._moving.size() > 0:
		return true
	if truck.has_meta(&"lorry_out"):
		truck.remove_meta(&"lorry_out")
	return false
