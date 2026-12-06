extends RefCounted























































static var enabled: = not UserArgs.args.has("--nobanter")


const LOOK_EVERY: = 0.2

const LOOK_STALE: = 1.0



const PROMO_WAIT: = 120.0
const PROMO_CHEER_WAIT: = 14.0

const QUIET_STRESS: = 0.2


const PROMO_CMD_GRADE: = 2
const PROMO_CMD_REST: = 25.0


const ADDRESS_CHANCE: = 0.3
const ALL_CHANCE: = 0.25
const HQ_ADDRESS_CHANCE: = 0.45
const PLAYER_ADDRESS_CHANCE: = 0.3
const ADDRESS_STRESS: = 0.6


const GREET_REST: = 20.0
const SQUAD_TALK_STRESS: = 0.5


const CLOSE_NEAR: = 30.0
const CLOSE_AFTER: = 2.4
const CLOSE_REST: = 25.0
const LAUGH_CHANCE: = 0.3
const LAUGH_ASK_CHANCE: = 0.6


const RPG_NEAR: = 90.0
const ROCKET_OUT_CHANCE: = 0.35


const SPAM_SELECTS: = 3
const SPAM_SELECT_S: = 3.5
const SPAM_GAP: = 0.3

const SPAM_MOVES: = 5
const SPAM_MOVE_S: = 6.0
const SPAM_MOVE_CHANCE: = 0.35


const RIDE_ASK_AFTER: = 22.0
const RIDE_ASK_CHANCE: = 0.6
const ALMOST_NEAR: = 110.0
const ALMOST_DRIVEN: = 150.0
const ALMOST_REPLY_CHANCE: = 0.45
const RIDE_HIT_REST: = 18.0


const RIDE_SPEED: = 1.5
const RIDE_AGAIN: = 25.0


const PAIR_CHANCE: = 0.7
const TOO_EASY_CHANCE: = 0.35
const THINK_CHANCE: = 0.3






const PROMO: = [
	[&"rank_private", &"rank_soldier", &"rank_corporal", &"rank_sergeant", &"rank_sergeant"], 
	[&"rank_private", &"rank_corporal", &"rank_sergeant", &"rank_sergeant", &"rank_sergeant"], 
	[&"rank_soldier", &"rank_soldier", &"rank_soldier", &"rank_soldier", &"rank_commander"], 
]
const ADDRESS: = [
	[&"rank_private", &"rank_private", &"rank_corporal", &"rank_sergeant", &"rank_sergeant"], 
	[&"rank_private", &"rank_corporal", &"rank_sergeant", &"rank_sergeant", &"rank_sergeant"], 
	[&"rank_soldier", &"rank_soldier", &"rank_soldier", &"rank_soldier", &"rank_commander"], 
]


const AIR: = [
	[&"rank_2lt", &"rank_1lt", &"rank_captain", &"rank_major", &"rank_colonel"], 
	[&"rank_lt", &"rank_1lt", &"rank_captain", &"rank_major", &"rank_colonel"], 
	[&"rank_soldier", &"rank_soldier", &"rank_soldier", &"rank_soldier", &"rank_commander"], 
]


const TO_LEADER: = [&"set", &"in_position", &"team_set", &"clear_reply", &"lost", &"who", 
	&"c_object_open", &"c_object_cover", &"c_object_near", &"c_object_both", &"c_accept", &"c_ack", 
	&"urge_push", &"urge_back", &"regroup_ok", &"cant_reach", &"handup_ack"]
const TO_MAN: = [&"c_overrule", &"c_wait", &"pinned_reply", &"urge_hold", &"urge_back_reply", 
	&"lost_reply", &"urge_hold_order"]
const TO_ALL: = [&"regroup", &"sq_lead", &"sq_mount", &"sq_spread", &"sq_file", &"team_go", &"assault"]

const QA: = [
	[&"q_how", &"a_how", false], [&"q_heard", &"a_heard", false], [&"q_plan", &"a_plan", true], 
	[&"q_lucky", &"a_lucky", false], [&"q_hey", &"a_hey", false], 
]

const NAMED: = ["Sir", "Commander", "Sargent", "Mam", "Agent"]

var chatter = null

var _seen: = {}

var _promos: = {}

var _cheer_at: = {}

