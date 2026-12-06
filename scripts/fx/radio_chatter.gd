class_name RadioChatter
extends Node



























































enum Net{AUTO, SQUAD, SQUADS, COMMAND}

enum Act{SELECT, MOVE, ATTACK}


enum Unit{INFANTRY, ARMOUR, HIND, HIND_COLD}

const NET_NAME: = ["AUTO", "SQUAD", "SQUADS", "COMMAND"]


const FREQ: = ["", "41.250", "46.775", "52.100"]

const SQ: = 1
const SQS: = 2
const CMD: = 4
const HQ: = 8



const TALK: = {
	&"contact": [&"contact", 4, SQ | SQS | CMD], &"contact_where": [&"contact", 3, SQ], 
	&"contact_more": [&"contact", 3, SQ | SQS], &"contact_close": [&"contact_close", 5, SQ | SQS], 
	&"bumped": [&"contact_close", 5, SQ | SQS | CMD], &"contact_ack": [&"suppress", 3, SQ], 
	&"fix": [&"suppress", 3, SQ | SQS], &"fix_ack": [&"ack_attack", 2, SQ], 
	&"c_propose": [&"flank", 3, SQ | SQS], &"c_propose_solo": [&"flank", 3, SQ], 
	&"c_propose_self": [&"flank", 3, SQ], &"c_propose_alone": [&"cover_me", 3, SQ], 
	&"order_flank": [&"flank", 3, SQ | SQS], &"c_object_open": [&"cant", 2, SQ], 
	&"c_object_cover": [&"cant", 2, SQ], &"c_object_near": [&"cant", 2, SQ], 
	&"c_object_both": [&"cant", 2, SQ], &"c_accept": [&"ack_move", 2, SQ], 
	&"c_ack": [&"ack_move", 2, SQ], &"c_overrule": [&"hold", 2, SQ], &"c_wait": [&"hold", 2, SQ], 
	&"base_cover": [&"covering", 2, SQ], &"team_go": [&"moving", 2, SQ], 
	&"team_moving": [&"moving", 2, SQ], &"team_set": [&"set", 2, SQ | SQS], 
	&"in_position": [&"set", 2, SQ | SQS], &"assault": [&"assault", 4, SQ | SQS | CMD], 
	&"assault_base": [&"suppress", 3, SQ], &"cease": [&"hold", 2, SQ], &"regroup": [&"regroup", 3, SQ | SQS], 
	&"regroup_ok": [&"ack_move", 1, SQ], &"regroup_low": [&"status_bad", 3, SQ | CMD], 
	&"recover": [&"man_down", 5, SQ | SQS | CMD], &"reload": [&"reload", 2, SQ], 
	&"cover_reply": [&"covering", 2, SQ], &"moving": [&"moving", 2, SQ], 
	&"moving_reply": [&"covering", 2, SQ], &"set": [&"set", 1, SQ], &"kill": [&"kill", 2, SQ], 
	&"kill_reply": [&"kill_reply", 1, SQ], &"pinned_reply": [&"hold", 2, SQ], 
	&"lost": [&"lost", 2, SQ], &"lost_reply": [&"hold", 1, SQ], &"who": [&"who", 3, SQ], 
	&"sniper": [&"sniper", 4, SQ | SQS], &"sniper_reply": [&"taking_fire", 3, SQ], 
	&"urge_push": [&"assault", 2, SQ], &"urge_hold": [&"hold", 2, SQ], 
	&"urge_hold_order": [&"hold", 2, SQ], &"urge_back": [&"fall_back", 3, SQ | SQS | CMD], 
	&"urge_back_reply": [&"hold", 2, SQ], &"buddy_dead": [&"buddy_dead", 4, SQ | SQS], 
	&"clear": [&"clear", 2, SQ | SQS | CMD], &"clear_reply": [&"status_ok", 1, SQ], 
	&"dive_nade": [&"grenade_in", 5, SQ], &"dive_drone": [&"incoming", 5, SQ | SQS], 
	&"cmd_stage": [&"hq_ready", 3, CMD | HQ], &"cmd_go": [&"hq_advance", 4, CMD | HQ], 
	&"cmd_abort": [&"hq_fall_back", 4, CMD | HQ], &"cmd_armour": [&"armour", 4, SQ | SQS | CMD], 
	&"cmd_counter": [&"hq_attack", 4, CMD | HQ], &"cmd_probe": [&"hq_advance", 3, CMD | HQ], 
	&"cmd_point": [&"hq_secure", 3, CMD | HQ], &"sq_lead": [&"regroup", 1, SQ], 
	&"sq_spread": [&"regroup", 1, SQ], &"sq_file": [&"regroup", 1, SQ], &"sq_firm": [&"hold", 1, SQ], 
	&"sq_mount": [&"ack_mount", 2, SQ], &"sq_dismount": [&"moving", 2, SQ], 
	&"sq_cheer": [&"kill_reply", 1, SQ], &"sq_cheer_ack": [&"kill_reply", 1, SQ], 
	&"handup": [&"medic_treat", 2, SQ], &"handup_ack": [&"status_ok", 1, SQ], 
	&"rope_call": [&"drag", 4, SQ], &"rope_throw": [&"drag", 2, SQ], &"rope_again": [&"drag", 2, SQ], 
	&"rope_pull": [&"drag", 2, SQ], &"rope_heave": [&"drag", 2, SQ], &"rope_in": [&"drag", 2, SQ], 
	&"rope_join": [&"drag", 1, SQ], &"rope_cover": [&"covering", 2, SQ], 
	&"pen_freed": [&"objective_taken", 3, SQ | CMD], &"cant_reach": [&"cant", 2, SQ], 
	&"pen_empty": [&"objective_lost", 2, SQ | CMD], 
}


