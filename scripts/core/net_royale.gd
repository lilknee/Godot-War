class_name NetRoyale
extends NetPart












const EV: = 252
const KIND_STATE: = 36
const EVERY_MS: = 500


enum Op{BEGIN, JUMP, SPOTS, LOAD, TURN, TENT, NOTE, NOTE_FOR, OUT, OVER, BUBBLE, MARKS, CIRCLE, CACHES, CACHE_OPEN, 
	CACHE_NEW, PACT}

var royale: Royale = null
var _sent_at: = -1000000


static func of(g: Node) -> NetRoyale:
	var n = g.get("net_game") if g != null else null
	if n == null:
		return null
	for p in n.parts:
		if p is NetRoyale:
			return p
	return null


func event_range() -> Vector2i:
	return Vector2i(EV, EV)


func kinds() -> Array[int]:
	return [KIND_STATE]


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


func _begin_event() -> Array:
	var r: = royale
	var fs: Array = []
	var men: Array = []
	for s in r.sides:
		fs.append(s.faction)
		for m in s.men:

			if is_instance_valid(m) and not game.soldiers.has(m):
				men.append(NetSoldier.spawn_data(m))

	var starts: Array = []
	for s in r.sides:
		starts.append(s.spot)
	return [EV, Op.BEGIN, r.dice, r.last_spot, r.drop.plane_from, r.drop.plane_dir, fs, men, r.drop.city_at, r.drop.city_r, 
		r.ring.radii[0] if not r.ring.radii.is_empty() else 0.0, starts]


func send_begin() -> void :
	_rec(_begin_event())


func _jump_event(s: Royale.Party) -> Array:
	var names: Array = []
	for m in s.men:
		names.append(String(m.name) if is_instance_valid(m) else "")
	return [EV, Op.JUMP, s.team, s.spots, names, s.faction]


func send_jump(s: Royale.Party) -> void :
	_rec(_jump_event(s))



func host_join_events() -> Array:
	var r: = _royale()
	if r == null or r.phase == Royale.Phase.PICK:
		return []
	var out: Array = [_begin_event()]

	if r.loot != null:
		out.append([EV, Op.CACHES, r.loot.wire_list()])
	if r.pact != null:
		for t in r.pact.ally:
			if int(t) < int(r.pact.ally[t]):
				out.append([EV, Op.PACT, "formed", int(t), int(r.pact.ally[t])])
	for s in r.sides:
		if s.jumped and r.drop.up_count(s.team) > 0:
			out.append(_jump_event(s))
		var tent = r.shop.tents.get(s.team)
		if tent != null and is_instance_valid(tent):
			out.append([EV, Op.TENT, s.team, tent.global_position, r.shop.is_post(tent)])
	return out



func forget_stand_in(m: Soldier) -> void :
	for p in ng.parts:
		if p is NetCommand:
			p.forget_filled(m)


func send_spots(team: int, spots: Array) -> void :
	_rec([EV, Op.SPOTS, team, spots])


func send_load(l: RoyaleDrop.Load) -> void :
	_rec([EV, Op.LOAD, l.kind, l.team, l.at, l.id, l.hull])


func send_turn(m: Soldier, to_t: int) -> void :
	_rec([EV, Op.TURN, ng.assign_id(m), to_t])


func send_tent(team: int, at: Vector3, post: bool) -> void :
	_rec([EV, Op.TENT, team, at, post])


func send_note(words: String) -> void :
	_rec([EV, Op.NOTE, words])


func send_note_for(team: int, words: String) -> void :
	_rec([EV, Op.NOTE_FOR, team, words])


func send_out(team: int, place: int) -> void :
	_rec([EV, Op.OUT, team, place])


func send_over(w: int) -> void :

	var tally: Array = []
	for s in royale.sides:
		tally.append([s.kills, s.turned, s.place, s.story])
	_rec([EV, Op.OVER, w, tally])


func send_bubble(m: Soldier, words: String) -> void :
	_rec([EV, Op.BUBBLE, ng.assign_id(m), words])


func send_marks(team: int, marks: Array) -> void :
	_rec([EV, Op.MARKS, team, marks])


