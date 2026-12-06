class_name PlotDress
extends RefCounted











enum Gate{NONE, WICKET, VEHICLE}



var gate_at: = 0.0
var gate_w: = 0.0
var gate_kind: int = Gate.NONE

var gate_pos: = Vector2.ZERO


var house_xf: = Transform2D.IDENTITY
var house_size: = Vector2.ZERO


var house_rects: Array[Rect2] = []

var keep_out: Array[Rect2] = []

var ruin_out: = Rect2()



var wire_at: = Vector3.INF



func keeps(p: Vector2, pad: = 0.0) -> bool:
	for r in house_rects:
		if r.grow(pad).has_point(p):
			return true
	for r in keep_out:
		if r.grow(pad).has_point(p):
			return true
	return ruin_out.has_area() and ruin_out.grow(pad).has_point(p)
