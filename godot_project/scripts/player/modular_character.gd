extends Node3D
class_name ModularCharacter
## FANSTAR Modular 3D Articulated Realistic Humanoid Rig (Phase 3+ Clean Anatomy)
## Seamless torso-to-pelvis proportions, clean hairline (zero forehead/eye clipping),
## tucked shoulders, inset eyes with blinking eyelids, and 2-segment elbow/knee articulation.

var body_pivot: Node3D
var head_pivot: Node3D
var arm_l_pivot: Node3D
var arm_r_pivot: Node3D
var forearm_l_pivot: Node3D
var forearm_r_pivot: Node3D
var leg_l_pivot: Node3D
var leg_r_pivot: Node3D
var shin_l_pivot: Node3D
var shin_r_pivot: Node3D
var _eyelids: Array[MeshInstance3D] = []
var _brows: Array[MeshInstance3D] = []
var _upper_lip: MeshInstance3D = null
var _lower_lip: MeshInstance3D = null

var _walk_phase: float = 0.0
var _elapsed: float = 0.0
var _expression: String = "neutral"
var _base_expression: String = "neutral"
var _expression_timer: float = 0.0
var _expression_elapsed: float = 0.0
var _external_model: Node3D = null
var _external_animation_player: AnimationPlayer = null
var _external_animation_name: String = ""
var _animation_source: Node3D = null
var _source_skeleton: Skeleton3D = null
var _target_skeleton: Skeleton3D = null
var _source_animation_player: AnimationPlayer = null
var _retarget_pairs: Array[Vector2i] = []
var _retarget_animation_name: String = ""
var _retarget_ready: bool = false


func _ready() -> void:
	var appearance: Dictionary = SaveManager.current_payload.get("character_appearance", {})
	rebuild_from_appearance(appearance)

func set_base_expression(expr: String) -> void:
	_base_expression = expr
	if _expression_timer <= 0.0:
		_expression = expr

func set_expression(expr: String, duration: float = 0.0) -> void:
	_expression = expr
	_expression_elapsed = 0.0
	_expression_timer = maxf(0.0, duration)