var _greeted: = {}
var _close: Array = []
var _sel_t: Array = []
var _move_t: Array = []
var _held_key: = ""
var _look_at: = - INF
var _cmd_promo_at: = - INF

var said: = {}
var promos_seen: = 0


func _init(c) -> void :
	chatter = c


func clear() -> void :
	_seen.clear()
	_promos.clear()
	_cheer_at.clear()
	_greeted.clear()
	_close.clear()
	_sel_t.clear()
	_move_t.clear()
	_held_key = ""


func _count(moment: StringName) -> void :
	said[moment] = int(said.get(moment, 0)) + 1






static func rank_word(faction: int, trade: int, grade: int, promo: = true) -> StringName:
	var f: = clampi(faction, 0, PROMO.size() - 1)
	var g: = clampi(grade, 0, Veterancy.GRADES - 1)
	if trade == ServiceRecord.Trade.AIR:
		return AIR[f][g]
	return (PROMO if promo else ADDRESS)[f][g]



func player_word() -> StringName:
	return &"rank_general" if chatter.game.get("campaign") != null else &"rank_commander"



func leader_word(sq) -> StringName:
	var L = chatter._leader_body(sq, null)
	if L == null or not (L is Soldier) or L.record == null:
		return &""
	return rank_word(int(L.record.faction), int(L.record.trade), int(L.record.grade), false)





func address(who, bank: StringName, sq, prio: int) -> Dictionary:
	if not enabled or sq == null or not is_instance_valid(sq) or prio >= 4\
	or chatter.stress_of(sq) > ADDRESS_STRESS:
		return {}
	var lead = chatter._leader_body(sq, null)
	var is_lead: bool = lead != null and lead == who
	var word: = &""
	if TO_LEADER.has(bank) and not is_lead:
		if chatter._rng.randf() < ADDRESS_CHANCE:
			word = leader_word(sq)
	elif TO_MAN.has(bank) and is_lead:
		if chatter._rng.randf() < ADDRESS_CHANCE:
			word = &"rank_soldier"
	elif TO_ALL.has(bank) and is_lead:
		if chatter._rng.randf() < ALL_CHANCE:
			word = &"rank_soldiers"
	if word == &"":
		return {}
	_count(word)
	return {"first": word}



func hq_address(sq) -> Dictionary:
	if not enabled or sq == null or not is_instance_valid(sq)\
	or chatter._rng.randf() > HQ_ADDRESS_CHANCE:
		return {}
	var w: = leader_word(sq)
	if w == &"":
		return {}
	_count(w)
	return {"first": w}







func promoted(rec, s) -> void :
	if not enabled or rec == null or not chatter._side_ok(int(rec.team)):
		return
	promos_seen += 1
	var now: float = chatter._now()
	var sq = chatter._squad_of(s) if s != null and is_instance_valid(s) else null
	if sq != null and chatter._listen.has(sq) and chatter._listen_net != RadioChatter.Net.COMMAND:
		var id: int = sq.get_instance_id()
		if not _promos.has(id):
			_promos[id] = []
		(_promos[id] as Array).append({"rec": rec, "body": weakref(s), "sq": weakref(sq), "at": now, 
			"quiet_at": -1.0})
		return
	if chatter._listen_net != RadioChatter.Net.COMMAND:
		return
	if int(rec.trade) != ServiceRecord.Trade.AIR and int(rec.grade) < PROMO_CMD_GRADE:
		return
	if now - _cmd_promo_at < PROMO_CMD_REST:
		return
	_cmd_promo_at = now
	var team: = int(rec.team)
	var extra: = _praise(rec)
	extra.merge({"hq": true, "team": team, "follow": true})
	if s != null and is_instance_valid(s) and not s.dead:
		extra["next"] = [chatter.cast.man_voice(s), &"promo_thanks", s, sq, {"wind": 0.4}]
	chatter._queue_line(RadioCast.hq(team), StringName(extra["praise"]), 2, null, null, now, extra)
	_count(&"promo_hq")




func general_promoted(word: StringName) -> void :
	if not enabled:
		return
	var c = chatter.game.get("campaign")
	var side: int = int(c.player_side) if c != null else int(chatter.game.get("player_team"))
	chatter._queue_line(RadioCast.hq(side), &"promo", 3, null, null, chatter._now(), 
		{"hq": true, "team": side, "then": word, "follow": true})
	_count(&"promo_general")




