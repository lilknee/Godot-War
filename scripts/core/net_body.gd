class_name NetBody
extends NetPart







































const BODY_FALL: = preload("res://scripts/units/body_fall.gd")

enum Ev{FALL = 250, THROW = 251}

var sent: = 0
var applied: = 0
var throws_sent: = 0
var throws_applied: = 0
var _stage: = UserArgs.args.has("--nettest-bodyrig")
var _stage_throw: = UserArgs.args.has("--nettest-blastrig")
var _stage_hurt: = UserArgs.args.has("--nettest-hurtthrow")
var _stage_brew: = UserArgs.args.has("--nettest-brewblast")
var _stage_trip: = UserArgs.args.has("--nettest-trip")
var _tripped: = 0
var _trip_tries: = 0

var _trip_men: Array = []
var _brew_hull: Vehicle = null
var _brew_at_ms: = -1
var _brew_men: = -1
var _brew_fired: = -1
var _brew_thrown: = -1
var _hurt: = -1
var _staged: = -1
var _thrown: = -1
var _first_ms: = -1


func event_range() -> Vector2i:
	return Vector2i(250, 251)


func reset_host() -> void :
	sent = 0
	throws_sent = 0


func reset_client() -> void :
	applied = 0
	throws_applied = 0


func host_physics(_delta: float) -> void :
	if not _stage and not _stage_throw and not _stage_hurt and not _stage_brew and not _stage_trip:
		return
	var now: = Time.get_ticks_msec()
	if _first_ms < 0:
		_first_ms = now
	if ng._test_t0 < 0:
		return
	if _stage and _staged < 0 and now - ng._test_t0 >= 4000:
		_stage_falls()
	if _stage_throw and _thrown < 0 and now - ng._test_t0 >= 6000:
		_stage_throws()
	if _stage_hurt and _hurt < 0 and now - ng._test_t0 >= 6000:
		_stage_hurt_throws()


	if _stage_trip and _tripped < 4 and _trip_tries < 12 and now - ng._test_t0 >= 6000 + 2000 * _trip_tries:
		_stage_trips()
	if _stage_brew and _brew_at_ms < 0 and now - ng._test_t0 >= 12000:
		_stage_brew_hull()
	if _stage_brew and _brew_fired < 0 and _brew_at_ms >= 0 and now - _brew_at_ms >= 2000:
		_brew_off()


func _stage_falls() -> void :
	_staged = 0
	var cls: = SoldierClass.make(SoldierClass.Kind.RIFLEMAN)
	for o in game.soldiers:
		if _staged >= 4:
			break
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s.team != 0 or s.dead or s.downed or s.below or s.stowed():
			continue
		var target: = s.global_position + Vector3.UP * 1.45
		var from: = target - s.global_transform.basis.z * 25.0 + Vector3.UP * 0.4
		s.hit_from = from
		s.take_damage(s.hp + 999.0, null)
		s.hit_from = Vector3.INF
		game.on_vehicle_shot(1, cls, from, target, s, (from - target).normalized(), true, true)
		_staged += 1
	print("[nettest] host: %d men shot down for their falls" % _staged)



func _stage_throws() -> void :
	_thrown = 0
	for o in game.soldiers:
		if _thrown >= 4:
			break
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s.team != 0 or s.dead or s.downed or s.below or s.stowed()\
		or s.blast_state != Soldier.Blast.NONE:
			continue
		s.knock_back(s.global_position + Vector3(-1.2, 0.0, 0.5), 8.0, true, 
			Soldier.FLING_GRENADE)
		_thrown += 1
	print("[nettest] host: %d men thrown for their bodies" % _thrown)




func _stage_hurt_throws() -> void :
	_hurt = 0
	for o in game.soldiers:
		if _hurt >= 4:
			break
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s.team != 0 or s.dead or s.downed or s.below or s.stowed()\
		or s.blast_state != Soldier.Blast.NONE or s.hp < 90.0:
			continue
		s.take_damage(70.0, null)
		s.knock_back(s.global_position + Vector3(-1.2, 0.0, 0.5), 4.4, false, 
			Soldier.FLING_SHELL)
		_hurt += 1
	print("[nettest] host: %d men hurt and thrown, no coin, for their bodies" % _hurt)






func _stage_trips() -> void :
	_trip_tries += 1
	var was: = _tripped

	for side in [1, 0, 2]:
		for o in game.soldiers:
			if _tripped >= 4:
				break
			if not is_instance_valid(o):
				continue
			var s: = o as Soldier
			if s.team != side or _trip_men.has(s) or s.dead or s.downed or s.below or s.stowed()\
			or s.on_hull or s.ladder != Soldier.Ladder.NONE or s.seated or s.on_gun != null\
			or s.blast_state != Soldier.Blast.NONE:
				continue
			var fwd: = - s.global_transform.basis.z
			fwd.y = 0.0
			if fwd.length_squared() < 0.01:
				continue
			s.trip(fwd.normalized() * 5.0)
			if s.tripped:
				_trip_men.append(s)
				_tripped += 1
	if _tripped > was or _trip_tries >= 12:
		print("[nettest] host: %d men tripped at a run's pace for their rifles (try %d)" % [_tripped, _trip_tries])




