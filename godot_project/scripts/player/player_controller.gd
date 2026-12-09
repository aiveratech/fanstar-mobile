extends CharacterBody3D
class_name PlayerController
## FANSTAR PlayerController (Phase 2)
## Third-person CharacterBody3D movement, jumping, sprinting, sitting, and mobile joystick input.

signal nearest_interactable_changed(station: InteractableStation)
signal interacted_with(station: InteractableStation)

@export var walk_speed: float = 3.0
@export var sprint_speed: float = 5.0
@export var jump_velocity: float = 4.8
@export var rotation_speed: float = 12.0

@onready var character_mesh: ModularCharacter = $ModularCharacter
@onready var camera_rig: ThirdPersonCamera = $CameraRig
@onready var sensor_area: Area3D = $InteractionSensor

var joystick_input: Vector2 = Vector2.ZERO
var mobile_sprint: bool = false
var is_sitting: bool = false

var _nearby_stations: Array[InteractableStation] = []
var _nearest_station: InteractableStation = null
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	# Re-apply the saved creator choices after the character node is ready.
	# This keeps the same gender, hair, skin, eyes and outfit in every gameplay scene.
	var saved_appearance: Dictionary = SaveManager.current_payload.get("character_appearance", {})
	if not saved_appearance.is_empty():
		character_mesh.rebuild_from_appearance(saved_appearance)
	sensor_area.area_entered.connect(_on_sensor_area_entered)
	sensor_area.area_exited.connect(_on_sensor_area_exited)

func _physics_process(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return

	if not is_on_floor():
		velocity.y -= _gravity * delta

	var kb_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var move_input := kb_dir if kb_dir.length() > 0.05 else joystick_input
	var sprinting := Input.is_action_pressed("sprint") or mobile_sprint

	if is_sitting and move_input.length() > 0.2:
		is_sitting = false

	if not is_sitting and move_input.length() > 0.05:
		var cam_yaw: float = camera_rig.yaw
		var forward := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
		var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
		var world_dir := (right * move_input.x + forward * -move_input.y).normalized()

		var speed := sprint_speed if sprinting else walk_speed
		velocity.x = world_dir.x * speed
		velocity.z = world_dir.z * speed

		var target_yaw := atan2(-world_dir.x, -world_dir.z)
		character_mesh.rotation.y = lerp_angle(character_mesh.rotation.y, target_yaw, 1.0 - exp(-rotation_speed * delta))
	else:
		velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 18.0 * delta)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		trigger_jump()

	if Input.is_action_just_pressed("interact"):
		trigger_interact()

	move_and_slide()

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	character_mesh.animate_pose(delta, horiz_speed, sprinting, is_sitting)
	_update_nearest_station()

func trigger_jump() -> void:
	if is_on_floor() and not is_sitting:
		velocity.y = jump_velocity

func trigger_interact() -> void:
	if _nearest_station:
		if _nearest_station.station_id == "chair" or _nearest_station.station_id == "bed":
			is_sitting = not is_sitting
		interacted_with.emit(_nearest_station)

func set_joystick_vector(vec: Vector2) -> void:
	joystick_input = vec

func set_mobile_sprint(active: bool) -> void:
	mobile_sprint = active

func apply_look_delta(delta_xy: Vector2) -> void:
	camera_rig.rotate_camera(delta_xy)

func _on_sensor_area_entered(area: Area3D) -> void:
	if area is InteractableStation and not _nearby_stations.has(area):
		_nearby_stations.append(area)

func _on_sensor_area_exited(area: Area3D) -> void:
	if area is InteractableStation:
		_nearby_stations.erase(area)

func _update_nearest_station() -> void:
	var best: InteractableStation = null
	var best_dist: float = INF
	for st in _nearby_stations:
		if not is_instance_valid(st):
			continue
		var d := global_position.distance_squared_to(st.global_position)
		if d < best_dist:
			best_dist = d
			best = st
	if best != _nearest_station:
		if _nearest_station and is_instance_valid(_nearest_station):
			_nearest_station.set_highlighted(false)
		_nearest_station = best
		if _nearest_station:
			_nearest_station.set_highlighted(true)
		nearest_interactable_changed.emit(_nearest_station)
