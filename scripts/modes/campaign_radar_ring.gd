class_name CampaignRadarRing
extends RearmRing


static var _cut_2225df_1: bool = false
static var _cut_2225df_2: bool = false
static var _cut_2225df_3: bool = false
static var _cut_2225df_4: bool = false
var radius: = 40.0
func place(at: Vector3, r: float) -> void :
	if not _cut_2225df_1:
		_cut_2225df_1 = true
		print("[demo-cut] res://scripts/modes/campaign_radar_ring.gd:place")
var _ground: = 0.0
func warn(frac: float, left: float) -> void :
	if not _cut_2225df_2:
		_cut_2225df_2 = true
		print("[demo-cut] res://scripts/modes/campaign_radar_ring.gd:warn")
var warned_frac: = 0.0
var warned_left: = 0.0
static var live: Array = []
func _exit_tree() -> void :
	if not _cut_2225df_3:
		_cut_2225df_3 = true
		print("[demo-cut] res://scripts/modes/campaign_radar_ring.gd:_exit_tree")
func _arc(a0: float, a1: float, c: Color, lift: = 0.0, w: = WIDTH) -> void :
	if not _cut_2225df_4:
		_cut_2225df_4 = true
		print("[demo-cut] res://scripts/modes/campaign_radar_ring.gd:_arc")
class RadioLine extends CanvasLayer:
	const SHOW: = 5.0
	const RG: = preload("res://scripts/ui/campaign_glass.gd")
	var _draw_node: Control
	var _head: = ""
	var _words: = ""
	var _secs: = 0.0
	var _left: = 0.0
	var _born: = 0
	func _init() -> void :
		pass
	func say(head: String, words: String, secs: float) -> void :
		pass
	func shown() -> String:
		var _cut: String
		return _cut
	func _process(delta: float) -> void :
		pass
	func _paint() -> void :
		pass
