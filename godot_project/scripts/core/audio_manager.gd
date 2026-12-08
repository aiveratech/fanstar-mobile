extends Node
## FANSTAR Procedural AudioManager (Autoload Singleton)
## Generates zero-dependency UI and interaction sound effects via AudioStreamGenerator.

var _player: AudioStreamPlayer
var _gen: AudioStreamGenerator
var _playback: AudioStreamGeneratorPlayback

func _ready() -> void:
	_gen = AudioStreamGenerator.new()
	_gen.mix_rate = 22050.0
	_gen.buffer_length = 0.25
	_player = AudioStreamPlayer.new()
	_player.stream = _gen
	_player.bus = "Master"
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

func play_click() -> void:
	_push_tone(520.0, 0.055, 0.14)

func play_interact() -> void:
	_push_tone(440.0, 0.08, 0.16)
	_push_tone(660.0, 0.08, 0.14)

func play_coin() -> void:
	_push_tone(880.0, 0.07, 0.15)
	_push_tone(1174.66, 0.11, 0.14)

func play_step() -> void:
	_push_tone(115.0, 0.04, 0.08)

func _push_tone(freq: float, duration: float, amp: float) -> void:
	if _playback == null or SettingsManager.sfx_volume <= 0.02:
		return
	var rate := _gen.mix_rate
	var frames := int(rate * duration)
	var vol := amp * SettingsManager.sfx_volume * SettingsManager.master_volume
	var available := _playback.get_frames_available()
	var count := mini(frames, available)
	for i in range(count):
		var t := float(i) / rate
		var env := 1.0 - (float(i) / float(maxi(1, count)))
		var sample := sin(TAU * freq * t) * vol * env
		_playback.push_frame(Vector2(sample, sample))