func rebuild_from_appearance(app: Dictionary) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_eyelids.clear()
	_brows.clear()
	_upper_lip = null
	_lower_lip = null
	body_pivot = null
	head_pivot = null
	_external_model = null
	_external_animation_player = null
	_external_animation_name = ""
	_clear_animation_retarget()

	# If a rigged GLB exists, use it. Otherwise keep the original procedural fallback.
	if _try_load_realistic_model(app):
		return

	var is_female: bool = str(app.get("gender", "female")) == "female"
	var skin_col := Color.html(str(app.get("skin_tone", "#E0B59A")))
	var hair_col := Color.html(str(app.get("hair_color", "#1C1917")))
	var eye_col := Color.html(str(app.get("eye_color", "#3B2F2F")))
	var outfit_col := Color.html(str(app.get("outfit_color", "#1E293B")))
	var shoe_col := Color.html(str(app.get("shoes_color", "#F8FAFC")))
	var hair_style := str(app.get("hair_style", "short_modern"))
	var outfit_style := str(app.get("outfit_style", "hoodie"))
	var accessory := str(app.get("accessory", "none"))

	var skin_mat := _make_mat(skin_col, 0.54, 0.0)
	var lip_mat := _make_mat(skin_col.lerp(Color("#A8474C"), 0.42), 0.36, 0.0)
	var outfit_mat := _make_mat(outfit_col, 0.85, 0.02)
	var outfit_trim_mat := _make_mat(outfit_col.lerp(Color("#090D16"), 0.32), 0.88, 0.02)
	var pants_mat := _make_mat(Color("#1B2434"), 0.88, 0.03)
	var belt_mat := _make_mat(Color("#171311"), 0.42, 0.1)
	var metal_mat := _make_mat(Color("#CBD5E1"), 0.2, 0.9)
	var hair_mat := _make_mat(hair_col, 0.52, 0.04)
	var shoe_mat := _make_mat(shoe_col, 0.38, 0.08)
	var sole_mat := _make_mat(Color("#E2E8F0"), 0.72, 0.02)
	var outsole_mat := _make_mat(Color("#0F172A"), 0.9, 0.04)
	var eye_white_mat := _make_mat(Color("#F8FAFC"), 0.16, 0.0)
	var iris_mat := _make_mat(eye_col, 0.14, 0.08)
	var pupil_mat := _make_mat(Color("#05070B"), 0.08, 0.0)

	body_pivot = Node3D.new()
	add_child(body_pivot)

	# Keep the two body silhouettes clearly distinguishable in the procedural fallback.
	# The values are proportions, not separate character rigs, so clothing and animation stay compatible.
	var shoulder_w: float = 0.315 if is_female else 0.43
	var waist_w: float = 0.185 if is_female else 0.295
	var hip_w: float = 0.375 if is_female else 0.305

	# Seamless Pelvis + Belt
	var pelvis := _make_cylinder(waist_w * 0.52, hip_w * 0.51, 0.16, pants_mat)
	pelvis.position = Vector3(0, 0.90, 0)
	pelvis.scale = Vector3(1.04, 1.0, 0.74)
	body_pivot.add_child(pelvis)

	var belt := _make_cylinder(waist_w * 0.535, waist_w * 0.535, 0.035, belt_mat)
	belt.position = Vector3(0, 0.972, 0)
	belt.scale = Vector3(1.04, 1.0, 0.75)
	body_pivot.add_child(belt)

	var buckle := _make_box(Vector3(0.044, 0.036, 0.016), metal_mat)
	buckle.position = Vector3(0, 0.972, -0.102)
	body_pivot.add_child(buckle)

	# Seamless Sculpted Torso (Waist -> Ribcage -> Chest/Shoulders -> Collar)
	var torso_lower := _make_cylinder(shoulder_w * 0.47, waist_w * 0.52, 0.27, outfit_mat)
	torso_lower.position = Vector3(0, 1.115, 0)
	torso_lower.scale = Vector3(1.04, 1.0, 0.72)
	body_pivot.add_child(torso_lower)

	var torso_upper := _make_cylinder(shoulder_w * 0.52, shoulder_w * 0.47, 0.21, outfit_mat)
	torso_upper.position = Vector3(0, 1.355, 0)
	torso_upper.scale = Vector3(1.04, 1.0, 0.72)
	body_pivot.add_child(torso_upper)

	var collar_slope := _make_cylinder(0.072, shoulder_w * 0.42, 0.06, outfit_mat)
	collar_slope.position = Vector3(0, 1.485, 0)
	collar_slope.scale = Vector3(1.04, 1.0, 0.72)
	body_pivot.add_child(collar_slope)

	# Outfit Tailoring
	if outfit_style == "hoodie":
		var hem := _make_cylinder(waist_w * 0.555, waist_w * 0.565, 0.044, outfit_trim_mat)
		hem.position = Vector3(0, 0.994, 0)
		hem.scale = Vector3(1.04, 1.0, 0.74)
		body_pivot.add_child(hem)
		var hood := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.068
		torus.outer_radius = 0.095
		hood.mesh = torus
		hood.material_override = outfit_mat
		hood.position = Vector3(0, 1.49, 0.018)
		hood.rotation.x = 0.42
		body_pivot.add_child(hood)
	elif outfit_style == "jacket" or outfit_style == "blazer":
		var inner_tee := _make_cylinder(0.068, 0.052, 0.44, _make_mat(Color("#F1F5F9"), 0.85, 0.0))
		inner_tee.scale = Vector3(1.0, 1.0, 0.52)
		inner_tee.position = Vector3(0, 1.24, -0.085)
		body_pivot.add_child(inner_tee)
		for side in [-1.0, 1.0]:
			var lapel := _make_box(Vector3(0.044, 0.26, 0.018), outfit_trim_mat)
			lapel.position = Vector3(side * 0.062, 1.32, -0.12)
			lapel.rotation.z = side * -0.15
			body_pivot.add_child(lapel)

	# Neck
	var neck := _make_cylinder(0.048, 0.060, 0.13, skin_mat)
	neck.position = Vector3(0, 1.535, 0.002)
	body_pivot.add_child(neck)

	# Adult-proportioned Head Pivot (facing -Z forward in Godot)
	head_pivot = Node3D.new()
	head_pivot.position = Vector3(0, 1.655, -0.004)
	body_pivot.add_child(head_pivot)

	var cranium := _make_sphere(0.098, skin_mat)
	cranium.scale = Vector3(0.88, 1.15, 0.98)
	head_pivot.add_child(cranium)

	var jaw := _make_sphere(0.074, skin_mat)
	jaw.scale = Vector3(0.82, 0.96, 0.88)
	jaw.position = Vector3(0, -0.046, -0.014)
	head_pivot.add_child(jaw)

	# Subtle Nose Bridge & Tip
	var nose_bridge := _make_cylinder(0.006, 0.011, 0.044, skin_mat)
	nose_bridge.position = Vector3(0, -0.004, -0.096)
	nose_bridge.rotation.x = 0.3
	head_pivot.add_child(nose_bridge)

	var nose_tip := _make_sphere(0.011, skin_mat)
	nose_tip.position = Vector3(0, -0.022, -0.106)
	head_pivot.add_child(nose_tip)

	# Natural Lips
	var upper_lip := _make_sphere(0.016, lip_mat)
	upper_lip.scale = Vector3(1.15, 0.3, 0.5)
	upper_lip.position = Vector3(0, -0.048, -0.093)
	head_pivot.add_child(upper_lip)
	_upper_lip = upper_lip

	var lower_lip := _make_sphere(0.015, lip_mat)
	lower_lip.scale = Vector3(1.02, 0.34, 0.5)
	lower_lip.position = Vector3(0, -0.056, -0.091)
	head_pivot.add_child(lower_lip)
	_lower_lip = lower_lip

	# Ears
	for side in [-1.0, 1.0]:
		var ear := _make_sphere(0.022, skin_mat)
		ear.scale = Vector3(0.38, 1.05, 0.68)
		ear.position = Vector3(side * 0.086, -0.002, 0.005)
		head_pivot.add_child(ear)

	# Clean Inset Eyes (NO dark outer socket sphere!)
	for side in [-1.0, 1.0]:
		var ex: float = side * 0.0325
		var ey := 0.0155
		var ez := -0.084

		var sclera := _make_sphere(0.0145, eye_white_mat)
		sclera.scale = Vector3(1.05, 0.9, 0.85)
		sclera.position = Vector3(ex, ey, ez)
		head_pivot.add_child(sclera)

		var iris := _make_cylinder(0.0074, 0.0074, 0.004, iris_mat)
		iris.rotation.x = PI * 0.5
		iris.position = Vector3(ex, ey, ez - 0.0108)
		head_pivot.add_child(iris)

		var pupil := _make_cylinder(0.0038, 0.0038, 0.0044, pupil_mat)
		pupil.rotation.x = PI * 0.5
		pupil.position = Vector3(ex, ey, ez - 0.0114)
		head_pivot.add_child(pupil)

		var eyelid := _make_sphere(0.0154, skin_mat)
		eyelid.scale = Vector3(1.08, 0.36, 0.88)
		eyelid.position = Vector3(ex, ey + 0.0075, ez)
		head_pivot.add_child(eyelid)
		_eyelids.append(eyelid)

		var brow := _make_box(Vector3(0.030, 0.0055, 0.01), hair_mat)
		brow.position = Vector3(ex, ey + 0.024, ez - 0.008)
		brow.rotation.z = side * -0.06
		head_pivot.add_child(brow)
		_brows.append(brow)

	# Clean Non-Clipping Hair Cap (positioned high & back above forehead hairline!)
	var hair_cap := _make_sphere(0.098, hair_mat)
	hair_cap.position = Vector3(0, 0.044, 0.024)
	hair_cap.scale = Vector3(0.92, 0.84, 0.92)
	head_pivot.add_child(hair_cap)

	if hair_style == "short_modern":
		var sweep := _make_sphere(0.042, hair_mat)
		sweep.scale = Vector3(1.45, 0.65, 1.55)
		sweep.position = Vector3(0.008, 0.098, -0.012)
		head_pivot.add_child(sweep)
	elif hair_style == "long_wave":
		var back_hair := _make_cylinder(0.096, 0.112, 0.30, hair_mat)
		back_hair.position = Vector3(0, -0.075, 0.045)
		back_hair.scale = Vector3(1.0, 1.0, 0.62)
		head_pivot.add_child(back_hair)
		for side in [-1.0, 1.0]:
			var strand := _make_cylinder(0.020, 0.011, 0.24, hair_mat)
			strand.position = Vector3(side * 0.086, -0.065, -0.022)
			head_pivot.add_child(strand)
	elif hair_style == "ponytail":
		var tail := _make_cylinder(0.044, 0.012, 0.24, hair_mat)
		tail.position = Vector3(0, -0.02, 0.14)
		tail.rotation.x = 0.72
		head_pivot.add_child(tail)
	elif hair_style == "undercut":
		var top_wave := _make_sphere(0.062, hair_mat)
		top_wave.scale = Vector3(1.0, 0.56, 1.45)
		top_wave.position = Vector3(0.012, 0.118, -0.01)
		head_pivot.add_child(top_wave)

	# Accessories
	if accessory == "headphones":
		var band := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.094
		torus.outer_radius = 0.112
		band.mesh = torus
		band.material_override = metal_mat
		band.position = Vector3(0, 0.04, 0.004)
		head_pivot.add_child(band)
		for side in [-1.0, 1.0]:
			var cup := _make_cylinder(0.034, 0.031, 0.022, _make_mat(Color("#F59E0B"), 0.3, 0.55))
			cup.rotation.z = PI * 0.5
			cup.position = Vector3(side * 0.108, 0.0, 0.004)
			head_pivot.add_child(cup)
	elif accessory == "glasses":
		var frame_mat := _make_mat(Color("#0F172A"), 0.2, 0.85)
		for side in [-1.0, 1.0]:
			var rim := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = 0.017
			torus.outer_radius = 0.021
			rim.mesh = torus
			rim.material_override = frame_mat
			rim.rotation.x = PI * 0.5
			rim.position = Vector3(side * 0.0325, 0.0155, -0.101)
			head_pivot.add_child(rim)
	elif accessory == "cap":
		var dome := _make_sphere(0.108, _make_mat(Color("#F59E0B"), 0.72, 0.0))
		dome.scale = Vector3(1.0, 0.62, 1.04)
		dome.position = Vector3(0, 0.056, 0.004)
		head_pivot.add_child(dome)
		var visor := _make_box(Vector3(0.16, 0.01, 0.10), _make_mat(Color("#0F172A"), 0.65, 0.0))
		visor.position = Vector3(0, 0.042, -0.095)
		head_pivot.add_child(visor)

	# Seamless Two-Segment Articulated Arms
	var arm_l := _build_arm(-1.0, shoulder_w, outfit_style, outfit_mat, outfit_trim_mat, skin_mat)
	arm_l_pivot = arm_l[0]
	forearm_l_pivot = arm_l[1]
	var arm_r := _build_arm(1.0, shoulder_w, outfit_style, outfit_mat, outfit_trim_mat, skin_mat)
	arm_r_pivot = arm_r[0]
	forearm_r_pivot = arm_r[1]
	body_pivot.add_child(arm_l_pivot)
	body_pivot.add_child(arm_r_pivot)

	# Seamless Two-Segment Articulated Legs
	var leg_l := _build_leg(-1.0, pants_mat, shoe_mat, sole_mat, outsole_mat)
	leg_l_pivot = leg_l[0]
	shin_l_pivot = leg_l[1]
	var leg_r := _build_leg(1.0, pants_mat, shoe_mat, sole_mat, outsole_mat)
	leg_r_pivot = leg_r[0]
	shin_r_pivot = leg_r[1]
	body_pivot.add_child(leg_l_pivot)
	body_pivot.add_child(leg_r_pivot)


