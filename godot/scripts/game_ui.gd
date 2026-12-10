class_name GameUI
extends CanvasLayer

signal action(name: String, argument: String)
signal station_notice_read(key: String)
signal weapon_trigger(missile: bool, held: bool)

const MINT = Color("79edcb")
const TEXT = Color("e5efeb")
const MUTED = Color("8da6b2")
const SCORE_DIFFICULTY_WIDTH := 165.0
const SCORE_NUMBER_WIDTH := 136.0
const SCORE_COLUMN_GAP := 18.0
const NOTIFICATION_LABELS := ["toast", "mission_receipt", "banner_kicker", "banner_title", "banner_subtitle", "comms_name", "comms_line"]
const StationAlerts = preload("res://scripts/station_notices.gd")
const NoticeCue = preload("res://scripts/notice_pulse.gd")
const HangarSchematic = preload("res://scripts/hangar_schematic.gd")
const Atlas = preload("res://scripts/atlas_ui.gd")
const ATLAS_SCREENS := [
	"menu", "hangar", "operations", "exploration", "discovery", "new_game", "confirm_new",
	"fleet", "settings", "help", "records", "profiles", "profile_delete", "scores", "saves", "cinematic_archive",
]
const HANGAR_REGIONS := {
	"weapons": ["primary", "wings"], "speed": ["primary"], "maneuver": ["engine"],
	"modules": ["core"], "support": ["missile", "magnet"], "maintenance": ["shield", "hull"],
	"refit": ["core", "hull"],
}
const HANGAR_TABS := {
	"weapons": "SİLAHLAR", "speed": "ATIŞ", "maneuver": "MANEVRA", "modules": "MODÜL",
	"support": "DESTEK", "maintenance": "BAKIM", "refit": "REFİT",
}
var root: Control
var screens: Dictionary = {}
var widgets: Dictionary = {}
var ship_cards: Dictionary = {}
var selected: String = "kestrel"
var phase: String = "menu"
var normal_font: SystemFont
var bold_font: SystemFont
var toast_left: float = 0.0
var banner_left: float = 0.0
var mission_receipt_left: float = 0.0
var phone: bool = false
var hangar_tab: String = "weapons"
var hangar_pages: Dictionary = {}
var hangar_tabs: Dictionary = {}
var notice_cues: Dictionary = {}
var attention_run: RunState
var comms_left: float = 0.0
var save_buttons: Array = []
var localized_nodes: Array = []
var loss_selected_ship: String = ""
var loss_source_ship: String = ""
var save_name_drafts: Dictionary = {}
var new_game_ids:Array=[]
var new_game_page=0
var new_game_mode := "standard"
var difficulty_page:=0
var difficulty_profile:Dictionary={}
var difficulty_preview:=false
var profiles_enabled := true
var transition_cover: ColorRect
var opening: OpeningCinematic
var opening_skip: Button

func _ready() -> void:
	normal_font = SystemFont.new(); normal_font.font_names = PackedStringArray(["Helvetica Neue", "Arial"])
	bold_font = SystemFont.new(); bold_font.font_names = PackedStringArray(["Arial", "Helvetica Neue"]); bold_font.font_weight = 800
	root = Control.new(); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	var theme = Theme.new(); theme.default_font = normal_font; theme.default_font_size = 16; root.theme = theme
	layout_root()
	build()
	opening = OpeningCinematic.new()
	add_child(opening)
	opening.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	opening.finished.connect(func(): action.emit("story_skip", ""))
	opening_skip = button(opening, "ATLA", Rect2(0, 0, 132, 56), "story_skip")
	layout_opening()
	transition_cover = ColorRect.new()
	transition_cover.color = Color("050c15", 0.0)
	transition_cover.mouse_filter = Control.MOUSE_FILTER_STOP
	transition_cover.hide()
	add_child(transition_cover)
	transition_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(rebuild)

func area() -> Vector2:
	return root.size

func layout_root() -> void:
	phone = ViewportLayout.phone_mode()
	var safe = ViewportLayout.safe_rect(get_viewport())
	var factor = ViewportLayout.ui_scale(safe, phone)
	root.position = safe.position
	root.scale = Vector2.ONE * factor
	root.size = safe.size / factor
	if opening != null: layout_opening()

func layout_opening() -> void:
	var safe = ViewportLayout.safe_rect(get_viewport())
	var factor = ViewportLayout.ui_scale(safe, phone)
	opening.layout_captions(safe)
	opening_skip.position = Vector2(safe.end.x - 150 * factor, safe.position.y + 14 * factor)
	opening_skip.scale = Vector2.ONE * factor

func show_cinematic(movie: String, preferences: Dictionary, focused: bool, replay: bool = false) -> bool:
	opening_skip.text = ExpeditionText.t("back") if replay else Loc.t("ATLA")
	return opening.begin(Loc.locale, preferences.music, preferences.sound, not focused,
		preferences.get("music_volume", 1.0), preferences.get("sound_volume", 1.0), movie)

func style(bg: Color, border: Color = Color("94b8c028"), border_width: int = 1) -> StyleBoxFlat:
	var box = StyleBoxFlat.new(); box.bg_color = bg; box.border_color = border
	box.set_border_width_all(border_width); box.set_content_margin_all(12)
	box.set_corner_radius_all(6)
	if bg.a>.5 and border_width>0:box.shadow_color=Color("01060c66");box.shadow_size=5;box.shadow_offset=Vector2(0,3)
	return box

func text(parent: Control, value: String, rect: Rect2, size: int = 16, color: Color = TEXT, bold: bool = false) -> Label:
	var label = Label.new(); label.text = value; label.position = rect.position; label.size = rect.size; label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = true;label.clip_contents=true;label.set_meta("layout_size",rect.size)
	label.add_theme_font_size_override("font_size", size); label.add_theme_color_override("font_color", color)
	var use_atlas := Atlas.applies(parent)
	label.add_theme_font_override("font", (Atlas.display() if bold else Atlas.BODY) if use_atlas else (bold_font if bold else normal_font))
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	parent.add_child(label); localized_nodes.append(label); return label

func atlas_numbers(parent: Control, value: String, rect: Rect2, size: int, color: Color = Atlas.SUBTLE) -> Label:
	var label := text(parent, value, rect, size, color)
	label.add_theme_font_override("font", Atlas.NUMBERS)
	return label

func button(parent: Control, value: String, rect: Rect2, command: String, argument: String = "", primary: bool = false) -> Button:
	var accent:Color={"exploration":Color("b8a2ef"),"operations":Color("edbb78"),"fleet":Color("91c4ed"),"gear_upgrade":Color("b8a2ef"),"gear_equip":Color("b8a2ef"),"expedition_start":Color("baa6f0")}.get(command,MINT)
	var b = TouchActionButton.new(); b.clip_text = true; b.text = value; b.position = rect.position; b.size = rect.size
	var use_atlas := Atlas.applies(parent)
	if use_atlas:
		b.add_theme_font_size_override("font_size", 20 if phone else 21)
		b.add_theme_font_override("font", Atlas.display())
		Atlas.style_button(b, primary)
	else:
		b.add_theme_font_size_override("font_size", 17 if phone else 14)
		b.add_theme_font_override("font", bold_font)
		b.add_theme_color_override("font_color", Color("0a2922") if primary else TEXT)
		b.add_theme_color_override("font_hover_color", Color("082219") if primary else MINT)
		b.add_theme_color_override("font_pressed_color", Color("082219") if primary else MINT)
		b.add_theme_color_override("font_disabled_color", Color("607a85"))
		b.add_theme_stylebox_override("normal", style(accent if primary else Color("0d202bdc").lerp(Color(accent,.86),.075), accent if primary else Color(accent,.32)))
		b.add_theme_stylebox_override("hover", style(Color("a3ffdf") if primary else Color("183b42"), MINT))
		b.add_theme_stylebox_override("pressed", style(Color("5cc9aa") if primary else Color("23504e"), MINT))
		b.add_theme_stylebox_override("disabled", style(Color("13242b"), Color("738a8e22")))
		b.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, MINT, 2))
	if phone:
		b.custom_minimum_size.y = 56
		if not use_atlas:
			for state in ["normal", "hover", "pressed", "disabled", "focus"]:
				b.get_theme_stylebox(state).set_content_margin_all(6)
	if not command.is_empty():
		b.pressed.connect(func(): b.release_focus(); action.emit(command, argument))
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	parent.add_child(b); b.size=rect.size; localized_nodes.append(b); return b

func close_button(parent: Control, command: String) -> Button:
	var close = button(parent, "×", Rect2(parent.size.x - 76, 8, 56, 56), command)
	close.add_theme_font_size_override("font_size", 23)
	return close

func box(parent: Control, rect: Rect2, bg: Color = Color("0b1925f5")) -> Panel:
	var p = Panel.new(); p.position = rect.position; p.size = rect.size; p.clip_contents = true
	var use_atlas := Atlas.applies(parent)
	p.add_theme_stylebox_override("panel", Atlas.panel(Atlas.GLASS.lerp(bg, .30)) if use_atlas else style(bg))
	parent.add_child(p)
	var trim = PanelTrim.new()
	trim.accent = Atlas.COPPER if use_atlas else Color.from_hsv(fposmod(.45 + rect.position.x * .0003, .9), .4, .85)
	p.add_child(trim)
	trim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return p

func screen(key: String, dim: bool = false) -> Control:
	var control = Control.new(); control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if key in ATLAS_SCREENS:
		control.set_meta("atlas_ui", true)
		var theme := Theme.new()
		theme.default_font = Atlas.BODY
		theme.default_font_size = 16
		control.theme = theme
	root.add_child(control); screens[key] = control
	if dim:
		var shade = ColorRect.new(); shade.color = Color(0.015, 0.03, 0.05, 0.91); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); control.add_child(shade)
	return control

func logo(parent: Control, at: Vector2, size: float = 44) -> void:
	var image = TextureRect.new(); image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture = preload("res://assets/branding/eden-vector-emblem.png"); image.position = at; image.size = Vector2.ONE * size
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; image.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(image)

func title_logo(parent: Control, rect: Rect2) -> void:
	var image = TextureRect.new(); image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.texture = preload("res://assets/branding/eden-vector-logo.png"); image.position = rect.position; image.size = rect.size
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; image.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(image)

func meter(parent: Control, rect: Rect2, color: Color) -> ProgressBar:
	var bar = ProgressBar.new(); bar.show_percentage = false; bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background = style(Color("849ba22a"), Color.TRANSPARENT, 0); background.set_content_margin_all(0)
	var fill = style(color, Color.TRANSPARENT, 0); fill.set_content_margin_all(0)
	bar.add_theme_stylebox_override("background", background); bar.add_theme_stylebox_override("fill", fill)
	bar.position = rect.position; bar.size = rect.size
	parent.add_child(bar); return bar

func build() -> void:
	var s = area()
	build_new_game(s)
	build_menu(s); build_hud(s); build_hangar(s); build_pause(s); build_result(s); build_help(s); build_galaxy_clear(s); build_fleet(s); build_new_confirmation(s); build_story(s); build_loss(s); build_operations(s); build_settings(s); build_records(s)
	build_exploration(s); build_discovery(s); build_saves(s); build_gameover(s)
	build_profiles(s); build_profile_delete(s); build_scores(s); build_cinematic_archive(s)
	for label in screens.hud.find_children("*","Label",true,false):
		label.add_theme_color_override("font_outline_color",Color("030912")); label.add_theme_constant_override("outline_size",2)
		label.add_theme_color_override("font_shadow_color",Color("030912")); label.add_theme_constant_override("shadow_offset_y",1)
	var notifications := screen("notifications")
	var message_width := minf(900.0, s.x - 48.0)
	var message_rect := Rect2((s.x - message_width) * .5, 0, message_width, 0)
	widgets.toast = notification_text(notifications, message_rect, 18 if phone else 19, MINT)
	widgets.mission_receipt = notification_text(notifications, message_rect, 19 if phone else 20, MINT)
	var banner_width := minf(1020.0, s.x - 48.0)
	var banner := Control.new()
	banner.position.x = (s.x - banner_width) * .5
	banner.size.x = banner_width
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notifications.add_child(banner)
	widgets.banner = banner
	var line_rect := Rect2(0, 0, banner_width, 0)
	widgets.banner_kicker = notification_text(banner, line_rect, 13 if phone else 15, MINT)
	widgets.banner_title = notification_text(banner, line_rect, 23 if phone else 26, TEXT, true)
	widgets.banner_subtitle = notification_text(banner, line_rect, 19 if phone else 20, TEXT)
	build_comms(notifications, s)
	set_phase(phase)

