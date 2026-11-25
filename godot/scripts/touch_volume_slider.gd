class_name TouchVolumeSlider
extends HSlider

var touch_index := -1

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled and touch_index < 0:
			touch_index = event.index
			_set_from_position(event.position.x)
			accept_event()
		elif event.index == touch_index:
			if not event.canceled:
				_set_from_position(event.position.x)
			touch_index = -1
			accept_event()
	elif event is InputEventScreenDrag and event.index == touch_index:
		_set_from_position(event.position.x)
		accept_event()

func _set_from_position(x: float) -> void:
	var inset := get_theme_icon("grabber").get_width() * .5
	ratio = clampf((x - inset) / maxf(1.0, size.x - inset * 2.0), 0, 1)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or (what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		touch_index = -1