const STALE: = [0.0, 4.0, 3.0, 2.0, 1.6, 1.2]


const ORDER_PRIO: = 4
const ORDER_STALE: = 5.0

const GAP: = Vector2(0.12, 0.45)

const REST: = 5.0

const CMD_REST: = 14.0

const REPLY_CHANCE: = 0.55
const HQ_ACK_CHANCE: = 0.35

const QUIET: = Vector2(40.0, 90.0)

const STRESS_SHOT_ENEMY: = 0.045
const STRESS_SHOT_OWN: = 0.015
const STRESS_BLAST: = 0.4
const STRESS_HALF: = 6.0
const NEAR_SHOT: = 70.0
const NEAR_BLAST: = 120.0

const BLEED_SHOT: = 160.0
const BLEED_BLAST: = 450.0
const SOUND_MPS: = 343.0



const BLEED_RATE: = 14.0
const BLEED_BURST: = 6.0

const PANT_FOR: = 6.0

static var OLD_WEST_BREATH: = UserArgs.args.has("--oldwestbreath")

static var enabled: = not UserArgs.args.has("--noradio")
static var debug: = UserArgs.args.has("--radiolog")


const BANTER: = preload("res://scripts/fx/radio_banter.gd")

var game: Node = null
var rig: RadioRig = null
var book: = RadioBook.new()
var cast: RadioCast = null
var banter = null

var front: RadioFront = null
var _paper_held: Array = []

var mode: int = Net.AUTO
var _queue: Array = []
var _rests: = {}
var _stress: = {}
var _centres: = {}
var _centres_at: = - INF
var _listen_at: = - INF
var _listen_net: int = Net.COMMAND
var _listen: Array = []
var _talker = null
var _talker_pos: = Vector3.INF
var _quiet_at: = 0.0

var _free_at: = 0.0
var _said_at: = {}
var _rng: = RandomNumberGenerator.new()
var _bleed_budget: = BLEED_BURST
var _bleed_at: = 0.0

var _layer: CanvasLayer = null
var chip: RadioChip = null
var _ui_at: = - INF





static var old_foot: = UserArgs.args.has("--oldradiofoot")

var _corner_heard: = 0

var sent: = 0

var in_air_let_go: = 0
var heard_lines: = 0
var bled: = 0
var last: = ""


func _init(g: Node) -> void :
	game = g
	cast = RadioCast.new(g)
	front = RadioFront.new(self)
	banter = BANTER.new(self)


func _ready() -> void :
	name = "RadioChatter"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	rig = RadioRig.new()
	add_child(rig)
	RadioRig.duck_battle(MenuMusic.sfx_bus())
	_layer = CanvasLayer.new()
	_layer.name = "RadioSet"

	_layer.layer = 10
	_layer.visible = false
	add_child(_layer)
	chip = RadioChip.new()
	chip.name = "Radio"
	chip.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	chip.stepped.connect(_step_net)
	_layer.add_child(chip)
	_quiet_at = _now() + _rng.randf_range(QUIET.x, QUIET.y)



func _now() -> float:
	return rig.clock() if rig != null else 0.0



func clear() -> void :
	_queue.clear()
	_rests.clear()
	_stress.clear()
	_centres.clear()
	_said_at.clear()
	_talker = null
	cast.clear()
	book.clear()
	front.clear()
	banter.clear()
	_paper_held.clear()
	if rig != null:
		rig.silence()


func silence() -> void :
	_queue.clear()
	if rig != null:
		rig.silence()





