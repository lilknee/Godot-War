class_name SandboxOrders
extends Node























var sb: Sandbox = null
var game: Game = null

var switched: = 0
var taken: = 0
var given_back: = 0


var _press_held: Array = []


func setup(s: Sandbox) -> void :
	sb = s
	game = s.game
	name = "SandboxOrders"




func can_switch() -> bool:
	if sb == null or game == null or not sb.fighting() or Net.puppet() or game.cfg.spectator:
		return false
	var cl = game.command
	return cl != null and is_instance_valid(cl) and not cl.spectating and sides().size() > 1



func sides() -> Array:
	var out: Array = []
	if game == null or game.cfg == null:
		return out
	for t in game.cfg.teams:
		if t == game.player_team or not game.human_team(t):
			out.append(t)
	return out



func side() -> int:
	var cl = game.command if game != null else null
	return int(cl.team) if cl != null and is_instance_valid(cl) else (game.player_team if game != null else 0)



func switch(to: = -1) -> void :
	if not can_switch():
		return
	var cl: CommandLayer = game.command
	var list: = sides()
	if to < 0:
		to = int(list[(list.find(cl.team) + 1) % list.size()])
	if to == cl.team or not list.has(to):
		return
	cl.release_stuck_input()
	cl.select_units([], [], false)
	cl.selected = -1
	cl.team = to
	cl.force = game.player_force if to == game.player_team else 0
	switched += 1



func _generals(t: int) -> bool:
	var gen = sb.general if sb != null else null
	return gen != null and is_instance_valid(gen) and gen.sides.has(t)


func _input(e: InputEvent) -> void :
	if not can_switch() or not _generals(side()):
		return
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
		if e.pressed:
			_press_held = _held() if get_viewport().gui_get_hovered_control() == null else []
		elif get_viewport().gui_get_hovered_control() == null or not _press_held.is_empty():

			call_deferred("take_held")
	elif e is InputEventKey and e.pressed and not e.echo\
	and (e as InputEventKey).keycode == KEY_BACKSPACE:

		give_back(_held())



func _held() -> Array:
	var squads: Array = []
	var hulls: Array = []
	var cl = game.command
	if cl == null or not is_instance_valid(cl):
		return [squads, hulls]
	for m in cl.selected_men:
		if is_instance_valid(m) and m.squad != null and is_instance_valid(m.squad)\
		and not squads.has(m.squad):
			squads.append(m.squad)
	if cl.squad_held:
		var sq = cl.selected_squad()
		if sq != null and not squads.has(sq):
			squads.append(sq)
	for v in cl.selected_vehicles:
		if is_instance_valid(v) and not v.dead:
			hulls.append(v)
	return [squads, hulls]



func take_held() -> void :
	var gen = sb.general if sb != null else null
	var pressed: = _press_held
	_press_held = []
	if gen == null or not is_instance_valid(gen) or not _generals(side()):
		return
	var h: = _held()
	if pressed.size() == 2:
		for k in 2:
			for u in pressed[k]:
				if is_instance_valid(u) and not (h[k] as Array).has(u):
					(h[k] as Array).append(u)
	for sq in h[0]:
		var id: int = sq.get_instance_id()
		if not gen.in_hand.has(id):
			taken += 1
		gen.in_hand[id] = "hand"
	for v in h[1]:
		var id: int = v.get_instance_id()
		if String(gen.in_hand.get(id, "")) != "hand":
			taken += 1
		gen.in_hand[id] = "hand"
		SquadBook.detach_hull(game, v)




func give_back(held: Array) -> void :
	var gen = sb.general if sb != null else null
	if gen == null or not is_instance_valid(gen):
		return
	for list in held:
		for u in list:
			if not is_instance_valid(u):
				continue
			var id: int = u.get_instance_id()
			if String(gen.in_hand.get(id, "")) != "hand":
				continue
			if u is Vehicle and SandboxTest.ai_off(u):
				gen.in_hand[id] = "off"
			else:
				gen.in_hand.erase(id)
			_forget(gen, id)
			given_back += 1




func give_all_back() -> void :
	var gen = sb.general if sb != null else null
	if gen == null or not is_instance_valid(gen):
		return
	for id in gen.in_hand.keys():
		if String(gen.in_hand[id]) != "hand":
			continue
		var u = instance_from_id(id)
		if u is Vehicle and is_instance_valid(u):
			var v: = u as Vehicle
			v.cancel_orders()
			if SandboxTest.ai_off(v):
				gen.in_hand[id] = "off"
				_forget(gen, id)
				given_back += 1
				continue
			v.player = false
		gen.in_hand.erase(id)
		_forget(gen, id)
		given_back += 1



func in_hand_count() -> int:
	var gen = sb.general if sb != null else null
	if gen == null or not is_instance_valid(gen):
		return 0
	var n: = 0
	for id in gen.in_hand:
		if String(gen.in_hand[id]) == "hand":
			n += 1
	return n



func in_hand(u) -> bool:
	var gen = sb.general if sb != null else null
	return gen != null and is_instance_valid(gen) and is_instance_valid(u)\
	and String(gen.in_hand.get(u.get_instance_id(), "")) == "hand"



static func _forget(gen, id: int) -> void :
	for t in gen.sides:
		var sd = gen.sides[t]
		sd.given.erase(id)
		sd.jobs.erase(id)
		sd.drove.erase(id)
		sd.roles.erase(id)
