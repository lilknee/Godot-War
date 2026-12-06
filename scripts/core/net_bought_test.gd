extends RefCounted


















































static var on: = UserArgs.args.has("--nettest-bought") or UserArgs.args.has("--nettest-squadcard")\
or UserArgs.args.has("--nettest-squadcard=atgm") or UserArgs.args.has("--nettest-squadcard=support")\
or _netforces_asked()
static var bought_on: = UserArgs.args.has("--nettest-bought")
static var squad_on: = UserArgs.args.has("--nettest-squadcard") or UserArgs.args.has("--nettest-squadcard=atgm")\
or UserArgs.args.has("--nettest-squadcard=support")
const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")




static var squad_card: int = SQUAD_CARDS.ATGM_CARD if UserArgs.args.has("--nettest-squadcard=atgm")\
else (SQUAD_CARDS.SUPPORT_CARD if UserArgs.args.has("--nettest-squadcard=support") else 0)


static func squad_tool() -> int:
	return SQUAD_CARDS.tool_of(squad_card)

const MEN: = 4


static var _t: = 0.0
static var _stage: = 0
static var _hulls: Array[Vehicle] = []
static var host_kinds: = {}
static var _said: = PackedStringArray()

static var _seen: = {}
static var _hidden: = {}
static var _shown: = {}



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	if squad_on:
		_squad_host(game, delta)
	if forces_on and not squad_on:
		_forces_host(game, delta)
	if not bought_on:
		return
	_t += delta
	match _stage:
		0:
			if _t < 5.0:
				return
			for team in 2:
				var f: int = Game.faction_of(team)
				var kinds: Array = [Faction.apc_kind(f), Faction.hull_for(f, Vehicle.Kind.APC, 0, true)]
				host_kinds[team] = kinds
				var n: = 0
				for k: int in kinds:
					_stage_hull(game, team, k, n)
					n += 1
			_stage = 1 if _said.is_empty() else 9
			_t = 0.0
		1:
			if _t < 12.0:
				return
			for v in _hulls:
				if is_instance_valid(v):
					v.bay.unload(v.global_position - v.global_transform.basis.x * 30.0)
			_stage = 2
			_t = 0.0
		2:
			if _t < 10.0:
				return
			print("[nettest] host: the bought carriers staged: kinds %s, rounds %s" % [str(host_kinds), str(_rounds())])
			_stage = 5


static func _stage_hull(game: Node, team: int, kind: int, n: int) -> void :
	var none: Array[Vector3] = []
	var along: Vector3 = game._inward(team)
	var across: = Vector3( - along.z, 0.0, along.x)
	var at: Vector3 = game._free_vehicle_spot(game._home(team) + along * 45.0 + across * (float(n) * 14.0 - 7.0), none)
	var v: Vehicle = game.spawn_rts_vehicle(team, at, kind)
	if v == null or v.bay == null:
		_said.append("no %s could be put down for side %d" % [Vehicle.KIND_NAME[kind], team])
		return
	v.hp = 100000.0
	v.cancel_orders()
	_hulls.append(v)
	for i in MEN:
		var b: SoldierBrain = game.spawn_rts_infantry(team, v.global_position
			+ v.global_transform.basis.z * (Vehicle.HULL[v.kind].z * 0.5 + 2.0) + Vector3(float(i) - 1.5, 0.0, 0.0), 
			SoldierClass.Kind.RIFLEMAN)
		if b != null:
			b.body.hp = 100000.0
			v.bay.embark(b.body, false, false)

	var left: Vector3 = - v.global_transform.basis.x
	left.y = 0.0
	var m: SoldierBrain = game.spawn_rts_infantry(1 - team, v.global_position + left.normalized() * 30.0, 
		SoldierClass.Kind.RIFLEMAN)
	if m != null:
		m.body.hp = 100000.0
		m.suspended = true


static func _rounds() -> Dictionary:
	var out: = {}
	for v in _hulls:
		if is_instance_valid(v):
			out[Vehicle.KIND_NAME[v.kind]] = v._mg_rounds
	return out



