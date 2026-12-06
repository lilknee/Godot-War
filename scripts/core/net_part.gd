class_name NetPart
extends RefCounted















































var ng: NetGame
var game: Game


func setup(n: NetGame) -> void :
	ng = n
	game = n.game



func event_range() -> Vector2i:
	return Vector2i(-1, -1)



func kinds() -> Array[int]:
	return []


func owns_event(code: int) -> bool:
	var r: = event_range()
	return code >= r.x and code <= r.y





func reset_host() -> void :
	pass




func host_scan() -> void :
	pass



func host_pack(_b: StreamPeerBuffer) -> int:
	return 0


func host_physics(_delta: float) -> void :
	pass



func host_join_events() -> Array:
	return []




func reset_client() -> void :
	pass



func client_unpack(_kind: int, _id: int, _t: int, _b: StreamPeerBuffer) -> void :
	pass



func client_physics(_rt: int) -> void :
	pass


func apply_event(_ev: Array) -> void :
	pass



func apply_world_silently(_ev: Array) -> void :
	pass




func put_event(_b: StreamPeerBuffer, _ev: Array) -> void :
	pass



func get_event(_code: int, _b: StreamPeerBuffer) -> Array:
	return []


func is_world(_code: int) -> bool:
	return false



func on_order(_from: int, _b: StreamPeerBuffer) -> void :
	pass





func test_report(_r: Dictionary) -> void :
	pass




func test_finish(_last: Dictionary) -> int:
	return 0
