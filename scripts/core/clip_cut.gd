class_name ClipCut
extends RefCounted





























const LAY: = 2

const HOLE_S: = 10

const LOOK: = 32

const STEP_US: = 2000

const WINDOW: = 4096


const COPY: = 262144

enum Phase{INDEX, CHOOSE, TABLES, HEAD, COPY, DONE}




class Track extends RefCounted:
	var kind: = ""
	var ts: = 1
	var trak: = PackedByteArray()

	var edit: = 0
	var d_dur: = 0
	var d_size: = 0
	var d_flags: = 0
	var w: = 0
	var h: = 0

	var src: = PackedInt32Array()
	var at: = PackedInt64Array()
	var size: = PackedInt32Array()
	var dts: = PackedInt64Array()
	var dur: = PackedInt64Array()
	var flags: = PackedInt64Array()
	var cto: = PackedInt32Array()
	var span: = PackedInt64Array()
	var upto: = PackedInt64Array()
	var any_cto: = false
	var neg_cto: = false
	var clock_end: = 0

	var first: = 0
	var last: = 0

	var tables_on: = false
	var ti: = 0
	var stts: = StreamPeerBuffer.new()
	var stts_n: = 0
	var run_n: = 0
	var run_v: = 0
	var ctts: = StreamPeerBuffer.new()
	var ctts_n: = 0
	var crun_n: = 0
	var crun_v: = 0
	var stss: = StreamPeerBuffer.new()
	var stss_n: = 0
	var stsz: = StreamPeerBuffer.new()
	var same_size: = true

	var b_key: = PackedInt64Array()
	var b_from: = PackedInt32Array()
	var b_to: = PackedInt32Array()
	var b_bytes: = PackedInt64Array()
	var media_len: = 0

	func count() -> int:
		return at.size()




static func run(dir: String, first: int, last: int, out: String, from_us: = -1, to_us: = -1, max_bytes: = 0, width: = -1) -> Dictionary:
	var job: = begin(dir, first, last, out, from_us, to_us, max_bytes, width)
	while not bool(job["done"]):
		step(job, 1000000000)
	return job







static func begin(dir: String, first: int, last: int, out: String, from_us: = -1, to_us: = -1, max_bytes: = 0, width: = -1) -> Dictionary:
	var job: = {"done": true, "ok": false, "error": "", "seconds": 0.0, "bytes": 0, "frames": 0, "width": 0, "height": 0, 
		"from_us": -1, "to_us": -1, "passed": 0, "out": out, "phase": Phase.INDEX, "want_from": from_us, "want_to": to_us, 
		"max_bytes": max_bytes, "sources": [], "si": 0, "f": null, "pos": 0, "flen": 0, "buf": PackedByteArray(), "buf_at": 0, 
		"got": 0, "v": null, "a": null, "mvhd": PackedByteArray(), "order": [], "oi": 0, "ok_from": 0, "file": null, 
		"files": {}, "data": 0, "head": 0, "steps": 0}
	var vi: = FileAccess.get_file_as_bytes(dir.path_join("init-stream0.m4s"))
	var mvhd: = _mvhd_of(vi)
	var v: = _track_of(vi)
	if v == null or mvhd.is_empty():
		job["error"] = "Steam's recording has no picture header."
		return job
	var a: Track = null
	var ai: = FileAccess.get_file_as_bytes(dir.path_join("init-stream1.m4s"))
	if not ai.is_empty():
		a = _track_of(ai)
	var sources: Array = []
	for n in range(first, last + 1):
		var vp: = dir.path_join(SteamFootage.piece_name(0, n, width)) if width >= 0 else SteamFootage._piece(dir, 0, n)
		if FileAccess.file_exists(vp):
			sources.append([vp, 0])
		if a != null:
			var ap: = dir.path_join(SteamFootage.piece_name(1, n, width)) if width >= 0 else SteamFootage._piece(dir, 1, n)
			if FileAccess.file_exists(ap):
				sources.append([ap, 1])
	if sources.is_empty():
		job["error"] = "Steam had nothing recorded there."
		return job
	job["v"] = v
	job["a"] = a
	job["mvhd"] = mvhd
	job["sources"] = sources
	job["done"] = false
	return job



static func step(job: Dictionary, budget_us: = STEP_US) -> void :
	if bool(job["done"]):
		return
	var until: = Time.get_ticks_usec() + budget_us
	job["steps"] = int(job["steps"]) + 1
	while not bool(job["done"]):
		var why: = ""
		match int(job["phase"]):
			Phase.INDEX:
				why = _index(job, until)
			Phase.CHOOSE:
				why = _choose(job)
			Phase.TABLES:
				_tables(job, until)
			Phase.HEAD:
				why = _head(job)
			Phase.COPY:
				why = _copy(job, until)
		if why != "":
			_fail(job, why)
			return
		if Time.get_ticks_usec() >= until:
			return


