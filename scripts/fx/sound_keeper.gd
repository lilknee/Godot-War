class_name SoundKeeper
extends Node




























const PERIOD_S: = 0.25
const FRAMES: = 512


const SCREAM: = 8.0
const GAP_S: = 2.0

static var on: bool = not UserArgs.args.has("--nosoundkeeper")
static var resets: = 0
static var _told: = false
static var _node: SoundKeeper = null

var _acc: = 0.0
var _last_reset: = -100.0
var _cap: AudioEffectCapture = null
var _test_t: = -1.0




static func ok(x: float, fallback: float) -> float:
	if not on:
		return x
	return x if is_finite(x) else fallback



static func setup(tree: SceneTree) -> void :
	if not on or _node != null or DisplayServer.get_name() == "headless" and not UserArgs.args.has("--soundkeepertest"):
		return
	_node = SoundKeeper.new()
	_node.name = "SoundKeeper"
	_node.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(_node)


func _ready() -> void :
	_cap = AudioEffectCapture.new()
	_cap.buffer_length = 0.1
	AudioServer.add_bus_effect(0, _cap)
	if UserArgs.args.has("--soundkeepertest"):
		_test_t = 5.0


func _process(delta: float) -> void :
	if _test_t > 0.0:
		_test_t -= delta
		if _test_t <= 0.0:
			_poison_for_test()
	_acc += delta
	if _acc < PERIOD_S:
		return
	_acc = 0.0
	if _cap == null:
		return
	var n: = mini(_cap.get_frames_available(), FRAMES)
	if n <= 0:
		return
	var buf: = _cap.get_buffer(n)
	_cap.clear_buffer()
	var worst: = 0.0
	var bad: = false
	for v: Vector2 in buf:
		if not (is_finite(v.x) and is_finite(v.y)):
			bad = true
			break
		worst = maxf(worst, maxf(absf(v.x), absf(v.y)))
	if worst > SCREAM:
		bad = true
	if not bad:
		return
	var now: = Time.get_ticks_msec() / 1000.0
	if now - _last_reset < GAP_S:
		return
	_last_reset = now
	_reset_all("a sample %s" % ("not finite" if worst <= SCREAM else "at %.1f (+%.0f dB)" % [worst, linear_to_db(worst)]))



func _reset_all(why: String) -> void :
	resets += 1
	var names: = PackedStringArray()
	for b in AudioServer.bus_count:
		var fx: Array = []
		var en: Array = []
		for i in AudioServer.get_bus_effect_count(b):
			fx.append(AudioServer.get_bus_effect(b, i))
			en.append(AudioServer.is_bus_effect_enabled(b, i))
		if fx.is_empty():
			continue
		for i in range(fx.size() - 1, -1, -1):
			AudioServer.remove_bus_effect(b, i)
		for i in fx.size():
			_clean(fx[i] as AudioEffect)
			AudioServer.add_bus_effect(b, fx[i] as AudioEffect, i)
			AudioServer.set_bus_effect_enabled(b, i, bool(en[i]))
		names.append("%s(%d)" % [AudioServer.get_bus_name(b), fx.size()])
	var line: = "the sound ran away (%s): every bus's effects made again: %s" % [why, ", ".join(names)]
	print("[soundkeeper] " + line)
	if PlayLog.on:
		PlayLog.note("SOUND", line)
	if not _told:
		_told = true
		push_warning("SoundKeeper: " + line)




func _clean(e: AudioEffect) -> void :
	for prop: Dictionary in e.get_property_list():
		if int(prop.type) != TYPE_FLOAT or not (int(prop.usage) & PROPERTY_USAGE_STORAGE):
			continue
		var v: float = e.get(prop.name)
		if not is_finite(v):
			e.set(prop.name, ClassDB.class_get_property_default_value(e.get_class(), prop.name))
	if e is AudioEffectEQ:
		var eq: = e as AudioEffectEQ
		for i in eq.get_band_count():
			if not is_finite(eq.get_band_gain_db(i)):
				eq.set_band_gain_db(i, 0.0)




func _poison_for_test() -> void :
	var b: = AudioServer.bus_count
	SoundLevels.new_bus(b, &"SoundKeeperTest", &"Master")
	var eq: = AudioEffectEQ10.new()
	eq.set_band_gain_db(0, INF)
	AudioServer.add_bus_effect(b, eq)
	var p: = AudioStreamPlayer.new()
	p.bus = &"SoundKeeperTest"
	p.stream = load("res://Assets/Audio/music/menu_theme.ogg")
	add_child(p)
	p.play()
	print("[soundkeeper] test: a sound through an EQ with band 0 at infinity (%s)" % (p.stream != null))
