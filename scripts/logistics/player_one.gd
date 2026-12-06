class_name PlayerOne
extends RefCounted











































const ID: = "experimental_player1"
const PAGE: = "res://Assets/ai/player_one.json"

const KIT: = ["p1_digger", "p1_site", "p1_barracks", "p1_diggers", "p1_doctor"]

const LEAD: = {"factory": 45.0, "vehicles": 40.0, "bases": 60.0, "diggers": 20.0}

const BEHIND_S: = 60.0


const FIGHTING: = ["BRADLEY", "LEOPARD", "T-90", "T-72", "BMP-3", "STRYKER", "BTR-80", "KOZAK-5", "MAXXPRO", "TANK"]


const WAY_MOST: = 0.85

const RINGS: = [0.0, 8.0, 16.0, 24.0, 32.0, 40.0, 50.0, 60.0]

const BARRACKS_WAIT_S: = 150.0

const DIGGER_AGAIN_S: = 4.0

const SITE_RETRY_S: = 6.0

static var off: bool = UserArgs.args.has("--noplayerone")

static var _page: Dictionary = _load()


static func _load() -> Dictionary:
	var path: = PAGE
	for a: String in UserArgs.args:
		if a.begins_with("--p1page="):
			path = a.substr(9)
	if not FileAccess.file_exists(path):
		return {}
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var v: Variant = JSON.parse_string(f.get_as_text())
	return v if v is Dictionary else {}



static func page() -> Dictionary:
	return _page



static func opening() -> Dictionary:
	return _page.get("opening", {}) if not off else {}



static func on(team: int) -> bool:
	return not off and String(GeneralRoster.seated(team).get("id", "")) == ID



static func has(team: int, what: String) -> bool:
	return on(team) and ExpGeneral.has(team, what)









static func kit_of(head: Array, own: Array) -> Array:
	var k: Array = head.duplicate()
	if UserArgs.args.has("--noplayerone"):
		return k
	var o: Dictionary = _load().get("opening", {})
	if float(o.get("men_first", 0.0)) >= 0.5:
		k.erase("his_opening")



	k.erase("armour_push")


	var mine: Array = own.duplicate()
	for w: String in KIT:
		if not mine.has(w):
			mine.append(w)
	if o.has("digger_out") and float(o.digger_out) < 0.5:
		k.erase("digger_out")
		mine.erase("p1_digger")
	for w: Variant in mine:
		if not k.has(w):
			k.append(w)
	return k




static func general(key: String, r: Dictionary, head: Dictionary) -> Dictionary:
	var dials: Dictionary = (head.get("dials", {}) as Dictionary).duplicate(true)
	var fields: Dictionary = (head.get("fields", {}) as Dictionary).duplicate(true)
	dials.merge(r.get("dials", {}), true)
	fields.merge(r.get("fields", {}), true)
	if not off:
		var nums: Dictionary = _page.get("numbers", {})
		for k: String in nums:
			if GeneralRoster.is_dial(k):
				dials[k] = nums[k]
			else:
				fields[k] = nums[k]
	return GeneralRoster.make(key, String(r.name), String(r.says), dials, fields)









static func step(cmd, team: int) -> void :
	if not on(team) or cmd == null or cmd.net == null or cmd.game == null:
		return
	var mine: Dictionary = _state(cmd, team)
	if has(team, "p1_diggers"):
		_keep_diggers(cmd, team, mine)
	if has(team, "p1_doctor"):
		_doctor(cmd, team, mine)


	if mine.has("first_up"):
		return
	if forward(cmd.net, team) != null:
		mine["first_up"] = _match_t(cmd, team)
		return
	if has(team, "p1_site") and not mine.has("site_tried") and not cmd.staking_party(team) and cmd._unbuilt(team) == 0:
		var at: = his_site(cmd, team)

		if at != Vector3.INF or _match_t(cmd, team) > SITE_RETRY_S:
			mine["site_tried"] = true
		if at != Vector3.INF:
			cmd._start_base(team, at)
			mine["site"] = at
			if cmd.game.get("_log") == true:
				print("[player1] %s his first base staked for at (%.0f,%.0f), %.0f m from its HQ" % [Game.TEAM_NAME[team], 
					at.x, at.z, _flat(at, _hq_at(cmd.net, team))])
	var o: = opening()
	if has(team, "p1_digger") and float(o.get("digger_out", 0.0)) >= 0.5 and cmd.staking_party(team):
		_digger_out(cmd, team, cmd.stake_point(team), mine)





