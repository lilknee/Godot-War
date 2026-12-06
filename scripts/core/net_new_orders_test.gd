class_name NetNewOrdersTest
extends RefCounted
























const DIRECT: = preload("res://scripts/ai/direct_control.gd")
const MAN_PICK: = preload("res://scripts/ui/man_pick.gd")
static var on: = UserArgs.args.has("--nettest-neworders")
const MEN: = 5
const START: = 48.0

const KIT: = Vector2i(4, 3)


static var _t: = 0.0
static var _staged: = false
static var _went0: = 0
static var _rockets0: = 0
static var _tank_h = null
static var _hull_on: = false
static var _hull_off: = false


static var _host_men: Array = []
static var _alone_max: = 0
static var _alone_ok: = false
static var _made_h: = false

static var _ct: = 0.0
static var _step: = 0
static var _men: Array = []
static var _spots: = {}
static var _tank = null
static var _seen: = {"hold": 0, "line": 0, "places": 0, "asked": false, "back": false, "back_n": 0, "hull": false, "hull_on": false, 
	"hull_off": false}

static var _line_read: = false
static var _pick_man = null
static var _pick_to: = Vector3.INF
static var _pick_at: = {}



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if _staged:
		if _tank_h != null and is_instance_valid(_tank_h):
			if _tank_h.hull_direct != null:
				_hull_on = true
			elif _hull_on:
				_hull_off = true

		for m in _host_men:
			if not is_instance_valid(m) or m.squad == null or not is_instance_valid(m.squad) or not m.squad.formed:
				continue
			_made_h = true
			var hsq: Squad = m.squad
			if hsq.sent_alone.size() > _alone_max:
				_alone_max = hsq.sent_alone.size()
			if hsq.sent_alone.size() == 1:
				for o in hsq.sent_alone:
					_alone_ok = _alone_ok or (is_instance_valid(o) and o.has_order() and hsq.away(o))
			break
		return
	if _t < START - 4.0:
		return
	_staged = true
	_went0 = DIRECT.went
	_rockets0 = CommandLayer.rockets_by_hand
	var team: = 1 if UserArgs.args.has("--versus") else 0
	var home: Vector3 = game._home(team)
	var kinds: Array = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
		SoldierClass.Kind.ROCKET, SoldierClass.Kind.LMG]
	var sq = game._spawn_squad(team, game.squads.size(), home, kinds)
	var n: = 0
	if sq != null:
		for m in sq.members:
			m.body.grenades = KIT.x
			m.body.kit_nades = 0
			m.body.smokes = KIT.y

			m.body.hp = 100000.0
			if m.body.get("_rpg") != null:
				m.body.rockets = 3
				m.body._refresh_rocket_kit()

			if CampaignUnit.forces_of(team) > 1:
				m.body.force = 1
			_host_men.append(m)
			n += 1
	if game.has_method("spawn_rts_vehicle"):
		_tank_h = game.spawn_rts_vehicle(team, home + game._inward(team) * 16.0, Vehicle.Kind.TANK)
		if _tank_h != null and CampaignUnit.forces_of(team) > 1:
			_tank_h.force = 1
	print("[nettest] host: new orders: a squad of %d for side %d at (%.0f, %.0f), a launcher man among them, a tank %s" % [
		n, team, home.x, home.z, "beside them" if _tank_h != null else "not to be had"])



