extends CharacterBody3D
class_name TriathleteCharacter
## Triathlete character v2 — detailed rebuild from reference photo.
## Face: eyes with sclera/iris/pupil, eyelids, brows, nose bridge+tip+nostrils,
## lips + mouth line, ears, layered beard + mustache + sideburns.
## Body: pecs, abs, zipper, flush red side panels, muscular arms with fingers,
## quads/calves, shoes with sole. Swim cap + transparent goggles.
##
## Fixes v1 bugs: elbow/knee refs were Nil (crash in _animate_idle),
## bib plane faced up (white collar), TRI overlapped bib, side panels stuck out.

@export var skin_color: Color = Color(0.78, 0.53, 0.36, 1.0)
@export var skin_shadow_color: Color = Color(0.62, 0.40, 0.26, 1.0)
@export var lip_color: Color = Color(0.55, 0.32, 0.24, 1.0)
@export var eye_white_color: Color = Color(0.92, 0.90, 0.88, 1.0)
@export var iris_color: Color = Color(0.25, 0.15, 0.08, 1.0)
@export var cap_color: Color = Color(0.95, 0.78, 0.20, 1.0)
@export var cap_stripe_color: Color = Color(0.95, 0.45, 0.10, 1.0)
@export var suit_color: Color = Color(0.05, 0.05, 0.06, 1.0)
@export var suit_accent_color: Color = Color(0.78, 0.13, 0.15, 1.0)
@export var beard_color: Color = Color(0.07, 0.05, 0.04, 1.0)
@export var goggle_color: Color = Color(0.02, 0.02, 0.02, 1.0)
@export var has_beard: bool = true
@export var has_goggles: bool = true
@export var has_watch: bool = true
@export var has_tattoo: bool = true
@export var show_bib: bool = true
@export var race_number: String = "5"
@export var animation_mode: String = "idle"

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
	for child in get_children():
		remove_child(child)
		child.queue_free()
	arm_l_elbow = null
	arm_r_elbow = null
	leg_l_knee = null
	leg_r_knee = null
	bib_label = null
	tri_label = null

	var skin_mat := _mat(skin_color, 0.5, 0.0)
	var skin_shadow_mat := _mat(skin_shadow_color, 0.55, 0.0)
	var lip_mat := _mat(lip_color, 0.45, 0.0)
	var eye_white_mat := _mat(eye_white_color, 0.25, 0.0)
	var iris_mat := _mat(iris_color, 0.2, 0.0)
	var pupil_mat := _mat(Color(0.01, 0.01, 0.01), 0.15, 0.0)
	var cap_mat := _mat(cap_color, 0.32, 0.05)
	var cap_stripe_mat := _mat(cap_stripe_color, 0.32, 0.05)
	var suit_mat := _mat(suit_color, 0.65, 0.0)
	var suit_accent_mat := _mat(suit_accent_color, 0.65, 0.0)
	var beard_mat := _mat(beard_color, 0.92, 0.0)
	var black_mat := _mat(Color(0.03, 0.03, 0.03), 0.45, 0.15)
	var white_mat := _mat(Color(0.96, 0.96, 0.96), 0.55, 0.0)
	var tattoo_mat := _mat(Color(0.04, 0.04, 0.07), 0.8, 0.0)
	var shoe_mat := _mat(Color(0.10, 0.10, 0.11), 0.55, 0.0)
	var sole_mat := _mat(Color(0.85, 0.85, 0.85), 0.7, 0.0)
	var watch_mat := _mat(Color(0.05, 0.05, 0.06), 0.35, 0.4)
	var watch_face_mat := _mat(Color(0.12, 0.14, 0.18), 0.2, 0.6)
	var lens_mat := _mat(Color(0.05, 0.08, 0.10, 0.55), 0.1, 0.3)
	lens_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var cap_tex: Texture2D = load("res://assets/textures/swim_cap.png")
	var cap_use_mat: StandardMaterial3D = cap_mat
	if cap_tex != null:
		cap_use_mat = _mat(Color.WHITE, 0.32, 0.05, cap_tex)

	# ===== HIPS =====
	hips = Node3D.new()
	hips.name = "Hips"
	hips.position = Vector3(0, 1.02, 0)
	add_child(hips)

	var pelvis := _capsule(hips, 0.17, 0.30, suit_mat, Vector3(0, 0.02, 0))
	pelvis.scale = Vector3(1.15, 1.0, 0.85)
	# Shorts leg bands
	for side in [-1.0, 1.0]:
		_cyl(hips, 0.095, 0.095, 0.06, suit_mat, Vector3(side * 0.11, -0.10, 0))

	# ===== TORSO =====
	torso = Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0, 0.10, 0)
	hips.add_child(torso)

	# Abdomen (under suit, slightly narrower)
	var abdomen := _capsule(torso, 0.155, 0.42, suit_mat, Vector3(0, 0.10, 0))
	abdomen.scale = Vector3(1.15, 1.0, 0.78)

	# Upper chest
	var chest := _capsule(torso, 0.185, 0.50, suit_mat, Vector3(0, 0.34, 0))
	chest.scale = Vector3(1.28, 1.0, 0.78)

	# Pecs (two spheres under suit for shape)
	for side in [-1.0, 1.0]:
		var pec := _sphere(torso, 0.095, 0.19, suit_mat, Vector3(side * 0.085, 0.38, 0.06))
		pec.scale = Vector3(1.0, 0.75, 0.6)

	# Abs hint (subtle, under suit)
	for row in range(3):
		for side in [-1.0, 1.0]:
			var ab := _sphere(torso, 0.035, 0.07, suit_mat, Vector3(side * 0.045, 0.18 - float(row) * 0.055, 0.115))
			ab.scale = Vector3(1.0, 0.8, 0.5)

	# Zipper line (center front)
	_box(torso, Vector3(0.012, 0.42, 0.008), black_mat, Vector3(0, 0.28, 0.148))

	# Red side panels — flush curved (scaled spheres, not boards)
	for side in [-1.0, 1.0]:
		var panel := _sphere(torso, 0.10, 0.20, suit_accent_mat, Vector3(side * 0.195, 0.30, 0))
		panel.scale = Vector3(0.35, 2.1, 1.1)

	# Shoulders / deltoids
	for side in [-1.0, 1.0]:
		_sphere(torso, 0.085, 0.17, skin_mat, Vector3(side * 0.26, 0.50, 0))

	# Neck + traps + adam's apple
	_cyl(torso, 0.052, 0.062, 0.11, skin_mat, Vector3(0, 0.58, 0))
	for side in [-1.0, 1.0]:
		var trap := _sphere(torso, 0.07, 0.14, skin_mat, Vector3(side * 0.11, 0.56, -0.01))
		trap.scale = Vector3(1.2, 0.6, 0.9)
	_sphere(torso, 0.02, 0.04, skin_shadow_mat, Vector3(0, 0.55, 0.055))

	# Bib — vertical plane facing forward (fix: rotate -90 on X)
	if show_bib:
		var bib_mesh := PlaneMesh.new()
		bib_mesh.size = Vector2(0.15, 0.13)
		var bib := MeshInstance3D.new()
		bib.mesh = bib_mesh
		bib.material_override = white_mat
		bib.position = Vector3(0, 0.40, 0.152)
		bib.rotation_degrees = Vector3(-90, 0, 0)
		torso.add_child(bib)

		bib_label = Label3D.new()
		bib_label.name = "RaceNumber"
		bib_label.text = race_number
		bib_label.font_size = 72
		bib_label.pixel_size = 0.0011
		bib_label.modulate = Color(0.05, 0.05, 0.05)
		bib_label.position = Vector3(0, 0.40, 0.162)
		bib_label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		torso.add_child(bib_label)

	# TRI text below bib (no overlap)
	tri_label = Label3D.new()
	tri_label.name = "TriText"
	tri_label.text = "TRI"
	tri_label.font_size = 80
	tri_label.pixel_size = 0.0009
	tri_label.modulate = Color(0.95, 0.95, 0.95)
	tri_label.position = Vector3(0, 0.26, 0.155)
	torso.add_child(tri_label)

	# ===== HEAD =====
	head = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 0.68, 0)
	torso.add_child(head)

	# Skull + forehead + cheeks + chin + jaw (layered for face shape)
	_sphere(head, 0.115, 0.23, skin_mat, Vector3(0, 0.07, 0), Vector3(1, 1, 0.95), 48, 24)
	var forehead := _sphere(head, 0.105, 0.21, skin_mat, Vector3(0, 0.10, 0.025))
	forehead.scale = Vector3(0.95, 0.85, 0.85)
	for side in [-1.0, 1.0]:
		var cheek := _sphere(head, 0.055, 0.11, skin_mat, Vector3(side * 0.065, 0.02, 0.07))
		cheek.scale = Vector3(1.0, 0.9, 0.8)
	_sphere(head, 0.045, 0.09, skin_mat, Vector3(0, -0.045, 0.055), Vector3(1.0, 0.8, 0.9))
	var jaw := _sphere(head, 0.085, 0.17, skin_mat, Vector3(0, -0.01, 0.015))
	jaw.scale = Vector3(0.92, 0.85, 0.9)

	# Nose: bridge + tip + nostrils
	_box(head, Vector3(0.028, 0.05, 0.03), skin_mat, Vector3(0, 0.055, 0.105))
	var nose_tip := _sphere(head, 0.022, 0.044, skin_shadow_mat, Vector3(0, 0.025, 0.118))
	nose_tip.scale = Vector3(1.0, 0.8, 0.9)
	for side in [-1.0, 1.0]:
		_sphere(head, 0.007, 0.014, pupil_mat, Vector3(side * 0.012, 0.018, 0.122))

	# Eyes: sclera + iris + pupil + eyelid
	for side in [-1.0, 1.0]:
		var sclera := _sphere(head, 0.016, 0.032, eye_white_mat, Vector3(side * 0.046, 0.088, 0.098))
		sclera.scale = Vector3(1.2, 0.75, 0.6)
		_sphere(head, 0.008, 0.016, iris_mat, Vector3(side * 0.046, 0.088, 0.108))
		_sphere(head, 0.004, 0.008, pupil_mat, Vector3(side * 0.046, 0.088, 0.114))
		var lid := _sphere(head, 0.017, 0.034, skin_mat, Vector3(side * 0.046, 0.096, 0.098))
		lid.scale = Vector3(1.2, 0.5, 0.6)

	# Eyebrows (thicker, angled)
	for side in [-1.0, 1.0]:
		var brow := _box(head, Vector3(0.05, 0.013, 0.016), beard_mat, Vector3(side * 0.046, 0.112, 0.104))
		brow.rotation_degrees = Vector3(0, 0, -8 if side > 0 else 8)

	# Mouth: lips + line
	var upper_lip := _sphere(head, 0.028, 0.056, lip_mat, Vector3(0, -0.005, 0.102))
	upper_lip.scale = Vector3(1.3, 0.45, 0.5)
	var lower_lip := _sphere(head, 0.024, 0.048, lip_mat, Vector3(0, -0.022, 0.100))
	lower_lip.scale = Vector3(1.2, 0.5, 0.5)
	_box(head, Vector3(0.045, 0.004, 0.006), _mat(Color(0.25, 0.12, 0.10), 0.6, 0.0), Vector3(0, -0.013, 0.108))

	# Ears: outer + inner
	for side in [-1.0, 1.0]:
		var ear := _sphere(head, 0.026, 0.052, skin_mat, Vector3(side * 0.112, 0.055, 0))
		ear.scale = Vector3(0.5, 1.0, 0.8)
		var inner := _sphere(head, 0.014, 0.028, skin_shadow_mat, Vector3(side * 0.118, 0.055, 0))
		inner.scale = Vector3(0.4, 0.8, 0.6)

	# Beard: layered (chin + cheeks + mustache + sideburns)
	if has_beard:
		var chin_beard := _sphere(head, 0.075, 0.15, beard_mat, Vector3(0, -0.045, 0.045))
		chin_beard.scale = Vector3(1.05, 0.85, 0.85)
		for side in [-1.0, 1.0]:
			var cheek_beard := _box(head, Vector3(0.05, 0.06, 0.03), beard_mat, Vector3(side * 0.07, 0.005, 0.075))
			cheek_beard.rotation_degrees = Vector3(0, side * 20, 0)
			var sideburn := _box(head, Vector3(0.02, 0.05, 0.025), beard_mat, Vector3(side * 0.105, 0.03, 0.03))
			var stache := _box(head, Vector3(0.035, 0.012, 0.015), beard_mat, Vector3(side * 0.022, 0.008, 0.108))
			stache.rotation_degrees = Vector3(0, 0, side * -10)

	# Swim cap: top + back flap + stripes + seam
	var cap := _sphere(head, 0.122, 0.244, cap_use_mat, Vector3(0, 0.09, -0.012), Vector3(1, 0.88, 1), 48, 24)
	cap.scale = Vector3(1, 0.88, 1)
	_box(head, Vector3(0.14, 0.10, 0.04), cap_use_mat, Vector3(0, 0.02, -0.105))
	for i in range(3):
		var stripe := _torus(head, 0.118 + float(i) * 0.002, 0.124 + float(i) * 0.002, cap_stripe_mat, Vector3(0, 0.105 + float(i) * 0.022, -0.012))
		stripe.rotation_degrees = Vector3(90, 0, 0)
		stripe.scale = Vector3(1, 1, 0.9)

	# Goggles: transparent lenses + frames + strap
	if has_goggles:
		for side in [-1.0, 1.0]:
			var lens := _cyl(head, 0.033, 0.033, 0.018, lens_mat, Vector3(side * 0.048, 0.088, 0.106))
			lens.rotation_degrees = Vector3(90, 0, 0)
			var frame := _torus(head, 0.029, 0.037, black_mat, Vector3(side * 0.048, 0.088, 0.110))
			_sphere(head, 0.006, 0.012, black_mat, Vector3(side * 0.048, 0.088, 0.118))
		_box(head, Vector3(0.032, 0.012, 0.014), black_mat, Vector3(0, 0.088, 0.108))
		var strap := _torus(head, 0.116, 0.123, black_mat, Vector3(0, 0.088, 0))
		strap.rotation_degrees = Vector3(90, 0, 0)
		strap.scale = Vector3(1, 1, 0.9)
		_box(head, Vector3(0.02, 0.02, 0.01), black_mat, Vector3(0.115, 0.088, -0.02))

	# ===== ARMS =====
	arm_l_shoulder = _build_arm("ArmL", Vector3(-0.28, 0.50, 0), skin_mat, skin_shadow_mat, black_mat, tattoo_mat, watch_mat, watch_face_mat, true)
	arm_r_shoulder = _build_arm("ArmR", Vector3(0.28, 0.50, 0), skin_mat, skin_shadow_mat, black_mat, tattoo_mat, watch_mat, watch_face_mat, false)

	# ===== LEGS =====
	leg_l_hip = _build_leg("LegL", Vector3(-0.11, -0.08, 0), skin_mat, suit_mat, shoe_mat, sole_mat)
	leg_r_hip = _build_leg("LegR", Vector3(0.11, -0.08, 0), skin_mat, suit_mat, shoe_mat, sole_mat)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.7
	collision.shape = shape
	collision.position = Vector3(0, 0.9, 0)
	add_child(collision)

