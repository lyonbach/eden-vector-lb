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

func _ready() -> void:
	normal_font = SystemFont.new(); normal_font.font_names = PackedStringArray(["Helvetica Neue", "Arial"])
	bold_font = SystemFont.new(); bold_font.font_names = PackedStringArray(["Arial", "Helvetica Neue"]); bold_font.font_weight = 800
	root = Control.new(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	var theme = Theme.new(); theme.default_font = normal_font; theme.default_font_size = 16; root.theme = theme
	build()
	get_viewport().size_changed.connect(rebuild)

func area() -> Vector2:
	return get_viewport().get_visible_rect().size

func style(bg: Color, border: Color = Color("94b8c028"), border_width: int = 1) -> StyleBoxFlat:
	var box = StyleBoxFlat.new(); box.bg_color = bg; box.border_color = border
	box.set_border_width_all(border_width); box.set_content_margin_all(12)
	return box

func text(parent: Control, value: String, rect: Rect2, size: int = 16, color: Color = TEXT, bold: bool = false) -> Label:
	var label = Label.new(); label.text = value; label.position = rect.position; label.size = rect.size; label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size); label.add_theme_color_override("font_color", color)
	label.add_theme_font_override("font", bold_font if bold else normal_font)
	parent.add_child(label); return label

func button(parent: Control, value: String, rect: Rect2, command: String, argument: String = "", primary: bool = false) -> Button:
	var b = Button.new(); b.text = value; b.position = rect.position; b.size = rect.size
	b.add_theme_font_size_override("font_size", 14); b.add_theme_font_override("font", bold_font)
	b.add_theme_color_override("font_color", Color("0a2922") if primary else TEXT)
	b.add_theme_color_override("font_hover_color", Color("082219") if primary else MINT)
	b.add_theme_color_override("font_pressed_color", Color("082219") if primary else MINT)
	b.add_theme_color_override("font_disabled_color", Color("607a85"))
	b.add_theme_stylebox_override("normal", style(MINT if primary else Color("0d202bdc"), MINT if primary else Color("8db6c039")))
	b.add_theme_stylebox_override("hover", style(Color("a3ffdf") if primary else Color("183b42"), MINT))
	b.add_theme_stylebox_override("pressed", style(Color("5cc9aa") if primary else Color("23504e"), MINT))
	b.add_theme_stylebox_override("disabled", style(Color("13242b"), Color("738a8e22")))
	b.add_theme_stylebox_override("focus", style(Color.TRANSPARENT, MINT, 2))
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
	var toast_panel = box(notifications, Rect2(s.x * 0.5 - 430, s.y - 150, 860, 48), Color("112b32f0"))
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	widgets.toast = toast_panel; widgets.toast_text = text(toast_panel, "", Rect2(12, 6, 836, 36), 15, MINT); widgets.toast_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var banner = Control.new(); banner.position = Vector2(s.x * 0.5 - 500, s.y * 0.35); banner.size = Vector2(1000, 140); banner.mouse_filter = Control.MOUSE_FILTER_IGNORE; notifications.add_child(banner); widgets.banner = banner
	widgets.banner_kicker = text(banner, "", Rect2(0, 0, 1000, 26), 13, MINT); widgets.banner_kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.banner_title = text(banner, "", Rect2(0, 28, 1000, 65), 46, TEXT, true); widgets.banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	widgets.banner_subtitle = text(banner, "", Rect2(0, 98, 1000, 28), 15, MUTED); widgets.banner_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_panel.hide(); banner.hide(); set_phase(phase)

func rebuild() -> void:
	for child in root.get_children():
		root.remove_child(child); child.queue_free()
	screens.clear(); widgets.clear(); ship_cards.clear(); build(); select_ship(selected)
	action.emit("refresh", "")

func build_menu(s: Vector2) -> void:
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
	text(menu, "V.0.3  ·  YEREL OYUN", Rect2(s.x - 300, s.y - 48, 230, 25), 11, MUTED)

func build_hud(s: Vector2) -> void:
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
	widgets.missile_hud = text(hud, "", Rect2(s.x - 555, s.y - 91, 200, 60), 12, MUTED)
	widgets.repair_button = button(hud, "", Rect2(s.x - 330, s.y - 103, 130, 80), "repair_kit")
	widgets.nova_button = button(hud, "", Rect2(s.x - 185, s.y - 103, 130, 80), "nova")

