class_name CampaignSectorGround
extends Node2D


static var _cut_9597ce_1: bool = false
static var _cut_9597ce_2: bool = false
static var _cut_9597ce_3: bool = false
static var _cut_9597ce_4: bool = false
var fields: Texture2D = null
var photo: Texture2D = null
static var PHOTO_TONE: = Color(0.9, 0.905, 0.92)
var tracks: = PackedVector2Array()
var trenches: Array[PackedVector2Array] = []
var crowns: MultiMeshInstance2D = null
var painted: = false
var roofs: MultiMeshInstance2D = null
var blocks: MultiMeshInstance2D = null
var craters: MultiMeshInstance2D = null
var crater_n: = 0
func _draw() -> void :
	if not _cut_9597ce_1:
		_cut_9597ce_1 = true
		print("[demo-cut] res://scripts/ui/campaign_sector_ground.gd:_draw")
func set_near(near: bool) -> void :
	if not _cut_9597ce_2:
		_cut_9597ce_2 = true
		print("[demo-cut] res://scripts/ui/campaign_sector_ground.gd:set_near")
func set_photo(tex: Texture2D) -> void :
	if not _cut_9597ce_3:
		_cut_9597ce_3 = true
		print("[demo-cut] res://scripts/ui/campaign_sector_ground.gd:set_photo")
func free_all() -> void :
	if not _cut_9597ce_4:
		_cut_9597ce_4 = true
		print("[demo-cut] res://scripts/ui/campaign_sector_ground.gd:free_all")
