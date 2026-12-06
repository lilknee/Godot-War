class_name GeneralLeaguePane
extends RefCounted
















const ROSTER: = preload("res://scripts/logistics/general_roster.gd")
const LEARN: = "res://scripts/modes/general_learn.gd"
const MATCH_PICK: = "res://scripts/ui/general_match_pick.gd"
const ROWS_MAX: = 8
const DIFF_MAX: = 22
const STEP_MAX: = 8
const PICK_MAX: = 5

var page = null
var lab = null
var box: VBoxContainer = null
var _pick = null
var _where: Label = null
var _rows: Array = []
var _rows_sub: Array = []
var _none: Label = null
var _who_flow: HFlowContainer = null
var _who_b: = {}
var _who_sig: = ""
var _who: = "default"
var _who_says: Label = null
var _diff: Array = []
var _trial_head: Label = null
var _steps: Array = []
var _champ: Label = null
var _chal: Label = null
var _picks: Array = []


func _init(p, l) -> void :
	page = p
	lab = l



func build(list: VBoxContainer) -> void :
	box = VBoxContainer.new()
	box.name = "SkirmishLabGenerals"
	box.add_theme_constant_override("separation", 3)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(box)
	var note: Label = page._label(box, 11, HudLook.FAINT_INK, 450, 0.0, true)
	note.text = "The default general and the new ones built on him play each other, twice a pairing with the seats swapped. Every one of them is the default with some of his own numbers changed: the same bank, the same men, the same fog. Nothing here changes the general in the game."

	if ResourceLoader.exists(MATCH_PICK):
		_pick = load(MATCH_PICK).new(page, lab)
		_pick.build(box)
	_where = page._label(box, 11, HudLook.FAINT_INK, 450, 0.0, true)
	page._section(box, "THE TABLE")
	_none = page._label(box, 11, HudLook.FAINT_INK, 450, 0.0, true)
	_none.text = "No league match has ended yet."
	for _i in ROWS_MAX:
		var a: Label = page._label(box, 12, Color.WHITE, 600, 0.3)
		var b: Label = page._label(box, 11, HudLook.QUIET_INK, 450, 0.0, true)
		a.visible = false
		b.visible = false
		_rows.append(a)
		_rows_sub.append(b)
	page._section(box, "WHO THEY ARE")
	_who_flow = page._flow(box)
	_who_says = page._label(box, 12, HudLook.QUIET_INK, 450, 0.0, true)
	for _i in DIFF_MAX:
		var d: Label = page._label(box, 11, HudLook.QUIET_INK, 450, 0.0, true)
		d.visible = false
		_diff.append(d)
	page._section(box, "WHAT THE TRIALS SAY")
	_trial_head = page._label(box, 11, HudLook.FAINT_INK, 450, 0.0, true)
	for _i in STEP_MAX:
		var s: Label = page._label(box, 11, HudLook.QUIET_INK, 450, 0.0, true)
		s.visible = false
		_steps.append(s)
	page._section(box, "THE CHAMPION AND THE CHALLENGER")
	_champ = page._label(box, 12, HudLook.QUIET_INK, 450, 0.0, true)
	_chal = page._label(box, 12, HudLook.QUIET_INK, 450, 0.0, true)
	for _i in PICK_MAX:
		var k: Label = page._label(box, 11, HudLook.QUIET_INK, 450, 0.0, true)
		k.visible = false
		_picks.append(k)
	box.visible = false


func _press_who(id: String) -> void :
	_who = id
	page._t = 1.0