func notification_text(parent: Control, rect: Rect2, font_size: int, color: Color, bold := false, alignment := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := text(parent, "", rect, font_size, color, bold)
	# These labels grow vertically instead of shrinking translated text to a fixed box.
	localized_nodes.erase(label)
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", 1)
	label.add_theme_color_override("font_shadow_color", Color("030912"))
	label.add_theme_constant_override("shadow_offset_x", 1); label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_color_override("font_outline_color", Color("030912dc")); label.add_theme_constant_override("outline_size", 3)
	return label

func fit_notification(label: Label) -> float:
	var lines := label.get_line_count()
	var height := 0.0
	if not label.text.is_empty():
		height = lines * label.get_line_height() + maxi(0, lines - 1) * label.get_theme_constant("line_spacing") + 4
	label.size.y = height
	return height

func fit_banner() -> void:
	var bottom := 0.0
	for label: Label in [widgets.banner_kicker, widgets.banner_title, widgets.banner_subtitle]:
		label.position.y = bottom
		bottom += fit_notification(label)
	widgets.banner.size.y = bottom

func fit_comms() -> void:
	widgets.comms_line.position.y = fit_notification(widgets.comms_name)
	widgets.comms_panel.size.y = maxf(widgets.comms_portrait.size.y + 8, widgets.comms_line.position.y + fit_notification(widgets.comms_line))

func reading_time(message: String, minimum: float, maximum := 13.0) -> float:
	return clampf(1.4 + message.strip_edges().length() / 14.0, minimum, maximum)

func rebuild() -> void:
	var keep_new_game=screens.has("new_game") and screens.new_game.visible
	var keep_settings = screens.settings.visible
	var keep_ending = screens.gameover_story.visible
	var keep_profiles = screens.profiles.visible
	var keep_scores = screens.scores.visible
	var keep_archive = screens.cinematic_archive.visible
	var archive_scroll: int = widgets.cinematic_rows.get_parent().scroll_vertical
	var delete_name: String = widgets.delete_player_name.text if screens.profile_delete.visible else ""
	var profile_draft: String = widgets.player_input.text
	var notices := {}
	for key in NOTIFICATION_LABELS: notices[key] = widgets[key].text
	var portrait := {"identity": widgets.comms_portrait.identity, "color": widgets.comms_portrait.accent}
	if screens.has("saves") and screens.saves.visible and widgets.has("save_names"):
		for i in widgets.save_names.size():save_name_drafts[i]=widgets.save_names[i].text
	layout_root()
	for child in root.get_children():
		root.remove_child(child); child.queue_free()
	localized_nodes.clear(); save_buttons.clear(); screens.clear(); widgets.clear(); ship_cards.clear(); hangar_pages.clear(); hangar_tabs.clear(); notice_cues.clear(); build(); select_ship(selected)
	for key in NOTIFICATION_LABELS: widgets[key].text = notices[key]
	widgets.comms_portrait.configure(portrait)
	fit_banner()
	fit_comms()
	fit_notification(widgets.toast)
	fit_notification(widgets.mission_receipt)
	layout_notifications()
	if keep_ending: screens.gameover_story.show()
	action.emit("refresh", "")
	if keep_new_game:show_new_game(new_game_mode,[],selected)
	if keep_profiles:
		widgets.player_input.text = profile_draft
		action.emit("profiles", "")
		if not delete_name.is_empty(): show_profile_delete(delete_name)
	if keep_scores: action.emit("scores", "")
	if keep_archive:
		action.emit("story_replay", "")
		widgets.cinematic_rows.get_parent().set_deferred("scroll_vertical", archive_scroll)
	if keep_settings: show_settings()

func build_menu(s: Vector2) -> void:
	var menu := screen("menu")
	var body := Atlas.menu_body(s, phone)
	var ship_frame := Atlas.menu_ship_frame(s, phone)
	var inset := body.position.x
	var header_height := 66.0 if phone else 86.0
	atlas_band(menu, Rect2(0, 0, s.x, header_height), false)
	var emblem_size := 42.0 if phone else 54.0
	logo(menu, Vector2(inset, (header_height - emblem_size) * .5), emblem_size)
	var brand := text(menu, "EDEN VECTOR", Rect2(inset + emblem_size + 10, 0, 190, header_height), 23 if phone else 30, Atlas.INK, true)
	brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var top_width := minf(body.size.x * .67, 630.0)
	var top_item := (top_width - 27.0) * .25
	var pilot_log := ExpeditionText.t("pilot_log_short") if phone else "KAPTAN SİCİLİ"
	var nav := [["HİKÂYE", "story_replay"], ["REHBER", "help"], [pilot_log, "records"], ["AYARLAR", "settings"]]
	var nav_height := 56.0 if phone else 48.0
	for index in nav.size():
		var x := body.end.x - top_width + index * (top_item + 9.0)
		button(menu, nav[index][0], Rect2(x, (header_height - nav_height) * .5, top_item, nav_height), nav[index][1])

	var content_width := ship_frame.position.x - inset - (15.0 if phone else 38.0)
	var action_width := minf(content_width, 440.0)
	var stack_height := minf(body.size.y, 550.0)
	var y := body.position.y + (body.size.y - stack_height) * .5
	var logo_height := stack_height * (.33 if phone else .40)
	title_logo(menu, Rect2(inset, y, minf(content_width, logo_height * 2.65), logo_height))
	var title_height := stack_height * (.22 if phone else .25)
	var lead := text(menu, ExpeditionText.t("menu_mission"), Rect2(inset, y + logo_height + 4.0, content_width, title_height), 28 if phone else 54, Atlas.INK, true)
	lead.set_meta("verbatim", true)
	lead.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lead.add_theme_constant_override("line_spacing", 0)
	widgets.menu_headline = lead
	var action_y := y + logo_height + title_height + (9.0 if phone else 15.0)
	var action_height := 56.0 if phone else 64.0
	widgets.continue_button = button(menu, "OTURUMA DEVAM", Rect2(inset, action_y, action_width, action_height), "continue", "", true)
	widgets.start_button = button(menu, "YENİ SEFER", Rect2(inset, action_y + action_height + 8.0, action_width, action_height), "start")
	for control: Button in [widgets.continue_button, widgets.start_button]:
		control.alignment = HORIZONTAL_ALIGNMENT_LEFT
		control.add_theme_font_size_override("font_size", 24 if phone else 30)
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			control.get_theme_stylebox(state).content_margin_left = 15.0

	var caption_width := minf(290.0, ship_frame.size.x * .56)
	var caption := Panel.new()
	caption.position = Vector2(ship_frame.end.x - caption_width - 13.0, ship_frame.end.y - (42.0 if phone else 49.0))
	caption.size = Vector2(caption_width, 32.0 if phone else 37.0)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_stylebox_override("panel", Atlas.button_frame(Color("0b141ded"), Color("67707c"), Atlas.COPPER))
	menu.add_child(caption)
	widgets.menu_model = atlas_numbers(caption, "", Rect2(12, 0, caption_width - 24, caption.size.y), 14 if phone else 17, Atlas.INK)
	widgets.menu_model.set_meta("verbatim", true)
	var info_h := 43.0 if phone else 52.0
	widgets.hero_ship = text(menu, "", Rect2(ship_frame.position.x + 15.0, ship_frame.position.y + 14.0, ship_frame.size.x - 28.0, info_h), 15 if phone else 18, Atlas.SUBTLE)
	widgets.hero_ship.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.hero_ship.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	widgets.hero_ship.set_meta("verbatim", true)

	var footer_height := 65.0 if phone else 82.0
	atlas_band(menu, Rect2(0, s.y - footer_height, s.x, footer_height), true)
	var footer_y := s.y - footer_height + (footer_height - 56.0) * .5
	var footer_items := [["KAYDI YÜKLE", "load_manual"], ["FİLO", "fleet"]]
	if profiles_enabled:
		footer_items.append_array([["PROFİLLER", "profiles"], ["SKOR TABLOSU", "scores"]])
	var footer_width := minf(body.size.x * .77, 700.0)
	var link_width := (footer_width - (footer_items.size() - 1) * 9.0) / footer_items.size()
	for index in footer_items.size():
		var link := button(menu, footer_items[index][0], Rect2(inset + index * (link_width + 9.0), footer_y, link_width, 56), footer_items[index][1])
		if index == 0:
			widgets.manual_load = link
	if profiles_enabled:
		var profile_left := inset + footer_width + 13.0
		var profile_width := maxf(40.0, body.end.x - profile_left)
		var profile := text(menu, "AKTİF PROFİL", Rect2(profile_left, footer_y + 4.0, profile_width, 20), 13 if phone else 16, Atlas.SUBTLE)
		profile.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		widgets.player_name = text(menu, "", Rect2(profile_left, footer_y + 25.0, profile_width, 28), 20 if phone else 24, Atlas.COPPER, true)
		widgets.player_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		widgets.player_name.set_meta("verbatim", true)

func atlas_band(parent: Control, rect: Rect2, top_line: bool) -> void:
	var band := Panel.new()
	band.position = rect.position
	band.size = rect.size
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame := Atlas.panel(Color("0b121bee"), Atlas.FRAME, 0.0)
	frame.set_border_width_all(0)
	frame.set_border_width(SIDE_TOP if top_line else SIDE_BOTTOM, 1)
	band.add_theme_stylebox_override("panel", frame)
	parent.add_child(band)

func build_hud(s: Vector2) -> void:
	if phone:
		build_phone_hud(s)
		return
	var hud = screen("hud")
	logo(hud, Vector2(55, 30), 38)
	widgets.route = text(hud, "", Rect2(111, 24, 520, 28), 13, MINT)
	widgets.objective = text(hud, "", Rect2(111, 55, 580, 30), 15)
	for i in Catalog.MINERALS.size():
		var key = Catalog.MINERALS.keys()[i]
		widgets["cargo_" + key] = text(hud, "", Rect2(s.x * 0.44 + i * 104, 35, 100, 38), 20, Catalog.MINERALS[key].color, true)
	widgets.score = text(hud, "000000", Rect2(s.x - 285, 31, 160, 40), 22)
	widgets.credits = text(hud, "", Rect2(s.x - 285, 70, 200, 24), 13, Color("ffd08a"))
	button(hud, "Ⅱ", Rect2(s.x - 95, 28, 48, 48), "pause")
	text(hud, "KALKAN", Rect2(55, 108, 77, 22), 11, MUTED)
	text(hud, "GÖVDE", Rect2(55, 136, 77, 22), 11, MUTED)
	widgets.shield_bar = meter(hud, Rect2(141, 117, 178, 5), MINT)
	widgets.hull_bar = meter(hud, Rect2(141, 145, 178, 5), Color("d8e6d8"))
	widgets.shield_value = text(hud, "", Rect2(334, 103, 70, 25), 12, MUTED)
	widgets.hull_value = text(hud, "", Rect2(334, 131, 70, 25), 12, MUTED)
	widgets.boss_title = text(hud, "MADENCİLİK MUHAFIZI", Rect2(s.x * 0.39, 104, s.x * 0.32, 25), 12, Color("eeb482")); widgets.boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.boss_bar = meter(hud, Rect2(s.x * 0.39, 140, s.x * 0.32, 5), Color("eeb482"))
	text(hud, "ANA SİLAH", Rect2(55, s.y - 103, 250, 22), 11, MUTED)
	widgets.weapon = text(hud, "", Rect2(55, s.y - 83, 340, 54), 20)
	for i in 5:
		var pip = ColorRect.new(); pip.position = Vector2(55 + i * 38, s.y - 23); pip.size = Vector2(32, 4); pip.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(pip); widgets["pip_%d" % i] = pip
	widgets.progress_label = text(hud, "", Rect2(s.x * 0.34, s.y - 73, s.x * 0.31, 25), 10, MUTED)
	widgets.progress = meter(hud, Rect2(s.x * 0.34, s.y - 35, s.x * 0.31, 3), MINT)
	widgets.missile_hud = text(hud, "", Rect2(s.x - 555, s.y - 111, 205, 88), 12, MUTED)
	widgets.repair_button = button(hud, "", Rect2(s.x - 330, s.y - 103, 130, 80), "repair_kit")
	widgets.nova_button = button(hud, "", Rect2(s.x - 185, s.y - 103, 130, 80), "nova")
	widgets.salvage_finish=button(hud,"DEVAM →",Rect2(s.x*.40,s.y-145,170,48),"finish_salvage");widgets.salvage_finish.hide()

func build_phone_hud(s: Vector2) -> void:
	var hud = screen("hud")
	widgets.route = text(hud, "", Rect2(18, 8, 320, 26), 15, MINT, true)
	widgets.objective = text(hud, "", Rect2(18, 35, 370, 24), 12, MUTED)
	for i in Catalog.MINERALS.size():
		var key = Catalog.MINERALS.keys()[i]
		widgets["cargo_" + key] = text(hud, "", Rect2(s.x - 470 + i * 96, 15, 93, 30), 18, Catalog.MINERALS[key].color, true)
	button(hud, "Ⅱ", Rect2(s.x - 74, 8, 56, 56), "pause")
	text(hud, "KALKAN", Rect2(18, 70, 70, 22), 11, MUTED)
	text(hud, "GÖVDE", Rect2(18, 96, 70, 22), 11, MUTED)
	widgets.shield_bar = meter(hud, Rect2(90, 80, 126, 5), MINT)
	widgets.hull_bar = meter(hud, Rect2(90, 106, 126, 5), TEXT)
	widgets.shield_value = text(hud, "", Rect2(226, 69, 55, 24), 13, MUTED)
	widgets.hull_value = text(hud, "", Rect2(226, 95, 55, 24), 13, MUTED)
	widgets.score = text(hud, "", Rect2(s.x - 175, 75, 150, 28), 18, MUTED)
	widgets.score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	widgets.credits = text(hud, "", Rect2(s.x - 262, 49, 180, 22), 12, Color("ffd08a"))
	widgets.boss_title = text(hud, "MADENCİLİK MUHAFIZI", Rect2(s.x * 0.39, 71, s.x * 0.34, 24), 11, Color("eeb482"))
	widgets.boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.boss_bar = meter(hud, Rect2(s.x * 0.39, 105, s.x * 0.34, 4), Color("eeb482"))
	widgets.weapon = text(hud, "", Rect2(18, s.y - 64, 195, 46), 14, TEXT, true)
	for i in 5:
		var pip = ColorRect.new(); pip.position = Vector2(18 + i * 29, s.y - 16); pip.size = Vector2(24, 4); pip.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(pip); widgets["pip_%d" % i] = pip
	widgets.missile_hud = text(hud, "", Rect2(220, s.y - 70, 200, 60), 12, MUTED)
	widgets.progress_label = text(hud, "", Rect2(18, s.y - 100, 360, 24), 11, MUTED)
	widgets.progress = meter(hud, Rect2(18, s.y - 72, 165, 3), MINT)
	widgets.repair_button = button(hud, "", Rect2(s.x - 224, s.y - 80, 96, 68), "repair_kit")
	widgets.nova_button = button(hud, "", Rect2(s.x - 114, s.y - 80, 96, 68), "nova")
	widgets.salvage_finish=button(hud,"DEVAM →",Rect2(s.x-190,s.y-139,172,48),"finish_salvage");widgets.salvage_finish.hide()
	widgets.fire_button = manual_weapon_button(hud, "ATEŞ", Rect2(s.x - 115, s.y - 154, 97, 64), false)
	widgets.missile_button = manual_weapon_button(hud, "FÜZE", Rect2(s.x - 197, s.y - 145, 72, 56), true)

func manual_weapon_button(parent: Control, title: String, rect: Rect2, missile: bool) -> TouchActionButton:
	var control := button(parent, title, rect, "", "", not missile) as TouchActionButton
	control.hold_on_touch = true
	control.focus_mode = Control.FOCUS_NONE
	control.button_down.connect(func(): weapon_trigger.emit(missile, true))
	control.button_up.connect(func(): weapon_trigger.emit(missile, false))
	control.hide()
	return control

func build_hangar(s: Vector2) -> void:
	var overlay := screen("hangar", true)
	var size := s if phone else Vector2(minf(s.x - 76, 1472), minf(s.y - 62, 796))
	var panel := box(overlay, Rect2((s - size) * .5, size), Color("131e28"))
	var margin := 14.0 if phone else 27.0
	var width := size.x - margin * 2.0
	var cargo_width := minf(width * .44, 446.0)
	var title_width := width - cargo_width - 14.0
	widgets.station_title = text(panel, "", Rect2(margin, 3 if phone else 15, title_width, 38 if phone else 58), 30 if phone else 48, Atlas.INK, true)
	widgets.station_description = atlas_numbers(panel, "", Rect2(margin, 39 if phone else 72, title_width, 21 if phone else 26), 13 if phone else 17)
	widgets.station_description.set_meta("verbatim", true)
	for i in Catalog.MINERALS.size():
		var key: String = Catalog.MINERALS.keys()[i]
		var mineral_color: Color = Catalog.MINERALS[key].color
		var chip_width := cargo_width / float(Catalog.MINERALS.size())
		var chip := Panel.new()
		chip.position = Vector2(size.x - margin - cargo_width + i * chip_width, 13 if phone else 33)
		chip.size = Vector2(chip_width - 5.0, 33.0 if phone else 42.0)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_theme_stylebox_override("panel", Atlas.panel(Atlas.GLASS, Color(mineral_color, .33), 0.0))
		panel.add_child(chip)
		var amount := atlas_numbers(chip, "", Rect2(Vector2.ZERO, chip.size), 15 if phone else 19, mineral_color)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		amount.set_meta("verbatim", true)
		widgets["hangar_" + key] = amount

	var tab_y := 63.0 if phone else 111.0
	var body_y := tab_y + 62.0 if phone else tab_y
	var footer_y := size.y - (64.0 if phone else 81.0)
	var body_height := footer_y - body_y - (9.0 if phone else 14.0)
	var gap := 9.0 if phone else 14.0
	var nav_width := 0.0 if phone else clampf(width * .172, 175.0, 232.0)
	var work_left := margin if phone else margin + nav_width + gap
	var work_width := size.x - margin - work_left
	var details_width := work_width * (.58 if phone else .445)
	var schematic_width := work_width - details_width - gap

	var bay := HangarSchematic.new()
	bay.position = Vector2(work_left, body_y)
	bay.size = Vector2(schematic_width, body_height)
	bay.clip_contents = true
	panel.add_child(bay)
	widgets.hangar_schematic = bay
	var bay_pad := 12.0 if phone else 18.0
	widgets.station_ship = atlas_numbers(bay, "", Rect2(bay_pad, 9, schematic_width - bay_pad * 2, 24), 15 if phone else 18, Atlas.INK)
	widgets.station_ship.set_meta("verbatim", true)
	widgets.station_system = text(bay, "", Rect2(bay_pad, body_height - 33, schematic_width - bay_pad * 2, 24), 17 if phone else 20, Atlas.COPPER, true)
	widgets.station_system.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	widgets.station_system.set_meta("verbatim", true)

	var keys := HANGAR_TABS.keys()
	var tab_width := (width - gap * (keys.size() - 1)) / keys.size() if phone else nav_width
	var tab_height := 56.0 if phone else minf(67.0, (body_height - 7.0 * (keys.size() - 1)) / keys.size())
	for i in keys.size():
		var key: String = keys[i]
		var at := Vector2(margin + i * (tab_width + gap), tab_y) if phone else Vector2(margin, tab_y + i * (tab_height + 7.0))
		var tab := button(panel, HANGAR_TABS[key], Rect2(at, Vector2(tab_width, tab_height)), "hangar_tab", key)
		if not phone:
			tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
			tab.add_theme_font_size_override("font_size", 25)
		hangar_tabs[key] = tab
		var page := Control.new()
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.position = Vector2(work_left + schematic_width + gap, body_y)
		page.size = Vector2(details_width, body_height)
		panel.add_child(page)
		hangar_pages[key] = page

	var titles := ["ANA SİLAH", "KALKAN MATRİSİ", "GÖVDE BAKIMI", "GÜDÜMLÜ FÜZE", "YAN SİLAH YUVASI", "MADEN MAGNETİ", "REAKTÖR KALİBRASYONU", "GÖVDE REFİTİ", "ATIŞ TEMPOSU", "SİLAH KILAVUZU"]
	var pages := ["weapons", "maintenance", "maintenance", "support", "weapons", "support", "refit", "refit", "speed", "speed"]
	var slots := [0, 0, 1, 0, 1, 1, 0, 1, 0, 1]
	var commands := PackedStringArray(["upgrade_weapon", "upgrade_shield", "repair_hull", "upgrade_missile", "upgrade_side", "upgrade_magnet", "upgrade_reactor", "upgrade_refit", "upgrade_speed", ""])
	var secondary := PackedStringArray(["switch_weapon", "recharge", "buy_kit", "", "switch_side", "", "", "", "", ""])
	for i in titles.size():
		var page: Control = hangar_pages[pages[i]]
		var card := hangar_card(page, slots[i])
		var has_action := not commands[i].is_empty()
		var has_secondary := not secondary[i].is_empty()
		var layout := hangar_card_layout(card, has_action, has_secondary)
		var caption_width: float = layout.copy_width
		if i in [0, 4, 8]:
			var icon := WeaponIcon.new()
			icon.position = Vector2(caption_width - 29.0, 5 if phone else 12)
			icon.size = Vector2(38, 23) if phone else Vector2(50, 30)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(icon)
			widgets["weapon_icon_%d" % i] = icon
			caption_width -= 42.0
		text(card, titles[i], Rect2(layout.inset, 4 if phone else 15, caption_width, 19 if phone else 25), 14 if phone else 17, Atlas.COPPER, true)
		widgets["card_title_%d" % i] = text(card, "", layout.title, 22 if phone else 32, Atlas.INK, true)
		var detail := story_text(card, layout.detail, 16 if phone else 20)
		detail.add_theme_color_override("default_color", Atlas.SUBTLE)
		widgets["card_detail_%d" % i] = detail
		if has_action:
			widgets[commands[i]] = button(card, "", layout.action, commands[i])
		if has_secondary:
			var secondary_rect: Rect2 = layout.secondary
			var switches_weapon := secondary[i] in ["switch_weapon", "switch_side"]
			if switches_weapon:
				var switch_size := Vector2(minf(secondary_rect.size.x, 178.0), 56.0 if phone else 38.0)
				secondary_rect = Rect2(secondary_rect.end.x - switch_size.x, secondary_rect.get_center().y - switch_size.y * .5, switch_size.x, switch_size.y)
			var secondary_button := button(card, "", secondary_rect, secondary[i])
			if switches_weapon:
				Atlas.style_weapon_switch(secondary_button, phone)
				secondary_button.set_meta("verbatim", true)
			widgets[secondary[i]] = secondary_button

	var footer_gap := 8.0
	var footer_width := width - footer_gap * 4.0
	var menu_w := footer_width * .16
	var save_w := footer_width * .18
	var earth_w := footer_width * .18
	var explore_w := footer_width * .22
	var save_x := margin + menu_w + footer_gap
	var earth_x := save_x + save_w + footer_gap
	var explore_x := earth_x + earth_w + footer_gap
	var depart_x := explore_x + explore_w + footer_gap
	atlas_band(panel, Rect2(0, footer_y - 4.0, size.x, size.y - footer_y + 4.0), true)
	widgets.hangar_main_menu = button(panel, "ANA MENÜ", Rect2(margin, footer_y + 2.0, menu_w, 56), "menu")
	add_save_button(panel, Rect2(save_x, footer_y + 2.0, save_w, 56))
	widgets.operations_button = button(panel, ExpeditionText.t("aid_menu"), Rect2(earth_x, footer_y + 2.0, earth_w, 56), "operations")
	widgets.operations_button.set_meta("verbatim", true)
	widgets.explore_button = button(panel, ExpeditionText.t("expedition"), Rect2(explore_x, footer_y + 2.0, explore_w, 56), "exploration")
	widgets.depart_button = button(panel, "ROTAYA DEVAM  →", Rect2(depart_x, footer_y + 2.0, size.x - margin - depart_x, 56 if phone else 64), "depart", "", true)
	build_module_page(hangar_pages.modules)
	build_maneuver_page(hangar_pages.maneuver)
	bind_hangar_system(["upgrade_weapon", "switch_weapon"], "primary", titles[0])
	bind_hangar_system(["upgrade_side", "switch_side"], "wings", titles[4])
	bind_hangar_system(["upgrade_speed"], "primary", titles[8])
	bind_hangar_system(["upgrade_engine"], "engine", "MANEVRA")
	bind_hangar_system(["weapon_mod", "upgrade_signature"], "core", "MODÜL")
	bind_hangar_system(["upgrade_missile"], "missile", titles[3])
	bind_hangar_system(["upgrade_magnet"], "magnet", titles[5])
	bind_hangar_system(["upgrade_shield", "recharge"], "shield", titles[1])
	bind_hangar_system(["repair_hull", "buy_kit"], "hull", titles[2])
	bind_hangar_system(["upgrade_reactor"], "core", titles[6])
	bind_hangar_system(["upgrade_refit"], "hull", titles[7])
	for key in hangar_tabs:
		attach_notice(key, hangar_tabs[key])
	attach_notice("exploration", widgets.explore_button)
	attach_notice("operations", widgets.operations_button)
	select_hangar_tab(hangar_tab)

func hangar_card(page: Control, slot: int) -> Panel:
	var gap := 7.0 if phone else 12.0
	var height := (page.size.y - gap) * .5
	return box(page, Rect2(0, slot * (height + gap), page.size.x, height), Atlas.STEEL)

func hangar_card_layout(card: Control, has_action: bool, paired: bool = false) -> Dictionary:
	var inset := 9.0 if phone else 20.0
	var width := card.size.x - inset * 2.0
	var title_y := 19.0 if phone else 38.0
	var detail_y := 45.0 if phone else 79.0
	var button_height := 56.0
	var button_y := card.size.y - button_height - inset
	var action := Rect2(inset, button_y, width, button_height)
	var secondary := Rect2()
	var copy_width := width
	var detail_end := button_y - 7.0 if has_action else card.size.y - inset
	if has_action and phone:
		copy_width = width * .55 - 7.0
		var button_left := inset + copy_width + 7.0
		var stack_height := button_height * 2.0 + 4.0 if paired else button_height
		action = Rect2(button_left, (card.size.y - stack_height) * .5, card.size.x - inset - button_left, button_height)
		secondary = Rect2(action.position + Vector2(0, button_height + 4.0), action.size)
		detail_end = card.size.y - 5.0
	elif paired:
		action.size.x = (width - 8.0) * .5
		secondary = Rect2(action.end.x + 8.0, button_y, action.size.x, button_height)
	return {
		"inset": inset, "copy_width": copy_width,
		"title": Rect2(inset, title_y, copy_width, detail_y - title_y),
		"detail": Rect2(inset, detail_y, copy_width, maxf(16.0, detail_end - detail_y)),
		"action": action, "secondary": secondary,
	}

func bind_hangar_system(controls: Array, region: String, label: String) -> void:
	for key in controls:
		var control: Button = widgets[key]
		var focus_system := func(): show_hangar_system([region], label)
		control.mouse_entered.connect(focus_system)
		control.focus_entered.connect(focus_system)
		control.pressed.connect(focus_system)

func show_hangar_system(regions: Array, label: String) -> void:
	widgets.hangar_schematic.highlight(regions, Atlas.COPPER)
	var caption: Label = widgets.station_system
	caption.set_meta("system_label", label)
	caption.text = Loc.t(label)
	localize_visible()

func attach_notice(key: String, button_node: Button) -> void:
	var cue = NoticeCue.new(); button_node.add_child(cue); notice_cues[key] = cue
	if key == "exploration": cue.tint = Color("c5a6ff")
	elif key in hangar_tabs: cue.tint = Atlas.COPPER

func refresh_station_notices(run: RunState) -> void:
	attention_run = run
	var unread: Dictionary = StationAlerts.pending(run)
	var upgrades: Dictionary = StationAlerts.available_upgrades(run)
	for key in notice_cues:
		var upgrade_available := bool(upgrades.get(key, false))
		notice_cues[key].active = upgrade_available or bool(unread.get(key, false))

func read_station_notice(run: RunState, key: String) -> void:
	var was_unread = bool(StationAlerts.pending(run).get(key, false))
	StationAlerts.acknowledge(run, key)
	refresh_station_notices(run)
	if was_unread: station_notice_read.emit(key)

func select_hangar_tab(key: String) -> void:
	if not hangar_pages.has(key):
		return
	hangar_tab = key
	for id in hangar_pages:
		hangar_pages[id].visible = id == key
		Atlas.style_button(hangar_tabs[id], false, id == key)
	show_hangar_system(HANGAR_REGIONS[key], HANGAR_TABS[key])
	if attention_run != null and phase == "hangar": read_station_notice(attention_run, key)

func build_pause(s: Vector2) -> void:
	var overlay = screen("paused", true)
	if phone:
		var p = box(overlay, Rect2((s.x - 620) * 0.5, 12, 620, 426))
		text(p, "SİNYAL KORUNUYOR", Rect2(26, 20, 568, 26), 13, MINT)
		text(p, "UÇUŞ DURAKLATILDI.", Rect2(26, 67, 568, 60), 35, TEXT, true)
		widgets.pause_hint=text(p, "İki taraftan sürükleyebilirsin.\nDiğer parmağınla Nova ve tamir kullan.", Rect2(26, 133, 568, 48), 17, MUTED)
		widgets.abort_expedition=button(p,ExpeditionText.t("abort"),Rect2(26,133,568,56),"expedition_abort");widgets.abort_expedition.hide()
		widgets.pause_settings = button(p, "AYARLAR", Rect2(26, 191, 568, 56), "settings")
		button(p, "UÇUŞA DÖN  →", Rect2(26, 259, 568, 64), "resume", "", true)
		button(p,ExpeditionText.t("slots"),Rect2(26,344,278,56),"load_manual")
		button(p,"OTURUMU KORU / MENÜ",Rect2(316,344,278,56),"menu")
		return
	var p = box(overlay, Rect2(s.x * 0.5 - 325, s.y * 0.5 - 238, 650, 476))
	text(p, "SİNYAL KORUNUYOR", Rect2(42, 30, 570, 30), 13, MINT)
	text(p, "UÇUŞ\nDURAKLATILDI.", Rect2(38, 78, 570, 120), 46, TEXT, true)
	widgets.pause_hint=text(p,"Gemin ve kaynakların güvende.\nHazır olduğunda yoluna devam et.",Rect2(42,204,570,48),18,MUTED)
	widgets.abort_expedition=button(p,ExpeditionText.t("abort"),Rect2(42,196,566,56),"expedition_abort");widgets.abort_expedition.hide()
	widgets.pause_settings = button(p, "AYARLAR", Rect2(42, 260, 566, 48), "settings")
	button(p, "UÇUŞA DÖN     →", Rect2(42, 325, 566, 58), "resume", "", true)
	button(p,ExpeditionText.t("slots"),Rect2(42,399,276,48),"load_manual")
	button(p,"OTURUMU KORU / MENÜ",Rect2(332,399,276,48),"menu")

func build_result(s: Vector2) -> void:
	var overlay = screen("result", true)
	if phone:
		var p = box(overlay, Rect2((s.x - 690) * 0.5, 6, 690, 438))
		add_save_button(p, Rect2(500, 8, 166, 56))
		widgets.result_kicker = text(p, "", Rect2(24, 15, 642, 26), 13, MINT)
		widgets.result_title = text(p, "", Rect2(24, 57, 642, 58), 39, TEXT, true)
		widgets.result_description = text(p, "", Rect2(24, 127, 642, 90), 18, MUTED)
		widgets.result_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		widgets.result_stats = text(p, "", Rect2(24, 228, 642, 36), 19, MINT)
		widgets.result_retry = button(p, "", Rect2(24, 283, 642, 64), "result_continue", "", true)
		button(p, "ANA MENÜYE DÖN", Rect2(24, 364, 642, 56), "menu")
		return
	var p = box(overlay, Rect2(s.x * 0.5 - 360, s.y * 0.5 - 300, 720, 600))
	add_save_button(p, Rect2(510, 8, 170, 56))
	widgets.result_kicker = text(p, "", Rect2(42, 35, 640, 30), 12, MINT)
	widgets.result_title = text(p, "", Rect2(38, 84, 645, 110), 48, TEXT, true)
	widgets.result_description = text(p, "", Rect2(42, 211, 636, 105), 17, MUTED); widgets.result_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.result_stats = text(p, "", Rect2(42, 329, 640, 60), 20, MINT)
	widgets.result_retry = button(p, "", Rect2(42, 423, 636, 60), "result_continue", "", true)
	button(p, "ANA MENÜYE DÖN", Rect2(42, 501, 636, 48), "menu")

func build_help(s: Vector2) -> void:
	var overlay=screen("help",true)
	var size=Vector2(minf(s.x-24,900),438 if phone else minf(s.y-24,720))
	var panel=box(overlay,Rect2((s-size)*.5,size))
	text(panel,"UÇUŞ REHBERİ",Rect2(22,12,size.x-110,28),20,MINT,true)
	close_button(panel, "close_help")
	var scroll=ScrollContainer.new();scroll.position=Vector2(22,70);scroll.size=size-Vector2(44,84);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;panel.add_child(scroll);TextDragScroll.attach(scroll)
	var body=VBoxContainer.new();body.mouse_filter=Control.MOUSE_FILTER_IGNORE;body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",14);scroll.add_child(body)
	var entries=[
		["GÖREVİN","Dünya'yı geride bırakan keşif filosuna yol aç. Asteroidlerden mineral topla, gemini geliştir ve 100 galaksinin sonunda insanlık için yeni bir yurda ulaş."],
		["UÇUŞ VE ÇATIŞMA",ExpeditionText.t("touch_help") if phone else "Ekranın sol veya sağ boş alanında sürükle; bırakınca gemi yavaşlayarak durur. Bilgisayarda WASD veya oklar. Takılı silahlar otomatik ateş eder. Küçük kırmızı atışlardan kaçın; halkalı minerallere yaklaşarak topla."],
		["OTOMATİK ATEŞ", "Ayarlardan otomatik ateşi kapatabilirsin. Sağdaki Ateş düğmesine basılı tut; takılıysa güdümlü füze için Füze düğmesini kullan." if phone else "Ayarlardan otomatik ateşi kapatabilirsin. Ateş ve füze tuşlarını oradan değiştir. Varsayılan tuşlar J ve K."],
		["NOVA VE BAKIM",ExpeditionText.t("touch_maintenance") if phone else "Nova acil durum silahıdır; sayısı sınırlıdır. Saha tamiri bir kit ve mineral tüketir. Bilgisayarda N / boşluk Nova, R tamir, Esc duraklatma. Hangarda kalkan dolumu ve onarım da mineral ister."],
		["İLERLEME","Her galakside 10 stage, her stage'de üç bakım durağı var. Son düşmanlar ve asteroidler temizlenince devam edilir. Boss ilk dokuz yenilgide kaçar; onuncu stage'de tamamen yok olur ve yeni gemi açılır."],
		["GEMİNİ GELİŞTİR","Atış sekmesi silahın ateş temposunu, Manevra sekmesi geminin hızını artırır. İzci motor, Muhafız kalkan, Taarruz ateş gücünde üstündür. Araştırmalar gemi değişiminde korunur; her gövde kendi sınırına kadar kullanır. Füzeler Destek sekmesindedir."],
		["KAYIT VE YEDEK GEMİ","Bölüm geçişlerinde SEFERİ KAYDET'e bas. Oturum kaydı kaldığın ekranı korur; ölümden önceki güvenli noktaya otomatik dönüş değildir. Kaybolan geminin yerine 1 krediyle yedek alırsın. Kredi biterse son sefer kaydını yükle veya yeniden başla."],
		["GALAKSİLER ARASI KUŞAK","Geçiş kuşağında silah, Nova ve saha tamiri kapalıdır. Yalnızca boşluklardan manevra yaparak geç; çarpışmalar gemini yok edebilir. Çıkıştaki hangarda ücretli bakım yapabilirsin."],
		["ZORLUK VE BAŞARIMLAR","Zorluğu yeni seferde seç. Kolay ve Normal’de kaybettiğin gemiyi krediyle geri alabilirsin. Zor ve üstünde yok edilen gemi seferin filosundan çıkar. 100 galaksiyi bitirince dört ek zorluk açılır. Kayıtlı sefer kendi kurallarını korur."],
		["PROFİLLER VE SKORLAR","Her profilin kendi kayıtları, filosu ve başarımları vardır. Kaptan Sicili kişisel ilerlemeni, Skor Tablosu ise bu cihazdaki profillerin en iyi sefer puanlarını gösterir."]]
	entries.append([ExpeditionText.t("expedition"),ExpeditionText.t("no_signal")])
	entries.append([ExpeditionText.t("slots"),ExpeditionText.t("save_here")])
	for entry in entries:
		var title=Label.new();title.mouse_filter=Control.MOUSE_FILTER_IGNORE;title.text=entry[0];title.add_theme_font_size_override("font_size",18 if phone else 20);title.add_theme_color_override("font_color",MINT);body.add_child(title);localized_nodes.append(title)
		var paragraph=Label.new();paragraph.mouse_filter=Control.MOUSE_FILTER_IGNORE;paragraph.text=entry[1];paragraph.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;paragraph.size_flags_horizontal=Control.SIZE_EXPAND_FILL;paragraph.add_theme_font_size_override("font_size",17 if phone else 18);body.add_child(paragraph);localized_nodes.append(paragraph)

func ship_image(parent: Control, rect: Rect2) -> TextureRect:
	var image = TextureRect.new(); image.position = rect.position; image.size = rect.size
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(image)
	return image

func build_galaxy_clear(s: Vector2) -> void:
	var overlay = screen("galaxy_clear", true)
	var size = Vector2(minf(s.x - 24, 1220), 438 if phone else minf(750, s.y - 70))
	var p = box(overlay, Rect2((s - size) * 0.5, size))
	add_save_button(p, Rect2(size.x - 205, 8, 183, 56))
	text(p, "GALAKSİ GÜVENCE ALTINDA / YENİ GÖVDE", Rect2(22, 8 if phone else 25, size.x - 44, 28), 12 if phone else 14, MINT)
	widgets.galaxy_title = text(p, "", Rect2(22, 39 if phone else 72, size.x - 44, 42), 30 if phone else 45, TEXT, true)
	widgets.galaxy_description = text(p, "", Rect2(22, 82 if phone else 140, size.x - 44, 23 if phone else 27), 15 if phone else 19, MUTED)
	widgets.galaxy_boss_quote = text(p, "", Rect2(22, 106 if phone else 168, size.x - 44, 23 if phone else 26), 14 if phone else 17, TEXT)
	widgets.galaxy_boss_quote.set_meta("verbatim", true)
	widgets.galaxy_colony_reply = text(p, Story.COLONY_TRANSPORT_REPLY, Rect2(22, 130 if phone else 195, size.x - 44, 23 if phone else 25), 13 if phone else 17, MINT)
	widgets.galaxy_colony_reply.hide()
	var col_width = (size.x - 58) * 0.5
	var art_y = 156.0 if phone else 225.0
	var art_height = 107.0 if phone else 225.0
	widgets.old_ship_art = ship_image(p, Rect2(22, art_y, col_width, art_height))
	widgets.new_ship_art = ship_image(p, Rect2(36 + col_width, art_y, col_width, art_height))
	widgets.old_ship_title = text(p, "", Rect2(22, art_y + art_height + 8, col_width, 30), 21 if phone else 28, MUTED, true)
	widgets.new_ship_title = text(p, "", Rect2(36 + col_width, art_y + art_height + 8, col_width, 30), 21 if phone else 28, MINT, true)
	widgets.old_ship_stats = text(p, "", Rect2(22, art_y + art_height + 43, col_width, 65), 13 if phone else 17, MUTED)
	widgets.new_ship_stats = text(p, "", Rect2(36 + col_width, art_y + art_height + 43, col_width, 65), 13 if phone else 17, TEXT)
	widgets.old_ship_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; widgets.new_ship_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(p, "MEVCUT GEMİYLE DEVAM", Rect2(22, size.y - 70, col_width, 56 if phone else 64), "next_galaxy", "current")
	button(p, "YENİ GEMİYLE DEVAM →", Rect2(36 + col_width, size.y - 70, col_width, 56 if phone else 64), "next_galaxy", "reward", true)

func build_fleet(s: Vector2) -> void:
	var overlay = screen("fleet", true)
	var size = Vector2(minf(1000, s.x - 24), 438 if phone else 700)
	var p = box(overlay, Rect2((s - size) * 0.5, size))
	text(p, "FİLO HANGARI / AÇILAN GEMİLER", Rect2(22, 12, size.x - 160, 30), 14, MINT)
	widgets.fleet_close = button(p, "KAPAT", Rect2(size.x - 125, 10, 103, 56), "fleet_close")
	widgets.fleet_title = text(p, "", Rect2(22, 62 if phone else 88, size.x - 44, 44), 30 if phone else 42, TEXT, true)
	widgets.fleet_art = ship_image(p, Rect2(22, 112 if phone else 170, size.x * 0.5 - 30, 190 if phone else 315))
	widgets.fleet_detail = story_text(p, Rect2(size.x * 0.5, 127 if phone else 205, size.x * 0.5 - 26, 177 if phone else 260), 16 if phone else 21)
	widgets.fleet_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var control_y = size.y - 126
	widgets.fleet_previous = button(p, "←", Rect2(22, control_y, 64, 56), "fleet_shift", "-1")
	widgets.fleet_next = button(p, "→", Rect2(96, control_y, 64, 56), "fleet_shift", "1")
	widgets.fleet_count = text(p, "", Rect2(180, control_y + 8, size.x - 210, 40), 17, MINT)
	widgets.fleet_select = button(p, "BU GEMİYİ SEÇ", Rect2(22, size.y - 62, size.x - 44, 56), "fleet_select", "", true)

func build_new_confirmation(s: Vector2) -> void:
	var overlay = screen("confirm_new", true)
	var size = Vector2(minf(720, s.x - 32), 310)
	var p = box(overlay, Rect2((s - size) * 0.5, size))
	text(p, "YENİ SEFER BAŞLATILSIN MI?", Rect2(24, 20, size.x - 48, 46), 25, TEXT, true)
	var detail = text(p, "Aktif seferin yerine yeni bir kampanya kaydı oluşturulacak. Açtığın gemiler ve kalıcı ilerlemen korunur. Devam etmek için menüde Oturuma Devam’ı kullanabilirsin. Elle oluşturduğun sefer kaydı korunur.", Rect2(24, 84, size.x - 48, 110), 18, MUTED)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button(p, "VAZGEÇ", Rect2(24, 226, (size.x - 62) * 0.5, 60), "cancel_start")
	button(p, "YENİ SEFERE BAŞLA", Rect2(size.x * 0.5 + 7, 226, (size.x - 62) * 0.5, 60), "confirm_start", "", true)

func show_fleet(ids: Array, index: int) -> void:
	var spec = Catalog.ship_spec(ids[index])
	widgets.fleet_title.text = spec.title
	widgets.fleet_art.texture = spec.art
	var specialty = ShipDoctrine.profile(spec)
	widgets.fleet_detail.text = "%s\nHIZ %d · GÖVDE %d · KALKAN %d\nATEŞ ×%.2f\n\nMOTOR %d / KALKAN %d / REAKTÖR %d\nTEMEL SİLAH: EN ÇOK %d YÖN\n\n%s" % [spec.role,spec.speed,spec.hull,ceilf(spec.shield*.45),spec.weapon_power,specialty.engine,specialty.shield,specialty.reactor,specialty.rays,spec.description]
	widgets.fleet_count.text = "%d / %d GÖVDE · YENİ GEMİLER GALAKSİ SONLARINDA AÇILIR" % [index + 1, ids.size()]
	# The fleet can also cover the loss screen, which is built later in the tree.
	root.move_child(screens.fleet, root.get_child_count() - 1)
	screens.fleet.show()

func show_clear(run: RunState) -> void:
	var captain: String = BossRoster.NAMES[run.galaxy]
	var farewell := BossDialogue.departure(run.galaxy, run.stage)
	if run.stage < Campaign.STAGES - 1:
		widgets.result_kicker.text = Campaign.position_text(run.galaxy, run.stage)
		widgets.result_title.text = "BOSS GERİ ÇEKİLDİ."
		var radio_reply := Story.stage_radio_reply(run)
		var speaker := captain if radio_reply.is_empty() else "MERİDYEN"
		var line := farewell if radio_reply.is_empty() else radio_reply
		widgets.result_description.text = "%s: “%s”\n\nKoridor açıldı, maden ödülü alındı. İstersen şimdi seferini kaydet. Sonraki durakta onarım için mineral ayır." % [speaker, line]
		widgets.result_stats.text = "SONRAKİ: STAGE %02d · %s" % [run.stage + 2, Campaign.stage_name(run.stage + 1)]
		widgets.result_retry.text = "SONRAKİ STAGE →"
	else:
		var reward = Catalog.ship_spec(Campaign.reward_id(run.galaxy))
		widgets.galaxy_title.text = "%s TAMAMLANDI." % Campaign.galaxy_name(run.galaxy)
		widgets.galaxy_description.text = "%s yenildi. Gemini seç, ateşsiz kuşağı aş. Çıkış hangarında mineral karşılığı bakım yap." % captain
		widgets.galaxy_boss_quote.text = "%s · “%s”" % [captain, farewell]
		widgets.galaxy_colony_reply.visible = run.galaxy == 1
		widgets.old_ship_art.texture = run.ship().art; widgets.new_ship_art.texture = reward.art
		widgets.old_ship_title.text = run.ship().title; widgets.new_ship_title.text = reward.title
		widgets.old_ship_stats.text = "GÖVDE %d / KALKAN %d\nGÜÇ ×%.2f" % [run.max_hull(), run.max_shield(), run.damage_power()]
		widgets.new_ship_stats.text = "GÖVDE %d / KALKAN %d\nGÜÇ ×%.2f · %s" % [reward.hull + run.hull_refit * ShipDoctrine.profile(reward).refit, ShipDoctrine.shield_capacity(reward,run.shield_level), reward.weapon_power + mini(run.reactor_level,ShipDoctrine.profile(reward).reactor) * 0.025, SignatureArsenal.profile(reward.generation).title]

func build_comms(parent: Control, s: Vector2) -> void:
	var width := minf(650.0 if phone else 690.0, s.x - 48.0)
	var portrait_size := 54.0 if phone else 64.0
	var p := Control.new()
	p.position.x = s.x - width - 24.0
	p.size.x = width
	parent.add_child(p)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var portrait := BossPortrait.new()
	portrait.position.y = 4.0
	portrait.size = Vector2.ONE * portrait_size
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(portrait)
	widgets.comms_portrait = portrait; widgets.comms_panel = p
	var text_left := portrait_size + 12.0
	var line_rect := Rect2(text_left, 0, width - text_left, 0)
	widgets.comms_name = notification_text(p, line_rect, 15 if phone else 17, Color("efb384"), true, HORIZONTAL_ALIGNMENT_LEFT)
	widgets.comms_line = notification_text(p, line_rect, 19 if phone else 21, TEXT, false, HORIZONTAL_ALIGNMENT_LEFT)

func show_comms(spec: Dictionary, speaker: String, line: String, departure := false) -> void:
	widgets.comms_portrait.configure(spec); widgets.comms_name.text = Loc.t(speaker); widgets.comms_line.text = line
	comms_left = reading_time(widgets.comms_name.text + " " + line, 8.0, 16.0)
	if departure: comms_left += 2.0
	fit_comms()
	layout_notifications()

func clear_comms() -> void:
	comms_left = 0
	layout_notifications()

func clear_notifications(keep_receipt := false) -> void:
	toast_left = 0
	banner_left = 0
	comms_left = 0
	if not keep_receipt: mission_receipt_left = 0
	layout_notifications()

func set_phase(next: String) -> void:
	phase = next
	for key in screens:
		screens[key].visible = key == next or key == "notifications" or (key == "hud" and next in ["flight", "paused", "hangar", "result", "boss_exit"])
	layout_notifications()

func select_ship(id: String) -> void:
	selected = id
	if id in new_game_ids and new_game_page!=new_game_ids.find(id)/3:
		new_game_page=new_game_ids.find(id)/3;rebuild_new_game_cards()
	for key in ship_cards:
		var card: Button = ship_cards[key]
		var chosen = key == id
		var accent = Catalog.ship_spec(key).accent
		var background := Color("31251e").lerp(accent, .095) if chosen else Atlas.STEEL
		var border := Atlas.COPPER if chosen else Atlas.FRAME
		var frame := Atlas.button_frame(background, border, border if chosen else Color.TRANSPARENT)
		card.add_theme_stylebox_override("normal", frame)
		card.add_theme_stylebox_override("pressed", frame)
		card.add_theme_stylebox_override("hover_pressed", frame)
		card.add_theme_stylebox_override("hover", Atlas.button_frame(background.lightened(.08), border.lightened(.12), border))
		card.set_pressed_no_signal(chosen)
	var spec = Catalog.ship_spec(id); var specialty = ShipDoctrine.profile(spec)
	widgets.new_ship_detail.text = "%s · %s / %d HIZ · %d KALKAN · ATEŞ ×%.2f" % [spec.title,specialty.title,spec.speed,ceilf(spec.shield*.45),spec.weapon_power]

func update_hud(run: RunState, world: FlightWorld) -> void:
	if run == null:
		return
	if widgets.has("fire_button"):
		var manual := phase == "flight" and not world.auto_fire and world.weapons_can_fire()
		widgets.fire_button.visible = manual
		widgets.missile_button.visible = manual and run.missile_level > 0
	if not run.story_state.get("station_notices") is Dictionary: StationAlerts.initialize(run)
	var route = run.route_spec()
	widgets.route.text = "G%03d · STAGE %02d · %s" % [run.galaxy + 1, run.stage + 1, "BOSS" if run.route == 3 else "ROTA %d/3" % (run.route + 1)]
	widgets.objective.text = "%s · %s" % [Campaign.stage_name(run.stage), route.objective]
	widgets.boss_title.text = "%s · %s" % [Campaign.boss(run.galaxy).short_name,BossRoster.PRIMARY_NAMES[run.galaxy%10]]
	for key in Catalog.MINERALS:
		widgets["cargo_" + key].text = "%s %s" % [Catalog.MINERALS[key].symbol, Catalog.amount_text(int(run.cargo.get(key, 0)))]
	widgets.abort_expedition.visible=ExpeditionLog.active(run) and phase=="paused"
	widgets.pause_hint.visible=not widgets.abort_expedition.visible
	widgets.score.text = "%06d" % Difficulty.score_for(run)
	widgets.credits.text = "YEDEK KREDİ %d" % run.credits
	widgets.shield_bar.value = run.shield / run.max_shield() * 100
	widgets.hull_bar.value = run.hull / run.max_hull() * 100
	widgets.shield_value.text = str(ceili(run.shield)); widgets.hull_value.text = str(ceili(run.hull))
	widgets.weapon.text = "%s\n%sG%d / H%d" % [SignatureArsenal.FORMS[SignatureArsenal.profile(run.ship().generation).form] if run.weapon_id == "hybrid" else run.weapon().title, SignatureArsenal.TRAITS[SignatureArsenal.profile(run.ship().generation).trait] + " · " if run.weapon_id == "hybrid" else "", run.level, run.speed_level]
	for i in 5: widgets["pip_%d" % i].color = MINT if i < ceili(run.level / 24.0) else Color("61848a3b")
	var boss = world.get_boss()
	var boss_defeated = world.boss_spawned and (not world.defeated_boss.is_empty() or not world.escape_actor.is_empty() or run.stage_resolved)
	widgets.boss_bar.visible = not boss.is_empty() or boss_defeated; widgets.boss_title.visible = widgets.boss_bar.visible
	if boss_defeated:
		widgets.boss_bar.value = 0
		widgets.boss_title.text = "BOSS YENİLDİ · GERİ ÇEKİLİYOR" if run.stage < 9 else MissionAftermath.t("collapse") if BossCollapse.active(world) else "BOSS YOK EDİLDİ"
	if not world.mission.is_empty(): widgets.objective.text = world.mission_label()
	if run.in_belt: widgets.route.text = "GEÇİT KUŞAĞI · ATEŞ KAPALI"
	var progress = clampf(run.route_time / route.duration, 0, 1)
	if not boss.is_empty():
		widgets.boss_bar.value = maxf(0, boss.hp / boss.max_hp * 100)
		widgets.boss_title.text = "%s · %d%%" % [Campaign.boss(run.galaxy).short_name,ceili(boss.hp/boss.max_hp*100)]
		progress = 1 - boss.hp / boss.max_hp
	widgets.progress.value = progress * 100
	widgets.progress_label.text = "%s   %d%%" % ["MUHAFIZ ETKİSİZLEŞTİRİLİYOR" if not boss.is_empty() else "ROTADA İLERLENİYOR", int(progress * 100)]
	if not run.exploration.passenger.is_empty():widgets.progress_label.text=MissionBriefing.passenger_status(run)
	if ExpeditionLog.active(run):
		var e:Dictionary=run.exploration.activity
		widgets.route.text="G%03d · "%[run.galaxy+1]+(ExpeditionText.t("biome_"+ExpeditionBiomes.for_world(world).kind) if e.type in ["surface","cave"] else ExpeditionText.t(e.type))
	if world.clearing_field():
		widgets.objective.text = "SON ASTEROİDLERDEN KAÇIN" if run.in_belt else "YENİ GELİŞ DURDU · EKRANI TEMİZLE"
		widgets.progress_label.text = "SON DALGA TEMİZLENİYOR"
		if BossCollapse.active(world) and world.field_clear():
			widgets.objective.text=MissionAftermath.t("collapse")
			widgets.progress_label.text="%d%%"%clampi(roundi(world.defeated_boss.collapse_age/BossCollapse.DURATION*100),0,100)
	widgets.salvage_finish.visible=world.salvage_left>0 and phase=="flight"
	widgets.progress_label.add_theme_font_size_override("font_size",(14 if phone else 12) if world.salvage_left>0 else (11 if phone else 10))
	if world.salvage_left>0:
		widgets.objective.text="ALAN GÜVENDE · MADENLERİ TOPLA"
		widgets.progress_label.text="GANİMET TOPLA · %d sn"%ceili(world.salvage_left)
	widgets.repair_button.text = "TAMİR %d KİT\n%s" % [run.kits, Catalog.cost_text(run.field_repair_cost())]; widgets.repair_button.disabled = run.in_belt or world.repair_cooldown > 0 or run.kits == 0 or run.hull >= run.max_hull() or not run.affordable(run.field_repair_cost())
	widgets.nova_button.text = ("✧ NOVA\n%d HAK" if phone else "✧ NOVA  %d\nN / BOŞLUK") % run.novas; widgets.nova_button.disabled = run.novas == 0 or run.in_belt or world.salvage_left>=0
	var side = "%s %s" % [run.side_weapon().title, Catalog.ROMAN[run.side_level]] if run.side_level > 0 else "YAN SİLAH / BOŞ"
	var missile = "GÜDÜMLÜ FÜZE %s" % Catalog.ROMAN[run.missile_level] if run.missile_level > 0 else "FÜZE YUVASI / BOŞ"
	widgets.missile_hud.text = side + "\n" + missile + "\nMAGNET %s / %dm" % [Catalog.ROMAN[run.magnet_level] if run.magnet_level > 0 else "BAZ", int(run.magnet_radius())]

func purchase_button(key: String, label: String, cost: Dictionary, allowed: bool) -> void:
	var price := Catalog.cost_text(cost)
	widgets[key].text = ("TAMAMLANDI" if cost.is_empty() else label) if price.is_empty() else label + "\n" + price
	widgets[key].disabled = not allowed

func update_hangar(run: RunState) -> void:
	widgets.station_title.text = Campaign.route(run.galaxy, run.stage, maxi(0, run.route - 1)).station
	widgets.explore_button.text=ExpeditionText.t("signal_found") if not ExpeditionLog.offer(run).is_empty() else ExpeditionText.t("expedition")
	var position_label := Loc.t(Campaign.position_text(run.galaxy, run.stage))
	widgets.station_description.text = position_label + " · %s %d/3" % [Loc.t("BAKIM"), run.route]
	if run.route == 0:
		widgets.station_title.text = "SEFER HANGARI"
		widgets.station_description.text = position_label
	widgets.hangar_schematic.set_ship(run.ship())
	widgets.station_ship.text = run.ship().title
	widgets.station_system.text = Loc.t(str(widgets.station_system.get_meta("system_label", "")))
	for key in Catalog.MINERALS:
		var mineral: Dictionary = Catalog.MINERALS[key]
		widgets["hangar_" + key].text = "%s %s" % [mineral.symbol, Catalog.amount_text(run.cargo.get(key, 0))]
	var stats = run.weapon_stats()
	var color: Color = Armory.COLORS[run.weapon_id]
	update_module_page(run)
	update_maneuver_page(run)
	widgets.card_title_0.text = "%s / GÜÇ %d/%d" % [run.weapon().title, run.level, Armory.MAX_POWER]
	widgets.card_title_0.add_theme_color_override("font_color", color)
	widgets.card_detail_0.text = run.weapon().description + ("\n" + Armory.research_help(run) if run.weapon_id != "hybrid" else "")
	purchase_button("upgrade_weapon", "GÜÇ +1", run.weapon_cost(), run.upgrade_lock().is_empty() and run.affordable(run.weapon_cost()))
	if not run.upgrade_lock().is_empty(): widgets.upgrade_weapon.text = run.upgrade_lock()
	var switch_label := ExpeditionText.t("change_weapon")
	widgets.switch_weapon.text = switch_label
	widgets.card_title_8.text = "%s / HIZ %d/%d" % [run.weapon().title, run.speed_level, Armory.MAX_SPEED]
	widgets.card_detail_8.text = "%.2f sn/atış · %d atış yönü\nArıza %d/3 · Hangarda bakım yap." % [stats.interval, stats.rays, run.weapon_fault]
	purchase_button("upgrade_speed", "ATIŞ HIZI +1", run.speed_cost(), run.speed_lock().is_empty() and run.affordable(run.speed_cost()))
	if not run.speed_lock().is_empty(): widgets.upgrade_speed.text = run.speed_lock()
	widgets.card_title_9.text = "GÜÇ + HIZ"
	widgets.card_detail_9.text = "Güç: hasar ve yayılım.\nHız: daha sık atış.\nKademeleri tek tek geliştir."
	for index in [0, 8]: widgets["weapon_icon_%d" % index].configure(run.weapon_id,run.ship().generation)
	widgets.weapon_icon_4.weapon_id = run.side_id; widgets.weapon_icon_4.queue_redraw()
	widgets.card_title_1.text = "KALKAN %d/%d · %d" % [mini(run.shield_level,run.doctrine().shield),run.doctrine().shield,ceili(run.max_shield())]
	widgets.card_detail_1.text = "Darbeleri önce kalkan karşılar.\n8 sn sonra yalnızca %35’e kadar yenilenir."
	if phone: widgets.card_detail_1.text = "Önce kalkan hasar alır. 8 sn sonra %35’e dek yavaş yenilenir."
	purchase_button("upgrade_shield", "KALKAN +1", run.shield_cost(), run.shield_lock().is_empty() and run.affordable(run.shield_cost()))
	if not run.shield_lock().is_empty(): widgets.upgrade_shield.text = run.shield_lock()
	purchase_button("recharge", "KRİSTALLE DOLDUR", run.recharge_cost(), run.shield < run.max_shield() and run.affordable(run.recharge_cost()))
	widgets.card_title_2.text = "%d / %d GÖVDE" % [ceili(run.hull), int(run.max_hull())]
	widgets.card_detail_2.text = "Onarım gövdeyi ve silah arızasını düzeltir. Uçuş tamiri de mineral tüketir."
	if phone: widgets.card_detail_2.text = "Onarım arızayı giderir. Uçuş tamiri: kit + mineral."
	purchase_button("repair_hull", "TAM ONARIM", run.repair_cost(), (run.hull < run.max_hull() or run.weapon_fault > 0) and run.affordable(run.repair_cost()))
	widgets.buy_kit.text = "TAMİR KİTİ / %d FE (%d/4)" % [run.kit_cost().ferrite, run.kits]; widgets.buy_kit.disabled = run.kits >= 4 or not run.affordable(run.kit_cost())
	widgets.card_title_3.text = "YUVA BOŞ" if run.missile_level == 0 else "FÜZE / %s" % Catalog.ROMAN[run.missile_level]
	widgets.card_detail_3.text = "Hedefe otomatik yönelir.\nGeliştikçe takip, güç ve adet artar."
	purchase_button("upgrade_missile", "FÜZE TAK" if run.missile_level == 0 else "GELİŞTİR", run.missile_cost(), run.missile_lock().is_empty() and run.affordable(run.missile_cost()))
	if not run.missile_lock().is_empty() and run.missile_level < 3: widgets.upgrade_missile.text = "KİLİTLİ\n" + run.missile_lock()
	widgets.card_title_4.text = "%s / %s" % [run.side_weapon().title, Catalog.ROMAN[run.side_level] if run.side_level > 0 else "BOŞ"]
	widgets.card_detail_4.text = run.side_weapon().description
	if phone: widgets.card_detail_4.text = "Kanatlardan hızlı, açılı Pulse atışları." if run.side_id == "pulse" else "Yana açılı ışınlar. III. seviyede iki hedefi deler."
	widgets.card_detail_4.text += "\nSİLAH DEĞİŞSE DE SEVİYELER KALIR"
	purchase_button("upgrade_side", "SİLAHI TAK" if run.side_level == 0 else "GELİŞTİR → %s" % Catalog.ROMAN[mini(3, run.side_level + 1)], run.side_cost(), run.side_lock().is_empty() and run.affordable(run.side_cost()))
	if not run.side_lock().is_empty() and run.side_level < 3:
		widgets.upgrade_side.text = "KİLİTLİ\n" + run.side_lock()
	widgets.switch_side.text = switch_label
	widgets.card_title_5.text = "ALAN %dm / %s" % [int(run.magnet_radius()), Catalog.ROMAN[run.magnet_level] if run.magnet_level > 0 else "BAZ"]
	widgets.card_detail_5.text = "Madenleri daha uzaktan çeker. Her kademede alan +35m."
	purchase_button("upgrade_magnet", "MAGNET GELİŞTİR", run.magnet_cost(), run.magnet_lock().is_empty() and run.affordable(run.magnet_cost()))
	if not run.magnet_lock().is_empty() and run.magnet_level < 5: widgets.upgrade_magnet.text = "KİLİTLİ\n" + run.magnet_lock()
	widgets.card_title_6.text = "GÜÇ ×%.2f / K%d:%d" % [run.damage_power(),mini(run.reactor_level,run.doctrine().reactor),run.doctrine().reactor]
	widgets.card_detail_6.text = "Ana, yan silah ve füze gücünü artırır. Galaksi ilerledikçe yeni kademeler açılır."
	purchase_button("upgrade_reactor", "REAKTÖR GELİŞTİR", run.reactor_cost(), run.reactor_level < run.reactor_limit() and run.affordable(run.reactor_cost()))
	if run.reactor_level >= run.reactor_limit(): widgets.upgrade_reactor.text = "GALAKSİ KADEMESİ TAMAM"
	widgets.card_title_7.text = "REFİT %d / +%d GÖVDE" % [run.hull_refit, run.hull_refit * run.doctrine().refit]
	widgets.card_detail_7.text = "Her refit +%.1f gövde. %s uzmanlığı, eski geminle ilerlerken de korunur." % [run.doctrine().refit,run.doctrine().title]
	purchase_button("upgrade_refit", "GÖVDEYİ GÜÇLENDİR", run.refit_cost(), run.hull_refit < run.refit_limit() and run.affordable(run.refit_cost()))
	if run.hull_refit >= run.refit_limit(): widgets.upgrade_refit.text = "GALAKSİ KADEMESİ TAMAM"
	hangar_tabs.maintenance.text = "BAKIM · !" if run.hull < run.max_hull() else "BAKIM"
	attention_run = run
	if phase == "hangar": read_station_notice(run, hangar_tab)
	else: refresh_station_notices(run)

func show_result(won: bool, run: RunState) -> void:
	widgets.result_kicker.text = "100 GALAKSİ / 1.000 STAGE TAMAMLANDI" if won else "BAĞLANTI KESİLDİ / GEMİ KAYBEDİLDİ"
	widgets.result_title.text = "YENİ BİR YURT." if won else "UMUT HÂLÂ VAR."
	widgets.result_description.text = "Yüz galaksinin geçitleri açıldı. Yaşanabilir dünyaya ulaşan keşif filosu, insanlığın yeni yurdunu kuruyor. Son gövde de filona katıldı. Bu uzun yolculuk tamamlandı." if won else "Elle kaydettiğin son seferi yükleyerek o andaki gemini, madenlerini ve geliştirmelerini geri alabilirsin."
	widgets.result_stats.text = "PUAN %06d    MADEN %d    SÜRE %s" % [Difficulty.score_for(run), run.mined, Catalog.time_text(run.time)]
	widgets.result_retry.text = "YENİ SEFER     →" if won else "YEDEK GEMİ AL · 1 KREDİ     →"
	if won:
		var captain: String = BossRoster.NAMES[run.galaxy]
		var farewell := BossDialogue.departure(run.galaxy, run.stage)
		widgets.result_description.text = "%s: “%s”\n\n%s" % [captain, farewell, widgets.result_description.text]

func toast(message: String) -> void:
	widgets.toast.text = Loc.t(message)
	toast_left = reading_time(widgets.toast.text, 3.5, 10.0)
	fit_notification(widgets.toast)
	layout_notifications()

func show_mission_receipt(message: String) -> void:
	widgets.mission_receipt.text = message
	mission_receipt_left = reading_time(message, 7.0)
	fit_notification(widgets.mission_receipt)
	layout_notifications()

func banner(kicker: String, title: String, subtitle: String, minimum := 4.5) -> void:
	widgets.banner_kicker.text = Loc.t(kicker)
	widgets.banner_title.text = Loc.t(title)
	widgets.banner_subtitle.text = Loc.t(subtitle)
	banner_left = reading_time(" ".join([widgets.banner_title.text, widgets.banner_subtitle.text]), minimum)
	fit_banner()
	layout_notifications()

func layout_notifications() -> void:
	var flying := phase == "flight"
	var at_station := phase == "hangar"
	widgets.banner.visible = banner_left > 0 and flying
	widgets.comms_panel.visible = comms_left > 0 and (flying or phase == "boss_exit")
	widgets.toast.visible = toast_left > 0 and phase != "paused"
	widgets.mission_receipt.visible = mission_receipt_left > 0 and (flying or at_station)
	var y := 120.0 if phone else 162.0
	for panel: Control in [widgets.banner, widgets.comms_panel]:
		if panel.visible:
			panel.position.y = y
			y += panel.size.y + 6.0
	if widgets.toast.visible:
		widgets.toast.position.y = (3.0 if phone else 54.0) if at_station else y
		y += widgets.toast.size.y + 6.0
	if widgets.mission_receipt.visible:
		if at_station:
			# Keep the hangar header, tabs and launch actions clear.
			var bay: Control = widgets.hangar_schematic
			y = bay.position.y + bay.get_parent().position.y + 39.0
		widgets.mission_receipt.position.y = y
	widgets.banner.modulate.a = clampf(banner_left / .65, 0, 1)

func update_preferences(options: Dictionary, binding := "") -> void:
	widgets.music.text = "MÜZİK: AÇIK" if options.music else "MÜZİK: KAPALI"
	widgets.sound.text = "SES EFEKTLERİ: AÇIK" if options.sound else "SES EFEKTLERİ: KAPALI"
	widgets.haptics.text = "TİTREŞİM: " + ("AÇIK" if options.haptics else "KAPALI")
	widgets.parallax.text = "DERİNLİK: " + ("AÇIK" if options.parallax else "KAPALI")
	widgets.shake.text = "SARSINTI: AÇIK" if options.get("shake", true) else "SARSINTI: KAPALI"
	widgets.auto_fire.text = Loc.t("OTOMATİK ATEŞ") + "\n" + Loc.t("AÇIK" if options.get("auto_fire", true) else "KAPALI")
	for key in ["fire_key", "missile_key"]:
		if not widgets.has(key): continue
		var title := Loc.t("ATEŞ TUŞU" if key == "fire_key" else "FÜZE TUŞU")
		var chosen := Loc.t("TUŞA BAS") if binding == key else OS.get_keycode_string(int(options.get(key, KEY_J if key == "fire_key" else KEY_K)))
		widgets[key].text = "%s · %s" % [title, chosen]
	for key in ["music_volume", "sound_volume"]:
		var level := roundi(float(options.get(key, 1.0)) * 100.0)
		widgets[key].set_value_no_signal(level)
		widgets[key + "_value"].text = "%d%%" % level

func _process(dt: float) -> void:
	if phase == "paused": return
	toast_left = maxf(0, toast_left - dt)
	banner_left = maxf(0, banner_left - dt)
	comms_left = maxf(0, comms_left - dt)
	mission_receipt_left = maxf(0, mission_receipt_left - dt)
	if (widgets.banner.visible and banner_left == 0) or (widgets.toast.visible and toast_left == 0) \
		or (widgets.comms_panel.visible and comms_left == 0) or (widgets.mission_receipt.visible and mission_receipt_left == 0):
		layout_notifications()
	elif widgets.banner.visible:
		widgets.banner.modulate.a = clampf(banner_left / .65, 0, 1)

func build_story(s: Vector2) -> void:
	var overlay = screen("story", true)
	var margin = 18.0 if phone else 45.0
	var width = s.x - margin * 2
	var image_width = width * 0.53
	var art = TextureRect.new(); art.position = Vector2(margin, margin); art.size = Vector2(image_width, s.y - margin * 2)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; art.clip_contents = true; art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(art); widgets.story_art = art
	widgets.story_map=StoryBiomeArt.new();widgets.story_map.mode="paused";art.add_child(widgets.story_map);widgets.story_map.hide()
	var left = margin + image_width + 24
	var available = s.x - left - margin
	widgets.story_page = text(overlay, "", Rect2(left, margin + 4, available, 24), 12, MINT)
	widgets.story_title = text(overlay, "", Rect2(left, margin + 40, available, 90), 26 if phone else 40, TEXT, true)
	widgets.story_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var body = RichTextLabel.new(); localized_nodes.append(body); body.auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED; body.position = Vector2(left, margin + 135); body.size = Vector2(available, s.y - margin * 2 - 215)
	body.add_theme_font_override("normal_font", normal_font); body.add_theme_font_size_override("normal_font_size", 17 if phone else 23); body.add_theme_color_override("default_color", TEXT)
	body.scroll_active = true; body.bbcode_enabled = false; overlay.add_child(body);TextDragScroll.attach(body); widgets.story_body = body
	button(overlay, "DEVAM  →", Rect2(left, s.y - margin - 60, available * 0.60, 56), "story_next", "", true)
	add_save_button(overlay, Rect2(margin, s.y - margin - 60, 190, 56))
	button(overlay, "ATLA", Rect2(left + available * 0.64, s.y - margin - 60, available * 0.36, 56), "story_skip")

func show_story(page: Dictionary) -> void:
	widgets.story_art.texture = Story.IMAGES[page.image]
	widgets.story_map.hide()
	widgets.story_page.text = "SEFER GÜNLÜĞÜ"
	widgets.story_title.text = page.title; widgets.story_body.text = page.text
	widgets.story_body.scroll_to_line(0)

func add_save_button(parent: Control, rect: Rect2) -> void:
	var b = button(parent, ExpeditionText.t("save_label")+("" if phone else " / F5"), rect, "manual_save")
	b.set_meta("verbatim", true)
	b.add_theme_color_override("font_color", Color("ffd08a")); save_buttons.append(b)

func update_save_state(allowed: bool, available: bool) -> void:
	for b in save_buttons: b.visible = allowed
	if widgets.has("manual_load"): widgets.manual_load.disabled = not available

func story_text(parent: Control, rect: Rect2, font_size: int) -> RichTextLabel:
	var body = RichTextLabel.new(); localized_nodes.append(body); body.auto_translate_mode=Node.AUTO_TRANSLATE_MODE_DISABLED; body.position = rect.position; body.size = rect.size; body.scroll_active = true
	body.add_theme_font_size_override("normal_font_size",font_size); body.add_theme_color_override("default_color",TEXT); parent.add_child(body);TextDragScroll.attach(body); return body

func build_module_page(page: Control) -> void:
	build_special_hangar_card(page, 0, "MODÜL", "mod_title", "mod_description", "weapon_mod")
	build_special_hangar_card(page, 1, "ÖZEL ÇEKİRDEK", "sig_title", "sig_detail", "upgrade_signature")

func build_maneuver_page(page: Control) -> void:
	build_special_hangar_card(page, 0, "MANEVRA", "engine_title", "engine_detail", "upgrade_engine")
	build_special_hangar_card(page, 1, "GÖVDE", "doctrine_title", "doctrine_detail")

func build_special_hangar_card(page: Control, slot: int, caption: String, title_key: String, detail_key: String, command: String = "") -> void:
	var card := hangar_card(page, slot)
	var layout := hangar_card_layout(card, not command.is_empty())
	text(card, caption, Rect2(layout.inset, 4 if phone else 15, layout.copy_width, 19 if phone else 25), 14 if phone else 17, Atlas.COPPER, true)
	widgets[title_key] = text(card, "", layout.title, 22 if phone else 32, Atlas.INK, true)
	widgets[detail_key] = story_text(card, layout.detail, 16 if phone else 20)
	widgets[detail_key].add_theme_color_override("default_color", Atlas.SUBTLE)
	if not command.is_empty():
		widgets[command] = button(card, "", layout.action, command)
	if command == "weapon_mod":
		var state := text(card, "", Rect2(layout.action.position.x, layout.action.position.y - 20,
			layout.action.size.x, 19), 13 if phone else 15, Atlas.SUBTLE, true)
		state.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		widgets.mod_state = state

func update_maneuver_page(run: RunState) -> void:
	var d = run.doctrine()
	widgets.engine_title.text = "MOTOR %d / %d" % [mini(run.engine_level,d.engine),d.engine]
	widgets.engine_detail.text = "%d HIZ · İVME %d\nTemel hız: %d. Motor hızı ve tepkiyi artırır.\nFilo motor araştırması: %d." % [run.maneuver_speed(),run.maneuver_acceleration(),run.ship().speed,run.engine_level]
	purchase_button("upgrade_engine","MANEVRA +1",run.engine_cost(),run.engine_lock().is_empty() and run.affordable(run.engine_cost()))
	if not run.engine_lock().is_empty(): widgets.upgrade_engine.text = run.engine_lock()
	widgets.doctrine_title.text = d.title + " UZMANLIĞI"
	widgets.doctrine_detail.text = "GÖVDE SINIRLARI\nMotor %d · Kalkan %d\nReaktör %d · Temel silah %d yön\nRefit başına +%.1f gövde\n\nAraştırma filoda korunur; bu gövde kendi sınırını uygular. Özel çekirdeğin atış biçimi korunur." % [d.engine,d.shield,d.reactor,d.rays,d.refit]

func update_module_page(run: RunState) -> void:
	widgets.mod_title.text = "%s · %s" % [run.weapon().title, "ETKİ GÜÇLENDİRİCİ" if run.weapon_id == "hybrid" else Scenario.MOD_NAMES[run.weapon_id]]
	widgets.mod_description.text = "Çekirdek hasarı +%6. Ek hasar, zincir, yankı ve çekim etkileri +%20 güçlenir. Atış biçimi korunur." if run.weapon_id == "hybrid" else Scenario.MOD_HELP[run.weapon_id]
	if run.weapon_id == "pulse" and run.level >= 80: widgets.mod_description.text = widgets.mod_description.text.replace("%45","%55")
	if run.weapon_id == "magma" and run.level >= 80: widgets.mod_description.text = widgets.mod_description.text.replace("6 mayın","8 mayın")
	var installed = bool(run.weapon_mods.get(run.weapon_key(), false))
	widgets.mod_state.text = ("AÇIK" if run.mod_active() else "KAPALI") if installed else "TAKILI DEĞİL"
	widgets.mod_state.add_theme_color_override("font_color", MINT if run.mod_active() else Atlas.SUBTLE)
	widgets.weapon_mod.text = ("MODÜLÜ KAPAT" if run.mod_active() else "MODÜLÜ ETKİNLEŞTİR") if installed else "MODÜLÜ TAK · " + Catalog.cost_text(Scenario.mod_cost(run.weapon_id))
	widgets.weapon_mod.disabled = not installed and (run.total_progress() < 3 or not run.affordable(Scenario.mod_cost(run.weapon_id)))
	if not installed and run.total_progress() < 3: widgets.weapon_mod.text = "3 TAMAMLANMIŞ STAGE GEREKİR"
	widgets.sig_title.text = "ÖZEL ÇEKİRDEK %d / 3" % run.signature_tier() if run.ship().generation > 0 else "KLASİK GÖVDE AR-GE"
	widgets.sig_detail.text = run.ship().description if run.ship().generation > 0 else "İlk geminle devam edebilirsin. Bütün temel silahlar 120 güç / 100 hıza kadar gelişir. Yeni araştırma kademeleri son galaksiye dek açılır; reaktör ve refit de devam eder."
	widgets.upgrade_signature.text = "ÇEKİRDEK +1\n" + Catalog.cost_text(run.signature_cost())
	widgets.upgrade_signature.disabled = not run.signature_lock().is_empty() or not run.affordable(run.signature_cost())
	if not run.signature_lock().is_empty(): widgets.upgrade_signature.text = "G120 / H100" if run.ship().generation == 0 else run.signature_lock()

func build_operations(s: Vector2) -> void:
	var overlay = screen("operations",true)
	var size = Vector2(minf(1100,s.x-24),438 if phone else 700)
	var p = box(overlay,Rect2((s-size)*.5,size))
	var amber := Color("edbb78")
	text(p,"DÜNYA / SEFER",Rect2(22,8,size.x-160,20),12,amber,true)
	widgets.ops_title = text(p,"",Rect2(22,28,size.x-160,36),21 if phone else 30,TEXT,true)
	button(p,ExpeditionText.t("back"),Rect2(size.x-125,10,103,56),"operations_close")
	var art := TextureRect.new()
	art.position = Vector2(22,76)
	art.size = Vector2(size.x*.41,size.y-98)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(art)
	widgets.ops_art = art
	var right := art.position.x + art.size.x + 16.0
	var briefing := box(p, Rect2(right, 76, size.x - right - 22, size.y - 98), Color("16202e"))
	var inner := briefing.size.x - 28.0
	widgets.ops_count = text(briefing,"",Rect2(14,10,inner,36 if phone else 50),20 if phone else 30,amber,true)
	var details_top := 54.0 if phone else 73.0
	widgets.ops_body = story_text(briefing,Rect2(14,details_top,inner,briefing.size.y-details_top-84),17 if phone else 21)
	widgets.send_aid = button(briefing,"",Rect2(14,briefing.size.y-70,inner,56),"send_aid","",true)

func show_operations(run: RunState) -> void:
	read_station_notice(run, "operations")
	var chapter = CampaignStory.chapter(run); var stats = run.chapter_stats(chapter)
	widgets.ops_title.text = Story.CHAPTER_TITLES[chapter]
	widgets.ops_art.texture = Story.IMAGES[CampaignStory.ARCS[chapter].image]
	widgets.ops_count.text = ExpeditionText.t("aid_count") % stats.aid
	widgets.ops_body.text = ExpeditionText.t("request_help")
	widgets.ops_body.scroll_to_line(0)
	widgets.send_aid.text=ExpeditionText.t("delivered") if run.aid_sent() else ExpeditionText.t("dispatch")+" · "+Catalog.cost_text(run.aid_cost())
	widgets.send_aid.disabled = run.aid_sent() or not run.affordable(run.aid_cost())
	screens.operations.show()
	localize_visible()

func build_loss(s: Vector2) -> void:
	var overlay = screen("loss", true)
	var size = Vector2(minf(900, s.x - 24), 438 if phone else 650)
	var p = box(overlay, Rect2((s - size) * 0.5, size))
	widgets.loss_title = text(p, "", Rect2(22, 12, size.x - 44, 50), 34, Color("ffb688"), true)
	widgets.loss_detail = text(p, "", Rect2(22, 68, size.x - 44, 74 if phone else 108), 17, TEXT)
	widgets.loss_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var top = 147.0 if phone else 218.0
	widgets.loss_ship = button(p, "", Rect2(22, top, size.x - 44, 56), "replacement_fleet")
	widgets.replacement = button(p, "YEDEK GEMİ AL · 1 KREDİ", Rect2(22, top + 64, size.x - 44, 56), "replacement", "", true)
	widgets.loss_load = button(p, "SON SEFER KAYDINI YÜKLE", Rect2(22, top + 128, (size.x - 54) * 0.5, 56), "load_manual")
	button(p, "BAŞTAN BAŞLA", Rect2(32 + (size.x - 54) * 0.5, top + 128, (size.x - 54) * 0.5, 56), "loss_start")
	button(p, "ANA MENÜ", Rect2(22, size.y - 62, size.x - 44, 56), "menu")

func show_loss(run: RunState, owned: Array, manual_available: bool) -> void:
	widgets.loss_title.text = "GAME OVER" if run.credits == 0 or owned.is_empty() else "GEMİ KAYBEDİLDİ"
	widgets.loss_detail.text = "Yedek gemi kredisi: %d\n%s" % [run.credits, "Kredi tükendi. Son sefer kaydını yükle veya yeni sefere başla." if run.credits == 0 else "1 krediyle yedek gemi alıp bu uçuşu yeniden dene. Donanım korunur; taşınan madenlerin %25’i kaybolur."]
	if run.fleet_risk and run.credits > 0 and not owned.is_empty():
		widgets.loss_detail.text = ExpeditionText.t("ship_loss_help") + " · %d" % run.credits
	if owned.is_empty():widgets.loss_detail.text=ExpeditionText.t("no_fleet")
	if loss_source_ship != run.ship_id or not owned.has(loss_selected_ship):
		loss_source_ship = run.ship_id
		loss_selected_ship = run.ship_id if owned.has(run.ship_id) else str(owned[0]) if not owned.is_empty() else ""
	select_replacement_ship(loss_selected_ship)
	widgets.replacement.disabled = run.credits == 0 or owned.is_empty(); widgets.loss_ship.disabled = widgets.replacement.disabled
	widgets.loss_load.disabled = not manual_available

func replacement_ship_id() -> String:
	return loss_selected_ship

func select_replacement_ship(id: String) -> void:
	loss_selected_ship = id
	widgets.loss_ship.text = Catalog.ship_spec(id).title + "   ›" if Catalog.valid_ship(id) else ""

func starter_readout(spec: ShipSpec) -> String:
	return "HIZ %d · KALKAN %d · ATEŞ ×%.2f" % [spec.speed,ceili(ShipDoctrine.shield_capacity(spec,0)),spec.weapon_power]

func build_settings(s: Vector2) -> void:
	var overlay := screen("settings", true)
	var panel_size := Vector2(minf(s.x - 24, 900), 405 if phone else 460)
	var panel := box(overlay, Rect2((s - panel_size) * .5, panel_size))
	text(panel, "AYARLAR", Rect2(22, 15, panel_size.x - 114, 42), 29, TEXT, true)
	widgets.settings_close = close_button(panel, "settings_close")
	var width := (panel_size.x - 64) * .5
	var right_x := width + 42.0
	text(panel, "DİL / LANGUAGE", Rect2(22, 76, width, 22), 14, MINT, true)
	text(panel, "SES DÜZEYİ", Rect2(right_x, 76, width, 22), 14, MINT, true)
	var i := 0
	var language_width := (width - 8) * .5
	for code in Loc.LANGUAGES:
		var rect := Rect2(22 + (i % 2) * (language_width + 8), 102 + (i / 2) * 60, language_width, 56)
		widgets["language_" + code] = button(panel, Loc.LANGUAGES[code], rect, "language", code)
		i += 1
	add_volume_slider(panel, "music", Rect2(right_x, 102, width, 56))
	add_volume_slider(panel, "sound", Rect2(right_x, 209, width, 56))
	var toggle_width := (panel_size.x - 68.0) / 4.0
	var toggles := ["haptics", "parallax", "shake", "auto_fire"]
	for index in toggles.size():
		var key: String = toggles[index]
		widgets[key] = button(panel, "", Rect2(22.0 + index * (toggle_width + 8.0), 326, toggle_width, 56), key)
	widgets.auto_fire.set_meta("verbatim", true)
	if not phone:
		for index in 2:
			var key := "fire_key" if index == 0 else "missile_key"
			widgets[key] = button(panel, "", Rect2(22 + index * (width + 20), 388, width, 48), "bind_weapon_key", key)
			widgets[key].set_meta("verbatim", true)

func add_volume_slider(panel: Control, key: String, rect: Rect2) -> void:
	widgets[key] = button(panel, "", rect, key)
	var value_label := text(panel, "100%", Rect2(rect.end.x - 57.0, rect.end.y + 5.0, 55, 34), 17, MINT, true)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var slider := TouchVolumeSlider.new()
	slider.position = Vector2(rect.position.x + 5.0, rect.end.y + 3.0)
	slider.size = Vector2(rect.size.x - 73.0, 40.0)
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = 100.0
	var track := StyleBoxFlat.new()
	track.bg_color = Color("324757")
	track.set_corner_radius_all(4)
	track.content_margin_top = 3.0
	track.content_margin_bottom = 3.0
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = MINT
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0, .68, .80, .96, 1])
	gradient.colors = PackedColorArray([Color("eafff6"), Color("eafff6"), MINT, Color(MINT,.3), Color(MINT,0)])
	var thumb := GradientTexture2D.new()
	thumb.gradient = gradient
	thumb.width = 23
	thumb.height = 23
	thumb.fill = GradientTexture2D.FILL_RADIAL
	thumb.fill_from = Vector2(.5,.5)
	thumb.fill_to = Vector2(1,.5)
	slider.add_theme_icon_override("grabber", thumb)
	slider.add_theme_icon_override("grabber_highlight", thumb)
	panel.add_child(slider)
	widgets[key + "_volume"] = slider
	widgets[key + "_volume_value"] = value_label
	slider.value_changed.connect(func(level: float):
		value_label.text = "%d%%" % roundi(level)
		action.emit(key + "_volume", str(roundi(level)))
	)

