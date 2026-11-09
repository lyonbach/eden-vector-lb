class_name TouchNameEdit
extends LineEdit

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		var first_focus=not has_focus()
		grab_focus()
		if first_focus:select_all()
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
			DisplayServer.virtual_keyboard_show(text,get_global_rect(),DisplayServer.KEYBOARD_TYPE_DEFAULT,max_length,0 if first_focus else caret_column,text.length() if first_focus else caret_column)
		accept_event()
