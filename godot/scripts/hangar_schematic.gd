extends Control

const Atlas := preload("res://scripts/atlas_ui.gd")
const GRID := Color("c09d801f")
const MOUNTS := preload("res://scripts/ship_fittings.gd")

var ship: ShipSpec
var regions: Array = []
var accent := Atlas.COPPER
var pulse := 0.0
var redraw_in := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visibility_changed.connect(_update_processing)
	_update_processing()

func _update_processing() -> void:
	set_process(is_visible_in_tree())

func set_ship(spec: ShipSpec) -> void:
	if ship == spec:
		return
	ship = spec
	queue_redraw()

func highlight(next_regions: Array, tint: Color) -> void:
	regions = next_regions
	accent = tint
	pulse = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	pulse = fposmod(pulse + delta, 2.4)
	redraw_in -= delta
	if redraw_in <= 0.0:
		redraw_in = 1.0 / 30.0
		queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2(1, 1), size - Vector2(2, 2))
	draw_rect(bounds, Color("0c151f"))
	for x in range(28, int(size.x), 28):
		draw_line(Vector2(x, 3), Vector2(x, size.y - 3), GRID)
	for y in range(28, int(size.y), 28):
		draw_line(Vector2(3, y), Vector2(size.x - 3, y), GRID)
	draw_rect(bounds, Atlas.FRAME, false)
	draw_line(Vector2(1, 1), Vector2(minf(62.0, size.x), 1), accent, 2.0)
	if ship == null or ship.art == null:
		return
	var at := Vector2(size.x * .50, size.y * .50)
	var scale_factor := minf((size.x - 32.0) / 330.0, (size.y - 66.0) / 200.0)
	var pulse_gain := .66 + .27 * cos(pulse * TAU / 2.4)
	var dock_span := Vector2(148.0, 77.0) * scale_factor
	draw_line(Vector2(12, at.y), Vector2(size.x - 12.0, at.y), Color(accent, .24), 1.0, true)
	draw_texture_rect(ship.art, Rect2(at + Vector2(-160, -100) * scale_factor, Vector2(330, 200) * scale_factor), false)
	for region in regions:
		if region == "shield":
			var ring := Transform2D(0.0, Vector2(dock_span.x, dock_span.y), 0.0, at)
			draw_set_transform_matrix(ring)
			draw_arc(Vector2.ZERO, 1.0, 0.0, TAU, 48, Color(accent, pulse_gain * .7), .018, true)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			continue
		var points: Array
		match region:
			"primary": points = [Vector2(104, 0)]
			"wings": points = [MOUNTS.mount(ship.id, -1), MOUNTS.mount(ship.id, 1)]
			"engine": points = HumanFleet.engines(ship.id)
			"missile": points = [Vector2(40, -25), Vector2(40, 25)]
			"magnet": points = [Vector2(52, 0)]
			"core": points = [Vector2(-33, 0)]
			_: points = [Vector2(0, -18), Vector2(0, 18)]
		for point: Vector2 in points:
			var center := at + point * scale_factor
			var radius := maxf(5.5, 16.0 * scale_factor)
			draw_circle(center, radius * 1.6, Color(accent, pulse_gain * .12), true, -1.0, true)
			draw_circle(center, radius, Color(accent, pulse_gain * .82), false, 1.25, true)
			draw_circle(center, 1.65, accent, true, -1.0, true)
