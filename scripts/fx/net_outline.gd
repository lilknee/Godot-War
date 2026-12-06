class_name NetOutline
extends Node



















const PER_FRAME: = 16

static var enabled: = not UserArgs.args.has("--nonetoutline")

var game: Node = null

var _on: = {}
var _i: = 0

var asked: = 0
var lit: = 0



func step() -> void :
	if game == null:
		return
	var tr = game.get("trench")
	var team: = _team()
	if not enabled or team < 0 or tr == null or tr.netting.is_empty():
		if not _on.is_empty():
			clear()
		return
	var men: Array = game.soldiers
	var n: = men.size()
	if n == 0:
		return
	for k in mini(PER_FRAME, n):
		_i = (_i + 1) % n
		var s = men[_i]
		if not is_instance_valid(s):
			continue
		asked += 1
		var want: bool = s.team == team and not s.dead and not s.below and s.is_visible_in_tree()\
		and tr.under_net(s.global_position) != TrenchNet.NONE
		if want == _on.has(s):
			continue
		s.set_net_outline(want)
		if want:
			_on[s] = true
		else:
			_on.erase(s)

	if not _on.is_empty():
		var s0 = _on.keys()[_i % _on.size()]
		if not is_instance_valid(s0) or s0.dead or s0.team != team:
			if is_instance_valid(s0):
				s0.set_net_outline(false)
			_on.erase(s0)
	lit = _on.size()




func _team() -> int:
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl) or bool(cl.get("spectating")):
		return -1
	var pt = game.get("player_team")
	return int(pt) if pt is int else 0



func clear() -> void :
	for s in _on:
		if is_instance_valid(s):
			s.set_net_outline(false)
	_on.clear()
	lit = 0
