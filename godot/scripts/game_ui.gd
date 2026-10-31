class_name GameUI
extends CanvasLayer

signal action(name: String, argument: String)

const MINT = Color("79edcb")
const TEXT = Color("e5efeb")
const MUTED = Color("8da6b2")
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
var phone: bool = false
var hangar_tab: String = "weapons"
var hangar_pages: Dictionary = {}
var hangar_tabs: Dictionary = {}

func _ready() -> void:
	normal_font = SystemFont.new(); normal_font.font_names = PackedStringArray(["Helvetica Neue", "Arial"])
	bold_font = SystemFont.new(); bold_font.font_names = PackedStringArray(["Arial", "Helvetica Neue"]); bold_font.font_weight = 800
	root = Control.new(); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	var theme = Theme.new(); theme.default_font = normal_font; theme.default_font_size = 16; root.theme = theme
	layout_root()
	build()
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

func style(bg: Color, border: Color = Color("94b8c028"), border_width: int = 1) -> StyleBoxFlat:
	var box = StyleBoxFlat.new(); box.bg_color = bg; box.border_color = border
	box.set_border_width_all(border_width); box.set_content_margin_all(12)
	return box

func text(parent: Control, value: String, rect: Rect2, size: int = 16, color: Color = TEXT, bold: bool = false) -> Label:
	var label = Label.new(); label.text = value; label.position = rect.position; label.size = rect.size; label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = true
	label.add_theme_font_size_override("font_size", size); label.add_theme_color_override("font_color", color)
	label.add_theme_font_override("font", bold_font if bold else normal_font)
	parent.add_child(label); return label

func button(parent: Control, value: String, rect: Rect2, command: String, argument: String = "", primary: bool = false) -> Button:
	var b = TouchActionButton.new(); b.text = value; b.position = rect.position; b.size = rect.size
	b.add_theme_font_size_override("font_size", 17 if phone else 14); b.add_theme_font_override("font", bold_font)
	b.add_theme_color_override("font_color", Color("0a2922") if primary else TEXT)
	b.add_theme_color_override("font_hover_color", Color("082219") if primary else MINT)
	b.add_theme_color_override("font_pressed_color", Color("082219") if primary else MINT)
	b.add_theme_color_override("font_disabled_color", Color("607a85"))
	b.add_theme_stylebox_override("normal", style(MINT if primary else Color("0d202bdc"), MINT if primary else Color("8db6c039")))
	b.add_theme_stylebox_override("hover", style(Color("a3ffdf") if primary else Color("183b42"), MINT))
	b.add_theme_stylebox_override("pressed", style(Color("5cc9aa") if primary else Color("23504e"), MINT))
	b.add_theme_stylebox_override("disabled", style(Color("13242b"), Color("738a8e22")))
	b.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, MINT, 2))
	if phone:
		b.custom_minimum_size.y = 56
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			b.get_theme_stylebox(state).set_content_margin_all(6)
	b.pressed.connect(func(): b.release_focus(); action.emit(command, argument))
	parent.add_child(b); return b

func box(parent: Control, rect: Rect2, bg: Color = Color("0b1925f5")) -> Panel:
	var p = Panel.new(); p.position = rect.position; p.size = rect.size; p.add_theme_stylebox_override("panel", style(bg)); parent.add_child(p); return p

func screen(key: String, dim: bool = false) -> Control:
	var control = Control.new(); control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(control); screens[key] = control
	if dim:
		var shade = ColorRect.new(); shade.color = Color(0.015, 0.03, 0.05, 0.91); shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); control.add_child(shade)
	return control

func logo(parent: Control, at: Vector2, size: float = 44) -> void:
	var image = TextureRect.new(); image.texture = preload("res://assets/mark.svg"); image.position = at; image.size = Vector2.ONE * size
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; image.mouse_filter = Control.MOUSE_FILTER_IGNORE; parent.add_child(image)

func meter(parent: Control, rect: Rect2, color: Color) -> ProgressBar:
	var bar = ProgressBar.new(); bar.show_percentage = false; bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background = style(Color("849ba22a"), Color.TRANSPARENT, 0); background.set_content_margin_all(0)
	var fill = style(color, Color.TRANSPARENT, 0); fill.set_content_margin_all(0)
	bar.add_theme_stylebox_override("background", background); bar.add_theme_stylebox_override("fill", fill)
	bar.position = rect.position; bar.size = rect.size
	parent.add_child(bar); return bar

