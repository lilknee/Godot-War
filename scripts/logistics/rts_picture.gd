class_name RtsPicture
extends RefCounted























































const CELL: = 4.0

const RTS_PROF: = preload("res://scripts/logistics/rts_prof.gd")

const GENERAL_SIGHT: = preload("res://scripts/logistics/general_sight.gd")


const HEAT_CELL: = 8.0


const CONTACT_LIFE: = 26.0


const HULL_LIFE: = 70.0

const HEAT_HALF_LIFE: = 120.0

const ROSE_HALF_LIFE: = 240.0

const COMP_LIFE: = 180.0

const TRENCH_SPOT: = 105.0


const STRUCT_PAD: = 14.0













const HATCH_SPOT: = 18.0
const CELLAR_SPOT: = 5.5


const VANISH_R: = 3.2


const STALE_AFTER: = 240.0

const STALE_NEAR: = 150.0

const INFER_CONF: = 0.5
const SEEN_CONF: = 1.0

const ROSE_BINS: = 16

const ROSE_R: = 20.0

const BLOB_R: = 90.0

const BLOB_HEAT: = 2.2

var game: Node = null
var net: SupplyNet = null
var team: = 0
var engineer: RtsEngineer = null


var contacts: = {}

var hulls: = {}


var bases: = {}




var rule_bases: = {}

var sheds: = {}

var works: = {}

var trench: = {}


var wire: = {}



var traps: = {}

var aircraft_bearing: = Vector3.INF











var hatches: = {}




var walked: = {}


var _walk_stamp: = {}

var inferred: Array = []

var _explored: = PackedByteArray()
var _n: = 0
var _half: = 0.0
var _heat: = PackedFloat32Array()
var _hn: = 0
var _heat_t: = 0.0

var _rose: = {}
var _rose_t: = 0.0

var _men_seen: = {}
var _hulls_seen: = {}

var _last_stamp: = {}
var _stamps: = 0
var _refreshed: = 0.0


func setup(g: Node, n: SupplyNet, in_team: int, eng: RtsEngineer = null) -> void :
	game = g
	net = n
	team = in_team
	engineer = eng

	var arena = g.get("arena") if g != null else null
	_half = float(arena.half) if arena != null else 130.0
	_n = maxi(int(ceil(_half * 2.0 / CELL)) + 1, 2)
	_explored.resize(_n * _n)
	_explored.fill(0)
	_hn = maxi(int(ceil(_half * 2.0 / HEAT_CELL)) + 1, 2)
	_heat.resize(_hn * _hn)
	_heat.fill(0.0)
	_heat_t = _now()
	_rose_t = _now()





func refresh_units() -> void :
	if game == null:
		return
	var now: = _now()
	_fuse_contacts(now)
	RTS_PROF.mark(&"pic.contacts")
	_stamp_explored(now)
	RTS_PROF.mark(&"pic.explored")
	_scan_hulls(now)
	RTS_PROF.mark(&"pic.hulls")
	_stamp_walked(now)
	RTS_PROF.mark(&"pic.walked")



func refresh_structures() -> void :
	if game == null:
		return
	var now: = _now()
	_scan_structures(now)
	RTS_PROF.mark(&"pic.structs")
	_scan_trench(now)
	RTS_PROF.mark(&"pic.trench")
	_scan_hatches(now)
	RTS_PROF.mark(&"pic.hatches")



func refresh_fields() -> void :
	if game == null:
		return
	var now: = _now()
	_decay_heat(now)
	_stamp_heat(now)
	_sample_rose(now)
	_forget_seen(now)
	_infer(now)
	_refreshed = now









func contact_list(below: = false) -> Array:
	var out: Array = []
	var now: = _now()
	for id in contacts:
		var k: Dictionary = contacts[id]
		var e = k.get("enemy")
		if e == null or not is_instance_valid(e) or e.dead:
			continue
		var age: float = now - float(k.time)
		if age > CONTACT_LIFE:
			continue
		if TunnelNet.under_deck(k.pos) != below:
			continue
		out.append({"pos": k.pos, "age": age, 
			"conf": clampf(1.0 - age / CONTACT_LIFE, 0.0, 1.0), "enemy": e})
	return out




func threat_at(at: Vector3, r: float) -> float:
	var n: = 0.0
	var now: = _now()
	var below: bool = TunnelNet.under_deck(at)
	for id in contacts:
		var k: Dictionary = contacts[id]
		var age: float = now - float(k.time)
		if age > CONTACT_LIFE:
			continue
		if TunnelNet.under_deck(k.pos) != below:
			continue
		if (k.pos as Vector3).distance_to(at) <= r:
			n += clampf(1.0 - age / CONTACT_LIFE, 0.0, 1.0)
	return n