func preview() -> void :
	if not enabled or rig == null or RadioRig.level <= 0.0 or rig.busy_for() > 0.0:
		return
	var team: = int(game.get("player_team"))
	var voice: String = RadioCast.voices(team)[0]
	var take: = book.pick(voice, &"ack_move", 0.2, true)
	if take.is_empty():
		return
	rig.transmit({"lines": [take], "style": RadioCast.style(team), "drive": 0.1, "signal": 1.0, 
		"wind": 0.3})


func summary() -> String:
	if not enabled:
		return "radio OFF (--noradio)"
	return "radio %s" % ("ready" if RadioBook.live() else "OFF (run tools/bake_radio.py lines)")




func _side_ok(team: int) -> bool:
	var c = game.get("cfg")
	if c != null and bool(c.get("spectator")):
		return true
	return team == int(game.get("player_team"))



func _hushed() -> bool:
	for k in ["menu", "tester_menu"]:
		var m = game.get(k)
		if m != null and is_instance_valid(m) and m.visible:
			return true
	if bool(game.get("match_over")):
		return true
	return false



func _listening(now: float) -> void :
	if now - _listen_at < 0.2:
		return
	_listen_at = now
	var held: Array = []
	_paper_held.clear()
	var cl = game.get("command")
	if front.map_up():


		held = front.listen()
		for u in front.held():
			if not bool(u.live):
				_paper_held.append(u)
		var n: int = front.held().size()
		var net0: int = mode
		if net0 == Net.AUTO:
			net0 = Net.COMMAND if n == 0 else (Net.SQUAD if n == 1 else Net.SQUADS)
		_listen_net = net0
		_listen = held
		for sq in held:
			book.warm(cast.squad_voice(sq))
		for u in _paper_held:
			book.warm(cast.paper_voice(u))
		return
	if cl != null and is_instance_valid(cl) and cl.has_method("held_squads"):
		held = cl.held_squads()
		if held.is_empty():
			for b in cl.selected_men:
				if b != null and is_instance_valid(b) and b.squad != null and is_instance_valid(b.squad)\
				and not held.has(b.squad):
					held.append(b.squad)
	var net: int = mode
	if net == Net.AUTO:
		net = Net.COMMAND if held.is_empty() else (Net.SQUAD if held.size() == 1 else Net.SQUADS)
	_listen_net = net
	_listen = held
	for sq in held:
		book.warm(cast.squad_voice(sq))



func _step_net() -> void :
	mode = (mode + 1) % NET_NAME.size()
	_listen_at = - INF
	_listening(_now())
	_ui(true)




func _ui(force: = false) -> void :
	if chip == null:
		return
	var now: = _now()
	if not force and now - _ui_at < 0.2:
		return
	_ui_at = now
	var cl = game.get("command")
	var hud = game.get("hud")
	if not old_foot and cl != null and is_instance_valid(cl):
		var dd = cl.get("_dossier")
		if dd != null and is_instance_valid(dd) and dd.get_instance_id() != _corner_heard and dd.has_signal(&"corner_changed"):
			_corner_heard = dd.get_instance_id()
			dd.corner_changed.connect(_corner_changed)
	var on_map: = front.map_up()
	var up: bool = enabled and RadioBook.live() and not _hushed() and (on_map or (cl != null
		and is_instance_valid(cl) and (hud == null or not is_instance_valid(hud) or hud.get("ui_on") != false)))

	if up and not on_map and cl != null and is_instance_valid(cl):
		var hd = cl.get("_dossier")
		if hd != null and is_instance_valid(hd) and hd.has_method(&"foot_taken") and hd.foot_taken():
			up = false
	if _layer.visible != up:
		_layer.visible = up
	if not up:
		return
	var word: String = NET_NAME[_listen_net]
	if _listen_net == Net.SQUAD and not _listen.is_empty() and is_instance_valid(_listen[0])\
	and int(_listen[0].callsign) > 0:
		word = "SQUAD %d" % int(_listen[0].callsign)
	elif _listen_net == Net.SQUAD and not _paper_held.is_empty():
		word = String(_paper_held[0].label).to_upper().left(16)
	chip.show_state(word, FREQ[_listen_net], mode != Net.AUTO, rig.live())


	if on_map and not Campaign.one_ui():


		var m = game.campaign.map
		var feed = m.get("radio")
		var room: = chip.get_viewport_rect().size
		var fx: = Dossier.MARGIN
		var fy: = room.y - Dossier.MARGIN
		if feed != null and is_instance_valid(feed):
			fx = float(feed.position.x)
			if feed.visible:
				fy = float(feed.position.y) - Dossier.SEP
		chip.offset_left = fx
		chip.offset_right = fx + chip.custom_minimum_size.x
		chip.offset_bottom = fy - room.y
		chip.offset_top = chip.offset_bottom - Dossier.TAB_H
		return
	var x: = Dossier.MARGIN
	var d = cl.get("_dossier")
	if d != null and is_instance_valid(d):
		var end: float = d.tab_end()
		if end > 0.0:
			x = end + Dossier.SEP
	var sb = game.get("sandbox")
	if sb != null and is_instance_valid(sb):
		var fl = sb.get("_fight_layer")
		if fl != null and is_instance_valid(fl) and fl.visible:
			for k in ["_strike_card", "_nuke_card"]:
				var c = sb.get(k)
				if c != null and is_instance_valid(c) and c.visible:
					x = maxf(x, float(c.offset_right) + Dossier.SEP)
	chip.offset_left = x
	chip.offset_right = x + chip.custom_minimum_size.x
	chip.offset_top = - Dossier.MARGIN - Dossier.TAB_H
	chip.offset_bottom = - Dossier.MARGIN