static func _fail(job: Dictionary, why: String) -> void :
	for f: FileAccess in (job["files"] as Dictionary).values():
		f.close()
	(job["files"] as Dictionary).clear()
	if job["f"] != null:
		(job["f"] as FileAccess).close()
		job["f"] = null
	if job["file"] != null:
		(job["file"] as FileAccess).close()
		job["file"] = null
		DirAccess.remove_absolute(ProjectSettings.globalize_path(String(job["out"])))
	job["error"] = why
	job["ok"] = false
	job["done"] = true
	job["phase"] = Phase.DONE




static func _mvhd_of(b: PackedByteArray) -> PackedByteArray:
	var moov: = _kid(b, 0, b.size(), "moov")
	if moov.is_empty():
		return PackedByteArray()
	var mv: = _kid(b, moov[0] + moov[2], moov[0] + moov[1], "mvhd")
	return b.slice(mv[0], mv[0] + mv[1]) if not mv.is_empty() else PackedByteArray()



static func _track_of(b: PackedByteArray) -> Track:
	var moov: = _kid(b, 0, b.size(), "moov")
	if moov.is_empty():
		return null
	var a: int = moov[0] + moov[2]
	var z: int = moov[0] + moov[1]
	var tr: = _kid(b, a, z, "trak")
	if tr.is_empty():
		return null
	var ta: int = tr[0] + tr[2]
	var tz: int = tr[0] + tr[1]
	var tk: = _kid(b, ta, tz, "tkhd")
	var md: = _kid(b, ta, tz, "mdia")
	if tk.is_empty() or md.is_empty():
		return null
	var mh: = _kid(b, md[0] + md[2], md[0] + md[1], "mdhd")
	var hd: = _kid(b, md[0] + md[2], md[0] + md[1], "hdlr")
	if mh.is_empty() or hd.is_empty():
		return null
	var t: = Track.new()
	t.ts = _u32(b, mh[0] + (28 if b[mh[0] + 8] == 1 else 20))
	if t.ts <= 0:
		return null
	t.kind = b.slice(hd[0] + 16, hd[0] + 20).get_string_from_ascii()
	t.trak = b.slice(tr[0], tr[0] + tr[1])
	t.w = _u32(b, tk[0] + tk[1] - 8) >> 16
	t.h = _u32(b, tk[0] + tk[1] - 4) >> 16
	var id: = _u32(b, tk[0] + 12 + (16 if b[tk[0] + 8] == 1 else 8))

	var ed: = _kid(b, ta, tz, "edts")
	if not ed.is_empty():
		var el: = _kid(b, ed[0] + ed[2], ed[0] + ed[1], "elst")
		if not el.is_empty():
			var ev: = b[el[0] + 8]
			var p: int = el[0] + 16
			for k in _u32(b, el[0] + 12):
				var mt: = 0
				if ev == 1:
					mt = _s64(b, p + 8)
					p += 20
				else:
					mt = _s32(b, p + 4)
					p += 12
				if mt >= 0:
					t.edit = mt
					break

	var ex: = _kid(b, a, z, "mvex")
	if not ex.is_empty():
		var at: int = ex[0] + ex[2]
		while true:
			var tx: = _kid(b, at, ex[0] + ex[1], "trex")
			if tx.is_empty():
				break
			var q: int = tx[0] + tx[2]
			if _u32(b, q + 4) == id:
				t.d_dur = _u32(b, q + 12)
				t.d_size = _u32(b, q + 16)
				t.d_flags = _u32(b, q + 20)
				break
			at = tx[0] + tx[1]
	return t






static func _hold(job: Dictionary, p: int, n: int) -> bool:
	var buf: PackedByteArray = job["buf"]
	var at: int = job["buf_at"]
	if p >= at and p + n <= at + buf.size():
		return true
	var flen: int = job["flen"]
	if p + n > flen:
		return false
	var f: FileAccess = job["f"]
	f.seek(p)
	buf = f.get_buffer(mini(maxi(n, WINDOW), flen - p))
	job["buf"] = buf
	job["buf_at"] = p
	return buf.size() >= n


