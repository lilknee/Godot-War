class_name DefendCards
extends RefCounted






























const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")


const SQUAD_IDS: = ["section", "mg", "at", "scouts", "sappers", "manpads", "mortar", "recon", "atgm", "support"]

const DROP_S: = 26.0


static var on: = not UserArgs.args.has("--nodefendcards")

static var _mine: Array = []

static var _by_tool: = {}




static func console() -> bool:
	if not (on and Defend.on):
		return false
	var d = Defend.i
	if d != null and is_instance_valid(d) and d.game != null and is_instance_valid(d.game) and d.game.get("cfg") != null:
		return not bool(d.game.cfg.spectator)
	return true



static func reset() -> void :
	_mine.clear()






static func teams(f: int) -> Array:
	var out: Array = []
	for i in SquadCards.N:

		if i >= SQUAD_IDS.size():
			continue
		var t: int = SquadCards.tool_of(i)
		var men: int = SquadCards.men_of(i)
		if men <= 0 or not SquadCards.card_for_side(t, f):
			continue
		out.append({"id": String(SQUAD_IDS[i]), "name": String(CommandLayer.TOOL_NAME[t]), 
			"price": int(CommandLayer.TOOL_COST[t]), "men": men, "tool": t, "card": i, 
			"kinds": Array(SquadCards.book_men(i)), "say": "THE SQUAD AS THE BARRACKS SELLS IT"})
	return out




static func item_of(f: int, t: int) -> Dictionary:
	if not _by_tool.has(f):
		var m: = {}
		for e: Dictionary in HuntShop.book(f):
			if String(e.id) == "smoke" or m.has(int(e.tool)):
				continue
			m[int(e.tool)] = e
		_by_tool[f] = m
	return (_by_tool[f] as Dictionary).get(t, {})



static func sells(team: int, t: int) -> bool:
	return console() and not item_of(HuntSlots.team_faction(team), t).is_empty()






static func locked(cmd, t: int) -> String:
	var h = Hunt.i
	var me = seat_of(cmd)
	if me == null or h.shop == null:
		return "WATCHING"
	var e: = item_of(HuntSlots.team_faction(cmd.team), t)
	if e.is_empty():
		return "NOT FOR SALE"

	if h.defend != null:
		var dwhy: String = h.defend.why_not(me, e)
		if dwhy != "":
			return dwhy
	var why: String = h.shop.why_not(me, String(e.id))
	return "" if why == "NEEDS SUPPLY" else why



static func price(team: int, t: int) -> float:
	return float(item_of(HuntSlots.team_faction(team), t).get("price", 0))




static func seat_of(cmd):
	var h = Hunt.i
	if h == null or cmd == null:
		return null
	return h.player_at(PlayerColour.seat_of(int(cmd.team), int(cmd.force)))



static func _own(cmd) -> bool:
	var h = Hunt.i
	return h != null and int(cmd.team) == int(h.game.player_team) and int(cmd.force) == int(h.game.player_force)




static func buy(cmd, t: int) -> bool:
	var h = Hunt.i
	if h == null or not console():
		return false
	var e: = item_of(HuntSlots.team_faction(cmd.team), t)
	if e.is_empty():
		return false
	if not Net.puppet() and not _own(cmd):

		return String(h.buy_for(int(cmd.team), int(cmd.force), String(e.id), Vector3.INF)) == ""
	if String(h.buy(String(e.id))) != "":
		return false
	var me = h.me()
	var now: = float(h.clock)
	var road: bool = h.defend != null and me != null and bool(h.defend.by_road(me, e))
	var due: = now + (DefendArrive.ORDER_WAIT if road else DROP_S)
	if road:
		for row: Dictionary in _mine:
			if bool(row.road):
				due = maxf(due, float(row.due) + DefendArrive.ORDER_GAP)
	_mine.append({"tool": t, "t0": now, "due": due, "road": road})
	return true






static func cancel(cmd, t: int) -> bool:
	var h = Hunt.i
	if h == null or h.defend == null or not console():
		return false
	if Net.puppet():
		return _drop_mine(t) and bool(cmd._net_send("cancel_unit", [t]))
	var p = seat_of(cmd)
	var e: = item_of(HuntSlots.team_faction(int(cmd.team)), t)
	if p == null or e.is_empty() or h.game.supply == null or not h.defend.unbought(p, e):
		return false
	h.game.supply.credit(p.side, float(e.price))
	if _own(cmd):
		_drop_mine(t)
	PlayLog.note("CANCELLED", "%s taken back before it came on, %d supply back" % [String(e.name), int(e.price)])
	print("[hunt] %s took back %s (%d supply)" % [p.seat, String(e.id), int(h.shop.supply(p.side))])
	return true



