class_name FogWorks
extends RefCounted

















static var on: bool = not UserArgs.args.has("--oldfogworks")
const EVERY_MS: = 250

static var _hid: = {}
static var _next_ms: = 0

static var hidden_n: = 0



static func pass_explored(game, team: int, sh) -> void :
	if not on or game == null or sh == null:
		return
	var now: int = Time.get_ticks_msec()
	if now < _next_ms:
		return
	_next_ms = now + EVERY_MS
	var lists: Array = [game.get("towers"), game.get("bunkers"), game.get("pits"), game.get("nests")]
	var net = game.get("supply")
	if net != null:
		lists.append(net.fobs)
		lists.append(net.facilities)
	for list in lists:
		if list == null:
			continue
		for w in list:
			if not is_instance_valid(w) or not (w is Node3D) or int(w.get("team")) == team:
				continue
			var n3: = w as Node3D
			var id: int = n3.get_instance_id()
			var lit: bool = float(sh.explored_at(n3.global_position)) >= FogOfWar.EXPLORED_SHOW
			if lit:
				if _hid.has(id):
					_hid.erase(id)
					n3.visible = true
			elif n3.visible:
				n3.visible = false
				_hid[id] = weakref(n3)
	hidden_n = _hid.size()



static func show_all() -> void :
	for id in _hid:
		var w = (_hid[id] as WeakRef).get_ref()
		if w != null and is_instance_valid(w):
			(w as Node3D).visible = true
	_hid.clear()
	hidden_n = 0
	_next_ms = 0
