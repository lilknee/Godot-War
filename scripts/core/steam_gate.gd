class_name SteamGate
extends CanvasLayer





























const OPEN: = 0
const REFUSED: = 1
const NO_CLIENT: = 2
const TOO_OLD: = 3
const NO_LIBRARY: = -1

const NOT_STAGED: = -9


var answer_code: = REFUSED



static func stands_over(args: PackedStringArray, template: bool, tester: bool, devflags: bool, headless: bool) -> bool:
	if args.has("--nosteamgate"):
		return false
	if args.has("--steamgate") or staged(args) != NOT_STAGED:
		return true
	if headless:
		return false
	return template and tester and not devflags



static func applies() -> bool:
	return stands_over(UserArgs.args, OS.has_feature("template"), OS.has_feature("tester"), 
		OS.has_feature("devflags"), DisplayServer.get_name() == "headless")



static func staged(args: PackedStringArray) -> int:
	for a: String in args:
		if a.begins_with("--steamgateshut="):
			return int(a.get_slice("=", 1))
	return NOT_STAGED




static func answer(g: Node) -> int:
	var st: = staged(UserArgs.args)
	if st != NOT_STAGED:
		return st
	if SteamLink.i != null and is_instance_valid(SteamLink.i) and SteamLink.i.on:
		return OPEN
	var link: SteamLink = null
	if g != null:
		link = g.get_node_or_null(^"SteamLink") as SteamLink
	if link == null:
		return NO_LIBRARY
	if link.on:
		return OPEN
	return link.status if link.status != OPEN else REFUSED



static func word(a: int) -> String:
	if a == OPEN:
		return "on"
	if a == NO_CLIENT:
		return "no client"
	if a == TOO_OLD:
		return "too old"
	if a == NO_LIBRARY:
		return "no library"
	return "refused"



static func steam_title() -> String:
	var app: = SteamLink.app_id()
	if app == SteamLink.DEMO_APP_ID:
		return "Defilade Demo"
	if app == SteamLink.PLAYTEST_APP_ID:
		return "Defilade Playtest"
	return "Defilade"




static func notice_words(a: int, title: String) -> PackedStringArray:
	var head: = "%s starts from Steam." % title
	var body: = ""
	if a == NO_CLIENT:
		body = "Steam is not running.\nOpen Steam, then start %s from your library." % title
	elif a == TOO_OLD:
		body = "Steam needs an update.\nRestart Steam, then start %s from your library." % title
	else:
		body = "Steam could not confirm this copy.\nStart %s from the Steam library of the account that has it." % title
	return PackedStringArray([head, body])




static func lets_through(a: int, args: PackedStringArray, said: = "") -> bool:
	if args.has("--oldsteamgate"):
		return false
	if a == TOO_OLD:
		return true






	return a == REFUSED and names_missing_part(said) and not args.has("--oldsteampart")




static func names_missing_part(said: String) -> bool:
	var re: = RegEx.create_from_string("^no\\s*steam[a-z0-9_]*[0-9]")
	return re.search(said.strip_edges().to_lower()) != null




static func shut(g: Node) -> bool:
	if not applies():
		return false
	var a: = answer(g)
	var w: = word(a)
	var app: = SteamLink.app_id()
	if a == OPEN:
		print("[gate] open: Steam has this account's copy (app %d)" % app)
		SentryReport.steam_gate(w, false, "")
		return false






	if lets_through(a, UserArgs.args, _said(g)):

		var w_old: = word(TOO_OLD)
		var why_old: = "%s, app %d%s: played on" % [w_old, app, _verbal(g)]
		print("[gate] Steam too old: played on (%s)" % why_old)
		SentryReport.steam_gate(w_old, false, why_old)
		return false
	var why: = "%s, app %d%s" % [w, app, _verbal(g)]
	print("[gate] shut: %s" % why)
	SentryReport.steam_gate(w, true, why)
	var n: = SteamGate.new()
	n.answer_code = a
	g.add_child(n)
	return true



static func _verbal(g: Node) -> String:
	var said: = _said(g)
	if said == "":
		return ""
	return ": " + said.left(160)



static func _said(g: Node) -> String:
	for s: String in UserArgs.args:
		if s.begins_with("--steamgatesaid="):
			return s.substr(s.find("=") + 1)
	if g == null:
		return ""
	var link: = g.get_node_or_null(^"SteamLink") as SteamLink
	if link == null:
		return ""
	return link.verbal


func _ready() -> void :
	name = "SteamGate"
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg: = ColorRect.new()
	bg.color = Color(0.04, 0.05, 0.07, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var centre: = CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_child(centre)
	var box: = VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centre.add_child(box)
	var words: = notice_words(answer_code, steam_title())
	box.add_child(_line(words[0], MenuStyle.font(600, 21), MenuStyle.SIZE_ITEM, MenuStyle.INK))
	var body: = _line(words[1], MenuStyle.font(400, 15), MenuStyle.SIZE_VALUE, MenuStyle.DIM)

	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(640, 0)
	box.add_child(body)
	var gap: = Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(gap)
	box.add_child(_line("PRESS ANY KEY TO QUIT", MenuStyle.font(500, 14, 1.5), MenuStyle.SIZE_HINT, MenuStyle.MUTE))


static func _line(text: String, f: Font, size: int, ink: Color) -> Label:
	var l: = Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", ink)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



func _input(e: InputEvent) -> void :
	var key: = e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo
	var click: = e is InputEventMouseButton and (e as InputEventMouseButton).pressed
	if key or click:
		get_viewport().set_input_as_handled()
		get_tree().quit()
