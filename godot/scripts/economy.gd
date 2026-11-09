class_name Economy
extends RefCounted

static func asteroid_loot(world,entity: Dictionary) -> void:
	var grade = int(entity.get("vein",1))
	if entity.get("motherlode",false):
		for piece in 5: world.loot(entity.p,entity.ore,2)
		return
	if grade==0 or (entity.get("split",false) and world.rng.randf()>.18): return
	var count = 2 if grade==3 else 1
	for piece in count: world.loot(entity.p,entity.ore,3 if grade==3 else 2)

static func grade(rng: RandomNumberGenerator) -> int:
	var roll = rng.randf()
	return 0 if roll<.25 else 1 if roll<.91 else 3

static func research_price(tier: int) -> float:
	return 1.15+minf(.55,tier*.005)
