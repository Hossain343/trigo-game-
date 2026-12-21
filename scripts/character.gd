extends CharacterBody3D
class_name TriathleteCharacter
## Triathlete character built from reference photo.
## Preserves: yellow swim cap with orange stripes, black goggles,
## short dark beard, tanned athletic build, black/red trisuit with TRI text,
## race bib, sports watch on left wrist, tattoo on left upper arm.
##
## Usage in Godot 4:
##   1. Instance scenes/Character.tscn in your level
##   2. Optionally call set_animation_mode("run") / ("idle") / ("swim_exit")
##   3. Optionally call set_race_number("5") to change bib number

# --- Customization (editable in Inspector) ---
@export var skin_color: Color = Color(0.78, 0.53, 0.36, 1.0)  # tanned skin from photo
@export var cap_color: Color = Color(0.95, 0.78, 0.20, 1.0)   # yellow swim cap
@export var cap_stripe_color: Color = Color(0.95, 0.45, 0.10, 1.0)
@export var suit_color: Color = Color(0.05, 0.05, 0.06, 1.0)  # black trisuit
@export var suit_accent_color: Color = Color(0.75, 0.12, 0.14, 1.0)  # red side panels
@export var beard_color: Color = Color(0.08, 0.05, 0.04, 1.0)
@export var goggle_color: Color = Color(0.02, 0.02, 0.02, 1.0)
@export var has_beard: bool = true
@export var has_goggles: bool = true
@export var has_watch: bool = true
@export var has_tattoo: bool = true
@export var show_bib: bool = true
@export var race_number: String = "5"
@export var animation_mode: String = "idle"  # idle | run | swim_exit

# --- Internal nodes (built procedurally for full detail) ---
var hips: Node3D
var torso: Node3D
var head: Node3D
var arm_l_shoulder: Node3D
var arm_l_elbow: Node3D
var arm_r_shoulder: Node3D
var arm_r_elbow: Node3D
var leg_l_hip: Node3D
var leg_l_knee: Node3D
var leg_r_hip: Node3D
var leg_r_knee: Node3D
var bib_label: Label3D
var tri_label: Label3D
var _time: float = 0.0
var _run_speed: float = 8.0

func _ready() -> void:
	build_character()

