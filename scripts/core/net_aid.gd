class_name NetAid
extends NetPart


















enum Ev{SITE = 240, TQ = 241, HURT = 242}

const SELF_AID: = preload("res://scripts/units/self_aid.gd")
const AID_TAKE: = preload("res://scripts/units/aid_take.gd")
const AID_BODY: = preload("res://scripts/units/aid_body.gd")

var sent: = 0
var applied: = 0


func event_range() -> Vector2i:
	return Vector2i(240, 247)


func reset_host() -> void :
	sent = 0


func reset_client() -> void :
	applied = 0


func host_scan() -> void :
	if not ng.is_live():
		return
	for a in SELF_AID.live():
		if a.ver == a.sent_ver:
			continue
		var evs: = _events_of(a)

		if evs.is_empty() and ng.id_of(a.man) == 0:
			continue
		a.sent_ver = a.ver
		for ev in evs:
			ng.rec(ev)
			sent += 1


func host_join_events() -> Array:
	var out: Array = []
	for a in SELF_AID.live():
		out.append_array(_events_of(a))
	return out


func _events_of(a: SELF_AID) -> Array:
	var id: = ng.id_of(a.man)
	if id == 0:
		return []
	var out: Array = []
	for k in a.sites.size():
		var s: SELF_AID.Site = a.sites[k]
		if s.limb >= 0:
			out.append([Ev.SITE, id, k, s.limb, s.along, s.ang, s.dressed])
	var now: = Blood.clock()
	for h in a.hurts:
		out.append([Ev.HURT, id, h.n, h.row, h.local, h.out, maxf(0.0, now - h.t), h.hold])
	if a.tq_limb >= 0:
		out.append([Ev.TQ, id, a.tq_limb, a.tq_done])
	return out


func apply_event(ev: Array) -> void :
	var s = ng.obj(int(ev[1]))
	if s == null or not is_instance_valid(s) or not (s is Soldier):
		return
	var a: SELF_AID = SELF_AID.of(s)
	match int(ev[0]):
		Ev.SITE:
			a.put_site(int(ev[2]), int(ev[3]), float(ev[4]), float(ev[5]), float(ev[6]))
		Ev.TQ:
			a.put_tq(int(ev[2]), float(ev[3]))
		Ev.HURT:
			a.put_hurt(int(ev[2]), int(ev[3]), ev[4], ev[5], float(ev[6]), float(ev[7]))
	applied += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.SITE:
			b.put_u32(int(ev[1]))
			b.put_u8(int(ev[2]))
			b.put_u8(int(ev[3]))
			b.put_half(float(ev[4]))
			b.put_half(float(ev[5]))
			b.put_u8(clampi(roundi(float(ev[6]) * 255.0), 0, 255))
		Ev.TQ:
			b.put_u32(int(ev[1]))
			b.put_u8(int(ev[2]))
			b.put_u8(clampi(roundi(float(ev[3]) * 255.0), 0, 255))
		Ev.HURT:
			b.put_u32(int(ev[1]))
			b.put_u16(int(ev[2]) & 65535)
			b.put_u8(int(ev[3]))
			NetGame._v3h(b, ev[4])
			NetGame._v3h(b, ev[5])
			b.put_float(float(ev[6]))
			b.put_half(float(ev[7]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.SITE:
			var id: = b.get_u32()
			var k: = b.get_u8()
			var limb: = b.get_u8()
			var along: = b.get_half()
			var ang: = b.get_half()
			var dressed: = float(b.get_u8()) / 255.0
			return [code, id, k, limb, along, ang, dressed]
		Ev.TQ:
			var id2: = b.get_u32()
			var limb2: = b.get_u8()
			var done: = float(b.get_u8()) / 255.0
			return [code, id2, limb2, done]
		Ev.HURT:
			var id3: = b.get_u32()
			var n: = b.get_u16()
			var row: = b.get_u8()
			var at: = NetGame._gv3h(b)
			var out: = NetGame._gv3h(b)
			var age: = b.get_float()
			var hold: = b.get_half()
			return [code, id3, n, row, at, out, age, hold]
	return []


func test_report(r: Dictionary) -> void :
	r["aid_on"] = _count()
	r["aid_applied"] = applied
	r["aid_hurts"] = _hurts()

	r["aid_plays"] = AID_BODY.plays.duplicate()


func test_finish(last: Dictionary) -> int:
	var host: = _count()
	var joiner: = int(last.get("aid_on", 0))

	var ok: = joiner >= host - maxi(2, host / 10)
	print("[nettest] %s  self-aid: dressings and tourniquets on host %d joiner %d (applied %d, sent %d)" % [
		"PASS" if ok else "FAIL", host, joiner, int(last.get("aid_applied", 0)), sent])

	var hh: = _hurts()
	var jh: = int(last.get("aid_hurts", 0))
	var ok2: = jh >= hh - maxi(2, hh / 10)
	print("[nettest] %s  wounds that stay: rounds kept on host %d joiner %d" % [
		"PASS" if ok2 else "FAIL", hh, jh])


	var ok3: = true
	if AID_TAKE.enabled:
		var hp: Dictionary = AID_BODY.plays
		var jp: Dictionary = last.get("aid_plays", {})
		var hn: = 0
		var jn: = 0
		var odd: Array = []
		for k in hp:
			hn += int(hp[k])
			if int(jp.get(k, 0)) < int(hp[k]) - 1:
				odd.append("%s host %d joiner %d" % [k, int(hp[k]), int(jp.get(k, 0))])
		for k in jp:
			jn += int(jp[k])
		if hn == 0:

			print("[nettest] SKIP  aid takes: no man of the host's played one (--aidtest stages them)")
		else:
			ok3 = odd.is_empty()
			print("[nettest] %s  aid takes: the joiner's men played the host's acts -- host %d joiner %d%s" % [
				"PASS" if ok3 else "FAIL", hn, jn, "" if odd.is_empty() else " (" + ", ".join(odd) + ")"])
	return 0 if ok and ok2 and ok3 else 1



func _hurts() -> int:
	var n: = 0
	for a in SELF_AID.live():
		n += a.hurts.size()
	return n



func _count() -> int:
	var n: = 0
	for a in SELF_AID.live():
		for s: SELF_AID.Site in a.sites:
			if s.dressed > 0.5:
				n += 1
		if a.tq_done > 0.5:
			n += 1
	return n
