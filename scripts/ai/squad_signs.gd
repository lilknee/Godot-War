class_name SquadSigns
extends RefCounted



















static var on: bool = not UserArgs.args.has("--nosignwords")


const GAP: = 5.0
const SHARE: = 0.9
const RUNS: = 2.6

const ANSWER: = Vector2(0.9, 1.6)
const ANSWER_SHARE: = 0.55
const ANSWER_FAR: = 22.0



const FOR: = {

	&"sq_lead": [SignTake.ON_ME, SignTake.ASSEMBLE], &"sq_spread": [SignTake.WEDGE, SignTake.LINE, SignTake.DISTANCE], 
	&"sq_file": [SignTake.SINGLE_FILE, SignTake.DOUBLE_FILE], 
	&"sq_firm": [SignTake.STOP, SignTake.ALL_ROUND, SignTake.SECURITY], &"sq_mount": [SignTake.HURRY, SignTake.RUN], 
	&"sq_dismount": [SignTake.MOVE_OUT, SignTake.HURRY], &"sq_cheer": [SignTake.UNDERSTOOD], 
	&"sq_cheer_ack": [SignTake.UNDERSTOOD], 

	&"cmd_stage": [SignTake.ASSEMBLE, SignTake.ON_ME], &"cmd_go": [SignTake.MOVE_OUT, SignTake.RUN], 
	&"cmd_abort": [SignTake.GO_BACK, SignTake.NEGATIVE], &"cmd_armour": [SignTake.DANGER, SignTake.DANGEROUS], 
	&"cmd_counter": [SignTake.HURRY, SignTake.RUN], &"cmd_probe": [SignTake.SCOUT, SignTake.SEE], 
	&"cmd_point": [SignTake.MOVE_OUT, SignTake.ORDER], 

	&"contact_ack": [SignTake.DOWN], &"contact_where": [SignTake.SEE], &"contact_more": [SignTake.SEE], &"fix": [SignTake.STOP], 
	&"fix_ack": [SignTake.UNDERSTOOD], &"kill_reply": [SignTake.UNDERSTOOD], &"who_reply": [SignTake.NOT_UNDERSTOOD, SignTake.DOWN], 
	&"urge_back": [SignTake.GO_BACK, SignTake.NEGATIVE], &"recover": [SignTake.COVER, SignTake.CORPSMAN, SignTake.CARRY], 
	&"team_set": [SignTake.UNDERSTOOD], &"assault_base": [SignTake.STOP], 
	&"regroup": [SignTake.ASSEMBLE, SignTake.ON_ME, SignTake.CLOSE_UP], &"regroup_ok": [SignTake.UNDERSTOOD], &"regroup_low": [SignTake.EMERGENCY], 
	&"pinned_reply": [SignTake.DOWN], &"lost": [SignTake.NOT_UNDERSTOOD, SignTake.SEE], &"lost_reply": [SignTake.SEE, SignTake.SECURITY], 
	&"who": [SignTake.NOT_UNDERSTOOD], &"sniper": [SignTake.SNIPER], &"sniper_reply": [SignTake.DOWN, SignTake.HIDE], 
	&"urge_push": [SignTake.HURRY], &"urge_hold": [SignTake.STOP, SignTake.SLOW], &"urge_hold_order": [SignTake.STOP, SignTake.ORDER], 
	&"urge_back_reply": [SignTake.STOP], &"clear": [SignTake.CLEAR], &"clear_reply": [SignTake.CLEAR, SignTake.UNDERSTOOD], 
	&"assault": [SignTake.HURRY, SignTake.RUN], &"team_go": [SignTake.MOVE_OUT, SignTake.GET_UP], &"in_position": [SignTake.UNDERSTOOD], 
	&"cover_reply": [SignTake.UNDERSTOOD], &"moving_reply": [SignTake.MOVE_OUT], 

	&"c_propose": [SignTake.YOU_ME], &"c_propose_solo": [SignTake.YOU_ME], &"c_propose_self": [SignTake.YOU_ME, SignTake.ON_ME], 
	&"c_object_open": [SignTake.NEGATIVE], &"c_object_cover": [SignTake.NEGATIVE, SignTake.NOT_UNDERSTOOD], 
	&"c_object_near": [SignTake.NEGATIVE], &"c_object_both": [SignTake.NOT_UNDERSTOOD], &"c_accept": [SignTake.UNDERSTOOD], 
	&"c_overrule": [SignTake.ORDER], &"c_wait": [SignTake.STOP, SignTake.STAND_BY], &"c_repeat": [SignTake.ORDER], 
	&"c_sayagain": [SignTake.LISTEN, SignTake.NOT_UNDERSTOOD, SignTake.TALK], 
	&"c_cut": [SignTake.NEGATIVE, SignTake.STOP], &"c_cut_lost": [SignTake.STOP], &"c_ack": [SignTake.UNDERSTOOD], 

	&"ap_plan_line": [SignTake.LINE, SignTake.WEDGE], &"ap_plan_house": [SignTake.SEARCH, SignTake.CORNER], 
	&"ap_plan_creep": [SignTake.SLOW, SignTake.SILENCE], &"ap_plan_support": [SignTake.SUPPORT, SignTake.COVER, SignTake.LINE], 
	&"ap_plan_assault": [SignTake.YOU_ME, SignTake.ORDER], &"ap_plan_pincer": [SignTake.YOU_ME, SignTake.ORDER], 
	&"ap_plan_trench": [SignTake.CORNER, SignTake.ORDER], &"ap_plan_bunker": [SignTake.GUNNER, SignTake.ORDER], &"ap_ack": [SignTake.UNDERSTOOD], &"ap_go": [SignTake.HURRY, SignTake.MOVE_OUT], 
	&"ap_hold": [SignTake.STOP, SignTake.STAND_BY], &"ap_nogo": [SignTake.STOP, SignTake.NEGATIVE], 
	&"ap_smoke_wait": [SignTake.STOP, SignTake.STAND_BY], &"ap_lift": [SignTake.STOP], &"ap_coming": [SignTake.STOP, SignTake.DOWN], 
	&"ap_fight": [SignTake.STOP], &"ap_break": [SignTake.GO_BACK, SignTake.NEGATIVE], &"ap_back_ack": [SignTake.UNDERSTOOD], 
	&"ap_gun_down": [SignTake.UNDERSTOOD, SignTake.CLEAR], 
	&"ap_online": [SignTake.LINE, SignTake.WEDGE], &"ap_mortar": [SignTake.RADIO], &"ap_drone": [SignTake.RADIO], 
	&"ap_cease": [SignTake.RADIO, SignTake.STOP], &"ap_set": [SignTake.UNDERSTOOD], &"ap_bay": [SignTake.CLEAR], 
	&"ap_bend": [SignTake.CORNER, SignTake.MIRROR], &"ap_taken": [SignTake.ALL_ROUND, SignTake.CLEAR], &"ap_taken_ack": [SignTake.CLEAR], 
	&"ap_back": [SignTake.GO_BACK, SignTake.NEGATIVE], &"ap_rally": [SignTake.ASSEMBLE], &"ap_friends": [SignTake.UNDERSTOOD], 
	&"ap_moved": [SignTake.STOP], &"ap_numbers": [SignTake.UNDERSTOOD], 

	&"pen_freed": [SignTake.HURRY, SignTake.HOSTAGE], &"pen_empty": [SignTake.SEARCH, SignTake.NOT_UNDERSTOOD], 
	&"cant_reach": [SignTake.NEGATIVE], &"rope_call": [SignTake.STOP], &"rope_join": [SignTake.UNDERSTOOD], 
	&"handup_ack": [SignTake.UNDERSTOOD], 
}


