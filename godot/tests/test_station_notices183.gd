extends SceneTree

const Notices = preload("res://scripts/station_notices.gd")
var passed := 0
var failed := 0

func _initialize() -> void: call_deferred("test")
func check(ok: bool, label: String) -> void:
	if ok: passed += 1
	else: failed += 1; push_error(label)

func test() -> void:
	SaveStore.directory_override = "res://tests/.tmp/station-notices183"
	var run = RunState.create()
	Notices.initialize(run)
	check(not Notices.pending(run).weapons and Notices.pending(run).operations, "Initial research is quiet and the pending Earth request is highlighted")
	Notices.acknowledge(run, "operations")
	check(not Notices.pending(run).operations, "Reading Earth missions clears the notice")
	run.cleared_stages = 1
	check(Notices.pending(run).weapons and Notices.pending(run).support, "Stage progress reveals new weapon and support research")
	Notices.acknowledge(run, "weapons")
	check(not Notices.pending(run).weapons and Notices.pending(run).support, "Reading one tab leaves the other unread")
	var before: Dictionary = Notices.pending(run).duplicate()
	run.cargo.ferrite += 10000; run.cargo.crystal += 10000
	check(Notices.pending(run) == before, "Collecting minerals does not repeatedly flash already known research")
	run.level += 1
	check(not Notices.pending(run).weapons, "Buying a known tier does not create a new notice")
	run.stage = 1; run.route = 2
	check(Notices.pending(run).exploration, "A new discovery signal highlights Explore")
	Notices.acknowledge(run, "exploration")
	check(not Notices.pending(run).exploration, "Opening Explore clears its signal notice")
	ExpeditionLog.unlock(run, "wingmate")
	check(Notices.pending(run).exploration, "A newly discovered gear highlights Explore again")
	Notices.acknowledge(run, "exploration")
	run.cleared_stages = 5
	check(Notices.pending(run).exploration, "A newly opened gear upgrade is announced")
	Notices.acknowledge(run, "exploration")
	var restored = RunState.restore(run.serialize())
	check(not Notices.pending(restored).exploration, "Read notices survive a save round trip")
	run.stage = 4
	check(Notices.pending(run).operations, "The next Earth request is announced independently")
	var ui = GameUI.new(); ui.profiles_enabled = false; root.add_child(ui)
	ui.set_phase("hangar"); ui.update_hangar(run)
	check(ui.notice_cues.operations.active, "The pending Earth request has an actual UI cue")
	check(ui.notice_cues.operations.mouse_filter == Control.MOUSE_FILTER_IGNORE, "A cue cannot intercept touch or mouse input")
	Loc.configure("en")
	ui.show_operations(run)
	check(not ui.notice_cues.operations.active, "Opening Earth missions stops its pulse")
	check(ui.widgets.ops_title.text == Loc.t(Story.CHAPTER_TITLES[CampaignStory.chapter(run)]) and ui.widgets.ops_count.text.begins_with("AID SHIPMENTS TO EARTH"), "Earth operations open with translated briefing and cargo count")
	Loc.configure("tr")
	ui.screens.operations.hide(); ui.select_hangar_tab("support")
	check(ui.notice_cues.support.active and not Notices.pending(run).support,
		"Visiting support clears its unread marker but leaves its upgrade cue")
	check(ui.widgets.hangar_schematic.ship == run.ship() and ui.widgets.station_ship.text == run.ship().title, "The pier shows the active voyage ship")
	check(ui.widgets.hangar_schematic.regions == ["missile", "magnet"], "Support highlights both fittings")
	ui.widgets.upgrade_missile.mouse_entered.emit()
	check(ui.widgets.hangar_schematic.regions == ["missile"], "Previewing a missile upgrade highlights only its launcher")
	ui.select_hangar_tab("maneuver")
	check(ui.widgets.hangar_schematic.regions == ["engine"], "Maneuver highlights the ship's engines")
	run.cargo = Catalog.inventory()
	ui.update_hangar(run)
	ui.select_hangar_tab("weapons")
	check(ui.notice_cues.maneuver.active and ui.widgets.upgrade_engine.disabled,
		"An unlocked engine tier pulses even after visiting it and without the minerals to buy it")
	ui.select_hangar_tab("support")
	ui.rebuild(); ui.update_hangar(run)
	check(ui.widgets.hangar_schematic.regions == ["missile", "magnet"] and ui.widgets.hangar_schematic.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Rebuilding restores the current tab schematic without intercepting taps")
	check(ui.notice_cues.support.active and not Notices.pending(run).support,
		"Rebuilding keeps the upgrade cue as well as the separate read state")
	run.missile_level = 3
	run.magnet_level = 5
	ui.update_hangar(run)
	check(not ui.notice_cues.support.active, "The support cue goes quiet when no tiers are left")
	ui.select_hangar_tab("modules")
	check(ui.widgets.mod_state.text == "TAKILI DEĞİL", "An empty module slot identifies its current state")
	run.weapon_mods[run.weapon_key()] = true
	ui.update_hangar(run)
	check(ui.widgets.mod_state.text == "AÇIK", "An installed active module shows OPEN separately from its action")
	run.toggle_mod()
	ui.update_hangar(run)
	check(ui.widgets.mod_state.text == "KAPALI", "A disabled module shows OFF separately from its action")
	ui.queue_free(); await process_frame
	var main = load("res://scenes/main.tscn").instantiate()
	main.cinematic_enabled = false; main.animate_transitions = false
	root.add_child(main); main.world.set_physics_process(false); main.world.set_process(false)
	main.run = RunState.create(); main.world.begin(main.run); main.ui.update_hud(main.run,main.world)
	main.run.cleared_stages = 5; main.set_phase("hangar")
	main._on_action("hangar_tab", "support")
	var saved = SaveStore.read("active")
	check(not saved.is_empty() and not Notices.pending(RunState.restore(saved.run)).support, "Reading a tab persists immediately to the active save")
	main._on_action("operations", "")
	saved = SaveStore.read("active")
	check(not Notices.pending(RunState.restore(saved.run)).operations, "Reading an Earth request persists immediately")
	main.queue_free(); await process_frame
	print("STATION NOTICES 183: %d passed, %d failed" % [passed, failed]); quit(1 if failed else 0)