func _try_load_realistic_model(app: Dictionary) -> bool:
	var gender := str(app.get("gender", "female"))
	var default_path := "res://assets/characters/quaternius/universal-base/Superhero_Female_FullBody.gltf" if gender == "female" else "res://assets/characters/quaternius/universal-base/Superhero_Male_FullBody.gltf"
	var model_path := str(app.get("model_path", default_path))
	if not ResourceLoader.exists(model_path):
		return false

	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("[FANSTAR] GLB karakter sahnesi yüklenemedi: " + model_path)
		return false

	var instance := packed.instantiate()
	if not instance is Node3D:
		instance.queue_free()
		push_warning("[FANSTAR] GLB kök düğümü Node3D değil: " + model_path)
		return false

	_external_model = instance as Node3D
	_external_model.name = "ImportedRealisticCharacter"
	_external_model.scale = Vector3.ONE * float(app.get("model_scale", 1.0))
	if app.has("model_rotation_y"):
		_external_model.rotation.y = float(app.get("model_rotation_y", 0.0))
	add_child(_external_model)
	_apply_external_appearance(_external_model, app)
	_target_skeleton = _find_skeleton(_external_model)
	_external_animation_player = _find_animation_player(_external_model)
	_setup_animation_retarget()
	if _external_animation_player != null:
		_ensure_external_loops(_external_animation_player)
		_play_external_animation("Idle")
	print("[FANSTAR] Gerçekçi GLB karakter yüklendi: " + model_path)
	return true

