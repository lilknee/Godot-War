extends RefCounted














static func enter(owner: int, objects: Array, rng: Object) -> void :
	WorkerThreadPool.defilade_crew_enter(owner, objects, rng)


static func leave() -> void :
	WorkerThreadPool.defilade_crew_leave()


static func owner() -> int:
	return WorkerThreadPool.defilade_crew_owner()
