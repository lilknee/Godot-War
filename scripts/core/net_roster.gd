class_name NetRoster
extends NetPart










enum K{ROSTER = 46}
const EVERY_MS: = 2000


static var told: Array = []
var _sent_at: = -1000000
var applied: = 0


func kinds() -> Array[int]:
	return [K.ROSTER]


func reset_client() -> void :
	told = []
	applied = 0


func reset_host() -> void :
	told = []
	_sent_at = -1000000



static func people(game) -> Array:
	if not Net.is_host():
		return told
	var out: Array = []
	if Net.session == null or game == null or game.net_game == null:
		return out
	for id: int in Net.session.clients:
		var c: Dictionary = Net.session.clients[id]
		var t: int = game.net_game.team_of_peer(id)
		if int(c.get("stage", -1)) != Net.Stage.LIVE or t < 0:
			continue
		out.append({"name": str(c.get("name", "a player")), "side": t, "force": game.net_game.force_of_peer(id)})
	return out


func host_pack(b: StreamPeerBuffer) -> int:
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	var list: = people(game)
	if list.is_empty():
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(K.ROSTER)
	var n: = mini(list.size(), 16)
	b.put_u8(n)
	for i in n:
		var p: Dictionary = list[i]
		var name_bytes: PackedByteArray = String(p.name).left(32).to_utf8_buffer()
		b.put_u8(name_bytes.size())
		b.put_data(name_bytes)
		b.put_u8(int(p.side))
		b.put_8(int(p.force))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.ROSTER:
		return
	var n: = b.get_u8()
	var out: Array = []
	for i in n:
		var len_b: = b.get_u8()
		var got: Array = b.get_data(len_b)
		var side: = b.get_u8()
		var force: = b.get_8()
		out.append({"name": (got[1] as PackedByteArray).get_string_from_utf8(), "side": side, "force": force})
	told = out
	applied += 1




static func fill(rows: Array, game, colour: Callable) -> void :
	for p: Dictionary in people(game):
		var known: = false
		for r: Dictionary in rows:

			var rn: = String(r.get("name", ""))
			if rn.left(24) == String(p.name).left(24):
				known = true
				break
			if rn == "a player" and not bool(r.get("open", false)) and int(r.get("side", -1)) == int(p.side) and int(r.get("force", -9)) == int(p.force):
				r["name"] = String(p.name)
				known = true
				break
		if known:
			continue
		var seat: = -1
		for i in rows.size():
			var r: Dictionary = rows[i]
			if bool(r.get("open", false)) and int(r.get("side", -1)) == int(p.side):
				if seat < 0 or int(r.get("force", -9)) == int(p.force):
					seat = i
		if seat >= 0:
			var r: Dictionary = rows[seat]
			r["open"] = false
			r["name"] = String(p.name)
			r["force"] = int(p.force)
			r["col"] = colour.call(int(p.side), int(p.force))
			r["me"] = false
			r["host"] = false


func test_report(r: Dictionary) -> void :
	r["roster_applied"] = applied
	r["roster_n"] = told.size()


func test_finish(last: Dictionary) -> int:
	var want: = people(game).size()
	var got: = int(last.get("roster_n", -1))
	var ok: bool = got == want and int(last.get("roster_applied", 0)) > 0
	print("[nettest] %s the joiner was told who is in (%d of %d, %d entries)" % ["PASS" if ok else "FAIL", got, want, 
		int(last.get("roster_applied", 0))])
	return 0 if ok else 1
