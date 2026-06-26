extends RigidBody2D

## The base [member bounce] value in [member physics_material_override]. [br]
## This is automatically set to that value in [method _ready].
var base_restitution: float
## The base [member friction] value in [member physics_material_override]. [br]
## This is automatically set to that value in [method _ready].
var base_friction: float

func _ready() -> void:
	continuous_cd = CCD_MODE_CAST_SHAPE
	body_entered.connect(_on_body_entered)
	base_restitution=physics_material_override.bounce
	base_friction=physics_material_override.friction
	#$"../Slingshot2D3".queue_free()
	#await get_tree().create_timer(1.0).timeout
	#$"../Slingshot2D3".activator_key

func set_bounce(value:float):
	physics_material_override.bounce=value
	

func reset_bounce():
	physics_material_override.bounce=base_restitution
	

func set_friction(value:float):
	physics_material_override.friction=value
	

func reset_friction():
	physics_material_override.friction=base_friction
	

func flip_gravity():
	gravity_scale=-1.0
	

func reset_gravity():
	gravity_scale=1.0

func full_reset():
	reset_bounce()
	reset_friction()
	reset_gravity()
	

func bouncer_bounce(multiplier:float, direction: Vector2):
	var velo:=linear_velocity.length()*multiplier
	linear_velocity=velo*direction
	angular_velocity*=multiplier
	

func boost_to(speed: float, direction: Vector2):
	linear_velocity=speed*direction
	angular_velocity*=3
	

func _on_body_entered(body: Node):
	if body.is_in_group("Bouncer"):
		var dir: Vector2 = (global_position-body.global_position).normalized()
		bouncer_bounce(body.multiplier, dir)
	