func build() -> void:
	var s = area()
	build_menu(s); build_hud(s); build_hangar(s); build_pause(s); build_result(s); build_help(s)
	var notifications = screen("notifications")
	var toast_width = minf(860, s.x - 32)
	var toast_panel = box(notifications, Rect2(s.x * 0.5 - toast_width * 0.5, s.y - 150, toast_width, 56), Color("112b32f0"))
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	widgets.toast = toast_panel; widgets.toast_text = text(toast_panel, "", Rect2(12, 4, toast_width - 24, 48), 15, MINT); widgets.toast_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.toast_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var banner_width = minf(1000, s.x - 32)
	var banner = Control.new(); banner.position = Vector2((s.x - banner_width) * 0.5, s.y * 0.35); banner.size = Vector2(banner_width, 140); banner.mouse_filter = Control.MOUSE_FILTER_IGNORE; notifications.add_child(banner); widgets.banner = banner
	widgets.banner_kicker = text(banner, "", Rect2(0, 0, banner_width, 26), 13, MINT); widgets.banner_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.banner_title = text(banner, "", Rect2(0, 28, banner_width, 65), 30 if phone else 46, TEXT, true); widgets.banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.banner_subtitle = text(banner, "", Rect2(0, 98, banner_width, 28), 15, MUTED); widgets.banner_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_panel.hide(); banner.hide(); set_phase(phase)

func rebuild() -> void:
	layout_root()
	for child in root.get_children():
		root.remove_child(child); child.queue_free()
	screens.clear(); widgets.clear(); ship_cards.clear(); hangar_pages.clear(); hangar_tabs.clear(); build(); select_ship(selected)
	action.emit("refresh", "")

func build_menu(s: Vector2) -> void:
	if phone:
		build_phone_menu(s)
		return
	var menu = screen("menu")
	logo(menu, Vector2(92, 30), 44)
	text(menu, "GALAXY\nM I N E R", Rect2(151, 30, 220, 60), 22, TEXT, true)
	text(menu, "GALAXY MINER PROJECT   /   17.813", Rect2(s.x * 0.36, 42, 580, 30), 12, MUTED)
	button(menu, "UÇUŞ REHBERİ  ↗", Rect2(s.x - 385, 30, 190, 44), "help")
	widgets.sound = button(menu, "SES AÇIK", Rect2(s.x - 175, 30, 100, 44), "sound")
	text(menu, "────   İNSANLIĞIN SON KEŞİF GÖREVİ", Rect2(100, 162, 700, 30), 13, MINT)
	for i in 3:
		text(menu, ["KARANLIĞIN", "ÖTESİNDE", "BİR GELECEK."][i], Rect2(96, 205 + i * 85, 790, 100), 82, MINT if i == 2 else TEXT, true)
	text(menu, "Dünya geride kaldı. Umut, henüz keşfedilmedi.\nGemini seç. Kaynakları topla. Yeni bir yol aç.", Rect2(100, 492, 710, 60), 18, MUTED)
	button(menu, "SEFERE BAŞLA     →", Rect2(100, 575, 245, 60), "start", "", true)
	widgets.continue_button = button(menu, "KAYITTAN DEVAM   ↗", Rect2(363, 575, 260, 60), "continue")
	text(menu, "W A S D  /  OKLAR   HAREKET    ·    OTOMATİK ATEŞ", Rect2(100, 642, 700, 28), 12, MUTED)
	widgets.hero_ship = text(menu, "", Rect2(s.x * 0.66, s.y * 0.65, 430, 60), 13, MUTED)
	text(menu, "●  GEMİNİ SEÇ", Rect2(100, s.y - 242, 500, 28), 12, MINT)
	var card_width = (s.x - 236) / 3.0
	var i = 0
	for id in Catalog.SHIPS:
		var ship: ShipSpec = Catalog.SHIPS[id]
		var card = button(menu, "", Rect2(100 + i * (card_width + 18), s.y - 205, card_width, 125), "ship", id)
		card.clip_contents = true
		var art = TextureRect.new(); art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; art.texture = ship.art; art.position = Vector2(12, 16); art.size = Vector2(115, 90); art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; art.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(art)
		text(card, "GM–0%d  /  %s" % [i + 1, ship.role], Rect2(144, 15, card_width - 160, 24), 12, MUTED)
		text(card, ship.title, Rect2(144, 43, card_width - 160, 32), 24, TEXT, true)
		text(card, "HIZ %d     KALKAN %d     SİLAH %d" % [ship.ratings[0], ship.ratings[1], ship.ratings[2]], Rect2(144, 85, card_width - 155, 22), 10, ship.accent)
		ship_cards[id] = card; i += 1
	text(menu, "GODOT SÜRÜMÜ   /   İLK GALAKSİ", Rect2(100, s.y - 48, 700, 25), 11, MUTED)
	text(menu, "V.0.4  ·  YEREL OYUN", Rect2(s.x - 300, s.y - 48, 230, 25), 11, MUTED)