func _apply_external_appearance(root: Node, app: Dictionary) -> void:
	var hair_color := Color.html(str(app.get("hair_color", "#1C1917")))
	var eye_color := Color.html(str(app.get("eye_color", "#3B2F2F")))
	var outfit_color := Color.html(str(app.get("outfit_color", "#1E293B")))
	_apply_external_materials_recursive(root, hair_color, eye_color, outfit_color)

func _apply_external_materials_recursive(node: Node, hair_color: Color, eye_color: Color, outfit_color: Color) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		var mesh_name := mesh_node.name.to_lower()
		var source_material: Material = mesh_node.get_surface_override_material(0)
		if source_material == null and mesh_node.mesh != null and mesh_node.mesh.get_surface_count() > 0:
			source_material = mesh_node.mesh.surface_get_material(0)
		if source_material is StandardMaterial3D:
			var material := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
			if mesh_name.contains("eyebrow") or mesh_name.contains("hair"):
				material.albedo_color = hair_color
			elif mesh_name.contains("eye"):
				material.albedo_color = eye_color
			else:
				material.albedo_color = Color.WHITE.lerp(outfit_color, 0.22)
			mesh_node.set_surface_override_material(0, material)
	for child in node.get_children():
		_apply_external_materials_recursive(child, hair_color, eye_color, outfit_color)

func _ensure_external_loops(anim_player: AnimationPlayer) -> void:
	for anim_name in anim_player.get_animation_list():
		var lower := str(anim_name).to_lower()
		if lower.contains("idle") or lower.contains("walk") or lower.contains("run") or lower.contains("sit"):
			var anim := anim_player.get_animation(anim_name)
			if anim != null:
				anim.loop_mode = Animation.LOOP_LINEAR


func _clear_animation_retarget() -> void:
	if is_instance_valid(_animation_source):
		_animation_source.queue_free()
	_animation_source = null
	_source_skeleton = null
	_target_skeleton = null
	_source_animation_player = null
	_retarget_pairs.clear()
	_retarget_animation_name = ""
	_retarget_ready = false