func _corner_changed(_taken: bool) -> void :
	_ui(true)



func net_now() -> int:
	_listening(_now())
	return _listen_net


func _squad_of(who):
	if who == null or not is_instance_valid(who):
		return null
	var br = who.get("brain")
	if br != null and is_instance_valid(br) and br.squad != null and is_instance_valid(br.squad):
		return br.squad
	return null









func talk(who, bank: StringName, text: String, in_air: = false) -> void :
	if not enabled or game == null or who == null or not is_instance_valid(who):
		return
	var row: Array = TALK.get(bank, [])
	if row.is_empty() or not _side_ok(int(who.team)) or _hushed():
		return
	heard_lines += 1
	var now: = _now()
	_listening(now)

	if (bank == &"sq_cheer" or bank == &"sq_cheer_ack") and _listen_net != Net.COMMAND\
	and banter.on_cheer(who, bank):
		return
	var nets: int = row[2]
	var sq = _squad_of(who)
	var moment: StringName = row[0]
	if moment == &"contact":
		var up: = text.to_upper()
		if up.contains("LEFT"):
			moment = &"contact_left"
		elif up.contains("RIGHT"):
			moment = &"contact_right"
	elif moment == &"who" and text.to_upper().begins_with("TAKING FIRE"):

		moment = &"taking_fire"
	match _listen_net:
		Net.SQUAD:
			if nets & SQ == 0 or sq == null or not _listen.has(sq):
				return
			if in_air:
				in_air_let_go += 1
				banter.after_talk(who, bank, sq)
				return

			_queue_line(cast.man_voice(who), moment, int(row[1]), who, sq, now, 
				banter.address(who, bank, sq, int(row[1])))
			banter.after_talk(who, bank, sq)
		Net.SQUADS:
			if nets & SQS == 0 or sq == null:
				return
			if not _listen.is_empty() and not _listen.has(sq):
				return
			_queue_line(cast.squad_voice(sq), moment, int(row[1]), _leader_body(sq, who), sq, now, 
				{"reply": true})
		Net.COMMAND:
			if nets & CMD == 0:
				return
			var team: = int(who.team)
			if nets & HQ:
				var hx: = {"hq": true, "team": team, "answer": sq}
				hx.merge(banter.hq_address(sq))
				_queue_line(RadioCast.hq(team), moment, int(row[1]), null, null, now, hx)
				return
			if sq == null or not _rested(sq, &"_cmd", CMD_REST, now):
				return
			_queue_line(cast.squad_voice(sq), moment, int(row[1]), _leader_body(sq, who), sq, now, 
				{"hq_ack": true})




func order(unit: int, act: int) -> void :
	if not enabled or game == null or _hushed():
		return
	var now: = _now()
	_listen_at = - INF
	_listening(now)

	var spam: Array = banter.order_moment(unit, act, _listen)
	var key: = "%d|%d" % [unit, act]
	if now - float(_said_at.get(key, -99.0)) < 0.42:
		return
	_said_at[key] = now
	var moment: StringName = [&"select", &"ack_move", &"ack_attack"][clampi(act, 0, 2)]
	var ox: = {"order": true}
	if not spam.is_empty():
		moment = spam[0]
		if StringName(spam[1]) != &"":
			ox["pre_moment"] = spam[1]
	elif act == Act.SELECT:
		ox.merge(banter.player_address())
	var cl = game.get("command")

	_queue = _queue.filter( func(u): return int(u["prio"]) >= 5)
	if unit == Unit.INFANTRY:
		var n: = 0
		for sq in _listen:
			if n >= 2:
				break
			if not is_instance_valid(sq) or not _side_ok(int(sq.team)):
				continue
			_queue_line(cast.squad_voice(sq), moment, ORDER_PRIO, _leader_body(sq, null), sq, now, 
				ox.duplicate())
			n += 1
		if n == 0 and cl != null and not cl.selected_men.is_empty():
			var b = cl.selected_men[0]
			if b != null and is_instance_valid(b) and b.body != null:
				_queue_line(cast.man_voice(b.body), moment, ORDER_PRIO, b.body, null, now, {"order": true})
	elif cl != null:
		for v in cl.selected_vehicles:
			if v == null or not is_instance_valid(v) or not _side_ok(int(v.team)):
				continue
			book.warm(cast.hull_voice(v))
			_queue_line(cast.hull_voice(v), moment, ORDER_PRIO, v, null, now, 
				{"order": true, "rumble": 0.0 if unit == Unit.HIND_COLD else 1.0, "wind": 0.0})
			break