func _build_arm(arm_name: String, shoulder_pos: Vector3, skin_mat: Material, skin_shadow_mat: Material, black_mat: Material, tattoo_mat: Material, watch_mat: Material, watch_face_mat: Material, is_left: bool) -> Node3D:
	var shoulder := Node3D.new()
	shoulder.name = arm_name + "_Shoulder"
	shoulder.position = shoulder_pos
	torso.add_child(shoulder)

	var upper := _capsule(shoulder, 0.062, 0.30, skin_mat, Vector3(0, -0.15, 0))
	upper.rotation_degrees = Vector3(0, 0, 6 if is_left else -6)
	var bicep := _sphere(shoulder, 0.055, 0.11, skin_mat, Vector3(0, -0.10, 0.02))
	bicep.scale = Vector3(1, 1.3, 1)

	if is_left and has_tattoo:
		var tattoo := MeshInstance3D.new()
		var tm := PlaneMesh.new()
		tm.size = Vector2(0.045, 0.07)
		tattoo.mesh = tm
		tattoo.material_override = tattoo_mat
		tattoo.position = Vector3(-0.062, -0.14, 0.02)
		tattoo.rotation_degrees = Vector3(0, -90, 0)
		shoulder.add_child(tattoo)

	var elbow := Node3D.new()
	elbow.name = arm_name + "_Elbow"
	elbow.position = Vector3(0, -0.30, 0)
	shoulder.add_child(elbow)
	if is_left:
		arm_l_elbow = elbow
	else:
		arm_r_elbow = elbow

	_capsule(elbow, 0.050, 0.28, skin_mat, Vector3(0, -0.14, 0))
	var fore_muscle := _sphere(elbow, 0.045, 0.09, skin_mat, Vector3(0, -0.10, 0.015))
	fore_muscle.scale = Vector3(1, 1.4, 1)

	# Hand: palm + 4 fingers + thumb
	var palm := _box(elbow, Vector3(0.055, 0.07, 0.025), skin_shadow_mat, Vector3(0, -0.30, 0))
	palm.rotation_degrees = Vector3(10, 0, 0)
	for i in range(4):
		var fx := -0.021 + float(i) * 0.014
		var finger := _capsule(elbow, 0.007, 0.05, skin_shadow_mat, Vector3(fx, -0.36, 0.005))
		finger.rotation_degrees = Vector3(8, 0, 0)
	var thumb := _capsule(elbow, 0.008, 0.04, skin_shadow_mat, Vector3(0.032 if is_left else -0.032, -0.31, 0.01))
	thumb.rotation_degrees = Vector3(0, 0, -30 if is_left else 30)

	if is_left and has_watch:
		var band := _torus(elbow, 0.052, 0.060, watch_mat, Vector3(0, -0.24, 0))
		band.rotation_degrees = Vector3(90, 0, 0)
		var wface := _cyl(elbow, 0.038, 0.038, 0.045, watch_face_mat, Vector3(0, -0.24, 0))
		wface.rotation_degrees = Vector3(0, 0, 90)
		_box(elbow, Vector3(0.01, 0.02, 0.02), watch_mat, Vector3(0.055, -0.24, 0))
		_box(elbow, Vector3(0.01, 0.015, 0.015), watch_mat, Vector3(0.055, -0.21, 0))

	return shoulder

