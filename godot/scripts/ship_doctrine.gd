class_name ShipDoctrine
extends RefCounted

const MAX_SHIELD = 50
const MAX_ENGINE = 50
const MAX_REACTOR = 250
const PROFILES = {
	"scout": {"title":"İZCİ", "shield":36, "engine":50, "reactor":220, "rays":4, "accel":5.5, "brake":8.0, "refit":5.0},
	"shield": {"title":"MUHAFIZ", "shield":50, "engine":30, "reactor":201, "rays":3, "accel":3.4, "brake":6.0, "refit":6.5},
	"assault": {"title":"TAARRUZ", "shield":30, "engine":36, "reactor":250, "rays":6, "accel":4.2, "brake":7.0, "refit":5.0}
}

static func profile(spec: ShipSpec) -> Dictionary:
	return PROFILES.get(spec.specialty, PROFILES.scout)

static func shield_tiers(spec: ShipSpec, progress: int) -> int:
	return mini(profile(spec).shield, 3 + int(maxi(0,progress) * (profile(spec).shield - 3) / 990.0))

static func engine_tiers(spec: ShipSpec, progress: int) -> int:
	return mini(profile(spec).engine, 1 + int(maxi(0,progress) * (profile(spec).engine - 1) / 990.0))

static func shield_capacity(spec: ShipSpec, research: int) -> float:
	var tier = mini(research, profile(spec).shield)
	return spec.shield * 0.45 + mini(3,tier) * 8.0 + maxi(0,tier-3) * 2.5

static func engine_multiplier(spec: ShipSpec, research: int) -> float:
	var tier = mini(research, profile(spec).engine)
	return 1.0 + sqrt(float(tier)) * 0.03 + tier * 0.0025

static func rays(state) -> int:
	var count = 1 + int(state.level >= 11) + int(state.level >= 23)
	if state.weapon_id == "hybrid": return count
	var p = profile(state.ship())
	if p.rays == 4: count += int(state.level >= 90)
	if p.rays == 6: count += int(state.level >= 60) + int(state.level >= 90) + int(state.level >= 115)
	return count
