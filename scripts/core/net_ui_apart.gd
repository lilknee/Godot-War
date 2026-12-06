class_name NetUiApart
extends NetPart

























var _reports: = 0
var _most: = 0
var _first: = ""





const STAY: = 8
var _brief: = 0
var _again: = 0
var _held: = ""






var _asked: = false


func _read() -> void :
	_asked = false
	if game == null or not is_instance_valid(game) or not game.is_inside_tree():
		return
	var root: = game.get_tree().root
	var over: = ScreenFit.overlaps(root, root.get_visible_rect())
	_reports += 1
	if over.is_empty() or _again > 0:
		return

	_held = "reading %d: %s" % [_reports, ScreenFit.said_pair(over[0])]
	for n in root.get_children():
		if n is ChatBox and (n as ChatBox).visible:
			_held += " || %s" % (n as ChatBox).room_said()
	_again = STAY
	var tree: = game.get_tree()
	if not tree.process_frame.is_connected(_stay):
		tree.process_frame.connect(_stay)



func _stay() -> void :
	_again -= 1
	if _again > 0:
		return
	var tree: = Engine.get_main_loop() as SceneTree
	if tree != null and tree.process_frame.is_connected(_stay):
		tree.process_frame.disconnect(_stay)
	if game == null or not is_instance_valid(game) or not game.is_inside_tree():
		return
	var root: = game.get_tree().root
	var over: = ScreenFit.overlaps(root, root.get_visible_rect())
	if over.is_empty():
		_brief += 1
		return
	_most = maxi(_most, over.size())
	if _first == "":
		_first = "%s || still there %d frames on: %s" % [_held, STAY, ScreenFit.said_pair(over[0])]


func test_report(r: Dictionary) -> void :
	if game == null or not is_instance_valid(game) or not game.is_inside_tree():
		return
	var root: = game.get_tree().root
	var view: = root.get_visible_rect()
	if not _asked:
		_asked = true
		game.get_tree().process_frame.connect(_read, CONNECT_ONE_SHOT)
	r["ui_reports"] = _reports
	r["ui_over_most"] = _most
	r["ui_over_brief"] = _brief
	r["ui_over_first"] = _first
	r["ui_row"] = _row()
	var chat: = _chat()
	r["ui_chat"] = [chat.position.x, chat.position.y, chat.size.x, chat.size.y] if chat.has_area() else []
	r["ui_view"] = [view.size.x, view.size.y]


func test_finish(last: Dictionary) -> int:
	if game == null or not is_instance_valid(game) or not game.is_inside_tree():
		return 0
	var fails: = 0
	var n: = int(last.get("ui_reports", 0))
	fails += ng._test_check(n > 0 and int(last.get("ui_over_most", -1)) == 0, 
		"UI APART: the joiner's screen, no part of the interface on another in any of its %d readings (%d for a moment, gone %d frames on)%s" % [n, 
		int(last.get("ui_over_brief", 0)), STAY, 
		"" if String(last.get("ui_over_first", "")) == "" else " -- " + String(last.get("ui_over_first", ""))])
	var root: = game.get_tree().root
	var over: = ScreenFit.overlaps(root, root.get_visible_rect())
	fails += ng._test_check(over.is_empty(), "UI APART: the host's screen, no part of the interface on another%s" % (
		"" if over.is_empty() else " -- " + ScreenFit.said_pair(over[0])))
	var row: Array = last.get("ui_row", [])
	var words: PackedStringArray = []
	var apart: = true
	var teams: = false
	var end: = - INF
	var line_y: = - INF
	for c: Array in row:
		words.append("%s %d-%d" % [String(c[0]), int(c[1]), int(c[2])])

		if absf(float(c[3]) - line_y) > 1.0:
			end = - INF
			line_y = float(c[3])
		if float(c[1]) < end + TopRow.GAP - 0.5:
			apart = false
		end = float(c[2])
		if String(c[0]).contains("TEAMS"):
			teams = true
	fails += ng._test_check(TopRow.on and teams and apart, 
		"UI APART: the joiner's corner row holds TEAMS, each chip a gap after the last (%s)" % " | ".join(words))
	var chat: Array = last.get("ui_chat", [])
	var view: Array = last.get("ui_view", [1600.0, 900.0])
	var inside: = chat.size() == 4 and float(chat[0]) >= 0.0 and float(chat[1]) >= 0.0\
	and float(chat[0]) + float(chat[2]) <= float(view[0]) and float(chat[1]) + float(chat[3]) <= float(view[1])
	fails += ng._test_check(inside, "UI APART: the chat's chip up on the joiner's screen, inside it (%s)" % str(chat))
	return fails



func _row() -> Array:
	var out: Array = []
	for c in TopRow.showing():
		var chip: = c as Control
		var r: = chip.get_global_rect()
		var nm: = String(chip.name)
		if chip is Button and (chip as Button).text != "":
			nm = (chip as Button).text
		elif chip.get_script() != null and chip.has_method("show_rows"):
			nm = "TEAMS"
		out.append([nm, r.position.x, r.end.x, r.position.y])
	return out



func _chat() -> Rect2:
	for n in game.get_tree().root.get_children():
		if n is ChatBox and (n as ChatBox).visible:
			return (n as ChatBox).chip_rect()
	return Rect2()
