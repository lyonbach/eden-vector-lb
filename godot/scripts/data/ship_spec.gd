class_name ShipSpec
extends Resource

@export var id: String = "kestrel"
@export var title: String = "KESTREL"
@export var role: String = "İZCİ"
@export var description: String = "Hafif gövde. Keskin manevralar."
@export var hull: float = 90.0
@export var shield: float = 65.0
@export var speed: float = 530.0
@export var magnet: float = 190.0
@export var starting_level: int = 1
@export var accent: Color = Color("79edcb")
@export var ratings: PackedInt32Array = [5, 2, 3]
@export var art: Texture2D
@export var generation: int = 0
@export var weapon_power: float = 1.0
@export var specialty: String = "scout"
