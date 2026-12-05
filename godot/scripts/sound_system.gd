class_name SoundSystem
extends Node

var music_enabled := true:
	set(value):
		music_enabled = value
		update_music_pause()
var effects_enabled := true:
	set(value):
		effects_enabled = value
		if not value:
			for voice in voices: voice.stop()
var enabled: bool:
	get: return music_enabled and effects_enabled
	set(value):
		music_enabled = value
		effects_enabled = value
var music_volume := 1.0:
	set(value):
		music_volume = clampf(value, 0.0, 1.0)
		for player in music_slots:
			player.volume_db = music_level_db()
		update_music_pause()
var effects_volume := 1.0:
	set(value):
		effects_volume = clampf(value, 0.0, 1.0)
		update_effects_level()

func music_level_db() -> float:
	var base_db := GAME_OVER_MUSIC_DB if track == MusicCatalog.GAME_OVER else MUSIC_DB
	return base_db + linear_to_db(maxf(music_volume, .0001)) + music_transition_db

func update_music_pause() -> void:
	var silent := paused or not music_enabled or music_volume <= 0.0
	for player in music_slots:
		player.stream_paused = silent
	if music_transition != null and music_transition.is_valid():
		if silent: music_transition.pause()
		else: music_transition.play()

func update_effects_level() -> void:
	if sfx_bus_name.is_empty():
		return
	var bus := AudioServer.get_bus_index(sfx_bus_name)
	if bus < 0:
		return
	AudioServer.set_bus_mute(bus, effects_volume <= 0.0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(effects_volume, .0001)))

var music: AudioStreamPlayer
var music_slots:Array[AudioStreamPlayer]=[]
var slot_names:Array[String]=[""]
var playing_track=""
var paused=false
const MUSIC_DB=-8.0
const GAME_OVER_MUSIC_DB := -13.8
const GAME_OVER_MUSIC_OFFSET := 4.6
const CINEMATIC_MUSIC_START_DB := -20.0
const CINEMATIC_MUSIC_FADE_SECONDS := 1.1
const BLAST_GAIN_DB := 1.5
var music_transition: Tween
var music_transition_db := 0.0:
	set(value):
		music_transition_db = value
		if music != null: music.volume_db = music_level_db()
var sfx_bus_name=""
var voices: Array[AudioStreamPlayer] = []
var sounds: Dictionary = {}
var track: String = ""
var launch_position := 0.0
var launch_finished := false
var voice_index: int = 0
var variants: Dictionary = {}
var counters: Dictionary = {}
var last_blast: int = -1000
var last_blast_priority := 0
var last_hit: int = -1000
var pools := {"blast": [], "weapon": [], "hit": [], "ui": []}
const BLAST_PRIORITY = {"rock_medium": 2, "explosion_medium": 2, "rock_large": 3, "explosion_large": 3,
	"explosion_boss": 5, "explosion_boss_rupture":4, "explosion_missile":3, "nova": 4}
