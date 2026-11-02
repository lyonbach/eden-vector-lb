class_name ParallaxField
extends RefCounted

# Deterministic ambient geometry; never shares the gameplay/loot random stream.
const DEPTHS = [0.20, 0.85, 2.10]
var focus: Vector2 = Vector2.ZERO
var enabled: bool = true
var dust: Array[Vector4] = []

func _init() -> void:
	var rng = RandomNumberGenerator.new(); rng.seed = 17813010
	for i in 24:
		dust.append(Vector4(rng.randf(), rng.randf(), rng.randf_range(0.5, 1.2), rng.randf_range(0.08, 0.23)))

func follow(player: Vector2, viewport_size: Vector2, dt: float) -> void:
	if viewport_size.x <= 0 or viewport_size.y <= 0: return
	var target = (player / viewport_size - Vector2.ONE * 0.5).clamp(Vector2.ONE * -0.5, Vector2.ONE * 0.5) if enabled else Vector2.ZERO
	focus = focus.lerp(target, 1.0 - exp(-5.0 * minf(dt, 0.10)))

func offset(layer: int) -> Vector2:
	return -focus * Vector2(70, 46) * DEPTHS[clampi(layer, 0, 2)] if enabled else Vector2.ZERO

func position_at(point: Vector2, layer: int, size: Vector2, travel: float, rate: float) -> Vector2:
	var span = size + Vector2(192, 160)
	var at = point * span + offset(layer) - Vector2(travel * rate * DEPTHS[layer] * size.x, 0)
	return Vector2(fposmod(at.x, span.x), fposmod(at.y, span.y)) - Vector2(96, 80)
