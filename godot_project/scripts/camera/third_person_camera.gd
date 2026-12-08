extends Node3D
class_name ThirdPersonCamera
## FANSTAR ThirdPersonCamera (Phase 2)
## SpringArm3D wall-collision safe camera with smooth damping and touch drag orbit.

@export var min_pitch_deg: float = -55.0
@export var max_pitch_deg: float = 15.0
@export var base_sensitivity: float = 0.0055

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D

var yaw: float = 0.0
var pitch: float = -0.35

func _ready() -> void:
	spring_arm.spring_length = 3.6
	spring_arm.margin = 0.25

func rotate_camera(delta_xy: Vector2) -> void:
	var sens := base_sensitivity * SettingsManager.touch_sensitivity
	yaw -= delta_xy.x * sens
	pitch = clampf(
		pitch - delta_xy.y * sens,
		deg_to_rad(min_pitch_deg),
		deg_to_rad(max_pitch_deg)
	)
	rotation.y = yaw
	spring_arm.rotation.x = pitch
