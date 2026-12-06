class_name AiGeneralPick
extends RefCounted
























const ROSTER: = preload("res://scripts/logistics/general_roster.gd")

static var off: bool = UserArgs.args.has("--noaipick")




static var chosen: = "experimental_v2"


const IDS: = ["experimental", "experimental_v2", "experimental_player1", "default"]

const KEY: = "sai"



static func known(id: String) -> String:
	var k: = id.to_lower().strip_edges()
	return k if IDS.has(k) and ROSTER.ROSTER.has(k) else "default"



static func word(id: String) -> String:
	return String(ROSTER.ROSTER[known(id)].name).trim_prefix("THE ")



static func next(id: String) -> String:
	return IDS[(IDS.find(known(id)) + 1) % IDS.size()]



static func _from_args() -> String:
	for a: String in UserArgs.args:
		if a.begins_with("--aigeneral="):
			return known(a.substr(12))
	return ""



static func of(cfg: Object) -> String:
	if off:
		return "default"
	var s: = _from_args()
	if s != "":
		return s
	if cfg == null:
		return "default"
	var v: Variant = cfg.get("ai_general")
	return known(String(v)) if v != null else "default"




static func deal(cmd: Object) -> void :
	if cmd == null or cmd.get("game") == null:
		return
	var cfg: Object = cmd.game.get("cfg")
	var id: = of(cfg)
	if id == "default" or cfg == null or not bool(ROSTER.on):
		return
	if int(ROSTER._deal_cfg) == cfg.get_instance_id() and not (ROSTER._deal as Dictionary).is_empty():
		return
	var by: = {}
	for team in int(cfg.get("teams")):
		if bool(cmd.call("runs", team)):
			by[team] = ROSTER.general(id)
	if by.is_empty():
		return
	ROSTER.deal(cfg, by)
	var sides: = PackedStringArray()
	for team: int in by:
		sides.append(str(team))
	print("[aipick] %s on side %s" % [String(ROSTER.ROSTER[id].name), ", ".join(sides)])







static func of_lobby(lb) -> String:
	if off or lb == null:
		return "default"
	var v: = String(lb.rts_data(KEY))
	return known(v) if v != "" else "experimental_v2"




static func lobby_shown(lb) -> bool:
	if off or lb == null or not bool(lb.rts()):
		return false
	return (RtsLobby.book(lb).get("humans", []) as Array).has(false)



static func step_lobby(lb) -> void :
	if lb == null or not bool(lb.i_am_owner()):
		return
	lb.set_rts_data(KEY, next(of_lobby(lb)))
