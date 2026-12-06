class_name NetTakes
extends NetPart





























const RT: = preload("res://scripts/units/run_cover_take.gd")
const RC: = preload("res://scripts/units/run_cover_body.gd")
const DT: = preload("res://scripts/units/drag_take.gd")
const DB: = preload("res://scripts/units/drag_body.gd")
const ST: = preload("res://scripts/units/scoot_take.gd")
const SB: = preload("res://scripts/units/scoot_body.gd")

const KIND_RUN: = 105
const KIND_DRAG: = 106
const KIND_SCOOT: = 107
const NAMES: = ["the run into cover", "the belt drag", "the scoot to cover"]
const HOLD_OFF: = 1.0
const STALE: = 1.5

const KEEP: = 8

const LETGO_WAIT: = 1.0



static var log_on: = UserArgs.args.has("--nettakeslog")

static var on: = not UserArgs.args.has("--nonettakes")



static var film_on: = UserArgs.args.has("--takefilm")
const FILM_ZOOM: = 10.0
static var stage_run: = UserArgs.args.has("--nettest-runcover")
static var stage_scoot: = UserArgs.args.has("--nettest-scoot")


var _was: Array = [{}, {}, {}]
var _off_at: Array = [{}, {}, {}]

var _buf: Array = [{}, {}, {}]

var _letgo_at: = {}


var _ever: Array = [{}, {}, {}]
var _worst: Array = [0.0, 0.0, 0.0]

var _raw: Array = [0.0, 0.0, 0.0]
var _worst_who: Array = ["", "", ""]
var _last: = {}
var _on_ticks: = {}
const ON_TICKS: = 20
const SEEN_W: = 0.25

var _st_t: = 0.0
var _st_men: Array = []
var _st_staged: = false
var _sc_t: = 0.0
var _sc_staged: = false
var _sc_men: Array = []


func kinds() -> Array[int]:
	return [KIND_RUN, KIND_DRAG, KIND_SCOOT]


static func _on(i: int) -> bool:
	match i:
		0:
			return RT.enabled
		1:
			return DT.enabled
		_:
			return ST.enabled




func reset_host() -> void :
	for i in 3:
		(_was[i] as Dictionary).clear()
		(_off_at[i] as Dictionary).clear()


func host_pack(b: StreamPeerBuffer) -> int:
	if not on or game == null or not (RT.enabled or DT.enabled or ST.enabled):
		return 0
	var n: = 0
	var now: = Time.get_ticks_msec()
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s):
			continue
		if RT.enabled:
			var rc = s.run_cover
			var on: bool = rc != null and (int(rc.act) != RC.Act.NONE or float(rc.drawn_w()) > 0.0)
			if _due(0, s, on, now):
				n += _pack_run(b, s, rc if on else null)
		if DT.enabled:
			var db = s.drag_body
			var on2: bool = db != null and (int(db.act) != DB.Act.NONE or float(db.sw) > 0.0)
			if _due(1, s, on2, now):
				n += _pack_drag(b, s, db if on2 else null)
		if ST.enabled:
			var sb = s.scoot_body
			var on3: bool = sb != null and int(sb.act) != SB.Act.NONE
			if _due(2, s, on3, now):
				n += _pack_scoot(b, s, sb if on3 else null)
	return n



func _due(i: int, s: Soldier, on: bool, now: int) -> bool:
	var key: = s.get_instance_id()
	var was: Dictionary = _was[i]
	var off: Dictionary = _off_at[i]
	if on:
		was[key] = true
		off.erase(key)
		return true
	if was.has(key):
		was.erase(key)
		off[key] = now
	if not off.has(key):
		return false
	if now - int(off[key]) > int(HOLD_OFF * 1000.0):
		off.erase(key)
		return false
	return true


static func _u8(v: float) -> int:
	return clampi(int(roundf(clampf(v, 0.0, 1.0) * 255.0)), 0, 255)