func heard(from, at: Vector3, kind: int, db: float, boom_cls: = -1) -> void :
	if not enabled or at == Vector3.INF:
		return
	var blast: = kind == Game.Sfx.BLAST or kind == Game.Sfx.BOMB or kind == Game.Sfx.MORTAR\
	or kind == Game.Sfx.ROCKET
	var shot: = kind == Game.Sfx.SHOT or kind == Game.Sfx.CANNON or kind == Game.Sfx.HULL_MG\
	or kind == Game.Sfx.HULL_HMG
	if not (blast or shot):
		return

	if not _listen.is_empty():
		_refresh_centres()
		for sq in _listen:
			var c: Vector3 = _centres.get(sq.get_instance_id(), Vector3.INF)
			if c == Vector3.INF:
				continue
			var d: = Vector2(c.x - at.x, c.z - at.z).length()
			if blast and d < NEAR_BLAST:
				_add_stress(sq, STRESS_BLAST * clampf(1.4 - d / NEAR_BLAST, 0.2, 1.0), true)
			elif shot and d < NEAR_SHOT:
				var enemy: bool = from == null or not is_instance_valid(from) or int(from.team) != int(sq.team)
				_add_stress(sq, STRESS_SHOT_ENEMY if enemy else STRESS_SHOT_OWN, false)

		if blast:
			banter.heard(from, at, kind)

	if rig == null or not rig.live() or _talker_pos == Vector3.INF:
		return
	var dt: = Vector2(_talker_pos.x - at.x, _talker_pos.z - at.z).length()
	if dt > (BLEED_BLAST if blast else BLEED_SHOT):
		return
	var now: = _now()
	_bleed_budget = minf(BLEED_BURST, _bleed_budget + (now - _bleed_at) * BLEED_RATE)
	_bleed_at = now

	if _bleed_budget < 1.0 and not blast:
		return
	_bleed_budget = maxf(_bleed_budget - 1.0, 0.0)


	var mic_db: = clampf(2.0 - 20.0 * log(maxf(dt, 3.0) / 3.0) / log(10.0) * 0.85, -34.0, 2.0)
	if blast:
		mic_db = clampf(mic_db + 10.0, -26.0, 4.0)

	if rig.bleed(_bleed_stream.bind(from, kind, at, dt, blast, boom_cls, _rng.randi()), mic_db + db * 0.5, 
			dt / SOUND_MPS):
		bled += 1


func _bleed_stream(from, kind: int, at: Vector3, d: float, blast: bool, cls: int, k: int) -> AudioStream:
	var a = game.get("audio")
	if a == null or a.gunfire == null:
		return null
	if blast:
		return a.gunfire.radio_boom(kind, cls, d, k)
	return a.gunfire.radio_shot(from if from != null and is_instance_valid(from) else null, kind, at, d, k)




func _add_stress(sq, v: float, blast: bool) -> void :
	var id: int = sq.get_instance_id()
	var now: = _now()
	var e: Array = _stress.get(id, [0.0, now, - INF])
	var s: = _decayed(e, now)
	_stress[id] = [minf(1.0, s + v), now, now if blast else float(e[2])]


func _decayed(e: Array, now: float) -> float:
	return float(e[0]) * pow(0.5, (now - float(e[1])) / STRESS_HALF)



func stress_of(sq) -> float:
	if sq == null or not is_instance_valid(sq):
		return 0.0
	var e: Array = _stress.get(sq.get_instance_id(), [])
	if e.is_empty():
		return 0.0
	var s: = _decayed(e, _now())
	if sq.has_method("in_contact") and sq.in_contact():
		s = maxf(s, 0.35)
	return s


func _blast_recent(sq) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false
	var e: Array = _stress.get(sq.get_instance_id(), [])
	return not e.is_empty() and _now() - float(e[2]) < PANT_FOR