static func _index(job: Dictionary, until: int) -> String:
	var sources: Array = job["sources"]
	var v: Track = job["v"]
	var a: Track = job["a"]
	while true:
		var si: int = job["si"]
		if si >= sources.size():
			job["phase"] = Phase.CHOOSE
			return ""
		var item: Array = sources[si]
		var tr: Track = v if int(item[1]) == 0 else a
		if job["f"] == null:
			var f: = FileAccess.open(String(item[0]), FileAccess.READ)
			if f == null:

				job["passed"] = int(job["passed"]) + 1
				job["si"] = si + 1
				continue
			job["f"] = f
			job["flen"] = f.get_length()
			job["pos"] = 0
			job["buf"] = PackedByteArray()
			job["buf_at"] = 0
			job["got"] = tr.count()
		var flen: int = job["flen"]
		var pos: int = job["pos"]
		var ended: = false
		while not ended:
			if not _hold(job, pos, 8):
				ended = true
				break
			var buf: PackedByteArray = job["buf"]
			var o: int = pos - int(job["buf_at"])
			var size: = _u32(buf, o)
			var hdr: = 8
			if size == 1:
				if not _hold(job, pos, 16):
					ended = true
					break
				buf = job["buf"]
				o = pos - int(job["buf_at"])
				size = _u64(buf, o + 8)
				hdr = 16
			elif size == 0:
				size = flen - pos
			if size < hdr or pos + size > flen:
				ended = true
				break
			if buf[o + 4] == 109 and buf[o + 5] == 111 and buf[o + 6] == 111 and buf[o + 7] == 102:


				if not _hold(job, pos, size + 8):
					ended = true
					break
				buf = job["buf"]
				o = pos - int(job["buf_at"])
				var m: int = o + size
				if not (buf[m + 4] == 109 and buf[m + 5] == 100 and buf[m + 6] == 97 and buf[m + 7] == 116):
					ended = true
					break
				var msize: = _u32(buf, m)
				var mhdr: = 8
				if msize == 1:
					if not _hold(job, pos, size + 16):
						ended = true
						break
					buf = job["buf"]
					o = pos - int(job["buf_at"])
					m = o + size
					msize = _u64(buf, m + 8)
					mhdr = 16
				elif msize == 0:
					msize = flen - (pos + size)
				if msize < mhdr or pos + size + msize > flen:
					ended = true
					break
				var why: = _block(buf, o, hdr, size, pos, pos + size + mhdr, pos + size + msize, tr, si)
				if why != "":
					return why
				pos += size + msize
			else:
				pos += size
			job["pos"] = pos
			if Time.get_ticks_usec() >= until:
				return ""

		(job["f"] as FileAccess).close()
		job["f"] = null
		if tr.count() == int(job["got"]):
			job["passed"] = int(job["passed"]) + 1
		job["si"] = si + 1
		if Time.get_ticks_usec() >= until:
			return ""
	return ""





static func _block(b: PackedByteArray, o: int, hdr: int, size: int, moof_at: int, data_at: int, data_end: int, tr: Track, src: int) -> String:
	var prev_end: = data_at
	var first_traf: = true
	var i: = o + hdr
	var end: = o + size
	while i + 8 <= end:
		var ts: = _u32(b, i)
		if ts < 8 or i + ts > end:
			break
		if not (b[i + 4] == 116 and b[i + 5] == 114 and b[i + 6] == 97 and b[i + 7] == 102):
			i += ts
			continue
		var ta: = i + 8
		var tz: = i + ts
		var th: = _kid(b, ta, tz, "tfhd")
		if th.is_empty():
			return "A piece of Steam's recording is not built as expected."
		var p: int = th[0] + th[2]
		var fl: = _u32(b, p) & 16777215
		p += 8
		if fl & 1 != 0:

			return "Steam's recording is laid out in a way this cannot join yet."
		if fl & 2 != 0:
			p += 4
		var d_dur: = tr.d_dur
		var d_size: = tr.d_size
		var d_flags: = tr.d_flags
		if fl & 8 != 0:
			d_dur = _u32(b, p)
			p += 4
		if fl & 16 != 0:
			d_size = _u32(b, p)
			p += 4
		if fl & 32 != 0:
			d_flags = _u32(b, p)
			p += 4
		var base: = moof_at if (first_traf or (fl & 131072 != 0)) else prev_end
		first_traf = false
		var dts: = tr.clock_end
		var td: = _kid(b, ta, tz, "tfdt")
		if not td.is_empty():
			dts = _u64(b, td[0] + 12) if b[td[0] + 8] == 1 else _u32(b, td[0] + 12)
		var first_run: = true
		var j: = ta
		while j + 8 <= tz:
			var rs: = _u32(b, j)
			if rs < 8 or j + rs > tz:
				break
			if not (b[j + 4] == 116 and b[j + 5] == 114 and b[j + 6] == 117 and b[j + 7] == 110):
				j += rs
				continue
			var q: = j + 8
			var rv: = b[q]
			var rf: = _u32(b, q) & 16777215
			var count: = _u32(b, q + 4)
			q += 8
			var where: = 0
			if rf & 1 != 0:
				where = base + _s32(b, q)
				q += 4
			else:
				where = data_at if first_run else prev_end
			first_run = false
			var first_flags: = -1
			if rf & 4 != 0:
				first_flags = _u32(b, q)
				q += 4
			for k in count:
				var dur: = d_dur
				var sz: = d_size
				var flg: = d_flags
				var cto: = 0
				if rf & 256 != 0:
					dur = _u32(b, q)
					q += 4
				if rf & 512 != 0:
					sz = _u32(b, q)
					q += 4
				if rf & 1024 != 0:
					flg = _u32(b, q)
					q += 4
				elif k == 0 and first_flags >= 0:
					flg = first_flags
				if rf & 2048 != 0:
					cto = _s32(b, q) if rv == 1 else _u32(b, q)
					q += 4
				if where + sz > data_end:
					return "A piece of Steam's recording is not built as expected."
				var n: = tr.at.size()
				if n > 0:

					var gap: int = dts - tr.dts[n - 1]
					tr.span[n - 1] = gap if (gap > 0 and gap <= HOLE_S * tr.ts) else maxi(1, tr.dur[n - 1])
				tr.src.append(src)
				tr.at.append(where)
				tr.size.append(sz)
				tr.dts.append(dts)
				tr.dur.append(dur)
				tr.flags.append(flg)
				tr.cto.append(cto)
				tr.span.append(maxi(1, dur))
				tr.upto.append((tr.upto[n - 1] if n > 0 else 0) + sz)
				if cto != 0:
					tr.any_cto = true
					if cto < 0:
						tr.neg_cto = true
				where += sz
				dts += dur
			prev_end = where
			j += rs
		tr.clock_end = dts
		i += ts
	return ""




