class_name PanelPiece
extends RefCounted













enum Role{PIER, SILL, HEAD, CROSS, LINTEL, GABLE, HALF}

var id: = 0

var wall: = 0
var section: = 0
var k: = 0
var role: = Role.PIER


var hole: = -1

var t0: = 0.0
var t1: = 0.0
var y0: = 0.0
var y1: = 0.0
var bearing: = true


var weight: = 0.0
var hp: = 1.0
var alive: = true

var box_id: = -1

var shape: CollisionShape3D = null

var aabb: = AABB()


func width() -> float:
	return t1 - t0


func height() -> float:
	return y1 - y0
