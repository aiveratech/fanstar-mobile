extends Node
## FANSTAR SettingsManager (Autoload Singleton)
## Handles graphics presets for Android low/mid devices, audio levels, touch sensitivity, and persistence.

signal settings_applied()

const SETTINGS_PATH: String = "user://fanstar_settings.cfg"

enum GraphicsQuality {
	LOW,
	MEDIUM,
	HIGH
}

var graphics_quality: GraphicsQuality = GraphicsQuality.MEDIUM
var master_volume: float = 0.85
var music_volume: float = 0.70
var sfx_volume: float = 0.90
var touch_sensitivity: float = 1.0
var target_fps: int = 60
var vibration_enabled: bool = true

func _ready() -> void:
	load_settings()
	apply_settings()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK:
		save_settings()
		return

	graphics_quality = int(cfg.get_value("graphics", "quality", GraphicsQuality.MEDIUM)) as GraphicsQuality
	target_fps = int(cfg.get_value("graphics", "target_fps", 60))
	master_volume = float(cfg.get_value("audio", "master_volume", 0.85))
	music_volume = float(cfg.get_value("audio", "music_volume", 0.70))
	sfx_volume = float(cfg.get_value("audio", "sfx_volume", 0.90))
	touch_sensitivity = float(cfg.get_value("controls", "touch_sensitivity", 1.0))
	vibration_enabled = bool(cfg.get_value("controls", "vibration", true))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH) # keep other sections (e.g. general/language)
	cfg.set_value("graphics", "quality", int(graphics_quality))
	cfg.set_value("graphics", "target_fps", target_fps)
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("controls", "touch_sensitivity", touch_sensitivity)
	cfg.set_value("controls", "vibration", vibration_enabled)
	cfg.save(SETTINGS_PATH)

func apply_settings() -> void:
	Engine.max_fps = target_fps

	# Android mobile GPU optimization presets
	var vp := get_viewport()
	if vp:
		match graphics_quality:
			GraphicsQuality.LOW:
				vp.scaling_3d_scale = 0.75
				vp.msaa_3d = Viewport.MSAA_DISABLED
			GraphicsQuality.MEDIUM:
				vp.scaling_3d_scale = 0.90
				vp.msaa_3d = Viewport.MSAA_2X
			GraphicsQuality.HIGH:
				vp.scaling_3d_scale = 1.0
				vp.msaa_3d = Viewport.MSAA_4X

	_set_bus_volume("Master", master_volume)
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)
	settings_applied.emit()

func _set_bus_volume(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped := clampf(linear_val, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.01)
	if clamped > 0.01:
		AudioServer.set_bus_volume_db(idx, linear_to_db(clamped))