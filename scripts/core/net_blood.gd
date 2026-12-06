class_name NetBlood
extends NetPart

































enum Ev{PRIM = 208, WOUND = 209, SPLAT = 210}

var sent: = 0
var applied: = 0

var splats_sent: = 0
var splats_taken: = 0


var wounds_seen: = 0





var _stage: = UserArgs.args.has("--nettest-blood")
var _staged: = false
var _staged_ids: Array[int] = []
var _staged_splats: Array = []

var _staged_floors: Array[int] = []


func event_range() -> Vector2i:
	return Vector2i(208, 215)


func reset_host() -> void :
	sent = 0
	splats_sent = 0


func reset_client() -> void :
	applied = 0
	splats_taken = 0



func ev_prim(idx: int) -> void :
	if not ng.is_live():
		return
	var f: = Blood.field(game)
	if f == null:
		return
	var ev: = _prim_event(f, idx)
	if ev.is_empty():
		return
	sent += 1
	ng.rec(ev)



func ev_wound(s: Soldier, at: Vector3, dir: Vector3, dmg: float) -> void :
	if not ng.is_live():
		return
	var id: = ng.id_of(s)
	if id == 0:
		return
	ng.rec([Ev.WOUND, id, at, dir, dmg])



func ev_splat(tile: int, slot: int, how: = 1) -> void :
	if not ng.is_live():
		return
	var ev: = _splat_event(tile, slot, how)
	if ev.is_empty():
		return
	splats_sent += 1
	ng.rec(ev)




func _splat_event(tile: int, slot: int, how: int) -> Array:
	var sp = Blood.BLOOD_SPLAT.have(game)
	if sp == null:
		return []
	var row: PackedFloat32Array = sp.row_of(tile, slot)
	if row.is_empty():
		return []
	return [Ev.SPLAT, tile, slot, how, Blood.clock() - row[Blood.BLOOD_SPLAT.WHEN], row]


func host_join_events() -> Array:
	var out: Array = []
	var f: = Blood.field(game)
	if f != null:
		for idx in f.live_ids():
			var ev: = _prim_event(f, idx)
			if not ev.is_empty():
				out.append(ev)
	var sp = Blood.BLOOD_SPLAT.have(game)
	if sp != null:
		for e: Array in sp.live():
			var sev: = _splat_event(int(e[0]), int(e[1]), 0)
			if not sev.is_empty():
				out.append(sev)
	return out


func _prim_event(f: BloodField, idx: int) -> Array:
	var d: = f.data(idx)
	if d.is_empty():
		return []
	var now: = Blood.clock()
	var b: Vector4 = d[2]
	var c: Vector4 = d[3]


	return [Ev.PRIM, idx, int(d[0]), d[1], Vector4(b.x, now - b.y, b.z, b.w), 
		Vector4(now - c.x if c.x > 0.0 else -1.0, c.y, c.z, c.w)]


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.PRIM:
			var f: = Blood.field(game)
			if f == null:
				return
			var now: = Blood.clock()
			var b: Vector4 = ev[4]
			var c: Vector4 = ev[5]
			f.put(int(ev[1]), int(ev[2]), ev[3], Vector4(b.x, now - b.y, b.z, b.w), 
				Vector4(now - c.x if c.x >= 0.0 else 0.0, c.y, c.z, c.w))

			Blood.BLOOD_FLOORS.sync(game, int(ev[1]))
			applied += 1
		Ev.WOUND:
			var s = ng.obj(int(ev[1]))
			if s != null and is_instance_valid(s) and s is Soldier:
				Blood.hit_seen(s, ev[2], ev[3], float(ev[4]))


				if not (s as Soldier).below and Blood.enabled and BloodMist.enabled:
					wounds_seen += 1
			applied += 1
		Ev.SPLAT:
			var sp = Blood.BLOOD_SPLAT.of(game)
			if sp == null:
				return
			var row: PackedFloat32Array = (ev[5] as PackedFloat32Array).duplicate()
			row[Blood.BLOOD_SPLAT.WHEN] = Blood.clock() - float(ev[4])
			if int(ev[3]) > 0:
				sp.lay_at(int(ev[1]), int(ev[2]), row, int(ev[3]) == 1)
			else:
				sp.put(int(ev[1]), int(ev[2]), row)
			splats_taken += 1
			applied += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.PRIM:
			b.put_u16(int(ev[1]))
			b.put_u8(int(ev[2]))
			_v4(b, ev[3])
			_v4(b, ev[4])
			_v4(b, ev[5])
		Ev.WOUND:
			b.put_u32(int(ev[1]))
			NetGame._v3(b, ev[2])
			NetGame._v3(b, ev[3])
			b.put_float(float(ev[4]))
		Ev.SPLAT:
			b.put_u16(int(ev[1]))
			b.put_u8(int(ev[2]))
			b.put_u8(int(ev[3]))
			b.put_float(float(ev[4]))
			var row: PackedFloat32Array = ev[5]
			for i in Blood.BLOOD_SPLAT.ROW:
				if i != Blood.BLOOD_SPLAT.WHEN:
					b.put_float(row[i])


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.PRIM:
			var idx: = b.get_u16()
			var kind: = b.get_u8()
			var va: = _gv4(b)
			var vb: = _gv4(b)
			var vc: = _gv4(b)
			return [code, idx, kind, va, vb, vc]
		Ev.WOUND:
			var id: = b.get_u32()
			var at: = NetGame._gv3(b)
			var dir: = NetGame._gv3(b)
			var dmg: = b.get_float()
			return [code, id, at, dir, dmg]
		Ev.SPLAT:
			var tile: = b.get_u16()
			var slot: = b.get_u8()
			var how: = b.get_u8()
			var age: = b.get_float()
			var row: = PackedFloat32Array()
			row.resize(Blood.BLOOD_SPLAT.ROW)
			for i in Blood.BLOOD_SPLAT.ROW:
				if i != Blood.BLOOD_SPLAT.WHEN:
					row[i] = b.get_float()
			return [code, tile, slot, how, age, row]
	return []