func build_phone_menu(s: Vector2) -> void:
	var menu = screen("menu")
	logo(menu, Vector2(20, 12), 30)
	text(menu, "GALAXY MINER", Rect2(70, 16, 360, 32), 20, TEXT, true)
	button(menu, "REHBER", Rect2(s.x - 225, 10, 100, 56), "help")
	widgets.sound = button(menu, "SES AÇIK", Rect2(s.x - 115, 10, 95, 56), "sound")
	text(menu, "İNSANLIĞIN SON KEŞİF GÖREVİ / 17.813", Rect2(22, 73, 500, 24), 12, MINT)
	text(menu, "KARANLIĞIN ÖTESİNDE\nBİR GELECEK.", Rect2(20, 102, 650, 94), 37, TEXT, true)
	text(menu, "Gemini seç. Madenleri topla. İnsanlık için bir yol aç.", Rect2(22, 194, 620, 28), 15, MUTED)
	button(menu, "SEFERE BAŞLA  →", Rect2(22, 232, 230, 56), "start", "", true)
	widgets.continue_button = button(menu, "KAYITTAN DEVAM", Rect2(266, 232, 240, 56), "continue")
	widgets.hero_ship = text(menu, "", Rect2(22, 295, s.x - 44, 28), 13, MINT)
	var width = (s.x - 64) / 3.0
	var index = 0
	for id in Catalog.SHIPS:
		var spec: ShipSpec = Catalog.SHIPS[id]
		var card = button(menu, "", Rect2(22 + index * (width + 10), 330, width, 100), "ship", id)
		var art = TextureRect.new(); art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; art.texture = spec.art
		art.position = Vector2(8, 15); art.size = Vector2(90, 55); art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; art.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(art)
		text(card, spec.role, Rect2(100, 12, width - 108, 24), 11, spec.accent)
		text(card, spec.title, Rect2(100, 38, width - 108, 30), 20, TEXT, true)
		text(card, "HIZ %d  ·  KALKAN %d  ·  SİLAH %d" % [spec.ratings[0], spec.ratings[1], spec.ratings[2]], Rect2(12, 73, width - 24, 22), 12, MUTED)
		ship_cards[id] = card
		index += 1
	text(menu, "0.4 / İLK GALAKSİ", Rect2(s.x - 190, 434, 170, 16), 10, MUTED)

func build_hud(s: Vector2) -> void:
	if phone:
		build_phone_hud(s)
		return
	var hud = screen("hud")
	logo(hud, Vector2(55, 30), 38)
	widgets.route = text(hud, "", Rect2(111, 24, 520, 28), 13, MINT)
	widgets.objective = text(hud, "", Rect2(111, 55, 580, 30), 15)
	for i in 3:
		var key = Catalog.MINERALS.keys()[i]
		widgets["cargo_" + key] = text(hud, "", Rect2(s.x * 0.46 + i * 135, 35, 130, 38), 20, Catalog.MINERALS[key].color, true)
	widgets.score = text(hud, "000000", Rect2(s.x - 285, 31, 160, 40), 22)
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
	widgets.weapon = text(hud, "", Rect2(55, s.y - 78, 340, 44), 29)
	for i in 5:
		var pip = ColorRect.new(); pip.position = Vector2(55 + i * 38, s.y - 23); pip.size = Vector2(32, 4); pip.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(pip); widgets["pip_%d" % i] = pip
	widgets.progress_label = text(hud, "", Rect2(s.x * 0.34, s.y - 73, s.x * 0.31, 25), 10, MUTED)
	widgets.progress = meter(hud, Rect2(s.x * 0.34, s.y - 35, s.x * 0.31, 3), MINT)
	widgets.missile_hud = text(hud, "", Rect2(s.x - 555, s.y - 111, 205, 88), 12, MUTED)
	widgets.repair_button = button(hud, "", Rect2(s.x - 330, s.y - 103, 130, 80), "repair_kit")
	widgets.nova_button = button(hud, "", Rect2(s.x - 185, s.y - 103, 130, 80), "nova")

