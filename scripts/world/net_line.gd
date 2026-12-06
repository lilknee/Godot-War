class_name NetLine
extends RefCounted



























































const CAMO: = preload("res://scripts/world/camo_net.gd")
const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")

static var lines_on: = not UserArgs.args.has("--nonetlines")
static var barrier_on: = not UserArgs.args.has("--nonetbarrier")



const WIDTH: = 2.6


const SNAP_REACH: = 1.4

const COVER_MIN: = 0.35





const SPINE_STEP: = 0.45
const SMOOTH_PASSES: = 5
const SPINE_EXT: = 0.6



const HW_PAD: = 0.45
const HW_LOOK: = 1.5


const POLE_SDF: = 0.3
const HW_GROW: = 1.2

const CLOSED_EXT: = 0.3



const STAND_OUT: = 0.55
const LANES: = [0.25, 0.75, 0.5]



const BAR_CELL: = 0.5
const BAR_OUT: = 1.2


const BAND_OUT: = 1.15

const OFF_BAND: = 0.3





const BAND_END: = 0.5


const HASH: = 4.0

var tn = null





var _bar: = {}

var _bar_n: = {}
var _bar_box: = Rect2()
var _bar_any: = false

var _chunk_lines: = {}


var _hash: = {}

var _own: = {}

var _renav: Array = []
var _blocks: Array = []
var _blocks_dirty: = true

var _ri_stroke: = {}
var _ri_stroke_n: = -1

var _run_cache: = {}

var _lay_dense: = PackedVector2Array()
var _lay_ri: = PackedInt32Array()
var _lay_s: = PackedFloat32Array()

var _ghost_sig: = ""
var _ghost_mesh: ArrayMesh = null

var renavs: = 0
var band_cells: = 0
var bar_cells: = 0
var index_us: = 0


func _init(trench) -> void :
	tn = trench


func width() -> float:
	return WIDTH




func _runs():
	return tn.runs if tn != null else null


func _run(ri: int):
	return tn.runs._run(ri)



func _is_synth(ri: int) -> bool:
	var runs = _runs()
	return runs != null and ri >= runs.works.runs.size() and ri < runs.painted_from()


func _closed(ri: int) -> bool:
	var r = _run(ri)
	return r.closed or r.kind == FrontWorks.Kind.PIT or r.kind == FrontWorks.Kind.DUGOUT









func _stroke(ri: int):
	var runs = _runs()
	if runs == null or not runs.is_painted(ri):
		return null
	var sid: int = _ri_stroke.get(ri, 0)
	var st = tn.strokes.get(sid) if sid != 0 else null
	if st != null and int(st.ri) == ri:
		return st
	_ri_stroke_n = tn.strokes.size()
	_ri_stroke.clear()
	for id: int in tn.strokes:
		_ri_stroke[int(tn.strokes[id].ri)] = id
	sid = _ri_stroke.get(ri, 0)
	return tn.strokes.get(sid) if sid != 0 else null



func _rc(ri: int) -> Array:
	var pts: PackedVector2Array = _run(ri).pts
	var c: Array = _run_cache.get(ri, [])
	if not c.is_empty() and int(c[0]) == pts.size():
		return c
	var arc: = TrenchBrush.arc_of(pts)
	var st = _stroke(ri)
	var secs: PackedVector2Array
	if st != null:
		secs = st.spans
	elif pts.size() >= 2:
		secs = TrenchBrush.sections(pts)
	else:
		secs = PackedVector2Array([Vector2.ZERO])
	var grid: = {}
	for i in pts.size() - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		for gz in range(floori((minf(a.y, b.y) - 3.0) / HASH), floori((maxf(a.y, b.y) + 3.0) / HASH) + 1):
			for gx in range(floori((minf(a.x, b.x) - 3.0) / HASH), floori((maxf(a.x, b.x) + 3.0) / HASH) + 1):
				var k: = Vector2i(gx, gz)
				if not grid.has(k):
					grid[k] = PackedInt32Array()
				var arr: PackedInt32Array = grid[k]
				arr.append(i)
				grid[k] = arr
	c = [pts.size(), arc, secs, grid]
	_run_cache[ri] = c
	return c




func _sec_dug(ri: int, k: int) -> bool:
	var st = _stroke(ri)
	if st == null:
		var runs = _runs()
		return runs == null or not runs.is_painted(ri)
	return k >= 0 and k < st.dug.size() and st.dug[k] == 1



func _sec_at(ri: int, s: float) -> int:
	var secs: PackedVector2Array = _rc(ri)[2]
	for k in secs.size():
		if s <= secs[k].y + 0.01:
			return k
	return secs.size() - 1




func _project(ri: int, p: Vector2) -> Vector2:
	var c: = _rc(ri)
	var pts: PackedVector2Array = _run(ri).pts
	var arc: PackedFloat32Array = c[1]
	var grid: Dictionary = c[3]
	var best_d: = INF
	var best_s: = 0.0
	var arr: PackedInt32Array = grid.get(Vector2i(floori(p.x / HASH), floori(p.y / HASH)), 
		PackedInt32Array())
	if arr.is_empty():
		arr = PackedInt32Array(range(maxi(pts.size() - 1, 0)))
	for i in arr:
		var q: = Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
		var d: = q.distance_squared_to(p)
		if d < best_d:
			best_d = d
			best_s = arc[i] + q.distance_to(pts[i])
	return Vector2(best_s, sqrt(best_d) if best_d < INF else INF)






func _run_s(ri: int, q: Vector2) -> Vector2:
	var c: = _rc(ri)
	var pts: PackedVector2Array = _run(ri).pts
	var arc: PackedFloat32Array = c[1]
	var grid: Dictionary = c[3]
	var n: = pts.size()
	var arr: PackedInt32Array = grid.get(Vector2i(floori(q.x / HASH), floori(q.y / HASH)), 
		PackedInt32Array())
	if arr.is_empty():
		arr = PackedInt32Array(range(maxi(n - 1, 0)))
	var best: = INF
	var bi: = 0
	var bt: = 0.0
	for i in arr:
		var a: = pts[i]
		var ab: = pts[i + 1] - a
		var l2: = ab.length_squared()
		if l2 < 1e-10:
			continue
		var t: = (q - a).dot(ab) / l2
		var d: = (a + ab * clampf(t, 0.0, 1.0)).distance_to(q)
		if d < best:
			best = d
			bi = i
			bt = t
	if best == INF:
		return Vector2(0.0, INF)
	var seg: = pts[bi].distance_to(pts[bi + 1])
	var s: = arc[bi] + clampf(bt, 0.0, 1.0) * seg
	if bi == 0 and bt < 0.0:
		s = bt * seg
	elif bi == n - 2 and bt > 1.0:
		s = arc[n - 1] + (bt - 1.0) * seg
	return Vector2(s, best)





func _closed_frame(ri: int) -> Array:
	var r = _run(ri)
	var pts: PackedVector2Array = r.pts
	var c: = TrenchRuns._centroid(pts)
	var f: Vector2 = r.front if r.front.length_squared() > 1e-06 else Vector2(0.0, 1.0)
	if r.kind == FrontWorks.Kind.DUGOUT and pts.size() >= 4:
		var al: = (pts[1] - pts[0])
		var hl: = al.length() * 0.5
		al = al.normalized() if al.length_squared() > 1e-06 else Vector2( - f.y, f.x)
		var hx: = (pts[3] - pts[0]).length() * 0.5
		return [c, al, hl + CLOSED_EXT, hx]
	var rad: = FrontWorks.PIT_R
	return [c, Vector2( - f.y, f.x).normalized(), rad + CLOSED_EXT, rad]







func _snap(p: Vector2) -> Dictionary:
	var runs = _runs()
	if runs == null or runs.sdf(p.x, p.y) > SNAP_REACH:
		return {}
	var ri: int = runs.run_at(p)
	if ri < 0:
		return {}
	if _is_synth(ri):
		return {"ri": ri, "s": 0.0, "q": p, "lattice": true}
	var r = _run(ri)

	if r.pts.size() < 2 or r.kind == FrontWorks.Kind.POST:
		return {}
	if _closed(ri):
		var cf: = _closed_frame(ri)
		return {"ri": ri, "s": 0.0, "q": cf[0], "closed": true}
	var pr: = _project(ri, p)
	var c: = _rc(ri)
	return {"ri": ri, "s": pr.x, "q": TrenchBrush.point_at(r.pts, c[1], pr.x, 0.0)}