static func _u16(v: float) -> int:
	return clampi(int(roundf(clampf(v, 0.0, 1.0) * 65535.0)), 0, 65535)


static func _cm(v: float) -> int:
	return clampi(int(roundf(v * 100.0)), -32767, 32767)


static func _mrad(a: float) -> int:
	return clampi(int(roundf(wrapf(a, - PI, PI) * 10000.0)), -32767, 32767)



static func _drawn_p(p: float, loop: bool) -> float:
	return fposmod(p, 1.0) if loop else clampf(p, 0.0, 1.0)



static func _put_slots(b: StreamPeerBuffer, act: int, k: Array, p: Array, ab: float, w: float) -> void :
	b.put_u8(act)
	for i in 2:
		b.put_u8(int(k[i]))
		b.put_u16(_u16(float(p[i])))
	b.put_u8(_u8(ab))
	b.put_u8(_u8(w))


func _pack_run(b: StreamPeerBuffer, s: Soldier, rc) -> int:
	var id: = ng.id_of(s)
	if id <= 0:
		return 0
	b.put_u32(id)
	b.put_u8(KIND_RUN)
	if rc == null:
		_put_slots(b, 0, [0, 0], [0.0, 0.0], 0.0, 0.0)
		for _j in 3:
			b.put_16(0)
		return 1
	var k: = [0, 0]
	var p: = [0.0, 0.0]
	for i in 2:
		var r = rc._slot_row[i]
		if r != null:
			k[i] = RT.clip_index(String(r.key))
			p[i] = _drawn_p(float(rc._slot_p[i]), bool(r.loop))
	var dw: float = float(rc.drawn_w()) if int(rc.act) != RC.Act.NONE else 0.0
	_put_slots(b, int(rc.act), k, p, float(rc._ab), dw)
	var off: Vector3 = rc.draw_off
	b.put_16(_cm(off.x))
	b.put_16(_cm(off.y))
	b.put_16(_cm(off.z))
	return 1


func _pack_drag(b: StreamPeerBuffer, s: Soldier, db) -> int:
	var id: = ng.id_of(s)
	if id <= 0:
		return 0
	b.put_u32(id)
	b.put_u8(KIND_DRAG)
	if db == null:
		_put_slots(b, 0, [0, 0], [0.0, 0.0], 0.0, 0.0)
		b.put_u8(0)
		b.put_16(0)
		b.put_u32(0)
		return 1
	var k: = [int(db.keys[0]), int(db.keys[1])]
	var p: = [0.0, 0.0]
	for i in 2:
		var r = DT.row_at(k[i])
		p[i] = _drawn_p(float(db.ps[i]), r != null and bool(r.loop))
	_put_slots(b, int(db.act), k, p, float(db.x), float(db.sw))
	b.put_u8((int(db.cur) & 1) | (2 if bool(db.mate) else 0))
	b.put_16(_mrad(float(db.turn0)))
	var whom = db.whom
	b.put_u32(ng.id_of(whom) if whom != null and is_instance_valid(whom) else 0)
	return 1


func _pack_scoot(b: StreamPeerBuffer, s: Soldier, sb) -> int:
	var id: = ng.id_of(s)
	if id <= 0:
		return 0
	b.put_u32(id)
	b.put_u8(KIND_SCOOT)
	if sb == null:
		_put_slots(b, 0, [0, 0], [0.0, 0.0], 0.0, 0.0)
		b.put_u8(0)
		b.put_16(0)
		for _j in 3:
			b.put_16(0)
		return 1
	var k: = [int(sb.keys[0]), int(sb.keys[1])]
	var p: = [0.0, 0.0]
	for i in 2:
		var r = ST.row_at(k[i])
		p[i] = _drawn_p(float(sb.ps[i]), r != null and bool(r.loop))
	_put_slots(b, int(sb.act), k, p, float(sb.ab), float(sb.w))
	b.put_u8((int(sb.cur) & 1) | (2 if bool(sb.turn_on) else 0) | (4 if String(sb.side) == "_m" else 0))
	b.put_16(_mrad(float(sb.yaw)))
	var spot: Vector3 = sb.spot
	b.put_16(_cm(spot.x))
	b.put_16(_cm(spot.y))
	b.put_16(_cm(spot.z))
	return 1


