class_name RtsTunnel
extends RefCounted
















































































const HOME_R_MIN: = 15.0
const HOME_R_MAX: = 26.0


const RUN_MAX: = 42
const STAKE_AHEAD: = 6
const RUNS_MAX: = 5



const EXIT_APART: = 45.0



const FLANK_OFF: = 42.0




const TARGET_MIN: = 30.0
const DEFILE_MIN: = 60.0

const CELLAR_NEAR: = 16.0



const RAID_SHORT: = 22.0
const AMBUSH_SHORT: = 10.0


const MIN_SECTIONS: = 2

const REPLAN: = 8.0



const PARTY: = DigParty.SIZE
const RALLY_OFF: = 7.0



const DUMP_SHORT: = 3
const WIRE_IN: = 1
const AID_IN: = 2
const QUARTERS_IN: = 3


const BLOW_THEIRS: = 1

var game: Node = null
var net: SupplyNet = null
var cmd: RtsCommander = null



var _plans: = {}
var _t: = {}


var _why: = {}

var hatches_staked: = 0
var cells_staked: = 0
var exits_staked: = 0
var fixtures_staked: = 0
var charges_blown: = 0


func setup(c: RtsCommander) -> void :
	cmd = c
	game = c.game
	net = c.net




func open(team: int) -> bool:
	var pl: Dictionary = _plans.get(team, {})
	if pl.is_empty():
		return true
	var home = pl.get("home")
	if home == null or not is_instance_valid(home) or not home.built:
		return true
	if not (pl.get("run", {}) as Dictionary).is_empty():
		return true
	if int(pl.get("runs", 0)) < RUNS_MAX:
		return true
	return (pl.get("furnished", {}) as Dictionary).size() < FURNISH.size()




func plan(team: int, p: CommanderPersonality, budget: float) -> float:
	if game == null or net == null or p == null:
		return 0.0
	if not Faction.can_tunnel(Game.faction_of(team)) or not TunnelNet.enabled:
		return 0.0
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn) or game.trench == null:
		return 0.0
	if p.tunnel_share <= 0.0 or (p.op_tunnel_raid <= 0.0 and p.op_tunnel_clear <= 0.0):
		return 0.0


	_tick_charges(team, tn)
	var now: = _now()
	if now - float(_t.get(team, -9999.0)) < REPLAN:
		return 0.0
	_t[team] = now
	var pl: Dictionary = _plans.get(team, {"home": null, "run": {}, "runs": 0, "targets": [], 
		"done": [], "furnished": {}})
	_plans[team] = pl
	var spent: = 0.0
	var allow: float = budget

	var home = pl.get("home")
	if home == null or not is_instance_valid(home):
		home = _find_home(team, tn)
		pl.home = home
	if home == null:
		if net.facility_count(team, Facility.Kind.BARRACKS) <= 0:
			_why[team] = "no barracks"
			return 0.0
		if cmd._my_squads(team).size() < MIN_SECTIONS:
			_why[team] = "sections %d of %d" % [cmd._my_squads(team).size(), MIN_SECTIONS]
			return 0.0
		var cost: = RtsSettings.cost(CommandLayer.Tool.SHAFT)
		if allow < cost:
			_why[team] = "allowance %.0f of %.0f" % [allow, cost]
			return 0.0
		var site: = _home_site(team, tn)
		if site == Vector3.INF:
			_why[team] = "no site by the rear base"
			return 0.0
		if not net.spend(team, cost):
			_why[team] = "cannot pay"
			return 0.0
		var e = tn.build_entrance(site, team)
		if e == null:
			net.credit(team, cost)
			_why[team] = "hatch refused at %v" % site
			return 0.0
		_why.erase(team)
		pl.home = e
		hatches_staked += 1
		cmd._last_note[team] = "a tunnel hatch staked %.0f m from the rear base" % [
			site.distance_to(_rear(team))]
		return cost
	if not home.built:
		_why[team] = "the hatch is being sunk"
		return 0.0
	_why.erase(team)

	var run: Dictionary = pl.get("run", {})
	if run.is_empty() and int(pl.runs) < RUNS_MAX:
		run = _lay_run(team, tn, home, pl)
		if not run.is_empty():
			pl.run = run
			cmd._last_note[team] = "a tunnel of %d cells laid toward %s" % [
				(run.cells as Array).size(), String(run.why)]
	if not run.is_empty():
		spent += _stake_run(team, tn, run, allow - spent)

		if _run_dug(tn, run):
			var ex = run.get("exit")
			if ex == null:
				var c: Vector2i = _exit_cell(team, tn, run)
				var cost: = RtsSettings.cost(CommandLayer.Tool.SHAFT)
				if c != TrenchNet.NONE and allow - spent >= cost and net.spend(team, cost):
					ex = tn.build_exit(c, team)
					if ex == null:
						net.credit(team, cost)


						run.dead = int(run.get("dead", 0)) + 1
						if int(run.dead) > 2:
							_finish_run(pl, run)
					else:
						run.exit = ex
						spent += cost
						exits_staked += 1
						cmd._last_note[team] = "an exit sunk from below at the end of the tunnel%s" % [
							" (a cellar)" if ex.cellar else ""]
				elif c == TrenchNet.NONE:
					run.dead = int(run.get("dead", 0)) + 1
					if int(run.dead) > 2:
						_finish_run(pl, run)
			elif is_instance_valid(ex) and ex.built:
				_finish_run(pl, run)

	if int(pl.runs) >= 1:
		spent += _furnish(team, tn, pl, allow - spent)
	return spent




