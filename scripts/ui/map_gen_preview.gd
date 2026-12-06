class_name MapGenPreview
extends Node











const PICTURE_W: = 384

const KEEP: = 6

const TRIES: = 16





static var large_w: = 0

static var _cache: = {}
static var _order: Array[String] = []

static var _rolling: MapGenPreview = null

var _lb = null
var _base: MapGen.Settings = null
var _k: = 0
var _best: Dictionary = {}



static func of(code: String) -> Dictionary:
	if _cache.has(code):
		return _cache[code]
	var s: = MapGen.from_code(code)
	if s == null:
		return {}
	var f: = MapGen.front_for(s)


	var problems: = MapGen.check(f, s, true)
	var laid: Array = MapGen.laid_for(f, s)
	var img: = MapPicture.paint(f, s, PICTURE_W, false, laid)
	var out: = {"texture": MapPicture.texture(img), "name": MapGen.name_of(f), "line": s.summary(), 
		"problems": problems}
	if large_w > PICTURE_W:
		out["large"] = MapPicture.texture(MapPicture.paint(f, s, large_w, false, laid))
	_cache[code] = out
	_order.append(code)
	while _order.size() > KEEP:
		_cache.erase(_order.pop_front())
	return out



static func large(code: String) -> Texture2D:
	if large_w <= PICTURE_W:
		return null
	var d: = of(code)
	if d.is_empty():
		return null
	if not d.has("large"):
		var s: = MapGen.from_code(code)
		d["large"] = MapPicture.texture(MapPicture.paint(MapGen.front_for(s), s, large_w))
	return d["large"] as Texture2D



static func rolling() -> bool:
	return _rolling != null and is_instance_valid(_rolling)




static func roll(lb, s: MapGen.Settings) -> void :
	if not lb.i_am_owner():
		return
	if rolling():
		_rolling.queue_free()
	var tree: = Engine.get_main_loop() as SceneTree
	var r: = MapGenPreview.new()
	r.name = "MapGenRoll"




	r.process_mode = Node.PROCESS_MODE_ALWAYS
	r._lb = lb
	r._base = s
	_rolling = r
	if tree == null:

		var got: = MapGen.roll(s, TRIES)
		RtsLobby.set_gen(lb, got.settings)
		_rolling = null
		r.free()
		return
	tree.root.add_child(r)
	lb.changed.emit()


func _process(_delta: float) -> void :
	if _base == null or _lb == null:
		queue_free()
		return
	var t: = _base.duplicate()
	t.seed = ((_base.seed - 1 + _k * MapGen.DICE_ROLL) % 60466175) + 1
	var f: = MapGen.front_for(t)
	var problems: = MapGen.check(f, t, true)
	_k += 1
	if problems.is_empty() or _k >= TRIES:
		if not problems.is_empty() and not _best.is_empty() and (_best.problems as Array).size() < problems.size():
			t = _best.settings

			f = MapGen.front_for(t)
			problems = _best.problems
		if not problems.is_empty():
			push_warning("[mapgen] no map passed in %d dice for %s: %s" % [TRIES, _base.code(), "; ".join(PackedStringArray(problems))])

		var laid: Array = MapGen.laid_for(f, t)
		var img: = MapPicture.paint(f, t, PICTURE_W, false, laid)
		_cache[t.code()] = {"texture": MapPicture.texture(img), "name": MapGen.name_of(f), "line": t.summary(), 
			"problems": problems}
		if large_w > PICTURE_W:
			_cache[t.code()]["large"] = MapPicture.texture(MapPicture.paint(f, t, large_w, false, laid))
		_order.append(t.code())
		while _order.size() > KEEP:
			_cache.erase(_order.pop_front())
		if _rolling == self:
			_rolling = null
		RtsLobby.set_gen(_lb, t)
		queue_free()
		return
	if _best.is_empty() or problems.size() < (_best.problems as Array).size():
		_best = {"settings": t, "problems": problems}
