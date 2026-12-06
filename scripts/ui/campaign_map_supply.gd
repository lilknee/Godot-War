class_name CampaignMapSupply
extends RefCounted


static var _cut_a3ea93_1: bool = false
static var _cut_a3ea93_2: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const GROUND: = preload("res://scripts/ui/campaign_map_ground.gd")
const TRAIN_SHOWN: = 240.0
const TRAIN_STAND: = 120.0
const TRAIN_CARS: = 6
const ENGINE_L: = 13.0
const WAGON_L: = 10.0
const TRAIN_W: = 7.0
static var RAIL: = Color(0.22, 0.23, 0.24, 0.9)
static var OK: = Color(0.3, 0.62, 0.36)
static var LOW: = Color(0.86, 0.62, 0.2)
static var DRY: = Color(0.8, 0.22, 0.18)
static func railway(ci: CanvasItem, map, snap: Dictionary, view: Rect2) -> void :
	if not _cut_a3ea93_1:
		_cut_a3ea93_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_supply.gd:railway")
static func overlay(ci: CanvasItem, map, snap: Dictionary, view: Rect2) -> void :
	if not _cut_a3ea93_2:
		_cut_a3ea93_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_supply.gd:overlay")
