class_name DefenceWorks
extends RefCounted














const BUNKER_SCRIPT: = preload("res://scripts/world/bunker.gd")
const TICK: = 1.0

const SEND_R: = 120.0
const SEND_MAX: = 2
static var send_on: = not UserArgs.args.has("--nodefencesend")

var game = null
var trench: TrenchNet = null


var lines: Array = []
var _t: = 0.0

var staked: = 0
var refused: = 0
var sent: = 0

var refused_by: = {}


func setup(g) -> void :
	game = g
	trench = g.get("trench") if g != null else null




func add(plan: Dictionary, team: int, refund = null) -> void :
	if plan.is_empty() or game == null:
		return
	var L: = {"team": team, "plan": plan, "step": -1, "strokes": [], "lines": [], "cells": [], 
		"refund": refund}
	lines.append(L)
	_advance(L)



func tick(delta: float) -> void :
	_t -= delta
	if _t > 0.0 or lines.is_empty():
		return
	_t = TICK


	if game == null or game.get("trench") != trench:
		for L: Dictionary in lines:
			var rest: = DefenceLine.price(L.plan, int(L.step) + 1)
			var cb = L.get("refund")
			if rest > 0 and cb is Callable and (cb as Callable).is_valid():
				(cb as Callable).call(rest)
		lines.clear()
		trench = game.get("trench") if game != null else null
		return
	for L: Dictionary in lines.duplicate():
		if _done(L):
			_advance(L)




func _done(L: Dictionary) -> bool:
	for id: int in L.strokes:
		var s = trench.strokes.get(id)
		if s == null:
			continue
		for k in s.spans.size():
			if trench.works.has(TrenchNet.section_key(id, k)):
				return false
	for id: int in L.lines:
		if trench.lines.has(id) and (trench.line_order(id)[0] as Vector3) != Vector3.INF:
			return false
	for c: Vector2i in L.cells:
		if trench.works.has(c):
			return false
	return true




func _advance(L: Dictionary) -> void :
	L.strokes = []
	L.lines = []
	L.cells = []
	while true:
		L.step = int(L.step) + 1
		if int(L.step) > DefenceLine.Step.MINES:
			lines.erase(L)
			return
		if _stake(L, int(L.step)) > 0:
			_send(L)
			return



func _stake(L: Dictionary, step: int) -> int:
	var p: Dictionary = L.plan
	var team: int = L.team
	var f: Vector2 = p.face
	var n: = 0
	match step:
		DefenceLine.Step.TRENCH:
			var want: = TrenchBrush.sections(p.fire).size()
			var got: = 0
			for piece: PackedVector2Array in DefenceLine.fire_pieces(p, trench):
				var id: = trench.plan_stroke(piece, FrontWorks.Kind.FIRE, f, team)
				if id != 0:
					(L.strokes as Array).append(id)
					got += TrenchBrush.sections(piece).size()
					n += 1
			if got < want:
				_refuse(L, CommandLayer.Tool.TRENCH, want - got)
		DefenceLine.Step.FURNITURE:


			for q: Vector2 in (p.get("sandbags", PackedVector2Array()) as PackedVector2Array):
				var sc: = trench.stake_sandbags(Vector3(q.x, 0.0, q.y), team)
				if sc != TrenchNet.NONE:
					(L.cells as Array).append(sc)
					n += 1
				else:
					_refuse(L, CommandLayer.Tool.SANDBAGS, 1)
			for piece: PackedVector2Array in p.nets:
				n += _stake_lines(L, TrenchNet.JOB_NET, piece, {"front": f}, CommandLayer.Tool.NETTING)
			for q: Vector2 in (p.guns as PackedVector2Array):
				var site: = trench.nest_lip(Vector3(q.x, 0.0, q.y), team, Vector3(f.x, 0.0, f.y))
				if not site.is_empty() and bool(site.get("ok", false))\
				and trench.plan_lip_nest(site, team, atan2((site.out as Vector3).x, (site.out as Vector3).z)):
					(L.cells as Array).append(site.cell)
					n += 1
				else:
					_refuse(L, CommandLayer.Tool.HMG, 1)
			for q: Vector2 in (p.bunkers as PackedVector2Array):
				var fit: Dictionary = BUNKER_SCRIPT.fit(game, Vector3(q.x, 0.0, q.y), team)\
				if BUNKER_SCRIPT.enabled else {}
				if bool(fit.get("ok", false)) and game.build_bunker(fit, team) != null:
					n += 1
				else:
					_refuse(L, CommandLayer.Tool.BUNKER, 1)
		DefenceLine.Step.WIRE:
			for piece: PackedVector2Array in p.wire:
				n += _stake_lines(L, TrenchNet.JOB_WIRE, piece, {"front": f}, CommandLayer.Tool.WIRE)
		DefenceLine.Step.TRAPS:
			for piece: PackedVector2Array in p.traps:
				n += _stake_lines(L, TrenchNet.JOB_TRAPS, piece, {"front": f, "rows": 1}, 
					CommandLayer.Tool.TANKTRAP)
		DefenceLine.Step.PITS:
			for pit: Array in p.pits:
				var q: Vector2 = pit[0]
				var at: = Vector3(q.x, 0.0, q.y)
				if TankPit.placement_error(game, at, team, float(pit[1])) == ""\
				and game.build_tank_pit(at, team, float(pit[1])) != null:
					n += 1
				else:
					_refuse(L, CommandLayer.Tool.TANKPIT, 1)
		DefenceLine.Step.MINES:
			for q: Vector2 in (p.mines as PackedVector2Array):
				var c: = trench.cell_of(Vector3(q.x, 0.0, q.y))
				if trench.plan_job(c, TrenchNet.JOB_MINE, team):
					(L.cells as Array).append(c)
					n += 1
				else:
					_refuse(L, CommandLayer.Tool.MINE, 1)
	staked += n
	return n




