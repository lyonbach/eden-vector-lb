class_name TouchActionButton
extends Button

# Native Buttons still handle desktop mice. Touches have their own owner, so a
# second finger can trigger an ability without stealing the flight finger.
var touch_index: int = -1

func contains_touch(at: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(get_global_transform_with_canvas().affine_inverse() * at)

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or disabled:
		touch_index = -1
		return
	if event is InputEventScreenTouch:
		if event.index == touch_index and (not event.pressed or event.canceled):
			touch_index = -1
			get_viewport().set_input_as_handled()
			if not event.canceled and contains_touch(event.position):
				pressed.emit()
		elif event.pressed and not event.canceled and touch_index < 0 and contains_touch(event.position):
			touch_index = event.index
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == touch_index:
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		touch_index = -1
