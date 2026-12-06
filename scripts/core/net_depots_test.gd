class_name NetDepotsTest
extends RefCounted













static var on: = UserArgs.args.has("--nettest-depots")


static var _t: = 0.0
static var _staged: = false
static var _blown_at: = -1.0
static var _fuel: = -1
static var _dump: = -1
static var _blasts0: = 0
static var _host: = {}
static var _blasts: = 0

static var _seen: = {}


static func _depots(game: Node):
	var c = game.get("campaign")
	if c == null or c.get("war") == null or c.war == null:
		return null
	return c.war.system("depots")



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	var dp = _depots(game)
	if dp == null or (dp.depots as Array).is_empty():
		return
	if not _staged:
		if _t < 6.0:
			return
		_staged = true
		for d in dp.depots:
			if int(d.kind) == CampaignDepots.Kind.FUEL and _fuel < 0:
				_fuel = int(d.id)
			elif int(d.kind) == CampaignDepots.Kind.AMMO and _dump < 0:
				_dump = int(d.id)
		print("[nettest] host: the depots staged: fuel depot %d held by 1, ammo dump %d by 0" % [_fuel, _dump])
	for d in dp.depots:
		if int(d.id) == _fuel or (int(d.id) == _dump and not bool(d.get("destroyed", false))):
			d.holder = 1 if int(d.id) == _fuel else 0
			d.taking = -1
			d.clock = 0.0
	if _blown_at < 0.0 and _t >= 14.0 and _dump >= 0:
		var rep: = OneMapDepots.report()
		if rep.has(_dump):
			_blown_at = _t
			_blasts0 = int(game.net_game.sent_blasts)
			var a: Array = rep[_dump]
			var at: = Vector3(float(a[0]), 1.0, float(a[1]))
			for k in 3:
				game.on_explosion(at + Vector3(float(k) * 2.0 - 2.0, 0.0, 0.0), 1, Vector3.UP, 2.0, 
					ExplosionFX.Kind.AIR_BOMB)
			print("[nettest] host: three bombs on the dump at %.0f s" % _t)
	_host = OneMapDepots.report()
	if _blown_at >= 0.0:
		_blasts = int(game.net_game.sent_blasts) - _blasts0



static func client_tick(_game: Node) -> void :
	_seen = OneMapDepots.report()


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["depots"] = _seen



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	if not _staged or _host.is_empty():
		print("[nettest] SKIP  the depots: none built on the host (not ONE MAP, or --noonemapdepots)")
		return 0
	var j: Dictionary = last.get("depots", {})
	var same_place: = j.size() == _host.size()
	var same_boxes: = same_place


	var shift: = 0
	var shift_known: = false
	for id in _host:
		var h: Array = _host[id]
		var o: Array = j.get(id, j.get(str(id), []))
		if o.size() < 6:
			same_place = false
			same_boxes = false
			continue
		if Vector2(float(h[0]), float(h[1])).distance_to(Vector2(float(o[0]), float(o[1]))) > 0.5\
		or int(h[2]) != int(o[2]):
			same_place = false
		var hb: Array = h[4]
		var ob: Array = o[4]
		if hb.size() != ob.size():
			same_boxes = false
			continue
		for k in hb.size():
			var d: = int(hb[k]) - int(ob[k])
			if not shift_known:
				shift = d
				shift_known = true
			elif d != shift:
				same_boxes = false
	var jf: Array = j.get(_fuel, j.get(str(_fuel), []))
	var jd: Array = j.get(_dump, j.get(str(_dump), []))
	var hd: Array = _host.get(_dump, [])
	var held: = jf.size() >= 6 and int((jf[5] as Array)[0]) == 1
	var wrecked: = jd.size() >= 6 and bool(jd[3]) and (jd[4] as Array).is_empty()
	var host_wrecked: = hd.size() >= 6 and bool(hd[3])
	var chain: = DumpChain.BURSTS.size() + DumpChain.POPS
	var lines: = [
		[same_place, "the joiner built the host's depots, each where the host's stands (%d; host %d)" % [
			j.size(), _host.size()]], 
		[same_boxes, "...with the host's box ids, depot for depot (host %s%s)" % [str(_host.values().map(
			func(a): return (a[4] as Array).size())), "" if shift == 0 else "; the joiner's all %d below the host's: the boxes it lacks from before them" % shift]], 
		[held, "the fuel depot's flag in its holder's colours on the joiner (%s)" % (str(jf[5]) if jf.size() >= 6
			else "not built")], 
		[host_wrecked and wrecked, "the blown dump a crater on the joiner, its boxes gone (host %s, joiner %s)" % [
			str(host_wrecked), str(jd[3]) if jd.size() >= 6 else "not built"]], 
		[_blasts >= 3 + chain, "...and its chain on the wire: %d explosions sent from the bombs on (3 + %d owed)" % [
			_blasts, chain]], 
	]
	var fails: = 0
	for l in lines:
		print("[nettest] %s  the depots: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