func _build_leg(leg_name: String, hip_pos: Vector3, skin_mat: Material, suit_mat: Material, shoe_mat: Material, sole_mat: Material) -> Node3D:
	var hip := Node3D.new()
	hip.name = leg_name + "_Hip"
	hip.position = hip_pos
	hips.add_child(hip)

	_capsule(hip, 0.082, 0.42, skin_mat, Vector3(0, -0.21, 0))
	var quad := _sphere(hip, 0.065, 0.13, skin_mat, Vector3(0, -0.16, 0.03))
	quad.scale = Vector3(1, 1.4, 1)
	_cyl(hip, 0.085, 0.085, 0.13, suit_mat, Vector3(0, -0.07, 0))

	var knee := Node3D.new()
	knee.name = leg_name + "_Knee"
	knee.position = Vector3(0, -0.42, 0)
	hip.add_child(knee)
	if leg_name == "LegL":
		leg_l_knee = knee
	else:
		leg_r_knee = knee

	_sphere(knee, 0.045, 0.09, skin_mat, Vector3(0, 0, 0.02))
	_capsule(knee, 0.058, 0.40, skin_mat, Vector3(0, -0.20, 0))
	var calf := _sphere(knee, 0.055, 0.11, skin_mat, Vector3(0, -0.14, -0.03))
	calf.scale = Vector3(1, 1.3, 1)

	# Shoe: upper + sole + toe + laces
	_box(knee, Vector3(0.085, 0.07, 0.22), shoe_mat, Vector3(0, -0.42, 0.05))
	_box(knee, Vector3(0.09, 0.025, 0.24), sole_mat, Vector3(0, -0.465, 0.05))
	_sphere(knee, 0.04, 0.08, shoe_mat, Vector3(0, -0.42, 0.15), Vector3(1, 0.8, 1))
	for i in range(3):
		_box(knee, Vector3(0.05, 0.008, 0.012), sole_mat, Vector3(0, -0.385, 0.02 + float(i) * 0.04))

	return hip