func show_settings() -> void:
	root.move_child(screens.settings, root.get_child_count() - 1)
	screens.settings.show()
	localize_visible()

func update_settings() -> void:
	for code in Loc.LANGUAGES: widgets["language_"+code].disabled=code==Loc.locale

func update_difficulty_profile(profile: Dictionary, preview: bool=false) -> void:
	difficulty_profile=profile;difficulty_preview=preview
	update_difficulty(new_game_mode)

func update_difficulty(mode: String) -> void:
	new_game_mode=Difficulty.valid(mode)
	difficulty_page=Difficulty.ORDER.find(new_game_mode)/4
	refresh_difficulty_page()

func refresh_difficulty_page() -> void:
	if not widgets.has("difficulty_heading"):return
	for n in Difficulty.ORDER.size():
		var id=Difficulty.ORDER[n];var choice:Button=widgets["difficulty_"+id]
		var locked=not difficulty_preview and not Difficulty.available(id,difficulty_profile)
		choice.visible=n/4==difficulty_page;choice.disabled=id==new_game_mode
		choice.add_theme_stylebox_override("disabled",choice.get_theme_stylebox("pressed"))
		choice.add_theme_color_override("font_disabled_color",MINT)
		choice.text=Difficulty.rules(id).title+("\nKİLİTLİ" if locked else "")
		# The requirement already has a dedicated line below; a tooltip covers choices.
		choice.tooltip_text=""
		choice.self_modulate=MUTED if locked else Color.WHITE
		choice.add_theme_font_size_override("font_size",18 if locked else 20)
		choice.set_meta("original_font_size",18 if locked else 20)
	widgets.difficulty_heading.text=("YENİ SEFER ZORLUĞU" if difficulty_page==0 else "BİTİRME SONRASI")+" · %d/2"%(difficulty_page+1)
	widgets.difficulty_prev.disabled=difficulty_page==0;widgets.difficulty_next.disabled=difficulty_page==1
	var shown=new_game_mode if Difficulty.ORDER.find(new_game_mode)/4==difficulty_page else Difficulty.ORDER[difficulty_page*4]
	widgets.difficulty_info.text=Difficulty.LOCK_HELP if difficulty_page==1 and not difficulty_preview and not Difficulty.postgame_unlocked(difficulty_profile) else Difficulty.rules(shown).description

