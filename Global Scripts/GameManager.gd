extends Node

enum GameState { MAIN_MENU, PLAYING, PAUSED, GAME_ENDED }
var state = GameState.PLAYING

var pinball = preload("res://Scenes/pinball.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
	if event is not InputEventKey:
		return
	var event_key = event as InputEventKey
	if event_key.keycode==KEY_SHIFT and not event_key.is_echo() and event_key.is_pressed():
		var instance: = pinball.instantiate()
		instance.position=Vector2(371, 356)
		get_tree().root.add_child(instance)
	

func _button_smashed(speed: float, strength):
	print(speed)
	print(strength)
	
