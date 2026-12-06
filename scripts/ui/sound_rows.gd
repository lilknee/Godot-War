class_name SoundRows
extends RefCounted











const MASTER: = &"master"
const EFFECTS: = &"effects"
const MUSIC: = &"music"


const SHOUTS: = &"shouts"


const HQ: = &"hq"
const LABEL: = {MASTER: "Master", EFFECTS: "Effects", MUSIC: "Music", SHOUTS: "Shouts", HQ: "High command"}
const SETTER: = {MASTER: "set_master_level", EFFECTS: "set_effects_level", 
	MUSIC: "set_music_level", SHOUTS: "set_shouts_level", HQ: "set_hq_level"}

const BATTLE_SHOUTS: = preload("res://scripts/fx/battle_shouts.gd")
const HQ_VOICE: = preload("res://scripts/fx/hq_voice.gd")

const STEP: = 0.05



var menu: Node = null

var _rows: = {}


func _init(on: Node) -> void :
	menu = on




func add(level: StringName, make: Callable) -> Button:
	var b: Button = make.call(String(LABEL[level]), value(level), 
		func(v: float) -> void : _moved(level, v))
	if not _rows.has(level):
		_rows[level] = []
	(_rows[level] as Array).append(b)
	return b


static func value(level: StringName) -> float:
	match level:
		MASTER:
			return SoundLevels.master
		EFFECTS:
			return SoundLevels.effects
		MUSIC:
			return SoundLevels.music
		SHOUTS:
			return SoundLevels.shouts
		HQ:
			return SoundLevels.hq
	return SoundLevels.DEFAULT




static func shown(level: StringName) -> bool:
	if level == HQ:
		return HQ_VOICE.enabled
	return level != SHOUTS or BATTLE_SHOUTS.enabled



func refresh() -> void :
	for level: StringName in _rows:
		for b: Button in _rows[level]:
			if is_instance_valid(b):
				MenuStyle.set_slider(b, value(level))



func rows(level: StringName) -> Array:
	return _rows.get(level, [])



func has_focus() -> bool:
	return focused() != &""


func focused() -> StringName:
	for level: StringName in _rows:
		for b: Button in _rows[level]:
			if is_instance_valid(b) and b.has_focus():
				return level
	return &""




func nudge(d: int) -> bool:
	var level: = focused()
	if level == &"":
		return false
	var was: = value(level)
	var v: = clampf(snappedf(was + STEP * d, STEP), 0.0, 1.0)
	if v != was:
		_send(level, v)
		refresh()
	return true


func _moved(level: StringName, v: float) -> void :
	_send(level, v)

	for b: Button in _rows.get(level, []):
		if is_instance_valid(b) and not b.has_focus():
			MenuStyle.set_slider(b, value(level))


func _send(level: StringName, v: float) -> void :
	var g: Node = menu.get_parent() if menu != null else null
	if g != null and g.has_method(SETTER[level]):
		g.call(SETTER[level], v)
		return
	match level:
		MASTER:
			SoundLevels.set_master(v)
		EFFECTS:
			SoundLevels.set_effects(v)
		MUSIC:
			SoundLevels.set_music(v)
		SHOUTS:
			SoundLevels.set_shouts(v)
		HQ:
			SoundLevels.set_hq(v)