static func first_barracks(cmd, team: int, p) -> int:
	if not has(team, "p1_barracks") or cmd == null or cmd.net == null:
		return -1
	if float(opening().get("barracks_from_base", INF)) > 60.0:
		return -1
	var fwd: = forward(cmd.net, team)
	var late: bool = _match_t(cmd, team) > BARRACKS_WAIT_S
	if fwd != null:
		if cmd._place_facility(team, Facility.Kind.BARRACKS, p, fwd):
			if cmd.game.get("_log") == true:
				print("[player1] %s his first barracks by his first base at (%.0f,%.0f)" % [Game.TEAM_NAME[team], 
					fwd.global_position.x, fwd.global_position.z])
			return 1

		return -1 if late else 0
	if late:
		return -1
	return 0 if cmd.staking_party(team) or cmd._unbuilt(team) > 0 or not _state(cmd, team).has("site_tried") else -1






static func his_site(cmd, team: int) -> Vector3:
	var o: = opening()
	var g = cmd.game
	var net = cmd.net
	if not o.has("base_m") or g == null or net == null or g.get("arena") == null:
		return Vector3.INF
	var h: = _hq_at(net, team)
	if h == Vector3.INF:
		return Vector3.INF


	var flags: Array = []
	if net.get("points") != null:
		for pt in net.points.points:
			flags.append(Vector3((pt.at as Vector3).x, 0.0, (pt.at as Vector3).z))
	if flags.size() < 2:
		return Vector3.INF
	var a: = Vector3.INF
	var b: = Vector3.INF
	for fl: Vector3 in flags:
		if a == Vector3.INF or _flat(fl, h) < _flat(a, h):
			b = a
			a = fl
		elif b == Vector3.INF or _flat(fl, h) < _flat(b, h):
			b = fl
	var to: = Vector2((a.x + b.x) * 0.5 - h.x, (a.z + b.z) * 0.5 - h.z)
	var reach: = to.length()
	if reach < 1.0:
		return Vector3.INF
	var d: = minf(float(o.base_m), reach * WAY_MOST)
	var aim: = Vector3(h.x + to.x / reach * d, 0.0, h.z + to.y / reach * d)
	var pl: Dictionary = RtsFrontPlan.scan(cmd, team)
	var why: = {}
	for r: float in RINGS:
		var best: = Vector3.INF
		for i in (1 if r <= 0.0 else 16):
			var ang: float = TAU * float(i) / 16.0
			var at: = Vector3(aim.x + cos(ang) * r, 0.0, aim.z + sin(ang) * r)
			var e: String = net.placement_error(at, team)
			if e == "" and not RtsFrontPlan.legal(pl, at):
				e = "the front plan's ground"
			if e == "":
				if best == Vector3.INF or absf(_flat(at, h) - d) < absf(_flat(best, h) - d):
					best = at
			else:
				why[e] = int(why.get(e, 0)) + 1
		if best != Vector3.INF:
			return best
	if g.get("_log") == true:
		print("[player1] %s no ground of his near (%.0f,%.0f), %.0f m out: %s" % [Game.TEAM_NAME[team], aim.x, aim.z, d, 
			str(why)])
	return Vector3.INF



