extends Node3D
## FANSTAR Starter Studio Apartment Controller (Phases 4-11)
## Connects PlayerController, MobileControlsHUD, StarOSTablet, and City Plaza transition.

@onready var player: PlayerController = $Player
@onready var hud: MobileControlsHUD = $MobileControls
@onready var tablet: StarOSTablet = $StarOSTablet
@onready var notice_panel: PanelContainer = $MobileControls/NoticePanel
@onready var notice_label: Label = $MobileControls/NoticePanel/VBox/NoticeLabel
@onready var notice_close: Button = $MobileControls/NoticePanel/VBox/CloseButton

@onready var second_monitor: MeshInstance3D = $CreatorDesk/SecondMonitor
@onready var softbox_prop: MeshInstance3D = $CameraRigProp/SoftboxProp
@onready var acoustic_panel: MeshInstance3D = $AcousticPanel

func _ready() -> void:
	GameManager.set_state(GameManager.GameState.PLAYING)
	notice_panel.visible = false
	notice_close.pressed.connect(func():
		AudioManager.play_click()
		notice_panel.visible = false
	)
	tablet.closed.connect(_sync_studio_upgrades)

	hud.joystick.direction_changed.connect(player.set_joystick_vector)
	hud.look_dragged.connect(player.apply_look_delta)
	hud.jump_pressed.connect(player.trigger_jump)
	hud.sprint_toggled.connect(player.set_mobile_sprint)
	hud.interact_pressed.connect(player.trigger_interact)
	hud.menu_pressed.connect(func():
		AudioManager.play_click()
		tablet.open_tab(0)
	)

	player.nearest_interactable_changed.connect(_on_nearest_changed)
	player.interacted_with.connect(_on_interacted)
	_sync_studio_upgrades()
	_build_studio_visuals()

func _sync_studio_upgrades() -> void:
	var studio: Dictionary = SaveManager.current_payload.get("studio", {})
	second_monitor.visible = int(studio.get("pc_level", 1)) >= 2
	softbox_prop.visible = int(studio.get("light_level", 1)) >= 2
	acoustic_panel.visible = int(studio.get("tier", 1)) >= 2
	if player and player.character_mesh:
		var energy := int(GameManager.player_data.get("energy", 100))
		player.character_mesh.set_base_expression("tired" if energy < 25 else "neutral")

func _on_nearest_changed(station: InteractableStation) -> void:
	if station == null:
		hud.set_active_prompt("")
	else:
		hud.set_active_prompt(station.prompt_key)

func _on_interacted(station: InteractableStation) -> void:
	AudioManager.play_interact()
	match station.station_id:
		"pc":
			SaveManager.current_payload["used_pc"] = true
			MissionManager.evaluate_all()
			if player and player.character_mesh:
				player.character_mesh.set_expression("focused", 2.8)
			tablet.open_tab(0)
		"camera_rig":
			if player and player.character_mesh:
				player.character_mesh.set_expression("focused", 2.8)
			tablet.open_tab(0)
		"bed":
			var prev_money := int(GameManager.player_data.get("money", 0))
			var summary := EconomyManager.process_daily_upkeep()
			AudioManager.play_coin()
			var curr_money := int(GameManager.player_data.get("money", 0))
			if player and player.character_mesh:
				player.character_mesh.set_base_expression("neutral")
				player.character_mesh.set_expression("sad" if (curr_money < prev_money and int(summary["agency_income"]) == 0) or curr_money == 0 else "happy", 3.5)
			notice_label.text = "%s\n(-%d ₺ Kira, +%d ₺ Ajans)" % [
				LocalizationManager.tr_key("msg_slept", "Dinlendin ve yeni güne geçtin!"),
				int(summary["rent"]),
				int(summary["agency_income"])
			]
			notice_panel.visible = true
		"wardrobe":
			GameManager.load_scene("res://scenes/menus/character_creator.tscn")
		"door":
			GameManager.load_scene("res://scenes/city/city_plaza.tscn")


