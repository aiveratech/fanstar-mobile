extends Area3D
class_name InteractableStation
## FANSTAR InteractableStation (Phase 4 & 5)
## Marks interactive studio furniture and handles highlight rings.

@export var station_id: String = "pc"
@export var prompt_key: String = "interact_pc"

@onready var ring_mesh: MeshInstance3D = get_node_or_null("MarkerRing")

func set_highlighted(active: bool) -> void:
	if ring_mesh == null:
		return
	var mat := ring_mesh.get_active_material(0) as StandardMaterial3D
	if mat:
		mat.albedo_color = Color("#F59E0B") if active else Color(0.96, 0.62, 0.04, 0.35)
		mat.emission_enabled = active
