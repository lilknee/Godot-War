class_name NetPostRunners
extends NetPart

























const CT: = preload("res://scripts/units/carry_take.gd")
const CB: = preload("res://scripts/units/carry_body.gd")

const KIND_CARRY: = 113
const KIND_POST: = 114

const STALE_MS: = 900
const WHY: Array[String] = ["", "RUNNERS ARE OFF", "THE OUTPOST IS LOST", "3 RUNNERS AT MOST", "CUT OFF FROM ITS FOB", 
	"NO MANPOWER", "MEDEVACS ARE OFF", "THE OUTPOST IS NOT UP", "ITS PAIR IS HERE", "ON THEIR WAY", "NOT ENOUGH SUPPLY"]

static var on: bool = not UserArgs.args.has("--nonetpostrunners")


var _carry: = {}

var _posts: = {}

var _host_carried: = {}
var _seen_carry: = {}
var _drawn_carry: = {}


func kinds() -> Array[int]:
	return [KIND_CARRY, KIND_POST]


func reset_host() -> void :
	_host_carried.clear()


func reset_client() -> void :
	for s in _carry.keys():
		_end(s, false)
	_carry.clear()
	for pid in _posts.keys():
		_forget_post(pid)
	_posts.clear()
	_seen_carry.clear()
	_drawn_carry.clear()


static func _why(s: String) -> int:
	var i: = WHY.find(s)
	return i if i >= 0 else 0


static func _i16(v: float, k: float) -> int:
	return clampi(int(round(v * k)), -32767, 32767)






var _block_at: = -1


func _stage_block() -> void :
	for o in Outpost.live:
		if o == null or o.game != game or o.ruin or not o.built or o.link == null or not o.link.done():
			continue
		var bk: = OutpostBlock.of(o)
		if bk == null:
			continue
		var now: = Time.get_ticks_msec()
		if _block_at < 0:
			_block_at = now
			bk.raise_block()
		elif now - _block_at > 12000 and bk.blown and not bk.up:
			bk.raise_block()
		elif now - _block_at > 8000 and not bk.blown:
			bk.blow()
		return


func host_pack(b: StreamPeerBuffer) -> int:
	if not on or not OutpostRunners.on or game == null or Outpost.live.is_empty():
		return 0
	if NetOutpostTest.on:
		_stage_block()
	var n: = 0
	for o in Outpost.live:
		if o == null or o.game != game or o.ruin or o.fob == null or o.runners == null:
			continue
		var pid: = ng.id_of(o.fob)
		if pid <= 0:
			continue
		var r = o.runners

		var bare: bool = ReplayRec.solo and Net.role == Net.Role.OFF and r.medics == null
		var m: = OutpostPanel.men_of(null if bare else o)
		if bare:
			m.runners = (r.men as Array).size()
			m.coming = maxi(int(r.count()) - int(m.runners), 0)
			m.why_runner = String(r.can_buy())
		b.put_u32(pid)
		b.put_u8(KIND_POST)
		b.put_u8(clampi(int(m.runners), 0, 255))
		b.put_u8(clampi(int(m.coming), 0, 255))
		b.put_u8(clampi(int(m.medevacs), 0, 255))
		b.put_u8(clampi(int(m.medevacs_coming), 0, 255))
		b.put_u8(_why(String(m.why_runner)))
		b.put_u8(_why(String(m.why_medevacs)))
		var mask: = 0
		var lanes: Array = r._ready
		for lane in mini(lanes.size(), 8):
			if not (lanes[lane] as Array).is_empty():
				mask |= 1 << lane

		if o.block != null and is_instance_valid(o.block):
			mask |= (128 if o.block.up else 0) | (64 if o.block.blown else 0)
		b.put_u8(mask)
		b.put_u8(255 if (r._landed as Array).is_empty() else clampi(int(r._landed_ammo), 0, 2))
		n += 1
		for man in r.men:
			var cb = man.carry
			if cb == null or man.brain == null or not is_instance_valid(man.brain):
				continue
			var s = man.brain.body
			if s == null or not is_instance_valid(s):
				continue
			var sid: = ng.id_of(s)
			if sid <= 0:
				continue
			_host_carried[sid] = true
			b.put_u32(sid)
			b.put_u8(KIND_CARRY)
			b.put_u32(pid)
			b.put_u8(int(cb.act))
			b.put_u8(int(cb.row) + 1)
			b.put_u16(clampi(int(round(float(cb.t) * 100.0)), 0, 65535))
			b.put_u8(int(cb.from_row) + 1)
			b.put_u16(clampi(int(round(float(cb.from_t) * 100.0)), 0, 65535))
			b.put_u8(int(round(clampf(float(cb.mix), 0.0, 1.0) * 255.0)))
			b.put_u8(int(round(clampf(float(cb.w), 0.0, 1.0) * 255.0)))
			b.put_u8((1 if bool(cb.on) else 0) | (int(cb.held[0]) << 1) | (int(cb.held[1]) << 2))
			for side in 2:
				var x: Transform3D = cb.rest[side]
				b.put_16(_i16(x.origin.x, 50.0))
				b.put_16(_i16(x.origin.y, 100.0))
				b.put_16(_i16(x.origin.z, 50.0))
				b.put_16(_i16(atan2(x.basis.x.x, x.basis.x.z), 10000.0))
			n += 1
	return n