func build_character() -> void:
	# Clear previous build if re-built
	for child in get_children():
		child.queue_free()

	# Materials
	var skin_mat := _make_material(skin_color, 0.55, 0.0)
	var skin_dark_mat := _make_material(skin_color.darkened(0.15), 0.6, 0.0)
	var cap_mat := _make_material(cap_color, 0.35, 0.1)
	var cap_stripe_mat := _make_material(cap_stripe_color, 0.35, 0.1)
	var suit_mat := _make_material(suit_color, 0.7, 0.0)
	var suit_accent_mat := _make_material(suit_accent_color, 0.7, 0.0)
	var beard_mat := _make_material(beard_color, 0.9, 0.0)
	var goggle_mat := _make_material(goggle_color, 0.25, 0.6)
	var black_mat := _make_material(Color(0.03, 0.03, 0.03), 0.5, 0.2)
	var white_mat := _make_material(Color(0.95, 0.95, 0.95), 0.6, 0.0)
	var tattoo_mat := _make_material(Color(0.05, 0.05, 0.08, 0.9), 0.8, 0.0)
	var shoe_mat := _make_material(Color(0.08, 0.08, 0.09), 0.6, 0.0)

	# Try to load generated textures (optional, falls back to colors)
	var trisuit_tex: Texture2D = load("res://assets/textures/trisuit_front.png")
	var cap_tex: Texture2D = load("res://assets/textures/swim_cap.png")
	var suit_tex_mat: StandardMaterial3D = suit_mat
	if trisuit_tex != null:
		suit_tex_mat = _make_material(Color.WHITE, 0.7, 0.0, trisuit_tex)
	var cap_tex_mat: StandardMaterial3D = cap_mat
	if cap_tex != null:
		cap_tex_mat = _make_material(Color.WHITE, 0.35, 0.1, cap_tex)

	# ===== HIPS / PELVIS =====
	hips = Node3D.new()
	hips.name = "Hips"
	hips.position = Vector3(0, 1.02, 0)
	add_child(hips)

	# Pelvis (tri shorts - black)
	var pelvis_mesh := BoxMesh.new()
	pelvis_mesh.size = Vector3(0.34, 0.22, 0.22)
	_add_mesh(hips, pelvis_mesh, suit_mat, Vector3(0, 0.02, 0))

	# ===== TORSO =====
	torso = Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0, 0.10, 0)
	hips.add_child(torso)

	# Chest - athletic, slightly tapered capsule
	var chest_mesh := CapsuleMesh.new()
	chest_mesh.radius = 0.19
	chest_mesh.height = 0.55
	var chest := _add_mesh(torso, chest_mesh, suit_tex_mat, Vector3(0, 0.28, 0))
	chest.scale = Vector3(1.25, 1.0, 0.75)

	# Red side panels (left & right) - signature trisuit detail
	for side in [-1.0, 1.0]:
		var panel_mesh := BoxMesh.new()
		panel_mesh.size = Vector3(0.06, 0.42, 0.20)
		_add_mesh(torso, panel_mesh, suit_accent_mat, Vector3(side * 0.20, 0.26, 0))

	# Shoulders (muscular deltoids)
	for side in [-1.0, 1.0]:
		var shoulder_mesh := SphereMesh.new()
		shoulder_mesh.radius = 0.085
		shoulder_mesh.height = 0.17
		_add_mesh(torso, shoulder_mesh, skin_mat, Vector3(side * 0.26, 0.48, 0))

	# Neck
	var neck_mesh := CylinderMesh.new()
	neck_mesh.top_radius = 0.055
	neck_mesh.bottom_radius = 0.065
	neck_mesh.height = 0.10
	_add_mesh(torso, neck_mesh, skin_mat, Vector3(0, 0.56, 0))

	# Chest bib plane (front)
	if show_bib:
		var bib_mesh := PlaneMesh.new()
		bib_mesh.size = Vector2(0.16, 0.16)
		var bib := _add_mesh(torso, bib_mesh, white_mat, Vector3(0, 0.38, 0.155))
		bib.rotation_degrees = Vector3(0, 0, 0)

		# Race number label
		bib_label = Label3D.new()
		bib_label.name = "RaceNumber"
		bib_label.text = race_number
		bib_label.font_size = 64
		bib_label.pixel_size = 0.0012
		bib_label.modulate = Color(0.05, 0.05, 0.05)
		bib_label.position = Vector3(0, 0.38, 0.165)
		torso.add_child(bib_label)

	# TRI text on chest (like photo)
	tri_label = Label3D.new()
	tri_label.name = "TriText"
	tri_label.text = "TRI"
	tri_label.font_size = 96
	tri_label.pixel_size = 0.001
	tri_label.modulate = Color(0.95, 0.95, 0.95)
	tri_label.position = Vector3(0, 0.22, 0.16)
	torso.add_child(tri_label)

	# ===== HEAD =====
	head = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.66, 0)
	torso.add_child(head)

	# Skull
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.115
	head_mesh.height = 0.23
	head_mesh.radial_segments = 32
	head_mesh.rings = 16
	_add_mesh(head, head_mesh, skin_mat, Vector3(0, 0.06, 0))

	# Jaw / chin (slightly narrower)
	var jaw_mesh := SphereMesh.new()
	jaw_mesh.radius = 0.09
	jaw_mesh.height = 0.18
	var jaw := _add_mesh(head, jaw_mesh, skin_mat, Vector3(0, -0.01, 0.02))
	jaw.scale = Vector3(0.9, 0.8, 0.9)

	# Nose
	var nose_mesh := BoxMesh.new()
	nose_mesh.size = Vector3(0.03, 0.045, 0.035)
	_add_mesh(head, nose_mesh, skin_dark_mat, Vector3(0, 0.04, 0.115))

	# Ears
	for side in [-1.0, 1.0]:
		var ear_mesh := SphereMesh.new()
		ear_mesh.radius = 0.025
		ear_mesh.height = 0.05
		_add_mesh(head, ear_mesh, skin_mat, Vector3(side * 0.115, 0.05, 0))

	# Eyebrows
	for side in [-1.0, 1.0]:
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.045, 0.012, 0.015)
		_add_mesh(head, brow_mesh, beard_mat, Vector3(side * 0.045, 0.105, 0.105))

	# Eyes (small dark spheres behind goggles)
	for side in [-1.0, 1.0]:
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.014
		eye_mesh.height = 0.028
		_add_mesh(head, eye_mesh, black_mat, Vector3(side * 0.045, 0.085, 0.105))

	# Beard + mustache (short dark beard from photo)
	if has_beard:
		var beard_mesh := SphereMesh.new()
		beard_mesh.radius = 0.095
		beard_mesh.height = 0.19
		var beard := _add_mesh(head, beard_mesh, beard_mat, Vector3(0, -0.025, 0.035))
		beard.scale = Vector3(1.0, 0.75, 0.85)
		# Mustache
		var stache_mesh := BoxMesh.new()
		stache_mesh.size = Vector3(0.07, 0.018, 0.02)
		_add_mesh(head, stache_mesh, beard_mat, Vector3(0, 0.015, 0.115))

	# Swim cap (yellow, covers top/back of head)
	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 0.122
	cap_mesh.height = 0.244
	cap_mesh.radial_segments = 32
	cap_mesh.rings = 16
	var cap := _add_mesh(head, cap_mesh, cap_tex_mat, Vector3(0, 0.085, -0.01))
	cap.scale = Vector3(1.0, 0.85, 1.0)
	# Cap stripes (orange curved bands)
	for i in range(3):
		var stripe_mesh := TorusMesh.new()
		stripe_mesh.inner_radius = 0.115 + float(i) * 0.002
		stripe_mesh.outer_radius = 0.122 + float(i) * 0.002
		var stripe := _add_mesh(head, stripe_mesh, cap_stripe_mat, Vector3(0, 0.10 + float(i) * 0.02, -0.01))
		stripe.rotation_degrees = Vector3(90, 0, 0)

	# Goggles (black, with strap)
	if has_goggles:
		for side in [-1.0, 1.0]:
			var lens_mesh := CylinderMesh.new()
			lens_mesh.top_radius = 0.032
			lens_mesh.bottom_radius = 0.032
			lens_mesh.height = 0.02
			var lens := _add_mesh(head, lens_mesh, goggle_mat, Vector3(side * 0.048, 0.085, 0.108))
			lens.rotation_degrees = Vector3(90, 0, 0)
			# Lens frame
			var frame_mesh := TorusMesh.new()
			frame_mesh.inner_radius = 0.028
			frame_mesh.outer_radius = 0.036
			var frame := _add_mesh(head, frame_mesh, black_mat, Vector3(side * 0.048, 0.085, 0.112))
			frame.rotation_degrees = Vector3(0, 0, 0)
		# Bridge
		var bridge_mesh := BoxMesh.new()
		bridge_mesh.size = Vector3(0.03, 0.012, 0.015)
		_add_mesh(head, bridge_mesh, black_mat, Vector3(0, 0.085, 0.11))
		# Strap around head
		var strap_mesh := TorusMesh.new()
		strap_mesh.inner_radius = 0.115
		strap_mesh.outer_radius = 0.122
		var strap := _add_mesh(head, strap_mesh, black_mat, Vector3(0, 0.085, 0))
		strap.rotation_degrees = Vector3(90, 0, 0)
		strap.scale = Vector3(1.0, 1.0, 0.9)

	# ===== ARMS =====
	arm_l_shoulder = _build_arm("ArmL", Vector3(-0.28, 0.48, 0), skin_mat, skin_dark_mat, black_mat, tattoo_mat, true)
	arm_r_shoulder = _build_arm("ArmR", Vector3(0.28, 0.48, 0), skin_mat, skin_dark_mat, black_mat, tattoo_mat, false)

	# ===== LEGS =====
	leg_l_hip = _build_leg("LegL", Vector3(-0.11, -0.08, 0), skin_mat, suit_mat, shoe_mat)
	leg_r_hip = _build_leg("LegR", Vector3(0.11, -0.08, 0), skin_mat, suit_mat, shoe_mat)

	# Collision (simple capsule for gameplay)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.7
	collision.shape = shape
	collision.position = Vector3(0, 0.9, 0)
	add_child(collision)