const ROCK_CUES = ["rock_small", "rock_medium", "rock_large", "hit_rock", "hit_hull"]
const WEAPONS = ["pulse", "laser", "plasma", "magma", "microwave", "side_pulse", "side_laser", "side_plasma", "hybrid", "missile", "signature_return", "signature_hunter", "signature_crossfire"]
# Main signature emitters need a foreground cue independent of quiet auxiliaries.
const SIGNATURE_SOUNDS = {
	"signature_return":{"source":"side_plasma","db":-9.0},
	"signature_hunter":{"source":"hybrid","db":-12.0},
	"signature_crossfire":{"source":"pulse","db":-15.0}
}
const SHOT_PITCH = [1.0, .973, 1.026, .988, 1.014]
const SHOT_GAIN = [0.0, -.65, -.30, -.82, -.18]
var sfx_limiter: AudioEffectHardLimiter

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for i in 1:
		var player=AudioStreamPlayer.new();player.volume_db=music_level_db();player.max_polyphony=1;add_child(player);music_slots.append(player)
	music=music_slots[0]
	music.finished.connect(repeat_music)
	# Limit explosion/SFX peaks without processing the music signal.
	sfx_bus_name="Eden Vector SFX %d"%get_instance_id()
	AudioServer.add_bus();var bus=AudioServer.bus_count-1
	AudioServer.set_bus_name(bus,sfx_bus_name);AudioServer.set_bus_send(bus,"Master")
	sfx_limiter=AudioEffectHardLimiter.new();sfx_limiter.ceiling_db=-6.0;sfx_limiter.release=.12
	AudioServer.add_bus_effect(bus,sfx_limiter)
	update_effects_level()
	for i in 18:
		var voice = AudioStreamPlayer.new()
		voice.volume_db = -12.0
		voice.bus=sfx_bus_name
		add_child(voice)
		voices.append(voice)
		pools["blast" if i < 6 else "weapon" if i < 12 else "hit" if i < 15 else "ui"].append(voice)
	for key in ["pulse", "plasma", "magma", "microwave", "side_plasma", "hybrid", "radio", "laser", "side_pulse", "side_laser", "pickup", "impact", "explosion", "upgrade", "nova", "missile", "repair", "warning"]:
		sounds[key] = load("res://assets/audio/%s.wav" % key)
	sounds["colony_transport"] = load("res://assets/audio/colony_transport.ogg")
	for key in ["pulse", "explosion_small", "explosion_medium", "explosion_large", "explosion_boss"]:
		var files: Array = []
		for index in (2 if key in ["explosion_large", "explosion_boss"] else 3):
			files.append(load("res://assets/audio/%s_%d.wav" % [key, index + 1]))
		variants[key] = files
	for key in ROCK_CUES:
		variants[key] = []
		for index in range(1, 4):
			variants[key].append(load("res://assets/audio/rock_sfx/%s_%d.wav" % [key, index]))
	for cue in ["missile", "explosion_missile", "explosion_boss_rupture"]:
		variants[cue]=[]
		for index in [1,2]: variants[cue].append(load("res://assets/audio/%s_%d.wav" % ["missile_ignition192" if cue=="missile" else cue,index]))
	for cue in SIGNATURE_SOUNDS:
		var source=SIGNATURE_SOUNDS[cue].source
		if variants.has(source): variants[cue]=variants[source]
		else: sounds[cue]=sounds[source]
	set_track("menu")

# Play the complete encoded song from beginning to end, with a single music voice.
# Switching scenes stops the previous song before loading the next one.
func set_track(name:String, fade_in: bool = false, fade_delay: float = 0.0) -> void:
	if name==track:return
	if track == MusicCatalog.LAUNCH:
		launch_position = current_launch_position()
	track=name
	if music==null:return
	music.stop();music.stream=null;playing_track=""
	slot_names[0] = ""
	if music_transition != null: music_transition.kill()
	music_transition = null
	music_transition_db = CINEMATIC_MUSIC_START_DB if fade_in else 0.0
	if name.is_empty(): return
	var stream=load(MusicCatalog.path(name))
	if stream==null:return
	music.stream=stream;playing_track=name;slot_names[0]=name
	music.pitch_scale=1.0;music.volume_db=music_level_db()
	var offset := 0.0
	if name == MusicCatalog.LAUNCH: offset = minf(launch_position, maxf(0.0, music.stream.get_length() - .02))
	elif name == MusicCatalog.GAME_OVER: offset = GAME_OVER_MUSIC_OFFSET
	music.play(offset)
	if fade_in:
		fade_music_in(fade_delay)
	update_music_pause()

