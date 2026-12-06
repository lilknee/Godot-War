class_name RtsFlank
extends RefCounted































const STRAT: = preload("res://scripts/logistics/general_strategy.gd")


const BEARINGS: = [1.22, -1.22, 1.83, -1.83]

const BEARINGS_MORE: = [1.22, -1.22, 1.83, -1.83, 2.36, -2.36]

const SLACK: = 0.35

const SLACK_MORE: = 1.0
static var more: bool = not UserArgs.args.has("--oldflank")

const WALK_K: = 2.4
const WALK_MORE: = 90.0

const EDGE: = 18.0

const FROM_BEYOND: = 60.0




static func ld(force, team: int, p: CommanderPersonality, g: Dictionary, from: Vector3, at: Vector3, back: Vector3, 
		was: Vector3) -> Vector3:
	var wide: float = STRAT.w(p, &"flank_wide", 0.0)

	var lots: bool = more and ExpGeneral.on(team)
	if lots:
		wide = maxf(wide, 1.0)
	if wide <= 0.0 or was == Vector3.INF or g.has("answer"):
		return was
	var cmd = force.cmd
	if cmd == null or cmd.brain == null or cmd.game == null or cmd.game.arena == null:
		return was

	if wide < 1.0 and (force._feint_rng(team) as RandomNumberGenerator).randf() > wide:
		return was
	var s: = RtsSettings.i()
	var dg: RtsDanger = cmd.brain.danger
	var picture: Array = cmd.intel(team)
	var half: float = float(cmd.game.arena.half)
	var straight: float = from.distance_to(at)
	var base_cost: float = _cost(dg, cmd, picture, team, from, was, at, s.ai_danger_avoid)
	var best: = Vector3.INF
	var best_dir: = Vector3.ZERO
	var best_cost: = INF
	for a: float in (BEARINGS_MORE if lots else BEARINGS):
		var dir: Vector3 = back.rotated(Vector3.UP, a)
		var raw: Vector3 = at + dir * RtsForce.LD_DIST
		if absf(raw.x) > half - EDGE or absf(raw.z) > half - EDGE:
			continue
		var place: Vector3 = force._free(raw)

		if place.distance_to(raw) > 30.0:
			continue
		if from.distance_to(place) > straight * WALK_K + WALK_MORE:
			continue
		var c: float = _cost(dg, cmd, picture, team, from, place, at, s.ai_danger_avoid)
		if c < best_cost:
			best_cost = c
			best = place
			best_dir = dir
	if best == Vector3.INF or best_cost > base_cost + (SLACK_MORE if lots else SLACK):
		return was
	g["from"] = at + best_dir * (RtsForce.LD_DIST + FROM_BEYOND)
	g["flank"] = true
	STRAT.note(cmd, team, "flanks")
	force._event(team, "F%d goes in from the flank: its line of departure at (%d,%d), %d degrees round from the straight way" % [
		int(g.id), roundi(best.x), roundi(best.z), roundi(rad_to_deg(absf(back.signed_angle_to(best_dir, Vector3.UP))))])
	return best




static func _cost(dg: RtsDanger, cmd, picture: Array, team: int, from: Vector3, place: Vector3, at: Vector3, 
		avoid: float) -> float:
	var d1: Dictionary = dg.along(team, from, place)
	var d2: Dictionary = dg.along(team, place, at)
	return avoid * (float(d1.sum) + float(d2.sum)) * 0.1 + float(cmd.threat_at(picture, place, 60.0)) * 0.25\
	+ from.distance_to(place) / 400.0