# Low-cost visual dressing: adds depth and lived-in detail without extra textures or imported assets.
func _build_studio_visuals() -> void:
	var floor_mat := _visual_mat(Color("#263449"), 0.94)
	var trim_mat := _visual_mat(Color("#C28B4E"), 0.62, 0.18)
	var plant_mat := _visual_mat(Color("#3F805D"), 0.9)
	var leaf_light := _visual_mat(Color("#6DA878"), 0.9)
	var ceramic_mat := _visual_mat(Color("#D9E1E9"), 0.42)
	var frame_mat := _visual_mat(Color("#101A2A"), 0.55, 0.25)
	var warm_mat := _visual_mat(Color("#F4B85C"), 0.35, 0.1)

	# Large rug softens the empty floor and visually anchors the lounge area.
	_add_visual_box("StudioRug", Vector3(2.8, 0.035, 1.9), Vector3(1.15, 0.025, 0.95), floor_mat)
	_add_visual_box("RugBorder", Vector3(2.86, 0.012, 1.96), Vector3(1.15, 0.012, 0.95), trim_mat)

	# Framed creator awards / wall art on the back wall.
	_add_visual_box("WallArtFrame", Vector3(1.55, 0.95, 0.075), Vector3(1.45, 2.2, -3.66), frame_mat)
	_add_visual_box("WallArtCanvas", Vector3(1.38, 0.78, 0.025), Vector3(1.45, 2.2, -3.61), warm_mat)
	_add_visual_box("WallArtAccent", Vector3(0.12, 0.62, 0.035), Vector3(1.0, 2.2, -3.585), ceramic_mat)

	# Compact shelving unit on the right wall with books and storage boxes.
	_add_visual_box("CreatorShelf", Vector3(0.22, 1.65, 1.45), Vector3(4.18, 0.84, -1.45), frame_mat)
	for y in [0.22, 0.78, 1.34]:
		_add_visual_box("ShelfBoard", Vector3(0.34, 0.07, 1.52), Vector3(4.02, y, -1.45), trim_mat)
	for i in range(4):
		var book_mat := _visual_mat([Color("#D97757"), Color("#4D83A6"), Color("#E0C078"), Color("#6B9A78")][i], 0.8)
		_add_visual_box("ShelfBook", Vector3(0.22, 0.38 + float(i % 2) * 0.12, 0.12), Vector3(3.92, 0.48, -1.92 + i * 0.24), book_mat)

	# Potted plant adds a natural silhouette beside the studio desk.
	var pot := _add_visual_cylinder("PlantPot", 0.22, 0.34, Vector3(-3.75, 0.17, -2.7), ceramic_mat)
	var stem := _add_visual_cylinder("PlantStem", 0.045, 0.62, Vector3(-3.75, 0.62, -2.7), trim_mat)
	for i in range(5):
		var leaf := MeshInstance3D.new()
		leaf.name = "PlantLeaf"
		var sphere := SphereMesh.new()
		sphere.radius = 0.22
		sphere.height = 0.42
		sphere.radial_segments = 7
		sphere.rings = 4
		leaf.mesh = sphere
		leaf.position = Vector3(-3.75 + sin(float(i) * TAU / 5.0) * 0.24, 0.9 + float(i % 2) * 0.12, -2.7 + cos(float(i) * TAU / 5.0) * 0.24)
		leaf.scale = Vector3(0.75, 1.0, 0.65)
		leaf.material_override = plant_mat if i % 2 == 0 else leaf_light
		add_child(leaf)

	# Replace low-detail placeholder dressing with imported CC0 furniture when available.
	_build_imported_furniture()

	# Warm practical fill light reduces the harsh single-shadow look on mobile.
	var fill := OmniLight3D.new()
	fill.name = "StudioWarmFill"
	fill.position = Vector3(0.0, 2.65, 0.3)
	fill.light_color = Color("#FFD7A0")
	fill.light_energy = 0.72
	fill.omni_range = 7.5
	add_child(fill)

func _visual_mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _add_visual_box(node_name: String, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	add_child(instance)
	return instance

func _add_visual_cylinder(node_name: String, radius: float, height: float, pos: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	add_child(instance)
	return instance

func _build_imported_furniture() -> void:
	var base := "res://assets/props/quaternius/furniture-pack/"
	var old_placeholders := [
		"CreatorShelf", "PlantPot", "PlantStem", "PlantLeaf",
		"BedProp/BedMesh"
	]
	for node_path in old_placeholders:
		var old_node := get_node_or_null(node_path)
		if old_node != null:
			old_node.visible = false

	# Asset sizes are normalized from their imported mesh bounds at runtime.
	_add_furniture_asset(base + "Bed.fbx", "QuaterniusBed", Vector3(-3.15, 0.0, 1.85), Vector3(1.75, 0.95, 2.25))
	_add_furniture_asset(base + "BookCaseLargeBooks.fbx", "QuaterniusBookcase", Vector3(3.78, 0.0, -1.45), Vector3(0.42, 1.95, 1.55))
	_add_furniture_asset(base + "ChairCushioned.fbx", "QuaterniusDeskChair", Vector3(-1.30, 0.0, -1.72), Vector3(0.82, 1.05, 0.82))
	_add_furniture_asset(base + "Sofa.fbx", "QuaterniusSofa", Vector3(1.75, 0.0, 0.35), Vector3(1.95, 0.95, 0.92))
	_add_furniture_asset(base + "CoffeeTable.fbx", "QuaterniusCoffeeTable", Vector3(1.72, 0.0, 1.42), Vector3(1.05, 0.48, 0.72))
	_add_furniture_asset(base + "Lamp.fbx", "QuaterniusFloorLamp", Vector3(3.05, 0.0, 0.62), Vector3(0.42, 1.65, 0.42))
	_add_furniture_asset(base + "Plant.fbx", "QuaterniusPlant", Vector3(-3.72, 0.0, -2.70), Vector3(0.75, 1.25, 0.75))
	_add_furniture_asset(base + "Vase.fbx", "QuaterniusVase", Vector3(1.72, 0.48, 1.42), Vector3(0.24, 0.34, 0.24))

func _add_furniture_asset(path: String, node_name: String, pos: Vector3, target_size: Vector3) -> void:
	if not ResourceLoader.exists(path):
		return
	var packed := load(path) as PackedScene
	if packed == null:
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		return
	instance.name = node_name
	instance.position = pos
	add_child(instance)
	call_deferred("_fit_furniture_asset", instance, target_size)

func _fit_furniture_asset(instance: Node3D, target_size: Vector3) -> void:
	if not is_instance_valid(instance):
		return
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	var bounds := AABB()
	var has_bounds := false
	var inverse := instance.global_transform.affine_inverse()
	for item in meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var local_transform := inverse * mesh_instance.global_transform
		var mesh_bounds := mesh_instance.get_aabb() * local_transform
		if not has_bounds:
			bounds = mesh_bounds
			has_bounds = true
		else:
			bounds = bounds.merge(mesh_bounds)
	if not has_bounds:
		return
	var size := bounds.size
	if size.x <= 0.001 or size.y <= 0.001 or size.z <= 0.001:
		return
	var fit := minf(target_size.x / size.x, minf(target_size.y / size.y, target_size.z / size.z))
	instance.scale = Vector3.ONE * fit
	instance.position.y -= bounds.position.y * fit