func host_physics(delta: float) -> void :
	if ng == null or ng._test_s <= 0.0 or game == null:
		return
	if stage_run and RT.enabled and RT.ready():
		_stage_run_tick(delta)
	if stage_scoot and ST.enabled and ST.ready():
		_stage_scoot_tick(delta)
	_note(false)




func reset_client() -> void :
	for i in 3:
		(_buf[i] as Dictionary).clear()
	_letgo_at.clear()


func client_unpack(kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	var i: = kind - KIND_RUN
	var st: = {}
	st["act"] = b.get_u8()
	var k: = [0, 0]
	var p: = [0.0, 0.0]
	for j in 2:
		k[j] = b.get_u8()
		p[j] = float(b.get_u16()) / 65535.0
	st["k"] = k
	st["p"] = p
	st["ab"] = float(b.get_u8()) / 255.0
	st["w"] = float(b.get_u8()) / 255.0
	match i:
		0:
			st["off"] = Vector3(float(b.get_16()), float(b.get_16()), float(b.get_16())) / 100.0
		1:
			var f: = b.get_u8()
			st["cur"] = f & 1
			st["mate"] = (f & 2) != 0
			st["turn"] = float(b.get_16()) / 10000.0
			st["whom"] = b.get_u32()
		_:
			var f2: = b.get_u8()
			st["cur"] = f2 & 1
			st["turn_on"] = (f2 & 2) != 0
			st["mirror"] = (f2 & 4) != 0
			st["yaw"] = float(b.get_16()) / 10000.0
			st["spot"] = Vector3(float(b.get_16()), float(b.get_16()), float(b.get_16())) / 100.0
	var o = ng.obj(id)
	if o == null or not is_instance_valid(o) or not (o is Soldier):
		return
	var buf: Dictionary = _buf[i]
	var arr: Array = buf.get(o, [])

	if not arr.is_empty() and int((arr[arr.size() - 1] as Array)[0]) >= t:
		return
	arr.append([t, st])
	while arr.size() > KEEP:
		arr.pop_front()
	buf[o] = arr


func client_physics(rt: int) -> void :
	for i in 3:
		var buf: Dictionary = _buf[i]
		for s in buf.keys():
			if not is_instance_valid(s):
				buf.erase(s)
				continue
			var arr: Array = buf[s]
			var last: Array = arr[arr.size() - 1]
			if rt - int(last[0]) > int(STALE * 1000000.0):
				if _let_go(i, s):
					buf.erase(s)
				continue
			var st: = _at(i, arr, rt)
			_apply(i, s, st)

			var ls: Dictionary = last[1]
			if rt >= int(last[0]) and int(ls["act"]) == 0 and float(ls["w"]) <= 0.0:
				if _let_go(i, s):
					buf.erase(s)

	if ng != null and ng._test_child and game != null:
		_note(true)


static func _row(i: int, k: int):
	match i:
		0:
			return RT.row_at(k)
		1:
			return DT.row_at(k)
		_:
			return ST.row_at(k)



func _at(i: int, arr: Array, rt: int) -> Dictionary:
	var a: Array = arr[0]
	var bb: Array = []
	for e: Array in arr:
		if int(e[0]) <= rt:
			a = e
		else:
			bb = e
			break
	if bb.is_empty():
		return a[1]
	if int(a[0]) > rt or bb == a:
		return bb[1]
	var ta: = int(a[0])
	var tb: = int(bb[0])
	var f: = clampf(float(rt - ta) / float(maxi(tb - ta, 1)), 0.0, 1.0)
	var sa: Dictionary = a[1]
	var sb: Dictionary = bb[1]
	var out: Dictionary = (sa if f < 0.5 else sb).duplicate(true)
	var ka: Array = sa["k"]
	var kb: Array = sb["k"]
	var pa: Array = sa["p"]
	var pb: Array = sb["p"]
	var po: Array = out["p"]
	for j in 2:
		if int(ka[j]) == int(kb[j]) and int(ka[j]) != 0:
			var r = _row(i, int(ka[j]))
			var loop: bool = r != null and bool(r.loop)
			var p0: = float(pa[j])
			var p1: = float(pb[j])
			if loop and p1 < p0 - 0.5:
				p1 += 1.0
			po[j] = _drawn_p(lerpf(p0, p1, f), loop)
	out["ab"] = lerpf(float(sa["ab"]), float(sb["ab"]), f)
	out["w"] = lerpf(float(sa["w"]), float(sb["w"]), f)
	match i:
		0:
			out["off"] = (sa["off"] as Vector3).lerp(sb["off"] as Vector3, f)
		1:
			out["turn"] = lerp_angle(float(sa["turn"]), float(sb["turn"]), f)
		_:
			out["yaw"] = lerp_angle(float(sa["yaw"]), float(sb["yaw"]), f)
			out["spot"] = (sa["spot"] as Vector3).lerp(sb["spot"] as Vector3, f)
	return out


func _apply(i: int, s: Soldier, st: Dictionary) -> void :
	match i:
		0:
			_apply_run(s, st)
		1:
			_apply_drag(s, st)
		_:
			_apply_scoot(s, st)


func _apply_run(s: Soldier, st: Dictionary) -> void :
	if not RT.enabled or not RT.ready():
		return
	var w: = float(st["w"])
	var rc = s.run_cover
	if rc == null:
		if w <= 0.0:
			return
		rc = RC.new(s)
		s.run_cover = rc
	var k: Array = st["k"]
	var p: Array = st["p"]
	for j in 2:
		rc._slot_row[j] = RT.row_at(int(k[j]))
		rc._slot_p[j] = float(p[j])
	rc._ab = float(st["ab"])
	rc.w = w
	rc._ease_w0 = 0.0
	rc.draw_off = st["off"]


	rc.act = RC.Act.HOLD if w > 0.0 else RC.Act.NONE


func _apply_drag(s: Soldier, st: Dictionary) -> void :
	if not DT.enabled or not DT.ready():
		return
	var w: = float(st["w"])
	var db = s.drag_body
	if db == null:
		if w <= 0.0 and int(st["act"]) == 0:
			return
		db = s._drag_body_made()
	var k: Array = st["k"]
	var p: Array = st["p"]
	for j in 2:
		db.keys[j] = int(k[j])
		db.ps[j] = float(p[j])
	db.cur = int(st["cur"])
	db.x = float(st["ab"])
	db.w = w
	db.sw = w
	db.turn0 = float(st["turn"])
	db.mate = bool(st["mate"])
	db.act = int(st["act"])
	var who = ng.obj(int(st["whom"])) if int(st["whom"]) > 0 else null
	db.whom = who if who != null and is_instance_valid(who) and who is Soldier else null


func _apply_scoot(s: Soldier, st: Dictionary) -> void :
	if not ST.enabled or not ST.ready():
		return
	var act: = int(st["act"])
	var sb = s.scoot_body
	if act == SB.Act.NONE or act == SB.Act.LETGO:
		if sb != null and int(sb.act) != SB.Act.NONE:
			_scoot_out(s, sb)
		return
	if sb == null:
		sb = SB.new().setup(s)
		s.scoot_body = sb
	if int(sb.act) == SB.Act.LETGO:

		_scoot_out(s, sb)
		return
	if int(sb.act) == SB.Act.NONE and not _scoot_in(s, sb, st):
		return
	var k: Array = st["k"]
	var p: Array = st["p"]
	for j in 2:
		sb.keys[j] = int(k[j])
		sb.ps[j] = float(p[j])
	sb.cur = int(st["cur"])
	sb.ab = float(st["ab"])
	sb.w = float(st["w"])
	sb.yaw = float(st["yaw"])
	sb.spot = st["spot"]
	sb.side = "_m" if bool(st["mirror"]) else ""
	sb.act = act
	var t_on: = bool(st["turn_on"])
	if t_on and not bool(sb.turn_on):
		sb.turn_ready = false
	sb.turn_on = t_on




func _scoot_in(s: Soldier, sb, st: Dictionary) -> bool:
	var f = s.body_fall

	if f != null and int(f.phase) == BodyFall.Phase.FALL and f.rig != null:
		f._settle("let go of to scoot to cover (the host's)")
	if not s.lying_in_lie() or s.rig_posed:
		return false
	var skel: = s.skeleton()
	var pose: = s._pose
	if skel == null or s._tree == null or pose == null or s._fall == null or pose.lie_clip == null:
		return false
	var row = ST.row_at(int((st["k"] as Array)[0]))
	if row == null:
		return false
	var lie = f.lie if f != null else null
	sb.s0 = s._fall.transform.affine_inverse() * s.global_transform.affine_inverse() * skel.global_transform
	sb.side = "_m" if bool(st["mirror"]) else ""
	var rn: Node3D = pose.rifle_node
	sb.rifle_on = f != null and bool(f.scoot_hold) and rn != null and is_instance_valid(rn) and rn.visible
	sb.rifle_laid = not sb.rifle_on and lie != null and bool(lie.has_rifle)
	if sb.rifle_on:
		sb.rifle_start = rn.global_transform
	elif sb.rifle_laid:
		sb.rifle_at = s.global_transform * (lie.rifle as Transform3D)
	var root: = s._tree.tree_root as AnimationNodeBlendTree
	if sb._spliced and (root == null or not root.has_node(&"smix")):
		sb._spliced = false
	if not sb._spliced and not sb._splice(row):
		return false
	sb.used = true
	sb.t = 0.0
	sb.kept = false
	sb.turn_on = false
	sb.turn_ready = false
	sb._set_mix(1.0)
	sb._set_ab(0.0)
	pose.scoot_ref = sb
	pose.scoot_w = 0.0
	pose.scoot_keep = false
	pose.scoot_on = true
	_letgo_at.erase(s)
	return true




func _scoot_out(s: Soldier, sb) -> bool:
	if int(sb.act) == SB.Act.NONE:
		_letgo_at.erase(s)
		return true
	if int(sb.act) != SB.Act.LETGO:
		if float(sb.sw) <= 0.002 or s._pose == null:
			sb._off()
			return true
		sb.act = SB.Act.LETGO
		sb.kept = false
		s._pose.scoot_keep = true
		_letgo_at[s] = Time.get_ticks_msec()
		return false
	if bool(sb.kept) or Time.get_ticks_msec() - int(_letgo_at.get(s, 0)) > int(LETGO_WAIT * 1000.0):
		sb._off()
		_letgo_at.erase(s)
		return true
	return false



func _let_go(i: int, s: Soldier) -> bool:
	match i:
		0:
			var rc = s.run_cover
			if rc != null:
				rc.w = 0.0
				rc._ease_w0 = 0.0
				rc.act = RC.Act.NONE
			return true
		1:
			var db = s.drag_body
			if db != null:
				db.act = DB.Act.NONE
				db.w = 0.0
				db.sw = 0.0
				db.mate = false
				db.whom = null
			return true
		_:
			var sb = s.scoot_body
			if sb == null:
				return true
			return _scoot_out(s, sb)





func _note(copies: bool) -> void :



	var cam: Camera3D = game.get_viewport().get_camera_3d() if game.get_viewport() != null else null
	for s in game.soldiers:
		if not is_instance_valid(s):
			continue
		var p = s._pose
		if p == null:
			continue
		var ws: = [float(p.run_cover_w), float(p.drag_take_w), float(p.scoot_w)]


		var nm: = String(s.name).replace("@", "_")
		if copies and nm.ends_with("_n"):
			nm = nm.left(nm.length() - 2)
		for i in 3:
			var key: = "%d:%d" % [i, s.get_instance_id()]


			if float(ws[i]) < (SEEN_W if copies else 0.5):
				_last.erase(key)
				continue
			_on_ticks[key] = int(_on_ticks.get(key, 0)) + 1
			if copies or int(_on_ticks[key]) >= ON_TICKS:
				(_ever[i] as Dictionary)[nm] = true
			var hips: Vector3 = p.hips_world
			var cap: Vector3 = s.global_position
			if cam != null and not cam.is_position_in_frustum(cap + Vector3.UP):
				_last.erase(key)
				continue
			if _last.has(key):
				var was: Array = _last[key]

				var moved: = (hips - (was[0] as Vector3)).length()
				if moved == 0.0:

					continue




				var dt: = clampf(float(Time.get_ticks_usec() - int(was[2])) / 1000000.0, 1.0 / 60.0, 4.0 / 60.0)
				var step: = moved * (1.0 / 60.0) / dt
				if moved > float(_raw[i]):
					_raw[i] = moved
				if step > float(_worst[i]):
					_worst[i] = step
					_worst_who[i] = nm
				if log_on and step > STEP_MAX:
					print("[nettakes] %s %s f%d STEP %.2f m: hips moved %.2f, capsule %.2f | %s" % ["joiner" if copies else "host", 
						nm, Engine.get_physics_frames(), step, (hips - (was[0] as Vector3)).length(), 
						(cap - (was[1] as Vector3)).length(), _state_words(i, s)])
			elif log_on:
				print("[nettakes] %s %s f%d on %s at weight %.2f | %s" % ["joiner" if copies else "host", nm, 
					Engine.get_physics_frames(), NAMES[i], float(ws[i]), _state_words(i, s)])
			_last[key] = [hips, cap, Time.get_ticks_usec()]



func _state_words(i: int, s: Soldier) -> String:
	match i:
		0:
			var rc = s.run_cover
			if rc == null:
				return "no act"
			var r0 = rc._slot_row[0]
			var r1 = rc._slot_row[1]
			return "act %d w %.2f ab %.2f | %s %.2f / %s %.2f | off %s" % [int(rc.act), float(rc.drawn_w()), float(rc._ab), 
				String(r0.key) if r0 != null else "-", float(rc._slot_p[0]), String(r1.key) if r1 != null else "-", 
				float(rc._slot_p[1]), str((rc.draw_off as Vector3).snappedf(0.01))]
		1:
			var db = s.drag_body
			if db == null:
				return "no act"
			return "act %d sw %.2f x %.2f cur %d | %d %.2f / %d %.2f | turn %.2f mate %s" % [int(db.act), float(db.sw), 
				float(db.x), int(db.cur), int(db.keys[0]), float(db.ps[0]), int(db.keys[1]), float(db.ps[1]), 
				float(db.turn0), str(db.mate)]
		_:
			var sb = s.scoot_body
			if sb == null:
				return "no act"
			return "act %d w %.2f sw %.2f ab %.2f cur %d | %d %.2f / %d %.2f | yaw %.2f turn_on %s" % [int(sb.act), 
				float(sb.w), float(sb.sw), float(sb.ab), int(sb.cur), int(sb.keys[0]), float(sb.ps[0]), int(sb.keys[1]), 
				float(sb.ps[1]), float(sb.yaw), str(sb.turn_on)]


func test_report(r: Dictionary) -> void :
	var out: = []
	for i in 3:
		out.append({"ever": (_ever[i] as Dictionary).keys(), "worst": float(_worst[i]), "who": String(_worst_who[i]), 
			"raw": float(_raw[i])})
	r["takes"] = out





const STEP_MAX: = 0.25


func test_finish(last: Dictionary) -> int:
	var theirs: Array = last.get("takes", [])
	var fails: = 0




	var judged: = film_on and (stage_run or stage_scoot or NetDragTest.on)
	for i in 3:
		if not _on(i):
			continue
		var mine: Array = (_ever[i] as Dictionary).keys()
		if mine.is_empty():
			print("[nettest] SKIP  %s: no man of the host's came onto it" % NAMES[i])
			continue
		var t: Dictionary = theirs[i] if i < theirs.size() else {}
		var their_ever: Array = t.get("ever", [])
		var both: = 0
		var missed: = []
		for nm in mine:
			if their_ever.has(nm):
				both += 1
			else:
				missed.append(nm)
		var share: = float(both) / float(mine.size())
		var ok: = share >= 0.8
		var word: = ("PASS" if ok else "FAIL") if judged else "SKIP"
		print("[nettest] %s  the joiner drew the host's men on %s: %d of %d (%.0f%%)%s%s" % [
			word, NAMES[i], both, mine.size(), share * 100.0, 
			"" if missed.is_empty() else " -- not: " + ", ".join(missed), 
			"" if judged else " (judged on a stage with --takefilm)"])
		if judged and not ok:
			fails += 1
		var worst: = float(t.get("worst", 0.0))
		var ok2: = worst <= STEP_MAX
		print("[nettest] %s  ...and its drawn pelvis never jumped while %s had him: worst step %.2f m a 60th of a second between drawn frames (%s; the host's own %.2f, %s), %.2f allowed; between frames as they came %.2f m (host %.2f)" % [
			("PASS" if ok2 else "FAIL") if judged else "SKIP", NAMES[i], worst, String(t.get("who", "")), float(_worst[i]), 
			String(_worst_who[i]), STEP_MAX, float(t.get("raw", 0.0)), float(_raw[i])])
		if judged and not ok2:
			fails += 1
	return fails




const ST_START: = 40.0
const RUNS: = 3
const RUN_FROM: = 10.0
const ST_LEG: = 8.0





func _stage_run_tick(delta: float) -> void :
	_st_t += delta
	if _st_t < ST_START:
		return
	if not _st_staged:
		_st_staged = true
		_stage_run()
	var now: = _st_t - ST_START
	if not _st_men.is_empty() and now < float(RUNS * 2) * ST_LEG:
		_film_on((_st_men[0][0] as SoldierBrain).body if is_instance_valid(_st_men[0][0]) else null)
	for e: Array in _st_men:
		var bn: SoldierBrain = e[0]
		var cp: CoverPoint = e[1]
		var from: Vector3 = e[2]
		if not is_instance_valid(bn) or bn.body == null or bn.body.dead:
			continue
		var s: Soldier = bn.body
		var leg: = int(floorf(now / ST_LEG))
		if leg >= RUNS * 2 or leg == int(e[3]):
			continue
		e[3] = leg
		var running: = leg % 2 == 0
		var to: Vector3 = cp.position if running else from
		s.cancel_cover_entry()
		var dir: = to - s.global_position
		dir.y = 0.0
		if dir.length_squared() > 0.01:
			s.desired_facing = dir.normalized()
		var path: = game.map.find_path(s.global_position, to) if game.map != null else PackedVector3Array()
		if path.is_empty():
			path = PackedVector3Array([to])
		s.path = path
		s.path_index = 0
		s.move_speed = Soldier.RUN_SPEED if running else Soldier.WALK_SPEED
		if running:
			s.arm_cover_entry(cp)



func _stage_run() -> void :
	var team: = int(game.player_team)
	var picked: Array = []
	if game.cover != null:
		for cp: CoverPoint in game.cover.points:
			if not RC.takes(cp) or cp.window or cp.upper or cp.carrier != null or not cp.is_valid():
				continue
			var n: = Vector3(cp.normal.x, 0.0, cp.normal.z)
			if n.length_squared() < 0.01:
				continue
			var from: = cp.position + n.normalized() * RUN_FROM
			var path: = game.map.find_path(from, cp.position) if game.map != null else PackedVector3Array()
			if path.is_empty() or absf(from.y - cp.position.y) > 0.5:
				continue
			var far: = true
			for q: Array in picked:
				if (q[0] as CoverPoint).position.distance_to(cp.position) < 8.0:
					far = false
			if far:
				picked.append([cp, from])
			if picked.size() >= 3:
				break
	if picked.is_empty():
		print("[nettest] runcover: no low slot with open ground before it on this map to stage on")
		return
	for q: Array in picked:
		var bn: SoldierBrain = game.spawn_rts_infantry(team, q[1], SoldierClass.Kind.RIFLEMAN)
		if bn == null or bn.body == null:
			continue
		bn.suspended = true
		bn.body.hp = 100000.0
		bn.body.halt()
		var to: = (q[0] as CoverPoint).position - (q[1] as Vector3)
		to.y = 0.0
		if to.length_squared() > 0.01:
			bn.body.rotation.y = RC.yaw_of(to.normalized())
			bn.body.desired_facing = to.normalized()
		_st_men.append([bn, q[0], q[1], -1])
	print("[nettest] runcover: %d riflemen of the host's staged before low slots (first at %s)" % [_st_men.size(), 
		str((picked[0][0] as CoverPoint).position.snappedf(0.1))])



func _film_on(s) -> void :
	if not film_on or s == null or not is_instance_valid(s) or game.get("_cam_pivot") == null:
		return
	var cam: Vector3 = game._cam_pivot.position
	game._cam_pivot.position = Vector3(s.global_position.x, cam.y, s.global_position.z)
	game._zoom_to = FILM_ZOOM
	game._cam_zoom = FILM_ZOOM
	game._apply_camera()


const SC_START: = 40.0
const SC_START_AFTER: = 92.0



func _stage_scoot_tick(delta: float) -> void :
	_sc_t += delta

	var start: = SC_START_AFTER if stage_run else SC_START
	if _sc_t < start or _sc_staged:
		if _sc_staged:
			if not _sc_men.is_empty():
				_film_on(_sc_men[0][0])
			for e: Array in _sc_men:
				var s: Soldier = e[0]

				if is_instance_valid(s) and not s.dead and s.downed and not bool(e[2]) and s.lying_in_lie():
					e[2] = true
					var ok: = SB.stage(s, e[1])
					print("[nettest] scoot: %s %s" % [s.name, "scoots to his slot" if ok else "refused (lies as he fell)"])
		return
	_sc_staged = true
	var team: = int(game.player_team)
	var n: = 0
	if game.cover == null:
		return
	var used: Array = []
	for cp: CoverPoint in game.cover.points:
		if n >= 3:
			break
		if not RC.takes(cp) or cp.window or cp.upper or cp.carrier != null or not cp.is_valid():
			continue
		var nn: = Vector3(cp.normal.x, 0.0, cp.normal.z)
		if nn.length_squared() < 0.01:
			continue
		var far: = true
		for u: Vector3 in used:
			if u.distance_to(cp.position) < 8.0:
				far = false
		if not far:
			continue
		var at: = cp.position + nn.normalized() * 3.0
		var bn: SoldierBrain = game.spawn_rts_infantry(team, at, SoldierClass.Kind.RIFLEMAN)
		if bn == null or bn.body == null:
			continue
		used.append(cp.position)
		bn.suspended = true
		var s: Soldier = bn.body

		s.hit_from = cp.position - nn.normalized() * 25.0 + Vector3.UP * 1.7
		s.take_damage(s.hp + 40.0, null)
		s.hit_from = Vector3.INF
		_sc_men.append([s, cp.position, false])
		n += 1
	print("[nettest] scoot: %d riflemen of the host's put down off low slots" % _sc_men.size())
