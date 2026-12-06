class_name NetOwnSquadsTest
extends RefCounted














static var on: = UserArgs.args.has("--nettest-ownsquads")
const STAGE: = 4.0
const MINE: = 3
const THEIRS: = 2

const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")
const SQUAD_BOOK: = preload("res://scripts/core/squad_book.gd")


static var _t: = 0.0
static var _staged: = false
static var _made: Array = []


static var _seen: = {}



static func list_of(game: Node) -> Array:
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl):
		return [-1, [], [], 0]


	var roster = cl.get("_unit_roster")
	if roster != null and is_instance_valid(roster):
		var marks = cl.get("_unit_marks")
		if marks != null and is_instance_valid(marks):
			marks._refresh(false)
		var r_forces: Array = []
		var r_calls: Array = []
		for e in roster.entries():
			var sq = e.get("sq")
			if sq == null or not is_instance_valid(sq) or not sq.formed or int(sq.callsign) <= 0:
				continue
			r_forces.append(SupplyNet.squad_force(sq))
			r_calls.append(int(sq.callsign))
		return [r_calls.size(), r_forces, r_calls, 0]
	var bar = cl.get("_squad_bar")
	if bar == null or not is_instance_valid(bar):
		return [-1, [], [], 0]
	bar._rebuild()
	var forces: Array = []
	var calls: Array = []
	var more: = 0
	for t in bar._tiles:
		if t.sq != null and is_instance_valid(t.sq):
			forces.append(SupplyNet.squad_force(t.sq))
			calls.append(int(t.sq.callsign))
		elif not t.more.is_empty():
			more = t.more.size()
	return [bar._tiles.size(), forces, calls, more]



static func host_tick(game: Node, delta: float) -> void :
	if _staged:
		_keep()
		return
	_t += delta
	if _t < STAGE:
		return
	_staged = true
	var team: = 0
	var home: Vector3 = game._home(team)

	for k in MINE + THEIRS:
		var force: = 0 if k < MINE else 1
		var brains: Array = []
		for j in 2:
			var b = game._spawn_rts_man(team, home + Vector3(5.0 * float(k) - 10.0, 0.0, 8.0 + 1.5 * float(j)), 
				SoldierClass.Kind.RIFLEMAN)
			if b == null or not (b is SoldierBrain):
				continue
			b.body.force = force
			brains.append(b)
		var sq = SQUAD_BOOK.form(game, team, brains)
		if sq != null:
			_made.append(sq)
	_keep()
	var said: = PackedStringArray()
	for sq in _made:
		said.append("%d of force %d" % [int(sq.callsign), SupplyNet.squad_force(sq)])
	print("[nettest] host: own squads: made %s on side %d (forces on it: %d)" % [", ".join(said), team, 
		CampaignUnit.forces_of(team)])


static func _keep() -> void :
	for sq in _made:
		if not is_instance_valid(sq):
			continue
		for m in sq.alive():
			if m.body != null and is_instance_valid(m.body):
				m.body.hp = maxf(m.body.hp, 100000.0)



static func client_tick(game: Node) -> void :
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl):
		return
	var team: = int(cl.team)
	var force: = int(cl.force)
	var k1 = SQUAD_NUMBERS.of_number(game, team, 1, SQUAD_NUMBERS.list_force(team, force)) if SQUAD_NUMBERS.on\
	else SQUAD_BOOK.of_number(game, team, 1)
	_seen = {"list": list_of(game), "team": team, "force": force, "forces_on_side": CampaignUnit.forces_of(team), 
		"key1_force": SupplyNet.squad_force(k1) if k1 != null else -1}


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["own_squads"] = _seen



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	if not _staged or _made.size() < MINE + THEIRS:
		print("[nettest] FAIL  own squads: the host never made the five squads (staged %s, made %d)" % [_staged, _made.size()])
		return 1
	var j: Dictionary = last.get("own_squads", {})
	var jl: Array = j.get("list", [-1, [], [], 0])
	var hl: = list_of(game)

	var want_h: Array = []
	var want_j: Array = []
	for sq in SQUAD_NUMBERS.squads_of(game, 0, -1):
		if int(sq.callsign) <= 0:
			continue
		if SupplyNet.squad_force(sq) == 1:
			want_j.append(int(sq.callsign))
		else:
			want_h.append(int(sq.callsign))
	want_h.sort()
	want_j.sort()
	var jc: Array = (jl[2] as Array).duplicate()
	jc.sort()
	var hc: Array = (hl[2] as Array).duplicate()
	hc.sort()
	var fails: = 0
	var lines: Array = []
	if SQUAD_NUMBERS.on:
		lines = [
			[int(hl[0]) > 0 and (hl[1] as Array).count(0) == (hl[1] as Array).size() and str(hc) == str(want_h), 
				"the host's list is its own squads alone: %d tiles, forces %s, numbers %s (its own %s)" % [
					int(hl[0]), str(hl[1]), str(hc), str(want_h)]], 
			[int(j.get("forces_on_side", 0)) >= 2 and int(j.get("force", -1)) == 1, 
				"the joiner is the second player of its side: force %d of %d" % [int(j.get("force", -1)), 
					int(j.get("forces_on_side", 0))]], 
			[(jl[1] as Array).size() >= THEIRS and (jl[1] as Array).count(1) == (jl[1] as Array).size()
					and str(jc) == str(want_j) and want_j.has(1) and want_j.has(2), 
				"the joiner's list is its own squads alone, numbered from 1: %d tiles, forces %s, numbers %s (its own on the host %s)" % [
					int(jl[0]), str(jl[1]), str(jc), str(want_j)]], 
			[int(j.get("key1_force", -1)) == 1, 
				"the joiner's key 1 reaches its own squad 1 (force %d)" % int(j.get("key1_force", -1))], 
		]
	else:
		lines = [
			[(jl[1] as Array).count(0) > 0 and (hl[1] as Array).count(1) > 0, 
				"(control --oldsquadnumbers) both lists the side's, each with the other's: host forces %s, joiner forces %s" % [
					str(hl[1]), str(jl[1])]], 
		]
	for l in lines:
		print("[nettest] %s  own squads: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
