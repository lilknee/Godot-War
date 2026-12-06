class_name NetFrontSightTest
extends RefCounted















static var on: = UserArgs.args.has("--nettest-frontsight")
const FRONT_SIGHT: = preload("res://scripts/modes/front_line_sight.gd")


static var _t: = 0.0
static var _staged: = false
static var _uid: = -1
static var _jt: = -1
static var _men: = 0
static var _host_seen: = false

static var _band = null

static var _since: = {}
static var _in: = 0
static var _hidden: = 0
static var _hid_note: = ""
static var _known: = {}



static func host_tick(game: Node, delta: float) -> void :
	var c = game.get("campaign")
	if c == null or c.war == null or c.live < 0:
		return
	if _staged:
		var k = (c.war.known[_jt] as Dictionary).get(_uid)
		if k != null and bool(k.get("seen", false)):
			_host_seen = true
		if _men == 0:
			_men = (c._men_of.get(_uid, []) as Array).size()
		return
	_t += delta
	if _t < 6.0 or Net.session == null:
		return
	for id in Net.session.clients:
		_jt = game.net_game.team_of_peer(id)
		break
	if _jt < 0:
		return
	_staged = true
	var w = c.war
	var sgn: = 1.0 if _jt == 0 else -1.0
	var best: = Vector2.INF
	var best_d: = -1.0
	for j in w.crows:
		for i in w.ccols:
			if w.own[j * w.ccols + i] * sgn < 0.9:
				continue
			var at: = Vector2((float(i) + 0.5) * CampaignWar.CELL, (float(j) + 0.5) * CampaignWar.CELL)
			var l: Vector3 = c.front.local_of(c.live, at)
			var d: = INF
			for s in game.soldiers:
				if is_instance_valid(s) and not s.dead and int(s.team) == _jt:
					d = minf(d, Vector2(s.global_position.x - l.x, s.global_position.z - l.z).length())
			if d > best_d:
				best_d = d
				best = at
	if best == Vector2.INF:
		print("[nettest] host: THE FRONT LINE IN SIGHT: no ground of side %d to stage on" % _jt)
		return
	var bk: = CampaignBook.i()
	var u: CampaignUnit = w.add_unit_def(1 - _jt, bk.unit_index("rifles"), w._clamp(best))
	u.held = true
	_uid = u.id
	print("[nettest] host: THE FRONT LINE IN SIGHT: side %d's rifles (unit %d) on side %d's ground at %s, %.0f m from any man of his" % [
		1 - _jt, _uid, _jt, str(best.round()), best_d])



static func client_tick(game: Node) -> void :
	var c = game.get("campaign")
	if c == null or c.live < 0 or game.get("fog") == null:
		return
	var team: int = game.player_team
	if _band == null:
		_band = FRONT_SIGHT.new(team)
	if not _band.from_snap(c):
		return
	for id in (c.snap.get("known", {}) as Dictionary):
		if bool((c.snap.known[id] as Dictionary).get("seen", false)):
			_known[int(id)] = true
	var now: = float(Time.get_ticks_msec()) * 0.001
	var o: Vector2 = c.front.centre_of(c.live)
	var still: = {}
	for s in game.soldiers:
		if not is_instance_valid(s) or s.retired or s.dead or int(s.team) == team or s.below or s.bay_hidden:
			continue
		var p: Vector3 = s.global_position
		if not _band.covers(Vector2(p.x + o.x, p.z + o.y), FRONT_SIGHT.BAND - 15.0):
			continue
		var id: int = s.get_instance_id()
		var t0: float = float(_since.get(id, now))
		still[id] = t0
		if now - t0 < 0.4:
			continue
		_in += 1
		if not s.visible:
			_hidden += 1
			if _hid_note == "":
				_hid_note = "%s at %s" % [s.name, str(Vector2(p.x + o.x, p.z + o.y).round())]
	_since = still


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["frontsight"] = {"in": _in, "hidden": _hidden, "note": _hid_note, "known": _known.keys()}



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	if not _staged or _uid < 0:
		print("[nettest] SKIP  THE FRONT LINE IN SIGHT: nothing staged on the host (not a campaign, or the joiner never came)")
		return 0
	var j: Dictionary = last.get("frontsight", {})
	var lines: = [
		[_men > 0, "an enemy section put down on the joiner's ground (unit %d, %d men)" % [_uid, _men]], 
		[_host_seen, "...known to the joiner's side on the host as seen (its map's live piece, the truth both sides read)"], 
		[int(j.get("in", 0)) > 0 and int(j.get("hidden", -1)) == 0, 
			"...the enemy on his ground or inside 100 m of his line drawn by the joiner's fog: %d man-ticks there, %d left out%s"
			%[int(j.get("in", 0)), int(j.get("hidden", -1)), (" (first: %s)" % String(j.get("note", ""))) if int(j.get("hidden", 0)) > 0 else ""]], 
		[(j.get("known", []) as Array).has(_uid), "...and a live piece on the joiner's map (his copy's known has unit %d seen)" % _uid], 
	]
	var fails: = 0
	for l in lines:
		print("[nettest] %s  THE FRONT LINE IN SIGHT: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
