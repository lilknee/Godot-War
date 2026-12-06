class_name FirstBattleGate
extends RefCounted














const PATH: = "res://scripts/modes/first_battle.gd"
const PREFS: = "user://tutorial.cfg"


static var live: Node = null

static var _s = null
static var _tried: = false



static func mission():
	if not _tried:
		_tried = true
		var s = load(PATH)
		if s is GDScript and (s as GDScript).can_instantiate():
			_s = s
		else:
			push_warning("[tutorial] %s did not load: no tutorial this run" % PATH)
	return _s


static func _live_in(g: Node) -> bool:
	return live != null and is_instance_valid(live) and g != null and live.get("game") == g



static func holds(g: Node) -> bool:
	return _live_in(g) and not bool(live.get("released"))



static func on_in(g: Node) -> bool:
	return holds(g)



static func hover_in(g: Node) -> bool:
	return _live_in(g)




static func enemy_house(g: Node, b) -> bool:
	if b == null or not holds(g):
		return false
	var a = live.get("acts")
	return a != null and a.has_method("enemy_house") and bool(a.call("enemy_house", b))



static func coach_of(g: Node) -> Node:
	return live.get("coach") if _live_in(g) else null



static func attach(g: Node) -> void :
	var c = g.get("cfg") if g != null else null
	if c == null or not bool(c.get("tutorial")):
		return
	var s = mission()
	if s != null:
		s.attach(g)



static func configure(c) -> void :
	var s = mission()
	if s != null:
		s.configure(c)



static func play_from_menu(g: Node) -> void :
	var s = mission()
	if s != null:
		s.play_from_menu(g)



static func enabled() -> bool:
	var s = mission()
	return s != null and bool(s.enabled)



static func finished_once() -> bool:
	var cf: = ConfigFile.new()
	return PlainVar.load_config(cf, PREFS) == OK and bool(cf.get_value("tutorial", "done", false))
