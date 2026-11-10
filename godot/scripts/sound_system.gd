class_name SoundSystem
extends Node

var enabled:bool=true:
	set(value):
		enabled=value
		AudioServer.set_bus_mute(0,not value)
		for player in music_slots:player.stream_paused=paused or not value
var music: AudioStreamPlayer
var music_slots:Array[AudioStreamPlayer]=[]
var slot_names:Array[String]=[""]
var positions:Dictionary={}
var playing_track=""
var fade_elapsed=0.0
var fade_state="idle"
var fade_start=0.0
const FADE_OUT=.12
const FADE_IN=.24
var paused=false
const MUSIC_DB=-6.0
var voices: Array[AudioStreamPlayer] = []
var sounds: Dictionary = {}
var track: String = ""
var voice_index: int = 0
var variants: Dictionary = {}
var counters: Dictionary = {}
var last_blast: int = -1000
var master_limiter: AudioEffectHardLimiter

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		enabled = false
		return
	AudioServer.set_bus_mute(0,not enabled)
	for i in 1:
		var player=AudioStreamPlayer.new();player.volume_db=-80;add_child(player);music_slots.append(player)
	music=music_slots[0]
	master_limiter = AudioEffectHardLimiter.new(); master_limiter.ceiling_db = -1.0; master_limiter.release = 0.12
	AudioServer.add_bus_effect(0, master_limiter)
	for i in 18:
		var voice = AudioStreamPlayer.new()
		voice.volume_db = -12.0
		add_child(voice)
		voices.append(voice)
		voice.set_meta("group", "blast" if i < 6 else "weapon" if i < 12 else "ui")
	for key in ["pulse", "plasma", "magma", "microwave", "side_plasma", "hybrid", "radio", "laser", "side_pulse", "side_laser", "pickup", "impact", "explosion", "upgrade", "nova", "missile", "repair", "warning"]:
		sounds[key] = load("res://assets/audio/%s.wav" % key)
	for key in ["pulse", "explosion_small", "explosion_medium", "explosion_large", "explosion_boss"]:
		var files: Array = []
		for index in (2 if key in ["explosion_large", "explosion_boss"] else 3):
			files.append(load("res://assets/audio/%s_%d.wav" % [key, index + 1]))
		variants[key] = files
	set_track("digital_dojo")

# One music voice: finish fading out before replacing its stream. Fast requests
# update the destination without extending the fade or layering another song.
func set_track(name:String) -> void:
	if name==track:return
	track=name
	if music==null:return
	if playing_track==name and music.playing:
		fade_state="in";fade_elapsed=0;fade_start=db_to_linear(music.volume_db)
	elif not music.playing or paused or not enabled:
		switch_track()
	elif fade_state!="out":
		fade_state="out";fade_elapsed=0;fade_start=db_to_linear(music.volume_db)

func switch_track() -> void:
	if music.playing and not playing_track.is_empty():positions[playing_track]=music.get_playback_position()
	music.stop();music.stream=null;playing_track=""
	var stream=load(MusicCatalog.path(track))
	if stream==null:fade_state="idle";return
	stream=stream.duplicate()
	if stream is AudioStreamOggVorbis:stream.loop=true
	music.stream=stream;playing_track=track;slot_names[0]=track
	music.volume_db=-80
	music.play(fposmod(float(positions.get(track,0)),maxf(.1,stream.get_length())))
	music.stream_paused=paused or not enabled
	fade_state="in";fade_elapsed=0;fade_start=0

func _process(dt:float) -> void:
	if music==null or paused or not enabled:return
	var remaining=maxf(0,dt)
	while remaining>0 and fade_state!="idle":
		var duration=FADE_OUT if fade_state=="out" else FADE_IN
		var step=minf(remaining,maxf(0,duration-fade_elapsed))
		fade_elapsed=minf(duration,fade_elapsed+step);remaining-=step
		var fraction=smoothstep(0,1,fade_elapsed/duration)
		var level=lerpf(fade_start,0 if fade_state=="out" else db_to_linear(MUSIC_DB),fraction)
		music.volume_db=linear_to_db(maxf(.0001,level))
		if fade_elapsed>=duration:
			if fade_state=="out":switch_track()
			else:fade_state="idle"

func effect(name: String) -> void:
	if not enabled or (not sounds.has(name) and not variants.has(name)) or voices.is_empty():
		return
	var blast = name.begins_with("explosion") or name == "nova"
	if blast and not name in ["explosion_boss", "nova"]:
		if Time.get_ticks_msec() - last_blast < 45: return
		last_blast = Time.get_ticks_msec()
	var group = "blast" if blast else "weapon" if name in ["pulse", "laser", "plasma", "magma", "microwave", "side_pulse", "side_laser", "side_plasma", "hybrid", "missile"] else "ui"
	var pool = voices.filter(func(v): return v.get_meta("group") == group)
	var voice: AudioStreamPlayer = pool[voice_index % pool.size()]
	for candidate in pool:
		if not candidate.playing: voice = candidate; break
	voice_index += 1
	if variants.has(name):
		var index = int(counters.get(name, 0)); counters[name] = index + 1
		voice.stream = variants[name][index % variants[name].size()]
	else: voice.stream = sounds[name]
	voice.volume_db = -5.0 if name == "explosion_boss" else -7.0 if name == "nova" else -8.0 if name == "explosion_large" else -11.0 if blast else -20.0 if name in ["pickup", "side_pulse", "side_laser", "radio"] else -15.0
	voice.play()

func toggle() -> bool:
	if music == null:
		return false
	enabled = not enabled
	return enabled

func suspend(value:bool) -> void:
	paused=value
	for player in music_slots:player.stream_paused=paused or not enabled
	if value:
		for voice in voices:voice.stop()

func stop_all() -> void:
	enabled = false
	track="";playing_track="";fade_state="idle"
	for player in music_slots:
		player.stream_paused=false;player.stop();player.stream=null
	for voice in voices:
		voice.stream_paused = false; voice.stop(); voice.stream = null
	sounds.clear()
	variants.clear()

func _exit_tree() -> void:
	stop_all()
	if master_limiter != null:
		for index in range(AudioServer.get_bus_effect_count(0) - 1, -1, -1):
			if AudioServer.get_bus_effect(0, index) == master_limiter: AudioServer.remove_bus_effect(0, index)
		master_limiter = null
