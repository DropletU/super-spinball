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

@onready var gpu_particles:=GPUParticles2D.new()

func _ready() -> void:
	for child in get_children():
		if is_instance_of(child, CollisionShape2D):
			collider=child
	
	particle_material.color=color_chosen
	if collider: # Set particle spawn area to collider size
		particle_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
		particle_material.emission_box_extents = Vector3(collider.shape.size.x/2.0, collider.shape.size.y/2.0, 0.0)
	gpu_particles.process_material=particle_material
	gpu_particles.emitting=true
	add_child(gpu_particles)
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	


func _on_body_entered(body: Node):
	if body.is_in_group("Pinball"):
		match area_type:
			"Normal":
				body.full_reset()
			"Bouncy":
				print("ahoi me matey")
				body.set_bounce(0.3)
			"Fast":
				body.set_friction(0.0)
			"Flipped Gravity":
				body.flip_gravity()
	

func _on_body_exited(body: Node):
	if body.is_in_group("Pinball"):
		match area_type:
			"Bouncy":
				body.reset_bounce()
			"Fast":
				body.reset_friction()
			"Flipped Gravity":
				body.reset_gravity()
	