func layout(raw: PackedVector2Array, _team: int, _opts: = {}) -> Dictionary:
	var out: = {"line": PackedVector2Array(), "dense": PackedVector2Array(), "click": false, 
		"snap_a": Vector2.INF, "snap_b": Vector2.INF}
	var dense: = PackedVector2Array()
	var ris: = PackedInt32Array()
	var ss: = PackedFloat32Array()
	if raw.is_empty() or _runs() == null:
		return out
	var click: = raw.size() < 2 or TrenchBrush.length_of(raw) < FIELD_LINES.MIN_LEN
	if click:
		out.click = true
		var c: = raw[0] if raw.size() == 1 else (raw[0] + raw[raw.size() - 1]) * 0.5
		var sn: = _snap(c)
		if sn.is_empty() or sn.has("lattice"):
			for q: Vector2 in [c - Vector2(0.35, 0.0), c + Vector2(0.35, 0.0)]:
				dense.append(q)
				ris.append(int(sn.get("ri", -1)))
				ss.append(0.0)
		elif sn.has("closed"):
			var cf: = _closed_frame(int(sn.ri))
			var cc: Vector2 = cf[0]
			var al: Vector2 = cf[1]
			for f: float in [-0.6, 0.0, 0.6]:
				dense.append(cc + al * f)
				ris.append(int(sn.ri))
				ss.append(0.0)
		else:
			var ri: int = sn.ri
			var k: = _sec_at(ri, float(sn.s))
			var span: Vector2 = (_rc(ri)[2] as PackedVector2Array)[k]
			_fill(ri, span.x, span.y, dense, ris, ss)
	else:
		var pts: = TrenchBrush.resample(TrenchBrush.smooth(raw), 0.5)
		var last: = {}
		for p in pts:
			var sn: = _snap(p)
			if sn.is_empty():
				dense.append(p)
				ris.append(-1)
				ss.append(0.0)
				last = {}
				continue
			var ri: int = sn.ri
			if not last.is_empty() and int(last.ri) == ri and not sn.has("closed")\
			and not sn.has("lattice") and absf(float(sn.s) - float(last.s)) > 0.8:

				var from: = float(last.s)
				var to: = float(sn.s)
				var tmp: = PackedVector2Array()
				var tri: = PackedInt32Array()
				var tss: = PackedFloat32Array()
				_fill(ri, minf(from, to), maxf(from, to), tmp, tri, tss)
				if to < from:
					tmp.reverse()
					tss.reverse()
				for j in range(1, tmp.size() - 1):
					dense.append(tmp[j])
					ris.append(ri)
					ss.append(tss[j])
			var q: Vector2 = sn.q
			if dense.size() > 0 and ris[ris.size() - 1] == ri\
			and dense[dense.size() - 1].distance_to(q) < 0.05:
				last = sn
				continue
			dense.append(q)
			ris.append(ri)
			ss.append(float(sn.s))
			last = sn
	if dense.size() == 1:
		dense.append(dense[0] + Vector2(0.3, 0.0))
		ris.append(ris[0])
		ss.append(ss[0])
	_lay_dense = dense
	_lay_ri = ris
	_lay_s = ss
	out.line = dense
	out.dense = dense
	return out



func _fill(ri: int, a: float, b: float, dense: PackedVector2Array, ris: PackedInt32Array, 
		ss: PackedFloat32Array) -> void :
	var pts: PackedVector2Array = _run(ri).pts
	var arc: PackedFloat32Array = _rc(ri)[1]
	var n: = maxi(int(ceil((b - a) / 0.5)), 1)
	for i in n + 1:
		var s: = lerpf(a, b, float(i) / float(n))
		dense.append(TrenchBrush.point_at(pts, arc, s, 0.0))
		ris.append(ri)
		ss.append(s)



func _info(dense: PackedVector2Array) -> Array:
	if dense == _lay_dense and _lay_ri.size() == dense.size():
		return [_lay_ri, _lay_s]
	var ris: = PackedInt32Array()
	var ss: = PackedFloat32Array()
	for p in dense:
		var sn: = _snap(p)
		ris.append(int(sn.get("ri", -1)))
		ss.append(float(sn.get("s", 0.0)))
	return [ris, ss]




func _owner(ri: int, rk: int) -> Vector2i:
	var k: Vector2i = _own.get(Vector2i(ri, rk), TrenchNet.NONE)
	if k == TrenchNet.NONE:
		return k
	if tn.works.has(k) or tn.netting.has(k):
		return k
	return TrenchNet.NONE





func owned(ri: int, k: int) -> bool:
	return k >= 0 and _owner(ri, k) != TrenchNet.NONE



func _cell_netted(c: Vector2i) -> bool:
	return tn.netting.has(c) or (tn.works.has(c) and String(tn.job_at(c)) == TrenchNet.JOB_NET)







func check(dense: PackedVector2Array, team: int, _opts: = {}) -> PackedByteArray:
	var out: = PackedByteArray()
	out.resize(dense.size())
	if _runs() == null:
		out.fill(FIELD_LINES.Bad.NOT_DUG)
		return out
	var info: = _info(dense)
	var ris: PackedInt32Array = info[0]
	var ss: PackedFloat32Array = info[1]
	var half: float = tn.half
	for i in dense.size():
		var p: = dense[i]
		var ri: = ris[i]
		var bad: int = FIELD_LINES.Bad.OK
		if ri < 0:
			bad = FIELD_LINES.Bad.NOT_DUG
		elif absf(p.x) > half - FIELD_LINES.EDGE or absf(p.y) > half - FIELD_LINES.EDGE:
			bad = FIELD_LINES.Bad.EDGE
		elif _is_synth(ri):
			var c: Vector2i = tn.cell_of(Vector3(p.x, 0.0, p.y))
			if not tn.cells.has(c):
				bad = FIELD_LINES.Bad.NOT_DUG
			elif _cell_netted(c):
				bad = FIELD_LINES.Bad.CROWD
		else:
			var r = _run(ri)
			if int(r.team) >= 0 and int(r.team) != team:
				bad = FIELD_LINES.Bad.CHANNEL
			else:
				var k: = 0 if _closed(ri) else _sec_at(ri, ss[i])
				if not _sec_dug(ri, k):
					bad = FIELD_LINES.Bad.NOT_DUG
				elif _owner(ri, k) != TrenchNet.NONE:
					bad = FIELD_LINES.Bad.CROWD
				elif _built_over(p):
					bad = FIELD_LINES.Bad.BUILT
		if bad == FIELD_LINES.Bad.OK and i > 0 and ris[i - 1] >= 0 and ris[i - 1] != ri:
			bad = FIELD_LINES.Bad.SELF
		out[i] = bad
	return out







func _built_over(p: Vector2) -> bool:
	var ar = tn.game.get("arena") if tn.game != null else null
	return ar != null and ar.has_method("building_at")\
	and ar.building_at(Vector3(p.x, 0.0, p.y)) != null



func why(flags: PackedByteArray) -> String:
	var seen: = {}
	for f in flags:
		seen[int(f)] = true
	if seen.has(FIELD_LINES.Bad.NOT_DUG):
		return "ONLY OVER A DUG TRENCH"
	if seen.has(FIELD_LINES.Bad.CROWD):
		return "ALREADY NETTED"
	if seen.has(FIELD_LINES.Bad.CHANNEL):
		return "NOT OUR TRENCH"
	if seen.has(FIELD_LINES.Bad.BUILT):
		return "BUILT OVER"
	if seen.has(FIELD_LINES.Bad.EDGE):
		return "TOO NEAR THE EDGE"
	return ""





func _plan_of(line: PackedVector2Array, team: int) -> Dictionary:
	if line.size() < 2 or _runs() == null:
		return {}
	var info: = _info(line)
	var ris: PackedInt32Array = info[0]
	var ss: PackedFloat32Array = info[1]
	var votes: = {}
	for ri in ris:
		if ri >= 0:
			votes[ri] = int(votes.get(ri, 0)) + 1
	var ri: = -1
	var most: = 0
	for k: int in votes:
		if int(votes[k]) > most:
			most = int(votes[k])
			ri = k
	if ri < 0:
		return {}
	if _is_synth(ri):
		var cells: Array = []
		for p in line:
			var c: Vector2i = tn.cell_of(Vector3(p.x, 0.0, p.y))
			if tn.cells.has(c) and not _cell_netted(c) and not cells.has(c):
				cells.append(c)
		return {"ri": ri, "cells": cells, "n": cells.size()} if not cells.is_empty() else {}
	var r = _run(ri)
	if int(r.team) >= 0 and int(r.team) != team or r.kind == FrontWorks.Kind.POST:
		return {}
	if _closed(ri):
		var ok: = _sec_dug(ri, 0) and _owner(ri, 0) == TrenchNet.NONE
		var cf: = _closed_frame(ri)
		return {"ri": ri, "a": 0.0, "b": float(cf[2]) * 2.0, "closed": true, 
			"rk": PackedInt32Array([0]), "n": 1 if ok else 0}
	var smin: = INF
	var smax: = - INF
	for i in ris.size():
		if ris[i] == ri:
			smin = minf(smin, ss[i])
			smax = maxf(smax, ss[i])
	var secs: PackedVector2Array = _rc(ri)[2]
	var k0: = _sec_at(ri, smin)
	var k1: = _sec_at(ri, smax)
	if k1 > k0:
		var len0: = maxf(secs[k0].y - secs[k0].x, 0.01)
		if (secs[k0].y - smin) / len0 < COVER_MIN:
			k0 += 1
		var len1: = maxf(secs[k1].y - secs[k1].x, 0.01)
		if (smax - secs[k1].x) / len1 < COVER_MIN:
			k1 -= 1
	if k1 < k0:
		k1 = k0
	var rk: = PackedInt32Array()
	var n: = 0
	for k in range(k0, k1 + 1):
		rk.append(k)
		if _sec_dug(ri, k) and _owner(ri, k) == TrenchNet.NONE:
			n += 1
	return {"ri": ri, "a": secs[k0].x, "b": secs[k1].y, "closed": false, "rk": rk, "n": n}




