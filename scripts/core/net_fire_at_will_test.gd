class_name NetFireAtWillTest
extends RefCounted















static var on: = UserArgs.args.has("--nettest-fireatwill")


static var _up_ms: = -1
static var _asked: = false
static var _seen = null
static var _side: = -1
static var _force: = -1



static func client_tick(game: Node) -> void :
	var c = game.get("campaign")
	if c == null or c.get("snap") == null:
		return
	var snap: Dictionary = c.snap
	if not (snap.get("fire_at_will") is Array):
		return
	if _up_ms < 0:
		_up_ms = Time.get_ticks_msec()
	_side = int(c.player_side)
	_force = int(c.player_force)
	if not _asked and Time.get_ticks_msec() - _up_ms >= 6000:
		_asked = true
		c.set_fire_at_will(true)
		print("[nettest] joiner: FIRE AT WILL switched on from the staff (side %d force %d)" % [_side, _force])
	_seen = (snap.fire_at_will as Array).duplicate()


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["fire_at_will"] = {"asked": _asked, "seen": _seen, "side": _side, "force": _force}



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	var c = game.get("campaign")
	var art = c.war.system("artillery") if c != null and c.get("war") != null and c.war != null else null
	if art == null or not CampaignArtillery.wait_on:
		print("[nettest] SKIP  fire at will: no guns' system on the host (not a campaign, --noartillery or --oldfreefire)")
		return 0
	var j: Dictionary = last.get("fire_at_will", {})
	var side: = int(j.get("side", -1))
	var force: = maxi(int(j.get("force", 0)), 0)
	var seen = j.get("seen")
	var shared: = side == int(c.player_side) and (CampaignUnit.forces_of(side) < 2 or force == int(c.player_force))
	var slot: = side * 2 + (clampi(force, 0, 1) if side >= 0 and CampaignUnit.forces_of(side) > 1 else 0)
	if side >= 0 and force >= 2 and CampaignUnit.forces_of(side) > 2:
		slot = 4 + side
	var on_host: bool = side >= 0 and bool(art.at_will(side, force))
	var host_own: bool = bool(art.at_will(int(c.player_side), int(c.player_force)))
	var told: = side >= 0 and slot < IndirectReach.will.size() and IndirectReach.will[slot] == 1
	var view: = seen is Array and (seen as Array).size() >= 2 and bool(seen[clampi(force, 0, (seen as Array).size() - 1)])
	var lines: = [
		[bool(j.get("asked", false)), "the joiner flicked its FIRE AT WILL on (side %d force %d)" % [side, force]], 
		[on_host, "...the host's war has it on for the joiner's seat"], 
		[shared or not host_own, "...and for him alone: the host's own guns still wait (%s%s)" % [
			"on" if host_own else "off", ", one switch shared" if shared else ""]], 
		[told, "...the host's battle told: the joiner's crews and racks look for their own (%s)" % str(IndirectReach.will)], 
		[view, "...and the joiner's map shows his own switch on (%s)" % str(seen)], 
	]
	var fails: = 0
	for l in lines:
		print("[nettest] %s  fire at will: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
