class_name RadioBook
extends RefCounted


























const DIR: = "res://Assets/Audio/radio/lines/"

static var _manifest: = {}
static var _loaded: = false


var _streams: = {}

var _asked: = {}

var _deals: = {}


static func _ensure() -> void :
	if _loaded:
		return
	_loaded = true
	var path: = DIR + "lines.json"
	if not FileAccess.file_exists(path):
		push_warning("RadioBook: no %s -- run tools/bake_radio.py lines. The radio is silent." % path)
		return
	var f: = FileAccess.open(path, FileAccess.READ)
	var d = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_manifest = d



static func live() -> bool:
	_ensure()
	return not _manifest.is_empty()



func warm(voice: String) -> void :
	if _streams.has(voice) or _asked.has(voice) or not live():
		return
	var path: = DIR + voice + ".ogg"
	if not ResourceLoader.exists(path):
		return
	_asked[voice] = true
	ResourceLoader.load_threaded_request(path, "AudioStream")





func stream(voice: String, now: = false) -> AudioStream:
	if _streams.has(voice):
		return _streams[voice]
	if now:
		var p: = DIR + voice + ".ogg"
		_streams[voice] = load(p) as AudioStream if ResourceLoader.exists(p) else null
		return _streams[voice]
	var path: = DIR + voice + ".ogg"
	if not _asked.has(voice):
		warm(voice)
	if not _asked.has(voice):
		return null
	var st: = ResourceLoader.load_threaded_get_status(path)
	if st == ResourceLoader.THREAD_LOAD_LOADED:
		_streams[voice] = ResourceLoader.load_threaded_get(path) as AudioStream
		return _streams[voice]
	if st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_streams[voice] = null
	return null



func has(voice: String, moment: StringName) -> bool:
	_ensure()
	var v: Dictionary = (_manifest.get("voices", {}) as Dictionary).get(voice, {})
	for ph in (_manifest.get("moments", {}) as Dictionary).get(String(moment), []):
		if v.has(ph):
			return true
	return false





func pick(voice: String, moment: StringName, want: = 0.3, now: = false) -> Dictionary:
	_ensure()
	var s: = stream(voice, now)
	if s == null:
		return {}
	var v: Dictionary = (_manifest.get("voices", {}) as Dictionary).get(voice, {})
	var cands: Array = []

	var west_only: Array = _manifest.get("west_only", []) if voice.begins_with("boris") else []
	for ph in (_manifest.get("moments", {}) as Dictionary).get(String(moment), []):
		if west_only.has(ph):
			continue
		var takes: Array = v.get(ph, [])
		for i in takes.size():
			var tk: Array = takes[i]
			cands.append([absf(float(tk[2]) - want), ph, tk, "%s#%d" % [ph, i]])
	if cands.is_empty():
		return {}

	cands.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	var near: = maxi(3, int(ceil(cands.size() / 3.0)))
	var pool: = cands.slice(0, mini(near, cands.size()))
	var key: = "%s|%s" % [voice, moment]
	var d: Array = _deals.get(key, [0, ""])
	var k: = Interrogation.mix(hash(voice), hash(moment), int(d[0])) % pool.size()
	if pool.size() > 1 and String(pool[k][3]) == String(d[1]):
		k = (k + 1) % pool.size()
	_deals[key] = [int(d[0]) + 1, pool[k][3]]
	var tk: Array = pool[k][2]
	return {"stream": s, "from": float(tk[0]), "dur": float(tk[1]), 
		"text": String((_manifest.get("text", {}) as Dictionary).get(pool[k][1], ""))}



func clear() -> void :
	_deals.clear()
