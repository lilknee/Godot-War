class_name NetCityCars
extends NetPart
































enum Ev{WRECK = 116, ALARM = 117}

static var stage: = UserArgs.args.has("--nettest-cars")

static var sent_wrecks: = 0
static var sent_alarms: = 0

var _picked: Array[int] = []
var _step: = 0
var _t: = 0.0
var _early: = -1



var _was: Array = []


func event_range() -> Vector2i:
	return Vector2i(Ev.WRECK, Ev.ALARM)


func is_world(code: int) -> bool:
	return code == Ev.WRECK


func reset_host() -> void :
	_picked.clear()
	_step = 0
	_t = 0.0
	_early = -1
	_was.clear()



func host_scan() -> void :
	if ng._test_s <= 0.0:
		return
	var cars: = _cars()
	if cars == null or cars.count == 0:
		return
	var st: = cars.states()
	if not _was.is_empty() and (_was[_was.size() - 1][1] as PackedByteArray) == st:
		return
	_was.append([ng._tick_usec, st, _dead(cars)])
	if _was.size() > 400:
		_was.pop_front()


static func _dead(cars: CityCars) -> Array:
	var out: Array = []
	for i in cars.count:
		out.append(_hull_dead(cars, i))
	return out


static func tell_wreck(g: Node, i: int, how: int, spray: int) -> void :
	if g == null or not Net.tells():
		return
	var ng = g.get("net_game")
	if ng == null:
		return
	ng.rec([Ev.WRECK, i, how, spray])
	sent_wrecks += 1


