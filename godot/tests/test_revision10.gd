extends SceneTree

var passed = 0
var failed = 0

func check(value: bool, message: String) -> void:
	if value: passed += 1; print("PASS ", message)
	else: failed += 1; push_error("FAIL " + message)

func _initialize() -> void: call_deferred("tests")

func touch(index: int, down: bool, at: Vector2, canceled: bool = false) -> void:
	var event = InputEventScreenTouch.new(); event.index = index; event.pressed = down; event.position = at; event.canceled = canceled
	root.push_input(event, true)

func tap(control: Control, index: int = 1) -> void:
	var at = control.get_global_transform_with_canvas() * (control.size * 0.5)
	touch(index, true, at); touch(index, false, at)

func tests() -> void:
	SaveStore.directory_override = "res://tests/.tmp/revision10"
	SaveStore.write("preferences", {}); SaveStore.write("profile", {})
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main)
	await process_frame; await process_frame
	main.start_run(); main.finish_story(); main.world.set_physics_process(false)
	var right = main.world.bounds() * Vector2(0.84, 0.53)
	touch(0, true, right)
	check(main.world.dragging and main.world.drag_index == 0, "Right-side native touch starts relative movement")
	var drag = InputEventScreenDrag.new(); drag.index = 0; drag.position = right + Vector2(-30, 20); root.push_input(drag, true)
	check(main.world.drag_current == drag.position, "Right-side dragging reaches the same movement controller")
	touch(2, true, right - Vector2(350, 0))
	check(main.world.drag_index == 0, "A second empty-space finger cannot steal movement")
	touch(2, false, right - Vector2(350, 0))
	var novas = main.run.novas; tap(main.ui.widgets.nova_button)
	check(main.run.novas == novas - 1 and main.world.drag_index == 0, "Nova works once while a right-side movement finger stays held")
	touch(0, false, right)
	check(not main.world.dragging, "Right-side release clears movement")
	touch(3, true, right * Vector2(0.35, 1)); touch(3, true, right, true)
	check(not main.world.dragging, "Left control still works and cancellation releases its owner")
	main.ui.toast("BİLDİRİM / UÇUŞ DEVAM EDİYOR")
	var at = main.ui.widgets.toast.get_global_rect().get_center()
	touch(4, true, at)
	check(main.world.dragging and main.phase == "flight", "Touch passes through a live notification without pausing flight")
	touch(4, false, at)
	check(not main.ui.widgets.toast is Panel and not main.ui.widgets.comms_panel is Panel, "Toast and captain messages have no opaque panel backgrounds")
	var transparent = true
	for node in main.ui.screens.notifications.find_children("*", "Control", true, false):
		transparent = transparent and node.mouse_filter == Control.MOUSE_FILTER_IGNORE
	check(transparent, "Every notification descendant passes GUI pointer input through")
	main.ui.show_comms(Campaign.boss(0), "VARKON", "Buradan geçemezsin.")
	at = main.ui.widgets.comms_line.get_global_rect().get_center(); touch(5, true, at)
	check(main.world.dragging and main.phase == "flight", "Captain dialogue cannot capture the flight finger")
	touch(5, false, at)
	var ui: GameUI = main.ui
	var stay_compact := true
	for locale in Loc.LANGUAGES:
		Loc.configure(locale)
		main.show_route_banner(true)
		var briefing: Label = ui.widgets.banner_subtitle
		stay_compact = stay_compact and ui.widgets.banner.size.y <= 106
		check(briefing.text == "Atlas · " + ExpeditionText.t("atlas_first_briefing")
			and briefing.get_theme_font_size("font_size") >= 19 and ui.banner_left >= 10.0
			and briefing.get_visible_line_count() == briefing.get_line_count(),
			locale + " Atlas briefing has time to read and fits at full size")
	Loc.configure("tr")
	main.show_route_banner(true)
	ui.show_comms(Campaign.boss(0), "VARKON", BossDialogue.arrival(0, 0))
	check(stay_compact and ui.widgets.comms_line.get_visible_line_count() == ui.widgets.comms_line.get_line_count()
		and ui.comms_left >= 6.0 and ui.widgets.comms_panel.position.y >= ui.widgets.banner.get_rect().end.y,
		"Captain dialogue has its own reading time and leaves the route briefing visible")
	ui._process(5)
	check(ui.widgets.banner.visible and ui.widgets.comms_panel.visible and not ui.widgets.toast.visible,
		"Briefing and radio still show after a short notice expires")
	var reading_left := ui.banner_left
	main.set_phase("paused")
	ui._process(20)
	main.set_phase("flight")
	ui.rebuild()
	check(ui.widgets.banner.visible and ui.banner_left == reading_left
		and ui.widgets.banner_subtitle.text.begins_with("Atlas · "),
		"Pause and viewport rebuild keep the briefing and its remaining reading time")
	ui.clear_notifications()
	main.world.mission = {"type": "rescue", "done": false}
	main.world.complete_mission()
	ui.toast("HIZLI ENKAZ · KIRMIZI HATTI BOŞALT")
	var reward: Label = ui.widgets.mission_receipt
	check(reward.visible and reward.text.contains(MissionAftermath.t("quick_thanks"))
		and reward.get_visible_line_count() == reward.get_line_count()
		and reward.position.y >= ui.widgets.toast.get_rect().end.y and ui.mission_receipt_left >= 7.0,
		"A mission thank-you and its full reward stay visible alongside an urgent warning")
	main.run.route = 0; main.run.cleared_stages = 1; main.run.cargo = {"ferrite":1000,"crystal":1000,"iridium":1000,"cobalt":1000}
	main._on_route_finished()
	main.ui.select_hangar_tab("weapons"); main.ui.toast("DONANIM GÜNCELLENDİ")
	check(reward.visible and ui.widgets.toast.visible and not reward.get_rect().intersects(ui.widgets.toast.get_rect()),
		"Entering the hangar preserves the mission receipt separately from station notices")
	tap(main.ui.widgets.upgrade_side)
	check(main.run.side_level == 1 and main.run.cargo.ferrite < 1000, "A hangar purchase still works once while a message is visible")
	var field = ParallaxField.new()
	field.follow(Vector2(1400, 700), Vector2(1600, 900), 0.1)
	check(field.focus.length() > 0 and field.focus.length() < 0.20, "Parallax follows the ship smoothly rather than teleporting")
	check(field.offset(2).length() > field.offset(1).length() * 2 and field.offset(1).length() > field.offset(0).length() * 3, "Near, middle and far layers react at clearly different depths")
	check(field.offset(2).x < 0, "Background depth moves opposite the ship's horizontal motion")
	var far_start = field.position_at(Vector2(0.7,0.5),0,Vector2(1600,900),0,0.016)
	var far_end = field.position_at(Vector2(0.7,0.5),0,Vector2(1600,900),1,0.016)
	var near_start = field.position_at(Vector2(0.7,0.5),2,Vector2(1600,900),0,0.016)
	var near_end = field.position_at(Vector2(0.7,0.5),2,Vector2(1600,900),1,0.016)
	check(near_start.distance_to(near_end) > far_start.distance_to(far_end) * 9, "Forward travel also separates near dust from distant stars")
	field.enabled = false
	check(field.offset(0) == Vector2.ZERO and field.offset(2) == Vector2.ZERO, "Depth toggle removes all ship-relative camera motion")
	check(field.dust == ParallaxField.new().dust and field.dust.size() == 24, "Ambient geometry is deterministic and bounded")
	var rng_state = main.world.rng.state; main.painter._process(0.1)
	check(main.world.rng.state == rng_state, "Background animation cannot change loot or encounter randomness")
	main.set_phase("paused"); var before = main.painter.depth.focus; main.painter._process(0.1)
	check(main.painter.depth.focus == before, "Pause freezes camera inertia")
	tap(main.ui.widgets.pause_settings)
	check(main.ui.screens.settings.visible and main.phase == "paused", "The pause menu opens the shared settings without restarting flight")
	tap(main.ui.widgets.haptics); tap(main.ui.widgets.parallax); tap(main.ui.widgets.sound)
	check(not main.haptics.enabled and not main.painter.parallax_enabled and not main.audio.enabled, "Shared settings can turn haptics, depth and sound off")
	var saved = SaveStore.read("preferences")
	check(not saved.haptics and not saved.parallax and not saved.sound and saved.language == "tr", "Preferences persist outside campaign and upgrade data")
	var active_id: String = main.run.run_id
	tap(main.ui.widgets.language_en)
	check(Loc.locale == "en" and main.ui.screens.settings.visible and main.run.run_id == active_id, "Changing language in pause keeps the same campaign and settings open")
	main.ui.rebuild()
	check(main.ui.screens.settings.visible and main.ui.widgets.haptics.text.ends_with("OFF") and main.ui.widgets.parallax.text.ends_with("OFF") and main.ui.widgets.sound.text == "SOUND EFFECTS: OFF", "Resizing preserves the translated preference state")
	tap(main.ui.widgets.settings_close)
	check(not main.ui.screens.settings.visible and main.phase == "paused", "The close button returns to pause")
	var feedback = HapticFeedback.new(); root.add_child(feedback); feedback.set_process(false)
	var pulses: Array = []; feedback.pulse.connect(func(kind,ms,amplitude): pulses.append([kind,ms,amplitude]))
	for i in 60: feedback.request("blast")
	feedback.request("damage"); feedback.request("nova"); feedback._process(0.016)
	check(pulses.size() == 1 and pulses[0][0] == "nova", "An explosion chain produces one highest-priority haptic pulse")
	check(pulses[0][1] <= 120 and pulses[0][2] <= 0.85, "Haptic pulses remain short and strength-limited")
	feedback.request("blast"); feedback._process(0.1)
	check(pulses.size() == 1, "Haptic cooldown prevents rapid repeated rumble")
	feedback.suspend(true); feedback.suspend(false); feedback._process(1)
	check(pulses.size() == 1, "Backgrounding clears queued vibration rather than replaying it on return")
	feedback.enabled = false; feedback.request("damage"); feedback._process(1)
	check(pulses.size() == 1, "Disabled vibration never reaches the device callback")
	feedback.enabled = true; feedback.request("damage"); feedback._process(1)
	check(pulses.size() == 2 and pulses[1][0] == "damage", "Damage uses its own distinct pulse")
	main.set_phase("flight"); var events: Array = []; main.world.tactile.connect(func(kind): events.append(kind))
	main.world.invulnerable = 0; main.world.hurt(5); main.world.hurt(5)
	check(events.count("damage") == 1, "Only an accepted player hit requests damage feedback")
	main.world.explosion(Vector2(600,300),20); check(not events.has("blast"), "Small routine explosions do not vibrate")
	main.world.explosion(Vector2(600,300),90); check(events.has("blast"), "A large explosion requests feedback")
	var cfg = ConfigFile.new(); cfg.load("res://export_presets.cfg")
	check(cfg.get_value("preset.1.options","permissions/vibrate",false), "Android export requests the vibration permission")
	check(FileAccess.file_exists("res://exports/.gdignore"), "Generated native builds are excluded from Godot resource imports")
	main.queue_free(); feedback.queue_free(); await process_frame
	print("REVISION 10 TESTS: %d passed, %d failed" % [passed,failed])
	quit(1 if failed else 0)