func shift_difficulty_page(direction: int) -> void:
	difficulty_page=clampi(difficulty_page+direction,0,1);refresh_difficulty_page()

func build_records(s: Vector2) -> void:
	var overlay=screen("records",true)
	var size=Vector2(minf(s.x-24,1000),438 if phone else minf(s.y-24,760))
	var p=box(overlay,Rect2((s-size)*.5,size))
	text(p,"KAPTAN SİCİLİ",Rect2(20,12,size.x-110,28),21,MINT,true)
	close_button(p, "records_close")
	widgets.records_summary=text(p,"",Rect2(20,72,size.x-40,82),14,TEXT);widgets.records_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var scroll=ScrollContainer.new();scroll.position=Vector2(20,163);scroll.size=Vector2(size.x-40,size.y-177);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;p.add_child(scroll);TextDragScroll.attach(scroll)
	var body=VBoxContainer.new();body.mouse_filter=Control.MOUSE_FILTER_IGNORE;body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",12);scroll.add_child(body)
	widgets.badges = {}
	widgets.badge_icons = {}
	for badge in PilotLog.BADGES:
		var item := HBoxContainer.new()
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_theme_constant_override("separation", 10)
		body.add_child(item)
		var icon := PilotBadgeIcon.new()
		icon.category = PilotLog.icon_category(badge[0])
		icon.custom_minimum_size = Vector2(38, 40)
		item.add_child(icon)
		var row := Label.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_font_size_override("font_size", 17 if phone else 18)
		item.add_child(row)
		localized_nodes.append(row)
		widgets.badges[badge[0]] = row
		widgets.badge_icons[badge[0]] = icon

