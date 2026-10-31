class_name WeaponSpec
extends Resource

@export var id: String = "pulse"
@export var title: String = "PULSE"
@export var description: String = "Hızlı enerji mermileri."
@export var damage: PackedFloat32Array = [8, 9, 10, 11, 12]
@export var intervals: PackedFloat32Array = [0.20, 0.20, 0.19, 0.19, 0.18]
@export var rays: PackedInt32Array = [1, 2, 3, 3, 5]
@export var pierce: PackedInt32Array = [1, 1, 1, 1, 1]
@export var lengths: PackedFloat32Array = [24, 26, 28, 30, 32]
@export var costs: Array[Dictionary] = []
@export var milestones: PackedInt32Array = [0, 1, 2, 3]

func spread(level: int) -> Array[float]:
	var count: int = rays[clampi(level - 1, 0, rays.size() - 1)]
	var angles: Array[float] = []
	for i in count:
		angles.append((float(i) - float(count - 1) * 0.5) * (0.105 if id == "pulse" else 0.12))
	return angles