func _fuse_contacts(now: float) -> void :
	var fresh: = {}
	for sq in game.squads:
		if sq.team != team:
			continue
		for id in sq.known:
			var k: Dictionary = sq.known[id]
			var e = k.get("enemy")
			if e == null or not is_instance_valid(e) or e.dead:
				continue
			if not fresh.has(id) or float(fresh[id].time) < float(k.time):
				fresh[id] = k


	if GENERAL_SIGHT.on:
		for e in game.soldiers:
			if not is_instance_valid(e) or e.team == team or e.dead or e.surrendered:
				continue
			fresh[e.get_instance_id()] = {"enemy": e, "pos": e.global_position, "time": now}



	for id in fresh:
		var k: Dictionary = fresh[id]
		var have: Dictionary = contacts.get(id, {})
		if have.is_empty() or float(have.time) <= float(k.time):
			contacts[id] = {"enemy": k.enemy, "pos": k.pos, "time": float(k.time)}
			var e = k.enemy
			if e.get("cls") != null:
				_men_seen[id] = {"kind": int(e.cls.kind), "when": now}
	for id in contacts.keys():
		var k: Dictionary = contacts[id]
		var e = k.get("enemy")
		if e == null or not is_instance_valid(e) or e.dead\
		or now - float(k.time) > CONTACT_LIFE:
			contacts.erase(id)




func _stamp_explored(now: float) -> void :
	for s in game.soldiers:
		if s.team != team or s.dead or s.downed or s.surrendered:
			continue
		_stamp(s.get_instance_id(), s.global_position, float(s.cls.sight_range))
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead:
			continue

		var r: float = FogShroud.HELI_R if v.get("heli") != null else FogShroud.HULL_R * FogEyes.SKIRMISH_BALANCE.sight_k(v)
		_stamp(v.get_instance_id(), v.global_position, r)
	if net != null:
		for f in net.fobs:
			if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
				_stamp(f.get_instance_id(), f.global_position, FogShroud.BASE_R)


func _stamp(id: int, at: Vector3, r: float) -> void :
	var last: Vector3 = _last_stamp.get(id, Vector3.INF)
	if last != Vector3.INF and last.distance_to(at) < CELL * 1.5:
		return
	_last_stamp[id] = at
	_stamps += 1
	var ci: = int(floor((at.x + _half) / CELL))
	var cj: = int(floor((at.z + _half) / CELL))
	var rc: = int(ceil(r / CELL))
	var r2: = r * r





	if row_stamp_on:
		var lo: = maxi(ci - rc, 0)
		var hi: = mini(ci + rc, _n - 1)
		for dj in range( - rc, rc + 1):
			var j: = cj + dj
			if j < 0 or j >= _n:
				continue
			var dz: = (float(j) + 0.5) * CELL - _half - at.z
			var h2: = r2 - dz * dz
			if h2 < 0.0:
				continue
			var h: = sqrt(h2)
			var i0: = clampi(int(ceil((at.x - h + _half) / CELL - 0.5)), lo, hi + 1)
			var i1: = clampi(int(floor((at.x + h + _half) / CELL - 0.5)), lo - 1, hi)

			while i0 > lo and _in_brush(i0 - 1, dz, at.x, r2):
				i0 -= 1
			while i0 <= hi and not _in_brush(i0, dz, at.x, r2):
				i0 += 1
			while i1 < hi and _in_brush(i1 + 1, dz, at.x, r2):
				i1 += 1
			while i1 >= lo and not _in_brush(i1, dz, at.x, r2):
				i1 -= 1
			var row: = j * _n
			for i in range(i0, i1 + 1):
				_explored[row + i] = 1
		return
	for dj in range( - rc, rc + 1):
		var j: = cj + dj
		if j < 0 or j >= _n:
			continue
		for di in range( - rc, rc + 1):
			var i: = ci + di
			if i < 0 or i >= _n:
				continue
			var wx: = (float(i) + 0.5) * CELL - _half
			var wz: = (float(j) + 0.5) * CELL - _half
			if (wx - at.x) * (wx - at.x) + (wz - at.z) * (wz - at.z) <= r2:
				_explored[j * _n + i] = 1


static var row_stamp_on: bool = not UserArgs.args.has("--oldstampcells")



func _in_brush(i: int, dz: float, x: float, r2: float) -> bool:
	var wx: = (float(i) + 0.5) * CELL - _half
	return (wx - x) * (wx - x) + dz * dz <= r2



func explored_at(p: Vector3) -> bool:
	if GENERAL_SIGHT.on:
		return true
	if _n <= 0:
		return false
	var i: = clampi(int(floor((p.x + _half) / CELL)), 0, _n - 1)
	var j: = clampi(int(floor((p.z + _half) / CELL)), 0, _n - 1)
	return _explored[j * _n + i] == 1


