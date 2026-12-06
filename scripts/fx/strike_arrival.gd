class_name StrikeArrival
extends RefCounted

























const CAP: = 256

const MIN_WAIT: = 0.02


static var on: = not UserArgs.args.has("--oldstrikes")


static var tally: = {"held": 0, "landed": 0, "full": 0, "dropped": 0}

static var pictures: = 0

static var _now: = 0.0
static var _arena: Object = null
static var _n: = 0
static var _due: = PackedFloat64Array()
static var _at: = PackedVector3Array()
static var _along: = PackedVector3Array()
static var _normal: = PackedVector3Array()

static var _flags: = PackedByteArray()
static var _cls: Array[SoldierClass] = []




static func hold(game: Game, cls: SoldierClass, at: Vector3, along: Vector3, normal: Vector3, 
		skipped: bool, seen: bool, wait: float) -> bool:
	if not on or wait < MIN_WAIT:
		return false
	if _due.is_empty():
		_due.resize(CAP)
		_at.resize(CAP)
		_along.resize(CAP)
		_normal.resize(CAP)
		_flags.resize(CAP)
		_cls.resize(CAP)
	if game.arena != _arena:
		_drop()
		_arena = game.arena
	if _n >= CAP:
		tally["full"] += 1
		return false
	var i: = _n
	_n += 1
	_due[i] = _now + wait
	_at[i] = at
	_along[i] = along
	_normal[i] = normal
	_flags[i] = (1 if skipped else 0) | (2 if seen else 0)
	_cls[i] = cls
	tally["held"] += 1
	return true



static func tick(game: Game, delta: float) -> void :
	_now += delta
	if _n == 0:
		return
	if game.arena != _arena:
		_drop()
		_arena = game.arena
		return
	var k: = 0
	while k < _n:
		if _due[k] > _now:
			k += 1
			continue
		var f: int = _flags[k]
		var skipped: = (f & 1) != 0
		if (f & 2) != 0:
			game._strike_picture(_cls[k], _at[k], _along[k], _normal[k], skipped)


		if game.audio != null:
			game.audio.play("ricochet" if skipped else "impact_stone", _at[k], 1.0, 0.0)
		tally["landed"] += 1

		_n -= 1
		if k < _n:
			_due[k] = _due[_n]
			_at[k] = _at[_n]
			_along[k] = _along[_n]
			_normal[k] = _normal[_n]
			_flags[k] = _flags[_n]
			_cls[k] = _cls[_n]
		_cls[_n] = null



static func held() -> int:
	return _n


static func _drop() -> void :
	tally["dropped"] += _n
	for i in _n:
		_cls[i] = null
	_n = 0