static func _digger_out(cmd, team: int, at: Vector3, mine: Dictionary) -> void :
	if at == Vector3.INF:
		return
	var dg: Vehicle = null
	for v in cmd.net.digger_stakes(team):
		if v.player:
			continue
		if dg == null or _flat(v.global_position, at) < _flat(dg.global_position, at):
			dg = v
	if dg == null or _flat(dg.global_position, at) <= SupplyNet.STAKE_R * 0.6:
		return
	var now: float = cmd._now()
	var sent: Variant = mine.get("dug_to")
	if sent is Vector3 and _flat(sent, at) < 4.0 and (dg.has_orders() or now - float(mine.get("dug_t", - INF)) < DIGGER_AGAIN_S):
		return
	dg.order_to(at)
	mine["dug_to"] = at
	mine["dug_t"] = now
	mine["dug_n"] = int(mine.get("dug_n", 0)) + 1
	if cmd.game.get("_log") == true and int(mine.dug_n) == 1:
		print("[player1] %s its digger out to the base site (%.0f,%.0f), %.0f m off" % [Game.TEAM_NAME[team], at.x, at.z, 
			_flat(dg.global_position, at)])










static func _keep_diggers(cmd, team: int, mine: Dictionary) -> void :
	var net = cmd.net
	var want: = diggers_wanted(cmd, team)
	var have: int = RtsDigger.owned(cmd.game, net, team)
	if have >= want:
		return
	if not net.has_men(team, SupplyNet.men_for_tool(CommandLayer.Tool.EXCAVATOR)):
		return
	var floor_supply: float = maxf(RtsSettings.i().ai_bank_floor, 0.0)
	if net.balance(team) < net.unit_price(team, CommandLayer.Tool.EXCAVATOR) + floor_supply:
		return
	if RtsDigger._buy(cmd, net, team, floor_supply):
		mine["diggers_bought"] = int(mine.get("diggers_bought", 0)) + 1
		if cmd.game.get("_log") == true:
			print("[player1] %s a digger bought, %d of the %d he keeps (%s)" % [Game.TEAM_NAME[team], have + 1, want, 
				"none standing" if have == 0 else "one more, from his minute"])



static func diggers_wanted(cmd, team: int) -> int:
	var o: = opening()
	var by: Dictionary = o.get("diggers_by_size", {})
	var size: = ""
	var cfg = cmd.game.get("cfg")
	if cfg != null and cfg.has_method("scale_label"):
		size = String(cfg.scale_label())
	var want: int = maxi(int(by.get(size, 1)), 1)
	if want > 1 and _match_t(cmd, team) < float(o.get("digger_more_s", 0.0)):
		want = 1
	return want



















static func _doctor(cmd, team: int, mine: Dictionary) -> void :
	var marks: = marks_for(cmd)
	if marks.is_empty():
		return
	var t: = _match_t(cmd, team)
	for mk: Dictionary in marks:
		var what: = String(mk.get("what", ""))
		var by: = float(mk.get("by_s", 0.0))
		if t < by - float(LEAD.get(what, 45.0)):
			continue
		if met(cmd, team, what, int(mk.get("n", 1))):
			continue
		var said: = _cure(cmd, team, what, int(mk.get("n", 1)), t > by + BEHIND_S)
		if said != "":
			var key: = "%s%d:%s" % [what, int(mk.get("n", 1)), said]
			if not (mine.get("doc_said", {}) as Dictionary).has(key):
				var ds: Dictionary = mine.get("doc_said", {})
				ds[key] = t
				mine["doc_said"] = ds
				mine["doc_last"] = "%s %d by %s: %s" % [what, int(mk.get("n", 1)), _mmss(by), said]
				if cmd.game.get("_log") == true:
					print("[player1] %s doctor %s: his %s %d by %s -- %s" % [Game.TEAM_NAME[team], _mmss(t), what, 
						int(mk.get("n", 1)), _mmss(by), said])
		return



