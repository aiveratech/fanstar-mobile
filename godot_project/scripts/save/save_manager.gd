extends Node
## FANSTAR SaveManager (Autoload Singleton)
## Versioned JSON local persistence with backup recovery and future cloud-sync adapter hook.

signal save_completed(success: bool)
signal load_completed(success: bool)

const SAVE_VERSION: int = 1
const SAVE_PATH: String = "user://fanstar_save.json"
const BACKUP_PATH: String = "user://fanstar_save.bak"

var current_payload: Dictionary = {}

func _ready() -> void:
	reset_runtime_payload({})

func reset_runtime_payload(player_dict: Dictionary) -> void:
	current_payload = {
		"save_version": SAVE_VERSION,
		"timestamp": Time.get_unix_time_from_system(),
		"player": player_dict,
		"character_appearance": {
			"gender": "female",
			"skin_tone": "#E0B59A",
			"hair_style": "short_modern",
			"hair_color": "#1E1B18",
			"eye_color": "#3B2F2F",
			"outfit": "hoodie_dark",
			"shoes": "sneakers_white",
			"accessory": "none"
		},
		"inventory": [],
		"posts": [],
		"economy_ledger": [],
		"trending_topic": "gaming",
		"used_pc": false,
		"studio": {
			"tier": 1,
			"pc_level": 1,
			"camera_level": 1,
			"mic_level": 1,
			"light_level": 1
		},
		"agency": {
			"founded": false,
			"name": "",
			"employees": [],
			"brand_deals": []
		},
		"missions": {
			"completed_ids": ["m1", "m2"],
			"active_id": "m3"
		}
	}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)

func save_game() -> bool:
	current_payload["save_version"] = SAVE_VERSION
	current_payload["timestamp"] = Time.get_unix_time_from_system()
	current_payload["player"] = GameManager.player_data.duplicate(true)

	# Keep previous valid save as backup before overwriting
	if FileAccess.file_exists(SAVE_PATH):
		var old_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if old_file:
			var old_text := old_file.get_as_text()
			old_file.close()
			if _validate_save_json(old_text):
				var bak := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
				if bak:
					bak.store_string(old_text)
					bak.close()

	var json_str := JSON.stringify(current_payload, "\t")
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		save_completed.emit(false)
		return false
	file.store_string(json_str)
	file.close()
	save_completed.emit(true)
	return true

func load_game() -> Dictionary:
	var data := _try_read_save(SAVE_PATH)
	if data.is_empty() and FileAccess.file_exists(BACKUP_PATH):
		push_warning("[FANSTAR] Primary save corrupted; restoring from backup.")
		data = _try_read_save(BACKUP_PATH)

	if data.is_empty():
		load_completed.emit(false)
		return {}

	current_payload = _migrate_if_needed(data)
	load_completed.emit(true)
	return current_payload

func _try_read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var raw := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	if not parsed.has("save_version") or not parsed.has("player"):
		return {}
	return parsed

func _validate_save_json(raw: String) -> bool:
	var parsed = JSON.parse_string(raw)
	return typeof(parsed) == TYPE_DICTIONARY and parsed.has("save_version") and parsed.has("player")

func _migrate_if_needed(data: Dictionary) -> Dictionary:
	var ver: int = int(data.get("save_version", 1))
	if ver < SAVE_VERSION:
		data["save_version"] = SAVE_VERSION
	return data
