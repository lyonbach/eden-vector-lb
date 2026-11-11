extends SceneTree

var passed := 0
var failed := 0
var main

func _initialize() -> void:
	call_deferred("test")

func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; push_error("FAIL " + label)

func test() -> void:
	SaveStore.directory_override = "res://tests/.tmp/ui-polish"
	for slot in ["active", "profile", "preferences", "manual", "checkpoint"]:
		SaveStore.write(slot, {})
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.world.set_physics_process(false)
	main.world.set_process(false)
	main.animate_transitions = false
	var key_pattern = RegEx.create_from_string("(?i)\\b(WASD|ESC|SPACEBAR|F[0-9]+)\\b|N /|R tamir")
	for size in [Vector2i(1280,590), Vector2i(844,390)]:
		root.size = size
		await process_frame
		for locale in ExpeditionText.LOCALES:
			Loc.configure(locale)
			main.ui.rebuild()
			main.set_phase("menu")
			main._on_action("help", "")
			await process_frame
			var body := ""
			for n in main.ui.screens.help.find_children("*", "Label", true, false):
				body += n.text + "\n"
				check(n.get_theme_font_size("font_size") >= 17, "Readable " + locale + " guide text")
			check(key_pattern.search(body) == null, "No keyboard shortcuts in " + locale + " mobile guide")
			main._on_action("close_help", "")
			main._on_action("start", "")
			for risk in ["off", "on"]:
				main._on_action("fleet_risk", risk)
				var help: Label = main.ui.widgets.risk_detail
				check(help.text == ExpeditionText.t("ship_recovery_help" if risk == "off" else "ship_loss_help"), "Each loss policy explains its result")
				check(help.get_theme_font_size("font_size") >= 15, "Loss policy copy is readable")
			main.ui.screens.new_game.hide()
			main.run = RunState.create()
			main.gear_index = 0
			main.run.stage = 1; main.run.route = 2
			main.world.begin(main.run)
			main.set_phase("hangar")
			main._on_action("exploration", "")
			var w: Dictionary = main.ui.widgets
			var offer = ExpeditionLog.offer(main.run)
			var prize = ExpeditionBiomes.reward(offer, main.run.galaxy)
			check(w.gear_title.text == ExpeditionText.t("gear_empty_title") and not w.gear_upgrade.visible and not w.gear_equip.visible and not w.gear_next.visible, "Empty gear screen has no unavailable gear controls")
			check(not w.expedition_help.text.contains(ExpeditionText.t(prize)), "Briefing hides the undiscovered reward name")
			main._on_action("gear_shift", "1"); main._on_action("gear_upgrade", "")
			check(main.run.exploration.xenite == 0 and ExpeditionLog.available_gears(main.run).is_empty(), "Hidden gear actions cannot mutate the voyage")
			ExpeditionLog.unlock(main.run, prize)
			main.ui.show_exploration(main.run, 0)
			check(w.gear_title.text.begins_with(ExpeditionText.t(prize)) and not w.gear_title.text.contains("/12") and not w.gear_next.visible, "Only the acquired gear and current tier appear")
			check(not w.gear_upgrade.visible and w.gear_upgrade.text.is_empty(), "Unresearched upgrade leaves no preview or disabled row")
			main.run.cleared_stages = 5
			main.ui.show_exploration(main.run, 0)
			check(w.gear_upgrade.visible and w.gear_upgrade.disabled, "Unlocked upgrade appears; affordability still applies")
			main.run.exploration.xenite = 2
			for mineral in main.run.cargo: main.run.cargo[mineral] = 1000
			main.ui.show_exploration(main.run, 0)
			check(w.gear_upgrade.visible and not w.gear_upgrade.disabled, "Available research becomes purchasable once funded")
			main._on_action("gear_upgrade", "")
			check(ExpeditionLog.gear_tier(main.run, prize) == 2 and not w.gear_upgrade.visible and w.gear_upgrade.text.is_empty(), "Buying an upgrade hides the next unavailable tier again")
			var second = "prism" if prize != "prism" else "ion"
			ExpeditionLog.unlock(main.run, second)
			main._on_action("gear_shift", "1")
			check(w.gear_next.visible and w.gear_title.text.begins_with(ExpeditionText.t(second)), "Browsing skips undiscovered gear")
			main._on_action("gear_equip", "")
			check(main.run.exploration.active_gear == second, "Selected visible gear equips correctly")
	Loc.configure("en")
	main.ui.rebuild()
	main.run = RunState.create()
	main.world.begin(main.run)
	main.set_phase("flight")
	main.animate_transitions = true
	main._on_route_finished()
	main._on_route_finished()
	check(main.transition_busy and main.ui.transition_cover.visible and main.phase == "flight" and not main.world.active and main.run.route == 0, "Fade starts before route reward and blocks flight input")
	main._on_action("menu", "")
	check(main.phase == "flight", "Repeated inputs do not interrupt the fade")
	root.size = Vector2i(1180, 540)
	await create_timer(.50).timeout
	check(main.phase == "hangar" and main.run.route == 1 and main.run.cleared_routes == 1 and not main.ui.transition_cover.visible, "Route completes exactly once, even when resized midfade")
	main.story_kind = "expedition_result"
	main.story_payload = {"title":"RESULT", "text":"Complete", "image":4}
	main.story_target = "hangar"
	main.set_phase("story")
	main.finish_story()
	check(main.transition_busy and main.phase == "story", "Mission result fades out before hangar")
	await create_timer(.50).timeout
	check(main.phase == "hangar" and not main.transition_busy, "Mission result returns control to hangar")
	main.queue_free()
	await process_frame
	print("UI POLISH TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