# --- Helpers ---
func _mat(color: Color, roughness: float, metallic: float, texture: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if texture != null:
		m.albedo_texture = texture
	return m

func _sphere(parent: Node, radius: float, height: float, mat: Material, pos: Vector3, scl: Vector3 = Vector3.ONE, radial: int = 32, rings: int = 16) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = radial
	mesh.rings = rings
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

func _capsule(parent: Node, radius: float, height: float, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	mesh.rings = 12
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _box(parent: Node, size: Vector3, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _cyl(parent: Node, top_r: float, bot_r: float, height: float, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = height
	mesh.radial_segments = 24
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _torus(parent: Node, inner: float, outer: float, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 32
	mesh.ring_segments = 12
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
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

# --- Animation (null-safe) ---
func _process(delta: float) -> void:
	if hips == null or torso == null or head == null:
		return
	_time += delta
	match animation_mode:
		"run":
			_animate_run()
		"swim_exit":
			_animate_swim_exit()
		_:
			_animate_idle()

func _animate_idle() -> void:
	if arm_l_shoulder == null or arm_r_shoulder == null or arm_l_elbow == null or arm_r_elbow == null:
		return
	if leg_l_hip == null or leg_r_hip == null or leg_l_knee == null or leg_r_knee == null:
		return
	var t := _time * 2.0
	torso.position.y = 0.10 + sin(t) * 0.008
	torso.rotation_degrees.x = sin(t) * 1.5
	arm_l_shoulder.rotation_degrees = Vector3(sin(t * 0.5) * 4.0, 0, 6)
	arm_r_shoulder.rotation_degrees = Vector3(sin(t * 0.5 + PI) * 4.0, 0, -6)
	arm_l_elbow.rotation_degrees.x = -15 + sin(t) * 3.0
	arm_r_elbow.rotation_degrees.x = -15 + sin(t + PI) * 3.0
	leg_l_hip.rotation_degrees = Vector3.ZERO
	leg_r_hip.rotation_degrees = Vector3.ZERO
	leg_l_knee.rotation_degrees = Vector3.ZERO
	leg_r_knee.rotation_degrees = Vector3.ZERO
	head.rotation_degrees.y = sin(_time * 0.4) * 8.0

func _animate_run() -> void:
	if arm_l_shoulder == null or arm_r_shoulder == null or arm_l_elbow == null or arm_r_elbow == null:
		return
	if leg_l_hip == null or leg_r_hip == null or leg_l_knee == null or leg_r_knee == null:
		return
	var t := _time * _run_speed
	var swing := 35.0
	torso.rotation_degrees.x = 8.0 + sin(t * 2.0) * 2.0
	hips.position.y = 1.02 + abs(sin(t)) * 0.04
	arm_l_shoulder.rotation_degrees.x = sin(t) * swing
	arm_r_shoulder.rotation_degrees.x = sin(t + PI) * swing
	arm_l_elbow.rotation_degrees.x = -70 + sin(t + PI) * 15.0
	arm_r_elbow.rotation_degrees.x = -70 + sin(t) * 15.0
	leg_l_hip.rotation_degrees.x = sin(t + PI) * 40.0
	leg_r_hip.rotation_degrees.x = sin(t) * 40.0
	leg_l_knee.rotation_degrees.x = 30.0 + max(0.0, sin(t)) * 50.0
	leg_r_knee.rotation_degrees.x = 30.0 + max(0.0, sin(t + PI)) * 50.0
	head.rotation_degrees.x = -8.0

func _animate_swim_exit() -> void:
	if arm_l_shoulder == null or arm_r_shoulder == null or arm_l_elbow == null or arm_r_elbow == null:
		return
	if leg_l_hip == null or leg_r_hip == null or leg_l_knee == null or leg_r_knee == null:
		return
	var t := _time * 6.0
	hips.position.y = 1.02 + abs(sin(t)) * 0.05
	torso.rotation_degrees.x = 5.0
	arm_l_shoulder.rotation_degrees = Vector3(-40, 0, 25)
	arm_l_elbow.rotation_degrees.x = -110
	arm_r_shoulder.rotation_degrees.x = sin(t) * 30.0
	arm_r_elbow.rotation_degrees.x = -40
	leg_l_hip.rotation_degrees.x = sin(t + PI) * 35.0
	leg_r_hip.rotation_degrees.x = sin(t) * 35.0
	leg_l_knee.rotation_degrees.x = 40.0
	leg_r_knee.rotation_degrees.x = 40.0
	head.rotation_degrees.x = -5.0