func explored_fraction() -> float:
	if GENERAL_SIGHT.on:
		return 1.0
	if _explored.is_empty():
		return 0.0
	var n: = 0
	for b in _explored:
		n += b
	return float(n) / float(_explored.size())




func _scan_hulls(now: float) -> void :





	var men_at: = PackedVector3Array()
	var men_r: = PackedFloat64Array()
	var hull_at: = PackedVector3Array()
	var hull_k: = PackedFloat64Array()
	if eyes_once_on:
		for s in game.soldiers:
			if s.team != team or s.dead or s.downed or s.surrendered or s.stowed():
				continue
			men_at.append(s.global_position)
			men_r.append(float(s.cls.sight_range) + STRUCT_PAD)
		for o in game.vehicles:
			if not is_instance_valid(o) or o.team != team or o.dead:
				continue
			hull_at.append(o.global_position)
			hull_k.append(float(FogEyes.SKIRMISH_BALANCE.sight_k(o)))
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.team == team or v.dead:
			continue
		if GENERAL_SIGHT.on:
			pass
		elif eyes_once_on:
			if not _seen_by(v, men_at, men_r, hull_at, hull_k):
				continue
		elif not hull_seen(v):
			continue
		var id: = v.get_instance_id()
		var was: = hulls.has(id)
		hulls[id] = {"v": v, "at": v.global_position, "when": now, "kind": v.kind, 
			"battery": v.is_battery(), "heli": v.heli != null, "team": v.team}
		_hulls_seen[id] = {"kind": v.kind, "when": now}
		if v.heli != null and aircraft_bearing == Vector3.INF:
			var d: = v.global_position - _gate_of(team)
			d.y = 0.0
			if d.length_squared() > 1.0:
				aircraft_bearing = d.normalized()
		if not was and v.is_soft_skin():

			pass
	for id in hulls.keys():
		var h: Dictionary = hulls[id]
		var v = h.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead\
		or now - float(h. when ) > HULL_LIFE:
			hulls.erase(id)


static var eyes_once_on: bool = not UserArgs.args.has("--oldhullscan")




func _seen_by(v: Vehicle, men_at: PackedVector3Array, men_r: PackedFloat64Array, hull_at: PackedVector3Array, 
		hull_k: PackedFloat64Array) -> bool:
	var at: Vector3 = v.global_position
	var reach: float = FogOfWar.HELI_SIGHT if v.heli != null else FogOfWar.HULL_SIGHT
	for i in men_at.size():
		var rr: float = minf(men_r[i], reach)
		if men_at[i].distance_squared_to(at) <= rr * rr:
			return true
	for i in hull_at.size():
		var orr: float = reach * hull_k[i]
		if hull_at[i].distance_squared_to(at) <= orr * orr:
			return true
	return false



func hull_seen(v: Vehicle) -> bool:
	if GENERAL_SIGHT.on:
		return true
	var at: Vector3 = v.global_position
	var reach: float = FogOfWar.HELI_SIGHT if v.heli != null else FogOfWar.HULL_SIGHT
	for s in game.soldiers:
		if s.team != team or s.dead or s.downed or s.surrendered or s.stowed():
			continue
		var rr: float = minf(float(s.cls.sight_range) + STRUCT_PAD, reach)
		if s.global_position.distance_squared_to(at) <= rr * rr:
			return true
	for o in game.vehicles:
		if not is_instance_valid(o) or o.team != team or o.dead:
			continue

		var orr: float = reach * FogEyes.SKIRMISH_BALANCE.sight_k(o)
		if o.global_position.distance_squared_to(at) <= orr * orr:
			return true
	return false









func note_hull_report(v: Vehicle) -> void :
	if v == null or not is_instance_valid(v) or v.team == team or v.dead:
		return
	var now: = _now()
	var id: = v.get_instance_id()
	hulls[id] = {"v": v, "at": v.global_position, "when": now, "kind": v.kind, 
		"battery": v.is_battery(), "heli": v.heli != null, "team": v.team}
	_hulls_seen[id] = {"kind": v.kind, "when": now}
	if v.heli != null and aircraft_bearing == Vector3.INF:
		var d: = v.global_position - _gate_of(team)
		d.y = 0.0
		if d.length_squared() > 1.0:
			aircraft_bearing = d.normalized()





func known_point(at: Vector3, pad: = 0.0) -> bool:
	if GENERAL_SIGHT.on:
		return true
	for s in game.soldiers:
		if s.team != team or s.dead or s.downed or s.surrendered or s.stowed():
			continue
		var r: float = float(s.cls.sight_range) + pad
		if s.global_position.distance_squared_to(at) <= r * r:
			return true
	return false









