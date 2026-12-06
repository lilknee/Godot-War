class_name IedPlace
extends RefCounted





















const MARKS: = preload("res://scripts/ui/ied_marks.gd")
const FIELD: = preload("res://scripts/weapons/ied_field.gd")

static var _cmd_id: = 0

static var pressing: = false
static var press_at: = Vector3.INF

static var look: = -1
static var yaw: = 0.0

static var held: = 0

static var why: = ""
static var _rng: = RandomNumberGenerator.new()



static func in_hand(cmd) -> bool:
	return cmd != null and bool(cmd.get("build_mode")) and int(cmd.get("tool")) == CommandLayer.Tool.IED



static func input(cmd, e: InputEvent) -> bool:
	if cmd == null or cmd.get("game") == null:
		return false
	_bind(cmd)
	if in_hand(cmd):
		return _tool_input(cmd, e)
	pressing = false
	return _marks_input(cmd, e)


static func _bind(cmd) -> void :
	var id: int = cmd.get_instance_id()
	if id == _cmd_id:
		return
	_cmd_id = id
	pressing = false
	press_at = Vector3.INF
	look = -1
	held = 0
	why = ""
	_rng.randomize()


static func _tool_input(cmd, e: InputEvent) -> bool:
	MARKS.ensure(cmd)
	if e is InputEventMouseButton:
		var mb: = e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var at: Vector3 = cmd._ground_under_mouse()
				if at == Vector3.INF:
					return true
				if look < 0 or not IedLooks.allowed(cmd.game, at).has(look):
					_deal(cmd.game, at)
				pressing = true
				press_at = at
				return true
			if pressing:
				pressing = false
				var to: = Ied.wire_end(press_at, cmd._ground_under_mouse(), across(cmd))
				_commit(cmd, press_at, to)
				return true
			return false
		if not pressing:
			return false
		if mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
			pressing = false
			return true
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			look = IedLooks.turn(cmd.game, press_at, look, 1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
			return true
		return false
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).keycode == KEY_ESCAPE and pressing:
		pressing = false
		return true
	return false



static func across(cmd) -> Vector3:
	var cam: Camera3D = cmd.game.view_camera() if cmd.game.has_method("view_camera") else null
	if cam == null:
		return Vector3.RIGHT
	var x: = cam.global_transform.basis.x
	x.y = 0.0
	return x.normalized() if x.length_squared() > 1e-06 else Vector3.RIGHT



static func _deal(g, at: Vector3) -> void :
	look = IedLooks.pick(g, at, _rng)
	yaw = _rng.randf_range( - PI, PI)



static func _commit(cmd, at: Vector3, to: Vector3) -> void :
	var err: = FIELD.place_error(cmd.game, at, to, int(cmd.team))
	if err != "":
		cmd._note_now(err)
		return
	var cost: = int(RtsSettings.cost(CommandLayer.Tool.IED))
	if cmd.budget() < cost:
		cmd._note_now("NOT ENOUGH SUPPLY")
		return
	var l: = look
	var y: = yaw
	_deal(cmd.game, at)
	if Net.puppet():
		cmd._net_send("stake_ied", [at, to, l, y])
		return
	if not cmd.stake_ied(at, to, l, y):
		cmd._note_now("NO ROOM HERE")




static func stake_for(cmd, at: Vector3, to: Vector3, in_look: int, in_yaw: float) -> bool:
	if Net.puppet() or cmd == null or cmd.game == null:
		return false
	if not cmd.tool_available(CommandLayer.Tool.IED):
		return false
	var cost: = int(RtsSettings.cost(CommandLayer.Tool.IED))
	if not cmd.charge(cost):
		return false
	var id: int = FIELD.stake(cmd.game, int(cmd.team), at, to, in_look, in_yaw)
	if id < 0:
		cmd.refund(cost)
		return false
	_send_nearest(cmd, id)
	return true



static func _send_nearest(cmd, id: int) -> void :
	var f = FIELD.of(cmd.game)
	if f == null or not f.pending.has(id):
		return
	var at: Vector3 = f.pending[id].at
	var c: Vector2i = f.pending[id].cell
	var best = null
	var bd: = INF
	for m in cmd.selected_men:
		if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		var s = m.body
		if s.dead or s.downed or int(s.team) != int(cmd.team) or not m.has_method("order_build_at"):
			continue
		var d: float = (s.global_position - at).length()
		if d < bd:
			bd = d
			best = m
	if best != null and cmd.trench != null:
		best.order_build_at(cmd.trench.centre_of(c))



static func _marks_input(cmd, e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).keycode == KEY_ESCAPE and held != 0:
		held = 0
		return true
	if not (e is InputEventMouseButton) or not e.pressed or (e as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return false
	var m = MARKS.find(cmd)
	if m == null:
		held = 0
		return false
	var hit: Dictionary = m.hit((e as InputEventMouseButton).position)
	var part: = String(hit.get("part", ""))
	if part == "detonate":
		var id: = int(hit.get("id", 0))
		held = 0
		cmd.detonate_ied(id)
		return true
	if part == "tag":
		held = int(hit.get("id", 0)) if held != int(hit.get("id", 0)) else 0
		return true
	held = 0
	return false



static func detonate_for(cmd, id: int) -> bool:
	if cmd == null or cmd.game == null:
		return false
	if Net.puppet():
		return cmd._net_send("detonate_ied", [id])
	return FIELD.detonate(cmd.game, id, int(cmd.team))