static func tell_alarm(g: Node, i: int, secs: float) -> void :
	if g == null or not Net.tells():
		return
	var ng = g.get("net_game")
	if ng == null or not ng.is_live():
		return
	ng.rec([Ev.ALARM, i, secs])
	sent_alarms += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	b.put_u16(int(ev[1]))
	if int(ev[0]) == Ev.WRECK:
		b.put_u8(int(ev[2]))
		b.put_u32(int(ev[3]) & 4294967295)
	else:
		b.put_half(float(ev[2]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	if code == Ev.WRECK:
		return [code, b.get_u16(), b.get_u8(), b.get_u32()]
	return [code, b.get_u16(), b.get_half()]


func apply_event(ev: Array) -> void :
	var cars: = _cars()
	if cars == null:
		return
	if int(ev[0]) == Ev.WRECK:
		cars.net_wreck(int(ev[1]), int(ev[2]), int(ev[3]), false)
	else:
		cars.sound_alarm(int(ev[1]), float(ev[2]))


func apply_world_silently(ev: Array) -> void :
	var cars: = _cars()
	if cars != null and int(ev[0]) == Ev.WRECK:
		cars.net_wreck(int(ev[1]), int(ev[2]), int(ev[3]), true)



func host_join_events() -> Array:
	var out: Array = []
	var cars: = _cars()
	if cars == null:
		return out
	for c: Array in cars.changed():
		out.append([Ev.WRECK, int(c[0]), int(c[1]), 0])
	for i in cars.sounding():
		var left: = cars.alarm_left(i)
		if left > 0.5:
			out.append([Ev.ALARM, i, left])
	return out


func _cars() -> CityCars:
	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena):
		return null
	var props = arena.get("props")
	if props == null or not is_instance_valid(props):
		return null
	var c = props.get("cars")
	return c as CityCars if c != null and is_instance_valid(c) else null





func host_physics(delta: float) -> void :
	if not stage:
		return
	var cars: = _cars()
	if cars == null or cars.count == 0:
		return
	if _picked.is_empty():

		for i in cars.count:
			if cars.state[i] != CityCars.State.PARKED:
				continue
			var clear: = true
			for j in _picked:
				if cars.at[i].distance_to(cars.at[j]) < 30.0:
					clear = false
					break
			if clear:
				_picked.append(i)
			if _picked.size() >= 5:
				break
		print("[netcars] the cars staged: %s of %d on the map" % [str(_picked), cars.count])
	if _step == 0 and not _picked.is_empty():
		_step = 1

		if not ng.is_live():
			_early = _picked[0]
		var a: Vector3 = cars.at[_picked[0]] + Vector3(0.9, 0.6, 0.4)
		game.on_explosion(a, -1, Vector3.UP, 1.0, ExplosionFX.Kind.ROCKET)
		print("[netcars] host: a rocket beside car %d %s: state %d" % [_picked[0], 
			"before the joiner is in" if _early >= 0 else "with the joiner in already", cars.state[_picked[0]]])
		return
	if ng._test_reports < 1:
		return
	_t += delta
	if _step <= 1 and _t > 2.0 and _picked.size() > 1:
		_step = 2
		var i: = _picked[1]
		cars.sound_alarm(i, 14.0)
		tell_alarm(game, i, 14.0)
		print("[netcars] host: car %d's alarm set off for 14 s: sounding %s" % [i, str(cars.sounding())])
	elif _step == 2 and _t > 4.0 and _picked.size() > 2:
		_step = 3
		var i: = _picked[2]
		var heavy: = Vehicle.mg_class(true)
		var on: = cars.at[i] + Vector3(0.0, 0.7, 0.0)
		for k in CityCars.HEAVY_HITS:
			cars.round_hit(on, heavy)
		print("[netcars] host: %d heavy rounds on car %d: state %d" % [CityCars.HEAVY_HITS, i, cars.state[i]])
	elif _step == 3 and _t > 6.0 and _picked.size() > 3:
		_step = 4
		var i: = _picked[3]
		game.crush_terrain(cars.at[i], 2.4, 2.0, Vector3(1.0, 0.0, 0.0), 0.0, 0.65)
		print("[netcars] host: a hull's crush on car %d: state %d, its hull dead %s" % [i, cars.state[i], 
			str(_hull_dead(cars, i))])
	elif _step == 4 and _t > 8.0 and _picked.size() > 4:
		_step = 5
		var i: = _picked[4]
		game.on_explosion(cars.at[i] + Vector3(-0.8, 0.6, 0.5), -1, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
		print("[netcars] host: a shell beside car %d with the joiner in: state %d" % [i, cars.state[i]])


static func _hull_dead(cars: CityCars, i: int) -> bool:
	var boxes: Array = cars._arena.get("boxes")
	var id: = cars.box[i]
	return id >= 0 and id < boxes.size() and bool(boxes[id].get("dead", false))


func test_report(r: Dictionary) -> void :
	var cars: = _cars()
	if cars == null:
		return
	r["cars"] = {"n": cars.count, "print": cars.fingerprint(), "states": Array(cars.states()), 
		"alarms": cars.alarm_log.duplicate(true), "dead": _dead(cars), "wrecked": cars.wrecked, "flat": cars.flattened}


func test_finish(last: Dictionary) -> int:
	var cars: = _cars()
	if cars == null or cars.count == 0:
		print("[nettest] SKIP  the city's cars: none on this map")
		return 0
	var theirs: Dictionary = last.get("cars", {})
	var fails: = 0
	var same: = int(theirs.get("n", -1)) == cars.count and int(theirs.get("print", 0)) == cars.fingerprint()
	print("[nettest] %s  the joiner parked the host's cars: %d there, %d here, what stands where %s" % [
		"PASS" if same else "FAIL", int(theirs.get("n", -1)), cars.count, "the same" if same else "DIFFERENT"])
	fails += 0 if same else 1


	var rt: = int(last.get("rt", 0))
	var mine: Array = Array(cars.states())
	var mine_dead: Array = _dead(cars)
	var then: = "now"
	for k in range(_was.size() - 1, -1, -1):
		if int(_was[k][0]) <= rt:
			mine = Array(_was[k][1] as PackedByteArray)
			mine_dead = _was[k][2]
			then = "%.1f s before the end" % (float(ng._tick_usec - int(_was[k][0])) / 1000000.0) if k < _was.size() - 1 else "now"
			break
	var st: Array = theirs.get("states", [])
	var st_ok: = st == mine
	var differ: = ""
	if not st_ok and st.size() == mine.size():
		for i in mine.size():
			if int(st[i]) != int(mine[i]):
				differ += " car %d: the joiner %d, the host %d;" % [i, int(st[i]), int(mine[i])]
	print("[nettest] %s  every car's state on the joiner is the host's (as the host's stood %s): %d parked, %d wrecks, %d flat, %d gone%s" % [
		"PASS" if st_ok else "FAIL", then, mine.count(CityCars.State.PARKED), mine.count(CityCars.State.WRECK), 
		mine.count(CityCars.State.CRUSHED), mine.count(CityCars.State.GONE), 
		"" if st_ok else ";%s" % (differ if differ != "" else " the joiner reported %d cars" % st.size())])
	fails += 0 if st_ok else 1
	var dead: Array = theirs.get("dead", [])
	var dead_ok: = dead == mine_dead
	print("[nettest] %s  the hulls the cars' boxes are, standing and gone, are the host's on the joiner (%d gone)" % [
		"PASS" if dead_ok else "FAIL", mine_dead.count(true)])
	fails += 0 if dead_ok else 1
	if not stage:
		return fails
	if _picked.size() < 5:
		print("[nettest] FAIL  --nettest-cars found %d cars to stage, needs five" % _picked.size())
		return fails + 1
	if st.size() != cars.count or dead.size() != cars.count:
		print("[nettest] FAIL  --nettest-cars: the joiner reported %d cars' states, the host has %d" % [st.size(), cars.count])
		return fails + 1
	var early_ok: = cars.state[_picked[0]] == CityCars.State.WRECK and st.size() > _picked[0]\
	and int(st[_picked[0]]) == CityCars.State.WRECK
	print("[nettest] %s  the car a rocket burnt out %s is a wreck on it: car %d" % [
		"PASS" if early_ok else "FAIL", "before the joiner was in (the war so far)" if _early >= 0 else "as the joiner came in", 
		_picked[0]])
	fails += 0 if early_ok else 1
	var rung: = false
	for a: Array in theirs.get("alarms", []):
		if int(a[0]) == _picked[1] and absf(float(a[1]) - 14.0) < 0.1:
			rung = true
	print("[nettest] %s  the alarm the host set off sounded on the joiner: car %d for 14 s (%d sent, the joiner's %s)" % [
		"PASS" if rung else "FAIL", _picked[1], sent_alarms, str(theirs.get("alarms", []))])
	fails += 0 if rung else 1
	var heavy_ok: = cars.state[_picked[2]] == CityCars.State.WRECK and int(st[_picked[2]]) == CityCars.State.WRECK
	print("[nettest] %s  the car the heavy gun wrecked is a wreck on the joiner: car %d" % [
		"PASS" if heavy_ok else "FAIL", _picked[2]])
	fails += 0 if heavy_ok else 1
	var flat_ok: = cars.state[_picked[3]] == CityCars.State.CRUSHED and int(st[_picked[3]]) == CityCars.State.CRUSHED\
	and dead.size() > _picked[3] and bool(dead[_picked[3]])
	print("[nettest] %s  the car a hull drove over is flat on the joiner and its hull gone: car %d" % [
		"PASS" if flat_ok else "FAIL", _picked[3]])
	fails += 0 if flat_ok else 1
	var late_ok: = cars.state[_picked[4]] == CityCars.State.WRECK and int(st[_picked[4]]) == CityCars.State.WRECK
	print("[nettest] %s  the car a shell burnt out with the joiner in is a wreck on it: car %d (%d wrecks sent in all)" % [
		"PASS" if late_ok else "FAIL", _picked[4], sent_wrecks])
	fails += 0 if late_ok else 1
	return fails
