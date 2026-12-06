class_name GoCodes
extends RefCounted









const LETTERS: = ["A", "B", "C"]

const TAKES: = {
	"_order_men_to": true, "_order_direct": true, "_order_plan": true, "_order_attack": true, "_order_secure": true, 
	"_order_vehicles_to": true, "direct_throw": true, "direct_suppress": true, "direct_cease": true, "direct_posture": true, 
	"direct_rule": true, "direct_field": true, "direct_field_clear": true, "direct_get_him": true, "direct_bound": true, 
	"direct_breach": true, "direct_blow": true, "hull_pop": true, "hull_shell": true, "hull_cease": true, 
}

var cl = null
var codes: Array = [[], [], []]

var armed: = -1
var replaying: = false
var fired: = 0
var _plates: Array = []


func _init(layer) -> void :
	cl = layer



func take(fn: String, args: Array) -> bool:
	if armed < 0 or replaying or cl.net_mouse != null or not TAKES.has(fn):
		return false
	codes[armed].append({"fn": fn, "args": args.duplicate(), "men": cl.selected_men.duplicate(), 
		"hulls": cl.selected_vehicles.duplicate(), "at": _point_of(args)})
	_sync_plates()
	cl._note_now("%s: %d" % [LETTERS[armed], codes[armed].size()])
	return true


static func _point_of(args: Array) -> Vector3:
	for a in args:
		if a is Vector3 and a.is_finite() and a.y > -500.0 and a.length_squared() > 0.001:
			return a
	return Vector3.INF



func press(i: int) -> void :
	if i < 0 or i >= codes.size():
		return
	if armed == i:
		armed = -1
	elif codes[i].is_empty():
		armed = i
		cl._end_placing()
	else:
		fire(i)



func wheel() -> void :
	if armed >= 0:
		armed = -1
		return
	for i in codes.size():
		if not codes[i].is_empty():
			fire(i)
			return
	press(0)


func clear(i: int) -> void :
	if i < 0 or i >= codes.size():
		return
	codes[i] = []
	if armed == i:
		armed = -1
	_sync_plates()



func go_next() -> bool:
	for i in codes.size():
		if i != armed and not codes[i].is_empty():
			fire(i)
			return true
	return false



func fire(i: int) -> void :
	var list: Array = codes[i]
	codes[i] = []
	if armed == i:
		armed = -1
	var keep_men: Array = cl.selected_men.duplicate()
	var keep_hulls: Array = cl.selected_vehicles.duplicate()
	replaying = true
	for e: Dictionary in list:
		var men: Array = (e.men as Array).filter( func(m): return is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead and not m.body.downed)
		var hulls: Array = (e.hulls as Array).filter( func(v): return is_instance_valid(v) and not v.dead)
		if men.is_empty() and hulls.is_empty():
			continue
		cl.selected_men = men
		cl.selected_vehicles = hulls
		if Net.puppet():
			cl._net_send(e.fn, e.args)
		else:
			cl._with_hand(Callable(cl, e.fn), e.args)
	replaying = false
	cl.selected_men = keep_men
	cl.selected_vehicles = keep_hulls
	fired += 1
	_sync_plates()
	cl._note_now("GO %s" % LETTERS[i])
	cl._say(RadioChatter.Act.ATTACK)



func summary() -> Array:
	var out: Array = []
	for i in codes.size():
		out.append([codes[i].size(), armed == i])
	return out


func any() -> bool:
	return armed >= 0 or not (codes[0].is_empty() and codes[1].is_empty() and codes[2].is_empty())



func draw(im: ImmediateMesh) -> void :
	if not any():
		return
	for i in codes.size():
		for e: Dictionary in codes[i]:
			var at: Vector3 = e.at
			if at == Vector3.INF:
				continue
			cl._line_begin(im)
			cl._ring(im, Vector3(at.x, at.y + 0.1, at.z), 0.8, Color(Dossier.GOLD, 0.85))
			cl._ring(im, Vector3(at.x, at.y + 0.1, at.z), 0.72, Color(Dossier.GOLD, 0.35))
			for m in e.men:
				if is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
					im.surface_set_color(Color(Dossier.GOLD, 0.05))
					im.surface_add_vertex(m.body.global_position + Vector3.UP * 0.08)
					im.surface_set_color(Color(Dossier.GOLD, 0.4))
					im.surface_add_vertex(Vector3(at.x, at.y + 0.1, at.z))



func _sync_plates() -> void :
	var want: Array = []
	for i in codes.size():
		for e: Dictionary in codes[i]:
			if e.at != Vector3.INF:
				want.append([LETTERS[i], e.at])
	while _plates.size() < want.size():
		var l: = Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.fixed_size = true
		l.pixel_size = 0.0011
		l.font_size = 22
		l.outline_size = 6
		l.outline_modulate = Color(0.0, 0.0, 0.0, 0.6)
		l.modulate = Dossier.GOLD_HI
		if Dossier.caps_font != null:
			l.font = Dossier.caps_font
		cl.game.add_child(l)
		_plates.append(l)
	for k in _plates.size():
		var l: Label3D = _plates[k]
		if k < want.size():
			l.text = want[k][0]
			l.global_position = (want[k][1] as Vector3) + Vector3.UP * 0.9
			l.visible = true
		else:
			l.visible = false