func _refresh_centres() -> void :
	var now: = _now()
	if now - _centres_at < 0.5:
		return
	_centres_at = now
	_centres.clear()
	for sq in _listen:
		if sq == null or not is_instance_valid(sq):
			continue
		var c: = Vector3.ZERO
		var n: = 0
		for m in sq.members:
			if m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
			and not m.body.dead:
				c += m.body.global_position
				n += 1
		_centres[sq.get_instance_id()] = c / n if n > 0 else Vector3.INF




func _leader_body(sq, fallback):
	if sq != null and is_instance_valid(sq) and sq is Squad:
		var lb = sq.leader
		if lb != null and is_instance_valid(lb) and lb.body != null and is_instance_valid(lb.body)\
		and not lb.body.dead and not lb.body.downed:
			return lb.body
	return fallback


func _rested(sq, moment: StringName, rest: float, now: float) -> bool:
	var key: = "%d|%s" % [sq.get_instance_id() if sq != null and is_instance_valid(sq) else 0, moment]
	if now < float(_rests.get(key, - INF)):
		return false
	_rests[key] = now + rest
	return true


func _queue_line(voice: String, moment: StringName, prio: int, who, sq, now: float, 
		extra: = {}) -> void :
	if voice == "":
		return
	var follow: bool = extra.has("order") or extra.has("follow")
	if not follow and sq != null and not _rested(sq, moment, REST, now):
		return
	book.warm(voice)
	var team: = int(game.get("player_team"))
	if extra.has("team"):
		team = int(extra["team"])
	elif who != null and is_instance_valid(who):
		team = int(who.team)
	elif sq != null and is_instance_valid(sq):
		team = int(sq.team)
	var u: = {"voice": voice, "moment": moment, "prio": prio, "who": who, "sq": sq, "at": now, 
		"team": team}
	u.merge(extra)

	for q in _queue:
		if q["sq"] == sq and q["moment"] == moment and not follow:
			return
	_queue.append(u)
	if debug:
		print("[radio] queue %s %s p%d net %s" % [voice, moment, prio, NET_NAME[_listen_net]])




func idle_tick() -> void :
	if not enabled or game == null or rig == null:
		return
	var now: = _now()
	_listening(now)
	_ui()
	if _hushed() or RadioRig.level <= 0.0:
		_queue.clear()
		return
	if front.map_up():
		front.tick(now, _listen_net)
	banter.tick(now)
	if rig.live() and _talker != null and is_instance_valid(_talker):
		_talker_pos = _talker.global_position
	if now < _free_at or rig.busy_for() > 0.0:
		return


	_queue = _queue.filter( func(u): return now - float(u["at"]) <= (ORDER_STALE if u.has("order")
		or u.has("follow") else float(STALE[clampi(int(u["prio"]), 1, 5)])))
	if _queue.is_empty():
		_quiet(now)
		return
	var best: = 0
	for i in range(1, _queue.size()):
		var a: Dictionary = _queue[i]
		var b: Dictionary = _queue[best]
		if int(a["prio"]) > int(b["prio"]) or (int(a["prio"]) == int(b["prio"]) and float(a["at"]) < float(b["at"])):
			best = i
	var u: Dictionary = _queue[best]
	_queue.remove_at(best)
	var d: = _transmit(u)
	if d <= 0.0:
		return
	_free_at = now + d + _rng.randf_range(GAP.x, GAP.y)
	_quiet_at = now + _rng.randf_range(QUIET.x, QUIET.y)

	if u.has("hq") and u.get("answer") != null and is_instance_valid(u["answer"]):
		var sq = u["answer"]
		_queue_line(cast.squad_voice(sq), &"ack_move", 3, _leader_body(sq, null), sq, now + 0.01, 
			{"order": true})
	elif u.has("hq_ack") and _rng.randf() < HQ_ACK_CHANCE:
		_queue_line(RadioCast.hq(int(u["team"])), &"ack_move", 2, null, null, now, 
			{"hq": true, "team": int(u["team"])})
	elif u.has("reply") and _listen.size() > 1 and _rng.randf() < REPLY_CHANCE:
		var other = null
		for sq in _listen:
			if sq != u["sq"] and is_instance_valid(sq):
				other = sq
				break
		if other != null:
			var m: StringName = &"ack_move"
			match StringName(u["moment"]):
				&"man_down", &"buddy_dead", &"heavy_fire", &"need_backup", &"contact_close":
					m = &"coming"
				&"contact", &"contact_left", &"contact_right", &"flank", &"assault":
					m = &"covering"
			_queue_line(cast.squad_voice(other), m, 2, _leader_body(other, null), other, now)



