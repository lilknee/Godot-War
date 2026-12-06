class_name HouseKit
extends "res://scripts/world/room_kit.gd"









const HOUSE_DEAL: = preload("res://scripts/world/house_deal.gd")

var b = null
var arena = null

var _own: Array = []
var _hid: = false

var _ids: = PackedInt32Array()
var _seen_shapes: = -1


func _init() -> void :
	house = true


func start(house_b, the_arena) -> void :
	b = house_b
	arena = the_arena
	for n in b.inside_parts:
		if is_instance_valid(n) and ((n as Node).has_meta(&"piece") or (n as Node).has_meta(&"room_rug")):
			_own.append(n)
	_ids = _standing()
	_seen_shapes = int(arena.shape_changes)
	open(0, 0)



func _standing() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for m: Array in HOUSE_DEAL.pieces(b, arena):
		out.append(int(m[0]))
	return out


func _host_ok() -> bool:
	return b != null and arena != null and is_instance_valid(arena)


func _deal(_s: int, _k: int) -> Array:
	return HOUSE_DEAL.deal(b, arena, items())


func _stands(_s: int, _k: int) -> bool:
	return b != null and not b.fallen


func _on_screen(_s: int, _k: int, cam: Camera3D) -> bool:
	var size: = cam.get_viewport().get_visible_rect().size
	var box: = Rect2(Vector2.ZERO, size).grow(size.y * 0.15)
	var lo: = Vector2(INF, INF)
	var hi: = - lo
	var r: Rect2 = b.rect
	for x: float in [r.position.x, r.end.x]:
		for z: float in [r.position.y, r.end.y]:
			var p: = cam.unproject_position(Vector3(x, float(b.centre.y) + 0.7, z))
			lo = lo.min(p)
			hi = hi.max(p)
	return box.intersects(Rect2(lo, hi - lo))


func step(budget_us: int, zoom: float, cam: Camera3D = null) -> bool:

	if _host_ok() and int(arena.shape_changes) != _seen_shapes:
		_seen_shapes = int(arena.shape_changes)
		var now: = _standing()
		if now != _ids:
			_ids = now
			open(0, 0)
	return super (budget_us, zoom, cam)



func fold(on: bool) -> void :

	if on == _hid and not (on and not _own.is_empty() and is_instance_valid(_own[0]) and (_own[0] as Node3D).visible):
		return
	_hid = on
	_apply_fold()


func _apply_fold() -> void :
	var w: = 0
	for n in _own:
		if not is_instance_valid(n):
			continue
		(n as Node3D).visible = not _hid and bool(b.inside_shown)
		_own[w] = n
		w += 1
	_own.resize(w)



func finish() -> void :
	_hid = false
	if b != null:
		_apply_fold()
	clear()