static func _is_key(flags: int) -> bool:
	return flags & 65536 == 0




static func _first_at_least(d: PackedInt64Array, lo: int, x: int) -> int:
	var hi: = d.size()
	while lo < hi:
		var mid: = (lo + hi) >> 1
		if d[mid] < x:
			lo = mid + 1
		else:
			hi = mid
	return lo


static func _choose(job: Dictionary) -> String:
	var v: Track = job["v"]
	var a: Track = job["a"]
	var n: = v.count()
	if n == 0:
		return "Steam had nothing recorded there."
	var want_from: int = job["want_from"]
	var want_to: int = job["want_to"]
	var max_bytes: int = job["max_bytes"]
	var start: = 0
	if want_from >= 0:
		start = _first_at_least(v.dts, 0, _fdiv(want_from * v.ts, 1000000))
	while start < n and not _is_key(v.flags[start]):
		start += 1
	if start >= n:
		return "Steam had nothing recorded there."
	var end: = n
	if want_to >= 0:

		var hi: = _fdiv(want_to * v.ts, 1000000)
		var lo: = start
		var top: = n
		while lo < top:
			var mid: = (lo + top) >> 1
			if v.dts[mid] + v.span[mid] <= hi:
				lo = mid + 1
			else:
				top = mid
		end = lo
	if max_bytes > 0:


		var room: = max_bytes - max_bytes / 50
		var before: int = v.upto[start - 1] if start > 0 else 0
		var lo2: = start
		var top2: = end
		while lo2 < top2:
			var mid2: = (lo2 + top2) >> 1
			if v.upto[mid2] - before <= room:
				lo2 = mid2 + 1
			else:
				top2 = mid2
		end = lo2


	while end > start and end < n:
		var soonest: int = v.dts[end] + v.cto[end]
		for k in range(end + 1, mini(n, end + LOOK)):
			soonest = mini(soonest, v.dts[k] + v.cto[k])
		var cut: = -1
		for k in range(start, end):
			if v.dts[k] + v.cto[k] >= soonest:
				cut = k
				break
		if cut < 0:
			break
		end = cut
	if end <= start:
		return "Steam had nothing whole recorded there."
	v.first = start
	v.last = end
	var shown0: int = v.dts[start] + v.cto[start]
	var shown1: = 0
	for k in range(maxi(start, end - LOOK), end):
		shown1 = maxi(shown1, v.dts[k] + v.cto[k] + v.span[k])
	var lead: = 0
	if a != null and a.count() > 0:


		var t0: = _fdiv((shown0 - v.edit) * a.ts, v.ts)
		var t1: = - _fdiv( - (shown1 - v.edit) * a.ts, v.ts)
		var m: = a.count()
		var a0: = _first_at_least(a.dts, 0, t0 + a.edit + 1) - 1
		if a0 < 0:
			a0 = 0
		var a1: = maxi(a0, _first_at_least(a.dts, a0, t1 + a.edit))
		a.first = a0
		a.last = mini(a1, m)
		lead = (t0 - (a.dts[a0] - a.edit)) if a.last > a.first else 0
	job["lead"] = lead
	job["shown0"] = shown0
	job["shown1"] = shown1
	job["phase"] = Phase.TABLES
	return ""




