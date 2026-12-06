class_name NetParaDrop
extends NetPart















enum K{STATE = 55}
const EVERY_MS: = 500
const QUIET_MS: = 2000
const MAX_STICKS: = 4

var _sent_at: = -1000000
var applied: = 0
var _stage: = UserArgs.args.has("--nettest-sf")


func kinds() -> Array[int]:
	return [K.STATE]


func reset_client() -> void :
	applied = 0


func reset_host() -> void :
	_sent_at = -1000000


func host_pack(b: StreamPeerBuffer) -> int:
	var pd: ParaDrop = ParaDrop.i
	if pd == null or not is_instance_valid(pd):
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < (EVERY_MS if not pd.sticks.is_empty() else QUIET_MS):
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(K.STATE)
	var n: = mini(pd.sticks.size(), MAX_STICKS)
	b.put_u8(n)
	for i in n:
		var st: ParaDrop.Stick = pd.sticks[pd.sticks.size() - n + i]
		b.put_u16(st.id & 65535)
		b.put_8(st.team)
		b.put_8(st.force)
		b.put_float(st.at.x)
		b.put_float(st.at.y)
		b.put_float(st.at.z)
		b.put_float(st.bearing)
		b.put_float(pd.clock - st.t0)
		b.put_u8(st.faction & 255)
		b.put_u16(st.down_mask & 65535)
		var m: = mini(st.n(), 15)
		b.put_u8(m)
		for k in m:
			b.put_u8((int(st.looks[k]) if k < st.looks.size() else 0) & 255)
			var p: Vector3 = st.spots[k]
			b.put_float(p.x)
			b.put_float(p.y)
			b.put_float(p.z)
			b.put_utf8_string(st.names[k] if k < st.names.size() else "")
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
		e["age"] = b.get_float()
		e["faction"] = b.get_u8()
		e["down"] = b.get_u16()
		var m: = b.get_u8()
		var looks: = PackedInt32Array()
		var spots: Array[Vector3] = []
		var names: = PackedStringArray()
		for k in m:
			looks.append(b.get_u8())
			var px: = b.get_float()
			var py: = b.get_float()
			var pz: = b.get_float()
			spots.append(Vector3(px, py, pz))
			names.append(b.get_utf8_string())
		e["looks"] = looks
		e["spots"] = spots
		e["names"] = names
		list.append(e)
	applied += 1

	var pd: ParaDrop = ParaDrop.i if ParaDrop.i != null and is_instance_valid(ParaDrop.i) else ParaDrop.ensure(game)
	if pd != null and is_instance_valid(pd) and not list.is_empty():
		pd.net_state(list)


func test_report(r: Dictionary) -> void :
	var pd: ParaDrop = ParaDrop.i
	r["sf_applied"] = applied
	if pd == null or not is_instance_valid(pd):
		return
	r["sf_seen"] = pd.seen_n
	r["sf_figures"] = pd.figures_made
	r["sf_figures_down"] = pd.figures_dropped
	var down: = 0
	var near: = 0
	for st in pd.sticks:
		for k in st.n():
			if st.local_down & (1 << k):
				down += 1

		for nm in st.names:
			var c = game.get_node_or_null(NodePath("%s_n" % nm)) if game != null else null
			if c != null and is_instance_valid(c) and SpecialForces._flat((c as Node3D).global_position, st.at) < 45.0:
				near += 1
	r["sf_down"] = down
	r["sf_men_near"] = near


func test_finish(last: Dictionary) -> int:
	var pd: ParaDrop = ParaDrop.i
	if pd == null or not is_instance_valid(pd):
		print("[nettest] SKIP  special forces: not in this mode")
		return 0
	var fails: = 0
	var ok: bool = int(last.get("sf_applied", 0)) > 0
	print("[nettest] %s the joiner hears of the special forces' drops (%d entries)" % ["PASS" if ok else "FAIL", 
		int(last.get("sf_applied", 0))])
	fails += 0 if ok else 1
	if not _stage:
		return fails
	ok = int(last.get("sf_seen", 0)) >= 1 and int(last.get("sf_down", 0)) >= SpecialForces.MEN
	print("[nettest] %s the joiner's stick came down (seen %d, canopies down %d; host dealt %d, its men down %d)" % [
		"PASS" if ok else "FAIL", int(last.get("sf_seen", 0)), int(last.get("sf_down", 0)), pd.dealt, pd.men_down])
	fails += 0 if ok else 1
	ok = int(last.get("sf_figures", 0)) >= SpecialForces.MEN\
	and int(last.get("sf_figures_down", 0)) >= int(last.get("sf_figures", 0))
	print("[nettest] %s the joiner's figures stood down for the host's men (%d made, %d down)" % ["PASS" if ok else "FAIL", 
		int(last.get("sf_figures", 0)), int(last.get("sf_figures_down", 0))])
	fails += 0 if ok else 1
	ok = int(last.get("sf_men_near", 0)) >= SpecialForces.MEN - 1
	print("[nettest] %s the host's men stand round the zone on the joiner's screen (%d of %d)" % ["PASS" if ok else "FAIL", 
		int(last.get("sf_men_near", 0)), SpecialForces.MEN])
	fails += 0 if ok else 1
	return fails
