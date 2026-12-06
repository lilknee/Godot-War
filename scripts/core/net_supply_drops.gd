class_name NetSupplyDrops
extends NetPart












enum K{STATE = 47}
const EVERY_MS: = 500
const QUIET_MS: = 2000

var _sent_at: = -1000000
var applied: = 0

var _stage: = UserArgs.args.has("--nettest-drops")
var _stage_t: = 0.0
var _dealt: = false
var _taken: = false


func kinds() -> Array[int]:
	return [K.STATE]


func reset_client() -> void :
	applied = 0


func reset_host() -> void :
	_sent_at = -1000000


func host_pack(b: StreamPeerBuffer) -> int:
	var sd: SupplyDrops = SupplyDrops.i
	if sd == null or not is_instance_valid(sd):
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < (EVERY_MS if not sd.drops.is_empty() else QUIET_MS):
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(K.STATE)
	b.put_u16(int(sd.last_taken[0]) & 65535)
	b.put_8(int(sd.last_taken[1]))
	b.put_u16(int(sd.last_taken[2]) & 65535)
	var n: = mini(sd.drops.size(), 8)
	b.put_u8(n)
	for i in n:
		var d: SupplyDrops.Drop = sd.drops[i]
		b.put_u16(d.id & 65535)
		b.put_float(d.at.x)
		b.put_float(d.at.y)
		b.put_float(d.at.z)
		b.put_u16(d.value & 65535)
		b.put_u8(clampi(int(d.hold_s), 0, 255))
		b.put_float(d.bearing)
		b.put_u8((1 if d.down else 0) | (2 if d.contested else 0))
		b.put_u8(clampi(roundi(d.p * 255.0), 0, 255))
		b.put_8(d.side)
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.STATE:
		return
	var taken_now: = [b.get_u16(), b.get_8(), b.get_u16()]
	var n: = b.get_u8()
	var list: Array = []
	for i in n:
		var e: = {"id": b.get_u16()}
		var x: = b.get_float()
		var y: = b.get_float()
		var z: = b.get_float()
		e["at"] = Vector3(x, y, z)
		e["value"] = b.get_u16()
		e["hold"] = float(b.get_u8())
		e["bearing"] = b.get_float()
		var fl: = b.get_u8()
		e["down"] = (fl & 1) != 0
		e["contested"] = (fl & 2) != 0
		e["p"] = float(b.get_u8()) / 255.0
		e["side"] = b.get_8()
		list.append(e)
	applied += 1
	var sd: SupplyDrops = SupplyDrops.i
	if sd != null and is_instance_valid(sd):
		sd.net_state(list, taken_now)


func host_physics(delta: float) -> void :
	if not _stage:
		return
	var sd: SupplyDrops = SupplyDrops.i
	if sd == null or not is_instance_valid(sd):
		return
	_stage_t += delta
	if not _dealt and _stage_t > 12.0:
		_dealt = true
		sd.test_deal()
	if _dealt and not _taken and not sd.drops.is_empty():
		var d: SupplyDrops.Drop = sd.drops[0]
		if d.down and sd.clock - d.down_t > 6.0:
			_taken = true
			sd.test_take(d, 1 if bool(game.cfg.versus) else 0)


func test_report(r: Dictionary) -> void :
	var sd: SupplyDrops = SupplyDrops.i
	r["drops_applied"] = applied
	if sd != null and is_instance_valid(sd):
		r["drops_seen"] = sd.seen_n
		r["drops_down"] = sd.down_n
		r["drops_told"] = sd.told_n
		r["drops_now"] = sd.drops.size()


func test_finish(last: Dictionary) -> int:
	var sd: SupplyDrops = SupplyDrops.i
	if sd == null or not is_instance_valid(sd):
		print("[nettest] SKIP  supply drops: not in this mode")
		return 0
	var fails: = 0
	var ok: bool = int(last.get("drops_applied", 0)) > 0
	print("[nettest] %s the joiner hears of the supply drops (%d entries)" % ["PASS" if ok else "FAIL", int(last.get("drops_applied", 0))])
	fails += 0 if ok else 1
	if not _stage:
		return fails
	ok = int(last.get("drops_seen", 0)) >= 1 and int(last.get("drops_down", 0)) >= 1
	print("[nettest] %s the joiner's crate came down (seen %d, down %d)" % ["PASS" if ok else "FAIL", int(last.get("drops_seen", 0)), int(last.get("drops_down", 0))])
	fails += 0 if ok else 1
	ok = sd.taken >= 1 and int(last.get("drops_told", 0)) >= 1 and int(last.get("drops_now", -1)) == sd.drops.size()
	print("[nettest] %s the joiner was told it was taken (host took %d, told %d, in play %d v %d)" % ["PASS" if ok else "FAIL", 
		sd.taken, int(last.get("drops_told", 0)), int(last.get("drops_now", -1)), sd.drops.size()])
	fails += 0 if ok else 1
	return fails