func preview(line: PackedVector2Array, team: int, _opts: = {}) -> Dictionary:
	var pl: = _plan_of(line, team)
	if pl.is_empty():
		return {"items": [], "sections": 0, "mult": 1}
	return {"items": [], "sections": int(pl.n), "mult": 1, "cells": pl.get("cells", []), 
		"net": pl}




func stake_cells(cells: Array, team: int) -> int:
	var n: = 0
	for c: Vector2i in cells:
		if tn.can_place_job(c, TrenchNet.JOB_NET) and tn.plan_job(c, TrenchNet.JOB_NET, team):
			n += 1
	return n




func prepare(line: PackedVector2Array, team: int, meta: Dictionary) -> Dictionary:
	var m: = meta.duplicate(true)
	if m.has("ri"):
		return m
	var pl: = _plan_of(line, team)
	if pl.is_empty() or pl.has("cells"):
		m["ri"] = -1
		return m
	var st = _stroke(int(pl.ri))
	m["ri"] = int(pl.ri)
	m["sid"] = int(st.id) if st != null else 0
	m["a"] = float(pl.a)
	m["b"] = float(pl.b)
	m["closed"] = bool(pl.closed)
	return m






func stake_run(ri: int, a: float, b: float, team: int) -> int:
	if _runs() == null or ri < 0:
		return 0
	var st = _stroke(ri)
	var meta: = {"ri": ri, "sid": int(st.id) if st != null else 0, "a": a, "b": b, 
		"closed": _closed(ri), "prepared": true}
	var line: PackedVector2Array
	if _closed(ri):
		var cf: = _closed_frame(ri)
		meta["a"] = 0.0
		meta["b"] = float(cf[2]) * 2.0
		line = PackedVector2Array([cf[0] - cf[1] * cf[2], cf[0] + cf[1] * cf[2]])
	else:
		var pts: PackedVector2Array = _run(ri).pts
		line = TrenchBrush.piece(pts, _rc(ri)[1], a, b)
	return tn.plan_line(line, TrenchNet.JOB_NET, team, meta)







func spans(L) -> PackedVector2Array:
	var ri: = int(L.meta.get("ri", -1))
	if ri < 0 or _runs() == null or ri >= _run_count():
		return PackedVector2Array()
	var st = _stroke(ri)
	var sid: = int(L.meta.get("sid", 0))
	if (st != null and int(st.id) != sid) or (st == null and sid != 0):
		push_warning("NetLine: line %d's trench %d is stroke %d here, %d where it was drawn"
			%[L.id, ri, int(st.id) if st != null else 0, sid])
	var a: = float(L.meta.get("a", 0.0))
	var b: = float(L.meta.get("b", 0.0))
	if bool(L.meta.get("closed", false)):
		var cf: = _closed_frame(ri)
		L.line = PackedVector2Array([cf[0] - cf[1] * cf[2], cf[0] + cf[1] * cf[2]])
		L.arc = TrenchBrush.arc_of(L.line)
		L.data["rk"] = PackedInt32Array([0])
		return PackedVector2Array([Vector2(0.0, float(cf[2]) * 2.0)])
	var pts: PackedVector2Array = _run(ri).pts
	var c: = _rc(ri)
	L.line = TrenchBrush.piece(pts, c[1], a, b)
	L.arc = TrenchBrush.arc_of(L.line)
	var out: = PackedVector2Array()
	var rk: = PackedInt32Array()
	var secs: PackedVector2Array = c[2]
	for k in secs.size():
		if secs[k].x >= a - 0.02 and secs[k].y <= b + 0.02:
			out.append(Vector2(secs[k].x - a, secs[k].y - a))
			rk.append(k)
	L.data["rk"] = rk
	return out


func _run_count() -> int:
	var runs = _runs()
	return runs.works.runs.size() + runs._synth.size() if runs != null else 0



func stakes(L, k: int) -> bool:
	var ri: = int(L.meta.get("ri", -1))
	var rk: PackedInt32Array = L.data.get("rk", PackedInt32Array())
	if ri < 0 or k >= rk.size() or not _sec_dug(ri, rk[k]):
		return false
	var key: = TrenchNet.line_key(L.id, k)
	var own: = _owner(ri, rk[k])
	if own != TrenchNet.NONE and own != key:
		return false
	_own[Vector2i(ri, rk[k])] = key
	return true





func on_plan(L) -> void :
	var ri: = int(L.meta.get("ri", -1))
	if ri < 0 or L.spans.is_empty():
		return
	var geo: = _geometry(ri, float(L.meta.get("a", 0.0)), float(L.meta.get("b", 0.0)), 
		bool(L.meta.get("closed", false)), L.spans, L.team)
	for key in geo:
		L.data[key] = geo[key]

	var cks: = []
	for k in L.spans.size():
		var m: Vector2 = L.mid(k)
		var ck: Vector2i = tn.nets()._chunk(tn.cell_of(Vector3(m.x, 0.0, m.y)))
		cks.append(ck)
		if not _chunk_lines.has(ck):
			_chunk_lines[ck] = {}
		(_chunk_lines[ck] as Dictionary)[L.id] = true
	L.data["ck"] = cks
	var spine: PackedVector3Array = geo.spine
	var sarc: PackedFloat32Array = geo.sarc
	var secs: PackedFloat32Array = geo.secs
	var hw_max: = 0.0
	for h in (geo.hw as PackedFloat32Array):
		hw_max = maxf(hw_max, h)
	var reach: = hw_max + 1.2
	for k in L.spans.size():
		var lo: = Vector2(INF, INF)
		var hi: = Vector2( - INF, - INF)
		for i in spine.size():
			if sarc[i] < secs[k] - 0.6 or sarc[i] > secs[k + 1] + 0.6:
				continue
			lo = Vector2(minf(lo.x, spine[i].x), minf(lo.y, spine[i].z))
			hi = Vector2(maxf(hi.x, spine[i].x), maxf(hi.y, spine[i].z))
		if lo.x == INF:
			continue
		for gz in range(floori((lo.y - reach) / HASH), floori((hi.y + reach) / HASH) + 1):
			for gx in range(floori((lo.x - reach) / HASH), floori((hi.x + reach) / HASH) + 1):
				var hk: = Vector2i(gx, gz)
				if not _hash.has(hk):
					_hash[hk] = []
				(_hash[hk] as Array).append([L.id, k])