func send_circle(team: int, at: Vector3, r: float, t: float, what: int) -> void :
	_rec([EV, Op.CIRCLE, team, at, r, t, what])



func send_caches(list: Array) -> void :
	_rec([EV, Op.CACHES, list])


func send_cache_open(id: int, team: int) -> void :
	_rec([EV, Op.CACHE_OPEN, id, team])


func send_cache_new(id: int, kind: int, at: Vector3) -> void :
	_rec([EV, Op.CACHE_NEW, id, kind, at])



func send_pact(what: String, a: int, b: int) -> void :
	_rec([EV, Op.PACT, what, a, b])


func apply_event(e: Array) -> void :
	var r: = _royale()
	if r == null:
		return
	match int(e[1]):
		Op.BEGIN:
			r.begin_from_host(int(e[2]), e[3], e[4], e[5], e[6], e[7], e[8], float(e[9]), float(e[10]), 
				e[11] if e.size() > 11 and e[11] is Array else [])
		Op.JUMP:
			var team: int = e[2]
			var spots: Array = e[3]
			var names: Array = e[4]
			var s: Royale.Party = r.sides[team]
			s.jumped = true
			s.spots = spots
			s.faction = int(e[5])
			if not spots.is_empty():
				s.spot = spots[0]
			for i in mini(spots.size(), names.size()):
				var body: Soldier = r.drop.copy_named(str(names[i]))

				if body != null:
					r.drop.add_man(body, team, i, spots[i], float(i) * RoyaleDrop.EXIT_GAP)
		Op.SPOTS:
			var team: int = e[2]
			r.sides[team].spots = e[3]
			r.drop.retarget(team, e[3])
		Op.LOAD:
			_t_loads += 1
			r.drop.send_load(int(e[2]), int(e[3]), e[4], int(e[5]), int(e[6]))
		Op.TURN:
			var m = ng.obj(int(e[2]))
			if m is Soldier:
				_t_turns += 1
				r.turned_from_host(m, int(e[3]))
		Op.TENT:
			r.shop.tents[int(e[2])] = r.shop._raise_tent(int(e[2]), e[3], bool(e[4]))
		Op.NOTE:
			r.hud.feed_line(String(e[2]))
		Op.NOTE_FOR:
			if int(e[2]) == game.player_team:
				r.hud.feed_line(String(e[3]))
		Op.OUT:
			_t_outs += 1
			r.out_from_host(int(e[2]), int(e[3]))
		Op.OVER:
			r.over_from_host(int(e[2]), e[3])
		Op.BUBBLE:
			var m = ng.obj(int(e[2]))
			if m is Soldier:
				r.hud.bubble(m, String(e[3]))
		Op.MARKS:
			if int(e[2]) == game.player_team:
				r.hud.add_marks(e[3])
		Op.CIRCLE:
			if int(e[2]) < 0 or int(e[2]) == game.player_team:
				r.hud.add_circle(e[3], float(e[4]), float(e[5]), int(e[6]))
		Op.CACHES:
			if r.loot != null and e.size() > 2 and e[2] is Array:
				_t_caches = (e[2] as Array).size()
				r.loot.from_host_list(e[2])
		Op.CACHE_OPEN:
			if r.loot != null:
				_t_opened += 1
				r.loot.opened_from_host(int(e[2]))
		Op.CACHE_NEW:
			if r.loot != null and e.size() > 4 and e[4] is Vector3:
				r.loot.add(int(e[3]), e[4], true, int(e[2]))
		Op.PACT:
			if r.pact != null and e.size() > 4:
				_t_pacts += 1
				r.pact.from_host(String(e[2]), int(e[3]), int(e[4]))


func _royale() -> Royale:
	if royale == null or not is_instance_valid(royale):
		royale = game.royale
	return royale


