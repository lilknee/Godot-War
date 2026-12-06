class_name HuntWorks
extends RefCounted


static var _cut_3cd577_1: bool = false
static var _cut_3cd577_2: bool = false
static var _cut_3cd577_3: bool = false
static var _cut_3cd577_4: bool = false
const HALT_R: = 45.0
const HALT_S: = 40.0
const APART: = 120.0
const MOST: = 3
const KEEP: = 250.0
var hunt = null
var game: Node = null
var _seen: = {}
var _staked: = {}
var positions: = 0
func _init(h) -> void :
	if not _cut_3cd577_1:
		_cut_3cd577_1 = true
		print("[demo-cut] res://scripts/ai/hunt_works.gd:_init")
func ai_dig(p) -> void :
	if not _cut_3cd577_2:
		_cut_3cd577_2 = true
		print("[demo-cut] res://scripts/ai/hunt_works.gd:ai_dig")
func _middle(p) -> Vector3:
	if not _cut_3cd577_3:
		_cut_3cd577_3 = true
		print("[demo-cut] res://scripts/ai/hunt_works.gd:_middle")
	var _cut: Vector3
	return _cut
func _threat(p, mid: Vector3) -> Vector3:
	if not _cut_3cd577_4:
		_cut_3cd577_4 = true
		print("[demo-cut] res://scripts/ai/hunt_works.gd:_threat")
	var _cut: Vector3
	return _cut
