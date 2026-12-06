class_name MatchSeats
extends RefCounted








































const MOST_SIDES: = 6
const MOST_SEATS: = 3

const MOST_PLAYERS: = 6


const LAYOUTS: Array[Vector2i] = [Vector2i(2, 2), Vector2i(2, 1), Vector2i(2, 3), Vector2i(3, 1), Vector2i(3, 2), 
	Vector2i(6, 1)]

const FIRST: = Vector2i(2, 2)

static var on: bool = not UserArgs.args.has("--oldseats")

static var allies_on: bool = UserArgs.args.has("--seatallies")



static func valid(sides: int, seats: int) -> bool:
	return sides >= 2 and sides <= MOST_SIDES and seats >= 1 and seats <= MOST_SEATS\
	and sides * seats <= MOST_PLAYERS



static func fit(sides: int, seats: int) -> Vector2i:
	var s: = clampi(sides, 2, MOST_SIDES)
	var k: = clampi(seats, 1, MOST_SEATS)
	while s * k > MOST_PLAYERS and k > 1:
		k -= 1
	return Vector2i(s, k)



static func word(sides: int, seats: int) -> String:
	var parts: = PackedStringArray()
	for _k in maxi(sides, 2):
		parts.append(str(maxi(seats, 1)))
	return "v".join(parts)



static func next(now: Vector2i) -> Vector2i:
	var at: = LAYOUTS.find(now)
	return LAYOUTS[(at + 1) % LAYOUTS.size()]



static func from_text(text: String) -> Vector2i:
	var t: = text.strip_edges().to_lower()
	if t.get_slice_count("x") == 2 and t.get_slice("x", 0).is_valid_int() and t.get_slice("x", 1).is_valid_int():
		var s: = int(t.get_slice("x", 0))
		var k: = int(t.get_slice("x", 1))
		if valid(s, k):
			return Vector2i(s, k)
	return FIRST


static func to_text(lay: Vector2i) -> String:
	return "%dx%d" % [lay.x, lay.y]



static func seat_name(side: int, place: int) -> String:
	var keys: Array = PlayerColour.TEAM_KEYS
	return "%s%d" % [String(keys[clampi(side, 0, keys.size() - 1)]), place + 1]



static func seat_side(seat: String) -> int:
	if seat.length() < 2 or not seat.substr(1).is_valid_int():
		return -1
	return (PlayerColour.TEAM_KEYS as Array).find(seat.left(1))



static func seat_place(seat: String) -> int:
	return maxi(int(seat.substr(1)) - 1, 0)



static func seats(sides: int, per_side: int) -> Array[String]:
	var out: Array[String] = []
	for s in clampi(sides, 2, MOST_SIDES):
		for k in clampi(per_side, 1, MOST_SEATS):
			out.append(seat_name(s, k))
	return out





static func armies(sides: int, ours: int, theirs: int) -> Array:
	var n: int = Faction.NAME.size()
	var a: = clampi(ours, 0, n - 1)
	var b: = clampi(theirs, 0, n - 1)
	if sides <= 2:
		return [a, b]
	if b == a:
		b = (a + 1) % n
	var c: = Faction.third_of(a, b)
	var ring: = [a, b, c]
	var out: Array = []
	for s in sides:
		out.append(int(ring[s % 3]))
	return out













static func book(sides: int, per_side: int, people: Dictionary, fill: bool) -> Dictionary:
	var n: = clampi(sides, 2, MOST_SIDES)
	var k: = clampi(per_side, 1, MOST_SEATS)


	if fill and not allies_on:
		for seat in people:
			if bool(people[seat]):
				fill = false
				break


	var most: = 1
	var sat: Array = []
	for s in n:
		var here: Array[int] = []
		for f in k:
			if bool(people.get(seat_name(s, f), false)):
				here.append(f)
		sat.append(here)
		most = maxi(most, here.size())
	var forces: Array = []
	var humans: Array = []
	var ai: Array = []
	var place: = {}
	var general: Array[String] = []
	for s in n:
		var here: Array[int] = sat[s]
		var in_play: Array[int] = []
		if fill:
			for f in k:
				in_play.append(f)
		elif here.is_empty():
			for f in mini(most, k):
				in_play.append(f)
		else:
			in_play = here.duplicate()
		var mask: = 0
		for i in in_play.size():
			var seat: = seat_name(s, in_play[i])
			place[seat] = i
			if not here.has(in_play[i]):
				mask |= 1 << i
				general.append(seat)
		forces.append(maxi(in_play.size(), 1))
		humans.append( not here.is_empty())
		ai.append(mask)
	return {"forces": forces, "humans": humans, "ai": ai, "place": place, "general": general}




