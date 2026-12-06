class_name NetDefend
extends NetPart

















const KIND_STATE: = 56
const EVERY_MS: = 500

var _sent_at: = -1000000

var _t_states: = 0


var _t_card: = 0
var _t_card_why: = ""
const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000


func reset_client() -> void :
	_t_states = 0
	_t_card = 0
	_t_card_why = ""


func _defend() -> Defend:
	var d: = Defend.i
	return d if d != null and is_instance_valid(d) and d.game == game else null


func host_pack(b: StreamPeerBuffer) -> int:
	var d: = _defend()
	if d == null or d.hunt == null or not d.hunt.begun:
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	b.put_u8(d.phase)
	b.put_float(maxf(d.phase_left, 0.0))
	b.put_u16(clampi(d.wave, 0, 65535))
	b.put_u8(clampi(d.tier, 0, 255))
	b.put_u8(clampi(d.active, 0, 255))
	b.put_float(d.take)
	b.put_u8(clampi(d.in_ring.x, 0, 255))
	b.put_u8(clampi(d.in_ring.y, 0, 255))
	b.put_u16(clampi(d.reserve, 0, 65535))
	b.put_u16(clampi(d.reserve_start, 0, 65535))
	for t in 2:
		b.put_u16(clampi(int(d.alive[t]), 0, 65535))
		b.put_u16(clampi(int(d.coming[t]), 0, 65535))
		b.put_u16(clampi(int(d.kills[t]), 0, 65535))
		b.put_u16(clampi(int(d.hull_kills[t]), 0, 65535))
	b.put_u8(1 if d._last_sent else 0)
	b.put_u8(d.holders.size())
	for h in d.holders:
		b.put_u8(clampi(h, 0, 1))
	b.put_u32(d.news_n)
	b.put_utf8_string(String(d.news[d.news.size() - 1][1]) if not d.news.is_empty() else "")
	b.put_utf8_string(String(d.news[d.news.size() - 1][3]) if not d.news.is_empty() else "")
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var st: = {}
	st["phase"] = b.get_u8()
	st["left"] = b.get_float()
	st["wave"] = b.get_u16()
	st["tier"] = b.get_u8()
	st["active"] = b.get_u8()
	st["take"] = b.get_float()
	var rx: = b.get_u8()
	var ry: = b.get_u8()
	st["ring"] = Vector2i(rx, ry)
	st["reserve"] = b.get_u16()
	st["reserve_start"] = b.get_u16()
	st["alive0"] = b.get_u16()
	st["coming0"] = b.get_u16()
	st["kills0"] = b.get_u16()
	st["hulls0"] = b.get_u16()
	st["alive1"] = b.get_u16()
	st["coming1"] = b.get_u16()
	st["kills1"] = b.get_u16()
	st["hulls1"] = b.get_u16()
	st["last"] = b.get_u8() == 1
	var n: = b.get_u8()
	var hs: Array = []
	for _k in n:
		hs.append(b.get_u8())
	st["holders"] = hs
	st["news_n"] = b.get_u32()
	st["news"] = b.get_utf8_string()
	st["news_att"] = b.get_utf8_string()
	var d: = _defend()
	if d == null:
		return
	_t_states += 1
	d.state_from_host(st)




func test_report(r: Dictionary) -> void :
	var d: = _defend()
	if d == null:
		return
	var pts: Array = []
	for q: Dictionary in d.sites.points:
		pts.append([String(q.letter), roundi(q.at.x), roundi(q.at.z), bool(q.town)])
	r["defend"] = {"kind": d.kind, "rule": d.rule, "points": pts, "phase": d.phase, "wave": d.wave, 
		"active": d.active, "holders": d.holders.duplicate(), "take": d.take, "reserve": d.reserve, 
		"alive": d.alive.duplicate(), "states": _t_states, "lane": d.sites.lane_half, 
		"att_in": d.sites.att_in, "def_in": d.sites.def_in, "news": d.news_n, "flags": d.flags.size()}
	_test_card(r["defend"], d)




func _test_card(dr: Dictionary, d: Defend) -> void :
	var cmd = game.get("command")
	dr["console"] = DefendCards.console() and DefendCards.sidebar(game) != null
	dr["team"] = int(game.player_team)
	dr["force"] = int(game.player_force)
	if cmd == null or not is_instance_valid(cmd) or not DefendCards.console():
		return
	var cards: = 0
	for it: Dictionary in cmd.ring_items():
		if DefendCards.sells(int(cmd.team), int(it.tool)):
			cards += 1
	dr["cards"] = cards
	var t: int = CommandLayer.Tool.SQ_SUPPORT
	if _t_card == 0 and d.hunt.begun and d.hunt.clock > 24.0 and d.hunt.me() != null:
		var why: String = cmd.tool_locked(t)
		if why == "" and int(cmd.budget()) < int(ceil(cmd.price_of(t))):
			why = "NEEDS SUPPLY"
		if why == "":
			_t_card = 1 if cmd._buy_unit(t, false) else -1
		_t_card_why = why
	dr["card"] = _t_card
	dr["card_why"] = _t_card_why
	dr["my_squads"] = SQUAD_NUMBERS.squads_of(game, int(game.player_team), int(game.player_force)).size()