func fade_music_in(delay: float = 0.0) -> void:
	if music_transition != null: music_transition.kill()
	music_transition = create_tween()
	if delay > 0.0:
		music_transition.tween_interval(delay)
	music_transition.tween_property(self, "music_transition_db", 0.0, CINEMATIC_MUSIC_FADE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func play_colony_transport() -> void:
	var cue := sounds.get("colony_transport") as AudioStream
	var play_reply := cue != null and effects_enabled and effects_volume > 0.0 and not paused and not voices.is_empty()
	set_track("hangar", play_reply, cue.get_length() if play_reply else 0.0)
	if play_reply:
		effect("colony_transport")

func stop_colony_transport() -> void:
	var cue := sounds.get("colony_transport") as AudioStream
	if cue == null: return
	for voice in pools.ui:
		if voice.stream == cue:
			voice.stop()
			voice.stream = null
			if track == "hangar" and music_transition_db < 0.0:
				fade_music_in()
				update_music_pause()
			return

func repeat_music() -> void:
	if music==null or music.stream==null or playing_track.is_empty():return
	if playing_track == MusicCatalog.LAUNCH:
		launch_finished = true
		return
	if playing_track == MusicCatalog.GAME_OVER: return
	music.play();update_music_pause()

func current_launch_position() -> float:
	if track == MusicCatalog.LAUNCH and music != null and music.playing:
		# A save can occur before the audio mixer applies the resume offset.
		return maxf(launch_position, music.get_playback_position())
	return launch_position

func launch_music_state() -> Dictionary:
	return {"position":current_launch_position(), "finished":launch_finished}

func restore_launch_music(data: Dictionary = {}) -> void:
	if track == MusicCatalog.LAUNCH:
		set_track("")
	var position := float(data.get("position", 0.0))
	launch_position = maxf(0.0, position) if is_finite(position) else 0.0
	launch_finished = bool(data.get("finished", false))

func effect(name: String) -> void:
	if not effects_enabled or effects_volume <= 0.0 or paused or (not sounds.has(name) and not variants.has(name)) or voices.is_empty():
		return
	var impact = name.begins_with("hit_")
	var blast = name.begins_with("explosion") or name.begins_with("rock_") or name == "nova"
	var now = Time.get_ticks_msec()
	if impact:
		if now - last_hit < 72 or now - last_blast < 38: return
		last_hit = now
	var priority = int(BLAST_PRIORITY.get(name, 1)) if blast else 0
	if blast and now - last_blast < 65 and priority <= last_blast_priority: return
	var weapon = name in WEAPONS
	var pool: Array = pools["blast" if blast else "hit" if impact else "weapon" if weapon else "ui"]
	var voice: AudioStreamPlayer = pool[voice_index % pool.size()]
	for candidate in pool:
		if not candidate.playing:
			voice = candidate
			break
		if blast and int(candidate.get_meta("blast_priority", 0)) < int(voice.get_meta("blast_priority", 0)):
			voice = candidate
	if blast:
		if voice.playing and int(voice.get_meta("blast_priority", 0)) > priority: return
		voice.set_meta("blast_priority", priority)
		last_blast = now
		last_blast_priority = priority
	voice_index += 1
	var index = int(counters.get(name, 0))
	counters[name] = index + 1
	voice.stream = variants[name][index % variants[name].size()] if variants.has(name) else sounds[name]
	voice.pitch_scale = SHOT_PITCH[index % SHOT_PITCH.size()] if weapon else 1.0
	var db = -5.0 if name == "explosion_boss" else -7.0 if name == "nova" else -8.0 if name == "explosion_large" else -11.0 if blast else -20.0 if name in ["pickup", "side_pulse", "side_laser", "radio"] else -15.0
	if impact: db = -24.0
	elif name == "rock_small": db = -12.5
	elif name == "rock_medium": db = -9.0
	elif name == "rock_large": db = -6.5
	elif name == "missile": db = -10.5
	elif name == "explosion_missile": db = -9.0
	elif name == "explosion_boss_rupture": db = -9.5
	elif name == "colony_transport": db = -1.0
	if SIGNATURE_SOUNDS.has(name): db = SIGNATURE_SOUNDS[name].db
	if blast: db += BLAST_GAIN_DB
	voice.volume_db = db + (SHOT_GAIN[index % SHOT_GAIN.size()] if weapon else 0.0)
	voice.play()

func suspend(value:bool) -> void:
	paused=value
	update_music_pause()
	if value:
		for voice in voices:voice.stop()

func stop_all() -> void:
	enabled = false
	if music_transition != null: music_transition.kill()
	music_transition = null
	track="";playing_track=""
	for player in music_slots:
		player.stream_paused=false;player.stop();player.stream=null
	for voice in voices:
		voice.stream_paused = false; voice.stop(); voice.stream = null
	sounds.clear()
	variants.clear()

func stop_weapons() -> void:
	for voice in pools.weapon:
		voice.stop();voice.stream=null

func _exit_tree() -> void:
	stop_all()
	if not sfx_bus_name.is_empty():
		var bus=AudioServer.get_bus_index(sfx_bus_name)
		if bus>0:AudioServer.remove_bus(bus)
	sfx_limiter=null
