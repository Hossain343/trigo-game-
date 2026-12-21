extends Camera3D
## Model-viewer orbit camera for CharacterViewer.tscn.
## LMB/MMB drag = orbit, wheel = zoom, Space = auto-rotate, R = reset view,
## 1/2/3 = animation, P = reference photo panel.

@export var target_path: NodePath = NodePath("../Character")
@export var distance: float = 3.0
@export var min_distance: float = 1.0
@export var max_distance: float = 9.0
@export var yaw: float = 20.0
@export var pitch: float = 10.0
@export var min_pitch: float = -20.0
@export var max_pitch: float = 70.0
@export var target_height: float = 1.05
@export var auto_rotate: bool = false
@export var auto_rotate_speed: float = 14.0

var _dragging: bool = false
var _character: Node3D
var _ref_panel: Node3D

func _ready() -> void:
	_character = get_node_or_null(target_path)
	_ref_panel = get_parent().get_node_or_null("ReferencePanel")
	_apply()

func _process(delta: float) -> void:
	if auto_rotate and not _dragging:
		yaw += auto_rotate_speed * delta
		_apply()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE:
				_dragging = event.pressed
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					distance = clampf(distance * 0.88, min_distance, max_distance)
					_apply()
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					distance = clampf(distance * 1.14, min_distance, max_distance)
					_apply()
	elif event is InputEventMouseMotion and _dragging:
		yaw -= event.relative.x * 0.35
		pitch = clampf(pitch + -event.relative.y * 0.3, min_pitch, max_pitch)
		_apply()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				auto_rotate = not auto_rotate
			KEY_R:
				yaw = 20.0
				pitch = 10.0
				distance = 3.0
				_apply()
			KEY_1:
				if _character != null:
					_character.set_animation_mode("idle")
			KEY_2:
				if _character != null:
					_character.set_animation_mode("run")
			KEY_3:
				if _character != null:
					_character.set_animation_mode("swim_exit")
			KEY_P:
				if _ref_panel != null:
					_ref_panel.visible = not _ref_panel.visible

func _apply() -> void:
	var center := Vector3(0, target_height, 0)
	if _character != null:
		center = _character.global_position + Vector3(0, target_height, 0)
	var yaw_r := deg_to_rad(yaw)
	var pitch_r := deg_to_rad(pitch)
	var offset := Vector3(
		cos(pitch_r) * sin(yaw_r),
		sin(pitch_r),
		cos(pitch_r) * cos(yaw_r)
	) * distance
	var pos := center + offset
	pos.y = maxf(pos.y, 0.2)
	look_at_from_position(pos, center, Vector3.UP)
