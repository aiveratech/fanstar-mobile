extends Node3D
## FANSTAR City Plaza Scene Controller (Phase 10)
## Walkable creator hub with 3 articulated NpcAgent characters and door return to Studio.

@onready var player: PlayerController = $Player
@onready var hud: MobileControlsHUD = $MobileControls
@onready var tablet: StarOSTablet = $StarOSTablet
@onready var notice_panel: PanelContainer = $MobileControls/NoticePanel
@onready var notice_label: Label = $MobileControls/NoticePanel/VBox/NoticeLabel
@onready var notice_close: Button = $MobileControls/NoticePanel/VBox/CloseButton

var _npcs: Dictionary = {}

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.PLAYING)
	notice_panel.visible = false
	notice_close.pressed.connect(func(): notice_panel.visible = false)

	_spawn_npcs()

	hud.joystick.direction_changed.connect(player.set_joystick_vector)
	hud.look_dragged.connect(player.apply_look_delta)
	hud.jump_pressed.connect(player.trigger_jump)
	hud.sprint_toggled.connect(player.set_mobile_sprint)
	hud.interact_pressed.connect(player.trigger_interact)
	hud.menu_pressed.connect(func(): AudioManager.play_click(); tablet.open_tab(0))

	player.nearest_interactable_changed.connect(func(st):
		hud.set_active_prompt(st.prompt_key if st else "")
	)
	player.interacted_with.connect(_on_interacted)

func _spawn_npcs() -> void:
	var defs := [
		{
			"station": "npc_cafe",
			"id": "defne",
			"name": "Defne",
			"pos": Vector3(5.2, 0.0, -4.4),
			"app": {"gender": "female", "skin_tone": "#F5D0BA", "eye_color": "#15803D", "outfit_style": "jacket", "outfit_color": "#F59E0B", "hair_style": "ponytail", "hair_color": "#4A3222", "accessory": "none"}
		},
		{
			"station": "npc_tech",
			"id": "kerem",
			"name": "Kerem",
			"pos": Vector3(5.2, 0.0, 4.4),
			"app": {"gender": "male", "skin_tone": "#C88E6E", "eye_color": "#3B2F2F", "outfit_style": "tshirt", "outfit_color": "#0284C7", "hair_style": "undercut", "hair_color": "#1C1917", "accessory": "glasses"}
		},
		{
			"station": "npc_agent",
			"id": "selin",
			"name": "Selin",
			"pos": Vector3(-5.2, 0.0, 4.4),
			"app": {"gender": "female", "skin_tone": "#E0B59A", "eye_color": "#2563EB", "outfit_style": "blazer", "outfit_color": "#E11D48", "hair_style": "long_wave", "hair_color": "#B47B44", "accessory": "none"}
		}
	]
	for d in defs:
		var npc := NpcAgent.new()
		npc.npc_id = d["id"]
		npc.display_name = d["name"]
		npc.appearance_data = d["app"]
		npc.position = d["pos"]
		add_child(npc)
		_npcs[d["station"]] = npc

func _on_interacted(station: InteractableStation) -> void:
	AudioManager.play_interact()
	if station.station_id == "door_home":
		GameManager.load_scene("res://scenes/studio/starter_apartment.tscn")
		return

	if _npcs.has(station.station_id):
		var npc: NpcAgent = _npcs[station.station_id]
		var line := npc.interact_with_player(player.global_position)
		var today := int(GameManager.player_data.get("day", 1))
		var talked: Dictionary = SaveManager.current_payload.get("npc_talked", {})
		var bonus_txt := ""
		if int(talked.get(npc.npc_id, 0)) != today:
			talked[npc.npc_id] = today
			SaveManager.current_payload["npc_talked"] = talked
			GameManager.player_data["reputation"] = int(GameManager.player_data.get("reputation", 10)) + 2
			bonus_txt = "\n(+2 İtibar)" if LocalizationManager.current_language == "tr" else "\n(+2 Reputation)"
			GameManager.stats_updated.emit()
			SaveManager.save_game()
		notice_label.text = line + bonus_txt
		notice_panel.visible = true