func _scan_structures(now: float) -> void :
	if net == null:
		return
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team == team or not f.built:
			continue
		if known_point(f.global_position, STRUCT_PAD):
			bases[f.get_instance_id()] = {"at": f.global_position, "when": now, 
				"team": f.team, "conf": SEEN_CONF}
	for fac: Facility in net.facilities:
		if not is_instance_valid(fac) or fac.team == team or not fac.built:
			continue
		if known_point(fac.global_position, STRUCT_PAD):
			sheds[fac.get_instance_id()] = {"at": fac.global_position, "when": now, 
				"team": fac.team, "kind": fac.kind, "conf": SEEN_CONF}
	for t in game.get("towers"):
		if not is_instance_valid(t) or t.team == team or not t.built or t.fallen:
			continue
		if known_point(t.global_position, STRUCT_PAD):
			works[t.get_instance_id()] = {"at": t.global_position, "when": now, 
				"team": t.team, "kind": "tower", "conf": SEEN_CONF}
	for n in game.get("nests"):
		if not is_instance_valid(n) or n.team == team:
			continue
		if known_point(n.global_position, 0.0):
			works[n.get_instance_id()] = {"at": n.global_position, "when": now, 
				"team": n.team, "kind": "nest", "conf": SEEN_CONF}
	for p in game.get("pits"):
		if not is_instance_valid(p) or p.team == team or not p.built:
			continue
		if known_point(p.global_position, STRUCT_PAD):
			works[p.get_instance_id()] = {"at": p.global_position, "when": now, 
				"team": p.team, "kind": "pit", "conf": SEEN_CONF}


	var bks = game.get("bunkers")
	if bks != null:
		for bk in bks:

			if not is_instance_valid(bk) or bk.team == team or int(bk.team) < 0\
			or not bk.built or bk.fallen:
				continue
			if known_point(bk.centre, STRUCT_PAD):
				works[bk.get_instance_id()] = {"at": bk.centre, "when": now, 
					"team": bk.team, "kind": "bunker", "conf": SEEN_CONF}


	var tr = game.get("trench")
	if tr != null:
		for sp in tr.parapets:
			if not is_instance_valid(sp) or sp.team == team or int(sp.team) < 0 or not sp.built:
				continue
			var spc: Vector2 = (sp.rect as Rect2).get_center()
			var at3: = Vector3(spc.x, 0.0, spc.y)
			if known_point(at3, STRUCT_PAD):
				works[sp.get_instance_id()] = {"at": at3, "when": now, 
					"team": sp.team, "kind": "sandbags", "conf": SEEN_CONF}


	for op in Outpost.live:
		if op == null or op.game != game or not op.built or op.ruin or int(op.team) == team or int(op.team) < 0\
		or op.fob == null or not is_instance_valid(op.fob):
			continue
		if known_point(op.centre, STRUCT_PAD):
			works[op.fob.get_instance_id()] = {"at": op.centre, "when": now, "team": op.team, "kind": "post", "conf": SEEN_CONF}
	_forget_gone(bases)
	_forget_gone(sheds)
	_forget_gone(works)


func _forget_gone(table: Dictionary) -> void :
	for id in table.keys():
		var m: Dictionary = table[id]
		var o = instance_from_id(id)
		var gone: = o == null or not is_instance_valid(o)
		if not gone:
			var hp = o.get("hp")
			if hp != null and float(hp) <= 0.0:
				gone = true
			var fallen = o.get("fallen")
			if fallen != null and bool(fallen):
				gone = true




			var side = o.get("team")
			if side != null and int(side) == team:
				table.erase(id)
				continue
		if gone and known_point(m.at, STRUCT_PAD):
			table.erase(id)





