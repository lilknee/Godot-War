class_name SteamFootage
extends RefCounted



































const LIVE_S: = 20.0

const PIECE_S: = 3.0


static var root_override: = ""
static var clock: = Callable()


static func now() -> float:
	return float(clock.call()) if clock.is_valid() else Time.get_unix_time_from_system()



static func roots() -> PackedStringArray:
	var out: = PackedStringArray()
	if root_override != "":
		out.append(root_override)
		return out
	var bases: = PackedStringArray()
	var home: = OS.get_environment("HOME")
	match OS.get_name():
		"macOS":
			bases.append(home.path_join("Library/Application Support/Steam"))
		"Windows":



			var said: = _steam_from_registry()
			if said != "":
				bases.append(said)
			var exe: = OS.get_executable_path().replace("\\", "/")
			var at: = exe.to_lower().find("/steamapps/")
			if at > 0:
				bases.append(exe.left(at))
			for v in ["ProgramFiles(x86)", "ProgramFiles", "ProgramW6432"]:
				var p: = OS.get_environment(v).replace("\\", "/")
				if p != "":
					bases.append(p.path_join("Steam"))
			for drive in ["C:", "D:", "E:", "F:", "G:"]:
				bases.append(drive + "/Steam")
				bases.append(drive + "/Program Files (x86)/Steam")
		_:
			bases.append(home.path_join(".local/share/Steam"))
			bases.append(home.path_join(".steam/steam"))
			bases.append(home.path_join(".var/app/com.valvesoftware.Steam/.local/share/Steam"))
	var seen: = {}
	for b in bases:
		var users: = b.path_join("userdata")

		var key: = users.to_lower().trim_suffix("/")
		if seen.has(key) or not DirAccess.dir_exists_absolute(users):
			continue
		seen[key] = true
		for u in DirAccess.get_directories_at(users):
			var r: = users.path_join(u).path_join("gamerecordings")
			if DirAccess.dir_exists_absolute(r):
				out.append(r)
	return out


static var _reg_asked: = false
static var _reg_path: = ""




static func _steam_from_registry() -> String:
	if _reg_asked:
		return _reg_path
	_reg_asked = true
	var reg: = "reg.exe"
	var sys: = OS.get_environment("SystemRoot")
	if sys != "" and FileAccess.file_exists(sys + "\\System32\\reg.exe"):
		reg = sys + "\\System32\\reg.exe"
	for ask: Array in [["HKCU\\Software\\Valve\\Steam", "SteamPath"], ["HKLM\\SOFTWARE\\WOW6432Node\\Valve\\Steam", "InstallPath"]]:
		var out: Array = []
		if OS.execute(reg, ["query", String(ask[0]), "/v", String(ask[1])], out) != 0 or out.is_empty():
			continue
		_reg_path = registry_value(String(out[0]))
		if _reg_path != "":
			break
	return _reg_path



static func registry_value(listing: String) -> String:
	for raw: String in listing.split("\n"):
		var at: = raw.find("REG_SZ")
		if at >= 0:
			return raw.substr(at + 6).strip_edges().replace("\\", "/").trim_suffix("/")
	return ""