func _build_arm(arm_name: String, shoulder_pos: Vector3, skin_mat: Material, skin_dark_mat: Material, black_mat: Material, tattoo_mat: Material, is_left: bool) -> Node3D:
	var shoulder := Node3D.new()
	shoulder.name = arm_name + "_Shoulder"
	shoulder.position = shoulder_pos
	torso.add_child(shoulder)

	# Upper arm (muscular)
	var upper_mesh := CapsuleMesh.new()
	upper_mesh.radius = 0.055
	upper_mesh.height = 0.30
	var upper := _add_mesh(shoulder, upper_mesh, skin_mat, Vector3(0, -0.15, 0))
	upper.rotation_degrees = Vector3(0, 0, 8 if is_left else -8)

	# Tattoo on left upper arm (from photo)
	if is_left and has_tattoo:
		var tattoo_mesh := PlaneMesh.new()
		tattoo_mesh.size = Vector2(0.05, 0.08)
		var tattoo := _add_mesh(shoulder, tattoo_mesh, tattoo_mat, Vector3(-0.055, -0.14, 0.02))
		tattoo.rotation_degrees = Vector3(0, -90, 0)

	# Elbow
	var elbow := Node3D.new()
	elbow.name = arm_name + "_Elbow"
	elbow.position = Vector3(0, -0.30, 0)
	shoulder.add_child(elbow)

	# Forearm
	var fore_mesh := CapsuleMesh.new()
	fore_mesh.radius = 0.045
	fore_mesh.height = 0.28
	_add_mesh(elbow, fore_mesh, skin_mat, Vector3(0, -0.14, 0))

	# Hand
	var hand_mesh := SphereMesh.new()
	hand_mesh.radius = 0.045
	hand_mesh.height = 0.09
	var hand := _add_mesh(elbow, hand_mesh, skin_dark_mat, Vector3(0, -0.30, 0))
	hand.scale = Vector3(0.8, 1.2, 0.9)

	# Sports watch on left wrist (from photo)
	if is_left and has_watch:
		var watch_mesh := CylinderMesh.new()
		watch_mesh.top_radius = 0.055
		watch_mesh.bottom_radius = 0.055
		watch_mesh.height = 0.035
		_add_mesh(elbow, watch_mesh, black_mat, Vector3(0, -0.24, 0))
		var face_mesh := CylinderMesh.new()
		face_mesh.top_radius = 0.04
		face_mesh.bottom_radius = 0.04
		face_mesh.height = 0.04
		_add_mesh(elbow, face_mesh, _make_material(Color(0.15, 0.15, 0.18), 0.3, 0.5), Vector3(0, -0.24, 0))

	return shoulder

