extends StyleBox

var fill := Color.TRANSPARENT
var outline := Color.TRANSPARENT
var edge := Color.TRANSPARENT
var cut := 10.0
var vertical_inset := 0.0

func _draw(item: RID, bounds: Rect2) -> void:
	bounds = bounds.grow_individual(0.0, -vertical_inset, 0.0, -vertical_inset)
	if not bounds.has_area():
		return
	var top_left := bounds.position + Vector2.ONE * .75
	var bottom_right := bounds.end - Vector2.ONE * .75
	var bevel := minf(cut, minf(bounds.size.x, bounds.size.y) * .25)
	var corners := PackedVector2Array([
		top_left, Vector2(bottom_right.x - bevel, top_left.y),
		Vector2(bottom_right.x, top_left.y + bevel), bottom_right,
		Vector2(top_left.x, bottom_right.y),
	])
	if fill.a > 0.0:
		RenderingServer.canvas_item_add_polygon(item, corners, PackedColorArray([fill]))
	if outline.a > 0.0:
		corners.append(top_left)
		RenderingServer.canvas_item_add_polyline(item, corners, PackedColorArray([outline]), 1.3, true)
	if edge.a > 0.0:
		RenderingServer.canvas_item_add_rect(item, Rect2(top_left + Vector2(0.0, 1.0), Vector2(3.0, bounds.size.y - 3.5)), edge)
