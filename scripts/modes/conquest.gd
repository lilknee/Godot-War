class_name Conquest
extends Node3D










signal captured(flag_index: int, team: int)

const RADIUS: = 5.0

var radius: = RADIUS
const CAPTURE_RATE: = 0.34
const NEUTRALISE_FIRST: = true












const CAPTURE_PER_MAN: = 0.3




const CAPTURE_MAX: = 4.2


const BLEED_PER_POINT: = 0.55
const TICK: = 0.25

class Flag:
	var position: = Vector3.ZERO
	var owner: = -1
	var progress: = 0.0
	var contender: = -1
	var name: = "A"




	var present: = {}

var flags: Array[Flag] = []
var tickets: Array[float] = []
var game: Node
var _t: = 0.0



var bleed_enabled: = true


func setup(g: Node, positions: Array, teams: int, start_tickets: int) -> void :
	game = g
	tickets.clear()
	for t in teams:
		tickets.append(float(start_tickets))

	var labels: = ["A", "B", "C", "D", "E"]
	for i in positions.size():
		var f: = Flag.new()
		f.position = positions[i]
		f.name = labels[i] if i < labels.size() else str(i)
		flags.append(f)


func _physics_process(delta: float) -> void :
	_t += delta
	if _t < TICK:
		return
	var step: = _t
	_t = 0.0
	for i in flags.size():
		_tick_flag(i, step)
	_bleed(step)




func _tick_flag(i: int, delta: float) -> void :
	var f: Flag = flags[i]
	var present: = {}
	for s in game.soldiers:
		if s.dead or s.downed:
			continue
		if Vector2(s.global_position.x - f.position.x, 
				s.global_position.z - f.position.z).length() > radius:
			continue
		present[s.team] = int(present.get(s.team, 0)) + 1
	f.present = present

	if present.is_empty():
		return










	var team: = -1
	var most: = 0
	var rest: = 0
	for t in present:
		var n: int = present[t]
		if n > most:
			rest += most
			most = n
			team = t
		else:
			rest += n

	var net: = most - rest
	if net <= 0:



		return

	if f.owner == team:
		f.progress = 0.0
		f.contender = -1
		return

	if f.contender != team:
		f.contender = team
		f.progress = 0.0
	var speed: = minf(1.0 + CAPTURE_PER_MAN * float(net - 1), CAPTURE_MAX)
	f.progress += CAPTURE_RATE * delta * speed
	if f.progress < 1.0:
		return

	f.progress = 0.0
	if NEUTRALISE_FIRST and f.owner >= 0:

		f.owner = -1
		f.contender = team
		return
	f.owner = team
	f.contender = -1
	captured.emit(i, team)




func _bleed(delta: float) -> void :
	if not bleed_enabled:
		return
	var held: = []
	for t in tickets.size():
		held.append(0)
	for f in flags:
		if f.owner >= 0:
			held[f.owner] += 1
	var best: int = held.max()
	if best <= 0:
		return
	for t in tickets.size():
		var behind: int = best - held[t]
		if behind > 0:
			tickets[t] = maxf(0.0, tickets[t] - BLEED_PER_POINT * behind * delta)


func held_by(team: int) -> int:
	var n: = 0
	for f in flags:
		if f.owner == team:
			n += 1
	return n




func objective_for(team: int, from: Vector3) -> Vector3:
	var best: = Vector3.ZERO
	var best_d: = 1000000000.0
	var found: = false
	for f in flags:
		if f.owner == team:
			continue
		var d: = from.distance_to(f.position)
		if d < best_d:
			best_d = d
			best = f.position
			found = true
	if found:
		return best


	var far: = Vector3.ZERO
	best_d = -1.0
	for f in flags:
		var d: = from.distance_to(f.position)
		if d > best_d:
			best_d = d
			far = f.position
	return far


func loser() -> int:
	for t in tickets.size():
		if tickets[t] <= 0.0:
			return t
	return -1


func leader() -> int:
	var best: = -1
	var best_v: = -1.0
	for t in tickets.size():
		if tickets[t] > best_v:
			best_v = tickets[t]
			best = t
	return best
