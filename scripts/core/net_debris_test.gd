class_name NetDebrisTest
extends NetPart



























static var stage: = UserArgs.args.has("--nettest-debris")

const STAGE_AFTER: = 3.0
const SEED: = 515151

var _t: = STAGE_AFTER
var _step: = 0
var _tank = null
var _men: Array = []
var _why: = ""
var _strikes0: = 0

var _staged: Array[int] = []

var _down_ids: Array[int] = []
var _struck: = 0



var _seen_down: = {}


func host_physics(delta: float) -> void :
	if not stage or _step >= 4 or ng._test_reports < 1 or game.get("arena") == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	var fx: = BlastDebris.of(game)
	if fx == null:
		_why = "no BlastDebris on the host (--noblastdebris?)"
		_step = 4
		return
	match _step:
		0:
			_tank = _stage_tank()
			_step = 1 if _tank != null else 4
			_t = 1.5
		1:
			_rehearse(fx)
			_step = 2
			_t = 1.0
		2:
			var v: Vehicle = _tank
			if v == null or not is_instance_valid(v) or v.dead:
				_why = "the staged T-90 was gone before its death"
				_step = 4
				return
			_strikes0 = BlastDebris.strikes
			game.shrapnel.seed_with(SEED)
			Vehicle.cook_always = true
			v.take_blast(v.max_hp() * 4.0)


			Vehicle.cook_always = false
			print("[nettest] host: the T-90 knocked out off the rehearsed seed, %d riflemen in its pieces' way" % _men.size())
			_step = 3
			_t = 7.0
		3:




			_struck = BlastDebris.strikes - _strikes0
			for man in _men:
				if not is_instance_valid(man):
					continue
				var s: = man as Soldier
				if s.dead or s.downed:
					_down_ids.append(int(ng.id_of(s)))
					if s.brain != null and is_instance_valid(s.brain):
						(s.brain as Node).set_physics_process(true)
				else:
					s.take_damage(100000.0, null)
			var p: = _beside_house()
			if p != Vector3.INF:
				var probe: = RandomNumberGenerator.new()
				probe.seed = SEED + 1
				_staged.append(int(probe.randi() & 2147483647))
				game.shrapnel.seed_with(SEED + 1)
				game.on_explosion(p + Vector3.UP * 0.4, 0, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
				print("[nettest] host: a shell burst beside a house at %s" % str(p.round()))
			else:
				print("[nettest] host: no house with open ground beside it on this map")
			_step = 4




func _rehearse(fx: BlastDebris) -> void :
	var v: Vehicle = _tank
	var probe: = RandomNumberGenerator.new()
	probe.seed = SEED
	var seed0: = int(probe.randi() & 2147483647)
	_staged.append(seed0)
	fx.dry = true
	fx.record = true
	fx.recorded.clear()
	fx.burst(v.global_position, v.global_position.y, Vector3.UP, 1.3, ExplosionFX.Kind.VEHICLE, false, seed0)
	fx.drain(50000000)
	fx.dry = false
	fx.record = false
	var rec: = fx.recorded.duplicate()
	var c: = v.global_position
	var spots: Array[Vector3] = []
	for i in range(0, rec.size(), 16):
		var shape: = int(rec[i])

		if float(BlastDebris.MASS[shape]) <= 0.0 or (fx.tag_of(i / 16) & 8) != 0:
			continue
		var p0: = Vector3(rec[i + 2], rec[i + 3], rec[i + 4])
		var v0: = Vector3(rec[i + 5], rec[i + 6], rec[i + 7])
		var tl: float = rec[i + 8]
		var k: float = BlastDebris.SHAPE_A[shape].x * BlastDebris.AIR_K[fx.tag_of(i / 16) & 7]
		var t: = tl * 0.5
		while t < tl - 0.03:
			var p: = BlastDebris._fly(p0, v0, k, t)
			var out: = Vector2(p.x - c.x, p.z - c.z).length()
			if p.y - rec[i + 10] > 0.6 and p.y - rec[i + 10] < 1.1 and out > 8.0 and out < 40.0:
				spots.append(Vector3(p.x, c.y, p.z))
				break
			t += 0.01
	_stand(spots, c)
	print("[nettest] host: the T-90's death rehearsed (%d pieces), %d riflemen stood where its big pieces come down" % [
		rec.size() / 16, _men.size()])






func _stand(spots: Array[Vector3], c: Vector3) -> void :
	if spots.is_empty():
		return
	var kinds: Array = []
	for i in spots.size():
		kinds.append(SoldierClass.Kind.RIFLEMAN)
	var sq: Squad = game._spawn_squad(0, game.squads.size(), spots[0], kinds)
	if sq == null:
		_why = "no section could be put down in the pieces' way"
		return

	sq.player = game.human_team(0)
	sq.objective = c
	var n: = 0
	for m in sq.members:
		var br: = m as SoldierBrain
		if br == null or n >= spots.size() or not is_instance_valid(br.body):
			continue
		var s: Soldier = br.body
		var feet: Vector3 = game._free_spot(spots[n])
		n += 1
		var face: = Vector3(c.x - feet.x, 0.0, c.z - feet.z)
		face = face.normalized() if face.length_squared() > 0.0001 else Vector3.FORWARD
		s.look_at_from_position(feet, feet + face, Vector3.UP)
		s.desired_facing = face
		s.reset_physics_interpolation()
		br.set_physics_process(false)
		_men.append(s)



func _stage_tank() -> Vehicle:
	for team in [1, 0]:
		var p: Vector3 = game._free_vehicle_spot(Vector3(20.0, 0.0, -30.0), [])
		var v: Vehicle = game.spawn_rts_vehicle(team, p, Vehicle.Kind.T90)
		if v == null:
			continue
		if v.kind != Vehicle.Kind.T90:
			game.vehicles.erase(v)
			v.queue_free()
			continue
		v.stop()
		v.set_physics_process(false)
		print("[nettest] host: a T-90 of side %d put at %s for the flung pieces" % [team, str(v.global_position.round())])
		return v
	_why = "no T-90 could be put on the map"
	print("[nettest] host: %s" % _why)
	return null



func _beside_house() -> Vector3:
	var arena = game.get("arena")
	for b in arena.buildings:
		if b.fallen or b.block != null:
			continue
		var c: Vector3 = b.centre
		var r: Rect2 = b.rect
		for p: Vector3 in [Vector3(c.x, 0.0, r.position.y - 1.2), Vector3(c.x, 0.0, r.end.y + 1.2), 
				Vector3(r.position.x - 1.2, 0.0, c.z), Vector3(r.end.x + 1.2, 0.0, c.z)]:
			var out: = (p - Vector3(c.x, 0.0, c.z)).normalized()
			if arena.building_at(p, 0.0) == null and arena.building_at(p + out * 4.0, 0.5) == null\
			and arena.solids_near(p + out * 3.0 + Vector3.UP, 2.4, 0.25).is_empty():
				return p
	return Vector3.INF



func client_physics(_rt: int) -> void :
	if not stage:
		return
	for o in game.soldiers:

		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s != null and (s.dead or s.downed):
			var id: = int(ng.id_of(s))
			if id != 0:
				_seen_down[id] = true


func test_report(r: Dictionary) -> void :


	if not BlastDebris.net_probe:
		return
	var rows: Array = []
	for k: int in BlastDebris.probe:
		var e: Array = BlastDebris.probe[k]
		rows.append([k, e[0], e[1], e[2]])
	r["debris_probe"] = rows
	r["debris_down"] = _seen_down.keys()


func test_finish(last: Dictionary) -> int:
	var mine: Dictionary = BlastDebris.probe
	var theirs: = {}
	for e in last.get("debris_probe", []):
		if e is Array and (e as Array).size() >= 4:
			theirs[int(e[0])] = [str(e[1]), int(e[2]), int(e[3])]
	if mine.is_empty() and theirs.is_empty():
		print("[nettest] SKIP  the flung pieces: no burst was kept on either screen (--nettest-debris keeps and stages them)%s" % (
			"" if _why == "" else ": " + _why))
		return 0
	var fails: = 0
	var found: = 0
	var thrown: = 0
	var others: = 0
	var staged_same: = 0
	var staged_n: = 0
	var big: = 0
	var bad: Array = []
	var apart: Array = []
	for k: int in mine:
		var m: Array = mine[k]
		big += int(m[1])
		var is_staged: = k in _staged
		if is_staged:
			staged_n += 1
		else:
			others += 1
		if not theirs.has(k):
			bad.append("seed %d: not on the joiner (the host found %s)" % [k, m[0]])
			continue
		var t: Array = theirs[k]
		if str(t[0]) == str(m[0]):
			found += 1
		else:
			bad.append("seed %d: host %s, joiner %s" % [k, m[0], t[0]])
		if int(t[1]) == int(m[1]) and int(t[2]) == int(m[2]):
			if is_staged:
				staged_same += 1
			else:
				thrown += 1
		elif str(t[0]) == str(m[0]):
			apart.append("seed %d (%s%s): host %d big pieces, joiner %d%s" % [k, m[0], ", staged" if is_staged else "", 
				m[1], t[1], "" if int(t[1]) != int(m[1]) else ", thrown another way"])



	var found_staged: = 0
	for k2: int in mine:
		if k2 in _staged and theirs.has(k2) and str((theirs[k2] as Array)[0]) == str((mine[k2] as Array)[0]):
			found_staged += 1
	var found_other: = found - found_staged
	var ok: = found_staged == staged_n and found_other * 5 >= others * 4
	print("[nettest] %s  the flung pieces: the joiner found what the host found to throw on %d of %d bursts (the staged ones %d of %d, the match's own %d of %d)%s" % [
		"PASS" if ok else "FAIL", found, mine.size(), found_staged, staged_n, found_other, others, 
		"" if bad.is_empty() else ": " + "; ".join(PackedStringArray(bad.slice(0, 4)))])
	if not ok:
		fails += 1





	if stage:
		var ok2: = staged_n > 0 and staged_same == staged_n
		print("[nettest] %s  the flung pieces: the joiner threw the staged bursts' big pieces the host's way on %d of %d (a T-90 on open ground, a shell beside a house)" % [
			"PASS" if ok2 else "FAIL", staged_same, staged_n])
		if not ok2:
			fails += 1
	if others > 0:
		var ok3: = thrown * 2 >= others
		print("[nettest] %s  the flung pieces: the match's other bursts thrown the host's way on %d of %d (%d big pieces in all)%s" % [
			"PASS" if ok3 else "FAIL", thrown, others, big, "" if apart.is_empty() else ": " + "; ".join(PackedStringArray(apart.slice(0, 4)))])
		if not ok3:
			fails += 1
	if stage:

		var theirs_down: = {}
		for id in last.get("debris_down", []):
			theirs_down[int(id)] = true
		var down: = _down_ids.size()
		var seen_down: = 0
		for id: int in _down_ids:
			if theirs_down.has(id):
				seen_down += 1
		var ok4: = _step >= 4 and _struck >= 1 and down >= 1 and seen_down == down
		print("[nettest] %s  the pieces strike: the host's pieces struck %d of %d riflemen stood in their way, %d of them down, and the joiner's screen has shown %d of those down%s" % [
			"PASS" if ok4 else "FAIL", _struck, _men.size(), down, seen_down, "" if _why == "" else " (" + _why + ")"])
		if not ok4:
			fails += 1
	return fails
