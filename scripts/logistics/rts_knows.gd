class_name RtsKnows
extends RefCounted



































static var on: = not UserArgs.args.has("--oldblindstart")


const NEAR: = 8.0

var cmd = null


var _told: = {}

var told_n: = {}


func setup(c) -> void :
	cmd = c




func seed(team: int) -> void :
	if not on or cmd == null or cmd.net == null or StartBase.sites.is_empty():
		return
	var pic: RtsPicture = cmd._pic(team)
	if pic == null:
		return
	var told: Dictionary = _told.get(team, {})
	var now: float = cmd._now()
	for key in StartBase.sites:
		var k: Vector2i = key
		if k.x == team:
			continue
		var at: Vector3 = StartBase.sites[key]
		for f: Fob in cmd.net.fobs:
			if not is_instance_valid(f) or f.team != k.x or not f.built or f.hp <= 0.0:
				continue
			if f.global_position.distance_to(at) > NEAR:
				continue
			var id: = f.get_instance_id()
			if told.has(id):
				continue
			told[id] = true
			if not pic.bases.has(id):
				pic.rule_bases[id] = {"at": f.global_position, "when": now, "team": f.team, 
					"conf": RtsPicture.INFER_CONF, "rule": true}
				told_n[team] = int(told_n.get(team, 0)) + 1
	_told[team] = told

	for id in pic.rule_bases.keys():
		var o = instance_from_id(id)
		if pic.bases.has(id) or o == null or not is_instance_valid(o) or float(o.hp) <= 0.0\
		or int(o.team) == team:
			pic.rule_bases.erase(id)