static func _v4(b: StreamPeerBuffer, v: Vector4) -> void :
	b.put_float(v.x)
	b.put_float(v.y)
	b.put_float(v.z)
	b.put_float(v.w)


static func _gv4(b: StreamPeerBuffer) -> Vector4:
	var x: = b.get_float()
	var y: = b.get_float()
	var z: = b.get_float()
	var w: = b.get_float()
	return Vector4(x, y, z, w)


func host_physics(_delta: float) -> void :
	if not _stage or _staged or not ng.test_running():
		return
	if ng._test_t0 < 0 or Time.get_ticks_msec() - ng._test_t0 < 6000:
		return
	_staged = true
	var f: = Blood.field(game)
	if f == null:
		print("[nettest] host: no blood field to stage in")
		return
	var at: = Vector3.INF
	var man: Soldier = null
	for o in game.soldiers:
		var s: = o as Soldier
		if s != null and is_instance_valid(s) and s.team == 0 and not s.dead and not s.below\
		and not s.on_hull and not s.stowed():
			at = s.global_position + Vector3(2.5, 0.0, 2.5)
			man = s
			break
	if at == Vector3.INF:
		print("[nettest] host: no man on the ground to stage blood beside")
		return
	var now: = Blood.clock()
	_staged_ids.append(f.add_pool(at, Vector2(1.0, 0.0), 1.2, 0.45, now - 30.0, 0.15, 
		Vector2(0.25, 0.1)))
	var a: = at + Vector3(0.6, 0.0, 0.0)
	var along: = 0.0
	for k in 3:
		var b: = a + Vector3(1.8, 0.0, 0.4 * float(k))
		_staged_ids.append(f.add_trail(BloodField.Kind.SMEAR, a, b, Blood.SMEAR_W, 
			1.0 - 0.2 * float(k), 0.8 - 0.2 * float(k), now, along, 0.37))
		along += a.distance_to(b)
		a = b
	for idx in _staged_ids:
		ev_prim(idx)
	print("[nettest] host: a pool and a drag of three stretches laid at %s (%s)" % [at, _staged_ids])


	if man != null and is_instance_valid(man) and not man.dead:
		Blood.hit(man, man.global_position + Vector3.UP * 1.3, Vector3(1.0, -0.05, 0.3).normalized(), 30.0)
		print("[nettest] host: a round's wound staged on its first man")


	var sp = Blood.BLOOD_SPLAT.of(game)
	if sp != null:
		_staged_splats = sp.stage(at)
		print("[nettest] host: %d marks of a wall's and a floor's blood laid at %s" % [_staged_splats.size(), at])
	_stage_floors(f, now)




