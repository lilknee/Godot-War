class_name NetHunt
extends NetPart



















const EV: = 253
const KIND_STATE: = 37
const EVERY_MS: = 1000
enum Op{BEGIN, OUT, OVER, DROP, TAKEN, LOAD, NOTE_FOR}

var hunt: Hunt = null
var _sent_at: = -1000000

var _t_begun: = 0
var _t_outs: = 0
var _t_over: = 0
var _t_states: = 0
var _t_drops: = 0
var _t_taken: = 0
var _t_loads: = 0
var _t_buys: = 0

var _t_said: = 0


static func of(g: Node) -> NetHunt:
	var n = g.get("net_game") if g != null else null
	if n == null:
		return null
	for p in n.parts:
		if p is NetHunt:
			return p
	return null


func event_range() -> Vector2i:
	return Vector2i(EV, EV)


func kinds() -> Array[int]:
	return [KIND_STATE]


func _hunt() -> Hunt:
	if hunt == null or not is_instance_valid(hunt):
		hunt = game.hunt if game != null else null
	return hunt


func _rec(a: Array) -> void :
	if Net.tells() and ng != null:
		ng.rec(a)



func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	b.put_var(ev.slice(1), false)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	var rest = b.get_var(false)
	var out: Array = [code]
	if rest is Array:
		out.append_array(rest)
	return out


func send_begin() -> void :
	var h: = _hunt()
	if h != null:
		_rec([EV, Op.BEGIN, h.homes.duplicate(), h.clock])


func send_out(seat: String, place: int) -> void :
	_rec([EV, Op.OUT, seat, place])


func send_over(winner: int) -> void :
	var h: = _hunt()
	if h == null:
		return

	_rec([EV, Op.OVER, winner, h.tally(), int(h.forfeited)])


func send_drop(id: int, kind: int, at: Vector3, bearing: float) -> void :
	_rec([EV, Op.DROP, id, kind, at, bearing])


func send_taken(id: int, team: int) -> void :
	_rec([EV, Op.TAKEN, id, team])


func send_load(kind: int, team: int, at: Vector3, id: int, hull: int, n: int, col: int) -> void :
	_rec([EV, Op.LOAD, kind, team, at, id, hull, n, col])


func send_note_for(seat: String, words: String) -> void :
	_rec([EV, Op.NOTE_FOR, seat, words])



func says(what: String, args: Array) -> void :
	if game.command != null:
		game.command._net_send("@hunt", [what, args])



func heard(team: int, force: int, what: String, a: Array) -> void :
	var h: = _hunt()
	if h == null:
		return
	match what:
		"buy":
			if a.size() == 2 and a[0] is String and a[1] is Vector3:
				_t_buys += 1
				var why: String = h.buy_for(team, force, a[0], a[1])
				if why != "":
					send_note_for(PlayerColour.seat_of(team, force), why)



func host_join_events() -> Array:
	var h: = _hunt()
	if h == null or not h.begun:
		return []
	var out: Array = [[EV, Op.BEGIN, h.homes.duplicate(), h.clock]]
	for p in h.players:
		if p.out:
			out.append([EV, Op.OUT, p.seat, p.place])

	for d in h.drops.drops:
		if not d.taken:
			out.append([EV, Op.DROP, d.id, d.kind, d.at, 0.0, d.down])
	return out