func _praise(rec) -> Dictionary:
	var word: = rank_word(int(rec.faction), int(rec.trade), int(rec.grade), true)
	if word == &"rank_sergeant" and chatter._rng.randf() < 0.5:
		return {"praise": &"promo_sergeant"}
	return {"praise": &"promo", "then": word}




func _say_promo(sq, p: Dictionary, now: float, by = null) -> void :
	var rec = p.rec
	var man = (p.body as WeakRef).get_ref()
	if man != null and ( not is_instance_valid(man) or man.dead):
		man = null
	var who = by if by != null and is_instance_valid(by) else chatter._leader_body(sq, null)
	if who == null or who == man:
		who = _someone(sq, [man], Vector3.INF)
	if who == null:
		return
	var extra: = _praise(rec)
	extra["follow"] = true
	if man != null:
		extra["next"] = [chatter.cast.man_voice(man), &"promo_thanks", man, sq, {}]
	chatter._queue_line(chatter.cast.man_voice(who), StringName(extra["praise"]), 3, who, sq, now, extra)
	_count(&"promo")




func on_cheer(who, bank: StringName) -> bool:
	if not enabled:
		return false
	var sq = chatter._squad_of(who)
	if sq == null:
		return false
	var id: int = sq.get_instance_id()
	var now: float = chatter._now()
	if bank == &"sq_cheer_ack":
		return now - float(_cheer_at.get(id, - INF)) < 4.0
	var list: Array = _promos.get(id, [])
	if list.is_empty():
		return false
	var p: Dictionary = list.pop_front()
	if list.is_empty():
		_promos.erase(id)
	_cheer_at[id] = now
	_say_promo(sq, p, now, who)
	return true


func _tick_promos(now: float) -> void :
	for id in _promos.keys():
		var keep: Array = []
		for p: Dictionary in _promos[id]:
			var sq = (p.sq as WeakRef).get_ref()
			if sq == null or not is_instance_valid(sq) or now - float(p.at) > PROMO_WAIT:
				continue
			if not chatter._listen.has(sq) or not _quiet_now(sq):
				p.quiet_at = -1.0
				keep.append(p)
				continue
			if float(p.quiet_at) < 0.0:
				p.quiet_at = now
			if now - float(p.quiet_at) < PROMO_CHEER_WAIT:
				keep.append(p)
				continue
			_say_promo(sq, p, now)
		if keep.is_empty():
			_promos.erase(id)
		else:
			_promos[id] = keep


func _quiet_now(sq) -> bool:
	return chatter.stress_of(sq) < QUIET_STRESS and not (sq.has_method("in_contact") and sq.in_contact())






func tick(now: float) -> void :
	if not enabled:
		return
	if not _promos.is_empty():
		_tick_promos(now)
	if not _close.is_empty():
		_tick_close(now)
	if now - _look_at < LOOK_EVERY:
		return
	_look_at = now
	if chatter._listen_net == RadioChatter.Net.COMMAND:
		return
	for sq in chatter._listen:
		if sq != null and is_instance_valid(sq) and sq is Squad and chatter._side_ok(int(sq.team)):
			_look(sq, now)


func _look(sq, now: float) -> void :
	var id: int = sq.get_instance_id()
	var e: Dictionary = _seen.get(id, {})
	var first: bool = e.is_empty() or now - float(e.get("t", - INF)) > LOOK_STALE


	var men: = {}
	for m in sq.members:
		if not is_instance_valid(m):
			continue
		var b = m.body
		if b != null and is_instance_valid(b) and not b.dead and not b.surrendered:
			men[b.get_instance_id()] = bool(b.downed)
	var lead = chatter._leader_body(sq, null)
	var lead_id: int = lead.get_instance_id() if lead != null else 0
	if first or int(e.get("said_lead", 0)) == 0:
		e.said_lead = lead_id
	elif chatter.stress_of(sq) < SQUAD_TALK_STRESS:
		var old: Dictionary = e.men
		var done: = false

		for bid in men:
			if not old.has(bid) and not bool(men[bid]):
				done = _welcome(sq, instance_from_id(bid), now)
				break

		if not done:
			for bid in men:
				if old.has(bid) and bool(old[bid]) and not bool(men[bid]):
					done = _back_up(sq, instance_from_id(bid), now)
					break



		if not done and lead_id != 0 and lead_id != int(e.said_lead) and _leader_changed(sq, lead, int(e.said_lead))\
		and _new_leader(sq, lead, now):
			e.said_lead = lead_id
	_ride(sq, e, now, first)
	e.t = now
	e.men = men
	_seen[id] = e


