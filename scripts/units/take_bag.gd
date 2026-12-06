class_name TakeBag
extends RefCounted














var seed: = 0
var size: = 0

var groups: = PackedInt32Array()

var last: = -1
var dealt: = 0
var _order: = PackedInt32Array()
var _at: = 0
var _round: = 0


func setup(p_seed: int, n: int, p_groups: = PackedInt32Array()) -> TakeBag:
	seed = p_seed
	size = maxi(n, 0)
	groups = p_groups
	_order.resize(0)
	_at = 0
	_round = 0
	last = -1
	dealt = 0
	return self


func group_of(i: int) -> int:
	return groups[i] if i >= 0 and i < groups.size() else i



func next() -> int:
	if size <= 0:
		return -1
	if _at >= _order.size():
		_shuffle()
	var v: = _order[_at]
	_at += 1
	last = v
	dealt += 1
	return v



func left() -> int:
	return maxi(_order.size() - _at, 0)


func _swap(i: int, j: int) -> void :
	var tmp: = _order[i]
	_order[i] = _order[j]
	_order[j] = tmp


func _shuffle() -> void :
	_order.resize(size)
	for i in size:
		_order[i] = i
	for i in range(size - 1, 0, -1):
		_swap(i, absi(hash([seed, _round, i])) % (i + 1))


	var prev: = group_of(last) if last >= 0 else -1
	for i in size:
		if group_of(_order[i]) == prev:
			for j in range(i + 1, size):
				if group_of(_order[j]) != prev:
					_swap(i, j)
					break

			if group_of(_order[i]) == prev:
				for j in range(0, i - 1):
					var g: = group_of(_order[j])
					var before: = group_of(_order[j - 1]) if j > 0 else (group_of(last) if last >= 0 else -1)
					var after: = group_of(_order[j + 1])
					if g != prev and group_of(_order[i]) != before and group_of(_order[i]) != after\
					and (i + 1 >= size or g != group_of(_order[i + 1])):
						_swap(i, j)
						break
		prev = group_of(_order[i])
	_round += 1
	_at = 0
