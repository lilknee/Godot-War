class_name ShoutEqRest
extends Node



































const DRY_AFTER: = 0.1


const PAUSE_REST: = 0.05


static var on: bool = not UserArgs.args.has("--oldshouteq")


var _dry: Array
var _wet: Array

var _dry_done: = PackedFloat64Array()
var _t: = 0.0
var _pause_gen: = 0

var rests: = 0
var wakes: = 0


func _init(dry: Array, wet: Array) -> void :
	_dry = dry
	_wet = wet
	name = "ShoutEqRest"




func wake(slot: int, words_left: float = INF) -> void :
	if slot < 0 or slot >= _dry.size():
		return
	while _dry_done.size() < _dry.size():
		_dry_done.append(INF)
	_dry_done[slot] = _t + words_left + DRY_AFTER
	_put(_dry[slot], false)
	_put(_wet[slot], false)


func _process(delta: float) -> void :
	_t += delta
	for i in _dry.size():
		var d = _dry[i]
		if is_instance_valid(d):
			_put(d, on and ( not d.playing or _words_done(i)))
		var w = _wet[i]
		if is_instance_valid(w):
			_put(w, on and not w.playing)


func _notification(what: int) -> void :
	if what == NOTIFICATION_PAUSED:
		_pause_gen += 1
		get_tree().create_timer(PAUSE_REST, true, false, true).timeout.connect(_pause_rest.bind(_pause_gen))
	elif what == NOTIFICATION_UNPAUSED:
		_pause_gen += 1
		for i in _dry.size():
			var d = _dry[i]
			if is_instance_valid(d) and d.has_stream_playback() and not _words_done(i):
				_put(d, false)
			var w = _wet[i]
			if is_instance_valid(w) and w.has_stream_playback():
				_put(w, false)



func _pause_rest(gen: int) -> void :
	if gen != _pause_gen or not on or not is_inside_tree():
		return
	for i in _dry.size():
		var d = _dry[i]
		if is_instance_valid(d):
			_put(d, not d.playing)
		var w = _wet[i]
		if is_instance_valid(w):
			_put(w, not w.playing)


func _words_done(slot: int) -> bool:
	return slot < _dry_done.size() and _t >= _dry_done[slot]




func _put(p, rest: bool) -> void :
	if not is_instance_valid(p):
		return
	var bi: = AudioServer.get_bus_index(p.bus)
	if bi < 0 or AudioServer.is_bus_bypassing_effects(bi) == rest:
		return
	AudioServer.set_bus_bypass_effects(bi, rest)
	if rest:
		rests += 1
	else:
		wakes += 1



func line() -> String:
	var off: = 0
	for list: Array in [_dry, _wet]:
		for p in list:
			if is_instance_valid(p):
				var bi: = AudioServer.get_bus_index(p.bus)
				if bi >= 0 and AudioServer.is_bus_bypassing_effects(bi):
					off += 1
	return "[shoutrest] %s rests=%d wakes=%d resting now %d of %d buses" % ["on" if on else "OFF (--oldshouteq)", 
		rests, wakes, off, _dry.size() + _wet.size()]
