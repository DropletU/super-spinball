extends Area2D

class_name ParticleArea2D

var collider: CollisionShape2D

@export var particle_material: ParticleProcessMaterial
# Particle Colors
@export_enum("Normal", "Bouncy", "Fast", "Flipped Gravity") var area_type: String = "Normal":
	set(col):
		match col:
			"Normal":
				area_type = "Normal"
				color_chosen = Color.GRAY
			"Bouncy":
				area_type = "Bouncy"
				color_chosen = Color.GREEN
			"Fast":
				area_type = "Fast"
				color_chosen = Color.CYAN
			"Flipped Gravity":
				area_type = "Flipped Gravity"
				color_chosen = Color.PINK
var color_chosen: Color = Color.GRAY
@export var amount: int = 8

@onready var gpu_particles:=GPUParticles2D.new()

func _ready() -> void:
	for child in get_children():
		if is_instance_of(child, CollisionShape2D):
			collider=child
	
	var collider_size = collider.shape.size
	
	gpu_particles.process_material=particle_material.duplicate()
	if collider: # Set particle spawn area to collider size
		gpu_particles.process_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		gpu_particles.process_material.emission_box_extents = Vector3(collider_size.x/2.0, collider_size.y/2.0, 0.0)
	gpu_particles.process_material.color=color_chosen
	gpu_particles.emitting=true
	gpu_particles.amount = amount
	gpu_particles.visibility_rect = Rect2(-collider_size/2.0, collider_size)
	gpu_particles.z_index=-1
	
	add_child(gpu_particles)
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	


func _on_body_entered(body: Node):
	if body.is_in_group("Pinball"):
		match area_type:
			"Normal":
				body.full_reset()
				GameManager.tween_background_color(Color(0.179, 0.172, 0.163, 1.0))
			"Bouncy":
				body.set_bounce(0.3)
				GameManager.tween_background_color(Color(0.0, 0.352, 0.0, 1.0))
			"Fast":
				body.set_friction(0.4)
				GameManager.tween_background_color(Color(0.0, 0.548, 0.548, 1.0))
			"Flipped Gravity":
				body.flip_gravity()
				GameManager.tween_background_color(Color(0.59, 0.0, 0.59, 1.0))
	

func _on_body_exited(body: Node):
	if body.is_in_group("Pinball"):
		match area_type:
			"Bouncy":
				body.reset_bounce()
			"Fast":
				body.reset_friction()
			"Flipped Gravity":
				body.reset_gravity()
	