func _finish_run(pl: Dictionary, run: Dictionary) -> void :
	pl.runs = int(pl.runs) + 1
	var done: Array = pl.get("done", [])
	done.append((run.cells as Array).duplicate())
	pl.done = done
	pl.run = {}





func _find_home(team: int, tn):
	var rear: = _rear(team)
	var best = null
	var best_d: = INF
	for e in tn.entrances:
		if not is_instance_valid(e) or e.team != team:
			continue
		var d: float = e.surface_point().distance_to(rear)
		if d < best_d:
			best_d = d
			best = e
	return best




func _home_site(team: int, tn) -> Vector3:
	var rear: = _rear(team)
	if rear == Vector3.INF:
		return Vector3.INF
	var toward: Vector3 = cmd._forward_bearing(team)
	if toward.length_squared() < 0.5:
		toward = cmd._gate_of(cmd._enemy_of(team)) - rear
		toward.y = 0.0
		toward = toward.normalized() if toward.length_squared() > 1.0 else Vector3.FORWARD
	var best: = Vector3.INF
	var best_sc: = - INF
	for r in [HOME_R_MIN, (HOME_R_MIN + HOME_R_MAX) * 0.5, HOME_R_MAX]:
		for k in 12:
			var a: = float(k) * TAU / 12.0
			var dir: = Vector3(cos(a), 0.0, sin(a))
			var at: Vector3 = rear + dir * r
			if TunnelEntrance.placement_error(game, at, team) != "":
				continue




			var c: Vector2i = game.trench.cell_of(at)
			if game.trench.has(c) or game.trench.works.has(c) or game.trench.contains_point(at):
				continue
			var sc: float = dir.dot(toward) * 4.0 - absf(r - HOME_R_MIN) * 0.1
			if sc > best_sc:
				best_sc = sc
				best = at
	return best



func _rear(team: int) -> Vector3:
	var gate: Vector3 = cmd._gate_of(team)
	var best: = Vector3.INF
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(gate)
		if d < best_d:
			best_d = d
			best = f.global_position
	return best if best != Vector3.INF else gate









