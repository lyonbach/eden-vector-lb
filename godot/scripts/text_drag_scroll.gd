class_name TextDragScroll
extends Node

# Native ScrollContainer/RichTextLabel drag scrolling expects emulated mouse
# events. Flight disables that globally; this adapter owns only text gestures.
const NONE = -1
const MOUSE = -2
var host: Control
var bar: VScrollBar
var pointer: int = NONE
var last_position: Vector2
var pending: Vector2
var dragging_text: bool = false
var offset: float = 0.0

static func attach(control: Control) -> void:
	control.add_child(TextDragScroll.new())

func _ready() -> void:
	host=get_parent();bar=host.call("get_v_scroll_bar")
	host.gui_input.connect(_on_gui_input);host.visibility_changed.connect(_on_visibility_changed)
	bar.mouse_filter=Control.MOUSE_FILTER_PASS

func begin_pointer(id: int, at: Vector2) -> void:
	pointer=id;last_position=at;pending=Vector2.ZERO;dragging_text=false;offset=bar.value

func cancel_pointer() -> void:
	pointer=NONE;pending=Vector2.ZERO
	if dragging_text and host.has_signal("scroll_ended"):host.emit_signal("scroll_ended")
	dragging_text=false

func _on_visibility_changed() -> void:
	if not host.is_visible_in_tree():cancel_pointer()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and is_instance_valid(host):cancel_pointer()

func _on_gui_input(event: InputEvent) -> void:
	if pointer != NONE:return
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		begin_pointer(event.index,event.position);host.accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not DisplayServer.is_touchscreen_available():
		begin_pointer(MOUSE,event.position);host.accept_event()

func move_pointer(at: Vector2) -> void:
	var movement=at-last_position;last_position=at
	if not dragging_text:
		pending+=movement
		if absf(pending.y)<=6:return
		movement=pending;dragging_text=true
		if host.has_signal("scroll_started"):host.emit_signal("scroll_started")
	offset=clampf(offset-movement.y,0,maxf(0,bar.max_value-bar.page))
	bar.value=offset

func _input(event: InputEvent) -> void:
	if pointer == NONE:return
	if not host.is_visible_in_tree():cancel_pointer();return
	if event is InputEventScreenDrag and event.index == pointer:
		move_pointer(host.get_global_transform_with_canvas().affine_inverse()*event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and event.index == pointer and (not event.pressed or event.canceled):
		cancel_pointer();get_viewport().set_input_as_handled()
	elif pointer == MOUSE and event is InputEventMouseMotion:
		if (event.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:cancel_pointer()
		else:move_pointer(host.get_global_transform_with_canvas().affine_inverse()*event.position)
		get_viewport().set_input_as_handled()
	elif pointer == MOUSE and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		cancel_pointer();get_viewport().set_input_as_handled()