func refresh() -> void :
	if box == null or not box.visible:
		return
	var lg = lab.league
	if lg == null:
		return
	var learn = load(LEARN) if ResourceLoader.exists(LEARN) else null
	var state: Dictionary = lg.view()
	if _pick != null:
		_pick.refresh()
	_where.text = "%d league matches counted  ·  generation %d  ·  the champion: %s" % [int(state.get("legs", 0)), 
		int(state.get("gen", 0)), String((state.get("champion", {}) as Dictionary).get("name", "THE DEFAULT"))]
	var seat: Dictionary = state.get("seat", {})
	if int(seat.get("n", 0)) >= 4:
		_where.text += "  ·  the side that sits first has scored %.2f a match, which is why every pairing is played from both seats" % float(seat.mean)

	var rows: Array = (state.get("table", {}) as Dictionary).get("rows", [])
	var shown: = 0
	for i in ROWS_MAX:
		var r: Dictionary = rows[i] if i < rows.size() else {}
		var live: bool = not r.is_empty() and int(r.get("played", 0)) > 0
		(_rows[i] as Label).visible = live
		(_rows_sub[i] as Label).visible = live
		if not live:
			continue
		shown += 1
		var id: = String(r.id)
		var nm: String = String(learn.name_of(id, state)) if learn != null else id.to_upper()
		(_rows[i] as Label).text = "%d   %s   %.2f" % [shown, nm, float(r.score)]
		var vd: Dictionary = r.get("vs_default", {})
		var sub: = "%d matches, %d won outright  ·  %s" % [int(r.played), int(r.wins), _field_words(String(r.get("field", "")))]
		if not vd.is_empty() and int(vd.get("n", 0)) > 0:
			sub += "  ·  against the default: %s (%+.2f a pair over %d)" % [String(vd["call"]).to_lower(), float(vd.mean), int(vd.n)]
		(_rows_sub[i] as Label).text = sub
	_none.visible = shown == 0

	var ids: Array = ROSTER.ids()
	var extra: Array = []
	for part: String in ["champion", "challenger"]:
		var g: Dictionary = state.get(part, {})
		if not g.is_empty() and not ids.has(String(g.get("id", ""))):
			extra.append(g)
	var sig: = str(ids)
	for g: Dictionary in extra:
		sig += String(g.id)
	if sig != _who_sig:
		_who_sig = sig
		for b in _who_b.values():
			(b as Node).queue_free()
		_who_b.clear()
		for id: String in ids:
			_who_b[id] = page._tile(_who_flow, String(ROSTER.ROSTER[id].name), func() -> void : _press_who(id), "", String(ROSTER.ROSTER[id].says))
		for g: Dictionary in extra:
			var gid: = String(g.id)
			_who_b[gid] = page._tile(_who_flow, String(g.name), func() -> void : _press_who(gid), "", String(g.get("says", "")))
	if not _who_b.has(_who):
		_who = "default"
	for id: String in _who_b:
		(_who_b[id] as Button).call("set_lit", id == _who)
	var gen: Dictionary = {}
	if ROSTER.ROSTER.has(_who):
		gen = ROSTER.general(_who)
	else:
		for g: Dictionary in extra:
			if String(g.id) == _who:
				gen = g
	var diffs: Array = ROSTER.differs(gen) if not gen.is_empty() else []
	_who_says.text = "%s: %s.%s" % [String(gen.get("name", "")), String(gen.get("says", "")), 
		"" if not diffs.is_empty() else "  Every number is the game's own."]
	for i in DIFF_MAX:
		var live2: bool = i < diffs.size()
		(_diff[i] as Label).visible = live2
		if live2:
			var d: Dictionary = diffs[i]
			if i == DIFF_MAX - 1 and diffs.size() > DIFF_MAX:
				(_diff[i] as Label).text = "...and %d more." % (diffs.size() - DIFF_MAX + 1)
			else:
				(_diff[i] as Label).text = "%s: %s  (the default %s)" % [String(d.says), _val(d.his), _val(d.own)]

	var tr: Dictionary = state.get("trials", {})
	var steps: Array = []
	for s: Dictionary in tr.get("steps", []):
		var c: = String(s["call"])
		if c != "too early" and c != "no sign":
			steps.append(s)
	steps.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		return absf(float(a.z)) > absf(float(b.z)))
	var legs: = int(tr.get("legs", 0))
	if legs == 0:
		_trial_head.text = "No trial has been played yet. A trial is two copies of the champion, each with a fair coin's choice of his numbers moved a step: only that can say what a number is worth."
	elif steps.is_empty():
		_trial_head.text = "%d trial matches this generation, and no step stands out from luck yet." % legs
	else:
		_trial_head.text = "%d trial matches this generation. What a step is worth, of a match's score, against leaving the number alone:" % legs
	var champ: Dictionary = state.get("champion", {})
	for i in STEP_MAX:
		var live3: bool = i < steps.size()
		(_steps[i] as Label).visible = live3
		if live3 and learn != null:
			var s2: Dictionary = steps[i]
			var good: bool = float(s2.effect) > 0.0
			(_steps[i] as Label).text = "%s  %+.2f  ·  %s" % [String(s2["call"]), float(s2.effect), 
				String(learn.step_words(String(s2.key), int(s2.level), champ))]
			(_steps[i] as Label).add_theme_color_override("font_color", HudLook.GOLD if good else Color(0.96, 0.52, 0.42))

	_champ.text = "The champion is %s%s." % [String(champ.get("name", "THE DEFAULT")), 
		"" if int(state.get("gen", 0)) > 0 else ": nothing has beaten him yet"]
	var ch: Dictionary = state.get("challenge", {})
	var picks: Array = ch.get("picks", [])
	if String(ch.get("id", "")) == "":
		_chal.text = "No challenger yet: one is made once the trials lean somewhere, and he must then beat the champion in pairs of his own."
		picks = []
	else:
		var pr: Dictionary = ch.get("pairs", {})
		_chal.text = "The challenger is the champion with the steps below. His challenge so far: %d whole pairs, %+.2f a pair, %s." % [
			int(pr.get("n", 0)), float(pr.get("mean", 0.0)), String(pr.get("call", "too early"))]
	for i in PICK_MAX:
		var live4: bool = i < picks.size()
		(_picks[i] as Label).visible = live4
		if live4 and learn != null:
			var p: Dictionary = picks[i]
			(_picks[i] as Label).text = String(learn.step_words(String(p.key), int(p.level), champ))




