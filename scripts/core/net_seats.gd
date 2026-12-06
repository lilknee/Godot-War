class_name NetSeats
extends NetPart



















const KIND_STATE: = 63

const EVERY_MS: = 2000

var _sent_at: = -1000000
var _sent_sig: = ""

var _t_states: = 0


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000
	_sent_sig = ""


func reset_client() -> void :
	_t_states = 0



func _on() -> bool:
	return game != null and game.cfg != null and int(game.cfg.side_seats) > 0 and MatchSeats.on\
	and not game.cfg.backdrop


static func _sig(s: Net) -> String:
	return "%s|%s|%s" % [str(s.human_sides), str(s.side_forces), str(s.ai_forces)]


func host_pack(b: StreamPeerBuffer) -> int:
	var s: = Net.session
	if s == null or not _on():
		return 0
	var now: = Time.get_ticks_msec()
	var sig: = _sig(s)
	if sig == _sent_sig and now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	_sent_sig = sig
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	var n: int = int(game.cfg.teams)
	b.put_u8(n)
	for t in n:
		b.put_u8(1 if t < s.human_sides.size() and bool(s.human_sides[t]) else 0)
		b.put_u8(clampi(int(s.side_forces[t]) if t < s.side_forces.size() else 1, 1, 255))
		b.put_u8(clampi(int(s.ai_forces[t]) if t < s.ai_forces.size() else 0, 0, 255))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var n: = b.get_u8()
	var humans: Array = []
	var forces: Array = []
	var ai: Array = []
	for _i in n:
		humans.append(b.get_u8() != 0)
		forces.append(int(b.get_u8()))
		ai.append(int(b.get_u8()))
	var s: = Net.session
	if s != null:
		s.human_sides = humans
		s.side_forces = forces
		s.ai_forces = ai
	_t_states += 1






func _colours() -> Array:
	var out: Array = []
	var s: = Net.session
	for t in int(game.cfg.teams):
		var n: int = maxi(int(s.side_forces[t]) if s != null and t < s.side_forces.size() else 1, 1)
		for f in n:
			out.append(Game.force_accent(t, f).to_html(false))
	return out


func test_report(r: Dictionary) -> void :
	if not _on():
		return
	var s: = Net.session
	var names: Array = []
	for t in int(game.cfg.teams):
		names.append(String(Game.TEAM_NAME[t]))
	r["seats"] = {"teams": int(game.cfg.teams), "per": int(game.cfg.side_seats), "names": names, 
		"factions": Game.factions.duplicate(), "me": int(game.player_team), "my_force": int(game.player_force), 
		"humans": s.human_sides.duplicate() if s != null else [], "forces": s.side_forces.duplicate() if s != null else [], 
		"ai": s.ai_forces.duplicate() if s != null else [], "states": _t_states, "colours": _colours(), 
		"spawns": game.arena.spawns.size() if game.arena != null else 0, 
		"purses": game.supply.purses_of(int(game.player_team)).size() if game.supply != null else 0}


func test_finish(last: Dictionary) -> int:
	if not _on():
		return 0
	var tr: Dictionary = last.get("seats", {})
	if tr.is_empty():
		return ng._test_check(false, "THE SEATS: the joiner's report holds no layout")
	var s: = Net.session
	var fails: = 0
	var names: Array = []
	for t in int(game.cfg.teams):
		names.append(String(Game.TEAM_NAME[t]))
	var word: = MatchSeats.word(int(game.cfg.teams), int(game.cfg.side_seats))
	fails += ng._test_check(int(tr.get("teams", 0)) == int(game.cfg.teams) and int(tr.get("per", 0)) == int(game.cfg.side_seats)
			and tr.get("names", []) == names and tr.get("factions", []) == Game.factions, 
		"THE SEATS: the joiner's match is the host's layout (%s, %s; the joiner's %s)" % [word, " v ".join(names), 
			" v ".join(tr.get("names", []))])
	fails += ng._test_check(int(tr.get("spawns", 0)) == (game.arena.spawns.size() if game.arena != null else -1)
			and int(tr.get("spawns", 0)) == int(game.cfg.teams), 
		"THE SEATS: the joiner's map has the host's starts, one a side (%d)" % int(tr.get("spawns", 0)))

	var want_team: = -2
	var want_force: = -2
	for c in s.clients:
		if s.clients[c].has("team"):
			want_team = int(s.clients[c].team)
			want_force = int(s.clients[c].get("force", 0))
			break
	var me: = int(tr.get("me", -1))
	var mf: = int(tr.get("my_force", -1))
	fails += ng._test_check(me == want_team and mf == want_force and not (me == int(game.player_team) and mf == int(game.player_force)), 
		"THE SEATS: the joiner sits in the seat the host gave it, and it is not the host's (side %d seat %d; the host gave %d / %d, the host itself %d / %d)" % [
			me, mf, want_team, want_force, int(game.player_team), int(game.player_force)])
	fails += ng._test_check(tr.get("humans", []) == s.human_sides and tr.get("forces", []) == s.side_forces
			and tr.get("ai", []) == s.ai_forces, 
		"THE SEATS: the joiner's seat table is the host's (people %s, seats a side %s, the general's %s)" % [
			str(s.human_sides), str(s.side_forces), str(s.ai_forces)])
	fails += ng._test_check(int(tr.get("states", 0)) >= 1, "THE SEATS: the table reached the joiner (%d states)" % int(tr.get("states", 0)))
	var mine: = _colours()
	var apart: = {}
	for c in mine:
		apart[c] = true
	fails += ng._test_check(tr.get("colours", []) == mine and apart.size() == mine.size(), 
		"THE SEATS: every seat in play has its colour on the joiner as on the host, none twice (%d seats, %d colours)" % [mine.size(), apart.size()])
	var forces_here: int = maxi(int(s.side_forces[me]) if me >= 0 and me < s.side_forces.size() else 1, 1)
	fails += ng._test_check(int(tr.get("purses", 0)) == (forces_here if forces_here > 1 else 0), 
		"THE SEATS: the joiner's side has a purse a seat (%d purses for %d seats)" % [int(tr.get("purses", 0)), forces_here])
	return fails