static func client_tick(game: Node, delta: float) -> void :
	_ct += delta
	var cl = game.command
	if cl == null or cl.spectating:
		return
	match _step:
		0:
			if _ct < START:
				return
			var mine: Array = []
			for s in game.soldiers:
				if is_instance_valid(s) and not s.dead and s.team == game.player_team and s.brain is SoldierBrain\
				and DIRECT.can(s.brain) and s.grenades == KIT.x and s.smokes == KIT.y:
					mine.append(s.brain)
				if mine.size() >= MEN:
					break
			if mine.is_empty():
				if _ct > START + 16.0:
					print("[nettest] child: new orders: no men of ours to hold (side %d, the new face %s)" % [game.player_team, 
						"on" if CommandLayout.on else "OFF: run with --newcommandui"])
					_step = 99
				return
			_men = mine
			_hold(cl)
			CommandRows.give(cl, StanceMenu.FIRE_HOLD)
			_let_go(cl)
			print("[nettest] child: new orders: HOLD FIRE off the panel for %d men (the new face %s)" % [_men.size(), 
				"on" if CommandLayout.on else "OFF"])
			_step = 1
			_ct = 0.0
		1:
			if _ct < 3.0:
				return
			var held: = 0
			for m in _men:
				if is_instance_valid(m) and m.direct_on and m.body != null and is_instance_valid(m.body) and int(m.body.fire_rule) == 2:
					held += 1
			_seen.hold = held

			var p: Vector3 = _men[0].body.global_position
			var a: = _open(game, p + Vector3(6.0, 0.0, 9.0))
			var b: = _open(game, a + Vector3(13.0, 0.0, 0.0))
			_hold(cl)
			var od = cl.order_drag_of()
			var hands: Dictionary = DIRECT.snapshot(cl.selected_men)
			DIRECT.hand += 1
			var pressed: bool = od.press(a)
			od.drag_to(b)
			var plan: Array = od.line_plan().duplicate() if od.line else []
			for e in plan:
				_spots[e[0]] = e[2]
			od.release()
			DIRECT.hand -= 1
			DIRECT.settle(hands)
			_let_go(cl)
			_seen.places = _spots.size()
			print("[nettest] child: new orders: a line drawn 13 m long (the press %s), %d places sent" % [
				"its own" if pressed else "refused", _spots.size()])
			_step = 2
			_ct = 0.0
		2:
			if _ct < 3.5:
				return
			if not _line_read:
				_line_read = true
				var n: = 0
				for m in _men:
					if is_instance_valid(m) and _spots.has(m) and m.has_order() and m.order_kind == SoldierBrain.OrderKind.DIRECT:
						var d: float = Vector2(m.order_at.x - _spots[m].x, m.order_at.z - _spots[m].z).length()
						if d < 0.75:
							n += 1
						else:
							print("[nettest] child: new orders: %s's order at %s, his place at %s (%.1f m)" % [m.body.name, 
								str(m.order_at.snapped(Vector3.ONE * 0.1)), str(_spots[m].snapped(Vector3.ONE * 0.1)), d])
				_seen.line = n




			_hold(cl)
			var up: int = CommandRows.launchers(cl).size()
			if up == 0 and _ct < 3.5 + 9.0:
				_let_go(cl)
				return
			var from: Vector3 = _men[0].body.global_position
			_seen["tubes"] = up
			_seen["rounds0"] = _rocket_figure(cl)


			if up > 0:
				var tp: Vector3 = CommandRows.launchers(cl)[0].body.global_position
				_seen["reach_far"] = CommandRows.rocket_man(cl, tp + Vector3(0.0, 0.6, 75.0), true, true) == null
				_seen["reach_near"] = CommandRows.rocket_man(cl, tp + Vector3(0.0, 0.6, 42.0), true, true) != null
			_seen.asked = bool(cl._give("direct_rocket", [from + Vector3(0.0, 0.6, 42.0)]))
			_let_go(cl)
			print("[nettest] child: new orders: a ROCKET on a point 42 m off (%s)" % ("sent" if bool(_seen.asked) else "refused"))
			_step = 3
			_ct = 0.0
		3:
			if _ct < 7.0:
				return
			_hold(cl)



			var fig: int = _rocket_figure(cl)
			if fig >= int(_seen.get("rounds0", -1)) and _ct < 12.0:
				_let_go(cl)
				return
			_seen["rounds1"] = fig
			CommandRows.give(cl, StanceMenu.FIRE_FREE)
			_let_go(cl)
			print("[nettest] child: new orders: FIRE FREE again: they are let go")
			_step = 4
			_ct = 0.0
		4:
			if _ct < 3.0:
				return
			var still: = 0
			for m in _men:
				if is_instance_valid(m) and m.direct_on and m.body != null and is_instance_valid(m.body) and not m.body.dead\
				and not m.body.downed:
					still += 1
			_seen.back = still == 0
			_seen.back_n = still

			var best: = INF
			var at: Vector3 = _men[0].body.global_position
			for v in game.vehicles:
				if is_instance_valid(v) and v.team == game.player_team and HullDirect.can(v) and v.is_tank():
					var d: float = v.global_position.distance_to(at)
					if d < best:
						best = d
						_tank = v
			_seen.hull = _tank != null
			if _tank != null:
				var keep_m: Array = cl.selected_men.duplicate()
				var keep_v: Array = cl.selected_vehicles.duplicate()
				cl.select_units([], [_tank], false)
				var to: = _open(game, _tank.global_position + Vector3(9.0, 0.0, 5.0))
				if cl._defend_press_on(to):
					cl._defend_face = Vector3(0.0, 0.0, 1.0)
					cl._defend_release()
				cl.select_units(keep_m, keep_v, false)
			print("[nettest] child: new orders: a tank %s" % ("parked by a drag" if _tank != null else "none on this side"))
			_step = 5
			_ct = 0.0
		5:
			if _ct < 3.0:
				return
			if _tank != null and is_instance_valid(_tank):
				_seen.hull_on = _tank.hull_direct != null
				var keep_m2: Array = cl.selected_men.duplicate()
				var keep_v2: Array = cl.selected_vehicles.duplicate()
				cl.select_units([], [_tank], false)
				var to2: = _open(game, _tank.global_position + Vector3(-8.0, 0.0, 4.0))
				if cl._defend_press_on(to2):
					cl._defend_release()
				cl.select_units(keep_m2, keep_v2, false)
				print("[nettest] child: new orders: a plain click for the tank")
			_step = 6
			_ct = 0.0
		6:
			if _ct < 3.0:
				return
			if _tank != null and is_instance_valid(_tank):
				_seen.hull_off = _tank.hull_direct == null

			_hold(cl)
			_seen["made"] = bool(cl.create_squad())
			_let_go(cl)
			print("[nettest] child: new orders: CREATE SQUAD for the five (%s)" % ("sent" if bool(_seen.made) else "refused"))
			_step = 7
			_ct = 0.0
		7:
			if _ct < 4.0:
				return
			var live: Array = []
			var psq: Squad = null
			for m in _men:
				if is_instance_valid(m) and m.squad != null and is_instance_valid(m.squad) and m.squad.formed:
					psq = m.squad
					break
			if psq != null:
				live = psq.alive()
			_seen["squad"] = psq != null and live.size() >= 3
			if not bool(_seen.squad):
				print("[nettest] child: new orders: no made squad of the five on this screen (%d men)" % live.size())
				_step = 9
				return
			var keep_m3: Array = cl.selected_men.duplicate()
			var keep_v3: Array = cl.selected_vehicles.duplicate()

			cl._pick_squad_of(live[0], false)
			var whole: bool = cl.held_squads().has(psq)
			var one = null
			for i in range(live.size() - 1, -1, -1):
				var o = live[i]
				if o != psq.leader and o.body != null and is_instance_valid(o.body) and o.body.carrier == null and not o.body.downed:
					one = o
					break
			if one != null:
				MAN_PICK.man(cl, one)
			_seen["picked"] = whole and one != null and cl.selected_men.size() == 1 and cl.selected_men[0] == one\
			and cl.held_squads().is_empty()
			if one != null:
				_pick_man = one
				for o in live:
					_pick_at[o] = o.body.global_position

				var to3: = _open(game, one.body.global_position + Vector3(12.0, 0.0, -9.0))
				_pick_to = to3
				var hands3: Dictionary = DIRECT.snapshot(cl.selected_men)
				DIRECT.hand += 1
				if CommandLayout.on:
					var od3 = cl.order_drag_of()
					od3.press(to3)
					od3.release()
				else:
					cl._order_men_to(to3)
				DIRECT.hand -= 1
				DIRECT.settle(hands3)
			cl.select_units(keep_m3, keep_v3, false)
			print("[nettest] child: new orders: the squad held whole (%s), one man taken out of it by the pick (%s) and sent 15 m off" % [
				str(whole), str(bool(_seen.picked))])
			_step = 8
			_ct = 0.0
		8:
			if _ct < 6.0:
				return
			var went: = 0.0
			var rest: = 0.0
			for o in _pick_at:
				if not is_instance_valid(o) or o.body == null or not is_instance_valid(o.body):
					continue
				var d: float = Vector2(o.body.global_position.x - _pick_at[o].x, o.body.global_position.z - _pick_at[o].z).length()
				if o == _pick_man:
					went = d
				else:
					rest = maxf(rest, d)
			_seen["went"] = went
			_seen["rest"] = rest


			var mine_d: = -1.0
			var theirs: = 0
			if _pick_to != Vector3.INF:
				if is_instance_valid(_pick_man) and _pick_man.has_order():
					mine_d = Vector2(_pick_man.order_at.x - _pick_to.x, _pick_man.order_at.z - _pick_to.z).length()
				for o in _pick_at:
					if o != _pick_man and is_instance_valid(o) and o.has_order()\
					and Vector2(o.order_at.x - _pick_to.x, o.order_at.z - _pick_to.z).length() < 4.0:
						theirs += 1
			_seen["p_d"] = mine_d
			_seen["p_others"] = theirs
			_step = 9





