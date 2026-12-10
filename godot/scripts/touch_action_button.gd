class_name TouchActionButton
extends Button

# Native Buttons still handle desktop mice. Touches have their own owner, so a
# second finger can trigger an ability without stealing the flight finger.
var touch_index: int = -1
var hold_on_touch := false

func contains_touch(at: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(get_global_transform_with_canvas().affine_inverse() * at)

func _gui_input(event: InputEvent) -> void:
	# Let Godot hit-test overlays before a button claims a finger. Global bounds
	# checks also claimed touches on buttons hidden underneath the guide/log.
	if not disabled and touch_index < 0 and event is InputEventScreenTouch and event.pressed and not event.canceled:
		touch_index=event.index;accept_event()
		if hold_on_touch: button_down.emit()
	elif event is InputEventScreenTouch:
		if event.index == touch_index and (not event.pressed or event.canceled):
			touch_index = -1
			# Release through the GUI so the viewport also clears its touch focus.
			accept_event()
			if hold_on_touch: button_up.emit()
			elif not disabled and not event.canceled and contains_touch(get_global_transform_with_canvas() * event.position):
				pressed.emit()
	elif event is InputEventScreenDrag and event.index == touch_index:
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		if hold_on_touch and touch_index >= 0: button_up.emit()
		touch_index = -1
