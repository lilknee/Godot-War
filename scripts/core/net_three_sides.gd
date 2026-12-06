class_name NetThreeSides
extends NetPart

















const KIND_STATE: = 62

const EVERY_MS: = 500

var _sent_at: = -1000000
var _sent_stamp: = -1

var _t_states: = 0


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000
	_sent_stamp = -1


func reset_client() -> void :
	_t_states = 0


func host_pack(b: StreamPeerBuffer) -> int:
	if not ThreeSides.active(game):
		return 0
	var now: = Time.get_ticks_msec()
	var changed: = ThreeSides.stamp != _sent_stamp

	if ThreeSides.out.is_empty() and not changed:
		return 0
	if not changed and now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	_sent_stamp = ThreeSides.stamp
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	pack(b)
	return 1



static func pack(b: StreamPeerBuffer) -> void :
	b.put_u8(ThreeSides.order.size())
	for t in ThreeSides.order:
		var e: Array = ThreeSides.out[t]
		b.put_u8(t)
		b.put_float(float(e[1]))
		b.put_utf8_string(String(e[0]))


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var n: = b.get_u8()
	for _i in n:
		var t: = b.get_u8()
		var clock: = b.get_float()
		var why: = b.get_utf8_string()
		if not ThreeSides.is_out(t):
			ThreeSides.knock_out(game, t, why, clock)
	_t_states += 1




func test_report(r: Dictionary) -> void :
	if not ThreeSides.active(game):
		return
	var names: Array = []
	for t in int(game.cfg.teams):
		names.append(String(Game.TEAM_NAME[t]))
	r["three"] = {"teams": int(game.cfg.teams), "names": names, "factions": Game.factions.duplicate(), 
		"me": int(game.player_team), "out": ThreeSides.order.duplicate(), "states": _t_states, 
		"spawns": game.arena.spawns.size() if game.arena != null else 0, 
		"watching": game.command != null and bool(game.command.get("out_watching"))}


func test_finish(last: Dictionary) -> int:
	if not ThreeSides.active(game):
		return 0
	var tr: Dictionary = last.get("three", {})
	if tr.is_empty():
		return ng._test_check(false, "THREE SIDES: the joiner's report holds no three-sided match")
	var fails: = 0
	var names: Array = []
	for t in int(game.cfg.teams):
		names.append(String(Game.TEAM_NAME[t]))
	fails += ng._test_check(int(tr.get("teams", 0)) == int(game.cfg.teams) and tr.get("names", []) == names
			and tr.get("factions", []) == Game.factions, 
		"THREE SIDES: the joiner's match is the host's three (%s; the joiner's %s)" % [" v ".join(names), 
			" v ".join(tr.get("names", []))])
	fails += ng._test_check(int(tr.get("spawns", 0)) == (game.arena.spawns.size() if game.arena != null else -1), 
		"THREE SIDES: the joiner's map has the host's three starts (%d)" % int(tr.get("spawns", 0)))
	var me: = int(tr.get("me", -1))
	fails += ng._test_check(me >= 0 and me < int(game.cfg.teams) and me != int(game.player_team) or not bool(game.cfg.versus), 
		"THREE SIDES: the joiner commands a side of its own (side %d, %s; the host side %d)" % [me, 
			names[me] if me >= 0 and me < names.size() else "?", int(game.player_team)])
	fails += ng._test_check(tr.get("out", []) == ThreeSides.order, 
		"THREE SIDES: the joiner's sides out are the host's (%s against %s)" % [str(tr.get("out", [])), str(ThreeSides.order)])
	if not ThreeSides.order.is_empty():
		fails += ng._test_check(int(tr.get("states", 0)) >= 1, 
			"THREE SIDES: the table reached the joiner (%d states)" % int(tr.get("states", 0)))
	return fails