func _welcome(sq, man, now: float) -> bool:
	if man == null or not is_instance_valid(man) or not chatter._rested(sq, &"_welcome", GREET_REST, now):
		return false
	var lead = chatter._leader_body(sq, null)
	var who = lead if lead != null and lead != man else _someone(sq, [man], man.global_position)
	if who == null:
		return false
	chatter._queue_line(chatter.cast.man_voice(who), &"welcome", 1, who, sq, now, {"follow": true, 
		"next": [chatter.cast.man_voice(man), &"joined", man, sq, {}]})
	_count(&"welcome")
	return true


func _back_up(sq, man, now: float) -> bool:
	if man == null or not is_instance_valid(man) or not chatter._rested(sq, &"_back", GREET_REST, now):
		return false
	var who = _someone(sq, [man], man.global_position)
	if who == null:
		return false
	chatter._queue_line(chatter.cast.man_voice(who), &"welcome_back", 2, who, sq, now, {"follow": true, 
		"next": [chatter.cast.man_voice(man), &"back_up", man, sq, {}]})
	_count(&"welcome_back")
	return true



func _leader_changed(sq, lead, was_id: int) -> bool:
	var was = instance_from_id(was_id)
	if was == null or not is_instance_valid(was) or not (was is Soldier) or was.dead or was.downed\
	or chatter._squad_of(was) != sq:
		return true
	return lead is Soldier and lead.record != null and was.record != null\
	and int(lead.record.grade) > int(was.record.grade)


func _new_leader(sq, lead, now: float) -> bool:
	if not chatter._rested(sq, &"_lead", GREET_REST, now):
		return false
	var who = _someone(sq, [lead], lead.global_position)
	var extra: = {"follow": true}
	if who != null:
		extra["next"] = [chatter.cast.man_voice(who), &"lead_ok", who, sq, {}]
	chatter._queue_line(chatter.cast.man_voice(lead), &"lead_new", 2, lead, sq, now, extra)
	_count(&"lead_new")
	return true




func _someone(sq, not_them: Array, near: Vector3):
	var best = null
	var best_d: = INF
	var pool: Array = []
	for m in sq.alive():
		var b = m.body
		if b == null or not is_instance_valid(b) or b.dead or b.downed or not_them.has(b):
			continue
		if near == Vector3.INF:
			pool.append(b)
			continue
		var d: float = b.global_position.distance_squared_to(near)
		if d < best_d:
			best_d = d
			best = b
	if near == Vector3.INF and not pool.is_empty():
		return pool[chatter._rng.randi() % pool.size()]
	return best





func _hull_of(sq) -> Vehicle:
	for m in sq.alive():
		var b = m.body
		if b != null and is_instance_valid(b) and b.carrier != null and is_instance_valid(b.carrier)\
		and b.carrier.heli == null:
			return b.carrier
	return null


func _aboard(sq, v: Vehicle) -> int:
	var n: = 0
	for m in sq.alive():
		if m.body != null and is_instance_valid(m.body) and m.body.carrier == v:
			n += 1
	return n




func _ride_goal(sq) -> Vector3:
	var d = sq.get("drill")
	if d == null or not is_instance_valid(d):
		return Vector3.INF
	var drop = d.get("_mech_drop")
	if drop is Vector3 and drop != Vector3.INF:
		return drop
	var to = d.get("_ride_to")
	return to if to is Vector3 else Vector3.INF