func test_finish(last: Dictionary) -> int:
	var d: = _defend()
	if d == null:
		return 0
	var dr: Dictionary = last.get("defend", {})
	if dr.is_empty():
		return ng._test_check(false, "DEFEND: the joiner's report holds no DEFEND")
	var fails: = 0
	var mine: Array = []
	for q: Dictionary in d.sites.points:
		mine.append([String(q.letter), roundi(q.at.x), roundi(q.at.z), bool(q.town)])
	var theirs: Array = dr.get("points", [])
	var same: = mine.size() == theirs.size() and int(dr.kind) == d.kind and int(dr.rule) == d.rule
	if same:
		for n in mine.size():
			var a: Array = mine[n]
			var b: Array = theirs[n]
			if String(a[0]) != String(b[0]) or absi(int(a[1]) - int(b[1])) > 1 or absi(int(a[2]) - int(b[2])) > 1\
			or bool(a[3]) != bool(b[3]):
				same = false
	fails += ng._test_check(same, "DEFEND: the joiner's points are the host's (%d, %d: letters, places, towns)" % [
		mine.size(), theirs.size()])
	var ends: bool = (dr.get("att_in", Vector3.INF) as Vector3).distance_to(d.sites.att_in) < 1.0\
	and (dr.get("def_in", Vector3.INF) as Vector3).distance_to(d.sites.def_in) < 1.0\
	and absf(float(dr.get("lane", 0.0)) - d.sites.lane_half) < 0.5
	fails += ng._test_check(ends, "DEFEND: the joiner's strip is the host's (its two ends and its width)")
	fails += ng._test_check(int(dr.get("states", 0)) >= 5, 
		"DEFEND: the state reached the joiner (%d states)" % int(dr.get("states", 0)))

	var near: bool = absi(int(dr.wave) - d.wave) <= 1 and absi(int(dr.active) - d.active) <= 1
	fails += ng._test_check(near, "DEFEND: the joiner's wave and point are the host's (wave %d, %d; point %d, %d; phase %s, %s)" % [
		int(dr.wave), d.wave, int(dr.active), d.active, Defend.PHASE_NAME[clampi(int(dr.phase), 0, 4)], 
		Defend.PHASE_NAME[d.phase]])
	var held: = 0
	var hs: Array = dr.get("holders", [])
	for n in mini(hs.size(), d.holders.size()):
		if int(hs[n]) == d.holders[n]:
			held += 1
	fails += ng._test_check(held >= d.holders.size() - 1, 
		"DEFEND: the joiner's points held as the host's (%d of %d at the last report)" % [held, d.holders.size()])
	var al: Array = dr.get("alive", [0, 0])
	fails += ng._test_check(absi(int(al[0]) - int(d.alive[0])) <= 10 and absi(int(al[1]) - int(d.alive[1])) <= 16, 
		"DEFEND: each side's men on the map, joiner %d / %d, host %d / %d" % [int(al[0]), int(al[1]), int(d.alive[0]), 
			int(d.alive[1])])
	fails += ng._test_check(int(dr.get("flags", 0)) == d.flags.size() and d.flags.size() == d.sites.points.size(), 
		"DEFEND: a flag a point on the joiner (%d, host %d)" % [int(dr.get("flags", 0)), d.flags.size()])
	if d.rule == Defend.Rule.RESERVES:
		fails += ng._test_check(absi(int(dr.reserve) - d.reserve) <= 24, 
			"DEFEND: the reserve on the joiner (%d, host %d)" % [int(dr.reserve), d.reserve])
	fails += ng._test_check(int(dr.get("news", 0)) >= maxi(d.news_n - 1, 1), 
		"DEFEND: the news reached the joiner (%d lines told of %d)" % [int(dr.get("news", 0)), d.news_n])
	if DefendCards.console():
		fails += ng._test_check(bool(dr.get("console", false)) and int(dr.get("cards", 0)) >= 8, 
			"DEFEND: the console up on the joiner with its unit cards (%d)" % int(dr.get("cards", 0)))
		if int(dr.get("card", 0)) == 1:
			var jt: = int(dr.get("team", -1))
			var jf: = int(dr.get("force", -1))
			var got: = 0
			var made: = false
			for sq in game.squads:
				if is_instance_valid(sq) and sq.team == jt and sq.has_meta(&"card")\
				and int(sq.get_meta(&"card")) == SquadCards.SUPPORT_CARD and SupplyNet.squad_force(sq) == jf:
					got += 1
					made = made or (sq.formed and sq.callsign > 0)
			fails += ng._test_check(got >= 1 and made, 
				"DEFEND: the joiner's click on a card is his squad on the host (SUPPORT SQUAD: %d, formed and numbered %s)" % [got, 
					str(made)])
			fails += ng._test_check(int(dr.get("my_squads", 0)) >= 1, 
				"DEFEND: ...and on the joiner's own list of squads (%d)" % int(dr.get("my_squads", 0)))
		else:
			print("[nettest] SKIP  DEFEND: the joiner's card was never open to it (%s, %d)" % [String(dr.get("card_why", "")), 
				int(dr.get("card", 0))])
	return fails
