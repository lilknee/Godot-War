class_name SandboxBuild
extends Node








































static var enabled: bool = not UserArgs.args.has("--nosandboxbuild")

static var deploy_on: bool = not UserArgs.args.has("--nodeploybuild")

const DEPLOY_KEYS: = [KEY_ESCAPE, KEY_BRACKETLEFT, KEY_BRACKETRIGHT, KEY_COMMA, KEY_PERIOD, KEY_SEMICOLON, KEY_BACKSPACE, 
	KEY_DELETE]

const CFG: = "user://sandbox_build.cfg"

static var persist: = true
static var _instant: = -1

static var host_instant: = -1







static var old_chunks: bool = UserArgs.args.has("--sbuildchunks=old")
const STROKE_CHUNK: = 3
static var LINE_CHUNK: int = 6 if old_chunks else 12










static var by_chunk: bool = not SpeedSwitch.old("buildchunks")

const CHUNK_MAX: = 12
static var JOB_CHUNK: int = 1 if old_chunks else 8

const PASS_S: = 0.5

var sb: Sandbox = null
var game: Game = null
var panel: SandboxBuildPanel = null
var _layer: CanvasLayer = null

var _kept: = {}
var _kept_for: Object = null
var _seen: = -1
var _pass_t: = 0.0

var built: = 0
var batches: = 0



static func instant() -> bool:
	if _instant < 0:
		_instant = 1
		var cf: = ConfigFile.new()
		if PlainVar.load_config(cf, CFG) == OK:
			_instant = 1 if bool(cf.get_value("build", "instant", true)) else 0
	return _instant == 1



static func set_instant(on: bool) -> void :
	_instant = 1 if on else 0
	if not persist:
		return
	var cf: = ConfigFile.new()
	PlainVar.load_config(cf, CFG)
	cf.set_value("build", "instant", on)
	cf.save(CFG)



static func shown() -> bool:
	if Net.puppet():
		return host_instant == 1
	return instant()



static func takes(meta: Dictionary) -> bool:
	return not (meta.has("repair") or meta.has("fob") or meta.has("facility"))


func setup(s: Sandbox) -> void :
	sb = s
	game = s.game
	name = "SandboxBuild"
	if not enabled:
		return
	_layer = CanvasLayer.new()
	_layer.name = "SandboxBuildUI"

	_layer.layer = 20
	_layer.visible = false
	add_child(_layer)
	panel = SandboxBuildPanel.new()
	panel.build = self
	panel.visible = false
	_layer.add_child(panel)




func can_build() -> bool:
	if not enabled or sb == null or game == null or game.cfg == null:
		return false
	if not sb.fighting():
		return deploy_on and not game.cfg.spectator and ( not Net.puppet() or sb.joiner_hands())
	var cl = game.command
	if cl == null or not is_instance_valid(cl):
		return false
	return not bool(cl.get("orders_only")) and not bool(cl.get("spectating"))


func panel_shown() -> bool:
	return panel != null and _layer != null and _layer.visible



func show_panel(on: bool) -> void :
	if panel == null or _layer == null:
		return
	if on and not can_build():
		on = false

	if on and not sb.fighting() and not _deploy_layer():
		on = false
	if on and sb.fighting() and sb.tray_shown():
		sb.show_tray(false)

	if on and not sb.fighting() and not sb.tool.is_empty():
		sb.arm({})
	var was: = _layer.visible
	_layer.visible = on
	panel.visible = on
	if was and not on:
		var cl = game.command
		if cl != null and is_instance_valid(cl) and bool(cl.get("build_mode")):
			cl.cancel_build()
	panel.refresh()
	if sb.mind != null and is_instance_valid(sb.mind):
		sb.mind._place()

	if not sb.fighting():
		sb._refresh()
		sb._draw()




func _unhandled_key_input(e: InputEvent) -> void :
	if panel == null or not (e is InputEventKey) or not e.pressed or e.echo:
		return

	if ChatBox.typing or PlayLog.typing or (sb.note != null and sb.note.is_open()):
		return
	var k: = e as InputEventKey
	if k.keycode == KEY_B and not k.is_command_or_control_pressed() and not k.alt_pressed and not k.shift_pressed:
		if not can_build():
			return
		show_panel( not panel_shown())
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_ESCAPE and panel_shown():
		var cl = game.command
		if cl != null and is_instance_valid(cl) and bool(cl.get("build_mode")):
			return
		show_panel(false)
		get_viewport().set_input_as_handled()



func toggle_instant() -> void :
	if Net.puppet():
		return
	set_instant( not instant())
	_seen = -1
	_pass_t = 0.0
	if panel != null:
		panel.refresh()





func _deploy_layer() -> bool:
	var cl = game.command
	if cl == null or not is_instance_valid(cl):
		game._sandbox_command()
		cl = game.command
		if Net.puppet():
			SandboxNet.send(game, SandboxNet.LAYER, [])
	if cl == null or not is_instance_valid(cl) or bool(cl.get("orders_only")) or bool(cl.get("spectating")):
		return false
	if not sb.fighting():
		_hold_battle_ui(cl, true)
		_follow_side(cl)
	return true



func host_layer() -> void :
	if not enabled or sb == null or sb.fighting() or Net.puppet():
		return
	var cl = game.command
	if cl == null or not is_instance_valid(cl):
		game._sandbox_command()
		cl = game.command
		if cl != null and is_instance_valid(cl):
			_hold_battle_ui(cl, true)
			_follow_side(cl)



func _hold_battle_ui(cl, hold: bool) -> void :
	var gd = cl.get("_guide")
	if gd != null and is_instance_valid(gd) and gd is CanvasLayer:
		(gd as CanvasLayer).visible = not hold
		(gd as CanvasLayer).process_mode = Node.PROCESS_MODE_DISABLED if hold else Node.PROCESS_MODE_INHERIT



