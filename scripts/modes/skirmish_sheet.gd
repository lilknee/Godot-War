class_name SkirmishSheet
extends RefCounted

















const PROVED_PATH: = "res://Assets/ai/lab_sheet.json"
const GROUPS: = [["prices", "PRICES"], ["supply", "SUPPLY AND TIME"], ["men", "MEN"], ["general", "THE GENERAL"]]

const NEXT: = ["start_supply", "mp_start"]

const WORDS: = {
	"fob_cost": ["prices", "A NEW BASE", "What a forward base costs, before what each base already owned adds to it."], 
	"truck_cost": ["prices", "AN EXTRA LORRY", "What one more supply lorry on a base's road costs."], 
	"truck_load": ["supply", "SUPPLY A DELIVERY", "Supply one lorry run brings to its base, before what towns held add."], 
	"delivery_interval": ["supply", "SECONDS BETWEEN LORRY RUNS", "Seconds from one lorry run leaving to the next. The drive itself is on top."], 
	"trucks_per_fob": ["supply", "EXTRA LORRIES A BASE MAY HAVE", "How many more lorries may be bought for each base."], 
	"start_supply": ["supply", "SUPPLY AT THE START", "What every side opens the match with."], 
	"build_rate": ["supply", "BUILDING SPEED", "How fast men dig and build: 1 is the game's own, 2 twice as fast."], 
	"train_time": ["supply", "TRAINING TIME", "How long a shed takes over a unit: 1 is the game's own, 2 twice as long."], 
	"mp_start": ["men", "MEN AT THE START", "The men every side may call up when the match opens."], 
	"mp_refill": ["men", "MEN A MINUTE", "Men added to what a side may call up, each minute. A skirmish's opening minutes have a least rate of their own."], 
	"mp_max": ["men", "MOST MEN BANKED", "The most men a side may have waiting to be called up."], 
	"ai_bank_floor": ["general", "SUPPLY HE KEEPS IN HAND", "Supply the general does not spend below, but for an emergency (his last men, his first base, a lost lorry)."], 
}

const SHED_TOOLS: = [CommandLayer.Tool.BARRACKS, CommandLayer.Tool.FACTORY, CommandLayer.Tool.RESEARCH, 
	CommandLayer.Tool.HELIPAD, CommandLayer.Tool.MEDIC_TENT, CommandLayer.Tool.DOCKS, CommandLayer.Tool.SILO]

static var _proved: = {}
static var _proved_read: = false
static var _spec: = {}


static func _spec_of(id: String) -> Dictionary:
	if _spec.is_empty():
		for e: Dictionary in RtsSettings.SPEC:
			_spec[String(e.id)] = e
	return _spec.get(id, {})




static func price_id(tool: int) -> String:
	return "cost:%s" % String(CommandLayer.Tool.keys()[tool])



static func tool_of(id: String) -> int:
	if not id.begins_with("cost:"):
		return -1
	return CommandLayer.Tool.keys().find(id.substr(5))




static func _step(lo: float, hi: float, whole: bool) -> float:
	var want: float = (hi - lo) / 200.0
	for s: float in ([1.0, 5.0, 10.0, 25.0, 50.0] if whole else [0.01, 0.05, 0.1, 0.5, 1.0, 5.0, 10.0]):
		if s >= want:
			return s
	return 50.0 if whole else 10.0




static func _stops(own_v: float, lo: float, hi: float, step: float) -> Vector2:
	var first: float = own_v - floorf((own_v - lo) / step + 0.0001) * step
	var last: float = first + floorf((hi - first) / step + 0.0001) * step
	return Vector2(first, last)



