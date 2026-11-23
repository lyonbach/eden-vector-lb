class_name ParallaxField
extends RefCounted

# Deterministic ambient geometry; never shares the gameplay/loot random stream.
const DEPTHS = [0.18, 1.20, 3.00, 4.60]
const FLYBY_DEPTH := 3
const FLYBY_MARGIN := 104.0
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
	return -focus * Vector2(70, 46) * DEPTHS[clampi(layer, 0, DEPTHS.size() - 1)] if enabled else Vector2.ZERO

func position_at(point: Vector2, layer: int, size: Vector2, travel: float, rate: float) -> Vector2:
	var span = size + Vector2(192, 160)
	var at = point * span + offset(layer) - Vector2(travel * rate * DEPTHS[layer] * size.x, 0)
	return Vector2(fposmod(at.x, span.x), fposmod(at.y, span.y)) - Vector2(96, 80)

func object_position(point: Vector2, layer: int, size: Vector2, travel: float, rate: float, extent: float) -> Vector2:
	# Large images only wrap once their entire silhouette is outside the viewport.
	var span = size.x + extent * 2.0
	var at = point * size + offset(layer)
	at.x = fposmod(at.x + extent - travel * rate * DEPTHS[layer] * size.x, span) - extent
	return at

func travel_mote_position(index: int, size: Vector2, elapsed: float) -> Vector2:
	var speed = 148.0 + posmod(index * 53, 115)
	var span = size.x + 100
	var x = fposmod(index * 179.3 - elapsed * speed + offset(2).x, span) - 50
	var band = .06 + float(posmod(index * 7, 17)) / 17.0 * .88
	return Vector2(x, band * size.y + offset(2).y * .4)

func flyby_position(anchor: Vector2, size: Vector2, elapsed: float, speed: float) -> Vector2:
	# Scatter stretches outward along the ship's path. Wrap beyond the longest visible trail.
	var shift := offset(FLYBY_DEPTH)
	var span := size.x + FLYBY_MARGIN * 2.0
	var x := fposmod(anchor.x * span - elapsed * speed + shift.x, span) - FLYBY_MARGIN
	var crossing := clampf(1.0 - x / maxf(size.x, 1.0), 0.0, 1.0)
	var spread := (anchor.y - .5) * crossing * .09
	return Vector2(x, (anchor.y + spread) * size.y + shift.y * .38)
