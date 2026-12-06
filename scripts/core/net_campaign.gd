class_name NetCampaign
extends RefCounted





























const SNAP_EVERY: = 1.0
const VIEW_EVERY: = 0.5

const VIEW_STALE_MS: = 4000

var ng: NetGame = null
var game: Game = null
var _snap_t: = 0.0

var _sent_hash: = {}
var _view_t: = 0.0

var _test_trained: = false
var _test_t: = 0.0



func _cheapest_def(side: int) -> String:
	var bk: = CampaignBook.i()
	var pick: = ""
	var best: = 1000000000000.0
	for id in bk._unit_at:
		var d: Dictionary = bk.unit(int(bk._unit_at[id]))
		if not d.has("cost") or not CampaignBook.side_may(d, side):
			continue
		var cst: = float((d.cost as Dictionary).get("supply", 1000000000000.0))
		if cst < best:
			best = cst
			pick = String(id)
	return pick
var views: = {}

var snaps_out: = 0
var bytes_out: = 0
var largest: = 0
var snaps_in: = 0
var submits_in: = 0

var kinds_in: = {}


func setup(n: NetGame) -> void :
	ng = n
	game = n.game
	var s: = Net.session
	s.handlers[Net.Msg.CAMP] = _on_camp
	s.handlers[Net.Msg.CSUB] = _on_csub
	s.handlers[Net.Msg.VIEW] = _on_view




static func offered(c: MatchConfig) -> bool:
	return c != null and c.mode == MatchConfig.Mode.CAMPAIGN and c.campaign_start == "onemap"


func campaign() -> Campaign:
	if game == null or game.campaign == null or game.campaign.war == null:
		return null
	return game.campaign






func host_tick(delta: float) -> void :
	var c: = campaign()
	if c == null or not Net.tells():
		return




	var versus: bool = c.game != null and c.game.cfg != null and bool(c.game.cfg.versus)
	if Net.is_host() and ng.test_running() and not _test_trained and (CampaignUnit.forces_of(0) > 1 or versus):
		_test_t += delta
		if _test_t > 3.0:
			_test_trained = true
			var tside: = 1 if versus else 0
			var tforce: = 0 if versus else 1


			if not versus and Net.session != null:
				tforce = Net.session.stand_in_force()
			var pick: = _cheapest_def(tside)
			var why: String = c.submit_from(tside, tforce, "train", {"def": pick}) if pick != "" else "no unit to train"

			if why == "":
				var eco = c.war.get("economy")
				if eco == null and c.war.has_method("system"):
					eco = c.war.system("economy")
				if eco != null:
					var q: Array = eco.queue[tside]
					if not q.is_empty():
						(q[q.size() - 1] as Dictionary)["left"] = 2.0



						(q[q.size() - 1] as Dictionary)["stand_up"] = true
			print("[nettest] host: a %s trained for the joiner (side %d force %d): %s" % [pick, tside, tforce, "ok" if why == "" else why])
	_snap_t -= delta
	if _snap_t > 0.0:
		return
	_snap_t = SNAP_EVERY
	var s: = Net.session
	var per_side: = {}

	for id in s.clients.keys() + ([ReplayRec.SOLO_ID] if ReplayRec.solo and Net.role == Net.Role.OFF else []):
		var wit: bool = ReplayRec.solo and Net.role == Net.Role.OFF and id == ReplayRec.SOLO_ID
		if not wit and s.clients[id].stage != Net.Stage.LIVE:
			continue

		if wit and not ng.is_live():
			_sent_hash.erase(id)
			continue
		var team: int = c.player_side if wit else ng.team_of_peer(id)
		if not per_side.has(team):
			per_side[team] = var_to_bytes(c.snap_for(team))
		var bytes: PackedByteArray = per_side[team]
		var h: = hash(bytes)
		if int(_sent_hash.get(id, 0)) == h:
			continue
		_sent_hash[id] = h
		var b: = Net.packet(Net.Msg.CAMP)
		b.put_u8(0)
		b.put_u32(bytes.size())
		b.put_data(bytes)
		s.send(b, id)
		snaps_out += 1
		bytes_out += bytes.size()
		largest = maxi(largest, bytes.size())



