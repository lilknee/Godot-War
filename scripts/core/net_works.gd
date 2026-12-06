class_name NetWorks
extends NetPart













































enum Ev{
	PLAN = 64, UNPLAN = 65, STROKE = 66, UNSTROKE = 67, DIGSTROKE = 68, DONE = 69, 
	CELL = 70, TRAPS = 71, NEST_OFF = 72, SURF = 73, PROG = 74, 
	FOB = 75, FAC = 76, TOWER = 77, PIT = 78, NEST = 79, FORT = 80, BAGS = 81, 
	HP = 82, LOST = 83, CAPTURE = 84, TOWER_OP = 85, PIT_OP = 86, 
	WALL = 87, WALL_OFF = 88, WALL_HIT = 89, TOWER_HIT = 90, COLLAPSE = 91, 
	FORT_PROG = 92, FORT_DONE = 93, BAGS_PROG = 94, BAGS_DONE = 95, BAGS_OFF = 96, 
	FORT_OFF = 97, FOB_STATE = 98, FAC_STATE = 99, MAP_IDS = 100, 
	BRIDGE_HIT = 101, 



	CROSSINGS = 102, TANK_BRIDGE = 103, 




	LINE = 104, UNLINE = 105, LINE_OFF = 106, 




	BUNKER = 107, BUNKER_HIT = 108, BUNKER_OP = 109, 



	ROOF_HIT = 110, 




	BLOCK_HIT = 111, BLOCK_FALL = 112, 




	CFOB = 113, 




	DEPOT = 114, 




	PAPER = 115, 
}
enum Kind{NEST = 10}




enum Op{FINISH = 0, DEMOLISH = 1, STRIP = 2, TEAR = 3, RENET = 4, SHUT = 5}


const NOT_WORLD: = [Ev.PROG, Ev.FORT_PROG, Ev.BAGS_PROG, Ev.FOB_STATE, Ev.FAC_STATE]

const MAKES: = [Ev.DIGSTROKE, Ev.DONE, Ev.CELL, Ev.TRAPS, Ev.NEST_OFF, Ev.FOB, Ev.CFOB, Ev.FAC, 
	Ev.TOWER, Ev.PIT, Ev.NEST, Ev.FORT, Ev.BAGS, Ev.LOST, Ev.CAPTURE, Ev.TOWER_OP, 
	Ev.PIT_OP, Ev.WALL, Ev.WALL_OFF, Ev.COLLAPSE, Ev.BAGS_OFF, Ev.FORT_OFF, 
	Ev.BUNKER, Ev.BUNKER_OP, Ev.PAPER]

const OBJ_KEYS: = ["fob", "facility", "tower", "pit", "repair", "bunker"]
const SURF_WIRE: = 0
const SURF_MINE: = 1
const SURF_NET: = 2

const SURF_TORN: = 3

const PROG_STEPS: = 64.0


var quiet: = 0

var silent: = false
var _made: = PackedInt32Array()

var _expect: Array = []
var _warned: = {}


var _sent_prog: = {}
var _mir: = [{}, {}, {}, {}]
var _sent_fob: = {}
var _sent_fac: = {}
var _sent_fort: = {}
var _sent_bags: = {}
var _bags: Array = []
var _nest_moving: = {}
var _scans: = 0


var _nest_rings: = {}
var _derive_rect: = Rect2()
var _derive_deck: = false
var _redraw: = 0


var _net_keys: Array = []
var _vis_t: = 0.0
var applied: = 0
var errors: = 0


var _by_code: = {}


var _hist: Array = []
var _hist_every: = 0
var _judged_rt: = -1
var _t_n: = 0
var _t_ok: = 0
var _t_bad: Array = []


func setup(n: NetGame) -> void :
	super (n)



	var args: = UserArgs.args
	if args.has("--nettest-child"):




		game._towertest = false
		game._pittest = false
		game._walltest = ""
		game._fobtest = false
		game._mgtest = false
		game._roofbreak = -1.0
		game._attacktest = false




	for a in args:
		if a.begins_with("--nettest-late=") or a.begins_with("--netlate="):
			_late_s = maxf(float(a.get_slice("=", 1)), 1.0)
		elif a.begins_with("--port="):
			_late_port = int(a.get_slice("=", 1))
	if _late_s > 0.0 and not args.has("--nettest-child"):
		_hold_test.call_deferred()


var _late_s: = 0.0
var _late_port: = Net.PORT
var _late_held: = 0.0



var _towerhit: = UserArgs.args.has("--nettest-towerhit")
var _towerhit_t: = 0.0




var _bridgehit: = UserArgs.args.has("--nettest-bridge")
var _bridgehit_t: = 0.0
var _bridgehit_n: = 0





var _bridgetank: = UserArgs.args.has("--nettest-bridgetank")
var _bridgetank_t: = 0.0
var _bridgetank_v: Vehicle = null
var _bridgetank_said: = false




var _hullface: = UserArgs.args.has("--nettest-hullface")
var _hullface_done: = false
var _paint: = UserArgs.args.has("--nettest-paint")
var _painted: = false




var _lines_test: = UserArgs.args.has("--nettest-lines")
var _lines_staged: = false



var _lines_judged: Array = []
const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")

const BUNKER_SCRIPT: = preload("res://scripts/world/bunker.gd")








var _nets_test: = UserArgs.args.has("--nettest-nets")
const CAMO_NET: = preload("res://scripts/world/camo_net.gd")






var _pitjoin: = UserArgs.args.has("--nettest-pit")
var _pj_stage: = 0
var _pj_t: = 0.0
var _pj_before: Array = []
var _pj_pit: TankPit = null
var _pj_bal: = 0.0
var _pj_charged: = -1.0
var _pj_paid: = -1.0
var _nets_stage: = 0
var _nets_t: = 0.0
var _nets_cells: Array = []


var _net_tick: = false
var _net_rebuilds: = 0
var _net_draws: = 0










var _netlines_test: = UserArgs.args.has("--nettest-netlines")









var _bunker_test: = UserArgs.args.has("--nettest-bunker")
var _bk_stage: = 0
var _bk_t: = 0.0
var _bk_host = null
var _bk_rounds: = 0
var _bk_next: = 0.0
const NET_LINE: = preload("res://scripts/world/net_line.gd")
const NET_ROOF_TEST: = preload("res://scripts/core/net_roof_test.gd")
var _nl_stage: = 0
var _nl_t: = 0.0
var _nl_ids: Array = []
var _nl_man = null
var _nl_lips: Array = []
var _nl_was: = 0
var _nl_arrived: = false
var _nl_dest: = Vector3.INF
var _nl_how: = ""
var _nl_under: = -1
var _nl_bars0: = 0


var _nl_bomb_t: = -1.0
var _nl_bomb_tears0: = 0
var _nl_bomb: = -1
var _nl_bomb_key: = Vector2i(-9999, -9999)



var _nl_nade: Grenade = null
var _nl_nade_key: = Vector2i(-9999, -9999)
var _nl_nade_y: = - INF
var _nl_nade_cloth: = NAN


var _nl_crew: = UserArgs.args.has("--nettest-netlines-crew")
var _nl_crew_t: = 0.0
var _nl_crewed: = -1
var _fort_test: = UserArgs.args.has("--nettest-fort")
var _fort_staged: = false
var _lost_test: = UserArgs.args.has("--nettest-lost")
var _lost_t: = 0.0











var _relink_test: = UserArgs.args.has("--nettest-relink")

const NET_HILL_TEST: = preload("res://scripts/core/net_hill_test.gd")

const NET_BRUSH_TEST: = preload("res://scripts/core/net_brush_test.gd")
var _rl_t: = 0.0
var _rl_stage: = 0
var _rl: = {}
var _rl_said: Array = []


func _stage_fort() -> void :
	var men: Array = []
	for s in game.soldiers:
		if s.dead or s.team != 0 or s.brain == null:
			continue
		men.append(s.brain)
		if men.size() >= 8:
			break
	if men.is_empty():
		print("[nettest] host: nobody on team 0 to fortify a house with")
		return
	var here: Vector3 = men[0].body.global_position
	var best = null
	var best_d: = INF
	for b in game.arena.buildings:
		if b == null or b.fallen or b.fob_owner != null or b.windows.is_empty():
			continue
		var d: float = (b.centre as Vector3).distance_to(here)
		if d < best_d:
			best_d = d
			best = b
	if best == null:
		print("[nettest] host: no house to fortify")
		return
	game.fortify_building(best, 0)
	if game.command != null:
		game.command.selected_men = men
		game.command._garrison_click(best)
	print("[nettest] host: fortifying building %d, %d men sent in from %.0f m" % [
		game.arena.buildings.find(best), men.size(), best_d])


func _stage_lost() -> void :
	var sn = game.supply
	if sn == null:
		print("[nettest] host: no supply net to lose anything on")
		return
	for fac in sn.facilities:
		if is_instance_valid(fac) and fac.built and fac.hp > 0.0:
			print("[nettest] host: blowing up shed %s" % fac.name)
			fac.take_blast(Facility.max_hp() * 2.0)
			break
	for team in maxi(int(game.cfg.teams), 2):
		var standing: Array = []
		for f in sn.fobs:
			if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
				standing.append(f)
		if standing.size() >= 2:
			var f: Fob = standing[standing.size() - 1]
			print("[nettest] host: blowing up base %s of team %d" % [f.name, team])
			f.take_blast(Fob.max_hp() * 2.0, f.global_position + Vector3(12.0, 0.0, 0.0))
			return
	print("[nettest] host: no side has a base to spare")





func _rl_base(team: int, at: Vector3) -> Fob:
	var sn: SupplyNet = game.supply
	if at == Vector3.INF or sn == null or game.trench == null:
		return null
	var f: Fob = sn.build_fob(at, team, true)
	if f == null or f.built:
		return f
	var done: = [f.site_cell]
	NetWorks.root(game, game.trench.finish_works.bind(done), [Ev.DONE, done])
	return f


func _rl_spot(team: int, from: Vector3, radii: Array, also: = Callable()) -> Vector3:
	var sn: SupplyNet = game.supply
	for r in radii:
		for a in 32:
			var p: Vector3 = from + Vector3(cos(a * TAU / 32.0), 0.0, 
				sin(a * TAU / 32.0)) * float(r)
			if sn.placement_error(p, team, true) == "" and ( not also.is_valid() or also.call(p)):
				return p
	return Vector3.INF




func _rl_pair() -> Array:
	var sn: SupplyNet = game.supply
	var gate: Vector3 = sn.gates[0]
	var a: = _rl_base(0, _rl_spot(0, gate, [80.0, 100.0, 120.0, 140.0, 160.0, 190.0]))
	if a == null or not a.built:
		return []
	var own: = sn.own_spacing()
	var b: = _rl_base(0, _rl_spot(0, a.global_position, 
		[own + 4.0, own + 14.0, own + 26.0, own + 40.0, own + 60.0], 
		func(p: Vector3) -> bool:
			var d: = p.distance_to(a.global_position) + 10.0
			if p.distance_to(gate) < d:
				return false
			for f in sn.fobs:
				if f != a and is_instance_valid(f) and f.team == 0 and f.built\
				and p.distance_to(f.global_position) < d:
					return false
			return true))
	if b == null or not b.built:
		return []
	return [a, b]


func _rl_say(ok: bool, what: String) -> void :
	_rl_said.append([ok, what])
	print("[nettest] host: relink %s -- %s" % ["as meant" if ok else "NOT as meant", what])


func _stage_relink(delta: float) -> void :
	var sn: SupplyNet = game.supply
	if sn == null or game.trench == null:
		_relink_test = false
		return
	_rl_t += delta
	match _rl_stage:
		0:
			if _rl_t < 12.0:
				return
			_rl_stage = 1
			sn.credit(0, 6000.0)
			sn.credit(1, 6000.0)

			SupplyNet._rules["--nofobcap"] = false
			var pair: = _rl_pair()
			if pair.is_empty():
				_rl_say(false, "no chain could be staged")
				_relink_test = false
				return
			_rl.a = pair[0]
			_rl.b = pair[1]
			print("[nettest] host: relink -- a chain of ours, B off A")
		1:
			if _rl_t < 18.0:
				return
			_rl_stage = 2
			var b: Fob = _rl.b
			sn.on_fob_lost(_rl.a, true)
			var to = (sn.links.get(b.get_instance_id(), {}) as Dictionary).get("to")
			_rl_say(sn.is_live(b) and (typeof(to) == TYPE_NIL or is_instance_valid(to)), 
				"A pulled down: B works, hung off %s" % ("the depot" if typeof(to) == TYPE_NIL
					else "a working base"))
		2:
			if _rl_t < 22.0:
				return
			_rl_stage = 3
			var pair: = _rl_pair()
			if pair.is_empty():
				_rl_say(false, "no second chain could be staged")
				_relink_test = false
				return
			_rl.a2 = pair[0]
			_rl.b2 = pair[1]
			_rl.a2_at = (pair[0] as Fob).global_position
		3:
			if _rl_t < 28.0:
				return
			_rl_stage = 4
			(_rl.a2 as Fob).take_blast(Fob.max_hp() * 2.0)
			_rl_say( not sn.is_live(_rl.b2), "A2 blown up: B2 is dark")
		4:
			if _rl_t < 34.0:
				return
			_rl_stage = 5
			var b2: Fob = _rl.b2
			var reach: = sn.relink_reach()
			var at: = _rl_spot(0, _rl.a2_at, [0.0, 10.0, 20.0, 30.0, 40.0, 55.0], 
				func(p: Vector3) -> bool: return p.distance_to(b2.global_position) <= reach - 4.0)
			var n: = sn.relinked
			var m: = _rl_base(0, at)
			_rl_say(m != null and m.built and sn.is_live(b2) and sn.relinked > n, 
				"a base finished where A2 stood (%.0f m from B2): B2 mended" % (
					m.global_position.distance_to(b2.global_position) if m != null else -1.0))
		5:
			if _rl_t < 40.0:
				return
			_rl_stage = 6


			var mid: Vector3 = (sn.gates[0] + sn.gates[1]) * 0.5
			var r_at: = _rl_spot(1, mid, [0.0, 20.0, 40.0, 60.0, 80.0, 100.0])
			var site: Fob = sn.build_fob(r_at, 1, true) if r_at != Vector3.INF else null
			if site == null:
				_rl_say(false, "no RED site could be staked")
				_relink_test = false
				return
			_rl.site = site
			_rl.called = sn.sites_called_off
			var ours: = _rl_base(0, _rl_spot(0, r_at, [70.0, 85.0, 100.0, sn.min_spacing() - 8.0]))
			if ours == null:
				_rl_say(false, "no ground of ours inside the RED site's spacing")
				_relink_test = false
		6:
			if _rl_t < 44.0:
				return
			_rl_stage = 7
			_relink_test = false
			SupplyNet._rules["--nofobcap"] = true
			var site = _rl.get("site")
			_rl_say(sn.sites_called_off > int(_rl.get("called", 0))
				and (site == null or not is_instance_valid(site) or not sn.fobs.has(site)), 
				"ours finished first: RED's site called off")


