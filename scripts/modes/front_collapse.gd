class_name FrontCollapse
extends RefCounted


static var _cut_03321f_1: bool = false
static var _cut_03321f_2: bool = false
static var _cut_03321f_3: bool = false
const SECONDS: = 12.0
const EVERY: = 0.3
const EACH: = 2
const HOLD: = 3.5
static var on: bool = not UserArgs.args.has("--nofrontcollapse")
var side: = -1
var gave_up: = 0
var _t: = 0.0
var _step: = 0.0
var _last_up: = 0.0
var _queue: Array = []
static func wanted(c, vic) -> bool:
	if not _cut_03321f_1:
		_cut_03321f_1 = true
		print("[demo-cut] res://scripts/modes/front_collapse.gd:wanted")
	var _cut: bool
	return _cut
func begin(c, broken: int) -> void :
	if not _cut_03321f_2:
		_cut_03321f_2 = true
		print("[demo-cut] res://scripts/modes/front_collapse.gd:begin")
func tick(c, delta: float) -> bool:
	if not _cut_03321f_3:
		_cut_03321f_3 = true
		print("[demo-cut] res://scripts/modes/front_collapse.gd:tick")
	var _cut: bool
	return _cut