func build_phone_hud(s: Vector2) -> void:
	var hud = screen("hud")
	widgets.route = text(hud, "", Rect2(18, 8, 320, 26), 15, MINT, true)
	widgets.objective = text(hud, "", Rect2(18, 35, 370, 24), 12, MUTED)
	for i in 3:
		var key = Catalog.MINERALS.keys()[i]
		widgets["cargo_" + key] = text(hud, "", Rect2(s.x - 360 + i * 92, 15, 88, 30), 18, Catalog.MINERALS[key].color, true)
	button(hud, "Ⅱ", Rect2(s.x - 74, 8, 56, 56), "pause")
	text(hud, "KALKAN", Rect2(18, 70, 70, 22), 11, MUTED)
	text(hud, "GÖVDE", Rect2(18, 96, 70, 22), 11, MUTED)
	widgets.shield_bar = meter(hud, Rect2(90, 80, 126, 5), MINT)
	widgets.hull_bar = meter(hud, Rect2(90, 106, 126, 5), TEXT)
	widgets.shield_value = text(hud, "", Rect2(226, 69, 55, 24), 13, MUTED)
	widgets.hull_value = text(hud, "", Rect2(226, 95, 55, 24), 13, MUTED)
	widgets.score = text(hud, "", Rect2(s.x - 175, 75, 150, 28), 18, MUTED)
	widgets.score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	widgets.boss_title = text(hud, "MADENCİLİK MUHAFIZI", Rect2(s.x * 0.39, 71, s.x * 0.34, 24), 11, Color("eeb482"))
	widgets.boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.boss_bar = meter(hud, Rect2(s.x * 0.39, 105, s.x * 0.34, 4), Color("eeb482"))
	widgets.weapon = text(hud, "", Rect2(18, s.y - 56, 190, 30), 20, TEXT, true)
	for i in 5:
		var pip = ColorRect.new(); pip.position = Vector2(18 + i * 29, s.y - 16); pip.size = Vector2(24, 4); pip.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(pip); widgets["pip_%d" % i] = pip
	widgets.missile_hud = text(hud, "", Rect2(220, s.y - 70, 200, 60), 12, MUTED)
	widgets.progress_label = text(hud, "", Rect2(18, s.y - 100, 360, 24), 11, MUTED)
	widgets.progress = meter(hud, Rect2(18, s.y - 72, 165, 3), MINT)
	widgets.repair_button = button(hud, "", Rect2(s.x - 224, s.y - 80, 96, 68), "repair_kit")
	widgets.nova_button = button(hud, "", Rect2(s.x - 114, s.y - 80, 96, 68), "nova")

func build_hangar(s: Vector2) -> void:
	var overlay = screen("hangar", true)
	var size = s if phone else Vector2(minf(s.x - 100, 1380), minf(s.y - 80, 760))
	var panel = box(overlay, Rect2((s - size) * 0.5, size))
	var margin = 18.0 if phone else 36.0
	var width = size.x - margin * 2
	text(panel, "●  GÜVENLİ BÖLGE / BAKIM VE DONANIM", Rect2(margin, 5 if phone else 22, width, 24), 11 if phone else 13, MINT)
	widgets.station_title = text(panel, "", Rect2(margin, 29 if phone else 54, width, 36 if phone else 55), 27 if phone else 40, TEXT, true)
	widgets.station_description = text(panel, "", Rect2(margin, 113, width, 30), 16, MUTED)
	widgets.station_description.visible = not phone
	for i in 3:
		var key = Catalog.MINERALS.keys()[i]
		widgets["hangar_" + key] = text(panel, "", Rect2(margin + i * width / 3, 66 if phone else 157, width / 3, 28), 16 if phone else 20, Catalog.MINERALS[key].color)
	var tab_y = 100.0 if phone else 209.0
	var keys = ["weapons", "support", "maintenance"]
	var names = ["SİLAHLAR", "FÜZE SİSTEMİ", "BAKIM"]
	for i in keys.size():
		hangar_tabs[keys[i]] = button(panel, names[i], Rect2(margin + i * (width + 10) / 3, tab_y, (width - 20) / 3, 56), "hangar_tab", keys[i])
		var page = Control.new(); page.position = Vector2(margin, tab_y + 66); page.size = Vector2(width, size.y - tab_y - (138 if phone else 171)); panel.add_child(page); hangar_pages[keys[i]] = page
	var titles = ["ANA SİLAH", "KALKAN MATRİSİ", "GÖVDE BAKIMI", "GÜDÜMLÜ FÜZE", "YAN SİLAH YUVASI"]
	var pages = ["weapons", "maintenance", "maintenance", "support", "weapons"]
	var columns = [0, 0, 1, 0, 1]
	var commands = ["upgrade_weapon", "upgrade_shield", "repair_hull", "upgrade_missile", "upgrade_side"]
	for i in titles.size():
		var page: Control = hangar_pages[pages[i]]
		var card_size = Vector2((width - 14) * 0.5, page.size.y)
		var card = box(page, Rect2(Vector2(columns[i] * (card_size.x + 14), 0), card_size), Color("08141dd0"))
		var inset = 10.0 if phone else 22.0
		var inner = card_size.x - inset * 2
		text(card, "0%d / %s" % [i + 1, titles[i]], Rect2(inset, 4 if phone else 13, inner, 18 if phone else 25), 10 if phone else 12, MINT)
		widgets["card_title_%d" % i] = text(card, "", Rect2(inset, 23 if phone else 48, inner, 26 if phone else 36), 21 if phone else 27, TEXT, true)
		var detail = text(card, "", Rect2(inset, 50 if phone else 98, inner, 36 if phone else 67), 14 if phone else 16, MUTED)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; widgets["card_detail_%d" % i] = detail
		widgets[commands[i]] = button(card, "", Rect2(inset, card_size.y - 126, inner, 56), commands[i])
		var secondary = Rect2(inset, card_size.y - 64, inner, 56)
		match i:
			0: widgets.switch_weapon = button(card, "", secondary, "switch_weapon")
			2: widgets.buy_kit = button(card, "", secondary, "buy_kit")
			4: widgets.switch_side = button(card, "", secondary, "switch_side")
			1: text(card, "+25 KAPASİTE / TAM DOLUM", secondary, 12, MUTED)
			3: text(card, "ANA VE YAN SİLAHTAN BAĞIMSIZ", secondary, 12, MUTED)
	var support: Control = hangar_pages.support
	var brief = box(support, Rect2((width + 14) * 0.5, 0, (width - 14) * 0.5, support.size.y), Color("10292de0"))
	text(brief, "KEŞİF GÜNLÜĞÜ / SONRAKİ ADIM", Rect2(16, 12, brief.size.x - 32, 26), 11 if phone else 13, MINT)
	widgets.brief_title = text(brief, "", Rect2(16, 49, brief.size.x - 32, 34), 22 if phone else 29, TEXT, true)
	widgets.brief_detail = text(brief, "", Rect2(16, 94, brief.size.x - 32, 100), 15 if phone else 18, MUTED)
	widgets.brief_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var footer_y = size.y - (64 if phone else 88)
	text(panel, "● KAYIT KORUNUYOR", Rect2(margin, footer_y, width - 310, 25), 11 if phone else 12, MINT)
	widgets.next_route = text(panel, "", Rect2(margin, footer_y + 26, width - 310, 28), 12 if phone else 15, MUTED)
	widgets.depart_button = button(panel, "ROTAYA DEVAM  →", Rect2(size.x - margin - 280, footer_y, 280, 56 if phone else 64), "depart", "", true)
	select_hangar_tab(hangar_tab)