static func _rocket_figure(cl) -> int:
	var fig: = int((CommandRows.state_of(cl).get("left", {}) as Dictionary).get(CommandRows.ROCKET, -1))
	if fig >= 0:
		return fig
	var n: = -1
	for m in _men:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead\
		and m.body.get("_rpg") != null and m.body.get("manpads") == null:
			n = maxi(n, 0) + int(m.body.rockets)
	return n



static var _was: Array = []
static var _was_v: Array = []


static func _hold(cl) -> void :
	_was = cl.selected_men.duplicate()
	_was_v = cl.selected_vehicles.duplicate()
	cl.select_units(_men, [], false)


static func _let_go(cl) -> void :
	cl.select_units(_was, _was_v, false)


static func _open(game: Node, p: Vector3) -> Vector3:
	if game.map != null and game.map.is_solid_world(p):
		var c: Vector2i = game.map.nearest_free(p)
		var q: Vector3 = game.map.fine_to_world(c.x, c.y)
		return Vector3(q.x, p.y, q.z)
	return p


static func report(_game: Node, r: Dictionary) -> void :
	if not on:
		return
	r["neworders"] = {"men": _men.size(), "step": _step, "hold": int(_seen.hold), "line": int(_seen.line), 
		"places": int(_seen.places), "asked": bool(_seen.asked), "back": bool(_seen.back), "back_n": int(_seen.back_n), 
		"hull": bool(_seen.hull), "hull_on": bool(_seen.hull_on), "hull_off": bool(_seen.hull_off), "face": CommandLayout.on, 
		"tubes": int(_seen.get("tubes", 0)), "rounds0": int(_seen.get("rounds0", -1)), "rounds1": int(_seen.get("rounds1", -1)), 
		"made": bool(_seen.get("made", false)), "squad": bool(_seen.get("squad", false)), "picked": bool(_seen.get("picked", false)), 
		"went": float(_seen.get("went", 0.0)), "rest": float(_seen.get("rest", 0.0)), "pick": MAN_PICK.on, 
		"p_d": float(_seen.get("p_d", -1.0)), "p_others": int(_seen.get("p_others", 0)), 
		"reach_far": bool(_seen.get("reach_far", false)), "reach_near": bool(_seen.get("reach_near", false)), 
		"reach_on": CommandRows.reach_on}