static func _tables(job: Dictionary, until: int) -> void :
	var v: Track = job["v"]
	var a: Track = job["a"]
	if not _table_of(v, true, until):
		return
	if a != null and a.last > a.first and not _table_of(a, false, until):
		return
	job["phase"] = Phase.HEAD




static func _table_of(t: Track, picture: bool, until: int) -> bool:
	if not t.tables_on:
		t.tables_on = true
		t.ti = t.first
		for sp: StreamPeerBuffer in [t.stts, t.ctts, t.stss, t.stsz]:
			sp.big_endian = true
	var i: = t.ti
	var last: = t.last
	var first: = t.first
	var base: int = t.dts[first]
	var with_cto: = t.any_cto
	while i < last:
		var stop: = mini(last, i + 256)
		while i < stop:
			var span: int = t.span[i]
			if t.run_n > 0 and span == t.run_v:
				t.run_n += 1
			else:
				if t.run_n > 0:
					t.stts.put_u32(t.run_n)
					t.stts.put_u32(t.run_v)
					t.stts_n += 1
				t.run_n = 1
				t.run_v = span
			t.media_len += span
			if with_cto:
				var c: int = t.cto[i]
				if t.crun_n > 0 and c == t.crun_v:
					t.crun_n += 1
				else:
					if t.crun_n > 0:
						t.ctts.put_u32(t.crun_n)
						t.ctts.put_32(t.crun_v)
						t.ctts_n += 1
					t.crun_n = 1
					t.crun_v = c
			if picture and t.flags[i] & 65536 == 0:
				t.stss.put_u32(i - first + 1)
				t.stss_n += 1
			var sz: int = t.size[i]
			if sz != t.size[first]:
				t.same_size = false
			t.stsz.put_u32(sz)
			var key: int = ((t.dts[i] - base) * LAY) / t.ts
			var nb: = t.b_key.size()
			if nb > 0 and t.b_key[nb - 1] == key:
				t.b_to[nb - 1] = i + 1
				t.b_bytes[nb - 1] += sz
			else:
				t.b_key.append(key)
				t.b_from.append(i)
				t.b_to.append(i + 1)
				t.b_bytes.append(sz)
			i += 1
		t.ti = i
		if i < last and Time.get_ticks_usec() >= until:
			return false
	if t.run_n > 0:
		t.stts.put_u32(t.run_n)
		t.stts.put_u32(t.run_v)
		t.stts_n += 1
		t.run_n = 0
	if t.crun_n > 0:
		t.ctts.put_u32(t.crun_n)
		t.ctts.put_32(t.crun_v)
		t.ctts_n += 1
		t.crun_n = 0
	return true




static func _ms(units: int, ts: int, movie_ts: int) -> int:
	return (units * movie_ts + ts / 2) / ts