func apply_event(e: Array) -> void :
	var h: = _hunt()
	if h == null or e.size() < 2:
		return
	match int(e[1]):
		Op.BEGIN:
			_t_begun += 1
			if e.size() >= 4 and e[2] is Array:
				h.begun_from_host(e[2], float(e[3]))
		Op.OUT:
			_t_outs += 1
			if e.size() >= 4:
				h.out_from_host(String(e[2]), int(e[3]))
		Op.OVER:
			_t_over += 1
			if e.size() >= 4 and e[3] is Array:
				if e.size() >= 5 and typeof(e[4]) == TYPE_INT:
					h.forfeited = int(e[4])
				h.over_from_host(int(e[2]), e[3])
		Op.DROP:
			_t_drops += 1
			if e.size() >= 6 and e[4] is Vector3 and h.drops.of(int(e[2])) == null:
				h.drops.start(int(e[2]), int(e[3]), e[4], float(e[5]), e.size() >= 7 and bool(e[6]))
		Op.TAKEN:
			_t_taken += 1
			if e.size() >= 4:
				h.drops.took(int(e[2]), int(e[3]))
		Op.LOAD:
			_t_loads += 1
			if e.size() >= 9 and e[4] is Vector3:
				h.shop.start(int(e[2]), int(e[3]), e[4], int(e[5]), int(e[6]), int(e[7]), int(e[8]))
		Op.NOTE_FOR:
			if e.size() >= 4 and String(e[2]) == h.my_seat():
				h.hud.feed_line(String(e[3]))


func host_pack(b: StreamPeerBuffer) -> int:
	var h: = _hunt()
	if h == null or not h.begun:
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	b.put_float(h.clock)
	b.put_u8(h.players.size())
	for p in h.players:
		b.put_u8(h.slots.seats().find(p.seat))
		b.put_u16(mini(p.standing, 65535))
		b.put_u8(mini(p.hulls_left, 255))

		b.put_u8(mini(p.crew, 255))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var clock: = b.get_float()
	var n: = b.get_u8()
	var rows: Array = []
	for _i in n:
		rows.append([b.get_u8(), b.get_u16(), b.get_u8(), b.get_u8()])
	var h: = _hunt()
	if h == null:
		return
	_t_states += 1
	h.state_from_host(clock, rows)




func test_report(r: Dictionary) -> void :
	var h: = _hunt()
	if h == null:
		return
	var mine: = 0
	var tape_ok: = 0
	var tape_all: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != game.player_team:
			continue
		if int(s.force) == game.player_force:
			mine += 1
		tape_all += 1
		if (s.get("_tape_was") as Color).is_equal_approx(PlayerColour.tape(s.team, int(s.force), Color(0, 0, 0, 0)))\
		or not PlayerColour.enabled:
			tape_ok += 1
	var standing: = 0
	for p in h.players:
		standing += p.standing
	var ring_r: = -1.0
	if h.ring != null and not h.ring.centres.is_empty():
		ring_r = float(h.ring.now(h.clock)[1])

	if _t_said == 0 and h.begun and h.clock > 20.0 and h.me() != null and h.me().standing > 0:
		_t_said = 1 if h.buy("ammo") == "" else 0
	r["hunt"] = {"begun": h.begun, "seat": h.my_seat(), "team": game.player_team, "force": game.player_force, 
		"ground": int(game.cfg.sandbox_ground), "homes": h.homes, "players": h.players.size(), "mine": mine, 
		"tape_ok": tape_ok, "tape_all": tape_all, "standing": standing, "outs": _t_outs, "over": _t_over, 
		"winner": h.winner, "states": _t_states, "clock": h.clock, "teams": h.teams, "drops": _t_drops, 
		"taken": _t_taken, "loads": _t_loads, "ring_r": ring_r, "said": _t_said, 
		"supply": float(game.supply.balance(game.player_team)) if game.supply != null else -1.0}


