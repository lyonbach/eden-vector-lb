extends RefCounted

const COPPER := Color("ffb176")
const INK := Color("eef1f2")
const SUBTLE := Color("b3c1ca")
const FRAME := Color("465460")
const GLASS := Color("0b131c")
const STEEL := Color("14202a")
const BODY := preload("res://assets/fonts/AtkinsonHyperlegibleNext.ttf")
const NUMBERS := preload("res://assets/fonts/IBMPlexMono-Medium.ttf")
const BARLOW := preload("res://assets/fonts/BarlowCondensed-Bold.ttf")
const ROBOTO := preload("res://assets/fonts/RobotoCondensed.ttf")
const CutBox := preload("res://scripts/atlas_style_box.gd")

static var display_font: FontVariation

static func display() -> Font:
	if display_font == null:
		var cyrillic := FontVariation.new()
		cyrillic.base_font = ROBOTO
		cyrillic.variation_opentype = {"wght": 700}
		display_font = FontVariation.new()
		display_font.base_font = BARLOW
		display_font.fallbacks = [cyrillic, BODY]
	return display_font

static func applies(node: Control) -> bool:
	var control := node
	while control != null:
		if control.has_meta("atlas_ui"):
			return true
		control = control.get_parent_control()
	return false

static func panel(fill: Color, border: Color = FRAME, margin: float = 8.0) -> StyleBoxFlat:
	var frame := StyleBoxFlat.new()
	frame.bg_color = fill
	frame.border_color = border
	frame.set_border_width_all(1)
	frame.set_content_margin_all(margin)
	return frame

static func button_frame(fill: Color, border: Color, edge: Color, vertical_inset: float = 0.0) -> StyleBox:
	var frame := CutBox.new()
	frame.fill = fill
	frame.outline = border
	frame.edge = edge
	frame.vertical_inset = vertical_inset
	frame.set_content_margin_all(8)
	frame.content_margin_top = 3.0
	frame.content_margin_bottom = 3.0
	return frame

static func style_button(button: Button, primary: bool = false, selected: bool = false) -> void:
	var edge := COPPER if primary or selected else Color(COPPER, .58)
	var fill := COPPER if primary else Color("332820") if selected else STEEL
	var border := COPPER if primary or selected else FRAME
	var hover := Color("ffd0a8") if primary else Color("3d2f26")
	var active := Color("eda06a") if primary else Color("4b3429")
	var base_text := Color("201108") if primary else COPPER if selected else INK
	var active_text := Color("201108") if primary else Color("ffe0c6")
	button.add_theme_color_override("font_color", base_text)
	button.add_theme_color_override("font_hover_color", active_text)
	button.add_theme_color_override("font_pressed_color", active_text)
	button.add_theme_color_override("font_hover_pressed_color", active_text)
	button.add_theme_color_override("font_focus_color", base_text)
	button.add_theme_color_override("font_disabled_color", Color("a4aeb4"))
	button.add_theme_stylebox_override("normal", button_frame(fill, border, edge))
	button.add_theme_stylebox_override("hover", button_frame(hover, COPPER, COPPER))
	button.add_theme_stylebox_override("pressed", button_frame(active, COPPER, COPPER))
	button.add_theme_stylebox_override("hover_pressed", button.get_theme_stylebox("pressed"))
	button.add_theme_stylebox_override("disabled", button_frame(Color("111920"), Color("44515b"), Color.TRANSPARENT))
	button.add_theme_stylebox_override("focus", button_frame(Color.TRANSPARENT, Color("fff2da"), Color.TRANSPARENT))
	if button.alignment == HORIZONTAL_ALIGNMENT_LEFT:
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			button.get_theme_stylebox(state).content_margin_left = 15.0

static func style_weapon_switch(button: Button, compact: bool) -> void:
	var inset := 8.0 if compact else 0.0
	button.add_theme_font_override("font", BODY)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", SUBTLE)
	button.add_theme_color_override("font_focus_color", INK)
	button.add_theme_stylebox_override("normal", button_frame(GLASS, FRAME, Color.TRANSPARENT, inset))
	button.add_theme_stylebox_override("hover", button_frame(STEEL, COPPER, Color.TRANSPARENT, inset))
	button.add_theme_stylebox_override("pressed", button_frame(Color("332820"), COPPER, Color.TRANSPARENT, inset))
	button.add_theme_stylebox_override("hover_pressed", button.get_theme_stylebox("pressed"))
	button.add_theme_stylebox_override("focus", button_frame(Color.TRANSPARENT, Color("fff2da"), Color.TRANSPARENT, inset))

static func menu_inset(area: Vector2, compact: bool) -> float:
	return clampf(area.x * (.033 if compact else .047), 22.0 if compact else 36.0, 81.0)

static func menu_body(area: Vector2, compact: bool) -> Rect2:
	var inset := menu_inset(area, compact)
	var top := 71.0 if compact else 118.0
	return Rect2(inset, top, area.x - inset * 2.0, area.y - top - (68.0 if compact else 103.0))

static func menu_ship_frame(area: Vector2, compact: bool) -> Rect2:
	var body := menu_body(area, compact)
	var left := body.position.x + body.size.x * .39
	var height := body.size.y * .88
	return Rect2(left, body.position.y + (body.size.y - height) * .5, body.end.x - left, height)
