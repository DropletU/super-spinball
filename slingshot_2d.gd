extends StaticBody2D

@export_enum("A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", 
"M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z") 
var activator_key: String = "A"
var keycode: Key

enum RotateDirs { CLOCKWISE, ANTICLOCKWISE }
@export var rotate_direction: RotateDirs = RotateDirs.CLOCKWISE:
	set(v):
		match v:
			RotateDirs.CLOCKWISE:
				for child in get_children():
					child.position.y=-34
					slingshot_rotation=60.0
			RotateDirs.ANTICLOCKWISE:
				for child in get_children():
					slingshot_rotation=-60.0
					child.position.y=34


var rotate_tween: Tween
var base_angle: float
var current_angle: float
var slingshot_rotation: float

func _ready() -> void:
	base_angle=rotation_degrees
	current_angle=rotation_degrees
	keycode = OS.find_keycode_from_string(activator_key)
	

func start_slingshot():
	var rotate_to:=base_angle+slingshot_rotation
	if rotate_tween and rotate_tween.is_running():
		rotate_tween.kill()
	rotate_tween = create_tween()
	rotate_tween.tween_method(_apply_rotation, current_angle, rotate_to, 0.1)
	

func end_slingshot():
	if rotate_tween and rotate_tween.is_running():
		rotate_tween.kill()
	rotate_tween = create_tween()
	rotate_tween.tween_method(_apply_rotation, current_angle, base_angle, 0.5)
	

func _apply_rotation(angle: float):
	current_angle=angle
	rotation_degrees=current_angle
	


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
	