func _scan_trench(now: float) -> void :
	var tn = game.trench
	if tn == null:
		return
	var ours: Dictionary = engineer.dug_cells(team) if engineer != null else {}
	var eyes: Array = []
	for s in game.soldiers:
		if s.team == team and not s.dead and not s.downed and not s.surrendered:
			eyes.append(s.global_position)
	if eyes.is_empty():
		return
	var r2: = TRENCH_SPOT * TRENCH_SPOT
	for c in tn.cells:
		if trench.has(c) or ours.has(c):
			continue
		var at: Vector3 = tn.centre_of(c)
		for e in eyes:
			if (e as Vector3).distance_squared_to(at) <= r2:
				trench[c] = now
				break





	for id in tn.strokes:
		var st = tn.strokes[id]
		if int(st.team) == team:
			continue
		for k in st.spans.size():
			if st.dug[k] != 1:
				continue
			var key: = TrenchNet.section_key(int(id), k)
			if trench.has(key):
				continue
			var m: Vector2 = st.mid(k)
			var at3: = Vector3(m.x, 0.0, m.y)
			for e in eyes:
				if (e as Vector3).distance_squared_to(at3) <= r2:
					trench[key] = now
					break
	for c in tn.wire:
		if wire.has(c) or ours.has(c):
			continue
		var at2: Vector3 = tn.centre_of(c)
		for e in eyes:
			if (e as Vector3).distance_squared_to(at2) <= r2:
				wire[c] = now
				break


	for lid in tn.lines:
		var L = tn.lines[lid]
		if int(L.team) == team:
			continue
		var into = wire if L.job == TrenchNet.JOB_WIRE\
		else (traps if L.job == TrenchNet.JOB_TRAPS else null)
		if into == null:
			continue
		for k in L.laid.size():
			if L.laid[k] != 1:
				continue
			var lkey: = TrenchNet.line_key(int(lid), k)
			if (into as Dictionary).has(lkey):
				continue
			var lm: Vector2 = L.mid(k)
			var at4: = Vector3(lm.x, 0.0, lm.y)
			for e in eyes:
				if (e as Vector3).distance_squared_to(at4) <= r2:
					(into as Dictionary)[lkey] = now
					break


	for c in trench.keys():
		if TrenchNet.is_section(c):
			var sc = tn.stroke_of(c)
			if sc == null or c.y >= sc.dug.size() or sc.dug[c.y] != 1:
				trench.erase(c)
		elif not tn.cells.has(c):
			trench.erase(c)
	for c in wire.keys():
		if TrenchNet.is_line_key(c):
			var lw = tn.line_of(c)
			if lw == null or c.y >= lw.laid.size() or lw.laid[c.y] != 1:
				wire.erase(c)
		elif not tn.wire.has(c):
			wire.erase(c)
	for c in traps.keys():
		var lt = tn.line_of(c)
		if lt == null or c.y >= lt.laid.size() or lt.laid[c.y] != 1:
			traps.erase(c)









func _scan_hatches(now: float) -> void :
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn):
		return
	var deck: Array = []
	var reach: Array = []
	var below: Array = []
	for s in game.soldiers:
		if s.team != team or s.dead or s.downed or s.surrendered or s.stowed():
			continue
		if s.below:
			below.append(s.global_position)
		else:
			deck.append(s.global_position)
			reach.append(float(s.cls.sight_range) if s.cls != null else HATCH_SPOT)
	for e in tn.entrances:
		if not is_instance_valid(e) or e.team == team or not e.built:
			continue
		var id: int = e.get_instance_id()
		if hatches.has(id):
			continue
		var head: Vector3 = e.surface_point()
		var foot: Vector3 = e.floor_point()
		var seen: = false
		for i in deck.size():
			var p: Vector3 = deck[i]
			var r: float = CELLAR_SPOT if e.cellar else float(reach[i])
			if Vector2(p.x - head.x, p.z - head.z).length() <= r:
				seen = true
				break
		if not seen:
			for p in below:
				if Vector2((p as Vector3).x - foot.x, (p as Vector3).z - foot.z).length() <= HATCH_SPOT:
					seen = true
					break
		if not seen:
			seen = _hatch_by_vanishing(e, now)
		if seen:
			_note_hatch(e, now, SEEN_CONF)


	for id in hatches.keys():
		var m: Dictionary = hatches[id]
		var e = instance_from_id(id)
		var gone: bool = e == null or not is_instance_valid(e) or not e.built
		if not gone and int(e.team) == team:
			hatches.erase(id)
			continue
		if gone and known_point(m.at, STRUCT_PAD):
			hatches.erase(id)


func _note_hatch(e, now: float, conf: float) -> void :
	var id: int = e.get_instance_id()
	var have: Dictionary = hatches.get(id, {})
	if not have.is_empty() and float(have.get("conf", 0.0)) >= conf:
		return
	hatches[id] = {"at": e.surface_point(), "when": now, "team": e.team, "conf": conf, 
		"cell": e.cell, "cellar": e.cellar, "e": e}
	if game.has_method("note_hatch_found"):
		game.note_hatch_found(team, e, now)






func _hatch_by_vanishing(e, now: float) -> bool:
	var head: Vector3 = e.surface_point()
	for id in contacts:
		var k: Dictionary = contacts[id]
		var age: float = now - float(k.time)

		if age < 4.0 or age > CONTACT_LIFE:
			continue
		var p: Vector3 = k.pos
		if Vector2(p.x - head.x, p.z - head.z).length() <= VANISH_R:
			return true
	return false



func _stamp_walked(now: float) -> void :
	var tn = game.get("tunnels")
	if tn == null or not is_instance_valid(tn):
		return
	for s in game.soldiers:
		if s.team != team or s.dead or s.surrendered or not s.below:
			continue
		var c: Vector2i = tn.cell_of(s.global_position)
		var id: int = s.get_instance_id()
		if _walk_stamp.get(id, TrenchNet.NONE) == c:
			continue
		_walk_stamp[id] = c
		if tn.has(c):
			walked[c] = now




