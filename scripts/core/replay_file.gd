class_name ReplayFile
extends RefCounted


















const MAGIC: = "DFLR"
const VERSION: = 1
enum Kind{PACKET = 1, TRACE = 2, MARK = 3}
const MARK_PAUSE: = 1
const MARK_PLAY: = 2



const MARK_END: = 3
const END_BYTES: = 9




const ENABLED: = true








static func allowed() -> bool:
	return ENABLED and not OS.has_feature("earlyaccess")

const REC_HEAD: = 13


static func header_bytes(head: Dictionary) -> PackedByteArray:
	var b: = StreamPeerBuffer.new()
	b.put_data(MAGIC.to_ascii_buffer())
	b.put_u16(VERSION)
	var h: = var_to_bytes(head)
	b.put_u32(h.size())
	b.put_data(h)
	return b.data_array


static func record_bytes(kind: int, t_host: int, data: PackedByteArray) -> PackedByteArray:
	var b: = StreamPeerBuffer.new()
	b.put_u8(kind)
	b.put_u64(t_host)
	b.put_u32(data.size())
	if not data.is_empty():
		b.put_data(data)
	return b.data_array




static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"error": "no file at %s" % path}
	var all: = FileAccess.get_file_as_bytes(path)
	if all.size() < 10:
		return {"error": "too short to be a replay (%d bytes)" % all.size()}
	var b: = StreamPeerBuffer.new()
	b.data_array = all
	var magic: PackedByteArray = b.get_data(4)[1]
	if magic.get_string_from_ascii() != MAGIC:
		return {"error": "not a replay"}
	var ver: = b.get_u16()
	if ver != VERSION:
		return {"error": "a replay of version %d; this build reads %d" % [ver, VERSION]}
	var hn: = b.get_u32()
	if hn <= 0 or hn > all.size() - b.get_position():
		return {"error": "its header is cut short"}
	var head = bytes_to_var(b.get_data(hn)[1])
	var recs: Array = []
	var n: = all.size()
	while n - b.get_position() >= REC_HEAD:
		var kind: = b.get_u8()
		var t: = b.get_u64()
		var size: = b.get_u32()
		if n - b.get_position() < size:
			break
		var data: = PackedByteArray()
		if size > 0:
			data = b.get_data(size)[1]
		recs.append([kind, t, data])
	return {"head": head if head is Dictionary else {}, "recs": recs, "bytes": n}





static func head_of(path: String) -> Dictionary:
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"error": "cannot open it"}
	var n: = f.get_length()
	if n < 10:
		f.close()
		return {"error": "too short to be a replay"}
	var magic: = f.get_buffer(4)
	if magic.get_string_from_ascii() != MAGIC:
		f.close()
		return {"error": "not a replay"}
	var ver: = f.get_16()
	if ver != VERSION:
		f.close()
		return {"error": "a replay of version %d" % ver}
	var hn: = f.get_32()
	if hn <= 0 or hn > n - f.get_position():
		f.close()
		return {"error": "its header is cut short"}
	var head = bytes_to_var(f.get_buffer(hn))
	var war_s: = -1.0
	var tail: = REC_HEAD + END_BYTES
	if n - f.get_position() >= tail:
		f.seek(n - tail)
		var kind: = f.get_8()
		f.get_64()
		var size: = f.get_32()
		var mark: = f.get_8()
		var us: = f.get_64()
		if kind == Kind.MARK and size == END_BYTES and mark == MARK_END and us > 0 and us < 86400000000:
			war_s = float(us) / 1000000.0
	f.close()
	return {"path": path, "file": path.get_file(), "head": head if head is Dictionary else {}, "bytes": n, 
		"modified": FileAccess.get_modified_time(path), "war_s": war_s}




static func list(dir: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var d: = DirAccess.open(dir)
	if d == null:
		return out
	var names: Array[String] = []
	for f in d.get_files():
		if f.begins_with("replay_") and f.ends_with(".dflr"):
			names.append(f)
	names.sort()
	names.reverse()
	for f in names:
		var h: = head_of(dir.path_join(f))
		if not h.has("error"):
			out.append(h)
	return out
