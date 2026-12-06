class_name TopRow
extends RefCounted



























static var on: bool = not UserArgs.args.has("--oldtoprow")
static var wrap_on: bool = not UserArgs.args.has("--oldrowwrap")


const INSET: = 12.0
const GAP: = 6.0

const CHIP_H: = 24.0
const LINE2: = INSET + CHIP_H + GAP


const MENU: = 0

const LAB_HIDE: = 5
const VOICE: = 10
const TUTORIAL: = 20
const TIPS: = 30
const CONTROLS: = 40
const TEAMS: = 50

const SANDBOX: = 60
const PAUSE: = 80


static var _chips: Array = []

static var _after: Array = []

static var _fences: Array = []

static var _end_was: = -1.0
static var _joined: = 0
static var _asked: = false




static func join(c: Control, rank: int, moved: = Callable()) -> void :
	if not on or c == null or not is_instance_valid(c):
		return
	for e: Array in _chips:
		if is_instance_valid(e[2]) and e[2] == c:
			return
	_joined += 1
	_chips.append([rank, _joined, c, moved])
	_chips.sort_custom( func(a: Array, b: Array) -> bool:
		return int(a[0]) < int(b[0]) or (int(a[0]) == int(b[0]) and int(a[1]) < int(b[1])))
	var again: = Callable(TopRow, "ask")
	c.visibility_changed.connect(again)
	c.resized.connect(again)
	c.tree_entered.connect(again)
	c.tree_exited.connect(again)

	var layer: = c.get_canvas_layer_node() if c.is_inside_tree() else null
	if layer != null and not layer.visibility_changed.is_connected(again):
		layer.visibility_changed.connect(again)
	lay()




static func follows(c: Node, moved: = Callable()) -> void :
	var k: = 0
	while k < _after.size():
		if is_instance_valid(_after[k][0]) and _after[k][0] != c:
			k += 1
		else:
			_after.remove_at(k)
	if c != null and is_instance_valid(c):
		_after.append([c, moved])




static func fence(c: Control) -> void :
	if not on or c == null or not is_instance_valid(c):
		return
	var k: = 0
	while k < _fences.size():
		if not is_instance_valid(_fences[k]):
			_fences.remove_at(k)
		elif _fences[k] == c:
			return
		else:
			k += 1
	_fences.append(c)
	var again: = Callable(TopRow, "ask")
	c.visibility_changed.connect(again)
	c.item_rect_changed.connect(again)
	c.tree_entered.connect(again)
	c.tree_exited.connect(again)
	ask()



static func ask() -> void :
	if _asked:
		return
	var tree: = Engine.get_main_loop() as SceneTree
	if tree == null:
		lay()
		return
	_asked = true


	var again: = Callable(TopRow, "lay")
	if not tree.process_frame.is_connected(again):
		tree.process_frame.connect(again, CONNECT_ONE_SHOT)



static func lay() -> void :
	_asked = false
	var up: Array = []
	var k: = 0
	while k < _chips.size():
		var e: Array = _chips[k]
		var c = e[2]
		if not is_instance_valid(c):
			_chips.remove_at(k)
			continue
		k += 1
		var chip: = c as Control
		if chip.is_inside_tree() and chip.is_visible_in_tree():
			up.append(e)
	var limit: = _limit(up)
	var x: = INSET
	var y: = INSET
	for e: Array in up:
		var chip: = e[2] as Control

		if y == INSET and x > INSET and x + chip.size.x > limit:
			x = INSET
			y = LINE2
		var at: = Vector2(x, y)
		if not chip.global_position.is_equal_approx(at):
			chip.global_position = at
			var moved: Callable = e[3]
			if moved.is_valid():
				moved.call()
		x += chip.size.x + GAP
	var now: = end()
	if not is_equal_approx(now, _end_was):
		_end_was = now
		for f: Array in _after:
			var moved: Callable = f[1]
			if is_instance_valid(f[0]) and moved.is_valid():
				moved.call()




static func _limit(up: Array) -> float:
	if not wrap_on or up.size() < 2 or _fences.is_empty():
		return INF
	var first: = up[0][2] as Control
	var start: = INSET + first.size.x
	var limit: = INF
	for f in _fences:
		if not is_instance_valid(f):
			continue
		var c: = f as Control
		if not c.is_inside_tree() or not c.is_visible_in_tree():
			continue
		var r: = c.get_global_rect()
		if r.position.y < INSET + CHIP_H and r.end.y > INSET and r.position.x > start:
			limit = minf(limit, r.position.x - GAP)
	return limit



static func end() -> float:
	var x: = INSET
	for e: Array in _chips:
		var c = e[2]
		if not is_instance_valid(c):
			continue
		var chip: = c as Control
		if chip.is_inside_tree() and chip.is_visible_in_tree() and chip.global_position.y < LINE2 - 1.0:
			x = maxf(x, chip.global_position.x + chip.size.x)
	return x





static func bottom() -> float:
	var y: = 0.0
	for e: Array in _chips:
		var c = e[2]
		if is_instance_valid(c) and (c as Control).is_inside_tree() and (c as Control).is_visible_in_tree():
			y = maxf(y, (c as Control).global_position.y + (c as Control).size.y)
	return y



static func showing() -> Array:
	var out: Array = []
	for e: Array in _chips:
		var c = e[2]
		if is_instance_valid(c) and (c as Control).is_inside_tree() and (c as Control).is_visible_in_tree():
			out.append(c)
	return out