func host_pack(b: StreamPeerBuffer) -> int:
	var r: = _royale()
	if r == null or r.phase == Royale.Phase.PICK:
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	b.put_float(r.clock)
	b.put_u8(r.phase)
	b.put_u8(r.sides_left)
	b.put_u8(mini(r.men_left, 255))

	b.put_u8(r.sides.size())
	for s in r.sides:
		b.put_u16(mini(int(s.supply), 65535))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var clock: = b.get_float()
	var ph: = b.get_u8()
	var left: = b.get_u8()
	var men: = b.get_u8()
	var sup: Array = []
	for _i in b.get_u8():
		sup.append(b.get_u16())
	var r: = _royale()
	if r == null:
		return

	if absf(r.clock - clock) > 1.0:
		r.clock = clock
	else:
		r.clock = lerpf(r.clock, clock, 0.25)
	if ph != Royale.Phase.PICK and r.phase == Royale.Phase.PICK:
		return
	if ph != Royale.Phase.OVER:
		r.phase = ph
	r.sides_left = left
	r.men_left = men
	for i in mini(sup.size(), r.sides.size()):
		r.sides[i].supply = float(sup[i])





func says(what: String, args: Array) -> void :
	if game.command != null:
		game.command._net_send("@royale", [what, args])



func heard(team: int, what: String, a: Array) -> void :
	var r: = _royale()
	if r == null:
		return
	match what:
		"pick":
			if a.size() == 3 and a[0] is Array and a[1] is Array:
				r.pick(team, a[0], a[1], int(a[2]))
		"jump":
			_t_jumps += 1 if r.jump(team) else 0
		"spot":
			if a.size() == 1 and a[0] is Vector3 and (a[0] as Vector3).is_finite():
				_t_spots += 1
				r.set_spot(team, a[0])
		"buy":
			if a.size() == 2 and a[0] is String and a[1] is Vector3 and (a[1] as Vector3).is_finite():
				_t_buys += 1 if r.shop.order(team, a[0], a[1]) == "" else 0
		"loot":
			if a.size() == 1 and a[0] is Vector3 and (a[0] as Vector3).is_finite():
				for s in game.near(a[0], 4.0):
					if s.dead and s.global_position.distance_to(a[0]) < 3.0:
						r.hud.loot_for(team, s, [])
						break
		"cam":
			if a.size() == 2 and a[0] is Vector3 and (a[0] as Vector3).is_finite():
				r.set_cam(team, a[0], clampf(float(a[1]), 8.0, 400.0))

		"cache":
			if r.loot != null and a.size() == 1:
				_t_cache_orders += 1
				var why: String = r.loot.order(team, r.loot.by_id(int(a[0])), [])
				if why != "":
					send_note_for(team, why)
		"wounded":
			if r.wounded != null and a.size() == 1 and a[0] is Vector3 and (a[0] as Vector3).is_finite():
				var best: Soldier = null
				var best_d: = 2.5
				for s in game.near(a[0], 4.0):
					if s.downed and not s.dead and s.global_position.distance_to(a[0]) < best_d:
						best_d = s.global_position.distance_to(a[0])
						best = s
				var why: String = r.wounded.order(team, best, []) if best != null else "NOT WOUNDED"
				if why != "":
					send_note_for(team, why)
		"pact":
			if r.pact != null and a.size() == 2:
				var other: = int(a[1])
				match String(a[0]):
					"offer":
						var why: String = r.pact.offer(team, other)
						if why != "" and r.sides[clampi(other, 0, r.sides.size() - 1)].human:
							send_note_for(team, why)
					"yes":
						r.pact.answer(team, true)
					"no":
						r.pact.answer(team, false)
					"end":
						r.pact.end(team)
		"kit":
			if r.loot != null:
				var why: String = r.loot.use_kit(team)
				send_note_for(team, why if why != "" else "A MAN GOES TO MEND YOUR HULL")
		"give":
			if r.pact != null and a.size() == 2:
				var why: String = r.pact.give(team, int(a[0]), int(a[1]))
				if why != "":
					send_note_for(team, why)




var _t_loads: = 0
var _t_turns: = 0
var _t_outs: = 0
var _t_up: = 0
var _t_said: = 0
var _t_jumps: = 0
var _t_spots: = 0
var _t_buys: = 0
var _t_caches: = 0
var _t_opened: = 0
var _t_pacts: = 0
var _t_cache_orders: = 0