func _stage_brew_hull() -> void :
	_brew_at_ms = Time.get_ticks_msec()
	var men: Array[Soldier] = []
	for o in game.soldiers:
		if men.size() >= 4:
			break
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s.team != 1 or s.dead or s.downed or s.below or s.stowed() or s.carrier != null:
			continue
		men.append(s)
	if men.is_empty():
		print("[nettest] host: no man on his feet for the brew-up")
		return
	var taken: Array[Vector3] = []
	var at: Vector3 = game._free_vehicle_spot(men[0].global_position, taken)
	_brew_hull = game.spawn_rts_vehicle(1, at, Vehicle.Kind.TANK)
	if _brew_hull == null:
		print("[nettest] host: no tank made for the brew-up")
		return
	_brew_hull.cancel_orders()
	var side: = _brew_hull.global_transform.basis.x
	var fore: = - _brew_hull.global_transform.basis.z
	for i in men.size():
		var p: Vector3 = at + side * (3.6 if i % 2 == 0 else -3.6) + fore * (1.5 if i < 2 else -1.5)
		p.y = game._deck_under(p + Vector3.UP * 30.0)
		men[i].halt()
		men[i].global_position = p
	print("[nettest] host: a tank pulled up at %s, %d men stood round it" % [at, men.size()])



func _brew_off() -> void :
	_brew_fired = 0
	_brew_thrown = 0
	_brew_men = 0
	var v: = _brew_hull
	if v == null or not is_instance_valid(v):
		print("[nettest] host: the brew-up's tank is gone")
		return
	for o in game.soldiers:
		if is_instance_valid(o) and not (o as Soldier).dead and not (o as Soldier).stowed()\
		and (o as Soldier).global_position.distance_to(v.global_position) <= BrewBlast.BLAST:
			_brew_men += 1
	var thrown0: = throws_sent
	var fired0: = BrewBlast.fired
	Vehicle.cook_always = true
	v.take_blast(v.max_hp() * 4.0, v.global_position + v.global_transform.basis.x * 6.0 + Vector3.UP)
	Vehicle.cook_always = false
	_brew_fired = BrewBlast.fired - fired0
	_brew_thrown = throws_sent - thrown0
	print("[nettest] host: the tank cooked off (%s) with %d men in its blast: its blow fired %d, threw %d" % [
		v.cooked, _brew_men, _brew_fired, _brew_thrown])



func ev_fall(s: Soldier, f) -> void :
	if not ng.is_live():
		return
	var id: = ng.id_of(s)
	if id == 0:
		return
	sent += 1
	ng.rec([Ev.FALL, id, int(f.zone), int(f.hit_body), f.wound, f.round_dir, 
		int(f.seed) & 2147483647])



func ev_throw(s: Soldier, vel: Vector3, spin: Vector3, flail: float, g: float) -> void :
	if not ng.is_live():
		return
	var id: = ng.id_of(s)
	if id == 0:
		return
	throws_sent += 1
	ng.rec([Ev.THROW, id, vel, spin, flail, g])