func _ride(sq, e: Dictionary, now: float, first: bool) -> void :
	var v: = _hull_of(sq)
	var was: Vehicle = null
	if is_instance_valid(e.get("v")):
		was = e.get("v")
	if v == null and was != null:
		v = was
	if v == null:
		e.erase("v")
		e.ride = false
		e.speed = 0.0
		return
	var pos: Vector3 = v.global_position
	var dt: float = now - float(e.get("t", now))
	var speed: = 0.0
	if was == v and dt > 0.01 and e.has("v_pos"):
		speed = Vector2(pos.x - (e.v_pos as Vector3).x, pos.z - (e.v_pos as Vector3).z).length() / dt
	var aboard: = _aboard(sq, v)
	var hp: = float(v.hp)
	var riding: bool = bool(e.get("ride", false))
	if first or was != v:


		riding = false
		e.ride_seen = now
		e.ride_t = now
		e.ride_from = pos
		e.asked = false
		e.almost = false
	elif not riding and aboard * 2 >= maxi(sq.alive().size(), 1) and speed > RIDE_SPEED\
	and now - float(e.get("doors_t", - INF)) > RIDE_AGAIN:
		riding = true
		e.ride_t = now
		e.ride_from = pos
		e.asked = false
		e.almost = false
		if now - float(e.get("ride_seen", - INF)) > 1.0:
			_ride_in(sq, now)
	elif riding:

		e.most = maxi(int(e.get("most", 0)), aboard)
		if aboard == 0 or (int(e.most) - aboard >= 2 and speed < RIDE_SPEED):
			riding = false
			e.most = 0

			e.doors_t = now
			_good_luck(sq, v, now)
		else:
			if hp < float(e.get("hp", hp)) - 0.5:
				_ride_hit(sq, v, now)
			if not bool(e.asked) and now - float(e.ride_t) > RIDE_ASK_AFTER:
				if _quiet_now(sq):
					e.asked = true
					if chatter._rng.randf() < RIDE_ASK_CHANCE:
						_ride_ask(sq, v, now)
				elif RadioChatter.debug and int(now) % 5 == 0:
					print("[radio] banter: the ride's question waits (stress %.2f, contact %s)" % [
						chatter.stress_of(sq), str(sq.in_contact())])
			var goal: = _ride_goal(sq)
			if not bool(e.almost) and goal != Vector3.INF\
			and Vector2(goal.x - pos.x, goal.z - pos.z).length() < ALMOST_NEAR\
			and (e.ride_from as Vector3).distance_to(pos) > ALMOST_DRIVEN:
				e.almost = true
				_almost(sq, v, now)
	e.ride = riding
	e.v = v
	e.v_pos = pos
	e.hp = hp
	e.aboard = aboard
	e.speed = speed


func _rider(sq, v: Vehicle):
	var pool: Array = []
	var lead = chatter._leader_body(sq, null)
	for m in sq.alive():
		var b = m.body
		if b != null and is_instance_valid(b) and b.carrier == v and b != lead:
			pool.append(b)
	return pool[chatter._rng.randi() % pool.size()] if not pool.is_empty() else null



func _crew() -> Dictionary:
	return {"rumble": 1.0, "wind": 0.0}


func _ride_in(sq, now: float) -> void :
	var lead = chatter._leader_body(sq, null)

	var mounted: = float(chatter._rests.get("%d|%s" % [sq.get_instance_id(), &"ack_mount"], - INF))
	if lead == null or now < mounted + 6.0 or not chatter._rested(sq, &"_ride_in", 30.0, now):
		return
	var extra: = {}
	if chatter._rng.randf() < ALL_CHANCE:
		extra["first"] = &"rank_soldiers"
	chatter._queue_line(chatter.cast.man_voice(lead), &"ride_in", 2, lead, sq, now, extra)
	_count(&"ride_in")


func _ride_ask(sq, v: Vehicle, now: float) -> void :
	var who = _rider(sq, v)
	var lead = chatter._leader_body(sq, null)
	if who == null or lead == null:
		return
	chatter._queue_line(chatter.cast.man_voice(who), &"ride_ask", 1, who, sq, now, {"follow": true, 
		"next": [chatter.cast.man_voice(lead), &"ride_tell", lead, sq, {}]})
	_count(&"ride_ask")


func _almost(sq, v: Vehicle, now: float) -> void :
	var extra: = _crew()
	extra["follow"] = true
	var who = _rider(sq, v)
	if who != null and chatter._rng.randf() < ALMOST_REPLY_CHANCE:
		extra["next"] = [chatter.cast.man_voice(who), &"almost_reply", who, sq, {}]
	chatter._queue_line(chatter.cast.hull_voice(v), &"almost_there", 2, v, sq, now, extra)
	_count(&"almost_there")


func _ride_hit(sq, v: Vehicle, now: float) -> void :
	if not chatter._rested(sq, &"_ride_hit", RIDE_HIT_REST, now):
		return
	var who = _rider(sq, v)
	if who == null:
		return
	chatter._queue_line(chatter.cast.man_voice(who), &"ride_hit", 3, who, sq, now, {"follow": true})
	_count(&"ride_hit")


