extends Control
## FANSTAR Character Creator Controller (Phase 3 - Commercial Studio Polish)
## Appearance presets, smooth touch/mouse rotation & zoom, and live expression preview.

@onready var name_input: LineEdit = $SafeArea/HBox/FormPanel/Scroll/VBox/NameInput
@onready var gender_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/GenderOption
@onready var hair_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/HairOption
@onready var outfit_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/OutfitOption
@onready var accessory_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/AccessoryOption
@onready var skin_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/SkinToneOption
@onready var hair_color_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/HairColorOption
@onready var eye_color_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/EyeColorOption
@onready var expression_opt: OptionButton = $SafeArea/HBox/FormPanel/Scroll/VBox/ExpressionOption
@onready var confirm_btn: Button = $SafeArea/HBox/FormPanel/Scroll/VBox/ConfirmButton
@onready var back_btn: Button = $SafeArea/HBox/FormPanel/Scroll/VBox/BackButton
@onready var preview_container: SubViewportContainer = $SafeArea/HBox/PreviewViewportContainer
@onready var preview_camera: Camera3D = $SafeArea/HBox/PreviewViewportContainer/SubViewport/PreviewStage/Camera3D
@onready var preview_char: ModularCharacter = $SafeArea/HBox/PreviewViewportContainer/SubViewport/PreviewStage/ModularCharacter

const SKIN_PRESETS := ["#F3D7C3", "#E0B59A", "#C58D6B", "#8D5B42", "#553629"]
const HAIR_COLORS := ["#1E1B18", "#3B2418", "#70452B", "#B88945", "#D8D4CE"]
const EYE_COLORS := ["#3B2F2F", "#477A45", "#477FA8", "#6B4B2A"]
const HAIR_KEYS := ["short_modern", "long_wave", "ponytail", "undercut"]
const OUTFIT_COLORS := ["#1E293B", "#F59E0B", "#E11D48"]
const OUTFIT_STYLES := ["hoodie", "jacket", "blazer"]
const ACCESSORY_KEYS := ["none", "headphones", "glasses", "cap"]
const EXPRESSION_KEYS := ["neutral", "happy", "excited", "focused", "tired", "sad"]
const MIN_CAMERA_DISTANCE := 1.45
const MAX_CAMERA_DISTANCE := 4.2

var _appearance: Dictionary = {}
var _mouse_dragging := false
var _touch_points: Dictionary = {}
var _last_pinch_distance := 0.0
var _auto_rotate := true
var _angular_velocity := 0.0
var _target_cam_dist := 2.55

func _ready() -> void:
	_appearance = SaveManager.current_payload.get("character_appearance", {}).duplicate(true)
	name_input.text = str(GameManager.player_data.get("character_name", "StarCreator"))

	_fill_option(gender_opt, ["Kadın", "Erkek"], 0 if str(_appearance.get("gender", "female")) == "female" else 1)
	_fill_option(hair_opt, ["Modern Kısa", "Uzun Dalgalı", "At Kuyruğu", "Undercut"], _index_for(HAIR_KEYS, str(_appearance.get("hair_style", "short_modern"))))
	_fill_option(outfit_opt, ["Koyu Hoodie", "Amber Ceket", "Kızıl Blazer"], _index_for(OUTFIT_STYLES, str(_appearance.get("outfit_style", "hoodie"))))
	_fill_option(accessory_opt, ["Aksesuar Yok", "Stüdyo Kulaklığı", "Gözlük", "Şapka"], _index_for(ACCESSORY_KEYS, str(_appearance.get("accessory", "none"))))
	_fill_option(skin_opt, ["Porselen", "Açık", "Buğday", "Bronz", "Koyu"], _index_for(SKIN_PRESETS, str(_appearance.get("skin_tone", "#E0B59A"))))
	_fill_option(hair_color_opt, ["Siyah", "Koyu Kahve", "Kestane", "Açık Kahve", "Platin"], _index_for(HAIR_COLORS, str(_appearance.get("hair_color", "#1E1B18"))))
	_fill_option(eye_color_opt, ["Kahverengi", "Yeşil", "Mavi", "Ela"], _index_for(EYE_COLORS, str(_appearance.get("eye_color", "#3B2F2F"))))
	_fill_option(expression_opt, ["İfade: Nötr", "İfade: Mutlu", "İfade: Heyecanlı", "İfade: Odaklı", "İfade: Yorgun", "İfade: Üzgün"], 0)

	for opt in [gender_opt, hair_opt, outfit_opt, accessory_opt, skin_opt, hair_color_opt, eye_color_opt]:
		opt.item_selected.connect(_on_any_option_changed)
	expression_opt.item_selected.connect(_on_expression_changed)
	confirm_btn.pressed.connect(_on_confirm)
	back_btn.pressed.connect(_on_back)
	_sync_preview()
	_apply_camera_framing(1.0)

func _fill_option(option: OptionButton, labels: Array, selected_index: int) -> void:
	option.clear()
	for label in labels:
		option.add_item(str(label))
	option.select(clampi(selected_index, 0, maxi(0, labels.size() - 1)))

func _index_for(values: Array, value: String) -> int:
	var index := values.find(value)
	return maxi(0, index)

func _on_any_option_changed(_index: int) -> void:
	AudioManager.play_click()
	_sync_preview()

func _on_expression_changed(index: int) -> void:
	AudioManager.play_click()
	if preview_char:
		var expr: String = EXPRESSION_KEYS[clampi(index, 0, EXPRESSION_KEYS.size() - 1)]
		preview_char.set_expression(expr, 0.0)

