extends SceneTree

var passed: int = 0
var failed: int = 0

func check(value: bool, label: String) -> void:
	if value: passed += 1
	else: failed += 1; push_error("FAIL " + label)

func _initialize() -> void:
	call_deferred("tests")

func tap(control: Control) -> void:
	var at = control.get_global_transform_with_canvas() * (control.size * 0.5)
	for down in [true, false]:
		var event = InputEventScreenTouch.new()
		event.index = 0; event.pressed = down; event.position = at
		root.push_input(event, true)

func tests() -> void:
	SaveStore.directory_override = "/tmp/galaxy-miner-signature-return-tests"
	for slot in ["profile", "preferences", "active", "manual", "checkpoint"]: SaveStore.write(slot, {})
	var reproduction = RunState.create("relic_001")
	reproduction.equip_ship("kestrel"); reproduction.equip_ship("relic_001")
	check(reproduction.weapon_id == "hybrid", "Returning from a starter hull must automatically equip the reward hull's own signature")
	if OS.get_cmdline_user_args().has("--reproduce-only"):
		print("SIGNATURE REPRODUCTION: %d passed, %d failed" % [passed, failed]); quit(1 if failed else 0); return
	var world = FlightWorld.new(); root.add_child(world)
	for galaxy in 100:
		var id = Campaign.reward_id(galaxy)
		var other = Campaign.reward_id((galaxy+1)%100)
		var state = RunState.create(id)
		state.level = 7; state.speed_level = 4; state.spent.ferrite = 83
		state.signature_bank[id] = 2; state.weapon_mods[state.weapon_key()] = true
		state.mods_enabled[state.weapon_key()] = false
		var signature_title = state.weapon().title
		state.equip_ship(["kestrel", "aegis", "ravager"][galaxy%3])
		check(state.weapon_id == "pulse" and not state.available_weapons().has("hybrid"), "Starter hull cannot borrow another hull's special core: " + id)
		# Older schema-7 saves already contain these per-hull investments.
		state = RunState.restore(state.serialize())
		var cargo = state.cargo.duplicate()
		state.equip_ship(id)
		check(state.weapon_id == "hybrid" and state.weapon().title == signature_title and state.level == 7 and state.speed_level == 4 and state.spent.ferrite == 83 and state.signature_tier() == 2 and state.weapon_mods.get(state.weapon_key(),false) and not state.mod_active() and state.cargo == cargo, "Returning after reload restores the own core and paid upgrades: " + id)
		state.equip_ship(other); state.level = 11; state.speed_level = 9; state.signature_bank[other] = 3
		state.equip_ship(id)
		check(state.weapon_id == "hybrid" and state.level == 7 and state.speed_level == 4 and state.signature_tier() == 2, "Another reward hull cannot overwrite the original core: " + id)
		state.switch_weapon()
		check(state.weapon_id == "pulse", "Ordinary weapons remain optional on reward hulls: " + id)
		for cycle in 5: state.switch_weapon()
		state = RunState.restore(state.serialize())
		world.begin(state); world.shots.clear(); world.fire_weapon()
		var identity = SignatureArsenal.profile(galaxy+1)
		check(state.weapon_id == "hybrid" and state.level == 7 and state.speed_level == 4 and not world.shots.is_empty() and world.shots[0].source == "signature" and world.shots[0].form == identity.form and world.shots[0].trait == identity.trait, "Recovered core actually fires its own emitter and effect: " + id)
	world.queue_free()
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main)
	await process_frame; await process_frame
	main.profile.ships = ["kestrel", "aegis", "ravager", "relic_001", "relic_002"]
	main.selected_ship = "relic_001"; main.start_run(); main.finish_story()
	main.run.level = 9; main.run.speed_level = 6; main.run.spent.crystal = 52; main.run.signature_bank.relic_001 = 2
	main.world.invulnerable = 0; main.world.hurt(100000)
	check(main.phase == "defeat", "A real lethal hit opens replacement selection")
	tap(main.ui.widgets.loss_ship)
	for step in 3: tap(main.ui.widgets.fleet_previous)
	tap(main.ui.widgets.fleet_select); tap(main.ui.widgets.replacement)
	check(main.run.ship_id == "kestrel" and main.run.weapon_id == "pulse" and main.run.credits == 2, "Touch replacement can temporarily use a starter hull")
	main.world.invulnerable = 0; main.world.hurt(100000)
	check(main.load_game() and main.phase == "defeat", "The loss screen survives a saved-session reload")
	tap(main.ui.widgets.loss_ship)
	for step in 3: tap(main.ui.widgets.fleet_next)
	tap(main.ui.widgets.fleet_select); tap(main.ui.widgets.replacement)
	check(main.phase == "flight" and main.run.ship_id == "relic_001" and main.run.weapon_id == "hybrid" and main.run.level == 9 and main.run.speed_level == 6 and main.run.signature_tier() == 2 and main.run.spent.crystal == 52 and main.run.credits == 1, "Touch return to the unlocked reward hull restores its special core and upgrades")
	var identity = SignatureArsenal.profile(main.run.ship().generation)
	var equipment_label: Label
	if main.ui.phone:
		main.ui.update_hangar(main.run)
		equipment_label = main.ui.widgets.card_title_0
	else:
		equipment_label = main.ui.widgets.weapon
	check(equipment_label.text.contains(SignatureArsenal.FORMS[identity.form]) and equipment_label.text.contains(SignatureArsenal.TRAITS[identity.trait]),
		"The phone hangar or desktop HUD names the restored signature's emitter and effect")
	main.save_game()
	check(main.load_game() and main.run.weapon_id == "hybrid" and main.run.level == 9 and main.run.signature_tier() == 2, "A resumed session retains the restored special weapon")
	main.run.hull = 0; main.run.weapon_id = "laser"; main.run.load_weapon()
	check(main.run.buy_replacement("relic_001", main.profile.ships) and main.run.weapon_id == "hybrid" and main.run.level == 9 and main.run.credits == 0, "Even same-hull replacement remounts its own signature instead of carrying a generic weapon")
	main.run.hull = 0; main.run.credits = 1
	var before = main.run.serialize()
	check(not main.run.buy_replacement("relic_099",main.profile.ships) and main.run.serialize() == before, "Unavailable hulls still cannot be bought or grant special cores")
	main.queue_free(); await process_frame
	print("SIGNATURE RETURN TESTS: %d passed, %d failed" % [passed, failed])
	quit(1 if failed else 0)