func test_report(r: Dictionary) -> void :
	var ro: = _royale()
	if ro == null:
		return
	_t_up = maxi(_t_up, ro.drop.men.size())
	var l: Array = ro.ring.now(ro.clock)
	var mine: Royale.Party = ro.sides[clampi(game.player_team, 0, ro.sides.size() - 1)]
	r["br"] = {"dice": ro.dice, "phase": ro.phase, "clock": ro.clock, "c": l[0], "r": l[1], "up": _t_up, 
		"made": ro.drop.copies_made, "woke": ro.drop.copies_woken, "jump": ro.drop.wake_jump_max, "supply": mine.supply, "loads": _t_loads, 
		"turns": _t_turns, "outs": _t_outs, "men": ro.men_left, "winner": ro.winner}


	if RoyaleRules.on:
		var shut: = 0
		if ro.loot != null:
			for c in ro.loot.caches:
				if not c.taken:
					shut += 1
		r["br"]["made_over"] = true
		r["br"]["caches"] = ro.loot.caches.size() if ro.loot != null else 0
		r["br"]["shut"] = shut
		r["br"]["opened_heard"] = _t_opened
		r["br"]["pacts"] = _t_pacts
		r["br"]["ally"] = ro.pact.ally_of(game.player_team) if ro.pact != null else -1
		r["br"]["mine"] = game.soldiers.filter( func(o): return is_instance_valid(o) and o.team == game.player_team and not o.dead).size()
		if _t_said == 0 and ro.phase == Royale.Phase.FIGHT and ro.loot != null and not ro.loot.caches.is_empty():
			_t_said = 1
			var pick = null
			var near: Array = ro.loot.seen_by(game.player_team, 1)
			if not near.is_empty():
				pick = near[0]
			else:
				for c in ro.loot.caches:
					if not c.taken:
						pick = c
						break
			if pick != null:
				says("cache", [pick.id])
			for s in ro.sides:
				if s.team != game.player_team and not s.out and ro.pact.ally_of(s.team) < 0:
					says("pact", ["offer", s.team])
					break
		elif _t_said == 1 and mine.supply >= 150.0:
			for s in game.soldiers:
				if is_instance_valid(s) and s.team == game.player_team and not s.dead:
					_t_said = 2
					says("buy", ["ammo", s.global_position])
					break
		return
	if _t_said == 0 and ro.phase == Royale.Phase.FLIGHT:
		_t_said = 1
		says("spot", [ro.home_of(game.player_team)])
		says("jump", [])
	elif _t_said == 1 and mine.supply >= 150.0:
		for s in game.soldiers:
			if is_instance_valid(s) and s.team == game.player_team and not s.dead:
				_t_said = 2
				says("buy", ["ammo", s.global_position])
				break



func _test_made_over(br: Dictionary) -> int:
	var ro: = _royale()
	var fails: = 0
	fails += ng._test_check(bool(br.get("made_over", false)), "SQUADS: the joiner plays the made-over rules (the config's word)")
	var n: int = ro.loot.caches.size() if ro.loot != null else 0
	fails += ng._test_check(n > 0 and absi(int(br.get("caches", 0)) - n) <= 2, 
		"SQUADS: the joiner holds the host's caches (joiner %d, host %d)" % [int(br.get("caches", 0)), n])
	if ro.loot == null or ro.loot.opened == 0:
		print("[nettest] SKIP  SQUADS: no cache opened yet")
	else:
		fails += ng._test_check(int(br.get("opened_heard", 0)) >= ro.loot.opened - 1, 
			"SQUADS: caches opened reach the joiner (told %d, host %d)" % [int(br.get("opened_heard", 0)), ro.loot.opened])
	fails += ng._test_check(_t_cache_orders >= 1, "SQUADS: the joiner's click on a cache heard (%d)" % _t_cache_orders)
	fails += ng._test_check(int(br.get("pacts", 0)) >= 1 or (ro.pact != null and ro.pact.formed + ro.pact.ended == 0), 
		"SQUADS: an alliance's word reached the joiner (%d heard; host formed %d)" % [int(br.get("pacts", 0)), 
			ro.pact.formed if ro.pact != null else -1])
	fails += ng._test_check(_t_buys >= 1 and int(br.loads) >= 1, 
		"SQUADS: the joiner's purchase taken (%d) and its load on its screen (%d)" % [_t_buys, int(br.loads)])
	fails += ng._test_check(float(br.supply) > 0.0, "SQUADS: its supply on its screen (%d)" % int(br.supply))
	fails += ng._test_check(int(br.get("mine", 0)) >= 1, "SQUADS: its own men on its map (%d)" % int(br.get("mine", 0)))
	fails += ng._test_check(absi(int(br.men) - ro.men_left) <= 6, "SQUADS: men left, joiner %d, host %d" % [int(br.men), ro.men_left])
	return fails



