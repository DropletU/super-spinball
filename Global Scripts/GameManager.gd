extends Node

enum GameState { MAIN_MENU, PLAYING, PAUSED, GAME_ENDED }
var state = GameState.PLAYING

var preload_pinball = preload("res://Scenes/pinball.tscn")
var pinball: RigidBody2D
var spinner: AnimatableBody2D
var camera: Camera2D
var phantomcam: PhantomCamera2D

var total_lives:=5
var safe_respawn_time:=20.0
var time_since_spawned:=0.0

var entering_end_screen:=false

func _ready() -> void:
	var current_scene: = get_tree().current_scene
	RenderingServer.set_default_clear_color(Color(0.179, 0.172, 0.163, 1.0))
	pinball = current_scene.get_node("Pinball")
	spinner = current_scene.get_node("BackgroundSpinner")
	camera = current_scene.get_node("Camera2D")
	phantomcam = current_scene.get_node("PhantomCamera2D")
	current_scene.move_child(pinball, -1)
	if phantomcam:
		current_scene.get_node("PhantomCamera2D").follow_target = pinball
	

func _physics_process(delta: float) -> void:
	if state==GameState.PLAYING:
		if pinball:
			time_since_spawned+=delta
	
	if state == GameState.GAME_ENDED:
		if pinball:
			if pinball.linear_velocity.normalized().y>0.3:
				if not entering_end_screen:
					entering_end_screen=true
					phantomcam.follow_mode = PhantomCamera2D.FollowMode.NONE
					await get_tree().create_timer(0.5).timeout
					get_tree().change_scene_to_file("res://Scenes/end_screen.tscn")
	

func _unhandled_key_input(event: InputEvent) -> void:
	if event is not InputEventKey:
		return
	var event_key = event as InputEventKey
	if event_key.keycode==KEY_R and not event_key.is_echo() and event_key.is_pressed():
		kill_pinball()
	

func spawn_new_pinball():
	var instance: = preload_pinball.instantiate()
	instance.position = Vector2(-716, -451)
	var current_scene: = get_tree().current_scene
	instance.top_level = true
	pinball=instance
	if time_since_spawned>safe_respawn_time:
		total_lives-=1
	current_scene.add_child(instance)
	current_scene.get_node("PhantomCamera2D").follow_target = instance
	time_since_spawned=0.0
	

func _button_smashed(speed: float, strength):
	time_since_spawned+=20.0
	print("Damn! You hit it at ", speed, " pixels per frame! That's a strength of ", strength, "!")
	spinner.spin_degrees_per_second+=speed*0.1
	

func end_game():
	state = GameState.GAME_ENDED
	var safe_children: = [spinner, camera, phantomcam]
	var mains_children: = get_tree().current_scene.get_children()
	phantomcam.follow_target=spinner
	phantomcam.zoom=Vector2(1.0/7.0, 1.0/7.0)
	for child in mains_children:
		if child not in safe_children:
			if child:
				await get_tree().create_timer(randf_range(0.0, 2.0)).timeout
				child.queue_free()
	var instance: = preload_pinball.instantiate()
	var marker: = spinner.get_node("Marker2D")
	instance.position = marker.position
	instance.top_level = true
	phantomcam.follow_target=marker
	await get_tree().create_timer(5.0).timeout
	var speed = deg_to_rad(spinner.spin_degrees_per_second) * marker.position.length()
	get_tree().current_scene.add_child(instance)
	pinball = instance
	phantomcam.follow_target = pinball
	pinball.linear_velocity = Vector2(7.0, -3.0).normalized()*speed
	
	
	

func kill_pinball():
	if pinball:
		pinball.queue_free()
	if total_lives<=0:
		end_game()
	if state == GameState.PLAYING:
		spawn_new_pinball()
	
