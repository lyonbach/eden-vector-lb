class_name StationNotices
extends RefCounted

const TABS = ["weapons", "speed", "maneuver", "modules", "support", "maintenance", "refit"]
const GEAR_PROGRESS = [0, 5, 20, 50, 100, 180, 280, 400, 540, 680, 820, 950]

static func reached(progress: int, gates: Array) -> int:
	var count := 0
	for gate in gates:
		if progress >= int(gate): count += 1
	return count

static func stamps(run) -> Dictionary:
	var progress: int = run.total_progress()
	var ship = run.ship()
	var side_caps: Array = []
	for key in Catalog.SIDE_WEAPONS:
		side_caps.append(reached(progress, Array(Catalog.SIDE_WEAPONS[key].milestones)))
	var core_cap = 0 if ship.generation == 0 else 1 + int(progress >= ship.generation * 10 + 3) + int(progress >= ship.generation * 10 + 7)
	var gear_stamps: Array[String] = []
	for id in ExpeditionLog.available_gears(run):
		gear_stamps.append(str(id) + ":" + str(reached(progress, GEAR_PROGRESS)))
	if ExpeditionLog.needs_choice(run): gear_stamps.append("signal:" + ExpeditionLog.event_key(run))
	var scope: String = run.ship_id + ":"
	return {
		"weapons": scope + str(Armory.unlocked_tier(progress)) + ":" + str(side_caps),
		"speed": scope + str(Armory.unlocked_tier(progress, true)),
		"maneuver": scope + str(ShipDoctrine.engine_tiers(ship, progress)),
		"modules": scope + str(core_cap) + ":" + str(int(progress >= 3)),
		"support": str(reached(progress, [0, 2, 5])) + ":" + str(reached(progress, [0, 1, 3, 5, 8])),
		"maintenance": scope + str(ShipDoctrine.shield_tiers(ship, progress)),
		"refit": scope + str(run.reactor_limit()) + ":" + str(run.refit_limit()),
		"exploration": ";".join(gear_stamps),
		"operations": "" if run.aid_sent() else "aid:" + ExpeditionLog.contract_key(run),
	}

static func initialize(run) -> void:
	if run.story_state.get("station_notices") is Dictionary: return
	var seen: Dictionary = stamps(run)
	# Existing research is the baseline. Actual pending requests remain unread.
	seen.exploration = ""; seen.operations = ""
	run.story_state.station_notices = {"version": 1, "seen": seen}

static func pending(run) -> Dictionary:
	initialize(run)
	var current: Dictionary = stamps(run)
	var seen: Dictionary = run.story_state.station_notices.get("seen", {})
	var result := {}
	for key in current:
		result[key] = not str(current[key]).is_empty() and current[key] != seen.get(key, "")
	return result

static func available_upgrades(run) -> Dictionary:
	return {
		"weapons": run.upgrade_lock().is_empty() or run.side_lock().is_empty(),
		"speed": run.speed_lock().is_empty(),
		"maneuver": run.engine_lock().is_empty(),
		"modules": run.signature_lock().is_empty() or (run.total_progress() >= 3 and not bool(run.weapon_mods.get(run.weapon_key(), false))),
		"support": run.missile_lock().is_empty() or run.magnet_lock().is_empty(),
		"maintenance": run.shield_lock().is_empty(),
		"refit": run.reactor_level < run.reactor_limit() or run.hull_refit < run.refit_limit(),
		"exploration": ExpeditionLog.available_gears(run).any(func(id): return ExpeditionLog.gear_lock(run, id).is_empty()),
	}

static func acknowledge(run, key: String) -> void:
	initialize(run)
	var current: Dictionary = stamps(run)
	if not current.has(key): return
	run.story_state.station_notices.seen[key] = current[key]
