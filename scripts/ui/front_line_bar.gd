class_name FrontLineBar
extends Control


static var _cut_7badb9_1: bool = false
static var _cut_7badb9_2: bool = false
static var _cut_7badb9_3: bool = false
static var _cut_7badb9_4: bool = false
static var _cut_7badb9_5: bool = false
static var _cut_7badb9_6: bool = false
static var _cut_7badb9_7: bool = false
static var _cut_7badb9_8: bool = false
static var _cut_7badb9_9: bool = false
static var _cut_7badb9_10: bool = false
static var _cut_7badb9_11: bool = false
static var _cut_7badb9_12: bool = false
const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const W: = 480.0
const H: = 100.0
const TOP: = 62.0
const RAIL: = 300.0
const GUTTER: = 90.0
const FADE: = 56.0
const DIAMOND: = 6.3
const WHY_S: = 6.0
const WHY_FADE: = 1.5
const EDGE: = 230.0
const BREATH_S: = 5.0
static var off: bool = UserArgs.args.has("--nofrontline")
var c = null
var _seen: = -1
var vm: = {}
var _why: = ""
var _why_gain: = false
var _why_age: = 99.0
var _why_n: = -1
var _breath: = 0.0
var _tick: = 0.0
var _shown: = ""
var _gave_way: = false
const NEWS_S: = 5.0
const NEWS_MOST: = 3
static var news_off: bool = UserArgs.args.has("--nofrontnews")
var _news_t: = -1.0
var _news: Array = []
var news_said: = 0
func setup(campaign) -> void :
	if not _cut_7badb9_1:
		_cut_7badb9_1 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:setup")
static func view(fr: Dictionary, side: int) -> Dictionary:
	if not _cut_7badb9_2:
		_cut_7badb9_2 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:view")
	var _cut: Dictionary
	return _cut
static func under_card(campaign, r: Rect2) -> bool:
	if not _cut_7badb9_3:
		_cut_7badb9_3 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:under_card")
	var _cut: bool
	return _cut
func _process(delta: float) -> void :
	if not _cut_7badb9_4:
		_cut_7badb9_4 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_process")
func _take_news() -> void :
	if not _cut_7badb9_5:
		_cut_7badb9_5 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_take_news")
func _say_news() -> void :
	if not _cut_7badb9_6:
		_cut_7badb9_6 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_say_news")
func screen_parts() -> Array:
	if not _cut_7badb9_7:
		_cut_7badb9_7 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:screen_parts")
	var _cut: Array
	return _cut
func _draw() -> void :
	if not _cut_7badb9_8:
		_cut_7badb9_8 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_draw")
func _zone(m: Vector2, who: int, taker: int, clock: float, grey: = false) -> void :
	if not _cut_7badb9_9:
		_cut_7badb9_9 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_zone")
func _grade(r: Rect2, a: Color, b: Color) -> void :
	if not _cut_7badb9_10:
		_cut_7badb9_10 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_grade")
func _clock(mid: float, b: float, fig: String, word: String, ink: Color) -> void :
	if not _cut_7badb9_11:
		_cut_7badb9_11 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_clock")
func _edge(tone: Color, a: float) -> void :
	if not _cut_7badb9_12:
		_cut_7badb9_12 = true
		print("[demo-cut] res://scripts/ui/front_line_bar.gd:_edge")