static func full_state() -> Dictionary:
	var rows: Array = []
	var n: = 0
	for id: String in ROSTER.ids():
		n += 1
		rows.append({"id": id, "played": 48 - n, "wins": 9 - n, "score": 0.71 - 0.06 * float(n), "se": 0.04, 
			"field": "AHEAD OF THE FIELD" if n < 3 else ("leaning behind" if n > 4 else "level"), 
			"vs_default": {} if id == "default" else {"n": 12, "mean": 0.11 - 0.04 * float(n), "se": 0.03, "t": 2.1, 
				"call": "leaning ahead of" if n < 4 else "LOSES TO"}})
	var keys: Array = []
	for k: String in ROSTER.GENES:
		if (ROSTER.GENES[k] as Dictionary).has("lo") and (ROSTER.GENES[k] as Dictionary).has("hi"):
			keys.append(k)
	keys.sort()
	var steps: Array = []
	var picks: Array = []
	for i in mini(8, keys.size()):
		var lvl: int = 1 if i % 2 == 0 else -1
		steps.append({"key": String(keys[i]), "level": lvl, "effect": 0.12 - 0.03 * float(i), "se": 0.03, "z": 4.0 - 0.9 * float(i), 
			"moved": 40, "call": "BETTER" if i < 3 else ("leaning better" if i < 5 else "leaning worse")})
		if i < 5:
			picks.append({"key": String(keys[i]), "level": lvl})
	return {"on": true, "gen": 2, "legs": 412, "seat": {"n": 412, "mean": 0.58, "se": 0.01}, "table": {"rows": rows, "pairs": 96, "legs": 240, "heads": {}}, 
		"champion": {"id": "champion-2", "name": "THE CHAMPION 2", "says": "the default with the numbers the league's trials found and a challenge proved", 
			"dials": {"ai_attack_ratio": 1.2, "ai_reserve": 0.05}, "fields": {"dig_budget": 0.2}}, 
		"trials": {"legs": 172, "spread": 0.24, "steps": steps}, 
		"challenge": {"id": "challenger-7", "picks": picks, "from_legs": 172, "pairs": {"n": 9, "mean": 0.06, "se": 0.03, "t": 2.0, "call": "leaning ahead of"}}, 
		"challenger": {"id": "challenger-7", "name": "THE CHALLENGER 7", "says": "THE CHAMPION 2 with the 5 steps the trials lean toward", "dials": {}, "fields": {}}, 
		"log": []}


static func _field_words(w: String) -> String:
	match w:
		"AHEAD OF THE FIELD":
			return "AHEAD OF THE FIELD"
		"BEHIND THE FIELD":
			return "BEHIND THE FIELD"
		"leaning ahead":
			return "leaning ahead of the field"
		"leaning behind":
			return "leaning behind the field"
		"level":
			return "level with the field"
	return "too few matches to place him"


static func _val(v: Variant) -> String:
	if v is Array:
		var w: = PackedStringArray()
		for x in (v as Array):
			if float(x) > 0.0:
				w.append(("%.2f" % float(x)).trim_suffix("0").trim_suffix("0").trim_suffix("."))
		return " / ".join(w)
	if v is bool:
		return "yes" if bool(v) else "no"
	var f: = float(v)
	if absf(f - round(f)) < 0.0005:
		return str(int(round(f)))
	return ("%.2f" % f).trim_suffix("0")
