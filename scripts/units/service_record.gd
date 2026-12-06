class_name ServiceRecord
extends RefCounted
















enum Trade{INFANTRY, CREW, AIR}
enum Status{ACTIVE, HOME, KIA, CAPTURED}


const DEEDS_KEPT: = 6



var id: = 0
var team: = 0
var faction: = 0
var first: = ""
var last: = ""

var nick: = ""
var trade: int = Trade.INFANTRY

var role: = 0


var crew_class: = -1
var grade: = 0
var xp: = 0.0


var reaction: = 0.3
var aggression: = 0.6
var discipline: = 0.6
var patience: = 1.0

var downs: = 0
var hulls: = 0
var revives: = 0
var captures: = 0
var wounded: = 0
var escapes: = 0

var deeds: Array = []
var status: int = Status.ACTIVE

var serial: = 0




func call_name() -> String:
	if faction == Faction.Kind.REBELS:
		return first
	return last



func title(short: = true) -> String:
	return Veterancy.title(faction, trade, grade, short)



func short_name() -> String:
	var t: = title(true)
	return (t + " " + call_name()) if t != "" else call_name()


func add_deed(at: float, text: String) -> void :
	deeds.append([at, text])
	while deeds.size() > DEEDS_KEPT:
		deeds.pop_front()
	serial += 1






func temperament() -> String:
	var best: = ""
	var best_z: = 0.62
	for t in [["aggr", aggression, 0.66, 0.34], ["disc", discipline, 0.675, 0.325], 
			["pat", patience, 1.05, 0.3], ["react", reaction, 0.34, 0.14]]:
		var z: float = (float(t[1]) - float(t[2])) / float(t[3])
		if absf(z) <= best_z:
			continue
		best_z = absf(z)
		match String(t[0]):
			"aggr":
				best = "HOTHEAD" if z > 0.0 else "CAUTIOUS"
			"disc":
				best = "STEADY" if z > 0.0 else "JUMPY"
			"pat":
				best = "PATIENT" if z > 0.0 else "RESTLESS"
			"react":
				best = "DELIBERATE" if z > 0.0 else "QUICK"
	return best if best != "" else "LEVEL-HEADED"



func progress() -> float:
	if grade >= Veterancy.XP_AT.size() - 1:
		return 1.0
	var a: float = Veterancy.XP_AT[grade]
	var b: float = Veterancy.XP_AT[grade + 1]
	return clampf((xp - a) / maxf(b - a, 0.001), 0.0, 1.0)


func to_net() -> Dictionary:
	return {"id": id, "tm": team, "f": faction, "fi": first, "la": last, "ni": nick, 
		"tr": trade, "ro": role, "cc": crew_class, "g": grade, "x": xp, 
		"d": [reaction, aggression, discipline, patience], 
		"t": [downs, hulls, revives, captures, wounded, escapes], 
		"dd": deeds, "st": status}


func from_net(d: Dictionary) -> void :
	id = int(d.get("id", id))
	team = int(d.get("tm", team))
	faction = int(d.get("f", faction))
	first = str(d.get("fi", first))
	last = str(d.get("la", last))
	nick = str(d.get("ni", nick))
	trade = int(d.get("tr", trade))
	role = int(d.get("ro", role))
	crew_class = int(d.get("cc", crew_class))
	grade = int(d.get("g", grade))
	xp = float(d.get("x", xp))
	var dl = d.get("d", [])
	if dl is Array and (dl as Array).size() == 4:
		reaction = float(dl[0])
		aggression = float(dl[1])
		discipline = float(dl[2])
		patience = float(dl[3])
	var t = d.get("t", [])
	if t is Array and (t as Array).size() == 6:
		downs = int(t[0])
		hulls = int(t[1])
		revives = int(t[2])
		captures = int(t[3])
		wounded = int(t[4])
		escapes = int(t[5])
	var dd = d.get("dd", [])
	if dd is Array:
		deeds = (dd as Array).duplicate()
	status = int(d.get("st", status))
	serial += 1