func _target(team: int, tn, home, pl: Dictionary) -> Array:
	var pic: RtsPicture = cmd._pic(team)
	var from: Vector3 = home.surface_point()
	var reach: float = float(RUN_MAX) * TrenchNet.CELL * 0.9
	var done: Array = pl.get("targets", [])
	var cands: Array = []


	for t in net.towns:
		if int(t.holder) == team:
			continue
		cands.append([Vector3(t.at.x, 0.0, t.at.z), "the %s" % net.town_word().to_lower(), 
			0.0, 2.2, maxf(float(t.radius), CELLAR_NEAR)])
	for id in pic.sheds:
		cands.append([pic.sheds[id].at, "their " + Facility.KIND_NAME[int(pic.sheds[id].kind)].to_lower(), 
			RAID_SHORT, 1.8, CELLAR_NEAR])
	var gate: Vector3 = cmd._gate_of(team)
	for id in pic.bases:
		var b: Vector3 = pic.bases[id].at
		cands.append([b, "their base", RAID_SHORT, 1.7, CELLAR_NEAR])



		var axis: = Vector3(b.x - gate.x, 0.0, b.z - gate.z)
		if axis.length_squared() > 1.0:
			axis = axis.normalized()
			var side: = Vector3( - axis.z, 0.0, axis.x)
			for sgn in [1.0, -1.0]:
				cands.append([b + side * FLANK_OFF * sgn, "the flank of their base", 0.0, 1.6, 
					CELLAR_NEAR])
	if cmd.ground != null:
		for f: Fob in net.fobs:
			if not is_instance_valid(f) or f.team != team or not f.built:
				continue
			var corr: Dictionary = cmd.ground.corridors(team, f, pic)
			var defile: Vector3 = corr.get("defile", Vector3.INF)
			if defile == Vector3.INF:
				continue
			if Vector2(defile.x - from.x, defile.z - from.z).length() < DEFILE_MIN:
				continue
			cands.append([defile, "the defile of the approach to a base of ours", AMBUSH_SHORT, 1.5, 
				CELLAR_NEAR])
	var best: Array = []
	var best_sc: = - INF
	for c in cands:
		var at: Vector3 = c[0]

		var start: Vector3 = tn.centre_of(_start_cell(team, tn, home, at))
		var d: float = Vector2(at.x - start.x, at.z - start.z).length()



		if d - float(c[2]) < TARGET_MIN:
			continue
		var near_done: = false
		for t in done:
			if (t as Vector3).distance_to(at) < 40.0:
				near_done = true
				break

		for e in tn.entrances:
			if is_instance_valid(e) and e.team == team\
			and Vector2(e.global_position.x - at.x, e.global_position.z - at.z).length() < EXIT_APART:
				near_done = true
				break
		if near_done:
			continue
		var sc: float = float(c[3]) - minf(d, reach) / reach * 0.8
		if d > reach:
			sc -= 0.5
		if sc > best_sc:
			best_sc = sc
			best = c
	if not best.is_empty():
		return best

	var toward: Vector3 = cmd._enemy_ground(team) - from
	toward.y = 0.0
	if toward.length_squared() < 1.0:
		return []
	toward = toward.normalized()
	var leg: Vector3 = from + toward * minf(reach * 0.6, 70.0)
	return [leg, "their ground", 0.0, 0.5, CELLAR_NEAR]







func _start_cell(team: int, tn, home, at: Vector3) -> Vector2i:
	var goal: Vector2i = tn.cell_of(at)
	var best: Vector2i = home.cell
	var best_d: int = absi(goal.x - home.cell.x) + absi(goal.y - home.cell.y)
	for c in tn.cells:
		if int(tn.cells[c].team) != team:
			continue
		var hatch: = false
		for e in tn.entrances:
			if is_instance_valid(e) and e.cell == c and e != home:
				hatch = true
				break
		if hatch:
			continue
		var d: int = absi(goal.x - c.x) + absi(goal.y - c.y)
		if d < best_d:
			best_d = d
			best = c
	return best






