class_name NetSquadsTest
extends RefCounted


















static var on: = UserArgs.args.has("--nettest-squads")
const STAGE: = 4.0

const WANT: = 12

const SPARE: = 6

const STEP: = 7.0


static var _t: = 0.0
static var _staged: = false
static var _team: = -1
static var _bought: = 0
static var _card: = ""


static var _over: = false
static var _overs: = 0
static var _was_over: = false
static var _seen: = {}



static func summary(game: Node, team: int) -> Array:
	var made: = 0
	var none: = 0
	var calls: Array = []
	for sq in game.squads:
		if not is_instance_valid(sq) or not (sq is Squad) or not sq.formed or sq.team != team\
		or sq.alive().is_empty():
			continue
		made += 1
		if sq.callsign <= 0:
			none += 1
		calls.append(int(sq.callsign))
	calls.sort()
	return [made, none, calls]



static func host_tick(game: Node, delta: float) -> void :
	if _staged:
		_keep(game)
		return
	_t += delta
	if _t < STAGE:
		return
	_staged = true
	_team = 1 if UserArgs.args.has("--versus") else 0
	var cards: = preload("res://scripts/logistics/squad_cards.gd")

	var pick: = -1
	var size: = 1 << 30
	for i in cards.N:
		var tool: int = cards.tool_of(i)
		if tool == CommandLayer.Tool.SQ_SNIPERS or not cards.card_for_side(tool, Game.faction_of(_team)):
			continue
		var n: int = cards.roster_for(game, _team, i).size()
		if n > 0 and n < size:
			size = n
			pick = i
	if pick < 0:
		print("[nettest] host: squads: no card for side %d" % _team)
		return
	_card = String(cards.CARDS[pick])
	var home: Vector3 = game._home(_team)
	var guard: = 0
	while (summary(game, _team)[0] as int) < WANT and guard < WANT + SPARE:
		var at: = home + Vector3(STEP * float(guard % 4) - STEP * 1.5, 0.0, STEP * float(guard / 4) + 6.0)
		guard += 1
		if game.spawn_squad_card(_team, at, cards.tool_of(pick)) != null:
			_bought += 1
	_keep(game)
	var s: = summary(game, _team)
	print("[nettest] host: squads: bought %d '%s' squads for side %d: %d made, %d past the nine numbers %s" % [
		_bought, _card, _team, int(s[0]), int(s[1]), str(s[2])])


static func _keep(game: Node) -> void :
	for sq in game.squads:
		if not is_instance_valid(sq) or not (sq is Squad) or sq.team != _team or not sq.formed:
			continue
		for m in sq.alive():
			if m.body != null and is_instance_valid(m.body):
				m.body.hp = maxf(m.body.hp, 100000.0)



static func client_tick(game: Node) -> void :
	var over: = bool(game.match_over)
	if over and not _was_over:
		_overs += 1
	_was_over = over
	_over = _over or over
	var s: = summary(game, int(game.player_team))
	_seen = {"made": s[0], "none": s[1], "calls": s[2], "side": int(game.player_team)}


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["squads_t"] = {"seen": _seen, "over": _over, "overs": _overs}



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	if not _staged or _team < 0 or _bought == 0:
		print("[nettest] FAIL  squads: the host never bought the joiner's side its squads (staged %s, bought %d)" % [
			_staged, _bought])
		return 1
	var h: = summary(game, _team)
	var j: Dictionary = last.get("squads_t", {})
	var seen: Dictionary = j.get("seen", {})
	var j_calls: Array = seen.get("calls", [])
	var lines: = [
		[int(h[0]) >= WANT and int(h[1]) >= 1, "the host's side %d has %d made squads, %d past the nine numbers (%d '%s' bought)" % [
			_team, int(h[0]), int(h[1]), _bought, _card]], 
		[int(seen.get("side", -1)) == _team and int(seen.get("made", -1)) == int(h[0])
				and int(seen.get("none", -1)) == int(h[1]) and str(j_calls) == str(h[2]), 
			"...the joiner reads them as the host's: %d made (host %d), %d with no number (host %d), numbers %s (host %s)" % [
				int(seen.get("made", -1)), int(h[0]), int(seen.get("none", -1)), int(h[1]), str(j_calls), str(h[2])]], 
		[ not bool(j.get("over", true)), "...and the joiner's match never showed over under it (%d times; the host's over: %s)" % [
			int(j.get("overs", -1)), str(game.match_over)]], 
	]
	var fails: = 0
	for l in lines:
		print("[nettest] %s  squads: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