func _build_leg(leg_name: String, hip_pos: Vector3, skin_mat: Material, suit_mat: Material, shoe_mat: Material) -> Node3D:
	var hip := Node3D.new()
	hip.name = leg_name + "_Hip"
	hip.position = hip_pos
	hips.add_child(hip)

	# Thigh (upper part in tri shorts black, lower skin)
	var thigh_mesh := CapsuleMesh.new()
	thigh_mesh.radius = 0.075
	thigh_mesh.height = 0.42
	_add_mesh(hip, thigh_mesh, skin_mat, Vector3(0, -0.21, 0))
	# Shorts cuff
	var cuff_mesh := CylinderMesh.new()
	cuff_mesh.top_radius = 0.078
	cuff_mesh.bottom_radius = 0.078
	cuff_mesh.height = 0.12
	_add_mesh(hip, cuff_mesh, suit_mat, Vector3(0, -0.08, 0))

	# Knee
	var knee := Node3D.new()
	knee.name = leg_name + "_Knee"
	knee.position = Vector3(0, -0.42, 0)
	hip.add_child(knee)

	# Shin
	var shin_mesh := CapsuleMesh.new()
	shin_mesh.radius = 0.055
	shin_mesh.height = 0.40
	_add_mesh(knee, shin_mesh, skin_mat, Vector3(0, -0.20, 0))

	# Foot (running shoe / barefoot in water exit - dark shoe)
	var foot_mesh := BoxMesh.new()
	foot_mesh.size = Vector3(0.09, 0.06, 0.24)
	_add_mesh(knee, foot_mesh, shoe_mat, Vector3(0, -0.42, 0.05))

	return hip

