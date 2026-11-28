class_name BossDialogue
extends RefCounted

const SOURCE := "res://data/boss_dialogue.json"
const LOCALES := ["tr", "en", "it", "de", "es", "ru"]
static var script_data: Dictionary = {}

static func arrival(galaxy: int, stage: int) -> String:
	return line(galaxy, stage, true)

static func departure(galaxy: int, stage: int) -> String:
	return line(galaxy, stage, false)

static func line(galaxy: int, stage: int, arriving: bool) -> String:
	if script_data.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
		if parsed is Dictionary: script_data = parsed
		else:
			push_error("Boss dialogue data could not be loaded")
			return ""
	var identity := clampi(galaxy, 0, Campaign.GALAXIES - 1)
	var captain: String = BossRoster.NAMES[identity]
	var profile: Dictionary = script_data.captains[captain]
	var beat := clampi(stage, 0, Campaign.STAGES - 1)
	var key := ("a" if arriving else "d") + str(beat + 1)
	var custom: Dictionary = script_data.scenes.get(captain, {})
	var localized: Array
	if custom.has(key):
		localized = custom[key]
	elif arriving and beat == 0:
		localized = profile.opening
	elif not arriving and beat == Campaign.STAGES - 1:
		localized = profile.farewell
	else:
		var voice: Dictionary = script_data.voices[profile.voice]
		# Vary the cadence of the early and middle exchanges within each personality.
		var order := beat
		if beat > 0 and beat < 7:
			var start := 1 if beat < 4 else 4
			order = start + posmod(beat - start + identity / 10 + identity % 10, 3)
		localized = voice.arrival[order - 1] if arriving else voice.departure[order]
	var language := maxi(0, LOCALES.find(Loc.locale))
	var phrase: String = localized[language]
	return phrase.format({"ship": profile.ship, "sector": profile.sector})