func _process(delta: float) -> void:
	if preview_char:
		preview_char.animate_pose(delta, 0.0, false, false)
		if _auto_rotate and not _mouse_dragging and _touch_points.is_empty():
			preview_char.rotation.y += delta * 0.24
		elif absf(_angular_velocity) > 0.001 and not _mouse_dragging and _touch_points.is_empty():
			preview_char.rotation.y += _angular_velocity * delta
			_angular_velocity = lerpf(_angular_velocity, 0.0, 1.0 - exp(-8.0 * delta))
	_apply_camera_framing(1.0 - exp(-10.0 * delta))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and preview_container.get_global_rect().has_point(event.position):
			_touch_points[event.index] = event.position
			_auto_rotate = false
			_angular_velocity = 0.0
			if _touch_points.size() == 2:
				var keys := _touch_points.keys()
				_last_pinch_distance = (_touch_points[keys[0]] as Vector2).distance_to(_touch_points[keys[1]] as Vector2)
		elif not event.pressed:
			_touch_points.erase(event.index)
			if _touch_points.size() < 2:
				_last_pinch_distance = 0.0
	elif event is InputEventScreenDrag and _touch_points.has(event.index):
		_touch_points[event.index] = event.position
		if _touch_points.size() >= 2:
			var keys := _touch_points.keys()
			var current_distance := (_touch_points[keys[0]] as Vector2).distance_to(_touch_points[keys[1]] as Vector2)
			if _last_pinch_distance > 0.0:
				_set_camera_distance(_target_cam_dist - (current_distance - _last_pinch_distance) * 0.0065)
			_last_pinch_distance = current_distance
		elif _touch_points.size() == 1 and preview_char:
			var rot_delta: float = event.relative.x * 0.011
			preview_char.rotation.y += rot_delta
			_angular_velocity = rot_delta / maxf(get_process_delta_time(), 0.016) * 0.25
	elif event is InputEventMouseButton and _touch_points.is_empty():
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and preview_container.get_global_rect().has_point(event.position):
				_mouse_dragging = true
				_auto_rotate = false
				_angular_velocity = 0.0
			elif not event.pressed:
				_mouse_dragging = false
		elif event.pressed and preview_container.get_global_rect().has_point(event.position):
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_set_camera_distance(_target_cam_dist - 0.22)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_set_camera_distance(_target_cam_dist + 0.22)
	elif event is InputEventMouseMotion and _mouse_dragging and _touch_points.is_empty() and preview_char:
		preview_char.rotation.y += event.relative.x * 0.011

func _set_camera_distance(distance: float) -> void:
	_target_cam_dist = clampf(distance, MIN_CAMERA_DISTANCE, MAX_CAMERA_DISTANCE)

func _apply_camera_framing(weight: float) -> void:
	if not preview_camera:
		return
	var zoom_t := inverse_lerp(MIN_CAMERA_DISTANCE, MAX_CAMERA_DISTANCE, _target_cam_dist)
	var target_y := lerpf(1.52, 1.05, zoom_t)
	var target_pitch := lerpf(-0.08, -0.20, zoom_t)
	preview_camera.position.z = lerpf(preview_camera.position.z, _target_cam_dist, weight)
	preview_camera.position.y = lerpf(preview_camera.position.y, target_y, weight)
	preview_camera.rotation.x = lerpf(preview_camera.rotation.x, target_pitch, weight)

func _sync_preview() -> void:
	_appearance["gender"] = "female" if gender_opt.selected == 0 else "male"
	_appearance["hair_style"] = HAIR_KEYS[clampi(hair_opt.selected, 0, HAIR_KEYS.size() - 1)]
	var outfit_index := clampi(outfit_opt.selected, 0, OUTFIT_STYLES.size() - 1)
	_appearance["outfit_color"] = OUTFIT_COLORS[outfit_index]
	_appearance["outfit_style"] = OUTFIT_STYLES[outfit_index]
	_appearance["accessory"] = ACCESSORY_KEYS[clampi(accessory_opt.selected, 0, ACCESSORY_KEYS.size() - 1)]
	_appearance["skin_tone"] = SKIN_PRESETS[clampi(skin_opt.selected, 0, SKIN_PRESETS.size() - 1)]
	_appearance["hair_color"] = HAIR_COLORS[clampi(hair_color_opt.selected, 0, HAIR_COLORS.size() - 1)]
	_appearance["eye_color"] = EYE_COLORS[clampi(eye_color_opt.selected, 0, EYE_COLORS.size() - 1)]
	preview_char.rebuild_from_appearance(_appearance)
	var expr: String = EXPRESSION_KEYS[clampi(expression_opt.selected, 0, EXPRESSION_KEYS.size() - 1)]
	preview_char.set_expression(expr, 0.0)

func _on_confirm() -> void:
	AudioManager.play_interact()
	var character_name := name_input.text.strip_edges()
	if character_name.is_empty():
		character_name = "Yeni Üretici"
	GameManager.player_data["character_name"] = character_name
	GameManager.player_data["gender"] = _appearance["gender"]
	SaveManager.current_payload["character_appearance"] = _appearance.duplicate(true)
	SaveManager.save_game()
	GameManager.load_scene("res://scenes/studio/starter_apartment.tscn")

func _on_back() -> void:
	AudioManager.play_click()
	GameManager.load_scene("res://scenes/menus/main_menu.tscn")