static var _owed: Array = []
static var made: = 0
static var answered: = 0
static var by_kind: = {}



static func clear() -> void :
	_owed.clear()
	made = 0
	answered = 0
	by_kind.clear()



static func spoken(talk, who: Soldier, bank: StringName) -> void :
	if not on or not SignTake.on or not FOR.has(bank) or not at_liberty(who):
		return
	var n: = who.sign_count
	if _roll(who, n, 3) > SHARE:
		return
	var kinds: Array = FOR[bank]
	for i in kinds.size():
		var kind: int = kinds[(n + i) % kinds.size()]
		var r: = SignTake.row(kind)
		if r == null or (r.two and not SignTake.calm(who)):
			continue
		var mate = _mate(talk, who)
		var at: Vector3 = mate.global_position + Vector3.UP * 1.4 if mate != null else Vector3.ZERO
		if extra(who, kind, at, mate != null):
			made += 1
			by_kind[kind] = int(by_kind.get(kind, 0)) + 1
		return



static func told(sq, from, at: Vector3) -> void :
	if not on or not SignTake.on or from == null or not is_instance_valid(from) or from.body == null:
		return

	if TickCrew.phase:
		TickCrew.note(told.bind(sq, from, at))
		return
	var best: Soldier = null
	var best_d: = 1.6
	for m in sq.members:
		if m == from or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		var s: Soldier = m.body
		var d: = Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length()
		if d < best_d:
			best_d = d
			best = s
	if best == null or best.global_position.distance_to(from.body.global_position) > ANSWER_FAR:
		return
	if _roll(best, best.sign_count, 5) > ANSWER_SHARE:
		return
	if _owed.size() > 40:
		_owed.pop_front()
	_owed.append([_now() + lerpf(ANSWER.x, ANSWER.y, _roll(best, best.sign_count, 7)), best, from.body])



