class_name PointerArrow
extends RefCounted









static var _holders: = {}
static var _clear: Image = null

static var _stay: = false



static func hold(who: Object, off: bool) -> void :
	var was: = not _holders.is_empty()

	for id in _holders.keys():
		if not is_instance_id_valid(int(id)):
			_holders.erase(id)
	if off:
		_holders[who.get_instance_id()] = true
	else:
		_holders.erase(who.get_instance_id())
	var now: = not _holders.is_empty()
	if now == was or _stay:
		return
	_wear(now)



static func _wear(now: bool) -> void :
	if now:
		if _clear == null:
			_clear = Image.create(8, 8, false, Image.FORMAT_RGBA8)
			_clear.fill(Color(0.0, 0.0, 0.0, 0.0))
		Input.set_custom_mouse_cursor(_clear, Input.CURSOR_ARROW, Vector2(4.0, 4.0))
	else:
		Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)



static func stay(on: bool) -> void :
	if on == _stay:
		return
	_stay = on
	if not _holders.is_empty():
		_wear( not on)



static func off() -> bool:
	return not _holders.is_empty() and not _stay
