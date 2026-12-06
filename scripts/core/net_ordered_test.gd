extends RefCounted





















static var on: = UserArgs.args.has("--nettest-ordered")
const SHAPES: = preload("res://scripts/ai/squad_formation.gd")
const PLAYS: = preload("res://scripts/ai/assault_play.gd")
const ORDERED: = preload("res://scripts/modes/ordered_squad.gd")
const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")



const CLEAR_OF_STAGE: = 48.0


static var _hurry_t: = 0.0

static var _j: = {"mode": "", "trained": false, "sent": false, "seen": false, "formed": false, "num": 0, "men": 0, 
	"mine": false, "aboard_max": 0, "clicked": false, "whole": false, "card": false, "create": true, 
	"shape_sent": false, "shape_back": -1, "play_sent": false, "play": -1, "why": "", "asked_t": -99.0}
static var _before: = {}
static var _sq = null
static var _t: = 0.0
static var _step_t: = 0.0
static var _last_ms: = 0



static func host_tick(game: Node, delta: float) -> void :
	var c = game.get("campaign")
	if c == null or c.war == null:
		return
	_hurry_t += delta
	if _hurry_t < 1.0:
		return
	_hurry_t = 0.0
	var nc = game.net_game.command if game.get("net_game") != null and game.net_game != null else null
	if nc == null:
		return
	var side: int = nc._joiner_team()
	var force: int = nc._joiner_force()
	c._sync()
	var eco = c.war.system("economy")
	if eco == null or side < 0 or side >= (eco.queue as Array).size():
		return
	var di: = CampaignBook.i().unit_index("rifles")
	for e in eco.queue[side]:
		if int(e.def) == di and (CampaignUnit.forces_of(side) < 2 or int(e.get("force", 0)) == force):
			e.left = minf(float(e.left), 0.3)



static func client_tick(game: Node) -> void :
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl):
		return
	var now: = Time.get_ticks_msec()
	var dt: = 0.0 if _last_ms == 0 else float(now - _last_ms) * 0.001
	_last_ms = now
	_t += dt
	var c = game.get("campaign")
	var my_side: = int(game.player_team)
	if _j.mode == "":
		_j.mode = "frontlines" if c != null else "skirmish"
		for sq in game.squads:
			if is_instance_valid(sq):
				_before[sq.get_instance_id()] = true

	if c != null and c.war != null and c.live >= 0:

		if not bool(_j.trained) and _t > 6.0 and _t - float(_j.get("asked_t", -99.0)) > 4.0:
			_j.asked_t = _t
			var why = c.submit("train", {"def": "rifles"})
			if why is String and String(why) != "":
				_j.why = "train refused: " + String(why)
			else:
				_j.trained = true
				_j.why = ""
		var rs: Dictionary = c.snap.get("reserve", {})
		if bool(_j.trained) and not bool(_j.sent) and not rs.is_empty() and my_side >= 0 and my_side < 2:
			var waits: Array = []
			for e in (rs.get("held", [[], []]) as Array)[my_side]:
				if int(e.force) == int(c.player_force) or CampaignUnit.forces_of(my_side) < 2:
					waits.append(int(e.n))
			var fr = c.war.system("frontreserve")
			if not waits.is_empty() and fr != null:
				_j.sent = true
				c.reserve_pick = [int(waits[0])]
				c.reserve_armed = true
				var gate: Vector2 = fr.gate(my_side)
				var mid: Vector2 = c.front.extent() * 0.5
				var said: String = c.deploy_reserve(c.front.local_of(c.live, gate + (mid - gate).normalized() * 110.0))
				if said != "":
					_j.why = "deploy refused: " + said



	if _sq == null or not is_instance_valid(_sq):
		_sq = null
		if c != null:
			for v in cl.my_vehicles():
				if not is_instance_valid(v) or v.dead or v.kind != Vehicle.Kind.TRUCK:
					continue
				for s2 in game.soldiers:
					if is_instance_valid(s2) and not s2.dead and s2.carrier == v and int(s2.team) == my_side\
					and s2.brain != null and is_instance_valid(s2.brain) and s2.brain.squad != null:
						_sq = s2.brain.squad
						break
				if _sq != null:
					break
		else:
			for sq0 in game.squads:

				if is_instance_valid(sq0) and not _before.has(sq0.get_instance_id()) and sq0.team == my_side\
				and sq0.formed and (sq0.alive() as Array).size() >= 8 and _ours(cl, sq0):
					_sq = sq0
					break
		if _sq == null:
			return
		_j.seen = true
		_j.formed = bool(_sq.formed)
		_j.num = int(_sq.callsign)
		_j.men = (_sq.alive() as Array).size()
		_j.mine = _ours(cl, _sq)
		_step_t = 0.0
		return
	var sq: Squad = _sq
	var men2: Array = sq.alive()
	if men2.is_empty():
		_sq = null
		return
	var aboard: = 0
	for m in men2:
		if m.body != null and m.body.carrier != null:
			aboard += 1
	_j.aboard_max = maxi(int(_j.aboard_max), aboard)
	_j.num = int(sq.callsign)

	if aboard > 0:
		_step_t = 0.0
		return
	_step_t += dt
	if not bool(_j.clicked):
		if _step_t < 3.0 or _t < CLEAR_OF_STAGE:
			return
		_j.clicked = true
		_j.formed = bool(sq.formed)
		cl._pick_squad_of(men2[0], false)
		_step_t = 0.0
		return
	if not bool(_j.shape_sent):
		if _step_t < 1.0:
			return
		var held: Array = cl.held_squads()
		var all: = true
		for m in men2:
			if not cl.selected_men.has(m):
				all = false
		_j.whole = held.size() == 1 and held[0] == sq and all
		var dz = cl.get("_dossier")
		_j.card = dz != null and dz._squad_of == sq and ((dz._squad != null and dz._squad.visible)\
		or (dz._pips != null and dz._pips.visible))
		_j.create = dz != null and dz._create != null and dz._create.visible
		_j.shape_sent = true

		if not sq.formed:
			_j.play_sent = true
			_j.play = -3
			return
		if dz != null and dz._squad_of == sq:
			dz._squad_shape(SHAPES.Shape.LINE)
		else:
			cl.set_formation(sq, SHAPES.Shape.LINE)
		_step_t = 0.0
		return
	if not bool(_j.play_sent):
		if _step_t < 3.0:
			return
		_j.shape_back = int(sq.formation)
		_j.play_sent = true
		var dz2 = cl.get("_dossier")
		if dz2 != null and dz2._squad_of == sq:
			dz2._squad_play(PLAYS.Play.FLANK_L)
		else:
			cl.set_assault_play(sq, PLAYS.Play.FLANK_L)
		_step_t = 0.0
		return
	if _step_t > 3.0 and int(_j.play) < 0:
		_j.play = int(sq.assault.pick) if sq.assault != null else -2