func _tower_hit_test(delta: float) -> void :
	_towerhit_t += delta
	var t = game.get("_tower_watch")
	if t == null or not is_instance_valid(t) or not t.built or t.fallen\
	or _towerhit_t < 4.0:
		return
	_towerhit_t = 0.0
	print("[nettest] host: a rocket at the tower (hp %.1f, stage %d)" % [t.hp, t.stage])
	game.on_explosion(t.global_position + Vector3(2.4, 0.3, 3.4), 1, Vector3.UP, 1.0, 
		ExplosionFX.Kind.ROCKET)


func _bridge_hit_test(delta: float) -> void :
	_bridgehit_t += delta
	var a = game.arena
	if a == null or a.bridges.is_empty() or _bridgehit_t < 3.0:
		return
	_bridgehit_t = 0.0
	var b: Bridge = a.bridges[0]
	_bridgehit_n += 1
	var along: = sin(float(_bridgehit_n) * 1.7) * b.half_len * 0.5
	var at: = b.origin + b.ax * along + Vector3(0.0, b.deck_y + 0.2, 0.0)
	print("[nettest] host: a shell on crossing 0 (%.0f%% of its roadway left)"
		%(b.whole_share() * 100.0))
	game.on_explosion(at, 1, Vector3.UP, 1.4, ExplosionFX.Kind.SHELL)


func _bridge_tank_test(delta: float) -> void :
	_bridgetank_t += delta
	if _bridgetank_v == null:
		if _bridgetank_t < 2.0:
			return
		var sn = game.supply
		var gate: Vector3 = sn.gates[0] if sn != null else Vector3.ZERO
		var s: = BridgeLayer.site_near(game, Vector3.ZERO, gate, INF)
		if not bool(s.get("ok", false)):
			if not _bridgetank_said:
				_bridgetank_said = true
				print("[nettest] host: no site for a bridge tank (%s)" % s.get("why", "?"))
			return
		var at: Vector3 = (s.stage as Vector3) - (s.axis as Vector3) * 12.0


		var who: = 1 if game.cfg != null and game.cfg.versus else 0
		_bridgetank_v = game.spawn_rts_vehicle(who, at, Vehicle.Kind.BRIDGE)
		_bridgetank_t = 0.0
		print("[nettest] host: a bridge tank of team %d by the river at (%.0f,%.0f)" % [who, at.x, at.z])
		return
	if not is_instance_valid(_bridgetank_v) or _bridgetank_v.bridger == null:
		return
	var bl: BridgeLayer = _bridgetank_v.bridger
	if game.cfg != null and game.cfg.versus:
		return
	if bl.state == BridgeLayer.State.CARRY and bl.laid == 0 and _bridgetank_t > 3.0:
		_bridgetank_t = 0.0
		var why: = bl.order_lay(_bridgetank_v.global_position, true)
		print("[nettest] host: the bridge tank sent to lay (%s)" % (why if why != "" else "taken"))





func _hull_face_test() -> void :
	_hullface_done = true
	var who: = 1 if game.cfg != null and game.cfg.versus else 0
	var home: = Vector3.INF
	if game.supply != null:
		for f in game.supply.fobs:
			if is_instance_valid(f) and f.team == who and f.built:
				home = f.global_position
				break
	if home == Vector3.INF:
		home = game._home(who)
	var toward: = Vector3( - home.x, 0.0, - home.z)
	toward = toward.normalized() if toward.length() > 1.0 else Vector3.FORWARD
	var across: = Vector3( - toward.z, 0.0, toward.x)
	for k in 3:
		game.spawn_rts_vehicle(who, home + toward * 70.0 + across * (float(k) - 1.0) * 10.0, 
			Vehicle.Kind.TANK)
	print("[nettest] host: three tanks of team %d off its base at (%.0f,%.0f) for the joiner to turn"
		%[who, home.x, home.z])


func _hold_test() -> void :
	if ng._test_s <= 0.0:
		_late_s = 0.0
		return
	_late_held = ng._test_s
	ng._test_s = 0.0
	print("[nettest] host: holding the joiner back %.0f s" % _late_s)



func _late_spawn() -> void :
	if _late_held <= 0.0 or Time.get_ticks_msec() < int(_late_s * 1000.0):
		return
	ng._test_s = _late_held
	_late_held = 0.0
	print("[nettest] host: %.0f s in, spawning the joiner late" % _late_s)
	ng._test_spawn_child(_late_port)


func event_range() -> Vector2i:
	return Vector2i(64, 127)


func kinds() -> Array[int]:
	return [Kind.NEST]


func is_world(code: int) -> bool:
	return not NOT_WORLD.has(code)




func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	if int(ev[0]) == Ev.PROG:
		var c: Vector2i = ev[1]
		b.put_32(c.x)
		b.put_32(c.y)
		b.put_u16(int(clampf(float(ev[2]), 0.0, 1.0) * 65535.0))
		return
	b.put_var(ev.slice(1), false)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	if code == Ev.PROG:
		var x: = b.get_32()
		var y: = b.get_32()
		var d: = float(b.get_u16()) / 65535.0
		return [code, Vector2i(x, y), d]
	var rest = b.get_var(false)
	if not (rest is Array):
		return []
	var out: Array = [code]
	out.append_array(rest)
	return out








static func of(g) -> NetWorks:

	if (Net.role == Net.Role.OFF and not ReplayRec.solo) or g == null or not is_instance_valid(g):
		return null
	var n = g.get("net_game")
	if n == null:
		return null
	return (n as NetGame).works




static func outer(g) -> bool:
	if not Net.tells():
		return false
	var w: = of(g)
	return w != null and w.quiet == 0





static func root(g, fn: Callable, ev: Array) -> Variant:
	var w: = of(g)
	if w == null:
		return fn.call()
	return w._root(fn, ev)


func _root(fn: Callable, ev: Array) -> Variant:
	var out: = _ids_in(ev)
	quiet += 1
	ng.mute += 1
	_made = PackedInt32Array()
	var r = fn.call()
	ng.mute -= 1
	quiet -= 1
	var made: = _made
	_made = PackedInt32Array()
	out = _finish_ev(out, r, made)
	if not out.is_empty():
		ng.rec(out)
	return r



static func note(g, ev: Array) -> void :
	var w: = of(g)
	if w == null or w.quiet > 0 or not Net.tells():
		return
	w.ng.rec(w._ids_in(ev))




static func born(g, o: Object) -> void :
	var w: = of(g)
	if w != null:
		w._born(o)


func _born(o: Object) -> void :
	if Net.tells():
		var id: = ng.assign_id(o)
		if quiet > 0:
			_made.append(id)
		elif _in_match():
			var what: String = (o.get_script() as Script).get_global_name()\
			if o.get_script() != null else o.get_class()
			_warn_once("a %s was put down outside anything NetWorks records" % what)
		return
	if o is MgNest:

		(o as Node).set_physics_process(false)
	if not _expect.is_empty():
		ng.bind(int(_expect.pop_front()), o)




static func unsent_line(g, job: String) -> void :
	var w: = of(g)
	if w != null and Net.tells() and w.quiet == 0 and w._in_match():
		w._warn_once("a %s line was laid outside anything NetWorks records" % job)





static func bags_born(g, s: Sandbags, under: Node) -> void :
	var w: = of(g)
	if w == null:
		return
	if not Net.tells():
		w._born(s)
		return
	var id: = w.ng.assign_id(s)
	if w.quiet > 0:
		w._made.append(id)
		return
	if under is Fortification:
		return
	w._bags.append(s)
	w.ng.rec([Ev.BAGS, s.spans.duplicate(true), s.height, s.team, s.progress, 
		PackedInt32Array([id])])




static func planned(g, c: Vector2i) -> void :
	var w: = of(g)
	if w == null or w.quiet > 0 or not Net.tells():
		return
	var tr = g.get("trench")
	if tr == null or not tr.works.has(c):
		return
	var e: Dictionary = tr.works[c]
	w.ng.rec([Ev.PLAN, c, int(e.get("team", 0)), w._meta_out(e.get("meta", {})), 
		float(e.get("speed", 1.0))])



func _ids_in(ev: Array) -> Array:
	var out: = ev.duplicate()
	for i in range(1, out.size()):
		if typeof(out[i]) == TYPE_OBJECT:
			out[i] = ng.id_of(out[i])
	return out




func _finish_ev(ev: Array, r, made: PackedInt32Array) -> Array:
	match int(ev[0]):
		Ev.FOB, Ev.CFOB:
			var f: = r as Fob
			if f == null:
				return []
			var link = null
			if f.net != null:
				link = (f.net.links.get(f.get_instance_id(), {}) as Dictionary).get("to")
			ev.append(ng.id_of(link) if link != null and is_instance_valid(link) else 0)
			ev.append(f.pad_cells.duplicate())




			if int(ev[0]) == Ev.FOB:
				ev.append((1 if f.og else 0) | (2 if f.post else 0) | (4 if f.outpost != null else 0))
				if f.outpost != null:
					ev.append(f.facing)
		Ev.FAC:
			var fac: = r as Facility
			if fac == null:
				return []
			ev.append(ng.id_of(fac.host) if fac.host != null else 0)
			ev.append(fac.pad_cells.duplicate())
		Ev.TOWER:
			var t: = r as Tower
			if t == null:
				return []
			ev.append([t.site_cell] if t.site_cell.x > -9000 else [])
		Ev.BUNKER:

			if r == null or not is_instance_valid(r):
				return []
			ev.append([r.site_cell] if r.site_cell.x > -9000 else [])
		Ev.PIT:
			var p: = r as TankPit
			if p == null:
				return []
			ev.append(p.site_cells.duplicate())
		Ev.NEST, Ev.FORT:
			if r == null or made.is_empty():
				return []
		Ev.CELL:

			if bool(ev[2]) and r != true:
				return []
		Ev.TRAPS, Ev.NEST_OFF, Ev.WALL, Ev.WALL_OFF, Ev.LINE_OFF:
			if r != true:
				return []
		Ev.PIT_OP:
			if int(ev[2]) in [Op.STRIP, Op.TEAR, Op.RENET, Op.SHUT] and r != true:
				return []
	ev.append(made)
	return ev


func _meta_out(meta: Dictionary) -> Dictionary:
	var m: = {}
	for k in meta:
		var v = meta[k]
		if OBJ_KEYS.has(k):
			var o = instance_from_id(int(v)) if int(v) != 0 else null
			m[k] = ng.id_of(o) if o != null else 0
		elif NetGame._plain(v):
			m[k] = v
	return m


func _meta_in(m: Dictionary) -> Dictionary:
	var meta: = m.duplicate(true)
	for k in OBJ_KEYS:
		if meta.has(k):
			var o = ng.obj(int(meta[k]))
			meta[k] = (o as Object).get_instance_id() if o != null else 0
	return meta



func _in_match() -> bool:
	return ng.describe_match().size() > 0 and ng.tick_usec() > 0


func _warn_once(what: String) -> void :
	if _warned.has(what):
		return
	_warned[what] = true
	push_warning("[networks] %s" % what)




func reset_host() -> void :
	quiet = 0
	_made = PackedInt32Array()
	_sent_prog.clear()
	_sent_fob.clear()
	_sent_fac.clear()
	_sent_fort.clear()
	_sent_bags.clear()
	_bags.clear()
	_nest_moving.clear()
	_hist.clear()
	_judged_rt = -1
	_t_n = 0
	_t_ok = 0
	_t_bad.clear()


	var tr = game.trench
	_mir = [{}, {}, {}, {}]
	if tr != null:
		_mir[SURF_WIRE] = (tr.wire as Dictionary).duplicate()
		for c in tr.mines:
			_mir[SURF_MINE][c] = _mine_val(tr.mines[c])


		for c in tr.netting:
			_mir[SURF_NET][c] = int(tr.net_team.get(c, 0))
		for c in tr.net_torn:
			_mir[SURF_TORN][c] = int(tr.net_team.get(c, 0))


	var ids: = PackedInt32Array()
	for nest in game.nests:
		if is_instance_valid(nest) and nest.has_meta(&"net_map"):
			ids.append(ng.assign_id(nest))
	if not ids.is_empty():
		ng.rec([Ev.MAP_IDS, ids])