func _geometry(ri: int, a: float, b: float, closed: bool, spans: PackedVector2Array, 
		team: int) -> Dictionary:
	var runs = _runs()
	var r = _run(ri)
	var pts: = PackedVector2Array()
	var base: float = float(r.width) * 0.5 + TrenchRuns.WOBBLE + HW_PAD
	var front_v: Vector2 = r.front
	if front_v.length_squared() < 1e-06:
		front_v = TrenchBrush.enemy_front(tn.game.arena if tn.game != null else null, team)
	var secs: = PackedFloat32Array()
	if closed:
		var cf: = _closed_frame(ri)
		var c: Vector2 = cf[0]
		var al: Vector2 = cf[1]
		var hl: float = cf[2]
		base = float(cf[3]) + TrenchRuns.WOBBLE + HW_PAD
		var n: = maxi(int(ceil(hl * 2.0 / SPINE_STEP)), 2)
		for i in n + 1:
			pts.append(c + al * lerpf( - hl, hl, float(i) / float(n)))
		secs = PackedFloat32Array([0.0, hl * 2.0])
	else:
		var rpts: PackedVector2Array = r.pts
		var arc: PackedFloat32Array = _rc(ri)[1]
		var total: = arc[arc.size() - 1]
		var lo: = maxf(a - SPINE_EXT, 0.0)
		var hi: = minf(b + SPINE_EXT, total)
		pts = TrenchBrush.resample(TrenchBrush.piece(rpts, arc, lo, hi), SPINE_STEP)
		for _p in SMOOTH_PASSES:
			var c2: = pts.duplicate()
			for i in range(1, pts.size() - 1):
				c2[i] = (pts[i - 1] + pts[i] * 2.0 + pts[i + 1]) * 0.25
			pts = c2
	var spine: = PackedVector3Array()
	var sarc: = PackedFloat32Array()
	var t: = 0.0
	for i in pts.size():
		if i > 0:
			t += pts[i].distance_to(pts[i - 1])
		spine.append(Vector3(pts[i].x, 0.0, pts[i].y))
		sarc.append(t)
	if not closed:

		var rpts: PackedVector2Array = r.pts
		var arc: PackedFloat32Array = _rc(ri)[1]
		var prev: = - INF
		for k in spans.size() + 1:
			var s_run: float = a + (spans[k].x if k < spans.size() else spans[spans.size() - 1].y)
			var q: = TrenchBrush.point_at(rpts, arc, s_run, 0.0)
			var s: = _spine_s(pts, sarc, q)
			s = maxf(s, prev + 0.3)
			secs.append(s)
			prev = s

		for k in secs.size():
			secs[k] = minf(secs[k], sarc[sarc.size() - 1])



	var hw: = PackedFloat32Array()
	hw.resize(spine.size())
	hw.fill(base)
	if not closed:
		var dev: = PackedFloat32Array()
		dev.resize(spine.size())
		dev.fill(0.0)
		var rpts: PackedVector2Array = r.pts
		var arc: PackedFloat32Array = _rc(ri)[1]
		var s: = maxf(a - SPINE_EXT, 0.0)
		var hi: = minf(b + SPINE_EXT, arc[arc.size() - 1])
		while s <= hi + 0.001:
			var q: = TrenchBrush.point_at(rpts, arc, s, 0.0)
			var bi: = 0
			var bd: = INF
			for i in pts.size():
				var dd: = pts[i].distance_squared_to(q)
				if dd < bd:
					bd = dd
					bi = i
			dev[bi] = maxf(dev[bi], sqrt(bd))
			s += 0.3
		var look: = int(ceil(HW_LOOK / SPINE_STEP))
		for i in spine.size():
			var m: = 0.0
			for j in range(maxi(i - look, 0), mini(i + look, spine.size() - 1) + 1):
				m = maxf(m, dev[j])
			hw[i] = base + m



	if runs != null:
		for k in secs.size():
			var i: = clampi(sarc.bsearch(secs[k]), 0, spine.size() - 1)
			var p: = pts[i]
			var dir: = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)])
			dir = dir.normalized() if dir.length_squared() > 1e-08 else Vector2(1.0, 0.0)
			var side: = Vector2( - dir.y, dir.x)
			var grow: = 0.0
			while grow <= HW_GROW:
				var w: = hw[i] + grow
				var qa: = p + side * w
				var qb: = p - side * w
				if runs.sdf(qa.x, qa.y) >= POLE_SDF and runs.sdf(qb.x, qb.y) >= POLE_SDF:
					break
				grow += 0.1
			if grow > 0.0 and grow <= HW_GROW:
				for j in spine.size():
					var dsa: = absf(sarc[j] - sarc[i])
					if dsa < 1.2:
						hw[j] = maxf(hw[j], hw[i] + grow * (1.0 - dsa / 1.2))


	var mid: = clampi(pts.size() / 2, 0, pts.size() - 1)
	var d2: = pts[mini(mid + 1, pts.size() - 1)] - pts[maxi(mid - 1, 0)]
	var side2: = Vector2( - d2.y, d2.x)
	var fr: = signf(side2.dot(front_v))
	if fr == 0.0:
		fr = 1.0
	return {"spine": spine, "sarc": sarc, "hw": hw, "secs": secs, "front": fr, 
		"seed": ri * 7919 + int(a * 10.0) * 104729}



static func _spine_s(pts: PackedVector2Array, sarc: PackedFloat32Array, q: Vector2) -> float:
	var best: = INF
	var bs: = 0.0
	for i in pts.size() - 1:
		var c: = Geometry2D.get_closest_point_to_segment(q, pts[i], pts[i + 1])
		var d: = c.distance_squared_to(q)
		if d < best:
			best = d
			bs = sarc[i] + c.distance_to(pts[i])
	return bs





func stand(L, k: int, i: int) -> Vector3:
	var f: = _frame(L, k, LANES[i % LANES.size()])
	if f.is_empty():
		return Vector3(1000000.0, 0.0, 1000000.0)
	var side_s: = - float(L.data.get("front", 1.0)) if i % 2 == 0 else float(L.data.get("front", 1.0))
	var p: Vector3 = f.p + f.side * side_s * (float(f.hw) + STAND_OUT + float(i / 3) * 0.6)
	return _out_of_channels(p)



func focus(L, k: int, i: = 0) -> Vector3:
	var f: = _frame(L, k, LANES[i % LANES.size()])
	if f.is_empty():
		return Vector3(1000000.0, 0.0, 1000000.0)
	var side_s: = - float(L.data.get("front", 1.0)) if i % 2 == 0 else float(L.data.get("front", 1.0))
	return f.p + f.side * side_s * float(f.hw)



func _out_of_channels(p: Vector3) -> Vector3:
	var runs = _runs()
	if runs == null:
		return p
	var q: = Vector2(p.x, p.z)
	for _i in 8:
		var d: float = runs.sdf(q.x, q.y)
		if d >= POLE_SDF + 0.2:
			break
		var n: Vector2 = runs.normal_at(q.x, q.y)
		if n == Vector2.ZERO:
			break
		q += n * maxf(POLE_SDF + 0.25 - d, 0.1)
	return Vector3(q.x, 0.0, q.y)




func _frame(L, k: int, f: float) -> Dictionary:
	var spine: PackedVector3Array = L.data.get("spine", PackedVector3Array())
	var secs: PackedFloat32Array = L.data.get("secs", PackedFloat32Array())
	if spine.size() < 2 or k + 1 >= secs.size():
		return {}
	var fr: = CAMO.Frame.new(spine, L.data.hw, L.data.sarc, Vector3.UP)
	return fr.at(lerpf(secs[k], secs[k + 1], f))


func width_of(L) -> float:
	var hw: PackedFloat32Array = L.data.get("hw", PackedFloat32Array())
	if hw.is_empty():
		return WIDTH
	var t: = 0.0
	for h in hw:
		t += h
	return t / float(hw.size()) * 2.0




func draw_progress(_L, _k: int, _done: float, _v: = PackedVector3Array(), 
		_n: = PackedVector3Array(), _cl: = PackedColorArray()) -> void :
	pass





func lay(L, k: int) -> Dictionary:
	var key: = TrenchNet.line_key(L.id, k)
	var ri: = int(L.meta.get("ri", -1))
	var rk: PackedInt32Array = L.data.get("rk", PackedInt32Array())
	if ri >= 0 and k < rk.size():
		var at: = Vector2i(ri, rk[k])




		for old in _torn_at(ri, rk[k]):
			if old != key:
				_take_down(old)
		_own[at] = key
	tn.netting[key] = true
	tn.net_torn.erase(key)
	tn.net_team[key] = L.team
	tn.nets_changed(key)
	return {"rect": Rect2(), "solid": false, "ids": []}




func torn_here(ri: int, k: int) -> bool:
	return not tn.net_torn.is_empty() and not _torn_at(ri, k).is_empty()




func _torn_at(ri: int, rk: int) -> Array:
	var out: Array = []
	for c: Vector2i in tn.net_torn:
		if not TrenchNet.is_line_key(c):
			continue
		var OL = tn.line_of(c)
		if OL == null or OL.job != TrenchNet.JOB_NET or int(OL.meta.get("ri", -1)) != ri:
			continue
		var ork: PackedInt32Array = OL.data.get("rk", PackedInt32Array())
		if c.y >= 0 and c.y < ork.size() and ork[c.y] == rk:
			out.append(c)
	return out




func _take_down(key: Vector2i) -> void :
	var OL = tn.line_of(key)
	tn.net_torn.erase(key)
	tn.netting.erase(key)
	tn.net_team.erase(key)
	if OL != null and key.y < OL.laid.size():
		OL.laid[key.y] = 0
		tn.nets_changed(key)
		tn._drop_line_if_empty(OL)


