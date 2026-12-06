class_name NetViews
extends NetPart


















const EVERY_MS: = 500
const STALE_MS: = 4000


var views: = {}
var _last_ms: = 0

var sent: = 0
var last_sent: = Vector3.ZERO
var heard: = 0


func setup(n: NetGame) -> void :
	super.setup(n)
	Net.session.handlers[Net.Msg.SEEN] = _on_seen


func reset_host() -> void :
	views.clear()
	heard = 0


func reset_client() -> void :
	_last_ms = 0
	sent = 0


func _on_seen(from: int, b: StreamPeerBuffer) -> void :
	if not Net.is_host():
		return
	var at: = Vector2(b.get_float(), b.get_float())
	var r: = b.get_float()
	if not (is_finite(at.x) and is_finite(at.y) and is_finite(r)):
		return

	views[from] = {"at": at, "r": clampf(r, 0.0, 4000.0), "ms": Time.get_ticks_msec(), "id": from}
	heard += 1



func peer_views() -> Array:
	var out: Array = []
	var now: = Time.get_ticks_msec()
	for id in views.keys():
		var v: Dictionary = views[id]
		if now - int(v.ms) > STALE_MS or not Net.session.clients.has(id):
			views.erase(id)
			continue
		out.append(v)
	return out



func client_physics(_rt: int) -> void :
	if not Net.is_client() or Net.session.stage != Net.Stage.LIVE or game == null or game.arena == null:
		return

	if game.campaign != null and game.campaign.onemap != null:
		return
	var now: = Time.get_ticks_msec()
	if now - _last_ms < EVERY_MS:
		return
	_last_ms = now
	if game._cam_pivot == null or not is_instance_valid(game._cam_pivot):
		return
	var piv: Vector3 = game._cam_pivot.global_position
	var r: = QuietUnits.view_r(game)
	var b: = Net.packet(Net.Msg.SEEN)
	b.put_float(piv.x)
	b.put_float(piv.z)
	b.put_float(r)
	Net.session.send(b, 1)
	sent += 1
	last_sent = Vector3(piv.x, piv.z, r)




func test_report(r: Dictionary) -> void :
	r["seen"] = [sent, last_sent.x, last_sent.y, last_sent.z]


func test_finish(last: Dictionary) -> int:

	if game.campaign != null and game.campaign.onemap != null:
		return 0
	var tr: Array = last.get("seen", [])
	if tr.size() < 4:
		return ng._test_check(false, "THE JOINER'S SCREEN: the joiner's report holds none")
	var fails: = 0
	fails += ng._test_check(int(tr[0]) >= 4 and heard >= int(tr[0]) / 2, 
		"THE JOINER'S SCREEN: the joiner told the host where it looks, twice a second: %d sent, %d heard" % [int(tr[0]), heard])
	var best: = INF
	for id in views:
		var v: Dictionary = views[id]
		best = minf(best, (v.at as Vector2).distance_to(Vector2(float(tr[1]), float(tr[2]))) + absf(float(v.r) - float(tr[3])))
	fails += ng._test_check(best < 80.0, 
		"THE JOINER'S SCREEN: what the host holds is the joiner's own camera (%.1f m off its last, reach %.0f m)" % [
			best if best < INF else -1.0, float(tr[3])])
	return fails