func apply_event(ev: Array) -> void :
	var s = ng.obj(int(ev[1]))
	if s == null or not is_instance_valid(s) or not (s is Soldier):
		return
	match int(ev[0]):
		Ev.FALL:
			applied += 1
			BODY_FALL.start_puppet(s, int(ev[2]), int(ev[3]), ev[4], ev[5], int(ev[6]))
		Ev.THROW:
			throws_applied += 1
			BODY_FALL.throw_puppet(s, ev[2], ev[3], float(ev[4]), float(ev[5]))


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.FALL:
			b.put_u32(int(ev[1]))
			b.put_u8(clampi(int(ev[2]), 0, 255))
			b.put_8(clampi(int(ev[3]), -1, 127))
			NetGame._v3(b, ev[4])
			NetGame._v3(b, ev[5])
			b.put_u32(int(ev[6]) & 2147483647)
		Ev.THROW:
			b.put_u32(int(ev[1]))
			NetGame._v3(b, ev[2])
			NetGame._v3(b, ev[3])
			b.put_u8(clampi(int(round(float(ev[4]) * 255.0)), 0, 255))
			b.put_float(float(ev[5]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.FALL:
			var id: = b.get_u32()
			var zone: = b.get_u8()
			var body: = b.get_8()
			var at: = NetGame._gv3(b)
			var dir: = NetGame._gv3(b)
			var seed: = b.get_u32()
			return [code, id, zone, body, at, dir, seed]
		Ev.THROW:
			var id: = b.get_u32()
			var vel: = NetGame._gv3(b)
			var spin: = NetGame._gv3(b)
			var flail: = float(b.get_u8()) / 255.0
			var g: = b.get_float()
			return [code, id, vel, spin, flail, g]
	return []







func test_report(r: Dictionary) -> void :
	r["body_falls"] = applied
	r["body_claims"] = int(BODY_FALL.stats.get("claims", 0))
	r["body_throws"] = throws_applied
	r["body_throw_rigs"] = int(BODY_FALL.stats.get("throws", 0))
	for o in game.soldiers:
		if not is_instance_valid(o):
			continue
		var id: int = (o as Soldier).get_instance_id()
		if (o as Soldier).rifle_down:
			_rifles_down[id] = true
		elif _rifles_down.has(id):
			_rifles_up[id] = true
	r["body_rifles"] = [_rifles_down.size(), _rifles_up.size()]



	for o in game.soldiers:
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		var id: int = s.get_instance_id()
		var up: = not s.dead and not s.downed and not s.revive_due\
		and s.blast_state == Soldier.Blast.NONE
		var held: bool = up and ((s.body_fall != null and s.body_fall.holds_standing())\
		or (s._pose != null and s._pose.lie_clip != null and s._pose.lie_w > 0.002))
		if held:
			_held_runs[id] = int(_held_runs.get(id, 0)) + 1
			if int(_held_runs[id]) >= 2:
				_held_men[id] = true
		else:
			_held_runs.erase(id)
	r["body_held_up"] = _held_men.size()
	r["body_handed_back"] = int(BODY_FALL.stats.get("handed_back", 0))

	r["brew_fired"] = BrewBlast.fired
	var cooked: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and v.cooked:
			cooked += 1
	r["brew_cooked"] = cooked


var _rifles_down: = {}
var _rifles_up: = {}
var _held_runs: = {}
var _held_men: = {}


func test_finish(last: Dictionary) -> int:
	var joiner: = int(last.get("body_falls", 0))
	var claims: = int(last.get("body_claims", 0))


	var ok: = sent == 0 or (joiner > 0 and absi(sent - joiner) <= maxi(2, sent / 5))
	if _stage:
		ok = ok and _staged > 0 and sent > 0
	print("[nettest] %s  body falls host sent %d, joiner began %d (%d on a rig of its own)%s" % [
		"PASS" if ok else "FAIL", sent, joiner, claims, 
		", %d shot down for it" % _staged if _stage else ""])
	var j_thr: = int(last.get("body_throws", 0))
	var j_rigs: = int(last.get("body_throw_rigs", 0))
	var ok2: = throws_sent == 0 or (j_thr > 0 and absi(throws_sent - j_thr) <= maxi(2, throws_sent / 5))
	if _stage_throw:
		ok2 = ok2 and _thrown > 0 and throws_sent > 0
	if throws_sent > 0 or _stage_throw:
		print("[nettest] %s  body throws host sent %d, joiner received %d (%d on a body of its own)%s" % [
			"PASS" if ok2 else "FAIL", throws_sent, j_thr, j_rigs, 
			", %d thrown for it" % _thrown if _stage_throw else ""])


	var jr: Array = last.get("body_rifles", [0, 0])
	var ok3: = Soldier.fetches == 0 or (int(jr[0]) > 0 and int(jr[1]) > 0)


	var trip_up: = 0
	var trip_armed: = 0
	if _stage_trip:
		for o in _trip_men:
			if not is_instance_valid(o):
				continue
			var s: = o as Soldier
			if s.dead or s.downed:
				continue
			trip_up += 1
			if not s.rifle_down and s.blast_state == Soldier.Blast.NONE:
				trip_armed += 1
		ok3 = ok3 and _tripped > 0 and trip_up > 0 and trip_armed == trip_up and Soldier.fetches > 0
	if Soldier.fetches > 0 or _stage_throw or _stage_trip:
		print("[nettest] %s  rifles the host's men picked up %d; on the joiner seen on the ground %d, taken up again %d%s" % [
			"PASS" if ok3 else "FAIL", Soldier.fetches, int(jr[0]), int(jr[1]), 
			"; %d tripped for it, %d of the %d on their feet again with their rifles in hand" % [
				_tripped, trip_armed, trip_up] if _stage_trip else ""])



	var held: = int(last.get("body_held_up", 0))
	var ok4: = held == 0 and ( not _stage_hurt or (_hurt > 0 and Soldier.rig_limps > 0))
	if _stage_hurt or held > 0:
		print("[nettest] %s  men up on their feet with a body or a lie on the joiner's copy %d%s; joiner handed back %d" % [
			"PASS" if ok4 else "FAIL", held, 
			", %d hurt and thrown for it, the host handed back %d" % [_hurt, Soldier.rig_limps] if _stage_hurt else "", 
			int(last.get("body_handed_back", 0))])
	var ok5: = true
	if _stage_brew:
		var jf: = int(last.get("brew_fired", -1))
		var jc: = int(last.get("brew_cooked", 0))
		ok5 = _brew_fired == 1 and _brew_thrown > 0 and jf == 0 and jc >= 1
		print("[nettest] %s  the brew-up's blow: a tank cooked off on the host with %d men in its blast, its blow fired %d and threw %d; the joiner's copy cooked off (%d hulls cooked there), its blow fired there %d (the host's alone)" % [
			"PASS" if ok5 else "FAIL", _brew_men, _brew_fired, _brew_thrown, jc, jf])
	return 0 if ok and ok2 and ok3 and ok4 and ok5 else 1