func show_records(profile: Dictionary) -> void:
	var replays: PackedStringArray=[]
	for id in Difficulty.ORDER: replays.append("%s %s" % [Loc.t(Difficulty.rules(id).title),Catalog.amount_text(int(profile.get("difficulty_records",{}).get(id,{}).get("best",0)))])
	widgets.records_summary.text="TOPLAM PUAN %s · REKOR %s · BAŞARIM %d/%d\n%s" % [Catalog.amount_text(int(profile.get("total_score",0))),Catalog.amount_text(int(profile.get("best_score",0))),profile.get("achievements",{}).size(),PilotLog.BADGES.size()," / ".join(replays)]
	for badge in PilotLog.BADGES:
		var unlocked=profile.get("achievements",{}).has(badge[0])
		var row: Label = widgets.badges[badge[0]]
		row.text = badge[1] + "\n" + badge[2]
		row.add_theme_color_override("font_color", MINT if unlocked else MUTED)
		var icon: PilotBadgeIcon = widgets.badge_icons[badge[0]]
		icon.earned = unlocked
		icon.queue_redraw()
	screens.records.show();localize_visible()

func show_player_name(value: String) -> void:
	if widgets.has("player_name"): widgets.player_name.text = value

func scroll_rows(parent: Control, rect: Rect2) -> VBoxContainer:
	var scroll = ScrollContainer.new()
	scroll.position = rect.position
	scroll.size = rect.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	TextDragScroll.attach(scroll)
	var rows = VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", 6)
	scroll.add_child(rows)
	return rows

