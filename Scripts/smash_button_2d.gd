extends StaticBody2D

enum State { PRESSED, NOT_PRESSED }
var state: State = State.NOT_PRESSED

enum SmashLevel { NONE, TAPPED, WEAK, NORMAL, STRONG, VERY_STRONG, EXTREME, BROKEN }
var smash_level: SmashLevel = SmashLevel.NONE

signal smash_button_pressed(speed: float, strength: SmashLevel)

@onready var button: = $Button

@export var limit_usage:=false
## The max amount of times the button can be smashed. Setting this to any negative
## value will make it infinite
@export var max_uses:=-1
var total_uses:=0

var press_offset: = Vector2(0, 17)
var tween_button: Tween

func _ready() -> void:
	smash_button_pressed.connect(GameManager._button_smashed)
	

func button_pressed(speed):
	if tween_button and tween_button.is_running():
		tween_button.kill()
	smash_button_pressed.emit(speed, smash_level)
	var end_point: Vector2 = press_offset
	var push_dur: float
	tween_button = create_tween()
	match smash_level:
		SmashLevel.TAPPED:
			tween_button.tween_property(button, "position", end_point, 0.5)
			push_dur=0.5
		SmashLevel.WEAK:
			tween_button.tween_property(button, "position", end_point, 0.4)
			push_dur=0.4
		SmashLevel.NORMAL:
			tween_button.tween_property(button, "position", end_point, 0.2)
			push_dur=0.2
		SmashLevel.STRONG:
			tween_button.tween_property(button, "position", end_point, 0.1)
			push_dur=0.1
		SmashLevel.VERY_STRONG:
			tween_button.tween_property(button, "position", end_point, 0.01)
			push_dur=0.01
		SmashLevel.EXTREME:
			tween_button.tween_property(button, "position", end_point, 0.005)
			push_dur=0.001
		SmashLevel.BROKEN:
			tween_button.tween_property(button, "position", end_point, 0.0)
			push_dur=0.0
			return
	
	if limit_usage:
		if total_uses==max_uses:
			return
		total_uses+=1
	
	await get_tree().create_timer(5.0+0.1/push_dur).timeout
	unpress_button()
	

func unpress_button():
	if tween_button and tween_button.is_running():
		tween_button.kill()
	smash_level = SmashLevel.NONE
	state = State.NOT_PRESSED
	var end_point = Vector2(0, 0)
	tween_button = create_tween()
	tween_button.set_trans(Tween.TRANS_SINE)
	tween_button.set_ease(Tween.EASE_IN)
	tween_button.tween_property(button, "position", end_point, 1.0)
	


func _on_button_body_entered(body: Node) -> void:
	if state==State.PRESSED:
		return
	if not body.is_in_group("Pinball"):
		return
	state=State.PRESSED
	var speed: float = body.linear_velocity.length()
	if speed<350.0:
		smash_level=SmashLevel.TAPPED
	elif speed>=350.0 and speed<500.0:
		smash_level=SmashLevel.WEAK
	elif speed>=500.0 and speed<700.0:
		smash_level=SmashLevel.NORMAL
	elif speed>=700.0 and speed<950.0:
		smash_level=SmashLevel.STRONG
	elif speed>=950.0 and speed<1200.0:
		smash_level=SmashLevel.VERY_STRONG
	elif speed>=1200.0 and speed<1600.0:
		smash_level=SmashLevel.EXTREME
	elif speed>=1600.0:
		smash_level=SmashLevel.BROKEN
		
	button_pressed(speed)
	