func _stage_floors(f: BloodField, now: float) -> void :
	if not Blood.BLOOD_FLOORS.on:
		return
	for bld: BuildingGen.Building in game.arena.buildings:
		if bld.fallen or bld.block != null or bld.hall != null or bld.wings.is_empty():
			continue
		var w: Rect2 = bld.wings[0]
		if w.size.x < 3.0 or w.size.y < 3.0:
			continue
		var c: = Vector3(w.get_center().x, bld.centre.y + 0.02, w.get_center().y)
		if not Blood.BLOOD_SPLAT.in_it(game, bld, c):
			continue
		_staged_floors.append(f.add_pool(c, Vector2(1.0, 0.0), 0.9, 0.31, now - 40.0, 0.12, Vector2(0.2, 0.05)))
		_staged_floors.append(f.add_trail(BloodField.Kind.SMEAR, c, c + Vector3(0.9, 0.0, 0.2), Blood.SMEAR_W, 0.9, 0.6, now, 0.0, 0.61))
		for idx in _staged_floors:
			Blood._sent(game, idx)
		print("[nettest] host: a pool and a drag laid on a house's floor at %s (%s)" % [c, _staged_floors])
		return
	print("[nettest] host: no house on this map to lay blood in")




static func _floor_key(fl, idx: int) -> int:
	var rows: Array = fl.place(idx)
	if rows.is_empty():
		return 0
	return ("%.2f" % ((rows[0] as Array)[0] as Vector3).y).hash()





static func _shape_key(f: BloodField, idx: int) -> int:
	var d: = f.data(idx)
	if d.is_empty():
		return 0
	var a: Vector4 = d[1]
	var b: Vector4 = d[2]
	var c: Vector4 = d[3]
	return ("%d|%.5f|%.5f|%.5f|%.5f|%.5f|%.5f|%.5f|%.5f|%.5f|%.5f" % [int(d[0]), a.x, a.y, a.z, a.w, 
		b.x, b.z, b.w, c.y, c.z, c.w]).hash()



static func _splat_key(sp, tile: int, slot: int) -> int:
	var row: PackedFloat32Array = sp.row_of(tile, slot)
	if row.is_empty():
		return 0
	var t: = ""
	for i in row.size():
		if i != Blood.BLOOD_SPLAT.WHEN:
			t += "%.4f|" % row[i]
	return t.hash()


func test_report(r: Dictionary) -> void :
	var f: = Blood.field(game)
	r["blood_prims"] = f.count if f != null else 0
	r["blood_applied"] = applied
	var shapes: = {}
	if f != null:
		for idx in f.live_ids():
			shapes[idx] = _shape_key(f, idx)
	r["blood_shapes"] = shapes

	var marks: = {}
	var sp = Blood.BLOOD_SPLAT.have(game)
	if sp != null:
		for e: Array in sp.live():
			marks["%d/%d" % [int(e[0]), int(e[1])]] = _splat_key(sp, int(e[0]), int(e[1]))
	r["splat_marks"] = marks
	r["splats_taken"] = splats_taken

	var floors: = {}
	var fl = Blood.BLOOD_FLOORS.have(game)
	if fl != null:
		for idx: int in fl._at:
			floors[idx] = _floor_key(fl, idx)
	r["blood_floors"] = floors


	r["mist_wounds"] = wounds_seen
	r["mist_taken"] = BloodMist.taken
	r["mist_drawn"] = BloodMist.taken - BloodMist.unseen

	r["mist_bursts"] = BloodMist.bursts


