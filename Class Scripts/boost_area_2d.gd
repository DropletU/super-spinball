extends Area2D

class_name BoostArea2D

@export var boost_to_position: Marker2D
@export var account_for_direction: = true

func _ready() -> void:
	for child in get_children():
		if is_instance_of(child, CollisionShape2D) or is_instance_of(child, CollisionPolygon2D):
			body_entered.connect(_on_body_entered)
			break
	

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Pinball"):
		return
	if not "linear_velocity" in body:
		push_error("Object without member linear_velocity in group Pinball entered ", self.name, ".")
		return
	var boost_direction: = Vector2.UP
	var movement_direction: Vector2 = body.linear_velocity.normalized()
	
	if boost_to_position:
		boost_direction = (boost_to_position.global_position-global_position).normalized()
	
	if movement_direction.dot(boost_direction) < 0 and account_for_direction:
		return
	
	if boost_to_position:
		boost_direction = (boost_to_position.global_position-body.global_position).normalized()
	body.boost_to(1400, boost_direction)
	