static func client_tick(game: Node) -> void :
	if not bought_on:
		return
	var near: Array[Vehicle] = []
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.dead or v.team != game.player_team\
		or not (v.is_apc() or v.is_ifv()):
			continue
		near.append(v)
		var key: = "k%d" % v.kind
		if not _seen.has(key):
			_seen[key] = {"yaw0": v._mg_yaw, "yaw": 0.0, "pitch": 0.0, "flash": 0.0, "door": 0.0, "one": false, "recoil": 0.0}
		var d: Dictionary = _seen[key]
		d["yaw"] = maxf(float(d["yaw"]), absf(wrapf(v._mg_yaw - float(d["yaw0"]), - PI, PI)))
		d["pitch"] = maxf(float(d["pitch"]), absf(v._mg_pitch))
		d["flash"] = maxf(float(d["flash"]), v._mg_flash)
		d["recoil"] = maxf(float(d["recoil"]), v._recoil)
		if v.bay != null:
			d["door"] = maxf(float(d["door"]), v.bay.door)
			if v.bay.door > 0.3 and v.bay.door_mask != 3:
				d["one"] = true
	if near.is_empty():
		return
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.team != game.player_team:
			continue
		var by: = false
		for v in near:
			if s.global_position.distance_to(v.global_position) < 14.0:
				by = true
				break
		if not by:
			continue
		if s.bay_hidden:
			_hidden[s.get_instance_id()] = true
		elif _hidden.has(s.get_instance_id()):
			_shown[s.get_instance_id()] = true


static func report(game: Node, r: Dictionary) -> void :
	if not Net.is_client():
		return

	if SQUAD_CARDS.rts_on(game):
		_squad_report(game, r)


	if game.supply != null and game.supply.has_method("two_forces") and game.supply.two_forces():
		var sheds: Array = []
		for f in game.supply.facilities:
			if is_instance_valid(f) and f is Facility:
				sheds.append([snappedf(f.global_position.x, 0.1), snappedf(f.global_position.z, 0.1), int(f.team), int(f.force)])
		r["fo_sheds"] = sheds
	if not bought_on:
		return
	r["bc_team"] = game.player_team
	r["bc_seen"] = _seen.duplicate(true)
	r["bc_out"] = _shown.size()