func _stake_lines(L: Dictionary, job: String, raw: PackedVector2Array, opts: Dictionary, tool: int) -> int:
	var want: = TrenchBrush.sections(raw).size()
	var got: = 0
	var n: = 0
	for pc: Dictionary in DefenceLine.line_pieces(trench, job, raw, int(L.team), opts):
		var id: = trench.plan_line(pc.line, job, int(L.team), pc.meta)
		if id != 0:
			(L.lines as Array).append(id)
			got += int(pc.sections)
			n += 1
	if got < want:
		_refuse(L, tool, want - got)
	return n



func _refuse(L: Dictionary, tool: int, sections: int) -> void :
	refused += 1
	var nm: String = CommandLayer.TOOL_NAME[tool]
	refused_by[nm] = int(refused_by.get(nm, 0)) + 1
	var cb = L.get("refund")
	if cb is Callable and (cb as Callable).is_valid() and sections > 0:
		(cb as Callable).call(int(ceil(float(sections) * RtsSettings.cost(tool))))



func _send(L: Dictionary) -> void :
	if not send_on or game == null:
		return
	var targets: Array = []
	for id: int in L.strokes:
		var o: Array = trench.stroke_order(id)
		if (o[0] as Vector3) != Vector3.INF:
			targets.append(o)
	for id: int in L.lines:
		var o: Array = trench.line_order(id)
		if (o[0] as Vector3) != Vector3.INF:
			targets.append(o)
	for c: Vector2i in L.cells:
		targets.append([trench.centre_of(c), 14.0])
	if targets.is_empty():
		return
	var cands: Array = []
	for sq in game.get("squads"):
		if not is_instance_valid(sq) or int(sq.team) != int(L.team) or sq.medical:
			continue
		var live: Array = sq.alive()
		if live.is_empty() or not (sq.known as Dictionary).is_empty():
			continue
		if sq.cmd in [Squad.Cmd.ASSAULT, Squad.Cmd.FLANK_L, Squad.Cmd.FLANK_R, Squad.Cmd.WITHDRAW]\
		or (sq.field_order != null and is_instance_valid(sq.field_order)):
			continue


		var busy: = false
		for m in live:
			if (m.body != null and m.body.carrier != null) or bool(m.get("build_ordered")):
				busy = true
				break
		if busy:
			continue
		var c: Vector3 = sq.centre()
		var best: = INF
		for tg: Array in targets:
			best = minf(best, Vector2(c.x - (tg[0] as Vector3).x, c.z - (tg[0] as Vector3).z).length())
		if best <= SEND_R:
			cands.append([best, sq])
	cands.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	for i in mini(SEND_MAX, cands.size()):
		var sq = cands[i][1]
		var tg: Array = targets[i % targets.size()]
		if Squad.work_on:
			sq.order_work(tg[0])
		for m in sq.alive():
			m.order_build_at(tg[0], float(tg[1]))
		sent += 1
		if PlayLog.on:
			PlayLog.note("CREW", "a squad sent to build the defence line's %s at %.0f,%.0f" % [
				DefenceLine.STEP_NAME[int(L.step)].to_lower(), (tg[0] as Vector3).x, (tg[0] as Vector3).z])
