class_name BossAppearance
extends RefCounted

# The ten visual cultures recur with different commanders and hulls. Identity
# remains the galaxy index, so saved campaigns retain their captain and attacks.
const HUES = [.085, .53, .74, .055, .37, .0, .13, .49, .60, .80]
const FACTIONS = ["IRON COVENANT", "FROST CHOIR", "OBSIDIAN ORACLES", "EMBER BROOD", "VERDANT HUNTERS", "CRIMSON LEGION", "SOLAR SENTINELS", "TIDAL EXILES", "STARBREAKERS", "VOID REGENTS"]

static func accent(identity: int) -> Color:
	var n = clampi(identity, 0, 99)
	var variant = n / 10
	return Color.from_hsv(fposmod(HUES[n % 10] + variant * .006, 1), .38 + (variant % 3) * .035, .84 + variant * .01)