static func _ours(cl, sq) -> bool:
	if SQUAD_NUMBERS.on and cl.has_method("_mine"):
		return bool(cl._mine(sq))
	return true


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["ordered"] = _j.duplicate(true)



static func finish(last: Dictionary, game: Node) -> int:
	if not on:
		return 0
	var j: Dictionary = last.get("ordered", {})
	if j.is_empty():
		print("[nettest] SKIP  ORDERED AS A SQUAD: the joiner reported nothing of it -- a longer --nettest=")
		return 0
	var nc = game.net_game.command if game.get("net_game") != null and game.net_game != null else null
	var jt: int = nc._joiner_team() if nc != null else 1
	var jf: int = nc._joiner_force() if nc != null else 0

	var host_sq: Squad = null
	if int(j.get("num", 0)) > 0:
		host_sq = SQUAD_NUMBERS.of_number(game, jt, int(j.num), SQUAD_NUMBERS.list_force(jt, jf))
	var mode: = String(j.get("mode", ""))
	var why: = String(j.get("why", ""))

	if UserArgs.args.has("--oldorderedsquad") and mode == "frontlines":
		var ok_c: bool = bool(j.get("seen", false)) and not bool(j.get("formed", true)) and bool(j.get("create", false))
		print("[nettest] %s  ORDERED AS A SQUAD (--oldorderedsquad): frontlines: the joiner's unit off its lorry is a section on its screen, its card the roster with CREATE SQUAD -- the report (seen %s, formed %s, CREATE SQUAD %s)"
			%["PASS" if ok_c else "FAIL", str(j.get("seen", false)), str(j.get("formed", true)), str(j.get("create", false))])
		return 0 if ok_c else 1
	var lines: = [
		[bool(j.get("formed", false)) and int(j.get("num", 0)) > 0 and int(j.get("men", 0)) >= 3 and bool(j.get("mine", false)), 
			"%s: the joiner's ordered unit is a made squad of its own on its screen before anything was clicked (number %d, %d men)%s"
			%[mode, int(j.get("num", 0)), int(j.get("men", 0)), (" -- " + why) if why != "" else ""]], 
		[host_sq != null and host_sq.formed and (host_sq.alive() as Array).size() >= 3, 
			"%s: ...and the host's squad for it is that number of the joiner's (%s)" % [mode, 
			("%d men" % (host_sq.alive() as Array).size()) if host_sq != null else "none of that number"]], 
		[bool(j.get("whole", false)) and bool(j.get("card", false)) and not bool(j.get("create", true)), 
			"%s: ...the joiner's click on one of its men holds it whole and its card is the squad's, no CREATE SQUAD (whole %s, card %s, CREATE SQUAD %s)"
			%[mode, str(j.get("whole", false)), str(j.get("card", false)), str(j.get("create", true))]], 
		[int(j.get("shape_back", -1)) == SHAPES.Shape.LINE and host_sq != null and int(host_sq.formation) == SHAPES.Shape.LINE, 
			"%s: ...LINE picked on the joiner's card is the host's and came back to it (the joiner reads %s, the host %s)"
			%[mode, SHAPES.NAME[int(j.get("shape_back", 0))] if int(j.get("shape_back", -1)) >= 0 else "-", 
			SHAPES.NAME[int(host_sq.formation)] if host_sq != null else "-"]], 
		[int(j.get("play", -1)) == PLAYS.Play.FLANK_L and host_sq != null and host_sq.assault != null
			and int(host_sq.assault.pick) == PLAYS.Play.FLANK_L, 
			"%s: ...an assault play picked on it is the host's (the joiner reads %s, the host %s)"
			%[mode, PLAYS.NAME[int(j.get("play", 0))] if int(j.get("play", -1)) >= 0 else "-", 
			PLAYS.NAME[int(host_sq.assault.pick)] if host_sq != null and host_sq.assault != null else "-"]], 
	]
	if mode == "frontlines":
		lines.append([int(j.get("aboard_max", 0)) >= 3, 
			"frontlines: ...it came up on its lorry as that squad (%d of it aboard at the most)" % int(j.get("aboard_max", 0))])
	var fails: = 0
	for l in lines:
		print("[nettest] %s  ORDERED AS A SQUAD: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
