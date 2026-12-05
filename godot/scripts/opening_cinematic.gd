class_name OpeningCinematic
extends Control

signal finished

const MOVIE_PATH = "res://assets/cinematics/opening.ogv"
const SUBTITLES_PATH = "res://data/cinematics/opening_subtitles.json"
const MOVIES = {
	"opening": [MOVIE_PATH, SUBTITLES_PATH],
	"pod_map": ["res://assets/cinematics/pod_map.ogv", "res://data/cinematics/pod_map_subtitles.json"],
	"atlas_news": ["res://assets/cinematics/atlas_news.ogv", "res://data/cinematics/atlas_news_subtitles.json"],
	"beyond_gate": ["res://assets/cinematics/beyond_gate.ogv", "res://data/cinematics/beyond_gate_subtitles.json"],
	"orvex_signal": ["res://assets/cinematics/orvex_signal.ogv", "res://data/cinematics/orvex_signal_subtitles.json"],
	"distant_colony": ["res://assets/cinematics/distant_colony.ogv", "res://data/cinematics/distant_colony_subtitles.json"],
	"quarantine_code": ["res://assets/cinematics/quarantine_code.ogv", "res://data/cinematics/quarantine_code_subtitles.json"],
	"living_nebula": ["res://assets/cinematics/living_nebula.ogv", "res://data/cinematics/living_nebula_subtitles.json"],
	"mining_cost": ["res://assets/cinematics/mining_cost.ogv", "res://data/cinematics/mining_cost_subtitles.json"],
	"colony_lights": ["res://assets/cinematics/colony_lights.ogv", "res://data/cinematics/colony_lights_subtitles.json"],
	"earth_reply": ["res://assets/cinematics/earth_reply.ogv", "res://data/cinematics/earth_reply_subtitles.json"],
	"last_order": ["res://assets/cinematics/last_order.ogv", "res://data/cinematics/last_order_subtitles.json"],
	"nera_voice": ["res://assets/cinematics/nera_voice.ogv", "res://data/cinematics/nera_voice_subtitles.json"],
	"nera_legacy": ["res://assets/cinematics/nera_legacy.ogv", "res://data/cinematics/nera_legacy_subtitles.json"],
	"fifty_galaxies": ["res://assets/cinematics/fifty_galaxies.ogv", "res://data/cinematics/fifty_galaxies_subtitles.json"],
	"archive_first_lock": ["res://assets/cinematics/archive_first_lock.ogv", "res://data/cinematics/archive_first_lock_subtitles.json"],
	"orbit_reply": ["res://assets/cinematics/orbit_reply.ogv", "res://data/cinematics/orbit_reply_subtitles.json"],
	"before_final_jump": ["res://assets/cinematics/before_final_jump.ogv", "res://data/cinematics/before_final_jump_subtitles.json"],
	"new_home_sun": ["res://assets/cinematics/new_home_sun.ogv", "res://data/cinematics/new_home_sun_subtitles.json"],
	"first_day_dawn": ["res://assets/cinematics/first_day_dawn.ogv", "res://data/cinematics/first_day_dawn_subtitles.json"],
	"lightyears_credits": ["res://assets/cinematics/lightyears_credits.ogv", ""],
	"game_over": ["res://assets/cinematics/game_over.ogv", "res://data/cinematics/game_over_subtitles.json"],
}

var player: VideoStreamPlayer
var caption: Label
var movie_id := ""
var timings: Array = []
var lines: Array = []

func _ready() -> void:
	var background = ColorRect.new()
	background.color = Color.BLACK
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	player = VideoStreamPlayer.new()
	player.expand = true
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player)
	player.finished.connect(func(): finished.emit())

	caption = Label.new()
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_color_override("font_color", Color.WHITE)
	caption.add_theme_color_override("font_outline_color", Color.BLACK)
	caption.add_theme_constant_override("outline_size", 6)
	add_child(caption)
	hide()
	set_process(false)

func layout_captions(safe: Rect2) -> void:
	var viewport_size = get_viewport_rect().size
	var unit = minf(viewport_size.x / 16.0, viewport_size.y / 9.0)
	var frame = Vector2(16, 9) * unit
	player.position = (viewport_size - frame) * 0.5
	player.size = frame
	var visible_frame = Rect2(player.position, player.size).intersection(safe)
	var font_size = clampi(roundi(frame.y * 0.042), 18, 38)
	var side = visible_frame.size.x * 0.06
	var bottom = maxf(16.0, frame.y * 0.055)
	var height = font_size * 3.0
	caption.add_theme_font_size_override("font_size", font_size)
	caption.position = Vector2(visible_frame.position.x + side, visible_frame.end.y - bottom - height)
	caption.size = Vector2(visible_frame.size.x - side * 2.0, height)

func begin(locale: String, music: bool, effects: bool, paused: bool, music_volume := 1.0, effects_volume := 1.0, movie := "opening") -> bool:
	if is_visible():
		if movie == movie_id: return true
		stop_playback()
	var files: Array = MOVIES.get(movie, [])
	if files.is_empty(): return false
	var stream = load(files[0]) as VideoStream if ResourceLoader.exists(files[0]) else null
	if stream == null: return false
	load_subtitles(locale, files[1])
	# The one video container carries the full mix, dialogue/effects, and score.
	music = music and music_volume > 0.0
	effects = effects and effects_volume > 0.0
	if movie == "game_over":
		# The score uses the music player so it can carry into the results.
		player.audio_track = 1
		player.volume = effects_volume if effects else 0.0
	elif movie == "lightyears_credits":
		player.audio_track = 0
		player.volume = music_volume if music else 0.0
	else:
		player.audio_track = 0 if music == effects else 1 if effects else 2
		player.volume = (music_volume + effects_volume) * .5 if music and effects else music_volume if music else effects_volume if effects else 0.0
	player.stream = stream
	player.paused = paused
	player.play()
	if not player.is_playing():
		stop_playback()
		return false
	movie_id = movie
	caption.text = ""
	caption.hide()
	show()
	set_process(true)
	return true

func load_subtitles(locale: String, path := SUBTITLES_PATH) -> void:
	timings = []
	lines = []
	if path.is_empty(): return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not data is Dictionary or not data.get("timings") is Array or not data.get("languages") is Dictionary:
		return
	timings = data.timings
	var translation = data.languages.get(locale, [])
	if not translation is Array or translation.size() != timings.size():
		translation = data.languages.get("en", [])
	if translation is Array: lines = translation

func text_at(seconds: float) -> String:
	for i in mini(timings.size(), lines.size()):
		var cue: Array = timings[i]
		if seconds < float(cue[0]): break
		if seconds < float(cue[1]): return str(lines[i])
	return ""

func _process(_delta: float) -> void:
	var subtitle = text_at(player.stream_position)
	if caption.text == subtitle: return
	caption.text = subtitle
	caption.visible = not subtitle.is_empty()

func set_playback_paused(paused: bool) -> void:
	player.paused = paused

func stop_playback() -> void:
	player.stop()
	player.stream = null
	movie_id = ""
	hide()
	set_process(false)
