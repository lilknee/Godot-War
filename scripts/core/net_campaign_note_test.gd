class_name NetCampaignNoteTest
extends RefCounted












static var on: = UserArgs.args.has("--nettest-cnote")

const AFTER_MS: = 20000

static var _up_ms: = -1
static var _taken: = false
static var _got: = {}



static func client_tick(game: Node) -> void :
	var c = game.get("campaign")
	if _taken or c == null or c.get("note") == null or c.get("snap") == null or (c.snap as Dictionary).is_empty():
		return
	if _up_ms < 0:
		_up_ms = Time.get_ticks_msec()
	if Time.get_ticks_msec() - _up_ms < AFTER_MS:
		return
	_taken = true
	var ctx: Dictionary = c.note.context()
	c.note.sent_n += 1
	var path: String = c.note._save_war()
	var saved: = {}
	if path != "" and FileAccess.file_exists(path):
		var j = JSON.parse_string(FileAccess.get_file_as_string(path))
		if j is Dictionary:
			saved = {"joiner": bool((j as Dictionary).get("joiner", false)), "clock": float((j as Dictionary).get("clock", 0.0))}
		DirAccess.remove_absolute(path)
	_got = {"units": ctx.get("units", [0, 0]), "men": ctx.get("men", [0, 0]), "hulls": ctx.get("hulls", [0, 0]), 
		"war_clock": float(ctx.get("war_clock", 0.0)), "near": (ctx.get("near", []) as Array).size(), 
		"saved": saved}
	print("[nettest] joiner: a note's context taken: %s" % str(_got))


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["cnote"] = _got



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	var c = game.get("campaign")
	if c == null or c.get("war") == null:
		print("[nettest] SKIP  a joiner's note: not a campaign")
		return 0
	var j: Dictionary = last.get("cnote", {})
	var units: Array = j.get("units", [0, 0])
	var men: Array = j.get("men", [0, 0])
	var host_units: = [0, 0]
	for u in c.war.units:
		if not u.empty() and u.side >= 0 and u.side < 2:
			host_units[u.side] += 1
	var saved: Dictionary = j.get("saved", {})
	var lines: = [
		[ not j.is_empty(), "the joiner took a note's context (%s)" % str(j)], 

		[units.size() == 2 and int(units[0]) + int(units[1]) > 0, 
			"...it counts the units the host's snap has, %s (the host's war has %s at the end)" % [str(units), str(host_units)]], 
		[men.size() == 2 and int(men[0]) + int(men[1]) > 0, "...and their men, %s" % str(men)], 
		[float(j.get("war_clock", 0.0)) > 0.0, "...at the host's war clock, %.1f s, not 0" % float(j.get("war_clock", 0.0))], 
		[bool(saved.get("joiner", false)) and float(saved.get("clock", 0.0)) > 0.0, 
			"...and its war file holds the host's snap at %.1f s" % float(saved.get("clock", 0.0))], 
	]
	var fails: = 0
	for l in lines:
		print("[nettest] %s  a joiner's note: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
