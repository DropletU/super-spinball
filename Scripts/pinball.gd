extends RigidBody2D

## The base [member bounce] value in [member physics_material_override]. [br]
## This is automatically set to that value in [method _ready].
var base_restitution:=1.0
## The base [member friction] value in [member physics_material_override]. [br]
## This is automatically set to that value in [method _ready].
var base_friction:=1.0

func _ready() -> void:
	base_restitution=physics_material_override.bounce
	base_friction=physics_material_override.friction
	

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
	