func _find_skeleton(root: Node) -> Skeleton3D:
	if root is Skeleton3D:
		return root as Skeleton3D
	for child in root.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _setup_animation_retarget() -> void:
	if _target_skeleton == null:
		push_warning("[FANSTAR] Target Skeleton3D bulunamadı.")
		return
	var library_path := "res://assets/animations/quaternius/universal-animation-library/AnimationLibrary_Godot_Standard.gltf"
	if not ResourceLoader.exists(library_path):
		push_warning("[FANSTAR] Quaternius animasyon kütüphanesi bulunamadı.")
		return
	var packed := load(library_path) as PackedScene
	if packed == null:
		push_warning("[FANSTAR] Animasyon kaynağı PackedScene olarak yüklenemedi.")
		return
	_animation_source = packed.instantiate() as Node3D
	if _animation_source == null:
		push_warning("[FANSTAR] Animasyon kaynağının kökü Node3D değil.")
		return
	_animation_source.name = "FANSTAR_AnimationSource"
	_animation_source.visible = false
	add_child(_animation_source)
	_source_skeleton = _find_skeleton(_animation_source)
	_source_animation_player = _find_animation_player(_animation_source)
	if _source_skeleton == null or _source_animation_player == null:
		push_warning("[FANSTAR] Kaynak Skeleton3D veya AnimationPlayer bulunamadı.")
		return
	# Retarget kaynağını manuel ilerlet: oyuncu ve karakter oluşturucu aynı
	# animasyon zamanlamasını kullanır; poz kopyalanmadan önce kare kesin uygulanır.
	_source_animation_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_build_retarget_pairs()
	_retarget_ready = _retarget_pairs.size() >= 12
	if _retarget_ready:
		print("[FANSTAR] Humanoid retarget hazır: %d kemik." % _retarget_pairs.size())
		_play_retarget_animation("Idle_Loop")
	else:
		push_warning("[FANSTAR] Retarget eşleşmesi yetersiz: %d kemik." % _retarget_pairs.size())

func _build_retarget_pairs() -> void:
	_retarget_pairs.clear()
	# Quaternius Universal Animation rig -> Quaternius Universal Base character rig.
	# Keep source and target names separate: the animation rig uses DEF-* while
	# the character mesh uses pelvis/spine_01/upperarm_l naming.
	var bone_map := [
		["root", "root"],
		["DEF-hips", "pelvis"],
		["DEF-spine.001", "spine_01"],
		["DEF-spine.002", "spine_02"],
		["DEF-spine.003", "spine_03"],
		["DEF-neck", "neck_01"],
		["DEF-head", "Head"],
		["DEF-shoulder.L", "clavicle_l"],
		["DEF-upper_arm.L", "upperarm_l"],
		["DEF-forearm.L", "lowerarm_l"],
		["DEF-hand.L", "hand_l"],
		["DEF-shoulder.R", "clavicle_r"],
		["DEF-upper_arm.R", "upperarm_r"],
		["DEF-forearm.R", "lowerarm_r"],
		["DEF-hand.R", "hand_r"],
		["DEF-thigh.L", "thigh_l"],
		["DEF-shin.L", "calf_l"],
		["DEF-foot.L", "foot_l"],
		["DEF-thigh.R", "thigh_r"],
		["DEF-shin.R", "calf_r"],
		["DEF-foot.R", "foot_r"],
		["DEF-f_index.01.L", "index_01_l"],
		["DEF-f_index.02.L", "index_02_l"],
		["DEF-f_index.03.L", "index_03_l"],
		["DEF-f_middle.01.L", "middle_01_l"],
		["DEF-f_middle.02.L", "middle_02_l"],
		["DEF-f_middle.03.L", "middle_03_l"],
		["DEF-f_ring.01.L", "ring_01_l"],
		["DEF-f_ring.02.L", "ring_02_l"],
		["DEF-f_ring.03.L", "ring_03_l"],
		["DEF-f_pinky.01.L", "pinky_01_l"],
		["DEF-f_pinky.02.L", "pinky_02_l"],
		["DEF-f_pinky.03.L", "pinky_03_l"],
		["DEF-thumb.01.L", "thumb_01_l"],
		["DEF-thumb.02.L", "thumb_02_l"],
		["DEF-thumb.03.L", "thumb_03_l"],
		["DEF-f_index.01.R", "index_01_r"],
		["DEF-f_index.02.R", "index_02_r"],
		["DEF-f_index.03.R", "index_03_r"],
		["DEF-f_middle.01.R", "middle_01_r"],
		["DEF-f_middle.02.R", "middle_02_r"],
		["DEF-f_middle.03.R", "middle_03_r"],
		["DEF-f_ring.01.R", "ring_01_r"],
		["DEF-f_ring.02.R", "ring_02_r"],
		["DEF-f_ring.03.R", "ring_03_r"],
		["DEF-f_pinky.01.R", "pinky_01_r"],
		["DEF-f_pinky.02.R", "pinky_02_r"],
		["DEF-f_pinky.03.R", "pinky_03_r"],
		["DEF-thumb.01.R", "thumb_01_r"],
		["DEF-thumb.02.R", "thumb_02_r"],
		["DEF-thumb.03.R", "thumb_03_r"]
	]
	for pair in bone_map:
		var source_idx := _source_skeleton.find_bone(pair[0])
		var target_idx := _target_skeleton.find_bone(pair[1])
		if source_idx >= 0 and target_idx >= 0:
			_retarget_pairs.append(Vector2i(source_idx, target_idx))