func _quiet(now: float) -> void :
	if now < _quiet_at:
		return
	_quiet_at = now + _rng.randf_range(QUIET.x, QUIET.y)
	for sq in _listen:
		if stress_of(sq) > 0.15:
			return
	var team: = int(game.get("player_team"))
	match _listen_net:
		Net.COMMAND, Net.SQUADS:
			var sq = _any_squad(team)
			if sq == null:
				return
			_queue_line(RadioCast.hq(team), &"status_ask", 1, null, null, now, {"hq": true, "team": team, 
				"answer_with": &"status_ok", "answer": sq})
		Net.SQUAD:
			if _listen.is_empty():
				return
			var sq = _listen[0]




			if sq == null or not is_instance_valid(sq):
				_listen = _listen.filter( func(q): return q != null and is_instance_valid(q))
				return

			if banter.quiet(sq, now):
				return
			var m: StringName = &"idle"
			var ar = game.get("arena")
			if ar != null and _rng.randf() < 0.3:
				if int(ar.style) == MatchConfig.Style.SNOW:
					m = &"idle_cold"
				elif int(ar.style) == MatchConfig.Style.DESERT:
					m = &"idle_hot"
			var men: Array = sq.alive() if sq.has_method("alive") else []
			var who = men[_rng.randi() % men.size()].body if not men.is_empty() else null
			if who != null:
				_queue_line(cast.man_voice(who), m, 1, who, sq, now)


func _any_squad(team: int):
	var sqs = game.get("squads")
	if sqs == null:
		return null
	var pool: Array = []
	for sq in sqs:
		if sq != null and is_instance_valid(sq) and int(sq.team) == team and not sq.alive().is_empty():
			pool.append(sq)
	return pool[_rng.randi() % pool.size()] if not pool.is_empty() else null




func _transmit(u: Dictionary) -> float:
	var voice: String = u["voice"]
	var sq = u["sq"]
	var hq: = u.has("hq")
	var s: = 0.08 if hq else stress_of(sq)
	var want: = clampf(0.18 + 0.75 * s, 0.0, 1.0)
	var take: = book.pick(voice, u["moment"], want)
	if take.is_empty():
		return 0.0
	var lines: Array = [take]
	var gaps: Array = []
	var words: = _words(u["moment"], take)


	if u.has("first"):
		var f: = book.pick(voice, u["first"], want)
		if not f.is_empty():
			lines.push_front(f)
			gaps.append(_rng.randf_range(0.05, 0.16))
			words = "%s, %s" % [_words(u["first"], f), words]
	if u.has("then") and not (u.has("then_named") and _named(String(take.get("text", "")))):
		var t2: = book.pick(voice, u["then"], want)
		if not t2.is_empty():
			lines.append(t2)
			gaps.append(_rng.randf_range(0.08, 0.22))
			words = "%s, %s" % [words, _words(u["then"], t2)]
	var pre: Dictionary = {}
	if u.has("pre_moment"):
		pre = book.pick(voice, u["pre_moment"], 0.3)
		if not pre.is_empty():
			words = "%s %s" % [_words(u["pre_moment"], pre), words]
	elif not hq and _blast_recent(sq):


		var b: = _rng.randf() < 0.6
		if not (b and RadioCast.is_west(int(u["team"])) and not OLD_WEST_BREATH):
			pre = book.pick(voice, &"breath" if b else &"cough", 0.8)
	elif s < 0.2 and _rng.randf() < 0.12:
		pre = book.pick(voice, &"attention", 0.2)
	var who = u["who"]
	_talker = who if who != null and is_instance_valid(who) else null
	_talker_pos = _talker.global_position if _talker != null else Vector3.INF
	var team: int = int(u["team"])
	var sig: = 1.0 if hq else _rng.randf_range(0.82, 1.0)

	if RadioCast.style(team) == RadioRig.Style.ANALOG and not hq:
		sig = _rng.randf_range(0.6, 0.9)
	if not hq and _rng.randf() < 0.06:
		sig = _rng.randf_range(0.35, 0.6)
	var crew: bool = who != null and is_instance_valid(who) and who is Vehicle
	var paper = u.get("paper")
	if paper != null and paper.has_method("is_hull") and paper.is_hull():
		crew = true
	var rumble: = float(u.get("rumble", 0.0))
	if crew and not u.has("rumble"):
		rumble = 1.0
	var d: = rig.transmit({"lines": lines, "gaps": gaps, "pre": pre if not pre.is_empty() else null, 
		"style": RadioCast.style(team), "drive": clampf(0.06 + 1.05 * s, 0.0, 1.0), "signal": sig, 
		"wind": float(u.get("wind", 0.0 if hq or crew else _rng.randf_range(0.3, 0.7))), 
		"rumble": rumble})
	if d <= 0.0:
		return 0.0

	if paper != null and bool(paper.fighting) and not bool(paper.live):
		RadioFront.din(rig, game, paper, d, RadioCast.is_west(team), _rng)
	sent += 1
	last = "%s %s \"%s\"" % [voice, u["moment"], words]
	if chip != null:
		chip.line(_who_word(u), words)
		_ui(true)


	var nx = u.get("next")
	if nx is Array and (nx as Array).size() >= 4 and is_instance_valid(nx[2]):
		var nextra: Dictionary = (nx[4] as Dictionary).duplicate() if (nx as Array).size() > 4 else {}
		nextra["follow"] = true
		_queue_line(String(nx[0]), nx[1], maxi(int(u["prio"]) - 1, 1), nx[2], nx[3], _now() + 0.01, nextra)
	if u.get("answer_paper") != null:
		paper_line(u["answer_paper"], &"fall_back" if u["moment"] == &"hq_fall_back" else (&"ack_attack"
			if u["moment"] == &"hq_attack" else &"ack_move"), 3, true)
	if u.has("answer_with") and u.get("answer") != null and is_instance_valid(u["answer"]):
		var a = u["answer"]
		_queue_line(cast.squad_voice(a), u["answer_with"], 2, _leader_body(a, null), a, 
			_now() + 0.01, {"order": true})
	if debug:
		print("[radio] on air %s (%.1f s) stress %.2f net %s" % [last, d, s, NET_NAME[_listen_net]])
	return d