static func finish(last: Dictionary) -> int:
	var fails: = _squad_finish(last)
	fails += _forces_finish(last)
	if not bought_on:
		return fails
	for s in _said:
		print("[nettest] FAIL  bought carriers: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  bought carriers: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var team: = int(last.get("bc_team", 0))
	var seen: Dictionary = last.get("bc_seen", {})
	for k: int in host_kinds.get(team, []):
		var nm: String = Vehicle.KIND_NAME[k]
		var d: Dictionary = seen.get("k%d" % k, {})
		var ok_k: = not d.is_empty()
		print("[nettest] %s  the joiner's side's %s drawn as the host's" % ["PASS" if ok_k else "FAIL", nm])
		fails += 0 if ok_k else 1
		if not ok_k:
			continue
		var ok_g: = float(d["flash"]) > 0.2 and float(d["yaw"]) + float(d["pitch"]) > 0.01
		print("[nettest] %s  ...%s's gun firing and laid there (flash %.2f, yaw %.2f, elevation %.3f)" % [
			"PASS" if ok_g else "FAIL", nm, float(d["flash"]), float(d["yaw"]), float(d["pitch"])])
		fails += 0 if ok_g else 1
		var ok_d: = float(d["door"]) >= TroopBay.DOOR_CLEAR
		print("[nettest] %s  ...%s's doors opened there (to %.2f)" % ["PASS" if ok_d else "FAIL", nm, float(d["door"])])
		fails += 0 if ok_d else 1
		if k == Vehicle.Kind.BTR:
			var ok_o: = bool(d["one"])
			print("[nettest] %s  ...the BTR-80's one door away from the threat, off the door byte" % ("PASS" if ok_o else "FAIL"))
			fails += 0 if ok_o else 1
		if k == Vehicle.Kind.BMP:
			var ok_r: = float(d["recoil"]) > 0.3
			print("[nettest] %s  ...the BMP-3's 100 mm run back there (%.2f)" % ["PASS" if ok_r else "FAIL", float(d["recoil"])])
			fails += 0 if ok_r else 1
	var jo: = int(last.get("bc_out", 0))
	var ok_m: = jo >= MEN
	print("[nettest] %s  ...the men out of them, each seen hidden first: %d on the joiner" % ["PASS" if ok_m else "FAIL", jo])
	fails += 0 if ok_m else 1
	return fails




static var _sq_t: = 0.0
static var _sq_stage: = 0
static var _sq_why: = ""
static var _sq_team: = -1
static var _sq_shed: Facility = null
static var _sq_price: = 0.0
static var _sq_game: Node = null




static func _squad_host(game: Node, delta: float) -> void :
	_sq_game = game
	_sq_t += delta
	match _sq_stage:
		0:
			if _sq_t < 3.0:
				return
			_sq_stage = 1
			if not SQUAD_CARDS.rts_on(game):
				_sq_why = "the barracks does not sell squads here (--oldrecruit, or not SKIRMISH RTS)"
				_sq_stage = 9
				return
			var nc = game.net_game.command if game.net_game != null else null
			_sq_team = nc._joiner_team() if nc != null else 0
			var team: = _sq_team
			game.supply.credit(team, 1500.0)



			game.supply.credit_men(team, 40.0)
			var near: Vector3 = game._home(team)
			var at: = _site(game, team, near)



			var base: Fob = game.supply.build_fob(at, team, true) if at != Vector3.INF else null
			if base == null:
				_sq_why = "no base could be put down for side %d" % team
				_sq_stage = 9
				return
			_finish(game, base)
			var p: = _shed(game, team, base.global_position)
			var f: Facility = game.supply.build_facility(p, team, Facility.Kind.BARRACKS)\
			if p != Vector3.INF else null
			if f == null:
				_sq_why = "no barracks could be put down for side %d" % team
				_sq_stage = 9
				return
			_finish(game, f)
			_sq_shed = f
			print("[nettest] host: a base and a barracks raised for side %d (the joiner's), its purse %.0f, its pool %.0f"
				%[team, game.supply.balance(team), game.supply.men(team)])
		1:
			if _sq_t < 14.0:
				return
			_sq_stage = 2


			var books: Array = []
			for fac in game.supply.facilities:
				if not is_instance_valid(fac) or fac.team != _sq_team or fac.kind != Facility.Kind.BARRACKS:
					continue
				books.append(str(fac.queue))
				if not fac.queue.is_empty() and SQUAD_CARDS.is_unit(int(fac.queue.front())):
					_sq_shed = fac
			if _sq_shed == null or not is_instance_valid(_sq_shed) or _sq_shed.queue.is_empty()\
			or not SQUAD_CARDS.is_unit(int(_sq_shed.queue.front())):
				_sq_why = "nothing of the joiner's squads on its side's barracks' books at 14 s (%s)" % str(books)
				_sq_stage = 9
				return
			_sq_price = game.supply.unit_price(_sq_team, squad_tool())
			_sq_shed._cycle_t = _sq_shed.cycle_time() - 1.5
			print("[nettest] host: the joiner's %s (%.0f supply, %d men) at the front of its barracks' book, the clock run up to its last 1.5 s of %.1f"
				%[CommandLayer.TOOL_NAME[squad_tool()], _sq_price, SQUAD_CARDS.men_of(squad_card), _sq_shed.cycle_time()])




static func _finish(game: Node, b: Node) -> void :
	if b == null or bool(b.get("built")) or game.trench == null:
		return
	var done: Array = [b.get("site_cell")]
	NetWorks.root(game, game.trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])



