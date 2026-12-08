extends Control
## FANSTAR Settings Menu Controller

@onready var title_label: Label = $SafeArea/Panel/VBox/TitleLabel
@onready var quality_label: Label = $SafeArea/Panel/VBox/QualityRow/QualityLabel
@onready var quality_option: OptionButton = $SafeArea/Panel/VBox/QualityRow/QualityOption
@onready var master_label: Label = $SafeArea/Panel/VBox/MasterRow/MasterLabel
@onready var master_slider: HSlider = $SafeArea/Panel/VBox/MasterRow/MasterSlider
@onready var music_label: Label = $SafeArea/Panel/VBox/MusicRow/MusicLabel
@onready var music_slider: HSlider = $SafeArea/Panel/VBox/MusicRow/MusicSlider
@onready var sfx_label: Label = $SafeArea/Panel/VBox/SfxRow/SfxLabel
@onready var sfx_slider: HSlider = $SafeArea/Panel/VBox/SfxRow/SfxSlider
@onready var touch_label: Label = $SafeArea/Panel/VBox/TouchRow/TouchLabel
@onready var touch_slider: HSlider = $SafeArea/Panel/VBox/TouchRow/TouchSlider
@onready var lang_label: Label = $SafeArea/Panel/VBox/LangRow/LangLabel
@onready var lang_option: OptionButton = $SafeArea/Panel/VBox/LangRow/LangOption
@onready var save_btn: Button = $SafeArea/Panel/VBox/ActionRow/SaveButton
@onready var back_btn: Button = $SafeArea/Panel/VBox/ActionRow/BackButton

func _ready() -> void:
	LocalizationManager.language_changed.connect(_on_language_changed)
	save_btn.pressed.connect(_on_save_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	lang_option.item_selected.connect(_on_lang_selected)

	_populate_options()
	_sync_from_managers()
	_refresh_labels()

func _populate_options() -> void:
	quality_option.clear()
	quality_option.add_item(LocalizationManager.tr_key("quality_low"), 0)
	quality_option.add_item(LocalizationManager.tr_key("quality_medium"), 1)
	quality_option.add_item(LocalizationManager.tr_key("quality_high"), 2)

	lang_option.clear()
	lang_option.add_item("Türkçe", 0)
	lang_option.add_item("English", 1)

func _sync_from_managers() -> void:
	quality_option.selected = int(SettingsManager.graphics_quality)
	master_slider.value = SettingsManager.master_volume
	music_slider.value = SettingsManager.music_volume
	sfx_slider.value = SettingsManager.sfx_volume
	touch_slider.value = SettingsManager.touch_sensitivity
	lang_option.selected = 0 if LocalizationManager.current_language == "tr" else 1

func _refresh_labels() -> void:
	title_label.text = LocalizationManager.tr_key("settings_title")
	quality_label.text = LocalizationManager.tr_key("lbl_graphics_quality")
	master_label.text = LocalizationManager.tr_key("lbl_master_vol")
	music_label.text = LocalizationManager.tr_key("lbl_music_vol")
	sfx_label.text = LocalizationManager.tr_key("lbl_sfx_vol")
	touch_label.text = LocalizationManager.tr_key("lbl_touch_sens")
	lang_label.text = LocalizationManager.tr_key("lbl_language")
	save_btn.text = LocalizationManager.tr_key("btn_save_settings")
	back_btn.text = LocalizationManager.tr_key("btn_back")

func _on_language_changed(_lang: String) -> void:
	_populate_options()
	_sync_from_managers()
	_refresh_labels()

func _on_lang_selected(index: int) -> void:
	LocalizationManager.load_language("tr" if index == 0 else "en")

func _on_save_pressed() -> void:
	AudioManager.play_click()
	SettingsManager.graphics_quality = quality_option.selected as SettingsManager.GraphicsQuality
	SettingsManager.master_volume = master_slider.value
	SettingsManager.music_volume = music_slider.value
	SettingsManager.sfx_volume = sfx_slider.value
	SettingsManager.touch_sensitivity = touch_slider.value
	SettingsManager.save_settings()
	SettingsManager.apply_settings()

func _on_back_pressed() -> void:
	AudioManager.play_click()
	GameManager.load_scene("res://scenes/menus/main_menu.tscn")
