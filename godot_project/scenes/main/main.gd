extends Node
## FANSTAR Root Main Scene Controller

@onready var scene_container: Node = $SceneContainer

func _ready() -> void:
	GameManager.register_scene_container(scene_container)
	GameManager.set_state(GameManager.GameState.MENU)
	GameManager.load_scene("res://scenes/menus/main_menu.tscn")
