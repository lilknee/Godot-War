class_name MachineSpeed
extends Node

























const VERSION: = 1
const SLICE_USEC: = 3000
const SLICES: = 30
const POINTS: = 48


static var figure: = 0

static var stand_in: = 0

static var _runner: Node = null

var _rates: PackedFloat32Array = PackedFloat32Array()
var _then: Array[Callable] = []
var _done: = 0





static func want(parent: Node, then: Callable) -> void :
	if stand_in > 0:
		figure = stand_in
	if figure > 0:
		if then.is_valid():
			then.call(figure)
		return
	if _runner != null and is_instance_valid(_runner):
		_runner.call("_also", then)
		return
	if parent == null or not is_instance_valid(parent) or not parent.is_inside_tree():
		return


	var r: Node = (load("res://scripts/core/machine_speed.gd") as GDScript).new()
	r.name = "MachineSpeed"

	r.process_mode = Node.PROCESS_MODE_ALWAYS
	r.call("_also", then)
	_runner = r
	parent.add_child(r)



func _also(then: Callable) -> void :
	if then.is_valid():
		_then.append(then)


func _process(_delta: float) -> void :
	var t0: = Time.get_ticks_usec()
	var n: = 0
	var sink: = 0.0
	while Time.get_ticks_usec() - t0 < SLICE_USEC:
		sink += _piece(_done + n)
		n += 1
	var took: = Time.get_ticks_usec() - t0
	_done += n
	if took > 0 and sink == sink:
		_rates.append(float(n) * 1000.0 / float(took))
	if _rates.size() >= SLICES:
		_finish()



func _finish() -> void :
	set_process(false)
	figure = maxi(made_of(_rates), 1)
	if _runner == self:
		_runner = null
	print("[speed] this computer: %d (%d pieces in %d frames)" % [figure, _done, _rates.size()])
	var then: = _then.duplicate()
	_then.clear()
	for c: Callable in then:
		if c.is_valid():
			c.call(figure)
	queue_free()



static func made_of(rates: PackedFloat32Array) -> int:
	if rates.is_empty():
		return 0
	var sorted: = rates.duplicate()
	sorted.sort()
	var take: = maxi(int(sorted.size() / 3.0), 1)
	var sum: = 0.0
	for k in take:
		sum += sorted[sorted.size() - 1 - k]
	return int(round(sum / float(take) * 100.0))



static func _piece(k: int) -> float:
	var acc: = 0.0
	var p: = Vector3(float(k % 17) + 1.0, 0.5, 3.0)
	var kept: Array[float] = []
	var by: = {}
	for j in POINTS:
		var q: = Vector3(float(j), 1.0, float((j * 2) % 7))
		var d: = p.distance_to(q)
		acc += d * 0.5 + q.dot(p.normalized())
		kept.append(d)
		by[j] = d
		if by.has(j - 3):
			acc -= float(by[j - 3]) * 0.01
		p = p.lerp(q, 0.1)
	kept.sort()
	acc += kept[kept.size() >> 1]
	return acc
