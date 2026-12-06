class_name MapPhoto
extends RefCounted



























const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")


const PX: = 1024


const HIGH: = 140.0
const FAR: = 260.0

const FRAMES: = 3

static var window_samples_on: = not UserArgs.args.has("--oldphotosamples")

static var dump_to: = _dump_arg()

const HIDE: = ["snowfall", "shroud"]

const LATE_S: = 1.5


const BRIGHT: = 0.86
const CONTRAST: = 1.1
const SATURATE: = 0.85

static var off: bool = UserArgs.args.has("--nomapphoto")

static var tex: ImageTexture = null

static var version: = 0

static var _of: = 0
static var _taking: = false
static var _late_for: = 0



static func wanted() -> bool:
	return not off and HUD_LOOK.on and DisplayServer.get_name() != "headless"



static func for_game(g: Node) -> ImageTexture:
	if tex == null or g == null or not is_instance_valid(g):
		return null
	var arena = g.get("arena")
	if arena == null or not is_instance_valid(arena):
		return null
	return tex if (arena as Object).get_instance_id() == _of else null




static func take(g: Node) -> void :
	if not wanted() or _taking or g == null or not is_instance_valid(g) or not g.is_inside_tree():
		return
	var arena = g.get("arena")
	if arena == null or not is_instance_valid(arena):
		return

	var tm = g.get("tester_menu")
	if tm != null and is_instance_valid(tm) and bool(tm.get("visible")):
		return
	var id: int = (arena as Object).get_instance_id()
	if id == _of and tex != null:
		return


	var war_photo = load("res://scripts/ui/war_table_photo.gd")
	if war_photo.wanted(g):
		await war_photo.take(g)
		return
	_taking = true
	var t0: = Time.get_ticks_usec()
	var half: float = maxf(float(arena.get("half")), 1.0)
	var vp: = SubViewport.new()
	vp.name = "MapPhoto"

	vp.process_mode = Node.PROCESS_MODE_ALWAYS
	vp.size = Vector2i(PX, PX)
	vp.world_3d = g.get_viewport().world_3d
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE



	var ss: = 1
	if window_samples_on:
		vp.msaa_3d = g.get_viewport().msaa_3d
		if vp.msaa_3d == Viewport.MSAA_DISABLED:
			ss = 2
			vp.size = Vector2i(PX * ss, PX * ss)
	else:
		vp.msaa_3d = Viewport.MSAA_2X
	var cam: = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = half * 2.0
	cam.near = 1.0
	cam.far = FAR

	cam.cull_mask = Game._surface_cull_mask()
	cam.position = Vector3(0.0, HIGH, 0.0)

	cam.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	vp.add_child(cam)
	g.add_child(vp)
	cam.current = true



	var hid: Array = []
	for member in HIDE:
		var n = g.get(member)
		if n != null and is_instance_valid(n) and n is Node3D and (n as Node3D).visible:
			(n as Node3D).visible = false
			hid.append(n)
	var tree: = g.get_tree()
	for _i in FRAMES:
		await tree.process_frame
	var img: Image = null
	if is_instance_valid(vp):
		img = vp.get_texture().get_image()
		vp.queue_free()
	for n in hid:
		if is_instance_valid(n):
			(n as Node3D).visible = true
	_taking = false
	var ms: = float(Time.get_ticks_usec() - t0) / 1000.0
	if img == null or img.is_empty() or _blank(img):
		print("[mapphoto] no picture (it came back %s): the table keeps its paper" % (
			"empty" if img == null or img.is_empty() else "all one colour"))
		return

	if not is_instance_valid(g) or g.get("arena") == null or (g.get("arena") as Object).get_instance_id() != id:
		return
	if img.is_compressed():
		img.decompress()
	if ss > 1:
		img.resize(PX, PX, Image.INTERPOLATE_BILINEAR)
	img.adjust_bcs(BRIGHT, CONTRAST, SATURATE)
	if dump_to != "":
		img.save_png(dump_to)
	img.generate_mipmaps()
	tex = ImageTexture.create_from_image(img)
	_of = id
	version += 1
	print("[mapphoto] the arena's %.0f m in %d px, %.1f ms (%s)" % [half * 2.0, PX, ms, 
		"under the loading card" if g.get_node_or_null(^"Loading") != null else (
		"under FRONTLINES' map, before the reveal" if CampaignBuild.building() else "no loading card: a --nomenu run")])


static func _dump_arg() -> String:
	for a: String in UserArgs.args:
		if a.begins_with("--mapphotodump="):
			return a.substr(15)
	return ""




static func give(img: Image, arena_id: int) -> void :
	tex = ImageTexture.create_from_image(img)
	_of = arena_id
	version += 1



static func later(g: Node) -> void :
	if not wanted() or g == null or not is_instance_valid(g) or not g.is_inside_tree():
		return
	var arena = g.get("arena")
	if arena == null or not is_instance_valid(arena):
		return
	var id: int = (arena as Object).get_instance_id()
	if id == _late_for or (id == _of and tex != null):
		return
	_late_for = id
	await g.get_tree().create_timer(LATE_S).timeout




	while is_instance_valid(g) and g.is_inside_tree() and (g.get_node_or_null(^"Loading") != null\
	or LoadSlices.active or CampaignBuild.building()):
		await g.get_tree().create_timer(0.5).timeout
	if is_instance_valid(g) and g.is_inside_tree():
		await take(g)



static func _blank(img: Image) -> bool:
	var lo: = 1.0
	var hi: = 0.0
	var w: = img.get_width()
	var h: = img.get_height()
	for j in 8:
		for i in 8:
			var c: = img.get_pixel(int((float(i) + 0.5) * float(w) / 8.0), int((float(j) + 0.5) * float(h) / 8.0))
			var l: = c.get_luminance()
			lo = minf(lo, l)
			hi = maxf(hi, l)
	return hi - lo < 0.02