func test_finish(last: Dictionary) -> int:
	var h: = _hunt()
	if h == null:
		return 0
	var hr: Dictionary = last.get("hunt", {})
	if hr.is_empty():
		return ng._test_check(false, "SEARCH AND DESTROY: the joiner's report holds no match")
	var fails: = 0
	fails += ng._test_check(int(hr.ground) == int(game.cfg.sandbox_ground) and int(hr.players) == h.players.size(), 
		"SEARCH AND DESTROY: the joiner plays the host's map and seats (map %d, %d; players %d, %d)" % [
			int(hr.ground), int(game.cfg.sandbox_ground), int(hr.players), h.players.size()])
	var homes: Array = hr.get("homes", [])
	var same: = homes.size() == h.homes.size()
	for k in mini(homes.size(), h.homes.size()):
		same = same and (homes[k] as Vector3).distance_to(h.homes[k]) < 1.0
	fails += ng._test_check(bool(hr.begun) and same, 
		"SEARCH AND DESTROY: the armies down on the joiner and every team's start the host's (%d teams)" % h.homes.size())
	if h.ring != null and not h.ring.centres.is_empty():
		var hr_r: = float(h.ring.now(h.clock)[1])
		fails += ng._test_check(absf(float(hr.get("ring_r", -1.0)) - hr_r) < 25.0, 
			"SEARCH AND DESTROY: the joiner's circle the host's (radius %.0f, host %.0f)" % [float(hr.get("ring_r", -1.0)), hr_r])
	if h.drops != null and h.drops.dealt > 0:
		fails += ng._test_check(int(hr.get("drops", 0)) >= mini(h.drops.dealt, 1), 
			"SEARCH AND DESTROY: the drops on the joiner (%d told, %d dealt)" % [int(hr.get("drops", 0)), h.drops.dealt])
	else:
		print("[nettest] SKIP  SEARCH AND DESTROY: no drop dealt yet (the first at %.0f s)" % HuntDrops.FIRST_S)
	if int(hr.get("said", 0)) > 0:
		fails += ng._test_check(_t_buys >= 1 and h.shop.bought >= 1, 
			"SEARCH AND DESTROY: the joiner's purchase reached the host's shop (%d heard, %d bought)" % [_t_buys, h.shop.bought])

	if h.shop != null and h.shop.bought - h.shop.by_road > 0:
		fails += ng._test_check(int(hr.get("loads", 0)) >= 1, 
			"SEARCH AND DESTROY: the shop's loads on the joiner (%d told, %d bought)" % [int(hr.get("loads", 0)), 
				h.shop.bought - h.shop.by_road])
	if game.supply != null and float(hr.get("supply", -1.0)) >= 0.0:
		var hs: = float(game.supply.balance(int(hr.team)))
		fails += ng._test_check(absf(float(hr.supply) - hs) <= 60.0, 
			"SEARCH AND DESTROY: the joiner's team supply the host's (%.0f, host %.0f)" % [float(hr.supply), hs])
	var seat: = String(hr.get("seat", ""))
	var jp = h.player_at(seat)
	fails += ng._test_check(jp != null and int(hr.team) == jp.side and int(hr.force) == jp.force, 
		"SEARCH AND DESTROY: the joiner commands its seat %s (side %d force %d)" % [seat, int(hr.team), int(hr.force)])
	fails += ng._test_check(int(hr.mine) > 0, "SEARCH AND DESTROY: the joiner's own men on its screen (%d)" % int(hr.mine))
	fails += ng._test_check(int(hr.tape_all) > 0 and int(hr.tape_ok) == int(hr.tape_all), 
		"SEARCH AND DESTROY: every man of its side in his player's tape on the joiner (%d of %d)" % [int(hr.tape_ok), int(hr.tape_all)])
	var standing: = 0
	for p in h.players:
		standing += p.standing
	fails += ng._test_check(int(hr.states) > 0 and absi(int(hr.standing) - standing) <= 8, 
		"SEARCH AND DESTROY: men standing, joiner %d, host %d" % [int(hr.standing), standing])
	var outs: = 0
	for p in h.players:
		outs += 1 if p.out else 0
	if outs == 0:
		print("[nettest] SKIP  SEARCH AND DESTROY: nobody out yet (`--huntend=S` brings the end)")
	else:
		fails += ng._test_check(int(hr.outs) >= outs, "SEARCH AND DESTROY: players out, joiner told of %d, host %d" % [int(hr.outs), outs])
	if h.over:
		fails += ng._test_check(int(hr.over) >= 1 and int(hr.winner) == h.winner, 
			"SEARCH AND DESTROY: the end on the joiner (winner %d, host's %d)" % [int(hr.winner), h.winner])
	return fails
