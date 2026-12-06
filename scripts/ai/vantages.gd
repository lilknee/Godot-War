class_name Vantages
extends RefCounted















enum Kind{FLOOR1, TOWER, BLOCK_WINDOW, BLOCK_ROOF}




class Vantage:
	var holder = null
	var kind: = Kind.FLOOR1
	var at: = Vector3.ZERO
	var height: = 0.0
	var facing: = Vector3.ZERO
	var slots: Array = []
	var access: = Vector3.ZERO
	var climb_s: = 0.0
	var risk: = 0.0




static func near(_game, _team: int, _centre: Vector3, _radius: float, _toward: = Vector3.INF, _most: = 4) -> Array:
	return []




static func occupy(_v: Vantage, _men: Array, _most: = 1) -> int:
	return 0



static func lost(v: Vantage) -> bool:
	return v == null or not is_instance_valid(v.holder)