static func _head(job: Dictionary) -> String:
	var v: Track = job["v"]
	var a: Track = job["a"]
	var mvhd: PackedByteArray = job["mvhd"]
	var sound: = a != null and a.last > a.first
	var movie_ts: = _u32(mvhd, 28 if mvhd[8] == 1 else 20)
	if movie_ts <= 0:
		return "Steam's recording has no clock."
	var lead: int = job["lead"]
	var shown0: int = job["shown0"]
	var shown1: int = job["shown1"]

	var order: Array = []
	var i: = 0
	var j: = 0
	var nv: = v.b_key.size()
	var na: = a.b_key.size() if sound else 0
	while i < nv or j < na:
		if j < na and (i >= nv or a.b_key[j] <= v.b_key[i]):
			order.append(Vector2i(1, j))
			j += 1
		else:
			order.append(Vector2i(0, i))
			i += 1
	var v_bytes: int = v.upto[v.last - 1] - (v.upto[v.first - 1] if v.first > 0 else 0)
	var a_bytes: int = (a.upto[a.last - 1] - (a.upto[a.first - 1] if a.first > 0 else 0)) if sound else 0
	var data: = v_bytes + a_bytes
	var v_len: = _ms(shown1 - shown0, v.ts, movie_ts)
	var v_edits: Array = [Vector2i(v_len, v.cto[v.first])]
	var a_edits: Array = []
	var a_len: = 0
	if sound:
		if lead >= 0:
			a_len = mini(v_len, _ms(a.media_len - lead, a.ts, movie_ts))
			a_edits = [Vector2i(a_len, lead)]
		else:

			var wait: = _ms( - lead, a.ts, movie_ts)
			var run_ms: = maxi(0, mini(v_len - wait, _ms(a.media_len, a.ts, movie_ts)))
			a_edits = [Vector2i(wait, -1), Vector2i(run_ms, 0)]
			a_len = wait + run_ms
	var movie_len: = maxi(v_len, a_len)
	var ftyp: = "isom".to_ascii_buffer()
	ftyp.append_array(PackedByteArray([0, 0, 2, 0]))
	ftyp.append_array("isomiso2mp41".to_ascii_buffer())
	ftyp = _box("ftyp", ftyp)

	var v_places: = PackedInt64Array()
	v_places.resize(nv)
	var a_places: = PackedInt64Array()
	a_places.resize(na)
	var wide: = false
	var moov: = _moov(mvhd, v, a if sound else null, movie_len, v_len, a_len, v_edits, a_edits, v_places, a_places, wide)
	if ftyp.size() + moov.size() + 16 + data > 4294967280:
		wide = true
		moov = _moov(mvhd, v, a if sound else null, movie_len, v_len, a_len, v_edits, a_edits, v_places, a_places, wide)
	var big: = 8 + data > 4294967295
	var at: = ftyp.size() + moov.size() + (16 if big else 8)
	job["head"] = at
	for item: Vector2i in order:
		if item.x == 0:
			v_places[item.y] = at
			at += v.b_bytes[item.y]
		else:
			a_places[item.y] = at
			at += a.b_bytes[item.y]
	moov = _moov(mvhd, v, a if sound else null, movie_len, v_len, a_len, v_edits, a_edits, v_places, a_places, wide)
	var f: = FileAccess.open(String(job["out"]), FileAccess.WRITE)
	if f == null:
		return "The clip could not be written."
	f.store_buffer(ftyp)
	f.store_buffer(moov)
	var mdat: = StreamPeerBuffer.new()
	mdat.big_endian = true
	if big:
		mdat.put_u32(1)
		mdat.put_data("mdat".to_ascii_buffer())
		mdat.put_u64(16 + data)
	else:
		mdat.put_u32(8 + data)
		mdat.put_data("mdat".to_ascii_buffer())
	f.store_buffer(mdat.data_array)
	job["file"] = f
	job["order"] = order
	job["oi"] = 0
	job["ok_from"] = -1
	job["data"] = data
	job["seconds"] = float(shown1 - shown0) / float(v.ts)
	job["frames"] = v.last - v.first
	job["width"] = v.w
	job["height"] = v.h
	job["from_us"] = _fdiv(v.dts[v.first] * 1000000, v.ts)
	job["to_us"] = _fdiv((v.dts[v.last - 1] + v.span[v.last - 1]) * 1000000, v.ts)
	job["phase"] = Phase.COPY
	return ""


static func _moov(mvhd: PackedByteArray, v: Track, a: Track, movie_len: int, v_len: int, a_len: int, v_edits: Array, a_edits: Array, 
		v_places: PackedInt64Array, a_places: PackedInt64Array, wide: bool) -> PackedByteArray:
	var head: = mvhd.duplicate()
	_set_times(head, 0, movie_len, -1)
	_put32(head, head.size() - 4, 3 if a != null else 2)
	var moov: = head
	moov.append_array(_trak(v, 1, v_len, v_edits, _stbl(v, true, v_places, wide)))
	if a != null:
		moov.append_array(_trak(a, 2, a_len, a_edits, _stbl(a, false, a_places, wide)))
	return _box("moov", moov)



static func _stbl(t: Track, picture: bool, places: PackedInt64Array, wide: bool) -> PackedByteArray:
	var old: = _old_stbl(t)
	var out: = PackedByteArray()
	var sd: = _kid(old, 8, old.size(), "stsd")
	if not sd.is_empty():
		out.append_array(_retag(old.slice(sd[0], sd[0] + sd[1])))
	out.append_array(_table("stts", 0, t.stts_n, t.stts.data_array))
	if t.any_cto:
		out.append_array(_table("ctts", 1 if t.neg_cto else 0, t.ctts_n, t.ctts.data_array))
	var kept: = t.last - t.first
	if picture and t.stss_n != kept:
		out.append_array(_table("stss", 0, t.stss_n, t.stss.data_array))

	var sc: = StreamPeerBuffer.new()
	sc.big_endian = true
	var runs: = 0
	var was: = -1
	for k in t.b_key.size():
		var each: int = t.b_to[k] - t.b_from[k]
		if each != was:
			sc.put_u32(k + 1)
			sc.put_u32(each)
			sc.put_u32(1)
			runs += 1
			was = each
	out.append_array(_table("stsc", 0, runs, sc.data_array))
	var sz: = StreamPeerBuffer.new()
	sz.big_endian = true
	if kept > 0 and t.same_size:
		sz.put_u32(0)
		sz.put_u32(t.size[t.first])
		sz.put_u32(kept)
	else:
		sz.put_u32(0)
		sz.put_u32(0)
		sz.put_u32(kept)
		sz.put_data(t.stsz.data_array)
	out.append_array(_box("stsz", sz.data_array))
	var co: = StreamPeerBuffer.new()
	co.big_endian = true
	for x in places:
		if wide:
			co.put_u64(x)
		else:
			co.put_u32(x)
	out.append_array(_table("co64" if wide else "stco", 0, places.size(), co.data_array))
	return _box("stbl", out)



