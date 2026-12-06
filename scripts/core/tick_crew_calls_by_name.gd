extends RefCounted







static func enter(owner: int, objects: Array, rng: Object) -> void :
	WorkerThreadPool.call(&"defilade_crew_enter", owner, objects, rng)


static func leave() -> void :
	WorkerThreadPool.call(&"defilade_crew_leave")


static func owner() -> int:
	return WorkerThreadPool.call(&"defilade_crew_owner")