func remove(L, k: int) -> Dictionary:
	var key: = TrenchNet.line_key(L.id, k)
	tn.netting.erase(key)
	tn.net_torn.erase(key)
	tn.net_team.erase(key)
	var ri: = int(L.meta.get("ri", -1))
	var rk: PackedInt32Array = L.data.get("rk", PackedInt32Array())
	if ri >= 0 and k < rk.size() and _own.get(Vector2i(ri, rk[k]), TrenchNet.NONE) == key:
		_own.erase(Vector2i(ri, rk[k]))
	tn.nets_changed(key)
	return {"rect": Rect2(), "solid": false, "ids": []}




func forget(L) -> void :
	for ck in L.data.get("ck", []):
		var d: Dictionary = _chunk_lines.get(ck, {})
		d.erase(L.id)
		if d.is_empty():
			_chunk_lines.erase(ck)
		tn.nets()._dirty[ck] = true
	for hk in _hash.keys():
		var arr: Array = _hash[hk]
		for j in range(arr.size() - 1, -1, -1):
			if int(arr[j][0]) == L.id:
				arr.remove_at(j)
		if arr.is_empty():
			_hash.erase(hk)


	for c: Vector2i in (L.data.get("bar", {}) as Dictionary):
		var n: = int(_bar_n.get(c, 0)) - 1
		if n <= 0:
			_bar_n.erase(c)
			_bar.erase(c)
		else:
			_bar_n[c] = n
	L.data.erase("bar")
	_bar_any = not _bar.is_empty()
	bar_cells = _bar.size()
	for at: Vector2i in _own.keys():
		var key: Vector2i = _own[at]
		if key.x - TrenchNet.LINE_X == L.id:
			_own.erase(at)
	_blocks_dirty = true


func flush() -> void :
	pass








func _index_bar(L, k: int) -> void :
	var runs = _runs()
	if runs == null or k >= L.spans.size():
		return
	var t0: = Time.get_ticks_usec()
	var ri: = int(L.meta.get("ri", -1))
	var closed: = bool(L.meta.get("closed", false))
	var span: Vector2 = L.spans[k]
	var lo: = span.x - 0.6
	var hi: = span.y + 0.6
	var reach: = float(_run(ri).width) * 0.5 + TrenchRuns.WOBBLE + BAR_OUT + 0.2
	var line: PackedVector2Array = L.line
	var arc: PackedFloat32Array = L.arc
	var cf: Array = _closed_frame(ri) if closed else []
	if closed:
		reach = float(cf[2]) + BAR_OUT + 0.4
	var a0: = float(L.meta.get("a", 0.0))
	var box: = Rect2()
	var first: = true
	var seen: = {}
	var mine: Dictionary = L.data.get("bar", {})
	for i in line.size() - 1:
		if arc[i + 1] < lo or arc[i] > hi:
			continue
		var a: = line[i]
		var b: = line[i + 1]
		for gz in range(floori((minf(a.y, b.y) - reach) / BAR_CELL), floori((maxf(a.y, b.y) + reach) / BAR_CELL) + 1):
			for gx in range(floori((minf(a.x, b.x) - reach) / BAR_CELL), floori((maxf(a.x, b.x) + reach) / BAR_CELL) + 1):
				var c: = Vector2i(gx, gz)
				if seen.has(c):
					continue
				seen[c] = true
				var q: = Vector2((float(gx) + 0.5) * BAR_CELL, (float(gz) + 0.5) * BAR_CELL)
				var d: float = runs.sdf(q.x, q.y)
				if d > BAR_OUT:
					continue
				if runs.run_at(q) != ri:
					continue
				var sr: = _closed_s(cf, q) if closed else _run_s(ri, q)
				var s: = sr - Vector2(0.0 if closed else a0, 0.0)
				if s.y > reach or s.x < lo or s.x > hi:
					continue
				_bar[c] = Vector2(float(ri), sr.x)
				if not mine.has(c):
					mine[c] = true
					_bar_n[c] = int(_bar_n.get(c, 0)) + 1
				var r: = Rect2(q - Vector2(0.25, 0.25), Vector2(0.5, 0.5))
				box = r if first else box.merge(r)
				first = false
	L.data["bar"] = mine
	if not first:
		_bar_box = box if not _bar_any else _bar_box.merge(box)
		_bar_any = true
	bar_cells = _bar.size()
	index_us = Time.get_ticks_usec() - t0




static func _closed_s(cf: Array, q: Vector2) -> Vector2:
	var c: Vector2 = cf[0]
	var al: Vector2 = cf[1]
	var rel: = q - c
	return Vector2(rel.dot(al) + float(cf[2]), absf(rel.cross(al)))




func _line_s(L, q: Vector2, cf: Array) -> Vector2:
	if not cf.is_empty():
		var c: Vector2 = cf[0]
		var al: Vector2 = cf[1]
		var rel: = q - c
		return Vector2(rel.dot(al) + float(cf[2]), absf(rel.cross(al)))
	var line: PackedVector2Array = L.line
	var arc: PackedFloat32Array = L.arc
	var best: = INF
	var bs: = 0.0
	var n: = line.size()
	for i in n - 1:
		var a: = line[i]
		var b: = line[i + 1]
		var ab: = b - a
		var l2: = ab.length_squared()
		if l2 < 1e-10:
			continue
		var t: = (q - a).dot(ab) / l2
		var s: = arc[i] + t * sqrt(l2)
		if (i > 0 or t >= 0.0) and (i < n - 2 or t <= 1.0):
			t = clampf(t, 0.0, 1.0)
			s = arc[i] + t * sqrt(l2)
		var d: = (a + ab * t).distance_to(q)
		if d < best:
			best = d
			bs = s
	return Vector2(bs, best)






func barred(p: Vector2, slack: = 0.0) -> bool:
	if not barrier_on:
		return false
	if not tn.cells.is_empty() and _lattice_barred(p, slack):
		return true
	if not _bar_any:
		return false
	var e = _bar.get(Vector2i(floori(p.x / BAR_CELL), floori(p.y / BAR_CELL)))
	if e == null:
		return false
	return _netted_at(int((e as Vector2).x), (e as Vector2).y, slack)


func _up(L, k: int) -> bool:
	return k >= 0 and k < L.spans.size() and tn.netting.has(TrenchNet.line_key(L.id, k))




func _run_up(ri: int, k: int) -> bool:
	return k >= 0 and tn.netting.has(_own.get(Vector2i(ri, k), TrenchNet.NONE))






func _netted_at(ri: int, s: float, slack: float) -> bool:
	if ri < 0 or _runs() == null or ri >= _run_count():
		return false
	if _closed(ri):

		var len: = float(_closed_frame(ri)[2]) * 2.0
		return _run_up(ri, 0) and s >= len * 0.25 + slack and s <= len * 0.75 - slack
	var secs: PackedVector2Array = _rc(ri)[2]
	var n: = secs.size()
	if n == 0:
		return false
	var k: = -1
	if s >= secs[0].x:
		k = n
		for j in n:
			if s <= secs[j].y:
				k = j
				break
	if k >= 0 and k < n and _run_up(ri, k):
		if s - secs[k].x < slack and not _run_up(ri, k - 1):
			return false
		if secs[k].y - s < slack and (k + 1 >= n or not _run_up(ri, k + 1)):
			return false
		return true
	if slack >= 0.0:
		return false

	var before: = k - 1 if k >= 0 else -1
	var after: = k + 1 if k >= 0 and k < n else n
	if k < 0:
		after = 0
	if before >= 0 and before < n and _run_up(ri, before) and s - secs[before].y < - slack:
		return true
	if after >= 0 and after < n and _run_up(ri, after) and secs[after].x - s < - slack:
		return true
	return false





func run_sec(key: Vector2i) -> Vector2i:
	var L = tn.line_of(key)
	if L == null or L.job != TrenchNet.JOB_NET:
		return Vector2i(-1, -1)
	var rk: PackedInt32Array = L.data.get("rk", PackedInt32Array())
	var ri: = int(L.meta.get("ri", -1))
	if ri < 0 or key.y < 0 or key.y >= rk.size():
		return Vector2i(-1, -1)
	return Vector2i(ri, rk[key.y])





func _lattice_barred(p: Vector2, slack: float) -> bool:
	if tn.netting.is_empty():
		return false
	var c0: Vector2i = tn.cell_of(Vector3(p.x, 0.0, p.y))
	for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var c: = c0 + d
		if not tn.netting.has(c) or not tn.cells.has(c):
			continue
		var axis: int = tn.nets().axis_of(c)
		var ax: = Vector2(1.0, 0.0) if axis == 0 else Vector2(0.0, 1.0)
		var w: Vector3 = tn.centre_of(c)
		var rel: = p - Vector2(w.x, w.z)
		var along: = rel.dot(ax)
		var across: = absf(rel.dot(Vector2( - ax.y, ax.x)))
		if across < TrenchNet.CHANNEL * 0.5 - 0.6 or across > TrenchNet.CELL * 0.5 + BAR_OUT:
			continue
		var half: = TrenchNet.CELL * 0.5
		var lo: = - half + (slack if not tn.netting.has(c - Vector2i(ax)) else 0.0)
		var hi: = half - (slack if not tn.netting.has(c + Vector2i(ax)) else 0.0)
		if along >= lo and along <= hi:
			return true
	return false