static func seat_session(s: Net, b: Dictionary, my_seat: String) -> void :
	if s == null:
		return
	s.human_sides = (b.humans as Array).duplicate()
	s.side_forces = (b.forces as Array).duplicate()
	s.ai_forces = (b.ai as Array).duplicate()
	if my_seat != "" and (b.place as Dictionary).has(my_seat):
		s.my_team = seat_side(my_seat)
		s.my_force = int(b.place[my_seat])







static var _stood_in: = false


static func seat_offline(g) -> void :
	var s: = Net.session
	if s == null or g == null or g.get("cfg") == null:
		return
	if Net.role != Net.Role.OFF:
		_stood_in = false
		return



	if not s.seat_place.is_empty() and not _stood_in:
		return
	var c: MatchConfig = g.cfg
	if not on or c.backdrop or int(c.side_seats) <= 0 or not c.is_rts_like():
		if _stood_in:
			_stood_in = false
			s.human_sides = []
			s.side_forces = []
			s.ai_forces = []
			s.seat_place = {}
			s.my_team = -1
			s.my_force = 0
		return
	var nobody: bool = bool(c.spectator) or UserArgs.args.has("--duel")
	var mine: = "" if nobody else seat_name(0, 0)
	var people: = {}
	if mine != "":
		people[mine] = true


		for st: String in shell_joiners(Vector2i(int(c.teams), int(c.side_seats))):
			people[st] = true

	var b: = book(int(c.teams), int(c.side_seats), people, bool(c.seat_fill) or nobody)
	s.my_team = -1
	s.my_force = 0
	seat_session(s, b, mine)
	s.seat_place = (b.place as Dictionary).duplicate()
	_stood_in = true
	print("[seats] %s: forces %s, people %s, the general's seats %s" % [word(int(c.teams), int(c.side_seats)), 
		str(b.forces), str(b.humans), str(b.general)])




static func general_holds(g, team: int, force: int) -> bool:
	if g == null or not g.has_method(&"human_team") or not bool(g.human_team(team)):
		return true
	return ai_mask(team) & (1 << maxi(force, 0)) != 0



static func ai_mask(team: int) -> int:
	var s: = Net.session
	if s == null or team < 0 or team >= s.ai_forces.size():
		return 0
	return int(s.ai_forces[team])



static func shared_with_general(g, team: int) -> bool:
	return g != null and g.has_method(&"human_team") and bool(g.human_team(team)) and ai_mask(team) != 0





static func shell_joiners(lay: Vector2i) -> Array[String]:
	var out: Array[String] = []
	var args: = UserArgs.args
	var hosts: = args.has("--host")
	for a: String in args:
		hosts = hosts or (a.begins_with("--nettest") and a != "--nettest-child")
	if not hosts or args.has("--nettest-child") or lay.x < 2:
		return out
	for a: String in args:
		if a.begins_with("--netseats="):
			for part in a.get_slice("=", 1).split(",", false):
				if seat_side(part) >= 0 and seat_side(part) < lay.x and seat_place(part) < lay.y and part != "w1"\
				and not out.has(part):
					out.append(part)
	if out.is_empty():
		out.append("e1" if args.has("--versus") or lay.y < 2 else "w2")
	return out



static func shell_layout() -> Vector2i:
	for a: String in UserArgs.args:
		if a.begins_with("--seats="):
			var t: = a.get_slice("=", 1).to_lower()
			if t.get_slice_count("x") == 2:
				var s: = int(t.get_slice("x", 0))
				var k: = int(t.get_slice("x", 1))
				if valid(s, k):
					return Vector2i(s, k)
	return Vector2i.ZERO
