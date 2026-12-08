extends Node3D
## FANSTAR Starter Studio Apartment Controller (Phases 4-11)
## Connects PlayerController, MobileControlsHUD, StarOSTablet, and City Plaza transition.

@onready var player: PlayerController = $Player
@onready var hud: MobileControlsHUD = $MobileControls
@onready var tablet: StarOSTablet = $StarOSTablet
@onready var notice_panel: PanelContainer = $MobileControls/NoticePanel
@onready var notice_label: Label = $MobileControls/NoticePanel/VBox/NoticeLabel
@onready var notice_close: Button = $MobileControls/NoticePanel/VBox/CloseButton

@onready var second_monitor: MeshInstance3D = $CreatorDesk/SecondMonitor
@onready var softbox_prop: MeshInstance3D = $CameraRigProp/SoftboxProp
@onready var acoustic_panel: MeshInstance3D = $AcousticPanel

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.PLAYING)
	notice_panel.visible = false
	notice_close.pressed.connect(func():
		AudioManager.play_click()
		notice_panel.visible = false
	)
	tablet.closed.connect(_sync_studio_upgrades)

	hud.joystick.direction_changed.connect(player.set_joystick_vector)
	hud.look_dragged.connect(player.apply_look_delta)
	hud.jump_pressed.connect(player.trigger_jump)
	hud.sprint_toggled.connect(player.set_mobile_sprint)
	hud.interact_pressed.connect(player.trigger_interact)
	hud.menu_pressed.connect(func():
		AudioManager.play_click()
		tablet.open_tab(0)
	)

	player.nearest_interactable_changed.connect(_on_nearest_changed)
	player.interacted_with.connect(_on_interacted)
	_sync_studio_upgrades()

func _sync_studio_upgrades() -> void:
	var studio: Dictionary = SaveManager.current_payload.get("studio", {})
	second_monitor.visible = int(studio.get("pc_level", 1)) >= 2
	softbox_prop.visible = int(studio.get("light_level", 1)) >= 2
	acoustic_panel.visible = int(studio.get("tier", 1)) >= 2
	if player and player.character_mesh:
		var energy := int(GameManager.player_data.get("energy", 100))
		player.character_mesh.set_base_expression("tired" if energy < 25 else "neutral")

func _on_nearest_changed(station: InteractableStation) -> void:
	if station == null:
		hud.set_active_prompt("")
	else:
		hud.set_active_prompt(station.prompt_key)

func _on_interacted(station: InteractableStation) -> void:
	AudioManager.play_interact()
	match station.station_id:
		"pc":
			SaveManager.current_payload["used_pc"] = true
			MissionManager.evaluate_all()
			if player and player.character_mesh:
				player.character_mesh.set_expression("focused", 2.8)
			tablet.open_tab(0)
		"camera_rig":
			if player and player.character_mesh:
				player.character_mesh.set_expression("focused", 2.8)
			tablet.open_tab(0)
		"bed":
			var prev_money := int(GameManager.player_data.get("money", 0))
			var summary := EconomyManager.process_daily_upkeep()
			AudioManager.play_coin()
			var curr_money := int(GameManager.player_data.get("money", 0))
			if player and player.character_mesh:
				player.character_mesh.set_base_expression("neutral")
				player.character_mesh.set_expression("sad" if (curr_money < prev_money and int(summary["agency_income"]) == 0) or curr_money == 0 else "happy", 3.5)
			notice_label.text = "%s\n(-%d ₺ Kira, +%d ₺ Ajans)" % [
				LocalizationManager.tr_key("msg_slept", "Dinlendin ve yeni güne geçtin!"),
				int(summary["rent"]),
				int(summary["agency_income"])
			]
			notice_panel.visible = true
		"wardrobe":
			GameManager.load_scene("res://scenes/menus/character_creator.tscn")
		"door":
			GameManager.load_scene("res://scenes/city/city_plaza.tscn")
