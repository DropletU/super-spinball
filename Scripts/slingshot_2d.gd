extends StaticBody2D

@export_enum("A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", 
"M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z") 
var activator_key: String = "A"
var keycode: Key

enum RotateDirs { BASE, CLOCKWISE, ANTICLOCKWISE }
@export var rotate_direction: RotateDirs: set = set_rotate_dir


var rotate_tween: Tween
var base_angle: float
var current_angle: float
var slingshot_rotation: float

func _ready() -> void:
	if rotate_direction==RotateDirs.BASE:
		rotate_direction=RotateDirs.CLOCKWISE
	base_angle=rotation_degrees
	current_angle=rotation_degrees
	keycode = OS.find_keycode_from_string(activator_key)
	

func start_slingshot():
	var rotate_to:=base_angle+slingshot_rotation
	if rotate_tween and rotate_tween.is_running():
		rotate_tween.kill()
	rotate_tween = create_tween()
	rotate_tween.tween_method(_apply_rotation, current_angle, rotate_to, 0.05)
	

func end_slingshot():
	if rotate_tween and rotate_tween.is_running():
		rotate_tween.kill()
	rotate_tween = create_tween()
	rotate_tween.tween_method(_apply_rotation, current_angle, base_angle, 0.5)
	

func _apply_rotation(angle: float):
	current_angle=angle
	rotation_degrees=current_angle
	

func set_rotate_dir(rotate_dir):
	match rotate_dir:
		RotateDirs.CLOCKWISE:
			set_offset_from_rotation(1)
			rotate_direction=rotate_dir
		RotateDirs.ANTICLOCKWISE:
			set_offset_from_rotation(-1)
			rotate_direction=rotate_dir
			$Sprite2D.flip_v=true
		_:
			set_offset_from_rotation(1)
			rotate_direction=RotateDirs.CLOCKWISE
	

func set_offset_from_rotation(rot: int):
	for child in get_children():
		child.position.y=-18*rot
	slingshot_rotation=60.0*rot
	

func _unhandled_key_input(event: InputEvent) -> void:
	if GameManager.state!=GameManager.GameState.PLAYING:
		return
	if event is not InputEventKey:
		return
	var key_event: = event as InputEventKey
	if key_event.keycode==keycode:
		if key_event.is_pressed() and not key_event.is_echo():
			start_slingshot()
		elif key_event.is_released():
			end_slingshot()
	