func _good_luck(sq, v: Vehicle, now: float) -> void :
	if v == null or not is_instance_valid(v) or v.dead or not chatter._rested(sq, &"_luck", 30.0, now):
		return
	var extra: = _crew()
	extra["follow"] = true
	chatter._queue_line(chatter.cast.hull_voice(v), &"good_luck", 3, v, sq, now, extra)
	_count(&"good_luck")






func heard(from, at: Vector3, kind: int) -> void :
	if not enabled or chatter._listen.is_empty() or chatter._listen_net == RadioChatter.Net.COMMAND:
		return
	if kind == Game.Sfx.ROCKET:
		if from != null and is_instance_valid(from) and from is Soldier:
			_rocket(from, at)
		return
	if kind == Game.Sfx.BLAST or kind == Game.Sfx.BOMB or kind == Game.Sfx.MORTAR:
		_blast(at)


func _rocket(from: Soldier, at: Vector3) -> void :
	var now: float = chatter._now()
	for sq in chatter._listen:
		if sq == null or not is_instance_valid(sq):
			continue
		if int(from.team) == int(sq.team):
			if chatter._squad_of(from) == sq and chatter._rng.randf() < ROCKET_OUT_CHANCE:
				chatter._queue_line(chatter.cast.man_voice(from), &"rocket_out", 3, from, sq, now)
				_count(&"rocket_out")
			continue
		var c: Vector3 = chatter._centres.get(sq.get_instance_id(), Vector3.INF)
		var v: = _hull_of(sq)
		var near: bool = c != Vector3.INF and Vector2(c.x - at.x, c.z - at.z).length() < RPG_NEAR
		if not near and v != null:
			near = Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length() < RPG_NEAR
		if not near:
			continue
		var who = _someone(sq, [], at)
		if who == null:
			continue
		var extra: = {}
		if v != null and float((_seen.get(sq.get_instance_id(), {}) as Dictionary).get("speed", 0.0)) > RIDE_SPEED:
			extra["next"] = [chatter.cast.hull_voice(v), &"hang_on", v, sq, _crew()]
		chatter._queue_line(chatter.cast.man_voice(who), &"rpg", 5, who, sq, now, extra)
		_count(&"rpg")
		return


func _up(sq) -> int:
	var n: = 0
	for m in sq.alive():
		if m.body != null and is_instance_valid(m.body) and not m.body.dead and not m.body.downed:
			n += 1
	return n


func _blast(at: Vector3) -> void :
	var now: float = chatter._now()
	for sq in chatter._listen:
		if sq == null or not is_instance_valid(sq):
			continue
		var c: Vector3 = chatter._centres.get(sq.get_instance_id(), Vector3.INF)

		if c == Vector3.INF or Vector2(c.x - at.x, c.z - at.z).length() > CLOSE_NEAR + 40.0:
			continue
		var near: = INF
		for m in sq.alive():
			if m.body != null and is_instance_valid(m.body):
				near = minf(near, Vector2(m.body.global_position.x - at.x, m.body.global_position.z - at.z).length())
		if near > CLOSE_NEAR:
			continue
		for k in _close:
			if (k.sq as WeakRef).get_ref() == sq:
				return
		_close.append({"sq": weakref(sq), "due": now + CLOSE_AFTER, "up": _up(sq), "at": at})


func _tick_close(now: float) -> void :
	var keep: Array = []
	for k in _close:
		if now < float(k.due):
			keep.append(k)
			continue
		var sq = (k.sq as WeakRef).get_ref()
		if sq == null or not is_instance_valid(sq) or not chatter._listen.has(sq) or _up(sq) < int(k.up)\
		or not chatter._rested(sq, &"_close", CLOSE_REST, now):
			continue
		var who = _someone(sq, [], k.at)
		if who == null:
			continue
		var extra: = {"follow": true}
		if chatter._rng.randf() < LAUGH_CHANCE:
			extra["then"] = &"laugh"
			var other = _someone(sq, [who], who.global_position)
			if other != null and chatter._rng.randf() < LAUGH_ASK_CHANCE:
				extra["next"] = [chatter.cast.man_voice(other), &"laugh_ask", other, sq, {"follow": true, 
					"next": [chatter.cast.man_voice(who), &"laugh_answer", who, sq, {}]}]
		chatter._queue_line(chatter.cast.man_voice(who), &"close_call", 3, who, sq, now, extra)
		_count(&"close_call")
	_close = keep






