extends Control
class_name VirtualJoystick
## FANSTAR Mobile Virtual Thumbstick (Phase 2)

signal direction_changed(vec: Vector2)

@export var max_radius: float = 48.0

@onready var knob: Panel = $Knob

var _touch_index: int = -1
var _center: Vector2 = Vector2.ZERO

func _ready() -> void:
	_reset_knob()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_center = size * 0.5
			_update_knob(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_reset_knob()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_knob(event.position)
		accept_event()

func _update_knob(local_pos: Vector2) -> void:
	var offset := local_pos - _center
	if offset.length() > max_radius:
		offset = offset.normalized() * max_radius
	if knob:
		knob.position = _center + offset - (knob.size * 0.5)
	direction_changed.emit(offset / max_radius)

func _reset_knob() -> void:
	if knob:
		knob.position = (size * 0.5) - (knob.size * 0.5)
	direction_changed.emit(Vector2.ZERO)