static func candidates() -> Array:
	var out: Array = []
	for id: String in WORDS:
		var e: = _spec_of(id)
		if e.is_empty():
			continue
		var w: Array = WORDS[id]
		var whole: bool = int(e.kind) == RtsSettings.Kind.INT
		var span: = _stops(float(RtsSettings.code_value(id)), float(e.lo), float(e.hi), _step(float(e.lo), float(e.hi), whole))
		out.append({"id": id, "group": String(w[0]), "word": String(w[1]), "what": String(w[2]), "tool": -1, 
			"lo": span.x, "hi": span.y, "step": _step(float(e.lo), float(e.hi), whole), "whole": whole, 
			"live": bool(e.live) and not NEXT.has(id), "sub": ""})
	for t: int in CommandLayer.UNIT_TOOLS:

		if t == CommandLayer.Tool.TRUCK or int(CommandLayer.TOOL_TRAINER[t]) < 0:
			continue
		if t == CommandLayer.Tool.NUKE and not NukeStrike.offered():
			continue
		out.append(_price_row(t, "unit"))
	for t: int in SHED_TOOLS:

		if t == CommandLayer.Tool.SILO and not NukeStrike.offered():
			continue
		out.append(_price_row(t, "shed"))
	return out


static func _price_row(t: int, sub: String) -> Dictionary:
	var own_v: float = float(CommandLayer.TOOL_COST[t])
	var hi: float = ceilf(maxf(own_v * 4.0, own_v + 100.0) / 10.0) * 10.0
	var step: = _step(0.0, hi, true)
	var span: = _stops(own_v, 0.0, hi, step)
	return {"id": price_id(t), "group": "prices", "word": String(CommandLayer.TOOL_NAME[t]), 
		"what": ("What the general and a player pay for one %s." if sub == "unit" else "What the %s costs to build.") % String(
			CommandLayer.TOOL_NAME[t]).to_lower(), "tool": t, "lo": span.x, "hi": span.y, "step": step, 
		"whole": true, "live": true, "sub": sub}



static func proved() -> Dictionary:
	if not _proved_read:
		_proved_read = true
		_proved = {"proved": {}, "hidden": {}}
		if FileAccess.file_exists(PROVED_PATH):
			var d = JSON.parse_string(FileAccess.get_file_as_string(PROVED_PATH))
			if d is Dictionary and d.get("proved") is Dictionary:
				_proved = d
	return _proved



static func forget_proved() -> void :
	_proved_read = false



static func rows() -> Array:
	var ok: Dictionary = proved().get("proved", {})
	var out: Array = []
	for r: Dictionary in candidates():
		if ok.has(String(r.id)):
			out.append(r)
	return out


static func row_of(id: String) -> Dictionary:
	for r: Dictionary in candidates():
		if String(r.id) == id:
			return r
	return {}



static func own(id: String) -> float:
	var t: = tool_of(id)
	if t >= 0:
		return float(CommandLayer.TOOL_COST[t])
	var v = RtsSettings.code_value(id)
	return float(v) if v != null else 0.0



static func value(id: String) -> float:
	var t: = tool_of(id)
	if t >= 0:
		return float(RtsSettings.i().tool_cost[t])
	var v = RtsSettings.i().get(id)
	return float(v) if v != null else 0.0



static func fit(id: String, v: float) -> float:
	var r: = row_of(id)
	if r.is_empty():
		return v

	v = clampf(float(r.lo) + snappedf(v - float(r.lo), float(r.step)), float(r.lo), float(r.hi))
	return roundf(v) if bool(r.whole) else v



static func set_value(id: String, v: float) -> bool:
	var r: = row_of(id)
	if r.is_empty():
		return false
	v = fit(id, v)
	var s: = RtsSettings.i()
	if int(r.tool) >= 0:
		var costs: = s.tool_cost
		costs[int(r.tool)] = v
		s.tool_cost = costs
	elif bool(r.whole):
		s.set(id, int(v))
	else:
		s.set(id, v)
	return true



static func moved(id: String, v: float) -> bool:
	return absf(v - own(id)) > 0.0001



static func apply(numbers: Dictionary) -> void :
	for r: Dictionary in candidates():
		set_value(String(r.id), own(String(r.id)))
	for id: String in numbers:
		set_value(id, float(numbers[id]))





static func lay_on(c: MatchConfig, numbers: Dictionary) -> void :
	apply(numbers)
	if numbers.has("start_supply"):
		c.rts_supply = int(value("start_supply"))
	if numbers.has("delivery_interval"):
		c.rts_delivery = value("delivery_interval")



static func clean(numbers: Dictionary) -> Dictionary:
	var out: = {}
	for id in numbers:
		var k: = String(id)
		if row_of(k).is_empty():
			continue
		var v: = fit(k, float(numbers[id]))
		if moved(k, v):
			out[k] = v
	return out
