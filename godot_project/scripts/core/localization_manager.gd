extends Node
## FANSTAR LocalizationManager (Autoload Singleton)
## Loads Turkish (tr) and English (en) JSON translation dictionaries and notifies UI on change.

signal language_changed(lang_code: String)

const LOCALE_DIR: String = "res://data/localization/"
const SUPPORTED_LANGUAGES: PackedStringArray = ["tr", "en"]

var current_language: String = "tr"
var _translations: Dictionary = {}

func _ready() -> void:
	_load_saved_language()
	load_language(current_language)

func _load_saved_language() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://fanstar_settings.cfg") == OK:
		var saved_lang := str(cfg.get_value("general", "language", "tr"))
		if saved_lang in SUPPORTED_LANGUAGES:
			current_language = saved_lang

func load_language(lang_code: String) -> void:
	if not (lang_code in SUPPORTED_LANGUAGES):
		lang_code = "tr"
	var path: String = LOCALE_DIR + lang_code + ".json"
	if not FileAccess.file_exists(path):
		push_error("[FANSTAR] Missing localization file: " + path)
		return

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(parsed) == TYPE_DICTIONARY:
		_translations = parsed
		current_language = lang_code
		_persist_language(lang_code)
		language_changed.emit(lang_code)

func _persist_language(lang_code: String) -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://fanstar_settings.cfg")
	cfg.set_value("general", "language", lang_code)
	cfg.save("user://fanstar_settings.cfg")

func tr_key(key: String, fallback: String = "") -> String:
	if _translations.has(key):
		return str(_translations[key])
	return fallback if fallback != "" else key
