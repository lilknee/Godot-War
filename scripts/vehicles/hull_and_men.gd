class_name HullAndMen
extends RefCounted













static var on: bool = not UserArgs.args.has("--oldhullmen")


const WATCH_R: = 110.0

const CELL: = 8.0
const MEN_GUN: = 2.0

const REFRESH: = 0.5
const KEEP: = 0.5

const MAX_PTS: = 40


static var _sides: = {}

static var gathers: = 0
static var watched: = 0


static func _now() -> float:
	return float(SimClock.ms()) * 0.001


static func _key(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CELL), floori(p.z / CELL))




static func _side(game, team: int) -> Dictionary:
	var now: = _now()
	var e = _sides.get(team)
	if e != null and e.game == game and now - float(e.t) < REFRESH:
		return e
	var pts: = PackedVector3Array()
	var killers: = PackedVector3Array()
	var cells: = {}
	var sqs = game.get("squads")
	if sqs != null:
		for sq in sqs:
			if sq == null or not is_instance_valid(sq) or int(sq.team) != team:
				continue
			for id in sq.known:
				var k: Dictionary = sq.known[id]
				var p: Vector3 = k.get("pos", Vector3.INF)
				if not p.is_finite():
					continue
				var who = k.get("enemy")
				if who != null and is_instance_valid(who) and who is Soldier and not who.dead\
				and (who.has_rocket() or who.atgm_team != null):
					killers.append(p)
				if pts.size() < MAX_PTS:
					pts.append(p)
				cells[_key(p)] = true
	e = {"t": now, "game": game, "pts": pts, "killers": killers, "cells": cells}
	_sides[team] = e
	gathers += 1
	return e



static func cells(game, team: int) -> Dictionary:
	if not on or game == null:
		return {}
	return _side(game, team).cells


static func in_cells(c: Dictionary, p: Vector3) -> bool:
	return c.has(_key(p))




static func watch(h) -> Vector3:
	if not on or h.game == null:
		return Vector3.INF
	var now: = _now()
	if now - float(h.men_watch_t) < KEEP:
		return h.men_watch
	h.men_watch_t = now
	var e: = _side(h.game, int(h.team))
	var here: Vector3 = h.global_position
	var best: = Vector3.INF
	var lim: = WATCH_R * WATCH_R
	var ks: PackedVector3Array = e.killers
	for p in ks:
		var d: = here.distance_squared_to(p)
		if d < lim:
			lim = d
			best = p
	if best == Vector3.INF:
		var ps: PackedVector3Array = e.pts
		for p in ps:
			var d: = here.distance_squared_to(p)
			if d < lim:
				lim = d
				best = p
	if best != Vector3.INF:
		watched += 1
	h.men_watch = best
	return best
