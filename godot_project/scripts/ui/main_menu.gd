extends Control
## FANSTAR Main Menu Controller

@onready var title_label: Label = $SafeArea/MainLayout/BrandBox/TitleLabel
@onready var subtitle_label: Label = $SafeArea/MainLayout/BrandBox/SubtitleLabel
@onready var new_game_btn: Button = $SafeArea/MainLayout/ButtonBox/NewGameButton
@onready var continue_btn: Button = $SafeArea/MainLayout/ButtonBox/ContinueButton
@onready var settings_btn: Button = $SafeArea/MainLayout/ButtonBox/SettingsButton
@onready var language_btn: Button = $SafeArea/MainLayout/ButtonBox/LanguageButton
@onready var status_label: Label = $SafeArea/MainLayout/StatusLabel

func _ready() -> void:
	LocalizationManager.language_changed.connect(_on_language_changed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	continue_btn.pressed.connect(_on_continue_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	language_btn.pressed.connect(_on_language_pressed)
	_refresh_ui()

func _refresh_ui() -> void:
	title_label.text = LocalizationManager.tr_key("game_title", "FANSTAR")
	subtitle_label.text = LocalizationManager.tr_key("game_subtitle")
	new_game_btn.text = LocalizationManager.tr_key("btn_new_game")
	continue_btn.text = LocalizationManager.tr_key("btn_continue")
	settings_btn.text = LocalizationManager.tr_key("btn_settings")
	language_btn.text = LocalizationManager.tr_key("btn_language")

	var has_save := SaveManager.has_save()
	continue_btn.disabled = not has_save
	var save_txt := LocalizationManager.tr_key("save_found") if has_save else LocalizationManager.tr_key("save_none")
	status_label.text = LocalizationManager.tr_key("status_phase1_ready") % save_txt

func _on_language_changed(_lang: String) -> void:
	_refresh_ui()

func _on_new_game_pressed() -> void:
	AudioManager.play_click()
	GameManager.start_new_game()
	GameManager.load_scene("res://scenes/menus/character_creator.tscn")

func _on_continue_pressed() -> void:
	AudioManager.play_click()
	if GameManager.continue_game():
		GameManager.load_scene("res://scenes/studio/starter_apartment.tscn")

func _on_settings_pressed() -> void:
	AudioManager.play_click()
	GameManager.load_scene("res://scenes/menus/settings_menu.tscn")

func _on_language_pressed() -> void:
	AudioManager.play_click()
	var next_lang := "en" if LocalizationManager.current_language == "tr" else "tr"
	LocalizationManager.load_language(next_lang)
