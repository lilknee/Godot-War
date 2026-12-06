class_name QuietField
extends RefCounted

















static var on: bool = not UserArgs.args.has("--noquietfield")
static var _field: QuietUnits = null
static var _arena: WeakRef = null

static var say: bool = UserArgs.args.has("--quietlog")
const SAY_S: = 20.0
static var _say_t: = 0.0



static func wanted(g: Game) -> bool:
	if g == null or g.cfg == null or g.arena == null or Net.puppet():
		return false
	if g.cfg.mode != MatchConfig.Mode.RTS or g.royale != null:
		return false
	return g.campaign == null or g.campaign.onemap == null



static func tick(g: Game, delta: float) -> void :
	if not on or not wanted(g):
		drop()
		return
	if _field == null or _field.game != g or _arena == null or _arena.get_ref() != g.arena:
		_field = QuietUnits.new(g)
		_arena = weakref(g.arena)
	_field.tick(delta)
	if say or g._log:
		_say_t -= delta
		if _say_t <= 0.0:
			_say_t = SAY_S
			print("[quietfield] %s; %d point ticks" % [_field.summary(), LorryPoint.carried])



static func live() -> QuietUnits:
	return _field


static func live_is(q: QuietUnits) -> bool:
	return q != null and q == _field



static func drop() -> void :
	if _field == null:
		return
	_field.release_all()
	if QuietUnits.current == _field:
		QuietUnits.current = null
	_field = null
	_arena = null
