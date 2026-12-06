class_name AiSupply
extends RefCounted









































static var off: bool = UserArgs.args.has("--noaisupply")



static var chosen: = 100

static var _shell_pct: int = _arg_int("--aisupply=")
static var _shell_team: int = _arg_int("--aisupplyteam=")

static var _said: = 0


const EVEN: = 100

const STEPS: = [50, 75, 100, 150, 200]

const SHELL_MIN: = 10
const SHELL_MAX: = 400


const LABEL: = "AI supply"
const LABEL_SIDE: = "Supply"

const NOTE: = "Supply the AI gets per delivery. 100% is the same as you."

const SIDE_W: = 140.0
const SIDE_VALUE_W: = 48.0

const KEY: = "ssup"



static func _arg_int(prefix: String) -> int:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return a.substr(prefix.length()).to_int()
	return -1



static func known(pct: int) -> int:
	return pct if STEPS.has(pct) else EVEN



static func word(pct: int) -> String:
	return "%d%%" % known(pct)



static func next(pct: int) -> int:
	return int(STEPS[(STEPS.find(known(pct)) + 1) % STEPS.size()])




static func shown() -> bool:
	return not off




static func of(cfg: Object) -> int:
	if not shown():
		return EVEN
	if _shell_pct > 0:
		return clampi(_shell_pct, SHELL_MIN, SHELL_MAX)
	if cfg == null:
		return EVEN
	var v: Variant = cfg.get("ai_supply")
	return known(int(v)) if v != null else EVEN




static func acts_on(game: Object, team: int) -> bool:
	if game == null:
		return false
	var cfg: Object = game.get("cfg")
	if cfg == null or int(cfg.get("mode")) != MatchConfig.Mode.RTS or bool(cfg.get("backdrop"))\
	or bool(cfg.get("tutorial")):
		return false
	if _shell_team >= 0:
		return team == _shell_team
	if not game.has_method(&"human_team") or bool(game.call(&"human_team", team)):
		return false
	for t in int(cfg.get("teams")):
		if bool(game.call(&"human_team", t)):
			return true
	return false




static func k(game: Object, team: int) -> float:
	if off or game == null:
		return 1.0
	var cfg: Object = game.get("cfg")
	var pct: = of(cfg)
	if pct == EVEN or not acts_on(game, team):
		return 1.0
	_say(game, cfg, pct)
	return float(pct) / 100.0



static func crate(game: Object, team: int, value: int) -> int:
	var f: = k(game, team)
	return value if f == 1.0 else maxi(roundi(float(value) * f), 1)




static func acting(game: Object) -> int:
	if off or game == null:
		return EVEN
	var cfg: Object = game.get("cfg")
	if cfg == null:
		return EVEN
	var pct: = of(cfg)
	if pct == EVEN:
		return EVEN
	for t in int(cfg.get("teams")):
		if acts_on(game, t):
			return pct
	return EVEN



static func _say(game: Object, cfg: Object, pct: int) -> void :
	if int(_said) == int(cfg.get_instance_id()):
		return
	_said = int(cfg.get_instance_id())
	var sides: = PackedStringArray()
	for t in int(cfg.get("teams")):
		if acts_on(game, t):
			sides.append(str(t))
	print("[aisupply] %d%% of a delivery's supply on side %s" % [pct, ", ".join(sides)])










static func beside(ai: Button, supply: Button) -> void :
	if ai == null or supply == null or ai.get_parent() == null or supply.get_parent() == null:
		return
	var page: Node = ai.get_parent()
	var line: = HBoxContainer.new()
	line.name = "AiLine"
	line.add_theme_constant_override("separation", 0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(line)
	page.move_child(line, ai.get_index())
	page.remove_child(ai)
	supply.get_parent().remove_child(supply)
	line.add_child(ai)
	line.add_child(supply)
	ai.custom_minimum_size.x = maxf(ai.custom_minimum_size.x - SIDE_W, 0.0)
	ai.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	supply.custom_minimum_size.x = SIDE_W
	supply.size_flags_horizontal = Control.SIZE_SHRINK_END
	var v: = supply.get_meta("value") as Label
	if v != null:
		v.offset_left = - (SIDE_VALUE_W + 14.0)







static func of_lobby(lb) -> int:
	if not shown() or lb == null:
		return EVEN
	var v: = String(lb.rts_data(KEY))
	return known(v.to_int()) if v != "" else EVEN




static func lobby_shown(lb) -> bool:
	if not shown() or lb == null or not bool(lb.rts()):
		return false
	return (RtsLobby.book(lb).get("humans", []) as Array).has(false)



static func step_lobby(lb) -> void :
	if lb == null or not bool(lb.i_am_owner()):
		return
	lb.set_rts_data(KEY, str(next(of_lobby(lb))))