func _play_retarget_animation(preferred_name: String) -> void:
	if _source_animation_player == null:
		return
	var selected := ""
	for animation_name in _source_animation_player.get_animation_list():
		if str(animation_name).to_lower().contains(preferred_name.to_lower()):
			selected = str(animation_name)
			break
	if selected.is_empty():
		return
	if selected != _retarget_animation_name:
		_source_animation_player.play(selected, 0.18)
		_retarget_animation_name = selected

func _apply_retarget_pose(delta: float) -> void:
	if not _retarget_ready or _source_skeleton == null or _target_skeleton == null or _source_animation_player == null:
		return
	# The animation source is deliberately MANUAL: advance it exactly once per
	# character update, then copy local bone pose rotations onto the matching rig.
	_source_animation_player.advance(delta)
	_source_skeleton.force_update_all_bone_transforms()
	for pair in _retarget_pairs:
		var source_idx := pair.x
		var target_idx := pair.y
		# Animation tracks store local pose rotations. Copying global transforms
		# across two differently-sized skeletons can preserve a T-pose; local
		# rotations keep each target bone's own rest pose and skin binding.
		_target_skeleton.set_bone_pose_rotation(
			target_idx,
			_source_skeleton.get_bone_pose_rotation(source_idx)
		)
	# Transfer root/hip translation only as a small vertical offset. Character
	# locomotion remains controlled by the player controller, not root motion.
	_target_skeleton.force_update_all_bone_transforms()

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _play_external_animation(preferred_name: String) -> void:
	if _external_animation_player == null:
		return
	var wanted := preferred_name.to_lower()
	var animations := _external_animation_player.get_animation_list()
	var selected := ""
	for animation_name in animations:
		if str(animation_name).to_lower() == wanted:
			selected = str(animation_name)
			break
	if selected.is_empty():
		for animation_name in animations:
			if str(animation_name).to_lower().begins_with(wanted):
				selected = str(animation_name)
				break
	if selected.is_empty():
		for animation_name in animations:
			if str(animation_name).to_lower().contains(wanted):
				selected = str(animation_name)
				break
	if selected.is_empty() and preferred_name != "Idle":
		for animation_name in animations:
			if str(animation_name).to_lower().contains("idle"):
				selected = str(animation_name)
				break
	if not selected.is_empty() and selected != _external_animation_name:
		_external_animation_player.play(selected, 0.18)
		_external_animation_name = selected

func _build_arm(side: float, shoulder_w: float, outfit_style: String, outfit_mat: StandardMaterial3D, trim_mat: StandardMaterial3D, skin_mat: StandardMaterial3D) -> Array[Node3D]:
	var arm_pivot := Node3D.new()
	arm_pivot.position = Vector3(side * (shoulder_w * 0.49), 1.405, 0)

	var shoulder := _make_sphere(0.045, outfit_mat)
	arm_pivot.add_child(shoulder)

	var upper_arm := _make_cylinder(0.044, 0.036, 0.24, outfit_mat)
	upper_arm.position = Vector3(0, -0.12, 0)
	arm_pivot.add_child(upper_arm)

	var forearm_pivot := Node3D.new()
	forearm_pivot.position = Vector3(0, -0.24, 0)
	arm_pivot.add_child(forearm_pivot)

	var fore_mat := skin_mat if outfit_style == "tshirt" else outfit_mat
	var elbow := _make_sphere(0.0355, fore_mat)
	forearm_pivot.add_child(elbow)

	var forearm := _make_cylinder(0.0355, 0.026, 0.22, fore_mat)
	forearm.position = Vector3(0, -0.11, 0)
	forearm_pivot.add_child(forearm)

	if outfit_style != "tshirt":
		var cuff := _make_cylinder(0.028, 0.027, 0.028, trim_mat)
		cuff.position = Vector3(0, -0.21, 0)
		forearm_pivot.add_child(cuff)

	var palm := _make_box(Vector3(0.030, 0.058, 0.046), skin_mat)
	palm.position = Vector3(0, -0.248, -0.004)
	forearm_pivot.add_child(palm)

	var fingers := _make_box(Vector3(0.024, 0.042, 0.038), skin_mat)
	fingers.position = Vector3(side * -0.003, -0.288, -0.006)
	forearm_pivot.add_child(fingers)

	return [arm_pivot, forearm_pivot]