func _lay_run(team: int, tn, home, pl: Dictionary) -> Dictionary:
	var t: = _target(team, tn, home, pl)
	if t.is_empty():
		return {}
	var target: Vector3 = t[0]
	var start: Vector2i = _start_cell(team, tn, home, target)
	var from: Vector3 = tn.centre_of(start)
	var to: Vector3 = target
	var short: float = float(t[2])
	var v: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	if v.length() > short + 4.0 and short > 0.0:
		to = to - v.normalized() * short

	var house: = _house_near(to, team, float(t[4]) if t.size() > 4 else CELLAR_NEAR)
	if house != Vector3.INF:
		to = house
	var cells: Array = l_path(start, tn.cell_of(to))
	if cells.size() > RUN_MAX:
		cells = cells.slice(0, RUN_MAX)

	var ok: Array = []
	for c in cells:
		if tn.has(c) or tn.staked(c):
			ok.append(c)
			continue
		if not tn.can_hold(c):
			break
		ok.append(c)

	var fresh: = 0
	for c in ok:
		if not tn.has(c):
			fresh += 1



	var targets: Array = pl.get("targets", [])
	targets.append(target)
	pl.targets = targets
	if ok.size() < 3 or fresh < 3:
		return {}
	return {"cells": ok, "i": 0, "target": target, "why": String(t[1]), "exit": null, 
		"since": _now(), "house": house != Vector3.INF, "start": start}




static func l_path(a: Vector2i, b: Vector2i) -> Array:
	var out: Array = []
	var c: = a
	var sx: = signi(b.x - a.x)
	while c.x != b.x:
		c.x += sx
		out.append(c)
	var sz: = signi(b.y - a.y)
	while c.y != b.y:
		c.y += sz
		out.append(c)
	return out





func _house_near(at: Vector3, team: int, within: = CELLAR_NEAR) -> Vector3:
	if game.arena == null:
		return Vector3.INF
	var pic: RtsPicture = cmd._pic(team)
	var best: = Vector3.INF
	var best_d: = within
	for b in game.arena.buildings:
		if b == null or not is_instance_valid(b) or b.fallen or b.fob_owner != null:
			continue
		var d: float = Vector2(b.centre.x - at.x, b.centre.z - at.z).length()
		if d >= best_d:
			continue
		if pic.threat_at(b.centre, 12.0) > 0.5:
			continue
		var c: Vector2i = TunnelEntrance.site_cell(game, b.centre, team)
		if c == TrenchNet.NONE:
			continue
		best_d = d
		best = game.trench.centre_of(c)
	return best




func _stake_run(team: int, tn, run: Dictionary, budget: float) -> float:
	var cells: Array = run.cells
	var cost: = RtsSettings.cost(CommandLayer.Tool.TUNNEL)
	var spent: = 0.0
	var open_n: = 0
	for c in cells:
		if tn.staked(c):
			open_n += 1
	var i: = int(run.i)
	while i < cells.size() and open_n < STAKE_AHEAD and budget - spent >= cost:
		var c: Vector2i = cells[i]
		if tn.has(c):
			i += 1
			continue
		if tn.staked(c):
			i += 1
			continue
		if not tn.can_plan(c, team):


			if not tn.can_hold(c):
				run.cells = cells.slice(0, i)
			break
		if not net.spend(team, cost):
			break
		if not tn.plan_cell(c, team):
			net.credit(team, cost)
			break
		spent += cost
		cells_staked += 1
		open_n += 1
		i += 1
	run.i = i
	return spent



func _run_dug(tn, run: Dictionary) -> bool:
	for c in run.cells:
		if not tn.has(c):
			return false
	return not (run.cells as Array).is_empty()




func _exit_cell(team: int, tn, run: Dictionary) -> Vector2i:
	var cells: Array = run.cells
	for k in range(cells.size() - 1, maxi(cells.size() - 5, 0) - 1, -1):
		var c: Vector2i = cells[k]
		if TunnelEntrance.exit_error(game, c, team) == "":
			return c
	return TrenchNet.NONE







const FURNISH: Array = [
	["dump", CommandLayer.Tool.DUMP, {"dump": true}, TunnelDump.BUILD_WORK, TunnelDump.BUILD_CREW], 
	["pit", CommandLayer.Tool.TRAP_PUNJI, {"trap": 0}, TunnelTrap.WORK[0], TunnelTrap.CREW[0]], 
	["wire", CommandLayer.Tool.TRAP_WIRE, {"trap": 1}, TunnelTrap.WORK[1], TunnelTrap.CREW[1]], 
	["charge", CommandLayer.Tool.CHARGE, {"charge": true}, TunnelCharge.BUILD_WORK, TunnelCharge.BUILD_CREW], 
	["aid", CommandLayer.Tool.AID_POST, {"aid": true}, TunnelAidPost.BUILD_WORK, TunnelAidPost.BUILD_CREW], 
	["quarters", CommandLayer.Tool.QUARTERS, {"quarters": true}, TunnelQuarters.BUILD_WORK, 
		TunnelQuarters.BUILD_CREW], 
]






