extends Node2D

@onready var earth = $EarthBlack
@onready var rotator = $EarthBlack/Node2D

var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	RenderingServer.set_default_clear_color(Color.BLACK)
	
	tween = create_tween()
	tween.tween_property(earth, "modulate:a", 1.0, 3.0)
	


func _physics_process(delta: float) -> void:
	rotator.rotation_degrees+=0.5
	