func _build_leg(side: float, pants_mat: StandardMaterial3D, shoe_mat: StandardMaterial3D, sole_mat: StandardMaterial3D, outsole_mat: StandardMaterial3D) -> Array[Node3D]:
	var leg_pivot := Node3D.new()
	leg_pivot.position = Vector3(side * 0.088, 0.85, 0)

	var thigh := _make_cylinder(0.072, 0.052, 0.42, pants_mat)
	thigh.position = Vector3(0, -0.21, 0)
	leg_pivot.add_child(thigh)

	var shin_pivot := Node3D.new()
	shin_pivot.position = Vector3(0, -0.42, 0)
	leg_pivot.add_child(shin_pivot)

	var knee := _make_sphere(0.0515, pants_mat)
	shin_pivot.add_child(knee)

	var shin := _make_cylinder(0.0515, 0.038, 0.36, pants_mat)
	shin.position = Vector3(0, -0.18, 0)
	shin_pivot.add_child(shin)

	var upper := _make_box(Vector3(0.086, 0.058, 0.135), shoe_mat)
	upper.position = Vector3(0, -0.368, -0.014)
	shin_pivot.add_child(upper)

	var toe := _make_sphere(0.043, shoe_mat)
	toe.scale = Vector3(1.0, 0.62, 1.32)
	toe.position = Vector3(0, -0.378, -0.082)
	shin_pivot.add_child(toe)

	var midsole := _make_box(Vector3(0.092, 0.02, 0.198), sole_mat)
	midsole.position = Vector3(0, -0.404, -0.038)
	shin_pivot.add_child(midsole)

	var outsole := _make_box(Vector3(0.094, 0.012, 0.202), outsole_mat)
	outsole.position = Vector3(0, -0.418, -0.038)
	shin_pivot.add_child(outsole)

	return [leg_pivot, shin_pivot]

func animate_pose(delta: float, speed: float, is_sprinting: bool, is_sitting: bool) -> void:
	_elapsed += delta
	_expression_elapsed += delta
	if _expression_timer > 0.0:
		_expression_timer -= delta
		if _expression_timer <= 0.0:
			_expression = _base_expression
			_expression_elapsed = 0.0

	if _retarget_ready:
		var desired_retarget := "Idle_Loop"
		if is_sitting:
			desired_retarget = "Sitting_Idle_Loop"
		elif speed > 0.15:
			desired_retarget = "Sprint_Loop" if is_sprinting else "Walk_Loop"
		_play_retarget_animation(desired_retarget)
		_apply_retarget_pose(delta)
		return
	if _external_animation_player != null:
		var desired := "Idle"
		if is_sitting:
			desired = "Sit"
		elif speed > 0.15:
			desired = "Run" if is_sprinting else "Walk"
		_play_external_animation(desired)
		return
	if _external_model != null:
		# Temporary responsive motion while the full retargeted animation set is integrated.
		var moving := speed > 0.15 and not is_sitting
		if moving:
			_walk_phase += delta * (12.0 if is_sprinting else 8.0)
		var target_bob := absf(sin(_walk_phase)) * (0.035 if moving else 0.0)
		if is_sitting:
			target_bob = -0.22
		_external_model.position.y = lerpf(_external_model.position.y, target_bob, 1.0 - exp(-10.0 * delta))
		var target_lean := -0.07 if moving else 0.0
		_external_model.rotation.x = lerpf(_external_model.rotation.x, target_lean, 1.0 - exp(-8.0 * delta))
		return
	if body_pivot == null:
		return

	var damp := 1.0 - exp(-12.0 * delta)
	_animate_face_expression(damp)

	if is_sitting:
		leg_l_pivot.rotation.x = lerp(leg_l_pivot.rotation.x, 1.35, damp)
		leg_r_pivot.rotation.x = lerp(leg_r_pivot.rotation.x, 1.35, damp)
		shin_l_pivot.rotation.x = lerp(shin_l_pivot.rotation.x, -1.3, damp)
		shin_r_pivot.rotation.x = lerp(shin_r_pivot.rotation.x, -1.3, damp)
		arm_l_pivot.rotation.x = lerp(arm_l_pivot.rotation.x, 0.45, damp)
		arm_r_pivot.rotation.x = lerp(arm_r_pivot.rotation.x, 0.45, damp)
		body_pivot.position.y = lerp(body_pivot.position.y, -0.32, damp)
		return

	var moving := speed > 0.15
	if moving:
		_walk_phase += delta * (12.0 if is_sprinting else 8.2)
	var swing := sin(_walk_phase) * (0.65 if is_sprinting else 0.42) if moving else 0.0

	leg_l_pivot.rotation.x = lerp(leg_l_pivot.rotation.x, swing, damp)
	leg_r_pivot.rotation.x = lerp(leg_r_pivot.rotation.x, -swing, damp)
	var l_knee := -maxf(0.0, -cos(_walk_phase)) * (0.75 if is_sprinting else 0.45) if moving else -0.03
	var r_knee := -maxf(0.0, cos(_walk_phase)) * (0.75 if is_sprinting else 0.45) if moving else -0.03
	shin_l_pivot.rotation.x = lerp(shin_l_pivot.rotation.x, l_knee, damp)
	shin_r_pivot.rotation.x = lerp(shin_r_pivot.rotation.x, r_knee, damp)

	var cheer_pulse := sin((_expression_elapsed / 1.5) * PI) if (not moving and _expression == "excited" and _expression_elapsed < 1.5) else 0.0
	arm_l_pivot.rotation.x = lerp(arm_l_pivot.rotation.x, -swing * 0.78 + cheer_pulse * 0.65, damp)
	arm_r_pivot.rotation.x = lerp(arm_r_pivot.rotation.x, swing * 0.78 + cheer_pulse * 1.1, damp)
	var l_elbow := (0.26 + maxf(0.0, -swing) * 0.4) if moving else (0.12 + cheer_pulse * 0.7)
	var r_elbow := (0.26 + maxf(0.0, swing) * 0.4) if moving else (0.12 + cheer_pulse * 0.9)
	forearm_l_pivot.rotation.x = lerp(forearm_l_pivot.rotation.x, l_elbow, damp)
	forearm_r_pivot.rotation.x = lerp(forearm_r_pivot.rotation.x, r_elbow, damp)

	var bob := absf(sin(_walk_phase)) * 0.04 if moving else sin(_elapsed * (1.4 if _expression == "tired" else 2.1)) * 0.006
	if not moving and _expression == "excited":
		bob += absf(sin(_elapsed * 5.0)) * 0.018
	body_pivot.position.y = lerp(body_pivot.position.y, bob, damp)

	if head_pivot != null:
		var head_pitch := 0.0
		var head_yaw := sin(_elapsed * 0.8) * 0.04
		if _expression == "excited":
			head_pitch = 0.08 + sin(_elapsed * 4.5) * 0.03
		elif _expression == "happy":
			head_pitch = 0.04
		elif _expression == "sad":
			head_pitch = -0.18
			var fade := maxf(0.0, 1.0 - _expression_elapsed / 1.8)
			head_yaw = sin(_expression_elapsed * 6.5) * 0.12 * fade
		elif _expression == "tired":
			head_pitch = -0.13 + sin(_elapsed * 1.4) * 0.03
		elif _expression == "focused":
			head_pitch = -0.05
			head_yaw = 0.0
		head_pivot.rotation.x = lerp(head_pivot.rotation.x, head_pitch, damp)
		head_pivot.rotation.y = lerp(head_pivot.rotation.y, head_yaw, damp)

	var blink_interval := 2.6 if _expression == "tired" else 3.8
	var cycle := fmod(_elapsed, blink_interval)
	var blink_start := blink_interval - 0.16
	var blink_amt := sin(((cycle - blink_start) / 0.16) * PI) if cycle > blink_start else 0.0
	var base_lid := 0.28 if _expression == "excited" else (0.34 if _expression == "happy" else (0.45 if _expression == "focused" else (0.58 if _expression == "sad" else (0.72 if _expression == "tired" else 0.36))))
	for lid in _eyelids:
		lid.scale.y = lerpf(base_lid, 0.95, blink_amt)