func _furnish(team: int, tn, pl: Dictionary, budget: float) -> float:
	var furnished: Dictionary = pl.get("furnished", {})
	pl.furnished = furnished
	var done: Array = pl.get("done", [])
	var run: Dictionary = pl.get("run", {})
	var cells: Array = []
	if not done.is_empty():
		cells = done[0]
	elif not run.is_empty():
		cells = run.cells
	if cells.size() < 4:
		return 0.0
	for row in FURNISH:
		var name: String = row[0]
		if furnished.has(name):
			continue


		if (name == "pit" or name == "wire") and not TunnelTrap.enabled:
			furnished[name] = false
			continue
		var cost: = RtsSettings.cost(int(row[1]))


		if budget < cost:
			return 0.0
		var c: Vector2i = _furnish_cell(team, tn, name, cells)
		if c == TrenchNet.NONE:


			furnished[name] = false
			continue
		if not net.spend(team, cost):
			return 0.0
		var fix = tn.plan_fixture(tn.centre_of(c), team, row[2], float(row[3]), int(row[4]))
		if fix == null:
			net.credit(team, cost)
			furnished[name] = false
			continue
		furnished[name] = true
		fixtures_staked += 1
		cmd._last_note[team] = "a tunnel %s staked %d cells along the first run" % [
			_furnish_word(name), cells.find(c) + 1]
		return cost
	return 0.0


func _furnish_word(name: String) -> String:
	match name:
		"dump": return "supply dump"
		"pit": return "punji pit"
		"wire": return "tripwire"
		"charge": return "charge"
		"aid": return "aid post"
		"quarters": return "barracks"
	return name




func _furnish_cell(team: int, tn, name: String, cells: Array) -> Vector2i:
	var n: = cells.size()
	var want: = 0
	match name:
		"dump": want = maxi(n - 1 - DUMP_SHORT, 1)
		"pit": want = n - 2
		"wire": want = WIRE_IN
		"charge": want = n / 2
		"aid": want = AID_IN
		"quarters": want = QUARTERS_IN

	for k in n:
		for i in ([want] if k == 0 else [want + k, want - k]):
			if i < 0 or i >= n:
				continue
			var c: Vector2i = cells[i]
			if tn.fixture_error(tn.centre_of(c), team) == "":
				return c
	return TrenchNet.NONE






func _tick_charges(team: int, tn) -> void :
	if game.get("soldiers") == null:
		return
	for c: Vector2i in tn.fixtures:
		var ch = tn.fixtures[c]
		if not (ch is TunnelCharge) or not is_instance_valid(ch) or ch.team != team\
		or not ch.built or ch.blown:
			continue
		var stretch: Array[Vector2i] = [c]
		var frontier: Array[Vector2i] = [c]
		for _step in TunnelCharge.REACH:
			var next: Array[Vector2i] = []
			for f in frontier:
				for d: Vector2i in TrenchNet.DIRS:
					var nb: = f + d
					if tn.has(nb) and not stretch.has(nb):
						stretch.append(nb)
						next.append(nb)
			frontier = next
		var theirs: = 0
		var ours: = 0
		for s: Soldier in game.soldiers:
			if s.dead or not s.below:
				continue
			if not stretch.has(tn.cell_of(s.global_position)):
				continue
			if s.team == team:
				ours += 1
			else:
				theirs += 1
		if theirs >= BLOW_THEIRS and ours == 0:
			if tn.blow_charge(c):
				charges_blown += 1
				cmd._last_note[team] = "the tunnel charge blown on %d of theirs in it" % theirs
				print("[tunnel] %s blows its charge: %d of theirs in the stretch" % [
					Game.TEAM_NAME[team % Game.TEAM_NAME.size()], theirs])









