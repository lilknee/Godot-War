class_name ManPick
extends RefCounted






















static var on: = not UserArgs.args.has("--oldshiftclick")


static var picks: = 0
static var let_go: = 0




static func click(cl, at: Vector2) -> bool:
	if not on or cl == null or not cl.squad_click():
		return false


	var marks = cl.get("_unit_marks")
	if marks != null and is_instance_valid(marks) and not Input.is_key_pressed(KEY_ALT):
		var hit: Dictionary = marks.at(at)
		if not hit.is_empty():
			var hv = hit.get("hull")
			if hv != null and is_instance_valid(hv) and bool(hit.get("mine", false)):
				hull(cl, hv)
			else:
				cl._pick_mark(hit, true)
			return true
	var m = cl._man_under_mouse()
	if m != null:
		man(cl, m)
		return true
	var v = cl._vehicle_under_mouse()
	if v != null:
		hull(cl, v)
		return true
	return false



static func man(cl, m) -> void :
	if m == null or not is_instance_valid(m):
		return
	cl._prune_selection()
	cl.squad_held = false
	if cl.selected_men.has(m):
		if not _in_whole(cl, m):
			cl.selected_men.erase(m)
			let_go += 1
			cl._follow_selection()
			return
		_break_squads(cl)
	if not cl.selected_men.has(m):
		cl.selected_men.append(m)
	picks += 1
	cl._say(RadioChatter.Act.SELECT)
	cl._follow_selection()




static func hull(cl, v) -> void :
	if v == null or not is_instance_valid(v):
		return
	cl._prune_selection()
	cl.squad_held = false
	if cl.selected_vehicles.has(v):
		var own: = false
		for sq in whole_squads(cl):
			if (sq.hulls as Array).has(v):
				own = true
				break
		if not own:

			cl.selected_vehicles.erase(v)
			let_go += 1
			return
		_break_squads(cl)
	if not cl.selected_vehicles.has(v):
		cl.selected_vehicles.append(v)
	picks += 1
	cl._say(RadioChatter.Act.SELECT)
	cl._follow_selection()




static func whole_squads(cl) -> Array:
	var out: Array = []
	if cl.squads_on:
		out.append_array(cl.held_squads())
	var held: = {}
	for m in cl.selected_men:
		if is_instance_valid(m):
			held[m] = true
	var asked: = {}
	for m in cl.selected_men:
		if not is_instance_valid(m) or m.squad == null or not is_instance_valid(m.squad) or asked.has(m.squad):
			continue
		var sq: Squad = m.squad
		asked[sq] = true
		if out.has(sq) or (cl.squads_on and sq.formed):
			continue
		var all: = true
		for o in sq.alive():
			if cl._aboard_aircraft(o) or not cl._on_this_storey(o):
				continue
			if not held.has(o):
				all = false
				break
		if all:
			out.append(sq)
	return out




static func _in_whole(cl, m) -> bool:
	if m.squad == null or not is_instance_valid(m.squad):
		return false
	var sq: Squad = m.squad
	if not whole_squads(cl).has(sq):
		return false
	var n: = 0
	for o in cl.selected_men:
		if is_instance_valid(o) and o.squad == sq:
			n += 1
	if n >= 2:
		return true
	for v in sq.hulls:
		if is_instance_valid(v) and cl.selected_vehicles.has(v):
			return true
	return false



static func _break_squads(cl) -> void :
	for sq in whole_squads(cl):
		for o in cl.selected_men.duplicate():
			if is_instance_valid(o) and o.squad == sq:
				cl.selected_men.erase(o)
		for v in sq.hulls:
			cl.selected_vehicles.erase(v)
	cl._held_with.clear()



static func singles(cl) -> Array:
	var whole: Array = whole_squads(cl)
	var out: Array = []
	for m in cl.selected_men:
		if is_instance_valid(m) and (m.squad == null or not whole.has(m.squad)):
			out.append(m)
	return out
