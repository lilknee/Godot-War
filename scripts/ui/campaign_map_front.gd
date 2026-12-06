class_name CampaignMapFront
extends Node2D


static var _cut_f8b049_1: bool = false
static var _cut_f8b049_2: bool = false
static var _cut_f8b049_3: bool = false
static var _cut_f8b049_4: bool = false
static var _cut_f8b049_5: bool = false
static var _cut_f8b049_6: bool = false
static var _cut_f8b049_7: bool = false
static var _cut_f8b049_8: bool = false
static var _cut_f8b049_9: bool = false
static var _cut_f8b049_10: bool = false
const SHADER: = preload("res://shaders/campaign_front.gdshader")
const SLIDE_S: = 0.6
const REMAKE_MS: = 500
const CLOUD_M: = 25.0
const CLOUD_HZ: = 8.0
const CLOUD_R: = 300.0
var map
var _mat: ShaderMaterial
var _tex_a: ImageTexture = null
var _tex_b: ImageTexture = null
var _img_b: Image = null
var _cells: = Vector2i.ZERO
var _job: = -1
var _job_mutex: = Mutex.new()
var _job_out: Image = null
var _last_own: = PackedFloat32Array()
var _last_clock: = -1.0
var _asked_ms: = -100000
var _slide_ms: = 0
var clouds: SubViewport = null
var _cloud_mm: MultiMesh = null
var _cloud_ms: = 0
var _clouds_on: = true
func setup(m) -> void :
	if not _cut_f8b049_1:
		_cut_f8b049_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:setup")
func _draw() -> void :
	if not _cut_f8b049_2:
		_cut_f8b049_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:_draw")
func _make_clouds(e: Vector2) -> void :
	if not _cut_f8b049_3:
		_cut_f8b049_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:_make_clouds")
static func _quad() -> ArrayMesh:
	if not _cut_f8b049_4:
		_cut_f8b049_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:_quad")
	var _cut: ArrayMesh
	return _cut
static func _disc() -> ImageTexture:
	if not _cut_f8b049_5:
		_cut_f8b049_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:_disc")
	var _cut: ImageTexture
	return _cut
func tick(snap: Dictionary, zoom: float, _px_scale: float, _night: float) -> void :
	if not _cut_f8b049_6:
		_cut_f8b049_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:tick")
func _picture(own: PackedFloat32Array, cols: int, flips: Array, clock: float) -> void :
	if not _cut_f8b049_7:
		_cut_f8b049_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:_picture")
func _collect() -> void :
	if not _cut_f8b049_8:
		_cut_f8b049_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:_collect")
func _splat(list: Array, k: float) -> void :
	if not _cut_f8b049_9:
		_cut_f8b049_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:_splat")
func finish() -> void :
	if not _cut_f8b049_10:
		_cut_f8b049_10 = true
		print("[demo-cut] res://scripts/ui/campaign_map_front.gd:finish")
