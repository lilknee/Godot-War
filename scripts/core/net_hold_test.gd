class_name NetHoldTest
extends RefCounted





static var on: = UserArgs.args.has("--nettest-hold")
static var _begun: = false
static var _clock0: = 0.0
static var _released: = false
static var _after_t: = 0.0


static func host_tick(game: Node, delta: float) -> void :
	if not on or game.get("net_game") == null:
		return
	var ng = game.net_game
	if not _begun:
		_begun = true
		ng._lobby_seats_wanted = 1
		ng.lobby_wait()
		_clock0 = float(game.get("match_clock")) if game.get("match_clock") != null else float(Time.get_ticks_msec())
		print("[nettest] the match is held for one joiner (tree paused %s)" % str(game.get_tree().paused))
		return
	if not _released:
		if ng.lobby_waiting():
			return
		_released = true
		var live: = 0
		for id in Net.session.clients:
			if Net.session.clients[id].stage == Net.Stage.LIVE:
				live += 1
		print("[nettest] %s  the hold let go with the joiner in (%d live)" % ["PASS" if live >= 1 else "FAIL", live])
		print("[nettest] %s  the tree runs again" % ("PASS" if not game.get_tree().paused else "FAIL"))
		return
	_after_t += delta