static func pieces(dir: String, since: = 0.0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if dir == "" or not DirAccess.dir_exists_absolute(dir):
		return out
	var nums: Array[int] = []
	var names: = {}
	for f in DirAccess.get_files_at(dir):
		if not f.begins_with("chunk-stream0-") or not f.ends_with(".m4s"):
			continue
		var num: = f.trim_prefix("chunk-stream0-").trim_suffix(".m4s")
		if not num.is_valid_int():
			continue
		nums.append(int(num))
		names[int(num)] = f
	nums.sort()
	for k in range(nums.size() - 1, -1, -1):
		var at: = float(FileAccess.get_modified_time(dir.path_join(String(names[nums[k]]))))
		out.append({"n": nums[k], "at": at})
		if since > 0.0 and at < since:
			break
	out.reverse()
	return out




static func live_dir() -> String:
	var best: = _freshest()
	if best.is_empty() or now() - float(best[1]) > LIVE_S:
		return ""
	return String(best[0])





static func _freshest() -> Array:
	var found: Array = []
	for r in roots():
		for sub in ["video", "clips"]:
			var base: = r.path_join(sub)
			if not DirAccess.dir_exists_absolute(base):
				continue
			for d in _session_dirs(base, 2):
				found.append([float(FileAccess.get_modified_time(d)), d])
	if found.is_empty():
		return []
	found.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	var best: = ""
	var best_at: = -1.0
	for k in mini(3, found.size()):
		var d: = String(found[k][1])
		var at: = maxf(float(found[k][0]), _newest(d))
		if at > best_at:
			best_at = at
			best = d
	return [best, best_at, found.size()]



static func _session_dirs(base: String, deep: int) -> PackedStringArray:
	var out: = PackedStringArray()
	if FileAccess.file_exists(base.path_join("init-stream0.m4s")):
		out.append(base)
	if deep > 0:
		for d in DirAccess.get_directories_at(base):
			out.append_array(_session_dirs(base.path_join(d), deep - 1))
	return out



static func _newest(dir: String) -> float:
	var newest: = 0.0
	var ps: = pieces(dir, 1e+18)
	if not ps.is_empty():
		newest = float(ps[ps.size() - 1]["at"])
	var list: = dir.path_join("session.mpd")
	if FileAccess.file_exists(list):
		newest = maxf(newest, float(FileAccess.get_modified_time(list)))
	return newest



static func why_not() -> String:
	var rs: = roots()
	if rs.is_empty():
		return "Steam's folder was not found"
	var best: = _freshest()
	if best.is_empty():
		return "Steam's folder found (%d), nothing recorded in it: its recorder is off (or it keeps its recordings in a folder the player chose)" % rs.size()
	return "%d recordings on this machine, the newest written %d s ago: not recording this game now" % [int(best[2]), int(now() - float(best[1]))]




static func describe(dir: String) -> String:
	if dir == "" or not DirAccess.dir_exists_absolute(dir):
		return "no folder"
	var names: = DirAccess.get_files_at(dir)
	var picture: = 0
	var sound: = 0
	var odd: = PackedStringArray()
	for f in names:
		if f.begins_with("chunk-stream0-"):
			picture += 1
		elif f.begins_with("chunk-stream1-"):
			sound += 1
		elif odd.size() < 6:
			odd.append(f)

	var ps: = pieces(dir, now() - 60.0)
	var words: = "%s: %d files, %d picture pieces" % [dir.get_file(), names.size(), picture]
	if not ps.is_empty():
		var b: = FileAccess.get_file_as_bytes(_piece(dir, 0, int(ps[ps.size() - 1]["n"])))
		words += " (the newest %d, about %.1f s each, it is %d KB: %s)" % [int(ps[ps.size() - 1]["n"]), piece_seconds(ps), 
			b.size() / 1000, _shape(b)]
	words += ", %d sound pieces, picture %s, sound %s" % [sound, _codec(FileAccess.get_file_as_bytes(dir.path_join("init-stream0.m4s"))), 
		_codec(FileAccess.get_file_as_bytes(dir.path_join("init-stream1.m4s")))]
	if not odd.is_empty():
		words += "; also " + ", ".join(odd)
	return words



static func _shape(b: PackedByteArray) -> String:
	var types: = PackedStringArray()
	for x: Array in _boxes(b):
		if types.size() >= 12:
			types.append("...")
			break
		types.append(String(x[0]))
	var flags: = ""
	var moof: = _kid(b, 0, b.size(), "moof")
	if not moof.is_empty():
		var tf: = _kid(b, moof[0] + 8, moof[0] + moof[1], "traf")
		var th: = _kid(b, tf[0] + 8, tf[0] + tf[1], "tfhd") if not tf.is_empty() else []
		if not th.is_empty():
			flags = ", tfhd %06x" % (_u32(b, th[0] + 8) & 16777215)
	return " ".join(types) + flags



static func _codec(b: PackedByteArray) -> String:
	var at: = 0
	var end: = b.size()
	for name: String in ["moov", "trak", "mdia", "minf", "stbl", "stsd"]:
		var k: = _kid(b, at, end, name)
		if k.is_empty():
			return "?"
		at = k[0] + k[2]
		end = k[0] + k[1]

	return b.slice(at + 12, at + 16).get_string_from_ascii() if at + 16 <= end else "?"



static func piece_seconds(ps: Array[Dictionary]) -> float:
	var gaps: Array[float] = []
	for i in range(maxi(1, ps.size() - 12), ps.size()):
		var g: = float(ps[i]["at"]) - float(ps[i - 1]["at"])
		if g > 0.4 and g < 30.0:
			gaps.append(g)
	if gaps.is_empty():
		return PIECE_S
	gaps.sort()
	return gaps[gaps.size() / 2]




static func pick(ps: Array[Dictionary], t0: float, t1: float, seg: float) -> Vector2i:
	var first: = -1
	var last: = -1
	for p in ps:
		var end: = float(p["at"])
		if end > t0 and end - seg < t1:
			if first < 0:
				first = int(p["n"])
			last = int(p["n"])
	return Vector2i(first, last)





static func fit(dir: String, first: int, last: int, max_bytes: int) -> int:
	var sum: = 0
	var keep: = first
	for n in range(first, last + 1):
		for stream in 2:
			var f: = FileAccess.open(_piece(dir, stream, n), FileAccess.READ)
			if f != null:
				sum += f.get_length()
				f.close()
		if sum > max_bytes and n > first:
			break
		keep = n
	return keep







static func newest(dir: String) -> Dictionary:
	var best: = -1
	var width: = 5
	if dir == "" or not DirAccess.dir_exists_absolute(dir):
		return {}
	for f in DirAccess.get_files_at(dir):
		if not f.begins_with("chunk-stream0-") or not f.ends_with(".m4s"):
			continue
		var num: = f.substr(14, f.length() - 18)
		if num.is_valid_int() and int(num) > best:
			best = int(num)
			width = num.length()
	return {"n": best, "width": width} if best >= 0 else {}



static func piece_name(stream: int, n: int, width: int) -> String:
	return "chunk-stream%d-%s.m4s" % [stream, str(n).pad_zeros(width)]




static func clock_of(dir: String, stream: = 0) -> int:
	var parts: = _init_parts(FileAccess.get_file_as_bytes(dir.path_join("init-stream%d.m4s" % stream)))
	return int(parts.get("ts", 0))





static func piece_start_us(path: String, ts: int) -> int:
	if ts <= 0:
		return -1
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return -1
	var head: = f.get_buffer(mini(65536, f.get_length()))
	f.close()
	var moof: = _kid(head, 0, head.size(), "moof")
	if moof.is_empty():
		return -1
	var t: = _tfdt(head, moof[0], moof[1])
	if int(t[1]) < 0:
		return -1
	return (int(t[0]) * 1000000) / ts






static func cut(dir: String, first: int, last: int, out: String) -> Dictionary:
	var job: = cut_begin(dir, first, last, out)
	while not bool(job["done"]):
		cut_step(job)
	return job




static func cut_begin(dir: String, first: int, last: int, out: String) -> Dictionary:
	var job: = {"done": true, "ok": false, "error": "", "seconds": 0.0, "bytes": 0, "out": out, "dir": dir, "todo": [], "at": 0, "seq": 1, "file": null, "wrote": 0, "passed": 0}
	var vi: = FileAccess.get_file_as_bytes(dir.path_join("init-stream0.m4s"))
	var v: = _init_parts(vi)
	if v.is_empty():
		job["error"] = "Steam's recording has no picture header."
		return job
	var ai: = FileAccess.get_file_as_bytes(dir.path_join("init-stream1.m4s"))
	var a: = _init_parts(ai) if not ai.is_empty() else {}
	var nums: Array[int] = []
	for n in range(first, last + 1):
		if FileAccess.file_exists(_piece(dir, 0, n)):
			nums.append(n)
	if nums.is_empty():
		job["error"] = "Steam had nothing recorded there."
		return job
	var v_ts: int = v["ts"]
	var v0: = _first_time(FileAccess.get_file_as_bytes(_piece(dir, 0, nums[0])))
	if v0 < 0:
		job["error"] = "A piece of Steam's recording could not be read."
		return job
	var a0: = -1
	var a_ts: = 1
	if not a.is_empty():
		a_ts = a["ts"]
		for n in nums:
			var ap: = _piece(dir, 1, n)
			if FileAccess.file_exists(ap):
				a0 = _first_time(FileAccess.get_file_as_bytes(ap))
				break
	var base_s: = float(v0) / float(v_ts)
	if a0 >= 0:
		base_s = minf(base_s, float(a0) / float(a_ts))
	var v_back: = int(base_s * float(v_ts))
	var a_back: = int(base_s * float(a_ts))


	var tail: = PackedByteArray()
	var v_last: = -1
	var readable: = nums.size()
	while readable > 0 and v_last < 0:
		readable -= 1
		tail = FileAccess.get_file_as_bytes(_piece(dir, 0, nums[readable]))
		v_last = _first_time(tail)
	if v_last < 0:
		job["error"] = "A piece of Steam's recording could not be read."
		return job


	var last_len: = 0
	var sx_ts: = v_ts
	for x: Array in _boxes(tail):
		if String(x[0]) != "sidx":
			continue
		var sx_at: int = x[1]
		var sx_end: int = sx_at + int(x[2])
		var sver: = tail[sx_at + 8]
		var p: int = sx_at + 12 + 4 + 4 + (16 if sver == 1 else 8) + 2 + 2
		if p > sx_end:
			continue
		sx_ts = maxi(1, _u32(tail, sx_at + 16))
		for k in _u16(tail, p - 2):
			if p + 12 * k + 8 > sx_end:
				break
			last_len += _u32(tail, p + 12 * k + 4)
	var total_s: = 0.0
	if last_len > 0 and sx_ts == v_ts:
		total_s = float(v_last - v_back + last_len) / float(v_ts)
	elif last_len > 0:
		total_s = float(v_last - v_back) / float(v_ts) + float(last_len) / float(sx_ts)
	else:
		total_s = (float(readable + 1) * float(v_last - v0) / float(maxi(1, readable))) / float(v_ts)

	var mvhd: PackedByteArray = v["mvhd"]
	var mv_ver: = mvhd[8]
	var mv_ts: = _u32(mvhd, 28 if mv_ver == 1 else 20)
	_put32(mvhd, mvhd.size() - 4, 3)
	var v_trak: PackedByteArray = v["trak"]
	var v_trex: PackedByteArray = v["trex"]
	_track_id(v_trak, 1)
	_put32(v_trex, 12, 1)
	var mehd: = PackedByteArray()
	mehd.resize(12)
	_put32(mehd, 0, 16777216)
	_put64(mehd, 4, int(total_s * float(mv_ts)))
	var mvex: = _box("mehd", mehd)
	mvex.append_array(v_trex)
	var moov: = PackedByteArray()
	moov.append_array(mvhd)
	moov.append_array(v_trak)
	if a0 >= 0:
		var a_trak: PackedByteArray = a["trak"]
		var a_trex: PackedByteArray = a["trex"]
		_track_id(a_trak, 2)
		_put32(a_trex, 12, 2)
		moov.append_array(a_trak)
		mvex.append_array(a_trex)
	moov.append_array(_box("mvex", mvex))
	var ftyp: = "isom".to_ascii_buffer()
	ftyp.append_array(PackedByteArray([0, 0, 2, 0]))
	ftyp.append_array("isomiso5iso6mp41".to_ascii_buffer())
	var f: = FileAccess.open(out, FileAccess.WRITE)
	if f == null:
		job["error"] = "The clip could not be written."
		return job
	f.store_buffer(_box("ftyp", ftyp))
	f.store_buffer(_box("moov", moov))
	var todo: Array = []
	for n in nums:
		todo.append([_piece(dir, 0, n), 1, v_back])
		if a0 >= 0 and FileAccess.file_exists(_piece(dir, 1, n)):
			todo.append([_piece(dir, 1, n), 2, a_back])
	job["todo"] = todo
	job["file"] = f
	job["seconds"] = total_s
	job["done"] = false
	return job



static func cut_step(job: Dictionary) -> void :
	if bool(job["done"]):
		return
	var todo: Array = job["todo"]
	var at: int = job["at"]
	var f: FileAccess = job["file"]
	if at >= todo.size():
		job["bytes"] = f.get_position()
		f.close()
		job["file"] = null
		job["done"] = true
		if int(job["wrote"]) > 0:
			job["ok"] = true
		else:
			job["error"] = "Steam had nothing whole recorded there."
			DirAccess.remove_absolute(String(job["out"]))
		return




	var item: Array = todo[at]
	var d: = FileAccess.get_file_as_bytes(String(item[0]))
	var seq: int = job["seq"]
	var why: = ""
	var kept: Array[Vector2i] = []
	var owed: = false
	for x: Array in _boxes(d):
		var kind: = String(x[0])
		var from: int = x[1]
		var to: int = from + int(x[2])
		if kind == "moof":
			if owed:
				kept.pop_back()
				seq -= 1
			why = _patch(d, from, int(x[2]), seq, int(item[1]), int(item[2]))
			if why != "":
				break
			seq += 1
			owed = true
			kept.append(Vector2i(from, to))
		elif kind == "mdat" and owed:
			owed = false
			kept.append(Vector2i(from, to))
	if why == "" and owed:

		kept.pop_back()
		seq -= 1
	if why == "" and kept.is_empty():


		job["passed"] = int(job["passed"]) + 1
		job["at"] = at + 1
		return
	if why != "":
		f.close()
		job["file"] = null
		job["error"] = why
		job["done"] = true
		DirAccess.remove_absolute(String(job["out"]))
		return

	var run: = Vector2i(-1, -1)
	for k in kept:
		if k.x == run.y:
			run.y = k.y
			continue
		if run.x >= 0:
			f.store_buffer(d.slice(run.x, run.y))
		run = k
	if run.x >= 0:
		f.store_buffer(d.slice(run.x, run.y))
	job["wrote"] = int(job["wrote"]) + 1
	job["seq"] = seq
	job["at"] = at + 1


static var _names_dir: = ""
static var _names_at: = -100000
static var _names_map: = {}





static func _piece(dir: String, stream: int, n: int) -> String:
	var now_ms: = Time.get_ticks_msec()
	if dir != _names_dir or now_ms - _names_at > 1000:
		_names_dir = dir
		_names_at = now_ms
		_names_map = {}
		for f in DirAccess.get_files_at(dir):
			if not f.begins_with("chunk-stream") or not f.ends_with(".m4s"):
				continue
			var rest: = f.trim_prefix("chunk-stream").trim_suffix(".m4s")
			var dash: = rest.find("-")
			if dash > 0 and rest.left(dash).is_valid_int() and rest.substr(dash + 1).is_valid_int():
				_names_map["%d:%d" % [int(rest.left(dash)), int(rest.substr(dash + 1))]] = f
	var key: = "%d:%d" % [stream, n]
	return dir.path_join(String(_names_map[key]) if _names_map.has(key) else "chunk-stream%d-%05d.m4s" % [stream, n])




static func _init_parts(b: PackedByteArray) -> Dictionary:
	var moov: = _kid(b, 0, b.size(), "moov")
	if moov.is_empty():
		return {}
	var inner: int = moov[0] + moov[2]
	var end: int = moov[0] + moov[1]
	var mv: = _kid(b, inner, end, "mvhd")
	var tr: = _kid(b, inner, end, "trak")
	var ex: = _kid(b, inner, end, "mvex")
	if mv.is_empty() or tr.is_empty() or ex.is_empty():
		return {}
	var tx: = _kid(b, ex[0] + ex[2], ex[0] + ex[1], "trex")
	var md: = _kid(b, tr[0] + tr[2], tr[0] + tr[1], "mdia")
	if tx.is_empty() or md.is_empty():
		return {}
	var mh: = _kid(b, md[0] + md[2], md[0] + md[1], "mdhd")
	if mh.is_empty():
		return {}
	var ver: = b[mh[0] + 8]
	var ts: = _u32(b, mh[0] + (28 if ver == 1 else 20))
	if ts <= 0:
		return {}
	return {"mvhd": b.slice(mv[0], mv[0] + mv[1]), "trak": b.slice(tr[0], tr[0] + tr[1]), "trex": b.slice(tx[0], tx[0] + tx[1]), "ts": ts}


static func _track_id(trak: PackedByteArray, id: int) -> void :
	var tk: = _kid(trak, 8, trak.size(), "tkhd")
	if tk.is_empty():
		return
	var ver: = trak[tk[0] + 8]
	_put32(trak, tk[0] + 12 + (16 if ver == 1 else 8), id)




static func _boxes(b: PackedByteArray) -> Array:
	var out: Array = []
	var i: = 0
	var n: = b.size()
	while i + 8 <= n:
		var size: = _u32(b, i)
		var hdr: = 8
		if size == 1:
			if i + 16 > n:
				break
			size = _u64(b, i + 8)
			hdr = 16
		elif size == 0:
			size = n - i
		if size < hdr or i + size > n:
			break
		out.append([b.slice(i + 4, i + 8).get_string_from_ascii(), i, size])
		i += size
	return out



static func _first_time(b: PackedByteArray) -> int:
	var moof: = _kid(b, 0, b.size(), "moof")
	if moof.is_empty():
		return -1
	var t: = _tfdt(b, moof[0], moof[1])
	return int(t[0]) if int(t[1]) >= 0 else -1



static func _count(b: PackedByteArray, start: int, end: int, type: String) -> int:
	var n: = 0
	var at: = start
	while true:
		var k: = _kid(b, at, end, type)
		if k.is_empty():
			return n
		n += 1
		at = k[0] + k[1]
	return n




static func _frag(b: PackedByteArray) -> Array:
	var moof: = _kid(b, 0, b.size(), "moof")
	var mdat: = _kid(b, 0, b.size(), "mdat")
	if moof.is_empty() or mdat.is_empty() or mdat[0] != moof[0] + moof[1]:
		return []
	return [moof[0], moof[1], mdat[0], mdat[1]]



static func _tfdt(b: PackedByteArray, moof_at: int, moof_size: int) -> Array:
	var tf: = _kid(b, moof_at + 8, moof_at + moof_size, "traf")
	if tf.is_empty():
		return [0, -1, 0]
	var td: = _kid(b, tf[0] + 8, tf[0] + tf[1], "tfdt")
	if td.is_empty():
		return [0, -1, 0]
	var ver: = b[td[0] + 8]
	return [_u64(b, td[0] + 12) if ver == 1 else _u32(b, td[0] + 12), td[0], ver]




static func _patch(b: PackedByteArray, moof_at: int, moof_size: int, seq: int, track: int, back: int) -> String:
	var mf: = _kid(b, moof_at + 8, moof_at + moof_size, "mfhd")
	var tf: = _kid(b, moof_at + 8, moof_at + moof_size, "traf")
	if mf.is_empty() or tf.is_empty():
		return "A piece of Steam's recording is not built as expected."
	var th: = _kid(b, tf[0] + 8, tf[0] + tf[1], "tfhd")
	if th.is_empty():
		return "A piece of Steam's recording is not built as expected."
	var flags: = _u32(b, th[0] + 8) & 16777215




	if flags & 1 != 0 or _count(b, moof_at + 8, moof_at + moof_size, "traf") != 1:
		return "Steam's recording is laid out in a way this cannot join yet."
	_put32(b, mf[0] + 12, seq)
	_put32(b, th[0] + 12, track)
	var t: = _tfdt(b, moof_at, moof_size)
	if int(t[1]) < 0:
		return "A piece of Steam's recording is not built as expected."
	var val: int = int(t[0]) - back
	if val < 0:
		return "A piece of Steam's recording starts before the clip does."
	if int(t[2]) == 1:
		_put64(b, int(t[1]) + 12, val)
	else:
		_put32(b, int(t[1]) + 12, val)
	return ""






static func _kid(b: PackedByteArray, start: int, end: int, type: String) -> Array:
	var c0: = type.unicode_at(0)
	var c1: = type.unicode_at(1)
	var c2: = type.unicode_at(2)
	var c3: = type.unicode_at(3)
	var i: = start
	while i + 8 <= end:
		var size: = _u32(b, i)
		var hdr: = 8
		if size == 1:
			if i + 16 > end:
				return []
			size = _u64(b, i + 8)
			hdr = 16
		elif size == 0:
			size = end - i
		if size < hdr or i + size > end:
			return []
		if b[i + 4] == c0 and b[i + 5] == c1 and b[i + 6] == c2 and b[i + 7] == c3:
			return [i, size, hdr]
		i += size
	return []


static func _box(type: String, payload: PackedByteArray) -> PackedByteArray:
	var out: = PackedByteArray()
	out.resize(8)
	_put32(out, 0, 8 + payload.size())
	out[4] = type.unicode_at(0)
	out[5] = type.unicode_at(1)
	out[6] = type.unicode_at(2)
	out[7] = type.unicode_at(3)
	out.append_array(payload)
	return out


static func _u16(b: PackedByteArray, o: int) -> int:
	return (b[o] << 8) | b[o + 1]


static func _u32(b: PackedByteArray, o: int) -> int:
	return (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3]


static func _u64(b: PackedByteArray, o: int) -> int:
	return (_u32(b, o) << 32) | _u32(b, o + 4)


static func _put32(b: PackedByteArray, o: int, v: int) -> void :
	b[o] = (v >> 24) & 255
	b[o + 1] = (v >> 16) & 255
	b[o + 2] = (v >> 8) & 255
	b[o + 3] = v & 255


static func _put64(b: PackedByteArray, o: int, v: int) -> void :
	_put32(b, o, (v >> 32) & 4294967295)
	_put32(b, o + 4, v & 4294967295)
