class_name NetNoteTest
extends Node














static var on: = UserArgs.args.has("--nettest-skirmishnote")

var note: SkirmishNote = null


static func start(n: SkirmishNote) -> void :
	var p: = NetNoteTest.new()
	p.note = n
	p.name = "NetNoteTest"
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	n.add_child(p)


func _ready() -> void :
	_run()


func _secs(s: float) -> void :
	await get_tree().create_timer(s, true).timeout


func _say(ok: bool, who: String, what: String) -> void :
	print("[nettest] %s  %s: %s" % ["PASS" if ok else "FAIL", who, what])


func _run() -> void :
	await _secs(10.0)
	var who: = "joiner" if Net.is_client() else ("host" if Net.role == Net.Role.HOST else "single player")
	var g: Game = note.game
	var t: = 0.0
	while t < 30.0 and not note.is_open():
		var e: = InputEventKey.new()
		e.keycode = KEY_L
		e.physical_keycode = KEY_L
		e.pressed = true
		get_viewport().push_input(e)
		var up: = e.duplicate() as InputEventKey
		up.pressed = false
		get_viewport().push_input(up)
		await _secs(0.5)
		t += 0.5
	_say(note.is_open(), who, "L opens the skirmish's field note (%.1f s of presses)" % t)
	if not note.is_open():
		return
	var tree: = get_tree()
	var m0: = float(g._round_t)
	_say( not tree.paused, who, "...the match not stopped by it online, the glass not saying PAUSED")
	await _secs(2.0)
	var m1: = float(g._round_t)
	_say(note.is_open() and not tree.paused, who, 
		"...still open two seconds on and the match going on behind it (its clock %.1f s -> %.1f s)" % [m0, m1])
	var notes: = note.notes_path()
	var before: = 0
	if FileAccess.file_exists(notes):
		before = FileAccess.get_file_as_string(notes).strip_edges().split("\n").size()
	note.edit.text = "a %s's note in a network game" % who
	var enter: = InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	get_viewport().push_input(enter)
	await _secs(0.5)
	var lines: = FileAccess.get_file_as_string(notes).strip_edges().split("\n") if FileAccess.file_exists(notes)\
	else PackedStringArray()
	var rec = JSON.parse_string(lines[lines.size() - 1]) if lines.size() > before else null
	var how: = String((rec as Dictionary).get("how", "")) if rec is Dictionary else ""
	_say( not note.is_open() and rec is Dictionary and how.begins_with("joined" if who == "joiner" else "hosting"), 
		who, "...ENTER sends it into this machine's own notes file: \"%s\" (%s)" % [how, notes.get_file()])
	_say( not tree.paused, who, "...and the game still running after")