func _follow_side(cl) -> void :
	if Net.puppet() or sb.fighting():
		return
	var t: = clampi(sb.side, 0, game.cfg.teams - 1)
	if int(cl.team) != t:
		if bool(cl.get("build_mode")):
			cl.cancel_build()
		cl.team = t
		cl.force = 0



func on_fight() -> void :
	var cl = game.command if game != null else null
	if cl == null or not is_instance_valid(cl):
		return
	cl.team = game.player_team
	cl.force = game.player_force
	_hold_battle_ui(cl, false)
	if panel != null and panel_shown():
		panel.refresh()



func layer_busy() -> bool:
	var cl = game.command if game != null else null
	return cl != null and is_instance_valid(cl) and bool(cl.get("build_mode"))




static func deploy_gate(cl, e: InputEvent) -> bool:
	var g = cl.get("game")
	var sbx = g.get("sandbox") if g != null else null
	if sbx == null or not is_instance_valid(sbx) or sbx.fighting():
		return false
	if not bool(cl.get("build_mode")):
		return true
	if e is InputEventKey:
		return not ((e as InputEventKey).keycode in DEPLOY_KEYS)
	return false


func _process(delta: float) -> void :
	if sb == null or game == null:
		return

	if not sb.fighting() and game.command != null and is_instance_valid(game.command):
		_follow_side(game.command)
	if panel != null and panel_shown():
		if not can_build():
			show_panel(false)
		else:
			panel.tick(delta)
	if not enabled or game == null or sb == null or Net.puppet():
		return
	var tr = game.trench
	if tr == null or not is_instance_valid(tr):
		return

	if tr != _kept_for:
		_kept_for = tr
		_kept = {}
		for c in tr.works:
			_kept[c] = true
		_seen = tr.works.size()
	if not instant():
		return
	_pass_t -= delta
	var n: int = tr.works.size()
	if n == _seen and _pass_t > 0.0:
		return
	_pass_t = PASS_S
	_seen = n
	finish_staked(tr)



func finish_staked(tr) -> int:
	var t0: int = game._prof_begin() if game.has_method("_prof_begin") else 0
	var strokes: = {}
	var lines: = {}
	var pits: = {}
	var jobs: = {}
	var single: Array = []
	for c: Vector2i in tr.works:
		if _kept.has(c):
			continue
		var w: Dictionary = tr.works[c]
		if w.has("owed") or w.has("halt"):
			continue
		var meta: Dictionary = w.get("meta", {})
		if not takes(meta):
			continue
		if meta.has("stroke"):
			_group(strokes, int(meta.get("stroke", 0)), int(meta.get("section", 0)), c)
		elif meta.has("line"):
			_group(lines, int(meta.get("line", 0)), int(meta.get("section", 0)), c)
		elif meta.has("pit"):
			_group(pits, int(meta.get("pit", 0)), 0, c)
		elif meta.has("job") and JOB_CHUNK > 1:
			_group(jobs, String(meta.get("job", "")).hash(), c.x * 4096 + c.y, c)
		else:
			single.append(c)
	var n: = 0
	if by_chunk and not strokes.is_empty() and tr.get("runs") != null:
		n += _by_chunk(tr, strokes)
	else:
		for id in strokes:
			n += _chunks(tr, strokes[id], STROKE_CHUNK)
	for id in lines:
		n += _chunks(tr, lines[id], LINE_CHUNK)
	for id in jobs:
		n += _chunks(tr, jobs[id], JOB_CHUNK)
	for id in pits:
		var cells: Array = []
		for e: Array in pits[id]:
			cells.append(e[1])
		n += _put(tr, cells)
	for c: Vector2i in single:
		n += _put(tr, [c])
	if game.has_method("_prof_end"):
		game._prof_end(&"sandbox_build", t0)
	return n


static func _group(into: Dictionary, id: int, k: int, c: Vector2i) -> void :
	if not into.has(id):
		into[id] = []
	(into[id] as Array).append([k, c])





func _by_chunk(tr, strokes: Dictionary) -> int:
	var runs = tr.get("runs")
	var span: float = TrenchRuns.TILE * float(TrenchRuns.CHUNK)
	var half: float = float(runs.half)
	var groups: = {}
	var order: Array = []
	var ids: Array = strokes.keys()
	ids.sort()
	for id in ids:
		var list: Array = strokes[id]
		list.sort_custom( func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
		var s = (tr.strokes as Dictionary).get(int(id))
		for e: Array in list:
			var ck: = Vector3i(-1, -1, int(id))
			if s != null:
				var m: Vector2 = s.mid(int(e[0]))
				ck = Vector3i(floori((m.x + half) / span), floori((m.y + half) / span), int(id))
			if not groups.has(ck):
				groups[ck] = []
				order.append(ck)
			(groups[ck] as Array).append(e[1])
	var n: = 0
	for ck in order:
		var keys: Array = groups[ck]
		var at: = 0
		while at < keys.size():
			n += _put(tr, keys.slice(at, mini(at + CHUNK_MAX, keys.size())))
			at += CHUNK_MAX
	return n



func _chunks(tr, list: Array, size: int) -> int:
	list.sort_custom( func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	var n: = 0
	var at: = 0
	while at < list.size():
		var keys: Array = []
		for e: Array in list.slice(at, mini(at + size, list.size())):
			keys.append(e[1])
		n += _put(tr, keys)
		at += size
	return n


func _put(tr, keys: Array) -> int:
	var got: int = tr.build_now(keys)
	if got > 0:
		built += got
		batches += 1
	return got