func hatch_list(from: = Vector3.INF) -> Array:
	var out: Array = []
	for id in hatches:
		var m: Dictionary = hatches[id]
		var e = m.get("e")
		if e == null or not is_instance_valid(e) or not e.built:
			continue
		out.append(m)
	if from != Vector3.INF:
		out.sort_custom( func(a, b):
			return (a.at as Vector3).distance_squared_to(from) < (b.at as Vector3).distance_squared_to(from))
	return out





func tunnel_frontier(tn) -> Array:
	var out: Array = []
	var seen: = {}
	for c in walked:
		for d: Vector2i in TrenchNet.DIRS:
			var n: Vector2i = c + d
			if walked.has(n) or seen.has(n) or not tn.has(n):
				continue
			seen[n] = true
			out.append(n)
	return out




func _decay_heat(now: float) -> void :
	var dt: = now - _heat_t
	_heat_t = now
	if dt <= 0.0 or _heat.is_empty():
		return
	var k: = pow(0.5, dt / HEAT_HALF_LIFE)
	for i in _heat.size():
		_heat[i] *= k
	var kr: = pow(0.5, dt / ROSE_HALF_LIFE)
	for id in _rose:
		var r: PackedFloat32Array = _rose[id]
		for i in r.size():
			r[i] *= kr
		_rose[id] = r


func _stamp_heat(_now: float) -> void :
	for c in contact_list():
		var at: Vector3 = c.pos
		var i: = clampi(int(floor((at.x + _half) / HEAT_CELL)), 0, _hn - 1)
		var j: = clampi(int(floor((at.z + _half) / HEAT_CELL)), 0, _hn - 1)
		_heat[j * _hn + i] += float(c.conf) * 0.35





func note_activity(at: Vector3, weight: = 1.0) -> void :
	if _hn <= 0:
		return
	var i: = int(floor((at.x + _half) / HEAT_CELL))
	var j: = int(floor((at.z + _half) / HEAT_CELL))
	if i < 0 or j < 0 or i >= _hn or j >= _hn:
		return
	_heat[j * _hn + i] += weight



func heat_near(p: Vector3, r: float) -> float:
	var sum: = 0.0
	var rc: = int(ceil(r / HEAT_CELL))
	var ci: = int(floor((p.x + _half) / HEAT_CELL))
	var cj: = int(floor((p.z + _half) / HEAT_CELL))
	var r2: = r * r
	for dj in range( - rc, rc + 1):
		var j: = cj + dj
		if j < 0 or j >= _hn:
			continue
		for di in range( - rc, rc + 1):
			var i: = ci + di
			if i < 0 or i >= _hn:
				continue
			var wx: = (float(i) + 0.5) * HEAT_CELL - _half
			var wz: = (float(j) + 0.5) * HEAT_CELL - _half
			if (wx - p.x) * (wx - p.x) + (wz - p.z) * (wz - p.z) <= r2:
				sum += _heat[j * _hn + i]
	return sum



func heat_peak() -> Vector3:
	var best: = 0.05
	var at: = Vector3.INF
	for j in _hn:
		for i in _hn:
			var h: = _heat[j * _hn + i]
			if h > best:
				best = h
				at = Vector3((float(i) + 0.5) * HEAT_CELL - _half, 0.0, 
					(float(j) + 0.5) * HEAT_CELL - _half)
	return at





func _sample_rose(_now: float) -> void :
	if net == null or game.map == null:
		return
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built:
			continue
		var id: = f.get_instance_id()
		var r: PackedFloat32Array = _rose.get(id, PackedFloat32Array())
		if r.size() != ROSE_BINS:
			r.resize(ROSE_BINS)
			r.fill(0.0)
		for b in ROSE_BINS:
			var a: = TAU * float(b) / float(ROSE_BINS)
			var p: Vector3 = f.global_position + Vector3(cos(a), 0.0, sin(a)) * ROSE_R
			r[b] += game.map.fire_at_point(team, p) * 0.05
		_rose[id] = r



func note_hit(f: Fob, from: Vector3, amount: float) -> void :
	if f == null or not is_instance_valid(f) or from == Vector3.INF:
		return
	var id: = f.get_instance_id()
	var r: PackedFloat32Array = _rose.get(id, PackedFloat32Array())
	if r.size() != ROSE_BINS:
		r.resize(ROSE_BINS)
		r.fill(0.0)
	var d: = from - f.global_position
	d.y = 0.0
	if d.length_squared() < 1.0:
		return
	var a: = atan2(d.z, d.x)
	if a < 0.0:
		a += TAU
	var b: = int(floor(a / TAU * float(ROSE_BINS))) % ROSE_BINS
	r[b] += clampf(amount / 40.0, 0.2, 3.0)
	_rose[id] = r