func clear_rows(rows: VBoxContainer) -> void:
	for node in rows.get_children():
		rows.remove_child(node)
		node.queue_free()
	localized_nodes = localized_nodes.filter(func(n): return is_instance_valid(n) and n.is_inside_tree())
	var scroll: ScrollContainer = rows.get_parent()
	scroll.scroll_vertical = 0

func open_player_panel(key: String) -> void:
	var overlay: Control = screens[key]
	root.move_child(overlay, root.get_child_count()-1)
	overlay.show()
	localize_visible()

func build_cinematic_archive(s: Vector2) -> void:
	var overlay := screen("cinematic_archive", true)
	var size := Vector2(minf(s.x - 24, 860), minf(s.y - 20, 550))
	var panel := box(overlay, Rect2((s - size) * .5, size))
	text(panel, "SİNEMATİK ARŞİVİ", Rect2(22, 13, size.x - 130, 48), 27, MINT, true)
	close_button(panel, "archive_close")
	widgets.cinematic_rows = scroll_rows(panel, Rect2(22, 77, size.x - 44, size.y - 93))

func show_cinematic_archive(films: Array[Dictionary]) -> void:
	var rows: VBoxContainer = widgets.cinematic_rows
	clear_rows(rows)
	var width: float = rows.get_parent().size.x - 18
	var position_width := minf(224, width * .31)
	var button_width := minf(126, width * .21)
	for film in films:
		var row := Panel.new()
		row.custom_minimum_size.y = 62
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_stylebox_override("panel", style(Color("102330")))
		rows.add_child(row)
		var title_width := width - position_width - button_width - 24
		text(row, film.title, Rect2(12, 7, title_width - 12, 48), 19, TEXT, true)
		var place := text(row, film.location, Rect2(title_width + 5, 7, position_width, 48), 16, MINT)
		place.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		button(row, "İZLE", Rect2(width - button_width - 6, 3, button_width, 56), "archive_watch", film.id)
	open_player_panel("cinematic_archive")
	root.move_child(screens.notifications, root.get_child_count() - 1)

