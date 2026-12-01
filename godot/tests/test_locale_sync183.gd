extends SceneTree

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("test")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; push_error(label)

func test() -> void:
	SaveStore.directory_override = "res://tests/.tmp/locale-sync183"
	var headings = ["ANA SİLAH", "KALKAN MATRİSİ", "GÖVDE BAKIMI", "GÜDÜMLÜ FÜZE", "YAN SİLAH YUVASI", "MADEN MAGNETİ", "REAKTÖR KALİBRASYONU", "GÖVDE REFİTİ", "ATIŞ TEMPOSU", "SİLAH KILAVUZU"]
	var ui = GameUI.new(); ui.profiles_enabled = false; root.add_child(ui)
	var run = RunState.create(); run.stage = 9; run.route = 3
	var world = FlightWorld.new(); root.add_child(world); world.begin(run)
	world.set_physics_process(false); world.set_process(false)
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		ui.set_phase("menu")
		ui.rebuild()
		ui.localize_visible()
		await process_frame
		check(ui.widgets.menu_headline.text == ExpeditionText.t("menu_mission") and ui.widgets.menu_headline.get_visible_line_count() == 2, locale + " fits both lines of the Atlas menu headline")
		for i in headings.size():
			var source = "%02d / %s" % [i + 1, headings[i]]
			check(Loc.t(source) == "%02d / %s" % [i + 1, Loc.t(headings[i])], locale + " translates numbered hangar heading " + source)
		for stage in Campaign.STAGE_NAMES:
			var objective = "BOSS’U ETKİSİZ HÂLE GETİR"
			check(Loc.t(stage + " · " + objective) == Loc.t(stage) + " · " + Loc.t(objective), locale + " translates both fields of boss objective " + stage)
		check(Loc.t("12 " + headings[3]) == "12 " + Loc.t(headings[3]), locale + " preserves amount prefixes")
		var position = "GALAKSİ %03d / 100 · STAGE %02d / 10"
		var stop = " · BAKIM %d/3 · SEFER KAYDI MANUEL"
		check(Loc.t((position + stop) % [5,5,2]) == (Loc.t(position) + Loc.t(stop)) % [5,5,2], locale + " translates the complete station position")
		for prefix in ["120 güç / 100 hız, son galaksiye dek.\nToplu ücret: ", "MODÜLÜ TAK · "]:
			check(Loc.t(prefix + "20 FE + 10 KR") == Loc.t(prefix) + "20 FE + 10 KR", locale + " translates dynamic compound prefix " + prefix)
		ui.set_phase("flight"); ui.update_hud(run, world); ui.localize_visible()
		check(ui.widgets.objective.text == Loc.t("HESAPLAŞMA") + " · " + Loc.t("BOSS’U ETKİSİZ HÂLE GETİR"), locale + " boss HUD follows selected language")
		ui.set_phase("hangar"); ui.update_hangar(run)
		ui.select_hangar_tab("weapons")
		check(ui.widgets.switch_weapon.text == ExpeditionText.t("change_weapon") and ui.widgets.switch_side.text == ExpeditionText.t("change_weapon"), locale + " names both weapon-switch controls explicitly")
		for key in ui.hangar_pages:
			ui.select_hangar_tab(key); ui.localize_visible()
			for node in ui.hangar_pages[key].find_children("*", "Label", true, false):
				if not node.is_visible_in_tree() or not node.has_meta("localized_source"): continue
				check(node.text == Loc.t(str(node.get_meta("localized_source"))), locale + " hangar field follows selected language")
	# The same visible nodes must also survive language changes without a rebuild.
	ui.set_phase("flight")
	for locale in ["en", "de", "tr", "ru", "en"]:
		Loc.configure(locale); ui.localize_visible()
		check(ui.widgets.objective.text == Loc.t("HESAPLAŞMA") + " · " + Loc.t("BOSS’U ETKİSİZ HÂLE GETİR"), "Visible HUD refreshes when changing to " + locale)
	ui.queue_free(); world.queue_free(); await process_frame
	print("LOCALE SYNC 183: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
