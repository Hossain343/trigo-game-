extends Node3D
## Preview controls for Main.tscn
## Keys: 1 = Idle, 2 = Run, 3 = Swim Exit, R = rotate character, C = toggle FaceCamera

@onready var character: TriathleteCharacter = $Character
@onready var main_cam: Camera3D = $Camera3D
@onready var face_cam: Camera3D = $FaceCamera

var _rotating: bool = false

func _ready() -> void:
	if character != null:
		character.set_animation_mode("idle")

func _process(delta: float) -> void:
	if _rotating and character != null:
		character.rotate_y(delta * 1.2)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				if character != null:
					character.set_animation_mode("idle")
			KEY_2:
				if character != null:
					character.set_animation_mode("run")
			KEY_3:
				if character != null:
					character.set_animation_mode("swim_exit")
			KEY_R:
				_rotating = not _rotating
			KEY_C:
				if main_cam != null and face_cam != null:
					var use_face := not face_cam.current
					face_cam.current = use_face
					main_cam.current = not use_face