static func _mine_val(m: Dictionary) -> Array:
	return [int(m.get("team", 0)), bool(m.get("spotted", false))]



func host_scan() -> void :
	_scans += 1
	var tr = game.trench
	if tr != null:
		for c: Vector2i in tr.works:
			var d: float = tr.works[c].get("done", 0.0)
			var q: = int(d * PROG_STEPS)
			if q > 0 and int(_sent_prog.get(c, 0)) != q:
				_sent_prog[c] = q
				ng.rec([Ev.PROG, c, d])
		if _scans % 40 == 0:
			for c in _sent_prog.keys():
				if not tr.works.has(c):
					_sent_prog.erase(c)
		_diff_surf(tr.wire, SURF_WIRE)
		_diff_surf(tr.mines, SURF_MINE)
		_diff_surf(tr.netting, SURF_NET)
		_diff_surf(tr.net_torn, SURF_TORN)
	var sn = game.supply
	if sn != null:
		for f: Fob in sn.fobs:
			if not is_instance_valid(f):
				continue
			var id: = ng.id_of(f)
			if id == 0:
				continue









			var st: = [snappedf(f.ammo, 0.1), f.capture_team, snappedf(f.capture_t, 0.25), 
				snappedf(maxf(f.hp, 0.0), 1.0), mini(f.defenders, 99), 
				(1 if f.contested else 0) | (2 if f.halted else 0), f.builders, 
				snappedf(f.ammo_train_t, 1.0) if f.ammo_train_t >= 0.0 else -1.0, 
				sn.fob_trucks(f), 1 if sn.own_lorry_lost(f) else 0, 
				snappedf(f.digger_train_t, 1.0) if f.digger_train_t >= 0.0 else -1.0, 

				f.force]
			if _sent_fob.get(id) != st:
				_sent_fob[id] = st
				ng.rec([Ev.FOB_STATE, id, st])


		for op: Fob in sn.posts:
			if not is_instance_valid(op) or op.outpost == null:
				continue
			var oid: = ng.id_of(op)
			if oid == 0:
				continue
			var ost: = [snappedf(op.ammo, 0.1), snappedf(maxf(op.hp, 0.0), 1.0), 2 if op.halted else 0, op.builders, op.force]
			if _sent_fob.get(oid) != ost:
				_sent_fob[oid] = ost
				ng.rec([Ev.FOB_STATE, oid, ost])
		for fac: Facility in sn.facilities:
			if not is_instance_valid(fac):
				continue
			var id: = ng.id_of(fac)
			if id == 0:
				continue



			var fl: = (1 if fac._clock_on else 0) | (2 if (fac._door_want or fac._door_hold > 0.0
				or not fac._departures.is_empty()) else 0)








			var st: = [snappedf(maxf(fac.hp, 0.0), 1.0), fac.queue.duplicate(), fac.auto, 
				fac.rally, snappedf(fac._cycle_t, 0.25), fl, fac.builders, 
				fac.medic_count(), fac.patient_count(), 
				fac.silo.net_pack() if fac.silo != null else [], int(fac.force)]
			if _sent_fac.get(id) != st:
				_sent_fac[id] = st
				ng.rec([Ev.FAC_STATE, id, st])
	for fo in game.forts:
		if not is_instance_valid(fo) or fo._done:
			continue
		var id: = ng.id_of(fo)
		var q: = int(fo.progress * 40.0)
		if id != 0 and q > 0 and int(_sent_fort.get(id, 0)) != q:
			_sent_fort[id] = q
			ng.rec([Ev.FORT_PROG, id, fo.progress])
	for i in range(_bags.size() - 1, -1, -1):
		var s = _bags[i]
		if not is_instance_valid(s) or s.is_queued_for_deletion():
			_bags.remove_at(i)
			continue
		if s.progress >= 1.0:
			continue
		var id: = ng.id_of(s)
		var q: = int(s.progress * 40.0)
		if id != 0 and q > 0 and int(_sent_bags.get(id, 0)) != q:
			_sent_bags[id] = q
			ng.rec([Ev.BAGS_PROG, id, s.progress])


func _diff_surf(now: Dictionary, kind: int) -> void :
	var mir: Dictionary = _mir[kind]
	for c: Vector2i in now:
		var v = _mine_val(now[c]) if kind == SURF_MINE else (
			int(game.trench.net_team.get(c, 0)) if kind >= SURF_NET else true)
		if not mir.has(c) or mir[c] != v:
			mir[c] = v
			ng.rec([Ev.SURF, kind, c, true, v])
	if mir.size() == now.size():
		return
	for c in mir.keys():
		if not now.has(c):
			mir.erase(c)
			ng.rec([Ev.SURF, kind, c, false, false])




func host_pack(b: StreamPeerBuffer) -> int:
	var n: = 0
	for nest in game.nests:
		if not is_instance_valid(nest):
			continue
		var id: = ng.id_of(nest)
		if id == 0:
			continue
		var y: float = nest._yaw_now
		var busy: bool = nest.manned() or nest._recoil > 0.0\
		or absf(angle_difference(y, nest.home_yaw)) > 0.004 or absf(nest._elev) > 0.002
		if busy:
			_nest_moving[id] = true
		elif _nest_moving.has(id):
			_nest_moving.erase(id)
		else:
			continue
		b.put_u32(id)
		b.put_u8(Kind.NEST)
		b.put_float(y)
		b.put_u8(int(clampf(nest._recoil, 0.0, 1.0) * 255.0))

		b.put_half(nest._elev)
		n += 1
	return n




func host_join_events() -> Array:
	var out: Array = []
	var tr = game.trench
	if tr != null:
		for c: Vector2i in tr.works:
			var d: float = tr.works[c].get("done", 0.0)
			if d > 0.0:
				out.append([Ev.PROG, c, d])
	for id in _sent_fob:
		out.append([Ev.FOB_STATE, id, _sent_fob[id]])
	for id in _sent_fac:
		out.append([Ev.FAC_STATE, id, _sent_fac[id]])
	for fo in game.forts:
		if is_instance_valid(fo) and not fo._done and fo.progress > 0.0:
			out.append([Ev.FORT_PROG, ng.id_of(fo), fo.progress])
	for s in _bags:
		if is_instance_valid(s) and s.progress < 1.0 and s.progress > 0.0:
			out.append([Ev.BAGS_PROG, ng.id_of(s), s.progress])
	return out


func host_physics(_delta: float) -> void :
	if _late_held > 0.0:
		_late_spawn()
	if not ng.test_running() or not Net.is_host() or not _on_a_map():
		return
	if _towerhit and ng.is_live():
		_tower_hit_test(_delta)
	if _bridgehit and ng.is_live():
		_bridge_hit_test(_delta)
	if _bridgetank and ng.is_live():
		_bridge_tank_test(_delta)
	if _hullface and not _hullface_done and ng.is_live():
		_hull_face_test()
	if _nets_test and ng.is_live() and game.trench != null:
		_nets_stage_tick(_delta)
	if _pitjoin and ng.is_live() and game.trench != null:
		_pit_join_tick(_delta)
	if _netlines_test and ng.is_live() and game.trench != null and game.command != null:
		_netlines_tick(_delta)
	if _bunker_test and ng.is_live() and game.trench != null and game.command != null:
		_bunker_tick(_delta)

	if NET_ROOF_TEST.on and ng.is_live():
		NET_ROOF_TEST.host_tick(game, _delta)


	if _paint and not _painted and ng.is_live() and game.trench != null:
		_painted = true
		game._paint_stake = true
		game._paint_at_spawn = true
		print("[nettest] host: painting a line to be dug")
		game._stage_paint_at(Vector3.ZERO)

	if _lines_test and not _lines_staged and ng.is_live() and game.trench != null\
	and game.command != null:
		_lines_staged = true
		var w_ok: bool = FIELD_LINES.stage_line(game, game.command, CommandLayer.Tool.WIRE, 12.0)
		var t_ok: bool = FIELD_LINES.stage_line(game, game.command, CommandLayer.Tool.TANKTRAP, 20.0)


		var team: int = int(game.command.team)
		if not game.arena.spawns.is_empty() and game.has_method("_spawn_squad"):
			var sp: Vector3 = game.arena.spawns[clampi(team, 0, game.arena.spawns.size() - 1)]
			var fr: = TrenchBrush.enemy_front(game.arena, team)
			game._spawn_squad(team, game.squads.size(), sp + Vector3(fr.x, 0.0, fr.y) * 14.0, 
				[SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
					SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
					SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN])
		print("[nettest] host: drew a wire line %s and a trap line %s, a working party beside them"
			%["yes" if w_ok else "NO", "yes" if t_ok else "NO"])

	if _fort_test and not _fort_staged and ng.is_live():
		_fort_staged = true
		_stage_fort()


	if _lost_test and ng.is_live():
		_lost_t += _delta
		if _lost_t > 120.0:
			_lost_test = false
			_stage_lost()

	if _relink_test and ng.is_live():
		_stage_relink(_delta)

	if NetHoldTest.on:
		NetHoldTest.host_tick(game, _delta)

	if NET_HILL_TEST.on and ng.is_live():
		NET_HILL_TEST.host_tick(game, _delta)
	if NET_BRUSH_TEST.on and ng.is_live():
		NET_BRUSH_TEST.host_tick(game, _delta)
	_hist_every += 1


	if _hist_every % 6 == 0:
		_hist.append([ng.tick_usec(), summary()])
		if _hist.size() > 900:
			_hist.pop_front()
	_judge_latest()




func reset_client() -> void :
	_expect.clear()
	_nest_rings.clear()
	_derive_rect = Rect2()
	_derive_deck = false
	_redraw = 0
	_bags.clear()
	applied = 0
	errors = 0
	var tr = game.trench if game != null else null
	if tr != null:
		tr.set(&"net_cells", null)