func order_moment(unit: int, act: int, held: Array) -> Array:
	if not enabled or unit != RadioChatter.Unit.INFANTRY or held.is_empty():
		return []
	var ids: Array = []
	for sq in held:
		if is_instance_valid(sq):
			ids.append(sq.get_instance_id())
	ids.sort()
	var key: = str(ids)
	var now: float = chatter._now()
	if key != _held_key:
		_held_key = key
		_sel_t.clear()
		_move_t.clear()
	if act == RadioChatter.Act.SELECT:
		if not _sel_t.is_empty() and now - float(_sel_t.back()) < SPAM_GAP:
			return []
		_sel_t.append(now)
		_sel_t = _sel_t.filter( func(t): return now - float(t) <= SPAM_SELECT_S)
		if _sel_t.size() >= SPAM_SELECTS:
			_count(&"select_spam")
			return [&"select_spam", &"annoyed" if _sel_t.size() >= SPAM_SELECTS + 2 else &""]
		return []
	_sel_t.clear()
	_move_t.append(now)
	_move_t = _move_t.filter( func(t): return now - float(t) <= SPAM_MOVE_S)
	if _move_t.size() < SPAM_MOVES or chatter._rng.randf() > SPAM_MOVE_CHANCE:
		return []
	for sq in held:
		if is_instance_valid(sq) and not _quiet_now(sq):
			return []
	_move_t.clear()
	_count(&"move_spam")
	return [&"move_spam", &"annoyed" if chatter._rng.randf() < 0.5 else &""]



func player_address() -> Dictionary:
	if not enabled or chatter._rng.randf() > PLAYER_ADDRESS_CHANCE:
		return {}
	var w: = player_word()
	_count(w)
	return {"then": w, "then_named": true}






func after_talk(who, bank: StringName, sq) -> void :
	if not enabled or sq == null or bank != &"clear" or chatter._rng.randf() > TOO_EASY_CHANCE:
		return
	var other = _someone(sq, [who], who.global_position if who != null else Vector3.INF)
	if other == null:
		return
	chatter._queue_line(chatter.cast.man_voice(other), &"too_easy", 1, other, sq, chatter._now() + 0.01, 
		{"follow": true})
	_count(&"too_easy")





func quiet(sq, now: float) -> bool:
	if not enabled or sq == null or not is_instance_valid(sq) or chatter._rng.randf() > PAIR_CHANCE:
		return false
	var lead = chatter._leader_body(sq, null)
	var asker = _someone(sq, [lead], Vector3.INF)
	if asker == null:
		return false
	var q: StringName
	var a: StringName
	var answerer = null
	var greet: = _greeting(sq)
	if greet != &"":
		q = greet
		a = greet if chatter._rng.randf() < 0.6 else &"a_hey"
		answerer = _someone(sq, [asker], asker.global_position)
	else:
		var row: Array = QA[chatter._rng.randi() % QA.size()]
		q = row[0]
		a = row[1]
		answerer = lead if bool(row[2]) and lead != null else _someone(sq, [asker], asker.global_position)
	if answerer == null:
		return false
	var ans: = {}
	if a == &"a_plan" and chatter._rng.randf() < THINK_CHANCE:
		ans["pre_moment"] = &"thinking"
	chatter._queue_line(chatter.cast.man_voice(asker), q, 1, asker, sq, now, {"follow": true, 
		"next": [chatter.cast.man_voice(answerer), a, answerer, sq, ans]})
	_count(q)
	return true



func _greeting(sq) -> StringName:
	var c = chatter.game.get("campaign")
	if c == null or c.get("war") == null:
		return &""
	var h: float = c.war.hour()
	var part: = &"greet_night"
	if h >= 5.0 and h < 12.0:
		part = &"greet_morning"
	elif h >= 12.0 and h < 18.0:
		part = &"greet_day"
	elif h >= 18.0 and h < 22.0:
		part = &"greet_evening"
	var id: int = sq.get_instance_id()
	if _greeted.get(id, &"") == part:
		return &""
	_greeted[id] = part
	return part



func line() -> String:
	var n: = 0
	for k in said:
		n += int(said[k])
	return "banter=%d promos_waiting=%d" % [n, _promos.size()]