func select_hangar_tab(key: String) -> void:
	if not hangar_pages.has(key):
		return
	hangar_tab = key
	for id in hangar_pages:
		hangar_pages[id].visible = id == key
		hangar_tabs[id].add_theme_color_override("font_color", MINT if id == key else MUTED)
		hangar_tabs[id].add_theme_stylebox_override("normal", style(Color("183b42") if id == key else Color("0d202bdc"), MINT if id == key else Color("8db6c039")))
		if phone: hangar_tabs[id].get_theme_stylebox("normal").set_content_margin_all(6)

func build_pause(s: Vector2) -> void:
	var overlay = screen("paused", true)
	if phone:
		var p = box(overlay, Rect2((s.x - 620) * 0.5, 12, 620, 426))
		text(p, "SİNYAL KORUNUYOR", Rect2(26, 20, 568, 26), 13, MINT)
		text(p, "UÇUŞ DURAKLATILDI.", Rect2(26, 67, 568, 60), 35, TEXT, true)
		text(p, "Gemin ve kaynakların güvende.\nHazır olduğunda yoluna devam et.", Rect2(26, 147, 568, 70), 20, MUTED)
		button(p, "UÇUŞA DÖN  →", Rect2(26, 259, 568, 64), "resume", "", true)
		button(p, "KAYDET VE MENÜYE DÖN", Rect2(26, 344, 568, 56), "menu")
		return
	var p = box(overlay, Rect2(s.x * 0.5 - 325, s.y * 0.5 - 238, 650, 476))
	text(p, "SİNYAL KORUNUYOR", Rect2(42, 30, 570, 30), 13, MINT)
	text(p, "UÇUŞ\nDURAKLATILDI.", Rect2(38, 78, 570, 120), 46, TEXT, true)
	text(p, "Gemin ve kaynakların güvende.\nHazır olduğunda yoluna devam et.", Rect2(42, 217, 570, 64), 18, MUTED)
	button(p, "UÇUŞA DÖN     →", Rect2(42, 307, 566, 58), "resume", "", true)
	button(p, "KAYDET VE MENÜYE DÖN", Rect2(42, 380, 566, 48), "menu")