# --- Helpers ---
func _make_material(color: Color, roughness: float, metallic: float, texture: Texture2D = null) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	if texture != null:
		mat.albedo_texture = texture
	return mat

func _add_mesh(parent: Node, mesh: Mesh, material: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	if material != null:
		mi.material_override = material
	parent.add_child(mi)
	return mi

# --- Public API ---
func set_animation_mode(mode: String) -> void:
	animation_mode = mode

func set_race_number(num: String) -> void:
	race_number = num
	if bib_label != null:
		bib_label.text = num

func set_run_speed(speed: float) -> void:
	_run_speed = speed

# --- Animation ---
func _process(delta: float) -> void:
	_time += delta
	match animation_mode:
		"run":
			_animate_run()
		"swim_exit":
			_animate_swim_exit()
		_:
			_animate_idle()

func _animate_idle() -> void:
	var t := _time * 2.0
	# Breathing
	torso.position.y = 0.10 + sin(t) * 0.008
	torso.rotation_degrees.x = sin(t) * 1.5
	# Arms relaxed
	arm_l_shoulder.rotation_degrees = Vector3(sin(t * 0.5) * 4.0, 0, 8)
	arm_r_shoulder.rotation_degrees = Vector3(sin(t * 0.5 + PI) * 4.0, 0, -8)
	arm_l_elbow.rotation_degrees.x = -15 + sin(t) * 3.0
	arm_r_elbow.rotation_degrees.x = -15 + sin(t + PI) * 3.0
	# Legs still
	leg_l_hip.rotation_degrees = Vector3.ZERO
	leg_r_hip.rotation_degrees = Vector3.ZERO
	leg_l_knee.rotation_degrees = Vector3.ZERO
	leg_r_knee.rotation_degrees = Vector3.ZERO
	# Head slight look
	head.rotation_degrees.y = sin(_time * 0.4) * 8.0

func _animate_run() -> void:
	var t := _time * _run_speed
	var swing := 35.0
	# Torso lean + bob
	torso.rotation_degrees.x = 8.0 + sin(t * 2.0) * 2.0
	hips.position.y = 1.02 + abs(sin(t)) * 0.04
	# Arms opposite to legs
	arm_l_shoulder.rotation_degrees.x = sin(t) * swing
	arm_r_shoulder.rotation_degrees.x = sin(t + PI) * swing
	arm_l_elbow.rotation_degrees.x = -70 + sin(t + PI) * 15.0
	arm_r_elbow.rotation_degrees.x = -70 + sin(t) * 15.0
	# Legs
	leg_l_hip.rotation_degrees.x = sin(t + PI) * 40.0
	leg_r_hip.rotation_degrees.x = sin(t) * 40.0
	leg_l_knee.rotation_degrees.x = 30.0 + max(0.0, sin(t)) * 50.0
	leg_r_knee.rotation_degrees.x = 30.0 + max(0.0, sin(t + PI)) * 50.0
	# Head stable
	head.rotation_degrees.x = -8.0

func _animate_swim_exit() -> void:
	# Pose from reference photo: running out of water, one hand on chest
	var t := _time * 6.0
	hips.position.y = 1.02 + abs(sin(t)) * 0.05
	torso.rotation_degrees.x = 5.0
	# Left hand on chest (like photo), right arm swinging
	arm_l_shoulder.rotation_degrees = Vector3(-40, 0, 25)
	arm_l_elbow.rotation_degrees.x = -110
	arm_r_shoulder.rotation_degrees.x = sin(t) * 30.0
	arm_r_elbow.rotation_degrees.x = -40
	leg_l_hip.rotation_degrees.x = sin(t + PI) * 35.0
	leg_r_hip.rotation_degrees.x = sin(t) * 35.0
	leg_l_knee.rotation_degrees.x = 40.0
	leg_r_knee.rotation_degrees.x = 40.0
	head.rotation_degrees.x = -5.0