func test_finish(last: Dictionary) -> int:
	var f: = Blood.field(game)
	var host: = f.count if f != null else 0
	var joiner: = int(last.get("blood_prims", 0))



	var ok: = host == 0 or (joiner > 0 and absi(host - joiner) <= maxi(8, host / 10))
	print("[nettest] %s  blood primitives host %d joiner %d (applied %d, sent %d)" % [
		"PASS" if ok else "FAIL", host, joiner, int(last.get("blood_applied", 0)), sent])
	var fails: = 0 if ok else 1


	var shapes: Dictionary = last.get("blood_shapes", {})
	var both: = 0
	var same: = 0
	if f != null:
		for k in shapes:
			var idx: = int(k)
			if f.kind_of(idx) < 0:
				continue
			both += 1
			if _shape_key(f, idx) == int(shapes[k]):
				same += 1
	var ok2: = both == 0 or same >= both - maxi(3, both / 10)
	print("[nettest] %s  blood shapes on the joiner are the host's, number for number: %d of %d" % [
		"PASS" if ok2 else "FAIL", same, both])
	if not ok2:
		fails += 1


	var mw: = int(last.get("mist_wounds", 0))
	var mt: = int(last.get("mist_taken", 0))
	var ok_m: = mw == 0 or mt >= mw
	print("[nettest] %s  the joiner's mist took every wound it drew: %d of %d (%d drawn on its screen, %d as the baked burst)%s" % [
		"PASS" if ok_m else "FAIL", mini(mt, mw), mw, int(last.get("mist_drawn", 0)), 
		int(last.get("mist_bursts", 0)), "" if Blood.enabled else " -- BLOOD off here"])
	if not ok_m:
		fails += 1


	var marks: Dictionary = last.get("splat_marks", {})
	var sp = Blood.BLOOD_SPLAT.have(game)
	var mine: = 0
	var alike: = 0
	if sp != null:
		for e: Array in sp.live():
			mine += 1
			var k: = "%d/%d" % [int(e[0]), int(e[1])]
			if marks.has(k) and int(marks[k]) == _splat_key(sp, int(e[0]), int(e[1])):
				alike += 1
	var ok_s: = alike >= mine - maxi(3, mine / 20) and marks.size() <= mine + maxi(3, mine / 20)
	print("[nettest] %s  blood on walls and floors: %d marks on the host, %d on the joiner, %d alike number for number (sent %d, taken %d)" % [
		"PASS" if ok_s else "FAIL", mine, marks.size(), alike, splats_sent, int(last.get("splats_taken", 0))])
	if not ok_s:
		fails += 1
	if _stage and not _staged_splats.is_empty():
		var had: = 0
		for e: Array in _staged_splats:
			var k: = "%d/%d" % [int(e[0]), int(e[1])]
			if sp != null and marks.has(k) and int(marks[k]) == _splat_key(sp, int(e[0]), int(e[1])):
				had += 1
		var ok_t: = had == _staged_splats.size()
		print("[nettest] %s  the staged wall's and floor's marks on the joiner as laid: %d of %d" % [
			"PASS" if ok_t else "FAIL", had, _staged_splats.size()])
		if not ok_t:
			fails += 1


	var floors: Dictionary = last.get("blood_floors", {})
	var fl = Blood.BLOOD_FLOORS.have(game)
	var mine_f: = 0
	var held_f: = 0
	var alike_f: = 0
	var odd: = ""
	if fl != null:
		for idx: int in fl._at:
			mine_f += 1
			if not shapes.has(idx) or int(shapes[idx]) != _shape_key(f, idx):
				continue
			held_f += 1
			if floors.has(idx) and int(floors[idx]) == _floor_key(fl, idx):
				alike_f += 1
			elif odd.length() < 200:
				var od: = f.data(idx)
				odd += " (%d kind %d at %.1f %.1f, %.2f up: the joiner's %s)" % [idx, int(od[0]), (od[1] as Vector4).x, (od[1] as Vector4).y, 
					(od[2] as Vector4).w, "on another floor" if floors.has(idx) else "on none"]
	var ok_f: = alike_f >= held_f - maxi(1, held_f / 20) and floors.size() <= mine_f + maxi(3, mine_f / 20)
	print("[nettest] %s  blood that lies on floors: %d on the host, %d on the joiner; of the %d it holds as the host does %d on the same floor%s" % [
		"PASS" if ok_f else "FAIL", mine_f, floors.size(), held_f, alike_f, odd])
	if not ok_f:
		fails += 1
	if _stage and not _staged_floors.is_empty():
		var lay: = 0
		for idx in _staged_floors:
			if fl != null and floors.has(idx) and int(floors[idx]) == _floor_key(fl, idx):
				lay += 1
		var ok_g: = lay == _staged_floors.size()
		print("[nettest] %s  the pool and the drag staged in a house drawn on the joiner's floor: %d of %d" % [
			"PASS" if ok_g else "FAIL", lay, _staged_floors.size()])
		if not ok_g:
			fails += 1
	if _stage:
		var got: = 0
		for idx in _staged_ids:
			if shapes.has(idx) and int(shapes[idx]) == _shape_key(f, idx):
				got += 1
		var ok3: = not _staged_ids.is_empty() and got == _staged_ids.size()
		print("[nettest] %s  the staged pool and drag on the joiner as laid (sources, run, metres along): %d of %d" % [
			"PASS" if ok3 else "FAIL", got, _staged_ids.size()])
		if not ok3:
			fails += 1
	return fails