func build_hangar(s: Vector2) -> void:
	var overlay = screen("hangar", true)
	var panel = box(overlay, Rect2(s.x * 0.5 - 670, s.y * 0.5 - 335, 1340, 670))
	text(panel, "●  GÜVENLİ BÖLGE  /  BAKIM VE DONANIM", Rect2(42, 28, 1000, 28), 13, MINT)
	widgets.station_title = text(panel, "", Rect2(39, 64, 1180, 65), 43, TEXT, true)
	widgets.station_description = text(panel, "", Rect2(42, 137, 1200, 34), 16, MUTED)
	for i in 3:
		var key = Catalog.MINERALS.keys()[i]
		widgets["hangar_" + key] = text(panel, "", Rect2(42 + i * 300, 185, 300, 32), 20, Catalog.MINERALS[key].color)
	var titles = ["SİLAH SİSTEMLERİ", "KALKAN MATRİSİ", "GÖVDE BAKIMI", "GÜDÜMLÜ FÜZE"]
	for i in 4:
		var card = box(panel, Rect2(42 + i * 317, 242, 301, 280), Color("08141dd0"))
		text(card, "0%d / %s" % [i + 1, titles[i]], Rect2(17, 15, 270, 25), 10, MINT)
		widgets["card_title_%d" % i] = text(card, "", Rect2(17, 48, 270, 35), 22, TEXT, true)
		var detail = text(card, "", Rect2(17, 93, 265, 69), 13, MUTED); detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; widgets["card_detail_%d" % i] = detail
		var command = ["upgrade_weapon", "upgrade_shield", "repair_hull", "upgrade_missile"][i]
		widgets[command] = button(card, "", Rect2(17, 173, 267, 55), command)
		widgets[command].add_theme_font_size_override("font_size", 12)
		if i == 0:
			widgets.switch_weapon = button(card, "", Rect2(17, 240, 267, 28), "switch_weapon"); widgets.switch_weapon.add_theme_font_size_override("font_size", 10)
		elif i == 2:
			widgets.buy_kit = button(card, "", Rect2(17, 240, 267, 28), "buy_kit"); widgets.buy_kit.add_theme_font_size_override("font_size", 10)
		elif i == 1:
			text(card, "+25 KAPASİTE / TAM DOLUM", Rect2(17, 241, 270, 24), 10, MUTED)
		else:
			text(card, "OTOMATİK HEDEF TAKİBİ", Rect2(17, 241, 270, 24), 10, MUTED)
	text(panel, "● SEFER KAYDEDİLDİ", Rect2(42, 566, 680, 26), 12, MINT)
	widgets.next_route = text(panel, "", Rect2(42, 596, 800, 35), 14, MUTED)
	button(panel, "ROTAYA DEVAM     →", Rect2(1002, 564, 294, 65), "depart", "", true)

func build_pause(s: Vector2) -> void:
	var overlay = screen("paused", true)
	var p = box(overlay, Rect2(s.x * 0.5 - 325, s.y * 0.5 - 238, 650, 476))
	text(p, "SİNYAL KORUNUYOR", Rect2(42, 30, 570, 30), 13, MINT)
	text(p, "UÇUŞ\nDURAKLATILDI.", Rect2(38, 78, 570, 120), 46, TEXT, true)
	text(p, "Gemin ve kaynakların güvende.\nHazır olduğunda yoluna devam et.", Rect2(42, 217, 570, 64), 18, MUTED)
	button(p, "UÇUŞA DÖN     →", Rect2(42, 307, 566, 58), "resume", "", true)
	button(p, "KAYDET VE MENÜYE DÖN", Rect2(42, 380, 566, 48), "menu")

func build_result(s: Vector2) -> void:
	var overlay = screen("result", true)
	var p = box(overlay, Rect2(s.x * 0.5 - 360, s.y * 0.5 - 300, 720, 600))
	widgets.result_kicker = text(p, "", Rect2(42, 35, 640, 30), 12, MINT)
	widgets.result_title = text(p, "", Rect2(38, 84, 645, 110), 48, TEXT, true)
	widgets.result_description = text(p, "", Rect2(42, 211, 636, 105), 17, MUTED); widgets.result_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	widgets.result_stats = text(p, "", Rect2(42, 329, 640, 60), 20, MINT)
	widgets.result_retry = button(p, "", Rect2(42, 423, 636, 60), "retry", "", true)
	button(p, "ANA MENÜYE DÖN", Rect2(42, 501, 636, 48), "menu")