func leg_barred(a: Vector3, b: Vector3) -> bool:
	if not barrier_on or ( not _bar_any and tn.cells.is_empty()):
		return false
	var runs = _runs()
	if runs == null:
		return false
	var a2: = Vector2(a.x, a.z)
	var b2: = Vector2(b.x, b.z)
	if _bar_any and tn.cells.is_empty():
		var lb: = Rect2(a2, Vector2.ZERO).expand(b2).grow(0.5)
		if not _bar_box.intersects(lb):
			return false
	var len: = a2.distance_to(b2)
	if len < 0.05:
		return false
	var u: = (b2 - a2) / len
	var t: = 0.0
	var prev_in: bool = runs.sdf(a2.x, a2.y) < 0.0
	var prev_t: = 0.0
	var guard: = 0
	while t < len and guard < 400:
		guard += 1
		var q: = a2 + u * t
		var d: float = runs.sdf(q.x, q.y)
		var now_in: = d < 0.0
		if now_in != prev_in:
			var lo: = prev_t
			var hi: = t
			for _k in 6:
				var m: = (lo + hi) * 0.5
				var mq: = a2 + u * m
				if (runs.sdf(mq.x, mq.y) < 0.0) == prev_in:
					lo = m
				else:
					hi = m
			if barred(a2 + u * ((lo + hi) * 0.5), TrenchRuns.BAR_LIP_SLACK):
				return true
			prev_in = now_in
		prev_t = t
		t += maxf(absf(d) * 0.9, 0.15)
	return false




func off_band(p: Vector3) -> Vector3:
	if not barrier_on or p.y < -0.5 or ( not _bar_any and tn.cells.is_empty()):
		return p
	var runs = _runs()
	if runs == null:
		return p
	var q: = Vector2(p.x, p.z)
	var d: float = runs.sdf(q.x, q.y)




	if d < -0.5 or d > BAND_OUT + 0.05 or not barred(q, 0.0):
		return p





	if d < 0.0 and p.y < (-0.1 if TrenchRuns.stable_on else - TrenchNet.DEPTH * 0.45):
		return p
	for _i in 6:
		var n: Vector2 = runs.normal_at(q.x, q.y)
		if n == Vector2.ZERO:
			break
		q += n * maxf(BAND_OUT + OFF_BAND - d, 0.1)
		d = runs.sdf(q.x, q.y)
		if d >= BAND_OUT + OFF_BAND - 0.05:
			break
	return Vector3(q.x, p.y, q.y)







func nav_blocks() -> Array:
	if not barrier_on:
		return []
	if not _blocks_dirty:
		return _blocks
	_blocks_dirty = false
	_blocks = []
	band_cells = 0
	var m = tn.game.get("map") if tn.game != null else null
	if m == null or _runs() == null:
		return _blocks
	var origin: float = float(m.ORIGIN)
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_NET:
			continue
		var cache: Dictionary = L.data.get("band", {})
		if float(L.data.get("band_o", INF)) != origin:
			cache = {}
			L.data["band_o"] = origin
		for k in L.spans.size():
			if not _up(L, k):
				continue
			if not cache.has(k):
				cache[k] = _band_of(L, k, origin)
			var e: Array = cache[k]
			if (e[0] as PackedVector2Array).is_empty():
				continue
			_blocks.append({"band": e[0], "rect": e[1]})
			band_cells += (e[0] as PackedVector2Array).size()
		L.data["band"] = cache
	for c: Vector2i in tn.netting:
		if _is_lattice(c) and tn.cells.has(c):
			var e: = _lattice_band(c, origin)
			if not (e[0] as PackedVector2Array).is_empty():
				_blocks.append({"band": e[0], "rect": e[1]})
				band_cells += (e[0] as PackedVector2Array).size()
	return _blocks



func _band_of(L, k: int, origin: float) -> Array:
	var runs = _runs()
	var ri: = int(L.meta.get("ri", -1))
	var closed: = bool(L.meta.get("closed", false))
	var cf: Array = _closed_frame(ri) if closed else []
	var span: Vector2 = L.spans[k]
	var reach: = float(_run(ri).width) * 0.5 + TrenchRuns.WOBBLE + BAND_OUT + 0.4 + BAND_END
	if closed:
		reach = float(cf[2]) + BAND_OUT + 0.4
	var pts: = PackedVector2Array()
	var line: PackedVector2Array = L.line
	var arc: PackedFloat32Array = L.arc
	var cell: = TacticalMap.CELL
	var a0: = float(L.meta.get("a", 0.0))
	var seen: = {}
	var box: = Rect2()
	var first: = true
	for i in line.size() - 1:
		if arc[i + 1] < span.x - 0.6 or arc[i] > span.y + 0.6:
			continue
		var a: = line[i]
		var b: = line[i + 1]
		var i0: = floori((minf(a.x, b.x) - reach - origin) / cell)
		var i1: = floori((maxf(a.x, b.x) + reach - origin) / cell)
		var j0: = floori((minf(a.y, b.y) - reach - origin) / cell)
		var j1: = floori((maxf(a.y, b.y) + reach - origin) / cell)
		for j in range(j0, j1 + 1):
			for ii in range(i0, i1 + 1):
				var key: = Vector2i(ii, j)
				if seen.has(key):
					continue
				seen[key] = true
				var q: = Vector2(origin + (float(ii) + 0.5) * cell, origin + (float(j) + 0.5) * cell)
				var d: float = runs.sdf(q.x, q.y)
				if d < 0.0 or d > BAND_OUT:
					continue
				if runs.run_at(q) != ri:
					continue
				var s: = _line_s(L, q, cf) if closed else _run_s(ri, q) - Vector2(a0, 0.0)
				if closed:
					var len: float = span.y
					if s.x < len * 0.25 or s.x > len * 0.75:
						continue
				elif s.x < span.x - BAND_END or s.x > span.y + BAND_END:
					continue
				pts.append(q)
				var r: = Rect2(q - Vector2(cell, cell) * 0.5, Vector2(cell, cell))
				box = r if first else box.merge(r)
				first = false
	return [pts, box]



func _lattice_band(c: Vector2i, origin: float) -> Array:
	var runs = _runs()
	var pts: = PackedVector2Array()
	var w: Vector3 = tn.centre_of(c)
	var axis: int = tn.nets().axis_of(c)
	var ax: = Vector2(1.0, 0.0) if axis == 0 else Vector2(0.0, 1.0)
	var acr: = Vector2( - ax.y, ax.x)
	var half: = TrenchNet.CELL * 0.5
	var reach: = half + BAND_OUT + 0.5
	var cell: = TacticalMap.CELL
	var box: = Rect2()
	var first: = true
	var i0: = floori((w.x - reach - origin) / cell)
	var i1: = floori((w.x + reach - origin) / cell)
	var j0: = floori((w.z - reach - origin) / cell)
	var j1: = floori((w.z + reach - origin) / cell)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var q: = Vector2(origin + (float(i) + 0.5) * cell, origin + (float(j) + 0.5) * cell)
			var rel: = q - Vector2(w.x, w.z)
			if absf(rel.dot(ax)) > half or absf(rel.dot(acr)) < 0.5:
				continue
			var d: float = runs.sdf(q.x, q.y) if runs != null else 0.0
			if d < 0.0 or d > BAND_OUT:
				continue
			pts.append(q)
			var r: = Rect2(q - Vector2(cell, cell) * 0.5, Vector2(cell, cell))
			box = r if first else box.merge(r)
			first = false
	return [pts, box]



static func _is_lattice(c: Vector2i) -> bool:
	return c.x < 1000000 and c.x > -1000000





func note_change(c: Vector2i) -> Array:
	_blocks_dirty = true
	var out: Array = []
	if _is_lattice(c):
		var w: Vector3 = tn.centre_of(c)
		_renav.append(Rect2(w.x - 4.0, w.z - 4.0, 8.0, 8.0))
		return out
	var L = tn.line_of(c)
	if L == null:
		return out
	out = (L.data.get("ck", []) as Array).duplicate()



	if tn.netting.has(c) and c.y >= 0 and c.y < L.spans.size():
		var done: Dictionary = L.data.get("barred", {})
		if not done.has(c.y):
			done[c.y] = true
			L.data["barred"] = done
			_index_bar(L, c.y)
	if c.y >= 0 and c.y < L.spans.size():
		var lo: = Vector2(INF, INF)
		var hi: = Vector2( - INF, - INF)
		for q in L.piece(c.y):
			lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
			hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
		var ri: = int(L.meta.get("ri", -1))
		if lo.x < INF and ri >= 0:
			var g: = float(_run(ri).width) * 0.5 + BAND_OUT + 1.0
			if bool(L.meta.get("closed", false)):
				g = 4.5
			_renav.append(Rect2(lo, hi - lo).grow(g))
	return out


