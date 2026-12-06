class_name CombatScheduler
extends RefCounted














































enum Job{PERCEIVE, THINK, PATH}




const DEFAULT_BUDGET_US: = 4200
const MIN_BUDGET_US: = 2200
const MAX_BUDGET_US: = 9000











const MAX_PER_TICK: = [34, 22, 6]















const STALE_US: = [350000, 450000, 800000]




const OVERFLOW_MAX: = 10





const PATH_SECOND_CUTOFF_US: = 2400




const ORDER: = [Job.PATH, Job.PERCEIVE, Job.THINK, 
	Job.PERCEIVE, Job.THINK, Job.PERCEIVE]

var _queues: = [[], [], []]
var _heads: = [0, 0, 0]


var _pending: = [{}, {}, {}]
var _cursor: = 0
var max_paths_per_tick: = 6

var last_us: = 0
var last_counts: = [0, 0, 0]
var max_age_ms: = 0.0




var worst_age_ms: = 0.0
var overflow_runs: = 0



var served: = [0, 0, 0]








func sustainable_hz(_job: int, preferred_hz: float, _active_actors: int) -> float:
	return preferred_hz


func reset() -> void :
	_queues = [[], [], []]
	_heads = [0, 0, 0]
	_pending = [{}, {}, {}]
	_cursor = 0
	max_paths_per_tick = MAX_PER_TICK[Job.PATH]
	last_us = 0
	last_counts = [0, 0, 0]
	max_age_ms = 0.0
	worst_age_ms = 0.0
	overflow_runs = 0
	served = [0, 0, 0]




func request(job: int, brain: Node) -> bool:
	if job < Job.PERCEIVE or job > Job.PATH or brain == null\
	or not is_instance_valid(brain):
		return false
	var id: = brain.get_instance_id()
	var pending: Dictionary = _pending[job]
	if pending.has(id):
		return true
	pending[id] = Time.get_ticks_usec()
	var queue: Array = _queues[job]
	queue.append(brain)
	return true












func tick(budget_us: int = DEFAULT_BUDGET_US, half: = 0) -> void :
	var started: = Time.get_ticks_usec()
	var counts: = [0, 0, 0]
	if half == 2:
		counts = last_counts.duplicate()
	var age_ms: = 0.0





	if TickCrew.looks_ready(pending_count(Job.PERCEIVE)):
		_looks.clear()
		age_ms = maxf(age_ms, take_looks(counts, started, _looks))
		TickCrew.run_looks(_looks)
		_looks.clear()

	while Time.get_ticks_usec() - started < budget_us:
		var picked: = _pick(counts, started)
		if picked.is_empty():
			break
		age_ms = maxf(age_ms, _run(picked, started, counts))




	var extra: = 0
	while extra < OVERFLOW_MAX and half != 1:
		var job: = _oldest_overdue()
		if job < 0:
			break
		var brain: = _pop(job)
		if brain == null:
			continue
		age_ms = maxf(age_ms, _run_one(brain, job, started, counts))
		extra += 1
	overflow_runs += extra

	last_us = Time.get_ticks_usec() - started
	last_counts = counts
	max_age_ms = maxf(max_age_ms * 0.92, age_ms)
	worst_age_ms = maxf(worst_age_ms, age_ms)




var _looks: Array = []


func take_looks(counts: Array, started: int, into: Array) -> float:
	var age: = 0.0
	var limit: int = MAX_PER_TICK[Job.PERCEIVE]
	while counts[Job.PERCEIVE] < limit:
		var brain: = _pop(Job.PERCEIVE)
		if brain == null:
			break
		var queued_at: int = int(brain.get_meta(&"_ai_queued_at", started))
		age = maxf(age, float(Time.get_ticks_usec() - queued_at) * 0.001)
		brain.remove_meta(&"_ai_queued_at")
		counts[Job.PERCEIVE] += 1
		served[Job.PERCEIVE] += 1
		into.append(brain)
	return age




func _pick(counts: Array, started: int) -> Array:
	for _try in ORDER.size():
		var candidate: int = ORDER[_cursor]
		_cursor = (_cursor + 1) % ORDER.size()
		var limit: int = max_paths_per_tick if candidate == Job.PATH\
		else MAX_PER_TICK[candidate]
		if counts[candidate] >= limit:
			continue
		if candidate == Job.PATH and counts[Job.PATH] >= 1\
		and Time.get_ticks_usec() - started >= PATH_SECOND_CUTOFF_US:
			continue
		var brain: = _pop(candidate)
		if brain != null:
			return [brain, candidate]
	return []


func _run(picked: Array, started: int, counts: Array) -> float:
	if picked.is_empty():
		return 0.0
	return _run_one(picked[0], picked[1], started, counts)


func _run_one(brain: Node, job: int, started: int, counts: Array) -> float:
	var queued_at: int = int(brain.get_meta(&"_ai_queued_at", started))
	var age: = float(Time.get_ticks_usec() - queued_at) * 0.001
	brain.remove_meta(&"_ai_queued_at")
	match job:
		Job.PERCEIVE:
			brain.run_scheduled_perception()
		Job.THINK:
			brain.run_scheduled_think()
		Job.PATH:
			brain.run_scheduled_path()
	counts[job] += 1
	served[job] += 1
	return age






func _oldest_overdue() -> int:
	var now: = Time.get_ticks_usec()
	var worst: = -1
	var worst_over: = 0
	for job in 3:
		var brain: = _peek(job)
		if brain == null:
			continue
		var queued_at: int = int((_pending[job] as Dictionary).get(
			brain.get_instance_id(), now))
		var over: int = (now - queued_at) - int(STALE_US[job])
		if over > 0 and over > worst_over:
			worst_over = over
			worst = job
	return worst


func pending_count(job: int) -> int:
	return maxi((_queues[job] as Array).size() - int(_heads[job]), 0)


func telemetry() -> String:
	return " aiq=%d/%d/%d ai=%dus[%d/%d/%d] age=%.0fms(pk%.0f) srv=%d/%d/%d ovf=%d" % [
		pending_count(Job.PERCEIVE), pending_count(Job.THINK), 
		pending_count(Job.PATH), last_us, 
		last_counts[Job.PERCEIVE], last_counts[Job.THINK], 
		last_counts[Job.PATH], max_age_ms, worst_age_ms, 
		served[Job.PERCEIVE], served[Job.THINK], served[Job.PATH], 
		overflow_runs]




func _peek(job: int) -> Node:
	var queue: Array = _queues[job]
	var head: int = _heads[job]
	while head < queue.size():




		var brain = queue[head]
		if brain != null and is_instance_valid(brain)\
		and (_pending[job] as Dictionary).has(brain.get_instance_id()):
			return brain
		head += 1
		_heads[job] = head
	_compact(job)
	return null


func _pop(job: int) -> Node:
	var queue: Array = _queues[job]
	var head: int = _heads[job]
	while head < queue.size():
		var brain = queue[head]
		head += 1
		_heads[job] = head
		if brain == null or not is_instance_valid(brain):
			continue
		var id: int = brain.get_instance_id()
		var pending: Dictionary = _pending[job]
		if not pending.has(id):
			continue
		var queued_at: int = int(pending[id])
		pending.erase(id)


		brain.set_meta(&"_ai_queued_at", queued_at)
		_compact(job)
		return brain
	_compact(job)
	return null


func _compact(job: int) -> void :
	var queue: Array = _queues[job]
	var head: int = _heads[job]
	if head >= queue.size():
		queue.clear()
		_heads[job] = 0
	elif head >= 64 and head * 2 >= queue.size():
		_queues[job] = queue.slice(head)
		_heads[job] = 0