static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var d = last.get("neworders")
	if not (d is Dictionary) or int(d.get("step", 0)) < 9:
		print("[nettest] SKIP  THE NEW ORDERS: the stage did not finish (%s) -- a longer --nettest=, and --newcommandui" % str(d))
		return 0
	var fails: = 0
	var n: = int(d.get("men", 0))
	fails += _check(bool(d.get("face", false)) and CommandLayout.on, "the new face on both machines")
	fails += _check(n > 0 and int(d.hold) == n, "the joiner's HOLD FIRE with no switch: %d of %d of its men under its hand and holding, back on its screen"
		%[int(d.hold), n])
	fails += _check(int(d.places) == n and int(d.line) == n, "its line by a drag: %d of %d men's orders on the very places it drew (%d places)"
		%[int(d.line), n, int(d.places)])
	fails += _check(DIRECT.went - _went0 >= n, "...which the host sent them to (%d)" % (DIRECT.went - _went0))
	fails += _check(bool(d.asked) and CommandLayer.rockets_by_hand - _rockets0 >= 1, "its ROCKET on a point: fired by hand on the host (%d)"
		%(CommandLayer.rockets_by_hand - _rockets0))
	fails += _check(int(d.get("tubes", 0)) >= 1 and int(d.get("rounds0", -1)) >= 1 and int(d.get("rounds1", -1)) == int(d.get("rounds0", -1)) - 1, 
		"...and its ROCKET button knew it: a launcher man on its screen (%d), %d rounds before the shot, %d after"
		%[int(d.get("tubes", 0)), int(d.get("rounds0", -1)), int(d.get("rounds1", -1))])
	if bool(d.get("reach_on", false)) and CommandRows.reach_on:
		fails += _check(bool(d.get("reach_far", false)) and bool(d.get("reach_near", false)), 
			"...and THE RPG'S OWN REACH on its screen, off its own copies: 75 m beyond its launcher man nobody's, 42 m his")
	else:
		print("[nettest] SKIP  THE RPG'S OWN REACH: --oldrocketreach on one of the machines")
	fails += _check(bool(d.back), "its FIRE FREE: none under its hand any more (%d)" % int(d.get("back_n", 0)))
	if bool(d.get("hull", false)):
		fails += _check(bool(d.hull_on) and _hull_on, "its tank parked by a drag: by the hand on the host, and on its screen")
		fails += _check(bool(d.hull_off) and _hull_off, "...and given back by a plain click, on both")
	else:
		print("[nettest] SKIP  THE NEW ORDERS: no tank on the joiner's side")

	if not bool(d.get("pick", false)) or not MAN_PICK.on:
		print("[nettest] SKIP  SHIFT+CLICK IS ONE MAN: off on one of the machines (--oldshiftclick)")
		return fails
	fails += _check(bool(d.get("made", false)) and bool(d.get("squad", false)) and _made_h, 
		"the joiner's CREATE SQUAD for its five: a made squad on the host, and on its screen")
	fails += _check(bool(d.get("picked", false)), "its pick of one man out of the squad it held whole: he alone held on its screen, the squad no longer held as one")
	fails += _check(_alone_max == 1 and _alone_ok, "his move, on the host: one man and only one off on his own, with an order of his own (%d at the most)" % _alone_max)
	var pd: = float(d.get("p_d", -1.0))
	fails += _check(pd >= 0.0 and pd < 9.0 and int(d.get("p_others", 0)) == 0, 
		"...and on the joiner's screen: he holds an order of his own %.1f m from the point it gave, nobody else of the squad holds one there (%d); in 6 s he had gone %.1f m, the farthest of the rest %.1f m"
		%[pd, int(d.get("p_others", 0)), float(d.get("went", 0.0)), float(d.get("rest", 0.0))])
	return fails


static func _check(ok: bool, what: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", what])
	return 0 if ok else 1
