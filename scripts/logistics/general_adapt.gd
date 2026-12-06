class_name GeneralAdapt
extends RefCounted




























const STRAT: = preload("res://scripts/logistics/general_strategy.gd")
const ROSTER: = preload("res://scripts/logistics/general_roster.gd")

const EVERY: = 20.0

const RECORD_LIFE: = 600.0


const PLAN_FIELD: = {"RAID": "plan_raid", "ASSAULT": "plan_assault", "ARMOUR": "plan_armour", "COMBINED": "plan_combined"}


static var _cmd_id: = 0

static var _st: = {}


static func _state(cmd, team: int) -> Dictionary:
	var id: int = (cmd as Object).get_instance_id()
	if id != _cmd_id:
		_cmd_id = id
		_st.clear()
	if not _st.has(team):
		_st[team] = {"t": - INF, "base": {}, "why": "", "record": []}
	return _st[team]



static func group_ended(cmd, team: int, g: Dictionary, why: String) -> void :
	if not STRAT.on or cmd == null or STRAT.w_of(cmd, team, &"adapt", 0.0) <= 0.0:
		return

	if not (why.begins_with("broken") or why.begins_with("pulled back") or why.begins_with("stalled")):
		return
	_note(cmd, team, int(g.get("plan", -1)), false)



static func group_took(cmd, team: int, g: Dictionary) -> void :
	if not STRAT.on or cmd == null or STRAT.w_of(cmd, team, &"adapt", 0.0) <= 0.0:
		return
	_note(cmd, team, int(g.get("plan", -1)), true)


static func _note(cmd, team: int, plan: int, took: bool) -> void :
	if plan < 0 or plan >= RtsForce.PLAN_NAME.size():
		return
	var st: = _state(cmd, team)
	var rec: Array = st.record
	rec.append({"plan": String(RtsForce.PLAN_NAME[plan]), "took": took, "when": float(cmd._now())})
	while rec.size() > 24:
		rec.pop_front()




static func step(cmd, team: int) -> void :
	if not STRAT.on or cmd == null:
		return
	var p: CommanderPersonality = STRAT.of(cmd, team)
	if p == null or p.adapt <= 0.0:
		return
	var st: = _state(cmd, team)
	var now: float = cmd._now()
	if now - float(st.t) < EVERY:
		return
	st.t = now
	var k: float = clampf(p.adapt, 0.0, 1.5)

	var mul: = {}
	var add: = {}
	var why: = PackedStringArray()
	var opp = cmd.opponents.get(team) if cmd.get("opponents") != null else null
	var sits: bool = opp != null and (opp.has("TURTLE") or opp.has("STATIC"))
	if sits:
		_m(mul, "ai_expand_gap", 0.7)
		_m(mul, "ai_w_logistics", 1.3)
		_m(mul, "ai_quiet_push", 0.7)
		_a(add, "flank_wide", 0.4)
		_a(add, "plan_rush", 0.3)
		_a(add, "wants_mortars", 1.0)
		why.append("they sit behind their works: I take ground faster, go round their flank and rush their trench line")
	if opp != null and opp.has("RUSHER"):
		_m(mul, "guard_per_base", 1.6)
		_m(mul, "ai_reserve", 1.5)
		_m(mul, "op_counter", 1.4)
		_m(mul, "ai_attack_ratio", 1.1)
		why.append("they came at me early: more at home, and I hit back when they fail")
	if opp != null and opp.has("RAIDER"):
		_a(add, "ai_road_guard", 1.0)
		why.append("they raid my roads: a guard more on them")
	if opp != null and opp.has("ARMOUR_HEAVY"):
		_m(mul, "plan_rush", 0.4)
		_m(mul, "ai_armour_share", 1.2)
		_a(add, "flank_wide", 0.2)
		why.append("they bring armour: no carriers rushed at tanks, more armour of my own")
	if opp != null and opp.has("ARTY"):
		_m(mul, "ai_mass_wait", 0.8)
		_a(add, "flank_wide", 0.2)
		why.append("they have guns: I mass for less long and come from the side")
	if cmd.war != null:
		var held: Array = cmd.war.points_held(team)
		if int(held[1]) > int(held[0]):
			_m(mul, "ai_w_points", 1.3)
			_m(mul, "ai_close_men", 0.8)
			why.append("they hold more flags than I do: the flags first, with less")
	if cmd.brain != null:
		if cmd.brain._outnumbers(team):
			_m(mul, "ai_attack_ratio", 0.9)
			_m(mul, "ai_rest", 0.5)
			_m(mul, "ai_close_men", 0.85)
			why.append("I am well ahead: I press")
		elif cmd.brain.losing(team):
			_m(mul, "ai_w_logistics", 1.3)
			why.append("I am behind: their lorries")

	var took: = {}
	var failed: = {}
	for r: Dictionary in st.record:
		if now - float(r. when ) > RECORD_LIFE:
			continue
		var name: = String(r.plan)
		if bool(r.took):
			took[name] = int(took.get(name, 0)) + 1
		else:
			failed[name] = int(failed.get(name, 0)) + 1
	for name: String in PLAN_FIELD:
		var f: = String(PLAN_FIELD[name])
		if int(failed.get(name, 0)) >= 2 and int(took.get(name, 0)) == 0:
			_m(mul, f, 0.6)
			why.append("my %s attacks keep failing: fewer of them" % name.to_lower())
		elif int(took.get(name, 0)) >= 1 and int(took.get(name, 0)) > int(failed.get(name, 0)):
			_m(mul, f, 1.25)
	_apply(cmd, team, p, st, mul, add, k)
	var said: = "; ".join(why)
	STRAT.words[team] = "adapt[%s]" % (said if said != "" else "as dealt")
	if said != String(st.why):
		st.why = said
		STRAT.note(cmd, team, "adapted")
		if said != "":
			cmd._last_note[team] = "I change my plan: " + said + "."


static func _m(mul: Dictionary, key: String, by: float) -> void :
	mul[key] = float(mul.get(key, 1.0)) * by


static func _a(add: Dictionary, key: String, by: float) -> void :
	add[key] = float(add.get(key, 0.0)) + by




static func _apply(cmd, team: int, p: CommanderPersonality, st: Dictionary, mul: Dictionary, add: Dictionary, 
		k: float) -> void :
	var base: Dictionary = st.base
	for key: String in mul:
		if not base.has(key):
			base[key] = _dealt(team, p, key)
	for key: String in add:
		if not base.has(key):
			base[key] = _dealt(team, p, key)
	var field_moved: = false
	for key: String in base:
		if not ROSTER.may(key):
			continue
		var own: Variant = base[key]
		if own is Array or own is bool:
			continue
		var v: float = float(own) * (1.0 + (float(mul.get(key, 1.0)) - 1.0) * k) + float(add.get(key, 0.0)) * k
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
		var opp = cmd.opponents.get(team)
		if opp != null:
			opp._eff = null




static func _dealt(team: int, p: CommanderPersonality, key: String) -> Variant:
	if ROSTER.is_dial(key):
		var sheet: Dictionary = ROSTER._sheet.get(team, {})
		if sheet.has(key):
			return sheet[key]
		return RtsSettings.i().get(key)
	return p.get(key)
