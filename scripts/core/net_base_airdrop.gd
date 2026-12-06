class_name NetBaseAirdrop
extends NetPart













enum K{STATE = 52}
const EVERY_MS: = 500
const QUIET_MS: = 2000

var _sent_at: = -1000000
var applied: = 0
var _stage: = UserArgs.args.has("--nettest-airdrop")


func kinds() -> Array[int]:
	return [K.STATE]


func reset_client() -> void :
	applied = 0


func reset_host() -> void :
	_sent_at = -1000000


func host_pack(b: StreamPeerBuffer) -> int:
	var ba: BaseAirdrop = BaseAirdrop.i
	if ba == null or not is_instance_valid(ba):
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < (EVERY_MS if not ba.drops.is_empty() else QUIET_MS):
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(K.STATE)
	var n: = mini(ba.drops.size(), 12)
	b.put_u8(n)
	for i in n:
		var d: BaseAirdrop.Drop = ba.drops[i]
		b.put_u16(d.id & 65535)
		b.put_8(d.team)
		b.put_8(d.force)
		b.put_float(d.at.x)
		b.put_float(d.at.y)
		b.put_float(d.at.z)
		b.put_float(d.bearing)
		b.put_u16(d.value & 65535)
		b.put_float(ba.clock - d.t0)
		b.put_u8(1 if d.paid else 0)
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.STATE:
		return
	var n: = b.get_u8()
	var list: Array = []
	for i in n:
		var e: = {"id": b.get_u16(), "team": b.get_8(), "force": b.get_8()}
		var x: = b.get_float()
		var y: = b.get_float()
		var z: = b.get_float()
		e["at"] = Vector3(x, y, z)
		e["bearing"] = b.get_float()
		e["value"] = b.get_u16()
		e["age"] = b.get_float()
		e["paid"] = b.get_u8() != 0
		list.append(e)
	applied += 1
	var ba: BaseAirdrop = BaseAirdrop.i
	if ba != null and is_instance_valid(ba):
		ba.net_state(list)


func test_report(r: Dictionary) -> void :
	var ba: BaseAirdrop = BaseAirdrop.i
	r["airdrop_applied"] = applied
	if ba != null and is_instance_valid(ba):
		r["airdrop_seen"] = ba.seen_n
		r["airdrop_down"] = ba.down_n
		r["airdrop_paid"] = ba.paid_n


func test_finish(last: Dictionary) -> int:
	var ba: BaseAirdrop = BaseAirdrop.i
	if ba == null or not is_instance_valid(ba):
		print("[nettest] SKIP  base airdrop: not in this mode")
		return 0
	var fails: = 0
	var ok: bool = int(last.get("airdrop_applied", 0)) > 0
	print("[nettest] %s the joiner hears of the base airdrops (%d entries)" % ["PASS" if ok else "FAIL", 
		int(last.get("airdrop_applied", 0))])
	fails += 0 if ok else 1
	if not _stage:
		return fails
	ok = int(last.get("airdrop_seen", 0)) >= 1 and int(last.get("airdrop_down", 0)) >= 1
	print("[nettest] %s the joiner's airdrop came down (seen %d, down %d; host dealt %d)" % ["PASS" if ok else "FAIL", 
		int(last.get("airdrop_seen", 0)), int(last.get("airdrop_down", 0)), ba.dealt])
	fails += 0 if ok else 1
	ok = ba.paid_n >= 1 and int(last.get("airdrop_paid", 0)) >= 1
	print("[nettest] %s the joiner was told it was paid (host paid %d, joiner told %d)" % ["PASS" if ok else "FAIL", 
		ba.paid_n, int(last.get("airdrop_paid", 0))])
	fails += 0 if ok else 1
	return fails
