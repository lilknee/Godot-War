class_name PostMarks
extends Control































static var on: = not UserArgs.args.has("--nopostmarks")

const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")


const LIFT: = 5.4


const TALLY_DROP: = 2.8
const HURT_FOR: = 6.0
const NAME_PX: = 11
const PAD: = 11.0
const BAR_W: = 92.0
const BAR_H: = 4.0
const BAR_GAP: = 7.0


static var shown: = 0
static var said: = {}

var command: Node = null

var _hp: = {}
var _hurt: = {}
var _runs: = {}
var _items: Array = []
var _sig: = PackedFloat64Array()


func _init(cmd: Node = null) -> void :
	command = cmd
	name = "PostMarks"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(self)


func _ready() -> void :
	Dossier.type()

	Dossier.caps_font.get_string_size("BEING TAKEN · 8 S OUTPOST UNDER FIRE CUT OFF ENEMY", HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_PX)


func _game() -> Node:
	if command == null or not is_instance_valid(command):
		return null
	return command.get(&"game")



func _allowed(g: Node) -> bool:
	var hud = g.get("hud")
	if hud != null and not bool(hud.ui_on):
		return false
	return not bool(g.get("view_below")) and not SpeechBubbles.menu_up(g)


func _process(_delta: float) -> void :
	_items = []

	var g = _game()
	if on and g != null and g.get("supply") != null:
		_gather(g, g.view_camera() if _allowed(g) else null)
	var sig: = PackedFloat64Array()
	if not _items.is_empty():
		var vp: = get_viewport_rect().size
		sig.append_array([vp.x, vp.y])
		for it: Dictionary in _items:
			var p: Vector2 = it.p
			sig.append_array([roundf(p.x), roundf(p.y), float(it.key)])
	if sig != _sig:
		_sig = sig
		queue_redraw()



func _gather(g, cam: Camera3D) -> void :
	var net = g.get("supply")
	var posts = net.get("posts")
	if posts == null or (posts as Array).is_empty():
		if not _hp.is_empty():
			_hp.clear()
			_hurt.clear()
			_runs.clear()
		return
	var v = g.get("player_team")
	var me: int = v if v is int else 0
	var now: = Time.get_ticks_msec()


	var pp = command.get(&"_post_panel") if command != null and is_instance_valid(command) else null
	var open_on = pp.get(&"fob") if pp != null and is_instance_valid(pp) and bool(pp.call(&"is_open")) else null
	for f in posts:
		if not is_instance_valid(f) or f.outpost == null or not f.built or f.hp <= 0.0:
			continue
		var id: int = f.get_instance_id()
		var ours: bool = int(f.team) == me

		var hp: float = f.hp
		if _hp.has(id) and hp < float(_hp[id]) - 0.01:
			_hurt[id] = now
		_hp[id] = hp

		var dv: Array = f.outpost.get_meta(&"op_deliv", [])
		var n: int = int(dv[0]) if dv.size() >= 3 else 0
		if _runs.has(id) and int(_runs[id]) != n and n != 0 and ours and cam != null:
			_say_run(net, f, int(dv[1]), float(dv[2]))
		_runs[id] = n
		if cam == null or f == open_on or not (f as Node3D).is_visible_in_tree():
			continue
		var taking: bool = int(f.capture_team) >= 0 and float(f.capture_t) > 0.0
		var hurt: bool = _hurt.has(id) and now - int(_hurt[id]) < int(HURT_FOR * 1000.0)
		var at: Vector3 = (f as Node3D).global_position + Vector3.UP * LIFT
		var share: float = clampf(hp / maxf(f.max_hp(), 1.0), 0.0, 1.0)
		if taking:
			var left: = maxf(OutpostFight.TAKE_FOR - float(f.capture_t), 0.0)
			var taken: bool = ours and int(f.capture_team) != me
			_put(cam, at, "%s · %d S" % ["BEING TAKEN" if taken else "TAKING", int(ceil(left))], 
				Dossier.BAD if taken else Dossier.GOLD, share)
		elif hurt:
			_put(cam, at, "OUTPOST · UNDER FIRE" if ours else "ENEMY OUTPOST", Dossier.WARN if ours else Dossier.INK, share)
		elif ours and f.outpost.link != null and f.outpost.link.done() and not f.outpost.link.fed():
			_put(cam, at, "OUTPOST · CUT OFF", Dossier.WARN, -1.0)




func _say_run(net, f, ammo: int, supply: float) -> void :
	var rows: Array = []
	if ammo > 0:
		rows.append(["+%d" % ammo, "AMMO", DeliveryTally.COL_AMMO])
	if supply >= 0.5:
		rows.append(["+%d" % roundi(supply), "SUPPLY", DeliveryTally.COL_SUPPLY])
	if rows.is_empty() or not net.has_method("announce"):
		return
	shown += 1
	var st: Vector3 = f.outpost.plan.w3(f.outpost.plan.stack, 0.0)
	net.announce(Vector3(st.x, - TALLY_DROP, st.z), rows)



func _put(cam: Camera3D, at: Vector3, word: String, ink: Color, bar: float) -> void :
	said[word.get_slice(" ·", 0) if word.begins_with("BEING") or word.begins_with("TAKING") else word] = true
	if cam.is_position_behind(at):
		return
	_items.append({p = cam.unproject_position(at), word = word, ink = ink, bar = bar, 
		key = hash([word, roundi(bar * 100.0), ink.to_rgba32()])})


func _draw() -> void :
	if _items.is_empty():
		return
	Dossier.type()
	for it: Dictionary in _items:
		var word: String = it.word
		var has_bar: bool = float(it.bar) >= 0.0
		var ww: = Dossier.width(Dossier.caps_font, word, NAME_PX)
		var w: = maxf(ww, BAR_W if has_bar else 0.0)
		var h: float = WORLD_WORDS.PLATE_H + (BAR_H + BAR_GAP if has_bar else 0.0)
		var pw: = ceilf(w + PAD * 2.0)
		var p: Vector2 = it.p
		var r: = Rect2(roundf(p.x - pw * 0.5), roundf(p.y - h * 0.5), pw, h)
		HudLook.pane(self, r, 1.0, true)
		Dossier.words(self, Dossier.caps_font, Vector2(roundf(r.position.x + (pw - ww) * 0.5), 
			roundf(r.position.y + WORLD_WORDS.PLATE_H * 0.5 + 4.0)), word, NAME_PX, it.ink)
		if has_bar:
			var share: float = it.bar
			var br: = Rect2(roundf(r.position.x + (pw - BAR_W) * 0.5), roundf(r.position.y + WORLD_WORDS.PLATE_H), BAR_W, BAR_H)
			draw_rect(br, Color(0.0, 0.0, 0.0, 0.55))
			var fill: Color = Dossier.BAD if share < 0.34 else (Dossier.WARN if share < 0.67 else Dossier.INK)
			draw_rect(Rect2(br.position, Vector2(maxf(roundf(BAR_W * share), 1.0), BAR_H)), Color(fill, 0.95))
