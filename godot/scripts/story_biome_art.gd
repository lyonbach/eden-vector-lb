class_name StoryBiomeArt
extends SpacePainter

# This is a clipped window onto the same site renderer, rather than a generic colony image.
func _draw() -> void:
	if world!=null and world.run!=null and ExpeditionLog.active(world.run) and light!=null:
		ExpeditionArt.background(self)

func _process(_dt: float) -> void:
	if is_visible_in_tree():queue_redraw()
