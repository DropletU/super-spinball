extends Area2D

@export var boost_to_position: Marker2D


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Pinball"):
		return
	if not "linear_velocity" in body:
		push_error("Object without member linear_velocity in group Pinball entered ", self.name, ".")
		return
	var boost_direction: = Vector2.UP
	var movement_direction: Vector2 = body.linear_velocity.normalized()
	
	if movement_direction.dot(boost_direction) < 0:
		return
	
	if boost_to_position:
		boost_direction = (boost_to_position.global_position-body.global_position).normalized()
	if body.linear_velocity.length()<700.0:
		body.boost_to(700.0, boost_direction)
	