func _on_csub(from: int, b: StreamPeerBuffer) -> void :
	if not Net.is_host():
		return
	var v = b.get_var(false)
	if typeof(v) != TYPE_DICTIONARY:
		return
	var c: = campaign()
	if c == null:
		return
	var kind: = str(v.get("kind", ""))
	var args = v.get("args", {})
	if kind == "" or typeof(args) != TYPE_DICTIONARY:
		return
	submits_in += 1
	var why: String = c.submit_from(ng.team_of_peer(from), ng.force_of_peer(from), kind, args)

	var k: Array = kinds_in.get(kind, [0, 0, ""])
	if why == "":
		k[0] = int(k[0]) + 1
	else:
		k[1] = int(k[1]) + 1
		k[2] = why
	kinds_in[kind] = k
	if why != "":
		print("[net] a joiner's '%s' refused: %s" % [kind, why])
	if why != "":
		var r: = Net.packet(Net.Msg.CAMP)
		r.put_u8(1)
		var bytes: = var_to_bytes(why)
		r.put_u32(bytes.size())
		r.put_data(bytes)
		Net.session.send(r, from)

	_snap_t = 0.0


func _on_view(from: int, b: StreamPeerBuffer) -> void :
	if not Net.is_host():
		return
	var at: = Vector2(b.get_float(), b.get_float())
	var r: = b.get_float()
	var full: = b.get_u8() == 1
	views[from] = {"at": at, "r": r, "full": full, "ms": Time.get_ticks_msec()}




func peer_views() -> Array:
	var out: Array = []
	var now: = Time.get_ticks_msec()
	for id in views.keys():
		var v: Dictionary = views[id]
		if now - int(v.ms) > VIEW_STALE_MS or not Net.session.clients.has(id):
			views.erase(id)
			continue
		if bool(v.full):
			out.append(v)
	return out





func client_tick(delta: float) -> void :
	var c: = campaign()
	if c == null or not Net.is_client() or Net.session.stage != Net.Stage.LIVE:
		return
	_view_t -= delta
	if _view_t > 0.0:
		return
	_view_t = VIEW_EVERY
	var at: Vector2 = c.camera_front()
	var r: float = c.onemap.view_r() if c.onemap != null else 0.0
	var full: bool = c.onemap != null and c.onemap.full_allowed()
	var b: = Net.packet(Net.Msg.VIEW)
	b.put_float(at.x)
	b.put_float(at.y)
	b.put_float(r)
	b.put_u8(1 if full else 0)
	Net.session.send(b, 1)


func _on_camp(_from: int, b: StreamPeerBuffer) -> void :
	if not Net.is_client():
		return
	var sub: = b.get_u8()
	var n: = b.get_u32()
	var got: Array = b.get_data(n)
	if int(got[0]) != OK:
		return
	var v = bytes_to_var(got[1])
	var c: = campaign()
	if c == null:
		return
	if sub == 0 and typeof(v) == TYPE_DICTIONARY:
		snaps_in += 1
		c.apply_wire_snap(v)
	elif sub == 1 and typeof(v) == TYPE_STRING:
		c.wire_said(v)



func send_submit(kind: String, args: Dictionary) -> void :
	if not Net.is_client():
		return
	var b: = Net.packet(Net.Msg.CSUB)
	b.put_var({"kind": kind, "args": args}, false)
	Net.session.send(b, 1)


func stats_line() -> String:
	if Net.is_host():
		return "campaign snaps out %d (%d KB, largest %d B), orders in %d, views %d" % [
			snaps_out, bytes_out / 1024, largest, submits_in, views.size()]
	return "campaign snaps in %d" % snaps_in
