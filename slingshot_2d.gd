extends StaticBody2D

@export_enum("A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", 
"M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z") 
var activator_key: String = "A"
var keycode: Key

var rotate_tween: Tween = create_tween()

signal slingshot_key_pressed
signal slingshot_key_released

func _ready() -> void:
	keycode = OS.find_keycode_from_string(activator_key)
	slingshot_key_pressed.connect(slingshot)
	

func slingshot():
	rotate_tween.tween_property(self, "rotation", deg_to_rad(90), 0.1)
	rotate_tween.tween_await(slingshot_key_released)
	rotate_tween.tween_property(self, "rotation", deg_to_rad(-90), 0.5)
	