func build_result(s: Vector2) -> void:
	var overlay = screen("result", true)
	if phone:
		var p = box(overlay, Rect2((s.x - 690) * 0.5, 6, 690, 438))
		widgets.result_kicker = text(p, "", Rect2(24, 15, 642, 26), 13, MINT)
		widgets.result_title = text(p, "", Rect2(24, 57, 642, 58), 39, TEXT, true)
		widgets.result_description = text(p, "", Rect2(24, 127, 642, 90), 18, MUTED)
		widgets.result_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		widgets.result_stats = text(p, "", Rect2(24, 228, 642, 36), 19, MINT)
		widgets.result_retry = button(p, "", Rect2(24, 283, 642, 64), "retry", "", true)
		button(p, "ANA MENÜYE DÖN", Rect2(24, 364, 642, 56), "menu")
		return
	var p = box(overlay, Rect2(s.x * 0.5 - 360, s.y * 0.5 - 300, 720, 600))
	widgets.result_kicker = text(p, "", Rect2(42, 35, 640, 30), 12, MINT)
	widgets.result_title = text(p, "", Rect2(38, 84, 645, 110), 48, TEXT, true)
	widgets.result_description = text(p, "", Rect2(42, 211, 636, 105), 17, MUTED); widgets.result_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.result_stats = text(p, "", Rect2(42, 329, 640, 60), 20, MINT)
	widgets.result_retry = button(p, "", Rect2(42, 423, 636, 60), "retry", "", true)
	button(p, "ANA MENÜYE DÖN", Rect2(42, 501, 636, 48), "menu")

func build_help(s: Vector2) -> void:
	var overlay = screen("help", true)
	if phone:
		var p = box(overlay, Rect2(12, 6, s.x - 24, 438))
		text(p, "PİLOT BRİFİNGİ / İLK GALAKSİ", Rect2(22, 12, p.size.x - 44, 28), 15, MINT)
		text(p, "Üç sektörü geç. Güvenli duraklarda bakım yap.\nGeçidi koruyan muhafızı etkisiz hâle getir.", Rect2(22, 51, p.size.x - 44, 60), 21, TEXT, true)
		var lines = ["01  Sol alanda sürükle. Parmağını bırakınca gemi durur.", "02  Ana ve yan silahlar otomatik ateş eder. Madenlere yaklaş.", "03  Hareket ederken diğer parmağınla NOVA veya TAMİR kullan.", "04  Hangarda sekmelerden ana silah, yan silah ve füze geliştir.", "05  Laser III/IV/V, 2/4/6 tamamlanan sektörle açılır.", "06  İri, halkalı madenleri topla. Küçük kırmızı atışlardan kaçın."]
		for i in lines.size():
			text(p, lines[i], Rect2(22, 125 + i * 33, p.size.x - 44, 30), 16, MUTED)
		button(p, "ANLAŞILDI  →", Rect2(22, 365, p.size.x - 44, 56), "close_help", "", true)
		return
	var p = box(overlay, Rect2(s.x * 0.5 - 390, s.y * 0.5 - 330, 780, 660))
	text(p, "PİLOT BRİFİNGİ", Rect2(42, 28, 650, 30), 13, MINT)
	text(p, "İLK GALAKSİN.", Rect2(38, 76, 700, 65), 46, TEXT, true)
	text(p, "Üç sektörü geç. Güvenli duraklarda bakım yap.\nGeçidi koruyan muhafızı etkisiz hâle getir.", Rect2(42, 157, 700, 65), 19, MUTED)
	var lines = ["01   WASD / OKLAR · Hareket. Telefonda sol bölgede sürükle.", "02   ANA SİLAH · Otomatik ateş. Madenlere yaklaşarak topla.", "03   N / BOŞLUK · Nova. R · Tamir kiti. ESC · Duraklat.", "04   YAN SİLAH / FÜZE · Ayrı yuvalarda, otomatik çalışır.", "05   LASER · Üçlü ışın Seviye V’te, 6 sektör sonrasında açılır."]
	for i in lines.size():
		text(p, lines[i], Rect2(42, 252 + i * 45, 700, 40), 16, TEXT)
	text(p, "İri, halkalı madenleri topla. Küçük kırmızı atışlardan kaçın.\nF11: tam ekran. F12: ekran görüntüsü. Kayıtlar bu cihazda saklanır.", Rect2(42, 491, 700, 65), 14, MUTED)
	button(p, "ANLAŞILDI     →", Rect2(42, 580, 696, 48), "close_help", "", true)

func set_phase(next: String) -> void:
	phase = next
	for key in screens:
		screens[key].visible = key == next or key == "notifications" or (key == "hud" and next in ["flight", "paused", "hangar", "result"])
	if next != "flight":
		banner_left = 0; widgets.banner.hide()

func select_ship(id: String) -> void:
	selected = id
	for key in ship_cards:
		ship_cards[key].add_theme_stylebox_override("normal", style(Color("143b3cbb") if key == id else Color("0d1c27cc"), Catalog.SHIPS[key].accent if key == id else Color("8db6c039"), 2 if key == id else 1))
	widgets.hero_ship.text = ("%s  ·  %s" if phone else "%s  /  UÇUŞA HAZIR\n%s") % [Catalog.SHIPS[id].title, Catalog.SHIPS[id].description]