func renav_owed() -> bool:
	return not _renav.is_empty()









func note_opened(rects: Array) -> void :
	if not barrier_on or rects.is_empty() or tn.netting.is_empty():
		return
	var blocks: = nav_blocks()
	if blocks.is_empty():
		return
	var grow: = TacticalMap.SOLDIER_RADIUS + TacticalMap.CELL
	for r in rects:
		if not (r is Rect2):
			continue
		var g: = (r as Rect2).grow(grow)
		for e: Dictionary in blocks:
			if g.intersects(e.rect):
				_renav.append(g.grow(0.5))
				break







func pay_renav() -> void :
	if _renav.is_empty():
		return
	var r: Rect2 = _renav.pop_front()
	for j in range(_renav.size() - 1, -1, -1):
		if r.encloses(_renav[j]):
			_renav.remove_at(j)
	if not barrier_on:
		_renav.clear()
		return
	renavs += 1
	tn._announce_lines(r, [])



func pay_renav_all() -> void :
	while not _renav.is_empty():
		pay_renav()







func build_chunk(ck: Vector2i, builders: Dictionary, fac: Callable) -> void :
	var ids: Dictionary = _chunk_lines.get(ck, {})
	for id: int in ids:
		var L = tn.lines.get(id)
		if L == null or not L.data.has("spine"):
			continue
		var cks: Array = L.data.get("ck", [])
		var n: int = L.spans.size()
		var k: = 0
		while k < n:
			if not _drawn(L, k):
				k += 1
				continue
			var k1: = k
			while k1 + 1 < n and _drawn(L, k1 + 1):
				k1 += 1
			if k < cks.size() and cks[k] == ck:
				var f: int = fac.call(L.team)
				var b = builders.get(f)
				if b == null:
					b = CAMO.Build.new()
					builders[f] = b
				_build_group(L, k, k1, b, {})
			k = k1 + 1



func _drawn(L, k: int) -> bool:
	var key: = TrenchNet.line_key(L.id, k)
	return tn.netting.has(key) or tn.net_torn.has(key)




func _build_group(L, k0: int, k1: int, b, extra: Dictionary) -> void :
	var spine: PackedVector3Array = L.data.spine
	var sarc: PackedFloat32Array = L.data.sarc
	var hw: PackedFloat32Array = L.data.hw
	var secs: PackedFloat32Array = L.data.secs
	var s0: = secs[k0]
	var s1: = secs[k1 + 1]
	var sp: = PackedVector3Array()
	var sh: = PackedFloat32Array()
	var fr: = CAMO.Frame.new(spine, hw, sarc, Vector3.UP)
	var f0: Dictionary = fr.at(s0)
	sp.append(f0.p)
	sh.append(f0.hw)
	for i in spine.size():
		if sarc[i] > s0 + 0.05 and sarc[i] < s1 - 0.05:
			sp.append(spine[i])
			sh.append(hw[i])
	var f1: Dictionary = fr.at(s1)
	sp.append(f1.p)
	sh.append(f1.hw)
	var st: = PackedFloat32Array()
	var torn: = PackedByteArray()
	for k in range(k0, k1 + 2):
		st.append(secs[k] - s0)
	for k in range(k0, k1 + 1):
		torn.append(1 if tn.net_torn.has(TrenchNet.line_key(L.id, k)) else 0)


	var ac: = 0.0
	var acc: = PackedFloat32Array([0.0])
	for i in range(1, sp.size()):
		ac += sp[i].distance_to(sp[i - 1])
		acc.append(ac)
	var scale: = ac / maxf(s1 - s0, 0.01)
	for i in st.size():
		st[i] *= scale
	st[st.size() - 1] = ac
	var o: = {"front": float(L.data.get("front", 0.0)), "lift": CAMO.sides_up, 
		"sections": st, "torn": torn, 
		"drape_start": k0 == 0 or not _drawn(L, k0 - 1), 
		"drape_end": k1 == L.spans.size() - 1 or not _drawn(L, k1 + 1), 
		"seed": int(L.data.get("seed", 0)) + k0 * 131, 
		"peg_ok": _peg_ok, "ground": _ground}
	for key in extra:
		o[key] = extra[key]
	b.build(sp, sh, o)



func _peg_ok(p: Vector3) -> Vector3:
	var q: = _out_of_channels(p)
	return Vector3(q.x, p.y, q.z)



func _ground(q: Vector2) -> float:
	var runs = _runs()
	if runs == null:
		return 0.0
	return maxf(runs.bank_y(Vector3(q.x, 0.0, q.y)), 0.0)




func wip_sig() -> String:
	var s: = ""
	for c: Vector2i in tn.works:
		if not TrenchNet.is_line_key(c):
			continue
		var w: Dictionary = tn.works[c]
		if String((w.get("meta", {}) as Dictionary).get("job", "")) != TrenchNet.JOB_NET:
			continue
		s += "%d,%d,%d;" % [c.x, c.y, int(float(w.get("done", 0.0)) * 24.0)]
	return s




func build_wip(builders: Dictionary, fac: Callable) -> void :
	for c: Vector2i in tn.works:
		if not TrenchNet.is_line_key(c):
			continue
		var w: Dictionary = tn.works[c]
		if String((w.get("meta", {}) as Dictionary).get("job", "")) != TrenchNet.JOB_NET:
			continue
		var L = tn.line_of(c)
		if L == null or not L.data.has("spine") or c.y >= L.spans.size():
			continue
		var done: = clampf(float(w.get("done", 0.0)), 0.0, 1.0)
		var f: int = fac.call(int(w.get("team", L.team)))
		var b = builders.get(f)
		if b == null:
			b = CAMO.Build.new()
			builders[f] = b
		_build_group(L, c.y, c.y, b, {"poles_up": clampf(done * 2.2, 0.12, 1.0), 
			"reach": clampf((done - 0.45) / 0.55, 0.0, 1.0), 
			"extras": 0.0 if done < 0.9 else 1.0, "torn": PackedByteArray([0]), 
			"drape_start": true, "drape_end": true})






func cover_at(p: Vector3, torn_too: = false) -> Vector2i:
	var arr: Array = _hash.get(Vector2i(floori(p.x / HASH), floori(p.z / HASH)), [])
	for e: Array in arr:
		var L = tn.lines.get(int(e[0]))
		if L == null:
			continue
		var key: = TrenchNet.line_key(L.id, int(e[1]))
		if not tn.netting.has(key) and not (torn_too and tn.net_torn.has(key)):
			continue
		if not is_nan(cloth_y(key, p)):
			return key
	return TrenchNet.NONE




func cloth_y(key: Vector2i, p: Vector3) -> float:
	var L = tn.line_of(key)
	if L == null or not L.data.has("spine"):
		return NAN
	var k: = key.y
	var secs: PackedFloat32Array = L.data.secs
	if k < 0 or k + 1 >= secs.size():
		return NAN
	var spine: PackedVector3Array = L.data.spine
	var sarc: PackedFloat32Array = L.data.sarc
	var hws: PackedFloat32Array = L.data.hw
	var q: = Vector2(p.x, p.z)
	var s0: = secs[k]
	var s1: = secs[k + 1]
	var best: = INF
	var bs: = 0.0
	var blat: = 0.0
	var bhw: = 0.0
	var i0: = clampi(sarc.bsearch(s0) - 1, 0, spine.size() - 2)
	var i1: = clampi(sarc.bsearch(s1) + 1, 0, spine.size() - 1)
	for i in range(i0, i1):
		var a: = Vector2(spine[i].x, spine[i].z)
		var b: = Vector2(spine[i + 1].x, spine[i + 1].z)
		var ab: = b - a
		var l2: = ab.length_squared()
		if l2 < 1e-10:
			continue
		var t: = clampf((q - a).dot(ab) / l2, 0.0, 1.0)
		var c: = a + ab * t
		var d: = c.distance_squared_to(q)
		if d < best:
			best = d
			bs = sarc[i] + t * sqrt(l2)
			var dir: = ab / sqrt(l2)
			blat = (q - c).dot(Vector2( - dir.y, dir.x))
			bhw = lerpf(hws[i], hws[i + 1], t)
	if best == INF or bs < s0 - 0.02 or bs > s1 + 0.02:
		return NAN
	var o: = CAMO.trench_opts(float(L.data.get("front", 0.0)))
	if absf(blat) > bhw + CAMO.reach_out(blat, o):
		return NAN
	var tt: = clampf((bs - s0) / maxf(s1 - s0, 0.01), 0.0, 1.0)
	return CAMO.y_at(blat, bhw, tt, o)