static func _cure(cmd, team: int, what: String, n: int, behind: bool) -> String:
	var net = cmd.net
	var p = cmd.general(team) if cmd.has_method("general") else null
	match what:
		"factory":
			if not cmd._may_build(team, Facility.Kind.FACTORY):
				return ""
			if cmd._staking(team, Facility.Kind.FACTORY):
				return "staked, not up: no digger" if RtsDigger.owned(cmd.game, net, team) == 0 else ("staked, going up" if not behind else "staked, still not up")
			var cost: = float(Facility.cost(Facility.Kind.FACTORY))
			if p != null and net.balance(team) >= cost + float(p.reserve):
				if cmd._place_facility(team, Facility.Kind.FACTORY, p, forward(net, team)):
					return "placed his factory"
				return "no ground for it" if behind else ""
			return "the bank short of it (%d of %d)" % [roundi(net.balance(team)), roundi(cost)] if behind else ""
		"vehicles":
			if net.producer(team, Facility.Kind.FACTORY) == null:
				return "no factory working" if behind else ""
			if p != null and cmd._order_armour(team, p, 0.0):
				return "ordered a vehicle"
			return "nothing it could order" if behind else ""
		"diggers":
			return "" if not behind else "%d of %d, the bank or the men short" % [RtsDigger.owned(cmd.game, net, team), n]
		"bases":
			if not behind:
				return ""
			if cmd.staking_party(team):
				return "a party out to stake one"
			if cmd._unbuilt(team) > 0:
				return "a pad not up yet" + (": no digger" if RtsDigger.owned(cmd.game, net, team) == 0 else "")
			return "none staked: the head's ground waits (%s)" % String(cmd.get("_last_why").get(team, "-") if cmd.get("_last_why") is Dictionary else "-")
	return ""




static func met(cmd, team: int, what: String, n: int) -> bool:
	var net = cmd.net
	match what:
		"bases":
			return _forward_built(net, team) >= n
		"factory":
			return net.facility_count(team, Facility.Kind.FACTORY) > 0 or cmd._staking(team, Facility.Kind.FACTORY)
		"diggers":
			return RtsDigger.owned(cmd.game, net, team) >= n
		"vehicles":
			return _fighting(cmd.game, team) >= n
	return true



static func marks_for(cmd) -> Array:
	var curve: Dictionary = _page.get("curve", {}) if not off else {}
	if curve.is_empty():
		return []
	var size: = ""
	var cfg = cmd.game.get("cfg")
	if cfg != null and cfg.has_method("scale_label"):
		size = String(cfg.scale_label())
	var order: = ["SMALL", "MEDIUM", "LARGE", "HUGE"]
	var at: = order.find(size)
	var pick: = size if curve.has(size) else ""
	if pick == "" and at >= 0:
		for d in [1, -1, 2, -2, 3, -3]:
			var j: int = at + d
			if j >= 0 and j < order.size() and curve.has(order[j]):
				pick = order[j]
				break
	if pick == "":
		return []
	return (curve[pick] as Dictionary).get("marks", [])


static func _forward_built(net, team: int) -> int:
	var n: = 0
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0 and not f.post and not net.is_main_fob(f):
			n += 1
	return n


static func _fighting(game, team: int) -> int:
	var n: = 0
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team:
			continue
		var nm: = String(Vehicle.KIND_NAME[clampi(int(v.kind), 0, Vehicle.KIND_NAME.size() - 1)])
		for w: String in FIGHTING:
			if nm.begins_with(w):
				n += 1
				break
	return n


static func _mmss(t: float) -> String:
	return "%d:%02d" % [int(t) / 60, int(t) % 60]



static func forward(net, team: int) -> Fob:
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0 and not f.post\
		and not net.is_main_fob(f) and net.is_live(f):
			return f
	return null




static func said(cmd, team: int) -> String:
	if cmd == null or not on(team):
		return ""
	var mine: = _state(cmd, team)
	var at: Variant = mine.get("site")
	return "site %s digger x%d diggers bought %d; doctor: %s" % [("(%.0f,%.0f)" % [(at as Vector3).x, (at as Vector3).z])
		if at is Vector3 else "-", int(mine.get("dug_n", 0)), int(mine.get("diggers_bought", 0)), 
		String(mine.get("doc_last", "nothing due unmet"))]



static func _state(cmd, team: int) -> Dictionary:
	var all: Dictionary = cmd.get_meta(&"player_one", {})
	if not all.has(team):
		all[team] = {}
		cmd.set_meta(&"player_one", all)
	return all[team]


static func _match_t(cmd, team: int) -> float:
	if cmd.get("economy") != null:
		return float(cmd.economy.match_t(team))
	return float(cmd._now())


static func _hq_at(net, team: int) -> Vector3:
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0 and net.is_main_fob(f):
			return f.global_position
	return Vector3.INF


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
