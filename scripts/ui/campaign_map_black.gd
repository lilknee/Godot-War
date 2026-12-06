class_name CampaignMapBlack
extends Node2D










const FOG_A: = 0.62




static var old_frame: bool = UserArgs.args.has("--oldblackframe")

var map = null
var _frame: Node2D = null
var _mat: ShaderMaterial = null
var _seen: = Vector3i(-1, -1, -1)
static var _shader: Shader = null


func setup(m) -> void :
	map = m
	name = "Black"
	if _shader == null:
		_shader = Shader.new()
		_shader.code = "\nshader_type canvas_item;\nuniform sampler2D sight_tex : filter_linear, repeat_disable;\nuniform float sight_k = 1.0;\nuniform vec2 sight_o = vec2(0.0);\nuniform float fog_a = 0.62;\nvoid fragment() {\n\tfloat f = texture(TEXTURE, UV).r;\n\tfloat s = texture(sight_tex, UV * sight_k + sight_o).r;\n\tfloat found = smoothstep(0.08, 0.92, max(f, s));\n\tfloat ins = smoothstep(0.1, 0.9, s);\n\tCOLOR = vec4(0.0, 0.0, 0.0, mix(1.0, fog_a, found) * (1.0 - ins));\n}\n"













	_mat = ShaderMaterial.new()
	_mat.shader = _shader
	_mat.set_shader_parameter("fog_a", FOG_A)
	material = _mat

	_frame = Node2D.new()
	_frame.name = "BlackFrame"
	_frame.draw.connect(_draw_frame)
	add_child(_frame)
	_frame.use_parent_material = false


func _process(_delta: float) -> void :
	var sh = BlackFog.shroud()
	visible = sh != null
	if sh == null:
		return

	var v: = Vector3i(int(sh.version), int(sh.sight.version) if sh.sight != null else 0, WarTablePhoto.version)
	if v != _seen:
		_seen = v
		queue_redraw()
		_frame.queue_redraw()



func _square(sh) -> Rect2:
	var w: Rect2 = sh.world_rect()
	var o: Vector2 = map.campaign.front.centre_of(map.campaign.built)
	return Rect2(w.position + o, w.size)


func _draw() -> void :
	var sh = BlackFog.shroud()
	if sh == null or map == null or map.campaign == null:
		return
	var w: Rect2 = sh.world_rect()
	var sr: Rect2 = sh.sight_rect()
	_mat.set_shader_parameter("sight_tex", sh.sight_texture())
	_mat.set_shader_parameter("sight_k", w.size.x / maxf(sr.size.x, 0.001))
	_mat.set_shader_parameter("sight_o", (w.position - sr.position) / maxf(sr.size.x, 0.001))
	draw_texture_rect(sh._tex, _square(sh), false)


func _draw_frame() -> void :
	var sh = BlackFog.shroud()
	if sh == null or map == null or map.campaign == null:
		return
	var r: = _square(sh)
	var big: = _frame_reach(r)
	var k: = Color(0.0, 0.0, 0.0, 1.0)
	_frame.draw_rect(Rect2(big.position, Vector2(big.size.x, r.position.y - big.position.y)), k)
	_frame.draw_rect(Rect2(Vector2(big.position.x, r.end.y), Vector2(big.size.x, big.end.y - r.end.y)), k)
	_frame.draw_rect(Rect2(Vector2(big.position.x, r.position.y), Vector2(r.position.x - big.position.x, r.size.y)), k)
	_frame.draw_rect(Rect2(Vector2(r.end.x, r.position.y), Vector2(big.end.x - r.end.x, r.size.y)), k)




func _frame_reach(r: Rect2) -> Rect2:
	var wt = map.get("war_table")
	if old_frame or wt == null or not is_instance_valid(wt):
		return r.grow(40000.0)
	if WarTablePhoto.for_game(map.campaign.game) == null:
		return r
	var a: Rect2 = WarTablePhoto.area
	return Rect2(a.position + (wt as WarTable).origin, a.size).merge(r)
