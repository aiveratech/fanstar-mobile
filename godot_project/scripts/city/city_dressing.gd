extends Node3D
## Procedural visual dressing for FANSTAR's first mobile-friendly city block.
## Decorative meshes are intentionally low-poly and share materials to keep draw calls modest.

var _materials: Dictionary = {}

func _ready() -> void:
	_create_materials()
	_build_plaza_details()
	_build_building_facades()
	_build_greenery()
	_build_street_furniture()

func _create_materials() -> void:
	_materials = {
		"asphalt": _mat(Color("#202938"), 0.95),
		"paving": _mat(Color("#394657"), 0.9),
		"concrete": _mat(Color("#8995a5"), 0.88),
		"glass": _mat(Color("#4c829b"), 0.28, 0.22),
		"warm_glass": _mat(Color("#f3b65c"), 0.32, 0.15),
		"gold": _mat(Color("#f4b942"), 0.48, 0.1),
		"dark": _mat(Color("#111827"), 0.72),
		"green": _mat(Color("#397d59"), 0.95),
		"green_light": _mat(Color("#57966a"), 0.95),
		"wood": _mat(Color("#8b6545"), 0.82),
		"metal": _mat(Color("#657487"), 0.42, 0.35)
	}

func _mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	return mesh_instance

func _cylinder(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, material: Material, sides: int = 8) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _build_plaza_details() -> void:
	# A warm central pedestrian square breaks up the original flat grey slab.
	_box(self, "CentralPaving", Vector3(12.0, 0.035, 12.0), Vector3(0, 0.015, 0), _materials["paving"])
	_box(self, "NorthWalk", Vector3(3.0, 0.04, 15.0), Vector3(0, 0.025, -8.5), _materials["concrete"])
	_box(self, "SouthWalk", Vector3(3.0, 0.04, 15.0), Vector3(0, 0.025, 8.5), _materials["concrete"])
	for x in [-5.0, 5.0]:
		for z in [-5.0, 5.0]:
			_box(self, "PlazaInset", Vector3(0.16, 0.045, 4.0), Vector3(x, 0.045, z), _materials["gold"])
	# Directional paving strips guide players between the four existing locations.
	for x in [-1.2, 1.2]:
		_box(self, "WalkwayStripe", Vector3(0.08, 0.05, 26.0), Vector3(x, 0.05, 0), _materials["concrete"])

func _build_building_facades() -> void:
	# Four existing landmark blocks receive windows, entrance portals and readable signs.
	_decorate_building(Vector3(-7.5, 0, -7.5), "HOME", _materials["warm_glass"])
	_decorate_building(Vector3(7.5, 0, -7.5), "CAFE", _materials["gold"])
	_decorate_building(Vector3(7.5, 0, 7.5), "TECH", _materials["glass"])
	_decorate_building(Vector3(-7.5, 0, 7.5), "STUDIO", _materials["warm_glass"])