static func _table(kind: String, version: int, rows: int, body: PackedByteArray) -> PackedByteArray:
	var p: = PackedByteArray()
	p.resize(8)
	_put32(p, 0, version << 24)
	_put32(p, 4, rows)
	p.append_array(body)
	return _box(kind, p)


static func _old_stbl(t: Track) -> PackedByteArray:
	var old: = t.trak
	var md: = _kid(old, 8, old.size(), "mdia")
	if md.is_empty():
		return PackedByteArray()
	var mi: = _kid(old, md[0] + md[2], md[0] + md[1], "minf")
	if mi.is_empty():
		return PackedByteArray()
	var sb: = _kid(old, mi[0] + mi[2], mi[0] + mi[1], "stbl")
	return old.slice(sb[0], sb[0] + sb[1]) if not sb.is_empty() else PackedByteArray()





static func _retag(stsd: PackedByteArray) -> PackedByteArray:
	if stsd.size() < 24 or stsd.slice(20, 24).get_string_from_ascii() != "hev1":
		return stsd
	var entry: = 16
	var size: = _u32(stsd, entry)
	var c: = _kid(stsd, entry + 86, entry + size, "hvcC")
	if c.is_empty() or int(c[1]) < 8 + 23:
		return stsd
	var end: int = c[0] + c[1]
	var p: int = c[0] + 8
	var arrays: = stsd[p + 22]
	var q: = p + 23
	var marks: = PackedInt32Array()
	var seen: = {}
	for k in arrays:
		if q + 3 > end:
			return stsd
		marks.append(q)
		var kind: = stsd[q] & 63
		var count: = _u16(stsd, q + 1)
		q += 3
		for n in count:
			if q + 2 > end:
				return stsd
			q += 2 + _u16(stsd, q)
		if count > 0:
			seen[kind] = true
	if not (seen.has(32) and seen.has(33) and seen.has(34)):
		return stsd
	var out: = stsd.duplicate()
	out[20] = 104
	out[21] = 118
	out[22] = 99
	out[23] = 49
	for m in marks:
		out[m] = out[m] | 128
	return out




static func _set_times(b: PackedByteArray, at: int, length: int, new_id: int) -> void :
	var ver: = b[at + 8]
	var p: = at + 12 + (16 if ver == 1 else 8)
	if b[at + 4] == 116 and b[at + 5] == 107:
		if new_id >= 0:
			_put32(b, p, new_id)
		p += 8
	else:
		p += 4
	if ver == 1:
		_put64(b, p, length)
	else:
		_put32(b, p, mini(length, 4294967295))




static func _trak(t: Track, new_id: int, movie_len: int, edits: Array, stbl: PackedByteArray) -> PackedByteArray:
	var old: = t.trak
	var out: = PackedByteArray()
	for x: Array in _kids(old, 8, old.size()):
		var kind: = String(x[0])
		var at: int = x[1]
		var size: int = x[2]
		var hdr: int = x[3]
		if kind == "tkhd":
			var b: = old.slice(at, at + size)
			_set_times(b, 0, movie_len, new_id)
			out.append_array(b)

			var el: = StreamPeerBuffer.new()
			el.big_endian = true
			el.put_u32(0)
			el.put_u32(edits.size())
			for e: Vector2i in edits:
				el.put_u32(e.x)
				el.put_32(e.y)
				el.put_u32(65536)
			out.append_array(_box("edts", _box("elst", el.data_array)))
		elif kind == "edts":
			continue
		elif kind == "mdia":
			var mdia: = PackedByteArray()
			for y: Array in _kids(old, at + hdr, at + size):
				var k2: = String(y[0])
				var a2: int = y[1]
				var s2: int = y[2]
				if k2 == "mdhd":
					var mb: = old.slice(a2, a2 + s2)
					_set_times(mb, 0, t.media_len, -1)
					mdia.append_array(mb)
				elif k2 == "minf":
					var minf: = PackedByteArray()
					for z: Array in _kids(old, a2 + int(y[3]), a2 + s2):
						if String(z[0]) == "stbl":
							minf.append_array(stbl)
						else:
							minf.append_array(old.slice(int(z[1]), int(z[1]) + int(z[2])))
					mdia.append_array(_box("minf", minf))
				else:
					mdia.append_array(old.slice(a2, a2 + s2))
			out.append_array(_box("mdia", mdia))
		else:
			out.append_array(old.slice(at, at + size))
	return _box("trak", out)