func client_unpack(kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	if kind != Kind.NEST:
		return
	var y: = b.get_float()
	var r: = float(b.get_u8()) / 255.0
	var e: = b.get_half()
	if not _nest_rings.has(id):
		_nest_rings[id] = []
	var ring: Array = _nest_rings[id]
	ring.append([t, y, r, e])
	if ring.size() > 6:
		ring.pop_front()






var _bt_top: = 0


func _bridge_tank_seen() -> Array:
	if game == null or game.arena == null:
		return [_bt_top, 0, 0, 0]
	var holding: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and v.bridger != null:
			_bt_top = maxi(_bt_top, v.bridger.state)
			if not v.bridger.has_bridge() and BridgeLayer._mesh_of(v.bridger._near) != null:
				holding += 1
	var laid: = 0
	var hung: = 0
	for b in game.arena.bridges:
		if b is TankBridge:
			laid += 1
			var tb: TankBridge = b
			var both: = tb.holders.size() == 2
			for h in tb.holders:
				both = both and is_instance_valid(h) and (h as Node).get_child_count() > 0
			hung += 1 if both else 0
	return [_bt_top, laid, hung, holding]


func client_physics(rt: int) -> void :
	if _bridgetank:
		_bridge_tank_seen()
	for id in _nest_rings:
		var nest = ng.obj(int(id))
		var ring: Array = _nest_rings[id]
		if nest == null or not (nest is MgNest) or ring.is_empty():
			continue
		var a: Array = ring[0]
		var bb: Array = a
		for e in ring:
			if int(e[0]) <= rt:
				a = e
				bb = e
			else:
				bb = e
				break
		var k: = 0.0
		if int(bb[0]) > int(a[0]):
			k = clampf(float(rt - int(a[0])) / float(int(bb[0]) - int(a[0])), 0.0, 1.0)
		(nest as MgNest)._recoil = lerpf(float(a[2]), float(bb[2]), k)
		(nest as MgNest)._elev = lerpf(float(a[3]), float(bb[3]), k)
		(nest as MgNest)._apply_yaw(lerp_angle(float(a[1]), float(bb[1]), k))
	_flush_redraw()
	_vis_t -= 1.0 / float(Engine.physics_ticks_per_second)
	if _vis_t <= 0.0:
		_vis_t = 0.25
		_tick_visuals()



func _flush_redraw() -> void :
	var tr = game.trench
	if tr != null and _redraw != 0:
		if _redraw & 1:


			if _net_tick:
				_net_rebuilds += 1
			tr.rebuild()
		else:
			if _redraw & 2:
				tr._flush_wire()
			if _redraw & 4:
				tr._flush_mines()
				tr.stamp_fields()
			if _redraw & 8:
				_net_draws += _net_keys.size()
				for c in _net_keys:
					tr.nets_changed(c)
	_net_keys.clear()
	_net_tick = false
	_redraw = 0
	if _derive_rect.size.x > 0.0 and game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(_derive_rect, _derive_deck)
	_derive_rect = Rect2()
	_derive_deck = false


func _derive(r: Rect2, deck: = false) -> void :
	if r.size.x <= 0.0:
		return
	_derive_rect = r if _derive_rect.size.x <= 0.0 else _derive_rect.merge(r)
	_derive_deck = _derive_deck or deck



func _tick_visuals() -> void :
	var sn = game.supply
	if sn == null:
		return
	for fac: Facility in sn.facilities:
		if not is_instance_valid(fac):
			continue
		fac._refresh_offline()
		fac._set_running(fac.built and fac.hp > 0.0 and Facility.CYCLE[fac.kind] > 0.0
			and fac.supplied())


func apply_event(ev: Array) -> void :
	_apply(ev)







func apply_world_silently(ev: Array) -> void :
	silent = true
	_apply(ev)
	silent = false


func _apply(ev: Array) -> void :
	if ev.is_empty() or game == null or game.arena == null:
		return
	var code: = int(ev[0])
	applied += 1
	var name: String = Ev.find_key(code) if Ev.find_key(code) != null else str(code)
	_by_code[name] = int(_by_code.get(name, 0)) + 1
	_expect = []
	if MAKES.has(code):
		var made = ev[ev.size() - 1]
		if made is PackedInt32Array:
			_expect = Array(made)
	var tr = game.trench
	var sn = game.supply
	match code:
		Ev.PLAN:
			if tr == null:
				_err("PLAN with no trench")
				return
			var c: Vector2i = ev[1]
			tr.works[c] = {"done": 0.0, "crew": [], "team": int(ev[2]), 
				"meta": _meta_in(ev[3]), "speed": float(ev[4])}


			tr._mark_staked(c, true)
		Ev.UNPLAN:
			if tr != null:
				tr.unplan(ev[1])
		Ev.STROKE:
			if tr == null:
				_err("STROKE with no trench")
				return
			var got: int = tr.plan_stroke(ev[1], int(ev[2]), ev[3], int(ev[4]), _meta_in(ev[5]))
			if got != int(ev[6]):
				_err("stroke %d came out as %d" % [int(ev[6]), got])
		Ev.UNSTROKE:
			if tr != null:
				tr.unplan_stroke(int(ev[1]))
		Ev.DIGSTROKE:
			if tr != null:
				tr.dig_stroke_now(int(ev[1]), bool(ev[2]))
		Ev.LINE:


			if tr == null:
				_err("LINE with no trench")
				return
			var lid: int = tr.plan_line(ev[1], String(ev[2]), int(ev[3]), _meta_in(ev[4]))
			if lid != int(ev[5]):
				_err("line %d came out as %d" % [int(ev[5]), lid])
		Ev.UNLINE:
			if tr != null:
				tr.unplan_line(int(ev[1]))
		Ev.LINE_OFF:
			if tr != null and not tr.remove_line_section(int(ev[1]), int(ev[2])):
				_err("line %d section %d taken up here refused" % [int(ev[1]), int(ev[2])])
		Ev.DONE:
			if tr == null:
				_err("DONE with no trench")
				return
			for c in ev[1]:
				if not tr.works.has(c):
					_err("finished work %s is not staked here" % str(c))
			tr.finish_works(ev[1])
		Ev.CELL:
			if tr == null:
				return
			var c: Vector2i = ev[1]
			if bool(ev[2]):
				tr.cells[c] = true
			else:
				tr.erase_cell(c)
			_redraw |= 1
			var w: Vector3 = tr.centre_of(c)
			_derive(Rect2(w.x - TrenchNet.CELL, w.z - TrenchNet.CELL, 
				TrenchNet.CELL * 2.0, TrenchNet.CELL * 2.0), true)
		Ev.TRAPS:
			if tr == null:
				return
			var c: Vector2i = ev[1]
			var ok: bool = tr.place_traps(c) if bool(ev[2]) else tr.remove_traps(c)
			if not ok:
				_err("traps %s on %s refused here" % ["on" if bool(ev[2]) else "off", str(c)])
			_redraw |= 1
			var w: Vector3 = tr.centre_of(c)
			_derive(Rect2(w.x - TrenchNet.CELL, w.z - TrenchNet.CELL, 
				TrenchNet.CELL * 2.0, TrenchNet.CELL * 2.0))
		Ev.NEST_OFF:
			if tr != null:
				var n = tr.nests.get(ev[1])
				if n != null and is_instance_valid(n):
					ng.unbind(ng.id_of(n))
				tr.remove_nest(ev[1])
		Ev.SURF:
			_apply_surf(int(ev[1]), ev[2], bool(ev[3]), ev[4])
		Ev.PROG:
			if tr != null and tr.works.has(ev[1]):
				tr.works[ev[1]].done = float(ev[2])
				tr._mark_work(ev[1])
		Ev.FOB:
			_put_fob(ev)
		Ev.CFOB:
			_put_cfob(ev)
		Ev.PAPER:
			if int(ev[2]) < 0:
				CampaignWorks.lay_live(game, ev[1])
			else:
				CampaignLines.put_stage(game, ev[1], int(ev[2]) == 1)
		Ev.DEPOT:
			if game.campaign == null:
				_err("DEPOT with no campaign")
			else:
				OneMapDepots.put(game.campaign, {"id": int(ev[1]), "kind": int(ev[2]), "pos": ev[3], 
					"destroyed": bool(ev[4]), "holder": -1, "taking": -1, "clock": 0.0}, ev[5])
		Ev.FAC:
			_put_facility(ev)
		Ev.TOWER:
			_put_tower(ev)
		Ev.BUNKER:
			_put_bunker(ev)
		Ev.PIT:
			_put_pit(ev)
		Ev.NEST:


			game.build_mg_nest(ev[1], int(ev[2]), ev[3], 
				ev[4] if ev.size() > 5 and ev[4] is Vector3 else Vector3.ZERO)
		Ev.FORT:
			var bi: = int(ev[1])
			if bi < 0 or bi >= game.arena.buildings.size():
				_err("FORT on building %d, which is not here" % bi)
				return
			game.fortify_building(game.arena.buildings[bi], int(ev[2]))
		Ev.BAGS:
			var s: = Sandbags.new()
			s.game = game
			s.height = float(ev[2])
			s.spans = (ev[1] as Array).duplicate(true)
			s.progress = float(ev[4])
			s.raise(game, int(ev[3]))
			_bags.append(s)
		Ev.HP:
			var o = _object(ev[1], "HP")
			if o is Fob or o is Facility:
				o.hp = float(ev[2])
				if o.hp > 0.0:
					o._crumble()
		Ev.LOST:
			var o = _object(ev[1], "LOST")
			if o is Fob and sn != null:
				sn.on_fob_lost(o, bool(ev[2]))
			elif o is Facility and sn != null:
				sn.on_facility_lost(o)
			ng.unbind(int(ev[1]))
		Ev.CAPTURE:
			var o = _object(ev[1], "CAPTURE")
			if o is Fob and sn != null:
				sn.capture_fob(o, int(ev[2]))
		Ev.TOWER_OP:
			var t = _object(ev[1], "TOWER_OP")
			if t is Tower:
				if int(ev[2]) == Op.FINISH:
					t.finish_now()
				else:
					t.demolish()
					game.towers.erase(t)
					t.queue_free()
					ng.unbind(int(ev[1]))
		Ev.BUNKER_OP:
			var bk = _object(ev[1], "BUNKER_OP")
			if bk != null and bk.has_method("demolish") and bk.get("stage") != null:
				if int(ev[2]) == Op.FINISH:
					bk.finish_now()
				else:
					bk.demolish()
					game.bunkers.erase(bk)
					bk.queue_free()
					ng.unbind(int(ev[1]))
		Ev.PIT_OP:
			var p = _object(ev[1], "PIT_OP")
			if p is TankPit:
				match int(ev[2]):
					Op.FINISH:
						p.finish_now()
					Op.DEMOLISH:
						p.demolish()
						ng.unbind(int(ev[1]))
					Op.STRIP:
						p.strip_net()
					Op.TEAR:
						p.tear_net(int(ev[3]))
					Op.RENET:
						p.renet()
					Op.SHUT:
						p.shut_net(int(ev[3]) != 0)
		Ev.WALL:
			if game.walls != null and not game.walls.raise_wall(ev[1], int(ev[2])):
				_err("wall on %s refused here" % str(ev[1]))
		Ev.WALL_OFF:
			if game.walls != null:
				game.walls.demolish(ev[1])
		Ev.WALL_HIT:
			_wall_hit(ev[1], int(ev[2]))
		Ev.TOWER_HIT:
			_tower_hit(ev[1], float(ev[2]))
		Ev.BUNKER_HIT:
			_bunker_hit(ev[1], float(ev[2]))
		Ev.ROOF_HIT:
			RoofStrike.net_hit(game, int(ev[1]), ev[2], ev[3])
		Ev.BRIDGE_HIT:
			_bridge_hit(int(ev[1]), ev[2], ev[3] if ev.size() > 3 else Vector3.INF)
		Ev.BLOCK_HIT:
			_block_hit(int(ev[1]), ev[2], ev[3])
		Ev.BLOCK_FALL:
			_block_fall(int(ev[1]), int(ev[2]), int(ev[3]))
		Ev.CROSSINGS:


			if sn != null and sn.has_method("on_crossings_changed"):
				sn.on_crossings_changed()
		Ev.TANK_BRIDGE:


			if sn != null and sn.has_method("lay_tank_bridge"):
				sn.lay_tank_bridge(ev[1], ev[2], int(ev[3]), int(ev[4]))
			else:
				TankBridge.place(game, ev[1], ev[2], int(ev[3]), int(ev[4]))
		Ev.COLLAPSE:
			_collapse(int(ev[1]))
		Ev.FORT_PROG, Ev.FORT_DONE:
			var fo = _object(ev[1], "FORT")
			if fo is Fortification:
				fo.apply_progress(1.0 if code == Ev.FORT_DONE else minf(float(ev[2]), 0.999))
		Ev.BAGS_PROG, Ev.BAGS_DONE:
			var s = _object(ev[1], "BAGS")
			if s is Sandbags:
				s.set_progress(1.0 if code == Ev.BAGS_DONE else minf(float(ev[2]), 0.999))
		Ev.BAGS_OFF:
			var s = _object(ev[1], "BAGS_OFF")
			if s is Sandbags:
				s.remove(bool(ev[2]))
			ng.unbind(int(ev[1]))
		Ev.FORT_OFF:
			var fo = _object(ev[1], "FORT_OFF")
			if fo is Fortification:
				game.forts.erase(fo)
				fo.remove(bool(ev[2]))
			ng.unbind(int(ev[1]))
		Ev.FOB_STATE:
			var f = ng.obj(int(ev[1]))
			if f is Fob and f.outpost != null:
				var pst: Array = ev[2]
				f.ammo = float(pst[0])
				f.hp = float(pst[1])
				f.halted = (int(pst[2]) & 2) != 0
				f.builders = int(pst[3])
				if pst.size() >= 5:
					f.force = int(pst[4])
				f._refresh_readout()
			elif f is Fob:
				var st: Array = ev[2]
				f.ammo = float(st[0])
				f.capture_team = int(st[1])
				f.capture_t = float(st[2])
				f.hp = float(st[3])
				if st.size() >= 7:
					f.defenders = int(st[4])
					f.contested = (int(st[5]) & 1) != 0
					f.halted = (int(st[5]) & 2) != 0
					f.builders = int(st[6])
				if st.size() >= 8:
					f.ammo_train_t = float(st[7])
				if st.size() >= 10 and game.supply != null:
					game.supply.net_set_lorries(f, int(st[8]), int(st[9]) != 0)
				if st.size() >= 11:
					f.digger_train_t = float(st[10])
				if st.size() >= 12:
					f.force = int(st[11])
				f._refresh_readout()
				f._refresh_capture_label()
		Ev.FAC_STATE:
			var fac = ng.obj(int(ev[1]))
			if fac is Facility:
				var st: Array = ev[2]
				fac.hp = float(st[0])
				fac.queue.assign(st[1])
				fac.auto = bool(st[2])
				fac.rally = st[3]
				fac._cycle_t = float(st[4])
				fac._clock_on = (int(st[5]) & 1) != 0
				fac._door_want = (int(st[5]) & 2) != 0
				if st.size() >= 7:
					fac.builders = int(st[6])
				if st.size() >= 9:
					fac.net_medics = int(st[7])
					fac.net_patients = int(st[8])
				if st.size() >= 10 and fac.silo != null and st[9] is Array and (st[9] as Array).size() == 3:
					fac.silo.net_state(int(st[9][0]), float(st[9][1]), int(st[9][2]) != 0)
				if st.size() >= 11:
					fac.force = int(st[10])
		Ev.MAP_IDS:
			var ids: PackedInt32Array = ev[1]
			var k: = 0
			for nest in game.nests:
				if k < ids.size() and is_instance_valid(nest) and nest.has_meta(&"net_map"):
					ng.bind(ids[k], nest)
					k += 1
			if k != ids.size():
				_err("the front has %d guns here and %d on the host" % [k, ids.size()])
	if not _expect.is_empty():
		_err("event %d made %d fewer things here than on the host" % [code, _expect.size()])
		_expect.clear()


func _err(what: String) -> void :
	errors += 1
	if errors <= 20:
		push_warning("[networks] %s" % what)


func _object(id, what: String):
	var o = ng.obj(int(id))
	if o == null:
		_err("%s for id %d, which is not here" % [what, int(id)])
	return o


func _apply_surf(kind: int, c: Vector2i, on: bool, v) -> void :
	var tr = game.trench
	if tr == null:
		return
	match kind:
		SURF_WIRE:
			if on:
				tr.wire[c] = true
			else:
				tr.wire.erase(c)
			_redraw |= 2
		SURF_MINE:
			if on:
				var val: Array = v
				tr.mines[c] = {"team": int(val[0]), "spotted": bool(val[1])}
			else:
				tr.mines.erase(c)
			_redraw |= 4
		SURF_NET:
			if on:
				tr.netting[c] = true
				tr.net_torn.erase(c)
				if v is int:
					tr.net_team[c] = int(v)
			else:
				tr.netting.erase(c)


			_redraw |= 8
			_net_keys.append(c)
			_net_tick = true
		SURF_TORN:
			if on:
				tr.net_torn[c] = true
				if v is int:
					tr.net_team[c] = int(v)
			else:
				tr.net_torn.erase(c)
			_redraw |= 8
			_net_keys.append(c)
			_net_tick = true




func _put_fob(ev: Array) -> void :
	var sn = game.supply
	var tr = game.trench
	if sn == null:
		_err("FOB with no supply net")
		return
	var f: = Fob.new()
	f.name = "FOB%d" % sn.fobs.size()

	var flags: int = int(ev[5]) if ev.size() > 5 else 0
	f.post = (flags & 2) != 0

	if (flags & 4) != 0 and ev.size() > 6 and ev[6] is Vector2:
		f.facing = ev[6]
	sn.add_child(f)
	if f.post:
		sn.posts.append(f)
	else:
		var to = ng.obj(int(ev[3])) if int(ev[3]) != 0 else null
		sn.links[f.get_instance_id()] = {"to": to, "roads": []}
		sn.fobs.append(f)
	if tr != null:
		tr.net_cells = (ev[4] as Array).duplicate()


	var at: Vector3 = ev[1]
	FobHouse.forget_at(game, at)
	var hs = FobHouse.site_of(game, at)
	if hs != null:
		f.house_b = hs
		at = Vector3(hs.rect.get_center().x, 0.0, hs.rect.get_center().y)

	f.og = (flags & 1) != 0
	f.setup(game, sn, int(ev[2]), at)
	if tr != null:
		tr.net_cells = null




func _put_cfob(ev: Array) -> void :
	var sn = game.supply
	var tr = game.trench
	var c = game.campaign
	if sn == null or c == null:
		_err("CFOB with no supply net or no campaign")
		return
	var to = ng.obj(int(ev[5])) if ev.size() > 5 and int(ev[5]) != 0 else null
	if tr != null and ev.size() > 6:
		tr.net_cells = (ev[6] as Array).duplicate()
	CampaignLiveFobs.make_live(c, int(ev[1]), int(ev[2]), ev[3], bool(ev[4]), to)
	if tr != null:
		tr.net_cells = null


func _put_facility(ev: Array) -> void :
	var sn = game.supply
	var tr = game.trench
	if sn == null:
		_err("FAC with no supply net")
		return
	var kind: = int(ev[3])
	var f: = Facility.new()
	f.name = "%s%d" % [Facility.KIND_NAME[kind], sn.facilities.size()]
	sn.add_child(f)
	var host = ng.obj(int(ev[4])) if int(ev[4]) != 0 else null
	f.host = host as Fob
	if tr != null:
		tr.net_cells = (ev[5] as Array).duplicate()
	f.setup(game, sn, int(ev[2]), kind, ev[1])
	if tr != null:
		tr.net_cells = null
	sn.facilities.append(f)


func _put_tower(ev: Array) -> void :
	var tr = game.trench
	var t: = Tower.new()
	t.name = "Tower"
	game.add_child(t)
	if tr != null:
		tr.net_cells = (ev[3] as Array).duplicate()
	t.setup(game, int(ev[2]), ev[1])
	if tr != null:
		tr.net_cells = null
	game.towers.append(t)




func _put_bunker(ev: Array) -> void :
	var tr = game.trench
	var f: Dictionary = BUNKER_SCRIPT.unpack(ev[1] as Array)
	if not bool(f.get("ok", false)):
		_err("a bunker whose fit did not unpack")
		return
	var b = BUNKER_SCRIPT.new()
	b.name = "Bunker"
	game.add_child(b)
	if tr != null:
		tr.net_cells = (ev[3] as Array).duplicate()
	b.setup(game, int(ev[2]), f)
	if tr != null:
		tr.net_cells = null
	game.bunkers.append(b)






func _put_pit(ev: Array) -> void :
	var tr = game.trench
	var p: = TankPit.new()
	p.name = "TankPit"
	game.add_child(p)
	if tr != null:
		tr.net_cells = (ev[5] as Array).duplicate()
	p.setup(game, int(ev[2]), ev[1], float(ev[3]), int(ev[4]))
	if tr != null:
		tr.net_cells = null
	game.pits.append(p)
	game.set("_pit_reach_dirty", true)



func _wall_hit(c: Vector2i, hits: int) -> void :
	var wn = game.walls
	if wn == null or not wn.segs.has(c):
		_err("a hit on wall %s, which is not here" % str(c))
		return
	var s: Dictionary = wn.segs[c]
	s.hits = hits
	if hits >= WallNet.HITS:
		wn._crumble(c)
	else:
		wn._rebuild(c)
	wn._dirty = true
	var mid: Vector3 = wn._centre(c)
	_derive(Rect2(mid.x - WallNet.CELL * 1.5, mid.z - WallNet.CELL * 1.5, 
		WallNet.CELL * 3.0, WallNet.CELL * 3.0))







func _block_hit(i: int, ids, roofs) -> void :
	var blk = _block_at(i)
	if blk == null:
		_err("BLOCK_HIT on block %d, which is not here" % i)
		return
	blk.damage.last_dirty = PackedInt32Array()
	blk.damage.last_opened = []
	blk.damage.kill(PackedInt32Array(ids))
	for s in roofs:
		blk.damage.cave_roof(int(s))
	if not blk.damage.last_dirty.is_empty() and game.has_method("_after_geometry_change"):
		game._after_geometry_change(blk.damage.last_dirty, blk.damage.last_opened)



func _block_fall(i: int, s: int, k0: int) -> void :
	var blk = _block_at(i)
	if blk == null:
		_err("BLOCK_FALL on block %d, which is not here" % i)
		return
	blk.damage.fall_now(s, k0)


func _block_at(i: int):
	var a = game.arena
	if a == null or a.get("blocks") == null or i < 0 or i >= a.blocks.size():
		return null
	return a.blocks[i] if is_instance_valid(a.blocks[i]) else null


func _bridge_hit(i: int, pack, at = Vector3.INF) -> void :
	var a = game.arena
	if a == null or i < 0 or i >= a.bridges.size() or not is_instance_valid(a.bridges[i]):
		_err("a hit on crossing %d, which is not here" % i)
		return
	var b: Bridge = a.bridges[i]
	b.apply_state(pack as PackedByteArray, at if at is Vector3 else Vector3.INF, silent)
	var lo: = b.origin + b.ax * ( - b.half_len - 2.0)
	var hi: = b.origin + b.ax * (b.half_len + 2.0)
	var r: = Rect2(Vector2(minf(lo.x, hi.x), minf(lo.z, hi.z)), Vector2.ZERO)
	r = r.expand(Vector2(maxf(lo.x, hi.x), maxf(lo.z, hi.z)))
	_derive(r.grow(b.deck_w))




func _tower_hit(id, hp: float) -> void :
	var t = _object(id, "TOWER_HIT")
	if not (t is Tower):
		return
	var before: int = t.stage
	t.hp = hp
	t._advance_stage()
	if t.fallen:
		_derive(t.rect.grow(TrenchNet.CELL))
	elif t.stage != before and game.has_method("spawn_dust"):
		game.spawn_dust(t.global_position + Vector3.UP * (t.upper_y * 0.5), 
			Vector3.ZERO, 6, 1.4, 1.2)





func _bunker_hit(id, hp: float) -> void :
	var b = _object(id, "BUNKER_HIT")
	if b == null or b.get("stage") == null or not b.has_method("_advance_stage"):
		return
	b.hp = hp
	b.hits = int(b.hits) + 1
	b._advance_stage()




func _collapse(i: int) -> void :
	if i < 0 or i >= game.arena.buildings.size():
		_err("COLLAPSE of building %d, which is not here" % i)
		return
	var sh = null
	for k in range(game._failing.size() - 1, -1, -1):
		if int(game._failing[k].i) == i:
			sh = game._failing[k].sh
			game._failing.remove_at(k)
	var fr = game.arena.frames[i] if i < game.arena.frames.size() else null
	if fr != null:
		fr.state = BuildingFrame.State.FALLEN
		fr.warn_t = 0.0
	game._collapse_building(i, sh)






func _on_a_map() -> bool:
	return game != null and game.arena != null and game.cfg != null\
	and not game.cfg.backdrop and not game._menu_backdrop





func summary() -> String:
	if game == null or game.arena == null:
		return ""
	var v: = PackedInt32Array()
	var sn = game.supply
	for team in maxi(int(game.cfg.teams), 2):
		var nf: = 0
		var bf: = 0
		var nc: = 0
		var bc: = 0
		if sn != null:
			for f in sn.fobs:
				if is_instance_valid(f) and f.team == team:
					nf += 1
					bf += 1 if f.built else 0
			for fac in sn.facilities:
				if is_instance_valid(fac) and fac.team == team:
					nc += 1
					bc += 1 if fac.built else 0
		v.append_array([nf, bf, nc, bc])
	var nt: = 0
	var bt: = 0
	var ft: = 0
	for t in game.towers:
		if is_instance_valid(t):
			nt += 1
			bt += 1 if t.built else 0
			ft += 1 if t.fallen else 0
	var np: = 0
	var bp: = 0
	for p in game.pits:
		if is_instance_valid(p):
			np += 1
			bp += 1 if p.built else 0
	var nn: = 0
	for n in game.nests:
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			nn += 1
	var nfo: = 0
	var dfo: = 0
	for fo in game.forts:
		if is_instance_valid(fo):
			nfo += 1
			dfo += 1 if fo._done else 0
	v.append_array([nt, bt, ft, np, bp, nn, nfo, dfo])
	var walls: = 0
	var hits: = 0
	if game.walls != null:
		walls = game.walls.segs.size()
		for c in game.walls.segs:
			hits += int(game.walls.segs[c].hits)
	v.append_array([walls, hits])
	var tr = game.trench
	if tr != null:
		var dug: = 0
		for id in tr.strokes:
			dug += (tr.strokes[id] as TrenchNet.Stroke).dug_count()
		v.append_array([tr.cells.size(), tr.works.size(), tr.strokes.size(), dug, 
			tr.wire.size(), tr.mines.size(), tr.netting.size(), tr.traps.size(), 
			tr.net_torn.size()])
	var nb: = 0
	for s in _bags:
		if is_instance_valid(s) and not s.is_queued_for_deletion():
			nb += 1
	v.append(nb)
	var fallen: = 0
	for b in game.arena.buildings:
		if b != null and b.fallen:
			fallen += 1
	v.append(fallen)




	for team in maxi(int(game.cfg.teams), 2):
		var vol: = 0
		var sec: = 0
		if sn != null:
			for f in sn.fobs:
				if is_instance_valid(f) and f.team == team and f.built:
					vol += (f.get("_boxes") as Array).size()
					sec += (f.get("_sections") as Dictionary).size()
		v.append_array([vol, sec])




	for team in maxi(int(game.cfg.teams), 2):
		var live: = 0
		var gate: = 0
		if sn != null:
			for f in sn.fobs:
				if is_instance_valid(f) and f.team == team and f.built:
					live += 1 if sn.is_live(f) else 0
					var to = (sn.links.get(f.get_instance_id(), {}) as Dictionary).get("to")
					gate += 1 if typeof(to) == TYPE_NIL else 0
		v.append_array([live, gate])
	v.append(sn.relinked if sn != null else 0)



	var nbr: = 0
	var laid: = 0
	var lanes: = 0
	for b in game.arena.bridges:
		if not is_instance_valid(b):
			continue
		nbr += 1
		laid += 1 if b is TankBridge else 0
		lanes += 1 if RiverRoads.lorry_ok(b) else 0
	v.append_array([nbr, laid, lanes])



	var nl: = 0
	var ll: = 0
	var lb: = 0
	var lid: = 0
	if tr != null:
		for id in tr.lines:
			var L = tr.lines[id]
			nl += 1
			ll += int(L.laid_count())
			for k in L.data.get("boxes", {}):
				for bid in L.data.boxes[k]:
					if int(bid) >= 0 and int(bid) < game.arena.boxes.size()\
					and not game.arena.boxes[int(bid)].get("dead", false):
						lb += 1



						lid = (lid + int(bid) * 7919) % 1000003
	v.append_array([nl, ll, lb, lid])




	v.append(tr.runs.verts if tr != null and tr.runs != null else 0)


	var pn: = 0
	for p in game.pits:
		if is_instance_valid(p) and p.built:
			pn = (pn * 31 + int(p.torn_mask()) + 2) % 1000003
	v.append(pn)


	var rn: = 0
	var rt: = 0
	if tr != null:
		for c in tr.netting:
			rn += 1 if TrenchNet.is_line_key(c) else 0
		for c in tr.net_torn:
			rt += 1 if TrenchNet.is_line_key(c) else 0
	var nlh = tr.net_lines() if tr != null and tr.has_method("net_lines") else null
	v.append_array([rn, rt, int(nlh.bar_cells) if nlh != null else 0])




	var nbk: = 0
	var bbk: = 0
	var fbk: = 0
	var hbk: = 0
	var ibk: = 0
	for b in game.get("bunkers") if game.get("bunkers") != null else []:
		if not is_instance_valid(b):
			continue
		nbk += 1
		bbk += 1 if b.built else 0
		fbk += 1 if b.fallen else 0
		hbk += roundi(maxf(float(b.hp), 0.0) * 10.0)
		for bid in b.box_ids():
			if int(bid) >= 0 and int(bid) < game.arena.boxes.size()\
			and not game.arena.boxes[int(bid)].get("dead", false):
				ibk = (ibk + int(bid) * 7919) % 1000003
	v.append_array([nbk, bbk, fbk, hbk, ibk])



	var nrf: = 0
	var hrf: = 0
	for b in game.arena.buildings:
		if b == null or b.fallen:
			continue
		for n in RoofStrike._pieces(b):
			var body = n.get_meta("roof_body")
			if not is_instance_valid(body):
				continue
			nrf += 1
			var o: Vector3 = (body as Node3D).global_position
			hrf = (hrf + roundi(o.x * 20.0) * 7919 + roundi(o.y * 20.0) * 104729
				+ roundi(o.z * 20.0) * 1299709) % 1000003
	v.append_array([nrf, hrf])

	var hdr: = 0
	if sn != null:
		for f in sn.fobs:
			if is_instance_valid(f) and f.built:
				hdr = (hdr + (1 + int(SupplyNet.FOB_DOORS.side(f))) * absi(roundi(f.global_position.x * 10.0) * 7919
					+ roundi(f.global_position.z * 10.0) * 104729)) % 1000003
	v.append_array([hdr])
	return ",".join(Array(v).map( func(x): return str(x)))


const SUMMARY_NAMES: = ["fobs0", "built0", "sheds0", "sbuilt0", "fobs1", "built1", 
	"sheds1", "sbuilt1", "towers", "tbuilt", "tfallen", "pits", "pbuilt", "nests", 
	"forts", "fdone", "walls", "whits", "cells", "staked", "strokes", "sdug", "wire", 
	"mines", "nets", "traps", "torn", "bags", "houses_down", "bvol0", "bsec0", "bvol1", "bsec1", 
	"live0", "gate0", "live1", "gate1", "mended", "crossings", "laid", "lanes", 
	"lines", "llaid", "ltrapboxes", "ltrapids", "runs_verts", "pitnets", "rnets", "rtorn", 
	"rbar", "bunkers", "bbuilt", "bfallen", "bhp", "bboxes", "roofs", "roofhash", "doors"]


static func summary_words(s: String) -> String:
	var v: = s.split(",")
	var out: = PackedStringArray()
	for i in v.size():
		out.append("%s=%s" % [SUMMARY_NAMES[i] if i < SUMMARY_NAMES.size() else "?", v[i]])
	return " ".join(out)



func _pit_join_verdict(last: Dictionary) -> int:
	var fails: = 0
	var jp = last.get("cmd_pit", [])
	if not (jp is Array) or (jp as Array).size() < 6:
		print("[nettest] FAIL  the joiner placed a tank pit: %s" % str(last.get("cmd_pit_why", "no report")))
		return 1
	var p: = _pj_pit
	var live: = p != null and is_instance_valid(p)
	var hy: float = TankPit.yaw_of(p.axis()) if live else INF
	var at: = Vector3(float(jp[0]), 0.0, float(jp[1]))
	var cost: = RtsSettings.cost(CommandLayer.Tool.TANKPIT)
	var ok1: = live and p.global_position.distance_to(at) < 0.5\
	and absf(angle_difference(hy, float(jp[2]))) < 0.05\
	and absf(angle_difference(hy, float(jp[3]))) > 1.0\
	and p.mbt == int(jp[5]) and absf(_pj_paid - cost) < 1.0
	print("[nettest] %s  the joiner's tank pit, placed with a drag: at (%.1f, %.1f), facing host %.0f deg / its ghost %.0f deg (unturned it would face %.0f), dug for the %s (its ghost's %s), paid %.0f of %.0f" % [
		"PASS" if ok1 else "FAIL", at.x, at.z, 
		rad_to_deg(hy) if live else -999.0, rad_to_deg(float(jp[2])), rad_to_deg(float(jp[3])), 
		Vehicle.KIND_NAME[p.mbt] if live else "?", Vehicle.KIND_NAME[int(jp[5])], _pj_paid, cost])
	fails += 0 if ok1 else 1
	var ncost: = RtsSettings.cost(CommandLayer.Tool.NETTING)
	var hw: = summary().split(",")
	var jw: = str(last.get("w_sum", "")).split(",")
	var ipn: = SUMMARY_NAMES.find("pitnets")
	var hv: = hw[ipn] if ipn >= 0 and hw.size() > ipn else "?"
	var jv: = jw[ipn] if ipn >= 0 and jw.size() > ipn else "?"
	var ok2: = bool(jp[4]) and _pj_stage >= 4 and live and not p.needs_net()\
	and absf(_pj_charged - ncost) < 2.0 and hv != "?" and hv == jv
	print("[nettest] %s  the joiner's NETTING click on its pit's torn net: click sent %s, the net back up on the host %s, charged %.1f of %.0f, pitnets host %s joiner %s" % [
		"PASS" if ok2 else "FAIL", "yes" if bool(jp[4]) else "NO", 
		"yes" if live and not p.needs_net() else "NO", _pj_charged, ncost, hv, jv])
	fails += 0 if ok2 else 1
	return fails



func _pit_join_tick(delta: float) -> void :
	var host_team: int = int(game.command.team) if game.command != null else 0
	var jt: int = (1 - host_team) if bool(game.cfg.versus) else host_team
	if _pj_stage == 0:
		_pj_stage = 1
		_pj_before = game.pits.duplicate()
		if game.supply != null:
			game.supply.credit(jt, 3000.0)
		print("[nettest] host: side %d credited for the joiner's tank pit and its net" % jt)
		return
	if _pj_stage == 1:
		for t in game.pits:
			if is_instance_valid(t) and t.team == jt and not _pj_before.has(t):
				_pj_pit = t
				break
		if _pj_pit == null:
			return
		_pj_stage = 2
		_pj_t = 0.0
		_pj_paid = float(_pj_pit.get_meta("paid", -1.0))
		_pj_pit.finish_now()
		print("[nettest] host: the joiner's tank pit staked at %v facing %v for side %d, paid %.0f; finished as its working party would"
			%[_pj_pit.global_position.snapped(Vector3.ONE * 0.1), _pj_pit.axis().snapped(Vector3.ONE * 0.01), 
				jt, _pj_paid])
		return
	if _pj_pit == null or not is_instance_valid(_pj_pit):
		return
	_pj_t += delta
	if _pj_stage == 2 and _pj_t > 3.0 and _pj_pit.built:
		_pj_stage = 3
		var torn: bool = _pj_pit.tear_net(1)
		if game.supply != null:
			_pj_bal = game.supply.balance(jt)
		print("[nettest] host: a drone's strike tore section 1 of the net over the joiner's pit: %s"
			%("torn" if torn else "REFUSED"))
		return
	if _pj_stage == 3:
		if _pj_pit.needs_net():
			if game.supply != null:
				_pj_bal = game.supply.balance(jt)
			return
		_pj_stage = 4
		if game.supply != null:
			_pj_charged = _pj_bal - game.supply.balance(jt)
		print("[nettest] host: the joiner's NETTING click put the net back up; side %d's purse %.0f -> %.0f"
			%[jt, _pj_bal, game.supply.balance(jt) if game.supply != null else -1.0])



func _nets_stage_tick(delta: float) -> void :
	var tr = game.trench
	var team: int = int(game.command.team) if game.command != null else 0
	if _nets_stage == 0:
		_nets_stage = 1
		_nets_t = 0.0
		var at: = Vector3.ZERO
		if not game.arena.spawns.is_empty():
			at = game.arena.spawns[clampi(team, 0, game.arena.spawns.size() - 1)]
		var fr: = TrenchBrush.enemy_front(game.arena, team)
		at += Vector3(fr.x, 0.0, fr.y) * 22.0
		_nets_cells = _nets_row(tr, at)
		for c in _nets_cells:
			tr.place(c)
		tr.rebuild()
		print("[nettest] host: dug %d lattice bays for the nets at %v" % [_nets_cells.size(), 
			at.snapped(Vector3.ONE)])
		return
	_nets_t += delta
	if _nets_cells.size() < 5:
		return
	if _nets_stage == 1 and _nets_t > 3.0:
		_nets_stage = 2
		var n: = 0
		for i in range(1, _nets_cells.size()):
			n += 1 if tr.place_netting(_nets_cells[i], team) else 0
		print("[nettest] host: netted %d bays" % n)
	elif _nets_stage == 2 and _nets_t > 7.0:
		_nets_stage = 3
		var ok: bool = tr.strip_net(_nets_cells[2])


		game.on_explosion(tr.centre_of(_nets_cells[2]) + Vector3.UP * 1.0, team, 
			Vector3.UP, 0.9, ExplosionFX.Kind.GRENADE)
		print("[nettest] host: a drone's strike tore the net over %s: %s; the blast in the net took %d slot(s), shared %d" % [
			str(_nets_cells[2]), "torn" if ok else "REFUSED", CAMO_NET.claims, CAMO_NET.shared])



func _netlines_tick(delta: float) -> void :
	var tr = game.trench
	var cmd = game.command
	var team: int = int(cmd.team)
	_nl_t += delta
	if _nl_stage == 0:
		_nl_stage = 1
		_nl_t = 0.0
		var a: int = NET_LINE.stage_trench(game, team, 44.0)
		if a != 0:
			_nl_ids.append(a)
		var b: = 0

		if bool(game.cfg.versus):
			b = NET_LINE.stage_trench(game, 1 - team, 44.0)
		print("[nettest] host: dug a fire trench for side %d (%s)%s" % [team, "yes" if a != 0 else "NO", 
			(" and for side %d (%s)" % [1 - team, "yes" if b != 0 else "NO"]) if bool(game.cfg.versus) else ""])
		return
	if _nl_stage == 1 and _nl_t > 2.0:
		_nl_stage = 2
		if _nl_ids.is_empty():
			return
		var st = tr.strokes.get(int(_nl_ids[0]))
		if st == null:
			return
		if game.supply != null:
			game.supply.credit(team, 1000.0)
		NET_LINE.draw_with(cmd, NET_LINE.stroke_raw(st, 0.15, 0.85))
		var n: = 0
		for c in tr.works:
			if TrenchNet.is_line_key(c) and String(tr.job_at(c)) == TrenchNet.JOB_NET:
				n += 1
		print("[nettest] host: drew a net along it: %d section(s) staked" % n)
	elif _nl_stage == 2 and _nl_t > 14.0 and _nl_crew:




		_nl_stage = 21
		_nl_crew_t = _nl_t
		var L = _nl_line(team)
		var mf: = _nl_mid(L) if L != null else {}
		if mf.is_empty():
			print("[nettest] host: no net of side %d for a crew" % team)
			return
		var lord: Array = tr.line_order(int(L.id))
		var out: Vector3 = (mf.side as Vector3) * - float(L.data.get("front", 1.0))
		var at: Vector3 = (mf.p as Vector3) + out * (float(mf.hw) + 3.0)
		var sq = game._spawn_squad(team, game.squads.size(), at + Vector3.UP * 1.5, 
			[SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
				SoldierClass.Kind.RIFLEMAN])
		var n: = 0
		if sq != null and lord[0] != Vector3.INF:
			for e in sq.members:
				e.order_build_at(lord[0], float(lord[1]))
				n += 1
		print("[nettest] host: %d men of side %d ordered onto its net (%d section(s) staked)" % [n, team, 
			_nl_staked(team)])
	elif _nl_stage == 21:
		var left: = _nl_staked(team)
		if left == 0 or _nl_t > _nl_crew_t + 100.0:
			_nl_crewed = 0
			for c in tr.netting:
				var L = tr.line_of(c)
				if L != null and L.job == TrenchNet.JOB_NET and int(L.team) == team:
					_nl_crewed += 1
			print("[nettest] host: the crew laid %d net section(s) by hand in %.0f s, %d left staked" % [
				_nl_crewed, _nl_t - _nl_crew_t, left])
			_nl_stage = 3

			_nl_t = 14.0
	elif _nl_stage == 2 and _nl_t > 14.0:
		_nl_stage = 3
		var keys: Array = []
		for c in tr.works:
			if TrenchNet.is_line_key(c) and String(tr.job_at(c)) == TrenchNet.JOB_NET:
				tr.works[c].done = 1.0
				keys.append(c)
		if not keys.is_empty():
			if NetWorks.outer(game):
				NetWorks.root(game, tr.finish_works.bind(keys), [NetWorks.Ev.DONE, keys])
			else:
				tr.finish_works(keys)
		print("[nettest] host: %d net section(s) finished through the works' root" % keys.size())
	elif _nl_stage == 3 and _nl_t > 17.0:
		_nl_stage = 4

		var L = _nl_line(team)
		if L == null:
			print("[nettest] host: no net of side %d to walk across" % team)
			return
		var mf: = _nl_mid(L)
		if mf.is_empty():
			return
		var out: Vector3 = (mf.side as Vector3) * float(L.data.get("front", 1.0))
		var beside: Vector3 = (mf.p as Vector3) + out * (float(mf.hw) + 2.0)
		var across: Vector3 = (mf.p as Vector3) - out * (float(mf.hw) + 3.0)
		var sq = game._spawn_squad(team, game.squads.size(), beside + Vector3.UP * 1.5, 
			[SoldierClass.Kind.RIFLEMAN])
		if sq != null and not sq.members.is_empty():
			_nl_man = sq.members[0].body
			_nl_man.global_position = beside
			_nl_man.brain.suspended = true
			_nl_dest = Vector3(across.x, 0.0, across.z)
			_nl_bars0 = Soldier.net_bars
			_nl_man.brain._path_goal = _nl_dest
			_nl_man.brain._force_repath = true
			_nl_man.brain._path_to_inner(_nl_dest, Soldier.RUN_SPEED)
			print("[nettest] host: a man of side %d sent across its net (%d waypoints)" % [team, _nl_man.path.size()])
	elif _nl_stage == 4:
		if is_instance_valid(_nl_man) and not _nl_man.dead:
			var now: int = _nl_man.trench_traverse
			if now != _nl_was and now != Soldier.TrenchTraverse.NONE:
				_nl_lips.append(_nl_man.trench_traverse_crest)
			_nl_was = now
			var p: Vector3 = _nl_man.global_position
			if Vector2(p.x - _nl_dest.x, p.z - _nl_dest.z).length() < 1.3 and p.y > -0.5:
				_nl_arrived = true
		if _nl_arrived or _nl_t > 50.0:
			_nl_stage = 5
			var under: = 0
			for c: Vector3 in _nl_lips:
				under += 1 if tr.net_barred(c, 0.35) else 0
			print("[nettest] host: the man %s, over %d lip(s), %d under the cloth, %d refused" % [
				"got across" if _nl_arrived else "DID NOT get across", _nl_lips.size(), under, 
				Soldier.net_bars - _nl_bars0])
			_nl_under = under

			var L = _nl_line(team)
			var mf: = _nl_mid(L) if L != null else {}
			if mf.is_empty():
				return
			var floor_p: Vector3 = (mf.p as Vector3) + Vector3(0.0, - TrenchNet.DEPTH + 0.05, 0.0)
			var sq2 = game._spawn_squad(team, game.squads.size(), floor_p + Vector3.UP * 1.5, 
				[SoldierClass.Kind.RIFLEMAN])
			if sq2 == null or sq2.members.is_empty():
				return
			var man = sq2.members[0].body
			man.global_position = floor_p
			var fr: = TrenchBrush.enemy_front(game.arena, team)
			var d: = FPVDrone.new()
			d.name = "NetLinesDrone"
			game.add_child(d)
			var from: = floor_p + Vector3(fr.x, 0.0, fr.y) * 60.0 + Vector3.UP * 10.0
			from.y = maxf(from.y, 10.0)



			var was_shoot: = FPVDrone.shoot_on
			FPVDrone.shoot_on = false


			var was_jam: = DroneJammer.enabled
			DroneJammer.enabled = false
			d.launch(game, null, 1 - team, from, Vector3(floor_p.x, 0.0, floor_p.z), 
				FPVDrone.COMMIT * 2.0, man)
			game.register_drone(d)
			d.finished.connect( func(x: FPVDrone) -> void :
				_nl_how = x.ended_by
				FPVDrone.shoot_on = was_shoot
				DroneJammer.enabled = was_jam
				print("[nettest] host: the drone sent at the man under the net ended by %s" % x.ended_by))
			print("[nettest] host: a drone sent at a man of side %d under the net" % team)
	elif _nl_stage == 5 and _nl_how != "":



		_nl_stage = 6
		_nl_bomb_t = _nl_t
		var L = _nl_line(team)
		if L == null:
			return
		var secs: PackedFloat32Array = L.data.get("secs", PackedFloat32Array())
		for k in L.spans.size():
			var key: = TrenchNet.line_key(L.id, k)
			if not tr.netting.has(key) or k + 1 >= secs.size():
				continue
			var fr = CAMO_NET.Frame.new(L.data.spine, L.data.hw, L.data.sarc, Vector3.UP)
			var f: Dictionary = fr.at((secs[k] + secs[k + 1]) * 0.5)
			var at: Vector3 = (f.p as Vector3) + Vector3(0.0, - TrenchNet.DEPTH + 0.1, 0.0)
			_nl_bomb_key = key
			_nl_bomb_tears0 = int(tr.blast_tears)
			game.on_explosion(at, 1 - team, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
			print("[nettest] host: a mortar bomb on the floor under net section %s" % str(key))
			break
	elif _nl_stage == 6 and _nl_t > _nl_bomb_t + 0.5:
		_nl_stage = 7
		_nl_bomb = int(tr.blast_tears) - _nl_bomb_tears0
		print("[nettest] host: the bomb tore %d section(s), its own %s" % [_nl_bomb, 
			"torn" if tr.net_torn.has(_nl_bomb_key) else "NOT torn"])
	elif _nl_stage == 7 and _nl_t > _nl_bomb_t + 2.0:
		_nl_stage = 8
		var L = _nl_line(team)
		if L == null:
			return
		var secs: PackedFloat32Array = L.data.get("secs", PackedFloat32Array())
		for k in range(L.spans.size() - 1, -1, -1):
			var key: = TrenchNet.line_key(L.id, k)
			if not tr.netting.has(key) or k + 1 >= secs.size():
				continue
			var fr = CAMO_NET.Frame.new(L.data.spine, L.data.hw, L.data.sarc, Vector3.UP)
			var f: Dictionary = fr.at((secs[k] + secs[k + 1]) * 0.5)
			var p: Vector3 = f.p
			_nl_nade_key = key
			_nl_nade_cloth = tr.nets().cloth_y(key, p)
			_nl_nade = Grenade.new()
			game.add_child(_nl_nade)
			_nl_nade.launch(game, null, 1 - team, p + Vector3(0.15, 3.5, 0.1), Vector3(0.0, -2.0, 0.0), 2.5)
			print("[nettest] host: a grenade dropped onto net section %s" % str(key))
			break
	elif _nl_stage == 8:
		if is_instance_valid(_nl_nade) and _nl_nade.live:
			if _nl_nade.on_net():
				_nl_nade_y = maxf(_nl_nade_y, _nl_nade.global_position.y)
		elif _nl_t > _nl_bomb_t + 6.0:
			_nl_stage = 9
			print("[nettest] host: the grenade lay in the cloth at %.2f m (the cloth %.2f) and burst; its section %s"
				%[_nl_nade_y, _nl_nade_cloth, "torn" if tr.net_torn.has(_nl_nade_key) else "NOT torn"])



func _bunker_tick(delta: float) -> void :
	var cmd = game.command
	var team: int = int(cmd.team)
	_bk_t += delta
	if _bk_stage == 0:
		_bk_stage = 1
		_bk_t = 0.0
		var a: int = NET_LINE.stage_trench(game, team, 26.0, 34.0)
		var b: = 0
		if bool(game.cfg.versus):
			b = NET_LINE.stage_trench(game, 1 - team, 26.0, 34.0)
		if game.supply != null:
			game.supply.credit(team, 1500.0)
			game.supply.credit(1 - team, 1500.0)
		print("[nettest] host: dug a fire trench for side %d (%s)%s" % [team, "yes" if a != 0 else "NO", 
			(" and for side %d (%s)" % [1 - team, "yes" if b != 0 else "NO"]) if bool(game.cfg.versus) else ""])
		return
	if _bk_stage == 1 and _bk_t > 3.0:
		_bk_stage = 2
		var at: = _bunker_spot(team)
		if at == Vector3.INF:
			print("[nettest] host: no stretch of its trench takes a bunker")
			return
		var n0: int = game.bunkers.size()
		var keep: = [cmd.tool, cmd.build_mode, cmd._brush_flip, cmd._erasing]
		cmd.tool = CommandLayer.Tool.BUNKER
		cmd.build_mode = true
		cmd._brush_flip = false
		cmd._erasing = false
		cmd.net_mouse = [at, game.trench.cell_of(at)]
		cmd._commit_area()
		cmd.net_mouse = null
		cmd.tool = keep[0]
		cmd.build_mode = keep[1]
		cmd._brush_flip = keep[2]
		cmd._erasing = keep[3]
		if game.bunkers.size() > n0:
			_bk_host = game.bunkers[game.bunkers.size() - 1]
		print("[nettest] host: a bunker put down through its own BUNKER card at (%.1f, %.1f): %s" % [at.x, at.z, 
			"staked" if _bk_host != null else "REFUSED"])
	elif _bk_stage == 2 and _bk_t > 16.0:
		_bk_stage = 3
		var k: = 0
		for b in game.bunkers:
			if is_instance_valid(b) and not b.built:
				b.finish_now()
				k += 1
		print("[nettest] host: %d bunker(s) finished through their root" % k)
	elif _bk_stage == 3 and _bk_t > 20.0:


		if _bk_t < _bk_next:
			return
		_bk_next = _bk_t + 1.5
		var target = null
		if _bk_host != null and is_instance_valid(_bk_host) and not _bk_host.fallen:
			target = _bk_host
		if target == null:
			for b in game.bunkers:
				if is_instance_valid(b) and b != _bk_host and b.built and not b.fallen and b.stage < 1:
					target = b
					break
		if target == null:
			_bk_stage = 4
			print("[nettest] host: the shelling is over (%d rounds)" % _bk_rounds)
			return
		target.hit_at = -999.0
		var c: Vector3 = target.roof_top() + Vector3.UP * Shell.STANDOFF
		game.on_explosion(c, 1 - int(target.team), Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
		_bk_rounds += 1




func _bunker_spot(team: int) -> Vector3:
	var tr = game.trench
	for id in tr.strokes:
		var st = tr.strokes[id]
		if int(st.team) != team or st.kind != FrontWorks.Kind.FIRE or st.dug_count() < st.spans.size():
			continue
		var total: float = st.arc[st.arc.size() - 1]
		var best: = Vector3.INF
		var bd: = INF
		var d: = 1.0
		while d < total - 1.0:
			var q: = TrenchBrush.point_at(st.line, st.arc, d, 0.0)
			var at: = Vector3(q.x, 0.0, q.y)
			var clear: = true
			for b in game.bunkers:
				if is_instance_valid(b) and (b.centre as Vector3).distance_to(at) < 9.0:
					clear = false
			if clear and bool(BUNKER_SCRIPT.fit(game, at, team).ok) and absf(d - total * 0.5) < bd:
				bd = absf(d - total * 0.5)
				best = at
			d += 0.5
		if best != Vector3.INF:
			return best
	return Vector3.INF



func _bunker_verdict(last: Dictionary) -> int:
	var fails: = 0
	var hs: = summary().split(",")
	var js: = str(last.get("w_sum", "")).split(",")
	var i0: = SUMMARY_NAMES.find("bunkers")
	var hv: = " ".join(hs.slice(i0, i0 + 5)) if i0 >= 0 and hs.size() >= i0 + 5 else "?"
	var jv: = " ".join(js.slice(i0, i0 + 5)) if i0 >= 0 and js.size() >= i0 + 5 else "?"
	var jb = last.get("cmd_bunker", [])
	var joined: = jb is Array and (jb as Array).size() >= 2
	var mine: = 0
	for b in game.bunkers:
		if is_instance_valid(b) and b != _bk_host:
			mine += 1
	var ok1: = _bk_host != null and joined and mine >= 1
	print("[nettest] %s  a bunker put down by each: the host's through its card %s, the joiner's through its layer %s (%s), %d bunker(s) of the joiner's on the host" % [
		"PASS" if ok1 else "FAIL", "yes" if _bk_host != null else "NO", "sent" if joined else "NOT SENT", 
		str(last.get("cmd_bunker_why", "")), mine])
	fails += 0 if ok1 else 1
	var down: bool = _bk_host != null and is_instance_valid(_bk_host) and _bk_host.fallen
	var ok2: = down and hv != "?" and hv == jv
	print("[nettest] %s  the bunkers the same on the joiner -- raised, shelled to rubble (%d rounds), their health and their boxes' ids: host [%s], joiner [%s]" % [
		"PASS" if ok2 else "FAIL", _bk_rounds, hv, jv])
	fails += 0 if ok2 else 1


	if joined and (jb as Array).size() >= 4:
		var want: = Vector2(float(jb[2]), float(jb[3]))
		var best: = -2.0
		for b in game.bunkers:
			if is_instance_valid(b) and b != _bk_host:
				var bf: Vector3 = b.front
				best = maxf(best, Vector2(bf.x, bf.z).dot(want))
		var ok3: = best > 0.5
		print("[nettest] %s  the joiner's bunker faces the side its drag picked (front . drag %.2f)" % [
			"PASS" if ok3 else "FAIL", best])
		fails += 0 if ok3 else 1
	return fails



func _nl_staked(team: int) -> int:
	var n: = 0
	var tr = game.trench
	for c in tr.works:
		if TrenchNet.is_line_key(c) and String(tr.job_at(c)) == TrenchNet.JOB_NET\
		and int(tr.works[c].get("team", -1)) == team:
			n += 1
	return n



func _nl_line(team: int):
	var tr = game.trench
	for id in tr.lines:
		var L = tr.lines[id]
		if L.job == TrenchNet.JOB_NET and int(L.team) == team and L.data.has("spine"):
			return L
	return null



func _nl_mid(L) -> Dictionary:
	var secs: PackedFloat32Array = L.data.get("secs", PackedFloat32Array())
	if secs.size() < 2:
		return {}
	var fr = CAMO_NET.Frame.new(L.data.spine, L.data.hw, L.data.sarc, Vector3.UP)
	return fr.at((secs[0] + secs[secs.size() - 1]) * 0.5)




func _band_count() -> int:
	var m = game.get("map") if game != null else null
	if m == null or (m.inf_only as PackedByteArray).is_empty():
		return 0
	return (m.inf_only as PackedByteArray).count(1)




func _nets_row(tr, at: Vector3) -> Array:
	var best: = Vector2i.ZERO
	var best_dir: = Vector2i.ZERO
	var best_d: = 1000000000.0
	for z in tr.gn:
		for x in tr.gn:
			var c: = Vector2i(x, z)
			var d: float = tr.centre_of(c).distance_to(at)
			if d >= best_d:
				continue
			for dr: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				var ok: = true
				for j in range(-1, 6):
					if not tr.can_place(c + dr * j) or tr._box_near(tr.centre_of(c + dr * j), 3.5):
						ok = false
						break
				if ok:
					best = c
					best_dir = dr
					best_d = d
					break
	var out: Array = []
	if best_dir != Vector2i.ZERO:
		for j in 5:
			out.append(best + best_dir * j)
	return out


func test_report(r: Dictionary) -> void :
	r["w_sum"] = summary()

	if game != null and game.supply != null:
		var owners: = {}
		for f in game.supply.fobs:
			if is_instance_valid(f) and ng.id_of(f) != 0:
				owners[ng.id_of(f)] = int(f.force)
		r["w_owners"] = owners
	r["w_bt"] = _bridge_tank_seen()
	r["w_err"] = errors
	r["w_applied"] = applied
	r["w_codes"] = _by_code.duplicate()
	NET_ROOF_TEST.report(game, r)
	NET_BRUSH_TEST.report(game, r)

	var tr = game.trench if game != null else null
	if tr != null:
		r["w_net"] = [_net_rebuilds, _net_draws, 
			int(tr._nets.builds) if tr._nets != null else 0, 
			tr.netting.size(), tr.net_torn.size(), CAMO_NET.claims + CAMO_NET.shared]

		r["w_band"] = _band_count()



func _hist_at(rt: int) -> String:
	var before: = ""
	var after: = ""
	for e in _hist:
		if int(e[0]) <= rt - 300000:
			before = str(e[1])
		elif int(e[0]) >= rt + 300000:
			after = str(e[1])
			break
	return before if before != "" and before == after else ""




func _judge_latest() -> void :
	var r: Dictionary = ng._test_last
	if r.is_empty():
		return
	var rt: = int(r.get("rt", 0))
	if rt == _judged_rt:
		return
	_judged_rt = rt
	var host: = _hist_at(rt)
	if host == "" or not r.has("w_sum"):
		return
	_t_n += 1
	if _lines_test:
		_lines_judged = [host, str(r.w_sum)]
	if host == str(r.w_sum):
		_t_ok += 1
	elif _t_bad.size() < 4:
		_t_bad.append([host, str(r.w_sum)])


func test_finish(last: Dictionary) -> int:
	_judge_latest()
	var fails: = 0

	var theirs: Dictionary = last.get("w_owners", {})
	var owned_n: = 0
	var owned_same: = 0
	if game != null and game.supply != null:
		for f in game.supply.fobs:
			if is_instance_valid(f) and theirs.has(ng.id_of(f)):
				owned_n += 1
				owned_same += 1 if int(theirs[ng.id_of(f)]) == int(f.force) else 0
	if owned_n > 0:
		print("[nettest] %s  a base's owner on the joiner: %d of %d the host's" % ["PASS" if owned_same == owned_n else "FAIL", owned_same, owned_n])
		fails += 0 if owned_same == owned_n else 1
	var ok: = _t_n >= 20 and _t_ok * 100 >= _t_n * 95


	print("[nettest] %s  joiner's works matched the host's: %d of %d reports%s" % [
		"PASS" if ok else "FAIL", _t_ok, _t_n, 
		"" if _t_n >= 20 else " -- too few to judge; run --nettest=30 or longer"])
	fails += 0 if ok else 1
	for b in _t_bad:
		print("        host   %s" % summary_words(str(b[0])))
		print("        joiner %s" % summary_words(str(b[1])))
	var err: = int(last.get("w_err", -1))
	var ok2: = err == 0
	print("[nettest] %s  joiner applied every works event: %d events, %d refused" % [
		"PASS" if ok2 else "FAIL", int(last.get("w_applied", 0)), err])
	fails += 0 if ok2 else 1




	if _nets_test:
		var wn: Array = last.get("w_net", [])
		var tr3 = game.trench
		var up: int = tr3.netting.size() if tr3 != null else -1
		var torn: int = tr3.net_torn.size() if tr3 != null else -1
		var ok_nets: = wn.size() >= 6 and int(wn[0]) == 0 and int(wn[1]) >= 5 and int(wn[2]) >= 1\
		and int(wn[3]) == up and int(wn[4]) == torn and torn >= 1 and up >= 1 and int(wn[5]) >= 1
		print("[nettest] %s  nets up and torn on the joiner off the SURF diffs, no full rebuild, the strike's burst moving its nets: host %d up %d torn; joiner %s up %s torn, %s net keys redrawn, %s chunk builds, %s full rebuilds for a net, %s burst(s) in its nets' slots" % [
			"PASS" if ok_nets else "FAIL", up, torn, 
			str(wn[3]) if wn.size() >= 6 else "?", str(wn[4]) if wn.size() >= 6 else "?", 
			str(wn[1]) if wn.size() >= 6 else "?", str(wn[2]) if wn.size() >= 6 else "?", 
			str(wn[0]) if wn.size() >= 6 else "?", str(wn[5]) if wn.size() >= 6 else "?"])
		fails += 0 if ok_nets else 1

	if _netlines_test:
		var hs2: = summary().split(",")
		var js2: = str(last.get("w_sum", "")).split(",")
		var ir: = SUMMARY_NAMES.find("rnets")
		var h_up: = int(hs2[ir]) if ir >= 0 and ir < hs2.size() else -1
		var h_torn: = int(hs2[ir + 1]) if ir >= 0 and ir + 1 < hs2.size() else -1
		var h_bar: = int(hs2[ir + 2]) if ir >= 0 and ir + 2 < hs2.size() else -1
		var j_up: = int(js2[ir]) if ir >= 0 and ir < js2.size() else -2
		var j_torn: = int(js2[ir + 1]) if ir >= 0 and ir + 1 < js2.size() else -2
		var j_bar: = int(js2[ir + 2]) if ir >= 0 and ir + 2 < js2.size() else -2
		var lines_of: = {}
		for id in game.trench.lines:
			var L = game.trench.lines[id]
			if L.job == TrenchNet.JOB_NET:
				lines_of[int(L.team)] = true
		var want_sides: = 2 if bool(game.cfg.versus) else 1
		var ok_n: = h_up >= 1 and h_up == j_up and h_torn == j_torn and h_bar == j_bar and h_bar > 0\
		and lines_of.size() >= want_sides
		print("[nettest] %s  run nets drawn by %d side(s) (want %d), up/torn/barrier cells host %d/%d/%d, joiner %d/%d/%d" % [
			"PASS" if ok_n else "FAIL", lines_of.size(), want_sides, h_up, h_torn, h_bar, 
			j_up, j_torn, j_bar])
		fails += 0 if ok_n else 1
		var hb: = _band_count()
		var jb: = int(last.get("w_band", -1))
		var ok_b: = hb > 0 and hb == jb
		print("[nettest] %s  the barrier's band on each machine's route grid: host %d cells, joiner %d" % [
			"PASS" if ok_b else "FAIL", hb, jb])
		fails += 0 if ok_b else 1
		var ok_w: = _nl_arrived and _nl_under == 0
		print("[nettest] %s  a man sent across the netted line went round it: %s, %d lip(s), %d under the cloth" % [
			"PASS" if ok_w else "FAIL", "across" if _nl_arrived else "NOT across", _nl_lips.size(), 
			_nl_under])
		fails += 0 if ok_w else 1
		var ok_d: = _nl_how == "net" and h_torn >= 1
		print("[nettest] %s  the drone at the man under the net ended by %s, %d run net(s) torn (joiner %d)" % [
			"PASS" if ok_d else "FAIL", _nl_how if _nl_how != "" else "nothing yet", h_torn, j_torn])
		fails += 0 if ok_d else 1


		var ok_bomb: = _nl_bomb >= 1 and game.trench.net_torn.has(_nl_bomb_key) and h_torn == j_torn
		print("[nettest] %s  a mortar bomb on the floor under the net tore %d section(s) on the host, its own %s; torn host %d, joiner %d" % [
			"PASS" if ok_bomb else "FAIL", _nl_bomb, 
			"torn" if game.trench.net_torn.has(_nl_bomb_key) else "NOT torn", h_torn, j_torn])
		fails += 0 if ok_bomb else 1
		var ok_nade: = _nl_nade_y > - INF and absf(_nl_nade_y - _nl_nade_cloth - Grenade.RADIUS) < 0.2\
		and game.trench.net_torn.has(_nl_nade_key) and h_torn == j_torn
		print("[nettest] %s  a grenade dropped onto the net lay in its cloth on the host (%.2f m, the cloth %.2f) and burst there, its section %s; torn host %d, joiner %d" % [
			"PASS" if ok_nade else "FAIL", _nl_nade_y, _nl_nade_cloth, 
			"torn" if game.trench.net_torn.has(_nl_nade_key) else "NOT torn", h_torn, j_torn])
		fails += 0 if ok_nade else 1
		if _nl_crew:
			var ok_crew: = _nl_crewed >= 1 and h_up == j_up
			print("[nettest] %s  the crew's net: %d section(s) laid by four men ordered onto it, up host %d, joiner %d" % [
				"PASS" if ok_crew else "FAIL", _nl_crewed, h_up, j_up])
			fails += 0 if ok_crew else 1
	if _lines_test:



		var js: = str(last.get("w_sum", "")).split(",")
		var hs: = summary().split(",")


		var i0: = SUMMARY_NAMES.find("lines")
		var same: = false


		for cand: String in [summary(), _hist_at(int(last.get("rt", 0)))]:
			var hv: = cand.split(",")
			if cand == "" or hv.size() != js.size() or i0 < 0 or i0 + 4 > hv.size():
				continue
			var eq: = true
			for i in range(i0, i0 + 4):
				eq = eq and hv[i] == js[i]
			if eq:
				same = true
				hs = hv



		var via: = ""
		if not same and _lines_judged.size() == 2:
			var hv2: = str(_lines_judged[0]).split(",")
			var jv2: = str(_lines_judged[1]).split(",")
			if hv2.size() == jv2.size() and i0 >= 0 and i0 + 4 <= hv2.size():
				var eq2: = true
				for i in range(i0, i0 + 4):
					eq2 = eq2 and hv2[i] == jv2[i]
				if eq2:
					same = true
					hs = hv2
					js = jv2
					via = " (the last report landed mid-finish: judged on the last one the host held still across)"

		var crew_laid: = 0
		var crew_lines: = 0
		var tr2 = game.trench
		if tr2 != null:
			for id in tr2.lines:
				var L = tr2.lines[id]
				if int(L.team) >= 0:
					crew_lines += 1
					crew_laid += int(L.laid_count())
		var ok3: = same and crew_lines >= 2 and crew_laid > 0
		print("[nettest] %s  drawn lines staked, laid by crews and matched on the joiner: %d lines drawn, %d sections laid; lines/laid/trap boxes/box ids host %s, joiner %s%s" % [
			"PASS" if ok3 else "FAIL", crew_lines, crew_laid, 
			" ".join(hs.slice(i0, i0 + 4)) if i0 >= 0 else "?", 
			" ".join(js.slice(i0, i0 + 4)) if i0 >= 0 and js.size() > i0 else "?", via])
		fails += 0 if ok3 else 1





	var tears: = 0
	for p in game.pits:
		if is_instance_valid(p):
			tears += int(p.net_tears)
	if tears > 0:
		var hw: = summary().split(",")
		var jw: = str(last.get("w_sum", "")).split(",")
		var ipn: = SUMMARY_NAMES.find("pitnets")
		var hv: = hw[ipn] if ipn >= 0 and hw.size() > ipn else "?"
		var jv: = jw[ipn] if ipn >= 0 and jw.size() > ipn else "?"
		var same_net: = ipn >= 0 and hv != "?" and jv != "?" and hv == jv
		print("[nettest] %s  a tank pit's net a drone tore on the host is torn the same on the joiner: %d tear(s), pitnets host %s, joiner %s" % [
			"PASS" if same_net else "FAIL", tears, hv, jv])
		fails += 0 if same_net else 1
	elif not game.pits.is_empty():
		print("[nettest] SKIP  a tank pit's net torn on the joiner: no drone tore one on the host (--pittest --pitdrone stages it)")



	if _pitjoin:
		fails += _pit_join_verdict(last)
	if _bunker_test:
		fails += _bunker_verdict(last)
	var codes: Dictionary = last.get("w_codes", {})
	var words: = PackedStringArray()
	for k in codes:
		words.append("%s %d" % [k, int(codes[k])])
	print("        applied by kind: %s" % ", ".join(words))
	print("        host now   %s" % summary_words(summary()))
	if last.has("w_sum"):
		print("        joiner last %s" % summary_words(str(last.w_sum)))


	if _bridgetank:
		var bt: Array = last.get("w_bt", [0, 0, 0, 0])
		var host_laid: = 0
		for b in game.arena.bridges:
			host_laid += 1 if b is TankBridge else 0
		if host_laid == 0:
			print("[nettest] FAIL  a bridge tank's lay reaches the joiner: none laid on the host -- run --nettest=45 or longer")
			fails += 1
		else:
			var ok3: bool = int(bt[0]) >= BridgeLayer.State.LOWER and int(bt[1]) == host_laid\
			and int(bt[2]) == host_laid and int(bt[3]) == 0
			print("[nettest] %s  a bridge tank's lay reaches the joiner: it drew the tank to %s, %d of %d laid, %d hanging the tank's own halves, %d tanks still holding a laid pair" % [
				"PASS" if ok3 else "FAIL", BridgeLayer.State.keys()[clampi(int(bt[0]), 0, 
				BridgeLayer.State.size() - 1)], int(bt[1]), host_laid, int(bt[2]), int(bt[3])])
			fails += 0 if ok3 else 1

		if game.cfg != null and game.cfg.versus:
			var said: = String(last.get("cmd_bt", ""))
			var ok4: = said.begins_with("GREEN LAY THE BRIDGE") and host_laid > 0
			print("[nettest] %s  the joiner's own bridge tank: its ghost said \"%s\", and its right-click laid the bridge on the host (%d laid)"
				%["PASS" if ok4 else "FAIL", said, host_laid])
			fails += 0 if ok4 else 1


	if UserArgs.args.has("--nettest-relink"):
		if _rl_said.is_empty():
			print("[nettest] FAIL  the chain mended on the joiner: never staged -- run --nettest=60 or longer")
			fails += 1
		for s in _rl_said:
			print("[nettest] %s  the chain on the host: %s" % ["PASS" if bool(s[0]) else "FAIL", s[1]])
			fails += 0 if bool(s[0]) else 1
	fails += NET_ROOF_TEST.finish(last)
	fails += NET_BRUSH_TEST.finish(game, last)
	return fails
