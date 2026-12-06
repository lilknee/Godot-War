class_name ReplaysPage
extends VBoxContainer












const ROW_W: = 640.0
const VALUE_W: = 250.0

const MOST: = 40

var game: Game = null

var make_button: Callable
var join: Callable
var back: Callable
var _scroll: ScrollContainer = null
var _rows: VBoxContainer = null
var _note: Label = null
var _say: Label = null
var _fixed_h: = 0.0

var listed: Array[Dictionary] = []


func _init(g: Game, factory: Callable, joiner: Callable, back_cb: Callable) -> void :
	game = g
	make_button = factory
	join = joiner
	back = back_cb
	add_theme_constant_override("separation", 2)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void :
	add_child(MenuStyle.heading("Replays"))
	add_child(MenuStyle.gap(6))
	_note = MenuStyle.note("", MenuStyle.DIM, ROW_W)
	add_child(_note)
	add_child(MenuStyle.gap(10))
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.follow_focus = true
	_scroll.clip_contents = true
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_scroll)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 2)
	_rows.custom_minimum_size = Vector2(ROW_W, 0)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll.add_child(_rows)
	add_child(MenuStyle.gap(14))
	make_button.call(self, "BACK", back, true)
	_say = MenuStyle.note("", MenuStyle.ACCENT, ROW_W)
	_say.visible = false
	add_child(_say)
	refresh()



func refresh() -> void :
	if _rows == null:
		return
	for c in _rows.get_children():
		_rows.remove_child(c)
		c.queue_free()


	var ours: Array[Dictionary] = []
	for r in ReplayFile.list(ReplayRec.dir):
		var rh: Dictionary = r.get("head", {})
		if TesterMenu.DEMO_FRONT.replay_ok(rh):
			ours.append(r)
	listed = ours
	if listed.size() > MOST:
		listed.resize(MOST)
	var on: bool = game != null and is_instance_valid(game) and bool(game.get("record_replays"))
	if listed.is_empty():
		_note.text = ("No replays yet. Every single-player match you play is kept here, and you can watch it again."
			if on else "No replays yet. RECORD REPLAYS is off in OPTIONS, so no match is kept.")
	else:
		_note.text = ("Every single-player match you play is kept here, the newest %d. Press one to watch it." % ReplayRec.KEEP
			if on else "RECORD REPLAYS is off in OPTIONS: these are kept, no new match is. Press one to watch it.")
	var today: = Time.get_date_string_from_system()
	var yesterday: = Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400\
	+ _bias_s())
	for r in listed:
		var head: Dictionary = r.get("head", {})
		var b: = MenuStyle.option_row(what_of(head), when_of(head, today, yesterday) + " · " + length_of(r), 
			ROW_W)
		var v: = b.get_meta("value") as Label
		if v != null:
			v.offset_left = - VALUE_W - 14.0
		if int(head.get("protocol", -1)) != Net.PROTOCOL:
			MenuStyle.set_value(b, "OTHER BUILD · " + when_of(head, today, yesterday), MenuStyle.MUTE)
		b.pressed.connect(_watch.bind(String(r.get("path", ""))))
		join.call(_rows, b)
	say("")



static func what_of(head: Dictionary) -> String:
	var map: = String(head.get("map_words", ""))
	var mode: = String(head.get("mode_words", ""))
	if mode == "":
		var i: = MatchConfig.MODE_NAME.find(String(head.get("mode", "")))
		mode = String(ClipShare.MODE_WORD[i]) if ClipShare.MODE_WORD.has(i) else String(head.get("mode", "MATCH"))
	var out: = (map + " · " + mode) if map != "" and mode != "" else (map if map != "" else mode)
	return out.to_upper() if out != "" else "MATCH"



static func when_of(head: Dictionary, today: String, yesterday: String) -> String:
	var made: = String(head.get("made", ""))
	if made.length() < 16:
		return "?"
	var day: = made.substr(0, 10)
	var hm: = made.substr(11, 5)
	if day == today:
		return "TODAY " + hm
	if day == yesterday:
		return "YESTERDAY " + hm
	const MONTHS: = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
	var m: = clampi(int(made.substr(5, 2)) - 1, 0, 11)
	return "%d %s %s" % [int(made.substr(8, 2)), MONTHS[m], hm]




static func length_of(r: Dictionary) -> String:
	var s: = float(r.get("war_s", -1.0))
	if s >= 0.0:
		var n: = int(roundf(s))
		if n >= 3600:
			return "%d:%02d:%02d" % [n / 3600, (n / 60) % 60, n % 60]
		return "%d:%02d" % [n / 60, n % 60]
	var head: Dictionary = r.get("head", {})
	var made: = String(head.get("made", ""))
	if made == "":
		return "?"
	var began: = int(Time.get_unix_time_from_datetime_string(made)) - _bias_s()
	var mins: = maxi(1, int(roundf(float(int(r.get("modified", began)) - began) / 60.0)))
	return "ABOUT %d MIN" % mins



static func _bias_s() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0)) * 60


func _watch(file: String) -> void :

	if ReplayPlay.active:
		return
	var why: = ReplayPlay.watch(game, file)
	if why != "":
		say("THIS REPLAY CANNOT BE PLAYED: %s" % why.to_upper())
		print("[replays] %s: %s" % [file.get_file(), why])
	else:
		say("LOADING THE REPLAY ...")


func say(t: String) -> void :
	if _say == null:
		return
	_say.text = t
	_say.visible = t != ""



func fit(room: float) -> void :
	if _scroll == null or _rows == null:
		return
	var others: = 0.0
	var n: = 0
	for c in get_children():
		if c == _scroll or not (c is Control) or not (c as Control).visible:
			continue
		others += (c as Control).get_combined_minimum_size().y
		n += 1
	others += float(get_theme_constant("separation")) * float(n)
	var want: = _rows.get_combined_minimum_size().y
	ScreenFit.resize(_scroll, Vector2(ROW_W, clampf(want, 0.0, maxf(60.0, room - others))))