static func tick() -> void :
	if _owed.is_empty():
		return
	var now: = _now()
	var i: = 0
	while i < _owed.size():
		var o: Array = _owed[i]
		if float(o[0]) > now:
			i += 1
			continue
		_owed.remove_at(i)
		if not is_instance_valid(o[1]) or not is_instance_valid(o[2]):
			continue
		var s: Soldier = o[1]
		var to: Soldier = o[2]
		if at_liberty(s) and extra(s, SignTake.UNDERSTOOD, to.global_position + Vector3.UP * 1.4, true):
			answered += 1
			by_kind[SignTake.UNDERSTOOD] = int(by_kind.get(SignTake.UNDERSTOOD, 0)) + 1



static func extra(s: Soldier, kind: int, at: Vector3, directed: bool) -> bool:
	if s.sign_kind != SoldierPose.Sign.NONE:
		return false
	s.signal_to(kind, at, directed)
	if s.sign_kind == SoldierPose.Sign.NONE:
		return false
	s.sign_extra = true
	s.sign_count += 1
	s.sign_shown_at = _now()
	return true



static func at_liberty(s: Soldier) -> bool:
	if s.dead or s.downed or s.retired or s.sign_kind != SoldierPose.Sign.NONE or s.blind_fire or s.suppression > 0.35:
		return false
	if Vector2(s._planar_velocity.x, s._planar_velocity.z).length() > RUNS or SignTake.busy(s):
		return false
	if _now() - s.sign_shown_at < GAP or SimClock.ms() - s.fired_ms < 2000:
		return false
	return true



static func _mate(talk, who: Soldier):
	var br = who.brain
	if br == null or not is_instance_valid(br) or br.squad == null or not is_instance_valid(br.squad):
		return null
	var best: Soldier = null
	var best_d: = 14.0
	for m in br.squad.members:
		if m == br or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		var s: Soldier = m.body
		if s.dead or s.downed:
			continue
		var d: = s.global_position.distance_to(who.global_position)
		if d > 1.0 and d < best_d:
			best_d = d
			best = s
	return best


static func _roll(s: Soldier, n: int, salt: int) -> float:
	return float(absi(hash(s.get_instance_id() * 31 + n * 7 + salt)) % 1000) / 1000.0


static func _now() -> float:
	return float(SimClock.ms()) / 1000.0