static func _drop_mine(t: int) -> bool:
	for n in range(_mine.size() - 1, -1, -1):
		if int(_mine[n].tool) == t and bool(_mine[n].road):
			_mine.remove_at(n)
			return true
	return false




static func queue(t: int) -> Dictionary:
	var out: = {"count": 0, "front": false, "running": false, "progress": 0.0, "seconds": 0, "rate": 0.0}
	var h = Hunt.i
	if h == null:
		return out
	var now: = float(h.clock)
	for n in range(_mine.size() - 1, -1, -1):
		if float(_mine[n].due) <= now:
			_mine.remove_at(n)
	for row: Dictionary in _mine:
		if int(row.tool) != t:
			continue
		out.count = int(out.count) + 1
		var span: = maxf(float(row.due) - float(row.t0), 0.1)
		var pr: = clampf((now - float(row.t0)) / span, 0.0, 1.0)
		if not bool(out.front) or pr > float(out.progress):
			out.front = true
			out.running = true
			out.progress = pr
			out.seconds = ceili(float(row.due) - now)
			out.rate = 1.0 / span
	return out



static func dress(cmd, item: Dictionary) -> void :
	if not console():
		return
	var t: = int(item.get("tool", -1))
	var e: = item_of(HuntSlots.team_faction(cmd.team), t)
	if e.is_empty():
		return
	if String(e.id) == "ammo":
		item["name"] = "AMMO DROP"
		item["note"] = "A crate of ammunition by parachute, where your men are."
	item["was"] = int(e.price)
	item["queue"] = queue(t)







static func manpower(strip, team: int) -> void :
	var h = Hunt.i
	var me = h.me() if h != null else null
	if me == null or h.shop == null or h.slots == null:
		strip.set_manpower(0.0, 1.0, 0.0, 0.0, [], team, false)
		return
	var share: int = h.slots.cap(me.seat)
	strip.pays = false
	strip.set_manpower(float(maxi(share - int(h.shop.men_of(me)), 0)), float(share), 0.0, 0.0, [], team, true)



static func sidebar(game: Node):
	var cmd = game.get("command") if game != null else null
	var sb = cmd.get("_rts_sidebar") if cmd != null and is_instance_valid(cmd) else null
	return sb if sb != null and is_instance_valid(sb) else null



static func console_left(game: Node, vp_w: float) -> float:
	var cmd = game.get("command") if game != null else null
	if cmd == null or not is_instance_valid(cmd):
		return vp_w
	return vp_w - float(cmd.console_width())




static func radar(game: Node) -> RtsRadar:
	var sb = sidebar(game)
	if sb == null:
		return null
	for key: String in ["_expanded_radar", "_compact_radar"]:
		var rd = sb.get(key)
		if rd != null and is_instance_valid(rd) and rd is RtsRadar and (rd as RtsRadar).is_visible_in_tree():
			return rd
	return null







static func squad_on(hunt, p, tool: int, at: Vector3, rally: = Vector3.INF) -> Squad:
	var game = hunt.game
	var g: Vector3 = game._free_spot(at)
	var sq: Squad = game.spawn_squad_card(p.side, Vector3(g.x, 0.0, g.z), tool, rally if p.human() else Vector3.INF)
	if sq == null:
		return null
	hunt._own_squad(p, sq)
	sq.objective = sq.centre()
	if not p.human():

		sq.formed = false
		sq.callsign = 0
	elif sq.formed:

		sq.callsign = 0
		var n: int = SQUAD_NUMBERS.free_number(game, sq.team, SQUAD_NUMBERS.force_of(sq))
		sq.callsign = n
		sq.name = "%s_Squad_%d" % [Game.TEAM_NAME[sq.team % Game.TEAM_NAME.size()], n]
	return sq



static func squad_down(hunt, p, tool: int, spots: Array) -> void :
	if spots.is_empty():
		return
	var sq: = squad_on(hunt, p, tool, spots[0])
	if sq == null:
		return
	var men: Array = sq.alive()
	for k in men.size():
		var b = men[k].body
		if b != null and is_instance_valid(b) and k < spots.size():
			var g: Vector3 = hunt.game._free_spot(spots[k])
			b.global_position = Vector3(g.x, b.global_position.y, g.z)
			b.reset_physics_interpolation()
	sq.objective = sq.centre()
	if p.human():
		sq.order_move(sq.centre())
	elif p.general != null and is_instance_valid(p.general):
		p.general.take_in(p.side, men, [])
		hunt._hand_to(p)
	hunt.hud.feed_for(p, "YOUR %s IS DOWN" % String(CommandLayer.TOOL_NAME[tool]))
	print("[hunt] %s's %s (%d men) is down at (%.0f, %.0f)" % [p.seat, String(CommandLayer.TOOL_NAME[tool]), men.size(), 
		spots[0].x, spots[0].z])
