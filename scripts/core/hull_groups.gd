class_name HullGroups
extends RefCounted




















static var on: = not UserArgs.args.has("--nohullgroups")

static var _groups: = {}



static var _held: = {}



static func clear() -> void :
	_groups.clear()
	_held.clear()



static func drop(n: int) -> void :
	_groups.erase(n)



static func hold_set(nums: Array) -> void :
	_held.clear()
	for n in nums:
		_held[int(n)] = true



static func assign(n: int, hulls: Array) -> bool:
	if not on or n < 1:
		return false
	var take: Array = []
	for v in hulls:
		if v != null and is_instance_valid(v) and not v.dead and not take.has(v):
			take.append(v)
	if take.is_empty():
		return false
	for k in _groups.keys():
		var g: Array = _groups[k]
		for v in take:
			g.erase(v)
		if g.is_empty():
			_groups.erase(k)
	_groups[n] = take
	return true



static func leave(hulls: Array) -> void :
	for k in _groups.keys():
		var g: Array = _groups[k]
		for v in hulls:
			g.erase(v)
		if g.is_empty():
			_groups.erase(k)



static func of_number(n: int) -> Array:
	if not on or not _groups.has(n):
		return []
	var g: Array = _groups[n]
	for i in range(g.size() - 1, -1, -1):
		var v = g[i]
		if v == null or not is_instance_valid(v) or v.dead:
			g.remove_at(i)
	if g.is_empty():
		_groups.erase(n)
		return []
	return g



static func number_of(v) -> int:
	if not on:
		return 0
	for k in _groups:
		if (_groups[k] as Array).has(v):
			return int(k)
	return 0



static func numbers() -> Array:
	var out: Array = []
	for k in _groups.keys():
		if not of_number(int(k)).is_empty():
			out.append(int(k))

	for k in _held.keys():
		if not out.has(int(k)):
			out.append(int(k))
	return out




static func free_number(taken: Array) -> int:
	for n in range(1, SquadBook.NUMBERS + 1):
		if not taken.has(n) and not _groups.has(n) and not _held.has(n):
			return n
	var n: = SquadBook.NUMBERS + 1
	while _groups.has(n) or _held.has(n):
		n += 1
	return n



static func key_of(n: int) -> int:
	return n if n >= 1 and n <= SquadBook.NUMBERS else 0