func keys_near(at: Vector3, reach: float) -> Array:
	var out: Array = []
	if _hash.is_empty():
		return out
	var q: = Vector2(at.x, at.z)
	var seen: = {}
	for gz in range(floori((q.y - reach) / HASH), floori((q.y + reach) / HASH) + 1):
		for gx in range(floori((q.x - reach) / HASH), floori((q.x + reach) / HASH) + 1):
			for e: Array in _hash.get(Vector2i(gx, gz), []):
				var key: = TrenchNet.line_key(int(e[0]), int(e[1]))
				if seen.has(key):
					continue
				seen[key] = true
				if tn.netting.has(key) and cloth_dist(key, q) <= reach:
					out.append(key)
	return out






func cloth_dist(key: Vector2i, q: Vector2) -> float:
	if not is_nan(cloth_y(key, Vector3(q.x, 0.0, q.y))):
		return 0.0
	var L = tn.line_of(key)
	if L == null or not L.data.has("spine"):
		return INF
	var k: = key.y
	var secs: PackedFloat32Array = L.data.secs
	if k < 0 or k + 1 >= secs.size():
		return INF
	var fr: = CAMO.Frame.new(L.data.spine, L.data.hw, L.data.sarc, Vector3.UP)
	var o: = CAMO.trench_opts(float(L.data.get("front", 0.0)))
	var s0: = secs[k]
	var s1: = secs[k + 1]
	var n: = maxi(int(ceil((s1 - s0) / 0.5)), 1)
	var ds: = (s1 - s0) / float(n)
	var best: = INF
	for j in n:
		var f: Dictionary = fr.at(s0 + ds * (float(j) + 0.5))
		var p: Vector3 = f.p
		var rel: = q - Vector2(p.x, p.z)
		var u: = absf(rel.dot(Vector2((f.dir as Vector3).x, (f.dir as Vector3).z)))
		var v: = rel.dot(Vector2((f.side as Vector3).x, (f.side as Vector3).z))
		var edge: = float(f.hw) + CAMO.reach_out(v, o)
		best = minf(best, Vector2(maxf(u - ds * 0.5, 0.0), maxf(absf(v) - edge, 0.0)).length())
	return best



func bounds() -> Rect2:
	var out: = Rect2()
	var first: = true
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_NET or not L.data.has("spine"):
			continue
		var any: = false
		for k in L.spans.size():
			if _drawn(L, k):
				any = true
				break
		if not any:
			continue
		for q: Vector3 in (L.data.spine as PackedVector3Array):
			var r: = Rect2(q.x - 3.5, q.z - 3.5, 7.0, 7.0)
			out = r if first else out.merge(r)
			first = false
	return out




static func same_net(a: Vector2i, b: Vector2i) -> bool:
	return a.x == b.x and absi(a.y - b.y) <= 1








static func stage_trench(game, team: int, dist: float, length: = 30.0) -> int:
	var tr = game.trench if game != null else null
	if tr == null or tr.runs == null or game.arena == null or game.arena.spawns.is_empty():
		return 0
	var front: = TrenchBrush.enemy_front(game.arena, team)
	var diag: = front.rotated(PI * 0.25)
	var side: = Vector2( - front.y, front.x)
	var sp: Vector3 = game.arena.spawns[clampi(team, 0, game.arena.spawns.size() - 1)]
	var kind: = FrontWorks.Kind.FIRE
	var scale: = clampf(game.arena.half / 120.0, 0.2, 1.0)
	var n: = int(ceil(length * maxf(scale, 0.4)))
	for d: float in [dist, dist + 10.0, dist + 22.0, dist + 36.0, dist + 52.0]:
		for lat: float in [0.0, -16.0, 16.0, -32.0, 32.0, -48.0, 48.0]:
			var o: = Vector2(sp.x, sp.z) + (front * d + side * lat) * scale
			var raw: = PackedVector2Array()
			for i in n + 1:
				raw.append(o + diag * (float(i) - float(n) * 0.5))
			var made: = TrenchBrush.make(raw, FrontWorks.Style.ZIGZAG, front, tr.runs)
			if (made.line as PackedVector2Array).size() < 2:
				continue
			var flags: = TrenchBrush.check_line(made.dense, kind, tr, tr.runs, game.arena.half, 
				made.snap_a != Vector2.INF, made.snap_b != Vector2.INF)
			if not TrenchBrush.all_ok(flags):
				continue
			var id: int = tr.plan_stroke(made.line, kind, front, team)
			if id != 0:
				tr.dig_stroke_now(id, true)
				return id
	return 0




static func stroke_raw(st, f0: float, f1: float) -> PackedVector2Array:
	var total: float = st.arc[st.arc.size() - 1]
	var out: = PackedVector2Array()
	var n: = maxi(int(total * (f1 - f0) / 0.5), 4)
	for i in n + 1:
		var s: = total * lerpf(f0, f1, float(i) / float(n))
		out.append(TrenchBrush.point_at(st.line, st.arc, s, 0.3 * sin(float(i) * 0.7)))
	return out




static func draw_with(cmd, raw: PackedVector2Array) -> void :
	cmd.build_mode = true
	cmd.tool = CommandLayer.Tool.NETTING
	cmd._erasing = false
	cmd._dragging = true
	cmd._brush_raw = raw
	cmd._commit()
	cmd._dragging = false
	cmd.build_mode = false







func ghost_mesh(pieces: Array, team: int) -> ArrayMesh:
	var sig: = ""
	var want: Array = []
	for pc: Dictionary in pieces:
		var pl: Dictionary = pc.get("net", {})
		if pl.is_empty() or pl.has("cells") or int(pl.get("n", 0)) <= 0:
			continue
		sig += "%d:%.2f:%.2f;" % [int(pl.ri), float(pl.a), float(pl.b)]
		want.append(pl)
	if sig == _ghost_sig:
		return _ghost_mesh
	_ghost_sig = sig
	_ghost_mesh = null
	if want.is_empty():
		return null
	var b = CAMO.Build.new()
	for pl: Dictionary in want:
		var ri: = int(pl.ri)
		var closed: = bool(pl.get("closed", false))
		var spans: = PackedVector2Array()
		if closed:
			spans.append(Vector2(0.0, float(pl.b)))
		else:
			var secs: PackedVector2Array = _rc(ri)[2]
			for k: int in (pl.rk as PackedInt32Array):
				spans.append(Vector2(secs[k].x - float(pl.a), secs[k].y - float(pl.a)))
		var geo: = _geometry(ri, float(pl.a), float(pl.b), closed, spans, team)
		var GL: = GhostLine.new()
		GL.data = geo
		GL.spans = spans
		_build_ghost(GL, b)
	_ghost_mesh = b.commit()
	return _ghost_mesh



class GhostLine extends RefCounted:
	var data: = {}
	var spans: = PackedVector2Array()


func _build_ghost(G, b) -> void :
	var spine: PackedVector3Array = G.data.spine
	var secs: PackedFloat32Array = G.data.secs
	if spine.size() < 2 or secs.size() < 2:
		return
	var sarc: PackedFloat32Array = G.data.sarc
	var hw: PackedFloat32Array = G.data.hw
	var fr: = CAMO.Frame.new(spine, hw, sarc, Vector3.UP)
	var s0: = secs[0]
	var s1: = secs[secs.size() - 1]
	var sp: = PackedVector3Array()
	var sh: = PackedFloat32Array()
	var f0: Dictionary = fr.at(s0)
	sp.append(f0.p)
	sh.append(f0.hw)
	for i in spine.size():
		if sarc[i] > s0 + 0.05 and sarc[i] < s1 - 0.05:
			sp.append(spine[i])
			sh.append(hw[i])
	var f1: Dictionary = fr.at(s1)
	sp.append(f1.p)
	sh.append(f1.hw)
	var ac: = 0.0
	for i in range(1, sp.size()):
		ac += sp[i].distance_to(sp[i - 1])
	var scale: = ac / maxf(s1 - s0, 0.01)
	var st: = PackedFloat32Array()
	for k in secs.size():
		st.append((secs[k] - s0) * scale)
	st[st.size() - 1] = ac
	b.build(sp, sh, {"front": float(G.data.get("front", 0.0)), "lift": CAMO.sides_up, "sections": st, 
		"seed": int(G.data.get("seed", 0)), "extras": 0.0, "peg_ok": _peg_ok, 
		"ground": _ground})
