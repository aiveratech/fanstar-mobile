extends Node
## FANSTAR GameManager (Autoload Singleton)
## Manages global game states, scene transitions, core player profile, and day/time progression.

signal state_changed(new_state: GameState)
signal scene_transition_started(scene_path: String)
signal scene_transition_completed(scene_path: String)
signal time_updated(day: int, hour: int, minute: int)
signal stats_updated()

enum GameState {
	MENU,
	CHARACTER_CREATE,
	PLAYING,
	PAUSED
}

var current_state: GameState = GameState.MENU
var current_scene_node: Node = null
var scene_container: Node = null

## Core runtime player data (synced with SaveManager)
var player_data: Dictionary = {
	"character_name": "StarCreator",
	"gender": "female",
	"money": 500,
	"followers": 0,
	"reputation": 10,
	"level": 1,
	"xp": 0,
	"energy": 100,
	"day": 1,
	"hour": 9,
	"minute": 0,
	"studio_tier": 1,
	"agency_unlocked": false
}

var _time_accumulator: float = 0.0
const SECONDS_PER_GAME_MINUTE: float = 1.5

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().set_quit_on_go_back(false)
	print("[FANSTAR] GameManager initialized (Phase 1)")

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST:
			_autosave()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android back button: save and return to menu instead of killing the app mid-session.
			if current_state == GameState.PLAYING or current_state == GameState.PAUSED:
				_autosave()
				set_state(GameState.MENU)
				load_scene("res://scenes/menus/main_menu.tscn")
			else:
				get_tree().quit()

func _autosave() -> void:
	if current_state == GameState.PLAYING or current_state == GameState.PAUSED:
		SaveManager.save_game()

func _process(delta: float) -> void:
	if current_state == GameState.PLAYING:
		_time_accumulator += delta
		if _time_accumulator >= SECONDS_PER_GAME_MINUTE:
			_time_accumulator -= SECONDS_PER_GAME_MINUTE
			advance_minutes(1)

func register_scene_container(container: Node) -> void:
	scene_container = container

func set_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	current_state = new_state
	get_tree().paused = (new_state == GameState.PAUSED)
	state_changed.emit(new_state)

func load_scene(scene_path: String) -> void:
	scene_transition_started.emit(scene_path)
	if current_scene_node and is_instance_valid(current_scene_node):
		current_scene_node.queue_free()
		current_scene_node = null

	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("[FANSTAR] Failed to load scene: " + scene_path)
		return

	var instance: Node = packed.instantiate()
	if scene_container and is_instance_valid(scene_container):
		scene_container.add_child(instance)
	else:
		get_tree().root.add_child(instance)
	current_scene_node = instance
	scene_transition_completed.emit(scene_path)

func start_new_game() -> void:
	player_data = {
		"character_name": "Yeni Üretici" if LocalizationManager.current_language == "tr" else "New Creator",
		"gender": "female",
		"money": 500,
		"followers": 0,
		"reputation": 10,
		"level": 1,
		"xp": 0,
		"energy": 100,
		"day": 1,
		"hour": 9,
		"minute": 0,
		"studio_tier": 1,
		"agency_unlocked": false
	}
	SaveManager.reset_runtime_payload(player_data)
	SaveManager.save_game()
	set_state(GameState.CHARACTER_CREATE)
	stats_updated.emit()
	print("[FANSTAR] New game started -> Ready for Phase 2 Character Creation & 3D Studio")

func continue_game() -> bool:
	var loaded: Dictionary = SaveManager.load_game()
	if loaded.is_empty():
		return false
	if loaded.has("player"):
		player_data = loaded["player"]
	set_state(GameState.PLAYING)
	stats_updated.emit()
	print("[FANSTAR] Save loaded successfully (Day %d)" % int(player_data.get("day", 1)))
	return true

func advance_minutes(amount: int) -> void:
	var m: int = int(player_data.get("minute", 0)) + amount
	var h: int = int(player_data.get("hour", 9))
	var d: int = int(player_data.get("day", 1))
	while m >= 60:
		m -= 60
		h += 1
	while h >= 24:
		h -= 24
		d += 1
	player_data["minute"] = m
	player_data["hour"] = h
	player_data["day"] = d
	time_updated.emit(d, h, m)