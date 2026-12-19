extends Node
## Local synthesized ambience and short feedback cues; no third-party audio dependencies.

var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _sounds: Dictionary = {}

func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.name = "Music"
	_music.bus = "Master"
	_music.volume_db = -20.0
	add_child(_music)
	_sfx = AudioStreamPlayer.new()
	_sfx.name = "SFX"
	_sfx.bus = "Master"
	add_child(_sfx)
	for key in ["collect", "success", "error", "travel", "jump"]:
		var path := "res://audio/%s.wav" % key
		if ResourceLoader.exists(path):
			_sounds[key] = load(path)
	var music_path := "res://audio/world_theme.wav"
	if ResourceLoader.exists(music_path):
		_music.stream = load(music_path)
		if _music.stream is AudioStreamWAV:
			(_music.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		if ProgressStore.sound_enabled:
			_music.play()

func play_sfx(key: String) -> void:
	if not ProgressStore.sound_enabled or not _sounds.has(key):
		return
	_sfx.stream = _sounds[key]
	_sfx.play()

func set_music_enabled(enabled: bool) -> void:
	if enabled:
		_music.volume_db = -20.0
		if not _music.playing and _music.stream != null:
			_music.play()
	else:
		_music.volume_db = -80.0