const VOCAL_WORDS: = {&"laugh": "(laughs)", &"annoyed": "(sighs)", &"thinking": "Hmm ...", 
	&"breath": "(breathing)", &"cough": "(coughs)", &"sigh": "(sighs)"}

func _words(moment, take: Dictionary) -> String:
	var v = VOCAL_WORDS.get(StringName(moment))
	if v != null:
		return String(v)
	var t: = String(take.get("text", "")).replace("Sargent", "Sergeant")

	for d in ["1", "2", "3", "4"]:
		t = t.replace(" %s?" % d, "?")
	return t



func _named(text: String) -> bool:
	for w in BANTER.NAMED:
		if text.contains(w):
			return true
	return false




func promoted(rec, s) -> void :
	if enabled and game != null and not _hushed():
		banter.promoted(rec, s)



func general_promoted(word: StringName) -> void :
	if enabled and game != null and not _hushed():
		banter.general_promoted(word)




func paper_line(u, moment: StringName, prio: int, order: bool) -> void :
	if u == null or not enabled:
		return
	var extra: = {"paper": u, "team": int(u.side), "wind": 0.4}
	if order:
		extra["order"] = true
	_queue_line(cast.paper_voice(u), moment, prio, null, u, _now(), extra)


func paper_stress(u, v: float, blast: bool) -> void :
	if u != null:
		_add_stress(u, v, blast)




func war_line(u, moment: StringName, hq: bool, _text: String) -> void :
	if not enabled:
		return
	var c = game.get("campaign")
	var side: int = int(c.player_side) if c != null else int(game.get("player_team"))
	if hq or u == null:
		var extra: = {"hq": true, "team": side}

		if u != null and String(moment).begins_with("hq_"):
			extra["answer_paper"] = u
		_queue_line(RadioCast.hq(side), moment, 3, null, null, _now(), extra)
	else:
		_queue_line(cast.paper_voice(u), moment, 3, null, u, _now(), {"paper": u, "team": side, 
			"hq_ack": true})




func _who_word(u: Dictionary) -> String:
	if u.has("hq"):
		return "HQ"
	if u.has("paper") and u["paper"] != null:
		return String(u["paper"].label).to_upper()
	var who = u["who"]
	if who != null and is_instance_valid(who) and who is Vehicle:
		return Vehicle.KIND_NAME[int(who.kind)]
	var name: = ""
	var st = game.get("squad_talk")
	if st != null and who != null and is_instance_valid(who) and who is Soldier:
		name = st.name_of(who)
	var sq = u["sq"]
	if sq != null and is_instance_valid(sq) and sq is Squad and int(sq.callsign) > 0:
		return "%d  %s" % [int(sq.callsign), name] if name != "" else "SQUAD %d" % int(sq.callsign)
	return name



func line() -> String:
	return "net=%s heard=%d sent=%d bled=%d queue=%d %s last=%s" % [NET_NAME[_listen_net], heard_lines, 
		sent, bled, _queue.size(), banter.line(), last]