func _animate_face_expression(damp: float) -> void:
	var brow_y := 0.0395
	var brow_rot := -0.06
	if _expression == "excited":
		brow_y = 0.045
		brow_rot = -0.12
	elif _expression == "happy":
		brow_y = 0.043
		brow_rot = -0.09
	elif _expression == "sad":
		brow_y = 0.0405
		brow_rot = 0.18
	elif _expression == "tired":
		brow_y = 0.0365
		brow_rot = 0.04
	elif _expression == "focused":
		brow_y = 0.037
		brow_rot = -0.18

	for idx in range(_brows.size()):
		var side := -1.0 if idx == 0 else 1.0
		var brow := _brows[idx]
		brow.position.y = lerp(brow.position.y, brow_y, damp)
		brow.rotation.z = lerp(brow.rotation.z, side * brow_rot, damp)

	if _upper_lip != null and _lower_lip != null:
		var lip_w := 1.15
		var lower_y := -0.056
		if _expression == "excited":
			lip_w = 1.48
			lower_y = -0.064
		elif _expression == "happy":
			lip_w = 1.38
			lower_y = -0.057
		elif _expression == "sad":
			lip_w = 0.95
			lower_y = -0.059
		elif _expression == "tired":
			lip_w = 0.98
			lower_y = -0.060
		_upper_lip.scale.x = lerp(_upper_lip.scale.x, lip_w, damp)
		_lower_lip.scale.x = lerp(_lower_lip.scale.x, lip_w * 0.9, damp)
		_lower_lip.position.y = lerp(_lower_lip.position.y, lower_y, damp)

func _make_mat(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

func _make_cylinder(top_r: float, bot_r: float, h: float, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_r
	cyl.bottom_radius = bot_r
	cyl.height = h
	cyl.radial_segments = 16
	mi.mesh = cyl
	mi.material_override = mat
	return mi

func _make_sphere(r: float, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = r
	sph.height = r * 2.0
	sph.radial_segments = 16
	sph.rings = 12
	mi.mesh = sph
	mi.material_override = mat
	return mi

func _make_box(sz: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = sz
	mi.mesh = box
	mi.material_override = mat
	return mi
