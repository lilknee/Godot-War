class_name UnitRoster
extends CanvasLayer























const REFRESH: = 0.25

const LEFT: = 18.0
const TOP: = 66.0
const ROOM: = 348.0
const STEP: = Vector2(47.0, 40.0)
const KIND_GAP: = 7.0

const ROWS_MOST: = 4
const DOUBLE_MS: = 380








static var lorries_off: = not UserArgs.args.has("--oldlorrylist")

var command: Node = null

var marks: Node = null

var _root: Control = null
var _items: Array = []
var _t: = 0.0

var rows: = 0
var folded: = false


class _Item:
	extends Control
	var bar = null
	var e: = {}

	var units: Array = []
	var sig: = []
	var hot: = false
	var _last_click: = -100000
	var _turn: = 0

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(ev: InputEvent) -> void :
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed\
		and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var now: = Time.get_ticks_msec()
			var again: bool = now - _last_click < int(bar.DOUBLE_MS)
			_last_click = now
			bar.picked(self, (ev as InputEventMouseButton).shift_pressed, again)
			accept_event()
		elif ev is InputEventMouseMotion and not hot:
			hot = true
			queue_redraw()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hot:
			hot = false
			queue_redraw()

	func _draw() -> void :
		if bar == null or bar.marks == null or e.is_empty():
			return

		draw_set_transform(Vector2(size.x * 0.5, size.y), 0.0, Vector2.ONE)
		bar.marks.paint_on(self, e, hot)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _ready() -> void :

	if not UserArgs.args.has("--oldmarkinterp"):
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	layer = 10
	_root = Control.new()
	_root.name = "Roster"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)


func _process(delta: float) -> void :
	var ok: = _allowed()
	if marks != null and is_instance_valid(marks):
		marks.list_up = ok
	_t -= delta
	if _t > 0.0:
		return
	_t = REFRESH
	_root.visible = ok
	if ok:
		_rebuild()



func used_rect() -> Rect2:
	var r: = Rect2()
	if _root == null or not _root.visible:
		return r
	for it in _items:
		var k: = it as Control
		if k == null or not is_instance_valid(k) or not k.visible:
			continue
		var tr: = Rect2(k.position, k.size)
		r = r.merge(tr) if r.has_area() else tr
	return r


func _allowed() -> bool:
	if command == null or not is_instance_valid(command) or marks == null or not is_instance_valid(marks):
		return false
	var g = command.game
	if g == null or g.hud == null or not g.hud.ui_on or command.spectating:
		return false
	if bool(g.get("match_over")) or SpeechBubbles.menu_up(g):
		return false
	return true




static func left_out(e: Dictionary) -> bool:
	return lorries_off and int(e.get("kind", -1)) == Vehicle.Kind.TRUCK and int(e.get("group", 0)) <= 0\
	and not bool(e.get("load", false))




func entries(fold: Dictionary = {}) -> Array:
	var out: Array = []
	var groups: = {}
	var kinds: = {}
	for e in marks.ours:
		if not bool(e.get("mine", false)) or left_out(e):
			continue
		var gid: = int(e.get("group", 0))
		if gid > 0:
			if not groups.has(gid):
				groups[gid] = []
				out.append({"_group": gid})
			(groups[gid] as Array).append(e)
			continue
		var kk: = "%s|%d" % [e.fig, int(e.kind)]
		if fold.has(kk):
			if not kinds.has(kk):
				kinds[kk] = []
				out.append({"_kind": kk})
			(kinds[kk] as Array).append(e)
			continue
		out.append(e)
	var done: Array = []
	for e in out:
		if e.has("_group"):
			done.append(_many(groups[int(e._group)], false))
		elif e.has("_kind"):
			var list: Array = kinds[String(e._kind)]
			done.append(_many(list, true) if list.size() > 1 else list[0])
		else:
			done.append(e)
	done.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.order) != int(b.order):
			return int(a.order) < int(b.order)
		var ak: = int(a.key) if int(a.key) > 0 else 99
		var bk: = int(b.key) if int(b.key) > 0 else 99
		if ak != bk:
			return ak < bk
		return int(a.id) < int(b.id))
	return done




