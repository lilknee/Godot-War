class_name GeneralPush
extends RefCounted


































const ROSTER: = preload("res://scripts/logistics/general_roster.gd")
const STRAT: = preload("res://scripts/logistics/general_strategy.gd")

const EVERY: = 10.0

const FLAGS_LEAD: = 90.0

const MUL: = {"ai_reserve": 0.0, "guard_per_base": 0.5, "ai_min_group": 0.7, "ai_gather": 0.75, "ai_mass_wait": 0.5, 
	"ai_attack_ratio": 0.67, "ai_abort_ratio": 0.8, "ai_close_men": 0.7, "ai_w_points": 1.4, "plan_raid": 0.2, 
	"raid_appetite": 0.3, "plan_assault": 1.3, "plan_combined": 1.4}
const ADD: = {"flank_wide": 1.0, "wants_mortars": 1.0}

static var on: bool = not UserArgs.args.has("--nogeneralpush")


static var _cmd_id: = 0

static var _st: = {}


static func _state(cmd, team: int) -> Dictionary:
	var id: int = (cmd as Object).get_instance_id()
	if id != _cmd_id:
		_cmd_id = id
		_st.clear()
	if not _st.has(team):
		_st[team] = {"t": - INF, "base": {}, "pushing": false}
	return _st[team]



static func bleeding(cmd, team: int) -> bool:
	if cmd == null or cmd.get("war") == null or cmd.war == null:
		return false
	var held: Array = cmd.war.points_held(team)
	return held.size() >= 2 and int(held[1]) > int(held[0])



static func step(cmd, team: int) -> void :
	if not on or cmd == null or not ExpGeneral.on(team):
		return
	var p: CommanderPersonality = STRAT.of(cmd, team)
	if p == null or p.adapt > 0.0:
		return
	var st: = _state(cmd, team)
	var now: float = cmd._now()
	if now - float(st.t) < EVERY:
		return
	st.t = now
	var bleeds: = bleeding(cmd, team)
	var push: = bleeds or remembered(cmd, team)
	if push == bool(st.pushing):
		return
	st.pushing = push
	_apply(cmd, team, p, st, push)
	var held: Array = cmd.war.points_held(team) if cmd.war != null else [0, 0]
	print("[push] %s %s %s (flags %d to %d)" % [cmd.war._clock() if cmd.war != null else "", Game.TEAM_NAME[team], 
		("BLEEDING on fewer flags" if bleeds else "REMEMBERS these people take the flags about now")
		+ ": rockets first, one army, worse odds taken, no raids, every attack round the flank"
		if push else "as many flags as they: back to its dealt numbers", int(held[0]), int(held[1])])
	cmd._last_note[team] = ("The flags are even again: back to my plan." if not push
		else "I hold fewer flags and I bleed: I shell their line, mass everything and go in round their flank." if bleeds
		else "These people take the flags about now, by my matches against them: I go first, everything, round their flank.")



static func _apply(cmd, team: int, p: CommanderPersonality, st: Dictionary, push: bool) -> void :
	var base: Dictionary = st.base
	for key: String in MUL:
		if not base.has(key):
			base[key] = _dealt(team, p, key)
	for key: String in ADD:
		if not base.has(key):
			base[key] = _dealt(team, p, key)
	var field_moved: = false
	for key: String in base:
		if not ROSTER.may(key):
			continue
		var own: Variant = base[key]
		if own is Array or own is bool:
			continue
		var v: float = float(own)
		if push:
			v = v * float(MUL.get(key, 1.0)) + float(ADD.get(key, 0.0))
		var fitted: Variant = ROSTER.fit(key, v)
		if ROSTER.is_dial(key):
			var sheet: Dictionary = ROSTER._sheet.get(team, {})
			sheet[key] = fitted
			ROSTER._sheet[team] = sheet
		else:
			var to: Variant = ROSTER._as(p.get(key), fitted)
			if str(to) != str(p.get(key)):
				p.set(key, to)
				field_moved = true
	if field_moved:
		var opp = cmd.opponents.get(team) if cmd.get("opponents") != null else null
		if opp != null:
			opp._eff = null


static func _dealt(team: int, p: CommanderPersonality, key: String) -> Variant:
	if ROSTER.is_dial(key):
		var sheet: Dictionary = ROSTER._sheet.get(team, {})
		if sheet.has(key):
			return sheet[key]
		return RtsSettings.i().get(key)
	return p.get(key)



static func remembered(cmd, team: int) -> bool:
	return cmd != null and cmd.get("book") != null and cmd.book != null\
	and cmd.book.lesson_due(team, "flags", FLAGS_LEAD)

















static var one_army_on: bool = not UserArgs.args.has("--oldpushparties")
static var open_flags_on: bool = not UserArgs.args.has("--oldpushopen")
static func flags_wanted(team: int, want_n: int, held: int, open: = 0) -> int:
	if not on or not one_army_on or not pushing(team):
		return want_n
	return mini(want_n, held + (maxi(open, 0) if open_flags_on else 0))





static func leaves_to_attack(team: int, holder: int) -> bool:
	return on and one_army_on and open_flags_on and holder >= 0 and holder != team and pushing(team)



static func pushing(team: int) -> bool:
	return bool((_st.get(team, {}) as Dictionary).get("pushing", false))