static func _copy(job: Dictionary, until: int) -> String:
	var v: Track = job["v"]
	var a: Track = job["a"]
	var order: Array = job["order"]
	var sources: Array = job["sources"]
	var files: Dictionary = job["files"]
	var out: FileAccess = job["file"]
	while true:
		var oi: int = job["oi"]
		if oi >= order.size():
			break
		var item: Vector2i = order[oi]
		var t: Track = v if item.x == 0 else a
		var y: int = t.b_to[item.y]

		var k: int = int(job["ok_from"]) if int(job["ok_from"]) >= 0 else t.b_from[item.y]
		while k < y:



			var s: int = t.src[k]
			var z: = k + 1
			while z < y and t.src[z] == s and t.at[z] + t.size[z] - t.at[k] <= COPY:
				z += 1
			var f: FileAccess = files.get(s)
			if f == null:
				f = FileAccess.open(String(sources[s][0]), FileAccess.READ)
				if f == null:
					return "A piece of Steam's recording went while the clip was being saved."

				for old: int in files.keys():
					if int(sources[old][1]) == int(sources[s][1]):
						(files[old] as FileAccess).close()
						files.erase(old)
				files[s] = f
			var from: int = t.at[k]
			var want: int = t.at[z - 1] + t.size[z - 1] - from
			f.seek(from)
			var got: = f.get_buffer(want)
			if got.size() != want:
				return "A piece of Steam's recording ended short while the clip was being saved."
			var whole: = true
			for m in range(k + 1, z):
				if t.at[m] != t.at[m - 1] + t.size[m - 1]:
					whole = false
					break
			if whole:
				out.store_buffer(got)
			else:
				var packed: = PackedByteArray()
				for m in range(k, z):
					var o: int = t.at[m] - from
					packed.append_array(got.slice(o, o + t.size[m]))
				out.store_buffer(packed)
			k = z
			if k < y and Time.get_ticks_usec() >= until:
				job["ok_from"] = k
				return ""
		job["ok_from"] = -1
		job["oi"] = oi + 1
		if Time.get_ticks_usec() >= until:
			return ""
	for f2: FileAccess in files.values():
		f2.close()
	files.clear()
	var wrote: = out.get_position()
	out.close()
	job["file"] = null
	if wrote != int(job["head"]) + int(job["data"]):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(String(job["out"])))
		job["error"] = "The clip came out the wrong size."
		job["done"] = true
		job["phase"] = Phase.DONE
		return ""
	job["bytes"] = wrote
	job["ok"] = true
	job["done"] = true
	job["phase"] = Phase.DONE
	return ""





static func _kids(b: PackedByteArray, start: int, end: int) -> Array:
	var out: Array = []
	var i: = start
	while i + 8 <= end:
		var size: = _u32(b, i)
		var hdr: = 8
		if size == 1:
			if i + 16 > end:
				break
			size = _u64(b, i + 8)
			hdr = 16
		elif size == 0:
			size = end - i
		if size < hdr or i + size > end:
			break
		out.append([b.slice(i + 4, i + 8).get_string_from_ascii(), i, size, hdr])
		i += size
	return out




static func _kid(b: PackedByteArray, start: int, end: int, type: String) -> Array:
	return SteamFootage._kid(b, start, end, type)


static func _box(type: String, payload: PackedByteArray) -> PackedByteArray:
	return SteamFootage._box(type, payload)



static func _fdiv(a: int, b: int) -> int:
	var q: = a / b
	if (a % b != 0) and ((a < 0) != (b < 0)):
		q -= 1
	return q


static func _u16(b: PackedByteArray, o: int) -> int:
	return (b[o] << 8) | b[o + 1]


static func _u32(b: PackedByteArray, o: int) -> int:
	return (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3]


static func _s32(b: PackedByteArray, o: int) -> int:
	var x: = (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3]
	return x - 4294967296 if x >= 2147483648 else x


static func _u64(b: PackedByteArray, o: int) -> int:
	return (_u32(b, o) << 32) | _u32(b, o + 4)


static func _s64(b: PackedByteArray, o: int) -> int:
	return (_u32(b, o) << 32) | _u32(b, o + 4)


static func _put32(b: PackedByteArray, o: int, v: int) -> void :
	b[o] = (v >> 24) & 255
	b[o + 1] = (v >> 16) & 255
	b[o + 2] = (v >> 8) & 255
	b[o + 3] = v & 255


static func _put64(b: PackedByteArray, o: int, v: int) -> void :
	_put32(b, o, (v >> 32) & 4294967295)
	_put32(b, o + 4, v & 4294967295)