func _many(list: Array, is_fold: bool) -> Dictionary:
	var first: Dictionary = list[0]
	var tally: = {}
	var lead: Dictionary = first
	for e in list:
		var kk: = "%s|%d" % [e.fig, int(e.kind)]
		tally[kk] = int(tally.get(kk, 0)) + 1
		if int(tally[kk]) > int(tally.get("%s|%d" % [lead.fig, int(lead.kind)], 0)):
			lead = e
	var out: Dictionary = lead.duplicate()
	var total: = 0.0
	var held: = true
	var tone: = 0
	var key: = 0
	for e in list:
		total += float(e.str)
		held = held and bool(e.held)
		tone = maxi(tone, int(e.tone))
		if int(e.key) > 0 and not is_fold:
			key = int(e.key)
	out["str"] = total / float(list.size())
	out["held"] = held
	out["tone"] = tone
	out["key"] = key
	out["units"] = list
	if is_fold:
		out["more"] = list.size()
	else:
		out["count"] = list.size()
	return out


func _rebuild() -> void :

	var fold: = {}
	var list: Array = entries(fold)
	var spots: Array = _layout(list)
	var guard: = 0
	while rows > ROWS_MOST and guard < 24:
		guard += 1
		var tally: = {}
		for e in list:
			if e.has("units") or int(e.get("group", 0)) > 0:
				continue
			var kk: = "%s|%d" % [e.fig, int(e.kind)]
			tally[kk] = int(tally.get(kk, 0)) + 1
		var best: = ""
		var best_n: = 1
		for kk in tally:
			if int(tally[kk]) > best_n:
				best = kk
				best_n = int(tally[kk])
		if best == "":
			break
		fold[best] = true
		list = entries(fold)
		spots = _layout(list)
	folded = not fold.is_empty()
	while _items.size() < list.size():
		var it: = _Item.new()
		it.bar = self
		it.size = marks.PLATE
		it.material = marks.blend()
		it.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_root.add_child(it)
		_items.append(it)
	while _items.size() > list.size():
		(_items.pop_back() as Control).queue_free()
	for i in list.size():
		var it: _Item = _items[i]
		var e: Dictionary = list[i]
		it.position = spots[i]
		it.units = e.get("units", [])
		var sg: Array = marks.signature(e)
		sg.append(marks.sheet)
		if sg != it.sig:
			it.sig = sg
			it.e = e
			it.queue_redraw()
		else:
			it.e = e






static var beside_on: bool = not UserArgs.args.has("--oldlistunder")


func _left() -> float:
	var x: = LEFT
	if not beside_on or command == null or not is_instance_valid(command):
		return x
	var g = command.get("game")
	var sb = g.get("sandbox") if g != null and is_instance_valid(g) else null
	if sb == null or not is_instance_valid(sb):
		return x
	var build = sb.get("build")
	for p in [sb.get("_tray"), build.get("panel") if build != null and is_instance_valid(build) else null]:
		if p is Control and is_instance_valid(p) and (p as Control).is_visible_in_tree():
			var r: = (p as Control).get_global_rect()
			if r.position.x < LEFT + ROOM and r.end.y > TOP:
				x = maxf(x, r.end.x + 12.0)
	return x




func _layout(list: Array) -> Array:
	var out: Array = []

	var left: = _left()
	var x: = left
	var y: = TOP
	var was_hull: = false
	var last: = ""
	var n: = 1
	for e in list:
		var hull: bool = int(e.kind) >= 0
		var kk: = "%s|%d" % [e.fig, int(e.kind)]
		if hull and not was_hull and x > left:
			x = left
			y += STEP.y
			n += 1
		elif last != "" and kk != last and x > left:
			x += KIND_GAP
		if x + marks.PLATE.x > left + ROOM:
			x = left
			y += STEP.y
			n += 1
		was_hull = hull
		last = kk
		out.append(Vector2(x, y))
		x += STEP.x
	rows = n if not list.is_empty() else 0
	return out




func picked(it: _Item, additive: bool, again: bool) -> void :
	if command == null or not is_instance_valid(command):
		return
	var list: Array = it.units if not it.units.is_empty() else [it.e]
	var squads: Array = []
	var hulls: Array = []
	for e in list:
		var sq = e.get("sq")
		var v = e.get("hull")
		if sq != null and is_instance_valid(sq):
			squads.append(sq)
		elif v != null and is_instance_valid(v):
			hulls.append(v)
	if squads.is_empty() and hulls.is_empty():
		return
	var look_i: = 0
	if again:
		look_i = it._turn % (squads.size() + hulls.size())
		it._turn += 1
	else:
		it._turn = 0
	command.hold_units(squads, hulls, additive, look_i if again else -1)
	_t = 0.0
