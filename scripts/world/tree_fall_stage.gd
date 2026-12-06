class_name TreeFallStage
extends Node














var props: TerrainProps = null
var _every: = 6.0
var _kind: = ExplosionFX.Kind.SHELL
var _max: = 0
var _n: = 0
var _t: = 3.0
var _at: = Vector3.INF
var _done: = {}
var _quiet: = false







func _ready() -> void :
	for a: String in UserArgs.args:
		if a.begins_with("--treefalltest"):
			var v: = a.substr(15).split(",") if a.length() > 15 else PackedStringArray()
			_every = float(v[1]) if v.size() > 1 else 6.0
			_max = int(v[2]) if v.size() > 2 else 0
			var kinds: = {"grenade": ExplosionFX.Kind.GRENADE, 
				"rocket": ExplosionFX.Kind.ROCKET, "shell": ExplosionFX.Kind.SHELL, 
				"bomb": ExplosionFX.Kind.BOMB, "heavy": ExplosionFX.Kind.HEAVY_ARTILLERY, 
				"airbomb": ExplosionFX.Kind.AIR_BOMB}
			if v.size() > 0 and kinds.has(v[0]):
				_kind = kinds[v[0]]
			elif v.size() > 0 and v[0] == "quiet":
				_quiet = true
		elif a.begins_with("--at="):
			var xz: = a.substr(5).split(",")
			if xz.size() >= 2:
				_at = Vector3(float(xz[0]), 0.0, float(xz[1]))


func _process(delta: float) -> void :
	if props == null or Net.puppet():
		set_process(false)
		return
	if TreeBlast.clock_pin < 0.0:
		TreeBlast.clock_pin = Time.get_ticks_msec() * 0.001
	TreeBlast.clock_pin += delta
	RenderingServer.global_shader_parameter_set(&"veh_clock", TreeBlast.clock_pin)
	var game: Node = props.get_parent().get_parent() if props.get_parent() != null else null
	if game == null or not game.has_method(&"on_explosion"):
		return
	_t -= delta
	if _t > 0.0 or (_max > 0 and _n >= _max):
		return
	_t = _every
	var look: Vector3 = _at
	if look == Vector3.INF and game.has_method(&"camera_focus"):
		look = game.call(&"camera_focus")
	if look == Vector3.INF:
		look = Vector3.ZERO
	if _at == Vector3.INF:
		_at = look
	var tree: = _next_tree(_at)
	if tree.is_empty():
		print("[treefall] test: no big tree left near (%.0f, %.0f)" % [_at.x, _at.z])
		set_process(false)
		return
	_done[int(tree.box)] = true
	var p: Vector3 = tree.at
	var pivot = game.get("_cam_pivot")
	if pivot is Node3D:
		(pivot as Node3D).position = Vector3(p.x, 0.0, p.z)

	var right: = Vector3.RIGHT
	var cam: = get_viewport().get_camera_3d() if get_viewport() != null else null
	if cam != null:
		right = cam.global_transform.basis.x
		right.y = 0.0
		right = right.normalized() if right.length_squared() > 0.0001 else Vector3.RIGHT
	var side: = 1.0 if _n % 2 == 0 else -1.0
	var at: = p + right * side * 0.45 + Vector3.UP * 1.2
	_n += 1
	print("[treefall] round %d (%s) into the %s at (%.1f, %.1f)" % [_n, 
		"quiet" if _quiet else ExplosionFX.Kind.keys()[_kind], String(tree.id), p.x, p.z])
	if _quiet:
		if not props.on_log.is_valid() and game.has_method(&"_on_log"):
			props.on_log = Callable(game, &"_on_log")
		for felled: Dictionary in props.blast(at, 3.0 * 1.7, 3.6 * 1.7):
			if game.has_method(&"_after_geometry_change") and int(felled.box) >= 0:
				game.call(&"_after_geometry_change", PackedInt32Array([int(felled.box)]), [felled.rect])
		return
	game.call(&"on_explosion", at, 1, - right * side, 1.0, _kind)




func _next_tree(at: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_d: = INF
	for t: Dictionary in props._standing:
		if t.down or _done.has(int(t.box)) or int(t.box) < 0:
			continue
		var b: Dictionary = props._arena.boxes[int(t.box)]
		if not b.get("tree", false):
			continue
		var d: = Vector2(t.at.x - at.x, t.at.z - at.z).length()
		if props._near_structure(t.at, 9.0):
			d += 1000.0
		if d < best_d:
			best_d = d
			best = t
	return best