func update_hud(run: RunState, world: FlightWorld) -> void:
	if run == null:
		return
	var route = Catalog.ROUTES[run.route]
	widgets.route.text = "0%d / %s" % [run.route + 1, route.title]
	widgets.objective.text = "MUHAFIZI ETKİSİZ HÂLE GETİR" if world.boss_spawned else route.objective
	for key in Catalog.MINERALS:
		widgets["cargo_" + key].text = "%s %d" % [Catalog.MINERALS[key].symbol, run.cargo[key]]
	widgets.score.text = "%06d" % run.score
	widgets.shield_bar.value = run.shield / run.max_shield() * 100
	widgets.hull_bar.value = run.hull / run.max_hull() * 100
	widgets.shield_value.text = str(ceili(run.shield)); widgets.hull_value.text = str(ceili(run.hull))
	widgets.weapon.text = "%s  %s" % [run.weapon().title, Catalog.ROMAN[run.level]]
	for i in 5: widgets["pip_%d" % i].color = MINT if i < run.level else Color("61848a3b")
	var boss = world.get_boss()
	widgets.boss_bar.visible = not boss.is_empty(); widgets.boss_title.visible = not boss.is_empty()
	var progress = clampf(run.route_time / route.duration, 0, 1)
	if not boss.is_empty():
		widgets.boss_bar.value = maxf(0, boss.hp / boss.max_hp * 100)
		progress = 1 - boss.hp / boss.max_hp
	widgets.progress.value = progress * 100
	widgets.progress_label.text = "%s   %d%%" % ["MUHAFIZ ETKİSİZLEŞTİRİLİYOR" if not boss.is_empty() else "ROTADA İLERLENİYOR", int(progress * 100)]
	widgets.repair_button.text = ("✚ TAMİR\n%d KİT" if phone else "✚ TAMİR  %d\nR") % run.kits; widgets.repair_button.disabled = run.kits == 0 or run.hull >= run.max_hull()
	widgets.nova_button.text = ("✧ NOVA\n%d HAK" if phone else "✧ NOVA  %d\nN / BOŞLUK") % run.novas; widgets.nova_button.disabled = run.novas == 0
	var side = "%s %s" % [run.side_weapon().title, Catalog.ROMAN[run.side_level]] if run.side_level > 0 else "YAN SİLAH / BOŞ"
	var missile = "GÜDÜMLÜ FÜZE %s" % Catalog.ROMAN[run.missile_level] if run.missile_level > 0 else "FÜZE YUVASI / BOŞ"
	widgets.missile_hud.text = side + "\n" + missile

func purchase_button(key: String, label: String, cost: Dictionary, allowed: bool) -> void:
	widgets[key].text = "%s\n%s" % [label, Catalog.cost_text(cost)] if not cost.is_empty() else "TAMAMLANDI"
	widgets[key].disabled = not allowed