func _decorate_building(origin: Vector3, label: String, accent: Material) -> void:
	var root := Node3D.new()
	root.name = label + "Facade"
	root.position = origin
	add_child(root)

	# Use the real Quaternius city models when imported. Keep the procedural
	# facade as a safe fallback so the scene remains playable without the pack.
	var model_by_label := {
		"HOME": "Building_Large_2.gltf",
		"CAFE": "Building_Medium_2_001.gltf",
		"TECH": "Building_Small_1.gltf",
		"STUDIO": "Building_Medium_2_001.gltf"
	}
	var scale_by_label := {
		"HOME": 0.26,
		"CAFE": 0.34,
		"TECH": 0.40,
		"STUDIO": 0.34
	}
	var center_offset_by_label := {
		"HOME": Vector3(-0.26, 0.0, 2.08),
		"CAFE": Vector3(0.0, 0.0, 2.02),
		"TECH": Vector3(0.40, 0.0, 1.98),
		"STUDIO": Vector3(0.0, 0.0, 2.02)
	}
	var model_file := str(model_by_label.get(label, ""))
	var model_path := "res://assets/environment/quaternius/downtown-city-megakit/" + model_file
	var packed := load(model_path) as PackedScene if not model_file.is_empty() and ResourceLoader.exists(model_path) else null
	if packed != null:
		var building := packed.instantiate() as Node3D
		if building != null:
			building.name = label + "QuaterniusBuilding"
			building.scale = Vector3.ONE * float(scale_by_label.get(label, 0.30))
			building.position = center_offset_by_label.get(label, Vector3.ZERO)
			root.add_child(building)
			var placeholder_paths := {
				"HOME": "ApartmentBlock/Mesh",
				"CAFE": "CafeBlock/Mesh",
				"TECH": "TechBlock/Mesh",
				"STUDIO": "AgencyBlock/Mesh"
			}
			var placeholder := get_tree().current_scene.get_node_or_null(str(placeholder_paths.get(label, ""))) as MeshInstance3D
			if placeholder != null:
				placeholder.visible = false
			return

	# Low-cost fallback for first boot or a missing optional asset download.
	_box(root, "EntranceCanopy", Vector3(2.8, 0.22, 0.9), Vector3(0, 1.35, 2.58), accent)
	_box(root, "EntranceDoor", Vector3(1.15, 2.3, 0.08), Vector3(0, 1.15, 2.56), _materials["dark"])
	_box(root, "SignBacking", Vector3(3.6, 0.72, 0.12), Vector3(0, 2.8, 2.56), _materials["dark"])
	_box(root, "SignAccent", Vector3(3.3, 0.08, 0.04), Vector3(0, 2.47, 2.48), accent)
	for side in [-1.0, 1.0]:
		for level in [0.0, 1.0]:
			_box(root, "DisplayWindow", Vector3(1.25, 1.25, 0.07), Vector3(side * 1.85, 2.0 + level * 2.0, 2.56), _materials["glass"])
			_box(root, "WindowSill", Vector3(1.4, 0.1, 0.16), Vector3(side * 1.85, 1.35 + level * 2.0, 2.53), _materials["metal"])
	_box(root, "RoofTrim", Vector3(6.15, 0.18, 5.15), Vector3(0, 3.58, 0), _materials["metal"])

func _build_greenery() -> void:
	for pos in [Vector3(-13, 0, -3), Vector3(13, 0, -3), Vector3(-13, 0, 10), Vector3(13, 0, 10), Vector3(-3, 0, -13), Vector3(3, 0, 13)]:
		var tree := Node3D.new()
		tree.name = "LowPolyTree"
		tree.position = pos
		add_child(tree)
		_cylinder(tree, "Trunk", 0.18, 1.6, Vector3(0, 0.8, 0), _materials["wood"], 7)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.0
		crown_mesh.height = 1.8
		crown_mesh.radial_segments = 7
		crown_mesh.rings = 4
		crown.mesh = crown_mesh
		crown.position = Vector3(0, 2.0, 0)
		crown.material_override = _materials["green"] if int(pos.x + pos.z) % 2 == 0 else _materials["green_light"]
		tree.add_child(crown)

func _build_street_furniture() -> void:
	for pos in [Vector3(-12, 0, -10), Vector3(12, 0, -10), Vector3(-12, 0, 10), Vector3(12, 0, 10)]:
		var lamp := Node3D.new()
		lamp.name = "StreetLamp"
		lamp.position = pos
		add_child(lamp)
		_cylinder(lamp, "Pole", 0.07, 3.8, Vector3(0, 1.9, 0), _materials["metal"], 8)
		_box(lamp, "Arm", Vector3(0.8, 0.08, 0.08), Vector3(0.32, 3.65, 0), _materials["metal"])
		_box(lamp, "LampHead", Vector3(0.48, 0.18, 0.38), Vector3(0.68, 3.55, 0), _materials["warm_glass"])
	for pos in [Vector3(-3.5, 0, -10.5), Vector3(3.5, 0, 10.5)]:
		var bench := Node3D.new()
		bench.name = "PlazaBench"
		bench.position = pos
		add_child(bench)
		_box(bench, "Seat", Vector3(2.0, 0.16, 0.58), Vector3(0, 0.55, 0), _materials["wood"])
		_box(bench, "Back", Vector3(2.0, 0.72, 0.14), Vector3(0, 0.95, -0.22), _materials["wood"])
		for x in [-0.72, 0.72]:
			_box(bench, "Leg", Vector3(0.12, 0.55, 0.12), Vector3(x, 0.28, 0), _materials["metal"])