func build_profiles(s: Vector2) -> void:
	var overlay = screen("profiles", true)
	var size = Vector2(minf(s.x - 24, 810), minf(s.y - 20, 430))
	var p = box(overlay, Rect2((s - size) * .5, size))
	text(p, "PROFİL SEÇ", Rect2(22, 13, size.x - 320, 48), 27, MINT, true)
	button(p, "AYARLAR", Rect2(size.x - 242, 8, 150, 56), "settings")
	widgets.profiles_close = close_button(p, "profiles_close")
	text(p, "Devam etmek için bir profil seç veya yeni bir rumuz oluştur.",
		Rect2(22, 65, size.x - 44, 35), 15, TEXT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.profile_rows = scroll_rows(p, Rect2(22, 201, size.x - 44, size.y - 216))
	widgets.profile_error = text(p, "", Rect2(22, 167, size.x - 44, 28), 14, Color("ffb294"))
	var name_edit = TouchNameEdit.new()
	name_edit.max_length = PlayerProfiles.NAME_LENGTH
	name_edit.placeholder_text = Loc.t("Rumuzun")
	name_edit.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	name_edit.position = Vector2(22, 105)
	name_edit.size = Vector2(size.x - 260, 56)
	name_edit.add_theme_font_size_override("font_size", 18)
	p.add_child(name_edit)
	widgets.player_input = name_edit
	name_edit.text_submitted.connect(func(_value): action.emit("profile_create", ""))
	button(p, "PROFİL OLUŞTUR", Rect2(size.x - 228, 105, 206, 56), "profile_create", "", true)

func show_profiles(players: Array, active_id: String, legacy: bool) -> void:
	var rows: VBoxContainer = widgets.profile_rows
	clear_rows(rows)
	widgets.profile_error.text = ""
	widgets.profiles_close.visible = not active_id.is_empty()
	if players.is_empty():
		var hint = "Mevcut kayıtlar ve ilerleme, oluşturulan ilk profile aktarılacak." if legacy else "İlk profilini oluştur."
		text(rows, hint, Rect2(0, 0, rows.get_parent().size.x - 24, 50), 16, MINT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for player in players:
		var row = Control.new()
		row.custom_minimum_size.y = 56
		rows.add_child(row)
		var width: float = rows.get_parent().size.x - 18
		var name_button = button(row, player.name, Rect2(0, 0, width - 108, 56), "profile_select", player.id, player.id == active_id)
		name_button.set_meta("verbatim", true)
		name_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button(row, "SİL", Rect2(width - 98, 0, 98, 56), "profile_delete_request", player.id)
	open_player_panel("profiles")

func show_profile_error(message: String) -> void:
	widgets.profile_error.text = message
	localize_visible()

func build_profile_delete(s: Vector2) -> void:
	var overlay = screen("profile_delete", true)
	var size = Vector2(minf(s.x - 24, 690), 270)
	var p = box(overlay, Rect2((s - size) * .5, size))
	text(p, "PROFİL SİLİNSİN Mİ?", Rect2(22, 17, size.x - 44, 42), 25, TEXT, true)
	widgets.delete_player_name = text(p, "", Rect2(22, 63, size.x - 44, 39), 22, MINT, true)
	widgets.delete_player_name.set_meta("verbatim", true)
	text(p, "Bu profilin kayıtları, ilerlemesi ve skoru kalıcı olarak silinecek.",
		Rect2(22, 115, size.x - 44, 56), 17, TEXT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var width = (size.x - 54) * .5
	button(p, "VAZGEÇ", Rect2(22, 191, width, 56), "profile_delete_cancel", "", true)
	var delete = button(p, "KALICI OLARAK SİL", Rect2(32 + width, 191, width, 56), "profile_delete_confirm")
	delete.add_theme_color_override("font_color", Color("ffb294"))

func show_profile_delete(name: String) -> void:
	widgets.delete_player_name.text = name
	open_player_panel("profile_delete")

func build_scores(s: Vector2) -> void:
	var overlay = screen("scores", true)
	var size = Vector2(minf(s.x - 24, 810), minf(s.y - 20, 430))
	var p = box(overlay, Rect2((s - size) * .5, size))
	text(p, "SKOR TABLOSU", Rect2(22, 13, size.x - 130, 48), 26, MINT, true)
	close_button(p, "scores_close")
	text(p, "Bu cihazdaki profiller en iyi sefer puanına göre sıralanır.",
		Rect2(22, 64, size.x - 44, 38), 15, TEXT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var list := Rect2(22, 143, size.x - 44, size.y - 157)
	var width := list.size.x - 18.0
	var difficulty_x := width - SCORE_NUMBER_WIDTH - SCORE_DIFFICULTY_WIDTH - SCORE_COLUMN_GAP
	text(p, "PİLOT", Rect2(88, 110, difficulty_x - 74, 26), 14, MINT, true)
	var difficulty := text(p, "REKOR ZORLUĞU", Rect2(22 + difficulty_x, 110, SCORE_DIFFICULTY_WIDTH, 26), 14, MINT, true)
	difficulty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var heading = text(p, "EN İYİ SKOR", Rect2(22 + width - SCORE_NUMBER_WIDTH, 110, SCORE_NUMBER_WIDTH - 8, 26), 14, MINT, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	widgets.score_rows = scroll_rows(p, list)

func show_scores(players: Array, active_id: String) -> void:
	var rows: VBoxContainer = widgets.score_rows
	clear_rows(rows)
	var width: float = rows.get_parent().size.x - 18
	var difficulty_x := width - SCORE_NUMBER_WIDTH - SCORE_DIFFICULTY_WIDTH - SCORE_COLUMN_GAP
	for i in players.size():
		var player: Dictionary = players[i]
		var row = Panel.new()
		row.custom_minimum_size.y = 46
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_stylebox_override("panel", style(Color("153136") if player.id == active_id else Color("102330")))
		rows.add_child(row)
		text(row, str(i + 1), Rect2(13, 5, 45, 35), 17, MINT, true)
		text(row, player.name, Rect2(66, 5, difficulty_x - 74, 35), 17, TEXT, true).set_meta("verbatim", true)
		var mode: String = player.get("record_difficulty", "")
		var title: String = Difficulty.rules(mode).title if not mode.is_empty() else "—"
		var difficulty := text(row, title, Rect2(difficulty_x, 5, SCORE_DIFFICULTY_WIDTH, 35), 16, TEXT)
		difficulty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var score = text(row, str(player.score), Rect2(width - SCORE_NUMBER_WIDTH, 5, SCORE_NUMBER_WIDTH - 8, 35), 17, MINT, true)
		score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	open_player_panel("scores")

func localize_visible() -> void:
	for node in localized_nodes:
		if not is_instance_valid(node) or not node.is_visible_in_tree(): continue
		var unchanged = node.has_meta("localized_last") and node.get_meta("localized_last") == node.text
		if unchanged and node.get_meta("localized_locale", "") == Loc.locale: continue
		var source: String = str(node.get_meta("localized_source", node.text)) if unchanged else node.text
		var result=source if node.has_meta("verbatim") else Loc.t(source)
		node.text=result;node.set_meta("localized_last",result)
		node.set_meta("localized_source",source);node.set_meta("localized_locale",Loc.locale)
		if node is Label and node.has_meta("layout_size") and node.autowrap_mode!=TextServer.AUTOWRAP_OFF:
			var target:Vector2=node.get_meta("layout_size",node.size)
			var font=node.get_theme_font("font");var original=int(node.get_meta("original_font_size",node.get_theme_font_size("font_size")))
			node.set_meta("original_font_size",original)
			var fit=original
			while fit>(11 if phone else 10) and font.get_multiline_string_size(result,HORIZONTAL_ALIGNMENT_LEFT,target.x,fit).y>target.y:
				fit-=1
			node.add_theme_font_size_override("font_size",fit);node.size=target
		if node is Button or (node is Label and node.has_meta("layout_size") and node.autowrap_mode==TextServer.AUTOWRAP_OFF):
			var f=node.get_theme_font("font")
			var original=int(node.get_meta("original_font_size",node.get_theme_font_size("font_size")))
			node.set_meta("original_font_size",original)
			var lines: PackedStringArray = result.split("\n")
			var widest := 0.0
			for line in lines:
				widest = maxf(widest, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, original).x)
			var available: Vector2 = node.size - Vector2(2.0, 0.0)
			if node is Button:
				available -= node.get_theme_stylebox("normal").get_minimum_size()
			var fit := mini(original, maxi(11 if phone else 10, int(original * available.x / maxf(1.0, widest))))
			if Atlas.applies(node) and lines.size() > 1:
				var spacing: int = node.get_theme_constant("line_spacing") if node is Label else 0
				while fit > 11 and f.get_height(fit) * lines.size() + spacing * (lines.size() - 1) > available.y:
					fit -= 1
			node.add_theme_font_size_override("font_size",fit)

func build_new_game(s: Vector2) -> void:
	var overlay=screen("new_game",true)
	var size=Vector2(minf(1040,s.x-24),minf(444,s.y-16))
	var p=box(overlay,Rect2((s-size)*.5,size));s=size
	text(p,ExpeditionText.t("new_run"),Rect2(22,12,s.x-275,36),27,MINT,true)
	button(p,"FİLO",Rect2(s.x-248,10,108,56),"fleet")
	button(p,ExpeditionText.t("back"),Rect2(s.x-130,10,108,56),"new_game_close")
	widgets.new_hangar_help=text(p,"",Rect2(22,55,s.x-44,40),17,TEXT);widgets.new_hangar_help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var cards=Control.new();cards.mouse_filter=Control.MOUSE_FILTER_IGNORE;cards.position=Vector2(74,98);cards.size=Vector2(s.x-148,108);p.add_child(cards);widgets.new_game_cards=cards
	widgets.new_ship_prev=button(p,"‹",Rect2(10,122,56,56),"new_ship_page","-1")
	widgets.new_ship_next=button(p,"›",Rect2(s.x-66,122,56,56),"new_ship_page","1")
	widgets.new_ship_detail=text(p,"",Rect2(22,212,s.x-44,39),16,MINT);widgets.new_ship_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	widgets.difficulty_heading=text(p, "YENİ SEFER ZORLUĞU", Rect2(22, 250, s.x - 44, 22), 14, MINT, true)
	var difficulty_width = (s.x - 148 - 30) / 4
	widgets.difficulty_prev=button(p,"‹",Rect2(10,274,56,56),"difficulty_page","-1")
	widgets.difficulty_next=button(p,"›",Rect2(s.x-66,274,56,56),"difficulty_page","1")
	for n in Difficulty.ORDER.size():
		var id = Difficulty.ORDER[n]
		widgets["difficulty_" + id] = button(p, Difficulty.rules(id).title,
			Rect2(74 + (n%4) * (difficulty_width + 10), 274, difficulty_width, 56), "difficulty", id)
		# Two-line locked labels otherwise exceed 56px with desktop's 12px padding.
		for state in ["normal","hover","pressed","disabled","focus"]:
			widgets["difficulty_"+id].get_theme_stylebox(state).set_content_margin_all(6)
	var start_y=s.y-60
	widgets.difficulty_info = text(p, "", Rect2(22,333,s.x-44,minf(42,start_y-333-6)),16,TEXT)
	widgets.difficulty_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.new_game_start=button(p,ExpeditionText.t("start"),Rect2(22,start_y,s.x-44,56),"start_selected","",true)
	if new_game_ids.is_empty():new_game_ids=Catalog.SHIPS.keys()
	rebuild_new_game_cards()

func rebuild_new_game_cards() -> void:
	if not widgets.has("new_game_cards"):return
	var holder:Control=widgets.new_game_cards
	for c in holder.get_children():holder.remove_child(c);c.queue_free()
	localized_nodes=localized_nodes.filter(func(n):return is_instance_valid(n) and n.is_inside_tree())
	ship_cards.clear()
	var pages=maxi(1,ceili(new_game_ids.size()/3.0));new_game_page=clampi(new_game_page,0,pages-1)
	var width=(holder.size.x-16)/3
	for index in mini(3,new_game_ids.size()-new_game_page*3):
		var id=str(new_game_ids[new_game_page*3+index]);var spec=Catalog.ship_spec(id)
		var card=button(holder,"",Rect2(index*(width+8),0,width,108),"ship",id);card.clip_contents=true
		card.toggle_mode = true
		var art=TextureRect.new();art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.texture=spec.art;art.position=Vector2(8,5);art.size=Vector2(80 if phone else 100,62);art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(art)
		var left=94 if phone else 112
		text(card,ShipDoctrine.profile(spec).title,Rect2(left,5,width-left-8,20),13,spec.accent)
		text(card,spec.title,Rect2(left,26,width-left-8,36),19,TEXT,true)
		text(card,ExpeditionText.t("ship_card_stats") %[spec.speed,ceili(ShipDoctrine.shield_capacity(spec,0)),spec.weapon_power],Rect2(10,67,width-20,39),14,TEXT)
		ship_cards[id]=card
	widgets.new_ship_prev.disabled=new_game_page==0;widgets.new_ship_next.disabled=new_game_page==pages-1
	widgets.new_hangar_help.text=ExpeditionText.t("new_hangar_help")%[new_game_ids.size(),new_game_page+1,pages]

func new_game_page_ship(direction:int) -> String:
	var last=maxi(0,ceili(new_game_ids.size()/3.0)-1)
	new_game_page=clampi(new_game_page+direction,0,last);rebuild_new_game_cards()
	return str(new_game_ids[new_game_page*3]) if not new_game_ids.is_empty() else ""

func show_new_game(mode: String,ids:Array=[],preferred:String="") -> void:
	if not ids.is_empty():
		new_game_ids=[]
		for id in ids:
			if Catalog.valid_ship(str(id)) and not id in new_game_ids:new_game_ids.append(str(id))
		if new_game_ids.is_empty():new_game_ids=Catalog.SHIPS.keys()
	if not preferred.is_empty() and preferred in new_game_ids:selected=preferred
	if selected in new_game_ids:new_game_page=new_game_ids.find(selected)/3
	rebuild_new_game_cards();select_ship(selected)
	update_difficulty(mode)
	root.move_child(screens.new_game,root.get_child_count()-1);screens.new_game.show();localize_visible()

func update_campaign_preview(data: Dictionary) -> void:
	var has_run := data.get("run") is Dictionary
	Atlas.style_button(widgets.start_button, not has_run)
	Atlas.style_button(widgets.continue_button, has_run)
	widgets.hero_ship.text = ""
	if not has_run:
		return
	var state: Dictionary = data.run
	widgets.hero_ship.text = Loc.t(Campaign.position_text(int(state.get("galaxy", 0)), int(state.get("stage", 0))))
	if float(state.get("hull", 0)) <= 0:
		widgets.hero_ship.text += "\n" + Loc.t("GEMİ KAYBEDİLDİ")

func build_saves(s: Vector2) -> void:
	var overlay=screen("saves",true)
	var size=Vector2(minf(s.x-24,1050),438 if phone else 730)
	var p=box(overlay,Rect2((s-size)*.5,size))
	text(p,ExpeditionText.t("slots"),Rect2(20,12,size.x-155,34),25,MINT,true)
	button(p,ExpeditionText.t("back"),Rect2(size.x-125,8,105,56),"saves_close")
	text(p,ExpeditionText.t("save_here"),Rect2(20,66,size.x-40,42),14,MUTED).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var scroll=ScrollContainer.new();scroll.position=Vector2(20,112);scroll.size=Vector2(size.x-40,size.y-184);scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;p.add_child(scroll);TextDragScroll.attach(scroll)
	var body=VBoxContainer.new();body.mouse_filter=Control.MOUSE_FILTER_IGNORE;body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",10);scroll.add_child(body)
	widgets.save_names=[];widgets.save_info=[];widgets.save_write=[];widgets.save_load=[]
	for i in SaveSlots.COUNT:
		var row=Panel.new();row.custom_minimum_size.y=110;row.mouse_filter=Control.MOUSE_FILTER_PASS;body.add_child(row)
		var edit=TouchNameEdit.new();edit.position=Vector2(8,6);edit.size=Vector2(size.x-350,52);edit.max_length=32;edit.add_theme_font_size_override("font_size",17);row.add_child(edit);widgets.save_names.append(edit)
		var slot_index=i
		edit.text_changed.connect(func(value):save_name_drafts[slot_index]=value)
		widgets.save_info.append(text(row,"",Rect2(8,68,size.x-90,34),13,MUTED))
		widgets.save_write.append(button(row,ExpeditionText.t("save"),Rect2(size.x-334,6,138,56),"save_named",str(i)))
		widgets.save_load.append(button(row,ExpeditionText.t("load"),Rect2(size.x-186,6,124,56),"load_named",str(i),true))
	widgets.legacy_load=button(p,ExpeditionText.t("legacy"),Rect2(20,size.y-64,size.x-40,56),"load_quick")

func show_saves(allowed: bool,legacy: bool,player_id: String = "") -> void:
	for row in SaveSlots.rows(player_id):
		var i=int(row.index);var data: Dictionary=row.data
		widgets.save_names[i].text=save_name_drafts.get(i,row.name)
		widgets.save_write[i].text=ExpeditionText.t("overwrite") if not data.is_empty() else ExpeditionText.t("save")
		widgets.save_write[i].disabled=not allowed
		widgets.save_load[i].disabled=not data.get("run") is Dictionary
		widgets.save_info[i].text=ExpeditionText.t("empty")
		if data.get("run") is Dictionary:
			var state: Dictionary=data.run
			widgets.save_info[i].text=ExpeditionText.t("slot_info") % [Catalog.ship_spec(str(state.get("ship_id","kestrel"))).title,int(state.get("galaxy",0))+1,int(state.get("stage",0))+1,int(state.get("credits",0))]
	widgets.legacy_load.disabled=not legacy
	root.move_child(screens.saves,root.get_child_count()-1);screens.saves.show()
	root.move_child(screens.notifications,root.get_child_count()-1)

func build_exploration(s: Vector2) -> void:
	var overlay=screen("exploration",true)
	var size=Vector2(minf(s.x-24,1120),438 if phone else 740)
	var p=box(overlay,Rect2((s-size)*.5,size))
	text(p,ExpeditionText.t("expedition"),Rect2(20,10,size.x-150,36),24,MINT,true)
	button(p,ExpeditionText.t("back"),Rect2(size.x-125,8,105,56),"exploration_close")
	widgets.expedition_title=text(p,"",Rect2(20,60,size.x-40,34),22,Color("c5a6ff"),true)
	widgets.expedition_map=BiomeCard.new();widgets.expedition_map.position=Vector2(20,102);widgets.expedition_map.size=Vector2(size.x*.53-30,74 if phone else 126);p.add_child(widgets.expedition_map)
	widgets.expedition_help=story_text(p,Rect2(20,184 if phone else 240,size.x*.53-30,size.y-(269 if phone else 325)),17 if phone else 20)
	widgets.expedition_launch=button(p,ExpeditionText.t("launch"),Rect2(20,size.y-64,size.x*.53-30,56),"expedition_start","",true)
	widgets.xenite=text(p,"",Rect2(size.x*.53,70,size.x*.47-20,28),17,Color("c5a6ff"),true)
	widgets.gear_title=text(p,"",Rect2(size.x*.53,106,size.x*.47-20,28),18,MINT,true)
	widgets.gear_description=story_text(p,Rect2(size.x*.53,143,size.x*.47-20,102 if phone else 200),17 if phone else 18)
	widgets.gear_previous=button(p,"←",Rect2(size.x*.53,249 if phone else 410,58,56),"gear_shift","-1")
	widgets.gear_next=button(p,"→",Rect2(size.x*.53+68,249 if phone else 410,58,56),"gear_shift","1")
	widgets.gear_equip=button(p,ExpeditionText.t("equip"),Rect2(size.x*.53+136,249 if phone else 410,size.x*.47-156,56),"gear_equip")
	widgets.gear_upgrade=button(p,"",Rect2(size.x*.53,size.y-126,size.x*.47-20,56),"gear_upgrade")
	widgets.gear_off=button(p,ExpeditionText.t("off"),Rect2(size.x*.53,size.y-64,size.x*.47-20,56),"gear_off")

func show_exploration(run: RunState,index: int) -> void:
	read_station_notice(run, "exploration")
	var offer=ExpeditionLog.offer(run)
	widgets.expedition_title.text=ExpeditionText.t("expedition") if offer.is_empty() else MissionBriefing.title(offer,run.galaxy)
	widgets.expedition_help.text=ExpeditionText.t("no_signal") if offer.is_empty() else MissionBriefing.body(run,offer)
	widgets.expedition_launch.disabled=offer.is_empty()
	widgets.expedition_map.event=offer;widgets.expedition_map.galaxy=run.galaxy;widgets.expedition_map.queue_redraw()
	widgets.xenite.text="XENIT %d" % run.exploration.xenite
	var ids = ExpeditionLog.available_gears(run)
	var has_gear = not ids.is_empty()
	widgets.gear_previous.visible = ids.size() > 1
	widgets.gear_next.visible = ids.size() > 1
	for key in ["gear_equip", "gear_off"]:
		widgets[key].visible = has_gear
	widgets.gear_upgrade.hide()
	widgets.gear_upgrade.text = ""
	if has_gear:
		var id: String = ids[posmod(index, ids.size())]
		var tier = ExpeditionLog.gear_tier(run, id)
		widgets.gear_title.text = ExpeditionText.t(id) + " · " + ExpeditionText.t("gear_current_tier") % tier
		widgets.gear_description.text = ExpeditionText.t(id + "_help") + "\n\n" + ExpeditionText.t("single_gear")
		if ExpeditionLog.gear_lock(run, id).is_empty():
			var cost = ExpeditionLog.gear_cost(run, id)
			widgets.gear_upgrade.text = ExpeditionText.t("gear_upgrade") + " · XENIT %d\n" % (1 + tier) + Catalog.cost_text(cost)
			widgets.gear_upgrade.disabled = run.exploration.xenite < 1 + tier or not run.affordable(cost)
			widgets.gear_upgrade.show()
		var equipped = run.exploration.active_gear == id
		widgets.gear_equip.disabled = equipped
		widgets.gear_equip.text = ExpeditionText.t("equipped" if equipped else "equip")
		widgets.gear_off.disabled = run.exploration.active_gear.is_empty()
	else:
		widgets.gear_title.text = ExpeditionText.t("gear_empty_title")
		widgets.gear_description.text = ExpeditionText.t("gear_empty_help")
	root.move_child(screens.exploration, root.get_child_count() - 1)
	screens.exploration.show()
	localize_visible()

func build_gameover(s: Vector2) -> void:
	var overlay = screen("gameover_story")
	overlay.set_meta("atlas_ui", true)
	var night = Color("090b10")
	var viewport_size = get_viewport().get_visible_rect().size / root.scale
	var safe_inset = root.position / root.scale
	var image = TextureRect.new()
	image.texture = preload("res://assets/story/meridyen-shelter.webp")
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.position = -safe_inset
	image.size = viewport_size
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(image)
	var gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, .37, .55, .72, 1.0])
	gradient.colors = PackedColorArray([night, Color(night, .95), Color(night, .73), Color(night, .16), Color(night, .1)])
	var texture = GradientTexture2D.new()
	texture.gradient = gradient
	var shade = TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.position = -safe_inset
	shade.size = viewport_size
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(shade)

	var left = clampf(s.x * .065, 24.0, 105.0)
	var width = minf(510.0, s.x * .49)
	var top = maxf(14.0, (s.y - 290.0) * .5)
	var title = text(overlay, ExpeditionText.t("game_over"), Rect2(left, top, width, 82), 46 if phone else 62, Atlas.INK, true)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.gameover_reason = text(overlay, "", Rect2(left, top + 87, width, 36), 18, Atlas.COPPER, true)
	widgets.gameover_reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.gameover_score = text(overlay, "", Rect2(left, top + 130, width, 27), 18, Atlas.SUBTLE, true)
	var half = (width - 10) * .5
	widgets.gameover_load = button(overlay, "KAYDI YÜKLE", Rect2(left, top + 174, half, 56), "load_manual", "", true)
	button(overlay, "YENİ SEFER", Rect2(left + half + 10, top + 174, half, 56), "loss_start")
	button(overlay, "ANA MENÜ", Rect2(left, top + 240, width, 50), "menu")

func show_gameover(run: RunState, manual_available: bool, animate: bool = false) -> void:
	widgets.gameover_reason.text = ExpeditionText.t("ending_no_credits" if run.credits <= 0 else "no_fleet")
	widgets.gameover_score.text = "PUAN %06d" % Difficulty.score_for(run)
	widgets.gameover_load.disabled = not manual_available
	var overlay: Control = screens.gameover_story
	root.move_child(overlay, root.get_child_count() - 1)
	overlay.show()
	if animate:
		overlay.modulate.a = 0.0
		overlay.create_tween().tween_property(overlay, "modulate:a", 1.0, .72).set_trans(Tween.TRANS_SINE)
	localize_visible()

func show_site_illustration(world: FlightWorld) -> void:
	var e:Dictionary=world.run.exploration.activity
	if e.get("type","") not in ["surface","cave"]:return
	var art:StoryBiomeArt=widgets.story_map
	art.world=world
	var factor=maxf(widgets.story_art.size.x/world.bounds().x,widgets.story_art.size.y/world.bounds().y)
	art.scale=Vector2.ONE*factor;art.position=(widgets.story_art.size-world.bounds()*factor)*.5
	art.show();art.queue_redraw()

func build_discovery(s:Vector2) -> void:
	var overlay=screen("discovery",true)
	var size=Vector2(minf(840,s.x-24),minf(430,s.y-20))
	var p=box(overlay,Rect2((s-size)*.5,size),Color("121c30"))
	text(p,ExpeditionText.t("signal_found"),Rect2(22,14,size.x-44,34),24,Color("c7afff"),true)
	widgets.discovery_title=text(p,"",Rect2(22,54,size.x-44,54),20,TEXT,true);widgets.discovery_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	widgets.discovery_map=BiomeCard.new();widgets.discovery_map.position=Vector2(22,118);widgets.discovery_map.size=Vector2(size.x*.33,110);p.add_child(widgets.discovery_map)
	widgets.discovery_body=story_text(p,Rect2(size.x*.38,118,size.x*.62-22,size.y-196),16)
	button(p,ExpeditionText.t("explore_now"),Rect2(22,size.y-68,(size.x-54)*.5,56),"discovery_accept","",true)
	button(p,ExpeditionText.t("stay_route"),Rect2(32+(size.x-54)*.5,size.y-68,(size.x-54)*.5,56),"discovery_decline")

func show_discovery(state:RunState) -> void:
	var offer=ExpeditionLog.offer(state)
	if offer.is_empty():return
	widgets.discovery_title.text=MissionBriefing.title(offer,state.galaxy)
	widgets.discovery_body.text=MissionBriefing.opening_line(offer)+"\n\n"+ExpeditionText.t("signal_choice")
	widgets.discovery_body.scroll_to_line(0)
	widgets.discovery_map.event=offer;widgets.discovery_map.galaxy=state.galaxy;widgets.discovery_map.queue_redraw()
	root.move_child(screens.discovery,root.get_child_count()-1);screens.discovery.show()
