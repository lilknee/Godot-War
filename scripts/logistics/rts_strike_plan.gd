class_name RtsStrikePlan
extends RefCounted





















static var on: bool = not UserArgs.args.has("--oldstrikeplan") and RtsAirTask.round2()


const ROLE: = 9000

const WORTH_K: = 1.2

const FRESH_S: = 20.0
const KNOT_R: = 32.0

const TWICE_GAP: = 20.0
const KEEP_S: = 120.0

const MIN_HULLS: = 2

var air = null

var _seen: = {}
var buys: = 0


func setup(a) -> void :
	air = a


func _now() -> float:
	return float(SimClock.ms()) * 0.001



func price(team: int) -> float:
	if air == null or air.net == null:
		return RtsSettings.cost(CommandLayer.Tool.AIRSTRIKE)
	return float(air.net.unit_price(team, CommandLayer.Tool.AIRSTRIKE))



func hull_worth(v: Vehicle) -> float:
	var t: = _tool_of(int(v.kind))
	if t < 0 or air == null or air.net == null:
		return RtsSettings.cost(CommandLayer.Tool.TRUCK)
	return float(air.net.unit_price(int(v.team), t))



static func _tool_of(kind: int) -> int:
	for t in CommandLayer.TOOL_UNIT.size():
		var tr: = int(CommandLayer.TOOL_TRAINER[t])
		if int(CommandLayer.TOOL_UNIT[t]) == kind and (tr == Facility.Kind.FACTORY or tr == Facility.Kind.HELIPAD):
			return t
	return -1




func best_knot(team: int, pic: RtsPicture, in_sight: = false) -> Dictionary:
	if pic == null or air == null or air.net == null:
		return {}
	var now: = _now()
	var pts: Array = []

	var g = air.game if in_sight else null
	for hd: Dictionary in pic.hull_list():
		var o = hd.get("v")
		if o == null or not is_instance_valid(o) or (o as Vehicle).dead or int((o as Vehicle).team) == team:
			continue
		if (o as Vehicle).heli != null and (o as Vehicle).heli.airborne():
			continue
		if now - float(hd. when ) > FRESH_S:
			continue
		if g != null and not STRIKE_EYES.sees(g, team, hd.at as Vector3):
			continue
		pts.append([hd.at as Vector3, hull_worth(o as Vehicle), true])
	var man_w: = {}
	for c: Dictionary in pic.contact_list():
		var e = c.get("enemy")
		if e == null or not is_instance_valid(e) or float(c.get("age", 99.0)) > FRESH_S:
			continue
		if g != null and not STRIKE_EYES.sees(g, team, c.pos as Vector3):
			continue
		var et: = int(e.team)
		if not man_w.has(et):
			man_w[et] = float(air.net.unit_price(et, CommandLayer.Tool.RIFLEMAN))
		pts.append([c.pos as Vector3, float(man_w[et]), false])
	var best: = {}
	var best_w: = 0.0
	for a: Array in pts:
		var w: = 0.0
		var nh: = 0
		var nm: = 0
		for b: Array in pts:
			if (a[0] as Vector3).distance_to(b[0] as Vector3) <= KNOT_R:
				w += float(b[1])
				if bool(b[2]):
					nh += 1
				else:
					nm += 1
		if w > best_w:
			best_w = w
			best = {"at": a[0], "worth": w, "hulls": nh, "men": nm}
	return best



func note(team: int, pic: RtsPicture) -> void :
	if not on or air == null or air.net == null:
		return

	if air.net.producer(team, Facility.Kind.HELIPAD, false) == null or not air.net.tech_open(team):
		return
	var k: = best_knot(team, pic)
	if k.is_empty() or float(k.worth) < EXP_V2.strike_k(team, WORTH_K) * price(team):
		return
	var now: = _now()
	var s: Dictionary = _seen.get(team, {})
	if s.is_empty() or now - float(s.last) > KEEP_S:
		s = {"first": now, "last": now}
	s.last = now
	_seen[team] = s



func due(team: int) -> bool:
	if not on:
		return false
	var s: Dictionary = _seen.get(team, {})
	if s.is_empty():
		return false
	var now: = _now()
	return now - float(s.last) <= KEEP_S and float(s.last) - float(s.first) >= TWICE_GAP




func jar_due(team: int) -> bool:
	if not due(team) or air == null or air.net == null or air.cmd == null or not Bomber.enabled\
	or not RtsAir.ai_strikes:
		return false
	var net: SupplyNet = air.net
	if net.strikes_ready(team) > 0:
		return false
	var pad = net.producer(team, Facility.Kind.HELIPAD, false)
	if pad == null or pad.queued() > 0:
		return false
	var cmd = air.cmd
	if cmd.brain == null or (cmd.brain._fighting_hulls(team) as Array).size() < MIN_HULLS:
		return false
	return cmd._can_produce(team, Facility.Kind.HELIPAD, SupplyNet.AIRSTRIKE_UNIT)



func knot_for_call(team: int, pic: RtsPicture) -> Vector3:
	var eyes: bool = air != null and STRIKE_EYES.required(air.game)
	var k: = best_knot(team, pic, eyes)
	if k.is_empty() or float(k.worth) < EXP_V2.strike_k(team, WORTH_K) * price(team):

		if eyes:
			var late: = best_knot(team, pic)
			if not late.is_empty() and float(late.worth) >= EXP_V2.strike_k(team, WORTH_K) * price(team):
				look_wanted[team] = late.at
		return Vector3.INF
	look_wanted.erase(team)
	return k.at



const STRIKE_EYES: = preload("res://scripts/logistics/strike_eyes.gd")

const EXP_V2: = preload("res://scripts/logistics/exp_v2.gd")

var look_wanted: = {}



func summary(team: int) -> String:
	if not on:
		return ""
	return " strike[%s buys=%d]" % ["due" if due(team) else "-", buys]