func update_hangar(run: RunState) -> void:
	widgets.station_title.text = Catalog.ROUTES[run.route - 1].station
	widgets.station_description.text = "Motorları dinlendir. Seçimini yap.    /    TAMAMLANAN SEKTÖR: %d" % run.total_progress()
	for key in Catalog.MINERALS:
		widgets["hangar_" + key].text = "%d  %s" % [run.cargo[key], Catalog.MINERALS[key].title]
	widgets.card_title_0.text = "%s / %s" % [run.weapon().title, Catalog.ROMAN[run.level]]
	widgets.card_detail_0.text = run.weapon().description
	if phone: widgets.card_detail_0.text = "Seri enerji atışları. Geliştikçe yayılım artar." if run.weapon_id == "pulse" else "Delici ışın darbeleri. Üçlü atış Seviye V’te."
	purchase_button("upgrade_weapon", "GELİŞTİR → %s" % Catalog.ROMAN[mini(5, run.level + 1)], run.weapon_cost(), run.upgrade_lock().is_empty() and run.affordable(run.weapon_cost()))
	if not run.upgrade_lock().is_empty() and run.level < 5:
		widgets.upgrade_weapon.text = "KİLİTLİ\n" + run.upgrade_lock()
	widgets.switch_weapon.text = "%s TAK / SEVİYE I / %%50 İADE" % ("LASER" if run.weapon_id == "pulse" else "PULSE")
	widgets.card_title_1.text = "KAPASİTE %d" % int(run.max_shield())
	widgets.card_detail_1.text = "Darbeleri önce kalkan karşılar.\n5 saniye hasar almazsan yenilenir."
	if phone: widgets.card_detail_1.text = "Önce kalkan hasar alır. 5 sn darbesiz kalınca yenilenir."
	purchase_button("upgrade_shield", "GELİŞTİR", run.shield_cost(), run.shield_level < 3 and run.affordable(run.shield_cost()))
	widgets.card_title_2.text = "%d / %d GÖVDE" % [ceili(run.hull), int(run.max_hull())]
	widgets.card_detail_2.text = "Ferritle gemini onar. Uçuşta kullanmak için tamir kiti hazırla."
	if phone: widgets.card_detail_2.text = "Ferritle tam onarım. Uçuş için yanına tamir kiti al."
	purchase_button("repair_hull", "TAM ONARIM", run.repair_cost(), run.hull < run.max_hull() and run.affordable(run.repair_cost()))
	widgets.buy_kit.text = "TAMİR KİTİ / 12 FE (%d/4)" % run.kits; widgets.buy_kit.disabled = run.kits >= 4 or not run.affordable({"ferrite": 12})
	widgets.card_title_3.text = "YUVA BOŞ" if run.missile_level == 0 else "FÜZE / %s" % Catalog.ROMAN[run.missile_level]
	widgets.card_detail_3.text = "Hedefe otomatik yönelir.\nGeliştikçe takip, güç ve adet artar."
	purchase_button("upgrade_missile", "FÜZE TAK" if run.missile_level == 0 else "GELİŞTİR", run.missile_cost(), run.missile_level < 3 and run.affordable(run.missile_cost()))
	widgets.card_title_4.text = "%s / %s" % [run.side_weapon().title, Catalog.ROMAN[run.side_level] if run.side_level > 0 else "BOŞ"]
	widgets.card_detail_4.text = run.side_weapon().description
	if phone: widgets.card_detail_4.text = "Kanatlardan hızlı, açılı Pulse atışları." if run.side_id == "pulse" else "Yana açılı ışınlar. III. seviyede iki hedefi deler."
	purchase_button("upgrade_side", "SİLAHI TAK" if run.side_level == 0 else "GELİŞTİR → %s" % Catalog.ROMAN[mini(3, run.side_level + 1)], run.side_cost(), run.side_lock().is_empty() and run.affordable(run.side_cost()))
	if not run.side_lock().is_empty() and run.side_level < 3:
		widgets.upgrade_side.text = "KİLİTLİ\n" + run.side_lock()
	widgets.switch_side.text = "%s SEÇ%s" % ["SIDE LASER" if run.side_id == "pulse" else "SIDE PULSE", " / %50 İADE" if run.side_level > 0 else ""]
	widgets.next_route.text = "SONRAKİ ROTA: %s" % Catalog.ROUTES[run.route].title
	widgets.brief_title.text = Catalog.ROUTES[run.route].title
	widgets.brief_detail.text = Catalog.ROUTES[run.route].subtitle + "\n\nFüzeler hedefi izler. Yan silahlar kanatlarını korur."
	hangar_tabs.maintenance.text = "BAKIM · !" if run.hull < run.max_hull() else "BAKIM"

func show_result(won: bool, run: RunState) -> void:
	widgets.result_kicker.text = "İLK GALAKSİ TAMAMLANDI" if won else "BAĞLANTI KESİLDİ / GEMİ KAYBEDİLDİ"
	widgets.result_title.text = "BİR YOL AÇTIN." if won else "UMUT HÂLÂ VAR."
	widgets.result_description.text = "Keşif filosu geçişe hazır. İlk koridor artık güvenli. Kaynakların bir sonraki sefere aktarılır; sektör ilerlemen yeni silah kademelerini açar." if won else "Son güvenli durağa dönebilirsin. O noktadaki gemin, kaynakların ve geliştirmelerin korunur."
	widgets.result_stats.text = "PUAN %06d    MADEN %d    SÜRE %d:%02d" % [run.score, run.mined, int(run.time / 60), int(run.time) % 60]
	widgets.result_retry.text = "YENİ SEFER     →" if won else "SON GÜVENLİ KAYITTAN DÖN     →"

func toast(message: String) -> void:
	widgets.toast_text.text = message; toast_left = 3.2; widgets.toast.show()

func banner(kicker: String, title: String, subtitle: String) -> void:
	widgets.banner_kicker.text = kicker; widgets.banner_title.text = title; widgets.banner_subtitle.text = subtitle
	banner_left = 3.6; widgets.banner.show()

func _process(dt: float) -> void:
	toast_left -= dt; banner_left -= dt
	if widgets.has("toast"): widgets.toast.visible = toast_left > 0
	if widgets.has("banner"):
		widgets.banner.visible = banner_left > 0
		widgets.banner.modulate.a = clampf(banner_left, 0, 1)