func dig_point(team: int) -> Vector3:
	var pl: Dictionary = _plans.get(team, {})
	if pl.is_empty():
		return Vector3.INF
	var tn = game.get("tunnels")
	if tn == null:
		return Vector3.INF
	var run: Dictionary = pl.get("run", {})
	if not run.is_empty():
		var ex = run.get("exit")
		if ex != null and is_instance_valid(ex) and not ex.built:
			return tn.exit_dig_stand(ex.cell, 0)
		for c in run.cells:
			if tn.staked(c) and tn.diggable(TunnelNet.key_of(c)):
				return tn.dig_stand(TunnelNet.key_of(c), 0)

	for c: Vector2i in tn.fixtures:
		var f = tn.fixtures[c]
		if f != null and is_instance_valid(f) and f.team == team and not f.built\
		and tn.fixture_staked(c):
			return tn.dig_stand(TunnelNet.fixture_key(c), 0)
	var home = pl.get("home")
	if home != null and is_instance_valid(home) and not home.built:
		return home.surface_point()
	return Vector3.INF






func dig_rally(team: int, face: Vector3) -> Vector3:
	var tn = game.get("tunnels")
	if tn == null or not tn.below(face):
		return face
	var e = tn.entrance_for(tn.cell_of(face), _rear(team))
	if e == null:
		return face
	var head: Vector3 = e.surface_point()
	var back: Vector3 = _rear(team) - head
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 1.0 else - cmd._forward_bearing(team)
	var at: Vector3 = head + back * RALLY_OFF
	if game.map != null and game.map.covers(at) and game.map.is_solid_world(at):
		at = game.map.nearest_free_vehicle(at)
	return Vector3(at.x, 0.0, at.z)


func _now() -> float:
	return float(SimClock.ms()) * 0.001



func summary(team: int) -> String:
	var pl: Dictionary = _plans.get(team, {})
	if pl.is_empty():
		return ""
	var home = pl.get("home")
	var run: Dictionary = pl.get("run", {})
	var s: = "tun=home:%s" % ["built" if home != null and is_instance_valid(home) and home.built
		else ("staked" if home != null else "none")]
	if _why.has(team):
		s += "(%s)" % String(_why[team])
	if not run.is_empty():
		var tn = game.get("tunnels")
		var dug: = 0
		for c in run.cells:
			if tn != null and tn.has(c):
				dug += 1
		var ex = run.get("exit")
		s += " run:%d/%d(%s)%s" % [dug, (run.cells as Array).size(), String(run.why), 
			(" exit:" + ("built" if ex.built else "sunk")) if ex != null and is_instance_valid(ex) else ""]
	s += " runs:%d" % int(pl.get("runs", 0))


	var face: = dig_point(team)
	if face != Vector3.INF and game.get("squads") != null:
		var party: = 0
		var under: = 0
		var states: PackedStringArray = []
		for sq in game.squads:
			if not is_instance_valid(sq) or sq.team != team:
				continue
			for m in sq.alive():
				if m.build_ordered and m.build_job_at.distance_to(face) < 0.5:
					party += 1
					if m.body.below:
						under += 1
					elif states.size() < 4:

						var dc: Vector2i = m.dig_cell
						var on: = "-" if dc.x < -9000 else ("T" if dc.x >= TunnelNet.KEY_X else "S%s" % str(dc))
						states.append("%s@%.0fm/%s/y%.1f/o%.1f" % [m.state_name(), 
							m.body.global_position.distance_to(face), on, 
							m.body.global_position.y, m.order_at.y])
		s += " party:%d/%d" % [under, party]
		if not states.is_empty():
			s += "[" + ",".join(states) + "]"

		var refused: = 0
		for k in SoldierBrain.tunnel_refusals:
			refused += int(SoldierBrain.tunnel_refusals[k])
		if refused > 0:
			s += " refused:%s" % str(SoldierBrain.tunnel_refusals).replace(" ", "")
	var furnished: Dictionary = pl.get("furnished", {})
	if not furnished.is_empty():
		var names: PackedStringArray = []
		for k in furnished:
			if bool(furnished[k]):
				names.append(String(k))
		s += " fix:[%s]" % ",".join(names)
	if charges_blown > 0:
		s += " blown:%d" % charges_blown
	return s
