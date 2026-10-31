class_name SideWeaponSpec
extends Resource

@export var id: String = "pulse"
@export var title: String = "SIDE PULSE"
@export var description: String = "İki yandan açılı savunma atışı."
@export var damage: PackedFloat32Array = [6, 8, 10]
@export var intervals: PackedFloat32Array = [0.95, 0.88, 0.82]
@export var lengths: PackedFloat32Array = [20, 26, 32]
@export var pierce: PackedInt32Array = [1, 1, 1]
@export var milestones: PackedInt32Array = [0, 1, 3]
@export var costs: Array[Dictionary] = []
@export var angle: float = 1.15
@export var color: Color = Color("93baff")
