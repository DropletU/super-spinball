extends AnimatableBody2D

var spin_degrees_per_second:=0.0

func _process(delta: float) -> void:
	rotation_degrees+=spin_degrees_per_second*delta