func hit_bearing(f: Fob) -> Vector3:
	var r: PackedFloat32Array = _rose.get(f.get_instance_id(), PackedFloat32Array())
	if r.size() != ROSE_BINS:
		return Vector3.INF
	var sum: = Vector3.ZERO
	var total: = 0.0
	for b in ROSE_BINS:
		var a: = TAU * (float(b) + 0.5) / float(ROSE_BINS)
		sum += Vector3(cos(a), 0.0, sin(a)) * r[b]
		total += r[b]
	if total < 0.6 or sum.length_squared() < 0.01:
		return Vector3.INF
	return sum.normalized()


func _forget_seen(now: float) -> void :
	for id in _men_seen.keys():
		if now - float(_men_seen[id]. when ) > COMP_LIFE:
			_men_seen.erase(id)
	for id in _hulls_seen.keys():
		if now - float(_hulls_seen[id]. when ) > COMP_LIFE:
			_hulls_seen.erase(id)












func told_by_prisoner(what: StringName, info: Dictionary, conf: float) -> void :
	var now: = _now()
	match what:
		&"men":
			for s in info.get("men_list", []):
				if is_instance_valid(s) and s.get("cls") != null:
					_men_seen[s.get_instance_id()] = {"kind": int(s.cls.kind), "when": now}
		&"armour", &"air":
			var side: int = int(info.get("side", -1))
			for v: Vehicle in game.vehicles:
				if not is_instance_valid(v) or v.dead or v.team != side:
					continue
				var air: = v.heli != null or v.kind == Vehicle.Kind.HIND
				if (what == &"air") != air:
					continue
				_hulls_seen[v.get_instance_id()] = {"kind": v.kind, "when": now}
				if air and aircraft_bearing == Vector3.INF:
					var d: = v.global_position - _gate_of(team)
					d.y = 0.0
					if d.length_squared() > 1.0:
						aircraft_bearing = d.normalized()
		&"base":
			var f = info.get("base")
			if f != null and is_instance_valid(f) and f.team != team:
				var id: int = f.get_instance_id()
				var have: Dictionary = bases.get(id, {})
				if have.is_empty() or float(have.get("conf", 0.0)) < conf:
					bases[id] = {"at": f.global_position, "when": now, "team": f.team, 
						"conf": conf}
				_stamp(id, f.global_position, STRUCT_PAD * 2.0)
		&"building":


			var site = info.get("site")
			if site != null and is_instance_valid(site) and site.team != team:
				var sid: int = site.get_instance_id()
				if site is Fob:
					var hb: Dictionary = bases.get(sid, {})
					if hb.is_empty() or float(hb.get("conf", 0.0)) < conf:
						bases[sid] = {"at": site.global_position, "when": now, "team": site.team, 
							"conf": conf}
				elif site is Facility:
					var hs: Dictionary = sheds.get(sid, {})
					if hs.is_empty() or float(hs.get("conf", 0.0)) < conf:
						sheds[sid] = {"at": site.global_position, "when": now, "team": site.team, 
							"kind": site.kind, "conf": conf}
				_stamp(sid, site.global_position, STRUCT_PAD)
		&"hatch":


			var e = info.get("hatch")
			if e != null and is_instance_valid(e) and e.team != team and e.built:
				_note_hatch(e, now, conf)
				_stamp(e.get_instance_id(), e.surface_point(), STRUCT_PAD)



func composition() -> Dictionary:
	var out: = {}
	for id in _men_seen:
		var k: int = int(_men_seen[id].kind)
		out[k] = int(out.get(k, 0)) + 1
	return out



func hull_kinds() -> Dictionary:
	var out: = {}
	for id in _hulls_seen:
		var k: int = int(_hulls_seen[id].kind)
		out[k] = int(out.get(k, 0)) + 1
	return out













func _infer(now: float) -> void :
	inferred.clear()
	var kinds: = hull_kinds()
	var comp: = composition()
	var wants: = {}
	for k in kinds:

		if k >= 0 and k < Vehicle.ROLE.size() and Vehicle.ROLE[k] == Vehicle.Kind.TANK:
			wants[Facility.Kind.FACTORY] = "a tank was seen"
			wants[Facility.Kind.RESEARCH] = "a tank was seen"
		elif k >= 0 and k < Vehicle.ROLE.size() and Vehicle.ROLE[k] == Vehicle.Kind.HIND:
			wants[Facility.Kind.HELIPAD] = "an aircraft was seen"
		elif k != Vehicle.Kind.TRUCK:
			wants[Facility.Kind.FACTORY] = "a hull was seen"
	if int(comp.get(SoldierClass.Kind.MARKSMAN, 0)) > 0:
		wants[Facility.Kind.RESEARCH] = "a marksman was seen"
	if wants.is_empty():
		return

	for id in sheds:
		wants.erase(int(sheds[id].kind))
	if wants.is_empty():
		return
	var anchor: = _their_anchor()
	if anchor == Vector3.INF:
		return
	for k in wants:
		inferred.append({"at": anchor, "kind": k, "conf": INFER_CONF, 
			"why": wants[k], "when": now})




