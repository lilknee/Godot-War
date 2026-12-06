class_name NetConquest
extends NetPart












const KIND_STATE: = 39
const EVERY_MS: = 500

var _sent_at: = -1000000

var _t_states: = 0


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000


func reset_client() -> void :
	_t_states = 0


func host_pack(b: StreamPeerBuffer) -> int:
	var cq: = RtsConquest.of(game)
	if cq == null:
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	cq.pack(b)
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var cq: = RtsConquest.of(game)
	if cq == null:
		RtsConquest.skip(b)
		return
	cq.unpack(b)
	_t_states += 1




func test_report(r: Dictionary) -> void :
	var cq: = RtsConquest.of(game)
	if cq == null:
		return
	var flags: Array = []
	for p in cq._flags():
		flags.append([String(p.letter), String(p.word), roundi(p.at.x), roundi(p.at.z), int(p.holder)])
	r["conquest"] = {"tickets": [cq.tickets[0], cq.tickets[1]], "start": cq.start, "flags": flags, 
		"states": _t_states, "out": cq.out, "all": cq.tickets.duplicate()}


func test_finish(last: Dictionary) -> int:
	var cq: = RtsConquest.of(game)
	if cq == null:
		return 0
	var cr: Dictionary = last.get("conquest", {})
	if cr.is_empty():
		return ng._test_check(false, "CONQUEST: the joiner's report holds no CONQUEST")
	var fails: = 0
	var mine: Array = []
	for p in cq._flags():
		mine.append([String(p.letter), String(p.word), roundi(p.at.x), roundi(p.at.z)])
	var theirs: Array = cr.get("flags", [])
	var same: = mine.size() == theirs.size()
	var held_same: = 0
	if same:
		for k in mine.size():
			var a: Array = mine[k]
			var b: Array = theirs[k]
			if String(a[0]) != String(b[0]) or String(a[1]) != String(b[1]) or absi(int(a[2]) - int(b[2])) > 1\
			or absi(int(a[3]) - int(b[3])) > 1:
				same = false
			if int(b[4]) == int(cq._flags()[k].holder):
				held_same += 1
	fails += ng._test_check(same, "CONQUEST: the joiner's flags are the host's (%d, %d: letters, places, names)" % [
		mine.size(), theirs.size()])
	fails += ng._test_check(held_same >= mine.size() - 1, 
		"CONQUEST: the joiner's flags held as the host's (%d of %d at the last report)" % [held_same, mine.size()])
	var tk: Array = cr.get("tickets", [0.0, 0.0])

	var tol: = 6.0 + (cq.bleed[0] + cq.bleed[1]) * 2.0
	var close: = absf(float(tk[0]) - cq.tickets[0]) <= tol and absf(float(tk[1]) - cq.tickets[1]) <= tol
	fails += ng._test_check(close and absf(float(cr.get("start", 0.0)) - cq.start) < 0.5, 
		"CONQUEST: the joiner's tickets are the host's (%.0f / %.0f against %.0f / %.0f, of %.0f)" % [
			float(tk[0]), float(tk[1]), cq.tickets[0], cq.tickets[1], cq.start])
	fails += ng._test_check(int(cr.get("states", 0)) >= 5, 
		"CONQUEST: the counts reached the joiner (%d states)" % int(cr.get("states", 0)))

	if cq.tickets.size() > 2:
		var theirs_all: Array = cr.get("all", [])
		var third_ok: bool = theirs_all.size() == cq.tickets.size()
		if third_ok:
			for t in range(2, cq.tickets.size()):
				if absf(float(theirs_all[t]) - cq.tickets[t]) > tol + cq.bleed[t] * 2.0:
					third_ok = false
		fails += ng._test_check(third_ok, "CONQUEST: the joiner has a count for every one of the %d sides (%s against %s)" % [
			cq.tickets.size(), str(theirs_all), str(cq.tickets)])
	return fails
