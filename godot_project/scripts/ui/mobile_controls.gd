extends CanvasLayer
class_name MobileControlsHUD
## FANSTAR mobile HUD: responsive layout, movement, camera look and interaction.

signal look_dragged(delta: Vector2)
signal jump_pressed()
signal sprint_toggled(active: bool)
signal interact_pressed()
signal menu_pressed()

@onready var joystick: VirtualJoystick = $SafeArea/Layout/BottomRow/JoystickBase
@onready var look_pad: Control = $LookDragZone
@onready var jump_btn: Button = $SafeArea/Layout/BottomRow/ActionPad/JumpButton
@onready var sprint_btn: Button = $SafeArea/Layout/BottomRow/ActionPad/SprintButton
@onready var interact_btn: Button = $SafeArea/Layout/BottomRow/InteractButton
@onready var menu_btn: Button = $SafeArea/Layout/TopRow/MenuButton
@onready var stats_label: Label = $SafeArea/Layout/TopRow/StatsLabel
@onready var prompt_label: Label = $SafeArea/Layout/PromptLabel

var _look_touch_idx: int = -1

func _ready() -> void:
	interact_btn.visible = false
	prompt_label.visible = false

	jump_btn.pressed.connect(func(): jump_pressed.emit())
	interact_btn.pressed.connect(func(): interact_pressed.emit())
	menu_btn.pressed.connect(func(): menu_pressed.emit())
	sprint_btn.button_down.connect(func(): sprint_toggled.emit(true))
	sprint_btn.button_up.connect(func(): sprint_toggled.emit(false))

	look_pad.gui_input.connect(_on_look_gui_input)
	GameManager.stats_updated.connect(_refresh_stats)
	GameManager.time_updated.connect(func(_d, _h, _m): _refresh_stats())
	_refresh_stats()

func set_active_prompt(station_prompt_key: String) -> void:
	var has_prompt := not station_prompt_key.is_empty()
	interact_btn.visible = has_prompt
	prompt_label.visible = has_prompt
	if has_prompt:
		prompt_label.text = LocalizationManager.tr_key(station_prompt_key, station_prompt_key)

func _refresh_stats() -> void:
	var p: Dictionary = GameManager.player_data
	stats_label.text = "%s · %d ₺ · %d %s · %s %d %02d:%02d" % [
		str(p.get("character_name", "Creator")),
		int(p.get("money", 500)),
		int(p.get("followers", 0)),
		LocalizationManager.tr_key("hud_followers", "Takipçi"),
		LocalizationManager.tr_key("hud_day", "Gün"),
		int(p.get("day", 1)),
		int(p.get("hour", 9)),
		int(p.get("minute", 0))
	]

func _on_look_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _look_touch_idx == -1:
			_look_touch_idx = event.index
		elif not event.pressed and event.index == _look_touch_idx:
			_look_touch_idx = -1
	elif event is InputEventScreenDrag and event.index == _look_touch_idx:
		look_dragged.emit(event.relative)