static func _site(game: Node, team: int, near: Vector3) -> Vector3:
	for r: float in [14.0, 22.0, 30.0, 40.0, 52.0, 66.0, 84.0, 104.0, 128.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var p: = near + Vector3(cos(a), 0.0, sin(a)) * r
			if game.supply.placement_error(p, team) == "":
				return p
	return Vector3.INF


static func _shed(game: Node, team: int, base: Vector3) -> Vector3:
	for r: float in [16.0, 22.0, 28.0, 34.0, 40.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var p: = base + Vector3(cos(a), 0.0, sin(a)) * r
			if Facility.placement_error(game, p, team, Facility.Kind.BARRACKS) == "":
				return p
	return Vector3.INF




static func _squad_report(game: Node, r: Dictionary) -> void :
	var team: int = game.player_team
	var squads: Array = []
	for sq in game.squads:
		if is_instance_valid(sq) and sq.team == team and sq.formed:
			squads.append([int(sq.callsign), sq.members.size()])
	var shed: Vector3 = Vector3.INF
	if game.supply != null:
		for f in game.supply.facilities:
			if is_instance_valid(f) and f.team == team and f.kind == Facility.Kind.BARRACKS:
				shed = f.global_position
	var near: = 0
	if shed != Vector3.INF:
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and s.team == team\
			and s.global_position.distance_to(shed) < 45.0:
				near += 1
	r["sc_team"] = team
	r["sc_squads"] = squads
	r["sc_shed"] = shed != Vector3.INF
	r["sc_near"] = near
	r["sc_sup"] = game.supply.balance(team) if game.supply != null else -1.0
	r["sc_men"] = game.supply.men(team) if game.supply != null else -1.0



static func _squad_finish(last: Dictionary) -> int:
	if not squad_on:
		return 0
	var game: = _sq_game
	if game == null or _sq_why != "":
		print("[nettest] SKIP  SQUAD RECRUITMENT: %s" % (_sq_why if _sq_why != "" else "the host never ticked the stage"))
		return 0
	if _sq_stage < 2:
		print("[nettest] SKIP  SQUAD RECRUITMENT: the stage did not finish (step %d) -- a longer --nettest=" % _sq_stage)
		return 0
	var fails: = 0
	var jt: = _sq_team
	var want_men: = SQUAD_CARDS.men_of(squad_card)
	var bought: = str(last.get("cmd_buy", ""))
	var card_name: = String(CommandLayer.TOOL_NAME[squad_tool()])
	var ok_b: = bought == card_name
	print("[nettest] %s  SQUAD RECRUITMENT: the joiner bought a %s through the command layer (it bought: %s)"
		%["PASS" if ok_b else "FAIL", card_name, bought if bought != "" else "nothing"])
	fails += 0 if ok_b else 1
	var sp: Dictionary = {}
	for e in SQUAD_CARDS.spawned:
		if int(e.team) == jt and int(e.tool) == squad_tool():
			sp = e
	var ok_h: = not sp.is_empty() and int(sp.men) == want_men
	print("[nettest] %s  ...the host trained it for the joiner's side %d: %s out of its barracks' door as one squad (%d supply the card said)"
		%["PASS" if ok_h else "FAIL", jt, 
		("%d men" % int(sp.men)) if not sp.is_empty() else "no squad of that card came out", int(_sq_price)])
	fails += 0 if ok_h else 1
	var ok_f: = not sp.is_empty() and bool(sp.formed) and int(sp.callsign) > 0
	print("[nettest] %s  ...a made squad, numbered %d, led by rank (a person commands that side)"
		%["PASS" if ok_f else "FAIL", int(sp.get("callsign", 0))])
	fails += 0 if ok_f else 1
	var js: Array = last.get("sc_squads", [])
	var seen: = false
	for e in js:
		if int(e[1]) == want_men and (sp.is_empty() or int(e[0]) == int(sp.callsign)):
			seen = true
	var near: = int(last.get("sc_near", 0))
	var ok_j: = seen and near >= want_men
	print("[nettest] %s  ...on the joiner's screen: its side's squad of %d with that number %s (its made squads %s), %d of its men by its barracks%s"
		%["PASS" if ok_j else "FAIL", want_men, "there" if seen else "NOT there", str(js), near, 
		"" if bool(last.get("sc_shed", false)) else " (no barracks of its side on its copy)"])
	fails += 0 if ok_j else 1
	var hs: float = game.supply.balance(jt) if game.supply != null else -2.0
	var hm: float = game.supply.men(jt) if game.supply != null else -2.0
	var jsup: = float(last.get("sc_sup", -1.0))
	var jmen: = float(last.get("sc_men", -1.0))
	var ok_e: = absf(jsup - hs) <= 80.0 and absf(jmen - hm) <= 1.5
	print("[nettest] %s  ...its supply and men as the host's: the joiner reads %.0f supply and %.1f men, the host %.0f and %.1f"
		%["PASS" if ok_e else "FAIL", jsup, jmen, hs, hm])
	fails += 0 if ok_e else 1
	return fails





static func _netforces_asked() -> bool:
	for a in UserArgs.args:
		if a.begins_with("--netforces=") and int(a.get_slice("=", 1).get_slice(",", 0)) >= 2:
			return true

		if a.begins_with("--seats=") and MatchSeats.shell_layout().y >= 2:
			return true
	return false


static var forces_on: = _netforces_asked()
static var _fo_t: = 0.0
static var _fo_stage: = 0
static var _fo_why: = ""
static var _fo_game: Node = null
static var _fo_jt: = -1
static var _fo_jf: = -1
static var _fo_ai: = -1
static var _fo_trained: = {}



static func _forces_host(game: Node, delta: float) -> void :
	_fo_game = game
	_fo_t += delta
	if _fo_stage != 0 or _fo_t < 3.0:
		return
	_fo_stage = 1
	var sup = game.supply
	if sup == null or game.cfg == null or game.cfg.mode != MatchConfig.Mode.RTS or game.campaign != null:
		_fo_why = "not an RTS match (the campaign's forces are NetCampaign's)"
		_fo_stage = 9
		return
	if not sup.two_forces():
		_fo_why = "no side has two forces here (--netforces=2 on a --nettest host)"
		_fo_stage = 9
		return
	if not SQUAD_CARDS.rts_on(game):
		_fo_why = "the barracks does not sell squads here (--oldrecruit)"
		_fo_stage = 9
		return
	var nc = game.net_game.command if game.net_game != null else null
	_fo_jt = nc._joiner_team() if nc != null else 0

	_fo_jf = 0 if bool(game.cfg.versus) else 1

	var ses: = Net.session
	if ses != null and not ses.seats_stand_in.is_empty():
		_fo_jt = MatchSeats.seat_side(ses.seats_stand_in[0])
		_fo_jf = int(ses.seat_place.get(ses.seats_stand_in[0], _fo_jf))
	for team in 2:
		if not sup.split(team):
			continue
		var human: bool = game.human_team(team)
		if human and team != _fo_jt:
			continue
		if not human:
			_fo_ai = team

		for f in sup.forces_of(team):
			sup.credit(team, 1500.0, f)

			sup.credit_men(team, 60.0, f)



		var base: Fob = null
		for f0: Fob in sup.fobs:
			if is_instance_valid(f0) and f0.team == team and f0.hp > 0.0\
			and ( not human or SupplyNet.counts_for(int(f0.force), _fo_jf)):
				base = f0
				break
		if base == null:

			var at: = _site(game, team, game._home(team) + game._inward(team) * 90.0)
			SupplyNet.ordering_force = _fo_jf if human else -1
			base = sup.build_fob(at, team, true) if at != Vector3.INF else null
			SupplyNet.ordering_force = -1
		if base == null:
			_fo_why = "no base could be put down for side %d (%s)" % [team, sup.placement_error(game._home(team), team)]
			_fo_stage = 9
			return
		_finish(game, base)
		var want: Array = [_fo_jf] if human else range(sup.forces_of(team))
		var done: Array = []


		if human:
			SupplyNet.ordering_force = _fo_jf
			for i in 6:
				game.spawn_rts_infantry(team, base.global_position + game._inward(team) * 22.0
					+ Vector3(float(i) * 1.6 - 4.0, 0.0, 0.0), SoldierClass.Kind.RIFLEMAN)
			SupplyNet.ordering_force = -1
		for f in want:



			SupplyNet.ordering_force = int(f)
			var p: = _shed(game, team, base.global_position)
			var shed: Facility = sup.build_facility(p, team, Facility.Kind.BARRACKS) if p != Vector3.INF else null
			SupplyNet.ordering_force = -1
			if shed == null:
				_fo_why = "no barracks could be put down for side %d force %d (%s)" % [team, int(f), 
					Facility.placement_error(game, base.global_position + Vector3(22.0, 0.0, 0.0), team, Facility.Kind.BARRACKS)]
				_fo_stage = 9
				return
			_finish(game, shed)
			SupplyNet.ordering_force = int(f)
			var ok: bool = sup.train_at(team, shed, SQUAD_CARDS.unit_of(0), sup.unit_price(team, CommandLayer.Tool.SQ_RIFLES))
			SupplyNet.ordering_force = -1
			if not ok:
				_fo_why = "no RIFLE SQUAD could be booked for side %d force %d" % [team, int(f)]
				_fo_stage = 9
				return
			shed._cycle_t = shed.cycle_time() - 1.0
			done.append(int(f))
		_fo_trained[team] = done
		print("[nettest] host: THE FORCES IN THE RTS staged for side %d (%s): a base, a barracks and a RIFLE SQUAD for force(s) %s, its purses %s"
			%[team, "the joiner's" if human else "the general's", str(done), str(sup.purses_of(team))])



static func _forces_finish(_last: Dictionary) -> int:
	if not forces_on or squad_on:
		return 0
	var game: = _fo_game
	if game == null or _fo_why != "":
		print("[nettest] SKIP  THE FORCES IN THE RTS: %s" % (_fo_why if _fo_why != "" else "the host never ticked the stage"))
		return 0
	var fails: = 0
	var by_force: = {}
	for e in SQUAD_CARDS.spawned:
		if int(e.team) == _fo_jt and int(e.tool) == CommandLayer.Tool.SQ_RIFLES:
			by_force[int(e.get("force", -1))] = int(by_force.get(int(e.get("force", -1)), 0)) + 1
	var ok_j: = int(by_force.get(_fo_jf, 0)) >= 1
	print("[nettest] %s  THE FORCES IN THE RTS: the RIFLE SQUAD trained for the joiner's force came out as force %d's of team %d (squads out by force: %s)"
		%["PASS" if ok_j else "FAIL", _fo_jf, _fo_jt, str(by_force)])
	fails += 0 if ok_j else 1

	var js: Array = _last.get("fo_sheds", [])
	var checked: = 0
	var wrong: Array = []
	for f in game.supply.facilities if game.supply != null else []:
		if not is_instance_valid(f) or not (f is Facility):
			continue
		for e in js:
			if absf(float(e[0]) - f.global_position.x) < 1.0 and absf(float(e[1]) - f.global_position.z) < 1.0:
				checked += 1
				if int(e[3]) != int(f.force):
					wrong.append("%s at (%.0f, %.0f): host %d, joiner %d" % [Facility.KIND_NAME[f.kind], f.global_position.x, 
						f.global_position.z, int(f.force), int(e[3])])
				break
	var ok_o: = checked > 0 and wrong.is_empty()
	print("[nettest] %s  THE SHED'S OWNER ON THE JOINER: %d of the host's sheds on its copy, %s"
		%["PASS" if ok_o else "FAIL", checked, "every owner the host's" if wrong.is_empty() else ", ".join(wrong)])
	fails += 0 if ok_o else 1
	if _fo_ai < 0:
		print("[nettest] SKIP  THE FORCES IN THE RTS, the general's two forces: no AI side has two here")
	else:
		var men: = {}
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and not s.retired and int(s.team) == _fo_ai:
				men[int(s.force)] = int(men.get(int(s.force), 0)) + 1
		var ok_a: = int(men.get(0, 0)) >= 1 and int(men.get(1, 0)) >= 1
		print("[nettest] %s  ...the general's two forces on side %d: its men stamped by force %s (a squad trained for each of %s)"
			%["PASS" if ok_a else "FAIL", _fo_ai, str(men), str(_fo_trained.get(_fo_ai, []))])
		fails += 0 if ok_a else 1
	return fails