func build_help(s: Vector2) -> void:
	var overlay = screen("help", true)
	var p = box(overlay, Rect2(s.x * 0.5 - 390, s.y * 0.5 - 330, 780, 660))
	text(p, "PİLOT BRİFİNGİ", Rect2(42, 28, 650, 30), 13, MINT)
	text(p, "İLK GALAKSİN.", Rect2(38, 76, 700, 65), 46, TEXT, true)
	text(p, "Üç sektörü geç. Güvenli duraklarda bakım yap.\nGeçidi koruyan muhafızı etkisiz hâle getir.", Rect2(42, 157, 700, 65), 19, MUTED)
	var lines = ["01   WASD / OKLAR · Hareket. Telefonda sol bölgede sürükle.", "02   ANA SİLAH · Otomatik ateş. Madenlere yaklaşarak topla.", "03   N / BOŞLUK · Nova. R · Tamir kiti. ESC · Duraklat.", "04   FÜZE YUVASI · Hangarda takılır. Hedefi otomatik izler.", "05   LASER · Üçlü ışın Seviye V’te, 6 sektör sonrasında açılır."]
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
	widgets.hero_ship.text = "%s  /  UÇUŞA HAZIR\n%s" % [Catalog.SHIPS[id].title, Catalog.SHIPS[id].description]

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
	widgets.repair_button.text = "✚ TAMİR  %d\nR" % run.kits; widgets.repair_button.disabled = run.kits == 0 or run.hull >= run.max_hull()
	widgets.nova_button.text = "✧ NOVA  %d\nN / BOŞLUK" % run.novas; widgets.nova_button.disabled = run.novas == 0
	widgets.missile_hud.text = "GÜDÜMLÜ FÜZE\n%s / OTOMATİK" % Catalog.ROMAN[run.missile_level] if run.missile_level > 0 else "YARDIMCI YUVA\nBOŞ"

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
	purchase_button("upgrade_weapon", "GELİŞTİR → %s" % Catalog.ROMAN[mini(5, run.level + 1)], run.weapon_cost(), run.upgrade_lock().is_empty() and run.affordable(run.weapon_cost()))
	if not run.upgrade_lock().is_empty() and run.level < 5:
		widgets.upgrade_weapon.text = "KİLİTLİ\n" + run.upgrade_lock()
	widgets.switch_weapon.text = "%s TAK / SEVİYE I / %%50 İADE" % ("LASER" if run.weapon_id == "pulse" else "PULSE")
	widgets.card_title_1.text = "KAPASİTE %d" % int(run.max_shield())
	widgets.card_detail_1.text = "Darbeleri önce kalkan karşılar.\n5 saniye hasar almazsan yenilenir."
	purchase_button("upgrade_shield", "GELİŞTİR", run.shield_cost(), run.shield_level < 3 and run.affordable(run.shield_cost()))
	widgets.card_title_2.text = "%d / %d GÖVDE" % [ceili(run.hull), int(run.max_hull())]
	widgets.card_detail_2.text = "Ferritle gemini onar. Uçuşta kullanmak için tamir kiti hazırla."
	purchase_button("repair_hull", "TAM ONARIM", run.repair_cost(), run.hull < run.max_hull() and run.affordable(run.repair_cost()))
	widgets.buy_kit.text = "TAMİR KİTİ / 12 FE (%d/4)" % run.kits; widgets.buy_kit.disabled = run.kits >= 4 or not run.affordable({"ferrite": 12})
	widgets.card_title_3.text = "YUVA BOŞ" if run.missile_level == 0 else "FÜZE / %s" % Catalog.ROMAN[run.missile_level]
	widgets.card_detail_3.text = "Hedefe otomatik yönelir.\nGeliştikçe takip, güç ve adet artar."
	purchase_button("upgrade_missile", "FÜZE TAK" if run.missile_level == 0 else "GELİŞTİR", run.missile_cost(), run.missile_level < 3 and run.affordable(run.missile_cost()))
	widgets.next_route.text = "SONRAKİ ROTA: %s" % Catalog.ROUTES[run.route].title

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