func test_finish(last: Dictionary) -> int:
	var ro: = _royale()
	if ro == null:
		return 0
	var br: Dictionary = last.get("br", {})
	if br.is_empty():
		return ng._test_check(false, "BATTLE ROYALE: the joiner's report holds no match")
	var fails: = 0
	fails += ng._test_check(int(br.dice) == ro.dice and int(br.phase) != Royale.Phase.PICK, 
		"BATTLE ROYALE: the joiner plays the host's match (dice %d, %d; phase %d)" % [int(br.dice), ro.dice, int(br.phase)])

	if RoyaleRules.on:
		return fails + _test_made_over(br)
	var l: Array = ro.ring.now(float(br.clock))
	fails += ng._test_check((l[0] as Vector2).distance_to(br.c) < 0.5 and absf(float(l[1]) - float(br.r)) < 0.5, 
		"BATTLE ROYALE: the guns' line the same at %.0f s (joiner r %.1f, host r %.1f)" % [float(br.clock), float(br.r), float(l[1])])
	fails += ng._test_check(int(br.up) >= 10, "BATTLE ROYALE: canopies on the joiner, %d men up at once" % int(br.up))
	fails += ng._test_check(int(br.made) >= 80 and int(br.woke) >= int(br.made) - 5, 
		"BATTLE ROYALE: each man one body on the joiner, %d made at the opening, %d woken on the ground" % [int(br.made), int(br.woke)])
	fails += ng._test_check(_t_spots >= 1 and _t_jumps >= 1, "BATTLE ROYALE: the joiner's spot and jump heard (%d, %d)" % [_t_spots, _t_jumps])
	fails += ng._test_check(int(br.woke) > 0 and float(br.get("jump", 99.0)) < 4.0, 
		"BATTLE ROYALE: every copy came down where the host's man did, a moved spot sent (the furthest %.1f m off)" % float(br.get("jump", 99.0)))
	fails += ng._test_check(_t_buys >= 1 and int(br.loads) >= 1, 
		"BATTLE ROYALE: the joiner's purchase taken (%d) and every load on its screen (%d)" % [_t_buys, int(br.loads)])
	fails += ng._test_check(float(br.supply) > 0.0, "BATTLE ROYALE: its supply on its screen (%d)" % int(br.supply))
	fails += ng._test_check(absi(int(br.men) - ro.men_left) <= 6, "BATTLE ROYALE: men left, joiner %d, host %d" % [int(br.men), ro.men_left])
	var outs: = 0
	for s in ro.sides:
		outs += 1 if s.out else 0
	if outs == 0:
		print("[nettest] SKIP  BATTLE ROYALE: no squad out yet")
	else:
		fails += ng._test_check(int(br.outs) >= outs - 1, "BATTLE ROYALE: squads out, joiner told of %d, host %d" % [int(br.outs), outs])
	if ro.phase == Royale.Phase.OVER:
		fails += ng._test_check(int(br.phase) == Royale.Phase.OVER and int(br.winner) == ro.winner, 
			"BATTLE ROYALE: the end on the joiner (phase %d, winner %d, host's %d)" % [int(br.phase), int(br.get("winner", -9)), ro.winner])
	else:
		print("[nettest] SKIP  BATTLE ROYALE: no end yet (`--royaleend=S` brings it)")
	if ro.turned_total == 0:
		print("[nettest] SKIP  BATTLE ROYALE: nobody turned yet")
	else:
		fails += ng._test_check(int(br.turns) >= ro.turned_total - 1, "BATTLE ROYALE: men turned, joiner told of %d, host %d" % [int(br.turns), ro.turned_total])
	return fails
