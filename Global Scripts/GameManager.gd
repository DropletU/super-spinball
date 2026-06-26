extends Node

enum GameState { MAIN_MENU, PLAYING, PAUSED, GAME_ENDED }
var state = GameState.PLAYING

var preload_pinball = preload("res://Scenes/pinball.tscn")

var background_tween: Tween
var background_color: Color = Color(0.179, 0.172, 0.163, 1.0)

func _ready() -> void:
	RenderingServer.set_default_clear_color(background_color)
	var pinball: = get_tree().current_scene.get_node("Pinball")
	get_tree().current_scene.move_child(pinball, -1)
	get_tree().current_scene.get_node("PhantomCamera2D").follow_target = pinball
	

func _unhandled_key_input(event: InputEvent) -> void:
	if event is not InputEventKey:
		return
	var event_key = event as InputEventKey
	if event_key.keycode==KEY_SHIFT and not event_key.is_echo() and event_key.is_pressed():
		var instance: = preload_pinball.instantiate()
		instance.position = get_tree().current_scene.get_global_mouse_position()
		var current_scene: = get_tree().current_scene
		instance.top_level = true
		current_scene.add_child(instance)
		current_scene.get_node("PhantomCamera2D").follow_target = instance
	

func _button_smashed(speed: float, strength):
	print("Damn! You hit it at ", speed, " pixels per frame! That's a strength of ", strength, "!")
	


func tween_background_color(new_color: Color):
	if background_tween and background_tween.is_running():
		background_tween.kill()
	background_tween = create_tween()
	background_tween.tween_method(change_background_color, background_color, new_color, 1.0)
	

func change_background_color(new_color: Color):
	return
	RenderingServer.set_default_clear_color(new_color)
	background_color=new_color
	