func _their_anchor() -> Vector3:
	var foe: = _enemy_of(team)
	var gate: = _gate_of(foe)
	var best: = Vector3.INF
	var best_d: = INF
	for id in bases:
		var m: Dictionary = bases[id]
		var d: float = (m.at as Vector3).distance_to(gate)
		if d < best_d:
			best_d = d
			best = m.at
	if best != Vector3.INF:
		return best
	if gate == Vector3.INF:
		return Vector3.INF
	var ours: = _gate_of(team)
	var d2: = ours - gate
	d2.y = 0.0
	if d2.length_squared() < 1.0:
		return gate
	return gate + d2.normalized() * 40.0



func stale_bases() -> Array:
	var out: Array = []
	var now: = _now()
	for id in bases:
		var m: Dictionary = bases[id]
		if now - float(m. when ) < STALE_AFTER:
			continue
		var near: = false
		for s in game.soldiers:
			if s.team == team and not s.dead\
			and s.global_position.distance_to(m.at) < STALE_NEAR:
				near = true
				break
		if near:
			out.append(m.at)
	return out




func attack_forming() -> Fob:
	if net == null:
		return null
	var best: Fob = null
	var best_h: = BLOB_HEAT
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var h: = heat_near(f.global_position, BLOB_R)
		if h > best_h:
			best_h = h
			best = f
	return best








func believed_parent(id: int) -> int:
	var m: Dictionary = bases.get(id, {})
	if m.is_empty():
		return -1
	var gate: = _gate_of(int(m.team))
	var mine: float = (m.at as Vector3).distance_to(gate)
	var best: = -1
	var best_d: = INF
	for other in bases:
		if other == id:
			continue
		var o: Dictionary = bases[other]
		var d_gate: float = (o.at as Vector3).distance_to(gate)
		if d_gate >= mine:
			continue
		var d: float = (o.at as Vector3).distance_to(m.at)
		if d < best_d:
			best_d = d
			best = other
	return best



func believed_articulation() -> Dictionary:
	var out: = {}
	for id in bases:
		var p: = believed_parent(id)
		if p >= 0:
			out[p] = true
	return out




func believed_cut(id: int) -> bool:
	var p: = believed_parent(id)
	if p < 0:
		return false
	var o = instance_from_id(p)
	if o == null or not is_instance_valid(o):
		return true
	var hp = o.get("hp")
	return hp != null and float(hp) <= 0.0






func nearest_enemy_ground(from: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: = INF
	for id in bases:
		var d: float = (bases[id].at as Vector3).distance_to(from)
		if d < best_d:
			best_d = d
			best = bases[id].at
	if best != Vector3.INF:
		return best
	for id in sheds:
		var d2: float = (sheds[id].at as Vector3).distance_to(from)
		if d2 < best_d:
			best_d = d2
			best = sheds[id].at
	if best != Vector3.INF:
		return best
	var peak: = heat_peak()
	if peak != Vector3.INF:
		return peak
	return _gate_of(_enemy_of(team))



func hull_list(batteries_only: = false) -> Array:
	var out: Array = []
	for id in hulls:
		var h: Dictionary = hulls[id]
		if batteries_only and not bool(h.battery):
			continue
		out.append(h)
	return out


func _gate_of(t: int) -> Vector3:
	if net != null and t >= 0 and t < net.gates.size() and net.gates[t] != Vector3.INF:
		return net.gates[t]
	if game != null and game.arena != null and t >= 0 and t < game.arena.spawns.size():
		return game.arena.spawns[t]
	return Vector3.INF



func _enemy_of(t: int) -> int:
	return RtsFoe.pick(game, t)


func _now() -> float:
	return float(SimClock.ms()) * 0.001



func summary() -> String:
	var inf: = ""
	if not inferred.is_empty():
		inf = "(+%d inf)" % inferred.size()
	var tun: = ""
	if not hatches.is_empty() or not walked.is_empty():
		tun = " hatches:%d walked:%d" % [hatches.size(), walked.size()]
	return "pic=men:%d hulls:%d bases:%d sheds:%d%s works:%d line:%d expl=%.0f%%%s" % [
		contacts.size(), hulls.size(), bases.size(), sheds.size(), inf, 
		works.size(), trench.size(), explored_fraction() * 100.0, tun]