func client_unpack(kind: int, id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind == KIND_POST:
		var v: Array = [b.get_u8(), b.get_u8(), b.get_u8(), b.get_u8()]
		var w1: = b.get_u8()
		var w2: = b.get_u8()
		var mask: = b.get_u8()
		var landed: = b.get_u8()
		var f = ng.obj(id)
		if f == null or not is_instance_valid(f) or not (f is Fob) or f.outpost == null:
			return
		var post: Outpost = f.outpost
		post.set_meta(&"op_men", [v[0], v[1], v[2], v[3], WHY[mini(w1, WHY.size() - 1)], WHY[mini(w2, WHY.size() - 1)]])
		post.set(&"landed", 0 if landed == 255 else landed)
		if (mask & 192) != 0 or post.block != null:
			var bk: = OutpostBlock.of(post)
			if bk != null:
				bk.said((mask & 128) != 0, (mask & 64) != 0)
		_post_crates(post, id, mask & 63, landed)
		return
	var pid: = b.get_u32()
	var act: = b.get_u8()
	var row: = int(b.get_u8()) - 1
	var t: = float(b.get_u16()) / 100.0
	var from_row: = int(b.get_u8()) - 1
	var from_t: = float(b.get_u16()) / 100.0
	var mix: = float(b.get_u8()) / 255.0
	var w: = float(b.get_u8()) / 255.0
	var bits: = b.get_u8()
	var rest: Array[Transform3D] = []
	for side in 2:
		var x: = float(b.get_16()) / 50.0
		var y: = float(b.get_16()) / 100.0
		var z: = float(b.get_16()) / 50.0
		var a: = float(b.get_16()) / 10000.0
		var fw: = Vector3(sin(a), 0.0, cos(a))
		rest.append(Transform3D(Basis(fw, Vector3.UP, fw.cross(Vector3.UP)), Vector3(x, y, z)))
	var o = ng.obj(id)
	if not on or o == null or not is_instance_valid(o) or not (o is Soldier):
		return
	var s: Soldier = o
	var e: Dictionary = _carry.get(s, {})
	var cb = e.get("cb")
	if cb == null:
		var pf = ng.obj(pid)
		var holder: Node = pf if pf != null and is_instance_valid(pf) and pf is Node else game
		var mesh: Mesh = Outpost.part("crate", HescoFob.style_of(pf if pf != null and is_instance_valid(pf) else null))
		if mesh == null:
			return
		cb = CB.new()
		var pair: Array = []
		for side in 2:
			var c: MeshInstance3D = CB.make_crate(holder, mesh)
			c.global_transform = rest[side]
			pair.append(c)
		cb.adopt(pair[CT.LEFT], pair[CT.RIGHT], Outpost.CRATE.y)
		s.set(&"carry2", cb)
		e = {"cb": cb, "last": s.global_position, "row": -2}
	cb.act = act
	cb.row = row
	cb.from_row = from_row
	cb.from_t = from_t
	cb.mix = mix
	cb.w = w
	cb.on = (bits & 1) != 0
	cb.held[CT.LEFT] = (bits >> 1) & 1
	cb.held[CT.RIGHT] = (bits >> 2) & 1

	if int(e.get("row", -2)) != row or absf(float(cb.t) - t) > 0.2:
		cb.t = t
		if act == CB.Act.WALK:

			cb.walk_m = t / maxf(CT.length(CT.Row.CARRY), 0.01) * CT.stride(CT.Row.CARRY)
	cb.rest[CT.LEFT] = rest[CT.LEFT]
	cb.rest[CT.RIGHT] = rest[CT.RIGHT]
	e["row"] = row
	e["post"] = pid
	e["seen"] = Time.get_ticks_msec()
	_carry[s] = e
	_seen_carry[id] = true


func client_physics(_rt: int) -> void :
	var dt: = 1.0 / float(maxi(Engine.physics_ticks_per_second, 1))
	for pid in _posts:
		var calc: OutpostRunners = (_posts[pid] as Dictionary).calc
		if calc != null and not calc._lowering.is_empty():
			calc._lower_tick(dt)
	if _carry.is_empty():
		return
	var now: = Time.get_ticks_msec()
	for s in _carry.keys():
		var e: Dictionary = _carry[s]
		if not is_instance_valid(s) or s.dead:
			_end(s, false)
			_carry.erase(s)
			continue
		var cb = e.cb
		if now - int(e.get("seen", now)) > STALE_MS:
			_end(s, true)
			_carry.erase(s)
			continue
		var here: Vector3 = s.global_position
		var last: Vector3 = e.get("last", here)
		var moved: = Vector2(here.x - last.x, here.z - last.z).length()
		if moved > 1.5:
			moved = 0.0
		e["last"] = here
		var was_t: float = cb.t
		cb.advance(dt, moved)

		if int(cb.act) == CB.Act.WALK and moved <= 0.0:
			cb.t = was_t
		if Engine.get_frames_drawn() - int(cb.placed_frame) > 20:
			cb.place_blind(here, - s.global_transform.basis.z)
		elif float(cb.w) >= 0.9 and bool(cb.call("carrying")):
			_drawn_carry[ng.id_of(s)] = true




func _end(s, keep: bool) -> void :
	var e: Dictionary = _carry.get(s, {})
	var cb = e.get("cb")
	if cb == null:
		return
	var pair: Array = cb.give_up()
	if is_instance_valid(s):
		s.set(&"carry2", null)
	var pid: = int(e.get("post", 0))
	if keep and _posts.has(pid):
		var rec: Dictionary = _posts[pid]
		_free(rec.get("landed", []))
		rec["landed"] = pair
		rec["kept"] = Time.get_ticks_msec()
	else:
		_free(pair)


static func _free(pair) -> void :
	if not (pair is Array):
		return
	for c in pair:
		if c != null and is_instance_valid(c):
			c.queue_free()


func _forget_post(pid) -> void :
	var rec: Dictionary = _posts.get(pid, {})
	_free(rec.get("landed", []))
	var calc = rec.get("calc")
	if calc != null:
		calc.call("_free_ready")




func _post_crates(post: Outpost, pid: int, mask: int, landed: int) -> void :
	if not on:
		return
	var rec: Dictionary = _posts.get(pid, {})
	if rec.is_empty():
		rec = {"calc": OutpostRunners.new(post), "landed": [], "kept": 0}
		_posts[pid] = rec
	var calc: OutpostRunners = rec.calc
	if calc.post != post:
		calc.call("_free_ready")
		calc = OutpostRunners.new(post)
		rec["calc"] = calc
	var lanes: Array = calc._ready
	for lane in lanes.size():
		var want: = ((mask >> lane) & 1) == 1
		var have: = not (lanes[lane] as Array).is_empty()
		if want and not have and post.link != null and post.link.sid != 0:
			calc._lay_ready(lane)
		elif have and not want:
			calc._free_pair(lanes[lane])
			lanes[lane] = []
	if landed == 255 and not (rec.landed as Array).is_empty() and Time.get_ticks_msec() - int(rec.kept) > 1200:
		_free(rec.landed)
		rec["landed"] = []




func test_report(r: Dictionary) -> void :
	var posts: = 0
	var men: = 0
	for o in Outpost.live:
		if o == null or o.game != game or o.ruin or not o.has_meta(&"op_men"):
			continue
		posts += 1
		men += int((o.get_meta(&"op_men") as Array)[0])
	r["postmen_posts"] = posts
	r["postmen_runners"] = men
	r["postmen_carried"] = _seen_carry.size()
	r["postmen_drawn"] = _drawn_carry.size()
	r["postmen_take"] = 1 if CT.ready() else 0
	r["postmen_blocks"] = _blocks()



func _blocks() -> Array:
	var n_up: = 0
	var n_blown: = 0
	for o in Outpost.live:
		if o != null and o.game == game and o.block != null and is_instance_valid(o.block):
			n_up += 1 if o.block.up else 0
			n_blown += 1 if o.block.blown else 0
	return [n_up, n_blown]


func test_finish(last: Dictionary) -> int:

	if not on or not OutpostRunners.on:
		print("[nettest] SKIP  the observation posts' runners: off")
		return 0
	var posts: = 0
	var men: = 0
	for o in Outpost.live:
		if o == null or o.game != game or o.ruin or o.fob == null or o.runners == null:
			continue
		posts += 1
		men += (o.runners.men as Array).size()
	if posts == 0:
		print("[nettest] SKIP  the observation posts' runners: no post on the host")
		return 0
	var fails: = 0
	var jp: = int(last.get("postmen_posts", -1))
	var jm: = int(last.get("postmen_runners", -1))
	var ok: = jp == posts and jm == men
	print("[nettest] %s  the joiner's posts and their runners are the host's: the joiner %d posts %d runners, the host %d and %d" % [
		"PASS" if ok else "FAIL", jp, jm, posts, men])
	if not ok:
		fails += 1
	var hb: = _blocks()
	var jb: Array = last.get("postmen_blocks", [-1, -1])
	if int(hb[0]) + int(hb[1]) == 0:
		print("[nettest] SKIP  the posts' sandbag blocks: none laid on the host in this run")
	else:
		var ok_b: = int(hb[0]) == int(jb[0]) and int(hb[1]) == int(jb[1])
		print("[nettest] %s  the posts' sandbag blocks are the host's: the joiner %d up and %d blown, the host %d and %d" % [
			"PASS" if ok_b else "FAIL", int(jb[0]), int(jb[1]), int(hb[0]), int(hb[1])])
		if not ok_b:
			fails += 1
	if _host_carried.is_empty():
		print("[nettest] SKIP  a runner's crates on the joiner: none carried on the host in this run")
		return fails
	var carried: = int(last.get("postmen_carried", 0))
	var drawn: = int(last.get("postmen_drawn", 0))
	var take: = int(last.get("postmen_take", 0)) == 1
	var ok2: = take and carried >= 1 and drawn >= 1
	print("[nettest] %s  runners with crates: the host sent %d, the joiner had %d with crates and drew %d of them on the takes%s" % [
		"PASS" if ok2 else "FAIL", _host_carried.size(), carried, drawn, "" if take else "; the joiner has NO carry takes"])
	if not ok2:
		fails += 1
	return fails
